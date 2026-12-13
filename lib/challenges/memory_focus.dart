import 'dart:math';

import 'package:flutter/material.dart';

import 'boards.dart';
import 'puzzle.dart';
import 'visuals.dart';
import 'words.dart';

// ---------------------------------------------------------------- memory

Puzzle digitSpan(Random r, int l) {
  final digits = List.generate(3 + l, (_) => ri(r, 0, 9));
  return Puzzle(
    question: digits.join(' '),
    instruction: 'Type the digits in order',
    reveal: [for (final d in digits) RevealStep(text: '$d', ms: 850)],
    answer: NumericAnswer(digits.join(), exact: true),
  );
}

Puzzle reverseSpan(Random r, int l) {
  final digits = List.generate(2 + l, (_) => ri(r, 0, 9));
  return Puzzle(
    question: digits.join(' '),
    instruction: 'Type the digits backwards',
    reveal: [for (final d in digits) RevealStep(text: '$d', ms: 900)],
    answer: NumericAnswer(digits.reversed.join(), exact: true),
  );
}

Puzzle tileMemory(Random r, int l) {
  final size = [0, 3, 4, 4, 5, 5][l];
  final count = [0, 3, 4, 6, 7, 9][l];
  final targets = shuffled(
    r,
    List.generate(size * size, (i) => i),
  ).take(count).toList();
  return Puzzle(
    question: 'Tile memory · $count tiles',
    answer: InteractiveAnswer(
      (context, done) => TileMemory(
        size: size,
        targets: targets,
        ordered: false,
        showMs: 1300 + count * 130,
        onDone: done,
      ),
    ),
  );
}

Puzzle tileSequence(Random r, int l) {
  final size = l <= 3 ? 3 : 4;
  final targets = <int>[];
  while (targets.length < 2 + l) {
    final t = r.nextInt(size * size);
    if (targets.isEmpty || targets.last != t) targets.add(t);
  }
  return Puzzle(
    question: 'Sequence · ${targets.length} steps',
    answer: InteractiveAnswer(
      (context, done) => TileMemory(
        size: size,
        targets: targets,
        ordered: true,
        showMs: 620,
        onDone: done,
      ),
    ),
  );
}

Puzzle wordRecall(Random r, int l) {
  final pool = shuffled(r, nouns);
  final shown = pool.take(3 + l).toList();
  final others = pool.skip(3 + l).take(3).toList();
  final askMissing = r.nextBool();
  final correct = askMissing ? others.first : pick(r, shown);
  final distractors = askMissing ? shuffled(r, shown) : others;
  return Puzzle(
    question: askMissing
        ? 'Which word was NOT in the list?'
        : 'Which word was in the list?',
    reveal: [
      RevealStep(
        builder: (_) => TextStack(shown, size: 22),
        ms: 900 * shown.length,
      ),
    ],
    answer: choices(r, correct, distractors),
    explanation: 'List: ${shown.join(', ')}',
  );
}

Puzzle pairsRecall(Random r, int l) {
  final k = 2 + l;
  final places = shuffled(r, cities).take(k).toList();
  final numbers = shuffled(
    r,
    List.generate(89, (i) => i + 10),
  ).take(k + 3).toList();
  final i = r.nextInt(k);
  return Puzzle(
    question: 'What number was next to ${places[i]}?',
    reveal: [
      RevealStep(
        builder: (_) => TextStack([
          for (var j = 0; j < k; j++) '${places[j]}   ${numbers[j]}',
        ], size: 22),
        ms: 1300 * k,
      ),
    ],
    answer: choices(
      r,
      '${numbers[i]}',
      shuffled(r, numbers.where((n) => n != numbers[i])).map((n) => '$n'),
    ),
  );
}

Puzzle orderRecall(Random r, int l) {
  final k = 3 + l;
  final items = shuffled(r, nouns).take(k).toList();
  final pos = r.nextInt(k);
  return Puzzle(
    question: 'Which word came ${ordinal(pos + 1)}?',
    reveal: [for (final w in items) RevealStep(text: w, ms: 950)],
    answer: choices(r, items[pos], shuffled(r, items)),
    explanation: items.join(' → '),
  );
}

// ---------------------------------------------------------------- focus

const _inks = <String, Color>{
  'red': Color(0xFFFF3B30),
  'blue': Color(0xFF007AFF),
  'green': Color(0xFF28A745),
  'orange': Color(0xFFFF9500),
  'purple': Color(0xFFAF52DE),
};

Puzzle stroop(Random r, int l) {
  final palette = _inks.keys.take(l >= 3 ? 5 : 4).toList();
  final word = pick(r, palette);
  final ink = pick(r, palette.where((c) => c != word).toList());
  final askWord = l >= 3 && r.nextInt(3) == 0;
  final correct = askWord ? word : ink;
  return Puzzle(
    question: '"$word" written in $ink',
    instruction: askWord
        ? 'What does the WORD say?'
        : 'What colour is the INK?',
    visual: (_) => InkWord(word, _inks[ink]!),
    answer: choices(
      r,
      correct,
      shuffled(r, [askWord ? ink : word, ...palette]),
    ),
  );
}

Puzzle schulte(Random r, int l) {
  final size = [0, 3, 4, 5, 5, 6][l];
  final layout = shuffled(r, List.generate(size * size, (i) => i + 1));
  return Puzzle(
    question: 'Schulte table ${size}×$size',
    answer: InteractiveAnswer(
      (context, done) => SchulteTable(size: size, layout: layout, onDone: done),
    ),
  );
}

const _glyphPairs = [
  [('O', 'Q'), ('E', 'F'), ('M', 'N'), ('C', 'G'), ('X', 'K')],
  [('6', '9'), ('b', 'd'), ('p', 'q'), ('8', 'B'), ('V', 'Y')],
  [('l', '1'), ('5', 'S'), ('0', 'O'), ('n', 'h'), ('rn', 'm')],
];

Puzzle oddGlyph(Random r, int l) {
  final size = [0, 4, 5, 6, 7, 8][l];
  final pair = pick(r, _glyphPairs[min(2, (l - 1) ~/ 2)]);
  final flip = r.nextBool();
  final common = flip ? pair.$2 : pair.$1;
  final odd = flip ? pair.$1 : pair.$2;
  final index = r.nextInt(size * size);
  return Puzzle(
    question: 'Find "$odd" among "$common"',
    instruction: 'Tap the one that is different',
    answer: InteractiveAnswer(
      (context, done) => OddGlyph(
        size: size,
        common: common,
        odd: odd,
        oddIndex: index,
        onDone: done,
      ),
      solution: odd,
    ),
  );
}

Puzzle flanker(Random r, int l) {
  final n = l <= 2 ? 5 : 7;
  final middle = r.nextBool();
  final congruent = r.nextInt(l <= 2 ? 2 : 3) == 0;
  final arrows = List.generate(n, (i) {
    if (i == n ~/ 2) return middle;
    if (l >= 4) return r.nextBool();
    return congruent ? middle : !middle;
  });
  return Puzzle(
    question: arrows.map((a) => a ? '→' : '←').join(' '),
    instruction: 'Which way does the MIDDLE arrow point?',
    answer: ChoiceAnswer(const ['←', '→'], middle ? 1 : 0, compact: true),
  );
}

Puzzle flashCount(Random r, int l) {
  final n = ri(r, 3 + l, 6 + l * 2);
  final cells = shuffled(r, List.generate(48, (i) => i)).take(n);
  final points = [
    for (final c in cells)
      Offset(
        ((c % 8) + r.nextDouble() * .5) / 8,
        ((c ~/ 8) + r.nextDouble() * .5) / 6,
      ),
  ];
  return Puzzle(
    question: 'How many dots were there?',
    reveal: [RevealStep(builder: (_) => DotField(points), ms: 1300 - l * 150)],
    answer: NumericAnswer('$n'),
  );
}

Puzzle symbolCount(Random r, int l) {
  final columns = 4 + l;
  final rows = 3 + l ~/ 2;
  final pool = Shape.values.take(l <= 2 ? 3 : (l <= 4 ? 4 : 5)).toList();
  final target = pick(r, pool);
  final shapes = List.generate(columns * rows, (_) => pick(r, pool));
  final count = shapes.where((s) => s == target).length;
  return Puzzle(
    question: 'Count the ${target.plural}',
    instruction: 'Count the ${target.plural}',
    visual: (_) => ShapeGrid(shapes, columns: columns),
    answer: NumericAnswer('$count'),
  );
}
