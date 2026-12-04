# Kleidung und Haare für den realistischen Filch: Mantel (Oberteil + Schoß), Kragen, Knöpfe, Hose, Schuhe, Haare, Augenbrauen
import numpy as np
import textures

RNG = np.random.default_rng(11)

def _desc(order, bones_parent, root):
    out = {root}
    changed = True
    while changed:
        changed = False
        for n in order:
            p = bones_parent.get(n)
            if p in out and n not in out:
                out.add(n); changed = True
    return out

_PAR = None

def groups(order):
    import mh
    import json
    d = json.load(open(mh.MH + "/rigs/default.mhskel"))["bones"]
    par = {n: d[n]["parent"] for n in d}
    head = _desc(order, par, "neck01")
    hands = _desc(order, par, "wrist.L") | _desc(order, par, "wrist.R")
    feet = _desc(order, par, "foot.L") | _desc(order, par, "foot.R")
    return head, hands, feet

def dominant(W, order):
    return np.array(order)[np.argmax(W, axis=1)]

def covered(P, W, order, BI, HEAD):
    head, hands, feet = groups(order)
    dom = dominant(W, order)
    vis = np.isin(dom, list(head | hands))
    vis &= ~(np.isin(dom, list(head)) & (P[:, 1] < HEAD["neck01"][1] - 0.012))
    return ~vis

def _subset(faces, sel):
    return [(vs, ts) for vs, ts in faces if all(sel[v] for v in vs)]

def _prim_from_faces(P, N, W, faces, VT, H, offset, uv_scale, material, cut=None):
    vi, uv, tris = H["split_uv"](P, N, W, VT, faces)
    Q = P + N * offset[:, None] if np.ndim(offset) else P + N * offset
    pos = Q[vi]
    nrm = N[vi]
    jo, we = H["top4"](W[vi])
    uvs = uv * uv_scale
    tan = H["tangents"](pos, nrm, uvs * np.array([1, -1]), tris)
    return {"pos": pos, "nrm": nrm, "uv": uvs, "tan": tan, "idx": np.array(tris), "joints": jo, "weights": we, "material": material}

def _tex_mat(G, H, name, base, kind, seed, rough=None, double=True):
    a, n, o = textures.fabric(512, base, kind, seed)
    m = {"name": name, "pbrMetallicRoughness": {"baseColorTexture": {"index": G.image(H["png"](a), name + "_farbe")},
         "metallicFactor": 0.0, "roughnessFactor": 1.0, "metallicRoughnessTexture": {"index": G.image(H["png"](o), name + "_orm")}},
         "normalTexture": {"index": G.image(H["png"](n), name + "_normal")}, "doubleSided": double}
    return G.material(m)

def _ring_mesh(rings, closed_u=True):
    # rings: (R, S, 3) -> Dreiecke
    R, S, _ = rings.shape
    pos = rings.reshape(-1, 3)
    tris = []
    for r in range(R - 1):
        for s in range(S if closed_u else S - 1):
            a = r * S + s; b = r * S + (s + 1) % S; c = (r + 1) * S + s; d = (r + 1) * S + (s + 1) % S
            tris += [[a, c, b], [b, c, d]]
    return pos, np.array(tris)

def _support(pts, center, dirs):
    rel = pts[:, [0, 2]] - center
    return (rel @ dirs.T).max(axis=0)

def build(G, P, N, W, order, BI, HEAD, TAIL, body_faces, VT, LM, H):
    prims = []
    head, hands, feet = groups(order)
    dom = dominant(W, order)
    cov = covered(P, W, order, BI, HEAD)
    is_foot = np.isin(dom, list(feet))
    y_cut = (HEAD["upperleg01.L"][1] + HEAD["pelvis.L"][1]) * 0.5 + 0.02
    knee_y = HEAD["lowerleg01.L"][1]
    y_hem = knee_y - 0.22
    ankle_y = HEAD["foot.L"][1]

    m_coat = _tex_mat(G, H, "Mantel", [0.20, 0.13, 0.09], "wool", 1.0)
    m_trou = _tex_mat(G, H, "Hose", [0.13, 0.12, 0.12], "wool", 5.0)
    m_shoe = _tex_mat(G, H, "Schuhe", [0.07, 0.05, 0.04], "leather", 9.0, double=False)

    # ---- Mantel oben: Rumpf + Arme, aufgeblasen ----
    up = cov & ~is_foot & (P[:, 1] > y_cut - 0.04)
    lowerarm = np.isin(dom, ["lowerarm01.L", "lowerarm01.R", "lowerarm02.L", "lowerarm02.R"])
    off = np.full(len(P), 0.011)
    off[lowerarm] = 0.016
    belly = (P[:, 1] < HEAD["spine03"][1]) & (P[:, 1] > y_cut) & ~lowerarm
    off[belly] = 0.016
    faces_up = _subset(body_faces, up)
    prims.append(_prim_from_faces(P, N, W, faces_up, VT, H, off, 9.0, m_coat))

    # ---- Mantelschoß: Ringe um beide Beine, unten ausgestellt ----
    S = 72
    ang = np.linspace(0, 2 * np.pi, S, endpoint=False)
    dirs = np.stack([np.sin(ang), np.cos(ang)], 1)   # (x,z)
    legs = cov & ~is_foot
    ys = np.linspace(y_cut + 0.02, y_hem, 16)
    rings, wts = [], []
    center0 = None
    for k, y in enumerate(ys):
        band = legs & (np.abs(P[:, 1] - y) < 0.03)
        if k == 0 or center0 is None:
            center0 = P[band][:, [0, 2]].mean(0)
        sup = _support(P[band], center0, dirs)
        # glätten (zirkulär)
        for _ in range(3):
            sup = np.maximum(sup, (np.roll(sup, 1) + np.roll(sup, -1)) * 0.5)
        t = k / (len(ys) - 1)
        margin = 0.016 + 0.035 * t ** 1.5
        r = sup + margin
        ring = np.stack([center0[0] + dirs[:, 0] * r, np.full(S, y), center0[1] + dirs[:, 1] * r], 1)
        rings.append(ring)
        wl = np.clip(0.5 + ring[:, 0] / 0.16, 0, 1)
        legw = 0.8 * (t ** 1.2)
        w = np.zeros((S, len(order)), np.float32)
        w[:, BI["root"]] = 1 - legw
        upf = 1 - 0.35 * t
        w[:, BI["upperleg01.L"]] = legw * wl * upf
        w[:, BI["upperleg01.R"]] = legw * (1 - wl) * upf
        w[:, BI["lowerleg01.L"]] = legw * wl * (1 - upf)
        w[:, BI["lowerleg01.R"]] = legw * (1 - wl) * (1 - upf)
        wts.append(w)
    rings = np.array(rings)
    # Saum etwas ungleichmäßig
    rings[-1, :, 1] += 0.012 * textures.noise3(np.stack([ang, np.zeros(S), np.zeros(S)], 1) * 2.0)
    pos, tris = _ring_mesh(rings)
    Wsk = np.concatenate(wts)
    nrm = H["vnormals"](pos, tris.tolist())
    uv = np.stack([np.tile(ang / (2 * np.pi), len(ys)) * 9.0, np.repeat((y_cut - ys) / 0.12, S) * 1.0], 1)
    tan = H["tangents"](pos, nrm, uv * np.array([1, -1]), tris.tolist())
    jo, we = H["top4"](Wsk)
    prims.append({"pos": pos, "nrm": nrm, "uv": uv, "tan": tan, "idx": tris, "joints": jo, "weights": we, "material": m_coat})

    # ---- Kragen ----
    ny = HEAD["neck01"][1] + 0.005
    band = (np.abs(P[:, 1] - ny) < 0.012) & np.isin(dom, list(head) + ["spine01", "clavicle.L", "clavicle.R"])
    c = P[band][:, [0, 2]].mean(0)
    sup = _support(P[band], c, dirs)
    rings, wts = [], []
    for k, h in enumerate(np.linspace(-0.055, 0.012, 6)):
        t = k / 5
        r = sup + 0.012 + 0.008 * t
        ring = np.stack([c[0] + dirs[:, 0] * r, np.full(S, ny + h), c[1] + dirs[:, 1] * r + 0.004 * t], 1)
        rings.append(ring)
        w = np.zeros((S, len(order)), np.float32)
        w[:, BI["spine01"]] = 1 - 0.7 * t; w[:, BI["neck01"]] = 0.7 * t
        wts.append(w)
    rings = np.array(rings)
    # Kragen vorne offen
    front = np.cos(ang) > 0.8
    pos, tris = _ring_mesh(rings)
    keep = [tr for tr in tris.tolist() if not all(front[i % S] for i in tr)]
    tris = np.array(keep)
    nrm = H["vnormals"](pos, tris.tolist())
    uv = np.stack([np.tile(ang / (2 * np.pi), 6) * 9.0, np.repeat(np.linspace(0, 0.8, 6), S)], 1)
    tan = H["tangents"](pos, nrm, uv * np.array([1, -1]), tris.tolist())
    jo, we = H["top4"](np.concatenate(wts))
    prims.append({"pos": pos, "nrm": nrm, "uv": uv, "tan": tan, "idx": tris, "joints": jo, "weights": we, "material": m_coat})

    # ---- Ärmelaufschläge ----
    for side in ("L", "R"):
        a = HEAD["lowerarm02." + side]; b = HEAD["wrist." + side]
        ax = (b - a) / np.linalg.norm(b - a)
        ref = np.array([0, 1.0, 0]) if abs(ax[1]) < 0.9 else np.array([1.0, 0, 0])
        e1 = np.cross(ax, ref); e1 /= np.linalg.norm(e1); e2 = np.cross(ax, e1)
        near = (np.abs((P - b) @ ax + 0.035) < 0.02) & lowerarm
        rel = P[near] - b
        rr = np.sqrt(((rel @ e1) ** 2 + (rel @ e2) ** 2)).max() + 0.02
        rings = []
        for k, s in enumerate(np.linspace(-0.075, -0.012, 4)):
            rad = rr + (0.004 if k in (1, 2) else 0.0)
            rings.append(b + ax * s + (np.outer(np.cos(ang), e1) + np.outer(np.sin(ang), e2)) * rad)
        pos, tris = _ring_mesh(np.array(rings))
        nrm = H["vnormals"](pos, tris.tolist())
        uv = np.stack([np.tile(ang / (2 * np.pi), 4) * 4.0, np.repeat(np.linspace(0, 0.5, 4), S)], 1)
        tan = H["tangents"](pos, nrm, uv * np.array([1, -1]), tris.tolist())
        w = np.zeros((len(pos), len(order)), np.float32); w[:, BI["lowerarm02." + side]] = 1.0
        jo, we = H["top4"](w)
        prims.append({"pos": pos, "nrm": nrm, "uv": uv, "tan": tan, "idx": tris, "joints": jo, "weights": we, "material": m_coat})

    # ---- Knöpfe ----
    m_btn = G.material({"name": "Knopf", "pbrMetallicRoughness": {"baseColorFactor": [0.12, 0.1, 0.08, 1], "metallicFactor": 0.6, "roughnessFactor": 0.35}})
    front_pts = up & (np.abs(P[:, 0]) < 0.012) & (N[:, 2] > 0.5)
    bp, bt, bw = [], [], []
    ys_b = np.linspace(HEAD["spine01"][1] + 0.02, y_cut + 0.02, 6)
    for y in ys_b:
        cand = np.where(front_pts & (np.abs(P[:, 1] - y) < 0.02))[0]
        if len(cand) == 0:
            continue
        v = cand[np.argmax(P[cand, 2])]
        c0 = P[v] + N[v] * 0.019
        u, vv = np.meshgrid(np.linspace(0, np.pi, 6), np.linspace(0, 2 * np.pi, 10))
        sph = np.stack([np.sin(u) * np.cos(vv), np.sin(u) * np.sin(vv), np.cos(u)], -1).reshape(-1, 3) * np.array([0.009, 0.009, 0.004])
        base = len(bp) * 0 + sum(len(x) for x in bp)
        bp.append(c0 + sph)
        for i in range(9):
            for j in range(5):
                a = i * 6 + j; b = (i + 1) * 6 + j
                bt += [[base + a, base + b, base + a + 1], [base + a + 1, base + b, base + b + 1]]
        bw.append(np.repeat(W[v][None], len(sph), 0))
    if bp:
        pos = np.concatenate(bp); tris = np.array(bt)
        nrm = H["vnormals"](pos, tris.tolist())
        jo, we = H["top4"](np.concatenate(bw))
        prims.append({"pos": pos, "nrm": nrm, "uv": None, "idx": tris, "joints": jo, "weights": we, "material": m_btn})

    # ---- Hose (Unterschenkel) ----
    trou = cov & ~is_foot & (P[:, 1] < y_hem + 0.08)
    prims.append(_prim_from_faces(P, N, W, _subset(body_faces, trou), VT, H, 0.006, 9.0, m_trou))
    # ---- Schuhe ----
    shoe = is_foot | (cov & (P[:, 1] < ankle_y + 0.02) & ~trou)
    f_shoe = _subset(body_faces, is_foot)
    pr = _prim_from_faces(P, N, W, f_shoe, VT, H, 0.008, 5.0, m_shoe)
    pr["pos"][:, 1] = np.maximum(pr["pos"][:, 1], 0.004)
    prims.append(pr)

    # ---- Haare ----
    prims += hair(G, P, N, W, order, BI, HEAD, LM, body_faces, dom, head, H)
    return prims

def _sample_faces(P, faces, sel_fn, n):
    tri = []
    for vs, ts in faces:
        if len(vs) == 4:
            tri += [[vs[0], vs[1], vs[2]], [vs[0], vs[2], vs[3]]]
        else:
            tri.append(vs)
    tri = np.array(tri)
    c = P[tri].mean(1)
    ok = sel_fn(c)
    tri = tri[ok]
    a = np.linalg.norm(np.cross(P[tri[:, 1]] - P[tri[:, 0]], P[tri[:, 2]] - P[tri[:, 0]]), axis=1)
    pick = RNG.choice(len(tri), n, p=a / a.sum())
    r1, r2 = RNG.random(n), RNG.random(n)
    s = np.sqrt(r1)
    b = np.stack([1 - s, s * (1 - r2), s * r2], 1)
    pts = (P[tri[pick]] * b[:, :, None]).sum(1)
    return pts

def _ribbons(paths, widths, cols, head_c):
    pos, tris, col, uv = [], [], [], []
    base = 0
    for path, w0, c in zip(paths, widths, cols):
        n = len(path)
        tang = np.gradient(path, axis=0)
        tang /= np.maximum(np.linalg.norm(tang, axis=1, keepdims=True), 1e-9)
        out = path - head_c
        out /= np.maximum(np.linalg.norm(out, axis=1, keepdims=True), 1e-9)
        side = np.cross(tang, out)
        side /= np.maximum(np.linalg.norm(side, axis=1, keepdims=True), 1e-9)
        t = np.linspace(0, 1, n)
        w = w0 * (1 - 0.75 * t)
        L = path - side * w[:, None] * 0.5
        R = path + side * w[:, None] * 0.5
        v = np.empty((2 * n, 3)); v[0::2] = L; v[1::2] = R
        pos.append(v)
        for i in range(n - 1):
            a = base + 2 * i
            tris += [[a, a + 2, a + 1], [a + 1, a + 2, a + 3]]
        cc = np.repeat(c[None], 2 * n, 0) * np.repeat(0.75 + 0.25 * t, 2)[:, None]
        col.append(np.concatenate([cc, np.ones((2 * n, 1))], 1))
        uv.append(np.stack([np.tile([0.0, 1.0], n), np.repeat(t, 2)], 1))
        base += 2 * n
    return np.concatenate(pos), np.array(tris), np.concatenate(col), np.concatenate(uv)

def hair(G, P, N, W, order, BI, HEAD, LM, body_faces, dom, head_set, H):
    head_c = LM["head_c"]
    eye_y = HEAD["eye.L"][1]
    eye_z = HEAD["eye.L"][2]
    top = P[np.isin(dom, list(head_set))][:, 1].max()
    neck_y = HEAD["neck01"][1]
    ear_x = abs(HEAD["eye.L"][0]) + 0.045

    def scalp(c):
        on = c[:, 1] > eye_y - 0.035
        behind = c[:, 2] < eye_z - 0.03 - np.clip((c[:, 1] - eye_y) * 0.25, 0, 1)
        sides = (np.abs(c[:, 0]) > ear_x - 0.01) & (c[:, 1] > eye_y - 0.03)
        # Glatze oben: Kranz bleibt
        crown = (c[:, 1] > top - 0.045) & (c[:, 2] > head_c[2] - 0.06)
        not_ear = ~((np.abs(c[:, 0]) > ear_x + 0.005) & (c[:, 1] < eye_y + 0.02) & (np.abs(c[:, 2] - (eye_z - 0.085)) < 0.03))
        return on & (behind | sides) & ~crown & not_ear & (c[:, 1] > eye_y - 0.06)

    n_guides, n_hair = 160, 2600
    groots = _sample_faces(P, body_faces, scalp, n_guides)
    roots = _sample_faces(P, body_faces, scalp, n_hair)
    # spärliche Strähnen auf der Glatze

    rad = np.array([0.0, 0.0, 0.0])
    hv = P[np.isin(dom, list(head_set)) & (P[:, 1] > eye_y - 0.02)]
    def push_out(p):
        # außerhalb des Kopfes halten (Kopfpunkte als Kollision über nächstem Punkt + Normalen)
        d = hv - p
        i = np.argmin((d * d).sum(1))
        q = hv[i]
        o = p - head_c
        oq = q - head_c
        lo, lq = np.linalg.norm(o), np.linalg.norm(oq)
        if lo < lq + 0.004:
            p = head_c + o / max(lo, 1e-6) * (lq + 0.004)
        return p

    seg = 0.012
    def grow(r, length, curl):
        n = r - head_c; n /= np.linalg.norm(n)
        d = n * 0.35 + np.array([0, -0.45, -0.35]) + np.array([np.sign(r[0]) * 0.15, 0, 0])
        d /= np.linalg.norm(d)
        pts = [r]
        p = r.copy()
        steps = max(3, int(length / seg))
        for k in range(steps):
            d = d + np.array([0, -0.22, -0.02]) + curl * RNG.normal(size=3) * 0.15
            d /= np.linalg.norm(d)
            p = p + d * seg
            p = push_out(p)
            if p[2] > eye_z - 0.045 and abs(p[0]) < ear_x + 0.014 and p[1] < top - 0.03:
                p[0] = np.sign(p[0] if abs(p[0]) > 1e-4 else 1.0) * (ear_x + 0.014)
                d[0] += np.sign(p[0]) * 0.3
            # Schultern/Mantel: nicht durch den Kragen
            if p[1] < neck_y + 0.03:
                o = np.array([p[0] - head_c[0], 0, p[2] - head_c[2]])
                lo = np.linalg.norm(o)
                if lo < 0.085:
                    p[[0, 2]] = (head_c + o / max(lo, 1e-6) * 0.085)[[0, 2]]
            pts.append(p.copy())
            if p[1] < neck_y - 0.02:
                break
        return np.array(pts)

    guides = []
    for r in groots:
        length = 0.16 + 0.06 * RNG.random()
        if r[1] > top - 0.06:
            length = 0.08
        guides.append(grow(r, length, 0.3))
    paths, widths, cols = [], [], []
    for r in roots:
        gi = np.argmin(np.linalg.norm(groots - r, axis=1))
        g = guides[gi]
        if np.linalg.norm(groots[gi] - r) > 0.03 or r[1] > top - 0.05:
            g = grow(r, 0.06 + 0.12 * RNG.random(), 0.5)
            paths.append(g)
        else:
            t = np.linspace(0, 1, len(g))[:, None]
            off = (r - groots[gi])
            pth = g + off * (1 - 0.8 * t) + RNG.normal(size=3) * 0.0015 * t
            cut = max(3, int(len(g) * (0.75 + 0.25 * RNG.random())))
            paths.append(pth[:cut])
        widths.append(0.0016 + 0.0008 * RNG.random())
        grey = RNG.random()
        c = np.array([0.45, 0.42, 0.38]) if grey < 0.5 else (np.array([0.66, 0.64, 0.62]) if grey < 0.85 else np.array([0.32, 0.28, 0.25]))
        cols.append(c * (0.85 + 0.3 * RNG.random()))
    # Augenbrauen: buschig, grau
    for side in (1.0, -1.0):
        e = HEAD["eye.L"] if side > 0 else HEAD["eye.R"]
        for k in range(520):
            t = RNG.random()
            x = e[0] + side * (-0.018 + 0.042 * t)
            y = e[1] + 0.017 + 0.007 * np.sin(t * np.pi) + RNG.normal() * 0.0025
            cand = np.where((np.abs(P[:, 0] - x) < 0.004) & (np.abs(P[:, 1] - y) < 0.004) & (P[:, 2] > e[2]))[0]
            if len(cand) == 0:
                continue
            v = cand[np.argmax(P[cand, 2])]
            r = P[v] + N[v] * 0.0005
            d = N[v] * 0.18 + np.array([side * 0.8, 0.2 + RNG.normal() * 0.25, 0.0])
            d = d - N[v] * (d @ N[v]) * 0.8
            d /= np.linalg.norm(d)
            L = 0.006 + 0.007 * RNG.random()
            pth = np.array([r + d * L * s + np.array([0, -0.002, 0]) * s * s for s in np.linspace(0, 1, 4)])
            paths.append(pth); widths.append(0.0007)
            cols.append(np.array([0.5, 0.48, 0.45]) if RNG.random() < 0.6 else np.array([0.72, 0.7, 0.68]))
    pos, tris, col, uv = _ribbons(paths, widths, cols, head_c)
    nrm = pos - head_c
    nrm /= np.linalg.norm(nrm, axis=1, keepdims=True)
    w = np.zeros((len(pos), len(order)), np.float32)
    w[:, BI["head"]] = 1.0
    jo, we = H["top4"](w)
    m_hair = G.material({"name": "Haare", "pbrMetallicRoughness": {"baseColorFactor": [1, 1, 1, 1], "metallicFactor": 0.0, "roughnessFactor": 0.45},
                         "doubleSided": True})
    return [{"pos": pos, "nrm": nrm, "uv": uv, "col": col, "idx": tris, "joints": jo, "weights": we, "material": m_hair}]
