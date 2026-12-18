part of '../kniffex_engine.dart';

/// Extra points for every subsequent rolled Kniffel after scoring the first.
enum KniffelBonus {
  /// Adds no repeat bonus.
  none(0),

  /// Adds 50 points per repeat.
  fifty(50),

  /// Adds 100 points per repeat.
  hundred(100);

  const KniffelBonus(this.points);

  /// The number of points awarded for each qualifying repeat.
  final int points;
}

/// How a repeat Kniffel can score in an open cell.
enum JokerMode {
  /// Uses normal category scoring.
  none,

  /// Awards the chosen category's maximum regardless of the dice.
  anyCellMaxScore,

  /// Uses the dice sum in the matching upper cell, three or four of a kind,
  /// or Chance.
  fittingCellRealValue,
}

/// The scoring preset selected for a game.
enum RulePreset {
  /// Schmidt Spiele's default rules.
  official,

  /// Schmidt Spiele's championship rules.
  championship,

  /// A combination of scoring options chosen by the players.
  custom,
}

/// Scoring and placement rules shared by every sheet in a game.
final class RuleSet {
  /// Uses official defaults for options that are omitted.
  ///
  /// The legacy [joker] option maps to maximum-score scoring or no Joker.
  /// An explicit [jokerMode] takes precedence.
  const RuleSet({
    KniffelBonus extraKniffelBonus = KniffelBonus.fifty,
    JokerMode? jokerMode,
    bool? joker,
    bool fixedOrder = false,
    bool allowKniffelAsFullHouse = false,
  }) : this._(
         extraKniffelBonus,
         jokerMode ??
             (joker == false ? JokerMode.none : JokerMode.anyCellMaxScore),
         fixedOrder,
         allowKniffelAsFullHouse,
       );

  /// Selects the custom preset with any combination of rule options.
  const RuleSet.custom({
    KniffelBonus extraKniffelBonus = KniffelBonus.fifty,
    JokerMode jokerMode = JokerMode.anyCellMaxScore,
    bool fixedOrder = false,
    bool allowKniffelAsFullHouse = false,
  }) : this._(
         extraKniffelBonus,
         jokerMode,
         fixedOrder,
         allowKniffelAsFullHouse,
         isCustom: true,
       );

  const RuleSet._(
    this.extraKniffelBonus,
    this.jokerMode,
    this.fixedOrder,
    this.allowKniffelAsFullHouse, {
    bool isCustom = false,
  }) : _isCustom = isCustom;

  /// Awards +50 and a maximum-score Joker for each repeat Kniffel.
  static const official = RuleSet();

  /// Awards +50 and allows the roll's real score in any fitting free cell.
  static const championship = RuleSet(
    jokerMode: JokerMode.fittingCellRealValue,
  );

  /// Loads rules from JSON, honoring legacy options and defaulting to official.
  factory RuleSet.fromJson(Map<String, Object?> json) {
    final preset = switch (json['preset']) {
      null => null,
      final name => _enumFromJson(RulePreset.values, name),
    };
    final defaults = preset == RulePreset.championship
        ? championship
        : official;
    final options = (
      json['joker'],
      json['fixedOrder'] ?? defaults.fixedOrder,
      json['allowKniffelAsFullHouse'] ?? defaults.allowKniffelAsFullHouse,
    );
    if (options case (
      bool? legacyJoker,
      bool fixedOrder,
      bool allowFullHouse,
    )) {
      final legacyMode = switch (legacyJoker) {
        true => JokerMode.anyCellMaxScore,
        false => JokerMode.none,
        null => defaults.jokerMode,
      };
      final rules = RuleSet._(
        _enumFromJson(
          KniffelBonus.values,
          json['extraKniffelBonus'] ?? defaults.extraKniffelBonus.name,
        ),
        _enumFromJson(JokerMode.values, json['jokerMode'] ?? legacyMode.name),
        fixedOrder,
        allowFullHouse,
        isCustom: preset == RulePreset.custom,
      );
      if (preset == null || preset == rules.preset) return rules;
    }
    throw FormatException('Invalid rule options.', json);
  }

  final bool _isCustom;

  /// The selected preset, or the preset matching the options in [RuleSet].
  RulePreset get preset {
    if (_isCustom ||
        extraKniffelBonus != KniffelBonus.fifty ||
        fixedOrder ||
        allowKniffelAsFullHouse) {
      return RulePreset.custom;
    }
    return switch (jokerMode) {
      JokerMode.none => RulePreset.custom,
      JokerMode.anyCellMaxScore => RulePreset.official,
      JokerMode.fittingCellRealValue => RulePreset.championship,
    };
  }

  /// The bonus for a rolled Kniffel when the Kniffel cell already holds 50.
  final KniffelBonus extraKniffelBonus;

  /// How a repeat Kniffel is scored in the chosen available cell.
  final JokerMode jokerMode;

  /// Whether any Joker mode is enabled. Use [jokerMode] for its scoring rule.
  bool get joker => jokerMode != JokerMode.none;

  /// Limits scoring to the next free cell in [Category.values].
  ///
  /// A player may strike any free cell.
  final bool fixedOrder;

  /// Lets five of a kind score as a full house in normal category scoring.
  final bool allowKniffelAsFullHouse;

  /// Encodes the rule options for use with a saved game or event log.
  Map<String, Object?> toJson() => {
    'preset': preset.name,
    'extraKniffelBonus': extraKniffelBonus.name,
    'jokerMode': jokerMode.name,
    'fixedOrder': fixedOrder,
    'allowKniffelAsFullHouse': allowKniffelAsFullHouse,
  };
}

T _enumFromJson<T extends Enum>(List<T> values, Object? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  throw FormatException('Unknown $T name.', name);
}
