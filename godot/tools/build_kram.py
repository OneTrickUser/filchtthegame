# Läden von Hogsmeade (Geheimgang) und Kleinteile → assets/env/kram.glb
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
_src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "build_haus.py"), encoding="utf-8").read()
exec(compile(_src[:_src.index('haus("Haus_A"')], "build_haus_teil", "exec"))      # Fassaden-Werkzeuge (Side, window, door, roof …)
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "kram.glb")
random.seed(5)
def ei(x, y, z, r, m, s=(1, 1, 1), sub=2): bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r); o = obj("ei", bm, m); o.scale = (s[0], s[2], s[1]); o.location = V(x, y, z); smooth_by_angle(o, 80); return o
ring = lambda r, y=0.0, n=20, c=(0, 0): [(c[0] + math.cos(2 * math.pi * i / n) * r, y, c[1] + math.sin(2 * math.pi * i / n) * r) for i in range(n)]
# ================= Läden: Tiefe x 4,5 · Breite z 5,5 · Traufe 4,7 – Straßenseite = -x („w“) =================
def erker(S, u, w, y0, h, t, farbe, ware):
    # Schaufenster-Erker mit Sprossen, Auslage und Dach
    S.box(u, y0 / 2 + 0.05, t / 2, w, y0 + 0.02, t, farbe, 0.02); S.box(u, y0 + 0.07, t / 2 + 0.03, w + 0.12, 0.07, t + 0.12, "Holz_Dunkel", 0.012); S.box(u, y0 + h, t / 2 + 0.03, w + 0.14, 0.14, t + 0.14, farbe, 0.02); S.box(u, y0 + h + 0.1, t / 2 + 0.05, w + 0.24, 0.05, t + 0.22, "Dach", 0.01)
    S.box(u, y0 + h * 0.52, 0.02, w - 0.06, h, 0.02, "Glas_Warm", 0); n = max(2, round(w / 0.42))
    for k in range(n + 1): S.box(u - w / 2 + w * k / n, y0 + h * 0.52, t - 0.02, 0.05 if 0 < k < n else 0.09, h - 0.1, 0.06, farbe, 0.006)
    for y in (0.36, 0.7): S.box(u, y0 + h * y, t - 0.02, w, 0.035, 0.04, farbe, 0.004)
    for s in (-1, 1): S.box(u + s * (w / 2 - 0.02), y0 + h * 0.52, t / 2, 0.05, h, t, farbe, 0.004)
    S.box(u, y0 + 0.13, t * 0.42, w - 0.1, 0.03, t * 0.7, "Holz_Hell", 0.004); S.box(u, y0 + h * 0.52, t * 0.34, w - 0.1, 0.025, t * 0.4, "Holz_Hell", 0.004); m = max(4, int(w / 0.19))
    for row, yy in ((0, y0 + 0.145), (1, y0 + h * 0.52 + 0.013)):
        for k in range(m): x = u - w / 2 + 0.12 + (w - 0.24) * (k + 0.5) / m + R(-0.02, 0.02); ware(S.p(x, yy, t * (0.45 if row == 0 else 0.32)), k + row * 7)
def w_suess(p, k):
    c = ["Ware_Rot", "Ware_Gruen", "Ware_Gelb", "Ware_Violett", "Ware_Rosa"][k % 5]
    if k % 3 == 0: lathe("gl", p, [(0, 0), (0.055, 0), (0.06, 0.02), (0.06, 0.13), (0.04, 0.15), (0.045, 0.17), (0, 0.18)], c, 12); lathe("dk", (p[0], p[1] + 0.17, p[2]), [(0.05, 0), (0.05, 0.02), (0.012, 0.035), (0.014, 0.05), (0, 0.055)], "Messing", 12)
    elif k % 3 == 1: [ei(p[0] + R(-0.05, 0.05), p[1] + 0.03 + 0.03 * (q // 3), p[2] + R(-0.05, 0.05), 0.03, ["Ware_Rot", "Ware_Gelb", "Ware_Rosa"][q % 3], sub=1) for q in range(6)]
    else: box("sc", (p[0], p[1] + 0.05, p[2]), (0.1, 0.1, 0.14), c, 0.01); box("bd", (p[0], p[1] + 0.05, p[2]), (0.104, 0.104, 0.025), "Messing", 0)
def w_scherz(p, k):
    c = ["Ware_Orange", "Ware_Gruen", "Ware_Violett", "Ware_Gelb"][k % 4]
    if k % 4 == 0: cyl("rk", (p[0], p[1] + 0.1, p[2]), 0.03, 0.2, c, 10); lathe("sp", (p[0], p[1] + 0.2, p[2]), [(0.045, 0), (0, 0.08)], "Ware_Rot", 10)
    elif k % 4 == 1: ei(p[0], p[1] + 0.055, p[2], 0.055, c); tube("zu", [(p[0], p[1] + 0.1, p[2]), (p[0] + 0.015, p[1] + 0.13, p[2]), (p[0] + 0.035, p[1] + 0.14, p[2])], 0.007, "Seil", 5)
    elif k % 4 == 2: box("sc", (p[0], p[1] + 0.06, p[2]), (0.12, 0.12, 0.12), c, 0.008); [box("st", (p[0], p[1] + 0.03 + q * 0.045, p[2]), (0.124, 0.014, 0.124), "Ware_Gelb", 0) for q in range(2)]
    else: lathe("ta", p, [(0, 0), (0.04, 0), (0.055, 0.03), (0.06, 0.07), (0.052, 0.07), (0.04, 0.02), (0, 0.015)], "Emaille", 14)
def w_trank(p, k):
    if k % 2: lathe("kr", p, [(0, 0), (0.055, 0), (0.06, 0.01), (0.052, 0.14), (0.045, 0.14), (0.045, 0.02), (0, 0.02)], "Holz_Fass", 14); [lathe("rf", (p[0], p[1] + y, p[2]), [(0.054, 0), (0.063, 0), (0.063, 0.015), (0.054, 0.015)], "Messing", 14) for y in (0.02, 0.105)]
    else: lathe("fl", p, [(0, 0), (0.04, 0), (0.042, 0.02), (0.042, 0.12), (0.016, 0.17), (0.016, 0.22), (0, 0.22)], ["Glas_Bernstein", "Flasche_Gruen"][k // 2 % 2], 12)
def w_post(p, k):
    if k % 3 == 0: box("pk", (p[0], p[1] + 0.06, p[2]), (0.15, 0.12, 0.13), "Packpapier", 0.008); box("s1", (p[0], p[1] + 0.06, p[2]), (0.153, 0.123, 0.01), "Seil", 0); box("s2", (p[0], p[1] + 0.06, p[2]), (0.01, 0.123, 0.133), "Seil", 0)
    elif k % 3 == 1: [box("br", (p[0], p[1] + 0.006 + q * 0.012, p[2]), (0.13, 0.01, 0.09), "Papier", 0, rot_y=R(-0.4, 0.4)) for q in range(5)]
    else: lathe("tf", p, [(0, 0), (0.035, 0), (0.04, 0.02), (0.02, 0.05), (0.02, 0.06), (0, 0.06)], "Ware_Blau", 12); tube("fe", [(p[0], p[1] + 0.05, p[2]), (p[0] + 0.03, p[1] + 0.14, p[2]), (p[0] + 0.07, p[1] + 0.2, p[2])], [0.003, 0.012, 0.002], "Emaille", 5)
def w_geraet(p, k):
    if k % 3 == 0: lathe("ku", p, [(0, 0), (0.05, 0), (0.05, 0.012), (0.01, 0.02), (0.01, 0.08), (0, 0.08)], "Messing", 14); ei(p[0], p[1] + 0.125, p[2], 0.05, "Glas_Bernstein"); tube("rg", [(p[0] + math.cos(a) * 0.065, p[1] + 0.125 + math.sin(a) * 0.065, p[2]) for a in [i * math.pi / 8 for i in range(16)]], 0.005, "Messing", 5, True)
    elif k % 3 == 1: o = cylx("te", (0, 0, 0), 0.03, 0.17, "Messing", "x", 12); rot(o, z=0.5); o.location = V(p[0], p[1] + 0.1, p[2]); [tube("bn", [(p[0], p[1] + 0.09, p[2]), (p[0] + math.cos(a) * 0.05, p[1], p[2] + math.sin(a) * 0.05)], 0.005, "Holz_Dunkel", 5) for a in (0, 2.1, 4.2)]
    else: lathe("oe", p, [(0, 0), (0.05, 0), (0.055, 0.03), (0.03, 0.06), (0.03, 0.13), (0.045, 0.15), (0, 0.17)], ["Silber", "Kupfer"][k % 2], 14)
def laden(name, farbe, ware, art, giebel):
    w, d, h, gh, rise = 4.5, 5.5, 4.7, 2.75, 2.1; j = 0.2 if art == 0 else 0.0
    lo = ["Putz", "Stein_Bruch", "Ziegel"][art]; up = ["Putz", "Putz", "Ziegel"][art]
    B(0.0, gh / 2, 0, w - 2 * j, gh, d - 2 * j, lo, 0.03); B(0, gh + (h - gh) / 2, 0, w, h - gh, d, up, 0.02); B(0, 0.16, 0, w - 2 * j + 0.14, 0.32, d - 2 * j + 0.14, "Stein", 0.04)
    if j:
        for k in range(8): z = -d / 2 + 0.35 + (d - 0.7) * k / 7; [B(s * (w / 2 - 0.02), gh - 0.14, z, 0.4, 0.15, 0.13, "Holz_Balken", 0.02) for s in (-1, 1)]
    S0 = Side("w", w - 2 * j, d - 2 * j); S1 = Side("w", w, d)
    for k in "nsew":
        F1 = Side(k, w, d); F0 = Side(k, w - 2 * j, d - 2 * j); n = max(3, round(F1.L / 1.3))
        if art < 2: timber(F1, gh + 0.05, h, n)
        else: F1.box(0, gh, 0.05, F1.L + 0.1, 0.16, 0.14, "Stein_Trim", 0.02); [F1.box(s * (F1.L / 2 - 0.12), h / 2 + 0.2, 0.03, 0.26, h - 0.4, 0.1, "Stein_Trim", 0.02) for s in (-1, 1)]
        for i in range(n):
            u = -F1.L / 2 + 0.08 + (F1.L - 0.16) * (i + 0.5) / n
            if 0 < i < n - 1: window(F1, u, gh + (h - gh) * 0.54, 0.7, 0.95, k == "w" or R(0, 1) < 0.5, art > 0, box_=k == "w" and art < 2)
        if k != "w": [window(F0, u, 1.5, 0.7, 0.9, R(0, 1) < 0.5, art > 0) for u in (-F0.L * 0.25, F0.L * 0.25)]
    # Ladenfront: Tür in der Mitte, zwei Erkerfenster, Schriftbalken
    door(S0, 0.0, 0.0, 1.0, 2.12); S0.pr(0, 1.35, 0.07, [(-0.26, 0), (0.26, 0), (0.26, 0.42), (-0.26, 0.42)], 0.012, "Glas_Warm", True); [S0.box(x, 1.56, 0.08, 0.03, 0.44, 0.02, "Holz_Dunkel", 0) for x in (-0.27, 0, 0.27)]
    for s in (-1, 1): erker(S0, s * 1.68, 1.42, 0.62, 1.42, 0.42, farbe, ware)
    S0.box(0, gh - 0.3, 0.1 + j, S0.L - 0.1, 0.46, 0.09, farbe, 0.015); [S0.box(0, gh - 0.3 + s * 0.215, 0.15 + j, S0.L - 0.08, 0.035, 0.03, "Messing", 0.006) for s in (-1, 1)]; [S0.box(s * (S0.L / 2 - 0.12), gh - 0.32, 0.12 + j, 0.14, 0.62, 0.16, farbe, 0.02) for s in (-1, 1)]
    if giebel:      # Quergiebel zur Straße
        prism("qg", (-w / 2 + 0.05, h - 0.02, 0), "x", [(-1.25, 0), (1.25, 0), (0, 1.55)], 0.2, up); G = Side("w", w, d); window(G, 0, h + 0.62, 0.6, 0.72, True, False)
        for s in (-1, 1):
            a = math.atan2(1.55, 1.25); G.box(s * 0.66, h + 0.82, 0.06, 2.1, 0.13, 0.1, "Holz_Balken", 0.015, roll=-s * a); o = B(0, 0, 0, 1.9, 0.08, 2.25, "Dach", 0.01); rot(o, x=s * a); o.location = V(-w / 2 + 0.72, h + 0.86, s * 0.68)
    for z in (-d / 2 + 0.05, d / 2 - 0.05):
        gable(w, h, rise, z, up); G = Side("s" if z > 0 else "n", w, d); window(G, 0, h + rise * 0.3, 0.6, 0.72, R(0, 1) < 0.6, False)
        if art < 2: [G.box(u, h + rise * (1 - abs(u) / (w / 2)) / 2, 0.03, 0.14, rise * (1 - abs(u) / (w / 2)) - 0.08, 0.085, "Holz_Balken") for u in (-w * 0.25, w * 0.25)]
    roof(w, d, h, rise); chimney(w * 0.22, d * 0.24, h, h + rise + 0.5, 1 + art % 2)
    # Ausleger für das Schild (Kette + Schnörkel)
    zz = -2.0; tube("al", [(-w / 2, 3.62, zz), (-w / 2 - 1.42, 3.62, zz)], 0.022, "Eisen", 8); tube("sn", [(-w / 2, 3.95, zz), (-w / 2 - 0.35, 3.92, zz), (-w / 2 - 0.62, 3.78, zz), (-w / 2 - 0.72, 3.66, zz)], 0.014, "Eisen", 7); tube("sk", [(-w / 2 - 0.35 + math.cos(a) * 0.09 * (1 - a / 14), 3.78 + math.sin(a) * 0.09 * (1 - a / 14), zz) for a in [i * 0.5 for i in range(20)]], 0.009, "Eisen", 6)
    B(-w / 2 - 0.78, 3.2, zz, 1.2, 0.62, 0.05, "Holz_Dunkel", 0.012); [B(-w / 2 - 0.78, 3.2 + s * 0.325, zz, 1.28, 0.05, 0.08, "Messing", 0.01) for s in (-1, 1)]; [B(-w / 2 - 0.78 + s * 0.62, 3.2, zz, 0.05, 0.66, 0.08, "Messing", 0.01) for s in (-1, 1)]; [tube("kt", [(-w / 2 - 0.78 + s * 0.5, 3.53, zz), (-w / 2 - 0.78 + s * 0.5, 3.62, zz)], 0.008, "Eisen", 5) for s in (-1, 1)]
    prop(name)
laden("Laden_0", "Laden_Rosa", w_suess, 0, True); laden("Laden_1", "Laden_Gruen", w_scherz, 1, False); laden("Laden_2", "Laden_Braun", w_trank, 1, True); laden("Laden_3", "Laden_Blau", w_post, 2, False); laden("Laden_4", "Laden_Violett", w_geraet, 0, False)
# Kellerverschlag (Ausgang des Geheimgangs), Öffnung nach -z, 2,4 breit
B(0, 1.05, 0.25, 2.3, 2.1, 0.5, "Stein_Bruch", 0.03); [B(s * 0.78, 1.0, -0.06, 0.2, 2.0, 0.2, "Holz_Balken", 0.02) for s in (-1, 1)]; B(0, 2.06, -0.06, 1.9, 0.2, 0.22, "Holz_Balken", 0.02); B(0, 1.0, -0.01, 1.36, 1.98, 0.04, "Russ", 0)
for k in range(5): o = B(0, 0, 0, 0.25, 1.9, 0.05, "Holz_Tuer", 0.008); rot(o, y=1.15); a = 0.13 + 0.25 * k; o.location = V(-0.68 + math.cos(1.15) * a, 0.98, -0.05 - math.sin(1.15) * a)
for s in (-1, 1): o = B(0, 0, 0, 1.5, 0.09, 1.0, "Schindel", 0.015); rot(o, z=-s * 0.5); o.location = V(s * 0.64, 2.42, 0.1)
prism("gi", (0, 2.1, -0.28), "z", [(-1.15, 0), (1.15, 0), (0, 0.62)], 0.05, "Holz_Dunkel"); prop("Kellerverschlag")
# ================= Besenkammer =================
tube("st", [(0, 0.34, 0), (0.008, 0.9, 0.004), (-0.004, 1.62, 0)], [0.016, 0.0145, 0.014], "Holz_Hell", 10)
for k in range(130): a = R(0, 6.3); r = 0.03 * math.sqrt(R(0, 1)); q = R(0.055, 0.12); tube("rs", [(math.cos(a) * r, 0.42, math.sin(a) * r), (math.cos(a) * (r + 0.03), 0.28, math.sin(a) * (r + 0.03)), (math.cos(a) * q, R(0.0, 0.04), math.sin(a) * q)], [0.004, 0.0035, 0.002], "Stroh", 4)
[lathe("bi", (0, y, 0), [(r, -0.012), (r + 0.007, 0), (r, 0.012)], "Seil", 14) for y, r in ((0.40, 0.037), (0.35, 0.044))]; prop("Besen")
lathe("mt", (0, 0, 0), [(0, -0.03), (0.46, -0.03), (0.49, -0.055), (0.505, -0.04), (0.5, -0.01), (0.46, 0.006), (0.4, 0.01), (0.37, 0.03), (0.33, 0.012), (0.24, 0.022), (0.21, 0.042), (0.17, 0.026), (0, 0.036)], "Blech", 40)
for k in range(9): ei(R(-0.3, 0.3), 0.02, R(-0.3, 0.3), R(0.03, 0.06), "Blech", (1, 0.22, 1), 2)
tube("gr", [(-0.09, 0.03, 0), (-0.09, 0.09, 0), (0.09, 0.09, 0), (0.09, 0.03, 0)], 0.012, "Eisen", 8); prop("Muelldeckel")
# ================= Kürbislaterne: Rippenkörper mit geschnitztem Gesicht (vorn +z), Glut innen =================
bm = bmesh.new(); NU, NV = 96, 40; G_ = []
def kp(u, v):
    a = 2 * math.pi * u; t = math.pi * v; r = 0.36 * math.sin(t) ** 0.72 * (1 - 0.085 * abs(math.cos(a * 5.5)) ** 0.6 * math.sin(t)); return (math.sin(a) * r, 0.28 - math.cos(t) * 0.265 - 0.05 * math.exp(-((1 - v) / 0.1) ** 2), math.cos(a) * r)
def loch(x, y):
    for s in (-1, 1):
        dx, dy = (x - s * 0.13), y - 0.335
        if -0.045 < dy < 0.075 and abs(dx) < 0.075 * (0.08 - dy) / 0.12: return True
    if abs(x) < 0.028 * (0.32 - y) / 0.05 and 0.262 < y < 0.31: return True
    if abs(x) < 0.21:
        o_ = 0.2 + 0.32 * x * x * 5; u_ = 0.125 + 0.32 * x * x * 6.4
        if u_ < y < o_: return not (abs((x + 0.105) % 0.21 - 0.105) < 0.026 and (y > o_ - 0.034 if int((x + 0.315) / 0.21) % 2 else y < u_ + 0.034))
    return False
for i in range(NU): G_.append([bm.verts.new(V(*kp(i / NU, j / NV))) for j in range(1, NV)])
for i in range(NU):
    for j in range(NV - 2):
        c = kp((i + 0.5) / NU, (j + 1.5) / NV)
        if c[2] > 0.05 and loch(c[0], c[1]): continue
        bm.faces.new((G_[i][j], G_[(i + 1) % NU][j], G_[(i + 1) % NU][j + 1], G_[i][j + 1]))
for e in (0, NV - 2): f = bm.faces.new([G_[i][e] for i in range(NU)])
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("kk", bm, "Kuerbis"); s = o.modifiers.new("s", "SOLIDIFY"); s.thickness = 0.03; s.offset = -1; bake(o); smooth_by_angle(o, 40)
i_ = lathe("in", (0, 0.05, 0), [(0, 0), (0.2, 0.02), (0.28, 0.14), (0.27, 0.32), (0.16, 0.42), (0, 0.43)], "Kuerbisglut", 30); tube("sl", [(0, 0.47, 0), (0.01, 0.55, 0.005), (0.04, 0.62, 0.02), (0.09, 0.65, 0.03)], [0.055, 0.032, 0.026, 0.03], "Stiel", 9); prop("Kuerbislaterne")
# ================= Stinkbombe, Stinkbombenkiste, Sturmlaterne =================
def bombe(x, y, z, r, k=0): ei(x, y, z, r, "Stinkbombe", sub=3); lathe("kr", (x, y + r * 0.93, z), [(r * 0.32, 0), (r * 0.34, r * 0.16), (r * 0.2, r * 0.22), (0, r * 0.22)], "Messing", 14); tube("zu", [(x, y + r * 1.1, z), (x + r * 0.1, y + r * 1.45, z), (x + r * 0.42, y + r * 1.66, z + r * 0.1)], r * 0.07, "Seil", 6); lathe("bd", (x, y, z), [(r * 1.0, -r * 0.09), (r * 1.02, -r * 0.09), (r * 1.02, r * 0.09), (r * 1.0, r * 0.09)], "Ware_Gelb", 28)
bombe(0, 0, 0, 0.17); ei(0.075, 0.29, 0.017, 0.016, "Glut", sub=1); prop("Stinkbombe")
for s in (-1, 1): [B(0, y, s * 0.215, 0.6, 0.12, 0.022, "Holz_Kiste", 0.005) for y in (0.075, 0.205, 0.335)]; [B(s * 0.29, y, 0, 0.022, 0.12, 0.41, "Holz_Kiste", 0.005) for y in (0.075, 0.205, 0.335)]; [B(s * 0.262, 0.2, t * 0.19, 0.04, 0.39, 0.035, "Holz_Dunkel", 0.004) for t in (-1, 1)]
B(0, 0.02, 0, 0.58, 0.03, 0.42, "Holz_Kiste", 0.004); B(0, 0.27, 0, 0.54, 0.02, 0.38, "Stroh", 0); [bombe(-0.18 + 0.12 * (k % 4), 0.33 + 0.03 * (k % 2), -0.1 + 0.19 * (k // 4), 0.075) for k in range(8)]; prop("Bombenkiste")
lathe("fu", (0, 0, 0), [(0, 0), (0.1, 0), (0.105, 0.012), (0.1, 0.05), (0.075, 0.06), (0.05, 0.075), (0, 0.075)], "Messing", 28); lathe("gl", (0, 0.075, 0), [(0.045, 0), (0.062, 0.03), (0.07, 0.09), (0.058, 0.16), (0.042, 0.2)], "Glas_Klar", 28); lathe("da", (0, 0.27, 0), [(0.045, 0), (0.08, 0.01), (0.075, 0.03), (0.045, 0.045), (0.045, 0.08), (0.062, 0.085), (0.058, 0.1), (0, 0.115)], "Messing", 28)
[tube("bg", [(math.cos(a) * 0.09, 0.04, math.sin(a) * 0.09), (math.cos(a) * 0.095, 0.17, math.sin(a) * 0.095), (math.cos(a) * 0.075, 0.29, math.sin(a) * 0.075)], 0.006, "Messing", 7) for a in (0, math.pi / 2, math.pi, 1.5 * math.pi)]; tube("hk", [(math.cos(a) * 0.1, 0.3 + math.sin(a) * 0.16, 0) for a in [math.pi * i / 14 for i in range(15)]], 0.005, "Eisen", 6); lathe("do", (0, 0.075, 0), [(0.018, 0), (0.018, 0.03), (0.006, 0.035), (0.006, 0.045), (0, 0.045)], "Messing", 12); ei(0, 0.155, 0, 0.018, "Lampe", (0.8, 1.9, 0.8)); prop("Sturmlaterne")
# ================= Wald: Leuchtpilze, umgestürzter Stamm (x-Achse, 5,4 m, r 0,45), Felsblock 1 × 1 × 1 mit flacher Oberseite =================
for k in range(7):
    a = k * 2.3; q = [0.16, 0.17, 0.14, 0.05, 0.24, 0.25, 0.22][k]; s = [0.8, 1.05, 1.25, 1.5, 0.5, 0.6, 0.45][k]; x, z = math.cos(a) * q, math.sin(a) * q; h_ = 0.17 * s; lx, lz = math.cos(a) * 0.03 * s, math.sin(a) * 0.03 * s
    tube("ps", [(x, -0.02, z), (x + lx * 0.3, h_ * 0.5, z + lz * 0.3), (x + lx, h_, z + lz)], [0.032 * s, 0.022 * s, 0.018 * s], "Pilzstiel", 10); o = lathe("ph", (0, 0, 0), [(0.02 * s, 0.0), (0.06 * s, 0.002), (0.095 * s, -0.012 * s), (0.1 * s, 0.0), (0.088 * s, 0.035 * s), (0.055 * s, 0.066 * s), (0, 0.078 * s)], "Pilzhut", 22); rot(o, x=0.2 * math.sin(a), z=-0.2 * math.cos(a)); o.location = V(x + lx, h_, z + lz); lathe("pr", (x + lx * 0.7, h_ * 0.72, z + lz * 0.7), [(0.02 * s, 0.006), (0.036 * s, -0.004), (0.02 * s, 0.0)], "Pilzstiel", 12)
prop("Leuchtpilze")
bm = bmesh.new(); G_ = []; NA = 26
for i in range(29): x = -2.7 + 5.4 * i / 28; r = 0.45 * (1.06 - 0.12 * i / 28); G_.append([bm.verts.new(V(x + (0.05 * noise.noise(Vector((j, 1, 2))) if i in (0, 28) else 0), 0.45 + math.sin(2 * math.pi * j / NA) * r * (1 + 0.09 * noise.noise(Vector((x * 1.3, math.cos(2 * math.pi * j / NA) * 2, math.sin(2 * math.pi * j / NA) * 2)))), math.cos(2 * math.pi * j / NA) * r * (1 + 0.09 * noise.noise(Vector((x * 1.3, math.cos(2 * math.pi * j / NA) * 2, math.sin(2 * math.pi * j / NA) * 2)))))) for j in range(NA)])
for i in range(28):
    for j in range(NA): bm.faces.new((G_[i][j], G_[i + 1][j], G_[i + 1][(j + 1) % NA], G_[i][(j + 1) % NA]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("ls", bm, "Rinde_Kiefer"); smooth_by_angle(o, 60); [cylx("sf", (s * 2.69, 0.45, 0), 0.44 if s < 0 else 0.4, 0.04, "Holz_Hell", "x", 26) for s in (-1, 1)]
for k in range(7): x = -2.1 + k * 0.72; a = [0.9, 2.2, 1.4, 0.4, 2.6, 1.1, 1.9][k]; L = R(0.35, 0.9); tube("as", [(x, 0.45 + math.sin(a) * 0.4, math.cos(a) * 0.4), (x + 0.12, 0.45 + math.sin(a) * (0.42 + L * 0.5), math.cos(a) * (0.42 + L * 0.5)), (x + 0.3, 0.45 + math.sin(a) * (0.42 + L), math.cos(a) * (0.42 + L))], [0.075, 0.05, 0.018], "Rinde_Kiefer", 8)
for k in range(26): x = R(-2.6, 2.6); a = R(1.0, 2.2); ei(x, 0.44 + math.sin(a) * 0.43, math.cos(a) * 0.43, R(0.1, 0.22), "Moos", (1.4, 0.28, 1.0), 2)
prop("Baumstamm_Liegend")
for nm, sd in (("Felsblock_A", 1), ("Felsblock_B", 7), ("Felsblock_C", 13)):
    # gewachsener Brocken: abgerundeter Quader, von schrägen Bruchflächen angeschnitten, oben begehbar flach mit rauer Kante
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0); bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=23, use_grid_fill=True); S_ = Vector((sd * 3.7, sd * 1.3, 0)); rs = random.Random(sd)
    schnitte = [(Vector((math.cos(a_ + rs.uniform(-.3, .3)), math.sin(a_ + rs.uniform(-.3, .3)), rs.uniform(-0.25, 0.5))).normalized(), rs.uniform(0.44, 0.52)) for a_ in [math.pi / 4 + math.pi / 2 * i for i in range(4)] + [rs.uniform(0, 6.28) for _ in range(4)]]
    for v in bm.verts:
        p = v.co.copy(); q = p * 2
        n4 = (abs(q.x) ** 7 + abs(q.y) ** 7 + (abs(q.z) ** 9 if q.z > 0 else 0)) ** (1 / 8); p = p * (1 / max(1.0, n4)) if n4 > 0 else p
        for d_, w_ in schnitte:
            u_ = p.dot(d_) - w_
            if u_ > 0: p -= d_ * u_ * 0.9
        g_ = 0.10 * noise.noise(p * 1.7 + S_) + 0.05 * noise.noise(p * 4.1 + S_) + 0.022 * noise.noise(p * 9.5 + S_); schicht = 0.016 * math.sin((p.z + 0.15 * p.x + 0.08 * noise.noise(p * 2 + S_)) * 26)
        r_ = Vector((p.x, p.y, 0)); r_ = r_.normalized() if r_.length > 0.001 else r_
        oben = max(0, min(1, (p.z - 0.40) / 0.08)); p += r_ * (g_ + schicht) * (1 - 0.5 * oben); p.z += (0.5 - p.z) * oben * 0.55 + 0.012 * noise.noise(p * 5 + S_) * oben
        v.co = p; v.co.z += 0.5
    zz = max(v.co.z for v in bm.verts)
    for v in bm.verts: v.co.z *= 1.0 / zz
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("fb", bm, "Fels"); smooth_by_angle(o, 38)
    for k in range(5): a_ = rs.uniform(0, 6.28); r_ = rs.uniform(0.44, 0.52); ei(math.cos(a_) * r_, 0.02, math.sin(a_) * r_, rs.uniform(0.05, 0.11), "Fels", (1.2, 0.7, 1.0), 2)
    prop(nm)
# ================= Holzsplitter + Tür-Rest =================
for nm, L in (("Splitter_A", 0.75), ("Splitter_B", 0.4)):
    pts = [(-0.05, -L / 2), (0.03, -L / 2 + 0.05), (0.05, -L * 0.1), (0.035, L * 0.3), (0.012, L / 2), (-0.012, L * 0.36), (-0.03, L * 0.44), (-0.045, L * 0.1)]; bm = bmesh.new(); a = [bm.verts.new(V(x + R(-0.004, 0.004), 0.034 if abs(z) < L * 0.42 else 0.02, z)) for x, z in pts]; b = [bm.verts.new(V(x, 0.0, z)) for x, z in pts]; bm.faces.new(a); bm.faces.new(b[::-1]); [bm.faces.new((a[i], b[i], b[(i + 1) % 8], a[(i + 1) % 8])) for i in range(8)]; bmesh.ops.recalc_face_normals(bm, faces=bm.faces); obj("sp", bm, "Holz_Tuer"); prop(nm)
bm = bmesh.new(); pts = [(-0.17, 0.95), (0.17, 0.95), (0.17, -0.55), (0.1, -0.78), (0.07, -0.6), (0.0, -0.95), (-0.06, -0.62), (-0.12, -0.8), (-0.17, -0.4)]; o = prism("br", (0, 0, 0), "z", pts, 0.09, "Holz_Tuer"); [B(0, y, 0.055, 0.34, 0.07, 0.02, "Eisen", 0.004) for y in (0.7,)]; prop("Tuerrest")
# ================= Fundsachen, Müll =================
B(0, 0.004, 0, 0.16, 0.006, 0.24, "Papier", 0.002); B(0, 0.0075, 0, 0.145, 0.002, 0.225, "Gold", 0); B(0, 0.009, 0.015, 0.12, 0.002, 0.155, "Ware_Violett", 0); ei(0, 0.0105, 0.035, 0.032, "Haut_Rosa", (1, 0.05, 1.2)); ei(0, 0.011, -0.03, 0.045, "Ware_Blau", (1, 0.04, 0.8)); B(0, 0.009, -0.09, 0.11, 0.002, 0.02, "Papier", 0); prop("Sammelkarte")
bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=3, radius=0.07)
for v in bm.verts: v.co *= 1 + 0.42 * noise.noise(v.co * 26) + 0.2 * abs(noise.noise(v.co * 60)); v.co.z *= 0.82
o = obj("pk", bm, "Papier"); smooth_by_angle(o, 18); prop("Papierknaeuel")
bm = bmesh.new(); g_ = [[bm.verts.new(V(-0.075 + 0.15 * i / 8, 0.006 + 0.018 * abs(noise.noise(Vector((i * 0.6, j * 0.7, 3)))) + (0.022 if i in (0, 8) else 0), -0.045 + 0.09 * j / 6)) for j in range(7)] for i in range(9)]
[bm.faces.new((g_[i][j], g_[i][j + 1], g_[i + 1][j + 1], g_[i + 1][j])) for i in range(8) for j in range(6)]; bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("bp", bm, "Bonbonpapier"); smooth_by_angle(o, 25); prop("Bonbonpapier")
lathe("ph", (0, 0, 0), [(0, 0), (0.042, 0), (0.046, 0.01), (0.046, 0.075), (0.02, 0.105), (0.018, 0.14), (0.026, 0.145), (0.024, 0.155), (0.014, 0.155), (0, 0.155)], "Drachenblut", 22); lathe("ko", (0, 0.15, 0), [(0.014, 0), (0.017, 0.03), (0, 0.032)], "Holz_Hell", 12); lathe("et", (0, 0.022, 0), [(0.0468, 0), (0.0468, 0.04)], "Papier", 22); prop("Phiole_Blut")
tube("so", [(0.0, 0.03, -0.13), (0.0, 0.034, -0.05), (0.004, 0.034, 0.02), (0.03, 0.032, 0.075), (0.085, 0.028, 0.1), (0.13, 0.024, 0.105)], [0.04, 0.042, 0.04, 0.042, 0.036, 0.022], "Socke", 14); [lathe("bu", (0, 0, 0), [(0.042, -0.006), (0.0465, 0), (0.042, 0.006)], "Ware_Gelb", 16).__setattr__("location", V(0, 0.032, z)) for z in ()]; prop("Socke")
tube("tz", [(0, 0.07, 0), (0.05, 0.075, 0.0), (0.11, 0.06, 0.0), (0.17, 0.02, 0.0)], [0.07, 0.058, 0.036, 0.004], "Zahn", 16); lathe("wu", (0, 0, 0), [(0, -0.02), (0.05, -0.012), (0.071, 0.012), (0.068, 0.03)], "Zahn_Wurzel", 16); prop("Trollzahn")
tube("ks", [(-0.25, 0.05, 0), (-0.05, 0.055, 0.02), (0.15, 0.05, -0.01), (0.27, 0.03, 0.0)], [0.05, 0.062, 0.045, 0.012], "Rinde_Kiefer", 9); [tube("kn", [(x, 0.05, 0), (x + 0.03, 0.12, s * 0.05)], [0.02, 0.005], "Holz_Hell", 6) for x, s in ((-0.1, 1), (0.05, -1))]; prop("Keulenstueck")
B(0, 0.03, 0, 0.2, 0.06, 0.2, "Holz_Dunkel", 0.012); B(0, 0.035, 0.101, 0.13, 0.03, 0.006, "Messing", 0.002); lathe("po", (0, 0.06, 0), [(0, 0), (0.06, 0), (0.055, 0.015), (0.018, 0.03), (0.014, 0.07), (0.045, 0.085), (0.05, 0.1), (0, 0.1)], "Gold", 24); ei(0, 0.235, 0, 0.09, "Gold", sub=3); prop("Flummi_Pokal")
lathe("ei", (0, 0, 0), [(0, 0), (0.095, 0), (0.1, 0.012), (0.1, 0.18), (0.075, 0.205), (0.075, 0.215)], "Glas_Klar", 24); lathe("fu", (0, 0.008, 0), [(0, 0), (0.09, 0), (0.09, 0.15), (0, 0.15)], "Glasinhalt", 20); lathe("de", (0, 0.21, 0), [(0.08, 0), (0.086, 0.01), (0.086, 0.03), (0.03, 0.04), (0, 0.04)], "Holz_Dunkel", 22); lathe("et", (0, 0.06, 0), [(0.1008, 0), (0.1008, 0.07)], "Papier", 24); prop("Einmachglas")
# Schultasche mit Klappe und Riemen, Bonbontüte, Schublade
B(0, 0.125, 0, 0.34, 0.24, 0.12, "Leder", 0.03); B(0, 0.17, 0.066, 0.35, 0.17, 0.014, "Leder", 0.008); B(0, 0.25, 0.0, 0.35, 0.014, 0.13, "Leder", 0.006); [B(s * 0.1, 0.13, 0.075, 0.026, 0.19, 0.008, "Leder_Dunkel", 0.002) for s in (-1, 1)]; [B(s * 0.1, 0.085, 0.081, 0.036, 0.03, 0.008, "Messing", 0.003) for s in (-1, 1)]; tube("ri", [(-0.17, 0.22, 0), (-0.21, 0.12, 0.05), (-0.16, 0.012, 0.16), (0.05, 0.008, 0.2), (0.2, 0.012, 0.12), (0.2, 0.12, 0.02), (0.17, 0.22, 0)], 0.011, "Leder_Dunkel", 6)
for x, y, z, r in ((0.05, 0.27, 0.0, 0.3), (-0.05, 0.265, 0.01, -0.2)): o = B(0, 0, 0, 0.025, 0.1, 0.09, "Ware_Rot" if x > 0 else "Ware_Gruen", 0.003); rot(o, z=r); o.location = V(x, y, z)
prop("Schultasche")
lathe("ts", (0, 0, 0), [(0, 0), (0.11, 0.0), (0.135, 0.03), (0.13, 0.13), (0.085, 0.19), (0.12, 0.24), (0.115, 0.235), (0.07, 0.185), (0, 0.15)], "Ware_Rot", 20); lathe("sr", (0, 0.19, 0), [(0.083, -0.01), (0.094, 0), (0.083, 0.01)], "Messing", 20); [ei(R(-0.06, 0.06), 0.21 + R(0, 0.03), R(-0.06, 0.06), 0.022, ["Ware_Gelb", "Ware_Gruen", "Ware_Violett", "Ware_Orange"][k % 4], sub=1) for k in range(12)]; [ei(R(0.12, 0.28), 0.02, R(-0.1, 0.16), 0.02, ["Ware_Gelb", "Ware_Gruen", "Ware_Violett", "Ware_Orange"][k % 4], sub=1) for k in range(7)]; prop("Bohnentuete")
B(0, 0.15, 0.19, 0.5, 0.3, 0.03, "Holz_Tisch", 0.008); B(0, 0.15, 0.207, 0.42, 0.22, 0.012, "Holz_Tisch", 0.006); [B(s * 0.225, 0.14, 0, 0.02, 0.24, 0.38, "Holz_Dunkel", 0.004) for s in (-1, 1)]; B(0, 0.14, -0.185, 0.45, 0.24, 0.02, "Holz_Dunkel", 0.004); B(0, 0.03, 0, 0.45, 0.015, 0.38, "Holz_Dunkel", 0); lathe("kn", (0, 0, 0), [(0.012, 0), (0.012, 0.02), (0.025, 0.03), (0, 0.045)], "Messing", 14).__setattr__("rotation_euler", (math.pi / 2, 0, 0)); prop("Schublade")
# Tribünen-Müll
lathe("pt", (0, 0, 0), [(0, 0), (0.05, 0), (0.075, 0.17), (0.07, 0.17), (0.05, 0.02)], "Ware_Rot", 14).__setattr__("rotation_euler", (0, 1.45, 0)); [ei(R(0.1, 0.42), 0.016 + R(0, 0.012), R(-0.18, 0.18), R(0.012, 0.022), "Emaille" if k % 3 else "Ware_Gelb", (1, 0.8, 1.2), 1) for k in range(60)]; prop("Muell_Popcorn")
tube("ws", [(-0.3, 0.015, 0), (0.3, 0.015, 0.02)], 0.009, "Holz_Hell", 8); bm = bmesh.new(); g_ = [[bm.verts.new(V(-0.28 + 0.2 * j / 6 * (1 - i / 10), 0.018 + 0.02 * math.sin(i * 1.1 + j * 0.5) ** 2, 0.02 + 0.42 * i / 10)) for j in range(7)] for i in range(10)]; [bm.faces.new((g_[i][j], g_[i][j + 1], g_[i + 1][j + 1], g_[i + 1][j])) for i in range(9) for j in range(6)]; bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("wi", bm, "Wimpelstoff"); smooth_by_angle(o, 70); prop("Muell_Wimpel")
o = lathe("fl", (0, 0, 0), [(0, 0), (0.042, 0), (0.045, 0.02), (0.045, 0.13), (0.018, 0.19), (0.017, 0.25), (0.022, 0.255), (0.02, 0.27), (0, 0.27)], "Glas_Bernstein", 18); o2 = lathe("et", (0, 0, 0), [(0.0458, 0.04), (0.0458, 0.11)], "Papier", 18)
for q in (o, o2): rot(q, x=math.pi / 2); q.location = V(0, 0.046, -0.12)
prop("Muell_Flasche")
tube("zz", [(0, 0.012, 0), (0.0, 0.016, 0.03)], [0.016, 0.013], "Zahn", 10); [tube("zw", [(s * 0.007, 0.013, 0.0), (s * 0.012, 0.01, -0.035)], [0.009, 0.002], "Zahn", 7) for s in (-1, 1)]; prop("Muell_Zahn")
for s in (-1, 1): o = lathe("om", (0, 0, 0), [(0, -0.07), (0.035, -0.07), (0.035, 0.03), (0.05, 0.05), (0.05, 0.08), (0.04, 0.08), (0.036, 0.06), (0, 0.055)], "Messing", 18); rot(o, x=math.pi / 2, z=s * 0.15); o.location = V(s * 0.055, 0.05, 0)
B(0, 0.055, -0.01, 0.06, 0.03, 0.07, "Leder_Dunkel", 0.006); [box("gs", (R(-0.15, 0.15), 0.006, R(0.1, 0.2)), (0.02, 0.006, 0.03), "Glas_Klar", 0, rot_y=k) for k in range(5)]; prop("Muell_Omnioculus")
bm = bmesh.new(); g_ = [[bm.verts.new(V(-0.25 + 0.5 * i / 12, 0.008 + 0.03 * abs(noise.noise(Vector((i * 0.35, j * 0.4, 9)))) + 0.05 * max(0, i / 12 - 0.8) * 5 * (j / 8), -0.17 + 0.34 * j / 8)) for j in range(9)] for i in range(13)]; [bm.faces.new((g_[i][j], g_[i][j + 1], g_[i + 1][j + 1], g_[i + 1][j])) for i in range(12) for j in range(8)]; bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("pl", bm, "Papier"); smooth_by_angle(o, 40); B(0, 0.035, 0.0, 0.34, 0.003, 0.05, "Ware_Rot", 0); B(0, 0.035, 0.08, 0.24, 0.003, 0.03, "Ware_Rot", 0); prop("Muell_Plakat")
# Essensklecks, Schutthaufen, Namenspult
bm = bmesh.new(); n_ = 40; mid = bm.verts.new(V(0, 0.028, 0)); rr = [1 + 0.35 * noise.noise(Vector((math.cos(2 * math.pi * i / n_) * 2.2, math.sin(2 * math.pi * i / n_) * 2.2, 4))) + (0.3 if i % 7 == 0 else 0) for i in range(n_)]; Rg = [[bm.verts.new(V(math.cos(2 * math.pi * i / n_) * 0.42 * rr[i] * q, y, math.sin(2 * math.pi * i / n_) * 0.42 * rr[i] * q)) for i in range(n_)] for q, y in ((0.35, 0.034), (0.75, 0.024), (0.93, 0.016), (1.0, 0.0))]
[bm.faces.new((mid, Rg[0][(i + 1) % n_], Rg[0][i])) for i in range(n_)]; [bm.faces.new((Rg[k][i], Rg[k][(i + 1) % n_], Rg[k + 1][(i + 1) % n_], Rg[k + 1][i])) for k in range(3) for i in range(n_)]; bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("kl", bm, "Klecks"); smooth_by_angle(o, 80); [ei(math.cos(a) * R(0.5, 0.7), 0.006, math.sin(a) * R(0.5, 0.7), R(0.02, 0.05), "Klecks", (1, 0.35, 1), 1) for a in [k * 0.7 for k in range(9)]]; prop("Klecks")
for k in range(60): a = R(0, 6.3); q = 0.32 * R(0, 1) ** 0.7; s_ = R(0.012, 0.05); ei(math.cos(a) * q, max(0.0, 0.09 * (1 - q / 0.32)) + s_ * 0.3, math.sin(a) * q, s_, "Stein_Grau", (R(0.7, 1.3), R(0.6, 1), R(0.7, 1.3)), 1)
o = lathe("sh", (0, 0, 0), [(0, 0.1), (0.1, 0.075), (0.22, 0.03), (0.36, 0)], "Sandstaub", 22); prop("Schutthaufen")
lathe("ps", (0, 0, 0), [(0, 0), (0.13, 0), (0.13, 0.02), (0.05, 0.035), (0.026, 0.06), (0.022, 0.2), (0.034, 0.22), (0.022, 0.24), (0.022, 0.4), (0, 0.4)], "Holz_Tisch", 20); prop("Pultfuss"); B(0, 0, 0, 0.03, 0.3, 0.78, "Holz_Tisch", 0.008); B(-0.012, 0, 0, 0.014, 0.25, 0.71, "Messing", 0.004); prop("Namensplatte")
export(OUT)
