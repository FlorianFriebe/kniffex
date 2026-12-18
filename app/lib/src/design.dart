import 'dart:ui' as ui;

import 'package:flutter/material.dart';

@immutable
class KniffexPalette {
  const KniffexPalette({
    required this.paper,
    required this.card,
    required this.light,
    required this.fill,
    required this.ink,
    required this.blue,
    required this.muted,
    required this.faded,
    required this.deep,
    required this.inverse,
    required this.navy,
    required this.navyBorder,
    required this.tray,
    required this.trayLight,
    required this.yellow,
    required this.yellowShade,
    required this.yellowLight,
    required this.yellowInk,
    required this.red,
    required this.warning,
    required this.green,
    required this.white,
    required this.dieShade,
    required this.dieShadow,
    required this.paperDot,
    required this.warmDot,
    required this.dither,
    required this.trayDither,
    required this.bevelLight,
    required this.bevelDark,
    required this.logo,
    required this.scrim,
    required this.playerBlue,
    required this.playerRed,
    required this.playerGreen,
    required this.playerPurple,
    required this.playerOchre,
    required this.playerTeal,
  });

  final Color paper;
  final Color card;
  final Color light;
  final Color fill;
  final Color ink;
  final Color blue;
  final Color muted;
  final Color faded;
  final Color deep;
  final Color inverse;
  final Color navy;
  final Color navyBorder;
  final Color tray;
  final Color trayLight;
  final Color yellow;
  final Color yellowShade;
  final Color yellowLight;
  final Color yellowInk;
  final Color red;
  final Color warning;
  final Color green;
  final Color white;
  final Color dieShade;
  final Color dieShadow;
  final Color paperDot;
  final Color warmDot;
  final Color dither;
  final Color trayDither;
  final Color bevelLight;
  final Color bevelDark;
  final Color logo;
  final Color scrim;
  final Color playerBlue;
  final Color playerRed;
  final Color playerGreen;
  final Color playerPurple;
  final Color playerOchre;
  final Color playerTeal;

  static const lightMode = KniffexPalette(
    paper: Color(0xfff3eee1),
    card: Color(0xfffbf9f3),
    light: Color(0xfff8f5ec),
    fill: Color(0xffdbe3f0),
    ink: Color(0xff1a2d5a),
    blue: Color(0xff34508c),
    muted: Color(0xff4a5f8f),
    faded: Color(0xff7081a2),
    deep: Color(0xff0f1c3d),
    inverse: Color(0xfff3eee1),
    navy: Color(0xff1a2d5a),
    navyBorder: Color(0xff0f1c3d),
    tray: Color(0xff13234a),
    trayLight: Color(0xff2a4277),
    yellow: Color(0xffffe28a),
    yellowShade: Color(0xffe3b94b),
    yellowLight: Color(0xfffff6cf),
    yellowInk: Color(0xff1a2d5a),
    red: Color(0xffb8322a),
    warning: Color(0xfff6d4cf),
    green: Color(0xff2f7a4f),
    white: Color(0xffffffff),
    dieShade: Color(0xffd5dcea),
    dieShadow: Color(0x80050a19),
    paperDot: Color(0x121a2d5a),
    warmDot: Color(0x0f826432),
    dither: Color(0x291a2d5a),
    trayDither: Color(0x0dffffff),
    bevelLight: Color(0x99ffffff),
    bevelDark: Color(0x191a2d5a),
    logo: Color(0xffe6ecf7),
    scrim: Color(0x95101c36),
    playerBlue: Color(0xff34508c),
    playerRed: Color(0xffb8322a),
    playerGreen: Color(0xff2f7a4f),
    playerPurple: Color(0xff6a4b95),
    playerOchre: Color(0xff98630e),
    playerTeal: Color(0xff1e6e72),
  );

  static const darkMode = KniffexPalette(
    paper: Color(0xff161e33),
    card: Color(0xff222d49),
    light: Color(0xff283551),
    fill: Color(0xff36486a),
    ink: Color(0xffecedf5),
    blue: Color(0xff9bb5ed),
    muted: Color(0xffb7c3df),
    faded: Color(0xffa1b0cd),
    deep: Color(0xff080d1b),
    inverse: Color(0xfff8f5ec),
    navy: Color(0xff283859),
    navyBorder: Color(0xffa6b9e3),
    tray: Color(0xff172440),
    trayLight: Color(0xff34446a),
    yellow: Color(0xffffe28a),
    yellowShade: Color(0xffe3b94b),
    yellowLight: Color(0xfffff6cf),
    yellowInk: Color(0xff1a2d5a),
    red: Color(0xffff8d82),
    warning: Color(0xff623a43),
    green: Color(0xff87d3a6),
    white: Color(0xfffffdf3),
    dieShade: Color(0xffbbc7e0),
    dieShadow: Color(0xbb050a19),
    paperDot: Color(0x249cb5ed),
    warmDot: Color(0x18ddc080),
    dither: Color(0x22b2c7ee),
    trayDither: Color(0x14ffffff),
    bevelLight: Color(0x28ffffff),
    bevelDark: Color(0x55080d1b),
    logo: Color(0xffc7d7fa),
    scrim: Color(0xbb080d1b),
    playerBlue: Color(0xff7798e6),
    playerRed: Color(0xffd77570),
    playerGreen: Color(0xff62ac83),
    playerPurple: Color(0xffbfa0e4),
    playerOchre: Color(0xffe3b94b),
    playerTeal: Color(0xff6cbdbd),
  );

  KniffexPalette lerp(KniffexPalette other, double t) => KniffexPalette(
    paper: Color.lerp(paper, other.paper, t)!,
    card: Color.lerp(card, other.card, t)!,
    light: Color.lerp(light, other.light, t)!,
    fill: Color.lerp(fill, other.fill, t)!,
    ink: Color.lerp(ink, other.ink, t)!,
    blue: Color.lerp(blue, other.blue, t)!,
    muted: Color.lerp(muted, other.muted, t)!,
    faded: Color.lerp(faded, other.faded, t)!,
    deep: Color.lerp(deep, other.deep, t)!,
    inverse: Color.lerp(inverse, other.inverse, t)!,
    navy: Color.lerp(navy, other.navy, t)!,
    navyBorder: Color.lerp(navyBorder, other.navyBorder, t)!,
    tray: Color.lerp(tray, other.tray, t)!,
    trayLight: Color.lerp(trayLight, other.trayLight, t)!,
    yellow: Color.lerp(yellow, other.yellow, t)!,
    yellowShade: Color.lerp(yellowShade, other.yellowShade, t)!,
    yellowLight: Color.lerp(yellowLight, other.yellowLight, t)!,
    yellowInk: Color.lerp(yellowInk, other.yellowInk, t)!,
    red: Color.lerp(red, other.red, t)!,
    warning: Color.lerp(warning, other.warning, t)!,
    green: Color.lerp(green, other.green, t)!,
    white: Color.lerp(white, other.white, t)!,
    dieShade: Color.lerp(dieShade, other.dieShade, t)!,
    dieShadow: Color.lerp(dieShadow, other.dieShadow, t)!,
    paperDot: Color.lerp(paperDot, other.paperDot, t)!,
    warmDot: Color.lerp(warmDot, other.warmDot, t)!,
    dither: Color.lerp(dither, other.dither, t)!,
    trayDither: Color.lerp(trayDither, other.trayDither, t)!,
    bevelLight: Color.lerp(bevelLight, other.bevelLight, t)!,
    bevelDark: Color.lerp(bevelDark, other.bevelDark, t)!,
    logo: Color.lerp(logo, other.logo, t)!,
    scrim: Color.lerp(scrim, other.scrim, t)!,
    playerBlue: Color.lerp(playerBlue, other.playerBlue, t)!,
    playerRed: Color.lerp(playerRed, other.playerRed, t)!,
    playerGreen: Color.lerp(playerGreen, other.playerGreen, t)!,
    playerPurple: Color.lerp(playerPurple, other.playerPurple, t)!,
    playerOchre: Color.lerp(playerOchre, other.playerOchre, t)!,
    playerTeal: Color.lerp(playerTeal, other.playerTeal, t)!,
  );

  Color player(int index) => [
    playerBlue,
    playerRed,
    playerGreen,
    playerPurple,
    playerOchre,
    playerTeal,
  ][index];
}

@immutable
class KniffexMetrics {
  const KniffexMetrics({
    this.pixel = 1,
    this.border = 3,
    this.extrusion = 7,
    this.small = 4,
    this.gap = 8,
    this.inset = 12,
    this.margin = 16,
    this.section = 20,
    this.large = 28,
    this.target = 44,
    this.button = 52,
    this.action = 58,
    this.die = 48,
    this.scoreRow = 24,
    this.label = 11,
    this.body = 14,
    this.score = 19,
    this.name = 24,
    this.heading = 34,
    this.hero = 76,
  });

  final double pixel, border, extrusion;
  final double small, gap, inset, margin, section, large;
  final double target, button, action, die, scoreRow;
  final double label, body, score, name, heading, hero;
}

@immutable
class KniffexDesign extends ThemeExtension<KniffexDesign> {
  const KniffexDesign({
    required this.colors,
    this.metrics = const KniffexMetrics(),
    this.textFont = 'Inter',
    this.displayFont = 'Jersey 15',
    this.heroFont = 'Jersey 25',
  });

  final KniffexPalette colors;
  final KniffexMetrics metrics;
  final String textFont, displayFont, heroFont;

  @override
  KniffexDesign copyWith({
    KniffexPalette? colors,
    KniffexMetrics? metrics,
    String? textFont,
    String? displayFont,
    String? heroFont,
  }) => KniffexDesign(
    colors: colors ?? this.colors,
    metrics: metrics ?? this.metrics,
    textFont: textFont ?? this.textFont,
    displayFont: displayFont ?? this.displayFont,
    heroFont: heroFont ?? this.heroFont,
  );

  @override
  KniffexDesign lerp(KniffexDesign? other, double t) {
    if (other == null) return this;
    final layout = t < .5 ? this : other;
    return layout.copyWith(colors: colors.lerp(other.colors, t));
  }

  TextStyle display(double size, {Color? color}) => TextStyle(
    fontFamily: displayFont,
    fontSize: size,
    height: 1,
    color: color ?? colors.ink,
  );

  TextStyle get label => TextStyle(
    color: colors.muted,
    fontSize: metrics.label,
    fontWeight: FontWeight.w700,
    letterSpacing: .6,
  );

  static ThemeData theme(Brightness brightness) {
    final colors = brightness == Brightness.dark
        ? KniffexPalette.darkMode
        : KniffexPalette.lightMode;
    const metrics = KniffexMetrics();
    final design = KniffexDesign(colors: colors, metrics: metrics);
    return ThemeData(
      brightness: brightness,
      fontFamily: design.textFont,
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: colors.blue,
            brightness: brightness,
          ).copyWith(
            primary: colors.blue,
            onPrimary: colors.inverse,
            surface: colors.card,
            onSurface: colors.ink,
            error: colors.red,
            outline: colors.ink,
            scrim: colors.scrim,
          ),
      scaffoldBackgroundColor: colors.paper,
      iconTheme: IconThemeData(color: colors.ink, size: metrics.section),
      textTheme: TextTheme(
        bodyMedium: TextStyle(fontSize: metrics.body, color: colors.ink),
        bodySmall: TextStyle(fontSize: metrics.label, color: colors.muted),
      ),
      extensions: [design],
    );
  }
}

extension DesignContext on BuildContext {
  KniffexDesign get design => Theme.of(this).extension<KniffexDesign>()!;
}

enum KerbeTone { card, light, dark, accent }

class Kerbe extends StatelessWidget {
  const Kerbe({super.key, required this.child, this.tone = KerbeTone.card});

  final Widget child;
  final KerbeTone tone;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final metrics = design.metrics;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        metrics.border,
        metrics.border,
        metrics.border,
        metrics.extrusion,
      ),
      child: CustomPaint(painter: _KerbePainter(design, tone), child: child),
    );
  }
}

class _KerbePainter extends CustomPainter {
  const _KerbePainter(this.design, this.tone);

  final KniffexDesign design;
  final KerbeTone tone;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = design.colors;
    final metrics = design.metrics;
    final w = size.width;
    final h = size.height;
    final b = metrics.border;
    final paint = Paint()..isAntiAlias = false;
    void box(double x, double y, double width, double height, Color color) {
      canvas.drawRect(Rect.fromLTWH(x, y, width, height), paint..color = color);
    }

    final fill = switch (tone) {
      KerbeTone.card => colors.card,
      KerbeTone.light => colors.light,
      KerbeTone.dark => colors.navy,
      KerbeTone.accent => colors.yellow,
    };
    final border = tone == KerbeTone.dark ? colors.navyBorder : colors.ink;
    box(0, h, w, metrics.extrusion, colors.deep);
    box(0, -b, w, b, border);
    box(-b, 0, b, h, border);
    box(w, 0, b, h, border);
    box(0, h, w, b, border);
    box(0, 0, w, h, fill);
    box(0, 0, w, b, colors.bevelLight);
    box(0, b, b, h - b, colors.bevelLight);
    box(b, h - b, w - b, b, colors.bevelDark);
    box(w - b, b, b, h - b * 2, colors.bevelDark);
  }

  @override
  bool shouldRepaint(_KerbePainter oldDelegate) =>
      oldDelegate.design != design || oldDelegate.tone != tone;
}

class Paper extends StatelessWidget {
  const Paper({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(painter: _RasterPainter(design, paper: true)),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                design.metrics.margin,
                design.metrics.inset,
                design.metrics.margin,
                design.metrics.inset,
              ),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class Dither extends StatelessWidget {
  const Dither({super.key, required this.child, this.tray = false});
  final Widget child;
  final bool tray;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _RasterPainter(context.design, tray: tray),
    child: child,
  );
}

class _RasterPainter extends CustomPainter {
  const _RasterPainter(this.design, {this.paper = false, this.tray = false});
  final KniffexDesign design;
  final bool paper, tray;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = design.colors;
    final pixel = design.metrics.pixel;
    final paint = Paint();
    if (paper || tray) {
      canvas.drawRect(
        Offset.zero & size,
        paint..color = paper ? colors.paper : colors.tray,
      );
    }

    void dots(double pitch, Offset origin, Color color, double width) {
      final points = <Offset>[];
      for (var y = origin.dy; y < size.height; y += pitch) {
        for (var x = origin.dx; x < size.width; x += pitch) {
          points.add(Offset(x, y));
        }
      }
      canvas.drawPoints(
        ui.PointMode.points,
        points,
        paint
          ..color = color
          ..strokeWidth = width
          ..strokeCap = paper ? StrokeCap.round : StrokeCap.square
          ..isAntiAlias = paper,
      );
    }

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    if (paper) {
      dots(5 * pixel, Offset(pixel, pixel), colors.paperDot, 2 * pixel);
      dots(7 * pixel, Offset(3 * pixel, 4 * pixel), colors.warmDot, 2 * pixel);
    } else {
      final color = tray ? colors.trayDither : colors.dither;
      dots(4 * pixel, Offset(pixel, pixel), color, 2 * pixel);
      dots(4 * pixel, Offset(3 * pixel, 3 * pixel), color, 2 * pixel);
      if (tray) {
        final b = design.metrics.border;
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.width, b),
          paint..color = colors.deep,
        );
        canvas.drawRect(Rect.fromLTWH(0, 0, b, size.height), paint);
        canvas.drawRect(
          Rect.fromLTWH(0, size.height - b, size.width, b),
          paint..color = colors.trayLight,
        );
        canvas.drawRect(
          Rect.fromLTWH(size.width - b, 0, b, size.height),
          paint,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RasterPainter oldDelegate) =>
      design != oldDelegate.design ||
      paper != oldDelegate.paper ||
      tray != oldDelegate.tray;
}

class PlateButton extends StatelessWidget {
  const PlateButton({
    super.key,
    required this.child,
    this.onTap,
    this.tone = KerbeTone.light,
    this.height,
    this.label,
  });

  final Widget child;
  final VoidCallback? onTap;
  final KerbeTone tone;
  final double? height;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    final foreground = switch (tone) {
      KerbeTone.dark => design.colors.inverse,
      KerbeTone.accent => design.colors.yellowInk,
      _ => design.colors.ink,
    };
    return Opacity(
      opacity: onTap == null ? .60 : 1,
      child: Kerbe(
        tone: tone,
        child: Pressable(
          label: label,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: height ?? design.metrics.target,
              minWidth: design.metrics.target,
            ),
            child: Center(
              child: DefaultTextStyle.merge(
                style: TextStyle(color: foreground),
                child: IconTheme.merge(
                  data: IconThemeData(color: foreground),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Pressable extends StatelessWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.label,
    this.selected,
  });

  final Widget child;
  final VoidCallback? onTap, onLongPress;
  final String? label;
  final bool? selected;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null || onLongPress != null,
    label: label,
    selected: selected,
    onTap: onTap,
    onLongPress: onLongPress,
    excludeSemantics: label != null,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        excludeFromSemantics: true,
        onTap: onTap,
        onLongPress: onLongPress,
        child: child,
      ),
    ),
  );
}

class IconPlate extends StatelessWidget {
  const IconPlate(this.icon, this.label, this.onTap, {super.key});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) =>
      PlateButton(label: label, onTap: onTap, child: Icon(icon));
}

class ScreenHeader extends StatelessWidget {
  const ScreenHeader(this.title, {super.key});
  final String title;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    return Row(
      children: [
        IconPlate(Icons.chevron_left, 'Zurück', () => Navigator.pop(context)),
        SizedBox(width: design.metrics.inset),
        Expanded(
          child: Text(title, style: design.display(design.metrics.heading)),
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
    final design = context.design;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: design.label),
        SizedBox(height: design.metrics.small),
        child,
        if (hint case final text?) ...[
          SizedBox(height: design.metrics.small),
          Text(text, style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    );
  }
}

class PlayerMarker extends StatelessWidget {
  const PlayerMarker(this.index, {super.key});
  final int index;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    return Container(
      width: design.metrics.inset,
      height: design.metrics.inset,
      decoration: BoxDecoration(
        color: design.colors.player(index),
        border: Border.all(
          color: design.colors.ink,
          width: design.metrics.pixel,
        ),
      ),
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
  });
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;
  final Set<int> disabled;

  @override
  Widget build(BuildContext context) {
    final design = context.design;
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: i == selected ? design.colors.navy : design.colors.card,
                border: i == 0
                    ? null
                    : Border(
                        left: BorderSide(
                          color: design.colors.ink,
                          width: design.metrics.pixel,
                        ),
                      ),
              ),
              child: Pressable(
                label: labels[i],
                selected: i == selected,
                onTap: disabled.contains(i) ? null : () => onSelect(i),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: design.metrics.target),
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(design.metrics.small),
                      child: Text(
                        labels[i],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: design.metrics.label,
                          fontWeight: FontWeight.w700,
                          color: i == selected
                              ? design.colors.inverse
                              : disabled.contains(i)
                              ? design.colors.faded
                              : design.colors.ink,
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
}
