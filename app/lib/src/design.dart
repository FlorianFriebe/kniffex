import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/kniffex_theme.dart';

export '../theme/kniffex_theme.dart';

/// Kerbe-Rahmen-Varianten nach Design-System V2 §4.1.
enum KerbeVariant { card, control, primary, highlight, recessed, badge, dock }

/// Signatur-Rahmen mit ausgesparten Pixel-Ecken, harter Extrusion und Fase (§4.1).
class Kerbe extends StatelessWidget {
  const Kerbe({
    super.key,
    required this.child,
    this.variant = KerbeVariant.card,
    this.fillColor,
    this.borderColor,
    this.pressedOffset = 0,
    this.focused = false,
  });

  final Widget child;
  final KerbeVariant variant;
  final Color? fillColor;
  final Color? borderColor;
  final double pressedOffset;
  final bool focused;

  double _borderWidth(KniffexMetrics m) => switch (variant) {
    KerbeVariant.recessed || KerbeVariant.badge => 2.0,
    _ => m.borderWidth,
  };

  double _extrusion(KniffexMetrics m) => switch (variant) {
    KerbeVariant.card => m.cardExtrusion,
    KerbeVariant.control => m.controlExtrusion,
    KerbeVariant.primary => m.primaryExtrusion,
    KerbeVariant.highlight => m.highlightExtrusion,
    KerbeVariant.recessed => 0.0,
    KerbeVariant.badge => m.badgeExtrusion,
    KerbeVariant.dock => m.cardExtrusion,
  };

  Color _defaultForeground(KniffexColors c) => switch (variant) {
    KerbeVariant.primary => c.onAccentPrimary,
    KerbeVariant.highlight => c.onHeld,
    KerbeVariant.dock || KerbeVariant.recessed => c.trayInk,
    _ => c.ink,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.kxColors;
    final metrics = context.kxMetrics;
    final b = _borderWidth(metrics);
    final ext = _extrusion(metrics);
    final fg = _defaultForeground(colors);
    final topPad = b;
    final bottomPad = ext > 0 ? ext : b;

    return Padding(
      padding: EdgeInsets.fromLTRB(b, topPad, b, bottomPad),
      child: CustomPaint(
        painter: KerbeBoxPainter(
          colors: colors,
          metrics: metrics,
          variant: variant,
          fillColor: fillColor,
          borderColor: borderColor,
          pressedOffset: pressedOffset,
          focused: focused,
        ),
        child: Transform.translate(
          offset: Offset(0, pressedOffset),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: fg),
            child: IconTheme.merge(
              data: IconThemeData(color: fg),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// CustomPainter für alle Kerbe-Varianten (exakt auf ganze Pixel, kein Blur).
class KerbeBoxPainter extends CustomPainter {
  const KerbeBoxPainter({
    required this.colors,
    required this.metrics,
    required this.variant,
    this.fillColor,
    this.borderColor,
    this.pressedOffset = 0,
    this.focused = false,
  });

  final KniffexColors colors;
  final KniffexMetrics metrics;
  final KerbeVariant variant;
  final Color? fillColor;
  final Color? borderColor;
  final double pressedOffset;
  final bool focused;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width.roundToDouble();
    final h = size.height.roundToDouble();
    if (w <= 0 || h <= 0) return;

    final b = switch (variant) {
      KerbeVariant.recessed || KerbeVariant.badge => 2.0,
      _ => metrics.borderWidth,
    };
    final baseExt = switch (variant) {
      KerbeVariant.card => metrics.cardExtrusion,
      KerbeVariant.control => metrics.controlExtrusion,
      KerbeVariant.primary => metrics.primaryExtrusion,
      KerbeVariant.highlight => metrics.highlightExtrusion,
      KerbeVariant.recessed => 0.0,
      KerbeVariant.badge => metrics.badgeExtrusion,
      KerbeVariant.dock => metrics.cardExtrusion,
    };
    final dy = pressedOffset.roundToDouble();
    final ext = (baseExt - dy).clamp(0.0, baseExt);

    final paint = Paint()..isAntiAlias = false;
    void box(double x, double y, double width, double height, Color color) {
      if (width <= 0 || height <= 0) return;
      canvas.drawRect(Rect.fromLTWH(x, y, width, height), paint..color = color);
    }

    final fill =
        fillColor ??
        switch (variant) {
          KerbeVariant.card => colors.surface,
          KerbeVariant.control => colors.surfaceAlt,
          KerbeVariant.primary => colors.accentPrimary,
          KerbeVariant.highlight => colors.held,
          KerbeVariant.recessed => colors.trayBg,
          KerbeVariant.badge => colors.surfaceAlt,
          KerbeVariant.dock => colors.dockBg,
        };

    final border =
        borderColor ??
        switch (variant) {
          KerbeVariant.dock => colors.dockBorder,
          KerbeVariant.recessed => colors.shadow,
          KerbeVariant.primary => colors.shadow,
          _ => colors.border,
        };

    final shadow = variant == KerbeVariant.dock
        ? colors.dockShadow
        : colors.shadow;

    // 1. Harte Extrusion unter dem Kasten
    if (ext > 0) {
      box(0, dy + h, w, ext, shadow);
    }

    // 2. Kerbe-Kontur (4 Seitenbalken ohne Ecken!)
    box(0, dy - b, w, b, border);
    box(-b, dy, b, h, border);
    box(w, dy, b, h, border);
    box(0, dy + h, w, b, border);

    // 3. Füllung
    box(0, dy, w, h, fill);

    // 4. Innere Fase / Mulden-Schatten
    switch (variant) {
      case KerbeVariant.recessed:
        box(0, dy, w, 3, colors.trayBevelDark);
        box(0, dy + 3, 3, h - 3, colors.trayBevelDark);
        box(3, dy + h - 2, w - 3, 2, colors.trayBevelLight);
        box(w - 2, dy + 3, 2, h - 5, colors.trayBevelLight);
      case KerbeVariant.highlight:
        box(0, dy, w, b, colors.highlightBevelLight);
        box(0, dy + b, b, h - b, colors.highlightBevelLight);
        if (dy == 0) {
          box(b, dy + h - b, w - b, b, colors.highlightBevelDark);
          box(w - b, dy + b, b, h - b * 2, colors.highlightBevelDark);
        }
      case KerbeVariant.dock:
        box(0, dy, w, b, colors.trayBevelLight);
        box(0, dy + b, b, h - b, colors.trayBevelLight);
      case KerbeVariant.badge:
        box(0, dy, w, 1, colors.bevelLight);
      case KerbeVariant.card:
      case KerbeVariant.control:
      case KerbeVariant.primary:
        final bevel = variant == KerbeVariant.control ? 2.0 : b;
        box(0, dy, w, bevel, colors.bevelLight);
        box(0, dy + bevel, bevel, h - bevel, colors.bevelLight);
        if (dy == 0 && variant != KerbeVariant.control) {
          box(bevel, dy + h - bevel, w - bevel, bevel, colors.bevelDark);
          box(w - bevel, dy + bevel, bevel, h - bevel * 2, colors.bevelDark);
        }
    }

    // 5. Tastatur-Fokusrahmen (klar sichtbar, keine Farbe allein)
    if (focused) {
      final f = 2.0;
      box(0, dy, w, f, colors.held);
      box(0, dy + h - f, w, f, colors.held);
      box(0, dy, f, h, colors.held);
      box(w - f, dy, f, h, colors.held);
    }
  }

  @override
  bool shouldRepaint(KerbeBoxPainter oldDelegate) =>
      oldDelegate.colors != colors ||
      oldDelegate.metrics != metrics ||
      oldDelegate.variant != variant ||
      oldDelegate.fillColor != fillColor ||
      oldDelegate.borderColor != borderColor ||
      oldDelegate.pressedOffset != pressedOffset ||
      oldDelegate.focused != focused;
}

/// Taktiler Kerbe-Button mit Press-State (+3/+4 px, schrumpfende Extrusion, kein Ripple).
class KerbeButton extends StatefulWidget {
  const KerbeButton({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.variant = KerbeVariant.control,
    this.height,
    this.width,
    this.label,
    this.selected,
    this.haptic = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final KerbeVariant variant;
  final double? height;
  final double? width;
  final String? label;
  final bool? selected;
  final bool haptic;

  @override
  State<KerbeButton> createState() => _KerbeButtonState();
}

class _KerbeButtonState extends State<KerbeButton> {
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onTap != null || widget.onLongPress != null;

  double get _pressDepth => switch (widget.variant) {
    KerbeVariant.primary => 4.0,
    KerbeVariant.control || KerbeVariant.highlight => 3.0,
    KerbeVariant.card => 3.0,
    _ => 2.0,
  };

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  void _handleTap() {
    if (context.kxMotion.hapticsEnabled &&
        (widget.haptic ||
            widget.variant == KerbeVariant.primary ||
            widget.variant == KerbeVariant.highlight)) {
      unawaited(HapticFeedback.selectionClick());
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.kxColors;
    final metrics = context.kxMetrics;
    final motion = context.kxMotion;
    final allowMove = motion.allowMotion;
    final targetOffset = (_pressed && _enabled && allowMove)
        ? _pressDepth
        : 0.0;
    final pressedColorFill = (_pressed && _enabled && !allowMove)
        ? switch (widget.variant) {
            KerbeVariant.control => colors.activeFill,
            KerbeVariant.primary => colors.inkSecondary,
            KerbeVariant.highlight => colors.accentPrimary,
            _ => null,
          }
        : null;

    final foreground = switch (widget.variant) {
      KerbeVariant.primary => colors.onAccentPrimary,
      KerbeVariant.highlight =>
        (_pressed && !allowMove) ? colors.onAccentPrimary : colors.onHeld,
      KerbeVariant.dock || KerbeVariant.recessed => colors.trayInk,
      _ => colors.ink,
    };

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.label,
      selected: widget.selected,
      onTap: widget.onTap != null ? _handleTap : null,
      onLongPress: widget.onLongPress,
      excludeSemantics: widget.label != null,
      child: Focus(
        canRequestFocus: _enabled,
        onFocusChange: (value) => setState(() => _focused = value),
        onKeyEvent: (node, event) {
          if (!_enabled) return KeyEventResult.ignored;
          if (event is KeyDownEvent &&
              (event.logicalKey == LogicalKeyboardKey.enter ||
                  event.logicalKey == LogicalKeyboardKey.space)) {
            _handleTap();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: _enabled ? (_) => _setPressed(true) : null,
          onTapUp: _enabled ? (_) => _setPressed(false) : null,
          onTapCancel: _enabled ? () => _setPressed(false) : null,
          onTap: widget.onTap != null ? _handleTap : null,
          onLongPress: widget.onLongPress,
          child: Opacity(
            opacity: _enabled ? 1.0 : 0.55,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: targetOffset),
              duration: allowMove
                  ? (_pressed ? motion.pressDuration : motion.releaseDuration)
                  : Duration.zero,
              curve: motion.pixelCurvePress,
              builder: (context, offset, child) => Kerbe(
                variant: widget.variant,
                fillColor: pressedColorFill,
                pressedOffset: offset,
                focused: _focused,
                child: child!,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: widget.height ?? metrics.target,
                  minWidth: widget.width ?? metrics.target,
                ),
                child: Center(
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: foreground),
                    child: IconTheme.merge(
                      data: IconThemeData(color: foreground),
                      child: widget.child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kompaktes interaktives Ziel ohne Material-Ripple (für Tabellenzeilen, Würfel, Switch).
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.label,
    this.selected,
    this.toggled,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? label;
  final bool? selected;
  final bool? toggled;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _focused = false;

  bool get _enabled => widget.onTap != null || widget.onLongPress != null;

  @override
  Widget build(BuildContext context) {
    final colors = context.kxColors;
    return Semantics(
      button: widget.toggled == null,
      toggled: widget.toggled,
      enabled: _enabled,
      label: widget.label,
      selected: widget.selected,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      excludeSemantics: widget.label != null,
      child: Focus(
        canRequestFocus: _enabled,
        onFocusChange: (value) => setState(() => _focused = value),
        onKeyEvent: (node, event) {
          if (!_enabled) return KeyEventResult.ignored;
          if (event is KeyDownEvent &&
              (event.logicalKey == LogicalKeyboardKey.enter ||
                  event.logicalKey == LogicalKeyboardKey.space)) {
            widget.onTap?.call();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: _focused
                ? BoxDecoration(
                    border: Border.all(color: colors.held, width: 2),
                  )
                : const BoxDecoration(),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Spieltisch-Hintergrund für alle 5 Themes (CustomPainter, keine Bitmaps, kein Blur).
class TableSurface extends StatelessWidget {
  const TableSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.kxColors;
    final metrics = context.kxMetrics;
    return Scaffold(
      backgroundColor: colors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(painter: TableBackgroundPainter(colors)),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                metrics.spaceLg,
                metrics.spaceMd,
                metrics.spaceLg,
                metrics.spaceMd,
              ),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: colors.onBackground),
                child: IconTheme.merge(
                  data: IconThemeData(color: colors.onBackground),
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Prozedurale Tisch-Hintergründe für alle 5 Themes (§3.1, keine Bitmaps, kein Blur).
class TableBackgroundPainter extends CustomPainter {
  const TableBackgroundPainter(this.colors);

  final KniffexColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    canvas.drawRect(Offset.zero & size, paint..color = colors.background);
    canvas.save();
    canvas.clipRect(Offset.zero & size);

    switch (colors.tableTheme) {
      case KniffexTableTheme.papier:
        _paintDotGrid(
          canvas,
          size,
          pitch: 5,
          origin: const Offset(1, 1),
          color: colors.onBackground.withValues(alpha: 0.07),
          dotSize: 1.5,
        );
        _paintDotGrid(
          canvas,
          size,
          pitch: 7,
          origin: const Offset(3, 4),
          color: colors.shaderColA.withValues(alpha: 0.55),
          dotSize: 1.5,
        );

      case KniffexTableTheme.filzGruen:
        // Gestufter Filz-Lichtkegel (harte Pixel-Stufen, kein Blur) + 4-px-Web-Dither
        final center = Offset(size.width * 0.30, size.height * 0.22);
        final maxR = size.longestSide * 0.65;
        canvas.drawOval(
          Rect.fromCenter(center: center, width: maxR * 1.4, height: maxR),
          paint..color = colors.shaderColB.withValues(alpha: 0.7),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: center,
            width: maxR * 0.85,
            height: maxR * 0.62,
          ),
          paint..color = colors.shaderColC.withValues(alpha: 0.55),
        );
        _paintCheckerDither(
          canvas,
          size,
          tile: 4,
          color: colors.onBackground.withValues(alpha: 0.03),
        );

      case KniffexTableTheme.nachtNeon:
        // Gestufte Indigo-Bänder oben + 4-px-Arcade-Scanlines
        final bandH = (size.height * 0.14).roundToDouble();
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.width, bandH * 2.2),
          paint..color = colors.shaderColB.withValues(alpha: 0.65),
        );
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.width, bandH),
          paint..color = colors.shaderColC.withValues(alpha: 0.45),
        );
        paint.color = colors.accentPrimary.withValues(alpha: 0.06);
        for (double y = 0; y < size.height; y += 4) {
          canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), paint);
        }

      case KniffexTableTheme.wirtshausHolz:
        // Vertikale Nussbaum-Holzmaserung in 23-px-Rhythmus (wie V2-Referenz)
        for (double x = 0; x < size.width; x += 23) {
          canvas.drawRect(
            Rect.fromLTWH(x, 0, 2, size.height),
            paint..color = colors.shaderColA.withValues(alpha: 0.48),
          );
          canvas.drawRect(
            Rect.fromLTWH(x + 9, 0, 2, size.height),
            paint..color = colors.shaderColC.withValues(alpha: 0.42),
          );
          canvas.drawRect(
            Rect.fromLTWH(x + 15, 0, 1, size.height),
            paint..color = colors.shaderColA.withValues(alpha: 0.25),
          );
        }

      case KniffexTableTheme.schieferKontrast:
        // Ruhiges Tief-Schiefer + feines 4-px-Punktraster
        _paintDotGrid(
          canvas,
          size,
          pitch: 4,
          origin: const Offset(1, 1),
          color: colors.onBackground.withValues(alpha: 0.055),
          dotSize: 1.0,
        );
    }

    canvas.restore();
  }

  void _paintDotGrid(
    Canvas canvas,
    Size size, {
    required double pitch,
    required Offset origin,
    required Color color,
    required double dotSize,
  }) {
    final points = <Offset>[];
    for (var y = origin.dy; y < size.height; y += pitch) {
      for (var x = origin.dx; x < size.width; x += pitch) {
        points.add(Offset(x, y));
      }
    }
    canvas.drawPoints(
      ui.PointMode.points,
      points,
      Paint()
        ..color = color
        ..strokeWidth = dotSize
        ..strokeCap = StrokeCap.square
        ..isAntiAlias = false,
    );
  }

  void _paintCheckerDither(
    Canvas canvas,
    Size size, {
    required double tile,
    required Color color,
  }) {
    final half = tile / 2;
    final points = <Offset>[];
    for (var y = half / 2; y < size.height; y += tile) {
      for (var x = half / 2; x < size.width; x += tile) {
        points.add(Offset(x, y));
        points.add(Offset(x + half, y + half));
      }
    }
    canvas.drawPoints(
      ui.PointMode.points,
      points,
      Paint()
        ..color = color
        ..strokeWidth = half
        ..strokeCap = StrokeCap.square
        ..isAntiAlias = false,
    );
  }

  @override
  bool shouldRepaint(TableBackgroundPainter oldDelegate) =>
      oldDelegate.colors != colors;
}

/// 4-px-Schachbrett-Dither für Summenzeilen und eingelassene Würfelmulde.
class Dither extends StatelessWidget {
  const Dither({super.key, required this.child, this.tray = false});

  final Widget child;
  final bool tray;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DitherPainter(context.kxColors, context.kxMetrics, tray: tray),
    child: child,
  );
}

class _DitherPainter extends CustomPainter {
  const _DitherPainter(this.colors, this.metrics, {required this.tray});

  final KniffexColors colors;
  final KniffexMetrics metrics;
  final bool tray;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    canvas.save();
    canvas.clipRect(Offset.zero & size);

    if (tray) {
      canvas.drawRect(Offset.zero & size, paint..color = colors.trayBg);
    }

    final tile = metrics.ditherTile;
    final half = tile / 2;
    final color = tray ? colors.trayDither : colors.dither;
    final points = <Offset>[];
    for (var y = half / 2; y < size.height; y += tile) {
      for (var x = half / 2; x < size.width; x += tile) {
        points.add(Offset(x, y));
        points.add(Offset(x + half, y + half));
      }
    }
    canvas.drawPoints(
      ui.PointMode.points,
      points,
      paint
        ..color = color
        ..strokeWidth = half
        ..strokeCap = StrokeCap.square,
    );

    if (tray) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, 3),
        paint..color = colors.trayBevelDark,
      );
      canvas.drawRect(
        Rect.fromLTWH(0, 0, 3, size.height),
        paint..color = colors.trayBevelDark,
      );
      canvas.drawRect(
        Rect.fromLTWH(0, size.height - 2, size.width, 2),
        paint..color = colors.trayBevelLight,
      );
      canvas.drawRect(
        Rect.fromLTWH(size.width - 2, 0, 2, size.height),
        paint..color = colors.trayBevelLight,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_DitherPainter oldDelegate) =>
      oldDelegate.colors != colors ||
      oldDelegate.metrics != metrics ||
      oldDelegate.tray != tray;
}

/// 16×16-Pixel-Icons im strengen Integer-Raster (§4.4).
enum PixelGlyph {
  menu,
  chevronLeft,
  chevronRight,
  compareGrid,
  undo,
  plus,
  minus,
  edit,
  check,
  close,
  backspace,
  crown,
  star,
  bolt,
  straight,
  info,
}

class PixelIcon extends StatelessWidget {
  const PixelIcon(this.glyph, {super.key, this.size = 18, this.color});

  final PixelGlyph glyph;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final resolved =
        color ?? IconTheme.of(context).color ?? context.kxColors.ink;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _PixelIconPainter(glyph, resolved)),
    );
  }
}

class _PixelIconPainter extends CustomPainter {
  const _PixelIconPainter(this.glyph, this.color);

  final PixelGlyph glyph;
  final Color color;

  // Rechtecke im 16×16-Raster: [x, y, w, h]
  static const _rects = <PixelGlyph, List<List<int>>>{
    PixelGlyph.menu: [
      [2, 3, 12, 2],
      [2, 7, 12, 2],
      [2, 11, 12, 2],
    ],
    PixelGlyph.chevronLeft: [
      [10, 2, 2, 2],
      [8, 4, 2, 2],
      [6, 6, 2, 2],
      [4, 7, 2, 2],
      [6, 8, 2, 2],
      [8, 10, 2, 2],
      [10, 12, 2, 2],
    ],
    PixelGlyph.chevronRight: [
      [4, 2, 2, 2],
      [6, 4, 2, 2],
      [8, 6, 2, 2],
      [10, 7, 2, 2],
      [8, 8, 2, 2],
      [6, 10, 2, 2],
      [4, 12, 2, 2],
    ],
    PixelGlyph.compareGrid: [
      [1, 2, 14, 2],
      [1, 12, 14, 2],
      [1, 4, 2, 8],
      [13, 4, 2, 8],
      [6, 4, 2, 8],
      [3, 6, 10, 2],
    ],
    PixelGlyph.undo: [
      [5, 2, 2, 2],
      [3, 4, 2, 2],
      [5, 4, 7, 2],
      [5, 6, 2, 2],
      [12, 6, 2, 6],
      [6, 12, 6, 2],
    ],
    PixelGlyph.plus: [
      [7, 2, 2, 12],
      [2, 7, 12, 2],
    ],
    PixelGlyph.minus: [
      [2, 7, 12, 2],
    ],
    PixelGlyph.edit: [
      [10, 2, 2, 2],
      [12, 4, 2, 2],
      [8, 4, 2, 2],
      [10, 6, 2, 2],
      [6, 6, 2, 2],
      [8, 8, 2, 2],
      [4, 8, 2, 2],
      [6, 10, 2, 2],
      [2, 10, 2, 4],
      [4, 12, 2, 2],
    ],
    PixelGlyph.check: [
      [2, 8, 2, 2],
      [4, 10, 2, 2],
      [6, 10, 2, 2],
      [8, 8, 2, 2],
      [10, 6, 2, 2],
      [12, 4, 2, 2],
    ],
    PixelGlyph.close: [
      [3, 3, 2, 2],
      [5, 5, 2, 2],
      [7, 7, 2, 2],
      [9, 9, 2, 2],
      [11, 11, 2, 2],
      [11, 3, 2, 2],
      [9, 5, 2, 2],
      [5, 9, 2, 2],
      [3, 11, 2, 2],
    ],
    PixelGlyph.backspace: [
      [6, 3, 8, 2],
      [4, 5, 2, 2],
      [2, 7, 2, 2],
      [4, 9, 2, 2],
      [6, 11, 8, 2],
      [12, 5, 2, 6],
      [7, 6, 2, 2],
      [9, 8, 2, 2],
      [9, 6, 2, 2],
      [7, 8, 2, 2],
    ],
    PixelGlyph.crown: [
      [2, 5, 2, 7],
      [7, 3, 2, 9],
      [12, 5, 2, 7],
      [4, 7, 3, 5],
      [9, 7, 3, 5],
      [2, 12, 12, 2],
    ],
    PixelGlyph.star: [
      [7, 1, 2, 14],
      [1, 7, 14, 2],
      [5, 5, 6, 6],
      [4, 4, 2, 2],
      [10, 4, 2, 2],
      [4, 10, 2, 2],
      [10, 10, 2, 2],
    ],
    PixelGlyph.bolt: [
      [8, 1, 4, 2],
      [6, 3, 4, 2],
      [4, 5, 4, 2],
      [3, 7, 10, 2],
      [8, 9, 4, 2],
      [6, 11, 4, 2],
      [4, 13, 4, 2],
    ],
    PixelGlyph.straight: [
      [2, 11, 3, 3],
      [5, 8, 3, 3],
      [8, 5, 3, 3],
      [11, 2, 3, 3],
    ],
    PixelGlyph.info: [
      [7, 2, 2, 2],
      [7, 6, 2, 8],
    ],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 16.0;
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    for (final rect in _rects[glyph]!) {
      canvas.drawRect(
        Rect.fromLTWH(
          rect[0] * unit,
          rect[1] * unit,
          rect[2] * unit,
          rect[3] * unit,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_PixelIconPainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color;
}

/// 8×8-Pixel-Spieler-Emblem (Okabe-Ito-Farbe + unverwechselbares Symbol, §3.3).
class PlayerEmblem extends StatelessWidget {
  const PlayerEmblem(this.index, {super.key, this.size = 18});

  final int index;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.kxColors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.playerColor(index),
        border: Border.all(color: colors.border, width: 2),
      ),
      padding: const EdgeInsets.all(2),
      child: CustomPaint(
        painter: _EmblemSymbolPainter(index % 6, colors.playerEmblemInk),
      ),
    );
  }
}

class _EmblemSymbolPainter extends CustomPainter {
  const _EmblemSymbolPainter(this.slot, this.color);

  final int slot;
  final Color color;

  // 8×8 Bitmaps (1 = Pixel an) nach §3.3:
  // 0: Raute, 1: Dreieck, 2: Plus/Kreuz, 3: 4-zackiger Stern, 4: Ring, 5: Sanduhr
  static const _patterns = <List<String>>[
    [
      '...11...',
      '..1111..',
      '.111111.',
      '11111111',
      '11111111',
      '.111111.',
      '..1111..',
      '...11...',
    ],
    [
      '...11...',
      '...11...',
      '..1111..',
      '..1111..',
      '.111111.',
      '.111111.',
      '11111111',
      '11111111',
    ],
    [
      '...11...',
      '...11...',
      '...11...',
      '11111111',
      '11111111',
      '...11...',
      '...11...',
      '...11...',
    ],
    [
      '...11...',
      '...11...',
      '..1111..',
      '11111111',
      '11111111',
      '..1111..',
      '...11...',
      '...11...',
    ],
    [
      '..1111..',
      '.11..11.',
      '11....11',
      '11....11',
      '11....11',
      '11....11',
      '.11..11.',
      '..1111..',
    ],
    [
      '11111111',
      '.111111.',
      '..1111..',
      '...11...',
      '...11...',
      '..1111..',
      '.111111.',
      '11111111',
    ],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final pattern = _patterns[slot % _patterns.length];
    final cellW = size.width / 8.0;
    final cellH = size.height / 8.0;
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    for (var y = 0; y < 8; y++) {
      final row = pattern[y];
      for (var x = 0; x < 8; x++) {
        if (row[x] == '1') {
          canvas.drawRect(
            Rect.fromLTWH(x * cellW, y * cellH, cellW + 0.2, cellH + 0.2),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_EmblemSymbolPainter oldDelegate) =>
      oldDelegate.slot != slot || oldDelegate.color != color;
}

class IconPlate extends StatelessWidget {
  const IconPlate(this.glyph, this.label, this.onTap, {super.key});

  final PixelGlyph glyph;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) =>
      KerbeButton(label: label, onTap: onTap, child: PixelIcon(glyph));
}

class ScreenHeader extends StatelessWidget {
  const ScreenHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.kxColors;
    final m = context.kxMetrics;
    return Row(
      children: [
        IconPlate(
          PixelGlyph.chevronLeft,
          'Zurück',
          () => Navigator.pop(context),
        ),
        SizedBox(width: m.spaceMd),
        Expanded(
          child: Text(
            title,
            style: context.kxDisplay(
              m.titleScreenFontSize,
              color: colors.onBackground,
            ),
          ),
        ),
      ],
    );
  }
}

class Section extends StatelessWidget {
  const Section(this.label, this.child, {super.key, this.hint});

  final String label;
  final Widget child;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final m = context.kxMetrics;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: context.kxSectionLabel),
        SizedBox(height: m.spaceSm),
        child,
        if (hint case final text?) ...[
          SizedBox(height: m.spaceXs),
          Text(
            text,
            style: TextStyle(
              fontSize: m.sectionLabelFontSize,
              color: context.kxColors.mutedOnBackground,
            ),
          ),
        ],
      ],
    );
  }
}

class SegmentRow extends StatelessWidget {
  const SegmentRow({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
    this.disabled = const {},
    this.compact = false,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;
  final Set<int> disabled;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.kxColors;
    final m = context.kxMetrics;
    return Row(
      mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
      children: [
        for (var i = 0; i < labels.length; i++)
          _wrap(
            compact: compact,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: i == selected ? c.accentPrimary : c.surface,
                border: i == 0
                    ? null
                    : Border(left: BorderSide(color: c.border, width: 2)),
              ),
              child: Pressable(
                label: labels[i],
                selected: i == selected,
                onTap: disabled.contains(i) ? null : () => onSelect(i),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: compact ? 38 : m.target,
                  ),
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 10 : m.spaceXs,
                        vertical: m.spaceXs,
                      ),
                      child: Text(
                        labels[i],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: m.sectionLabelFontSize,
                          fontWeight: FontWeight.w700,
                          color: i == selected
                              ? c.onAccentPrimary
                              : disabled.contains(i)
                              ? c.struck
                              : c.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _wrap({required bool compact, required Widget child}) =>
      compact ? child : Expanded(child: child);
}
