import 'dart:math';

import 'boards.dart';
import 'puzzle.dart';
import 'words.dart';

const _nonsense = [
  'blips',
  'zorbs',
  'flents',
  'grubs',
  'quals',
  'trems',
  'vasks',
  'plonks',
  'dreebs',
  'mipps',
  'wugs',
  'snarfs',
  'tovs',
  'kibbles',
];

/// (premises, conclusion, answer) with A/B/C/D placeholders.
/// Answer: 0 = yes, 1 = no, 2 = can't tell.
const _syllogisms = <(List<String>, String, int, int)>[
  (['All A are B.', 'All B are C.'], 'All A are C.', 0, 1),
  (['All A are B.', 'All C are B.'], 'All A are C.', 2, 1),
  (['No A are B.', 'All C are A.'], 'No C are B.', 0, 1),
  (['All A are B.'], 'All B are A.', 2, 1),
  (['No A are B.'], 'No B are A.', 0, 1),
  (['Some A are B.', 'All B are C.'], 'Some A are C.', 0, 2),
  (['All A are B.', 'Some B are C.'], 'Some A are C.', 2, 2),
  (['All A are B.', 'No B are C.'], 'Some A are C.', 1, 2),
  (['Some A are B.', 'Some B are C.'], 'Some A are C.', 2, 2),
  (['All A are B.', 'No C are B.'], 'No A are C.', 0, 3),
  (['Some A are not B.', 'All C are B.'], 'Some A are not C.', 0, 3),
  (['No A are B.', 'Some C are A.'], 'Some C are not B.', 0, 3),
  (['All A are B.', 'All B are C.', 'All C are D.'], 'All A are D.', 0, 4),
  (['All A are B.', 'All B are C.', 'No D are C.'], 'Some A are D.', 1, 4),
  (['Some A are B.', 'No B are C.', 'All C are D.'], 'Some A are D.', 2, 4),
  (['All A are B.', 'Some C are not B.'], 'Some C are not A.', 0, 5),
  (['No A are B.', 'All C are B.', 'Some D are C.'], 'Some D are not A.', 0, 5),
  (['Some A are B.', 'All B are C.', 'No C are D.'], 'Some A are not D.', 0, 5),
];

Puzzle syllogism(Random r, int l) {
  final pool = _syllogisms.where((s) => s.$4 <= l).toList();
  final s = pick(r, pool);
  final w = shuffled(r, _nonsense).take(4).toList();
  String fill(String t) => t.replaceAllMapped(
    RegExp(r'\b([A-D])\b'),
    (m) => w['ABCD'.indexOf(m[1]!)],
  );
  return Puzzle(
    question:
        '${s.$1.map(fill).join('\n')}\n\nDoes it follow that: ${fill(s.$2)}',
    instruction: 'Assume the statements are true',
    answer: ChoiceAnswer(
      const ['Yes', 'No', "Can't tell"],
      s.$3 == 0 ? 0 : (s.$3 == 1 ? 1 : 2),
      compact: true,
    ),
    explanation: s.$3 == 2 ? 'The premises allow it either way.' : null,
  );
}

const _attributes = [
  ('taller', 'shorter', 'tallest', 'shortest'),
  ('older', 'younger', 'oldest', 'youngest'),
  ('faster', 'slower', 'fastest', 'slowest'),
  ('richer', 'poorer', 'richest', 'poorest'),
];

Puzzle ranking(Random r, int l) {
  final n = l <= 1 ? 3 : (l <= 3 ? 4 : 5);
  final people = shuffled(r, names).take(n).toList(); // index 0 ranks highest
  final a = pick(r, _attributes);
  final facts = <String>[];
  for (var i = 0; i < n - 1; i++) {
    facts.add(
      r.nextBool()
          ? '${people[i]} is ${a.$1} than ${people[i + 1]}.'
          : '${people[i + 1]} is ${a.$2} than ${people[i]}.',
    );
  }
  if (l >= 4) facts.add('${people[0]} is ${a.$1} than ${people[n - 1]}.');
  facts.shuffle(r);
  final kind = r.nextInt(l >= 3 ? 4 : 2);
  final (askText, idx) = switch (kind) {
    0 => ('Who is the ${a.$3}?', 0),
    1 => ('Who is the ${a.$4}?', n - 1),
    2 => ('Who is the second ${a.$3}?', 1),
    _ => ('Who is the second ${a.$4}?', n - 2),
  };
  return Puzzle(
    question: '${facts.join('\n')}\n\n$askText',
    answer: choices(r, people[idx], shuffled(r, people)),
    explanation: 'Order: ${people.join(' > ')}',
  );
}

Puzzle letterSequence(Random r, int l) {
  for (;;) {
    final kind = r.nextInt(min(5, l + 1));
    final start = r.nextInt(26);
    final steps = <int>[];
    late String why;
    switch (kind) {
      case 0:
        final k = ri(r, 1, 4);
        steps.addAll(List.filled(5, k));
        why = 'Skip ${k - 1} letter${k == 2 ? '' : 's'} each time';
      case 1:
        final k = ri(r, 1, 3);
        steps.addAll(List.filled(5, -k));
        why = 'Go back $k each time';
      case 2:
        steps.addAll([1, 2, 3, 4, 5]);
        why = 'The gap grows by one';
      case 3:
        final a = ri(r, 1, 3), b = ri(r, a + 1, 5);
        steps.addAll([a, b, a, b, a]);
        why = 'Alternate +$a and +$b';
      default:
        final a = ri(r, 3, 6), b = ri(r, 1, a - 1);
        steps.addAll([a, -b, a, -b, a]);
        why = 'Alternate +$a and −$b';
    }
    final seq = [start];
    for (final s in steps) {
      seq.add(seq.last + s);
    }
    if (seq.any((x) => x < 0 || x > 25)) continue;
    String c(int i) => String.fromCharCode(65 + i);
    final next = seq.last;
    final distractors = [
      next + 1,
      next - 1,
      next + 2,
      next - 2,
      next + 3,
    ].where((x) => x >= 0 && x <= 25).map(c);
    return Puzzle(
      question: '${seq.take(5).map(c).join('  ')}  ?',
      instruction: 'What letter comes next?',
      answer: choices(r, c(next), distractors, compact: true),
      explanation: why,
    );
  }
}

Puzzle oddOneOut(Random r, int l) {
  if (r.nextBool()) {
    final cats = shuffled(r, categories.keys);
    final group = shuffled(r, categories[cats[0]]!).take(4).toList();
    final odd = pick(r, categories[cats[1]]!);
    return Puzzle(
      question: 'Which one does not belong?',
      answer: choices(r, odd, group, count: 5),
      explanation: 'The others are ${cats[0]}',
    );
  }
  final rules = <(String, bool Function(int), int)>[
    ('even', (n) => n.isEven, 1),
    ('multiples of 3', (n) => n % 3 == 0, 1),
    ('square numbers', (n) => sqrt(n) == sqrt(n).roundToDouble(), 2),
    ('multiples of 7', (n) => n % 7 == 0, 2),
    ('prime', isPrime, 3),
    ('multiples of 9', (n) => n % 9 == 0, 3),
    ('cube numbers', (n) => _isCube(n), 4),
    (
      'numbers whose digits sum to 10',
      (n) =>
          n.toString().split('').map(int.parse).reduce((a, b) => a + b) == 10,
      4,
    ),
    (
      'palindromes',
      (n) => n.toString() == n.toString().split('').reversed.join(),
      5,
    ),
  ];
  final rule = pick(r, rules.where((x) => x.$3 <= l).toList());
  final top = 30 + l * 40;
  final members = shuffled(r, [
    for (var n = 2; n < top * 3; n++)
      if (rule.$2(n)) n,
  ]).take(4).toList();
  final maxMember = members.reduce(max);
  int odd;
  do {
    odd = ri(r, 2, maxMember + 5);
  } while (rule.$2(odd) || members.contains(odd));
  return Puzzle(
    question: 'Which one does not belong?',
    answer: choices(r, '$odd', members.map((m) => '$m'), count: 5),
    explanation: 'The others are ${rule.$1}',
  );
}

bool _isCube(int n) {
  final c = pow(n, 1 / 3).round();
  return c * c * c == n;
}

// ------------------------------------------------------------ knights

typedef _Claim = (
  String Function(String Function(int) name, int self),
  bool Function(List<bool> k),
);

List<_Claim> _claims(int n, int self, Random r) {
  final others = [
    for (var i = 0; i < n; i++)
      if (i != self) i,
  ];
  final o = pick(r, others);
  final o2 = pick(r, others);
  return [
    ((name, s) => '${name(o)} is a knave.', (k) => !k[o]),
    ((name, s) => '${name(o)} is a knight.', (k) => k[o]),
    (
      (name, s) => '${name(o)} and I are the same kind.',
      (k) => k[o] == k[self],
    ),
    (
      (name, s) => '${name(o)} and I are different kinds.',
      (k) => k[o] != k[self],
    ),
    ((name, s) => 'At least one of us is a knave.', (k) => k.contains(false)),
    (
      (name, s) => n == 2 ? 'We are both knaves.' : 'We are all knaves.',
      (k) => !k.contains(true),
    ),
    (
      (name, s) => 'Exactly one of us is a knight.',
      (k) => k.where((x) => x).length == 1,
    ),
    if (o2 != o)
      (
        (name, s) => '${name(o)} and ${name(o2)} are the same kind.',
        (k) => k[o] == k[o2],
      ),
  ];
}

Puzzle knightsAndKnaves(Random r, int l) {
  final n = l <= 3 ? 2 : 3;
  final people = shuffled(r, names).take(n).toList();
  String name(int i) => people[i];
  for (;;) {
    final speakers = l == 1 ? [0] : List.generate(n, (i) => i);
    final said = <int, _Claim>{
      for (final s in speakers) s: pick(r, _claims(n, s, r)),
    };
    final solutions = <List<bool>>[];
    for (var mask = 0; mask < 1 << n; mask++) {
      final k = List.generate(n, (i) => mask & (1 << i) != 0);
      if (said.entries.every((e) => e.value.$2(k) == k[e.key]))
        solutions.add(k);
    }
    if (solutions.length != 1) continue;
    final solution = solutions.single;
    String describe(List<bool> k) => [
      for (var i = 0; i < n; i++) '${people[i]} ${k[i] ? 'knight' : 'knave'}',
    ].join(' · ');
    final all = [
      for (var mask = 0; mask < 1 << n; mask++)
        List.generate(n, (i) => mask & (1 << i) != 0),
    ];
    final statements = said.entries
        .map((e) => '${people[e.key]}: “${e.value.$1(name, e.key)}”')
        .join('\n');
    return Puzzle(
      question: statements,
      instruction: 'Knights always tell the truth, knaves always lie',
      answer: choices(r, describe(solution), shuffled(r, all).map(describe)),
    );
  }
}

// ------------------------------------------------------------ sudoku

int _countSolutions(List<int> g, int n, int br, int bc, [int limit = 2]) {
  final i = g.indexOf(0);
  if (i < 0) return 1;
  final row = i ~/ n, col = i % n;
  var count = 0;
  for (var v = 1; v <= n; v++) {
    var ok = true;
    for (var j = 0; j < n && ok; j++) {
      if (g[row * n + j] == v || g[j * n + col] == v) ok = false;
    }
    final r0 = row - row % br, c0 = col - col % bc;
    for (var a = 0; a < br && ok; a++) {
      for (var b = 0; b < bc && ok; b++) {
        if (g[(r0 + a) * n + c0 + b] == v) ok = false;
      }
    }
    if (!ok) continue;
    g[i] = v;
    count += _countSolutions(g, n, br, bc, limit - count);
    g[i] = 0;
    if (count >= limit) break;
  }
  return count;
}

(List<int>, List<bool>) makeSudoku(
  Random r,
  int n,
  int br,
  int bc,
  int blanks,
) {
  // Valid base grid, then shuffle digits, rows within bands, bands, cols within stacks, stacks.
  final digits = shuffled(r, List.generate(n, (i) => i + 1));
  List<int> order(int groups, int size) => [
    for (final g in shuffled(r, List.generate(groups, (i) => i)))
      for (final x in shuffled(r, List.generate(size, (i) => i))) g * size + x,
  ];
  final rows = order(n ~/ br, br);
  final cols = order(n ~/ bc, bc);
  final solution = [
    for (final row in rows)
      for (final col in cols) digits[(bc * (row % br) + row ~/ br + col) % n],
  ];
  final grid = List.of(solution);
  var removed = 0;
  for (final i in shuffled(r, List.generate(n * n, (i) => i))) {
    if (removed >= blanks) break;
    final keep = grid[i];
    grid[i] = 0;
    if (_countSolutions(List.of(grid), n, br, bc) == 1) {
      removed++;
    } else {
      grid[i] = keep;
    }
  }
  return (solution, [for (final v in grid) v != 0]);
}

Puzzle miniSudoku(Random r, int l) {
  final big = l >= 3;
  final n = big ? 6 : 4;
  final br = 2, bc = big ? 3 : 2;
  final blanks = [0, 6, 10, 14, 19, 24][l];
  final (solution, givens) = makeSudoku(r, n, br, bc, blanks);
  return Puzzle(
    question: 'Mini sudoku ${n}×$n',
    answer: InteractiveAnswer(
      (context, done) => MiniSudoku(
        n: n,
        boxRows: br,
        boxCols: bc,
        solution: solution,
        givens: givens,
        onDone: done,
      ),
    ),
  );
}

// ------------------------------------------------------------ anagram

Puzzle anagram(Random r, int l) {
  final length = [0, 4, 5, 6, 6, 7][l];
  final word = pick(r, anagramWords[length]!);
  var letters = word.split('');
  do {
    letters = shuffled(r, letters);
  } while (letters.join() == word);
  return Puzzle(
    question: 'Unscramble ${letters.join()}',
    answer: InteractiveAnswer(
      (context, done) =>
          AnagramBoard(word: word, letters: letters, onDone: done),
      solution: word,
    ),
  );
}
