# Sirius Blacks Motorrad (Hagrid fährt es) → assets/env/motorrad.glb: Motorrad ohne Räder, Vorderrad, Hinterrad. Front +z, Länge 2,5 m
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "build_tiere.py")).read()
exec(src[src.index("def koerper"):src.index("def pferd")], globals())
j2 = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "build_jahr2.py")).read()
exec(j2[j2.index("def ring"):j2.index("# ================= Auto")], globals())
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "motorrad.glb")
B = lambda x, y, z, w, h, d, m, b=0.008: box("b", (x, y, z), (w, h, d), m, b)
pi = math.pi; C = math.cos; S = math.sin
LACK = "Lack_Schwarz"; E = "Eisen"
ZV, ZH, RR = .86, -.80, .37                       # Achsen vorn/hinten, Radradius
T = lambda P, r, m=E, k=10, zu=False: tube("t", P, r, m, k, zu)
# Rahmen
for s in (-1, 1):
    T([(s * .05, .92, .42), (s * .10, .60, .36), (s * .13, .30, .22), (s * .13, .27, -.30), (s * .13, .34, -.80)], .018)
    T([(s * .05, .92, .40), (s * .09, .80, -.10), (s * .12, .74, -.62), (s * .13, .62, -.86)], .017)
    T([(s * .12, .72, -.56), (s * .14, .52, -.68), (s * .14, .38, -.79)], .028, "Chrom", 12)            # Federbeine
    for i in range(7): o = lathe("fd", (0, 0, 0), [(.030, 0), (.040, .006), (.030, .012), (.030, 0)], E, 14); rot(o, x=.62); o.location = V(s * .138, .50 + i * .028, -.695 + i * .020)
    # Gabel
    T([(s * .10, .96, .50), (s * .10, .62, .70), (s * .10, RR, ZV)], .026, "Chrom", 14); T([(s * .10, .62, .70), (s * .10, RR - .02, ZV + .01)], .034, LACK, 14)
    # Lenker, Griffe, Hebel
    T([(0, 1.02, .46), (s * .12, 1.06, .44), (s * .24, 1.14, .36), (s * .36, 1.13, .24), (s * .44, 1.11, .16)], .013, "Chrom", 10); T([(s * .35, 1.131, .25), (s * .455, 1.107, .145)], .020, "Gummi", 12)
    T([(s * .33, 1.12, .29), (s * .43, 1.08, .20)], .006, "Chrom", 6)
    T([(s * .30, 1.14, .31), (s * .33, 1.26, .33)], .006, "Chrom", 6); o = lathe("sp", (0, 0, 0), [(0, .008), (.045, .008), (.05, 0), (.04, -.02), (0, -.03)], "Chrom", 20); rot(o, x=-pi / 2); o.location = V(s * .34, 1.29, .33)
    # Fußrasten
    T([(s * .13, .30, .02), (s * .32, .30, .02)], .016, "Gummi", 10)
    # Auspuff
    T([(s * .06, .62, .22), (s * .13, .60, .36), (s * .17, .42, .40), (s * .18, .27, .22), (s * .18, .25, -.20)], .026, "Chrom", 14)
    T([(s * .18, .25, -.16), (s * .185, .255, -.30), (s * .20, .28, -.90), (s * .205, .30, -1.16)], [.028, .048, .056, .042], "Chrom", 18)
    # Satteltaschen
    k = loft([ring(z, w, y0, y1, 5) for z, w, y0, y1 in ((-.62, .05, .50, .74), (-.60, .07, .46, .77), (-.98, .07, .46, .77), (-1.0, .05, .50, .74))], "Leder_Alt"); k.location = V(s * .24, 0, 0)
    B(s * .315, .63, -.70, .012, .26, .03, "Leder_Dunkel", .003); B(s * .315, .63, -.90, .012, .26, .03, "Leder_Dunkel", .003)
    for z in (-.70, -.90): B(s * .322, .58, z, .010, .035, .04, "Chrom", .003)
# Steuerkopf, Scheinwerfer, Tacho
T([(0, .80, .56), (0, 1.02, .44)], .040, LACK, 16); B(0, .97, .49, .26, .03, .07, "Chrom", .01)
o = lathe("sw", (0, 0, 0), [(0, -.16), (.05, -.15), (.095, -.08), (.11, 0), (.118, .01), (.118, .03), (.105, .035)], LACK, 28); rot(o, x=pi / 2); o.location = V(0, .92, .66)
o = lathe("sr", (0, 0, 0), [(.100, .02), (.122, .02), (.122, .045), (.108, .052), (.100, .045), (.100, .02)], "Chrom", 28); rot(o, x=pi / 2); o.location = V(0, .92, .66)
o = lathe("ta", (0, 0, 0), [(0, 0), (.05, 0), (.052, .05), (.045, .055), (0, .056)], "Chrom", 22); rot(o, x=-.7); o.location = V(0, 1.03, .50)
# Tropfentank mit Kniekissen
k = loft([ring(z, w, y0, y1, 3) for z, w, y0, y1 in ((.36, .05, .86, .96), (.33, .10, .82, 1.00), (.22, .150, .80, 1.035), (.06, .155, .80, 1.03), (-.10, .125, .80, .97), (-.22, .085, .80, .905), (-.26, .04, .81, .87))], LACK)
o = lathe("td", (0, 1.03, .16), [(0, .02), (.035, .018), (.04, 0), (0, 0)], "Chrom", 20)
for s in (-1, 1): ei(s * .148, .915, .06, .075, "Gold", (.10, .55, 1.3), 2); T([(s * .10, 1.005, .30), (s * .148, .985, .16), (s * .145, .965, .02), (s * .10, .92, -.16)], .005, "Gold", 6)
# Sitzbank, Schutzbleche, Rücklicht
k = loft([ring(z, w, y0, y1, 3.4) for z, w, y0, y1 in ((-.18, .07, .80, .86), (-.22, .12, .78, .885), (-.40, .175, .76, .885), (-.56, .185, .76, .90), (-.66, .16, .78, .955), (-.86, .15, .80, .97), (-1.0, .12, .82, .95), (-1.03, .07, .84, .92))], "Leder_Dunkel")
def blech(z, a0, a1, r, w):
    bm = bmesh.new(); L = []
    for i in range(23):
        a = a0 + (a1 - a0) * i / 22; Q = []
        for d, e in ((-1, -.035), (-.8, 0), (0, .014), (.8, 0), (1, -.035), (.78, -.012), (0, .002), (-.78, -.012)): Q.append(bm.verts.new(V(d * w, RR + S(a) * (r + e), z + C(a) * (r + e))))
        L.append(Q)
    for p, q in zip(L, L[1:]):
        for i in range(8): bm.faces.new((p[i], p[(i + 1) % 8], q[(i + 1) % 8], q[i]))
    bm.faces.new(L[0]); bm.faces.new(L[-1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("bl", bm, LACK); smooth_by_angle(o, 45)
blech(ZV, .35, 2.75, .43, .085); blech(ZH, .55, 3.35, .44, .10)
for s in (-1, 1): T([(s * .085, RR + .40, ZV), (s * .11, RR, ZV)], .007, "Chrom", 6)
B(0, .72, -1.22, .10, .06, .06, E, .01); ei(0, .72, -1.255, .035, "Edelstein", (1.2, .8, .5), 2); B(0, .56, -1.25, .20, .13, .008, "Emaille", .003)
# Motor: Kurbelgehäuse, zwei Zylinder mit Kühlrippen, Vergaser
k = loft([ring(z, w, y0, y1, 4) for z, w, y0, y1 in ((.22, .08, .34, .48), (.17, .12, .28, .54), (-.05, .13, .26, .56), (-.28, .12, .28, .52), (-.34, .07, .33, .46))], "Zinn")
for s in (-1, 1):
    o = lathe("gd", (0, 0, 0), [(0, .035), (.07, .032), (.105, .02), (.115, 0), (0, 0)], "Chrom", 26); rot(o, z=-s * pi / 2); o.location = V(s * .125, .41, -.16)
    B(s * .06, .67, .06, .10, .24, .12, "Zinn", .02)
    for i in range(8): B(s * .062, .575 + i * .026, .06, .125, .010, .17, "Zinn", .004)
    B(s * .06, .785, .06, .11, .035, .13, "Chrom", .012); T([(s * .06, .70, -.02), (s * .07, .69, -.12)], .024, E, 12); o = lathe("lf", (0, 0, 0), [(0, 0), (.045, 0), (.05, .02), (.045, .07), (0, .075)], "Chrom", 18); rot(o, x=-pi / 2); o.location = V(s * .07, .69, -.12)
T([(.15, .36, -.16), (.15, .42, -.80)], .010, E, 6); T([(.15, .46, -.16), (.15, .46, -.80)], .010, E, 6)
T([(-.12, .28, -.10), (-.20, .10, -.22)], .012, "Chrom", 8)
prop("Motorrad")
def rad(name, br):
    P = [(.285, -.03), (.30, -br), (.345, -br), (.368, -br * .5), (.372, 0), (.368, br * .5), (.345, br), (.30, br), (.285, .03), (.285, -.03)]
    o = lathe("rf", (0, 0, 0), P, "Gummi", 44); rot(o, z=pi / 2)
    o = lathe("fe", (0, 0, 0), [(.268, -.035), (.290, -.045), (.290, .045), (.268, .035), (.268, -.035)], "Chrom", 44); rot(o, z=pi / 2)
    cylx("na", (0, 0, 0), .045, .15, "Chrom", "x", 18); o = lathe("br", (0, 0, 0), [(0, .03), (.09, .025), (.10, 0), (0, 0)], "Zinn", 26); rot(o, z=pi / 2); o.location = V(-.03, 0, 0)
    for i in range(32):
        a = i * 2 * pi / 32; s = 1 if i % 2 else -1; b = a + (.5 if i % 4 < 2 else -.5)
        tube("sp", [(s * .05, C(a) * .045, S(a) * .045), (s * .008, C(b) * .272, S(b) * .272)], .0028, "Chrom", 5)
    prop(name)
rad("Motorrad_Vorn", .045); rad("Motorrad_Hinten", .060)
export(OUT)
