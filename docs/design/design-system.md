# Kniffex Design-System (V2 – „Mehr Taste“)

Designkonzept zu Issue #10 (Teil von Epic #1). Baut auf den V1-Screens in [docs/design/v1/](v1/README.md) sowie den Recherchen in [visual-assets.md](../research/visual-assets.md) und [design-skills.md](../research/design-skills.md) auf.

**Leitlinie:** Eigenständige Pixel-/Spieltisch-Identität, inspiriert von der Taktilität moderner Roguelike-Kartenspiele – **ohne** fremde Assets, **ohne** Balatro-Swirl/Font (`m6x11`), **ohne** geschützte Markenbegriffe („Kniffel“) oder fremde Block-Layouts.

---

## 1. Gestaltungsprinzipien

1. **Haptischer Spieltisch statt sterilem Formular**
   Kniffex soll sich anfühlen wie ein hochwertiger Spielblock auf einem echten Tisch: greifbare Kartenkanten mit harter Extrusion, spürbares Eindrücken beim Tippen, klares Materialgefühl (Papierkorn, Filz, Holz, Phosphor) und physisch „gehaltene“ Würfel.
2. **Ruhiger Block, lebendiger Würfelteller**
   Die 19 Zeilen des Punkteblocks sind das Arbeitswerkzeug und bleiben jederzeit stabil, scharf und ohne Dauer-Wackeln lesbar. Charakter, Drama und „Juice“ konzentrieren sich auf den Würfelteller, den Moment des Eintragens und Meilensteine (Bonus 63, Fünferpasch, Spielende).
3. **Konsequente Pixel-Disziplin ohne Retro-Kitsch**
   Alles folgt einem strikten 4/8-px-Raster, harten Kanten, gestufter Bewegung (`steps(n)`), `FilterQuality.none` und **null** weichem `blurRadius`. Gleichzeitig bleibt die UX modern (44–48 dp Touch-Targets, sofortiges Undo, klare Lesbarkeit mit Inter für kleine Labels).
4. **Farbe mit Hue-Shifting & Bedeutung durch Form**
   Keine blassen Grau-Schatten: Schatten verschieben sich im Farbton Richtung Kühl/Tief, Highlights Richtung Warm/Hell. Jeder Spielzustand (gehalten, gestrichen, gewarnt, Bonus, führend) wird **nie nur über Farbe**, sondern immer zusätzlich über Rahmen, Dither, Symbol oder Position kodiert.
5. **Wählbare Atmosphäre ohne Layout-Bruch**
   Alle 5 Tisch-Themes und 4 Würfel-Skins teilen sich exakt dieselben semantischen Rollen-Tokens. Ein Theme-Wechsel verändert sofort Stimmung und Materialität (heller Papierblock, dunkler Filztisch, Arcade-Nacht, Wirtshaus-Holz), ohne dass je eine Komponente angepasst werden muss.

---

## 2. Diagnose von V1: Warum V1 noch „fad“ wirkt – und konkrete Upgrades pro Screen

### Übergreifende Schwächen in V1
- **Monochrome Blau-auf-Beige-Gleichförmigkeit:** Fast alle Flächen nutzen dieselben 3 Blautöne (`#1A2D5A`, `#34508C`, `#4A5F8F`). Es fehlt eine echte visuelle Hierarchie zwischen primären Spiel-Aktionen, Live-Zuständen und ruhiger Struktur.
- **Tote Interaktions-Zustände:** Kerbe-Buttons haben keinen sichtbaren Press-State (Extrusion drückt sich nicht ein), und der Punkteblock zeigt nach einem Wurf **keine potenzielle Punkte-Vorschau** in offenen Feldern – Spieler müssen erst im Kopf rechnen, statt spielerisch das beste Feld aufleuchten zu sehen.
- **Unsichtbare Spannungskurve:** Zwei der emotionalsten Momente des Spiels – das Rennen auf den **Bonus ab 63** und der **Fünferpasch** – haben in V1 keinerlei visuelle Vorfreude oder Belohnung (kein Fortschrittsbalken, kein Gold-Flash, keine Partikel).
- **Flache Rand-Screens:** *Verlauf*, *Einstellungen*, *Neue Runde* und *Spielende* wirken wie brave Standard-Listen mit Pixel-Rahmen statt wie ein liebevolles Tischspiel.
- **Kontrast-Lücke bei gestrichenen Feldern:** V1 nutzt `#8A97B5` auf `#FBF9F3` (Kontrast nur **2,78 : 1**) und auf `#DBE3F0` (**2,27 : 1**) – deutlich unter WCAG AA.

### Konkrete Verbesserungen für alle 11 V1-Screens

| # | Screen (`docs/design/v1/`) | Was in V1 noch fad wirkt | Konkretes V2-Taste-Upgrade |
|---|---|---|---|
| 1 | `VStart.dc.html` | Großer leerer Raum; die 3 Logo-Würfel wirken statisch aufgestempelt; „Weiterspielen“ und „BEITRETEN“ haben dieselbe weiße Karten-Optik (`.k`), wodurch kein klarer Fokus entsteht. | **Spieltisch-Bühne:** Subtiler Theme-Hintergrund (Papierkorn oder Filz-Swirl Stufe 1); die 3 Logo-Würfel reagieren auf Antippen mit kurzem Pixel-Hop/Neu-Wurf (Easter-Egg); „Weiterspielen“ bekommt ein **Gold-Lesezeichen-Band / Akzent-Kante** links + Mini-Punktestand-Vorschau; `NEUE RUNDE` nutzt den primären Hero-CTA mit 8-px-Extrusion und Würfel-Icon. |
| 2 | `VNeueRunde.dc.html` | Reines Einstellungs-Formular; Spieler sind nur winzige 14-px-Farbquadrate; Segmented Controls und Karten sehen alle identisch aus. | **Spieler-Embleme & Tisch-Vorschau:** Jeder Spieler erhält neben seiner Farbe ein eigenes **8×8-Pixel-Symbol** (Krone, Stern, Raute, Kreuz, Herz, Kleeblatt – auch farbenblind-sicher); kompakte Theme-/Regel-Chips mit Dither-Header; der Start-Button zeigt die Zusammenfassung im Sublabel (`3 Spieler · 6 Spiele · App-Würfel`). |
| 3 | `VRaum.dc.html` | QR-Karte und Geräteliste hängen etwas beziehungslos im Raum; der Status „verbunden“ ist reiner Kleintext; die Beitritts-Anfrage `.ky` springt ohne visuelle Verbindung hinein. | **Host-Ticket-Look:** QR-Karte im Stil eines gelochten Spieltisch-Tickets mit Dither-Kopfzeile und „Code kopieren“-Button (Tap → Haptik + „Kopiert!“-Stamp); animierter 2-Frame-Pixel-Indikator (pulsierendes Pixel-Signal) für verbundene Geräte; Beitritts-Karte mit deutlicher Akzent-Kopfzeile und Countdown-Balken. |
| 4 | `VBeitreten.dc.html` | Der dunkle Kamera-Kasten wirkt wie ein grauer Platzhalter-Block; die 6 Code-Felder haben keine sichtbare Cursor-Lebendigkeit; Bluetooth-Eintrag wirkt austauschbar. | **Sucher-Charakter:** Die gelbe Scan-Linie im QR-Sucher wandert gestuft (`steps(12)`) auf und ab (bei Reduce Motion statisch); aktives Code-Feld bekommt Gold-Füllung + blinkenden 2-px-Pixel-Unterstrich; Bluetooth-Karte zeigt Signal-Balken im 16-px-Pixelraster und Spieler-Avatare. |
| 5 | `VSpielenApp.dc.html` | **Kernscreen:** Nach dem Würfeln fehlt jegliche Vorschau, welche Felder wie viele Punkte bringen; der Bonus-63-Fortschritt ist nicht ablesbar; gehaltene Würfel unterscheiden sich nur durch Gelb + 5 px Versatz; der „WÜRFELN“-Button bleibt flach. | **1. Potenzielle Punkte-Vorschau (abschaltbar):** Nach dem Wurf erscheinen mögliche Punkte dezent (`muted`, kursiv-frei, mit feinem Punkt-Rahmen) in freien Feldern der aktiven Spalte – sofortiger „Aha!“-Effekt wie in guten Taktikspielen. **2. Mini-Bonus-Meter** in der `Bonus ab 63`-Zeile (kleiner 4-px-Fortschrittsbalken + `42/63` bzw. `✓ +35` in Grün/Gold). **3. Gehaltene Würfel** zeigen zusätzlich ein winziges **6×7-px-Schloss-Badge** an der oberen Ecke und eine Einrast-Animation. **4. Wurf-Zähler** als 3 kleine Mini-Würfel-Pips statt anonymer Quadrate. **5. Gestrichene Felder** erhalten kontraststarken Farbton (`struck`) + echte Pixel-Diagonale. |
| 6 | `VSpielenEcht.dc.html` | Die 6 Eingabe-Würfel unten sitzen eng auf dunklem Grund ohne visuelle Gruppierung „deine 5 gewürfelten“ vs. „Augenzahl hinzufügen“; keine Anzeige, wie viele Würfel noch fehlen (`3/5`). | **Klare Slot-Führung:** Die 5 oberen Würfel-Slots zeigen im leeren Zustand nummerierte/punktierte Mulden mit Counter-Badge (`3/5 Würfel`); das 6er-Eingabepad unten liegt auf einer hell abgesetzten Leiste (`surfaceAlt`), sodass sich die 6 Tasten-Würfel scharf abheben und wie echte Klaviertasten eindrücken lassen. |
| 7 | `VDirekt.dc.html` | Ziffernfeld wirkt wie ein karger Taschenrechner; kein Hinweis auf gültige Wertebereiche der gewählten Zeile (z. B. `max. 30` oder feste Werte `25/30/40/50`); ungültige Eingabe löscht das Feld wortlos (`entry: ''`). | **Smarte Schnell-Chips:** Bei festen Kategorien (*Full House 25*, *Kl. Straße 30*, *Gr. Straße 40*, *Fünferpasch 50*) erscheinen große **1-Tap-Stempel-Buttons** (`25` / `Streichen`) statt Zifferntastatur; bei variablen Feldern steht der Bereich (`0–30`) im Display und bei Fehleingabe triggert ein kurzer Warn-Shake + roter Rand statt stillem Löschen. |
| 8 | `VVergleich.dc.html` | Reine graue/blaue Tabelle; man sieht erst beim genauen Lesen, wer führt und wer den Bonus schon hat; die gelbe Markierung der aktiven Spalte überstrahlt die Farben der Spieler. | **Wettkampf-Dramatik:** Jede Spielerspalte trägt oben das farbige **Spieler-Emblem + Rang-Krone** für Platz 1; in jeder Kategorie bekommt der **Zeilen-Bestwert** einen kleinen Gold-Ecken-Pixel (3×3 px); unter der Endsumme zeigt eine kompakte Differenz-Zeile (`+2`, `−46`) sofort den Abstand zur Spitze. |
| 9 | `VSpielende.dc.html` | Sieger-Titel und Podium sind ein guter Ansatz, aber es fehlt echte Feier-Stimmung: keine Krone auf Platz 1, kein Konfetti/Glanz, Highlights sind nur 3 simple schwarze Quadrat-Bullets. | **Triumph-Moment:** Gestuftes Hochfahren der Podiums-Säulen (Platz 3 → 2 → 1), eine **16-px-Pixel-Krone** über dem Sieger, Pixel-Konfetti im Hintergrund (Theme-Akzente + Gold), Highlights als **Medaillen-Karten/Chips** mit eigenen 16-px-Icons (Stern für Fünferpasch, Blitz für Bonus, Straße für Große Straße). |
| 10 | `VAbend.dc.html` | Die Abend-Tabelle und „Frühere Abende“ wirken wie eine Kontoauszugs-Liste; kein visuelles Gespür für den Verlauf des Abends. | **Spieleabend-Chronik:** Mini-Balken/Trend-Indikator hinter dem Abend-Gesamtpunktestand (wer holt auf?), goldener Sieger-Kranz-Badge beim aktuell Führenden, und in „Frühere Abende“ kleine farbige Spieler-Pips + Highlight-Tag (z. B. `Bestwert 287`). |
| 11 | `VEinstellungen.dc.html` | Nur ein 3er-Toggle `Hell / Dunkel / System` ohne jede visuelle Vorschau; Einstellungen sind als lange uniforme Schalter-Liste gestapelt; zentrale „Taste“-Hebel (Tisch-Theme, Würfel-Skin, Juice-Stärke, Sound-Pack) fehlen komplett. | **Visuelle Picker-Karten:** Ein horizontaler **Tisch-Theme-Streifen** mit echten Mini-Karten-Vorschauen (Tisch + Block + Akzent-Punkt pro Theme) und ein **Würfel-Skin-Picker** mit live gerendertem 24×24-Würfel; klare Gruppen mit 16-px-Sektions-Icons und Live-Haptik-/Sound-Kostprobe beim Umschalten. |

---

## 3. Farbsystem: Basis-Theme „Papier“ + 4 Tisch-Themes

Alle Farben nutzen **Hue-Shifting** (warme Lichter, kühle/tiefe Schatten). Sämtliche Text-Kontrastwerte wurden mathematisch nach **WCAG 2.1 Relative Luminance** geprüft.

### 3.1 Übersicht der 5 Themes

| Theme | Charakter | Helligkeit | Hintergrund-Textur / Shader | Empfohlener Standard-Würfel-Skin |
|---|---|---|---|---|
| **1. Papier** *(Basis)* | Klassischer Spielblock auf warmem Punktraster-Papier (verfeinertes V1) | Hell | 2-Lagiges Punktraster (Papierkorn) | Elfenbein-Tinte |
| **2. Filz-Grün** | Gedämpfter Kartenspiel-Tisch im gedimmten Raum | Dunkel | `felt_swirl.frag` (gedämpftes Tannengrün, 4 Töne) | Messing & Ebenholz |
| **3. Nacht-Neon** | Retro-Arcade & Phosphor-Konsole (mit CRT-Synergie) | Dunkel | `felt_swirl.frag` (Mitternachts-Indigo) + optional CRT | Phosphor-Kristall |
| **4. Wirtshaus-Holz** | Warmer Nussbaum-Tisch mit hellem Bierdeckel-/Pergament-Block | Hybrid (Dunkler Tisch, helle Karten) | Holzmaserung-Dither / warmes Korn | Eiche & Brandmal |
| **5. Schiefer-Kontrast** | OLED-freundliches Tief-Anthrazit, maximaler AAA-Kontrast | Dunkel (High Contrast) | Ruhige Fläche + feines 4-px-Punktraster | Elfenbein-Tinte |

> **Wichtige Architektur-Regel (Hybrid-Themes wie *Wirtshaus-Holz*):** Text direkt auf dem Tisch-Hintergrund (`background`, z. B. Screen-Titel, Sektions-Labels, Fußnoten) nutzt immer `onBackground` / `mutedOnBackground`. Text auf Karten (`surface`, `surfaceAlt`, `activeFill`) nutzt immer `ink` / `muted`. In rein hellen oder rein dunklen Themes sind `onBackground` und `ink` identisch; in Hybrid-Themes bleiben beide Seiten dadurch ≥ 9:1 lesbar.

---

### 3.2 Vollständige Rollen-Tokens je Theme

#### Theme 1: Papier (Basis-Theme – Hell, V1-Tokens erhalten & geschärft)

| Token-Rolle | Hex / Wert | Verwendung | WCAG-Kontrast (geprüft) |
|---|---|---|---|
| `background` | `#F3EEE1` | Punktraster-Papier (V1 beibehalten) | – |
| `onBackground` | `#1A2D5A` | Titel & Text direkt auf Papier | **11,57 : 1 (AAA)** auf `background` |
| `mutedOnBackground` | `#4A5F8F` | Sektions-Labels (`SPIELER & TEAMS`) | **5,45 : 1 (AA)** auf `background` |
| `surface` | `#FBF9F3` | Hauptkarte `.k`, Punkteblock (V1) | – |
| `surfaceAlt` | `#F8F5EC` | Sekundär-Button `.kl`, inaktive Kacheln (V1) | – |
| `activeFill` | `#DBE3F0` | Aktive Spielspalte im Block (V1) | – |
| `ink` | `#1A2D5A` | Haupttext, Ziffern, Konturen (V1) | **12,73 : 1 (AAA)** auf `surface`, **10,38 : 1 (AAA)** auf `activeFill` |
| `inkSecondary` | `#34508C` | Hinweis-Spalte (`×1`, `Σ`), Links (V1) | **7,46 : 1 (AAA)** auf `surface` |
| `muted` | `#4A5F8F` | Untertitel, Vorschau-Zahlen (V1) | **6,00 : 1 (AA)** auf `surface` |
| `struck` | `#586B94` | Gestrichene Felder *(geschärft von V1 `#8A97B5`)* | **5,06 : 1 (AA)** auf `surface`, **4,12 : 1 (AA-Lg)** auf `activeFill` |
| `accentPrimary` | `#1A2D5A` | Primärer CTA `.kd`, aktiver Spaltenkopf | – |
| `onAccentPrimary` | `#F3EEE1` | Text/Icons auf `accentPrimary` | **11,57 : 1 (AAA)** auf `accentPrimary` |
| `accentDanger` | `#B8322A` | Endsumme, Fehler, Warn-Rahmen (V1) | **5,65 : 1 (AA)** auf `surface`, **4,61 : 1 (AA)** auf `activeFill` |
| `dangerFill` | `#F6D4CF` | Warn-Zellen-Hintergrund beim Streichen | `ink` darauf **9,72 : 1 (AAA)** |
| `accentSuccess` | `#266E45` | Bonus 63 erreicht, „verbunden“ *(verfeinert von `#2F7A4F`)* | **5,87 : 1 (AA)** auf `surface`, **4,78 : 1 (AA)** auf `activeFill` |
| `successFill` | `#D7EFE0` | Bonus-erreicht-Zeilen-Flash | `ink` darauf **10,95 : 1 (AAA)** |
| `held` | `#FFE28A` | Gehaltene Würfel, Gold-CTA `.ky`, Fokus (V1) | – |
| `onHeld` | `#1A2D5A` | Text/Pips auf `held` | **10,53 : 1 (AAA)** auf `held` |
| `dither` | `rgba(26, 45, 90, 0.16)` | 4-px-Schachbrett-Dither (Summenzeilen) | Dekorativ (Text bleibt ≥ 10:1) |
| `border` | `#1A2D5A` | 3-px-Kerbe-Rahmen & Tabellenlinien | – |
| `shadow` *(Extrusion)* | `#0F1C3D` | 5–7 px harte Kerbe-Extrusion (V1) | – |
| `trayBg` | `#13234A` | Eingelassener Würfelteller (V1) | `trayInk` (`#F3EEE1`): **13,26 : 1 (AAA)**; `trayMuted` (`#B9C4DD`): **8,78 : 1 (AAA)** |
| `shaderColA / B / C` | `#ECE5D4 / #F3EEE1 / #FAF7EE` | Optional sanfte Papier-Textur (Standard: statisch) | – |

---

#### Theme 2: Filz-Grün (Klassischer Spieltisch – Dunkel)

| Token-Rolle | Hex / Wert | Verwendung | WCAG-Kontrast (geprüft) |
|---|---|---|---|
| `background` | `#102921` | Tiefer Spieltisch-Filz | – |
| `onBackground` | `#F4EFE2` | Titel & Text auf Filz | **13,44 : 1 (AAA)** auf `background` |
| `mutedOnBackground` | `#96B8A8` | Sektions-Labels auf Filz | **7,14 : 1 (AAA)** auf `background` |
| `surface` | `#18382E` | Hauptkarte, Punkteblock | – |
| `surfaceAlt` | `#20473A` | Sekundär-Button, inaktive Kacheln | – |
| `activeFill` | `#285747` | Aktive Spielspalte im Block | – |
| `ink` | `#F4EFE2` | Warmes Elfenbein-Weiß (Ziffern, Text) | **11,13 : 1 (AAA)** auf `surface`, **7,19 : 1 (AAA)** auf `activeFill` |
| `inkSecondary` | `#CBE0D4` | Hinweis-Spalte, Sekundär-Labels | **9,22 : 1 (AAA)** auf `surface` |
| `muted` | `#96B8A8` | Untertitel, Vorschau-Zahlen | **5,91 : 1 (AA)** auf `surface` |
| `struck` | `#7EA392` | Gestrichene Felder + Pixel-Diagonale | **4,55 : 1 (AA)** auf `surface` |
| `accentPrimary` | `#F2C957` | Messing-Gold für Haupt-CTAs & aktiven Kopf | **8,07 : 1 (AAA)** als Akzent auf `surface` |
| `onAccentPrimary` | `#102921` | Dunkles Tannengrün auf Messing-CTA | **9,75 : 1 (AAA)** auf `accentPrimary` |
| `accentDanger` | `#FF948A` | Warmes Korallrot (Endsumme, Warnung) | **5,99 : 1 (AA)** auf `surface`, **3,87 : 1 (AA-Lg)** auf `activeFill` |
| `dangerFill` | `#4A2322` | Warn-Zellen-Hintergrund | `ink` darauf **10,60 : 1 (AAA)** |
| `accentSuccess` | `#63E29B` | Smaragd-Mint (Bonus 63, verbunden) | **7,84 : 1 (AAA)** auf `surface`, **5,06 : 1 (AA)** auf `activeFill` |
| `successFill` | `#1C4F38` | Bonus-erreicht-Zeilen-Flash | `ink` darauf **8,25 : 1 (AAA)** |
| `held` | `#F2C957` | Gehaltene Würfel, aktive Auswahl | – |
| `onHeld` | `#102921` | Text/Pips auf `held` | **9,75 : 1 (AAA)** auf `held` |
| `dither` | `rgba(244, 239, 226, 0.11)` | 4-px-Dither auf Summenzeilen | Dekorativ |
| `border` | `#091A14` | 3-px-Kerbe-Rahmen (kühl-dunkler Shift) | – |
| `shadow` *(Extrusion)* | `#071410` | 5–7 px harte Extrusion | – |
| `trayBg` | `#0B1D17` | Eingelassene Filz-Mulde | `trayInk` (`#F4EFE2`): **15,21 : 1 (AAA)**; `trayMuted` (`#96B8A8`): **8,08 : 1 (AAA)** |
| `shaderColA / B / C` | `#0D221B / #143329 / #1E4A3C` | `felt_swirl.frag` (gedämpftes Filzgrün, kein Balatro-Swirl!) | – |

---

#### Theme 3: Nacht-Neon (Arcade / CRT – Dunkel)

| Token-Rolle | Hex / Wert | Verwendung | WCAG-Kontrast (geprüft) |
|---|---|---|---|
| `background` | `#0F1326` | Tiefes Mitternachts-Indigo | – |
| `onBackground` | `#F0F4FF` | Titel & Text auf Indigo | **16,72 : 1 (AAA)** auf `background` |
| `mutedOnBackground` | `#93A4D6` | Sektions-Labels | **7,47 : 1 (AAA)** auf `background` |
| `surface` | `#181E3B` | Hauptkarte, Punkteblock | – |
| `surfaceAlt` | `#222A4F` | Sekundär-Button, Kacheln | – |
| `activeFill` | `#2A3666` | Aktive Spielspalte im Block | – |
| `ink` | `#F0F4FF` | Kühles Phosphor-Weiß | **14,82 : 1 (AAA)** auf `surface`, **10,50 : 1 (AAA)** auf `activeFill` |
| `inkSecondary` | `#B9C8F5` | Hinweis-Spalte, Links | **9,82 : 1 (AAA)** auf `surface` |
| `muted` | `#93A4D6` | Untertitel, Vorschau-Zahlen | **6,62 : 1 (AA)** auf `surface` |
| `struck` | `#7E8FC4` | Gestrichene Felder + Pixel-Diagonale | **5,02 : 1 (AA)** auf `surface` |
| `accentPrimary` | `#3CE8D5` | Phosphor-Cyan für Haupt-CTAs | **10,64 : 1 (AAA)** auf `surface` |
| `onAccentPrimary` | `#0D1324` | Tiefes Indigo auf Cyan-CTA | **12,06 : 1 (AAA)** auf `accentPrimary` |
| `accentDanger` | `#FF829E` | Arcade-Korallpink (Endsumme, Warnung) | **6,94 : 1 (AA)** auf `surface`, **4,92 : 1 (AA)** auf `activeFill` |
| `dangerFill` | `#471D34` | Warn-Zellen-Hintergrund | `ink` darauf **12,10 : 1 (AAA)** |
| `accentSuccess` | `#6FF28B` | Phosphor-Grün (Bonus 63, verbunden) | **11,45 : 1 (AAA)** auf `surface`, **8,11 : 1 (AAA)** auf `activeFill` |
| `successFill` | `#183D32` | Bonus-erreicht-Zeilen-Flash | `ink` darauf **11,30 : 1 (AAA)** |
| `held` | `#FFD75E` | Arcade-Amber (gehaltene Würfel, Fokus) | **11,75 : 1 (AAA)** auf `surface` |
| `onHeld` | `#13182E` | Dunkelblau auf Amber | **12,63 : 1 (AAA)** auf `held` |
| `dither` | `rgba(60, 232, 213, 0.12)` | Cyan-getönter 4-px-Dither | Dekorativ |
| `border` | `#4A5C99` | Helle Pixel-Kontur für dunkle Karten-Trennung | – |
| `shadow` *(Extrusion)* | `#060814` | Tiefschwarz-Indigo-Extrusion | – |
| `trayBg` | `#0B0F21` | Eingelassene Arcade-Mulde | `trayInk` (`#F0F4FF`): **17,28 : 1 (AAA)**; `trayMuted` (`#93A4D6`): **7,72 : 1 (AAA)** |
| `shaderColA / B / C` | `#0B0F20 / #141B38 / #212E5C` | `felt_swirl.frag` (kühles Mitternachts-Indigo) | – |

---

#### Theme 4: Wirtshaus-Holz (Nussbaum-Tisch + Bierdeckel-Block – Hybrid)

| Token-Rolle | Hex / Wert | Verwendung | WCAG-Kontrast (geprüft) |
|---|---|---|---|
| `background` | `#322015` | Geöltes Nussbaum-Holz (dunkler Tisch) | – |
| `onBackground` | `#F6EFE0` | Titel & Text direkt auf dem Holztisch | **13,56 : 1 (AAA)** auf `background` |
| `mutedOnBackground` | `#D8C3A8` | Sektions-Labels auf Holz | **9,08 : 1 (AAA)** auf `background` |
| `surface` | `#F6EFE0` | Warmes Bierdeckel-/Pergament-Papier | – |
| `surfaceAlt` | `#EDE3CE` | Sekundär-Button, Kacheln | – |
| `activeFill` | `#E5D7BC` | Aktive Spielspalte im Block | – |
| `ink` | `#26170E` | Tiefe Sepia-Tinte auf Karten | **15,14 : 1 (AAA)** auf `surface`, **12,20 : 1 (AAA)** auf `activeFill` |
| `inkSecondary` | `#543521` | Hinweis-Spalte, Links | **9,61 : 1 (AAA)** auf `surface` |
| `muted` | `#6B4C35` | Untertitel, Vorschau-Zahlen | **6,77 : 1 (AA)** auf `surface` |
| `struck` | `#7A5E47` | Gestrichene Felder + Pixel-Diagonale | **4,95 : 1 (AA)** auf `surface` |
| `accentPrimary` | `#26170E` | Tiefes Espresso-Braun für CTAs & Kopfzeile | **15,14 : 1 (AAA)** |
| `onAccentPrimary` | `#F6EFE0` | Pergament auf Espresso-CTA | **15,14 : 1 (AAA)** auf `accentPrimary` |
| `accentDanger` | `#AD2B22` | Siegellack-Rot (Endsumme, Warnung) | **5,83 : 1 (AA)** auf `surface`, **4,70 : 1 (AA)** auf `activeFill` |
| `dangerFill` | `#F4D3C8` | Warn-Zellen-Hintergrund | `ink` darauf **11,32 : 1 (AAA)** |
| `accentSuccess` | `#25693F` | Tannengrün (Bonus 63, verbunden) | **5,78 : 1 (AA)** auf `surface`, **4,66 : 1 (AA)** auf `activeFill` |
| `successFill` | `#D7EBD8` | Bonus-erreicht-Zeilen-Flash | `ink` darauf **12,48 : 1 (AAA)** |
| `held` | `#F2C552` | Warmes Messing-Gold (gehaltene Würfel, `.ky`) | **9,52 : 1 (AAA)** auf `background` |
| `onHeld` | `#26170E` | Sepia-Tinte auf Messing | **10,64 : 1 (AAA)** auf `held` |
| `dither` | `rgba(38, 23, 14, 0.14)` | 4-px-Sepia-Dither auf Summenzeilen | Dekorativ |
| `border` | `#26170E` | 3-px-Kerbe-Rahmen | – |
| `shadow` *(Extrusion)* | `#170D07` | Dunkelbraune Holz-Extrusion | – |
| `trayBg` | `#21140C` | Eingelassener Würfelkasten | `trayInk` (`#F6EFE0`): **15,68 : 1 (AAA)**; `trayMuted` (`#CEB99E`): **9,45 : 1 (AAA)** |
| `shaderColA / B / C` | `#26170E / #322015 / #452D1E` | Warme Holzmaserung (statisch oder sehr langsam) | – |

---

#### Theme 5: Schiefer-Kontrast (OLED & Barrierefreiheit – Dunkel AAA)

| Token-Rolle | Hex / Wert | Verwendung | WCAG-Kontrast (geprüft) |
|---|---|---|---|
| `background` | `#0D1017` | Tief-Schiefer (OLED-sparend) | – |
| `onBackground` | `#F8FAFC` | Maximal klarer Text auf Hintergrund | **18,19 : 1 (AAA)** auf `background` |
| `mutedOnBackground` | `#9EB0C9` | Sektions-Labels | **8,61 : 1 (AAA)** auf `background` |
| `surface` | `#171C26` | Hauptkarte, Punkteblock | – |
| `surfaceAlt` | `#212836` | Sekundär-Button, Kacheln | – |
| `activeFill` | `#2A3447` | Aktive Spielspalte im Block | – |
| `ink` | `#F8FAFC` | Haupttext, Ziffern | **16,31 : 1 (AAA)** auf `surface`, **11,94 : 1 (AAA)** auf `activeFill` |
| `inkSecondary` | `#D1DCEB` | Hinweis-Spalte, Links | **12,31 : 1 (AAA)** auf `surface` |
| `muted` | `#9EB0C9` | Untertitel, Vorschau-Zahlen | **7,73 : 1 (AAA)** auf `surface` |
| `struck` | `#8EA1BD` | Gestrichene Felder + Pixel-Diagonale | **6,35 : 1 (AA)** auf `surface` |
| `accentPrimary` | `#FFD95A` | Hoher Signal-Kontrast (CTA, Fokus) | **12,45 : 1 (AAA)** auf `surface` |
| `onAccentPrimary` | `#0D1017` | Tief-Schiefer auf Gelb | **13,89 : 1 (AAA)** auf `accentPrimary` |
| `accentDanger` | `#FF7A7A` | Klares Signal-Rot (Endsumme, Warnung) | **6,76 : 1 (AA)** auf `surface`, **4,95 : 1 (AA)** auf `activeFill` |
| `dangerFill` | `#4A2024` | Warn-Zellen-Hintergrund | `ink` darauf **13,40 : 1 (AAA)** |
| `accentSuccess` | `#5CE68A` | Hohes Signal-Grün (Bonus, verbunden) | **10,68 : 1 (AAA)** auf `surface`, **7,82 : 1 (AAA)** auf `activeFill` |
| `successFill` | `#16422A` | Bonus-erreicht-Zeilen-Flash | `ink` darauf **11,65 : 1 (AAA)** |
| `held` | `#FFD95A` | Gehaltene Würfel, Auswahl | – |
| `onHeld` | `#0D1017` | Text/Pips auf `held` | **13,89 : 1 (AAA)** auf `held` |
| `dither` | `rgba(248, 250, 252, 0.12)` | 4-px-Dither auf Summenzeilen | Dekorativ |
| `border` | `#586985` | Hochkontrast-Kartenkontur | – |
| `shadow` *(Extrusion)* | `#030508` | Tiefe Extrusion | – |
| `trayBg` | `#090C12` | Eingelassener Würfelteller | `trayInk` (`#F8FAFC`): **18,71 : 1 (AAA)**; `trayMuted` (`#9EB0C9`): **8,86 : 1 (AAA)** |
| `shaderColA / B / C` | `#0A0D13 / #0D1017 / #161C28` | Standardmäßig statisch (Akku/Ruhe) | – |

---

### 3.3 Spieler-Farben & Farbenblind-Symbole (Okabe-Ito-inspiriert)

Jeder Spieler erhält eine feste Farbe **plus** ein 8×8-Pixel-Emblem, damit bis zu 6 Spieler/Teams auch bei Rot-Grün-Schwäche sofort unterscheidbar sind:

| Slot | Hell-Theme-Farbe | Dunkel-Theme-Farbe | 8×8-Pixel-Emblem |
|---|---|---|---|
| Spieler 1 | `#2D5599` (Kobalt) | `#6EA4FF` | Gefülltes Quadrat / Raute |
| Spieler 2 | `#B8322A` (Karmin) | `#FF7A70` | Dreieck (Spitze oben) |
| Spieler 3 | `#266E45` (Tanne) | `#63E29B` | Plus / Kreuz |
| Spieler 4 | `#B86B11` (Ocker) | `#FFB84D` | Stern (4-zackig) |
| Spieler 5 | `#6E3F99` (Pflaume) | `#C292FF` | Kreis / Ring |
| Spieler 6 | `#1F757D` (Petrol) | `#52E0EB` | Sanduhr / Doppelkeil |

---

## 4. Element-Sprache

### 4.1 Kerbe-Rahmen-Varianten (Signatur-Element)

Der „Kerbe“-Rahmen aus V1 (3 px Pixel-Kontur mit ausgesparten 3×3-px-Ecken + harte Boden-Extrusion + innere 2–3 px Fase) bleibt das visuelle Markenzeichen – wird aber in **6 klare Varianten** und einen **taktilen Press-State** ausdifferenziert:

| Variante | V1-Klasse | Kontur | Extrusion (Ruhe) | Press-State (`onTapDown`) | Verwendung |
|---|---|---|---|---|---|
| **`card`** | `.k` | 3 px `border` | 7 px `shadow` | *nicht klickbar* (oder 3 px bei Link-Karte) | Punkteblock, Listen-Container, QR-Karte, Highlights |
| **`control`** | `.kl` | 3 px `border` | 5 px `shadow` | `translateY(+3 px)`, Extrusion schrumpft auf **2 px** | Sekundär-Buttons, Zurück/Menü, Undo, Zifferntasten |
| **`primary`** | `.kd` | 3 px `shadow` | 7 px `shadow` (tief) | `translateY(+4 px)`, Extrusion schrumpft auf **3 px** | Haupt-CTAs (`NEUE RUNDE`, `SPIEL STARTEN`), Würfel-Dock-Rahmen |
| **`highlight`** | `.ky` | 3 px `border` | 6 px `shadow` | `translateY(+3 px)`, Extrusion schrumpft auf **3 px** | `WÜRFELN`, `OK`, aktive Join-Anfragen, Gold-Aktionen |
| **`recessed`** *(neu)* | – | 2 px `shadow` | **0 px** (stattdessen 3 px Innen-Schatten oben/links, 2 px Innen-Fase unten/rechts) | – | Würfelteller-Mulde, Direkt-Eingabe-Display, QR-Sucher |
| **`badge`** *(neu)* | – | 2 px `border` | 3 px `shadow` | – | Status-Chips (`Online`, `3/5 Würfel`), Bonus-Badge, Spieler-Emblem |

> **Wichtig für Flutter:** Statt `BoxShadow` mit Blur immer einen kleinen `CustomPainter` (`KerbeBoxPainter`) nutzen, der die 4 Seitenbalken (Ecken ausgespart!), die Boden-Extrusion und die innere 2-px-Highlight-/Schatten-Fase exakt auf ganze Pixel zeichnet. Das ist schneller, scharf auf jedem DPR und garantiert identische Ecken in allen Widgets.

### 4.2 Karten-Hierarchie (4 Ebenen)

1. **Ebene 0 – Tisch (`background`):** Trägt Textur (Papierkorn / Holz / Filz-Shader) und trägt nur Screen-Kopfzeile, Sektions-Labels und Fußnoten.
2. **Ebene 1 – Spielblock & Arbeitskarten (`card` / `surface`):** Die ruhige Arbeitsfläche mit 7 px Extrusion. Keine verschachtelten `card`-in-`card`-Stapel!
3. **Ebene 2 – Eingelassene Zonen (`recessed` / `trayBg`):** Tiefergelegte Mulden *innerhalb* einer Karte (Würfelteller im Dock, Ziffern-Display, Bonus-Fortschrittsbalken).
4. **Ebene 3 – Schwebendes & Aktives (Extrusion + Versatz):** Gehaltene Würfel (`translateY -5 px`, tieferer Schatten), Toasts, Bestätigungs-Banner, schwebende Score-Popups (`+35`, `+50`), Podiums-Krone.

### 4.3 Würfel-Skins (4 eigene, lizenzfreie Skins)

Alle Skins nutzen dasselbe 24×24-px-Grundraster (Augen 4×4 px, Eck-Aussparung 2 px, siehe [visual-assets.md](../research/visual-assets.md#L296-L305)) sowie das 16×16-px-Miniraster für die oberen Block-Zeilen (`Einser`–`Sechser`). **Bewusst kein klassisches Rot/Weiß-Standarddesign** (Markenabstand).

| Skin | Körper | Kontur | Fase oben (Highlight) | Fase unten (Schatten) | Augen (Pips) | Gehalten-Zustand (Held) | Passt ideal zu |
|---|---|---|---|---|---|---|---|
| **1. Elfenbein-Tinte** *(Standard)* | `#FBF6E9` | `#1A2D5A` | `#FFFFFF` | `#D6CEB8` | `#1A2D5A` | Körper `#FFE28A`, Fase `#FFF6CF` / `#D9AE3B`, Schloss-Badge `#1A2D5A` | Papier, Schiefer |
| **2. Messing & Ebenholz** | `#232B38` | `#0B0F17` | `#3E4C61` | `#141922` | `#F2C957` | Körper `#F2C957`, Pips `#141922`, Fase `#FFF0B3` / `#C49623` | Filz-Grün, Nacht |
| **3. Phosphor-Kristall** | `#162C42` | `#3CE8D5` | `#2B5478` | `#0C1826` | `#3CE8D5` | Körper `#FFD75E`, Kontur `#FFF3C2`, Pips `#13182E` | Nacht-Neon |
| **4. Eiche & Brandmal** | `#D4A36A` | `#26170E` | `#ECC48E` | `#A6753E` | `#26170E` | Körper `#F2C552`, Kontur `#26170E`, Pips `#26170E`, goldene Kerbe | Wirtshaus-Holz |

- **Held-Markierung doppelt kodiert:** Gehaltene Würfel wechseln nicht nur auf die Gold-Rampe und schweben 5 px höher (`scale 1.05`), sondern erhalten oben rechts ein **6×7-px-Schloss-Pixel-Badge** – sofort erkennbar auch ohne Farbsehen.
- **Unbekannter/Leerer Slot:** Gestrichelte 2-px-Pixel-Kontur in `trayMuted` (50 % Alpha), innen leicht abgedunkelt, optional kleines `?`- oder Punkt-Symbol in der Mitte.

### 4.4 Icon-Raster (16×16 px)

- **Raster:** Strikte `16×16` ViewBox (ganzzahlig skaliert auf 16, 24 oder 32 dp).
- **Safe-Zone:** 1 px freier Rand außen (Nutzfläche 14×14 px), damit Icons in Buttons nie an die Kerbe-Fase stoßen.
- **Strichstärke:** 2 px Hauptstriche, 1 px nur für feine Kerben/Ecken. Keine schrägen Vektorpfade – nur rechtwinklige Pixel-Pfade (`<path>` auf Integer-Koordinaten, wie in den V1-SVGs bereits angelegt!).
- **Farbe:** Einfarbig `currentColor` (übernimmt `ink`, `onAccentPrimary` oder `accent*`); nur Auszeichnungs-Icons (Krone, Stern-Medaille) dürfen optional 2-farbig (Füllung + Kontur) sein.
- **Standard-Katalog (18 Icons):** `menu`, `chevron-left`, `chevron-right`, `compare-grid`, `undo`, `plus`, `edit-pencil`, `check`, `close`, `qr-code`, `bluetooth`, `wifi-online`, `chart-history`, `settings-gear`, `lock-held` *(neu)*, `crown-winner` *(neu)*, `star-fivekind` *(neu)*, `bolt-bonus` *(neu)*, `palette-theme` *(neu)*, `sound-on/off` *(neu)*.

### 4.5 Partikel & Konfetti

Alle Partikel werden prozedural in einem leichten Flutter-`CustomPainter` gezeichnet (keine Bitmaps, null Blur, Koordinaten auf 2-px-Raster gerundet):

| Effekt | Auslöser | Formen & Größen | Anzahl | Farben | Verhalten |
|---|---|---|---|---|---|
| **Wurf-Staub** | Würfel landet im Tray | 2×2 & 4×2 px Pixel-Quadrate | 4–6 pro Würfel | `trayMuted` + `ink` (60 %) | Kurzer seitlicher Stoß beim Aufprall (220 ms, `steps(5)`), verblasst in 2 Stufen. |
| **Score-Popup** | Punkteeintrag ≥ 25 oder Bonus | `Jersey 15` Text (`+30`, `+35 BONUS!`, `+50 PASCH!`) mit 1-px-Kontur | 1 | `accentSuccess` / `held` | Steigt 28 px gestuft nach oben (650 ms, `steps(8)`), schnappt aus. |
| **Bonus-63-Funken** | Oberer Teil erreicht ≥ 63 | 2×2 & 4×4 px Diamanten/Kreuze | 14–18 | `held`, `accentSuccess`, `ink` | Entspringen aus der `Bonus ab 63`-Zeile, sprühen seitlich aus (700 ms). |
| **Sieger-/Pasch-Konfetti** | Fünferpasch (50/+50) & Spielende | 4×4 & 6×4 px Pixel-Rechtecke (kippend in 2 Frames: breit/schmal) | 28 (Pasch) / 48 (Spielende) | `held`, `accentPrimary`, `accentSuccess`, Spielerfarbe | Fällt mit leichter Sinus-Drift (15–20 fps), 1,1–1,5 s, respektiert `JuiceLevel` & `ReduceMotion`. |

### 4.6 Zustandsfarben & Semantik im Punkteblock

| Zustand einer Block-Zelle | Hintergrund | Text / Inhalt | Zusatz-Kodierung (ohne Farbe erkennbar) |
|---|---|---|---|
| **Frei (vor Wurf)** | `activeFill` | leer | Ruhige Fläche |
| **Potenzielle Vorschau** *(neu)* | `activeFill` | Zahl in `muted` (leichter Kontrast, z. B. `25`) | Feiner 1-px-Eck-Punkt oben rechts; verschwindet, wenn `0` |
| **Bester Zug-Hinweis** *(optional dezent)* | `activeFill` | Zahl in `inkSecondary` | Kleines 4×4-px-Plus-Zeichen neben Vorschau (nur bei ≥ 25 Pkt.) |
| **Ausgewählt (Direkt-Eingabe)** | `held` | Zahl in `onHeld` | 2 px Innenrahmen `border` |
| **Eingetragen (Punkte > 0)** | `surface` (abgeschlossene Spalte) / `activeFill` (aktives Spiel) | Zahl in `ink` | Fester Stand (nach 220-ms-Stamp) |
| **Gestrichen (0)** | wie oben | `0` in `struck` | Durchgestrichen + feine Pixel-Diagonale durch Zelle |
| **Warnung (1. Tap auf 0-Feld)** | `dangerFill` | `?` oder `0` in `accentDanger` | 2 px Innenrahmen `accentDanger` + horizontaler Warn-Shake |
| **Summenzeile / Bonus** | `surface` + 4-px-`dither` | Zahl in `ink` (Bonus erreicht: `accentSuccess`) | 4-px-Schachbrett-Dither + 2 px Trennlinie; Bonus-Zeile mit Mini-Fortschrittsbalken |
| **Endsumme** | `surface` + 4-px-`dither` | Zahl in `accentDanger` (22–24 px) | 2 px Oberlinie + größere Ziffern |

### 4.7 Abstände (4/8-px-Raster) & Touch-Targets

| Token | Wert (dp) | Einsatz |
|---|---|---|
| `spaceXs` | **4** | Innenabstand Badges, Pip-Abstand, Dither-Kachel |
| `spaceSm` | **8** | Abstand Label → Karte, Raster-Gaps zwischen Buttons/Ziffern |
| `spaceMd` | **12** | Karten-Innenpadding (kompakt), Gap zwischen Header-Elementen |
| `spaceLg` | **16** | Seitenrand (Screen horizontal Padding), Abstand zwischen Sektionen |
| `spaceXl` | **20** | Abstand zwischen Hauptgruppen |
| `space2xl` | **24** | Größere Sektions-Zäsur (Verlauf, Spielende) |
| `space3xl` | **32** | Hero-Abstand auf Startscreen |

- **Touch-Targets:** Alle interaktiven Buttons außerhalb der kompakten 19-Zeilen-Matrix mindestens **44×44 dp** (Haupt-CTAs **52–60 dp** Höhe). Im Punkteblock selbst beträgt die Standard-Zeilenhöhe **24–26 dp** (damit alle 19 Zeilen + Würfel-Dock ohne Scrollen auf 390×844 passen); im Modus **„Große Zahlen“** wächst sie auf **32 dp** (Block wird dann sauber scrollbar).

### 4.8 Schriftgrößen-Skala

| Rolle | Font-Familie | Größe (Normal / Große Zahlen) | Line-Height | Besonderheiten |
|---|---|---|---|---|
| `displayLogo` | Jersey 25 | 72–76 sp | 1.0 | `letterSpacing: 3`, 2,5 px Kontur + 5 px gestapelte harte Extrusion |
| `displayBanner` | Jersey 25 | 52–58 sp | 1.0 | Sieger-Titel (`BEN GEWINNT`), Podiums-Rang |
| `titleScreen` | Jersey 15 | 32–34 sp | 1.0 | Screen-Kopfzeile (`Neue Runde`, `Einstellungen`) |
| `ctaPrimary` | Jersey 15 | 28–32 sp | 1.0 | `letterSpacing: 2`, Großbuchstaben (`WÜRFELN`, `NEUE RUNDE`) |
| `scoreTotal` | Jersey 15 | 22 / 26 sp | 1.0 | Endsumme, `tabularFigures` |
| `scoreCell` | Jersey 15 | 19 / 24 sp | 1.0 | Block-Zellen, `tabularFigures` |
| `headingCard` | Jersey 15 | 22–24 sp | 1.05 | Spielernamen, Kartentitel, Raum-Code (40 sp) |
| `bodyUi` | Inter 500/700 | 14 / 15 sp | 1.3 | Einstellungen, Toasts, Buttons |
| `cellLabel` | Inter 500/700 | 12 / 14 sp | 1.15 | Kategorienamen im Block (`Kleine Straße`) |
| `sectionLabel` | Inter 700 | 11 / 12 sp | 1.1 | `UPPERCASE`, `letterSpacing: 0.6` (`SPIELER & TEAMS`) |

> **DPR-Hinweis:** Für Jersey 15/25 kein Faux-Bold (`FontWeight.w400` fest belassen) und möglichst nah an ganzzahligen Pixel-Stufen rendern (siehe [visual-assets.md](../research/visual-assets.md#L54-L62)).

---

## 5. Motion & Juice

### 5.1 Pixel-Motion-Grundregeln
- **Gestuftes Easing:** Statt glatter Material-Kurven nutzt Kniffex eine `SteppedCurve(steps)` (analog zu CSS `steps(n)`), typischerweise `steps(3)` bis `steps(10)`. Dadurch rastet jede Animation optisch ins Pixelraster ein.
- **Sub-300ms-Regel für UI:** Taps, Auswahl und Zustandswechsel dauern **80–220 ms** (Emil-Kowalski-Prinzip: direkt, nie zäh). Nur Würfelwürfe (550–750 ms) und echte Feier-Momente (700–1300 ms) dürfen länger laufen – und blockieren niemals die nächste Eingabe.
- **3 Juice-Stufen in den Einstellungen:**
  - `voll`: Alle Animationen, Partikel, Mini-Screen-Shake, Score-Popups.
  - `dezent`: Knackige Würfel- & Button-Animationen + Flash, **ohne** Screen-Shake und mit halber Partikelmenge.
  - `aus` (oder System-`ReduceMotion`): Siehe Abschnitt 5.3.

### 5.2 Momente-Katalog (Dauer, Easing, Haptik, Sound)

| Moment | Dauer | Easing / Schritte | Visueller Ablauf | Haptik (`HapticFeedback`) | Sound-Idee (Kenney CC0 / ChipTone) |
|---|---|---|---|---|---|
| **Button-Druck (Kerbe)** | 80 ms down / 100 ms up | `steps(2)` | Extrusion drückt sich um 3–4 px ein (`translateY`), sofortiger Rückfeder-Snap beim Loslassen | `selectionClick` (nur bei primären/Würfel-Buttons) | Kurzer trockener Holz-/Tasten-Klick (Kenney Interface) |
| **Würfeln (5 Würfel)** | 650 ms (Stagger +35 ms pro freiem Würfel) | `steps(10)` | Freie Würfel heben ab (`scale 1.28`), kippen 2-achsig abwechselnd (`vRollA`/`vRollB`), landen mit kurzem Squash (`scale 0.92 → 1.04 → 1.0`) + 4 Wurf-Staub-Pixeln; gehaltene Würfel zucken minimal (`±1 px`) | `lightImpact` beim Start + kurzes `selectionClick` bei letzter Landung | 3–4 gestaffelte Würfel-Klacker auf Filz/Holz (Kenney Casino `diceThrow`) |
| **Würfel Halten / Lösen** | 140 ms | `steps(4)` | Halten: Würfel springt auf `translateY(-5 px) scale(1.08 → 1.05)`, wechselt auf `held`-Rampe, Schloss-Badge poppt ein. Lösen: schnappt zurück auf `0 px` | `selectionClick` | Heller Metall-/Chip-Klick beim Halten (Pitch +15 %), tieferer Klick beim Lösen (Pitch −10 %) |
| **Potenzielle Vorschau** | 160 ms (nach Landung) | `steps(3)` | Offene Zellen blenden mögliche Punktzahlen gestuft ein (`opacity 0 → 1`) | *keine* | *kein Sound* (sonst zu unruhig) |
| **Normales Eintragen** | 240 ms | `steps(4)` | Zelle blitzt kurz in `held` (1 Frame), Zahl stempelt ein (`scale 1.25 → 1.0`), Summenzeilen zählen in 3 diskreten Schritten hoch | `lightImpact` | Satter Bleistift-/Stempel-Tap (ChipTone kurz) |
| **Bonus 63 erreicht (+35)** | 750 ms | `steps(8)` | `Bonus ab 63`-Zeile blitzt in `successFill`, Fortschrittsbalken schnappt auf 100 %, `+35 BONUS!`-Popup steigt auf, 16 Gold-Funken | `successNotification` *(Fallback Android: `mediumImpact`)* | Aufsteigender 3-Ton-Akkord / Glöckchen (ChipTone Arpeggio C–E–G) |
| **Fünferpasch (50 / +50)** | 1100 ms | 50 ms **Hit-Pause** → `steps(10)` | 50 ms Freeze-Frame → gerichteter vertikaler Mini-Shake der Dock/Block-Ebene (`±3 px`, 3 Stufen Decay) → Gold-Flash auf Zelle → `+50 FÜNFERPASCH!`-Banner → 28 Pixel-Konfetti | `heavyImpact` (+ 90 ms später `lightImpact` als Doppelschlag) | Fanfare: tiefer Impact + funkelndes 5-Ton-Chiptune-Jingle (ChipTone) |
| **Streichen – 1. Tap (Warnung)** | 280 ms | `steps(4)` × 2 | Zelle füllt sich in `dangerFill` + `accentDanger`-Rahmen, horizontaler „Nein“-Shake (`±4 px`), Toast fährt über Dock ein | `warningNotification` *(Fallback: `mediumImpact`)* | Kurzer dumpfer Doppel-Ton („möp-möp“, ChipTone tief) |
| **Streichen – 2. Tap (Bestätigt)** | 220 ms | `steps(4)` | Pixel-Diagonale zieht sich in 4 Schritten von oben-links nach unten-rechts über die `0` | `mediumImpact` | Kurzer Papier-Kratzer / dumpfer „Thud“ |
| **Spielende (Podium)** | 1200 ms gesamt | `steps(6)` je Säule, Stagger 150 ms | Podiums-Säulen fahren nacheinander hoch (Platz 3 → 2 → 1), Krone fällt gestuft auf Platz 1, 48 Pixel-Konfetti rieseln langsam aus | `successNotification` bei Platz 1 | Festlicher kurzer Sieger-Tusch (ChipTone, 1,0 s) |

### 5.3 Reduce-Motion-Verhalten

Aktiviert automatisch bei `MediaQuery.disableAnimationsOf(context) == true` **oder** über den In-App-Schalter „Bewegung reduzieren“:

- **Ausgeschaltet:** Alle Screen-Shakes, 3D-Würfel-Kipp-Animationen, Podiums-Hochfahr-Animationen, Partikel/Konfetti, animierte Scan-Linie im QR-Sucher, animierter Filz-Swirl-Shader (wechselt auf Stufe 0 = statisches Bild/Gradient).
- **Erhalten (barrierefrei & klar):** Sofortiger Zustandswechsel oder ein ruhiger **120-ms-Opacity-Crossfade** beim Erscheinen von neuen Würfelaugen, Toasts und eingetragenen Zahlen; alle Farb-, Rahmen-, Schloss-Badge- und Haptik-/Sound-Signale bleiben uneingeschränkt aktiv.

---

## 6. Empfohlene neue Einstellungen (`VEinstellungen`)

Erweiterung der V1-Einstellungen in 4 klare Gruppen (alle mit Standardwerten, die „out of the box“ großartig wirken):

| Gruppe | Einstellung | Optionen / Steuerung | Standard | Nutzen |
|---|---|---|---|---|
| **TISCH & OPTIK** | **Tisch-Theme** *(neu)* | Visueller Karten-Picker: *Papier · Filz-Grün · Nacht-Neon · Wirtshaus-Holz · Schiefer-Kontrast* (+ Schalter „Mit System hell/dunkel koppeln“ → Papier / Filz-Grün) | Papier (oder System) | Sofortige Atmosphäre je Stimmung/Licht |
| **TISCH & OPTIK** | **Würfel-Skin** *(neu)* | Visueller 24×24-Picker: *Elfenbein · Messing · Phosphor · Eiche* (+ Option „Passend zum Theme“) | Passend zum Theme | Persönlicher Spieltisch-Charakter |
| **TISCH & OPTIK** | **Hintergrund-Effekt** *(neu)* | *Statisch · Standard (15 fps) · Voll (60 fps)* | Standard | Kontrolle über Akku & Shader-Last |
| **TISCH & OPTIK** | **Röhren-Effekt (CRT)** | *Aus · Leicht · Retro* | Aus | Optionaler Nostalgie-Layer (besonders stark auf Nacht-Neon) |
| **SPIELGEFÜHL** | **Juice & Effekte** *(erweitert)* | *Aus · Dezent · Voll* | Voll | Feine Kontrolle statt nur An/Aus |
| **SPIELGEFÜHL** | **Sound-Pack** *(neu)* | *Aus · Holz & Filz · 8-Bit Arcade* | Holz & Filz | Passt Akustik an Papier/Holz oder Nacht-Neon an |
| **SPIELGEFÜHL** | **Vibration (Haptik)** | An / Aus | An | Pflicht nach Plattform-HIG |
| **SPIELGEFÜHL** | **Bewegung reduzieren** | *System · Immer an* | System | Barrierefreiheit / Motion-Sensitivity |
| **KOMFORT & BLOCK** | **Punkte-Vorschau** *(neu)* | An / Aus | An | Zeigt mögliche Punkte nach Wurf in freien Zeilen; aus für Puristen |
| **KOMFORT & BLOCK** | **Große Zahlen** *(neu)* | Normal / Groß | Normal | Erhöht Block-Ziffern (19→24 sp) & Zeilenhöhe (24→32 dp, scrollbar) |
| **KOMFORT & BLOCK** | **Linkshänder-Layout** *(neu)* | Aus / An | Aus | Spiegelt Undo-Button, Spieler-Pfeile und Eingabe-Ausrichtung für Einhand-Bedienung links |
| **SPIEL** | *Bestehende V1-Optionen* | Automatisch nächster Spieler, Bildschirm anlassen, Würfel-Modus, Standard-Regeln, Sprache | wie V1 | Bewährte Grundfunktion |

---

## 7. Flutter-Umsetzung: `ThemeExtension`-Architektur (für Issue #11)

Die App (`app/lib/theme/`) sollte **keine** Farben, Abstände oder Animationsdauern direkt in Widgets hartcodieren. Stattdessen kapseln vier `ThemeExtension`-Klassen das gesamte Design-System. Damit kann Issue #11 sofort mit dem Theme „Papier“ starten und alle weiteren Themes, Würfel-Skins, „Große Zahlen“ und Juice-Stufen ohne Widget-Umbau zuschalten.

### Empfohlene Dateistruktur unter `app/lib/theme/`
```text
app/lib/theme/
├── kniffex_theme_enums.dart   # KniffexTableTheme, KniffexDiceSkin, KniffexJuiceLevel
├── kniffex_colors.dart        # KniffexColors (ThemeExtension) + 5 Presets
├── kniffex_metrics.dart       # KniffexMetrics (ThemeExtension, 4/8-Raster, largeNumbers)
├── kniffex_motion.dart        # KniffexMotion (ThemeExtension, SteppedCurve, ReduceMotion)
├── kniffex_dice_theme.dart    # KniffexDiceTheme (ThemeExtension) + 4 Skin-Presets
└── kniffex_theme.dart         # buildKniffexThemeData() + BuildContext-Shortcuts
```

### Dart-Codeskizze (konsolidiert als Vorlage für Issue #11)

```dart
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Wählbare Tisch-Themes.
enum KniffexTableTheme {
  papier,
  filzGruen,
  nachtNeon,
  wirtshausHolz,
  schieferKontrast,
}

/// Wählbare Würfel-Skins.
enum KniffexDiceSkin {
  elfenbein,
  messing,
  phosphor,
  eiche,
}

/// Stärke von Partikeln, Shake und Feier-Animationen.
enum KniffexJuiceLevel { aus, dezent, voll }

/// Diskrete Pixel-Kurve analog zu CSS `steps(count)`.
class SteppedCurve extends Curve {
  const SteppedCurve(this.steps) : assert(steps > 0);
  final int steps;

  @override
  double transformInternal(double t) {
    if (t >= 1.0) return 1.0;
    return (t * steps).floor() / steps;
  }
}

/// 1. Farb-Tokens (vollständige Rollen für alle 5 Tisch-Themes).
@immutable
class KniffexColors extends ThemeExtension<KniffexColors> {
  const KniffexColors({
    required this.brightness,
    required this.background,
    required this.onBackground,
    required this.mutedOnBackground,
    required this.surface,
    required this.surfaceAlt,
    required this.activeFill,
    required this.ink,
    required this.inkSecondary,
    required this.muted,
    required this.struck,
    required this.accentPrimary,
    required this.onAccentPrimary,
    required this.accentDanger,
    required this.dangerFill,
    required this.accentSuccess,
    required this.successFill,
    required this.held,
    required this.onHeld,
    required this.dither,
    required this.border,
    required this.shadow,
    required this.trayBg,
    required this.trayInk,
    required this.trayMuted,
    required this.shaderColA,
    required this.shaderColB,
    required this.shaderColC,
  });

  final Brightness brightness;
  final Color background;
  final Color onBackground;
  final Color mutedOnBackground;
  final Color surface;
  final Color surfaceAlt;
  final Color activeFill;
  final Color ink;
  final Color inkSecondary;
  final Color muted;
  final Color struck;
  final Color accentPrimary;
  final Color onAccentPrimary;
  final Color accentDanger;
  final Color dangerFill;
  final Color accentSuccess;
  final Color successFill;
  final Color held;
  final Color onHeld;
  final Color dither;
  final Color border;
  final Color shadow;
  final Color trayBg;
  final Color trayInk;
  final Color trayMuted;
  final Color shaderColA;
  final Color shaderColB;
  final Color shaderColC;

  static const KniffexColors papier = KniffexColors(
    brightness: Brightness.light,
    background: Color(0xFFF3EEE1),
    onBackground: Color(0xFF1A2D5A),
    mutedOnBackground: Color(0xFF4A5F8F),
    surface: Color(0xFFFBF9F3),
    surfaceAlt: Color(0xFFF8F5EC),
    activeFill: Color(0xFFDBE3F0),
    ink: Color(0xFF1A2D5A),
    inkSecondary: Color(0xFF34508C),
    muted: Color(0xFF4A5F8F),
    struck: Color(0xFF586B94),
    accentPrimary: Color(0xFF1A2D5A),
    onAccentPrimary: Color(0xFFF3EEE1),
    accentDanger: Color(0xFFB8322A),
    dangerFill: Color(0xFFF6D4CF),
    accentSuccess: Color(0xFF266E45),
    successFill: Color(0xFFD7EFE0),
    held: Color(0xFFFFE28A),
    onHeld: Color(0xFF1A2D5A),
    dither: Color(0x291A2D5A),
    border: Color(0xFF1A2D5A),
    shadow: Color(0xFF0F1C3D),
    trayBg: Color(0xFF13234A),
    trayInk: Color(0xFFF3EEE1),
    trayMuted: Color(0xFFB9C4DD),
    shaderColA: Color(0xFFECE5D4),
    shaderColB: Color(0xFFF3EEE1),
    shaderColC: Color(0xFFFAF7EE),
  );

  static const KniffexColors filzGruen = KniffexColors(
    brightness: Brightness.dark,
    background: Color(0xFF102921),
    onBackground: Color(0xFFF4EFE2),
    mutedOnBackground: Color(0xFF96B8A8),
    surface: Color(0xFF18382E),
    surfaceAlt: Color(0xFF20473A),
    activeFill: Color(0xFF285747),
    ink: Color(0xFFF4EFE2),
    inkSecondary: Color(0xFFCBE0D4),
    muted: Color(0xFF96B8A8),
    struck: Color(0xFF7EA392),
    accentPrimary: Color(0xFFF2C957),
    onAccentPrimary: Color(0xFF102921),
    accentDanger: Color(0xFFFF948A),
    dangerFill: Color(0xFF4A2322),
    accentSuccess: Color(0xFF63E29B),
    successFill: Color(0xFF1C4F38),
    held: Color(0xFFF2C957),
    onHeld: Color(0xFF102921),
    dither: Color(0x1CF4EFE2),
    border: Color(0xFF091A14),
    shadow: Color(0xFF071410),
    trayBg: Color(0xFF0B1D17),
    trayInk: Color(0xFFF4EFE2),
    trayMuted: Color(0xFF96B8A8),
    shaderColA: Color(0xFF0D221B),
    shaderColB: Color(0xFF143329),
    shaderColC: Color(0xFF1E4A3C),
  );

  static const KniffexColors nachtNeon = KniffexColors(
    brightness: Brightness.dark,
    background: Color(0xFF0F1326),
    onBackground: Color(0xFFF0F4FF),
    mutedOnBackground: Color(0xFF93A4D6),
    surface: Color(0xFF181E3B),
    surfaceAlt: Color(0xFF222A4F),
    activeFill: Color(0xFF2A3666),
    ink: Color(0xFFF0F4FF),
    inkSecondary: Color(0xFFB9C8F5),
    muted: Color(0xFF93A4D6),
    struck: Color(0xFF7E8FC4),
    accentPrimary: Color(0xFF3CE8D5),
    onAccentPrimary: Color(0xFF0D1324),
    accentDanger: Color(0xFFFF829E),
    dangerFill: Color(0xFF471D34),
    accentSuccess: Color(0xFF6FF28B),
    successFill: Color(0xFF183D32),
    held: Color(0xFFFFD75E),
    onHeld: Color(0xFF13182E),
    dither: Color(0x1F3CE8D5),
    border: Color(0xFF4A5C99),
    shadow: Color(0xFF060814),
    trayBg: Color(0xFF0B0F21),
    trayInk: Color(0xFFF0F4FF),
    trayMuted: Color(0xFF93A4D6),
    shaderColA: Color(0xFF0B0F20),
    shaderColB: Color(0xFF141B38),
    shaderColC: Color(0xFF212E5C),
  );

  static const KniffexColors wirtshausHolz = KniffexColors(
    brightness: Brightness.dark,
    background: Color(0xFF322015),
    onBackground: Color(0xFFF6EFE0),
    mutedOnBackground: Color(0xFFD8C3A8),
    surface: Color(0xFFF6EFE0),
    surfaceAlt: Color(0xFFEDE3CE),
    activeFill: Color(0xFFE5D7BC),
    ink: Color(0xFF26170E),
    inkSecondary: Color(0xFF543521),
    muted: Color(0xFF6B4C35),
    struck: Color(0xFF7A5E47),
    accentPrimary: Color(0xFF26170E),
    onAccentPrimary: Color(0xFFF6EFE0),
    accentDanger: Color(0xFFAD2B22),
    dangerFill: Color(0xFFF4D3C8),
    accentSuccess: Color(0xFF25693F),
    successFill: Color(0xFFD7EBD8),
    held: Color(0xFFF2C552),
    onHeld: Color(0xFF26170E),
    dither: Color(0x2426170E),
    border: Color(0xFF26170E),
    shadow: Color(0xFF170D07),
    trayBg: Color(0xFF21140C),
    trayInk: Color(0xFFF6EFE0),
    trayMuted: Color(0xFFCEB99E),
    shaderColA: Color(0xFF26170E),
    shaderColB: Color(0xFF322015),
    shaderColC: Color(0xFF452D1E),
  );

  static const KniffexColors schieferKontrast = KniffexColors(
    brightness: Brightness.dark,
    background: Color(0xFF0D1017),
    onBackground: Color(0xFFF8FAFC),
    mutedOnBackground: Color(0xFF9EB0C9),
    surface: Color(0xFF171C26),
    surfaceAlt: Color(0xFF212836),
    activeFill: Color(0xFF2A3447),
    ink: Color(0xFFF8FAFC),
    inkSecondary: Color(0xFFD1DCEB),
    muted: Color(0xFF9EB0C9),
    struck: Color(0xFF8EA1BD),
    accentPrimary: Color(0xFFFFD95A),
    onAccentPrimary: Color(0xFF0D1017),
    accentDanger: Color(0xFFFF7A7A),
    dangerFill: Color(0xFF4A2024),
    accentSuccess: Color(0xFF5CE68A),
    successFill: Color(0xFF16422A),
    held: Color(0xFFFFD95A),
    onHeld: Color(0xFF0D1017),
    dither: Color(0x1FF8FAFC),
    border: Color(0xFF586985),
    shadow: Color(0xFF030508),
    trayBg: Color(0xFF090C12),
    trayInk: Color(0xFFF8FAFC),
    trayMuted: Color(0xFF9EB0C9),
    shaderColA: Color(0xFF0A0D13),
    shaderColB: Color(0xFF0D1017),
    shaderColC: Color(0xFF161C28),
  );

  static KniffexColors fromPreset(KniffexTableTheme preset) => switch (preset) {
        KniffexTableTheme.papier => papier,
        KniffexTableTheme.filzGruen => filzGruen,
        KniffexTableTheme.nachtNeon => nachtNeon,
        KniffexTableTheme.wirtshausHolz => wirtshausHolz,
        KniffexTableTheme.schieferKontrast => schieferKontrast,
      };

  @override
  KniffexColors copyWith({
    Brightness? brightness,
    Color? background,
    Color? onBackground,
    Color? mutedOnBackground,
    Color? surface,
    Color? surfaceAlt,
    Color? activeFill,
    Color? ink,
    Color? inkSecondary,
    Color? muted,
    Color? struck,
    Color? accentPrimary,
    Color? onAccentPrimary,
    Color? accentDanger,
    Color? dangerFill,
    Color? accentSuccess,
    Color? successFill,
    Color? held,
    Color? onHeld,
    Color? dither,
    Color? border,
    Color? shadow,
    Color? trayBg,
    Color? trayInk,
    Color? trayMuted,
    Color? shaderColA,
    Color? shaderColB,
    Color? shaderColC,
  }) {
    return KniffexColors(
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      onBackground: onBackground ?? this.onBackground,
      mutedOnBackground: mutedOnBackground ?? this.mutedOnBackground,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      activeFill: activeFill ?? this.activeFill,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      muted: muted ?? this.muted,
      struck: struck ?? this.struck,
      accentPrimary: accentPrimary ?? this.accentPrimary,
      onAccentPrimary: onAccentPrimary ?? this.onAccentPrimary,
      accentDanger: accentDanger ?? this.accentDanger,
      dangerFill: dangerFill ?? this.dangerFill,
      accentSuccess: accentSuccess ?? this.accentSuccess,
      successFill: successFill ?? this.successFill,
      held: held ?? this.held,
      onHeld: onHeld ?? this.onHeld,
      dither: dither ?? this.dither,
      border: border ?? this.border,
      shadow: shadow ?? this.shadow,
      trayBg: trayBg ?? this.trayBg,
      trayInk: trayInk ?? this.trayInk,
      trayMuted: trayMuted ?? this.trayMuted,
      shaderColA: shaderColA ?? this.shaderColA,
      shaderColB: shaderColB ?? this.shaderColB,
      shaderColC: shaderColC ?? this.shaderColC,
    );
  }

  @override
  KniffexColors lerp(ThemeExtension<KniffexColors>? other, double t) {
    if (other is! KniffexColors) return this;
    return KniffexColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      background: Color.lerp(background, other.background, t)!,
      onBackground: Color.lerp(onBackground, other.onBackground, t)!,
      mutedOnBackground: Color.lerp(mutedOnBackground, other.mutedOnBackground, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      activeFill: Color.lerp(activeFill, other.activeFill, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      struck: Color.lerp(struck, other.struck, t)!,
      accentPrimary: Color.lerp(accentPrimary, other.accentPrimary, t)!,
      onAccentPrimary: Color.lerp(onAccentPrimary, other.onAccentPrimary, t)!,
      accentDanger: Color.lerp(accentDanger, other.accentDanger, t)!,
      dangerFill: Color.lerp(dangerFill, other.dangerFill, t)!,
      accentSuccess: Color.lerp(accentSuccess, other.accentSuccess, t)!,
      successFill: Color.lerp(successFill, other.successFill, t)!,
      held: Color.lerp(held, other.held, t)!,
      onHeld: Color.lerp(onHeld, other.onHeld, t)!,
      dither: Color.lerp(dither, other.dither, t)!,
      border: Color.lerp(border, other.border, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      trayBg: Color.lerp(trayBg, other.trayBg, t)!,
      trayInk: Color.lerp(trayInk, other.trayInk, t)!,
      trayMuted: Color.lerp(trayMuted, other.trayMuted, t)!,
      shaderColA: Color.lerp(shaderColA, other.shaderColA, t)!,
      shaderColB: Color.lerp(shaderColB, other.shaderColB, t)!,
      shaderColC: Color.lerp(shaderColC, other.shaderColC, t)!,
    );
  }
}

/// 2. Würfel-Skin-Tokens (4-Ton-Rampe + Held-Zustand).
@immutable
class KniffexDiceTheme extends ThemeExtension<KniffexDiceTheme> {
  const KniffexDiceTheme({
    required this.body,
    required this.border,
    required this.bevelTop,
    required this.bevelBottom,
    required this.pip,
    required this.heldBody,
    required this.heldBevelTop,
    required this.heldBevelBottom,
    required this.heldPip,
  });

  final Color body;
  final Color border;
  final Color bevelTop;
  final Color bevelBottom;
  final Color pip;
  final Color heldBody;
  final Color heldBevelTop;
  final Color heldBevelBottom;
  final Color heldPip;

  static const KniffexDiceTheme elfenbein = KniffexDiceTheme(
    body: Color(0xFFFBF6E9),
    border: Color(0xFF1A2D5A),
    bevelTop: Color(0xFFFFFFFF),
    bevelBottom: Color(0xFFD6CEB8),
    pip: Color(0xFF1A2D5A),
    heldBody: Color(0xFFFFE28A),
    heldBevelTop: Color(0xFFFFF6CF),
    heldBevelBottom: Color(0xFFD9AE3B),
    heldPip: Color(0xFF1A2D5A),
  );

  static const KniffexDiceTheme messing = KniffexDiceTheme(
    body: Color(0xFF232B38),
    border: Color(0xFF0B0F17),
    bevelTop: Color(0xFF3E4C61),
    bevelBottom: Color(0xFF141922),
    pip: Color(0xFFF2C957),
    heldBody: Color(0xFFF2C957),
    heldBevelTop: Color(0xFFFFF0B3),
    heldBevelBottom: Color(0xFFC49623),
    heldPip: Color(0xFF141922),
  );

  static const KniffexDiceTheme phosphor = KniffexDiceTheme(
    body: Color(0xFF162C42),
    border: Color(0xFF3CE8D5),
    bevelTop: Color(0xFF2B5478),
    bevelBottom: Color(0xFF0C1826),
    pip: Color(0xFF3CE8D5),
    heldBody: Color(0xFFFFD75E),
    heldBevelTop: Color(0xFFFFF3C2),
    heldBevelBottom: Color(0xFFD19E24),
    heldPip: Color(0xFF13182E),
  );

  static const KniffexDiceTheme eiche = KniffexDiceTheme(
    body: Color(0xFFD4A36A),
    border: Color(0xFF26170E),
    bevelTop: Color(0xFFECC48E),
    bevelBottom: Color(0xFFA6753E),
    pip: Color(0xFF26170E),
    heldBody: Color(0xFFF2C552),
    heldBevelTop: Color(0xFFFFE7A3),
    heldBevelBottom: Color(0xFFC79524),
    heldPip: Color(0xFF26170E),
  );

  static KniffexDiceTheme fromSkin(KniffexDiceSkin skin) => switch (skin) {
        KniffexDiceSkin.elfenbein => elfenbein,
        KniffexDiceSkin.messing => messing,
        KniffexDiceSkin.phosphor => phosphor,
        KniffexDiceSkin.eiche => eiche,
      };

  static KniffexDiceSkin defaultSkinFor(KniffexTableTheme theme) => switch (theme) {
        KniffexTableTheme.papier => KniffexDiceSkin.elfenbein,
        KniffexTableTheme.filzGruen => KniffexDiceSkin.messing,
        KniffexTableTheme.nachtNeon => KniffexDiceSkin.phosphor,
        KniffexTableTheme.wirtshausHolz => KniffexDiceSkin.eiche,
        KniffexTableTheme.schieferKontrast => KniffexDiceSkin.elfenbein,
      };

  @override
  KniffexDiceTheme copyWith({
    Color? body,
    Color? border,
    Color? bevelTop,
    Color? bevelBottom,
    Color? pip,
    Color? heldBody,
    Color? heldBevelTop,
    Color? heldBevelBottom,
    Color? heldPip,
  }) =>
      KniffexDiceTheme(
        body: body ?? this.body,
        border: border ?? this.border,
        bevelTop: bevelTop ?? this.bevelTop,
        bevelBottom: bevelBottom ?? this.bevelBottom,
        pip: pip ?? this.pip,
        heldBody: heldBody ?? this.heldBody,
        heldBevelTop: heldBevelTop ?? this.heldBevelTop,
        heldBevelBottom: heldBevelBottom ?? this.heldBevelBottom,
        heldPip: heldPip ?? this.heldPip,
      );

  @override
  KniffexDiceTheme lerp(ThemeExtension<KniffexDiceTheme>? other, double t) {
    if (other is! KniffexDiceTheme) return this;
    return KniffexDiceTheme(
      body: Color.lerp(body, other.body, t)!,
      border: Color.lerp(border, other.border, t)!,
      bevelTop: Color.lerp(bevelTop, other.bevelTop, t)!,
      bevelBottom: Color.lerp(bevelBottom, other.bevelBottom, t)!,
      pip: Color.lerp(pip, other.pip, t)!,
      heldBody: Color.lerp(heldBody, other.heldBody, t)!,
      heldBevelTop: Color.lerp(heldBevelTop, other.heldBevelTop, t)!,
      heldBevelBottom: Color.lerp(heldBevelBottom, other.heldBevelBottom, t)!,
      heldPip: Color.lerp(heldPip, other.heldPip, t)!,
    );
  }
}

/// 3. Geometrie-, Raster- & Lesbarkeits-Tokens (inkl. "Große Zahlen").
@immutable
class KniffexMetrics extends ThemeExtension<KniffexMetrics> {
  const KniffexMetrics({
    this.borderWidth = 3.0,
    this.cardExtrusion = 7.0,
    this.controlExtrusion = 5.0,
    this.highlightExtrusion = 6.0,
    this.badgeExtrusion = 3.0,
    this.ditherTile = 4.0,
    this.blockRowHeight = 25.0,
    this.scoreCellFontSize = 19.0,
    this.scoreTotalFontSize = 22.0,
    this.leftHanded = false,
  });

  final double borderWidth;
  final double cardExtrusion;
  final double controlExtrusion;
  final double highlightExtrusion;
  final double badgeExtrusion;
  final double ditherTile;
  final double blockRowHeight;
  final double scoreCellFontSize;
  final double scoreTotalFontSize;
  final bool leftHanded;

  factory KniffexMetrics.standard({bool largeNumbers = false, bool leftHanded = false}) {
    return KniffexMetrics(
      blockRowHeight: largeNumbers ? 32.0 : 25.0,
      scoreCellFontSize: largeNumbers ? 24.0 : 19.0,
      scoreTotalFontSize: largeNumbers ? 26.0 : 22.0,
      leftHanded: leftHanded,
    );
  }

  @override
  KniffexMetrics copyWith({
    double? borderWidth,
    double? cardExtrusion,
    double? controlExtrusion,
    double? highlightExtrusion,
    double? badgeExtrusion,
    double? ditherTile,
    double? blockRowHeight,
    double? scoreCellFontSize,
    double? scoreTotalFontSize,
    bool? leftHanded,
  }) =>
      KniffexMetrics(
        borderWidth: borderWidth ?? this.borderWidth,
        cardExtrusion: cardExtrusion ?? this.cardExtrusion,
        controlExtrusion: controlExtrusion ?? this.controlExtrusion,
        highlightExtrusion: highlightExtrusion ?? this.highlightExtrusion,
        badgeExtrusion: badgeExtrusion ?? this.badgeExtrusion,
        ditherTile: ditherTile ?? this.ditherTile,
        blockRowHeight: blockRowHeight ?? this.blockRowHeight,
        scoreCellFontSize: scoreCellFontSize ?? this.scoreCellFontSize,
        scoreTotalFontSize: scoreTotalFontSize ?? this.scoreTotalFontSize,
        leftHanded: leftHanded ?? this.leftHanded,
      );

  @override
  KniffexMetrics lerp(ThemeExtension<KniffexMetrics>? other, double t) {
    if (other is! KniffexMetrics) return this;
    return KniffexMetrics(
      borderWidth: ui.lerpDouble(borderWidth, other.borderWidth, t)!,
      cardExtrusion: ui.lerpDouble(cardExtrusion, other.cardExtrusion, t)!,
      controlExtrusion: ui.lerpDouble(controlExtrusion, other.controlExtrusion, t)!,
      highlightExtrusion: ui.lerpDouble(highlightExtrusion, other.highlightExtrusion, t)!,
      badgeExtrusion: ui.lerpDouble(badgeExtrusion, other.badgeExtrusion, t)!,
      ditherTile: ui.lerpDouble(ditherTile, other.ditherTile, t)!,
      blockRowHeight: ui.lerpDouble(blockRowHeight, other.blockRowHeight, t)!,
      scoreCellFontSize: ui.lerpDouble(scoreCellFontSize, other.scoreCellFontSize, t)!,
      scoreTotalFontSize: ui.lerpDouble(scoreTotalFontSize, other.scoreTotalFontSize, t)!,
      leftHanded: t < 0.5 ? leftHanded : other.leftHanded,
    );
  }
}

/// 4. Motion-, Juice- & Reduce-Motion-Tokens.
@immutable
class KniffexMotion extends ThemeExtension<KniffexMotion> {
  const KniffexMotion({
    required this.juiceLevel,
    required this.reduceMotion,
    this.pressDuration = const Duration(milliseconds: 80),
    this.holdDuration = const Duration(milliseconds: 140),
    this.stampDuration = const Duration(milliseconds: 240),
    this.rollDuration = const Duration(milliseconds: 650),
    this.shakeDuration = const Duration(milliseconds: 280),
    this.celebrationDuration = const Duration(milliseconds: 1100),
    this.pixelCurveFast = const SteppedCurve(4),
    this.pixelCurveRoll = const SteppedCurve(10),
  });

  final KniffexJuiceLevel juiceLevel;
  final bool reduceMotion;
  final Duration pressDuration;
  final Duration holdDuration;
  final Duration stampDuration;
  final Duration rollDuration;
  final Duration shakeDuration;
  final Duration celebrationDuration;
  final Curve pixelCurveFast;
  final Curve pixelCurveRoll;

  bool get allowParticles => !reduceMotion && juiceLevel != KniffexJuiceLevel.aus;
  bool get allowScreenShake => !reduceMotion && juiceLevel == KniffexJuiceLevel.voll;
  double get particleMultiplier => switch (juiceLevel) {
        KniffexJuiceLevel.aus => 0.0,
        KniffexJuiceLevel.dezent => 0.5,
        KniffexJuiceLevel.voll => 1.0,
      };

  @override
  KniffexMotion copyWith({
    KniffexJuiceLevel? juiceLevel,
    bool? reduceMotion,
  }) =>
      KniffexMotion(
        juiceLevel: juiceLevel ?? this.juiceLevel,
        reduceMotion: reduceMotion ?? this.reduceMotion,
      );

  @override
  KniffexMotion lerp(ThemeExtension<KniffexMotion>? other, double t) {
    if (other is! KniffexMotion) return this;
    return t < 0.5 ? this : other;
  }
}

/// Factory für MaterialApp.theme – direkt anschlussfähig an Issue #11.
ThemeData buildKniffexThemeData({
  required KniffexTableTheme tableTheme,
  KniffexDiceSkin? diceSkin,
  KniffexJuiceLevel juiceLevel = KniffexJuiceLevel.voll,
  bool reduceMotion = false,
  bool largeNumbers = false,
  bool leftHanded = false,
}) {
  final colors = KniffexColors.fromPreset(tableTheme);
  final resolvedSkin = diceSkin ?? KniffexDiceTheme.defaultSkinFor(tableTheme);
  final dice = KniffexDiceTheme.fromSkin(resolvedSkin);
  final metrics = KniffexMetrics.standard(
    largeNumbers: largeNumbers,
    leftHanded: leftHanded,
  );
  final motion = KniffexMotion(
    juiceLevel: reduceMotion ? KniffexJuiceLevel.aus : juiceLevel,
    reduceMotion: reduceMotion,
  );

  final scheme = ColorScheme(
    brightness: colors.brightness,
    primary: colors.accentPrimary,
    onPrimary: colors.onAccentPrimary,
    secondary: colors.held,
    onSecondary: colors.onHeld,
    error: colors.accentDanger,
    onError: colors.onAccentPrimary,
    surface: colors.surface,
    onSurface: colors.ink,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: colors.brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.background,
    fontFamily: 'Inter',
    splashFactory: NoSplash.splashFactory, // Kein runder Material-Ripple auf Pixel-Buttons
    highlightColor: Colors.transparent,
    extensions: <ThemeExtension<dynamic>>[colors, dice, metrics, motion],
  );
}

/// Praktische BuildContext-Shortcuts für alle Widgets.
extension KniffexThemeContext on BuildContext {
  KniffexColors get kxColors => Theme.of(this).extension<KniffexColors>()!;
  KniffexDiceTheme get kxDice => Theme.of(this).extension<KniffexDiceTheme>()!;
  KniffexMetrics get kxMetrics => Theme.of(this).extension<KniffexMetrics>()!;
  KniffexMotion get kxMotion => Theme.of(this).extension<KniffexMotion>()!;
}
```

### Integrations-Hinweise für Issue #11
1. **`NoSplash.splashFactory`:** Verhindert weiche Material-Ripples auf Pixel-Buttons; stattdessen steuert ein wiederverwendbares `KerbeButton`-Widget den physischen 3-px-Press-State.
2. **Automatische Reduce-Motion-Kopplung:** In `MaterialApp.builder` oder dem obersten Provider `MediaQuery.disableAnimationsOf(context)` mit der Nutzer-Einstellung verodern und an `buildKniffexThemeData(reduceMotion: ...)` übergeben.
3. **Shader-Anbindung:** `FeltBackground` liest `context.kxColors.shaderColA/B/C` direkt als Uniforms für `felt_swirl.frag` – ein Theme-Wechsel färbt den Hintergrund-Shader ohne zusätzlichen Code um.
4. **Widget-Previews:** Mit `flutter/agent-plugins` lassen sich alle 5 `KniffexTableTheme`-Presets und 4 `KniffexDiceSkin`-Presets nebeneinander in `previews.dart` prüfen.
