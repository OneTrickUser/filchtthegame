# Jahr 5 → assets/env/jahr5.glb: Erlass (Rahmen), Floß, Stakstange, Seerose, Rohrkolben, Moosklumpen, Katzenteller, Rakete, Feuerrad,
# Nasch-und-Schwänz-Schachtel, Teetasse, Rosa Sessel, Anstellleiter, Hammer
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
D = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(D, "build_tiere.py")).read(); exec(src[src.index("def koerper"):src.index("def pferd")], globals())
src = open(os.path.join(D, "build_jahr3.py")).read(); exec(src[src.index("def netz"):src.index("# ================= Dementor")], globals())
OUT = os.path.join(D, "..", "assets", "env", "jahr5.glb")
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
random.seed(55); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos

# Erlass: 0,9 × 1,15, hängt an der Wand (Rückseite z = 0, Blick +z, Ursprung Mitte)
B(0, 0, .012, .84, 1.09, .02, "Holz_Dunkel", .004); B(0, 0, .026, .76, 1.01, .012, "Pergament_Amt", .003)
for s in (-1, 1): B(s * .42, 0, .03, .075, 1.15, .055, "Holz_Dunkel", .018); B(0, s * .54, .03, .90, .075, .055, "Holz_Dunkel", .018); B(s * .375, 0, .045, .014, 1.01, .02, "Messing", .005); B(0, s * .495, .045, .76, .014, .02, "Messing", .005)
for sx in (-1, 1):
    for sy in (-1, 1): cylx("ro", (sx * .42, sy * .54, .062), .024, .012, "Messing", "z", 14, .003)
cylx("si", (.24, -.38, .036), .062, .014, "Siegel_Rosa", "z", 24, .005); [B(.24 + q * .035, -.47, .034, .032, .11, .004, "Siegel_Rosa", .001) for q in (-.6, .6)]
for s in (-1, 1): tube("ke", [(s * .3, .56, .012), (0, .74, .008)], .006, "Messing", 6)
prop("Erlass")

# Floß: Stämme mit Tauen (2,2 breit × 3,2 lang, Oberkante ~0,2), Fähnchen „Hausmeister“ und Kiste
for i in range(8):
    x = -.98 + i * .28; r = R(.125, .15); L = 1.6 + R(-.12, .12); n = 16; q = []
    for j in range(13): z = -L + 2 * L * j / 12; rr = r * (1 + .05 * noise.noise(Vector((i * 3, z * 2, 0)))); q.append([(x + C(a) * rr, .07 + S(a) * rr, z) for a in [-2 * pi * k / n for k in range(n)]])
    netz([[(x, .07, -L)] * n] + q + [[(x, .07, L)] * n], "Bohle", winkel=50)
for z in (-1.15, 0, 1.15):
    B(0, .215, z, 2.25, .05, .14, "Bohle", .015)
    for i in range(8): x = -.98 + i * .28; tube("ta", [(x - .15, .06, z - .05), (x - .10, .25, z - .03), (x + .10, .25, z + .03), (x + .15, .06, z + .05)], .017, "Seil", 6)
tube("ma", [(.92, .2, -1.35), (.92, 1.75, -1.35)], .028, "Bohle", 8); netz([[(.92 - .62 * u, 1.72 - .42 * v - .05 * u, -1.35 + .06 * S(u * 7)) for u in [k / 12 for k in range(13)]] for v in (0, .5, 1)], "Fahne_Rosa", zu=False, winkel=80); prop("Floss")
tube("sg", [(0, -1.4, 0), (.01, 0, .01), (0, 1.5, 0)], .026, "Bohle", 10); prop("Stakstange")

# Sumpfpflanzen
for i in range(3):
    c = (R(-.28, .28), R(-.28, .28)); r = R(.20, .30); a0 = R(0, 6.28); n = 30
    netz([[(c[0], .012, c[1])] * n, [(c[0] + C(a0 + .16 + t * 5.96) * r, .014 + .018 * S(t * 25) ** 2, c[1] + S(a0 + .16 + t * 5.96) * r) for t in [k / (n - 1) for k in range(n)]]], "Seerosenblatt", zu=False)
for ring, (r, h, k, m) in enumerate(((.10, .05, 9, "Bluete_Weiss"), (.075, .08, 8, "Bluete_Weiss"), (.045, .10, 6, "Bluete_Rosa"))):
    for i in range(k): a = 2 * pi * i / k + ring * .3; netz([[(C(a) * r * t + (-S(a)) * w * .034 * S(pi * min(1, .15 + t * .9)), .02 + h * t ** .7, S(a) * r * t + C(a) * w * .034 * S(pi * min(1, .15 + t * .9))) for w in (-1, 0, 1)] for t in [q / 6 for q in range(7)]], m, zu=False, winkel=80)
ei(0, .06, 0, .02, "Obst_Gelb", (1, .8, 1), 2); prop("Seerose")
for i in range(9):
    a = R(0, 6.28); r = R(.02, .22); x, z = C(a) * r, S(a) * r; h = R(.9, 1.7); nx, nz = R(-.18, .18), R(-.18, .18)
    if i < 5: tube("st", [(x, 0, z), (x + nx * .4, h * .55, z + nz * .4), (x + nx, h, z + nz)], .009, "Schilf", 6); koerper([[(x + nx * 1.0, h - .02, z + nz, .026), (x + nx * 1.12, h + .17, z + nz * 1.12, .026)]], "Kolben", .008, 2, .7); tube("sp", [(x + nx * 1.12, h + .18, z + nz * 1.12), (x + nx * 1.2, h + .28, z + nz * 1.2)], .004, "Schilf", 5)
    for q in range(3): b = R(0, 6.28); l = R(.7, 1.4); straehne([(x + C(b) * .30 * t * t, l * t * (1 - .22 * t), z + S(b) * .30 * t * t) for t in [k / 6 for k in range(7)]], .030, .004, "Schilf", (-S(b), 0, C(b)))
prop("Rohrkolben")
k = koerper([[(R(-.3, .3), .02 + R(0, .10), R(-.3, .3), R(.10, .20))] for _ in range(9)], "Moos", .022, 3, .5, rau=.03); prop("Moosklumpen")

# Katzenteller (hängt, Blick +z), Tasse, Hammer, Leiter
o = lathe("te", (0, 0, 0), [(0, .006), (.10, .006), (.115, .012), (.165, .030), (.17, .034), (.165, .036), (.112, .020), (.098, .013), (0, .013)], "Porzellan_Rosa", 48); rot(o, x=pi / 2)
cylx("bi", (0, 0, .0145), .097, .002, "Katzenbild", "z", 40, .0005); tube("gr", [(C(a) * .168, S(a) * .168, .035) for a in [2 * pi * i / 48 for i in range(48)]], .003, "Gold_Glanz", 6, True); prop("Katzenteller")
lathe("ta", (0, 0, 0), [(0, 0), (.028, 0), (.03, .008), (.022, .012), (.045, .04), (.055, .075), (.057, .082), (.052, .08), (.041, .042), (0, .02)], "Porzellan_Rosa", 32); tube("hk", [(.052, .066, 0), (.082, .064, 0), (.08, .035, 0), (.045, .036, 0)], .005, "Gold_Glanz", 8); lathe("un", (0, -.012, 0), [(0, 0), (.05, 0), (.09, .012), (.088, .015), (.05, .005), (0, .005)], "Porzellan_Rosa", 36); prop("Teetasse")
tube("st", [(0, -.30, 0), (0, .02, 0)], .016, "Holz_Dunkel", 10); cylx("ko", (0, .03, .01), .032, .13, "Kanone_Eisen", "z", 16, .006); prop("Hammer")
for s in (-1, 1): tube("ho", [(s * .27, 0, .75), (s * .23, 3.3, .06)], .032, "Bohle", 8)
for i in range(10): t = (i + .7) / 10.4; cylx("sp", (0, 3.3 * t, .75 - .69 * t), .020, .52 - .06 * t, "Bohle", "x", 10, .003)
prop("Anstellleiter")

# Rakete, Feuerrad (Scheibe um z), Naschschachtel, rosa Sessel
cylx("ra", (0, .20, 0), .045, .30, "Raketenpapier", "y", 20, .004); lathe("sp", (0, .35, 0), [(.062, 0), (.03, .06), (0, .13)], "Obst_Rot", 20); tube("st", [(.045, .3, 0), (.045, -.55, 0)], .009, "Bohle", 6); [tube("ri", [(C(a) * .046, y, S(a) * .046) for a in [2 * pi * i / 20 for i in range(20)]], .004, "Gold_Glanz", 5, True) for y in (.08, .20, .32)]; tube("lu", [(0, .05, 0), (-.02, -.02, 0), (-.05, -.05, .02)], .004, "Seil", 5); prop("Rakete")
for i in range(6): a = i * pi / 3; tube("ar", [(0, 0, 0), (C(a) * .30, S(a) * .30, 0)], .014, "Bohle", 8); q = Vector((C(a) * .33, S(a) * .33, 0)); t = Vector((-S(a), C(a), 0)); tube("ko", [tuple(q - t * .11), tuple(q + t * .11)], .036, "Raketenpapier", 12)
cylx("na", (0, 0, 0), .05, .07, "Gold_Glanz", "z", 20, .008); tube("ri", [(C(a) * .26, S(a) * .26, 0) for a in [2 * pi * i / 40 for i in range(40)]], .009, "Obst_Rot", 6, True); prop("Feuerrad")
B(0, .035, 0, .34, .07, .24, "Schachtel_Lila", .008); de = B(0, 0, 0, .34, .012, .24, "Schachtel_Lila", .004); rot(de, x=-1.25); de.location = V(0, .175, -.16)
for i in range(4):
    for j in range(3): ei(-.12 + i * .08, .078, -.07 + j * .07, .028, ("Schokolade", "Obst_Rot", "Obst_Gelb", "Moos")[(i + j) % 4], (1, .7, 1), 2)
prop("Naschschachtel")
B(0, .30, 0, .78, .26, .74, "Plueschrosa", .09); B(0, .50, .03, .60, .16, .62, "Plueschrosa", .07); B(0, .82, -.32, .78, .92, .20, "Plueschrosa", .09)
for s in (-1, 1): B(s * .37, .56, .02, .17, .34, .72, "Plueschrosa", .075); [cylx("fu", (s * .30, .08, z), .03, .17, "Gold_Glanz", "y", 12, .006) for z in (-.28, .28)]
for i in range(3):
    for j in range(3): ei(-.2 + i * .2, .72 + j * .18, -.215, .016, "Gold_Glanz", (1, 1, .5), 2)
prop("Sessel_Rosa")
export(OUT); print("OK", OUT)
