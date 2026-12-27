# Seebad (Bonusgeschichte „Urlaub“) → assets/env/seebad.glb
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "seebad.glb")
random.seed(96); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos
B = lambda x, y, z, w, h, d, m, b=0.01: box("b", (x, y, z), (w, h, d), m, b)
def balken(a, b, w, h, m, bev=0.006):        # Balken von a nach b
    a, b = Vector(a), Vector(b); d = b - a; L = d.length; o = box("bk", (0, 0, 0), (w, h, L), m, 0)
    o.data.transform(Matrix.Identity(4)); yaw = math.atan2(d.x, d.z); pit = -math.asin(d.y / L); rot(o, x=pit)
    o.rotation_euler = (Matrix.Rotation(yaw, 3, "Z") @ Matrix.Rotation(pit, 3, "X")).to_euler(); o.location = V(*((a + b) / 2)); bevel(o, bev, 1); return o
def tuch(name, pts_fn, nu, nv, m, dick=0.006):     # Fläche aus fn(u, v) → (x, y, z)
    bm = bmesh.new(); G = [[bm.verts.new(V(*pts_fn(i / nu, j / nv))) for j in range(nv + 1)] for i in range(nu + 1)]
    uvl = bm.loops.layers.uv.new("UVMap")
    for i in range(nu):
        for j in range(nv):
            f = bm.faces.new((G[i][j], G[i + 1][j], G[i + 1][j + 1], G[i][j + 1]))
            for l, (a, b) in zip(f.loops, ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))): l[uvl].uv = (a / nu, b / nv)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj(name, bm, m)
    if dick: so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = dick; so.offset = 0; bake(o)
    smooth_by_angle(o, 60); return o

# ---- Liegestuhl: Ursprung Boden Mitte, sitzt man drin, schaut man nach +z
W = 0.56
for s in (-1, 1):
    x = s * W / 2; balken((x, 0.03, 0.52), (x, 1.02, -0.52), 0.032, 0.05, "Holz_Hell"); x2 = s * (W / 2 - 0.036); balken((x2, 0.03, -0.42), (x2, 0.42, 0.50), 0.03, 0.048, "Holz_Hell")
    balken((s * (W / 2 + 0.03), 0.62, -0.10), (s * (W / 2 + 0.03), 0.02, -0.46), 0.022, 0.04, "Holz_Hell")
    cylx("n", (x, 0.262, 0.276), 0.014, 0.10, "Messing", "x", 12, 0.002)
B(0, 1.02, -0.52, W + 0.05, 0.045, 0.045, "Holz_Hell"); B(0, 0.42, 0.50, W, 0.04, 0.045, "Holz_Hell"); B(0, 0.03, -0.42, W, 0.035, 0.04, "Holz_Hell"); B(0, 0.03, 0.52, W + 0.04, 0.035, 0.04, "Holz_Hell")
def lt(u, v):
    t = u; y = 1.02 + (0.43 - 1.02) * t; z = -0.52 + 1.02 * t; sag = 4 * t * (1 - t) * (0.27 + 0.02 * S(v * pi)); return ((v - 0.5) * 0.47, y - sag, z - sag * 0.12)
tuch("st", lt, 26, 8, "Liegentuch", 0.004); prop("Liegestuhl")
# Handtuch, über die Liege geworfen (liegt auf dem Tuch, Zipfel über die Lehne)
def ht(u, v):
    t = -0.22 + u * 1.12
    if t < 0: k = -t / 0.22; return ((v - 0.5) * 0.52, 1.055 - k * 0.34 + 0.004 * S(v * 19), -0.555 - 0.02 * S(k * pi) + 0.012 * S(v * 11 + k * 3))
    x, y, z = lt(min(1, t), v); return ((v - 0.5) * (0.52 - 0.03 * t), y + 0.02 + 0.008 * S(v * 9 + t * 13) * S(t * pi), z + 0.012)
tuch("ht", ht, 34, 12, "Handtuch", 0.010); prop("Handtuch_Liege")
def hz(u, v): return ((u - 0.5) * 0.44, 0.045 + 0.018 * S(v * pi) + 0.004 * noise.noise(Vector((u * 5, v * 5, 1))), (v - 0.5) * 0.30)
for k in range(3): o = tuch("hz", hz, 10, 8, "Handtuch", 0.032); o.location.z += k * 0.036
prop("Handtuch_Stapel")
def hl(u, v): return ((u - 0.5) * 0.8, 0.022 + 0.014 * noise.noise(Vector((u * 4, v * 7, 9))) + 0.006 * S(u * 14), (v - 0.5) * 1.7)
tuch("hl", hl, 16, 26, "Handtuch", 0.010); prop("Handtuch_Boden")

# ---- Sonnenschirm: Stiel leicht schräg nur in Godot; 8 Bahnen, Volant
cyl("st", (0, -0.3, 0), 0.022, 2.6, "Holz_Hell", 14, bev=0.004); lathe("kn", (0, 2.28, 0), [(0.0, 0.0), (0.03, 0.01), (0.036, 0.04), (0.02, 0.07), (0.0, 0.085)], "Messing", 14)
N = 8
for k in range(N):
    m = "Schirm_A" if k % 2 == 0 else "Schirm_B"
    def bahn(u, v, k=k):
        a = 2 * pi * (k + v) / N; r = 0.03 + 1.12 * u; bauch = 1 - 0.055 * u * S(v * pi); y = 2.29 - 0.50 * u ** 1.55 - 0.02 * S(v * pi) * u; return (C(a) * r * bauch, y, S(a) * r * bauch)
    tuch("bn", bahn, 10, 6, m, 0.004)
    def vol(u, v, k=k):
        a = 2 * pi * (k + v) / N; r = 1.15 * (1 - 0.055 * S(v * pi)); return (C(a) * r, 1.79 - 0.02 * S(v * pi) - u * (0.10 + 0.03 * abs(S(v * pi * 3))), S(a) * r)
    tuch("vl", vol, 3, 12, m, 0.004); a = 2 * pi * k / N; tube("rp", [(C(a) * 0.03, 2.27, S(a) * 0.03), (C(a) * 0.6, 2.08, S(a) * 0.6), (C(a) * 1.14, 1.775, S(a) * 1.14)], 0.006, "Eisen", 5)
    tube("sb", [(C(a) * 0.02, 1.62, S(a) * 0.02), (C(a) * 0.56, 2.07, S(a) * 0.56)], 0.005, "Eisen", 5)
prop("Sonnenschirm")

# ---- Badehäuschen: 1.9 × 2.2, Tür nach +z, Farbe über Material „Badehaus“
B(0, 0.13, 0, 2.0, 0.10, 2.2, "Holz_Verwittert"); 
for x in (-0.85, 0.85):
    for z in (-0.95, 0.95): B(x, -0.15, z, 0.14, 0.7, 0.14, "Holz_Verwittert")
hb, wh = 0.95, 2.0
for s in (-1, 1):
    for k in range(13): B(s * hb, 0.26 + k * 0.152, 0, 0.035, 0.158, 2.02, "Badehaus", 0.005).rotation_euler = (0, 0, 0)
for k in range(13): B(0, 0.26 + k * 0.152, -1.0, 1.9, 0.158, 0.035, "Badehaus", 0.005)
for s in (-1, 1):
    for k in range(13): B(s * 0.70, 0.26 + k * 0.152, 1.0, 0.50, 0.158, 0.035, "Badehaus", 0.005)
def giebel(z):
    n = 5
    for k in range(n):
        y = 2.235 + k * 0.145; w = 1.9 * (1 - (k + 0.35) / n); B(0, y, z, max(w, .12), 0.15, 0.035, "Badehaus", 0.004)
giebel(1.0); giebel(-1.0)
for s in (-1, 1):
    B(s * 0.96, 1.18, 1.02, 0.09, 2.02, 0.07, "Holz_Weiss"); B(s * 0.96, 1.18, -1.02, 0.09, 2.02, 0.07, "Holz_Weiss")
    L = math.hypot(1.12, 0.86); o = box("da", (0, 0, 0), (L, 0.045, 2.5), "Badehaus_Dach", 0.008); rot(o, z=-s * math.atan2(0.86, 1.12)); o.location = V(s * 0.55, 2.62, 0.05)
    balken((s * 1.13, 2.17, 1.29), (0, 3.05, 1.29), 0.03, 0.12, "Holz_Weiss")
    lathe("kn", (0, 3.02, 1.29), [(0.0, 0.0), (0.05, 0.03), (0.055, 0.07), (0.02, 0.10), (0.03, 0.14), (0.0, 0.24)], "Holz_Weiss", 14) if s == 1 else None
for x in (-0.44, 0.44): B(x, 1.14, 1.03, 0.08, 1.92, 0.05, "Holz_Weiss")
B(0, 2.12, 1.03, 0.96, 0.09, 0.05, "Holz_Weiss")
for k in range(6): B(-0.335 + k * 0.134, 1.13, 1.005, 0.13, 1.88, 0.03, "Holz_Weiss", 0.006)
B(0, 0.5, 1.03, 0.76, 0.1, 0.02, "Holz_Weiss"); B(0, 1.72, 1.03, 0.76, 0.1, 0.02, "Holz_Weiss"); cylx("kn", (0.30, 1.1, 1.05), 0.028, 0.05, "Messing", "z", 14, 0.006)
for k in range(3): B(0, 0.10 - k * 0.17, 1.25 + k * 0.24, 0.9, 0.04, 0.26, "Holz_Verwittert")
prop("Badehaus")

# ---- Seebrücke: Feld 4 m lang (z −2 … 2), Deckbreite 6, Oberkante 0; Geländer getrennt
for k in range(26): B(0, -0.035 + R(-.004, .004), -2 + (k + 0.5) * 4 / 26, 6.0 + R(-.03, .03), 0.055, 4 / 26 - 0.008, "Bohle", 0.006)
for x in (-2.7, 0, 2.7): B(x, -0.17, 0, 0.16, 0.22, 4.0, "Holz_Verwittert")
B(0, -0.38, 0, 5.8, 0.22, 0.22, "Holz_Verwittert")
for x in (-2.5, 2.5):
    cyl("pf", (x, -7.0, 0), 0.17, 6.55, "Holz_Verwittert", 16); cyl("al", (x, -7.0, 0), 0.185, 4.7, "Muschelbewuchs", 16); lathe("rg", (x, -0.62, 0), [(0.19, 0), (0.205, 0.02), (0.205, 0.09), (0.19, 0.11)], "Eisen", 18)
for s in (-1, 1): balken((s * 2.4, -2.6, 0), (-s * 2.4, -0.55, 0.12 * s), 0.10, 0.14, "Holz_Verwittert")
prop("Bruecke_Feld")
def gel(L, m="Eisen_Weiss"):
    n = 4
    for k in range(n + 1):
        z = -L / 2 + k * L / n
        if k < n: lathe("p", (0, 0, z), [(0.05, 0), (0.05, 0.05), (0.028, 0.10), (0.024, 0.5), (0.034, 0.53), (0.024, 0.56), (0.022, 0.98), (0.04, 1.02), (0.045, 1.07), (0.02, 1.12), (0.0, 1.125)], m, 12)
    for y, r in ((1.0, 0.026), (0.52, 0.014), (0.13, 0.014)): cylx("h", (0, y, 0), r, L, m, "z", 10)
    for k in range(n):
        z = -L / 2 + (k + 0.5) * L / n; tube("rg", [(0, 0.76 + 0.17 * S(2 * pi * i / 20), z + 0.17 * C(2 * pi * i / 20)) for i in range(20)], 0.010, m, 6, True)
        for s in (-1, 1): tube("sn", [(0, 0.76 + (0.03 + 0.12 * t) * S(t * 5.2 + (0 if s > 0 else pi)), z + s * 0 + (0.03 + 0.12 * t) * C(t * 5.2 + (0 if s > 0 else pi))) for t in [i / 14 for i in range(15)]], 0.007, m, 5)
        for j in range(3): cylx("st", (0, 0.325, z - 0.25 + j * 0.25), 0.007, 0.39, m, "y", 6)
gel(4.0); prop("Gelaender")

# ---- Pavillon am Brückenende: achteckig, r = 4, Kuppeldach; Boden auf 0
def ring8(r, y): return [(C(pi / 8 + k * pi / 4) * r, y, S(pi / 8 + k * pi / 4) * r) for k in range(8)]
for (x, y, z) in ring8(3.7, 0): lathe("s", (x, 0, z), [(0.13, 0), (0.13, 0.28), (0.09, 0.34), (0.065, 0.5), (0.06, 2.5), (0.09, 2.6), (0.12, 2.68), (0.12, 2.78)], "Eisen_Weiss", 14)
P = ring8(3.7, 0)
for k in range(8):
    a, b = P[k], P[(k + 1) % 8]; balken((a[0], 2.86, a[2]), (b[0], 2.86, b[2]), 0.14, 0.18, "Holz_Weiss")
    M_ = [(a[0] + (b[0] - a[0]) * t, 2.72 - 0.42 * (abs(2 * t - 1) ** 3.0), a[2] + (b[2] - a[2]) * t) for t in [i / 16 for i in range(17)]]; tube("bg", M_, 0.022, "Eisen_Weiss", 7)
    for i in (2, 4, 6, 8, 10, 12, 14): q = M_[i]; tube("bs", [q, (q[0], 2.80, q[2])], 0.009, "Eisen_Weiss", 5)
bm = bmesh.new(); RR = []
prof = [(4.35, 2.92), (4.30, 3.0), (3.5, 3.32), (2.6, 3.85), (1.75, 4.45), (1.15, 4.8), (0.9, 5.0)]
for r, y in prof: RR.append([bm.verts.new(V(*p)) for p in ring8(r, y)])
for i in range(len(RR) - 1):
    for k in range(8): bm.faces.new((RR[i][k], RR[i][(k + 1) % 8], RR[i + 1][(k + 1) % 8], RR[i + 1][k]))
bm.faces.new(RR[0]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); obj("dach", bm, "Pavillondach")
for k in range(8): tube("gr", [(C(pi / 8 + k * pi / 4) * r, y + 0.02, S(pi / 8 + k * pi / 4) * r) for r, y in prof], 0.035, "Holz_Weiss", 6)
lathe("lt", (0, 5.0, 0), [(0.85, 0), (0.9, 0.05), (0.7, 0.1), (0.7, 0.75), (0.95, 0.8), (0.95, 0.86), (0.5, 1.25), (0.12, 1.55), (0.05, 1.7), (0.13, 1.82), (0.05, 1.95), (0.02, 2.5), (0.0, 2.52)], "Pavillondach", 16); prop("Pavillon")

# ---- Leuchtturm (Kulisse, begehbar ist er nicht): 22 m
for k in range(6):
    y = k * 2.9; r0 = 2.6 - 1.2 * k / 6; r1 = 2.6 - 1.2 * (k + 1) / 6; lathe("lt", (0, y, 0), [(r0, 0), (r1, 2.9)], "Turm_Rot" if k % 2 else "Turm_Weiss", 40)
lathe("gl", (0, 17.4, 0), [(1.4, 0), (2.1, 0.35), (2.1, 0.55), (1.3, 0.56), (1.3, 1.0)], "Turm_Weiss", 40); lathe("gs", (0, 18.4, 0), [(1.15, 0), (1.15, 1.9)], "Leuchtglas", 24)
for k in range(12): a = k * pi / 6; tube("sp", [(C(a) * 1.17, 18.4, S(a) * 1.17), (C(a) * 1.17, 20.3, S(a) * 1.17)], 0.035, "Eisen", 6)
for k in range(24): a = k * pi / 12; tube("sp", [(C(a) * 2.0, 17.95, S(a) * 2.0), (C(a) * 2.0, 18.95, S(a) * 2.0)], 0.022, "Eisen", 5)
tube("rg", [(C(2 * pi * i / 40) * 2.0, 18.95, S(2 * pi * i / 40) * 2.0) for i in range(40)], 0.03, "Eisen", 6, True)
lathe("kp", (0, 20.3, 0), [(1.45, 0), (1.45, 0.1), (1.0, 0.7), (0.35, 1.15), (0.18, 1.3), (0.26, 1.5), (0.1, 1.7), (0.03, 2.6), (0, 2.62)], "Turm_Rot", 32)
for k, y in ((0, 4), (1, 9), (0, 14)): B(0, y, 2.62 - 1.2 * y / 17.4 - 0.05, 0.5, 0.9, 0.2, "Glas_Nacht", 0.02)
B(0, 1.1, 2.55, 1.1, 2.2, 0.25, "Holz_Tuer", 0.03); prop("Leuchtturm")

# ---- Möwe: Rumpf (Ursprung Füße), Flügel gesondert (Ursprung Schulter), Flügel angelegt
def ell(c, r, m, seg=24, n=14, fn=None):
    bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=n, radius=1.0)
    for v in bm.verts:
        x, y, z = v.co.x, v.co.z, -v.co.y; x, y, z = x * r[0], y * r[1], z * r[2]
        if fn: x, y, z = fn(x, y, z)
        v.co = V(x + c[0], y + c[1], z + c[2])
    o = obj("el", bm, m); smooth_by_angle(o, 80); return o
def leib(x, y, z):
    t = z / 0.21; k = 1 - 0.55 * max(0, -t) ** 1.6; return (x * k, y * k + 0.05 * max(0, t) ** 2 + 0.012 * max(0, -t), z)
ell((0, 0.185, 0), (0.075, 0.078, 0.21), "Moewe_Weiss", 28, 18, leib); ell((0, 0.315, 0.175), (0.048, 0.050, 0.056), "Moewe_Weiss")
tube("hs", [(0, 0.225, 0.12), (0, 0.27, 0.158), (0, 0.31, 0.172)], [0.06, 0.05, 0.042], "Moewe_Weiss", 16)
lathe("x", (0, 0, 0), [(0.0, 0.0), (0.001, 0.0005), (0, 0.001)], "Moewe_Weiss", 4)
tube("sn", [(0, 0.312, 0.215), (0, 0.310, 0.255), (0, 0.300, 0.283), (0, 0.284, 0.292)], [0.017, 0.0135, 0.009, 0.002], "Schnabel_Gelb", 12); ell((0, 0.296, 0.268), (0.006, 0.007, 0.011), "Schnabel_Fleck", 10, 8)
for s in (-1, 1):
    ell((s * 0.036, 0.326, 0.200), (0.010, 0.0105, 0.0105), "Moewe_Iris", 14, 10); ell((s * 0.0425, 0.3265, 0.2025), (0.0052, 0.0062, 0.0062), "Auge_Schwarz", 10, 8)
    tube("bn", [(s * 0.03, 0.13, -0.005), (s * 0.032, 0.07, -0.014), (s * 0.032, 0.012, 0.0)], 0.0065, "Moewe_Bein", 8)
    for a in (-0.42, 0, 0.42): tube("ze", [(s * 0.032, 0.008, 0.0), (s * 0.032 + S(a) * 0.055, 0.005, C(a) * 0.055)], [0.006, 0.003], "Moewe_Bein", 6)
    bm = bmesh.new(); m_ = [bm.verts.new(V(s * 0.032 + S(a) * r, 0.004, C(a) * r)) for a, r in ((0, 0), (-0.42, .052), (0, .046), (0.42, .052))]; bm.faces.new((m_[0], m_[1], m_[2])); bm.faces.new((m_[0], m_[2], m_[3])); obj("sh", bm, "Moewe_Bein")
for i in range(7):
    a = (i - 3) * 0.13; bm = bmesh.new(); L = 0.15; q = [(-.013, 0), (.013, 0), (.017, L * .8), (.008, L), (-.008, L), (-.017, L * .8)]
    bm.faces.new([bm.verts.new(V(S(a) * -l + C(a) * w * 1, 0.196 + 0.0015 * i, -0.155 - C(a) * l + S(a) * w)) for w, l in q]); o = obj("sf", bm, "Moewe_Weiss"); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.003; bake(o)
prop("Moewe_Rumpf")
def feder(x, z, L, b, yaw, m, y=0.0, neig=0.0):
    bm = bmesh.new(); pr = [(0, .5), (.25, .9), (.7, 1.), (.92, .6), (1., .1)]; li = []; re = []
    for t, w in pr:
        for s_, l in ((-1, li), (1, re)): px = s_ * w * b / 2; pz = -t * L; l.append(bm.verts.new(V(x + px * C(yaw) + pz * S(yaw), y + 0.004 * (1 - w) - neig * t, z - px * S(yaw) + pz * C(yaw))))
    for i in range(len(pr) - 1): bm.faces.new((li[i], re[i], re[i + 1], li[i + 1]))
    o = obj("fd", bm, m); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.0028; bake(o); return o
for s, nm in ((1, "Moewe_Fluegel_L"), (-1, "Moewe_Fluegel_R")):       # ausgebreitet: Schulter → ±x, Federn nach −z
    N = 20
    for i in range(N):
        t = i / (N - 1); x = s * (0.02 + 0.52 * t); L = 0.13 + 0.05 * S(t * 2.4) + 0.05 * max(0, t - .7); yaw = s * -(0.05 + 1.15 * max(0, t - 0.45) / 0.55) * -1
        feder(x, 0.045 - 0.05 * abs(t - 0.45) ** 1.3, L * (1.0 + 0.35 * max(0, t - 0.5)), 0.045, yaw, "Moewe_Schwarz" if t > .86 else "Moewe_Grau", 0.002 * (i % 3))
    for i in range(14):
        t = i / 13; feder(s * (0.02 + 0.47 * t), 0.052 - 0.05 * abs(t - 0.45) ** 1.3, 0.075, 0.05, s * 0.5 * max(0, t - .4), "Moewe_Grau", 0.010 + 0.001 * (i % 2))
    tube("ar", [(0, 0, 0.03), (s * 0.12, 0.012, 0.052), (s * 0.27, 0.010, 0.055), (s * 0.42, 0.004, 0.035), (s * 0.55, 0.0, -0.02)], [0.030, 0.022, 0.016, 0.010, 0.003], "Moewe_Grau", 10); prop(nm)
for s in (-1, 1):                                          # angelegt
    o = ell((s * 0.062, 0.215, -0.02), (0.022, 0.058, 0.165), "Moewe_Grau", 20, 14, lambda x, y, z: (x - s * 0.02 * max(0, -z / 0.165), y - 0.012 * z / 0.165 + 0.02 * max(0, -z / 0.165) ** 2, z))
    for i in range(5): feder(s * (0.052 - i * 0.004), -0.10 - 0.012 * i, 0.16 - i * 0.01, 0.032, s * -0.10, "Moewe_Schwarz", 0.215 + i * 0.007)
prop("Moewe_Angelegt")

# ---- Sandburg, Eimerchen, Schaufel, Wasserball, Rettungsring, Eis, Muscheln
def sand(c, r0, r1, h, m="Sand_Nass"):
    lathe("sb", c, [(r0 * 1.25, 0), (r0 * 1.05, 0.02), (r0, 0.05), (r1, h - 0.01), (r1 * 0.96, h)], m, 26)
bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, segments=48, radius1=0.95, radius2=0.72, depth=0.16)
for v in bm.verts: v.co += Vector((0, 0, 0.08)) ; 
o = obj("hg", bm, "Sand_Nass"); smooth_by_angle(o, 50)
for k in range(4):
    a = pi / 4 + k * pi / 2; c = (C(a) * 0.52, 0.15, S(a) * 0.52); sand(c, 0.15, 0.12, 0.34)
    for j in range(6): b = j * pi / 3; B(c[0] + C(b) * 0.095, 0.51, c[2] + S(b) * 0.095, 0.045, 0.05, 0.045, "Sand_Nass", 0.008)
    a2 = a + pi / 4; o = box("mw", (C(a2) * 0.37, 0.24, S(a2) * 0.37), (0.09, 0.22, 0.52), "Sand_Nass", 0.012); rot(o, y=-a2)
    for j in range(4): q = (j - 1.5) * 0.12; B(C(a2) * 0.37 - S(a2) * q, 0.37, S(a2) * 0.37 + C(a2) * q, 0.05, 0.045, 0.05, "Sand_Nass", 0.008)
sand((0, 0.15, 0), 0.20, 0.15, 0.56)
for j in range(7): b = j * 2 * pi / 7; B(C(b) * 0.12, 0.735, S(b) * 0.12, 0.05, 0.055, 0.05, "Sand_Nass", 0.008)
lathe("sp", (0, 0.71, 0), [(0.075, 0), (0.0, 0.17)], "Sand_Nass", 16); tube("fs", [(0, 0.85, 0), (0, 1.12, 0)], 0.005, "Holz_Hell", 6)
def fl(u, v): return (u * 0.16, 1.10 - v * 0.10 * (1 - u * .9) - u * 0.05, 0.012 * S(u * 7))
tuch("fl", fl, 8, 3, "Ware_Rot", 0.002); prop("Sandburg")
lathe("ei", (0, 0, 0), [(0.075, 0), (0.078, 0.005), (0.105, 0.19), (0.112, 0.192), (0.112, 0.202), (0.10, 0.202), (0.073, 0.012), (0, 0.012)], "Ware_Rot", 26); tube("hk", [(C(pi * i / 14) * 0.107, 0.19 + S(pi * i / 14) * 0.10, 0) for i in range(15)], 0.005, "Eisen_Weiss", 6); prop("Eimerchen")
tube("ss", [(0, 0.012, 0.12), (0, 0.018, -0.12)], 0.009, "Ware_Gelb", 8); tube("sg", [(-0.035, 0.012, 0.13), (0.035, 0.012, 0.13)], 0.009, "Ware_Gelb", 8)
tuch("sf", lambda u, v: ((u - .5) * 0.09, 0.008 + 0.02 * abs(2 * u - 1) ** 2, -0.11 - v * 0.12), 8, 6, "Ware_Gelb", 0.004); prop("Schaeufelchen")
for k in range(6):
    m = ["Ware_Rot", "Eisen_Weiss", "Ware_Blau", "Eisen_Weiss", "Ware_Gelb", "Eisen_Weiss"][k]; tuch("wb", lambda u, v, k=k: (0.19 * S(pi * u) * C(2 * pi * (k + v) / 6), 0.19 + 0.19 * C(pi * u), 0.19 * S(pi * u) * S(2 * pi * (k + v) / 6)), 16, 5, m, 0)
prop("Wasserball")
for k in range(8):
    m = "Ware_Rot" if k % 2 else "Eisen_Weiss"; tube("rr", [(C(2 * pi * (k + t / 6) / 8) * 0.29, S(2 * pi * (k + t / 6) / 8) * 0.29, 0) for t in range(7)], 0.062, m, 14)
tube("rs", [(C(2 * pi * i / 32) * (0.36 + 0.02 * abs(S(4 * pi * i / 32))), S(2 * pi * i / 32) * (0.36 + 0.02 * abs(S(4 * pi * i / 32))), 0) for i in range(32)], 0.009, "Seil", 6, True); prop("Rettungsring")
lathe("wf", (0, 0, 0), [(0.004, 0), (0.030, 0.115), (0.033, 0.12), (0.028, 0.12), (0, 0.10)], "Waffel", 18); ell((0, 0.137, 0), (0.034, 0.032, 0.034), "Eis_Vanille"); ell((0.004, 0.182, 0.0), (0.029, 0.028, 0.029), "Eis_Erdbeer"); prop("Eistuete")
tuch("ms", lambda u, v: ((v - .5) * 0.07 * S(pi * (0.15 + u * .75)), 0.004 + 0.018 * S(pi * u) * (1 - (2 * v - 1) ** 2) + 0.0022 * abs(S(v * pi * 7)) * u, (u - .5) * 0.06), 10, 28, "Muschel", 0.002); prop("Muschel")
ell((0, 0.055, 0), (0.095, 0.004, 0.065), "Papier", 24, 6); B(0, 0.03, 0, 0.18, 0.05, 0.11, "Zeitungspapier", 0.01)
for i in range(16): o = B(R(-.06, .06), 0.065 + R(0, .025), R(-.035, .035), 0.012, 0.012, R(.05, .075), "Pommes", 0.002); rot(o, x=R(-.4, .4), y=R(-1.5, 1.5))
ell((0.01, 0.085, 0.0), (0.075, 0.018, 0.028), "Backfisch", 20, 12, lambda x, y, z: (x, y + 0.004 * noise.noise(Vector((x * 60, y * 60, z * 60))), z)); prop("Fisch_Pommes")

# ---- Buddelloch: unregelmäßiger Aushub ringsum, Mulde in der Mitte (Ursprung = Sandoberfläche)
bm = bmesh.new(); NR, NA = 26, 56; G = []
for i in range(NR + 1):
    r = 1.15 * i / NR; row = []
    for k in range(NA):
        a = 2 * pi * k / NA; q = Vector((C(a) * r * 2.2, S(a) * r * 2.2, 3)); rr = r * (1 + 0.16 * noise.noise(Vector((C(a) * 1.4, S(a) * 1.4, 7))))
        wall = (0.20 + 0.11 * noise.noise(Vector((C(a) * 1.7 + 4, S(a) * 1.7, 1)))) * math.exp(-((r - 0.62) / 0.19) ** 2) + 0.10 * max(0, C(a - 0.9)) ** 3 * math.exp(-((r - 0.72) / 0.17) ** 2)
        tief = 0.03 * max(0, 1 - r / 0.42); y = wall + 0.030 * noise.noise(q * 2.3) * min(1, r * 2) * (1 - i / NR) + 0.014 * noise.noise(q * 6) * (1 - i / NR) + 0.012 * (1 - i / NR) - tief - (0.05 if i == NR else 0)
        row.append(bm.verts.new(V(C(a) * rr, max(y, 0.006 if r < 0.42 else -1), S(a) * rr)))
    G.append(row)
for i in range(NR):
    for k in range(NA): f = bm.faces.new((G[i][k], G[i][(k + 1) % NA], G[i + 1][(k + 1) % NA], G[i + 1][k])); f.material_index = 1 if i < 9 else 0
bmesh.ops.remove_doubles(bm, verts=G[0], dist=0.0001); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("lo", bm, ["Sand_Nass", "Sand_Loch"]); smooth_by_angle(o, 80)
prop("Buddelloch")

# ---- Eiswagen (Handkarren mit Dach) und Münzfernrohr, Abfallkorb, Ortsschild-Pfosten, Buhne
B(0, 0.78, 0, 1.5, 0.72, 0.78, "Eiswagen", 0.03); B(0, 1.16, 0, 1.6, 0.05, 0.88, "Holz_Weiss", 0.012); B(0, 0.46, 0.392, 1.42, 0.03, 0.02, "Messing", 0.004); B(0, 1.08, 0.392, 1.42, 0.03, 0.02, "Messing", 0.004)
for s in (-1, 1):
    for z in (-0.34, 0.34): cyl("ps", (s * 0.72, 1.18, z), 0.018, 1.02, "Messing", 12)
    o = cylx("rd", (s * 0.80, 0.36, 0), 0.30, 0.02, "Holz_Weiss", "x", 26); 
    tube("rf", [(s * 0.80, 0.36 + S(2 * pi * i / 30) * 0.35, C(2 * pi * i / 30) * 0.35) for i in range(30)], 0.022, "Eisen", 7, True); cylx("nb", (s * 0.80, 0.36, 0), 0.06, 0.09, "Messing", "x", 16, 0.01)
B(0, 0.36, 0, 1.6, 0.05, 0.05, "Eisen"); tube("gf", [(-0.75, 0.95, 0.25), (-1.05, 1.0, 0.25), (-1.05, 1.0, -0.25), (-0.75, 0.95, -0.25)], 0.018, "Messing", 8); B(0.6, 0.2, 0.3, 0.05, 0.4, 0.05, "Eisen")
for k in range(10):
    m = "Schirm_A" if k % 2 == 0 else "Schirm_B"; x0 = -0.9 + k * 0.18; tuch("ma", lambda u, v, x0=x0: (x0 + v * 0.18, 2.42 - 0.26 * abs(2 * u - 1) ** 1.6, (u - .5) * 1.16), 14, 2, m, 0.006)
    for s in (-1, 1): tuch("mv", lambda u, v, x0=x0, s=s: (x0 + v * 0.18, 2.165 - u * (0.10 + 0.05 * S(v * pi)), s * 0.582), 2, 8, m, 0.004)
for i, x in enumerate((-0.45, -0.15, 0.15, 0.45)): cyl("dk", (x, 1.18, 0.0), 0.12, 0.03, "Chrom", 24, bev=0.006); lathe("dg", (x, 1.21, 0), [(0.02, 0), (0.012, 0.02), (0.022, 0.04), (0, 0.055)], "Schwarzgriff", 12)
prop("Eiswagen")
lathe("fu", (0, 0, 0), [(0.20, 0), (0.20, 0.04), (0.10, 0.08), (0.055, 0.2), (0.05, 1.05), (0.08, 1.1), (0.08, 1.16), (0, 1.17)], "Eisen_Weiss", 22); B(0, 1.25, 0, 0.16, 0.18, 0.12, "Eisen_Weiss", 0.02); B(0, 1.24, -0.065, 0.05, 0.006, 0.01, "Schwarzgriff", 0.001)
for x in (-0.055, 0.055): cylx("ro", (x, 1.42, 0.06), 0.05, 0.42, "Eisen_Weiss", "z", 20, 0.008, 0.042); cylx("li", (x, 1.42, 0.272), 0.043, 0.006, "Glas_Nacht", "z", 20); cylx("ok", (x, 1.42, -0.18), 0.026, 0.08, "Schwarzgriff", "z", 16, 0.004)
B(0, 1.42, 0.02, 0.10, 0.05, 0.2, "Eisen_Weiss", 0.01); prop("Muenzfernrohr")
for k in range(18): a = 2 * pi * k / 18; tube("kb", [(C(a) * 0.19, 0.06, S(a) * 0.19), (C(a) * 0.23, 0.45, S(a) * 0.23), (C(a) * 0.26, 0.82, S(a) * 0.26)], 0.012, "Eisen_Gruen", 6)
for r, y in ((0.19, 0.07), (0.232, 0.45), (0.262, 0.82)): tube("kr", [(C(2 * pi * i / 28) * r, y, S(2 * pi * i / 28) * r) for i in range(28)], 0.016, "Eisen_Gruen", 7, True)
cyl("kd", (0, 0.03, 0), 0.19, 0.03, "Eisen_Gruen", 24); prop("Abfallkorb")
for k in range(14): h = 1.25 + R(-.12, .12); cyl("bh", (R(-.03, .03), -1.0, -3.2 + k * 0.49), 0.11 + R(-.015, .02), 1.0 + h - 0.05 * k * .3, "Holz_Verwittert", 10, bev=0.02); cyl("ba", (R(-.01, .01), -1.0, -3.2 + k * 0.49), 0.135, 1.25, "Muschelbewuchs", 10)
prop("Buhne")
# ---- Pensionsfassade: 9 m breit, 9.5 m hoch, Front nach −z bei z = 0, Tiefe 6
B(0, 4.2, 3.0, 9.0, 8.4, 6.0, "Hauswand", 0.03); B(0, 0.35, -0.03, 9.1, 0.7, 0.12, "Stein_Trim", 0.02)
for y in (3.05, 5.75, 8.35): B(0, y, -0.06, 9.2, 0.16, 0.22, "Holz_Weiss", 0.02)
def fenster(x, y, w=1.05, h=1.55):
    B(x, y, -0.02, w, h, 0.06, "Glas_Tag", 0.0); 
    for s in (-1, 1): B(x + s * (w / 2 + 0.05), y, -0.06, 0.11, h + 0.2, 0.12, "Holz_Weiss", 0.012)
    B(x, y + h / 2 + 0.06, -0.07, w + 0.26, 0.14, 0.16, "Holz_Weiss", 0.012); B(x, y - h / 2 - 0.05, -0.10, w + 0.30, 0.09, 0.22, "Holz_Weiss", 0.012); B(x, y, -0.06, w, 0.05, 0.05, "Holz_Weiss", 0.006); B(x, y, -0.055, 0.04, h, 0.04, "Holz_Weiss", 0.006)
for x in (-3.2, 0, 3.2): fenster(x, 4.35); fenster(x, 7.0, 0.95, 1.35)
B(0, 1.3, -0.03, 1.1, 2.3, 0.08, "Badehaus", 0.012); B(0, 1.0, -0.075, 0.8, 0.9, 0.03, "Badehaus", 0.012); B(0, 1.95, -0.075, 0.8, 0.65, 0.03, "Glas_Tag", 0.006); cylx("tk", (0.42, 1.25, -0.10), 0.035, 0.06, "Messing", "z", 14, 0.008)
for s in (-1, 1): B(s * 0.65, 1.35, -0.09, 0.18, 2.5, 0.16, "Holz_Weiss", 0.015)
B(0, 2.70, -0.30, 1.9, 0.14, 0.75, "Holz_Weiss", 0.02); B(0, 0.10, -0.45, 1.7, 0.2, 0.9, "Stein_Trim", 0.02)
for s in (-1, 1):       # Erker
    x = s * 2.75; pts = [(-1.15, 0), (-0.7, -0.75), (0.7, -0.75), (1.15, 0)]
    for a, b in zip(pts, pts[1:]):
        balken((x + a[0], 0.5, a[1]), (x + b[0], 0.5, b[1]), 0.12, 0.9, "Hauswand", 0.01); balken((x + a[0], 1.0, a[1]), (x + b[0], 1.0, b[1]), 0.16, 0.10, "Holz_Weiss"); balken((x + a[0], 2.72, a[1]), (x + b[0], 2.72, b[1]), 0.18, 0.22, "Holz_Weiss"); balken((x + a[0], 1.82, a[1]), (x + b[0], 1.82, b[1]), 0.02, 1.6, "Glas_Tag", 0); balken((x + a[0], 2.05, a[1]), (x + b[0], 2.05, b[1]), 0.05, 0.05, "Holz_Weiss", 0.004)
    for p in pts: B(x + p[0], 1.55, p[1], 0.11, 2.4, 0.11, "Holz_Weiss", 0.012)
    bm = bmesh.new(); u = [bm.verts.new(V(x + p[0] * 1.08, 2.84, p[1] * 1.12)) for p in pts]; o_ = [bm.verts.new(V(x + p[0] * .8, 3.04, 0)) for p in (pts[0], pts[3])]
    bm.faces.new((u[0], u[1], o_[0])); bm.faces.new((u[1], u[2], o_[1], o_[0])); bm.faces.new((u[2], u[3], o_[1])); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); obj("ed", bm, "Schindel")
bm = bmesh.new(); q = [(-4.75, 8.4, -0.35), (4.75, 8.4, -0.35), (4.75, 8.4, 6.3), (-4.75, 8.4, 6.3)]; t = [(-4.75, 10.9, 3.0), (4.75, 10.9, 3.0)]
a = [bm.verts.new(V(*p)) for p in q]; b = [bm.verts.new(V(*p)) for p in t]; bm.faces.new((a[0], a[1], b[1], b[0])); bm.faces.new((a[2], a[3], b[0], b[1])); bm.faces.new((a[1], a[2], b[1])); bm.faces.new((a[3], a[0], b[0])); bm.faces.new(a[::-1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); obj("dc", bm, "Schindel")
for s in (-1, 1): B(s * 3.6, 11.0, 3.0, 0.9, 1.7, 0.7, "Ziegel", 0.03); [cyl("tp", (s * 3.6 + k * 0.28, 11.85, 3.0), 0.10, 0.4, "Ziegel_Hell", 12, 0.085) for k in (-1, 0, 1)]
prop("Pension")
export(OUT)
