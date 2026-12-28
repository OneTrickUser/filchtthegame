# Butterbier: Glaskrug mit Henkel, Füllung und Schaumkrone (einzeln, damit der Pegel sinken kann), rundes Tablett → assets/env/krug.glb. Boden y = 0.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
D = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(D, "..", "assets", "env", "krug.glb")
pi = math.pi; S = math.sin; C = math.cos
L = lambda c, p, m, s=36: lathe("l", c, p, m, s)
# Krug 0,125 hoch, außen r .046, zehn senkrechte Facetten
L((0, 0, 0), [(0, 0), (.040, 0), (.046, .004), (.047, .012), (.0455, .020), (.0455, .112), (.047, .119), (.0465, .124), (.0430, .125), (.0418, .118), (.0412, .016), (0, .013)], "Glas_Krug", 40)
for i in range(10):
    a = i * pi / 5; o = box("f", (S(a) * .0462, .064, C(a) * .0462), (.018, .070, .0035), "Glas_Krug", .0016, a)
tube("h", [(.044, .104, 0), (.066, .106, 0), (.080, .094, 0), (.083, .066, 0), (.077, .040, 0), (.062, .029, 0), (.044, .031, 0)], .0062, "Glas_Krug", 14)
prop("Bierkrug")
L((0, 0, 0), [(0, 0), (.0405, 0), (.0408, 1.0), (0, 1.0)], "Butterbier", 32); prop("Bierkrug_Fuellung")          # Höhe 1, wird im Spiel gestaucht
bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=40, v_segments=20, radius=1)
for v in bm.verts:
    p = v.co.copy(); n = 1 + .10 * noise.noise(p * 3.1) + .05 * noise.noise(p * 7.3); v.co = V(p.x * .0412 * (n if p.z > .1 else 1), max(-.004, p.z * .017 * n), p.y * .0412 * (n if p.z > .1 else 1))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); smooth_by_angle(obj("s", bm, "Bierschaum"), 80); prop("Bierkrug_Schaum")
# Tablett 0,44 mit Rand und zwei Griffen
L((0, 0, 0), [(0, 0), (.190, 0), (.214, .006), (.222, .022), (.226, .023), (.227, .019), (.219, .004), (.194, -.005), (0, -.005)], "Zinn", 56)
L((0, .0005, 0), [(.100, 0), (.102, .0012), (.106, .0012), (.108, 0)], "Zinn", 56); L((0, .0005, 0), [(.176, 0), (.178, .0012), (.181, .0012), (.183, 0)], "Zinn", 56)
for s in (-1, 1): tube("g", [(s * .218, .016, -.045), (s * .245, .030, -.036), (s * .254, .034, 0), (s * .245, .030, .036), (s * .218, .016, .045)], .0055, "Zinn", 12)
prop("Tablett_Rund")
export(OUT)
