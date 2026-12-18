# Recherche: Online-Backend für Live-Räume (Kniffex)

> **Kontext:** Epic [#1] · Issue [#4] · Stand: Dezember 2026
> **Anforderungen:** Live-Synchronisation eines digitalen 5-Würfel-Punkteblocks für 2–8 Geräte am Tisch, Beitritt per Raum-Code/QR, **ohne Nutzerkonten**, **Host-autoritativ**, kurzlebige Räume (ein Spieleabend), Flutter (iOS + Android), gemeinsames Nachrichtenformat mit dem geplanten BLE-Offline-Modus (#3).

---

## 1. Empfehlung

**Empfohlenes Backend: Cloudflare Workers + Durable Objects (SQLite-Backend + WebSocket Hibernation API, `jurisdiction("eu")`).**

### Warum diese Wahl für Kniffex optimal ist
1. **Perfekte Architektur-Passung (1 Raum = 1 Durable Object):** Jeder Spieleabend entspricht exakt einer Durable-Object-Instanz (`env.ROOMS.jurisdiction("eu").getByName(roomCode)`). Das Objekt arbeitet als dünner, zustandsbehafteter WebSocket-Relay mit eingebautem SQLite-Event-Puffer für sofortiges Reconnect-Catch-up — ohne externe Datenbank, ohne Redis, ohne Pub/Sub-Glue.
2. **1:1-Protokollparität mit BLE (#3) & minimaler Lock-in:** Die Flutter-App spricht reines JSON über Standard-WebSockets (`web_socket_channel` / `dart:io`). Kein schweres proprietäres BaaS-SDK, kein gekoppeltes Dokumentenmodell. Exakt dasselbe `RoomTransport`-Interface und Event-Log-Protokoll läuft über BLE. Der Server-Code umfasst nur ca. 250–400 Zeilen TypeScript (keine Spiellogik im Backend) und ließe sich bei Bedarf in 1–2 Tagen auf einen eigenen Go-WebSocket-Server (z. B. Hetzner) portieren.
3. **Beste Kostenkurve über alle Wachstumsstufen:** **$0/Monat** bei 0 MAU (Free Tier *ohne* Inaktivitäts-Pausierung), **$0–$5/Monat** bei 1k MAU und nur **~$5–$10/Monat** bei 50k MAU — dank **WebSocket Hibernation API** (keine Rechenzeit-Kosten, während Spieler würfeln) und 20:1-Abrechnung eingehender WebSocket-Frames.
4. **Sauberer Datenschutz (DSGVO):** `jurisdiction("eu")` erzwingt Ausführung und Speicherung der Räume innerhalb der EU. Da wir keine Nutzerkonten brauchen, entfällt ein US-gehosteter Auth-Dienst (anders als bei Firebase Auth). Räume werden per DO-Alarm nach TTL restlos gelöscht (`storage.deleteAll()`).
5. **Minimaler Betriebsaufwand:** Serverless, keine Server-Updates, eingebautes TLS, globales Anycast-Edge mit DDoS-Schutz und nativem Rate-Limiting-Binding (`ratelimits`).

### Alternativen / Zweitplatzierte
- **Wenn gar kein eigener Server-Code (auch keine ~300 Zeilen TS) geschrieben werden soll:** **Firebase Realtime Database (`europe-west1`)** ist die zweitbeste Option (sehr gutes Flutter-SDK, günstiges Scaling bei 50k MAU ~$5–$15/Mo., eingebautes `onDisconnect()`). Hauptnachteile: **Firebase Auth läuft ausschließlich in US-Rechenzentren** (DSGVO-Reibungspunkt), kein hartes Ausgabenlimit auf Blaze, und das proprietäre JSON-Tree-SDK erschwert die 1:1-Protokollparität mit BLE.
- **Wenn 100 % Self-Hosting in Deutschland (ohne US-Cloud-Anbieter) gewünscht ist:** Ein kleiner **Go-WebSocket-Relay auf Hetzner Cloud (CX23 in Falkenstein/Nürnberg)** kostet ~€7/Monat ab Tag 1 und skaliert locker bis >50k MAU auf einer Instanz — erfordert aber laufenden Server-Betrieb (OS/TLS/Monitoring/Redundanz).

---

## 2. Vergleich der Optionen (Kriterien aus #4)

| Kriterium | **Cloudflare Durable Objects + WS** *(Empfehlung)* | **Supabase Realtime** (Broadcast + RLS) | **Firebase RTDB** (`europe-west1`) | **Cloud Firestore** (`eur3` / `europe-west3`) | **Eigener WS-Server** (Go/Dart auf Hetzner DE) | **PocketBase** (Self-Hosted auf Hetzner DE) | **Ably** (Free / Pro / Business) | **Pusher Channels** (Sandbox / Paid) |
|---|---|---|---|---|---|---|---|---|
| **Flutter-SDK-Qualität (Ende 2026)** | **Sehr gut** – Standard-WebSocket (`web_socket_channel` / `dart:io`), null native Plugins, null Build-Konflikte | **Sehr gut** – offizielles `supabase_flutter`, aktiv gepflegt, Pure Dart | **Sehr gut** – offizielles `firebase_database`, sehr stabil; zieht aber Native-SDKs (iOS/Android) ein | **Sehr gut** – offizielles `cloud_firestore`, exzellenter Offline-Cache; zieht Native-SDKs ein | **Sehr gut** – Standard-WebSocket (`web_socket_channel`) | **Gut** – offizielles `pocketbase` Dart-SDK (Pure Dart), aber Realtime nutzt **SSE statt WS** | **Mittel–Gut** – SDK-Umbau 2025/26 (`ably_flutter` → Split in `ably_pubsub_device_flutter` / Pure-Dart `ably`) | **Mittel** – `pusher_channels_flutter` hinkt Flutter-Upgrades öfter hinterher (Community-Forks nötig) |
| **Latenz (EU)** | **Sehr niedrig** (~15–45 ms, Edge-PoP + EU-DO) | **Niedrig** (~25–60 ms, `eu-central-1` Frankfurt) | **Niedrig** (~25–60 ms, `europe-west1` Belgien) | **Mittel** (~50–150 ms, Persistenz-Commit vor Fan-out) | **Sehr niedrig** (~15–40 ms, Hetzner DE) | **Niedrig–Mittel** (~25–70 ms, HTTP POST + SSE + SQLite-Write) | **Sehr niedrig** (~15–40 ms, globales Edge) | **Niedrig** (~25–55 ms, `eu`-Cluster Irland) |
| **Offline- / Reconnect-Verhalten** | **Sehr gut (mit kleinem Client-Wrapper)** – Exponential Backoff + `sync_req(afterSeq)` gegen DO-SQLite-Event-Log | **Mittel** – Auto-Reconnect im SDK, aber Broadcast ist **flüchtig** (verpasste Events weg ohne zusätzliche Postgres-Tabelle) | **Sehr gut** – eingebauter Offline-Cache, Auto-Reconnect, `onDisconnect()`-Hooks | **Hervorragend** – vollwertiger lokaler Offline-Cache + Auto-Sync | **Sehr gut (selbst gebaut)** – wie DO: Reconnect + `afterSeq`-Catch-up aus RAM/SQLite | **Mittel** – SSE-Reconnect im SDK, aber verpasste Events müssen per Collection-Query nachgeladen werden | **Sehr gut** – Connection State Recovery (2 Min.) + History im Paid-Plan | **Mittel** – Auto-Reconnect, aber **keine** eingebaute Message-History/Replay |
| **Anonyme Auth (ohne Konto)** | **Trivial / Nativ** – kurzlebiges `hostToken` & `clientToken` direkt im DO; **keine** User-DB | **Gut** – eingebaute Anonymous Sign-Ins (JWT + RLS), zählen aber als Auth-MAU | **Gut** – Anonymous Auth (50k MAU frei), aber **US-Rechenzentrum** & 100 Sign-ups/h/IP-Limit | **Gut** – wie RTDB (Firebase Auth, US-only) | **Trivial / Nativ** – kurzlebige Raum-Tokens im Speicher | **Mittel** – kein natives Anonymous-Auth-Konzept; Custom-Token oder offene Collection-Rules nötig | **Aufwendig** – erfordert **eigenen Token-Auth-Server** für sichere Channel-Capabilities | **Aufwendig** – Client-Events erfordern Private/Presence-Channels → **eigener Auth-Server nötig** |
| **Missbrauchsschutz für Raum-Codes** | **Sehr gut** – Workers `ratelimits`-Binding am Edge + DO-Checks (Max-Geräte, Join-Secret, Raum-Lock) | **Mittel** – RLS-Policies für Private Channels + optional Captcha/Turnstile; eigenes Rate-Limiting über Edge Function nötig | **Gut** – Security Rules + **Firebase App Check** (Play Integrity / App Attest), aber kein feines IP-Rate-Limit auf Code-Raten | **Gut** – wie RTDB (Security Rules + App Check) | **Sehr gut** – volle Kontrolle (Rate-Limiter + optional Cloudflare-Proxy davor) | **Gut** – Custom Go Hooks (`OnRealtimeConnectRequest`) + Reverse-Proxy Rate-Limiting | **Mittel** – nur über eigenen Auth-Endpoint absicherbar | **Mittel** – nur über eigenen Auth-Endpoint absicherbar |
| **Datenschutz (DSGVO, EU-Region)** | **Sehr gut** – `jurisdiction("eu")` für DO-Ausführung & SQLite; keine User-Konten; US-Anbieter mit DPA/DPF/SCCs (s. Kap. 6) | **Gut** – Region `eu-central-1` (Frankfurt), DPA/SCCs; aber anonyme Auth legt echte Zeilen in `auth.users` an (Cleanup nötig) | **Eingeschränkt** – DB in `europe-west1` (EU), **aber Firebase Auth verarbeitet Daten ausschließlich in den USA** | **Eingeschränkt** – DB in `eur3`/`europe-west3`, **aber Firebase Auth US-only** | **Exzellent** – 100 % DE-Hoster (Hetzner), kein US-Drittlandtransfer | **Exzellent** – 100 % DE-Hoster (Hetzner), kein US-Drittlandtransfer | **Schlecht im Free/Pro** – EU-Routing erst ab **Business ($349+/Mo.)** | **Gut** – dedizierter `eu`-Cluster (AWS Irland) bereits im Sandbox-Tarif verfügbar |
| **Kosten 0 / 1k / 50k MAU** | **$0 / $0–$5 / ~$5–$10** | **$0* / $0*–$25 / ~$110** (*Free pausiert nach 7 Tagen Inaktivität!) | **$0 / $0 / ~$5–$15** (Blaze ohne Hard-Cap) | **$0 / $0–$3 / ~$30–$35** (Blaze ohne Hard-Cap) | **~€7 / ~€7 / ~€7–€20** | **~€7 / ~€7 / ~€7–€20** | **$0 / $29–$35 / $1.149–$1.999** | **$0 / $0–$49 / $299** |
| **Betriebsaufwand** | **Sehr gering** – Serverless (`wrangler deploy`), kein Patching, kein Skalieren | **Gering** – Managed; aber Free-Auto-Pause + Aufräumen anonymer User-Records nötig | **Sehr gering** – Managed; aber TTL-Cleanup für RTDB erfordert Cloud Function/Cron | **Sehr gering** – Managed + native TTL-Policy (kostenpflichtig als Deletes) | **Mittel–Hoch** – VPS-Updates, TLS/Caddy, Monitoring, Backups, Ausfallsicherheit | **Mittel** – Single Binary, aber VPS-Betrieb + Custom-Go-Code für sauberes Ephemeral-Messaging | **Gering–Mittel** – Managed Pub/Sub, aber eigener Auth-Server bleibt zu betreiben | **Gering–Mittel** – Managed Pub/Sub, aber eigener Auth-Server bleibt zu betreiben |
| **Lock-in** | **Gering** – Protokoll ist Standard-JSON-over-WS; nur ~300 Zeilen DO-Adapter Cloudflare-spezifisch | **Mittel** – Postgres/Auth sind Open Source (self-hostbar), Realtime-Client aber Supabase-spezifisch | **Hoch** – proprietäres SDK, Security Rules, JSON-Sync-Semantik | **Hoch** – proprietäres SDK, Dokumentenmodell, Query/Rule-Engine | **Keiner** – Standard-WebSockets, überall hostbar | **Gering** – Open Source (MIT), aber SSE/Collection-Client-Semantik | **Mittel–Hoch** – proprietäres SDK & Token-Modell | **Mittel–Hoch** – proprietäres SDK & Channel-Auth-Modell |

### Kurzkommentare zu den ausgeschiedenen Optionen
- **Supabase Realtime:** Grundsätzlich attraktiv (Frankfurt-Region, gutes Flutter-SDK), scheitert aber an drei praktischen Punkten: (1) Der Free-Plan **pausiert nach 7 Tagen Inaktivität** (Dealbreaker für ein Side-Project / ruhige Wochen). (2) Broadcast speichert nichts — für sauberen Reconnect-Catch-up bräuchte man zusätzlich Postgres-Tabellen + RLS + Cleanup-Cron. (3) Bei 50k MAU treiben Fan-out-Message-Counting (Publish + jede Auslieferung zählt) und Peak-Connection-Blöcke ($10 pro 1.000 extra Peak-Connections) die Rechnung auf **~$110/Monat**.
- **Firebase (RTDB & Firestore):** Technisch ausgereift, aber die **US-only Verarbeitung von Firebase Auth** bei gleichzeitigem Ziel „ohne Konto, DSGVO-sauber“ ist unnötiger Ballast. Zudem passt das Datenbank-Synchronisationsmodell (Dokumente/Pfade) schlechter zum expliziten Host-autoritativen Event-Log für BLE (#3), und Blaze kennt kein hartes Kosten-Cap. Bei Firestore fallen zusätzlich bezahlte TTL-Deletes ins Gewicht.
- **PocketBase:** Großartiges Tool für klassische CRUD-Apps, aber für ephemere Live-Räume ein Mismatch: Realtime basiert auf **Server-Sent Events (SSE)** (unidirektional) und setzt standardmäßig SQLite-Record-Writes voraus. Wer stattdessen Custom-Go-Routen mit WebSockets in PocketBase schreibt, kann direkt einen schlanken Go-WebSocket-Server ohne PocketBase-Schicht betreiben.
- **Ably & Pusher:** Ably hat auf ein **MAU-Preismodell** umgestellt — ab 500 MAU kostenpflichtig, bei 50k MAU über **$1.149/Mo.** (ohne EU-Routing!) bzw. **$1.999/Mo.** (mit EU-Routing). Pusher skaliert zwar per Peak-Connections statt MAU, liegt bei 50k MAU aber dennoch bei **$299/Mo.** (Business) — und *beide* erfordern für sichere Client-zu-Client-Räume ohnehin einen eigenen Auth-Server.

---

## 3. Kostenschätzung bei 0 / 1k / 50k MAU

### Explizite Nutzungsannahmen (konservativ kalkuliert)
| Parameter | Annahme | Begründung |
|---|---|---|
| **Spieleabende pro MAU/Monat** | **2 Sessions / MAU** | Typische Gelegenheitsspiel-Nutzung (2× pro Monat am Tisch) |
| **Geräte pro Raum** | **Ø 3 Geräte** | Spanne 2–8; viele Gruppen spielen zu 2–4 Geräten |
| **Räume pro Monat** | `MAU × 2 / 3` | 1k MAU ≈ **667 Räume/Mo.** · 50k MAU ≈ **33.333 Räume/Mo.** |
| **Session-Dauer** | **90 Minuten** | ~3 Partien à 13 Runden × ~4 Spieler-Slots |
| **Domain-Events pro Raum** | **200 Events** | ~156 Punkte-Einträge + ~44 Steuer-/Join-/Undo-/Spielstart-Events |
| **Payload pro Event** | **~350 Bytes** (inkl. JSON-Envelope) | Kompakt genug für BLE-MTU & geringe Bandbreite |
| **Fan-out-Faktor** | **1 Inbound + 3 Outbound = 4 Deliveries/Event** | Relevant für Plattformen, die jede Auslieferung zählen (Supabase, Pusher) |
| **HTTP / WS-Upgrade-Requests** | **8 Requests / Raum** | 1× Raum erstellen + 3× WS-Connect + Puffer für Reconnects |
| **Wochenend-Peak (Clustering!)** | **6 % der MAU gleichzeitig online** | Spieleabende ballen sich Fr/Sa 19–23 Uhr: 1k MAU → **~60 Peak-Connections** · 50k MAU → **~3.000 Peak-Connections** |

### Monatliche Mengengerüste
| Kennzahl | 0 MAU (Dev/Ruhe) | 1.000 MAU | 50.000 MAU |
|---|---|---|---|
| Räume / Monat | < 10 | ~667 (~22/Tag) | ~33.333 (~1.100/Tag; Fr/Sa bis ~3.500/Abend) |
| Eingehende WS-Events / Monat | < 2.000 | ~133.400 | ~6.670.000 |
| Fan-out-Message-Deliveries / Monat | < 8.000 | ~533.600 | ~26.680.000 |
| HTTP / WS-Connects / Monat | < 80 | ~5.300 | ~267.000 |
| Peak-Connections (gleichzeitig) | < 10 | ~60 (Spanne 50–100) | ~3.000 (Spanne 2.500–5.000) |
| Daten-Egress (inkl. Protokoll-Overhead) | < 5 MB | ~0,25 GB | ~12–15 GB |

### Kostenvergleich (USD/EUR pro Monat, Stand Ende 2026)

| Anbieter / Architektur | 0 MAU | 1.000 MAU | 50.000 MAU | Wichtigster Kostentreiber / Hinweis |
|---|---|---|---|---|
| **Cloudflare Workers + DO (SQLite + WS Hibernation)** | **$0** (Free) | **$0** (Free) oder **$5** (Paid empfohlen) | **$5 – $10** (Paid) | Basis $5/Mo. deckt fast alles ab; **Hibernation API ist Pflicht** (ohne Hibernation wären 33k Räume × 90 Min. ≈ 23 Mio. GB-s ≈ ~$280/Mo.!). |
| **Supabase Realtime (EU)** | **$0*** *(Auto-Pause nach 7d)* | **$0*** (Free) / **$25** (Pro, empfohlen) | **~$110** ($100–$140) | Pro $25 + 3×1k extra Peak-Connections (+$30) + ~22 Mio. extra Fan-out-Messages à $2,50/M (+$55). |
| **Firebase RTDB (`europe-west1`)** | **$0** (Spark) | **$0** (Spark bis 100 Peak; Blaze ~$0) | **~$5 – $15** (Blaze) | 10 GB Download frei, darüber $1/GB; Auth bis 50k MAU frei (ab 50.001 MAU ~$0,0055/MAU). Kein Hard-Cap. |
| **Cloud Firestore (`eur3`)** | **$0** (Spark) | **$0 – $3** (Blaze bei WE-Peaks) | **~$30 – $35** (Blaze) | ~6,1M extra Writes (~$11) + ~18,5M extra Reads (~$11) + ~6,1M bezahlte TTL-Deletes (~$11). |
| **Hetzner Cloud VPS (CX23 DE, Go-WS oder PocketBase)** | **~€7** (€5,99 netto inkl. IPv4) | **~€7** | **~€7 – €20** | 1× CX23 (2 vCPU, 4 GB RAM, 20 TB Traffic) schafft >10k WS; €15–€20 bei 2 Knoten + LB für HA. |
| **Ably (MAU-Modell)** | **$0** (Free ≤500 MAU) | **$29 – $35** (Pro, ohne EU) / **$349** (Business, EU) | **$1.149** (Pro, ohne EU) / **$1.999** (Business, EU) | Neues MAU-Pricing macht kostenlose Consumer-Apps extrem teuer; EU-Routing erst ab Business. |
| **Pusher Channels (`eu`-Cluster)** | **$0** (Sandbox ≤100 Peak) | **$0** (≤100 Peak) / **$49** (Startup ≤500 Peak) | **$299** (Business ≤5k Peak, 10M Msg/Tag) | Harte Stufen nach Peak-Connections & Tages-Messages (Fan-out zählt mit). |

#### Detailrechnung Cloudflare Durable Objects bei 50.000 MAU (Workers Paid Plan = $5/Monat)
- **Worker-Requests:** ~267.000 HTTP/Upgrade-Requests (10 Mio. inklusive → **$0 Overage**).
- **DO-Requests (mit 20:1 WebSocket-Metering):** 6,67 Mio. eingehende WS-Frames ÷ 20 = **333.500 billable Requests** + ~267k Connects + ~33k Alarms = **~634k DO-Requests** (1 Mio. inklusive → **$0 Overage**; ausgehende Broadcasts & Auto-Response-Pings sind kostenlos).
- **DO Compute Duration (mit Hibernation API):** Objekt wacht pro Event nur ~50 ms auf: `6,67 Mio. × 0,05 s × 0,128 GB ≈ 42.700 GB-s` (400.000 GB-s inklusive → **$0 Overage**).
- **DO SQLite Storage:** ~6,7 Mio. Event-Inserts + ~6,7 Mio. Deletes beim TTL-Cleanup + ~33k Alarms ≈ **~13,5 Mio. Rows Written** (50 Mio. inklusive → **$0**); ~20 Mio. Rows Read (25 Mrd. inklusive → **$0**); < 50 MB gleichzeitiger Speicher (5 GB inklusive → **$0**).
- **Egress:** **$0** (bei Workers unbegrenzt frei).
- **Gesamtkosten bei 50k MAU:** **$5,00 / Monat** (mit Puffer für Reconnect-Stürme/Snapshots/Diagnostics: **$5–$10 / Monat**).

---

## 4. Raum-Code-Format, TTL & Missbrauchsschutz

### 4.1 Raum-Code-Format
- **Format:** **6 Zeichen**, gruppiert als `XXX-XXX` in der UI (z. B. `K7M-4NP`), case-insensitive bei der Eingabe, Bindestrich/Leerzeichen werden ignoriert.
- **Alphabet (31 Zeichen, verwechslungsfrei):** `23456789ABCDEFGHJKMNPQRSTUVWXYZ` (ohne `0`, `O`, `1`, `I`, `L` — keine Verwechslung beim Vorlesen am Tisch).
- **Entropie:** $31^6 = 887{.}503{.}681$ mögliche Codes (~29,7 Bit). Selbst bei 10.000 gleichzeitig offenen Räumen liegt die Zufallstreffer-Wahrscheinlichkeit bei ~1 : 88.750.
- **Optional:** Kleine Bad-Word-Filterliste beim Generieren (verhindert peinliche 3er-Blöcke), Kollisionsprüfung durch `GET`/Status-Check im Ziel-DO vor Aktivierung.

### 4.2 QR-Code & Beitritts-Flow (ohne Konto)
- **QR-Inhalt (Universal Link / Deep Link):**
  `https://kniffex.app/j/K7M4NP#k=9f3a7c1e8b2d40a5`
  - `K7M4NP` = lesbarer Raum-Code (identifiziert das Durable Object).
  - `#k=<64-Bit-Hex-Join-Secret>` = URL-Fragment (wird im Browser nie an Server-Logs gesendet; die App liest es lokal aus dem QR-Code).
- **Zwei Beitrittswege:**
  1. **QR-Scan (Standard am Tisch):** Client sendet `roomCode` + `joinSecret` → sofortiger Beitritt ohne Rückfrage.
  2. **Manuelle Code-Eingabe:** Client sendet nur `roomCode`. Solange der Raum **offen** ist (Standard in den ersten 5 Min. oder bis Host sperrt), darf das Gerät beitreten; optional zeigt der Host eine kurze Toast-Meldung „*Gerät beigetreten*“ und kann den Raum mit einem Tipp **sperren (`room_lock`)** oder ein Stör-Gerät entfernen (`kick`).
- **Kryptografische Rollen-Tokens (statt User-Accounts):**
  - Bei `POST /rooms` erzeugt das DO ein zufälliges `hostToken` (256-Bit, nur im sicheren App-Speicher des Host-Geräts) und speichert dessen SHA-256-Hash im DO-SQLite.
  - Jeder beitretende Client erhält beim ersten Join ein `clientToken` (gebunden an `deviceId`) für nahtlose Reconnects ohne Neu-Autorisierung.

### 4.3 Missbrauchsschutz
1. **Edge Rate-Limiting (Cloudflare Workers `ratelimits`-Binding, Free & Paid):**
   - `POST /rooms`: max. **5 Räume / Minute** pro IP.
   - `GET /rooms/:code/ws` (fehlgeschlagene Joins / unbekannter Code): max. **10 Fehlversuche / Minute** pro IP → macht Code-Brute-Force bei 887 Mio. Kombinationen praktisch unmöglich.
2. **Pro-Raum-Schutz im Durable Object:**
   - Hartes Limit: max. **8 gleichzeitige Geräte** pro Raum (Issue #4: 2–8 Geräte).
   - Frame-Limit: max. **4 KB pro WebSocket-Nachricht** (für Standard-Events/Intents; Snapshots max. 32 KB).
   - Event-Rate-Limit pro Socket: z. B. Token-Bucket **10 Nachrichten / 5 s** (verhindert Flooding/Spam).
   - **Raum-Sperre:** Host kann jederzeit `room_lock: true` senden — neue unbekannte `deviceId`s werden abgewiesen, bestehende Geräte dürfen weiterhin reconnecten.
3. **Eskalationsstufe (erst bei realem Bot-Missbrauch nötig):**
   - Verifikation von **Google Play Integrity** / **Apple App Attest** direkt im Worker beim `POST /rooms` (ohne Firebase-SDK nötig).

### 4.4 TTL & Automatisches Aufräumen
| Zustand | TTL | Verhalten |
|---|---|---|
| **Leerer Raum (Host erstellt, niemand joint, kein Event)** | **30 Min.** | Alarm räumt verwaiste Test-Räume auf |
| **Inaktiver laufender Raum (letztes Event)** | **4 Stunden** | Deckt lange Essens-/Spielpausen am Abend ab |
| **Maximale Raum-Lebensdauer (Hard-TTL)** | **24 Stunden** | Deckt Nachschauen am nächsten Tag; danach garantiert gelöscht |
| **Host beendet Raum explizit (`room_close`)** | **5 Min. Grace** | Clients erhalten Abschluss-Event; nach 5 Min. komplettes Löschen |

- **Technische Umsetzung im Durable Object:** Bei jedem akzeptierten Event setzt das DO `ctx.storage.setAlarm(min(now + 4h, createdAt + 24h))`. Löst der Alarm aus, schließt `alarm()` alle offenen WebSockets mit Close-Code `4000` (`room_expired`) und ruft `await ctx.storage.deleteAll()` auf. Danach existieren **0 Bytes** gespeicherte Raumdaten und es fallen keine weiteren Kosten an.

---

## 5. Host-autoritative Architektur & Event-Log-Nachrichtenformat (Online + BLE #3)

### 5.1 Konfliktmodell: Host-autoritative Event-Log-Replikation
Kniffex nutzt eine **Single-Writer-Event-Log-Architektur**, bei der **ausschließlich das Host-Gerät** den kanonischen Spielzustand weiterschreibt (und die Regel-Engine aus #5 ausführt):

```text
Client-Gerät                  Transport (DO-WebSocket ODER BLE)                 Host-Gerät (Regel-Engine)
     │                                       │                                              │
     ├── cmd (score_set, cmdId="c1") ───────►│────────── weitergeleitet ───────────────────►│
     │                                       │                                   Validierung gegen Engine:
     │                                       │                                   - Feld noch frei?
     │                                       │                                   - Slot-Berechtigung ok?
     │                                       │                                   - Punkte korrekt berechnet?
     │                                       │                                              │
     │◄────────── ev (seq=42, ...) ──────────┤◄── ev (seq=42, cmdId="c1") ──────────────────┤
     │            (im DO gepuffert           │
     │             & an alle verteilt)       │
```

- **Kein CRDT / kein 3-Way-Merge nötig:** Da ein Spieleabend mit 2–8 Personen am Tisch streng sequenziell verläuft (~1 Zug alle 30–60 s), eliminiert das Host-autoritative Modell alle Konflikte deterministisch.
- **Idempotenz (`cmdId`):** Sendet ein Client denselben Intent nach kurzem Verbindungsabbruch doppelt, erkennt der Host die bereits verarbeitete `cmdId` und sendet einfach das bestehende `cmd_ack` / `ev` zurück (kein doppelter Eintrag).
- **Konfliktlösung bei parallelen Eingaben:** Tippen zwei Geräte zufällig gleichzeitig auf dasselbe Feld desselben Spielers, verarbeitet der Host das zuerst eintreffende `cmd` (`seq=N`) und lehnt das zweite sauber mit `cmd_reject` (`reason: "cell_already_filled"`) ab.
- **Rolle des Durable Objects (Online):** Das DO enthält **keine Spielregeln**. Es prüft lediglich:
  1. Darf nur der authentifizierte Host `ev`-Nachrichten senden (mit streng monotonem `seq == lastSeq + 1`)?
  2. Speichert jedes bestätigte `ev` in seiner SQLite-Tabelle `events(seq INTEGER PRIMARY KEY, payload TEXT)`.
  3. Verteilt `ev` an alle verbundenen Clients.
  4. Beantwortet `sync_req(afterSeq)` von reconnecting Clients **direkt aus dem DO-SQLite-Puffer** (funktioniert sogar, während der Host kurz im Hintergrund ist!).
- **Host-Disconnect & Recovery:**
  - Geht das Host-Handy kurz in Standby (iOS kappt WS nach ~30 s), markiert das DO den Host als `host_away` und informiert die Clients. Clients sehen weiterhin den aktuellen Stand (Read-only). Öffnet der Host die App wieder, authentifiziert er sich mit `hostToken` und macht nahtlos weiter.
  - Für den Notfall („Host-Akku leer“): Optionaler `host_handoff` — da jeder Client das vollständige lokale Event-Log bis `lastSeq` besitzt, kann der Host aktiv übergeben oder ein anderes Gerät nach Bestätigung/Timeout die Host-Rolle im DO übernehmen (das DO rotiert dabei das `hostToken`).

### 5.2 Gemeinsame Transport-Abstraktion für Flutter (Online + BLE)
Die Spiellogik und UI hängen ausschließlich an einem transportagnostischen Dart-Interface:

```dart
abstract interface class RoomTransport {
  Stream<WireEnvelope> get incoming;
  Stream<TransportStatus> get status;
  Future<void> send(WireEnvelope message);
  Future<void> close();
}
```
- `WebSocketRoomTransport`: sendet `WireEnvelope` als UTF-8 JSON Text-Frame über `web_socket_channel` an das Cloudflare Durable Object (inkl. Exponential-Backoff-Reconnect + `sync_req`).
- `BleRoomTransport` (#3): sendet **exakt dasselbe `WireEnvelope`-JSON** über GATT Write / Notify (Host = Peripheral, Client = Central). Bei Nachrichten größer als `MTU - 3` (typisch > 182–509 Bytes, z. B. bei `sync_res` / Snapshots) zerlegt ausschließlich `BleRoomTransport` transparent in Chunks (z. B. 3-Byte-Header `[msgId, seqIdx, totalChunks]`), sodass Domain-Code und JSON-Schema 100 % identisch bleiben.

### 5.3 Nachrichtenformat-Skizze (JSON, Protokollversion `v: 1`)

**Designziel für BLE-Kompatibilität (#3):** Alle häufigen Live-Nachrichten (`cmd`, `ev`, `cmd_ack`) bleiben kompakt (**< 220 Bytes UTF-8**), sodass sie bei ausgehandelter BLE-MTU (iOS ≥ 185–512 B, Android bis 517 B) typischerweise in **eine einzige BLE-Notification** ohne Chunking passen.

#### 1) Handshake (`hello` → `welcome`)
```json
// Client -> Transport (Online: nach WS-Open; BLE: nach Characteristic-Subscribe)
{
  "v": 1,
  "t": "hello",
  "room": "K7M4NP",
  "dev": "d_9a3f1c",
  "name": "Lisa",
  "role": "client",
  "tok": "ct_...",
  "lastSeq": 14
}
```
```json
// Transport/Host -> Client
{
  "v": 1,
  "t": "welcome",
  "room": "K7M4NP",
  "hostDev": "d_1b2e4a",
  "hostOnline": true,
  "locked": false,
  "headSeq": 18,
  "peers": [
    { "dev": "d_1b2e4a", "name": "Flo", "role": "host", "online": true },
    { "dev": "d_9a3f1c", "name": "Lisa", "role": "client", "online": true }
  ]
}
```

#### 2) Client-Intent (`cmd`) & Host-Antwort (`cmd_reject`)
```json
// Client -> Host (z. B. 5 Würfel angetippt für Kategorie "full_house")
// Größe: ~145 Bytes
{
  "v": 1,
  "t": "cmd",
  "id": "c_01J9X7",
  "dev": "d_9a3f1c",
  "op": "score_set",
  "p": {
    "g": 1,
    "slot": "s_lisa",
    "cat": "fh",
    "dice": [3, 3, 5, 5, 5]
  }
}
```
*(Hinweis zu Q1 aus #1: Bei langem Druck = direkte Zahleneingabe wird statt `"dice"` das Feld `"val": 25, "manual": true` gesendet.)*

```json
// Host -> Client (nur bei Ablehnung; bei Erfolg gilt das broadcastete "ev" mit gleichem "cmdId" als ACK)
{
  "v": 1,
  "t": "cmd_reject",
  "id": "c_01J9X7",
  "reason": "cell_filled"
}
```

#### 3) Kanonisches Host-Event (`ev`) — das eigentliche Event-Log
```json
// Host -> Alle (über DO gespeichert & gefan-outet, oder direkt per BLE-Notify)
// Größe: ~185 Bytes
{
  "v": 1,
  "t": "ev",
  "seq": 19,
  "ts": 1797614520,
  "cmdId": "c_01J9X7",
  "by": "d_9a3f1c",
  "op": "score_set",
  "p": {
    "g": 1,
    "slot": "s_lisa",
    "cat": "fh",
    "dice": [3, 3, 5, 5, 5],
    "pts": 25
  }
}
```

Weitere kanonische Event-Typen (`op`):
- `room_init`: Regeln & Hausregeln (`rules: { "bonusThreshold": 63, "bonusPts": 35, "extraKniffel": false }`)
- `slot_upsert` / `slot_remove`: Spieler-Slot (Person oder Team, zugeordnete `ownerDev`, Anzeigename — deckt Q4 ab)
- `game_start` / `game_end`: Neues Spiel innerhalb desselben Spieleabends (deckt Q9 ab)
- `score_undo`: Macht Eintrag rückgängig (`{ "g": 1, "slot": "s_lisa", "cat": "fh" }`)
- `room_lock`: Sperrt/entsperrt neue Beitritte (`{ "locked": true }`)
- `host_handoff`: Übergibt Host-Autorität an anderes Gerät (`{ "newHostDev": "d_9a3f1c" }`)

#### 4) Reconnect / Catch-up (`sync_req` → `sync_res`)
```json
// Client -> DO (Online) oder Client -> Host (BLE)
{
  "v": 1,
  "t": "sync_req",
  "afterSeq": 14
}
```
```json
// DO (aus SQLite) oder Host -> Client
{
  "v": 1,
  "t": "sync_res",
  "headSeq": 19,
  "events": [
    { "v": 1, "t": "ev", "seq": 15, "ts": 1797614310, "by": "d_1b2e4a", "op": "score_set", "p": { "g": 1, "slot": "s_flo", "cat": "6", "dice": [6, 6, 6, 2, 1], "pts": 18 } }
  ]
}
```
*Hinweis für BLE (#3):* Bei langen Spieleabenden (z. B. > 200 Events) kann `sync_res` entweder in Seiten (`limit: 20`, `hasMore: true`) oder optional als kompakter `snapshot` + nachfolgende Delta-Events übertragen werden, um die BLE-Übertragungszeit < 1 s zu halten.

#### 5) Keepalive (`ping` / `pong`)
```json
{ "v": 1, "t": "ping" }
{ "v": 1, "t": "pong" }
```
Im Cloudflare Durable Object über `ctx.setWebSocketAutoResponse(new WebSocketRequestResponsePair('{"v":1,"t":"ping"}', '{"v":1,"t":"pong"}'))` registriert — beantwortet Keepalives am Edge **ohne das Durable Object aufzuwecken und ohne Kosten**.

---

## 6. Datenschutz & DSGVO-Hinweise

1. **Privacy by Design / Datenminimierung (Art. 5 DSGVO):**
   - Keine Registrierung, keine E-Mail, keine Telefonnummer, kein Passwort, keine Tracking-/Werbe-IDs.
   - Verarbeitete Inhaltsdaten beschränken sich auf frei gewählte Spitznamen (z. B. „Anna“), ephemere Zufalls-IDs (`deviceId`) und Spielstände.
   - Der langfristige Spieleabend-Verlauf (Q9) wird **ausschließlich lokal auf dem Gerät** gespeichert, nicht in der Cloud.
2. **EU-Datenresidenz (`jurisdiction("eu")`):**
   - Alle Durable-Object-Instanzen (Laufzeit + SQLite-Event-Log) werden über `env.ROOMS.jurisdiction("eu")` verbindlich in EU-Rechenzentren betrieben.
   - **Wichtige rechtliche Differenzierung bei Cloudflare:** Die `jurisdiction("eu")`-Einstellung gilt verbindlich für den Durable-Object-Code und die SQLite-Daten. Der initiale TLS-/WebSocket-Einstieg erfolgt jedoch über Cloudflares globales Anycast-Edge (für Nutzer in DACH/EU faktisch an EU-PoPs wie Frankfurt/München/Wien/Zürich; strenge Edge-Pinning-Garantien bietet Cloudflare erst mit der Enterprise-„Data Localization Suite“).
3. **IP-Adressen & Auftragsverarbeitung (AVV / DPA):**
   - IP-Adressen gelten nach DSGVO als personenbezogene Daten. Sie werden im Worker **nicht** im Durable Object gespeichert und **nicht** geloggt, sondern nur flüchtig im Edge-Arbeitsspeicher für das Rate-Limiting genutzt.
   - Mit Cloudflare (US-Konzern mit EU-Niederlassungen) wird der Standard-AVV/DPA (inkl. EU-US Data Privacy Framework Zertifizierung & EU-Standardvertragsklauseln) abgeschlossen und in der Datenschutzerklärung der App transparent aufgeführt.
   - *Vergleich zu Firebase:* Firebase Auth verarbeitet Daten **immer in den USA** (inkl. IP-Speicherung für mehrere Wochen und bis zu 180 Tagen Löschfrist aus Backups). Die Cloudflare-DO-Lösung ohne Auth-Drittanbieter ist datenschutzrechtlich deutlich sparsamer.
4. **Automatisches Löschkonzept (Art. 5 Abs. 1 lit. e DSGVO):**
   - Spätestens 24 Stunden nach Raumerstellung (bzw. 4h Inaktivität) löscht der DO-Alarm alle gespeicherten Raumdaten restlos (`ctx.storage.deleteAll()`).

---

## 7. Risiken & Gegenmaßnahmen

| Risiko | Auswirkung | Gegenmaßnahme |
|---|---|---|
| **WebSocket Hibernation falsch genutzt** (z. B. `ws.accept()` statt `ctx.acceptWebSocket()`, oder `setInterval` im DO) | DO schläft nicht ein → Duration-Kosten explodieren bei 50k MAU (~$280 statt $5/Mo.) | Strikt Hibernation API nutzen (`ctx.acceptWebSocket`, `webSocketMessage`, `setWebSocketAutoResponse` für Ping/Pong); Lasttest + Cloudflare-Billing-Alerts ab Launch. |
| **Host-App geht in den Hintergrund / Display aus (iOS/Android)** | iOS trennt WebSockets nach ~30 s im Hintergrund; neue Client-Intents können kurz nicht bestätigt werden | DO hält Raum & Event-Log am Leben; Clients bleiben verbunden (Read-only + Banner „Host pausiert“). Host reconnectet automatisch per `hostToken`. Optionaler „Host übergeben“-Mechanismus für Akku-Ausfall. |
| **Hartes Tageslimit im Workers Free Plan (100k Req/Tag)** | Bei viralem Peak oder Missbrauch schlagen Requests im Free Plan mit HTTP-Fehlern fehl | Für Entwicklung/Beta Free Plan nutzen; vor öffentlichem Store-Release auf Workers Paid ($5/Mo.) wechseln + Usage-Alerts einrichten. |
| **Raum-Code-Griefing / Brute-Force** | Fremde könnten versuchen, zufällige Codes zu erraten und fremde Räume zu stören | 31⁶ ≈ 887 Mio. Codes + IP-Rate-Limiting + QR-Join-Secret `#k=` + Host-Sperre (`room_lock`) + Kick-Funktion + max. 8 Geräte. |
| **Protokoll-Drift zwischen Online (#4) und BLE (#3)** | Zwei unterschiedliche Sync-Pfade erzeugen schwer auffindbare Bugs | Gemeinsames Dart-Protokollpaket (`WireEnvelope`, Event-Reducer, Regel-Engine-Bridge) + automatisierte Vertragstests gegen `InMemoryRoomTransport`. |
| **Anbieterwechsel / Cloudflare-Pricing-Änderung** | Mögliche Preis- oder Konditionsänderungen in der Zukunft | Backend bewusst dumm halten (~300 Zeilen Relay/Buffer ohne Spiellogik); offenes JSON-over-WS-Protokoll ermöglicht Migration auf Go-Server (Hetzner) ohne Client-Umbau. |

---

## 8. Quellen

- **Cloudflare Workers Pricing (Free & Paid):** https://developers.cloudflare.com/workers/platform/pricing/
- **Cloudflare Durable Objects Pricing (Requests, Duration, SQLite Storage, 20:1 WS-Metering):** https://developers.cloudflare.com/durable-objects/platform/pricing/
- **Cloudflare Durable Objects Limits (WS Connections, Storage, CPU):** https://developers.cloudflare.com/durable-objects/platform/limits/
- **Cloudflare Durable Objects WebSocket Hibernation API:** https://developers.cloudflare.com/durable-objects/best-practices/websockets/
- **Cloudflare Durable Objects Jurisdictions (`eu`) & Data Localization:** https://developers.cloudflare.com/durable-objects/reference/data-location/
- **Cloudflare Workers Rate Limiting Binding:** https://developers.cloudflare.com/workers/runtime-apis/bindings/rate-limit/
- **Supabase Pricing & Quotas (Free/Pro, MAU, Realtime):** https://supabase.com/pricing
- **Supabase Realtime Limits & Pricing (Fan-out, Connections):** https://supabase.com/docs/guides/realtime/limits
- **Supabase Realtime Authorization (RLS auf `realtime.messages`):** https://supabase.com/docs/guides/realtime/authorization
- **Supabase Anonymous Sign-Ins:** https://supabase.com/docs/guides/auth/auth-anonymous
- **Supabase Free Plan Pausing (7 Tage Inaktivität):** https://supabase.com/docs/guides/platform/migrating-and-upgrading-projects#pausing
- **Firebase Pricing (Spark/Blaze, RTDB, Firestore, Auth):** https://firebase.google.com/pricing
- **Firebase Privacy & Security (GDPR, Firebase Auth US-Verarbeitung):** https://firebase.google.com/support/privacy
- **Firebase Realtime Database Locations (`europe-west1`):** https://firebase.google.com/docs/projects/locations
- **Firebase App Check (Play Integrity / App Attest):** https://firebase.google.com/docs/app-check
- **Hetzner Cloud Pricing (CX23 / CAX11, EU-Standorte DE/FI):** https://www.hetzner.com/cloud/
- **PocketBase Docs (Realtime SSE, Custom Go Routes):** https://pocketbase.io/docs/api-realtime/
- **Ably Pricing (MAU-Modell, Free/Pro/Business, EU-Routing):** https://ably.com/pricing
- **Pusher Channels Pricing (Sandbox/Startup/Pro/Business, `eu`-Cluster):** https://pusher.com/channels/pricing/
- **Flutter / Dart Packages (pub.dev):**
  - `web_socket_channel`: https://pub.dev/packages/web_socket_channel
  - `supabase_flutter`: https://pub.dev/packages/supabase_flutter
  - `firebase_database`: https://pub.dev/packages/firebase_database
  - `cloud_firestore`: https://pub.dev/packages/cloud_firestore
  - `pocketbase`: https://pub.dev/packages/pocketbase
  - `ably_flutter`: https://pub.dev/packages/ably_flutter
  - `pusher_channels_flutter`: https://pub.dev/packages/pusher_channels_flutter
