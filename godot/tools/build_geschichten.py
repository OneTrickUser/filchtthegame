# Nebengeschichten in Jahr 1: Norbert (Baby-Drache in Teilen), Drachenei, Drachenkiste, Spiegel Nerhegeb mit Laken, alte Schulmöbel
# → assets/env/geschichten.glb. Front +z, Boden y = 0.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
D = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(D, "..", "assets", "env", "geschichten.glb")
src = open(os.path.join(D, "build_tiere.py")).read(); exec(src[src.index("def koerper"):src.index("def pferd")], globals())
src = open(os.path.join(D, "build_jahr3.py")).read(); exec(src[src.index("def netz"):src.index("# ================= Dementor")], globals())
src = open(os.path.join(D, "build_jahr4.py")).read(); exec(src[src.index("def dorn"):src.index("H, HS =")].replace("\"Drache_Horn\"", "\"Norbert_Horn\""), globals())
src = open(os.path.join(D, "build_zelt.py")).read(); exec(src[src.index("def tuch"):src.index("def hering")], globals())
random.seed(1992); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos; HD = "Holz_Dunkel"
B = lambda x, y, z, w, h, d, m, b=0.008: box("b", (x, y, z), (w, h, d), m, b)
T = lambda P, r, m, k=8, zu=False: tube("t", P, r, m, k, zu)
H, HS = "Drache_Haut", "Drache_Schuppen"

# ================= Norbert: Rumpf (Ursprung Boden unter der Schulter, Blick +z, 0,75 m mit Schwanz) =================
K = [[(0, .165, .07, .062), (0, .160, -.02, .078), (0, .150, -.10, .070), (0, .135, -.17, .045)], [(0, .185, .09, .046), (0, .215, .125, .036)],
     [(0, .135, -.17, .045), (.015, .095, -.25, .030), (.05, .055, -.33, .022), (.10, .030, -.39, .016), (.16, .020, -.42, .011), (.21, .022, -.40, .007)]]
for s in (-1, 1):
    K += [[(s * .050, .150, .055, .034), (s * .082, .095, .040, .022), (s * .078, .035, .062, .016), (s * .078, .016, .078, .017)],
          [(s * .055, .140, -.10, .044), (s * .100, .100, -.075, .030), (s * .098, .055, -.125, .020), (s * .098, .017, -.095, .019)]]
    for x, z in ((.078, .078), (.098, -.095)): K += [[(s * x + q * .010, .013, z, .010), (s * x + q * .020, .010, z + .034, .007)] for q in (-1, 0, 1)]
k = koerper(K, H, .0065, 4, .55, rau=.003); schuppen(k, 1500, .018, HS, lambda g: g.y < .04 or (g.z > .10 and g.y > .20))
for s in (-1, 1):
    for x, z in ((.078, .078), (.098, -.095)): [dorn((s * x + q * .021, .011, z + .036), (q * .2, -.2, 1), .022, .005) for q in (-1, 0, 1)]
for i in range(11): t = i / 10; z = .10 - .27 * t; dorn((0, .222 - .012 * t if z > -.04 else .225 - .28 * (-.04 - z), z), (0, 1, -.7), .038 - .014 * t, .009)
for x, y, z, l in ((.01, .125, -.22, .024), (.028, .092, -.28, .021), (.056, .072, -.335, .018), (.10, .046, -.385, .015)): dorn((x, y, z), (0, 1, -.4), l, .007)
prop("Norbert_Rumpf")
# ---- Kopf mit Hals (Ursprung Halsansatz: y .20, z .11): lange Schnauze, weite Nüstern, Hornstummel, große Augen
K = [[(0, -.01, -.02, .036), (0, .035, .02, .029), (0, .075, .040, .030)], [(0, .100, .050, .046), (0, .098, .095, .040), (0, .083, .145, .028, 1.1), (0, .080, .185, .024, 1.2)], [(0, .072, .10, .026, 1.2), (0, .066, .17, .018, 1.3)]]
for s in (-1, 1): K += [[(s * .026, .125, .070, .018)], [(s * .014, .094, .192, .012)]]
k = koerper(K, H, .0048, 3, .6, rau=.002); schuppen(k, 520, .012, HS, lambda g: g.z > .16 or (abs(abs(g.x) - .035) < .018 and abs(g.y - .118) < .022 and .06 < g.z < .115))
for s in (-1, 1):
    ei(s * .034, .117, .088, .0165, "Auge_Bernstein", (.8, 1, 1), 3); ei(s * .0445, .118, .092, .0095, "Auge_Schwarz", (.45, 1.15, .45), 2); ei(s * .013, .098, .2035, .0052, "Leere", (1, .8, .7), 2)
    dorn((s * .024, .142, .035), (s * .35, .8, -.6), .036, .011); dorn((s * .036, .110, .025), (s * 1, .2, -.8), .030, .008); dorn((s * .034, .090, .030), (s * 1, -.2, -.8), .022, .006)
    for i in range(4): koerperlos([Vector((s * (.022 - i * .001), .064, .125 + i * .017)), Vector((s * (.0225 - i * .001), .054, .126 + i * .017)), Vector((s * (.0225 - i * .001), .047, .125 + i * .017))], [.0032, .0022, .0004], "Zahn", 6)
for i in range(4): dorn((0, .040 + .030 * i, -.012 + .012 * i), (0, .7, -1), .024, .007)
prop("Norbert_Kopf")
# ---- Flügel (rechts, Ursprung Schultergelenk, spannt nach +x 0,42 m): viel zu groß für den dünnen Leib
A0, E, W = Vector((0, 0, 0)), Vector((.13, .075, -.03)), Vector((.235, .125, .012)); F = [Vector((.43, .115, .01)), Vector((.41, .035, -.12)), Vector((.33, -.01, -.205)), Vector((.21, -.03, -.24))]
koerper([[(0, 0, 0, .017), (*E, .011)], [(*E, .011), (*W, .008)]] + [[(*W, .008)] + [(*(W.lerp(f, t) + Vector((0, .022 * S(t * pi), 0))), .0062 - .0040 * t) for t in (.3, .6, 1)] for f in F], H, .0038, 2, .6); dorn(tuple(W), (.1, 1, .5), .024, .005)
def haut(P, Q, tief):
    L = []
    for i in range(12):
        t = i / 11; a = P(t); b = Q(t); r = []
        for j in range(8): u = j / 7; zug = S(u * pi) * t; r.append(tuple(a.lerp(b, u) + Vector((0, -.013 * zug, tief * zug))))
        L.append(r)
    netz(L, "Drache_Flughaut", zu=False, winkel=80)
fing = lambda f: (lambda t: W.lerp(f, t) + Vector((0, .022 * S(t * pi), 0)))
for a, b in zip(F, F[1:]): haut(fing(a), fing(b), .06)
G = Vector((.012, -.035, -.17)); haut(fing(F[3]), lambda t: W.lerp(E, min(1, t * 2)).lerp(G, max(0, t * 2 - 1)) if t > .5 else W.lerp(E, t * 2), .04)
netz([[tuple(A0.lerp(E, t).lerp(G + Vector((.016 * t, 0, 0)), u)) for u in [q / 8 for q in range(9)]] for t in [q / 8 for q in range(9)]], "Drache_Flughaut", zu=False, winkel=80)
prop("Norbert_Fluegel")
# ---- Drachenei: schwarz, schuppig genarbt (0,30 m hoch), in einem alten Kessel auf Glut
def eier(h, r, m):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=6, radius=1)
    for v in bm.verts:
        z = v.co.z; q = 1 - .16 * z; n_ = v.co.copy(); v.co = Vector((v.co.x * r * q, v.co.y * r * q, h / 2 + z * h / 2)); c = noise.cell_vector(n_ * 7) if False else None
        d = noise.voronoi(n_ * 6.5)[0]; v.co += n_ * (min(.35, d[1] - d[0]) * .035 * r / .11)
    o = obj("ei", bm, m); smooth_by_angle(o, 60); return o
eier(.30, .112, "Drachenei"); prop("Drachenei")
# ---- Drachenkiste: Lattenkiste mit Luftlöchern, Stricken und Aufschrift (0,8 × 0,55 × 0,55)
B(0, .04, 0, .78, .05, .52, "Holz_Kiste"); B(0, .30, 0, .72, .46, .46, "Leere", .002)
for i in range(4):
    y = .115 + i * .122
    for s in (-1, 1): B(0, y, s * .255, .80, .100, .022, "Holz_Kiste"); B(s * .395, y, 0, .022, .100, .50, "Holz_Kiste")
for i in range(5): B(-.32 + i * .16, .555, 0, .145, .022, .54, "Holz_Kiste")
for sx in (-1, 1):
    for sz in (-1, 1): B(sx * .375, .30, sz * .235, .05, .50, .05, HD)
for x in (-.24, .24): T([(x, .016, .275), (x + .004, .3, .280), (x, .572, .272), (x - .005, .578, 0), (x, .572, -.272), (x, .3, -.280), (x, .016, -.275)], .010, "Seil", 8)
T([(-.24, .578, .02), (-.1, .60, .03), (0, .612, .0), (.1, .60, -.03), (.24, .578, -.02)], .011, "Seil", 8); prop("Drachenkiste")

# ================= Spiegel Nerhegeb: 2,95 m hoch, 1,75 m breit, Klauenfüße, Goldrahmen mit Spitzbogen =================
def bogen(w, y0, y1, h, n=16):       # Kontur: links unten hoch, Spitzbogen, rechts herunter
    P = [(-w, y0), (-w, y1)]
    for i in range(1, n): t = i / n; P.append((-w + w * (1 - C(t * pi / 2)) ** .92, y1 + h * S(t * pi / 2) ** .9))
    P += [(0, y1 + h)]; return P + [(-x, y) for x, y in P[-2::-1]]
G_ = bogen(.66, .42, 1.95, .62)[::-1]; bm = bmesh.new(); bm.faces.new([bm.verts.new(V(x, y, .045)) for x, y in G_]); bmesh.ops.triangulate(bm, faces=bm.faces); obj("gl", bm, "Spiegelglas")
bm = bmesh.new(); bm.faces.new([bm.verts.new(V(x * 1.12, y + (.02 if y > 1 else -.05), .0)) for x, y in G_]); bmesh.ops.triangulate(bm, faces=bm.faces); obj("rw", bm, HD)
for w, r, z, m in ((.675, .024, .055, "Gold_Alt"), (.725, .042, .045, "Gold_Alt"), (.785, .020, .055, "Gold_Alt"), (.81, .030, .03, "Gold_Alt")):
    f = w - .66; T([(x, y, z) for x, y in bogen(w, .42 - f * .6, 1.95, .62 + f * 1.25)], r, m, 12)
for s in (-1, 1):                      # gedrehte Säulen, Klauenfüße
    x = s * .90
    for q in range(3): T([(x + .030 * C(q * 2.094 + t * 9.5), .36 + 1.62 * t, .03 + .030 * S(q * 2.094 + t * 9.5)) for t in [i / 60 for i in range(61)]], .027, "Gold_Alt", 8)
    lathe("ka", (x, 1.97, .03), [(.055, 0), (.075, .02), (.06, .05), (.085, .09), (.095, .13), (.06, .15), (.03, .19), (.045, .23), (.05, .27), (.03, .31), (.012, .38), (.0005, .43)], "Gold_Alt", 24)
    lathe("ba", (x, .20, .03), [(.10, 0), (.11, .03), (.085, .06), (.07, .10), (.085, .13), (.06, .165)], "Gold_Alt", 24)
    for zz in (-1, 1):
        koerper([[(x, .22, .03 + zz * .02, .070), (x + s * .015, .15, .03 + zz * .14, .055), (x + s * .01, .075, .03 + zz * .20, .050), (x, .050, .03 + zz * .25, .042)]] + [[(x + q * .030, .045, .03 + zz * .26, .026), (x + q * .052, .034, .03 + zz * .325, .022)] for q in (-1, 0, 1)], "Gold_Alt", .010, 3, .5)
        for q in (-1, 0, 1): dorn((x + q * .053, .036, .03 + zz * .33), (q * .25, -.25, zz), .055, .014, "Gold_Alt")
B(0, .235, .03, 1.75, .085, .13, "Gold_Alt", .02); B(0, .315, .04, 1.62, .05, .09, "Gold_Alt", .016)
SP = [(-.94, 2.02), (-.80, 2.16), (-.55, 2.52), (-.28, 2.72), (0, 2.80)]
for s in (-1, 1):                      # Rankenwerk oben
    T([(s * x, y + .03, .04) for x, y in SP], [.030, .026, .024, .026, .034], "Gold_Alt", 10)
    for cx, cy, r, d in ((.74, 2.31, .075, 1), (.47, 2.60, .070, -1), (.22, 2.775, .060, 1), (.90, 2.16, .05, 1)):
        P = [(s * (cx + r * (1 - .8 * t) * C(d * t * 9 + 1)), cy + .05 + r * (1 - .8 * t) * S(d * t * 9 + 1), .05) for t in [i / 26 for i in range(27)]]; T(P, [.013 - .006 * i / 26 for i in range(27)], "Gold_Alt", 8); ei(P[-1][0], P[-1][1], .055, .018, "Gold_Alt")
    for i in range(7): t = i / 6; y = .55 + 1.35 * t; koerperlos([Vector((s * .79, y, .07)), Vector((s * .815, y + .05, .085)), Vector((s * .80, y + .11, .075))], [.004, .018, .002], "Gold_Alt", 8)
lathe("sp", (0, 2.78, .04), [(.05, 0), (.075, .03), (.05, .07), (.03, .09), (.05, .13), (.055, .17), (.03, .21), (.0005, .27)], "Gold_Alt", 24); ei(0, 2.655, .075, .045, "Edelstein", (1, 1.3, .6), 3); prop("Nerhegeb")
# ---- Laken über dem Spiegel (fällt in Falten, vorne lang)
def lk(u, v):                          # u quer −1…1, v 0 oben … 1 unten
    x = (u - .5) * 2; kappe = 3.09 - .10 * abs(x) - 1.02 * max(0, abs(x) - .12) ** 1.55; f = .055 * S(u * 31 + 1.3) * v ** .6 + .035 * S(u * 57) * v
    y = kappe * (1 - v) + (.10 + .06 * S(u * 9)) * v if v > 0 else kappe; w = 1.0 + .10 * v + (.05 * S(v * 7 + u * 3)) * v; return (x * w * (1.02 - .18 * (1 - v) ** 3), y, .12 + .10 * v + f)
tuch(lk, 90, 60, "Laken", 80)
tuch(lambda u, v: (lk(u, v)[0], lk(u, v)[1], -.03 - .08 * v + .04 * S(u * 27) * v), 60, 30, "Laken", 80)
tuch(lambda u, v: tuple(Vector(lk(u, 0)).lerp(Vector((lk(u, 0)[0], lk(u, 0)[1], -.03)), v) + Vector((0, .025 * S(v * pi), 0))), 60, 4, "Laken", 80)
for u in (0, 1): tuch(lambda q, v, u=u: tuple(Vector(lk(u, v)).lerp(Vector((lk(u, v)[0], lk(u, v)[1], -.03 - .08 * v)), q) + Vector(((.05 + .03 * S(v * 20)) * S(q * pi) * (1 if u else -1), 0, 0))), 6, 40, "Laken", 80)
prop("Laken_Spiegel")
# ---- Laken am Boden: zusammengesackter Haufen
def hf(u, v):
    a = u * 2 * pi; r = v * (.62 + .16 * S(a * 3 + 1) + .07 * S(a * 7)); y = .20 * (1 - v) ** 1.2 + .055 * abs(S(a * 5 + v * 7)) * S(v * pi) + .05 * noise.noise(Vector((C(a) * v * 5, S(a) * v * 5, 1))) * S(v * pi) + .006; return (C(a) * r * 1.35, y, S(a) * r * .8)
tuch(hf, 110, 30, "Laken", 80); prop("Laken_Haufen")
# ---- Altes Schulpult mit Bank (Zweisitzer, 1,1 m) + Tintenfässer; Papierkorb
for s in (-1, 1):
    B(s * .50, .36, .02, .045, .70, .40, HD); B(s * .50, .03, -.12, .055, .06, .78, HD); B(s * .50, .20, -.36, .045, .40, .26, HD); B(s * .50, .60, -.50, .04, .50, .035, HD)
o = B(0, 0, 0, 1.12, .032, .46, "Holz_Tisch"); rot(o, x=.14); o.location = V(0, .735, .02); B(0, .60, .16, .98, .14, .02, HD); B(0, .59, -.02, .98, .02, .34, HD); B(0, .78, .225, 1.12, .035, .07, "Holz_Tisch")
B(0, .415, -.36, 1.12, .035, .30, "Holz_Tisch"); B(0, .77, -.51, 1.08, .14, .025, "Holz_Tisch")
for s in (-1, 1): lathe("ti", (s * .28, .797, .225), [(.0005, .001), (.022, .001), (.024, .006), (.024, .010), (.019, .010), (.017, .003), (.0005, .003)], "Messing", 16)
prop("Schulpult_Alt")
for i in range(26): a = i * 2 * pi / 26; T([(.115 * C(a), .01, .115 * S(a)), (.135 * C(a + .1), .16, .135 * S(a + .1)), (.165 * C(a), .32, .165 * S(a))], .0055, "Stroh", 6)
for y, r in ((.01, .117), (.06, .122), (.12, .130), (.19, .140), (.25, .152), (.32, .167)): T([(r * C(a), y, r * S(a)) for a in [i * pi / 18 for i in range(36)]], .009 if y in (.01, .32) else .006, "Stroh", 6, True)
lathe("bo", (0, .006, 0), [(.0005, 0), (.112, 0), (.112, .006), (.0005, .006)], "Stroh", 24); prop("Papierkorb")
export(OUT)
