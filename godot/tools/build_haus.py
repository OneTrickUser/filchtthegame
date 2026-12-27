# Gemeinschaftsräume: Sofa, Adlerknauf (Ravenclaw) → assets/env/haus4.glb. Ursprung unten Mitte (Knauf: Mitte, Wand bei z = 0), Vorderseite +z.
import sys, os, math; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "haus4.glb"); random.seed(3)
B = lambda x, y, z, w, h, d, m, b=0.01: box("b", (x, y, z), (w, h, d), m, b)
def ei(x, y, z, r, m, s=(1, 1, 1), sub=3):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r); bmesh.ops.scale(bm, vec=Vector((s[0], s[2], s[1])), verts=bm.verts); o = obj("ei", bm, m); o.location = V(x, y, z); smooth_by_angle(o, 70); return o
def rolle(c, r, l, m, ax="x"):
    o = lathe("r", (0, 0, 0), [(0, 0), (r * .8, 0), (r, r * .18), (r, l - r * .18), (r * .8, l), (0, l)], m, 26)
    if ax == "x": rot(o, z=-math.pi / 2)
    else: rot(o, x=math.pi / 2)
    o.location = V(*c); return o
# ---- Sofa: 1,9 m, gerollte Armlehnen, geknöpfte Lehne, drei Sitzkissen
W = 1.9; P = "Polster"
B(0, .20, .02, W - .1, .20, .74, P, .04); B(0, .62, -.33, W - .16, .66, .18, P, .07); rolle((-W / 2 + .08, .93, -.35), .085, W - .16, P)
for k in range(3): B((k - 1) * .545, .375, .075, .53, .17, .62, P, .06)
for s in (-1, 1): B(s * (W / 2 - .09), .36, .02, .17, .46, .76, P, .05); rolle((s * (W / 2 - .085), .60, -.35 + .74), .095, .76, P, "z") if False else None
for s in (-1, 1): tube("arm", [(s * (W / 2 - .085), .60, -.36), (s * (W / 2 - .085), .60, .40)], .097, P, 20); ei(s * (W / 2 - .085), .60, .40, .085, P, (1, 1, .3)); ei(s * (W / 2 - .085), .60, .425, .016, "Messing", (1, 1, .6), 2)
for r in range(2):
    for k in range(7 - r): ei((k - (6 - r) / 2) * .245, .60 + r * .19, -.235, .017, P, (1, 1, .55), 2)
for sx in (-1, 1):
    for z in (-.32, .33): o = lathe("f", (0, 0, 0), [(.022, 0), (.034, .03), (.030, .06), (.042, .10), (0, .10)], "Holz_Tisch", 14); o.location = V(sx * (W / 2 - .12), 0, z)
prop("Sofa")
# ---- Adlerkopf aus Bronze mit Ring im Schnabel
G = "Messing"
o = lathe("pl", (0, 0, 0), [(.155, 0), (.155, .014), (.14, .024), (.125, .018), (.10, .026), (0, .026)], G, 40); rot(o, x=math.pi / 2)
ei(0, .035, .075, .082, G, (.92, 1.08, 1.0)); ei(0, -.045, .045, .085, G, (1.0, .9, .6))                # Kopf, Hals
for k in range(9):                                                                                        # Halsfedern
    a = (k - 4) * .30; tube("fd", [(math.sin(a) * .055, -.02, .085 - abs(k - 4) * .006), (math.sin(a) * .098, -.085, .060 - abs(k - 4) * .006), (math.sin(a) * .118, -.135 + abs(k - 4) * .012, .026)], [.018, .021, .003], G, 8)
for s in (-1, 1):
    tube("br", [(s * .012, .072, .150), (s * .045, .082, .128), (s * .075, .066, .085)], [.010, .014, .004], G, 8); ei(s * .040, .054, .137, .0135, "Kohle", (1, 1, 1), 2)
tube("sb", [(0, .050, .140), (0, .042, .180), (0, .015, .212), (0, -.022, .214)], [.034, .030, .019, .003], G, 12); tube("su", [(0, .010, .135), (0, .002, .168), (0, -.008, .188)], [.022, .017, .006], G, 10)
tube("ring", [(.066 * math.sin(2 * math.pi * k / 28), -.066 + .066 * math.cos(2 * math.pi * k / 28) + .002, .176 - .012 * (1 - math.cos(2 * math.pi * k / 28))) for k in range(28)], .0085, G, 10, True)
prop("Adlerknauf")
export(OUT)
