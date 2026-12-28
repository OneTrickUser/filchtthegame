# Bibliothek: Ausleihtheke mit Karteischubladen, Karteikasten, Tischklingel, Stempel, Bücherwagen, Teekanne, liegende Einzelbücher und das Flatterbuch
# → assets/env/biblio.glb. Front +z, Boden y = 0.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
D = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(D, "..", "assets", "env", "biblio.glb")
random.seed(1894); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos
B = lambda x, y, z, w, h, d, m, b=0.006, r=0.0: box("b", (x, y, z), (w, h, d), m, b, r)
T = lambda P, r, m, k=10, zu=False: tube("t", P, r, m, k, zu)
L = lambda c, p, m, s=28: lathe("l", c, p, m, s)
HO, HD_, ME = "Holz_Tisch", "Holz_Dunkel", "Messing"

# ================= Theke 2,30 × 0,76 m: vorn Kassetten, erhöhte Blende, hinten offen mit Karteischubladen =================
W, DT, H = 2.30, 0.76, 0.96
for x, w in ((0, W),): B(x, H - .022, .02, w + .06, .044, DT + .06, HO, .010); B(x, H - .060, .02, w, .034, DT, HD_, .008)
B(0, .05, .02, W + .02, .10, DT - .02, HD_, .012); B(0, H / 2, DT / 2 - .02, W - .04, H - .16, .030, HO, .004)
for s in (-1, 1): B(s * (W / 2 - .02), H / 2, .0, .04, H - .14, DT - .06, HO, .006)
for i in range(5):                                             # Pilaster und Kassetten vorn
    x = -W / 2 + .05 + i * (W - .10) / 4; B(x, H / 2, DT / 2 + .004, .085, H - .16, .034, HO, .008); B(x, .16, DT / 2 + .010, .100, .10, .040, HD_, .008); B(x, H - .125, DT / 2 + .010, .100, .05, .040, HD_, .008)
    for k in (-.018, 0, .018): B(x + k, H / 2, DT / 2 + .022, .007, H - .34, .008, HD_, .003)
for i in range(4):
    x = -W / 2 + .05 + (i + .5) * (W - .10) / 4; w = (W - .10) / 4 - .13; h = H - .34
    for y in (-1, 1): B(x, H / 2 + y * h / 2, DT / 2 + .004, w + .02, .022, .022, HD_, .007)
    for q in (-1, 1): B(x + q * w / 2, H / 2, DT / 2 + .004, .022, h, .022, HD_, .007)
    B(x, H / 2, DT / 2 - .002, w - .10, h - .10, .016, HO, .014)
B(0, H + .10, DT / 2 - .02, W + .02, .20, .035, HO, .008); B(0, H + .212, DT / 2 - .04, W + .06, .028, .13, HD_, .010)     # Blende zum Aufstützen (und zum Drüberschauen)
for r in range(3):                                             # Karteischubladen hinten
    for c in range(6):
        x = -W / 2 + .24 + c * .175; y = .80 - r * .15; B(x, y, -DT / 2 + .06, .160, .130, .030, HO, .006); B(x, y + .022, -DT / 2 + .040, .075, .036, .008, ME, .003); B(x, y + .022, -DT / 2 + .0355, .060, .024, .004, "Papier", 0)
        L((x, y - .032, -DT / 2 + .036), [(0, 0), (.011, .002), (.012, .010), (0, .016)], ME, 12)
B(-W / 2 + .24 + 2.5 * .175, .44, -DT / 2 + .07, 1.10, .04, .05, HD_, .004); B(-W / 2 + .62, .24, 0, 1.10, .36, DT - .14, HD_, .004)
prop("Bibliothekstheke")

# ================= Karteikasten mit Karten =================
B(0, .010, 0, .20, .020, .34, HO, .004)
for s in (-1, 1): B(s * .096, .06, 0, .012, .11, .34, HO, .004); B(0, .05 + .012 * (s > 0), s * .164, .20, .09 + .02 * (s < 0), .012, HO, .004)
for i in range(34):
    z = -.145 + i * .0085; o = B(0, .075 + R(-.004, .004), z, .172, .118, .0012, "Papier", 0); rot(o, x=0) if False else None
    if i % 7 == 3: B(R(-.06, .06), .143, z, .040, .020, .0014, ("Leder_Gruen", "Leder_Violett", "Wachs_Rot")[i % 3], 0)
prop("Karteikasten")

# ================= Tischklingel, Stempel mit Kissen =================
L((0, 0, 0), [(0, 0), (.052, 0), (.054, .008), (.046, .014), (.012, .016), (.010, .030), (0, .030)], HD_, 32); L((0, .022, 0), [(.046, 0), (.047, .003), (.043, .022), (.030, .036), (.010, .042), (0, .0425)], ME, 36); L((0, .062, 0), [(.004, 0), (.004, .008), (.010, .010), (.010, .015), (0, .018)], ME, 16)
prop("Tischklingel")
L((0, 0, 0), [(0, 0), (.019, 0), (.020, .012), (.010, .020), (.007, .040), (.012, .056), (.016, .070), (.011, .084), (0, .088)], HD_, 24); B(.0, .004, 0, .044, .008, .030, "Eisen", .002); B(.09, .008, 0, .09, .016, .065, "Eisen", .005); B(.09, .017, 0, .078, .004, .052, "Leder_Violett", .001)
prop("Leihstempel")

# ================= Bücherwagen: zwei Böden, vier Rollen, halb voll =================
for y in (.24, .66): B(0, y, 0, .82, .028, .40, HO, .006); [B(0, y + .05, s * .196, .82, .075, .012, HO, .004) for s in (-1, 1)]
for sx in (-1, 1):
    B(sx * .405, .56, 0, .030, .92, .40, HO, .008); T([(sx * .43, .96, -.13), (sx * .47, .985, -.13), (sx * .47, .985, .13), (sx * .43, .96, .13)], .010, ME, 10)
    for sz in (-1, 1): cylx("r", (sx * .36, .055, sz * .15), .055, .024, "Eisen", "z", 20, .004); B(sx * .36, .13, sz * .15, .022, .14, .034, "Eisen", .003)
def stehend(x, y, z, w, h, d, m, neig=0.0):                     # Buch steht, Rücken +z
    o = [B(0, h / 2, 0, w, h, d, m, .004), B(0, h / 2, -.006, w * .72, h - .018, d + .002, "Papier", 0)] + [B(0, h * q, d / 2 + .001, w * 1.02, .006, .004, ME, 0) for q in (.16, .82)]
    for q in o:
        q.data.transform(__import__("mathutils").Matrix.Translation(V(x, y, z)) @ __import__("mathutils").Matrix.Rotation(-neig, 4, V(0, 0, 1)))
FA = ["Leder", "Leder_Gruen", "Leder_Violett", "Leder_Blau", "Leder_Rot"]
for y, n in ((.254, 13), (.674, 9)):
    x = -.375
    for i in range(n):
        w = R(.026, .052); stehend(x + w / 2, y, 0, w, R(.21, .29), R(.17, .21), random.choice(FA)); x += w + .002
    stehend(x + .055, y, 0, .034, .25, .19, random.choice(FA), -.30)
prop("Buecherwagen")

# ================= Teekanne (Steingut, Rosenrand) mit Haube daneben =================
L((0, 0, 0), [(0, 0), (.045, 0), (.052, .008), (.082, .040), (.090, .075), (.078, .112), (.050, .132), (.046, .138)], "Porzellan", 40); L((0, .134, 0), [(.050, 0), (.046, .010), (.022, .022), (.007, .026), (.012, .036), (.010, .046), (0, .050)], "Porzellan", 32)
T([(.080, .055, 0), (.120, .070, 0), (.140, .105, 0), (.158, .128, 0)], .013, "Porzellan", 14); T([(-.076, .110, 0), (-.125, .118, 0), (-.140, .080, 0), (-.118, .045, 0), (-.082, .042, 0)], .008, "Porzellan", 12); L((0, .118, 0), [(.0735, 0), (.0745, .004), (.0705, .008)], ME, 40)
prop("Teekanne")

# ================= liegende Einzelbücher (Rücken −x), 0,21 × 0,30 =================
def liegend(m, h, name, extra=None):
    w, d = .21, .30
    B(0, .004, 0, w, .008, d, m, .003); B(0, h - .004, 0, w, .008, d, m, .003); B(.004, h / 2, 0, w - .016, h - .014, d - .014, "Papier", 0); B(-w / 2 + .003, h / 2, 0, .012, h, d, m, .005)
    for q in (-.34, 0, .34): B(-w / 2 - .003, h / 2, q * d, .007, h * 1.01, .012, ME, .002)
    for sx in (-1, 1):
        for sz in (-1, 1): B(sx * (w / 2 - .016), h + .001, sz * (d / 2 - .016), .030, .003, .030, ME, .001, pi / 4 if False else 0)
    if extra: extra(h)
    prop(name)
def drache(h): T([(.050 * C(a) * (1 - a / 9), h + .003, .062 * S(a) * (1 - a / 9)) for a in [i * pi / 9 for i in range(26)]], .0045, ME, 8)
def geist(h): L((0, h, 0), [(.052, 0), (.052, .003), (.040, .003), (.040, 0)], "Silber", 32); [B(q * .016, h + .002, -.01, .010, .003, .018, "Silber", .001) for q in (-1, 1)]
def brot(h):                                                    # Goyles Lesezeichen: ein halbes Schinkenbrot
    B(.085, h * .55, .03, .11, .012, .10, "Brot", .004); B(.090, h * .55 + .009, .03, .10, .006, .09, "Schinken", .002)
def muster(h):
    for i in range(7): T([(-.06 + .02 * i, h + .002, -.05), (-.05 + .02 * i, h + .002, -.02), (-.06 + .02 * i, h + .002, .01), (-.05 + .02 * i, h + .002, .04)], .0025, ME, 6)
def stern(h): L((0, h, 0), [(.045, 0), (.045, .002), (0, .002)], ME, 5); L((0, h + .002, 0), [(.020, 0), (.020, .002), (0, .002)], "Wachs_Rot", 24)
liegend("Leder_Rot", .062, "Leihbuch_Drache", drache); liegend("Leder_Violett", .046, "Leihbuch_Geister", geist); liegend("Leder_Gruen", .075, "Leihbuch_Rezepte", brot); liegend("Leder_Blau", .040, "Leihbuch_Strick", muster); liegend("Leder", .030, "Leihbuch_Spaet", stern)

# ================= Flatterbuch: zwei Hälften mit gewölbtem Seitenblock, Drehachse = Buchrücken (z), Rücken bei x = 0 =================
for s, name in ((1, "Flatterbuch_R"), (-1, "Flatterbuch_L")):
    B(s * .112, .004, 0, .215, .008, .31, "Leder_Blau", .003)
    bm = bmesh.new(); n = 14; A = []
    for i in range(n + 1):
        u = i / n; y = .010 + .042 * S(min(1., u * 1.3 + .10) * pi) * (1 - .4 * u); A.append([bm.verts.new(V(s * .205 * u, y, zz)) for zz in (-.145, .145)] + [bm.verts.new(V(s * .205 * u, .007, zz)) for zz in (.145, -.145)])
    for i in range(n):
        for k in range(4): bm.faces.new((A[i][k], A[i + 1][k], A[i + 1][(k + 1) % 4], A[i][(k + 1) % 4]))
    bm.faces.new(A[0]); bm.faces.new(A[-1][::-1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); smooth_by_angle(obj("s", bm, "Papier"), 40)
    for k in range(9): B(s * .115, .010 + .042 * S(min(1., .56 * 1.3 + .1) * pi) * (1 - .4 * .56) + .002, -.11 + k * .026, .12 - .03 * (k == 8), .001, .005, "Tinte", 0)
    for sz in (-1, 1): B(s * .204, .004, sz * .140, .032, .011, .032, ME, .002)
    prop(name)
export(OUT)
