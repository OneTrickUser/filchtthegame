# Haare, Brauen, Bärte (Karten), Hüte, Brillen, Knöpfe, Kleinkram für build_people.py
import math
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
import textures
X, Y, Z = np.eye(3); nz = lambda v: np.asarray(v, float) / max(np.linalg.norm(v), 1e-9)
def scalp(s, p, up=0.):
    q = (np.atleast_2d(p) - [0, s.ey, s.ez]) / s.hk; x = np.abs(q[:, 0]); y, z = q[:, 1], q[:, 2]; lim = np.interp(z, [-.26, -.15, -.135, -.115, -.075, -.06, -.045, -.02, .03], [-.062, -.056, -.03, .032, .028, .0, .040, .066, .070]) + up
    return (y > lim - (.012 if s.o.get("f") else 0)) & ~((x > .070) & (y < np.where(x > .098, .034, .014)) & (np.abs(z + .092) < .036))      # Ohr frei, aber keine kahle Stelle darüber
def samples(s, sel, n):
    from build_people import BT, USED
    t = BT[(s.head_ & USED)[BT].all(1)]; c = s.P[t].mean(1); t = t[sel(c)]; a = np.linalg.norm(np.cross(s.P[t[:, 1]] - s.P[t[:, 0]], s.P[t[:, 2]] - s.P[t[:, 0]]), axis=1); i = s.rng.choice(len(t), n, p=a / a.sum()); u = np.sqrt(s.rng.random(n)); v = s.rng.random(n)
    return (s.P[t[i]] * np.stack([1 - u, u * (1 - v), u * v], 1)[:, :, None]).sum(1)
def push(b, p, m, c):
    l, n, i, d = b.find_nearest(Vector(p))
    if l is None: return p
    l, n = np.array(l), np.array(n); n = -n if n @ (l - c) < 0 else n; h = (p - l) @ n; return p + n * (m - h) if h < m else p
class Cards:
    def __init__(s): s.P, s.N, s.U, s.C, s.T, s.W, s.b = [], [], [], [], [], [], 0
    def add(s, path, w0, W, var, dens=1., taper=.55, tw=0., ctr=None, dep0=.45):
        n = len(path); t = np.gradient(path, axis=0); t /= np.maximum(np.linalg.norm(t, axis=1, keepdims=True), 1e-9); o = path - ctr; o[:, 1] *= .6; o /= np.maximum(np.linalg.norm(o, axis=1, keepdims=True), 1e-9); sd = np.cross(t, o); sd /= np.maximum(np.linalg.norm(sd, axis=1, keepdims=True), 1e-9); s2 = sd * math.cos(tw) + o * math.sin(tw) * .6; q = np.linspace(0, 1, n); w = w0 * (1 - taper * q ** 1.5)
        v = np.empty((2 * n, 3)); v[0::2] = path - s2 * w[:, None] / 2; v[1::2] = path + s2 * w[:, None] / 2; nn = np.empty((2 * n, 3)); nn[0::2] = o - sd * .45; nn[1::2] = o + sd * .45; nn /= np.linalg.norm(nn, axis=1, keepdims=True); u0 = (int(var * 97) % 4) * .25
        s.P.append(v); s.N.append(nn); s.U.append(np.stack([np.tile([u0 + .01, u0 + .01 + .23 * max(.3, dens)], n), np.repeat(q, 2)], 1)); d = np.repeat(np.clip(dep0 + (1 - dep0) * q, 0, 1), 2); s.C.append(np.stack([d, np.full(2 * n, var), d * 0, d * 0 + 1], 1)); s.W.append(np.repeat(W, 2, 0) if np.ndim(W) == 2 else np.repeat(W[None], 2 * n, 0)); a = s.b + 2 * np.arange(n - 1); s.T.append(np.concatenate([np.stack([a, a + 2, a + 1], 1), np.stack([a + 1, a + 2, a + 3], 1)])); s.b += 2 * n
    def put(s, p, mat):
        if s.P: p.add(np.concatenate(s.P), np.concatenate(s.T), np.concatenate(s.U), np.concatenate(s.W), mat, nrm=np.concatenate(s.N), ao=False, col=np.concatenate(s.C))
# Stil: Länge (rel. Kopf), Anheben, Schwerkraft, Lagen-Dicke, Karten, Breite, Locken (Weite, Frequenz), Kämmrichtung
ST = {"welle": ((.13, .20), .42, .10, .020, 1700, .012, (.20, 9), "slick"), "mop": ((.06, .115), .22, .13, .013, 1500, .010, (.12, 7), "mop"), "side": ((.05, .10), .10, .20, .008, 1500, .009, (.03, 6), "side"), "slick": ((.09, .15), .05, .15, .004, 1100, .011, (.01, 5), "slick"), "buzz": ((.012, .018), .6, .0, .002, 1100, .007, (0, 1), "ab"),
    "straight": ((.30, .40), .05, .34, .009, 1150, .016, (.015, 4), "part"), "vorhang": ((.17, .22), .05, .34, .008, 1000, .015, (.015, 4), "part"), "wild_lang": ((.24, .36), .45, .15, .034, 1050, .017, (.16, 10), "part"), "bob": ((.15, .19), .08, .32, .010, 850, .016, (.02, 5), "part"), "curly": ((.07, .12), .55, .06, .022, 1050, .014, (.42, 17), "mop"), "locken": ((.26, .42), .6, .12, .055, 1150, .018, (.40, 15), "part"),
    "wild": ((.08, .15), .7, .05, .034, 850, .013, (.15, 8), "ab"), "zottel": ((.24, .38), .7, .12, .060, 1300, .020, (.28, 11), "part"), "alt_lang": ((.42, .56), .06, .30, .012, 850, .017, (.05, 5), "part"), "thin": ((.05, .09), .15, .15, .005, 420, .011, (.02, 5), "side"), "spiky": ((.05, .09), 1.4, .0, .030, 620, .012, (.05, 7), "ab"), "bun": ((.12, .16), .10, .03, .010, 1000, .014, (.01, 5), "slick"), "dutt": ((.10, .135), .03, .10, .005, 1700, .016, (.02, 5), "part"), "pony": ((.12, .17), .06, .02, .007, 1000, .014, (.01, 5), "slick"), "zoepfe": ((.11, .16), .02, .0, .005, 1500, .013, (.01, 5), "zopf")}
def haare(s, st):
    (l0, l1), lift, grav, thick, n, wid, (ca, cf), comb = ST[st]; hk = s.hk; b = s.hbvh; body = getattr(s, "rbvh", None) or BVHTree.FromPolygons([tuple(p) for p in s.ub[0]], [tuple(int(i) for i in t) for t in s.ub[1]]); C = Cards(); hc = s.hc; ub = getattr(s, "rob", s.ub[0]); part = .02 * hk if st not in ("alt_lang", "vorhang") else 0
    sel = (lambda c: scalp(s, c)) if st != "thin" else (lambda c: scalp(s, c) & ((c[:, 1] < s.ey + .062 * hk) | (c[:, 2] < s.ez - .15 * hk)))
    # Haarkappe gegen kahle Stellen
    from build_people import BODY, split, laplace, weldn
    if st not in ("thin",):
        f = [q for q in BODY if s.head_[q[0]].all() and scalp(s, s.P[q[0]], .001).all()]; vi, uv, T = split(f); s.add(s.P[vi] + s.N[vi] * (.0028 * hk), T, np.stack([s.P[vi][:, 0], s.P[vi][:, 1] + s.P[vi][:, 2]], 1) * 9, s.W[vi], "Haarkappe", nrm=s.N[vi], ao=False, col=np.tile([.55, .4, 0, 1], (len(vi), 1)))
    hb, nb = s.bone(head=1.), s.bone(neck01=.5, spine01=.5); seg = .012 * hk
    for r in samples(s, sel, n):
        q = (r - [0, s.ey, s.ez]) / hk; nn = nz(r - hc); lay = s.rng.random(); L = s.rng.uniform(l0, l1) * hk; front = q[2] > -.06 and q[1] > .03; sg = np.sign(r[0] - part) or 1
        if comb == "mop": cb = np.array([s.rng.normal() * .35 + .45, -.35, .75]) if front else np.array([nn[0] * .6, -.55, nn[2] * .5]) + s.rng.normal(size=3) * .25
        elif comb == "side": cb = np.array([(1. if r[0] > -.035 * hk else -1.) * .75, -.1, .35 if front else -.5]) if q[1] > .05 else np.array([0, -.7, -.45])
        elif comb == "slick": cb = np.array([-nn[0] * .3, .12 if front else -.25, -1.])
        elif comb == "zopf": cb = nz(np.array([sg * .092 * hk, s.ey - .030 * hk, s.ez - .135 * hk]) - r) + np.array([0, .10, -.05]) * (q[1] > .03)
        elif comb == "part": cb = np.array([sg * (.95 if q[1] > .06 else .25), -.15 if q[1] > .06 else -.9, -.55 if front else -.25])
        else: cb = np.array([0, -.35, -.2]) + s.rng.normal(size=3) * .35
        d = nz(nn * lift + nz(cb)); p = r + nn * .001; pts = [p.copy()]; ph = s.rng.random() * 6.28 if st != "welle" else q[0] * 14 + s.rng.normal() * .35; e1 = nz(np.cross(d, Y + X * .1)); e2 = nz(np.cross(d, e1)); m = max(3, int(L / seg)); face = comb in ("part",)
        for k in range(m):
            t = k * seg / hk; d = d * 1. + np.array([0, -grav, 0]) + (nz(cb) * .12 if k < 6 else 0) + (e1 * math.cos(ph + t * cf * 6.28) + e2 * math.sin(ph + t * cf * 6.28)) * ca + s.rng.normal(size=3) * .02; d = nz(d); p = p + d * seg; mg = (.004 + lay * thick * min(1, k / 4)) * hk
            if p[1] > s.ey - .16 * hk: p = push(b, p, mg, hc)
            if face and p[1] < s.ey + .05 * hk and p[2] > s.ez - .055 * hk: p[2] += (s.ez - .055 * hk - p[2]) * .5; p[0] = math.copysign(max(abs(p[0]), .068 * hk), p[0] or sg)
            if p[1] < s.neck + .03 * s.k: p = push(body, p, .006 + lay * .008, np.array([0, p[1], s.HEAD["neck01"][2]]))
            pts.append(p.copy())
        pts = np.array(pts); 
        if len(pts) > 11: i = np.linspace(0, len(pts) - 1, 11); pts = np.stack([np.interp(i, np.arange(len(pts)), pts[:, c]) for c in range(3)], 1)
        w = np.clip((s.neck + .05 * s.k - pts[:, 1]) / (.10 * s.k), 0, 1)[:, None]; C.add(pts, wid * hk * s.rng.uniform(.75, 1.25), hb * (1 - w) + nb * w, s.rng.random(), tw=s.rng.normal() * .4, ctr=hc - Y * .02)
    if st in ("bun", "pony", "dutt"):
        c = np.array([0, s.ey + ((.0 if s.o.get("hut") else .075) if st != "pony" else .045) * hk, s.ez - .205 * hk])
        for i in range(260):
            if st != "pony":
                a, b2 = s.rng.random() * 6.28, s.rng.normal() * .5; R = .040 * hk * s.rng.uniform(.85, 1.05); q = np.linspace(0, 2.6, 11); pts = c + np.stack([np.cos(a + q) * R * np.cos(b2), np.sin(a + q) * R * np.cos(b2), np.full(11, math.sin(b2) * R * .8) - .004], 1); C.add(pts, .011 * hk, hb, s.rng.random(), ctr=c, dep0=.7)
            else:
                o = s.rng.normal(size=2) * .010 * hk; L = s.rng.uniform(.17, .26) * hk; q = np.linspace(0, 1, 11); pts = c + np.stack([o[0] * (1 + 1.6 * q), o[1] * (1 - q) + .02 * hk * np.sin(q * 3) - L * q ** 1.4, -.045 * hk * np.sin(q * 2.2) + .01 * hk * np.sin(q * 9 + i)], 1); w = np.clip(q - .3, 0, .5)[:, None]; C.add(pts, .013 * hk, hb * (1 - w) + nb * w, s.rng.random(), ctr=c + Z * .05, dep0=.7)
        if st == "pony": s.tube([c + np.array([math.cos(a) * .014, math.sin(a) * .014, 0]) * hk for a in np.linspace(0, 6.28, 14, endpoint=False)], .005 * hk, hb, "Futter", 6, True)
    if st == "zoepfe":      # zwei Rattenschwänze hinter den Ohren
        for sg in (1., -1.):
            c = np.array([sg * .092 * hk, s.ey - .030 * hk, s.ez - .135 * hk])
            for i in range(150):
                o = s.rng.normal(size=2) * .009 * hk; L = s.rng.uniform(.20, .29) * hk; q = np.linspace(0, 1, 11); aus = .055 * hk * np.sin(np.minimum(q * 2.4, 1.9)) * s.rng.uniform(.8, 1.2)
                pts = c + np.stack([sg * aus + o[0] * (1 + 1.3 * q), o[1] + .030 * hk * np.sin(q * 2.6) - L * q ** 1.25, -.012 * hk * q + o[1] * .6 + o[0] * q * .8], 1)
                pts = np.array([push(body, x, .010, np.array([0, x[1], s.HEAD["neck01"][2]])) if x[1] < s.neck + .04 * s.k else x for x in pts])
                w = np.clip((s.neck + .05 * s.k - pts[:, 1]) / (.10 * s.k), 0, 1)[:, None]; C.add(pts, .013 * hk * s.rng.uniform(.8, 1.2), hb * (1 - w) + nb * w, s.rng.random(), tw=s.rng.normal() * .4, ctr=c - Y * .08 * hk)
            s.tube([c + np.array([sg * .012, math.sin(a) * .017, math.cos(a) * .017]) * hk for a in np.linspace(0, 6.28, 16, endpoint=False)], .0055 * hk, hb, "Futter", 6, True)
    C.put(s, "Haare")
def bart(s, st):
    hk = s.hk; C = Cards(); ny = s.ey - .040 * hk; my = s.ey - .072 * hk; hb, nb = s.bone(head=1.), s.bone(spine01=.6, spine02=.4); ch = getattr(s, "rbvh", None); ub = BVHTree.FromPolygons([tuple(p) for p in s.ub[0]], [tuple(int(i) for i in t) for t in s.ub[1]])
    def reg(c):
        q = (c - [0, s.ey, s.ez]) / hk; x, y, z = np.abs(q[:, 0]), q[:, 1], q[:, 2]; mund = (x < .026) & (np.abs(y + .072) < .009); voll = (y < -.048 - .0 * x + .5 * np.clip(x - .03, 0, .1)) & (y > -.135) & (z > -.085); sch = (x < .034) & (y < -.045) & (y > -.066) & (z > -.01)
        return {"lang": voll & ~mund, "zottel": ((y < -.030) & (y > -.14) & (z > -.10)) & ~mund, "schnurr": sch, "walross": sch, "ziege": (sch | ((x < .028) & (y < -.078) & (y > -.12))) & ~mund}[st]
    n, l0, l1, g, w, ca = {"lang": (900, .36, .62, .12, .015, .03), "zottel": (1100, .16, .34, .06, .019, .2), "schnurr": (420, .012, .022, .35, .0032, 0), "walross": (480, .03, .05, .35, .006, 0), "ziege": (800, .010, .026, .2, .0034, .02)}[st]
    for r in samples(s, reg, n):
        nn = nz(r - s.hc); lay = s.rng.random(); q = (r - [0, s.ey, s.ez]) / hk; L = s.rng.uniform(l0, l1) * hk * (1 if abs(q[0]) < .05 or st in ("schnurr", "walross") else .6); sg = np.sign(r[0]) or 1; ms = q[1] > -.067; d = nz(nn * .7 + np.array([sg * (.9 if ms else .1), -.5, .1])); p = r.copy(); pts = [p.copy()]; seg = L / 10; ph = s.rng.random() * 6.28
        for k in range(10):
            d = nz(d + np.array([-(p[0]) * 1.2 / hk * (st == "lang"), -g * 2.5, 0]) + np.array([math.cos(ph + k), 0, math.sin(ph + k)]) * ca + s.rng.normal(size=3) * .03); p = push(s.hbvh, p + d * seg, (.003 + lay * (.020 if st in ("lang", "zottel") else .005)) * hk, s.hc)
            if ms and abs(p[0]) < .026 * hk and abs(p[1] - my) < .012 * hk: p[0] = sg * .027 * hk
            if p[1] < s.neck + .02: 
                h = ub.ray_cast(Vector((p[0], p[1], 2)), Vector((0, 0, -1)), 3)[0]; h2 = ch.ray_cast(Vector((p[0], p[1], 2)), Vector((0, 0, -1)), 3)[0] if ch else None; z = max([h_[2] for h_ in (h, h2) if h_] or [p[2]]); p[2] = max(p[2], z + .008 + lay * .025)
            pts.append(p.copy())
        pts = np.array(pts); W = np.clip((s.neck + .06 * s.k - pts[:, 1]) / (.30 * s.k), 0, .75)[:, None]; C.add(pts, w * hk * s.rng.uniform(.8, 1.2), hb * (1 - W) + nb * W, s.rng.random(), tw=s.rng.normal() * .4, ctr=s.hc, dep0=.6)
    C.put(s, "Bart")
def brauen(s, dick=1.):
    bb = .0030 if dick > 1.5 else .0021
    C = Cards(); hk = s.hk; hb = s.bone(head=1.)
    for sx in (1., -1.):
        for k in range(int((70 if s.o.get("f") else 90) * dick)):
            t = s.rng.random(); x = sx * (s.ex + (-.018 + .040 * t) * hk); y = s.ey + (.0165 + .006 * math.sin(t * 2.4 + .3) + s.rng.normal() * (.0009 if s.o.get("f") else .0014) * (1.2 - .6 * t)) * hk; l, n, i, d = s.hbvh.ray_cast(Vector((x, y, s.ez + .12)), Vector((0, 0, -1)), .3)
            if l is None: continue
            l, n = np.array(l), np.array(n); n = n if n[2] > 0 else -n; d = nz([sx * (.35 + .75 * t), .6 - .9 * t + s.rng.normal() * .15, .2]); L = s.rng.uniform(.007, .012) * hk; C.add(np.array([l - n * .0003 + d * L * q + n * (.0022 * q - .0014 * q * q) * hk for q in (0, .35, .7, 1)]), bb * hk, hb, s.rng.random(), .3, ctr=s.hc, dep0=.4)
    C.put(s, "Braue")
def brille(s, art):
    hk = s.hk; hb = s.bone(head=1.); z = max(p[2] for p in s.P[s.head_] if abs(p[1] - s.ey - .012 * hk) < .012 * hk and abs(p[0]) < .012 * hk) + .003; mat = "Messing" if art in ("halb", "gross") else "Eisen" if art in ("rund", "eckig") else "Horn"; r, sq, h = {"rund": (.0225, 1, 1), "halb": (.020, 1, .55), "eckig": (.021, .5, .75), "gross": (.034, 1, 1), "horn": (.023, .55, .72)}[art]; cy = s.ey - (.012 if art == "halb" else .002) * hk; w = (.0016 if mat != "Horn" else .0026) * hk
    for sx in (1, -1):
        g = np.linspace(0, 2 * np.pi, 28, endpoint=False); f = lambda c: np.sign(c) * np.abs(c) ** sq; a, b = f(np.cos(g)) * r * hk, f(np.sin(g)) * r * h * hk
        if art == "halb": b = np.minimum(b, .004 * hk)
        cx = sx * (s.ex + .004 * hk); P = np.stack([cx + a, cy + b, z - .003 * hk - np.abs(cx + a) * .18], 1); s.tube(P, w, hb, mat, 6, True); s.loft([P * .02 + P.mean(0) * .98, P], hb, "Glas", ao=False)
        x0 = sx * (s.ex + (.004 + r) * hk); s.tube([[x0, cy + .003 * hk, z - .003 * hk - abs(x0) * .18], [sx * (s.ex + .042 * hk), cy + .008 * hk, s.ez - .035 * hk], [sx * (s.ex + .047 * hk), cy + .012 * hk, s.ez - .085 * hk], [sx * (s.ex + .046 * hk), cy - .004 * hk, s.ez - .105 * hk]], w, hb, mat, 6)
    q = s.ex - (r - .004) * hk; s.tube([[-q, cy + .004 * hk, z - .002 * hk], [0, cy + .009 * hk, z + .003 * hk], [q, cy + .004 * hk, z - .002 * hk]], w * 1.2, hb, mat, 6)
def hut(s, art):
    hk = s.hk; hb = s.bone(head=1.); g = np.linspace(np.pi, 3 * np.pi, 48, endpoint=False); c = np.array([0, s.ey + .062 * hk, s.ez - .098 * hk]); el = lambda r, y, dx=0, dz=0, wob=0: np.stack([c[0] + dx * hk + np.sin(g) * r * hk * .93, c[1] + y * hk + wob * hk * np.sin(g * 3 + 1), c[2] + dz * hk + np.cos(g) * r * hk * 1.12], 1)
    for p in s.PR:                  # Haare unter den Hut drücken, sonst stechen sie durch Krempe und Band
        if p["m"] == "Haare":
            Q = p["P"]; o_ = Q[:, 1] > c[1] - .012 * hk; e = np.stack([(Q[:, 0] - c[0]) / (.93 * hk), (Q[:, 2] - c[2]) / (1.12 * hk)], 1); r = np.maximum(np.linalg.norm(e, axis=1), 1e-9); k_ = np.clip((Q[:, 1] - c[1] + .055 * hk) / (.043 * hk), 0, 1); f = np.minimum(1, (.098 + .022 * (1 - k_)) / r) * k_ + 1 - k_
            Q[:, 0] = c[0] + (Q[:, 0] - c[0]) * f; Q[:, 2] = c[2] + (Q[:, 2] - c[2]) * f; Q[o_, 1] = np.minimum(Q[o_, 1], c[1] + .05 * hk)
    if art == "zauber":
        R = [el(.108, .012), el(.112, .0), el(.20, -.006, wob=.006), el(.205, -.002, wob=.006), el(.20, .004, wob=.006), el(.115, .008), el(.110, .02)] + [el(.110 * (1 - t) ** .9 + .004, .02 + .34 * t, .03 * t ** 3, -.10 * t ** 2.2, .004 * math.sin(t * 20) * (1 - t)) for t in np.linspace(.06, 1, 16)]; s.loft(R, hb, "Hut", caps=(0, 1), wear=.15, fix=None); s.PR[-1]["T"] = s.PR[-1]["T"] if s.PR[-1]["N"][-60:, 1].mean() > -.2 else s.PR[-1]["T"][:, ::-1]; s.fixn(s.PR[-1], c + Y * .1 * hk); s.loft([el(.1115, .014), el(.1125, .018), el(.1095, .046), el(.108, .048)], hb, "Futter")
    elif art == "turban":
        s.loft([el(.108, -.02), el(.122, .0), el(.13, .04), el(.12, .08), el(.085, .11), el(.03, .125)], hb, "Hut", caps=(0, 1))
        for k in range(9): a = k * .7; t = np.linspace(0, 2 * np.pi, 40, endpoint=False); nx, nn = nz([math.sin(a) * .5, 1, math.cos(a) * .35]), None; u = nz(np.cross(nx, Z)); v = np.cross(nx, u); P = c + Y * (.02 + .010 * k) * hk + (np.outer(np.cos(t), u) * .121 + np.outer(np.sin(t), v) * .132) * hk * (1 - .035 * k); s.tube(P, .021 * hk, hb, "Hut", 10, True, b=.010 * hk, up=P - c)
        P = np.array([[-.05, .02, -.12], [-.055, -.05, -.13], [-.05, -.13, -.12], [-.045, -.2, -.10]]) * hk + c; s.tube(P, np.array([.02, .028, .032, .03]) * hk, s.bone(head=.5, spine01=.5), "Hut", 10, b=.006 * hk, up=[[0, 0, 1.]])
    elif art == "haube":            # Schwesternhaube: umgeschlagene Krempe, weiche Falten, nach hinten gerafft
        s.loft([el(.112, -.004, wob=.002), el(.121, .004, wob=.002), el(.124, .030, wob=.003), el(.116, .034, wob=.002), el(.113, .020), el(.114, .045, -.0, wob=.004), el(.118, .066, -.012, -.0, wob=.006), el(.100, .092, -.020, 0, wob=.007), el(.060, .108, -.024, 0, wob=.005), el(.008, .112, -.026)], hb, "Hut", caps=(0, 1))
    elif art in ("barett", "topf"):
        R = [el(.108, -.01), el(.112, .01), el(.125, .03, .02), el(.12, .055, .03), el(.07, .07, .035), el(.01, .075, .035)] if art == "barett" else [el(.13, -.012), el(.135, -.008), el(.115, .002), el(.113, .03), el(.105, .07), el(.07, .09), el(.01, .095)]; s.loft(R, hb, "Hut", caps=(0, 1)); s.loft([el(.1115, .008), el(.115, .012), el(.114, .028), el(.112, .03)], hb, "Futter")
    elif art == "schelle":
        s.loft([el(.112, -.012), el(.118, .0), el(.116, .03), el(.10, .07), el(.05, .095), el(.01, .10)], hb, "Hut", caps=(0, 1)); s.tube([[c[0] + math.sin(a) * .114 * hk, c[1] - .004 * hk, c[2] + math.cos(a) * .131 * hk] for a in g], .008 * hk, hb, "Hut2", 8, True, b=.014 * hk, up=[[0, 1., 0]])
        for i, a in enumerate((1.25, -1.25, math.pi)):
            t = np.linspace(0, 1, 12); d = np.array([math.sin(a), 0, math.cos(a)]); pts = c + (np.outer(.04 + .20 * t, d) + np.outer(.06 + .13 * np.sin(t * 2.6) - .10 * t ** 2, Y)) * hk; s.tube(pts, (.060 * (1 - t) ** .8 + .008) * hk, hb, "Hut2" if i == 2 else "Hut", 12); knopf(s, pts[-1] - Y * .012 * hk, -Y, .016 * hk, hb, "Messing")
def knopf(s, p, n, r, W, mat="Messing"):
    n = nz(n); e = nz(np.cross(n, Y + X * .01)); f = np.cross(n, e); g = np.linspace(0, 2 * np.pi, 12, endpoint=False); s.loft([[p + (e * math.cos(a) + f * math.sin(a)) * r * q + n * r * z for a in g] for q, z in ((1, -.2), (1.05, .15), (.8, .4), (.02, .5))], W, mat, wear=.4, fix=None); s.fixn(s.PR[-1], p - n * r)
def extras(s, o):
    k, hk = s.k, s.hk; hb = s.bone(head=1.); s.fixn = lambda q, c: (q.update(T=q["T"][:, ::-1], N=-q["N"]) if ((q["P"] - c) * q["N"]).sum() < 0 else None); ub = BVHTree.FromPolygons([tuple(p) for p in s.ub[0]], [tuple(int(i) for i in t) for t in s.ub[1]])
    if o.get("haar"): haare(s, o["haar"])
    if o.get("brauen", 1): brauen(s, 1.8 if o.get("bart") in ("lang", "zottel") else 1.)
    if o.get("bart"): bart(s, o["bart"])
    if o.get("bart") == "zottel": bart(s, "walross")      # Schnurrbart schließt die Lücke über dem Mund
    if o.get("brille"): brille(s, o["brille"])
    if o.get("hut"): hut(s, o["hut"])
    def vorn(x, y): h = ub.ray_cast(Vector((x, y, 3)), Vector((0, 0, -1)), 5); return np.array(h[0]) if h[0] else None
    if o.get("knoepfe"):
        for y in np.linspace(s.neck - .05 * k, s.waist + .02 * k, o["knoepfe"]):
            p = vorn(0, y)
            if p is not None: knopf(s, p + Z * .002, Z, .0062 * k, s.near(p[None])[0], "Knopf")
    if o.get("brosche"): p = vorn(0, s.neck - .02 * k); knopf(s, p + Z * .012 * k, Z, .016 * k, s.bone(spine01=1.), "Messing"); knopf(s, p + Z * .018 * k, Z, .009 * k, s.bone(spine01=1.), "Edelstein")
    if o.get("abzeichen") and hasattr(s, "rbvh"):
        h = s.rbvh.ray_cast(Vector((.105 * k, s.neck - .13 * k, 3)), Vector((0, 0, -1)), 5)
        if h[0]: knopf(s, np.array(h[0]) + Z * .003, np.array(h[1]) * np.sign(h[1][2]), .019 * k, s.robW[s.rkd.find(tuple(h[0]))[1]], "Messing")
    if o.get("schleife"):
        c = np.array([0, s.top + .010 * hk, s.ez - .07 * hk])
        for sx in (1, -1): g = np.linspace(0, 2 * np.pi, 14, endpoint=False); s.loft([[c + np.array([sx * t * .05, math.sin(a) * (.006 + .024 * t ** .7), math.cos(a) * (.005 + .010 * t)]) * hk for a in g] for t in np.linspace(.02, 1, 7)], hb, "Hut", caps=(1, 1))
        knopf(s, c, Z, .010 * hk, hb, "Hut")
    if o.get("radieschen"):
        for sx in (1, -1): c = np.array([sx * (s.ex + .052 * hk), s.ey - .055 * hk, s.ez - .095 * hk]); knopf(s, c, -Y, .010 * hk, hb, "Radieschen"); s.tube([c, c + Y * .022 * hk], .0012 * hk, hb, "Messing", 5)
    if o.get("schal"):
        o["farben"]["Schal"] = ["seide", o["schal"]]; g = np.linspace(0, 2 * np.pi, 40, endpoint=False); s.tube([[s.cn[0] + math.sin(a) * (np.interp(a / 6.2832 * 72, np.arange(73), np.append(s.rn, s.rn[0])) + .03 * k), s.neck - .012 * k - .035 * k * max(0, math.cos(a)), s.cn[1] + math.cos(a) * (np.interp(a / 6.2832 * 72, np.arange(73), np.append(s.rn, s.rn[0])) + .035 * k)] for a in g], .03 * k, s.bone(spine01=.8, neck01=.2), "Schal", 12, True, b=.014 * k, up=[[math.sin(a), .5, math.cos(a)] for a in np.append(g, g[:2])])
    if o.get("magisches_auge"):
        c = np.array([s.ex, s.ey, s.ez + .016 * hk]); knopf(s, c - Z * .006 * hk, Z, .024 * hk, hb, "Messing"); knopf(s, c + Z * .004 * hk, Z, .017 * hk, hb, "Porzellan"); knopf(s, c + Z * .011 * hk, Z, .008 * hk, hb, "Blauauge"); q = np.linspace(0, 2 * np.pi, 30, endpoint=False); s.tube([[math.sin(a) * .088 * hk, s.ey + (.02 + .035 * math.cos(a) * 0 + .03 * math.sin(a) * -1) * hk, s.ez - .088 * hk + math.cos(a) * .112 * hk] for a in q], .006 * hk, hb, "Schuh", 8, True, b=.0025 * hk, up=[[math.sin(a), 0, math.cos(a)] for a in np.append(q, q[:2])])
    if o.get("krause"):      # Halskrause in Falten
        c, r = s.ring(s.neck + .012 * k, np.abs(s.P[:, 0]) < .075 * k, band=.02); g = np.linspace(0, 2 * np.pi, 160, endpoint=False); r = np.interp(g, np.linspace(0, 2 * np.pi, 73), np.append(r, r[0])); w = np.sin(g * 17); s.loft([np.stack([c[0] + np.sin(g) * (r + (.004 + q * .075) * k), s.neck + (.018 - .012 * q + w * q * .020) * k - .02 * k * np.cos(g), c[1] + np.cos(g) * (r + (.004 + q * .075) * k)], 1) for q in np.linspace(0, 1, 6)] + [np.stack([c[0] + np.sin(g) * (r + (.004 + q * .073) * k), s.neck + (.012 - .012 * q + w * q * .020) * k - .02 * k * np.cos(g), c[1] + np.cos(g) * (r + (.004 + q * .073) * k)], 1) for q in np.linspace(1, 0, 6)], s.bone(spine01=.7, neck01=.3), "Hemd")
    if o.get("fliege"):
        p = vorn(0, s.neck - .035 * k); p = (p if p is not None else np.array([0, s.neck, .1])) + Z * .055 * k; W = s.bone(spine01=1.)
        for sx in (1, -1): g = np.linspace(0, 2 * np.pi, 14, endpoint=False); s.loft([[p + np.array([sx * t * .07, math.sin(a) * (.007 + .030 * t ** .7), math.cos(a) * (.006 + .008 * t)]) * k for a in g] for t in np.linspace(.02, 1, 7)], W, "Fliege", caps=(1, 1))
        knopf(s, p, Z, .012 * k, W, "Fliege")
    if o.get("keule"):      # astige Keule, hängt schräg nach vorn-unten
        a, b = s.HEAD["wrist.R"], s.HEAD["finger3-1.R"]; i = s.HEAD["finger1-2.R"]; d = nz(b - a); pn = nz(np.cross(s.HEAD["finger2-1.R"] - a, s.HEAD["finger5-1.R"] - a)); pn = pn if pn @ (i - (a + b) / 2) > 0 else -pn; c = b + pn * .045 * k; dr = nz(nz(s.HEAD["finger2-1.R"] - s.HEAD["finger5-1.R"]) + d * .75); t = np.linspace(0, 1, 30); L = -.35 + 2.3 * t; r = np.interp(t, [0, .1, .2, .5, .8, .95, 1], [.075, .085, .08, .13, .22, .21, .12]); e = nz(np.cross(dr, Y)); f = np.cross(dr, e); g = np.linspace(0, 2 * np.pi, 20, endpoint=False)
        R = np.array([[c + dr * l + (e * math.cos(x) + f * math.sin(x)) * q for x in g] for l, q in zip(L, r)]); no = textures.fbm(R.reshape(-1, 3) * 4.5, 3).reshape(30, 20); ax = c + np.outer(L, dr); R = ax[:, None] + (R - ax[:, None]) * (1 + .5 * no)[..., None]; s.loft(R, s.bone(wrist_R=1.), "Keule", 1.2, caps=(1, 1))
        for q in range(6): x = s.rng.random() * 6.28; l = s.rng.uniform(1.0, 1.75); n = nz(e * math.cos(x) + f * math.sin(x) + dr * .4); p = c + dr * l + n * np.interp(l, L, r) * .8; s.tube([p, p + n * .10, p + n * .17], np.array([.05, .035, .012]), s.bone(wrist_R=1.), "Keule", 8)
    # Zauberstab in der rechten Hand (eigenes Netz, im Spiel ein-/ausblendbar)
    if not (o.get("elf") or o.get("nackt")) and s.name not in ("g_hagrid", "peeves"):
        a, b = s.HEAD["wrist.R"], s.HEAD["finger3-1.R"]; i = s.HEAD["finger1-2.R"]; d = nz(b - a); pn = nz(np.cross(s.HEAD["finger2-1.R"] - a, s.HEAD["finger5-1.R"] - a)); pn = pn if pn @ (i - (a + b) / 2) > 0 else -pn; c = b + pn * .028 * k; q = nz(s.HEAD["finger2-1.R"] - s.HEAD["finger5-1.R"]); dr = nz(q + d * .35); L = np.array([-.06, -.05, -.02, .0, .03, .04, .10, .20, .28]) * max(.9, k); s.tube([c + dr * l for l in L], np.array([.005, .009, .008, .0065, .007, .005, .0045, .0035, .002]) * max(.9, k), s.bone(wrist_R=1.), "Stab", 8)
