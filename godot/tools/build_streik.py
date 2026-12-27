# „Streik!“: Feuertonne, Streikschild, Suppentopf, Flugblätter, Spruchband, Dreckhaufen → assets/env/streik.glb. Boden y = 0, vorn +z.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
import bmesh
HIER = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HIER, "..", "assets", "env", "streik.glb")
B = lambda x, y, z, w, h, d, m, b=0.008, ry=0.0: box("b", (x, y, z), (w, h, d), m, b, ry)
T = lambda P, r, m, k=8, zu=False: tube("t", P, r, m, k, zu)
def netz(vs, fs, m):
    bm = bmesh.new(); P = [bm.verts.new(v) for v in vs]
    for f in fs: bm.faces.new([P[i] for i in f]).smooth = True
    uv = bm.loops.layers.uv.verify()
    for f in bm.faces:
        for l in f.loops: l[uv].uv = (l.vert.co.x, l.vert.co.z if m.startswith("Laken") else l.vert.co.y)
    return obj("n", bm, m)
random.seed(1995); R = random.uniform; pi = math.pi; C = math.cos; S = math.sin

# ---- Feuertonne: Blechfass mit Sicken, Zuglöcher als glühende Schlitze, drei Ziegel darunter
def ring(r, y0, y1, m, n=36): lathe("r", (0, 0, 0), [(r, y0), (r + .012, y0 + .008), (r + .012, y1 - .008), (r, y1)], m, n)
lathe("fass", (0, 0, 0), [(.02, .10), (.285, .10), (.290, .12), (.290, .36), (.302, .375), (.290, .39), (.290, .62), (.302, .635), (.290, .65), (.290, .86), (.302, .875), (.296, .892), (.272, .885), (.268, .60), (.02, .58)], "Tonne_Rost", 40)
for i in range(12):
    a = i / 12 * 2 * pi; s = box("s", (S(a) * .291, .24 + (i % 2) * .05, C(a) * .291), (.028, .085, .012), "Glut", .002, a)
    s = box("s", (S(a + .26) * .291, .50 + (i % 2) * .04, C(a + .26) * .291), (.026, .06, .012), "Glut", .002, a + .26)
for i in range(3): a = i / 3 * 2 * pi + .3; box("z", (S(a) * .20, .05, C(a) * .20), (.22, .10, .11), "Ziegel_Streik", .008, a)
for i in range(7): a = R(0, 6.28); T([(S(a) * .16, .66, C(a) * .16), (S(a + 2.6) * .13, .80 + R(0, .10), C(a + 2.6) * .13)], R(.022, .034), "Kohle_Streik", 7)
prop("Feuertonne")
# ---- Streikschild: Bretter an der Latte. Schrift kommt als Label3D davor
T([(0, 0, 0), (.004, .9, 0), (0, 1.92, 0)], .017, "Holz", 8)
for i in range(4): B(R(-.006, .006), 1.42 + i * .142, .030, .92 - R(0, .025), .136, .018, "Holz_Kiste", .004, 0)
for y in (1.44, 1.83): B(0, y, .010, .05, .03, .03, "Eisen", .003)
for x in (-.30, .30): B(x, 1.63, .014, .04, .54, .014, "Holz", .003)
for x in (-.30, .30):
    for i in range(4): lathe("n", (x, 1.42 + i * .142, .039), [(.007, 0), (.005, .003), (0, .004)], "Eisen", 8)
prop("Streikschild")
# ---- Suppentopf am Dreibein mit Kelle
for i in range(3): a = i / 3 * 2 * pi; T([(S(a) * .42, 0, C(a) * .42), (S(a) * .03, 1.18, C(a) * .03)], .014, "Eisen", 8)
T([(0, 1.17, 0), (0, .96, 0)], .006, "Eisen", 6)
lathe("topf", (0, .42, 0), [(.02, 0), (.15, .012), (.215, .08), (.232, .17), (.218, .26), (.236, .272), (.234, .288), (.206, .284), (.200, .20), (.02, .19)], "Eisen", 34)
T([(-.225, .69, 0), (-.18, .84, 0), (0, .97, 0), (.18, .84, 0), (.225, .69, 0)], .008, "Eisen", 7)
lathe("suppe", (0, .655, 0), [(0, 0), (.205, 0)], "Suppe_Streik", 30)
for i in range(9): a = R(0, 6.28); r = R(.03, .16); box("w", (S(a) * r, .657, C(a) * r), (.028, .016, .024), ("Moehre", "Kartoffel_Streik")[i % 2], .004, a)
T([(.10, .66, .06), (.17, .80, .10), (.23, .98, .13)], .008, "Holz", 7)
prop("Suppentopf")
# ---- Suppenschale und Flugblätter
lathe("sch", (0, 0, 0), [(.03, 0), (.045, .006), (.072, .045), (.076, .06), (.070, .06), (.062, .044), (.0, .040)], "Holz", 24); lathe("su", (0, .046, 0), [(0, 0), (.062, 0)], "Suppe_Streik", 20)
prop("Suppenschale")
for i in range(9): B(R(-.006, .006), .002 + i * .004, R(-.006, .006), .15, .0032, .21, ("Papier", "Pergament")[i % 2], .0005, R(-.12, .12))
for i, (x, z, w) in enumerate(((0, -.075, .10), (0, -.045, .12), (0, -.02, .11), (0, .005, .12), (0, .03, .09), (0, .07, .06))): B(x, .0385, z, w, .0008, .013 if i == 0 else .006, "Schwarz", 0)
prop("Flugblaetter")
# ---- Spruchband 5,2 × 0,95: Laken zwischen zwei Seilen, hängt leicht durch
nx, ny = 52, 8; vs = []; fs = []
for j in range(ny + 1):
    for i in range(nx + 1):
        u = i / nx * 2 - 1; v = j / ny; dh = -.16 * (1 - u * u)
        vs.append(V(*(u * 2.6, dh - v * .95 + .02 * S(u * 9) * v, .055 * S(u * 7 + v * 1.5) * (.35 + v) + .02 * S(u * 17))))
for j in range(ny):
    for i in range(nx): a = j * (nx + 1) + i; fs.append((a, a + nx + 1, a + nx + 2, a + 1))
netz(vs, fs, "Laken_Streik")
T([(-3.5, .20, 0), (-2.6, .0, 0)] + [(-2.6 + 5.2 * k / 12, -.16 * (1 - (-1 + 2 * k / 12) ** 2), .0) for k in range(1, 12)] + [(2.6, 0, 0), (3.5, .20, 0)], .010, "Seil", 6)
for x in (-1, 1): T([(x * 2.6, -.95, 0), (x * 3.4, -1.25, 0)], .008, "Seil", 6)
prop("Spruchband")
# ---- Dreckhaufen: Kehricht mit Papier, Apfelbutzen, Federn, Laub
n = 26; vs = [V(*(0, .16, 0))]; fs = []
for j in range(1, 7):
    r = j / 6
    for i in range(n): a = i / n * 2 * pi; rr = r * (.40 + .06 * S(a * 3 + 1) + .04 * S(a * 5)); vs.append(V(*(S(a) * rr, max(0, .16 * (1 - r ** 1.5) + R(-.012, .012) * (1 - r)), C(a) * rr)))
for i in range(n): fs.append((0, 1 + i, 1 + (i + 1) % n))
for j in range(5):
    for i in range(n): a = 1 + j * n + i; b = 1 + j * n + (i + 1) % n; fs.append((a, a + n, b + n, b))
netz(vs, fs, "Kehricht")
for i in range(16):
    a = R(0, 6.28); r = R(.05, .40); y = max(.012, .15 * (1 - (r / .42) ** 1.5)) + .01
    box("p", (S(a) * r, y, C(a) * r), (R(.05, .11), .004, R(.04, .09)), ("Papier", "Papier_Lila", "Pergament", "Laub_Streik")[i % 4], .001, R(0, 3))
for i in range(3): a = i * 2.2; r = .22; lathe("ap", (S(a) * r, .07, C(a) * r), [(.004, 0), (.024, .008), (.010, .024), (.009, .038), (.022, .054), (.004, .060)], "Apfel_Streik", 14)
prop("Dreckhaufen")
export(OUT)
