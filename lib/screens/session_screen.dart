import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../challenges/puzzle.dart';
import '../core/app_state.dart';
import '../core/session.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'result_screen.dart';

enum _Phase { reveal, answer, feedback }

class SessionScreen extends StatefulWidget {
  const SessionScreen({
    super.key,
    required this.state,
    required this.config,
    this.onFinished,
    this.player,
  });

  final AppState state;
  final SessionConfig config;
  final String? player;

  /// Overrides the default "record and show results" behaviour (duels).
  final void Function(BuildContext context, SessionResult result)? onFinished;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  late final PuzzleSource _source = PuzzleSource(
    widget.config,
    widget.state.levelOf,
  );
  final _items = <ItemResult>[];
  final _focus = FocusNode();
  Timer? _timer;
  int _elapsed = 0;
  int _index = 0;
  int _token = 0;
  bool _finished = false;

  late ChallengeType _type;
  late Puzzle _puzzle;
  _Phase _phase = _Phase.answer;
  int _revealStep = 0;
  String _input = '';
  int? _chosen;
  bool? _correct;

  bool get _timed => widget.config.seconds != null;
  int get _remaining => (widget.config.seconds ?? 0) - _elapsed;

  @override
  void initState() {
    super.initState();
    _load();
    HardwareKeyboard.instance.addHandler(_onHardwareKey);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsed++);
      if (_timed && _remaining <= 0) _finish();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    HardwareKeyboard.instance.removeHandler(_onHardwareKey);
    _focus.dispose();
    super.dispose();
  }

  void _load() {
    final (type, puzzle) = _source.next();
    _type = type;
    _puzzle = puzzle;
    _input = '';
    _chosen = null;
    _correct = null;
    _revealStep = 0;
    final token = ++_token;
    final reveal = puzzle.reveal;
    if (reveal == null) {
      _phase = _Phase.answer;
      return;
    }
    _phase = _Phase.reveal;
    () async {
      await Future<void>.delayed(const Duration(milliseconds: 450));
      for (var i = 0; i < reveal.length; i++) {
        if (!mounted || token != _token) return;
        setState(() => _revealStep = i);
        await Future<void>.delayed(Duration(milliseconds: reveal[i].ms));
        if (!mounted || token != _token) return;
        setState(() => _revealStep = -1);
        await Future<void>.delayed(const Duration(milliseconds: 160));
      }
      if (!mounted || token != _token) return;
      setState(() => _phase = _Phase.answer);
    }();
  }

  void _resolve(bool ok) {
    if (_phase != _Phase.answer || _finished) return;
    _items.add(
      ItemResult(
        challenge: _type.id,
        correct: ok,
        question: _puzzle.question,
        answer: _puzzle.correctText,
        explanation: _puzzle.explanation,
      ),
    );
    if (widget.state.haptics) {
      ok ? HapticFeedback.selectionClick() : HapticFeedback.mediumImpact();
    }
    setState(() {
      _phase = _Phase.feedback;
      _correct = ok;
    });
    final interactive = _puzzle.answer is InteractiveAnswer;
    if (ok || interactive || _timed) {
      final token = _token;
      Future<void>.delayed(
        Duration(milliseconds: ok || interactive ? 380 : 1200),
        () {
          if (mounted && token == _token) _advance();
        },
      );
    }
  }

  void _advance() {
    if (_finished) return;
    _index++;
    if (!_timed && _index >= widget.config.length) {
      _finish();
      return;
    }
    setState(_load);
  }

  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    _token++;
    _timer?.cancel();
    final result = SessionResult(items: List.of(_items), seconds: _elapsed);
    final custom = widget.onFinished;
    if (custom != null) {
      custom(context, result);
      return;
    }
    final newLevel = widget.state.recordSession(
      result,
      adaptive: widget.config.adaptive,
      isDaily: widget.config.isDaily,
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          state: widget.state,
          config: widget.config,
          result: result,
          newLevel: newLevel,
        ),
      ),
    );
  }

  // ------------------------------------------------------------- input

  void _key(String k) {
    if (_phase != _Phase.answer || _puzzle.answer is! NumericAnswer) return;
    setState(() {
      if (k == '⌫') {
        if (_input.isNotEmpty) _input = _input.substring(0, _input.length - 1);
      } else if (k == '−') {
        _input = _input.startsWith('-') ? _input.substring(1) : '-$_input';
      } else if (k == '.') {
        if (!_input.contains('.')) _input = '${_input.isEmpty ? '0' : _input}.';
      } else if (_input.length < 10) {
        _input += k;
      }
    });
  }

  void _submit() {
    if (_phase == _Phase.feedback && _correct == false && !_timed) {
      _advance();
      return;
    }
    final a = _puzzle.answer;
    if (a is! NumericAnswer || _input.isEmpty || _input == '-') return;
    _resolve(a.accepts(_input));
  }

  void _choose(int i) {
    final a = _puzzle.answer;
    if (a is! ChoiceAnswer || _phase != _Phase.answer) return;
    _chosen = i;
    _resolve(i == a.correct);
  }

  bool _onHardwareKey(KeyEvent event) {
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return false;
    return _onKey(_focus, event) == KeyEventResult.handled;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent)
      return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      _submit();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.backspace) {
      _key('⌫');
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      Navigator.of(context).maybePop();
      return KeyEventResult.handled;
    }
    final c = event.character;
    if (c == null) return KeyEventResult.ignored;
    final a = _puzzle.answer;
    if (a is ChoiceAnswer) {
      final n = int.tryParse(c);
      if (n != null && n >= 1 && n <= a.options.length) _choose(n - 1);
      return KeyEventResult.handled;
    }
    if (RegExp(r'^[0-9]$').hasMatch(c)) _key(c);
    if (c == '-') _key('−');
    if (c == '.' || c == ',') _key('.');
    return KeyEventResult.handled;
  }

  // ------------------------------------------------------------- layout

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final progress = _timed
        ? _elapsed / widget.config.seconds!
        : (_index + (_phase == _Phase.feedback ? 1 : 0)) / widget.config.length;
    final title = widget.player == null
        ? widget.config.title
        : '${widget.player} · ${widget.config.title}';
    return Focus(
      focusNode: _focus,
      autofocus: true,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              NavBar(
                title: title,
                leading: BarButton(
                  icon: CupertinoIcons.xmark,
                  onTap: () => Navigator.of(context).pop(),
                ),
                trailing: widget.state.showTimer || _timed
                    ? Glass(
                        capsule: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Text(
                          _clock(_timed ? _remaining.clamp(0, 999) : _elapsed),
                          style: Txt.headline(context).copyWith(
                            fontFeatures: tabular,
                            fontSize: 15,
                            color: _timed && _remaining <= 10
                                ? p.danger
                                : p.text,
                          ),
                        ),
                      )
                    : null,
              ),
              Readable(
                maxWidth: 520,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    height: 4,
                    decoration: ShapeDecoration(
                      color: p.fill,
                      shape: const StadiumBorder(),
                    ),
                    alignment: Alignment.centerLeft,
                    child: AnimatedFractionallySizedBox(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      widthFactor: progress.clamp(0.0, 1.0),
                      child: Container(
                        decoration: ShapeDecoration(
                          color: p.accent,
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Readable(
                  maxWidth: 560,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Pill(
                              _type.title,
                              color: _type.skill.color,
                              icon: _type.skill.icon,
                            ),
                            if (!_timed) ...[
                              const SizedBox(width: 8),
                              Text(
                                '${_index + 1} / ${widget.config.length}',
                                style: Txt.secondary(
                                  context,
                                ).copyWith(fontFeatures: tabular),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (_puzzle.instruction != null &&
                            _puzzle.reveal == null)
                          Text(
                            _puzzle.instruction!,
                            style: Txt.secondary(
                              context,
                            ).copyWith(fontSize: 14),
                            textAlign: TextAlign.center,
                          ),
                        Expanded(child: Center(child: _prompt(context))),
                        const SizedBox(height: 12),
                        _answerArea(context),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _prompt(BuildContext context) {
    final p = Palette.of(context);
    if (_phase == _Phase.reveal) {
      final steps = _puzzle.reveal!;
      final step = _revealStep >= 0 ? steps[_revealStep] : null;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('MEMORISE', style: Txt.caption(context)),
          const SizedBox(height: 18),
          SizedBox(
            height: steps.any((s) => s.builder != null) ? null : 90,
            child: Center(
              child: step == null
                  ? const SizedBox(height: 60)
                  : step.builder?.call(context) ??
                        Text(
                          step.text ?? '',
                          style: Txt.display(context, size: 56),
                        ),
            ),
          ),
          if (steps.length > 1) ...[
            const SizedBox(height: 18),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < steps.length; i++)
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i <= _revealStep ? p.accent : p.fill,
                    ),
                  ),
              ],
            ),
          ],
        ],
      );
    }
    final a = _puzzle.answer;
    if (a is InteractiveAnswer) {
      return KeyedSubtree(
        key: ValueKey(_index),
        child: a.builder(context, (ok) {
          if (_phase == _Phase.answer) _resolve(ok);
        }),
      );
    }
    if (_puzzle.visual != null) return _puzzle.visual!(context);
    final text = _puzzle.reveal != null
        ? (_puzzle.instruction ?? _puzzle.question)
        : _puzzle.question;
    return _QuestionText(text, key: ValueKey('q$_index'));
  }

  Widget _answerArea(BuildContext context) {
    final a = _puzzle.answer;
    if (a is InteractiveAnswer) return const SizedBox.shrink();
    final wrong = _phase == _Phase.feedback && _correct == false;
    if (a is ChoiceAnswer) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Choices(
            answer: a,
            enabled: _phase == _Phase.answer,
            chosen: _chosen,
            reveal: _phase == _Phase.feedback,
            onChoose: _choose,
          ),
          if (wrong && !_timed)
            _Feedback(puzzle: _puzzle, onContinue: _advance, showAnswer: false),
        ],
      );
    }
    final n = a as NumericAnswer;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _AnswerField(
          text: _input,
          correct: _correct,
          enabled: _phase == _Phase.answer,
        ),
        const SizedBox(height: 12),
        if (wrong && !_timed)
          _Feedback(puzzle: _puzzle, onContinue: _advance)
        else if (wrong)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text('Answer: ${n.value}', style: Txt.headline(context)),
          )
        else
          _Keypad(
            extra: n.decimal ? '.' : '−',
            onKey: _key,
            onSubmit: _submit,
            enabled: _phase == _Phase.answer && _input.isNotEmpty,
          ),
      ],
    );
  }

  String _clock(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

class _QuestionText extends StatelessWidget {
  const _QuestionText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final multiline = text.contains('\n');
    if (text.length > 60) {
      return SingleChildScrollView(
        child: Panel(
          padding: const EdgeInsets.all(20),
          child: Text(text, style: Txt.body(context).copyWith(height: 1.5)),
        ),
      );
    }
    final size = multiline
        ? 28.0
        : (text.length <= 12 ? 52.0 : (text.length <= 22 ? 36.0 : 26.0));
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Txt.display(
          context,
          size: size,
        ).copyWith(height: multiline ? 1.5 : 1.1),
      ),
    );
  }
}

/// The typed answer, shown large with no box, like Calculator's display.
class _AnswerField extends StatelessWidget {
  const _AnswerField({
    required this.text,
    required this.correct,
    required this.enabled,
  });

  final String text;
  final bool? correct;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final color = correct == null ? p.text : (correct! ? p.success : p.danger);
    return SizedBox(
      height: 64,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 150),
            style: Txt.display(context, size: 44).copyWith(color: color),
            child: Text(text.isEmpty ? '' : text.replaceFirst('-', '−')),
          ),
          if (correct == null && enabled)
            Container(
              width: 3,
              height: 40,
              margin: const EdgeInsets.only(left: 3),
              decoration: ShapeDecoration(
                color: p.accent,
                shape: const StadiumBorder(),
              ),
            ),
          if (correct != null) ...[
            const SizedBox(width: 10),
            Icon(
              correct!
                  ? CupertinoIcons.checkmark_circle_fill
                  : CupertinoIcons.xmark_circle_fill,
              color: color,
              size: 28,
            ),
          ],
        ],
      ),
    );
  }
}

/// iPhone-style number pad: soft white keys, no borders.
class _Keypad extends StatelessWidget {
  const _Keypad({
    required this.onKey,
    required this.onSubmit,
    required this.extra,
    required this.enabled,
  });

  final ValueChanged<String> onKey;
  final VoidCallback onSubmit;
  final String extra;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    Widget key(String k, {Widget? child, bool plain = false}) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Pressable(
          onTap: () => onKey(k),
          pressedOpacity: .55,
          pressedScale: .95,
          child: Container(
            height: 52,
            alignment: Alignment.center,
            decoration: plain
                ? null
                : squircle(
                    14,
                    color: p.raised,
                    shadows: p.dark
                        ? null
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: .13),
                              offset: const Offset(0, 1),
                            ),
                          ],
                  ),
            child:
                child ??
                Text(
                  k,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w400,
                    color: p.text,
                    letterSpacing: -0.5,
                  ),
                ),
          ),
        ),
      ),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: Column(
        children: [
          for (final row in const [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
          ])
            Row(children: [for (final k in row) key(k)]),
          Row(
            children: [
              key(extra, plain: true),
              key('0'),
              key(
                '⌫',
                plain: true,
                child: Icon(
                  CupertinoIcons.delete_left,
                  color: p.text,
                  size: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: SizedBox(
              width: double.infinity,
              child: Button(
                'Check',
                onTap: enabled ? onSubmit : null,
                height: 52,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Choices extends StatelessWidget {
  const _Choices({
    required this.answer,
    required this.enabled,
    required this.chosen,
    required this.reveal,
    required this.onChoose,
  });

  final ChoiceAnswer answer;
  final bool enabled;
  final int? chosen;
  final bool reveal;
  final ValueChanged<int> onChoose;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    Widget option(int i) {
      final isCorrect = i == answer.correct;
      var bg = p.surface;
      var fg = p.text;
      IconData? icon;
      if (reveal && isCorrect) {
        bg = p.success;
        fg = Colors.white;
        icon = CupertinoIcons.checkmark_alt;
      } else if (reveal && chosen == i) {
        bg = p.danger.withValues(alpha: .14);
        fg = p.danger;
        icon = CupertinoIcons.xmark;
      }
      final label = answer.options[i];
      final big = label.length <= 3;
      return Pressable(
        onTap: () {
          if (enabled) onChoose(i);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          constraints: BoxConstraints(
            minHeight: answer.render != null ? 104 : 56,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          alignment: Alignment.center,
          decoration: squircle(18, color: bg),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (answer.render != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: answer.render!(context, label, fg),
                )
              else
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: big
                        ? Txt.display(
                            context,
                            size: 26,
                          ).copyWith(color: fg, fontWeight: FontWeight.w500)
                        : Txt.body(
                            context,
                          ).copyWith(color: fg, fontWeight: FontWeight.w500),
                  ),
                ),
              if (icon != null) ...[
                const SizedBox(width: 8),
                Icon(icon, size: 18, color: fg),
              ],
            ],
          ),
        ),
      );
    }

    if (answer.compact) {
      return Row(
        children: [
          for (var i = 0; i < answer.options.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: option(i)),
          ],
        ],
      );
    }
    final twoCols =
        (answer.render != null ||
            answer.options.every((o) => o.length <= 14)) &&
        answer.options.length == 4;
    if (twoCols) {
      return Column(
        children: [
          for (var row = 0; row < 2; row++)
            Padding(
              padding: EdgeInsets.only(top: row == 0 ? 0 : 10),
              child: Row(
                children: [
                  Expanded(child: option(row * 2)),
                  const SizedBox(width: 10),
                  Expanded(child: option(row * 2 + 1)),
                ],
              ),
            ),
        ],
      );
    }
    return Column(
      children: [
        for (var i = 0; i < answer.options.length; i++)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
            child: SizedBox(width: double.infinity, child: option(i)),
          ),
      ],
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({
    required this.puzzle,
    required this.onContinue,
    this.showAnswer = true,
  });

  final Puzzle puzzle;
  final VoidCallback onContinue;
  final bool showAnswer;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: Column(
        children: [
          if (showAnswer &&
              !(puzzle.answer is ChoiceAnswer &&
                  (puzzle.answer as ChoiceAnswer).render != null))
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Answer  ',
                    style: Txt.secondary(context).copyWith(fontSize: 17),
                  ),
                  TextSpan(text: puzzle.correctText, style: Txt.title(context)),
                ],
              ),
            ),
          if (puzzle.explanation != null) ...[
            const SizedBox(height: 6),
            Text(
              puzzle.explanation!,
              style: Txt.secondary(context),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: Button('Continue', onTap: onContinue, height: 52),
          ),
        ],
      ),
    ),
  );
}
