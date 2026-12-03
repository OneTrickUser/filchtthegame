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
| G | Grafik-Effekte an/aus (bei Ruckeln ausschalten) |
| Esc | Pause |

## Stand (Prototyp 0.4)
Jahr 1 – „Der erste Abend“ (~10 Min):
1. Ankunft im Schlosshof
2. Peeves wirft Stinkbomben → Schleim wegwischen
3. Umgestoßene Ritterrüstung im Korridor reparieren
4. Mit Mrs. Norris die Weasley-Zwillinge aufspüren
5. Anschleichen (Sichtkegel!) und erwischen
6. Feierabend

Neu in 0.4: Figuren im Stil der Vorlagen – modellierte Köpfe (Nase, Wangen, Kinn, große gemalte Augen), Haare aus Strähnen, Hände, Umhänge mit Futter-Borte, Kapuze, Glockenärmeln und Wappen; Filch mit Hakennase, Hängebacken, Halbglatze, Schal und Handschuhen. Hecken sind jetzt Hindernisse, die Terrassentreppe ist breiter.

Neu in 0.3: Bloom/Leuchten, Buntglasfenster, Teppich, Holzvertäfelung, Hecken, Wasserspeier-Statue.

Dazu: Ansehen-System, 10 Stinkbomben zum Konfiszieren, Checkpoints (automatisch), Musik & Sounds (synthetisch erzeugt).

## Entwickeln
```
npm install
npm run build     # erzeugt game/game.js
npm run dev       # baut bei jeder Änderung neu
```
Quellcode in `src/`: `world.js` (Level), `people.js` (Filch/Schüler, Skelett-Animation), `rig.js` (lädt die 3D-Modelle), `characters.js` (Katze, Peeves), `chapter1.js` (Story), `main.js` (Steuerung/Physik), `ui.js`, `audio.js`, `textures.js` (alle Texturen prozedural).

### 3D-Figuren (Blender)
Die Modelle in `assets/*.glb` werden per Skript erzeugt und beim Bauen in `game/game.js` eingebettet:
```
pip install bpy            # Blender als Python-Modul (Python 3.11/3.13 je nach Version)
python blender/make_characters.py   # schreibt assets/filch.glb + assets/student.glb
npm run build
```
Die `.glb`-Dateien lassen sich auch direkt in Blender öffnen und von Hand verfeinern.

### Tests
```
npm run build
npm test          # komplette Testreihe (Playwright nötig): Menüs, Tasten, Pause, Checkpoints, Erreichbarkeit, Durchspielen
```
