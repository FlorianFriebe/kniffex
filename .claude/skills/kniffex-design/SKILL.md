---
name: kniffex-design
description: Kniffex house style for any UI, screen, widget, theme, icon, dice, animation or canvas artboard in this repo. Use before designing or changing anything visual in app/ or docs/design/, and when reviewing UI for "fad"/generic look.
---

# Kniffex-Design

Quelle der Wahrheit: `docs/design/design-system.md` (Themes, Tokens, Element-Sprache, Motion) und `docs/design/v1/` (Screens). Lies die betroffenen Abschnitte, bevor du etwas Visuelles baust.

## Nie
- Fremde Assets, Balatro-Swirl, Font `m6x11`, Marke „Kniffel“/Schmidt-Logos, kopierte Block-Layouts. Feld heißt „Fünferpasch“.
- Weiche Schatten (`blurRadius > 0`), Verläufe als Hauptgestaltung, abgerundete Material-Karten, Ripple-Splash.
- Hart kodierte Farben in Widgets — nur Rollen-Tokens (`KniffexColors`, `KniffexDiceTheme`, `KniffexMetrics`, `KniffexMotion`).
- Zustand nur über Farbe (gehalten, gestrichen, Warnung, Bonus, führend brauchen immer zusätzlich Form/Symbol/Dither).
- Dauer-Animation im Punkteblock. Der Block bleibt ruhig.

## Immer
- Kerbe-Rahmen (3 px Pixelrand ohne Ecken + harte Extrusion), Press-State: Inhalt +3 px nach unten, Extrusion schrumpft.
- 4/8-px-Raster, Touch-Ziele ≥ 44 dp, Jersey 15/25 für Zahlen/Titel, Inter für kleine Labels.
- Würfel: Draufsicht, Radius ≈16 %, innere Fase, harter Versatzschatten; 3D-Kippen nur beim Würfeln, gestuft (`steps`).
- Juice nur an Höhepunkten (Würfeln, Eintragen, Bonus 63, Fünferpasch, Spielende), skaliert über Juice-Stärke Aus/Dezent/Voll; Reduce Motion → keine Bewegung, nur Farbwechsel/Flash ≤ 1 Frame.
- Jede neue Farbe als Token in allen 5 Themes (Papier, Filz-Grün, Nacht-Neon, Wirtshaus-Holz, Schiefer-Kontrast) mit Kontrast ≥ 4,5:1 für Text.

## Qualitäts-Check vor Abgabe
1. Sieht es im Theme „Papier“ UND einem dunklen Theme gut aus?
2. Gibt es eine klare Hierarchie (ein primärer CTA pro Screen)?
3. Hat jede Interaktion einen sichtbaren Press-/Fokus-Zustand?
4. Würde ein Screenshot ohne Logo noch als Kniffex erkennbar sein? Wenn nein: mutiger (Material, Akzent, Pixel-Detail) — nicht mehr Elemente.
