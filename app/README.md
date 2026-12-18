# Kniffex für Android

Kniffex ist ein digitaler Kniffelblock für zwei bis sechs Spieler oder Teams auf einem Gerät. Gezählt wird mit der Dart-Engine aus `../packages/kniffex_engine`.

## Starten und prüfen

Die Befehle im Verzeichnis `app/` ausführen. Für Android braucht das Gerät mindestens Android 7.0 (API 24).

```sh
flutter pub get
flutter run
flutter analyze
flutter test
flutter build apk --release
```

Die APK liegt unter `build/app/outputs/flutter-apk/app-release.apk`. Version und Buildnummer stammen aus `pubspec.yaml` und lassen sich mit `--build-name` und `--build-number` setzen.

## Release signieren

Die vollständige Konfiguration kann über Umgebungsvariablen oder in `android/key.properties` hinterlegt werden.

| Umgebung | Schlüssel in `key.properties` |
| --- | --- |
| `KNIFFEX_KEYSTORE_PATH` | `storeFile` |
| `KNIFFEX_KEYSTORE_PASSWORD` | `storePassword` |
| `KNIFFEX_KEY_ALIAS` | `keyAlias` |
| `KNIFFEX_KEY_PASSWORD` | `keyPassword` |

Relative Keystore-Pfade beginnen im Verzeichnis `android/`. Die vollständige Umgebungskonfiguration hat Vorrang. Ohne vollständige Konfiguration wird mit dem Debug-Schlüssel signiert.

## Schriften

Jersey 15, Jersey 25 und Inter sind lokal gebündelt. Die OFL-Lizenzen stehen in `assets/fonts/`.
