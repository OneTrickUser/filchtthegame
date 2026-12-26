# Themen-Türen des Schlosses → assets/env/tuer.glb: je Größe ein Blatt („Tuer_…“) und ein Steinrahmen („Rahmen_…“), dazu die Erkennungszeichen („Zeichen_…“)
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "tuer.glb")
random.seed(23); R_ = random.uniform
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
def ei(x, y, z, r, m, s=(1, 1, 1), sub=2): bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r); o = obj("ei", bm, m); o.scale = (s[0], s[2], s[1]); o.location = V(x, y, z); smooth_by_angle(o, 80); return o
def niete(x, y, z, r=0.02, m="Eisen"): o = lathe("ni", (0, 0, 0), [(r, 0), (r * 0.86, r * 0.42), (r * 0.45, r * 0.72), (0, r * 0.8)], m, 10); o.rotation_euler = (math.pi / 2, 0, 0); o.location = V(x, y, z); return o
def scheibe(x, y, z, r, d, m, n=24): o = lathe("sc", (0, 0, 0), [(0, 0), (r, 0), (r, d * 0.7), (r * 0.94, d), (0, d)], m, n); o.rotation_euler = (math.pi / 2, 0, 0); o.location = V(x, y, z); return o
def ringe(x, y, z, r, t, m, flach=False, n=26): return tube("rg", [(x + math.cos(a) * r, y + (0 if flach else math.sin(a) * r), z + (math.sin(a) * r if flach else 0)) for a in [2 * math.pi * i / n for i in range(n)]], t, m, 9, True)
def band(y, x0, x1, z, h=0.105):
    # Angelband: läuft in einer Lilie aus
    L = x1 - x0; pts = [(x0, -h / 2), (x1 - 0.2, -h * 0.36), (x1 - 0.15, -h * 0.9), (x1 - 0.1, -h * 0.5), (x1, 0), (x1 - 0.1, h * 0.5), (x1 - 0.15, h * 0.9), (x1 - 0.2, h * 0.36), (x0, h / 2)]
    prism("ab", (0, y, z), "z", pts, 0.022, "Eisen"); n = max(4, int(L / 0.24)); [niete(x0 + 0.07 + (L - 0.32) * k / (n - 1), y, z + 0.01) for k in range(n)]; cyl("an", (x0 - 0.012, y, z + 0.004), 0.026, h * 1.5, "Eisen", 14); [ei(x0 - 0.012, y + s * h * 0.8, z + 0.004, 0.028, "Eisen") for s in (-1, 1)]
def tuer(w, h, dungeon, gitter):
    nm = "%d_%d%s" % (round(w * 100), round(h * 100), "_K" if dungeon else ""); R = w / 2; hr = h if dungeon else h - R; ri = R - 0.012; n = 6 if dungeon else 5; pw = 2 * ri / n
    top = lambda x: hr + math.sqrt(max(0.0, ri * ri - x * x))
    B(0, hr / 2, -0.035, 2 * ri, hr, 0.03, "Russ", 0); prism("ba", (0, hr, -0.035), "z", [(math.cos(math.pi * i / 20) * ri, math.sin(math.pi * i / 20) * ri) for i in range(21)], 0.03, "Russ")
    for k in range(n):
        x0 = -ri + pw * k + 0.005; x1 = -ri + pw * (k + 1) - 0.005; m = 9; y0 = R_(0.008, 0.02)
        pts = [(x0, y0), (x1, y0)] + [(x1 + (x0 - x1) * i / m, top(x1 + (x0 - x1) * i / m) - 0.003) for i in range(m + 1)]
        prism("bo", (0, 0, R_(-0.004, 0.006)), "z", pts, 0.115, "Tuerholz")
        for q in range(2): x = R_(x0 + 0.03, x1 - 0.03); y = R_(0.3, hr); tube("ri", [(x, y, 0.0595), (x + R_(-0.006, 0.006), y + 0.12, 0.06), (x + R_(-0.012, 0.012), y + R_(0.2, 0.4), 0.0595)], [0.0006, 0.0035, 0.0006], "Russ", 4)
    ys = [0.42, hr * 0.5, hr - 0.12]
    for y in ys: band(y, -ri + 0.03, ri * 0.62, 0.071)
    for k in range(n): [niete(-ri + pw * (k + 0.5), y, 0.062, 0.014) for y in (0.14, hr * 0.5 - 0.3, hr - 0.42)]
    if gitter:
        for s in (-1, 1):
            for k in range(-3, 4):
                a = 0.62; cx = k * w * 0.36; o = B(0, 0, 0, 0.042, hr * 1.02 / math.cos(a) * 0.0 + 1.0, 0.016, "Eisen", 0.004); bpy.data.objects.remove(o)
                P = [(cx + s * t * math.tan(a) - s * hr * 0.25, t) for t in [hr * i / 60 for i in range(61)]]; P = [p for p in P if abs(p[0]) < ri - 0.03 and 0.05 < p[1] < hr - 0.02]
                if len(P) > 6: (xa, ya), (xb, yb) = P[0], P[-1]; L = math.hypot(xb - xa, yb - ya); o = B(0, 0, 0, 0.042, L, 0.014, "Eisen", 0.004); rot(o, z=-math.atan2(xb - xa, yb - ya)); o.location = V((xa + xb) / 2, (ya + yb) / 2, 0.068 + 0.006 * (s > 0))
    # vergitterte Klappe
    hy = hr * 0.74; B(0, hy, 0.064, 0.40, 0.30, 0.012, "Russ", 0)
    for s in (-1, 1): B(s * 0.215, hy, 0.078, 0.045, 0.37, 0.04, "Eisen", 0.008); B(0, hy + s * 0.165, 0.078, 0.43, 0.045, 0.04, "Eisen", 0.008)
    for k in range(4): cyl("gs", (-0.13 + 0.087 * k, hy, 0.086), 0.0115, 0.31, "Eisen", 10)
    B(0, hy, 0.086, 0.40, 0.022, 0.012, "Eisen", 0.003); [niete(sx * 0.215, hy + sy * 0.165, 0.098, 0.014) for sx in (-1, 1) for sy in (-1, 1)]
    # Riegel und Ringgriff mit Schlossblech
    ry = hr * 0.46; cylx("rg", (R * 0.56, ry, 0.108), 0.019, R * 0.85, "Eisen", "x", 14); [B(R * q, ry, 0.092, 0.035, 0.085, 0.07, "Eisen", 0.008) for q in (0.28, 0.6, 0.86)]; tube("rh", [(R * 0.42, ry, 0.12), (R * 0.42, ry - 0.05, 0.14), (R * 0.42, ry - 0.075, 0.142)], 0.011, "Eisen", 8)
    gx, gy, gr = w * 0.3, hr * 0.37, 0.095 if dungeon else 0.08; prism("sb", (gx, gy, 0.068), "z", [(-0.06, -0.19), (0, -0.23), (0.06, -0.19), (0.06, 0.07), (0, 0.11), (-0.06, 0.07)], 0.016, "Eisen"); scheibe(gx, gy, 0.076, 0.045, 0.02, "Eisen"); ringe(gx, gy - gr * 0.55, 0.105, gr, 0.0125, "Eisen"); ei(gx, gy + gr * 0.42, 0.1, 0.022, "Eisen"); B(gx, gy - 0.155, 0.077, 0.013, 0.036, 0.006, "Russ", 0); scheibe(gx, gy - 0.135, 0.0745, 0.0115, 0.006, "Russ", 12)
    prop("Tuer_" + nm)
    # Rahmen: Quader und Keilsteine, Tiefe 0 … 0,4 (wird auf die Wandtiefe gestreckt)
    fw = 0.42 if dungeon else 0.34; rows = 6 if dungeon else 5; nk = 9 if dungeon else 7
    def stein(poly, d, jut):
        bm = bmesh.new(); a = [bm.verts.new(V(x, y, 0)) for x, y in poly]; b = [bm.verts.new(V(x, y, d)) for x, y in poly]; bm.faces.new(a); bm.faces.new(b); [bm.faces.new((a[i], a[(i + 1) % len(poly)], b[(i + 1) % len(poly)], b[i])) for i in range(len(poly))]; bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        o = obj("st", bm, "Tuerstein"); bevel(o, 0.022, 2, 40); bake(o)
        if dungeon:
            bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.subdivide_edges(bm, edges=[e for e in bm.edges if e.calc_length() > 0.1], cuts=2, use_grid_fill=True)
            for v in bm.verts: q = v.co * 6; v.co += Vector((noise.noise(q), noise.noise(q + Vector((9, 0, 0))), noise.noise(q + Vector((0, 9, 0))))) * 0.012
            bm.to_mesh(o.data); bm.free()
        smooth_by_angle(o, 38)
    for s in (-1, 1):
        for k in range(rows):
            bh = hr / rows; jut = (0.08 if dungeon else 0.06) if (k + (s > 0)) % 2 == 0 else 0.0; y0, y1 = bh * k + 0.005, bh * (k + 1) - 0.005; x0, x1 = s * R, s * (R + fw + jut); stein([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], 0.4 + jut * 0.25, jut)
    for k in range(nk):
        key = k == nk // 2; g = 0.006 / R; a0, a1 = math.pi * k / nk + g, math.pi * (k + 1) / nk - g; ro = R + fw * (1.34 if key else (1.0 if k % 2 else 1.12)); m = 5; ar = [a0 + (a1 - a0) * i / m for i in range(m + 1)]
        stein([(math.cos(a) * R, hr + math.sin(a) * R) for a in ar] + [(math.cos(a) * ro, hr + math.sin(a) * ro) for a in ar[::-1]], 0.46 if key else 0.4, 0)
    prop("Rahmen_" + nm)
for w, h, d, g in ((1.8, 2.8, 0, 0), (1.4, 2.3, 1, 1), (1.3, 2.3, 0, 0), (1.2, 2.4, 0, 0), (1.8, 2.6, 1, 1), (0.9, 1.9, 0, 0), (1.6, 2.6, 0, 0), (1.6, 2.6, 1, 0), (1.2, 2.2, 0, 0)): tuer(w, h, bool(d), bool(g))
# ================= Zeichen (Mitte im Ursprung, Rückseite z = 0) =================
def haut(balls, mat, vox=0.008, ratio=0.5):
    bm = bmesh.new()
    for x, y, z, rx, ry, rz in balls: t = bmesh.new(); bmesh.ops.create_icosphere(t, subdivisions=3, radius=1.0); bmesh.ops.scale(t, vec=Vector((rx, rz, ry)), verts=t.verts); bmesh.ops.translate(t, vec=V(x, y, z), verts=t.verts); me = bpy.data.meshes.new("t"); t.to_mesh(me); t.free(); bm.from_mesh(me); bpy.data.meshes.remove(me)
    o = obj("hz", bm, mat); r = o.modifiers.new("r", "REMESH"); r.mode = "VOXEL"; r.voxel_size = vox; s = o.modifiers.new("s", "SMOOTH"); s.iterations = 3; s.factor = 0.5; d = o.modifiers.new("d", "DECIMATE"); d.ratio = ratio; bake(o)
    for p in o.data.polygons: p.use_smooth = True
    return o
haut([(0, 0.035, 0.05, 0.105, 0.095, 0.085), (0, -0.02, 0.075, 0.07, 0.06, 0.06), (0, -0.075, 0.075, 0.052, 0.045, 0.045), (-0.065, -0.01, 0.075, 0.03, 0.022, 0.03), (0.065, -0.01, 0.075, 0.03, 0.022, 0.03), (-0.04, 0.045, 0.118, 0.034, 0.012, 0.02), (0.04, 0.045, 0.118, 0.034, 0.012, 0.02)], "Knochen", 0.007)
[ei(s * 0.04, 0.018, 0.118, 0.026, "Russ", (1, 0.95, 0.65)) for s in (-1, 1)]; prism("na", (0, -0.024, 0.128), "z", [(-0.012, -0.012), (0.012, -0.012), (0, 0.016)], 0.02, "Russ"); [B(-0.036 + 0.012 * k, -0.072 + 0.03 * j, 0.113 - 0.004 * abs(k - 3), 0.0095, 0.024, 0.014, "Knochen", 0.003) for k in range(7) for j in (0, -1)]; [B(0, -0.087, 0.112, 0.085, 0.004, 0.012, "Russ", 0)]
for s in (-1, 1): tube("kn", [(-0.17, -0.13 * s, 0.018), (0.17, 0.13 * s, 0.018)], 0.016, "Knochen", 9); [ei(q * 0.17 + 0.012 * r * s, q * 0.13 * s + 0.014 * r, 0.018, 0.022, "Knochen") for q in (-1, 1) for r in (-1, 1)]
prop("Zeichen_Totenkopf")
haut([(0, -0.05, 0.02, 0.075, 0.085, 0.022), (0.01, 0.02, 0.022, 0.05, 0.06, 0.02), (0.025, 0.09, 0.028, 0.045, 0.04, 0.026), (-0.035, -0.115, 0.02, 0.045, 0.022, 0.02), (0.05, -0.11, 0.02, 0.022, 0.03, 0.02), (0.02, -0.11, 0.022, 0.022, 0.035, 0.02)], "Eisen", 0.006)
[prism("oh", (0.025 + s * 0.028, 0.118, 0.022), "z", [(-0.017, 0), (0.017, 0), (s * 0.006, 0.042)], 0.018, "Eisen") for s in (-1, 1)]; tube("sw", [(-0.05, -0.11, 0.02), (-0.11, -0.1, 0.02), (-0.125, -0.04, 0.02), (-0.1, 0.02, 0.02), (-0.115, 0.055, 0.02)], [0.018, 0.016, 0.014, 0.012, 0.007], "Eisen", 8); [ei(0.025 + s * 0.017, 0.095, 0.052, 0.0075, "Glas_Bernstein", (1, 1, 0.6), 1) for s in (-1, 1)]; prop("Zeichen_Katze")
for k, c in enumerate(("r", "s", "h", "w")):
    x = (k - 1.5) * 0.19; y = -abs(k - 1.5) * 0.045; sh = lambda q: [(-0.075 * q, 0.085 * q), (0.075 * q, 0.085 * q), (0.075 * q, -0.01 * q), (0.055 * q, -0.06 * q), (0.0, -0.105 * q), (-0.055 * q, -0.06 * q), (-0.075 * q, -0.01 * q)]
    prism("sg", (x, y, 0.01), "z", sh(1.14), 0.022, "Messing"); prism("sf", (x, y, 0.022), "z", sh(1.0), 0.016, "Wappen_" + c); B(x, y, 0.031, 0.012, 0.155, 0.006, "Messing", 0.001) if k % 2 else B(x, y + 0.01, 0.031, 0.142, 0.012, 0.006, "Messing", 0.001); [niete(x + s * 0.045, y + 0.055, 0.03, 0.008, "Messing") for s in (-1, 1)]
prop("Zeichen_Wappen")
o = lathe("tr", (0, 0, 0), [(0, -0.085), (0.045, -0.07), (0.066, -0.03), (0.06, 0.01), (0.035, 0.06), (0.012, 0.105), (0, 0.13)], "Tropfen", 26); o.scale = (1, 0.55, 1); o.location = V(0, 0, 0.03); ringe(0, 0, 0.012, 0.15, 0.012, "Kupfer", n=34); prop("Zeichen_Tropfen")
for s in (-1, 1):
    o = B(0, 0, 0, 0.235, 0.205, 0.022, "Leder", 0.006); rot(o, z=-s * 0.12); o.location = V(s * 0.12, 0, 0.012)
    g = [(s * 0.004 + s * 0.215 * i / 9, 0.03 + 0.022 * math.sin(math.pi * (i / 9) ** 0.7)) for i in range(10)]; bm = bmesh.new(); a = [[bm.verts.new(V(x, yy - s * 0.12 * x * 1.0, z)) for x, z in g] for yy in (-0.088, 0.09)]; [bm.faces.new((a[0][i], a[0][i + 1], a[1][i + 1], a[1][i])) for i in range(9)]; o = obj("se", bm, "Papier"); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.02; so.offset = -1; bake(o); smooth_by_angle(o, 50); [B(s * 0.112, 0.055 - k * 0.028 - s * 0.12 * s * 0.112, 0.053, 0.13 - 0.03 * (k == 4), 0.006, 0.003, "Russ", 0) for k in range(5)]
prop("Zeichen_Buch")
def stern(r, r2, n, m, d, z=0.0): prism("sn", (0, 0, z + d / 2), "z", [(math.sin(math.pi * i / n) * (r if i % 2 == 0 else r2), math.cos(math.pi * i / n) * (r if i % 2 == 0 else r2)) for i in range(2 * n)], d, m)
scheibe(0, 0, 0, 0.185, 0.018, "Stoff_Violett", 36); ringe(0, 0, 0.014, 0.185, 0.012, "Messing", n=40); stern(0.155, 0.062, 8, "Messing", 0.014, 0.018); stern(0.1, 0.045, 8, "Gold", 0.014, 0.03); ei(0, 0, 0.045, 0.028, "Glas_Bernstein"); prop("Zeichen_Stern")
stern(0.062, 0.022, 5, "Messing", 0.012); prop("Zeichen_Sternchen")
for s in (-1, 1):
    d_ = Vector((math.sin(0.6) * s, math.cos(0.6), 0)); z = 0.018 + 0.012 * (s > 0); tube("bs", [tuple(d_ * -0.06 + Vector((0, 0, z))), tuple(d_ * 0.19 + Vector((0, 0, z)))], 0.0095, "Holz_Hell", 9)
    for k in range(26): t = R_(-1, 1); q = Vector((d_.y, -d_.x, 0)) * t; tube("rs", [tuple(d_ * -0.05 + q * 0.012 + Vector((0, 0, z + R_(-0.006, 0.006)))), tuple(d_ * -0.12 + q * 0.03 + Vector((0, 0, z))), tuple(d_ * R_(-0.2, -0.17) + q * 0.045 + Vector((0, 0, z)))], [0.0035, 0.004, 0.002], "Stroh", 4)
prop("Zeichen_Besen")
o = lathe("po", (0, 0, 0), [(0, -0.15), (0.07, -0.15), (0.066, -0.125), (0.02, -0.11), (0.016, -0.04), (0.03, -0.025), (0.07, 0.0), (0.092, 0.05), (0.098, 0.105), (0.088, 0.105), (0.07, 0.03), (0, 0.0)], "Gold", 28); o.scale = (1, 0.5, 1); o.location = V(0, 0, 0.045); [tube("he", [(s * 0.09, 0.085, 0.045), (s * 0.14, 0.09, 0.045), (s * 0.148, 0.045, 0.045), (s * 0.11, 0.012, 0.045), (s * 0.075, 0.01, 0.045)], 0.009, "Gold", 8) for s in (-1, 1)]; [tube("lo", [(s * 0.05, -0.17, 0.012), (s * 0.15, -0.12, 0.012), (s * 0.2, -0.02, 0.012), (s * 0.195, 0.08, 0.012)], 0.006, "Messing", 6) for s in (-1, 1)]
for s in (-1, 1):
    for k in range(8): a = -1.1 + k * 0.27; ei(s * (0.03 + 0.17 * math.cos(a * 0.9)), -0.03 + 0.15 * math.sin(a), 0.014, 0.026, "Messing", (0.42, 1.0, 0.3), 1)
prop("Zeichen_Pokal")
m_ = 26; P = [(math.cos(a) * 0.15, math.sin(a) * 0.15) for a in [0.75 + (2 * math.pi - 1.5) * i / m_ for i in range(m_ + 1)]]; c = (0.072, 0.0); r2 = math.hypot(P[0][0] - c[0], P[0][1]); a0 = math.atan2(P[-1][1], P[-1][0] - c[0]); a1 = math.atan2(P[0][1], P[0][0] - c[0]); P += [(c[0] + math.cos(a) * r2, math.sin(a) * r2) for a in [a0 - (a0 + 2 * math.pi - a1) * i / m_ for i in range(1, m_)]]; o = prism("mo", (0, 0, 0.012), "z", P, 0.022, "Messing"); rot(o, z=0.35); [ringe(x, y, 0.024, r, 0.003, "Holz_Dunkel", n=14) for x, y, r in ((-0.1, 0.02, 0.014), (-0.07, -0.07, 0.01), (-0.06, 0.1, 0.009))]; prop("Zeichen_Mond")
# Schleimspur, Vorhängeschloss mit Kette, Schlüsselbund, Katzenklappe, Absperrbretter, Rohr, Pfützenschild
B0 = []
for k in range(5): x = (k - 2) * 0.034 + R_(-0.008, 0.008); L = [0.5, 0.95, 0.7, 1.0, 0.4][k]; tube("sl", [(x, 0.0, 0.0), (x + R_(-0.01, 0.01), -L * 0.45, 0.004), (x + R_(-0.012, 0.012), -L * 0.9, 0.006), (x, -L, 0.008)], [0.024, 0.017, 0.013, 0.021], "Schleim", 10)
[ei(R_(-0.08, 0.08), R_(-0.05, 0.03), 0.0, R_(0.02, 0.035), "Schleim", (1.3, 0.8, 0.5)) for k in range(7)]; prop("Schleimspur")
for k in range(6):
    y = -0.02 - k * 0.062; pts = [(math.cos(a) * 0.021, y + math.sin(a) * 0.038, 0.0) if k % 2 == 0 else (0.0, y + math.sin(a) * 0.038, math.cos(a) * 0.021) for a in [2 * math.pi * i / 14 for i in range(14)]]; tube("kt", pts, 0.0065, "Eisen", 7, True)
B(0, -0.46, 0.0, 0.125, 0.12, 0.045, "Messing", 0.014); tube("bg", [(-0.038, -0.41, 0), (-0.038, -0.36, 0), (0, -0.335, 0), (0.038, -0.36, 0), (0.038, -0.41, 0)], 0.0095, "Stahl", 9); B(0, -0.47, 0.023, 0.012, 0.03, 0.004, "Russ", 0); scheibe(0, -0.452, 0.0225, 0.011, 0.004, "Russ", 12); prop("Kettenschloss")
ei(0, 0.03, 0.02, 0.014, "Eisen"); tube("hk", [(0, 0.03, 0), (0, 0.03, 0.04), (0, 0.045, 0.055)], 0.007, "Eisen", 7); ringe(0, -0.03, 0.03, 0.058, 0.006, "Messing")
for k in range(4): a = (k - 1.5) * 0.3; c, s = math.sin(a), -math.cos(a); o_ = (c * 0.058, -0.03 + s * 0.058); L = 0.15 - 0.012 * k; tube("sc", [(o_[0] + c * 0.03, o_[1] + s * 0.03, 0.03 + 0.006 * (k % 2)), (o_[0] + c * L, o_[1] + s * L, 0.03 + 0.006 * (k % 2))], 0.0055, ["Messing", "Eisen"][k % 2], 7); ringe(o_[0] + c * 0.012, o_[1] + s * 0.012, 0.03 + 0.006 * (k % 2), 0.018, 0.005, ["Messing", "Eisen"][k % 2], n=14); o = B(0, 0, 0, 0.026, 0.03, 0.005, ["Messing", "Eisen"][k % 2], 0.001); rot(o, z=a); o.location = V(o_[0] + c * (L - 0.02) + 0.014, o_[1] + s * (L - 0.02), 0.03 + 0.006 * (k % 2))
prop("Schluesselbund")
B(0, 0.0, 0.004, 0.33, 0.33, 0.012, "Russ", 0); [B(s * 0.165, 0, 0.014, 0.034, 0.35, 0.03, "Holz_Dunkel", 0.006) for s in (-1, 1)]; [B(0, s * 0.165, 0.014, 0.33, 0.034, 0.03, "Holz_Dunkel", 0.006) for s in (-1, 1)]; o = B(0, -0.005, 0, 0.29, 0.285, 0.016, "Holz_Hell", 0.004); rot(o, x=0.1); o.location = V(0, -0.004, 0.03); cylx("sn", (0, 0.142, 0.03), 0.01, 0.3, "Messing", "x", 10); [ei(x, y, 0.045, r, "Russ", (1, 1.1, 0.25), 1) for x, y, r in ((0, -0.03, 0.026), (-0.03, 0.005, 0.012), (-0.011, 0.018, 0.012), (0.011, 0.018, 0.012), (0.03, 0.005, 0.012))]; prop("Katzenklappe")
for s in (-1, 1):
    bm = bmesh.new(); L = 2.0; pts = [(-L / 2, -0.09), (L / 2 - 0.05, -0.1), (L / 2, -0.03), (L / 2 - 0.03, 0.09), (-L / 2 + 0.04, 0.1), (-L / 2 - 0.03, 0.02)]; o = prism("br", (0, 0, 0), "z", pts, 0.034, "Holz_Verwittert"); rot(o, z=s * 0.55); o.location = V(0, 0, 0.017 + 0.036 * (s > 0)); [niete(q * 0.8 * math.cos(0.55) + d * 0.03, q * 0.8 * math.sin(0.55) * s - d * 0.03, 0.034 + 0.036 * (s > 0), 0.012) for q in (-1, 1) for d in (-1, 1)]
prop("Absperrbretter")
B(0, 0, 0.012, 0.52, 0.2, 0.02, "Holz_Dunkel", 0.006); B(0, 0, 0.024, 0.48, 0.165, 0.008, "Ware_Rot", 0.003); [niete(s * 0.23, 0, 0.026, 0.012, "Messing") for s in (-1, 1)]; prop("Verbotsschild")
cyl("ro", (0, 0, 0.05), 0.036, 0.7, "Kupfer", 16); [lathe("mu", (0, y, 0.05), [(0.036, -0.03), (0.05, -0.022), (0.05, 0.022), (0.036, 0.03)], "Kupfer", 16) for y in (-0.2, 0.22)]; tube("kn", [(0, -0.34, 0.05), (0, -0.4, 0.052), (0.0, -0.43, 0.1)], 0.036, "Kupfer", 14); [B(0, y, 0.02, 0.12, 0.03, 0.05, "Eisen", 0.005) for y in (-0.08, 0.3)]; ei(0, -0.47, 0.105, 0.014, "Tropfen", (0.8, 1.5, 0.8), 2); prop("Rohr")
o = B(0, 0, 0.012, 0.62, 0.22, 0.02, "Holz_Weiss", 0.006); [niete(s * 0.27, s2 * 0.075, 0.022, 0.009) for s in (-1, 1) for s2 in (-1, 1)]; prop("Schild_Klo")
[prism("ec", (0, 0, 0.008), "z", [(0, 0), (0.17, 0), (0.15, 0.03), (0.05, 0.05), (0.03, 0.15), (0, 0.17)], 0.014, "Messing"), niete(0.03, 0.03, 0.014, 0.01, "Messing"), niete(0.12, 0.018, 0.014, 0.008, "Messing"), niete(0.018, 0.12, 0.014, 0.008, "Messing")]; prop("Eckbeschlag")
export(OUT)
