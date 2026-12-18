import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kniffex/src/session.dart';
import 'package:kniffex/theme/kniffex_theme_enums.dart';
import 'package:kniffex_engine/kniffex_engine.dart';

import 'support/memory_store.dart';

const players = [Participant('Anna'), Participant('Nord', team: true)];

void main() {
  SessionController start(
    MemoryStore store, {
    DiceMode mode = DiceMode.app,
    int gameCount = 1,
    int Function()? rollFace,
    bool autoAdvance = true,
  }) {
    final session = SessionController(store, rollFace: rollFace)
      ..updatePreferences(Preferences(haptics: false, autoAdvance: autoAdvance))
      ..start(
        players: players,
        diceMode: mode,
        gameCount: gameCount,
        rules: RulePreset.championship,
      );
    addTearDown(session.dispose);
    return session;
  }

  test('Gehaltene Würfel bleiben liegen und drei Würfe sind das Maximum', () {
    var face = 1;
    final session = start(MemoryStore(), rollFace: () => face);
    expect(session.roll(), isTrue);
    session.toggleHeld(0);
    face = 2;
    expect(session.roll(), isTrue);
    face = 3;
    expect(session.roll(), isTrue);
    expect(session.roll(), isFalse);
    expect(session.evening!.turn.faces, [1, 3, 3, 3, 3]);
    expect(session.evening!.turn.held, {0});
  });

  test('Echte Würfel sind pro Spieler begrenzt und können entfernt werden', () {
    final session = start(
      MemoryStore(),
      mode: DiceMode.physical,
      autoAdvance: false,
    );
    for (final face in [3, 3, 3, 4, 5, 6]) {
      session.addFace(face);
    }
    session.removeFace(3);
    expect(session.pick(Category.threes), PickResult.noDice);
    session.addFace(3);
    session.selectRelative(1);
    expect(session.evening!.turn.faces, isEmpty);
    session.selectRelative(-1);
    expect(session.pick(Category.threes), PickResult.saved);
    expect(session.evening!.selected, 0);
    expect(session.evening!.sheet.scores[Category.threes], 12);
  });

  test('Meisterschaft nutzt Engine-Vorschau und Bonus auch beim Streichen', () {
    final session = start(MemoryStore(), rollFace: () => 4, autoAdvance: false);
    session.roll();
    expect(session.pick(Category.kniffel), PickResult.saved);
    expect(session.lastScoreFeedback?.isFiveOfAKind, isTrue);
    session.roll();
    expect(session.pick(Category.fullHouse), PickResult.mismatch);
    expect(
      session.pick(Category.fullHouse, confirmStrike: true),
      PickResult.saved,
    );
    expect(session.evening!.sheet.extraKniffelBonus, 50);
    expect(session.lastScoreFeedback?.isFiveOfAKind, isTrue);
    session.undo();
    expect(session.evening!.sheet.extraKniffelBonus, 0);
    expect(session.pick(Category.chance), PickResult.saved);
    expect(session.evening!.sheet.scores[Category.chance], 20);
  });

  test(
    'Neustart lädt V2-Einstellungen, Ereignisse und den laufenden Wurf',
    () async {
      final store = MemoryStore();
      final session = start(store, gameCount: 3, rollFace: () => 5);
      session.updatePreferences(
        session.preferences.copyWith(
          tableTheme: KniffexTableTheme.nachtNeon,
          followSystemTheme: false,
          diceSkin: KniffexDiceSkin.phosphor,
          juiceLevel: KniffexJuiceLevel.dezent,
          soundPack: KniffexSoundPack.arcade8Bit,
          showPreview: false,
          largeNumbers: true,
          leftHanded: true,
        ),
      );
      session.roll();
      session.toggleHeld(1);
      session.pick(Category.fives);
      session.roll();
      session.toggleHeld(3);
      await session.saved;

      final restored = SessionController(store);
      addTearDown(restored.dispose);
      await restored.load();
      final evening = restored.evening!;
      expect(restored.preferences.tableTheme, KniffexTableTheme.nachtNeon);
      expect(restored.preferences.followSystemTheme, isFalse);
      expect(restored.preferences.diceSkin, KniffexDiceSkin.phosphor);
      expect(restored.preferences.juiceLevel, KniffexJuiceLevel.dezent);
      expect(restored.preferences.soundPack, KniffexSoundPack.arcade8Bit);
      expect(restored.preferences.showPreview, isFalse);
      expect(restored.preferences.largeNumbers, isTrue);
      expect(restored.preferences.leftHanded, isTrue);
      expect(evening.gameCount, 3);
      expect(evening.players.last.team, isTrue);
      expect(evening.game.rules.preset, RulePreset.championship);
      expect(evening.game.sheets['p0']!.scores[Category.fives], 25);
      expect(evening.selected, 1);
      expect(evening.turn.faces, [5, 5, 5, 5, 5]);
      expect(evening.turn.held, {3});
      restored.undo();
      expect(evening.selected, 0);
      expect(evening.turn.held, {1});
      expect(evening.sheet.scores, isEmpty);
      restored.selectRelative(1);
      expect(evening.turn.held, {3});
      await restored.saved;
    },
  );

  test('Abwärtskompatibles Laden von V0.1-Einstellungen', () async {
    final store = MemoryStore()
      ..data = jsonEncode({
        'preferences': {
          'theme': 'dark',
          'effects': false,
          'reduceMotion': true,
          'haptics': false,
          'sound': false,
          'autoAdvance': true,
          'keepAwake': false,
          'defaultRules': 'official',
        },
        'evening': null,
        'history': <Object>[],
      });
    final restored = SessionController(store);
    addTearDown(restored.dispose);
    await restored.load();
    expect(restored.preferences.tableTheme, KniffexTableTheme.filzGruen);
    expect(restored.preferences.followSystemTheme, isFalse);
    expect(restored.preferences.juiceLevel, KniffexJuiceLevel.aus);
    expect(restored.preferences.soundPack, KniffexSoundPack.aus);
    expect(restored.preferences.reduceMotion, isTrue);
    expect(
      const Preferences().resolveTableTheme(Brightness.light),
      KniffexTableTheme.papier,
    );
    expect(
      const Preferences().resolveTableTheme(Brightness.dark),
      KniffexTableTheme.filzGruen,
    );
  });

  test(
    'Spielende lässt sich rückgängig machen und der letzte Abschluss wird archiviert',
    () async {
      final store = MemoryStore();
      final session = start(store, gameCount: 2);
      void playGame() {
        for (final category in Category.values) {
          for (final _ in players) {
            expect(
              session.enterScore(
                category,
                category == Category.kniffel ? category.maxScore : 0,
              ),
              isTrue,
            );
          }
        }
      }

      expect(session.enterScore(Category.kniffel, 48), isFalse);
      playGame();
      expect(session.evening!.game.isComplete, isTrue);
      session.undo();
      expect(session.evening!.game.isComplete, isFalse);
      session.enterScore(Category.chance, 0);
      session.nextGame();
      expect(session.evening!.gameIndex, 1);
      expect(session.evening!.game.canUndo, isFalse);
      playGame();
      expect(session.finish().standings, {'p0': 100, 'p1': 100});
      expect(session.evening, isNull);
      await session.saved;

      final restored = SessionController(store);
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.evening, isNull);
      expect(restored.history.single.completedGames, 2);
      expect(restored.history.single.standings, {'p0': 100, 'p1': 100});
    },
  );
}
