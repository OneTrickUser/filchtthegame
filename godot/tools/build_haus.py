# Hogsmeade & Außenwelt → assets/env/haus.glb (Häuser, Bahnhof, Kutsche, Laterne, Zaun, Tor, Felsen, toter Baum, Schloss in der Ferne)
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "haus.glb")
random.seed(17)
R = random.uniform
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
def rarch(w, h, n=12):
    r = w / 2; s = h - r
    return [(-r, 0), (-r, s)] + [(-r * math.cos(math.pi * i / n), s + r * math.sin(math.pi * i / n)) for i in range(1, n)] + [(r, s), (r, 0)]
class Side:
    # Fassade: u nach rechts (von außen gesehen), Tiefe nach außen
    def __init__(s, k, w, d, off=0.0):
        s.k = k; s.L = w if k in "ns" else d; h = (d if k in "ns" else w) / 2 + off; s.h = h
        s.o = {"s": (0, 1), "n": (0, -1), "e": (1, 0), "w": (-1, 0)}[k]; s.r = {"s": (1, 0), "n": (-1, 0), "e": (0, -1), "w": (0, 1)}[k]
    def p(s, u, y, t=0.0): return (s.o[0] * (s.h + t) + s.r[0] * u, y, s.o[1] * (s.h + t) + s.r[1] * u)
    def box(s, u, y, t, w, h, d, m, b=0.012, roll=0.0):
        o = box("f", (0, 0, 0), (w, h, d), m, b); yaw = {"s": 0, "n": math.pi, "e": math.pi / 2, "w": -math.pi / 2}[s.k]; rot(o, y=yaw)
        if roll: o.rotation_euler = (Matrix.Rotation(yaw, 3, "Z") @ Matrix.Rotation(-roll, 3, "Y")).to_euler()
        o.location = V(*s.p(u, y, t)); return o
    def pr(s, u, y, t, pts, d, m, uv=False):
        o = prism("p", (0, 0, 0), "z", pts, d, m, uv=uv); yaw = {"s": 0, "n": math.pi, "e": math.pi / 2, "w": -math.pi / 2}[s.k]; rot(o, y=yaw); o.location = V(*s.p(u, y, t)); return o
def window(S, u, y, w=0.7, h=0.95, lit=True, shut=True, frame="Holz_Balken", box_=False):
    S.pr(u, y - h / 2, 0.02, [(-w / 2, 0), (w / 2, 0), (w / 2, h), (-w / 2, h)], 0.012, "Glas_Warm" if lit else "Glas_Dunkel", True)
    for (du, dy, ww, hh) in ((0, h / 2, w + 0.2, 0.11), (0, -h / 2, w + 0.2, 0.09), (-w / 2, 0, 0.09, h), (w / 2, 0, 0.09, h)): S.box(u + du, y + dy, 0.05, ww, hh, 0.12, frame)
    S.box(u, y, 0.035, 0.045, h, 0.05, frame, 0.005); S.box(u, y + h * 0.12, 0.035, w, 0.04, 0.05, frame, 0.005); S.box(u, y - h / 2 - 0.06, 0.1, w + 0.28, 0.05, 0.2, "Stein")
    if shut:
        for s in (-1, 1):
            for k in range(3): S.box(u + s * (w / 2 + 0.08 + 0.11 * (k + 0.5)), y, 0.035, 0.105, h + 0.06, 0.03, "Laden", 0.005)
            for dy in (-h * 0.3, h * 0.3): S.box(u + s * (w / 2 + 0.24), y + dy, 0.06, 0.33, 0.06, 0.025, "Laden", 0.004)
    if box_:
        S.box(u, y - h / 2 - 0.02, 0.2, w + 0.1, 0.16, 0.18, "Holz_Dunkel")
        for k in range(9): c = S.p(u - w / 2 + w * (k + 0.5) / 9, y - h / 2 + 0.09 + R(-0.02, 0.03), 0.2 + R(-0.04, 0.04)); t = bmesh.new(); bmesh.ops.create_icosphere(t, subdivisions=1, radius=R(0.05, 0.08)); o = obj("bl", t, random.choice(["Bluete", "Laubwerk", "Laubwerk"])); o.location = V(*c)
def door(S, u, y0=0.0, w=0.95, h=2.05):
    S.pr(u, y0, 0.0, rarch(w, h), 0.06, "Holz_Tuer")
    for k in range(1, 5): S.box(u - w / 2 + w * k / 5, y0 + h * 0.45, 0.032, 0.012, h * 0.86, 0.012, "Eisen", 0)
    for y in (0.4, 1.35): S.box(u - w * 0.08, y0 + y, 0.04, w * 0.8, 0.055, 0.02, "Eisen", 0.005)
    nk = 9; r = w / 2; s = h - r
    for i in range(nk): a0, a1 = math.pi * i / nk + 0.02, math.pi * (i + 1) / nk - 0.02; S.pr(u, y0, 0.05, [(math.cos(a) * q, s + math.sin(a) * q) for a, q in ((a0, r), (a0, r + 0.22), (a1, r + 0.22), (a1, r))], 0.2, "Stein")
    for sx in (-1, 1):
        for k in range(4): S.box(u + sx * (r + 0.12 + 0.03 * (k % 2)), y0 + s * (k + 0.5) / 4, 0.05, 0.24 + 0.06 * (k % 2), s / 4 - 0.015, 0.2, "Stein")
    S.box(u, y0 + 0.04, 0.3, w + 0.5, 0.12, 0.6, "Stein", 0.02); c = S.p(u + w * 0.33, y0 + 1.0, 0.07); o = lathe("k", (0, 0, 0), [(0.03, -0.02), (0.035, 0), (0.02, 0.025), (0, 0.03)], "Messing", 10); o.location = V(*c)
def roof(w, d, y0, rise, over=0.4, sag=0.12, mat="Dach", ridge_x=0.0):
    # Satteldach, First entlang z, leicht durchhängend; Schindelreihen als Stufen
    hw = w / 2 + over; L = d / 2 + over; rows = 13; nz = 14
    for sx in (-1, 1):
        for i in range(rows):
            t0, t1 = i / rows, (i + 1) / rows + 0.012; bm = bmesh.new(); A = []
            def P(t, z, up): x = sx * hw * (1 - t); y = y0 - over * rise / (w / 2) + (rise + over * rise / (w / 2)) * t - sag * math.cos(z / L * math.pi / 2) * (0.3 + 0.7 * t) + 0.03 * noise.noise(Vector((x, z, t * 3))); return V(x, y + up, z)
            for j in range(nz + 1): z = -L + 2 * L * j / nz; A.append([bm.verts.new(P(t0, z, 0.085)), bm.verts.new(P(t1, z, 0.03)), bm.verts.new(P(t0, z, 0.02))])
            for j in range(nz):
                bm.faces.new((A[j][0], A[j + 1][0], A[j + 1][1], A[j][1])); bm.faces.new((A[j][0], A[j][2], A[j + 1][2], A[j + 1][0]))
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("dr", bm, mat)
            if sum(f.normal.z * f.area for f in o.data.polygons) < 0: o.data.flip_normals()
        bm = bmesh.new(); q = [(sx * hw, -over * rise / (w / 2)), (0, rise)]      # Unterseite
        f = [bm.verts.new(V(x, y0 + y - 0.02, z)) for (x, y), z in ((q[0], -L), (q[0], L), (q[1], L), (q[1], -L))]; bm.faces.new(f); o = obj("du", bm, "Holz_Dunkel"); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.06; bake(o)
        for z in (-L - 0.02, L + 0.02): tube("ob", [(sx * hw, y0 - over * rise / (w / 2) + 0.0, z), (0, y0 + rise + 0.02, z)], 0.07, "Holz_Balken", 4)
        for k in range(int(d / 0.7)): z = -d / 2 + 0.35 + k * 0.7; o = B(0, 0, 0, 0.5, 0.09, 0.08, "Holz_Balken", 0); a = math.atan2(rise, w / 2); rot(o, z=-sx * a); o.location = V(sx * (w / 2 + over * 0.45), y0 - over * 0.45 * rise / (w / 2) - 0.08, z)
    n = int(2 * L / 0.32)
    for k in range(n): z = -L + 2 * L * (k + 0.5) / n; o = cylx("f", (0, y0 + rise + 0.03 - sag * math.cos(z / L * math.pi / 2), z), 0.11, 2 * L / n * 1.08, mat, "z", 8)
def gable(w, y0, rise, z, mat, th=0.12): return prism("g", (0, y0, z), "z", [(-w / 2, 0), (w / 2, 0), (0, rise)], th, mat)
def chimney(x, z, y0, y1, pots=2):
    B(x, (y0 + y1) / 2, z, 0.75, y1 - y0, 0.62, "Ziegel", 0.02); B(x, y1 - 0.25, z, 0.86, 0.12, 0.73, "Ziegel", 0.02); B(x, y1 + 0.03, z, 0.95, 0.12, 0.82, "Stein", 0.025)
    for k in range(pots): lathe("t", (x - 0.17 + 0.34 * k if pots > 1 else x, y1 + 0.08, z), [(0.13, 0), (0.1, 0.08), (0.09, 0.4), (0.12, 0.43), (0.12, 0.48), (0.07, 0.48), (0.07, 0.1)], "Terrakotta", 12)
def timber(S, y0, y1, n, wall_t=0.03, brace=True):
    L = S.L
    for y in (y0 + 0.09, y1 - 0.09): S.box(0, y, wall_t, L + 0.04, 0.18, 0.09, "Holz_Balken", 0.015)
    for k in range(n + 1): S.box(-L / 2 + 0.08 + (L - 0.16) * k / n, (y0 + y1) / 2, wall_t, 0.16, y1 - y0 - 0.3, 0.085, "Holz_Balken", 0.015)
    if brace:
        a = L / n; ang = math.atan2(y1 - y0 - 0.36, a - 0.2); ln = math.hypot(y1 - y0 - 0.36, a - 0.2) * 0.96
        for s in (-1, 1): S.box(s * (L / 2 - a / 2 - 0.0), (y0 + y1) / 2, wall_t - 0.008, ln, 0.13, 0.075, "Holz_Balken", 0.012, roll=s * ang)
def haus(name, w, d, h, stil, lit=0.6):
    gh = h * 0.52; j = 0.22 if stil < 2 else 0.0; rise = w * (0.62 if stil != 1 else 0.7); L = lambda: random.random() < lit
    lo = "Stein_Bruch" if stil != 1 else "Putz"; up = "Putz" if stil < 2 else "Stein_Bruch"
    B(0, gh / 2, 0, w - 2 * j, gh, d - 2 * j, lo, 0.03); B(0, gh + (h - gh) / 2, 0, w, h - gh, d, up, 0.02); B(0, 0.18, 0, w - 2 * j + 0.16, 0.36, d - 2 * j + 0.16, "Stein", 0.04)
    if j:
        B(0, gh - 0.02, 0, w + 0.06, 0.16, d + 0.06, "Holz_Balken", 0.02)
        for k in range(int(d / 0.75)):
            z = -d / 2 + 0.38 + 0.75 * k
            for s in (-1, 1): B(s * (w / 2 - 0.02), gh - 0.16, z, 0.42, 0.15, 0.13, "Holz_Balken", 0.02)
    for k in "nsew":
        S0 = Side(k, w - 2 * j, d - 2 * j); S1 = Side(k, w, d); n = max(3, round(S1.L / 1.25))
        if stil < 2: timber(S1, gh + 0.06, h, n)
        if stil == 1: timber(S0, 0.36, gh - 0.1, n, brace=False)
        cx = [(-S1.L / 2 + 0.08 + (S1.L - 0.16) * (i + 0.5) / n) for i in range(n)]
        for i, u in enumerate(cx):
            if 0 < i < n - 1 or n == 3 and i == 1:
                window(S1, u, gh + (h - gh) * 0.52, 0.66, min(0.95, (h - gh) * 0.5), L(), stil == 2, box_=(i % 2 == 1 and stil != 2))
        if k == "w": door(S0, S0.L * 0.12, 0.0); window(S0, -S0.L * 0.28, gh * 0.55, 0.9, 0.9, True, False); window(S0, S0.L * 0.38, gh * 0.55, 0.7, 0.9, L(), False)
        else:
            for u in (-S0.L * 0.27, S0.L * 0.27): window(S0, u, gh * 0.56, 0.75, 0.9, L(), stil == 2)
    for z in (-d / 2 + 0.05, d / 2 - 0.05):
        gable(w, h, rise, z, up); s = "s" if z > 0 else "n"; G = Side(s, w, d)
        if stil < 2:
            for u in (-w * 0.25, 0, w * 0.25): hh = rise * (1 - abs(u) / (w / 2)); G.box(u, h + hh / 2, 0.03, 0.15, hh - 0.08, 0.085, "Holz_Balken") if u else None
            G.box(0, h + rise * 0.55, 0.03, w * 0.45, 0.15, 0.085, "Holz_Balken")
        window(G, 0, h + rise * 0.27, 0.6, 0.75, L(), False)
    roof(w, d, h, rise); chimney(w * 0.24, d * 0.22, h, h + rise + 0.55); chimney(-w * 0.2, -d * 0.3, h, h + rise + 0.35, 1)
    if stil != 1:      # Gaube zur Straße (Westen)
        y = h + rise * 0.3; x = -w / 2 * 0.72
        B(x + 0.35, y + 0.35, 0, 1.3, 1.0, 1.1, up, 0.02); S = Side("w", 2 * -(x - 0.3), 1.1); window(S, 0, y + 0.4, 0.62, 0.66, True, False)
        for s in (-1, 1): o = B(0, 0, 0, 1.9, 0.08, 0.92, "Dach", 0.01); rot(o, x=s * 0.72); o.location = V(x + 0.42, y + 1.05, s * 0.33)
        prism("gg", (x - 0.28, y + 0.82, 0), "x", [(-0.55, 0), (0.55, 0), (0, 0.48)], 0.06, up)
    prop(name)
haus("Haus_A", 5, 7, 4, 0); haus("Haus_B", 6, 8, 5, 1); haus("Haus_C", 5, 6, 3.6, 2)
# ---------------- Bahnhof Hogsmeade 6 × 10 × 3,6, Bahnsteigseite = Westen ----------------
w, d, h = 6, 10, 3.6
B(0, 0.45, 0, w, 0.9, d, "Stein_Bruch", 0.03); B(0, 0.9 + 1.35, 0, w - 0.08, 2.7, d - 0.08, "Holz_Balken", 0.0); B(0, 0.93, 0, w + 0.1, 0.1, d + 0.1, "Stein", 0.02)
for k in "nsew":
    S = Side(k, w - 0.08, d - 0.08); n = int(S.L / 0.24)
    for i in range(n): S.box(-S.L / 2 + S.L * (i + 0.5) / n, 2.25, 0.0, S.L / n - 0.012, 2.66, 0.05 + 0.006 * (i % 2), "Holz_Dunkel", 0.008)
    for u in (-S.L / 2 + 0.06, S.L / 2 - 0.06): S.box(u, 2.25, 0.04, 0.2, 2.7, 0.1, "Holz_Balken", 0.015)
    S.box(0, 3.5, 0.05, S.L + 0.1, 0.2, 0.12, "Holz_Balken", 0.015)
    if k == "w":
        for u in (-3.0, 3.0): window(S, u, 2.0, 1.3, 1.25, True, False, "Holz_Weiss", True)
        S.box(0, 1.1, 0.03, 1.3, 2.3, 0.12, "Holz_Weiss", 0.02); S.box(0, 1.08, 0.08, 1.06, 2.14, 0.06, "Holz_Tuer", 0.01); S.pr(0, 1.25, 0.12, [(-0.36, 0), (0.36, 0), (0.36, 0.72), (-0.36, 0.72)], 0.012, "Glas_Warm", True); S.box(0, 1.6, 0.125, 0.04, 0.72, 0.02, "Holz_Weiss", 0)
    elif k == "e":
        for u in (-3, 0, 3): window(S, u, 2.0, 0.9, 1.1, u == 0, True)
    else: window(S, 0, 2.0, 1.1, 1.2, True, False, "Holz_Weiss")
for z in (-d / 2 + 0.1, d / 2 - 0.1): gable(w, h, 2.2, z, "Holz_Dunkel")
for s in "ns": G = Side(s, w, d); G.pr(0, h + 0.75, 0.0, [(math.cos(a) * 0.45, math.sin(a) * 0.45) for a in [2 * math.pi * i / 24 for i in range(24)]], 0.03, "Glas_Warm", True); G.pr(0, h + 0.75, 0.03, [(math.cos(a) * 0.6, math.sin(a) * 0.6) for a in [2 * math.pi * i / 24 for i in range(24)]], 0.02, "Holz_Weiss") if False else None
roof(w, d, h, 2.2, 0.55, 0.05); chimney(1.2, 2.6, h, h + 3.1)
# Vordach zum Bahnsteig
for i in range(5):
    z = -4.6 + 2.3 * i; tube("vs", [(-3.0, 2.75, z), (-3.25, 3.1, z), (-3.8, 3.32, z)], 0.045, "Holz_Balken", 6)
o = B(0, 0, 0, 1.35, 0.07, 10.4, "Dach", 0.01); rot(o, z=0.2); o.location = V(-3.6, 3.42, 0)
for k in range(52): B(-4.24, 3.2, -5.15 + 0.202 * k, 0.03, 0.2 if k % 2 else 0.15, 0.17, "Holz_Weiss", 0.004)
prop("Bahnhof_Hogsmeade")
# ---------------- Kutsche (Ursprung Mitte unten, Deichsel nach -z) ----------------
def spoked(x, z, r, n=12):
    s = 1 if x > 0 else -1
    P = [lathe("rt", (0, 0, 0), [(r - 0.05, -0.03), (r, -0.03), (r, 0.03), (r - 0.05, 0.03), (r - 0.05, -0.03)], "Eisen", 32), lathe("rf", (0, 0, 0), [(r - 0.09, -0.028), (r - 0.05, -0.028), (r - 0.05, 0.028), (r - 0.09, 0.028), (r - 0.09, -0.028)], "Holz_Lack", 32), lathe("rn", (0, 0, 0), [(0.0, -0.1), (0.05, -0.1), (0.075, -0.05), (0.075, 0.05), (0.05, 0.1), (0, 0.11)], "Holz_Lack", 16)]
    for k in range(n): a = 2 * math.pi * k / n; P.append(tube("sp", [(math.cos(a) * 0.06, 0, math.sin(a) * 0.06), (math.cos(a) * (r - 0.07), 0, math.sin(a) * (r - 0.07))], [0.022, 0.014], "Holz_Lack", 6))
    for o in P: rot(o, z=math.pi / 2 * s); o.location = V(x, r, z)
for x in (-0.86, 0.86): spoked(x, 0.85, 0.56, 14); spoked(x, -0.85, 0.46, 12)
body = prism("kk", (0, 0, 0), "x", [(1.12, 0.9), (1.22, 1.45), (1.2, 2.05), (-1.2, 2.05), (-1.22, 1.45), (-1.12, 0.9), (-0.7, 0.68), (0.7, 0.68)], 1.44, "Lack_Schwarz"); subtract(body, [rect_cut((0, 1.72, 0), (2, 0.52, 0.62)), rect_cut((0, 1.72, 0.82), (2, 0.5, 0.42)), rect_cut((0, 1.72, -0.82), (2, 0.5, 0.42)), rect_cut((0, 1.72, 1.2), (0.7, 0.4, 0.6))]); bevel(body, 0.02, 1)
for x in (-0.66, 0.66):
    B(x, 1.72, 0, 0.01, 0.5, 2.1, "Glas_Kutsche", 0)
    s = 1 if x > 0 else -1
    for (y, z, hh, dd) in ((1.99, 0, 0.04, 0.7), (1.45, 0, 0.04, 0.7), (1.72, 0.33, 0.56, 0.04), (1.72, -0.33, 0.56, 0.04)): B(s * 0.73, y, z, 0.03, hh, dd, "Messing", 0.006)
    for z in (-0.33, 0.33): B(s * 0.728, 1.15, z, 0.015, 1.0, 0.012, "Messing", 0)
    B(s * 0.75, 1.3, 0.22, 0.04, 0.03, 0.12, "Messing", 0.008); B(s * 0.8, 0.55, 0, 0.24, 0.04, 0.4, "Eisen"); tube("tr", [(s * 0.72, 0.8, 0.12), (s * 0.8, 0.55, 0.12)], 0.014, "Eisen", 6); tube("tr", [(s * 0.72, 0.8, -0.12), (s * 0.8, 0.55, -0.12)], 0.014, "Eisen", 6)
B(0, 1.72, 1.17, 0.68, 0.38, 0.01, "Glas_Kutsche", 0)
rf = prism("kd", (0, 0, 0), "z", [(0.82, 2.03), (0.8, 2.1), (0.5, 2.24), (0, 2.3), (-0.5, 2.24), (-0.8, 2.1), (-0.82, 2.03)], 2.62, "Lack_Schwarz"); bevel(rf, 0.015, 1, 60); smooth_by_angle(rf, 40)
tube("gl", [(-0.6, 2.42, 1.1), (0.6, 2.42, 1.1), (0.6, 2.42, -0.5), (-0.6, 2.42, -0.5)], 0.013, "Messing", 6, True)
for x in (-0.6, 0.6):
    for z in (1.1, 0.3, -0.5): tube("gs", [(x, 2.2, z), (x, 2.42, z)], 0.01, "Messing", 6)
for z in (-0.85, 0.85):
    tube("ax", [(-0.84, 0.5, z), (0.84, 0.5, z)], 0.035, "Eisen", 8)
    for x in (-0.55, 0.55): tube("fe", [(x, 0.62, z - 0.5), (x, 0.5, z - 0.2), (x, 0.47, z), (x, 0.5, z + 0.2), (x, 0.62, z + 0.5)], 0.022, "Eisen", 6); tube("fe", [(x, 0.62, z - 0.5), (x, 0.72, z - 0.2), (x, 0.74, z), (x, 0.72, z + 0.2), (x, 0.62, z + 0.5)], 0.022, "Eisen", 6)
B(0, 1.2, -1.32, 1.1, 0.08, 0.42, "Leder"); B(0, 0.85, -1.5, 1.1, 0.06, 0.4, "Holz_Lack"); o = B(0, 0, 0, 1.1, 0.5, 0.04, "Holz_Lack"); rot(o, x=-0.35); o.location = V(0, 1.08, -1.76); B(0, 1.45, -1.16, 1.1, 0.42, 0.06, "Leder", 0.02)
for x in (-0.45, 0.45): tube("de", [(x, 0.62, -1.2), (x, 0.66, -1.9), (x * 1.0, 0.85, -2.6), (x * 1.05, 0.95, -3.6)], [0.035, 0.035, 0.03, 0.024], "Holz_Lack", 8)
tube("db", [(-0.45, 0.7, -2.0), (0.45, 0.7, -2.0)], 0.025, "Holz_Lack", 8)
for x in (-0.78, 0.78):
    c = (x, 1.75, -1.12); lathe("kl", c, [(0.02, -0.06), (0.07, 0.0), (0.075, 0.02)], "Messing", 6); lathe("kg", c, [(0.06, 0.02), (0.075, 0.22)], "Lampe", 6); lathe("kh", c, [(0.095, 0.22), (0.05, 0.3), (0.03, 0.36), (0, 0.38)], "Messing", 6)
prop("Kutsche")
# ---------------- Laternenpfahl 3,45 m ----------------
lathe("p", (0, 0, 0), [(0.17, 0), (0.17, 0.08), (0.13, 0.12), (0.12, 0.45), (0.14, 0.48), (0.08, 0.55), (0.055, 0.7), (0.045, 2.6), (0.07, 2.64), (0.07, 2.68), (0.04, 2.72), (0.05, 2.85)], "Eisen", 16)
tube("q", [(-0.22, 2.55, 0), (0.22, 2.55, 0)], 0.014, "Eisen", 8)
for s in (-1, 1): lathe("qk", (s * 0.22, 2.53, 0), [(0, 0), (0.025, 0.01), (0.025, 0.03), (0, 0.04)], "Eisen", 8)
lathe("l", (0, 2.82, 0), [(0.05, 0), (0.09, 0.03), (0.1, 0.05)], "Eisen", 6); lathe("g", (0, 2.88, 0), [(0.095, 0), (0.15, 0.34)], "Lampe", 6)
for k in range(6): a = 2 * math.pi * k / 6; tube("s", [(math.cos(a) * 0.098, 2.88, math.sin(a) * 0.098), (math.cos(a) * 0.155, 3.22, math.sin(a) * 0.155)], 0.009, "Eisen", 6)
lathe("h", (0, 3.22, 0), [(0.19, 0), (0.19, 0.02), (0.08, 0.12), (0.06, 0.17), (0.025, 0.19), (0.03, 0.22), (0, 0.25)], "Eisen", 6)
prop("Laternenpfahl")
# ---------------- Zaun: Pfosten + 2,4-m-Feld (entlang z) ----------------
def rough_post(h=1.15, r=0.075):
    o = cyl("po", (0, 0, 0), r, h, "Holz_Verwittert", 9, r * 0.9); o.data.transform(Matrix.Translation(o.location)); o.location = (0, 0, 0)
    for v in o.data.vertices: v.co += noise.noise_vector(v.co * 5) * 0.012
    o2 = lathe("pk", (0, h, 0), [(r * 0.92, 0), (r * 0.6, 0.05), (0, 0.07)], "Holz_Verwittert", 9)
rough_post(); prop("Zaunpfosten")
for y in (0.42, 0.72, 0.98):
    pts = [(R(-0.012, 0.012), y + R(-0.02, 0.02), z) for z in (-1.26, -0.6, 0, 0.6, 1.26)]; tube("ri", pts, [0.04, 0.046, 0.05, 0.045, 0.038], "Holz_Verwittert", 7)
prop("Zaunfeld")
# ---------------- Schlosstor: Pfeiler mit geflügeltem Eber, Gitterflügel 2,4 × 3,4 ----------------
B(0, 0.25, 0, 1.4, 0.5, 1.4, "Stein", 0.05)
for k in range(9):
    s = 1.18 if k % 2 else 1.22
    for (x, z) in ((-0.3, -0.3), (0.3, -0.3), (-0.3, 0.3), (0.3, 0.3)): B(x * (1.02 if k % 2 else 0.98), 0.5 + 0.42 * (k + 0.5), z, s / 2 - 0.008, 0.412, s / 2 - 0.008, "Stein_Quader", 0.02)
B(0, 4.35, 0, 1.36, 0.14, 1.36, "Stein", 0.03); B(0, 4.5, 0, 1.56, 0.16, 1.56, "Stein", 0.05); B(0, 4.66, 0, 1.2, 0.18, 1.2, "Stein", 0.04)
def meta(balls, mat, voxel=0.03, smooth=2, ratio=0.5):
    bm = bmesh.new()
    for b in balls:
        t = bmesh.new(); bmesh.ops.create_icosphere(t, subdivisions=3, radius=1.0); bmesh.ops.scale(t, vec=Vector((b[3], b[5], b[4])), verts=t.verts)
        if len(b) > 6: bmesh.ops.rotate(t, cent=(0, 0, 0), matrix=b[6], verts=t.verts)
        bmesh.ops.translate(t, vec=V(b[0], b[1], b[2]), verts=t.verts); me = bpy.data.meshes.new("t"); t.to_mesh(me); t.free(); bm.from_mesh(me); bpy.data.meshes.remove(me)
    o = obj("meta", bm, mat); r = o.modifiers.new("r", "REMESH"); r.mode = "VOXEL"; r.voxel_size = voxel; s = o.modifiers.new("s", "SMOOTH"); s.iterations = smooth; s.factor = 0.5; d = o.modifiers.new("d", "DECIMATE"); d.ratio = ratio; bake(o)
    for p in o.data.polygons: p.use_smooth = True
    return o
RX = lambda a: Matrix.Rotation(a, 3, "X"); RY = lambda a: Matrix.Rotation(a, 3, "Y")
E = [(0, 5.3, -0.05, 0.26, 0.28, 0.46), (0, 5.42, 0.32, 0.22, 0.24, 0.24), (0, 5.4, 0.58, 0.13, 0.13, 0.22), (0, 5.36, 0.78, 0.085, 0.085, 0.05), (0, 5.62, 0.05, 0.05, 0.1, 0.4), (0, 5.35, -0.52, 0.03, 0.12, 0.04)]
for s in (-1, 1):
    E += [(s * 0.13, 5.62, 0.4, 0.05, 0.1, 0.04, RY(s * 0.4)), (s * 0.12, 5.34, 0.72, 0.022, 0.08, 0.022, RX(0.5)), (s * 0.09, 5.52, 0.52, 0.03, 0.03, 0.03)]
    for z in (0.26, -0.32): E += [(s * 0.15, 5.05, z, 0.08, 0.2, 0.09), (s * 0.15, 4.85, z + 0.03, 0.05, 0.12, 0.06)]
    for k in range(6): E.append((s * (0.26 + 0.09 * k), 5.72 + 0.05 * k - 0.004 * k * k, -0.1 - 0.05 * k, 0.05, 0.36 - 0.03 * k, 0.1, RY(s * (0.35 + 0.14 * k))))
meta(E, "Skulptur", 0.026, 2, 0.6); prop("Torpfeiler")
# Flügel: Ursprung = Angel, läuft nach +x
for i in range(11): x = 0.12 + i * 0.215; top = 3.1 + 0.35 * (i / 10) ** 1.4; tube("st", [(x, 0.12, 0), (x, top, 0)], 0.016, "Eisen", 8); lathe("sp", (x, top, 0), [(0.016, 0), (0.035, 0.05), (0, 0.17)], "Eisen", 6)
for y in (0.16, 0.5, 1.65, 2.75): B(1.2, y, 0, 2.36, 0.05, 0.045, "Eisen", 0.008)
for x in (0.03, 2.36): B(x, 1.7, 0, 0.055, 3.4, 0.055, "Eisen", 0.01)
def scroll(cx, cy, r, s, a0=0.0, turns=1.4): return tube("sc", [(cx + s * math.cos(a0 + t * turns * 2 * math.pi) * r * (1 - 0.7 * t), cy + math.sin(a0 + t * turns * 2 * math.pi) * r * (1 - 0.7 * t), 0) for t in [i / 26 for i in range(27)]], 0.012, "Eisen", 6)
for i in range(5):
    x = 0.33 + i * 0.43
    scroll(x, 0.33, 0.13, 1); scroll(x + 0.215, 0.33, 0.1, -1); scroll(x, 1.95, 0.2, 1, math.pi / 2); scroll(x, 2.45, 0.2, -1, -math.pi / 2)
cylx("wp", (1.2, 1.25, 0.03), 0.34, 0.05, "Eisen", "z", 32); cylx("wi", (1.2, 1.25, 0.06), 0.28, 0.04, "Messing", "z", 32)
prop("Torfluegel")
# ---------------- Felsen ----------------
for k in range(4):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=4, radius=0.5); sd = Vector((k * 7.3, 1, 2))
    for v in bm.verts:
        n = v.co.normalized(); a = noise.noise(n * 1.3 + sd) * 0.22 + noise.noise(n * 3.1 + sd) * 0.09 + noise.noise(n * 8 + sd) * 0.02
        q = noise.cell(n * 1.9 + sd) * 0.05; v.co = n * (0.5 + a + q); v.co.z = max(v.co.z * 0.72, -0.12)
    o = obj("fe", bm, "Fels"); smooth_by_angle(o, 50); o.location = V(0, 0.1, 0); prop("Fels_%s" % "ABCD"[k])
lathe("ts", (0, 0, 0), [(0.54, -0.1), (0.55, 0.15), (0.5, 0.33), (0.4, 0.4), (0, 0.41)], "Fels", 22)
o = SC.collection.objects[-1]
for v in o.data.vertices: v.co += noise.noise_vector(Vector((v.co.x * 2.2, v.co.y * 2.2, 0.3))) * 0.05 * Vector((1, 1, 0.25)).length * (1 if v.co.z < 0.36 else 0.3)
prop("Trittstein")
# ---------------- toter Baum 8 m ----------------
def ast(p, d, L, r, lvl):
    pts = [p]; rs = [r]; d = d.normalized(); n = 7
    for i in range(n): d = (d + Vector((R(-0.16, 0.16), R(-0.04, 0.12), R(-0.16, 0.16))) * (1 if lvl else 0.35)).normalized(); p = p + d * L / n; pts.append(p); rs.append(r * (1 - 0.82 * (i + 1) / n))
    tube("as", pts, rs, "Rinde_Tot", 12 if lvl == 0 else 7 if lvl == 1 else 5)
    if lvl < 3:
        for k in range((9, 5, 4)[lvl]):
            t = R(0.42, 0.97) if lvl == 0 else R(0.25, 0.95); i = min(n - 1, int(t * n)); a = R(0, 2 * math.pi); side = Vector((math.cos(a), R(0.1, 0.7), math.sin(a)))
            ast(pts[i].lerp(pts[i + 1], t * n - i), (d * 0.5 + side).normalized(), L * R(0.2, 0.34) if lvl == 0 else L * R(0.35, 0.6), rs[i] * R(0.4, 0.6), lvl + 1)
ast(Vector((0, -0.1, 0)), Vector((0, 1, 0)), 8.1, 0.44, 0)
for k in range(7): a = k * 0.9 + R(-0.2, 0.2); tube("wu", [(math.cos(a) * 0.2, 0.5, math.sin(a) * 0.2), (math.cos(a) * 0.5, 0.18, math.sin(a) * 0.5), (math.cos(a) * 0.95, -0.02, math.sin(a) * 0.95), (math.cos(a) * 1.3, -0.12, math.sin(a) * 1.3)], [0.2, 0.15, 0.08, 0.03], "Rinde_Tot", 8)
prop("Baum_Tot")
# ---------------- Schloss in der Ferne (≈ 50 × 40 m, Ursprung Mitte unten) ----------------
def fwin(x, y, z, w, h, ax, out): prism("fw", (x, y, z), ax, rarch(w, h, 6), 0.12, "Glas_Fern")
def ftower(x, z, r, h, rh, seg=20, wins=9):
    lathe("ft", (x, 0, z), [(r * 1.06, -14), (r * 1.03, h * 0.3), (r, h * 0.31), (r, h - 1.2), (r + 0.5, h - 0.4), (r + 0.5, h + 0.2), (0, h + 0.2)], "Stein_Fern", seg); lathe("fd", (x, h + 0.2, z), [(r + 0.75, 0), (r * 0.7, rh * 0.36), (r * 0.36, rh * 0.68), (0, rh)], "Dach_Fern", seg); tube("fs", [(x, h + rh, z), (x, h + rh + 1.6, z)], [0.1, 0.02], "Dach_Fern", 5)
    for k in range(wins):
        a = R(0, 2 * math.pi); y = R(h * 0.35, h - 2.2); o = prism("fw", (0, 0, 0), "z", rarch(0.55, 1.3, 6), 0.15, "Glas_Fern"); rot(o, y=math.pi / 2 - a); o.location = V(x + math.cos(a) * r, y, z + math.sin(a) * r)
    if r > 2.6:
        for k in range(int(r * 5)): a = 2 * math.pi * k / int(r * 5); o = B(0, 0, 0, 0.5, 0.7, 0.35, "Stein_Fern", 0); rot(o, y=math.pi / 2 - a); o.location = V(x + math.cos(a) * (r + 0.4), h + 0.5, z + math.sin(a) * (r + 0.4))
def fhall(x, z, w, d, h, rise, along, nw):
    B(x, h / 2 - 7, z, w, h + 14, d, "Stein_Fern", 0)
    if along == "x": o = prism("fd", (x, h, z), "x", [(-d / 2 - 0.5, 0), (d / 2 + 0.5, 0), (0, rise)], w + 0.6, "Dach_Fern")
    else: o = prism("fd", (x, h, z), "z", [(-w / 2 - 0.5, 0), (w / 2 + 0.5, 0), (0, rise)], d + 0.6, "Dach_Fern")
    L = w if along == "x" else d
    for k in range(nw):
        t = -L / 2 + L * (k + 0.5) / nw
        for s in (-1, 1):
            c = (x + t, z + s * d / 2) if along == "x" else (x + s * w / 2, z + t); ax = "z" if along == "x" else "x"
            prism("fw", (c[0], h * 0.38, c[1]), ax, rarch(L / nw * 0.34, h * 0.42, 6), 0.2, "Glas_Fern")
            t2 = t + L / nw / 2; c = (x + t2, z + s * (d / 2 + 0.35)) if along == "x" else (x + s * (w / 2 + 0.35), z + t2)
            if k < nw - 1: B(c[0], h * 0.42 - 6, c[1], 0.7, h * 0.84 + 12, 0.7, "Stein_Fern", 0); lathe("fi", (c[0], h * 0.84, c[1]), [(0.35, 0), (0.0, 1.8)], "Dach_Fern", 4)
fhall(-9, 6, 26, 9, 12, 7, "x", 8); fhall(9, -4, 11, 22, 10, 6.5, "z", 6); fhall(18, 6, 12, 8, 8, 5, "x", 4); fhall(-14, -8, 16, 8, 9, 5, "x", 5)
for a in ((-23, 7, 3.4, 26, 10), (4.5, 8.5, 4.2, 33, 13), (13, -14, 3.6, 28, 11), (-5, -6, 5.0, 40, 15), (-1.2, -1.5, 2.2, 47, 9), (25, 4, 3.0, 22, 9), (-22, -11, 2.8, 19, 8), (19, -9, 2.4, 34, 9), (-12, 11.5, 1.8, 17, 6), (0, 12, 1.6, 15, 6), (10, 11, 2.2, 20, 7.5), (-17, 1, 2.4, 24, 8), (22, 11, 1.7, 13, 5), (6, -8, 2.0, 24, 8)): ftower(*a, wins=int(4 + a[3] / 4))
prop("Schloss_Fern")
export(OUT)
