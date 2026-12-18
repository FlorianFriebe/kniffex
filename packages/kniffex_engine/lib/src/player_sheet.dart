part of '../kniffex_engine.dart';

/// An immutable scorecard for one player or team.
final class PlayerSheet {
  /// Upper subtotal needed to earn the upper bonus.
  static const upperBonusThreshold = 63;

  /// Bonus awarded once the upper subtotal reaches [upperBonusThreshold].
  static const upperBonusPoints = 35;

  /// Creates an empty sheet with the given [rules].
  const PlayerSheet.empty({this.rules = const RuleSet()})
    : scores = const {},
      extraKniffelBonus = 0;

  PlayerSheet._(this.rules, Map<Category, int> scores, this.extraKniffelBonus)
    : scores = Map.unmodifiable(scores);

  /// The rules used to score and preview this sheet.
  final RuleSet rules;

  /// The filled cells. A strike has a score of zero and an open cell is absent.
  final Map<Category, int> scores;

  /// Total points earned from the optional repeat Kniffel bonus.
  final int extraKniffelBonus;

  /// Sum of the six upper cells.
  int get upperSubtotal => _subtotal(upper: true);

  /// Awards 35 points once the upper subtotal reaches 63.
  int get upperBonus =>
      upperSubtotal >= upperBonusThreshold ? upperBonusPoints : 0;

  /// Difference from three matching dice in each filled upper cell.
  ///
  /// Unfilled cells are ignored. A strike counts as zero matching dice.
  int get bonusProgress => scores.entries.fold(0, (progress, entry) {
    final face = entry.key.face;
    return face == null ? progress : progress + entry.value - 3 * face;
  });

  /// Sum of the seven lower cells.
  int get lowerSubtotal => _subtotal(upper: false);

  /// Current score including both bonuses.
  int get total =>
      upperSubtotal + upperBonus + lowerSubtotal + extraKniffelBonus;

  /// Whether all 13 cells are filled.
  bool get isComplete => scores.length == Category.values.length;

  int _subtotal({required bool upper}) => scores.entries
      .where((entry) => (entry.key.face != null) == upper)
      .fold(0, (sum, entry) => sum + entry.value);

  Iterable<Category> get _available {
    final free = Category.values.where(
      (category) => !scores.containsKey(category),
    );
    return rules.fixedOrder ? free.take(1) : free;
  }

  int _score(Category category, _Roll roll) {
    if (!_isRepeatKniffel(roll)) return roll.score(category, rules);
    return switch (rules.jokerMode) {
      JokerMode.none => roll.score(category, rules),
      JokerMode.anyCellMaxScore => category.maxScore,
      JokerMode.fittingCellRealValue => switch (category) {
        Category(face: int()) ||
        Category.threeOfAKind ||
        Category.fourOfAKind ||
        Category.chance => roll.score(category, rules),
        _ => 0,
      },
    };
  }

  bool _isRepeatKniffel(_Roll roll) =>
      roll.isKniffel && scores[Category.kniffel] == Category.kniffel.maxScore;

  PlayerSheet _enter(Category category, int points, {int extra = 0}) =>
      PlayerSheet._(rules, {
        ...scores,
        category: points,
      }, extraKniffelBonus + extra);
}
