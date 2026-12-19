import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../challenges/puzzle.dart';

/// Colour tokens taken from Apple's system colours (iOS 26 / macOS Tahoe).
class Palette {
  const Palette({
    required this.bg,
    required this.surface,
    required this.raised,
    required this.fill,
    required this.hairline,
    required this.text,
    required this.secondary,
    required this.tertiary,
    required this.accent,
    required this.success,
    required this.danger,
    required this.glass,
    required this.glassEdge,
    required this.dark,
  });

  /// Grouped background.
  final Color bg;

  /// Cards and grouped rows.
  final Color surface;

  /// Keys and controls sitting on a card or on the background.
  final Color raised;

  /// Secondary fills (secondary buttons, tracks).
  final Color fill;
  final Color hairline;
  final Color text;
  final Color secondary;
  final Color tertiary;
  final Color accent;
  final Color success;
  final Color danger;

  /// Translucent material tint and its specular edge.
  final Color glass;
  final Color glassEdge;
  final bool dark;

  static const light = Palette(
    bg: Color(0xFFF2F2F7),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFFFFFFF),
    fill: Color(0x1F767680),
    hairline: Color(0x2E3C3C43),
    text: Color(0xFF000000),
    secondary: Color(0x993C3C43),
    tertiary: Color(0x4D3C3C43),
    accent: Color(0xFF007AFF),
    success: Color(0xFF34C759),
    danger: Color(0xFFFF3B30),
    glass: Color(0xB8FFFFFF),
    glassEdge: Color(0x99FFFFFF),
    dark: false,
  );

  static const darkPalette = Palette(
    bg: Color(0xFF000000),
    surface: Color(0xFF1C1C1E),
    raised: Color(0xFF2C2C2E),
    fill: Color(0x3D767680),
    hairline: Color(0x5C545458),
    text: Color(0xFFFFFFFF),
    secondary: Color(0x99EBEBF5),
    tertiary: Color(0x4DEBEBF5),
    accent: Color(0xFF0A84FF),
    success: Color(0xFF30D158),
    danger: Color(0xFFFF453A),
    glass: Color(0xA626262A),
    glassEdge: Color(0x24FFFFFF),
    dark: true,
  );

  static Palette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkPalette : light;
}

extension SkillStyle on Skill {
  Color get color => switch (this) {
    Skill.math => const Color(0xFF007AFF),
    Skill.words => const Color(0xFFFF2D55),
    Skill.spatial => const Color(0xFF30B0C7),
    Skill.memory => const Color(0xFFAF52DE),
    Skill.focus => const Color(0xFFFF9500),
    Skill.logic => const Color(0xFF34C759),
  };

  IconData get icon => switch (this) {
    Skill.math => CupertinoIcons.number,
    Skill.words => CupertinoIcons.textformat,
    Skill.spatial => CupertinoIcons.cube,
    Skill.memory => CupertinoIcons.square_stack_3d_up_fill,
    Skill.focus => CupertinoIcons.scope,
    Skill.logic => CupertinoIcons.lightbulb_fill,
  };
}

const tabular = [FontFeature.tabularFigures()];

/// Apple's continuous-corner ("squircle") shape.
ShapeDecoration squircle(
  double radius, {
  Color? color,
  BorderSide side = BorderSide.none,
  List<BoxShadow>? shadows,
}) => ShapeDecoration(
  color: color,
  shadows: shadows,
  shape: RoundedSuperellipseBorder(
    borderRadius: BorderRadius.circular(radius),
    side: side,
  ),
);

/// Type ramp following Apple's text styles. Inter is set slightly tighter
/// than its defaults so it sits closer to SF Pro.
class Txt {
  static TextStyle largeTitle(BuildContext c) => TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.1,
    height: 1.15,
    color: Palette.of(c).text,
  );

  /// Section headers (Fitness / Health style).
  static TextStyle title(BuildContext c) => TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    color: Palette.of(c).text,
  );

  static TextStyle headline(BuildContext c) => TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.45,
    color: Palette.of(c).text,
  );

  static TextStyle body(BuildContext c) => TextStyle(
    fontSize: 17,
    letterSpacing: -0.45,
    height: 1.3,
    color: Palette.of(c).text,
  );

  static TextStyle secondary(BuildContext c) => TextStyle(
    fontSize: 15,
    letterSpacing: -0.25,
    height: 1.3,
    color: Palette.of(c).secondary,
  );

  static TextStyle caption(BuildContext c) => TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.05,
    color: Palette.of(c).secondary,
  );

  static TextStyle display(BuildContext c, {double size = 44}) => TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w600,
    letterSpacing: -size * .028,
    color: Palette.of(c).text,
    fontFeatures: tabular,
  );
}

ThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? Palette.darkPalette : Palette.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: p.accent,
    brightness: brightness,
  ).copyWith(primary: p.accent, surface: p.surface);
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: p.bg,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
    dividerColor: p.hairline,
    textSelectionTheme: TextSelectionThemeData(cursorColor: p.accent),
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final platform in TargetPlatform.values)
          platform: const CupertinoPageTransitionsBuilder(),
      },
    ),
    cupertinoOverrideTheme: CupertinoThemeData(
      brightness: brightness,
      primaryColor: p.accent,
    ),
  );
}
