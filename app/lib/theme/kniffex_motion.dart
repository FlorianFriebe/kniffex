import 'package:flutter/material.dart';

import 'kniffex_theme_enums.dart';

/// Diskrete Pixel-Kurve analog zu CSS `steps(count)` (§5.1).
class SteppedCurve extends Curve {
  const SteppedCurve(this.steps) : assert(steps > 0);

  final int steps;

  @override
  double transformInternal(double t) {
    if (t >= 1.0) return 1.0;
    if (t <= 0.0) return 0.0;
    return (t * steps).floor() / steps;
  }
}

/// 4. Motion-, Juice- & Reduce-Motion-Tokens (§5 & §7).
@immutable
class KniffexMotion extends ThemeExtension<KniffexMotion> {
  const KniffexMotion({
    required this.juiceLevel,
    required this.reduceMotion,
    this.hapticsEnabled = true,
    this.pressDuration = const Duration(milliseconds: 80),
    this.releaseDuration = const Duration(milliseconds: 100),
    this.holdDuration = const Duration(milliseconds: 140),
    this.previewDuration = const Duration(milliseconds: 160),
    this.stampDuration = const Duration(milliseconds: 240),
    this.strikeDuration = const Duration(milliseconds: 220),
    this.rollDuration = const Duration(milliseconds: 650),
    this.shakeDuration = const Duration(milliseconds: 280),
    this.bonusDuration = const Duration(milliseconds: 750),
    this.celebrationDuration = const Duration(milliseconds: 1100),
    this.podiumDuration = const Duration(milliseconds: 1200),
    this.pixelCurvePress = const SteppedCurve(2),
    this.pixelCurveFast = const SteppedCurve(4),
    this.pixelCurveMedium = const SteppedCurve(6),
    this.pixelCurveBonus = const SteppedCurve(8),
    this.pixelCurveRoll = const SteppedCurve(10),
  });

  final KniffexJuiceLevel juiceLevel;
  final bool reduceMotion;
  final bool hapticsEnabled;
  final Duration pressDuration;
  final Duration releaseDuration;
  final Duration holdDuration;
  final Duration previewDuration;
  final Duration stampDuration;
  final Duration strikeDuration;
  final Duration rollDuration;
  final Duration shakeDuration;
  final Duration bonusDuration;
  final Duration celebrationDuration;
  final Duration podiumDuration;
  final Curve pixelCurvePress;
  final Curve pixelCurveFast;
  final Curve pixelCurveMedium;
  final Curve pixelCurveBonus;
  final Curve pixelCurveRoll;

  /// Ob überhaupt Bewegung/Animationen ausgeführt werden dürfen.
  bool get allowMotion => !reduceMotion;

  /// Ob Juice-Effekte (Stempel, Popups, Stagger, Würfel-Animation) aktiv sind.
  bool get allowJuice => !reduceMotion && juiceLevel != KniffexJuiceLevel.aus;

  /// Ob Partikel und Konfetti gezeichnet werden.
  bool get allowParticles =>
      !reduceMotion && juiceLevel != KniffexJuiceLevel.aus;

  /// Ob Mini-Screen-Shake / Jolt und Hit-Pause aktiv sind.
  bool get allowScreenShake =>
      !reduceMotion && juiceLevel == KniffexJuiceLevel.voll;

  /// Skalierungsfaktor für Partikelanzahlen.
  double get particleMultiplier {
    if (reduceMotion) return 0.0;
    return switch (juiceLevel) {
      KniffexJuiceLevel.aus => 0.0,
      KniffexJuiceLevel.dezent => 0.5,
      KniffexJuiceLevel.voll => 1.0,
    };
  }

  /// Effektiv skalierte Partikelanzahl.
  int particleCount(int baseCount) => (baseCount * particleMultiplier).round();

  @override
  KniffexMotion copyWith({
    KniffexJuiceLevel? juiceLevel,
    bool? reduceMotion,
    bool? hapticsEnabled,
  }) => KniffexMotion(
    juiceLevel: juiceLevel ?? this.juiceLevel,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
  );

  @override
  KniffexMotion lerp(ThemeExtension<KniffexMotion>? other, double t) {
    if (other is! KniffexMotion) return this;
    return t < 0.5 ? this : other;
  }
}
