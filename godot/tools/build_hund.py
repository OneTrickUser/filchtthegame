# Kapitel 4: Prüfungspult, Hocker, Kröte und Fluffy (dreiköpfiger Hund, liegend) und die verzauberte Harfe → assets/env/hund.glb
# Einzelteile, damit sich Köpfe, Kiefer und Bauch im Spiel getrennt bewegen: Fluffy_Koerper, Fluffy_Kopf (Ursprung = Halsansatz, Blick +z),
# Fluffy_Kiefer (Ursprung = Kiefergelenk), Fluffy_Augen, Fluffy_Lider, Harfe, Harfe_Saiten, Pfuetze_Sabber
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "build_tiere.py")).read()
exec(src[src.index("def koerper"):src.index("def pferd")], globals())          # gleiche Werkzeuge wie bei den anderen Tieren
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "hund.glb")
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
random.seed(77); R = random.uniform
def zotteln(o, n, lang, strich, weg=lambda p: False, breit=0.045, mat="Fell_Hund_Z"):
    # Haarbüschel auf der Haut: flache, spitz zulaufende Strähnen im Strich (Vektor in Spielkoordinaten, je Punkt)
    me = o.data; me.calc_loop_triangles(); T = list(me.loop_triangles); A = [t.area for t in T]; wahl = random.choices(T, A, k=n); bm = bmesh.new()
    for t in wahl:
        a, b = R(0, 1), R(0, 1)
        if a + b > 1: a, b = 1 - a, 1 - b
        v = [me.vertices[i] for i in t.vertices]; c = v[0].co * (1 - a - b) + v[1].co * a + v[2].co * b; N = (v[0].normal * (1 - a - b) + v[1].normal * a + v[2].normal * b).normalized(); g = Vector((c.x, c.z, -c.y))
        if weg(g): continue
        s = Vector(strich(g)); s = Vector((s.x, -s.z, s.y)); s = (s - N * s.dot(N)); s = s.normalized() if s.length > 1e-4 else N.orthogonal().normalized()
        s = (s + N.cross(s) * R(-0.35, 0.35)).normalized(); q = N.cross(s).normalized(); L = lang(g) * R(0.7, 1.3); w = breit * R(0.6, 1.25); P = []
        for k in range(4): u = k / 3; p = c - N * 0.006 + s * L * u + N * (L * (0.30 * math.sin(u * 2.2)) ); ww = w * (1 - u) ** 0.7 + 0.001; P.append((bm.verts.new(p - q * ww / 2), bm.verts.new(p + N * w * 0.16 * (1 - u)), bm.verts.new(p + q * ww / 2)))
        for x, y in zip(P, P[1:]): bm.faces.new((x[0], x[1], y[1], y[0])); bm.faces.new((x[1], x[2], y[2], y[1]))
    z = obj("zo", bm, mat)
    for p in z.data.polygons: p.use_smooth = True
    return z
# ---------------- Körper: liegt auf dem Bauch, Vorderpfoten nach vorn, Schwanz zur Seite ----------------
T = [[(0, 0.80, -2.75, 0.62), (0, 0.92, -2.1, 0.74), (0, 0.90, -1.2, 0.76), (0, 0.95, -0.35, 0.84), (0, 0.92, 0.25, 0.66)]]
for x in (-0.62, 0.0, 0.62): T.append([(x * 0.6, 1.02, -0.2, 0.52), (x, 1.0, 0.35, 0.40), (x * 1.25, 0.92, 0.72, 0.34)])
for s in (-1, 1):
    T += [[(s * 0.60, 0.80, -0.2, 0.46), (s * 0.88, 0.50, -0.05, 0.32), (s * 0.98, 0.27, 0.35, 0.22), (s * 0.96, 0.20, 1.05, 0.18), (s * 0.96, 0.18, 1.45, 0.21, 1.15), (s * 0.96, 0.15, 1.66, 0.17, 1.3)],
          [(s * 0.50, 0.80, -2.55, 0.56), (s * 0.90, 0.62, -2.05, 0.48), (s * 1.12, 0.36, -1.62, 0.32), (s * 1.18, 0.20, -2.1, 0.19), (s * 1.20, 0.18, -1.45, 0.19, 1.1), (s * 1.20, 0.15, -1.12, 0.17, 1.25)]]
    for z0, x0 in ((1.70, 0.96), (-1.06, 1.20)):
        for k in range(4): T.append([(s * x0 + (k - 1.5) * 0.105, 0.115, z0 - 0.04, 0.095), (s * x0 + (k - 1.5) * 0.115, 0.095, z0 + 0.10 - abs(k - 1.5) * 0.03, 0.085)])
T.append([(0.1, 0.72, -3.15, 0.24), (0.5, 0.36, -3.6, 0.17), (1.1, 0.17, -3.75, 0.14), (1.7, 0.13, -3.45, 0.11), (2.05, 0.11, -2.95, 0.07)])
k = koerper(T, "Fell_Hund", 0.045, 8, 0.5, rau=0.02)
def strich(g): return (g.x * 0.35, -0.45, -1.0) if g.z < 0.5 else (0.0, -0.2, 1.0) if g.y < 0.5 else (g.x * 0.2, -0.5, -0.9)
zotteln(k, 5200, lambda g: 0.10 if g.y < 0.30 else 0.26, strich, lambda g: g.y < 0.03 or (g.z > 1.55 and g.y < 0.2))
for s in (-1, 1):       # Krallen
    for z0, x0 in ((1.70, 0.96), (-1.06, 1.20)):
        for i in range(4): o = lathe("kl", (0, 0, 0), [(0.030, 0), (0.024, 0.05), (0.004, 0.13)], "Horn_Dunkel", 8); rot(o, x=math.pi / 2 + 0.35); o.location = V(s * x0 + (i - 1.5) * 0.115, 0.10, z0 + 0.165 - abs(i - 1.5) * 0.03)
# Halsbänder mit Dornen gehören Hagrid – eins reicht für drei
prop("Fluffy_Koerper")
# ---------------- Kopf (Mastiff): Ursprung Halsansatz, Schnauze nach +z ----------------
K = [[(0, -0.62, -0.30, 0.30), (0, -0.30, -0.20, 0.30), (0, 0.0, -0.05, 0.32)], [(0, 0.0, -0.05, 0.33), (0, 0.06, 0.25, 0.34), (0, 0.13, 0.55, 0.36, 1.05), (0, 0.13, 0.72, 0.34, 1.08)],
     [(0, 0.08, 0.86, 0.24, 1.1), (0, 0.05, 1.10, 0.215, 1.08), (0, 0.05, 1.27, 0.19, 1.1)],            # Schnauze
     [(0, 0.28, 0.70, 0.17), (0, 0.20, 0.92, 0.13), (0, 0.17, 1.15, 0.10)]]                            # Stirn, Nasenrücken
for s in (-1, 1):
    K += [[(s * 0.13, 0.02, 0.92, 0.15), (s * 0.155, -0.05, 1.12, 0.135), (s * 0.12, -0.05, 1.27, 0.11)],   # Lefzen
          [(s * 0.22, 0.05, 0.66, 0.20), (s * 0.24, -0.04, 0.84, 0.14)],                                     # Backen
          [(s * 0.135, 0.285, 0.875, 0.075), (s * 0.20, 0.265, 0.84, 0.06)],                                 # Brauenwulst
          [(s * 0.25, 0.36, 0.60, 0.085, 0.6), (s * 0.36, 0.33, 0.62, 0.095, 0.45), (s * 0.43, 0.18, 0.66, 0.10, 0.38), (s * 0.45, 0.02, 0.70, 0.075, 0.35)]]  # Hängeohr
kp = koerper(K, "Fell_Hund", 0.020, 5, 0.6, rau=0.010)
def ks(g): return (g.x * 0.3, -0.25, -1.0) if g.z > 0.55 else (g.x * 0.5, -0.5, -0.9)
zotteln(kp, 2600, lambda g: 0.035 if g.z > 0.9 else 0.07 if g.z > 0.6 else 0.19, ks, lambda g: (g.z > 1.33) or (abs(abs(g.x) - 0.15) < 0.075 and abs(g.y - 0.215) < 0.05 and g.z > 0.85), 0.028)
ei(0, 0.115, 1.455, 0.085, "Nase_Hund", (1.15, 0.85, 0.7))
for s in (-1, 1): ei(s * 0.042, 0.105, 1.505, 0.022, "Rachen", (0.9, 0.8, 0.6), 2)
for s in (-1, 1):       # obere Reißzähne, schauen unter den Lefzen vor
    for x, z, h in ((0.105, 1.31, 0.13), (0.045, 1.38, 0.05), (0.155, 1.16, 0.06), (0.165, 1.07, 0.05)): o = lathe("za", (0, 0, 0), [(0.021 if h > 0.1 else 0.014, 0), (0.016 if h > 0.1 else 0.010, h * 0.5), (0.002, h)], "Zahn", 8); rot(o, x=math.pi); o.location = V(s * x, -0.075, z)
prop("Fluffy_Kopf")
for s in (-1, 1):
    ei(s * 0.150, 0.215, 0.955, 0.052, "Auge_Bernstein", (1, 1, 1)); ei(s * 0.158, 0.215, 0.992, 0.021, "Auge_Schwarz", (0.9, 1, 0.8), 2)
prop("Fluffy_Augen")
for s in (-1, 1): ei(s * 0.150, 0.215, 0.955, 0.060, "Fell_Hund", (1.05, 0.95, 1))
prop("Fluffy_Lider")
# Kiefer: Ursprung im Gelenk (0, -0.02, 0.72 im Kopf)
kf = koerper([[(0, -0.10, 0.02, 0.17, 1.15), (0, -0.12, 0.28, 0.125, 1.25), (0, -0.10, 0.50, 0.10, 1.2)]], "Fell_Hund", 0.018, 5, 0.6, rau=0.006)
zotteln(kf, 500, lambda g: 0.06, lambda g: (g.x * 0.3, -0.5, -0.8), lambda g: g.y > -0.05, 0.026)
zu = koerper([[(0, -0.035, 0.05, 0.075, 1.2), (0, -0.015, 0.32, 0.065, 1.25), (0.02, -0.03, 0.50, 0.050, 1.3)]], "Zunge", 0.014, 5, 0.6); ei(0, -0.035, 0.22, 0.15, "Rachen", (0.9, 0.22, 1.5))
for s in (-1, 1):
    for x, z, h in ((0.095, 0.53, 0.11), (0.04, 0.575, 0.045), (0.125, 0.40, 0.05), (0.13, 0.30, 0.05)): o = lathe("za", (0, 0, 0), [(0.019 if h > 0.1 else 0.013, 0), (0.014 if h > 0.1 else 0.009, h * 0.5), (0.002, h)], "Zahn", 8); o.location = V(s * x, -0.035, z)
prop("Fluffy_Kiefer")
# ---------------- Harfe ----------------
def s_kurve(P, r, mat, n=40):
    pts = []
    for i in range(n + 1):
        t = i / n * (len(P) - 1); a = min(int(t), len(P) - 2); u = t - a; g = lambda j: Vector(P[max(0, min(len(P) - 1, j))]); p0, p1, p2, p3 = g(a - 1), g(a), g(a + 1), g(a + 2)
        pts.append(tuple(0.5 * ((2 * p1) + (p2 - p0) * u + (2 * p0 - 5 * p1 + 4 * p2 - p3) * u * u + (3 * p1 - p0 - 3 * p2 + p3) * u ** 3)))
    tube("hf", pts, [r(i / n) for i in range(n + 1)], mat, 12); return pts
SOCK = [(-0.42, 0.10, 0), (-0.40, 0.55, 0), (-0.44, 1.05, 0), (-0.36, 1.50, 0), (-0.47, 1.78, 0)]
s_kurve(SOCK, lambda t: 0.052 + 0.012 * math.sin(t * 9) + 0.02 * (t > 0.93), "Gold_Alt")
hals = s_kurve([(-0.47, 1.76, 0), (-0.22, 1.66, 0), (0.05, 1.44, 0), (0.28, 1.46, 0), (0.46, 1.40, 0)], lambda t: 0.050 - 0.012 * t, "Gold_Alt")
korp = s_kurve([(-0.36, 0.14, 0), (-0.05, 0.40, 0), (0.22, 0.86, 0), (0.46, 1.40, 0)], lambda t: 0.145 - 0.085 * t, "Holz_Harfe")
box("fu", (-0.30, 0.05, 0), (0.62, 0.10, 0.44), "Gold_Alt", 0.03); lathe("vo", (-0.47, 1.76, 0), [(0.075, 0), (0.09, 0.05), (0.06, 0.10), (0.085, 0.16), (0.03, 0.22), (0, 0.24)], "Gold_Alt", 18)
for i in range(9): a = i * 0.7; r = 0.10 * (1 - i / 11); ei(-0.47 - 0.10 + math.cos(a) * r, 1.70 + math.sin(a) * r, 0, 0.022, "Gold_Alt", (1, 1, 1.6), 2)
for i in range(7): ei(-0.42, 0.25 + i * 0.2, 0.05, 0.026, "Gold_Alt", (1.0, 1.7, 0.6), 2)
prop("Harfe")
for i in range(17):
    t = (i + 1) / 18; a = hals[int(t * 40)]; b = korp[int((0.06 + 0.88 * t) * 40)]; tube("sa", [a, b], [0.0028 - 0.0012 * t] * 2, "Saite", 5)
prop("Harfe_Saiten")
# Sabberpfütze: flacher, unregelmäßiger Fladen
bm = bmesh.new(); N = 40; r0 = [0.62 + 0.13 * math.sin(3 * i / N * 6.283) + 0.09 * math.sin(5 * i / N * 6.283 + 1) + R(-0.03, 0.03) for i in range(N)]; rings = []
for q, h in ((1.0, 0.0), (0.96, 0.010), (0.85, 0.016), (0.5, 0.019)): rings.append([bm.verts.new(V(math.cos(i / N * 6.283) * r0[i] * q, h, math.sin(i / N * 6.283) * r0[i] * q)) for i in range(N)])
m_ = bm.verts.new(V(0, 0.020, 0))
for A_, B_ in zip(rings, rings[1:]):
    for i in range(N): bm.faces.new((A_[i], B_[i], B_[(i + 1) % N], A_[(i + 1) % N]))
for i in range(N): bm.faces.new((rings[-1][i], m_, rings[-1][(i + 1) % N]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("pf", bm, "Sabber"); smooth_by_angle(o, 80); prop("Pfuetze_Sabber")
# ---------------- Prüfungspult, Hocker, Kröte ----------------
B(0, 0.735, 0, 0.92, 0.035, 0.56, "Holz_Tisch", 0.010); B(0, 0.66, -0.24, 0.80, 0.10, 0.03, "Holz_Dunkel", 0.006); B(0, 0.60, 0.02, 0.78, 0.018, 0.42, "Holz_Dunkel", 0.004)
for x in (-0.40, 0.40):
    B(x, 0.36, -0.22, 0.05, 0.72, 0.05, "Holz_Dunkel", 0.010); B(x, 0.36, 0.22, 0.05, 0.72, 0.05, "Holz_Dunkel", 0.010); B(x, 0.12, 0, 0.035, 0.05, 0.42, "Holz_Dunkel", 0.006); B(x, 0.66, 0, 0.03, 0.10, 0.44, "Holz_Dunkel", 0.006)
B(0, 0.12, -0.02, 0.78, 0.04, 0.05, "Holz_Dunkel", 0.006)
B(-0.02, 0.7555, 0.05, 0.24, 0.004, 0.34, "Papier", 0); B(0.03, 0.7585, 0.07, 0.23, 0.003, 0.33, "Papier", 0).rotation_euler[2] = 0.12
for k in range(7): B(0.02, 0.7605, -0.05 + k * 0.032, 0.15 - 0.03 * (k % 3), 0.0012, 0.005, "Tinte", 0)
lathe("tf", (0.33, 0.7525, -0.15), [(0, 0), (0.032, 0), (0.036, 0.02), (0.030, 0.036), (0.014, 0.042), (0.017, 0.055), (0.013, 0.055), (0.011, 0.045), (0, 0.045)], "Glas_Flasche", 16)
prop("Pruefungspult")
lathe("hk", (0, 0.43, 0), [(0, 0), (0.17, 0), (0.18, 0.012), (0.175, 0.035), (0, 0.035)], "Holz_Tisch", 22)
for k in range(3): a = k * 2.094 + 0.5; tube("hb", [(math.cos(a) * 0.09, 0.44, math.sin(a) * 0.09), (math.cos(a) * 0.17, 0, math.sin(a) * 0.17)], [0.018, 0.015], "Holz_Dunkel", 10)
prop("Hocker")
kr = koerper([[(0, 0.045, -0.05, 0.042, 1.25), (0, 0.055, 0.0, 0.046, 1.2), (0, 0.062, 0.05, 0.034, 1.2), (0, 0.058, 0.075, 0.022, 1.4)]] + [x for s in (-1, 1) for x in ([(s * 0.045, 0.035, -0.045, 0.024), (s * 0.075, 0.022, -0.01, 0.016), (s * 0.07, 0.010, -0.06, 0.010), (s * 0.085, 0.007, -0.02, 0.008)], [(s * 0.035, 0.04, 0.045, 0.014), (s * 0.055, 0.02, 0.06, 0.009), (s * 0.055, 0.006, 0.075, 0.009)], [(s * 0.026, 0.092, 0.058, 0.014)])], "Kroete_Haut", 0.0045, 4, 0.7, rau=0.0035)
# Warzen sitzen auf der Haut (Strahl von außen auf den Körper)
for i in range(70):
    a = R(-1.25, 1.25); z = R(-0.085, 0.045); ri = V(math.sin(a), math.cos(a), 0); ok, ort, _n, _f = kr.ray_cast(V(0, 0.045, z) + ri * 0.3, -ri)
    if ok: ei(ort.x, ort.z, -ort.y, R(0.0022, 0.0048), "Kroete_Haut", (1, .75, 1), 2)
for s in (-1, 1): ei(s * 0.031, 0.096, 0.064, 0.0095, "Auge_Bernstein", (1, 1, 1), 2); ei(s * 0.0345, 0.096, 0.0705, 0.005, "Auge_Schwarz", (1.3, 0.6, 0.8), 2)
prop("Kroete")
export(OUT)
