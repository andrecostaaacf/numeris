import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeMode;

import '../cards/cards.dart';
import '../challenges/catalog.dart';
import '../challenges/puzzle.dart';
import 'session.dart';
import 'persistence.dart';

class Mistake {
  const Mistake({
    required this.challenge,
    required this.question,
    required this.answer,
    this.explanation,
  });

  final String challenge;
  final String question;
  final String answer;
  final String? explanation;

  Map<String, Object?> toJson() => {
    'challenge': challenge,
    'question': question,
    'answer': answer,
    'explanation': explanation,
  };

  static Mistake? fromJson(Object? raw) {
    if (raw is! Map || raw['question'] is! String) return null;
    return Mistake(
      challenge: raw['challenge'] as String? ?? '',
      question: raw['question'] as String,
      answer: raw['answer'] as String? ?? '',
      explanation: raw['explanation'] as String?,
    );
  }
}

class AppState extends ChangeNotifier {
  static const _key = 'app_state';

  ThemeMode themeMode = ThemeMode.system;
  bool haptics = !kIsWeb;
  bool showTimer = true;
  int sessions = 0;
  int totalCorrect = 0;
  int totalAnswered = 0;
  int streak = 0;
  String? lastTrainingDay;

  final Map<String, int> levels = {};
  final Map<String, int> plays = {};
  final Map<String, int> best = {};
  final Map<String, int> skillCorrect = {};
  final Map<String, int> skillAnswered = {};
  final List<Mistake> mistakes = [];

  /// Daily workout results, by date key.
  final Map<String, int> daily = {};

  String player1 = 'Player 1';
  String player2 = 'Player 2';
  final Map<String, int> duelWins = {};

  // Word cards.
  CardLanguage cardLanguage = CardLanguage.english;
  bool cardWordFirst = true;
  final Map<CardLanguage, List<CardPack>> cardPacks = {
    for (final l in CardLanguage.values) l: [],
  };

  int get accuracy =>
      totalAnswered == 0 ? 0 : (totalCorrect * 100 / totalAnswered).round();

  int levelOf(String id) => levels[id] ?? 1;

  int skillAccuracy(Skill s) {
    final a = skillAnswered[s.name] ?? 0;
    return a == 0 ? -1 : ((skillCorrect[s.name] ?? 0) * 100 / a).round();
  }

  static String dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String get today => dayKey(DateTime.now());

  Future<void> load() async {
    try {
      final raw = await readValue(_key);
      if (raw == null || raw.isEmpty) return;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final mode = json['themeMode'] as String?;
      themeMode = ThemeMode.values.firstWhere(
        (m) => m.name == mode,
        orElse: () =>
            json['darkMode'] == true ? ThemeMode.dark : ThemeMode.system,
      );
      haptics = kIsWeb ? false : (json['haptics'] as bool? ?? true);
      showTimer = json['showTimer'] as bool? ?? true;
      sessions = json['sessions'] as int? ?? 0;
      totalCorrect = json['totalCorrect'] as int? ?? 0;
      totalAnswered = json['totalAnswered'] as int? ?? 0;
      streak = json['streak'] as int? ?? 0;
      lastTrainingDay = json['lastTrainingDay'] as String?;
      player1 = json['player1'] as String? ?? player1;
      player2 = json['player2'] as String? ?? player2;
      void readMap(String key, Map<String, int> into) {
        final m = json[key];
        if (m is Map) {
          for (final e in m.entries) {
            if (e.value is int) into['${e.key}'] = e.value as int;
          }
        }
      }

      readMap('levels', levels);
      readMap('plays', plays);
      readMap('best', best);
      readMap('skillCorrect', skillCorrect);
      readMap('skillAnswered', skillAnswered);
      readMap('daily', daily);
      readMap('duelWins', duelWins);
      cardLanguage =
          CardLanguage.values.asNameMap()[json['cardLanguage']] ??
          CardLanguage.english;
      cardWordFirst = json['cardWordFirst'] as bool? ?? true;
      final packs = json['cardPacks'];
      if (packs is Map) {
        for (final l in CardLanguage.values) {
          for (final raw in packs[l.name] as List<dynamic>? ?? const []) {
            final pack = CardPack.fromJson(raw, l);
            if (pack != null) cardPacks[l]!.add(pack);
          }
        }
      }
      for (final m in json['mistakes'] as List<dynamic>? ?? const []) {
        final parsed = Mistake.fromJson(m);
        if (parsed != null) mistakes.add(parsed);
      }
    } on Object {
      // Corrupt or unavailable storage should never prevent app startup.
    }
  }

  void setThemeMode(ThemeMode value) {
    themeMode = value;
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

  void setPlayers(String a, String b) {
    player1 = a.trim().isEmpty ? 'Player 1' : a.trim();
    player2 = b.trim().isEmpty ? 'Player 2' : b.trim();
    _changed();
  }

  void recordDuelWin(String? name) {
    if (name != null) duelWins[name] = (duelWins[name] ?? 0) + 1;
    _changed();
  }

  void setCardLanguage(CardLanguage value) {
    cardLanguage = value;
    _changed();
  }

  void setCardWordFirst(bool value) {
    cardWordFirst = value;
    _changed();
  }

  /// The pack to carry on with: the unfinished one, or a newly registered
  /// next one. Null when every pack has been played.
  CardPack? openNextPack(CardLanguage language) {
    final packs = cardPacks[language]!;
    for (final p in packs) {
      if (!p.finished) return p;
    }
    if (packs.length >= language.packCount) return null;
    final pack = CardPack(number: packs.length + 1, opened: today);
    packs.add(pack);
    _changed();
    return pack;
  }

  void setPackPosition(CardPack pack, int position) {
    pack.position = position;
    _changed();
  }

  void finishPack(CardPack pack) {
    pack.plays++;
    pack.position = 0;
    _changed();
  }

  void clearMistakes() {
    mistakes.clear();
    _changed();
  }

  /// Word card packs are deliberately kept: they are a permanent record.
  void clearProgress() {
    sessions = 0;
    totalCorrect = 0;
    totalAnswered = 0;
    streak = 0;
    lastTrainingDay = null;
    for (final m in [
      levels,
      plays,
      best,
      skillCorrect,
      skillAnswered,
      daily,
      duelWins,
    ]) {
      m.clear();
    }
    mistakes.clear();
    _changed();
  }

  /// Returns the new level when a practice session changed it.
  int? recordSession(
    SessionResult result, {
    bool adaptive = false,
    bool isDaily = false,
  }) {
    sessions++;
    totalCorrect += result.correct;
    totalAnswered += result.total;
    for (final item in result.items) {
      final skill = catalogById[item.challenge]?.skill.name;
      if (skill != null) {
        skillAnswered[skill] = (skillAnswered[skill] ?? 0) + 1;
        if (item.correct) skillCorrect[skill] = (skillCorrect[skill] ?? 0) + 1;
      }
      if (!item.correct && item.question.isNotEmpty) {
        mistakes.removeWhere((m) => m.question == item.question);
        mistakes.insert(
          0,
          Mistake(
            challenge: item.challenge,
            question: item.question,
            answer: item.answer,
            explanation: item.explanation,
          ),
        );
      }
    }
    if (mistakes.length > 60) mistakes.removeRange(60, mistakes.length);
    for (final id in result.items.map((i) => i.challenge).toSet()) {
      plays[id] = (plays[id] ?? 0) + 1;
    }
    if (isDaily) daily[today] = result.accuracy;

    int? newLevel;
    final ids = result.items.map((i) => i.challenge).toSet();
    if (adaptive && ids.length == 1 && result.total > 0) {
      final id = ids.single;
      best[id] = (best[id] ?? 0) > result.accuracy
          ? best[id]!
          : result.accuracy;
      final current = levelOf(id);
      if (result.accuracy >= 80 && current < 5) newLevel = current + 1;
      if (result.accuracy < 50 && current > 1) newLevel = current - 1;
      if (newLevel != null) levels[id] = newLevel;
    }
    _updateStreak();
    _changed();
    return newLevel;
  }

  void setLevel(String id, int level) {
    levels[id] = level.clamp(1, 5);
    _changed();
  }

  void _updateStreak() {
    final now = DateTime.now();
    final day = dayKey(now);
    if (lastTrainingDay == day) return;
    final yesterday = dayKey(now.subtract(const Duration(days: 1)));
    streak = lastTrainingDay == yesterday ? streak + 1 : 1;
    lastTrainingDay = day;
  }

  void _changed() {
    notifyListeners();
    _save();
  }

  Future<void> _save() async {
    final value = jsonEncode({
      'themeMode': themeMode.name,
      'haptics': haptics,
      'showTimer': showTimer,
      'sessions': sessions,
      'totalCorrect': totalCorrect,
      'totalAnswered': totalAnswered,
      'streak': streak,
      'lastTrainingDay': lastTrainingDay,
      'levels': levels,
      'plays': plays,
      'best': best,
      'skillCorrect': skillCorrect,
      'skillAnswered': skillAnswered,
      'daily': daily,
      'player1': player1,
      'player2': player2,
      'duelWins': duelWins,
      'cardLanguage': cardLanguage.name,
      'cardWordFirst': cardWordFirst,
      'cardPacks': {
        for (final e in cardPacks.entries)
          e.key.name: e.value.map((p) => p.toJson()).toList(),
      },
      'mistakes': mistakes.map((m) => m.toJson()).toList(),
    });
    try {
      await writeValue(_key, value);
    } on Object {
      // Keep the current session usable even if persistence is unavailable.
    }
  }
}
