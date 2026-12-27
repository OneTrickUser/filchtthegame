# Astronomieturm: Turm (Ursprung = Mitte der Plattform, Schaft geht nach unten), Fernrohr, Armillarsphäre, Kartentisch … → assets/env/turm.glb
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "turm.glb")
random.seed(66); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos
W_, T_, D_ = "Schloss_Wand", "Schloss_Trim", "Schloss_Dach"
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
def ringk(n, r, y, w, h, d, m, bev=.02, a0=0.0):      # n Quader im Kreis
    for i in range(n): a = a0 + i / n * 2 * pi; o = B(0, 0, 0, w, h, d, m, bev); rot(o, y=a); o.location = V(r * S(a), y, r * C(a))
# ---- Plattform mit Schaft
lathe("sc", (0, 0, 0), [(5.6, -72), (5.3, -60), (4.9, -58), (4.85, -40.6), (5.15, -40.4), (5.15, -40.0), (4.8, -39.8), (4.7, -20.6), (5.0, -20.4), (5.0, -20.0), (4.65, -19.8), (4.6, -4.2), (4.85, -4.0), (4.85, -3.7), (4.65, -3.5), (5.0, -2.6), (6.0, -1.5), (6.65, -1.1), (6.95, -1.0), (7.0, -.8), (6.95, -.55), (6.8, -.45), (6.8, -.03), (0, -.03)], W_, 64)
ringk(28, 6.05, -1.85, .42, 1.15, 1.0, T_, .04)
lathe("fl", (0, 0, 0), [(0, .012), (6.3, .012), (6.3, -.05)], "Turmboden", 64)
lathe("br", (0, 0, 0), [(6.22, 0), (6.22, .78), (6.80, .78), (6.80, -.1), (6.22, -.1), (6.22, 0)], W_, 64); lathe("de", (0, 0, 0), [(6.14, .76), (6.12, .80), (6.12, .88), (6.16, .91), (6.88, .91), (6.92, .88), (6.92, .80), (6.88, .76), (6.14, .76)], T_, 64)
N = 18
for i in range(N):
    a = (i + .5) / N * 2 * pi; o = B(0, 0, 0, 1.22, .92, .52, W_, .035); rot(o, y=a); o.location = V(6.50 * S(a), 1.36, 6.50 * C(a)); o = B(0, 0, 0, 1.36, .13, .70, T_, .03); rot(o, y=a); o.location = V(6.50 * S(a), 1.88, 6.50 * C(a))
for i in range(6): a = (i + .5) / 6 * 2 * pi; o = B(0, 0, 0, .8, 2.6, .12, "Bleiglas", .0); rot(o, y=a); o.location = V(4.62 * S(a), -10, 4.62 * C(a)); o = B(0, 0, 0, 1.1, 2.9, .10, T_, .03); rot(o, y=a); o.location = V(4.60 * S(a), -10, 4.60 * C(a))
prop("Astro_Turm")
# ---- Treppenkopf: Häuschen über der Wendeltreppe (Tür nach +z)
B(0, 1.45, 0, 2.5, 2.9, 1.7, W_, .02); B(0, .12, 0, 2.66, .24, 1.86, T_, .03); B(0, 2.96, 0, 2.86, .22, 2.06, T_, .04)
for x in (-1, 1): [B(x * 1.22, y, z * .82, .30, .34, .30, T_, .03) for y in (.55, 1.25, 1.95, 2.65) for z in (-1, 1)]
bm = bmesh.new(); P = [bm.verts.new(V(*p)) for p in ((-1.62, 3.05, 1.22), (1.62, 3.05, 1.22), (1.62, 3.05, -1.22), (-1.62, 3.05, -1.22))]; q = [bm.verts.new(V(*p)) for p in ((-.42, 4.85, 0), (.42, 4.85, 0))]
bm.faces.new((P[0], P[1], q[1], q[0])); bm.faces.new((P[2], P[3], q[0], q[1])); bm.faces.new((P[1], P[2], q[1])); bm.faces.new((P[3], P[0], q[0])); bm.faces.new(P); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); obj("da", bm, D_)
tube("fi", [(-.46, 4.87, 0), (.46, 4.87, 0)], .07, T_, 10); lathe("st", (0, 4.85, 0), [(.05, 0), (.035, .1), (.03, 1.0), (.05, 1.05), (0, 1.1)], "Eisen", 12)
prop("Astro_Treppenkopf")
# ---- Wetterfahne: Katze statt Hahn (dreht sich um y)
prism("wf", (.0, .08, 0), "z", [(-.34, .0), (.22, .0), (.24, .10), (.20, .22), (.25, .26), (.27, .36), (.23, .33), (.19, .33), (.15, .36), (.14, .26), (.05, .19), (-.16, .19), (-.24, .22), (-.32, .34), (-.42, .38), (-.43, .33), (-.34, .28), (-.30, .16), (-.30, .08), (-.34, .05)], .022, "Eisen"); tube("ar", [(-.55, .04, 0), (.60, .04, 0)], .014, "Eisen", 8); prism("sp", (.62, .04, 0), "z", [(-.04, -.06), (.10, 0), (-.04, .06)], .02, "Eisen"); lathe("nb", (0, -.04, 0), [(0, 0), (.035, .02), (.035, .10), (0, .12)], "Messing", 12); prop("Astro_Fahne")
# ---- Fernrohr: Säule mit Teilkreis und Gabel, Rohr (Ursprung = Drehpunkt, Okular nach −z)
for i in range(3): a = i / 3 * 2 * pi; tube("fu", [(0, .42, 0), (.45 * S(a), .30, .45 * C(a)), (.82 * S(a), .06, .82 * C(a))], [.10, .085, .065], "Holz_Lack", 12); lathe("kr", (.82 * S(a), 0, .82 * C(a)), [(0, 0), (.09, 0), (.095, .03), (.06, .075), (0, .08)], "Messing", 16)
lathe("sa", (0, 0, 0), [(.0, .30), (.13, .30), (.17, .36), (.17, .44), (.12, .50), (.085, .66), (.080, 1.40), (.105, 1.50), (.15, 1.54), (.15, 1.60), (.09, 1.64), (0, 1.64)], "Holz_Lack", 32); [lathe("ri", (0, y, 0), [(r, 0), (r + .012, .01), (r + .012, .05), (r, .06)], "Messing", 32) for y, r in ((.66, .084), (1.36, .080), (1.54, .150))]
prop("Fernrohr_Fuss")
lathe("te", (0, 0, 0), [(0, 0), (.30, 0), (.31, .012), (.31, .028), (.30, .04), (.05, .04), (0, .04)], "Messing", 56); [(lambda a: B(.285 * S(a), .044, .285 * C(a), .006, .004, .03, "Eisen", 0).__setattr__("name", "sk"))(i / 36 * 2 * pi) for i in range(0)]
for s in (-1, 1): tube("ga", [(s * .06, .03, 0), (s * .19, .10, 0), (s * .235, .26, 0), (s * .235, .60, 0)], [.045, .040, .034, .034], "Messing", 14); cylx("la", (s * .235, .60, 0), .072, .062, "Messing", "x", 28, .008); cylx("kn", (s * .295, .60, 0), .050, .05, "Eisen", "x", 20, .008); [cylx("gr", (s * .325, .60 + .034 * C(a), .034 * S(a)), .007, .02, "Messing", "x", 8) for a in [i / 6 * 2 * pi for i in range(6)]]
prop("Fernrohr_Gabel")
R2 = lambda z, prf, m, seg=40: [lathe("ro", (0, 0, 0), prf, m, seg)]
o = lathe("ro", (0, 0, 0), [(0, -1.02), (.105, -1.02), (.115, -1.0), (.115, -.94), (.105, -.92), (.105, .60), (.125, .62), (.125, .70), (.135, .72), (.135, 1.86), (.155, 1.88), (.162, 1.96), (.162, 2.10), (.150, 2.12), (.142, 2.12), (.142, 1.98), (0, 1.98)], "Fernrohr_Lack", 48); rot(o, x=-pi / 2)
for z, r in ((-1.0, .117), (-.55, .107), (-.05, .108), (.05, .108), (.64, .127), (1.2, .137), (1.87, .157), (2.10, .164)):
    o = lathe("rg", (0, z - .022, 0), [(r - .004, 0), (r + .010, .006), (r + .010, .038), (r - .004, .044)], "Messing", 48); rot(o, x=-pi / 2); o.location = V(0, 0, 0)
o = lathe("li", (0, 0, 0), [(0, 1.99), (.142, 1.985)], "Glas_Fern", 40); rot(o, x=-pi / 2)
o = lathe("ok", (0, 0, 0), [(.0, -1.42), (.030, -1.42), (.048, -1.41), (.050, -1.36), (.036, -1.33), (.034, -1.22), (.055, -1.21), (.058, -1.16), (.055, -1.12), (.072, -1.10), (.074, -1.0), (0, -1.0)], "Messing", 36); rot(o, x=-pi / 2); o = lathe("og", (0, 0, 0), [(0, -1.424), (.022, -1.424)], "Schach_Dunkel", 20); rot(o, x=-pi / 2)
cylx("wa", (0, 0, 0), .040, .47, "Messing", "x", 20); [cylx("fk", (s * .095, -.03, -1.06), .026, .03, "Messing", "x", 18, .006) for s in (-1, 1)]; cylx("fa", (0, -.03, -1.06), .008, .20, "Messing", "x", 10)
tube("su", [(0, .175, -.75), (0, .175, .05)], .022, "Messing", 14); tube("su", [(0, .175, -.78), (0, .175, -.74)], .030, "Messing", 14); [tube("sh", [(0, .10, z), (0, .175, z)], .012, "Messing", 8) for z in (-.62, -.08)]      # Sucherrohr
prop("Fernrohr_Rohr")
# ---- Armillarsphäre
lathe("so", (0, 0, 0), [(0, 0), (.30, 0), (.31, .03), (.31, .09), (.26, .12), (.24, .17), (.13, .24), (.085, .34), (.075, .70), (.10, .76), (.16, .80), (.16, .84), (.05, .88), (0, .88)], "Holz_Lack", 40)
def band(r, w, d, m, ax=(0, 0, 0), seg=72):
    o = lathe("ba", (0, 0, 0), [(r, -w / 2), (r + d, -w / 2), (r + d, w / 2), (r, w / 2), (r, -w / 2)], m, seg); rot(o, *ax); return o
tube("st", [(0, .86, 0), (0, .98, 0)], .024, "Messing", 12); [tube("tr", [(0, .95, 0), (.30 * S(a), 1.02, .30 * C(a)), (.50 * S(a), 1.22, .50 * C(a)), (.545 * S(a), 1.50, .545 * C(a))], .013, "Messing", 10) for a in (0, pi / 2, pi, 3 * pi / 2)]
o = band(.530, .06, .012, "Messing"); o.location = V(0, 1.50, 0); prop("Armillar_Fuss")
band(.500, .032, .009, "Messing", (pi / 2, 0, 0)); band(.500, .032, .009, "Messing", (0, 0, pi / 2)); prop("Armillar_Ring1")
band(.470, .020, .008, "Messing"); [(lambda o, y: setattr(o, "location", V(0, y, 0)))(band(r, .016, .007, "Messing"), y) for r, y in ((.431, .19), (.431, -.19), (.187, .432), (.187, -.432))]; band(.470, .05, .006, "Schach_Gold", (.41, 0, 0)); tube("ac", [(0, -.52, 0), (0, .52, 0)], .007, "Eisen", 8); prop("Armillar_Ring2")
lathe("er", (0, -.075, 0), [(0, 0)] + [(.075 * S(t), .075 - .075 * C(t)) for t in [i / 14 * pi for i in range(1, 14)]] + [(0, .15)], "Globus", 32); [lathe("pl", (r * S(a), y - rr, r * C(a)), [(0, 0)] + [(rr * S(t), rr - rr * C(t)) for t in [i / 10 * pi for i in range(1, 10)]] + [(0, 2 * rr)], m, 20) for r, a, y, rr, m in ((.17, .4, .03, .018, "Silber"), (.25, 2.2, -.02, .024, "Kupfer"), (.34, 4.0, .05, .036, "Schach_Gold"))]; prop("Armillar_Mitte")
# ---- Kartentisch mit Sternkarte, Zirkel, Büchern
B(0, .80, 0, 1.70, .05, 1.15, "Holz_Lack", .012); B(0, .73, 0, 1.52, .09, .98, "Holz_Lack", .008)
for x in (-1, 1):
    for z in (-1, 1): lathe("be", (x * .74, 0, z * .47), [(0, 0), (.035, 0), (.045, .03), (.030, .09), (.042, .20), (.030, .30), (.040, .55), (.050, .60), (.050, .72), (0, .72)], "Holz_Lack", 16)
prism("ka", (0, 0, 0), "z", [(-.68, 0), (.68, 0), (.68, .93), (-.68, .93)], .004, "Sternkarte", uv=True); o = SC.collection.objects[-1]; o = [x for x in SC.collection.objects if x.name.startswith("ka")][-1]; rot(o, x=-pi / 2); o.location = V(0, .829, .465)
prop("Kartentisch")
for s in (-1, 1): tube("zi", [(0, .012, 0), (s * .035, .012, .16)], [.006, .0025], "Messing", 8)
lathe("zk", (0, 0, 0), [(0, 0), (.012, .003), (.012, .02), (0, .024)], "Messing", 14); prop("Zirkel")
export(OUT)
