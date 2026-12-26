# Schlosshof + Korridor des Hauptspiels in HD → world/castle_hd.glb. Maße exakt wie world/castle.json (Kollision/Spiel bleiben 1:1).
# Alle Teile werden am Ende je Zone und Material zusammengefasst. Zone „k_…“ = blockt die Kamera.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
import benv
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "world", "castle_hd.glb")
random.seed(21)
SEEN = set(); GRP = {}
def zone(name):
    # alles seit dem letzten Aufruf gehört zur Zone „name“
    for o in list(SC.collection.objects):
        if o.type == "MESH" and o.name not in SEEN:
            SEEN.add(o.name); GRP.setdefault((name, o.data.materials[0].name if o.data.materials else "x"), []).append(o)
SW = "Aussenwand"
def round_arch(w, h, n=14):
    r = w / 2; s = h - r
    return [(-r, 0), (-r, s)] + [(-r * math.cos(math.pi * i / n), s + r * math.sin(math.pi * i / n)) for i in range(1, n)] + [(r, s), (r, 0)]
def rcut(base, axis, w, h, depth): return prism("cut", base, axis, round_arch(w, h), depth, None, CUT)
def frame_arch(name, base, axis, w, h, tw, depth, mat="Trim"):
    # Bogen aus einzelnen Keilsteinen + Gewändequader
    u, nrm = plane_frame(axis); r = w / 2; s = h - r; ns = max(9, int(math.pi * (r + tw / 2) / 0.36)) | 1
    for i in range(ns):
        a0 = math.pi * i / ns + 0.012; a1 = math.pi * (i + 1) / ns - 0.012; R1 = r + tw + (0.07 if i == ns // 2 else random.uniform(-0.012, 0.012)); R0 = r - (0.03 if i == ns // 2 else 0)
        pts = [(-math.cos(a0) * R0, s + math.sin(a0) * R0), (-math.cos(a0) * R1, s + math.sin(a0) * R1), (-math.cos((a0 + a1) / 2) * R1, s + math.sin((a0 + a1) / 2) * R1), (-math.cos(a1) * R1, s + math.sin(a1) * R1), (-math.cos(a1) * R0, s + math.sin(a1) * R0), (-math.cos((a0 + a1) / 2) * R0, s + math.sin((a0 + a1) / 2) * R0)]
        bevel(prism(name + "_k%d" % i, base, axis, pts, depth * (1.18 if i == ns // 2 else random.uniform(0.97, 1.04)), mat), 0.014, 1)
    nq = max(2, round(s / 0.42)); hq = s / nq
    for sx in (-1, 1):
        for k in range(nq):
            ww = tw + (0.13 if k % 2 == 0 else 0.0); c = Vector(base) + u * sx * (r + ww / 2) + Vector((0, hq * (k + 0.5), 0))
            sz = (ww, hq - 0.018, depth) if axis == "z" else (depth, hq - 0.018, ww); box(name + "_q%d%d" % (sx, k), (c.x, c.y, c.z), sz, mat, 0.014)
def ledge(name, c, L, axis, prof, mat="Trim"):
    # Gesimsprofil entlang x oder z; prof = [(raus, hoch)...]; c = Punkt auf der Wandfläche, out = Richtung (+1/-1)
    ax, out = axis
    bm = bmesh.new(); ends = []
    for t in (-L / 2, L / 2):
        ends.append([bm.verts.new(V(c[0] + t, c[1] + h, c[2] + out * d) if ax == "x" else V(c[0] + out * d, c[1] + h, c[2] + t)) for d, h in prof])
    n = len(prof)
    for i in range(n): bm.faces.new((ends[0][i], ends[0][(i + 1) % n], ends[1][(i + 1) % n], ends[1][i]))
    bm.faces.new(ends[0][::-1]); bm.faces.new(ends[1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return obj(name, bm, mat)
CORN = [(-0.05, 0), (0.05, 0), (0.09, 0.07), (0.22, 0.16), (0.26, 0.18), (0.26, 0.3), (-0.05, 0.36)]
SOCK = [(-0.02, 0), (0.12, 0), (0.12, 0.0), (0.12, 1.86), (0.0, 2.02), (-0.02, 2.02)]
def saddle(name, x0, x1, z0, z1, y0, ridge, along, over=0.45, mat="Dach", gable=SW):
    # Satteldach mit Dicke, Firstziegeln und Giebeln
    bm = bmesh.new()
    if along == "x":
        m = (z0 + z1) / 2; A = [(x0, y0, z0 - over), (x1, y0, z0 - over), (x1, ridge, m), (x0, ridge, m)]; B = [(x1, y0, z1 + over), (x0, y0, z1 + over), (x0, ridge, m), (x1, ridge, m)]
        G = [[(x0 + 0.3, y0, z0), (x0 + 0.3, y0, z1), (x0 + 0.3, ridge - 0.25, m)], [(x1 - 0.3, y0, z0), (x1 - 0.3, y0, z1), (x1 - 0.3, ridge - 0.25, m)]]
    else:
        m = (x0 + x1) / 2; A = [(x0 - over, y0, z1), (x0 - over, y0, z0), (m, ridge, z0), (m, ridge, z1)]; B = [(x1 + over, y0, z0), (x1 + over, y0, z1), (m, ridge, z1), (m, ridge, z0)]
        G = [[(x0, y0, z0 + 0.3), (x1, y0, z0 + 0.3), (m, ridge - 0.25, z0 + 0.3)], [(x0, y0, z1 - 0.3), (x1, y0, z1 - 0.3), (m, ridge - 0.25, z1 - 0.3)]]
    for q in (A, B): bm.faces.new([bm.verts.new(V(*p)) for p in q])
    o = obj(name, bm, mat); so = o.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.22; so.offset = 0; bake(o)
    for i, g in enumerate(G):
        bm = bmesh.new(); bm.faces.new([bm.verts.new(V(*p)) for p in g]); go = obj(name + "_G%d" % i, bm, gable); so = go.modifiers.new("s", "SOLIDIFY"); so.thickness = 0.5; so.offset = 0; bake(go)
    L = (x1 - x0) if along == "x" else (z1 - z0); n = int(L / 0.5)
    for k in range(n):
        t = (k + 0.5) / n; p = (x0 + (x1 - x0) * t, ridge + 0.06, (z0 + z1) / 2) if along == "x" else ((x0 + x1) / 2, ridge + 0.06, z0 + (z1 - z0) * t)
        box(name + "_F%d" % k, p, (0.47, 0.2, 0.34) if along == "x" else (0.34, 0.2, 0.47), mat, 0.04)
def rtower(name, x, z, r, h, rh, plinth=True, nwin=6, seg=40, lit=0.5, face=None):
    cyl(name, (x, 0, z), r, h, SW, seg)
    if plinth: lathe(name + "_S", (x, 0, z), [(r + 0.16, 0), (r + 0.16, 1.86), (r, 2.02), (r - 0.1, 2.02)], "Sockel", seg)
    lathe(name + "_G1", (x, h * 0.55, z), [(r - 0.05, 0), (r + 0.1, 0.05), (r + 0.1, 0.2), (r - 0.05, 0.26)], "Trim", seg)
    # auskragender Kranz mit Konsolen
    lathe(name + "_G2", (x, h - 1.0, z), [(r - 0.05, 0.25), (r + 0.3, 0.55), (r + 0.34, 0.6), (r + 0.34, 1.02), (r - 0.05, 1.02)], "Trim", seg)
    nc = int(2 * math.pi * r / 0.75)
    for k in range(nc):
        a = 2 * math.pi * k / nc; o = box(name + "_K%d" % k, (x + math.cos(a) * (r + 0.12), h - 0.78, z + math.sin(a) * (r + 0.12)), (0.32, 0.4, 0.2), "Trim", 0.03); o.rotation_euler = (0, 0, -a)
    lathe(name + "_D", (x, h, z), [(r + 0.62, -0.06), (r + 0.6, 0.1), (r * 0.78, rh * 0.3), (r * 0.42, rh * 0.62), (0.1, rh * 0.98), (0.0, rh)], "Dach", seg)
    cyl(name + "_Sp", (x, h + rh - 0.15, z), 0.05, 1.3, "Eisen", 8); lathe(name + "_Ku", (x, h + rh + 0.55, z), [(0, 0), (0.13, 0.05), (0.17, 0.17), (0.13, 0.29), (0, 0.34)], "Gold", 12)
    for k in range(nwin):
        a = face[k] if face else 2 * math.pi * (k + 0.5) / nwin; y = h * (0.38 + 0.3 * (k % 2)) + (0.4 if h < 18 else 0); li = random.random() < lit
        gl = prism(name + "_W%d" % k, (0, 0, 0), "z", round_arch(0.62, 1.5), 0.1, "Glas_Warm" if li else "Glas_Dunkel", uv=True); gl.rotation_euler = (0, 0, -a + math.pi / 2); gl.location = V(x + math.cos(a) * (r + 0.0), y, z + math.sin(a) * (r + 0.0))
        for w2, h2, mt in ((0.94, 1.68, "Trim"),):
            fr = prism(name + "_R%d" % k, (0, -0.08, 0), "z", round_arch(w2, h2), 0.3, mt); subtract(fr, [prism("cut", (0, 0, 0), "z", round_arch(0.62, 1.5), 1.0, None, CUT)]); fr.rotation_euler = (0, 0, -a + math.pi / 2); fr.location = V(x + math.cos(a) * (r + 0.02), y, z + math.sin(a) * (r + 0.02))
def cwin(name, base, axis, out, w, h, glass, T=2.0):
    # Rundbogenfenster in einer Wand: Glas zurückgesetzt, Kreuz, Rahmen, Sims. base auf der Wandfläche
    u, nrm = plane_frame(axis); b = Vector(base); inn = b - nrm * out * 0.32
    prism(name + "_g", tuple(inn), axis, round_arch(w, h), 0.03, glass, uv=True)
    for (du, y, sw, sh) in ((0, h / 2, 0.07, h - 0.04), (0, h * 0.38, w, 0.07), (0, h * 0.66, w, 0.05)):
        c = inn + nrm * out * 0.03 + Vector((0, y, 0)); box(name + "_s%.1f%.1f" % (y, sw), tuple(c), (sw, sh, 0.07) if axis == "z" else (0.07, sh, sw), "Trim", 0.01)
    frame_arch(name + "_f", tuple(b + nrm * out * 0.0), axis, w, h, 0.2, 0.2)
    c = b + nrm * out * 0.08 - Vector((0, 0.07, 0)); box(name + "_b", tuple(c), (w + 0.66, 0.15, 0.36) if axis == "z" else (0.36, 0.15, w + 0.66), "Trim", 0.025)
    return rcut(tuple(b - nrm * out * 0.0), axis, w, h, 0.9)
def cdoor(name, base, axis, out, w, h):
    u, nrm = plane_frame(axis); b = Vector(base); inn = b - nrm * out * 0.22
    # Bretter
    nb = int(w / 0.2); leaf = prism(name + "_blatt", tuple(inn), axis, round_arch(w, h), 0.1, "Holz_Tuer")
    subtract(leaf, [rect_cut(tuple(inn + u * (-w / 2 + w * k / nb) + nrm * out * 0.05 + Vector((0, h / 2, 0))), (0.014, h, 0.03) if axis == "z" else (0.03, h, 0.014)) for k in range(1, nb)])
    f = inn + nrm * out * 0.065
    for sx in (-1, 1):
        for y in (0.45, (h - w / 2) * 0.62, h - w / 2 - 0.05):
            c = f + u * sx * w * 0.26 + Vector((0, y, 0)); box(name + "_b%d%.1f" % (sx, y), tuple(c), (w * 0.44, 0.075, 0.025) if axis == "z" else (0.025, 0.075, w * 0.44), "Eisen", 0.006)
            c = f + u * sx * w * 0.045 + Vector((0, y, 0)); box(name + "_e%d%.1f" % (sx, y), tuple(c), (0.05, 0.15, 0.03) if axis == "z" else (0.03, 0.15, 0.05), "Eisen", 0.01)
            for q in range(4):
                c = f + u * sx * w * (0.1 + 0.1 * q) + nrm * out * 0.018 + Vector((0, y, 0)); s = cyl(name + "_n", (0, 0, 0), 0.02, 0.02, "Eisen", 8); s.rotation_euler = (math.pi / 2, 0, 0) if axis == "z" else (0, math.pi / 2, 0); s.location = V(*c)
        c = f + u * sx * 0.16 + nrm * out * 0.03 + Vector((0, 1.05, 0)); bpy.ops.mesh.primitive_torus_add(major_radius=0.085, minor_radius=0.013, major_segments=20, minor_segments=8); t = bpy.context.object; t.data.materials.append(M("Eisen")); t.rotation_euler = (math.pi / 2, 0, 0) if axis == "z" else (0, math.pi / 2, 0); t.location = V(*c); smooth_by_angle(t, 60); t.name = name + "_ring%d" % sx
    c = f + Vector((0, h / 2, 0)); box(name + "_m", tuple(c), (0.05, h * 0.98, 0.03) if axis == "z" else (0.03, h * 0.98, 0.05), "Holz_Tuer", 0.008)
    frame_arch(name + "_f", tuple(b), axis, w, h, 0.34, 0.34)
    c = b + nrm * out * 0.1 + Vector((0, 0.03, 0)); box(name + "_st", tuple(c), (w + 0.5, 0.06, 0.7) if axis == "z" else (0.7, 0.06, w + 0.5), "Trim", 0.02)
    return rcut(tuple(b), axis, w, h, 0.9)
def wall(name, c, s, cuts):
    o = box(name, c, s, SW, 0.0); return subtract(o, cuts)

# ============================ HOF: Boden ============================
bm = bmesh.new(); col = bm.loops.layers.color.new("Col"); N = 96
vs = [[bm.verts.new(V(-22.5 + 45 * i / N, 0, -22 + 44.5 * j / N)) for i in range(N + 1)] for j in range(N + 1)]
def snow(x, z):
    d = min(20 - abs(x), 20 - abs(z)); s = max(0, 1 - d / 5) + 0.35; p = min(abs(x) - 2.6 + 0.5 * math.sin(z * 0.4), 99); s = min(s, 0.25 + max(0, p) / 3)
    if 14.2 > x > 1.8 and 14.2 > z > -2.2: s = 0.8
    return max(0, min(1, s * (0.75 + 0.35 * (0.5 + 0.5 * math.sin(x * 1.7 + math.sin(z * 0.9) * 2) * math.sin(z * 1.3 + x * 0.4)))))
for j in range(N):
    for i in range(N):
        f = bm.faces.new((vs[j][i], vs[j + 1][i], vs[j + 1][i + 1], vs[j][i + 1]))
        for l in f.loops: l[col] = (snow(l.vert.co.x, -l.vert.co.y), 0, 0, 1)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("Boden", bm, "Pflaster")
if o.data.polygons[0].normal.z < 0: o.data.flip_normals()
zone("k_boden")

# ============================ HOF: Mauern ============================
lit = lambda p=0.5: "Glas_Warm" if random.random() < p else "Glas_Dunkel"
# Süd
cuts = [cdoor("TS%d" % i, (x, 0, 20), "z", -1, 2.6, 3.6) for i, x in enumerate((-12, -4, 4, 12))]
cuts += [cwin("FS%d" % i, (x, 4.4, 20), "z", -1, 1.2, 2.4, lit()) for i, x in enumerate((-16, -8, 0, 8, 16))]
wall("MS", (0, 4, 21), (44, 8, 2), cuts)
# West (Türen auf der Terrasse beginnen auf Terrassenhöhe)
cuts = [cdoor("TW0", (-20, 1.2, -12), "x", 1, 2.4, 3.0), cdoor("TW1", (-20, 0, 12), "x", 1, 2.6, 3.6)]
cuts += [cwin("FW%d" % i, (-20, 4.75 if z == -8 or z == -16 else 4.4, z), "x", 1, 1.2, 2.4, lit()) for i, z in enumerate((-16, -8, 0, 8, 16))]
wall("MW", (-21, 4, 0), (2, 8, 40), cuts)
# Ost
cuts = [cdoor("TO%d" % i, (20, 0, z), "x", -1, 2.6, 3.6) for i, z in enumerate((-14, -6, 14))]
cuts += [cwin("FO%d" % i, (20, 4.4, z), "x", -1, 1.2, 2.4, lit()) for i, z in enumerate((-16, -8, 16))]
wall("MO", (21, 4, 0), (2, 8, 40), cuts)
# Nord unten mit großem Tor (6 m breit wie die Kollision), darüber der Oberbau
wall("MN", (0, 4, -21), (44, 8, 2), [rcut((0, -0.01, -21), "z", 6.0, 5.4, 3.0)])
frame_arch("Tor", (0, 0, -20.02), "z", 6.0, 5.4, 0.55, 0.5)
box("Torboden", (0, -0.09, -21.5), (6, 0.2, 3.2), "Platten", 0.0)
wall("Tordecke", (0, 6.5, -22.5), (12, 3, 1.2), [rcut((0, -0.01, -22.5), "z", 6.0, 5.4, 3.0)])
cuts = [cwin("FN%d" % i, (x, 10.5, -23), "z", 1, 1.4, 2.8, lit(0.7)) for i, x in enumerate((-16, -8, 8, 16))]
CIRC = [(math.cos(a) * 1.7, math.sin(a) * 1.7) for a in [i * math.pi / 20 for i in range(40)]]
cuts.append(prism("cut", (0, 12.0, -23), "z", CIRC, 0.9, None, CUT))
wall("MN2", (0, 11.5, -24), (46, 7.2, 2), cuts)
prism("Rosette_g", (0, 12.0, -23.3), "z", CIRC, 0.03, "Glas_Rosette", uv=True)
rr = prism("Rosette_f", (0, 12.0, -22.96), "z", [(x * 1.22, y * 1.22) for x, y in CIRC], 0.34, "Trim"); subtract(rr, [prism("cut", (0, 12.0, -23), "z", CIRC, 1.2, None, CUT)]); bevel(rr, 0.04)
for k in range(12):
    a = k * math.pi / 6; sp = box("Ro%d" % k, (math.cos(a) * 1.05, 12.0 + math.sin(a) * 1.05, -23.2), (1.3, 0.07, 0.12), "Trim", 0.01); sp.rotation_euler = (0, a, 0)
    sp.rotation_euler = (0, -a, 0)
r1 = prism("Ro_i", (0, 12.0, -23.18), "z", [(x * 0.3, y * 0.3) for x, y in CIRC], 0.14, "Trim"); subtract(r1, [prism("cut", (0, 12.0, -23.2), "z", [(x * 0.21, y * 0.21) for x, y in CIRC], 1, None, CUT)])
# Strebepfeiler Nord + Portalgiebel
for x in (-19, -14, -10, -6.2, 6.2, 10, 14, 19):
    if abs(x) > 7: box("St%d" % x, (x, 9.6, -22.7), (0.9, 5.6, 0.9), SW, 0.04); box("StK%d" % x, (x, 12.55, -22.62), (1.02, 0.5, 1.1), "Trim", 0.08)
zone("k_mauer")
# Sockel, Gesimse, Zinnen
def plinth_x(z, out, segs):
    for i, (a, b) in enumerate(segs): ledge("So%.0f_%d" % (z, i), ((a + b) / 2, 0, z), b - a, ("x", out), SOCK, "Sockel")
def plinth_z(x, out, segs):
    for i, (a, b) in enumerate(segs): ledge("Sz%.0f_%d" % (x, i), (x, 0, (a + b) / 2), b - a, ("z", out), SOCK, "Sockel")
def gaps(a, b, doors, hw):
    out = []; p = a
    for d in sorted(doors): out.append((p, d - hw)); p = d + hw
    return out + [(p, b)]
plinth_x(20, -1, gaps(-20, 20, (-12, -4, 4, 12), 1.68)); plinth_x(-20, 1, [(-20, -3.62), (3.62, 20)])
plinth_z(-20, 1, gaps(4, 20, (12,), 1.68)); plinth_z(20, -1, gaps(-20, 20, (-14, -6, 14), 1.68))
for nm, c, L, ax in (("a", (0, 7.55, 20), 40, ("x", -1)), ("b", (0, 7.55, -20), 40, ("x", 1)), ("c", (-20, 7.55, 0), 40, ("z", 1)), ("d", (20, 7.55, 0), 40, ("z", -1)), ("e", (0, 14.75, -23), 46, ("x", 1)), ("f", (0, 9.6, -23), 46, ("x", 1))): ledge("G" + nm, c, L, ax, CORN)
for i in range(39):
    t = -19 + i
    for (p, s) in (((t, 7.42, 19.88), (0.2, 0.3, 0.26)), ((t, 7.42, -19.88), (0.2, 0.3, 0.26)), ((-19.88, 7.42, t), (0.26, 0.3, 0.2)), ((19.88, 7.42, t), (0.26, 0.3, 0.2))): box("Ko", p, s, "Trim", 0.03)
merlons("ZS", (-20, 0, 20.3), (20, 0, 20.3), 8.0, 0.5, 0.95, 0.75, 0.5, SW); merlons("ZW", (-20.3, 0, -20), (-20.3, 0, 20), 8.0, 0.5, 0.95, 0.75, 0.5, SW); merlons("ZO", (20.3, 0, -20), (20.3, 0, 20), 8.0, 0.5, 0.95, 0.75, 0.5, SW); merlons("ZN", (-20, 0, -20.3), (20, 0, -20.3), 8.0, 0.5, 0.95, 0.75, 0.5, SW)
zone("hof_zier")
# Flügelbauten + Dächer
saddle("DS", -22, 22, 22, 31, 8.4, 14.0, "x"); saddle("DW", -31, -22, -24, 24, 8.4, 14.0, "z"); saddle("DO", 22, 31, -24, 24, 8.4, 14.0, "z")
box("BS", (0, 4.2, 26.5), (44, 8.4, 9), SW, 0); box("BW", (-26.5, 4.2, 0), (9, 8.4, 48), SW, 0); box("BO", (26.5, 4.2, 0), (9, 8.4, 48), SW, 0)
box("BN", (0, 7.4, -46), (46, 14.8, 43), SW, 0) if False else None
for x in (-14, 14): box("BNs%d" % x, (x * 1.05, 7.4, -31), (17, 14.8, 12), SW, 0)
box("BNm", (0, 11.6, -31), (14, 6.6, 12), SW, 0)
saddle("DN", -23.4, 23.4, -37, -23, 15.05, 23.5, "x")
saddle("DN2", -5.6, 5.6, -63.5, -36, 8.6, 14.5, "z"); box("BN2a", (-5.2, 4.3, -49.5), (0.6, 8.6, 28), SW, 0)
# Gauben
for x in (-15, -7.5, 7.5, 15):
    box("Ga%d" % x, (x, 17.6, -25.2), (1.5, 1.9, 2.0), SW, 0.02); prism("Gg%d" % x, (x, 16.9, -24.18), "z", round_arch(0.8, 1.4), 0.05, lit(0.6), uv=True)
    for sx in (-1, 1): q = box("Gd%d%d" % (x, sx), (x + sx * 0.52, 18.95, -25.1), (1.3, 0.12, 2.5), "Dach", 0.02); q.rotation_euler = (0, sx * 0.75, 0)
# Schornsteine
for (x, y, z) in ((-19, 21.5, -28), (4, 24.3, -30.5), (18, 21.8, -32), (-26.5, 14.2, 12), (26.5, 14.2, -14), (10, 14.2, 26.5)):
    box("Sc", (x, y, z), (0.9, 3.2, 0.9), "Ziegel", 0.03); box("Sk", (x, y + 1.65, z), (1.15, 0.22, 1.15), "Trim", 0.03)
    for dx in (-0.22, 0.22): lathe("St", (x + dx, y + 1.75, z), [(0.13, 0), (0.11, 0.5), (0.15, 0.55), (0.08, 0.55)], "Ziegel", 10)
zone("k_bau")
# Türme (Maße aus castle.json)
q = math.pi / 4
for nm, x, z, r, h, rh, f in (("SW", -21.5, 21.5, 2.75, 14, 6.5, (-q - 0.4, -q + 0.4, -q)), ("SO", 21.5, 21.5, 2.75, 14, 6.5, (-3 * q - 0.4, -3 * q + 0.4, -3 * q)), ("NW", -21.5, -21.5, 2.75, 16, 7, (q - 0.4, q + 0.4, q)), ("NO", 21.5, -21.5, 2.75, 16, 7, (3 * q - 0.4, 3 * q + 0.4, 3 * q))):
    rtower("T" + nm, x, z, r, h, rh, True, 3, 40, 0.7, f)
for nm, x, z, r, h, rh, f in (("A", -12, -52, 4.1, 30, 11, None), ("B", 14, -60, 3.3, 24, 9, None), ("C", 0, 46, 4.5, 26, 11, None), ("D", -34, 10, 3.3, 20, 8.5, None), ("E", 34, -6, 3.7, 22, 9, None)): rtower("G" + nm, x, z, r, h, rh, False, 8, 40, 0.6)
zone("k_turm")

# ============================ HOF: Terrasse, Garten, Brunnen, Bänke ============================
box("Ter", (-15.06, 0.55, -8), (9.88, 1.1, 24), "Sockel", 0.0); box("TerP", (-15, 1.14, -8), (10.06, 0.12, 24.06), "Platten", 0.025)
for i, (x1, h) in enumerate(((-9.1, 0.9), (-8.2, 0.6), (-7.3, 0.3))):
    x0 = -10.0; box("Tr%d" % i, ((x0 + x1) / 2, h / 2 - 0.05, -1), (x1 - x0 - 0.05, h - 0.1, 5.96), "Sockel", 0.02)
    for k in range(4): box("Tp%d%d" % (i, k), ((x1 - 0.95 + x1) / 2 + 0.01, h - 0.05, -4 + 6 * (k + 0.5) / 4), (0.97, 0.1, 1.485), "Platten", 0.018)
def balus(a, b, y):
    a, b = Vector(a), Vector(b); L = (b - a).length; d = (b - a).normalized(); n = max(2, int(L / 0.42)); hx = abs(d.x) > 0.5
    m = (a + b) / 2; box("Bu", (m.x, y + 0.07, m.z), (L, 0.14, 0.36) if hx else (0.36, 0.14, L), "Trim", 0.02); box("Bo", (m.x, y + 0.72, m.z), (L + 0.06, 0.16, 0.42) if hx else (0.42, 0.16, L + 0.06), "Trim", 0.035)
    for k in range(n):
        p = a + d * L * (k + 0.5) / n; lathe("Bl", (p.x, y + 0.14, p.z), [(0.09, 0), (0.09, 0.05), (0.05, 0.09), (0.085, 0.2), (0.06, 0.34), (0.05, 0.4), (0.09, 0.45), (0.09, 0.5)], "Trim", 10)
    for p in (a, b): box("Bp", (p.x, y + 0.42, p.z), (0.42, 0.86, 0.42), "Trim", 0.03); lathe("Bk", (p.x, y + 0.85, p.z), [(0.12, 0), (0.08, 0.05), (0.17, 0.18), (0.16, 0.3), (0, 0.38)], "Trim", 14)
balus((-10.2, 0, -19.6), (-10.2, 0, -6.2), 1.2); balus((-10.2, 0, 2.2), (-10.2, 0, 3.8), 1.2); balus((-10.6, 0, 3.8), (-19.6, 0, 3.8), 1.2)
zone("k_terrasse")
# Garten
for (c, s) in (((8, 0.09, -2.1), (12.4, 0.18, 0.25)), ((8, 0.09, 14.1), (12.4, 0.18, 0.25)), ((1.9, 0.09, 6), (0.25, 0.18, 16.4)), ((14.1, 0.09, 6), (0.25, 0.18, 16.4))):
    n = int(max(s) / 0.8); lx = s[0] > s[2]
    for k in range(n): t = (k + 0.5) / n - 0.5; box("Kb", (c[0] + (t * s[0] if lx else 0), 0.09, c[2] + (0 if lx else t * s[2])), (s[0] / n - 0.012, 0.18, 0.25) if lx else (0.25, 0.18, s[2] / n - 0.012), "Trim", 0.025)
def sheet(name, x0, x1, z0, z1, y, mat, bump=0.0, step=0.4):
    nx, nz = max(1, int((x1 - x0) / step)), max(1, int((z1 - z0) / step)); bm = bmesh.new()
    g = [[bm.verts.new(V(x0 + (x1 - x0) * i / nx, y + bump * math.sin(i * 1.3) * math.sin(j * 1.7) * (0 < i < nx) * (0 < j < nz), z0 + (z1 - z0) * j / nz)) for i in range(nx + 1)] for j in range(nz + 1)]
    for j in range(nz):
        for i in range(nx): bm.faces.new((g[j][i], g[j + 1][i], g[j + 1][i + 1], g[j][i + 1]))
    o = obj(name, bm, mat)
    if o.data.polygons[0].normal.z < 0: o.data.flip_normals()
    for p in o.data.polygons: p.use_smooth = True
    return o
sheet("Rasen", 2, 14, -2, 14, 0.05, "Rasen", 0.02); sheet("Kies1", 6.95, 9.05, -2, 14, 0.075, "Kies", 0.01); sheet("Kies2", 2, 14, 4.95, 7.05, 0.077, "Kies", 0.01)
zone("garten")
# Sockel des Wasserspeiers in der Mitte
box("Ps0", (8, 0.15, 6), (1.5, 0.3, 1.5), "Trim", 0.04); box("Ps1", (8, 0.7, 6), (1.0, 0.86, 1.0), "Trim", 0.03); box("Ps2", (8, 1.13, 6), (1.14, 0.14, 1.14), "Trim", 0.04)
def meta(name, balls, mat, voxel=0.03, smooth=2, ratio=0.5):
    # balls: (x,y,z, rx,ry,rz[, rot]) in Godot-Koordinaten → zu einer Skulptur verschmolzen
    bm = bmesh.new()
    for b in balls:
        t = bmesh.new(); bmesh.ops.create_icosphere(t, subdivisions=3, radius=1.0); bmesh.ops.scale(t, vec=Vector((b[3], b[5], b[4])), verts=t.verts)
        if len(b) > 6: bmesh.ops.rotate(t, cent=(0, 0, 0), matrix=b[6], verts=t.verts)
        bmesh.ops.translate(t, vec=V(b[0], b[1], b[2]), verts=t.verts); me = bpy.data.meshes.new("t"); t.to_mesh(me); t.free(); bm.from_mesh(me); bpy.data.meshes.remove(me)
    o = obj(name, bm, mat); r = o.modifiers.new("r", "REMESH"); r.mode = "VOXEL"; r.voxel_size = voxel; s = o.modifiers.new("s", "SMOOTH"); s.iterations = smooth; s.factor = 0.5; d = o.modifiers.new("d", "DECIMATE"); d.ratio = ratio; bake(o)
    for p in o.data.polygons: p.use_smooth = True
    return o
RX = lambda a: Matrix.Rotation(a, 3, "X"); RY = lambda a: Matrix.Rotation(a, 3, "Y"); RZ = lambda a: Matrix.Rotation(a, 3, "Z")
# sitzender Wasserspeier mit Flügeln, blickt nach Süden (+z in Godot = -Y in Blender)
B = [(0, 0.42, 0, 0.3, 0.36, 0.3), (0, 0.8, 0.08, 0.25, 0.34, 0.22), (0, 1.15, 0.2, 0.2, 0.19, 0.22), (0, 1.1, 0.42, 0.12, 0.1, 0.16), (0, 1.02, 0.4, 0.09, 0.05, 0.13)]
for s in (-1, 1):
    B += [(s * 0.27, 0.3, 0.12, 0.15, 0.26, 0.24), (s * 0.27, 0.09, 0.36, 0.1, 0.08, 0.2), (s * 0.17, 0.62, 0.3, 0.08, 0.26, 0.09), (s * 0.16, 0.3, 0.4, 0.07, 0.28, 0.07), (s * 0.16, 0.06, 0.46, 0.09, 0.06, 0.13), (s * 0.13, 1.37, 0.1, 0.05, 0.16, 0.04, RX(0.3)), (s * 0.08, 1.24, 0.36, 0.05, 0.04, 0.05)]
    for k in range(6): B.append((s * (0.3 + 0.05 * k), 1.12 - 0.13 * k, -0.24 - 0.03 * k, 0.05, 0.36 - 0.02 * k, 0.09, RY(s * (0.25 + 0.13 * k))))
    B.append((s * 0.3, 1.2, -0.2, 0.17, 0.06, 0.07, RY(-s * 0.5)))
for k in range(7): B.append((0.26 + 0.02 * k, 0.07 + 0.012 * k * k * 0.4, -0.2 + 0.09 * k, 0.05, 0.05, 0.08))
gar = meta("Speier", B, "Skulptur", 0.028, 2, 0.6); gar.location = V(8, 1.2, 6); gar.rotation_euler = (0, 0, -0.5)
def wizard(name, p, yaw, v):
    b = []
    # Robe als Glocke mit Falten
    for k in range(14):
        t = k / 13; r = 0.62 - 0.34 * t ** 0.7; n = 11
        for i in range(n): a = 2 * math.pi * (i + 0.5 * (k % 2)) / n; b.append((math.cos(a) * r * 0.72, 0.12 + 1.35 * t, math.sin(a) * r * 0.62, 0.17 - 0.05 * t, 0.16, 0.15 - 0.04 * t))
        b.append((0, 0.12 + 1.35 * t, 0, r * 0.8, 0.16, r * 0.72))
    b += [(0, 1.55, 0, 0.33, 0.22, 0.24), (0, 1.86, 0.03, 0.13, 0.17, 0.14), (0, 1.62, 0.17, 0.14, 0.26, 0.09), (0, 1.4, 0.2, 0.09, 0.22, 0.07), (0, 1.86, 0.17, 0.028, 0.04, 0.05)]
    for s in (-1, 1): b += [(s * 0.3, 1.5, 0.0, 0.13, 0.13, 0.13), (s * 0.055, 1.91, 0.145, 0.045, 0.02, 0.03)]
    b += [(0.38, 1.28, 0.1, 0.1, 0.26, 0.12, RX(-0.3)), (0.36, 1.1, 0.3, 0.09, 0.09, 0.2), (0.34, 1.12, 0.5, 0.055, 0.055, 0.07)]
    if v == 0: b += [(-0.38, 1.28, 0.1, 0.1, 0.26, 0.12, RX(-0.3)), (-0.3, 1.12, 0.3, 0.1, 0.09, 0.18), (-0.02, 1.14, 0.42, 0.2, 0.05, 0.15), (-0.1, 1.17, 0.42, 0.13, 0.04, 0.14)]
    else: b += [(-0.44, 1.62, 0.06, 0.1, 0.25, 0.11, RY(-0.7)), (-0.6, 1.88, 0.1, 0.08, 0.24, 0.09), (-0.62, 2.12, 0.12, 0.05, 0.07, 0.05)]
    for k in range(9): t = k / 8; b.append((0.05 * t * t * (1 if v else -1), 2.0 + 0.62 * t, -0.02 - 0.16 * t * t, 0.17 * (1 - t) + 0.02, 0.09, 0.17 * (1 - t) + 0.02))
    o = meta(name, b, "Skulptur", 0.03, 3, 0.45)
    parts = [o]
    parts.append(lathe(name + "_Kr", (0, 1.99, 0), [(0.05, 0.03), (0.33, -0.02), (0.35, 0.0), (0.33, 0.02), (0.1, 0.07)], "Skulptur", 22))
    st = cyl(name + "_Stab", (0.34, 0.03, 0.52), 0.028, 2.2, "Skulptur", 8) if v == 0 else cyl(name + "_Stab", (-0.63, 2.1, 0.13), 0.014, 0.5, "Skulptur", 8); parts.append(st)
    if v == 0: parts.append(lathe(name + "_Kn", (0.34, 2.2, 0.52), [(0, 0), (0.08, 0.04), (0.1, 0.11), (0.08, 0.18), (0, 0.22)], "Skulptur", 12))
    for q in parts:
        L = q.location.copy(); R = Matrix.Rotation(-yaw, 3, "Z") if False else Matrix.Rotation(yaw, 3, "Z"); q.location = R @ L + V(*p); q.rotation_euler = (0, 0, yaw)
def pedestal(p, w, h):
    box("Pd0", (p[0], p[1] + 0.08, p[2]), (w, 0.16, w), "Trim", 0.035); box("Pd1", (p[0], p[1] + h / 2, p[2]), (w * 0.8, h - 0.2, w * 0.8), "Trim", 0.03); box("Pd2", (p[0], p[1] + h - 0.08, p[2]), (w * 0.96, 0.16, w * 0.96), "Trim", 0.045)
pedestal((-16, 1.2, -12), 1.4, 1.2); wizard("ZaA", (-16, 2.4, -12), math.pi / 2, 0); pedestal((-16, 1.2, -2), 1.4, 1.2); wizard("ZaB", (-16, 2.4, -2), math.pi / 2, 1); pedestal((16.5, 0, -17), 1.4, 1.2); wizard("ZaC", (16.5, 1.2, -17), -0.75, 1)
zone("k_skulptur")
# Wandbrunnen: halbrundes Becken, Löwenmaske
def basin(prof, mat, z=5.0, xw=20.0, RZ_=2.2, RX_=2.95, n=28):
    bm = bmesh.new(); rows = []
    for i in range(n + 1):
        a = math.pi / 2 + math.pi * i / n; e = lambda v: math.copysign(abs(v) ** 0.72, v)
        rows.append([bm.verts.new(V(xw + e(math.cos(a)) * RX_ * (1 + d / RX_), y, z + e(math.sin(a)) * RZ_ * (1 + d / RZ_))) for d, y in prof])
    for i in range(n):
        for j in range(len(prof) - 1): bm.faces.new((rows[i][j], rows[i][j + 1], rows[i + 1][j + 1], rows[i + 1][j]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("Becken", bm, mat); smooth_by_angle(o, 40); return o
basin([(0.12, 0), (0.12, 0.14), (0.0, 0.2), (0.0, 0.55), (0.1, 0.6), (0.12, 0.74), (0.06, 0.78), (-0.24, 0.78), (-0.28, 0.72), (-0.28, 0.05), (-3, 0.05)], "Trim")
def pool(y, inset=0.2, z=5.0, xw=19.98, RZ_=2.2, RX_=2.95, n=28):
    bm = bmesh.new(); e = lambda v: math.copysign(abs(v) ** 0.72, v); c = bm.verts.new(V(xw - 0.6, y, z)); r = []
    for i in range(n + 1): a = math.pi / 2 + math.pi * i / n; r.append(bm.verts.new(V(min(xw, xw + e(math.cos(a)) * (RX_ - inset)), y, z + e(math.sin(a)) * (RZ_ - inset))))
    for i in range(n): bm.faces.new((c, r[i], r[i + 1]))
    bm.faces.new((c, r[-1], r[0])); o = obj("Wasser", bm, "Wasser")
    if o.data.polygons[0].normal.z < 0: o.data.flip_normals()
pool(0.62)
prism("Maskenplatte", (19.97, 2.65, 5), "x", round_arch(1.8, 1.9), 0.14, "Trim"); frame_arch("Mk", (19.9, 2.65, 5), "x", 1.8, 1.9, 0.18, 0.16)
L = [(19.85, 3.55, 5, 0.16, 0.42, 0.4), (19.68, 3.5, 5, 0.13, 0.24, 0.23), (19.55, 3.42, 5, 0.12, 0.13, 0.17), (19.52, 3.24, 5, 0.1, 0.05, 0.12), (19.48, 3.52, 5, 0.06, 0.05, 0.07)]
for s in (-1, 1): L += [(19.62, 3.68, 5 + s * 0.13, 0.08, 0.05, 0.08), (19.75, 3.9, 5 + s * 0.27, 0.07, 0.1, 0.08), (19.58, 3.36, 5 + s * 0.1, 0.09, 0.08, 0.08)]
for k in range(16): a = k * math.pi / 8; L.append((19.82, 3.5 + math.sin(a) * 0.46, 5 + math.cos(a) * 0.44, 0.13, 0.14, 0.12))
for k in range(12): a = k * math.pi / 6; L.append((19.76, 3.5 + math.sin(a) * 0.33, 5 + math.cos(a) * 0.31, 0.12, 0.11, 0.1))
lo = meta("Loewe", L, "Skulptur", 0.022, 1, 0.6)
zone("k_brunnen")
# Bänke, Pflanzkübel
def bench(c, yaw):
    parts = [box("BaS%d" % k, (0, 0.5, -0.17 + 0.115 * k), (2.2, 0.05, 0.1), "Holz_Bank", 0.012) for k in range(4)] + [box("BaL%d" % k, (0, 0.72 + 0.15 * k, 0.27 + 0.03 * k), (2.2, 0.11, 0.035), "Holz_Bank", 0.012) for k in range(3)]
    for sx in (-0.95, 0.95): parts += [box("BaB", (sx, 0.24, -0.02), (0.1, 0.48, 0.5), "Eisen", 0.02), box("BaR", (sx, 0.82, 0.31), (0.06, 0.72, 0.05), "Eisen", 0.015), box("BaA", (sx, 0.74, 0.03), (0.07, 0.05, 0.5), "Holz_Bank", 0.015)]
    R = Matrix.Rotation(yaw, 3, "Z")
    for q in parts: q.location = R @ q.location + V(*c); q.rotation_euler = (0, 0, yaw)
bench((0, 0, 19.2), 0); bench((-8, 0, 19.2), 0); bench((19.2, 0, -10), math.pi / 2 * 1)
for (x, z) in ((-6, 18), (6, 18), (18, -12), (18, 12), (-6, -18), (6, -18)): lathe("Ku", (x, 0, z), [(0.26, 0), (0.3, 0.05), (0.3, 0.1), (0.36, 0.3), (0.44, 0.52), (0.42, 0.56), (0.48, 0.6), (0.48, 0.7), (0.4, 0.7), (0.38, 0.6), (0, 0.58)], "Terrakotta", 26)
# Banner + Stangen
def ban(name, base, axis, out, w, h, mat):
    u, nrm = plane_frame(axis); b = Vector(base); bm = bmesh.new(); uvl = bm.loops.layers.uv.new("UVMap"); nx, ny = 8, 18; g = []
    for j in range(ny + 1):
        r = []
        for i in range(nx + 1):
            s, t = i / nx - 0.5, j / ny; y = h * t; y += (1 - t) ** 4 * (0.28 * (1 - 2 * abs(s)) if True else 0)
            d = 0.05 + 0.035 * math.sin(s * 9 + t * 2) * (1.1 - t); p = b + u * s * w + Vector((0, y, 0)) + nrm * out * d; r.append((bm.verts.new(V(*p)), (i / nx if (out > 0) == (axis == "z") or True else 1 - i / nx, t)))
        g.append(r)
    for j in range(ny):
        for i in range(nx):
            q = (g[j][i], g[j][i + 1], g[j + 1][i + 1], g[j + 1][i]); f = bm.faces.new([a[0] for a in q])
            for l, a in zip(f.loops, q): l[uvl].uv = a[1]
    o = obj(name, bm, mat); n = o.data.polygons[0].normal; want = V(*(nrm * out))
    if n.dot(want) < 0: o.data.flip_normals()
    # Schrift lesbar halten: u muss für den Betrachter nach rechts laufen
    right = Vector((0, 1, 0)).cross(nrm * out)
    if right.dot(u) < 0:
        for l in o.data.uv_layers[0].data: l.uv[0] = 1 - l.uv[0]
    for p in o.data.polygons: p.use_smooth = True
    so = o.modifiers.new("so", "SOLIDIFY"); so.thickness = 0.012; so.offset = -1; bake(o)
    c = b + Vector((0, h + 0.02, 0)) + nrm * out * 0.07; st = cyl(name + "_st", (0, 0, 0), 0.03, w + 0.3, "Gold", 10); st.rotation_euler = (0, math.pi / 2, 0) if axis == "z" else (math.pi / 2, 0, 0); st.location = V(*c)
    for sx in (-1, 1): e = b + Vector((0, h + 0.02, 0)) + nrm * out * 0.07 + u * sx * (w / 2 + 0.17); lathe(name + "_kn", (e.x, e.y - 0.05, e.z), [(0, 0), (0.05, 0.02), (0.06, 0.05), (0.05, 0.09), (0, 0.11)], "Gold", 10); q = e - nrm * out * 0.04; box(name + "_h", tuple(b + Vector((0, h + 0.02, 0)) + u * sx * w * 0.45 + nrm * out * 0.02), (0.04, 0.04, 0.12) if axis == "z" else (0.12, 0.04, 0.04), "Eisen", 0.005)
for x, m in ((-12, "g"), (-4, "s"), (4, "r"), (12, "h")): ban("Ba" + m, (x, 4.15, 20), "z", -1, 1.3, 3.1, "Banner_" + m)
ban("BaW", (0, 6.05, -19.98), "z", 1, 1.6, 1.45, "Banner_kurz") if False else None
for x in (-4.6, 4.6): ban("BaW%d" % x, (x, 3.4, -20), "z", 1, 1.2, 3.4, "Banner_w")
zone("hof_moebel")

# ============================ KORRIDOR ============================
Z0, Z1 = -22.0, -62.0; zc = (Z0 + Z1) / 2; CL = Z0 - Z1; WH = 7.0
WIN_W = (-29, -45, -57); WIN_O = (-33, -49); MOT = {-29: "mond", -45: "kelch", -57: "stern", -33: "schluessel", -49: "baum"}
def lancet(w, h): return arch_pts(w, h - (apex(w, 0, w) - 0), w, 10)
box("KB", (0, -0.1, zc), (8.2, 0.2, CL + 1), "Platten_Innen", 0.0)
cw = [prism("cut", (-4.0, 3.75, z), "x", lancet(1.1, 2.75), 1.3, None, CUT) for z in WIN_W]; o = box("KW", (-4.5, WH / 2, zc), (1, WH, CL), "Innenwand", 0.0); subtract(o, cw)
co = [prism("cut", (4.0, 3.75, z), "x", lancet(1.1, 2.75), 1.3, None, CUT) for z in WIN_O] + [prism("cut", (4.5, -0.01, -42.5), "x", [(-1.1, 0), (-1.1, 2.7), (1.1, 2.7), (1.1, 0)], 2, None, CUT)]; o = box("KO", (4.5, WH / 2, zc), (1, WH, CL), "Innenwand", 0.0); subtract(o, co)
box("KE", (0, WH / 2, -62.5), (10, WH, 1), "Innenwand", 0.0)
box("KS1", (-3.5, WH / 2, -21.95), (1.0, WH, 0.1), "Innenwand", 0) ; box("KS2", (3.5, WH / 2, -21.95), (1.0, WH, 0.1), "Innenwand", 0)
wall_n = prism("KSo", (0, 0, -23.12), "z", [(-4, 0), (-4, WH), (4, WH), (4, 0)], 0.1, "Innenwand"); subtract(wall_n, [rcut((0, -0.01, -23.12), "z", 6.0, 5.4, 1)])
zone("k_korridor")
for z in WIN_W + WIN_O:
    sx = -1 if z in WIN_W else 1; g = prism("Bg%d" % z, (sx * 4.42, 3.75, z), "x", lancet(1.1, 2.75), 0.03, "Glas_" + MOT[z], uv=True)
    fr = prism("Bf%d" % z, (sx * 3.98, 3.62, z), "x", lancet(1.5, 3.12), 0.2, "Trim_Innen"); subtract(fr, [prism("cut", (sx * 4, 3.75, z), "x", lancet(1.1, 2.75), 1.3, None, CUT)]); bevel(fr, 0.03, 2)
    box("Bs%d" % z, (sx * 3.9, 3.66, z), (0.34, 0.16, 1.7), "Trim_Innen", 0.03)
    for k in (-1, 1): box("Bp%d%d" % (z, k), (sx * 4.34, 4.9, z + k * 0.19), (0.08, 2.4, 0.045), "Trim_Innen", 0.008)
# Pfeilervorlagen, Balkendecke mit Kopfbändern
BZ = [-24.0 - 4.0 * k for k in range(10)]
for i, z in enumerate(BZ):
    for sx in (-1, 1):
        if not (sx > 0 and abs(z + 42.5) < 1.6): box("Pv%d%d" % (i, sx), (sx * 3.93, 2.7, z), (0.24, 5.4, 0.5), "Trim_Innen", 0.03); box("Pb%d%d" % (i, sx), (sx * 3.9, 0.2, z), (0.36, 0.4, 0.66), "Trim_Innen", 0.05)
        box("Pk%d%d" % (i, sx), (sx * 3.82, 5.45, z), (0.5, 0.34, 0.56), "Trim_Innen", 0.07)
        # Kopfband (gebogen)
        pts = [(0, 0), (0.22, 0)] + [(0.22 + 1.05 * (1 - math.cos(t)), 1.15 * math.sin(t)) for t in [math.pi / 2 * j / 8 for j in range(1, 9)]] + [(1.27, 1.35), (0, 1.35)]
        bm = bmesh.new(); fr = []
        for dz in (0.13, -0.13): fr.append([bm.verts.new(V(sx * (3.98 - a), 5.62 + b, z + dz)) for a, b in pts])
        bm.faces.new(fr[0]); bm.faces.new(fr[1][::-1]); n = len(pts)
        for j in range(n): bm.faces.new((fr[0][j], fr[1][j], fr[1][(j + 1) % n], fr[0][(j + 1) % n]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bevel(obj("Kb%d%d" % (i, sx), bm, "Holz_Balken"), 0.015, 1)
    box("Db%d" % i, (0, 6.78, z), (8, 0.42, 0.34), "Holz_Balken", 0.03)
for x in (-3.4, -2.05, -0.7, 0.7, 2.05, 3.4): box("Dl%.1f" % x, (x, 6.93, zc), (0.2, 0.2, CL), "Holz_Balken", 0.02)
box("Decke", (0, 7.08, zc), (8.4, 0.14, CL), "Holz_Decke", 0.0)
zone("k_decke")
# Vertäfelung mit Füllungen
def panel(sx, a, b):
    L = a - b; n = max(1, round(L / 1.0)); x = sx * 3.98
    box("Vt", (x, 0.8, (a + b) / 2), (0.06, 1.6, L), "Holz_Taefel", 0.0); box("Vs", (x - sx * 0.03, 0.12, (a + b) / 2), (0.09, 0.24, L), "Holz_Taefel", 0.02); box("Vl", (x - sx * 0.04, 1.62, (a + b) / 2), (0.14, 0.09, L), "Holz_Taefel", 0.03); box("Vm", (x - sx * 0.03, 1.5, (a + b) / 2), (0.07, 0.12, L), "Holz_Taefel", 0.012)
    for k in range(n + 1): box("Vr", (x - sx * 0.03, 0.82, a - L * k / n), (0.07, 1.3, 0.11), "Holz_Taefel", 0.012)
    for k in range(n): box("Vf", (x - sx * 0.018, 0.84, a - L * (k + 0.5) / n), (0.07, 1.0, L / n - 0.28), "Holz_Taefel", 0.03)
for a, b in ((-23.3, -49.15), (-50.85, -61.95)): panel(-1, a, b)
for a, b in ((-23.3, -29.2), (-30.8, -41.25), (-43.75, -61.95)): panel(1, a, b)
panel_end = [(-3.95, -1.15), (1.15, 3.95)]
for a, b in panel_end: box("Ve", ((a + b) / 2, 0.8, -61.96), (b - a, 1.6, 0.06), "Holz_Taefel", 0.0); box("Vel", ((a + b) / 2, 1.62, -61.92), (b - a, 0.09, 0.14), "Holz_Taefel", 0.03)
# Rahmen der Galerietür, Türrahmen Büro
for z in (-41.33, -43.67): box("Gt", (3.94, 1.4, z), (0.24, 2.8, 0.2), "Holz_Balken", 0.03)
box("Gs", (3.94, 2.82, -42.5), (0.28, 0.26, 2.7), "Holz_Balken", 0.04)
box("Gsch", (3.88, 3.14, -42.5), (0.05, 0.4, 1.5), "Schild_G", 0.015)
frame_arch("Bue", (0, 0, -61.94), "z", 2.1, 3.15, 0.3, 0.3, "Trim_Innen")
# Bilderrahmen (Leinwand + Gold)
PICS = [(-1, -25, 2.9, 1.2, 1.4), (-1, -33, 3.2, 1.2, 1.6), (-1, -37, 2.9, 1.2, 1.4), (-1, -47.6, 2.9, 1.2, 1.4), (1, -25, 3.2, 1.2, 1.6), (1, -27.4, 3.1, 1.0, 1.2), (1, -36.6, 3.2, 1.2, 1.6), (1, -51.6, 3.2, 1.2, 1.6), (1, -57.4, 2.9, 1.2, 1.4)]
for i, (sx, z, y, w, h) in enumerate(PICS):
    x = sx * 3.96; prism("Lw%d" % i, (x - sx * 0.02, y, z), "x", [(-w / 2, 0), (w / 2, 0), (w / 2, h), (-w / 2, h)], 0.02, "Bild%d" % i, uv=True)
    prof = [(0.0, 0.0), (0.02, 0.05), (0.035, 0.05), (0.05, 0.085), (0.08, 0.095), (0.11, 0.06), (0.13, 0.065), (0.14, 0.0)]
    bm = bmesh.new(); cor = [(-1, -1), (1, -1), (1, 1), (-1, 1)]; R = [[bm.verts.new(V(x - sx * dd, y + h / 2 + cy * (h / 2 + d - 0.01), z + cx * (w / 2 + d - 0.01))) for d, dd in prof] for cx, cy in cor]
    for k in range(4):
        for j in range(len(prof) - 1): bm.faces.new((R[k][j], R[k][j + 1], R[(k + 1) % 4][j + 1], R[(k + 1) % 4][j]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("Rh%d" % i, bm, "Rahmen")
    c0 = V(x, y + h / 2, z)
    if sum((p.normal.dot(V(-sx, 0, 0)) for p in o.data.polygons)) < 0: o.data.flip_normals()
    box("Rk%d" % i, (x - sx * 0.03, y + h + 0.2, z), (0.012, 0.3, 0.012), "Eisen", 0.0)
# Sockel der Rüstungen + der kaputten Rüstung
for (x, z) in ((-3.3, -30), (3.3, -34), (3.3, -46), (-3.3, -54), (-3.3, -42)): box("Rs", (x, 0.075, z), (0.92, 0.15, 0.92), "Trim_Innen", 0.03)
zone("korridor_zier")
bm = bmesh.new(); uvl = bm.loops.layers.uv.new("UVMap"); n = 60; w = 1.2
for k in range(n):
    za, zb = -24 - 36 * k / n, -24 - 36 * (k + 1) / n; q = [(-w, za), (w, za), (w, zb), (-w, zb)]; f = bm.faces.new([bm.verts.new(V(x, 0.014, z)) for x, z in q])
    for l, (x, z) in zip(f.loops, q): l[uvl].uv = (x / 2.4 + 0.5, z / 2.4)
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.001); o = obj("Laeufer", bm, "Laeufer")
if o.data.polygons[0].normal.z < 0: o.data.flip_normals()
for z in (-24, -60): box("Lf", (0, 0.012, z), (2.42, 0.022, 0.07), "Gold", 0.008)
zone("korridor_teppich")
# ============================ Figuren-Galerie (Raum) ============================
box("GB", (12, -0.08, -42.5), (14.6, 0.17, 15), "Platten_Innen", 0.0)
box("GN", (12, 2.6, -35.25), (15, 5.2, 0.5), "Innenwand", 0); box("GS", (12, 2.6, -49.75), (15, 5.2, 0.5), "Innenwand", 0); box("GO", (19.25, 2.6, -42.5), (0.5, 5.2, 15), "Innenwand", 0); box("GD", (12, 5.27, -42.5), (15, 0.14, 15), "Holz_Decke", 0)
for k in range(5): box("Gb%d" % k, (6.6 + 2.8 * k, 5.1, -42.5), (0.26, 0.3, 14.4), "Holz_Balken", 0.03)
box("Gp1", (16.9, 0.175, -42.5), (4.2, 0.35, 13.4), "Holz_Decke", 0.02); box("Gp2", (17.65, 0.525, -42.5), (2.7, 0.35, 13.4), "Holz_Decke", 0.02)
zone("k_galerie")
# Pflanz- und Lichtpunkte
for x, z in ((-6, 18), (6, 18), (18, -12), (18, 12), (-6, -18), (6, -18)): marker("Kuebel", (x, 0.45, z))

# ---- zusammenfassen ----
for o in list(CUT.objects): bpy.data.objects.remove(o)
# in 14-m-Stücken zusammenfassen: so muss eine Fackel nicht das ganze Schloss für ihren Schatten rechnen
bpy.context.view_layer.update()
for (z, m), objs in GRP.items():
    zellen = {}
    for o in objs:
        if o.name in SC.collection.objects:
            q = [o.matrix_world @ Vector(c) for c in o.bound_box]; mx = sum(v.x for v in q) / 8; my = sum(v.y for v in q) / 8
            zellen.setdefault((math.floor(mx / 14 + 0.5), math.floor(my / 14 + 0.5)), []).append(o)
    for (a, b), os_ in zellen.items(): join(os_, "%s__%s__%d_%d" % (z, m, a, b))
export(OUT)
