# Baut Burghof + Korridor für die HD-Demo in Blender (headless, pip-Paket „bpy“) und exportiert assets/env/hof.glb.
# Koordinaten im Skript sind Godot-Koordinaten (Y oben, -Z Norden); umgerechnet wird in V().
# Materialnamen werden in Godot durch echte PBR-Materialien ersetzt (scripts/world.gd).
# Leere Objekte („Fackel_…“, „Fenster_…“, „Spawn“) markieren Stellen für Lichter/Effekte.
import bpy, bmesh, math, random, sys
from mathutils import Vector, Matrix

OUT = sys.argv[-1] if sys.argv[-1].endswith(".glb") else "/home/user/filchtthegame/hdfilch/assets/env/hof.glb"
random.seed(7)
bpy.ops.wm.read_factory_settings(use_empty=True)
SC = bpy.context.scene
CUT = bpy.data.collections.new("cutters")

def V(x, y, z):
    return Vector((x, -z, y))

MATS = {}
def M(name):
    if name not in MATS:
        m = bpy.data.materials.new(name)
        MATS[name] = m
    return MATS[name]

def link(o, coll=None):
    (coll or SC.collection).objects.link(o)
    return o

def obj(name, bm, mat, coll=None):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    if mat:
        if isinstance(mat, str):
            mat = [mat]
        for mn in mat:
            me.materials.append(M(mn))
    return link(o, coll)

def bake(o):
    dg = bpy.context.evaluated_depsgraph_get()
    ev = o.evaluated_get(dg)
    me = bpy.data.meshes.new_from_object(ev)
    o.modifiers.clear()
    old = o.data
    o.data = me
    bpy.data.meshes.remove(old)
    return o

def bevel(o, w=0.03, seg=2, angle=40):
    m = o.modifiers.new("bev", "BEVEL")
    m.width = w
    m.segments = seg
    m.limit_method = "ANGLE"
    m.angle_limit = math.radians(angle)
    m.harden_normals = False
    return bake(o)

def smooth_by_angle(o, deg=35):
    me = o.data
    for p in me.polygons:
        p.use_smooth = True
    try:
        me.set_sharp_from_angle(angle=math.radians(deg))
    except Exception:
        pass

# ---------- Grundkörper ----------
def bm_box(c, s, rot_y=0.0):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    # s: Godot (x, y=Höhe, z)
    bmesh.ops.scale(bm, vec=Vector((s[0], s[2], s[1])), verts=bm.verts)
    if rot_y:
        bmesh.ops.rotate(bm, cent=Vector((0, 0, 0)), matrix=Matrix.Rotation(rot_y, 3, "Z"), verts=bm.verts)
    bmesh.ops.translate(bm, vec=V(*c), verts=bm.verts)
    return bm

def box(name, c, s, mat, bev=0.02, rot_y=0.0, coll=None):
    o = obj(name, bm_box((0, 0, 0), s, rot_y), mat, coll)
    o.location = V(*c)
    if bev > 0:
        bevel(o, bev)
    return o

def cyl(name, c, r, h, mat, seg=24, r2=None, bev=0.0, coll=None):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=seg, radius1=r, radius2=r if r2 is None else r2, depth=h)
    o = obj(name, bm, mat, coll)
    o.location = V(c[0], c[1] + h / 2, c[2])
    if bev > 0:
        bevel(o, bev, 2, 30)
    smooth_by_angle(o, 30)
    return o

def lathe(name, c, prof, mat, seg=24, coll=None):
    # prof: Liste (r, y) von unten nach oben
    bm = bmesh.new()
    rings = []
    for k in range(seg):
        a = 2 * math.pi * k / seg
        rings.append([bm.verts.new(V(math.cos(a) * r, y, math.sin(a) * r)) for r, y in prof])
    for k in range(seg):
        A, B = rings[k], rings[(k + 1) % seg]
        for i in range(len(prof) - 1):
            bm.faces.new((A[i], A[i + 1], B[i + 1], B[i]))
    if prof[0][0] > 0.001:
        bm.faces.new([rings[k][0] for k in range(seg)][::-1])
    if prof[-1][0] > 0.001:
        bm.faces.new([rings[k][-1] for k in range(seg)])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = obj(name, bm, mat, coll)
    o.location = V(*c)
    smooth_by_angle(o, 50)
    return o

# ---------- Spitzbogen ----------
def arch_pts(w, s, R=None, n=10):
    R = R or w * 0.85
    cx = -w / 2 + R
    th_end = math.acos(max(-1, min(1, -cx / R)))
    pts = [(-w / 2, 0.0), (-w / 2, s)]
    for i in range(1, n + 1):
        th = math.pi + (th_end - math.pi) * i / n
        pts.append((cx + R * math.cos(th), s + R * math.sin(th)))
    right = [(-x, y) for x, y in pts[1:-1]][::-1]
    pts = pts + right + [(w / 2, 0.0)]
    # doppelte Spitze entfernen
    out = []
    for p in pts:
        if not out or (abs(out[-1][0] - p[0]) > 1e-4 or abs(out[-1][1] - p[1]) > 1e-4):
            out.append(p)
    return out

def apex(w, s, R=None):
    R = R or w * 0.85
    return s + math.sqrt(max(0.0, R * R - (R - w / 2) ** 2))

def plane_frame(axis):
    # axis: Normale der Wand in Godot ('x' oder 'z'); liefert (u-Richtung, Normale) in Godot-Koordinaten
    if axis == "z":
        return Vector((1, 0, 0)), Vector((0, 0, 1))
    return Vector((0, 0, -1)), Vector((1, 0, 0))

def prism(name, base, axis, pts, depth, mat=None, coll=None, uv=False):
    # Profil (u, v) in der Wandebene, Mittelpunkt base (unten Mitte), Dicke depth entlang der Normalen
    u, nrm = plane_frame(axis)
    bm = bmesh.new()
    uvl = bm.loops.layers.uv.new("UVMap") if uv else None
    def P(pu, pv, d):
        g = Vector(base) + u * pu + Vector((0, pv, 0)) + nrm * d
        return V(g.x, g.y, g.z)
    front = [bm.verts.new(P(pu, pv, depth / 2)) for pu, pv in pts]
    back = [bm.verts.new(P(pu, pv, -depth / 2)) for pu, pv in pts]
    f1 = bm.faces.new(front)
    f2 = bm.faces.new(back[::-1])
    n = len(pts)
    for i in range(n):
        bm.faces.new((front[i], back[i], back[(i + 1) % n], front[(i + 1) % n]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if uv:
        for f in (f1, f2):
            for l in f.loops:
                k = front.index(l.vert) if l.vert in front else back.index(l.vert)
                l[uvl].uv = (pts[k][0], pts[k][1])
    return obj(name, bm, mat, coll)

def cutter(base, axis, w, s, depth, R=None):
    return prism("cut", base, axis, arch_pts(w, s, R), depth, None, CUT)

def rect_cut(c, s):
    return link(bpy.data.objects.new("cut", _bm_mesh(bm_box(c, s))), CUT)

def _bm_mesh(bm):
    me = bpy.data.meshes.new("c")
    bm.to_mesh(me); bm.free()
    return me

def subtract(o, cutters):
    if not cutters:
        return o
    tmp = bpy.data.collections.new("tmp")
    for c in cutters:
        for col in list(c.users_collection):
            col.objects.unlink(c)
        tmp.objects.link(c)
    SC.collection.children.link(tmp)
    m = o.modifiers.new("bool", "BOOLEAN")
    m.operation = "DIFFERENCE"
    m.operand_type = "COLLECTION"
    m.collection = tmp
    m.solver = "EXACT"
    bake(o)
    for c in list(tmp.objects):
        bpy.data.objects.remove(c)
    SC.collection.children.unlink(tmp)
    bpy.data.collections.remove(tmp)
    return o

def marker(name, p, yaw=0.0):
    e = bpy.data.objects.new(name, None)
    e.location = V(*p)
    e.rotation_euler = (0, 0, yaw)
    return link(e)

# ---------- Fenster ----------
def window(prefix, base, axis, w, s, depth, glass, mullion=True, R=None):
    """Öffnung + Laibung + Steinmaßwerk + Glasscheibe (mit UV in Metern). base = Mitte unten in Wandmitte."""
    cuts = [cutter(base, axis, w, s, depth + 0.4, R)]
    u, nrm = plane_frame(axis)
    gl = prism(prefix + "_Glas", base, axis, arch_pts(w, s, R), 0.02, glass, uv=True)
    parts = [gl]
    if mullion:
        a = apex(w, s, R)
        mb = Vector(base) + Vector((0, (a + 0.05) / 2, 0))
        sz = (0.09, a - 0.1, 0.16) if axis == "z" else (0.16, a - 0.1, 0.09)
        parts.append(box(prefix + "_Pfosten", (mb.x, mb.y, mb.z), sz, "Stein_Trim", 0.01))
        tb = Vector(base) + Vector((0, s * 0.62, 0))
        sz2 = (w, 0.09, 0.16) if axis == "z" else (0.16, 0.09, w)
        parts.append(box(prefix + "_Kampfer", (tb.x, tb.y, tb.z), sz2, "Stein_Trim", 0.01))
    # Fensterbank
    sb = Vector(base) + nrm * (depth / 2 + 0.06) + Vector((0, -0.05, 0))
    sz3 = (w + 0.3, 0.12, 0.28) if axis == "z" else (0.28, 0.12, w + 0.3)
    parts.append(box(prefix + "_Bank", (sb.x, sb.y, sb.z), sz3, "Stein_Trim", 0.02))
    return cuts, parts

# ---------- Türblatt ----------
def door(prefix, base, axis, w, s, R=None, thick=0.1, leaves=2):
    u, nrm = plane_frame(axis)
    d = prism(prefix + "_Tuer-col", base, axis, arch_pts(w, s, R), thick, "Holz_Tuer")
    a = apex(w, s, R)
    # Eisenbänder
    for y in (0.5, s * 0.55, s + (a - s) * 0.3):
        c = Vector(base) + Vector((0, y, 0)) + nrm * (thick / 2 + 0.012)
        span = w * (0.95 if y < s else 0.7)
        sz = (span, 0.07, 0.025) if axis == "z" else (0.025, 0.07, span)
        box(prefix + "_Band%.1f" % y, (c.x, c.y, c.z), sz, "Eisen", 0.006)
    # Nieten
    if leaves == 2:
        c = Vector(base) + Vector((0, a / 2, 0)) + nrm * (thick / 2 + 0.01)
        sz = (0.03, a * 0.96, 0.02) if axis == "z" else (0.02, a * 0.96, 0.03)
        box(prefix + "_Fuge", (c.x, c.y, c.z), sz, "Eisen", 0.004)
    for sx in ([-0.18, 0.18] if leaves == 2 else [w * 0.32]):
        c = Vector(base) + u * sx + Vector((0, 1.05, 0)) + nrm * (thick / 2 + 0.03)
        bm = bmesh.new()
        bmesh.ops.create_circle(bm, cap_ends=False, segments=16, radius=0.08)
        o = obj(prefix + "_Ring", bm, "Eisen")
        sk = o.modifiers.new("sk", "SKIN")
        o.data.skin_vertices[0].data.foreach_set("radius", [0.012] * 32)
        bake(o)
        o.rotation_euler = (math.pi / 2, 0, 0 if axis == "z" else math.pi / 2)
        o.location = V(c.x, c.y, c.z)
        smooth_by_angle(o, 60)
    return d

# ---------- Zinnen ----------
def merlons(prefix, a, b, y, thick, h=0.9, wdt=0.7, gap=0.55, mat="Stein_Wand"):
    a, b = Vector(a), Vector(b)
    L = (b - a).length
    n = int(L / (wdt + gap))
    dirv = (b - a).normalized()
    for i in range(n):
        t = (i + 0.5) * L / n
        c = a + dirv * t
        if abs(dirv.x) > 0.5:
            s = (wdt, h, thick)
        else:
            s = (thick, h, wdt)
        box("%s_Zinne%d" % (prefix, i), (c.x, y + h / 2, c.z), s, mat, 0.03)

# ---------- Rundturm ----------
def tower(name, c, r, h, roof_h, wins=4, lit=0.5):
    cyl(name + "-col", c, r, h, "Stein_Wand", 40, bev=0.0)
    lathe(name + "_Gesims", (c[0], h - 0.6, c[2]), [(r - 0.05, 0), (r + 0.35, 0.0), (r + 0.35, 0.35), (r + 0.2, 0.6), (r - 0.05, 0.6)], "Stein_Trim", 40)
    lathe(name + "_Dach", (c[0], h - 0.1, c[2]), [(r + 0.55, 0), (r + 0.5, 0.25), (r * 0.55, roof_h * 0.55), (0.12, roof_h * 0.97), (0.0, roof_h)], "Dach", 40)
    cyl(name + "_Spitze", (c[0], h - 0.1 + roof_h, c[2]), 0.04, 1.4, "Eisen", 8)
    ws = []
    for k in range(wins):
        a = 2 * math.pi * (k + 0.37) / wins
        y = h * (0.45 + 0.35 * (k % 2))
        p = (c[0] + math.cos(a) * (r + 0.02), y, c[2] + math.sin(a) * (r + 0.02))
        nm = ("Fenster_warm_%s_%d" if random.random() < lit else "Fenster_dunkel_%s_%d") % (name, k)
        # kleines Fenster als dünner Bogen-Prisma, auf die Turmwand gedreht
        o = prism(nm, (0, 0, 0), "z", arch_pts(0.7, 1.0), 0.06, "Glas_Warm" if "warm" in nm else "Glas_Dunkel", uv=True)
        o.rotation_euler = (0, 0, -a + math.pi / 2)
        o.location = V(*p)
        ws.append(o)
    return ws

# =====================================================================
#                              BURGHOF
# =====================================================================
HX = 16.0          # halbe Hofbreite (Außenmauer innen)
ZN = -21.0         # Nordfassade (Hofseite)
ZS = 10.0          # Südmauer (Hofseite)

# ---- Boden: Pflaster mit Vertex-Farbe (R = Schnee) ----
def ground():
    nx, nz = 144, 140
    x0, x1, z0, z1 = -HX - 1, HX + 1, ZN - 0.3, ZS + 0.6
    bm = bmesh.new()
    col = bm.loops.layers.color.new("Col")
    vs = []
    for j in range(nz + 1):
        row = []
        for i in range(nx + 1):
            x = x0 + (x1 - x0) * i / nx
            z = z0 + (z1 - z0) * j / nz
            row.append(bm.verts.new(V(x, 0.0, z)))
        vs.append(row)
    def snow(x, z):
        # Schnee an den Rändern und in Ecken, freigekehrter Weg Tor → Tür und um den Brunnen
        dwall = min(abs(x + 11.6), abs(x - 11.6), abs(z - ZN), abs(z - ZS))
        s = max(0.0, 1.0 - dwall / 4.5)
        path = min(abs(x) - 2.3 + 0.4 * math.sin(z * 0.45), math.hypot(x, z + 4) - 2.9)
        s = max(s, min(1.0, max(0.0, path) / 3.0) * 0.8)
        s = max(s, 0.22)
        n = 0.5 + 0.5 * math.sin(x * 1.7 + math.sin(z * 0.9) * 2) * math.sin(z * 1.3 + x * 0.4)
        s *= 0.75 + 0.35 * n
        if abs(x) > 11.65:   # unter den Arkaden kaum Schnee
            s *= 0.12
        return max(0.0, min(1.0, s))
    for j in range(nz):
        for i in range(nx):
            f = bm.faces.new((vs[j][i], vs[j][i + 1], vs[j + 1][i + 1], vs[j + 1][i]))
            for l in f.loops:
                g = l.vert.co
                s = snow(g.x, -g.y)
                l[col] = (s, 0, 0, 1)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces:
        f.normal_flip() if f.normal.z < 0 else None
    o = obj("Boden-col", bm, "Pflaster")
    for p in o.data.polygons:
        p.use_smooth = True
    return o
ground()

# ---- Nordfassade mit Tor zum Korridor ----
FAC_T = 1.4
fz = ZN - FAC_T / 2
fac = box("Fassade-col", (0, 8.5, fz), (2 * HX + 2, 17, FAC_T), "Stein_Wand", 0.0)
cuts = [cutter((0, -0.01, fz), "z", 3.4, 3.0, FAC_T + 1)]
box("Schwelle-col", (0, -0.1, fz), (3.6, 0.2, FAC_T + 0.4), "Platten_Innen", 0.0)
for row, y in enumerate((5.8, 10.6)):
    for k, x in enumerate((-12.6, -8.4, -4.2, 4.2, 8.4, 12.6)):
        lit = random.random() < 0.55
        c, parts = window("Fassade_F%d%d" % (row, k), (x, y, fz), "z", 1.3, 1.9, FAC_T, "Glas_Warm" if lit else "Glas_Dunkel")
        cuts += c
        if lit:
            marker("Fenster_warm_F%d%d" % (row, k), (x, y + 1.4, fz - 0.4))
# Rosette über dem Tor
CIRC = [(math.cos(a) * 1.3, 1.3 + math.sin(a) * 1.3) for a in [i * math.pi / 16 for i in range(32)]]
cuts.append(prism("cut", (0, 6.55, fz), "z", CIRC, FAC_T + 1.0, None, CUT))
subtract(fac, cuts)
ro = prism("Rosette_Glas", (0, 6.55, fz), "z", CIRC, 0.04, "Glas_Warm", uv=True)
rr = prism("Rosette_Rahmen", (0, 6.25, ZN + 0.12), "z", [(math.cos(a) * 1.6, 1.6 + math.sin(a) * 1.6) for a in [i * math.pi / 16 for i in range(32)]], 0.24, "Stein_Trim")
subtract(rr, [prism("cut", (0, 6.55, ZN + 0.12), "z", CIRC, 1.0, None, CUT)])
for k in range(8):
    a = k * math.pi / 4
    sp = box("Rosette_Speiche%d" % k, (math.cos(a) * 0.65, 7.85 + math.sin(a) * 0.65, fz + 0.05), (1.3, 0.07, 0.12), "Stein_Trim", 0.01)
    sp.rotation_euler = (0, 0, a)
marker("Fenster_warm_Rosette", (0, 7.85, fz - 0.6))
# Torbogen-Rahmung, Stufe, Strebepfeiler, Gesimse
for x in (-1.95, 1.95):
    box("Torpfeiler%+.0f" % x, (x, 2.3, ZN + 0.18), (0.5, 4.6, 0.4), "Stein_Trim", 0.04)
prism("Torbogen", (0, 0, ZN + 0.18), "z", arch_pts(4.4, 3.0) , 0.36, "Stein_Trim")
subtract(bpy.data.objects["Torbogen"], [cutter((0, -0.01, ZN + 0.18), "z", 3.4, 3.0, 1.0)])
box("Torstufe-col", (0, 0.08, ZN + 0.45), (4.6, 0.16, 0.9), "Stein_Trim", 0.03)
for x in (-14.7, -10.5, -6.3, 6.3, 10.5, 14.7):
    box("Strebe%+.1f" % x, (x, 4.5, ZN + 0.45), (0.9, 9.0, 0.9), "Stein_Wand", 0.05)
    box("StrebeKappe%+.1f" % x, (x, 9.2, ZN + 0.3), (0.95, 0.5, 0.7), "Stein_Trim", 0.05, )
for y in (4.6, 9.2, 16.2):
    box("Gesims%.0f" % y, (0, y, ZN + 0.12), (2 * HX + 1.6, 0.35, 0.3), "Stein_Trim", 0.04)
merlons("Fassade", (-HX - 0.5, 0, fz), (HX + 0.5, 0, fz), 17.0, FAC_T)
# Gebäudemasse hinter der Fassade (Silhouette, Satteldach über dem Korridor)
box("Hinterbau_R", (11.0, 8.0, -40), (11, 16, 36), "Stein_Wand", 0.0)
for sx in (-1, 1):
    r = box("Seitendach%+d" % sx, (11.0 + sx * 2.9, 17.6, -40), (6.6, 0.3, 36.8), "Dach", 0.0)
    r.rotation_euler = (0, sx * 0.62, 0)
box("Hinterbau_L", (-12.0, 1.6, -40), (10, 3.2, 30), "Stein_Wand", 0.0)
for sx in (-1, 1):
    r = box("Korridordach%+d" % sx, (sx * 2.25, 7.85, -40), (6.2, 0.3, 37.6), "Dach", 0.0)
    r.rotation_euler = (0, sx * 0.72, 0)

# ---- Arkaden West/Ost ----
ARC_X = 11.65
ARC_T = 0.7
BAY = 3.55
z_arc0, z_arc1 = ZN + 0.4, ZS - 0.4
for sx in (-1, 1):
    side = "W" if sx < 0 else "O"
    xs = sx * ARC_X
    L = z_arc1 - z_arc0
    zc = (z_arc0 + z_arc1) / 2
    slab = box("Arkade%s-col" % side, (xs, 2.75, zc), (ARC_T, 5.5, L), "Stein_Wand", 0.0)
    nb = int(L / BAY)
    cuts = []
    zs = []
    for k in range(nb):
        z = z_arc0 + (k + 0.5) * L / nb
        zs.append(z)
        cuts.append(cutter((xs, 0.18, z), "x", L / nb - 0.75, 2.35, ARC_T + 0.4, R=(L / nb - 0.75) * 0.75))
    subtract(slab, cuts)
    # Kapitelle/Basen an den Pfeilern, Fackeln an jedem zweiten Pfeiler
    for k in range(nb + 1):
        z = z_arc0 + k * L / nb
        box("Basis%s%d" % (side, k), (xs, 0.25, z), (ARC_T + 0.22, 0.5, 0.95), "Stein_Trim", 0.04)
        box("Kapitell%s%d" % (side, k), (xs, 2.42, z), (ARC_T + 0.18, 0.26, 0.95), "Stein_Trim", 0.04)
        if 0 < k < nb and k % 2 == 1:
            fx = xs - sx * (ARC_T / 2 + 0.02)
            box("Halter%s%d" % (side, k), (fx - sx * 0.12, 2.0, z), (0.24, 0.05, 0.05), "Eisen", 0.005)
            cyl("Schale%s%d" % (side, k), (fx - sx * 0.26, 2.02, z), 0.07, 0.1, "Eisen", 10, r2=0.11)
            cyl("Stab%s%d" % (side, k), (fx - sx * 0.26, 1.7, z), 0.025, 0.35, "Holz_Balken", 8)
            marker("Fackel_%s%d" % (side, k), (fx - sx * 0.26, 2.22, z))
    box("ArkadeGesims%s" % side, (xs, 5.62, zc), (ARC_T + 0.3, 0.25, L + 0.4), "Stein_Trim", 0.03)
    # Außenmauer mit Fenstern (dahinter: Nacht)
    ow = box("Aussenmauer%s-col" % side, (sx * (HX + 0.5), 4.5, zc), (1.0, 9.0, L + 0.8), "Stein_Wand", 0.0)
    cuts = []
    for k in range(nb):
        if k % 2 == 0:
            c, parts = window("Aussen%s%d" % (side, k), (sx * (HX + 0.5), 1.6, zs[k]), "x", 0.9, 1.5, 1.0, "Glas_Mond", mullion=False)
            cuts += c
    subtract(ow, cuts)
    merlons("Aussen" + side, (sx * (HX + 0.5), 0, ZN), (sx * (HX + 0.5), 0, ZS), 9.0, 1.0)
    # Gang-Boden (Platten), Pultdach
    box("Gang%s-col" % side, (sx * (ARC_X + HX) / 2, 0.075, zc), (HX - ARC_X - ARC_T / 2 + 0.1, 0.15, L), "Platten", 0.02)
    w_roof = HX - ARC_X + 0.6
    r = box("Pultdach%s" % side, (sx * (ARC_X + HX) / 2, 6.65, zc), (w_roof * 1.12, 0.22, L + 0.6), "Dach", 0.0)
    r.rotation_euler = (0, -sx * 0.43, 0)
    # Deckenbalken im Gang
    for k in range(nb * 2 + 1):
        z = z_arc0 + k * L / (nb * 2)
        b = box("Balken%s%d" % (side, k), (sx * (ARC_X + HX) / 2, 5.25, z), (HX - ARC_X, 0.22, 0.18), "Holz_Balken", 0.02)
    box("Gangdecke%s" % side, (sx * (ARC_X + HX) / 2, 5.4, zc), (HX - ARC_X + 0.1, 0.08, L), "Holz_Balken", 0.0)
    # Bänke im Gang
    for k in (1, 4, 6):
        z = zs[k] if k < len(zs) else zs[-1]
        bx = sx * (HX - 0.45)
        box("Bank%s%d-col" % (side, k), (bx, 0.55, z), (0.42, 0.08, 1.8), "Holz_Balken", 0.015)
        for dz in (-0.75, 0.75):
            box("BankBein%s%d%+.0f" % (side, k, dz), (bx, 0.33, z + dz), (0.38, 0.36, 0.08), "Holz_Balken", 0.01)

# ---- Südmauer mit Torhaus ----
SW_T = 1.6
sz_c = ZS + SW_T / 2
sw = box("Suedmauer-col", (0, 5.0, sz_c), (2 * HX + 2, 10, SW_T), "Stein_Wand", 0.0)
subtract(sw, [cutter((0, -0.01, sz_c), "z", 4.0, 3.4, SW_T + 1), rect_cut((0, -5, sz_c), (1, 1, 1))])
door("Haupttor", (0, 0, ZS + 0.25), "z", 4.0, 3.4, thick=0.16)
box("Torleibung", (0, 0.06, ZS + 0.8), (4.0, 0.12, 1.2), "Platten", 0.02)
merlons("Sued", (-HX - 0.5, 0, sz_c), (HX + 0.5, 0, sz_c), 10.0, SW_T)
for x in (-4.6, 4.6):
    tower("Torturm%+.0f" % x, (x, 0, ZS + 1.2), 2.4, 15.5, 6.5, 3)
    marker("Fackel_Tor%+.0f" % x, (x * 0.62, 3.0, ZS - 0.25))
    box("TorHalter%+.0f" % x, (x * 0.62, 2.7, ZS - 0.1), (0.05, 0.05, 0.3), "Eisen", 0.005)
    cyl("TorSchale%+.0f" % x, (x * 0.62, 2.78, ZS - 0.25), 0.07, 0.1, "Eisen", 10, r2=0.11)
    cyl("TorStab%+.0f" % x, (x * 0.62, 2.45, ZS - 0.25), 0.025, 0.35, "Holz_Balken", 8)
marker("Fackel_Haupt-1", (-1.95, 3.2, ZN + 0.55))
marker("Fackel_Haupt+1", (1.95, 3.2, ZN + 0.55))

# ---- Ecktürme + ferne Türme (Silhouette) ----
tower("TurmNO", (HX + 0.8, 0, ZN - 0.6), 3.4, 24, 10, 5, 0.6)
tower("TurmNW", (-HX - 0.8, 0, ZN - 0.6), 3.0, 21, 9, 4, 0.5)
for i, (x, z, r, h) in enumerate([(-34, -70, 4.5, 38), (22, -95, 5.5, 46), (48, -48, 3.8, 30), (-55, -30, 3.2, 26), (6, -120, 6.5, 52), (-20, -105, 4.0, 40)]):
    tower("Fernturm%d" % i, (x, 0, z), r, h, r * 2.6, 6, 0.55)
box("Fernbau0", (-30, 10, -82), (24, 20, 14), "Stein_Wand", 0.0)
box("Fernbau1", (30, 12, -75), (18, 24, 16), "Stein_Wand", 0.0)

# ---- Brunnen ----
WX, WZ = 0.0, -4.0
lathe("Brunnen-col", (WX, 0, WZ), [(1.25, 0), (1.32, 0.05), (1.3, 0.75), (1.38, 0.8), (1.38, 0.92), (1.0, 0.92), (1.0, 0.1), (0.0, 0.1)], "Stein_Trim", 8)
cyl("Brunnenwasser", (WX, 0.0, WZ), 1.0, 0.45, "Wasser", 24)
for sx in (-1, 1):
    box("BrunnenPfosten%+d-col" % sx, (WX + sx * 1.1, 1.75, WZ), (0.16, 2.0, 0.16), "Holz_Balken", 0.02)
cyl("Haspel", (WX - 1.05, 2.05, WZ), 0.09, 2.1, "Holz_Balken", 12).rotation_euler = (0, math.pi / 2, 0)
hz = bpy.data.objects["Haspel"]; hz.location = V(WX - 1.05, 2.05, WZ)
for sx in (-1, 1):
    r = box("BrunnenDach%+d" % sx, (WX, 3.0, WZ + sx * 0.55), (2.7, 0.08, 1.3), "Dach", 0.01)
    r.rotation_euler = (sx * 0.55, 0, 0)
lathe("Eimer", (WX + 0.25, 0.92, WZ + 0.95), [(0.0, 0), (0.15, 0), (0.18, 0.3), (0.16, 0.3), (0.13, 0.02), (0.0, 0.02)], "Holz_Fass", 14)
cyl("Seil", (WX, 1.3, WZ), 0.012, 0.75, "Seil", 6)

# ---- Fässer, Kisten, Karren ----
def barrel(name, p, h=1.0, r=0.36):
    prof = [(r * 0.86, 0), (r * 0.97, h * 0.25), (r, h * 0.5), (r * 0.97, h * 0.75), (r * 0.86, h)]
    lathe(name + "-col", p, prof, "Holz_Fass", 20)
    for t in (0.1, 0.33, 0.67, 0.9):
        rr = r * (0.86 + 0.14 * math.sin(math.pi * t)) + 0.008
        lathe(name + "_Reif%.0f" % (t * 100), (p[0], p[1] + h * t - 0.03, p[2]), [(rr, 0), (rr + 0.006, 0.01), (rr + 0.006, 0.05), (rr, 0.06)], "Eisen", 20)
for i, (x, z) in enumerate([(-9.6, 6.6), (-8.8, 7.2), (-9.3, 7.8), (9.4, -16.5)]):
    barrel("Fass%d" % i, (x, 0, z))
barrel("FassOben", (-9.15, 1.0, 7.2), 0.9, 0.32)

def crate(name, c, s, rot=0.0):
    b = box(name + "-col", (c[0], c[1] + s / 2, c[2]), (s, s, s), "Holz_Kiste", 0.015, rot)
    for k, (dx, dz) in enumerate([(s / 2, 0), (-s / 2, 0), (0, s / 2), (0, -s / 2)]):
        ca, sa = math.cos(rot), math.sin(rot)
        x = c[0] + dx * ca + dz * sa; z = c[2] - dx * sa + dz * ca
        sz = (0.04, s * 0.98, 0.1) if dz == 0 else (0.1, s * 0.98, 0.04)
        bb = box(name + "_Leiste%d" % k, (x, c[1] + s / 2, z), sz, "Holz_Balken", 0.008, rot)
for i, (x, z, s, r) in enumerate([(8.6, 5.6, 0.8, 0.2), (9.5, 6.4, 0.7, -0.3), (8.9, 6.1, 0.6, 0.6), (-9.8, -15.8, 0.75, 0.1)]):
    crate("Kiste%d" % i, (x, 0 if i != 2 else 0.8, z), s, r)

# Karren
cart_x, cart_z = 7.8, -13.0
box("Karren-col", (cart_x, 0.72, cart_z), (1.3, 0.08, 2.1), "Holz_Balken", 0.015, 0.25)
for sx in (-1, 1):
    for dz in (0,):
        box("KarrenWand%+d" % sx, (cart_x + sx * 0.62 * math.cos(0.25), 0.95, cart_z - sx * 0.62 * math.sin(0.25)), (0.06, 0.4, 2.1), "Holz_Balken", 0.01, 0.25)
    w = lathe("Rad%+d" % sx, (0, 0, 0), [(0.0, -0.04), (0.45, -0.04), (0.45, 0.04), (0.0, 0.04)], "Holz_Balken", 20)
    w.rotation_euler = (0, math.pi / 2, 0.25)
    w.location = V(cart_x + sx * 0.75 * math.cos(0.25), 0.45, cart_z - sx * 0.75 * math.sin(0.25))
for k in range(2):
    d = box("Deichsel%d" % k, (cart_x - 0.35 + k * 0.7 - 0.6 * math.sin(0.25), 0.5, cart_z - 1.6), (0.07, 0.07, 1.6), "Holz_Balken", 0.01, 0.25)
    d.rotation_euler = (0.3, 0, 0.25)

# ---- Laternenpfähle am Weg ----
for i, (x, z) in enumerate([(-2.6, 3.5), (2.6, -12.5)]):
    cyl("Pfahl%d-col" % i, (x, 0, z), 0.07, 2.6, "Eisen", 10)
    lathe("PfahlFuss%d" % i, (x, 0, z), [(0.2, 0), (0.2, 0.15), (0.09, 0.4), (0.0, 0.4)], "Eisen", 10)
    lathe("Laterne%d" % i, (x, 2.6, z), [(0.0, 0), (0.12, 0), (0.17, 0.06), (0.15, 0.42), (0.2, 0.46), (0.05, 0.62), (0.0, 0.66)], "Eisen", 6)
    lathe("LaterneGlas%d" % i, (x, 2.66, z), [(0.0, 0), (0.135, 0), (0.135, 0.36), (0.0, 0.36)], "Glas_Laterne", 6)
    marker("Laterne_%d" % i, (x, 2.85, z))

# ---- Schneewehen an den Wänden ----
def drift(name, a, b, depth, h):
    a, b = Vector(a), Vector(b)
    L = (b - a).length
    n = max(8, int(L * 3))
    m = 7
    d = (b - a).normalized()
    side = Vector((-d.z, 0, d.x))
    bm = bmesh.new()
    rows = []
    for i in range(n + 1):
        t = i / n
        env = math.sin(math.pi * t) ** 0.35
        hh = h * env * (0.75 + 0.25 * math.sin(i * 1.3 + a.x) * math.sin(i * 0.7))
        row = []
        for j in range(m + 1):
            s = j / m
            p = a + d * (L * t) + side * (depth * s)
            y = hh * (1 - s) ** 1.6 + 0.02 - 0.06 * s
            row.append(bm.verts.new(V(p.x, y, p.z)))
        rows.append(row)
    for i in range(n):
        for j in range(m):
            bm.faces.new((rows[i][j], rows[i][j + 1], rows[i + 1][j + 1], rows[i + 1][j]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = obj(name, bm, "Schnee")
    for f in o.data.polygons:
        f.use_smooth = True
    # Normalen nach oben
    if o.data.polygons[0].normal.z < 0:
        bm = bmesh.new(); bm.from_mesh(o.data)
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
        bm.to_mesh(o.data); bm.free()
    return o
drift("Wehe_N1", (-11.2, 0, ZN + 0.05), (-2.6, 0, ZN + 0.05), 2.2, 0.45)
drift("Wehe_N2", (2.6, 0, ZN + 0.05), (11.2, 0, ZN + 0.05), 2.2, 0.45)
drift("Wehe_S1", (11.2, 0, ZS - 0.05), (2.8, 0, ZS - 0.05), 2.0, 0.5)
drift("Wehe_S2", (-2.8, 0, ZS - 0.05), (-11.2, 0, ZS - 0.05), 2.0, 0.5)
drift("Wehe_W", (-ARC_X + 0.4, 0, ZS - 1.0), (-ARC_X + 0.4, 0, ZN + 1.5), 1.6, 0.3)
drift("Wehe_O", (ARC_X - 0.4, 0, ZN + 1.5), (ARC_X - 0.4, 0, ZS - 1.0), 1.6, 0.3)
# Schnee auf dem Brunnendach / Kisten / Mauerkronen
for sx in (-1, 1):
    r = box("BrunnenSchnee%+d" % sx, (WX, 3.06, WZ + sx * 0.55), (2.6, 0.05, 1.2), "Schnee", 0.02)
    r.rotation_euler = (sx * 0.55, 0, 0)

# =====================================================================
#                              KORRIDOR
# =====================================================================
CW = 3.3            # halbe Breite innen
Z0 = ZN - FAC_T      # Beginn hinter der Fassade
Z1 = -58.0
CL = Z0 - Z1
czc = (Z0 + Z1) / 2
WALL_H = 4.6
WT = 0.8
box("KBoden-col", (0, -0.1, czc), (2 * CW + 2 * WT, 0.2, CL), "Platten_Innen", 0.0)
# Wände
west = box("KWandW-col", (-CW - WT / 2, WALL_H / 2 + 0.6, czc), (WT, WALL_H + 1.2, CL), "Stein_Wand", 0.0)
east = box("KWandO-col", (CW + WT / 2, WALL_H / 2 + 0.6, czc), (WT, WALL_H + 1.2, CL), "Stein_Wand", 0.0)
endw = box("KWandEnde-col", (0, 4.5, Z1 - WT / 2), (2 * CW + 2 * WT, 9, WT), "Stein_Wand", 0.0)
cutsW, cutsE = [], []
WIN_Z = [Z0 - 4.2 - k * 6.4 for k in range(5)]
for k, z in enumerate(WIN_Z):
    c, parts = window("KFenster%d" % k, (-CW - WT / 2, 1.15, z), "x", 1.35, 2.5, WT, "Glas_Mond")
    cutsW += c
    marker("Mondfenster_%d" % k, (-CW - WT - 0.5, 2.6, z))
subtract(west, cutsW)
# Ostwand: Türen in Nischen, Fackeln, Gemälde
DOOR_Z = [WIN_Z[1] - 0.2, WIN_Z[3] - 0.2]
for k, z in enumerate(DOOR_Z):
    cutsE.append(cutter((CW + 0.05, 0.0, z), "x", 1.5, 2.1, 0.5))
subtract(east, cutsE)
for k, z in enumerate(DOOR_Z):
    door("KTuer%d" % k, (CW + 0.18, 0.0, z), "x", 1.5, 2.1, thick=0.08, leaves=1)
    prism("KTuerBogen%d" % k, (CW - 0.02, 0, z), "x", arch_pts(1.9, 2.1), 0.12, "Stein_Trim")
    subtract(bpy.data.objects["KTuerBogen%d" % k], [cutter((CW - 0.02, -0.01, z), "x", 1.5, 2.1, 0.5)])
for k, z in enumerate(WIN_Z):
    # Fackeln gegenüber den Fenstern
    fx = CW - 0.03
    box("KHalter%d" % k, (fx - 0.12, 2.25, z), (0.24, 0.05, 0.05), "Eisen", 0.005)
    cyl("KSchale%d" % k, (fx - 0.26, 2.27, z), 0.07, 0.1, "Eisen", 10, r2=0.11)
    cyl("KStab%d" % k, (fx - 0.26, 1.95, z), 0.025, 0.35, "Holz_Balken", 8)
    marker("Fackel_K%d" % k, (fx - 0.26, 2.47, z))
PAINT_Z = [WIN_Z[0] - 0.2, WIN_Z[2] - 0.2, WIN_Z[4] - 0.2]
for k, z in enumerate(PAINT_Z):
    w, h = (1.3, 1.7) if k != 1 else (2.0, 1.4)
    o = prism("Bild%d" % k, (CW - 0.035, 2.0, z), "x", [(-w / 2, 0), (w / 2, 0), (w / 2, h), (-w / 2, h)], 0.02, "Gemaelde%d" % k, uv=True)
    fr = box("Rahmen%d" % k, (CW - 0.04, 2.0 + h / 2, z), (0.06, h + 0.2, w + 0.2), "Rahmen_Gold", 0.0)
    subtract(fr, [rect_cut((CW - 0.04, 2.0 + h / 2, z), (0.3, h, w))])
    bevel(fr, 0.025, 2)
# Holzvertäfelung unten
for sx in (-1, 1):
    x = sx * (CW - 0.03)
    for (za, zb) in ([(Z0, Z1)] if sx < 0 else [(Z0, DOOR_Z[0] + 0.95), (DOOR_Z[0] - 0.95, DOOR_Z[1] + 0.95), (DOOR_Z[1] - 0.95, Z1)]):
        L = za - zb
        box("Taefel%+d_%.0f" % (sx, za), (x, 0.6, (za + zb) / 2), (0.06, 1.2, L), "Holz_Taefel", 0.01)
        box("TaefelLeiste%+d_%.0f" % (sx, za), (x - sx * 0.02, 1.22, (za + zb) / 2), (0.1, 0.07, L), "Holz_Balken", 0.015)
        n = int(L / 0.9)
        for i in range(1, n):
            box("TaefelLatte%+d_%.0f_%d" % (sx, za, i), (x - sx * 0.02, 0.6, za - i * L / n), (0.04, 1.2, 0.07), "Holz_Balken", 0.008)
# Fenster-Laibungen im Taefel aussparen: Fenster liegen höher (Brüstung 1.15) -> passt.
# Gewölbe: spitzbogige Tonne + Gurtrippen
def vault():
    w = 2 * CW
    pts = arch_pts(w, 0.0, w * 0.75, 18)[1:-1]   # nur der Bogen
    bm = bmesh.new()
    rows = []
    nz = 1
    for zz in (Z0, Z1):
        rows.append([bm.verts.new(V(u, WALL_H + v, zz)) for u, v in pts])
    for i in range(len(pts) - 1):
        bm.faces.new((rows[0][i], rows[0][i + 1], rows[1][i + 1], rows[1][i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = obj("Gewoelbe", bm, "Putz")
    so = o.modifiers.new("so", "SOLIDIFY"); so.thickness = 0.35; so.offset = 1.0
    bake(o)
    for p in o.data.polygons:
        p.use_smooth = True
    # Normalen nach innen (unten)
    me = o.data
    c = sum((p.center for p in me.polygons), Vector()) / len(me.polygons)
    for k in range(int(CL / 3.2) + 1):
        zz = Z0 - k * CL / int(CL / 3.2)
        bm = bmesh.new()
        inner, outer = [], []
        for u, v in pts:
            p = Vector((u, v + 0.0, 0))
            n = Vector((u, v - (-0.0), 0))
            inner.append((u * 0.985, v - 0.12))
            outer.append((u, v))
        ring = []
        for (ui, vi), (uo, vo) in zip(inner, outer):
            ring.append([bm.verts.new(V(ui, WALL_H + vi, zz + 0.16)), bm.verts.new(V(ui, WALL_H + vi, zz - 0.16)),
                         bm.verts.new(V(uo, WALL_H + vo + 0.02, zz - 0.16)), bm.verts.new(V(uo, WALL_H + vo + 0.02, zz + 0.16))])
        for i in range(len(ring) - 1):
            A, B = ring[i], ring[i + 1]
            for q in range(4):
                bm.faces.new((A[q], A[(q + 1) % 4], B[(q + 1) % 4], B[q]))
        bm.faces.new(ring[0][::-1]); bm.faces.new(ring[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        r = obj("Rippe%d" % k, bm, "Stein_Trim")
        # Konsolen
        for sx in (-1, 1):
            box("Konsole%d%+d" % (k, sx), (sx * (CW - 0.12), WALL_H - 0.15, zz), (0.3, 0.4, 0.4), "Stein_Trim", 0.03)
vault()
box("KGesims_W", (-CW + 0.06, WALL_H - 0.02, czc), (0.2, 0.18, CL), "Stein_Trim", 0.02)
box("KGesims_O", (CW - 0.06, WALL_H - 0.02, czc), (0.2, 0.18, CL), "Stein_Trim", 0.02)
# Läufer
box("Teppich", (0, 0.006, czc - 0.5), (2.2, 0.012, CL - 2.4), "Teppich", 0.0)
# Rüstungen (stilisiert: Platten aus Grundkörpern) und Bänke
def armor(name, p, yaw):
    parts = []
    def B(n, c, s, m="Ruestung", bev=0.02):
        parts.append(box(name + n, (p[0] + c[0], p[1] + c[1], p[2] + c[2]), s, m, bev))
    def L(n, c, prof, m="Ruestung"):
        parts.append(lathe(name + n, (p[0] + c[0], p[1] + c[1], p[2] + c[2]), prof, m, 16))
    B("_Sockel-col", (0, 0.1, 0), (0.7, 0.2, 0.7), "Stein_Trim", 0.03)
    for sx in (-1, 1):
        L("_Bein%+d" % sx, (sx * 0.11, 0.2, 0), [(0.06, 0), (0.08, 0.1), (0.065, 0.45), (0.08, 0.5), (0.085, 0.85), (0.1, 0.95)])
        L("_Arm%+d" % sx, (sx * 0.3, 0.75, 0), [(0.05, 0), (0.06, 0.3), (0.07, 0.36), (0.065, 0.62), (0.09, 0.7), (0.0, 0.72)])
        L("_Schulter%+d" % sx, (sx * 0.27, 1.38, 0), [(0.0, 0), (0.14, 0.02), (0.13, 0.1), (0.0, 0.14)])
    L("_Rumpf", (0, 1.0, 0), [(0.17, 0), (0.2, 0.12), (0.22, 0.3), (0.21, 0.42), (0.12, 0.5), (0.0, 0.52)])
    L("_Helm", (0, 1.5, 0), [(0.0, 0), (0.1, 0.0), (0.12, 0.1), (0.12, 0.2), (0.09, 0.3), (0.0, 0.33)])
    B("_Visier", (0, 1.62, 0.1), (0.14, 0.03, 0.04), "Eisen", 0.005)
    cyl(name + "_Lanze", (p[0] + 0.38, p[1] + 0.2, p[2] + 0.05), 0.018, 2.3, "Holz_Balken", 8)
    lathe(name + "_Spitze", (p[0] + 0.38, p[1] + 2.5, p[2] + 0.05), [(0.04, 0), (0.0, 0.25)], "Ruestung", 8)
    # alles um die Mitte drehen
    for o in parts + [bpy.data.objects[name + "_Lanze"], bpy.data.objects[name + "_Spitze"]]:
        pass
armor("Ruestung0", (-CW + 0.55, 0, WIN_Z[1] - 3.2), 0)
armor("Ruestung1", (-CW + 0.55, 0, WIN_Z[3] - 3.2), 0)
for k, z in enumerate([WIN_Z[0] - 3.1, WIN_Z[2] - 3.2]):
    box("KBank%d-col" % k, (CW - 0.35, 0.48, z), (0.4, 0.07, 1.6), "Holz_Balken", 0.015)
    for dz in (-0.65, 0.65):
        box("KBankBein%d%+.0f" % (k, dz), (CW - 0.35, 0.24, z + dz), (0.36, 0.48, 0.07), "Holz_Balken", 0.01)
# Ende: großes Fenster + Tür
c, parts = window("KEndfenster", (0, 2.4, Z1 - WT / 2), "z", 2.4, 3.6, WT, "Glas_Mond")
subtract(endw, c)
marker("Mondfenster_Ende", (0, 4.5, Z1 - WT - 0.6))
# Banner zwischen den Fenstern
for k in range(4):
    z = (WIN_Z[k] + WIN_Z[k + 1]) / 2
    pts = [(-0.4, 0), (0.0, 0.25), (0.4, 0), (0.4, 2.2), (-0.4, 2.2)]
    prism("Banner%d" % k, (-CW + 0.06, 2.1, z), "x", pts, 0.02, "Banner%d" % (k % 4), uv=True)
    cyl("BannerStange%d" % k, (-CW + 0.09, 4.33, z - 0.5), 0.02, 1.0, "Holz_Balken", 8).rotation_euler = (math.pi / 2, 0, 0)
    bs = bpy.data.objects["BannerStange%d" % k]; bs.location = V(-CW + 0.09, 4.33, z - 0.5)

marker("Spawn", (0, 0.1, 4.0), 0.0)
marker("Spawn_Korridor", (0, 0.1, Z0 - 2.0), 0.0)

# ---------- Aufräumen + Export ----------
for o in list(CUT.objects):
    bpy.data.objects.remove(o)
for o in SC.collection.objects:
    if o.type == "MESH" and not o.data.polygons:
        continue
bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", export_yup=True, export_apply=True,
                          export_materials="EXPORT", export_normals=True, export_texcoords=True,
                          export_vertex_color="ACTIVE", export_all_vertex_colors=False if False else True)
print("OK", OUT, len(SC.collection.objects))
