part of '../kniffex_engine.dart';

/// The 13 Kniffel cells in their order on the scorecard.
enum Category {
  /// Sum of the ones.
  ones(5, face: 1),

  /// Sum of the twos.
  twos(10, face: 2),

  /// Sum of the threes.
  threes(15, face: 3),

  /// Sum of the fours.
  fours(20, face: 4),

  /// Sum of the fives.
  fives(25, face: 5),

  /// Sum of the sixes.
  sixes(30, face: 6),

  /// Sum of all dice with at least three matching dice.
  threeOfAKind(30),

  /// Sum of all dice with at least four matching dice.
  fourOfAKind(30),

  /// 25 points for a triple and a pair of different faces.
  fullHouse(25),

  /// 30 points for a run of at least four faces.
  smallStraight(30),

  /// 40 points for a run of five faces.
  largeStraight(40),

  /// 50 points for five matching dice.
  kniffel(50),

  /// Sum of all dice.
  chance(30);

  const Category(this.maxScore, {this.face});

  /// Highest score for this cell, excluding sheet-wide bonuses.
  final int maxScore;

  /// The matching die face for an upper cell, or null for a lower cell.
  final int? face;

  bool _acceptsScore(int points) {
    if (points < 0 || points > maxScore) return false;
    if (face case final int face) return points % face == 0;
    return switch (this) {
      threeOfAKind || fourOfAKind || chance => points >= 5,
      _ => points == maxScore,
    };
  }
}

/// Scores [dice] for one category without any existing sheet entries.
///
/// Throws [ArgumentError] unless there are exactly five dice with faces 1–6.
/// Use [previewAll] when repeat Kniffel or placement rules may apply.
int scoreFor(
  Category category,
  List<int> dice, {
  RuleSet rules = const RuleSet(),
}) => _Roll(dice).score(category, rules);

/// Returns read-only category points for all currently available cells.
///
/// Includes zero-point scores and applies the sheet's Joker and fixed-order
/// rules. Sheet-wide repeat bonuses are tracked in [PlayerSheet.extraKniffelBonus].
/// Throws [ArgumentError] unless there are exactly five dice with faces 1–6.
Map<Category, int> previewAll(PlayerSheet sheet, List<int> dice) {
  final roll = _Roll(dice);
  return Map.unmodifiable({
    for (final category in sheet._available)
      category: sheet._score(category, roll),
  });
}

bool _validDice(List<int> dice) =>
    dice.length == 5 && dice.every((face) => face >= 1 && face <= 6);

final class _Roll {
  _Roll(List<int> dice) {
    if (!_validDice(dice)) {
      throw ArgumentError.value(
        dice,
        'dice',
        'Expected five faces from 1 to 6.',
      );
    }
    for (final face in dice) {
      _counts[face]++;
      _sum += face;
      _mostOfAKind = math.max(_mostOfAKind, _counts[face]);
    }
  }

  final _counts = List<int>.filled(7, 0);
  var _sum = 0;
  var _mostOfAKind = 0;

  bool get isKniffel => _mostOfAKind == 5;

  int get _longestRun {
    var run = 0;
    var longest = 0;
    for (final count in _counts) {
      run = count > 0 ? run + 1 : 0;
      longest = math.max(run, longest);
    }
    return longest;
  }

  int score(Category category, RuleSet rules) {
    if (category.face case final int face) return _counts[face] * face;
    final maxScore = category.maxScore;
    return switch (category) {
      Category.threeOfAKind => _mostOfAKind >= 3 ? _sum : 0,
      Category.fourOfAKind => _mostOfAKind >= 4 ? _sum : 0,
      Category.fullHouse =>
        (_mostOfAKind == 3 && _counts.contains(2)) ||
                (rules.allowKniffelAsFullHouse && isKniffel)
            ? maxScore
            : 0,
      Category.smallStraight => _longestRun >= 4 ? maxScore : 0,
      Category.largeStraight => _longestRun == 5 ? maxScore : 0,
      Category.kniffel => isKniffel ? maxScore : 0,
      Category.chance => _sum,
      _ => throw StateError('Expected a lower category.'),
    };
  }
}
