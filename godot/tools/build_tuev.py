# Besen-Hauptuntersuchung → assets/env/tuev.glb
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "tuev.glb")
random.seed(77); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos
B = lambda x, y, z, w, h, d, m, b=0.01: box("b", (x, y, z), (w, h, d), m, b)
def rute(yb, r0, wild, n, m="Reisig"):      # Reisigbündel um die y-Achse: Bund bei yb, Spitzen nach unten
    for k in range(n):
        a = R(0, 2 * pi); r = r0 * math.sqrt(R(0.05, 1)); q = r * R(1.5, 2.5) + R(0, wild); l = R(0.40, 0.56)
        w = R(-0.5, 0.5) * wild * 4
        tube("rs", [(C(a) * r * .8, yb + 0.05, S(a) * r * .8), (C(a) * r, yb - 0.02, S(a) * r), (C(a) * q * 1.05, yb - l * 0.5, S(a) * q * 1.05), (C(a + w) * q * .75, yb - l, S(a + w) * q * .75)], [0.0032, 0.0036, 0.0026, 0.0012], m, 5)
# ---- Schulbesen: krumm, geflickt, Fußrasten; Stiel entlang +y, Reisig unten (gleiche Lage wie „Besen“)
def krumm(y): return (0.022 * S(y * 3.1) + 0.012 * S(y * 7.3), y, 0.016 * C(y * 4.1) - 0.016)
P = [krumm(0.34 + i * 0.058) for i in range(24)]
tube("st", P, [0.0195 - 0.0045 * i / 23 + 0.0012 * S(i * 1.9) for i in range(24)], "Holz_Hell", 12)
for y in (0.92, 1.33):      # Aststummel
    c = krumm(y); tube("as", [c, (c[0] + 0.035, y + 0.03, c[2] + 0.012), (c[0] + 0.043, y + 0.046, c[2] + 0.012)], [0.010, 0.0085, 0.006], "Holz_Hell", 8)
for y0, n, m in ((1.12, 9, "Seil"), (0.72, 6, "Seil"), (1.52, 5, "Leder")):      # Flickwicklungen
    for k in range(n):
        c = krumm(y0 + k * 0.0085); lathe("wi", c, [(0.0165, -0.0042), (0.0235, 0), (0.0165, 0.0042)], m, 14)
rute(0.42, 0.036, 0.030, 170)
for y, r in ((0.41, 0.040), (0.36, 0.049), (0.31, 0.058)): lathe("bi", (0, y, 0), [(r - .004, -0.008), (r + 0.004, -0.004), (r + 0.006, 0), (r + 0.004, 0.004), (r - .004, 0.008)], "Messing_Alt" if y > .4 else "Seil", 20)
for s in (-1, 1):      # Fußrasten
    tube("fr", [(0, 0.52, -0.01), (s * 0.05, 0.53, 0.02), (s * 0.075, 0.56, 0.075), (s * 0.085, 0.565, 0.10), (s * 0.15, 0.565, 0.10)], 0.0055, "Eisen", 8)
cyl("mk", (krumm(1.60)[0], 1.60, krumm(1.60)[2]), 0.0185, 0.03, "Messing_Alt", 14)
prop("Schulbesen")
# ---- Prüfständer: Platz für sechs Besen, Tafel darüber
for x in (-1.25, 1.25):
    B(x, 1.44, -0.08, 0.10, 2.88, 0.10, "Holz_Dunkel", 0.012); B(x, 0.045, 0.0, 0.14, 0.09, 0.78, "Holz_Dunkel", 0.012)
    o = B(0, 0, 0, 0.07, 0.62, 0.06, "Holz_Dunkel", 0.008); rot(o, x=-0.62); o.location = V(x, 0.30, 0.14); B(x, 2.91, -0.08, 0.13, 0.05, 0.13, "Holz_Dunkel", 0.014)
B(0, 0.16, 0.10, 2.52, 0.05, 0.26, "Holz_Hell", 0.008); B(0, 0.215, 0.225, 2.52, 0.07, 0.03, "Holz_Dunkel", 0.006)
B(0, 1.22, -0.03, 2.52, 0.09, 0.05, "Holz_Hell", 0.008)
for k in range(6):
    x = -1.0 + k * 0.4
    for s in (-1, 1): tube("ga", [(x + s * 0.045, 1.22, -0.01), (x + s * 0.05, 1.22, 0.08), (x + s * 0.038, 1.235, 0.115)], [0.010, 0.0095, 0.007], "Holz_Dunkel", 8)
B(0, 2.50, -0.055, 2.36, 0.62, 0.035, "Holz_Dunkel", 0.008); B(0, 2.50, -0.034, 2.22, 0.50, 0.012, "Schiefer", 0.003)
for s in (-1, 1): B(0, 2.50 + s * 0.29, -0.03, 2.42, 0.055, 0.045, "Holz_Hell", 0.009); B(s * 1.18, 2.50, -0.03, 0.055, 0.62, 0.045, "Holz_Hell", 0.009)
B(0, 2.185, 0.012, 2.3, 0.02, 0.06, "Holz_Hell", 0.004)
for x, m in ((-0.7, "Kreide"), (-0.55, "Kreide")): cylx("kr", (x, 2.202, 0.015), 0.006, 0.07, m, "x", 8)
prop("Besenstaender")
# ---- Ring: gebogenes Holz mit Messingschellen und Wimpeln; Öffnung entlang z, Mitte im Ursprung
N = 56; RR = 2.35
tube("ho", [(C(2 * pi * i / N) * RR, S(2 * pi * i / N) * RR, 0) for i in range(N)], 0.062, "Ring_Holz", 14, True)
tube("li", [(C(2 * pi * i / N) * (RR - 0.074), S(2 * pi * i / N) * (RR - 0.074), 0) for i in range(N)], 0.030, "Ring_Licht", 10, True)
for k in range(8):
    a = 2 * pi * k / 8 + pi / 8; q = [(C(a + d) * RR, S(a + d) * RR, 0) for d in (-0.028, -0.014, 0, 0.014, 0.028)]; tube("sc", q, [0.069, 0.077, 0.079, 0.077, 0.069], "Messing", 16)
prop("Pruefring")
export(OUT)
