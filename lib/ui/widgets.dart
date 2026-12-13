import 'dart:ui' show ImageFilter;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'theme.dart';

/// Dims and slightly shrinks on press, like UIKit controls. No ripple.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedOpacity = .7,
    this.pressedScale = .97,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedOpacity;
  final double pressedScale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapCancel: enabled ? () => setState(() => _down = false) : null,
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? widget.pressedScale : 1,
          duration: Duration(milliseconds: _down ? 60 : 220),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            duration: Duration(milliseconds: _down ? 50 : 200),
            opacity: !enabled ? .35 : (_down ? widget.pressedOpacity : 1),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Centres content with a comfortable reading width.
class Readable extends StatelessWidget {
  const Readable({
    super.key,
    required this.child,
    this.maxWidth = 680,
    this.alignment = Alignment.center,
  });

  final Widget child;
  final double maxWidth;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Align(
    alignment: alignment,
    heightFactor: alignment == Alignment.center ? null : 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

/// Translucent "Liquid Glass"-style material for floating controls.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = 28,
    this.padding = EdgeInsets.zero,
    this.capsule = false,
  });

  final Widget child;
  final double radius;
  final EdgeInsets padding;
  final bool capsule;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final ShapeBorder shape = capsule
        ? StadiumBorder(side: BorderSide(color: p.glassEdge, width: .8))
        : RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(radius),
            side: BorderSide(color: p.glassEdge, width: .8),
          );
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: shape,
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.dark ? .5 : .08),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: shape),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: DecoratedBox(
            decoration: ShapeDecoration(color: p.glass, shape: shape),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// Large-title page used by the main tabs.
class TabPage extends StatelessWidget {
  const TabPage({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.children,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        20,
        24,
        20,
        120 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Readable(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (subtitle != null)
                          Text(
                            subtitle!.toUpperCase(),
                            style: Txt.caption(
                              context,
                            ).copyWith(color: p.secondary, letterSpacing: .2),
                          ),
                        if (subtitle != null) const SizedBox(height: 2),
                        Text(title, style: Txt.largeTitle(context)),
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: 20),
              ...children,
            ],
          ),
        ),
      ],
    );
  }
}

/// An inset grouped list: white rows on the grouped background, no borders.
class Section extends StatelessWidget {
  const Section({
    super.key,
    this.header,
    this.footer,
    required this.children,
    this.inset = 60,
  });

  final String? header;
  final String? footer;
  final List<Widget> children;

  /// Where separators start (aligned with row text).
  final double inset;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
              child: Text(header!, style: Txt.title(context)),
            ),
          DecoratedBox(
            decoration: squircle(24, color: p.surface),
            child: ClipRSuperellipse(
              borderRadius: BorderRadius.circular(24),
              child: Column(
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0)
                      Padding(
                        padding: EdgeInsets.only(left: inset),
                        child: Container(height: .5, color: p.hairline),
                      ),
                    children[i],
                  ],
                ],
              ),
            ),
          ),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                footer!,
                style: Txt.secondary(context).copyWith(fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }
}

/// Rounded-square coloured icon, as in Settings, with a soft top light.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, this.color, {super.key, this.size = 30});

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: ShapeDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color.lerp(color, Colors.white, .12)!, color],
      ),
      shape: RoundedSuperellipseBorder(
        borderRadius: BorderRadius.circular(size * .27),
      ),
    ),
    child: Icon(icon, color: Colors.white, size: size * .56),
  );
}

class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.chevron = true,
    this.titleColor,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool chevron;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 14)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: Txt.body(context).copyWith(color: titleColor),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      subtitle!,
                      style: Txt.secondary(context).copyWith(fontSize: 14),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            if (onTap != null && chevron) ...[
              const SizedBox(width: 8),
              Icon(CupertinoIcons.chevron_forward, size: 15, color: p.tertiary),
            ],
          ],
        ),
      ),
    );
    return onTap == null
        ? row
        : Pressable(
            onTap: onTap,
            pressedScale: 1,
            pressedOpacity: .5,
            child: row,
          );
  }
}

/// Capsule button. Primary is filled with the accent; secondary is a grey
/// fill with accent text, as in iOS 26.
class Button extends StatelessWidget {
  const Button(
    this.label, {
    super.key,
    this.onTap,
    this.icon,
    this.primary = true,
    this.color,
    this.height = 50,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool primary;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final bg = primary ? (color ?? p.accent) : p.fill;
    final fg = primary ? Colors.white : (color ?? p.accent);
    return Pressable(
      onTap: onTap,
      child: Container(
        height: height,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 17, color: fg),
              if (label.isNotEmpty) const SizedBox(width: 7),
            ],
            if (label.isNotEmpty)
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: fg,
                    fontSize: height >= 46 ? 17 : 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Top bar for pushed screens: floating round glass buttons, centred title.
class NavBar extends StatelessWidget {
  const NavBar({super.key, this.title, this.leading, this.trailing});

  final String? title;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 60,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Align(alignment: Alignment.centerLeft, child: leading),
          ),
          Expanded(
            child: Text(
              title ?? '',
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: Txt.headline(context),
            ),
          ),
          SizedBox(
            width: 100,
            child: Align(alignment: Alignment.centerRight, child: trailing),
          ),
        ],
      ),
    ),
  );
}

/// Round glass button with an icon, or a glass capsule with a label.
class BarButton extends StatelessWidget {
  const BarButton({super.key, required this.onTap, this.icon, this.label});

  final VoidCallback onTap;
  final IconData? icon;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Pressable(
      onTap: onTap,
      pressedScale: .92,
      child: Glass(
        capsule: true,
        child: SizedBox(
          height: 40,
          width: label == null ? 40 : null,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: label == null ? 0 : 16),
            child: Center(
              child: label == null
                  ? Icon(icon, size: 18, color: p.text)
                  : Text(
                      label!,
                      style: Txt.headline(context).copyWith(fontSize: 15),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small tinted capsule label.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.color, this.icon});

  final String text;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = color ?? p.secondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: ShapeDecoration(
        color: color == null ? p.fill : c.withValues(alpha: .14),
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: c),
            const SizedBox(width: 5),
          ],
          Text(
            text,
            style: TextStyle(
              color: color == null ? p.secondary : c,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.1,
              fontFeatures: tabular,
            ),
          ),
        ],
      ),
    );
  }
}

/// A plain card on the grouped background.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: squircle(24, color: Palette.of(context).surface),
    child: child,
  );
}

/// Capsule segmented control with a sliding white thumb.
class Segmented<T extends Object> extends StatelessWidget {
  const Segmented({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final Map<T, String> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final keys = items.keys.toList();
    final index = keys.indexOf(value).clamp(0, keys.length - 1);
    return Container(
      height: 36,
      padding: const EdgeInsets.all(3),
      decoration: ShapeDecoration(color: p.fill, shape: const StadiumBorder()),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth / keys.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                left: w * index,
                top: 0,
                bottom: 0,
                width: w,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: p.dark ? const Color(0xFF636366) : Colors.white,
                    shape: const StadiumBorder(),
                    shadows: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .1),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  for (final k in keys)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onChanged(k),
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: Center(
                            child: Text(
                              items[k]!,
                              style: TextStyle(
                                fontSize: 14,
                                letterSpacing: -0.2,
                                fontWeight: k == value
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: p.text,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
