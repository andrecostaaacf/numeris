import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/training.dart';
import 'persistence.dart';

class AppState extends ChangeNotifier {
  static const _key = 'app_state';

  bool darkMode = false;
  bool haptics = !kIsWeb;
  bool showTimer = true;
  int sessions = 0;
  int totalCorrect = 0;
  int totalAnswered = 0;
  int streak = 0;
  String? lastTrainingDay;
  final List<MathQuestion> mistakes = [];

  int get accuracy =>
      totalAnswered == 0 ? 0 : (totalCorrect * 100 / totalAnswered).round();

  Future<void> load() async {
    try {
      final raw = await readValue(_key);
      if (raw == null || raw.isEmpty) return;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      darkMode = json['darkMode'] as bool? ?? false;
      haptics = kIsWeb ? false : (json['haptics'] as bool? ?? true);
      showTimer = json['showTimer'] as bool? ?? true;
      sessions = json['sessions'] as int? ?? 0;
      totalCorrect = json['totalCorrect'] as int? ?? 0;
      totalAnswered = json['totalAnswered'] as int? ?? 0;
      streak = json['streak'] as int? ?? 0;
      lastTrainingDay = json['lastTrainingDay'] as String?;
      mistakes.addAll(
        (json['mistakes'] as List<dynamic>? ?? []).map(
          (item) => MathQuestion.fromJson(item as Map<String, dynamic>),
        ),
      );
    } on Object {
      // Corrupt or unavailable storage should never prevent app startup.
    }
  }

  void setDarkMode(bool value) {
    darkMode = value;
    _changed();
  }

  void setHaptics(bool value) {
    haptics = value;
    _changed();
  }

  void setShowTimer(bool value) {
    showTimer = value;
    _changed();
  }

  void clearProgress() {
    sessions = 0;
    totalCorrect = 0;
    totalAnswered = 0;
    streak = 0;
    lastTrainingDay = null;
    mistakes.clear();
    _changed();
  }

  void recordSession(SessionResult result, List<MathQuestion> wrong) {
    sessions++;
    totalCorrect += result.correct;
    totalAnswered += result.total;
    for (final question in wrong) {
      if (!mistakes.any((item) => item.prompt == question.prompt)) {
        mistakes.add(question);
      }
    }
    if (mistakes.length > 100) mistakes.removeRange(0, mistakes.length - 100);
    _updateStreak();
    _changed();
  }

  void resolveMistake(MathQuestion question) {
    mistakes.removeWhere((item) => item.prompt == question.prompt);
    _changed();
  }

  void _updateStreak() {
    final now = DateTime.now();
    final today = _day(now);
    if (lastTrainingDay == today) return;
    final yesterday = _day(now.subtract(const Duration(days: 1)));
    streak = lastTrainingDay == yesterday ? streak + 1 : 1;
    lastTrainingDay = today;
  }

  String _day(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

  void _changed() {
    notifyListeners();
    _save();
  }

  Future<void> _save() async {
    final value = jsonEncode({
      'darkMode': darkMode,
      'haptics': haptics,
      'showTimer': showTimer,
      'sessions': sessions,
      'totalCorrect': totalCorrect,
      'totalAnswered': totalAnswered,
      'streak': streak,
      'lastTrainingDay': lastTrainingDay,
      'mistakes': mistakes.map((item) => item.toJson()).toList(),
    });
    try {
      await writeValue(_key, value);
    } on Object {
      // Keep the current session usable even if persistence is unavailable.
    }
  }
}
