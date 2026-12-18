import 'dart:convert';

import 'package:kniffex_engine/kniffex_engine.dart';
import 'package:test/test.dart';

void main() {
  const fours = [4, 4, 4, 4, 4];
  const fittingCells = {
    Category.fours,
    Category.threeOfAKind,
    Category.fourOfAKind,
    Category.chance,
  };

  test('the default RuleSet is the official preset', () {
    expect(const RuleSet(), same(RuleSet.official));
    expect(Game(['a']).rules, RuleSet.official);
    expect(RuleSet.official.extraKniffelBonus, KniffelBonus.fifty);
    expect(RuleSet.official.jokerMode, JokerMode.anyCellMaxScore);
    expect(RuleSet.official.preset, RulePreset.official);
  });

  test('championship scores five fours only in the four fitting cells', () {
    final first = Game([
      'a',
    ], rules: RuleSet.championship).record('a', Category.kniffel, fours);
    expect(first.sheets['a']!.extraKniffelBonus, 0);
    expect(previewAll(first.sheets['a']!, fours), {
      for (final category in Category.values)
        if (category != Category.kniffel)
          category: fittingCells.contains(category) ? 20 : 0,
    });
    for (final category in fittingCells) {
      final sheet = first.record('a', category, fours).sheets['a']!;
      expect(sheet.scores[category], 20);
      expect(sheet.extraKniffelBonus, 50);
      expect(sheet.total, 120);
    }
    final third = first
        .record('a', Category.fours, fours)
        .record('a', Category.chance, fours);
    expect(third.sheets['a']!.extraKniffelBonus, 100);
    expect(third.undo().sheets['a']!.extraKniffelBonus, 50);
    expect(third.undo().redo().sheets['a']!.extraKniffelBonus, 100);
  });

  test('championship requires a strike when fitting cells are filled', () {
    var game = Game([
      'a',
    ], rules: RuleSet.championship).record('a', Category.kniffel, fours);
    for (final category in fittingCells) {
      game = game.strike('a', category);
    }
    final preview = previewAll(game.sheets['a']!, fours);
    expect(preview, isNotEmpty);
    expect(preview.values, everyElement(0));
    final rolled = game.record('a', Category.smallStraight, fours);
    expect(rolled.sheets['a']!.scores[Category.smallStraight], 0);
    expect(rolled.sheets['a']!.extraKniffelBonus, 50);

    final struck = game.strike('a', Category.fullHouse, dice: fours);
    expect(struck.sheets['a']!.scores[Category.fullHouse], 0);
    expect(struck.sheets['a']!.extraKniffelBonus, 50);
    expect(struck.events.last.toJson()['type'], 'strike');
    final restored = Game.fromJson(
      jsonDecode(jsonEncode(struck)) as Map<String, Object?>,
    );
    expect(restored.sheets['a']!.scores, struck.sheets['a']!.scores);
    expect(restored.sheets['a']!.extraKniffelBonus, 50);
  });

  test('both presets allow strikes even when the roll could score', () {
    for (final rules in [RuleSet.official, RuleSet.championship]) {
      final game = Game([
        'a',
      ], rules: rules).record('a', Category.kniffel, fours);
      final noDice = game.strike('a', Category.fours).sheets['a']!;
      expect(noDice.scores[Category.fours], 0);
      expect(noDice.extraKniffelBonus, 0);
      final withDice = game
          .strike('a', Category.fours, dice: fours)
          .sheets['a']!;
      expect(withDice.scores[Category.fours], 0);
      expect(withDice.extraKniffelBonus, 50);
    }
  });

  test(
    'custom fitting Joker still lets a first Kniffel score as Full House',
    () {
      const rules = RuleSet.custom(
        jokerMode: JokerMode.fittingCellRealValue,
        allowKniffelAsFullHouse: true,
      );
      expect(scoreFor(Category.fullHouse, fours, rules: rules), 25);
      final game = Game([
        'a',
      ], rules: rules).record('a', Category.kniffel, fours);
      expect(previewAll(game.sheets['a']!, fours)[Category.fullHouse], 0);
    },
  );

  test('preset and Joker mode survive rule JSON round trips', () {
    const custom = RuleSet.custom(
      extraKniffelBonus: KniffelBonus.hundred,
      jokerMode: JokerMode.none,
      fixedOrder: true,
      allowKniffelAsFullHouse: true,
    );
    for (final (rules, preset, mode) in const [
      (RuleSet.official, 'official', 'anyCellMaxScore'),
      (RuleSet.championship, 'championship', 'fittingCellRealValue'),
      (custom, 'custom', 'none'),
      (RuleSet.custom(), 'custom', 'anyCellMaxScore'),
    ]) {
      final json = rules.toJson();
      expect(json['preset'], preset);
      expect(json['jokerMode'], mode);
      expect(RuleSet.fromJson(json).toJson(), json);
    }
    expect(RuleSet.fromJson({}).toJson(), RuleSet.official.toJson());
    expect(
      RuleSet.fromJson({'preset': 'championship'}).toJson(),
      RuleSet.championship.toJson(),
    );
  });

  test('legacy JSON preserves explicit rules when replaying a game', () {
    final game = Game.fromJson({
      'slots': ['a'],
      'rules': {
        'extraKniffelBonus': 'none',
        'joker': false,
        'fixedOrder': false,
        'allowKniffelAsFullHouse': false,
      },
      'events': [
        {
          'sequence': 1,
          'slotId': 'a',
          'type': 'roll',
          'category': 'kniffel',
          'dice': fours,
        },
        {
          'sequence': 2,
          'slotId': 'a',
          'type': 'roll',
          'category': 'chance',
          'dice': fours,
        },
      ],
    });
    expect(game.rules.preset, RulePreset.custom);
    expect(game.rules.jokerMode, JokerMode.none);
    expect(game.sheets['a']!.total, 70);
    final legacyJoker = RuleSet.fromJson({
      'joker': true,
      'extraKniffelBonus': 'hundred',
    });
    expect(legacyJoker.jokerMode, JokerMode.anyCellMaxScore);
    expect(legacyJoker.extraKniffelBonus, KniffelBonus.hundred);
  });
}
