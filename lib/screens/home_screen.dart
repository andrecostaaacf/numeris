import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../models/training.dart';
import '../widgets/mode_card.dart';
import 'settings_screen.dart';
import 'training_setup_screen.dart';
import 'training_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state});

  final AppState state;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      _TodayPage(state: widget.state),
      _ProgressPage(state: widget.state),
      SettingsScreen(state: widget.state),
    ];
    return Scaffold(
      body: SafeArea(child: pages[_tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            label: 'Train',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_rounded),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class _TodayPage extends StatelessWidget {
  const _TodayPage({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(Icons.functions_rounded, color: Colors.white),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NUMERIS',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                    ),
                  ),
                  Text('A sharper mind, one minute at a time'),
                ],
              ),
            ),
            _StreakChip(days: state.streak),
          ],
        ),
        const SizedBox(height: 28),
        Text(
          'Ready for a quick boost?',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          'Choose a workout and keep your mental arithmetic moving.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 22),
        ModeCard(
          title: '60-second boost',
          subtitle: 'Mixed arithmetic against the clock',
          icon: Icons.bolt_rounded,
          accent: const Color(0xFFFF8A4C),
          onTap: () => _open(
            context,
            const TrainingConfig(
              title: '60-second boost',
              operations: {
                MathOperation.addition,
                MathOperation.subtraction,
                MathOperation.multiplication,
                MathOperation.division,
              },
              difficulty: 2,
              questionCount: 999,
              seconds: 60,
            ),
          ),
        ),
        ModeCard(
          title: 'Daily challenge',
          subtitle: '20 questions that change every day',
          icon: Icons.calendar_today_rounded,
          accent: const Color(0xFF5F63E9),
          onTap: () => _open(
            context,
            const TrainingConfig(
              title: 'Daily challenge',
              operations: {
                MathOperation.addition,
                MathOperation.subtraction,
                MathOperation.multiplication,
                MathOperation.division,
              },
              difficulty: 2,
              questionCount: 20,
            ),
          ),
        ),
        ModeCard(
          title: 'Math tables',
          subtitle: 'Build automatic recall from 1 to 12',
          icon: Icons.grid_4x4_rounded,
          accent: const Color(0xFF26A980),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) =>
                  TrainingSetupScreen(state: state, tablesOnly: true),
            ),
          ),
        ),
        ModeCard(
          title: 'Personal training',
          subtitle: 'Choose operations, level, and length',
          icon: Icons.tune_rounded,
          accent: const Color(0xFFE4507E),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => TrainingSetupScreen(state: state),
            ),
          ),
        ),
        ModeCard(
          title: 'Mistakes workout',
          subtitle: state.mistakes.isEmpty
              ? 'No mistakes waiting—great work'
              : '${state.mistakes.length} questions ready to retry',
          icon: Icons.replay_circle_filled_rounded,
          accent: const Color(0xFF3F8DD7),
          enabled: state.mistakes.isNotEmpty,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => TrainingScreen(
                state: state,
                config: TrainingConfig(
                  title: 'Mistakes workout',
                  operations: MathOperation.values.toSet(),
                  questionCount: state.mistakes.length,
                ),
                reviewQuestions: List.of(state.mistakes),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _open(BuildContext context, TrainingConfig config) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TrainingScreen(state: state, config: config),
      ),
    );
  }
}

class _StreakChip extends StatelessWidget {
  const _StreakChip({required this.days});
  final int days;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFFFE9D7),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.local_fire_department_rounded,
          color: Color(0xFFF17635),
          size: 20,
        ),
        const SizedBox(width: 4),
        Text(
          '$days',
          style: const TextStyle(
            color: Color(0xFF8B431E),
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

class _ProgressPage extends StatelessWidget {
  const _ProgressPage({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Text(
        'Your progress',
        style: Theme.of(
          context,
        ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 8),
      const Text('A simple record of consistent practice.'),
      const SizedBox(height: 24),
      Row(
        children: [
          Expanded(
            child: _StatCard(
              label: 'Sessions',
              value: '${state.sessions}',
              icon: Icons.flag_rounded,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              label: 'Accuracy',
              value: '${state.accuracy}%',
              icon: Icons.gps_fixed_rounded,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _StatCard(
              label: 'Correct',
              value: '${state.totalCorrect}',
              icon: Icons.check_circle_rounded,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              label: 'Day streak',
              value: '${state.streak}',
              icon: Icons.local_fire_department_rounded,
            ),
          ),
        ],
      ),
      const SizedBox(height: 28),
      Text(
        'Keep going',
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.auto_graph_rounded, size: 36),
              const SizedBox(height: 14),
              Text(
                state.sessions == 0
                    ? 'Complete your first workout'
                    : 'Consistency beats intensity',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                state.sessions == 0
                    ? 'Your scores and streak will appear here.'
                    : 'A short daily session is enough to keep arithmetic facts fresh.',
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 18),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(label),
        ],
      ),
    ),
  );
}
