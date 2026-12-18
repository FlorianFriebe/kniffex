import 'package:flutter/material.dart';

import 'kniffex_theme_enums.dart';

/// 2. Würfel-Skin-Tokens (4-Ton-Rampe + Held-Zustand, §4.3 & §7).
@immutable
class KniffexDiceTheme extends ThemeExtension<KniffexDiceTheme> {
  const KniffexDiceTheme({
    required this.skin,
    required this.body,
    required this.border,
    required this.bevelTop,
    required this.bevelBottom,
    required this.pip,
    required this.heldBody,
    required this.heldBorder,
    required this.heldBevelTop,
    required this.heldBevelBottom,
    required this.heldPip,
  });

  final KniffexDiceSkin skin;
  final Color body;
  final Color border;
  final Color bevelTop;
  final Color bevelBottom;
  final Color pip;
  final Color heldBody;
  final Color heldBorder;
  final Color heldBevelTop;
  final Color heldBevelBottom;
  final Color heldPip;

  static const KniffexDiceTheme elfenbein = KniffexDiceTheme(
    skin: KniffexDiceSkin.elfenbein,
    body: Color(0xFFFBF6E9),
    border: Color(0xFF1A2D5A),
    bevelTop: Color(0xFFFFFFFF),
    bevelBottom: Color(0xFFD6CEB8),
    pip: Color(0xFF1A2D5A),
    heldBody: Color(0xFFFFE28A),
    heldBorder: Color(0xFF1A2D5A),
    heldBevelTop: Color(0xFFFFF6CF),
    heldBevelBottom: Color(0xFFD9AE3B),
    heldPip: Color(0xFF1A2D5A),
  );

  static const KniffexDiceTheme messing = KniffexDiceTheme(
    skin: KniffexDiceSkin.messing,
    body: Color(0xFF232B38),
    border: Color(0xFF0B0F17),
    bevelTop: Color(0xFF3E4C61),
    bevelBottom: Color(0xFF141922),
    pip: Color(0xFFF2C957),
    heldBody: Color(0xFFF2C957),
    heldBorder: Color(0xFF0B0F17),
    heldBevelTop: Color(0xFFFFF0B3),
    heldBevelBottom: Color(0xFFC49623),
    heldPip: Color(0xFF141922),
  );

  static const KniffexDiceTheme phosphor = KniffexDiceTheme(
    skin: KniffexDiceSkin.phosphor,
    body: Color(0xFF162C42),
    border: Color(0xFF3CE8D5),
    bevelTop: Color(0xFF2B5478),
    bevelBottom: Color(0xFF0C1826),
    pip: Color(0xFF3CE8D5),
    heldBody: Color(0xFFFFD75E),
    heldBorder: Color(0xFFFFF3C2),
    heldBevelTop: Color(0xFFFFF3C2),
    heldBevelBottom: Color(0xFFD19E24),
    heldPip: Color(0xFF13182E),
  );

  static const KniffexDiceTheme eiche = KniffexDiceTheme(
    skin: KniffexDiceSkin.eiche,
    body: Color(0xFFD4A36A),
    border: Color(0xFF26170E),
    bevelTop: Color(0xFFECC48E),
    bevelBottom: Color(0xFFA6753E),
    pip: Color(0xFF26170E),
    heldBody: Color(0xFFF2C552),
    heldBorder: Color(0xFF26170E),
    heldBevelTop: Color(0xFFFFE7A3),
    heldBevelBottom: Color(0xFFC79524),
    heldPip: Color(0xFF26170E),
  );

  static KniffexDiceTheme fromSkin(KniffexDiceSkin skin) => switch (skin) {
    KniffexDiceSkin.elfenbein => elfenbein,
    KniffexDiceSkin.messing => messing,
    KniffexDiceSkin.phosphor => phosphor,
    KniffexDiceSkin.eiche => eiche,
  };

  static KniffexDiceSkin defaultSkinFor(KniffexTableTheme theme) =>
      switch (theme) {
        KniffexTableTheme.papier => KniffexDiceSkin.elfenbein,
        KniffexTableTheme.filzGruen => KniffexDiceSkin.messing,
        KniffexTableTheme.nachtNeon => KniffexDiceSkin.phosphor,
        KniffexTableTheme.wirtshausHolz => KniffexDiceSkin.eiche,
        KniffexTableTheme.schieferKontrast => KniffexDiceSkin.elfenbein,
      };

  @override
  KniffexDiceTheme copyWith({
    KniffexDiceSkin? skin,
    Color? body,
    Color? border,
    Color? bevelTop,
    Color? bevelBottom,
    Color? pip,
    Color? heldBody,
    Color? heldBorder,
    Color? heldBevelTop,
    Color? heldBevelBottom,
    Color? heldPip,
  }) => KniffexDiceTheme(
    skin: skin ?? this.skin,
    body: body ?? this.body,
    border: border ?? this.border,
    bevelTop: bevelTop ?? this.bevelTop,
    bevelBottom: bevelBottom ?? this.bevelBottom,
    pip: pip ?? this.pip,
    heldBody: heldBody ?? this.heldBody,
    heldBorder: heldBorder ?? this.heldBorder,
    heldBevelTop: heldBevelTop ?? this.heldBevelTop,
    heldBevelBottom: heldBevelBottom ?? this.heldBevelBottom,
    heldPip: heldPip ?? this.heldPip,
  );

  @override
  KniffexDiceTheme lerp(ThemeExtension<KniffexDiceTheme>? other, double t) {
    if (other is! KniffexDiceTheme) return this;
    return KniffexDiceTheme(
      skin: t < 0.5 ? skin : other.skin,
      body: Color.lerp(body, other.body, t)!,
      border: Color.lerp(border, other.border, t)!,
      bevelTop: Color.lerp(bevelTop, other.bevelTop, t)!,
      bevelBottom: Color.lerp(bevelBottom, other.bevelBottom, t)!,
      pip: Color.lerp(pip, other.pip, t)!,
      heldBody: Color.lerp(heldBody, other.heldBody, t)!,
      heldBorder: Color.lerp(heldBorder, other.heldBorder, t)!,
      heldBevelTop: Color.lerp(heldBevelTop, other.heldBevelTop, t)!,
      heldBevelBottom: Color.lerp(heldBevelBottom, other.heldBevelBottom, t)!,
      heldPip: Color.lerp(heldPip, other.heldPip, t)!,
    );
  }
}
