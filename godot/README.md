# Filch – Sieben Jahre Hogwarts (Godot-Version)

Die Godot-4.4-Fassung des Browser-Spiels: **Prolog am Gleis 9¾ + Kapitel 1 „Der erste Abend“** im Schloss,
mit denselben Figuren (aus dem Browser-Spiel exportiert), neuem Licht und echter Physik.

## Spielen
**Variante A – fertige Windows-Datei:** `Filch-Godot-Test-Windows.zip` entpacken, `Filch-Godot-Test.exe` doppelklicken.
(Windows SmartScreen warnt evtl. „Unbekannter Herausgeber“ → *Weitere Informationen* → *Trotzdem ausführen*.)

**Variante B – mit Godot selbst:** Godot 4.4.1 (Standard, nicht .NET) von godotengine.org herunterladen – keine Installation nötig.
Godot starten → *Importieren* → diesen Ordner `godot/` wählen → *Importieren & Bearbeiten* → **F5**.

## Inhalt
- Hauptmenü (Neues Spiel / Fortsetzen), Pause-Menü (Musik, Steuerung, letzter Checkpoint, Hauptmenü), Spielstand
- Prolog: Absperrung (BONK), Koffer-Parcours, Truhe, Schlüssel mit Mrs. Norris, Anschleichen an den Stinkbomben-Schüler
- Kapitel 1: Peeves' Schleim wischen (E halten), Ritterrüstung zusammenbauen, Zwillinge mit Mrs. Norris aufspüren,
  Sichtkegel + Entdeckungsmesser, Peeves als halber Verbündeter (lenkt ab – meistens)
- Schloss aus der Browser-Version: Hof, Terrasse, Korridor, Fackeln mit Funken, Ritterrüstungen
- Figuren-Galerie hinter der Tür im Korridor (alle Figuren mit eigenen Gesten)
- Schüler-Grüppchen und Spaziergänger, „Ermahnen“, Sprechblasen
- Eigene Musik und Geräusche (synthetisiert), Vogelgezwitscher draußen

## Steuerung
WASD laufen · Maus Kamera (ins Bild klicken) · Mausrad Zoom · Shift rennen · C schleichen an/aus ·
Leertaste springen / an Kanten hochziehen · E benutzen (halten = wischen) · Q Filch ↔ Mrs. Norris ·
L Laterne · M Musik · N Aufgabe überspringen · Esc/P Pause

## Für die Entwicklung
- Schloss neu exportieren: `node scripts/export-godot-world.cjs` (im Hauptordner)
- Figuren neu exportieren: `node scripts/export-godot-chars.cjs [regex]`
- Texturen / Geräusche neu erzeugen: `python3 godot/tools/make_textures.py`, `python3 godot/tools/make_audio.py`
- Automatische Tests: `godot --path godot -- --dev=story` (bzw. `--dev=mech`, `--dev=shots`, `--dev=title`);
  Bilder landen in `$SHOT_DIR`
