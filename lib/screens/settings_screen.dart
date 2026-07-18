import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../core/app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Text(
        'Settings',
        style: Theme.of(
          context,
        ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 24),
      Card(
        child: Column(
          children: [
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Dark mode'),
              subtitle: const Text('Use a darker colour palette'),
              value: state.darkMode,
              onChanged: state.setDarkMode,
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: const Icon(Icons.vibration_rounded),
              title: const Text('Haptic feedback'),
              subtitle: const Text('Feel taps and answer feedback'),
              value: state.haptics,
              onChanged: kIsWeb ? null : state.setHaptics,
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: const Icon(Icons.timer_outlined),
              title: const Text('Show timer'),
              subtitle: const Text('Display elapsed or remaining time'),
              value: state.showTimer,
              onChanged: state.setShowTimer,
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      Card(
        child: ListTile(
          leading: const Icon(Icons.delete_outline_rounded),
          title: const Text('Reset progress'),
          subtitle: const Text('Remove scores, streaks, and saved mistakes'),
          onTap: () => _confirmReset(context),
        ),
      ),
      const SizedBox(height: 24),
      const Center(child: Text('Numeris 1.0 · Private and offline')),
    ],
  );

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset all progress?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) state.clearProgress();
  }
}
