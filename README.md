# Filch – Sieben Jahre Hogwarts

Privates, nicht-kommerzielles Fan-Spiel. Third-Person, Browser-basiert (Three.js), später als `.exe` verpackbar.

## Spielen
1. Ordner `game/` öffnen
2. `index.html` doppelklicken (Chrome, Edge oder Firefox)

Kein Server, keine Installation nötig.

## Godot-Test
Im Ordner `godot/` liegt ein Engine-Vergleich (Prolog am Gleis 9¾ in Godot 4.4), siehe `godot/README.md`.

## Steuerung
| Taste | Aktion |
|---|---|
| W A S D | Laufen |
| Maus | Kamera (einmal ins Bild klicken) |
| Shift | Rennen (kostet Puste) |
| C | Schleichen an/aus |
| Leertaste | Springen |
| E (halten) | Benutzen / Wischen / Aufheben |
| Q | Wechsel Filch ↔ Mrs. Norris |
| Leertaste / E | Dialog weiter |
| L | Laterne an / aus / wegstecken |
| N | Aktuelle Aufgabe sofort erledigen |
| M | Musik an/aus |
| G | Grafik-Effekte an/aus (bei Ruckeln ausschalten) |
| Esc | Pause |

## Stand (Prototyp 0.5)
Jahr 1 – „Der erste Abend“ (~10 Min):
1. Ankunft im Schlosshof
2. Peeves wirft Stinkbomben → Schleim wegwischen
3. Umgestoßene Ritterrüstung im Korridor reparieren
4. Mit Mrs. Norris die Weasley-Zwillinge aufspüren
5. Anschleichen (Sichtkegel!) und erwischen
6. Feierabend

Neu in 0.5:
- **Figuren-Galerie:** im Korridor (rechte Wand, Schild „Figuren-Galerie“) mit **E** die Tür öffnen. Dahinter stehen alle 29 Figuren aus der Figurenliste, jede mit eigener, zeitversetzter Leerlauf-Animation.
- **Springen** mit der Leertaste.
- Laufen und Rennen deutlich ruhiger. Mrs. Norris kann nicht mehr in Treppen festhängen.
- Sprecherbilder im Dialog zeigen die echten Gesichter.
- NPCs suchen sich echte Wege über Treppen und durch Türen.
- Neue Frisuren für Neville und Cedric.
- `game.js` ist durch komprimierte Modelle 4 statt 18 MB groß.
- Ideensammlung in `docs/IDEEN.md`.

Neu in 0.4: Figuren im Stil der Vorlagen – modellierte Köpfe (Nase, Wangen, Kinn, große gemalte Augen), Haare aus Strähnen, Hände, Umhänge mit Futter-Borte, Kapuze, Glockenärmeln und Wappen; Filch mit Hakennase, Hängebacken, Halbglatze, Schal und Handschuhen. Hecken sind jetzt Hindernisse, die Terrassentreppe ist breiter.

Neu in 0.3: Bloom/Leuchten, Buntglasfenster, Teppich, Holzvertäfelung, Hecken, Wasserspeier-Statue.

Dazu: Ansehen-System, 10 Stinkbomben zum Konfiszieren, Checkpoints (automatisch), Musik & Sounds (synthetisch erzeugt).

## Entwickeln
```
npm install
npm run build     # erzeugt game/game.js
npm run dev       # baut bei jeder Änderung neu
```
Quellcode in `src/`: `world.js` (Level), `gallery.js` (Figuren-Galerie), `roster.js` (Figurenliste pro Schuljahr), `people.js` (Filch/Schüler, Skelett-Animation), `rig.js` (lädt die 3D-Modelle), `characters.js` (Katze, Peeves), `chapter1.js` (Story), `main.js` (Steuerung/Physik), `ui.js`, `audio.js`, `textures.js` (alle Texturen prozedural).

### 3D-Figuren (Blender)
Die Modelle in `assets/*.glb` werden per Skript erzeugt und beim Bauen in `game/game.js` eingebettet:
```
pip install bpy            # Blender als Python-Modul (Python 3.11/3.13 je nach Version)
python blender/make_characters.py   # schreibt assets/*.glb (Filch, Schüler, Erwachsene, Elf)
npm run pack      # komprimiert sie nach assets/packed/ (das kommt ins Spiel)
npm run build
```
Die `.glb`-Dateien lassen sich auch direkt in Blender öffnen und von Hand verfeinern.

### Tests
```
npm run build
npm test          # komplette Testreihe (Playwright nötig): Menüs, Tasten, Pause, Checkpoints, Erreichbarkeit, Durchspielen
```
