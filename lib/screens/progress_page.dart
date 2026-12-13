import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../challenges/catalog.dart';
import '../challenges/puzzle.dart';
import '../core/app_state.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final now = DateTime.now();
    final week = [for (var i = 6; i >= 0; i--) now.subtract(Duration(days: i))];
    return TabPage(
      title: 'Progress',
      children: [
        Row(
          children: [
            Expanded(child: _Tile('${state.sessions}', 'Sessions')),
            const SizedBox(width: 10),
            Expanded(child: _Tile('${state.accuracy}%', 'Accuracy')),
            const SizedBox(width: 10),
            Expanded(child: _Tile('${state.streak}', 'Day streak')),
          ],
        ),
        const SizedBox(height: 22),
        Section(
          header: 'Daily workouts',
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
              child: Row(
                children: [
                  for (final d in week)
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            const [
                              'M',
                              'T',
                              'W',
                              'T',
                              'F',
                              'S',
                              'S',
                            ][d.weekday - 1],
                            style: Txt.secondary(context),
                          ),
                          const SizedBox(height: 8),
                          _DayDot(score: state.daily[AppState.dayKey(d)]),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        Section(
          header: 'By skill',
          children: [
            for (final s in Skill.values)
              ListRow(
                leading: IconTile(s.icon, s.color),
                title: s.label,
                subtitle: '${state.skillAnswered[s.name] ?? 0} answered',
                trailing: SizedBox(
                  width: 120,
                  child: Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: state.skillAccuracy(s) < 0
                                ? 0
                                : state.skillAccuracy(s) / 100,
                            minHeight: 5,
                            backgroundColor: p.fill,
                            color: s.color,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 38,
                        child: Text(
                          state.skillAccuracy(s) < 0
                              ? '—'
                              : '${state.skillAccuracy(s)}%',
                          textAlign: TextAlign.right,
                          style: Txt.secondary(
                            context,
                          ).copyWith(fontFeatures: tabular),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        Section(
          header: 'Recent mistakes',
          footer: state.mistakes.isEmpty
              ? 'Missed questions appear here with their answers.'
              : null,
          children: [
            if (state.mistakes.isEmpty)
              const ListRow(title: 'Nothing to review')
            else ...[
              for (final m in state.mistakes.take(5)) _MistakeRow(m),
              if (state.mistakes.length > 5)
                ListRow(
                  title: 'See all ${state.mistakes.length}',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MistakesScreen(state: state),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: Txt.display(context, size: 28)),
        const SizedBox(height: 2),
        Text(label, style: Txt.secondary(context)),
      ],
    ),
  );
}

class _DayDot extends StatelessWidget {
  const _DayDot({required this.score});

  final int? score;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: score == null ? p.fill : p.success.withValues(alpha: .15),
        border: score == null ? null : Border.all(color: p.success, width: 1.2),
      ),
      child: score == null
          ? null
          : Text(
              '$score',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: p.success,
              ),
            ),
    );
  }
}

class _MistakeRow extends StatelessWidget {
  const _MistakeRow(this.m);

  final Mistake m;

  @override
  Widget build(BuildContext context) {
    final c = catalogById[m.challenge];
    return ListRow(
      leading: IconTile(
        c?.icon ?? CupertinoIcons.question,
        c?.skill.color ?? Palette.of(context).secondary,
        size: 26,
      ),
      title: m.question.replaceAll('\n', '  ·  '),
      subtitle: [
        if (m.answer.isNotEmpty) 'Answer: ${m.answer}',
        if (m.explanation != null) m.explanation!,
      ].join('\n'),
    );
  }
}

class MistakesScreen extends StatelessWidget {
  const MistakesScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          NavBar(
            title: 'Mistakes',
            leading: BarButton(
              icon: CupertinoIcons.chevron_left,
              label: 'Back',
              onTap: () => Navigator.of(context).pop(),
            ),
            trailing: BarButton(
              label: 'Clear',
              onTap: () {
                state.clearMistakes();
                Navigator.of(context).pop();
              },
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Readable(
                  child: Section(
                    children: [for (final m in state.mistakes) _MistakeRow(m)],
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
