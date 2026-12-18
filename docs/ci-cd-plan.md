# CI/CD- und Release-Plan (Kniffex)

> **Kontext:** Epic #1 · Issue #9 · Repo: `FlorianFriebe/kniffex` (derzeit **privat**, Default-Branch `master`) · Stand: Dezember 2026
> **Monorepo-Struktur:** `packages/kniffex_engine` (Pure Dart, existiert) · `app/` (Flutter iOS + Android, geplant) · `backend/` (Cloudflare Workers + Durable Objects in TypeScript, geplant) · Vertrieb/Store-Launch (Q10) zurückgestellt, aber sauber vorzubereiten.

---

## 1. Empfehlung (Kurzfassung)

1. **Release-Strategie:** **Conventional Commits (via Squash-Merge auf `main`) + `release-please` (Manifest-Modus) mit Release-PRs.** Normale Merges auf `main` erzeugen **keine** Store-Releases, sondern aktualisieren lediglich einen laufenden Release-PR mit Version-Bump (`pubspec.yaml` / `package.json`) und `CHANGELOG.md`. Erst das bewusste Mergen des Release-PRs erzeugt Git-Tags (`app-vX.Y.Z`, `backend-vX.Y.Z`) und triggert den echten Store-/Prod-Release.
2. **Interne Test-Builds vs. Kostenkontrolle:**
   - **Android:** Automatischer Build auf `main` (nur bei Änderungen in `app/**` oder `packages/kniffex_engine/**`) auf günstigem Linux-Runner (`ubuntu-latest`, ~$0,03/Build) → zunächst als GitHub-Artifact, ab Phase 3 auf den Google Play **Internal Testing Track**.
   - **iOS:** **Nicht** bei jedem PR und **nicht** bei jedem Push auf `main` bauen! Ein `macos-26`-Runner kostet **$0,062/Min.** (~10,3× Linux). iOS-Builds laufen gezielt bei echten Releases (`app-v*`), manuell (`workflow_dispatch`) sowie optional 1× wöchentlich als Nightly-Smoke-Build (nur bei Code-Änderungen). So bleibt der gesamte CI-Betrieb im **GitHub Free Tier ($12/Monat Guthaben → $0 Zusatzkosten)**.
3. **Backend (`backend/`):** Automatischer **Staging-Deploy** bei Push auf `main` (nur bei `backend/**`-Änderungen) via `cloudflare/wrangler-action` v4 inkl. `/health`-Smoke-Test; **Production-Deploy** ausschließlich über Backend-Release (`backend-v*`) oder manuellen Trigger — entscheidend wegen **irreversibler Durable-Object-Migrationen**.
4. **Signierung & Sicherheit:**
   - **Android:** Play App Signing + Upload-Keystore; Play-Store-Upload authentifiziert über **Google Cloud Workload Identity Federation (OIDC)** (`google-github-actions/auth` + `r0adkll/upload-google-play`) — **ohne langlebigen Service-Account-JSON-Key**.
   - **iOS:** Start mit **Xcode Automatic / Cloud Signing + App Store Connect API Key (`.p8`)** und Upload per `apple-actions/upload-testflight-build` (`wait-for-processing: false`) — minimaler Wartungsaufwand für Solo-Entwickler (kein separates Zertifikats-Repo, kein Ruby/Fastlane). Späterer Wechsel auf `fastlane match` jederzeit möglich.
   - **Supply Chain:** Alle Third-Party-Actions auf volle 40-stellige Commit-SHAs gepinnt + Dependabot mit **Cooldown** und **Grouping** + minimale `permissions`.
5. **Default-Branch (`master` → `main`):** **Jetzt umbenennen**, solange noch keine CI-Workflows, Branch-Protection-Regeln, Release-Manifeste oder Store-Skripte auf `master` verweisen (30 Sekunden Aufwand in GitHub-Einstellungen + `git branch -m`). Alle Drafts unter [`docs/ci-cd/drafts/`](ci-cd/drafts/) zielen auf `main` (bei Verbleib auf `master` dort einfach `main` ersetzen).
6. **Wichtiger Plan-Hinweis (Privates Repo):** Da `FlorianFriebe/kniffex` **privat** ist, erzwingt **GitHub Free** weder Branch-Protection-Regeln/Rulesets noch GitHub Environments. Für Phase 1–2 reicht Free (mit PR-Disziplin); ab Phase 3 (Store-/Prod-Secrets & harte Gates) empfiehlt sich **GitHub Pro ($4/Monat)** — entsperrt Rulesets + Environments und erhöht das monatliche Compute-Guthaben von $12 auf $18.

---

## 2. Pipeline-Übersicht (Mermaid)

```mermaid
flowchart TD
    PR["Pull Request → main"] --> CI["ci.yml (ubuntu-latest)"]
    CI --> PF["changes (dorny/paths-filter)"]
    PF -->|"packages/kniffex_engine/**"| ENG["engine: format, analyze, test, coverage"]
    PF -->|"app/** oder engine/**"| APP["app: Flutter analyze, format, test"]
    PF -->|"backend/**"| BE["backend: tsc, lint, vitest, wrangler --dry-run"]
    ENG --> GATE["ci-gate (einziger Required Check)"]
    APP --> GATE
    BE --> GATE

    GATE -->|"Squash-Merge (Conventional Commit)"| MAIN["Push auf main"]

    MAIN --> RP["release-please.yml"]
    MAIN -->|"backend/**"| BESTG["backend.yml → Cloudflare Staging + Smoke-Test"]
    MAIN -->|"app/** oder engine/**"| INT["internal-build.yml → Android AAB (Play Internal)"]

    RP -->|"Neue feat/fix Commits"| RPPR["Release-PR aktualisieren (Version + CHANGELOG)"]
    RPPR -->|"Bewusster Merge durch User"| RP
    RP -->|"app--release_created (app-vX.Y.Z)"| RELMOB["release-mobile.yml (workflow_call)"]
    RP -->|"backend--release_created (backend-vX.Y.Z)"| BEPROD["backend.yml (workflow_call) → Cloudflare Prod"]

    RELMOB --> ANDREL["Android: AAB + R8/Symbols → Play Track (OIDC)"]
    RELMOB --> IOSREL["iOS (macos-26, Xcode 26): IPA → TestFlight / App Store"]

    MAN["Manuell (workflow_dispatch) / Weekly Nightly"] -->|"Optional iOS-Build"| INT
```

---

## 3. Trigger-Matrix

| Trigger | Workflow | Pfadfilter / Bedingung | Runner | Was läuft | Warum |
|---|---|---|---|---|---|
| **Pull Request → `main`** | `ci.yml` | Dynamisch via `dorny/paths-filter` | `ubuntu-latest` | Format, Analyze/Lint, Unit-/Widget-Tests, Coverage, `wrangler --dry-run`; Abschluss-Job `ci-gate` | Schnelles Feedback (< 2–4 Min.), keine teuren macOS-Minuten auf PRs, `ci-gate` verhindert hängende Required Checks |
| **Push auf `main`** | `ci.yml` | Alle betroffenen Komponenten | `ubuntu-latest` | Identische Verifikation auf dem Merge-Commit | Absicherung bei direkten Merges / Überschneidungen |
| **Push auf `main`** | `release-please.yml` | Immer (Laufzeit ~15 s) | `ubuntu-latest` | Analysiert Conventional Commits, pflegt Release-PR; ruft bei gemergtem Release-PR direkt Release-Workflows via `workflow_call` auf | Entkoppelt „Merge“ von „Release“; umgeht die `GITHUB_TOKEN`-Trigger-Sperre sauber |
| **Push auf `main`** | `internal-build.yml` | `app/**`, `packages/kniffex_engine/**` | `ubuntu-latest` | Signiertes Android-AAB bauen → Phase 2: Artifact, Phase 3: Google Play `internal` Track | Kontinuierliche, extrem günstige Test-Builds (~$0,03) auf echten Android-Geräten |
| **Push auf `main`** | `backend.yml` | `backend/**` | `ubuntu-latest` | `npm ci`, Tests, `wrangler deploy --env staging`, `/health`-Smoke-Test | Prüft Worker & Durable-Object-Migrationen automatisch vor Prod |
| **Release-PR-Merge (`app-v*`)** | `release-mobile.yml` *(via `workflow_call` aus `release-please.yml`)* | Nur bei `app--release_created == 'true'` | `ubuntu-latest` + `macos-26` | Android AAB → Play (`closed`/`production` als `draft`/Staged Rollout); iOS IPA (Xcode 26) → TestFlight / App Store Connect | Kontrollierter Store-Release mit konsistenter Version & Changelog |
| **Release-PR-Merge (`backend-v*`)** | `backend.yml` *(via `workflow_call` aus `release-please.yml`)* | Nur bei `backend--release_created == 'true'` | `ubuntu-latest` | Tests + `wrangler deploy` (Production) + `/health`-Check | Keine versehentlichen Prod-Deploys oder ungetesteten DO-Migrationen |
| **Manuell (`workflow_dispatch`)** | `internal-build.yml`, `release-mobile.yml`, `backend.yml` | Explizite Inputs (z. B. `build_ios`, `track`, `environment`) | `ubuntu-latest` / `macos-26` | On-Demand iOS-TestFlight-Build, gezielter Track-Upload, Hotfix-Deploy | Volle Kontrolle für Solo-Dev ohne Dummy-Commits |
| **Nightly / Weekly (`schedule`)** | `internal-build.yml` *(Sonntag 03:00 UTC)* | Nur wenn in den letzten 7 Tagen Commits in `app/**` oder `packages/**` lagen | `macos-26` | iOS-Release-Build-Check (optional TestFlight-Upload) | Deckt Xcode-/SwiftPM-/Plugin-Regressions früh auf, max. 4 Runs/Monat (~$2,50) |

> **Warum kein eigener `on: push: tags:`-Trigger für Releases?** Tags und Releases, die `release-please` mit dem Standard-`GITHUB_TOKEN` anlegt, lösen aus GitHub-Sicherheitsgründen (Schutz gegen Endlosschleifen) **keine** anderen Workflows aus. Durch den direkten `workflow_call`-Aufruf aus `release-please.yml` bleibt die Kette 100 % zuverlässig, ohne einen persönlichen PAT mit breiten Rechten verwalten zu müssen.

---

## 4. Release-Strategie (`Conventional Commits` + `release-please`)

### 4.1 Workflow im Alltag (Solo-Dev + KI-Agenten)
- Auf Feature-Branches darf beliebig committet werden (auch WIP-Commits).
- Beim **Squash-Merge** in `main` erhält der Squash-Commit einen **Conventional-Commit-Titel**:
  - `feat(app): add dice tray animation` → Minor-Bump (`0.1.0` → `0.2.0` bzw. nach 1.0: `1.0.0` → `1.1.0`)
  - `fix(engine): correct fifth-of-a-kind joker bonus` → Patch-Bump
  - `feat(backend)!: protocol v2 envelope` → Breaking Change (vor `1.0`: Minor; ab `1.0`: Major)
  - `docs:`, `chore:`, `ci:`, `test:`, `refactor:` → lösen **keinen** Release-Bump aus.
- Nach jedem Push auf `main` sammelt `release-please` alle relevanten Commits in **einem einzigen, laufend aktualisierten Release-PR** (`chore(main): release`).
- **Echte Releases passieren ausschließlich**, wenn der User diesen Release-PR bewusst prüft (Changelog, Zielversion) und merged.

### 4.2 Monorepo-Manifest-Konfiguration
Die Komponenten erhalten **unabhängige Versionen und Tags**, damit ein reiner Backend-Fix keinen App-Store-Release auslöst und umgekehrt:

- `app` (`release-type: dart`, Tag-Präfix `app-v`, z. B. `app-v0.2.0`)
- `backend` (`release-type: node`, Tag-Präfix `backend-v`, z. B. `backend-v0.1.1`)
- `packages/kniffex_engine` (`release-type: dart`, Tag-Präfix `kniffex_engine-v`, intern `publish_to: none`)

> **Wichtige Kopplung `engine` → `app`:** Wenn nur `packages/kniffex_engine` geändert wurde, bemerkt `release-please` standardmäßig keinen Commit unter `app/`. Mit dem `linked-versions`-Plugin oder indem spielrelevante PRs den Scope/Pfad der App anfassen bzw. man bei Bedarf einen `Release-As: X.Y.Z`-Footer setzt, bleibt steuerbar, wann die Engine-Änderung als App-Release ausgespielt wird. Empfehlung: **nicht** blind koppeln, solange die Engine noch vor `app/` eigenständig wächst; ab Phase 2 optional `extra-files` oder bewusster Release-Commit in `app/`.

#### Vorlage `release-please-config.json` (ab Phase 2 im Repo-Root)
```json
{
  "$schema": "https://raw.githubusercontent.com/googleapis/release-please/main/schemas/config.json",
  "separate-pull-requests": false,
  "bump-minor-pre-major": true,
  "bump-patch-for-minor-pre-major": true,
  "packages": {
    "packages/kniffex_engine": {
      "release-type": "dart",
      "component": "kniffex_engine",
      "changelog-path": "CHANGELOG.md"
    },
    "app": {
      "release-type": "dart",
      "component": "app",
      "changelog-path": "CHANGELOG.md"
    },
    "backend": {
      "release-type": "node",
      "component": "backend",
      "changelog-path": "CHANGELOG.md"
    }
  }
}
```

#### Vorlage `.release-please-manifest.json` (im Repo-Root)
```json
{
  "packages/kniffex_engine": "0.1.0",
  "app": "0.1.0",
  "backend": "0.1.0"
}
```

> **Hinweis zu `GITHUB_TOKEN` vs. GitHub App auf Release-PRs:** Ein mit `GITHUB_TOKEN` erstellter Release-PR löst den PR-CI-Workflow (`ci.yml`) nicht automatisch aus. In Phase 1–2 (ohne harte Required Checks) ist das unkritisch (oder man schließt/öffnet den PR kurz vor dem Merge). Sobald in Phase 3 **Rulesets mit Required Check `ci-gate`** aktiv sind, sollte eine kleine private GitHub App (`actions/create-github-app-token`, 5 Min. Setup, $0) für `release-please` genutzt werden — dann laufen auf dem Release-PR automatisch alle CI-Checks.

---

## 5. Versionierung (`pubspec.yaml` + Build-Nummer-Schema)

Flutter nutzt in `app/pubspec.yaml` das Format `version: <build-name>+<build-number>` (z. B. `version: 0.2.0+1`):
- **`build-name`** (`versionName` auf Android, `CFBundleShortVersionString` auf iOS): SemVer `X.Y.Z`, wird von `release-please` (`release-type: dart`) in `app/pubspec.yaml` gepflegt.
- **`build-number`** (`versionCode` auf Android, `CFBundleVersion` auf iOS): Muss über **alle Tracks** (Internal, Closed, Production bzw. TestFlight, App Store) **streng monoton steigen** und auf Android zwingend eine Ganzzahl **≤ 2.100.000.000** sein.

### Warum `release-please` + `github.run_number` allein nicht ausreichen
1. `release-please` verwaltet das `+N`-Suffix in `pubspec.yaml` nicht automatisch.
2. `github.run_number` zählt pro Workflow-Datei getrennt — `internal-build.yml` (Run 42) und `release-mobile.yml` (Run 3) würden kollidieren!
3. `git rev-list --count HEAD` kollidiert bei einem Re-Run desselben Commits/Tags (Store lehnt denselben `versionCode` ab) und erfordert `fetch-depth: 0`.
4. Ein naives `YYMMDDHHMM` (`2612181930`) überschreitet bereits heute das Android-Maximum `2.100.000.000`!

### Empfohlenes Schema: Minuten seit Projekt-Epoche (2026-01-01 00:00 UTC)
```bash
# In app/pubspec.yaml bleibt der statische Fallback "+1" (für lokale Dev-Builds).
# CI berechnet die Build-Nummer dynamisch und injiziert sie beim Build:
VERSION_NAME=$(sed -nE 's/^version:[[:space:]]*([0-9]+\.[0-9]+\.[0-9]+).*/\1/p' app/pubspec.yaml)
BUILD_NUMBER=$(( ($(date -u +%s) - 1767225600) / 60 ))

flutter build appbundle --release \
  --build-name="$VERSION_NAME" \
  --build-number="$BUILD_NUMBER"
```

**Eigenschaften:**
- Im Dezember 2026: `~506.000`; im Jahr 2050 erst `~12.600.000` (weit unter `2.100.000.000`).
- **Workflow-übergreifend eindeutig** (`internal-build.yml` und `release-mobile.yml` kollidieren nie).
- **Re-Run-sicher** (ein erneuter Build desselben Tags > 1 Minute später bekommt automatisch eine höhere Nummer).
- **Identische Build-Nummer** auf Android und iOS innerhalb desselben Release-Laufs (wird einmal im Setup-Job berechnet und als Output an beide Plattform-Jobs übergeben).
- Keine Commit-Schleife auf `main`, da `pubspec.yaml` nicht bei jedem Build zurückgeschrieben werden muss.

---

## 6. Android-Signierung & Google Play Tracks

### 6.1 Signierung (Play App Signing + Upload-Key)
- **Play App Signing** ist für neue Apps bei Google Play verpflichtend: Google verwahrt den endgültigen App-Signing-Key; die CI signiert das `.aab` ausschließlich mit dem **Upload-Key**.
- Einmalig lokal erzeugen:
  ```bash
  keytool -genkey -v -keystore kniffex-upload.jks \
    -keyalg RSA -keysize 2048 -validity 10000 -alias kniffex-upload
  ```
- Backup des `.jks` und der Passwörter sicher offline (Passwortmanager + verschlüsseltes Backup). Bei Verlust lässt sich der Upload-Key in der Play Console zurücksetzen.
- Für CI: `base64 -w0 kniffex-upload.jks` als Secret `ANDROID_KEYSTORE_BASE64`; der Workflow decodiert die Datei temporär ins Runner-Verzeichnis, schreibt `app/android/key.properties` und löscht beide im `if: always()`-Cleanup-Step (zusätzlich zum kurzlebigen Runner).
- `app/android/app/build.gradle.kts` liest `key.properties` nur für den `release`-Build-Typ (Fallback auf Debug-Key lokal, wenn Datei fehlt).

### 6.2 Upload & Authentifizierung (GCP Workload Identity Federation / OIDC)
- **Empfohlen (Stand 2026):** **OIDC statt JSON-Key!**
  - Einmaliges GCP-Setup: `androidpublisher.googleapis.com` + `iamcredentials.googleapis.com` aktivieren, Service Account `github-play-uploader` anlegen und in der Google Play Console mit Rolle **Release Manager** (nur für die Kniffex-App) verknüpfen, Workload Identity Pool + GitHub-OIDC-Provider auf das Repo `FlorianFriebe/kniffex` (und `ref` `refs/heads/main`) einschränken.
  - Im Workflow (`permissions: id-token: write`): `google-github-actions/auth` erzeugt kurzlebige Credentials und reicht `${{ steps.gcp_auth.outputs.credentials_file_path }}` an `r0adkll/upload-google-play` weiter.
- **Fallback (falls GCP-WIF später eingerichtet wird):** Service Account JSON direkt als Secret `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`.

### 6.3 Tracks & Google-Play-Anforderungen (Stand Ende 2026)
| Track | Quelle | Status / Besonderheit |
|---|---|---|
| `internal` | `internal-build.yml` (Push auf `main`) | `status: completed` — in wenigen Minuten auf Testgeräten verfügbar, keine Google-Review |
| `closed` (Alpha/Beta) | `release-mobile.yml` (manuell / Vor-Launch) | **Pflicht für persönliche Play-Developer-Konten (ab Nov. 2023):** mind. **12 Opt-in-Tester über 14 ununterbrochene Tage** vor erstmaliger Produktions-Freischaltung! |
| `production` | `release-mobile.yml` (Merge Release-PR `app-v*`) | Empfehlung: zunächst `status: draft` (manuelles „Send for review“ in Play Console) oder `status: inProgress` mit `userFraction: 0.1` (10 % Staged Rollout) |

- **Pflicht-Artefakte:** Immer `mappingFile` (R8/ProGuard) und `debugSymbols` (`--split-debug-info=build/symbols`) mit hochladen, damit Crash-Reports in Play Vitals symbolisiert sind.
- **Target API Level:** Seit **31.08.2026** verlangt Google Play für neue Apps und Updates zwingend **`targetSdkVersion 36` (Android 16)**.
- **Erst-Upload:** Das allererste AAB einer neuen App muss einmalig manuell in der Play Console hochgeladen werden; erst danach akzeptiert die Google Play Developer API automatisierte Uploads.

---

## 7. iOS-Signierung & TestFlight / App Store Connect

### 7.1 App Store Connect API Key (Pflichtbasis)
- In App Store Connect unter *Benutzer und Zugriffe → Integrationen → App Store Connect API* einen Key mit Rolle **App Manager** (nicht Admin!) erzeugen.
- Ergebnis: **Issuer ID**, **Key ID** und einmalig herunterladbare **`.p8`-Datei** (Base64-kodiert im GitHub Secret).
- Vorteil: Kein Apple-ID-Passwort, keine 2FA-Codes, kein ablaufendes Session-Cookie.

### 7.2 Signierung: Xcode Cloud Signing vs. `fastlane match`

| Kriterium | **Option A: Xcode Automatic / Cloud Signing + ASC API Key** *(Empfehlung für Solo-Dev)* | **Option B: `fastlane match` (privates Git-Repo)** |
|---|---|---|
| **Setup-Aufwand** | Sehr gering (nur `.p8`, Issuer ID, Key ID + `ExportOptions.plist`) | Hoch (zweites privates Zertifikats-Repo, Ruby/Bundler, `Fastfile`/`Matchfile`, Passphrase, Deploy-Key/PAT) |
| **Wartung** | Minimal — Xcode aktualisiert Distribution-Zertifikate & Profile on-the-fly | Jährliche manuelle Zertifikatserneuerung (`fastlane match appstore --force`) |
| **CI-Laufzeit (macOS!)** | Schneller (kein `bundle install` / Ruby-Overhead) | +45–90 s pro Run für Ruby/Fastlane-Setup |
| **Determinismus / Team** | Gut für 1 Person; bei Headless-Portal-Aussetzern schwerer zu debuggen | Maximal reproduzierbar über mehrere Entwickler/Maschinen |

**Empfehlung für Kniffex:** Mit **Option A** starten:
1. Build auf **`macos-26`** (Apple Silicon, macOS Tahoe) mit explizit gepinntem **Xcode 26.x** (`maxim-lobanov/setup-xcode`).
   - *Warum `macos-26` statt `macos-15`?* Seit **28.04.2026** lehnt App Store Connect alle Uploads ab, die nicht mit **Xcode 26 / iOS 26 SDK** gebaut wurden (ab April 2027 voraussichtlich Xcode 27). `macos-15` hat standardmäßig Xcode 16.4; `macos-26` bringt Xcode 26.4+ vorinstalliert mit.
2. `flutter build ipa --release --export-options-plist=ios/ExportOptions.plist` (bzw. `flutter build ios --release --no-codesign` + `xcodebuild -exportArchive -allowProvisioningUpdates -authenticationKeyPath ... -authenticationKeyID ... -authenticationKeyIssuerID ...`).
3. Upload direkt über **`apple-actions/upload-testflight-build`** (`backend: 'appstore-api'`, **`wait-for-processing: 'false'`**).
   - *Kostenspar-Pflicht:* `wait-for-processing: 'false'` beendet den macOS-Job direkt nach dem Upload statt 10–30 Minuten auf Apples Verarbeitung zu warten (spart ~$0,60–$1,80 pro Upload!).
4. In `app/ios/Runner/Info.plist` setzen:
   ```xml
   <key>ITSAppUsesNonExemptEncryption</key>
   <false/>
   ```
   (Kniffex nutzt ausschließlich Standard-TLS/HTTPS/WSS — verhindert manuelles Export-Compliance-Gating bei jedem TestFlight-Build.)

**Migrationspfad zu Option B (`fastlane match`):** Sobald ein zweiter Entwickler einsteigt oder falls Xcode Cloud Signing auf CI Probleme macht, lässt sich der iOS-Job isoliert auf `ruby/setup-ruby` + `bundle exec fastlane beta` umstellen, ohne den Rest der Pipeline zu ändern.

---

## 8. Backend-Deploy (`backend/` – Cloudflare Workers + Durable Objects)

Aus der Backend-Recherche ([`docs/research/online-backend.md`](research/online-backend.md)) folgt ein schlankes TypeScript-Backend (`~300–400` Zeilen) mit `wrangler.jsonc`, SQLite-backed Durable Objects und `jurisdiction("eu")`.

### 8.1 Umgebungs-Isolation (`wrangler.jsonc`)
- **Staging:** Eigener Worker-Name `kniffex-backend-staging` und eigener isolierter Durable-Object-Namespace (über `env.staging` in `wrangler.jsonc`).
- **Production:** Default-Worker `kniffex-backend` mit eigenem DO-Namespace und Produktions-Route (`api.kniffex.app` bzw. finale Domain nach Q19).

### 8.2 Deploy-Ablauf (`backend.yml`)
1. **PR (`ci.yml`):** `npm ci`, `npm run typecheck` (`tsc --noEmit`), `npm run lint`, `npm test` (Vitest + `@cloudflare/vitest-pool-workers`), `npx wrangler deploy --dry-run`.
2. **Push auf `main` (`backend/**` geändert):** `backend.yml` baut, testet und deployt automatisch auf **`staging`** (`cloudflare/wrangler-action` v4, `environment: staging`) und führt einen automatischen Smoke-Test (`curl -fsS https://.../health`) aus.
3. **Production-Deploy:** Ausschließlich nach Merge des `backend-v*` Release-PRs (per `workflow_call` aus `release-please.yml`) oder explizitem `workflow_dispatch` mit `environment: production`.

### 8.3 Kritische Schutzregel für Durable Objects
- **Durable-Object-Migrationen** (`new_sqlite_classes`, `renamed_classes`, `deleted_classes`) sind bei Cloudflare **atomar und nicht rückrollbar**. Ein Rollback auf eine ältere Worker-Version schlägt fehl, wenn die Migrationshistorie abweicht.
- **Konsequenz:** Migrationen werden immer zuerst automatisch auf `staging` ausgerollt und verifiziert; erst nach grünem Staging-Check wird der `backend-v*` Release-PR für Production gemerged.
- **API-Token (Least Privilege):** `CLOUDFLARE_API_TOKEN` wird im Cloudflare-Dashboard streng auf das eigene Konto und die Rechte *Workers Scripts: Edit* (+ *Account Settings: Read*) eingeschränkt.

---

## 9. Caching, Pfadfilter, Concurrency, Branch Protection & Dependabot

### 9.1 Caching-Strategie
| Komponente | Cache-Mechanismus | Cache-Key | Effekt |
|---|---|---|---|
| **Dart Engine** (`packages/kniffex_engine`) | `actions/cache` auf `~/.pub-cache` | `pub-engine-${{ runner.os }}-${{ hashFiles('packages/kniffex_engine/pubspec.yaml') }}` *(Library hat i. d. R. kein committetes `pubspec.lock`)* | ~20–30 s Ersparnis |
| **Flutter SDK & Pub** (`app/`) | `subosito/flutter-action` (`cache: true`, `pub-cache: true`) | Automatisch über Flutter-Version + `app/pubspec.lock` | ~1,5–2,5 Min. Ersparnis |
| **Android / Gradle** | `gradle/actions/setup-gradle` | Eingebautes Dependency- & Build-Cache-Management | ~2–4 Min. Ersparnis |
| **iOS / SwiftPM** | `actions/cache` auf `~/Library/Caches/org.swift.swiftpm` *(Flutter ≥ 3.44 nutzt SwiftPM als Default; falls Pods genutzt werden zusätzlich `app/ios/Pods` via `Podfile.lock`)* | `swiftpm-${{ hashFiles('app/pubspec.lock', 'app/ios/**/Package.resolved') }}` | ~1–2 Min. auf teurem macOS-Runner |
| **Backend (Node/TS)** | `actions/setup-node` (`cache: 'npm'`, `cache-dependency-path: backend/package-lock.json`) | Automatisch über `package-lock.json` | ~15–25 s Ersparnis |

> **Flutter-Versions-Pinning (lokal vs. CI):** Lokal ist derzeit **Flutter 3.41.7** (Dart 3.11) installiert; eine Recherche-Notiz nennt **3.47** für ein Haptik-Paket, und aktuelles Stable (Dez. 2026) ist **Flutter 3.50.3** (Dart 3.14; seit 3.44 ist SwiftPM Default, ab 3.47/3.50 sind `material_ui`/`cupertino_ui` entkoppelt). **Empfehlung:** Vor dem Start von `app/` lokal auf ein festes Stable (3.47.x oder 3.50.x) aktualisieren und die Version in **einer Single Source of Truth** (`.flutter-version` bzw. `flutter-version-file: app/pubspec.yaml` oder FVM `.fvmrc`) für Lokal + CI exakt pinnen!

### 9.2 Pfadfilter & das Required-Checks-Muster
- **Falle:** Wer `on.pull_request.paths` direkt auf einen Workflow legt, dessen Jobs als *Required Status Check* eingetragen sind, blockiert PRs dauerhaft (z. B. reine `docs/`-PRs warten ewig auf `engine-test`).
- **Lösung (im Draft `ci.yml` umgesetzt):**
  1. `ci.yml` läuft auf **jedem** PR (ohne `on.pull_request.paths`), startet aber zuerst nur den 5-Sekunden-Job `changes` (`dorny/paths-filter`).
  2. `engine`, `app` und `backend` laufen konditional (`if: needs.changes.outputs.<comp> == 'true'`).
  3. Der finale Job **`ci-gate`** (`needs: [changes, engine, app, backend]`, `if: always()`) wertet die Ergebnisse aller Jobs aus (`skipped` zählt als ok, `failure`/`cancelled` lässt `ci-gate` fehlschlagen).
  4. **Einziger Required Status Check** im Branch-Schutz: **`ci-gate`**.

### 9.3 Concurrency
- **PRs & `ci.yml`:**
  ```yaml
  concurrency:
    group: ${{ github.workflow }}-${{ github.event.pull_request.number || github.ref }}
    cancel-in-progress: true
  ```
  Bricht veraltete PR-Runs bei schnellem Nach-Pushen sofort ab.
- **Deploy- & Release-Workflows (`release-please.yml`, `release-mobile.yml`, `backend.yml`, `internal-build.yml`):**
  **`cancel-in-progress: false`!** Verhindert halbfertige Store-Uploads, doppelte Tags oder unterbrochene Durable-Object-Migrationen.

### 9.4 Branch Protection / Repository Rulesets (Private-Repo-Besonderheit!)
- **Ist-Zustand:** `FlorianFriebe/kniffex` ist **privat**. Auf **GitHub Free** sind klassische Branch-Protection-Regeln, Repository Rulesets und GitHub Environments für private Repositories **nicht erzwungen**.
- **Optionen:**
  - **Phase 1–2 (kostenlos):** Auf GitHub Free bleiben, alle Änderungen diszipliniert per PR + Squash-Merge auf `main` führen (funktioniert gut für Solo-Dev + Agenten).
  - **Spätestens ab Phase 3 (empfohlen):** **GitHub Pro ($4/Monat)** aktivieren → entsperrt **Repository Rulesets** und **GitHub Environments** (mit Environment-Secrets für `staging`/`production` und Deployment-Branch-Restriktion auf `main`) + erhöht das Compute-Guthaben von $12 auf $18/Monat. *(Hinweis: „Required Reviewers“ auf Environments sind bei privaten Repos erst ab GitHub Enterprise verfügbar; als Solo-Dev sind sie ohnehin nicht nötig, weil der Merge des Release-PRs bereits das manuelle Gate ist.)*
- **Ziel-Ruleset für `main` (sobald aktiv):**
  - Force-Push & Branch-Löschung blockieren
  - Pull Request vor Merge verlangen (`required_approving_review_count: 0` für Solo-Dev, da eigene PRs nicht approved werden können)
  - Required Status Check: **`ci-gate`** (Strict / up-to-date vor Merge)
  - Nur **Squash Merge** erlauben (erzwingt lineare History + saubere Conventional-Commit-Titel für `release-please`)

### 9.5 Dependabot vs. Renovate
- **Empfehlung: GitHub Dependabot** (nativ, kostenlos, keine Drittanbieter-App nötig).
- Seit 2025/2026 unterstützt Dependabot sowohl **`groups`** (reduziert PR-Spam drastisch) als auch **`cooldown`** (z. B. 7 Tage Wartezeit bei Minor/Patch, 14 Tage bei Major als Supply-Chain-Schutz gegen frisch kompromittierte Pakete; Security-Updates umgehen den Cooldown automatisch).
- Ökosysteme: `github-actions` (aktualisiert auch die **gepinnten Commit-SHAs** automatisch!), `pub` (`packages/kniffex_engine` und später `app`), `npm` (`backend`).
- **Wann Renovate?** Erst falls später komplexe automatisierte Flutter-SDK-Bumps oder Cross-Package-Synchronisationen nötig werden.

---

## 10. Secrets- & Variables-Übersicht

| Name | Typ / Ebene | Phase | Zweck | Erstellung / Scope / Rotation |
|---|---|---|---|---|
| `GITHUB_TOKEN` | Automatisch | Phase 1 | Checkout, Status-Checks, `release-please` | Automatisch von GitHub bereitgestellt; minimal berechtigt |
| `CODECOV_TOKEN` *(optional)* | Repo Secret | Phase 1–2 | Coverage-Upload (alternativ nur Job-Summary ohne Dienst) | Optional; auf Solo-Repo reicht oft lcov-Summary im Job |
| `CLOUDFLARE_API_TOKEN` | Env Secret (`staging` / `production`) | Phase 2 | `wrangler deploy` für Workers + DO | Cloudflare Dashboard → scoped auf eigenes Konto, nur *Workers Scripts: Edit* (+ *Account Settings: Read*); jährliche Rotation |
| `CLOUDFLARE_ACCOUNT_ID` | Env/Repo Variable | Phase 2 | Ziel-Account für Wrangler | Nicht geheim (als Repository Variable pflegbar) |
| `STAGING_HEALTH_URL` / `PROD_HEALTH_URL` | Env Variable | Phase 2 | Smoke-Test nach Worker-Deploy | z. B. `https://kniffex-backend-staging.<subd>.workers.dev/health` |
| `RELEASE_PLEASE_APP_ID` & `RELEASE_PLEASE_APP_PRIVATE_KEY` *(optional)* | Repo Secret | Phase 3 | GitHub App Token, damit Release-PRs `ci.yml` auslösen | Private GitHub App (`contents: write`, `pull-requests: write`) — besser als PAT |
| `ANDROID_KEYSTORE_BASE64` | Env Secret (`production` / Repo) | Phase 3 | Base64-kodierte `.jks` Upload-Keystore-Datei | Einmalig lokal via `keytool`; Offline-Backup im Passwortmanager! |
| `ANDROID_KEYSTORE_PASSWORD` | Env Secret | Phase 3 | Keystore-Passwort | Passwortmanager |
| `ANDROID_KEY_ALIAS` | Env Secret / Var | Phase 3 | Alias des Upload-Keys (z. B. `kniffex-upload`) | Bei `keytool`-Erstellung gewählt |
| `ANDROID_KEY_PASSWORD` | Env Secret | Phase 3 | Key-Passwort | Passwortmanager |
| `GCP_WORKLOAD_IDENTITY_PROVIDER` | Env Variable | Phase 3 | OIDC-Provider-Ressourcenname für Play API | GCP IAM Workload Identity Pool (gebunden an `FlorianFriebe/kniffex`) |
| `GCP_PLAY_SERVICE_ACCOUNT` | Env Variable | Phase 3 | E-Mail des GCP Service Accounts | In Play Console mit Rolle *Release Manager* (nur Kniffex-App) |
| `ANDROID_PACKAGE_NAME` | Repo Variable | Phase 3 | Finale Application ID (nach Q19!) | z. B. `de.florianfriebe.kniffex` — **nach erstem Upload unveränderlich!** |
| `APP_STORE_CONNECT_API_KEY_ID` | Env Secret | Phase 3 | Key ID des ASC API Keys | App Store Connect → Rolle *App Manager* |
| `APP_STORE_CONNECT_API_ISSUER_ID` | Env Secret | Phase 3 | Issuer UUID des ASC API Keys | App Store Connect |
| `APP_STORE_CONNECT_API_KEY_P8` | Env Secret | Phase 3 | Inhalt der `.p8`-Datei (PKCS#8) | Einmalig downloadbar; sicher im Passwortmanager sichern! |
| `APPLE_TEAM_ID` | Repo Variable | Phase 3 | Apple Developer Team ID (10-stellig) | Für `ExportOptions.plist` / Xcode Cloud Signing |
| `MATCH_PASSWORD` & `MATCH_GIT_BASIC_AUTHORIZATION` *(nur Option B)* | Env Secret | Optional | Nur falls später auf `fastlane match` gewechselt wird | Entfällt bei empfohlenem Xcode Cloud Signing |

---

## 11. Kostenschätzung (GitHub-hosted Runner, Stand Ende 2026)

### 11.1 Aktuelle Tarife (Privates Repository)
GitHub rechnet private Repositories gegen ein monatliches Dollar-Guthaben ab (Laufzeiten werden pro Job auf ganze Minuten aufgerundet):

| Plan | Monatspreis | Inkl. Compute-Guthaben | Entspricht Linux-Min. | Entspricht macOS-Min. |
|---|---|---|---|---|
| **GitHub Free** | **$0 / Monat** | **$12 / Monat** | 2.000 Min. | ~193 Min. |
| **GitHub Pro** | **$4 / Monat** | **$18 / Monat** | 3.000 Min. | ~290 Min. |

**Minutenpreise (Standard-Runner, 2026):**
- `ubuntu-latest` (Linux, 2-Core): **$0,006 / Min.**
- `windows-latest` (Windows, 2-Core): **$0,010 / Min.**
- `macos-26` / `macos-15` (Apple Silicon, Standard): **$0,062 / Min.** (**~10,3× Linux!**)

### 11.2 Monatlicher Verbrauch pro Entwicklungsphase (Solo-Entwickler)

| Szenario / Phase | Linux-Min. / Mo. | macOS-Min. / Mo. | Rechenwert | Tatsächliche CI-Zusatzkosten (Free / Pro) |
|---|---|---|---|---|
| **Phase 1: Nur Engine** (~30 PRs + 15 Merges, je ~1 Min.) | ~45 Min. ($0,27) | 0 Min. ($0) | **$0,27** | **$0** (2 % vom Free-Guthaben) |
| **Phase 2: App + Backend (empfohlenes Setup)** (~40 PRs à 3 Min., ~15 `main`-Merges inkl. Android-Build à 6 Min. + Staging-Deploy à 2 Min., 4× Weekly/Manual iOS-Build à 10 Min.) | ~240 Min. ($1,44) | ~40 Min. ($2,48) | **$3,92** | **$0** (33 % vom Free-Guthaben!) |
| **Phase 3: Aktiver Store-Betrieb** (~40 PRs, ~15 `main`-Merges, 2 Releases + 2 Extra-TestFlight-Uploads + 4 Weekly-Checks = 8× macOS à 10 Min.) | ~260 Min. ($1,56) | ~80 Min. ($4,96) | **$6,52** | **$0** (54 % Free / 36 % Pro) |
| **Negativ-Vergleich (naives Setup):** iOS-Build bei *jedem* PR & *jedem* `main`-Push (55 Runs × 12 Min. macOS) | ~260 Min. ($1,56) | ~660 Min. ($40,92) | **$42,48** | **+$30,48/Mo. Overage!** |

### 11.3 Sieben konkrete Hebel zur Minimierung der macOS-Minuten
1. **Kein macOS auf Pull Requests:** `flutter analyze`, `dart format` und alle `flutter test`-Suiten (Unit + Widget + Golden) laufen 10× günstiger auf `ubuntu-latest`.
2. **Kein iOS-Build bei jedem Push auf `main`:** iOS läuft nur bei echten Releases (`app-v*`), explizitem `workflow_dispatch` oder im wöchentlichen Nightly-Check.
3. **Diff-Gate im Weekly Nightly:** Der wöchentliche iOS-Check prüft in einem 5-Sekunden-Linux-Vorjob, ob in den letzten 7 Tagen überhaupt Commits in `app/**` oder `packages/**` gelandet sind — in ruhigen Wochen **0 macOS-Minuten**!
4. **`wait-for-processing: 'false'`** beim TestFlight-Upload spart 10–30 Minuten Leerlauf pro Upload.
5. **Konsequentes Caching** von Flutter SDK, Pub-Cache und SwiftPM (drückt iOS-Buildzeit von ~16 auf ~8–10 Min.).
6. **`cancel-in-progress: true`** auf PR-Runs (verhindert parallele Altläufe).
7. **Billing-Hard-Cap ($0 Spending Limit):** In GitHub Billing das monatliche Actions-Spending-Limit auf **$0** belassen, sodass ein Endlos-Loop niemals eine unerwartete Rechnung erzeugt (erst bei Bedarf gezielt erhöhen).

> **Externe Store- & Cloud-Fixkosten (zur Einordnung für Q10):** Google Play Console einmalig **$25** · Apple Developer Program **$99/Jahr** · Cloudflare Workers Free **$0** (Paid **$5/Monat** ab Launch) · optional GitHub Pro **$4/Monat**.

---

## 12. Phasenweiser Rollout

### Phase 1: Sofort (nur `packages/kniffex_engine` vorhanden)
- [ ] Optional/empfohlen: Default-Branch auf GitHub von `master` → `main` umbenennen.
- [ ] `.github/workflows/ci.yml` aktivieren — zunächst nur mit `changes` + `engine` (`dart format --output=none --set-exit-if-changed`, `dart analyze --fatal-infos`, `dart test`) + `ci-gate`.
- [ ] `.github/dependabot.yml` aktivieren für `github-actions` und `pub` (`/packages/kniffex_engine`).
- [ ] Conventional-Commit-Stil für Squash-Merges ab sofort einüben (kostet nichts, spart spätere Historien-Migration).

### Phase 2: Sobald `app/` und/oder `backend/` angelegt werden
- [ ] **Flutter-Version angleichen & pinnen:** Lokale Installation von 3.41.7 auf aktuelles Stable (**3.47.x** oder **3.50.x**, abgestimmt auf Haptik-/Plugin-Anforderungen und SwiftPM) anheben und Version zentral pinnen (`.flutter-version` / `pubspec.yaml`).
- [ ] In `ci.yml` die Jobs `app` (Flutter Linux CI) und `backend` (TypeScript + Vitest + `wrangler deploy --dry-run`) einkommentieren/aktivieren.
- [ ] `release-please.yml` + `release-please-config.json` + `.release-please-manifest.json` aktivieren.
- [ ] `backend.yml` aktivieren + `CLOUDFLARE_API_TOKEN` / `CLOUDFLARE_ACCOUNT_ID` anlegen → automatischer Staging-Deploy bei jedem `backend/**`-Merge.
- [ ] `internal-build.yml` im **Artifact-Modus** aktivieren (baut Android APK/AAB auf `main` als herunterladbares Workflow-Artifact zum Testen auf eigenem Gerät, noch ohne Store-Accounts).
- [ ] `dependabot.yml` um `pub` (`/app`) und `npm` (`/backend`) erweitern.

### Phase 3: Vor dem ersten Store-Release (Q10)
- [ ] **Vorbedingung Q19:** Marken-/Namensprüfung abschließen → **finale Application ID (Android) & Bundle ID (iOS)** festlegen (danach unveränderlich!).
- [ ] **GitHub Pro ($4/Mo.)** erwägen für enforced Rulesets (`ci-gate` als Required Check, Squash-Only) & GitHub Environments (`staging`, `production`) im privaten Repo.
- [ ] **Android:** Google Play Developer Account ($25), App anlegen, Play App Signing aktivieren, Upload-Keystore erstellen & offline sichern, GCP Workload Identity Federation (OIDC) einrichten, **erstes AAB einmalig manuell** hochladen, 12-Tester/14-Tage Closed Testing rechtzeitig einplanen.
- [ ] **iOS:** Apple Developer Program ($99/Jahr), App in App Store Connect anlegen, API Key (*App Manager*) erstellen, `ITSAppUsesNonExemptEncryption = false` setzen, `ios/ExportOptions.plist` committen.
- [ ] `internal-build.yml` auf Play `internal`-Upload umstellen und `release-mobile.yml` scharfschalten; optional private GitHub App für `release-please` anbinden, damit Release-PRs `ci-gate` automatisch erfüllen.

---

## 13. Risiken & Gegenmaßnahmen

| Risiko | Auswirkung | Gegenmaßnahme |
|---|---|---|
| **macOS-Minuten-Explosion** | Free-Tier ($12) nach wenigen Tagen aufgebraucht; Overage-Kosten | iOS nie auf PRs / nie auf jeden `main`-Push; `wait-for-processing: false`; Diff-Gate im Weekly-Run; Spending-Limit auf $0 |
| **`GITHUB_TOKEN`-Loop-Schutz bei `release-please`** | Tags/Releases triggern keine separaten `on: release`-Workflows; Release-PRs laufen ohne CI | Direkter `workflow_call` aus `release-please.yml` für Releases; ab Phase 3 optional GitHub App Token für automatische PR-Checks |
| **Fehlende Branch Protection im privaten Free-Repo** | Versehentlicher Direct-Push oder Merge trotz roter CI möglich | Phase 1–2: PR-Disziplin; spätestens ab Phase 3 GitHub Pro ($4/Mo.) für enforced Rulesets & Environments |
| **Build-Nummer-Kollision / Android-Limit (`2.100.000.000`)** | Store lehnt Upload ab (doppelter `versionCode` oder Overflow) | Zentral berechnete Minuten-seit-2026-Epoche für Android & iOS identisch; niemals `YYMMDDHHMM` oder workflow-lokale `run_number` |
| **Irreversible Durable-Object-Migrationen** | Fehlerhafte Migration in Prod lässt sich nicht zurückrollen | Strikt getrennte `staging`-/`production`-Namespaces; jede Migration zuerst auf `staging` + automatischer Smoke-Test vor Prod-Release |
| **Flutter-Versions-Drift (lokal 3.41.7 vs. CI 3.47/3.50)** | Grüne lokale Builds scheitern in CI oder nutzen veraltete Material-APIs | Exaktes Version-Pinning in einer Datei (`.flutter-version` / `pubspec.yaml`); lokales Upgrade vor Start von `app/` |
| **Store-SDK-Deadlines (Apple Xcode 26/27, Google API 36)** | Store lehnt Builds ab Stichtag ab (April bei Apple, August bei Google) | Explizit `macos-26` + Xcode-Pinning (jährlicher Check im Q1); `targetSdkVersion 36` ab App-Anlage; Dependabot erinnert laufend |
| **Supply-Chain-Angriff über GitHub Actions oder Pub/npm** | Secret-Abfluss (Keystore, ASC-Key, Cloudflare-Token) | Alle Actions auf 40-stellige Commit-SHAs gepinnt; Dependabot mit Cooldown (7/14 Tage); OIDC statt JSON-Keys; minimale `permissions`; Secrets nur in Release-/Deploy-Workflows |
| **Zu frühe Store-Anlage vor Q19 (Markenprüfung)** | Bundle ID / Package Name enthält später geänderten Arbeitstitel dauerhaft | Phase 3 explizit erst nach Abschluss von Q19 starten |

---

## 14. Draft-Dateien im Repository

Die fertigen, kommentierten und auf verifizierte Commit-SHAs gepinnten Workflow-Entwürfe liegen unter `docs/ci-cd/drafts/` (noch **nicht** unter `.github/` aktiviert):

- [`docs/ci-cd/drafts/ci.yml`](ci-cd/drafts/ci.yml) — Einheitliche PR-/Main-CI mit Pfadfiltern (`dorny/paths-filter`) und `ci-gate`
- [`docs/ci-cd/drafts/release-please.yml`](ci-cd/drafts/release-please.yml) — Monorepo Release-PR + `workflow_call`-Orchestrierung
- [`docs/ci-cd/drafts/internal-build.yml`](ci-cd/drafts/internal-build.yml) — Automatischer Android-Internal-Build + manueller/wöchentlicher iOS-Build
- [`docs/ci-cd/drafts/release-mobile.yml`](ci-cd/drafts/release-mobile.yml) — Android AAB (Play OIDC) & iOS IPA (Xcode 26 + ASC API Key → TestFlight)
- [`docs/ci-cd/drafts/backend.yml`](ci-cd/drafts/backend.yml) — Cloudflare Workers + Durable Objects Staging-/Prod-Deploy
- [`docs/ci-cd/drafts/dependabot.yml`](ci-cd/drafts/dependabot.yml) — Dependabot mit Cooldown & Grouping (`github-actions`, `pub`, `npm`)

---

## 15. Quellen

- **GitHub Actions Billing & Runner-Preise:** https://docs.github.com/en/billing/managing-billing-for-products/about-billing-for-github-actions
- **GitHub Actions Runner-Images (`macos-26`, `macos-15`, `ubuntu-latest`):** https://github.com/actions/runner-images
- **GitHub Repository Rulesets & Environments (Plan-Verfügbarkeit):** https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets und https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments
- **GitHub Dependabot (`cooldown`, `groups`, `pub`):** https://docs.github.com/en/code-security/dependabot/working-with-dependabot/dependabot-options-reference
- **GitHub Actions Security Hardening (SHA-Pinning, OIDC, Permissions):** https://docs.github.com/en/actions/security-for-github-actions/security-guides/security-hardening-for-github-actions
- **Flutter Deployment & CI/CD (Android / iOS / SwiftPM):** https://docs.flutter.dev/deployment/cd, https://docs.flutter.dev/deployment/android, https://docs.flutter.dev/deployment/ios
- **Google Play Target API Level & Closed Testing (Personal Accounts):** https://developer.android.com/google/play/requirements/target-sdk und https://support.google.com/googleplay/android-developer/answer/14151465
- **Google Cloud Workload Identity Federation (`google-github-actions/auth`):** https://github.com/google-github-actions/auth
- **Apple App Store Connect SDK Requirements (Xcode 26 / iOS 26 SDK ab April 2026) & API Keys:** https://developer.apple.com/news/upcoming-requirements/ und https://developer.apple.com/documentation/appstoreconnectapi
- **Release Please (`googleapis/release-please-action`, Manifest & `dart`-Typ):** https://github.com/googleapis/release-please-action und https://github.com/googleapis/release-please/blob/main/docs/manifest-releaser.md
- **Fastlane Match (Alternative zu Xcode Cloud Signing):** https://docs.fastlane.tools/actions/match/
- **Cloudflare Wrangler Action & Durable Objects Migrations:** https://github.com/cloudflare/wrangler-action und https://developers.cloudflare.com/durable-objects/reference/durable-objects-migrations/
