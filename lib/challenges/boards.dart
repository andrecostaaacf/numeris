import 'dart:async';

import 'package:flutter/cupertino.dart';

import '../ui/theme.dart';
import '../ui/widgets.dart';

typedef Done = void Function(bool correct);

/// A square board that fits the available width.
class _Board extends StatelessWidget {
  const _Board({
    required this.size,
    required this.cell,
    this.maxWidth = 340,
    this.gap = 6,
  });

  final int size;
  final Widget Function(int index, double side) cell;
  final double maxWidth;
  final double gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = [
        box.maxWidth,
        maxWidth,
        box.maxHeight.isFinite ? box.maxHeight : maxWidth,
      ].reduce((a, b) => a < b ? a : b);
      final side = (width - gap * (size - 1)) / size;
      return SizedBox(
        width: width,
        height: width,
        child: Column(
          children: [
            for (var row = 0; row < size; row++) ...[
              if (row > 0) SizedBox(height: gap),
              Row(
                children: [
                  for (var col = 0; col < size; col++) ...[
                    if (col > 0) SizedBox(width: gap),
                    SizedBox(
                      width: side,
                      height: side,
                      child: cell(row * size + col, side),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      );
    },
  );
}

class _Cell extends StatelessWidget {
  const _Cell({this.color, this.child, this.onTap, this.border});

  final Color? color;
  final Widget? child;
  final VoidCallback? onTap;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      alignment: Alignment.center,
      decoration: squircle(
        12,
        color: color ?? p.surface,
        side: border == null
            ? BorderSide.none
            : BorderSide(color: border!, width: 2),
      ),
      child: child,
    );
    return onTap == null
        ? box
        : Pressable(onTap: onTap, pressedOpacity: .7, child: box);
  }
}

class _Status extends StatelessWidget {
  const _Status(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Text(
      text,
      style: Txt.secondary(context).copyWith(fontSize: 14),
      textAlign: TextAlign.center,
    ),
  );
}

// ------------------------------------------------------------ tile memory

/// Memorise highlighted tiles (or a flashing sequence) and tap them back.
class TileMemory extends StatefulWidget {
  const TileMemory({
    super.key,
    required this.size,
    required this.targets,
    required this.ordered,
    required this.showMs,
    required this.onDone,
  });

  final int size;
  final List<int> targets;
  final bool ordered;
  final int showMs;
  final Done onDone;

  @override
  State<TileMemory> createState() => _TileMemoryState();
}

class _TileMemoryState extends State<TileMemory> {
  final _found = <int>{};
  int? _lit;
  int? _wrong;
  bool _input = false;
  bool _over = false;

  @override
  void initState() {
    super.initState();
    _play();
  }

  Future<void> _play() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (widget.ordered) {
      for (final t in widget.targets) {
        if (!mounted) return;
        setState(() => _lit = t);
        await Future<void>.delayed(Duration(milliseconds: widget.showMs));
        if (!mounted) return;
        setState(() => _lit = null);
        await Future<void>.delayed(const Duration(milliseconds: 180));
      }
    } else {
      setState(() => _lit = -1);
      await Future<void>.delayed(Duration(milliseconds: widget.showMs));
    }
    if (!mounted) return;
    setState(() {
      _lit = null;
      _input = true;
    });
  }

  void _tap(int i) {
    if (!_input || _over || _found.contains(i)) return;
    final ok = widget.ordered
        ? widget.targets[_found.length] == i
        : widget.targets.contains(i);
    setState(() {
      if (ok) {
        _found.add(i);
      } else {
        _wrong = i;
      }
    });
    if (!ok || _found.length == widget.targets.length) {
      _over = true;
      Future<void>.delayed(Duration(milliseconds: ok ? 350 : 1100), () {
        if (mounted) widget.onDone(ok);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = p.accent;
    final status = !_input
        ? (widget.ordered ? 'Watch the order' : 'Memorise the tiles')
        : '${_found.length} of ${widget.targets.length}';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Status(status),
        Flexible(
          child: _Board(
            size: widget.size,
            cell: (i, _) {
              final show = _lit == -1 ? widget.targets.contains(i) : _lit == i;
              final reveal =
                  _over &&
                  _wrong != null &&
                  widget.targets.contains(i) &&
                  !_found.contains(i);
              Color? color;
              if (show || _found.contains(i)) color = c;
              if (reveal) color = c.withValues(alpha: .3);
              if (_wrong == i) color = p.danger;
              return _Cell(color: color, onTap: _input ? () => _tap(i) : null);
            },
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------ schulte

class SchulteTable extends StatefulWidget {
  const SchulteTable({
    super.key,
    required this.size,
    required this.layout,
    required this.onDone,
  });

  final int size;
  final List<int> layout;
  final Done onDone;

  @override
  State<SchulteTable> createState() => _SchulteTableState();
}

class _SchulteTableState extends State<SchulteTable> {
  int _next = 1;
  int _mistakes = 0;
  int? _wrong;

  void _tap(int value) {
    if (_next > widget.layout.length) return;
    if (value == _next) {
      setState(() {
        _next++;
        _wrong = null;
      });
      if (_next > widget.layout.length) {
        Future<void>.delayed(const Duration(milliseconds: 250), () {
          if (mounted) widget.onDone(_mistakes <= 2);
        });
      }
    } else {
      setState(() {
        _mistakes++;
        _wrong = value;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Status(
          _next > widget.layout.length
              ? 'Done'
              : 'Find $_next${_mistakes > 0 ? '  ·  $_mistakes miss${_mistakes == 1 ? '' : 'es'}' : ''}',
        ),
        Flexible(
          child: _Board(
            size: widget.size,
            maxWidth: 380,
            gap: 5,
            cell: (i, side) {
              final v = widget.layout[i];
              final done = v < _next;
              return _Cell(
                color: _wrong == v ? p.danger.withValues(alpha: .15) : null,
                onTap: () => _tap(v),
                child: Text(
                  '$v',
                  style: Txt.display(context, size: side * .36).copyWith(
                    color: done ? p.tertiary : p.text,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------ odd glyph

class OddGlyph extends StatefulWidget {
  const OddGlyph({
    super.key,
    required this.size,
    required this.common,
    required this.odd,
    required this.oddIndex,
    required this.onDone,
  });

  final int size;
  final String common;
  final String odd;
  final int oddIndex;
  final Done onDone;

  @override
  State<OddGlyph> createState() => _OddGlyphState();
}

class _OddGlyphState extends State<OddGlyph> {
  int? _tapped;

  void _tap(int i) {
    if (_tapped != null) return;
    setState(() => _tapped = i);
    final ok = i == widget.oddIndex;
    Future<void>.delayed(Duration(milliseconds: ok ? 250 : 1000), () {
      if (mounted) widget.onDone(ok);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return _Board(
      size: widget.size,
      maxWidth: 360,
      gap: 4,
      cell: (i, side) {
        final isOdd = i == widget.oddIndex;
        Color? border;
        if (_tapped != null && isOdd) border = p.success;
        if (_tapped == i && !isOdd) border = p.danger;
        return _Cell(
          border: border,
          onTap: () => _tap(i),
          child: Text(
            isOdd ? widget.odd : widget.common,
            style: TextStyle(
              fontSize: side * .5,
              color: p.text,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      },
    );
  }
}

// ------------------------------------------------------------ mini sudoku

class MiniSudoku extends StatefulWidget {
  const MiniSudoku({
    super.key,
    required this.n,
    required this.boxRows,
    required this.boxCols,
    required this.solution,
    required this.givens,
    required this.onDone,
  });

  final int n;
  final int boxRows;
  final int boxCols;
  final List<int> solution;
  final List<bool> givens;
  final Done onDone;

  @override
  State<MiniSudoku> createState() => _MiniSudokuState();
}

class _MiniSudokuState extends State<MiniSudoku> {
  late final List<int> _values = [
    for (var i = 0; i < widget.solution.length; i++)
      widget.givens[i] ? widget.solution[i] : 0,
  ];
  int? _selected;
  bool _over = false;
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    _selected = _values.indexOf(0);
  }

  void _enter(int v) {
    final s = _selected;
    if (s == null || widget.givens[s] || _over) return;
    setState(() {
      _values[s] = v;
      _checked = false;
      if (v != 0) {
        final nextEmpty = _values.indexWhere((x) => x == 0, s);
        _selected = nextEmpty >= 0
            ? nextEmpty
            : (_values.contains(0) ? _values.indexOf(0) : s);
      }
    });
    if (!_values.contains(0)) {
      final ok = List.generate(
        _values.length,
        (i) => _values[i] == widget.solution[i],
      ).every((x) => x);
      if (ok) {
        _over = true;
        Future<void>.delayed(const Duration(milliseconds: 300), () {
          if (mounted) widget.onDone(true);
        });
      } else {
        setState(() => _checked = true);
      }
    }
  }

  void _giveUp() {
    if (_over) return;
    setState(() {
      _over = true;
      for (var i = 0; i < _values.length; i++) {
        _values[i] = widget.solution[i];
      }
    });
    Future<void>.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) widget.onDone(false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final n = widget.n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Status(
          _checked
              ? 'Not quite — red cells clash'
              : 'Each row, column and box holds 1–$n once',
        ),
        Flexible(
          child: _Board(
            size: n,
            maxWidth: 330,
            gap: 3,
            cell: (i, side) {
              final row = i ~/ n, col = i % n;
              final given = widget.givens[i];
              final v = _values[i];
              final clash = _checked && v != widget.solution[i];
              final boxTint =
                  ((row ~/ widget.boxRows) + (col ~/ widget.boxCols)).isEven;
              return _Cell(
                color: _selected == i
                    ? p.accent.withValues(alpha: .16)
                    : (boxTint ? p.surface : p.fill.withValues(alpha: .6)),
                border: _selected == i ? p.accent : null,
                onTap: given ? null : () => setState(() => _selected = i),
                child: Text(
                  v == 0 ? '' : '$v',
                  style: Txt.display(context, size: side * .42).copyWith(
                    fontWeight: given ? FontWeight.w700 : FontWeight.w400,
                    color: clash ? p.danger : (given ? p.text : p.accent),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            for (var v = 1; v <= n; v++)
              SizedBox(
                width: 48,
                child: Button('$v', primary: false, onTap: () => _enter(v)),
              ),
            SizedBox(
              width: 48,
              child: Button(
                '',
                icon: CupertinoIcons.delete_left,
                primary: false,
                onTap: () => _enter(0),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Button(
          'Show solution',
          primary: false,
          color: p.secondary,
          height: 36,
          onTap: _giveUp,
        ),
      ],
    );
  }
}

// ------------------------------------------------------------ anagram

class AnagramBoard extends StatefulWidget {
  const AnagramBoard({
    super.key,
    required this.word,
    required this.letters,
    required this.onDone,
  });

  final String word;
  final List<String> letters;
  final Done onDone;

  @override
  State<AnagramBoard> createState() => _AnagramBoardState();
}

class _AnagramBoardState extends State<AnagramBoard> {
  final _used = <int>[];
  bool _wrong = false;
  bool _over = false;

  String get _typed => _used.map((i) => widget.letters[i]).join();

  void _tap(int i) {
    if (_over || _used.contains(i)) return;
    setState(() {
      _used.add(i);
      _wrong = false;
    });
    if (_used.length == widget.letters.length) {
      if (_typed == widget.word) {
        _over = true;
        Future<void>.delayed(const Duration(milliseconds: 300), () {
          if (mounted) widget.onDone(true);
        });
      } else {
        setState(() => _wrong = true);
        Timer(const Duration(milliseconds: 600), () {
          if (mounted) setState(_used.clear);
        });
      }
    }
  }

  void _giveUp() {
    if (_over) return;
    setState(() => _over = true);
    Future<void>.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) widget.onDone(false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final shown = _over && _typed != widget.word ? widget.word : _typed;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _Status('Tap the letters in order'),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < widget.letters.length; i++)
              Container(
                width: 38,
                height: 46,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: _wrong ? p.danger : p.tertiary,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  i < shown.length ? shown[i] : '',
                  style: Txt.display(context, size: 26).copyWith(
                    color: _wrong
                        ? p.danger
                        : (_over && _typed != widget.word
                              ? p.secondary
                              : p.text),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < widget.letters.length; i++)
              Pressable(
                onTap: _used.contains(i) ? null : () => _tap(i),
                child: Container(
                  width: 50,
                  height: 50,
                  alignment: Alignment.center,
                  decoration: squircle(14, color: p.surface),
                  child: Text(
                    widget.letters[i],
                    style: Txt.display(context, size: 22),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Button(
              'Undo',
              primary: false,
              height: 36,
              icon: CupertinoIcons.delete_left,
              onTap: () {
                if (_used.isNotEmpty && !_over)
                  setState(() => _used.removeLast());
              },
            ),
            const SizedBox(width: 8),
            Button(
              'Show word',
              primary: false,
              color: p.secondary,
              height: 36,
              onTap: _giveUp,
            ),
          ],
        ),
      ],
    );
  }
}
