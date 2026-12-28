# Gewächshaus drei von innen: Glashalle mit Eisenrippen, Beete, Pflanztische und Pflanzen aus einzelnen, gewölbten Blättern (Farbe je Ecke):
# bissige Geranie (Ober- und Unterkiefer getrennt), Giftige Tentakula, Hüpfknolle, Kicherschoten, Riesenblätter, Farn, Hängeampel, Leuchtblume, Trog der Teufelsschlinge,
# Gießkanne, Topfstapel, Erdsack → assets/env/gewaechs.glb. Vorn = +z, Boden y = 0.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
D = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(D, "..", "assets", "env", "gewaechs.glb")
src = open(os.path.join(D, "build_plants.py")).read(); exec(src[src.index("class Mesh"):src.index("def card(")], globals())
random.seed(1991); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos; UP = Vector((0, 1, 0))
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
T = lambda P, r, m, k=8: tube("t", P, r, m, k, False)
hx = lambda h: tuple((int(h[i:i + 2], 16) / 255) for i in (1, 3, 5))
mix = lambda a, b, t: tuple(p + (q - p) * t for p, q in zip(a, b))
heller = lambda c, k: tuple(min(1, max(0, q * k)) for q in c)
def bez(a, b, c, n): return [(a * (1 - t) ** 2 + b * 2 * t * (1 - t) + c * t * t) for t in [i / n for i in range(n + 1)]]

_prop = prop
def prop(name):                                                     # Eckfarben auch bei gemischten Teilen mitnehmen (Teile ohne Farbe werden weiß)
    ms = [o for o in bpy.context.scene.objects if o.type == "MESH" and o.name not in FERTIG]
    for o in ms:
        if "Col" not in o.data.color_attributes: c = o.data.color_attributes.new("Col", "BYTE_COLOR", "CORNER"); c.data.foreach_set("color_srgb", [1.0] * (4 * len(c.data)))
        o.data.color_attributes.active_color_index = o.data.color_attributes.find("Col"); o.data.color_attributes.render_color_index = o.data.color_attributes.find("Col")
    _prop(name); FERTIG.update(o.name for o in bpy.context.scene.objects)
FERTIG = set()
class Pf(Mesh):
    def blatt(s, p, d, n, L, W, c0, c1, bieg=.35, kiel=.18, k=8, zack=0.0, ader=.72, form=1.0, m=0, well=0.0):
        # Wurzel p, Richtung d, Oberseite n; biegt sich zur Spitze nach unten; fünf Punkte je Querreihe, helle Mittelrippe
        d = d.normalized(); q = d.cross(n).normalized(); n = q.cross(d).normalized(); i0 = len(s.v); P = p.copy(); dd = d.copy(); ph = R(0, 9)
        for j in range(k + 1):
            t = j / k; b = W * .5 * (S(pi * t ** (.62 * form)) ** .85 if 0 < t < 1 else 0.0) + (.004 if j == 0 else 0)
            if zack and j % 2: b *= 1 - zack
            nn = q.cross(dd).normalized(); hoch = well * W * S(t * 14 + ph)
            for x in (-1, -.5, 0, .5, 1):
                s.v.append(P + q * b * x + nn * (kiel * b * abs(x) - .10 * b * x * x + hoch * x)); s.n.append((nn - q * kiel * (1 if x > 0 else -1 if x < 0 else 0) * 1.2).normalized())
                c = mix(c0, c1, t * .8 + .2 * abs(x)); c = heller(c, 1 / ader if x == 0 else (1.0 if abs(x) < 1 else .86)); s.c.append((*heller(c, R(.95, 1.05)), 1)); s.uv.append((x * .5 + .5, t))
            P = P + dd * L / k; dd = (dd - UP * bieg / k * (1 + t)).normalized()
        for j in range(k):
            for l in range(4): o = i0 + j * 5 + l; s.f.append((o, o + 1, o + 6, o + 5)); s.m.append(m)
    def stiel(s, pts, r0, r1, c0, c1, k=7, m=0):
        i0 = len(s.v); s.tube(pts, [r0 + (r1 - r0) * i / (len(pts) - 1) for i in range(len(pts))], k, m); n = len(pts)
        for i in range(i0, len(s.v)): t = ((i - i0) // (k + 1)) / (n - 1); s.c[i] = (*mix(c0, c1, t), 1)
    def ei(s, c, r, farbe, achse=UP, n=16, k=12, m=0, form=None):
        i = len(s.v); a = achse.normalized(); u = a.orthogonal().normalized(); v = a.cross(u)
        for j in range(k + 1):
            t = pi * j / k; h = C(t); w = S(t) * (form(j / k) if form else 1)
            for l in range(n + 1): f = 2 * pi * l / n; q = u * C(f) + v * S(f); s.v.append(c + (q * w * r[0] + a * h * r[1])); s.n.append((q * S(t) / r[0] + a * h / r[1]).normalized()); s.c.append((*farbe(j / k, f), 1)); s.uv.append((l / n, j / k))
        for j in range(k):
            for l in range(n): o = i + j * (n + 1) + l; s.f.append((o, o + n + 1, o + n + 2, o + 1)); s.m.append(m)
    def zahn(s, p, d, L, r, m=0, c=(.92, .88, .70)):
        d = d.normalized(); u = d.orthogonal().normalized(); v = d.cross(u); i = len(s.v)
        for l in range(6): f = 2 * pi * l / 6; q = u * C(f) + v * S(f); s.v.append(p + q * r); s.n.append(q); s.c.append((*heller(c, .8), 1)); s.uv.append((0, 0))
        s.v.append(p + d * L); s.n.append(d); s.c.append((*c, 1)); s.uv.append((0, 1))
        for l in range(6): s.f.append((i + l, i + (l + 1) % 6, i + 6)); s.m.append(m)
G1, G2, G3 = hx("#1E4A1C"), hx("#3F7A2A"), hx("#7FA63C"); BL = ["Blattwerk"]
def topf(r, h, m="Terrakotta", y=0.0, x=0.0, z=0.0):
    lathe("to", (x, y, z), [(0, .0), (r * .68, 0), (r * .92, h * .78), (r * 1.06, h * .78), (r * 1.10, h * .82), (r * 1.10, h * .98), (r * 1.04, h), (r * .93, h), (r * .90, h * .88), (0, h * .90)], m, 36)
    bm = bmesh.new(); bmesh.ops.create_circle(bm, cap_ends=True, radius=r * .92, segments=28)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=2, use_grid_fill=True)
    for v in bm.verts: v.co = V(x + v.co.x, y + h * .91 + .02 * noise.noise(Vector((v.co.x * 25, v.co.y * 25, r))), z + v.co.y)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); obj("er", bm, "Erde")
def rosette(m, c, n, L, W, hoch, c0, c1, bieg, streu=.25, **k):
    for i in range(n):
        a = 2 * pi * i / n * 1.0 + R(-streu, streu) + (i // 7) * .4; h = hoch * R(.7, 1.25); d = Vector((S(a), h, C(a))).normalized()
        m.blatt(c + Vector((S(a), 0, C(a))) * .02, d, (UP - d * d.dot(UP) + Vector((S(a), 0, C(a))) * .01), L * R(.75, 1.1), W * R(.85, 1.15), heller(c0, R(.85, 1.15)), heller(c1, R(.9, 1.1)), bieg * R(.8, 1.2), **k)

# ================= Bissige Geranie =================
topf(.17, .26); m = Pf()
for k in range(3):
    a = k * 2.1; m.stiel(bez(Vector((S(a) * .05, .22, C(a) * .05)), Vector((S(a) * .10, .5, C(a) * .10)), Vector((S(a) * .02, .78, C(a) * .02 - .01)), 12), .014, .011, G1, G2)
    for t in (.36, .5, .62): p = Vector((S(a) * .09, .22 + .56 * t, C(a) * .09)); q = a + t * 9; m.blatt(p, Vector((S(q), .35, C(q))), UP, .15, .12, G1, G2, .5, zack=.22, k=9)
rosette(m, Vector((0, .24, 0)), 14, .24, .17, .55, G1, G2, .7, zack=.18, k=9); m.done("x", BL); prop("Geranie")
RO, RD, RI = hx("#D8262E"), hx("#8E0F1E"), hx("#5B0714")
def kiefer(oben):
    m = Pf(); s_ = 1 if oben else -1
    m.ei(Vector((0, .0, .015)), (.088, .10), lambda t, f: mix(RI, RD, abs(C(f))), Vector((0, 0, 1)), 22, 14, form=lambda t: 1)
    n0 = len(m.v)
    for i in range(n0):                                            # halbe Schale: innen hohl gedrückt
        v = m.v[i]
        if v.y * s_ < 0: m.v[i] = Vector((v.x * .93, s_ * .012 + v.y * -.18, v.z))
    for ring, (L, W, el) in enumerate(((.13, .10, .15), (.12, .095, .55), (.09, .08, 1.0))):       # Blütenblätter
        n = 9 - ring * 2
        for l in range(n):
            a = -pi * .62 + pi * 1.24 * l / (n - 1) + R(-.06, .06); d = Vector((S(a), s_ * el, C(a) * .9)).normalized(); p = Vector((S(a) * .066, s_ * (.018 + ring * .022), C(a) * .066 + .015)); m.blatt(p, d, Vector((0, s_, 0)) if ring < 2 else Vector((S(a), s_ * .4, C(a))), L, W, RD, heller(RO, R(.9, 1.15)), .10 * s_, .25, 10, well=.02, ader=.85)
    for l in range(11):
        a = -pi * .55 + pi * 1.1 * (l + (0 if oben else .5)) / 10; p = Vector((S(a) * .080, s_ * .006, C(a) * .088 + .015)); m.zahn(p, Vector((-S(a) * .15, -s_, -C(a) * .1)), .040 if l % 2 else .056, .0075)
    if not oben: m.blatt(Vector((0, .008, -.02)), Vector((0, .15, 1)), UP, .15, .05, hx("#B0435C"), hx("#E07A90"), .5, -.2, 8)
    m.done("x", BL); prop("Geranie_Oben" if oben else "Geranie_Unten")
kiefer(True); kiefer(False)

# ================= Giftige Tentakula =================
topf(.30, .40, "Stein_Trim"); m = Pf(); DR, DG = hx("#5A1622"), hx("#33401C")
for i in range(13):
    a = 2 * pi * i / 13 + R(-.15, .15); r = R(.35, .75); h = R(.6, 1.35); p0 = Vector((S(a) * .08, .34, C(a) * .08)); p1 = Vector((S(a) * r * .55, .4 + h * 1.35, C(a) * r * .55)); p2 = Vector((S(a) * r, .30 + h * .62, C(a) * r)); P = bez(p0, p1, p2, 22)
    for j in range(16, 23): w = (j - 16) * .32; P[j] = P[15] + (P[15] - P[14]).normalized() * (.05 * (j - 15)) * .7 + Vector((S(a) * S(w), -C(w) + 1, C(a) * S(w))) * .05
    m.stiel(P, .030, .006, DG, DR, 9)
    for j in range(2, 20):
        for q in (-1, 1): t = (P[j + 1] - P[j]).normalized(); o = t.cross(Vector((S(a), 0, C(a)))).normalized() * q + UP * .3; m.zahn(P[j] + o * .018 * (1 - j / 24), o, .030, .005, 0, hx("#C9B77A"))
rosette(m, Vector((0, .36, 0)), 12, .50, .16, .5, DG, DR, 1.0, zack=.35, k=13); m.done("x", BL); prop("Tentakula")

# ================= Hüpfknolle: Zwiebel mit Trieb und zwei Wurzelfüßen =================
m = Pf(); ZW, ZD = hx("#C58A4A"), hx("#6E3B1C")
m.ei(Vector((0, .115, 0)), (.085, .085), lambda t, f: mix(ZW, ZD, .5 + .5 * S(f * 9 + t * 3) * .6), UP, 26, 14, form=lambda t: 1.0 if t > .3 else .62 + t * 1.27)
for q in (-1, 1): m.stiel(bez(Vector((q * .035, .05, 0)), Vector((q * .06, .02, .01)), Vector((q * .055, .012, .07)), 8), .016, .010, ZD, ZW)
for i in range(11): a = 2 * pi * i / 11; m.stiel(bez(Vector((S(a) * .03, .04, C(a) * .03)), Vector((S(a) * .06, .03, C(a) * .06)), Vector((S(a) * .07, .008, C(a) * .07)), 5), .004, .0015, ZD, hx("#D9C7A0"), 5)
rosette(m, Vector((0, .19, 0)), 5, .17, .045, 2.6, G2, G3, .4, k=7); m.done("x", BL); prop("Huepfknolle")

# ================= Kicherschoten =================
topf(.22, .24); m = Pf(); RS, RH = hx("#C65B8A"), hx("#F0B6CF")
for i in range(7):
    a = 2 * pi * i / 7 + R(-.2, .2); r = R(.10, .28); h = R(.42, .78); e = Vector((S(a) * r, h, C(a) * r)); m.stiel(bez(Vector((0, .2, 0)), Vector((S(a) * r * .2, h * .9, C(a) * r * .2)), e, 10), .009, .006, G1, G3); m.ei(e, (.062, .085), lambda t, f: mix(RS, RH, .5 + .5 * C(f * 7)), Vector((S(a) * .5, -1, C(a) * .5)), 28, 12)
rosette(m, Vector((0, .22, 0)), 12, .30, .11, .45, G2, G3, .8); m.done("x", BL); prop("Kicherschote")

# ================= Riesenblatt, Farn, Ampel, Leuchtblume =================
def riesen(name, seed, farbe, spitze, n, H, L, W, z, topf_=True):
    random.seed(seed); m = Pf()
    if topf_: topf(.24, .34, "Terrakotta")
    for i in range(n):
        a = i * 2.4 + R(-.2, .2); h = H * R(.55, 1.1); r = .10 + .30 * R(.5, 1.1); e = Vector((S(a) * r, h, C(a) * r)); m.stiel(bez(Vector((S(a) * .03, .26 if topf_ else 0, C(a) * .03)), Vector((S(a) * r * .3, h * .8, C(a) * r * .3)), e, 8), .013, .007, farbe, spitze)
        d = Vector((S(a), .25, C(a))); m.blatt(e, d, UP + d * -.1, L * R(.8, 1.15), W * R(.85, 1.1), heller(farbe, R(.85, 1.1)), heller(spitze, R(.9, 1.1)), .95, .16, 14, zack=z, well=.03)
    m.done("x", BL); prop(name)
riesen("Riesenblatt_A", 3, G1, G2, 11, 1.35, .75, .52, .30); riesen("Riesenblatt_B", 4, hx("#28402A"), hx("#5E7F4A"), 14, .95, .85, .20, 0.0); riesen("Riesenblatt_C", 5, hx("#4A1F33"), hx("#8A4562"), 10, .8, .5, .34, .12)
def farn(name, seed, n, L, y0):
    random.seed(seed); m = Pf()
    for i in range(n):
        a = i * 2.4 + R(-.2, .2); l_ = L * R(.75, 1.1); P = bez(Vector((0, y0, 0)), Vector((S(a) * l_ * .45, y0 + l_ * R(.6, .85), C(a) * l_ * .45)), Vector((S(a) * l_ * .95, y0 + l_ * R(-.05, .25), C(a) * l_ * .95)), 20); m.stiel(P, .006, .002, G1, G3, 5)
        for j in range(2, 20):
            t = (P[j + 1] - P[j]).normalized(); q = t.cross(UP).normalized(); g = L * .26 * S(pi * min(1, (j + 1) / 20) ** .7) + .01
            for s_ in (-1, 1): m.blatt(P[j], q * s_ + t * .45, UP, g, g * .28, G1, heller(G2, R(.9, 1.2)), .5, .1, 4, zack=.25)
    m.done("x", BL)
farn("f", 6, 13, .85, .05); prop("Farn_Gross")
random.seed(7); topf(.16, .17, "Terrakotta", -.17); [T([(S(a) * .165, -.01, C(a) * .165), (S(a) * .06, .42, C(a) * .06), (0, .60, 0)], .004, "Eisen", 6) for a in (0, 2.09, 4.19)]; m = Pf()
for i in range(16):
    a = 2 * pi * i / 16 + R(-.1, .1); l_ = R(.35, 1.0); P = bez(Vector((S(a) * .08, -.02, C(a) * .08)), Vector((S(a) * .28, .10, C(a) * .28)), Vector((S(a) * .26, -l_, C(a) * .26)), 16); m.stiel(P, .005, .002, G1, G3, 5)
    for j in range(2, 17): q = a + (j % 2 * 2 - 1) * 1.1; m.blatt(P[j], Vector((S(q), -.25, C(q))), UP, .075, .055, G2, G3, .4, k=4)
m.done("x", BL); prop("Haengeampel")
topf(.15, .20); m = Pf(); BB, BH = hx("#2F6FB0"), hx("#A8E6F5")
for i in range(6):
    a = i * 1.05 + R(-.2, .2); r = R(.06, .2); h = R(.35, .62); e = Vector((S(a) * r, h, C(a) * r)); m.stiel(bez(Vector((0, .17, 0)), Vector((S(a) * r, h * .7, C(a) * r)), e, 8), .006, .004, G1, G2)
rosette(m, Vector((0, .18, 0)), 12, .26, .07, .8, G1, G2, .7)
g = Pf(); random.seed(7)
for o in m.v[:0]: pass
random.seed(77)
ENDE = [m.v[i] for i in range(0)]
m.done("x", BL); prop("Leuchtblume_Topf")
m = Pf()
for k, (x, y, z) in enumerate(((.10, .50, .08), (-.12, .42, .06), (.02, .60, -.10), (-.05, .52, .16), (.17, .38, -.04))):
    m.stiel(bez(Vector((x * .2, .17, z * .2)), Vector((x, y * .7, z)), Vector((x, y, z)), 7), .006, .004, G1, G2, 6, 1)
    for l in range(7): a = 2 * pi * l / 7; m.blatt(Vector((x, y, z)), Vector((S(a), .75, C(a))), Vector((-S(a), 1, -C(a))), .085, .042, BB, BH, .55, .2, 6, ader=.9)
    m.ei(Vector((x, y + .012, z)), (.012, .016), lambda t, f: (1, .95, .7), n=10, k=6)
m.done("x", ["Leuchtblatt", "Blattwerk"]); prop("Leuchtblume")

# ================= Trog der Teufelsschlinge (gesprungen) =================
for s_ in (-1, 1): B(s_ * .86, .30, 0, .16, .60, 1.3, "Stein_Trim", .03); B(0, .30, s_ * .58, 1.60, .60, .14, "Stein_Trim", .03)
B(0, .62, .60, 1.96, .06, .24, "Stein_Trim", .02); B(0, .62, -.60, 1.96, .06, .24, "Stein_Trim", .02); [B(s_ * .87, .62, 0, .24, .06, 1.0, "Stein_Trim", .02) for s_ in (-1, 1)]
m = Pf(); SW, SG = hx("#0E1A10"), hx("#24381C")
for i in range(90):                                                 # Knäuel aus armdicken Ranken
    a = R(0, 2 * pi); r = R(.1, .72); p = Vector((S(a) * r * 1.05, .5 + R(0, .12), C(a) * r * .72)); q = a + R(1.2, 2.6); e = Vector((S(q) * r, .5 + R(0, .25), C(q) * r * .72)); h = (p + e) * .5 + Vector((R(-.2, .2), R(.15, .50), R(-.15, .15))); rr = R(.012, .038); m.stiel(bez(p, h, e, 14), rr, rr * .55, heller(SW, R(.8, 1.3)), heller(SG, R(.7, 1.3)), 8)
m.done("x", ["Schlinge"]); prop("Schlingentrog")

# ================= Gießkanne, Topfstapel, Erdsack, Holzschild =================
lathe("gk", (0, 0, 0), [(0, 0), (.115, 0), (.125, .015), (.118, .03), (.118, .22), (.124, .235), (.10, .25), (.095, .25), (.112, .225), (.112, .03), (0, .03)], "Zink", 32); T([(0, .06, .11), (0, .13, .22), (0, .30, .34)], .017, "Zink", 12); lathe("br", (0, 0, 0), [(.02, 0), (.05, .035), (.05, .045), (0, .052)], "Zink", 20)
br = bpy.context.scene.objects[-1] if False else None
T([(0, .24, .08), (0, .36, .03), (0, .36, -.10), (0, .22, -.17), (0, .08, -.115)], .010, "Zink", 10)
prop("Giesskanne")
random.seed(9)
for i in range(6): topf(.11 - .002 * i, .15, "Terrakotta", .035 * i, .004 * S(i * 2), .004 * C(i * 3))
for i in range(4): topf(.08, .11, "Terrakotta", .028 * i, .24, .04)
prop("Topfstapel")
bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=48, v_segments=32, radius=1)
for v in bm.verts:
    x, y, z = v.co.x, v.co.z, v.co.y; k = (abs(x) ** 3.4 + abs(z) ** 3.4) ** (1 / 3.4); r_ = math.hypot(x, z); q = r_ / k if k > 1e-6 else 1; top = max(0, y); w = .02 * noise.noise(Vector((x * 4, y * 4, z * 4)))
    v.co = V(x * q * (.22 - .06 * top) + w, .02 + (y * .5 + .5) * .52 + w, z * q * (.15 - .05 * top) + w)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); smooth_by_angle(obj("sa", bm, "Sackleinen"), 70); lathe("er", (0, .50, 0), [(.12, 0), (.125, .035), (.10, .045), (.05, .06), (0, .065)], "Erde", 20); prop("Erdsack")

# ================= Pflanztisch (Lattentisch, 2,4 × 0,8) =================
for i in range(8): B(0, .86, -.35 + i * .10, 2.4, .035, .088, "Holz_Verwittert", .006)
for x in (-1.08, 0, 1.08): B(x, .82, 0, .07, .06, .78, "Holz_Verwittert", .008); [B(x, .41, z, .075, .82, .075, "Holz_Verwittert", .010) for z in (-.33, .33)]; B(x, .22, 0, .05, .05, .62, "Holz_Verwittert", .006)
for i in range(5): B(0, .26, -.26 + i * .13, 2.3, .025, .11, "Holz_Verwittert", .005)
prop("Pflanztisch")

# ================= Glashalle 16 × 10 (Ursprung Mitte, Tür in der Mitte der +z-Seite) =================
X, Z, H0 = 8.0, 5.0, 3.0; Fe = "Eisen_Gruen"; DACH = [(Z, H0), (4.35, 4.05), (3.0, 4.95), (1.5, 5.45), (0, 5.60)]
for s_ in (-1, 1):                                                  # Ziegelsockel mit Abdeckplatte
    for a, b in (((-X, -.85), (.85, X)) if s_ > 0 else ((-X, X),)): B((a + b) / 2, .40, s_ * (Z + .12), b - a + .24, .80, .24, "Ziegel_Dunkel", .01); B((a + b) / 2, .83, s_ * (Z + .10), b - a + .3, .07, .36, "Stein_Trim", .012)
    B(s_ * (X + .12), .40, 0, .24, .80, 2 * Z + .48, "Ziegel_Dunkel", .01); B(s_ * (X + .10), .83, 0, .36, .07, 2 * Z + .5, "Stein_Trim", .012)
rip = [-X + 1.6 * i for i in range(11)]
for x in rip:
    for s_ in (-1, 1):
        if not (s_ > 0 and abs(x) < .1): B(x, .86 + (H0 - .86) / 2, s_ * Z, .07, H0 - .86, .10, Fe, .008); lathe("ka", (x, H0 - .16, s_ * (Z - .02)), [(.05, 0), (.085, .06), (.09, .12), (.06, .16)], Fe, 14)
        T([(x, y, s_ * z) for z, y in DACH], .035, Fe, 8); P = [Vector((x, H0 - .55 + .75 * t, s_ * (Z - .05 - .62 * S(t * pi / 2) ** 1.4))) for t in [i / 8 for i in range(9)]]; T([tuple(p) for p in P], .014, Fe, 6); T([(x + .0, H0 - .05 + .13 * C(a), s_ * (Z - .30 + .13 * S(a))) for a in [i * pi / 7 for i in range(15)]], .010, Fe, 6)
for i in range(1, 40):                                              # feine Sprossen
    x = -X + .4 * i
    for s_ in (-1, 1):
        if i % 4 and not (s_ > 0 and abs(x) < .8): B(x, .86 + (H0 - .86) / 2, s_ * Z, .022, H0 - .86, .035, Fe, .003)
        if i % 4: T([(x, y, s_ * z) for z, y in DACH], .010, Fe, 5)
for s_ in (-1, 1):
    for y in (1.6, 2.3, H0): B(0, y, s_ * Z, 2 * X, .05 if y < H0 else .11, .05 if y < H0 else .13, Fe, .006)
    for z, y in DACH[1:4]: T([(-X, y, s_ * z), (X, y, s_ * z)], .022, Fe, 6)
    for i in range(-6, 7):                                          # Giebel
        z = i * .75; top = next((a[1] + (b[1] - a[1]) * (abs(z) - a[0]) / (b[0] - a[0]) for a, b in zip(DACH, DACH[1:]) if b[0] <= abs(z) <= a[0]), H0); B(s_ * X, .86 + (top - .86) / 2, z, .08 if i % 2 == 0 else .035, top - .86, .06 if i % 2 == 0 else .025, Fe, .005)
    for y in (1.6, 2.3, H0): B(s_ * X, y, 0, .05 if y < H0 else .12, .05 if y < H0 else .10, 2 * Z, Fe, .006)
T([(-X, 5.62, 0), (X, 5.62, 0)], .055, Fe, 10)
for s_ in (-1, 1): B(s_ * .82, 1.30, Z, .12, 2.60, .16, Fe, .012)
B(0, 2.56, Z, 1.76, .14, .16, Fe, .012)
def scheibe(P):
    bm = bmesh.new(); bm.faces.new([bm.verts.new(V(*p)) for p in P]); obj("gl", bm, "Glas_Schmutzig")
for s_ in (-1, 1):
    for a, b in (((-X, -.82), (.82, X)) if s_ > 0 else ((-X, X),)): scheibe([(a, .86, s_ * Z), (b, .86, s_ * Z), (b, H0, s_ * Z), (a, H0, s_ * Z)])
    for (z0, y0), (z1, y1) in zip(DACH, DACH[1:]): scheibe([(-X, y0, s_ * z0), (X, y0, s_ * z0), (X, y1, s_ * z1), (-X, y1, s_ * z1)])
    scheibe([(s_ * X, .86, Z)] + [(s_ * X, y, z) for z, y in DACH] + [(s_ * X, y, -z) for z, y in DACH[-2::-1]] + [(s_ * X, .86, -Z)])
scheibe([(-.82, 2.62, Z), (.82, 2.62, Z), (.82, H0, Z), (-.82, H0, Z)])
# Boden: Ziegelpflaster im Fischgrät, einzeln leicht verschoben
random.seed(12); bw, bd = .24, .118
for i in range(-34, 35):
    for j in range(-22, 23):
        pass
prop("Glashalle")
# Beete an der Rückwand und links/rechts: Steinkante mit Erde
def beet(name, w, d):
    B(0, .16, d / 2 - .06, w, .32, .12, "Ziegel_Dunkel", .012); [B(s_ * (w / 2 - .06), .16, 0, .12, .32, d, "Ziegel_Dunkel", .012) for s_ in (-1, 1)]; B(0, .34, d / 2 - .06, w + .04, .04, .18, "Stein_Trim", .010)
    bm = bmesh.new(); nx, nz = int(w / .09), int(d / .09); Q = [[bm.verts.new(V(-w / 2 + .1 + (w - .2) * i / nx, .27 + .055 * noise.noise(Vector((i * .35, j * .35, w))) + .03 * noise.noise(Vector((i * 1.1, j * 1.1, w))), -d / 2 + (d - .1) * j / nz)) for i in range(nx + 1)] for j in range(nz + 1)]
    [bm.faces.new((Q[j][i], Q[j][i + 1], Q[j + 1][i + 1], Q[j + 1][i])) for j in range(nz) for i in range(nx)]; bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("er", bm, "Erde"); smooth_by_angle(o, 80); prop(name)
beet("Beet_Lang", 7.0, 1.3); beet("Beet_Kurz", 3.2, 1.2)
export(OUT)
