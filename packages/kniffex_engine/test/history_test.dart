import 'dart:convert';

import 'package:kniffex_engine/kniffex_engine.dart';
import 'package:test/test.dart';

void main() {
  test('undo and redo operate across slots in entry order', () {
    final original = Game(['a', 'b']);
    expect(original.canUndo, isFalse);
    expect(original.canRedo, isFalse);
    expect(original.undo, throwsStateError);
    expect(original.redo, throwsStateError);

    final rolled = original.record('a', Category.twos, [2, 2, 3, 5, 6]);
    final struck = rolled.strike('b', Category.kniffel);
    final undone = struck.undo().undo();
    expect(undone.sheets['a']!.scores, isEmpty);
    expect(undone.sheets['b']!.scores, isEmpty);
    expect(undone.canUndo, isFalse);
    expect(undone.canRedo, isTrue);
    expect(undone.events[2].toJson(), {
      'sequence': 3,
      'slotId': 'b',
      'type': 'undo',
      'targetSequence': 2,
    });

    final redone = undone.redo();
    expect(redone.sheets['a']!.scores, {Category.twos: 4});
    expect(redone.events.last.toJson(), {
      'sequence': 5,
      'slotId': 'a',
      'type': 'redo',
      'targetSequence': 1,
    });
    final restored = redone.redo();
    expect(restored.sheets['b']!.scores, {Category.kniffel: 0});
    expect(restored.canRedo, isFalse);

    final changed = redone.enterScore('b', Category.kniffel, 50);
    expect(changed.sheets['b']!.scores[Category.kniffel], 50);
    expect(changed.canRedo, isFalse);
    expect(changed.undo().redo().sheets['b']!.scores[Category.kniffel], 50);
    expect(changed.events.map((event) => event.sequence), [1, 2, 3, 4, 5, 6]);
  });

  test('game and individual events survive JSON round trips and replay', () {
    final game =
        Game(
              ['a', 'team'],
              rules: const RuleSet(
                extraKniffelBonus: KniffelBonus.fifty,
                joker: true,
                allowKniffelAsFullHouse: true,
              ),
            )
            .enterScore('a', Category.kniffel, 50)
            .record('a', Category.smallStraight, [2, 2, 2, 2, 2])
            .strike('team', Category.kniffel)
            .undo()
            .redo()
            .undo();
    final decoded = Game.fromJson(
      jsonDecode(jsonEncode(game)) as Map<String, Object?>,
    );
    expect(decoded.toJson(), game.toJson());
    expect(decoded.sheets['team']!.scores, isEmpty);
    expect(decoded.sheets['a']!.scores, {
      Category.kniffel: 50,
      Category.smallStraight: 30,
    });
    expect(decoded.sheets['a']!.extraKniffelBonus, 50);
    expect(decoded.canRedo, isTrue);
    expect(decoded.redo().sheets['team']!.scores[Category.kniffel], 0);

    final firstEvent = GameEvent.fromJson(
      jsonDecode(jsonEncode(game.events.first)) as Map<String, Object?>,
    );
    final fresh = Game(['a', 'team'], rules: game.rules).apply(firstEvent);
    final replayed = game.events
        .skip(1)
        .fold(fresh, (g, event) => g.apply(event));
    expect(replayed.toJson(), game.toJson());
  });

  test('event payloads are defensively copied and malformed JSON fails', () {
    final dice = [1, 2, 3, 4, 5];
    final roll = {
      'sequence': 1,
      'slotId': 'a',
      'type': 'roll',
      'category': 'chance',
      'dice': dice,
    };
    final event = GameEvent.fromJson(roll);
    dice[0] = 6;
    expect(Game(['a']).apply(event).sheets['a']!.total, 15);
    for (final invalid in [
      {...roll, 'sequence': 0},
      {...roll, 'slotId': ' '},
      {...roll, 'category': 'unknown'},
      {
        ...roll,
        'dice': [1, 2, 3, 4, '5'],
      },
      {
        ...roll,
        'dice': [1, 2, 3, 4, 7],
      },
      {
        ...roll,
        'type': 'strike',
        'dice': [1, 2, 3, 4, 7],
      },
      {...roll, 'type': 'unknown'},
      {'sequence': 1, 'slotId': 'a', 'type': 'undo', 'targetSequence': 0},
    ]) {
      expect(() => GameEvent.fromJson(invalid), throwsFormatException);
    }
    expect(
      () => Game.fromJson({
        'slots': ['a'],
        'rules': {},
        'events': [false],
      }),
      throwsFormatException,
    );
    expect(
      () => Game.fromJson({
        'slots': ['a'],
        'rules': {'joker': 'yes'},
        'events': [],
      }),
      throwsFormatException,
    );
  });

  test(
    'apply rejects missing or duplicate events and mismatched undo targets',
    () {
      final original = Game(['a', 'b']);
      final scored = original.strike('a', Category.chance);
      final undo = scored.undo().events.last;
      expect(() => original.apply(undo), throwsStateError);
      expect(() => scored.apply(scored.events.single), throwsStateError);
      final wrongSlot = GameEvent.fromJson({...undo.toJson(), 'slotId': 'b'});
      expect(() => scored.apply(wrongSlot), throwsStateError);
      final wrongTarget = GameEvent.fromJson({
        ...undo.toJson(),
        'targetSequence': 2,
      });
      expect(() => scored.apply(wrongTarget), throwsStateError);
      final unknownSlot = GameEvent.fromJson({
        ...scored.events.single.toJson(),
        'slotId': 'unknown',
      });
      expect(() => original.apply(unknownSlot), throwsArgumentError);
      expect(scored.apply(undo).sheets['a']!.scores, isEmpty);
    },
  );

  test(
    'round retains history and ranks completed totals by stable slot ID',
    () {
      final first = _finish(
        Game(['team', 'a', 'b'])
            .enterScore('team', Category.chance, 25)
            .enterScore('a', Category.chance, 20)
            .enterScore('b', Category.chance, 15),
      );
      final partial = _finish(
        Game(['a', 'b'])
            .enterScore('a', Category.chance, 20)
            .enterScore('b', Category.chance, 25),
      ).undo();
      final games = [first, partial];
      final round = Round(games);
      games.clear();
      expect(first.isComplete, isTrue);
      expect(partial.isComplete, isFalse);
      expect(round.games, [first, partial]);
      expect(round.standings, {'team': 25, 'a': 20, 'b': 15});
      final finalRound = Round([first, partial.redo()]);
      expect(finalRound.standings, {'a': 40, 'b': 40, 'team': 25});
      expect(finalRound.standings.keys, ['a', 'b', 'team']);
      expect(() => round.games.clear(), throwsUnsupportedError);
      expect(() => round.standings.clear(), throwsUnsupportedError);
      expect(Round().standings, isEmpty);
    },
  );
}

Game _finish(Game game) {
  for (final slot in game.sheets.keys.toList()) {
    for (final category in Category.values) {
      if (!game.sheets[slot]!.scores.containsKey(category)) {
        game = game.strike(slot, category);
      }
    }
  }
  return game;
}
