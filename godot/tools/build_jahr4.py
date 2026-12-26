# Jahr 4 → assets/env/jahr4.glb: Drache (Rumpf, Halsglied, Kopf, Kiefer, Flügel), Feuerkelch, Kanone, Goldenes Ei, Trimagischer Pokal,
# Kutsche von Beauxbatons, Schiff von Durmstrang, Bowle, Falscher Bart, Grammophon, Zuber
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
D = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(D, "build_tiere.py")).read(); exec(src[src.index("def koerper"):src.index("def pferd")], globals())
src = open(os.path.join(D, "build_jahr3.py")).read(); exec(src[src.index("def netz"):src.index("# ================= Dementor")], globals())
OUT = os.path.join(D, "..", "assets", "env", "jahr4.glb")
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
random.seed(44); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos
def dorn(p, d, l, r, mat="Drache_Horn"):      # Stachel: Kegel mit Biegung
    d = Vector(d).normalized(); P = [Vector(p) + d * l * t + Vector((0, 0, -.18 * l * t * t)) for t in (0, .35, .7, 1)]
    return koerperlos(P, [r, r * .72, r * .38, .004], mat)
def koerperlos(P, rr, mat, seg=10):
    L = []
    for i, p in enumerate(P):
        t = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized(); u = t.cross(Vector((.13, .2, 1))).normalized(); w = t.cross(u)
        L.append([tuple(p + (u * C(2 * pi * k / seg) + w * S(2 * pi * k / seg)) * rr[i]) for k in range(seg)])
    return netz(L, mat)
def schuppen(o, n, gr, mat, weg=lambda g: False):       # Schuppen dachziegelartig nach hinten
    me = o.data; P = [p for p in me.polygons]; bm = bmesh.new()
    for _ in range(n):
        p = random.choice(P); c = p.center; g = Vector((c.x, c.z, -c.y)); nn = Vector((p.normal.x, p.normal.z, -p.normal.y))
        if weg(g): continue
        h = Vector((0, -.15, -1)); h = (h - nn * h.dot(nn)); 
        if h.length < .1: continue
        h.normalize(); q = nn.cross(h); s = gr * R(.7, 1.3); a = [g - q * s * .5, g + q * s * .5, g + q * s * .42 + h * s * .8, g + h * s * 1.35, g - q * s * .42 + h * s * .8]
        m_ = g + h * s * .6 + nn * s * .30; v = [bm.verts.new(V(*(x + nn * (.004 if i < 2 else s * .13)))) for i, x in enumerate(a)]; mv = bm.verts.new(V(*m_))
        for i in range(5): bm.faces.new((v[i], v[(i + 1) % 5], mv))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); s_ = obj("sch", bm, mat); smooth_by_angle(s_, 35); return s_
H, HS = "Drache_Haut", "Drache_Schuppen"

# ================= Hornschwanz: Ursprung am Boden unter der Schulter, Blick +z; Schwanz schlingt sich um das Nest =================
T = [[(0, 1.75, .35, .62), (0, 1.80, -.5, .80), (0, 1.62, -1.5, .74), (0, 1.35, -2.4, .50)], [(0, 1.95, .5, .50), (0, 2.25, 1.0, .40)]]
schw = [(0, 1.35, -2.4, .48), (.25, .95, -3.3, .36), (.9, .55, -4.1, .28), (1.9, .32, -4.5, .22), (3.0, .22, -4.3, .165), (3.9, .18, -3.6, .12), (4.35, .16, -2.7, .085), (4.4, .16, -1.9, .06)]; T.append(schw)
for s in (-1, 1):
    T += [[(s * .50, 1.75, .30, .36), (s * .92, 1.15, .05, .25), (s * .95, .85, .02, .20), (s * .95, .28, .50, .15), (s * .97, .12, .62, .16, 1.1)],
          [(s * .52, 1.55, -1.5, .52), (s * 1.02, 1.05, -1.05, .38), (s * 1.12, .62, -1.55, .22), (s * 1.10, .22, -1.40, .16), (s * 1.12, .13, -1.12, .18, 1.1)]]
    for (x, z) in ((.97, .62), (1.12, -1.12)):
        for k in (-1, 0, 1): T.append([(s * x + k * .10, .11, z, .10), (s * x + k * .17, .10, z + .28, .075), (s * x + k * .19, .06, z + .42, .055)])
k = koerper(T, H, .045, 5, .55, rau=.02)
schuppen(k, 5200, .135, HS, lambda g: g.y < .3 and abs(g.x) < 1.4)
for s in (-1, 1):
    for (x, z) in ((.97, .62), (1.12, -1.12)):
        for q in (-1, 0, 1): dorn((s * x + q * .19, .07, z + .42), (q * .15, -.12, 1), .22, .045)
for i in range(13): t = i / 12; z = 1.0 - 3.5 * t; y = 2.62 - .1 * t if t < .55 else 2.55 - .75 * (t - .55) / .45; dorn((0, y - .06, z), (0, 1, -.65), .42 - .12 * t, .085)
def bei(t):
    t *= len(schw) - 1; i = min(int(t), len(schw) - 2); a, b = schw[i], schw[i + 1]; f = t - i; return [a[j] + (b[j] - a[j]) * f for j in range(4)]
for i in range(17):
    x, y, z, r = bei(.12 + .86 * i / 16); d = Vector(bei(min(1, .14 + .86 * i / 16))[:3]) - Vector((x, y, z)); 
    if i < 11: dorn((x, y + r * .8, z), (0, 1, -.3), .30 - .008 * i, .06)
    else:
        for a in (0, 1.25, 2.5, 3.75, 5.0): dorn((x + C(a) * r * .7, y + S(a) * r * .7, z), (C(a), S(a) + .15, .25), .26, .04)
prop("Drache_Rumpf")
# Halsglied: Länge 0,55 nach +z, Radius 0,34 → wird in Godot verkettet und nach vorn kleiner skaliert
k = koerper([[(0, 0, -.12, .32), (0, .01, .2, .335), (0, 0, .62, .315)]], H, .03, 3, .6, rau=.015); schuppen(k, 620, .11, HS); dorn((0, .28, .12), (0, 1, -.6), .32, .06); [dorn((s * .27, .12, .3), (s, .4, -.5), .17, .035) for s in (-1, 1)]; prop("Drache_Hals")
K = [[(0, .02, -.1, .30), (0, .08, .22, .315), (0, .06, .45, .27)], [(0, .02, .5, .22, 1.05), (0, -.01, .85, .17, 1.15), (0, .0, 1.12, .135, 1.2)]]
for s in (-1, 1): K += [[(s * .17, .24, .30, .085), (s * .15, .17, .62, .06)], [(s * .24, -.02, .10, .12), (s * .22, -.04, .42, .10)], [(s * .075, .10, 1.13, .055)]]
k = koerper(K, H, .019, 4, .6, rau=.008); schuppen(k, 900, .062, HS, lambda g: g.z > 1.05 or g.y < -.12 or (abs(abs(g.x) - .2) < .09 and abs(g.y - .16) < .09 and .32 < g.z < .56))
for s in (-1, 1):
    ei(s * .205, .155, .455, .062, "Auge_Gelb", (.7, 1, 1), 3); ei(s * .244, .157, .462, .040, "Auge_Schwarz", (.4, 1.15, .32), 3); ei(s * .078, .115, 1.185, .021, "Leere", (1, .8, .7), 2)
    dorn((s * .17, .25, -.02), (s * .30, .5, -1), .78, .085); dorn((s * .27, .08, -.05), (s * .75, .1, -1), .5, .06); dorn((s * .27, -.08, .0), (s * .8, -.25, -1), .34, .045)
    for i in range(8): z = .52 + i * .083; x = .235 - .10 * ((z - .5) / .65) ** 2; koerperlos([Vector((s * x, -.10, z)), Vector((s * x * 1.02, -.17, z + .01)), Vector((s * x, -.25 - (.05 if i in (2, 6) else 0), z - .01))], [.021, .015, .002], "Zahn", 8)
prop("Drache_Kopf")
k = koerper([[(s * .19, 0, 0, .10), (s * .17, -.04, .4, .085), (s * .10, -.05, .85, .07), (0, -.04, 1.02, .07)] for s in (-1, 1)] + [[(0, -.05, .1, .12, 1.3), (0, -.07, .6, .09, 1.5)]], H, .019, 4, .6, rau=.008)
[koerperlos([Vector((s * (.20 - .085 * (i / 7) ** 2), .05, .42 + i * .082)), Vector((s * (.20 - .085 * (i / 7) ** 2), .16, .43 + i * .082)), Vector((s * (.20 - .085 * (i / 7) ** 2), .20 + (.04 if i in (3, 6) else 0), .42 + i * .082))], [.02, .013, .002], "Zahn", 8) for s in (-1, 1) for i in range(7)]
koerper([[(0, .03, .1, .07, 1.5), (0, .05, .5, .05, 1.8), (0, .08, .78, .035, 1.5)]], "Zunge", .014, 3, .6); [dorn((s * .06, -.10, .85), (s * .3, -1, -.4), .2, .035) for s in (-1, 1)]; prop("Drache_Kiefer")
# Flügel (Ursprung Schultergelenk, spannt nach +x auf): Arm, 4 Finger, dazwischen durchhängende Flughaut
A0, E, W = Vector((0, 0, 0)), Vector((1.55, .75, -.35)), Vector((2.9, 1.35, .15)); F = [Vector((5.4, 1.25, .1)), Vector((5.1, .35, -1.5)), Vector((4.1, -.15, -2.6)), Vector((2.6, -.35, -3.0))]
koerper([[(0, 0, 0, .20), (1.55, .75, -.35, .13)], [(1.55, .75, -.35, .13), (2.9, 1.35, .15, .10)]] + [[(*W, .09)] + [(*(W.lerp(f, t) + Vector((0, .28 * S(t * pi), 0))), .075 - .055 * t) for t in (.3, .6, 1)] for f in F], H, .032, 3, .55); dorn(tuple(W), (.1, .9, .6), .4, .06)
def haut(P, Q, tief):    # Haut zwischen zwei Kanten
    n = 14; m = 9; L = []
    for i in range(n):
        t = i / (n - 1); a = P(t); b = Q(t); r = []
        for j in range(m): u = j / (m - 1); p = a.lerp(b, u); zug = S(u * pi) * t; r.append(tuple(p + Vector((0, -.16 * zug, tief * zug))))
        L.append(r)
    netz(L, "Drache_Flughaut", zu=False, winkel=80)
fing = lambda f: (lambda t: W.lerp(f, t) + Vector((0, .28 * S(t * pi), 0)))
for a, b in zip(F, F[1:]): haut(fing(a), fing(b), .75)
haut(fing(F[3]), lambda t: W.lerp(E, min(1, t * 2)).lerp(Vector((.15, -.45, -2.2)), max(0, t * 2 - 1)) if t > .5 else W.lerp(E, t * 2), .5)
netz([[tuple(A0.lerp(E, t).lerp(Vector((.15 + .2 * t, -.45, -2.2)), u)) for u in [k / 8 for k in range(9)]] for t in [k / 8 for k in range(9)]], "Drache_Flughaut", zu=False, winkel=80)
prop("Drache_Fluegel")

# ================= Feuerkelch: grob geschnitzter Holzkelch auf Fuß =================
P = [(.0, 0), (.30, 0), (.31, .05), (.27, .09), (.17, .13), (.10, .22), (.075, .34), (.10, .42), (.085, .47), (.13, .55), (.24, .66), (.31, .82), (.335, 1.0), (.35, 1.06), (.315, 1.08), (.30, 1.0), (.27, .84), (.18, .70), (0, .66)]
o = lathe("ke", (0, 0, 0), P, "Kelch_Holz", 40)
for v in o.data.vertices: a = math.atan2(v.co.y, v.co.x); v.co.x *= 1 + .035 * S(a * 6) + .02 * noise.noise(v.co * 9); v.co.y *= 1 + .035 * S(a * 6 + 1) + .02 * noise.noise(v.co * 9 + Vector((4, 0, 0)))
for i in range(8): a = i / 8 * 2 * pi; tube("ra", [(C(a) * .25, .08, S(a) * .25), (C(a + .5) * .11, .30, S(a + .5) * .11), (C(a + .9) * .15, .56, S(a + .9) * .15), (C(a + 1.1) * .315, .83, S(a + 1.1) * .315), (C(a + 1.25) * .35, 1.05, S(a + 1.25) * .35)], .017, "Kelch_Holz", 8)
netz([[(C(k / 32 * 2 * pi) * r, .965, S(k / 32 * 2 * pi) * r) for k in range(32)] for r in (.292, .001)], "Glut_Blau"); prop("Feuerkelch")

# ================= Kanone (Rohr zeigt nach +z, Ursprung Boden) =================
ro = lathe("ro", (0, 0, 0), [(0, -.12), (.07, -.10), (.09, -.04), (.05, 0), (.17, .03), (.19, .10), (.185, .30), (.205, .32), (.205, .36), (.17, .38), (.15, .85), (.165, .87), (.165, .91), (.145, .93), (.13, 1.32), (.165, 1.37), (.17, 1.45), (.10, 1.46), (.095, .95), (0, .95)], "Kanone_Eisen", 36); rot(ro, x=pi / 2 - .22); ro.location = V(0, .66, -.42)
for s in (-1, 1):
    prism_ = [B(s * .24, .44, -.05, .08, .38, .62, "Holz_Dunkel", .02), B(s * .24, .34, -.52, .08, .22, .60, "Holz_Dunkel", .02)]
    for z, r in ((.14, .30), (-.62, .22)):
        cylx("ra", (s * .345, r, z), r, .075, "Holz_Dunkel", "x", 28, .015); cylx("rf", (s * .345, r, z), r + .012, .05, "Kanone_Eisen", "x", 28, .006); cylx("na", (s * .40, r, z), .055, .06, "Kanone_Eisen", "x", 16, .01)
B(0, .33, -.2, .44, .07, .9, "Holz_Dunkel"); cylx("ac", (0, .30, .14), .03, .66, "Kanone_Eisen", "x", 12, .003); cylx("ac", (0, .22, -.62), .03, .66, "Kanone_Eisen", "x", 12, .003); cylx("za", (0, .69, 0), .045, .62, "Kanone_Eisen", "x", 14, .005)
tube("lu", [(0, .87, -.38), (0, .95, -.40), (.03, 1.0, -.46), (.02, 1.02, -.54)], .008, "Seil", 6); prop("Kanone")

# ================= Goldenes Ei, Pokal =================
o = lathe("ei", (0, 0, 0), [(0, 0)] + [(.115 * S(t) * (1 + .13 * C(t)), .15 - .15 * C(t)) for t in [pi * k / 24 for k in range(1, 24)]] + [(0, .30)], "Gold_Glanz", 40)
for i in range(6): a = i / 6 * 2 * pi; tube("zi", [(C(a + .3 * S(t * 2)) * .117 * S(t) * (1 + .13 * C(t)), .15 - .15 * C(t), S(a + .3 * S(t * 2)) * .117 * S(t) * (1 + .13 * C(t))) for t in [.25 + 2.6 * k / 14 for k in range(15)]], .0045, "Messing", 6)
lathe("kn", (0, .295, 0), [(0, 0), (.018, .0), (.022, .015), (.012, .03), (0, .034)], "Messing", 16); prop("Goldenes_Ei")
lathe("po", (0, 0, 0), [(0, 0), (.13, 0), (.13, .03), (.08, .05), (.035, .09), (.03, .16), (.05, .19), (.03, .22), (.07, .27), (.13, .36), (.155, .50), (.165, .58), (.15, .58), (.14, .50), (.115, .37), (0, .30)], "Kristall_Blau", 8)
for i in range(3): a = i / 3 * 2 * pi; tube("he", [(C(a) * .14, .54, S(a) * .14), (C(a) * .26, .55, S(a) * .26), (C(a) * .27, .42, S(a) * .27), (C(a) * .17, .33, S(a) * .17), (C(a) * .10, .32, S(a) * .10)], .014, "Silber", 10)
lathe("ri", (0, .185, 0), [(.052, 0), (.06, .01), (.052, .02)], "Silber", 24); prop("Trimagischer_Pokal")

# ================= Kutsche von Beauxbatons: hausgroß, blassblau, 4 m hoch, 5,5 m lang (Tür nach +x) =================
def kontur(y):       # Halbe Länge/Breite des bauchigen Kastens
    t = (y - 1.1) / 2.5; b = S(min(1, max(0, t * .75 + .25)) * pi) ; return 1.9 + .55 * b, 1.05 + .32 * b
L = []
for j in range(15):
    y = 1.1 + 2.5 * j / 14; a, b = kontur(y); n = 48; r = []
    for i in range(n): w = 2 * pi * i / n; ex = lambda q: math.copysign(abs(q) ** .42, q); r.append((ex(C(w)) * b, y, ex(S(w)) * a))
    L.append(r)
netz([r[::-1] for r in [[(0, 1.1, 0)] * 48] + L + [[(p[0] * f, 3.6 + h, p[2] * f) for p in L[-1]] for f, h in ((1.08, .02), (1.08, .12), (.92, .30), (.6, .48), (.25, .55), (.001, .56))]], "Lack_Hellblau", winkel=40)
for y, f in ((1.12, 1.03), (2.05, 1.012), (3.62, 1.09)):
    a, b = kontur(min(y, 3.6)); tube("le", [(math.copysign(abs(C(w)) ** .42, C(w)) * b * f, y, math.copysign(abs(S(w)) ** .42, S(w)) * a * f) for w in [2 * pi * i / 64 for i in range(64)]], .035, "Gold_Glanz", 8, True)
for s in (-1, 1):
    b = kontur(2.7)[1]
    for z in (-1.35, 1.35): B(s * (b - .005), 2.75, z, .06, .95, .75, "Gold_Glanz", .03); B(s * (b + .012), 2.75, z, .06, .82, .62, "Fensterlicht", .02); B(s * (b + .03), 2.75, z, .05, .82, .03, "Gold_Glanz", .008); B(s * (b + .03), 2.75, z, .05, .03, .62, "Gold_Glanz", .008)
    B(s * (kontur(2.1)[1] + .0), 2.25, 0, .08, 1.95, .95, "Gold_Glanz", .04); B(s * (kontur(2.1)[1] + .03), 2.25, 0, .07, 1.82, .83, "Lack_Hellblau", .03); B(s * (b + .06), 2.72, 0, .04, .62, .55, "Fensterlicht", .02); ei(s * (b + .09), 2.1, .33, .04, "Gold_Glanz")
    for q in (-1, 1): tube("st", [(s * (b + .055), 2.02 - .16, q * .02), (s * (b + .055), 2.02 + .10, q * .16)], .015, "Gold_Glanz", 8); ei(s * (b + .06), 2.13, q * .17, .035, "Gold_Glanz")
    for z, r in ((1.75, .72), (-1.75, .95)):
        x = s * 1.42; cylx("rn", (x, r, z), .13, .24, "Gold_Glanz", "x", 20, .02)
        tube("fe", [(x, r + C(w) * (r - .05), z + S(w) * (r - .05)) for w in [2 * pi * i / 48 for i in range(48)]], .055, "Holz_Dunkel", 8, True); tube("rf", [(x, r + C(w) * r, z + S(w) * r) for w in [2 * pi * i / 48 for i in range(48)]], .03, "Gold_Glanz", 8, True)
        for i in range(12): w = 2 * pi * i / 12; tube("sp", [(x, r + C(w) * .1, z + S(w) * .1), (x, r + C(w) * (r - .06), z + S(w) * (r - .06))], .025, "Lack_Hellblau", 8)
    tube("fd", [(s * .95, 1.12, 2.15), (s * 1.0, .85, 2.35), (s * 1.0, .72, 1.75)], .05, "Gold_Glanz", 8); tube("fd", [(s * .95, 1.12, -2.15), (s * 1.0, .95, -2.35), (s * 1.0, .95, -1.75)], .05, "Gold_Glanz", 8)
    tube("de", [(s * .45, .78, 1.8), (s * .5, .85, 3.0), (s * .55, 1.0, 4.4)], .05, "Holz_Dunkel", 10)
for z in (1.75, -1.75): cylx("ac", (0, .72 if z > 0 else .95, z), .06, 2.8, "Holz_Dunkel", "x", 14, .005)
B(0, 1.05, 0, 1.3, .16, 3.9, "Holz_Dunkel", .03)
for i in range(3): B(1.62 + i * .22, .95 - i * .27, 0, .26, .05, .8, "Gold_Glanz", .015)
B(0, 2.35, 2.75, 1.2, .1, .6, "Velour_Blau", .04); B(0, 2.7, 2.48, 1.2, .7, .12, "Velour_Blau", .04)
[ei(0, 4.28, 0, .13, "Gold_Glanz"), lathe("sp", (0, 4.15, 0), [(.2, 0), (.12, .05), (.05, .1), (.03, .4), (0, .5)], "Gold_Glanz", 20)]; prop("Kutsche_Beauxbatons")

# ================= Schiff von Durmstrang: düsterer Segler, 16 m, Kiel bei y −1,2 (Wasserlinie 0), Bug +z =================
def rumpf(t, j):   # t 0…1 Heck→Bug, j 0…1 Kiel→Reling
    z = -7.2 + 14.8 * t; br = 2.15 * (S(min(1, .28 + t * .95) * pi) ** .55 if t < .95 else .12) * (1 - max(0, t - .72) ** 1.6 * 5.4); br = max(.03, br); hoch = 2.1 + 1.5 * (1 - t) ** 3 + 1.0 * max(0, t - .55) ** 1.6 * 3
    return (br * (S(j * pi / 2) ** .6), -1.2 + (hoch + 1.2) * j ** 1.15, z + 1.3 * max(0, t - .8) * 5 * j * .8)
for s in (-1, 1):
    n = 34; m = 13
    for j in range(m):      # Plankengänge überlappend (Klinker)
        netz([[(s * (rumpf(i / n, j / m)[0] + .05), rumpf(i / n, j / m)[1] - .03, rumpf(i / n, j / m)[2]), (s * (rumpf(i / n, (j + 1) / m)[0] + .005), rumpf(i / n, (j + 1) / m)[1], rumpf(i / n, (j + 1) / m)[2])] for i in range(n + 1)], "Schiff_Holz", zu=False, winkel=30, dick=.05)
    tube("re", [(s * rumpf(i / n, 1)[0], rumpf(i / n, 1)[1] + .04, rumpf(i / n, 1)[2]) for i in range(n + 1)], .075, "Schiff_Holz", 8)
    for i in range(2, 31, 2): p = rumpf(i / n, 1); q = p[1] + .55; B(s * p[0], p[1] + .28, p[2], .08, .55, .08, "Schiff_Holz", .015)
    tube("rg", [(s * rumpf(i / n, 1)[0], rumpf(i / n, 1)[1] + .58, rumpf(i / n, 1)[2]) for i in range(2, 31)], .045, "Schiff_Holz", 8)
    for i in range(6, 27, 5): p = rumpf(i / n, .62); cylx("lu", (s * (p[0] + .04), p[1], p[2]), .19, .10, "Kanone_Eisen", "x", 20, .015); cylx("lg", (s * (p[0] + .07), p[1], p[2]), .14, .08, "Schiff_Licht", "x", 20, .01)
netz([[(rumpf(i / 34, .92)[0] * q, rumpf(i / 34, .92)[1] - .05, rumpf(i / 34, .92)[2]) for q in [k / 6 - 1 for k in range(13)]] for i in range(35)], "Schiff_Holz", zu=False)
B(0, 3.0, -6.5, 2.4, 1.2, 2.0, "Schiff_Holz", .04); B(0, 3.66, -6.5, 2.7, .12, 2.3, "Schiff_Holz", .03); [B(x, 3.1, -7.52, .42, .5, .05, "Schiff_Licht", .01) for x in (-.7, 0, .7)]
masten = [(3.0, 8.2, .17), (-1.4, 9.6, .20), (-5.0, 6.8, .14)]
for z, h, r in masten:
    lathe("ma", (0, .8, z), [(r * 1.25, 0), (r, 1.5), (r * .55, h), (0, h + .1)], "Schiff_Holz", 16)
    for q, br in ((.50, 2.9), (.74, 2.2), (.93, 1.4)):
        y = .8 + h * q; cylx("ra", (0, y, z + .16), .065, br * 2, "Schiff_Holz", "x", 12, .01)
        if q < .9:           # Segel, halb gerefft und zerschlissen
            g = 13; L = []
            for a in range(9):
                t = a / 8; L.append([((i / (g - 1) * 2 - 1) * br * (.94 + .04 * S(t * 5)), y - .06 - t * (h * .19) * (1 - .10 * abs(S(i * 1.9 + z))) , z + .2 + .42 * S(t * pi * .8) * (1 - (i / (g - 1) * 2 - 1) ** 2 * .6)) for i in range(g)])
            netz(L, "Schiff_Segel", zu=False, winkel=80)
    for s in (-1, 1):
        for q in (-.7, 0, .7): tube("wa", [(s * 1.9, 1.9, z + q - .2), (0, .8 + h * .74, z)], .018, "Seil", 5)
        for k in range(8): t = .08 + k * .1; tube("ws", [(s * 1.9 * (1 - t), 1.9 + (.8 + h * .74 - 1.9) * t, z + d * (1 - t) - .2 * (1 - t)) for d in (-.7, 0, .7)], .010, "Seil", 4)
tube("bu", [(0, 2.9, 6.6), (0, 3.9, 9.0), (0, 4.3, 10.2)], .11, "Schiff_Holz", 10); tube("st", [(0, 4.2, 10.0), (0, 8.4, 3.05)], .02, "Seil", 5); tube("st", [(0, 9.0, 3.05), (0, 10.0, -1.4), (0, 7.4, -5.0), (0, 4.0, -7.5)], .02, "Seil", 5)
koerper([[(0, 2.5, 7.9, .16), (0, 3.0, 8.35, .17), (0, 3.4, 8.55, .20), (0, 3.42, 8.8, .13)], [(-.1, 3.5, 8.45, .05), (-.25, 3.85, 8.2, .02)], [(.1, 3.5, 8.45, .05), (.25, 3.85, 8.2, .02)]], "Schiff_Holz", .03, 3, .6)
prop("Schiff_Durmstrang")

# ================= Kleinkram =================
lathe("bo", (0, 0, 0), [(0, 0), (.10, 0), (.11, .02), (.05, .05), (.05, .08), (.17, .13), (.24, .22), (.26, .31), (.27, .33), (.25, .33), (.235, .23), (.16, .145), (0, .12)], "Glas_Klar", 40); netz([[(C(k / 32 * 2 * pi) * r, .275, S(k / 32 * 2 * pi) * r) for k in range(32)] for r in (.243, .001)], "Bowle")
for i in range(9): a = R(0, 6.28); r = R(.03, .19); ei(C(a) * r, .285, S(a) * r, R(.018, .03), ("Obst_Rot", "Obst_Gelb", "Obst_Rot")[i % 3], (1, .8, 1), 2)
tube("ke", [(.12, .27, .1), (.25, .37, .16), (.31, .43, .19)], .009, "Silber", 8); prop("Bowle")
for i in range(46):     # langer weißer Rauschebart (Ursprung Kinn, hängt nach −y, Vorderseite +z)
    x = -.085 + .17 * (i % 23) / 22; l = R(.34, .52) * (1 - abs(x) * 3.2); v = .0 if i < 23 else .014; P = [(x * (1 - .5 * t) + .012 * S(t * 9 + i), -l * t + .03 * (1 - t) * (1 - abs(x) * 9), .045 + v + .05 * S(t * 2.4) - abs(x) * .35) for t in [k / 7 for k in range(8)]]; straehne(P, .026, .004, "Bart_Weiss", (1, 0, .1))
prop("Falscher_Bart")
B(0, .11, 0, .40, .20, .40, "Holz_Dunkel", .02); B(0, .015, 0, .46, .03, .46, "Holz_Dunkel", .01); cylx("te", (0, .222, 0), .165, .02, "Messing", "y", 36, .004); cylx("pl", (0, .238, 0), .155, .006, "Lack_Schwarz", "y", 40, .002); cylx("et", (0, .242, 0), .05, .004, "Obst_Rot", "y", 24, .001)
tube("ar", [(.17, .22, -.17), (.17, .33, -.17), (.12, .33, -.08), (.05, .255, .02)], .012, "Messing", 10); L = []
for i in range(14):
    t = i / 13; c = Vector((.17 - .10 * t, .33 + .42 * t ** .8, -.17 - .10 * S(t * 2.6) + .42 * t * t)); r = .014 + .25 * t ** 2.6; d = Vector((-.1, .55 - .5 * t, .2 + 1.0 * t)).normalized(); u = d.cross(Vector((1, 0, 0))).normalized(); w = d.cross(u); L.append([tuple(c + (u * C(k / 40 * 2 * pi) + w * S(k / 40 * 2 * pi)) * r * (1 + .05 * t * S(k / 40 * 2 * pi * 8))) for k in range(40)])
netz(L, "Messing_Innen", dick=.004); tube("ku", [(.2, .12, .05), (.28, .12, .05), (.28, .05, .05), (.32, .05, .05)], .009, "Messing", 8); prop("Grammophon")
lathe("zu", (0, 0, 0), [(0, .03), (.46, .03), (.48, 0), (.56, .62), (.53, .62), (.47, .09), (0, .09)], "Holz_Dunkel", 28); [lathe("rf", (0, y, 0), [(r, 0), (r + .012, 0), (r + .014, .05), (r + .004, .05)], "Kanone_Eisen", 36) for y, r in ((.10, .493), (.46, .537))]; netz([[(C(k / 32 * 2 * pi) * r, .50, S(k / 32 * 2 * pi) * r) for k in range(32)] for r in (.525, .001)], "Eimer_Wasser_Flaeche"); prop("Wasserzuber")
export(OUT); print("OK", OUT)
