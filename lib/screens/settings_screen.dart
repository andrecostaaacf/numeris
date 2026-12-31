import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../challenges/catalog.dart';
import '../core/app_state.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return TabPage(
      title: 'Settings',
      children: [
        Section(
          header: 'Appearance',
          children: [
            Padding(
              padding: const EdgeInsets.all(13),
              child: Segmented<ThemeMode>(
                value: state.themeMode,
                items: const {
                  ThemeMode.system: 'Automatic',
                  ThemeMode.light: 'Light',
                  ThemeMode.dark: 'Dark',
                },
                onChanged: state.setThemeMode,
              ),
            ),
          ],
        ),
        Section(
          header: 'Practice',
          children: [
            ListRow(
              leading: const IconTile(CupertinoIcons.timer, Color(0xFF8E8E93)),
              title: 'Show timer',
              trailing: CupertinoSwitch(
                value: state.showTimer,
                activeTrackColor: p.success,
                onChanged: state.setShowTimer,
              ),
            ),
            if (!kIsWeb)
              ListRow(
                leading: const IconTile(
                  CupertinoIcons.waveform,
                  Color(0xFF8E8E93),
                ),
                title: 'Haptic feedback',
                trailing: CupertinoSwitch(
                  value: state.haptics,
                  activeTrackColor: p.success,
                  onChanged: state.setHaptics,
                ),
              ),
          ],
          footer:
              'On a computer you can type answers, press Return to check, and 1–5 to pick an option.',
        ),
        Section(
          header: 'Data',
          footer: 'Everything is stored on this device only.',
          children: [
            ListRow(
              leading: const IconTile(CupertinoIcons.trash, Color(0xFFFF3B30)),
              title: 'Reset all progress',
              chevron: false,
              onTap: () => _confirmReset(context),
            ),
          ],
        ),
        Center(
          child: Text(
            'Numeris 2.0 · ${catalog.length} challenges · offline',
            style: Txt.secondary(context),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Reset all progress?'),
        content: const Text(
          'Scores, levels, streaks, duel wins and mistakes will be removed. Your word card packs are kept. This cannot be undone.',
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) state.clearProgress();
  }
}
