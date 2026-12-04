# Filch – Sieben Jahre Hogwarts (Godot-Version)

Die Godot-4.4-Fassung des Browser-Spiels: **Prolog am Gleis 9¾ + Kapitel 1 „Der erste Abend“** im Schloss,
mit denselben Figuren (aus dem Browser-Spiel exportiert), neuem Licht und echter Physik.

## Spielen
**Variante A – fertige Windows-Datei:** `Filch-Godot-Test-Windows.zip` entpacken, `Filch-Godot-Test.exe` doppelklicken.
(Windows SmartScreen warnt evtl. „Unbekannter Herausgeber“ → *Weitere Informationen* → *Trotzdem ausführen*.)

**Startprobleme (schwarzes Bild, Fenster geht zu):** meist der Grafiktreiber (Vulkan).
1. Einfach nochmal `Filch-Godot-Test.exe` starten – nach einem Absturz schaltet das Spiel automatisch auf einfache Grafik
   (legt `override.cfg` neben der exe an; löschen = wieder volle Grafik).
2. Oder `Start-einfache-Grafik.bat` doppelklicken.
3. Geht beides nicht: `Fehlerprotokoll.bat` starten und die entstandene `fehlerprotokoll.txt` schicken.
   Grafiktreiber aktualisieren hilft oft auch.

**Variante B – mit Godot selbst:** Godot 4.4.1 (Standard, nicht .NET) von godotengine.org herunterladen – keine Installation nötig.
Godot starten → *Importieren* → diesen Ordner `godot/` wählen → *Importieren & Bearbeiten* → **F5**.

## Inhalt
- Hauptmenü (Neues Spiel / Fortsetzen), Pause-Menü (Musik, Steuerung, letzter Checkpoint, Hauptmenü), Spielstand
- Prolog: Absperrung (BONK), Sprung über die Koffer, Truhe, Schlüssel mit Mrs. Norris, Anschleichen an den Stinkbomben-Schüler,
  Zugfahrt – Ankunft in Hogsmeade am Abend und Fußweg hinauf zum Schlosstor: umstürzender Baum (drüberspringen),
  Bach mit Trittsteinen (danebentreten = nasse Füße, zurück ans Ufer)
- **Die Karte (M):** Pergament im Stil einer gewissen Karte zweier Rotschöpfe – faltet sich auf, Tinte breitet sich aus,
  Fußspuren mit Namensbändern für alle Leute, Aufgabenziel rot markiert. Hinlaufen muss man selbst.
- Kapitel 1: Peeves' Schleim wischen (E halten), Ritterrüstung zusammenbauen, Zwillinge mit Mrs. Norris aufspüren,
  Sichtkegel + Entdeckungsmesser, Peeves als halber Verbündeter (lenkt ab – meistens)
- Schloss aus der Browser-Version: Hof, Terrasse, Korridor, Fackeln mit Funken, Ritterrüstungen
- Figuren-Galerie hinter der Tür im Korridor (alle Figuren mit eigenen Gesten)
- Schüler-Grüppchen und Spaziergänger, „Ermahnen“, Sprechblasen
- Eigene Musik und Geräusche (synthetisiert), Vogelgezwitscher draußen

## Steuerung
WASD laufen · Maus Kamera (ins Bild klicken) · Mausrad Zoom · Shift rennen · C schleichen an/aus ·
Leertaste springen / an Kanten hochziehen · E benutzen (halten = wischen) · Q Filch ↔ Mrs. Norris ·
M Karte · L Laterne · N Aufgabe überspringen · Esc/P Pause (dort auch Musik an/aus)

## Für die Entwicklung
- Schloss neu exportieren: `node scripts/export-godot-world.cjs` (im Hauptordner)
- Figuren neu exportieren: `node scripts/export-godot-chars.cjs [regex]`
- Texturen / Geräusche / Pergament neu erzeugen: `python3 godot/tools/make_textures.py`, `python3 godot/tools/make_audio.py`,
  `python3 godot/tools/make_parchment.py`
- Schriften der Karte (Caveat, Homemade Apple, IM Fell English) stehen unter OFL bzw. Apache-Lizenz, siehe `fonts/LICENSE-*.txt`
- Automatische Tests: `godot --path godot -- --dev=story` (bzw. `--dev=mech`, `--dev=shots`, `--dev=map`, `--dev=jump`, `--dev=title`);
  Bilder landen in `$SHOT_DIR`
