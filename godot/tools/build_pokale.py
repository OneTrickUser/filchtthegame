# Pokalzimmer: Pokale, Ehrenschilde, Medaillen, Ehrentafel, Stufenregal, Hauspokal → assets/env/pokale.glb. Front +z, Boden y = 0.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
HIER = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HIER, "..", "assets", "env", "pokale.glb")
pi = math.pi; C = math.cos; S = math.sin; HD = "Holz_Dunkel"
B = lambda x, y, z, w, h, d, m, b=0.006: box("b", (x, y, z), (w, h, d), m, b)
T = lambda P, r, m, k=10, zu=False: tube("t", P, r, m, k, zu)
def ei(x, y, z, r, m, s=(1, 1, 1), n=3):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=n, radius=r)
    for v in bm.verts: v.co = Vector((v.co.x * s[0], v.co.y * s[2], v.co.z * s[1]))
    o = obj("e", bm, m); o.location = V(x, y, z); smooth_by_angle(o, 60); return o
def glatt(P, k=6):
    P = [Vector(p + (0,) * (3 - len(p))) for p in P]; Q = [P[0] * 2 - P[1]] + P + [P[-1] * 2 - P[-2]]; o = []
    for i in range(1, len(Q) - 2):
        a, b, c, d = Q[i - 1:i + 3]
        for j in range(k): t = j / k; o.append(tuple(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)))
    return o + [tuple(P[-1])]
prof = lambda P, k=5: [(max(p[0], .0005), p[1]) for p in glatt(P, k)]
def L(x, y, z, P, m, seg=40, k=5): return lathe("l", (x, y, z), prof(P, k), m, seg)
def sockel(h, r, m=HD, zeile=True):      # Holzfuß mit Messingschild
    lathe("so", (0, 0, 0), [(r, 0), (r * 1.02, .006), (r * 1.0, .012), (r * .86, h * .55), (r * .84, h * .8), (r * .88, h * .9), (r * .84, h)], m, 40)
    if zeile: B(0, h * .52, r * .88, r * .9, h * .34, .006, "Messing", .002)
def henkel(P, r, m, s=(1, -1)):
    for q in s: T([(p[0] * q, p[1], 0) for p in glatt(P, 7)], r, m, 10)
def perlen(y, r, n, d, m):
    for i in range(n): a = 2 * pi * i / n; ei(r * C(a), y, r * S(a), d, m, n=1)
def lorbeer(x, y, z, R, m, n=11, g=1.0):       # Kranz aus Blättern, unten zusammen, oben offen
    for s in (1, -1):
        T([(x + s * R * S(t), y - R * C(t), z) for t in [i * 2.6 / 16 for i in range(17)]], .0035 * g, m, 6)
        for i in range(n):
            t = .18 + i * 2.35 / n
            for q in (.55, -.55):
                w = t + pi / 2 * 0; d = Vector((s * C(w), S(w), 0)); nrm = Vector((s * S(w), -C(w), 0)); r = (d * .8 + nrm * q).normalized(); p = Vector((x + s * R * S(t), y - R * C(t), z)) + r * .017 * g
                o = ei(0, 0, 0, .017 * g, m, (1, .34, .22), 2); o.rotation_euler = (0, -math.atan2(r.y, r.x), 0); o.location = V(p.x, p.y, p.z + .003 * g)

# ---- Pokal_A: hoher Deckelpokal mit zwei Henkeln (0,56 m)
sockel(.09, .085)
L(0, .09, 0, [(.066, 0), (.062, .012), (.03, .03), (.014, .06), (.016, .085), (.028, .098), (.014, .112), (.02, .128), (.05, .15), (.078, .19), (.088, .24), (.084, .285), (.092, .30), (.092, .306)], "Gold", 48)
L(0, .396, 0, [(.094, 0), (.09, .012), (.07, .034), (.04, .052), (.018, .062), (.012, .078), (.02, .09), (.012, .102), (.001, .118)], "Gold", 48)
henkel([(.078, .36), (.12, .385), (.155, .355), (.15, .30), (.112, .262), (.074, .272)], [.0085] * 36, "Gold"); perlen(.391, .092, 36, .0042, "Gold")
for i in range(12): a = 2 * pi * i / 12; T([(C(a) * r, .09 + y, S(a) * r) for r, y in ((.03, .136), (.058, .155), (.079, .185), (.088, .225))], [.002, .0055, .006, .002], "Gold", 6)
B(0, .335, .0865, .05, .04, .006, "Silber", .004); prop("Pokal_A")
# ---- Pokal_B: breite Silberschale mit Löwenringen (0,30 m)
sockel(.07, .095)
L(0, .07, 0, [(.07, 0), (.064, .012), (.03, .028), (.022, .046), (.036, .058), (.026, .066), (.06, .082), (.125, .115), (.158, .165), (.166, .205), (.174, .212), (.172, .218), (.158, .21), (.146, .165), (.11, .12), (.001, .09)], "Silber", 56)
for i in range(20): a = 2 * pi * i / 20; T([(C(a) * r, .07 + y, S(a) * r) for r, y in ((.066, .083), (.126, .113), (.158, .16), (.164, .19))], [.002, .006, .0065, .002], "Silber", 6)
for s in (-1, 1):
    ei(s * .168, .235, 0, .019, "Gold", (.8, 1, 1)); T([(s * .186, .208 + .03 * C(t), .03 * S(t)) for t in [i * pi / 12 for i in range(24)]], .0045, "Gold", 8, True)
perlen(.286, .170, 52, .0042, "Gold"); prop("Pokal_B")
# ---- Pokal_C: schlanker Kelch (0,42 m)
sockel(.06, .062)
L(0, .06, 0, [(.052, 0), (.048, .01), (.018, .03), (.009, .06), (.011, .10), (.02, .112), (.01, .124), (.012, .15), (.034, .175), (.05, .215), (.053, .28), (.058, .345), (.06, .356), (.056, .356), (.05, .28), (.046, .215), (.001, .18)], "Silber", 44)
L(0, .272, 0, [(.0515, 0), (.056, .006), (.0525, .014)], "Gold", 44); L(0, .37, 0, [(.0565, 0), (.0605, .005), (.0575, .012)], "Gold", 44)
for i in range(6): a = 2 * pi * i / 6; ei(C(a) * .0545, .330, S(a) * .0545, .0085, "Edelstein" if i % 2 else "Edelstein_Blau", (1, 1.3, 1), 2)
prop("Pokal_C")
# ---- Pokal_Schnatz: Säule, darauf der goldene Schnatz mit Flügeln (0,46 m)
B(0, .02, 0, .15, .04, .15, HD, .006); B(0, .056, 0, .115, .034, .115, HD, .005); B(0, .04, .077, .08, .022, .004, "Messing", .0015)
L(0, .073, 0, [(.034, 0), (.036, .008), (.024, .018), (.022, .03)], "Gold", 32); lathe("sa", (0, .10, 0), [(.021, 0), (.018, .19)], "Zahn", 24)
for i in range(12): a = 2 * pi * i / 12; T([(C(a) * .0205, .104, S(a) * .0205), (C(a) * .018, .286, S(a) * .018)], .0022, "Zahn", 6)
L(0, .288, 0, [(.02, 0), (.03, .012), (.034, .022), (.012, .026), (.007, .05), (.012, .058)], "Gold", 32); ei(0, .374, 0, .034, "Gold")
T([(.0345 * C(t), .374 + .0345 * S(t), 0) for t in [i * pi / 18 for i in range(36)]], .0016, "Messing", 6, True); T([(0, .374 + .0345 * S(t), .0345 * C(t)) for t in [i * pi / 18 for i in range(36)]], .0012, "Messing", 6, True)
for s in (-1, 1):
    for i in range(8):
        f = i / 7; w = .95 - f * 1.0; l = .15 - .075 * f; a = Vector((s * .032, .384 - f * .012, -.004)); d = Vector((s * C(w), S(w), -.15))
        T([tuple(a + d * l * t + Vector((0, -.020 * t * t, 0))) for t in (0, .25, .5, .75, 1)], [.0028, .0052, .0058, .0046, .001], "Gold", 6)
    T([(s * .03, .384, 0), (s * .065, .42, -.005), (s * .095, .468, -.015)], [.005, .0045, .002], "Gold", 8)
prop("Pokal_Schnatz")
# ---- Ehrenschild: Holzschild mit getriebenem Mittelschild und Namensplättchen (0,62 × 0,74)
def schild(w, h, y0, z, t, m, bev):
    P = [(-w, y0 + h), (-w * .55, y0 + h * .955), (0, y0 + h * 1.02), (w * .55, y0 + h * .955), (w, y0 + h), (w * .97, y0 + h * .55), (w * .78, y0 + h * .28), (w * .42, y0 + h * .09), (0, y0), (-w * .42, y0 + h * .09), (-w * .78, y0 + h * .28), (-w * .97, y0 + h * .55)]
    bm = bmesh.new(); a = [bm.verts.new(V(x, y, z)) for x, y in P]; b = [bm.verts.new(V(x, y, z + t)) for x, y in P]; bm.faces.new(a); bm.faces.new(b); n = len(P)
    for i in range(n): bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("sch", bm, m); bevel(o, bev, 3); return o
schild(.30, .72, 0, 0, .028, HD, .010); schild(.165, .36, .23, .024, .016, "Silber", .008); lorbeer(0, .42, .044, .088, "Gold"); ei(0, .425, .040, .034, "Gold", (1, 1, .35))
B(0, .645, .032, .26, .050, .008, "Messing", .003)
for i, (x, y) in enumerate([(s * .225, .52 - k * .085) for k in range(4) for s in (-1, 1)] + [(-.11, .16), (.11, .16), (0, .10)]): B(x, y, .031, .07, .045, .006, "Messing" if i % 3 else "Silber_Alt", .003)
prop("Ehrenschild")
# ---- Medaille: Kästchen mit Samt, Band und Münze (0,30 × 0,40)
B(0, .20, .010, .30, .40, .02, "Samt_Schwarz", .004)
for s in (-1, 1): B(s * .144, .20, .018, .026, .40, .036, HD, .006); B(0, .20 + s * .194, .018, .31, .026, .036, HD, .006)
for s in (-1, 1): o = B(0, 0, 0, .030, .15, .003, "Samt_Rot", .001); rot(o, z=s * .20); o.location = V(s * .017, .285, .023 + .002 * s)
o = lathe("mu", (0, 0, 0), [(.0005, 0), (.046, 0), (.050, .003), (.050, .007), (.046, .010), (.043, .007), (.0005, .007)], "Gold", 40); rot(o, x=pi / 2); o.location = V(0, .165, .022)
T([(.009 * C(t), .218 + .009 * S(t), .027) for t in [i * pi / 8 for i in range(16)]], .0022, "Gold", 6, True); lorbeer(0, .165, .031, .029, "Gold", 7, .42); B(0, .060, .022, .15, .032, .005, "Messing", .002); prop("Medaille")
# ---- Ehrentafel: große Holztafel mit Giebel und 2 × 9 Schildern (2,2 × 1,7)
B(0, .80, .025, 2.10, 1.46, .05, HD, .008)
for s in (-1, 1): B(s * 1.05, .80, .045, .12, 1.56, .09, HD, .012); ei(s * 1.05, 1.66, .045, .055, "Gold", (1, 1, 1)); B(s * 1.05, .06, .05, .16, .12, .11, HD, .012)
B(0, 1.565, .05, 2.30, .08, .12, HD, .014); B(0, 1.61, .055, 2.36, .03, .14, HD, .010); B(0, .06, .045, 2.0, .10, .09, HD, .012); lorbeer(0, 1.72, .06, .085, "Gold"); ei(0, 1.72, .06, .040, "Gold", (1, 1, .4))
B(0, 1.40, .054, 1.30, .15, .010, "Messing", .004)
for k in range(9):
    for s in (-1, 1): B(s * .49, 1.235 - k * .125, .054, .84, .082, .008, "Messing" if (k * 3 + s) % 4 else "Silber_Alt", .003)
prop("Ehrentafel")
# ---- Stufenregal: drei Stufen für Pokale, 3,0 m breit, unten Schranktüren
B(0, .05, 0, 2.94, .10, .52, HD, .010); B(0, .47, -.01, 3.0, .76, .50, HD, .008); B(0, .87, 0, 3.08, .05, .60, HD, .014)
for i in range(4):
    x = -1.11 + i * .74; B(x, .47, .245, .68, .68, .03, HD, .006)
    for s in (-1, 1): B(x + s * .30, .47, .262, .06, .66, .022, HD, .006); B(x, .47 + s * .30, .262, .66, .06, .022, HD, .006)
    B(x, .47, .258, .44, .44, .022, HD, .012); ei(x + (.30 if i % 2 == 0 else -.30), .50, .285, .015, "Messing", n=2)
B(0, 1.02, -.08, 2.96, .25, .40, HD, .008); B(0, 1.155, -.075, 3.0, .03, .43, HD, .010); B(0, 1.30, -.18, 2.96, .26, .20, HD, .008); B(0, 1.445, -.17, 3.0, .03, .25, HD, .010); B(0, 1.75, -.285, 3.0, 2.0 - .3, .03, HD, .006)
for s in (-1, 1): B(s * 1.50, 1.74, -.22, .08, 1.70, .16, HD, .012)
B(0, 2.60, -.20, 3.12, .08, .24, HD, .016); B(0, 2.655, -.19, 3.2, .04, .30, HD, .012); prop("Pokalregal")
# ---- Hauspokal: der große Silberpokal der Hausmeisterschaft auf rundem Sockel (Pokal 0,85 m, gesamt 1,75 m)
lathe("rs", (0, 0, 0), [(.52, 0), (.52, .05), (.49, .08), (.46, .12), (.40, .15), (.385, .20), (.385, .70), (.40, .74), (.45, .78), (.47, .82), (.46, .86), (.44, .88), (.0005, .88)], "Stein_Trim", 56); lathe("rg", (0, .20, 0), [(.386, 0), (.394, .012), (.386, .024)], "Messing", 56)
L(0, .88, 0, [(.20, 0), (.205, .02), (.17, .04), (.07, .075), (.034, .12), (.03, .17), (.055, .20), (.032, .23), (.045, .26), (.13, .31), (.205, .40), (.232, .51), (.222, .63), (.24, .69), (.262, .72), (.256, .728), (.215, .68), (.212, .52), (.18, .40), (.001, .33)], "Silber", 72, 7)
perlen(1.606, .259, 60, .0075, "Gold"); perlen(.905, .203, 48, .006, "Gold"); L(0, 1.49, 0, [(.224, 0), (.236, .010), (.226, .022)], "Gold", 72); L(0, 1.285, 0, [(.205, 0), (.218, .010), (.213, .022)], "Gold", 72)
for i in range(16): a = 2 * pi * i / 16; T([(C(a) * r, .88 + y, S(a) * r) for r, y in ((.062, .268), (.135, .313), (.186, .37), (.206, .402))], [.003, .013, .014, .004], "Silber", 8)
for i, m in enumerate(("Edelstein", "Edelstein_Blau", "Edelstein_Gelb", "Edelstein_Gruen")):
    a = pi / 4 + i * pi / 2; c, s = C(a), S(a); ei(c * .226, 1.39, s * .226, .034, m, (1, 1.35, 1), 2)
    q = Vector((-s, 0, c)); T([tuple(Vector((c * .230, 1.39, s * .230)) + q * .040 * C(t) + Vector((0, .053 * S(t), 0))) for t in [k * pi / 12 for k in range(24)]], .006, "Gold", 8, True)
henkel([(.205, 1.30), (.29, 1.27), (.375, 1.33), (.385, 1.45), (.33, 1.545), (.27, 1.53), (.262, 1.47), (.30, 1.44)], [.017 - .008 * i / 49 for i in range(50)], "Silber")
for s in (-1, 1): ei(s * .306, 1.437, 0, .019, "Silber", (1.5, .8, 1), 2); ei(s * .318, 1.446, .012, .004, "Edelstein_Gruen", n=1); ei(s * .318, 1.446, -.012, .004, "Edelstein_Gruen", n=1)
prop("Hauspokal")
export(OUT)
