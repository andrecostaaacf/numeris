import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../cards/cards.dart';
import '../core/app_state.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

const _cardColor = Color(0xFFFF2D55);

/// Entry point used on Today and in the Library.
class WordCardsRow extends StatelessWidget {
  const WordCardsRow({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) => ListRow(
    leading: const IconTile(CupertinoIcons.rectangle_on_rectangle, _cardColor),
    title: 'Word Cards',
    subtitle: 'Think, flip, next. English or Portuguese',
    onTap: () => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => CardsScreen(state: state))),
  );
}

void _play(
  BuildContext context,
  AppState state,
  CardLanguage language,
  CardPack pack, {
  bool replace = false,
}) {
  final route = MaterialPageRoute<void>(
    builder: (_) =>
        CardPlayScreen(state: state, language: language, pack: pack),
  );
  final nav = Navigator.of(context);
  replace ? nav.pushReplacement(route) : nav.push(route);
}

/// Language, which side shows first, and every pack opened so far.
class CardsScreen extends StatelessWidget {
  const CardsScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) {
      final p = Palette.of(context);
      final language = state.cardLanguage;
      final packs = state.cardPacks[language]!;
      final open = packs.where((k) => !k.finished).firstOrNull;
      final allDone = open == null && packs.length >= language.packCount;
      return Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              NavBar(
                leading: BarButton(
                  icon: CupertinoIcons.chevron_back,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
              Expanded(
                child: TabPage(
                  title: 'Word Cards',
                  subtitle:
                      '${packs.length} of ${language.packCount} packs opened',
                  children: [
                    Segmented<CardLanguage>(
                      value: language,
                      items: {for (final l in CardLanguage.values) l: l.label},
                      onChanged: state.setCardLanguage,
                    ),
                    const SizedBox(height: 10),
                    Segmented<bool>(
                      value: state.cardWordFirst,
                      items: const {
                        true: 'Word first',
                        false: 'Definition first',
                      },
                      onChanged: state.setCardWordFirst,
                    ),
                    const SizedBox(height: 20),
                    if (allDone)
                      Text(
                        'You have opened every pack in this language. Replay any of them below.',
                        style: Txt.secondary(context),
                        textAlign: TextAlign.center,
                      )
                    else
                      Button(
                        open != null
                            ? 'Continue Pack ${open.number}'
                            : packs.isEmpty
                            ? 'Start Pack 1'
                            : 'Next 10 Words',
                        icon: CupertinoIcons.play_fill,
                        onTap: () {
                          final pack = state.openNextPack(language);
                          if (pack != null) {
                            _play(context, state, language, pack);
                          }
                        },
                      ),
                    const SizedBox(height: 28),
                    if (packs.isNotEmpty)
                      Section(
                        header: 'Your packs',
                        inset: 16,
                        children: [
                          for (final k in packs.reversed)
                            ListRow(
                              title: 'Pack ${k.number}',
                              subtitle: language
                                  .pack(k.number)
                                  .take(3)
                                  .map((c) => c.word)
                                  .join(', '),
                              trailing: Text(
                                k.finished
                                    ? 'Played ${k.plays}×'
                                    : '${k.position} of $cardsPerPack',
                                style: Txt.secondary(
                                  context,
                                ).copyWith(color: p.tertiary),
                              ),
                              onTap: () => _play(context, state, language, k),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// One pack: tap to reveal, tap again for the next card. Nothing is scored.
class CardPlayScreen extends StatefulWidget {
  const CardPlayScreen({
    super.key,
    required this.state,
    required this.language,
    required this.pack,
  });

  final AppState state;
  final CardLanguage language;
  final CardPack pack;

  @override
  State<CardPlayScreen> createState() => _CardPlayScreenState();
}

class _CardPlayScreenState extends State<CardPlayScreen> {
  late final _cards = widget.language.pack(widget.pack.number);
  late final bool _firstRun = !widget.pack.finished;
  late final bool _wordFirst = widget.state.cardWordFirst;
  late int _index = _firstRun ? widget.pack.position : 0;
  bool _flipped = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent || ModalRoute.of(context)?.isCurrent != true) {
      return false;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      Navigator.of(context).maybePop();
    } else if (_done) {
      return false;
    } else if (key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.arrowRight) {
      _advance();
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      _back();
    } else {
      return false;
    }
    return true;
  }

  void _advance() {
    if (!_flipped) {
      setState(() => _flipped = true);
      return;
    }
    if (_index == _cards.length - 1) {
      setState(() => _done = true);
      widget.state.finishPack(widget.pack);
      return;
    }
    setState(() {
      _index++;
      _flipped = false;
    });
    if (_firstRun) widget.state.setPackPosition(widget.pack, _index);
  }

  void _back() {
    if (_flipped) {
      setState(() => _flipped = false);
    } else if (_index > 0) {
      setState(() => _index--);
      if (_firstRun) widget.state.setPackPosition(widget.pack, _index);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          NavBar(
            title: 'Pack ${widget.pack.number}',
            leading: BarButton(
              icon: CupertinoIcons.xmark,
              onTap: () => Navigator.of(context).pop(),
            ),
            trailing: _done
                ? null
                : Text(
                    '${_index + 1} / ${_cards.length}',
                    style: Txt.secondary(context),
                  ),
          ),
          Expanded(child: _done ? _summary(context) : _card(context)),
        ],
      ),
    ),
  );

  Widget _card(BuildContext context) {
    final card = _cards[_index];
    final l = widget.language;
    final hidden = _wordFirst ? 'Definition' : 'Word';
    final word = _Face(label: l.wordLabel, text: card.word, big: true);
    final definition = _Face(label: l.definitionLabel, text: card.definition);
    return Readable(
      maxWidth: 520,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 460),
                  child: Pressable(
                    onTap: _advance,
                    pressedOpacity: 1,
                    child: _FlipCard(
                      key: ValueKey(_index),
                      flipped: _flipped,
                      front: _wordFirst ? word : definition,
                      back: _wordFirst ? definition : word,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Button(
              !_flipped
                  ? 'Show $hidden'
                  : _index == _cards.length - 1
                  ? 'Finish Pack'
                  : 'Next Card',
              onTap: _advance,
            ),
          ],
        ),
      ),
    );
  }

  Widget _summary(BuildContext context) {
    final state = widget.state;
    final packs = state.cardPacks[widget.language]!;
    final more =
        packs.any((k) => !k.finished) ||
        packs.length < widget.language.packCount;
    return TabPage(
      title: 'Pack ${widget.pack.number} done',
      subtitle: 'Saved in your packs',
      children: [
        if (more) ...[
          Button(
            'Next 10 Words',
            icon: CupertinoIcons.play_fill,
            onTap: () {
              final next = state.openNextPack(widget.language);
              if (next != null) {
                _play(context, state, widget.language, next, replace: true);
              }
            },
          ),
          const SizedBox(height: 10),
        ],
        Row(
          children: [
            Expanded(
              child: Button(
                'Play Again',
                primary: false,
                onTap: () => _play(
                  context,
                  state,
                  widget.language,
                  widget.pack,
                  replace: true,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Button(
                'Done',
                primary: false,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Section(
          header: 'These 10 words',
          inset: 16,
          children: [
            for (final c in _cards)
              ListRow(title: c.word, subtitle: c.definition),
          ],
        ),
      ],
    );
  }
}

class _Face extends StatelessWidget {
  const _Face({required this.label, required this.text, this.big = false});

  final String label;
  final String text;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: squircle(
        34,
        color: p.surface,
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.dark ? .4 : .07),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            label.toUpperCase(),
            style: Txt.caption(context).copyWith(color: _cardColor),
          ),
          Expanded(
            child: Center(
              child: big
                  ? FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(text, style: Txt.display(context, size: 42)),
                    )
                  : Text(
                      text,
                      textAlign: TextAlign.center,
                      style: Txt.title(
                        context,
                      ).copyWith(fontSize: 24, height: 1.35),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Turns over around its vertical axis when [flipped] changes.
class _FlipCard extends StatelessWidget {
  const _FlipCard({
    super.key,
    required this.flipped,
    required this.front,
    required this.back,
  });

  final bool flipped;
  final Widget front;
  final Widget back;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: flipped ? 1 : 0),
    duration: const Duration(milliseconds: 380),
    curve: Curves.easeInOutCubic,
    builder: (context, t, _) {
      final showBack = t > .5;
      return Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, .0012)
          ..rotateY(pi * (showBack ? t - 1 : t)),
        child: showBack ? back : front,
      );
    },
  );
}
