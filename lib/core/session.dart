import 'dart:math';

import '../challenges/catalog.dart';
import '../challenges/puzzle.dart';
import '../challenges/workouts.dart';

class SessionConfig {
  const SessionConfig({
    required this.title,
    required this.seed,
    this.plan,
    this.pool,
    this.count = 10,
    this.seconds,
    this.level,
    this.adaptive = false,
    this.isDaily = false,
  }) : assert(plan != null || pool != null);

  final String title;
  final int seed;

  /// A fixed challenge id per puzzle, in order.
  final List<String>? plan;

  /// Otherwise each puzzle picks randomly from this pool.
  final List<String>? pool;
  final int count;

  /// Time-boxed session (sprint); [count] is ignored.
  final int? seconds;

  /// Fixed level for every puzzle (daily, duel). Else each challenge's own.
  final int? level;
  final bool adaptive;
  final bool isDaily;

  int get length => plan?.length ?? count;

  /// One challenge, at the player's level, which adapts afterwards.
  factory SessionConfig.practice(ChallengeType type, {int? level}) =>
      SessionConfig(
        title: type.title,
        seed: Random().nextInt(1 << 31),
        plan: List.filled(type.count, type.id),
        level: level,
        adaptive: true,
      );

  factory SessionConfig.sprint() => SessionConfig(
    title: '60-Second Sprint',
    seed: Random().nextInt(1 << 31),
    pool: [
      for (final c in catalog)
        if (c.quick) c.id,
    ],
    seconds: 60,
    level: 2,
    count: 999,
  );

  factory SessionConfig.surprise() {
    final r = Random();
    final ids = shuffled(r, catalog.map((c) => c.id)).take(8).toList();
    return SessionConfig(
      title: 'Surprise Mix',
      seed: r.nextInt(1 << 31),
      plan: ids,
    );
  }

  /// A curated group. Timed ones draw from the pool until the clock stops;
  /// the others interleave [Workout.perChallenge] puzzles of each challenge.
  factory SessionConfig.workout(Workout w) {
    final r = Random();
    if (w.timed) {
      return SessionConfig(
        title: w.title,
        seed: r.nextInt(1 << 31),
        pool: w.challenges,
        seconds: w.seconds,
        level: w.level,
        count: 999,
      );
    }
    return SessionConfig(
      title: w.title,
      seed: r.nextInt(1 << 31),
      plan: [
        for (var i = 0; i < w.perChallenge; i++) ...shuffled(r, w.challenges),
      ],
      level: w.level,
    );
  }

  /// Same for everyone on the same date, so partners can compare.
  factory SessionConfig.daily(DateTime date) {
    final seed = date.year * 10000 + date.month * 100 + date.day;
    final ids = dailyChallenges(date);
    return SessionConfig(
      title: 'Daily Workout',
      seed: seed,
      plan: [
        for (final id in ids)
          ...List.filled(min(3, catalogById[id]!.count), id),
      ],
      level: 2 + seed % 2,
      isDaily: true,
    );
  }

  static List<String> dailyChallenges(DateTime date) {
    final r = Random(date.year * 10000 + date.month * 100 + date.day);
    final picks = <String>[];
    for (final skill in shuffled(r, Skill.values).take(5)) {
      picks.add(
        pick(
          r,
          catalog.where((c) => c.skill == skill && c.id != 'sudoku').toList(),
        ).id,
      );
    }
    return picks;
  }

  factory SessionConfig.duel({
    required int seed,
    String? challenge,
    required int rounds,
    required int level,
  }) {
    final r = Random(seed);
    return SessionConfig(
      title: challenge == null
          ? 'Duel · Mixed'
          : 'Duel · ${catalogById[challenge]!.title}',
      seed: seed,
      plan: challenge == null
          ? [
              for (var i = 0; i < rounds; i++)
                pick(r, catalog.where((c) => c.id != 'sudoku').toList()).id,
            ]
          : List.filled(rounds, challenge),
      level: level,
    );
  }
}

/// Deterministic stream of puzzles for a session.
class PuzzleSource {
  PuzzleSource(this.config, this.levelOf) : _r = Random(config.seed);

  final SessionConfig config;
  final int Function(String id) levelOf;
  final Random _r;
  final _seen = <String>{};
  int _index = 0;

  (ChallengeType, Puzzle) next() {
    final plan = config.plan;
    final id = plan != null
        ? plan[min(_index, plan.length - 1)]
        : pick(_r, config.pool!);
    final type = catalogById[id]!;
    final level = config.level ?? levelOf(id);
    var puzzle = type.generate(_r, level);
    for (var tries = 0; tries < 8 && !_seen.add(puzzle.question); tries++) {
      puzzle = type.generate(_r, level);
    }
    _index++;
    return (type, puzzle);
  }
}

class ItemResult {
  const ItemResult({
    required this.challenge,
    required this.correct,
    required this.question,
    required this.answer,
    this.explanation,
  });

  final String challenge;
  final bool correct;
  final String question;
  final String answer;
  final String? explanation;
}

class SessionResult {
  const SessionResult({required this.items, required this.seconds});

  final List<ItemResult> items;
  final int seconds;

  int get total => items.length;
  int get correct => items.where((i) => i.correct).length;
  int get accuracy => total == 0 ? 0 : (correct * 100 / total).round();
}
