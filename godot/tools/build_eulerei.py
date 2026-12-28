# Eulerei von innen: vier Eulenarten aus einzelnen Federn (Leib und Kopf getrennt, damit sie den Kopf drehen können), runder Turmraum mit offenen Bögen,
# Sitzbalken, Nistlöchern und Dachstuhl, Misthaufen, Kleckse, Kiste mit verirrter Post, alter Brief, Futternapf, Mistschaufel → assets/env/eulerei.glb. Vorn = +z, Boden y = 0.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
D = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(D, "..", "assets", "env", "eulerei.glb")
src = open(os.path.join(D, "build_plants.py")).read(); exec(src[src.index("class Mesh"):src.index("def card(")], globals())
random.seed(1612); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos; G_ = Vector((0, -1, 0))
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
T = lambda P, r, m, k=8: tube("t", P, r, m, k, False)
hx = lambda h: tuple(int(h[i:i + 2], 16) / 255 for i in (1, 3, 5))
mix = lambda a, b, t: tuple(p + (q - p) * t for p, q in zip(a, b))
heller = lambda c, k: tuple(min(1, max(0, q * k)) for q in c)

# ================= Eulen =================
class Fd(Mesh):
    def feder(s, p, d, n, L, w, c0, c1, c2, wolb=.18, m=0):          # Wurzel p, Richtung d, Außenseite n; c0 Wurzel, c1 Fläche, c2 Spitze/Saum
        d = d.normalized(); q = d.cross(n).normalized(); n = q.cross(d).normalized(); i = len(s.v)
        P = [p, p + d * L * .45 + q * w * .5 - n * w * wolb, p + d * L * .45 + n * w * wolb * .4, p + d * L * .45 - q * w * .5 - n * w * wolb,
             p + d * L * .84 + q * w * .34 - n * w * wolb, p + d * L * .84 + n * w * wolb * .2, p + d * L * .84 - q * w * .34 - n * w * wolb, p + d * L]
        s.v += P; s.n += [(n + q * k * .55).normalized() for k in (0, 1, 0, -1, 1, 0, -1, 0)]; s.c += [(*c, 1) for c in (c0, c1, mix(c1, c0, .5), c1, c2, mix(c2, c0, .6), c2, c2)]; s.uv += [(0, 0)] * 8
        for f in ((0, 1, 2), (0, 2, 3), (1, 4, 5, 2), (2, 5, 6, 3), (4, 7, 5), (5, 7, 6)): s.f.append(tuple(i + k for k in f)); s.m.append(m)
    def kugel(s, c, r, achse, farbe, m, n=14, k=10, flach=1.0):        # Farbe aus Winkel zur Achse
        i = len(s.v); a = achse.normalized(); u = a.orthogonal().normalized(); v = a.cross(u)
        for j in range(k + 1):
            t = pi * j / k
            for l in range(n + 1): f = 2 * pi * l / n; h = (u * C(f) + v * S(f)) * S(t) + a * C(t) * flach; s.v.append(c + h * r); s.n.append(((u * C(f) + v * S(f)) * S(t) * flach + a * C(t)).normalized()); s.c.append((*farbe(t), 1)); s.uv.append((0, 0))
        for j in range(k):
            for l in range(n): o = i + j * (n + 1) + l; s.f.append((o, o + n + 1, o + n + 2, o + 1)); s.m.append(m)

def eule(name, ruecken, rdunkel, bauch, strich, gesicht, rand, auge, herz=0, ohren=0, bauch_k=1.0, flecken=.35):
    def prof(y):                                                    # Halbachsen und Versatz in Höhe y
        def el(c, r, ry): t = (y - c) / ry; return r * math.sqrt(max(0, 1 - t * t)) if abs(t) < 1 else 0
        b = el(.185, .108, .165); k = el(.368, .098, .082); s_ = 60
        r = math.log(math.exp(b * s_) + math.exp(k * s_) - 1) / s_ if y < .37 else k
        zo = .012 * max(0, min(1, (y - .26) / .1)) - .02 * max(0, .16 - y) / .16; return r, r * .94, zo
    def P(a, y): rx, rz, zo = prof(y); return Vector((S(a) * rx, y, C(a) * rz + zo))
    def N(a, y):
        n = (P(a + .02, y) - P(a - .02, y)).cross(P(a, min(.448, y + .004)) - P(a, max(.024, y - .004))); return (n if n.dot(Vector((S(a), 0, C(a)))) > 0 else -n).normalized() if n.length > 1e-9 else Vector((0, 1, 0))
    def haut(m, y0, y1, k):                                          # Unterlage, damit nichts durchscheint
        ys = [y0 + (y1 - y0) * j / k for j in range(k + 1)]; i = len(m.v)
        for y in ys:
            for l in range(25): a = 2 * pi * l / 24; p = P(a, y); zo = prof(y)[2]; m.v.append(Vector((p.x * .955, y, (p.z - zo) * .955 + zo))); m.n.append(N(a, y)); m.c.append((*heller(ruecken if C(a) < .25 else bauch, .62), 1)); m.uv.append((0, 0))
        for j in range(k):
            for l in range(24): o = i + j * 25 + l; m.f.append((o, o + 1, o + 26, o + 25)); m.m.append(0)
    def gefieder(m, y0, y1, dy, kopf):
        y = y0; z = 0
        while y < y1:
            r = prof(y)[0]; w = .023 if not kopf else .015; L = .044 if not kopf else .028; n = max(5, int(2 * pi * r / (w * .62))); z += 1
            for l in range(n):
                a = 2 * pi * (l + .5 * (z % 2)) / n + R(-.03, .03); vorn = C(a)
                if kopf and vorn > .1 and .315 < y < .425 and any((Vector((S(a) * prof(y)[0], y)) - Vector((q * .037, .372))).length < .043 for q in (-1, 1)): continue
                if not kopf and .10 < y < .29 and vorn < .42: w2 = 0                   # hier liegen die Flügel
                p = P(a, y) + N(a, y) * .001; g = min(1, max(0, (vorn - .05) * 3)) if not kopf else (min(1, max(0, (vorn - .35) * 3)) if y < .33 else 0)
                c = mix(heller(ruecken, R(.86, 1.12)), heller(bauch, R(.94, 1.05)), g); hin = (G_ + N(a, y) * .16 + Vector((R(-.08, .08), 0, 0))).normalized(); hin = (hin - N(a, y) * hin.dot(N(a, y)) * .82).normalized()
                dunkel = random.random() < flecken; k0 = mix(rdunkel, strich, g)
                m.feder(p, hin, N(a, y), L * R(.9, 1.12), w * R(.92, 1.1), k0 if dunkel or g < .5 else mix(c, k0, .35), c, mix(c, k0, .55) if dunkel and g < .5 else heller(c, 1.08))
            y += dy
    leib = Fd(); haut(leib, .022, .335, 22); gefieder(leib, .045, .325, .0145, False)
    # Schwanz: sechs lange Federn nach hinten unten
    for q in range(7): x = (q - 3) * .012; leib.feder(Vector((x * .6, .12, -.088 - .002 * (q % 2))), Vector((x * .9, -.13, -.055)), Vector((x * 2, .35, -1)).normalized(), .165, .03, rdunkel, heller(ruecken, .9 + .1 * (q % 2)), rdunkel)
    # Flügel, angelegt: von den Handschwingen hoch zu den kleinen Decken
    for s in (-1, 1):
        for y, a0, a1, n, L, w, ab in ((.165, 1.75, 2.55, 6, .165, .026, .010), (.20, 1.45, 2.5, 8, .135, .028, .014), (.235, 1.15, 2.45, 10, .085, .027, .018), (.262, 1.0, 2.4, 11, .06, .026, .020), (.285, .95, 2.35, 11, .05, .025, .019), (.303, 1.0, 2.3, 11, .042, .024, .014)):
            for i in range(n):
                a = (a0 + (a1 - a0) * (i + .5) / n) * s; q = P(a, y); nn = N(a, y); p = q + nn * ab; hin = G_ * 1.0 + Vector((-s * .10, 0, -.42 if L > .1 else -.18)); hin = hin - nn * hin.dot(nn) * .9; c = heller(ruecken, R(.8, 1.08)); fl = random.random()
                leib.feder(p, hin, nn, L * R(.95, 1.06), w, rdunkel, c, mix(c, bauch, .55) if fl < flecken else mix(c, rdunkel, .45), .12)
    # Beine und Krallen
    for s in (-1, 1):
        for q in range(18): a = 2 * pi * q / 18; p = Vector((s * .042 + S(a) * .021, .062, .022 + C(a) * .021)); leib.feder(p, Vector((-S(a) * .2, -1, -C(a) * .2)), Vector((S(a), .1, C(a))), .05, .016, heller(bauch, .8), bauch, bauch)
        for q in range(3):
            a = (q - 1) * .5; P_ = [Vector((s * .042, .022, .028)), Vector((s * .042 + S(a) * .025, .020, .028 + C(a) * .026)), Vector((s * .042 + S(a) * .045, .010, .028 + C(a) * .046)), Vector((s * .042 + S(a) * .052, -.004, .028 + C(a) * .054))]
            i = len(leib.v)
            for j, p in enumerate(P_):
                rr = (.0085, .0085, .006, .001)[j]; fa = hx("#8a7348") if j < 2 else hx("#14110e")
                for l in range(8): f = 2 * pi * l / 8; h = Vector((C(a), 0, -S(a))) * C(f) + Vector((0, 1, 0)) * S(f); leib.v.append(p + h * rr); leib.n.append(h); leib.c.append((*fa, 1)); leib.uv.append((0, 0))
            for j in range(3):
                for l in range(8): o = i + j * 8 + l; u = i + j * 8 + (l + 1) % 8; leib.f.append((o, u, u + 8, o + 8)); leib.m.append(0)
    leib.done("x", ["Federn"]); prop("Eule_" + name)
    # ---- Kopf (Drehachse = y durch den Ursprung)
    k = Fd(); haut(k, .285, .446, 14); gefieder(k, .30, .418, .0105, True)
    for z, t in enumerate((.86, .72, .58, .45, .32, .20, .09)):          # Scheitel: Ringe über die Kuppel, von außen nach innen
        n = max(4, int(2 * pi * S(t) * .098 / .0088))
        for l in range(n):
            a = 2 * pi * (l + .5 * (z % 2)) / n + R(-.05, .05); p = Vector((S(a) * S(t) * .099, .368 + C(t) * .083, C(a) * S(t) * .094 + .012)); nn = Vector((S(a) * S(t) / .098, C(t) / .082, C(a) * S(t) / .092)).normalized()
            hin = Vector((S(a) * C(t), -S(t), C(a) * C(t))); hin = hin - nn * hin.dot(nn) * .9; du = random.random() < flecken; c = heller(ruecken, R(.86, 1.12)); k.feder(p, hin, nn, .027 * R(.9, 1.1), .015, rdunkel if du else heller(ruecken, .7), c, mix(c, rdunkel, .55) if du else heller(c, 1.08), .10)
    for s in (-1, 1):
        ma = Vector((s * .036, .372, .096)); bl = Vector((s * .34, .02, 1)).normalized(); u = Vector((0, 1, 0)); v = u.cross(bl).normalized(); u = bl.cross(v)
        for ring, (r0, L, w, n) in enumerate(((.030, .024, .012, 30), (.012, .036, .011, 26))):       # Schleier: außen dunkler Saum, innen Strahlen
            for l in range(n):
                a = 2 * pi * (l + .5 * ring) / n; e = v * S(a) + u * C(a); lang = 1.0
                if herz: lang = 1.0 + .42 * max(0, -C(a - s * .35)) ; 
                if e.x * s < -.55: lang *= .72                                 # zur Schnabelwurzel hin kürzer
                p = ma + e * r0 * (1 if ring else lang) + bl * (.004 if ring else -.012) ; k.feder(p, e * 1.0 - bl * (.18 if ring else .55), bl, L * lang, w, mix(gesicht, strich, .30 if ring else .1), gesicht, mix(gesicht, strich, .25) if ring else rand, .05)
        ir = auge; k.kugel(ma + bl * .0005, .0205, bl, lambda t: hx("#050505") if t < .60 else (ir if t < 1.05 else hx("#0c0a08")), 1, 18, 14, .72)
        # Lid: dunkler Rand, leicht grimmig
        for l in range(9): a = -1.15 + 2.3 * l / 8; e = v * S(a) + u * C(a); k.feder(ma + e * .030 + bl * .010, -e * .9 + bl * .55, (bl + e * .6).normalized(), .017, .010, rdunkel, mix(gesicht, rdunkel, .55), rdunkel, .02)
    # Schnabel, gebogen
    i = len(k.v); PS = [(.366, .100, .0125), (.360, .1125, .0110), (.350, .1185, .0085), (.340, .1175, .0050), (.332, .113, .0008)]; hb = hx("#2b2620") if auge != hx("#0a0807") else hx("#c9b48a")
    for y, z_, r in PS:
        for l in range(10): f = 2 * pi * l / 10; k.v.append(Vector((C(f) * r * .8, y + S(f) * r * .5, z_ + S(f) * r * .9))); k.n.append(Vector((C(f), S(f) * .3, S(f) + .3)).normalized()); k.c.append((*heller(hb, 1.25 if l < 5 else .8), 1)); k.uv.append((0, 0))
    for j in range(4):
        for l in range(10): o = i + j * 10 + l; w_ = i + j * 10 + (l + 1) % 10; k.f.append((o, w_, w_ + 10, o + 10)); k.m.append(1)
    for s in (-1, 1):                                                 # Borsten um den Schnabel
        for l in range(7): k.feder(Vector((s * .008, .374 - l * .003, .099)), Vector((s * .55, -.35 - l * .12, .55)), Vector((0, .2, 1)), .026, .007, mix(gesicht, strich, .2), gesicht, gesicht, .05)
    if ohren:
        for s in (-1, 1):
            for l in range(7): k.feder(Vector((s * (.046 + .004 * (l % 3)), .425 - .003 * l, .030 - .006 * l)), Vector((s * (.42 + .05 * (l % 3)), 1, -.12 - .05 * l)), Vector((s * .4, .1, 1)), .072 - .005 * l, .017, rdunkel, rdunkel, heller(ruecken, .9), .1)
    k.done("x", ["Federn", "Eulenauge"]); prop("Eule_%s_Kopf" % name)

SCHWARZ = hx("#0a0807"); GELB = hx("#f0b010"); ORANGE = hx("#e8761a")
eule("Kauz", hx("#7d5c3c"), hx("#3a2716"), hx("#d3bd98"), hx("#5c4026"), hx("#b79e7c"), hx("#4a3421"), SCHWARZ)
eule("Schleier", hx("#c08f4e"), hx("#7d6a58"), hx("#f3ead6"), hx("#c79c62"), hx("#f6f0e4"), hx("#a8743a"), SCHWARZ, 1, 0, 1, .22)
eule("Schnee", hx("#f1efe9"), hx("#5b554f"), hx("#fbfaf6"), hx("#a9a298"), hx("#ffffff"), hx("#ece8df"), GELB, 0, 0, 1, .16)
eule("Uhu", hx("#8a6232"), hx("#1f150c"), hx("#c69a5c"), hx("#2b1c0f"), hx("#a8865a"), hx("#2a1c10"), ORANGE, 0, 1, 1, .6)

# ================= Turmraum (Mitte = Ursprung, innen Radius 5,2; Eingang bei +z) =================
RI, RA, H = 5.2, 5.75, 7.4
w_ = lathe("wand", (0, 0, 0), [(RI, 0), (RA, 0), (RA, H), (RI, H), (RI, 0)], "Stein_Bruch", 72)
FEN = [pi + (k - 2) * (pi / 3.6) for k in range(5)]          # Bögen auf der Seite gegenüber der Tür und seitlich
cuts = []
def dreh(o, a, r, y): o.rotation_euler = (0, 0, a); o.location = V(S(a) * r, y, C(a) * r); return o
for a in FEN: cuts.append(dreh(prism("cut", (0, 0, 0), "z", arch_pts(1.15, 1.35), 1.8, None, CUT), a, 5.45, 2.35))
NIST = []
for z, y in enumerate((1.05, 1.62)):
    for q in range(26):
        a = 2 * pi * (q + .5 * z) / 26
        if abs(math.atan2(S(a), C(a))) < .42: continue
        NIST.append((a, y)); cuts.append(dreh(prism("cut", (0, 0, 0), "z", arch_pts(.36, .20, .20), .62, None, CUT), a, 5.2, y))
subtract(w_, cuts); bpy.context.view_layer.update()
for a in FEN:                                                 # Fensterbank und Bogenkranz
    o = B(0, 0, 0, 1.45, .13, .80, "Stein_Trim", .02); dreh(o, a, 5.42, 2.29)
    AP = arch_pts(1.15, 1.35)[1:-1]
    for i in range(len(AP) - 1):
        (x0, y0), (x1, y1) = AP[i], AP[i + 1]; L_ = math.hypot(x1 - x0, y1 - y0); mx, my = (x0 + x1) / 2, (y0 + y1) / 2; al = math.atan2(y1 - y0, x1 - x0); nx, ny = -S(al), C(al)
        if mx * nx + (my - 1) * ny < 0: nx, ny = -nx, -ny
        o = box("k", (0, 0, 0), (L_ + .03, .17, .16), "Stein_Trim", .012); q = Matrix.Rotation(a, 4, "Z") @ Matrix.Rotation(-al, 4, "Y"); o.matrix_world = Matrix.Translation(V(*(Vector((S(a) * 5.17, 2.35 + my + ny * .085, C(a) * 5.17)) + Vector((C(a), 0, -S(a))) * (mx + nx * .085)))) @ q
lathe("sockel", (0, 0, 0), [(RI - .10, 0), (RI - .10, .34), (RI - .03, .42), (RI + .05, .42), (RI + .05, 0), (RI - .10, 0)], "Stein_Trim", 72)
lathe("sims", (0, 0, 0), [(RI + .05, 6.9), (RI - .05, 6.9), (RI - .20, 7.12), (RI - .20, 7.30), (RI + .05, 7.30), (RI + .05, 6.9)], "Stein_Trim", 72)
lathe("boden", (0, 0, 0), [(0, -.3), (RA, -.3), (RA, 0), (0, 0)], "Stein_Bruch", 72)
# Dachstuhl: Kegel aus Brettern, Sparren, Kehlbalken
lathe("dach", (0, 0, 0), [(RA + .05, H - .1), (RA + .1, H), (.1, H + 4.3), (.06, H + 4.2), (RA - .15, H - .1), (RA + .05, H - .1)], "Holz_Dunkel", 48)
for q in range(12): a = 2 * pi * q / 12 + .13; T([(S(a) * 5.35, H - .02, C(a) * 5.35), (S(a) * .18, H + 3.95, C(a) * .18)], .085, "Holz_Balken", 6)
lathe("kehl", (0, 0, 0), [(2.85, H + 1.72), (3.02, H + 1.72), (3.02, H + 1.88), (2.85, H + 1.88), (2.85, H + 1.72)], "Holz_Balken", 24); lathe("nabe", (0, 0, 0), [(0, H + 3.4), (.2, H + 3.45), (.24, H + 3.7), (.24, H + 4.1), (0, H + 4.2)], "Holz_Balken", 16)
prop("Eulerei_Innen")
# Sitzbalken: drei Lagen, jede versetzt; Klötze an der Wand, Kratzspuren egal. Enden stecken in der Mauer.
STANGEN = []
for lage, (y, ab, dr) in enumerate(((3.05, 3.1, .35), (4.25, 2.0, 1.45), (5.45, 1.0, 2.5))):
    for s in (-1, 1):
        d = Vector((S(dr), 0, C(dr))); q = Vector((C(dr), 0, -S(dr))) * s * ab; L_ = math.sqrt(5.35 ** 2 - ab ** 2); p0 = q - d * L_; p1 = q + d * L_
        T([(*(p0 + (p1 - p0) * t + Vector((R(-.02, .02), 0, 0)))[:1], y + R(-.012, .012) - .05 * S(t * pi), (p0 + (p1 - p0) * t).z) for t in (0, .2, .4, .6, .8, 1)], .062, "Rinde", 10); STANGEN.append((y, tuple(p0), tuple(p1)))
        for e in (p0, p1): a = math.atan2(e.x, e.z); o = B(0, 0, 0, .26, .30, .34, "Stein_Trim", .02); dreh(o, a, 5.12, y - .02)
prop("Eulerei_Balken")

# ================= Kleinzeug =================
def haufen(name, r, h, n, seed):
    m = Fd(); i = 0; RN, SN = 20, 64
    for j in range(RN + 1):
        for l in range(SN + 1):
            a = 2 * pi * (l % SN) / SN; q = j / RN; w = noise.noise(Vector((S(a) * 1.7 + seed, C(a) * 1.7, q * 1.3))); rr = r * q * (1 + .20 * w); y = h * (1 - q ** 1.7) * (1 + .28 * noise.noise(Vector((S(a) * q * 4, C(a) * q * 4, seed + 3))) + .10 * noise.noise(Vector((S(a) * q * 13, C(a) * q * 13, seed)))) - .012 * (j == RN) ; f = .7 * noise.noise(Vector((S(a) * q * 6 + 5, C(a) * q * 6, seed))) + .5 * noise.noise(Vector((S(a) * q * 17, C(a) * q * 17 + 4, seed))) + .30 * (1 - q)
            m.v.append(Vector((S(a) * rr, max(y, -.012), C(a) * rr))); m.n.append(Vector((S(a) * q * h / r * 1.5, 1, C(a) * q * h / r * 1.5)).normalized()); c = mix(hx("#4a3c28"), hx("#7d7462"), min(1, max(0, .5 + f))); c = mix(c, hx("#e4e0d2"), min(1, max(0, (f - .10) * 5))); m.c.append((*c, 1)); m.uv.append((0, 0))
    for j in range(RN):
        for l in range(SN): o = j * (SN + 1) + l; m.f.append((o, o + SN + 1, o + SN + 2, o + 1)); m.m.append(0)
    for q in range(n):                                       # Strohhalme und Federn stecken darin
        a = R(0, 2 * pi); t = R(0, 1) ** .6; p = Vector((S(a) * r * t, h * (1 - t ** 1.7) * .95, C(a) * r * t)); d = Vector((S(a) * R(-.4, 1.2) + R(-.6, .6), R(.05, .75), C(a) * R(-.4, 1.2) + R(-.6, .6))).normalized(); c = hx("#b39a55") if q % 4 else hx("#e8e2d2")
        m.feder(p - d * .04, d, Vector((R(-1, 1), 1.4, R(-1, 1))).normalized(), R(.10, .24) if q % 4 else R(.09, .15), .006 if q % 4 else .024, heller(c, .7), heller(c, R(.8, 1.1)), c, .1)
    for q in range(9): a = R(0, 6.28); t = R(.3, 1.05); m.kugel(Vector((S(a) * r * t, max(.012, h * (1 - t ** 1.7) + .008) if t < 1 else .012, C(a) * r * t)), R(.014, .022), Vector((1, 0, .3)), lambda t_: hx("#38322b"), 0, 8, 5, 1.9)     # Gewölle
    m.done("x", ["Eulenmist"]); prop(name)
haufen("Eulenmist_A", .52, .27, 70, 1.0); haufen("Eulenmist_B", .66, .20, 90, 7.0)
def klecks(name, r, seed):
    m = Fd(); n = 40; m.v.append(Vector((0, .006, 0))); m.n.append(Vector((0, 1, 0))); m.c.append((*hx("#d9d6c8"), 1)); m.uv.append((0, 0))
    for ring, (q, y) in enumerate(((.45, .011), (.86, .009), (1.0, .0015))):
        for l in range(n): a = 2 * pi * l / n; rr = r * q * (1 + .32 * noise.noise(Vector((S(a) * 2.6 + seed, C(a) * 2.6, 0))) + (.42 * max(0, noise.noise(Vector((S(a) * 7, C(a) * 7 + seed, 3)))) if ring else 0)); m.v.append(Vector((S(a) * rr, y, C(a) * rr))); m.n.append(Vector((S(a) * .4 * ring, 1, C(a) * .4 * ring)).normalized()); m.c.append((*(hx("#5a5344") if ring == 0 and l % 7 < 2 else hx("#f0eee4")), 1)); m.uv.append((0, 0))
    for l in range(n): m.f.append((0, 1 + l, 1 + (l + 1) % n)); m.m.append(0)
    for ring in range(2):
        for l in range(n): o = 1 + ring * n + l; u = 1 + ring * n + (l + 1) % n; m.f.append((o, o + n, u + n, u)); m.m.append(0)
    m.done("x", ["Klecks_Frisch"]); prop(name)
klecks("Eulenklecks_A", .13, 2.0); klecks("Eulenklecks_B", .10, 9.0)
def brief(x, y, z, yaw, neig, farbe, siegel, seed, w=.21, h=.135):
    random.seed(seed); M_ = Matrix.Translation(V(x, y, z)) @ Matrix.Rotation(yaw, 4, "Z") @ Matrix.Rotation(neig, 4, "X"); L = []
    def tu(c, s, m, b=.0012, ro=0): o = box("e", (0, 0, 0), s, m, b); o.matrix_world = M_ @ Matrix.Translation(V(*c)) @ Matrix.Rotation(ro, 4, "Z"); L.append(o); return o
    tu((0, .0, 0), (w, .005, h), farbe)
    for i, l in enumerate((.62, .48, .55, .30)): tu((-w * .02 + R(-.008, .008), .0029, -h * .20 + i * h * .155), (w * l, .0006, .0035), "Tinte", 0)
    tu((w * .37, .0030, -h * .28), (.026, .0008, .032), "Stoff_Rot" if siegel else "Tinte", 0)
    # Rückseite: Klappe und Siegel
    for s in (-1, 1): tu((s * w * .20, -.0029, -h * .04), (w * .52, .0008, .0016), "Papier_Alt", 0, s * .52)
    o = cyl("s", (0, 0, 0), .014, .004, "Siegellack", 14, bev=.0012); o.matrix_world = M_ @ Matrix.Translation(V(0, -.0066, h * .08)); L.append(o)
brief(0, .003, 0, 0, 0, "Papier_Alt", 1, 5); prop("Brief_Alt")
# Kiste „Unzustellbar“: Bretterkiste ohne Deckel, voll mit Umschlägen
random.seed(12); KH, KB, KT = .42, .86, .54
for s in (-1, 1):
    for j in range(3): B(0, .075 + j * .138, s * KT / 2, KB, .128, .02, "Holz_Kiste", .004); B(s * KB / 2, .075 + j * .138, 0, .02, .128, KT + .02, "Holz_Kiste", .004)
    for q in (-1, 1): B(q * (KB / 2 - .04), KH / 2, s * (KT / 2 + .018), .07, KH, .018, "Holz_Kiste", .004); [cyl("n", (q * (KB / 2 - .04), .075 + j * .138, s * (KT / 2 + .027)), .006, .003, "Eisen", 8).__setattr__("rotation_euler", (pi / 2, 0, 0)) for j in range(3)]
B(0, .012, 0, KB, .024, KT, "Holz_Kiste", .004)
for q in range(46): brief(R(-.30, .30), .20 + q * .0042 + R(0, .01), R(-.17, .17), R(-.7, .7) + (pi / 2 if q % 5 == 0 else 0), R(-.16, .16), "Papier_Alt" if q % 3 else "Papier", q % 2, 100 + q)
random.seed(5)
for q in range(7): brief(-.32 + q * .105, .43 + R(-.02, .03), R(-.1, .1), R(-.3, .3) + pi / 2, R(.9, 1.25), "Papier_Alt" if q % 2 else "Papier", 1, 300 + q)
prop("Postkiste")
# Futternapf aus Stein und Mistschaufel
random.seed(8); lathe("na", (0, 0, 0), [(.0, 0), (.17, 0), (.205, .02), (.225, .09), (.215, .105), (.195, .10), (.17, .045), (0, .035)], "Stein_Trim", 36); prop("Futternapf")
for q in range(60): a = R(0, 6.28); r = R(0, .15) ** 1 ; o = box("k", (0, 0, 0), (R(.03, .045), .013, R(.02, .03)), "Keks", .004); rot(o, R(-.5, .5), R(0, 3), R(-.5, .5)); o.location = V(S(a) * r, .055 + (.15 - r) * R(.0, .5), C(a) * r)
prop("Eulenkekse")
T([(0, .28, -.0), (0, .75, -.02), (0, 1.22, -.03)], .0155, "Holz_Hell", 12); T([(-.065, 1.235, -.03), (.065, 1.235, -.03)], .014, "Holz_Hell", 10); T([(0, .22, .0), (0, .40, -.002)], .019, "Eisen", 12)
bm = bmesh.new(); GP = [[bm.verts.new(V((i / 8 - .5) * (.25 - .02 * j / 6), .26 - .27 * j / 6, .03 * ((i / 8 - .5) * 2) ** 2 + .012 * S(j / 6 * pi))) for i in range(9)] for j in range(7)]
[bm.faces.new((GP[j][i], GP[j][i + 1], GP[j + 1][i + 1], GP[j + 1][i])) for j in range(6) for i in range(8)]; bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bmesh.ops.solidify(bm, geom=bm.faces, thickness=.004); smooth_by_angle(obj("bl", bm, "Eisen"), 50); prop("Mistschaufel")
export(OUT); print("STANGEN", [(y, [round(q, 2) for q in a], [round(q, 2) for q in b]) for y, a, b in STANGEN])
