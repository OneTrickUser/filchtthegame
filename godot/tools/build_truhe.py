# Schatztruhe der Gründerzeit → assets/env/truhe.glb. Kasten (Ursprung unten Mitte, Vorderseite +z) und Deckel (Ursprung = Scharnier hinten).
import sys, os, math; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "truhe.glb")
random.seed(5)
W, D, H = 0.92, 0.54, 0.40
B = lambda x, y, z, w, h, d, m, b=0.006: box("b", (x, y, z), (w, h, d), m, b)
def nagel(x, y, z, r=0.011):
    o = lathe("n", (0, 0, 0), [(r, 0), (r * .8, r * .5), (0, r * .75)], "Eisen", 8); rot(o, x=math.pi / 2); o.location = V(x, y, z)
# ---- Kasten: Bohlen einzeln, innen hohl
n = 4; bh = H / n
for k in range(n):
    y = bh * (k + .5) + .02; j = random.uniform(-.002, .002)
    B(0, y, D / 2 - .016 + j, W - .02, bh - .003, .03, "Holz", .005); B(0, y, -D / 2 + .016 + j, W - .02, bh - .003, .03, "Holz", .005)
    for s in (-1, 1): B(s * (W / 2 - .016), y, j, .03, bh - .003, D - .06, "Holz", .005)
B(0, .035, 0, W - .04, .03, D - .04, "Holz", .004)
for x in (-W * .36, 0, W * .36):                       # Eisenbänder
    B(x, H / 2 + .02, D / 2 + .003, .05, H + .01, .008, "Eisen", .003); B(x, H / 2 + .02, -D / 2 - .003, .05, H + .01, .008, "Eisen", .003)
    for y in (.07, .19, .31): nagel(x, y, D / 2 + .007)
for sx in (-1, 1):                                      # Eckwinkel, Füße, Griffe
    for sz in (-1, 1):
        B(sx * (W / 2 + .001), H / 2 + .02, sz * (D / 2 - .03), .008, H + .012, .06, "Eisen", .003); B(sx * (W / 2 - .03), H / 2 + .02, sz * (D / 2 + .002), .066, H + .012, .008, "Eisen", .003)
        B(sx * (W / 2 - .05), .012, sz * (D / 2 - .05), .10, .036, .10, "Holz", .008)
    for z in (-.09, .09): B(sx * (W / 2 + .012), H * .62, z, .024, .05, .035, "Eisen", .005)
    tube("g", [(sx * (W / 2 + .018), H * .62, -.09), (sx * (W / 2 + .036), H * .52, -.055), (sx * (W / 2 + .036), H * .52, .055), (sx * (W / 2 + .018), H * .62, .09)], .010, "Eisen", 8)
B(0, H - .055, D / 2 + .010, .13, .13, .012, "Eisen", .006); B(0, H - .075, D / 2 + .018, .016, .034, .004, "Kohle", .001)   # Schlossblech
for x in (-.05, .05):
    for y in (H - .1, H - .01): nagel(x, y, D / 2 + .015, .007)
B(0, .062, 0, W - .08, .012, D - .08, "Stoff_Rot", .004)
prop("Schatztruhe")
# ---- Deckel: gewölbt, Scharnier bei (0, 0, 0), Körper liegt vor dem Scharnier (z 0 … D)
R = D / 2; hb = .17; m = 9
def bogen(a): return R - R * math.cos(a), hb * math.sin(a)
for k in range(m):
    a0, a1 = math.pi * k / m, math.pi * (k + 1) / m
    z0, y0 = bogen(a0); z1, y1 = bogen(a1); L = math.hypot(z1 - z0, y1 - y0); w = math.atan2(y1 - y0, z1 - z0)
    o = B(0, 0, 0, W - .012, .026, L - .001, "Holz", .005); rot(o, x=w if False else -w); o.location = V(0, (y0 + y1) / 2 + .012, (z0 + z1) / 2)
for s in (-1, 1):                                       # Stirnseiten
    P = [bogen(math.pi * k / 16) for k in range(17)]
    prism("st", (s * (W / 2 - .022), .010, 0), "x", [(z, y) for z, y in P], .03, "Holz")
for x in (-W * .36, 0, W * .36, -W / 2 + .025, W / 2 - .025):
    pts = [bogen(math.pi * k / 18) for k in range(19)]
    for (z0, y0), (z1, y1) in zip(pts, pts[1:]):
        L = math.hypot(z1 - z0, y1 - y0); w = math.atan2(y1 - y0, z1 - z0); o = B(0, 0, 0, .05, .008, L + .004, "Eisen", .001); rot(o, x=-w); nx, ny = -math.sin(w), math.cos(w); o.location = V(x, (y0 + y1) / 2 + .012 + ny * .016, (z0 + z1) / 2 + nx * .016)
B(0, .012, D + .004, W, .03, .012, "Eisen", .003); B(0, .012, -.002, W, .03, .012, "Eisen", .003)
B(0, -.01, D + .017, .055, .09, .012, "Eisen", .005); tube("r", [(-.02, -.045, D + .026), (-.02, -.07, D + .032), (.02, -.07, D + .032), (.02, -.045, D + .026)], .005, "Eisen", 6)
prop("Schatztruhe_Deckel")
export(OUT)
