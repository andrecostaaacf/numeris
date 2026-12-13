import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../challenges/catalog.dart';
import '../core/app_state.dart';
import '../core/session.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'session_screen.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.state,
    required this.config,
    required this.result,
    this.newLevel,
  });

  final AppState state;
  final SessionConfig config;
  final SessionResult result;
  final int? newLevel;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final misses = result.items.where((i) => !i.correct).toList();
    final headline = switch (result.accuracy) {
      100 => 'Flawless',
      >= 80 => 'Excellent',
      >= 60 => 'Good work',
      >= 40 => 'Keep at it',
      _ => 'A tough one',
    };
    final levelNote = newLevel == null
        ? null
        : (result.accuracy >= 80
              ? 'Level up — now level $newLevel'
              : 'Eased to level $newLevel');
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            NavBar(
              title: config.title,
              trailing: BarButton(
                label: 'Done',
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 36, 20, 32),
                children: [
                  Readable(
                    maxWidth: 520,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          headline,
                          textAlign: TextAlign.center,
                          style: Txt.largeTitle(context),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          config.seconds != null
                              ? '${result.correct} correct in ${config.seconds} seconds'
                              : '${result.correct} of ${result.total} correct',
                          textAlign: TextAlign.center,
                          style: Txt.secondary(context).copyWith(fontSize: 15),
                        ),
                        if (levelNote != null) ...[
                          const SizedBox(height: 12),
                          Center(
                            child: Pill(
                              levelNote,
                              color: p.accent,
                              icon: CupertinoIcons.arrow_up_right,
                            ),
                          ),
                        ],
                        const SizedBox(height: 28),
                        Panel(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          child: Row(
                            children: [
                              _Stat(
                                '${result.correct}/${result.total}',
                                'Correct',
                              ),
                              _Divider(),
                              _Stat('${result.accuracy}%', 'Accuracy'),
                              _Divider(),
                              _Stat(_time(result.seconds), 'Time'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        if (misses.isNotEmpty)
                          Section(
                            header: 'To review',
                            children: [
                              for (final m in misses.take(12))
                                ListRow(
                                  title: m.question.replaceAll('\n', '  ·  '),
                                  subtitle: [
                                    if (m.answer.isNotEmpty)
                                      'Answer: ${m.answer}',
                                    if (m.explanation != null) m.explanation!,
                                  ].join('\n'),
                                  leading: IconTile(
                                    catalogById[m.challenge]?.icon ??
                                        CupertinoIcons.question,
                                    catalogById[m.challenge]?.skill.color ??
                                        p.secondary,
                                    size: 26,
                                  ),
                                ),
                            ],
                          ),
                        Row(
                          children: [
                            Expanded(
                              child: Button(
                                'Done',
                                primary: false,
                                onTap: () => Navigator.of(context).pop(),
                              ),
                            ),
                            if (!config.isDaily) ...[
                              const SizedBox(width: 10),
                              Expanded(
                                child: Button(
                                  'Play again',
                                  icon: CupertinoIcons.arrow_clockwise,
                                  onTap: () =>
                                      Navigator.of(context).pushReplacement(
                                        MaterialPageRoute(
                                          builder: (_) => SessionScreen(
                                            state: state,
                                            config: _again(),
                                          ),
                                        ),
                                      ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  SessionConfig _again() {
    final ids = result.items.map((i) => i.challenge).toSet();
    if (config.seconds != null) return SessionConfig.sprint();
    if (config.adaptive && ids.length == 1)
      return SessionConfig.practice(catalogById[ids.single]!);
    return SessionConfig.surprise();
  }

  String _time(int s) =>
      s < 60 ? '${s}s' : '${s ~/ 60}m ${(s % 60).toString().padLeft(2, '0')}s';
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(value, style: Txt.display(context, size: 24)),
        const SizedBox(height: 2),
        Text(label, style: Txt.secondary(context)),
      ],
    ),
  );
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(width: .7, height: 36, color: Palette.of(context).hairline);
}
