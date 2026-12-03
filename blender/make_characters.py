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
def make_robe(name, rings, open_front, folds=1.0, seg=56, mats=('robe', 'lining'), thick=0.012, trim=0.0, trim_z=99.0):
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
            fc = bm.faces.new((rows[r][i], rows[r][i + 1], rows[r + 1][i + 1], rows[r + 1][i]))
            if trim and abs(a) < op + trim and z > trim_z:
                fc.material_index = 1
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    ob.data.materials.append(get_mat(mats[0]))
    ob.data.materials.append(get_mat(mats[1]))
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


def make_sleeve(name, path, radii, seg=20, mats=('robe', 'lining'), cuff=True):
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
            fc = bm.faces.new((rows[r][i], rows[r][i + 1], rows[r + 1][i + 1], rows[r + 1][i]))
            if cuff and r == len(rows) - 2: fc.material_index = 1
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.reverse_faces(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    ob.data.materials.append(get_mat(mats[0])); ob.data.materials.append(get_mat(mats[1])); ob.data.materials.append(get_mat(mats[1]))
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



# ---------------- Kopf (modelliert, mit UV für aufgemaltes Gesicht) ----------------
def _g(p, c, s):
    d = (p[0] - c[0]) ** 2 + (p[1] - c[1]) ** 2 + (p[2] - c[2]) ** 2
    return math.exp(-d / (s * s))


def _sstep(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def head_shape(p, H):
    """p = Richtung auf Einheitskugel (vorne = -Y). Liefert verformten Punkt (normiert)."""
    x, y, z = p
    f = -y
    X, Y, Z = x, y, z
    if z < 0:
        t = -z
        X *= 1 - H.get('jaw', 0.3) * t ** 1.6
        if y > 0: Y *= 1 - 0.4 * t ** 1.4
    if y > 0 and z > -0.3: Y *= 1 + H.get('back', 0.1) * (1 - abs(z))
    # Schläfen
    X -= math.copysign(0.05, x) * _g(p, (math.copysign(0.9, x), -0.35, 0.35), 0.3)
    if f > 0:
        # Nase: Rücken von der Nasenwurzel bis zur Spitze
        nz, A = H.get('nose_z', -0.16), H.get('nose', 0.2)
        top = 0.22
        if nz - 0.1 < z < top:
            k = (top - z) / (top - nz)           # 0 oben .. 1 an der Spitze
            prof = A * (0.25 + 0.75 * min(1.0, k) ** 1.3) if z >= nz else A * max(0.0, 1 - (nz - z) / 0.1) ** 0.6
            w = 0.09 + 0.07 * min(1.0, k)
            Y -= prof * math.exp(-(x / w) ** 2) * _sstep(0.5, 0.9, f)
        Y -= H.get('nose_tip', 0.05) * _g(p, (0, -1, nz), 0.11)
        for sx in (-1, 1):
            Y -= 0.45 * H.get('nose_tip', 0.05) * _g(p, (sx * 0.13, -0.97, nz + 0.02), 0.08)
            Y += H.get('socket', 0.04) * _g(p, (sx * 0.33, -0.93, 0.1), 0.15)        # Augenhöhlen
            Y -= H.get('brow', 0.03) * _g(p, (sx * 0.31, -0.93, 0.28), 0.16)         # Brauenwulst
            Y -= H.get('cheek', 0.04) * _g(p, (sx * 0.5, -0.8, -0.18), 0.24)         # Wangen
            j = H.get('jowl', 0.0) * _g(p, (sx * 0.55, -0.65, -0.62), 0.3)           # Hängebacken
            X += sx * j; Z -= 0.6 * j; Y -= 0.4 * j
        Y -= H.get('lip', 0.04) * _g(p, (0, -0.97, -0.4), 0.15)
        Y -= 0.7 * H.get('lip', 0.04) * _g(p, (0, -0.95, -0.5), 0.12)
        Y += 0.025 * math.exp(-((z + 0.45) / 0.022) ** 2) * math.exp(-(x / 0.2) ** 2)   # Mundspalte
        Y -= H.get('chin', 0.05) * _g(p, (0, -0.85, -0.8), 0.25)
    return (X, Y, Z)


def sphere_dirs(useg, vseg):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=useg, v_segments=vseg, radius=1.0)
    return bm


def set_uv_sphere(bm, orig, scale_u=1.0):
    uvl = bm.loops.layers.uv.new('UVMap')
    for face in bm.faces:
        us = []
        for lp in face.loops:
            x, y, z = orig[lp.vert.index]
            u = 0.5 + math.atan2(x, -y) / (2 * math.pi)
            us.append(u)
        if max(us) - min(us) > 0.5:
            us = [u + 1 if u < 0.5 else u for u in us]
        for lp, u in zip(face.loops, us):
            z = orig[lp.vert.index][2]
            lp[uvl].uv = (u * scale_u, (z + 1) / 2)


def make_head(name, H, center, size, mat='face'):
    bm = sphere_dirs(72, 48)
    bm.verts.ensure_lookup_table()
    orig = {}
    for v in bm.verts:
        p = tuple(v.co.normalized())
        orig[v.index] = p
        X, Y, Z = head_shape(p, H)
        v.co = Vector((center[0] + X * size[0], center[1] + Y * size[1], center[2] + Z * size[2]))
    set_uv_sphere(bm, orig)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    ob.data.materials.append(get_mat(mat))
    return ob


def make_ears(name, H, center, size, scale=1.0, mat='skin'):
    objs = []
    for sx in (-1, 1):
        p = (sx * 0.98, -0.02, -0.02)
        X, Y, Z = head_shape(p, H)
        loc = (center[0] + X * size[0], center[1] + Y * size[1] + 0.005, center[2] + Z * size[2])
        o = blob(name + ('L' if sx > 0 else 'R'), loc, (0.012 * scale, 0.026 * scale, 0.04 * scale), mat, rot=(0.15, sx * 0.0, sx * -0.25))
        # Ohrmuschel nach hinten kippen
        for v in o.data.vertices:
            d = v.co - Vector(loc)
            v.co.x += sx * 0.012 * scale * max(0.0, -d.y / (0.026 * scale))
        objs.append(o)
    return objs


def make_hair(name, H, center, size, region, thick, locks, mat='hair', ext=None):
    """region(p)->Abstand zum Haaransatz (+ = Haar). locks: Liste (alpha, beta0, beta1, sweep, width, out, drop)."""
    bm = sphere_dirs(56, 36)
    orig = {}
    for v in bm.verts:
        p = tuple(v.co.normalized()); orig[v.index] = p
        d = region(p)
        k = _sstep(-0.04, 0.06, d)
        r = (1 - 0.06) + (thick(p) + 0.06) * k
        X, Y, Z = head_shape(p, H)
        v.co = Vector((center[0] + X * r * size[0], center[1] + Y * r * size[1], center[2] + Z * r * size[2]))
    # nur Flächen behalten, die (teilweise) Haar sind
    kill = [f for f in bm.faces if max(region(orig[v.index]) for v in f.verts) < -0.06]
    bmesh.ops.delete(bm, geom=kill, context='FACES')
    uvl = bm.loops.layers.uv.new('UVMap')
    for face in bm.faces:
        for lp in face.loops:
            x, y, z = orig[lp.vert.index]
            lp[uvl].uv = ((math.atan2(x, -y) / (2 * math.pi) + 0.5) * 3, math.acos(max(-1, min(1, z))) / math.pi * 2)
    # Strähnen
    for (al, b0, b1, sw, w, out, drop) in locks:
        n = 10
        pts = []
        for i in range(n + 1):
            t = i / n
            b = b0 + (b1 - b0) * t
            a = al + sw * t
            p = (math.sin(b) * math.sin(a), -math.sin(b) * math.cos(a), math.cos(b))
            X, Y, Z = head_shape(p, H)
            r = 1 + thick(p) * 1.0 + 0.04 * math.sin(math.pi * t) + out * t ** 2.2
            pts.append(Vector((center[0] + X * r * size[0], center[1] + Y * r * size[1], center[2] + Z * r * size[2])))
        if drop > 0:  # lang herabhängend
            last = pts[-1]
            rad = Vector((last.x - center[0], last.y - center[1], 0))
            rad = rad.normalized() if rad.length > 1e-6 else Vector((0, 1, 0))
            for i in range(1, 7):
                t = i / 6
                pts.append(last + Vector((0, 0, -drop * t)) + rad * (0.012 * math.sin(math.pi * t) + 0.01 * t))
        m = len(pts)
        rows = []
        for i, P in enumerate(pts):
            T = (pts[min(m - 1, i + 1)] - pts[max(0, i - 1)]).normalized()
            Nn = (P - Vector(center)).normalized()
            Bn = T.cross(Nn).normalized()
            Nn = Bn.cross(T).normalized()
            t = i / (m - 1)
            ww = w * (1 - t) ** 0.6 * size[0] + 0.0015
            th = ww * 0.45
            row = []
            for j in range(7):
                q = 2 * math.pi * j / 6
                row.append(bm.verts.new(P + Bn * math.cos(q) * ww + Nn * math.sin(q) * th))
            rows.append(row)
        for i in range(m - 1):
            for j in range(6):
                fce = bm.faces.new((rows[i][j], rows[i][j + 1], rows[i + 1][j + 1], rows[i + 1][j]))
                for k2, lp in enumerate(fce.loops):
                    jj = j + (1 if k2 in (1, 2) else 0); ii = i + (1 if k2 in (2, 3) else 0)
                    lp[uvl].uv = (jj / 6 * 0.25 + (hash((al, b0)) % 7) * 0.13, ii / (m - 1) * 1.5)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    ob.data.materials.append(get_mat(mat))
    return ob


def make_hand(name, wrist, tip, side, mats=('skin',), glove_split=None):
    """Fäustling-artige Hand mit Daumen (Blobs + Voxel-Remesh)."""
    w, t = Vector(wrist), Vector(tip)
    d = (t - w); L = d.length; d.normalize()
    parts = []
    c = w + d * (L * 0.45)
    parts.append(blob(name + 'p', c, (0.02, 0.042, 0.045), mats[0]))
    for i, off in enumerate((-0.027, -0.009, 0.009, 0.025)):
        fl = 0.04 if i in (1, 2) else 0.034
        fc = w + d * (L * 0.95 + fl * 0.4) + Vector((side * -0.006, off, 0))
        parts.append(blob(name + 'f%d' % i, fc, (0.0105, 0.0105, fl * 0.62), mats[0], rot=(0.0, side * -0.18, 0)))
    parts.append(blob(name + 't', w + d * (L * 0.55) + Vector((side * -0.016, -0.034, 0.0)), (0.011, 0.011, 0.028), mats[0], rot=(0.5, side * 0.4, 0)))
    bpy.ops.object.select_all(action='DESELECT')
    for o in parts: o.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    ob = parts[0]; ob.name = name
    rm = ob.modifiers.new('rm', 'REMESH'); rm.mode = 'VOXEL'; rm.voxel_size = 0.0035
    sm = ob.modifiers.new('sm', 'SMOOTH'); sm.factor = 0.8; sm.iterations = 6
    dc = ob.modifiers.new('dc', 'DECIMATE'); dc.ratio = 0.3
    bake(ob)
    for p in ob.data.polygons: p.use_smooth = True
    if glove_split is not None:
        ob.data.materials.clear(); ob.data.materials.append(get_mat(mats[1])); ob.data.materials.append(get_mat(mats[0]))
        for p in ob.data.polygons:
            p.material_index = 0 if p.center.z > glove_split else 1
    return ob


def make_shell(name, center, size, keep, rot=(0, 0, 0), mats=('robe', 'lining'), thick=0.01):
    """Halbschale (z. B. Kapuze): keep(p) entscheidet welche Teile der Kugel bleiben."""
    bm = sphere_dirs(24, 14)
    kill = [f for f in bm.faces if not keep(f.calc_center_median())]
    bmesh.ops.delete(bm, geom=kill, context='FACES')
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    ob.scale = size; ob.rotation_euler = rot; ob.location = center
    bpy.context.view_layer.update(); me.transform(ob.matrix_world); ob.matrix_world.identity()
    ob.data.materials.append(get_mat(mats[0])); ob.data.materials.append(get_mat(mats[1]))
    so = ob.modifiers.new('solid', 'SOLIDIFY'); so.thickness = thick; so.offset = -1.0; so.material_offset = 1
    sub = ob.modifiers.new('sub', 'SUBSURF'); sub.levels = 1
    bake(ob)
    for p in ob.data.polygons: p.use_smooth = True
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
# Haar-Frisuren (Strähnen-Listen)
# =====================================================================
import random


def zt_mop(f):
    return -0.5 + 1.0 * _sstep(-0.6, 0.85, f)


def locks_mop(seed):
    R = random.Random(seed); L = []
    for k in range(15):  # Pony, zur Seite gestrichen, unregelmäßig
        a = -0.85 + 1.7 * k / 14 + R.uniform(-0.06, 0.06)
        L.append((a, R.uniform(0.15, 0.4), 1.12 + 0.3 * abs(a) ** 2 + R.uniform(-0.08, 0.1), 0.35 + R.uniform(-0.15, 0.15), R.uniform(0.17, 0.23), R.uniform(0.1, 0.2), 0))
    for k in range(40):  # Seiten + Hinterkopf, Spitzen stehen etwas ab
        a = 0.85 + (2 * math.pi - 1.7) * k / 39 + R.uniform(-0.06, 0.06)
        fe = math.cos(a)
        b1 = math.acos(max(-0.95, min(0.95, zt_mop(fe) - 0.08))) + R.uniform(-0.12, 0.12)
        L.append((a, R.uniform(0.25, 0.7), b1, R.uniform(-0.2, 0.2), R.uniform(0.16, 0.22), R.uniform(0.1, 0.22), 0))
    for k in range(16):  # Wirbel oben, strubbelig
        a = R.uniform(0, 2 * math.pi)
        L.append((a, 0.04, R.uniform(0.6, 0.95), R.uniform(-0.5, 0.5), 0.22, R.uniform(0.06, 0.18), 0))
    return L


def locks_long(seed):
    R = random.Random(seed); L = []
    for sgn in (-1, 1):  # Scheitel, Strähnen nach außen
        for k in range(7):
            a = sgn * (0.08 + 0.12 * k)
            L.append((a, 0.15, 1.15 + 0.05 * k, sgn * 0.5, 0.17, 0.08, 0))
    for k in range(40):  # lang, über die Schultern
        a = 0.95 + (2 * math.pi - 1.9) * k / 39 + R.uniform(-0.04, 0.04)
        L.append((a, R.uniform(0.25, 0.6), 1.85, R.uniform(-0.1, 0.1), R.uniform(0.15, 0.2), 0.12, R.uniform(0.14, 0.2)))
    for k in range(10):
        a = R.uniform(0, 2 * math.pi)
        L.append((a, 0.05, 0.8, R.uniform(-0.3, 0.3), 0.2, 0.04, 0))
    return L


def locks_filch(seed):
    R = random.Random(seed); L = []
    for k in range(80):  # strähnig, lang, vom Haarkranz herab
        a = 0.9 + (2 * math.pi - 1.8) * k / 79 + R.uniform(-0.05, 0.05)
        L.append((a, R.uniform(0.9, 1.2), R.uniform(1.6, 1.85), R.uniform(-0.15, 0.15), R.uniform(0.07, 0.11), R.uniform(0.04, 0.1), R.uniform(0.12, 0.24)))
    for k in range(6):  # ein paar Haare quer über die Glatze
        a = R.uniform(-0.6, 0.6) + math.pi * 0.5 * (1 if k % 2 else -1)
        L.append((a, 0.6, 1.1, -0.9 if a > 0 else 0.9, 0.025, 0.0, 0))
    return L


def tube(name, pts, radii, mat, seg=10):
    bm = bmesh.new(); rows = []
    m = len(pts)
    for i, P in enumerate(pts):
        P = Vector(P)
        T = (Vector(pts[min(m - 1, i + 1)]) - Vector(pts[max(0, i - 1)])).normalized()
        A = Vector((0, 0, 1)) if abs(T.z) < 0.9 else Vector((1, 0, 0))
        N = T.cross(A).normalized(); Bn = T.cross(N)
        rows.append([bm.verts.new(P + (N * math.cos(2 * math.pi * j / seg) + Bn * math.sin(2 * math.pi * j / seg)) * radii[i]) for j in range(seg)])
    for i in range(m - 1):
        for j in range(seg):
            bm.faces.new((rows[i][j], rows[i][(j + 1) % seg], rows[i + 1][(j + 1) % seg], rows[i + 1][j]))
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    ob.data.materials.append(get_mat(mat))
    return ob


# =====================================================================
# Schüler (ca. 1,65 m mit Kopf, großer Kopf wie im Spielstil der 2000er)
# =====================================================================
def student():
    reset()
    P = {
        'pelvis': (0, 0, 0.84), 'spine': (0, 0, 1.0), 'chest': (0, 0.005, 1.18), 'neck': (0, 0, 1.33), 'headb': (0, -0.01, 1.4),
        'shL': (0.17, 0, 1.28), 'elL': (0.2, 0.0, 1.02), 'wrL': (0.215, -0.03, 0.8), 'haL': (0.22, -0.04, 0.76),
        'shR': (-0.17, 0, 1.28), 'elR': (-0.2, 0.0, 1.02), 'wrR': (-0.215, -0.03, 0.8), 'haR': (-0.22, -0.04, 0.76),
        'hipL': (0.085, 0, 0.8), 'knL': (0.09, -0.01, 0.45), 'anL': (0.09, 0.01, 0.08), 'toL': (0.09, -0.1, 0.03),
        'hipR': (-0.085, 0, 0.8), 'knR': (-0.09, -0.01, 0.45), 'anR': (-0.09, 0.01, 0.08), 'toR': (-0.09, -0.1, 0.03),
    }
    E = [('pelvis', 'spine'), ('spine', 'chest'), ('chest', 'neck'), ('neck', 'headb'),
         ('chest', 'shL'), ('shL', 'elL'), ('elL', 'wrL'), ('wrL', 'haL'),
         ('chest', 'shR'), ('shR', 'elR'), ('elR', 'wrR'), ('wrR', 'haR'),
         ('pelvis', 'hipL'), ('hipL', 'knL'), ('knL', 'anL'), ('anL', 'toL'),
         ('pelvis', 'hipR'), ('hipR', 'knR'), ('knR', 'anR'), ('anR', 'toR')]
    R = {'pelvis': (0.13, 0.1), 'spine': (0.12, 0.085), 'chest': (0.145, 0.095), 'neck': 0.047, 'headb': 0.04,
         'shL': 0.055, 'elL': 0.042, 'wrL': 0.03, 'haL': 0.02,
         'shR': 0.055, 'elR': 0.042, 'wrR': 0.03, 'haR': 0.02,
         'hipL': 0.075, 'knL': 0.05, 'anL': 0.038, 'toL': (0.042, 0.032),
         'hipR': 0.075, 'knR': 0.05, 'anR': 0.038, 'toR': (0.042, 0.032)}

    def region(c):
        if c.z > 1.31: return 'skin'
        if abs(c.x) > 0.19 and c.z < 0.82: return 'skin'
        if c.z < 0.13: return 'shoes'
        if c.z < 0.82: return 'trousers'
        if c.z > 1.285 and abs(c.x) < 0.05 and c.y < 0: return 'shirt'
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

    # Kopf
    HC, HS = (0, -0.014, 1.5), (0.134, 0.14, 0.14)
    H = dict(nose=0.24, nose_z=-0.15, nose_tip=0.08, socket=0.045, brow=0.03, cheek=0.08, lip=0.05, chin=0.06, jaw=0.22, back=0.1)
    head = make_head('head', H, HC, HS)
    ears = make_ears('ear', H, HC, HS, 1.0)
    mop = make_hair('hair_mop', H, HC, HS, lambda p: p[2] - zt_mop(-p[1]), lambda p: 0.08 + 0.03 * max(0.0, p[2]), locks_mop(5))
    lng = make_hair('hair_long', H, HC, HS, lambda p: p[2] - (zt_mop(-p[1]) + 0.05), lambda p: 0.08 + 0.03 * max(0.0, p[2]), locks_long(7))
    for o in [head, mop, lng] + ears:
        skin_to(o, rig, B, allowed=['head'])
    hands = []
    for s_, side in ((1, 'L'), (-1, 'R')):
        h = make_hand('hand' + side, P['wr' + side], (s_ * 0.225, -0.045, 0.69), s_)
        skin_to(h, rig, B, allowed=['hand.' + side]); hands.append(h)
    collar = []

    # Umhang: vorne offen (Pullover sichtbar), Futter als Borte an der Vorderkante, unten weit
    rings = [(0.08, 0.35, 0.29), (0.3, 0.3, 0.24), (0.55, 0.25, 0.2), (0.8, 0.205, 0.155), (1.0, 0.195, 0.135), (1.15, 0.21, 0.14), (1.25, 0.22, 0.135), (1.3, 0.195, 0.115), (1.345, 0.105, 0.08)]
    robe = make_robe('robe', rings, lambda z: 0.4 if z < 1.3 else 0.55, folds=1.1, trim=0.13, trim_z=0.0)
    skin_to(robe, rig, B, allowed=['hips', 'spine', 'chest', 'neck'])
    sl = []
    for s_, side in ((1, 'L'), (-1, 'R')):
        path = [(s_ * 0.165, 0, 1.31), (s_ * 0.19, 0, 1.2), (s_ * 0.2, 0, 1.02), (s_ * 0.212, -0.02, 0.9), (s_ * 0.222, -0.035, 0.8), (s_ * 0.226, -0.04, 0.77)]
        o = make_sleeve('sleeve' + side, path, [0.062, 0.067, 0.074, 0.098, 0.13, 0.138])
        skin_to(o, rig, B, allowed=['upper_arm.' + side, 'forearm.' + side, 'chest'])
        sl.append(o)
    hood = make_shell('hood', (0, 0.105, 1.235), (0.145, 0.07, 0.1), lambda c: c.z < 0.3, rot=(-0.45, 0, 0))
    skin_to(hood, rig, B, allowed=['chest', 'neck'])
    export('student', [rig, body, robe, hood, head, mop, lng] + ears + hands + sl + collar)


# =====================================================================
# Filch (gebeugt, langer Mantel, Schal, ca. 1,75 m)
# =====================================================================
def filch():
    reset()
    P = {
        'pelvis': (0, 0, 0.86), 'spine': (0, -0.02, 1.04), 'chest': (0, -0.07, 1.22), 'neck': (0, -0.15, 1.37), 'headb': (0, -0.19, 1.43),
        'shL': (0.19, -0.04, 1.3), 'elL': (0.22, -0.08, 1.04), 'wrL': (0.22, -0.13, 0.82), 'haL': (0.22, -0.15, 0.78),
        'shR': (-0.19, -0.04, 1.3), 'elR': (-0.22, -0.08, 1.04), 'wrR': (-0.22, -0.13, 0.82), 'haR': (-0.22, -0.15, 0.78),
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
         'shL': 0.06, 'elL': 0.045, 'wrL': 0.032, 'haL': 0.02,
         'shR': 0.06, 'elR': 0.045, 'wrR': 0.032, 'haR': 0.02,
         'hipL': 0.075, 'knL': 0.052, 'anL': 0.04, 'toL': (0.045, 0.034),
         'hipR': 0.075, 'knR': 0.052, 'anR': 0.04, 'toR': (0.045, 0.034)}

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

    # Kopf: lang, Hängebacken, große Hakennase, tiefe Augen, Halbglatze mit langen Strähnen
    HC, HS = (0, -0.2, 1.52), (0.104, 0.122, 0.15)
    HS = (0.112, 0.125, 0.152)
    H = dict(nose=0.42, nose_z=-0.22, nose_tip=0.11, socket=0.08, brow=0.07, cheek=0.02, jowl=0.09, lip=0.03, chin=0.02, jaw=0.1, back=0.08)
    head = make_head('head', H, HC, HS)
    ears = make_ears('ear', H, HC, HS, 1.2)
    hair = make_hair('hair', H, HC, HS, lambda p: min(0.58 - p[2], p[2] + 0.35, 0.3 + p[1]), lambda p: 0.03, locks_filch(9))
    for o in [head, hair] + ears:
        skin_to(o, rig, B, allowed=['head'])
    hands = []
    for s_, side in ((1, 'L'), (-1, 'R')):
        h = make_hand('hand' + side, P['wr' + side], (s_ * 0.225, -0.16, 0.7), s_, mats=('skin', 'glove'), glove_split=0.745)
        skin_to(h, rig, B, allowed=['hand.' + side]); hands.append(h)

    # Mantel bis zu den Knöcheln, oben etwas offen (Weste sichtbar), Buckel hinten
    def ring_y(z):
        return -0.075 * max(0.0, (z - 0.95) / 0.4)
    rings = [(0.1, 0.34, 0.27), (0.3, 0.3, 0.23), (0.55, 0.26, 0.19), (0.82, 0.215, 0.155), (1.0, 0.205, 0.15), (1.15, 0.225, 0.16), (1.27, 0.23, 0.16), (1.34, 0.19, 0.13), (1.4, 0.09, 0.075)]
    robe = make_robe('coat', rings, lambda z: 0.32 if z > 1.02 else (0.08 if z > 0.5 else 0.18), folds=1.0, mats=('coat', 'lining'), trim=0.07, trim_z=1.0)
    for v in robe.data.vertices:
        z = v.co.z
        v.co.y += ring_y(z)
        if v.co.y > 0 and 1.1 < z < 1.38:
            v.co.y += 0.05 * math.sin((z - 1.1) / 0.28 * math.pi)
    skin_to(robe, rig, B, allowed=['hips', 'spine', 'chest', 'neck'])
    sl = []
    for s_, side in ((1, 'L'), (-1, 'R')):
        path = [(s_ * 0.185, -0.04, 1.33), (s_ * 0.205, -0.06, 1.2), (s_ * 0.22, -0.08, 1.04), (s_ * 0.222, -0.11, 0.92), (s_ * 0.222, -0.13, 0.82)]
        o = make_sleeve('sleeve' + side, path, [0.065, 0.07, 0.07, 0.08, 0.088], mats=('coat', 'lining'), cuff=False)
        skin_to(o, rig, B, allowed=['upper_arm.' + side, 'forearm.' + side, 'chest'])
        sl.append(o)
    # hochgeschlagener Kragen
    collar = make_robe('collar', [(1.3, 0.175, 0.14), (1.38, 0.165, 0.135), (1.47, 0.16, 0.13)], lambda z: 0.75, folds=0.3, mats=('coat', 'lining'), thick=0.014)
    for v in collar.data.vertices:
        v.co.y += -0.1 + 0.03 * (v.co.z - 1.3) / 0.17
    skin_to(collar, rig, B, allowed=['chest', 'neck'])
    # Schal: um den Hals, ein Ende hängt vorne herunter
    pts, rad = [], []
    for i in range(25):
        a = -math.pi * 0.5 + 2 * math.pi * i / 24
        pts.append((0.085 * math.cos(a), -0.15 + 0.075 * math.sin(a), 1.355 + 0.01 * math.sin(a * 3)))
        rad.append(0.028)
    scarf = tube('scarf', pts, rad, 'scarf', seg=10)
    end = tube('scarfEnd', [(0.03, -0.225, 1.35), (0.045, -0.235, 1.25), (0.05, -0.24, 1.14), (0.052, -0.235, 1.05)], [0.026, 0.024, 0.024, 0.025], 'scarf')
    for o in (scarf, end):
        sm = o.modifiers.new('sub', 'SUBSURF'); sm.levels = 1; bake(o)
        for p in o.data.polygons: p.use_smooth = True
    for v in end.data.vertices: v.co.x *= 1.0
    skin_to(scarf, rig, B, allowed=['chest', 'neck']); skin_to(end, rig, B, allowed=['chest'])
    export('filch', [rig, body, robe, collar, head, hair, scarf, end] + ears + hands + sl)


student()
filch()
