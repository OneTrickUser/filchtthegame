# Unter der Falltür (Großputz nach dem Stein der Weisen): geflügelte Schlüssel, Riesenschloss, sieben Rätselflaschen, Asche, Turban, Keksdose, Kehrblech,
# Rankenknäuel, Stufenring des Spiegelsaals → assets/env/falle.glb. Vorn = +z, Boden y = 0.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
D = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(D, "..", "assets", "env", "falle.glb")
src = open(os.path.join(D, "build_plants.py")).read(); exec(src[src.index("class Mesh"):src.index("def card(")], globals())
random.seed(1992); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos; UP = Vector((0, 1, 0))
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
T = lambda P, r, m, k=8, zu=False: tube("t", P, r, m, k, zu)
hx = lambda h: tuple((int(h[i:i + 2], 16) / 255) for i in (1, 3, 5))
mix = lambda a, b, t: tuple(p + (q - p) * t for p, q in zip(a, b))
heller = lambda c, k: tuple(min(1, max(0, q * k)) for q in c)
ring = lambda x, y, z, r, n=20: [(x + C(2 * pi * k / n) * r, y, z + S(2 * pi * k / n) * r) for k in range(n)]
def flach(o, m=None): return o
# ================= Schlüssel: Schaft auf z, Räute (Griff) vorn bei +z, Bart hinten; Flügel getrennt (x = Schlagachse außen) =================
def bart(z, zahn, m, d=.0085):
    for k, (l, b) in enumerate(zahn): B(l / 2 + .004, 0, z + k * .0125, l, d, b, m, .0015)
def schaft(z0, z1, r, m, wulst=()):
    T([(0, 0, z0), (0, 0, z1)], r, m, 10)
    for z in wulst: cylx("w", (0, 0, z), r * 1.75, .006, m, "z", 14, .0015)
schaft(-.085, .045, .0060, "Messing_Alt", (.036, .044, -.080)); T(ring(0, 0, .072, .027), .0058, "Messing_Alt", 8, True)
for a in (0, pi / 2, pi): T([(0, 0, .072), (S(a) * .024, 0, .072 + C(a) * .024)], .0035, "Messing_Alt", 6)
bart(-.078, [(.034, .010), (.024, .008), (.034, .010)], "Messing_Alt"); prop("Schluessel_A")
schaft(-.10, .05, .0068, "Eisen", (.040, -.094))
for a in (-1.25, 0, 1.25): T(ring(S(a) * .021, 0, .070 + C(a) * .017, .0145, 14), .0048, "Eisen", 7, True)
bart(-.092, [(.040, .010), (.018, .007), (.030, .008), (.040, .009)], "Eisen", .010); prop("Schluessel_B")
schaft(-.07, .04, .0052, "Silber", (.030, .036)); T([(0, 0, .040), (.026, 0, .062), (.020, 0, .088), (0, 0, .098), (-.020, 0, .088), (-.026, 0, .062)], .0048, "Silber", 8, True); T([(-.018, 0, .068), (.018, 0, .068)], .0032, "Silber", 6)
bart(-.064, [(.026, .012), (.026, .012)], "Silber"); prop("Schluessel_C")
class Fl(Mesh):
    def feder(s, p, d, n, L, W, c0, c1, k=5):
        i0 = len(s.v); d = d.normalized(); q = d.cross(n).normalized()
        for j in range(k + 1):
            t = j / k; b = W * .5 * (.35 + .65 * S(pi * min(1, t * .62 + .18))) * (1 - max(0, t - .72) / .28 * .96); m = p + d * L * t - n * (.10 * L * t * t)
            for x in (-1, 0, 1): s.v.append(m + q * b * x + n * (.0014 if x == 0 else 0)); s.n.append((n - q * x * .25).normalized()); s.c.append((*heller(mix(c0, c1, t), .82 if x == 0 else 1.0), 1)); s.uv.append((x * .5 + .5, t))
        for j in range(k):
            for l in (0, 1): o = i0 + j * 3 + l; s.f.append((o, o + 1, o + 4, o + 3)); s.m.append(0)
f = Fl(); a0, a1 = hx("#f6f1e2"), hx("#b9c6d2")
for s in (-1, 1):
    for l in range(9):                                      # Schwungfedern gefächert nach hinten
        t = l / 8; w = -.10 + 1.25 * t; f.feder(Vector((s * (.012 + .075 * t), .003 + .0006 * l, .036 - .006 * t)), Vector((s * C(w), .02, -S(w))), Vector((-s * .08, 1, 0)).normalized(), .068 + .060 * S(pi * (.25 + .6 * t)), .019, a0, a1)
    for l in range(7): t = l / 6; w = .15 + .95 * t; f.feder(Vector((s * (.010 + .064 * t), .0085, .040 - .004 * t)), Vector((s * C(w), .06, -S(w))), Vector((-s * .08, 1, 0)).normalized(), .042, .015, heller(a0, 1.04), a0, 4)
    f.tube([Vector((s * x, .006, z)) for x, z in ((.004, .038), (.030, .045), (.060, .044), (.092, .034))], [.0045, .0040, .0032, .0012], 7, 0)
    f.c[-32:] = [(*a0, 1)] * 32
f.done("x", ["Federn"]); prop("Schluessel_Fluegel")
# ================= Riesenschloss (Beschlag an der Tür, Mitte Schlüsselloch) =================
o = prism("p", (0, -.30, 0), "z", arch_pts(.40, .34), .03, "Silber"); cut = [cyl("c", (0, 0, 0), .034, .2, None, 20, coll=CUT)]; rot(cut[0], x=pi / 2); cut[0].location = V(0, .02, -.1); q = box("c", (0, -.05, 0), (.032, .13, .3), None, 0, coll=CUT); subtract(o, cut + [q]); bevel(o, .006, 2)
B(0, -.02, -.022, .30, .30, .012, "Leere", 0)
T([(C(a) * .062, .02 + S(a) * .062, .018) for a in [2 * pi * k / 24 for k in range(24)]], .008, "Silber", 8, True)
for x, y in ((-.16, -.25), (.16, -.25), (-.155, .02), (.155, .02), (0, .30), (-.115, .20), (.115, .20)): cylx("n", (x, y, .018), .014, .016, "Silber", "z", 14, .004)
for s in (-1, 1): T([(s * x, y, .020) for x, y in ((.05, -.20), (.10, -.17), (.125, -.10), (.105, -.05), (.080, -.075), (.092, -.105))], .0055, "Silber", 7)
prop("Riesenschloss")
# ================= Sieben Flaschen (Riese … Zwerg) =================
GL = ["Glas_Gruen_Flasche", "Glas_Bernstein_Flasche", "Glas_Blau_Flasche", "Glas_Flasche", "Glas_Bernstein_Flasche", "Glas_Gruen_Flasche", "Glas_Blau_Flasche"]
def korken(y, r): lathe("k", (0, y, 0), [(0, -.02), (r * .86, -.02), (r * 1.05, .022), (r * .95, .030), (0, .030)], "Korken", 16)
def rund(P, n=5):                                                # Profil weich machen (Catmull-Rom), scharfe Kanten bleiben, wenn Punkte dicht liegen
    L = [P[0]]
    for i in range(len(P) - 1):
        a, b, c, d = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, len(P) - 1)]; k = n if math.hypot(c[0] - b[0], c[1] - b[1]) > .02 else 1
        for j in range(1, k + 1): t = j / k; L.append(tuple(max(0, .5 * (2 * b[q] + (c[q] - a[q]) * t + (2 * a[q] - 5 * b[q] + 4 * c[q] - d[q]) * t * t + (3 * b[q] - a[q] - 3 * c[q] + d[q]) * t ** 3)) for q in (0, 1)))
    return L
def saft(prof, m="Zaubertrank"): lathe("s", (0, 0, 0), [(0, prof[0][1])] + prof + [(0, prof[-1][1])], m, 24)
P0 = [(.0, .0), (.060, 0), (.066, .010), (.066, .235), (.058, .275), (.026, .310), (.022, .390), (.028, .395), (.028, .410), (.018, .410)]
lathe("f", (0, 0, 0), P0[:4] + rund(P0[3:])[1:], GL[0], 32); saft([(.059, .012), (.059, .215)]); korken(.418, .020); prop("Raetselflasche_0")
lathe("f", (0, 0, 0), [(0, 0)] + rund([(.040, 0), (.082, .045), (.090, .085), (.078, .130), (.040, .165), (.020, .180), (.018, .225)]) + [(.026, .230), (.026, .242), (.015, .242)], GL[1], 36); saft([(.036, .010), (.074, .046), (.082, .085), (.080, .098)]); korken(.250, .017); prop("Raetselflasche_1")
o = B(0, .085, 0, .115, .17, .115, GL[2], .018); lathe("f", (0, 0, 0), [(.040, .165), (.022, .185), (.020, .235), (.028, .240), (.028, .252), (.016, .252)], GL[2], 24); B(0, .066, 0, .100, .110, .100, "Zaubertrank", .012); korken(.260, .018); prop("Raetselflasche_2")
lathe("f", (0, 0, 0), [(0, 0), (.088, 0), (.092, .010), (.024, .185), (.020, .240), (.030, .246), (.030, .256), (.016, .256)], GL[3], 32); saft([(.080, .010), (.047, .100)]); korken(.264, .018); prop("Raetselflasche_3")
lathe("f", (0, 0, 0), [(0, 0), (.034, 0)] + rund([(.036, .010), (.030, .100), (.040, .150), (.044, .200), (.030, .250), (.014, .290), (.012, .350)]) + [(.019, .354), (.019, .364), (.010, .364)], GL[4], 28); saft([(.029, .010), (.024, .100), (.033, .150), (.036, .185)]); korken(.372, .012); prop("Raetselflasche_4")
bm = bmesh.new(); rn = []; N = 60; PR = [(.056 - .012 * S(pi * t), .02 + .20 * t) for t in [j / 24 for j in range(25)]]      # gedrehte Rippen
PR = [(.0, .0), (.050, 0)] + PR + [(.030, .238), (.018, .250), (.017, .300), (.025, .304), (.025, .314), (.013, .314)]
for r_, y in PR: rn.append([bm.verts.new(V(C(2 * pi * k / N + 0) * r_ * (1 + (.09 * S(6 * 2 * pi * k / N + y * 26) if .02 <= y <= .22 else 0)), y, S(2 * pi * k / N) * r_ * (1 + (.09 * S(6 * 2 * pi * k / N + y * 26) if .02 <= y <= .22 else 0)))) for k in range(N)])
for A_, B_ in zip(rn, rn[1:]):
    for k in range(N): bm.faces.new((A_[k], B_[k], B_[(k + 1) % N], A_[(k + 1) % N]))
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("f", bm, GL[5]); smooth_by_angle(o, 60); saft([(.042, .012), (.036, .11), (.040, .17)]); korken(.322, .015); prop("Raetselflasche_5")
lathe("f", (0, 0, 0), [(0, 0), (.036, 0)] + rund([(.042, .012), (.044, .036), (.042, .060), (.030, .080), (.016, .090), (.015, .110)], 6) + [(.022, .114), (.022, .122), (.012, .122)], GL[6], 28); saft([(.036, .008), (.036, .052)]); korken(.129, .014); prop("Raetselflasche_6")
# ================= Professor Quirrells Reste =================
def asche(name, r, h, seed, SN=72, RN=24):
    m = Mesh()
    for j in range(RN + 1):
        for l in range(SN + 1):
            a = 2 * pi * (l % SN) / SN; q = j / RN; n2 = lambda k, e=0: noise.noise(Vector((S(a) * q * k + seed, C(a) * q * k + e, seed)))
            rr = r * q * (1 + .30 * noise.noise(Vector((S(a) * 1.6 + seed, C(a) * 1.6, 3))) + .10 * noise.noise(Vector((S(a) * 5 + seed, C(a) * 5, 1)))); y = h * (math.exp(-q * q * 5.5) - .004) * (1 + .20 * n2(3)) + (1 - q) * (.012 * n2(9) + .006 * n2(24)) - .012 * (j == RN)
            m.v.append(Vector((S(a) * rr, max(y, -.012), C(a) * rr))); f_ = .5 + .5 * n2(8, 2) + .35 * n2(28, 5); c = mix(hx("#5c5854"), hx("#c9c4bb"), min(1, max(0, f_))); m.c.append((*c, 1)); m.uv.append((S(a) * rr * 2, C(a) * rr * 2)); m.n.append(UP.copy())
    for j in range(RN):
        for l in range(SN): o = j * (SN + 1) + l; m.f.append((o, o + SN + 1, o + SN + 2, o + 1)); m.m.append(0)
    nn = [Vector() for _ in m.v]                               # Normalen aus der Fläche
    for a, b, c, d in m.f:
        n_ = (m.v[b] - m.v[a]).cross(m.v[d] - m.v[a]); n_ = n_ if n_.y >= 0 else -n_
        for i in (a, b, c, d): nn[i] += n_
    for j in range(RN + 1): i = j * (SN + 1); s_ = nn[i] + nn[i + SN]; nn[i] = s_; nn[i + SN] = s_.copy()
    s_ = Vector();
    for l in range(SN + 1): s_ += nn[l]
    for l in range(SN + 1): nn[l] = s_.copy()
    m.n = [n_.normalized() if n_.length > 1e-9 else UP.copy() for n_ in nn]; m.done("x", ["Asche"]); prop(name)
asche("Aschehaufen", .62, .17, 2.0); asche("Aschehaufen_Klein", .30, .07, 8.0)
# Turban: gewickelte Stoffbahn (flache Wülste, schräg versetzt), leer auf der Seite; Knoten und loses Ende
def wulst(m, P, Q, br, di, c, k=12):                            # Band mit linsenförmigem Querschnitt: P Mittellinie, Q Außenrichtung
    i0 = len(m.v); n = len(P)
    for i in range(n):
        t = (P[min(i + 1, n - 1)] - P[max(i - 1, 0)]).normalized(); q = (Q[i] - t * Q[i].dot(t)).normalized(); s = t.cross(q); e = min(1, 6 * i / n, 6 * (n - 1 - i) / n + .15)
        for l in range(k + 1):
            a = 2 * pi * l / k; x, y = C(a) * br * .5 * e, S(a) * di * .5 * (1 + .12 * noise.noise(Vector((i * .22, l * .5, br * 40)))); m.v.append(P[i] + s * x + q * y); m.n.append((s * C(a) * di + q * S(a) * br).normalized()); f_ = .82 + .30 * max(0, S(a)) + .10 * noise.noise(Vector((i * .5, l * 1.4, 2))); m.c.append((*heller(c, f_), 1)); m.uv.append((l / k, i * .12))
    for i in range(n - 1):
        for l in range(k): o = i0 + i * (k + 1) + l; m.f.append((o, o + k + 1, o + k + 2, o + 1)); m.m.append(0)
LILA = hx("#5b3a78"); m = Mesh()
for w in range(11):
    u = w / 10; h_ = .035 + .155 * u; r_ = .150 * math.sqrt(max(.05, 1 - (u * .92) ** 2.6)) + .012; kipp = (.34 if w % 2 else -.30) * (1 - .35 * u); ph = w * 1.7; P, Q = [], []
    for i in range(49):
        a = ph + 2 * pi * 1.04 * i / 48; d_ = Vector((S(a), 0, C(a) * 1.10)); P.append(Vector((d_.x * r_, h_ + S(a + ph * .3) * r_ * kipp * .55 + .004 * noise.noise(Vector((i * .2, w, 0))), d_.z * r_))); Q.append((Vector((S(a), .25 + u, C(a)))).normalized())
    wulst(m, P, Q, .078, .034, heller(LILA, R(.88, 1.10)))
P = [Vector((x, y, z)) for x, y, z in ((.06, .19, -.13), (.09, .16, -.19), (.10, .08, -.22), (.12, .022, -.27), (.17, .012, -.36), (.16, .014, -.45), (.22, .012, -.54), (.27, .012, -.60))]; PP = [P[0]]
for a, b in zip(P, P[1:]): PP += [a.lerp(b, t / 4) for t in (1, 2, 3, 4)]
wulst(m, PP, [Vector((.1, .8 if p.y < .05 else .2, -.6 if p.y > .05 else 0)).normalized() for p in PP], .088, .016, heller(LILA, .95)); m.done("x", ["Turbanstoff"]); prop("Turban_Leer")
# ================= Keksdose, Handfeger, Kehrblech =================
lathe("d", (0, 0, 0), [(0, 0), (.112, 0), (.118, .006), (.118, .150), (.114, .152), (.114, .012), (0, .012)], "Dose_Rot", 40); lathe("r", (0, 0, 0), [(.1185, .010), (.1205, .014), (.1185, .018)], "Gold_Alt", 40); lathe("r", (0, 0, 0), [(.1185, .134), (.1205, .138), (.1185, .142)], "Gold_Alt", 40); prop("Keksdose")
lathe("d", (0, 0, 0), [(.122, 0), (.122, .026), (.112, .034), (.030, .038), (0, .038)], "Dose_Rot", 40); lathe("k", (0, .038, 0), [(0, 0), (.012, 0), (.009, .010), (.018, .022), (.012, .032), (0, .034)], "Gold_Alt", 20); lathe("r", (0, 0, 0), [(.1225, .006), (.1245, .010), (.1225, .014)], "Gold_Alt", 40); prop("Keksdose_Deckel")
for x, w, h, z, d in ((0, .28, .006, .06, .24), (0, .28, .075, -.058, .006)): B(x, h / 2 + .002, z, w, h, d, "Blech_Alt", .002)
for s in (-1, 1): o = prism("s", (s * .138, .004, 0), "x", [(-.18, 0), (.058, 0), (.058, .072), (.02, .066)], .005, "Blech_Alt")
T([(0, .050, -.055), (0, .070, -.10), (0, .078, -.17), (0, .074, -.23)], [.010, .013, .015, .012], "Holz_Hell", 12); prop("Kehrblech")
B(0, .062, 0, .19, .026, .040, "Holz_Hell", .008); T([(-.09, .066, 0), (-.13, .076, 0), (-.19, .082, 0), (-.235, .078, 0)], [.012, .010, .013, .010], "Holz_Hell", 12)
for i in range(150): x, z = R(-.088, .088), R(-.015, .015); T([(x, .052, z), (x * 1.06 + R(-.004, .004), 0 + R(0, .006), z * 1.7 + R(-.004, .004))], .0011, "Borste", 3)
prop("Handfeger")
# ================= Rankenknäuel: Bett der Teufelsschlinge =================
def knaeuel(name, r, h, n, seed):
    random.seed(seed); m = Mesh(); g0, g1 = hx("#1c2a18"), hx("#4a6a2a")
    for q in range(n):
        a = R(0, 2 * pi); w = R(1.2, 3.6) * random.choice((-1, 1)); r0, r1 = r * R(.0, .9), r * R(.4, 1.12); dk = R(.018, .052) * (1.25 - .5 * r1 / r); N_ = 26; P = []
        for i in range(N_ + 1):
            t = i / N_; b = a + w * t; rr = r0 + (r1 - r0) * t; hh = h * max(0, 1 - (rr / r) ** 2) * (.35 + .65 * abs(S(t * pi * R(1.98, 2.02) + q))) + dk * .8 + .05 * noise.noise(Vector((q, t * 4, 0))); P.append(Vector((S(b) * rr, max(dk * .7, hh), C(b) * rr)))
        i0 = len(m.v); m.tube(P, [dk * (1 - (i / N_) ** 2.2 * .92) for i in range(N_ + 1)], 8, 0, 3.0); c = mix(g0, g1, R(0, 1))
        for i in range(i0, len(m.v)): k = (i - i0) // 9 / N_; m.c[i] = (*heller(mix(c, g1, k * .6), R(.9, 1.1)), 1)
        for z in range(9):                                     # Blättchen
            i = random.randrange(4, N_); p = P[i]; d = Vector((R(-1, 1), R(.2, 1.3), R(-1, 1))).normalized(); s = d.cross(Vector((R(-1, 1), .3, R(-1, 1)))).normalized(); L = R(.06, .13); no = s.cross(d).normalized(); no = no if no.y > 0 else -no; j = len(m.v)
            for u, v_ in ((0, 0), (.5, .3), (.5, -.3), (1, 0)): m.v.append(p + d * L * u + s * L * v_); m.n.append(no); m.c.append((*heller(g1, R(.8, 1.35)), 1)); m.uv.append((v_, u))
            m.f += [(j, j + 1, j + 2), (j + 1, j + 3, j + 2)]; m.m += [0, 0]
    m.done("x", ["Schlinge"]); prop(name)
knaeuel("Rankenknaeuel_A", 1.35, .55, 46, 5); knaeuel("Rankenknaeuel_B", .75, .34, 24, 9)
# ================= Stufenring (Spiegelsaal) =================
for k, (r_, y) in enumerate(((4.6, .16), (4.15, .32), (3.7, .48))): lathe("s", (0, 0, 0), [(0, y - .16), (r_, y - .16), (r_, y - .045), (r_ + .05, y - .035), (r_ + .05, y - .008), (r_ + .035, y), (0, y)], "Stein_Trim", 96)
T(ring(0, .478, 0, 3.05, 72), .012, "Gold_Alt", 6, True); T(ring(0, .478, 0, 2.85, 72), .006, "Gold_Alt", 6, True); prop("Spiegelstufen")
export(OUT)
