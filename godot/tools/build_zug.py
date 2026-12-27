# Hogwarts-Express → assets/env/zug.glb: Wagen (17 m), Wagen_Kurz (Gepäck, 12,5 m), Lok (mit Tender). Maße/Ursprung wie Station.carriage()/locomotive().
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "zug.glb")
random.seed(5)
RAIL = -0.92
def wheel(x, z, r, spokes=0, mat="Lack_Schwarz", w=0.12, tyre="Stahl"):
    s = 1 if x > 0 else -1; y = RAIL + r; ps = []
    prof = [(r * 0.86, -w / 2), (r, -w / 2), (r, w / 2 - 0.02), (r + 0.035, w / 2), (r + 0.03, w / 2 + 0.03), (r * 0.86, w / 2 + 0.03), (r * 0.86, -w / 2)]
    ps.append(lathe("Rt", (0, 0, 0), prof, tyre, 36))
    if spokes:
        for k in range(spokes):
            a = 2 * math.pi * k / spokes; b = box("Sp", (0, 0, 0), (0.05, r * 0.78, 0.045), mat, 0.012)
            b.data.transform(Matrix.Rotation(math.pi / 2, 4, "X")); b.data.transform(Matrix.Translation((0, r * 0.47 if False else 0, 0)))
            b.data.transform(Matrix.Translation((0, -r * 0.48, 0))); b.data.transform(Matrix.Rotation(a, 4, "Z")); ps.append(b)
        ps.append(lathe("Fe", (0, 0, 0), [(r * 0.8, -w * 0.4), (r * 0.88, -w * 0.4), (r * 0.88, w * 0.4), (r * 0.8, w * 0.4), (r * 0.8, -w * 0.4)], mat, 36))
        gw = prism("Gg", (0, 0, 0), "z", [(math.cos(t) * r * 0.86, math.sin(t) * r * 0.86) for t in [math.radians(200 + 14 * i) for i in range(11)]], w * 0.7, mat); gw.data.transform(Matrix.Rotation(-math.pi / 2, 4, "X")); ps.append(gw)
    else:
        ps.append(lathe("Sc", (0, 0, 0), [(0, -w * 0.15), (r * 0.3, -w * 0.3), (r * 0.7, -w * 0.05), (r * 0.88, -w * 0.3), (r * 0.88, w * 0.3), (0, w * 0.3)], mat, 30))
    ps.append(lathe("Na", (0, 0, 0), [(0, -w * 0.95), (r * 0.13, -w * 0.9), (r * 0.2, -w * 0.6), (r * 0.22, w * 0.4), (0, w * 0.4)], tyre, 20))
    for o in ps:      # Achse y → x, Außenseite nach außen
        rot(o, z=math.pi / 2 * s); o.location = V(x, y, z)
def side_box(x, y, z, w, h, d, mat, b=0.01): return box("b", (x, y, z), (w, h, d), mat, b)
def tuer(sx, z, passenger):
    X = lambda d: sx * (1.41 + d)                      # d = Abstand vom Nischenboden nach außen
    B = lambda d, y, dz, t, h, w, mat, b=0.008: side_box(X(d), y, z + dz, t, h, w, mat, b)
    if passenger:
        W, y0, y1 = 0.92, 0.30, 2.58
        for dz in (-W / 2 - 0.03, W / 2 + 0.03): B(0.05, (y0 + y1) / 2, dz, 0.055, y1 - y0 + 0.12, 0.06, "Holz_Zug", 0.012)      # Zarge
        B(0.05, y1 + 0.03, 0, 0.055, 0.06, W + 0.12, "Holz_Zug", 0.012)
        B(0.085, y1 + 0.10, 0, 0.13, 0.025, W + 0.34, "Lack_Schwarz", 0.01)                                   # Regenleiste
        for dz in (-0.385, 0.385): B(0.018, 1.44, dz, 0.034, 2.26, 0.13, "Lack_Rot", 0.01)                       # Rahmen der Tür
        for y, h in ((0.40, 0.18), (1.50, 0.16), (2.50, 0.13)): B(0.018, y, 0, 0.034, h, 0.65, "Lack_Rot", 0.01)
        B(0.004, 0.95, 0, 0.02, 0.96, 0.66, "Lack_Rot", 0.004)                                                 # Füllung unten
        for y in (0.56, 1.34): B(0.018, y, 0, 0.012, 0.014, 0.56, "Gold", 0.0)
        for dz in (-0.28, 0.28): B(0.018, 0.95, dz, 0.012, 0.79, 0.014, "Gold", 0.0)
        prism("Tg", (X(0.012), 1.63, z), "x", [(-0.28, 0), (0.28, 0), (0.28, 0.78), (-0.28, 0.78)], 0.012, "Fenster_Tuer", uv=True)
        for (y, dz, h, d) in ((2.42, 0, 0.045, 0.66), (1.62, 0, 0.045, 0.66), (2.02, 0.31, 0.84, 0.045), (2.02, -0.31, 0.84, 0.045)): B(0.036, y, dz, 0.03, h, d, "Holz_Zug", 0.01)
        B(0.038, 1.48, 0.385, 0.012, 0.17, 0.07, "Gold", 0.006)                                              # Beschlag, Klinke
        tube("Kl", [(X(0.03), 1.50, z + 0.385), (X(0.09), 1.50, z + 0.385), (X(0.095), 1.495, z + 0.35), (X(0.095), 1.47, z + 0.25)], 0.012, "Gold", 10)
        for y in (0.55, 1.45, 2.35): B(0.045, y, -0.45, 0.03, 0.12, 0.05, "Gold", 0.008); tube("Ba", [(X(0.062), y - 0.075, z - 0.455), (X(0.062), y + 0.075, z - 0.455)], 0.014, "Gold", 8)
        for dz in (-0.60, 0.60):                                                                              # Haltestangen beidseits
            tube("Gr", [(X(0.05), 0.92, z + dz), (X(0.11), 0.95, z + dz), (X(0.11), 1.90, z + dz), (X(0.05), 1.93, z + dz)], 0.016, "Gold", 10)
            for y in (0.92, 1.93): B(0.05, y, dz, 0.012, 0.07, 0.05, "Gold", 0.004)
        for y, out in ((0.0, 0.16), (-0.42, 0.26)):                                                              # zwei Trittstufen
            side_box(sx * (1.40 + out), y, z, 0.30, 0.045, 1.0, "Holz_Zug", 0.01); side_box(sx * (1.55 + out), y, z, 0.012, 0.055, 1.0, "Gold", 0.0)
        for dz in (-0.44, 0.44): side_box(sx * 1.50, -0.19, z + dz, 0.30, 0.5, 0.03, "Lack_Schwarz", 0.0)
    else:
        W, y0, y1 = 2.06, 0.30, 2.58
        for dz in (-W / 2 - 0.05, W / 2 + 0.05): B(0.05, 1.44, dz, 0.06, 2.42, 0.09, "Lack_Schwarz", 0.012)
        B(0.05, y0 - 0.02, 0, 0.09, 0.06, W + 0.2, "Stahl", 0.008)
        B(0.10, y1 + 0.07, 0, 0.03, 0.05, W + 0.9, "Stahl", 0.006)                                             # Laufschiene
        for dz in (-0.53, 0.53):
            for i in range(6): B(0.014, 1.44, dz + (i - 2.5) * 0.166, 0.028, 2.22, 0.158, "Lack_Rot", 0.008)       # Bretter
            for y in (0.42, 1.36, 2.46): B(0.036, y, dz, 0.02, 0.13, 1.0, "Lack_Rot", 0.008)                      # Querriegel
            for y in (0.42, 1.36, 2.46):
                for i in range(6): B(0.050, y, dz + (i - 2.5) * 0.166, 0.012, 0.028, 0.028, "Gold", 0.01)
            for d2 in (-0.30, 0.30):                                                                               # Rollen
                B(0.075, y1 + 0.0, dz + d2, 0.02, 0.24, 0.06, "Stahl", 0.006); lathe_x("Ro", (X(0.10), y1 + 0.115, z + dz + d2), [(0.05, -0.02), (0.05, 0.02), (0.02, 0.03), (0, 0.03)], "Stahl", sx, 16)
            s2 = 1 if dz > 0 else -1
            tube("Gr", [(X(0.04), 1.52, z + s2 * 0.13), (X(0.11), 1.55, z + s2 * 0.13), (X(0.11), 1.92, z + s2 * 0.13), (X(0.04), 1.95, z + s2 * 0.13)], 0.016, "Gold", 10)
        B(0.055, 1.14, 0, 0.022, 0.07, 0.62, "Stahl", 0.006)                                                     # Riegel mit Vorhängeschloss
        for dz in (-0.24, 0.24): B(0.055, 1.14, dz, 0.05, 0.12, 0.05, "Stahl", 0.008)
        B(0.09, 1.02, 0.10, 0.04, 0.10, 0.085, "Gold", 0.014); tube("Bg", [(X(0.09), 1.06, z + 0.07), (X(0.09), 1.12, z + 0.07), (X(0.09), 1.145, z + 0.10), (X(0.09), 1.12, z + 0.13), (X(0.09), 1.06, z + 0.13)], 0.008, "Stahl", 8)
        side_box(sx * 1.56, -0.05, z, 0.30, 0.05, 2.0, "Holz_Zug", 0.01)
def carriage(L, passenger, name, n_win):
    # Querschnitt mit eingezogenen Seiten und Tonnendach
    side = [(1.40, 0.1), (1.45, 0.45), (1.45, 2.5), (1.41, 2.86)]; roof = [(1.50, 2.86), (1.47, 3.02), (1.32, 3.2), (1.02, 3.36), (0.6, 3.46), (0.2, 3.5)]
    body = prism("K", (0, 0, 0), "z", side + [(-x, y) for x, y in side[::-1]], L, "Lack_Rot"); cuts = []
    ww, wh, wy = 1.3, 0.85, 1.95
    zs = [-L / 2 + 1.1 + 1.0 + i * (L - 4.2) / max(1, n_win - 1) for i in range(n_win)] if passenger else []
    doors = [-L / 2 + 0.9, L / 2 - 0.9] if passenger else [0.25]
    for sx in (-1, 1):
        for z in zs: cuts.append(rect_cut((sx * 1.45, wy, z), (0.24, wh, ww)))
        for z in doors:
            if passenger: cuts.append(rect_cut((sx * 1.45, 2.05, z), (0.2, 0.75, 0.56)))
            cuts.append(rect_cut((sx * 1.46, 1.44, z), (0.10, 2.30, 0.94 if passenger else 2.10)))      # Nische
        pass
    subtract(body, cuts)
    r = prism("D", (0, 0, 0), "z", roof + [(-x, y) for x, y in roof[::-1]], L + 0.12, "Lack_Dach"); smooth_by_angle(r, 40)
    for z in [(-L / 2 + 1.2 + i * 2.1) for i in range(int((L - 1.5) / 2.1) + 1)]:       # Lüfter, Dachnähte
        lathe("Lu", (0.45, 3.46, z), [(0.11, -0.05), (0.11, 0.06), (0.17, 0.08), (0.17, 0.12), (0.05, 0.17), (0, 0.17)], "Lack_Dach", 14); tube("Dn", [(x, y + 0.004, z + 1.0) for x, y in roof[1:] + [(-x, y) for x, y in roof[1:][::-1]]], 0.014, "Lack_Dach", 6)
    for sx in (-1, 1):
        tube("Rr", [(sx * 1.52, 2.86, -L / 2), (sx * 1.52, 2.86, L / 2)], 0.03, "Lack_Dach", 8)
        q = sorted([-L / 2 + 0.05, L / 2 - 0.05] + [d + e for d in doors for e in ((-0.53, 0.53) if passenger else (-1.13, 1.13))])
        for y, h in ((0.5, 0.022), (1.4, 0.022), (2.56, 0.022), (0.55, 0.008), (2.5, 0.008)):
            for a, b in zip(q[::2], q[1::2]):
                if b - a > 0.05: side_box(sx * 1.452, y, (a + b) / 2, 0.012, h, b - a, "Gold", 0.0)
        for z in zs:
            side_box(sx * 1.37, wy, z, 0.02, wh, ww, "Fenster_Zug", 0.0) if False else None
            g = prism("Fg", (sx * 1.375, wy - wh / 2, z), "x", [(-ww / 2, 0), (ww / 2, 0), (ww / 2, wh), (-ww / 2, wh)], 0.012, "Fenster_Zug", uv=True)
            for (y, dz, h, d) in ((wy + wh / 2, 0, 0.055, ww + 0.1), (wy - wh / 2, 0, 0.055, ww + 0.1), (wy, ww / 2, wh, 0.055), (wy, -ww / 2, wh, 0.055)): side_box(sx * 1.45, y, z + dz, 0.05, h, d, "Holz_Zug", 0.012)
            side_box(sx * 1.4, wy + 0.2, z, 0.03, 0.03, ww, "Holz_Zug", 0.0)
        for z in doors: tuer(sx, z, passenger)
        side_box(sx * 1.3, 0.02, 0, 0.12, 0.22, L - 0.1, "Lack_Schwarz", 0.01)      # Längsträger
        for k in range(3): side_box(sx * 1.05, -0.35, -1.6 + 1.5 * k, 0.5, 0.42, 1.1, "Lack_Schwarz", 0.03)
        for k in (-1, 1): tube("Sw", [(sx * 0.9, 0, k * 3.2), (sx * 0.9, -0.42, k * 1.8), (sx * 0.9, -0.42, 0)], 0.035, "Lack_Schwarz", 6)
    side_box(0, 0.08, 0, 2.6, 0.12, L - 0.05, "Lack_Schwarz")
    for sz in (-1, 1):
        e = sz * L / 2
        for k in range(5): side_box(0, 1.35, e + sz * (0.05 + 0.05 * k), 1.0 if k % 2 else 1.1, 2.3 if k % 2 else 2.4, 0.045, "Lack_Schwarz", 0.015)      # Faltenbalg
        for xx in (-0.95, 0.95): lathe_z("Pu", (xx, 0.3, e), [(0.1, 0), (0.1, 0.03), (0.06, 0.05), (0.06, 0.24), (0.17, 0.25), (0.18, 0.28), (0.12, 0.31), (0, 0.32)], "Stahl", sz)
        zb = sz * (L / 2 - 2.0)      # Drehgestell
        for sx in (-1, 1):
            f = prism("Dg", (sx * 0.95, -0.72, zb), "x", [(-1.35, 0.1), (-1.35, 0.42), (-0.9, 0.5), (0.9, 0.5), (1.35, 0.42), (1.35, 0.1), (1.0, 0.1), (0.75, 0.3), (0.35, 0.3), (0.3, 0.12), (-0.3, 0.12), (-0.35, 0.3), (-0.75, 0.3), (-1.0, 0.1)], 0.07, "Lack_Schwarz"); bevel(f, 0.012, 1)
            for dz in (-0.85, 0.85):
                side_box(sx * 1.02, -0.5, zb + dz, 0.16, 0.24, 0.26, "Lack_Schwarz", 0.03); lathe_x("Ad", (sx * 1.1, -0.5, zb + dz), [(0.09, 0), (0.09, 0.02), (0.05, 0.04), (0, 0.045)], "Stahl", sx)
                wheel(sx * 0.74, zb + dz, 0.45)
            for k in range(4): lathe("Fd", (sx * 1.02, -0.62 + 0.055 * k, zb), [(0.07, 0), (0.095, 0.02), (0.07, 0.045)], "Lack_Schwarz", 12)
        for dz in (-0.85, 0.85): cylx("Ax", (0, -0.47, zb + dz), 0.06, 1.5, "Stahl", "x", 10)
    prop(name)
def lathe_z(n, c, prof, mat, s=1, seg=20): o = lathe(n, (0, 0, 0), prof, mat, seg); rot(o, x=math.pi / 2 * s); o.location = V(*c); return o
def lathe_x(n, c, prof, mat, s=1, seg=20): o = lathe(n, (0, 0, 0), prof, mat, seg); rot(o, z=-math.pi / 2 * s); o.location = V(*c); return o
carriage(17.0, True, "Wagen", 7)
carriage(12.5, False, "Wagen_Kurz", 0)

# ================= Lok (Bauart GWR „Hall“) =================
# Tender
T = prism("Te", (0, 0, -2.5), "z", [(1.38, 0.35), (1.38, 2.3), (1.5, 2.62), (1.46, 2.64), (1.3, 2.36), (-1.3, 2.36), (-1.46, 2.64), (-1.5, 2.62), (-1.38, 2.3), (-1.38, 0.35)], 4.6, "Lack_Rot"); bevel(T, 0.02, 1)
for z in (-0.22, -4.78): side_box(0, 1.55, z, 2.72, 2.3, 0.06, "Lack_Rot", 0.02)
bm = bmesh.new()
for i in range(170):
    x, z = random.uniform(-1.05, 1.05), random.uniform(-4.4, -0.7); y = 2.42 + 0.42 * (1 - (x / 1.2) ** 2) * (1 - ((z + 2.6) / 2.3) ** 2) + random.uniform(-0.05, 0.05); t = bmesh.new(); bmesh.ops.create_icosphere(t, subdivisions=1, radius=random.uniform(0.09, 0.19))
    for v in t.verts: v.co *= random.uniform(0.75, 1.15)
    bmesh.ops.translate(t, vec=V(x, y, z), verts=t.verts); me = bpy.data.meshes.new("t"); t.to_mesh(me); t.free(); bm.from_mesh(me); bpy.data.meshes.remove(me)
obj("Kohle", bm, "Kohle")
for sx in (-1, 1):
    for (y, h) in ((0.55, 0.02), (2.2, 0.02)): side_box(sx * 1.385, y, -2.5, 0.012, h, 4.2, "Gold", 0)
    for z in (-0.4, -4.6): side_box(sx * 1.385, 1.375, z, 0.012, 1.67, 0.02, "Gold", 0)
    f = prism("Tr", (sx * 1.12, -0.55, -2.5), "x", [(-2.25, 0.35), (-2.25, 0.9), (2.25, 0.9), (2.25, 0.35), (1.9, 0.2), (1.2, 0.2), (0.9, 0.45), (0.6, 0.2), (-0.6, 0.2), (-0.9, 0.45), (-1.2, 0.2), (-1.9, 0.2)], 0.08, "Lack_Schwarz"); bevel(f, 0.015, 1)
    for z in (-1.0, -2.5, -4.0): wheel(sx * 0.78, z, 0.55, 12, "Lack_Schwarz"); side_box(sx * 1.2, -0.36, z, 0.14, 0.28, 0.28, "Lack_Schwarz", 0.03)
side_box(0, 0.28, -2.5, 2.5, 0.16, 4.7, "Lack_Schwarz")
# Führerhaus
cab = prism("Fh", (0, 0, -6.3), "z", [(1.42, 0.55), (1.42, 2.95), (1.3, 3.3), (0.9, 3.58), (0, 3.72), (-0.9, 3.58), (-1.3, 3.3), (-1.42, 2.95), (-1.42, 0.55)], 2.8, "Lack_Rot")
subtract(cab, [rect_cut((0, 1.9, -5.9), (2.72, 2.4, 2.5)), rect_cut((0, 2.55, -5.05), (4, 0.95, 0.7)), rect_cut((0, 1.6, -4.95), (4, 1.0, 0.5)), rect_cut((0, 2.55, -6.35), (4, 0.8, 0.8)), rect_cut((0, 1.7, -4.9), (2.72, 2.7, 0.6))])
rf = prism("Fd", (0, 0, -6.15), "z", [(1.52, 2.98), (1.38, 3.36), (0.95, 3.66), (0, 3.81), (-0.95, 3.66), (-1.38, 3.36), (-1.52, 2.98), (-1.46, 2.95), (-1.33, 3.3), (-0.92, 3.6), (0, 3.74), (0.92, 3.6), (1.33, 3.3), (1.46, 2.95)], 3.3, "Lack_Dach"); smooth_by_angle(rf, 40)
for sx in (-1, 1):
    for (y, z, h, d) in ((2.95, -6.35, 0.04, 0.88), (2.15, -6.35, 0.04, 0.88), (2.55, -5.93, 0.84, 0.04), (2.55, -6.77, 0.84, 0.04)): side_box(sx * 1.43, y, z, 0.03, h, d, "Gold", 0.006)
    prism("Ff", (sx * 1.4, 2.15, -6.35), "x", [(-0.4, 0), (0.4, 0), (0.4, 0.8), (-0.4, 0.8)], 0.01, "Fenster_Tuer", uv=True)
    tube("Fg", [(sx * 1.46, 1.0, -4.98), (sx * 1.5, 1.05, -4.98), (sx * 1.5, 2.0, -4.98), (sx * 1.46, 2.05, -4.98)], 0.018, "Stahl", 8)
    side_box(sx * 1.435, 1.45, -6.3, 0.02, 0.36, 1.25, "Gold", 0.008); side_box(sx * 1.44, 1.45, -6.3, 0.02, 0.29, 1.18, "Lack_Schwarz", 0.004)
    side_box(sx * 1.35, 0.0, -5.0, 0.3, 0.05, 0.5, "Lack_Schwarz"); side_box(sx * 1.35, -0.4, -5.0, 0.3, 0.05, 0.5, "Lack_Schwarz"); side_box(sx * 1.24, 0.1, -5.0, 0.04, 1.1, 0.4, "Lack_Schwarz")
side_box(0, 0.5, -5.9, 2.7, 0.12, 3.4, "Holz_Zug")
side_box(0, 1.7, -7.6, 2.6, 2.3, 0.1, "Lack_Schwarz")
for (x, y, r) in ((-0.5, 2.7, 0.13), (0.1, 2.85, 0.16), (0.55, 2.6, 0.11), (-0.1, 2.45, 0.09)): lathe_z("Ma", (x, y, -7.54), [(r, 0), (r, 0.05), (r * 0.86, 0.06), (0, 0.05)], "Gold", 1, 18)
tube("Hb", [(-0.6, 1.9, -7.45), (-0.2, 2.1, -7.4), (0.5, 2.0, -7.4)], 0.02, "Stahl", 8); side_box(0, 1.25, -7.52, 0.6, 0.45, 0.06, "Stahl", 0.03)
# Kessel (konisch) + Feuerbüchse
lathe_z("Kes", (0, 2.0, -9.6), [(1.16, 0), (1.16, 0.0), (1.12, 1.2), (1.0, 5.0), (1.0, 5.2)], "Lack_Rot", -1, 44)
fb = prism("Fb", (0, 0.75, -8.7), "z", [(1.12, 0), (1.18, 1.1)] + [(1.16 * math.cos(a), 1.25 + 1.16 * math.sin(a)) for a in [math.pi * i / 16 for i in range(1, 16)]] + [(-1.18, 1.1), (-1.12, 0)], 1.9, "Lack_Rot"); bevel(fb, 0.06, 3, 60); smooth_by_angle(fb, 50)
for z, r in ((-9.68, 1.165), (-10.9, 1.13), (-12.2, 1.105), (-13.5, 1.055), (-14.7, 1.02)): lathe_z("Bd", (0, 2.0, z), [(r - 0.02, 0), (r + 0.012, 0.004), (r + 0.012, 0.056), (r - 0.02, 0.06)], "Gold", -1, 44)
lathe_z("Rk", (0, 2.0, -14.75), [(1.06, 0), (1.08, 0.02), (1.08, 1.18), (1.05, 1.22), (0.94, 1.24)], "Lack_Schwarz", -1, 44)
lathe_z("Rt", (0, 2.0, -15.98), [(0.9, 0), (0.9, 0.04), (0.84, 0.06), (0.6, 0.13), (0.3, 0.17), (0, 0.18)], "Lack_Schwarz", -1, 40)
for k in range(14): a = 2 * math.pi * k / 14; lathe_z("Ni", (math.cos(a) * 0.98, 2.0 + math.sin(a) * 0.98, -15.97), [(0.025, 0), (0.02, 0.015), (0, 0.02)], "Lack_Schwarz", -1, 8)
for y in (1.65, 2.35): side_box(0.25, y, -16.09, 1.3, 0.07, 0.04, "Lack_Schwarz", 0.015)
lathe_z("Hn", (0, 2.0, -16.15), [(0.07, 0), (0.05, 0.06), (0.03, 0.12), (0, 0.13)], "Stahl", -1, 14); tube("Hd", [(-0.02, 2.0, -16.24), (0.05, 1.7, -16.24)], 0.016, "Stahl"); tube("Hd", [(0.0, 2.0, -16.27), (-0.22, 1.8, -16.27)], 0.016, "Stahl")
side_box(0, 2.62, -16.1, 0.62, 0.15, 0.03, "Gold", 0.005); side_box(0, 2.62, -16.115, 0.57, 0.11, 0.02, "Lack_Schwarz", 0.0)
# Schornstein mit Kupferkragen, Dampfdom, Pfeifen, Sicherheitsventil
lathe("Sch", (0, 2.95, -15.2), [(0.46, 0), (0.36, 0.1), (0.3, 0.22), (0.27, 0.55), (0.28, 0.82), (0.24, 0.82), (0.23, 0.3)], "Lack_Schwarz", 32); lathe("Schk", (0, 3.77, -15.2), [(0.28, 0), (0.33, 0.04), (0.38, 0.12), (0.37, 0.17), (0.3, 0.2), (0.24, 0.2), (0.24, 0.0)], "Kupfer", 32)
lathe("Sv", (0, 3.02, -12.0), [(0.42, 0), (0.34, 0.06), (0.25, 0.2), (0.2, 0.45), (0.21, 0.52), (0.17, 0.56), (0.13, 0.5)], "Gold", 28)
for x in (-0.14, 0.14): lathe("Pf", (x, 3.18, -8.0), [(0.03, 0), (0.03, 0.12), (0.07, 0.15), (0.07, 0.32), (0.05, 0.36), (0.02, 0.42), (0, 0.43)], "Gold", 14)
for sx in (-1, 1):
    tube("Hr", [(sx * 1.2, 2.55, -7.9)] + [(sx * (1.2 - 0.02 * i), 2.55 - 0.01 * i, -8.6 - 0.9 * i) for i in range(8)] + [(sx * 0.9, 2.55, -15.9), (0, 3.0, -15.98)][:1], 0.018, "Stahl", 8)
    tube("Dr", [(sx * 1.04, 1.6, -13.9), (sx * 1.14, 1.2, -14.3), (sx * 1.18, 0.65, -14.6)], 0.09, "Kupfer", 12)
    # Umlauf mit Radkästen und Namensschild
    lb = prism("Um", (sx * 1.2, 0, -11.9), "x", [(-4.3, 0.62), (-4.3, 0.7), (4.3, 0.7), (4.3, 0.62)], 0.5, "Lack_Schwarz"); side_box(sx * 1.45, 0.62, -11.9, 0.03, 0.16, 8.6, "Lack_Rot", 0.0); side_box(sx * 1.468, 0.62, -11.9, 0.01, 0.02, 8.6, "Gold", 0)
    for z in (-8.95, -11.15, -13.35):
        sp = prism("Ks", (sx * 1.2, 0.68, z), "x", [(math.cos(a) * 0.96, max(0, math.sin(a) * 0.96 - 0.62)) for a in [math.pi * i / 22 for i in range(23)] if math.sin(a) * 0.96 > 0.6], 0.42, "Lack_Schwarz")
        wheel(sx * 0.78, z, 0.92, 18, "Lack_Rot", 0.13)
        lathe_x("Kz", (sx * 0.9, RAIL + 0.92 - 0.26, z), [(0.1, 0), (0.1, 0.1), (0.06, 0.12), (0.06, 0.26), (0, 0.27)], "Stahl", sx, 16)
    yk = RAIL + 0.92 - 0.26
    r0 = prism("Ku", (sx * 1.08, yk - 0.06, -11.15), "x", [(-2.3, 0), (-2.3, 0.12), (2.3, 0.12), (2.3, 0)], 0.05, "Stahl"); bevel(r0, 0.012, 1)
    for z in (-8.95, -11.15, -13.35): lathe_x("Kl", (sx * 1.05, yk, z), [(0.14, 0), (0.15, 0.03), (0.15, 0.06), (0.12, 0.08), (0, 0.08)], "Stahl", sx, 20)
    tr = prism("Ts", (sx * 1.15, 0, -12.8), "x", [(-1.95, yk + 0.05 + 0.1), (1.65, yk - 0.05), (1.65, yk + 0.05), (-1.95, yk + 0.05 + 0.2)], 0.05, "Stahl") if False else tube("Ts", [(sx * 1.17, yk, -11.15), (sx * 1.17, yk + 0.2, -13.6)], 0.045, "Stahl", 8); tube("Ks", [(sx * 1.17, yk + 0.2, -13.6), (sx * 1.17, yk + 0.22, -14.3)], 0.04, "Stahl", 10)
    side_box(sx * 1.17, yk + 0.38, -13.7, 0.08, 0.06, 1.3, "Stahl"); side_box(sx * 1.17, yk + 0.05, -13.7, 0.08, 0.06, 1.3, "Stahl"); side_box(sx * 1.17, yk + 0.21, -13.6, 0.12, 0.3, 0.26, "Stahl", 0.02)
    lathe_z("Zy", (sx * 1.2, 0.2, -14.3), [(0.3, 0), (0.33, 0.02), (0.33, 0.08), (0.29, 0.1), (0.29, 0.95), (0.33, 0.97), (0.33, 1.03), (0.3, 1.05), (0.12, 1.08), (0, 1.09)], "Lack_Rot", -1, 28)
    for z in (-14.42, -15.35): lathe_z("Zr", (sx * 1.2, 0.2, z), [(0.29, 0), (0.3, 0.004), (0.3, 0.03), (0.29, 0.034)], "Gold", -1, 28)
    for z in (-14.35, -15.75): wheel(sx * 0.74, z, 0.44, 10, "Lack_Rot", 0.1)
    side_box(sx * 1.0, -0.1, -15.0, 0.06, 0.3, 2.4, "Lack_Schwarz")
    lathe_z("Pf", (sx * 0.95, 0.35, -16.36), [(0.15, 0), (0.15, 0.05), (0.09, 0.07), (0.09, 0.3), (0.21, 0.31), (0.23, 0.35), (0.15, 0.39), (0, 0.4)], "Stahl", -1, 24)
    # Stirnlampen
    lathe_z("La", (sx * 0.72, 1.06, -16.3), [(0.12, 0), (0.13, 0.02), (0.13, 0.16), (0.15, 0.17), (0.15, 0.2), (0.12, 0.2), (0.11, 0.17)], "Lack_Schwarz", -1, 20); lathe_z("Lg", (sx * 0.72, 1.06, -16.46), [(0.11, 0), (0.08, 0.03), (0, 0.045)], "Lampe", -1, 18); tube("Lb", [(sx * 0.72 - 0.06, 1.18, -16.38), (sx * 0.72 - 0.04, 1.28, -16.38), (sx * 0.72 + 0.04, 1.28, -16.38), (sx * 0.72 + 0.06, 1.18, -16.38)], 0.01, "Lack_Schwarz", 6)
prism("Mb", (0, 0.68, -15.6), "z", [(1.42, 0), (1.42, 0.05), (-1.42, 0.05), (-1.42, 0)], 1.6, "Lack_Schwarz")
side_box(0, 0.4, -16.28, 2.9, 0.6, 0.12, "Lack_Rot", 0.02); side_box(0, 0.72, -16.35, 2.8, 0.03, 0.02, "Gold", 0); side_box(0, 0.08, -16.35, 2.8, 0.03, 0.02, "Gold", 0)
tube("Kp", [(0, 0.35, -16.35), (0, 0.32, -16.55), (0, 0.12, -16.58), (0, 0.05, -16.5)], 0.035, "Stahl", 8)
side_box(0, 0.05, -11.5, 1.1, 0.7, 8.4, "Lack_Schwarz", 0.02); side_box(0, 0.9, -11.8, 1.2, 0.8, 6.0, "Lack_Schwarz", 0.02)
# Namensschild über dem mittleren Radkasten (Bogen) und Kopfschild vorn
for sx in (-1, 1):
    nb = prism("Nb", (sx * 1.44, 0.72, -11.15), "x", [(math.cos(a) * 1.15, math.sin(a) * 1.15 - 0.72) for a in [math.radians(50 + 80 * i / 14) for i in range(15)]] + [(math.cos(a) * 0.98, math.sin(a) * 0.98 - 0.72) for a in [math.radians(130 - 80 * i / 14) for i in range(15)]], 0.03, "Gold")
prism("Ks", (0, 3.0, -16.12), "z", [(-0.75, 0.0), (0.75, 0.0), (0.72, 0.16), (0.4, 0.27), (0, 0.31), (-0.4, 0.27), (-0.72, 0.16)], 0.03, "Gold"); prism("Ks2", (0, 3.03, -16.14), "z", [(-0.7, 0.0), (0.7, 0.0), (0.67, 0.12), (0.38, 0.21), (0, 0.25), (-0.38, 0.21), (-0.67, 0.12)], 0.02, "Lack_Rot")
for x in (-0.4, 0.4): side_box(x, 2.95, -16.08, 0.03, 0.12, 0.06, "Lack_Schwarz")
prop("Lok")
export(OUT)
