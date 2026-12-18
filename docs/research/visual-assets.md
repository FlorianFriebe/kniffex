# Visuelle Assets: Pixel-Fonts, Shader, Haptik, SFX, Lizenzen

Recherche zu Issue #6 (Teil von Epic #1). Stand: 2026-12-18. Nur Recherche, kein App-Code.

**Verifikationsstatus.** Was ich selbst geprüft habe, ist als *geprüft* markiert (Font-Dateien heruntergeladen und per `fontTools` ausgewertet, OFL.txt/METADATA gelesen, Shader mit `impellerc` aus Flutter 3.41.7 kompiliert). Alles andere stammt aus den verlinkten Seiten; wo eine Seite nicht lesbar war oder nur Sekundärquellen existieren, steht das dabei. **Keine Rechtsberatung.**

---

## 1. Empfehlung (Kurzfassung)

| Thema | Empfehlung |
|---|---|
| **Font** | **Jersey 10** (kompakte UI-Texte, Punktzahlen) + **Jersey 15 / 20 / 25** (Überschriften, große Zahlen). Eine Familie, ein Designer (Sarah Cadigan-Fried), **SIL OFL 1.1**, Umlaute/ß/Ä Ö Ü geprüft, Ziffern auch bei 12–16 px eindeutig. Als Reserve **Pixelify Sans** (OFL, weicher) nur für Fließtext, **nicht** für Zahlen (siehe Tabelle: „5“ wirkt wie „S“). |
| **Nicht** Balatros Font | m6x11 ist nicht unter einer Standardlizenz veröffentlicht (nur „free to use with attribution“ auf itch.io, Einbettung/Weitergabe nicht ausdrücklich geregelt) und ist das wiedererkennbarste Balatro-Merkmal. Siehe 2.3. |
| **Shader** | Zwei kleine Fragment-Shader, **keine Texturen**: `felt_swirl.frag` (prozeduraler Filz-Swirl, gequantelt in 4 Töne) und `crt_overlay.frag` (Scanlines + Vignette + Korn als reines Alpha-Overlay, ohne Sampler). Beide kompilieren auf Skia-SkSL, GLES, GLES3, Metal und Vulkan (geprüft). Drei Qualitätsstufen mit Fallback auf ein statisches PNG + `RadialGradient`. Der Block selbst bleibt unverändert; Effekte liegen dahinter bzw. darüber. |
| **Haptik** | v1: nur Flutters eingebautes `HapticFeedback` (keine Abhängigkeit, auf Android ohne `VIBRATE`-Permission). Ereignis-Mapping siehe 4. Core-Haptics-Muster (z. B. für den Fünfer-Pasch) erst später, über `vibration` oder ein kleines Platform-Plugin. Schalter „Haptik aus“ ist Pflicht. |
| **SFX** | Kenney (CC0: Interface Sounds, Casino Audio) plus selbst erzeugte Sounds mit ChipTone (ausdrücklich CC0). Keine Sonniss-/Pixabay-Dateien, solange nicht nötig. Lizenz-Ledger im Repo führen. |
| **Würfelaugen** | Selbst gezeichnet. 16×16 (Augen 2×2) und 24×24 (Augen 4×4), 4-Ton-Rampe, Raster siehe 5. |
| **Recht** | Stil, Technik und Spielregeln sind frei; Balatros konkrete Ausdrucksformen (Logo, Karten, Font, Musik, Layout-Kombination) nicht. **Zwei Punkte für den Orchestrator:** (a) „Kniffel“ ist als Marke geschützt, die Kategorie „Kniffel“ im Block und jede Erwähnung in Store-Texten vermeiden; (b) der Name **„Kniffex“ ist „Kniffel“ optisch sehr ähnlich** und sollte vor dem Launch im DPMA-/EUIPO-Register geprüft werden. Siehe 7. |

---

## 2. Pixel-/Bitmap-Fonts

### 2.1 Vergleich (alle OFL-Kandidaten selbst geprüft)

Geprüft: TTF aus [github.com/google/fonts/ofl](https://github.com/google/fonts/tree/main/ofl) geladen, `cmap` auf `ä ö ü ß Ä Ö Ü € „ “ « »` getestet (**alle neun Fonts: vollständig vorhanden**), Pixelraster aus den Outline-Koordinaten abgeleitet, OFL.txt und METADATA.pb gelesen.

| Font | Designer | Lizenz | Natives Raster (em / Kapitälchen-Höhe / x-Höhe in Font-Pixeln) | Wo es scharf ist | Lesbarkeit 12–16 px (mein Render, siehe unten) | Link |
|---|---|---|---|---|---|---|
| **Jersey 10** | Sarah Cadigan-Fried | OFL 1.1 | em ≈ 18,7 / 10 / 8 | `fontSize·DPR = 18,67·n` (n ganzzahlig) | **sehr gut**, Ziffern eindeutig, kompakt wie m6x11 | [Google Fonts](https://fonts.google.com/specimen/Jersey+10) · [Quelle](https://github.com/scfried/soft-type-jersey) |
| **Jersey 15** | s. o. | OFL 1.1 | em 27 / 15 / 11 | `27·n` | gut ab ca. 14 px, kräftiger | [Google Fonts](https://fonts.google.com/specimen/Jersey+15) |
| Jersey 20 / 25 | s. o. | OFL 1.1 | em 34 / 20 / 15 bzw. 41 / 25 / 19 | `34·n` / `41·n` | nur Überschriften/Zahlen | [Jersey 20](https://fonts.google.com/specimen/Jersey+20), [Jersey 25](https://fonts.google.com/specimen/Jersey+25) |
| **Pixelify Sans** | Stefie Justprince | OFL 1.1 | **kein striktes Pixelraster** (Kantenabstände abwechselnd ≈80/≈100 von 1000 Units), „Pixel-Look“ als glatte Outlines | beliebige Größe weich, nie pixelgenau | Fließtext gut, **Ziffern schwach:** „5“ ähnelt „S“, „3“/„8“ eng | [Google Fonts](https://fonts.google.com/specimen/Pixelify+Sans) · [Quelle](https://github.com/eifetx/Pixelify-Sans) |
| **Micro 5** | Sarah Cadigan-Fried | OFL 1.1 | em 11 / 5 / 4 | 11, 22, 33 … | 11 px: Umlaut-Punkte kaum lesbar; erst ab 22 komfortabel. Nur Mikrolabels | [Google Fonts](https://fonts.google.com/specimen/Micro+5) |
| **Tiny5** | Stefan Schmidt | OFL 1.1 | em 8 / 5 / 4 (variable Achsen BLED/JITT/ROND/wdth/wght) | 8, 16, 24 … | 16 px ok, 12 px zu dicht; viele Achsen = größere Datei (≈430 kB) | [Google Fonts](https://fonts.google.com/specimen/Tiny5) · [Quelle](https://github.com/Gissio/font_Tiny5) |
| **Silkscreen** | Jason Kottke | OFL 1.1 | em 8 / 5 / 5 (Kleinbuchstaben = Kapitälchen) | 8, 16, 24 … | Nur Versalien-Look, gut für Labels („BONUS“), **nicht** für Fließtext | [Google Fonts](https://fonts.google.com/specimen/Silkscreen) |
| **Press Start 2P** | CodeMan38 | OFL 1.1 (hat *Reserved Font Name*) | em 8 / 7 / 6, monospaced, jedes Zeichen 8×8 | 8, 16, 24 … | sehr breit; 16 px ok für Titel, Zeilen werden lang | [Google Fonts](https://fonts.google.com/specimen/Press+Start+2P) |
| **VT323** | Peter Hull | OFL 1.1 | em ≈ 25 / 14 / 10 (Raster ≈ 40 Units, leicht unregelmäßig) | ≈ 25·n | 16 px gut lesbar, schmal, „Terminal“-Anmutung (passt zum CRT-Schalter) | [Google Fonts](https://fonts.google.com/specimen/VT323) |

Weitere Kandidaten, **nicht** übernommen (Lizenz oder Umlaute nicht verifizierbar):

| Font | Lizenz laut Seite | Warum nicht empfohlen | Quelle |
|---|---|---|---|
| m6x11 / m6x11plus (Daniel Linssen, **Balatro**) | itch.io-Seite: „free to use with attribution“; keine Lizenzdatei, keine Aussage zu kommerzieller Nutzung, Einbettung, Weitergabe; Umlaute/ß nicht belegt | unklare Lizenz; zu große Nähe zu Balatro | [managore.itch.io/m6x11](https://managore.itch.io/m6x11) |
| m5x7 (Linssen) | Seite sagt „attribution appreciated“, Lizenzfeld zeigt aber „CC0 1.0“ (Widerspruch auf derselben Seite); „many accented letters“ | Widerspruch ungeklärt | [managore.itch.io/m5x7](https://managore.itch.io/m5x7) |
| Monogram (datagoblin) | „free and CC0“ | Umlaute/ß auf der Seite nicht belegt (Datei nicht geprüft). Wäre ein CC0-Kandidat, falls geprüft | [datagoblin.itch.io/monogram](https://datagoblin.itch.io/monogram) |
| Pixel Operator (Jayvee Enaguas) | dafont: „Changed licence to CC0 1.0“, 241 Glyphen | Umlaute nicht belegt, Quell-Repo (notabug) 404 | [dafont](https://www.dafont.com/pixel-operator.font) |

**Lizenz OFL 1.1 für kommerzielle Apps (geprüft, Wortlaut aus OFL.txt):** „Permission is hereby granted, free of charge, to any person obtaining a copy of the Font Software, to use, study, copy, merge, **embed**, modify, redistribute, and sell modified and unmodified copies of the Font Software“, mit Bedingungen: (1) Font nicht allein verkaufen, (2) Kopien müssen Copyright-Hinweis und Lizenztext enthalten, auch „bundled … with any software“, (3) veränderte Versionen dürfen den *Reserved Font Name* nicht tragen (Press Start 2P hat einen; bei den Jersey-/Micro-Dateien ist die Klausel nur Standardtext ohne benannten RFN-Eintrag in der Copyright-Zeile). **Konsequenz:** TTF in `assets/fonts/` bündeln, `OFL.txt` mitliefern und in der App unter „Lizenzen“ anzeigen (Flutter: `LicenseRegistry.addLicense`). Kein Subsetting/Umbenennen ohne Prüfung der RFN-Klausel.

Rendering-Notiz: Die Spalte „Lesbarkeit“ beruht auf einem Pillow-Render (Zeichenkette „Würfel ärgern Größe 35 Bonus Über ÄÖÜ ß 0123456789“ bei 12/14/16 px und nativen Größen, 2× vergrößert). Das ist eine Einschätzung am Monitor, **kein Gerätetest**. Vor der Festlegung auf Zielgeräten gegenprüfen.

### 2.2 Pixelgenau rendern in Flutter

Ein Pixel-Font ist nur scharf, wenn **ein Font-Pixel eine ganze Zahl physischer Pixel** ist:

```
fontSize_logisch = em_px * n / devicePixelRatio     (n = 2, 3, 4 …)
```

Beispiel Jersey 10 bei DPR 3: `18,67 · 3 / 3 = 18,67`; Jersey 15 bei DPR 2,625: `27·3/2,625 ≈ 30,9`. Dafür einen kleinen `PixelTextStyle`-Helfer einplanen, `letterSpacing: 0`, keine `FontWeight`-Synthese (Faux-Bold verschmiert Pixelraster). Zeilenhöhe als Vielfaches der Font-Pixel setzen. Bitmap-Sprites (Würfel) mit `FilterQuality.none` und ganzzahligem Skalierungsfaktor zeichnen.

### 2.3 Balatro-Font und warum wir ihn nicht nehmen

- Balatro verwendet **m6x11** von Daniel Linssen (Fonts-In-Use-Eintrag, *Sekundärquelle*: [fontsinuse.com/typefaces/241571/m6x11](https://fontsinuse.com/typefaces/241571/m6x11), [fontsinuse.com/uses/65816/balatro-computer-game](https://fontsinuse.com/uses/65816/balatro-computer-game)). Das „BALATRO“-Logo ist ein eigener Schriftzug (Sekundärquelle, [madegooddesigns.com](https://madegooddesigns.com/?p=10884)).
- **Lizenz unklar:** Auf der Download-Seite steht „free to use with attribution“ ([itch.io](https://managore.itch.io/m6x11)). Es gibt keine Lizenzdatei und keine Aussage zu kommerzieller Nutzung, App-Einbettung oder Weitergabe. Ein itch.io-Kommentar behauptet ein Weitergabeverbot, belegt es aber nicht (nicht verifiziert). Für eine App im Store ist das ein vermeidbares Risiko; OFL-Fonts sind eindeutig.
- **Wiedererkennung:** m6x11 plus die wippende Animation ist ein Kern von Balatros Anmutung. Mit einer eigenen Familie (Jersey) bleibt der Stil „Pixel-Typo“, die Identität ist aber eigenständig.
- **Umlaute:** Für m6x11 nicht belegt; Jersey 10/15/20/25 geprüft vollständig.

---

## 3. Flutter-Fragment-Shader: Filz-Swirl, CRT, Vignette

Grundlagen laut offizieller Doku ([docs.flutter.dev/ui/design/graphics/fragment-shaders](https://docs.flutter.dev/ui/design/graphics/fragment-shaders)):

- Shader als `.frag` unter `flutter: shaders:` in der `pubspec.yaml`; Laden mit `FragmentProgram.fromAsset`, Instanz mit `program.fragmentShader()`, Uniforms mit `getUniformFloat('name').set(…)` bzw. `setFloat(index, …)` (Reihenfolge = Deklaration). Nur `float/vec2/vec3/vec4` und `sampler2D`; keine UBOs/SSBOs, keine Vertex-Shader, keine `uint`/`bool`; Ausgabe `fragColor` in 0..1 **premultiplied**.
- Doku-Hinweis: `FragmentProgram` vorab laden („precache“), `FragmentShader` wiederverwenden und Uniform-Slots einmal nachschlagen statt pro Frame.
- Impeller ist seit 3.27 Standard auf iOS und Android API 29+; ältere Geräte/ohne Vulkan fallen auf den OpenGL-Renderer zurück ([docs.flutter.dev/perf/impeller](https://docs.flutter.dev/perf/impeller)). Impeller kompiliert seine Shader offline zur Build-Zeit. `ImageFilter.shader` (Shader auf bereits gerenderten Inhalt) gibt es **nur mit Impeller** und wirft sonst ([api.flutter.dev](https://api.flutter.dev/flutter/dart-ui/ImageFilter/ImageFilter.shader.html)).
- Zu den *Laufzeitkosten* eigener Shader nennt die Doku keine Zahlen. **Messwerte auf Mittelklasse-Android habe ich nicht**; alle Performance-Angaben unten sind Überlegungen, die per DevTools auf einem Zielgerät (z. B. Pixel 6a / Galaxy A54) bestätigt werden müssen.

### 3.1 Ansatz: zwei getrennte Shader, drei Qualitätsstufen

```
Stack
 ├─ RepaintBoundary → FeltBackground   (felt_swirl.frag, hinter dem Block)
 ├─ Score-Block + UI                    (normale Widgets, ruhig, nicht animiert)
 └─ IgnorePointer → CrtOverlay          (crt_overlay.frag, über allem, nur Alpha)
```

Der Block bleibt das ruhige Hauptobjekt (Q7): Effekte liegen *dahinter* (Filz) bzw. *darüber* als dünner Alpha-Film. Beide Shader nutzen **keinen Sampler**, also kein Auslesen/Kopieren des Block-Inhalts. Das ist der wichtigste Kostenhebel: `BackdropFilter`/`ImageFilter.shader` für Bildschirmverzerrung (Tonnenform, Farbsäume) braucht pro Frame eine Vollbild-Kopie und läuft nur mit Impeller. Das nur als optionale Stufe „Ultra“.

| Stufe | Filz | CRT | Zweck |
|---|---|---|---|
| **0 Aus / Fallback** | statisches vorgerendertes PNG-Tile oder `RadialGradient` + Rauschen-PNG, **keine Shader** | aus (nur `RadialGradient`-Vignette) | Geräte ohne Shader-Support, `FragmentProgram` wirft, Energiesparmodus, Reduce Motion |
| **1 Standard** | Shader in ¼–⅓ Auflösung, 15–20 fps, pausiert im Hintergrund/bei verdecktem Screen | Scanlines + Vignette, statisch (kein Korn) | Vorgabe |
| **2 Voll** | Shader volle Auflösung, 60 fps | Scanlines + Vignette + Korn | Nutzer-Schalter |
| (3 Ultra, optional) | wie 2 | + Tonnenverzerrung via `ImageFilter.shader` (nur Impeller) | später, nur wenn sinnvoll |

### 3.2 Prototyp-Shader (compile-geprüft)

Ich habe beide Dateien mit `impellerc` aus Flutter 3.41.7 für `--sksl --runtime-stage-gles --runtime-stage-gles3 --runtime-stage-metal --runtime-stage-vulkan` kompiliert (Ergebnis: ok, ≈1,2 kB / ≈1,1 kB `.iplr`). **Optisch nicht auf einem Gerät bewertet.** Die Koordinaten aus `FlutterFragCoord()` sind laut Doku lokal zum Zeichenbereich (im Prototyp bestätigen, daher bekommt der CRT-Shader `uDpr`).

`shaders/felt_swirl.frag`: prozedurale Spiralverzerrung, 3 Domain-Warp-Iterationen, in 4 Töne gequantelt (Pixel-Bänder statt weichem Verlauf):

```glsl
#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2  uSize;     // logische px des Zeichenbereichs
uniform float uTime;     // Sekunden (vom Aufrufer bereits verlangsamt)
uniform float uPixel;    // Pixelblock in px (z. B. 3.0); 1.0 = glatt
uniform vec3  uColA;     // dunkler Filz
uniform vec3  uColB;     // mittlerer Filz
uniform vec3  uColC;     // Swirl-Highlight

out vec4 fragColor;

void main() {
  vec2 frag = FlutterFragCoord().xy;
  frag = (floor(frag / uPixel) + 0.5) * uPixel;            // aufs Pixelraster einrasten
  vec2 uv = (frag - 0.5 * uSize) / min(uSize.x, uSize.y);  // zentriert, seitenverhältnis-korrekt

  float t = uTime * 0.12;
  float r = length(uv);
  float a = atan(uv.y, uv.x) + 1.6 * r + t;                // Spiral-Drehung um die Mitte
  vec2 p = vec2(cos(a), sin(a)) * r * 2.2;
  for (int i = 0; i < 3; i++) {
    p += 0.55 * vec2(sin(p.y * 1.7 + t * 1.3), cos(p.x * 1.9 - t));
  }
  float v = 0.5 + 0.5 * sin(p.x * 1.5 + p.y * 1.1);

  v = floor(v * 4.0) / 3.0;                                // 4 Töne
  vec3 col = mix(uColA, uColB, smoothstep(0.0, 0.5, v));
  col = mix(col, uColC, smoothstep(0.66, 1.0, v) * 0.35);

  fragColor = vec4(col, 1.0);
}
```

`shaders/crt_overlay.frag`: Scanlines, Vignette, Korn als schwarzer Alpha-Film (kein Sampler):

```glsl
#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2  uSize;      // logische px
uniform float uDpr;       // devicePixelRatio -> Scanlines in physischen px
uniform float uTime;
uniform float uScan;      // 0..1  (0 = aus)
uniform float uVignette;  // 0..1  (0 = aus)
uniform float uNoise;     // 0..0.1 (0 = aus)

out vec4 fragColor;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 uv = frag / uSize;
  vec2 phys = floor(frag * uDpr);

  float scan = step(1.0, mod(phys.y, 3.0)) * uScan * 0.18;                 // jede 3. Zeile dunkler
  float vig  = smoothstep(0.35, 0.85, length((uv - 0.5) * vec2(1.0, 0.9)))
               * uVignette * 0.65;
  float g = (hash(phys + floor(uTime * 12.0)) - 0.5) * uNoise;             // Korn mit ~12 fps

  float a = clamp(scan + vig, 0.0, 0.85);
  float s = abs(g);
  vec4 speck = (g > 0.0) ? vec4(vec3(s), s) : vec4(0.0, 0.0, 0.0, s);
  fragColor = vec4(0.0, 0.0, 0.0, a) + speck * (1.0 - a);                  // premultiplied
}
```

Nutzung (Skizze, kein App-Code): `CustomPainter` mit `Paint()..shader = shader` über `canvas.drawRect`, Uniform-Slots einmal cachen, `uTime` aus einem `Ticker`. Die Farben (`uColA..C`) sollen **kein** Balatro-Violett/Rot-Swirl sein, sondern gedämpftes Filzgrün (siehe 7).

### 3.3 Performance und Akku (Überlegung, nicht gemessen)

- **Pro-Fragment-Aufwand** des Filz-Shaders: ca. 10 Transcendentale (`atan`, `sin`/`cos` ×≈8) plus ein paar Mixes. Bei 1080×2400 ≈ 2,6 Mio. Fragmenten pro Frame ist das für aktuelle Mittelklasse-GPUs (Mali-G5x/G6x, Adreno 6xx) rechnerisch machbar. **Der eigentliche Kostentreiber ist der Dauer-Vollbild-Redraw**, nicht die ALU: Eine ständig animierte Vollfläche hält GPU und Display-Pipeline wach und kostet Akku.
- **Hebel, nach Wirkung sortiert:**
  1. **Nicht ständig zeichnen:** Frame-Rate drosseln (15–20 fps passt zum Pixel-Look, Bewegung wirkt „gestuft“), bei App-Pause/`TickerMode`-Aus/verdecktem Screen stoppen ([TickerMode](https://api.flutter.dev/flutter/widgets/TickerMode-class.html)), im Leerlauf (z. B. nach 20 s ohne Eingabe) auf ein Standbild einfrieren.
  2. **Niedrige Auflösung:** Mit `uPixel = 3` *sieht* es nach Pixeln aus, spart aber keine Fragmente. Echte Ersparnis nur durch Rendern in ⅓-Auflösung in ein Offscreen-Bild (`PictureRecorder` → `Picture.toImageSync`) und Hochskalieren mit `FilterQuality.none`: ca. 8/9 weniger Fragmente. Muss auf dem Gerät gegen die Kosten von Offscreen-Pass + Blit gemessen werden.
  3. **`RepaintBoundary`** um den Filz-Layer, damit Block-Updates ihn nicht neu zeichnen und umgekehrt ([RepaintBoundary](https://api.flutter.dev/flutter/widgets/RepaintBoundary-class.html)).
  4. **Shader früh laden** (`FragmentProgram` einmal in `main()`/Splash), Instanz und Uniform-Slots wiederverwenden.
  5. **Reduce Motion / Energiesparmodus respektieren:** `MediaQuery.disableAnimations` → Stufe 0; Energiesparmodus-Abfrage über ein Plugin (nicht geprüft, Auswahl später).
- **Abschaltbarkeit:** Einstellungen „Hintergrund: Aus · Standard · Voll“, „CRT: Aus · Leicht · Voll“, „Wackeln: aus“ (Q7). Jeder Effekt hat einen Uniform-Wert 0 *und* einen Pfad, der den Shader gar nicht erst zeichnet. Standard bei Mittelklasse-Geräten: Stufe 1.
- **Fallback bei Fehlern:** `FragmentProgram.fromAsset` in `try/catch`; schlägt es fehl (alter OpenGL-Pfad, Treiberbug), Stufe 0 setzen und dauerhaft merken.
- **Risiken:** (1) Moiré bei Scanlines auf nicht ganzzahligem DPR, daher Zeilen in **physischen** Pixeln (`uDpr`) und Periode 3; bei DPR < 2 Scanlines abschalten. (2) `sin`-Hash-Rauschen ist auf manchen Mali-GPUs nicht stabil, bei Artefakten durch Integer-freies Gradient-Noise ersetzen oder Korn-PNG verwenden. (3) Der Spiral-Warp mit `atan` hat bei `uv = 0` einen Singularpunkt, im Prototyp visuell prüfen.

---

## 4. Haptik

### 4.1 Plattform-Fakten (Quellen gelesen)

- **Flutter `HapticFeedback`** ([api](https://api.flutter.dev/flutter/services/HapticFeedback-class.html)): statische Methoden `lightImpact`, `mediumImpact`, `heavyImpact`, `selectionClick`, `vibrate`, außerdem `successNotification`/`warningNotification`/`errorNotification`. `lightImpact`: iOS `UIImpactFeedbackGenerator` (Light), Android `HapticFeedbackConstants.VIRTUAL_KEY` ([lightImpact](https://api.flutter.dev/flutter/services/HapticFeedback/lightImpact.html)). Für die übrigen Methoden habe ich die Plattformabbildung nicht einzeln geprüft.
- **Android** ([Haptic feedback](https://developer.android.com/develop/ui/views/haptics/haptic-feedback), [Haptics APIs](https://developer.android.com/develop/ui/views/haptics/haptics-apis)): Empfohlen ist `View.performHapticFeedback` mit `HapticFeedbackConstants` (z. B. `CONFIRM`, `REJECT`); **kein** `VIBRATE`-Permission nötig, Fallback automatisch. `VibrationEffect` braucht die Permission. Vordefinierte Effekte ab Android 10; `Composition` bricht komplett ab, wenn eine Primitive fehlt; Amplitude nur mit `hasAmplitudeControl`, sonst An/Aus. Ältere Ein-/Aus-/Waveform-Vibrationen gelten als „buzzy“ und werden nur als letzte Möglichkeit empfohlen.
- **iOS Core Haptics** ([Core Haptics](https://developer.apple.com/documentation/corehaptics.md), [CHHapticDeviceCapability](https://developer.apple.com/documentation/corehaptics/chhapticdevicecapability.md)): Muster aus transienten und kontinuierlichen Events, optional mit Audio; `supportsHaptics` zur Laufzeit abfragen. Verfügbar ab iOS 13. Welche iPhones es unterstützen (iPhone 8 und neuer; iPad nicht), stammt nur aus einem Entwicklerforum/Sekundärquellen, nicht aus Apples Referenz. Daher **zur Laufzeit abfragen, nicht nach Modell entscheiden.**
- **Apple HIG „Playing haptics“** ([Link](https://developer.apple.com/design/human-interface-guidelines/playing-haptics.md)): Systemmuster gemäß Bedeutung nutzen; konsistent einsetzen; Haptik **ergänzt** anderes Feedback; nicht übernutzen; kurze Haptik für diskrete Ereignisse; **Haptik muss abschaltbar sein.**

### 4.2 Pakete (pub.dev, Stand der Seitenabfrage)

| Paket | Lizenz | Was es tut | Hinweis |
|---|---|---|---|
| Flutter `HapticFeedback` (SDK) | BSD-3 (Flutter) | Impact/Selection/Notification, Plattform-Standard | **v1-Wahl**, keine Abhängigkeit |
| [`vibration`](https://pub.dev/packages/vibration) 3.3.0 | BSD (laut Seite) | Dauer, Muster, Amplitude (Android 8+), Sharpness (iOS); iOS „supports … pattern on CoreHaptics devices“, ältere Geräte emuliert mit 500-ms-Pulsen | braucht `VIBRATE`-Permission; Publisher „unverified uploader“ |
| [`haptic_feedback`](https://pub.dev/packages/haptic_feedback) 1.0.0 | BSD-3 | success/warning/error/light/medium/heavy/rigid/soft/selection; iOS über Feedback-Generatoren, **nicht Core Haptics**; Android emuliert mit Konstanten/Composition | verifizierter Publisher; **laut Seite Flutter 3.47+ erforderlich, lokal ist 3.41.7 installiert**, Kompatibilität prüfen |

### 4.3 Mapping Ereignis → Haptik (Vorschlag)

| Ereignis | Haptik | Hinweis |
|---|---|---|
| Würfel antippen (Augenzahl wählen) | `selectionClick` | sehr kurz, mehrmals pro Zug |
| Feld mit Punkten eintragen | `lightImpact` | Bestätigung |
| Streichen (0 Punkte) | `mediumImpact` | spürbar anders als Eintragen |
| Bonus (35) erreicht | `successNotification` | einmal pro Spiel |
| Fünfer-Pasch (50) | `heavyImpact` + später ggf. Core-Haptics-Muster (kurz-kurz-lang) | Ausnahmeereignis |
| Fehleingabe | `errorNotification` / Android `REJECT` | |
| Dauerhaft | globaler Schalter „Haptik“ in Einstellungen, standardmäßig an | HIG: optional |

---

## 5. SFX-Quellen (kommerziell nutzbar)

| Quelle | Lizenz | Kommerziell in App | Attribution | Auflagen / Hinweise | Link |
|---|---|---|---|---|---|
| **Kenney** (Interface Sounds 100 Dateien, UI Audio, **Casino Audio** 50 Dateien mit Tags dice/chip/card) | **CC0** | ja | nein | „Kenney“-Logo nicht separat verwenden | [Support](https://kenney.nl/support), [Interface Sounds](https://kenney.nl/assets/interface-sounds), [Casino Audio](https://kenney.nl/assets/casino-audio) |
| **ChipTone** (SFB Games, selbst erzeugte Sounds) | CC0 „All sounds created using ChipTone are FREE to use for any purpose, commercial or otherwise“ | ja | nein | passt zum Pixel-Look | [itch.io](https://sfbgames.itch.io/chiptone) |
| **Freesound** | pro Datei: CC0 / CC BY / CC BY-NC | CC0 ja; CC BY ja mit Nennung; **CC BY-NC nein** | bei CC BY ja | nur CC0 filtern; CC BY braucht Credit-Seite | [FAQ](https://freesound.org/help/faq/#licenses), [CC0](https://creativecommons.org/publicdomain/zero/1.0/), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| **Pixabay Sound Effects** | Pixabay Content License (CC0 nur für vor 9.1.2019 veröffentlicht) | ja | nein | kein Weiterverkauf/Verteilen als Einzeldatei („Standalone“), kein Data-Mining/ML | [Summary](https://pixabay.com/service/license-summary/), [Terms](https://pixabay.com/service/terms/) |
| **Sonniss GDC Bundle** | Sonniss-Lizenz v2.0 | ja, ausdrücklich auch mobile Apps | nein | Rohdateien nicht weitergeben; unklar, ob das Mitliefern der Dateien in der App als „supplying“ zählt. Daher **nicht empfohlen** ohne Rückfrage | [Lizenz](https://sonniss.com/gdc-bundle-license/), [FAQ](https://sonniss.com/gameaudiogdc) |
| **jsfxr / Bfxr** (Generatoren) | Code: UNLICENSE bzw. MIT; **keine ausdrückliche Aussage zu erzeugten Sounds** | vermutlich ja, nicht belegt | n/a | lieber ChipTone (explizit CC0) | [sfxr.me](https://sfxr.me/), [bfxr2](https://github.com/increpare/bfxr2) |
| **OpenGameArt** | pro Asset (CC0, CC BY, GPL …) | nur CC0/CC BY | je Asset | Seite war nicht abrufbar (HTTP 403), Lizenz-FAQ **nicht verifiziert**; GPL/CC BY-SA meiden | [opengameart.org](https://opengameart.org/) |

**Empfehlung:** Würfelklacken, Chips, Menü-Klicks aus Kenney Casino Audio/Interface Sounds; Eigencharakter (Retro-Pieps, Jingle für 50 Punkte) selbst mit ChipTone. Eine Datei `assets/audio/LICENSES.md` pflegen (Quelle, Lizenz, Datum, URL). Kein Material mit KI-Training-Ausschluss unbedacht mischen (Sonniss/Pixabay verbieten ML-Nutzung; irrelevant für uns, aber im Ledger vermerken).

---

## 6. Würfelaugen als Pixel-Art (Vorschlag)

Selbst gezeichnet, Würfelform ohne Anlehnung an Kniffel-Produkte (kein Becher, keine Schmidt-/Hasbro-Würfelfarbe: **nicht rot/weiß-Standard**, siehe 7).

### 6.1 Raster 16×16 (kleine Würfel, Augen 2×2)

Außenkontur 1 px, Ecken ausgespart (1 px Radius), Highlight oben/links 1 px, Augen 2×2, Abstand 2 px (Position x/y = 3, 7, 11). Zeichen: `#` Kontur, `:` Highlight, `.` Körper, `O` Auge, Leerzeichen = transparent.

```
 ##############    ##############    ############## 
#::::::::::::::#  #::::::::::::::#  #::::::::::::::#
#:.............#  #:.............#  #:.............#
#:.............#  #:.........OO..#  #:.........OO..#
#:.............#  #:.........OO..#  #:.........OO..#
#:.............#  #:.............#  #:.............#
#:.............#  #:.............#  #:.............#
#:.....OO......#  #:.............#  #:.....OO......#
#:.....OO......#  #:.............#  #:.....OO......#
#:.............#  #:.............#  #:.............#
#:.............#  #:.............#  #:.............#
#:.............#  #:.OO..........#  #:.OO..........#
#:.............#  #:.OO..........#  #:.OO..........#
#:.............#  #:.............#  #:.............#
#:.............#  #:.............#  #:.............#
 ##############    ##############    ############## 

       1                 2                 3        

 ##############    ##############    ############## 
#::::::::::::::#  #::::::::::::::#  #::::::::::::::#
#:.............#  #:.............#  #:.............#
#:.OO......OO..#  #:.OO......OO..#  #:.OO......OO..#
#:.OO......OO..#  #:.OO......OO..#  #:.OO......OO..#
#:.............#  #:.............#  #:.............#
#:.............#  #:.............#  #:.............#
#:.............#  #:.....OO......#  #:.OO......OO..#
#:.............#  #:.....OO......#  #:.OO......OO..#
#:.............#  #:.............#  #:.............#
#:.............#  #:.............#  #:.............#
#:.OO......OO..#  #:.OO......OO..#  #:.OO......OO..#
#:.OO......OO..#  #:.OO......OO..#  #:.OO......OO..#
#:.............#  #:.............#  #:.............#
#:.............#  #:.............#  #:.............#
 ##############    ##############    ############## 

       4                 5                 6        
```

| Augenzahl | Augen-Positionen (x, y) als oben-links-Ecke der Augen |
|---|---|
| 1 | (7,7) |
| 2 | (11,3), (3,11) |
| 3 | (11,3), (7,7), (3,11) |
| 4 | (3,3), (11,3), (3,11), (11,11) |
| 5 | (3,3), (11,3), (7,7), (3,11), (11,11) |
| 6 | (3,3), (11,3), (3,7), (11,7), (3,11), (11,11) |

### 6.2 Raster 24×24 (Haupt-Würfel, Augen 4×4)

Außenkontur 1 px, Eck-Aussparung 2 px, Augen **4×4** (innen 2×2 Highlight-Pixel optional), Rand 3 px, Abstand 3 px: `3 + 4 + 3 + 4 + 3 + 4 + 3 = 24`. Positionen für Spalten und Zeilen: **x, y ∈ {3, 10, 17}**. Belegung der Augen wie in 6.1 (3 → 3, 7 → 10, 11 → 17).

### 6.3 Farben und Zusatzzustände

- **4-Ton-Rampe** pro Würfel: Kontur (dunkel), Körper, Highlight, Auge (dunkel). Würfel-Körper in einer eigenen, nicht-roten/weißen Farbe (z. B. Elfenbein `#E8DCC0`, Kontur `#2B2118`, Auge `#2B2118`).
- Sprite-Sheet 6 Flächen + „leer“ + „gewählt“ (Rahmen/Hebung um 2 px), jeweils pro Größe; PNG, ganzzahlig 2×/3×/4× skalieren, `FilterQuality.none`.
- Wackeln/„Juice“ nur bei Ereignissen und abschaltbar; Würfel-Pop beim Antippen als 2–3 Frames Skalierung 1,0→1,2→1,0 in ganzzahligen Pixelschritten.
- Dateiname z. B. `assets/dice/d24_1.png … d24_6.png`.

---

## 7. Rechtliche Leitplanken

*Keine Rechtsberatung. Sekundärquellen sind als solche markiert.*

### 7.1 Stil (frei) vs. Nachahmung (nicht)

**Grundsatz:** Schutz gilt konkreten Ausdrucksformen und Kennzeichen, nicht Ideen, Techniken oder „Looks“ als Gattung. Urheberrecht schützt nur „persönliche geistige Schöpfungen“ (§ 2 Abs. 2 UrhG, [gesetze-im-internet.de/urhg/__2.html](https://www.gesetze-im-internet.de/urhg/__2.html)); dass Spielregeln und Stilrichtungen darunter nicht fallen, ist gängige Lehre, aus den abgerufenen Quellen aber nicht ausdrücklich belegt. Kennzeichenrechtlich kommen Marke und Ausstattung in Betracht: § 4 Nr. 2 MarkenG (Schutz durch Verkehrsgeltung, [Link](https://www.gesetze-im-internet.de/markeng/__4.html)) und wettbewerbsrechtlicher Nachahmungsschutz § 4 Nr. 3 UWG (Angebot einer Nachahmung mit vermeidbarer Herkunftstäuschung, Rufausbeutung oder unredlich erlangten Kenntnissen, [Link](https://www.gesetze-im-internet.de/uwg_2004/__4.html)). Die US-Parallele „Trade Dress“: Erscheinungsbild eines Produkts, geschützt, wenn es wie eine Marke herkunftshinweisend ist; Produktdesign braucht dafür „secondary meaning“; funktionale Merkmale sind ausgeschlossen (nur Wikipedia, Sekundärquelle: [Trade dress](https://en.wikipedia.org/wiki/Trade_dress); die USPTO-Seite war nicht abrufbar).

| Frei (Stil, Technik, Konvention) | Meiden (Ausdrucksform / Kennzeichen) |
|---|---|
| Pixel-Art als Technik, Pixel-Fonts allgemein | m6x11, Balatro-Schriftzug und -Logo |
| Dunkler Filztisch, Karten-/Chip-Metaphern, Roguelike-Konventionen | Balatros Karten- und Joker-Grafik, Kartenrückseiten, Marken-/Namenswelt („Joker“, „Blind“, „Chips × Mult“ als Anzeigeformat) |
| CRT/Scanlines/Vignette als Effekt | Balatros charakteristischer mehrfarbiger, flüssiger Swirl-Hintergrund in rot/violett/blau |
| Screen-Shake, Score-Popups, „juicy“ Animation allgemein | Dessen genaue Animationsabfolgen, Sound-Effekte, Musik |
| Würfelaugen im Pixelraster | Kniffel-/Yahtzee-Originalwürfel, Becher, Logos, Blockoptik |
| Eigene Farbwelt (gedämpftes Filzgrün, Elfenbein) | Balatros exakte Palette in Kombination mit seinem Layout (Gesamteindruck) |

**Praxistest vor jedem Release:** (1) Könnte ein Screenshot ohne Namen für Balatro gehalten werden? (2) Gibt es ein konkretes Asset (Font, Sprite, Klang, Textzeile), das ich 1:1 kenne? (3) Würde ein durchschnittlicher Nutzer eine Verbindung zu LocalThunk/Playstack vermuten? Bei „ja“: ändern. Balatro ist laut Herstellerseite „a registered trademark of LocalThunk LLC“, Publisher Playstack ([playbalatro.com](https://www.playbalatro.com/)). Eine **Fan-/Content-Policy für Fan-Spiele habe ich nicht gefunden** ([Playstack-AGB](https://www.playstack.com/terms-and-conditions/) regeln Nutzung der Marken nur allgemein: „not permitted to use any of the brands … without our approval“). Das stützt Epic-Entscheidung Q7 („eigene Assets, nichts aus Balatro“).

### 7.2 Kniffel-Marke

- **„Kniffel“ ist eine eingetragene Marke der Schmidt Spiele GmbH** (Aussage einer Anwaltskanzlei: „Inhaber dieser Marke ist die Schmidt Spiele GmbH“, DPMA-Wortmarke; [muensteraner-rechtsanwaelte.de](https://www.muensteraner-rechtsanwaelte.de/aktuelle_faelle/abmahnung-durch-schmidt-spiele-gmbh-und-fortmann-tegethoff-markenrechtsverletzung-kniffel/)). Eine weitere Kanzleiquelle nennt die Unionsmarke CTM 008117988 (aus Suchergebnissen, **nicht gegen DPMA-/EUIPO-Register geprüft**). Das DPMA-Register ließ sich nicht per URL abfragen (die zwei Treffer 293721 und 1068496 gehören zu *anderen* Marken: „Mensch ärgere Dich nicht“ bzw. „Das Schwarze Auge Schmidt Spiele“).
- **Abmahnpraxis:** Schmidt Spiele lässt „regelmäßig“ abmahnen, wenn „Kniffel“ „zur Bewerbung oder zum Verkauf von Spielen“ verwendet wird, auch „als Suchwort, in Produktbeschreibungen oder in Überschriften“. Typische Forderungen: strafbewehrte Unterlassungserklärung, Auskunft, Abmahnkosten aus einem angesetzten Gegenstandswert von 150.000 € (Kanzleiangabe, nicht neutral). Nach den abgerufenen Quellen betrifft das Online-Händler/Anbieter; App-Namen sind dort nicht ausdrücklich genannt.
- **Yahtzee** gehört in den USA Hasbro (laut Fan-Seite [yahtzeemanifesto.com](https://www.yahtzeemanifesto.com/blog/yahtzee-and-intellectual-property-law.php); das Justia-Register war nicht abrufbar). Dieselbe Seite: Spielregeln/Mechanik sind in den USA nicht urheberrechtlich geschützt, aber der offizielle Spielblock hat ein Copyright. (US Circular 33 war nicht lesbar, daher unverifiziert.)
- **Konsequenzen für Kniffex:**
  1. **Name:** „Kniffex“ unterscheidet sich von „Kniffel“ in einem Buchstaben. Die Verwechslungsgefahr (§ 14 MarkenG, nicht abgerufen) ist bei identischen Waren/Diensten (Spiele-Software, Klasse 9/28/41) real. **Der Name wurde in Q8 entschieden; ich empfehle trotzdem eine Registerrecherche (DPMA, EUIPO/TMview) und kurze anwaltliche Prüfung, bevor Store-Eintrag und Icon fertig sind.** Ausweichnamen sollten früh bereitstehen.
  2. **Kein „Kniffel“ in** App-Name, Untertitel, Keywords, Beschreibung, Screenshots, Icon, Domain, Paketname, Release-Notes. Beschreiben statt benennen: „Punkteblock für das klassische Würfelspiel mit fünf Würfeln“.
  3. **Kategorienamen im Block:** Die Zeile „Kniffel“ (50 Punkte) durch eine neutrale Bezeichnung ersetzen (z. B. „Fünfer-Pasch“ / „5 gleiche“). Die rein beschreibende Verwendung kann nach § 23 MarkenG zulässig sein, wenn sie „den anständigen Gepflogenheiten in Gewerbe oder Handel entspricht“ ([Link](https://www.gesetze-im-internet.de/markeng/__23.html)), das ist aber Einzelfall und unnötiges Risiko.
  4. **Kein Nachbau** von Schmidt-/Hasbro-Blocklayout, Logos, Würfelbecher, Farbwelt (Epic Q8 deckt das ab). Die Regeln selbst (Wertungslogik) sind frei nutzbar; trotzdem keine Regeltexte wörtlich aus Spielanleitungen übernehmen.
  5. Es ist kein Lizenzverhältnis Schmidt ↔ Hasbro belegt (nur eine Fan-Seite deutet an, „Kniffel“ sei lizenziert vermarktet worden); für uns unerheblich, beide Namen meiden.

---

## 8. Offene Punkte / nicht verifiziert

- Shader nur kompiliert, nicht auf Gerät gesehen oder gemessen; Performance-Aussagen sind Überlegungen. Messung auf Mittelklasse-Android einplanen.
- Apple-Gerätelisten für Core Haptics nur aus Sekundärquelle; Laufzeitprüfung statt Modelllisten.
- Kniffel-Registerdaten (Nummer, Klassen, Bildmarken) nicht aus DPMA/EUIPO bestätigt; US-Trademark- und Circular-33-Quellen waren nicht abrufbar.
- m6x11-Lizenz und Umlaute, Monogram- und Pixel-Operator-Umlaute nicht geprüft. OpenGameArt-FAQ nicht abrufbar.
- Lesbarkeit nur per Monitor-Render beurteilt, nicht auf Phone-Displays.

## Quellen (Auswahl)

- Fonts: [google/fonts auf GitHub](https://github.com/google/fonts/tree/main/ofl) (OFL.txt, METADATA.pb, TTFs), [Jersey-Quelle](https://github.com/scfried/soft-type-jersey), [Pixelify Sans](https://github.com/eifetx/Pixelify-Sans), [Tiny5](https://github.com/Gissio/font_Tiny5), [m6x11](https://managore.itch.io/m6x11), [m5x7](https://managore.itch.io/m5x7), [Monogram](https://datagoblin.itch.io/monogram), [Pixel Operator](https://www.dafont.com/pixel-operator.font), [Fonts In Use: m6x11](https://fontsinuse.com/typefaces/241571/m6x11), [OFL 1.1](https://openfontlicense.org)
- Flutter: [Fragment Shaders](https://docs.flutter.dev/ui/design/graphics/fragment-shaders), [Impeller](https://docs.flutter.dev/perf/impeller), [HapticFeedback](https://api.flutter.dev/flutter/services/HapticFeedback-class.html), [ImageFilter.shader](https://api.flutter.dev/flutter/dart-ui/ImageFilter/ImageFilter.shader.html), [TickerMode](https://api.flutter.dev/flutter/widgets/TickerMode-class.html), [RepaintBoundary](https://api.flutter.dev/flutter/widgets/RepaintBoundary-class.html)
- Haptik: [Android Haptic feedback](https://developer.android.com/develop/ui/views/haptics/haptic-feedback), [Android Haptics APIs](https://developer.android.com/develop/ui/views/haptics/haptics-apis), [Core Haptics](https://developer.apple.com/documentation/corehaptics.md), [HIG Playing haptics](https://developer.apple.com/design/human-interface-guidelines/playing-haptics.md), [pub.dev vibration](https://pub.dev/packages/vibration), [pub.dev haptic_feedback](https://pub.dev/packages/haptic_feedback)
- SFX: [Kenney Support](https://kenney.nl/support), [Interface Sounds](https://kenney.nl/assets/interface-sounds), [Casino Audio](https://kenney.nl/assets/casino-audio), [ChipTone](https://sfbgames.itch.io/chiptone), [Freesound FAQ](https://freesound.org/help/faq/#licenses), [CC0](https://creativecommons.org/publicdomain/zero/1.0/), [Pixabay License](https://pixabay.com/service/license-summary/), [Sonniss GDC License](https://sonniss.com/gdc-bundle-license/), [sfxr.me](https://sfxr.me/), [bfxr2](https://github.com/increpare/bfxr2)
- Recht: [UrhG § 2](https://www.gesetze-im-internet.de/urhg/__2.html), [MarkenG § 4](https://www.gesetze-im-internet.de/markeng/__4.html), [MarkenG § 23](https://www.gesetze-im-internet.de/markeng/__23.html), [UWG § 4](https://www.gesetze-im-internet.de/uwg_2004/__4.html), [Kniffel-Abmahnung (Kanzlei)](https://www.muensteraner-rechtsanwaelte.de/aktuelle_faelle/abmahnung-durch-schmidt-spiele-gmbh-und-fortmann-tegethoff-markenrechtsverletzung-kniffel/), [Yahtzee Manifesto](https://www.yahtzeemanifesto.com/blog/yahtzee-and-intellectual-property-law.php), [Trade dress (Wikipedia)](https://en.wikipedia.org/wiki/Trade_dress), [Balatro](https://www.playbalatro.com/), [Playstack Terms](https://www.playstack.com/terms-and-conditions/)
