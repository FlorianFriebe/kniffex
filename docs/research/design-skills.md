# Design-Skills, Game-Feel, Pixel-Paletten & Typografie (Recherche)

Recherche zu Issue #10 (Teil von Epic #1). Stand: 2026-12-18.
**Hinweis:** Es wurde nichts installiert – dieses Dokument liefert nur evaluierte Empfehlungen, Quellen und Einbindungsvorschläge.

---

## 1. Kurzfassung: Top-Empfehlungen für Kniffex

| Bereich | Empfehlung | Warum |
|---|---|---|
| **Design-Kritik & Anti-Slop** | **`pbakaus/impeccable`** (Apache-2.0) | Stärkstes Vokabular zum gezielten Nachschärfen (`/impeccable bolder`, `critique`, `audit`) – verhindert blasse, generische UIs. |
| **Motion-Disziplin** | **`emilkowalski/skills`** (MIT) | Präzise Regeln für Timing (< 300 ms für UI), Compositor-Performance und Motion-Review – direkt auf Pixel-`steps()` übertragbar. |
| **Projekt-eigener Taste-Skill** | **Eigener `kniffex-design`-Skill** in `.agents/skills/` + `.claude/skills/` | Kodiert unser konkretes Design-System (`docs/design/design-system.md`), Marken-Leitplanken und Pixel-Regeln für **alle** Agenten (Claude, Codex, Antigravity). |
| **Pixel-VFX & Sprites** | **`patch-gg/pixelfx`** (MIT) & **`MingfengHong/pixel-art-studio`** (MIT) | Optional als Inspirations-/Generator-Basis für Pixel-Konfetti, Funken, 16-px-Icons und Würfel-Skins. |
| **Flutter-Preview/Test** | **`flutter/agent-plugins`** (BSD-3-Clause) | Offizielle Flutter-Skills für Widget-Previews (`previews.dart`) und Widget-Tests – perfekt, um Themes & Komponenten in Issue #11 visuell abzusichern. |

---

## 2. Das Agent-Skills-Ökosystem (`SKILL.md` in Claude Code, Codex & Antigravity)

Alle großen Coding-Agenten im Kniffex-Setup nutzen inzwischen denselben offenen **Agent-Skills-Standard** ([agentskills.io](https://agentskills.io) / [agentskills/agentskills](https://github.com/agentskills/agentskills)): Ein Ordner pro Skill mit einer `SKILL.md` (YAML-Frontmatter `name` + `description` + Markdown-Instruktionen) und optionalen `scripts/`, `references/` und `assets/`. Durch *Progressive Disclosure* werden zunächst nur Name und Beschreibung geladen; der volle Inhalt wird erst bei Bedarf aktiviert.

### Ablageorte je Agent-Umgebung

| Umgebung | Projekt-Pfad (im Repo) | Globaler Pfad | Besonderheit |
|---|---|---|---|
| **Claude Code** | `.claude/skills/<name>/SKILL.md` | `~/.claude/skills/` | Im Repo bereits vorhanden (`grill-me`, `grilling`). |
| **Antigravity** | `.agents/skills/<name>/SKILL.md` (auch `.agent/skills/`) | `~/.gemini/config/` | Unterstützt zusätzlich `GEMINI.md`/`AGENTS.md` und `.agents/rules/*.md`. |
| **Gemini CLI** | `.gemini/skills/<name>/SKILL.md` oder Alias `.agents/skills/` | `~/.gemini/skills/` bzw. `~/.agents/skills/` | Verwaltet per `/skills list` & `/skills reload`. |
| **Codex / Cursor** | `.agents/skills/<name>/SKILL.md` | `~/.agents/skills/` | Teilt sich den universellen `.agents/skills/`-Standard. |

**Praxis-Hinweis für Kniffex:** Da im Projekt mehrere Agenten (Claude, Codex, Antigravity) zusammenarbeiten, empfiehlt sich `.agents/skills/` als kanonischer Ort und (per CLI `npx skills add` oder dünnem Verweis) eine Spiegelung in `.claude/skills/`, damit jeder Agent exakt dieselben Design-Regeln anwendet.

---

## 3. Evaluierte Design- & Game-UI-Skills

### 3.1 Übersichtstabelle

| Skill / Repo | Quelle-URL | Lizenz | Schwerpunkt | Empfehlung |
|---|---|---|---|---|
| **Anthropic `frontend-design`** | https://github.com/anthropics/skills/tree/main/skills/frontend-design | Apache-2.0 | Distinctives UI-Design, Anti-Generic-Workflow (Plan → Build → Critique) | **Ja** (als Basis-Referenz) |
| **Impeccable (`pbakaus/impeccable`)** | https://github.com/pbakaus/impeccable | Apache-2.0 | Design-Vokabular (`bolder`, `colorize`, `critique`, `audit`), Anti-Slop-Regeln | **Ja** (Priorität 1) |
| **Emil Kowalski Motion Skills** | https://github.com/emilkowalski/skills | MIT | Animation-Craft (`animate`, `review-animations`, `improve-animations`) | **Ja** (Priorität 2) |
| **PixelFX (`patch-gg/pixelfx`)** | https://github.com/patch-gg/pixelfx | MIT | 200+ prozedurale Pixel-Art-VFX (Funken, Treffer, UI-Feedback) als Code | **Ja (bedingt)** – für Partikel/Konfetti |
| **Pixel Art Studio (`MingfengHong/pixel-art-studio`)** | https://github.com/MingfengHong/pixel-art-studio | MIT (Referenz-Assets teils CC0) | Pixel-Art-Workflow (Silhouetten, Paletten, Game-UI-Kits, Sprites) | **Ja (bedingt)** – für Icons/Würfel-Skins |
| **Flutter Agent Plugins (`flutter/agent-plugins`)** | https://github.com/flutter/agent-plugins | BSD-3-Clause | Offizielle Flutter-Skills (`flutter-add-widget-preview`, `flutter-add-widget-test`) | **Ja** – für Flutter-QA in #11 |
| **UI UX Pro Max (`nextlevelbuilder/ui-ux-pro-max-skill`)** | https://github.com/nextlevelbuilder/ui-ux-pro-max-skill | MIT | Riesige lokale Design-Datenbank (~80 Stile, ~190 Paletten, inkl. Flutter) | **Nein** (zu generisch/SaaS-lastig) |
| **Taste Skill (`Leonxlnx/taste-skill`)** | https://github.com/Leonxlnx/taste-skill | MIT | Web-Marketing-Ästhetik (`design-taste-frontend`) + Browser-Viewport-Check | **Nein** (auf Web/Landingpages fixiert) |
| **Vercel `web-design-guidelines`** | https://github.com/vercel-labs/agent-skills | MIT | Web-Interface-Audit (HTML/CSS/A11y/Performance) | **Nein** (rein Web-spezifisch) |
| **Agentic Awesome Skills (`sickn33/agentic-awesome-skills`)** | https://github.com/sickn33/agentic-awesome-skills | MIT (Code) / CC BY 4.0 (Texte) / Drittlizenzen | Sammel-Katalog (ehem. *Antigravity Awesome Skills*) für Claude, Gemini, Codex | **Nein** (nur Katalog, gemischte Qualität/Lizenzen) |

### 3.2 Detailbewertung der einzelnen Skills

#### 1. Anthropic `frontend-design`
- **Quelle:** https://github.com/anthropics/skills/tree/main/skills/frontend-design
- **Lizenz:** Apache-2.0 (`LICENSE.txt` im Skill-Ordner)
- **Was er bringt:** Zwingt Agenten, vor dem Coden eine bewusste ästhetische Richtung (Farbdominanz, Typografie, Rhythmus, unerwartete Details) festzulegen und generische KI-Standard-Layouts zu vermeiden. Arbeitet im Zyklus *Plan → Review → Build → Critique*.
- **Empfehlung: Ja (als Basis/Inspiration).** Sehr kompakt, hohe Treffsicherheit bei der Vermeidung von „faden“ Oberflächen. Da er primär Web-Beispiele nutzt, sollten seine Prinzipien in unseren Flutter-/Pixel-Kontext übersetzt oder mit `impeccable` kombiniert werden.

#### 2. Impeccable (`pbakaus/impeccable`)
- **Quelle:** https://github.com/pbakaus/impeccable
- **Lizenz:** Apache-2.0
- **Was er bringt:** Entwickelt von Paul Bakaus speziell für Claude Code, Gemini CLI, Codex und Cursor. Liefert ein präzises Steuerungs-Vokabular (`bolder`, `quieter`, `colorize`, `delight`, `polish`), eine UX-Heuristik-Bewertung (`critique`) sowie ein priorisiertes Audit (P0–P3) für Kontrast, Hierarchie und Responsivität.
- **Empfehlung: Ja (höchste Priorität für „mehr Taste“).** Genau das Werkzeug gegen „wirkt noch ein bisschen fad“: Statt vagem „mach es schöner“ erlaubt `critique` + `bolder`/`delight` gezielte Iterationen an jedem Kniffex-Screen.

#### 3. Emil Kowalski Motion Skills (`emilkowalski/skills`)
- **Quelle:** https://github.com/emilkowalski/skills (begleitend zu https://animations.dev)
- **Lizenz:** MIT
- **Was er bringt:** Enthält Sub-Skills wie `animate`, `review-animations`, `improve-animations` und `animation-vocabulary`. Vermittelt rigorose Motion-Disziplin: schnelle, knackige Interaktionen (< 300 ms), klare Hierarchie (nicht alles gleichzeitig animieren), GPU-freundliche Transformationen und harte Code-Reviews gegen träge oder überladene Effekte.
- **Empfehlung: Ja.** Auch wenn die Beispiele aus dem Web kommen, sind die Timing- und Zurückhaltungsregeln 1:1 auf Flutter (`AnimationController`, `Transform`, `RepaintBoundary`) übertragbar – und verhindern, dass „Juice“ den Punkteblock unruhig macht.

#### 4. PixelFX (`patch-gg/pixelfx`)
- **Quelle:** https://github.com/patch-gg/pixelfx
- **Lizenz:** MIT
- **Was er bringt:** Über 200 prozedurale Pixel-Art-Effekte (Funken, Explosionen, UI-Treffer, Konfetti-ähnliche Bursts) als kleine Code-Bausteine inklusive eigenem Claude-Code-Skill zum Erzeugen und Verfeinern neuer Pixel-Effekte.
- **Empfehlung: Ja (bedingt / selektiv).** Nicht blind komplett importieren, aber als Skill/Referenz hervorragend geeignet, um eigene, deterministische Pixel-Partikel (Bonus-63-Funken, Fünferpasch-Konfetti, Würfel-Staub) in Flutter-`CustomPainter` zu portieren – komplett ohne Fremd-Spritesheets.

#### 5. Pixel Art Studio (`MingfengHong/pixel-art-studio`)
- **Quelle:** https://github.com/MingfengHong/pixel-art-studio
- **Lizenz:** MIT (Code & Doku; enthaltene Kenney-Referenzen unter CC0)
- **Was er bringt:** Strukturiert den Prozess für Pixel-Art-Assets (Silhouetten, striktes Pixelraster, begrenzte Paletten, Vermeidung von *Jaggies*, *Double Pixels* und isolierten Pixeln) sowie konsistente Game-UI-Elemente.
- **Empfehlung: Ja (bedingt).** Sinnvoll, wenn wir eigene 16×16-Icons, 24×24-Würfel-Skins und Spieler-Embleme per Code (SVG/PNG-Generator) erzeugen und automatisiert auf Pixel-Art-Fehler prüfen wollen.

#### 6. Flutter Agent Plugins (`flutter/agent-plugins`)
- **Quelle:** https://github.com/flutter/agent-plugins
- **Lizenz:** BSD-3-Clause
- **Was er bringt:** Offizielle Skills des Flutter-Teams im Agent-Skills-Standard, u. a. `flutter-add-widget-preview`, `flutter-add-widget-test` und `flutter-add-integration-test`.
- **Empfehlung: Ja.** Kein reiner Design-Skill, aber enorm wertvoll für die Zusammenarbeit zwischen #10 und #11: Damit lassen sich alle 5 Themes, 4 Würfel-Skins und Kerbe-Rahmen direkt als interaktive Widget-Previews und Golden-/Widget-Tests verifizieren.

#### 7. UI UX Pro Max (`nextlevelbuilder/ui-ux-pro-max-skill`)
- **Quelle:** https://github.com/nextlevelbuilder/ui-ux-pro-max-skill
- **Lizenz:** MIT
- **Was er bringt:** Durchsuchbare Datenbank aus ~80 UI-Stilen, ~190 Paletten, ~70 Font-Pairings und Regeln für ~22 Stacks (inkl. Flutter) mit Python-Suchskripten.
- **Empfehlung: Nein.** Die Datenbank optimiert auf klassische Business-/SaaS-/E-Commerce-Apps (Bento, Glassmorphism, Fintech). Für eine eigenständige Pixel-/Spieltisch-App zieht sie Agenten eher zurück in generische App-Muster und bringt unnötige Python-Skript-Last ins Repo.

#### 8. Taste Skill (`Leonxlnx/taste-skill`)
- **Quelle:** https://github.com/Leonxlnx/taste-skill (https://tasteskill.dev)
- **Lizenz:** MIT
- **Was er bringt:** Anti-Slop-Leitlinien (`design-taste-frontend`) mit starkem Fokus auf Web-Landingpages und automatisierte Chrome/Edge-Viewport-Checks.
- **Empfehlung: Nein.** Erfordert Node 22 + lokalen Browser-Check und zielt klar auf Web-Sites statt Mobile-Game-UI in Flutter. Die nützlichen Anti-Slop-Ideen sind in `impeccable` deutlich besser und plattformneutraler gelöst.

#### 9. Vercel `web-design-guidelines` (`vercel-labs/agent-skills`)
- **Quelle:** https://github.com/vercel-labs/agent-skills
- **Lizenz:** MIT
- **Was er bringt:** Prüfliste für Web-Interfaces (HTML-Semantik, CSS-Performance, Fokus-Ringe, Typografie).
- **Empfehlung: Nein.** Rein auf Browser/Web-Standards zugeschnitten; für Flutter-Widgets liefert es zu viele unpassende Regeln.

#### 10. Agentic Awesome Skills (`sickn33/agentic-awesome-skills`)
- **Quelle:** https://github.com/sickn33/agentic-awesome-skills (ehemals `antigravity-awesome-skills`)
- **Lizenz:** MIT (Code), CC BY 4.0 (eigene Texte), individuelle Drittlizenzen für importierte Skills
- **Was er bringt:** Großer Community-Katalog mit hunderten `SKILL.md`-Playbooks für Claude Code, Antigravity, Gemini CLI und Codex.
- **Empfehlung: Nein (als Gesamtinstallation).** Als Nachschlagewerk interessant, aber als Paket zu groß, heterogen und lizenzrechtlich uneinheitlich. Einzelne Skills lieber direkt aus der Originalquelle prüfen.

#### 11. Eigener Projekt-Skill: `kniffex-design` (Dringende Empfehlung!)
- **Geplanter Ort:** `.agents/skills/kniffex-design/SKILL.md` (und Spiegel/Link in `.claude/skills/kniffex-design/SKILL.md`)
- **Lizenz:** Projekt-eigen
- **Was er bringt:** Ein schlanker (~150 Zeilen) Skill, der direkt auf `docs/design/design-system.md` verweist und vor jedem UI-PR prüft:
  1. Werden ausschließlich `KniffexColors`/`KniffexMetrics`/`KniffexMotion`-Tokens verwendet (keine Hardcoded-Hexwerte)?
  2. Hält jedes Element das 4/8-px-Raster, harte Pixel-Extrusion und `FilterQuality.none` ein?
  3. Bestehen alle Text-Kombinationen WCAG AA in **allen 5 Themes**?
  4. Bleibt der Punkteblock ruhig, während Juice im Tray/bei Meilensteinen stattfindet?
  5. Sind Marken-Leitplanken eingehalten (kein Balatro-Swirl/m6x11, kein Wort „Kniffel“)?

---

## 4. Bewährte Methoden für Game-Feel & „Juice“

Zwei Klassiker der Indie-Game-Entwicklung bilden das theoretische Fundament für spürbare Qualität („Taste in Bewegung“):

### 4.1 „Juice It or Lose It“ (Martin Jonasson & Petri Purho, GDC Europe 2012)
- **Quelle:** Talk „Juice it or lose it“ (GDC Europe 2012; Zusammenfassung z. B. über Game Developer / YouTube).
- **Kernprinzipien:**
  1. **Schichtweises Feedback (Layering):** Ein einzelner Effekt wirkt oft dünn; erst die gezielte Kombination aus *Bewegung + Squash & Stretch + kurzem Hit-Flash + Partikel + Sound + Haptik* erzeugt haptisches Gewicht.
  2. **Reaktive Umgebung:** Wenn ein Würfel landet oder ein Wert eingetragen wird, dürfen benachbarte Elemente (z. B. die Summenzeile oder der Bonus-Fortschritt) minimal mit-reagieren – wie ein echter Tisch, der kurz vibriert.
  3. **Regel der Substanz:** Juice ersetzt kein gutes Kernspiel. Bei Kniffex ist der übersichtliche Punkteblock das Fundament; Juice darf die Ablesbarkeit niemals verzögern.

### 4.2 „The Art of Screenshake“ (Jan Willem Nijman / Vlambeer, INDIGO 2013)
- **Quelle:** Talk „The Art of Screenshake“ (INDIGO 2013; https://jwaaaap.com).
- **Kernprinzipien:**
  1. **Bedeutung statt Dauerfeuer:** Nur Momente mit echtem Gewicht bekommen starke Effekte (Fünferpasch, Bonus 63, Streichen-Warnung). Normale Klicks bleiben kurz und trocken.
  2. **Gerichteter Shake + schneller Decay:** Statt zufälligem Zittern bewegt sich der Impuls in eine klare Richtung (z. B. horizontaler „Nein“-Shake beim Streichen; kurzer vertikaler Aufprall-Impuls beim Fünferpasch) und klingt in 2–4 diskreten Pixel-Schritten ab.
  3. **Hit-Pause (Freeze-Frame):** Eine winzige Pause von 40–60 ms direkt vor dem Konfetti-/Score-Burst eines Fünferpaschs verleiht dem Moment gewaltigen Nachdruck – ein typischer Trick aus Arcade- und Roguelike-Spielen.

### 4.3 Übertragung auf Kniffex (Taktiles Kartenspiel-Prinzip)
- **Karten-/Tisch-Haptik:** Buttons drücken sich physisch in ihre harte Extrusion hinein (`translateY(+3 px)`, Schatten schrumpft von 5/7 px auf 2 px).
- **Antizipation & Follow-Through:** Ein gehaltener Würfel springt kurz über sein Ziel hinaus (`scale 1.08 → 1.04`, `translateY -6 px`) und rastet mit einem klaren Klick ein.
- **Gestufte Bewegung:** Wo Web-Apps weiche `easeInOut`-Kurven nehmen, nutzt Kniffex diskrete Stufen (`steps(4)` bis `steps(10)` bzw. `SteppedCurve` in Flutter) – so fühlen sich Bewegung und Pixel-Optik aus einem Guss an.

---

## 5. Pixel-Art-Paletten & Farbtheorie (Lospec & Lizenzen)

### 5.1 Rechtliche Einordnung von Farbpaletten
Reine Farbkombinationen / Hex-Listen erreichen in der Regel nicht die urheberrechtliche Schöpfungshöhe und sind frei verwendbar. Gleichwohl ist es im Pixel-Art-Ökosystem (Lospec) gute Praxis, den Ersteller in den Credits zu nennen, falls eine Palette unverändert übernommen wird. **Für Kniffex** nutzen wir Lospec-Paletten als **Lern- und Harmonie-Referenz**, bauen aber eigene, WCAG-geprüfte Rollen-Paletten, um gleichzeitig Barrierefreiheit (AA/AAA) und maximale Eigenständigkeit (kein fremdes Trade Dress) zu garantieren.

### 5.2 Relevante Lospec-Referenzpaletten

| Palette | Ersteller | Farben | Quelle-URL | Lizenz / Nutzung | Was wir daraus für Kniffex lernen |
|---|---|---|---|---|---|
| **Sweetie 16** | GrafxKid | 16 | https://lospec.com/palette-list/sweetie-16 | Frei für privat & kommerziell (Credit üblich) | Exzellentes Hue-Shifting zwischen warmem Creme, tiefem Marineblau und sattem Gold – eng verwandt mit unserem Basis-Theme *Papier*. |
| **ENDESGA 32** | ENDESGA | 32 | https://lospec.com/palette-list/endesga-32 | Frei für privat & kommerziell (Credit üblich) | Meisterhafte Holz-, Filz- und Messing-Rampen; Referenz für unser *Wirtshaus-Holz*- und *Filz-Grün*-Theme. |
| **Resurrect 64** | Kerrie Lake | 64 | https://lospec.com/palette-list/resurrect-64 | Ausdrücklich frei für privat & kommerziell (Credit üblich) | Sehr ausgewogene dunkle Hintergründe mit leuchtenden, aber nicht beißenden Akzenten; Referenz für *Nacht-Neon*. |
| **Apollo** | AdamCYounis | 47 | https://lospec.com/palette-list/apollo | Frei für privat & kommerziell (Credit üblich) | Tiefe, atmosphärische Schattenrampen (Grün/Blau-Shift) für dunkle Spieltische ohne flaches Grau. |
| **SLSO8** | SoloSalsero | 8 | https://lospec.com/palette-list/slso8 | Frei für privat & kommerziell (Credit üblich) | Beweist, wie wenig Farben (Warm-Gelb + Tief-Indigo) eine unverwechselbare Markenwirkung erzeugen. |
| **Oil 6** | GrafxKid | 6 | https://lospec.com/palette-list/oil-6 | Frei für privat & kommerziell (Credit üblich) | Vorbild für stimmige 4–6-Ton-Rampen einzelner Würfel-Skins und Badges. |

### 5.3 Farbtheorie für Pixel-UIs: Value Ramps & Hue Shifting
Nach den etablierten Pixel-Art-Lehren von **Saint11 / Pedro Medeiros** (https://saint11.art) und **Slynyrd** (https://www.slynyrd.com):
1. **Kein lineares Abdunkeln mit Schwarz/Grau:** Wer eine Farbe nur dunkler zieht, erzeugt „schlammige“ Schatten und kalkige Highlights (einer der Gründe, warum flache UIs fad wirken).
2. **Hue Shifting („Warmes Licht, kühler Schatten“):**
   - **Highlights / Fasen oben:** Farbton leicht Richtung Warm/Gelb verschieben, Sättigung moderat senken.
   - **Schatten / Extrusion unten:** Farbton Richtung Kühl/Indigo-Violett (oder tiefes Waldgrün/Espresso je Theme) verschieben und Sättigung leicht **erhöhen**.
3. **Klare Helligkeitssprünge (Value Separation):** Zwischen Tisch (`background`), Karte (`surface`), aktivem Feld (`activeFill`) und Tinte (`ink`) liegen klare Luminanz-Abstände, sodass die UI selbst in Graustufen sofort lesbar bleibt.

---

## 6. Typografie für Pixel-UIs

Aufbauend auf den bereits geprüften Fonts aus [docs/research/visual-assets.md](../research/visual-assets.md) (alle SIL OFL 1.1, vollständige Umlaute `ä ö ü ß Ä Ö Ü` verifiziert):

- **Bewährte Kombination beibehalten & schärfen:**
  - **Jersey 25** (OFL 1.1): Logo, Sieger-Banner, große Podiums-Ränge.
  - **Jersey 15** (OFL 1.1): Punktzahlen im Block, Screen-Überschriften, große CTA-Labels (`WÜRFELN`, `NEUE RUNDE`), Raum-Codes.
  - **Jersey 10** (OFL 1.1): Optional für einen „Retro-Schrift“-Modus oder kompakte Badges/Chips, wo 15 px zu groß sind.
  - **Inter** (OFL 1.1, `500` & `700`): Kleine Kategorie-Labels im Punkteblock (12 px), Hilfetexte, Einstellungen – garantiert stressfreie Lesbarkeit auch bei langen deutschen Begriffen wie *Kleine Straße* oder *Automatisch nächster Spieler*.
- **Technische Pixel-Typo-Regeln (für Flutter):**
  1. **Kein Faux-Bold / Faux-Italic** auf Pixel-Fonts (zerstört die Kanten).
  2. **Tabellarische Ziffern** (`fontFeatures: [FontFeature.tabularFigures()]`) für alle Punktzahlen und Spalten, damit Zahlen beim Hochzählen nicht horizontal springen.
  3. **DPR-Rasterung (Snap-Regel):** Für maximale Schärfe `fontSize` an ganzzahligen Pixel-Vielfachen orientieren (`em_px * n / devicePixelRatio`, siehe `visual-assets.md` Abschn. 2.2).
  4. **Harte Extrusion statt Blur-Schatten:** Display-Titel (z. B. `KNIFFEX`, `BEN GEWINNT`) nutzen gestapelte 1–2 px harte Offsets + klare Kontur, niemals `blurRadius > 0`.

---

## 7. Konkreter Einbindungs-Vorschlag (nächster Schritt nach Freigabe)

Nichts davon wurde bisher installiert. Sobald der Product Owner zustimmt, empfiehlt sich folgende minimalistische, wartbare Ausstattung:

1. **Eigener Skill `.agents/skills/kniffex-design/SKILL.md`** (+ Kopie/Link in `.claude/skills/kniffex-design/SKILL.md`), der `docs/design/design-system.md` operationalisiert.
2. **Extern dazunehmen (maximal 3 schlanke Skills, alle MIT/Apache-2.0/BSD-3):**
   - `pbakaus/impeccable` (Design-Critique & Taste-Steuerung)
   - `emilkowalski/skills` (Motion-Review & Timing-Disziplin)
   - `flutter/agent-plugins` (Widget-Previews & Widget-Tests für die Flutter-Umsetzung in #11)
3. **Optional nur bei Bedarf (Asset-Sprint):** `patch-gg/pixelfx` und `MingfengHong/pixel-art-studio` für prozedurale Partikel und Icon-/Würfel-Sprite-Generatoren.

---

## Quellen

- Agent Skills Standard: https://agentskills.io · https://github.com/agentskills/agentskills · https://geminicli.com
- Skills:
  - https://github.com/anthropics/skills/tree/main/skills/frontend-design
  - https://github.com/pbakaus/impeccable
  - https://github.com/emilkowalski/skills
  - https://github.com/patch-gg/pixelfx
  - https://github.com/MingfengHong/pixel-art-studio
  - https://github.com/flutter/agent-plugins
  - https://github.com/nextlevelbuilder/ui-ux-pro-max-skill
  - https://github.com/Leonxlnx/taste-skill
  - https://github.com/vercel-labs/agent-skills
  - https://github.com/sickn33/agentic-awesome-skills
- Game-Feel / Juice:
  - Martin Jonasson & Petri Purho: *Juice It or Lose It* (GDC Europe 2012)
  - Jan Willem Nijman: *The Art of Screenshake* (INDIGO 2013, https://jwaaaap.com)
- Pixel-Art-Paletten & Farbtheorie:
  - https://lospec.com/palette-list/sweetie-16
  - https://lospec.com/palette-list/endesga-32
  - https://lospec.com/palette-list/resurrect-64
  - https://lospec.com/palette-list/apollo
  - https://lospec.com/palette-list/slso8
  - https://lospec.com/palette-list/oil-6
  - https://saint11.art · https://www.slynyrd.com
- Interne Vorarbeit: [visual-assets.md](visual-assets.md)
