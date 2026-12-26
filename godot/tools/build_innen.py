# Innenräume (Büro, Kerker, Treppenhaus, Bibliothek, Schulleiter, Toilette, Schlafsaal, Klassenzimmer) → assets/env/innen.glb
# Ursprung unten Mitte, Vorderseite +z (Wandteile: Wand bei z = 0).
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "innen.glb")
random.seed(41); R = random.uniform; pi = math.pi
B = lambda x, y, z, w, h, d, m, b=0.01: box("b", (x, y, z), (w, h, d), m, b)
def BR(x, y, z, w, h, d, m, b=0.01, rx=0.0, ry=0.0, rz=0.0): o = box("b", (0, 0, 0), (w, h, d), m, b); rot(o, rx, ry, rz); o.location = V(x, y, z); return o
def lat(x, y, z, prof, mat, seg=18): return lathe("l", (x, y, z), prof, mat, seg)
def latd(x, y, z, prof, mat, seg=14, rx=0.0, rz=0.0): o = lathe("l", (0, 0, 0), prof, mat, seg); rot(o, x=rx, z=rz); o.location = V(x, y, z); return o
def ball(x, y, z, r, mat, s=(1, 1, 1), jit=0.0, sub=2):
    t = bmesh.new(); bmesh.ops.create_icosphere(t, subdivisions=sub, radius=r)
    for v in t.verts: q = v.co.normalized(); v.co = Vector((v.co.x * s[0], v.co.y * s[2], v.co.z * s[1])) * (1 + jit * (noise.noise(q * 2.3 + Vector((x * 9, y * 7, z * 5)))))
    o = obj("k", t, mat); o.location = V(x, y, z); smooth_by_angle(o, 80); return o
def ring(c, r, t, mat, ax="y", seg=24, ts=8, sy=1.0):
    P = []
    for i in range(seg):
        a = 2 * pi * i / seg; u, v = math.cos(a) * r, math.sin(a) * r * sy; P.append({"y": (c[0] + u, c[1], c[2] + v), "z": (c[0] + u, c[1] + v, c[2]), "x": (c[0], c[1] + v, c[2] + u)}[ax])
    return tube("rg", P, t, mat, ts, True)
def kette(pts, r=0.022, t=0.0055, mat="Eisen", l=0.055):      # Kette entlang eines Linienzugs, Glieder abwechselnd gedreht
    P = [Vector(p) for p in pts]; L = [0]; [L.append(L[-1] + (P[i + 1] - P[i]).length) for i in range(len(P) - 1)]; n = max(1, int(L[-1] / l))
    for k in range(n):
        s = (k + 0.5) * L[-1] / n; i = max(j for j in range(len(P) - 1) if L[j] <= s); d = (P[i + 1] - P[i]).normalized(); c = P[i] + d * (s - L[i]); up = Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((1, 0, 0)); a = d.cross(up).normalized(); a = a if k % 2 else d.cross(a).normalized(); Q = []
        for j in range(12): w = 2 * pi * j / 12; Q.append(c + d * math.cos(w) * l * 0.78 + a * math.sin(w) * r)
        tube("kg", Q, t, mat, 6, True)
def griff(x, y, z, w=0.10, m="Messing"): tube("gr", [(x - w / 2, y, z), (x - w / 2 * 0.85, y - 0.02, z + 0.03), (x + w / 2 * 0.85, y - 0.02, z + 0.03), (x + w / 2, y, z)], 0.007, m, 7); B(x, y + 0.004, z + 0.002, w * 1.25, 0.03, 0.006, m, 0.002)
def kerze(x, y, z, h, r=0.02, m="Wachs_Kerze"):
    lat(x, y, z, [(r * 1.02, 0), (r, h * 0.6), (r * 0.96, h - 0.004), (r * 0.7, h), (r * 0.3, h - 0.006), (0, h - 0.008)], m, 12)
    for q in range(4): a = R(0, 6.28); l = R(0.25, 0.8) * h; tube("tr", [(x + math.cos(a) * r, y + h - 0.004, z + math.sin(a) * r), (x + math.cos(a) * r * 1.12, y + h - l * 0.5, z + math.sin(a) * r * 1.12), (x + math.cos(a) * r * 1.05, y + h - l, z + math.sin(a) * r * 1.05)], [r * 0.18, r * 0.26, r * 0.34], m, 6)
    tube("do", [(x, y + h - 0.01, z), (x + 0.001, y + h + 0.012, z)], 0.0018, "Kohle", 5)
def kissen(x, y, z, w, h, d, m, n=12):      # weiches Polster
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0); bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=n, use_grid_fill=True)
    for v in bm.verts:
        a, b, c = v.co.x * 2, v.co.y * 2, v.co.z * 2; f = (1 - abs(a) ** 3.0) * (1 - abs(b) ** 3.0); k = 1 - 0.12 * abs(a) ** 6 * abs(b) ** 6; v.co = Vector((a / 2 * w * k, b / 2 * d * k, c / 2 * h * (0.35 + 0.65 * max(0, f) ** 0.4) + 0.012 * h * noise.noise(Vector((a * 3 + x, b * 3 + z, c * 9)))))
    o = obj("ks", bm, m); o.location = V(x, y, z); smooth_by_angle(o, 60); return o
# ================= Büro =================
def tischplatte(w, d, y, m, n=4):
    for k in range(n): B(0, y, (k - (n - 1) / 2) * d / n, w, 0.045, d / n - 0.004, m, 0.007)
tischplatte(2.3, 1.1, 0.80, "Holz_Tisch"); B(0, 0.755, 0, 2.12, 0.05, 0.98, "Holz_Dunkel", 0.008)
for s in (-1, 1):
    B(s * 0.80, 0.42, 0, 0.56, 0.64, 0.94, "Holz_Dunkel", 0.01); B(s * 0.80, 0.05, 0, 0.62, 0.10, 1.0, "Holz_Dunkel", 0.02)
    for f in (-1, 1):
        for k in range(3): y = 0.21 + k * 0.205; B(s * 0.80, y, f * 0.476, 0.48, 0.18, 0.03, "Holz", 0.012); B(s * 0.80, y, f * 0.488, 0.38, 0.09, 0.012, "Holz_Dunkel", 0.004)
    for k in range(3): griff(s * 0.80, 0.215 + k * 0.205, 0.497)
B(0, 0.60, -0.42, 1.06, 0.26, 0.03, "Holz_Dunkel", 0.006); B(0, 0.38, -0.44, 1.04, 0.56, 0.02, "Holz_Dunkel", 0.003); B(0, 0.67, 0.47, 1.0, 0.11, 0.03, "Holz", 0.01); griff(0, 0.67, 0.49, 0.12); prop("Schreibtisch")
def stuhl(name, stoff=None):
    for sx in (-1, 1):
        lat(sx * 0.20, 0, 0.19, [(0.018, 0), (0.026, 0.05), (0.018, 0.12), (0.028, 0.26), (0.022, 0.38), (0.028, 0.43), (0, 0.43)], "Holz", 10); tube("hb", [(sx * 0.20, 0, -0.21), (sx * 0.20, 0.45, -0.20), (sx * 0.195, 0.75, -0.23), (sx * 0.185, 1.02, -0.29)], [0.02, 0.024, 0.02, 0.016], "Holz", 9); B(sx * 0.20, 0.17, -0.01, 0.022, 0.03, 0.38, "Holz", 0.005)
    B(0, 0.22, 0.19, 0.38, 0.03, 0.022, "Holz", 0.005); B(0, 0.45, 0, 0.47, 0.035, 0.45, "Holz", 0.014)
    for k, y in enumerate((0.66, 0.80, 0.94)): BR(0, y, -0.225 - 0.025 * k, 0.38, 0.075, 0.016, "Holz", 0.006, rx=-0.16)
    if stoff: kissen(0, 0.485, 0.0, 0.42, 0.06, 0.40, stoff, 8)
    prop(name)
stuhl("Stuhl_Einfach"); stuhl("Stuhl_Polster", "Stoff_Rot")
# Brief: Pergament mit Faltkanten, Schrift und grünem Siegel (liegt)
bm = bmesh.new(); G = [[bm.verts.new(V(-0.15 + 0.30 * i / 12, 0.006 + 0.012 * abs(math.sin(j / 16 * 3 * pi)) + 0.006 * math.sin(i * 0.6), -0.21 + 0.42 * j / 16)) for i in range(13)] for j in range(17)]
for j in range(16):
    for i in range(12): bm.faces.new((G[j][i], G[j + 1][i], G[j + 1][i + 1], G[j][i + 1]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("br", bm, "Papier"); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.002; bake(o); smooth_by_angle(o, 60)
for k in range(9): B(-0.02 + R(-0.01, 0.01), 0.0205, -0.15 + k * 0.024, 0.20 + R(-0.03, 0.02), 0.0012, 0.005, "Tinte", 0)
lat(0.0, 0.016, 0.13, [(0.036, 0), (0.038, 0.004), (0.034, 0.009), (0.024, 0.0075), (0, 0.0075)], "Siegel_Gruen", 16); prop("Brief")
def buch(x, y, z, w, h, d, m, ry=0.0):      # liegend: w Breite, d Höhe des Buchs, h Dicke
    a = [BR(0, 0, 0, w, h, d, m, 0.004)]; bpy.data.objects.remove(a[0]); S, C = math.sin(ry), math.cos(ry); P = lambda u, v, t: (x + u * C + t * S, y + v, z - u * S + t * C)
    BR(*P(0, 0.004, 0), w, 0.008, d, m, 0.002, ry=ry); BR(*P(0, h - 0.004, 0), w, 0.008, d, m, 0.002, ry=ry); BR(*P(0.004, h / 2, 0), w - 0.018, h - 0.016, d - 0.016, "Papier", 0, ry=ry); BR(*P(-w / 2 + 0.004, h / 2, 0), 0.012, h, d, m, 0.004, ry=ry)
    for q in (-0.3, 0.0, 0.3): BR(*P(-w / 2 - 0.003, h / 2, q * d), 0.006, h * 1.02, 0.012, "Messing", 0.002, ry=ry)
buch(0, 0, 0, 0.24, 0.025, 0.33, "Leder_Violett"); lat(0.0, 0.026, 0, [(0.05, 0), (0.05, 0.002), (0, 0.002)], "Messing", 5); prop("Heft")
buch(0, 0, 0, 0.28, 0.06, 0.38, "Leder", 0.1); buch(0.01, 0.06, 0, 0.25, 0.05, 0.34, "Leder_Gruen", -0.25); buch(-0.01, 0.11, 0.01, 0.22, 0.045, 0.30, "Leder_Violett", 0.35); prop("Buecherstapel")
for s in (-1, 1):      # aufgeschlagenes Buch
    bm = bmesh.new(); n = 12; A = []
    for i in range(n + 1): u = i / n; yy = 0.012 + 0.045 * math.sin(min(1.0, u * 1.35 + 0.08) * pi) * (1 - 0.45 * u); A.append([bm.verts.new(V(s * 0.24 * u, yy, zz)) for zz in (-0.17, 0.17)] + [bm.verts.new(V(s * 0.24 * u, 0.006, zz)) for zz in (0.17, -0.17)])
    for i in range(n):
        for k in range(4): bm.faces.new((A[i][k], A[i + 1][k], A[i + 1][(k + 1) % 4], A[i][(k + 1) % 4]))
    bm.faces.new(A[0]); bm.faces.new(A[-1][::-1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); smooth_by_angle(obj("bo", bm, "Papier"), 40)
    B(s * 0.125, 0.003, 0, 0.25, 0.008, 0.36, "Leder", 0.002)
    for k in range(10): u = 0.16 + 0.0 * k; B(s * 0.125, 0.012 + 0.045 * math.sin(min(1.0, 0.52 * 1.35 + 0.08) * pi) * (1 - 0.45 * 0.52) + 0.003, -0.13 + k * 0.028, 0.14 - 0.03 * (k == 9), 0.001, 0.005, "Tinte", 0)
prop("Buch_Offen")
# Kerzenhalter aus Blech + Kerze (Docht bei y = 0.215)
lat(0, 0, 0, [(0.075, 0), (0.085, 0.004), (0.09, 0.018), (0.086, 0.018), (0.07, 0.007), (0.025, 0.007), (0.025, 0.045), (0.030, 0.05), (0.02, 0.05), (0, 0.045)], "Messing", 22); ring((0.10, 0.018, 0), 0.022, 0.004, "Messing", "z", 14, 6); kerze(0, 0.045, 0, 0.16, 0.019); prop("Kerzenhalter")
# Tintenfass + Feder
lat(0, 0, 0, [(0.036, 0), (0.038, 0.01), (0.034, 0.045), (0.016, 0.055), (0.019, 0.068), (0.012, 0.068), (0, 0.05)], "Glas_Flasche", 16)
bm = bmesh.new(); Q = []
for i in range(15): t = i / 14; c = Vector((0.005 + 0.10 * t + 0.05 * t * t, 0.05 + 0.24 * t, 0)); w = 0.022 * math.sin(min(1, max(0, (t - 0.25) / 0.75)) * pi) ** 0.6; d = Vector((0.24, -0.15, 0)).normalized(); Q.append([bm.verts.new(V(*(c - d * w))), bm.verts.new(V(c.x, c.y, 0.004)), bm.verts.new(V(*(c + d * w)))])
for i in range(14):
    for k in range(2): bm.faces.new((Q[i][k], Q[i + 1][k], Q[i + 1][k + 1], Q[i][k + 1]))
o = obj("fe", bm, "Feder"); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.002; bake(o); prop("Tintenfass")
# Aktenschrank 0,92 × 2,1 × 0,7: drei Doppelschübe mit Etiketten
B(0, 1.06, 0, 0.90, 2.04, 0.66, "Holz_Dunkel", 0.012); B(0, 2.08, 0.01, 0.92, 0.06, 0.70, "Holz", 0.014); B(0, 0.05, 0.01, 0.92, 0.10, 0.69, "Holz", 0.014)
for j in range(4):
    for i in (-1, 1):
        y = 0.35 + j * 0.47; B(i * 0.215, y, 0.338, 0.41, 0.44, 0.028, "Holz", 0.012); B(i * 0.215, y, 0.352, 0.33, 0.36, 0.012, "Holz_Dunkel", 0.004); B(i * 0.215, y + 0.07, 0.362, 0.15, 0.07, 0.008, "Messing", 0.002); B(i * 0.215, y + 0.07, 0.367, 0.125, 0.048, 0.003, "Papier", 0); griff(i * 0.215, y - 0.06, 0.358, 0.11)
prop("Aktenschrank")
def regal(name, W, H, D, n, m="Holz_Dunkel", rueck=True):
    for x in (-W / 2 + 0.025, W / 2 - 0.025): B(x, H / 2, 0, 0.05, H, D, m, 0.008)
    for j in range(n + 1): B(0, 0.10 + j * (H - 0.16) / n, 0.0, W - 0.08, 0.04, D - 0.02, m, 0.006)
    if rueck: B(0, H / 2, -D / 2 + 0.012, W - 0.06, H - 0.06, 0.02, m, 0)
    B(0, H + 0.02, 0.01, W + 0.06, 0.06, D + 0.05, m, 0.014); B(0, 0.04, 0.0, W + 0.03, 0.09, D + 0.03, m, 0.012); prop(name)
regal("Regal", 2.0, 2.55, 0.55, 4); regal("Buecherregal", 2.0, 2.52, 0.56, 4, "Holz_Tisch", False); regal("Buecherregal_Wand", 2.0, 3.12, 0.44, 5, "Holz_Tisch"); regal("Regal_Hoch", 2.0, 3.12, 0.46, 5, "Holz_Tisch")
# ein Buch (stehend, Rücken +z, 1×1×1-Einheiten: Breite x, Höhe y, Tiefe z) – Farbe je Instanz
bm = bmesh.new(); pr = [(-0.5, -0.5), (-0.5, 0.36), (-0.22, 0.5), (0.22, 0.5), (0.5, 0.36), (0.5, -0.5)]
lo = [bm.verts.new(V(a, 0, b)) for a, b in pr]; hi = [bm.verts.new(V(a, 1, b)) for a, b in pr]
for i in range(5): bm.faces.new((lo[i], lo[i + 1], hi[i + 1], hi[i]))
bm.faces.new(hi); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
o = obj("bu", bm, "Bucheinband"); smooth_by_angle(o, 40)
for y in (0.16, 0.80):
    bm = bmesh.new(); q = [(-0.51, 0.36), (-0.23, 0.518), (0.23, 0.518), (0.51, 0.36)]; a = [bm.verts.new(V(u, y - 0.014, w)) for u, w in q]; b = [bm.verts.new(V(u, y + 0.014, w)) for u, w in q]
    for i in range(3): bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
    for f in bm.faces: f.normal_update()
    if sum(f.normal.y for f in bm.faces) > 0: [f.normal_flip() for f in bm.faces]
    obj("bd", bm, "Buchgold")
prop("Buch")
# Katzenkorb aus Weide: Flechtringe, vorn niedriger; innen Kissen
for k in range(9):
    P = []; y = 0.03 + k * 0.034
    for i in range(48):
        a = 2 * pi * i / 48; f = max(0, math.sin(a)) ** 2; h = 1 - 0.62 * f; rr = 0.36 + 0.055 * (k / 8) ** 0.8 + 0.008 * math.sin(i * pi / 2 + k * pi); P.append((math.cos(a) * rr * 1.12, 0.02 + (y - 0.02) * h, math.sin(a) * rr * 0.92))
    tube("fl", P, 0.019 if k < 8 else 0.026, "Korb", 7, True)
for i in range(20): a = 2 * pi * i / 20; h = (1 - 0.62 * max(0, math.sin(a)) ** 2) * 0.28; tube("sp", [(math.cos(a) * 0.355 * 1.12, 0.01, math.sin(a) * 0.355 * 0.92), (math.cos(a) * 0.415 * 1.12, h + 0.02, math.sin(a) * 0.415 * 0.92)], 0.010, "Korb", 6)
lat(0, 0.0, 0, [(0.36, 0), (0.36, 0.03), (0, 0.03)], "Korb", 28); kissen(0, 0.085, 0, 0.70, 0.13, 0.58, "Stoff_Rot"); prop("Katzenkorb")
# Kessel auf drei Füßen, Gebräu mit Blasen; darunter Glut
lat(0, 0.0, 0, [(0, 0.26), (0.18, 0.27), (0.32, 0.36), (0.40, 0.52), (0.41, 0.66), (0.36, 0.78), (0.33, 0.82), (0.37, 0.86), (0.38, 0.90), (0.34, 0.90), (0.31, 0.82), (0.34, 0.76), (0.36, 0.66), (0, 0.60)], "Gusseisen_Schwarz", 32)
for k in range(3): a = k * 2 * pi / 3 + 0.5; tube("fu", [(math.cos(a) * 0.26, 0.40, math.sin(a) * 0.26), (math.cos(a) * 0.36, 0.22, math.sin(a) * 0.36), (math.cos(a) * 0.35, 0.04, math.sin(a) * 0.35), (math.cos(a) * 0.40, 0.0, math.sin(a) * 0.40)], [0.045, 0.035, 0.026, 0.035], "Gusseisen_Schwarz", 10)
for s in (-1, 1): ring((s * 0.43, 0.66, 0), 0.065, 0.011, "Eisen", "z", 18, 7); ball(s * 0.40, 0.73, 0, 0.028, "Eisen")
for y in (0.50, 0.72): lat(0, y, 0, [(0.40, 0), (0.42, 0.006), (0.42, 0.016), (0.40, 0.022)], "Gusseisen_Schwarz", 32)
prop("Kessel"); lat(0, 0.79, 0, [(0.345, 0), (0.0, 0.006)], "Gebraeu", 28)
for k in range(16): a = R(0, 6.28); r = 0.29 * math.sqrt(R(0, 1)); ball(math.cos(a) * r, 0.79, math.sin(a) * r, R(0.014, 0.038), "Gebraeu", (1, 0.7, 1))
prop("Kessel_Gebraeu")
for k in range(9): a = R(0, 6.28); r = R(0.05, 0.27); tube("ho", [(math.cos(a) * r, 0.03, math.sin(a) * r), (math.cos(a + 2.4) * r * 1.1, 0.07 + 0.012 * k, math.sin(a + 2.4) * r * 1.1)], 0.032, "Kohle", 8)
for k in range(26): a = R(0, 6.28); r = 0.24 * math.sqrt(R(0, 1)); ball(math.cos(a) * r, 0.03 + R(0, 0.05), math.sin(a) * r, R(0.018, 0.034), "Glut" if k % 3 else "Kohle", (1, 0.8, 1), 0.5, 1)
for k in range(11): a = 2 * pi * k / 11; ball(math.cos(a) * 0.42, 0.05, math.sin(a) * 0.42, 0.075, "Stein_Bruch", (1.2, 0.8, 1), 0.35)
prop("Feuerstelle")
# Werkbank 1,5 × 0,85 × 0,8 mit Schraubstock, Hammer, Säge, Hobel
for k in range(4): B(0, 0.825, (k - 1.5) * 0.2, 1.5, 0.07, 0.196, "Holz_Hell", 0.008)
for x in (-0.62, 0.62):
    for z in (-0.3, 0.3): B(x, 0.40, z, 0.10, 0.80, 0.10, "Holz", 0.01)
    B(x, 0.20, 0, 0.07, 0.08, 0.6, "Holz", 0.01); B(x, 0.74, 0, 0.08, 0.10, 0.7, "Holz", 0.01)
for k in range(3): B(0, 0.25, (k - 1) * 0.18, 1.3, 0.025, 0.17, "Holz_Kiste", 0.005)
B(0, 0.71, 0.33, 1.2, 0.13, 0.03, "Holz", 0.008); B(-0.48, 0.90, 0.28, 0.20, 0.08, 0.14, "Eisen", 0.015); B(-0.48, 0.96, 0.36, 0.17, 0.12, 0.05, "Eisen", 0.012); B(-0.48, 0.96, 0.43, 0.17, 0.12, 0.05, "Eisen", 0.012); latd(-0.48, 0.92, 0.43, [(0.016, 0), (0.016, 0.16), (0.028, 0.16), (0.028, 0.19), (0, 0.19)], "Eisen", 10, rx=pi / 2); tube("vk", [(-0.58, 0.92, 0.60), (-0.38, 0.92, 0.60)], 0.007, "Stahl", 7); ball(-0.58, 0.92, 0.60, 0.013, "Stahl"); ball(-0.38, 0.92, 0.60, 0.013, "Stahl")
BR(0.12, 0.878, 0.05, 0.32, 0.026, 0.034, "Holz_Hell", 0.01, ry=0.5); BR(0.27, 0.885, -0.03, 0.045, 0.045, 0.13, "Stahl", 0.008, ry=0.5); BR(0.42, 0.862, 0.22, 0.42, 0.004, 0.10, "Stahl", 0, ry=-0.2); BR(0.64, 0.875, 0.265, 0.13, 0.028, 0.12, "Holz", 0.01, ry=-0.2); B(-0.12, 0.90, -0.2, 0.24, 0.07, 0.07, "Holz", 0.012); BR(-0.13, 0.955, -0.2, 0.03, 0.09, 0.055, "Stahl", 0.004, rz=0.5); ball(-0.04, 0.96, -0.2, 0.026, "Holz_Dunkel")
for k in range(24): a = R(0, 6.28); BR(-0.1 + R(-0.25, 0.3), 0.864, -0.1 + R(-0.15, 0.2), R(0.02, 0.05), 0.006, 0.012, "Holz_Hell", 0, ry=a)
prop("Werkbank")
# Kette von der Decke mit Handschelle (Ursprung oben, 1 m)
def schelle(x, y, z): ring((x, y, z), 0.05, 0.011, "Eisen", "z", 20, 8, 0.85); B(x + 0.052, y, z, 0.03, 0.05, 0.034, "Eisen", 0.005); kette([(x, y + 0.045, z), (x, y + 0.10, z)], 0.016, 0.005)
lat(0, -0.02, 0, [(0.06, 0), (0.06, 0.02), (0, 0.02)], "Eisen", 16); ring((0, -0.05, 0), 0.032, 0.009, "Eisen", "z", 14, 7); kette([(0, -0.07, 0), (0, -0.86, 0)]); schelle(0, -0.95, 0); prop("Deckenkette")
def wandkette(name, l, m="Eisen"):
    B(0, 0, 0.012, 0.12, 0.16, 0.024, m, 0.006)
    for x in (-0.04, 0.04):
        for y in (-0.055, 0.055): ball(x, y, 0.024, 0.012, m)
    ring((0, -0.02, 0.045), 0.036, 0.009, m, "z", 14, 7); P = [(0, -0.05, 0.055), (0.02, -l * 0.5, 0.05), (0.01, -l, 0.05)]; kette(P, mat=m); ring((0.01, -l - 0.06, 0.05), 0.058, 0.012, m, "z", 20, 8, 0.85); B(0.07, -l - 0.06, 0.05, 0.03, 0.06, 0.036, m, 0.005); prop(name)
wandkette("Wandkette", 0.62); wandkette("Wandkette_Poliert", 0.62, "Stahl"); wandkette("Wandkette_Kurz", 0.36, "Stahl")
# Konfisziertes: Stinkbombenglas, Kauspielzeug-Frisbee, Scherzdose, Jo-Jo, Knallfrosch-Schachtel
lat(0, 0, 0, [(0.085, 0), (0.09, 0.01), (0.09, 0.15), (0.07, 0.18), (0.07, 0.195), (0, 0.19)], "Glas_Klar", 20); lat(0, 0.19, 0, [(0.078, 0), (0.078, 0.025), (0, 0.03)], "Eisen", 20)
for k in range(9): a = k * 2.4; r = 0.045 if k % 4 else 0.0; ball(math.cos(a) * r, 0.03 + 0.016 * k, math.sin(a) * r, 0.026, "Stinkbombe", (1, 1, 1), 0.12)
prop("Fund_Stinkbomben")
latd(0, 0.12, -0.04, [(0.12, 0), (0.125, 0.012), (0.10, 0.026), (0, 0.030)], "Spielzeug_Rot", 26, rx=1.25)
for k in range(12): a = k * 2 * pi / 12; o = latd(math.cos(a) * 0.118, 0.12 + math.sin(a) * 0.112, -0.032 + 0.036 * math.sin(a) * -1, [(0.010, 0), (0, 0.03)], "Knochen", 6, rx=1.25)
prop("Fund_Frisbee")
B(0, 0.055, 0, 0.17, 0.11, 0.12, "Spielzeug_Gelb", 0.008); B(0, 0.115, 0, 0.178, 0.02, 0.128, "Spielzeug_Rot", 0.006); B(0, 0.055, 0.061, 0.09, 0.05, 0.003, "Papier", 0); prop("Fund_Schachtel")
for s in (-1, 1): latd(s * 0.012, 0.055, 0, [(0.055, 0), (0.055, 0.014), (0.045, 0.024), (0, 0.026)], "Spielzeug_Blau", 20, rz=-s * pi / 2)
tube("jo", [(0, 0.105, 0), (0.05, 0.09, 0.05), (0.09, 0.012, 0.09), (0.13, 0.006, 0.04), (0.10, 0.006, -0.02)], 0.003, "Seil", 5); prop("Fund_JoJo")
for k in range(4): latd(-0.06 + k * 0.045, 0.0, 0.0 + 0.01 * (k % 2), [(0.02, 0), (0.02, 0.17), (0.022, 0.17), (0.0, 0.225)], ("Spielzeug_Rot", "Spielzeug_Blau", "Spielzeug_Gelb", "Spielzeug_Gruen")[k], 12)
tube("bd", [(-0.09, 0.09, 0.025), (0.10, 0.09, 0.03)], 0.004, "Seil", 5); prop("Fund_Raketen")
ball(0, 0.075, 0, 0.075, "Spielzeug_Rosa", (1, 1, 1)); ball(0.0, 0.16, 0.02, 0.05, "Spielzeug_Rosa", (1.1, 0.9, 1))
for s in (-1, 1): ball(s * 0.02, 0.175, 0.06, 0.012, "Emaille"); ball(s * 0.02, 0.175, 0.07, 0.006, "Kohle"); ball(s * 0.07, 0.09, 0.03, 0.028, "Spielzeug_Rosa")
prop("Fund_Quietscheding")
# ================= Kerker =================
def pfeiler(h):
    B(0, h / 2, 0, 0.62, h, 0.62, "Stein_Dunkel", 0.05); B(0, 0.16, 0, 0.76, 0.32, 0.76, "Stein_Dunkel", 0.05); B(0, h - 0.10, 0, 0.78, 0.20, 0.78, "Stein_Dunkel", 0.04)
pfeiler(2.80); prop("Kerkerpfeiler")
# Tonnengewölbe über dem Gang (Spannweite 4 m, Kämpfer 2,8 m, Scheitel 4,72 m), 1 m lang, entlang z streckbar
A = [(-2.0 * math.cos(pi * i / 24), 2.8 + 1.92 * math.sin(pi * i / 24)) for i in range(25)]; prism("tg", (0, 0, 0), "z", [(-2.22, 2.60), (-2.0, 2.60)] + A + [(2.0, 2.60), (2.22, 2.60), (2.22, 4.80), (-2.22, 4.80)], 1.0, "Stein_Dunkel"); prop("Tonnengewoelbe")
A2 = [(-1.8 * math.cos(pi * i / 24), 2.8 + 1.72 * math.sin(pi * i / 24)) for i in range(25)]; prism("gr", (0, 0, 0), "z", A + A2[::-1], 0.42, "Stein_Trim"); o = prism("ks", (0, 4.40, 0), "z", [(-0.16, 0), (0.16, 0), (0.24, 0.40), (-0.24, 0.40)], 0.52, "Stein_Trim"); prop("Gurtbogen")
# Gitterstab 2,6 m (vierkantig, verdreht)
bm = bmesh.new(); Rg = []
for i in range(27): y = 2.6 * i / 26; a = (max(0, min(1, (y - 0.6) / 1.4))) * 4 * pi; Rg.append([bm.verts.new(V(math.cos(a + pi / 4 + k * pi / 2) * 0.022, y, math.sin(a + pi / 4 + k * pi / 2) * 0.022)) for k in range(4)])
for i in range(26):
    for k in range(4): bm.faces.new((Rg[i][k], Rg[i][(k + 1) % 4], Rg[i + 1][(k + 1) % 4], Rg[i + 1][k]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); obj("gs", bm, "Eisen"); prop("Gitterstab")
B(0, 0, 0, 1.0, 0.07, 0.035, "Eisen", 0.004); prop("Gitterband")
# Gittertür 1,4 × 2,5, Angel bei x = 0
def gittertuer(w, h):
    for y in (0.08, h * 0.36, h * 0.66, h - 0.05): B(w / 2, y, 0, w, 0.08, 0.04, "Eisen", 0.005)
    for x in (0.035, w - 0.035): B(x, h / 2, 0, 0.07, h, 0.055, "Eisen", 0.006)
    n = 6
    for k in range(1, n): x = w * k / n; tube("st", [(x, 0.06, 0), (x, h - 0.05, 0)], 0.016, "Eisen", 8)
    for k in range(1, n):
        for y in (0.08, h * 0.36, h * 0.66, h - 0.05): ball(w * k / n, y, 0.022, 0.013, "Eisen", sub=1)
    B(w - 0.14, h * 0.44, 0.03, 0.20, 0.26, 0.07, "Eisen", 0.012); lat(w - 0.14, h * 0.44, 0.07, [(0, 0)] * 1 + [(0.0, 0.001)], "Eisen", 6) if False else None; B(w - 0.14, h * 0.42, 0.068, 0.018, 0.05, 0.004, "Kohle", 0.002); ring((w - 0.14, h * 0.50, 0.085), 0.045, 0.008, "Eisen", "z", 16, 7)
    for y in (0.35, h - 0.4): lat(0, y - 0.07, 0, [(0.03, 0), (0.03, 0.14), (0, 0.14)], "Eisen", 10)
gittertuer(1.4, 2.5); prop("Gittertuer")
# Strohhaufen: Büschel aus Halmen
def halme(n, rad, hoch, m1, m2):
    for m, cnt in ((m1, n), (m2, n // 3)):
        bm = bmesh.new()
        for k in range(cnt):
            a = R(0, 6.28); r = rad * math.sqrt(R(0, 1)); y = max(0.008, hoch * (1 - (r / rad) ** 2) * R(0.55, 1.0)); c = Vector((math.cos(a) * r * 1.15, y, math.sin(a) * r)); w = R(0, 6.28); l = R(0.12, 0.26); d = Vector((math.cos(w) * l, R(-0.05, 0.06) * (1 if y > 0.03 else 0), math.sin(w) * l)); s = Vector((-math.sin(w), 0, math.cos(w))) * 0.005; u = Vector((0, 0.006, 0))
            v = [bm.verts.new(V(*q)) for q in (c - d - s, c - d + s, c + d + s, c + d - s, c - d + u, c + d + u)]; bm.faces.new((v[0], v[3], v[5], v[4])); bm.faces.new((v[1], v[4], v[5], v[2]))
        o = obj("ha", bm, m)
    ball(0, 0.0, 0, 1.0, "Stroh", (rad * 0.98, hoch * 0.8, rad * 0.86), 0.25, 3)
halme(900, 0.72, 0.20, "Halm", "Halm_Dunkel"); prop("Strohhaufen"); halme(260, 0.55, 0.05, "Halm", "Halm_Dunkel"); prop("Stroh_Flach")
# Eimer
lat(0, 0, 0, [(0.13, 0.0), (0.135, 0.0), (0.18, 0.34), (0.19, 0.345), (0.19, 0.36), (0.172, 0.36), (0.128, 0.02), (0, 0.02)], "Blech", 26)
for y, r in ((0.09, 0.149), (0.24, 0.169)): lat(0, y, 0, [(r, 0), (r + 0.006, 0.006), (r + 0.006, 0.018), (r + 0.001, 0.024)], "Eisen", 26)
tube("eh", [(-0.185, 0.33, 0), (-0.17, 0.22, 0.10), (0, 0.16, 0.175), (0.17, 0.22, 0.10), (0.185, 0.33, 0)], 0.006, "Eisen", 7); prop("Eimer"); lat(0, 0.27, 0, [(0.165, 0), (0, 0.001)], "Wasserflaeche", 22); prop("Eimer_Wasser")
# ================= Treppenhaus =================
lat(0, 0, 0, [(0.045, 0), (0.045, 0.06), (0.024, 0.09), (0.032, 0.13), (0.048, 0.24), (0.050, 0.32), (0.026, 0.47), (0.020, 0.52), (0.034, 0.55), (0.020, 0.58), (0.024, 0.76), (0.034, 0.82), (0.045, 0.85), (0.045, 0.92), (0, 0.92)], "Holz_Tisch", 12); prop("Baluster")
B(0, 0.55, 0, 0.17, 1.10, 0.17, "Holz_Tisch", 0.014); B(0, 0.10, 0, 0.21, 0.20, 0.21, "Holz_Tisch", 0.016); B(0, 1.10, 0, 0.23, 0.05, 0.23, "Holz_Tisch", 0.014); lat(0, 1.12, 0, [(0.06, 0), (0.035, 0.025), (0.075, 0.09), (0.07, 0.14), (0.03, 0.18), (0.022, 0.20), (0, 0.215)], "Messing", 18)
for ax in (0, 1):
    for s in (-1, 1): B(0 if ax else s * 0.087, 0.62, s * 0.087 if ax else 0, 0.10 if ax else 0.008, 0.62, 0.008 if ax else 0.10, "Holz_Dunkel", 0.002)
prop("Gelaenderpfosten")
prism("hl", (0, 0, 0), "x", [(-0.055, -0.035), (0.055, -0.035), (0.065, 0.0), (0.05, 0.035), (0.02, 0.048), (-0.02, 0.048), (-0.05, 0.035), (-0.065, 0.0)], 1.0, "Holz_Tisch"); prop("Handlauf")
# runde Tragsäule 7,1 m mit Rippen, Basis und ausladendem Kapitell
lat(0, 0, 0, [(1.15, 0), (1.15, 0.25), (1.0, 0.32), (1.03, 0.45), (0.90, 0.56), (0.72, 0.64), (0.66, 0.78)], "Stein_Trim", 32)
bm = bmesh.new(); Rg = []
for i, y in enumerate((0.7, 2.4, 4.2, 5.9)): Rg.append([bm.verts.new(V(math.cos(2 * pi * k / 64) * (0.62 + 0.035 * abs(math.cos(8 * 2 * pi * k / 64))), y, math.sin(2 * pi * k / 64) * (0.62 + 0.035 * abs(math.cos(8 * 2 * pi * k / 64))))) for k in range(64)])
for i in range(3):
    for k in range(64): bm.faces.new((Rg[i][k], Rg[i][(k + 1) % 64], Rg[i + 1][(k + 1) % 64], Rg[i + 1][k]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); smooth_by_angle(obj("sc", bm, "Stein_Saeule"), 40)
lat(0, 5.8, 0, [(0.66, 0), (0.76, 0.05), (0.76, 0.13), (0.68, 0.18), (0.72, 0.34), (0.95, 0.72), (1.35, 1.0), (1.45, 1.08), (1.45, 1.30), (0, 1.30)], "Stein_Trim", 32); prop("Tragsaeule")
prism("ko", (0, 0, 0), "x", [(0, 0), (0.10, 0.02), (0.18, 0.14), (0.20, 0.28), (0.34, 0.40), (0.52, 0.50), (0.60, 0.62), (0.60, 0.80), (0, 0.80)], 0.42, "Stein_Trim"); o = bevel(SC.collection.objects[-1], 0.012) if False else None; prop("Konsole")
# Porträtrahmen (1,0 × 1,3 außen) – Bildfläche „Bild0“
def rahmen(name, W, H, bild):
    prism("bf", (0, -H / 2, 0.02), "z", [(-W / 2, 0), (W / 2, 0), (W / 2, H), (-W / 2, H)], 0.01, bild, uv=True); t = 0.09
    for (x, y, w, h) in ((0, H / 2 + t / 2 - 0.01, W + 2 * t, t), (0, -H / 2 - t / 2 + 0.01, W + 2 * t, t), (-W / 2 - t / 2 + 0.01, 0, t, H), (W / 2 + t / 2 - 0.01, 0, t, H)):
        B(x, y, 0.03, w, h, 0.06, "Rahmen", 0.014); B(x, y, 0.062, w - (0.045 if w > h else 0.045), h - 0.045, 0.02, "Rahmen", 0.008)
    for sx in (-1, 1):
        for sy in (-1, 1): ball(sx * (W / 2 + t / 2 - 0.01), sy * (H / 2 + t / 2 - 0.01), 0.07, 0.045, "Rahmen", (1, 1, 0.45)); 
    ball(0, H / 2 + t * 0.7, 0.06, 0.06, "Rahmen", (1.6, 0.7, 0.5)); prop(name)
for i in range(8): rahmen("Portraet_%d" % i, 0.8, 1.1, "Portraet%d" % i)
rahmen("Bild_Norris", 1.14, 0.84, "Bild_Katze")
# ================= Bibliothek =================
tischplatte(2.0, 1.0, 0.76, "Holz_Tisch", 3); B(0, 0.70, 0, 1.84, 0.08, 0.86, "Holz_Tisch", 0.01)
for x in (-0.82, 0.82):
    for z in (-0.35, 0.35): lat(x, 0, z, [(0.05, 0), (0.055, 0.05), (0.035, 0.09), (0.055, 0.20), (0.06, 0.34), (0.035, 0.50), (0.05, 0.56), (0.05, 0.68), (0, 0.68)], "Holz_Tisch", 14)
    B(x, 0.14, 0, 0.05, 0.05, 0.70, "Holz_Tisch", 0.008)
B(0, 0.14, 0, 1.64, 0.05, 0.06, "Holz_Tisch", 0.008); prop("Lesetisch")
# Leselampe: Messingfuß, grüner Glasschirm
lat(0, 0, 0, [(0.10, 0), (0.105, 0.012), (0.06, 0.03), (0.018, 0.05), (0.014, 0.18), (0.024, 0.20), (0.012, 0.22), (0.012, 0.33), (0.02, 0.35), (0, 0.36)], "Messing", 20); latd(0, 0.30, 0, [(0.15, 0), (0.155, 0.008), (0.12, 0.07), (0.05, 0.10), (0.03, 0.105)], "Lampenschirm", 24); ball(0, 0.32, 0, 0.032, "Lampe"); prop("Leselampe")
lat(0, 0, 0, [(0.17, 0), (0.17, 0.02), (0.08, 0.04), (0.03, 0.07), (0.022, 0.10), (0.022, 0.92), (0.04, 0.94), (0.04, 0.97), (0.02, 0.99), (0.045, 1.04), (0.03, 1.08), (0, 1.09)], "Messing", 20); prop("Kordelstaender")
tube("kd", [(0, 0.95 - 0.26 * math.sin(pi * i / 16), -0.95 + 1.9 * i / 16) for i in range(17)], 0.022, "Stoff_Rot", 10); prop("Absperrkordel")
for x in (-0.24, 0.24): tube("lh", [(x, 0, 0.62), (x, 2.7, 0.02)], 0.026, "Holz_Tisch", 8)
for k in range(8): t = 0.10 + k * 0.115; tube("ls", [(-0.24, 2.7 * t, 0.62 - 0.60 * t), (0.24, 2.7 * t, 0.62 - 0.60 * t)], 0.017, "Holz_Tisch", 7)
for x in (-0.24, 0.24): latd(x, 0.04, 0.62, [(0.04, -0.012), (0.04, 0.012), (0, 0.012)], "Messing", 14, rz=pi / 2)
prop("Bibliotheksleiter")
lat(0, 0, 0, [(0.20, 0), (0.20, 0.03), (0.06, 0.06), (0.035, 0.12), (0.045, 0.40), (0.03, 0.62), (0.05, 0.66), (0, 0.66)], "Holz_Tisch", 18); ring((0, 0.92, 0), 0.27, 0.014, "Messing", "z", 32, 8); ball(0, 0.92, 0, 0.23, "Globus", (1, 1, 1), 0, 4); ring((0, 0.92, 0), 0.265, 0.016, "Holz_Tisch", "y", 32, 8); prop("Globus")
# ================= Schulleiterbüro =================
# Wasserspeier: sitzender Greif auf Sockel (Höhe 1,75)
B(0, 0.08, 0, 0.82, 0.16, 0.82, "Stein_Trim", 0.02); B(0, 0.36, 0, 0.66, 0.42, 0.66, "Stein_Grau", 0.02); B(0, 0.60, 0, 0.78, 0.10, 0.78, "Stein_Trim", 0.02); g = "Stein_Grau"
ball(0, 0.92, -0.10, 0.24, g, (0.95, 1.25, 1.05), 0.10, 3); ball(0, 1.10, 0.05, 0.20, g, (1, 1.2, 0.9), 0.10, 3); tube("ha", [(0, 1.18, 0.04), (0, 1.36, 0.10), (0, 1.46, 0.17)], [0.15, 0.125, 0.11], g, 12); ball(0, 1.50, 0.18, 0.125, g, (0.95, 0.95, 1.1), 0.08, 3); latd(0, 1.49, 0.28, [(0.065, 0), (0.05, 0.06), (0.028, 0.11), (0, 0.13)], g, 10, rx=pi / 2 + 0.45)
for s in (-1, 1):
    ball(s * 0.055, 1.54, 0.27, 0.02, "Kohle"); tube("br", [(s * 0.02, 1.57, 0.29), (s * 0.07, 1.585, 0.27), (s * 0.11, 1.56, 0.21)], [0.014, 0.018, 0.008], g, 7); tube("oh", [(s * 0.07, 1.58, 0.15), (s * 0.10, 1.70, 0.08), (s * 0.11, 1.76, 0.02)], [0.04, 0.026, 0.004], g, 8)
    tube("vb", [(s * 0.12, 1.06, 0.12), (s * 0.13, 0.86, 0.20), (s * 0.13, 0.70, 0.24), (s * 0.13, 0.67, 0.32)], [0.085, 0.062, 0.055, 0.05], g, 10); ball(s * 0.20, 0.80, -0.06, 0.13, g, (0.7, 1.1, 1.3), 0.08); tube("hf", [(s * 0.22, 0.70, 0.02), (s * 0.22, 0.68, 0.18)], [0.055, 0.045], g, 8)
    for q in range(3): ball(s * (0.10 + 0.035 * q), 0.672, 0.36, 0.022, g, (0.8, 0.8, 1.6))
    for q in range(7): t = q / 6; tube("fe", [(s * 0.12, 1.18 - 0.02 * q, -0.10), (s * (0.30 + 0.03 * t), 1.42 - 0.10 * q, -0.20 - 0.02 * q), (s * (0.36 - 0.05 * t), 1.66 - 0.155 * q, -0.30 - 0.01 * q)], [0.045, 0.05, 0.012], g, 7)
tube("sw", [(0, 0.72, -0.28), (0.12, 0.68, -0.34), (0.26, 0.70, -0.22), (0.30, 0.80, -0.10)], [0.04, 0.03, 0.022, 0.035], g, 8); prop("Wasserspeier")
# Schulleitertisch 3,7 × 1,25 (Länge entlang x)
for k in range(4): B(0, 0.80, (k - 1.5) * 0.31, 3.7, 0.06, 0.306, "Holz_Tisch", 0.012)
B(0, 0.75, 0, 3.55, 0.05, 1.14, "Holz_Tisch", 0.012); B(0, 0.40, 0.40, 2.0, 0.66, 0.04, "Holz_Tisch", 0.006)
for s in (-1, 1):
    B(s * 1.35, 0.40, 0, 0.80, 0.68, 1.02, "Holz_Tisch", 0.012); B(s * 1.35, 0.05, 0, 0.88, 0.10, 1.10, "Holz_Tisch", 0.02)
    for f in (-1, 1): B(s * 1.35, 0.42, f * 0.52, 0.62, 0.48, 0.02, "Holz_Dunkel", 0.006); ring((s * 1.35, 0.42, f * 0.535), 0.15, 0.014, "Messing", "z", 28, 7); ball(s * 1.35, 0.42, f * 0.53, 0.05, "Messing", (1, 1, 0.4))
    for x in (0.97, 1.73):
        for f in (-1, 1): lat(s * x, 0.10, f * 0.53, [(0.05, 0), (0.05, 0.04), (0.032, 0.08), (0.045, 0.30), (0.032, 0.52), (0.05, 0.57), (0.05, 0.62), (0, 0.62)], "Holz_Tisch", 12)
for k in range(5): x = -0.76 + 0.38 * k; B(x, 0.42, 0.425, 0.30, 0.46, 0.02, "Holz_Dunkel", 0.006); ball(x, 0.42, 0.43, 0.03, "Messing", (1, 1, 0.5))
prop("Schulleitertisch")
# Silbergeräte: surrende Kugelringe, Spiralturm, Dampfpfeifchen
lat(0, 0, 0, [(0.09, 0), (0.09, 0.015), (0.03, 0.04), (0.015, 0.08), (0, 0.10)], "Silber", 20); prop("Geraet_Fuss")
for k, (r, ax) in enumerate(((0.12, "x"), (0.105, "z"), (0.09, "y"))): ring((0, 0, 0), r, 0.006, "Silber" if k % 2 == 0 else "Messing", ax, 30, 7)
ball(0, 0, 0, 0.045, "Kristall", sub=3); prop("Geraet_Ringe")
lat(0, 0, 0, [(0.10, 0), (0.10, 0.015), (0.05, 0.03), (0.012, 0.05), (0.010, 0.36), (0, 0.37)], "Silber", 20); tube("sp", [(math.cos(i * 0.5) * (0.10 - i * 0.0016), 0.06 + i * 0.0055, math.sin(i * 0.5) * (0.10 - i * 0.0016)) for i in range(54)], 0.006, "Silber", 6)
for k in range(5): a = k * 1.256; tube("ar", [(0, 0.34, 0), (math.cos(a) * 0.09, 0.36, math.sin(a) * 0.09)], 0.004, "Silber", 5); ball(math.cos(a) * 0.09, 0.36, math.sin(a) * 0.09, 0.016, "Kristall")
prop("Geraet_Spirale")
lat(0, 0, 0, [(0.10, 0), (0.08, 0.03), (0.09, 0.06), (0.11, 0.12), (0.08, 0.19), (0.03, 0.23), (0.02, 0.30), (0.03, 0.32), (0, 0.33)], "Silber", 24)
for s in (-1, 1): tube("ro", [(s * 0.09, 0.12, 0), (s * 0.18, 0.15, 0), (s * 0.19, 0.24, 0), (s * 0.14, 0.27, 0)], 0.012, "Messing", 8); latd(s * 0.14, 0.27, 0, [(0.012, 0), (0.03, 0.04), (0.026, 0.04), (0, 0.01)], "Messing", 12, rz=s * 0.8)
ball(0, 0.12, 0.10, 0.03, "Kristall"); prop("Geraet_Pfeife")
lat(0, 0, 0, [(0.05, 0), (0.05, 0.008), (0.03, 0.015), (0.09, 0.035), (0.14, 0.07), (0.135, 0.07), (0.08, 0.04), (0, 0.032)], "Silber", 24)
for k in range(16): a = k * 2.4; r = 0.10 * math.sqrt(k / 16); o = ball(math.cos(a) * r, 0.065 + 0.02 * (1 - k / 16), math.sin(a) * r, 0.018, "Zitronendrop", (1.35, 0.9, 0.9))
prop("Bonbonschale")
# Denkarium: Steinbecken mit Runen, silbriger Schimmer
lat(0, 0, 0, [(0.34, 0), (0.34, 0.08), (0.26, 0.12), (0.17, 0.20), (0.14, 0.34), (0.15, 0.60), (0.22, 0.72), (0.38, 0.82), (0.50, 0.94), (0.54, 1.00), (0.55, 1.07), (0.49, 1.08), (0.44, 1.00), (0, 0.90)], "Stein_Grau", 40)
for k in range(18): a = k * 2 * pi / 18; BR(math.cos(a) * 0.52, 1.0, math.sin(a) * 0.52, 0.045, 0.05, 0.02, "Rune", 0.004, ry=pi / 2 - a)
lat(0, 1.02, 0, [(0.465, 0), (0.3, 0.008), (0.16, 0.002), (0.05, 0.016), (0, 0.018)], "Gedanken", 36); prop("Denkarium")
# Sprechender Hut
def hut():
    n = 26; Rg = []; bm = bmesh.new()
    prof = [(0.27, 0.0, 0), (0.26, 0.012, 0), (0.17, 0.03, 0), (0.135, 0.06, 0), (0.125, 0.14, 0.005), (0.115, 0.20, 0.012), (0.118, 0.225, 0.016), (0.095, 0.30, 0.02), (0.070, 0.37, 0.0), (0.074, 0.39, -0.01), (0.045, 0.46, -0.05), (0.028, 0.50, -0.10), (0.010, 0.50, -0.155)]
    for j, (r, y, dx) in enumerate(prof):
        Rg.append([bm.verts.new(V(math.cos(2 * pi * k / n) * r * (1 + 0.06 * noise.noise(Vector((k * 0.7, j * 0.9, 1)))) + dx, y + (0.03 * math.sin(4 * pi * k / n + 1) * (r - 0.12) / 0.15 if j < 3 else 0) + 0.010 * noise.noise(Vector((k * 0.9, j * 1.3, 5))), math.sin(2 * pi * k / n) * r * (1 + 0.06 * noise.noise(Vector((k * 0.7 + 9, j * 0.9, 1)))) - (0.022 if j in (5,) and 5 < k < 9 else 0))) for k in range(n)])
    for j in range(len(prof) - 1):
        for k in range(n): bm.faces.new((Rg[j][k], Rg[j][(k + 1) % n], Rg[j + 1][(k + 1) % n], Rg[j + 1][k]))
    bm.faces.new(Rg[-1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("hu", bm, "Filz_Alt"); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.008; ss = o.modifiers.new("ss", "SUBSURF"); ss.levels = 1; bake(o); smooth_by_angle(o, 80)
    tube("mu", [(-0.075, 0.135, 0.10), (-0.03, 0.115, 0.124), (0.03, 0.118, 0.126), (0.075, 0.14, 0.105)], [0.004, 0.010, 0.010, 0.004], "Kohle", 7)
    for s in (-1, 1): tube("au", [(s * 0.07, 0.235, 0.085), (s * 0.045, 0.225, 0.105), (s * 0.018, 0.215, 0.115)], [0.003, 0.008, 0.004], "Kohle", 6)
    lat(0, 0.052, 0, [(0.140, 0), (0.143, 0.01), (0.138, 0.032), (0.134, 0.034)], "Leder_Dunkel", 26); prop("Sprechender_Hut")
hut()
# Fawkes (Phönix) + Stange
lat(0, 0, 0, [(0.24, 0), (0.24, 0.02), (0.10, 0.05), (0.03, 0.10), (0.022, 0.16), (0.022, 1.40), (0.05, 1.43), (0.03, 1.48), (0, 1.49)], "Messing", 22); tube("qs", [(0, 1.50, -0.34), (0, 1.50, 0.34)], 0.022, "Messing", 10); ball(0, 1.50, -0.35, 0.035, "Messing"); ball(0, 1.50, 0.35, 0.035, "Messing"); lat(0, 1.02, 0, [(0.05, 0), (0.24, 0.015), (0.25, 0.04), (0.235, 0.04), (0, 0.02)], "Messing", 26); prop("Vogelstange")
F, F2 = "Feder_Rot", "Feder_Gold"
ball(0, 0.05, 0.0, 0.115, F, (0.92, 1.35, 1.05), 0.05, 3); tube("ha", [(0, 0.14, 0.02), (0, 0.24, 0.065), (0, 0.31, 0.075)], [0.082, 0.052, 0.05], F, 12); ball(0, 0.335, 0.085, 0.057, F, (0.9, 0.95, 1.15), 0, 3); latd(0, 0.335, 0.135, [(0.022, 0), (0.016, 0.03), (0.004, 0.055), (0, 0.058)], "Messing", 10, rx=pi / 2 + 0.35)
for s in (-1, 1):
    ball(s * 0.040, 0.35, 0.115, 0.010, "Kohle"); ball(s * 0.05, -0.095, 0.045, 0.022, F2, (1, 1.6, 1)); [tube("kr", [(s * 0.05, -0.13, 0.045), (s * (0.03 + 0.02 * q), -0.135, 0.085), (s * (0.03 + 0.02 * q), -0.155, 0.095)], [0.010, 0.008, 0.002], "Messing", 6) for q in range(3)]
    for q in range(8): t = q / 7; tube("fl", [(s * 0.095, 0.14 - 0.012 * q, 0.03 - 0.012 * q), (s * (0.135 - 0.01 * t), 0.02 - 0.012 * q, -0.03 - 0.02 * q), (s * (0.085 - 0.03 * t), -0.10 - 0.018 * q, -0.10 - 0.022 * q)], [0.018, 0.028, 0.004], F if q < 4 else F2, 6)
for q in range(7): a = (q - 3) * 0.16; tube("sf", [(math.sin(a) * 0.05, -0.06, -0.09), (math.sin(a) * 0.12, -0.26, -0.20 - 0.02 * abs(q - 3)), (math.sin(a) * 0.20, -0.52 - 0.05 * (3 - abs(q - 3)), -0.24)], [0.020, 0.026, 0.004], F2 if q % 2 else F, 7)
for q in range(5): a = (q - 2) * 0.28; tube("sc", [(0, 0.385, 0.075), (math.sin(a) * 0.03, 0.43, 0.045), (math.sin(a) * 0.06, 0.455, -0.005)], [0.009, 0.010, 0.002], F2, 5)
prop("Fawkes")
# Teleskop auf Dreibein
for k in range(3): a = k * 2 * pi / 3; tube("db", [(0, 1.05, 0), (math.cos(a) * 0.38, 0, math.sin(a) * 0.38)], [0.022, 0.014], "Holz_Tisch", 8)
o = lathe("tr", (0, 0, 0), [(0.0, -0.55), (0.032, -0.55), (0.036, -0.35), (0.045, -0.34), (0.048, 0.10), (0.06, 0.11), (0.063, 0.55), (0.072, 0.55), (0.072, 0.60), (0.055, 0.60), (0, 0.57)], "Messing", 22); rot(o, x=1.05); o.location = V(0, 1.15, 0); ball(0, 1.08, 0, 0.05, "Messing"); prop("Teleskop")
# ================= Mädchentoilette =================
lat(0, 0, 0, [(0.17, 0), (0.17, 0.03), (0.11, 0.07), (0.085, 0.16), (0.08, 0.40), (0.11, 0.58), (0.20, 0.66), (0, 0.66)], "Porzellan", 26)
bm = bmesh.new(); Rg = []; n = 40
def se(a, w, d, e=3.2): c, s = math.cos(a), math.sin(a); q = (abs(c) ** e + abs(s) ** e) ** (-1 / e); return c * q * w, s * q * d
for (w, d, y) in ((0.20, 0.15, 0.64), (0.40, 0.25, 0.72), (0.46, 0.29, 0.84), (0.47, 0.30, 0.88), (0.44, 0.27, 0.885), (0.37, 0.205, 0.86), (0.32, 0.17, 0.78), (0.08, 0.05, 0.735)): Rg.append([bm.verts.new(V(se(2 * pi * k / n, w, d)[0], y, se(2 * pi * k / n, w, d)[1] + 0.02)) for k in range(n)])
for j in range(7):
    for k in range(n): bm.faces.new((Rg[j][k], Rg[j][(k + 1) % n], Rg[j + 1][(k + 1) % n], Rg[j + 1][k]))
bm.faces.new(Rg[-1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); smooth_by_angle(obj("wb", bm, "Porzellan"), 60); lat(0, 0.735, 0.02, [(0.03, 0), (0.03, 0.006), (0, 0.004)], "Messing", 14); B(0, 0.95, -0.255, 0.86, 0.15, 0.04, "Porzellan", 0.012)
tube("hh", [(0, 0.88, -0.20), (0, 1.03, -0.20), (0, 1.09, -0.15), (0, 1.08, -0.07), (0, 1.04, -0.05)], 0.016, "Messing", 10)
for s in (-1, 1): lat(s * 0.16, 0.885, -0.20, [(0.022, 0), (0.016, 0.02), (0.016, 0.05), (0, 0.055)], "Messing", 12); [tube("hk", [(s * 0.16 - 0.035 * math.cos(a), 0.93, -0.20 - 0.035 * math.sin(a)), (s * 0.16 + 0.035 * math.cos(a), 0.93, -0.20 + 0.035 * math.sin(a))], 0.007, "Messing", 6) for a in (0.4, 0.4 + pi / 2)]
prop("Waschbecken")
def spiegel(W, H):
    A = arch_pts(W, H * 0.72, W * 0.55, 10); prism("sg", (0, 0, 0.015), "z", A, 0.012, "Spiegelglas", uv=True); P = [(x, y, 0.022) for x, y in A]; tube("sr", P, 0.026, "Messing", 8, True); ball(0, max(p[1] for p in P) + 0.02, 0.03, 0.045, "Messing", (1.4, 0.9, 0.5))
spiegel(0.72, 0.98); prop("Spiegel")
def kabine(tuer):
    for k in range(5): B(-0.62 + k * 0.31 - 0.0, 1.10, 0, 0.30, 1.86, 0.035, "Holz_Weiss", 0.006)
    for y in (0.40, 1.75): B(0, y, 0.024, 1.40, 0.10, 0.02, "Holz_Weiss", 0.006)
    ball(0.52, 1.08, 0.045, 0.028, "Messing"); B(0.52, 1.18, 0.024, 0.07, 0.09, 0.012, "Messing", 0.004); [B(-0.68, y, 0.03, 0.10, 0.06, 0.03, "Messing", 0.004) for y in (0.42, 1.76)]
kabine(1); prop("Kabinentuer")
for k in range(6): B(0, 1.05, -0.67 + k * 0.268, 0.035, 2.0, 0.26, "Holz_Weiss", 0.006)
B(0, 2.07, 0, 0.07, 0.06, 1.64, "Holz_Weiss", 0.01); B(0, 0.08, 0, 0.055, 0.16, 1.62, "Holz_Weiss", 0.008); prop("Kabinenwand")
lat(0, 0, 0.10, [(0.14, 0), (0.14, 0.03), (0.10, 0.08), (0.10, 0.18), (0.17, 0.30), (0.20, 0.38), (0.21, 0.40), (0.17, 0.40), (0.13, 0.32), (0, 0.24)], "Porzellan", 28); o = lat(0, 0.405, 0.10, [(0.12, 0), (0.22, 0), (0.225, 0.012), (0.215, 0.025), (0.13, 0.025), (0.12, 0.012), (0.12, 0)], "Holz_Tisch", 28); BR(0, 0.60, -0.16, 0.40, 0.42, 0.022, "Holz_Tisch", 0.05, rx=-0.12); B(0, 1.62, -0.24, 0.44, 0.30, 0.20, "Porzellan", 0.03); B(0, 1.79, -0.24, 0.47, 0.04, 0.23, "Porzellan", 0.012); tube("sr", [(0, 1.48, -0.24), (0, 0.42, -0.24), (0, 0.33, -0.12)], 0.022, "Messing", 10); kette([(0.18, 1.50, -0.14), (0.18, 0.98, -0.14)], 0.010, 0.003, "Messing", 0.028); lat(0.18, 0.88, -0.14, [(0, 0), (0.018, 0.02), (0.014, 0.08), (0, 0.10)], "Holz_Tisch", 10); prop("Toilette")
# Türblatt der Mädchentoilette (Angel bei z = 0, erstreckt sich nach −z, 1,9 × 2,85)
for k in range(6): B(0, 1.45, -0.16 - k * 0.316, 0.06, 2.84, 0.312, "Holz_Tuer", 0.008)
for y in (0.35, 1.45, 2.55):
    for s in (-1, 1): B(s * 0.036, y, -0.92, 0.014, 0.10, 1.74, "Eisen", 0.005); [ball(s * 0.044, y, -0.16 - k * 0.316, 0.018, "Eisen", (0.6, 1, 1)) for k in range(6)]
for s in (-1, 1): ring((s * 0.07, 1.40, -1.70), 0.06, 0.010, "Messing", "x", 18, 7); B(s * 0.04, 1.46, -1.70, 0.014, 0.18, 0.09, "Eisen", 0.004)
prop("Tuerblatt_Klo")
# ================= Schlafsaal =================
def bett():
    W, L_ = 1.15, 2.05
    for sx in (-1, 1):
        for sz in (-1, 1): lat(sx * W / 2, 0, sz * L_ / 2, [(0.05, 0), (0.06, 0.04), (0.06, 0.42), (0.035, 0.47), (0.05, 0.56), (0.055, 0.75), (0.032, 0.95), (0.045, 1.02), (0.036, 1.10), (0.036, 1.90), (0.055, 1.96), (0.055, 2.04), (0, 2.04)], "Holz_Tisch", 14)
        B(sx * W / 2, 0.32, 0, 0.05, 0.20, L_ - 0.1, "Holz_Tisch", 0.01)
    B(0, 0.70, -L_ / 2, W - 0.06, 0.80, 0.05, "Holz_Tisch", 0.012); B(0, 0.42, L_ / 2, W - 0.06, 0.36, 0.05, "Holz_Tisch", 0.012); prism("kb", (0, 1.10, -L_ / 2), "z", [(-W / 2 + 0.04, 0), (W / 2 - 0.04, 0), (W / 2 - 0.1, 0.06), (0.15, 0.13), (0, 0.20), (-0.15, 0.13), (-W / 2 + 0.1, 0.06)], 0.05, "Holz_Tisch")
    for sx in (-1, 1): B(sx * W / 2, 2.0, 0, 0.09, 0.10, L_, "Holz_Tisch", 0.014)
    for sz in (-1, 1): B(0, 2.0, sz * L_ / 2, W, 0.10, 0.09, "Holz_Tisch", 0.014)
    B(0, 2.06, 0, W + 0.08, 0.03, L_ + 0.08, "Stoff_Haus", 0.006); kissen(0, 0.46, 0, W - 0.08, 0.20, L_ - 0.10, "Laken"); kissen(0, 0.60, -0.76, 0.72, 0.17, 0.38, "Laken")
    bm = bmesh.new(); nx, nz = 26, 30; G = []      # Bettdecke mit Falten und Überhang
    for j in range(nz + 1):
        row = []; z = -0.42 + 1.42 * j / nz
        for i in range(nx + 1):
            u = (i / nx - 0.5) * 2; x = u * (W / 2 + 0.03); e = max(0, abs(u) - 0.86) / 0.14; y = 0.585 - 0.26 * e ** 1.2 + 0.018 * noise.noise(Vector((x * 5, z * 4, 2))) + 0.012 * math.sin(z * 9 + x * 4); row.append(bm.verts.new(V(min(1, abs(x) / (W / 2 + 0.01)) * (W / 2 + 0.01) * (1 if x > 0 else -1) if e > 0 else x, y, z)))
        G.append(row)
    for j in range(nz):
        for i in range(nx): bm.faces.new((G[j][i], G[j + 1][i], G[j + 1][i + 1], G[j][i + 1]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("bd", bm, "Stoff_Haus"); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.03; bake(o); smooth_by_angle(o, 80); BR(0, 0.605, -0.44, W - 0.02, 0.035, 0.18, "Laken", 0.016)
    for sx in (-1, 1):      # gerafft: Vorhänge an den Kopfpfosten
        for sz, w in ((-1, 0.34), (1, 0.20)):
            bm = bmesh.new(); A = []
            for j in range(21):
                y = 1.96 - 1.76 * j / 20; t = 1 - 0.55 * math.exp(-((y - 1.0) / 0.22) ** 2); A.append([bm.verts.new(V(sx * (W / 2 + 0.012 + 0.028 * math.sin(i * 1.55 + sz)), y, sz * (L_ / 2 - 0.02) - sz * (i / 16) * w * t)) for i in range(17)])
            for j in range(20):
                for i in range(16): bm.faces.new((A[j][i], A[j + 1][i], A[j + 1][i + 1], A[j][i + 1]))
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("vh", bm, "Stoff_Haus"); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.012; bake(o); smooth_by_angle(o, 70); ring((sx * (W / 2 + 0.012), 1.0, sz * (L_ / 2 - 0.02) - sz * w * 0.24), 0.075, 0.012, "Messing", "y", 18, 7)
bett(); prop("Himmelbett")
B(0, 0.30, 0, 0.44, 0.54, 0.38, "Holz_Tisch", 0.012); B(0, 0.60, 0, 0.50, 0.035, 0.43, "Holz_Tisch", 0.012); B(0, 0.45, 0.195, 0.36, 0.14, 0.02, "Holz_Dunkel", 0.006); ball(0, 0.45, 0.215, 0.018, "Messing"); B(0, 0.20, 0.195, 0.36, 0.26, 0.02, "Holz_Dunkel", 0.006); ball(0.13, 0.24, 0.215, 0.016, "Messing"); prop("Nachttisch")
# Kanonenofen in der Mitte des Schlafsaals
lat(0, 0, 0, [(0.30, 0), (0.30, 0.03), (0, 0.03)], "Gusseisen_Schwarz", 24); lat(0, 0.12, 0, [(0.20, 0), (0.27, 0.03), (0.27, 0.10), (0.24, 0.13), (0.24, 0.55), (0.27, 0.58), (0.27, 0.65), (0.20, 0.72), (0.10, 0.76), (0.085, 0.80), (0, 0.80)], "Gusseisen_Schwarz", 28); tube("rohr", [(0, 0.90, 0), (0, 3.7, 0)], 0.075, "Gusseisen_Schwarz", 16); B(0, 0.42, 0.24, 0.24, 0.22, 0.03, "Gusseisen_Schwarz", 0.01); B(0, 0.42, 0.257, 0.17, 0.14, 0.006, "Glut", 0.0); [B(0, 0.36 + 0.04 * k, 0.262, 0.18, 0.012, 0.008, "Gusseisen_Schwarz", 0) for k in range(4)]
for k in range(3): a = k * 2 * pi / 3 + pi / 6; tube("of", [(math.cos(a) * 0.20, 0.16, math.sin(a) * 0.20), (math.cos(a) * 0.27, 0.03, math.sin(a) * 0.27)], 0.026, "Gusseisen_Schwarz", 8)
prop("Ofen")
# ================= Kamin (Rückwand z = 0, 1,4 × 1,45 × 0,7) =================
for sx in (-1, 1): B(sx * 0.58, 0.55, 0.33, 0.26, 1.10, 0.62, "Stein_Trim", 0.02); B(sx * 0.58, 0.07, 0.35, 0.32, 0.14, 0.68, "Stein_Trim", 0.02)
B(0, 1.18, 0.33, 1.42, 0.24, 0.64, "Stein_Trim", 0.02); B(0, 1.34, 0.35, 1.56, 0.08, 0.74, "Stein_Trim", 0.02); B(0, 0.55, 0.05, 0.92, 1.06, 0.06, "Russ", 0); B(0, 0.03, 0.40, 0.92, 0.06, 0.76, "Stein_Grau", 0.01); prism("kb", (0, 0.86, 0.60), "z", [(-0.45, 0.24), (-0.45, 0.0), (-0.3, 0.09), (0, 0.13), (0.3, 0.09), (0.45, 0.0), (0.45, 0.24)], 0.08, "Stein_Trim")
for k in range(4): BR(R(-0.12, 0.12), 0.12 + 0.05 * (k // 2), 0.28 + 0.09 * (k % 2), 0.5, 0.08, 0.08, "Kohle", 0.03, ry=R(-0.5, 0.5))
for k in range(30): ball(R(-0.28, 0.28), 0.08 + R(0, 0.05), 0.32 + R(-0.14, 0.14), R(0.018, 0.036), "Glut" if k % 3 else "Kohle", (1, 0.8, 1), 0.5, 1)
for sx in (-1, 1): tube("fb", [(sx * 0.33, 0.0, 0.56), (sx * 0.33, 0.24, 0.56), (sx * 0.33, 0.30, 0.56)], [0.016, 0.014, 0.02], "Messing", 8); ball(sx * 0.33, 0.33, 0.56, 0.026, "Messing"); B(sx * 0.33, 0.06, 0.36, 0.022, 0.03, 0.4, "Eisen", 0.004)
prop("Kamin")
# ================= Filchs Einrichtung =================
def polster(x, y, z, w, h, d, m): o = B(x, y, z, w, h, d, m, 0.06); return o
B(0, 0.24, 0.02, 0.84, 0.22, 0.74, "Stoff_Sessel", 0.05); kissen(0, 0.42, 0.06, 0.66, 0.17, 0.66, "Stoff_Sessel"); BR(0, 0.86, -0.30, 0.72, 0.92, 0.18, "Stoff_Sessel", 0.07, rx=-0.12)
for sx in (-1, 1):
    B(sx * 0.40, 0.46, 0.04, 0.17, 0.42, 0.70, "Stoff_Sessel", 0.07); o = cylx("ar", (sx * 0.42, 0.67, 0.05), 0.085, 0.70, "Stoff_Sessel", "z", 18, 0.02); BR(sx * 0.38, 1.02, -0.18, 0.11, 0.48, 0.34, "Stoff_Sessel", 0.05, rx=-0.10); ball(sx * 0.42, 0.67, 0.405, 0.045, "Messing", (1, 1, 0.3))
    for z in (-0.28, 0.33): lat(sx * 0.35, 0, z, [(0.025, 0), (0.035, 0.03), (0.02, 0.07), (0.04, 0.14), (0, 0.14)], "Holz_Tisch", 12)
for r in range(3):
    for k in range(3 + r % 2): x = (k - (2 + r % 2) / 2) * 0.19; y = 0.76 + r * 0.17; ball(x, y, -0.195 - (y - 0.86) * 0.12, 0.014, "Messing", (1, 1, 0.5))
kissen(0, 0.55, 0.10, 0.44, 0.11, 0.38, "Kissen_Rosa"); prop("Ohrensessel")
# Kronleuchter (Ursprung = Deckenhaken, 0,75 m hoch): Dochte bei y −0,42
lat(0, -0.04, 0, [(0.08, 0), (0.08, 0.04), (0, 0.04)], "Messing", 18); kette([(0, -0.04, 0), (0, -0.30, 0)], 0.02, 0.005, "Messing", 0.05); lat(0, -0.75, 0, [(0, 0), (0.02, 0.02), (0.045, 0.06), (0.02, 0.10), (0.03, 0.14), (0.075, 0.20), (0.03, 0.27), (0.02, 0.36), (0.035, 0.40), (0.015, 0.45), (0, 0.46)], "Messing", 20)
for k in range(6):
    a = 2 * pi * k / 6; P = lambda r, y: (math.cos(a) * r, y, math.sin(a) * r); tube("ka", [P(0.05, -0.54), P(0.16, -0.66), P(0.30, -0.68), P(0.38, -0.62), P(0.40, -0.60)], 0.011, "Messing", 9); lat(math.cos(a) * 0.40, -0.61, math.sin(a) * 0.40, [(0.014, 0), (0.05, 0.012), (0.052, 0.02), (0.018, 0.02), (0.018, 0.045), (0, 0.045)], "Messing", 16); kerze(math.cos(a) * 0.40, -0.575, math.sin(a) * 0.40, 0.14, 0.013)
prop("Kronleuchter")
# Pritsche 0,8 × 2,1 (Kopfende −z)
for sx in (-1, 1):
    B(sx * 0.37, 0.36, 0, 0.06, 0.10, 2.06, "Holz", 0.01)
    for z in (-0.98, 0.98): B(sx * 0.37, 0.28 if z > 0 else 0.42, z, 0.07, 0.56 if z > 0 else 0.84, 0.07, "Holz", 0.01)
for k in range(9): B(0, 0.375, -0.9 + k * 0.225, 0.70, 0.02, 0.10, "Holz_Kiste", 0.004)
B(0, 0.66, -0.98, 0.70, 0.26, 0.03, "Holz", 0.01); kissen(0, 0.46, 0, 0.74, 0.17, 1.98, "Stoff_Sack"); kissen(0, 0.57, -0.74, 0.60, 0.14, 0.36, "Laken")
bm = bmesh.new(); G = []
for j in range(29):
    row = []; z = -0.42 + 1.44 * j / 28
    for i in range(21): u = (i / 20 - 0.5) * 2; e = max(0, abs(u) - 0.8) / 0.2; row.append(bm.verts.new(V(u * 0.40 if e == 0 else math.copysign(0.32 + 0.09 * min(1, e * 1.6), u), 0.555 - 0.24 * e ** 1.3 + 0.022 * noise.noise(Vector((u * 2.4, z * 4, 3))) + 0.012 * math.sin(z * 11 + u * 3), z)))
    G.append(row)
for j in range(28):
    for i in range(20): bm.faces.new((G[j][i], G[j + 1][i], G[j + 1][i + 1], G[j][i + 1]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("dk", bm, "Decke_Flicken"); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.022; bake(o); smooth_by_angle(o, 80); prop("Pritsche")
# Pinnwand 1,3 × 0,9 mit Zetteln
B(0, 0, 0.02, 1.24, 0.84, 0.03, "Kork", 0); [B(x, y, 0.03, w, h, 0.05, "Holz", 0.008) for x, y, w, h in ((0, 0.43, 1.32, 0.06), (0, -0.43, 1.32, 0.06), (-0.63, 0, 0.06, 0.82), (0.63, 0, 0.06, 0.82))]; prop("Pinnwand")
def zettel(k):
    bm = bmesh.new(); G = [[bm.verts.new(V(-0.11 + 0.22 * i / 6, -0.28 + 0.28 * j / 7, 0.004 + 0.022 * (1 - j / 7) ** 2 * (0.4 + abs(i / 6 - 0.5 * (k % 3))))) for i in range(7)] for j in range(8)]
    for j in range(7):
        for i in range(6): bm.faces.new((G[j][i], G[j][i + 1], G[j + 1][i + 1], G[j + 1][i]))
    o = obj("ze", bm, "Papier"); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.0015; bake(o)
    for q in range(7): B(R(-0.012, 0.012), -0.045 - q * 0.026, 0.009 + 0.012 * ((q + 1.5) / 9) ** 2, 0.15 + R(-0.04, 0.01), 0.005, 0.001, "Tinte", 0)
    ball(0, -0.02, 0.012, 0.011, "Spielzeug_Rot"); prop("Zettel_%d" % k)
for k in range(3): zettel(k)
export(OUT)
