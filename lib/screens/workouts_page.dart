import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../challenges/catalog.dart';
import '../challenges/puzzle.dart';
import '../challenges/workouts.dart';
import '../core/app_state.dart';
import '../core/session.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'home_screen.dart';

String workoutLength(Workout w) => w.timed
    ? '${w.seconds! ~/ 60} min'
    : '${w.challenges.length * w.perChallenge} puzzles';

class WorkoutsPage extends StatefulWidget {
  const WorkoutsPage({super.key, required this.state});

  final AppState state;

  @override
  State<WorkoutsPage> createState() => _WorkoutsPageState();
}

class _WorkoutsPageState extends State<WorkoutsPage> {
  Content? _filter;

  @override
  Widget build(BuildContext context) {
    bool shown(Workout w) => _filter == null || w.content == _filter;
    final exams = workouts.where((w) => w.timed && shown(w)).toList();
    final groups = [
      for (final c in Content.values)
        (
          c,
          workouts
              .where((w) => !w.timed && w.content == c && shown(w))
              .toList(),
        ),
    ].where((g) => g.$2.isNotEmpty);
    return TabPage(
      title: 'Workouts',
      subtitle: '${workouts.length} curated mixes',
      children: [
        Segmented<String>(
          value: _filter?.name ?? 'all',
          items: {
            'all': 'All',
            for (final c in Content.values) c.name: c.label,
          },
          onChanged: (v) => setState(
            () => _filter = v == 'all' ? null : Content.values.byName(v),
          ),
        ),
        const SizedBox(height: 22),
        if (exams.isNotEmpty)
          Section(
            header: 'Timed tests',
            footer:
                'Like a real aptitude test: as many as you can before time runs out.',
            children: [
              for (final w in exams)
                WorkoutRow(state: widget.state, workout: w),
            ],
          ),
        for (final (content, list) in groups)
          Section(
            header: switch (content) {
              Content.words => 'Words only',
              Content.numbers => 'Numbers only',
              Content.both => 'Words and numbers',
            },
            children: [
              for (final w in list) WorkoutRow(state: widget.state, workout: w),
            ],
          ),
      ],
    );
  }
}

class WorkoutRow extends StatelessWidget {
  const WorkoutRow({super.key, required this.state, required this.workout});

  final AppState state;
  final Workout workout;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return ListRow(
      leading: IconTile(workout.icon, workout.color),
      title: workout.title,
      subtitle: workout.blurb,
      trailing: Text(
        workoutLength(workout),
        style: Txt.secondary(context).copyWith(color: p.tertiary),
      ),
      onTap: () => showWorkout(context, state, workout),
    );
  }
}

Future<void> showWorkout(BuildContext context, AppState state, Workout w) =>
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _WorkoutSheet(state: state, workout: w, parent: context),
    );

class _WorkoutSheet extends StatelessWidget {
  const _WorkoutSheet({
    required this.state,
    required this.workout,
    required this.parent,
  });

  final AppState state;
  final Workout workout;
  final BuildContext parent;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final w = workout;
    final types = [for (final id in w.challenges) catalogById[id]!];
    return Readable(
      maxWidth: 520,
      alignment: Alignment.bottomCenter,
      child: Container(
        margin: const EdgeInsets.all(10),
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 22),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .86,
        ),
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
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.tertiary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  IconTile(w.icon, w.color, size: 48),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(w.title, style: Txt.title(context)),
                        const SizedBox(height: 3),
                        Text(w.blurb, style: Txt.secondary(context)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  Pill(w.content.label, color: w.color),
                  Pill(workoutLength(w)),
                  Pill(w.level == null ? 'Your levels' : 'Level ${w.level}'),
                ],
              ),
              const SizedBox(height: 18),
              Text('Includes', style: Txt.headline(context)),
              const SizedBox(height: 10),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      for (final c in types)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: Row(
                            children: [
                              IconTile(c.icon, c.skill.color, size: 24),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Text(c.title, style: Txt.body(context)),
                              ),
                              Text(
                                c.skill.label,
                                style: Txt.secondary(context),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Button(
                'Start',
                icon: CupertinoIcons.play_fill,
                onTap: () {
                  Navigator.of(context).pop();
                  startSession(parent, state, SessionConfig.workout(w));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
