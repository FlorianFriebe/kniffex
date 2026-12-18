# Design V1 (Referenz)

Exporte der Canvas-Seite "V1 · Offizielles Design" (noch nicht final freigegeben).
Jede Datei ist ein 390×844-Screen: HTML/CSS-Layout + `class Component` mit dem Verhalten.

| Datei | Screen |
|---|---|
| VStart | Start |
| VNeueRunde | Neue Runde |
| VRaum | Raum / Host-Lobby (online/BLE, später) |
| VBeitreten | Beitreten (später) |
| VSpielenApp | Spielen mit App-Würfeln |
| VSpielenEcht | Spielen mit echten Würfeln |
| VDirekt | Direkt eintragen (langer Druck aufs Feld) |
| VVergleich | Vergleich aller Spieler |
| VSpielende | Spielende |
| VAbend | Spieleabend & Verlauf |
| VEinstellungen | Einstellungen |

## Tokens
- Papier `#f3eee1` (Punktraster), Karte `#fbf9f3`, hell `#f8f5ec`, Füllung `#dbe3f0`
- Tinte `#1a2d5a`, `#34508c`, gedämpft `#4a5f8f`, tief `#0f1c3d`
- Akzente: Rot `#b8322a` (nur Endsumme/Fehler), Gelb `#ffe28a` (CTA, gehalten), Grün `#2f7a4f`
- Summenzeilen: 4-px-Dither
- Rahmen "Kerbe": 3-px-Pixelrand ohne Ecken + 7 px harte Extrusion in Tief-Blau
- Schrift: Jersey 15/25 (OFL) für Zahlen/Titel, Inter für kleine Labels
- Würfel: Draufsicht, Radius ≈16 %, innere Fase, harter Schatten; 3D-Kippen nur beim Würfeln (0,8 s, steps(10))
