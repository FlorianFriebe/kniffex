# Kniffex: BLE-Offline-Modus für iOS und Android

## Empfehlung

BLE bleibt nach dem Online-Modus die zweite Priorität. Für den Geräte-Spike `universal_ble` **3.5.1** fest pinnen und dieselbe Flutter-App in beiden Rollen einsetzen. Das Host-Gerät betreibt den GATT-Server als Peripheral und entscheidet über den Spielstand. Die übrigen Geräte sind Centrals. Host und Clients bleiben beim Beitritt im Vordergrund. Für den ersten Release auch die laufende Synchronisierung im Vordergrund zusagen und nach einer Unterbrechung automatisch abgleichen. [Epic #1][epic] · [BLE-Auftrag #3][ble-issue] · [Paket und API-Matrix][universal]

Eine feste 128-Bit-Service-UUID macht Kniffex-Räume auffindbar. Raum-Code und QR wählen den Raum nach dem Verbindungsaufbau über GATT. Die App bestätigt den Beitritt am Tisch ohne Bluetooth-Systemkopplung. Online und BLE teilen das versionierte Nachrichtenformat für Spielbefehle, autoritative Ereignisse und Snapshots. BLE fragmentiert die Nachrichten pro Verbindung.

Für die Freigabe auf echten iOS- und Android-Hosts jeweils acht gleichzeitige Clients mit gemischten Betriebssystemen anschließen, einen späten Beitritt testen und nach Verbindungsabbrüchen denselben Spielstand auf allen Geräten nachweisen. Acht Clients plus Host sind neun Geräte. Die Dokumentation gibt dafür keine geräteübergreifende Zusage. Bei reproduzierbaren Grenzen die Freigabe auf nachgewiesene Kapazitäten stützen oder den BLE-Release verschieben.

Stand vom 18. Dezember 2026. Paketfunktionen wurden anhand veröffentlichter Dokumentation und relevanter Quelltexte geprüft. Zielwerte und Aufwände sind Schätzungen ohne eigene Hardwaremessungen.

## Flutter-Pakete mit Advertising und GATT-Server

Die Plattformspalten bezeichnen dokumentierte oder im Paket implementierte Funktionen. Versionsdaten beziehen sich auf die Veröffentlichung auf pub.dev, Wartungshinweise zusätzlich auf die Repositories.

| Paket | iOS | Android | Version, Wartung und Lizenz | Bewertung für Kniffex |
| --- | --- | --- | --- | --- |
| [`universal_ble`][universal] | Ja | Ja | 3.5.1, Dez. 2026. Aktive Releases mit GATT- und Reconnect-Fixes. BSD-3-Clause. | **Erste Wahl.** Beide Rollen, Writes mit Absender, gezielte Notifications, Abonnentenliste, Nutzlastgrenze pro Client, native Sendewarteschlangen. [Changelog][universal-changes] |
| [`bluetooth_low_energy`][low-energy] | Ja | Ja | 6.2.1, Jan. 2026. Seitdem kein neuer stabiler Release oder neuer Commit im Standardbranch beim Abruf. MIT. | **Zweite Testoption.** Beide Rollen, adressierte Notifications und MTU-/Subscription-Events. Android-Mindestversion API 24. [Changelog][low-energy-changes] · [Repository][low-energy-repo] |
| [`flutter_ble_peripheral`][flutter-peripheral] | Ja | Ja | 3.2.2, Dez. 2026. Aktive Releases. GATT-Server seit 3.0. BSD-3-Clause. | `sendData` adressiert alle Abonnenten der gewählten Characteristic. `GattWrite` enthält Characteristic und Bytes, aber keine Absender-ID. Gezielter, verbindungsgebundener Join und Replay erfordern API-Erweiterungen. Separates Central-Paket verfügbar. [Changelog][flutter-peripheral-changes] · [Dart-API][flutter-peripheral-api] · [Write-Typ][flutter-peripheral-write] |
| [`ble_peripheral_plus`][peripheral-plus] | Ja | Ja | 2.5.4, Mai 2026. Fork mit eigenen Plattformfixes, letzter Commit im Standardbranch im Aug. 2026. MIT. | Gezielte Updates und Abonnentenliste, Android-Bonding konfigurierbar. Separates Central-Paket nötig. [Repository][peripheral-plus-repo] |
| [`ble_peripheral`][peripheral] | Ja | Ja | 2.4.0, Dez. 2024. Laut Upstream in `universal_ble` aufgegangen. MIT. | Historische Option. Neue Fehlerbehebungen sind im Nachfolgepaket zu erwarten. [Repository][peripheral-repo] |
| [`flutter_bluetooth_plugin`][flutter-bluetooth] | Ja | Ja | 4.0.0, Nov. 2026. Aktueller Release eines kleineren Pakets. MIT. | Beide Rollen, lokale GATT-Dienste und adressierte Notifications. Dokumentation priorisiert den Prototypeneinsatz für Peripheral. [Repository][flutter-bluetooth-repo] |
| [`grassroots_bluetooth_layer`][grassroots] | Ja | Ja | 0.3.0, Juli 2026. Weiterer Commit-Verlauf bis Aug. 2026. BSD-3-Clause laut Repository-Lizenz, pub.dev zeigt `unknown`. | Beide Rollen mit Bonding-freiem Standard und eigener Abstraktion für Linkzustände. Stark auf das Grassroots-Protokoll zugeschnitten. [Lizenz][grassroots-license] |
| [`omni_ble`][omni] | Ja | Ja | 0.1.0-dev.1, Apr. 2026. Vorabversion. MIT. | Beide Rollen, adressierte Notifications und Backpressure-Events. Der Autor führt separat Buch über Hardware-Validierung. [Validierungsmatrix][omni-validation] |
| [`ble_peripheral_bondless`][bondless] | Ja | Ja | 2.5.1, Jan. 2026. Seither kein neuer Release oder neuer Commit im Standardbranch beim Abruf. MIT. | Kleiner Fork für GATT ohne Bonding. Separates Central-Paket nötig. [Repository][bondless-repo] |

### Eigenes Plattformmodul

Falls der Spike einen reproduzierbaren Fehler im Host-Plugin zeigt, zunächst prüfen, ob `bluetooth_low_energy` denselben Test besteht. Bei einem Fehler in der Abstraktion oder Sendewarteschlange lässt sich nur der Host-Adapter ersetzen. In Swift verwaltet `CBPeripheralManager` Services, Advertising, ATT-Requests und Abonnements. In Kotlin übernehmen `BluetoothGattServer` und `BluetoothLeAdvertiser` dieselben Aufgaben. Android braucht zusätzlich die Verwaltung des Client Characteristic Configuration Descriptor (CCCD) pro Gerät und die Auswertung der Sende-Callbacks. Ein typisierter Pigeon-Kanal transportiert Status, Peer, Payload und Sendebereitschaft. Raumlogik, Serialisierung, Fragmentierung und Persistenz bleiben in Dart. Die systemseitigen Limits gelten auch für das eigene Modul. [Apple Peripheral Manager][apple-manager] · [Android GATT-Server][android-server] · [Flutter-Plattformkanäle][flutter-channels]

## Plattformgrenzen

| Thema | iOS | Android |
| --- | --- | --- |
| Advertising | Core Bluetooth akzeptiert Service-UUIDs und lokalen Namen. Im Vordergrund stehen bis zu 28 Byte initial zur Verfügung, bei Platzmangel zusätzlich 10 Byte Scan Response für den Namen, jeweils unter Beachtung der Feld-Header. Im Hintergrund mit `bluetooth-peripheral` entfällt der Name, UUIDs wandern in den Apple-Overflow und sind nur für gezielt suchende iOS-Centrals auffindbar. [Apple Advertising][apple-advertising] | Legacy Advertising hat bis zu 31 Byte inklusive Feldoverhead. Herstellerdaten und Service Data sind möglich. Eine einzelne 128-Bit-UUID passt auch mit den Flags in den Legacy-Payload. Vor dem Hosting Adapterzustand und Advertising-Unterstützung prüfen, Startfehler auswerten. [Android Advertiser][android-advertiser] · [Adapter][android-adapter] |
| Berechtigungen | `NSBluetoothAlwaysUsageDescription` ins `Info.plist`, Bluetooth-Autorisierung und Adapterzustand behandeln. [Core Bluetooth][apple-core] | Bei Android 12+ mit aktuellem Target SDK `BLUETOOTH_ADVERTISE` zum Hosten, `BLUETOOTH_SCAN` zum Suchen und `BLUETOOTH_CONNECT` für GATT auf beiden Seiten als Laufzeitrechte. Legacy-Rechte bis API 30 begrenzen. Falls Android 11 oder älter unterstützt wird, verlangt der normale Scan Standortberechtigung. `neverForLocation` bei reinem UUID-Scan ohne Standortableitung einsetzen und testen, weil Android damit bestimmte Beacons ausfiltert. [Android-Berechtigungen][android-permissions] · [GATT-Server][android-server] |
| ATT-MTU und Payload | Das OS handelt die MTU aus. Host liest `CBCentral.maximumUpdateValueLength` pro Abonnent, Central nutzt `CBPeripheral.maximumWriteValueLength(for:)` mit passendem Write-Typ oder eine konservative Grenze. Bei `universal_ble` ist das Darwin-Peripheral-MTU-Event im geprüften Stand bereits eine Nutzlastlänge. `getMaximumNotifyLength` liefert direkt die Payload-Grenze. [Apple Notify-Länge][apple-notify-length] · [Apple Write-Länge][apple-write-length] · [Darwin-Implementierung][universal-darwin] | Ab Android 14 fordert der erste GATT-Client, der für eine ACL-Verbindung eine MTU anfordert, 517 Byte an. Weitere Anfragen werden ignoriert. Der ausgehandelte Wert kann kleiner sein. Host nutzt `onMtuChanged` pro Client oder `getMaximumNotifyLength`. [Android 14][android-mtu] · [GATT-Callbacks][android-server-callback] |
| Notify-Durchsatz | Bei voller Sendewarteschlange liefert `updateValue` `false`. Beim Ready-Callback erneut senden. [Apple Ready-Callback][apple-ready] | Auf `onNotificationSent` warten und Status beachten, dann weitere Notifications senden. Ab API 33 die Überladung mit eigenem `byte[]` verwenden. [GATT-Callbacks][android-server-callback] · [GATT-Server][android-server] |
| Gleichzeitige Centrals | Apple veröffentlicht keinen belastbaren geräteübergreifenden Wert. Ein Apple-Engineer verweist bei parallelen Core-Bluetooth-Links auf Modell, OS und Gerätezustand. Für die Spiellogik an Subscription und App-Handshake orientieren. [Apple-Engineer][apple-connections] · [Apple Peripheral Manager][apple-manager] | Kein portables Acht-Client-Limit als API-Vertrag. AOSP kennt eine konfigurierbare Verbindungsgrenze. Konkrete Kapazität hängt von der Geräteimplementierung und gleichzeitig belegten Funkressourcen ab. [AOSP Bluetooth][aosp-limit] |
| Hintergrund und Prozessende | Im Vordergrund betreiben. Mit `bluetooth-peripheral` kann iOS eine suspendierte App für bestimmte GATT-Ereignisse wecken. Das löst die Android-Discovery für das Standard-Hintergrund-Advertising nicht. iOS 26 bietet mit aktiver Live Activity unter Bedingungen Vordergrundprivilegien, die bei ausgeschaltetem Sperrbildschirm nicht verlässlich sind. App-Neustart durch Bluetooth State Restoration ist laut TN3115 ab iOS/iPadOS 26 auf per AccessorySetupKit eingerichtetes Zubehör beschränkt. [Apple Hintergrundmodi][apple-background] · [Core Bluetooth][apple-core] · [Apple DTS zur Live Activity][apple-live] · [TN3115][apple-restoration] | Funk und GATT hängen am laufenden Prozess. Ein späterer Hintergrundmodus kann einen Foreground Service vom Typ `connectedDevice` verwenden, mit sichtbarer Notification und Startbeschränkungen. Für v1 bei Rückkehr neu verbinden und synchronisieren. [Android BLE im Hintergrund][android-background] · [Foreground-Service-Typen][android-fgs] |

**Payload-Budget.** Die LE-Standard-ATT-MTU beträgt 23 Byte. Eine einzelne Notification oder ein normaler Write Request kann `min(ATT-MTU − 3, 512)` Byte Attributwert tragen. Unbekannte Grenze bedeutet 20 Byte Startbudget. Cached MTU-Werte beim Reconnect verwerfen. Ein ATT-Write-Response quittiert den GATT-Schreibvorgang. Erst die App-Nachricht des Hosts quittiert den gespeicherten Spielzug. Die reale Datenrate hängt unter anderem von Verbindungsintervall, Host, Client-Zahl und Funklast ab. Beim Spike Latenz, Queue-Fehler und den kleinsten Payload pro Gegenstelle messen. [Bluetooth SIG ATT][att] · [Bluetooth SIG GATT][gatt]

## Raum entdecken und verbinden

1. **Host öffnet den Raum.** Der Host legt einen zufälligen `sessionId` für den Spieleabend und einen kurzen sichtbaren Raum-Code an. Er registriert einen benutzerdefinierten GATT-Service mit festen UUIDs für `INFO` (Read), `RX` (Write with Response) und `TX` (Notify). Nach erfolgreicher Service-Registrierung startet er connectable Legacy Advertising mit genau einer festen 128-Bit-Service-UUID im primären Paket. Raum-Code, Spielername und Geheimnisse bleiben aus dem Advertising. [Apple Advertising][apple-advertising] · [Android Advertiser][android-advertiser]
2. **Client wählt den Raum.** Nach QR-Scan oder Code-Eingabe im Vordergrund kurz nach der Service-UUID scannen. Kandidaten deduplizieren, bei mehreren Räumen nacheinander mit Zeitlimit verbinden und `INFO` lesen. Diese Characteristic enthält nur Protokollversion, Raum-ID und kurzen Code. Der QR enthält Modus, Protokollversion und Raum-ID. Beim manuellen Weg dient der sichtbare Code als Auswahlhilfe. Bei doppeltem Code den Raum am Host bestätigen. Temporäre Kandidatenverbindungen nach einem Fehlmatch schließen und den Scan nach dem Treffer beenden. [Android BLE-Scan][android-scan] · [Universal BLE][universal]
3. **Beitritt in der App.** Client meldet sich für `TX` an und wartet auf die Bestätigung der Subscription. Dann sendet er `hello` mit Protokollversion, Raum-ID und Client-ID. Der Host zeigt die Anfrage am Tisch an. Nach Bestätigung bindet er den GATT-Peer an die Client-Identität und gibt nur diesem Peer Spielzustand und ein zufälliges BLE-Wiederaufnahme-Token. `RX` und `TX` verwenden GATT-Berechtigungen ohne erzwungene Link-Verschlüsselung. Der Nearby-Devices- oder Bluetooth-Berechtigungsdialog kann erscheinen. Geräte müssen für den Spielbeitritt nicht im System gebondet werden. [Apple Characteristic-Berechtigungen][apple-encryption] · [Android Characteristic-Berechtigungen][android-characteristic]
4. **Spielen.** Der Host vergibt die erlaubten Spieler-Slots unabhängig von der Anzahl der Geräte und kann selbst mehrere Slots führen. Er lässt Advertising während eines offenen Beitrittsfensters laufen und öffnet es für Reconnects auch mit aktiven Links. Bei einem vollen Raum, fehlender Host-Unterstützung, ausgeschaltetem Bluetooth oder Timeout meldet die UI den Zustand und empfiehlt je nach Fall, den Host zu öffnen, Bluetooth zu aktivieren oder ein anderes Gerät zu verwenden. [Epic #1][epic]

**Raum-Code im Advertising.** Android könnte den Code in Manufacturer Data oder Service Data übertragen. Core Bluetooth kann diese Felder beim normalen GATT-Advertising nicht setzen. Der lokale Name hat Platz- und Hintergrundlimits und ist auf Android kein frei setzbares Äquivalent. Eine pro Raum erzeugte Service-UUID wäre mit einem QR denkbar, setzt für einen reinen Code aber eine gemeinsame Ableitung und Kollisionsregeln voraus und erbt dieselbe Hintergrundgrenze. Die feste UUID mit GATT-Abgleich deckt QR und manuelle Eingabe einheitlich ab. [Apple Advertising][apple-advertising] · [Android Advertiser][android-advertiser] · [Flutter Peripheral Plattformdaten][flutter-peripheral]

## Spielprotokoll und Reconnect

Den Host als einzige Autorität modellieren und den `WireEnvelope` aus #4 mit `v`, `t` und typspezifischen Feldern übernehmen. `room` referenziert den ausgewählten Raum. Kompaktes UTF-8-JSON auf beiden Transporten im Geräte-Spike beim kleinsten ATT-Budget messen. Auch eine 145-Byte-Nachricht kann mehrere Fragmente benötigen. Der Online-Adapter sendet JSON-Frames über WebSocket, der BLE-Adapter dieselben JSON-Bytes über GATT. Adressierung bleibt Transportmetadatum. Das gemeinsame `RoomTransport`-Interface braucht auf Host-Seite gezieltes Senden an eine Gegenstelle sowie einen authentifizierten Absender für eingehende Befehle. Online-Tokens und BLE-Wiederaufnahme-Token sind an ihren jeweiligen Transport gebunden. [Online-Auftrag #4][online]

| Nachricht | Richtung | Verhalten |
| --- | --- | --- |
| `hello` / `welcome` | Client ↔ Host | Version, Raumzugehörigkeit und Peer-Bindung prüfen. Nach Freigabe Client-ID, Slot-Rechte und Resume-Token ausgeben. Beim Reconnect das Token validieren und die alte Verbindung logisch ablösen. |
| `cmd` | Client → Host | Stabile Befehls-ID `id`, Slot und Aktion senden. Bei Aktionen auf einen früher angezeigten Feldstand eine erwartete Feldrevision vorsehen. Der Host prüft Rechte, Regeln und Revision und verarbeitet konkurrierende Befehle in einer Reihenfolge. |
| `ev` / `cmd_reject` | Host → Clients / einzelner Client | Der Host speichert akzeptierten Zug, monoton steigende `seq` und Befehlsresultat gemeinsam, bevor er das Ereignis verteilt. Das `ev` mit der `cmdId` ist die App-Quittung. Wiederholungen derselben Befehls-ID eines Clients erhalten das ursprüngliche Ergebnis auch nach einem Host-Neustart. Der Host kann etwa ein bereits belegtes Feld ablehnen. |
| `sync_req` / `sync_res` | Client ↔ Host | Der Client sendet `afterSeq` als höchste lückenlos angewandte `seq`. Der Host sendet fehlende Ereignisse gezielt, solange das Log die Lücke abdeckt und die Übertragung günstiger ist. Sonst liefert er einen vollständigen Snapshot mit `baseSeq`, aktiven Regeln, Slots und dem aktuellen synchronisierten Spielstand. |
| `ping` / `pong` | Client ↔ Host | Für BLE im `pong` den aktuellen `headSeq` mitsenden. So erkennt der Client auch eine letzte fehlende Notification und fordert `sync_req` an. |

**Event-Log plus Snapshot.** Nur Snapshots würden bei jedem Zug die ganze Karte übertragen. Ein reines Log würde alte oder lange Spieleabende beim Beitritt erneut abspielen. Die Kombination liefert bei kleinen Änderungen wenig Funkverkehr und setzt bei späten Beitritten eine Obergrenze für den Nachholaufwand. History des Spieleabends auf dem Host speichern, den laufenden Zustand und benötigte Summen synchronisieren. Initialen Snapshot bei definierter `baseSeq` aufnehmen, nachfolgende Ereignisse ab `baseSeq + 1` pro Client geordnet nachziehen. Clients verwerfen alte Sequenzen und wenden nur vollständige Snapshots und lückenlose Events an.

**Framing und Sendefluss.** Als Startpunkt pro BLE-Fragment einen 6-Byte-Header mit `frameId`, Fragmentindex und Fragmentanzahl vorsehen. So bleiben bei 20 Byte ATT-Payload 14 Byte pro Fragment. Ein 1-KiB-Snapshot benötigt dann 74 Notifications pro Empfänger, bei 182 Byte ATT-Payload sechs. Das sind Größenbeispiele. Empfang pro Peer und Verbindung getrennt puffern, Länge und Anzahl vor der Reservierung prüfen, unvollständige Frames bei Timeout oder Disconnect verwerfen. Mit einzelnen Write Requests arbeiten und größere Frames explizit fragmentieren. Pro Client eine begrenzte Warteschlange führen, gleichzeitige Beitritte drosseln und Sende-Backpressure beachten. Bei Queue-Überlauf den betroffenen Client auf Snapshot-Synchronisierung setzen. Ein langsames Gerät soll andere Verbindungen nicht blockieren. [Bluetooth SIG ATT][att] · [Universal BLE Changelog][universal-changes]

**Unterbrechung.** Bei Disconnect oder abgelaufenem Status-Timeout den lokalen Stand als veraltet markieren. Beim Zurückkehren in die App mit kurzem, zufällig gestaffeltem Backoff erneut scannen, verbinden, abonnieren und per `hello` mit `lastSeq` fortsetzen. BLE-Adressen und Core-Bluetooth-IDs dienen nur als temporäre Link-Handles. Ausstehende Befehle bleiben bis zum Ergebnis als ausstehend sichtbar und werden mit derselben Befehls-ID erneut gesendet. Der Host lädt nach einem Prozessende seine persistierte Sitzung und öffnet das Advertising beim Wiederöffnen der App. Clients pausieren, solange der Host unerreichbar ist. Für v1 ist kein automatischer Host-Wechsel vorgesehen.

## Risiken und Geräte-Spike

| Risiko | Prüfung und Freigabe |
| --- | --- |
| Acht Links, Advertising mit bereits verbundenen Geräten, OEM-Unterschiede | Zuerst iOS → iOS, iOS → Android, Android → iOS, Android → Android. Dann je iOS- und Android-Host 2, 4 und 8 gemischte Clients. Mindestens iPhone, Pixel und Samsung sowie ein älteres oder schwächeres unterstütztes Android-Gerät als Hosts prüfen. Parallel AirPods/Watch und aktive WLAN-Nutzung einbeziehen. Den neunten Beitrittsversuch und freigewordene Plätze prüfen. |
| Reconnect und Datenintegrität | Zwei nahe Räume, später Beitritt unter Last, schnelle konkurrierende Eingaben, MTU-23-Pfad erzwungen im Adapter, verschlucktes letztes Event, Disconnect zwischen Speichern und Quittieren, Host- und Client-App-Neustart, Hintergrund/Sperre mit Rückkehr, Bluetooth aus/an sowie abgelehnte Rechte prüfen. Mit deaktiviertem WLAN und Mobilfunk testen, Bluetooth eingeschaltet lassen. |
| Messbare Spielbarkeit | Vorgeschlagene Zielwerte für den Vordergrund pro Hostmodell und Client-Zahl: p95 unter 5 s bis zur spielbereiten Verbindung inklusive Snapshot ab automatischem Start des Verbindungsversuchs, ohne menschliche Bestätigung; p95 unter 500 ms bis ein bestätigter Zug bei allen verbundenen Clients angezeigt ist; p95 unter 5 s bis zur Wiederaufnahme, sobald der Host wieder erreichbar ist. Über mindestens 45 Minuten mit acht Clients testen und nach jedem Resync den Spielstand vergleichen. Join-Zeiten, Sende- und Timeout-Status, MTUs und Sequenzen protokollieren. |
| Fremde Zugriffe und Vertraulichkeit | Der kurze Raum-Code ist eine Auswahlhilfe. Host-Freigabe, begrenzte Join-Versuche, kleine maximale Framegrößen, Peer- und Slot-Prüfung begrenzen unbeabsichtigte und einfache fremde Eingaben. Ohne erzwungene Link-Verschlüsselung und ohne App-Verschlüsselung bleiben Payload und Resume-Token für Funkmitschnitt erreichbar. Für vertrauliche Spiele eine etablierte authentifizierte App-Verschlüsselung mit außerbandigem QR-Schlüsselmaterial einsetzen. Ein gleichwertiger manueller Code-Pfad braucht ein eigenes authentifiziertes Verfahren. [Apple Characteristic-Berechtigungen][apple-encryption] · [Android Characteristic-Berechtigungen][android-characteristic] |

## Aufwand

Schätzung in Personentagen für eine Flutter-erfahrene Person, verfügbare iOS-Buildumgebung und Testgeräte vorausgesetzt. Spiel-Engine, Scorecard und Basis-Persistenz existieren dann bereits. Der Umfang umfasst lokale Host-Freigabe und Vordergrundbetrieb.

| Arbeit | Aufwand |
| --- | ---: |
| Spike mit gepinntem Plugin, vier Rollenpaarungen, 2/4/8-Lasttest, MTU und Verhalten beim Sperren | 3–5 PT |
| Host-/Client-Adapter, Discovery/QR/Code, Freigabe, Berechtigungs- und Status-UI | 3–5 PT |
| Gemeinsames Spielprotokoll, Fragmentierung, Deduplizierung, Snapshot/Replay und Reconnect | 4–6 PT |
| Integrations- und Gerätetests, Fehlerbehebung, Messungen für die Freigabe | 4–7 PT |
| **Gesamt mit Plugin** | **14–23 PT** |
| Zusatz bei eigenem Host-Modul für beide Plattformen, Central weiter per Plugin | **+6–10 PT** |
| Zusatz für authentifizierte App-Verschlüsselung mit QR-Einladung | **+3–6 PT** |

Die native Variante umfasst Swift, Kotlin, Pigeon und erneute Interoperabilitätstests. Ein manueller authentifizierter Beitritt und ein späterer Hintergrundmodus brauchen jeweils eine eigene Schätzung. Der Geräte-Spike entscheidet, ob acht Clients auf der vorgesehenen Gerätematrix realistisch sind.

## Quellen

- Kniffex [Epic #1][epic], [BLE-Recherche #3][ble-issue], [Online-Recherche #4][online].
- Apple [Core Bluetooth][apple-core], [Advertising][apple-advertising], [Background Processing][apple-background], [TN3115][apple-restoration], [DTS zu Live Activities][apple-live], [DTS zu parallelen Verbindungen][apple-connections], [Peripheral Manager][apple-manager], [Notify-Länge][apple-notify-length], [Write-Länge][apple-write-length], [Sendebereitschaft][apple-ready], [GATT-Attributrechte][apple-encryption].
- Android [BLE-Berechtigungen][android-permissions], [Scanner][android-scan], [Adapter][android-adapter], [Advertiser][android-advertiser], [GATT-Server][android-server], [GATT-Callbacks][android-server-callback], [GATT-Attributrechte][android-characteristic], [Android-14-MTU][android-mtu], [BLE im Hintergrund][android-background], [Foreground Services][android-fgs], [AOSP-Verbindungsgrenze][aosp-limit].
- Spezifikationen und Toolchain [Bluetooth Core 6.1, ATT][att], [Bluetooth Core 6.1, GATT][gatt], [Flutter-Plattformkanäle][flutter-channels].
- Paket-Releases und Lizenzen sind in der Vergleichstabelle verlinkt. Präzise Veröffentlichungszeitpunkte liefert die [pub.dev-Paket-API][pub-api].

[epic]: https://github.com/FlorianFriebe/kniffex/issues/1
[ble-issue]: https://github.com/FlorianFriebe/kniffex/issues/3
[online]: https://github.com/FlorianFriebe/kniffex/issues/4
[universal]: https://pub.dev/packages/universal_ble/versions/3.5.1
[universal-changes]: https://pub.dev/packages/universal_ble/versions/3.5.1/changelog
[universal-darwin]: https://github.com/Navideck/universal_ble/blob/9c1812a079653f319ebf70d2616103787d5c7250/darwin/universal_ble/Sources/universal_ble/UniversalBlePeripheralPlugin.swift
[low-energy]: https://pub.dev/packages/bluetooth_low_energy/versions/6.2.1
[low-energy-changes]: https://pub.dev/packages/bluetooth_low_energy/versions/6.2.1/changelog
[low-energy-repo]: https://github.com/yanshouwang/bluetooth_low_energy
[flutter-peripheral]: https://pub.dev/packages/flutter_ble_peripheral/versions/3.2.2
[flutter-peripheral-changes]: https://pub.dev/packages/flutter_ble_peripheral/versions/3.2.2/changelog
[flutter-peripheral-api]: https://pub.dev/documentation/flutter_ble_peripheral/latest/flutter_ble_peripheral/FlutterBlePeripheral-class.html
[flutter-peripheral-write]: https://github.com/juliansteenbakker/flutter_ble_peripheral/blob/638d4d707570766009aa1cdb9c0972f964c055ba/lib/src/core/models/gatt_write.dart
[peripheral-plus]: https://pub.dev/packages/ble_peripheral_plus/versions/2.5.4
[peripheral-plus-repo]: https://github.com/almasumdev/ble_peripheral_plus
[peripheral]: https://pub.dev/packages/ble_peripheral/versions/2.4.0
[peripheral-repo]: https://github.com/rohitsangwan01/ble_peripheral
[flutter-bluetooth]: https://pub.dev/packages/flutter_bluetooth_plugin/versions/4.0.0
[flutter-bluetooth-repo]: https://github.com/yuanzhihong1/flutter_bluetooth_plugin
[grassroots]: https://pub.dev/packages/grassroots_bluetooth_layer/versions/0.3.0
[grassroots-license]: https://github.com/danbachar/grassroots-bluetooth-layer/blob/4a4203325422bf5752f9ae2d7480c622edd2aedb/LICENSE
[omni]: https://pub.dev/packages/omni_ble/versions/0.1.0-dev.1
[omni-validation]: https://github.com/Atrac613/omni_ble/blob/97f5ac653197cf977cff6d92f09abc5b206185d1/doc/validated_support_matrix.md
[bondless]: https://pub.dev/packages/ble_peripheral_bondless/versions/2.5.1
[bondless-repo]: https://github.com/danbachar/ble_peripheral
[pub-api]: https://pub.dev/api/packages/universal_ble
[apple-core]: https://developer.apple.com/documentation/corebluetooth
[apple-advertising]: https://developer.apple.com/documentation/corebluetooth/cbperipheralmanager/startadvertising(_:)
[apple-manager]: https://developer.apple.com/documentation/corebluetooth/cbperipheralmanager
[apple-background]: https://developer.apple.com/library/archive/documentation/NetworkingInternetWeb/Conceptual/CoreBluetooth_concepts/CoreBluetoothBackgroundProcessingForIOSApps/PerformingTasksWhileYourAppIsInTheBackground.html
[apple-live]: https://developer.apple.com/forums/thread/815189
[apple-restoration]: https://developer.apple.com/documentation/technotes/tn3115-bluetooth-state-restoration-app-relaunch-rules
[apple-connections]: https://developer.apple.com/forums/thread/786117
[apple-notify-length]: https://developer.apple.com/documentation/corebluetooth/cbcentral/maximumupdatevaluelength
[apple-write-length]: https://developer.apple.com/documentation/corebluetooth/cbperipheral/maximumwritevaluelength(for:)
[apple-ready]: https://developer.apple.com/documentation/corebluetooth/cbperipheralmanagerdelegate/peripheralmanagerisready(toupdatesubscribers:)
[apple-encryption]: https://developer.apple.com/documentation/corebluetooth/cbattributepermissions
[android-advertiser]: https://developer.android.com/reference/android/bluetooth/le/BluetoothLeAdvertiser
[android-adapter]: https://developer.android.com/reference/android/bluetooth/BluetoothAdapter#getBluetoothLeAdvertiser()
[android-permissions]: https://developer.android.com/develop/connectivity/bluetooth/bt-permissions
[android-scan]: https://developer.android.com/develop/connectivity/bluetooth/ble/find-ble-devices
[android-server]: https://developer.android.com/reference/android/bluetooth/BluetoothGattServer
[android-server-callback]: https://developer.android.com/reference/android/bluetooth/BluetoothGattServerCallback
[android-characteristic]: https://developer.android.com/reference/android/bluetooth/BluetoothGattCharacteristic
[android-mtu]: https://developer.android.com/about/versions/14/behavior-changes-all#mtu-set-to-517
[android-background]: https://developer.android.com/develop/connectivity/bluetooth/ble/background
[android-fgs]: https://developer.android.com/develop/background-work/services/fgs/service-types#connected-device
[aosp-limit]: https://android.googlesource.com/platform/packages/modules/Bluetooth/+/ad4bb564ab%5E%21/
[att]: https://www.bluetooth.com/wp-content/uploads/Files/Specification/HTML/Core-61/out/en/host/attribute-protocol--att-.html
[gatt]: https://www.bluetooth.com/wp-content/uploads/Files/Specification/HTML/Core-61/out/en/host/generic-attribute-profile--gatt-.html
[flutter-channels]: https://docs.flutter.dev/platform-integration/platform-channels
