import 'dart:math';

import 'package:flutter/widgets.dart';

import '../ui/theme.dart';
import 'puzzle.dart';
import 'words.dart';

// Aptitude-test reasoning (CCAT, Wonderlic, bank and civil-service exams)
// plus puzzles that mix words and numbers.

const _alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

String shiftWord(String w, int k) =>
    w.split('').map((c) => _alphabet[(_alphabet.indexOf(c) + k) % 26]).join();

// ---------------------------------------------------------------- coding

Puzzle codingDecoding(Random r, int l) {
  final pool = wordsOfLength(4, 3 + l);
  final words = shuffled(r, pool);
  final a = words[0], b = words[1];
  final int k = l <= 2 ? pick(r, [1, 2, 25]) : ri(r, 1, 4) * pick(r, [1, -1]);
  final reverse = l >= 4 && r.nextBool();
  String code(String w) {
    final s = shiftWord(w, k % 26 + 26);
    return reverse ? s.split('').reversed.join() : s;
  }

  final correct = code(b);
  final wrong =
      <String>{
          shiftWord(b, (k + 1) % 26 + 26),
          shiftWord(b, (k - 1) % 26 + 26),
          shiftWord(b, (-k) % 26 + 26),
          correct.split('').reversed.join(),
          shiftWord(b, (k + 2) % 26 + 26),
        }
        ..remove(correct)
        ..remove(b);
  return Puzzle(
    question: 'If $a is written as ${code(a)},\nhow is $b written?',
    instruction: 'Find the code',
    answer: choices(r, correct, shuffled(r, wrong)),
    explanation: reverse
        ? 'Each letter moves ${_moves(k)}, then the word is reversed'
        : 'Each letter moves ${_moves(k)}',
  );
}

/// Common words, upper case, with length in [lo, hi] (clamped to 4–7).
List<String> wordsOfLength(int lo, int hi) {
  final a = lo.clamp(4, 7), b = hi.clamp(4, 7);
  return {
    for (final e in anagramWords.entries)
      if (e.key >= a && e.key <= b) ...e.value,
    for (final w in nouns)
      if (w.length >= a && w.length <= b) w.toUpperCase(),
  }.toList();
}

String _moves(int k) {
  final f = k % 26;
  return f > 13 ? '${26 - f} back' : '$f forward';
}

int wordValue(String w) =>
    w.toUpperCase().split('').fold(0, (s, c) => s + _alphabet.indexOf(c) + 1);

Puzzle letterValues(Random r, int l) {
  final w = pick(r, wordsOfLength(2 + l, 3 + l));
  final letters = w.split('').map((c) => '$c=${_alphabet.indexOf(c) + 1}');
  return Puzzle(
    question: w,
    instruction: 'A = 1, B = 2 … Z = 26. Add up the letters.',
    answer: NumericAnswer('${wordValue(w)}'),
    explanation: letters.join(' + '),
  );
}

Puzzle alphabetPosition(Random r, int l) {
  final kind = r.nextInt(l <= 2 ? 2 : 4);
  late String q;
  late int target;
  switch (kind) {
    case 0:
      final from = ri(r, 0, 18);
      final n = ri(r, 2, 3 + l);
      if (from + n > 25) return alphabetPosition(r, l);
      q = 'Which letter is $n after ${_alphabet[from]}?';
      target = from + n;
    case 1:
      final from = ri(r, 7, 25);
      final n = ri(r, 2, 3 + l);
      if (from - n < 0) return alphabetPosition(r, l);
      q = 'Which letter is $n before ${_alphabet[from]}?';
      target = from - n;
    case 2:
      final n = ri(r, 3, 12);
      q = 'Which is the ${ordinal(n)} letter from the end of the alphabet?';
      target = 26 - n;
    default:
      final a = ri(r, 1, 12), b = ri(r, 1, 12);
      if (a + b > 26) return alphabetPosition(r, l);
      q = '${_alphabet[a - 1]} + ${_alphabet[b - 1]} = ?';
      target = a + b - 1;
  }
  final near = [
    for (final d in [1, -1, 2, -2, 3])
      if (target + d >= 0 && target + d < 26) _alphabet[target + d],
  ];
  return Puzzle(
    question: q,
    instruction: kind == 3
        ? 'Letters are worth their position: A = 1, B = 2 …'
        : null,
    answer: choices(r, _alphabet[target], near),
    explanation: '${_alphabet[target]} is letter ${target + 1}',
  );
}

// ---------------------------------------------------------------- family

const _female = [
  'Anna',
  'Sofia',
  'Marta',
  'Ines',
  'Clara',
  'Rita',
  'Laura',
  'Joana',
];
const _male = [
  'Tomás',
  'Pedro',
  'Rui',
  'Miguel',
  'João',
  'Hugo',
  'David',
  'Nuno',
];

/// (relation chain, answer, subject must be: 'm', 'f' or '')
const familyChains = <(String, String, String)>[
  ("father's brother", 'uncle', ''),
  ("mother's sister", 'aunt', ''),
  ("mother's brother", 'uncle', ''),
  ("mother's father", 'grandfather', ''),
  ("father's mother", 'grandmother', ''),
  ("brother's son", 'nephew', ''),
  ("sister's daughter", 'niece', ''),
  ("son's son", 'grandson', ''),
  ("daughter's daughter", 'granddaughter', ''),
  ("father's brother's son", 'cousin', ''),
  ("mother's sister's daughter", 'cousin', ''),
  ("wife's mother", 'mother-in-law', 'm'),
  ("husband's father", 'father-in-law', 'f'),
  ("sister's husband", 'brother-in-law', ''),
  ("husband's sister", 'sister-in-law', 'f'),
  ("son's wife", 'daughter-in-law', ''),
  ("daughter's husband", 'son-in-law', ''),
  ("father's father's father", 'great-grandfather', ''),
  ("mother's mother's mother", 'great-grandmother', ''),
  ("brother's father", 'father', ''),
  ("sister's mother", 'mother', ''),
  ("father's only son", 'himself', 'm'),
  ("mother's only daughter", 'herself', 'f'),
  ("aunt's daughter", 'cousin', ''),
  ("brother's wife's son", 'nephew', ''),
];

const _relations = [
  'uncle',
  'aunt',
  'grandfather',
  'grandmother',
  'nephew',
  'niece',
  'cousin',
  'grandson',
  'granddaughter',
  'brother',
  'sister',
  'father',
  'mother',
  'mother-in-law',
  'father-in-law',
  'brother-in-law',
  'sister-in-law',
  'daughter-in-law',
  'son-in-law',
  'great-grandfather',
  'great-grandmother',
  'son',
  'daughter',
  'himself',
  'herself',
];

/// Plausible confusions per answer, tried before random ones.
const _familyTraps = <String, List<String>>{
  'uncle': ['cousin', 'grandfather', 'brother'],
  'aunt': ['cousin', 'grandmother', 'sister'],
  'cousin': ['nephew', 'niece', 'brother'],
  'nephew': ['cousin', 'son', 'grandson'],
  'niece': ['cousin', 'daughter', 'granddaughter'],
  'grandfather': ['uncle', 'father', 'great-grandfather'],
  'grandmother': ['aunt', 'mother', 'great-grandmother'],
  'father': ['uncle', 'grandfather', 'brother'],
  'mother': ['aunt', 'grandmother', 'sister'],
  'brother': ['cousin', 'uncle', 'nephew'],
  'himself': ['brother', 'father', 'son'],
  'herself': ['sister', 'mother', 'daughter'],
};

Puzzle family(Random r, int l) {
  final pool = l <= 2 ? familyChains.take(10).toList() : familyChains;
  final c = pick(r, pool);
  final female = c.$3 == 'f' || (c.$3 == '' && r.nextBool());
  final name = pick(r, female ? _female : _male);
  var answer = c.$2;
  if (answer == 'himself' || answer == 'herself')
    answer = female ? 'herself' : 'himself';
  final traps = _familyTraps[answer] ?? const <String>[];
  return Puzzle(
    question: "Who is $name's ${c.$1}?",
    instruction: 'Family relations',
    answer: choices(r, answer, [...traps, ...shuffled(r, _relations)]),
    explanation: answer.endsWith('self')
        ? "$name's ${c.$1} is $name"
        : "$name's ${c.$1} is $name's $answer",
  );
}

// ---------------------------------------------------------------- directions

const _compass = ['north', 'east', 'south', 'west'];

Puzzle directions(Random r, int l) {
  final kind = r.nextInt(2);
  if (kind == 0) {
    var facing = r.nextInt(4);
    final start = facing;
    final steps = <String>[];
    for (var i = 0; i < 1 + l; i++) {
      final t = r.nextInt(l >= 3 ? 3 : 2);
      steps.add(['turn right', 'turn left', 'turn around'][t]);
      facing = (facing + [1, 3, 2][t]) % 4;
    }
    return Puzzle(
      question: 'You face ${_compass[start]}, then ${steps.join(', ')}.',
      instruction: 'Which way are you facing now?',
      answer: ChoiceAnswer(const ['North', 'East', 'South', 'West'], facing),
    );
  }
  // Walk and measure the straight-line distance.
  for (;;) {
    var x = 0, y = 0, facing = r.nextInt(4);
    final legs = 2 + min(l, 3);
    final text = <String>[];
    for (var i = 0; i < legs; i++) {
      if (i > 0) {
        final right = r.nextBool();
        facing = (facing + (right ? 1 : 3)) % 4;
        text.add('turn ${right ? 'right' : 'left'}');
      }
      final d = ri(r, 1, 4 + l);
      if (i == 0) text.add('walk $d m ${_compass[facing]}');
      if (i > 0) text.add('walk $d m');
      x += [0, d, 0, -d][facing];
      y += [d, 0, -d, 0][facing];
    }
    final dist2 = x * x + y * y;
    final dist = sqrt(dist2).round();
    if (dist * dist != dist2 || dist == 0) continue;
    if (l <= 2 && x != 0 && y != 0) continue;
    final q = capitalise(text.join(', '));
    return Puzzle(
      question: '$q.',
      instruction: 'How far are you from where you started, in metres?',
      answer: NumericAnswer('$dist'),
      explanation: x != 0 && y != 0
          ? '${x.abs()} m across and ${y.abs()} m up/down: √(${x * x} + ${y * y}) = $dist'
          : 'You end $dist m from the start',
    );
  }
}

// ---------------------------------------------------------------- inequality

/// (symbol, direction, strict)
const _ops = [
  ('>', 1, true),
  ('≥', 1, false),
  ('=', 0, false),
  ('<', -1, true),
  ('≤', -1, false),
];

Puzzle inequality(Random r, int l) {
  final letters = shuffled(
    r,
    'ABCDEFGHJKMPRSTWXZ'.split(''),
  ).take(2 + min(l, 3)).toList();
  final chain = [for (var i = 0; i < letters.length - 1; i++) pick(r, _ops)];
  // Mostly one-directional chains, which are decidable; sometimes mixed.
  if (r.nextInt(3) > 0) {
    final dir = pick(r, [1, -1]);
    for (var i = 0; i < chain.length; i++) {
      if (chain[i].$2 == -dir) {
        chain[i] = _ops.firstWhere((o) => o.$2 == dir && o.$3 == chain[i].$3);
      }
    }
  }
  final dirs = chain.map((o) => o.$2).where((d) => d != 0).toSet();
  final mixed = dirs.length > 1;
  final dir = dirs.isEmpty ? 0 : dirs.first;
  final strict = chain.any((o) => o.$3);
  final first = letters.first, last = letters.last;
  final ask = pick(r, ['>', '<', '=']);
  int answer; // 0 yes, 1 no, 2 can't tell
  if (mixed) {
    answer = 2;
  } else if (dir == 0) {
    answer = ask == '=' ? 0 : 1;
  } else {
    final askDir = ask == '>' ? 1 : (ask == '<' ? -1 : 0);
    if (askDir == dir) {
      answer = strict ? 0 : 2;
    } else if (askDir == 0) {
      answer = strict ? 1 : 2;
    } else {
      answer = 1;
    }
  }
  final statement = StringBuffer(letters.first);
  for (var i = 0; i < chain.length; i++) {
    statement.write(' ${chain[i].$1} ${letters[i + 1]}');
  }
  return Puzzle(
    question: '$statement\n\nIs $first $ask $last?',
    instruction: 'Only use what is given',
    answer: yesNoCant(answer),
  );
}

// ---------------------------------------------------------------- if-then

/// (rule, P happened, P didn't, Q happened, Q didn't, ask P?, ask Q?)
const _conditionals = [
  (
    'If it rains, the match is cancelled.',
    'It rained.',
    'It did not rain.',
    'The match was cancelled.',
    'The match was not cancelled.',
    'Did it rain?',
    'Was the match cancelled?',
  ),
  (
    'If the alarm rings, Rita wakes up.',
    'The alarm rang.',
    'The alarm did not ring.',
    'Rita woke up.',
    'Rita did not wake up.',
    'Did the alarm ring?',
    'Did Rita wake up?',
  ),
  (
    'If Hugo studies, he passes the exam.',
    'Hugo studied.',
    'Hugo did not study.',
    'Hugo passed.',
    'Hugo did not pass.',
    'Did Hugo study?',
    'Did Hugo pass?',
  ),
  (
    'If the plant is watered, it grows.',
    'The plant was watered.',
    'The plant was not watered.',
    'The plant grew.',
    'The plant did not grow.',
    'Was the plant watered?',
    'Did the plant grow?',
  ),
  (
    'If you press the button, the door opens.',
    'You pressed the button.',
    'You did not press the button.',
    'The door opened.',
    'The door did not open.',
    'Did you press the button?',
    'Did the door open?',
  ),
  (
    'If the lake freezes, the boats stay in.',
    'The lake froze.',
    'The lake did not freeze.',
    'The boats stayed in.',
    'The boats went out.',
    'Did the lake freeze?',
    'Did the boats stay in?',
  ),
  (
    'If Marta is in Lisbon, she is in Portugal.',
    'Marta is in Lisbon.',
    'Marta is not in Lisbon.',
    'Marta is in Portugal.',
    'Marta is not in Portugal.',
    'Is Marta in Lisbon?',
    'Is Marta in Portugal?',
  ),
  (
    'If the shop is open, the lights are on.',
    'The shop is open.',
    'The shop is closed.',
    'The lights are on.',
    'The lights are off.',
    'Is the shop open?',
    'Are the lights on?',
  ),
  (
    'If a number ends in 0, it is even.',
    'The number ends in 0.',
    'The number does not end in 0.',
    'The number is even.',
    'The number is odd.',
    'Does the number end in 0?',
    'Is the number even?',
  ),
  (
    'If the cake is in the oven, the kitchen smells sweet.',
    'The cake is in the oven.',
    'The cake is not in the oven.',
    'The kitchen smells sweet.',
    'The kitchen does not smell sweet.',
    'Is the cake in the oven?',
    'Does the kitchen smell sweet?',
  ),
];

Puzzle ifThen(Random r, int l) {
  final c = pick(r, _conditionals);
  final form = r.nextInt(4);
  // Modus ponens, modus tollens, and the two classic fallacies.
  final (fact, ask, answer, why) = switch (form) {
    0 => (c.$2, c.$7, 0, 'The rule applies directly'),
    1 => (c.$5, c.$6, 1, 'If it had, the result would have followed'),
    2 => (c.$4, c.$6, 2, 'The result could have another cause'),
    _ => (c.$3, c.$7, 2, 'The rule says nothing about the other case'),
  };
  return Puzzle(
    question: '${c.$1}\n$fact\n\n$ask',
    instruction: 'Assume the rule is always true',
    answer: yesNoCant(answer),
    explanation: why,
  );
}

// ---------------------------------------------------------------- lock code

(int, int) scoreGuess(String secret, String guess) {
  var placed = 0, misplaced = 0;
  for (var i = 0; i < guess.length; i++) {
    if (secret[i] == guess[i]) {
      placed++;
    } else if (secret.contains(guess[i])) {
      misplaced++;
    }
  }
  return (placed, misplaced);
}

List<String> _codes(int n) {
  final out = <String>[];
  void go(String s) {
    if (s.length == n) {
      out.add(s);
      return;
    }
    for (var d = 0; d < 10; d++) {
      if (!s.contains('$d')) go('$s$d');
    }
  }

  go('');
  return out;
}

final _codeCache = <int, List<String>>{};

String _describe((int, int) s) {
  final (p, m) = s;
  if (p == 0 && m == 0) return 'nothing is correct';
  final parts = [
    if (p > 0) '$p right & well placed',
    if (m > 0) '$m right but wrong place',
  ];
  return parts.join(', ');
}

Puzzle lockCode(Random r, int l) {
  final n = l <= 3 ? 3 : 4;
  final all = _codeCache.putIfAbsent(n, () => _codes(n));
  final secret = pick(r, all);
  var candidates = all;
  final clues = <(String, (int, int))>[];
  while (candidates.length > 1 && clues.length < 8) {
    // Pick the guess that narrows things most, among a few random ones.
    String? best;
    var bestLeft = 1 << 30;
    for (var t = 0; t < 24; t++) {
      final g = pick(r, all);
      if (g == secret || clues.any((c) => c.$1 == g)) continue;
      final s = scoreGuess(secret, g);
      final left = candidates.where((c) => scoreGuess(c, g) == s).length;
      if (left < bestLeft) {
        bestLeft = left;
        best = g;
      }
    }
    if (best == null) continue;
    final s = scoreGuess(secret, best);
    clues.add((best, s));
    candidates = [
      for (final c in candidates)
        if (scoreGuess(c, best) == s) c,
    ];
  }
  if (candidates.length != 1) return lockCode(r, l);
  return Puzzle(
    question: [
      for (final c in clues) '${c.$1}   ${_describe(c.$2)}',
    ].join('\n'),
    instruction: 'Crack the $n-digit code (digits don\'t repeat)',
    answer: NumericAnswer(secret, exact: true),
    visual: (context) => _ClueList(clues),
  );
}

class _ClueList extends StatelessWidget {
  const _ClueList(this.clues);

  final List<(String, (int, int))> clues;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final c in clues)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final d in c.$1.split(''))
                  Container(
                    width: 34,
                    height: 40,
                    margin: const EdgeInsets.only(right: 4),
                    alignment: Alignment.center,
                    decoration: squircle(10, color: p.surface),
                    child: Text(d, style: Txt.display(context, size: 22)),
                  ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 170,
                  child: Text(
                    _describe(c.$2),
                    style: Txt.secondary(context).copyWith(color: p.text),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------- number words

const _ones = [
  'zero',
  'one',
  'two',
  'three',
  'four',
  'five',
  'six',
  'seven',
  'eight',
  'nine',
  'ten',
  'eleven',
  'twelve',
  'thirteen',
  'fourteen',
  'fifteen',
  'sixteen',
  'seventeen',
  'eighteen',
  'nineteen',
];
const _tens = [
  '',
  '',
  'twenty',
  'thirty',
  'forty',
  'fifty',
  'sixty',
  'seventy',
  'eighty',
  'ninety',
];

String numberWords(int n) {
  if (n < 20) return _ones[n];
  if (n < 100) return _tens[n ~/ 10] + (n % 10 == 0 ? '' : '-${_ones[n % 10]}');
  if (n < 1000) {
    final rest = n % 100;
    return '${_ones[n ~/ 100]} hundred${rest == 0 ? '' : ' and ${numberWords(rest)}'}';
  }
  final rest = n % 1000;
  return '${numberWords(n ~/ 1000)} thousand'
      '${rest == 0
          ? ''
          : rest < 100
          ? ' and ${numberWords(rest)}'
          : ' ${numberWords(rest)}'}';
}

Puzzle numberInWords(Random r, int l) {
  final n = switch (l) {
    1 => ri(r, 13, 99),
    2 => ri(r, 100, 999),
    3 => ri(r, 1000, 9999),
    _ => ri(r, 10000, 99999),
  };
  final kind = l >= 2 ? r.nextInt(3) : 0;
  if (kind == 2) {
    // Letter count of a small number word: words and numbers at once.
    final m = ri(r, 11, 99);
    final w = numberWords(m);
    return Puzzle(
      question: '$m',
      instruction: 'How many letters when written in words? (ignore hyphens)',
      answer: NumericAnswer('${w.replaceAll('-', '').length}'),
      explanation: w,
    );
  }
  return Puzzle(
    question: numberWords(n),
    instruction: 'Write it as a number',
    answer: NumericAnswer('$n'),
  );
}

// ---------------------------------------------------------------- letters

const _sentences = [
  'She sells sea shells by the sea shore',
  'Peter Piper picked a peck of pickled peppers',
  'Every evening the seven sisters sing together',
  'A big black bear sat on a big black rug',
  'The tall tree trembled in the terrible storm',
  'Never ever leave the kettle on the stove',
  'Six slim swans swam slowly south',
  'Rita reads really long books every winter',
  'The little lamb leaped over the yellow fence',
  'Morning mist melted from the mossy meadow',
  'Green grapes grow in the garden by the gate',
  'Three free throws were thrown through the hoop',
];

Puzzle letterCount(Random r, int l) {
  final s = pick(r, _sentences);
  final letters =
      s
          .toLowerCase()
          .replaceAll(RegExp('[^a-z]'), '')
          .split('')
          .toSet()
          .toList()
        ..sort();
  final c = pick(r, letters);
  final n = s.toLowerCase().split('').where((x) => x == c).length;
  if (n < 2) return letterCount(r, l);
  return Puzzle(
    question: s,
    instruction: 'How many times does the letter “${c.toUpperCase()}” appear?',
    answer: NumericAnswer('$n'),
  );
}

// ---------------------------------------------------------------- data tables

const _products = ['Coffee', 'Tea', 'Juice', 'Water', 'Cake', 'Bread'];
const _monthsShort = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];

Puzzle dataTable(Random r, int l) {
  final rows = shuffled(r, _products).take(3).toList();
  final cols = _monthsShort.sublist(0, l <= 2 ? 3 : 4);
  final step = l <= 2 ? 5 : (l == 3 ? 2 : 1);
  final v = [
    for (var i = 0; i < rows.length; i++)
      [for (var j = 0; j < cols.length; j++) ri(r, 2, 30) * step],
  ];
  int rowSum(int i) => v[i].reduce((a, b) => a + b);
  int colSum(int j) => [for (final row in v) row[j]].reduce((a, b) => a + b);
  final kind = r.nextInt(4);
  late String q;
  late Answer answer;
  String? why;
  switch (kind) {
    case 0:
      final i = r.nextInt(rows.length);
      q = 'What were the total ${rows[i]} sales?';
      answer = NumericAnswer('${rowSum(i)}');
      why = v[i].join(' + ');
    case 1:
      final j = r.nextInt(cols.length);
      q = 'What were the total sales in ${cols[j]}?';
      answer = NumericAnswer('${colSum(j)}');
    case 2:
      final i = r.nextInt(rows.length);
      final a = r.nextInt(cols.length);
      var b = r.nextInt(cols.length);
      if (a == b) b = (b + 1) % cols.length;
      q = 'How many more ${rows[i]} sales in ${cols[a]} than in ${cols[b]}?';
      answer = NumericAnswer('${v[i][a] - v[i][b]}', negative: true);
    default:
      final sums = [for (var j = 0; j < cols.length; j++) colSum(j)];
      final best = sums.reduce(max);
      if (sums.where((s) => s == best).length > 1) return dataTable(r, l);
      q = 'Which month had the most sales overall?';
      answer = ChoiceAnswer(
        cols,
        sums.indexOf(best),
        compact: cols.length <= 4,
      );
      why = [
        for (var j = 0; j < cols.length; j++) '${cols[j]} ${sums[j]}',
      ].join(' · ');
  }
  return Puzzle(
    question: q,
    visual: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MiniTable(
          header: ['', ...cols],
          rows: [
            for (var i = 0; i < rows.length; i++)
              [rows[i], ...v[i].map((x) => '$x')],
          ],
        ),
        const SizedBox(height: 18),
        Text(q, style: Txt.headline(context), textAlign: TextAlign.center),
      ],
    ),
    answer: answer,
    explanation: why,
  );
}

class MiniTable extends StatelessWidget {
  const MiniTable({super.key, required this.header, required this.rows});

  final List<String> header;
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    Widget cell(String s, {bool bold = false, bool first = false}) => Container(
      width: first ? 76 : 54,
      padding: const EdgeInsets.symmetric(vertical: 9),
      alignment: first ? Alignment.centerLeft : Alignment.center,
      child: Text(
        s,
        style: (bold ? Txt.secondary(context) : Txt.body(context)).copyWith(
          fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: squircle(18, color: p.surface),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var j = 0; j < header.length; j++)
                cell(header[j], bold: true, first: j == 0),
            ],
          ),
          for (final row in rows)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var j = 0; j < row.length; j++)
                  cell(row[j], bold: j == 0, first: j == 0),
              ],
            ),
        ],
      ),
    );
  }
}
