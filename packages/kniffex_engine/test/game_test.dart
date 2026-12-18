import 'package:kniffex_engine/kniffex_engine.dart';
import 'package:test/test.dart';

void main() {
  test('each exposed cell maximum is its highest legal direct score', () {
    final game = Game(['a']);
    for (final category in Category.values) {
      expect(
        game
            .enterScore('a', category, category.maxScore)
            .sheets['a']!
            .scores[category],
        category.maxScore,
      );
      expect(
        () => game.enterScore('a', category, category.maxScore + 1),
        throwsArgumentError,
      );
    }
  });

  test('upper bonus starts at 63 and progress tracks filled targets', () {
    final game = Game(['a'])
        .enterScore('a', Category.ones, 2)
        .enterScore('a', Category.twos, 6)
        .enterScore('a', Category.threes, 9)
        .enterScore('a', Category.fours, 12)
        .enterScore('a', Category.fives, 15)
        .enterScore('a', Category.chance, 20);
    final before = game.sheets['a']!;
    expect(before.upperSubtotal, 44);
    expect(before.bonusProgress, -1);
    expect(before.upperBonus, 0);

    final under = game.enterScore('a', Category.sixes, 18).sheets['a']!;
    expect(under.upperSubtotal, 62);
    expect(under.upperBonus, 0);
    expect(under.total, 82);

    final over = game
        .undo()
        .undo()
        .enterScore('a', Category.fives, 20)
        .enterScore('a', Category.sixes, 18)
        .sheets['a']!;
    expect(over.upperSubtotal, 67);
    expect(over.upperBonus, 35);

    final exact = Game(['a'])
        .enterScore('a', Category.ones, 3)
        .enterScore('a', Category.twos, 6)
        .enterScore('a', Category.threes, 9)
        .enterScore('a', Category.fours, 12)
        .enterScore('a', Category.fives, 15)
        .enterScore('a', Category.sixes, 18)
        .enterScore('a', Category.chance, 20)
        .sheets['a']!;
    expect(exact.upperSubtotal, 63);
    expect(exact.upperSubtotal, PlayerSheet.upperBonusThreshold);
    expect(exact.bonusProgress, 0);
    expect(exact.upperBonus, 35);
    expect(exact.upperBonus, PlayerSheet.upperBonusPoints);
    expect(exact.lowerSubtotal, 20);
    expect(exact.total, 118);
    final ahead = Game(['a']).enterScore('a', Category.threes, 12).sheets['a']!;
    expect(ahead.bonusProgress, 3);
    final behind = Game(['a']).strike('a', Category.ones).sheets['a']!;
    expect(behind.bonusProgress, -3);
  });

  test('rolls, manual entries and strikes update only the selected slot', () {
    final slots = ['a', 'team'];
    final original = Game(slots);
    slots.clear();
    final dice = [1, 2, 3, 4, 5];
    final recorded = original.record('team', Category.largeStraight, dice);
    dice[0] = 6;
    final game = recorded
        .enterScore('a', Category.chance, 22)
        .strike('a', Category.fullHouse)
        .record('a', Category.kniffel, [1, 2, 3, 4, 5])
        .enterScore('a', Category.sixes, 0);

    expect(original.sheets['team']!.scores, isEmpty);
    expect(game.sheets['team']!.scores, {Category.largeStraight: 40});
    expect(game.sheets['a']!.scores, {
      Category.chance: 22,
      Category.fullHouse: 0,
      Category.kniffel: 0,
      Category.sixes: 0,
    });
    expect(game.events.map((event) => event.sequence), [1, 2, 3, 4, 5]);
    expect(game.events.map((event) => event.slotId), [
      'team',
      'a',
      'a',
      'a',
      'a',
    ]);
    expect(game.events.first.toJson()['dice'], [1, 2, 3, 4, 5]);
    expect(game.events.last.toJson()['type'], 'strike');
    expect(() => game.sheets.clear(), throwsUnsupportedError);
    expect(() => game.sheets['a']!.scores.clear(), throwsUnsupportedError);
    expect(() => game.events.clear(), throwsUnsupportedError);
  });

  test('rejects invalid slots, blocked categories and impossible scores', () {
    expect(() => Game([]), throwsArgumentError);
    expect(() => Game(['a', 'a']), throwsArgumentError);
    expect(() => Game([' ']), throwsArgumentError);
    final game = Game(['a']).strike('a', Category.ones);
    expect(() => game.strike('other', Category.ones), throwsArgumentError);
    expect(() => game.strike('a', Category.ones), throwsStateError);
    expect(() => game.enterScore('a', Category.sixes, 5), throwsArgumentError);
    expect(
      () => game.enterScore('a', Category.kniffel, 49),
      throwsArgumentError,
    );
    expect(
      () => game.enterScore('a', Category.chance, 31),
      throwsArgumentError,
    );
    expect(() => game.enterScore('a', Category.chance, 4), throwsArgumentError);
    expect(
      () => game.enterScore('a', Category.chance, -1),
      throwsArgumentError,
    );
    expect(
      () => game.record('a', Category.chance, [1, 2]),
      throwsArgumentError,
    );
    expect(game.events, hasLength(1));
  });

  test('fixed order limits previews and scores but allows any strike', () {
    final game = Game(['a', 'b'], rules: const RuleSet(fixedOrder: true));
    const dice = [1, 1, 2, 3, 4];
    expect(previewAll(game.sheets['a']!, dice), {Category.ones: 2});
    expect(() => game.record('a', Category.chance, dice), throwsStateError);
    expect(() => game.enterScore('a', Category.twos, 2), throwsStateError);
    final skipped = game.enterScore('a', Category.twos, 0);
    expect(skipped.sheets['a']!.scores, {Category.twos: 0});
    expect(previewAll(skipped.sheets['a']!, dice), {Category.ones: 2});
    final next = game.strike('a', Category.ones);
    expect(previewAll(next.sheets['a']!, dice), {Category.twos: 2});
    expect(previewAll(next.sheets['b']!, dice), {Category.ones: 2});
    expect(previewAll(next.undo().sheets['a']!, dice), {Category.ones: 2});
    expect(previewAll(next.undo().redo().sheets['a']!, dice), {
      Category.twos: 2,
    });
  });

  test('custom rules can disable both the repeat bonus and Joker', () {
    const dice = [2, 2, 2, 2, 2];
    final game = Game(
      ['a'],
      rules: const RuleSet(extraKniffelBonus: KniffelBonus.none, joker: false),
    ).record('a', Category.kniffel, dice);
    final preview = previewAll(game.sheets['a']!, dice);
    expect(preview[Category.fullHouse], 0);
    expect(preview[Category.largeStraight], 0);
    expect(preview[Category.ones], 0);
    expect(preview[Category.twos], 10);
    final next = game.record('a', Category.twos, dice).sheets['a']!;
    expect(next.extraKniffelBonus, 0);
    expect(next.total, 60);
  });

  for (final (option, points) in [
    (KniffelBonus.fifty, 50),
    (KniffelBonus.hundred, 100),
  ]) {
    test(
      'repeat Kniffel bonus of $points is attached to each rolled entry',
      () {
        final game = Game([
          'a',
        ], rules: RuleSet(extraKniffelBonus: option, joker: false));
        const dice = [6, 6, 6, 6, 6];
        final first = game.record('a', Category.kniffel, dice);
        expect(first.sheets['a']!.extraKniffelBonus, 0);
        final second = first.record('a', Category.sixes, dice);
        final third = second.record('a', Category.chance, dice);
        expect(third.sheets['a']!.extraKniffelBonus, 2 * points);
        expect(third.sheets['a']!.lowerSubtotal, 80);
        expect(third.sheets['a']!.total, 110 + 2 * points);
        expect(third.undo().sheets['a']!.extraKniffelBonus, points);
        expect(third.undo().redo().sheets['a']!.extraKniffelBonus, 2 * points);
        final manual = second.enterScore('a', Category.chance, 30);
        expect(manual.sheets['a']!.extraKniffelBonus, points);
        final struck = game.strike('a', Category.kniffel);
        expect(
          struck
              .record('a', Category.sixes, dice)
              .sheets['a']!
              .extraKniffelBonus,
          0,
        );
        final rolledZero = first.record('a', Category.fullHouse, dice);
        expect(rolledZero.sheets['a']!.scores[Category.fullHouse], 0);
        expect(rolledZero.sheets['a']!.extraKniffelBonus, points);
      },
    );
  }

  test('default Joker applies category maxima after a scored Kniffel', () {
    final game = Game(['a']);
    const dice = [2, 2, 2, 2, 2];
    expect(previewAll(game.sheets['a']!, dice)[Category.fullHouse], 0);
    final struck = game.strike('a', Category.kniffel);
    expect(previewAll(struck.sheets['a']!, dice)[Category.fullHouse], 0);
    final first = game.record('a', Category.kniffel, dice);
    expect(previewAll(first.sheets['a']!, dice), {
      Category.ones: 5,
      Category.twos: 10,
      Category.threes: 15,
      Category.fours: 20,
      Category.fives: 25,
      Category.sixes: 30,
      Category.threeOfAKind: 30,
      Category.fourOfAKind: 30,
      Category.fullHouse: 25,
      Category.smallStraight: 30,
      Category.largeStraight: 40,
      Category.chance: 30,
    });
    expect(
      previewAll(first.sheets['a']!, [1, 2, 3, 4, 4])[Category.fullHouse],
      0,
    );
    final joker = first.record('a', Category.largeStraight, dice).sheets['a']!;
    expect(joker.scores[Category.largeStraight], 40);
    expect(joker.extraKniffelBonus, 50);
  });

  test('fixed order, Joker and repeat bonus compose on the final cell', () {
    var game = Game(
      ['a'],
      rules: const RuleSet(
        fixedOrder: true,
        joker: true,
        extraKniffelBonus: KniffelBonus.hundred,
      ),
    );
    for (final category in Category.values.takeWhile(
      (c) => c != Category.kniffel,
    )) {
      game = game.strike('a', category);
    }
    game = game.record('a', Category.kniffel, [1, 1, 1, 1, 1]);
    expect(previewAll(game.sheets['a']!, [1, 1, 1, 1, 1]), {
      Category.chance: 30,
    });
    game = game.record('a', Category.chance, [1, 1, 1, 1, 1]);
    expect(game.isComplete, isTrue);
    expect(game.sheets['a']!.total, 180);
    expect(previewAll(game.sheets['a']!, [1, 1, 1, 1, 1]), isEmpty);
    expect(game.undo().isComplete, isFalse);
  });
}
