# Eingang zum Büro des Schulleiters: gotisches Prunkportal mit goldenem Phönix → assets/env/portal.glb
# Ursprung: Boden vor der Wand, Wandfläche z = 0, Tür (1,2 × 2,4 mit eigenem Rahmen) in der Mitte
import sys, os; HIER = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HIER)
exec(compile(open(os.path.join(HIER, "benv.py"), encoding="utf-8").read(), "benv", "exec"))
random.seed(7); S, G, T = "Stein_Trim", "Gold", "Skulptur"
B = lambda x, y, z, w, h, d, m, b=0.02: box("b", (x, y, z), (w, h, d), m, b)
def ei(x, y, z, r, m, s=(1, 1, 1), dreh=0.0, sub=2):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r); bmesh.ops.scale(bm, vec=Vector((s[0], s[2], s[1])), verts=bm.verts)
    bmesh.ops.rotate(bm, cent=Vector((0, 0, 0)), matrix=Matrix.Rotation(dreh, 3, "Y"), verts=bm.verts); o = obj("ei", bm, m); o.location = V(x, y, z); smooth_by_angle(o, 60); return o
def spitz(w, y0, n=22, k=1.45):      # Spitzbogen: halbe Breite w, Kämpfer y0; Radius k*w
    R = w * k; c = R - w; ap = math.sqrt(R * R - c * c); a1 = math.acos(c / R); l = []
    for i in range(n + 1): a = a1 * i / n; l.append((c * -1 + R * math.cos(a), y0 + R * math.sin(a)))
    return l + [(-x, y) for x, y in reversed(l[:-1])], y0 + ap
Y0 = 2.62
# Rückwand der Laibung: Fläche mit Spitzbogen, Aussparung für die Tür
pts, top = spitz(1.12, Y0); pr_ = prism("tym", (0, 0, 0.0), "z", [(1.12, 2.0), *pts, (-1.12, 2.0)], 0.10, "Stein_Dunkel")
o = B(-1.03, 1.0, 0.05, 0.18, 2.0, 0.10, "Stein_Dunkel", 0); o = B(1.03, 1.0, 0.05, 0.18, 2.0, 0.10, "Stein_Dunkel", 0)
# Bogenläufe: drei Wülste mit Hohlkehlen, dazwischen Goldstab
for k, (w, z, r) in enumerate(((1.16, 0.16, 0.055), (1.27, 0.24, 0.045), (1.38, 0.30, 0.07), (1.50, 0.22, 0.05))):
    p, _ = spitz(w, Y0); tube("wulst", [(x, y, z) for x, y in p], r, G if k == 1 else S, 10)
    for s in (-1, 1):      # Dienste (Säulchen) darunter
        if k == 1:
            lathe("ds", (s * w, 0.34, z), [(r * .8, 0), (r * .8, Y0 - 0.62)], S, 12)
        else:
            lathe("ds", (s * w, 0.0, z), [(r * 1.9, 0), (r * 1.9, 0.12), (r * 1.4, 0.18), (r * 1.7, 0.24), (r, 0.32), (r, Y0 - 0.34), (r * 1.3, Y0 - 0.32), (r, Y0 - 0.28), (r * 1.2, Y0 - 0.2), (r * 1.9, Y0 - 0.08), (r * 1.9, Y0)], S, 14)
            for q in range(6): a = q * math.pi / 3; ei(s * w + math.cos(a) * r * 1.35, Y0 - 0.15, z + math.sin(a) * r * 1.35, 0.03, S, (1, 1.6, 1), 0, 1)
pa, _ = spitz(1.56, Y0); pi_, _ = spitz(1.12, Y0)      # Mauerstärke zwischen den Wülsten
bm = bmesh.new(); L = [(p, z) for p, z in ((pi_, 0.10), (spitz(1.22, Y0)[0], 0.12), (spitz(1.33, Y0)[0], 0.20), (spitz(1.45, Y0)[0], 0.20), (pa, 0.16), (pa, 0.0))]
vv = [[bm.verts.new(V(x, y, z)) for x, y in [(p[0][0], 0.3)] + p + [(p[-1][0], 0.3)]] for p, z in L]
for a, b in zip(vv, vv[1:]):
    for i in range(len(a) - 1): bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("kehle", bm, S); smooth_by_angle(o, 30)
if sum(p.normal.y for p in o.data.polygons) > 0: o.data.flip_normals()
for s in (-1, 1): B(s * 1.34, 0.17, 0.2, 0.56, 0.34, 0.44, S, 0.03); B(s * 1.34, Y0 + 0.02, 0.18, 0.54, 0.09, 0.42, S, 0.02)
# Wimperg (Giebel) mit Krabben, Kreuzblume, Maßwerkkreis
gx, gy, gt = 1.66, Y0 + 0.55, 5.85; n = 9; la = math.hypot(gx, gt - gy); wi = math.atan2(gt - gy, gx)
for s in (-1, 1):
    o = box("gb", (0, 0, 0), (la + 0.06, 0.15, 0.26), S, 0.03); o.rotation_euler = (0, s * wi, 0); o.location = V(s * gx / 2, (gy + gt) / 2, 0.15)
    for k in range(1, n):
        t = k / n; x = s * gx * (1 - t); y = gy + (gt - gy) * t; nx, ny = s * math.sin(wi), math.cos(wi)
        ei(x + nx * 0.13, y + ny * 0.13, 0.15, 0.075, S, (1, 1.25, 1), 0, 1); ei(x + nx * 0.21, y + ny * 0.21 + 0.03, 0.17, 0.045, S, (1, 1, 1), 0, 1)
prism("gw", (0, 0, 0.0), "z", [(-gx, gy), (gx, gy), (0, gt)], 0.07, S)
cy = 4.95; tube("mk", [(math.cos(a) * 0.27, cy + math.sin(a) * 0.27, 0.12) for a in [2 * math.pi * i / 28 for i in range(28)]], 0.035, S, 8, True); ei(0, cy, 0.09, 0.2, "Bleiglas", (1, 1, 0.25))
for i in range(6): a = i * math.pi / 3 + math.pi / 6; tube("mw", [(math.cos(a) * 0.07, cy + math.sin(a) * 0.07, 0.15), (math.cos(a) * 0.25, cy + math.sin(a) * 0.25, 0.14)], 0.016, G, 6)
lathe("kb", (0, gt - 0.05, 0.15), [(0, 0), (0.08, 0.02), (0.05, 0.16), (0.09, 0.2), (0.04, 0.26), (0.03, 0.4), (0.06, 0.46), (0, 0.56)], S, 12)
for k in range(4): a = k * math.pi / 2; ei(math.cos(a) * 0.12, gt + 0.27, 0.15 + math.sin(a) * 0.1, 0.07, S, (1.1, 0.8, 1.1), 0, 1)
# Strebepfeiler mit Fialen
for s in (-1, 1):
    x = s * 1.76; B(x, 1.55, 0.17, 0.30, 3.1, 0.34, S, 0.03); B(x, 0.2, 0.2, 0.38, 0.4, 0.42, S, 0.03); B(x, 3.12, 0.17, 0.38, 0.1, 0.42, S, 0.02); B(x, 3.62, 0.16, 0.24, 0.95, 0.28, S, 0.02); B(x, 4.12, 0.16, 0.32, 0.08, 0.36, S, 0.02)
    for (yy, h_) in ((1.75, 1.5), (3.62, 0.62)):      # Blendnischen
        p, _ = spitz(0.075, yy + h_ / 2 - 0.12, 8); tube("bn", [(x + 0.075, yy - h_ / 2, 0.345 if yy < 3 else 0.305), *[(x + a, b, 0.345 if yy < 3 else 0.305) for a, b in p], (x - 0.075, yy - h_ / 2, 0.345 if yy < 3 else 0.305)], 0.014, S, 6)
    lathe("sp", (x, 4.16, 0.16), [(0.17, 0), (0.10, 0.45), (0.02, 1.15), (0.06, 1.2), (0.02, 1.28), (0, 1.36)], S, 4)
    for k in range(3):
        for q in range(4): a = q * math.pi / 2; r_ = 0.13 - k * 0.035; ei(x + math.cos(a) * r_, 4.4 + k * 0.28, 0.16 + math.sin(a) * r_, 0.035, S, (1, 1.3, 1), 0, 1)
# ---- Phönix (Gold) im Bogenfeld, darunter Flammen ----
py = 3.42; pz = 0.14
ei(0, py, pz + 0.05, 0.15, G, (0.9, 1.5, 0.8), 0.0, 3); ei(0.01, py + 0.17, pz + 0.08, 0.10, G, (0.9, 1.5, 0.85), 0.25, 3); ei(-0.035, py + 0.31, pz + 0.10, 0.075, G, (1.05, 1, 0.9), 0, 3)      # Rumpf, Hals, Kopf
o = cyl("sch", (0, 0, 0), 0.022, 0.09, G, 8, 0.002); o.rotation_euler = (0, -1.9, 0); o.location = V(-0.085, py + 0.305, pz + 0.10); ei(-0.05, py + 0.325, pz + 0.145, 0.012, "Schwarz", (1, 1, 1), 0, 1)
for k in range(3): ei(0.0 + 0.022 * k, py + 0.40 + 0.012 * (1 - abs(k - 1)), pz + 0.085, 0.045, G, (0.22, 1, 0.25), 0.3 + 0.35 * k, 2)      # Schopf
for s in (-1, 1):
    for reihe, (n_, l0, l1, zz) in enumerate(((10, 0.42, 0.74, 0.0), (8, 0.27, 0.44, 0.03), (6, 0.16, 0.25, 0.055))):
        for k in range(n_):
            t = k / (n_ - 1); w_ = 1.95 - 1.62 * t; le = l0 + (l1 - l0) * math.sin(math.pi * (0.25 + 0.6 * (1 - t))); bx = s * (0.09 + 0.26 * (1 - t) ** 0.8); by = py + 0.06 + 0.16 * (1 - t); a = s * (math.pi / 2 - (0.12 + 1.28 * (1 - t)))
            dx, dy = math.sin(a), math.cos(a); ei(bx + dx * le / 2, by + dy * le / 2, pz + zz + 0.01 * (k % 2), le / 2, G, (0.20 + 0.07 * reihe, 1, 0.10), a, 2)
    for k in range(4): a = s * (math.pi - 0.16 - 0.2 * k); le = 0.52 - 0.05 * k; ei(s * 0.03 + math.sin(a) * le / 2, py - 0.13 + math.cos(a) * le / 2, pz + 0.02, le / 2, G, (0.17, 1, 0.11), a, 2)      # Schwanz
    for k in range(7):      # Flammenkranz: Zungen verschieden hoch, unten ineinander
        h_ = (0.16, 0.22, 0.15, 0.20, 0.13, 0.17, 0.10)[k]; xx = s * (0.10 + 0.13 * k); ei(xx, 2.84 + h_ * 0.55, pz - 0.02, h_, G, (0.38, 1, 0.3), s * (0.25 if k % 2 else -0.15), 2); ei(xx + s * 0.05, 2.84 + h_ * 0.3, pz, h_ * 0.6, G, (0.4, 1, 0.35), s * (-0.3 if k % 2 else 0.35), 2)
    B(s * 0.5, 2.80, pz - 0.03, 1.02, 0.05, 0.07, G, 0.012)
# goldene Sterne im Feld
for x, y, r_ in ((-0.62, 4.0, 0.03), (0.62, 4.0, 0.03), (0, 4.12, 0.045), (-0.3, 4.2, 0.02), (0.3, 4.2, 0.02), (-0.86, 3.25, 0.02), (0.86, 3.25, 0.02)):
    for q in range(4): ei(x, y, 0.105, r_ * 1.6, G, (0.22, 1, 0.18), q * math.pi / 4, 1)
prop("Schulleiter_Portal")
export(os.path.join(HIER, "..", "assets", "env", "portal.glb"))
