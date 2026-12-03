# Filch – Godot-Test (Prolog am Gleis 9¾)

Kleiner Engine-Vergleich: derselbe Prolog wie im Browser, aber in **Godot 4.4**.
Gleiche Figuren (aus dem Browser-Spiel exportiert), neues Licht, echte Physik.

## Spielen
**Variante A – fertige Windows-Datei:** `Filch-Godot-Test-Windows.zip` entpacken, `Filch-Godot-Test.exe` doppelklicken.
(Windows SmartScreen warnt evtl. „Unbekannter Herausgeber“ → *Weitere Informationen* → *Trotzdem ausführen*.)

**Variante B – mit Godot selbst:** Godot 4.4.1 (Standard, nicht .NET) von godotengine.org herunterladen – keine Installation nötig.
Godot starten → *Importieren* → diesen Ordner `godot/` wählen → *Importieren & Bearbeiten* → **F5**.

## Steuerung
WASD laufen · Maus Kamera (ins Bild klicken) · Mausrad Zoom · Shift rennen · C schleichen an/aus ·
Leertaste springen / an Kanten hochziehen · E benutzen · Q Filch ↔ Mrs. Norris · N Aufgabe überspringen · Esc Maus frei

## Für die Entwicklung
- Figuren neu exportieren: `node scripts/export-godot-chars.cjs` (im Hauptordner)
- Texturen neu erzeugen: `python3 godot/tools/make_textures.py`
- Automatischer Test: `godot --path godot -- --dev=story` (bzw. `--dev=mech`, `--dev=shots`)
