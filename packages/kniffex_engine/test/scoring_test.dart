import 'package:kniffex_engine/kniffex_engine.dart';
import 'package:test/test.dart';

void main() {
  group('upper section', () {
    const upperCategories = [
      Category.ones,
      Category.twos,
      Category.threes,
      Category.fours,
      Category.fives,
      Category.sixes,
    ];

    for (final (index, category) in upperCategories.indexed) {
      test('${category.name} counts only matching dice', () {
        final face = index + 1;
        final other = face == 6 ? 1 : face + 1;
        expect(scoreFor(category, [face, other, face, other, face]), 3 * face);
        expect(scoreFor(category, List.filled(5, face)), 5 * face);
        expect(scoreFor(category, List.filled(5, other)), 0);
      });
    }
  });

  test('three of a kind sums all dice from three matches upward', () {
    expect(scoreFor(Category.threeOfAKind, [4, 4, 4, 2, 1]), 15);
    expect(scoreFor(Category.threeOfAKind, [4, 4, 4, 4, 1]), 17);
    expect(scoreFor(Category.threeOfAKind, [4, 4, 4, 4, 4]), 20);
    expect(scoreFor(Category.threeOfAKind, [4, 4, 3, 3, 2]), 0);
  });

  test('four of a kind sums all dice from four matches upward', () {
    expect(scoreFor(Category.fourOfAKind, [4, 4, 4, 4, 1]), 17);
    expect(scoreFor(Category.fourOfAKind, [4, 4, 4, 4, 4]), 20);
    expect(scoreFor(Category.fourOfAKind, [4, 4, 4, 2, 2]), 0);
  });

  test('full house accepts three plus two of distinct faces', () {
    expect(scoreFor(Category.fullHouse, [2, 5, 5, 2, 5]), 25);
    expect(scoreFor(Category.fullHouse, [2, 5, 2, 5, 2]), 25);
    expect(scoreFor(Category.fullHouse, [2, 2, 2, 3, 5]), 0);
    expect(scoreFor(Category.fullHouse, [2, 2, 2, 2, 5]), 0);
    expect(scoreFor(Category.fullHouse, [2, 2, 2, 2, 2]), 0);
    expect(
      scoreFor(Category.fullHouse, [
        2,
        2,
        2,
        2,
        2,
      ], rules: const RuleSet(allowKniffelAsFullHouse: true)),
      25,
    );
  });

  test('small straight accepts any four consecutive distinct faces', () {
    expect(scoreFor(Category.smallStraight, [4, 1, 2, 3, 4]), 30);
    expect(scoreFor(Category.smallStraight, [2, 3, 4, 5, 5]), 30);
    expect(scoreFor(Category.smallStraight, [1, 3, 4, 5, 6]), 30);
    expect(scoreFor(Category.smallStraight, [2, 3, 4, 5, 6]), 30);
    expect(scoreFor(Category.smallStraight, [1, 2, 4, 4, 6]), 0);
    expect(scoreFor(Category.smallStraight, [1, 1, 2, 2, 3]), 0);
  });

  test('large straight accepts only five consecutive distinct faces', () {
    expect(scoreFor(Category.largeStraight, [5, 3, 1, 4, 2]), 40);
    expect(scoreFor(Category.largeStraight, [2, 6, 3, 5, 4]), 40);
    expect(scoreFor(Category.largeStraight, [1, 2, 3, 4, 4]), 0);
    expect(scoreFor(Category.largeStraight, [1, 2, 3, 4, 6]), 0);
  });

  test('Kniffel requires five of a kind', () {
    expect(scoreFor(Category.kniffel, [1, 1, 1, 1, 1]), 50);
    expect(scoreFor(Category.kniffel, [6, 6, 6, 6, 6]), 50);
    expect(scoreFor(Category.kniffel, [6, 6, 6, 6, 1]), 0);
  });

  test('chance always sums all five dice', () {
    expect(scoreFor(Category.chance, [1, 1, 1, 1, 1]), 5);
    expect(scoreFor(Category.chance, [6, 6, 6, 6, 6]), 30);
    expect(scoreFor(Category.chance, [1, 2, 3, 5, 6]), 17);
  });

  test('both scoring entry points validate the die count and faces', () {
    for (final invalid in [
      <int>[],
      [1, 2, 3, 4],
      [1, 2, 3, 4, 4, 6],
      [1, 2, 3, 4, 0],
      [1, 2, 3, 4, 7],
    ]) {
      expect(() => scoreFor(Category.chance, invalid), throwsArgumentError);
      expect(
        () => previewAll(PlayerSheet.empty(), invalid),
        throwsArgumentError,
      );
    }
  });

  test(
    'live preview includes zeros, excludes filled cells and is read-only',
    () {
      final game = Game(['a']).strike('a', Category.ones);
      final preview = previewAll(game.sheets['a']!, [1, 2, 3, 4, 4]);
      expect(preview, {
        Category.twos: 2,
        Category.threes: 3,
        Category.fours: 8,
        Category.fives: 0,
        Category.sixes: 0,
        Category.threeOfAKind: 0,
        Category.fourOfAKind: 0,
        Category.fullHouse: 0,
        Category.smallStraight: 30,
        Category.largeStraight: 0,
        Category.kniffel: 0,
        Category.chance: 14,
      });
      expect(() => preview.clear(), throwsUnsupportedError);
    },
  );
}
