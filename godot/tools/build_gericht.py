# „Einspruch!“: Gerichtssaal des Zaubergamots und Umbridges Büro → assets/env/gericht.glb. Front +z, Boden y = 0.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
HIER = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HIER, "build_tiere.py")).read(); exec(src[src.index("def koerper"):src.index("def pferd")], globals())
j2 = open(os.path.join(HIER, "build_jahr2.py")).read(); exec(j2[j2.index("def ring"):j2.index("# ================= Auto")], globals())
ze = open(os.path.join(HIER, "build_zelt.py")).read(); exec(ze[ze.index("def tuch"):ze.index("def hering")], globals())
OUT = os.path.join(HIER, "..", "assets", "env", "gericht.glb")
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
random.seed(1996); R = random.uniform; pi = math.pi; C = math.cos; S = math.sin
T = lambda P, r, m, k=8, zu=False: tube("t", P, r, m, k, zu)
HD = "Holz_Dunkel"
def glatt(P, k=5):                      # Catmull-Rom durch die Punkte
    P = [Vector(p) for p in P]; Q = [P[0] * 2 - P[1]] + P + [P[-1] * 2 - P[-2]]; o = []
    for i in range(1, len(Q) - 2):
        a, b, c, d = Q[i - 1:i + 3]
        for j in range(k): t = j / k; o.append(tuple(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)))
    return o + [tuple(P[-1])]
def dicke(r, k=5): return [r[i] + (r[i + 1] - r[i]) * j / k for i in range(len(r) - 1) for j in range(k)] + [r[-1]]
def fuellung(x, y, z, w, h, m=HD):      # Rahmenfeld mit abgesetztem Spiegel
    B(x, y, z, w, h, .03, m, .006)
    for s in (-1, 1): B(x + s * (w / 2 - .035), y, z + .02, .07, h, .03, m, .008); B(x, y + s * (h / 2 - .035), z + .02, w, .07, .03, m, .008)
    B(x, y, z + .022, w - .26, h - .26, .03, m, .014)
def kette(P, r=.012, l=.05, m="Eisen"):  # Kettenglieder entlang einer Linie
    n = 0; V_ = [Vector(p) for p in P]; rest = 0
    for a, b in zip(V_, V_[1:]):
        d = b - a; L = d.length; d.normalize(); q = d.orthogonal().normalized(); w = d.cross(q); s = rest
        while s < L:
            c = a + d * s; e = q if n % 2 else w; T([tuple(c + d * C(t) * l * .72 + e * S(t) * l * .42) for t in [i * pi / 6 for i in range(13)]], r, m, 6); s += l * 1.02; n += 1
        rest = s - L

# ---- Richterbank: 6,4 m breit, Podest 1,5 m hoch, Mitte erhöht
B(0, .06, -.9, 6.6, .12, 2.4, HD, .02)
for i in range(6): fuellung(-2.62 + i * 1.05, .82, .22, 1.0, 1.32)
B(0, 1.53, -.02, 6.5, .08, .66, HD, .02); B(0, 1.46, .16, 6.4, .06, .30, HD, .02)
for s in (-1, 1):
    B(s * 3.2, .82, -.8, .08, 1.36, 2.1, HD, .012)
    for x in (3.18, 1.09): lathe("sl", (s * x, .12, .30), [(.07, 0), (.085, .04), (.05, .10), (.058, .3), (.05, 1.1), (.08, 1.2), (.06, 1.26), (.09, 1.33)], HD, 14)
fuellung(0, 1.95, .24, 2.0, .72); B(0, 2.34, .04, 2.2, .07, .72, HD, .02); B(0, 1.5, -.9, 6.3, .08, 1.7, HD, .01)
for s in (-1, 1): B(s * 1.0, 1.95, -.1, .06, .74, .62, HD, .01)
for i in range(9): ei(-.84 + i * .21, 2.27, .285, .018, "Messing", (1, 1, .5), 2)
prop("Richterbank")
# ---- Wappen: Waage an der Wand (2,6 m)
T([(1.25 * C(a), 1.3 + 1.25 * S(a), 0) for a in [i * pi / 32 for i in range(65)]], .045, "Messing", 10); T([(1.12 * C(a), 1.3 + 1.12 * S(a), 0) for a in [i * pi / 32 for i in range(65)]], .018, "Messing", 8)
lathe("ws", (0, .42, .02), [(.20, 0), (.22, .03), (.07, .10), (.035, .2), (.045, .6), (.03, .7), (.03, 1.25), (.06, 1.32), (.02, 1.4)], "Messing", 16)
T([(-.78, 1.55, .02), (-.4, 1.66, .02), (0, 1.62, .02), (.4, 1.66, .02), (.78, 1.55, .02)], [.012, .03, .036, .03, .012], "Messing", 10); ei(0, 1.90, .02, .07, "Messing", (1, 1, .7), 2)
for s in (-1, 1):
    for a in (0, 2.1, 4.2): T([(s * .78, 1.55, .02), (s * .78 + .24 * C(a), .98, .02 + .16 * S(a))], .006, "Messing", 6)
    lathe("sc", (s * .78, .90, .02), [(.0, 0), (.14, .02), (.24, .07), (.27, .10), (.25, .10), (.12, .04), (0, .03)], "Messing", 20)
prop("Waage_Wappen")
# ---- Kettenstuhl
for sx in (-1, 1):
    for sz in (-1, 1): B(sx * .34, .26, sz * .30, .11, .52, .11, HD, .012); ei(sx * .34, .04, sz * .30, .075, HD, (1, .6, 1), 2)
    B(sx * .34, .70, .0, .10, .06, .74, HD, .02); B(sx * .34, .60, .30, .08, .18, .08, HD, .01); B(sx * .34, 1.05, -.32, .10, 1.10, .10, HD, .012); lathe("kn", (sx * .34, 1.6, -.32), [(.05, 0), (.03, .03), (.055, .09), (.03, .15), (.004, .19)], HD, 12)
    T([(sx * .34 + .075 * C(t), .735, .22 + .06 * S(t)) for t in [i * pi / 8 for i in range(17)]], .013, "Eisen", 8)
    kette([(sx * .40, .74, .22), (sx * .47, .45, .26), (sx * .44, .12, .30), (sx * .52, .03, .42), (sx * .62, .02, .50)])
B(0, .50, 0, .78, .07, .72, HD, .015); B(0, 1.06, -.34, .60, 1.0, .05, HD, .012); B(0, 1.60, -.33, .74, .10, .09, HD, .02)
for i in range(5): B(-.22 + i * .11, 1.06, -.31, .05, .86, .03, HD, .01)
kette([(-.30, .92, -.27), (-.1, .80, -.12), (.1, .78, -.10), (.30, .92, -.27)])
prop("Kettenstuhl")
# ---- Zeugenstand: halbrundes Geländer mit Pult
N = 9
for i in range(N + 1):
    a = pi * (i / N); x, z = -.80 * C(a), .62 * S(a); lathe("dk", (x, .10, z), [(.03, 0), (.045, .04), (.022, .1), (.04, .36), (.022, .62), (.036, .70), (.028, .76)], HD, 10)
T([(-.80 * C(pi * i / 24), .90, .62 * S(pi * i / 24)) for i in range(25)], .042, HD, 10); T([(-.80 * C(pi * i / 24), .13, .62 * S(pi * i / 24)) for i in range(25)], .03, HD, 8)
pl = [(-.95 * C(pi * i / 20), .76 * S(pi * i / 20)) for i in range(21)]; loft([[(x, y, z) for x, z in pl] for y in (0, .10)], HD, 30); B(0, .05, -.18, 1.9, .10, .40, HD, .01)
o = B(0, 1.02, .60, .56, .03, .38, HD, .008); rot(o, x=.35); B(0, .95, .60, .12, .12, .10, HD, .01)
prop("Zeugenstand")
# ---- Anwaltstisch (1,7 m): Verteidigung wackelt, Anklage ordentlich
B(0, .76, 0, 1.7, .05, .72, HD, .012); B(0, .69, 0, 1.56, .10, .60, HD, .006); fuellung(0, .40, .31, 1.5, .52)
for sx in (-1, 1):
    for sz in (-1, 1): lathe("ab", (sx * .74, 0, sz * .28), [(.03, 0), (.045, .03), (.028, .08), (.045, .3), (.035, .5), (.05, .66)], HD, 12)
prop("Anwaltstisch")
# ---- Zuschauerbank (3 m) mit Rückenlehne
for sx in (-1.45, 0, 1.45):
    pts = [(-.24, 0), (.22, 0), (.22, .42), (-.12, .44), (-.24, .95), (-.29, .95), (-.29, 0)]; prism("wa", [(z, y) for z, y in pts], .05, HD, axis="x", loc=(sx, 0, 0)) if False else None
    B(sx, .21, -.02, .05, .42, .44, HD, .008); o = B(sx, .70, -.22, .05, .56, .06, HD, .008); rot(o, x=-.12)
B(0, .44, .0, 3.0, .04, .46, HD, .012); o = B(0, .78, -.235, 3.0, .34, .03, HD, .01); rot(o, x=-.12); B(0, .98, -.27, 3.04, .05, .06, HD, .014)
prop("Zuschauerbank")
# ---- Richterhammer mit Klotz
lathe("kl", (0, 0, 0), [(.085, 0), (.09, .01), (.09, .03), (.075, .04), (0, .042)], HD, 24); prop("Hammerklotz")
cylx("hk", (0, 0, .0), .034, .11, HD) if "cylx" in globals() else None
for s in (-1, 1): T([(s * .030, 0, 0), (s * .042, 0, 0)], .0365, "Messing", 20)
T([(0, 0, 0), (0, 0, -.14), (0, 0, -.27)], [.010, .013, .009], HD, 10); prop("Richterhammer")
# ---- Hutschachtel mit Schleife (∅ 42 cm) und Deckel
lathe("hs", (0, 0, 0), [(0, .004), (.205, .004), (.21, .01), (.21, .26), (.202, .26), (.202, .012), (0, .012)], "Karton_Rosa", 48)
for a in (0, pi / 2, pi, -pi / 2): o = B(.2115 * S(a), .13, .2115 * C(a), .035, .26, .003, "Seide_Rosa", .001); rot(o, y=a)
for i in range(6): a = .4 + i * pi / 3; ei(.21 * S(a), .20, .21 * C(a), .007, "Dunkel", (1, 1, .4), 1)
prop("Hutschachtel")
lathe("hd", (0, 0, 0), [(0, .052), (.20, .052), (.218, .045), (.22, .0), (.214, .0), (.212, .042), (0, .046)], "Karton_Rosa", 48)
B(0, .0535, 0, .44, .003, .035, "Seide_Rosa", .001); B(0, .0537, 0, .035, .003, .44, "Seide_Rosa", .001)
for s in (-1, 1):
    tuch(lambda u, v, s=s: (s * (.012 + .13 * S(u * pi) ** .7 * (.4 + .6 * u) * 1.0), .06 + .055 * S(u * 2 * pi) * (1 if u < .5 else .5) + .012 * S(v * 9), (v - .5) * (.05 + .05 * S(u * pi))), 24, 6, "Seide_Rosa", 70)
    tuch(lambda u, v, s=s: (s * (.01 + .13 * u), .058 + .010 * S(u * 7) * (1 - u), .02 + .09 * u + (v - .5) * .035), 14, 3, "Seide_Rosa", 70)
ei(0, .072, 0, .024, "Seide_Rosa", (1, .8, 1), 2); prop("Hutschachtel_Deckel")
# ---- Rosa Schreibtisch mit Deckchen
B(0, .745, 0, 1.5, .045, .75, "Lack_Creme", .014); B(0, .66, 0, 1.40, .13, .66, "Lack_Creme", .01)
for sx in (-1, 1):
    for sz in (-1, 1): T(glatt([(sx * .66, .62, sz * .28), (sx * .69, .45, sz * .31), (sx * .665, .2, sz * .295), (sx * .69, .02, sz * .32)]), dicke([.038, .032, .018, .024]), "Lack_Creme", 12)
    B(sx * .36, .66, .333, .58, .09, .012, "Lack_Creme", .006); ei(sx * .36, .66, .348, .014, "Gold_Geschirr", (1, 1, .8), 2)
def spitze(r, y, zack=18):
    return lambda u, v: ((r * v * (1 + .07 * abs(S(u * pi * zack)) * v ** 6)) * C(u * 2 * pi), y + .0012 * S(v * 40), (r * v * (1 + .07 * abs(S(u * pi * zack)) * v ** 6)) * S(u * 2 * pi))
tuch(spitze(.27, .771), 144, 8, "Spitze_Weiss", 80); prop("Schreibtisch_Rosa")
tuch(spitze(.17, .003, 14), 112, 6, "Spitze_Weiss", 80); prop("Spitzendecke")
# ---- Teegeschirr: Kanne, Tasse mit viel Zucker
lathe("ka", (0, 0, 0), [(.0, .004), (.05, .004), (.045, .012), (.064, .024), (.078, .044), (.086, .064), (.088, .084), (.083, .106), (.072, .127), (.055, .143), (.045, .15), (0, .15)], "Porzellan_Rosa", 32); lathe("kd", (0, .148, 0), [(.048, 0), (.044, .012), (.02, .024), (.008, .03), (.013, .042), (0, .05)], "Porzellan_Rosa", 24)
T(glatt([(.075, .06, 0), (.115, .085, 0), (.13, .12, 0), (.155, .145, 0)]), dicke([.018, .014, .010, .009]), "Porzellan_Rosa", 12); T(glatt([(-.075, .11, 0), (-.115, .125, 0), (-.13, .09, 0), (-.11, .055, 0), (-.08, .05, 0)]), .007, "Gold_Geschirr", 8); T([(.0465 * C(a), .149, .0465 * S(a)) for a in [i * pi / 16 for i in range(33)]], .0025, "Gold_Geschirr", 6); prop("Teekanne_Rosa")
lathe("ut", (0, 0, 0), [(0, .004), (.03, .004), (.07, .014), (.072, .017), (.03, .009), (0, .009)], "Porzellan_Rosa", 28); lathe("ta", (0, .008, 0), [(0, .0), (.022, 0), (.02, .006), (.028, .013), (.036, .026), (.041, .042), (.043, .056), (.040, .056), (.036, .034), (.026, .018), (0, .012)], "Porzellan_Rosa", 28)
cyl("te", (0, .052, 0), .0385, .002, "Tee", 24) if "cyl" in globals() else None
T(glatt([(.04, .058, 0), (.062, .054, 0), (.060, .036, 0), (.036, .034, 0)]), .0035, "Gold_Geschirr", 6); prop("Teetasse_Rosa")
# ---- Zierteller (Rand; das Bild setzt das Spiel davor, ∅ 30 cm; Rückseite z = 0)
o = lathe("zt", (0, 0, 0), [(0, 0), (.09, 0), (.14, .012), (.152, .018), (.150, .022), (.128, .016), (.12, .013), (0, .013)], "Porzellan_Rosa", 48); rot(o, x=pi / 2)
T([(.151 * C(a), .151 * S(a), .020) for a in [i * pi / 24 for i in range(49)]], .0028, "Gold_Geschirr", 6); prop("Zierteller")
# ---- Vase mit Trockenblumen
lathe("va", (0, 0, 0), [(0, .003), (.045, .003), (.05, .01), (.075, .08), (.065, .15), (.03, .21), (.045, .25), (.040, .25), (.024, .21), (.0, .20)], "Porzellan_Rosa", 28)
for i in range(26):
    a, n = R(0, 2 * pi), R(.05, .55); h = R(.42, .60); P = [(0, .2, 0), (n * .10 * C(a), .33, n * .10 * S(a)), (n * .28 * C(a), h, n * .28 * S(a))]; T(P, .0018, "Halm_Trocken", 4)
    for j in range(5): b = R(0, 6.3); ei(P[2][0] + .016 * C(b), h + R(-.012, .016), P[2][2] + .016 * S(b), .014, ("Bluete_Alt", "Bluete_Alt_2")[i % 2], (1, .8, 1), 1)
prop("Vase_Trocken")
# ---- Beweise: Feder (gerade abgeschnitten), Zahnkarte, Quittung, Dienstbuch, Gipsabdruck eines Absatzes
def feder(m1, m2, l=.26, dx=0, dz=0, w=0):
    def f(u, v): b = .034 * S(min(1, max(0, (v - .12) / .88)) * pi) ** .55 * (1 - .35 * v); x = (u - .5) * 2 * b; return (-x + .03 * v * v, .004 + .010 * v + .006 * (1 - abs(2 * u - 1)), (v - .5) * l)
    o = tuch(f, 10, 40, m1, 60); return o
feder("Feder_Eule", 0); T([(0.0, .008, -.13), (.004, .012, 0), (.03, .02, .13)], [.0032, .0024, .0008], "Zahn", 6)
for i in range(4): ei(R(-.012, .022), .016, -.05 + i * .045, .014, "Feder_Eule_Dunkel", (1.5, .15, .5), 1)
prop("Feder_Hermes")
def blatt(w, h, m="Papier", rolle=.03): return tuch(lambda u, v: ((u - .5) * w, .003 + rolle * max(0, abs(2 * v - 1) - .8) ** 1.5 * 4 + .002 * S(u * 5 + v * 7), (v - .5) * h), 10, 24, m, 70)
blatt(.16, .24)
for i in range(9): B(R(-.015, .0), .0065, -.075 + i * .017, .10 - .03 * (i % 3), .0006, .0035, "Dunkel", .0002)
B(0, .0065, -.098, .07, .0006, .010, "Seide_Rosa", .0002); prop("Quittung")
blatt(.22, .17)
for i in range(16):
    a = pi * (i + .5) / 16; x, z = .075 * C(a), -.02 + .055 * S(a)
    (B(x, .007, z, .009, .001, .011, "Zahn", .001) if i in (2, 7, 11, 13) else T([(x - .004, .0068, z - .004), (x + .004, .0068, z + .004)], .0008, "Dunkel", 4))
prop("Zahnkarte")
B(0, .006, 0, .24, .012, .32, "Leder_Braun", .004); B(0, .034, .0, .228, .044, .305, "Buchblock", .004); B(0, .062, 0, .24, .012, .32, "Leder_Braun", .004); B(-.118, .034, 0, .012, .066, .32, "Leder_Braun", .006)
B(.02, .0685, -.05, .13, .001, .07, "Papier", .0004); B(.02, .0692, -.055, .09, .0006, .006, "Dunkel", .0002); B(.02, .0692, -.04, .07, .0006, .006, "Dunkel", .0002); prop("Dienstbuch")
B(0, .012, 0, .20, .024, .16, "Gips", .010); ei(0, .024, -.028, .030, "Dunkel", (1, .10, 1.1), 2)
for s in (-1, 1): ei(s * .026, .024, .035, .020, "Dunkel", (1.4, .10, .9), 2)
ei(0, .024, .035, .009, "Dunkel", (1, .12, 1), 1); prop("Absatzabdruck")
export(OUT)
