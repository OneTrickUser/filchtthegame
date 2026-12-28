#!/usr/bin/env python3
"""Schreibt docs/Sprechliste.xlsx und .txt: alle gesprochenen Zeilen und alle Fan-Synchro-Anspielungen mit Name + Text (für eigene Aufnahmen)."""
import os, sys, glob
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import voice_lines as V
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
R = V.ROOT; D = os.path.join(os.path.dirname(R), "docs")
NAME = {"filch": "Argus Filch", "snape": "Severus Snape", "dumbledore": "Albus Dumbledore", "hagrid": "Hagrid", "mcgonagall": "Minerva McGonagall", "peeves": "Peeves", "george": "George Weasley",
        "dobby": "Dobby", "lucius": "Lucius Malfoy", "trolley": "Süßigkeiten-Hexe (Imbisswagen)", "imbiss": "Süßigkeiten-Hexe (Imbisswagen)", "bones": "Amelia Bones", "umbridge": "Dolores Umbridge",
        "kid_a": "Schüler A (Junge)", "kid_b": "Schüler B (Junge)", "kid_c": "Schüler C (Junge)", "kid_g": "Schülerin", "murmur": "Argus Filch (murmelt)"}
ORT = {"crowd.gd": "Gänge: Vorbeigehende", "prologue.gd": "Prolog", "annex.gd": "Dumbledores Büro / Annex", "schaffner.gd": "Bonus „Die Fahrkarten, bitte!“", "prozess.gd": "Bonus „Einspruch!“", "ruf.gd": "Freies Spiel",
       "unterwelt.gd": "Schwarzmarkt", "rettung.gd": "Freies Spiel: Rettungswege", "freeroam.gd": "Freies Spiel", "peeves_helper.gd": "Peeves", "train_ride.gd": "Zugfahrt", "verschwoerung.gd": "Freies Spiel: Verschwörung"}
def ort(t):
    out = []
    for f in sorted(glob.glob(R + "/scripts/*.gd")):
        if t in open(f, encoding="utf-8").read():
            b = os.path.basename(f); o = ORT.get(b) or ("Kapitel " + b[7:-3] if b.startswith("chapter") else b[:-3])
            if o not in out: out.append(o)
    return ", ".join(out)
# gesprochene Zeilen, die KEINE Fan-Synchro-Anspielung sind (Filmzitat oder eigener Witz)
EIGEN = {"Die Fahrkarten, bitte!", "SCHWARZFAHRER!", "DANN DIE FLUGKARTEN!!!", "Was Süßes gefällig, mein Lieber?", "EINSPRUCH!", "FREISPRUCH! In allen neun Leben!", "Das war … mein MAGEN.", "Ich hasse Dumbledore.", "… Ich hasse diese Wand.",
         "Das hätt ich jetz' nich' sagen sollen.", "ICH. HAB. ALLES. GESEHEN.", "Meine Katze. MEINE KATZE! Was habt ihr mit Mrs. Norris gemacht?!", "ARGUS.", "Master hat Dobby eine Socke gegeben! Dobby ist FREI!", "SCHÜLER NICHT IM BETT! SCHÜLER AUF DEM KORRIDOR!"}
# Anspielungen, die im Spiel nur als Text stehen
STUMM = [("Albus Dumbledore", "Das ist mächtig komisch, Herr Schulbeiratsvorsitzender.", "Kapitel 4: Verhandlung"), ("Argus Filch", "Sweet, ein Bausparvertrag!", "Freies Spiel: Einbruch"), ("„Madame“ (Schwarzmarkt)", "Was möchtest du?", "Schwarzmarkt"), ("„Madame“ (Schwarzmarkt)", "Ist das an deinem Gürtel ein Kelch aus purem Gold?", "Schwarzmarkt"),
         ("Der Fette Mönch", "Keine Sorge, ich bin nicht tot – ich rieche nur so!", "Freies Spiel"), ("Albus Dumbledore (Megafon)", "RUHE BITTE, ICH KANN NICHT VERSTEHEN, WAS LUPIN SAGT!", "Freies Spiel"),
         ("Argus Filch", "Nachsitzen, Tim. Nachsitzen, Struppi. Und die Kiste hier wird BESCHLAGNAHMT.", "Kapitel 1")]
IDEE = [("Severus Snape", "Hehehe, ihr habt Pimmel gesagt."), ("Schüler", "Barkeeper, noch ne Colaaa!"), ("Schüler", "FruCHTgemÜse"), ("Schüler", "Soup Soup Soup"), ("Wütende Menge", "Wir sind unzufrieden!"), ("Argus Filch", "ICH! Als HAUSMEISTER!"),
        ("Kobold (Gringotts)", "STEMPELN, STEMPELN! DU SCHEISS SPARBUCH, ICH STEMPEL DICH TOT!"), ("Argus Filch", "Einen Flummi.")]
for n, t, o in STUMM:
    assert ort(t), t
A = []; B = []
for who, t, v in V.QUOTES:
    n = NAME[who if who in NAME else v.strip("!")]; laut = "laut / gerufen" if v.endswith("!") else ("gemurmelt" if v == "murmur" else "")
    z = [n, t, laut, ort(t), V.key(who, t) + ".ogg"]; A.append(z)
    if t not in EIGEN: B.append(z[:2] + ["ja, mit Stimme"] + z[3:])
B += [[n, t, "ja, nur Text", o, V.key("bubble", t) + ".ogg"] for n, t, o in STUMM] + [[n, t, "nein (nur Idee)", "", ""] for n, t in IDEE]
A.sort(key=lambda z: z[0]); 
wb = Workbook()
for i, (titel, kopf, zeilen) in enumerate([("Gesprochene Zeilen", ["Name", "Text", "Sprechweise", "Wo im Spiel", "Dateiname im Spiel"], A), ("Coldmirror + Schlimmes Ende", ["Name", "Text", "Im Spiel?", "Wo im Spiel", "Dateiname im Spiel"], B)]):
    ws = wb.active if i == 0 else wb.create_sheet(); ws.title = titel
    for r in [kopf] + zeilen: ws.append(r)
    for c, b in zip("ABCDE", (32, 78, 18, 40, 27)): ws.column_dimensions[c].width = b
    for r in ws.iter_rows():
        for c in r:
            c.font = Font(name="Arial", size=10, bold=c.row == 1, color="FFFFFF" if c.row == 1 else "000000"); c.alignment = Alignment(wrap_text=True, vertical="top"); c.border = Border(bottom=Side(style="thin", color="DDDDDD"))
            if c.row == 1: c.fill = PatternFill("solid", fgColor="5B1A1A")
    ws.freeze_panes = "C2"; ws.auto_filter.ref = ws.dimensions; ws.page_setup.orientation = "landscape"; ws.page_setup.fitToWidth = 1; ws.page_setup.fitToHeight = 0; ws.sheet_properties.pageSetUpPr.fitToPage = True
wb.save(D + "/Sprechliste.xlsx")
with open(D + "/Sprechliste.txt", "w", encoding="utf-8") as f:
    f.write("1) ALLE GESPROCHENEN ZEILEN (%d)\n\n" % len(A) + "".join("%s: %s\n" % (z[0], z[1]) for z in A) + "\n\n2) ALLE COLDMIRROR- / „SCHLIMMES ENDE“-ZEILEN (%d)\n\n" % len(B) + "".join("%s: %s%s\n" % (z[0], z[1], "" if z[2] == "ja, mit Stimme" else "   [%s]" % z[2]) for z in B))
print(len(A), len(B)); print([z[1] for z in A if not z[3]]); print([z[1] for z in A if not os.path.exists(R + "/audio/voice/" + z[4])])
