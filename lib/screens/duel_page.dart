import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../challenges/catalog.dart';
import '../core/app_state.dart';
import '../core/session.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'session_screen.dart';

class DuelPage extends StatefulWidget {
  const DuelPage({super.key, required this.state});

  final AppState state;

  @override
  State<DuelPage> createState() => _DuelPageState();
}

class _DuelPageState extends State<DuelPage> {
  late final _p1 = TextEditingController(text: widget.state.player1);
  late final _p2 = TextEditingController(text: widget.state.player2);
  String? _challenge;
  int _rounds = 8;
  int _level = 2;

  @override
  void dispose() {
    _p1.dispose();
    _p2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final p = Palette.of(context);
    final w1 = s.duelWins[s.player1] ?? 0, w2 = s.duelWins[s.player2] ?? 0;
    return TabPage(
      title: 'Duel',
      subtitle: 'Pass and play',
      children: [
        Panel(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: _Score(name: s.player1, wins: w1),
              ),
              Text('—', style: Txt.title(context).copyWith(color: p.tertiary)),
              Expanded(
                child: _Score(name: s.player2, wins: w2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 22),
          child: Text(
            'Both players get exactly the same puzzles. Most correct wins; time breaks ties.',
            style: Txt.secondary(context),
          ),
        ),
        Section(
          header: 'Players',
          inset: 16,
          children: [
            _NameRow(controller: _p1, label: 'First', onDone: _saveNames),
            _NameRow(controller: _p2, label: 'Second', onDone: _saveNames),
          ],
        ),
        Section(
          header: 'Match',
          children: [
            ListRow(
              leading: IconTile(
                _challenge == null
                    ? CupertinoIcons.shuffle
                    : catalogById[_challenge]!.icon,
                _challenge == null
                    ? const Color(0xFF5856D6)
                    : catalogById[_challenge]!.skill.color,
              ),
              title: _challenge == null
                  ? 'Mixed challenges'
                  : catalogById[_challenge]!.title,
              subtitle: 'Tap to change',
              onTap: _pickChallenge,
            ),
            Padding(
              padding: const EdgeInsets.all(13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Rounds', style: Txt.secondary(context)),
                  const SizedBox(height: 6),
                  Segmented<int>(
                    value: _rounds,
                    items: const {5: '5', 8: '8', 12: '12', 20: '20'},
                    onChanged: (v) => setState(() => _rounds = v),
                  ),
                  const SizedBox(height: 14),
                  Text('Level', style: Txt.secondary(context)),
                  const SizedBox(height: 6),
                  Segmented<int>(
                    value: _level,
                    items: {for (var l = 1; l <= 5; l++) l: '$l'},
                    onChanged: (v) => setState(() => _level = v),
                  ),
                ],
              ),
            ),
          ],
        ),
        Button('Start Duel', icon: CupertinoIcons.play_fill, onTap: _start),
      ],
    );
  }

  void _saveNames() => widget.state.setPlayers(_p1.text, _p2.text);

  Future<void> _pickChallenge() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ChallengePicker(selected: _challenge),
    );
    if (picked != null)
      setState(() => _challenge = picked == 'mixed' ? null : picked);
  }

  void _start() {
    _saveNames();
    final s = widget.state;
    final config = SessionConfig.duel(
      seed: Random().nextInt(1 << 31),
      challenge: _challenge,
      rounds: _rounds,
      level: _level,
    );
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _Handover(
          state: s,
          config: config,
          player: s.player1,
          other: s.player2,
        ),
      ),
    );
  }
}

class _Score extends StatelessWidget {
  const _Score({required this.name, required this.wins});

  final String name;
  final int wins;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text('$wins', style: Txt.display(context, size: 40)),
      const SizedBox(height: 2),
      Text(
        name,
        style: Txt.secondary(context),
        overflow: TextOverflow.ellipsis,
      ),
    ],
  );
}

class _NameRow extends StatelessWidget {
  const _NameRow({
    required this.controller,
    required this.label,
    required this.onDone,
  });

  final TextEditingController controller;
  final String label;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 4),
    child: Row(
      children: [
        SizedBox(
          width: 70,
          child: Text(
            label,
            style: Txt.secondary(context).copyWith(fontSize: 14),
          ),
        ),
        Expanded(
          child: TextField(
            controller: controller,
            onEditingComplete: onDone,
            onTapOutside: (_) {
              FocusManager.instance.primaryFocus?.unfocus();
              onDone();
            },
            style: Txt.body(context),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    ),
  );
}

class _ChallengePicker extends StatelessWidget {
  const _ChallengePicker({required this.selected});

  final String? selected;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Readable(
      maxWidth: 520,
      alignment: Alignment.bottomCenter,
      child: Container(
        margin: const EdgeInsets.fromLTRB(10, 60, 10, 10),
        decoration: squircle(
          34,
          color: p.bg,
          shadows: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .18),
              blurRadius: 40,
            ),
          ],
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            Section(
              children: [
                ListRow(
                  leading: const IconTile(
                    CupertinoIcons.shuffle,
                    Color(0xFF5856D6),
                  ),
                  title: 'Mixed challenges',
                  trailing: selected == null
                      ? Icon(
                          CupertinoIcons.checkmark_alt,
                          color: p.accent,
                          size: 18,
                        )
                      : null,
                  chevron: false,
                  onTap: () => Navigator.of(context).pop('mixed'),
                ),
              ],
            ),
            for (final c in catalog)
              Padding(
                padding: const EdgeInsets.only(bottom: 1),
                child: ListRow(
                  leading: IconTile(c.icon, c.skill.color),
                  title: c.title,
                  trailing: selected == c.id
                      ? Icon(
                          CupertinoIcons.checkmark_alt,
                          color: p.accent,
                          size: 18,
                        )
                      : null,
                  chevron: false,
                  onTap: () => Navigator.of(context).pop(c.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "Pass the device" screen between players.
class _Handover extends StatelessWidget {
  const _Handover({
    required this.state,
    required this.config,
    required this.player,
    required this.other,
    this.first,
  });

  final AppState state;
  final SessionConfig config;
  final String player;
  final String other;

  /// The first player's result, once they've played.
  final SessionResult? first;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          NavBar(
            title: config.title,
            leading: BarButton(
              icon: CupertinoIcons.xmark,
              onTap: () => Navigator.of(context).pop(),
            ),
          ),
          Expanded(
            child: Readable(
              maxWidth: 420,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      first == null ? 'ROUND ONE' : 'ROUND TWO',
                      textAlign: TextAlign.center,
                      style: Txt.caption(context),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$player’s turn',
                      textAlign: TextAlign.center,
                      style: Txt.largeTitle(context),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      first == null
                          ? '${config.length} puzzles. $other, no peeking.'
                          : '$other scored ${first!.correct} of ${first!.total}. Same puzzles — can you beat it?',
                      textAlign: TextAlign.center,
                      style: Txt.secondary(context).copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 32),
                    Button('I’m Ready', onTap: () => _play(context)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  void _play(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => SessionScreen(
          state: state,
          config: config,
          player: player,
          onFinished: (ctx, result) {
            Navigator.of(ctx).pushReplacement(
              MaterialPageRoute(
                builder: (_) => first == null
                    ? _Handover(
                        state: state,
                        config: config,
                        player: other,
                        other: player,
                        first: result,
                      )
                    : _DuelResult(
                        state: state,
                        config: config,
                        a: (other, first!),
                        b: (player, result),
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DuelResult extends StatefulWidget {
  const _DuelResult({
    required this.state,
    required this.config,
    required this.a,
    required this.b,
  });

  final AppState state;
  final SessionConfig config;
  final (String, SessionResult) a;
  final (String, SessionResult) b;

  @override
  State<_DuelResult> createState() => _DuelResultState();
}

class _DuelResultState extends State<_DuelResult> {
  String? _winner;

  @override
  void initState() {
    super.initState();
    final (an, ar) = widget.a;
    final (bn, br) = widget.b;
    if (ar.correct != br.correct) {
      _winner = ar.correct > br.correct ? an : bn;
    } else if (ar.seconds != br.seconds) {
      _winner = ar.seconds < br.seconds ? an : bn;
    }
    widget.state.recordDuelWin(_winner);
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    Widget column((String, SessionResult) x) => Expanded(
      child: Column(
        children: [
          if (x.$1 == _winner)
            const Icon(
              CupertinoIcons.rosette,
              color: Color(0xFFFF9500),
              size: 26,
            )
          else
            const SizedBox(height: 26),
          const SizedBox(height: 6),
          Text(
            x.$1,
            style: Txt.headline(context),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            '${x.$2.correct}/${x.$2.total}',
            style: Txt.display(context, size: 36),
          ),
          const SizedBox(height: 4),
          Text('${x.$2.seconds}s', style: Txt.secondary(context)),
        ],
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            NavBar(
              title: widget.config.title,
              trailing: BarButton(
                label: 'Done',
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: Readable(
                maxWidth: 460,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _winner == null ? 'A perfect tie' : '$_winner wins',
                        textAlign: TextAlign.center,
                        style: Txt.largeTitle(context),
                      ),
                      const SizedBox(height: 28),
                      Panel(
                        padding: const EdgeInsets.symmetric(vertical: 22),
                        child: Row(
                          children: [
                            column(widget.a),
                            Container(width: .7, height: 90, color: p.hairline),
                            column(widget.b),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      Button(
                        'Rematch',
                        icon: CupertinoIcons.arrow_clockwise,
                        onTap: () {
                          final c = widget.config;
                          final next = SessionConfig(
                            title: c.title,
                            seed: Random().nextInt(1 << 31),
                            plan: c.plan,
                            level: c.level,
                          );
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              // Swap who goes first in the rematch.
                              builder: (_) => _Handover(
                                state: widget.state,
                                config: next,
                                player: widget.b.$1,
                                other: widget.a.$1,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      Button(
                        'Done',
                        primary: false,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
