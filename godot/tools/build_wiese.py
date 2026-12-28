# Wiese und Wildtiere → assets/env/wiese.glb. Alles echte Geometrie ohne Blattkarten: Vertexfarbe = Farbe, UV.x = Windanteil (0 Wurzel … 1 Spitze), UV.y = Zufall.
# Tiere: ein zusammenhängender Körper, die Beine bewegt der Shader (shaders/wildtier.gdshader). Front +z, Boden y = 0.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
D = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(D, "..", "assets", "env", "wiese.glb")
src = open(os.path.join(D, "build_plants.py")).read(); exec(src[src.index("class Mesh"):src.index("def card(")], globals())
src = open(os.path.join(D, "build_tiere.py")).read(); exec(src[src.index("def koerper"):src.index("def ei(")], globals())
random.seed(17); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos; X_ = Vector((0, 1, 0))
def hx(h, k=1.0): return tuple(min(1, int(h[i:i + 2], 16) / 255 * k) for i in (1, 3, 5))
def mix(a, b, t): return tuple(p + (q - p) * t for p, q in zip(a, b))
class Pf(Mesh):
    def face(s, P, N, C_, w, rnd):
        i = len(s.v); s.v += [Vector(p) for p in P]; s.n += [Vector(q).normalized() for q in N]; s.c += [(*c, 1) for c in C_]; s.uv += [(q, rnd) for q in w]; s.f.append(tuple(range(i, i + len(P)))); s.m.append(0)
    def halm(s, p, a, h, bieg, b, c0, c1, seg=3, dr=0.0, w1=1.0, w0=0.0):       # Blatt/Halm: gebogenes Band, spitz
        rnd = random.random(); d = Vector((S(a), 0, C(a))); q = Vector((C(a + dr), 0, -S(a + dr))); L = []
        for i in range(seg + 1):
            t = i / seg; m = Vector(p) + d * bieg * t ** 1.8 + X_ * h * (t - .22 * abs(bieg) / max(h, .01) * t ** 2.4); L.append((m, b * (1 - t ** 1.7) * .5 * (1 if t else .8), t))
        for (m0, b0, t0), (m1, b1, t1) in zip(L, L[1:]):
            n = (X_ * .75 + d * -.35 + q * .1); ca, cb = mix(c0, c1, t0), mix(c0, c1, t1); wa, wb = w0 + (w1 - w0) * t0 ** 1.5, w0 + (w1 - w0) * t1 ** 1.5
            if b1 > 1e-5: s.face([m0 - q * b0, m0 + q * b0, m1 + q * b1, m1 - q * b1], [n - q * .5, n + q * .5, n + q * .5, n - q * .5], [ca, ca, cb, cb], [wa, wa, wb, wb], rnd)
            else: s.face([m0 - q * b0, m0 + q * b0, m1], [n - q * .5, n + q * .5, n], [ca, ca, cb], [wa, wa, wb], rnd)
        return L[-1][0]
    def stiel(s, P, r, c, w=(0, 1), seg=4):
        for (a, b), k in zip(zip(P, P[1:]), range(len(P))):
            a, b = Vector(a), Vector(b); d = (b - a).normalized(); e = d.cross(Vector((.3, .1, 1))).normalized(); f = d.cross(e); wa = w[0] + (w[1] - w[0]) * k / (len(P) - 1); wb = w[0] + (w[1] - w[0]) * (k + 1) / (len(P) - 1)
            for j in range(seg):
                g0, g1 = 2 * pi * j / seg, 2 * pi * (j + 1) / seg; n0, n1 = e * C(g0) + f * S(g0), e * C(g1) + f * S(g1); s.face([a + n0 * r, a + n1 * r, b + n1 * r, b + n0 * r], [n0, n1, n1, n0], [c] * 4, [wa, wa, wb, wb], .5)
    def kugel(s, m, r, c, w=1.0, n=6, fl=1.0):
        m = Vector(m)
        for i in range(3):
            t0, t1 = pi * i / 3, pi * (i + 1) / 3
            for j in range(n):
                g0, g1 = 2 * pi * j / n, 2 * pi * (j + 1) / n; q = lambda t, g: Vector((S(t) * C(g), C(t) * fl, S(t) * S(g))); Q = [q(t0, g0), q(t1, g0), q(t1, g1), q(t0, g1)]; Q = Q[:3] if i == 2 else ([Q[0], Q[1], Q[2]] if i == 0 else Q)
                s.face([m + z * r for z in Q], Q, [mix(c, (0, 0, 0), .25 * (1 - z.y) * .5) for z in Q], [w] * len(Q), .5)
    def blueten(s, m, n, l, b, heb, c0, c1, ach=None, w=1.0, off=0.0):           # Kranz aus Blütenblättern um die Achse
        m = Vector(m); u = (Vector(ach) if ach else X_).normalized(); e = u.cross(Vector((.2, .1, 1))).normalized(); f = u.cross(e)
        for i in range(n):
            g = 2 * pi * (i + off) / n + R(-.08, .08); d = e * C(g) + f * S(g); q = u.cross(d); p1 = m + d * l * .55 + u * heb * l * .4; p2 = m + d * l + u * heb * l; nn = u + d * .2; cm = mix(c0, c1, .6)
            s.face([m - q * b * .18, m + q * b * .18, p1 + q * b * .5, p1 - q * b * .5], [nn] * 4, [c0, c0, cm, cm], [w] * 4, .5); s.face([p1 - q * b * .5, p1 + q * b * .5, p2 + q * b * .22, p2 - q * b * .22], [nn] * 4, [cm, cm, c1, c1], [w] * 4, .5)
    def ab(s, name): o = s.done(name, ["Wiese"]); return o
G0, G1, G2, G3 = hx("#26330f"), hx("#5e7a2a"), hx("#83924a"), hx("#4c6a22")
ohne = []
def fertig(m, name): m.ab(name); prop(name)

# ================= Gräser =================
def busch(n, r, h0, h1, b, farben, neig=.5, seg=3):
    m = Pf()
    for i in range(n):
        a = R(0, 2 * pi); q = r * math.sqrt(random.random()); h = R(h0, h1); m.halm((C(a) * q, -.02, S(a) * q), a * -1 + pi / 2 + R(-.8, .8), h, h * R(.15, neig + .25 * q / r), b * R(.7, 1.2), G0, random.choice(farben), seg)
    return m
fertig(busch(38, .33, .10, .25, .017, [G1, G1, G3, G2], .55, 2), "Gras_Kurz")
fertig(busch(34, .27, .20, .46, .016, [G1, G3, G2, hx("#99a05a")], .6), "Gras_Lang")
m = busch(22, .24, .16, .36, .015, [G1, G3], .5)
for i in range(6):                         # blühende Halme mit Rispe
    a = R(0, 2 * pi); h = R(.42, .62); t = m.halm((R(-.05, .05), 0, R(-.05, .05)), a, h, h * .28, .006, G3, hx("#a89a62"), 4); d = Vector((S(a), 0, C(a)))
    for k in range(8): u = k / 8; p = t - Vector((d.x * .05 * u, .13 * u, d.z * .05 * u)); m.halm(p, a + R(-2.6, 2.6), .030, .012, .009, hx("#8c7a48"), hx("#b9a878"), 1, w0=.85)
fertig(m, "Gras_Rispe")
# fernes Büschel: wenige breite Halme
fertig(busch(18, .42, .15, .36, .034, [G1, G3, G2], .5, 2), "Gras_Fern")
# Schilf am See
m = Pf()
for i in range(16): a = R(0, 2 * pi); q = .28 * math.sqrt(random.random()); h = R(.8, 1.5); m.halm((C(a) * q, -.15, S(a) * q), R(0, 6.3), h, h * R(.1, .32), .022, hx("#3c4a1c"), hx("#93924e"), 5)
for i in range(4):
    a = R(0, 2 * pi); h = R(1.2, 1.65); x, z = C(a) * .14, S(a) * .14; t = Vector((x + R(-.06, .06), h, z + R(-.06, .06))); m.stiel([(x, -.15, z), t.lerp(Vector((x, 0, z)), .45), t], .005, hx("#7a7c40")); m.stiel([t - X_ * .18, t - X_ * .09, t - X_ * .02], .016, hx("#4a2c16"), (.8, 1), 7); m.stiel([t - X_ * .02, t + X_ * .07], .003, hx("#7a6a40"), (.95, 1))
fertig(m, "Schilf")

# ================= Blumen (kleine Gruppen von 25–40 cm) =================
def gruppe(n, r, f, gras=6):
    m = Pf()
    for i in range(gras): a = R(0, 2 * pi); q = r * math.sqrt(random.random()); h = R(.08, .2); m.halm((C(a) * q, -.01, S(a) * q), R(0, 6.3), h, h * .5, .010, G0, G1)
    for i in range(n): a = R(0, 2 * pi); q = r * math.sqrt((i + .5) / n); f(m, C(a) * q, S(a) * q)
    return m
def gaense(m, x, z):
    h = R(.10, .19); t = Vector((x + R(-.03, .03), h, z + R(-.03, .03))); m.stiel([(x, 0, z), t], .0022, G3, seg=3); u = Vector((R(-.3, .3), 1, R(-.3, .3))); m.blueten(t, 11, .021, .008, .12, hx("#f2f0ea"), hx("#ece6e4"), u); m.kugel(t + u.normalized() * .002, .0078, hx("#e2a81a"), 1, 6, .6)
fertig(gruppe(12, .20, gaense, 10), "Blume_Gaense")
def butter(m, x, z):
    h = R(.16, .32); t = Vector((x + R(-.05, .05), h, z + R(-.05, .05))); m.stiel([(x, 0, z), t], .0022, G3, seg=3); u = Vector((R(-.35, .35), 1, R(-.35, .35))); m.blueten(t, 5, .019, .021, .75, hx("#d89c08"), hx("#f0c81c"), u); m.kugel(t + u.normalized() * .004, .006, hx("#a89a20"), 1, 5)
fertig(gruppe(9, .20, butter, 10), "Blume_Butter")
def glocke(m, x, z):          # schottische Glockenblume
    a = R(0, 6.3); h = R(.22, .36); d = Vector((S(a), 0, C(a))); P = [Vector((x, 0, z)), Vector((x, h * .75, z)) + d * .01, Vector((x, h, z)) + d * .045, Vector((x, h * .96, z)) + d * .085]; m.stiel(P, .0022, G3, seg=3)
    for k in range(5):
        t = .45 + .55 * k / 4; i = min(2, int(t * 3)); p = P[i].lerp(P[i + 1], t * 3 - i if i < 2 else (t * 3 - 2)); e = Vector((d.x + R(-.6, .6), -.9, d.z + R(-.6, .6))).normalized(); q = p + e * .012; m.blueten(q, 5, .024, .013, 2.0, hx("#5a62b8"), hx("#7f7fd8"), e, .9)
    for k in range(3): m.halm((x, 0, z), R(0, 6.3), R(.1, .2), .09, .012, G0, G1)
fertig(gruppe(8, .20, glocke, 6), "Blume_Glocke")
def mohn(m, x, z):
    h = R(.28, .46); t = Vector((x + R(-.06, .06), h, z + R(-.06, .06))); m.stiel([(x, 0, z), t.lerp(Vector((x, 0, z)), .4) + Vector((.01, 0, 0)), t], .0024, G3, seg=3); u = Vector((R(-.4, .4), 1, R(-.4, .4)))
    m.blueten(t, 4, .036, .050, .55, hx("#3a0606"), hx("#c8240e"), u); m.blueten(t, 4, .030, .044, .85, hx("#3a0606"), hx("#b81c0c"), u, 1., .5); m.kugel(t + u.normalized() * .008, .008, hx("#26301a"), 1, 6)
    for k in range(3): m.halm((x, 0, z), R(0, 6.3), R(.1, .2), .1, .014, G0, G3)
fertig(gruppe(6, .24, mohn, 8), "Blume_Mohn")
def distel(m, x, z):
    h = R(.45, .8); P = [Vector((x, 0, z)), Vector((x + .015, h * .5, z)), Vector((x + R(-.05, .05), h, z + R(-.05, .05)))]; m.stiel(P, .0055, hx("#5a6a48"), seg=5)
    for k in range(9):
        a = k * 2.4; y = h * (.04 + .075 * k); l = .20 * (1 - k / 13); m.halm((x, y, z), a, l * .55, l, .040 * (1 - k / 14), hx("#46583a"), hx("#7f9068"), 3, w0=y / h * .8, w1=y / h * .8 + .1)
        for s_ in (-1, 1): m.halm((x + S(a) * l * .4, y + l * .28, z + C(a) * l * .4), a + s_ * .9, l * .16, l * .30, .018, hx("#5a6c48"), hx("#a3ac8c"), 1, w0=y / h * .8, w1=y / h * .8 + .1)
    K = [P[2]] + ([Vector((x + .11 * S(g), h * .82, z + .11 * C(g))) for g in (R(0, 3), R(3, 6))])
    for p in K[1:]: m.stiel([(x + .01, h * .62, z), p], .004, hx("#5a6a48"), (.6, .85))
    for p in K:
        m.kugel(p + X_ * .016, .022, hx("#5e7048"), 1, 8, 1.1)
        for r_, n, l in ((.010, 9, .044), (.018, 13, .034)): 
            for k in range(n): g = 2 * pi * k / n + R(-.1, .1); m.halm(p + Vector((S(g) * r_ * .6, .032, C(g) * r_ * .6)), g, l, l * .55 * r_ / .018, .008, hx("#7a2c7e"), hx("#b45cb0"), 2, w0=1)
fertig(gruppe(2, .13, distel, 6), "Blume_Distel")
def finger(m, x, z):          # Fingerhut
    h = R(.75, 1.1); lean = Vector((R(-.08, .08), 0, R(-.08, .08))); at = lambda t: Vector((x, h * t, z)) + lean * t * t; m.stiel([at(0), at(.4), at(.75), at(1)], .006, hx("#55682e"), seg=5); a0 = R(0, 6.3)
    for k in range(9): a = k * 2.4; m.halm((x, .02, z), a, R(.10, .18), R(.16, .24), .055, G0, hx("#5f7838"), 3)
    for k in range(19):
        t = .36 + .62 * k / 18; a = a0 + (k % 3 - 1) * .75 + R(-.2, .2); g = 1 - .72 * k / 18; p = at(t); d = Vector((S(a), -.75, C(a))).normalized(); e = d.cross(X_).normalized(); f = d.cross(e); L = []
        for u, r_ in ((0, .005), (.35, .010), (.75, .013), (1, .016)): L.append([p + d * .052 * g * u + (e * C(q) + f * S(q)) * r_ * g for q in [2 * pi * j / 6 for j in range(6)]])
        for i in range(3):
            c0, c1 = mix(hx("#d9a0c0"), hx("#a83a80"), i / 3), mix(hx("#d9a0c0"), hx("#a83a80"), (i + 1) / 3)
            for j in range(6): j2 = (j + 1) % 6; mi = p + d * .026; m.face([L[i][j], L[i][j2], L[i + 1][j2], L[i + 1][j]], [L[i][j] - mi, L[i][j2] - mi, L[i + 1][j2] - mi, L[i + 1][j] - mi], [c0, c0, c1, c1], [t * .9] * 4, .5)
fertig(gruppe(2, .15, finger, 5), "Blume_Fingerhut")
# Farn: gefiederte Wedel
m = Pf()
for i in range(9):
    a = 2 * pi * i / 9 + R(-.25, .25); L_ = R(.45, .70); d = Vector((S(a), 0, C(a))); q = Vector((C(a), 0, -S(a))); H = R(.55, .85); at = lambda t: d * L_ * t * .95 + X_ * (L_ * H * (t - .62 * t ** 2.3)); m.stiel([at(k / 6) for k in range(7)], .0035, hx("#4e5a24"), (0, .9), 3)
    for k in range(2, 20):
        t = k / 20; l = .17 * S(pi * min(1, t * 1.02 + .04) ** .8) * (L_ / .6) + .012; p = at(t)
        for s_ in (-1, 1):
            e = (q * s_ + d * .45 - X_ * .12).normalized(); b = .020 * (1 - t * .5); n = X_ + d * .2; f_ = d * b; c0, c1 = hx("#33481a"), mix(hx("#5d7c2c"), hx("#88954a"), t * .6); w = .15 + .75 * t; mi = p + e * l * .55 - X_ * l * .05
            m.face([p - f_ * .5, p + f_ * .5, mi + f_ * .55, mi - f_ * .45], [n] * 4, [c0, c0, c1, c1], [w] * 4, i / 9); m.face([mi - f_ * .45, mi + f_ * .55, p + e * l - X_ * l * .16], [n] * 3, [c1] * 3, [w] * 3, i / 9)
fertig(m, "Farn")
# Heidekraut
m = Pf()
for i in range(30):
    a = R(0, 6.3); q = .20 * math.sqrt(random.random()); h = R(.16, .30); p = Vector((C(a) * q, 0, S(a) * q)); t = p * 1.5 + X_ * h; m.stiel([p, t], .002, hx("#4a3a24"), seg=3)
    for k in range(9): u = .35 + .65 * k / 9; g = k * 2.4; pp = p.lerp(t, u); c = random.choice([hx("#8a4a86"), hx("#a868a0"), hx("#74386e")]) if u > .55 else hx("#4a5a2a"); m.halm(pp, g, .012, .016, .011, c, c, 1, w0=u, w1=u)
fertig(m, "Heide")
# Ginsterblüten: lockere gelbe Tupfer zum Aufsetzen auf Busch_A (Radius .78)
m = Pf()
for i in range(230):
    a = R(0, 6.3); y = R(.05, 1); r = .80 * math.sqrt(max(.05, 1 - (y - .30) ** 2 * .9)); p = Vector((C(a) * r, y * 1.18 + .06, S(a) * r)); u = Vector((C(a), .7, S(a))); m.blueten(p, 4, .024, .022, .5, hx("#c88a06"), hx("#ecc01e"), u, .35)
fertig(m, "Ginster_Blueten")

# ================= Schmetterling (Flügel getrennt durch UV.x: 0 Rumpf, 1 rechts, −1 links) =================
def falter(name, c0, c1, c2, auge=None):
    m = Pf(); m.stiel([(0, 0, -.012), (0, .001, .002), (0, .001, .012)], .0022, hx("#1c1610"), (0, 0), 5)
    for s_ in (-1, 1):
        m.stiel([(0, .002, .012), (s_ * .006, .006, .022)], .0004, hx("#1c1610"), (0, 0), 3)
        for U, z in (([(0, .006), (.012, .019), (.028, .026), (.034, .018), (.030, .006), (.018, .000), (0, .000)], 0), ([(0, .001), (.016, .000), (.026, -.006), (.026, -.017), (.018, -.026), (.008, -.022), (0, -.006)], 1)):
            mi = (sum(u[0] for u in U) / len(U), sum(u[1] for u in U) / len(U)); K = lambda u: (s_ * u[0], 0, u[1])
            for a, b in zip(U, U[1:] + U[:1]):
                am, bm_ = [(mi[0] + (q[0] - mi[0]) * .76, mi[1] + (q[1] - mi[1]) * .76) for q in (a, b)]; 
                for P_, C_ in (((mi, am, bm_), (c0, c1, c1)), ((am, a, b, bm_), (c1, c2, c2, c1))): m.face([K(p) for p in P_], [(0, 1, 0)] * len(P_), C_, [s_] * len(P_), .5)
            if auge: e = (U[3][0] * .72, U[3][1] * .8); m.face([(s_ * (e[0] + .0045 * C(g)), .0006, e[1] + .0045 * S(g)) for g in [2 * pi * j / 7 for j in range(7)]], [(0, 1, 0)] * 7, [auge] * 7, [s_] * 7, .5)
    o = m.done(name, ["Falter"]); prop(name)
falter("Falter_A", hx("#a8380e"), hx("#c8541a"), hx("#1e1410"), hx("#6a7ac0")); falter("Falter_B", hx("#e6d85a"), hx("#ecdf72"), hx("#d8c850"), hx("#d88a20")); falter("Falter_C", hx("#4a6ad0"), hx("#6a8ae0"), hx("#e4e6ee"))

# ================= Fledermaus (Spannweite 34 cm; UV.x wie beim Falter = Flügel, Betrag nach außen wachsend) =================
m = Pf(); br, dk = hx("#2a1f1a"), hx("#171214")
for a, b, r in (((0, 0, -.05), (0, .002, .0), .017), ((0, .002, .0), (0, .006, .03), .016)): m.stiel([a, b], r, br, (0, 0), 8)
m.kugel((0, .008, .042), .017, br, 0, 8); m.kugel((0, 0, -.05), .017, br, 0, 8)
for s_ in (-1, 1):
    m.face([(s_ * .004, .018, .040), (s_ * .016, .014, .042), (s_ * .016, .040, .040)], [(0, .2, 1)] * 3, [br, br, dk], [0] * 3, .5)
    A, E, W = Vector((s_ * .010, .008, .015)), Vector((s_ * .065, .012, .030)), Vector((s_ * .095, .012, .052)); T_ = [Vector((s_ * .175, .008, .030)), Vector((s_ * .150, .004, -.030)), Vector((s_ * .100, .002, -.052)), Vector((s_ * .050, .001, -.050)), Vector((s_ * .010, .0, -.045))]; w = lambda p: p.x / .175
    for a, b in ((A, E), (E, W)) + tuple((W, t) for t in T_[:3]): m.stiel([a, b], .0022, br, (w(a), w(b)), 4)
    for a, b, o in ((T_[0], T_[1], W), (T_[1], T_[2], W), (T_[2], T_[3], E), (T_[3], T_[4], A)):
        k = (a + b) / 2; k = k.lerp(o, .22); 
        for P_ in ((o, a, k), (o, k, b)): m.face(P_, [(0, 1, 0)] * 3, [br, dk, dk], [w(p) for p in P_], .5)
    for P_ in ((W, T_[2], E), (E, T_[3], A)): m.face(P_, [(0, 1, 0)] * 3, [br, dk, br], [w(p) for p in P_], .5)
m.done("Fledermaus", ["Falter"]); prop("Fledermaus")

# ================= Hase (0,30 m Rücken) und Fuchs (0,40 m Schulter): Haut aus einem Guss =================
def augen(x, y, z, r):
    for s_ in (-1, 1): bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=2, radius=r); o = obj("au", bm, "Tierauge"); o.location = V(s_ * x, y, z); [setattr(p, "use_smooth", True) for p in o.data.polygons]
def nase(y, z, r): bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=2, radius=r); o = obj("na", bm, "Tierauge"); o.scale = (1.2, 1, .8); o.location = V(0, y, z)
K = [[(0, .185, -.13, .085), (0, .205, -.03, .080), (0, .195, .07, .066), (0, .215, .13, .050)], [(0, .225, .13, .044), (0, .275, .17, .042), (0, .268, .215, .030), (0, .258, .235, .022)], [(0, .175, -.21, .030)]]
for s_ in (-1, 1):
    K += [[(s_ * .020, .305, .150, .012, .8), (s_ * .030, .360, .120, .017, .6), (s_ * .036, .420, .085, .014, .6), (s_ * .038, .450, .068, .006, .6)], [(s_ * .058, .150, -.12, .058, .8), (s_ * .066, .080, -.075, .030), (s_ * .066, .035, -.135, .016), (s_ * .066, .014, -.075, .015), (s_ * .066, .012, -.02, .013)], [(s_ * .036, .170, .09, .032), (s_ * .038, .090, .085, .015), (s_ * .038, .016, .098, .012), (s_ * .038, .012, .118, .011)]]
koerper(K, "Fell_Hase", .0068, 5, .55, rau=.003); augen(.034, .283, .183, .0085); prop("Hase")
K = [[(0, .385, -.24, .078), (0, .395, -.08, .078), (0, .39, .10, .088), (0, .41, .20, .078)], [(0, .42, .20, .074), (0, .49, .28, .056), (0, .535, .335, .052)], [(0, .54, .335, .056, 1.15), (0, .530, .375, .046, 1.1), (0, .510, .425, .023), (0, .499, .474, .013)],
     [(0, .40, -.28, .034), (0, .36, -.38, .046), (0, .30, -.50, .060), (0, .25, -.62, .052), (0, .235, -.71, .018)]]
for s_ in (-1, 1):
    K += [[(s_ * .030, .575, .325, .020, .8), (s_ * .042, .620, .315, .014, .7), (s_ * .048, .655, .308, .005, .7)], [(s_ * .046, .37, -.23, .062, .7), (s_ * .056, .27, -.20, .036, .8), (s_ * .056, .17, -.265, .018), (s_ * .056, .05, -.250, .014), (s_ * .056, .015, -.228, .017)], [(s_ * .046, .36, .17, .052, .7), (s_ * .052, .24, .165, .024), (s_ * .052, .13, .175, .017), (s_ * .052, .04, .165, .014), (s_ * .052, .015, .185, .017)]]
koerper(K, "Fell_Fuchs", .0095, 5, .6, rau=.004); augen(.030, .553, .390, .0085); nase(.504, .489, .0095); prop("Fuchs")
export(OUT)
