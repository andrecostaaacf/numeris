import 'dart:math';

import 'package:flutter/widgets.dart';

/// The four families every challenge belongs to.
enum Skill { math, words, memory, focus, logic, spatial }

extension SkillText on Skill {
  String get label => switch (this) {
    Skill.math => 'Math',
    Skill.words => 'Words',
    Skill.spatial => 'Spatial',
    Skill.memory => 'Memory',
    Skill.focus => 'Focus',
    Skill.logic => 'Logic',
  };
}

/// One frame of a "memorise first" phase, shown before the question.
class RevealStep {
  const RevealStep({this.text, this.builder, this.ms = 1000});

  final String? text;
  final WidgetBuilder? builder;
  final int ms;
}

sealed class Answer {
  const Answer();
}

/// Typed on the number pad (or keyboard).
class NumericAnswer extends Answer {
  const NumericAnswer(
    this.value, {
    this.decimal = false,
    this.negative = false,
    this.exact = false,
  });

  final String value;
  final bool decimal;
  final bool negative;

  /// Compare as strings (digit span), not as numbers.
  final bool exact;

  bool accepts(String input) {
    if (exact) return input == value;
    final a = num.tryParse(input);
    final b = num.tryParse(value);
    if (a == null || b == null) return false;
    return (a - b).abs() < 1e-9;
  }
}

class ChoiceAnswer extends Answer {
  const ChoiceAnswer(
    this.options,
    this.correct, {
    this.compact = false,
    this.render,
  });

  final List<String> options;
  final int correct;

  /// Lay options out in one row (Yes / No, ← / →).
  final bool compact;

  /// Draws an option as a picture instead of text (matrices, rotations).
  final Widget Function(BuildContext context, String option, Color color)?
  render;
}

/// The puzzle draws its own board and reports when it is finished.
class InteractiveAnswer extends Answer {
  const InteractiveAnswer(this.builder, {this.solution = ''});

  final Widget Function(BuildContext context, void Function(bool) onDone)
  builder;
  final String solution;
}

class Puzzle {
  const Puzzle({
    required this.question,
    required this.answer,
    this.visual,
    this.instruction,
    this.reveal,
    this.explanation,
  });

  /// Plain-text form; shown large when there is no [visual].
  final String question;
  final Answer answer;
  final WidgetBuilder? visual;
  final String? instruction;
  final List<RevealStep>? reveal;
  final String? explanation;

  String get correctText => switch (answer) {
    NumericAnswer a => a.value,
    ChoiceAnswer a => a.render != null ? 'the picture' : a.options[a.correct],
    InteractiveAnswer a => a.solution,
  };
}

typedef Generator = Puzzle Function(Random r, int level);

class ChallengeType {
  const ChallengeType({
    required this.id,
    required this.title,
    required this.blurb,
    required this.skill,
    required this.icon,
    required this.generate,
    this.count = 10,
    this.quick = false,
  });

  final String id;
  final String title;
  final String blurb;
  final Skill skill;
  final IconData icon;
  final Generator generate;

  /// Puzzles in a normal session.
  final int count;

  /// Fast enough for the 60-second sprint.
  final bool quick;
}

// ---------------------------------------------------------------- helpers

int ri(Random r, int min, int max) => min + r.nextInt(max - min + 1);

T pick<T>(Random r, List<T> list) => list[r.nextInt(list.length)];

List<T> shuffled<T>(Random r, Iterable<T> items) => items.toList()..shuffle(r);

/// Builds a shuffled multiple-choice answer from a correct value and
/// candidate distractors (duplicates and the correct value are skipped).
ChoiceAnswer choices(
  Random r,
  String correct,
  Iterable<String> distractors, {
  int count = 4,
  bool compact = false,
  bool keepOrder = false,
  Widget Function(BuildContext, String, Color)? render,
}) {
  final options = <String>[correct];
  for (final d in distractors) {
    if (options.length >= count) break;
    if (!options.contains(d)) options.add(d);
  }
  if (!keepOrder) options.shuffle(r);
  return ChoiceAnswer(
    options,
    options.indexOf(correct),
    compact: compact,
    render: render,
  );
}

/// Yes / No / Can't tell, for deductions. [answer]: 0 yes, 1 no, 2 can't tell.
ChoiceAnswer yesNoCant(int answer) =>
    ChoiceAnswer(const ['Yes', 'No', "Can't tell"], answer, compact: true);

String capitalise(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

ChoiceAnswer yesNo(bool yes) =>
    ChoiceAnswer(const ['Yes', 'No'], yes ? 0 : 1, compact: true);

int gcd(int a, int b) => b == 0 ? a.abs() : gcd(b, a % b);

bool isPrime(int n) {
  if (n < 2) return false;
  for (var i = 2; i * i <= n; i++) {
    if (n % i == 0) return false;
  }
  return true;
}

String ordinal(int n) => switch (n) {
  1 => '1st',
  2 => '2nd',
  3 => '3rd',
  _ => '${n}th',
};
