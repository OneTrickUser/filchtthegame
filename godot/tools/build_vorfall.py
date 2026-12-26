# Vorfälle → assets/env/vorfall.glb: Niffler (Leib, Vorderpfote, Hinterpfote), Beute, Wandventil mit Handrad, Sandsack, Krötenkübel
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
D = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(D, "build_tiere.py")).read(); exec(src[src.index("def koerper"):src.index("def pferd")], globals())
src = open(os.path.join(D, "build_hund.py")).read(); exec(src[src.index("def zotteln"):src.index("# ---------------- Körper: liegt")], globals())
OUT = os.path.join(D, "..", "assets", "env", "vorfall.glb")
random.seed(77); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)

# ---------------- Niffler: maulwurfartig, runder Hintern, langer nackter Rüssel (Blick +z, 0,42 m lang)
l = koerper([[(0, .105, -.13, .080, 1.12), (0, .118, -.05, .100, 1.12), (0, .112, .04, .088, 1.08), (0, .112, .105, .066, 1.05), (0, .108, .15, .048), (0, .098, .185, .032)], [(0, .05, -.10, .06, 1.2), (0, .05, .03, .055, 1.2)]], "Fell_Schwarz", .008, 5, .45)
zotteln(l, 2600, lambda g: .034 if g.z < .1 else .018, lambda g: (g.x * 2.0, -.25, -1.0), lambda g: g.z > .165, .0085, "Fell_Schwarz_Z")
koerper([[(0, .100, .165, .030), (0, .090, .215, .021, 1.15), (0, .080, .255, .017, 1.45), (0, .076, .272, .014, 1.7)]], "Haut_Rosa", .005, 3, .6)
for s in (-1, 1):
    ei(s * .010, .080, .287, .0042, "Kohle", (1, .8, .6), 1); ei(s * .043, .138, .142, .0125, "Auge_Schwarz", (1, 1, 1), 2)
    ei(s * .058, .160, .085, .020, "Fell_Schwarz", (.5, 1, 1), 2); ei(s * .062, .159, .089, .012, "Haut_Rosa", (.5, 1, 1), 2)
zotteln(koerper([[(0, .10, -.20, .022), (0, .115, -.25, .016), (0, .14, -.285, .007)]], "Fell_Schwarz", .006, 2, .6), 260, lambda g: .022, lambda g: (0, .3, -1), breit=.007, mat="Fell_Schwarz_Z")
B(0, .068, .070, .062, .006, .006, "Haut_Rosa", .002)       # Beutelrand
prop("Niffler_Leib")
def pfote(name, L, w):
    zotteln(koerper([[(0, 0, 0, .026), (0, -.035, .012, .021)]], "Fell_Schwarz", .006, 2, .6), 120, lambda g: .016, lambda g: (0, -1, 0), breit=.006, mat="Fell_Schwarz_Z")
    koerper([[(0, -.045, .014, .015, 1.3), (0, -.058, .030, .013, w)]] + [[((i - 1.5) * .0095 * w, -.060, .036, .0060), ((i - 1.5) * .0125 * w, -.064, .036 + L, .0042)] for i in range(4)], "Haut_Rosa", .0036, 2, .7)
    for i in range(4): o = lathe("kr", (0, 0, 0), [(.0034, 0), (.0024, .008), (.0004, .018)], "Horn_Dunkel", 6); rot(o, x=pi / 2 + .25); o.location = V((i - 1.5) * .0128 * w, -.064, .034 + L)
    prop(name)
pfote("Niffler_Vorn", .022, 1.7); pfote("Niffler_Hinten", .030, 1.3)

# Beute: Taschenuhr, Silberlöffel, Schlüsselbund, Münzen als ein glitzerndes Häufchen
for i in range(15): a = i * 2.4; r = .012 * i ** .75; o = cylx("mu", (0, 0, 0), .017, .0035, "Silber" if i % 3 else "Gold", "y", 20, .0008); rot(o, x=R(-.3, .3), z=R(-.3, .3)); o.location = V(C(a) * r, .006 + .022 * math.exp(-r * 22) * R(.6, 1.2), S(a) * r)
cylx("uh", (.035, .022, .03), .030, .010, "Gold", "y", 28, .003); cylx("zi", (.035, .0285, .03), .024, .001, "Papier", "y", 24); B(.035, .0295, .036, .002, .001, .014, "Kohle", 0); B(.040, .0295, .03, .011, .001, .002, "Kohle", 0)
tube("lo", [(-.10, .010, -.03), (-.05, .016, -.01), (-.02, .022, .01)], .0032, "Silber", 8); ei(-.118, .010, -.038, .017, "Silber", (1.2, .3, .9), 2)
prop("Niffler_Beute")

# ---------------- Wandventil: Steigrohr mit Flansch, Stutzen und offenem Hahn (Wand hinten bei z=0, Achse Handrad z=.21)
tube("ro", [(0, 0, .075), (0, 1.9, .075)], .045, "Kupfer", 20)
for y in (.02, .62, 1.22, 1.88): lathe("fl", (0, y, .075), [(.045, -.022), (.066, -.018), (.066, .018), (.045, .022)], "Kupfer", 20); [cylx("ni", (C(a) * .056, y + .020, .075 + S(a) * .056), .006, .006, "Eisen", "y", 6) for a in [k * pi / 3 for k in range(6)]]
for y in (.32, 1.55): B(0, y, .035, .16, .05, .07, "Eisen", .008); tube("sc", [(-.05, y, .075), (-.036, y, .118), (0, y, .132), (.036, y, .118), (.05, y, .075)], .008, "Eisen", 6); [cylx("bo", (s * .066, y, .073), .009, .008, "Eisen", "z", 6) for s in (-1, 1)]
lathe("ge", (0, 1.05, .075), [(.045, -.09), (.072, -.055), (.080, 0), (.072, .055), (.045, .09)], "Messing", 24); cylx("st", (0, 1.05, .165), .026, .07, "Messing", "z", 18, .004); cylx("sp", (0, 1.05, .20), .010, .06, "Eisen", "z", 10)
tube("au", [(0, .80, .075), (0, .80, .16), (0, .775, .195), (0, .72, .205)], [.034, .034, .036, .040], "Messing", 18); lathe("lip", (0, .712, .205), [(.034, 0), (.046, 0), (.046, .016), (.034, .016)], "Messing", 20)
prop("Ventil")
tube("ri", [(C(a) * .115, S(a) * .115, 0) for a in [2 * pi * i / 36 for i in range(36)]], [.0125 + .0022 * (i % 6 < 3) for i in range(36)], "Lack_Rot", 10, True)
for i in range(5): a = i * 2 * pi / 5 + .3; tube("sp", [(C(a) * .02, S(a) * .02, 0), (C(a + .15) * .07, S(a + .15) * .07, .006), (C(a) * .112, S(a) * .112, 0)], [.010, .008, .009], "Lack_Rot", 8)
cylx("na", (0, 0, 0), .028, .034, "Lack_Rot", "z", 20, .005); cylx("mu", (0, 0, .022), .013, .012, "Eisen", "z", 6, .002)
prop("Ventilrad")

# ---------------- Sandsack (0,62 × 0,17 × 0,34)
o = B(0, .085, 0, .62, .17, .34, "Sackleinen", .06); m = o.modifiers.new("s", "SUBSURF"); m.levels = m.render_levels = 3; bake(o)
for v in o.data.vertices: n = noise.noise(v.co * 6.0); v.co += v.normal * (n * .022 + noise.noise(v.co * 22.0) * .006); v.co.z = max(0.0, v.co.z)
smooth_by_angle(o, 80); tube("na", [(-.30, .10 + .012 * S(k * 1.3), -.13 + k * .026) for k in range(11)], .005, "Seil", 6); prop("Sandsack")

# ---------------- Blechkübel für Kröten (Ø 0,42)
lathe("ku", (0, 0, 0), [(0, .012), (.150, .012), (.150, 0), (.158, 0), (.205, .300), (.216, .302), (.218, .314), (.206, .316), (.198, .300), (.150, .022), (0, .022)], "Blech", 36)
for y, r in ((.09, .173), (.21, .192)): lathe("ri", (0, y, 0), [(r - .002, -.007), (r + .005, 0), (r - .001, .007)], "Blech", 36)
tube("he", [(C(a) * .212, .30 + S(a) * .17, 0) for a in [pi * i / 16 for i in range(17)]], .005, "Eisen", 8); cylx("gr", (0, .47, 0), .014, .11, "Holz_Dunkel", "x", 14, .003); [B(s * .212, .29, 0, .010, .045, .035, "Eisen", .003) for s in (-1, 1)]
prop("Kroetenkuebel")
export(OUT)
