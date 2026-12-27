# Angeln am Schwarzen See → assets/env/angel.glb  (Fänge hängen am Haken: Ursprung oben, Körper nach -y)
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "angel.glb")
random.seed(41); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos
B = lambda x, y, z, w, h, d, m, b=0.01: box("b", (x, y, z), (w, h, d), m, b)
def netz(name, fn, nu, nv, m, zu=True, dick=0.0):   # Fläche aus fn(u, v); zu = in v geschlossen (Naht mit eigener UV)
    bm = bmesh.new(); G = [[bm.verts.new(V(*fn(i / nu, j / nv))) for j in range(nv if zu else nv + 1)] for i in range(nu + 1)]
    uvl = bm.loops.layers.uv.new("UVMap"); n = nv
    for i in range(nu):
        for j in range(nv):
            q = (j + 1) % nv if zu else j + 1
            try: f = bm.faces.new((G[i][j], G[i + 1][j], G[i + 1][q], G[i][q]))
            except ValueError: continue
            for l, (a, b) in zip(f.loops, ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))): l[uvl].uv = (b / nv, a / nu)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj(name, bm, m)
    if dick: so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = dick; so.offset = 0; bake(o)
    smooth_by_angle(o, 65); return o
def ell(c, r, m, nu=14, nv=20, w=lambda x, y, z: (x, y, z)):
    def f(u, v): a = pi * u; b = 2 * pi * v; return w(c[0] + r[0] * S(a) * C(b), c[1] + r[1] * C(a), c[2] + r[2] * S(a) * S(b))
    return netz("e", f, nu, nv, m)
def interp(t, P):
    for (a, x), (b, y) in zip(P, P[1:]):
        if t <= b: k = (t - a) / (b - a); k = k * k * (3 - 2 * k); return x + (y - x) * k
    return P[-1][1]

# ---- Rute (biegt sich im Shader): Griff unten, 3,2 m entlang +y
tube("st", [(0, y / 40 * 3.2, 0) for y in range(41)], [0.0125 - 0.0095 * (y / 40) ** 0.8 for y in range(41)], "Rute_Holz", 10)
lathe("gr", (0, 0, 0), [(0.014, -0.02), (0.019, -0.012), (0.019, 0.0), (0.0165, 0.03), (0.0175, 0.18), (0.0165, 0.34), (0.018, 0.37), (0.013, 0.39)], "Rute_Kork", 16)
for y in (0.40, 0.95, 1.5, 2.0, 2.45, 2.85, 3.18):
    r = 0.0135 - 0.0095 * (y / 3.2) ** 0.8; cyl("wi", (0, y - 0.012, 0), r + 0.001, 0.024, "Rute_Garn", 10)
    q = 0.016 - 0.0035 * y; tube("oe", [(C(a) * q, y, r + q + S(a) * q) for a in [2 * pi * i / 12 for i in range(12)]], 0.0012, "Rute_Metall", 5, True)
tube("rl", [(0, 0.30, 0.018), (0, 0.30, 0.045)], 0.005, "Rute_Metall", 8)
for s in (-1, 1): cylx("rs", (s * 0.018, 0.30, 0.055), 0.030, 0.004, "Rute_Metall", "x", 20)
cylx("rk", (0, 0.30, 0.055), 0.021, 0.034, "Rute_Garn", "x", 16); tube("ku", [(0.02, 0.30, 0.055), (0.036, 0.30, 0.055), (0.036, 0.275, 0.055), (0.055, 0.275, 0.055)], 0.0032, "Rute_Metall", 6)
prop("Angelrute")
# ---- Schwimmer (Ursprung Wasserlinie)
def halb(a, b, m): lathe("sw", (0, 0, 0), [(0.034 * S(pi * (a + (b - a) * i / 8)) ** 0.8, -0.045 * C(pi * (a + (b - a) * i / 8))) for i in range(9)], m, 20)
halb(0.0, 0.5, "Ware_Weiss"); halb(0.5, 1.0, "Ware_Rot"); tube("sa", [(0, 0.03, 0), (0, 0.16, 0)], 0.004, "Ware_Rot", 8); tube("sk", [(0, -0.03, 0), (0, -0.11, 0)], 0.0035, "Holz_Hell", 8); prop("Schwimmer")
# ---- Wurmdose
lathe("wd", (0, 0, 0), [(0.052, 0), (0.054, 0.004), (0.054, 0.095), (0.056, 0.098), (0.052, 0.099), (0.050, 0.07), (0, 0.068)], "Blech_Alt", 24)
for k in range(5):
    a = R(0, 6.28); r = R(0.005, 0.03); tube("wu", [(C(a + i * .35) * (r + .003 * i), 0.070 + 0.010 * S(i * 1.1 + k) + (0.018 * i / 9 if k == 0 else 0), S(a + i * .35) * (r + .003 * i)) for i in range(10)], [0.0028 if 0 < i < 9 else 0.0014 for i in range(10)], "Wurm", 7)
prop("Wurmdose")
# ---- Fische: Maul oben, Länge L, Höhe entlang z, Dicke entlang x
def fisch(name, L, H, D, hoch, dick, m, flosse, bieg=0.0, schwanz=0.16, maul=0.02, zacken=False, auge=0.10, augr=0.012):
    fb = min(H * 1.9, 0.13)
    def bx(t): return bieg * S(t * pi * 1.25) * L
    def f(u, v):
        t = 0.004 + u * 0.93; a = 2 * pi * v; h = H * interp(t, hoch); d = D * interp(t, dick); z = -C(a) * h * (0.92 if C(a) > 0 else 1.0)
        return (S(a) * d * (1 - 0.18 * abs(C(a))) + bx(t), -t * L, z)
    netz("fk", f, 46, 28, m)
    ell((bx(0.0), -0.004 * L, 0.0), (D * interp(0, dick) * 0.8, 0.01 * L, H * interp(0, hoch) * 0.8), "Rachen")
    for s in (-1, 1):
        d = D * interp(auge, dick) * 0.90; ell((bx(auge) + s * d, -auge * L, -H * interp(auge, hoch) * 0.34), (augr * 0.55, augr, augr), "Fisch_Auge", 8, 14); ell((bx(auge) + s * (d + augr * 0.36), -auge * L, -H * interp(auge, hoch) * 0.34), (augr * 0.3, augr * 0.55, augr * 0.55), "Auge_Schwarz", 6, 10)
        t = 0.27; q = D * interp(t, dick) * 0.92     # Brustflosse
        netz("bf", lambda u, v, s=s: (bx(t) + s * (q * 0.96 + u * 0.10 * fb), -(t + 0.005) * L - u * 0.46 * fb - (v - .5) * 0.16 * fb * (0.4 + u) + 0.03 * fb * S(v * pi) * u, H * 0.30 + (v - .5) * 0.36 * fb * (0.35 + u * .9)), 8, 10, flosse, False)
        tube("km", [(bx(0.2) + s * D * interp(0.2 - 0.02 * S(pi * k / 10), dick) * (0.99 - 0.33 * abs(2 * k / 10 - 1) ** 2.2), -(0.215 - 0.035 * abs(2 * k / 10 - 1) ** 2) * L, (k / 10 - 0.5) * 2 * H * interp(0.2, hoch) * 0.70) for k in range(11)], 0.0016 * L / 0.4, "Fisch_Kieme", 5)
    def fl(t0, t1, h, seite, sch):    # Rücken-/Afterflosse
        def g(u, v):
            t = t0 + (t1 - t0) * u; z0 = H * interp(t, hoch) * (0.92 if seite > 0 else 1.0) * 0.97; z = z0 + v * h * S(pi * min(1, 0.12 + u * 0.88)) ** 0.7 * (1 + (0.12 * (int(u * 22) % 2) if zacken else 0.03 * S(u * 60)))
            return (bx(t) + 0.002 * S(u * 25), -t * L - v * sch * L, seite * z)
        netz("fl", g, 22, 6, flosse, False)
    if hoch is HECHT: fl(0.72, 0.86, 0.055 * L, -1, 0.05); fl(0.74, 0.86, 0.045 * L, 1, 0.05); fl(0.45, 0.52, 0.035 * L, 1, 0.05)
    elif hoch is AAL: fl(0.30, 0.95, 0.018 * L, -1, 0.0); fl(0.42, 0.95, 0.016 * L, 1, 0.0)
    else: fl(0.36, 0.60, 0.115 * L, -1, 0.06); fl(0.64, 0.80, 0.085 * L, 1, 0.05); fl(0.43, 0.52, 0.075 * L, 1, 0.05)
    if schwanz:
        def sf(u, v):
            q = 2 * v - 1; aus = abs(q) ** 1.4; return (bx(0.93 + u * 0.1) + 0.003 * S(q * 9), -(0.915 + u * (0.055 + schwanz * (0.42 + 0.58 * aus))) * L, q * (H * interp(0.93, hoch) * 0.9 + u ** 0.8 * schwanz * 0.62 * L))
        netz("sf", sf, 12, 24, flosse, False)
    prop(name)
ROT = [(0, 0.16), (0.08, 0.42), (0.35, 1.0), (0.62, 0.78), (0.85, 0.27), (0.94, 0.20), (1, 0.2)]; RD = [(0, 0.22), (0.10, 0.72), (0.3, 1.0), (0.65, 0.62), (0.94, 0.12), (1, 0.1)]
HECHT = [(0, 0.22), (0.14, 0.55), (0.26, 0.86), (0.5, 1.0), (0.74, 0.88), (0.90, 0.36), (1, 0.32)]; HD_ = [(0, 0.42), (0.14, 0.72), (0.4, 1.0), (0.7, 0.8), (0.94, 0.16), (1, 0.14)]
AAL = [(0, 0.35), (0.05, 0.85), (0.2, 1.0), (0.6, 0.9), (0.92, 0.42), (1, 0.12)]; AD = [(0, 0.35), (0.05, 0.85), (0.2, 1.0), (0.6, 0.8), (0.92, 0.25), (1, 0.05)]
fisch("Fisch_Rotauge", 0.38, 0.068, 0.030, ROT, RD, "Fisch_Silber", "Flosse_Rot", 0.02, 0.17, auge=0.095, augr=0.0125)
fisch("Fisch_Hecht", 0.86, 0.074, 0.050, HECHT, HD_, "Fisch_Hecht", "Flosse_Hecht", 0.015, 0.12, zacken=False, auge=0.115, augr=0.0135)
fisch("Fisch_Aal", 0.80, 0.027, 0.025, AAL, AD, "Fisch_Aal", "Fisch_Aal", 0.085, 0.0, auge=0.03, augr=0.006)
# ---- Alter Stiefel (hängt an der Schlaufe), Sohle offen wie ein Maul
def sti(u, v):
    a = 2 * pi * v; t = u    # 0 Schaft oben … 1 Spitze
    if t < 0.55: k = t / 0.55; y = -0.02 - k * 0.25; r = 0.062 - 0.012 * S(k * pi); return (S(a) * r * 0.92 + 0.004 * noise.noise(Vector((a, k * 5, 1))), y - 0.012 * C(a) * (1 - k), -C(a) * r * 1.1 + 0.006 * S(k * 9))
    k = (t - 0.55) / 0.45; w = 0.052 + 0.006 * S(k * pi) - 0.030 * k ** 4; h = 0.055 - 0.022 * k - 0.022 * k ** 5
    return (S(a) * w, -0.30 + C(a) * h * 0.95 + 0.012 * S(k * pi) + 0.035 * (1 - k) ** 3 * (C(a) > 0) + 0.004 * noise.noise(Vector((a * 2, k * 6, 4))), 0.005 + k * 0.215 - 0.06 * (1 - k) ** 2 * (1 - C(a)) * 0.5)
netz("sl", sti, 44, 28, "Leder_Alt", True, 0.004)
netz("so", lambda u, v: ((v - .5) * (0.092 + 0.022 * S(u * pi * 0.9) - 0.055 * u ** 6 - 0.04 * (1 - u) ** 8), -0.352 - 0.030 * max(0, u - .55) ** 1.5 * 3.4, -0.075 + u * 0.310), 24, 8, "Gummi", False, 0.011)
B(0, -0.372, -0.045, 0.082, 0.032, 0.075, "Gummi", 0.006); tube("sh", [(0, -0.045, -0.062), (0, 0.0, -0.070), (0, 0.004, -0.060), (0, -0.04, -0.052)], 0.004, "Leder_Alt", 6)
for k in range(5): y = -0.07 - k * 0.042; z = 0.062 + (0.02 if k == 4 else 0) + 0.006 * S(k); tube("sn", [(-0.026, y, z - 0.006), (0, y - 0.012, z + 0.006), (0.026, y - 0.002 + 0.014 * (k % 2), z - 0.006)], 0.0026, "Seil", 6)
tube("sb", [(0.026, -0.07, 0.056), (0.05, -0.12, 0.068), (0.045, -0.2, 0.072), (0.06, -0.27, 0.064)], 0.0024, "Seil", 6)
for k in range(4): a = R(-1, 1); tube("al", [(0.05 * S(a + k), -0.25 - i * 0.03, 0.03 + 0.04 * C(a + k) + 0.02 * S(i + k)) for i in range(6)], [0.006 - 0.0008 * i for i in range(6)], "Alge", 5)
prop("Stiefel_Alt")
# ---- Flaschenpost
lathe("fg", (0, -0.30, 0), [(0.0, 0.012), (0.036, 0.0), (0.040, 0.006), (0.040, 0.15), (0.034, 0.18), (0.015, 0.215), (0.0135, 0.268), (0.017, 0.270), (0.017, 0.282), (0.0135, 0.284)], "Flasche_Gruen", 28)
lathe("fk", (0, -0.03, 0), [(0.011, 0), (0.0135, 0.022), (0.013, 0.030)], "Rute_Kork", 14)
def rolle(u, v): a = u * 5.2 * pi; r = 0.009 + 0.0032 * a / pi; return (C(a) * r, -0.275 + v * 0.13, S(a) * r)
netz("fr", rolle, 60, 3, "Papier", False, 0.0006); tube("fb", [(C(2 * pi * i / 14) * 0.0265, -0.21, S(2 * pi * i / 14) * 0.0265) for i in range(14)], 0.0018, "Ware_Rot", 5, True); prop("Flaschenpost")
# ---- Erinnermich
ell((0, -0.055, 0), (0.050, 0.050, 0.050), "Erinner_Glas", 20, 28); ell((0, -0.055, 0), (0.040, 0.034, 0.040), "Erinner_Rauch", 14, 18, lambda x, y, z: (x * (1 + 0.25 * noise.noise(Vector((x * 40, y * 40, z * 40)))), y + 0.008 * noise.noise(Vector((x * 30, y * 30, z * 30 + 4))), z))
tube("er", [(C(2 * pi * i / 36) * 0.0515, -0.055 + 0.004 * S(4 * pi * i / 36), S(2 * pi * i / 36) * 0.0515) for i in range(36)], 0.0055, "Gold_Alt", 8, True); prop("Erinnermich")
# ---- Grindeloh: klammert sich mit den Fingern an die Schnur (Ursprung = Hände)
hk = -0.36
def kopf(x, y, z): return (x, y + 0.16 * abs(x) * (y > hk) - 0.4 * max(0, z) ** 2, z * (1.0 - 0.9 * max(0, hk - y)) + 0.02 * noise.noise(Vector((x * 14, y * 14, z * 14))))
ell((0, hk, 0), (0.092, 0.105, 0.088), "Grindeloh", 26, 34, kopf)
for s in (-1, 1):
    tube("ho", [(s * 0.045, hk + 0.085, 0.02), (s * 0.062, hk + 0.125, 0.03), (s * 0.066, hk + 0.150, 0.05)], [0.013, 0.009, 0.002], "Zahn_Gelb", 8)
    ell((s * 0.038, hk + 0.012, 0.070), (0.021, 0.024, 0.018), "Auge_Bernstein", 12, 16); ell((s * 0.038, hk + 0.012, 0.0855), (0.005, 0.015, 0.005), "Auge_Schwarz", 8, 10)
    tube("br", [(s * 0.012, hk + 0.026, 0.086), (s * 0.038, hk + 0.042, 0.088), (s * 0.066, hk + 0.036, 0.066)], [0.006, 0.0095, 0.005], "Grindeloh", 8)
    tube("oh", [(s * 0.085, hk + 0.0, 0.0), (s * 0.12, hk + 0.03, -0.012), (s * 0.145, hk + 0.065, -0.03)], [0.018, 0.013, 0.002], "Grindeloh", 8)
    arm = [(s * 0.055, hk - 0.135, 0.0), (s * 0.12, hk - 0.17, 0.03), (s * 0.165, hk - 0.09, 0.05), (s * 0.13, hk + 0.10, 0.05), (s * 0.055, hk + 0.25, 0.03), (s * 0.018, hk + 0.32, 0.012)]
    pts = []
    for i in range(len(arm) - 1):
        p0, p1, p2, p3 = [Vector(arm[max(0, min(len(arm) - 1, i + q))]) for q in (-1, 0, 1, 2)]
        for k in range(6): t = k / 6; pts.append(tuple(0.5 * ((2 * p1) + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3)))
    pts.append(arm[-1]); n = len(pts); tube("ar", pts, [0.021 - 0.010 * (i / n) + 0.005 * math.exp(-((i / n - 0.45) / 0.07) ** 2) for i in range(n)], "Grindeloh", 12)
    for k in range(4): y = -0.012 - k * 0.013 - (0.03 if s > 0 else 0); tube("fi", [(s * 0.020, y - 0.012, 0.012), (s * 0.018, y, 0.026), (-s * 0.004, y + 0.003, 0.028), (-s * 0.018, y + 0.004, 0.010), (-s * 0.010, y + 0.004, -0.010)], [0.0065, 0.006, 0.0055, 0.0045, 0.002], "Grindeloh", 7)
netz("mu", lambda u, v: ((u - .5) * 0.110, hk - 0.050 + 0.016 * (2 * u - 1) ** 2 + (v - .5) * 0.040 * (1 - (2 * u - 1) ** 2), 0.084 - 0.10 * (u - .5) ** 2 * 3 - 0.012 * (v < .5)), 14, 4, "Rachen", False, 0.003)
for k in range(9): u = (k + .5) / 9; q = 2 * u - 1; tube("za", [((u - .5) * 0.100, hk - 0.050 + 0.016 * q * q + (0.019 if k % 2 else -0.019), 0.086 - 0.3 * (u - .5) ** 2), ((u - .5) * 0.100, hk - 0.050 + 0.016 * q * q, 0.092 - 0.3 * (u - .5) ** 2)], [0.0050, 0.0008], "Zahn_Gelb", 6)
netz("ru", lambda u, v: (S(2 * pi * v) * (0.040 + 0.030 * S(pi * min(1, u * 1.15 + .1))), hk - 0.085 - u * 0.20, C(2 * pi * v) * (0.034 + 0.026 * S(pi * min(1, u * 1.2 + .15))) + 0.012 * S(u * 3)), 18, 20, "Grindeloh")
for k in range(3): tube("ri", [(S(a) * (0.066 - .004 * k), hk - 0.135 - k * 0.024 + 0.010 * C(a), C(a) * (0.058 - .003 * k) + 0.008) for a in [-1.2 + 2.4 * i / 10 for i in range(11)]], 0.0035, "Grindeloh", 6)
for k in range(8):
    a = 2 * pi * k / 8; L = R(0.26, 0.38); ph = R(0, 6); tube("te", [(S(a) * (0.040 + 0.075 * S(t * 1.9)) + 0.022 * S(t * 7 + ph) * t, hk - 0.27 - t * L, C(a) * (0.034 + 0.070 * S(t * 1.9)) + 0.022 * C(t * 6 + ph) * t) for t in [i / 16 for i in range(17)]], [0.022 * (1 - i / 16) ** 0.75 + 0.0025 for i in range(17)], "Grindeloh", 9)
prop("Grindeloh")
# ---- Eisloch: gehackter Rand mit Bruchstücken, dunkles Wasser (Ursprung Eisfläche)
bm = bmesh.new(); vs = [bm.verts.new(V(C(a) * (0.62 + 0.07 * noise.noise(Vector((C(a) * 2, S(a) * 2, 0)))), 0.012, S(a) * (0.62 + 0.07 * noise.noise(Vector((C(a) * 2, S(a) * 2, 0)))))) for a in [2 * pi * i / 40 for i in range(40)]]
bm.faces.new(vs); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("ew", bm, "Loch_Wasser")
netz("er", lambda u, v: ((C(2 * pi * v) * (0.56 + u * 0.24 + 0.07 * noise.noise(Vector((C(2 * pi * v) * 2, S(2 * pi * v) * 2, 0))))), 0.002 + 0.055 * S(pi * u) * (0.8 + 0.6 * noise.noise(Vector((C(2 * pi * v) * 4, S(2 * pi * v) * 4, u * 2)))), S(2 * pi * v) * (0.56 + u * 0.24 + 0.07 * noise.noise(Vector((C(2 * pi * v) * 2, S(2 * pi * v) * 2, 0))))), 8, 60, "Eis_Rand")
for k in range(17):
    a = R(0, 6.28); r = R(0.78, 1.15); o = B(C(a) * r, 0.045, S(a) * r, R(.10, .26), R(.07, .12), R(.09, .20), "Eis_Block", 0.012); rot(o, x=R(-.3, .3), y=R(0, 6), z=R(-.3, .3))
prop("Eisloch")
# ---- Krakenarm: 7 m entlang +y, Saugnäpfe auf +z; biegt sich im Shader
LT = 7.0
def rad(t): return 0.36 * (1 - t) ** 0.85 + 0.030 + 0.05 * math.exp(-((t - 0.90) / 0.055) ** 2)
def arm(u, v):
    a = 2 * pi * v; r = rad(u) * (1 + 0.03 * noise.noise(Vector((C(a) * 3, u * 22, S(a) * 3)))); r *= 1 if u < 0.999 else 0.05
    return (S(a) * r, u * LT, C(a) * r * (0.86 if C(a) > 0 else 1.0))
netz("ka", arm, 110, 28, "Krake_Haut")
t = 0.03
while t < 0.985:
    r = rad(t); q = max(0.010, r * 0.40)
    for s in (-1, 1):
        n = names() if False else None
        o = lathe("sn", (0, 0, 0), [(0.0, 0.10 * q), (0.45 * q, 0.16 * q), (0.70 * q, 0.42 * q), (0.95 * q, 0.40 * q), (1.0 * q, 0.10 * q), (0.80 * q, -0.45 * q)], "Krake_Napf", 14)
        o.data.transform(Matrix.Rotation(-pi / 2, 4, "X").inverted()); o.data.transform(Matrix.Rotation(s * 0.42, 4, "Z")); o.location = V(s * r * 0.42, t * LT, r * 0.80)
    t += q * 2.05 / LT
prop("Krakenarm")
export(OUT)
