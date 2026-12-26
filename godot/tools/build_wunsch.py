# Raum der Wünsche → assets/env/wunsch.glb: Nachttopf, Büste mit Perücke und Diadem, Verschwindekabinett, Umschlag mit Siegel
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
D = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(D, "build_tiere.py")).read(); exec(src[src.index("def koerper"):src.index("def pferd")], globals())
OUT = os.path.join(D, "..", "assets", "env", "wunsch.glb")
random.seed(50); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)

# ---------------- Nachttopf: Porzellan, blaue Ringe, Henkel (Ø 0,26)
lathe("nt", (0, 0, 0), [(0, .010), (.070, .010), (.078, 0), (.088, .004), (.092, .018), (.112, .050), (.126, .092), (.126, .130), (.116, .160), (.122, .172), (.146, .180), (.148, .187), (.142, .191), (.118, .185), (.108, .168), (.114, .130), (.112, .092), (.098, .052), (.070, .030), (0, .026)], "Porzellan", 44)
for y, r in ((.176, .1375), (.060, .1165)): tube("ri", [(r * C(a), y, r * S(a)) for a in [2 * pi * i / 44 for i in range(44)]], .0022, "Glasur_Blau", 6, True)
tube("he", [(.122, .150, 0), (.160, .152, 0), (.182, .130, 0), (.180, .098, 0), (.155, .078, 0), (.120, .072, 0)], .0095, "Porzellan", 12)
for i in range(7):       # Blümchen vorn
    a = pi / 2 + (i - 3) * .17; x, z = .1265 * C(a), .1265 * S(a); cylx("bl", (0, 0, 0), .0075, .002, "Glasur_Blau", "z", 8).matrix_world.identity() if False else None
    ei(x, .112 + .010 * S(i * 2.1), z, .0065, "Glasur_Blau", (1, 1, .35), 1)
prop("Nachttopf")

# ---------------- Büste (hässlicher alter Zauberer) mit staubiger Perücke und dem angelaufenen Diadem
k = koerper([[(0, .16, -.01, .175, .62), (0, .235, -.005, .165, .60), (0, .30, 0, .085, .9), (0, .37, .010, .066), (0, .42, .015, .070)], [(0, .47, .020, .098, .92), (0, .54, .012, .112, .92), (0, .60, 0, .098, .94)],
    [(0, .505, .105, .022), (0, .485, .138, .024), (0, .468, .128, .017)], [(0, .425, .075, .036), (0, .405, .092, .022)], [(-.040, .555, .088, .020), (.040, .555, .088, .020)], [(-.10, .515, .01, .020), (-.118, .53, .0, .016)], [(.10, .515, .01, .020), (.118, .53, .0, .016)]], "Marmor", .009, 6, .45)
for v in k.data.vertices: v.co += v.normal * noise.noise(v.co * 24.0) * .0022
for s in (-1, 1): ei(s * .038, .528, .098, .016, "Marmor", (1, .8, .55), 2)
B(0, .448, .112, .046, .008, .014, "Marmor", .004)       # beleidigter Mund
lathe("so", (0, 0, 0), [(0, 0), (.150, 0), (.150, .030), (.128, .045), (.095, .075), (.090, .100), (.112, .125), (.112, .140), (0, .140)], "Marmor", 32)
# Perücke: Locken in Reihen
for i in range(150):
    a = R(-1.25, 1.25) * 1.0 + pi * 1.5 if i % 3 else R(0, 2 * pi); h = R(.0, 1.0); r = .118 * math.sqrt(max(.03, 1 - (h * .98) ** 2)); x, z = r * C(a), r * S(a)
    if z > .055 and h < .62: continue
    y = .575 + h * .095 - (0 if h > .25 else R(0, .13) * (1 if z < .03 else .4)); Q = [(x * 1.05 + .016 * C(w), y - .006 * j, z * 1.05 + .016 * S(w)) for j, w in enumerate([q * .9 for q in range(12)])]; tube("lo", Q, .0062, "Perueckenhaar", 5)
# Diadem: Reif, Adler mit Flügeln, blauer Stein
tube("re", [(.121 * C(a), .640 + .020 * S(a), .112 * S(a) + .004) for a in [2 * pi * i / 48 for i in range(48)]], .0042, "Silber_Alt", 8, True)
for s in (-1, 1):
    for j in range(6):
        t = j / 5; a = pi / 2 - s * (.14 + t * .82); r0 = .121; Q = [(r0 * C(a + s * .0) , .660, .112 * S(a) + .004), (r0 * C(a - s * .06), .676 + .014 * (1 - t), .112 * S(a - s * .06) + .008), (r0 * C(a - s * .17), .700 + .038 * (1 - t), .112 * S(a - s * .17) + .004)]; tube("fl", Q, .0036 - .0014 * t, "Silber_Alt", 6)
ei(0, .690, .124, .0135, "Edelstein_Blau", (.8, 1.25, .5), 3); tube("fa", [(.0145 * C(a), .690 + .0205 * S(a), .124) for a in [2 * pi * i / 20 for i in range(20)]], .0024, "Silber_Alt", 6, True)
for s in (-1, 1): ei(s * .034, .664, .119, .006, "Edelstein_Blau", (1, 1, .5), 2)
ei(0, .730, .112, .010, "Silber_Alt", (1, 1.25, 1), 2)
prop("Bueste_Diadem")

# ---------------- Verschwindekabinett: schwarzer, nach oben zulaufender Schrank (1,15 × 2,55 × 0,95)
def keil(y0, w0, d0, y1, w1, d1, m, b=.01):
    bm = bmesh.new(); L = [[bm.verts.new(V(sx * w / 2, y, sz * d / 2)) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for y, w, d in ((y0, w0, d0), (y1, w1, d1))]
    bm.faces.new(L[0]); bm.faces.new(L[1][::-1])
    for i in range(4): bm.faces.new((L[0][i], L[1][i], L[1][(i + 1) % 4], L[0][(i + 1) % 4]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("ke", bm, m); bevel(o, b, 2) if b else None; return o
keil(0, 1.15, .95, .14, 1.12, .92, "Holz_Schwarz"); keil(.14, 1.02, .82, 2.12, .86, .68, "Holz_Schwarz", .008); keil(2.12, .96, .78, 2.22, 1.0, .82, "Holz_Schwarz"); keil(2.22, .90, .72, 2.55, .10, .08, "Holz_Schwarz", .008)
f = lambda y: (.82 + (.68 - .82) * (y - .14) / 1.98) / 2      # Vorderfläche an der Höhe y
w = lambda y: (1.02 + (.86 - 1.02) * (y - .14) / 1.98) / 2
def lin(P, r, m): tube("li", [(x, y, f(y) + .010) for x, y in P], r, m, 6)
lin([(0, .20), (0, 2.08)], .0065, "Kohle")
for s in (-1, 1):
    for q, m in ((.055, "Gold_Alt"), (.095, "Gold_Alt")): lin([(s * (.0 + q * .6), .20 + q), (s * (w(.2) - q), .20 + q), (s * (w(2.06) - q), 2.08 - q), (s * (q * .6), 2.08 - q), (s * q * .6, .20 + q)], .0042, m)
    c = (s * .23, 1.22)
    for n, r0 in ((8, .145), (8, .075)): lin([(c[0] + (r0 if i % 2 else r0 * .42) * C(pi * i / n) * .9, c[1] + (r0 if i % 2 else r0 * .42) * S(pi * i / n) * 1.5) for i in range(2 * n + 1)], .0036, "Gold_Alt")
    lathe("kn", (s * .045, 1.02, f(1.02) + .012), [(0, 0), (.008, 0), (.020, .018), (.018, .034), (0, .040)], "Messing", 16).rotation_euler.x += 0
    ei(s * .045, 1.02, f(1.02) + .030, .019, "Messing", (1, 1, 1), 2)
    for y in (.42, 1.86): B(s * (w(y) - .015), y, f(y) + .004, .050, .11, .014, "Eisen", .004)
ei(0, 2.575, 0, .034, "Gold_Alt", (1, 1.2, 1), 2)
prop("Kabinett")

# ---------------- Umschlag: vergilbtes Pergament, rotes Siegel, grüne Schrift (liegt flach, 0,24 × 0,17)
o = B(0, .004, 0, .24, .006, .17, "Pergament", .0015); m = o.modifiers.new("s", "SUBSURF"); m.subdivision_type = "SIMPLE"; m.levels = m.render_levels = 4; bake(o)
for v in o.data.vertices: v.co.z += noise.noise(v.co * 13.0) * .0030
smooth_by_angle(o, 50)
for s in (-1, 1): tube("fz", [(s * .118, .0095, -.082), (0, .0105, .012)], .0008, "Tinte_Gruen" if False else "Pergament_Dunkel", 5)
lathe("sg", (0, .008, .014), [(0, 0), (.0235, 0), (.0250, .0028), (.0215, .0058), (.0165, .0050), (.0150, .0040), (0, .0045)], "Siegelwachs", 26)
for i in range(4): a = i * pi / 2 + .78; B(.0075 * C(a), .0135, .014 + .0075 * S(a), .006, .0016, .006, "Siegelwachs", .0006)
prop("Umschlag")
export(OUT)
