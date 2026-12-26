# Nachzügler: Klappbett, Riegel am Aktenschrank, Bastel-Fundsachen, Kürbisstücke → assets/env/neu.glb
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "neu.glb")
random.seed(77); R = random.uniform; pi = math.pi
B = lambda x, y, z, w, h, d, m, b=0.01: box("b", (x, y, z), (w, h, d), m, b)
def lat(x, y, z, prof, mat, seg=18): return lathe("l", (x, y, z), prof, mat, seg)
def kissen(x, y, z, w, h, d, m, n=12):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0); bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=n, use_grid_fill=True)
    for v in bm.verts:
        a, b, c = v.co.x * 2, v.co.y * 2, v.co.z * 2; f = (1 - abs(a) ** 3.0) * (1 - abs(b) ** 3.0); k = 1 - 0.12 * abs(a) ** 6 * abs(b) ** 6
        v.co = Vector((a / 2 * w * k, b / 2 * d * k, c / 2 * h * (0.35 + 0.65 * max(0, f) ** 0.4) + 0.012 * h * noise.noise(Vector((a * 3 + x, b * 3 + z, c * 9)))))
    o = obj("ks", bm, m); o.location = V(x, y, z); smooth_by_angle(o, 60); return o

# ---- Klappbett: Kasten an der Wand (Ursprung Boden, Wand bei z = 0), Liege klappt um die lange Kante bei (0, 0.40, 0.25)
W = 2.06
for s in (-1, 1): B(s * (W / 2 + 0.05), 0.70, 0.14, 0.07, 1.40, 0.28, "Holz_Dunkel", 0.012)
B(0, 1.43, 0.15, W + 0.24, 0.06, 0.34, "Holz", 0.014); B(0, 0.17, 0.13, W + 0.03, 0.30, 0.24, "Holz_Dunkel", 0.01); B(0, 0.86, 0.02, W + 0.03, 1.1, 0.03, "Holz_Dunkel", 0.006)
for k in range(9): B(-0.92 + k * 0.23, 0.17, 0.254, 0.215, 0.24, 0.012, "Holz", 0.005)
for s in (-1, 1): cylx("ang", (s * (W / 2 + 0.005), 0.40, 0.25), 0.028, 0.05, "Eisen", "x", 16, 0.004)
prop("Klappbett_Kasten")
# Liege: Ursprung = Drehachse, liegt nach +z
for z in (0.03, 0.80): B(0, -0.02, z, 2.0, 0.09, 0.05, "Holz", 0.01)
for s in (-1, 1): B(s * 0.985, -0.02, 0.415, 0.05, 0.09, 0.80, "Holz", 0.01)
for k in range(9): B(-0.88 + k * 0.22, -0.035, 0.415, 0.20, 0.02, 0.74, "Holz_Kiste", 0.004)
for x in (-0.55, 0.55): B(x, -0.052, 0.415, 0.05, 0.014, 0.80, "Leder_Braun", 0.003); B(x, -0.06, 0.60, 0.07, 0.012, 0.055, "Messing", 0.003)
tube("gr", [(-0.09, -0.02, 0.825), (-0.08, -0.02, 0.87), (0.08, -0.02, 0.87), (0.09, -0.02, 0.825)], 0.011, "Eisen", 9)
kissen(0, 0.065, 0.415, 1.92, 0.13, 0.72, "Stoff_Sack"); kissen(-0.74, 0.15, 0.42, 0.36, 0.11, 0.58, "Laken")
bm = bmesh.new(); G = []
for j in range(37):
    row = []; x = -0.40 + 1.38 * j / 36
    for i in range(21):
        u = (i / 20 - 0.5) * 2; e = max(0, abs(u) - 0.8) / 0.2
        row.append(bm.verts.new(V(x, 0.142 - 0.115 * e ** 1.3 + 0.018 * noise.noise(Vector((u * 2.4, x * 4, 3))) + 0.008 * math.sin(x * 11 + u * 3), 0.415 + (u * 0.385 if e == 0 else math.copysign(0.308 + 0.075 * min(1, e * 1.6), u)))))
    G.append(row)
for j in range(36):
    for i in range(20): bm.faces.new((G[j][i], G[j + 1][i], G[j + 1][i + 1], G[j][i + 1]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("dk", bm, "Decke_Flicken"); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.018; bake(o); smooth_by_angle(o, 80)
prop("Klappbett_Liege")
# Stützbügel: Ursprung = Gelenk an der Außenkante, hängt nach −y
for s in (-1, 1): B(s * 0.86, -0.165, 0, 0.05, 0.35, 0.045, "Holz", 0.008)
B(0, -0.25, 0, 1.70, 0.04, 0.03, "Holz", 0.008); prop("Klappbett_Fuss")

# ---- Eiserner Riegel quer über zwei Schränke (Mitte = Ursprung, vor der Fläche)
B(0, 0, 0.012, 1.84, 0.075, 0.016, "Eisen", 0.004)
for x in (-0.88, -0.44, 0.44, 0.88): B(x, 0, 0.018, 0.05, 0.13, 0.026, "Eisen", 0.006); cylx("n", (x, 0.045, 0.033), 0.010, 0.012, "Messing", "z", 10, 0.002); cylx("n", (x, -0.045, 0.033), 0.010, 0.012, "Messing", "z", 10, 0.002)
tube("oe", [(-0.03, 0.0, 0.02), (-0.03, 0.0, 0.05), (0.03, 0.0, 0.05), (0.03, 0.0, 0.02)], 0.008, "Eisen", 9); prop("Riegel_Schrank")

# ---- Bastelkram
# Wollschal, zusammengelegt, Fransen
for k, m in enumerate(("Stoff_Rot", "Stoff_Haus", "Stoff_Rot")):
    kissen(0.01 * k, 0.022 + k * 0.034, 0.008 * k, 0.26 - k * 0.012, 0.05, 0.17, m, 8)
for i in range(3): B(-0.08 + i * 0.08, 0.092, 0.012, 0.028, 0.034, 0.158, "Messing", 0.012)
for i in range(13): x = -0.108 + i * 0.018; tube("fr", [(x, 0.03, 0.085), (x + R(-.004, .004), 0.012, 0.105), (x + R(-.01, .01), 0.004, 0.135)], 0.0042, "Stoff_Rot", 5)
prop("Fund_Schal")
# Taschenspiegel: aufgeklappt
cylx("d", (0, 0.010, 0.0), 0.052, 0.014, "Messing", "y", 30, 0.003); cylx("d2", (0, 0.0185, 0.0), 0.044, 0.003, "Stoff_Violett", "y", 28)
o = cylx("s", (0, 0, 0), 0.052, 0.012, "Messing", "z", 30, 0.003); rot(o, x=pi / 2 - 0.35); o.location = V(0, 0.066, -0.066)
o = cylx("s2", (0, 0, 0), 0.044, 0.003, "Spiegelglas", "z", 28); rot(o, x=pi / 2 - 0.35); o.location = V(0, 0.0635, -0.0585)
prop("Fund_Spiegel")
# Lederriemen, aufgerollt, mit Schnalle
bm = bmesh.new(); Q = []
for i in range(120):
    t = i / 119; a = t * 2 * pi * 3.6; r = 0.022 + 0.042 * t + (0.05 * max(0, t - 0.9) / 0.1); c = (math.cos(a) * r, math.sin(a) * r); Q.append([bm.verts.new(V(c[0], y, c[1])) for y in (0.002, 0.042)])
for i in range(119): bm.faces.new((Q[i][0], Q[i + 1][0], Q[i + 1][1], Q[i][1]))
o = obj("rm", bm, "Leder_Braun"); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.005; bake(o); smooth_by_angle(o, 40)
ex = math.cos(2 * pi * 3.6) * 0.114; ez = math.sin(2 * pi * 3.6) * 0.114
tube("sn", [(ex - 0.03, 0.003, ez + .01), (ex + 0.0, 0.003, ez + 0.05), (ex, 0.045, ez + 0.05), (ex - 0.03, 0.045, ez + .01)], 0.004, "Messing", 8, True); prop("Fund_Riemen")
# Zahnräder
def rad(x, y, z, r, n, h, m):
    pts = []
    for i in range(n):
        for (q, rr) in ((0.0, r * 0.84), (0.25, r * 0.84), (0.35, r), (0.65, r), (0.75, r * 0.84)): a = 2 * pi * (i + q) / n; pts.append((math.cos(a) * rr, math.sin(a) * rr))
    bm = bmesh.new(); u = [bm.verts.new(V(x + p[0], y, z + p[1])) for p in pts]; o_ = [bm.verts.new(V(x + p[0], y + h, z + p[1])) for p in pts]; N = len(pts)
    bm.faces.new(u); bm.faces.new(o_[::-1])
    for i in range(N): bm.faces.new((u[i], u[(i + 1) % N], o_[(i + 1) % N], o_[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("zr", bm, m); bevel(o, 0.0015, 1); cylx("na", (x, y + h / 2, z), r * 0.28, h * 1.8, m, "y", 18, 0.002); cylx("lo", (x, y + h * 1.42, z), r * 0.13, h * 0.2, "Russ", "y", 12)
rad(0, 0, 0, 0.055, 14, 0.010, "Messing"); rad(0.045, 0.012, 0.03, 0.034, 10, 0.009, "Eisen"); rad(-0.062, 0, 0.045, 0.026, 9, 0.008, "Messing"); prop("Fund_Zahnrad")

# ---- Kürbisstücke: dieselbe Schale, in 9 Scherben gebrochen (Ursprung = Mitte der Scherbe)
def kp(a, h):
    A = a * 2 * pi; H = h * pi; rip = 1 - 0.075 * abs(math.cos(A * 5)) ** 3; r = 0.36 * math.sin(H) ** 0.78 * rip
    return Vector((math.cos(A) * r, 0.24 - 0.235 * math.cos(H) - 0.03 * math.exp(-(r / 0.09) ** 2) * (1 if h > 0.5 else 0), math.sin(A) * r))
seeds = [(0.05, 0.3), (0.3, 0.25), (0.55, 0.28), (0.8, 0.32), (0.15, 0.62), (0.4, 0.66), (0.62, 0.6), (0.9, 0.65), (0.5, 0.95)]
def welch(a, h):
    b, q = 9, 0
    for i, s in enumerate(seeds):
        da = abs(a - s[0]); da = min(da, 1 - da) * math.sin(h * pi) * 1.9; d = math.hypot(da, (h - s[1])) + 0.05 * noise.noise(Vector((a * 14, h * 9, i * 3.1)))
        if d < b: b, q = d, i
    return q
for k in range(9):
    NU, NV = 100, 40; bm = bmesh.new(); vs = {}
    def vv(i, j):
        i %= NU
        if (i, j) not in vs: vs[(i, j)] = bm.verts.new(V(*kp(i / NU, j / NV)))
        return vs[(i, j)]
    for i in range(NU):
        for j in range(1, NV - 1):
            if welch((i + 0.5) / NU, (j + 0.5) / NV) == k: bm.faces.new((vv(i, j), vv(i + 1, j), vv(i + 1, j + 1), vv(i, j + 1)))
    c = sum((v.co for v in bm.verts), Vector()) / len(bm.verts)
    for v in bm.verts: v.co -= c
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if sum(f.normal.dot(f.calc_center_median() + c - V(0, 0.24, 0)) for f in bm.faces) < 0:
        for f in bm.faces: f.normal_flip()
    o = obj("ks", bm, "Kuerbis"); s = o.modifiers.new("s", "SOLIDIFY"); s.thickness = 0.035; s.offset = -1; bake(o); smooth_by_angle(o, 40)
    # Fruchtfleisch als dünne innere Haut
    bm2 = bmesh.new(); bm2.from_mesh(o.data); in_ = [f for f in bm2.faces if f.normal.dot(f.calc_center_median() + c - V(0, 0.24, 0)) > -0.25 * (f.calc_center_median() + c - V(0, 0.24, 0)).length]
    bmesh.ops.delete(bm2, geom=in_, context="FACES")
    for v in bm2.verts: v.co += v.normal * 0.0015
    obj("fl", bm2, "Kuerbisfleisch"); prop("Kuerbis_Stueck_%d" % k)
export(OUT)
