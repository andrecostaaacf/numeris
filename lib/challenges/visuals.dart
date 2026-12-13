import 'package:flutter/cupertino.dart';

import '../ui/theme.dart';

/// Shapes used by shape algebra and symbol counting.
enum Shape { square, circle, triangle, star, heart }

extension ShapeStyle on Shape {
  IconData get icon => switch (this) {
    Shape.square => CupertinoIcons.square_fill,
    Shape.circle => CupertinoIcons.circle_fill,
    Shape.triangle => CupertinoIcons.triangle_fill,
    Shape.star => CupertinoIcons.star_fill,
    Shape.heart => CupertinoIcons.heart_fill,
  };

  Color get color => switch (this) {
    Shape.square => const Color(0xFF007AFF),
    Shape.circle => const Color(0xFFFF9500),
    Shape.triangle => const Color(0xFF34C759),
    Shape.star => const Color(0xFFAF52DE),
    Shape.heart => const Color(0xFFFF2D55),
  };

  String get glyph => switch (this) {
    Shape.square => '■',
    Shape.circle => '●',
    Shape.triangle => '▲',
    Shape.star => '★',
    Shape.heart => '♥',
  };

  String get plural => switch (this) {
    Shape.square => 'squares',
    Shape.circle => 'circles',
    Shape.triangle => 'triangles',
    Shape.star => 'stars',
    Shape.heart => 'hearts',
  };
}

/// A row of tokens: either a [Shape] or a piece of text.
class TokenLine extends StatelessWidget {
  const TokenLine(this.tokens, {super.key, this.size = 30});

  final List<Object> tokens;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final t in tokens)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: t is Shape
              ? Icon(t.icon, color: t.color, size: size)
              : Text('$t', style: Txt.display(context, size: size * .95)),
        ),
    ],
  );
}

/// A square grid of numbers (magic squares, number puzzles).
class NumberGrid extends StatelessWidget {
  const NumberGrid(this.cells, {super.key, required this.size, this.ask});

  /// Row-major; `null` renders as blank.
  final List<String?> cells;
  final int size;
  final int? ask;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return SizedBox(
      width: size * 68.0,
      child: GridView.count(
        crossAxisCount: size,
        shrinkWrap: true,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (var i = 0; i < cells.length; i++)
            Container(
              alignment: Alignment.center,
              decoration: squircle(
                14,
                color: i == ask ? p.accent.withValues(alpha: .14) : p.surface,
              ),
              child: Text(
                i == ask ? '?' : (cells[i] ?? ''),
                style: Txt.display(
                  context,
                  size: 24,
                ).copyWith(color: i == ask ? p.accent : p.text),
              ),
            ),
        ],
      ),
    );
  }
}

/// Dots at fixed relative positions (0..1) inside a framed box.
class DotField extends StatelessWidget {
  const DotField(this.points, {super.key, this.color});

  final List<Offset> points;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      width: 280,
      height: 200,
      decoration: squircle(24, color: p.surface),
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          children: [
            for (final o in points)
              Positioned(
                left: 14 + o.dx * (box.maxWidth - 40),
                top: 14 + o.dy * (box.maxHeight - 40),
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color ?? p.text,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A grid of shapes (symbol counting).
class ShapeGrid extends StatelessWidget {
  const ShapeGrid(this.shapes, {super.key, required this.columns});

  final List<Shape> shapes;
  final int columns;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: columns * 40.0,
    child: Wrap(
      children: [
        for (final s in shapes)
          SizedBox(
            width: 40,
            height: 40,
            child: Icon(s.icon, color: s.color, size: 24),
          ),
      ],
    ),
  );
}

/// A word printed in a colour (Stroop).
class InkWord extends StatelessWidget {
  const InkWord(this.word, this.color, {super.key});

  final String word;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    word.toUpperCase(),
    style: Txt.display(
      context,
      size: 48,
    ).copyWith(color: color, fontWeight: FontWeight.w700, letterSpacing: 1),
  );
}

/// Several lines of text, centred, used in memorise phases.
class TextStack extends StatelessWidget {
  const TextStack(this.lines, {super.key, this.size = 24});

  final List<String> lines;
  final double size;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final line in lines)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Text(
            line,
            style: Txt.display(context, size: size),
            textAlign: TextAlign.center,
          ),
        ),
    ],
  );
}
