import 'package:flutter/material.dart';

import 'kniffex_colors.dart';
import 'kniffex_dice_theme.dart';
import 'kniffex_metrics.dart';
import 'kniffex_motion.dart';
import 'kniffex_theme_enums.dart';

export 'kniffex_colors.dart';
export 'kniffex_dice_theme.dart';
export 'kniffex_metrics.dart';
export 'kniffex_motion.dart';
export 'kniffex_theme_enums.dart';

const kniffexTextFont = 'Inter';
const kniffexDisplayFont = 'Jersey 15';
const kniffexHeroFont = 'Jersey 25';

/// Factory für MaterialApp.theme mit allen vier Kniffex-ThemeExtensions (§7).
ThemeData buildKniffexThemeData({
  required KniffexTableTheme tableTheme,
  KniffexDiceSkin? diceSkin,
  KniffexJuiceLevel juiceLevel = KniffexJuiceLevel.voll,
  bool reduceMotion = false,
  bool hapticsEnabled = true,
  bool largeNumbers = false,
  bool leftHanded = false,
}) {
  final colors = KniffexColors.fromPreset(tableTheme);
  final resolvedSkin = diceSkin ?? KniffexDiceTheme.defaultSkinFor(tableTheme);
  final dice = KniffexDiceTheme.fromSkin(resolvedSkin);
  final metrics = KniffexMetrics.standard(
    largeNumbers: largeNumbers,
    leftHanded: leftHanded,
  );
  final motion = KniffexMotion(
    juiceLevel: reduceMotion ? KniffexJuiceLevel.aus : juiceLevel,
    reduceMotion: reduceMotion,
    hapticsEnabled: hapticsEnabled,
  );

  final scheme = ColorScheme(
    brightness: colors.brightness,
    primary: colors.accentPrimary,
    onPrimary: colors.onAccentPrimary,
    secondary: colors.held,
    onSecondary: colors.onHeld,
    error: colors.accentDanger,
    onError: colors.onAccentPrimary,
    surface: colors.surface,
    onSurface: colors.ink,
    outline: colors.border,
    scrim: colors.scrim,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: colors.brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.background,
    fontFamily: kniffexTextFont,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    splashColor: Colors.transparent,
    hoverColor: Colors.transparent,
    iconTheme: IconThemeData(color: colors.ink, size: metrics.spaceXl),
    textTheme: TextTheme(
      bodyMedium: TextStyle(fontSize: metrics.bodyFontSize, color: colors.ink),
      bodySmall: TextStyle(
        fontSize: metrics.sectionLabelFontSize,
        color: colors.muted,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        fontFamily: kniffexDisplayFont,
        fontSize: metrics.headingCardFontSize,
        color: colors.ink,
        height: 1.05,
      ),
      contentTextStyle: TextStyle(
        fontFamily: kniffexTextFont,
        fontSize: metrics.bodyFontSize,
        color: colors.ink,
      ),
      shape: Border.all(color: colors.border, width: metrics.borderWidth),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colors.ink,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
        shape: const RoundedRectangleBorder(),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: TextStyle(color: colors.muted),
      hintStyle: TextStyle(color: colors.muted),
      enabledBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: colors.border, width: 2),
      ),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: colors.accentPrimary, width: 2),
      ),
    ),
    extensions: <ThemeExtension<dynamic>>[colors, dice, metrics, motion],
  );
}

/// Praktische BuildContext-Shortcuts für alle Widgets (§7).
extension KniffexThemeContext on BuildContext {
  KniffexColors get kxColors => Theme.of(this).extension<KniffexColors>()!;
  KniffexDiceTheme get kxDice => Theme.of(this).extension<KniffexDiceTheme>()!;
  KniffexMetrics get kxMetrics => Theme.of(this).extension<KniffexMetrics>()!;
  KniffexMotion get kxMotion => Theme.of(this).extension<KniffexMotion>()!;

  TextStyle kxDisplay(
    double size, {
    Color? color,
    bool tabular = false,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: kniffexDisplayFont,
    fontWeight: FontWeight.w400,
    fontSize: size,
    height: 1.0,
    letterSpacing: letterSpacing,
    color: color ?? kxColors.ink,
    fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
  );

  TextStyle kxHero(double size, {Color? color, double? letterSpacing}) =>
      TextStyle(
        fontFamily: kniffexHeroFont,
        fontWeight: FontWeight.w400,
        fontSize: size,
        height: 1.0,
        letterSpacing: letterSpacing,
        color: color ?? kxColors.onBackground,
      );

  /// Label direkt auf dem Tisch-Hintergrund (beachtet Hybrid-Themes!).
  TextStyle get kxSectionLabel => TextStyle(
    color: kxColors.mutedOnBackground,
    fontSize: kxMetrics.sectionLabelFontSize,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    height: 1.1,
  );

  /// Label auf Karten-Oberflächen (`surface`, `surfaceAlt`).
  TextStyle get kxCardLabel => TextStyle(
    color: kxColors.muted,
    fontSize: kxMetrics.sectionLabelFontSize,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    height: 1.1,
  );
}
