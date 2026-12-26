# Requisiten für alle Räume → assets/env/moebel.glb. Ursprung jeweils unten Mitte, Vorderseite +z.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "moebel.glb")
random.seed(9)
B = lambda x, y, z, w, h, d, m, b=0.01: box("b", (x, y, z), (w, h, d), m, b)
def lz(c, prof, mat, s=1, seg=18): o = lathe("l", (0, 0, 0), prof, mat, seg); rot(o, x=math.pi / 2 * s); o.location = V(*c); return o
def lx(c, prof, mat, s=1, seg=18): o = lathe("l", (0, 0, 0), prof, mat, seg); rot(o, z=-math.pi / 2 * s); o.location = V(*c); return o
def nail(x, y, z, ax="z", s=1, r=0.012, m="Messing"): (lz if ax == "z" else lx)((x, y, z), [(r, 0), (r * 0.8, r * 0.5), (0, r * 0.7)], m, s, 8)
# ---------------- Gepäck ----------------
def truhe(name, W, H, D, body, slats=True):
    hl = H * 0.68
    B(0, hl / 2 + 0.01, 0, W, hl - 0.02, D, body, 0.03); B(0, hl + (H - hl) / 2, 0, W, H - hl - 0.008, D, body, 0.035); B(0, hl, 0, W - 0.03, 0.03, D - 0.03, "Eisen", 0)
    for y, h in ((hl - 0.03, 0.035), (hl + 0.03, 0.035), (0.03, 0.05)): B(0, y, 0, W + 0.012, h, D + 0.012, "Leder_Dunkel", 0.006)
    if slats:
        for x in (-W * 0.28, W * 0.28):
            B(x, H + 0.012, 0, 0.075, 0.025, D + 0.02, "Holz", 0.007)
            for s in (-1, 1): B(x, H / 2 + 0.01, s * (D / 2 + 0.012), 0.075, H, 0.025, "Holz", 0.007)
    for sx in (-1, 1):
        for sz in (-1, 1):
            for y in (0.045, H - 0.045):
                B(sx * (W / 2 - 0.035), y, sz * (D / 2 - 0.035), 0.09, 0.105, 0.09, "Messing", 0.02)
        lx((sx * W / 2, H * 0.45, 0), [(0.035, 0), (0.035, 0.012), (0, 0.012)], "Messing", sx) if False else None
        for z in (-0.09, 0.09): B(sx * (W / 2 + 0.01), H * 0.42, z, 0.025, 0.05, 0.04, "Messing", 0.006)
        tube("g", [(sx * (W / 2 + 0.02), H * 0.42, -0.09), (sx * (W / 2 + 0.035), H * 0.36, -0.05), (sx * (W / 2 + 0.035), H * 0.36, 0.05), (sx * (W / 2 + 0.02), H * 0.42, 0.09)], 0.013, "Leder_Dunkel", 8)
    B(0, hl + 0.0, D / 2 + 0.014, 0.11, 0.13, 0.02, "Messing", 0.008); B(0, hl - 0.03, D / 2 + 0.026, 0.02, 0.035, 0.008, "Eisen", 0.002)
    for x in (-W * 0.42, W * 0.42): B(x, hl, D / 2 + 0.014, 0.05, 0.1, 0.018, "Messing", 0.005)
    prop(name)
truhe("Truhe", 1.0, 0.6, 0.55, "Leder"); truhe("Truhe_B", 1.0, 0.6, 0.55, "Stoff_Koffer", False)
def koffer(name, W, H, D, body):
    B(0, H / 2, 0, W, H, D, body, 0.035)
    for z in (-D * 0.18, D * 0.18): B(0, H / 2, z, W + 0.006, H + 0.006, 0.012, "Leder_Dunkel", 0.003)
    for x in (-W * 0.3, W * 0.3): B(x, H / 2, 0, 0.05, H + 0.02, D + 0.02, "Leder_Dunkel", 0.012); B(x, H * 0.72, D / 2 + 0.014, 0.07, 0.055, 0.012, "Messing", 0.006)
    for sx in (-1, 1):
        for sz in (-1, 1):
            for y in (0.03, H - 0.03): B(sx * (W / 2 - 0.03), y, sz * (D / 2 - 0.025), 0.075, 0.075, 0.066, "Leder_Dunkel", 0.02)
    tube("g", [(-0.11, H, 0), (-0.09, H + 0.045, 0), (0.09, H + 0.045, 0), (0.11, H, 0)], 0.014, "Leder_Dunkel", 8)
    for x in (-0.11, 0.11): B(x, H + 0.008, 0, 0.04, 0.02, 0.03, "Messing", 0.004)
    prop(name)
koffer("Koffer", 0.8, 0.5, 0.24, "Leder"); koffer("Koffer_B", 0.62, 0.42, 0.2, "Stoff_Koffer")
# Kiste: Bretter mit Rahmenleisten, Eisenwinkel, Seilgriffe (kein X)
def kiste(name, n):
    B(0, 0.5, 0, 0.94, 0.94, 0.94, "Holz_Kiste", 0.0)
    for s in (-1, 1):
        for k in range(n):
            y = (k + 0.5) / n; j = random.uniform(-0.004, 0.004)
            B(0, y, s * (0.478 + j), 0.985, 1 / n - 0.012, 0.03, "Holz_Kiste", 0.005); B(s * (0.478 + j), y, 0, 0.03, 1 / n - 0.012, 0.985, "Holz_Kiste", 0.005); B(-0.5 + (k + 0.5) / n, 0.5 + s * 0.485, 0, 1 / n - 0.012, 0.028, 0.985, "Holz_Kiste", 0.005)
        for x in (-0.44, 0.44): B(x, 0.5, s * 0.502, 0.11, 0.99, 0.03, "Holz", 0.006); B(s * 0.502, 0.5, x, 0.03, 0.99, 0.11, "Holz", 0.006)
        for x in (-0.44, 0.44):
            for y in (0.1, 0.32, 0.68, 0.9): nail(x, y, s * 0.517, "z", s, 0.011, "Eisen")
        for x in (-0.47, 0.47):
            for y in (0.035, 0.965): B(x, y, s * 0.5, 0.07, 0.075, 0.045, "Eisen", 0.006)
    prop(name)
kiste("Kiste", 5)
# Fass
P = [(0.24, 0.0), (0.285, 0.2), (0.305, 0.45), (0.285, 0.7), (0.24, 0.9)]
def fassr(y): return 0.24 + 0.065 * (1 - ((y - 0.45) / 0.45) ** 2)
for k in range(16):
    a0, a1 = 2 * math.pi * k / 16 + 0.012, 2 * math.pi * (k + 1) / 16 - 0.012; bm = bmesh.new(); R = []
    for i in range(9):
        y = 0.9 * i / 8; r = fassr(y) + random.uniform(-0.0015, 0.0015); R.append([bm.verts.new(V(math.cos(a) * q, y, math.sin(a) * q)) for a, q in ((a0, r), ((a0 + a1) / 2, r * 1.004), (a1, r), (a1, r - 0.025), (a0, r - 0.025))])
    for i in range(8):
        for j in range(5): bm.faces.new((R[i][j], R[i][(j + 1) % 5], R[i + 1][(j + 1) % 5], R[i + 1][j]))
    bm.faces.new(R[0]); bm.faces.new(R[-1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); obj("d", bm, "Holz_Fass")
for y in (0.06, 0.2, 0.68, 0.82): lathe("r", (0, y, 0), [(fassr(y) - 0.004, 0), (fassr(y) + 0.006, 0.002), (fassr(y + 0.04) + 0.006, 0.04), (fassr(y + 0.04) - 0.004, 0.042)], "Eisen", 32)
for y in (0.03, 0.855): cyl("dk", (0, y, 0), 0.235, 0.02, "Holz_Fass", 32)
prop("Fass")
# ---------------- Bahnsteig ----------------
for k in range(5): B(0, 0.45, -0.16 + 0.095 * k, 1.8, 0.035, 0.08, "Holz", 0.01)
for k in range(4): B(0, 0.6 + 0.11 * k, -0.235 - 0.02 * k, 1.8, 0.085, 0.03, "Holz", 0.01)
for sx in (-0.8, 0.8):
    tube("s", [(sx, 0.0, 0.24), (sx, 0.12, 0.2), (sx, 0.3, 0.1), (sx, 0.42, 0.18), (sx, 0.43, 0.26)], 0.022, "Gusseisen", 10); tube("s", [(sx, 0.0, -0.3), (sx, 0.18, -0.2), (sx, 0.43, -0.2), (sx, 0.98, -0.31)], 0.022, "Gusseisen", 10); tube("s", [(sx, 0.41, -0.2), (sx, 0.41, 0.24)], 0.02, "Gusseisen", 8)
    tube("s", [(sx, 0.6, -0.24), (sx, 0.68, -0.05), (sx, 0.67, 0.14), (sx, 0.6, 0.24), (sx, 0.53, 0.22), (sx, 0.53, 0.15), (sx, 0.57, 0.14)], 0.02, "Gusseisen", 10); tube("s", [(sx, 0.42, 0.18), (sx, 0.53, 0.22)], 0.018, "Gusseisen", 8)
    tube("s", [(sx + 0.0, 0.2 + 0.09 * math.sin(a), -0.03 + 0.09 * math.cos(a)) for a in [2 * math.pi * i / 14 for i in range(14)]], 0.013, "Gusseisen", 8, True)
prop("Bank_Gleis")
# Säule 5,65 m mit Kannelierung, Kapitell und Rankenkonsolen zu beiden Seiten (x)
lathe("s", (0, 0, 0), [(0.24, 0), (0.24, 0.1), (0.2, 0.14), (0.21, 0.4), (0.18, 0.44), (0.17, 0.95), (0.19, 0.98), (0.19, 1.04), (0.13, 1.1), (0.12, 1.14)], "Gusseisen", 8)
sh = lathe("s", (0, 1.1, 0), [(0.115, 0), (0.1, 3.3)], "Gusseisen", 32)
for v in sh.data.vertices:
    k = math.atan2(v.co.y, v.co.x); f = 1 - 0.07 * (0.5 + 0.5 * math.cos(k * 16)); v.co.x *= f; v.co.y *= f
lathe("s", (0, 4.4, 0), [(0.11, 0), (0.14, 0.03), (0.14, 0.08), (0.1, 0.11), (0.1, 0.4), (0.13, 0.44), (0.19, 0.56), (0.21, 0.6), (0.21, 0.66), (0.12, 0.7), (0.12, 1.25)], "Gusseisen", 24)
for k in range(8): a = k * math.pi / 4; tube("bl", [(math.cos(a) * 0.1, 4.85, math.sin(a) * 0.1), (math.cos(a) * 0.15, 4.97, math.sin(a) * 0.15), (math.cos(a) * 0.23, 5.02, math.sin(a) * 0.23), (math.cos(a) * 0.23, 4.97, math.sin(a) * 0.23)], [0.03, 0.03, 0.02, 0.01], "Gusseisen", 8)
B(0, 5.6, 0, 0.5, 0.1, 0.4, "Gusseisen", 0.02)
def konsole(sx, L=1.5, H=1.15, y1=5.55, x0=0.1):
    arc = [(sx * (x0 + (L) * (1 - math.cos(t))), y1 - H + H * math.sin(t), 0) for t in [math.pi / 2 * i / 12 for i in range(13)]]
    tube("ko", arc, 0.03, "Gusseisen", 8); tube("ko", [(sx * x0, y1, 0), (sx * (x0 + L), y1, 0)], 0.028, "Gusseisen", 8)
    for (cx, cy, r) in ((0.27, 0.27, 0.23), (0.66, 0.17, 0.13), (0.93, 0.105, 0.075), (0.2, 0.66, 0.12)):
        tube("ri", [(sx * (x0 + cx) + math.cos(a) * r, y1 - cy + math.sin(a) * r, 0) for a in [2 * math.pi * i / 24 for i in range(24)]], 0.016, "Gusseisen", 6, True); tube("ri", [(sx * (x0 + cx) + math.cos(a) * r * 0.5, y1 - cy + math.sin(a) * r * 0.5, 0) for a in [2 * math.pi * i / 16 for i in range(16)]], 0.012, "Gusseisen", 6, True)
konsole(1)
prop("Saeule")
# Gaslaterne am Arm (Ursprung = Säulenachse, Arm nach +z)
tube("a", [(0, 0, 0.1), (0, 0.16, 0.2), (0, 0.2, 0.34), (0, 0.13, 0.42)], 0.016, "Gusseisen", 8)
def laterne(y0, z, s=1.0):
    lathe("l", (0, y0 - 0.36 * s, z), [(0.0, 0), (0.03 * s, 0.01), (0.075 * s, 0.05 * s), (0.08 * s, 0.06 * s)], "Gusseisen", 6); lathe("l", (0, y0 - 0.3 * s, z), [(0.075 * s, 0), (0.115 * s, 0.24 * s)], "Lampe", 6)
    for k in range(6): a = 2 * math.pi * k / 6; tube("r", [(math.cos(a) * 0.077 * s, y0 - 0.3 * s, z + math.sin(a) * 0.077 * s), (math.cos(a) * 0.118 * s, y0 - 0.06 * s, z + math.sin(a) * 0.118 * s)], 0.007 * s, "Gusseisen", 6)
    lathe("l", (0, y0 - 0.06 * s, z), [(0.14 * s, 0), (0.14 * s, 0.015 * s), (0.06 * s, 0.09 * s), (0.05 * s, 0.13 * s), (0.02 * s, 0.15 * s), (0.025 * s, 0.17 * s), (0, 0.19 * s)], "Gusseisen", 6)
laterne(0.0, 0.42)
prop("Laterne_Arm")
# Hängelampe Halle (Emailleschirm), Ursprung = Decke, Pendel 2,6
cyl("k", (0, -2.5, 0), 0.012, 2.5, "Eisen", 8); lathe("s", (0, -2.95, 0), [(0.55, 0), (0.56, 0.015), (0.42, 0.2), (0.16, 0.33), (0.1, 0.36), (0.09, 0.47), (0.0, 0.48), (0.0, 0.44), (0.07, 0.42), (0.08, 0.34), (0.4, 0.18), (0.53, 0.0), (0.55, 0)], "Emaille", 32); lathe("b", (0, -2.96, 0), [(0, 0), (0.09, 0.03), (0.12, 0.1), (0.08, 0.2), (0, 0.24)], "Lampe", 16)
prop("Haengelampe")
# Bahnhofsuhr (Wand, Ursprung = Mitte, Vorderseite +z)
lz((0, 0, 0), [(1.02, 0), (1.05, 0.03), (1.05, 0.13), (0.98, 0.17), (0.92, 0.17), (0.9, 0.11), (0.0, 0.11)], "Messing", 1, 48); lz((0, 0, 0.112), [(0.9, 0), (0, 0.001)], "Emaille", 1, 48)
for k in range(60): a = k * math.pi / 30; L = 0.12 if k % 5 == 0 else 0.05; b = B(0, 0.0, 0, 0.035 if k % 5 == 0 else 0.012, L, 0.004, "Lack_Schwarz", 0); b.data.transform(Matrix.Translation((0, 0, 0.82 - L / 2))); rot(b, z=a); b.location = V(0, 0, 0.116)
for a, L, w in ((math.radians(-28), 0.5, 0.05), (math.radians(0), 0.74, 0.035)):
    b = B(0, 0, 0, w, L, 0.01, "Lack_Schwarz", 0.004); b.data.transform(Matrix.Translation((0, 0, L / 2 - 0.08))); rot(b, z=a); b.location = V(0, 0, 0.13)
lz((0, 0, 0.12), [(0.045, 0), (0.045, 0.02), (0, 0.03)], "Messing", 1, 16)
prop("Uhr")
# Trolley (Gepäckwagen in der Halle)
for x in (-0.33, 0.33):
    tube("t", [(x, 0.3, 0.55), (x, 0.3, -0.5), (x, 0.42, -0.58), (x, 1.32, -0.7)], 0.017, "Stahl", 10)
    for z in (-0.4, 0.42): lx((x * 1.06, 0.13, z), [(0.13, -0.025), (0.13, 0.025), (0.09, 0.03), (0.04, 0.02), (0.04, 0.035), (0, 0.035)], "Gummi", 1 if x > 0 else -1, 24); B(x, 0.22, z, 0.05, 0.16, 0.03, "Stahl", 0.005)
for z in [-0.5 + 0.105 * k for k in range(11)]: tube("t", [(-0.33, 0.3, z), (0.33, 0.3, z)], 0.009, "Stahl", 6)
for y in (0.55, 0.8, 1.05, 1.32): zz = -0.58 - 0.12 * (y - 0.42) / 0.9; tube("t", [(-0.33, y, zz), (0.33, y, zz)], 0.014 if y < 1.3 else 0.02, "Stahl", 8)
prop("Trolley")
# hölzerner Gepäckkarren (1,0 × 1,8; Ursprung Mitte unten)
for k in range(6): B(-0.42 + 0.168 * k, 0.38, 0, 0.155, 0.045, 1.8, "Holz_Kiste", 0.007)
for z in (-0.75, 0, 0.75): B(0, 0.33, z, 0.98, 0.06, 0.08, "Holz", 0.008)
for x in (-0.46, 0.46): B(x, 0.32, 0, 0.06, 0.09, 1.84, "Holz", 0.01); tube("g", [(x, 0.34, -0.86), (x, 1.05, -0.9), (x, 1.2, -0.96)], 0.022, "Gusseisen", 8)
for k in range(4): B(-0.33 + 0.22 * k, 0.74, -0.88, 0.05, 0.72, 0.03, "Holz", 0.007)
tube("g", [(-0.46, 1.2, -0.96), (0.46, 1.2, -0.96)], 0.025, "Holz", 10); B(0, 1.08, -0.89, 0.95, 0.06, 0.035, "Holz", 0.008)
for z in (-0.62, 0.62):
    tube("a", [(-0.5, 0.17, z), (0.5, 0.17, z)], 0.02, "Gusseisen", 8)
    for sx in (-1, 1):
        lx((sx * 0.46, 0.17, z), [(0.14, -0.03), (0.17, -0.03), (0.17, 0.03), (0.14, 0.03), (0.14, -0.03)], "Gusseisen", sx, 26); lx((sx * 0.46, 0.17, z), [(0.04, -0.035), (0.045, 0.03), (0.025, 0.045), (0, 0.045)], "Gusseisen", sx, 14); B(sx * 0.4, 0.25, z, 0.05, 0.14, 0.09, "Gusseisen", 0.01)
        for k in range(6): a = k * math.pi / 3; tube("sp", [(sx * 0.46, 0.17 + math.sin(a) * 0.03, z + math.cos(a) * 0.03), (sx * 0.46, 0.17 + math.sin(a) * 0.15, z + math.cos(a) * 0.15)], 0.011, "Gusseisen", 6)
prop("Karren")
# Dachbinder über dem Bahnsteig: 8,8 m Gitterträger (Ursprung = linkes Ende, läuft nach +x)
for y in (0.0, 0.42): B(4.4, y, 0, 8.8, 0.05, 0.14, "Gusseisen", 0.008)
n = 14
for k in range(n):
    x0, x1 = 8.8 * k / n, 8.8 * (k + 1) / n; a, b = ((x0, 0.0), (x1, 0.42)) if k % 2 == 0 else ((x0, 0.42), (x1, 0.0)); tube("d", [(a[0], a[1], 0), (b[0], b[1], 0)], 0.02, "Gusseisen", 6)
for k in range(0, n + 1, 2): lz((8.8 * k / n, 0.02, 0.05), [(0.05, 0), (0.04, 0.02), (0, 0.025)], "Gusseisen", 1, 12)
prop("Binder")
# Zierblende am Dachrand: 1 m, typische Holzspitzen (Ursprung oben, hängt nach unten, läuft entlang z)
for k in range(8):
    z = -0.5 + (k + 0.5) / 8; o = prism("v", (0, -0.62, z), "x", [(-0.057, 0.09), (-0.025, 0.03), (0, 0.0), (0.025, 0.03), (0.057, 0.09), (0.057, 0.62), (-0.057, 0.62)], 0.025, "Holz_Weiss"); subtract(o, [prism("cut", (0, -0.5, z), "x", [(math.cos(a) * 0.022, math.sin(a) * 0.022) for a in [2 * math.pi * i / 10 for i in range(10)]], 0.1, None, CUT)])
B(0.015, -0.05, 0, 0.06, 0.1, 1.0, "Holz_Weiss", 0.008); B(0.015, -0.4, 0, 0.045, 0.04, 1.0, "Holz_Weiss", 0.006)
prop("Blende")
# ---------------- Bahnhofsarchitektur ----------------
def rarch(w, h, n=18):
    r = w / 2; s = h - r
    return [(-r, 0), (-r, s)] + [(-r * math.cos(math.pi * i / n), s + r * math.sin(math.pi * i / n)) for i in range(1, n)] + [(r, s), (r, 0)]
# großes Rundbogenfenster 2,6 × 4,0 (Ursprung unten Mitte, Vorderseite +z, sitzt auf der Wand auf)
W, H = 2.6, 4.0; r = W / 2; s0 = H - r
prism("g", (0, 0, 0.03), "z", rarch(W, H), 0.02, "Glas_Tag", uv=True)
for x in (-0.65, 0, 0.65): B(x, (s0 + math.sqrt(max(0, r * r - x * x))) / 2, 0.05, 0.05, s0 + math.sqrt(max(0, r * r - x * x)), 0.05, "Gusseisen", 0.008)
for y in (0.9, 1.8, 2.7): B(0, y, 0.05, W, 0.05, 0.05, "Gusseisen", 0.008)
tube("b", [(math.cos(a) * 0.65, 2.7 + math.sin(a) * 0.65, 0.05) for a in [math.pi * i / 16 for i in range(17)]], 0.025, "Gusseisen", 6)
for i in range(15):
    a0, a1 = math.pi * i / 15 + 0.01, math.pi * (i + 1) / 15 - 0.01; R1 = r + (0.5 if i == 7 else 0.34); q = [(math.cos(a) * R, s0 + math.sin(a) * R) for a, R in ((a0, r), (a0, R1), ((a0 + a1) / 2, R1), (a1, R1), (a1, r), ((a0 + a1) / 2, r))]
    bevel(prism("v", (0, 0, 0.08), "z", q, 0.22 if i == 7 else 0.16, "Stein" if i in (0, 7, 14) else "Ziegel_Hell"), 0.012, 1)
for sx in (-1, 1):
    for k in range(5): B(sx * (r + (0.17 if k % 2 else 0.22)), s0 * (k + 0.5) / 5, 0.08, 0.34 if k % 2 else 0.44, s0 / 5 - 0.015, 0.16, "Stein" if k % 2 == 0 else "Ziegel_Hell", 0.012)
B(0, -0.1, 0.12, W + 1.1, 0.2, 0.3, "Stein", 0.03)
prop("Bogenfenster")
# Hallendach 21,2 (x) × 21 (z): Tonne aus Eisenbindern, Glas in der Mitte, Holz an den Seiten. Ursprung Mitte auf Mauerkrone
HW, RISE = 10.6, 3.4; Rr = (HW * HW + RISE * RISE) / (2 * RISE); amax = math.asin(HW / Rr); f = lambda a, d=0: ((Rr + d) * math.sin(a), RISE - Rr + (Rr + d) * math.cos(a))
for z in (-10.35, -5.2, 0, 5.2, 10.35):
    A = [-amax + 2 * amax * i / 36 for i in range(37)]
    tube("o", [(*f(a, -0.05), z) for a in A], 0.045, "Gusseisen", 6); tube("u", [(*f(a, -0.55), z) for a in A], 0.045, "Gusseisen", 6)
    for i in range(36): a, b = (A[i], -0.05), (A[i + 1], -0.55); a, b = (a, b) if i % 2 == 0 else ((A[i], -0.55), (A[i + 1], -0.05)); tube("d", [(*f(*a), z), (*f(*b), z)], 0.02, "Gusseisen", 5)
    for sx in (-1, 1): tube("k", [(sx * (HW - 0.1), -1.6, z), (sx * (HW - 0.45), -0.9, z), (sx * (HW - 1.4), 0.0, z)], 0.05, "Gusseisen", 8); B(sx * (HW - 0.08), -1.7, z, 0.24, 0.35, 0.4, "Stein", 0.04)
for a, mat in [(-amax + 2 * amax * i / 20, 0) for i in range(21)]: x, y = f(a, 0.0); tube("p", [(x, y, -10.4), (x, y, 10.4)], 0.035, "Gusseisen", 6)
def shell(a0, a1, n, mat, d=0.06):
    bm = bmesh.new(); R = [[bm.verts.new(V(*f(a0 + (a1 - a0) * i / n, d), z)) for z in (-10.5, 10.5)] for i in range(n + 1)]
    for i in range(n): bm.faces.new((R[i][0], R[i][1], R[i + 1][1], R[i + 1][0]))
    o = obj("sh", bm, mat); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.04; bake(o); return o
g = amax * 0.42; shell(-amax, -g, 12, "Holz_Dunkel"); shell(g, amax, 12, "Holz_Dunkel"); shell(-g, g, 10, "Glas_Tag")
for i in range(31): z = -10.4 + 20.8 * i / 30; tube("sp", [(*f(-g + 2 * g * k / 8, 0.02), z) for k in range(9)], 0.014, "Gusseisen", 5)
for z in (-10.55, 10.55): prism("tw", (0, 0, z), "z", [(-HW, -0.1)] + [f(-amax + 2 * amax * i / 24, 0.1) for i in range(25)] + [(HW, -0.1)], 0.5, "Ziegel_Dunkel")
prop("Hallendach")
# Oberlicht für das Bahnsteigdach: Satteldach aus Glas, 1 m Stück entlang z, 2 m breit (Ursprung Mitte, y = Dachhaut)
for sx in (-1, 1):
    q = B(0, 0, 0, 1.1, 0.02, 1.0, "Glas_Tag", 0); rot(q, z=-sx * 0.42); q.location = V(sx * 0.5, 0.29, 0)
    for z in (-0.5, -0.167, 0.167): q = B(0, 0, 0, 1.12, 0.05, 0.03, "Gusseisen", 0); rot(q, z=-sx * 0.42); q.location = V(sx * 0.5, 0.29, z)
    B(sx * 1.0, 0.05, 0, 0.08, 0.16, 1.0, "Gusseisen", 0.0)
B(0, 0.52, 0, 0.1, 0.08, 1.0, "Gusseisen", 0)
prop("Oberlicht")
# Plakatrahmen 0,8 × 1,2 (Bildfläche separat im Spiel)
for (x, y, w, h) in ((0, 1.2, 0.92, 0.07), (0, 0, 0.92, 0.07), (-0.43, 0.6, 0.07, 1.2), (0.43, 0.6, 0.07, 1.2)): B(x, y, 0.02, w, h, 0.05, "Holz_Dunkel", 0.012)
prop("Plakatrahmen")
export(OUT)
