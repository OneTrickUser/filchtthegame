# Ländereien → assets/env/land.glb (Schlossfassade, Hagrids Hütte, Gewächshaus, Eulerei, Bootshaus, Tribüne, Torring, Bank, Schild, Kürbisse, Schneemann …)
# Die Schloss_*-Teile stehen in Weltkoordinaten der Ländereien (Ursprung = 0,0,0), passend zu den Kollidern in grounds.gd.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "land.glb")
random.seed(23)
R = random.uniform
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
W_, T_, D_ = "Schloss_Wand", "Schloss_Trim", "Schloss_Dach"
def at(objs, p, yaw=0.0):
    # Teile, die um den Ursprung gebaut sind, drehen und verschieben
    bpy.context.view_layer.update(); M4 = Matrix.Translation(V(*p)) @ Matrix.Rotation(yaw, 4, "Z")
    for o in objs: o.matrix_world = M4 @ o.matrix_world
    return objs
def since(n): return [o for o in SC.collection.objects if o.name not in n]
def names(): return set(o.name for o in SC.collection.objects)
def boxes(L, mat, bev=0.0):
    # viele Kästen als ein Mesh: (x, y, z, w, h, d[, yaw])
    bm = bmesh.new()
    for q in L:
        r = bmesh.ops.create_cube(bm, size=1.0); v = r["verts"]; bmesh.ops.scale(bm, vec=Vector((q[3], q[5], q[4])), verts=v)
        if len(q) > 6: bmesh.ops.rotate(bm, cent=Vector((0, 0, 0)), matrix=Matrix.Rotation(q[6], 3, "Z"), verts=v)
        bmesh.ops.translate(bm, vec=V(q[0], q[1], q[2]), verts=v)
    o = obj("bs", bm, mat)
    if bev: bevel(o, bev, 1)
    return o
def ring(w, s, t, depth, z, mat, R_=None, n=10):
    # Spitzbogen-Rahmen (Bogen + Gewände), Dicke t nach außen, Mitte bei Tiefe z
    R_ = R_ or w * 0.85; a = arch_pts(w, s, R_, n); b = arch_pts(w + 2 * t, s, R_ + t, n); bm = bmesh.new(); F = lambda P, d: [bm.verts.new(V(x, y, z + d)) for x, y in P]
    A, Bb, C, D = F(a, depth / 2), F(b, depth / 2), F(b, -depth / 2), F(a, -depth / 2)
    for i in range(len(a) - 1):
        for P, Q in ((A, Bb), (Bb, C), (C, D), (D, A)): bm.faces.new((P[i], P[i + 1], Q[i + 1], Q[i]))
    for i in (0, len(a) - 1): bm.faces.new((A[i], Bb[i], C[i], D[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); return obj("ri", bm, mat)
TPL = {}
def lancet(p, yaw, w, h, warm=True):
    # großes Maßwerkfenster vor der Wand (Wandfläche = Tiefe 0)
    k = (w, h, warm)
    if k not in TPL:
        n = names(); s = h * 0.66; a = apex(w, s)
        prism("gl", (0, 0, 0.02), "z", arch_pts(w, s), 0.02, "Bleiglas" if warm else "Bleiglas_Dunkel", uv=True); ring(w, s, 0.10, 0.16, 0.06, T_); ring(w + 0.2, s, 0.16, 0.30, 0.10, T_); ring(w + 0.52, s, 0.10, 0.46, 0.16, T_)
        m = 1 if w < 1.0 else 2 if w < 2 else 3
        for i in range(m): x = -w / 2 + w * (i + 1) / (m + 1); B(x, s * 0.52, 0.07, 0.07, s * 1.04, 0.12, T_, 0.012)
        sub = w / (m + 1)
        for i in range(m + 1): x = -w / 2 + sub * (i + 0.5); q = ring(sub * 0.86, s * 0.94, 0.04, 0.10, 0.07, T_, n=5); q.location.x += x
        B(0, s * 0.5, 0.07, w, 0.06, 0.11, T_, 0.01)
        if w > 1.2:
            c = tube("ro", [(math.cos(i * math.pi / 8) * w * 0.17, s + (a - s) * 0.50 + math.sin(i * math.pi / 8) * w * 0.17, 0.07) for i in range(16)], 0.045, T_, 6, True)
            for i in range(4): t = i * math.pi / 2 + math.pi / 4; tube("ro", [(math.cos(t) * w * 0.17, s + (a - s) * 0.5 + math.sin(t) * w * 0.17, 0.07), (0, s + (a - s) * 0.5, 0.07)], 0.022, T_, 5)
        B(0, -0.08, 0.16, w + 0.9, 0.16, 0.48, T_, 0.03); B(0, -0.24, 0.09, w + 0.6, 0.18, 0.26, T_, 0.03)
        TPL[k] = join(since(n), "tpl%d" % len(TPL)); TPL[k].hide_render = True; CUT.objects.link(TPL[k]); SC.collection.objects.unlink(TPL[k])
    o = TPL[k].copy(); o.data = TPL[k].data.copy(); link(o); o.hide_render = False; o.location = V(*p); o.rotation_euler = (0, 0, yaw); return o
CORN = [(-0.05, 0), (0.05, 0), (0.09, 0.07), (0.22, 0.16), (0.26, 0.18), (0.26, 0.3), (-0.05, 0.36)]
def ledge(a, b, y, out, k=1.0, mat=T_):
    # Gesims zwischen a und b (x, z); out = Richtung nach außen
    bm = bmesh.new(); E = [[bm.verts.new(V(p[0] + out[0] * d * k, y + h * k, p[1] + out[1] * d * k)) for d, h in CORN] for p in (a, b)]; n = len(CORN)
    for i in range(n): bm.faces.new((E[0][i], E[0][(i + 1) % n], E[1][(i + 1) % n], E[1][i]))
    bm.faces.new(E[0][::-1]); bm.faces.new(E[1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); return obj("le", bm, mat)
def zinnen(a, b, y, mat=W_):
    a, b = Vector((a[0], a[1])), Vector((b[0], b[1])); d = b - a; L = d.length; n = max(1, int(L / 2.0)); yaw = math.atan2(-d.y, d.x); u = d / L
    boxes([(*(lambda q: (q.x, y + 0.35, q.y))((a + b) / 2), L, 0.7, 0.55, yaw)] + [((a + u * (L * (i + 0.5) / n)).x, y + 1.25, (a + u * (L * (i + 0.5) / n)).y, 1.15, 1.2, 0.55, yaw) for i in range(n)], mat, 0.04)
    boxes([((a + u * (L * (i + 0.5) / n)).x, y + 1.9, (a + u * (L * (i + 0.5) / n)).y, 1.3, 0.14, 0.75, yaw) for i in range(n)], T_, 0.03)
def dach(x0, x1, z0, z1, y0, rise, along, over=0.5, gauben=0, mat=D_):
    # Satteldach mit Schichten, First und Giebelmauern; along = Firstrichtung
    L = (x1 - x0 if along == "x" else z1 - z0) + 0.8; w = (z1 - z0 if along == "x" else x1 - x0); c = ((x0 + x1) / 2, (z0 + z1) / 2); n = names(); hw = w / 2 + over; ro = rise * hw / (w / 2)
    for s in (-1, 1):
        bm = bmesh.new(); P = [(s * hw, y0 + rise - ro), (0, y0 + rise), (0, y0 + rise - 0.3), (s * (hw - 0.2), y0 + rise - ro - 0.22)]; q = [[bm.verts.new(V(-L / 2 * e, y, z)) for z, y in P] for e in (-1, 1)]
        for i in range(4): bm.faces.new((q[0][i], q[0][(i + 1) % 4], q[1][(i + 1) % 4], q[1][i]))
        bm.faces.new(q[0]); bm.faces.new(q[1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); obj("da", bm, mat)
    for e in (-1, 1):
        prism("gi", (e * (L / 2 - 0.55), y0, 0), "x", [(-w / 2, 0), (w / 2, 0), (0, rise)], 0.7, W_)
        for s in (-1, 1): o = B(0, 0, 0, 0.5, 0.34, math.hypot(hw, ro) + 0.2, T_, 0.03); rot(o, x=s * math.atan2(ro, hw)); o.location = V(e * (L / 2 - 0.2), y0 + rise - ro / 2 + 0.1, s * hw / 2)
        lathe("kn", (e * (L / 2 - 0.2), y0 + rise + 0.1, 0), [(0.28, 0), (0.12, 0.3), (0.25, 0.6), (0.06, 1.0), (0, 1.7)], T_, 8)
    boxes([(-L / 2 + 0.8 + i * 1.0, y0 + rise + 0.08, 0, 0.9, 0.3, 0.4) for i in range(int(L - 1))], T_, 0.03)
    for k in range(gauben):
        t = -L / 2 + L * (k + 0.5) / gauben
        for s in ((1,) if along == "x" else (-1, 1)):
            m = names(); B(0, 0.9, -1.2, 1.7, 1.8, 2.8, W_, 0.02); lancet((0, 0.2, 0.2), 0, 0.8, 1.3, R(0, 1) < 0.7)
            for e in (-1, 1): o = B(0, 0, 0, 1.45, 0.14, 3.3, mat, 0.02); rot(o, z=-e * 0.85); o.location = V(e * 0.48, 2.25, -1.1)
            prism("gg", (0, 1.8, 0.15), "z", [(-0.85, 0), (0.85, 0), (0, 0.95)], 0.1, W_); at(since(m), (t, y0 + rise * 0.22, s * w / 2 * 0.80), 0 if s > 0 else math.pi)
    at(since(n), (c[0], 0, c[1]), 0 if along == "x" else math.pi / 2)
def turm(x, z, r, h, rh=None, wins=None, seg=32, fuss=-3.0):
    rh = rh or r * 2.5; pr = [(r * 1.12, fuss), (r * 1.10, 2.0), (r * 1.02, 2.8)]
    for y in (h * 0.36, h * 0.68): pr += [(r * (1.02 - 0.03 * y / h), y), (r + 0.22, y + 0.12), (r + 0.22, y + 0.4), (r * (1.01 - 0.03 * y / h), y + 0.55)]
    pr += [(r * 0.98, h - 1.9)]; lathe("tu", (x, 0, z), pr + [(0, h - 1.9)], W_, seg); kr = r + 0.75
    lathe("tk", (x, h - 1.0, z), [(r * 0.9, 0), (kr, 0), (kr + 0.08, 0.15), (kr, 0.35), (kr - 0.05, 1.7), (0, 1.7)], W_, seg); lathe("tl", (x, h + 0.62, z), [(kr - 0.2, 0), (kr + 0.12, 0), (kr + 0.12, 0.18), (kr - 0.2, 0.18)], T_, seg)
    nk = max(8, int(r * 5)); boxes([(x + math.cos(a) * (r + 0.35), h - 1.45, z + math.sin(a) * (r + 0.35), 0.34, 0.95, 0.8, math.pi / 2 - a) for a in [2 * math.pi * i / nk for i in range(nk)]], T_, 0.03)
    nz = max(7, int(r * 3)); boxes([(x + math.cos(a) * (kr - 0.2), h + 1.3, z + math.sin(a) * (kr - 0.2), 2 * math.pi * kr / nz * 0.56, 1.1, 0.45, math.pi / 2 - a) for a in [2 * math.pi * (i + 0.5) / nz for i in range(nz)]], W_, 0.03)
    e = kr - 0.5; lathe("td", (x, h + 0.8, z), [(e + 0.12, -0.12), (e + 0.1, 0.05), (e * 0.72, rh * 0.24), (e * 0.42, rh * 0.56), (e * 0.14, rh * 0.88), (0.05, rh)], D_, seg)
    lathe("ts", (x, h + 0.8 + rh - 0.2, z), [(0.16, 0), (0.2, 0.25), (0.05, 0.4), (0.04, 1.2), (0.14, 1.35), (0.03, 1.5), (0, 2.6)], "Eisen", 8)
    wins = wins if wins is not None else max(4, int(h / 5))
    for k in range(wins): a = 1.2 + k * 1.05 + R(-0.12, 0.12); y = 4.5 + (h - 9) * k / max(1, wins - 1); lancet((x + math.cos(a) * r * 0.985, y, z + math.sin(a) * r * 0.985), math.pi / 2 - a, 0.8, 1.9, R(0, 1) < 0.65)
def strebe(x, z, h, d=1.5, yaw=0.0):
    n = names(); B(0, 1.0, d / 2 - 0.1, 1.45, 2.0, d + 0.2, T_, 0.05); B(0, h * 0.24, d / 2 - 0.15, 1.2, h * 0.48, d, W_, 0.03)
    for y, dd in ((h * 0.48, d), (h * 0.86, d * 0.66)): prism("sk", (0, y, 0), "x", [(-dd + 0.02, 0), (0.05, 0), (0.05, dd * 0.75), (-dd * 0.66, 0.22)], 1.24, T_)
    B(0, h * 0.62, d * 0.33 - 0.1, 1.0, h * 0.5, d * 0.66, W_, 0.03); at(since(n), (x, 0, z), yaw)
def fiale(x, y, z, h=3.2, b=0.62):
    B(x, y + h * 0.2, z, b, h * 0.4, b, T_, 0.03); B(x, y + h * 0.41, z, b * 1.3, 0.12, b * 1.3, T_, 0.02); lathe("fi", (x, y + h * 0.42, z), [(b * 0.62, 0), (b * 0.34, h * 0.26), (0.05, h * 0.58)], T_, 4)
    for s in range(3): lathe("fk", (x, y + h * (0.5 + s * 0.14), z), [(0.0, 0), (b * (0.52 - s * 0.1), 0.05), (0, 0.13)], T_, 8)
    lathe("fk", (x, y + h * 0.98, z), [(0, 0), (0.15, 0.08), (0.05, 0.16), (0.12, 0.26), (0, 0.36)], T_, 8)
# ================= Schloss Mitte (Hauptbau x −42…42, z −60…−46, 24 m) =================
B(0, 11, -53, 84, 26, 14, W_, 0.0); B(0, 0.6, -45.75, 85, 1.5, 0.9, T_, 0.06); ledge((-42, -46), (42, -46), 1.3, (0, 1), 0.8); ledge((-42, -46), (42, -46), 11.9, (0, 1), 1.2); ledge((-42, -46), (42, -46), 23.2, (0, 1), 1.8); zinnen((-42, -45.95), (42, -45.95), 23.8)
for x in range(-38, 39, 8):
    if abs(x) < 8: continue
    strebe(x, -46, 23.4); fiale(x, 23.6, -45.6, 4.4, 0.75)
for row in range(2):
    for i in range(16):
        x = -37.5 + i * 5.0
        if abs(x) < 7.4: continue
        d = min((abs(x - q), q) for q in range(-38, 39, 8) if abs(q) >= 8)
        if d[0] < 1.75: x = d[1] + (1.9 if x >= d[1] else -1.9)
        lancet((x, (3.0, 13.6)[row], -46.0), 0, 1.7 if row else 1.5, (6.6, 5.6)[row], R(0, 1) < (0.62 if row else 0.75))
dach(-42, 42, -60, -46.6, 24.0, 8.5, "x", 0.2, 9)
for x in (-31, -14.5, 17, 33): B(x, 31.5, -54.5, 1.6, 5.5, 1.1, "Ziegel_Dunkel", 0.03); B(x, 34.2, -54.5, 1.9, 0.3, 1.4, T_, 0.04); [lathe("sc", (x + q, 34.3, -54.5), [(0.24, 0), (0.2, 0.7), (0.24, 0.8), (0, 0.8)], "Ziegel_Hell", 12) for q in (-0.45, 0.45)]
prop("Schloss_Mitte")
# ================= Torturm mit Portal und Uhr =================
B(0, 18.5, -51.7, 14, 41, 12.6, W_, 0.0)
for y, k in ((9.9, 1.2), (19.6, 1.2), (26.0, 1.2), (36.9, 2.0)):
    ledge((-7, -45.4), (7, -45.4), y, (0, 1), k); ledge((-7, -58), (-7, -45.4), y, (-1, 0), k); ledge((7, -58), (7, -45.4), y, (1, 0), k)
zinnen((-7, -45.35), (7, -45.35), 37.6); zinnen((-7.02, -57.8), (-7.02, -45.6), 37.6); zinnen((7.02, -57.8), (7.02, -45.6), 37.6); zinnen((-7, -58), (7, -58), 37.6)
for sx in (-1, 1):
    for sz in (-45.7, -57.7): turm(sx * 6.9, sz, 1.15, 40.5, 5.6, 0, 16, 10.0 if sz > -50 else -3)
    lathe("ko", (sx * 6.9, 7.2, -45.7), [(0.1, 0), (0.45, 0.7), (0.85, 1.5), (1.25, 2.9)], T_, 16)
o = lathe("hd", (0, 38.4, -51.7), [(8.0, 0), (4.6, 6.2), (0.5, 14.5), (0, 14.5)], D_, 4); o.rotation_euler = (0, 0, math.pi / 4); o.scale = (1.0, 0.92, 1); lathe("ts", (0, 52.6, -51.7), [(0.4, 0), (0.45, 0.4), (0.1, 0.9), (0.06, 2.6), (0.3, 2.9), (0.05, 3.2), (0, 5.0)], "Eisen", 10)
lancet((0, 20.6, -45.4), 0, 2.2, 5.0)
for sx in (-1, 1): lancet((sx * 3.9, 20.9, -45.4), 0, 1.1, 3.9); lancet((sx * 4.2, 10.9, -45.4), 0, 1.0, 3.2)
# Uhr: Ø 6,4 m
cylx("uh", (0, 31.6, -45.32), 3.45, 0.3, T_, "z", 48, 0.05); cylx("uz", (0, 31.6, -45.16), 3.0, 0.06, "Zifferblatt", "z", 48); tube("ur", [(math.cos(i * math.pi / 24) * 3.05, 31.6 + math.sin(i * math.pi / 24) * 3.05, -45.12) for i in range(48)], 0.14, "Messing", 10, True); tube("ur", [(math.cos(i * math.pi / 24) * 1.95, 31.6 + math.sin(i * math.pi / 24) * 1.95, -45.12) for i in range(48)], 0.03, "Eisen", 6, True)
def zeig(a, r0, r1, w, d=0.05, z=-45.1, m="Eisen"): o = box("z", (0, 0, 0), (w, r1 - r0, d), m, 0.01); rot(o, z=-a); o.location = V(math.sin(a) * (r0 + r1) / 2, 31.6 + math.cos(a) * (r0 + r1) / 2, z)
for k in range(12):
    a = k * math.pi / 6; N = {0: 4, 1: 1, 2: 2, 3: 3, 4: 3, 5: 2, 6: 3, 7: 4, 8: 4, 9: 3, 10: 2, 11: 3}[k]
    for j in range(N): zeig(a + (j - (N - 1) / 2) * 0.052, 2.15, 2.72, 0.06)
for k in range(60): zeig(k * math.pi / 30, 2.8, 2.9, 0.03)
prop("Schloss_Tor_Turm")
zeig(0.35, -0.6, 1.75, 0.2, 0.05, -45.02); zeig(0.35, 1.6, 2.0, 0.34, 0.04, -45.02); cylx("na", (0, 31.6, -45.0), 0.2, 0.16, "Messing", "z", 20); zeig(1.72, -0.7, 2.65, 0.12, 0.05, -44.97); prop("Schloss_Zeiger")
# Portal: gestaffelte Bögen, zwei Türflügel, Wimperg
for i in range(5): ring(4.7 + i * 0.44, 4.1, 0.22, 0.5 + i * 0.05, -45.25 + i * 0.13, T_ if i % 2 == 0 else W_, None, 16)
prism("po", (0, 0, -45.36), "z", arch_pts(4.8, 4.1), 0.05, "Russ")
for sx in (-1, 1):
    full = arch_pts(4.6, 4.0, None, 16); half = [(x, y) for x, y in full if x * sx >= 0.03]; top = apex(4.6, 4.0); half = ([(0.03 * sx, 0)] + half + [(0.03 * sx, top - 0.05)]) if sx > 0 else ([(0.03 * sx, top - 0.05)] + half[::-1] + [(0.03 * sx, 0)])[::-1]
    pts = []; [pts.append(p) for p in sorted(set((round(a, 4), round(b, 4)) for a, b in half), key=lambda p: math.atan2(p[1] - 2.5, p[0] - sx * 1.1))]; prism("tb", (0, 0.6, -45.2), "z", pts, 0.16, "Holz_Tuer")
    for k in range(1, 6): B(sx * k * 0.38, 0.6 + 2.35, -45.11, 0.02, 4.4, 0.02, "Russ", 0)
    for y in (1.3, 2.9, 4.4):
        B(sx * 1.15, 0.6 + y, -45.09, 2.0, 0.13, 0.05, "Eisen", 0.012)
        for q in range(5): o = lathe("ni", (0, 0, 0), [(0.05, 0), (0.035, 0.035), (0, 0.045)], "Eisen", 8); rot(o, x=math.pi / 2); o.location = V(sx * (0.35 + 0.4 * q), 0.6 + y, -45.07)
    tube("rg", [(sx * 0.42 + math.cos(i * math.pi / 8) * 0.17, 2.0 + math.sin(i * math.pi / 8) * 0.17, -45.02) for i in range(16)], 0.028, "Messing", 8, True); cylx("rp", (sx * 0.42, 2.18, -45.06), 0.09, 0.06, "Messing", "z", 14)
    B(sx * 4.0, 5.0, -44.95, 0.95, 10.0, 0.95, W_, 0.03); B(sx * 4.0, 0.9, -44.9, 1.15, 1.8, 1.05, T_, 0.05); B(sx * 4.0, 6.9, -44.9, 1.1, 0.25, 1.05, T_, 0.04); fiale(sx * 4.0, 9.9, -44.95, 4.0, 0.7)
    o = B(0, 0, 0, 5.2, 0.4, 0.75, T_, 0.05); rot(o, z=-sx * 0.86); o.location = V(sx * 1.95, 9.9, -45.05)
prism("wi", (0, 8.0, -45.25), "z", [(-3.5, 0), (3.5, 0), (3.5, 0.2), (0, 4.0), (-3.5, 0.2)], 0.3, W_); lathe("wk", (0, 11.9, -45.05), [(0.4, 0), (0.15, 0.3), (0.42, 0.75), (0.12, 1.1), (0.3, 1.4), (0, 1.8)], T_, 8)
cylx("wp", (0, 9.45, -45.08), 0.95, 0.12, T_, "z", 28, 0.03); prism("ws", (0, 8.75, -44.98), "z", [(-0.55, 1.3), (-0.55, 0.6), (-0.38, 0.28), (0, 0.0), (0.38, 0.28), (0.55, 0.6), (0.55, 1.3)], 0.1, "Messing"); B(0, 9.45, -44.92, 0.05, 1.1, 0.03, "Eisen", 0); B(0, 9.5, -44.92, 1.0, 0.05, 0.03, "Eisen", 0)
B(0, 13.4, -45.32, 6.4, 1.3, 0.2, T_, 0.05); prop("Schloss_Portal")
# ================= Flügel und Ecktürme =================
for x0, x1, n in ((-75, -42, 6), (42, 95, 10)):
    B((x0 + x1) / 2, 8, -57, x1 - x0, 20, 14, W_, 0.0); B((x0 + x1) / 2, 0.6, -49.8, x1 - x0, 1.5, 0.8, T_, 0.06); ledge((x0, -50), (x1, -50), 1.3, (0, 1), 0.8); ledge((x0, -50), (x1, -50), 17.2, (0, 1), 1.6); zinnen((x0, -49.95), (x1, -49.95), 17.8); dach(x0, x1, -64, -50.6, 18.0, 7.0, "x", 0.2, max(3, n // 2))
    for i in range(n): lancet((x0 + 4 + i * 5.0, 4.6, -50.0), 0, 1.5, 6.4, R(0, 1) < 0.6)
    for i in range(n + 1): strebe(x0 + 1.5 + i * 5.0, -50, 17.0, 1.3) if x0 < x0 + 1.5 + i * 5.0 < x1 - 1 else None
prop("Schloss_Fluegel")
for t in ((-42, -52, 6.0, 32), (42, -52, 6.0, 32), (-75, -57, 5.0, 27), (95, -57, 5.0, 27)): turm(*t)
prop("Schloss_Ecktuerme")
# ================= Große Halle, hintere Türme, Mauern, Fels =================
B(11, 10, -79, 38, 24, 34, W_, 0.0); dach(-8, 30, -96, -62, 22.0, 15.0, "z", 0.6, 0)
for sx, x in ((-1, -8), (1, 30)):
    ledge((x, -96), (x, -62), 21.0, (sx, 0), 1.6)
    for i in range(6): lancet((x, 6.0, -92.0 + i * 5.4), sx * math.pi / 2, 1.9, 12.5, True)
    for i in range(7): strebe(x, -94.7 + i * 5.4, 21.0, 1.8, sx * math.pi / 2); fiale(x + sx * 0.8, 20.8, -94.7 + i * 5.4, 4.5, 0.8)
lancet((11, 23.5, -61.85), 0, 4.0, 8.5)
for t in ((-30, -88, 6.5, 54), (-55, -80, 4.5, 44), (40, -86, 3.6, 72), (70, -90, 5.5, 48), (10, -118, 8, 60), (-12, -140, 5, 50), (55, -125, 6, 40), (-45, -120, 5, 38), (90, -80, 4, 34), (-80, -78, 4.5, 30), (34.5, -88, 2.0, 58), (-36, -84, 2.4, 40), (16, -112, 2.6, 71)):
    n0 = names(); turm(*t, None, None, 24)
    if t[0] == 40:      # hier steht jetzt der begehbare Astronomieturm (tools/build_turm.py); erst bauen, dann weg, damit der Zufall gleich bleibt
        for o in since(n0): bpy.data.objects.remove(o)
for a, b, h in (((-30, -88), (-8, -80), 20), ((30, -80), (40, -86), 18), ((40, -86), (70, -90), 18), ((10, -118), (-12, -140), 22), ((10, -118), (55, -125), 20), ((-30, -88), (-55, -80), 16)):
    d = Vector((b[0] - a[0], b[1] - a[1])); yaw = math.atan2(-d.y, d.x); boxes([((a[0] + b[0]) / 2, h / 2 - 3, (a[1] + b[1]) / 2, d.length, h + 6, 4.0, yaw)], W_); nn = d.normalized(); q = (-nn.y * 1.8, nn.x * 1.8)
    for s in (-1, 1): zinnen((a[0] + q[0] * s, a[1] + q[1] * s), (b[0] + q[0] * s, b[1] + q[1] * s), h)
prop("Schloss_Hinten")
for x, z, rr, h, sd in ((-60, -95, 40, 10, 1), (10, -112, 50, 12, 5), (80, -95, 34, 9, 9), (-20, -150, 46, 14, 14)):
    bm = bmesh.new(); G = []; nu = 72
    for j in range(11):
        t = j / 10; row = []
        for i in range(nu): a = 2 * math.pi * i / nu; q = Vector((math.cos(a) * 2.2, math.sin(a) * 2.2, t * 1.5 + sd)); k = 1 + noise.noise(q) * 0.22 + noise.noise(q * 3.1) * 0.10 + noise.noise(q * 8) * 0.04; r = rr * (1.0 - 0.42 * t ** 1.6 if j < 10 else 0.0) * k; row.append(bm.verts.new(V(x + math.cos(a) * r, -3 + (h + 3) * min(1, t * 1.12) + noise.noise(q * 2.2) * 1.6 * (0.2 < t < 1), z + math.sin(a) * r * 0.72)))
        G.append(row)
    for j in range(10):
        for i in range(nu): bm.faces.new((G[j][i], G[j][(i + 1) % nu], G[j + 1][(i + 1) % nu], G[j + 1][i]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.001); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("fe", bm, "Fels_Gross"); smooth_by_angle(o, 45)
prop("Schloss_Fels")
# ================= Hagrids Hütte (Ursprung Mitte, Radius 3,6; Tür bei +z) =================
def stein_ring(r, y0, y1, reihen, aus=lambda a, y: False, mat="Stein_Bruch"):
    lathe("kern", (0, 0, 0), [(r - 0.16, y0 - 0.3), (r - 0.16, y1), (0, y1)], mat, 40); L = []
    for j in range(reihen):
        hh = (y1 - y0) / reihen; y = y0 + hh * (j + 0.5); a = R(0, 1)
        while a < R(0, 0) + 2 * math.pi + 0.0 + (a * 0):
            b = R(0.35, 0.72) / r
            if not aus(a + b / 2, y): L.append((math.cos(a + b / 2) * (r - 0.12 + R(-0.03, 0.04)), y, math.sin(a + b / 2) * (r - 0.12), b * r - 0.035, hh - 0.035, 0.30, math.pi / 2 - a - b / 2))
            a += b
            if a > 2 * math.pi + 1: break
    return boxes(L, mat, 0.03)
FEN = (0.5 - 2.32, 2.4 - 2.32, 3.8 - 2.32)
def loch(a, y):
    d = lambda q: abs((a - q + math.pi) % (2 * math.pi) - math.pi)
    return (d(math.pi / 2) < 0.27 and y < 2.7) or any(d(f) < 0.19 and 1.25 < y < 2.35 for f in FEN)
stein_ring(3.72, 0.0, 3.4, 11, loch)
for f in FEN:
    n = names(); prism("g", (0, -0.42, 0.0), "z", [(-0.45, 0), (0.45, 0), (0.45, 0.84), (-0.45, 0.84)], 0.02, "Bleiglas", uv=True); [B(x, y, 0.03, w, h, 0.16, "Holz_Balken", 0.015) for x, y, w, h in ((0, 0.46, 1.2, 0.13), (0, -0.46, 1.2, 0.11), (-0.5, 0, 0.12, 0.84), (0.5, 0, 0.12, 0.84), (0, 0, 0.05, 0.84), (0, 0.05, 0.9, 0.05))]; B(0, -0.58, 0.12, 1.3, 0.08, 0.32, "Holz_Balken", 0.02)
    for s in (-1, 1): [B(s * (0.68 + k * 0.15), 0, 0.08, 0.14, 1.0, 0.04, "Laden", 0.008) for k in range(3)]; B(s * 0.83, 0.3, 0.115, 0.42, 0.07, 0.03, "Laden", 0.006); B(s * 0.83, -0.3, 0.115, 0.42, 0.07, 0.03, "Laden", 0.006)
    at(since(n), (math.cos(f) * 3.66, 1.8, math.sin(f) * 3.66), math.pi / 2 - f)
# Tür
[B(-0.7 + 0.2 * k + 0.1, 1.22, 3.62, 0.192, 2.4, 0.09, "Holz_Tuer", 0.012) for k in range(7)]; [B(-0.12, y, 3.69, 1.15, 0.1, 0.03, "Eisen", 0.008) for y in (0.5, 1.95)]; B(-0.82, 1.28, 3.66, 0.2, 2.56, 0.3, "Holz_Balken", 0.03); B(0.82, 1.28, 3.66, 0.2, 2.56, 0.3, "Holz_Balken", 0.03); B(0, 2.66, 3.66, 2.1, 0.26, 0.34, "Holz_Balken", 0.04)
tube("gr", [(0.5 + math.cos(i * math.pi / 6) * 0.1, 1.15 + math.sin(i * math.pi / 6) * 0.1, 3.72) for i in range(12)], 0.018, "Eisen", 7, True); B(0, 0.09, 4.05, 1.9, 0.18, 0.85, "Stein", 0.04); B(0.1, 0.03, 4.75, 1.5, 0.1, 0.6, "Stein", 0.04)
# Reetdach mit Überstand, unregelmäßig
bm = bmesh.new(); G = []; nu = 56; PR = [(4.95, 2.78), (5.02, 2.98), (4.6, 3.45), (3.7, 4.35), (2.8, 5.2), (1.9, 6.05), (1.0, 6.85), (0.4, 7.25), (0.0, 7.4)]
for r, y in PR:
    G.append([bm.verts.new(V(math.cos(2 * math.pi * i / nu) * (r + noise.noise(Vector((math.cos(2 * math.pi * i / nu) * 3, math.sin(2 * math.pi * i / nu) * 3, y))) * 0.22 * (r > 0.1)), y + noise.noise(Vector((i * 0.45, y * 2, 4))) * 0.12 + 0.28 * max(0, math.sin(2 * math.pi * i / nu)) ** 8 * (r > 4.5), math.sin(2 * math.pi * i / nu) * (r + noise.noise(Vector((i * 0.4, 7, y))) * 0.14 * (r > 0.1)))) for i in range(nu)])
for j in range(len(PR) - 1):
    for i in range(nu): bm.faces.new((G[j][i], G[j][(i + 1) % nu], G[j + 1][(i + 1) % nu], G[j + 1][i]))
bm.faces.new(G[0]); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.002); bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=0.001); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("rd", bm, "Reet"); smooth_by_angle(o, 50)
if max(o.data.polygons, key=lambda f: f.center.z).normal.z < 0: o.data.flip_normals()
for k in range(18): a = 2 * math.pi * k / 18; o = B(0, 0, 0, 0.11, 0.13, 1.5, "Holz_Balken", 0.01); rot(o, y=math.pi / 2 - a); o.location = V(math.cos(a) * 4.1, 2.95, math.sin(a) * 4.1)
lathe("fi", (0, 7.2, 0), [(0.35, 0), (0.42, 0.12), (0.3, 0.3), (0.1, 0.55), (0, 0.75)], "Reet", 14)
# Schornstein (im lokalen System rechts hinten)
B(-1.75, 5.7, -1.5, 0.95, 4.6, 0.85, "Stein_Bruch", 0.05); B(-1.75, 7.95, -1.5, 1.15, 0.2, 1.05, "Stein", 0.04); cyl("sr", (-1.75, 8.0, -1.5), 0.22, 0.5, "Ziegel_Dunkel", 14, 0.19)
# Drumherum: Holzstapel, Fass, Eimer, Riesenstiefel, Armbrust am Haken
for r in range(4):
    for k in range(7 - r): a = 0.62 - 0.0 * r; o = cylx("sc", (0, 0, 0), R(0.085, 0.11), 0.9, "Rinde", "z", 9); o.rotation_euler = (o.rotation_euler[0], 0, math.pi / 2 - 2.55 + 0.02 * R(-1, 1)); p = (math.cos(2.55) * 4.15 - math.sin(2.55) * (k - (6 - r) / 2) * 0.22, 0.12 + r * 0.19, math.sin(2.55) * 4.15 + math.cos(2.55) * (k - (6 - r) / 2) * 0.22); o.location = V(*p)
lathe("fa", (1.95, 0, 3.55), [(0.27, 0), (0.33, 0.3), (0.34, 0.45), (0.33, 0.6), (0.28, 0.88), (0.25, 0.88), (0.25, 0.82), (0, 0.82)], "Holz_Fass", 22); [lathe("fr", (1.95, y, 3.55), [(q, 0), (q + 0.015, 0), (q + 0.015, 0.05), (q, 0.05)], "Eisen", 22) for y, q in ((0.12, 0.30), (0.42, 0.342), (0.72, 0.31))]
for s in (0, 0.28): lathe("st", (-1.55 - s, 0.17, 3.85 + s * 0.4), [(0.11, 0), (0.12, 0.2), (0.14, 0.48), (0.15, 0.5), (0.12, 0.5), (0.1, 0.2)], "Leder_Dunkel", 14); B(-1.55 - s, 0.1, 3.95 + s * 0.4, 0.21, 0.2, 0.42, "Leder_Dunkel", 0.07)
prop("Huette")
# ================= Kürbisse =================
def kuerbis(nm, r, rip, fl, sd):
    bm = bmesh.new(); nu, nv = 60, 22; G = []
    for j in range(nv + 1):
        t = math.pi * j / nv
        G.append([bm.verts.new(V(math.cos(a) * math.sin(t) * r * (1 - 0.13 * abs(math.sin(a * rip / 2)) ** 0.6 * 0 - 0.12 * (1 - abs(math.sin(a * rip / 2)) ** 0.7) * math.sin(t)) * (1 + 0.05 * noise.noise(Vector((math.cos(a) * 1.4, math.sin(a) * 1.4, sd)))), fl * r * (1 - math.cos(t)) / 1.0 * 0.5 * 2 * 0.5 - 0.0 - 0.16 * r * math.exp(-(math.sin(t) / 0.28) ** 2) * (1 if t > 1.5 else -0.6), math.sin(a) * math.sin(t) * r * (1 - 0.12 * (1 - abs(math.sin(a * rip / 2)) ** 0.7) * math.sin(t)))) for a in [2 * math.pi * i / nu for i in range(nu)]])
    for j in range(nv):
        for i in range(nu): bm.faces.new((G[j][i], G[j][(i + 1) % nu], G[j + 1][(i + 1) % nu], G[j + 1][i]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.002); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("ku", bm, "Kuerbis"); smooth_by_angle(o, 70); y = fl * r - 0.18 * r
    tube("ks", [(0, y - 0.04, 0), (0.02, y + 0.12 * r, 0), (0.07 * r, y + 0.26 * r, 0.03), (0.19 * r, y + 0.33 * r, 0.05)], [0.13 * r, 0.075 * r, 0.06 * r, 0.075 * r], "Stiel", 8); prop(nm)
kuerbis("Kuerbis_A", 1.0, 11, 0.8, 1); kuerbis("Kuerbis_B", 1.0, 9, 0.98, 4)
# ================= Schneemann 2,7 m =================
for r, y, s in ((0.76, 0.6, 1), (0.56, 1.52, 3), (0.39, 2.2, 6)):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=4, radius=r)
    for v in bm.verts: n = v.co.normalized(); v.co += n * (noise.noise(n * 2 + Vector((s, 0, 0))) * 0.05 + noise.noise(n * 7 + Vector((s, 0, 0))) * 0.018)
    o = obj("sb", bm, "Schnee"); smooth_by_angle(o, 80); o.location = V(0, y, 0)
lathe("hu", (0, 2.5, 0), [(0.5, 0), (0.52, 0.025), (0.5, 0.05), (0.31, 0.055), (0.29, 0.25), (0.32, 0.5), (0.3, 0.53), (0, 0.53)], "Filz_Schwarz", 28); lathe("hb", (0, 2.57, 0), [(0.318, 0), (0.318, 0.08), (0.30, 0.09)], "Stoff_Rot", 28)
o = lathe("na", (0, 0, 0), [(0.062, 0), (0.055, 0.12), (0.03, 0.3), (0, 0.42)], "Moehre", 10); rot(o, x=math.pi / 2 + 0.08); o.location = V(0, 2.2, 0.35)
def kohle(x, y, z, r=0.045): bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=1, radius=r); o = obj("ko", bm, "Kohle"); o.location = V(x, y, z); o.rotation_euler = (R(0, 3), R(0, 3), 0)
for s in (-1, 1): kohle(s * 0.14, 2.33, 0.345, 0.05)
for k in range(5): a = (k - 2) * 0.32; kohle(math.sin(a) * 0.2, 2.08 - math.cos(a) * 0.05 + 0.02, 0.36 - abs(a) * 0.05, 0.026)
for y in (1.36, 1.55, 1.74): kohle(0, y, 0.55 - abs(y - 1.5) * 0.12, 0.05)
for s in (-1, 1): tube("ar", [(s * 0.45, 1.62, 0), (s * 0.8, 1.8, 0.05), (s * 1.18, 2.1, 0.03)], [0.035, 0.028, 0.02], "Rinde", 7); [tube("fi", [(s * 1.1, 2.03, 0.03), (s * (1.25 + q * 0.06), 2.1 + 0.1 * q, 0.05 + 0.06 * (q - 1))], [0.016, 0.008], "Rinde", 5) for q in range(3)]
tube("sl", [(math.cos(i * math.pi / 12) * 0.42, 1.93 + 0.02 * math.sin(i * 2), math.sin(i * math.pi / 12) * 0.42) for i in range(24)], 0.085, "Stoff_Rot", 10, True); o = B(0.2, 1.62, 0.52, 0.17, 0.55, 0.05, "Stoff_Rot", 0.02); rot(o, x=0.08); o = B(0.2, 1.38, 0.54, 0.175, 0.05, 0.055, "Messing", 0.01)
prop("Schneemann")
# ================= Stern =================
bm = bmesh.new(); c = [bm.verts.new(V(0, 0, s * 0.09)) for s in (-1, 1)]; P = [bm.verts.new(V(math.sin(i * math.pi / 5) * (0.38 if i % 2 == 0 else 0.15), math.cos(i * math.pi / 5) * (0.38 if i % 2 == 0 else 0.15), 0)) for i in range(10)]
for q in c: [bm.faces.new((P[i], P[(i + 1) % 10], q)) for i in range(10)]
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); obj("sn", bm, "Stern_Gold"); prop("Stern")
# ================= Gewächshaus 10 × 6 (Ursprung Mitte unten, Tür bei x −3,5 an der Südseite) =================
boxes([(0, 0.28, s * 3.0, 10.2, 0.6, 0.3) for s in (-1, 1)] + [(s * 5.0, 0.28, 0, 0.3, 0.6, 6.2) for s in (-1, 1)], "Stein_Trim", 0.04)
Fe = "Eisen_Gruen"; L = []
for s in (-1, 1): L += [(k * 1.25, 1.65, s * 3.0, 0.07, 2.2, 0.09) for k in range(-4, 5)] + [(0, 2.75, s * 3.0, 10.1, 0.1, 0.12), (0, 1.75, s * 3.0, 10.0, 0.05, 0.06), (0, 0.62, s * 3.0, 10.1, 0.08, 0.14)]; L += [(s * 5.0, 1.65 + (0.0 if abs(k) > 2 else 0), k * 1.0, 0.09, 2.2, 0.07) for k in range(-3, 4)] + [(s * 5.0, 2.75, 0, 0.12, 0.1, 6.1), (s * 5.0, 1.75, 0, 0.06, 0.05, 6.0), (s * 5.0, 0.62, 0, 0.14, 0.08, 6.1)]
boxes(L, Fe, 0.01)
for k in range(-4, 5):      # geschwungenes Glasdach
    for s in (-1, 1): tube("sp", [(k * 1.25, 2.75, s * 3.0), (k * 1.25, 3.5, s * 2.55), (k * 1.25, 4.05, s * 1.75), (k * 1.25, 4.4, s * 0.85), (k * 1.25, 4.55, 0)], 0.035, Fe, 6)
for y, z in ((3.5, 2.55), (4.05, 1.75), (4.4, 0.85)): [tube("sq", [(-5, y, s * z), (5, y, s * z)], 0.022, Fe, 6) for s in (-1, 1)]
tube("fi", [(-5.1, 4.58, 0), (5.1, 4.58, 0)], 0.055, Fe, 8); [lathe("kn", (s * 5.0, 4.55, 0), [(0.09, 0), (0.05, 0.12), (0.1, 0.25), (0.02, 0.4), (0, 0.65)], Fe, 10) for s in (-1, 1)]
for k in range(20): t = -4.75 + k * 0.5; tube("kr", [(t - 0.14, 4.62, 0), (t, 4.82, 0), (t + 0.14, 4.62, 0)], 0.014, Fe, 5)
bm = bmesh.new(); PR = [(3.0, 0.66), (3.0, 2.75), (2.55, 3.5), (1.75, 4.05), (0.85, 4.4), (0, 4.55), (-0.85, 4.4), (-1.75, 4.05), (-2.55, 3.5), (-3.0, 2.75), (-3.0, 0.66)]; Q = [[bm.verts.new(V(x, y, z)) for z, y in PR] for x in (-4.98, 4.98)]
for i in range(len(PR) - 1): bm.faces.new((Q[0][i], Q[0][i + 1], Q[1][i + 1], Q[1][i]))
bm.faces.new(Q[0]); bm.faces.new(Q[1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); obj("gl", bm, "Glas_Gewaechshaus")
[B(-3.12 + s * 0.52, 1.6, 3.06, 0.1, 2.2, 0.12, Fe, 0.01) for s in (-1, 1)]; B(-3.12, 2.66, 3.06, 1.14, 0.1, 0.12, Fe, 0.01); B(-3.12, 1.0, 3.07, 0.94, 0.7, 0.05, Fe, 0.01); B(-3.12, 0.33, 3.35, 1.4, 0.2, 0.5, "Stein_Trim", 0.03); lathe("kl", (-2.75, 1.45, 3.12), [(0.03, -0.03), (0.04, 0), (0.03, 0.03)], "Messing", 10)
for s in (-1, 1):       # Pflanztische mit Töpfen
    B(0, 0.95, s * 2.1, 9.2, 0.08, 1.1, "Holz_Verwittert", 0.01); [B(x, 0.5, s * 2.1 + q * 0.45, 0.09, 0.9, 0.09, "Holz_Verwittert", 0.01) for x in (-4.4, -1.5, 1.5, 4.4) for q in (-1, 1)]
    for k in range(10): r = R(0.12, 0.2); lathe("to", (-4.2 + k * 0.93 + R(-0.1, 0.1), 0.99, s * 2.1 + R(-0.25, 0.25)), [(r * 0.65, 0), (r * 0.95, r * 1.5), (r * 1.1, r * 1.5), (r * 1.1, r * 1.85), (r * 0.95, r * 1.85), (r * 0.9, r * 1.6), (0, r * 1.6)], "Terrakotta", 16)
prop("Gewaechshaus")
# ================= Eulerei (Rundturm mit offenen Bögen, Ursprung Mitte unten) =================
bm = bmesh.new(); G = []
for j, (r, y) in enumerate(((7.8, -0.6), (7.2, 0.25), (6.3, 0.75), (4.6, 1.05), (0, 1.1))): G.append([bm.verts.new(V(math.cos(2 * math.pi * i / 40) * r * (1 + 0.12 * noise.noise(Vector((math.cos(2 * math.pi * i / 40) * 2, math.sin(2 * math.pi * i / 40) * 2, j)))), y + 0.2 * noise.noise(Vector((i, j, 1))) * (0 < j < 4), math.sin(2 * math.pi * i / 40) * r * (1 + 0.12 * noise.noise(Vector((math.cos(2 * math.pi * i / 40) * 2, math.sin(2 * math.pi * i / 40) * 2, j)))))) for i in range(40)])
for j in range(4):
    for i in range(40): bm.faces.new((G[j][i], G[j][(i + 1) % 40], G[j + 1][(i + 1) % 40], G[j + 1][i]))
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.001); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("hg", bm, "Fels_Gross"); smooth_by_angle(o, 50)
lathe("eu", (0, 0, 0), [(3.7, 0.4), (3.6, 2.2), (3.4, 2.5), (3.3, 9.0), (3.5, 9.15), (3.5, 9.5), (3.2, 9.6), (0, 9.6)], W_, 36); lathe("ek", (0, 13.8, 0), [(2.9, 0), (3.3, 0), (3.75, 0.5), (3.8, 0.9), (3.5, 1.1), (0, 1.1)], T_, 36)
for k in range(10): a = 2 * math.pi * k / 10; n = names(); boxes([(-0.0, 11.7, 0, 0.8, 4.3, 0.6)], W_, 0.03); at(since(n), (math.cos(a) * 3.0, 0, math.sin(a) * 3.0), math.pi / 2 - a); a += math.pi / 10; n = names(); ring(1.05, 2.1, 0.18, 0.5, 0, T_, None, 6); at(since(n), (math.cos(a) * 3.0, 9.6, math.sin(a) * 3.0), math.pi / 2 - a); n = names(); B(0, 0, 0.35, 1.2, 0.12, 0.7, T_, 0.03); at(since(n), (math.cos(a) * 3.2, 9.65, math.sin(a) * 3.2), math.pi / 2 - a)
lathe("er", (0, 13.0, 0), [(3.25, 0), (3.25, 1), (2.75, 1), (2.75, 0)], W_, 36); lathe("ed", (0, 14.7, 0), [(4.25, 0), (4.2, 0.18), (3.0, 1.9), (1.7, 4.1), (0.5, 6.4), (0, 6.9)], D_, 36); lathe("es", (0, 21.3, 0), [(0.14, 0), (0.18, 0.3), (0.04, 0.5), (0.03, 1.6), (0, 1.7)], "Eisen", 8)
prism("tb", (0, 0.9, 3.55), "z", arch_pts(1.2, 1.5), 0.12, "Holz_Tuer"); n = names(); ring(1.2, 1.5, 0.28, 0.5, 0, T_, None, 8); at(since(n), (0, 0.9, 3.5)); [B(0, 1.3 + y, 3.63, 1.05, 0.08, 0.03, "Eisen", 0.008) for y in (0, 1.0)]
for k in range(5): B(0, 0.8 - k * 0.2, 4.0 + k * 0.38, 1.9, 0.2, 0.5, T_, 0.03)
for k in range(3): a = 0.4 + k * 2.0; lancet((math.cos(a) * 3.33, 4.4 + k * 0.9, math.sin(a) * 3.33), math.pi / 2 - a, 0.6, 1.4, k == 1)
prop("Eulerei")
# ================= Bootshaus 8 × 6 mit Steg nach Süden (+z) =================
for s in (-1, 1): L = [(-4 + 0.125 + k * 0.25, 1.5, s * 3.0, 0.238, 3.0, 0.08) for k in range(32)]; boxes(L, "Holz_Verwittert", 0.008); L = [(s * 4.0, 1.5 + max(0, (1 - abs(k * 0.25 - 2.875) / 3.0)) * 1.05, -3 + 0.125 + k * 0.25, 0.08, 3.0 + 2.1 * max(0, 1 - abs(k * 0.25 - 2.875) / 3.0), 0.238) for k in range(24)]; boxes(L, "Holz_Verwittert", 0.008)
boxes([(x, 1.5, z, 0.24, 3.0, 0.24) for x in (-4, 0, 4) for z in (-3, 3)] + [(0, 3.0, s * 3.05, 8.3, 0.2, 0.2) for s in (-1, 1)] + [(0, 0.1, s * 3.05, 8.2, 0.24, 0.2) for s in (-1, 1)], "Holz_Balken", 0.02)
for s in (-1, 1): o = B(0, 0, 0, 9.0, 0.14, math.hypot(3.5, 2.45) + 0.05, "Schindel", 0.02); rot(o, x=s * math.atan2(2.45, 3.5)); o.location = V(0, 4.02, s * 1.75); [tube("or", [(q * 4.45, 2.72, s * 3.55), (q * 4.45, 5.25, 0)], 0.09, "Holz_Balken", 4) for q in (-1, 1)]
B(0, 5.3, 0, 9.1, 0.16, 0.3, "Holz_Balken", 0.03); [B(-0.75 + 0.25 * k + 0.125, 1.1, -3.08, 0.238, 2.15, 0.08, "Holz_Tuer", 0.01) for k in range(6)]; [B(0, y, -3.14, 1.4, 0.09, 0.03, "Eisen", 0.008) for y in (0.45, 1.75)]; [B(s * 0.85, 1.12, -3.12, 0.16, 2.24, 0.18, "Holz_Balken", 0.02) for s in (-1, 1)]; B(0, 2.3, -3.12, 1.95, 0.18, 0.2, "Holz_Balken", 0.02)
for x in (-2.6, 2.6): n = names(); prism("g", (0, -0.4, 0.0), "z", [(-0.4, 0), (0.4, 0), (0.4, 0.8), (-0.4, 0.8)], 0.02, "Bleiglas", uv=True); [B(a, b, 0.03, c, d, 0.1, "Holz_Balken", 0.01) for a, b, c, d in ((0, 0.43, 1.0, 0.1), (0, -0.43, 1.0, 0.1), (-0.45, 0, 0.1, 0.8), (0.45, 0, 0.1, 0.8), (0, 0, 0.04, 0.8), (0, 0, 0.8, 0.04))]; at(since(n), (x, 1.6, -3.06), math.pi)
[B(R(-0.02, 0.02), 0.10 + R(-0.008, 0.008), 3.3 + k * 0.27, 2.0 + R(-0.05, 0.05), 0.055, 0.25, "Holz_Verwittert", 0.008) for k in range(26)]; [cyl("pf", (s * 1.02, -0.6, 3.6 + k * 1.6), 0.085, 1.35 + R(0, 0.15), "Rinde_Tot", 10) for k in range(5) for s in (-1, 1)]
for s in (0, 1): tube("ta", [(1.02, 0.65, 3.6 + s * 1.6), (1.05, 0.42, 4.4 + s * 1.6), (1.02, 0.65, 5.2 + s * 1.6)], 0.018, "Seil", 6)
prop("Bootshaus")
# Ruderboot 3,6 m (kieloben aufgebockt sieht man von unten – hier normal, halb im Schnee)
bm = bmesh.new(); G = []
for i in range(17):
    t = i / 16 * 2 - 1; w = 0.72 * (1 - abs(t) ** 2.6) + 0.02; h = 0.52 + 0.22 * t * t; k0 = 0.30 * abs(t) ** 3
    G.append([bm.verts.new(V(math.sin(a) * w, k0 + (h - k0) * (1 - math.cos(a)) ** 0.8 if abs(a) < 1.5 else h, t * 1.8)) for a in [(-1 + 2 * q / 12) * math.pi / 2 for q in range(13)]])
for i in range(16):
    for q in range(12): bm.faces.new((G[i][q], G[i][q + 1], G[i + 1][q + 1], G[i + 1][q]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("bo", bm, "Holz_Fass"); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.035; bake(o); smooth_by_angle(o, 40)
for s in (-1, 1): tube("do", [(s * (0.72 * (1 - abs(t) ** 2.6) + 0.02), 0.53 + 0.22 * t * t, t * 1.8) for t in [-1 + i / 8 for i in range(17)]], 0.032, "Holz_Dunkel", 7)
for z, w in ((-0.9, 1.1), (0.05, 1.36), (0.95, 1.05)): B(0, 0.42, z, w, 0.04, 0.26, "Holz_Dunkel", 0.01)
prop("Ruderboot")
# ================= Quidditch: Tribünenturm 7 × 14 × 7 (Stoffbahnen + Zeltdach) und Torring =================
boxes([(sx * 3.3, 5.0, sz * 3.3, 0.35, 10.0, 0.35) for sx in (-1, 1) for sz in (-1, 1)] + [(0, y, s * 3.3, 6.6, 0.25, 0.25) for y in (3.4, 6.8) for s in (-1, 1)] + [(s * 3.3, y, 0, 0.25, 0.25, 6.6) for y in (3.4, 6.8) for s in (-1, 1)], "Holz_Balken", 0.02)
bm = bmesh.new(); nn = 28; pts = []
for s, (ax, az, dx, dz) in enumerate(((-3.45, 3.45, 1, 0), (3.45, 3.45, 0, -1), (3.45, -3.45, -1, 0), (-3.45, -3.45, 0, 1))): pts += [(ax + dx * 6.9 * i / nn, az + dz * 6.9 * i / nn, -dz if False else (0 if dx else (1 if ax > 0 else -1)), (1 if az > 0 else -1) if dx else 0, i) for i in range(nn)]
G = [[bm.verts.new(V(x + nx * 0.10 * math.cos(i * math.pi / 2) * (1.0 if y < 13 else 0.3), y + (0.0 if y > 0.5 else 0.25 * (i % 4 > 1)), z + nz * 0.10 * math.cos(i * math.pi / 2) * (1.0 if y < 13 else 0.3))) for x, z, nx, nz, i in pts] for y in (0.3, 4.6, 9.2, 10.2)]
for j in range(3):
    for i in range(len(pts)): f = bm.faces.new((G[j][i], G[j][(i + 1) % len(pts)], G[j + 1][(i + 1) % len(pts)], G[j + 1][i])); f.material_index = 1 if (pts[i][4] // 4) % 2 else 0
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("tu", bm, ["Tribuene_Stoff", "Tribuene_Gold"]); smooth_by_angle(o, 70); [o2 for o2 in (0,)]
boxes([(0, 10.3, 0, 7.4, 0.2, 7.4)] + [(0, 11.1, s * 3.55, 7.2, 0.1, 0.1) for s in (-1, 1)] + [(s * 3.55, 11.1, 0, 0.1, 0.1, 7.2) for s in (-1, 1)] + [(sx * 3.5, 12.2, sz * 3.5, 0.18, 3.8, 0.18) for sx in (-1, 1) for sz in (-1, 1)] + [(-3.4 + k * 0.4, 10.75, s * 3.55, 0.05, 0.7, 0.05) for k in range(18) for s in (-1, 1)] + [(s * 3.55, 10.75, -3.4 + k * 0.4, 0.05, 0.7, 0.05) for k in range(18) for s in (-1, 1)] + [(0, 10.6 + j * 0.4, -2.6 + 1.0 - j * 0.9 + 1.4, 6.0, 0.12, 0.45) for j in range(3)], "Holz_Verwittert", 0.01)
for s in range(4):      # Zeltdach, vier geschwungene Bahnen
    bm = bmesh.new(); G = []
    for j in range(9): t = j / 8; r = 3.95 * (1 - t) ** 1.35; y = 14.0 + 5.2 * t; G.append([bm.verts.new(V(-r + 2 * r * i / 8, y - 0.25 * math.sin(math.pi * i / 8) * (1 - t), r)) for i in range(9)])
    for j in range(8):
        for i in range(8): f = bm.faces.new((G[j][i], G[j][i + 1], G[j + 1][i + 1], G[j + 1][i])); f.material_index = 1 if i in (0, 7, 3, 4) else 0
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.001); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("zd", bm, ["Tribuene_Stoff", "Tribuene_Gold"]); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.04; bake(o); smooth_by_angle(o, 60); o.rotation_euler = (0, 0, s * math.pi / 2)
    bm = bmesh.new(); [bm.faces.new([bm.verts.new(V(-3.95 + k * 0.79, 14.0, 3.97)), bm.verts.new(V(-3.95 + (k + 1) * 0.79, 14.0, 3.97)), bm.verts.new(V(-3.95 + (k + 0.5) * 0.79, 13.3, 3.97))]) for k in range(10)]; o = obj("wm", bm, "Tribuene_Gold"); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.03; bake(o); o.rotation_euler = (0, 0, s * math.pi / 2)
cyl("fm", (0, 19.0, 0), 0.05, 2.6, "Eisen", 8)
bm = bmesh.new(); G = [[bm.verts.new(V(0.05 + 1.5 * i / 10, 21.4 - j * 0.35 * (1 - i / 14) + 0.03 * i * 0, 0.14 * math.sin(i * 0.9) * i / 10)) for j in range(3)] for i in range(11)]
[bm.faces.new((G[i][j], G[i + 1][j], G[i + 1][j + 1], G[i][j + 1])) for i in range(10) for j in range(2)]; o = obj("fl", bm, "Tribuene_Stoff"); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.012; bake(o); smooth_by_angle(o, 60); prop("Tribuene")
lathe("st", (0, 0, 0), [(0.7, -0.2), (0.7, 0.25), (0.5, 0.5), (0.24, 0.7), (0.17, 1.2), (0.13, 13.6), (0.2, 13.7), (0.2, 13.95), (0.08, 14.05), (0, 14.05)], "Messing", 18); tube("ri", [(0, 15.85 + math.cos(i * math.pi / 24) * 1.8, math.sin(i * math.pi / 24) * 1.8) for i in range(48)], 0.12, "Messing", 12, True); prop("Torring")
# ================= Bank, Schild, Gatter, Stumpf, Laterne am Weg =================
for s in (-1, 1): tube("bb", [(s * 0.78, 0, 0.24), (s * 0.78, 0.40, 0.22), (s * 0.78, 0.43, -0.18), (s * 0.78, 0.98, -0.32)], 0.025, "Gusseisen_Schwarz", 8); tube("bb", [(s * 0.78, 0, -0.3), (s * 0.78, 0.25, -0.2), (s * 0.78, 0.43, -0.18)], 0.025, "Gusseisen_Schwarz", 8); tube("bb", [(s * 0.78, 0.42, 0.22), (s * 0.78, 0.60, 0.26), (s * 0.78, 0.66, 0.1), (s * 0.78, 0.65, -0.22)], 0.018, "Gusseisen_Schwarz", 8)
[B(0, 0.455, -0.13 + k * 0.095, 1.8, 0.03, 0.08, "Holz_Verwittert", 0.008) for k in range(4)]
for k in range(3): o = B(0, 0.60 + k * 0.14, -0.215 - k * 0.036, 1.8, 0.11, 0.03, "Holz_Verwittert", 0.008); rot(o, x=-0.25)
prop("Parkbank")
bm = bmesh.new(); G = [[bm.verts.new(V(-0.86 + 1.72 * i / 24, 0.47 + 0.075 * (1 - abs(2 * j / 6 - 1) ** 3) * (1 - abs(2 * i / 24 - 1) ** 8) * (1 + 0.5 * noise.noise(Vector((i * 0.3, j, 2)))), -0.15 + 0.36 * j / 6)) for j in range(7)] for i in range(25)]; [bm.faces.new((G[i][j], G[i][j + 1], G[i + 1][j + 1], G[i + 1][j])) for i in range(24) for j in range(6)]; bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("bs", bm, "Schnee"); smooth_by_angle(o, 80); prop("Parkbank_Schnee")
# Schild: Brett 1,6 × 0,6, Ursprung = Brettmitte; Pfosten bis −1,8
cyl("sp", (0, -1.85, -0.09), 0.062, 2.32, "Rinde_Tot", 12); lathe("sk", (0, 0.46, -0.09), [(0.075, 0), (0.05, 0.06), (0, 0.09)], "Holz_Balken", 12)
for k in range(3): o = B(R(-0.02, 0.02), 0.2 - k * 0.2, 0, 1.6 + R(-0.05, 0.04), 0.188, 0.045, "Holz_Kiste", 0.012)
[B(s * 0.62, 0, -0.03, 0.08, 0.56, 0.03, "Holz_Dunkel", 0.006) for s in (-1, 1)]; [kohle_ for kohle_ in [cylx("ng", (s * 0.62, 0.2 - k * 0.2, 0.025), 0.014, 0.01, "Eisen", "z", 8) for s in (-1, 1) for k in range(3)]]; prop("Schild")
# Waldgatter (entlang z, 3,6 m, Pfosten bei ±1,8)
[cyl("wp", (0, -0.2, s * 1.85), 0.17, 2.75, "Rinde_Tot", 12) for s in (-1, 1)]; [lathe("wk", (0, 2.52, s * 1.85), [(0.2, 0), (0.18, 0.08), (0, 0.22)], "Holz_Balken", 12) for s in (-1, 1)]
for k, y in enumerate((0.35, 0.72, 1.09, 1.46)): o = cylx("wb", (0, y, 0), 0.055, 3.5, "Rinde_Tot", "z", 9); o.rotation_euler = (o.rotation_euler[0] + R(-0.015, 0.015), 0, 0)
[B(0.07, 0.92, z, 0.05, 1.35, 0.12, "Holz_Verwittert", 0.01) for z in (-1.55, 0, 1.55)]; tube("ke", [(0.12, 1.2, 1.62), (0.2, 1.05, 1.75), (0.18, 1.2, 1.9)], 0.022, "Eisen", 7); B(0.2, 0.98, 1.75, 0.06, 0.13, 0.1, "Messing", 0.02)
prop("Waldgatter")
lathe("sb", (0, 0, 0), [(0.86, -0.08), (0.7, 0.05), (0.6, 0.2), (0.56, 0.55), (0.54, 0.6), (0.5, 0.6)], "Rinde", 26); lathe("sj", (0, 0, 0), [(0.51, 0.59), (0.5, 0.605), (0, 0.61)], "Holz_Hell", 26); o = SC.collection.objects[-2]
for v in o.data.vertices: a = math.atan2(v.co.y, v.co.x); v.co.xy *= 1 + 0.09 * math.sin(a * 5) * (1 - min(1, v.co.z * 1.4)) + 0.02 * math.sin(a * 13)
prop("Baumstumpf")
# Kiefernstamm: Radius 1 (wird schmal skaliert), 8 m hoch, Wurzelanlauf, Astknorren
bm = bmesh.new(); G = []
for y, r in ((-0.15, 2.1), (0.1, 1.55), (0.35, 1.22), (0.9, 1.06), (2.0, 1.0), (4.0, 0.92), (6.0, 0.82), (9.0, 0.6)): G.append([bm.verts.new(V(math.cos(a) * r * (1 + (0.22 * math.sin(a * 5 + 1) if y < 0.3 else 0.0) + 0.07 * noise.noise(Vector((math.cos(a) * 2, math.sin(a) * 2, y * 0.8)))), y, math.sin(a) * r * (1 + (0.22 * math.sin(a * 5 + 1) if y < 0.3 else 0.0) + 0.07 * noise.noise(Vector((math.cos(a) * 2, math.sin(a) * 2, y * 0.8)))))) for a in [2 * math.pi * i / 18 for i in range(18)]])
for j in range(7):
    for i in range(18): bm.faces.new((G[j][i], G[j + 1][i], G[j + 1][(i + 1) % 18], G[j][(i + 1) % 18]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("st", bm, "Rinde_Kiefer"); smooth_by_angle(o, 60)
for k in range(9): a = k * 2.4; y = 1.4 + k * 0.42; L = R(1.2, 3.2); tube("as", [(math.cos(a) * 0.8, y, math.sin(a) * 0.8), (math.cos(a) * (1 + L * 0.5), y + 0.05, math.sin(a) * (1 + L * 0.5)), (math.cos(a) * (1 + L), y - 0.12, math.sin(a) * (1 + L))], [0.12, 0.08, 0.03], "Rinde_Kiefer", 5)
prop("Kiefernstamm")
# Eule (sitzt; Ursprung Füße)
def ei(x, y, z, r, m, s=(1, 1, 1), sub=3): bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r); o = obj("ei", bm, m); o.scale = (s[0], s[2], s[1]); o.location = V(x, y, z); smooth_by_angle(o, 80); return o
ei(0, 0.17, 0, 0.11, "Feder_Eule", (0.95, 1.45, 0.95)); ei(0, 0.35, 0.02, 0.085, "Feder_Eule", (1.1, 0.95, 1)); [ei(s * 0.036, 0.36, 0.075, 0.042, "Feder", (1, 1.05, 0.5), 2) for s in (-1, 1)]; [ei(s * 0.036, 0.365, 0.094, 0.017, "Bernstein", (1, 1, 0.6), 2) for s in (-1, 1)]; [ei(s * 0.036, 0.365, 0.104, 0.009, "Russ", (1, 1, 0.6), 2) for s in (-1, 1)]; o = lathe("sn", (0, 0, 0), [(0.013, 0), (0.009, 0.02), (0, 0.035)], "Horn_Dunkel", 6); rot(o, x=2.3); o.location = V(0, 0.345, 0.095)
for s in (-1, 1): o = ei(s * 0.098, 0.17, -0.015, 0.1, "Feder_Eule_Dunkel", (0.34, 1.5, 0.85)); o.rotation_euler = (0, s * 0.08, 0); [tube("kr", [(s * 0.04, 0.03, 0.05), (s * 0.04 + (q - 1) * 0.018, 0.005, 0.09)], 0.007, "Horn_Dunkel", 5) for q in range(3)]
o = B(0, 0.06, -0.10, 0.09, 0.2, 0.025, "Feder_Eule_Dunkel", 0.01); rot(o, x=0.35); prop("Eule")
export(OUT)
