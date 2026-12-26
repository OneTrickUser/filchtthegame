# Große Halle → assets/env/halle.glb. Wandmodule: Innenseite +z, Ursprung unten Mitte. Möbel: Ursprung unten Mitte, Vorderseite +z.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "halle.glb")
random.seed(23); R = random.uniform
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
def lat(x, y, z, prof, mat, seg=20): return lathe("l", (x, y, z), prof, mat, seg)
def ball(x, y, z, r, mat, s=(1, 1, 1), jit=0.0, sub=2):
    t = bmesh.new(); bmesh.ops.create_icosphere(t, subdivisions=sub, radius=r)
    for v in t.verts: q = v.co.normalized(); v.co = Vector((v.co.x * s[0], v.co.y * s[2], v.co.z * s[1])) * (1 + jit * (noise.noise(q * 2.3 + Vector((x * 9, y * 7, z * 5)))))
    o = obj("k", t, mat); o.location = V(x, y, z); smooth_by_angle(o, 80); return o
from mathutils import noise
H = 13.0; JB = 7.0
# ---------------- Wandjoch 7 × 13 m: Sockel mit Blendarkade, Gesims, dreibahniges Maßwerkfenster, Wandpfeiler links ----------------
def pfeiler(x, h=H):
    B(x, h / 2, 0.16, 0.95, h, 0.36, "Stein_Wand", 0.04)
    for dx, r in ((-0.30, 0.10), (0.30, 0.10), (0, 0.19)):
        z = 0.40 if dx == 0 else 0.34
        lat(x + dx, 0, z, [(r * 1.9, 0), (r * 1.9, 0.18), (r * 1.55, 0.24), (r * 1.6, 0.32), (r * 1.1, 0.40), (r, 0.46), (r, 8.0), (r * 1.25, 8.04), (r * 1.1, 8.12), (r * 1.3, 8.3), (r * 2.0, 8.62), (r * 2.1, 8.7), (r * 2.1, 8.84), (0, 8.84)], "Stein_Trim", 16)
    B(x, 8.95, 0.30, 1.15, 0.2, 0.75, "Stein_Trim", 0.03); B(x, 0.25, 0.22, 1.12, 0.5, 0.55, "Stein_Trim", 0.03)
def bogen(cx, y0, w, s, z, d, dep, mat="Stein_Trim", R_=None):      # Rahmenprofil entlang des Spitzbogens
    a = arch_pts(w, s, R_, 12); b = arch_pts(w + 2 * d, s, (R_ or w * 0.85) + d, 12)
    bm = bmesh.new(); n = len(a); F = []
    for zz in (z, z + dep): F.append([[bm.verts.new(V(cx + p[0], y0 + p[1], zz)) for p in q] for q in (a, b)])
    for i in range(n - 1):
        (a0, b0), (a1, b1) = F
        bm.faces.new((a1[i], a1[i + 1], b1[i + 1], b1[i])); bm.faces.new((a0[i], a1[i], a1[i + 1], a0[i + 1])); bm.faces.new((b0[i], b0[i + 1], b1[i + 1], b1[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); return obj("bg", bm, mat)
def joch(name, mots):
    w = box("wand", (0, H / 2, -0.4), (JB, H, 0.8), "Stein_Wand", 0); W, S, Y = 3.5, 4.3, 4.6
    subtract(w, [cutter((0, Y, -0.4), "z", W, S, 1.4)])
    ap = apex(W, S); bogen(0, Y, W, S, -0.12, 0.22, 0.24); bogen(0, Y, W - 0.2, S, -0.45, 0.12, 0.25)
    B(0, Y - 0.07, 0.02, W + 0.7, 0.16, 0.5, "Stein_Trim", 0.03)
    # drei Bahnen: Glas mit Motiv, darüber ein Maßwerkkreis
    bw = W / 3
    for k, m in enumerate(mots):
        x = (k - 1) * bw; hh = S - 0.75 + (0.45 if k == 1 else 0)
        prism("g", (x, Y, -0.42), "z", arch_pts(bw - 0.12, hh, None, 8), 0.02, "Hallenglas_" + m, uv=True); bogen(x, Y, bw - 0.12, hh, -0.47, 0.07, 0.16)
        for yy in (hh * 0.33, hh * 0.66): B(x, Y + yy, -0.40, bw - 0.1, 0.035, 0.035, "Eisen", 0)
    for x in (-bw / 2, bw / 2): B(x, Y + S * 0.42, -0.38, 0.13, S * 0.84, 0.24, "Stein_Trim", 0.03)
    prism("ruecken", (0, Y, -0.50), "z", arch_pts(W, S, None, 12), 0.03, "Glas_Nacht", uv=True)
    for cx, cy, r in ((-0.74, Y + S + 0.45, 0.42), (0.74, Y + S + 0.45, 0.42), (0, Y + S + 1.55, 0.5)):
        tube("ring", [(cx + math.cos(a) * r, cy + math.sin(a) * r, -0.39) for a in [2 * math.pi * i / 28 for i in range(28)]], 0.055, "Stein_Trim", 8, True)
        for q in range(4): a = math.pi / 4 + q * math.pi / 2; tube("pass", [(cx + math.cos(a) * r * 0.5 + math.cos(t) * r * 0.42, cy + math.sin(a) * r * 0.5 + math.sin(t) * r * 0.42, -0.39) for t in [2 * math.pi * i / 14 for i in range(14)]], 0.03, "Stein_Trim", 6, True)
        prism("rg", (cx, cy, -0.44), "z", [(math.cos(2 * math.pi * i / 24) * r, math.sin(2 * math.pi * i / 24) * r) for i in range(24)], 0.02, "Glas_Rosette", uv=True)
    # Blendarkade unten
    n = 4; aw = (JB - 1.3) / n
    B(0, 0.30, 0.10, JB, 0.6, 0.22, "Stein_Trim", 0.03); B(0, 3.62, 0.08, JB, 0.16, 0.26, "Stein_Trim", 0.03); B(0, 3.44, 0.04, JB, 0.14, 0.12, "Stein_Trim", 0.02)
    for k in range(n):
        x = (k - (n - 1) / 2) * aw; bogen(x, 0.6, aw - 0.36, 1.65, -0.02, 0.13, 0.16)
        B(x, 0.62, 0.12, aw - 0.4, 0.06, 0.2, "Stein_Trim", 0.015)
    for k in range(n + 1):
        x = (k - n / 2) * aw; lat(x, 0.6, 0.12, [(0.12, 0), (0.12, 0.08), (0.075, 0.14), (0.065, 0.2), (0.065, 1.45), (0.09, 1.48), (0.085, 1.52), (0.14, 1.68), (0.14, 1.74), (0, 1.74)], "Stein_Trim", 12)
    B(0, H - 0.2, 0.12, JB, 0.4, 0.3, "Stein_Trim", 0.03); B(0, H - 0.5, 0.06, JB, 0.12, 0.18, "Stein_Trim", 0.02)
    pfeiler(-JB / 2); prop(name)
joch("Halle_Joch_A", ("stern", "mond", "kelch")); joch("Halle_Joch_B", ("baum", "schluessel", "stern"))
pfeiler(0); prop("Halle_Pfeiler")
B(0, H / 2, -0.4, 1.0, H, 0.8, "Stein_Wand", 0); B(0, 0.30, 0.10, 1.0, 0.6, 0.22, "Stein_Trim", 0.02); B(0, 3.62, 0.08, 1.0, 0.16, 0.26, "Stein_Trim", 0.02); B(0, H - 0.2, 0.12, 1.0, 0.4, 0.3, "Stein_Trim", 0.02); prop("Halle_Rest")      # 1 m Wand (streckbar)
# ---------------- Stirnwände (19,6 m breit) ----------------
WB = 19.6
w = box("wand", (0, H / 2, -0.4), (WB, H, 0.8), "Stein_Wand", 0); subtract(w, [cutter((0, 0, -0.4), "z", 4.0, 3.4, 1.4)] + [prism("cut", (0, 9.6, -0.4), "z", [(math.cos(2 * math.pi * i / 40) * 1.5, math.sin(2 * math.pi * i / 40) * 1.5) for i in range(40)], 1.4, None, CUT)])
bogen(0, 0, 4.0, 3.4, -0.10, 0.34, 0.32); bogen(0, 0, 3.75, 3.4, -0.32, 0.13, 0.24); A = arch_pts(3.8, 3.4, 4.0 * 0.85, 12); prism("tuer", (0, 0, -0.34), "z", A, 0.14, "Holz_Tuer")
for k in range(-6, 7):
    if k: B(k * 0.29, 1.95, -0.262, 0.02, 3.8, 0.012, "Eisen", 0)
B(0, 2.6, -0.255, 0.05, 5.1, 0.03, "Eisen", 0.004)
for s in (-1, 1):
    for y in (0.6, 1.9, 3.3):
        B(s * 0.98, y, -0.25, 1.75, 0.11, 0.035, "Eisen", 0.008)
        for q in range(6): lz_ = lathe("n", (0, 0, 0), [(0.03, 0), (0.024, 0.016), (0, 0.022)], "Eisen", 8); rot(lz_, x=math.pi / 2); lz_.location = V(s * (0.25 + q * 0.29), y, -0.232)
    tube("r", [(s * 0.32 + math.cos(a) * 0.13, 1.45 + math.sin(a) * 0.13, -0.2) for a in [2 * math.pi * i / 20 for i in range(20)]], 0.018, "Messing", 8, True); ball(s * 0.32, 1.58, -0.21, 0.045, "Messing")
CR = lambda r, n=40: [(math.cos(2 * math.pi * i / n) * r, math.sin(2 * math.pi * i / n) * r) for i in range(n)]
prism("ro", (0, 9.6, -0.42), "z", CR(1.5), 0.02, "Glas_Rosette", uv=True)
for r, t, z in ((1.56, 0.13, 0.02), (1.42, 0.07, -0.3), (0.5, 0.05, -0.38)): tube("rr", [(x, 9.6 + y, z) for x, y in CR(r)], t, "Stein_Trim", 8, True)
for i in range(12): a = 2 * math.pi * i / 12; tube("sp", [(math.cos(a) * 0.5, 9.6 + math.sin(a) * 0.5, -0.38), (math.cos(a) * 1.42, 9.6 + math.sin(a) * 1.42, -0.38)], 0.04, "Stein_Trim", 6)
for s in (-1, 1): B(s * (WB / 4 + 1.17), 0.30, 0.10, WB / 2 - 2.34, 0.6, 0.22, "Stein_Trim", 0.03); B(s * (WB / 4 + 1.17), 3.62, 0.08, WB / 2 - 2.34, 0.16, 0.26, "Stein_Trim", 0.03)
B(0, 6.6, 0.08, WB, 0.16, 0.26, "Stein_Trim", 0.03); B(0, H - 0.2, 0.12, WB, 0.4, 0.3, "Stein_Trim", 0.03); prop("Halle_Stirn_Tuer")
# hinter dem Lehrertisch: hohes fünfbahniges Fenster
w = box("wand", (0, H / 2, -0.4), (WB, H, 0.8), "Stein_Wand", 0); W, S, Y = 6.6, 4.9, 3.9; RR = W * 0.62; subtract(w, [cutter((0, Y, -0.4), "z", W, S, 1.4, RR)])
bogen(0, Y, W, S, -0.12, 0.30, 0.30, R_=RR); bogen(0, Y, W - 0.25, S, -0.45, 0.14, 0.28, R_=RR - 0.12); B(0, Y - 0.08, 0.05, W + 1.0, 0.2, 0.6, "Stein_Trim", 0.03); prism("ruecken", (0, Y, -0.50), "z", arch_pts(W, S, RR, 14), 0.03, "Glas_Nacht", uv=True)
bw = W / 5
for k, m in enumerate(("baum", "kelch", "stern", "mond", "schluessel")):
    x = (k - 2) * bw; hh = S - 0.5 + (0.0, 0.7, 1.2)[2 - abs(k - 2)]
    prism("g", (x, Y, -0.42), "z", arch_pts(bw - 0.13, hh, None, 8), 0.02, "Hallenglas_" + m, uv=True); bogen(x, Y, bw - 0.13, hh, -0.47, 0.075, 0.18)
    for yy in (0.25, 0.5, 0.75): B(x, Y + hh * yy, -0.40, bw - 0.1, 0.035, 0.035, "Eisen", 0)
    if k < 4: B(x + bw / 2, Y + 2.3, -0.38, 0.14, 4.6, 0.26, "Stein_Trim", 0.03)
for cx, cy, r in ((0, Y + S + 2.3, 0.5), (-1.15, Y + S + 1.55, 0.42), (1.15, Y + S + 1.55, 0.42)):
    tube("ring", [(cx + x, cy + y, -0.39) for x, y in CR(r, 28)], 0.055, "Stein_Trim", 8, True); prism("rg", (cx, cy, -0.44), "z", CR(r, 24), 0.02, "Glas_Rosette", uv=True)
B(0, 0.30, 0.10, WB, 0.6, 0.22, "Stein_Trim", 0.03); B(0, 3.42, 0.08, WB, 0.16, 0.26, "Stein_Trim", 0.03); B(0, H - 0.2, 0.12, WB, 0.4, 0.3, "Stein_Trim", 0.03)
for s in (-1, 1):
    for x in (4.6, 9.2): B(s * x, H / 2, 0.12, 0.7, H, 0.3, "Stein_Wand", 0.04)
prop("Halle_Stirn_Fenster")
# ---------------- Hammerbalken-Binder (Spannweite 18 m, Ursprung auf Kämpferhöhe 9 m) ----------------
def balk(p, q, w, h, m="Holz_Balken"):
    p, q = Vector(p), Vector(q); d = q - p; o = B(0, 0, 0, d.length, h, w, m, 0.02); rot(o, z=math.atan2(d.y, d.x)); c = (p + q) / 2; o.location = V(*c)
def bogenbalken(p, q, r, w, h, seg=12):      # Viertelkreis-Knagge
    p, q = Vector(p), Vector(q); pr = None
    for i in range(seg + 1):
        t = math.pi / 2 * i / seg; c = Vector((p.x + (q.x - p.x) * (1 - math.cos(t)), p.y + (q.y - p.y) * math.sin(t), 0))
        if pr: balk(pr - (c - pr) * 0.08, c + (c - pr) * 0.08, w, h)
        pr = c
for s in (-1, 1):
    balk((s * 9.0, 0.0, 0), (s * 9.0, 4.4, 0), 0.34, 0.30); balk((s * 9.1, 2.6, 0), (s * 5.7, 2.6, 0), 0.40, 0.42); bogenbalken((s * 8.8, 0.1, 0), (s * 6.0, 2.42, 0), 1, 0.22, 0.26)
    balk((s * 5.9, 2.7, 0), (s * 5.9, 6.6, 0), 0.34, 0.34); balk((s * 9.4, 3.9, 0), (0, 9.6, 0), 0.34, 0.42); bogenbalken((s * 5.75, 2.9, 0), (s * 0.4, 7.1, 0), 1, 0.22, 0.28)
    lat(s * 5.9, 1.75, 0, [(0, 0), (0.05, 0.04), (0.09, 0.14), (0.05, 0.24), (0.13, 0.36), (0.22, 0.46), (0.22, 0.66), (0, 0.66)], "Holz_Balken", 14); lat(s * 5.9, 1.62, 0, [(0, 0), (0.05, 0.03), (0.06, 0.09), (0, 0.15)], "Messing", 12)
    for x in (7.0, 8.0): balk((s * x, 2.8, 0), (s * x, 3.9 + (9.4 - x) * 0.606, 0), 0.16, 0.16)
balk((-3.9, 7.2, 0), (3.9, 7.2, 0), 0.34, 0.38); balk((0, 7.3, 0), (0, 9.4, 0), 0.3, 0.3); lat(0, 6.55, 0, [(0, 0), (0.06, 0.04), (0.10, 0.16), (0.2, 0.34), (0.2, 0.5), (0, 0.5)], "Holz_Balken", 14)
prop("Halle_Binder")
# ---------------- Haustisch-Element 3 m + Bank ----------------
for k in range(4): B(R(-0.003, 0.003), 0.735 + R(-0.002, 0.002), 0, 0.27, 0.06, 2.996, "Holz_Tisch", 0.008).location.x += (k - 1.5) * 0.274
for s in (-1, 1): B(s * 0.43, 0.665, 0, 0.05, 0.09, 2.996, "Holz_Tisch", 0.008)
for z in (-0.95, 0.95):
    B(0, 0.67, z, 0.98, 0.08, 0.13, "Holz_Tisch", 0.012); B(0, 0.05, z, 0.84, 0.1, 0.17, "Holz_Tisch", 0.02)
    for s in (-1, 1): lat(s * 0.22, 0.1, z, [(0.075, 0), (0.075, 0.04), (0.05, 0.07), (0.072, 0.16), (0.085, 0.27), (0.05, 0.37), (0.045, 0.42), (0.075, 0.46), (0.075, 0.54), (0, 0.54)], "Holz_Tisch", 14)
B(0, 0.24, 0, 0.12, 0.07, 3.0, "Holz_Tisch", 0.01); prop("Haustisch")
for k in range(2): B((k - 0.5) * 0.17, 0.42, 0, 0.165, 0.045, 2.996, "Holz_Tisch", 0.01)
for z in (-1.1, 0, 1.1):
    prism("bw", (0, 0, z), "z", [(-0.17, 0), (-0.09, 0), (-0.05, 0.08), (0.05, 0.08), (0.09, 0), (0.17, 0), (0.12, 0.2), (0.15, 0.398), (-0.15, 0.398), (-0.12, 0.2)], 0.055, "Holz_Tisch")
B(0, 0.30, 0, 0.035, 0.12, 2.9, "Holz_Tisch", 0.005); prop("Hallenbank")
# ---------------- Lehrertisch 12 m: geschnitzte Front zum Saal, hinten offen ----------------
for k in range(4): B(0, 0.76, (k - 1.5) * 0.26, 12.0, 0.07, 0.257, "Holz_Tisch", 0.012)
B(0, 0.69, 0.46, 11.7, 0.08, 0.06, "Holz_Tisch", 0.01); B(0, 0.06, 0.42, 11.6, 0.12, 0.1, "Holz_Tisch", 0.015); B(0, 0.38, 0.40, 11.5, 0.56, 0.03, "Holz_Dunkel", 0.0)
for k in range(13):
    x = -5.7 + k * 0.95; B(x, 0.38, 0.43, 0.12, 0.6, 0.09, "Holz_Tisch", 0.012)
    if k < 12:
        bogen(x + 0.475, 0.12, 0.62, 0.2, 0.42, 0.05, 0.04, "Holz_Tisch", 0.36); o = lathe("ro", (0, 0, 0), [(0.075, 0), (0.07, 0.015), (0.04, 0.012), (0.03, 0.03), (0, 0.035)], "Gold_Geschirr", 12); rot(o, x=math.pi / 2); o.location = V(x + 0.475, 0.36, 0.415)
for x in (-5.8, -2.0, 2.0, 5.8): B(x, 0.36, -0.42, 0.1, 0.72, 0.1, "Holz_Tisch", 0.012)
prop("Lehrertisch")
def laeufer(L, w, y, over):      # Tischläufer mit Überhang
    bm = bmesh.new(); uvl = bm.loops.layers.uv.new("UVMap"); P = [(-w / 2 - 0.012, y - over), (-w / 2 - 0.012, y - 0.02), (-w / 2 + 0.02, y + 0.005), (w / 2 - 0.02, y + 0.005), (w / 2 + 0.012, y - 0.02), (w / 2 + 0.012, y - over)]
    n = 60; G = [[bm.verts.new(V(-L / 2 + L * i / n, p[1], p[0] + (0.014 * math.sin(i * 1.7) * (1 if p[0] > 0 else -1) if k in (0, 5) else 0))) for k, p in enumerate(P)] for i in range(n + 1)]
    for i in range(n):
        for k in range(5): bm.faces.new((G[i][k], G[i + 1][k], G[i + 1][k + 1], G[i][k + 1]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); smooth_by_angle(obj("tl", bm, "Stoff_Rot"), 50)
laeufer(11.0, 1.05, 0.80, 0.26); prop("Tischlaeufer")
# ---------------- Stühle ----------------
def stuhl(name, W, HB, holz, stoff, gold):
    for sx in (-1, 1):
        lat(sx * (W / 2 - 0.04), 0, 0.22, [(0.035, 0), (0.045, 0.03), (0.028, 0.08), (0.042, 0.2), (0.03, 0.3), (0.045, 0.4), (0, 0.4)], holz, 12); B(sx * (W / 2 - 0.04), HB / 2, -0.24, 0.07, HB, 0.07, holz, 0.012); B(sx * (W / 2 - 0.04), 0.14, 0, 0.04, 0.05, 0.44, holz, 0.006)
        lat(sx * (W / 2 - 0.04), HB, -0.24, [(0.05, 0), (0.05, 0.02), (0.025, 0.04), (0.055, 0.10), (0.04, 0.15), (0.0, 0.20)], "Gold_Geschirr" if gold else holz, 12)
        tube("al", [(sx * (W / 2 - 0.02), 0.70, -0.22), (sx * (W / 2 - 0.02), 0.71, 0.05), (sx * (W / 2 - 0.02), 0.68, 0.20), (sx * (W / 2 - 0.02), 0.62, 0.25), (sx * (W / 2 - 0.02), 0.60, 0.22)], 0.028, holz, 10); lat(sx * (W / 2 - 0.02), 0.42, 0.17, [(0.03, 0), (0.02, 0.08), (0.032, 0.16), (0.022, 0.27), (0, 0.27)], holz, 10)
    B(0, 0.39, 0, W, 0.07, 0.52, holz, 0.012); B(0, 0.435, 0.0, W - 0.1, 0.05, 0.44, stoff, 0.022); B(0, 0.45 + (HB - 0.5) / 2, -0.245, W - 0.1, HB - 0.55, 0.035, holz, 0.005); B(0, 0.62 + (HB - 0.9) / 2, -0.222, W - 0.2, HB - 0.85, 0.035, stoff, 0.016)
    prism("kr", (0, HB - 0.08, -0.24), "z", [(-W / 2 + 0.02, 0), (W / 2 - 0.02, 0), (W / 2 - 0.05, 0.09), (W * 0.22, 0.14), (0, 0.30 if gold else 0.2), (-W * 0.22, 0.14), (-W / 2 + 0.05, 0.09)], 0.06, holz)
    if gold:
        o = lathe("so", (0, 0, 0), [(0.09, 0), (0.085, 0.02), (0.05, 0.015), (0.04, 0.035), (0, 0.045)], "Gold_Geschirr", 18); rot(o, x=math.pi / 2); o.location = V(0, HB + 0.05, -0.21)
        for a in range(12): t = a * math.pi / 6; tube("st", [(math.cos(t) * 0.09, HB + 0.05 + math.sin(t) * 0.09, -0.2), (math.cos(t) * 0.15, HB + 0.05 + math.sin(t) * 0.15, -0.21)], [0.012, 0.002], "Gold_Geschirr", 6)
    else: ball(0, HB + 0.04, -0.205, 0.03, "Messing")
    prop(name)
stuhl("Lehrerstuhl", 0.62, 1.25, "Holz_Tisch", "Stoff_Rot", False); stuhl("Thron", 0.80, 1.72, "Gold_Geschirr", "Stoff_Violett", True)
# ---------------- Podest mit zwei Stufen (17 × 5 m, Höhe 0,5) ----------------
B(0, 0.24, -0.3, 17.6, 0.48, 4.4, "Stein_Trim", 0.0)
for k, (z, y) in enumerate(((1.95, 0.46), (2.25, 0.29), (2.55, 0.12))): B(0, y - 0.04, z, 17.6, 0.08, 0.36, "Stein_Trim", 0.02); B(0, (y - 0.08) / 2, z - 0.02, 17.6, y - 0.08, 0.28, "Stein_Wand", 0)
B(0, 0.492, -0.35, 17.5, 0.02, 4.25, "Holz_Tisch", 0.0); prop("Podest")
# ---------------- Eulenpult ----------------
lat(0, 0, 0, [(0.30, 0), (0.30, 0.05), (0.20, 0.09), (0.12, 0.16), (0.07, 0.24), (0.06, 0.45), (0.10, 0.52), (0.06, 0.60), (0.07, 0.78), (0.14, 0.84), (0.14, 0.88), (0, 0.88)], "Gold_Geschirr", 24); ball(0, 1.04, 0.0, 0.135, "Gold_Geschirr", (1, 1.3, 0.9)); ball(0, 1.22, 0.03, 0.105, "Gold_Geschirr", (1.1, 0.9, 1))
for s in (-1, 1):
    ball(s * 0.045, 1.235, 0.12, 0.028, "Glas_Bernstein"); tube("oh", [(s * 0.07, 1.29, 0.04), (s * 0.095, 1.36, 0.03)], [0.025, 0.003], "Gold_Geschirr", 6)
    for q in range(6):
        t = q / 5; tube("fl", [(s * 0.11, 1.12, -0.02 - 0.01 * q), (s * (0.24 + 0.05 * t), 1.20 + 0.03 * t - 0.05 * q * 0.4, -0.05), (s * (0.40 - 0.10 * t), 1.16 - 0.09 * q * 0.7, -0.07)], [0.03, 0.035, 0.008], "Gold_Geschirr", 6)
ball(0, 1.20, 0.135, 0.02, "Gold_Geschirr", (0.6, 1.4, 1)); o = B(0, 1.42, -0.02, 0.56, 0.03, 0.40, "Gold_Geschirr", 0.008); rot(o, x=0.45); o.location = V(0, 1.42, -0.02); o = B(0, 0, 0, 0.44, 0.03, 0.32, "Papier", 0.006); rot(o, x=0.45); o.location = V(0, 1.45, -0.01); prop("Eulenpult")
# ---------------- Stundengläser der Häuser ----------------
def glasprof(h): return [(0.20, 0.0), (0.25, 0.12), (0.26, 0.4), (0.22, 0.68), (0.10, 0.86), (0.04, 0.92), (0.10, 0.98), (0.22, 1.16), (0.26, 1.44), (0.25, 1.72), (0.20, 1.84)]
lat(0, 0.36, 0, glasprof(1), "Glas_Klar", 28)
for y in (0.27, 2.2): lat(0, y, 0, [(0, 0), (0.36, 0), (0.38, 0.03), (0.34, 0.08), (0.28, 0.10), (0, 0.10)], "Messing", 28)
for a in range(4): t = math.pi / 4 + a * math.pi / 2; lat(math.cos(t) * 0.31, 0.35, math.sin(t) * 0.31, [(0.03, 0), (0.03, 0.05), (0.016, 0.08), (0.02, 0.9), (0.032, 0.94), (0.02, 0.98), (0.016, 1.78), (0.03, 1.82), (0.03, 1.87), (0, 1.87)], "Messing", 10)
B(0, 0.13, 0, 0.9, 0.26, 0.9, "Stein_Trim", 0.03); prop("Stundenglas")
for k in range(260):
    q = R(0, 1); y = 0.40 + 0.52 * q ** 0.8; r = 0.22 * math.sqrt(R(0, 1)) * (1 - 0.35 * max(0, (y - 0.7) / 0.22)); a = R(0, 6.28); t = bmesh.new(); bmesh.ops.create_icosphere(t, subdivisions=1, radius=R(0.026, 0.04)); o = obj("e", t, "Edelstein"); o.location = V(math.cos(a) * r, y, math.sin(a) * r)
for k in range(150): y = R(1.42, 1.95); a = R(0, 6.28); r = 0.22 * math.sqrt(R(0, 1)); t = bmesh.new(); bmesh.ops.create_icosphere(t, subdivisions=1, radius=R(0.026, 0.04)); o = obj("e", t, "Edelstein"); o.location = V(math.cos(a) * r, y, math.sin(a) * r)
prop("Edelsteine")
# ---------------- Banner mit Falten (1,8 × 4,2, hängt von y=0 nach unten) ----------------
def banner(name, W, HH, mat):
    bm = bmesh.new(); uvl = bm.loops.layers.uv.new("UVMap"); nx, ny = 28, 40; G = []
    for j in range(ny + 1):
        v = j / ny; row = []
        for i in range(nx + 1):
            u = i / nx; tip = 0.45 * (1 - abs(u - 0.5) * 2) ; y = -(HH - 0.45 + tip) * v; z = (0.015 + 0.055 * v) * math.sin(u * 14 + v * 0.7) + 0.03 * v * math.sin(u * 5.1 + 1.0); row.append((bm.verts.new(V((u - 0.5) * W * (1 - 0.03 * math.sin(v * 3)), y, z)), (u, 1 - (HH - 0.45 + tip) * v / HH)))
        G.append(row)
    for j in range(ny):
        for i in range(nx):
            q = (G[j][i], G[j + 1][i], G[j + 1][i + 1], G[j][i + 1]); f = bm.faces.new([a[0] for a in q])
            for l, a in zip(f.loops, q): l[uvl].uv = a[1]
    o = obj("bn", bm, mat); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.012; bake(o); smooth_by_angle(o, 60)
    tube("st", [(-W / 2 - 0.12, 0.02, 0), (W / 2 + 0.12, 0.02, 0)], 0.032, "Messing", 10)
    for s in (-1, 1): ball(s * (W / 2 + 0.14), 0.02, 0, 0.06, "Messing"); tube("sl", [(s * W * 0.4, 0.02, 0), (0, 0.42, 0)], 0.01, "Seil", 6)
    prop(name)
for h in "gsrhw": banner("Hallenbanner_" + h, 1.8, 4.2, "Banner_" + h)
# ---------------- Geschirr und Speisen (Ursprung auf der Tischplatte) ----------------
G_ = "Gold_Geschirr"
lat(0, 0, 0, [(0.09, 0), (0.10, 0.006), (0.125, 0.018), (0.14, 0.022), (0.14, 0.026), (0.12, 0.024), (0.09, 0.012), (0, 0.011)], G_, 26)
for s, l in ((-1, 0.17), (1, 0.18)): B(s * 0.175, 0.006, 0, 0.012, 0.006, l * 0.6, G_, 0.002).location.y -= 0.03; B(s * 0.175, 0.007, -0.05, 0.024 if s < 0 else 0.02, 0.005, 0.07, G_, 0.002)
lat(0.17, 0, -0.17, [(0.038, 0), (0.038, 0.006), (0.012, 0.018), (0.010, 0.05), (0.018, 0.06), (0.012, 0.07), (0.034, 0.09), (0.042, 0.13), (0.044, 0.165), (0.040, 0.165), (0.036, 0.13), (0, 0.10)], G_, 20); prop("Gedeck")
def platte(a=1.0): o = lat(0, 0, 0, [(0.10, 0), (0.11, 0.01), (0.19, 0.03), (0.215, 0.034), (0.215, 0.04), (0.18, 0.036), (0.10, 0.018), (0, 0.016)], G_, 28); o.scale = (a, 1, 1)
def schale(r=0.15, h=0.09): lat(0, 0, 0, [(r * 0.5, 0), (r * 0.5, 0.012), (r * 0.3, 0.02), (r * 0.7, h * 0.45), (r * 0.97, h * 0.9), (r * 1.03, h), (r * 0.96, h), (r * 0.6, h * 0.5), (0, h * 0.35)], G_, 26)
platte(1.35); ball(0, 0.10, 0, 0.105, "Braten", (1.35, 0.85, 1.0), 0.18, 3); ball(0.13, 0.085, 0, 0.05, "Braten", (1, 0.9, 1.4), 0.15)
for s in (-1, 1): ball(-0.05, 0.09, s * 0.095, 0.055, "Braten", (1.5, 0.9, 0.9), 0.1); tube("kn", [(-0.10, 0.08, s * 0.095), (-0.17, 0.095, s * 0.075), (-0.215, 0.105, s * 0.065)], [0.036, 0.016, 0.011], "Braten", 8); ball(-0.222, 0.107, s * 0.063, 0.017, "Knochen"); ball(0.04, 0.10, s * 0.11, 0.035, "Braten", (1.6, 0.7, 0.6), 0.1)
for k in range(14): a = k * 0.449 + R(-0.1, 0.1); ball(math.cos(a) * 0.24, 0.055, math.sin(a) * 0.165, R(0.022, 0.03), random.choice(("Kartoffel", "Kartoffel", "Moehre")), (1.2, 0.9, 1), 0.2)
for k in range(10): a = R(0, 6.28); ball(math.cos(a) * 0.20, 0.05, math.sin(a) * 0.14, 0.03, "Gruen", (1.5, 0.35, 1), 0.7)
prop("Speise_Braten")
schale(0.16, 0.10)
for k in range(38): a = R(0, 6.28); r = 0.125 * math.sqrt(R(0, 1)); ball(math.cos(a) * r, 0.085 + (0.125 - r) * 0.6 + R(-0.01, 0.012), math.sin(a) * r, R(0.024, 0.033), "Kartoffel", (1.25, 0.9, 1), 0.25)
prop("Speise_Kartoffeln")
schale(0.15, 0.10); ball(0, 0.085, 0, 0.13, "Gruen", (1, 0.32, 1), 0.1, 3)
for k in range(130): a = R(0, 6.28); r = 0.13 * math.sqrt(R(0, 1)); ball(math.cos(a) * r, 0.098 + (0.13 - r) * 0.28, math.sin(a) * r, 0.0105, "Gruen", sub=1)
prop("Speise_Erbsen")
platte(); lat(0, 0.035, 0, [(0.13, 0), (0.165, 0.05), (0.172, 0.055), (0.165, 0.066), (0.14, 0.072), (0.06, 0.085), (0, 0.088)], "Kruste", 30)
for k in range(24): a = k * math.pi / 12; ball(math.cos(a) * 0.162, 0.098, math.sin(a) * 0.162, 0.018, "Kruste", (1.2, 0.7, 1))
for k in range(4): a = k * math.pi / 2 + 0.5; o = B(math.cos(a) * 0.05, 0.123, math.sin(a) * 0.05, 0.05, 0.005, 0.014, "Soße", 0.002, ); rot(o, y=-a); o.location = V(math.cos(a) * 0.05, 0.122, math.sin(a) * 0.05)
prop("Speise_Pastete")
schale(0.17, 0.09)
for k in range(17): a = R(0, 6.28) if k > 6 else k * 0.9; r = 0.10 if k <= 6 else 0.05 * R(0, 1); y = 0.10 if k <= 6 else 0.145 + R(0, 0.03); m = random.choice(("Apfel_Rot", "Apfel_Gruen", "Orange", "Apfel_Rot")); ball(math.cos(a) * r, y, math.sin(a) * r, R(0.033, 0.039), m, (1, 0.92, 1), 0.06); tube("st", [(math.cos(a) * r, y + 0.028, math.sin(a) * r), (math.cos(a) * r + 0.006, y + 0.05, math.sin(a) * r)], 0.0022, "Holz_Dunkel", 5)
for k in range(34): t = R(0, 1); ball(0.13 + R(-0.03, 0.03) * (1 - t), 0.10 - t * 0.085, R(-0.035, 0.035) * (1 - t * 0.6), 0.0125, "Traube", sub=1)
prop("Speise_Obst")
o = lat(0, 0, 0, [(0.12, 0), (0.15, 0.03), (0.17, 0.07), (0.175, 0.075), (0.165, 0.075), (0.14, 0.03), (0, 0.02)], "Korb", 24)
for k in range(9): a = k * 0.72; r = 0.085 if k < 7 else 0.0; o = ball(math.cos(a) * r, 0.072 if k < 7 else 0.115, math.sin(a) * r + (k - 7.5) * 0.05 * (k >= 7), 0.045, "Kruste", (1.35, 0.8, 1), 0.12); rot(o, y=R(0, 3)); o.location = V(math.cos(a) * r, 0.072 if k < 7 else 0.115, math.sin(a) * r + (k - 7.5) * 0.05 * (k >= 7))
prop("Speise_Brot")
platte(); o = lat(0, 0.035, 0, [(0.115, 0), (0.12, 0.01), (0.11, 0.045), (0.085, 0.085), (0.075, 0.092), (0, 0.092)], "Pudding", 26)
for k in range(9): a = k * 0.698; ball(math.cos(a) * 0.145, 0.055, math.sin(a) * 0.145, 0.022, "Sahne", (1, 1, 1), 0.15); 
lat(0, 0.125, 0, [(0.035, 0), (0.038, 0.01), (0.02, 0.03), (0.006, 0.045), (0, 0.048)], "Sahne", 14); ball(0, 0.178, 0, 0.014, "Apfel_Rot"); prop("Speise_Pudding")
lat(0, 0, 0, [(0.055, 0), (0.06, 0.01), (0.03, 0.025), (0.075, 0.07), (0.085, 0.12), (0.06, 0.19), (0.04, 0.23), (0.052, 0.27), (0.046, 0.27), (0.034, 0.23), (0, 0.10)], G_, 24); tube("h", [(-0.045, 0.24, 0), (-0.10, 0.25, 0), (-0.125, 0.19, 0), (-0.11, 0.12, 0), (-0.078, 0.09, 0)], 0.009, G_, 8); tube("tu", [(0.03, 0.25, 0), (0.06, 0.262, 0), (0.078, 0.275, 0)], [0.022, 0.016, 0.01], G_, 8); prop("Kanne_Gold")
def kerze(x, y, z, h, r=0.011):
    lat(x, y, z, [(r * 1.02, 0), (r, h * 0.6), (r * 0.96, h - 0.004), (r * 0.7, h), (r * 0.3, h - 0.006), (0, h - 0.008)], "Wachs_Kerze", 12)
    for q in range(3): a = R(0, 6.28); l = R(0.2, 0.55) * h; tube("tr", [(x + math.cos(a) * r, y + h - 0.004, z + math.sin(a) * r), (x + math.cos(a) * r * 1.12, y + h - l * 0.5, z + math.sin(a) * r * 1.12), (x + math.cos(a) * r * 1.05, y + h - l, z + math.sin(a) * r * 1.05)], [r * 0.18, r * 0.26, r * 0.34], "Wachs_Kerze", 6)
    tube("do", [(x, y + h - 0.01, z), (x + 0.001, y + h + 0.012, z)], 0.0016, "Kohle", 5)
lat(0, 0, 0, [(0.085, 0), (0.088, 0.012), (0.045, 0.028), (0.022, 0.06), (0.032, 0.09), (0.018, 0.12), (0.016, 0.24), (0.03, 0.27), (0, 0.28)], G_, 22)
for k, (x, z) in enumerate(((0, 0), (0.15, 0), (-0.15, 0), (0, 0.15), (0, -0.15))):
    y = 0.36 if k == 0 else 0.30
    if k: tube("arm", [(x * 0.1, 0.23, z * 0.1), (x * 0.5, 0.19, z * 0.5), (x * 0.95, 0.22, z * 0.95), (x, 0.285, z)], 0.008, G_, 8)
    else: lat(0, 0.27, 0, [(0.012, 0), (0.018, 0.04), (0.012, 0.09), (0, 0.09)], G_, 12)
    lat(x, y - 0.015, z, [(0.012, 0), (0.034, 0.008), (0.036, 0.014), (0.015, 0.012), (0.015, 0.03), (0, 0.03)], G_, 14); kerze(x, y, z, 0.16 if k else 0.19)
prop("Armleuchter")
kerze(0, 0, 0, 0.34, 0.036); prop("Schwebekerze")
export(OUT)
