# Echte Sternbilder (Rektaszension h, Deklination °, Helligkeit mag) → scripts/sterne_daten.gd und die Papierkarte assets/bilder/sternkarte.jpg
import math, os, random, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
HIER = os.path.dirname(os.path.abspath(__file__)); Z = os.path.join(HIER, "..")
B = {
 "wagen": ([(11.06,61.75,1.8),(11.03,56.38,2.4),(11.90,53.69,2.4),(12.26,57.03,3.3),(12.90,55.96,1.8),(13.40,54.93,2.2),(13.79,49.31,1.9)], [(0,1),(1,2),(2,3),(3,0),(3,4),(4,5),(5,6)]),
 "kassiopeia": ([(0.15,59.15,2.3),(0.675,56.54,2.2),(0.945,60.72,2.4),(1.43,60.24,2.7),(1.91,63.67,3.4)], [(0,1),(1,2),(2,3),(3,4)]),
 "orion": ([(5.92,7.41,.5),(5.42,6.35,1.6),(5.53,-.30,2.2),(5.60,-1.20,1.7),(5.68,-1.94,1.8),(5.80,-9.67,2.1),(5.24,-8.20,.1)], [(0,1),(1,2),(2,3),(3,4),(4,0),(4,5),(2,6),(5,6)]),
 "schwan": ([(20.69,45.28,1.3),(20.37,40.26,2.2),(20.77,33.97,2.5),(19.75,45.13,2.9),(19.94,35.08,3.9),(19.51,27.96,3.1)], [(0,1),(1,2),(1,3),(1,4),(4,5)]),
 "loewe": ([(10.14,11.97,1.4),(10.12,16.76,3.5),(10.33,19.84,2.0),(10.28,23.42,3.4),(9.88,26.0,3.9),(9.76,23.77,3.0),(11.24,20.52,2.6),(11.24,15.43,3.3),(11.82,14.57,2.1)], [(0,1),(1,2),(2,3),(3,4),(4,5),(2,6),(6,8),(8,7),(7,0),(6,7)]),
 "skorpion": ([(16.09,-19.8,2.6),(16.0,-22.62,2.3),(15.98,-26.11,2.9),(16.35,-25.59,2.9),(16.49,-26.43,1.0),(16.60,-28.22,2.8),(16.84,-34.29,2.3),(16.87,-38.05,3.0),(16.91,-42.36,3.6),(17.20,-43.24,3.3),(17.62,-43.0,1.9),(17.79,-40.13,3.0),(17.56,-37.10,1.6)], [(0,1),(1,2),(1,3),(3,4),(4,5),(5,6),(6,7),(7,8),(8,9),(9,10),(10,11),(11,12)]),
 "leier": ([(18.62,38.78,.0),(18.74,39.67,3.9),(18.75,37.61,4.3),(18.91,36.90,4.3),(18.98,32.69,3.2),(18.83,33.36,3.5)], [(0,1),(1,2),(2,0),(2,3),(3,4),(4,5),(5,2)]),
 "zwillinge": ([(7.58,31.89,1.6),(7.76,28.03,1.1),(7.19,30.25,4.4),(6.73,25.13,3.0),(6.38,22.51,2.9),(7.74,24.40,3.6),(7.34,21.98,3.5),(7.07,20.57,4.0),(6.63,16.40,1.9)], [(0,1),(0,2),(2,3),(3,4),(1,5),(5,6),(6,7),(7,8)]),
 "kbaer": ([(2.53,89.26,2.0),(17.54,86.59,4.4),(16.77,82.04,4.2),(15.73,77.79,4.3),(14.85,74.16,2.1),(15.35,71.83,3.0),(16.29,75.76,5.0)], [(0,1),(1,2),(2,3),(3,4),(4,5),(5,6),(6,3)]),
 "hund": ([(6.38,-17.96,2.0),(6.75,-16.72,-1.4),(7.06,-15.63,4.1),(7.05,-23.83,3.0),(7.14,-26.39,1.8),(6.98,-28.97,1.5),(7.40,-29.30,2.4)], [(0,1),(1,2),(1,3),(3,4),(4,5),(4,6)]),
 "drache": ([(17.51,52.30,2.8),(17.94,51.49,2.2),(17.89,56.87,3.7),(17.54,55.18,4.9),(19.21,67.66,3.1),(19.80,70.27,3.8),(18.35,72.73,3.6),(17.15,65.71,3.2),(16.40,61.51,2.7),(16.03,58.57,4.0),(15.42,58.97,3.3),(14.07,64.38,3.7),(12.56,69.79,3.9)], [(0,1),(1,2),(2,3),(3,0),(2,4),(4,5),(5,6),(6,7),(7,8),(8,9),(9,10),(10,11),(11,12)]),
 "pegasus": ([(23.08,15.21,2.5),(23.06,28.08,2.4),(24.14,29.09,2.1),(24.22,15.18,2.8),(22.69,10.83,3.4),(22.17,6.20,3.5),(21.74,9.88,2.4)], [(0,1),(1,2),(2,3),(3,0),(0,4),(4,5),(5,6)]),
}
def eben(st):      # gnomonisch um die Mitte, Osten links, y nach unten, auf größte Ausdehnung 1 gebracht
    v = [(math.cos(math.radians(d)) * math.cos(math.radians(r * 15)), math.cos(math.radians(d)) * math.sin(math.radians(r * 15)), math.sin(math.radians(d))) for r, d, _ in st]
    c = [sum(q[i] for q in v) for i in range(3)]; n = math.sqrt(sum(x * x for x in c)); c = [x / n for x in c]
    o = (-c[1], c[0], 0); n = math.hypot(o[0], o[1]); o = (o[0] / n, o[1] / n, 0); u = (c[1] * o[2] - c[2] * o[1], c[2] * o[0] - c[0] * o[2], c[0] * o[1] - c[1] * o[0])
    P = [(-sum(a * b for a, b in zip(q, o)) / sum(a * b for a, b in zip(q, c)), -sum(a * b for a, b in zip(q, u)) / sum(a * b for a, b in zip(q, c))) for q in v]
    x0, x1, y0, y1 = min(p[0] for p in P), max(p[0] for p in P), min(p[1] for p in P), max(p[1] for p in P); s = max(x1 - x0, y1 - y0)
    return [((p[0] - (x0 + x1) / 2) / s, (p[1] - (y0 + y1) / 2) / s) for p in P]
E_ = {k: eben(v[0]) for k, v in B.items()}
g = "# Erzeugt von tools/sterne.py: echte Sternpositionen, auf Größe 1 gebracht. id → { p: Punkte, h: Helligkeit, k: Linien }\nclass_name SterneDaten\nextends RefCounted\n\nconst BILDER := {\n"
for k, (st, li) in B.items():
    g += '\t"%s": { "p": [%s], "h": [%s], "k": [%s] },\n' % (k, ", ".join("Vector2(%.3f, %.3f)" % p for p in E_[k]), ", ".join("%.1f" % s[2] for s in st), ", ".join("[%d, %d]" % l for l in li))
open(os.path.join(Z, "scripts", "sterne_daten.gd"), "w").write(g + "}\n")
# Papierkarte: zwei Himmelsscheiben, Teilkreise, Bilder mit Linien
random.seed(12); W, H = 2048, 1400; im = Image.new("RGB", (W, H), (206, 178, 128)); px = im.load(); d = ImageDraw.Draw(im, "RGBA")
for _ in range(900): x, y, r = random.randrange(W), random.randrange(H), random.randrange(20, 160); d.ellipse((x - r, y - r, x + r, y + r), fill=(120, 84, 40, random.randrange(1, 5)))
im = im.filter(ImageFilter.GaussianBlur(14)); d = ImageDraw.Draw(im, "RGBA"); T = (52, 34, 20, 255); T2 = (52, 34, 20, 110); f = lambda s: ImageFont.truetype(os.path.join(Z, "fonts", "Caladea-Italic.ttf"), s)
d.rectangle((26, 26, W - 26, H - 26), outline=T, width=5); d.rectangle((40, 40, W - 40, H - 40), outline=T, width=2)
ks = list(E_); namen = dict(wagen="Ursa Major", kassiopeia="Cassiopeia", orion="Orion", schwan="Cygnus", loewe="Leo", skorpion="Scorpius", leier="Lyra", zwillinge="Gemini", kbaer="Ursa Minor", hund="Canis Major", drache="Draco", pegasus="Pegasus")
for n, cx in enumerate((536, W - 536)):
    cy = 740; R = 470
    d.ellipse((cx - R, cy - R, cx + R, cy + R), fill=(28, 40, 74, 232), outline=T, width=6); d.ellipse((cx - R - 22, cy - R - 22, cx + R + 22, cy + R + 22), outline=T, width=2)
    for q in range(72): a = q * math.pi / 36; r2 = R + (22 if q % 6 else 34); d.line((cx + math.cos(a) * R, cy + math.sin(a) * R, cx + math.cos(a) * r2, cy + math.sin(a) * r2), fill=T, width=2 if q % 6 else 4)
    for r in (.33, .66): d.ellipse((cx - R * r, cy - R * r, cx + R * r, cy + R * r), outline=(190, 176, 130, 90), width=2)
    for q in range(6): a = q * math.pi / 6; d.line((cx - math.cos(a) * R, cy - math.sin(a) * R, cx + math.cos(a) * R, cy + math.sin(a) * R), fill=(190, 176, 130, 70), width=2)
    for _ in range(170): a, r = random.random() * 6.283, R * .97 * math.sqrt(random.random()); s = random.choice((1, 1, 1, 2)); d.ellipse((cx + math.cos(a) * r - s, cy + math.sin(a) * r - s, cx + math.cos(a) * r + s, cy + math.sin(a) * r + s), fill=(230, 220, 180, 160))
    for i in range(6):
        k = ks[n * 6 + i]; a = i / 6 * 6.283 + .5; o = (cx + math.cos(a) * R * .60, cy + math.sin(a) * R * .60); w = random.uniform(-.7, .7); gr = 235; pp = [(o[0] + (x * math.cos(w) - y * math.sin(w)) * gr, o[1] + (x * math.sin(w) + y * math.cos(w)) * gr) for x, y in E_[k]]
        for l in B[k][1]: d.line((*pp[l[0]], *pp[l[1]]), fill=(216, 184, 104, 220), width=3)
        for p, s in zip(pp, B[k][0]): r = max(3, 9 - 1.5 * s[2]); d.ellipse((p[0] - r, p[1] - r, p[0] + r, p[1] + r), fill=(250, 240, 205, 255))
        d.text((o[0], o[1] + gr * .5 + 8), namen[k], font=f(26), fill=(226, 206, 150, 255), anchor="mm")
d.text((W / 2, 120), "Tabula Stellarum Hogwartensis", font=f(84), fill=T, anchor="mm"); d.text((W / 2, 196), "gezeichnet von A. Sinistra  ·  Fettflecken von A. Filch", font=f(38), fill=T, anchor="mm")
for x, y, r in ((1010, 1120, 60), (1090, 1180, 34)): d.ellipse((x - r, y - r, x + r, y + r), outline=(90, 50, 20, 70), width=9)
im.save(os.path.join(Z, "assets", "bilder", "sternkarte.jpg"), quality=90)
print("Sterne ok", len(B))
