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
# Dach (Kegel) + Boden
cyl("Dach", (0, -0.09, 0), 0.085, 0.05, M_IRON, 8, 0.02)
cyl("Kappe", (0, -0.06, 0), 0.025, 0.02, M_IRON, 8)
box("Deckel", (0, -0.117, 0), (0.14, 0.012, 0.14), M_IRON)
box("Boden", (0, -0.30, 0), (0.15, 0.022, 0.15), M_IRON)
cyl("Fuss", (0, -0.318, 0), 0.05, 0.014, M_IRON, 8)
# Eckstreben
for sx in (-1, 1):
    for sz in (-1, 1):
        box("Strebe", (sx * 0.064, -0.21, sz * 0.064), (0.012, 0.18, 0.012), M_IRON)
# Glas (4 Seiten) + Gitter
for k in range(4):
    a = k * math.pi / 2
    c = (math.sin(a) * 0.062, -0.21, math.cos(a) * 0.062)
    g = box("Glas", c, (0.118 if k % 2 == 0 else 0.004, 0.17, 0.004 if k % 2 == 0 else 0.118), M_GLASS)
    for y in (-0.16, -0.26):
        box("Band", (c[0] * 1.06, y, c[2] * 1.06), (0.12 if k % 2 == 0 else 0.006, 0.006, 0.006 if k % 2 == 0 else 0.12), M_IRON)
cyl("Kerze", (0, -0.255, 0), 0.016, 0.06, M_WAX, 12)
e = bpy.data.objects.new("Licht", None); SC.collection.objects.link(e); e.location = V(0, -0.2, 0)
bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", export_yup=True, export_apply=True)
print("OK", OUT)
