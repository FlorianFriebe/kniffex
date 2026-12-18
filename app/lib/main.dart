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

  ThemeData _themeFor(
    Preferences prefs, {
    required Brightness platformBrightness,
    required bool disableAnimations,
  }) => buildKniffexThemeData(
    tableTheme: prefs.resolveTableTheme(platformBrightness),
    diceSkin: prefs.diceSkin,
    juiceLevel: prefs.juiceLevel,
    reduceMotion: prefs.reduceMotion || disableAnimations,
    hapticsEnabled: prefs.haptics,
    largeNumbers: prefs.largeNumbers,
    leftHanded: prefs.leftHanded,
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) {
      final prefs = session.preferences;
      final lightTheme = _themeFor(
        prefs,
        platformBrightness: Brightness.light,
        disableAnimations: false,
      );
      final darkTheme = _themeFor(
        prefs,
        platformBrightness: Brightness.dark,
        disableAnimations: false,
      );

      return MaterialApp(
        title: 'Kniffex',
        debugShowCheckedModeBanner: false,
        locale: const Locale('de'),
        supportedLocales: const [Locale('de')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: prefs.followSystemTheme ? ThemeMode.system : ThemeMode.light,
        themeAnimationDuration: Duration.zero,
        builder: (context, child) {
          final platformBrightness = MediaQuery.platformBrightnessOf(context);
          final disableAnimations = MediaQuery.disableAnimationsOf(context);
          final resolvedTheme = _themeFor(
            prefs,
            platformBrightness: platformBrightness,
            disableAnimations: disableAnimations,
          );
          final colors = resolvedTheme.extension<KniffexColors>()!;

          return Theme(
            data: resolvedTheme,
            child: Column(
              children: [
                if (session.saveFailed)
                  Material(
                    color: colors.dangerFill,
                    child: SafeArea(
                      bottom: false,
                      child: ListTile(
                        title: Text(
                          'Speichern fehlgeschlagen',
                          style: TextStyle(
                            color: colors.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        trailing: TextButton(
                          onPressed: session.retrySave,
                          child: Text(
                            'Erneut versuchen',
                            style: TextStyle(color: colors.accentDanger),
                          ),
                        ),
                      ),
                    ),
                  ),
                Expanded(child: child!),
              ],
            ),
          );
        },
        home: FutureBuilder<void>(
          future: _loaded,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return TableSurface(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Die gespeicherten Spiele konnten nicht geladen werden.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: context.kxColors.onBackground),
                      ),
                      SizedBox(height: context.kxMetrics.spaceMd),
                      KerbeButton(
                        onTap: () => setState(_load),
                        child: const Text('Erneut versuchen'),
                      ),
                    ],
                  ),
                ),
              );
            }
            if (snapshot.connectionState != ConnectionState.done) {
              return TableSurface(
                child: Center(
                  child: CircularProgressIndicator(
                    color: context.kxColors.accentPrimary,
                    semanticsLabel: 'Spiele werden geladen',
                  ),
                ),
              );
            }
            return StartScreen(session);
          },
        ),
      );
    },
  );
}
