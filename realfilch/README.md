# Filch – realistischer Test

Eigenständiger Test: ein möglichst realistischer Filch zum Herumlaufen und Springen in einem nächtlichen Burghof.
Kein Spielinhalt, nur zum Ausprobieren.

**Starten:** `Filch-Realistisch.exe`. Bleibt das Bild schwarz: `Start-einfache-Grafik.bat` (dann ohne die teuren Effekte).

**Steuerung:** WASD laufen · Shift rennen · Leertaste springen · Maus Kamera (ins Bild klicken) · Mausrad Zoom ·
L Laterne · F1 Grafikstufe (Hoch/Mittel/Niedrig) · F11 Vollbild · Esc Maus frei / nochmal Esc beendet.
Ruckelt es, schaltet das Programm in den ersten Sekunden selbst eine Stufe herunter.

**Grafik (Stufe Hoch):** Haut mit Lichtstreuung (Subsurface Scattering), echte Schatten von Fackeln und Laterne,
globale Beleuchtung (SDFGI), Volumennebel, Spiegelungen, Umgebungsverdeckung, TAA.

## Wie Filch entsteht (alles neu erzeugbar)
- `tools/build_filch.py` – Körper aus dem **MakeHuman**-Grundnetz (CC0, makehumancommunity/makehuman) mit Alters-/Gesichts-Targets,
  eigene Haut-Textur (Poren, Falten, Altersflecken, Bartstoppeln), Mantel, Kragen, Knöpfe, Hose, Schuhe, Haare und Augenbrauen als Strähnen.
- `tools/anims.py` – Gehen und Rennen aus dem **Bandai Namco Research Motiondataset 2** (Stil „elderly“), auf das Skelett übertragen;
  Stehen und Springen selbst gebaut.
- `tools/make_env_textures.py` – Steinplatten, Mauerquader, Holz.

## Quellen / Lizenzen
- MakeHuman-Grundnetz, Targets, Skelett, Augen: CC0 1.0 (MakeHuman Community).
- Bewegungsdaten: Bandai Namco Research Motiondataset, © Bandai Namco Research Inc., Lizenz CC BY-NC 4.0
  (https://github.com/BandaiNamcoResearchInc/Bandai-Namco-Research-Motiondataset) – nur nicht-kommerziell.
- Alles andere für dieses private Fan-Projekt selbst erzeugt.
