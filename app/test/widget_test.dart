import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kniffex/main.dart';
import 'package:kniffex/src/session.dart';
import 'package:kniffex_engine/kniffex_engine.dart';

import 'support/memory_store.dart';

void main() {
  Future<SessionController> openGame(
    WidgetTester tester, {
    DiceMode mode = DiceMode.physical,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final session = SessionController(MemoryStore(), rollFace: () => 1)
      ..updatePreferences(const Preferences(effects: false, haptics: false))
      ..start(
        players: const [Participant('Anna'), Participant('Ben')],
        diceMode: mode,
        gameCount: 2,
        rules: RulePreset.official,
      );
    addTearDown(session.dispose);
    await tester.pumpWidget(KniffexApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('WEITERSPIELEN'));
    await tester.pumpAndSettle();
    return session;
  }

  Finder field(Category category) =>
      find.byKey(ValueKey('field-${category.name}'));

  Future<void> tapByLabel(WidgetTester tester, String label) async {
    await tester.tap(find.bySemanticsLabel(label));
    await tester.pumpAndSettle();
  }

  testWidgets('Augen eingeben, Feld werten und Spieler wechseln', (
    tester,
  ) async {
    final session = await openGame(tester);
    for (final face in [1, 1, 2, 3, 5]) {
      await tapByLabel(tester, '$face Augen hinzufügen');
    }
    await tester.tap(field(Category.ones));
    await tester.pumpAndSettle();

    expect(session.evening!.game.sheets['p0']!.scores[Category.ones], 2);
    expect(session.evening!.selected, 1);
    expect(find.text('Ben'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Ein unpassendes Feld warnt und wird beim zweiten Tipp gestrichen',
    (tester) async {
      final session = await openGame(tester, mode: DiceMode.app);
      await tester.tap(find.byKey(const ValueKey('roll')));
      await tester.pumpAndSettle();

      await tester.tap(field(Category.twos));
      await tester.pump();
      expect(
        find.text('Zweier passt nicht · nochmal tippen = streichen'),
        findsOneWidget,
      );
      expect(session.evening!.sheet.scores, isEmpty);

      await tester.tap(field(Category.twos));
      await tester.pumpAndSettle();
      expect(session.evening!.game.sheets['p0']!.scores[Category.twos], 0);
      expect(session.evening!.game.events.last.toJson()['type'], 'strike');
    },
  );

  testWidgets('Rückgängig stellt Eintrag, Spieler und Würfel zurück', (
    tester,
  ) async {
    final session = await openGame(tester, mode: DiceMode.app);
    await tester.tap(find.byKey(const ValueKey('roll')));
    await tester.pumpAndSettle();
    await tester.tap(field(Category.ones));
    await tester.pumpAndSettle();

    await tapByLabel(tester, 'Letzten Eintrag rückgängig machen');

    expect(session.evening!.selected, 0);
    expect(session.evening!.sheet.scores, isEmpty);
    expect(session.evening!.turn.faces, [1, 1, 1, 1, 1]);
    expect(find.text('Anna'), findsOneWidget);
    expect(field(Category.ones), findsOneWidget);
  });

  testWidgets('Langes Drücken öffnet das Zahlenfeld und prüft die Punktzahl', (
    tester,
  ) async {
    final session = await openGame(tester, mode: DiceMode.app);
    await tester.longPress(field(Category.twos));
    await tester.pumpAndSettle();
    expect(find.text('DIREKT EINTRAGEN'), findsOneWidget);

    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Diese Punktzahl passt nicht zu Zweier.'), findsOneWidget);

    await tapByLabel(tester, 'Ziffer löschen');
    await tester.tap(find.text('4'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(session.evening!.game.sheets['p0']!.scores[Category.twos], 4);
  });

  testWidgets(
    'Zwei Spieler anlegen und eine Runde ohne Voraussetzungen starten',
    (tester) async {
      final session = SessionController(MemoryStore())
        ..updatePreferences(const Preferences(effects: false, haptics: false));
      addTearDown(session.dispose);
      tester.view.physicalSize = const Size(320, 680);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(KniffexApp(session: session));
      await tester.pumpAndSettle();
      await tester.tap(find.text('NEUE RUNDE'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('RUNDE STARTEN'));
      await tester.pumpAndSettle();

      expect(session.evening!.players.map((player) => player.name), [
        'Spieler 1',
        'Spieler 2',
      ]);
      expect(find.byKey(const ValueKey('roll')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
