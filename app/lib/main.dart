import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'src/design.dart';
import 'src/lobby.dart';
import 'src/session.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final session = SessionController(LocalSessionStore());
  runApp(KniffexApp(session: session, load: session.load));
}

class KniffexApp extends StatefulWidget {
  const KniffexApp({super.key, required this.session, this.load});
  final SessionController session;
  final Future<void> Function()? load;

  @override
  State<KniffexApp> createState() => _KniffexAppState();
}

class _KniffexAppState extends State<KniffexApp> with WidgetsBindingObserver {
  late Future<void> _loaded;
  bool _awake = false;
  final _light = KniffexDesign.theme(Brightness.light);
  final _dark = KniffexDesign.theme(Brightness.dark);
  SessionController get session => widget.session;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    session.addListener(_syncWakelock);
    _load();
  }

  void _load() {
    _loaded = (widget.load?.call() ?? Future<void>.value()).then((_) {
      if (mounted) _syncWakelock();
    });
  }

  void _syncWakelock({bool force = false}) {
    final awake = session.preferences.keepAwake;
    if (awake == _awake && !force) return;
    _awake = awake;
    unawaited(_toggleWakelock(awake));
  }

  Future<void> _toggleWakelock(bool enabled) async {
    try {
      await WakelockPlus.toggle(enable: enabled);
    } catch (error) {
      debugPrint('Bildschirm-Einstellung fehlgeschlagen: $error');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _awake) {
      _syncWakelock(force: true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    session.removeListener(_syncWakelock);
    if (_awake) unawaited(_toggleWakelock(false));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) => MaterialApp(
      title: 'Kniffex',
      debugShowCheckedModeBanner: false,
      locale: const Locale('de'),
      supportedLocales: const [Locale('de')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: _light,
      darkTheme: _dark,
      themeMode: session.preferences.theme,
      themeAnimationDuration: Duration.zero,
      builder: (context, child) => Column(
        children: [
          if (session.saveFailed)
            Material(
              color: context.design.colors.warning,
              child: SafeArea(
                bottom: false,
                child: ListTile(
                  title: const Text('Speichern fehlgeschlagen'),
                  trailing: TextButton(
                    onPressed: session.retrySave,
                    child: const Text('Erneut versuchen'),
                  ),
                ),
              ),
            ),
          Expanded(child: child!),
        ],
      ),
      home: FutureBuilder<void>(
        future: _loaded,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Paper(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Die gespeicherten Spiele konnten nicht geladen werden.',
                    ),
                    PlateButton(
                      onTap: () => setState(_load),
                      child: const Text('Erneut versuchen'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Paper(
              child: Center(
                child: CircularProgressIndicator(
                  semanticsLabel: 'Spiele werden geladen',
                ),
              ),
            );
          }
          return StartScreen(session);
        },
      ),
    ),
  );
}
