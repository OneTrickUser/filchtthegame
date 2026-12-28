# Niffler (0,42 m, Front +z, Boden y = 0) und seine Beute → assets/env/niffler.glb. Die Beine bewegt shaders/wildtier.gdshader (art 2 Fell, 3 Haut, 4 Auge).
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
D = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(D, "..", "assets", "env", "niffler.glb")
src = open(os.path.join(D, "build_tiere.py")).read(); exec(src[src.index("def koerper"):src.index("def ei(")], globals())
K = [[(0, .100, -.135, .084, 1.12), (0, .106, -.06, .098, 1.14), (0, .110, .02, .084, 1.1), (0, .140, .085, .062, 1.1), (0, .165, .130, .056, 1.12), (0, .163, .165, .044, 1.1)],
     [(0, .085, -.205, .034), (0, .060, -.245, .022), (0, .045, -.27, .011)]]
for s in (-1, 1):
    K += [[(s * .062, .092, -.125, .048), (s * .078, .046, -.110, .038), (s * .080, .022, -.092, .025)],      # Hinterbacke
          [(s * .055, .118, .055, .034), (s * .080, .070, .075, .030), (s * .084, .030, .092, .024)],         # Arm
          [(s * .050, .205, .118, .012, .7), (s * .058, .217, .112, .009, .7)]]                                # Öhrchen
P = [koerper(K, "Niffler_Fell", .0062, 5, .5, rau=.002)]
# Schnabelnase: breit und flach, vorn aufgeworfen, eine Kerbe in der Mitte
bm = bmesh.new(); RG = []; n = 20; Q = [(.150, .163, .020, .020), (.185, .160, .026, .019), (.212, .155, .031, .015), (.236, .153, .036, .0125), (.252, .155, .037, .0115), (.262, .158, .031, .009), (.267, .160, .018, .005)]
for z, y, b, h in Q: RG.append([bm.verts.new(V(math.cos(a) * b, y + math.sin(a) * h * (1 if math.sin(a) > 0 else .7) - .003 * (abs(math.cos(a)) ** 3) + (.0035 * math.exp(-(math.cos(a) / .3) ** 2) * -1 if math.sin(a) > 0 else 0), z)) for a in [2 * math.pi * i / n for i in range(n)]])
for A, B in zip(RG, RG[1:]):
    for i in range(n): bm.faces.new((A[i], A[(i + 1) % n], B[(i + 1) % n], B[i]))
bm.faces.new(RG[-1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("sn", bm, "Niffler_Haut"); smooth_by_angle(o, 80); P.append(o)
def kugel(c, r, mat, sc=(1, 1, 1)):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=3, radius=r); bmesh.ops.scale(bm, vec=Vector((sc[0], sc[2], sc[1])), verts=bm.verts); bmesh.ops.translate(bm, vec=V(*c), verts=bm.verts); o = obj("k", bm, mat)
    for p in o.data.polygons: p.use_smooth = True
    P.append(o)
for s in (-1, 1):
    kugel((s * .012, .1635, .247), .0032, "Niffler_Auge", (1, .7, 1))                  # Nasenlöcher
    kugel((s * .043, .186, .165), .0088, "Niffler_Auge")                               # Knopfaugen
    for (x, z, w, l, vorn) in ((.084, .100, .017, .021, 1), (.080, -.082, .020, .034, 0)):
        kugel((s * x, .012, z), 1, "Niffler_Haut", (w, .0105, l))
        for k in range(4 if vorn else 3):
            m = 3 if vorn else 2; a = (k - m / 2) * .36; q = V(s * x + math.sin(a) * (w + .006), .010, z + math.cos(a) * (l + .002)); p2 = V(s * x + math.sin(a) * (w + .026), .003, z + math.cos(a) * (l + (.024 if vorn else .016)))
            P.append(tube("kr", [(q.x, q.z, -q.y), ((q.x + p2.x) / 2, .013, -(q.y + p2.y) / 2), (p2.x, p2.z, -p2.y)], .0032, "Niffler_Kralle", 6, False))
join(P, "Niffler")
# Beute, die nicht schon irgendwo als Modell existiert: Siegelring, Vertrauensschüler-Abzeichen, Kristallkugelständer-Löffel
P = [lathe("r", (0, 0, 0), [(.0100, -.0028), (.0118, -.0026), (.0122, 0), (.0118, .0026), (.0100, .0028), (.0098, 0), (.0100, -.0028)], "Gold", 32)]
P[0].rotation_euler[0] = math.pi / 2; P[0].location = V(0, .012, 0)
P.append(box("p", (0, .0255, 0), (.013, .0045, .011), "Gold", .0012)); P.append(box("s", (0, .0282, 0), (.0095, .0016, .0080), "Smaragd", .0005)); join(P, "Siegelring")
pts = [(0, .030), (.020, .034), (.026, .018), (.024, -.006), (.014, -.024), (0, -.034)]; U = pts + [(-x, y) for x, y in pts[-2:0:-1]]
bm = bmesh.new(); a = [bm.verts.new(V(x, y + .036, 0)) for x, y in U]; b = [bm.verts.new(V(x, y + .036, .004)) for x, y in U]
bm.faces.new(a[::-1]); bm.faces.new(b)
for i in range(len(U)): j = (i + 1) % len(U); bm.faces.new((a[i], a[j], b[j], b[i]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("ab", bm, "Gold"); bevel(o, .0012); P = [o]
c = [(x * .8, .036 + y * .8) for x, y in U]; bm = bmesh.new(); bm.faces.new([bm.verts.new(V(x, y, .0046)) for x, y in c]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); P.append(obj("rot", bm, "Email_Rot"))
P.append(tube("P", [(-.007, .018, .0055), (-.007, .054, .0055), (.004, .054, .0055), (.0085, .047, .0055), (.004, .039, .0055), (-.006, .039, .0055)], .0018, "Gold", 8, False)); join(P, "Abzeichen_P")
# Loch in der Wand (Wand bei z = 0, 0,30 breit): herausgebrochene Steine, dahinter schwarz, ein paar Krümel davor
import random; random.seed(4); R = random.uniform; P = []
bm = bmesh.new(); bm.faces.new([bm.verts.new(V(math.cos(a) * .135, max(0, math.sin(a)) * .20, .012)) for a in [math.pi * i / 20 for i in range(21)]]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); P.append(obj("sw", bm, "Schwarz"))
for i in range(11):
    a = math.pi * (i + .5) / 11; r = R(.150, .165); b = box("st", (0, 0, 0), (R(.052, .070), R(.044, .062), R(.05, .075)), "Stein_Bruch", .009); b.rotation_euler[1] = -a + math.pi / 2 + R(-.15, .15); b.location = V(math.cos(a) * r, math.sin(a) * r * 1.32 + .004, .022); P.append(b)
for i in range(13):
    t = R(.008, .024); b = box("kr", (R(-.22, .22), t * .4, R(.07, .26)), (t * 1.3, t, t), "Stein_Bruch", .003); b.rotation_euler = (R(-.3, .3), R(-.3, .3), R(0, 3)); P.append(b)
join(P, "Nifflerloch")
export(OUT)
