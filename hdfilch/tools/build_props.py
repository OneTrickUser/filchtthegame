# Requisiten für die HD-Demo: Filchs Laterne (Ursprung = oberer Griffring). Blender headless.
import bpy, bmesh, math
from mathutils import Vector
OUT = "/home/user/filchtthegame/hdfilch/assets/char/laterne.glb"
bpy.ops.wm.read_factory_settings(use_empty=True)
SC = bpy.context.scene
V = lambda x, y, z: Vector((x, -z, y))

def mat(name, col, metal=0.0, rough=0.5, emit=None):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*col, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    if emit:
        b.inputs["Emission Color"].default_value = (*emit, 1)
        b.inputs["Emission Strength"].default_value = 0.6
    return m
M_IRON = mat("Laterne_Eisen", (0.07, 0.065, 0.06), 1.0, 0.55)
M_GLASS = mat("Laterne_Glas", (0.35, 0.22, 0.1), 0.0, 0.15, (0.85, 0.45, 0.16))
M_WAX = mat("Laterne_Kerze", (0.9, 0.85, 0.72), 0.0, 0.6, (1.0, 0.7, 0.4))

def add(bm, name, m, smooth=False):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); SC.collection.objects.link(o)
    me.materials.append(m)
    if smooth:
        for p in me.polygons:
            p.use_smooth = True
    return o

def box(name, c, s, m):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co = Vector((v.co.x * s[0], -v.co.z * s[2], v.co.y * s[1])) + V(*c)
    return add(bm, name, m)

def cyl(name, c, r, h, m, seg=16, r2=None):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r, radius2=r if r2 is None else r2, depth=h)
    for v in bm.verts:
        v.co = v.co + V(*c)
    return add(bm, name, m, True)

H = 0.26   # Gesamthöhe unter dem Ring
# Griffring
bm = bmesh.new()
bmesh.ops.create_circle(bm, segments=20, radius=0.035)
for v in bm.verts:
    v.co = Vector((v.co.x, 0, v.co.y - 0.035))
o = add(bm, "Ring", M_IRON)
sk = o.modifiers.new("s", "SKIN")
for v in o.data.skin_vertices[0].data:
    v.radius = (0.004, 0.004)
o.modifiers.new("sub", "SUBSURF").levels = 1
# Sechseckige Sturmlaterne: gestuftes Dach, Lüftungskragen, Profilboden, Eckstäbe, Drahtkorb, Kerze mit Flamme
M_BRASS = mat("Laterne_Messing", (0.6, 0.42, 0.18), 1.0, 0.4); M_FL = mat("Laterne_Flamme", (1, 0.6, 0.2), 0.0, 1.0, (1.0, 0.55, 0.18))
def prof(name, pts, m, seg=6, bev=0.0016, smooth=False, rot=0.0):
    bm = bmesh.new(); R = []
    for r, y in pts: R.append([bm.verts.new(V(math.cos(a) * r, y, math.sin(a) * r)) for a in [rot + 2 * math.pi * k / seg for k in range(seg)]])
    for A, B_ in zip(R, R[1:]):
        for k in range(seg): bm.faces.new((A[k], B_[k], B_[(k + 1) % seg], A[(k + 1) % seg]))
    bm.faces.new(R[0]); bm.faces.new(R[-1][::-1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = add(bm, name, m, smooth)
    if bev: b = o.modifiers.new("b", "BEVEL"); b.width = bev; b.segments = 2; b.limit_method = "ANGLE"; b.angle_limit = 0.5
    return o
def rod(name, a, b, r, m, seg=8):
    a, b = V(*a), V(*b); bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r, radius2=r, depth=(b - a).length)
    q = (b - a).to_track_quat("Z", "Y")
    for v in bm.verts: v.co = q @ v.co + (a + b) / 2
    return add(bm, name, m, True)
prof("Knauf", [(0.004, -0.062), (0.011, -0.068), (0.013, -0.075), (0.008, -0.083), (0.016, -0.088)][::-1], M_BRASS, 16, 0, True)
prof("Haube", [(0.020, -0.084), (0.032, -0.092), (0.036, -0.100), (0.034, -0.103)][::-1], M_IRON, 6)
prof("Kragen", [(0.028, -0.100), (0.028, -0.114)][::-1], M_IRON, 6)
prof("Dach", [(0.034, -0.112), (0.050, -0.122), (0.074, -0.140), (0.080, -0.146), (0.080, -0.151), (0.068, -0.153)][::-1], M_IRON, 6)
prof("Rand", [(0.0815, -0.1455), (0.0815, -0.1505)][::-1], M_BRASS, 6, 0.001)
prof("Boden", [(0.066, -0.288), (0.072, -0.292), (0.076, -0.298), (0.076, -0.304), (0.062, -0.310), (0.050, -0.318), (0.050, -0.323)][::-1], M_IRON, 6)
prof("Rand2", [(0.0775, -0.2985), (0.0775, -0.3035)][::-1], M_BRASS, 6, 0.001)
for k in range(6):
    a, b = [2 * math.pi * (k + q) / 6 for q in (0, 1)]; R1 = 0.063
    pa, pb = (math.cos(a) * R1, math.sin(a) * R1), (math.cos(b) * R1, math.sin(b) * R1)
    rod("Strebe", (pa[0], -0.150, pa[1]), (pa[0], -0.291, pa[1]), 0.0036, M_IRON)
    for y in (-0.193, -0.248): rod("Draht", (pa[0] * 1.03, y, pa[1] * 1.03), (pb[0] * 1.03, y, pb[1] * 1.03), 0.0016, M_IRON, 6)
    bm = bmesh.new(); vs = [bm.verts.new(V(p[0] * .985, y, p[1] * .985)) for p, y in ((pa, -.152), (pb, -.152), (pb, -.290), (pa, -.290))]; f = bm.faces.new(vs)
    uvl = bm.loops.layers.uv.new("UV")
    for l, uv in zip(f.loops, ((0, 0), (1, 0), (1, 1), (0, 1))): l[uvl].uv = uv
    add(bm, "Glas", M_GLASS)
prof("Kerze", [(0.0165, -0.290), (0.017, -0.245), (0.0155, -0.240), (0.009, -0.243)], M_WAX, 18, 0, True)
rod("Docht", (0, -0.243, 0), (0.001, -0.231, 0), 0.0011, M_IRON, 6)
prof("Flamme", [(0.001, -0.236), (0.0048, -0.231), (0.0068, -0.223), (0.0060, -0.212), (0.0036, -0.200), (0.0012, -0.189), (0.0002, -0.184)], M_FL, 14, 0, True)
e = bpy.data.objects.new("Licht", None); SC.collection.objects.link(e); e.location = V(0, -0.2, 0)
bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", export_yup=True, export_apply=True)
print("OK", OUT)
