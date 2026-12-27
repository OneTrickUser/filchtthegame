# Gemälde mit der Obstschale (Eingang zur Küche): Stillleben mit Cycles gerendert, danach zu Ölfarbe verstrichen.
# → assets/tex/obstbild/bild.jpg (ohne Birne) und birne.png (nur die Birne, freigestellt)
import bpy, bmesh, math, random, os, sys
from mathutils import Vector
AUS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "tex", "obstbild"); os.makedirs(AUS, exist_ok=True)
TMP = sys.argv[1] if len(sys.argv) > 1 else "/tmp"
random.seed(8); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
def mat(name, col, rough=.4, spec=.5, col2=None, scale=6., sss=0., metal=0., bump=0.):
    m = bpy.data.materials.new(name); m.use_nodes = True; n = m.node_tree.nodes; l = m.node_tree.links; b = n["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*col, 1); b.inputs["Roughness"].default_value = rough; b.inputs["Metallic"].default_value = metal
    if "Subsurface Weight" in b.inputs: b.inputs["Subsurface Weight"].default_value = sss; b.inputs["Subsurface Radius"].default_value = (.05, .03, .02)
    if col2:
        t = n.new("ShaderNodeTexNoise"); t.inputs["Scale"].default_value = scale; t.inputs["Detail"].default_value = 6
        r = n.new("ShaderNodeValToRGB"); r.color_ramp.elements[0].position = .38; r.color_ramp.elements[1].position = .64; r.color_ramp.elements[0].color = (*col, 1); r.color_ramp.elements[1].color = (*col2, 1)
        c = n.new("ShaderNodeTexCoord"); l.new(c.outputs["Object"], t.inputs["Vector"]); l.new(t.outputs["Fac"], r.inputs["Fac"]); l.new(r.outputs["Color"], b.inputs["Base Color"])
    if bump:
        t = n.new("ShaderNodeTexNoise"); t.inputs["Scale"].default_value = 40; q = n.new("ShaderNodeBump"); q.inputs["Strength"].default_value = bump; l.new(t.outputs["Fac"], q.inputs["Height"]); l.new(q.outputs["Normal"], b.inputs["Normal"])
    return m
def dreh(name, prof, m, seg=48, loc=(0, 0, 0), rot=(0, 0, 0), wob=0.0):
    bm = bmesh.new(); G = []
    for r, z in prof: G.append([bm.verts.new((r * (1 + wob * S(3 * 2 * pi * k / seg)) * C(2 * pi * k / seg), r * (1 + wob * S(3 * 2 * pi * k / seg)) * S(2 * pi * k / seg), z)) for k in range(seg)])
    for a, b in zip(G, G[1:]):
        for k in range(seg): bm.faces.new((a[k], a[(k + 1) % seg], b[(k + 1) % seg], b[k]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); o = bpy.data.objects.new(name, me); sc.collection.objects.link(o); me.materials.append(m); o.location = loc; o.rotation_euler = rot
    for p in me.polygons: p.use_smooth = True
    s = o.modifiers.new("s", "SUBSURF"); s.levels = s.render_levels = 2; return o
def rohr(P, r, m):
    cu = bpy.data.curves.new("c", "CURVE"); cu.dimensions = "3D"; cu.bevel_depth = r; cu.bevel_resolution = 4; sp = cu.splines.new("NURBS"); sp.points.add(len(P) - 1); sp.use_endpoint_u = True
    for q, p in zip(sp.points, P): q.co = (*p, 1)
    o = bpy.data.objects.new("c", cu); sc.collection.objects.link(o); cu.materials.append(m); return o
def blatt(loc, rot, s, m):
    bm = bmesh.new(); G = []
    for i in range(9):
        t = i / 8; w = .34 * S(pi * t ** .8) * (1 - .3 * t); G.append([bm.verts.new((t, w * v, -.12 * t * t + .10 * abs(v) + .02 * S(t * 20) * v)) for v in (-1, -.5, 0, .5, 1)])
    for a, b in zip(G, G[1:]):
        for k in range(4): bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]))
    me = bpy.data.meshes.new("b"); bm.to_mesh(me); o = bpy.data.objects.new("b", me); sc.collection.objects.link(o); me.materials.append(m); o.location = loc; o.rotation_euler = rot; o.scale = (s,) * 3
    for p in me.polygons: p.use_smooth = True
holz = mat("tisch", (.10, .045, .018), .35, col2=(.17, .08, .03), scale=3); tuch = mat("tuch", (.16, .02, .018), .85, col2=(.23, .035, .025), scale=9)
silber = mat("silber", (.72, .70, .64), .22, metal=1.); wand = mat("wand", (.022, .017, .012), .9, col2=(.05, .034, .02), scale=1.3)
apfel = mat("apfel", (.42, .02, .012), .22, col2=(.62, .28, .04), scale=3.2, sss=.1); gruen = mat("gapfel", (.22, .33, .04), .25, col2=(.42, .42, .08), scale=3, sss=.1)
traube = mat("traube", (.055, .010, .05), .28, col2=(.13, .03, .09), scale=5, sss=.15); trg = mat("traubeg", (.30, .36, .09), .18, col2=(.45, .42, .14), scale=4, sss=.35)
orange = mat("orange", (.72, .22, .015), .38, col2=(.8, .32, .03), scale=8, sss=.1, bump=.35); birne = mat("birne", (.44, .36, .05), .3, col2=(.60, .36, .08), scale=4.2, sss=.15, bump=.08)
stiel = mat("stiel", (.07, .035, .015), .7); laub = mat("laub", (.045, .09, .02), .45, col2=(.10, .12, .03), scale=5); zitr = mat("zitrone", (.75, .52, .04), .35, sss=.1, bump=.25)
def kiste(loc, s, m):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc); o = bpy.context.object; o.scale = s; o.data.materials.append(m); return o
kiste((0, 0, -.06), (6, 2.4, .12), holz); kiste((0, 1.9, 2), (9, .05, 9), wand)
# Tuch über der Tischkante
bm = bmesh.new(); G = [[bm.verts.new((-1.0 + 1.75 * i / 40, -1.24 + (1.5 * j / 30 if j > 8 else .0), (.036 + .018 * S(i * .9 + j * .35) + .010 * S(i * .33 - j)) if j > 8 else (.036 - (8 - j) * .11))) for i in range(41)] for j in range(31)]
for j in range(9):
    for i in range(41): G[j][i].co.y -= .05 + .05 * S(i * .8) * (8 - j) / 8
for a, b in zip(G, G[1:]):
    for k in range(40): bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]))
me = bpy.data.meshes.new("t"); bm.to_mesh(me); o = bpy.data.objects.new("t", me); sc.collection.objects.link(o); me.materials.append(tuch); [setattr(p, "use_smooth", True) for p in me.polygons]
# Schale
dreh("schale", [(0, .0), (.34, .0), (.36, .02), (.30, .045), (.12, .08), (.08, .16), (.10, .24), (.22, .30), (.52, .38), (.76, .50), (.86, .60), (.90, .63), (.88, .645), (.82, .61), (.72, .52), (.50, .42), (.2, .35), (0, .34)], silber, 64)
AP = [(0, .06), (.05, .03), (.14, .0), (.24, .07), (.285, .20), (.27, .33), (.18, .42), (.09, .43), (.03, .38), (0, .36)]
def ap(loc, rot, m, s=1.):
    o = dreh("a", [(r * s, z * s) for r, z in AP], m, 40, loc, rot, .015); q = o.matrix_basis if False else None
    from mathutils import Euler
    e = Euler(rot).to_matrix(); P = [Vector(loc) + e @ (Vector(p) * s) for p in ((0, 0, .36), (.01, .01, .46), (.05, .02, .54))]; rohr([tuple(p) for p in P], .012 * s, stiel); return o
ap((-.42, -.30, .52), (.25, -.30, 0), apfel); ap((-.02, -.52, .47), (.35, .12, 1), apfel, .95); ap((.48, .14, .58), (.1, .3, 2), gruen); ap((-.30, .24, .66), (-.1, -.2, .5), gruen, 1.05); ap((.06, .10, .80), (.05, .1, 3), apfel, 1.05)
for l, r in (((.42, -.36, .70), .25), ((-.02, .42, .78), .25)):
    o = dreh("o", [(0, -r)] + [(r * S(pi * i / 14), -r * C(pi * i / 14)) for i in range(1, 14)] + [(0, r)], orange, 40, l, (.4, .2, 0))
dreh("z", [(0, -.24), (.035, -.22), (.09, -.18), (.15, -.09), (.165, 0), (.15, .09), (.09, .18), (.035, .22), (0, .25)], zitr, 36, (.92, -.62, .165), (1.45, .3, .9)); dreh("z", [(0, -.24), (.035, -.22), (.09, -.18), (.15, -.09), (.165, 0), (.15, .09), (.09, .18), (.035, .22), (0, .25)], zitr, 36, (1.18, -.30, .165), (1.5, 0, -.4))
def trauben(c, n, m, h, w):
    for k in range(n):
        t = k / n; a = k * 2.4; r = w * (1 - t) ** .8 * R(.55, 1.05); q = R(.068, .086)
        dreh("t", [(0, -q * 1.1)] + [(q * S(pi * i / 8), -q * 1.1 * C(pi * i / 8)) for i in range(1, 8)] + [(0, q * 1.1)], m, 16, (c[0] + C(a) * r + .1 * t, c[1] + S(a) * r * .7 - .12 * t, c[2] - t * h), (R(-.4, .4), R(-.4, .4), 0))
trauben((-.80, -.42, .74), 46, traube, .72, .22); trauben((-.62, .10, .95), 26, trg, .30, .24)
for a in range(7): blatt((-.7 + .12 * a, -.1 + .1 * S(a * 2), .98 + .03 * a), (R(-.5, .3), R(-.4, .5), a * 1.1 + 2), R(.26, .38), laub)
rohr([(-.62, .05, 1.0), (-.5, 0, 1.16), (-.3, .05, 1.22)], .016, stiel)
# Birne: lehnt vorn an, eigenes Bild
BP = [(0, .05), (.06, .015), (.17, .0), (.27, .06), (.325, .18), (.32, .31), (.265, .44), (.19, .56), (.145, .68), (.115, .78), (.06, .835), (0, .84)]
BL = (.30, -.40, .50); BR = (-.12, .15, .2); vor = set(sc.collection.objects); bi = dreh("birne", BP, birne, 48, BL, BR, .012)
from mathutils import Euler
e = Euler(BR).to_matrix(); rohr([tuple(Vector(BL) + e @ Vector(p)) for p in ((0, 0, .82), (.012, 0, .92), (.05, .01, 1.02))], .016, stiel); blatt(tuple(Vector(BL) + e @ Vector((.02, 0, .93))), (.1, -.2, .5), .34, laub); bteile = [o for o in bpy.data.objects if o not in vor]
bpy.ops.object.camera_add(location=(0.06, -6.2, 1.45), rotation=(math.radians(82.4), 0, 0)); cam = bpy.context.object; sc.camera = cam; cam.data.lens = 68; cam.data.sensor_width = 36
def lampe(loc, e, s, c, ziel=(0, 0, .5)):
    bpy.ops.object.light_add(type="AREA", location=loc); l = bpy.context.object; l.data.energy = e; l.data.size = s; l.data.color = c; l.rotation_euler = (Vector(ziel) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
lampe((-3.6, -3.2, 3.8), 330, .9, (1, .80, .55)); lampe((4, -3, 1.6), 22, 2.5, (.55, .65, 1.))
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.012, .010, .008, 1)
sc.render.engine = "CYCLES"; sc.cycles.samples = 40; sc.cycles.use_denoising = True; sc.cycles.device = "CPU"; sc.render.threads_mode = "FIXED"; sc.render.threads = 2; sc.render.resolution_x = 832; sc.render.resolution_y = 1088; sc.view_settings.view_transform = "Filmic"; sc.view_settings.look = "Medium High Contrast"
def bild(name, film=False):
    if os.path.exists(os.path.join(TMP, name)): return
    sc.render.film_transparent = film; sc.render.image_settings.file_format = "PNG"; sc.render.image_settings.color_mode = "RGBA"; sc.render.filepath = os.path.join(TMP, name); bpy.ops.render.render(write_still=True)
for o in bteile: o.hide_render = True
bild("ohne.png")
for o in bteile: o.hide_render = False
bild("mit.png")
for o in list(bpy.data.objects):
    if o not in bteile and o.type in ("MESH", "CURVE"): o.hide_render = True
bild("birne.png", True)

# ---------------- Ölfarbe: Kuwahara-Filter entlang der Formen, Pinselrelief, Firnis und Risse
import numpy as np
from PIL import Image, ImageFilter
rng = np.random.default_rng(5)
def lade(n): return np.asarray(Image.open(os.path.join(TMP, n)).convert("RGBA")).astype(np.float32) / 255
def box(a, k):      # gleitender Mittelwert (k ungerade)
    p = k // 2; b = np.pad(a, ((p + 1, p), (p + 1, p)) + ((0, 0),) * (a.ndim - 2), mode="edge").cumsum(0).cumsum(1); return (b[k:, k:] - b[:-k, k:] - b[k:, :-k] + b[:-k, :-k]) / (k * k)
def kuwahara(c, k):
    y = c @ np.array([.3, .59, .11], np.float32); m = box(c, k); v = np.maximum(box(y * y, k) - box(y, k) ** 2, 0); q = k // 2; best = None
    for dy in (-q, q):
        for dx in (-q, q):
            mm = np.roll(m, (dy, dx), (0, 1)); vv = np.roll(v, (dy, dx), (0, 1))
            if best is None: best, bv = mm.copy(), vv.copy()
            else: w = vv < bv; best[w] = mm[w]; bv[w] = vv[w]
    return best
def rauschen(h, w, sx, sy):
    a = Image.fromarray((rng.random((max(2, h // sy), max(2, w // sx))) * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC); return np.asarray(a).astype(np.float32) / 255 - .5
def oel(c):
    H, W = c.shape[:2]; q = np.pad(c, ((16, 16), (16, 16), (0, 0)), mode="edge"); o = .72 * kuwahara(kuwahara(q, 7), 3)[16:-16, 16:-16] + .28 * c
    y = o @ np.array([.3, .59, .11], np.float32); gy, gx = np.gradient(np.asarray(Image.fromarray((y * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(5))).astype(np.float32))
    a = np.arctan2(gy, gx); st = rauschen(H, W, 3, 26) * np.abs(np.cos(a)) + rauschen(H, W, 26, 3) * np.abs(np.sin(a))      # Pinselstriche quer zum Verlauf
    st = st + .45 * rauschen(H, W, 9, 9); o = o * (1 + .15 * st[..., None]) + .010 * st[..., None]
    o = o * np.array([1.04, .985, .86], np.float32) + np.array([.018, .012, .002], np.float32); return np.clip(o, 0, 1) ** .94
ohne = lade("ohne.png")[..., :3]; b = lade("birne.png"); al = b[..., 3:]; bc = np.where(al > .02, b[..., :3], ohne)
o = oel(ohne); H, W = o.shape[:2]
# Haarrisse im Firnis
r = Image.new("L", (W, H), 0); from PIL import ImageDraw; dr = ImageDraw.Draw(r)
for _ in range(230):
    x, y = rng.random() * W, rng.random() * H; w = rng.random() * 6.28
    for _ in range(rng.integers(3, 16)): q = rng.random() * 9 + 4; x2, y2 = x + math.cos(w) * q, y + math.sin(w) * q; dr.line((x, y, x2, y2), fill=70); x, y = x2, y2; w += (rng.random() - .5) * 1.5
o *= 1 - np.asarray(r)[..., None] / 255 * .8
Image.fromarray((o * 255).astype(np.uint8)).resize((768, 1004), Image.LANCZOS).save(os.path.join(AUS, "bild.jpg"), quality=90)
p = oel(np.where(al > .02, bc, bc)); P = np.concatenate([p, al], -1); ys, xs = np.where(al[..., 0] > .02); x0, x1, y0, y1 = xs.min() - 6, xs.max() + 6, ys.min() - 6, ys.max() + 6
Image.fromarray((np.clip(P[y0:y1, x0:x1], 0, 1) * 255).astype(np.uint8)).save(os.path.join(AUS, "birne.png"))
print("BIRNE", x0 / W, x1 / W, y0 / H, y1 / H)
