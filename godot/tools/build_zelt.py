# Zeltplatz der Quidditch-Weltmeisterschaft („Platzwart“) → assets/env/zelt.glb. Front +z, Boden y = 0. „Zeltstoff“, „Fahnenstoff“ werden je Zelt umgefärbt.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "build_tiere.py")).read()
exec(src[src.index("def koerper"):src.index("def pferd")], globals())
j2 = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "build_jahr2.py")).read()
exec(j2[j2.index("def ring"):j2.index("# ================= Auto")], globals())
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "zelt.glb")
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
random.seed(94); R = random.uniform; pi = math.pi; C = math.cos; S = math.sin
T = lambda P, r, m, k=8, zu=False: tube("t", P, r, m, k, zu)
ST, ST2 = "Zeltstoff", "Zeltstoff_2"

def tuch(f, nu, nv, mat, knick=60, streifen=None):      # Stoffbahn aus f(u, v) in Godot-Koordinaten; UV in Metern
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap"); P = [[f(i / nu, j / nv) for i in range(nu + 1)] for j in range(nv + 1)]; L = [[bm.verts.new(V(*p)) for p in r] for r in P]
    lu = sum((Vector(P[nv // 2][i + 1]) - Vector(P[nv // 2][i])).length for i in range(nu)); lv = sum((Vector(P[j + 1][nu // 2]) - Vector(P[j][nu // 2])).length for j in range(nv))
    for j in range(nv):
        for i in range(nu):
            q = [L[j][i], L[j][i + 1], L[j + 1][i + 1], L[j + 1][i]]
            if len(set(q)) < 4 or (q[0].co - q[1].co).length + (q[2].co - q[3].co).length < 1e-5: continue
            fa = bm.faces.new(q)
            for l, (a, b) in zip(fa.loops, ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))): l[uv].uv = (a / nu * lu, b / nv * lv)
    o = obj("tu", bm, mat); smooth_by_angle(o, knick); return o
def welle(u, v, a=.012, k=5.): return a * noise.noise(Vector((u * k, v * k, a * 90))) * 2
def hering(x, z, ziel, m="Seil"):       # Abspannseil mit Hering
    d = Vector((x - ziel[0], 0, z - ziel[2])).normalized(); T([ziel, (x, .06, z)], .006, m, 5); T([(x - d.x * .03, .14, z - d.z * .03), (x + d.x * .06, -.06, z + d.z * .06)], .012, "Holz_Hell", 6)

# ---- 1. Firstzelt (3 × 2,4 m): Giebel offen einen Spalt, Planen hängen leicht durch
def firstzelt(w, h, l, wand=.35):
    def dach(u, v):       # u entlang, v von links unten über First nach rechts unten
        z = (u - .5) * l; s = abs(v - .5) * 2; x = (v - .5) * 2 * w; du = 1 - (2 * u - 1) ** 2
        y = wand + (h - wand) * (1 - s) ** .92 - .10 * du * (1 - s) ** 3 * h * .5 - .05 * S(pi * s) * h * .6
        return (x, y + welle(z * .5, x * .5, .014), z)
    tuch(dach, 24, 24, ST)
    for s in (-1, 1): tuch(lambda u, v: (s * (w + .02 * S(u * 26)), wand * v - .01, (u - .5) * l), 24, 3, ST)
    prof = lambda s: wand + (h - wand) * (1 - s) ** .92 - .05 * S(pi * s) * h * .6
    tuch(lambda u, v: ((u - .5) * 2 * w, prof(abs(u - .5) * 2) * v - .01, -l / 2 + .04 + welle(u * 3, v * 2, .02)), 20, 8, ST)
    for s in (-1, 1):      # vordere Bahnen, unten zur Seite gerafft
        def bahn(u, v, s=s):
            x = s * (.02 + (1 - v) ** 1.6 * .26 + u * (w - .02 - (1 - v) ** 1.6 * .26)); return (x, prof(min(1, abs(x) / w)) * v - .01, l / 2 - .03 + .05 * S(u * 9) * (1 - v) * (1 - u) + welle(x * 2, v * 3, .02))
        tuch(bahn, 14, 12, ST)
    for z in (-l / 2 - .02, l / 2 + .02): T([(0, 0, z), (0, h + .12, z)], .028, "Holz_Hell", 10); ei(0, h + .14, z, .045, "Messing", (1, 1, 1), 2)
    T([(0, h - .02, -l / 2), (0, h - .06, l / 2)], .02, "Holz_Hell")
    hering(0, l / 2 + 1.5, (0, h + .08, l / 2 + .02)); hering(0, -l / 2 - 1.5, (0, h + .08, -l / 2 - .02))
    for s in (-1, 1):
        for z in (-l / 2 + .1, 0, l / 2 - .1): hering(s * (w + .8), z, (s * w, wand, z))
firstzelt(1.35, 1.9, 3.2); prop("Zelt_First")
# ---- 2. Rundzelt mit gestreiftem Dach
def rundzelt(r, hw, hd, n, m1, m2, y0=0.0, zacken=True):
    for i in range(n):
        a0 = i / n * 2 * pi; a1 = (i + 1) / n * 2 * pi; m = m1 if i % 2 else m2; tor = abs((i + .5) / n - .25) < .5 / n      # +z offen
        def dach(u, v): a = a0 + (a1 - a0) * u; q = r * (1 - v) ** 1.25 * (1 + .06) - .05 * S(pi * u) * (1 - v) * v * 2; return (C(a) * q, y0 + hw + (hd - hw) * v, S(a) * q)
        tuch(dach, 6, 12, m)
        if not tor: tuch(lambda u, v: (C(a0 + (a1 - a0) * u) * r * (1 + .015 * S(u * 12.5)), y0 - .01 + hw * v, S(a0 + (a1 - a0) * u) * r * (1 + .015 * S(u * 12.5))), 8, 5, m)
        else:
            for s in (0, 1): tuch(lambda u, v: (C(a0 + (a1 - a0) * (s + (.5 - s) * u * (.35 + .65 * v ** 2))) * r, y0 - .01 + hw * v, S(a0 + (a1 - a0) * (s + (.5 - s) * u * (.35 + .65 * v ** 2))) * r), 8, 8, m)
        if zacken: tuch(lambda u, v: (C(a0 + (a1 - a0) * u) * r * 1.075, y0 + hw + .01 - v * .22 * (1 - abs(u - .5) * 1.6), S(a0 + (a1 - a0) * u) * r * 1.075), 8, 3, m2 if i % 2 else m1)
    T([(0, y0 + hd - .15, 0), (0, y0 + hd + .5, 0)], .03, "Holz_Hell"); ei(0, y0 + hd + .52, 0, .06, "Messing", (1, 1, 1), 2)
rundzelt(1.7, 1.55, 2.9, 12, ST, ST2)
for i in range(6): a = (i + .5) / 6 * 2 * pi; hering(C(a) * 3.0, S(a) * 3.0, (C(a) * 1.78, 1.55, S(a) * 1.78))
prop("Zelt_Rund")
# ---- 3. „Unauffälliges“ Zelt mit Schornstein, Klingelzug, Wetterfahne und Briefkasten
firstzelt(1.75, 2.35, 4.0, .9)
B(.75, 2.2, -.7, .36, 1.3, .36, "Backstein", .02); B(.75, 2.88, -.7, .46, .10, .46, "Stein_Dunkel", .02); cyl("ka", (.75, 2.93, -.7), .09, .32, "Terrakotta", 14)
T([(0, 2.4, 1.2), (0, 3.15, 1.2)], .016, "Eisen"); T([(-.3, 2.95, 1.2), (.3, 2.95, 1.2)], .010, "Eisen", 6); T([(-.22, 3.05, 1.2), (.2, 3.05, 1.2)], .012, "Messing", 6); prism("wf", V(.22, 3.0, 1.2) and (.22, 2.98, 1.2), "z", [(-.02, 0), (.16, .07), (-.02, .14)], .01, "Messing"); ei(-.18, 3.14, 1.2, .07, "Messing", (1.5, .9, .3), 2); ei(-.27, 3.2, 1.2, .035, "Messing", (1, 1, .5), 2)
B(1.02, 1.35, 2.06, .10, .12, .05, "Messing"); T([(1.02, 1.3, 2.09), (1.02, 1.0, 2.10)], .006, "Seil", 5); ei(1.02, .98, 2.10, .025, "Messing", (1, 1, 1), 2)
T([(-1.5, 0, 2.7), (-1.5, .95, 2.7)], .03, "Holz_Dunkel"); B(-1.5, 1.08, 2.7, .24, .24, .34, "Lack_Rot", .03)
B(0, .03, 2.45, .9, .05, .5, "Fussmatte", .01)
prop("Zelt_Haus")
# ---- 4. Seidenpalast: Mittelzelt und vier Türmchen, Vordach
rundzelt(2.6, 2.3, 4.6, 16, ST, ST2)
PR = [o for o in SC.collection.objects if o.name not in PROP_SEEN]
for a in (.25, .75, 1.25, 1.75):
    alt = {o.name for o in SC.collection.objects}; rundzelt(.85, 2.6, 4.0, 8, ST2, ST)
    for o in [o for o in SC.collection.objects if o.name not in alt]: o.location += V(C(a * pi) * 3.1, 0, S(a * pi) * 3.1)
tuch(lambda u, v: ((u - .5) * 2.0, 2.35 - .25 * v - .16 * S(pi * u) * v, 2.55 + v * 1.7), 14, 8, ST2)
for s in (-1, 1): T([(s * .98, 0, 4.2), (s * .98, 2.35, 4.2)], .035, "Gold", 10); ei(s * .98, 2.42, 4.2, .08, "Gold", (1, 1, 1), 2)
B(0, .015, 3.4, 1.3, .02, 1.9, "Teppich_Rot", .004)
prop("Zelt_Palast")
# ---- 5. Dreistöckiges Zelt mit Erker (steht da seit fünf Minuten)
y = 0
for i, (w, h) in enumerate(((1.9, 1.9), (1.6, 1.6), (1.25, 1.5))):
    for s in (-1, 1):
        tuch(lambda u, v: (s * (w - .05 * S(pi * v)), y + v * h, (u - .5) * 2 * w), 16, 8, ST if i % 2 == 0 else ST2)
        if i or s < 0: tuch(lambda u, v: ((u - .5) * 2 * w, y + v * h, s * (w - .05 * S(pi * v))), 16, 8, ST if i % 2 == 0 else ST2)
        else:
            for q in (-1, 1): tuch(lambda u, v: (q * (.05 + (1 - v) ** 1.5 * .4 + u * (w - .05 - (1 - v) ** 1.5 * .4)), y + v * h, w - .05 * S(pi * v)), 12, 8, ST)
        for q in (-1, 1): T([(s * w, y, q * w), (s * w, y + h, q * w)], .03, "Holz_Hell")
        if i: B(s * 0, 0, 0, .001, .001, .001, "Holz_Hell", 0)
    y += h; tuch(lambda u, v: ((u - .5) * 2 * (w + .22), y + .14 - .26 * max(abs(u - .5), abs(v - .5)) * 2, (v - .5) * 2 * (w + .22)), 16, 16, ST2 if i % 2 == 0 else ST)
    if i:
        for q in (-1, 1): B(q * w * .45, y - h * .5, w - .02, .42, .5, .03, "Holz_Hell", .01); B(q * w * .45, y - h * .5, w + .0, .34, .42, .03, "Fensterlicht", .004); B(q * w * .45, y - h * .5, w + .012, .02, .42, .02, "Holz_Hell", 0)
tuch(lambda u, v: (C(u * 2 * pi) * 1.45 * (1 - v) ** 1.2, y + .05 + v * 1.7, S(u * 2 * pi) * 1.45 * (1 - v) ** 1.2), 28, 10, ST); T([(0, y + 1.6, 0), (0, y + 2.3, 0)], .025, "Holz_Hell"); tuch(lambda u, v: (u * .6, y + 1.95 + v * .3 * (1 - u) + .15 * u, .05 * S(u * 6)), 10, 3, ST2)
prop("Zelt_Turm")
# ---- Wasserstelle: Standrohr, Holztrog, Pfütze aus Bohlen
B(0, .04, .25, 1.5, .07, 1.2, "Holz_Dunkel", .01); T([(0, 0, -.15), (0, 1.05, -.15)], .035, "Eisen", 12); B(0, .55, -.22, .16, 1.1, .12, "Holz_Dunkel", .01)
T([(0, 1.0, -.15), (0, 1.02, -.02), (0, 1.0, .10), (0, .92, .13)], .028, "Messing", 12); T([(-.07, 1.09, -.10), (.07, 1.09, -.10)], .014, "Messing", 8); T([(0, 1.0, -.10), (0, 1.09, -.10)], .014, "Messing", 8)
for s in (-1, 1): B(s * .48, .28, .35, .05, .36, .62, "Holz_Hell", .01); B(0, .28, .35 + s * .30, 1.0, .36, .05, "Holz_Hell", .01)
B(0, .14, .35, .94, .05, .58, "Holz_Hell", 0); B(0, .38, .35, .90, .01, .56, "Wasser_Eimer", 0)
prop("Wasserstelle")
# ---- Klohäuschen (Holz, Herzchen in der Tür), Tür einzeln (Angel im Ursprung, links)
for s in (-1, 1):
    for i in range(6): B(s * .58, 1.05, -.52 + i * .205, .03, 2.1 + R(-.01, .01), .195, "Holz_Dunkel", .006)
for i in range(6): B(-.51 + i * .205, 1.05, -.62, .195, 2.1, .03, "Holz_Dunkel", .006)
for s in (-1, 1): B(s * .55, 1.05, .60, .10, 2.1, .06, "Holz_Dunkel", .008)
B(0, 2.02, .60, 1.2, .16, .06, "Holz_Dunkel", .008); B(0, .05, 0, 1.2, .10, 1.26, "Holz_Hell", .01)
B(0, .48, -.32, 1.1, .05, .54, "Holz_Hell", .01); B(0, .27, -.07, 1.1, .40, .03, "Holz_Hell", .006); cyl("lo", (0, .497, -.32), .155, .012, "Schwarz", 28); lathe("br", (0, .50, -.32), [(.155, 0), (.21, 0), (.215, .015), (.20, .028), (.155, .02), (.155, 0)], "Emaille_Weiss", 30)
T([(.5, .85, -.25), (.40, .85, -.25)], .01, "Eisen", 6)
for s in (-1, 1): o = B(s * .34, 2.27, 0, .80, .035, 1.5, "Holz_Dunkel", .008); rot(o, z=-s * .32)
for z in (.60, -.62): prism("gi", (0, 2.09, z), "z", [(-.60, 0), (.60, 0), (.60, .06), (0, .27), (-.60, .06)], .04, "Holz_Dunkel")
prop("Klohaus")
k = B(.45, .98, 0, .90, 1.84, .035, "Holz_Hell", .008); hz = [(S(a) ** 3 * .085, .075 * C(a) - .028 * C(2 * a) - .012 * C(3 * a)) for a in [i / 24 * 2 * pi for i in range(24)]][::-1]; cu = prism("cut", (.45, 1.55, 0), "z", hz, .3, None, CUT); subtract(k, [cu])
for y in (.35, 1.45): B(.45, y, -.025, .84, .10, .02, "Holz_Dunkel", .005); B(.12, y, .022, .22, .035, .012, "Eisen", .004)
T([(.80, .95, .02), (.80, .95, .055), (.80, 1.07, .055), (.80, 1.07, .02)], .009, "Eisen", 6); prop("Klohaus_Tuer")
lathe("r", (0, 0, 0), [(.02, 0), (.055, 0), (.055, .11), (.02, .11), (.02, 0)], "Papier", 22); prop("Klorolle")
# ---- Platzwarthütte: Bretterbude mit Tresen, Schlüsselbrett und Schild
for s in (-1, 1): B(s * 1.45, 1.15, 0, .08, 2.3, 2.2, "Holz_Dunkel", .01)
B(0, 1.15, -1.08, 2.9, 2.3, .08, "Holz_Dunkel", .01); B(0, .5, 1.08, 2.9, 1.0, .08, "Holz_Dunkel", .01); B(0, 1.04, 1.14, 3.0, .07, .42, "Holz_Hell", .015); B(0, 2.18, 1.08, 2.9, .26, .08, "Holz_Dunkel", .01)
for i in range(9): B(-1.3 + i * .325, .5, 1.125, .012, .96, .01, "Schwarz", 0)
o = B(0, 2.52, .1, 3.3, .06, 2.9, "Teerpappe", .01); rot(o, x=.10); B(0, .03, 0, 2.86, .06, 2.1, "Holz_Hell", 0)
B(0, 1.55, -1.02, 1.6, .7, .03, "Holz_Hell", .01)
for i in range(18): x, y = -.7 + (i % 6) * .28, 1.75 - (i // 6) * .22; T([(x, y, -1.0), (x, y, -.96)], .006, "Messing", 5); T([(x, y - .02, -.97), (x, y - .09, -.97)], .007, "Eisen", 5)
B(-.9, 1.12, 1.12, .32, .06, .24, "Leder_Rot", .008); lathe("gl", (.8, 1.075, 1.16), [(0, 0), (.05, 0), (.05, .01), (.045, .03), (.02, .05), (0, .052)], "Messing", 18)
prop("Platzhuette")
# ---- Schilder, Fahne, Feuerstelle, Bänke
T([(0, 0, 0), (0, .85, 0)], .028, "Holz_Dunkel"); B(0, .80, .03, .44, .30, .03, "Holz_Hell", .01); prop("Platznummer")
T([(0, 0, 0), (0, 6.2, 0)], [.05, .035], "Holz_Hell", 12); ei(0, 6.26, 0, .08, "Gold", (1, 1, 1), 2)
tuch(lambda u, v: (.05 + u * 2.4, 6.0 - v * 1.5 - .25 * u * u, .16 * S(u * 7.5 + v) * u), 26, 10, "Fahnenstoff"); prop("Fahne_WM")
for i in range(11): a = i / 11 * 2 * pi; ei(C(a) * .55, .07, S(a) * .55, R(.11, .15), "Fels", (1.1, .8, 1), 2)
for i in range(6): a = i / 6 * 2 * pi; T([(C(a) * .42, .05, S(a) * .42), (C(a) * .04, .34, S(a) * .04)], .045, "Rinde", 8)
B(0, .02, 0, .8, .03, .8, "Kohle", .01); prop("Feuerstelle")
o = T([(-.9, .22, 0), (0, .23, .02), (.9, .22, 0)], [.21, .20, .22], "Rinde", 16); prop("Sitzstamm")
# ---- Riesenklee: Büschel aus Dreiblättern (die Iren haben ihre Zelte zuwachsen lassen)
def klee(x, y, z, r, yaw, neig=.0):
    T([(x, y - r * 2.2, z), (x + .04 * r, y - r, z), (x, y, z)], .03 * r + .004, "Klee", 5)
    for i in range(3):
        a = yaw + i * 2 * pi / 3
        def bl(u, v, a=a):
            w = (u - .5) * 2; q = v; b = S(min(1, q * 1.15) * pi * .62) * .62; l = q * (1 - .16 * (1 - abs(w)) * (q > .85)); return (x + (C(a) * l - S(a) * w * b) * r, y + (.22 * q * q - .20 * abs(w) * q + neig * q) * r, z + (S(a) * l + C(a) * w * b) * r)
        tuch(bl, 6, 6, "Klee", 80)
for i in range(46): r = 1.0 * math.sqrt(R(0, 1)); a = R(0, 2 * pi); q = R(.16, .34); klee(C(a) * r, R(.25, .55), S(a) * r, q, R(0, 6), R(-.2, .3))
prop("Klee_Busch")
klee(0, 0, 0, 1.0, .5); prop("Kleeblatt")
# ---- Pfau (angepflockt vor dem Seidenpalast)
koerper([[(0, .42, .20, .10), (0, .44, 0, .15), (0, .46, -.22, .12), (0, .47, -.40, .05)], [(0, .48, .20, .075), (0, .66, .27, .045), (0, .84, .26, .034), (0, .90, .29, .042)]], "Pfauenblau", .014, 6, .5)
T([(0, .905, .32), (0, .895, .375)], [.018, .004], "Horn", 8)
for s in (-1, 1): ei(s * .036, .912, .305, .009, "Schwarz", (1, 1, 1), 2); T([(s * .06, .36, .0), (s * .06, .18, .03), (s * .06, .02, .0), (s * .06, .01, .09)], .010, "Horn", 6); ei(s * .13, .45, -.04, .12, "Pfauenbraun", (.45, .85, 1.5), 2)
for i in range(5): a = (i - 2) * .22; T([(0, .93, .27), (S(a) * .07, 1.02, .25)], .002, "Pfauenblau", 4); ei(S(a) * .07, 1.02, .25, .010, "Pfauenblau", (1, 1, 1), 1)
prop("Pfau")
for j, (n, l) in enumerate(((15, .62), (18, .86), (21, 1.08))):
    for i in range(n):
        a = (i / (n - 1) - .5) * pi * 1.02; d = Vector((S(a), C(a) * .98 + .03, 0)); z = -.10 - j * .02; w = Vector((C(a), -S(a), 0)); T([(0, 0, z), tuple(d * l * .95 + Vector((0, 0, z - .06)))], .004, "Pfauengruen", 4)
        q = d * l
        def feder(u, v, q=q, d=d, w=w, z=z): p = q + d * (v - .6) * .26 + w * (u - .5) * .17 * S(min(1, v * 1.05) * pi) ** .6; return (p.x, p.y, z - .06 - .01 * v)
        tuch(feder, 4, 6, "Pfauengruen", 80)
        for rr, m, dz in ((.045, "Gold", .004), (.032, "Pfauenblau", .008), (.016, "Schwarz", .012)): o = cylx("au", (q.x, q.y, z - .06 + dz), rr, .003, m, "z", 14)
prop("Pfau_Rad")
# ---- Verkaufswagen: Rosetten, Hüte, Omnigläser
B(0, .75, 0, 1.9, .70, .95, "Lack_Rot", .02); B(0, 1.12, 0, 2.05, .05, 1.1, "Holz_Hell", .015)
for s in (-1, 1):
    o = lathe("ra", (0, 0, 0), [(.36, -.03), (.42, -.03), (.42, .03), (.36, .03), (.36, -.03)], "Holz_Dunkel", 30); rot(o, z=pi / 2); o.location = V(s * 1.0, .42, -.05); cylx("na", (s * 1.0, .42, -.05), .06, .10, "Messing", "x", 16)
    for i in range(8): a = i * pi / 4; T([(s * 1.0, .42, -.05), (s * 1.0, .42 + S(a) * .38, -.05 + C(a) * .38)], .016, "Holz_Dunkel", 6)
    T([(s * .95, 1.1, .45), (s * .95, 2.25, .45)], .025, "Holz_Hell"); T([(s * .95, 1.1, -.45), (s * .95, 2.45, -.45)], .025, "Holz_Hell"); T([(s * .6, .6, -.45), (s * .55, .75, -1.2)], .028, "Holz_Hell")
tuch(lambda u, v: ((u - .5) * 2.3, 2.5 - .32 * v - .07 * S(pi * v) + (.0 if v < .92 else -.05 * abs(S(u * pi * 7))), -.6 + v * 1.4), 42, 10, ST)
for i in range(9): x = -.82 + (i % 5) * .40 + (i // 5) * .2; z = .28 - (i // 5) * .42; m = "Klee" if i % 2 else "Lack_Rot"; lathe("hu", (x, 1.145, z), [(0, 0), (.13, 0), (.135, .012), (.075, .02), (.05, .12), (.004, .26)], m, 18)
for i in range(4): x = -.6 + i * .4; cylx("om", (x - .035, 1.20, .05), .03, .09, "Messing", "z", 14); cylx("om", (x + .035, 1.20, .05), .03, .09, "Messing", "z", 14)
prop("Fanwagen")
# ---- Stadion (Fernsicht, 200 m breit): goldene Wand mit Strebepfeilern
n = 72; bm = bmesh.new(); L = []
for y, r in ((0, 1.0), (.06, 1.0), (.62, 1.03), (.64, 1.06), (.70, 1.06), (.72, 1.02), (.84, 1.03)): L.append([bm.verts.new(V(C(i / n * 2 * pi) * 100 * r, y * 60, S(i / n * 2 * pi) * 70 * r)) for i in range(n)])
for a, b in zip(L, L[1:]):
    for i in range(n): bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
o = obj("st", bm, "Stadiongold"); smooth_by_angle(o, 30)
for i in range(36):
    a = i / 36 * 2 * pi; o = box("sp", (C(a) * 102, 21, S(a) * 72), (3.0, 42, 3.0), "Stadiongold", 0, -a); o = box("sf", (C(a + pi / 36) * 101.6, 24, S(a + pi / 36) * 71.6), (5.0, 9, 1.0), "Fensterlicht", 0, 0); rot(o, y=-(a + pi / 36) + pi / 2)
    T([(C(a) * 103, 50, S(a) * 73), (C(a) * 104, 64, S(a) * 74)], .5, "Stadiongold", 5); tuch(lambda u, v: (C(a) * 104 + u * 7, 64 - v * 4, S(a) * 74 + S(u * 5) * 1.0), 6, 2, "Fahnenstoff")
prop("Stadion_Fern")
# ---- Todessermaske mit Kapuze (sitzt am Kopfknochen, Ursprung Kopfmitte, Blick +z)
def kap(u, v):     # offene Kapuze: u um den Kopf, v von der Stirnkante nach hinten unten
    a = (u - .5) * 2 * 2.35; q = v; rx = .125 + .02 * q; ry = .165 + .015 * q; z = .13 - .30 * q; sch = 1 - .92 * max(0, q - .55) / .45 if q > .55 else 1; return (S(a) * rx * sch, C(a) * ry * sch + .02 - .05 * q * q + (.03 * (1 - abs(u - .5) * 2) * (1 - q)), z + welle(u * 2, v * 2, .01))
o = tuch(kap, 28, 14, "Kapuzenstoff", 80); m = o.modifiers.new("s", "SOLIDIFY"); m.thickness = .008; bake(o)
def ma(u, v): a = (u - .5) * 2 * 1.25; y = (v - .5) * .235; q = .092 * (1 - .22 * max(0, .5 - v) * 2); return (S(a) * q, y - .01, .045 + C(a) * .075 - .05 * abs(v - .5) ** 2 * 4 * .5 + (.016 * math.exp(-(a * 5) ** 2) * math.exp(-((v - .46) * 6) ** 2)))
o = tuch(ma, 40, 36, "Silber_Alt", 70); m = o.modifiers.new("s", "SOLIDIFY"); m.thickness = .005; bake(o)
subtract(o, [prism("cut", (s * .036, .018, .1), "z", [(-.019, -.004), (-.006, -.012), (.014, -.008), (.021, .004), (.006, .012), (-.012, .008)][::(1 if s > 0 else 1)], .2, None, CUT) for s in (-1, 1)] + [rect_cut((-.026 + i * .013, -.068, .1), (.004, .028, .2)) for i in range(5)])
for s in (-1, 1): T([(s * .058, .055, .098), (s * .072, .01, .088), (s * .062, -.05, .092), (s * .035, -.085, .100)], .0022, "Silber_Alt", 5)
prop("Todessermaske")
export(OUT)
