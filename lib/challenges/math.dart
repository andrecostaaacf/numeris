import 'dart:math';

import 'package:flutter/widgets.dart';

import 'puzzle.dart';
import 'visuals.dart';

// Levels run 1 (gentle) to 5 (tough). Every generator must be deterministic
// for a given Random so daily workouts and duels replay identically.

Puzzle _num(
  String q,
  num answer, {
  String? instruction,
  String? explanation,
  WidgetBuilder? visual,
  List<RevealStep>? reveal,
}) {
  final text = answer is double && answer != answer.roundToDouble()
      ? answer.toString()
      : answer.round().toString();
  return Puzzle(
    question: q,
    answer: NumericAnswer(
      text,
      decimal: text.contains('.'),
      negative: answer < 0,
    ),
    instruction: instruction,
    explanation: explanation,
    visual: visual,
    reveal: reveal,
  );
}

Puzzle arithmetic(Random r, int l) {
  final op = pick(r, l == 1 ? ['+', '−'] : ['+', '−', '×', '÷']);
  const addMax = [0, 20, 60, 150, 500, 999];
  const mul = [(0, 0), (9, 9), (12, 9), (20, 9), (40, 12), (99, 25)];
  switch (op) {
    case '+':
      final a = ri(r, 2, addMax[l]), b = ri(r, 2, addMax[l]);
      return _num('$a + $b', a + b);
    case '−':
      var a = ri(r, 2, addMax[l]), b = ri(r, 2, addMax[l]);
      if (b > a) (a, b) = (b, a);
      return _num('$a − $b', a - b);
    case '×':
      final a = ri(r, 2, mul[l].$1), b = ri(r, 2, mul[l].$2);
      return _num('$a × $b', a * b);
    default:
      final b = ri(r, 2, mul[l].$2), q = ri(r, 2, mul[l].$1);
      return _num('${b * q} ÷ $b', q);
  }
}

Puzzle tables(Random r, int l) {
  final top = [0, 5, 9, 12, 15, 20][l];
  final a = ri(r, 2, top), b = ri(r, 2, 12);
  if (l >= 3 && r.nextBool()) return _num('${a * b} ÷ $a', b);
  return _num('$a × $b', a * b);
}

Puzzle missingNumber(Random r, int l) {
  final op = pick(r, l == 1 ? ['+', '−'] : ['+', '−', '×', '÷']);
  final m = [0, 20, 50, 100, 200, 500][l];
  final t = [0, 9, 9, 12, 15, 25][l];
  late int a, b, c;
  switch (op) {
    case '+':
      a = ri(r, 2, m);
      b = ri(r, 2, m);
      c = a + b;
    case '−':
      a = ri(r, 10, m + 10);
      b = ri(r, 1, a - 1);
      c = a - b;
    case '×':
      a = ri(r, 2, t);
      b = ri(r, 2, 12);
      c = a * b;
    default:
      b = ri(r, 2, t);
      c = ri(r, 2, 12);
      a = b * c;
  }
  final hideLeft = r.nextBool();
  return _num(
    hideLeft ? '? $op $b = $c' : '$a $op ? = $c',
    hideLeft ? a : b,
    instruction: 'Find the missing number',
  );
}

Puzzle orderOfOperations(Random r, int l) {
  final a = ri(r, 2, 12), b = ri(r, 2, 9), c = ri(r, 2, 9), d = ri(r, 2, 9);
  return switch (l) {
    1 => _num(
      '$a + $b × $c',
      a + b * c,
      explanation: 'Multiply first: $b × $c = ${b * c}',
    ),
    2 => _num('$a × $b − $c × $d', a * b - c * d),
    3 => _num('($a + $b) × $c − $d', (a + b) * c - d),
    4 => () {
      final e = ri(r, 2, 6);
      final f = e * ri(r, 2, 9);
      return _num('$a + $b × $c − $f ÷ $e', a + b * c - f ~/ e);
    }(),
    _ => _num('$a² − $b × ($c + $d)', a * a - b * (c + d)),
  };
}

Puzzle percentages(Random r, int l) {
  const sets = [
    <int>[],
    [10, 50, 25],
    [10, 20, 25, 50, 75],
    [5, 15, 20, 30, 40, 60, 75],
    [12, 35, 45, 65, 120, 150],
    [8, 16, 35, 55, 85, 125, 175],
  ];
  final p = pick(r, sets[l]);
  final unit = 100 ~/ gcd(p, 100);
  final base = unit * ri(r, 1, max(2, (l * 120) ~/ unit));
  final value = p * base ~/ 100;
  if (l >= 4 && r.nextInt(3) == 0) {
    final up = r.nextBool();
    return _num(
      '$base ${up ? 'increased' : 'decreased'} by $p%',
      up ? base + value : base - value,
    );
  }
  if (l >= 3 && r.nextInt(3) == 0) {
    return _num('$value is what % of $base?', p);
  }
  return _num('$p% of $base', value);
}

Puzzle fractions(Random r, int l) {
  final d = pick(r, [2, 3, 4, 5, 6, 8, 10, 12].sublist(0, min(8, 2 + l * 2)));
  final n = ri(r, 1, d - 1);
  if (l >= 5 && r.nextBool()) {
    final d2 = pick(r, [2, 3, 4, 5]);
    final n2 = ri(r, 1, d2 - 1);
    final base = d * d2 * ri(r, 1, 6);
    return _num('$n/$d of $n2/$d2 of $base', base * n2 ~/ d2 * n ~/ d);
  }
  final base = d * ri(r, 1, 3 + l * 3);
  if (l >= 3 && r.nextInt(3) == 0) {
    return _num('$n/$d of what is ${base * n ~/ d}?', base);
  }
  return _num('$n/$d of $base', base * n ~/ d);
}

Puzzle powersAndRoots(Random r, int l) {
  final kind = r.nextInt(l >= 3 ? 3 : 2);
  final top = [0, 10, 15, 25, 30, 99][l];
  if (kind == 2) {
    if (l >= 4 && r.nextBool()) {
      final e = ri(r, 4, 12);
      return _num('2^$e', pow(2, e));
    }
    final n = ri(r, 2, l >= 4 ? 10 : 5);
    return _num('$n³', n * n * n);
  }
  var n = ri(r, 2, top);
  if (l == 5 && r.nextBool()) n = ri(r, 1, 9) * 10 + 5;
  return kind == 0 ? _num('$n²', n * n) : _num('√${n * n}', n);
}

Puzzle chainCalculation(Random r, int l) {
  var value = ri(r, 2, 12);
  final steps = <RevealStep>[];
  final ms = 1700 - l * 150;
  final text = StringBuffer('$value');
  steps.add(RevealStep(text: '$value', ms: ms));
  for (var i = 0; i < l + 2; i++) {
    final ops = l == 1 ? ['+', '−'] : ['+', '−', '×', '÷'];
    var op = pick(r, ops);
    late int k;
    if (op == '÷') {
      final divisors = [2, 3, 4, 5].where((x) => value % x == 0 && value > x);
      if (divisors.isEmpty) {
        op = '+';
      } else {
        k = pick(r, divisors.toList());
      }
    }
    if (op == '×' && value > 40) op = '−';
    switch (op) {
      case '+':
        k = ri(r, 2, 9 + l * 3);
        value += k;
      case '−':
        k = ri(r, 1, min(value - 1, 9 + l * 3).clamp(1, 99));
        value -= k;
      case '×':
        k = ri(r, 2, 4);
        value *= k;
      case '÷':
        value ~/= k;
    }
    steps.add(RevealStep(text: '$op $k', ms: ms));
    text.write(' $op $k');
  }
  return _num(
    text.toString(),
    value,
    instruction: 'Keep a running total. Result?',
    reveal: steps,
  );
}

Puzzle numberSequence(Random r, int l) {
  final kinds = <int>[
    0,
    1,
    2,
    if (l >= 2) 3,
    if (l >= 2) 4,
    if (l >= 3) 5,
    if (l >= 3) 6,
    if (l >= 4) 7,
    if (l >= 4) 8,
    if (l >= 5) 9,
  ];
  final kind = pick(r, kinds);
  late List<int> s;
  late String why;
  switch (kind) {
    case 0:
      final a = ri(r, 1, 20), d = ri(r, 2, 4 + l * 3);
      s = List.generate(6, (i) => a + d * i);
      why = 'Add $d each time';
    case 1:
      final a = ri(r, 40, 120), d = ri(r, 2, 4 + l * 2);
      s = List.generate(6, (i) => a - d * i);
      why = 'Subtract $d each time';
    case 2:
      final a = ri(r, 1, 5), k = l == 1 ? 2 : ri(r, 2, 3);
      s = List.generate(6, (i) => a * pow(k, i).toInt());
      why = 'Multiply by $k';
    case 3:
      final a = ri(r, 1, 10), d = ri(r, 1, 3);
      s = [a];
      for (var i = 1; i < 6; i++) {
        s.add(s.last + d * i);
      }
      why = 'The gap grows by $d each step';
    case 4:
      final a = ri(r, 10, 30), up = ri(r, 3, 9), down = ri(r, 1, up - 1);
      s = [a];
      for (var i = 1; i < 6; i++) {
        s.add(i.isOdd ? s.last + up : s.last - down);
      }
      why = 'Alternate +$up and −$down';
    case 5:
      final o = ri(r, 1, 6);
      s = List.generate(6, (i) => (i + o) * (i + o));
      why = 'Square numbers';
    case 6:
      final a = ri(r, 1, 5), b = ri(r, 1, 5);
      s = [a, b];
      while (s.length < 6) {
        s.add(s[s.length - 1] + s[s.length - 2]);
      }
      why = 'Each term is the sum of the two before';
    case 7:
      final a = ri(r, 1, 4);
      s = [a];
      for (var i = 1; i < 6; i++) {
        s.add(s.last * 2 + 1);
      }
      why = 'Double and add 1';
    case 8:
      final a = ri(r, 1, 9),
          b = ri(r, 20, 40),
          da = ri(r, 2, 5),
          db = ri(r, 1, 4);
      s = List.generate(
        6,
        (i) => i.isEven ? a + da * (i ~/ 2) : b - db * (i ~/ 2),
      );
      why = 'Two sequences interleaved';
    default:
      final start = ri(r, 1, 4);
      s = List.generate(6, (i) => (i + start) * (i + start + 1) ~/ 2);
      why = 'Triangular numbers: the gap grows by 1';
  }
  final shown = s.take(5).join(',  ');
  return _num(
    '$shown,  ?',
    s[5],
    instruction: 'What comes next?',
    explanation: why,
  );
}

Puzzle shapeAlgebra(Random r, int l) {
  final shapes = shuffled(r, [
    Shape.square,
    Shape.circle,
    Shape.triangle,
    Shape.star,
  ]);
  final a = shapes[0], b = shapes[1], c = shapes[2];
  final va = ri(r, 2, 6 + l * 2),
      vb = ri(r, 1, 6 + l * 2),
      vc = ri(r, 1, 6 + l);
  final lines = <List<Object>>[];
  late List<Object> ask;
  late int answer;
  switch (l) {
    case 1:
      lines.add([a, '+', a, '=', va * 2]);
      ask = [a];
      answer = va;
    case 2:
      lines.add([a, '+', a, '+', a, '=', va * 3]);
      lines.add([a, '+', b, '=', va + vb]);
      ask = [b];
      answer = vb;
    case 3:
      lines.add([a, '+', a, '=', va * 2]);
      lines.add([a, '+', b, '=', va + vb]);
      lines.add([b, '+', c, '=', vb + vc]);
      ask = [c];
      answer = vc;
    case 4:
      lines.add([a, '+', a, '+', a, '=', va * 3]);
      lines.add([a, '×', b, '=', va * vb]);
      lines.add([b, '+', c, '+', c, '=', vb + 2 * vc]);
      ask = [c];
      answer = vc;
    default:
      lines.add([a, '+', a, '+', a, '=', va * 3]);
      lines.add([a, '×', b, '=', va * vb]);
      lines.add([b, '+', c, '+', c, '=', vb + 2 * vc]);
      ask = [a, '+', b, '×', c];
      answer = va + vb * vc;
  }
  String plain(List<Object> t) =>
      t.map((x) => x is Shape ? x.glyph : '$x').join(' ');
  return _num(
    '${lines.map(plain).join('\n')}\n${plain(ask)} = ?',
    answer,
    instruction: 'Each shape hides a number',
    visual: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: TokenLine(line, size: 26),
          ),
        const SizedBox(height: 14),
        TokenLine([...ask, '=', '?'], size: 26),
      ],
    ),
  );
}

Puzzle clockAngle(Random r, int l) {
  final h = ri(r, 1, 12);
  final m = switch (l) {
    1 => 0,
    2 => pick(r, [0, 30]),
    3 => pick(r, [0, 10, 20, 30, 40, 50]),
    4 => pick(r, [0, 10, 15, 20, 30, 40, 45, 50]),
    _ => ri(r, 0, 29) * 2,
  };
  final hourDeg = (h % 12) * 30 + m / 2;
  final minDeg = m * 6;
  var angle = (hourDeg - minDeg).abs();
  if (angle > 180) angle = 360 - angle;
  return _num(
    '$h:${m.toString().padLeft(2, '0')}',
    angle,
    instruction: 'Smaller angle between the hands (°)',
    explanation: 'Hour hand at ${_trim(hourDeg)}°, minute hand at $minDeg°',
  );
}

String _trim(num v) => v == v.roundToDouble() ? '${v.round()}' : '$v';

String _hm(int minutes) {
  final t = minutes % (24 * 60);
  return '${t ~/ 60}:${(t % 60).toString().padLeft(2, '0')}';
}

Puzzle timeMath(Random r, int l) {
  final start = ri(r, 6, 20) * 60 + (l == 1 ? 0 : ri(r, 0, 11) * 5);
  final add = switch (l) {
    1 => ri(r, 1, 5) * 60,
    2 => ri(r, 1, 12) * 15,
    3 => ri(r, 7, 60) * 5,
    _ => ri(r, 10, 140) * 5,
  };
  final subtract = l >= 4 && r.nextBool();
  final result = subtract ? start - add : start + add;
  final duration = '${add ~/ 60}h ${(add % 60).toString().padLeft(2, '0')}m';
  return Puzzle(
    question: subtract
        ? 'It is ${_hm(start)}. What time was it $duration ago?'
        : 'It is ${_hm(start)}. What time will it be in $duration?',
    answer: choices(r, _hm(result), [
      _hm(result + 60),
      _hm(result - 60),
      _hm(result + 10),
      _hm(result - 10),
      _hm(result + 30),
    ]),
  );
}

const weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

Puzzle calendar(Random r, int l) {
  final today = ri(r, 0, 6);
  final days = ri(r, 2, [0, 13, 30, 70, 200, 1000][l]);
  final past = l >= 3 && r.nextBool();
  final result = (today + (past ? -days : days)) % 7;
  return Puzzle(
    question: past
        ? 'Today is ${weekdays[today]}. What day was it $days days ago?'
        : 'Today is ${weekdays[today]}. What day will it be in $days days?',
    answer: choices(r, weekdays[result], [
      weekdays[(result + 1) % 7],
      weekdays[(result + 6) % 7],
      weekdays[(result + 2) % 7],
    ]),
    explanation: '$days = ${days ~/ 7} weeks + ${days % 7} days',
  );
}

String _round2(num v) {
  if (v < 100) return '${v.round()}';
  final mag = pow(10, (log(v) / ln10).floor() - 1);
  return '${((v / mag).round() * mag).round()}';
}

Puzzle estimate(Random r, int l) {
  late int a, b;
  late String q;
  late num exact;
  switch (l) {
    case 1:
      a = ri(r, 12, 99);
      b = ri(r, 3, 9);
    case 2:
      a = ri(r, 21, 99);
      b = ri(r, 11, 39);
    case 3:
      a = ri(r, 31, 99);
      b = ri(r, 31, 99);
    case 4:
      a = ri(r, 120, 999);
      b = ri(r, 12, 99);
    default:
      a = ri(r, 1200, 9999);
      b = ri(r, 21, 99);
  }
  if (l >= 4 && r.nextBool()) {
    q = '${a * b + ri(r, 0, b - 1)} ÷ $b';
    exact = a;
  } else {
    q = '$a × $b';
    exact = a * b;
  }
  final correct = _round2(exact);
  return Puzzle(
    question: q,
    instruction: 'Which is closest?',
    answer: choices(r, correct, [
      _round2(exact * .5),
      _round2(exact * 2),
      _round2(exact * .7),
      _round2(exact * 1.45),
    ]),
    explanation: 'Exactly $exact',
  );
}

Puzzle compare(Random r, int l) {
  for (;;) {
    late String x, y;
    late double vx, vy;
    final kind = r.nextInt(min(4, l + 1));
    switch (kind) {
      case 0:
        final a = ri(r, 3, 15),
            b = ri(r, 3, 15),
            c = ri(r, 3, 15),
            d = ri(r, 3, 15);
        x = '$a × $b';
        y = '$c × $d';
        vx = a * b * 1.0;
        vy = c * d * 1.0;
      case 1:
        final a = ri(r, 1, 8),
            b = ri(r, a + 1, 12),
            c = ri(r, 1, 8),
            d = ri(r, c + 1, 12);
        x = '$a/$b';
        y = '$c/$d';
        vx = a / b;
        vy = c / d;
      case 2:
        final a = ri(r, 2, 5),
            b = ri(r, 2, 9),
            c = ri(r, 2, 5),
            d = ri(r, 2, 9);
        x = '$a^$b';
        y = '$c^$d';
        vx = pow(a, b).toDouble();
        vy = pow(c, d).toDouble();
      default:
        final p = ri(r, 1, 19) * 5,
            a = ri(r, 2, 40) * 5,
            q = ri(r, 1, 19) * 5,
            b = ri(r, 2, 40) * 5;
        x = '$p% of $a';
        y = '$q% of $b';
        vx = p * a / 100;
        vy = q * b / 100;
    }
    if ((vx - vy).abs() < 1e-9 || x == y) continue;
    return Puzzle(
      question: 'Which is larger?',
      answer: ChoiceAnswer([x, y], vx > vy ? 0 : 1, compact: true),
      explanation: '${_trim(_r(vx))} vs ${_trim(_r(vy))}',
    );
  }
}

double _r(double v) => (v * 1000).round() / 1000;

Puzzle numberSense(Random r, int l) {
  final kind = r.nextInt(3);
  if (kind == 0) {
    final top = [0, 50, 100, 200, 400, 1000][l];
    // Bias towards odd numbers so the answer is not just "even → no".
    final n = ri(r, 5, top) | 1;
    final prime = isPrime(n);
    String? why;
    if (!prime) {
      for (var i = 3; i * i <= n; i++) {
        if (n % i == 0) {
          why = '$n = $i × ${n ~/ i}';
          break;
        }
      }
    }
    return Puzzle(
      question: 'Is $n prime?',
      answer: yesNo(prime),
      explanation: why ?? '$n has no divisors other than 1 and itself',
    );
  }
  if (kind == 1) {
    final d = pick(r, l <= 2 ? [2, 3, 5, 9, 10] : [3, 4, 6, 7, 8, 9, 11]);
    final n = r.nextBool()
        ? d * ri(r, 10, 100 * l)
        : d * ri(r, 10, 100 * l) + ri(r, 1, d - 1);
    return Puzzle(
      question: 'Is $n divisible by $d?',
      answer: yesNo(n % d == 0),
      explanation: '$n ÷ $d = ${n ~/ d} remainder ${n % d}',
    );
  }
  final a = ri(r, 11, 99), b = ri(r, 11, 99);
  final askEven = r.nextBool();
  final product = a * b;
  return Puzzle(
    question: 'Is $a × $b ${askEven ? 'even' : 'odd'}?',
    answer: yesNo(askEven ? product.isEven : product.isOdd),
    explanation: 'The product is $product',
  );
}

String toRoman(int n) {
  const values = [1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1];
  const symbols = [
    'M',
    'CM',
    'D',
    'CD',
    'C',
    'XC',
    'L',
    'XL',
    'X',
    'IX',
    'V',
    'IV',
    'I',
  ];
  final b = StringBuffer();
  for (var i = 0; i < values.length; i++) {
    while (n >= values[i]) {
      b.write(symbols[i]);
      n -= values[i];
    }
  }
  return b.toString();
}

Puzzle roman(Random r, int l) {
  final n = ri(r, 1, [0, 20, 50, 100, 500, 2999][l]);
  return _num(toRoman(n), n, instruction: 'Roman numeral to number');
}

Puzzle binary(Random r, int l) {
  final bits = l + 2;
  final n = ri(r, 1, (1 << bits) - 1);
  return _num(
    n.toRadixString(2),
    n,
    instruction: 'Binary to decimal',
    explanation: n
        .toRadixString(2)
        .split('')
        .reversed
        .toList()
        .asMap()
        .entries
        .where((e) => e.value == '1')
        .map((e) => '${1 << e.key}')
        .toList()
        .reversed
        .join(' + '),
  );
}

/// Evaluates numbers joined by operators with normal precedence.
/// Returns null if a division is not exact.
int? evaluate(List<int> nums, List<String> ops) {
  final terms = <int>[nums.first];
  final addOps = <String>[];
  for (var i = 0; i < ops.length; i++) {
    final n = nums[i + 1];
    switch (ops[i]) {
      case '×':
        terms.last *= n;
      case '÷':
        if (n == 0 || terms.last % n != 0) return null;
        terms.last ~/= n;
      default:
        addOps.add(ops[i]);
        terms.add(n);
    }
  }
  var total = terms.first;
  for (var i = 0; i < addOps.length; i++) {
    total = addOps[i] == '+' ? total + terms[i + 1] : total - terms[i + 1];
  }
  return total;
}

Puzzle operators(Random r, int l) {
  const all = ['+', '−', '×', '÷'];
  final slots = l == 1 ? 1 : (l <= 3 ? 2 : 3);
  for (;;) {
    final nums = List.generate(slots + 1, (_) => ri(r, 2, l >= 4 ? 12 : 9));
    final combos = <List<String>>[[]];
    for (var s = 0; s < slots; s++) {
      final next = <List<String>>[];
      for (final c in combos) {
        for (final o in all) {
          next.add([...c, o]);
        }
      }
      combos
        ..clear()
        ..addAll(next);
    }
    final results = {for (final c in combos) c.join(' '): evaluate(nums, c)};
    final valid = results.entries.where((e) => e.value != null).toList();
    final target = pick(r, valid);
    final sameTarget = valid.where((e) => e.value == target.value).length;
    if (sameTarget != 1) continue;
    final wrong = shuffled(
      r,
      valid.where((e) => e.value != target.value),
    ).map((e) => e.key);
    final shown = StringBuffer('${nums.first}');
    for (final n in nums.skip(1)) {
      shown.write(' ○ $n');
    }
    return Puzzle(
      question: '$shown = ${target.value}',
      instruction: 'Which operators fill the gaps?',
      answer: choices(r, target.key, wrong, compact: slots == 1),
    );
  }
}

Puzzle magicSquare(Random r, int l) {
  var g = [2, 7, 6, 9, 5, 1, 4, 3, 8];
  final transforms = ri(r, 0, 7);
  for (var i = 0; i < transforms % 4; i++) {
    g = [g[6], g[3], g[0], g[7], g[4], g[1], g[8], g[5], g[2]];
  }
  if (transforms >= 4)
    g = [g[2], g[1], g[0], g[5], g[4], g[3], g[8], g[7], g[6]];
  final k = ri(r, 1, l >= 3 ? 4 : 2), c = ri(r, 0, l * 4);
  final cells = g.map((v) => v * k + c).toList();
  const lines = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];
  final hiddenCount = [0, 1, 2, 3, 3, 4][l];
  for (;;) {
    final hidden = shuffled(
      r,
      List.generate(9, (i) => i),
    ).take(hiddenCount).toList();
    final ask = hidden.first;
    final fullLine = lines.any(
      (line) => line.every((i) => !hidden.contains(i)),
    );
    final askLine = lines.any(
      (line) =>
          line.contains(ask) &&
          line.where((i) => hidden.contains(i)).length == 1,
    );
    if (!fullLine || !askLine) continue;
    final shown = [
      for (var i = 0; i < 9; i++) hidden.contains(i) ? null : '${cells[i]}',
    ];
    return _num(
      List.generate(
        3,
        (row) =>
            shown.sublist(row * 3, row * 3 + 3).map((v) => v ?? '·').join('  '),
      ).join('\n'),
      cells[ask],
      instruction: 'Every row, column and diagonal has the same sum',
      explanation: 'Each line sums to ${cells[0] + cells[1] + cells[2]}',
      visual: (_) => NumberGrid(shown, size: 3, ask: ask),
    );
  }
}

Puzzle functionMachine(Random r, int l) {
  final a = ri(r, 2, 5), b = ri(r, 1, 9);
  final rules = <(String, int Function(int))>[
    ('add $b', (x) => x + b),
    ('multiply by $a', (x) => x * a),
    if (l >= 2) ('×$a then +$b', (x) => a * x + b),
    if (l >= 2) ('×$a then −$b', (x) => a * x - b),
    if (l >= 3) ('square it', (x) => x * x),
    if (l >= 3) ('square, then +$b', (x) => x * x + b),
    if (l >= 4) ('x × (x + 1)', (x) => x * (x + 1)),
    if (l >= 4) ('square, then −x', (x) => x * x - x),
    if (l >= 5) ('cube it', (x) => x * x * x),
    if (l >= 5) ('2 to the power x', (x) => 1 << x),
  ];
  final rule = pick(r, l >= 3 ? rules.sublist(2) : rules);
  final inputs = shuffled(r, List.generate(9, (i) => i + 1)).take(4).toList();
  final pairs = inputs.take(3).map((x) => '$x → ${rule.$2(x)}').join('\n');
  return _num(
    '$pairs\n${inputs[3]} → ?',
    rule.$2(inputs[3]),
    instruction: 'Find the rule',
    explanation: 'Rule: ${rule.$1}',
  );
}

Puzzle average(Random r, int l) {
  final n = l <= 2 ? 3 : (l == 3 ? 4 : 5);
  final mean = ri(r, 5, 10 + l * 15);
  final spread = 2 + l * 3;
  final values = <int>[];
  var sum = 0;
  for (var i = 0; i < n - 1; i++) {
    final v = mean + ri(r, -spread, spread);
    values.add(v);
    sum += v;
  }
  final last = mean * n - sum;
  if (last <= 0) return average(r, l);
  values.add(last);
  values.shuffle(r);
  return _num(
    values.join(',  '),
    mean,
    instruction: 'Average of these numbers',
    explanation: 'Sum ${mean * n} ÷ $n',
  );
}

Puzzle wordProblem(Random r, int l) {
  final kind = r.nextInt(min(9, 4 + l));
  switch (kind) {
    case 0:
      final v = ri(r, 2, 4 + l * 2) * 30, t = pick(r, [10, 20, 30, 40, 90]);
      return _num(
        'A train travels at $v km/h. How many km does it cover in $t minutes?',
        v * t ~/ 60,
      );
    case 1:
      final p = ri(r, 2, 20) * 20, d = pick(r, [10, 15, 20, 25, 30, 40]);
      return _num(
        'A €$p jacket is $d% off. What is the new price in €?',
        p - p * d ~/ 100,
      );
    case 2:
      final n = ri(r, 4, 6 + l * 3);
      return _num(
        '$n people each shake hands with everyone else once. How many handshakes?',
        n * (n - 1) ~/ 2,
        explanation: '$n × ${n - 1} ÷ 2',
      );
    case 3:
      final cows = ri(r, 2, 10 + l * 3), hens = ri(r, 2, 10 + l * 3);
      return _num(
        'A farm has hens and cows: ${cows + hens} heads and ${cows * 4 + hens * 2} legs. How many cows?',
        cows,
        explanation:
            'If all were hens: ${(cows + hens) * 2} legs. Each cow adds 2.',
      );
    case 4:
      final a = ri(r, 1, 4), b = ri(r, 1, 4), k = ri(r, 2, 6 + l * 2);
      final total = (a + b) * k;
      return _num(
        'Red and blue marbles are in the ratio $a:$b. There are $total marbles. How many are red?',
        a * k,
      );
    case 5:
      final people = ri(r, 2, 6), hours = ri(r, 2, 12);
      final work = people * hours;
      final others = [
        for (var i = 2; i <= 12; i++)
          if (work % i == 0 && i != people) i,
      ];
      if (others.isEmpty) return wordProblem(r, l);
      final m = pick(r, others);
      return _num(
        '$people painters finish a fence in $hours hours. How many hours would $m painters take?',
        work ~/ m,
        explanation: 'Total work: $work painter-hours',
      );
    case 6:
      final age = ri(r, 5, 15), gap = ri(r, 2, 12), years = ri(r, 2, 10);
      final sum = age * 2 + gap + years * 2;
      return _num(
        'Ana is $gap years older than Rui. In $years years their ages will add up to $sum. How old is Rui now?',
        age,
      );
    case 7:
      final speed1 = ri(r, 3, 8) * 10,
          speed2 = ri(r, 3, 8) * 10,
          h = ri(r, 1, 4);
      return _num(
        'Two cars leave the same place in opposite directions at $speed1 and $speed2 km/h. How far apart are they after $h hours?',
        (speed1 + speed2) * h,
      );
    default:
      final price = ri(r, 2, 9) * 5,
          n = ri(r, 3, 9),
          paid = ((price * n) ~/ 50 + 1) * 50;
      return _num(
        'You buy $n tickets at €$price each and pay with €$paid. How much change?',
        paid - price * n,
      );
  }
}

const _teasers = <(String, String, String)>[
  (
    'A bat and a ball cost €1.10 together. The bat costs €1.00 more than the ball. How many cents does the ball cost?',
    '5',
    'Ball 5c, bat 105c.',
  ),
  (
    '5 machines make 5 widgets in 5 minutes. How many minutes do 100 machines need to make 100 widgets?',
    '5',
    'Each machine makes one widget in 5 minutes.',
  ),
  (
    'Lily pads double every day and cover the lake on day 48. On which day is it half covered?',
    '47',
    'It doubles from half to full in one day.',
  ),
  ('How many months have 28 days?', '12', 'Every month has at least 28 days.'),
  (
    'A farmer has 17 sheep. All but 9 run away. How many are left?',
    '9',
    '"All but 9" means 9 stay.',
  ),
  (
    'You overtake the runner in 2nd place. What place are you in now?',
    '2',
    'You took their place.',
  ),
  ('Divide 30 by a half, then add 10.', '70', '30 ÷ ½ = 60.'),
  (
    '3 cats catch 3 mice in 3 minutes. How many cats catch 100 mice in 100 minutes?',
    '3',
    'Each cat catches a mouse every 3 minutes.',
  ),
  (
    'A clock takes 5 seconds to strike 6. How many seconds to strike 12?',
    '11',
    '6 strikes = 5 gaps of 1 s; 12 strikes = 11 gaps.',
  ),
  (
    'A brick weighs 1 kg plus half a brick. How many kg is the brick?',
    '2',
    'Half a brick = 1 kg.',
  ),
  (
    'A snail climbs 3 m up a 10 m well each day and slips back 2 m each night. On which day does it get out?',
    '8',
    'After 7 days it is at 7 m; on day 8 it climbs out.',
  ),
  (
    'A doctor gives you 3 pills, to take one every half hour. How many minutes until all are taken?',
    '60',
    'Pills at 0, 30 and 60 minutes.',
  ),
  (
    'Two fathers and two sons catch 3 fish, and each gets exactly one. How many people are there?',
    '3',
    'Grandfather, father and son.',
  ),
  (
    'A drawer holds 10 black and 10 white socks. How many must you take, in the dark, to be sure of a pair?',
    '3',
    'With two colours, the third sock must match one.',
  ),
  (
    'What is the fewest straight cuts to split a round cake into 8 equal pieces?',
    '3',
    'Two cuts across the top, one through the middle horizontally.',
  ),
  (
    'A price drops 50% and then rises 50%. What is the overall change in %?',
    '-25',
    '100 → 50 → 75.',
  ),
  (
    'You drive somewhere at 60 km/h and back at 40 km/h. What is your average speed in km/h?',
    '48',
    'For 120 km: 2 h + 3 h = 5 h; 240 km ÷ 5 h.',
  ),
  (
    'How many squares of any size are on a chessboard?',
    '204',
    '64 + 49 + 36 + 25 + 16 + 9 + 4 + 1.',
  ),
  ('If 1 = 5, 2 = 25, 3 = 125 and 4 = 625, what is 5?', '1', 'Because 1 = 5.'),
  (
    'A father is 4 times as old as his son. In 20 years he will be twice as old. How old is the son?',
    '10',
    '4s + 20 = 2(s + 20).',
  ),
  (
    'A 1 km train goes through a 1 km tunnel at 60 km/h. How many minutes from entering to fully leaving?',
    '2',
    'The front travels 2 km.',
  ),
  (
    'A hen and a half lays an egg and a half in a day and a half. How many eggs does one hen lay in 6 days?',
    '4',
    'One hen lays one egg every 1.5 days.',
  ),
  (
    '5 shirts take 5 hours to dry in the sun. How many hours for 30 shirts, all hung at once?',
    '5',
    'They dry at the same time.',
  ),
  (
    'How many times does the digit 9 appear in the numbers 1 to 100?',
    '20',
    '10 in the units, 10 in the tens.',
  ),
  (
    'What is the sum of all whole numbers from 1 to 100?',
    '5050',
    '50 pairs that each sum to 101.',
  ),
  (
    'You have 3 apples and take away 2. How many apples do you have?',
    '2',
    'You took 2.',
  ),
  (
    'How many times can you subtract 5 from 25?',
    '1',
    'After that it is 20, not 25.',
  ),
  (
    'A rope ladder hangs from a boat with 4 rungs above the water. The tide rises 60 cm. How many rungs are above water?',
    '4',
    'The boat rises with the tide.',
  ),
  (
    'There are 10 pairs of black gloves and 10 pairs of white gloves. How many single gloves, in the dark, to be sure of a wearable pair?',
    '21',
    'You could pick all 20 left gloves first.',
  ),
  (
    'A book costs €10 plus half its price. How many € does it cost?',
    '20',
    'Half the price is €10.',
  ),
  (
    'If it takes 6 minutes to boil 1 egg, how many minutes to boil 4 eggs together?',
    '6',
    'They boil at the same time.',
  ),
  ('How many minutes are there in a week?', '10080', '7 × 24 × 60.'),
  (
    'Ten coins in a row. You flip every 2nd coin, then every 3rd. How many coins were flipped exactly twice?',
    '1',
    'Only coin 6 is a multiple of both 2 and 3 (12 is beyond 10).',
  ),
];

Puzzle brainTeaser(Random r, int l) {
  final t = pick(r, _teasers);
  return Puzzle(
    question: t.$1,
    answer: NumericAnswer(t.$2, negative: t.$2.startsWith('-')),
    explanation: t.$3,
  );
}
