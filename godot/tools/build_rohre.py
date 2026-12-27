# „Rohrbruch“: Rohrstücke zum Drehen (Mitte = Drehpunkt, Öffnung nach +z in den Raum), Wandnische, Ein-/Ausläufe, Manometer, Wandklappe, Quietscheente → assets/env/rohre.glb
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "rohre.glb")
random.seed(11); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos
B = lambda x, y, z, w, h, d, m, b=0.004: box("b", (x, y, z), (w, h, d), m, b)
G = 0.36; H = G / 2; r = 0.047      # Rastermaß, halbe Kachel, Rohrradius
def muffe(d, m="Messing"):      # Überwurfmutter an der Kante; d = Richtung (x, y)
    x, y = d; ax = "x" if x else "y"; c = lambda a: (x * a, y * a, 0)
    cylx("mu", c(H - .030), r + .017, .044, m, ax, 6, .004); cylx("mr", c(H - .061), r + .009, .016, m, ax, 28, .003); cylx("mk", c(H - .006), r + .005, .010, "Gummi_Rot", ax, 24, .001)
L = H - .02
# Gerade: links-rechts, mit Handrad-Stummel und Prägung
tube("ro", [(-L, 0, 0), (-L / 2, 0, 0), (0, 0, 0), (L / 2, 0, 0), (L, 0, 0)], r, "Kupfer_Rohr", 28); muffe((1, 0)); muffe((-1, 0))
for x in (-.028, .028): cylx("ri", (x, 0, 0), r + .006, .010, "Messing", "x", 28, .003)
cylx("sb", (0, 0, 0), r + .003, .044, "Kupfer_Dunkel", "x", 28, .002); cylx("st", (0, 0, r + .008), .015, .022, "Messing", "z", 6, .003); prop("Rohr_Gerade")
# Bogen: links und unten offen
k = .105; P = [(-L, 0, 0), (-k, 0, 0)] + [(-k + k * S(a), -k + k * C(a), 0) for a in [i / 10 * pi / 2 for i in range(1, 10)]] + [(0, -k, 0), (0, -L, 0)]
tube("bo", P, r, "Kupfer_Rohr", 28); muffe((-1, 0)); muffe((0, -1))
for a in (.12, pi / 2 - .12):
    q = [(-k + k * S(a) + (r + .004) * (S(a) * C(t)), -k + k * C(a) + (r + .004) * (C(a) * C(t)), (r + .004) * S(t)) for t in [i / 24 * 2 * pi for i in range(24)]]; tube("rg", q, .0065, "Messing", 8, True)
prop("Rohr_Bogen")
# T-Stück: links, rechts, unten
tube("t1", [(-L, 0, 0), (0, 0, 0), (L, 0, 0)], r, "Kupfer_Rohr", 28); tube("t2", [(0, 0, 0), (0, -L, 0)], r * .995, "Kupfer_Rohr", 28)
for d in ((1, 0), (-1, 0), (0, -1)): muffe(d)
lathe("kg", (0, 0, 0), [(0, -.064), (.036, -.054), (.057, -.030), (.066, 0), (.057, .030), (.036, .054), (0, .064)], "Messing", 32); cylx("k2", (0, 0, .066), .020, .018, "Messing", "z", 6, .003); prop("Rohr_T")
# Kreuz
tube("t1", [(-L, 0, 0), (0, 0, 0), (L, 0, 0)], r, "Kupfer_Rohr", 28); tube("t2", [(0, L, 0), (0, 0, 0), (0, -L, 0)], r * .995, "Kupfer_Rohr", 28)
for d in ((1, 0), (-1, 0), (0, -1), (0, 1)): muffe(d)
lathe("kg", (0, 0, 0), [(0, -.066), (.040, -.056), (.060, -.030), (.069, 0), (.060, .030), (.040, .056), (0, .066)], "Messing", 32); cylx("k2", (0, 0, .069), .022, .018, "Messing", "z", 6, .003); prop("Rohr_Kreuz")
# Festgerostet: Eisenspange mit Vorhängeschloss-Schrauben über der Kachel
for s in (-1, 1):
    B(s * .118, s * -.118, -.02, .060, .060, .012, "Rost", .006); cylx("sr", (s * .118, s * -.118, -.004), .015, .020, "Eisen", "z", 6, .003)
n = 17; q = [(-.118 + .236 * i / (n - 1), .118 - .236 * i / (n - 1), -.008 + .078 * S(pi * i / (n - 1)) ** .55) for i in range(n)]
for o in (-.012, -.004, .004, .012): tube("bg", [(x + o, y + o, z) for x, y, z in q], .0062, "Rost", 8)
prop("Rohr_Spange")
# Einlauf/Auslauf-Stutzen am Rand (zeigt nach -x, Mündung an der Kachelkante bei x = 0)
tube("e", [(0, 0, 0), (-.05, 0, 0), (-.10, 0, -.006), (-.15, 0, -.05), (-.17, 0, -.12), (-.17, 0, -.2)], r, "Kupfer_Rohr", 28); cylx("em", (-.030, 0, 0), r + .017, .044, "Messing", "x", 6, .004); cylx("er", (-.064, 0, 0), r + .010, .016, "Messing", "x", 28, .003); prop("Rohr_Stutzen")
# Handrad (Ventil am Einlauf), Mitte = Achse, zeigt nach +z
tube("hr", [(.062 * C(a), .062 * S(a), .03) for a in [i / 36 * 2 * pi for i in range(36)]], .0085, "Rot_Lack", 12, True); cylx("hn", (0, 0, .026), .016, .026, "Rot_Lack", "z", 24, .004); cylx("ha", (0, 0, .005), .009, .07, "Messing", "z", 14, .002)
for i in range(5): a = i / 5 * 2 * pi; tube("hs", [(.012 * C(a), .012 * S(a), .028), (.036 * C(a), .036 * S(a), .024), (.060 * C(a), .060 * S(a), .03)], .0055, "Rot_Lack", 8)
prop("Rohr_Handrad")
# Manometer mit Zeiger extra
rot(lathe("mg", (0, 0, 0), [(0, 0), (.064, 0), (.068, .006), (.068, .030), (.062, .036), (.056, .034), (.056, .026)], "Messing", 40), x=pi / 2)
cylx("zf", (0, 0, .0275), .0565, .003, "Emaille_Weiss", "z", 40)
for i in range(11):
    a = math.radians(225 - 27 * i); o = B(.045 * C(a), .045 * S(a), .0294, .012 if i % 5 == 0 else .007, .0022, .001, "Rot_Lack" if i > 7 else "Tinte", 0); rot(o, z=a)
prop("Manometer")
o = B(.018, 0, .0312, .050, .0035, .0015, "Tinte", 0); cylx("zn", (0, 0, .0315), .006, .005, "Messing", "z", 16, .001); prop("Manometer_Zeiger")
# Quietscheente (Ursprung unten Mitte, Schnabel nach +z), 11 cm
def ei(c, a, m, seg=40, rg=22, f=None):
    bm = bmesh.new(); V_ = []
    for i in range(1, rg):
        t = pi * i / rg; row = []
        for j in range(seg):
            p = 2 * pi * j / seg; x, y, z = S(t) * S(p), C(t), S(t) * C(p); x, y, z = f(x, y, z) if f else (x, y, z); row.append(bm.verts.new(V(c[0] + a[0] * x, c[1] + a[1] * y, c[2] + a[2] * z)))
        V_.append(row)
    for i in range(len(V_) - 1):
        for j in range(seg): bm.faces.new((V_[i][j], V_[i][(j + 1) % seg], V_[i + 1][(j + 1) % seg], V_[i + 1][j]))
    bm.faces.new(V_[0]); bm.faces.new(V_[-1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("ei", bm, m); smooth_by_angle(o, 80); return o
def rumpf(x, y, z):      # flach unten, Bürzel hinten hoch
    y = max(y, -.72); h = max(0, -z); return x * (1 - .55 * h ** 2), y + .75 * h ** 2.2 * (1 if y > -.4 else .75), z * (1 + .08 * h)
ei((0, .031, 0), (.040, .036, .052), "Gummi_Gelb", f=rumpf); ei((0, .079, .022), (.028, .027, .028), "Gummi_Gelb")
for s in (-1, 1):
    ei((s * .036, .037, -.004), (.010, .017, .028), "Gummi_Gelb", 24, 14, lambda x, y, z: (x, y + .5 * max(0, -z) ** 2, z)); ei((s * .0135, .086, .0445), (.0052, .0062, .0035), "Emaille_Weiss", 16, 10); ei((s * .0137, .0858, .0475), (.0026, .0034, .0016), "Tinte", 12, 8)
ei((0, .0755, .052), (.0135, .0038, .015), "Gummi_Orange", 28, 12, lambda x, y, z: (x, y + .7 * max(0, z) ** 2, z)); ei((0, .0705, .049), (.0105, .0030, .011), "Gummi_Orange", 24, 10)
prop("Quietscheente")
export(OUT)
