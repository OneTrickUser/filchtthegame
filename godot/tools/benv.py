# Baut Burghof + Korridor für die HD-Demo in Blender (headless, pip-Paket „bpy“) und exportiert assets/env/hof.glb.
# Koordinaten im Skript sind Godot-Koordinaten (Y oben, -Z Norden); umgerechnet wird in V().
# Materialnamen werden in Godot durch echte PBR-Materialien ersetzt (scripts/world.gd).
# Leere Objekte („Fackel_…“, „Fenster_…“, „Spawn“) markieren Stellen für Lichter/Effekte.
import bpy, bmesh, math, random, sys
from mathutils import Vector, Matrix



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

TMPSC = bpy.data.scenes.new("tmp")
def bake(o):
    # nur dieses Objekt (und seine Bool-Partner) auswerten
    if o.name not in TMPSC.collection.objects:
        TMPSC.collection.objects.link(o)
    for q in EXTRA:
        if q.name not in TMPSC.collection.objects:
            TMPSC.collection.objects.link(q)
    TMPSC.view_layers[0].update()
    dg = TMPSC.view_layers[0].depsgraph
    dg.update()
    ev = o.evaluated_get(dg)
    me = bpy.data.meshes.new_from_object(ev)
    o.modifiers.clear()
    old = o.data
    o.data = me
    bpy.data.meshes.remove(old)
    for q in list(TMPSC.collection.objects):
        TMPSC.collection.objects.unlink(q)
    return o
EXTRA = []

def bevel(o, w=0.03, seg=2, angle=40):
    # direkt im Mesh (ohne Modifier): sonst wertet Blender jedes Mal die ganze Szene aus
    bm = bmesh.new(); bm.from_mesh(o.data)
    lim = math.radians(angle)
    ed = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > lim]
    if ed:
        bmesh.ops.bevel(bm, geom=ed, offset=w, segments=seg, profile=0.5, affect="EDGES", clamp_overlap=True)
    bm.to_mesh(o.data); bm.free()
    return o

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
    zu = tuple(prof[0]) == tuple(prof[-1])      # geschlossenes Profil (Ring, Radreifen): keine Deckel
    if prof[0][0] > 0.001 and not zu:
        bm.faces.new([rings[k][0] for k in range(seg)][::-1])
    if prof[-1][0] > 0.001 and not zu:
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
    EXTRA.extend(cutters)
    m = o.modifiers.new("bool", "BOOLEAN")
    m.operation = "DIFFERENCE"
    m.operand_type = "COLLECTION"
    m.collection = tmp
    m.solver = "EXACT"
    bake(o)
    EXTRA.clear()
    for c in list(tmp.objects):
        bpy.data.objects.remove(c)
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


def export(out):
    for o in list(CUT.objects):
        bpy.data.objects.remove(o)
    bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_yup=True, export_apply=True, export_materials="EXPORT",
                              export_normals=True, export_texcoords=True, export_vertex_color="ACTIVE", export_all_vertex_colors=True)
    print("OK", out, len(SC.collection.objects), "Objekte", sum(len(o.data.polygons) for o in SC.collection.objects if o.type == "MESH"), "Flächen")

def join(objs, name):
    objs = [o for o in objs if o.type == "MESH"]
    if not objs:
        return None
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    if len(objs) > 1:
        bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    o.name = name; o.data.name = name
    return o

def rot(o, x=0.0, y=0.0, z=0.0):
    # Drehung um Godot-Achsen
    o.rotation_euler = (Matrix.Rotation(y, 3, "Z") @ Matrix.Rotation(-z, 3, "Y") @ Matrix.Rotation(x, 3, "X")).to_euler()
    return o

def tube(name, pts, r, mat, seg=10, closed=False):
    # runder Stab entlang Punkten (Godot-Koordinaten); r Zahl oder Liste
    P = [Vector(p) for p in pts]; n = len(P); bm = bmesh.new(); rings = []; up = None
    for i in range(n):
        a = P[(i + 1) % n] if (closed or i < n - 1) else P[i]; b = P[i - 1] if (closed or i > 0) else P[i]
        t = (a - b).normalized()
        if up is None:
            up = Vector((0, 1, 0)) if abs(t.y) < 0.9 else Vector((1, 0, 0))
        s = t.cross(up).normalized(); up = s.cross(t).normalized()
        rr = r[i] if isinstance(r, (list, tuple)) else r
        rings.append([bm.verts.new(V(*(P[i] + s * math.cos(2 * math.pi * k / seg) * rr + up * math.sin(2 * math.pi * k / seg) * rr))) for k in range(seg)])
    m = n if closed else n - 1
    for i in range(m):
        A, B = rings[i], rings[(i + 1) % n]
        for k in range(seg):
            bm.faces.new((A[k], A[(k + 1) % seg], B[(k + 1) % seg], B[k]))
    if not closed:
        bm.faces.new(rings[0]); bm.faces.new(rings[-1][::-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = obj(name, bm, mat); smooth_by_angle(o, 50); return o

def cylx(name, c, r, h, mat, axis="z", seg=24, bev=0.0, r2=None):
    o = cyl(name, (0, -h / 2, 0), r, h, mat, seg, r2, bev); bpy.context.view_layer.update()
    # Mesh in den Ursprung holen, dann drehen
    o.data.transform(Matrix.Translation(o.location)); o.location = (0, 0, 0)
    if axis == "z": rot(o, x=math.pi / 2)
    elif axis == "x": rot(o, z=-math.pi / 2)
    o.location = V(*c); return o

PROP_SEEN = set()
def prop(name):
    # alles, was seit dem letzten Aufruf gebaut wurde, wird EIN Objekt (mehrere Materialien)
    l = [o for o in SC.collection.objects if o.type == "MESH" and o.name not in PROP_SEEN]
    o = join(l, name); PROP_SEEN.add(o.name); return o
