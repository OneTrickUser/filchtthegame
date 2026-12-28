# Krankenflügel: Eisenbett mit frischer Wäsche, Wandschirm, Medizinschrank, Rollwagen, fünf Arzneien, Krankenblatt, Waschschüssel
# → assets/env/kranken.glb. Front +z, Boden y = 0.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
D = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(D, "..", "assets", "env", "kranken.glb")
src = open(os.path.join(D, "build_zelt.py")).read(); exec(src[src.index("def tuch"):src.index("def hering")], globals())
random.seed(1891); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos
B = lambda x, y, z, w, h, d, m, b=0.008: box("b", (x, y, z), (w, h, d), m, b)
T = lambda P, r, m, k=10, zu=False: tube("t", P, r, m, k, zu)
L = lambda c, p, m, s=28: lathe("l", c, p, m, s)
EI, ME, LA = "Eisen_Weiss", "Messing", "Laken_Weiss"
W, H = 0.94, 2.0

# ================= Bett (Kopfende −z, 0,94 × 2,0 m): Eisenrohr weiß gestrichen, Messingknäufe =================
def ende(z, h):
    bog = [(-W / 2, .30, z)] + [(-W / 2, h - .16, z)] + [(-W / 2 + .16 - .16 * C(a), h - .16 + .16 * S(a), z) for a in [i * pi / 12 for i in range(1, 7)]] + [(W / 2 - .16 + .16 * S(a), h - .16 + .16 * C(a), z) for a in [i * pi / 12 for i in range(0, 6)]] + [(W / 2, h - .16, z), (W / 2, .30, z)]
    T(bog, .016, EI, 12)
    for s in (-1, 1): T([(s * W / 2, 0.05, z), (s * W / 2, .34, z)], .018, EI, 12); L((s * W / 2, 0, z), [(0, 0), (.022, .004), (.026, .022), (.022, .042), (.012, .052), (0, .052)], "Eisen", 18); L((s * W / 2, .315, z), [(.018, 0), (.026, .008), (.026, .022), (.018, .03)], ME, 18)
    T([(-W / 2, .40, z), (W / 2, .40, z)], .011, EI)
    for i in range(1, 8):
        x = -W / 2 + W * i / 8; top = h - (.0 if abs(x) < W / 2 - .16 else .16 - math.sqrt(max(0, .16 ** 2 - (abs(x) - W / 2 + .16) ** 2)))
        T([(x, .40, z), (x, top, z)], .0065, EI, 8); L((x, .40 + (top - .40) * .55, z), [(.0065, -.012), (.013, -.004), (.013, .004), (.0065, .012)], ME, 12)
ende(-H / 2, 1.18); ende(H / 2, .86)
for s in (-1, 1): B(s * W / 2, .33, 0, .025, .05, H, EI, .004); L((s * (W / 2 - .16), 1.18 + .012, -H / 2), [(0, 0), (.012, .003), (.022, .018), (.012, .034), (0, .037)], ME, 18)
for i in range(9): B(0, .34, -.88 + i * .22, W, .008, .05, "Eisen", .002)
def polster(cx, y0, cz, w, h, d, m, f=.0, n=30, k=4.0):           # Superellipsoid mit leichten Falten
    bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=n * 2, v_segments=n, radius=1)
    for v in bm.verts:
        x, y, z = v.co.x, v.co.z, v.co.y; m_ = (abs(x) ** k + abs(z) ** k) ** (1 / k); r = math.hypot(x, z); q = r / m_ if m_ > 1e-6 else 1
        X, Z = x * q, z * q; Yy = math.copysign(abs(y) ** .62, y); f_ = f * noise.noise(Vector((X * 4, Z * 5, y * 2))) if f else 0
        v.co = V(cx + X * w / 2, y0 + h / 2 + Yy * h / 2 + f_, cz + Z * d / 2)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("p", bm, m); smooth_by_angle(o, 70); return o
polster(0, .345, 0, W - .04, .17, H - .06, "Matratze", 0, 26, 9)
kissen = polster(0, .505, -.74, .70, .135, .40, LA, .02, 26, 3.2)
for v in kissen.data.vertices:                                      # Mulde für den Kopf (Blender: x, -z, y)
    if v.co.z > .57: v.co.z -= .055 * math.exp(-(v.co.x / .13) ** 2 - ((v.co.y - .72) / .15) ** 2)
def decke(u, v, hub=0.0, z0=-.46, z1=.95, a=.0):              # liegt auf, fällt an den Seiten herunter, straff mit Falten
    u = u * 2 - 1; x = u * .62; ax = abs(x); kn = W / 2 - .015; oben = min(ax, kn); fall = max(0, ax - kn); z = z0 + (z1 - z0) * v
    y = .525 + a - .10 * max(0, oben / kn - .86) ** 2 * 10 + .010 * noise.noise(Vector((x * 5, z * 4, 3))) + .006 * S(z * 13 + x * 5)
    X = math.copysign(min(oben + a * 1.1 * (1 if fall else 0) + .030 + .009 * S(z * 16) * min(1, fall * 8) if fall else oben, 9), x)
    return (X, y - fall * 1.45, z)
tuch(lambda u, v: decke(u, v, z0=-.60, z1=.96), 90, 60, LA, 80)
tuch(lambda u, v: decke(u, v, z0=-.40, z1=.955, a=.013), 90, 60, "Wolldecke_Blau", 80)
tuch(lambda u, v: decke(u, v, z0=-.52, z1=-.30, a=.024), 90, 14, LA, 80)
prop("Krankenbett")
# ---- Decke über einem Kranken (liegt auf dem Bett auf; Körperform darunter)
def huegel(x, z):
    k = math.exp(-(x / .20) ** 4) ; q = lambda c, b: math.exp(-((z - c) / b) ** 2)
    beine = .5 * (math.exp(-((x - .09) / .075) ** 2) + math.exp(-((x + .09) / .075) ** 2))
    if z < .05: return .215 * k * (1 if z > -.42 else 1)
    t = min(1, (z - .05) / .25); f = .215 * k * (1 - t) + .15 * beine * 1.25 * t; return f * (1 - max(0, min(1, (z - .62) / .16))) + .19 * math.exp(-((x) / .15) ** 2) * q(.66, .06)
def kd(u, v):
    X, y, z = decke(u, v, z0=-.52, z1=.955, a=.018); return (X, y + (huegel(X, z) if abs(X) < W / 2 - .02 else 0), z)
tuch(kd, 110, 90, "Wolldecke_Blau", 80)
def ks(u, v):
    X, y, z = decke(u, v, z0=-.56, z1=-.36, a=.030); return (X, y + (huegel(X, max(z, -.41)) if abs(X) < W / 2 - .02 else 0), z)
tuch(ks, 110, 14, LA, 80)
prop("Krankendecke")

# ================= Wandschirm: drei Flügel mit gerafftem Leinen (2,1 m breit, 1,75 m hoch) =================
x0, z0 = -1.0, 0.0
for i, a in enumerate((.35, -.35, .35)):
    dx, dz = C(a) * .68, S(a) * .68; p = lambda t, y, q=0.0: (x0 + dx * t - S(a) * q, y, z0 + dz * t + C(a) * q)
    for t in (0, 1): T([p(t, .02), p(t, 1.74)], .016, "Holz_Tisch", 12); L((p(t, 0)[0], 1.73, p(t, 0)[2]), [(.012, 0), (.020, .010), (.024, .026), (.016, .044), (0, .050)], "Holz_Tisch", 16)
    for y in (.16, 1.62): T([p(0, y), p(1, y)], .011, "Holz_Tisch", 10)
    tuch(lambda u, v, p=p: p(u * .93 + .035, 1.62 - 1.45 * v, .016 * S(u * 52 + .6 * S(v * 5)) * (.55 + .45 * S(v * pi))), 150, 14, LA, 80)
    x0 += dx; z0 += dz
prop("Wandschirm")

# ================= Medizinschrank (1,3 × 2,1 × 0,42 m): Eiche dunkel, Glastüren, volle Fächer =================
HO = "Holz_Dunkel"; w, d = 1.30, .40
B(0, .05, 0, w - .06, .10, d - .05, HO); B(0, .40, 0, w, .62, d, HO, .012); B(0, .73, .01, w + .06, .035, d + .05, "Holz_Tisch", .01)
for s in (-1, 1):
    B(s * w / 4, .40, d / 2 + .008, w / 2 - .06, .52, .022, "Holz_Tisch", .006); B(s * w / 4, .40, d / 2 + .02, w / 2 - .20, .38, .012, HO, .01); ball_ = L((s * .05, .40, d / 2 + .02), [(0, 0)], ME, 4) if False else None
    T([(s * .055, .36, d / 2 + .022), (s * .055, .37, d / 2 + .045), (s * .055, .43, d / 2 + .045), (s * .055, .44, d / 2 + .022)], .006, ME, 8)
B(0, 1.42, -d / 2 + .012, w, 1.36, .024, HO); B(0, 2.10, -.03, w + .08, .05, d - .02, "Holz_Tisch", .014); B(0, 2.14, -.03, w + .02, .03, d - .06, HO, .008)
for x in (-w / 2 + .014, 0, w / 2 - .014): B(x, 1.42, -.045, .028, 1.36, d - .10, HO, .004)
for y in (1.05, 1.38, 1.71): B(0, y, -.045, w - .03, .02, d - .10, "Holz_Tisch", .003)
for s in (-1, 1):
    cx = s * w / 4; zf = d / 2 - .085
    for yy in (.775, 2.06): B(cx, yy, zf, w / 2 - .02, .05, .024, "Holz_Tisch", .004)
    for xx in (-1, 1): B(cx + xx * (w / 4 - .032), 1.42, zf, .045, 1.33, .024, "Holz_Tisch", .004)
    B(cx, 1.42, zf, w / 2 - .06, 1.26, .004, "Glas_Klar", 0)
    T([(s * .058, 1.38, zf + .012), (s * .058, 1.39, zf + .032), (s * .058, 1.45, zf + .032), (s * .058, 1.46, zf + .012)], .005, ME, 8)
FL = ["Glas_Braun", "Glas_Gruen_Flasche", "Glas_Blau_Flasche", "Glas_Bernstein_Flasche", "Porzellan", "Glas_Rot", "Glas_Gelb"]
def flasche(x, y, z, r, h, m, et=True):
    a = random.random()
    if a < .4: p = [(0, 0), (r * .94, 0), (r, .006), (r, h * .60), (r * .8, h * .70), (r * .36, h * .76), (r * .34, h * .92), (r * .46, h * .93), (r * .46, h), (0, h)]
    elif a < .7: p = [(0, 0), (r * .8, 0), (r * 1.05, h * .14), (r * 1.08, h * .34), (r * .8, h * .54), (r * .30, h * .66), (r * .28, h * .92), (r * .42, h * .93), (r * .42, h), (0, h)]
    else: p = [(0, 0), (r, 0), (r * 1.02, .008), (r * 1.02, h * .74), (r * .86, h * .80), (r * .9, h * .82), (r * .9, h * .9), (r * .3, h * .95), (r * .22, h), (0, h)]
    L((x, y, z), p, m, 16)
    if a < .7: L((x, y + h * .985, z), [(0, 0), (r * .28, 0), (r * .32, h * .09), (0, h * .10)], "Korken", 12)
    if et and a < .4: lathe("et", (x, y + h * .16, z), [(r * 1.012, 0), (r * 1.012, h * .32)], "Papier_Alt", 16)
for y, hm in ((.755, .24), (1.06, .26), (1.39, .26), (1.72, .26)):
    x = -w / 2 + .07
    while x < w / 2 - .06:
        r = R(.024, .044); h = R(.13, hm)
        if abs(x) > .04 + r: flasche(x, y, R(-.06, -.02), r, h, random.choice(FL))
        if random.random() < .6 and abs(x + .02) > .06: flasche(x + .02, y, -.15, R(.024, .034), R(.16, hm), random.choice(FL), False)
        x += r * 2 + R(.015, .05)
prop("Medizinschrank")

# ================= Rollwagen mit Verbandzeug =================
for sx in (-1, 1):
    for sz in (-1, 1): T([(sx * .36, .09, sz * .21), (sx * .36, .86, sz * .21)], .011, EI, 10); L((sx * .36, 0, sz * .21), [(0, .09), (.012, .085)], "Eisen", 10); o = cyl("ra", (sx * .36, .045, sz * .21), .045, .022, "Eisen", 24, bev=.004); o.rotation_euler = (pi / 2, 0, 0)
for y in (.32, .82):
    B(0, y, 0, .74, .012, .44, "Emaille_Weiss", .004)
    T([(-.37, y + .03, -.22), (.37, y + .03, -.22), (.37, y + .03, .22), (-.37, y + .03, .22)], .006, EI, 8, True)
T([(.36, .86, -.21), (.44, .90, -.21), (.44, .90, .21), (.36, .86, .21)], .011, EI, 10)
def rolle(x, y, z, r, h, m=LA): L((x, y, z), [(0, 0), (r, 0), (r, h), (r * .8, h), (r * .78, h - .003), (r * .55, h), (r * .52, h - .003), (r * .3, h), (0, h - .004)], m, 22)
for x, z, r in ((-.26, -.10, .034), (-.18, -.12, .030), (-.24, -.02, .030)): rolle(x, .828, z, r, .055)
rolle(-.22, .883, -.09, .028, .05)
L((.12, .828, -.06), [(0, 0), (.07, 0), (.115, .055), (.125, .060), (.122, .064), (.108, .055), (.066, .008), (0, .008)], "Emaille_Weiss", 32); L((.12, .843, -.06), [(0, 0), (.094, 0)], "Wasser_Klar", 28)
for i in range(3): flasche(-.05 + .0 * i, .828, .12 - i * .001, .028, .15, FL[0]) if i == 0 else flasche(.02 + i * .075, .828, .13, .024 + .004 * i, .13 + .02 * i, FL[i * 2])
for i in range(4): polster(-.18, .335 + i * .032, 0, .30, .036, .24, LA, .003, 14, 5)
L((.20, .328, 0), [(0, 0), (.09, 0), (.125, .16), (.133, .165), (.128, .17), (.086, .01), (0, .01)], "Emaille_Weiss", 30)
prop("Rollwagen")

# ================= Fünf Arzneien zum Tragen (0,24 m), jede mit eigener Form =================
def zettel(r, y, h, z=0): lathe("et", (0, y, z), [(r, 0), (r, h)], "Papier_Alt", 30)
kork = lambda y, r: L((0, y, 0), [(0, 0), (r * .92, 0), (r, .004), (r * 1.12, .030), (r * 1.05, .034), (0, .034)], "Korken", 18)
L((0, 0, 0), [(0, 0), (.044, 0), (.050, .005), (.050, .130), (.044, .150), (.020, .168), (.018, .205), (.025, .207), (.025, .217), (0, .217)], "Glas_Rot", 36); zettel(.0508, .035, .070); kork(.212, .017); prop("Arznei_Pfeffer")
L((0, 0, 0), [(0, 0), (.036, 0), (.062, .025), (.068, .055), (.058, .090), (.030, .115), (.016, .128), (.015, .190), (.023, .192), (.023, .202), (0, .202)], "Glas_Gruen", 36); kork(.197, .015); T([(.017 * C(a), .150, .017 * S(a)) for a in [i * pi / 9 for i in range(18)]], .003, "Stroh", 6, True); B(0, .118, .058, .040, .034, .002, "Papier_Alt", 0); prop("Arznei_Schrumpf")
L((0, 0, 0), [(0, 0), (.052, 0), (.054, .004), (.054, .100), (.050, .108), (.050, .112), (0, .112)], "Porzellan", 36); L((0, .112, 0), [(0, 0), (.057, 0), (.057, .012), (.045, .026), (.012, .034), (.010, .040), (.015, .050), (0, .058)], "Porzellan", 36); zettel(.0548, .030, .050); L((0, .012, 0), [(.0546, 0), (.0552, .003), (.0546, .006)], "Gold", 36); L((0, .088, 0), [(.0546, 0), (.0552, .003), (.0546, .006)], "Gold", 36); prop("Arznei_Salbe")
o = cyl("h", (0, .008, 0), .040, .016, "Glas_Blau", 6); L((0, .016, 0), [(0, 0), (.040, 0), (.040, .125), (.030, .145), (.016, .155), (.015, .200), (.024, .203), (.024, .212), (0, .212)], "Glas_Blau", 6); L((0, .228, 0), [(0, 0), (.012, 0), (.026, .020), (.020, .038), (0, .046)], "Glas_Blau", 8); B(0, .080, .0355, .036, .055, .002, "Papier_Alt", 0); prop("Arznei_Schlaf")
L((0, 0, 0), [(0, 0), (.030, 0), (.034, .006), (.034, .175), (.040, .180), (.040, .188), (0, .188)], "Glas_Gelb", 30); zettel(.0348, .050, .075); kork(.183, .030); T([(.0355 * C(a), .150, .0355 * S(a)) for a in [i * pi / 9 for i in range(18)]], .0028, "Stoff_Rot", 6, True); prop("Arznei_Knochen")

# ================= Krankenblatt am Bettende; Waschschüssel mit Krug auf Ständer; Schulterwaage =================
B(0, 0, 0, .23, .31, .010, "Holz_Tisch", .004); B(0, -.012, .007, .205, .265, .003, "Papier_Alt", 0); B(0, .140, .010, .09, .022, .012, ME, .004)
for i in range(7): B(-.01 + R(-.006, .006), .085 - i * .030, .0092, .15 - R(0, .05), .0028, .0006, "Tinte", 0)
T([(-.05, .155, -.004), (-.05, .185, -.02), (-.05, .175, -.045)], .003, "Eisen", 6); T([(.05, .155, -.004), (.05, .185, -.02), (.05, .175, -.045)], .003, "Eisen", 6); prop("Krankenblatt")
for a in (0.5, 2.6, 4.7): T([(.24 * C(a), 0, .24 * S(a)), (.15 * C(a), .25, .15 * S(a)), (.17 * C(a), .62, .17 * S(a)), (.20 * C(a), .76, .20 * S(a))], .010, EI, 10)
T([(.196 * C(a), .76, .196 * S(a)) for a in [i * pi / 18 for i in range(36)]], .010, EI, 8, True); L((0, .28, 0), [(0, 0), (.155, 0), (.155, .012), (0, .012)], EI, 30)
L((0, .70, 0), [(0, 0), (.09, 0), (.18, .075), (.235, .095), (.235, .101), (.175, .085), (.085, .010), (0, .010)], "Emaille_Weiss", 40); L((0, .755, 0), [(0, 0), (.158, 0)], "Wasser_Klar", 36)
L((0, .292, 0), [(0, 0), (.060, 0), (.090, .05), (.088, .13), (.055, .19), (.052, .23), (.068, .27), (.063, .27), (.047, .23), (.050, .19), (0, .18)], "Emaille_Weiss", 32); T([(.060, .52, 0), (.12, .53, 0), (.135, .46, 0), (.090, .38, 0)], .008, "Emaille_Weiss", 10); prop("Waschstaender")
export(OUT)
