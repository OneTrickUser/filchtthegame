# Uhrenturm: Zahnräder (Achse = z), Uhrwerksgestell, Pendel (Drehpunkt = Ursprung), Zifferblatt (von +z aus lesbar, innen also gespiegelt),
# Zeiger, Glocken mit Hammer, Gewicht, Aufzugstrommel mit Kurbel, Dohlennest, Ölkanne → assets/env/uhr.glb. Vorn = +z, Boden y = 0.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "uhr.glb")
random.seed(1311); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
T = lambda P, r, m, k=10: tube("t", P, r, m, k, False)
Z = lambda x, y, z, r, h, m, k=24, b=0.006: cylx("z", (x, y, z), r, h, m, "z", k, b)

def ring_zahn(r, n, ri, d, m, zahn=True):                       # gezahnter Kranz: außen Zähne, innen Kreis
    mod = 2 * r / n; ra, rf = r + mod * .92, r - mod * 1.1; aus = []
    for i in range(n):
        a = 2 * pi * i / n; w = 2 * pi / n
        for q, rr in ((-.32, rf), (-.23, r), (-.11, ra), (.11, ra), (.23, r), (.32, rf)) if zahn else ((-.3, r), (.3, r)): aus.append((a + q * w, rr))
    bm = bmesh.new(); K = len(aus); v = {}
    for s in (-1, 1):
        for i, (a, rr) in enumerate(aus):
            v[s, 0, i] = bm.verts.new(V(C(a) * rr, S(a) * rr, s * d / 2)); v[s, 1, i] = bm.verts.new(V(C(a) * ri, S(a) * ri, s * d / 2))
    for i in range(K):
        j = (i + 1) % K
        bm.faces.new((v[1, 0, i], v[1, 0, j], v[1, 1, j], v[1, 1, i])); bm.faces.new((v[-1, 0, j], v[-1, 0, i], v[-1, 1, i], v[-1, 1, j]))
        bm.faces.new((v[-1, 0, i], v[-1, 0, j], v[1, 0, j], v[1, 0, i])); bm.faces.new((v[1, 1, i], v[1, 1, j], v[-1, 1, j], v[-1, 1, i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("k", bm, m); smooth_by_angle(o, 28); return o

def rad(name, r, n, sp, d, m, m2="Eisen_Zeiger", nabe=.09):
    dick = max(.05, r * .10); ri = r - 2 * r / n * 1.1 - dick; ring_zahn(r, n, ri, d, m)
    Z(0, 0, 0, nabe, d * 1.9, m, 28); Z(0, 0, 0, nabe * .55, d * 2.5, m2, 16)
    ring_zahn(ri + .004, 48, ri - dick * .45, d * .55, m, False)
    for i in range(sp):                                          # geschwungene Speichen
        a = 2 * pi * i / sp; P = []
        for k in range(7): t = k / 6; rr = nabe * .8 + (ri - dick * .2 - nabe * .8) * t; q = a + .34 * S(pi * t); P.append((C(q) * rr, S(q) * rr, 0))
        T(P, [r * .055 * (1.25 - .55 * S(pi * k / 6)) for k in range(7)], m, 8)
    for i in range(4): a = pi / 4 + pi / 2 * i; Z(C(a) * nabe * .75, S(a) * nabe * .75, d * .98, .012, .02, m2, 8, .003)
    prop(name)

MOD = .03
rad("Zahnrad_Klein", .36, 24, 4, .10, "Messing", nabe=.07)
rad("Zahnrad_Mittel", .60, 40, 5, .10, "Messing_Dunkel")
rad("Zahnrad_Gross", .90, 60, 6, .11, "Messing", nabe=.11)
rad("Zahnrad_Antrieb", 1.20, 80, 6, .12, "Eisen_Zeiger", "Messing", .13)
rad("Zahnrad_Blatt", 1.26, 84, 6, .09, "Messing_Dunkel", nabe=.12)

# ---- Gestell: zwei gusseiserne Böcke mit Streben, dazwischen laufen die Räder (z = 0)
ACH = ((-2.10, 1.45), (-0.634, 1.983), (0.152, 1.432), (1.511, 2.066))
for s in (-1, 1):
    z = s * .34
    for x in (-3.35, 2.65):
        B(x, 1.45, z, .13, 2.9, .13, "Gusseisen_Schwarz", .02); B(x, .06, z, .30, .12, .30, "Gusseisen_Schwarz", .02)
        lathe("k", (x, 2.9, z), [(.0, .0), (.085, .0), (.085, .03), (.05, .05), (.07, .10), (.05, .15), (.0, .17)], "Messing", 16)
    for y in (.32, 2.82): B(-.35, y, z, 5.95, .12, .10, "Gusseisen_Schwarz", .02)
    for x0, x1 in ((-3.3, -2.1), (-2.1, -.634), (.152, 1.511), (1.511, 2.6)):      # gusseiserne Bögen unter den Lagern
        P = [(x0 + (x1 - x0) * k / 10, .38 + .55 * S(pi * k / 10), z) for k in range(11)]; T(P, .028, "Gusseisen_Schwarz", 8)
    for x, y in ACH:
        B(x, (y + .32) / 2, z, .085, y - .32, .07, "Gusseisen_Schwarz", .015); B(x, (y + 2.82) / 2, z, .05, 2.82 - y, .05, "Gusseisen_Schwarz", .01)
        Z(x, y, z, .12, .12, "Messing", 24); Z(x, y, z + s * .07, .045, .06, "Eisen_Zeiger", 12)
        lathe("o", (x, y + .12, z), [(.0, .0), (.022, .0), (.022, .05), (.032, .055), (.032, .08), (.0, .085)], "Messing", 12)
for x in (-3.35, 2.65):
    for y in (.32, 2.82): B(x, y, 0, .10, .10, .70, "Gusseisen_Schwarz", .015)
B(-.35, .02, 0, 6.4, .05, 1.1, "Holz_Balken", .01)
prop("Uhrwerk_Gestell")
Z(0, 0, 0, .035, .92, "Eisen_Zeiger", 14); prop("Uhr_Achse")
Z(0, 0, 0, .045, 3.0, "Eisen_Zeiger", 14); 
for z in (-1.45, 1.45): Z(0, 0, z, .08, .08, "Messing", 18)
prop("Uhr_Welle")

# ---- Pendel: 12 m, Linse aus Messing mit eingelegtem Ring
T([(0, 0, 0), (0, -11.4, 0)], .045, "Eisen_Zeiger", 10)
for y in (-2.9, -5.8, -8.7): lathe("m", (0, y, 0), [(.0, -.09), (.07, -.09), (.09, -.03), (.09, .03), (.07, .09), (.0, .09)], "Messing", 16)
o = lathe("l", (0, 0, 0), [(.0, -.17), (.20, -.15), (.46, -.09), (.62, -.02), (.62, .02), (.46, .09), (.20, .15), (.0, .17)], "Messing", 56); rot(o, x=pi / 2); o.location = V(0, -11.6, 0)
for s in (-1, 1):
    o = lathe("l", (0, 0, 0), [(.40, .0), (.43, .012), (.46, .0), (.40, .0)], "Eisen_Zeiger", 48); rot(o, x=s * pi / 2); o.location = V(0, -11.6, s * .105)
lathe("m", (0, -12.32, 0), [(.0, .0), (.035, .02), (.05, .07), (.05, .11), (.0, .11)], "Eisen_Zeiger", 14)
prop("Pendel")

# ---- Zifferblatt: Eisenring, Sprossen, römische Ziffern; Scheibe extra
def flach(r0, r1, d, m, z=0, k=96):
    o = lathe("f", (0, 0, 0), [(r0, -d / 2), (r1, -d / 2), (r1, d / 2), (r0, d / 2), (r0, -d / 2)], m, k); rot(o, x=pi / 2); o.location = V(0, 0, z)
flach(2.62, 2.92, .22, "Stein_Trim"); flach(2.52, 2.64, .16, "Gusseisen_Schwarz"); flach(1.93, 1.98, .08, "Gusseisen_Schwarz"); flach(.95, .99, .07, "Gusseisen_Schwarz"); flach(.0, .20, .12, "Messing", k=32)
def strich(a, u0, v0, u1, v1, w):                               # u quer, v nach außen, bei Uhrwinkel a
    e = Vector((S(a), C(a), 0)); q = Vector((C(a), -S(a), 0)); p0 = q * u0 + e * v0; p1 = q * u1 + e * v1; d = (p1 - p0); l = d.length; d.normalize(); n = Vector((d.y, -d.x, 0)) * w / 2
    bm = bmesh.new(); f = []
    for z in (-.03, .03): f.append([bm.verts.new(V(*(p + Vector((0, 0, z))))) for p in (p0 - n, p0 + n, p1 + n, p1 - n)])
    bm.faces.new(f[0][::-1]); bm.faces.new(f[1])
    for i in range(4): bm.faces.new((f[0][i], f[0][(i + 1) % 4], f[1][(i + 1) % 4], f[1][i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); obj("s", bm, "Gusseisen_Schwarz")
for i, t in enumerate(["XII", "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI"]):
    a = 2 * pi * i / 12; br = {"I": .10, "V": .22, "X": .22}; u = -sum(br[c] for c in t) / 2; v0, v1 = 2.05, 2.45
    for c in t:
        w = br[c]; m_ = u + w / 2
        if c == "I": strich(a, m_, v0, m_, v1, .055)
        elif c == "V": strich(a, m_ - .08, v1, m_, v0, .055); strich(a, m_ + .08, v1, m_, v0, .032)
        else: strich(a, m_ - .08, v1, m_ + .08, v0, .055); strich(a, m_ + .08, v1, m_ - .08, v0, .032)
        u += w
    strich(a, 0, .97, 0, 1.95, .045); strich(a, 0, .18, 0, .97, .032)
    P = [(S(a + k * pi / 60) * (1.45 + .30 * S(pi * k / 10)), C(a + k * pi / 60) * (1.45 + .30 * S(pi * k / 10)), 0) for k in range(11)]; T(P, .018, "Gusseisen_Schwarz", 6)
for i in range(60):
    if i % 5: strich(2 * pi * i / 60, 0, 1.98, 0, 2.03, .02)
prop("Zifferblatt")
Z(0, 0, 0, 2.6, .02, "Uhrglas", 72, 0); prop("Zifferglas")
def zeiger(name, l, w, h):
    strich(0, 0, -.55 * h, 0, l * .62, w); strich(0, -w * 1.1, l * .62, 0, l, w * .5); strich(0, w * 1.1, l * .62, 0, l, w * .5); strich(0, 0, l * .60, 0, l * .98, w * .35)
    o = lathe("k", (0, 0, 0), [(.0, -.04), (.11 * h, -.04), (.11 * h, .04), (.0, .04)], "Gusseisen_Schwarz", 24); rot(o, x=pi / 2); prop(name)
zeiger("Zeiger_Minute", 2.35, .10, 1.0); zeiger("Zeiger_Stunde", 1.55, .15, 1.15)

# ---- Glocke (Aufhängung = Ursprung), Klöppel, Hammer
def glocke(name, r):
    p = [(.0, .0), (.20, -.01), (.42, -.06), (.52, -.16), (.56, -.40), (.62, -.75), (.74, -1.05), (.93, -1.28), (1.0, -1.36), (1.0, -1.42), (.93, -1.42), (.86, -1.30), (.68, -1.02), (.55, -.72), (.49, -.40), (.44, -.20), (.0, -.12)]
    lathe("g", (0, -.28 * r, 0), [(a * r, b * r) for a, b in p], "Bronze", 64)
    for y in (-.22, -.30, -1.10, -1.16): q = 0.535 if y > -.5 else (.775 if y > -1.12 else .81); lathe("r", (0, (-.28 + y) * r, 0), [((q - .02) * r, -.018 * r), ((q + .02) * r, -.018 * r), ((q + .03) * r, .0), ((q + .02) * r, .018 * r), ((q - .02) * r, .018 * r)], "Bronze", 64)
    for k in range(4): a = pi / 4 + k * pi / 2; T([(C(a) * .20 * r, -.30 * r, S(a) * .20 * r), (C(a) * .24 * r, -.12 * r, S(a) * .24 * r), (C(a) * .10 * r, .02 * r, S(a) * .10 * r)], .045 * r, "Bronze", 10)
    B(0, .16 * r, 0, 1.7 * r, .32 * r, .34 * r, "Holz_Balken", .02 * r)
    for s in (-1, 1): B(s * .28 * r, .10 * r, 0, .07 * r, .52 * r, .38 * r, "Eisen_Zeiger", .01 * r)
    T([(0, -.40 * r, 0), (0, -1.45 * r, 0)], .045 * r, "Eisen_Zeiger", 10); lathe("k", (0, -1.62 * r, 0), [(.0, .0), (.10 * r, .03 * r), (.15 * r, .12 * r), (.10 * r, .22 * r), (.0, .26 * r)], "Eisen_Zeiger", 20)
    prop(name)
glocke("Turmglocke", 1.0)
T([(0, 0, 0), (0, 1.35, 0)], .035, "Eisen_Zeiger", 10); cylx("h", (0, 1.42, 0), .13, .42, "Eisen_Zeiger", "x", 24, .02); Z(0, 0, 0, .09, .16, "Messing", 20); prop("Glockenhammer")

# ---- Gewicht, Seiltrommel, Kurbel
lathe("g", (0, 0, 0), [(.0, .0), (.22, .0), (.25, .03), (.25, .16), (.235, .18), (.25, .20), (.25, .56), (.235, .58), (.25, .60), (.25, .82), (.20, .90), (.06, .94), (.0, .94)], "Gusseisen_Schwarz", 32)
T([(-.09, .93, 0), (-.10, 1.04, 0), (0, 1.12, 0), (.10, 1.04, 0), (.09, .93, 0)], .022, "Eisen_Zeiger", 8); prop("Uhrgewicht")
for x in (-.55, .55):
    B(x, .55, 0, .10, 1.1, .34, "Holz_Balken", .015); B(x, .05, 0, .16, .10, .80, "Holz_Balken", .015); cylx("l", (x, .95, 0), .11, .13, "Messing", "x", 22, .01)
cylx("t", (0, .95, 0), .24, .92, "Holz", "x", 36, .01)
for x in (-.46, .46): cylx("t", (x, .95, 0), .34, .05, "Eisen_Zeiger", "x", 40, .01)
for i in range(13): x = -.38 + i * .06; o = lathe("s", (0, 0, 0), [(.235, -.022), (.262, -.018), (.27, .0), (.262, .018), (.235, .022)], "Stoff_Sack", 32); rot(o, z=pi / 2); o.location = V(x, .95, 0)
prop("Seiltrommel")
cylx("a", (.10, 0, 0), .03, .24, "Eisen_Zeiger", "x", 14); T([(.20, 0, 0), (.20, -.36, 0)], .026, "Eisen_Zeiger", 10); cylx("g", (.34, -.36, 0), .035, .26, "Holz_Hell", "x", 16, .01); prop("Uhrkurbel")

# ---- Dohlennest: Zweige im Kreis, dazwischen Glänzendes
for i in range(230):
    a = R(0, 2 * pi); h = abs(random.gauss(0, .5)); r = R(.24, .42) * (1 - .18 * h); y = .03 + .19 * R(0, 1) ** 1.4; l = R(.16, .34); q = a + pi / 2 + R(-.5, .5)
    p = Vector((C(a) * r, y, S(a) * r)); d = Vector((C(q), R(-.18, .28), S(q))) * l / 2; m = p + Vector((C(a), 0, S(a))) * .02
    T([tuple(p - d), tuple(m), tuple(p + d)], [R(.003, .007), R(.004, .008), .002], random.choice(["Rinde_Tot", "Holz_Verwittert", "Stroh"]), 5)
for i in range(60): a = R(0, 2 * pi); r = R(0, .26); T([(C(a) * r, .055 + R(0, .02), S(a) * r), (C(a + .8) * (r + .03), .06 + R(0, .03), S(a + .8) * (r + .03))], .003, "Stroh", 4)
for x, z in ((-.10, .04), (.02, .13)):
    o = lathe("e", (0, 0, 0), [(.0, -.032), (.016, -.026), (.024, -.008), (.021, .012), (.010, .030), (.0, .034)], "Ei_Dohle", 16); rot(o, z=R(.8, 1.4), y=R(0, 3)); o.location = V(x, .095, z)
prop("Dohlennest")
lathe("k", (0, 0, 0), [(.0, .0), (.085, .0), (.09, .01), (.09, .10), (.06, .15), (.022, .18), (.022, .20), (.0, .20)], "Messing_Alt", 28); T([(0, .185, 0), (.03, .23, 0), (.16, .27, 0), (.25, .24, 0)], [.018, .012, .007, .004], "Messing_Alt", 10)
T([(-.085, .10, 0), (-.15, .11, 0), (-.16, .05, 0), (-.088, .02, 0)], .009, "Messing_Alt", 8); prop("Oelkanne")
export(OUT)
