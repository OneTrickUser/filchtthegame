# Jahr 6 → assets/env/jahr6.glb: Kontrolltisch, Geheimnisdetektor („Rainer“), Todesser_Maske (mit Kapuze), Grabmal
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
D = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(D, "build_tiere.py")).read(); exec(src[src.index("def koerper"):src.index("def pferd")], globals())
src = open(os.path.join(D, "build_jahr3.py")).read(); exec(src[src.index("def netz"):src.index("# ================= Dementor")], globals())
OUT = os.path.join(D, "..", "assets", "env", "jahr6.glb")
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
random.seed(66); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos

# Tisch 1,8 × 0,8 × 0,78
for i in range(4): B(-.0 , .765, -.30 + i * .2, 1.80, .035, .192, "Holz_Dunkel", .008)
for sx in (-1, 1):
    for sz in (-1, 1): lathe("be", (sx * .78, 0, sz * .30), [(.0, 0), (.03, 0), (.036, .04), (.026, .10), (.032, .30), (.044, .42), (.030, .52), (.04, .60), (.04, .745), (0, .745)], "Holz_Dunkel", 20)
    B(sx * .78, .68, 0, .05, .11, .56, "Holz_Dunkel", .006)
for sz in (-1, 1): B(0, .68, sz * .30, 1.52, .11, .035, "Holz_Dunkel", .006)
B(0, .20, 0, 1.50, .05, .05, "Holz_Dunkel", .008); [B(s * .78, .20, 0, .05, .05, .56, "Holz_Dunkel", .008) for s in (-1, 1)]
prop("Kontrolltisch")

# Rainer: Messingstab mit Ringantenne, Glasauge, Zeigeruhr (Griff im Ursprung, zeigt nach +y)
tube("gr", [(0, -.10, 0), (0, .10, 0)], .017, "Leder_Braun", 12); cylx("kn", (0, -.11, 0), .024, .03, "Messing", "y", 18, .006); cylx("kr", (0, .11, 0), .026, .024, "Messing", "y", 18, .005)
tube("st", [(0, .12, 0), (0, .52, 0)], .009, "Messing", 10); [lathe("wu", (0, .20 + i * .07, 0), [(.009, -.01), (.018, 0), (.009, .01)], "Messing", 16) for i in range(4)]
cylx("uh", (0, .16, .022), .042, .022, "Messing", "z", 26, .004); cylx("zi", (0, .16, .034), .035, .002, "Pergament_Amt", "z", 26, .0005); B(.008, .168, .037, .004, .034, .002, "Maske_Schwarz", .0005)
ei(0, .56, 0, .036, "Rainer_Glas", (1, 1, 1), 3)
for r in (.062, .10, .138): tube("ri", [(C(a) * r, .56 + S(a) * r * .9, 0) for a in [2 * pi * i / 36 for i in range(36)]], .0045, "Messing", 6, True)
for i in range(6): a = i * pi / 3; tube("sp", [(C(a) * .036, .56 + S(a) * .036, 0), (C(a) * .150, .56 + S(a) * .136, 0)], .003, "Messing", 6); ei(C(a) * .155, .56 + S(a) * .14, 0, .008, "Messing", (1, 1, 1), 2)
tube("dr", [(.02, .14, 0), (.05, .24, .01), (.02, .34, 0), (.045, .44, -.01), (.0, .52, 0)], .003, "Siegel_Rosa", 5)
prop("Geheimnisdetektor")

# Maske (Blick +z, Ursprung Nasenwurzel) + Kapuze um den Kopf
L = []
for v in range(15):
    y = .11 - .235 * v / 14; w = .082 * (1 - .42 * max(0, (v - 6) / 8) ** 1.7) * (.80 + .20 * min(1, v / 3)); r = []
    for u in range(19):
        k = -1 + u / 9.0; x = k * w; z = .040 * (1 - k * k) ** .6
        z += .026 * math.exp(-(x / .013) ** 2) * math.exp(-((y + .032) / .032) ** 2)      # Nase
        for s in (-1, 1): z -= .020 * math.exp(-((x - s * .033) / .017) ** 2 - ((y - .008) / .011) ** 2)      # Augenhöhlen
        z += .006 * math.exp(-((abs(x) - .05) / .014) ** 2 - ((y + .03) / .02) ** 2) - .006 * math.exp(-(x / .02) ** 2 - ((y + .078) / .005) ** 2)
        r.append((x, y, z))
    L.append(r)
netz([r[::-1] for r in L], "Maske_Silber", zu=False, winkel=60)
for s in (-1, 1):
    ei(s * .033, .008, .028, .012, "Maske_Schwarz", (1.45, .62, .5), 2)
    for q in range(3): tube("zi", [(s * (.012 + q * .01), .09 - q * .012, .046 - q * .004), (s * (.035 + q * .009), .060 - q * .02, .037 - q * .004), (s * (.058 + q * .003), .045 - q * .03, .024)], .0018, "Maske_Silber", 5)
for i in range(7): x = -.018 + i * .006; tube("gi", [(x, -.072, .046), (x, -.088, .043)], .0011, "Maske_Schwarz", 4)
L = []
for v in range(13):
    a = pi * (.02 + .60 * v / 12); r = []        # Haube: von der Stirn über den Kopf bis in den Nacken
    for u in range(25):
        b = -pi * .5 + pi * u / 24; rx = .150 + .012 * S(v * 1.1); y = .02 + .155 * C(b) * (1 - .10 * v / 12) - (.20 * abs(S(b)) ** 3); z = .050 - .30 * v / 12 ** 1.0
        fl = 1 + .05 * noise.noise(Vector((u * .4, v * .5, 2)))
        r.append((S(b) * rx * fl * (1 - .30 * (v / 12) ** 2.5), y * (1 - .55 * (v / 12) ** 3) , z))
    L.append(r)
netz(L, "Kapuze", zu=False, winkel=80); netz([[(p[0] * .97, p[1] - .006, p[2]) for p in r] for r in L][:4], "Kapuze", zu=False, winkel=80)
prop("Todesser_Maske")

# Weißes Grabmal: Stufensockel, Sarkophag mit Profil, Inschriftplatte, Blumen
B(0, .07, 0, 3.4, .14, 1.9, "Grabmarmor", .02); B(0, .20, 0, 3.0, .14, 1.5, "Grabmarmor", .02)
for (y, h, w, d) in ((.31, .09, 2.62, 1.14), (.375, .05, 2.54, 1.06), (.68, .58, 2.40, .94), (.99, .05, 2.52, 1.04), (1.05, .09, 2.64, 1.16)): B(0, y, 0, w, h, d, "Grabmarmor", .012)
netz([[(x * f, 1.09 + h, z * f2) for x, z in ((-1.27, -.53), (1.27, -.53), (1.27, .53), (-1.27, .53))][::-1] for f, f2, h in ((1, 1, 0), (.985, .97, .06), (.90, .72, .17), (.84, .30, .23), (.001, .001, .235))], "Grabmarmor", winkel=20)
for s in (-1, 1):
    for x in (-1.17, 1.17): lathe("sa", (x, .40, s * .49), [(.055, 0), (.055, .03), (.036, .05), (.034, .48), (.055, .52), (.055, .56), (0, .56)], "Grabmarmor", 20)
    B(0, .68, s * .478, 1.9, .40, .02, "Grabmarmor", .008); B(0, .68, s * .49, 1.7, .012, .004, "Gold_Glanz", .001); B(0, .52, s * .49, 1.7, .006, .004, "Gold_Glanz", .001); B(0, .84, s * .49, 1.7, .006, .004, "Gold_Glanz", .001)
for i in range(26):
    x, z = R(-1.3, 1.3), .95 + R(-.12, .2); h = R(.02, .05); m = ("Bluete_Weiss", "Bluete_Weiss", "Bluete_Rosa")[i % 3]; a0 = R(0, 6)
    tube("st", [(x, .15 + h, z), (x + R(-.1, .1), .16 + h, z + R(.12, .25))], .004, "Schilf", 5)
    for k in range(7): a = a0 + k * 2 * pi / 7; netz([[(x + C(a) * .055 * t - S(a) * w * .016 * S(pi * min(1, .15 + t * .85)), .155 + h + .03 * t, z + S(a) * .055 * t + C(a) * w * .016 * S(pi * min(1, .15 + t * .85))) for w in (-1, 0, 1)] for t in (0, .3, .6, .85, 1)], m, zu=False)
prop("Grabmal")
export(OUT); print("OK", OUT)
