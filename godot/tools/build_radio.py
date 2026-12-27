# „Radio Besenkammer“: Piratensender aus Gerümpel → assets/env/radio.glb. Vorderseite +z, Boden/Tisch y = 0.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
HIER = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HIER, "build_tiere.py")).read(); exec(src[src.index("def koerper"):src.index("def pferd")], globals())
HD = "Holz"
ge = open(os.path.join(HIER, "build_gericht.py")).read(); exec(ge[ge.index("def glatt"):ge.index("# ---- Richterbank")], globals())
OUT = os.path.join(HIER, "..", "assets", "env", "radio.glb")
B = lambda x, y, z, w, h, d, m, b=0.010, ry=0.0: box("b", (x, y, z), (w, h, d), m, b, ry)
random.seed(1997); R = random.uniform; pi = math.pi; C = math.cos; S = math.sin
T = lambda P, r, m, k=8, zu=False: tube("t", P, r, m, k, zu)
KR = lambda n, r, x=0.0, y=0.0, z=0.0: [(x + C(2 * pi * i / n) * r, y + S(2 * pi * i / n) * r, z) for i in range(n)]
FL = lambda n, r, y, x=0.0, z=0.0: [(x + C(2 * pi * i / n) * r, y, z + S(2 * pi * i / n) * r) for i in range(n)]
def spirale(x, z, r, y0, y1, n, d, m): T([(x + C(2 * pi * i / 18) * r, y0 + (y1 - y0) * i / (n * 18), z + S(2 * pi * i / 18) * r) for i in range(n * 18 + 1)], d, m, 6)

# ---- Sender: Werkzeugkiste mit Skala, Röhren, Spule, Kurbeldynamo, Kochtopf als Schirm
B(0, .17, 0, .78, .34, .36, "Holz_Kiste", .010); [B(x, .17, 0, .03, .35, .375, "Eisen", .004) for x in (-.375, .375)]
B(0, .185, .186, .70, .27, .014, "Schwarz", .004); B(0, .20, .194, .44, .17, .006, "Messing", .004); B(0, .20, .198, .42, .15, .006, "Uhrblatt", .002)
for i in range(21): x = -.19 + i * .019; B(x, .245 + (.004 if i % 5 == 0 else 0), .2025, .0025, .026 if i % 5 == 0 else .014, .002, "Schwarz", 0)
for x, r in ((-.285, .036), (.285, .036)): cylx("k", (x, .20, .205), r, .035, "Gummi", "z", 28, .005); cylx("k", (x, .20, .225), r * .5, .012, "Messing", "z", 20, .002); T([(x, .20, .230), (x, .20 + r * .85, .226)], .003, "Lack_Weiss", 6)
for x in (-.285, .285): cylx("k", (x, .095, .200), .013, .02, "Messing", "z", 16, .002); T([(x, .095, .205), (x + .006, .118, .232)], .005, "Chrom", 8)
def roehre(x, z, h, r):
    cyl("s", (x, .34, z), r * .92, .035, "Gummi", 24, None, .004); lathe("g", (x, .375, z), [(r * .75, 0), (r, .03), (r, h * .62), (r * .55, h * .92), (0, h)], "Glas_Wagen", 24); cyl("g", (x, .38, z), r * .42, h * .55, "Chrom_Matt", 14); T([(x - r * .3, .385, z), (x - r * .3, .375 + h * .72, z), (x + r * .3, .375 + h * .72, z), (x + r * .3, .385, z)], .0025, "Glut", 5)
roehre(-.27, -.04, .17, .042); roehre(-.15, .03, .21, .048); roehre(-.05, -.07, .15, .038)
cyl("sp", (.13, .34, -.03), .055, .20, "Karton", 28); spirale(.13, -.03, .060, .355, .525, 16, .0042, "Kupfer")
o = B(.30, .385, .0, .16, .09, .16, "Eisen", .012); cylx("d", (.42, .385, 0), .062, .07, "Kupfer_Dunkel", "x", 28, .006); T([(.44, .385, 0), (.50, .385, 0)], .009, "Eisen", 8)
for P in ([(-.27, .56, -.04), (-.20, .64, -.02), (-.15, .59, .03)], [(-.05, .53, -.07), (.03, .60, -.08), (.13, .545, -.03)], [(.13, .36, -.09), (.22, .42, -.12), (.27, .39, -.08)], [(.30, .43, .0), (.10, .66, -.14), (-.27, .50, -.10)]): T(glatt(P), .004, "Tuch_Rot" if P[0][0] < 0 else "Tuch_Gelb", 6)
[T([(x, .345, .13), (x, .355, .14)], .010, "Messing", 8) for x in (-.2, 0, .2)]
prop("Sender")
B(0, .055, 0, .003, .13, .003, "Lack_Kirsche", 0); cylx("z", (0, 0, 0), .008, .006, "Messing", "z", 14, .001); prop("Sender_Zeiger")
T([(0, 0, 0), (0, .10, 0)], .008, "Eisen", 8); T([(0, .10, 0), (.07, .10, 0)], .011, "Holz_Hell", 10); prop("Sender_Kurbel")

# ---- Mikrofon: Teesieb am Besenstiel, mit Schwamm als Popschutz
cyl("f", (0, 0, 0), .085, .022, "Eisen", 32, None, .005); T(glatt([(0, .02, 0), (0, .16, 0), (0, .26, .02), (0, .30, .06)]), .011, "Holz_Hell", 12)
for i in range(7): a = pi * i / 7; T([(C(a) * .050 * C(t), .325 + S(t) * .050, .095 + S(a) * .050 * C(t)) for t in [2 * pi * j / 26 for j in range(26)]], .0022, "Chrom", 5, True)
for y in (-.030, 0, .030): r = math.sqrt(.05 ** 2 - y * y); T(FL(26, r, .325 + y, 0, .095), .0024, "Chrom", 5, True)
ei(0, .325, .095, .042, "Ware_Gelb", (1, 1, 1), 2); T(FL(28, .053, .325, 0, .095), .005, "Messing", 6, True); T(glatt([(0, .02, -.07), (-.05, .012, -.16), (-.18, .010, -.18), (-.30, .012, -.12)]), .006, "Gummi", 6)
prop("Mikro")
# ---- Rotlicht „AUF SENDUNG“: Marmeladenglas
B(0, .02, 0, .15, .04, .12, "Holz_Dunkel", .008); lathe("g", (0, .04, 0), [(.0, 0), (.045, 0), (.050, .01), (.050, .10), (.038, .115), (.038, .128)], "Glas_Rot", 28); cyl("d", (0, .168, 0), .042, .016, "Messing", 28, None, .003); cyl("k", (0, .05, 0), .016, .05, "Wachs", 16)
prop("Rotlicht")
# ---- Dampfradio, wie es in den Küchen des Landes steht
S_ = [(-.26, 0), (.26, 0), (.26, .22), (.20, .33), (.10, .385), (0, .40), (-.10, .385), (-.20, .33), (-.26, .22)]
prism("r", (0, .012, 0), "z", S_, .20, "Holz_Lack"); prism("r", (0, .040, .095), "z", [(x * .60, y * .60 + .09) for x, y in S_], .022, "Tweed"); [B(x, .23, .112, .012, .26, .010, "Holz_Dunkel", .003) for x in (-.07, 0, .07)]
B(0, .075, .102, .34, .045, .008, "Lampe_Warm", .002); [cylx("k", (x, .075, .115), .024, .026, "Holz_Dunkel", "z", 22, .004) for x in (-.215, .215)]; B(0, .006, 0, .54, .012, .22, "Holz_Dunkel", .004)
prop("Dampfradio")
# ---- Haken mit Porzellanisolator (Antenne aus Wäscheleine), Wäscheklammer
B(0, 0, .010, .06, .16, .020, "Eisen", .004); T(glatt([(0, .0, .02), (0, .01, .09), (0, .06, .115), (0, .08, .10)]), .008, "Eisen", 8); lathe("i", (0, .055, .105), [(.010, 0), (.030, .004), (.030, .022), (.018, .030), (.030, .038), (.030, .056), (.010, .060)], "Porzellan", 24)
prop("Isolator")
for s in (-1, 1): o = B(s * .006, 0, 0, .007, .075, .010, "Holz_Hell", .002)
T(KR(12, .007, 0, .012), .0014, "Chrom", 5, True); prop("Klammer")
# ---- Durchsageblatt: Klemmbrett-Bogen; Sendeplan mit Reißzwecken
o = B(0, 0, 0, .40, .54, .012, "Kork", .004); random.seed(3)
for x, y, w, h, m, a in ((-.08, .13, .17, .20, "Papier", .06), (.10, .14, .13, .16, "Pergament", -.08), (.06, -.12, .20, .22, "Papier", -.04), (-.12, -.13, .12, .15, "Papier_Lila", .10)): q = B(0, 0, 0, w, h, .002, m, 0); rot(q, z=a); q.location = V(x, y, .008); ei(x, y + h * .44, .012, .007, "Lack_Kirsche", (1, 1, .7), 1)
prop("Sendeplan")
export(OUT)
