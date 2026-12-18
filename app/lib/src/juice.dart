import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'design.dart';

/// Wurf-Staub-Partikel beim Landen der Würfel im Tray (§4.5).
class RollDustPainter extends CustomPainter {
  const RollDustPainter({
    required this.colors,
    required this.progress,
    required this.slots,
    required this.particleScale,
  });

  final KniffexColors colors;
  final double progress;
  final Set<int> slots;
  final double particleScale;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1 || slots.isEmpty || particleScale <= 0) {
      return;
    }
    final step = (progress * 5).floor() / 5.0;
    final alpha = step < 0.5 ? 0.85 : 0.4;
    final paint = Paint()..isAntiAlias = false;
    final countPerDie = math.max(2, (5 * particleScale).round());
    final slotWidth = size.width / 5.0;

    for (final slot in slots) {
      final cx = slotWidth * (slot + 0.5);
      final cy = size.height * 0.72;
      for (var i = 0; i < countPerDie; i++) {
        final dir = i.isEven ? -1.0 : 1.0;
        final spread = 10.0 + (i * 5.0);
        final dx = dir * spread * step;
        final dy = -((i % 3) * 3.0) * (1.0 - step) + 2.0 * step;
        final x = ((cx + dx) / 2).round() * 2.0;
        final y = ((cy + dy) / 2).round() * 2.0;
        final w = i % 2 == 0 ? 4.0 : 2.0;
        paint.color = (i.isEven ? colors.trayMuted : colors.trayInk).withValues(
          alpha: alpha,
        );
        canvas.drawRect(Rect.fromLTWH(x, y, w, 2), paint);
      }
    }
  }

  @override
  bool shouldRepaint(RollDustPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.colors != colors ||
      oldDelegate.slots != slots ||
      oldDelegate.particleScale != particleScale;
}

/// Bonus-63-Funken (Diamanten & Kreuze, §4.5).
class BonusSparksPainter extends CustomPainter {
  const BonusSparksPainter({
    required this.colors,
    required this.progress,
    required this.count,
  });

  final KniffexColors colors;
  final double progress;
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1 || count <= 0) return;
    final step = (progress * 8).floor() / 8.0;
    final alpha = step < 0.7 ? 1.0 : (1.0 - step) / 0.3;
    final paint = Paint()..isAntiAlias = false;
    final palette = [colors.held, colors.accentSuccess, colors.ink];
    final originY = size.height * 0.38;

    for (var i = 0; i < count; i++) {
      final ratio = (i + 0.5) / count;
      final startX = size.width * (0.12 + ratio * 0.76);
      final vx = (ratio - 0.5) * 90.0 + (i.isEven ? 14 : -14);
      final vy = -38.0 - (i % 4) * 14.0;
      final x = ((startX + vx * step) / 2).round() * 2.0;
      final y = ((originY + vy * step + 55.0 * step * step) / 2).round() * 2.0;
      paint.color = palette[i % palette.length].withValues(alpha: alpha);

      if (i.isEven) {
        // 4×4 Pixel-Kreuz
        canvas.drawRect(Rect.fromLTWH(x, y - 2, 2, 6), paint);
        canvas.drawRect(Rect.fromLTWH(x - 2, y, 6, 2), paint);
      } else {
        // 4×4 Pixel-Diamant
        canvas.drawRect(Rect.fromLTWH(x, y, 4, 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(BonusSparksPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.colors != colors ||
      oldDelegate.count != count;
}

/// Pixel-Konfetti für Fünferpasch (28) & Spielende (48) nach §4.5.
class PixelConfettiPainter extends CustomPainter {
  const PixelConfettiPainter({
    required this.colors,
    required this.progress,
    required this.count,
    this.seed = 17,
  });

  final KniffexColors colors;
  final double progress;
  final int count;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1 || count <= 0) return;
    // Gestuft auf ~18 fps (18 Schritte)
    final stepIndex = (progress * 18).floor();
    final t = stepIndex / 18.0;
    final alpha = t > 0.8 ? ((1.0 - t) / 0.2).clamp(0.0, 1.0) : 1.0;
    final rng = math.Random(seed);
    final paint = Paint()..isAntiAlias = false;
    final palette = [
      colors.held,
      colors.accentPrimary,
      colors.accentSuccess,
      colors.accentDanger,
      colors.playerColor(0),
      colors.playerColor(3),
    ];

    for (var i = 0; i < count; i++) {
      final startX = rng.nextDouble() * size.width;
      final delay = rng.nextDouble() * 0.22;
      final localT = ((t - delay) / (1.0 - delay)).clamp(0.0, 1.0);
      if (localT <= 0) {
        rng.nextDouble();
        rng.nextDouble();
        continue;
      }
      final driftAmp = 10.0 + rng.nextDouble() * 20.0;
      final fallSpeed = 0.65 + rng.nextDouble() * 0.55;
      final x =
          ((startX + math.sin(localT * math.pi * 3 + i) * driftAmp) / 2)
              .round() *
          2.0;
      final y = ((-16.0 + localT * size.height * fallSpeed) / 2).round() * 2.0;

      // 2-Frame-Kippen (breit / schmal)
      final wide = (stepIndex + i).isEven;
      final w = wide ? (i % 3 == 0 ? 6.0 : 4.0) : 2.0;
      final h = wide ? 4.0 : 6.0;

      paint.color = palette[i % palette.length].withValues(alpha: alpha);
      canvas.drawRect(Rect.fromLTWH(x, y, w, h), paint);
    }
  }

  @override
  bool shouldRepaint(PixelConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.colors != colors ||
      oldDelegate.count != count ||
      oldDelegate.seed != seed;
}

/// Schwebendes Score-Popup (`+30`, `+35 BONUS!`, `+50 FÜNFERPASCH!`, §4.5).
class ScorePopupBanner extends StatelessWidget {
  const ScorePopupBanner({
    super.key,
    required this.text,
    required this.progress,
    this.isBonus = false,
  });

  final String text;
  final double progress;
  final bool isBonus;

  @override
  Widget build(BuildContext context) {
    final c = context.kxColors;
    final motion = context.kxMotion;
    if (progress <= 0 || progress >= 1) return const SizedBox.shrink();

    final step = (progress * 8).floor() / 8.0;
    final dy = motion.allowMotion ? (6.0 - 34.0 * step).roundToDouble() : 0.0;
    final opacity = step < 0.15
        ? 0.85
        : step > 0.8
        ? ((1.0 - step) / 0.2).clamp(0.0, 1.0)
        : 1.0;

    final fg = isBonus ? c.accentSuccess : c.held;
    final style = context.kxDisplay(30, letterSpacing: 1.5);

    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: Transform.translate(
          offset: Offset(0, dy),
          child: Center(
            child: Stack(
              children: [
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: style.copyWith(
                    foreground: Paint()
                      ..color = c.shadow
                      ..style = PaintingStyle.stroke
                      ..strokeWidth = 4,
                  ),
                ),
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: style.copyWith(
                    color: fg,
                    shadows: [
                      Shadow(color: c.shadow, offset: const Offset(2, 2)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pixel-Diagonale für gestrichene Felder (§4.6, optional in 4 Schritten animiert).
class StrikeDiagonalPainter extends CustomPainter {
  const StrikeDiagonalPainter({required this.color, this.progress = 1.0});

  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final stepped = progress >= 1.0 ? 1.0 : ((progress * 4).ceil() / 4.0);
    final paint = Paint()
      ..color = color.withValues(alpha: 0.72)
      ..isAntiAlias = false;

    const steps = 12;
    final activeSteps = (steps * stepped).ceil();
    final padX = 4.0;
    final padY = 4.0;
    final spanW = math.max(1.0, size.width - padX * 2);
    final spanH = math.max(1.0, size.height - padY * 2);

    for (var i = 0; i < activeSteps; i++) {
      final t = i / (steps - 1);
      final x = ((padX + spanW * t) / 2).round() * 2.0;
      final y = ((padY + spanH * t) / 2).round() * 2.0;
      canvas.drawRect(Rect.fromLTWH(x, y, 2, 2), paint);
    }
  }

  @override
  bool shouldRepaint(StrikeDiagonalPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.progress != progress;
}
