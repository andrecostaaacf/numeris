import 'dart:math';

import 'package:flutter/cupertino.dart';

import '../ui/theme.dart';
import 'puzzle.dart';
import 'visuals.dart';

// ---------------------------------------------------------------- matrices

/// A cell is "shape:count", e.g. "star:2".
Widget _shapeCell(
  BuildContext context,
  String code, {
  double size = 64,
  Color? bg,
}) {
  final p = Palette.of(context);
  final parts = code.split(':');
  final shape = Shape.values.byName(parts[0]);
  final n = int.parse(parts[1]);
  final icon = size * (n <= 1 ? .42 : (n <= 2 ? .3 : .24));
  return Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: squircle(size * .24, color: bg ?? p.surface),
    child: Wrap(
      alignment: WrapAlignment.center,
      runAlignment: WrapAlignment.center,
      spacing: 2,
      runSpacing: 2,
      children: [
        for (var i = 0; i < n; i++)
          Icon(shape.icon, color: shape.color, size: icon),
      ],
    ),
  );
}

/// Raven-style 3×3 matrix: rows and columns each follow a rule.
Puzzle matrix(Random r, int l) {
  final shapes = shuffled(r, Shape.values).take(3).toList();
  final counts = l <= 2 ? [1, 2, 3] : shuffled(r, [1, 2, 3, 4]).take(3).toList()
    ..sort();
  // Level 1–2: each row one shape, columns count up.
  // Level 3+: Latin square, so every row and column has each shape once.
  final shift = l >= 3 ? pick(r, [1, 2]) : 0;
  String cell(int row, int col) =>
      '${shapes[(row + col * shift) % 3].name}:${counts[l >= 4 ? (col + row) % 3 : col]}';
  final grid = [for (var i = 0; i < 9; i++) cell(i ~/ 3, i % 3)];
  final ask = l >= 5 ? r.nextInt(9) : 8;
  final correct = grid[ask];
  final cs = correct.split(':');
  final wrong = <String>{
    for (final s in shapes)
      for (final n in counts) '${s.name}:$n',
    '${cs[0]}:${int.parse(cs[1]) + 1}',
  }..remove(correct);
  final ordered = shuffled(r, wrong)
    ..sort((a, b) {
      int closeness(String x) =>
          (x.startsWith(cs[0]) ? 0 : 1) + (x.endsWith(':${cs[1]}') ? 0 : 1);
      return closeness(a).compareTo(closeness(b));
    });
  return Puzzle(
    question: 'Which tile completes the grid?',
    visual: (context) => SizedBox(
      width: 3 * 70.0,
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (var i = 0; i < 9; i++)
            i == ask
                ? Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: squircle(
                      15,
                      color: Palette.of(context).accent.withValues(alpha: .14),
                    ),
                    child: Text(
                      '?',
                      style: Txt.display(
                        context,
                        size: 26,
                      ).copyWith(color: Palette.of(context).accent),
                    ),
                  )
                : _shapeCell(context, grid[i]),
        ],
      ),
    ),
    instruction: 'Find the rule in the rows and columns',
    answer: choices(
      r,
      correct,
      ordered,
      render: (c, o, _) =>
          _shapeCell(c, o, size: 58, bg: const Color(0x00000000)),
    ),
  );
}

// ---------------------------------------------------------------- rotation

typedef Cells = List<(int, int)>;

Cells normalise(Cells cells) {
  final minR = cells.map((c) => c.$1).reduce(min);
  final minC = cells.map((c) => c.$2).reduce(min);
  final out = [for (final c in cells) (c.$1 - minR, c.$2 - minC)]
    ..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
  return out;
}

Cells rotate(Cells cells) => normalise([for (final c in cells) (c.$2, -c.$1)]);
Cells mirror(Cells cells) => normalise([for (final c in cells) (c.$1, -c.$2)]);

String encodeCells(Cells cells) =>
    normalise(cells).map((c) => '${c.$1}${c.$2}').join(',');
Cells decodeCells(String s) => [
  for (final p in s.split(',')) (int.parse(p[0]), int.parse(p[1])),
];

Set<String> rotations(Cells cells) {
  final out = <String>{};
  var c = cells;
  for (var i = 0; i < 4; i++) {
    out.add(encodeCells(c));
    c = rotate(c);
  }
  return out;
}

/// Random connected shape of [n] cells that differs from its mirror image.
Cells randomPiece(Random r, int n) {
  for (;;) {
    final cells = <(int, int)>{(0, 0)};
    while (cells.length < n) {
      final c = pick(r, cells.toList());
      final d = pick(r, const [(0, 1), (1, 0), (0, -1), (-1, 0)]);
      cells.add((c.$1 + d.$1, c.$2 + d.$2));
    }
    final piece = normalise(cells.toList());
    final maxR = piece.map((c) => c.$1).reduce(max);
    final maxC = piece.map((c) => c.$2).reduce(max);
    if (maxR > 3 || maxC > 3) continue;
    if (rotations(piece).contains(encodeCells(mirror(piece)))) continue;
    return piece;
  }
}

Widget pieceView(
  BuildContext context,
  String code, {
  double cell = 16,
  Color? color,
}) {
  final cells = decodeCells(code);
  final p = Palette.of(context);
  final rows = cells.map((c) => c.$1).reduce(max) + 1;
  final cols = cells.map((c) => c.$2).reduce(max) + 1;
  final set = cells.toSet();
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < rows; i++)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var j = 0; j < cols; j++)
              Container(
                width: cell,
                height: cell,
                margin: const EdgeInsets.all(1),
                decoration: set.contains((i, j))
                    ? squircle(cell * .25, color: color ?? p.accent)
                    : null,
              ),
          ],
        ),
    ],
  );
}

Puzzle rotation(Random r, int l) {
  final piece = randomPiece(r, 3 + min(l, 4));
  final turns = ri(r, 1, 3);
  var turned = piece;
  for (var i = 0; i < turns; i++) {
    turned = rotate(turned);
  }
  final mirrored = rotations(mirror(piece)).toList();
  final askSame = r.nextBool() || l <= 1;
  late String correct;
  late List<String> wrong;
  if (askSame) {
    correct = encodeCells(turned);
    wrong = shuffled(r, mirrored);
  } else {
    // "Which is NOT the same shape?": three rotations, one mirror.
    correct = pick(r, mirrored);
    wrong = shuffled(r, rotations(piece));
  }
  return Puzzle(
    question: askSame
        ? 'Which is the same shape, only rotated?'
        : 'Which shape is NOT a rotation of this one?',
    visual: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: squircle(24, color: Palette.of(context).surface),
          child: pieceView(context, encodeCells(piece), cell: 26),
        ),
        const SizedBox(height: 18),
        Text(
          askSame
              ? 'Which is the same shape, only rotated?'
              : 'Which shape is NOT a rotation of this one?',
          style: Txt.headline(context),
          textAlign: TextAlign.center,
        ),
      ],
    ),
    instruction: 'No flipping — mirror images are different',
    answer: choices(
      r,
      correct,
      wrong,
      render: (c, o, _) => pieceView(c, o, cell: 16),
    ),
  );
}

// ---------------------------------------------------------------- mirror

/// Option code: "h" mirrored left-right, "v" upside down, "r" rotated 180°,
/// "n" unchanged — followed by ":" and the text.
Widget _flipped(BuildContext context, String code, {double size = 30}) {
  final kind = code[0];
  final text = code.substring(2);
  final sx = kind == 'h' || kind == 'r' ? -1.0 : 1.0;
  final sy = kind == 'v' || kind == 'r' ? -1.0 : 1.0;
  return Transform(
    alignment: Alignment.center,
    transform: Matrix4.diagonal3Values(sx, sy, 1),
    child: Text(
      text,
      style: Txt.display(
        context,
        size: size,
      ).copyWith(fontWeight: FontWeight.w700),
    ),
  );
}

const _mirrorWords = [
  'PRISM',
  'GLADE',
  'FJORD',
  'BRICK',
  'NEPAL',
  'SQUID',
  'CLERK',
  'GRAPE',
  'KJ47',
  'R2FG',
  'B3PZ',
  'LG59',
  'P4RQ',
];

Puzzle mirrorImage(Random r, int l) {
  final w = pick(r, _mirrorWords);
  final kind = pick(r, ['h', 'v']);
  final others = [
    'h',
    'v',
    'r',
    'n',
  ].where((k) => k != kind).map((k) => '$k:$w');
  return Puzzle(
    question: kind == 'h'
        ? 'Mirror on the right'
        : 'Mirror underneath (like water)',
    visual: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _flipped(context, 'n:$w', size: 36),
            if (kind == 'h') ...[
              const SizedBox(width: 14),
              Container(
                width: 3,
                height: 54,
                color: Palette.of(context).accent,
              ),
            ],
          ],
        ),
        if (kind == 'v') ...[
          const SizedBox(height: 8),
          Container(width: 140, height: 3, color: Palette.of(context).accent),
        ],
        const SizedBox(height: 18),
        Text(
          'What does the reflection look like?',
          style: Txt.headline(context),
        ),
      ],
    ),
    instruction: kind == 'h'
        ? 'Mirror on the right'
        : 'Mirror underneath, like a lake',
    answer: choices(
      r,
      '$kind:$w',
      others,
      render: (c, o, _) => _flipped(c, o, size: 24),
    ),
  );
}

// ---------------------------------------------------------------- grid path

const _arrow = {'up': '↑', 'down': '↓', 'left': '←', 'right': '→'};

Puzzle gridPath(Random r, int l) {
  final n = l <= 2 ? 3 : 4;
  final letters = 'ABCDEFGHIJKLMNOP'.substring(0, n * n);
  for (;;) {
    var row = r.nextInt(n), col = r.nextInt(n);
    final start = letters[row * n + col];
    final moves = <String>[];
    var ok = true;
    for (var i = 0; i < 2 + l; i++) {
      final dir = pick(r, _arrow.keys.toList());
      final (dr, dc) = switch (dir) {
        'up' => (-1, 0),
        'down' => (1, 0),
        'left' => (0, -1),
        _ => (0, 1),
      };
      if (row + dr < 0 || row + dr >= n || col + dc < 0 || col + dc >= n) {
        ok = false;
        break;
      }
      row += dr;
      col += dc;
      moves.add(_arrow[dir]!);
    }
    if (!ok) continue;
    final end = letters[row * n + col];
    final neighbours = [
      for (final (dr, dc) in const [
        (0, 1),
        (1, 0),
        (0, -1),
        (-1, 0),
        (1, 1),
        (-1, -1),
      ])
        if (row + dr >= 0 && row + dr < n && col + dc >= 0 && col + dc < n)
          letters[(row + dr) * n + col + dc],
    ];
    // Memorise the grid, then move without seeing it.
    return Puzzle(
      question: 'Start at $start and move  ${moves.join(' ')}',
      reveal: [
        RevealStep(
          ms: 2200 + 600 * l,
          builder: (context) => _LetterGrid(letters, n),
        ),
      ],
      visual: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Start at $start', style: Txt.headline(context)),
          const SizedBox(height: 12),
          Text(moves.join('  '), style: Txt.display(context, size: 34)),
          const SizedBox(height: 12),
          Text('Where do you end up?', style: Txt.secondary(context)),
        ],
      ),
      instruction: 'Memorise the grid, then follow the arrows in your head',
      answer: choices(
        r,
        end,
        shuffled(r, neighbours)..addAll(shuffled(r, letters.split(''))),
      ),
    );
  }
}

class _LetterGrid extends StatelessWidget {
  const _LetterGrid(this.letters, this.n);

  final String letters;
  final int n;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return SizedBox(
      width: n * 64.0,
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final c in letters.split(''))
            Container(
              width: 58,
              height: 58,
              alignment: Alignment.center,
              decoration: squircle(14, color: p.surface),
              child: Text(c, style: Txt.display(context, size: 24)),
            ),
        ],
      ),
    );
  }
}
