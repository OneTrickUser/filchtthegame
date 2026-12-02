# Filch – Sieben Jahre Hogwarts

Privates, nicht-kommerzielles Fan-Spiel. Third-Person, Browser-basiert (Three.js), später als `.exe` verpackbar.

## Spielen
1. Ordner `game/` öffnen
2. `index.html` doppelklicken (Chrome, Edge oder Firefox)

Kein Server, keine Installation nötig.

## Steuerung
| Taste | Aktion |
|---|---|
| W A S D | Laufen |
| Maus | Kamera (einmal ins Bild klicken) |
| Shift | Rennen (kostet Puste) |
| C (halten) | Schleichen |
| E (halten) | Benutzen / Wischen / Aufheben |
| Q | Wechsel Filch ↔ Mrs. Norris |
| Leertaste / E | Dialog weiter |
| M | Musik an/aus |
| Esc | Pause |

## Stand (Prototyp 0.1)
Jahr 1 – „Der erste Abend“ (~10 Min):
1. Ankunft im Schlosshof
2. Peeves wirft Stinkbomben → Schleim wegwischen
3. Umgestoßene Ritterrüstung im Korridor reparieren
4. Mit Mrs. Norris die Weasley-Zwillinge aufspüren
5. Anschleichen (Sichtkegel!) und erwischen
6. Feierabend

Dazu: Ansehen-System, 10 Stinkbomben zum Konfiszieren, Checkpoints (automatisch), Musik & Sounds (synthetisch erzeugt).

## Entwickeln
```
npm install
npm run build     # erzeugt game/game.js
npm run dev       # baut bei jeder Änderung neu
```
Quellcode in `src/`: `world.js` (Level), `characters.js` (Figuren), `chapter1.js` (Story), `main.js` (Steuerung/Physik), `ui.js`, `audio.js`, `textures.js` (alle Texturen prozedural).
