import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/question_engine.dart';
import '../models/training.dart';
import 'result_screen.dart';

class TrainingScreen extends StatefulWidget {
  const TrainingScreen({
    super.key,
    required this.state,
    required this.config,
    this.reviewQuestions,
  });

  final AppState state;
  final TrainingConfig config;
  final List<MathQuestion>? reviewQuestions;

  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends State<TrainingScreen> {
  final _engine = QuestionEngine();
  final _wrong = <MathQuestion>[];
  Timer? _timer;
  late MathQuestion _question;
  late int _remaining;
  int _index = 0;
  int _correct = 0;
  int _elapsed = 0;
  String _input = '';
  bool? _lastCorrect;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _remaining = widget.config.seconds ?? 0;
    _question = _nextQuestion();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _elapsed++;
        if (widget.config.seconds != null) {
          _remaining--;
        }
      });
      if (_remaining <= 0 && widget.config.seconds != null) _finish();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final timed = widget.config.seconds != null;
    final progress = timed
        ? 1 - (_remaining / widget.config.seconds!)
        : _index / widget.config.questionCount;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.config.title),
        actions: [
          if (widget.state.showTimer)
            Padding(
              padding: const EdgeInsets.only(right: 18),
              child: Center(
                child: Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 19),
                    const SizedBox(width: 5),
                    Text(
                      timed ? '${_remaining}s' : _format(_elapsed),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(value: progress.clamp(0, 1), minHeight: 5),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const Spacer(),
                    Text(
                      timed
                          ? 'Question ${_index + 1}'
                          : '${_index + 1} of ${widget.config.questionCount}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 22),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 160),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(scale: animation, child: child),
                      ),
                      child: Text(
                        _question.prompt,
                        key: ValueKey(_index),
                        style: Theme.of(context).textTheme.displayMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Container(
                      width: double.infinity,
                      height: 70,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _lastCorrect == null
                            ? Theme.of(
                                context,
                              ).colorScheme.surfaceContainerHighest
                            : _lastCorrect!
                            ? const Color(0xFFDDF7EA)
                            : const Color(0xFFFFE3E3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _input.isEmpty ? '?' : _input,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: _lastCorrect == false
                                  ? const Color(0xFFC13D3D)
                                  : null,
                            ),
                      ),
                    ),
                    const Spacer(),
                    _NumberPad(
                      allowNegative: widget.config.difficulty == 3,
                      onKey: _key,
                      onDelete: () => setState(() {
                        if (_input.isNotEmpty)
                          _input = _input.substring(0, _input.length - 1);
                        _lastCorrect = null;
                      }),
                      onSubmit: _submit,
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _key(String value) {
    if (_input.length >= 7) return;
    setState(() {
      _lastCorrect = null;
      if (value == '-' && _input.isNotEmpty) return;
      _input += value;
    });
  }

  Future<void> _submit() async {
    final answer = int.tryParse(_input);
    if (answer == null) return;
    final correct = answer == _question.answer;
    if (widget.state.haptics) {
      correct ? HapticFeedback.selectionClick() : HapticFeedback.mediumImpact();
    }
    setState(() => _lastCorrect = correct);
    if (correct) {
      _correct++;
      if (widget.reviewQuestions != null)
        widget.state.resolveMistake(_question);
    } else {
      _wrong.add(_question);
    }
    await Future<void>.delayed(const Duration(milliseconds: 260));
    if (!mounted) return;
    _index++;
    if (widget.config.seconds == null &&
        _index >= widget.config.questionCount) {
      _finish();
      return;
    }
    setState(() {
      _question = _nextQuestion();
      _input = '';
      _lastCorrect = null;
    });
  }

  MathQuestion _nextQuestion() {
    final review = widget.reviewQuestions;
    if (review != null && review.isNotEmpty) {
      return review[_index.clamp(0, review.length - 1)];
    }
    return _engine.next(widget.config);
  }

  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    _timer?.cancel();
    final result = SessionResult(
      correct: _correct,
      total: _index,
      seconds: _elapsed,
    );
    widget.state.recordSession(result, _wrong);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) =>
            ResultScreen(result: result, title: widget.config.title),
      ),
    );
  }

  String _format(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

class _NumberPad extends StatelessWidget {
  const _NumberPad({
    required this.onKey,
    required this.onDelete,
    required this.onSubmit,
    required this.allowNegative,
  });
  final ValueChanged<String> onKey;
  final VoidCallback onDelete;
  final VoidCallback onSubmit;
  final bool allowNegative;

  @override
  Widget build(BuildContext context) {
    final keys = [
      '1',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
      allowNegative ? '-' : '',
      '0',
    ];
    return Column(
      children: [
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          childAspectRatio: 2.05,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: [
            ...keys.map(
              (key) => key.isEmpty
                  ? const SizedBox.shrink()
                  : FilledButton.tonal(
                      onPressed: () => onKey(key),
                      child: Text(
                        key,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
            ),
            FilledButton.tonal(
              onPressed: onDelete,
              child: const Icon(Icons.backspace_outlined),
            ),
          ],
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: onSubmit,
          icon: const Icon(Icons.check_rounded),
          label: const Text('Check answer'),
        ),
      ],
    );
  }
}
