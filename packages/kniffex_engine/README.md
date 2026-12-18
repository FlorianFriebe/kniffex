# Kniffex engine

Pure Dart scoring and history for a five-dice Kniffel scorecard. Each player or
team has a stable slot ID. The app supplies the dice and decides whose turn to
record.

```dart
import 'dart:convert';

import 'package:kniffex_engine/kniffex_engine.dart';

var game = Game(['alice', 'team-blue']);
const dice = [2, 2, 2, 5, 5];

final fullHouse = scoreFor(Category.fullHouse, dice); // 25
final preview = previewAll(game.sheets['alice']!, dice);
game = game.record('alice', Category.fullHouse, dice);
game = game.enterScore('team-blue', Category.chance, 21);
game = game.strike('alice', Category.kniffel);
game = game.undo().redo();

final saved = jsonEncode(game);
final restored = Game.fromJson(jsonDecode(saved) as Map<String, Object?>);
final standings = Round([restored]).standings;
```

`previewAll` returns the category score for each available cell, including
zeroes. A filled zero is distinct from an absent cell. `PlayerSheet` exposes
upper and lower subtotals, both bonuses, and the total. `bonusProgress` compares
filled upper cells to three matching dice each. Four threes contribute +3 and
striking threes contributes −9. `Round.standings` sums completed games by slot
ID and orders them by descending score.

Each action returns a new game with a JSON event containing its sequence number
and slot ID. Undo and redo refer to earlier entries by sequence number and
operate across all slots in order of entry. A new entry clears the redo stack.
`Game.fromJson` rebuilds the scorecards and undo/redo history from the log.
Use `GameEvent.fromJson` and `game.apply(event)` to replay individual events.

## Rules

Upper cells sum their matching faces and award a 35-point bonus at 63. Three
and four of a kind sum all dice when enough match. Full house (3+2) scores 25,
small and large straights score 30 and 40, Kniffel scores 50, and Chance sums
all dice. The app will label `Category.kniffel` **Fünferpasch**.

A repeat Kniffel is a roll of five matching dice after the Kniffel cell already
holds 50. Both named presets award 50 bonus points for each repeat.

- `RuleSet.official` is the default (`const RuleSet()`). The Joker scores the
  maximum in any free cell regardless of the faces rolled.
- `RuleSet.championship` follows the Meisterschaftsregel. The Joker scores the
  dice sum in the matching upper cell, Dreierpasch, Viererpasch, or Chance.
  Five fours score 20 in any of those fitting cells. If they are all filled,
  the player must strike a free cell.

Both presets follow [Schmidt Spiele's rules](https://www.schmidtspiele.de/files/Produkte/4/49030%20-%20Kniffel/49030_Kniffel_DE.pdf).

The app allows a player to strike any free cell in all presets, including when
the roll could score. Pass `dice` to `Game.strike` when the roll is known so the
engine can award any repeat bonus. A championship Joker shows zero for
non-fitting free cells in `previewAll` because those cells can only be struck.

Use `RuleSet.custom(...)` to configure the house rules independently.

- `extraKniffelBonus` selects 0, 50, or 100 points per repeat Kniffel.
- `jokerMode` selects normal scoring, the maximum-score Joker, or the fitting
  Joker.
- `fixedOrder` limits scoring entries to the next open cell from Ones through
  Chance. Players can still strike any free cell.
- `allowKniffelAsFullHouse` lets five of a kind score 25 in Full House under
  normal category scoring, including on the first Kniffel roll.

Saved games include the preset and Joker mode. The engine honors explicitly
saved legacy options, including the old `joker` flag, and uses official
defaults for omitted options.

Run `dart pub get`, `dart test`, and `dart analyze --fatal-infos` from this
package directory.
