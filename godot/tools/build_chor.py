# Rüstungschor: Notenpult, Podest, Reiseharmonium, Notenzeichen → assets/env/chor.glb. Front +z, Boden y = 0.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
HIER = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HIER, "build_tiere.py")).read(); exec(src[src.index("def koerper"):src.index("def pferd")], globals())
j2 = open(os.path.join(HIER, "build_jahr2.py")).read(); exec(j2[j2.index("def ring"):j2.index("# ================= Auto")], globals())
ze = open(os.path.join(HIER, "build_zelt.py")).read(); exec(ze[ze.index("def tuch"):ze.index("def hering")], globals())
OUT = os.path.join(HIER, "..", "assets", "env", "chor.glb")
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


# ---- Notenpult: gedrechselte Säule, drei geschwungene Füße, Lyra aus Messing, aufgeschlagene Noten (Front +z = Dirigent)
lathe("s", (0, .16, 0), [(.0, 0), (.05, .01), (.06, .05), (.035, .10), (.028, .18), (.036, .30), (.024, .42), (.022, .62), (.034, .68), (.024, .74), (.022, .84), (0, .85)], HD, 20)
for a in (pi / 2, pi / 2 + 2.094, pi / 2 - 2.094):
    P = glatt([(.02 * C(a), .27, .02 * S(a)), (.12 * C(a), .25, .12 * S(a)), (.20 * C(a), .11, .20 * S(a)), (.27 * C(a), .035, .27 * S(a)), (.32 * C(a), .05, .32 * S(a))]); T(P, dicke([.024, .026, .022, .02, .026]), HD, 10)
nk = -.42                                 # Neigung des Pults
def pult(x, y, z=0): return (x, 1.08 + y * C(nk) - z * S(nk), y * S(nk) + z * C(nk))
for s in (-1, 1):
    T([pult(*p) for p in glatt([(0, -.06), (s * .12, -.05), (s * .19, .05), (s * .15, .17), (s * .12, .26), (s * .17, .34), (s * .23, .33)])], .011, "Messing", 8)
    T([pult(s * .30, -.09), pult(s * .30, .0, .0)], .008, "Messing", 6)
T([pult(-.33, -.09, .0), pult(.33, -.09, .0)], .010, "Messing", 8); T([pult(-.33, -.09, .055), pult(.33, -.09, .055)], .008, "Messing", 8)
for x in (-.33, -.11, .11, .33): T([pult(x, -.09, 0), pult(x, -.09, .055)], .006, "Messing", 6)
T([pult(-.16, .15), pult(.16, .15)], .007, "Messing", 6)
for x in (-.06, -.02, .02, .06): T([pult(x, -.05), pult(x, .15)], .0025, "Messing", 5)
for s in (-1, 1):                         # zwei Notenblätter, leicht gewölbt
    bm = bmesh.new(); G = []
    for i in range(9):
        u = i / 8; G.append([bm.verts.new(V(*pult(s * (.004 + u * .225), -.07 + v * .33, .018 + .022 * S(u * pi) * (1 - .3 * v)))) for v in (0, .5, 1)])
    for i in range(8):
        for j in range(2):
            q = [G[i][j], G[i + 1][j], G[i + 1][j + 1], G[i][j + 1]]; f = bm.faces.new(q if s > 0 else q[::-1]); f.smooth = True
    obj("bl", bm, "Papier")
    for r in range(5):
        for l in range(4):
            y = .22 - r * .062 - l * .008; T([pult(s * (.02 + u * .19 / 6), y, .0215 + .022 * S((.02 + u * .19 / 6) / .23 * pi) * .87) for u in range(7)], .0008, "Lack_Schwarz", 3)
        for n in range(6): x = .035 + n * .03 + R(-.004, .004); y = .214 - r * .062 - R(0, .02); ei(*pult(s * x, y, .0235 + .022 * S(x / .23 * pi) * .87), .0042, "Lack_Schwarz", (1, .8, .4), 1); T([pult(s * x + .004, y, .0235 + .022 * S(x / .23 * pi) * .87), pult(s * x + .004, y + .022, .0235 + .022 * S(x / .23 * pi) * .87)], .0008, "Lack_Schwarz", 3)
prop("Notenpult")
# ---- Podest: rund, eine Stufe, Teppich
lathe("p", (0, 0, 0), [(.78, 0), (.78, .02), (.75, .035), (.74, .10), (.76, .115), (.76, .14), (.74, .15), (.0, .15)], HD, 48); lathe("te", (0, .15, 0), [(.70, 0), (.70, .008), (.68, .012), (0, .012)], "Teppich_Rot", 48)
for i in range(16): a = i * pi / 8; ei(.752 * C(a), .066, .752 * S(a), .014, "Messing", (1, 1, 1), 2)
prop("Dirigentenpodest")
# ---- Reiseharmonium auf Klappbeinen (Tasten zu +z)
B(0, .80, 0, .92, .30, .36, HD, .012); B(0, .965, -.02, .96, .03, .40, HD, .01); B(0, .70, .25, .92, .05, .16, HD, .01); B(-.45, .76, .25, .03, .10, .16, HD, .006); B(.45, .76, .25, .03, .10, .16, HD, .006)
for i in range(22): B(-.415 + i * .0395, .733, .255, .0375, .018, .13, "Lack_Creme", .003)
for i in range(21):
    if i % 7 not in (2, 6): B(-.395 + i * .0395, .75, .225, .020, .02, .075, "Lack_Schwarz", .004)
for i in range(5): cylx("rg", (-.32 + i * .16, .87, .19), .018, .03, "Lack_Creme", "z", 16, .004); cylx("rh", (-.32 + i * .16, .87, .178), .010, .03, "Messing", "z", 12)
for x in (-.30, -.10, .10, .30): B(x, .80, -.185, .16, .20, .01, HD, .004)
for s in (-1, 1):
    T([(s * .40, .66, .15), (s * .40, .02, -.17)], .017, HD, 8); T([(s * .40, .66, -.15), (s * .40, .02, .17)], .017, HD, 8); cylx("sch", (s * .40, .345, 0), .02, .06, "Messing", "x", 12)
    B(s * .12, .10, .10, .16, .018, .26, HD, .006); T([(s * .12, .12, .0), (s * .12, .66, -.05)], .006, "Messing", 6)
T([(-.40, .10, -.14), (.40, .10, -.14)], .012, HD, 8)
prop("Reiseharmonium")
# ---- Notenzeichen (0,3 m), fliegen beim Singen aus dem Helm
ei(0, .04, 0, .05, "Gold", (1.25, .85, .5), 3); T([(.055, .05, 0), (.055, .27, 0)], .007, "Gold", 8); T(glatt([(.055, .27, 0), (.09, .22, 0), (.12, .19, 0), (.11, .13, 0)]), dicke([.007, .012, .009, .003]), "Gold", 8); prop("Note_Achtel")
for s in (0, .15): ei(s, .04, 0, .046, "Gold", (1.25, .85, .5), 3); T([(s + .05, .05, 0), (s + .05, .26 + s * .2, 0)], .007, "Gold", 8)
o = B(.125, .272, 0, .16, .035, .016, "Gold", .004); prop("Note_Doppel")
export(OUT)
