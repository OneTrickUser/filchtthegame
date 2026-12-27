# Die Schlossküche → assets/env/kueche.glb  (Vorderseite +z)
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "kueche.glb")
random.seed(31); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos
B = lambda x, y, z, w, h, d, m, b=0.01: box("b", (x, y, z), (w, h, d), m, b)
def lat(x, y, z, prof, m, seg=24): return lathe("l", (x, y, z), prof, m, seg)
def ball(x, y, z, r, m, s=(1, 1, 1), jit=0.0, sub=2):
    t = bmesh.new(); bmesh.ops.create_icosphere(t, subdivisions=sub, radius=r)
    for v in t.verts: q = v.co.normalized(); v.co = Vector((v.co.x * s[0], v.co.y * s[2], v.co.z * s[1])) * (1 + jit * noise.noise(q * 2.3 + Vector((x * 9, y * 7, z * 5))))
    o = obj("k", t, m); o.location = V(x, y, z); smooth_by_angle(o, 80); return o
def steine(x0, x1, y0, y1, z, t, m, hoch=0.27, lang=(0.36, 0.62), fugen=0.012, frei=None):      # Quaderwand mit leicht unruhigen Steinen
    y = y0; k = 0
    while y < y1 - 0.05:
        h = min(hoch * R(.88, 1.12), y1 - y); h = y1 - y if y1 - y - h < 0.12 else h; x = x0 - (0.0 if k % 2 else R(.1, .25))
        while x < x1 - 0.02:
            w = R(*lang); a = max(x, x0); b = min(x + w, x1); b = x1 if x1 - b < 0.12 else b
            if b - a > 0.05 and not (frei and frei((a + b) / 2, y + h / 2)): B((a + b) / 2, y + h / 2, z + R(-.008, .012), b - a - fugen, h - fugen, t, m, 0.022)
            x = b if b == x1 else x + w
        y += h; k += 1
def kette(x, y0, y1, z, m="Eisen", r=0.022):
    n = max(1, int((y1 - y0) / (r * 2.7)))
    for i in range(n):
        y = y0 + (i + .5) * (y1 - y0) / n; q = [(C(a) * r * .62, S(a) * r * 1.6) for a in [2 * pi * j / 10 for j in range(10)]]
        tube("kt", [(x + (u if i % 2 else 0), y + v, z + (0 if i % 2 else u)) for u, v in q], r * .24, m, 6, True)
# ================= Herd: Bruchsteinwangen, Sturzbalken, Rauchfang bis zur Decke, Kesselkran =================
for s in (-1, 1):
    steine(s * 1.75 - .35, s * 1.75 + .35, 0, 1.75, 0.55, .5, "Stein_Bruch"); steine(s * 1.75 - .35, s * 1.75 + .35, 0, 1.75, 0.10, .45, "Stein_Bruch", lang=(.5, .75))
    B(s * 1.75, 1.82, .42, .84, .16, 1.0, "Stein_Bruch", .03); B(s * 1.75, 1.70, .84, .30, .24, .14, "Stein_Bruch", .03)
B(0, 0.09, 0.45, 2.9, 0.18, 1.05, "Stein_Bruch", .03); steine(-1.42, 1.42, 0.18, 2.2, -0.06, .16, "Russ", .22, (.3, .5))
o = B(0, 2.02, .70, 4.35, .34, .36, "Holz_Balken", .035); bake(o)
for v in o.data.vertices: v.co.z += .012 * S(v.co.x * 2.2)
B(0, 2.23, .72, 4.5, .07, .46, "Holz_Dunkel", .015)
def fang(y0, y1, w0, w1, d0, d1, m):
    bm = bmesh.new(); q = [bm.verts.new(V(x, y, z)) for x, y, z in ((-w0 / 2, y0, d0), (w0 / 2, y0, d0), (w1 / 2, y1, d1), (-w1 / 2, y1, d1), (-w0 / 2, y0, -.12), (w0 / 2, y0, -.12), (w1 / 2, y1, -.12), (-w1 / 2, y1, -.12))]
    for f in ((0, 1, 2, 3), (1, 5, 6, 2), (4, 0, 3, 7), (3, 2, 6, 7)): bm.faces.new([q[i] for i in f])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); return obj("fa", bm, m)
fang(2.26, 3.9, 4.1, 2.3, .86, .55, "Putz_Rauch"); fang(3.9, 5.7, 2.3, 2.1, .55, .50, "Putz_Rauch"); B(0, 3.9, .22, 2.44, .12, .82, "Stein_Bruch", .02)
for s in (-1, 1): B(s * .9, .30, .52, .05, .24, .7, "Eisen", .01); B(s * .9, .46, .86, .05, .42, .05, "Eisen", .01); ball(s * .9, .69, .86, .045, "Messing_Alt")
tube("kr", [(-1.36, .3, .28), (-1.36, 1.62, .28)], .026, "Eisen", 10); tube("kr", [(-1.36, 1.56, .28), (.12, 1.56, .46)], .022, "Eisen", 10); tube("kr", [(-1.36, 1.05, .28), (-.72, 1.55, .36)], .016, "Eisen", 8)
kette(0, 1.17, 1.55, .45, r=.026)
for x, r, m in ((-1.2, .075, "Kupfer"), (-.75, .06, "Zinn"), (.65, .085, "Kupfer"), (1.25, .07, "Keramik_Blau")): lat(x, 2.265, .74, [(r * .6, 0), (r, .03), (r * 1.05, .12), (r * .75, .19), (r * .8, .21), (r * .7, .20), (r * .5, .1), (0, .02)], m, 24)
prop("Kuechenherd")
# ================= Backofen: gemauerte Kuppel mit Eisenklappe =================
steine(-1.05, 1.05, 0, .92, .72, .16, "Ziegel_Dunkel", .10, (.20, .24), .010, lambda x, y: abs(x) < .42 and y < .62)
for s in (-1, 1): B(s * .985, .46, .0, .13, .92, 1.45, "Ziegel_Dunkel", .02)
B(0, .95, .05, 2.22, .10, 1.62, "Stein_Bruch", .025); B(0, .30, .1, .84, .62, 1.0, "Russ", .01)
tube("bo", [(C(pi - a) * .44, .60 + S(a) * .10, .81) for a in [pi * i / 14 for i in range(15)]], .045, "Ziegel_Dunkel", 8)
for k in range(9): o = cyl("ho", (-.30 + .15 * (k % 5), .06 + .11 * (k // 5), .55), .052, .55, "Rinde", 9); o.rotation_euler = (pi / 2, 0, 0); o.location = V(-.30 + .15 * (k % 5) + .07 * (k // 5), .06 + .10 * (k // 5), .55)
def kuppel(u, v):
    a = pi * u; b = v * pi / 2; x = -C(a) * C(b * .98); y = S(b); z = S(a) * C(b * .98); return x, y, z
bm = bmesh.new(); G = []
for i in range(29):
    row = []
    for j in range(15): x, y, z = kuppel(i / 28, j / 14); k = 1 + .025 * noise.noise(Vector((x * 3, y * 3, z * 3))); row.append(bm.verts.new(V(x * 1.0 * k, 1.0 + y * .92 * k, -.70 + z * 1.18 * k)))
    G.append(row)
for a, b in zip(G, G[1:]):
    for j in range(14):
        c = sum((v.co for v in (a[j], b[j], b[j + 1], a[j + 1])), Vector()) / 4
        if abs(c.x) < .33 and c.z < 1.46 and -c.y > .1: continue
        try: bm.faces.new((a[j], b[j], b[j + 1], a[j + 1]))
        except ValueError: pass
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("ku", bm, "Putz_Rauch"); smooth_by_angle(o, 60)
B(0, 1.08, .52, .98, .16, .28, "Ziegel_Dunkel", .02)
for i in range(13): a = pi * i / 12; o = B(0, 0, 0, .115, .17, .30, "Ziegel_Dunkel", .014); rot(o, z=a - pi / 2); o.location = V(C(a) * .42, 1.16 + S(a) * .40, .52)
for s in (-1, 1): B(s * .42, 1.10, .52, .16, .2, .30, "Ziegel_Dunkel", .014)
B(0, 1.02, -.1, .70, .03, 1.1, "Russ", .004); B(0, 1.30, -.55, .74, .62, .05, "Glut", .01); B(0, 1.045, -.35, .6, .03, .35, "Glut", .01)
tube("ab", [(0, 1.85, -.45), (0, 3.0, -.45), (0, 5.7, -.45)], .17, "Eisen", 18); [lat(0, y, -.45, [(.17, -.03), (.19, -.02), (.19, .02), (.17, .03)], "Eisen", 18) for y in (2.0, 3.2, 4.4)]
prop("Backofen")
# Klappe (Angel links, Ursprung an der Angel unten; Tür nach +x)
pts = [(0, 0)] + [(.33 + .33 * C(pi - a), .16 + .31 * S(a)) for a in [pi * i / 14 for i in range(15)]] + [(.66, 0)]
prism("kl", (0, 0, 0), "z", pts, .03, "Eisen"); [B(.16 * i + .17, .22, .03, .035, .40 if i == 1 else .33, .015, "Eisen", .004) for i in range(3)]
for y in (.08, .28): B(.22, y, .035, .46, .035, .02, "Eisen", .005); cyl("an", (0, y - .035, .02), .02, .07, "Eisen", 10)
tube("gr", [(.52, .16, .03), (.52, .16, .09), (.52, .30, .09), (.52, .30, .03)], .010, "Messing_Alt", 8); prop("Backofen_Klappe")
# ================= Arbeitstisch =================
for i in range(9): B(-1.24 + i * .31, .845, 0, .306, .09, .98, "Holz_Hell", .012)
B(0, .76, .43, 2.62, .11, .05, "Holz_Dunkel", .008); B(0, .76, -.43, 2.62, .11, .05, "Holz_Dunkel", .008)
for x in (-1.24, 1.24):
    B(x, .76, 0, .05, .11, .86, "Holz_Dunkel", .008)
    for z in (-.40, .40): lat(x, 0, z, [(.035, 0), (.05, .03), (.05, .10), (.034, .13), (.052, .22), (.056, .38), (.036, .52), (.05, .56), (.05, .80), (0, .80)], "Holz_Dunkel", 18)
B(0, .19, 0, 2.44, .035, .78, "Holz_Dunkel", .008)
for x, r, h in ((-.9, .21, .24), (-.35, .16, .18)): lat(x, .208, 0, [(r * .85, 0), (r, .03), (r, h), (r + .012, h + .006), (r - .008, h), (r - .01, .04), (0, .03)], "Kupfer", 30); [tube("he", [(x + s * r, .208 + h * .72, -.05), (x + s * (r + .05), .208 + h * .8, -.04), (x + s * (r + .05), .208 + h * .8, .04), (x + s * r, .208 + h * .72, .05)], .007, "Messing_Alt", 7) for s in (-1, 1)]
def korb(x, y, z, r, h, m="Korb"):
    for k in range(9): t = k / 8; lathe("ko", (x, y + t * h, z), [(r * (.78 + .22 * t) - .008, -.012), (r * (.78 + .22 * t) + .008, 0), (r * (.78 + .22 * t) - .008, .012)], m, 26)
    for k in range(18): a = 2 * pi * k / 18; tube("ks", [(x + C(a) * r * .76, y - .01, z + S(a) * r * .76), (x + C(a) * r * 1.02, y + h + .01, z + S(a) * r * 1.02)], .006, m, 5)
    lat(x, y - .008, z, [(r * .77, 0), (r * .77, .012), (0, .012)], m, 24)
korb(.35, .22, 0, .20, .16); [ball(.35 + R(-.11, .11), .37 + R(-.02, .05), R(-.11, .11), R(.036, .05), "Kartoffel", (1.25, .9, 1), .25) for _ in range(16)]
korb(.92, .22, 0, .20, .16); [ball(.92 + R(-.11, .11), .38 + R(-.02, .04), R(-.11, .11), R(.036, .045), "Zwiebel", (1, .92, 1), .06) for _ in range(12)]
B(-.75, .905, .12, .52, .03, .34, "Holz_Dunkel", .010)      # Brett, Möhren, Messer
for k in range(5):
    z = .02 + k * .045; tube("mo", [(-.95, .934, z), (-.80, .934, z + .012), (-.68, .930, z + .02)], [.017, .013, .003], "Moehre", 9); [tube("gr", [(-.95, .934, z), (-1.0 - R(0, .05), .945 + R(0, .03), z + R(-.03, .03))], .003, "Gruen", 4) for _ in range(5)]
for k in range(9): cyl("sc", (-.58 + R(-.06, .06), .925 + .006 * (k % 3), .12 + R(-.10, .10)), .015, .007, "Moehre", 12)
B(-.74, .926, .245, .20, .004, .036, "Klinge", .001); B(-.575, .930, .245, .13, .018, .024, "Holz_Dunkel", .005)
lat(.05, .89, -.12, [(.07, 0), (.08, .015), (.15, .07), (.175, .115), (.182, .118), (.17, .108), (.13, .06), (0, .05)], "Keramik_Blau", 30); ball(.05, .955, -.12, .13, "Mehl", (1, .36, 1), .2, 3)      # Mehlschüssel
lat(.62, .888, .10, [(.24, 0), (.20, .004), (0, .006)], "Mehl", 26); ball(.62, .935, .10, .12, "Teig", (1.15, .42, 1.0), .22, 3)      # Teig
o = cyl("wh", (0, 0, 0), .034, .30, "Holz_Hell", 18); o.rotation_euler = (0, pi / 2, .35); o.location = V(.60, .925, .32)
for s in (-1, 1): o = cyl("wg", (0, 0, 0), .013, .085, "Holz_Dunkel", 10); o.rotation_euler = (0, pi / 2, .35); o.location = V(.60 + s * .19 * C(.35), .925, .32 - s * .19 * S(.35))
for x, z in ((1.05, -.2), (1.13, -.14), (1.07, -.09)): ball(x, .917, z, .027, "Ei", (1, 1.0, 1.3))
lat(1.08, .89, .22, [(.05, 0), (.055, .01), (.052, .10), (.035, .13), (.038, .145), (.03, .14), (.02, .1), (0, .03)], "Keramik_Braun", 20); [tube("lo", [(1.08 + .01 * i, .92, .22), (1.09 + .035 * i, 1.10, .22 + .02 * (i - 1)), (1.10 + .04 * i, 1.16, .22 + .025 * (i - 1))], [.006, .006, .013], "Holz_Hell", 7) for i in range(-1, 2)]
prop("Arbeitstisch")
# ================= Topfkranz an Ketten (Ursprung = Decke) =================
N = 40; H = -1.75
tube("rg", [(C(2 * pi * i / N) * 1.05, H, S(2 * pi * i / N) * .48) for i in range(N)], .020, "Eisen", 8, True); [tube("st", [(x, H, -.46), (x, H, .46)], .014, "Eisen", 8) for x in (-.4, .4)]
for sx in (-1, 1):
    for sz in (-1, 1): kette(sx * .62, H + .02, 0, sz * .385, r=.030)
for k in range(12):
    a = 2 * pi * k / 12 + .2; x = C(a) * 1.05; z = S(a) * .48; y = H - .07; q = [(x, H + .03, z), (x, H + .03, z + .03), (x, H - .05, z + .03), (x, y - .01, z), (x, y + .015, z - .02)]; tube("hk", q, .005, "Eisen", 6)
    dr = a + pi / 2; m = ("Kupfer", "Kupfer", "Messing", "Eisen", "Kupfer")[k % 5]; r = (.145, .11, .125, .15, .095)[k % 5]
    if k % 4 == 3:      # Schöpfkelle
        tube("ke", [(x, y, z), (x, y - .38, z), (x + .03, y - .43, z)], .006, m, 7); lat(x + .055, y - .475, z, [(0, 0), (.035, .008), (.052, .035), (.054, .05), (.05, .049), (.045, .03), (0, .012)], m, 18)
    else:      # Pfanne/Topf hochkant, Stiel oben
        L = .22; o = lat(0, 0, 0, [(0, 0), (r * .86, 0), (r * .92, .006), (r, .055 if k % 2 else .10), (r + .006, .058 if k % 2 else .103), (r - .006, .05 if k % 2 else .095), (r * .84, .010), (0, .010)], m, 30); rot(o, x=pi / 2, y=dr); o.location = V(x, y - L - r, z)
        tube("sl", [(x, y, z), (x, y - L * .5, z), (x, y - L - .01, z)], [.008, .009, .011], m if k % 3 else "Eisen", 8)
prop("Topfkranz")
# ================= Vorratsregal =================
for x in (-1.3, 0, 1.3): B(x, 1.22, 0, .07, 2.44, .52, "Holz_Dunkel", .010)
for y in (.12, .74, 1.30, 1.82, 2.42): B(0, y, 0, 2.72, .05, .54, "Holz_Dunkel", .008)
B(0, 1.25, -.25, 2.62, 2.4, .02, "Holz_Dunkel", .002)
farben = ("Glas_Rot", "Glas_Gelb", "Glas_Gruen", "Glas_Braun")
def glas(x, y, z, r, h, m): lat(x, y, z, [(r * .92, 0), (r, .01), (r, h * .74), (r * .72, h * .88), (r * .72, h)], m, 18); lat(x, y + h, z, [(r * .80, -.012), (r * .84, .0), (r * .80, .022), (0, .026)], random.choice(("Sackleinen", "Korken", "Stoff_Kariert")), 18)
x = -1.18
while x < 1.2:
    r = R(.05, .075)
    if abs(x + r) > .08: glas(x + r, 1.847, R(-.06, .08), r, R(.17, .30), random.choice(farben))
    x += 2 * r + R(.01, .035)
for x, z, r, h in ((-1.02, -.02, .17, .11), (-.62, .02, .20, .13), (-1.00, -.01, .15, .09)):      # Käselaibe
    yy = 1.327 + (.115 if r == .15 else 0); lat(x, yy, z, [(0, 0), (r * .95, 0), (r, .015), (r, h - .015), (r * .95, h), (0, h)], "Kaeserinde", 34)
prism("ks", (-.25, 1.327, .02), "y", [(0, 0), (.20, -.07), (.20, .07)], .12, "Kaese")
for k in range(6): o = ball(.25 + .19 * (k % 5), 1.385 + (.09 if k == 5 else 0), R(-.04, .06), .085, "Kruste", (1.25, .72, .85), .10, 3); [B(.25 + .19 * (k % 5) + dx, 1.44 + (.09 if k == 5 else 0), .02, .012, .008, .09, "Teig", .003) for dx in (-.04, 0, .04)]
for k in range(4): lat(-1.08 + .27 * k, .767, 0, [(.085, 0), (.11, .02), (.12, .14), (.09, .25), (.06, .28), (.068, .30), (.055, .30), (0, .28)], ("Keramik_Braun", "Keramik_Blau", "Keramik_Braun", "Zinn")[k], 24)
for k in range(9): ball(.20 + .12 * (k % 5) + .05 * (k // 5), .81 + .075 * (k // 5), .03 * S(k * 2.2), .052, "Apfel_Rot" if k % 3 else "Apfel_Gruen", (1, .9, 1), .05)
for k in range(3): ball(.98 + .02 * k, .84 + .05 * (k % 2), -.05 + .07 * k, .075, "Kohl", (1, .9, 1), .35, 3)
def sack(x, z, r, h, inhalt=None):
    lat(x, .145 if abs(z) < .3 else 0, z, [(0, 0), (r * .9, 0), (r * 1.05, h * .12), (r * 1.08, h * .4), (r * .92, h * .72), (r * .70, h * .88), (r * .86, h * .98), (r * .78, h), (r * .6, h * .88), (0, h * .86)], "Sackleinen", 22)
    if inhalt: [ball(x + R(-.5, .5) * r, (.145 if abs(z) < .3 else 0) + h * .90 + R(0, .02), z + R(-.5, .5) * r, .032, inhalt, (1.2, .9, 1), .2) for _ in range(9)]
sack(-1.0, 0, .19, .48); sack(-.52, .02, .20, .50, "Kartoffel"); sack(.42, 0, .20, .47, "Zwiebel"); sack(.92, .01, .20, .52)
for j, x in enumerate((-1.36, 1.36)):      # Zwiebelzopf und Würste am Pfosten
    for k in range(11 if j == 0 else 7):
        if j == 0: a = k * 2.2; ball(x - .01 + .035 * C(a), 1.95 - k * .07, .30 + .03 * S(a), .036, "Zwiebel", (1, .95, 1), .08)
        else: tube("wu", [(x, 2.02 - k * .135, .30), (x + .018, 1.990 - k * .135, .306), (x + .018, 1.930 - k * .135, .306), (x, 1.900 - k * .135, .30)], [.010, .021, .021, .010], "Wurst_Pelle", 12)
    tube("sn", [(x, 2.2, .27), (x, 1.95, .30)], .005, "Seil", 6)
prop("Vorratsregal")
# ================= Saftfass auf dem Bock =================
def dauben(L, r0, r1, n=20):
    for k in range(n):
        a0 = 2 * pi * k / n; bm = bmesh.new(); G = []
        for i in range(9):
            t = i / 8; r = r0 + (r1 - r0) * S(pi * t); z = -L / 2 + L * t; row = []
            for q, rr in ((a0 + .012, r), (a0 + pi / n, r + .006), (a0 + 2 * pi / n - .012, r)): row.append(bm.verts.new(V(C(q) * rr, S(q) * rr + .92, z)))
            G.append(row)
        for a, b in zip(G, G[1:]):
            for j in range(2): bm.faces.new((a[j], a[j + 1], b[j + 1], b[j]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("da", bm, "Holz_Fass"); smooth_by_angle(o, 50)
dauben(1.15, .44, .53); [cylx("bd", (0, .92, s * .545), .435, .03, "Holz_Fass", "z", 40) for s in (-1, 1)]; cylx("in", (0, .92, 0), .43, 1.1, "Holz_Dunkel", "z", 30)
for z, r in ((-.53, .458), (-.36, .505), (.36, .505), (.53, .458)): tube("rf", [(C(2 * pi * i / 40) * r, .92 + S(2 * pi * i / 40) * r, z) for i in range(40)], .013, "Eisen", 6, True)
for x in (-.24, 0, .24): B(x, .92, .563, .012, .8 if x == 0 else .66, .008, "Holz_Dunkel", .001)
for z in (-.36, .36):
    for s in (-1, 1): o = B(0, 0, 0, .11, .78, .11, "Holz_Dunkel", .012); rot(o, z=s * .30); o.location = V(s * .50, .37, z)
    B(0, .30, z, 1.02, .10, .09, "Holz_Dunkel", .010)
for s in (-1, 1): B(s * .57, .14, 0, .09, .09, .86, "Holz_Dunkel", .010)
tube("zh", [(0, .62, .55), (0, .62, .68), (0, .61, .71), (0, .55, .72)], [.020, .020, .021, .017], "Messing", 12); tube("zg", [(0, .63, .64), (0, .70, .64)], .009, "Messing", 8); B(0, .705, .64, .10, .018, .02, "Messing", .006); lat(0, .62, .56, [(.03, -.03), (.034, 0), (.03, .03)], "Messing", 14)
lat(0, 0, .74, [(.11, 0), (.125, .01), (.15, .20), (.155, .20), (.14, .02), (0, .015)], "Holz_Fass", 24); [lat(0, y, .74, [(.118 + y * .14, -.010), (.127 + y * .14, 0), (.118 + y * .14, .010)], "Eisen", 24) for y in (.04, .16)]; lat(0, .05, .74, [(.128, 0), (0, .002)], "Kuerbissaft", 24)
prop("Saftfass")
# ================= Spülstein =================
for s in (-1, 1): steine(s * .82 - .16, s * .82 + .16, 0, .66, 0, .52, "Stein_Bruch", .22, (.3, .4))
for x, z, w, d in ((0, .29, 2.1, .10), (0, -.29, 2.1, .10), (-1.0, 0, .10, .5), (1.0, 0, .10, .5), (.18, 0, .07, .5)): B(x, .80, z, w, .28, d, "Stein_Hell_K", .022)
B(0, .685, 0, 2.08, .06, .66, "Stein_Hell_K", .015); B(-.42, .865, 0, 1.10, .006, .5, "Wasserflaeche", .001)
B(0, 1.42, -.335, 2.1, .98, .03, "Moertel_K", .002); [B(-.945 + .21 * i, 1.03 + .196 * j, -.318, .202, .188, .022, "Fliesen_Blau" if (i + j * 3) % 7 == 0 else "Fliesen_K", .004) for i in range(10) for j in range(5)]; B(0, 1.93, -.31, 2.16, .05, .08, "Holz_Dunkel", .008)
tube("ro", [(-.42, 2.0, -.27), (-.42, 1.40, -.27), (-.42, 1.33, -.24), (-.42, 1.33, -.10), (-.42, 1.30, -.06), (-.42, 1.22, -.05)], .018, "Kupfer", 12); [tube("rd", [(-.42 + C(a) * .045, 1.41, -.215 + S(a) * .045), (-.42 - C(a) * .045, 1.41, -.215 - S(a) * .045)], .007, "Messing", 7) for a in (.4, .4 + pi / 2)]
def teller(x, y, z, r=.125): return lat(x, y, z, [(r * .55, 0), (r * .58, .008), (r * .95, .020), (r, .022), (r, .026), (r * .6, .014), (0, .012)], "Keramik_Weiss", 26)
for x, n in ((.42, 14), (.70, 9)): [teller(x + R(-.006, .006), .702 + .0135 * i, R(-.006, .006)) for i in range(n)]
for k in range(5): o = teller(0, 0, 0); rot(o, z=-1.25); o.location = V(-.80 + .10 * k, .93, .02)
for k, (dx, dz) in enumerate(((0, 0), (.05, .03), (-.04, .04), (.02, -.05), (.07, -.02), (-.05, -.03))): ball(-.18 + dx * 2, .872, .08 + dz * 2, R(.03, .05), "Schaum", (1, .6, 1), .1)
tube("la", [(.93, .945, .30), (.86, .95, .345), (.80, .80, .36), (.80, .66, .365)], .004, "Leinen_K", 5); B(.84, .80, .355, .26, .32, .012, "Leinen_K", .005)
prop("Spuelstein")
# ================= Anrichte (je Haus eine; Tuch bekommt die Hausfarbe) =================
B(0, .80, 0, 2.4, .07, .92, "Holz_Dunkel", .012); [lat(x, 0, z, [(.04, 0), (.055, .03), (.055, .1), (.036, .13), (.056, .3), (.036, .5), (.05, .55), (.05, .77), (0, .77)], "Holz_Dunkel", 18) for x in (-1.08, 1.08) for z in (-.36, .36)]
B(0, .72, 0, 2.2, .08, .76, "Holz_Dunkel", .010)
def tuchbahn(w, l, m, rand=0.0):      # Läufer quer über den Tisch, hängt vorn und hinten über
    P = [(-l, None)]; bm = bmesh.new(); G = []; U = 40; Wz = .47
    for i in range(U + 1):
        s = -(Wz + l) + 2 * (Wz + l) * i / U; row = []
        for j in range(25):
            x = -w / 2 + w * j / 24
            if abs(s) <= Wz: y, z = .838 + rand, s
            else: t = abs(s) - Wz; y = .838 - t; z = math.copysign(Wz + .008 + rand + .018 * t / l * (1 + S(x * 17 + (0 if s > 0 else 2))), s)
            row.append(bm.verts.new(V(x * (1 + .0), y, z)))
        G.append(row)
    for a, b in zip(G, G[1:]):
        for j in range(24): bm.faces.new((a[j], a[j + 1], b[j + 1], b[j]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("tu", bm, m); smooth_by_angle(o, 70); o.data.materials.append(M("Tuch_Kante"))
    for p in o.data.polygons:
        c = p.center
        if abs(abs(c.x) - .78) < .025 or (c.z < .535 and c.z > .49) or (abs(c.x) > .805 and 0): p.material_index = 1
tuchbahn(1.7, .36, "Tuch_Haus")
prop("Anrichte")
# ================= Gerichte =================
lat(0, 0, 0, [(.07, 0), (.08, .008), (.06, .025), (.12, .06), (.165, .12), (.17, .165), (.178, .17), (.165, .172), (.15, .12), (0, .1)], "Keramik_Weiss", 32); lat(0, .148, 0, [(.158, 0), (0, .004)], "Eintopf", 28)
for k in range(15): a = R(0, 6.28); r = .13 * math.sqrt(R(0, 1)); ball(C(a) * r, .150, S(a) * r, R(.014, .024), random.choice(("Moehre", "Kartoffel", "Braten", "Gruen")), (1.2, .7, 1), .2)
for s in (-1, 1): tube("hk", [(s * .17, .13, -.03), (s * .215, .14, -.025), (s * .215, .14, .025), (s * .17, .13, .03)], .009, "Keramik_Weiss", 8)
tube("ke", [(.05, .14, .02), (.13, .22, .05), (.20, .30, .08)], .006, "Silber", 7); prop("Speise_Eintopf")
lat(0, 0, 0, [(.10, 0), (.15, .006), (.165, .045), (.172, .047), (.176, .052), (.166, .056), (.155, .046), (0, .044)], "Kruste", 36); lat(0, .046, 0, [(.155, 0), (0, .003)], "Sirup", 30)
for i in range(-3, 4):
    l = math.sqrt(max(0, .152 ** 2 - (i * .042) ** 2)); B(i * .042, .053 + .002 * (i % 2), 0, .016, .008, 2 * l, "Kruste", .003); B(0, .056 - .002 * (i % 2), i * .042, 2 * l, .008, .016, "Kruste", .003)
for k in range(30): a = k * pi / 15; ball(C(a) * .166, .056, S(a) * .166, .013, "Kruste", (1.2, .7, 1))
prop("Speise_Torte")
lat(0, 0, 0, [(.12, 0), (.155, .006), (.166, .05), (.162, .06), (.10, .085), (0, .095)], "Teig", 34); [ball(C(k * pi / 12) * .160, .058, S(k * pi / 12) * .160, .017, "Teig", (1.2, .7, 1)) for k in range(24)]; [B(.0 + dx, .094, 0, .008, .004, .06, "Kruste", .001) for dx in (-.03, 0, .03)]; prop("Pastete_Roh")
# Hermines Strickmütze, Trittschemel
def muetze(h, r, ma, mb):
    lat(0, 0, 0, [(r, 0), (r * 1.04, .012), (r * 1.04, .03), (r * .99, .042)], mb, 26)
    for k in range(9): t = k / 9; q = r * math.cos(t * pi / 2) ** .7; lat(0, .042 + h * t, 0, [(q, -.004), (q * 1.02, h / 18), (r * math.cos(min(1, (k + 1) / 9) * pi / 2) ** .7 if k < 8 else .01, h / 9)], ma if k % 3 else mb, 26)
    ball(0, .05 + h, 0, .026, mb, jit=.35, sub=3)
muetze(.15, .095, "Wolle_Lila", "Wolle_Gelb"); prop("Elfenmuetze")
B(0, .20, 0, .42, .035, .28, "Holz_Hell", .010); [rot(B(0, 0, 0, .045, .20, .045, "Holz_Dunkel", .006), x=-sz * .14, z=sx * .14) for sx in () for sz in ()]
for sx in (-1, 1):
    for sz in (-1, 1): tube("bn", [(sx * .15, .19, sz * .09), (sx * .18, 0, sz * .115)], [.018, .015], "Holz_Dunkel", 8)
prop("Trittschemel")
# ================= Bilderrahmen fürs Obstbild (Bildfläche 1.22 × 1.595, Ursprung = Bildmitte) =================
W, HH = 1.22, 1.595
for t0, t1, z, h in ((.0, .035, .045, .03), (.03, .085, .06, .06), (.08, .125, .045, .05)):
    m = (t0 + t1) / 2; b = t1 - t0
    for s in (-1, 1): B(s * (W / 2 + m), 0, z - .02, b, HH + 2 * t1, h, "Rahmen", .009); B(0, s * (HH / 2 + m), z - .02, W + 2 * t0, b, h, "Rahmen", .009)
for s in (-1, 1):
    for q in (-1, 1): ball(s * (W / 2 + .06), q * (HH / 2 + .06), .06, .055, "Rahmen", (1, 1, .5)); ball(s * (W / 2 + .02), q * (HH / 2 + .06), .06, .03, "Rahmen", (1.3, .8, .5)); ball(s * (W / 2 + .06), q * (HH / 2 + .02), .06, .03, "Rahmen", (.8, 1.3, .5))
    for k in range(-3, 4): ball(s * (W / 2 + .058), k * .21, .072, .016, "Rahmen", (.8, 1.9, .6))
    for k in range(-2, 3): ball(k * .21, s * (HH / 2 + .058), .072, .016, "Rahmen", (1.9, .8, .6))
B(0, 0, -.005, W + .06, HH + .06, .03, "Holz_Dunkel", .004); B(0, -HH / 2 - .06, .085, .34, .06, .012, "Messing_Alt", .004); prop("Obstbild_Rahmen")
export(OUT)
