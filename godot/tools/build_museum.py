# „Betriebsausflug“: Museum für Reinigung und Hygiene → assets/env/museum.glb. Vorderseite +z, Boden y = 0.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
HIER = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HIER, "build_tiere.py")).read(); exec(src[src.index("def koerper"):src.index("def pferd")], globals())
j2 = open(os.path.join(HIER, "build_jahr2.py")).read(); exec(j2[j2.index("def ring"):j2.index("# ================= Auto")], globals())
HD = "Holz"
ge = open(os.path.join(HIER, "build_gericht.py")).read(); exec(ge[ge.index("def glatt"):ge.index("# ---- Richterbank")], globals())
OUT = os.path.join(HIER, "..", "assets", "env", "museum.glb")
B = lambda x, y, z, w, h, d, m, b=0.010, ry=0.0: box("b", (x, y, z), (w, h, d), m, b, ry)
random.seed(1992); R = random.uniform; pi = math.pi; C = math.cos; S = math.sin
T = lambda P, r, m, k=8, zu=False: tube("t", P, r, m, k, zu)
KR = lambda n, r, y=0.0, z=0.0, ax="z": [((C(2 * pi * i / n) * r, y + S(2 * pi * i / n) * r, z) if ax == "z" else (z, y + S(2 * pi * i / n) * r, C(2 * pi * i / n) * r)) for i in range(n)]
FL = lambda n, r, y, x=0.0, z=0.0: [(x + C(2 * pi * i / n) * r, y, z + S(2 * pi * i / n) * r) for i in range(n)]      # liegender Ring

# ---- Staubsauger „Sturmvogel“ (1956): liegender Schlitten, Rumpf entlang z, Nase +z; Schlauchanschluss vorn
S_ = [ring(z, w, y0, y1, 2.6, 40) for z, w, y0, y1 in [(-.36, .02, .20, .24), (-.35, .085, .12, .31), (-.31, .125, .085, .345), (-.18, .145, .075, .365), (.04, .145, .075, .365), (.20, .135, .08, .35), (.30, .105, .10, .32), (.345, .06, .14, .28), (.355, .02, .20, .22)]]
loft(S_, "Lack_Mint", 50)
for z, w, y0, y1 in [(-.20, .150, .072, .371), (.17, .144, .073, .360)]: T(ring(z, w, y0, y1, 2.6, 40), .008, "Chrom", 8, True)
for s in (-1, 1):
    T([(s * .10, .03, -.33), (s * .10, .022, 0), (s * .10, .03, .30), (s * .10, .075, .36)], .016, "Chrom", 10)
    for z in (-.24, .20): T([(s * .10, .03, z), (s * .085, .12, z)], .010, "Chrom", 8)
    for i in range(5): B(s * .1425, .185 + i * .022, -.02, .008, .009, .24, "Gummi", .003)
T(glatt([(0, .365, -.20), (0, .43, -.17), (0, .45, -.03), (0, .43, .11), (0, .362, .14)]), .014, "Gummi", 10)
cylx("n", (0, .205, .37), .048, .07, "Chrom", "z", 28, .006); cylx("n", (0, .205, .405), .040, .03, "Gummi", "z", 28, .004)
cylx("n", (0, .215, -.365), .055, .03, "Gummi", "z", 24, .006); B(.055, .352, .20, .035, .030, .05, "Lack_Kirsche", .008)
B(0, .245, .335, .07, .022, .012, "Chrom", .004)
prop("Sturmvogel")
# Saugrohr mit Düse: Griff im Ursprung, Rohr nach -y/+z, Bürstenfuß unten
T(glatt([(0, .16, -.22), (0, .10, -.10), (0, 0, 0)]), .021, "Gummi", 12); T([(0, 0, 0), (0, -.62, .44)], .017, "Chrom", 14); T([(0, -.02, .014), (0, -.10, .071)], .023, "Gummi", 12)
T([(0, -.60, .426), (0, -.72, .51)], .022, "Gummi", 12); B(0, -.755, .545, .30, .045, .10, "Gummi", .016); B(0, -.752, .598, .31, .022, .014, "Chrom", .004); B(0, -.780, .545, .28, .018, .06, "Borste", .004)
prop("Saugrohr")

# ---- „Puffing Billy“ (1901): Pferdewagen-Staubsauger mit Benzinmotor, der erste seiner Art
for x in (-.86, .86):
    for z in (-.46, .46):
        r = .34 if x < 0 else .27
        T(KR(36, r, r, z, "z") and [(x + C(a) * r, r + S(a) * r, z) for a in [2 * pi * i / 36 for i in range(36)]], .022, "Eisen", 8, True); cylx("n", (x, r, z), .052, .09, "Messing", "z", 20, .006)
        for i in range(10): a = 2 * pi * i / 10; T([(x, r, z), (x + C(a) * r, r + S(a) * r, z)], .013, "Lack_Kirsche", 6)
for x, r in ((-.86, .34), (.86, .27)): T([(x, r, -.46), (x, r, .46)], .022, "Eisen", 10); B(x, (r + .52) / 2, 0, .09, .52 - r, .30, "Lack_Kirsche", .012)
B(0, .55, 0, 2.05, .09, .72, "Lack_Kirsche", .016); [B(0, .55, s * .364, 1.98, .025, .012, "Messing", .004) for s in (-1, 1)]
cylx("k", (-.42, .98, 0), .30, .78, "Lack_Kirsche", "x", 40, .016); [T(KR(40, .305, .98, x, "x"), .012, "Messing", 8, True) for x in (-.74, -.42, -.10)]
cylx("k", (-.83, .98, 0), .10, .06, "Messing", "x", 28, .008); [B(-.42 + s * .25, .70, 0, .07, .22, .40, "Eisen", .012) for s in (-1, 1)]
B(.44, .84, 0, .48, .48, .42, "Eisen", .020); [B(.44, .70 + i * .055, 0, .53, .016, .47, "Eisen", .004) for i in range(6)]
cylx("k", (.44, 1.00, .30), .20, .05, "Eisen", "z", 36, .008); T([(.44 + C(a) * .17, 1.0 + S(a) * .17, .34) for a in [2 * pi * i / 30 for i in range(30)]], .012, "Messing", 6, True); [T([(.44, 1.0, .34), (.44 + C(a) * .17, 1.0 + S(a) * .17, .34)], .010, "Messing", 6) for a in [2 * pi * i / 5 for i in range(5)]]
T(glatt([(-.10, 1.05, 0), (.08, 1.10, 0), (.20, 1.02, 0)]), .045, "Messing", 14); T(glatt([(.60, 1.06, -.08), (.66, 1.30, -.08), (.66, 1.62, -.08)]), .040, "Messing", 14); lathe("t", (.66, 1.58, -.08), [(.04, 0), (.085, .10), (.08, .11), (.03, .02)], "Messing", 24)
for k in range(3): T([(-1.12 + C(a) * .20, .76 + S(a) * .20, -.09 + k * .085 + a * .0133) for a in [2 * pi * i / 26 for i in range(27)]], .038, "Schlauch", 10)
T(glatt([(-.86, .98, 0), (-1.02, 1.02, .02), (-1.12, .96, .04)]), .038, "Schlauch", 10); T(glatt([(-1.32, .76, .17), (-1.36, .45, .24), (-1.24, .12, .34), (-1.05, .045, .44)]), .038, "Schlauch", 10)
B(0, .80, .372, 1.0, .20, .015, "Lack_Creme", .004) if False else None
T([(1.02, .55, -.16), (1.62, .20, -.10)], .026, "Lack_Kirsche", 10); T([(1.02, .55, .16), (1.62, .20, .10)], .026, "Lack_Kirsche", 10); T([(1.60, .21, -.22), (1.60, .21, .22)], .022, "Holz_Hell", 10)
prop("Puffing_Billy")

# ---- Waschmaschine mit Bullauge (Frontlader 1978) + Trommel getrennt (Achse z)
def tafelloch(w, h, d, y, r, m):
    o = box("w", (0, h / 2, 0), (w, h, d), m, .018); c = cylx("cut", (0, y, d / 2), r, .60, None, "z", 48); [q.objects.unlink(c) for q in list(c.users_collection)]; CUT.objects.link(c); return subtract(o, [c])
tafelloch(.62, .86, .60, .43, .205, "Lack_Weiss")
T([(C(a) * .225, .43 + S(a) * .225, .305) for a in [2 * pi * i / 44 for i in range(44)]], .024, "Chrom", 10, True); T([(C(a) * .20, .43 + S(a) * .20, .29) for a in [2 * pi * i / 44 for i in range(44)]], .018, "Gummi", 8, True)
lathe_o = lathe("g", (0, 0, 0), [(0, .035), (.08, .032), (.15, .020), (.198, 0)], "Glas_Wagen", 40); rot(lathe_o, x=pi / 2); lathe_o.location = V(0, .43, .298)
B(.262, .43, .325, .05, .10, .025, "Chrom", .008); B(0, .775, .306, .60, .12, .014, "Lack_Grau", .006); [cylx("k", (x, .775, .325), .030, .035, "Chrom", "z", 24, .004) for x in (.14, .23)]; B(-.17, .775, .316, .20, .07, .012, "Lack_Weiss", .006); [B(-.02 + i * .036, .775, .318, .022, .030, .014, "Gummi", .004) for i in range(3)]
[cylx("f", (x, .015, z), .028, .03, "Gummi", "y", 14) for x in (-.24, .24) for z in (-.22, .22)]
prop("Waschmaschine")
bm = bmesh.new(); L = []
for z in (.10, -.22): L.append([bm.verts.new(V(C(2 * pi * i / 48) * .215, S(2 * pi * i / 48) * .215, z)) for i in range(48)])
for i in range(48): bm.faces.new((L[0][i], L[1][i], L[1][(i + 1) % 48], L[0][(i + 1) % 48]))
bm.faces.new(L[1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bmesh.ops.reverse_faces(bm, faces=bm.faces); o = obj("tr", bm, "Chrom_Matt"); smooth_by_angle(o, 40)
for i in range(3): a = 2 * pi * i / 3; o = B(C(a) * .185, S(a) * .185, -.06, .06, .05, .30, "Chrom_Matt", .012); rot(o, z=-a) if False else None
for i in range(4): a = 2 * pi * i / 4 + .4; koerper([[(C(a) * .11, S(a) * .11, -.12, .055), (C(a + .5) * .13, S(a + .5) * .13, -.02, .05), (C(a + .9) * .10, S(a + .9) * .10, .02, .035)]], ["Tuch_Rot", "Tafeltuch", "Tuch_Blau", "Tuch_Gelb"][i], .014, 4, .5, 1, .012)
prop("Waschtrommel")

# ---- Mangel: zwei Holzwalzen im Eisengestell mit Schwungrad
for s in (-1, 1):
    T([(s * .52, 1.42, 0), (s * .52, .55, 0), (s * .54, .03, .30)], .032, "Eisen", 10); T([(s * .52, .55, 0), (s * .54, .03, -.30)], .032, "Eisen", 10); B(s * .54, .02, 0, .08, .04, .76, "Eisen", .01); T(glatt([(s * .52, .30, .16), (s * .52, .42, 0), (s * .52, .30, -.16)]), .016, "Eisen", 8)
    T([(s * .52, 1.42, 0), (s * .52, 1.60, 0)], .016, "Messing", 10); ei(s * .52, 1.62, 0, .035, "Messing", (1, 1, 1), 2)
T([(-.52, 1.44, 0), (.52, 1.44, 0)], .034, "Eisen", 10); T([(-.54, .28, 0), (.54, .28, 0)], .022, "Eisen", 8)
for y in (.98, 1.19): cylx("w", (0, y, 0), .098, .94, "Holz_Hell", "x", 32, .010); T([(-.60, y, 0), (.66, y, 0)], .020, "Eisen", 10)
B(0, .86, .20, .98, .03, .30, "Holz", .008); B(0, .84, -.20, .98, .03, .30, "Holz", .008)
T(KR(40, .30, 1.08, .70, "x"), .022, "Eisen", 8, True); [T([(.70, 1.08, 0), (.70, 1.08 + S(a) * .30, C(a) * .30)], .013, "Eisen", 6) for a in [2 * pi * i / 6 for i in range(6)]]; T([(.70, 1.08 + .26, 0), (.84, 1.34, 0)], .022, "Holz_Hell", 10); T([(.52, 1.08, 0), (.74, 1.08, 0)], .028, "Eisen", 10)
prop("Mangel")

# ---- Zuber mit Waschbrett und Hemd
for i in range(20):
    a = 2 * pi * i / 20; o = B(C(a) * .40, .24, S(a) * .40, .030, .48, .128, "Holz_Fass", .006); rot(o, y=-a)
[T(FL(44, .422, y), .012, "Eisen", 6, True) for y in (.10, .36)]; cyl("w", (0, .02, 0), .39, .03, "Holz", 36); cyl("w", (0, .36, 0), .388, .02, "Seifenlauge", 40)
o = B(0, 0, 0, .34, .74, .030, "Holz_Hell", .008); o.location = V(0, .50, -.10); rot(o, x=-.32); w = [B(0, -.18 + i * .030, .018, .27, .013, .012, "Zink", .004) for i in range(13)]
bpy.context.view_layer.update()
for q in w: q.data.transform(Matrix.Translation(q.location)); q.location = V(0, .50, -.10); rot(q, x=-.32)
random.seed(4); [ei(C(a) * r_, .385 + R(0, .02), S(a) * r_, R(.025, .055), "Schaum", (1, .7, 1), 2) for a, r_ in [(R(0, 6.3), R(.05, .36)) for _ in range(34)]]
prop("Waschzuber")

# ---- Klothron: Mahagoni-Kasten mit Porzellan, Spülkasten hoch an der Wand, Kette; auf rundem Podest
cyl("p", (0, 0, 0), .95, .16, "Lack_Creme", 56, None, .02); T(FL(56, .955, .13), .014, "Messing", 8, True)
B(0, .40, -.10, .86, .46, .66, "Holz_Zug", .02); [fuellung(x, .40, .235, .40, .42, "Holz_Zug") for x in (-.21, .21)]; B(0, .645, -.09, .92, .045, .72, "Holz_Zug", .014)
o = lathe("s", (0, .66, -.06), [(.13, .035), (.20, .045), (.235, .030), (.235, 0), (.13, 0)], "Holz_Dunkel", 44); lathe("s", (0, .52, -.06), [(0, 0), (.09, .01), (.15, .13), (.165, .15), (.14, .15), (.08, .03), (0, .02)], "Porzellan", 40)
o = B(0, 0, 0, .50, .56, .03, "Holz_Dunkel", .03); o.location = V(0, .97, -.40); rot(o, x=-.12)
for s in (-1, 1): B(s * .48, .62, -.10, .07, .92, .09, "Holz_Zug", .014) if False else T(glatt([(s * .42, .67, .16), (s * .46, .92, .18), (s * .46, .95, -.10), (s * .44, .94, -.36)]), .026, "Holz_Zug", 12)
B(0, 1.55, -.46, 1.00, 1.80, .05, "Holz_Zug", .012); B(0, 2.48, -.46, 1.10, .08, .12, "Holz_Zug", .016)
B(0, 2.12, -.30, .56, .34, .26, "Eisen", .03); B(0, 2.30, -.30, .60, .03, .30, "Messing", .008); T([(0, 1.96, -.34), (0, .95, -.42)], .024, "Messing", 12); T([(.27, 2.24, -.24), (.40, 2.24, -.12)], .012, "Messing", 8); kette([(.40, 2.23, -.12), (.40, 1.36, -.12)], .006, .034, "Messing"); lathe("g", (.40, 1.22, -.12), [(0, 0), (.026, .02), (.022, .10), (.012, .14), (0, .145)], "Porzellan", 20)
prop("Klothron")

# ---- Bohnermaschine: Tellerscheiben-Haube mit Motor und langem Bügel (Fahrtrichtung +z)
lathe("h", (0, .02, 0), [(.23, 0), (.25, .02), (.25, .07), (.22, .115), (.13, .15), (.115, .16)], "Lack_Rot", 44); T(FL(44, .252, .065), .012, "Gummi", 8, True); cyl("b", (0, 0, 0), .215, .03, "Borste", 40)
cyl("m", (0, .16, 0), .105, .20, "Chrom", 32, None, .012); lathe("m", (0, .36, 0), [(.105, 0), (.09, .03), (.05, .05), (0, .055)], "Lack_Rot", 32); [T(FL(32, .107, y), .004, "Gummi", 6, True) for y in (.20, .23, .26, .29)]
for s in (-1, 1): T(glatt([(s * .115, .20, 0), (s * .12, .40, -.12), (s * .055, .78, -.36), (s * .04, 1.02, -.52)]), .015, "Chrom", 10); cylx("r", (s * .13, .055, -.24), .052, .035, "Gummi", "x", 24, .006)
T([(-.12, .055, -.24), (.12, .055, -.24)], .010, "Chrom", 8); T([(-.24, 1.03, -.53), (.24, 1.03, -.53)], .017, "Gummi", 12); B(0, 1.02, -.52, .12, .07, .06, "Lack_Rot", .012)
T([(.05, .98, -.48)] + [(.06 + .02 * S(i), .95 - i * .06, -.47 + .03 * i) for i in range(1, 9)], .007, "Gummi", 6)
prop("Bohnermaschine")

# ---- Kugelsauger (1955): schwebt auf Luft, chromglänzende Kugel
lathe("k", (0, .03, 0), [(.12, 0), (.20, .05), (.235, .14), (.24, .17)], "Lack_Creme", 44); lathe("k", (0, .20, 0), [(.24, 0), (.225, .09), (.17, .17), (.08, .215), (0, .225)], "Chrom", 44); T(FL(44, .243, .20), .012, "Gummi", 8, True); T(glatt([(-.10, .39, 0), (-.06, .47, 0), (.06, .47, 0), (.10, .39, 0)]), .013, "Gummi", 10)
T(glatt([(0, .40, .08), (0, .52, .18), (.10, .46, .38), (.30, .20, .46), (.44, .05, .36)]), .028, "Schlauch", 10); T(FL(30, .13, .02), .018, "Gummi", 6, True)
prop("Kugelsauger")

# ---- Podest rund / Podest eckig mit Schildchen, Vitrine
B(0, .09, 0, 1.6, .18, 1.1, "Lack_Creme", .014); B(0, .015, 0, 1.52, .03, 1.02, "Gummi", .004); B(0, .185, 0, 1.56, .012, 1.06, "Linol_Rot", .003)
prop("Podest_Breit")
T([(0, 0, 0), (0, .86, 0)], .014, "Chrom", 12); cyl("f", (0, 0, 0), .13, .02, "Chrom_Matt", 32, None, .006); o = B(0, 0, 0, .34, .24, .014, "Lack_Creme", .004); o.location = V(0, .90, .02); rot(o, x=-.65)
prop("Schildstaender")
B(0, .43, 0, .92, .86, .56, "Holz_Zug", .014); B(0, .05, 0, .86, .10, .50, "Gummi", .004); B(0, .87, 0, .94, .03, .58, "Stoff_Blau", .004)
[B(x, 1.17, z, .02, .60, .02, "Chrom", .003) for x in (-.455, .455) for z in (-.275, .275)]; [B(0, y, z, .92, .02, .02, "Chrom", .003) for y in (.89, 1.47) for z in (-.275, .275)]; [B(x, y, 0, .02, .02, .55, "Chrom", .003) for y in (.89, 1.47) for x in (-.455, .455)]
prop("Vitrine")
B(0, 1.17, .277, .90, .58, .004, "Glas_Wagen", 0); B(0, 1.17, -.277, .90, .58, .004, "Glas_Wagen", 0); [B(x, 1.17, 0, .004, .58, .54, "Glas_Wagen", 0) for x in (-.457, .457)]; B(0, 1.474, 0, .90, .004, .54, "Glas_Wagen", 0)
prop("Vitrine_Glas")

# ---- Händetrockner, Steckdose, Riesenlichtschalter, Heizkörper, Leuchtstofflampe (hängend, Ursprung oben)
B(0, 0, .09, .30, .26, .18, "Lack_Weiss", .045); T(glatt([(0, -.08, .14), (0, -.15, .19), (0, -.17, .25)]), .036, "Chrom", 16); cylx("k", (0, .03, .19), .042, .03, "Chrom", "z", 28, .006); B(0, .095, .182, .16, .03, .006, "Lack_Blau", .002)
prop("Haendetrockner")
B(0, 0, .012, .15, .15, .024, "Lack_Creme", .008); [B(x, y, .024, w, h, .008, "Gummi", .001) for x, y, w, h in ((0, .032, .014, .028), (-.030, -.022, .026, .014), (.030, -.022, .026, .014))]; B(.052, .050, .026, .018, .030, .012, "Lack_Rot", .003)
prop("Steckdose")
B(0, 1.0, 0, .84, 1.24, .08, "Lack_Creme", .03); B(0, 1.0, .045, .30, .54, .03, "Lack_Weiss", .010); [cylx("s", (0, y, .042), .022, .012, "Chrom", "z", 18, .002) for y in (.52, 1.48)]; [T([(x, .4, -.02), (x, .02, -.02)], .022, "Chrom", 10) for x in (-.3, .3)]; B(0, .02, 0, .84, .04, .44, "Chrom_Matt", .008)
prop("Lichtschalter")
o = B(0, 0, .055, .22, .40, .10, "Lack_Weiss", .02); prop("Lichtwippe")
for i in range(12): [cylx("r", (-.44 + i * .08, .16 + .29, z), .026, .58, "Lack_Creme", "y", 14, .012) for z in (-.045, .045)]
for y in (.17, .73): T([(-.47, y, 0), (.47, y, 0)], .032, "Lack_Creme", 12)
[T([(x, 0, 0), (x, .17, 0)], .015, "Lack_Creme", 8) for x in (-.44, .44)]; T([(.47, .17, 0), (.56, .17, 0), (.56, .02, 0)], .013, "Chrom", 8); cyl("v", (.52, .18, 0), .025, .06, "Gummi", 16)
prop("Heizkoerper")
[T([(x, 0, 0), (x, -.40, 0)], .006, "Chrom_Matt", 6) for x in (-.55, .55)]; B(0, -.43, 0, 1.36, .06, .15, "Lack_Weiss", .012); [cylx("r", (0, -.475, z), .017, 1.24, "Neonroehre", "x", 14) for z in (-.040, .040)]; [B(x, -.47, 0, .035, .05, .13, "Lack_Weiss", .006) for x in (-.64, .64)]
prop("Neonlampe")

# ---- Mülltonne (britisch, verzinkt), Mülltonne auf Rollen, Fähnchen, Kasse, Prospektständer
cyl("t", (0, .0, 0), .235, .64, "Zink", 40, .265, .008); [T(FL(40, .24 + .027 * y / .64, y), .009, "Zink", 6, True) for y in (.08, .20, .32, .44, .56)]; lathe("d", (0, .64, 0), [(.285, -.03), (.29, 0), (.20, .055), (0, .085)], "Zink", 40); T(glatt([(-.09, .70, 0), (-.07, .78, 0), (.07, .78, 0), (.09, .70, 0)]), .011, "Zink", 8); [T(glatt([(s * .26, .52, -.06), (s * .32, .47, 0), (s * .26, .52, .06)]), .010, "Zink", 8) for s in (-1, 1)]
prop("Aschentonne")
T([(0, 0, 0), (0, .62, 0)], .009, "Holz_Hell", 10); ei(0, .63, 0, .016, "Messing", (1, 1, 1), 2)
bm = bmesh.new(); G_ = [[bm.verts.new(V(.008 + .30 * i / 12, .60 - .20 * j / 6 * (1 - .92 * i / 12) - .10 * i / 12, .022 * S(i * .75) * i / 12)) for j in range(7)] for i in range(13)]
for a, b in zip(G_, G_[1:]): [bm.faces.new((a[j], a[j + 1], b[j + 1], b[j])) for j in range(6)]
o = obj("fa", bm, "Tuch_Rot"); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = .004; bake(o); smooth_by_angle(o, 60)
prop("Faehnchen")
B(0, .55, 0, 1.9, 1.10, .62, "Laden_Blau", .012); B(0, 1.11, .03, 2.0, .05, .76, "Holz_Tisch", .014); [fuellung(x, .55, .315, .60, .84, "Laden_Blau") for x in (-.62, 0, .62)]
B(.55, 1.24, 0, .42, .20, .40, "Lack_Creme", .025); o = B(.55, 1.38, -.06, .40, .12, .20, "Lack_Creme", .02); [B(.40 + i * .06, 1.352, .10 + j * .045, .040, .016, .034, "Gummi" if (i + j) % 4 else "Lack_Rot", .006) for i in range(6) for j in range(3)]; B(.55, 1.47, -.08, .20, .08, .04, "Lack_Creme", .008); B(.55, 1.47, -.056, .17, .055, .006, "Anzeige", .001); B(.55, 1.17, .215, .38, .055, .02, "Lack_Grau", .004)
prop("Kassentresen")
T([(0, 0, 0), (0, 1.45, 0)], .016, "Chrom", 12); cyl("f", (0, 0, 0), .19, .02, "Chrom_Matt", 32, None, .006)
for j in range(4):
    for s in (-1, 1):
        y = .55 + j * .24; B(s * .13, y, .03, .22, .012, .06, "Chrom_Matt", .003); B(s * .13, y + .05, .06, .22, .10, .005, "Glas_Wagen", 0)
        for q in range(3): o = B(s * .13, y + .10, .012 + q * .012, .20, .19, .005, ["Lack_Blau", "Lack_Rot", "Lack_Mint", "Tuch_Gelb"][(j + (s > 0)) % 4] if q == 2 else "Lack_Weiss", .001)
prop("Prospektstaender")

# ---- Wollmaus: Staubflocke mit Ohren (Geometrie: zottiger Kern); Staubmutter (groß)
def flocke(r, n, keim, m="Fluse", oh=True, dick=.006):
    random.seed(keim); bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=3, radius=r)
    for v in bm.verts: v.co *= 1 + .22 * noise.noise(v.co / r * 1.7 + Vector((keim, 0, 0))); v.co.z = v.co.z * .82 + r * .74; v.co.y *= 1.15
    o = obj("f", bm, m); smooth_by_angle(o, 80)
    for i in range(n):
        d = Vector((R(-1, 1), R(-.55, 1), R(-1, 1))).normalized(); q = Vector((d.x * r, r * .74 + d.y * r * .82, d.z * r * 1.15)); t1 = Vector((R(-1, 1), R(-1, 1), R(-1, 1))).normalized(); l = r * R(.35, .8); T([tuple(q * .92 + d * 0), tuple(q + d * l * .35 + t1 * l * .15), tuple(q + d * l * .55 + t1 * l * .5), tuple(q + d * l * .45 + t1 * l * .95)], [dick * r * 8, dick * r * 7, dick * r * 5, dick * r * 1.5], "Fluse_Hell" if i % 3 == 0 else m, 4)
    if oh:
        for s in (-1, 1): e = ei(s * r * .52, r * 1.62, r * .30, r * .34, m, (1, 1.15, .35), 2); ei(s * r * .33, r * .92, r * 1.10, r * .115, "Auge_Schwarz", (1, 1, 1), 2); ei(s * r * .33 + r * .03, r * .97, r * 1.19, r * .035, "Lack_Weiss", (1, 1, 1), 1)
        T([(0, r * .5, -r * 1.05), (.1 * r, r * .45, -r * 1.7), (-.15 * r, r * .7, -r * 2.2)], [r * .06, r * .05, r * .02], "Fluse_Hell", 5)
flocke(.09, 46, 3); prop("Wollmaus")
flocke(.62, 170, 8, "Fluse", True, .0042); random.seed(5)
for m, p in (("Socke_Rot", (.42, .85, .42)), ("Tuch_Gelb", (-.50, .55, .32)), ("Tuch_Blau", (.10, 1.02, -.35))): koerper([[(p[0], p[1], p[2], .06), (p[0] * 1.15, p[1] + .06, p[2] * 1.15, .055), (p[0] * 1.35, p[1] - .02, p[2] * 1.3, .04)]], m if m != "Socke_Rot" else "Tuch_Rot", .014, 4, .5)
for i in range(7): a = R(0, 6.3); T([(C(a) * .5, .5 + R(-.2, .5), S(a) * .6), (C(a) * .72, .55 + R(-.2, .5), S(a) * .82)], .010, "Holz_Hell", 6)
prop("Staubmutter")

# ---- Einmachglas „Staub 1348“, Staubwedel, Museumsschild (Rahmen), Kabelrolle, Stecker
lathe("g", (0, 0, 0), [(.0, 0), (.055, 0), (.062, .01), (.062, .12), (.048, .14), (.048, .155)], "Glas_Wagen", 28); cyl("g", (0, .155, 0), .052, .02, "Messing", 28, None, .004); lathe("g", (0, .004, 0), [(0, 0), (.055, 0), (.057, .035), (.04, .055), (0, .062)], "Fluse", 24)
prop("Staubglas")
T([(0, 0, 0), (0, .34, 0)], .009, "Holz_Dunkel", 10); random.seed(9)
for i in range(70):
    a = R(0, 6.3); y = R(.33, .60); l = R(.10, .17) * (1 - abs(y - .46) * 1.8); straehne([(0, y, 0), (C(a) * l * .6, y + .05, S(a) * l * .6), (C(a) * l, y + .02, S(a) * l)], .035, .012, ["Bluete_Gelb", "Bluete_Rosa", "Bluete_Hellblau"][i % 3], (-S(a), 0, C(a)))
prop("Staubwedel")
cylx("k", (0, .20, 0), .17, .03, "Gummi", "x", 32); [cylx("k", (s * .085, .20, 0), .19, .015, "Lack_Rot", "x", 36, .004) for s in (-1, 1)]; [T([(-.07 + .14 * i / 80, .20 + S(i * .55) * .125, C(i * .55) * .125) for i in range(81)], .012, "Tuch_Gelb", 6)]; T([(-.13, .0, .14), (-.13, .20, 0), (-.13, .0, -.14)], .012, "Chrom", 8); T([(.13, .0, .14), (.13, .20, 0), (.13, .0, -.14)], .012, "Chrom", 8); T([(-.13, .20, 0), (.13, .20, 0)], .014, "Chrom", 8)
prop("Kabelrolle")
export(OUT)
