# Letzte Kleinteile → assets/env/rest.glb: Zauberstab, Kettenglied, Mauerriss, Pergamente, Schläfer unter der Decke
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise, Vector
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "rest.glb")
random.seed(41); R_ = random.uniform
def netz(nm, nx, nz, f, m, dick=0.0):
    bm = bmesh.new(); vs = [[bm.verts.new(V(*f(i / nx, j / nz))) for i in range(nx + 1)] for j in range(nz + 1)]
    for j in range(nz):
        for i in range(nx): bm.faces.new((vs[j][i], vs[j][i + 1], vs[j + 1][i + 1], vs[j + 1][i]))
    bm.normal_update(); bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:]); o = obj(nm, bm, m); smooth_by_angle(o, 60)
    if dick: md = o.modifiers.new("d", "SOLIDIFY"); md.thickness = dick
    return o
# Zauberstab (Ursprung = Mitte, Spitze +y): gedrechselter Griff, knorriger Schaft
lathe("z", (0, -0.17, 0), [(0, 0), (0.008, 0.001), (0.0115, 0.006), (0.0095, 0.012), (0.0125, 0.018), (0.0115, 0.045), (0.0135, 0.06), (0.0115, 0.075), (0.0135, 0.088), (0.009, 0.095), (0.0125, 0.101), (0.0085, 0.108), (0.0075, 0.15), (0.0085, 0.158), (0.007, 0.166), (0.006, 0.24), (0.0067, 0.248), (0.0052, 0.256), (0.0036, 0.335), (0, 0.34)], "Holz_Dunkel", 14); prop("Zauberstab")
# Kettenglied: längliche Öse, liegt in der xy-Ebene, Länge entlang x
P = [(math.cos(a) * 0.036 + (0.042 if math.cos(a) > 0 else -0.042), math.sin(a) * 0.04, 0) for a in [2 * math.pi * (i + 0.5) / 20 for i in range(20)]]; tube("g", P + P[:2], 0.0115, "Eisen", 9); prop("Kettenglied")
# Mauerriss (Wand = x 0, sichtbar von +x): zackige dunkle Spalte mit hellen Bruchkanten und Ästen
def riss(p, b0):
    n = len(p) - 1
    for i in range(n):
        (y0, z0), (y1, z1) = p[i], p[i + 1]; w0 = b0 * math.sin(math.pi * (i + 0.25) / (n + 0.5)) + 0.004; w1 = b0 * math.sin(math.pi * (i + 1.25) / (n + 0.5)) + 0.004
        for d, m, x in ((1.0, "Russ", 0.012), (2.1, "Stein_Hell", 0.006)):
            bm = bmesh.new(); f = [bm.verts.new(V(x, y, z)) for y, z in ((y0, z0 - w0 * d), (y0, z0 + w0 * d), (y1, z1 + w1 * d), (y1, z1 - w1 * d))]; bm.faces.new(f); bm.normal_update()
            if bm.faces[:] and next(iter(bm.faces)).normal.x < 0: bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
            obj("r", bm, m)
def zack(y, z, dy, dz, n): out = [(y, z)]; [out.append((y + dy * (i + 1) / n + R_(-0.02, 0.02), z + dz * (i + 1) / n + (0.07 if i % 2 else -0.07) * R_(0.5, 1.3))) for i in range(n)]; return out
hp = zack(-0.95, 0.05, 1.9, -0.1, 13); riss(hp, 0.034)
for k, dz in ((3, 0.5), (6, -0.55), (9, 0.4), (10, -0.3)): riss(zack(hp[k][0], hp[k][1], R_(0.2, 0.35), dz, 5), 0.014)
prop("Mauerriss")
# Pergamente: zwei gewellte Bögen und ein aufgerolltes Ende
for k in range(2):
    a = 0.3 * k; ca, sa = math.cos(a), math.sin(a)
    def f(u, v, k=k): x = (u - 0.5) * 0.32; z = (v - 0.5) * 0.22; y = 0.008 + k * 0.012 + 0.008 * math.sin(u * 5 + k * 2) * math.cos(v * 4) + 0.055 * max(0, u - 0.82) ** 1.2 * 4 + 0.03 * max(0, 0.12 - u) * 5; return (x * ca - z * sa, y, x * sa + z * ca)
    netz("p", 22, 14, f, "Papier", 0.002)
prop("Pergamente")
# Schläfer: Körper unter der Decke, Kopfende = -x, Ursprung = Matratze, 1,45 m lang
def decke(u, v):
    x = -0.55 + u * 1.45; z = (v - 0.5) * 0.98; r = abs(z)
    koerper = 0.23 * math.exp(-(z / 0.24) ** 4) * (0.8 + 0.35 * math.exp(-((x + 0.3) / 0.22) ** 2) + 0.22 * math.exp(-((x - 0.42) / 0.16) ** 2)) * min(1, max(0, (0.93 - x) / 0.12)) ** 0.5 * min(1, max(0, (x + 0.55) / 0.2)) ** 0.5
    y = 0.03 + koerper + 0.013 * noise.noise(Vector((x * 7, z * 9, 1))) + 0.012 * math.sin((x * 1.4 + z * 2.2) * 9) * min(1, r / 0.2); return (x, y - 0.10 * max(0, r - 0.42) * 4, z)
netz("d", 60, 40, decke, "Stoff_Haus", 0.02); prop("Schlaefer")
export(OUT)
