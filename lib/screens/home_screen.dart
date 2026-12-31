import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../challenges/catalog.dart';
import '../challenges/puzzle.dart';
import '../challenges/workouts.dart';
import '../core/app_state.dart';
import '../core/session.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'cards_screen.dart';
import 'duel_page.dart';
import 'progress_page.dart';
import 'session_screen.dart';
import 'settings_screen.dart';
import 'workouts_page.dart';

void startSession(BuildContext context, AppState state, SessionConfig config) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => SessionScreen(state: state, config: config),
    ),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state});

  final AppState state;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  static const _tabs = [
    ('Today', CupertinoIcons.sun_max, CupertinoIcons.sun_max_fill),
    (
      'Workouts',
      CupertinoIcons.rectangle_stack,
      CupertinoIcons.rectangle_stack_fill,
    ),
    (
      'Library',
      CupertinoIcons.square_grid_2x2,
      CupertinoIcons.square_grid_2x2_fill,
    ),
    ('Duel', CupertinoIcons.person_2, CupertinoIcons.person_2_fill),
    ('Progress', CupertinoIcons.chart_bar, CupertinoIcons.chart_bar_fill),
    ('Settings', CupertinoIcons.gear, CupertinoIcons.gear_solid),
  ];

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final page = switch (_tab) {
      0 => TodayPage(state: s, openTab: (t) => setState(() => _tab = t)),
      1 => WorkoutsPage(state: s),
      2 => LibraryPage(state: s),
      3 => DuelPage(state: s),
      4 => ProgressPage(state: s),
      _ => SettingsScreen(state: s),
    };
    void select(int t) => setState(() => _tab = t);
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth >= 820) {
          return Scaffold(
            body: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: SizedBox(
                    width: 232,
                    child: _Sidebar(
                      tabs: _tabs,
                      selected: _tab,
                      onSelect: select,
                    ),
                  ),
                ),
                Expanded(
                  child: SafeArea(
                    child: KeyedSubtree(key: ValueKey(_tab), child: page),
                  ),
                ),
              ],
            ),
          );
        }
        return Scaffold(
          body: Stack(
            children: [
              SafeArea(
                bottom: false,
                child: KeyedSubtree(key: ValueKey(_tab), child: page),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.only(bottom: 12),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _TabBar(
                          tabs: _tabs,
                          selected: _tab,
                          onSelect: select,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Floating glass sidebar, as in macOS Tahoe.
class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.tabs,
    required this.selected,
    required this.onSelect,
  });

  final List<(String, IconData, IconData)> tabs;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Glass(
      radius: 26,
      padding: const EdgeInsets.fromLTRB(10, 22, 10, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 22),
            child: Row(
              children: [
                IconTile(CupertinoIcons.sparkles, p.accent, size: 28),
                const SizedBox(width: 10),
                Text('Numeris', style: Txt.headline(context)),
              ],
            ),
          ),
          for (var i = 0; i < tabs.length; i++)
            Pressable(
              onTap: () => onSelect(i),
              pressedScale: 1,
              pressedOpacity: .6,
              child: Container(
                margin: const EdgeInsets.only(bottom: 2),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: i == selected ? squircle(12, color: p.fill) : null,
                child: Row(
                  children: [
                    Icon(
                      i == selected ? tabs[i].$3 : tabs[i].$2,
                      size: 18,
                      color: p.accent,
                    ),
                    const SizedBox(width: 11),
                    Text(
                      tabs[i].$1,
                      style: Txt.body(context).copyWith(
                        fontSize: 15,
                        fontWeight: i == selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              '${catalog.length} challenges',
              style: Txt.secondary(context).copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

/// Floating glass capsule tab bar, as in iOS 26.
class _TabBar extends StatelessWidget {
  const _TabBar({
    required this.tabs,
    required this.selected,
    required this.onSelect,
  });

  final List<(String, IconData, IconData)> tabs;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Glass(
      capsule: true,
      padding: const EdgeInsets.all(4),
      child: SizedBox(
        height: 58,
        child: Row(
          children: [
            for (var i = 0; i < tabs.length; i++)
              Expanded(
                child: Pressable(
                  onTap: () => onSelect(i),
                  pressedScale: .92,
                  pressedOpacity: .8,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    decoration: ShapeDecoration(
                      color: i == selected ? p.fill : Colors.transparent,
                      shape: const StadiumBorder(),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          i == selected ? tabs[i].$3 : tabs[i].$2,
                          size: 22,
                          color: i == selected ? p.accent : p.text,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tabs[i].$1,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.1,
                            color: i == selected ? p.accent : p.text,
                          ),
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

// ---------------------------------------------------------------- today

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
const _days = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

class TodayPage extends StatelessWidget {
  const TodayPage({super.key, required this.state, required this.openTab});

  final AppState state;
  final ValueChanged<int> openTab;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final now = DateTime.now();
    final daily = SessionConfig.dailyChallenges(
      now,
    ).map((id) => catalogById[id]!).toList();
    final dailyScore = state.daily[state.today];
    final r = Random(now.year * 1000 + now.month * 40 + now.day);
    final fresh = shuffled(r, catalog.where((c) => !daily.contains(c)))
      ..sort(
        (a, b) => (state.plays[a.id] ?? 0).compareTo(state.plays[b.id] ?? 0),
      );
    return TabPage(
      title: 'Today',
      subtitle:
          '${_days[now.weekday - 1]}, ${now.day} ${_months[now.month - 1]}',
      trailing: state.streak > 0
          ? Pill(
              '${state.streak} day${state.streak == 1 ? '' : 's'}',
              color: const Color(0xFFFF9500),
              icon: CupertinoIcons.flame_fill,
            )
          : null,
      children: [
        Panel(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Daily Workout', style: Txt.title(context)),
                        const SizedBox(height: 3),
                        Text(
                          'Same puzzles for everyone today — compare scores.',
                          style: Txt.secondary(context),
                        ),
                      ],
                    ),
                  ),
                  if (dailyScore != null)
                    Pill(
                      '$dailyScore%',
                      color: p.success,
                      icon: CupertinoIcons.checkmark_alt,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              for (final c in daily)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Row(
                    children: [
                      IconTile(c.icon, c.skill.color, size: 24),
                      const SizedBox(width: 11),
                      Expanded(child: Text(c.title, style: Txt.body(context))),
                      Text(c.skill.label, style: Txt.secondary(context)),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              Button(
                dailyScore == null ? 'Start Workout' : 'Play Again',
                primary: dailyScore == null,
                icon: CupertinoIcons.play_fill,
                onTap: () =>
                    startSession(context, state, SessionConfig.daily(now)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Section(
          header: 'Quick start',
          children: [
            WordCardsRow(state: state),
            ListRow(
              leading: const IconTile(
                CupertinoIcons.bolt_fill,
                Color(0xFFFF9500),
              ),
              title: '60-Second Sprint',
              subtitle: 'Quick-fire mix against the clock',
              onTap: () => startSession(context, state, SessionConfig.sprint()),
            ),
            ListRow(
              leading: const IconTile(
                CupertinoIcons.shuffle,
                Color(0xFF5856D6),
              ),
              title: 'Surprise Mix',
              subtitle: 'Eight random challenges',
              onTap: () =>
                  startSession(context, state, SessionConfig.surprise()),
            ),
            ListRow(
              leading: const IconTile(
                CupertinoIcons.person_2_fill,
                Color(0xFFFF2D55),
              ),
              title: 'Duel',
              subtitle: 'Same puzzles, two players, one winner',
              onTap: () => openTab(3),
            ),
          ],
        ),
        Section(
          header: 'Workouts for today',
          children: [
            for (final w in shuffled(r, workouts).take(3))
              WorkoutRow(state: state, workout: w),
            ListRow(
              leading: IconTile(
                CupertinoIcons.rectangle_stack_fill,
                p.secondary,
              ),
              title: 'All workouts',
              subtitle: '${workouts.length} mixes of words, numbers or both',
              onTap: () => openTab(1),
            ),
          ],
        ),
        Section(
          header: 'Try something new',
          children: [
            for (final c in fresh.take(3))
              ListRow(
                leading: IconTile(c.icon, c.skill.color),
                title: c.title,
                subtitle: c.blurb,
                onTap: () => showChallenge(context, state, c),
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- library

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key, required this.state});

  final AppState state;

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  Skill? _filter;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final skills = _filter == null ? Skill.values : [_filter!];
    return TabPage(
      title: 'Library',
      subtitle: '${catalog.length} challenges',
      children: [
        Wrap(
          runSpacing: 8,
          children: [
            for (final s in <Skill?>[null, ...Skill.values])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Pressable(
                  onTap: () => setState(() => _filter = s),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 8,
                    ),
                    decoration: ShapeDecoration(
                      color: _filter == s ? (s?.color ?? p.accent) : p.fill,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      s?.label ?? 'All',
                      style: Txt.secondary(context).copyWith(
                        fontWeight: FontWeight.w600,
                        color: _filter == s ? Colors.white : p.text,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 22),
        if (_filter == null || _filter == Skill.words)
          Section(
            header: 'Cards',
            children: [WordCardsRow(state: widget.state)],
          ),
        for (final skill in skills)
          Section(
            header: skill.label,
            children: [
              for (final c in catalog.where((c) => c.skill == skill))
                ListRow(
                  leading: IconTile(c.icon, skill.color),
                  title: c.title,
                  subtitle: c.blurb,
                  trailing: Text(
                    'Level ${widget.state.levelOf(c.id)}',
                    style: Txt.secondary(context).copyWith(color: p.tertiary),
                  ),
                  onTap: () => showChallenge(context, widget.state, c),
                ),
            ],
          ),
      ],
    );
  }
}

Future<void> showChallenge(
  BuildContext context,
  AppState state,
  ChallengeType c,
) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: Colors.transparent,
  isScrollControlled: true,
  builder: (sheetContext) =>
      _ChallengeSheet(state: state, type: c, parent: context),
);

class _ChallengeSheet extends StatefulWidget {
  const _ChallengeSheet({
    required this.state,
    required this.type,
    required this.parent,
  });

  final AppState state;
  final ChallengeType type;
  final BuildContext parent;

  @override
  State<_ChallengeSheet> createState() => _ChallengeSheetState();
}

class _ChallengeSheetState extends State<_ChallengeSheet> {
  late int _level = widget.state.levelOf(widget.type.id);

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = widget.type;
    final best = widget.state.best[c.id];
    final plays = widget.state.plays[c.id] ?? 0;
    return Readable(
      maxWidth: 520,
      alignment: Alignment.bottomCenter,
      child: Container(
        margin: const EdgeInsets.all(10),
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 22),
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
                  IconTile(c.icon, c.skill.color, size: 48),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.title, style: Txt.title(context)),
                        const SizedBox(height: 3),
                        Text(c.blurb, style: Txt.secondary(context)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  Pill(c.skill.label, color: c.skill.color),
                  Pill('${c.count} puzzles'),
                  if (plays > 0) Pill('Played $plays×'),
                  if (best != null) Pill('Best $best%'),
                ],
              ),
              const SizedBox(height: 20),
              Text('Level', style: Txt.headline(context)),
              const SizedBox(height: 8),
              Segmented<int>(
                value: _level,
                items: {for (var l = 1; l <= 5; l++) l: '$l'},
                onChanged: (v) => setState(() => _level = v),
              ),
              const SizedBox(height: 6),
              Text(
                'Score 80% or more to level up automatically.',
                style: Txt.secondary(context),
              ),
              const SizedBox(height: 20),
              Button(
                'Play',
                icon: CupertinoIcons.play_fill,
                onTap: () {
                  widget.state.setLevel(c.id, _level);
                  Navigator.of(context).pop();
                  startSession(
                    widget.parent,
                    widget.state,
                    SessionConfig.practice(c),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
