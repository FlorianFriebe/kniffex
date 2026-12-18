import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kniffex/main.dart';
import 'package:kniffex/src/design.dart';
import 'package:kniffex/src/dice.dart';
import 'package:kniffex/src/play_screen.dart';
import 'package:kniffex/src/session.dart';
import 'package:kniffex_engine/kniffex_engine.dart';

import 'support/memory_store.dart';

void main() {
  Future<SessionController> openGame(
    WidgetTester tester, {
    DiceMode mode = DiceMode.physical,
    Preferences preferences = const Preferences(
      juiceLevel: KniffexJuiceLevel.aus,
      haptics: false,
    ),
    int Function()? rollFace,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final session =
        SessionController(MemoryStore(), rollFace: rollFace ?? () => 1)
          ..updatePreferences(preferences)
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
    'Direkt-Eingabe zeigt 1-Tap-Buttons für feste Kategorien statt Zifferntastatur',
    (tester) async {
      final session = await openGame(tester, mode: DiceMode.app);
      await tester.longPress(field(Category.fullHouse));
      await tester.pumpAndSettle();

      expect(find.text('25 PUNKTE'), findsOneWidget);
      expect(find.text('Streichen (0)'), findsOneWidget);
      expect(find.byKey(const ValueKey('direct-fixed-score')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('direct-fixed-score')));
      await tester.pumpAndSettle();
      expect(
        session.evening!.game.sheets['p0']!.scores[Category.fullHouse],
        25,
      );
    },
  );

  testWidgets(
    'Zwei Spieler anlegen und eine Runde ohne Voraussetzungen starten',
    (tester) async {
      final session = SessionController(MemoryStore())
        ..updatePreferences(
          const Preferences(juiceLevel: KniffexJuiceLevel.aus, haptics: false),
        );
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

  testWidgets('Theme-Wechsel in Einstellungen aktualisiert Tokens live', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final session = SessionController(MemoryStore())
      ..updatePreferences(const Preferences(haptics: false));
    addTearDown(session.dispose);

    await tester.pumpWidget(KniffexApp(session: session));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Einstellungen'));
    await tester.pumpAndSettle();

    // Standard (Hell-System): Papier
    BuildContext ctx = tester.element(find.text('Einstellungen'));
    expect(ctx.kxColors.tableTheme, KniffexTableTheme.papier);
    expect(ctx.kxColors.background, KniffexColors.papier.background);

    // Wechsel zu Filz-Grün
    await tester.tap(find.byKey(const ValueKey('theme-filzGruen')));
    await tester.pumpAndSettle();
    ctx = tester.element(find.text('Einstellungen'));
    expect(ctx.kxColors.tableTheme, KniffexTableTheme.filzGruen);
    expect(ctx.kxColors.background, KniffexColors.filzGruen.background);
    expect(ctx.kxDice.skin, KniffexDiceSkin.messing);
    expect(session.preferences.followSystemTheme, isFalse);

    // Wechsel zu Nacht-Neon
    await tester.tap(find.byKey(const ValueKey('theme-nachtNeon')));
    await tester.pumpAndSettle();
    ctx = tester.element(find.text('Einstellungen'));
    expect(ctx.kxColors.tableTheme, KniffexTableTheme.nachtNeon);
    expect(ctx.kxDice.skin, KniffexDiceSkin.phosphor);

    // Wechsel zu Wirtshaus-Holz (Hybrid-Theme)
    await tester.tap(find.byKey(const ValueKey('theme-wirtshausHolz')));
    await tester.pumpAndSettle();
    ctx = tester.element(find.text('Einstellungen'));
    expect(ctx.kxColors.tableTheme, KniffexTableTheme.wirtshausHolz);
    expect(ctx.kxColors.surface, KniffexColors.wirtshausHolz.surface);
    expect(ctx.kxDice.skin, KniffexDiceSkin.eiche);

    // Wechsel zu Schiefer-Kontrast + expliziter Würfel-Skin
    await tester.tap(find.byKey(const ValueKey('theme-schieferKontrast')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('skin-phosphor')));
    await tester.pumpAndSettle();
    ctx = tester.element(find.text('Einstellungen'));
    expect(ctx.kxColors.tableTheme, KniffexTableTheme.schieferKontrast);
    expect(ctx.kxDice.skin, KniffexDiceSkin.phosphor);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Punkte-Vorschau ein- und ausblendbar, Bonus-Fortschritt sichtbar',
    (tester) async {
      final session = await openGame(
        tester,
        mode: DiceMode.app,
        preferences: const Preferences(
          juiceLevel: KniffexJuiceLevel.aus,
          haptics: false,
          showPreview: true,
          autoAdvance: false,
        ),
        rollFace: () => 6,
      );

      // Bonus-Fortschritt initial 0/63
      expect(find.byKey(const ValueKey('bonus-progress')), findsOneWidget);
      expect(find.text('0/63'), findsOneWidget);

      // Nach Wurf (5×6) erscheinen Vorschau-Werte im Block
      await tester.tap(find.byKey(const ValueKey('roll')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('preview-sixes')), findsOneWidget);
      expect(find.byKey(const ValueKey('preview-kniffel')), findsOneWidget);

      // Vorschau ausschalten über Block-Header
      await tester.tap(find.byKey(const ValueKey('preview-toggle')));
      await tester.pumpAndSettle();
      expect(session.preferences.showPreview, isFalse);
      expect(find.byKey(const ValueKey('preview-sixes')), findsNothing);
      expect(find.byKey(const ValueKey('preview-kniffel')), findsNothing);

      // Wieder einschalten
      await tester.tap(find.byKey(const ValueKey('preview-toggle')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('preview-sixes')), findsOneWidget);

      // Sechser (30) eintragen -> Bonus-Fortschritt 30/63
      await tester.tap(field(Category.sixes));
      await tester.pumpAndSettle();
      expect(find.text('30/63'), findsOneWidget);

      // Restliche obere Punkte >= 63 direkt eintragen -> Bonus erreicht (✓)
      session.enterScore(Category.fives, 25);
      session.enterScore(Category.fours, 8);
      await tester.pumpAndSettle();
      expect(find.text('✓'), findsOneWidget);
    },
  );

  testWidgets('Würfel halten ändert nur Farbe ohne Schloss-Symbol', (
    tester,
  ) async {
    final session = await openGame(
      tester,
      mode: DiceMode.app,
      preferences: const Preferences(
        juiceLevel: KniffexJuiceLevel.voll,
        haptics: false,
      ),
      rollFace: () => 5,
    );

    await tester.tap(find.byKey(const ValueKey('roll')));
    await tester.pumpAndSettle();

    // Ersten Würfel halten
    await tester.tap(find.byKey(const ValueKey('die-0')));
    await tester.pumpAndSettle();

    expect(session.evening!.turn.held, {0});
    final dieWidget = tester.widget<DieFace>(
      find.descendant(
        of: find.byKey(const ValueKey('die-0')),
        matching: find.byType(DieFace),
      ),
    );
    expect(dieWidget.held, isTrue);

    // Kein Schloss-Symbol irgendwo im Baum!
    expect(find.byIcon(Icons.lock), findsNothing);
    expect(find.byIcon(Icons.lock_outline), findsNothing);
    expect(find.byIcon(Icons.lock_rounded), findsNothing);
  });

  testWidgets(
    'Juice und Bewegung sind bei Reduce Motion und MediaQuery.disableAnimations aus',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Fall 1: MediaQuery.disableAnimations = true übersteuert JuiceLevel.voll
      final session = SessionController(MemoryStore(), rollFace: () => 6)
        ..updatePreferences(
          const Preferences(
            juiceLevel: KniffexJuiceLevel.voll,
            reduceMotion: false,
            haptics: false,
          ),
        )
        ..start(
          players: const [Participant('Anna'), Participant('Ben')],
          diceMode: DiceMode.app,
          gameCount: 1,
          rules: RulePreset.official,
        );
      addTearDown(session.dispose);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            disableAnimations: true,
          ),
          child: KniffexApp(session: session),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('WEITERSPIELEN'));
      await tester.pumpAndSettle();

      var ctx = tester.element(find.byType(PlayScreen));
      expect(ctx.kxMotion.reduceMotion, isTrue);
      expect(ctx.kxMotion.allowMotion, isFalse);
      expect(ctx.kxMotion.allowParticles, isFalse);
      expect(ctx.kxMotion.allowScreenShake, isFalse);
      expect(ctx.kxMotion.juiceLevel, KniffexJuiceLevel.aus);

      // Würfeln + Halten funktioniert sofort ohne laufende Animationen
      await tester.tap(find.byKey(const ValueKey('roll')));
      await tester.pump();
      expect(session.evening!.turn.faces, [6, 6, 6, 6, 6]);
      await tester.tap(find.byKey(const ValueKey('die-0')));
      await tester.pump();
      expect(session.evening!.turn.held, {0});

      // Fall 2: In-App-Schalter reduceMotion = true bei normaler MediaQuery
      session.updatePreferences(
        session.preferences.copyWith(reduceMotion: true),
      );
      await tester.pumpWidget(KniffexApp(session: session));
      await tester.pumpAndSettle();
      await tester.tap(find.text('WEITERSPIELEN'));
      await tester.pumpAndSettle();

      ctx = tester.element(find.byType(PlayScreen));
      expect(ctx.kxMotion.reduceMotion, isTrue);
      expect(ctx.kxMotion.allowMotion, isFalse);
      expect(ctx.kxMotion.allowParticles, isFalse);
      expect(ctx.kxMotion.juiceLevel, KniffexJuiceLevel.aus);
      expect(tester.takeException(), isNull);
    },
  );
}
