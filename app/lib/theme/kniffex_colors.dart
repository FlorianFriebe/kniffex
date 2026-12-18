import 'package:flutter/material.dart';

import 'kniffex_theme_enums.dart';

/// 1. Farb-Tokens (vollständige Rollen für alle 5 Tisch-Themes, §3 & §7).
@immutable
class KniffexColors extends ThemeExtension<KniffexColors> {
  const KniffexColors({
    required this.tableTheme,
    required this.brightness,
    required this.background,
    required this.onBackground,
    required this.mutedOnBackground,
    required this.surface,
    required this.surfaceAlt,
    required this.activeFill,
    required this.ink,
    required this.inkSecondary,
    required this.muted,
    required this.struck,
    required this.accentPrimary,
    required this.onAccentPrimary,
    required this.accentDanger,
    required this.dangerFill,
    required this.accentSuccess,
    required this.successFill,
    required this.held,
    required this.onHeld,
    required this.dither,
    required this.border,
    required this.shadow,
    required this.trayBg,
    required this.trayInk,
    required this.trayMuted,
    required this.dockBg,
    required this.dockBorder,
    required this.dockShadow,
    required this.shaderColA,
    required this.shaderColB,
    required this.shaderColC,
    required this.bevelLight,
    required this.bevelDark,
    required this.highlightBevelLight,
    required this.highlightBevelDark,
    required this.trayBevelLight,
    required this.trayBevelDark,
    required this.trayDither,
    required this.logoFill,
    required this.scrim,
    required this.dieShadow,
    required this.playerColors,
    required this.playerEmblemInk,
  });

  final KniffexTableTheme tableTheme;
  final Brightness brightness;
  final Color background;
  final Color onBackground;
  final Color mutedOnBackground;
  final Color surface;
  final Color surfaceAlt;
  final Color activeFill;
  final Color ink;
  final Color inkSecondary;
  final Color muted;
  final Color struck;
  final Color accentPrimary;
  final Color onAccentPrimary;
  final Color accentDanger;
  final Color dangerFill;
  final Color accentSuccess;
  final Color successFill;
  final Color held;
  final Color onHeld;
  final Color dither;
  final Color border;
  final Color shadow;
  final Color trayBg;
  final Color trayInk;
  final Color trayMuted;
  final Color dockBg;
  final Color dockBorder;
  final Color dockShadow;
  final Color shaderColA;
  final Color shaderColB;
  final Color shaderColC;
  final Color bevelLight;
  final Color bevelDark;
  final Color highlightBevelLight;
  final Color highlightBevelDark;
  final Color trayBevelLight;
  final Color trayBevelDark;
  final Color trayDither;
  final Color logoFill;
  final Color scrim;
  final Color dieShadow;
  final List<Color> playerColors;
  final Color playerEmblemInk;

  /// Liefert die Okabe-Ito-inspirierte Spielerfarbe für Slot [index].
  Color playerColor(int index) => playerColors[index % playerColors.length];

  static const _lightCardPlayers = <Color>[
    Color(0xFF2D5599), // Kobalt
    Color(0xFFB8322A), // Karmin
    Color(0xFF266E45), // Tanne
    Color(0xFFB86B11), // Ocker
    Color(0xFF6E3F99), // Pflaume
    Color(0xFF1F757D), // Petrol
  ];

  static const _darkCardPlayers = <Color>[
    Color(0xFF6EA4FF), // Kobalt hell
    Color(0xFFFF7A70), // Karmin hell
    Color(0xFF63E29B), // Tanne hell
    Color(0xFFFFB84D), // Ocker hell
    Color(0xFFC292FF), // Pflaume hell
    Color(0xFF52E0EB), // Petrol hell
  ];

  static const KniffexColors papier = KniffexColors(
    tableTheme: KniffexTableTheme.papier,
    brightness: Brightness.light,
    background: Color(0xFFF3EEE1),
    onBackground: Color(0xFF1A2D5A),
    mutedOnBackground: Color(0xFF4A5F8F),
    surface: Color(0xFFFBF9F3),
    surfaceAlt: Color(0xFFF8F5EC),
    activeFill: Color(0xFFDBE3F0),
    ink: Color(0xFF1A2D5A),
    inkSecondary: Color(0xFF34508C),
    muted: Color(0xFF4A5F8F),
    struck: Color(0xFF586B94),
    accentPrimary: Color(0xFF1A2D5A),
    onAccentPrimary: Color(0xFFF3EEE1),
    accentDanger: Color(0xFFB8322A),
    dangerFill: Color(0xFFF6D4CF),
    accentSuccess: Color(0xFF266E45),
    successFill: Color(0xFFD7EFE0),
    held: Color(0xFFFFE28A),
    onHeld: Color(0xFF1A2D5A),
    dither: Color(0x291A2D5A),
    border: Color(0xFF1A2D5A),
    shadow: Color(0xFF0F1C3D),
    trayBg: Color(0xFF13234A),
    trayInk: Color(0xFFF3EEE1),
    trayMuted: Color(0xFFB9C4DD),
    dockBg: Color(0xFF1A2D5A),
    dockBorder: Color(0xFF0F1C3D),
    dockShadow: Color(0xFF08112A),
    shaderColA: Color(0xFFECE5D4),
    shaderColB: Color(0xFFF3EEE1),
    shaderColC: Color(0xFFFAF7EE),
    bevelLight: Color(0x88FFFFFF),
    bevelDark: Color(0x181A2D5A),
    highlightBevelLight: Color(0x80FFFFFF),
    highlightBevelDark: Color(0x4D785000),
    trayBevelLight: Color(0x14FFFFFF),
    trayBevelDark: Color(0x73000000),
    trayDither: Color(0x0AFFFFFF),
    logoFill: Color(0xFFE6ECF7),
    scrim: Color(0x95101C36),
    dieShadow: Color(0x80050A19),
    playerColors: _lightCardPlayers,
    playerEmblemInk: Color(0xFFFFFFFF),
  );

  static const KniffexColors filzGruen = KniffexColors(
    tableTheme: KniffexTableTheme.filzGruen,
    brightness: Brightness.dark,
    background: Color(0xFF102921),
    onBackground: Color(0xFFF4EFE2),
    mutedOnBackground: Color(0xFF96B8A8),
    surface: Color(0xFF18382E),
    surfaceAlt: Color(0xFF20473A),
    activeFill: Color(0xFF285747),
    ink: Color(0xFFF4EFE2),
    inkSecondary: Color(0xFFCBE0D4),
    muted: Color(0xFF96B8A8),
    struck: Color(0xFF7EA392),
    accentPrimary: Color(0xFFF2C957),
    onAccentPrimary: Color(0xFF102921),
    accentDanger: Color(0xFFFF948A),
    dangerFill: Color(0xFF4A2322),
    accentSuccess: Color(0xFF63E29B),
    successFill: Color(0xFF1C4F38),
    held: Color(0xFFF2C957),
    onHeld: Color(0xFF102921),
    dither: Color(0x1CF4EFE2),
    border: Color(0xFF091A14),
    shadow: Color(0xFF071410),
    trayBg: Color(0xFF0B1D17),
    trayInk: Color(0xFFF4EFE2),
    trayMuted: Color(0xFF96B8A8),
    dockBg: Color(0xFF0D221B),
    dockBorder: Color(0xFF091A14),
    dockShadow: Color(0xFF040C09),
    shaderColA: Color(0xFF0D221B),
    shaderColB: Color(0xFF143329),
    shaderColC: Color(0xFF1E4A3C),
    bevelLight: Color(0x1AFFFFFF),
    bevelDark: Color(0x28000000),
    highlightBevelLight: Color(0x80FFFFFF),
    highlightBevelDark: Color(0x4D785000),
    trayBevelLight: Color(0x14FFFFFF),
    trayBevelDark: Color(0x73000000),
    trayDither: Color(0x0AFFFFFF),
    logoFill: Color(0xFFF2C957),
    scrim: Color(0xB8040C09),
    dieShadow: Color(0x99040C09),
    playerColors: _darkCardPlayers,
    playerEmblemInk: Color(0xFF091A14),
  );

  static const KniffexColors nachtNeon = KniffexColors(
    tableTheme: KniffexTableTheme.nachtNeon,
    brightness: Brightness.dark,
    background: Color(0xFF0F1326),
    onBackground: Color(0xFFF0F4FF),
    mutedOnBackground: Color(0xFF93A4D6),
    surface: Color(0xFF181E3B),
    surfaceAlt: Color(0xFF222A4F),
    activeFill: Color(0xFF2A3666),
    ink: Color(0xFFF0F4FF),
    inkSecondary: Color(0xFFB9C8F5),
    muted: Color(0xFF93A4D6),
    struck: Color(0xFF7E8FC4),
    accentPrimary: Color(0xFF3CE8D5),
    onAccentPrimary: Color(0xFF0D1324),
    accentDanger: Color(0xFFFF829E),
    dangerFill: Color(0xFF471D34),
    accentSuccess: Color(0xFF6FF28B),
    successFill: Color(0xFF183D32),
    held: Color(0xFFFFD75E),
    onHeld: Color(0xFF13182E),
    dither: Color(0x1F3CE8D5),
    border: Color(0xFF4A5C99),
    shadow: Color(0xFF060814),
    trayBg: Color(0xFF0B0F21),
    trayInk: Color(0xFFF0F4FF),
    trayMuted: Color(0xFF93A4D6),
    dockBg: Color(0xFF121733),
    dockBorder: Color(0xFF4A5C99),
    dockShadow: Color(0xFF060814),
    shaderColA: Color(0xFF0B0F20),
    shaderColB: Color(0xFF141B38),
    shaderColC: Color(0xFF212E5C),
    bevelLight: Color(0x1AFFFFFF),
    bevelDark: Color(0x33060814),
    highlightBevelLight: Color(0x80FFFFFF),
    highlightBevelDark: Color(0x4D785000),
    trayBevelLight: Color(0x14FFFFFF),
    trayBevelDark: Color(0x73000000),
    trayDither: Color(0x0AFFFFFF),
    logoFill: Color(0xFF3CE8D5),
    scrim: Color(0xB8060814),
    dieShadow: Color(0x99060814),
    playerColors: _darkCardPlayers,
    playerEmblemInk: Color(0xFF0D1324),
  );

  static const KniffexColors wirtshausHolz = KniffexColors(
    tableTheme: KniffexTableTheme.wirtshausHolz,
    brightness: Brightness.dark,
    background: Color(0xFF322015),
    onBackground: Color(0xFFF6EFE0),
    mutedOnBackground: Color(0xFFD8C3A8),
    surface: Color(0xFFF6EFE0),
    surfaceAlt: Color(0xFFEDE3CE),
    activeFill: Color(0xFFE5D7BC),
    ink: Color(0xFF26170E),
    inkSecondary: Color(0xFF543521),
    muted: Color(0xFF6B4C35),
    struck: Color(0xFF7A5E47),
    accentPrimary: Color(0xFF26170E),
    onAccentPrimary: Color(0xFFF6EFE0),
    accentDanger: Color(0xFFAD2B22),
    dangerFill: Color(0xFFF4D3C8),
    accentSuccess: Color(0xFF25693F),
    successFill: Color(0xFFD7EBD8),
    held: Color(0xFFF2C552),
    onHeld: Color(0xFF26170E),
    dither: Color(0x2426170E),
    border: Color(0xFF26170E),
    shadow: Color(0xFF170D07),
    trayBg: Color(0xFF21140C),
    trayInk: Color(0xFFF6EFE0),
    trayMuted: Color(0xFFCEB99E),
    dockBg: Color(0xFF26170E),
    dockBorder: Color(0xFF170D07),
    dockShadow: Color(0xFF0C0603),
    shaderColA: Color(0xFF26170E),
    shaderColB: Color(0xFF322015),
    shaderColC: Color(0xFF452D1E),
    bevelLight: Color(0x66FFFFFF),
    bevelDark: Color(0x1F26170E),
    highlightBevelLight: Color(0x80FFFFFF),
    highlightBevelDark: Color(0x4D785000),
    trayBevelLight: Color(0x14FFFFFF),
    trayBevelDark: Color(0x73000000),
    trayDither: Color(0x0AFFFFFF),
    logoFill: Color(0xFFF6EFE0),
    scrim: Color(0xA8170D07),
    dieShadow: Color(0x8C0C0603),
    playerColors: _lightCardPlayers,
    playerEmblemInk: Color(0xFFFFFFFF),
  );

  static const KniffexColors schieferKontrast = KniffexColors(
    tableTheme: KniffexTableTheme.schieferKontrast,
    brightness: Brightness.dark,
    background: Color(0xFF0D1017),
    onBackground: Color(0xFFF8FAFC),
    mutedOnBackground: Color(0xFF9EB0C9),
    surface: Color(0xFF171C26),
    surfaceAlt: Color(0xFF212836),
    activeFill: Color(0xFF2A3447),
    ink: Color(0xFFF8FAFC),
    inkSecondary: Color(0xFFD1DCEB),
    muted: Color(0xFF9EB0C9),
    struck: Color(0xFF8EA1BD),
    accentPrimary: Color(0xFFFFD95A),
    onAccentPrimary: Color(0xFF0D1017),
    accentDanger: Color(0xFFFF7A7A),
    dangerFill: Color(0xFF4A2024),
    accentSuccess: Color(0xFF5CE68A),
    successFill: Color(0xFF16422A),
    held: Color(0xFFFFD95A),
    onHeld: Color(0xFF0D1017),
    dither: Color(0x1FF8FAFC),
    border: Color(0xFF586985),
    shadow: Color(0xFF030508),
    trayBg: Color(0xFF090C12),
    trayInk: Color(0xFFF8FAFC),
    trayMuted: Color(0xFF9EB0C9),
    dockBg: Color(0xFF11151E),
    dockBorder: Color(0xFF586985),
    dockShadow: Color(0xFF030508),
    shaderColA: Color(0xFF0A0D13),
    shaderColB: Color(0xFF0D1017),
    shaderColC: Color(0xFF161C28),
    bevelLight: Color(0x1AFFFFFF),
    bevelDark: Color(0x33030508),
    highlightBevelLight: Color(0x80FFFFFF),
    highlightBevelDark: Color(0x4D785000),
    trayBevelLight: Color(0x14FFFFFF),
    trayBevelDark: Color(0x73000000),
    trayDither: Color(0x0AFFFFFF),
    logoFill: Color(0xFFF8FAFC),
    scrim: Color(0xB8030508),
    dieShadow: Color(0x99030508),
    playerColors: _darkCardPlayers,
    playerEmblemInk: Color(0xFF0D1017),
  );

  static KniffexColors fromPreset(KniffexTableTheme preset) => switch (preset) {
    KniffexTableTheme.papier => papier,
    KniffexTableTheme.filzGruen => filzGruen,
    KniffexTableTheme.nachtNeon => nachtNeon,
    KniffexTableTheme.wirtshausHolz => wirtshausHolz,
    KniffexTableTheme.schieferKontrast => schieferKontrast,
  };

  @override
  KniffexColors copyWith({
    KniffexTableTheme? tableTheme,
    Brightness? brightness,
    Color? background,
    Color? onBackground,
    Color? mutedOnBackground,
    Color? surface,
    Color? surfaceAlt,
    Color? activeFill,
    Color? ink,
    Color? inkSecondary,
    Color? muted,
    Color? struck,
    Color? accentPrimary,
    Color? onAccentPrimary,
    Color? accentDanger,
    Color? dangerFill,
    Color? accentSuccess,
    Color? successFill,
    Color? held,
    Color? onHeld,
    Color? dither,
    Color? border,
    Color? shadow,
    Color? trayBg,
    Color? trayInk,
    Color? trayMuted,
    Color? dockBg,
    Color? dockBorder,
    Color? dockShadow,
    Color? shaderColA,
    Color? shaderColB,
    Color? shaderColC,
    Color? bevelLight,
    Color? bevelDark,
    Color? highlightBevelLight,
    Color? highlightBevelDark,
    Color? trayBevelLight,
    Color? trayBevelDark,
    Color? trayDither,
    Color? logoFill,
    Color? scrim,
    Color? dieShadow,
    List<Color>? playerColors,
    Color? playerEmblemInk,
  }) => KniffexColors(
    tableTheme: tableTheme ?? this.tableTheme,
    brightness: brightness ?? this.brightness,
    background: background ?? this.background,
    onBackground: onBackground ?? this.onBackground,
    mutedOnBackground: mutedOnBackground ?? this.mutedOnBackground,
    surface: surface ?? this.surface,
    surfaceAlt: surfaceAlt ?? this.surfaceAlt,
    activeFill: activeFill ?? this.activeFill,
    ink: ink ?? this.ink,
    inkSecondary: inkSecondary ?? this.inkSecondary,
    muted: muted ?? this.muted,
    struck: struck ?? this.struck,
    accentPrimary: accentPrimary ?? this.accentPrimary,
    onAccentPrimary: onAccentPrimary ?? this.onAccentPrimary,
    accentDanger: accentDanger ?? this.accentDanger,
    dangerFill: dangerFill ?? this.dangerFill,
    accentSuccess: accentSuccess ?? this.accentSuccess,
    successFill: successFill ?? this.successFill,
    held: held ?? this.held,
    onHeld: onHeld ?? this.onHeld,
    dither: dither ?? this.dither,
    border: border ?? this.border,
    shadow: shadow ?? this.shadow,
    trayBg: trayBg ?? this.trayBg,
    trayInk: trayInk ?? this.trayInk,
    trayMuted: trayMuted ?? this.trayMuted,
    dockBg: dockBg ?? this.dockBg,
    dockBorder: dockBorder ?? this.dockBorder,
    dockShadow: dockShadow ?? this.dockShadow,
    shaderColA: shaderColA ?? this.shaderColA,
    shaderColB: shaderColB ?? this.shaderColB,
    shaderColC: shaderColC ?? this.shaderColC,
    bevelLight: bevelLight ?? this.bevelLight,
    bevelDark: bevelDark ?? this.bevelDark,
    highlightBevelLight: highlightBevelLight ?? this.highlightBevelLight,
    highlightBevelDark: highlightBevelDark ?? this.highlightBevelDark,
    trayBevelLight: trayBevelLight ?? this.trayBevelLight,
    trayBevelDark: trayBevelDark ?? this.trayBevelDark,
    trayDither: trayDither ?? this.trayDither,
    logoFill: logoFill ?? this.logoFill,
    scrim: scrim ?? this.scrim,
    dieShadow: dieShadow ?? this.dieShadow,
    playerColors: playerColors ?? this.playerColors,
    playerEmblemInk: playerEmblemInk ?? this.playerEmblemInk,
  );

  @override
  KniffexColors lerp(ThemeExtension<KniffexColors>? other, double t) {
    if (other is! KniffexColors) return this;
    return KniffexColors(
      tableTheme: t < 0.5 ? tableTheme : other.tableTheme,
      brightness: t < 0.5 ? brightness : other.brightness,
      background: Color.lerp(background, other.background, t)!,
      onBackground: Color.lerp(onBackground, other.onBackground, t)!,
      mutedOnBackground: Color.lerp(
        mutedOnBackground,
        other.mutedOnBackground,
        t,
      )!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      activeFill: Color.lerp(activeFill, other.activeFill, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      struck: Color.lerp(struck, other.struck, t)!,
      accentPrimary: Color.lerp(accentPrimary, other.accentPrimary, t)!,
      onAccentPrimary: Color.lerp(onAccentPrimary, other.onAccentPrimary, t)!,
      accentDanger: Color.lerp(accentDanger, other.accentDanger, t)!,
      dangerFill: Color.lerp(dangerFill, other.dangerFill, t)!,
      accentSuccess: Color.lerp(accentSuccess, other.accentSuccess, t)!,
      successFill: Color.lerp(successFill, other.successFill, t)!,
      held: Color.lerp(held, other.held, t)!,
      onHeld: Color.lerp(onHeld, other.onHeld, t)!,
      dither: Color.lerp(dither, other.dither, t)!,
      border: Color.lerp(border, other.border, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      trayBg: Color.lerp(trayBg, other.trayBg, t)!,
      trayInk: Color.lerp(trayInk, other.trayInk, t)!,
      trayMuted: Color.lerp(trayMuted, other.trayMuted, t)!,
      dockBg: Color.lerp(dockBg, other.dockBg, t)!,
      dockBorder: Color.lerp(dockBorder, other.dockBorder, t)!,
      dockShadow: Color.lerp(dockShadow, other.dockShadow, t)!,
      shaderColA: Color.lerp(shaderColA, other.shaderColA, t)!,
      shaderColB: Color.lerp(shaderColB, other.shaderColB, t)!,
      shaderColC: Color.lerp(shaderColC, other.shaderColC, t)!,
      bevelLight: Color.lerp(bevelLight, other.bevelLight, t)!,
      bevelDark: Color.lerp(bevelDark, other.bevelDark, t)!,
      highlightBevelLight: Color.lerp(
        highlightBevelLight,
        other.highlightBevelLight,
        t,
      )!,
      highlightBevelDark: Color.lerp(
        highlightBevelDark,
        other.highlightBevelDark,
        t,
      )!,
      trayBevelLight: Color.lerp(trayBevelLight, other.trayBevelLight, t)!,
      trayBevelDark: Color.lerp(trayBevelDark, other.trayBevelDark, t)!,
      trayDither: Color.lerp(trayDither, other.trayDither, t)!,
      logoFill: Color.lerp(logoFill, other.logoFill, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      dieShadow: Color.lerp(dieShadow, other.dieShadow, t)!,
      playerColors: [
        for (var i = 0; i < playerColors.length; i++)
          Color.lerp(playerColors[i], other.playerColors[i], t)!,
      ],
      playerEmblemInk: Color.lerp(playerEmblemInk, other.playerEmblemInk, t)!,
    );
  }
}
