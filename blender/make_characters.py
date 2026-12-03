# Erzeugt die Figuren (Körper + Kleidung + Skelett) als .glb
# Aufruf:  /home/user/bpyenv/bin/python blender/make_characters.py
# Blender-Koordinaten: Z = oben, Figur schaut nach -Y (wird im glTF zu +Z)
import bpy, bmesh, math, os, sys
from mathutils import Vector

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets')
os.makedirs(OUT, exist_ok=True)


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def get_mat(name):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    return m


# ---------------- Skelett ----------------
def make_armature(name, B):
    arm = bpy.data.armatures.new(name + '_rig')
    ob = bpy.data.objects.new(name + '_rig', arm)
    bpy.context.scene.collection.objects.link(ob)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode='EDIT')
    eb = {}
    for bname, (h, t, parent) in B.items():
        b = arm.edit_bones.new(bname)
        b.head = Vector(h); b.tail = Vector(t)
        b.roll = 0
        eb[bname] = b
    for bname, (h, t, parent) in B.items():
        if parent:
            eb[bname].parent = eb[parent]
            eb[bname].use_connect = False
    bpy.ops.object.mode_set(mode='OBJECT')
    return ob


def seg_dist(p, a, b):
    ab = b - a
    t = max(0.0, min(1.0, (p - a).dot(ab) / max(1e-9, ab.dot(ab))))
    return (p - (a + ab * t)).length


def skin_to(ob_mesh, ob_arm, B, allowed=None, rules=None):
    """Gewichte: nächstgelegene Knochen (weich zwischen den zwei nächsten)."""
    names = [n for n in B if (allowed is None or n in allowed)]
    groups = {n: ob_mesh.vertex_groups.new(name=n) for n in B}
    for v in ob_mesh.data.vertices:
        p = v.co
        cand = names
        if rules:
            c2 = rules(p)
            if c2: cand = c2
        ds = sorted(((seg_dist(p, Vector(B[n][0]), Vector(B[n][1])), n) for n in cand))
        d0, n0 = ds[0]
        if len(ds) > 1:
            d1, n1 = ds[1]
            w0 = 1.0 / max(1e-4, d0) ** 4
            w1 = 1.0 / max(1e-4, d1) ** 4
            s = w0 + w1
            if w1 / s > 0.08:
                groups[n0].add([v.index], w0 / s, 'REPLACE')
                groups[n1].add([v.index], w1 / s, 'REPLACE')
                continue
        groups[n0].add([v.index], 1.0, 'REPLACE')
    mod = ob_mesh.modifiers.new('Armature', 'ARMATURE')
    mod.object = ob_arm
    ob_mesh.parent = ob_arm


def bake(ob):
    """Modifikatoren anwenden."""
    dg = bpy.context.evaluated_depsgraph_get()
    ev = ob.evaluated_get(dg)
    me = bpy.data.meshes.new_from_object(ev)
    ob.modifiers.clear()
    old = ob.data
    ob.data = me
    bpy.data.meshes.remove(old)


# ---------------- Körper (Skin-Modifikator) ----------------
def make_body(name, pts, edges, radii, region):
    me = bpy.data.meshes.new(name)
    keys = list(pts.keys())
    idx = {k: i for i, k in enumerate(keys)}
    me.from_pydata([pts[k] for k in keys], [(idx[a], idx[b]) for a, b in edges], [])
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    sk = ob.modifiers.new('skin', 'SKIN')
    sk.use_smooth_shade = True
    sv = me.skin_vertices[0].data
    for k, i in idx.items():
        r = radii.get(k, 0.04)
        sv[i].radius = r if isinstance(r, tuple) else (r, r)
        sv[i].use_root = (k == 'pelvis')
    sub = ob.modifiers.new('sub', 'SUBSURF')
    sub.levels = 2
    bake(ob)
    for poly in ob.data.polygons:
        poly.use_smooth = True
    # Materialbereiche
    mats = []
    for poly in ob.data.polygons:
        c = poly.center
        mname = region(c)
        if mname not in mats:
            mats.append(mname)
            ob.data.materials.append(get_mat(mname))
        poly.material_index = mats.index(mname)
    return ob


# ---------------- Umhang / Mantel ----------------
def make_robe(name, rings, open_front, folds=1.0, seg=56, mats=('robe', 'lining'), thick=0.012):
    """rings: Liste (z, rx, ry) von unten nach oben. open_front(z) -> halber Öffnungswinkel."""
    bm = bmesh.new()
    rows = []
    ztop, zbot = rings[-1][0], rings[0][0]
    for (z, rx, ry) in rings:
        k = (ztop - z) / (ztop - zbot)
        row = []
        for i in range(seg + 1):
            a = -math.pi + 2 * math.pi * i / seg  # 0 = vorne (-Y)
            f = 1 + folds * k * (0.045 * math.sin(a * 9) + 0.025 * math.sin(a * 5 + 1.3)) + folds * k * 0.012 * math.sin(a * 17)
            x = rx * math.sin(a) * f
            y = -ry * math.cos(a) * f
            row.append(bm.verts.new((x, y, z)))
        rows.append(row)
    for r in range(len(rows) - 1):
        z = (rings[r][0] + rings[r + 1][0]) / 2
        op = open_front(z)
        for i in range(seg):
            a = -math.pi + 2 * math.pi * (i + 0.5) / seg
            if abs(a) < op:
                continue
            bm.faces.new((rows[r][i], rows[r][i + 1], rows[r + 1][i + 1], rows[r + 1][i]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    ob.data.materials.append(get_mat(mats[0]))
    ob.data.materials.append(get_mat(mats[1]))
    so = ob.modifiers.new('solid', 'SOLIDIFY')
    so.thickness = thick
    so.offset = 1.0
    so.material_offset = 1
    so.use_rim = True
    so.material_offset_rim = 0
    bake(ob)
    for p in ob.data.polygons: p.use_smooth = True
    return ob


def make_sleeve(name, path, radii, seg=20, mats=('robe', 'lining')):
    bm = bmesh.new()
    rows = []
    for (p, r) in zip(path, radii):
        row = []
        for i in range(seg + 1):
            a = 2 * math.pi * i / seg
            f = 1 + 0.05 * math.sin(a * 5)
            row.append(bm.verts.new((p[0] + r * math.cos(a) * f, p[1] + r * math.sin(a) * f, p[2])))
        rows.append(row)
    for r in range(len(rows) - 1):
        for i in range(seg):
            bm.faces.new((rows[r][i], rows[r][i + 1], rows[r + 1][i + 1], rows[r + 1][i]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.reverse_faces(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    ob.data.materials.append(get_mat(mats[0])); ob.data.materials.append(get_mat(mats[1]))
    so = ob.modifiers.new('solid', 'SOLIDIFY'); so.thickness = 0.01; so.offset = 1.0; so.material_offset = 1
    sub = ob.modifiers.new('sub', 'SUBSURF'); sub.levels = 1
    bake(ob)
    for p in ob.data.polygons: p.use_smooth = True
    return ob


def blob(name, loc, scale, mat, rot=(0, 0, 0)):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=16, v_segments=10, radius=1.0)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    ob.scale = scale; ob.location = loc; ob.rotation_euler = rot
    bpy.context.view_layer.update()
    me.transform(ob.matrix_world); ob.matrix_world.identity()
    for p in me.polygons: p.use_smooth = True
    ob.data.materials.append(get_mat(mat))
    return ob


def export(name, objs):
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    path = os.path.abspath(os.path.join(OUT, name + '.glb'))
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', use_selection=True, export_skins=True,
                              export_animations=False, export_yup=True, export_apply=False,
                              export_materials='PLACEHOLDER' if False else 'EXPORT')
    print('EXPORT', path, os.path.getsize(path))


# =====================================================================
# Schüler (ca. 1,50 m Körper; Kopf kommt aus dem Spiel)
# =====================================================================
def student():
    reset()
    P = {
        'pelvis': (0, 0, 0.84), 'spine': (0, 0, 1.0), 'chest': (0, 0.005, 1.18), 'neck': (0, 0, 1.33), 'headb': (0, -0.01, 1.4),
        'shL': (0.17, 0, 1.28), 'elL': (0.2, 0.0, 1.02), 'wrL': (0.215, -0.03, 0.8), 'haL': (0.22, -0.04, 0.73),
        'shR': (-0.17, 0, 1.28), 'elR': (-0.2, 0.0, 1.02), 'wrR': (-0.215, -0.03, 0.8), 'haR': (-0.22, -0.04, 0.73),
        'hipL': (0.085, 0, 0.8), 'knL': (0.09, -0.01, 0.45), 'anL': (0.09, 0.01, 0.08), 'toL': (0.09, -0.1, 0.03),
        'hipR': (-0.085, 0, 0.8), 'knR': (-0.09, -0.01, 0.45), 'anR': (-0.09, 0.01, 0.08), 'toR': (-0.09, -0.1, 0.03),
    }
    E = [('pelvis', 'spine'), ('spine', 'chest'), ('chest', 'neck'), ('neck', 'headb'),
         ('chest', 'shL'), ('shL', 'elL'), ('elL', 'wrL'), ('wrL', 'haL'),
         ('chest', 'shR'), ('shR', 'elR'), ('elR', 'wrR'), ('wrR', 'haR'),
         ('pelvis', 'hipL'), ('hipL', 'knL'), ('knL', 'anL'), ('anL', 'toL'),
         ('pelvis', 'hipR'), ('hipR', 'knR'), ('knR', 'anR'), ('anR', 'toR')]
    R = {'pelvis': (0.13, 0.1), 'spine': (0.12, 0.085), 'chest': (0.145, 0.095), 'neck': 0.045, 'headb': 0.04,
         'shL': 0.055, 'elL': 0.042, 'wrL': 0.032, 'haL': (0.035, 0.022),
         'shR': 0.055, 'elR': 0.042, 'wrR': 0.032, 'haR': (0.035, 0.022),
         'hipL': 0.075, 'knL': 0.05, 'anL': 0.038, 'toL': (0.04, 0.03),
         'hipR': 0.075, 'knR': 0.05, 'anR': 0.038, 'toR': (0.04, 0.03)}

    def region(c):
        if c.z > 1.31: return 'skin'
        if abs(c.x) > 0.19 and c.z < 0.82: return 'skin'
        if c.z < 0.13: return 'shoes'
        if c.z < 0.82: return 'trousers'
        if c.z > 1.27 and abs(c.x) < 0.07 and c.y < 0: return 'shirt'
        return 'sweater'

    body = make_body('body', P, E, R, region)

    B = {
        'hips': (P['pelvis'], P['spine'], None),
        'spine': (P['spine'], P['chest'], 'hips'),
        'chest': (P['chest'], P['neck'], 'spine'),
        'neck': (P['neck'], P['headb'], 'chest'),
        'head': (P['headb'], (0, -0.01, 1.62), 'neck'),
        'upper_arm.L': (P['shL'], P['elL'], 'chest'), 'forearm.L': (P['elL'], P['wrL'], 'upper_arm.L'), 'hand.L': (P['wrL'], P['haL'], 'forearm.L'),
        'upper_arm.R': (P['shR'], P['elR'], 'chest'), 'forearm.R': (P['elR'], P['wrR'], 'upper_arm.R'), 'hand.R': (P['wrR'], P['haR'], 'forearm.R'),
        'thigh.L': (P['hipL'], P['knL'], 'hips'), 'shin.L': (P['knL'], P['anL'], 'thigh.L'), 'foot.L': (P['anL'], P['toL'], 'shin.L'),
        'thigh.R': (P['hipR'], P['knR'], 'hips'), 'shin.R': (P['knR'], P['anR'], 'thigh.R'), 'foot.R': (P['anR'], P['toR'], 'shin.R'),
    }
    rig = make_armature('student', B)
    skin_to(body, rig, B, rules=lambda p: (['hips', 'spine', 'thigh.L', 'thigh.R'] if p.z > 0.7 and p.z < 0.9 and abs(p.x) < 0.17 else None))

    # Umhang: vorne offen (Pullover sichtbar), unten weit
    rings = [(0.1, 0.33, 0.27), (0.3, 0.29, 0.23), (0.55, 0.24, 0.19), (0.8, 0.2, 0.15), (1.0, 0.19, 0.13), (1.15, 0.205, 0.135), (1.25, 0.215, 0.13), (1.3, 0.19, 0.11), (1.34, 0.1, 0.075)]
    robe = make_robe('robe', rings, lambda z: 0.36 if z < 1.3 else 0.5, folds=1.0)
    skin_to(robe, rig, B, allowed=['hips', 'spine', 'chest', 'neck'])
    # Ärmel (weit, unten ausgestellt)
    sl = []
    for s, side in ((1, 'L'), (-1, 'R')):
        path = [(s * 0.165, 0, 1.31), (s * 0.19, 0, 1.2), (s * 0.2, 0, 1.02), (s * 0.212, -0.02, 0.9), (s * 0.22, -0.03, 0.8)]
        o = make_sleeve('sleeve' + side, path, [0.06, 0.065, 0.068, 0.085, 0.105])
        skin_to(o, rig, B, allowed=['upper_arm.' + side, 'forearm.' + side, 'chest'])
        sl.append(o)
    hood = blob('hood', (0, 0.1, 1.29), (0.14, 0.07, 0.06), 'robe', rot=(0.5, 0, 0))
    skin_to(hood, rig, B, allowed=['chest', 'neck'])
    export('student', [rig, body, robe, hood] + sl)


# =====================================================================
# Filch (gebeugt, langer Mantel, ca. 1,75 m)
# =====================================================================
def filch():
    reset()
    P = {
        'pelvis': (0, 0, 0.86), 'spine': (0, -0.02, 1.04), 'chest': (0, -0.07, 1.22), 'neck': (0, -0.15, 1.37), 'headb': (0, -0.19, 1.43),
        'shL': (0.19, -0.04, 1.3), 'elL': (0.22, -0.08, 1.04), 'wrL': (0.22, -0.13, 0.82), 'haL': (0.22, -0.15, 0.75),
        'shR': (-0.19, -0.04, 1.3), 'elR': (-0.22, -0.08, 1.04), 'wrR': (-0.22, -0.13, 0.82), 'haR': (-0.22, -0.15, 0.75),
        'hipL': (0.09, 0, 0.82), 'knL': (0.095, -0.03, 0.46), 'anL': (0.095, 0.01, 0.08), 'toL': (0.095, -0.12, 0.03),
        'hipR': (-0.09, 0, 0.82), 'knR': (-0.095, -0.03, 0.46), 'anR': (-0.095, 0.01, 0.08), 'toR': (-0.095, -0.12, 0.03),
        'hump': (0, 0.06, 1.24),
    }
    E = [('pelvis', 'spine'), ('spine', 'chest'), ('chest', 'neck'), ('neck', 'headb'), ('chest', 'hump'),
         ('chest', 'shL'), ('shL', 'elL'), ('elL', 'wrL'), ('wrL', 'haL'),
         ('chest', 'shR'), ('shR', 'elR'), ('elR', 'wrR'), ('wrR', 'haR'),
         ('pelvis', 'hipL'), ('hipL', 'knL'), ('knL', 'anL'), ('anL', 'toL'),
         ('pelvis', 'hipR'), ('hipR', 'knR'), ('knR', 'anR'), ('anR', 'toR')]
    R = {'pelvis': (0.14, 0.11), 'spine': (0.13, 0.1), 'chest': (0.16, 0.11), 'hump': (0.13, 0.1), 'neck': 0.05, 'headb': 0.045,
         'shL': 0.06, 'elL': 0.045, 'wrL': 0.034, 'haL': (0.038, 0.024),
         'shR': 0.06, 'elR': 0.045, 'wrR': 0.034, 'haR': (0.038, 0.024),
         'hipL': 0.075, 'knL': 0.052, 'anL': 0.04, 'toL': (0.042, 0.032),
         'hipR': 0.075, 'knR': 0.052, 'anR': 0.04, 'toR': (0.042, 0.032)}

    def region(c):
        if c.z > 1.34: return 'skin'
        if abs(c.x) > 0.19 and c.z < 0.84: return 'skin'
        if c.z < 0.13: return 'shoes'
        if c.z < 0.84: return 'trousers'
        if c.y < -0.05 and abs(c.x) < 0.09 and c.z < 1.33: return 'vest'
        return 'coat'

    body = make_body('body', P, E, R, region)
    B = {
        'hips': (P['pelvis'], P['spine'], None),
        'spine': (P['spine'], P['chest'], 'hips'),
        'chest': (P['chest'], P['neck'], 'spine'),
        'neck': (P['neck'], P['headb'], 'chest'),
        'head': (P['headb'], (0, -0.2, 1.65), 'neck'),
        'upper_arm.L': (P['shL'], P['elL'], 'chest'), 'forearm.L': (P['elL'], P['wrL'], 'upper_arm.L'), 'hand.L': (P['wrL'], P['haL'], 'forearm.L'),
        'upper_arm.R': (P['shR'], P['elR'], 'chest'), 'forearm.R': (P['elR'], P['wrR'], 'upper_arm.R'), 'hand.R': (P['wrR'], P['haR'], 'forearm.R'),
        'thigh.L': (P['hipL'], P['knL'], 'hips'), 'shin.L': (P['knL'], P['anL'], 'thigh.L'), 'foot.L': (P['anL'], P['toL'], 'shin.L'),
        'thigh.R': (P['hipR'], P['knR'], 'hips'), 'shin.R': (P['knR'], P['anR'], 'thigh.R'), 'foot.R': (P['anR'], P['toR'], 'shin.R'),
    }
    rig = make_armature('filch', B)
    skin_to(body, rig, B, rules=lambda p: (['hips', 'spine', 'thigh.L', 'thigh.R'] if p.z > 0.7 and p.z < 0.92 and abs(p.x) < 0.17 else None))

    # Mantel bis zu den Knöcheln, oben etwas offen (Weste sichtbar), Buckel hinten
    def ring_y(z):
        return -0.075 * max(0.0, (z - 0.95) / 0.4)  # nach vorn geneigt
    rings = []
    for (z, rx, ry) in [(0.1, 0.33, 0.26), (0.3, 0.3, 0.23), (0.55, 0.26, 0.19), (0.82, 0.215, 0.155), (1.0, 0.205, 0.15), (1.15, 0.225, 0.16), (1.27, 0.23, 0.16), (1.34, 0.19, 0.13), (1.4, 0.09, 0.075)]:
        rings.append((z, rx, ry))
    robe = make_robe('coat', rings, lambda z: 0.32 if z > 1.02 else (0.08 if z > 0.5 else 0.18), folds=0.9, mats=('coat', 'lining'))
    # Neigung + Buckel einarbeiten
    for v in robe.data.vertices:
        z = v.co.z
        v.co.y += ring_y(z)
        if v.co.y > 0 and 1.1 < z < 1.38:
            v.co.y += 0.05 * math.sin((z - 1.1) / 0.28 * math.pi)
    skin_to(robe, rig, B, allowed=['hips', 'spine', 'chest', 'neck'])
    sl = []
    for s, side in ((1, 'L'), (-1, 'R')):
        path = [(s * 0.185, -0.04, 1.33), (s * 0.205, -0.06, 1.2), (s * 0.22, -0.08, 1.04), (s * 0.222, -0.11, 0.92), (s * 0.222, -0.13, 0.83)]
        o = make_sleeve('sleeve' + side, path, [0.065, 0.07, 0.07, 0.08, 0.092], mats=('coat', 'lining'))
        skin_to(o, rig, B, allowed=['upper_arm.' + side, 'forearm.' + side, 'chest'])
        sl.append(o)
    collar = blob('collar', (0, -0.11, 1.36), (0.13, 0.11, 0.05), 'coat', rot=(0.5, 0, 0))
    skin_to(collar, rig, B, allowed=['chest', 'neck'])
    export('filch', [rig, body, robe, collar] + sl)


student()
filch()
