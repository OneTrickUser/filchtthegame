# Das wilde Auto (freies Spiel ab Jahr 3) → assets/env/wagen.glb: Wagen mit offenem Innenraum und Waldspuren, einzelnes Rad
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "build_tiere.py")).read()
exec(src[src.index("def koerper"):src.index("def pferd")], globals())
j2 = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "build_jahr2.py")).read()
exec(j2[j2.index("def ring"):j2.index("# ================= Auto")], globals())
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "wagen.glb")
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
random.seed(62); R = random.uniform; pi = math.pi; C = math.cos; S = math.sin
LACK = "Lack_Hellblau"

PR = [(-1.93, .60, .42, .84, 5), (-1.90, .70, .36, .90, 6), (-1.80, .75, .30, .94, 7), (-1.40, .77, .26, .93, 7), (-.80, .775, .25, .92, 7), (0, .775, .25, .91, 7), (.60, .77, .25, .90, 7), (.95, .765, .25, .885, 7), (1.40, .755, .27, .85, 6.5),
      (1.75, .74, .32, .82, 6), (1.88, .69, .37, .79, 5), (1.91, .60, .42, .74, 5)]
k = loft([ring(*p) for p in PR], LACK)
cut = [rect_cut((0, .88, -.17), (1.30, .92, 1.42))]
for s in (-1, 1):
    for z in (1.18, -1.18): cut.append(cylx("c", (s * .70, .31, z), .365, .40, LACK, "x", 40))
subtract(k, cut); smooth_by_angle(k, 40)
# Beulen: das Auto lebt seit Jahren im Wald
for v in k.data.vertices:
    p = v.co; f = noise.noise(Vector((p.x * 2.1, p.y * 1.7, p.z * 2.3)))
    if f > .22 and abs(p.y) > .9: v.co -= v.normal * (f - .22) * .10
B(0, .40, -.17, 1.34, .03, 1.46, "Gummi", 0)
for s in (-1, 1): B(s * .655, .65, -.17, .02, .50, 1.42, "Leder_Braun", 0)
B(0, .65, .53, 1.30, .5, .03, "Gummi", 0); B(0, .82, .47, 1.28, .17, .12, LACK, .03); cylx("ta", (-.34, .86, .405), .06, .02, "Gummi", "z", 20); cylx("tb", (-.34, .86, .395), .066, .012, "Chrom", "z", 20)
B(0, .65, -.86, 1.30, .5, .03, "Gummi", 0)
for s in (-1, 1):
    tube("fl", [(s * .70, .93, -.9), (s * .715, .965, -1.35), (s * .72, 1.0, -1.72), (s * .71, .95, -1.93)], [.02, .045, .055, .035], LACK, 10)
    tube("zl", [(s * .782, .66, 1.72), (s * .792, .66, .5), (s * .792, .66, -1.72)], .010, "Chrom", 6)
    for z in (.58, -.46): B(s * .779, .60, z, .006, .56, .012, "Gummi", 0)
    B(s * .80, .76, -.34, .02, .022, .13, "Chrom", .006)
    for z in (1.18, -1.18): tube("ra", [(s * .772, .31 + S(a) * .372, z + C(a) * .372) for a in [pi * (i / 16 * 1.12 - .06) for i in range(17)]], .014, LACK, 8)
    o = lathe("sr", (0, 0, 0), [(.088, 0), (.112, 0), (.112, .03), (.098, .045), (.088, .03), (.088, 0)], "Chrom", 26); rot(o, x=pi / 2); o.location = V(s * .52, .66, 1.875)
    ei(s * .62, .72, -1.915, .055, "Edelstein", (.8, 1.35, .6), 2)
for i in range(5): B(0, .54 + i * .042, 1.915, .74, .016, .02, "Chrom", .004)
B(0, .62, 1.90, .78, .25, .02, "Gummi", .004); B(0, .5, -1.945, .42, .11, .012, "Emaille", .003)
# hintere Stoßstange, vordere hängt schief und ist mit einer Ranke festgebunden
for z, dr in ((-1.96, 0), (1.97, .07)): tube("st", [(-.80, .40 - dr, z - math.copysign(.24, z)), (-.79, .40 - dr, z - math.copysign(.06, z)), (-.68, .40 - dr * .8, z), (0, .40, z + math.copysign(.04, z)), (.68, .40 + dr * .4, z), (.79, .40 + dr * .5, z - math.copysign(.06, z)), (.80, .40 + dr * .5, z - math.copysign(.24, z))], .040, "Chrom", 14)
tube("rk", [(-.55 + C(a) * .02, .42 + S(a) * .07, 1.95 + C(a) * .07) for a in [i * 2 * pi / 10 for i in range(26)]], .008, "Laubwerk", 6)
# Kabine: nur Rahmen und dünne Scheiben
G0 = [(.70, .62, .90), (.58, .10, 1.36), (.58, -.98, 1.37), (.70, -.72, .91)]
def scheibe(P):
    bm = bmesh.new(); bm.faces.new([bm.verts.new(V(*p)) for p in P]); return obj("gl", bm, "Glas_Wagen")
for s in (-1, 1): scheibe([(s * x, y, z) for x, z, y in G0])
for i in (0, 2): scheibe([(q * G0[i + d][0], G0[i + d][2], G0[i + d][1]) for q, d in ((1, 0), (1, 1), (-1, 1), (-1, 0))])
for s in (-1, 1):
    for a, b, r in ((0, 1, .022), (3, 2, .035)): tube("sl", [(s * G0[a][0], G0[a][2] - .02, G0[a][1]), (s * G0[b][0], G0[b][2], G0[b][1])], r, LACK, 10)
    tube("ms", [(s * .705, .90, -.12), (s * .585, 1.36, -.16)], .020, LACK, 8); tube("rl", [(s * .71, .905, .62), (s * .71, .915, -.72)], .014, "Chrom", 6)
loft([ring(z, w, y - h, y + h, 4) for z, w, y, h in ((.17, .50, 1.37, .012), (.13, .60, 1.385, .03), (-.4, .625, 1.405, .042), (-.98, .62, 1.395, .038), (-1.10, .56, 1.385, .018))], "Lack_Weiss")
# Lenkrad (rechts, wie es sich gehört), Sitze, Rückspiegel
o = tube("lr", [(-.34 + C(a) * .17, .95 + S(a) * .13, .28 - S(a) * .10) for a in [i * pi / 9 for i in range(18)]], .012, "Gummi", 8, True); tube("ls", [(-.34, .95, .28), (-.34, .86, .44)], .016, "Chrom", 8)
for q in (0, 2.1, 4.2): tube("lq", [(-.34, .95, .28), (-.34 + C(q - pi / 2) * .17, .95 + S(q - pi / 2) * .13, .28 - S(q - pi / 2) * .10)], .008, "Chrom", 6)
for x in (-.34, .34): B(x, .50, -.14, .50, .16, .50, "Leder_Braun", .05); o = B(x, .78, -.43, .48, .56, .11, "Leder_Braun", .05)
B(0, .52, -.72, 1.2, .18, .28, "Leder_Braun", .05); B(0, 1.30, .10, .17, .05, .02, "Chrom", .008)
# nur noch ein Außenspiegel
o = lathe("sp", (0, 0, 0), [(0, .01), (.06, .01), (.067, 0), (.055, -.03), (0, -.045)], "Chrom", 24); rot(o, x=-pi / 2); o.location = V(-.80, .99, .50); tube("sa", [(-.80, .97, .52), (-.77, .88, .55)], .009, "Chrom", 8)
# Wald: Moos auf Dach, Haube und Flossen, Laub, ein Ast im Kühler, ein Vogelnest auf dem Dach
def moos(x, y, z, r, n=9):
    for i in range(n):
        a = R(0, 2 * pi); d = R(0, r); ei(x + C(a) * d, y - .012, z + S(a) * d, R(.03, .075), "Moos", (1.2, .28, 1.2), 1)
for q in ((.30, 1.445, -.75, .26, 13), (-.42, .935, -1.5, .2, 9), (.45, .905, 1.0, .18, 8), (-.1, 1.45, .0, .14, 5)): moos(*q)
for i in range(26):
    x, z = R(-.62, .62), R(-1.8, -1.1) if i % 2 else R(.75, 1.5); y = .945 if z < 0 else .905 - (z - .7) * .055
    o = B(x, y, z, .045, .004, .07, random.choice(["Laub_Braun", "Laub_Rost", "Laubwerk"]), 0); rot(o, x=R(-.3, .3), y=R(0, 6), z=R(-.3, .3))
tube("as", [(.12, .56, 1.86), (.22, .66, 2.02), (.27, .80, 2.12), (.40, .90, 2.18)], [.016, .013, .010, .004], "Rinde", 7); tube("at", [(.27, .80, 2.12), (.20, .92, 2.18)], [.008, .003], "Rinde", 6)
for i in range(6): o = B(.33 + R(-.12, .12), .84 + R(-.1, .1), 2.14 + R(-.05, .05), .06, .004, .09, "Laubwerk", 0); rot(o, x=R(-1, 1), y=R(0, 6), z=R(-1, 1))
for i in range(34):
    a = R(0, 2 * pi); r = R(.10, .16); y = 1.45 + R(0, .06); tube("ne", [(-.25 + C(a + d) * r, y + R(-.01, .01), -.45 + S(a + d) * r) for d in (0, .4, .8, 1.2)], .005, random.choice(["Rinde", "Holz_Hell"]), 5)
for a in (0, 2.1, 4.2): ei(-.25 + C(a) * .045, 1.468, -.45 + S(a) * .045, .032, "Emaille_Weiss", (.8, 1.0, .8), 2)
prop("Auto_Wild")
# Lampen einzeln (sie blicken herum und gehen an und aus)
o = lathe("sw", (0, 0, 0), [(.0, .045), (.05, .040), (.085, .02), (.092, 0), (.0, 0)], "Autolampe", 24); rot(o, x=pi / 2); prop("Auto_Lampe")
# Rad: Außenseite nach +x, Achse im Ursprung
o = lathe("rf", (0, 0, 0), [(.20, -.075), (.285, -.07), (.30, -.03), (.30, .03), (.285, .07), (.20, .075), (.20, -.075)], "Gummi", 34); rot(o, z=pi / 2)
for i in range(30):
    a = i * 2 * pi / 30; o = B(0, C(a) * .298, S(a) * .298, .12, .012, .022, "Gummi", 0); rot(o, x=-a) if False else None
o = lathe("fe", (0, 0, 0), [(0, .035), (.05, .04), (.06, .025), (.13, .02), (.17, .045), (.205, .04), (.205, -.04), (0, -.04)], "Chrom", 28); rot(o, z=-pi / 2); o.location = V(.035, 0, 0)
prop("Auto_Rad")
export(OUT)
