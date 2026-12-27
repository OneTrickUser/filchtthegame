# Winkelgasse (Bonusgeschichte „Einkaufstag“) → assets/env/gasse.glb: Ladenhäuser (Front nach +z, Fassade bei z = 0), Schilder, Auslagen, Gringotts, Lore
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from benv import *
from mathutils import noise
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "env", "gasse.glb")
random.seed(93); R = random.uniform; pi = math.pi; S = math.sin; C = math.cos
B = lambda x, y, z, w, h, d, m, b=0.012: box("b", (x, y, z), (w, h, d), m, b)
def offen(): return [o for o in SC.collection.objects if o.type == "MESH" and o.name not in PROP_SEEN]
def biege(fn):       # fn(Godot-Punkt) → Godot-Punkt, auf alles seit dem letzten prop()
    for o in offen():
        mw = o.matrix_basis.copy(); o.data.transform(mw); o.matrix_basis = Matrix.Identity(4)
        for v in o.data.vertices: p = fn(Vector((v.co.x, v.co.z, -v.co.y))); v.co = V(*p)
def balken(a, b, w, h, m, bev=0.008):
    a, b = Vector(a), Vector(b); d = b - a; L = d.length; o = box("bk", (0, 0, 0), (w, h, L), m, 0); yaw = math.atan2(d.x, d.z); pit = -math.asin(d.y / L)
    o.rotation_euler = (Matrix.Rotation(yaw, 3, "Z") @ Matrix.Rotation(pit, 3, "X")).to_euler(); o.location = V(*((a + b) / 2)); bevel(o, bev, 1); return o
def flaeche(P, m, uv=None):
    bm = bmesh.new(); vs = [bm.verts.new(V(*p)) for p in P]; f = bm.faces.new(vs)
    if uv:
        l_ = bm.loops.layers.uv.new("UVMap")
        for l, q in zip(f.loops, uv): l[l_].uv = q
    return obj("fl", bm, m)
# ---------- Fenster in den Obergeschossen
def fenster(u, y, t, w=0.8, h=1.15, licht=True, laden=None, kasten=False, bogen=False):
    B(u, y, t + 0.0, w, h, 0.03, "Gasse_Glas_An" if licht else "Gasse_Glas", 0)
    for s in (-1, 1): B(u + s * (w / 2 + 0.03), y, t + 0.04, 0.09, h + 0.12, 0.10, "Gasse_Rahmen")
    B(u, y + h / 2 + 0.05, t + 0.05, w + 0.24, 0.12, 0.13, "Gasse_Rahmen"); B(u, y - h / 2 - 0.05, t + 0.08, w + 0.28, 0.08, 0.2, "Stein"); B(u, y, t + 0.03, 0.05, h, 0.04, "Gasse_Rahmen", 0.004)
    for k in (-1, 1): B(u, y + k * h / 6, t + 0.028, w, 0.03, 0.03, "Gasse_Rahmen", 0.003)
    if laden:
        for s in (-1, 1):
            x = u + s * (w * 0.75 + 0.09); B(x, y, t + 0.04, w * 0.46, h + 0.06, 0.035, "Gasse_Front", 0.006)
            for dy in (-h * .3, h * .3): B(x, y + dy, t + 0.065, w * 0.42, 0.06, 0.02, "Gasse_Front", 0.004)
    if kasten:
        B(u, y - h / 2 + 0.02, t + 0.24, w + 0.1, 0.17, 0.18, "Holz_Dunkel")
        for k in range(11): bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=1, radius=R(.05, .09)); o = obj("bl", bm, random.choice(["Bluete", "Laubwerk", "Laubwerk"])); o.location = V(u - w / 2 + w * (k + .5) / 11, y - h / 2 + 0.14 + R(-.02, .05), t + 0.24 + R(-.05, .05))
def fachwerk(w, y0, y1, t, n):
    for y in (y0 + .08, y1 - .08): B(0, y, t, w + .02, .17, .09, "Holz_Balken")
    for k in range(n + 1): B(-w / 2 + .08 + (w - .16) * k / n, (y0 + y1) / 2, t, .15, y1 - y0 - .3, .08, "Holz_Balken")
def schindeln(P0, P1, P2, P3, rows, mat):       # Traufe P0–P1, First P3–P2; Reihen als Stufen
    P0, P1, P2, P3 = map(Vector, (P0, P1, P2, P3)); n = (P1 - P0).cross(P3 - P0).normalized()
    if n.y < 0: n = -n
    nx = max(6, int((P1 - P0).length / .5))
    for i in range(rows):
        t0, t1 = i / rows, min(1.0, (i + 1) / rows + .012); bm = bmesh.new(); A = []
        for j in range(nx + 1):
            f = j / nx; a = P0.lerp(P1, f); b = P3.lerp(P2, f); w_ = n * (.025 * noise.noise(Vector((f * 9, i * .7, 1)))); A.append([bm.verts.new(V(*(a.lerp(b, t) + n * h + w_))) for t, h in ((t0, .09), (t1, .035), (t0, .015))])
        for j in range(nx): bm.faces.new((A[j][0], A[j + 1][0], A[j + 1][1], A[j][1])); bm.faces.new((A[j][0], A[j][2], A[j + 1][2], A[j + 1][0]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces); o = obj("sr", bm, mat); m_ = sum((f.normal @ V(*n)) * f.area for f in o.data.polygons)
        if m_ < 0: o.data.flip_normals()
def kamin(x, z, y0, y1, n=2):
    B(x, (y0 + y1) / 2, z, .8, y1 - y0, .6, "Ziegel", .02); B(x, y1 - .15, z, .92, .13, .72, "Ziegel", .02); B(x, y1, z, .86, .08, .66, "Stein", .02)
    for k in range(n): lathe("t", (x + (k - (n - 1) / 2) * .34, y1 + .04, z), [(.12, 0), (.09, .1), (.09, .42), (.12, .45), (.12, .52), (.07, .52), (.07, .1)], "Terrakotta", 12)
# ---------- Ladenfront: Sockel, Schaufenster (Kasten mit Rückwand, Licht und Ware), Tür, Gebälk für das Schild
def waren_leer(x, w, y): pass
def schaufenster(x, w, y0, h, waren, tief=.62, sprossen=3, rund=False):
    z1 = .10; z0 = z1 - tief
    B(x, y0 / 2, z1 - .06, w + .1, y0, .16, "Gasse_Front", .015); B(x, y0 / 2 + .02, z1 + .03, w * .8, y0 * .6, .03, "Gasse_Front", .012); B(x, y0 - .02, z1 + .02, w + .16, .07, .26, "Gasse_Front", .015)
    B(x, y0 - .03, (z0 + z1) / 2, w, .06, tief, "Holz_Tisch", .004); B(x, y0 + h / 2, z0, w, h, .04, "Laden_Innen", 0); B(x, y0 + h - .02, (z0 + z1) / 2, w, .04, tief, "Laden_Licht", 0)
    for s in (-1, 1): B(x + s * (w / 2 + .02), y0 + h / 2, (z0 + z1) / 2, .05, h, tief, "Gasse_Front", .004); B(x + s * w / 2, y0 + h / 2, z1, .10, h, .12, "Gasse_Front", .015)
    B(x, y0 + h / 2, z1 - .01, w, h, .01, "Scheibe", 0)
    for k in range(1, sprossen): B(x - w / 2 + w * k / sprossen, y0 + h / 2, z1, .035, h, .05, "Gasse_Front", .004)
    B(x, y0 + h * .74, z1, w, .035, .05, "Gasse_Front", .004)
    waren(x, w, y0, z0, z1)
def ladentuer(x, w=.98, h=2.25, tief=.35):
    z = .06 - tief; B(x, h / 2 + .12, z, w, h, .07, "Gasse_Front", .012); B(x, .55, z + .045, w * .72, .7, .03, "Gasse_Front", .012); B(x, 1.55, z + .04, w * .72, 1.05, .02, "Gasse_Glas_An", 0)
    for k in (-1, 1): B(x + k * w * .12, 1.55, z + .055, .025, 1.05, .025, "Gasse_Front", .003)
    for y in (1.3, 1.65, 1.98): B(x, y, z + .055, w * .72, .025, .025, "Gasse_Front", .003)
    lathe("kn", (0, 0, 0), [(.03, 0), (.035, .02), (.02, .045), (0, .05)], "Messing", 12); o = offen()[-1]; rot(o, x=pi / 2); o.location = V(x + w * .4, 1.1, z + .04)
    for s in (-1, 1): B(x + s * (w / 2 + .05), h / 2 + .1, .06 - tief / 2, .1, h + .2, tief + .12, "Gasse_Front", .015)
    B(x, h + .32, .06 - tief / 2, w + .2, .4, tief + .1, "Gasse_Front", .015); B(x, h + .32, .12, w * .8, .25, .02, "Gasse_Glas_An", 0); B(x, .06, .12, w + .3, .12, .7, "Stein", .025)
def gebaelk(w, y, hoch=.62):
    B(0, y + hoch / 2, .10, w, hoch, .24, "Gasse_Front", .02); B(0, y + hoch + .05, .20, w + .2, .12, .46, "Gasse_Front", .025); B(0, y - .02, .14, w + .06, .07, .30, "Gasse_Front", .015)
    for s in (-1, 1): B(s * (w / 2 - .1), y / 2, .12, .24, y, .2, "Gasse_Front", .02); B(s * (w / 2 - .1), .2, .14, .30, .4, .26, "Gasse_Front", .02); B(s * (w / 2 - .1), y + hoch / 2, .26, .22, hoch * .9, .12, "Gasse_Front", .03)
def haus(name, w, etagen, front, dach="giebel", putz="Gasse_Wand", fach=True, schief=.22, neig=.10, erker=False, laden=None, eh=2.6, licht=.35, tiefe=5.0):
    y = 3.35; front(w); t = .0; ww = w
    B(0, y / 2, -tiefe / 2 - .72, w, y, tiefe - .1, "Gasse_Dunkel", 0)
    for s in (-1, 1): B(s * (w / 2 - .06), y / 2, -tiefe / 2, .14, y, tiefe, putz, .01)
    for e in range(etagen):
        t += .16; h = eh * (1 - .07 * e); B(0, y + h / 2, t - tiefe / 2, ww, h, tiefe, putz, .015); n = 3 if ww < 5.4 else 4
        if fach: fachwerk(ww, y, y + h, t + .02, n)
        else: B(0, y + .07, t + .04, ww + .1, .16, .16, "Stein", .02)
        for k in range(int(ww / .8)): B(-ww / 2 + .4 + k * .8, y - .07, t - .02, .13, .14, .34, "Holz_Balken") if fach else None
        us = [(-ww / 2 + .08 + (ww - .16) * (k + .5) / n) for k in range(n)]
        if erker and e == 0:
            pts = [(-1.2, 0), (-.8, .6), (.8, .6), (1.2, 0)]
            for a, b in zip(pts, pts[1:]):
                A_ = (a[0], 0, t + a[1]); B_ = (b[0], 0, t + b[1])
                for yy, hh, mm in ((y + .35, .7, "Gasse_Front"), (y + 1.35, 1.3, "Gasse_Glas_An"), (y + 2.15, .3, "Gasse_Front")): balken((A_[0], yy, A_[2]), (B_[0], yy, B_[2]), .06 if mm == "Gasse_Glas_An" else .12, hh, mm, .006)
                m_ = ((A_[0] + B_[0]) / 2, (A_[2] + B_[2]) / 2); 
                for q in (.33, .66): p = (A_[0] + (B_[0] - A_[0]) * q, A_[2] + (B_[2] - A_[2]) * q); B(p[0], y + 1.35, p[1], .05, 1.3, .08, "Gasse_Rahmen", .006)
                balken((A_[0], y + 1.5, A_[2]), (B_[0], y + 1.5, B_[2]), .08, .04, "Gasse_Rahmen", .004)
            for p in pts: B(p[0], y + 1.2, t + p[1], .13, 2.2, .13, "Gasse_Front")
            flaeche([(-1.3, y + 2.3, t), (-.88, y + 2.3, t + .7), (0, y + 2.75, t)], "Schindel"); flaeche([(-.88, y + 2.3, t + .7), (.88, y + 2.3, t + .7), (0, y + 2.75, t)], "Schindel"); flaeche([(.88, y + 2.3, t + .7), (1.3, y + 2.3, t), (0, y + 2.75, t)], "Schindel")
            flaeche([(-1.2, y, t), (1.2, y, t), (.8, y, t + .6), (-.8, y, t + .6)], "Holz_Dunkel")
            us = [u for u in us if abs(u) > 1.45]
        for i, u in enumerate(us): fenster(u, y + h * .52, t, min(.82, ww / n - .5), h * .46, random.random() < licht, laden, (i + e) % 3 == 1)
        y += h
    y += .0; hw = ww / 2 + .28; zf = t + .35; zb = t - tiefe - .1
    if dach == "giebel":
        st = ww * .62; prism("gi", (0, y, t - .06), "z", [(-ww / 2, 0), (ww / 2, 0), (0, st)], .12, putz); fenster(0, y + st * .34, t, .7, .9, True); k_ = st / (ww / 2)
        for s in (-1, 1):
            schindeln((s * hw, y - (hw - ww / 2) * k_, zf), (s * hw, y - (hw - ww / 2) * k_, zb), (0, y + st, zb), (0, y + st, zf), 12, "Dach"); balken((s * hw, y - (hw - ww / 2) * k_ - .06, zf), (0, y + st - .06, zf), .10, .22, "Holz_Balken")
            if fach: balken((s * ww * .27, y + .05, t + .02), (s * .02, y + st * .72, t + .02), .12, .07, "Holz_Balken") if False else B(s * ww * .24, y + st * .25, t + .02, .14, st * .5, .08, "Holz_Balken")
        cylx("fi", (0, y + st + .05, (zf + zb) / 2), .10, zf - zb, "Dach", "z", 8)
        if fach: B(0, y + st * .74, t + .02, ww * .27, .14, .09, "Holz_Balken"); B(0, y + .06, t + .02, ww, .16, .09, "Holz_Balken")
        B(0, y + st - .42, t + .5, .16, .18, 1.2, "Holz_Balken"); cylx("ro", (0, y + st - .62, t + .95), .09, .06, "Eisen", "x", 14)
        kamin(ww * .27, t - 2.4, y + st * .2, y + st + .7); top = y + st
    else:
        st = 2.6; zm = t - tiefe * .5
        for s in (-1, 1): prism("gi", (s * (ww / 2 - .06), y, zm), "x", [(-tiefe / 2, 0), (tiefe / 2, 0), (0, st)], .12, putz)
        schindeln((-hw, y - .2, zf), (hw, y - .2, zf), (hw, y + st, zm), (-hw, y + st, zm), 12, "Dach"); flaeche([(-hw, y - .2, zb), (hw, y - .2, zb), (hw, y + st, zm), (-hw, y + st, zm)], "Dach"); cylx("fi", (0, y + st + .04, zm), .10, 2 * hw, "Dach", "x", 8); B(0, y - .24, zf - .02, 2 * hw, .16, .14, "Holz_Balken")
        for u in ((-ww * .24, ww * .24) if ww > 5 else (0,)):       # Gauben
            zg = t - .35; B(u, y + .95, zg - .9, 1.15, 1.3, 1.9, putz, .02); fenster(u, y + .95, zg + .06, .62, .8, True); prism("gg", (u, y + 1.6, zg + .02), "z", [(-.62, 0), (.62, 0), (0, .6)], .1, putz)
            for s in (-1, 1): schindeln((u + s * .78, y + 1.46, zg + .25), (u + s * .78, y + 1.46, zg - 1.9), (u, y + 2.24, zg - 1.9), (u, y + 2.24, zg + .25), 4, "Dach")
        kamin(-ww * .36, zm, y + st * .4, y + st + .8); kamin(ww * .36, zm, y + st * .4, y + st + 1.1, 3); top = y + st
    H = top; ph = R(0, 6); sg = random.choice((-1, 1))
    def kr(p):
        f = max(0.0, (p.y - 3.2) / (H - 3.2)); return (p.x + schief * sg * S(f * pi * .85) * f ** .5 + .03 * S(p.y * 1.3 + ph) * min(1, f * 4), p.y + .05 * f * S(p.x * .9 + ph), p.z + neig * f ** 1.6)
    biege(kr); prop(name)
# ---------- Waren
def kugel(x, y, z, r, m, sx=1, sy=1, sz=1, sub=2):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r); bmesh.ops.scale(bm, vec=Vector((sx, sz, sy)), verts=bm.verts); o = obj("ku", bm, m); o.location = V(x, y, z); [setattr(p, "use_smooth", True) for p in o.data.polygons]; return o
def buchrei(x0, x1, y, z, t=.18):
    x = x0
    while x < x1 - .05:
        d = R(.03, .07); h = R(.22, .34); o = B(x + d / 2, y + h / 2, z, d * .94, h, t, random.choice(["Buch_Rot", "Buch_Gruen", "Buch_Blau", "Leder_Braun", "Leder_Dunkel"]), .005); x += d
def stapel(x, y, z, n):
    for k in range(n): o = B(x + R(-.02, .02), y + .025 + k * .05, z, R(.20, .27), .046, R(.16, .2), random.choice(["Buch_Rot", "Buch_Gruen", "Buch_Blau", "Leder_Braun"]), .006); rot(o, y=R(-.5, .5))
def flasche(x, y, z, r, h, m, ko="Kork"): lathe("fl", (x, y, z), [(r * .9, 0), (r, .02), (r, h * .55), (r * .35, h * .75), (r * .35, h * .92), (r * .45, h * .93), (r * .45, h)], m, 14); cyl("ko", (x, y + h * .98, z), r * .3, h * .1, ko, 10)
def bord(x, w, y, z, t=.24): B(x, y, z, w, .03, t, "Holz_Tisch", .005)
def w_buch(x, w, y, z0, z1):
    for k in (0, 1): bord(x, w, y + .62 + k * .55, z0 + .14); buchrei(x - w / 2 + .05, x + w / 2 - .05, y + .64 + k * .55, z0 + .13)
    for k in range(int(w / .42)): stapel(x - w / 2 + .25 + k * .42, y, z1 - .24 - .1 * (k % 2), random.randint(2, 6))
    for k in (-1, 1): o = B(x + k * w * .22, y + .36, z1 - .18, .24, .32, .04, "Buch_Rot" if k > 0 else "Buch_Blau", .006); rot(o, x=-.25)
def w_stab(x, w, y, z0, z1):
    kugel(x, y + .05, z1 - .3, .22, "Stoff_Violett", 1.2, .35, .8, 3); tube("st", [(x - .17, y + .135, z1 - .28), (x + .19, y + .15, z1 - .33)], [.009, .004], "Holz_Dunkel", 8)
    for k in range(26): o = B(x + R(-w / 2 + .2, w / 2 - .2), y + .05 + .07 * (k // 7), z0 + .16 + R(-.03, .03), .34, .06, .07, random.choice(["Buch_Rot", "Leder_Dunkel", "Buch_Blau", "Pergament"]), .005); rot(o, y=R(-.12, .12))
def w_putz(x, w, y, z0, z1):
    for k in (0, 1): bord(x, w, y + .55 + k * .55, z0 + .14)
    for r_ in range(3):
        for k in range(int(w / .17)): (flasche(x - w / 2 + .12 + k * .17, y + [0, .57, 1.12][r_], z0 + .16, .052, R(.26, .34), ["Glas_Gruen", "Glas_Blau", "Glas_Braun"][(k // 3 + r_) % 3]) if (k + r_) % 4 else cyl("do", (x - w / 2 + .12 + k * .17, y + [0, .57, 1.12][r_], z0 + .16), .06, .16, "Emaille", 16, bev=.006))
    for k in range(3): lathe("se", (x + (k - 1) * .4, y, z1 - .22), [(.12, 0), (.16, .22), (.17, .23), (.15, .23), (.11, .03)], "Zink", 18); [kugel(x + (k - 1) * .4 + R(-.08, .08), y + .23 + R(0, .05), z1 - .22 + R(-.08, .08), R(.04, .07), "Seife") for _ in range(6)]
def w_kaefig(x, w, y, z0, z1):
    for i, (u, v, r) in enumerate(((-.3, 0, .2), (.28, 0, .24), (0, .75, .2), (-.36, .72, .15), (.4, .85, .16))):
        cx, cy, cz = x + u * w, y + v, (z0 + z1) / 2 + .04 * (i % 2); kaefig(cx, cy, cz, r, r * 2.3)
        kugel(cx, cy + r * .9, cz, r * .38, random.choice(["Gefieder", "Fell_Grau", "Fell_Weiss"]), 1, 1.4, 1); kugel(cx, cy + r * 1.5, cz + r * .06, r * .26, "Gefieder")
def kaefig(x, y, z, r, h):
    cyl("kb", (x, y, z), r, .04, "Messing", 20, bev=.005); [tube("ks", [(x + C(a) * r * .94, y + .03, z + S(a) * r * .94), (x + C(a) * r * .94, y + h * .62, z + S(a) * r * .94), (x + C(a) * r * .55, y + h * .9, z + S(a) * r * .55), (x, y + h, z)], .006, "Messing", 5) for a in [2 * pi * k / 14 for k in range(14)]]
    tube("kr", [(x + C(2 * pi * i / 20) * r * .95, y + h * .35, z + S(2 * pi * i / 20) * r * .95) for i in range(20)], .007, "Messing", 5, True); tube("kg", [(x + .04 * C(a), y + h + .035 + .04 * S(a), z) for a in [2 * pi * i / 12 for i in range(12)]], .007, "Messing", 5, True)
def w_kessel(x, w, y, z0, z1):
    for k in range(int(w / .5)): kessel(x - w / 2 + .3 + k * .5, y, z1 - .3, .17 + .03 * (k % 2), ["Gusseisen_Schwarz", "Kupfer", "Messing"][k % 3])
    bord(x, w, y + .75, z0 + .16)
    for k in range(int(w / .36)): kessel(x - w / 2 + .22 + k * .36, y + .765, z0 + .17, .12, ["Kupfer", "Zink", "Gusseisen_Schwarz"][k % 3])
def kessel(x, y, z, r, m):
    lathe("ke", (x, y + r * .22, z), [(0, 0), (r * .55, .03 * r), (r * .92, r * .4), (r, r * .85), (r * .9, r * 1.35), (r * .82, r * 1.5), (r * .95, r * 1.62), (r * .95, r * 1.7), (r * .8, r * 1.7), (r * .8, r * 1.4), (r * .85, r * .8), (r * .5, r * .2), (0, r * .15)], m, 24)
    for k in range(3): a = 2 * pi * k / 3; cyl("kf", (x + C(a) * r * .5, y, z + S(a) * r * .5), r * .07, r * .32, m, 8, r * .1)
    tube("kh", [(x + C(a) * r * .95, y + r * 1.7 + S(a) * r * .75, z) for a in [pi * i / 14 for i in range(15)]], r * .045, m, 6)
def w_eis(x, w, y, z0, z1):
    for k in range(int(w / .3)):
        cx = x - w / 2 + .2 + k * .3; lathe("gl", (cx, y, z1 - .26), [(.07, 0), (.07, .01), (.015, .03), (.015, .12), (.08, .2), (.09, .32), (.085, .32), (.07, .2)], "Scheibe_Dick", 16)
        for j in range(3): kugel(cx + C(j * 2.1) * .035, y + .30 + .03 * (j == 2), z1 - .26 + S(j * 2.1) * .035, .048, ["Eis_Rosa", "Eis_Gelb", "Eis_Gruen"][(j + k) % 3])
    bord(x, w, y + .75, z0 + .15)
    for k in range(int(w / .22)): lathe("tu", (x - w / 2 + .15 + k * .22, y + .77, z0 + .16), [(.005, 0), (.05, .18), (.055, .19)], "Waffel", 12); kugel(x - w / 2 + .15 + k * .22, y + .97, z0 + .16, .055, ["Eis_Rosa", "Eis_Gelb", "Eis_Gruen"][k % 3])
def w_scherz(x, w, y, z0, z1):
    for k in range(16): o = B(x + R(-w / 2 + .15, w / 2 - .15), y + .09 + .19 * (k // 6), z0 + .2 + R(0, .15), R(.14, .24), .18, R(.12, .2), random.choice(["Karton_Rot", "Karton_Gelb", "Karton_Blau", "Karton_Gruen"]), .006); rot(o, y=R(-.4, .4))
    for k in range(7): cx = x - w / 2 + .2 + k * (w - .4) / 6; cyl("ra", (cx, y, z1 - .2), .025, .3, random.choice(["Karton_Rot", "Karton_Blau"]), 10); cyl("rs", (cx, y + .3, z1 - .2), .034, .07, "Karton_Gelb", 10, .002)
    for k in range(5): kugel(x - w / 2 + .3 + k * (w - .6) / 4, y + 1.35 + .1 * (k % 2), z0 + .3, .09, ["Karton_Rot", "Karton_Gelb", "Karton_Blau"][k % 3])
def w_robe(x, w, y, z0, z1):
    for k in range(max(1, int(w / .75))):
        cx = x + (k - (max(1, int(w / .75)) - 1) / 2) * .75; cyl("bs", (cx, y, z1 - .3), .025, .7, "Holz_Dunkel", 10); cyl("bf", (cx, y, z1 - .3), .14, .03, "Holz_Dunkel", 16); m = ["Stoff_Violett", "Stoff_Haus", "Samt_Schwarz"][k % 3]
        lathe("ro", (cx, y + .22, z1 - .3), [(.24, 0), (.2, .3), (.11, .62), (.17, .85), (.18, .95), (.07, 1.03), (.045, 1.1), (0, 1.1)], m, 20)
def w_besen(x, w, y, z0, z1):
    for k in range(3): cx = x + (k - 1) * w * .28; tube("bs", [(cx - .1, y + .35, z1 - .3), (cx + .12, y + 1.45, z1 - .4)], [.016, .013], "Holz_Tisch", 8); lathe("bb", (0, 0, 0), [(.012, 0), (.06, -.1), (.07, -.25), (.03, -.42)][::-1], "Reisig", 14); o = offen()[-1]; rot(o, z=-.2); o.location = V(cx - .1, y + .36, z1 - .3)
    B(x, y + .02, z1 - .3, w * .9, .04, .4, "Stoff_Haus")
def w_glaeser(x, w, y, z0, z1):
    for r_ in range(3):
        bord(x, w, y + .5 * r_ - .01, z0 + .2) if r_ else None
        for k in range(int(w / .2)): h = R(.18, .3); cx = x - w / 2 + .13 + k * .2; lathe("ei", (cx, y + .5 * r_, z0 + .2 + R(0, .06)), [(.07, 0), (.075, .02), (.075, h - .04), (.055, h), (.055, h + .02)], random.choice(["Glas_Gruen", "Glas_Braun", "Glas_Blau"]), 14); cyl("ed", (cx, y + .5 * r_ + h + .02, z0 + .23), .06, .03, "Kork", 12)
def zwei(waren, tw=1.05):       # Tür in der Mitte, links und rechts ein Schaufenster
    def f(w): s = (w - tw - .7) / 2; ladentuer(0); [schaufenster(q * (tw / 2 + .16 + s / 2), s, .62, 1.95, waren) for q in (-1, 1)]; gebaelk(w, 2.72)
    return f
def eins(waren, sp=4):          # Tür links, ein breites Schaufenster
    def f(w): s = w - 1.95; ladentuer(-w / 2 + .85); schaufenster(-w / 2 + 1.5 + s / 2, s, .62, 1.95, waren, sprossen=sp); gebaelk(w, 2.72)
    return f
def wohn(w):
    ladentuer(-w * .22, .95, 2.1, .2); B(w * .22, 1.6, -.02, w * .5, 3.2, .2, "Gasse_Wand", .01); B(-w * .22, 2.95, -.02, w * .56, .85, .2, "Gasse_Wand", .01); B(-w / 2 + .2, 1.6, -.02, .55, 3.2, .2, "Gasse_Wand", .01); B(0, 1.6, -.1, w, 3.2, .1, "Gasse_Wand", 0); fenster(w * .22, 1.65, .09, 1.0, 1.2, False, True); B(0, .2, .08, w + .04, .4, .14, "Stein", .02)
haus("Laden_Stab", 4.4, 2, eins(w_stab, 3), "giebel", schief=.30, neig=.16, licht=.15)
haus("Laden_Buch", 6.2, 2, zwei(w_buch), "quer", fach=False, putz="Ziegel", erker=True)
haus("Laden_Eule", 5.0, 2, zwei(w_kaefig), "giebel", schief=-.28)
haus("Laden_Kessel", 5.6, 1, eins(w_kessel), "giebel", schief=.25)
haus("Laden_Eis", 6.2, 1, zwei(w_eis), "quer", fach=False, laden=True, schief=.12, neig=.04, licht=.6)
haus("Laden_Scherz", 5.6, 2, zwei(w_scherz), "giebel", erker=True, schief=.35, neig=.18, licht=.7)
haus("Laden_Putz", 5.4, 2, eins(w_putz), "quer", fach=False, laden=True, schief=.14)
haus("Laden_Tier", 5.2, 2, zwei(w_kaefig), "giebel", schief=.30, neig=.2)
haus("Laden_Apotheke", 5.0, 3, eins(w_glaeser), "giebel", schief=.36, neig=.22, eh=2.4)
haus("Laden_Robe", 5.8, 2, zwei(w_robe), "quer", erker=True, schief=.2)
haus("Laden_Besen", 5.6, 1, eins(w_besen), "quer", fach=False, putz="Ziegel", laden=True)
haus("Haus_Schmal", 4.6, 3, wohn, "giebel", schief=.4, neig=.2, eh=2.45)
haus("Haus_Breit", 6.0, 2, wohn, "quer", schief=.2, laden=True)
# ---------- Durchgang zur Nokturngasse: Haus auf einem Torbogen (Öffnung 2.0 breit, 2.9 hoch)
def tor(w):
    for s in (-1, 1): B(s * (w / 4 + .55), 1.6, -.5, w / 2 - 1.1, 3.2, 1.2, "Stein_Bruch", .03)
    o = B(0, 3.05, -.5, w, .75, 1.2, "Stein_Bruch", .02)
    for k in range(9): a0, a1 = pi * k / 9 + .02, pi * (k + 1) / 9 - .02; prism("ks", (0, 1.9, .06), "z", [(C(a) * q, S(a) * q) for a, q in ((a0, 1.02), (a0, 1.36), (a1, 1.36), (a1, 1.02))], .3, "Stein")
haus("Haus_Tor", 5.2, 2, tor, "giebel", schief=.4, neig=.25, licht=.1)
# ---------- Aushängeschilder: Arm aus der Wand (Ursprung an der Wand, ragt nach +z), Zeichen hängt bei z = .75
def arm():
    B(0, 0, .02, .12, .5, .04, "Eisen", .01); tube("ar", [(0, .16, .02), (0, .18, .6), (0, .16, 1.15)], .018, "Eisen", 8); tube("sc", [(0, -.18, .02), (0, -.12, .3), (0, .05, .5), (0, .16, .62)], .012, "Eisen", 7)
    tube("sv", [(0, .16 + .10 * (1 - t) * S(t * 7), 1.15 + .10 * (1 - t) * C(t * 7)) for t in [i / 16 for i in range(17)]], .010, "Eisen", 6)
    for z in (.68, .82): tube("kt", [(0, .165, z), (0, -.17, z)], .007, "Eisen", 6)
def zeichen(name, fn): arm(); fn(); prop("Zeichen_" + name)
def z_stab(): tube("zs", [(0, -.24, .3), (0, -.16, 1.2)], [.040, .018], "Gold", 12); lathe("zk", (0, -.27, .30), [(0, -.05), (.05, -.02), (.05, .03), (.03, .05)], "Gold", 12)
def z_buch():
    for s in (-1, 1): o = prism("zb", (0, 0, 0), "x", [(0, 0), (s * .36, .06), (s * .36, .50), (0, .44)], .05, "Gold"); o.location = V(0, -.62, .75)
def z_eule(): kugel(0, -.42, .75, .17, "Gold", .8, 1.4, 1, 3); kugel(0, -.18, .75, .13, "Gold", .9, .9, 1.1, 3); [kugel(q * .09, -.17, .75 + s * .055, .04, "Eisen") for s in (-1, 1) for q in (-1, 1)]; [lathe("oh", (0, -.09, .75 + s * .08), [(.03, 0), (0, .1)], "Gold", 8) for s in (-1, 1)]
def z_kessel(): kessel(0, -.62, .75, .22, "Kupfer")
def z_eis(): lathe("zt", (0, -.72, .75), [(.0, 0), (.13, .38), (.14, .40)], "Waffel", 16); kugel(0, -.27, .75, .15, "Eis_Rosa", 1, 1, 1, 3); kugel(0, -.14, .75, .035, "Kugel_Rot")
def z_narr():
    kugel(0, -.36, .75, .16, "Karton_Gelb", 1, 1.1, 1, 3); [tube("zn", [(0, -.24, .75 + s * .1), (0, -.10, .75 + s * .26), (0, -.24, .75 + s * .40)], [.09, .06, .02], "Karton_Rot" if s > 0 else "Karton_Gruen", 10) for s in (-1, 1)]; [kugel(0, -.26, .75 + s * .41, .04, "Messing") for s in (-1, 1)]; kugel(.15, -.38, .75, .05, "Karton_Rot"); kugel(-.15, -.38, .75, .05, "Karton_Rot")
def z_eimer(): lathe("ze", (0, -.55, .75), [(.13, 0), (.19, .30), (.2, .32), (.17, .32), (.12, .04)], "Zink", 20); tube("zh", [(0, -.24 + .15 * S(a), .75 + .19 * C(a)) for a in [pi * i / 12 for i in range(13)]], .009, "Eisen", 6); [kugel(R(-.1, .1), -.22 + R(0, .06), .75 + R(-.1, .1), R(.05, .08), "Seife") for _ in range(8)]
def z_moerser(): lathe("zm", (0, -.58, .75), [(.12, 0), (.13, .03), (.07, .08), (.15, .16), (.18, .36), (.15, .36), (.12, .18), (0, .14)], "Messing", 20); tube("zp", [(0, -.36, .75), (0, -.08, .9)], [.045, .022], "Messing", 10)
def z_schere(): [tube("zs", [(0, -.18, .75 + s * .1), (0, -.40, .75), (0, -.68, .75 - s * .06)], [.018, .022, .005], "Stahl", 8) for s in (-1, 1)]; [tube("zr", [(0, -.14 + .07 * S(a), .75 + s * .13 + .05 * C(a)) for a in [2 * pi * i / 14 for i in range(14)]], .014, "Stahl", 6, True) for s in (-1, 1)]
zeichen("Stab", z_stab); zeichen("Buchladen", z_buch); zeichen("Eule", z_eule); zeichen("Kessel", z_kessel); zeichen("Eis", z_eis); zeichen("Narr", z_narr); zeichen("Eimer", z_eimer); zeichen("Moerser", z_moerser); zeichen("Schere", z_schere)
# ---------- Auslagen auf der Straße
for i, (x, y, z, r, m) in enumerate(((-.5, 0, 0, .34, "Gusseisen_Schwarz"), (.28, 0, .1, .30, "Kupfer"), (-.12, 0, .55, .24, "Zink"), (.5, 0, .62, .2, "Messing"))): kessel(x, y, z, r, m)
kessel(-.12, .42, .28, .22, "Gusseisen_Schwarz"); prop("Kesselstapel")
B(0, .42, 0, 1.5, .05, .7, "Holz_Tisch"); [B(sx * .66, .2, sz * .27, .07, .42, .07, "Holz_Dunkel") for sx in (-1, 1) for sz in (-1, 1)]; [stapel(-.55 + k * .28, .445, R(-.12, .12), random.randint(3, 8)) for k in range(5)]; prop("Buechertisch")
B(0, .28, 0, 1.3, .06, .6, "Holz_Dunkel"); [B(sx * .58, .13, sz * .23, .07, .26, .07, "Holz_Dunkel") for sx in (-1, 1) for sz in (-1, 1)]; kaefig(-.36, .31, 0, .24, .6); kaefig(.2, .31, .04, .3, .78); kaefig(-.3, .92, 0, .17, .42); prop("Kaefige")
for sx in (-1, 1):       # Marktkiste mit Putzmitteln
    B(sx * .5, .3, 0, .05, .6, .6, "Holz_Kiste")
for z in (-.28, .28): B(0, .3, z, 1.0, .6, .04, "Holz_Kiste")
B(0, .42, 0, .96, .03, .52, "Holz_Kiste"); [flasche(-.4 + .2 * i, .435, -.16 + .16 * j, .06, .30, ["Glas_Blau", "Glas_Gruen"][(i + j) % 2]) for i in range(5) for j in range(3)]
for k in range(3): tube("bs", [(.62 + k * .1, .02, -.1 + k * .1), (.58 + k * .12, 1.45, -.24 + k * .06)], .014, "Holz_Tisch", 8); lathe("bb", (.62 + k * .1, .02, -.1 + k * .1), [(.09, 0), (.07, .2), (.025, .3)], "Reisig", 12)
prop("Putzkiste")
cyl("tf", (0, .70, 0), .38, .03, "Emaille_Weiss", 28, bev=.008); lathe("ts", (0, 0, 0), [(.22, 0), (.2, .03), (.03, .07), (.025, .68), (.12, .70)], "Eisen_Weiss", 20); lathe("eb", (.1, .73, .05), [(.05, 0), (.012, .02), (.012, .07), (.06, .13), (.07, .2), (.065, .2), (.05, .13)], "Scheibe_Dick", 16); kugel(.1, .92, .05, .055, "Eis_Rosa"); kugel(.08, .97, .06, .04, "Eis_Gelb"); prop("Eistisch")
cyl("sf", (0, .44, 0), .19, .03, "Emaille_Weiss", 24, bev=.008); [tube("sb", [(C(a) * .13, .44, S(a) * .13), (C(a) * .19, 0, S(a) * .19)], .010, "Eisen_Weiss", 6) for a in (.8, 2.4, 3.9, 5.5)]; tube("sl", [(-.16, .45, -.1), (-.18, .8, -.16), (0, .92, -.2), (.18, .8, -.16), (.16, .45, -.1)], .011, "Eisen_Weiss", 7); tube("sh", [(.07 * C(a), .74 + .07 * S(a), -.17) for a in [2 * pi * i / 14 for i in range(14)]], .008, "Eisen_Weiss", 6, True); prop("Eisstuhl")
# ---------- Gringotts: 18 m breit, 17 m hoch, schneeweißer Marmor, die Säulen stehen schief, bronzene Tür
for k in range(5): B(0, .10 + k * .2, 2.2 - k * .42, 13.4 - k * .35, .2, 2.6 - k * .1, "Marmor_Weiss", .03)
W = "Marmor_Weiss"
B(0, 5.5, -4.6, 15.0, 11.0, 8.6, W, .05); B(0, 13.2, -4.8, 11.6, 4.6, 7.0, W, .05); B(0, 1.05, -.2, 15.3, .3, .6, W, .04)
for y, w in ((8.4, 15.6), (11.0, 15.8), (15.4, 12.2)): B(0, y, -4.5, w, .35, 9.4 if y < 12 else 7.6, W, .06); B(0, y + .27, -4.5, w + .4, .2, 9.8 if y < 12 else 8.0, W, .05)
for k in range(8):       # Kolossalsäulen mit Kanneluren
    x = -6.3 + 12.6 * k / 7; 
    if abs(x) < 1.5: continue
    bm = bmesh.new(); seg = 48; rings = []
    for j, (r, y) in enumerate(((.52, 1.35), (.50, 3.5), (.47, 6.0), (.42, 7.6))): rings.append([bm.verts.new(V(x + C(2 * pi * i / seg) * r * (1 - .05 * (i % 3 == 0)), y, .55 + S(2 * pi * i / seg) * r * (1 - .05 * (i % 3 == 0)))) for i in range(seg)])
    for a, b in zip(rings, rings[1:]): [bm.faces.new((a[i], a[(i + 1) % seg], b[(i + 1) % seg], b[i])) for i in range(seg)]
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); obj("sa", bm, W); lathe("sf", (x, 1.0, .55), [(.72, 0), (.72, .15), (.62, .2), (.64, .28), (.54, .36)], W, 28); lathe("sk", (x, 7.55, .55), [(.42, 0), (.5, .08), (.46, .14), (.66, .36), (.7, .5)], W, 28); B(x, 8.13, .55, 1.5, .16, 1.5, W, .03)
B(0, 8.6, .35, 14.4, .7, 1.9, W, .04); B(0, 9.05, .45, 14.9, .22, 2.3, W, .04); prism("ti", (0, 9.15, .3), "z", [(-7.3, 0), (7.3, 0), (0, 2.5)], 1.7, W); prism("tr", (0, 9.5, 1.18), "z", [(-5.9, 0), (5.9, 0), (0, 1.85)], .06, "Marmor_Dunkel")
cylx("sg", (0, 10.2, 1.25), .52, .1, "Gold", "z", 32, .02); cylx("sg", (0, 10.2, 1.31), .42, .06, "Bronze", "z", 32, .01); prism("gg", (0, 9.95, 1.36), "z", [(-.06, 0), (.06, 0), (.06, .5), (-.06, .5)], .04, "Gold")
B(0, 3.3, -.28, 3.6, 4.9, .3, W, .04); B(0, 3.0, -.10, 2.7, 4.1, .06, "Marmor_Dunkel", .01)
for s in (-1, 1):        # Türflügel
    B(s * .64, 2.95, -.04, 1.24, 3.9, .1, "Bronze", .02)
    for yy, hh in ((1.7, .9), (2.9, .9), (4.1, .9)):
        B(s * .64, yy, .03, .92, hh, .05, "Bronze", .02); lathe("ro", (0, 0, 0), [(0, .05), (.14, .03), (.2, .0)], "Gold", 18); o = offen()[-1]; rot(o, x=pi / 2); o.location = V(s * .64, yy, .055)
    tube("gr", [(s * .13, 2.5, .03), (s * .13, 2.55, .13), (s * .13, 3.05, .13), (s * .13, 3.1, .03)], .025, "Gold", 8)
for s in (-1, 1):
    for x in (3.0, 5.2):
        prism("fb", (s * x, 3.0, -.27), "z", arch_pts(1.1, 2.6), .06, "Gasse_Glas"); prism("fr", (s * x, 2.9, -.29), "z", arch_pts(1.4, 2.75), .05, W); B(s * x, 4.4, -.22, .06, 3.1, .05, "Bronze", .005); [B(s * x, 3.4 + .7 * q, -.22, 1.1, .05, .05, "Bronze", .005) for q in range(4)]
    for x in (1.6, 4.2): B(s * x, 13.2, -1.27, 1.2, 2.2, .08, "Gasse_Glas", 0); B(s * x, 13.2, -1.22, .07, 2.2, .08, "Bronze", .005); B(s * x, 13.2, -1.22, 1.2, .07, .08, "Bronze", .005); B(s * x, 14.4, -1.2, 1.6, .2, .3, W, .02); B(s * x, 12.0, -1.15, 1.6, .16, .4, W, .02)
    B(s * 6.9, 5.0, .05, 1.0, 7.0, .5, W, .03)
prism("dt", (0, 15.7, -4.6), "z", [(-6.3, 0), (6.3, 0), (0, 2.3)], 7.6, "Dach"); lathe("ku", (0, 17.4, -4.6), [(1.1, 0), (1.1, 1.0), (1.25, 1.1), (1.0, 1.7), (.5, 2.2), (.1, 2.4), (.06, 3.2), (0, 3.3)], "Bronze", 24)
def schief(p): f = p.y / 17; return (p.x + 1.15 * S(f * 2.3) * f ** .7, p.y + .02 * p.x * f, p.z + .55 * f * f)
biege(schief); prop("Gringotts")
# ---------- Bankhalle: hohes Pult (2,2 m breit, Kunde bei +z, Kobold sitzt dahinter), Leuchter, Waage, Münzen, Verliestür
B(0, .75, 0, 2.2, 1.5, .8, "Holz_Lack", .02); B(0, 1.52, .02, 2.3, .07, .95, "Marmor_Dunkel", .015); B(0, .08, .05, 2.26, .16, .86, "Marmor_Dunkel", .015)
for k in (-1, 0, 1): B(k * .7, .8, .41, .56, 1.0, .03, "Holz_Lack", .015); B(k * .7, .8, .43, .38, .8, .02, "Holz_Dunkel", .01)
for s in (-1, 1): B(s * 1.08, .8, .42, .12, 1.36, .08, "Holz_Lack", .02)
B(0, .5, -.75, .8, .1, .55, "Leder_Dunkel", .03); [B(sx * .33, .22, -.75 + sz * .2, .07, .46, .07, "Holz_Dunkel") for sx in (-1, 1) for sz in (-1, 1)]; prop("Bankpult")
lathe("wf", (0, 0, 0), [(.12, 0), (.12, .02), (.03, .05), (.015, .1), (.015, .42), (.03, .45), (0, .5)], "Messing", 18); tube("wb", [(-.24, .43, 0), (0, .45, 0), (.24, .43, 0)], .010, "Messing", 8)
for s in (-1, 1): lathe("ws", (s * .24, .16, 0), [(0, 0), (.08, .01), (.11, .04), (.105, .04), (.07, .02), (0, .012)], "Messing", 18); [tube("wk", [(s * .24 + C(a) * .10, .2, S(a) * .10), (s * .24, .43, 0)], .003, "Messing", 4) for a in (0, 2.1, 4.2)]
prop("Muenzwaage")
def muenze(x, y, z, r, m): o = cyl("mu", (0, 0, 0), r, .006, m, 14, bev=.0015); o.location = V(x, y, z); return o
for k in range(9):
    a = 2 * pi * k / 9; r = .09 + .06 * (k % 2); [muenze(C(a) * r + R(-.004, .004), .004 + j * .0065, S(a) * r + R(-.004, .004), .022, "Gold" if k % 3 else "Silber") for j in range(3 + (k * 5) % 9)]
prop("Muenzstapel")
for k in range(230):
    a = R(0, 2 * pi); r = .42 * R(0, 1) ** .6; o = muenze(C(a) * r, .20 * (1 - r / .42) + R(0, .02), S(a) * r, .024, "Gold" if k % 4 else "Silber"); rot(o, x=R(-.5, .5), z=R(-.5, .5))
lathe("mh", (0, 0, 0), [(.42, 0), (.3, .06), (.14, .14), (0, .19)], "Gold", 20); prop("Muenzhaufen")
cylx("vt", (0, 1.3, 0), 1.15, .22, "Eisen", "z", 40, .02); cylx("vr", (0, 1.3, .08), 1.02, .14, "Bronze", "z", 40, .02); [cylx("vn", (C(a) * 1.08, 1.3 + S(a) * 1.08, .13), .035, .05, "Messing", "z", 10, .008) for a in [2 * pi * k / 18 for k in range(18)]]
for k in range(5): a = pi / 2 + (k - 2) * .62; tube("vs", [(0, 1.3, .18), (C(a) * .8, 1.3 + S(a) * .8, .18)], .035, "Stahl", 8); cylx("ve", (C(a) * .86, 1.3 + S(a) * .86, .18), .07, .08, "Stahl", "z", 12, .01)
cylx("vk", (0, 1.3, .22), .2, .16, "Messing", "z", 24, .02); B(0, 1.3, .31, .03, .12, .01, "Kohle", 0); tube("vh", [(C(a) * .3, 1.3 + S(a) * .3, .30) for a in [2 * pi * i / 24 for i in range(24)]], .02, "Messing", 8, True); prop("Verliestuer")
# ---------- Lore: 1,1 breit, 2,0 lang, fährt nach +z; Gleis 2 m (Spur .9)
for s in (-1, 1): balken((s * .52, .62, -.95), (s * .56, .66, .95), .05, .62, "Holz_Verwittert"); balken((s * .56, .96, -.98), (s * .60, 1.0, .98), .07, .07, "Eisen"); [B(s * .56, .64, z, .06, .72, .06, "Eisen") for z in (-.9, 0, .9)]
for z, h in ((-.97, .9), (.97, .7)): B(0, .35 + h / 2, z, 1.1, h, .06, "Holz_Verwittert"); B(0, .38 + h, z, 1.18, .07, .08, "Eisen")
B(0, .34, 0, 1.06, .07, 1.95, "Holz_Dunkel"); B(0, .66, -.35, 1.0, .07, .4, "Leder_Dunkel", .02); B(0, .60, .40, 1.0, .06, .32, "Leder_Dunkel", .02)
for z in (-.62, .62):
    cylx("ax", (0, .2, z), .03, 1.02, "Eisen", "x", 10)
    for s in (-1, 1): cylx("ra", (s * .45, .2, z), .2, .07, "Eisen", "x", 24, .01); cylx("rk", (s * .405, .2, z), .235, .02, "Eisen", "x", 24)
tube("br", [(.62, .5, .2), (.64, .95, .25), (.64, 1.3, .1)], .018, "Eisen", 8); kugel(.64, 1.32, .1, .04, "Messing"); cylx("la", (0, .95, 1.03), .10, .1, "Messing", "z", 18, .01); cylx("lg", (0, .95, 1.09), .085, .02, "Lampe", "z", 18); prop("Lore")
for s in (-1, 1): B(s * .45, .03, 0, .05, .07, 2.04, "Schiene", .008); B(s * .45, -.01, 0, .12, .02, 2.04, "Schiene", .004)
for k in range(3): B(R(-.03, .03), -.06, -.68 + .68 * k, 1.3 + R(-.08, .08), .09, .2, "Holz_Verwittert", .015)
B(0, -.18, -.68, .16, .22, .16, "Holz_Verwittert"); prop("Gleisstueck")
for k in range(3):
    L = [1.8, 2.8, 1.2][k]; r0 = [.32, .46, .26][k]; n = 12; P = [(r0 * (1 - i / n) ** .75 * (1 + .18 * noise.noise(Vector((i * .9, k, 3)))) + .01, L * i / n) for i in range(n + 1)]; lathe("tr", (0, 0, 0), P, "Tropfstein", 18); o = offen()[-1]
    for v in o.data.vertices: v.co += noise.noise_vector(v.co * 2.6 + Vector((k, 0, 0))) * .07
    prop("Tropfstein_%s" % "ABC"[k])
# ---------- Kaninchenstall-Büro: Türschild-Tresen; Zauberstabregal (voller Schachteln, 1,6 × 3,0)
for y in [0.05 + .37 * k for k in range(9)]: B(0, y, 0, 1.6, .03, .42, "Holz_Dunkel", .004)
for s in (-1, 1): B(s * .8, 1.52, 0, .05, 3.04, .44, "Holz_Dunkel", .008)
B(0, 1.52, -.2, 1.6, 3.0, .02, "Holz_Dunkel", 0)
for f in range(8):
    x = -.76
    while x < .72:
        n = random.randint(2, 5); w = R(.07, .10)
        for j in range(n): B(x + w / 2, .09 + .37 * f + j * .058, R(-.02, .03), w * .95, .054, .36, random.choice(["Schachtel_Rot", "Schachtel_Braun", "Schachtel_Blau", "Schachtel_Grau", "Schachtel_Braun"]), .003)
        x += w + (R(.03, .1) if random.random() < .15 else .004)
prop("Stabregal")
B(0, .07, 0, .36, .05, .08, "Schachtel_Rot", .004); prop("Stabschachtel")
# ---------- Der Fahrende Ritter: 2,6 breit, 10 lang, 5,6 hoch, fährt nach +z
def bus():
    v = "Bus_Violett"
    for e, (y0, h) in enumerate(((.55, 1.75), (2.35, 1.55), (3.95, 1.5))):
        for s in (-1, 1):
            B(s * 1.27, y0 + h * .22, 0, .07, h * .44, 9.9, v, .02); B(s * 1.27, y0 + h - .08, 0, .07, .16, 9.9, v, .02)
            n = 8
            for k in range(n + 1): B(s * 1.27, y0 + h / 2, -4.92 + 9.84 * k / n, .08, h, .14, v, .015)
            B(s * 1.25, y0 + h * .67, 0, .02, h * .5, 9.8, "Glas_Bus", 0); B(s * 1.31, y0 + h * .45, 0, .03, .05, 9.92, "Messing", .008)
        B(0, y0 + h * .22, -4.95, 2.6, h * .44, .08, v, .02); B(0, y0 + h * .67, -4.94, 2.5, h * .5, .02, "Glas_Bus", 0); B(0, y0 + h - .08, -4.95, 2.6, .16, .08, v, .02)
        B(0, y0 + h * .22, 4.95, 2.6, h * .44, .08, v, .02); B(0, y0 + h * .67, 4.94, 2.5, h * .5, .02, "Glas_Bus", 0); B(0, y0 + h - .08, 4.95, 2.6, .16, .08, v, .02)
        for x in (-1.24, 0, 1.24): B(x, y0 + h * .67, 4.95, .1, h * .5, .1, v, .01); B(x, y0 + h * .67, -4.95, .1, h * .5, .1, v, .01)
        B(0, y0 + h + .02, 0, 2.66, .07, 10.0, v, .03)
    o = prism("da", (0, 5.5, 0), "z", [(-1.33, 0), (-1.2, .16), (-.7, .28), (0, .32), (.7, .28), (1.2, .16), (1.33, 0)], 9.98, v); bevel(o, .03, 2, 60)
    B(0, .5, 0, 2.5, .14, 9.8, "Lack_Schwarz", .02); B(0, .42, 5.02, 2.5, .22, .12, "Chrom", .04); B(0, .42, -5.02, 2.5, .22, .12, "Chrom", .04)
    for z in (-3.0, 3.0):
        for s in (-1, 1): cylx("ra", (s * 1.12, .48, z), .48, .28, "Gummi", "x", 32, .05); cylx("rf", (s * 1.27, .48, z), .28, .03, "Chrom", "x", 24, .008); tube("ko", [(s * 1.3, .5 + .60 * S(a), z + .62 * C(a)) for a in [pi * i / 14 for i in range(15)]], .05, v, 8)
    for s in (-1, 1): cylx("sw", (s * .92, .95, 5.02), .17, .16, "Chrom", "z", 24, .02); cylx("sl", (s * .92, .95, 5.11), .145, .02, "Autolampe", "z", 24)
    for k in range(9): B(-.45 + k * .1125, .98, 5.0, .03, .6, .05, "Chrom", .006)
    B(0, 1.3, 5.0, 1.0, .06, .07, "Chrom", .01); B(0, 2.27, 5.02, 1.9, .3, .08, "Lack_Schwarz", .015)
bus(); prop("Ritterbus")
# Innenraum: 2,5 × 2,3 × 9,2 (Fahrtrichtung +z), Fensterband offen; Boden bei 0
for k in range(12): B(-1.15 + k * .209, -.03, 0, .2, .06, 9.2, "Holz_Tisch", .004)
for s in (-1, 1):
    B(s * 1.28, .42, 0, .08, .84, 9.2, "Holz_Zug", .01); B(s * 1.28, 2.05, 0, .08, .4, 9.2, "Holz_Zug", .01); B(s * 1.22, .86, 0, .10, .05, 9.2, "Messing", .01); B(s * 1.23, .42, 0, .03, .6, 9.0, "Bus_Violett", .005)
    for k in range(8): B(s * 1.27, 1.35, -4.55 + 9.1 * k / 7, .11, 1.1, .16, "Holz_Zug", .012)
B(0, 2.27, 0, 2.64, .06, 9.2, "Bus_Decke", .01)
for z in (-4.6, 4.6):
    for s in (-1, 1): B(s * .9, 1.1, z, .8, 2.3, .08, "Holz_Zug", .01)
    B(0, 2.1, z, 1.1, .4, .08, "Holz_Zug", .01)
B(0, .42, 4.62, 1.05, .84, .06, "Holz_Zug", .01); prop("Bus_Innen")
lathe("ks", (0, 0, 0), [(.01, 0), (.05, -.02), (.02, -.05), (.012, -.3), (.05, -.34), (.06, -.4), (.02, -.46), (0, -.5)][::-1], "Messing", 14)
for k in range(6): a = 2 * pi * k / 6; tube("ka", [(C(a) * .04, -.38, S(a) * .04), (C(a) * .16, -.46, S(a) * .16), (C(a) * .27, -.38, S(a) * .27), (C(a) * .28, -.33, S(a) * .28)], .010, "Messing", 7); cyl("kw", (C(a) * .28, -.33, S(a) * .28), .014, .11, "Wachs", 10); kugel(C(a) * .28, -.195, S(a) * .28, .018, "Lampe", 1, 1.8, 1); tube("kp", [(C(a) * .16, -.46, S(a) * .16), (C(a) * .16, -.53, S(a) * .16)], .003, "Messing", 4); kugel(C(a) * .16, -.545, S(a) * .16, .018, "Scheibe_Dick", 1, 1.5, 1)
prop("Buskronleuchter")
for x in (-.42, .42):        # Messingbett auf Rollen, Kopfende −z, 0,9 × 1,9
    for z in (-.92, .92): h = 1.05 if z < 0 else .72; tube("bp", [(x, .06, z), (x, h, z)], .022, "Messing", 10); kugel(x, h + .03, z, .04, "Messing"); kugel(x, .035, z, .035, "Eisen")
for z, h in ((-.92, .98), (.92, .66)): tube("bq", [(-.42, h, z), (0, h + .1, z), (.42, h, z)], .016, "Messing", 8); tube("bq", [(-.42, .42, z), (.42, .42, z)], .014, "Messing", 8); [tube("bs", [(-.28 + .14 * k, .42, z), (-.28 + .14 * k, h + .07 - .02 * abs(k - 2), z)], .008, "Messing", 6) for k in range(5)]
B(0, .34, 0, .84, .08, 1.84, "Eisen", .01); o = B(0, .46, 0, .82, .18, 1.8, "Emaille_Weiss", .06); o = B(0, .57, .22, .88, .10, 1.36, "Stoff_Violett", .045); B(0, .60, -.52, .86, .06, .2, "Leinen_Weiss", .025); kugel(0, .62, -.70, .28, "Leinen_Weiss", 1.05, .32, .55, 3); prop("Messingbett")
# Mausefalle („Sicherheitsanlage“)
B(0, .012, 0, .13, .024, .28, "Holz_Hell", .004); tube("mb", [(-.05, .03, 0), (-.05, .035, .11), (.05, .035, .11), (.05, .03, 0)], .004, "Eisen", 6)
for x in (-.035, .035): cylx("mf", (x, .036, 0), .013, .03, "Eisen", "x", 12)
B(0, .03, -.075, .04, .006, .05, "Messing", .002); B(0, .045, -.08, .032, .024, .03, "Seife", .004); tube("mh", [(0, .034, -.1), (.012, .05, -.05), (0, .04, .10)], .0025, "Eisen", 5); prop("Mausefalle")
export(OUT)
