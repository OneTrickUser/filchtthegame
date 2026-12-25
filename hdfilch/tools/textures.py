# Prozedurale Texturen, im UV-Raum aus 3D-Positionen "gebacken": Haut (Farbe, Normal, Rauheit), Stoffe
import numpy as np
from PIL import Image, ImageFilter

RNG = np.random.default_rng(7)
_PERM = RNG.permutation(4096)
_GRAD = RNG.normal(size=(4096, 3))
_GRAD /= np.linalg.norm(_GRAD, axis=1, keepdims=True)

def _h(ix, iy, iz):
    return _PERM[(_PERM[(_PERM[ix & 4095] + iy) & 4095] + iz) & 4095]

def noise3(p):
    # Gradientenrauschen, p: (n,3) -> (n,) in ca. [-1,1]
    p = np.asarray(p, float)
    i = np.floor(p).astype(np.int64)
    f = p - i
    u = f * f * f * (f * (f * 6 - 15) + 10)
    out = 0.0
    res = np.zeros(len(p))
    for dx in (0, 1):
        for dy in (0, 1):
            for dz in (0, 1):
                g = _GRAD[_h(i[:, 0] + dx, i[:, 1] + dy, i[:, 2] + dz)]
                d = f - np.array([dx, dy, dz])
                w = (u[:, 0] if dx else 1 - u[:, 0]) * (u[:, 1] if dy else 1 - u[:, 1]) * (u[:, 2] if dz else 1 - u[:, 2])
                res += w * (g * d).sum(1)
    return res * 1.6

def fbm(p, oct=4, lac=2.0, gain=0.5):
    s, a, f = 0.0, 1.0, 1.0
    tot = 0.0
    for _ in range(oct):
        s = s + a * noise3(p * f)
        tot += a; a *= gain; f *= lac
    return s / tot

def cells(p, density):
    # einfacher "Worley"-Ersatz: Abstand zum nächsten Zufallspunkt im Gitter
    q = p * density
    i = np.floor(q).astype(np.int64)
    best = np.full(len(p), 9.0)
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            for dz in (-1, 0, 1):
                c = i + np.array([dx, dy, dz])
                h = _h(c[:, 0], c[:, 1], c[:, 2])
                o = np.stack([(_PERM[h] / 4096.0), (_PERM[(h + 17) & 4095] / 4096.0), (_PERM[(h + 101) & 4095] / 4096.0)], 1)
                d = np.linalg.norm(q - (c + o), axis=1)
                best = np.minimum(best, d)
    return best

def raster(P, N, uv, tris, size):
    # liefert Position/Normal je Texel + Maske
    H = W = size
    pos = np.zeros((H, W, 3), np.float32); nrm = np.zeros((H, W, 3), np.float32)
    tid = np.full((H, W), -1, np.int32)
    UV = uv * np.array([W, H])
    T = np.array(tris)
    for k, (a, b, c) in enumerate(T):
        pa, pb, pc = UV[a], UV[b], UV[c]
        x0 = int(max(0, np.floor(min(pa[0], pb[0], pc[0])))); x1 = int(min(W - 1, np.ceil(max(pa[0], pb[0], pc[0]))))
        y0 = int(max(0, np.floor(min(pa[1], pb[1], pc[1])))); y1 = int(min(H - 1, np.ceil(max(pa[1], pb[1], pc[1]))))
        if x1 < x0 or y1 < y0:
            continue
        xs, ys = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        d = (pb[1] - pc[1]) * (pa[0] - pc[0]) + (pc[0] - pb[0]) * (pa[1] - pc[1])
        if abs(d) < 1e-12:
            continue
        l1 = ((pb[1] - pc[1]) * (xs - pc[0]) + (pc[0] - pb[0]) * (ys - pc[1])) / d
        l2 = ((pc[1] - pa[1]) * (xs - pc[0]) + (pa[0] - pc[0]) * (ys - pc[1])) / d
        l3 = 1 - l1 - l2
        m = (l1 >= -0.02) & (l2 >= -0.02) & (l3 >= -0.02)
        if not m.any():
            continue
        yy = (ys[m] - 0.5).astype(int); xx = (xs[m] - 0.5).astype(int)
        L = np.stack([l1[m], l2[m], l3[m]], 1)
        pos[yy, xx] = L @ P[[a, b, c]]
        nrm[yy, xx] = L @ N[[a, b, c]]
        tid[yy, xx] = k
    mask = tid >= 0
    n = np.linalg.norm(nrm, axis=2, keepdims=True)
    nrm = nrm / np.maximum(n, 1e-9)
    return pos, nrm, mask

def dilate(img, mask, it=8):
    # Farben über die UV-Inselränder hinaus verlängern
    img = img.copy(); m = mask.copy()
    for _ in range(it):
        acc = np.zeros_like(img, dtype=np.float32); cnt = np.zeros(m.shape, np.float32)
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            sm = np.roll(m, (dy, dx), (0, 1)); si = np.roll(img, (dy, dx), (0, 1))
            acc += si * sm[..., None]; cnt += sm
        new = (~m) & (cnt > 0)
        img[new] = acc[new] / cnt[new][:, None]
        m = m | new
    return img

def smooth(a, lo, hi, x):
    t = np.clip((x - lo) / (hi - lo), 0, 1)
    return t * t * (3 - 2 * t)

def height_to_normal(h, mask, strength):
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 0.5
    gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 0.5
    n = np.stack([-gx * strength, gy * strength, np.ones_like(h)], 2)
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    return n

def to_img(a):
    return Image.fromarray(np.clip(a * 255 + 0.5, 0, 255).astype(np.uint8))

def skin(Pv, Nv, uv, tris, HEAD, size=2048, hair=None):
    pos, nrm, mask = raster(Pv, Nv, uv, tris, size)
    p = pos[mask]; n = nrm[mask]
    # Landmarken
    eyeL, eyeR = HEAD["eye.L"], HEAD["eye.R"]
    eye_c = (eyeL + eyeR) / 2
    head_c = HEAD["head"] + np.array([0, 0.09, 0.01])
    face = (np.abs(Pv[:, 0]) < 0.012) & (Pv[:, 1] > eye_c[1] - 0.09) & (Pv[:, 1] < eye_c[1])
    nose = Pv[face][np.argmax(Pv[face][:, 2])]
    mouth = nose + np.array([0, -0.036, -0.012])
    chin = nose + np.array([0, -0.085, -0.02])
    d_nose = np.linalg.norm(p - nose, axis=1)
    d_eL = np.linalg.norm(p - eyeL, axis=1); d_eR = np.linalg.norm(p - eyeR, axis=1)
    d_eye = np.minimum(d_eL, d_eR)
    d_mouth = np.linalg.norm((p - mouth) * np.array([0.65, 1.6, 1.0]), axis=1)
    rel = p - head_c
    on_head = p[:, 1] > HEAD["neck03"][1] - 0.01
    front = (p[:, 2] > eye_c[2] - 0.06) & on_head
    cheekL = np.linalg.norm(p - (eyeL + np.array([0.012, -0.04, 0.01])), axis=1)
    cheekR = np.linalg.norm(p - (eyeR + np.array([-0.012, -0.04, 0.01])), axis=1)
    ear = on_head & (np.abs(p[:, 0]) > np.abs(eyeL[0]) + 0.035) & (p[:, 2] < eye_c[2] - 0.05)
    hands = (np.abs(p[:, 0]) > 0.45) | ((p[:, 1] < 1.0) & (np.abs(p[:, 0]) > 0.2))

    # Grundfarbe: blass, leicht gelblich-grau
    base = np.array([0.60, 0.44, 0.355])
    col = np.tile(base, (len(p), 1))
    blot = fbm(p * 18.0, 4)
    col *= (1.0 + 0.16 * blot)[:, None]; col *= 1 + 0.10 * fbm(p * 7.0 + 9.0, 3)[:, None] * np.array([0.5, 1.0, 1.2])
    # Rötungen: Nase, Wangen, Ohren, Augenränder, Fingerknöchel
    red = 0.55 * np.exp(-(d_nose / 0.018) ** 2) + 0.35 * np.exp(-(np.minimum(cheekL, cheekR) / 0.022) ** 2) * front
    red += 0.4 * ear + 0.25 * np.exp(-(d_eye / 0.022) ** 2) * front
    red += 0.18 * hands
    red *= 0.8 + 0.4 * (fbm(p * 60.0, 3) * 0.5 + 0.5)
    col = col * (1 - red[:, None] * 0.35) + red[:, None] * 0.35 * np.array([0.78, 0.36, 0.33])
    # Tränensäcke: dunkel-violett
    bag = np.exp(-(np.minimum(np.linalg.norm(p - (eyeL + np.array([0, -0.017, 0.006])), axis=1),
                              np.linalg.norm(p - (eyeR + np.array([0, -0.017, 0.006])), axis=1)) / 0.012) ** 2) * front
    col = col * (1 - 0.35 * bag[:, None]) + 0.35 * bag[:, None] * np.array([0.42, 0.3, 0.33])
    # Lippen
    lip = np.exp(-(d_mouth / 0.012) ** 4) * front
    col = col * (1 - 0.5 * lip[:, None]) + 0.5 * lip[:, None] * np.array([0.62, 0.38, 0.36])
    # Altersflecken (Stirn, Glatze, Hände)
    spots = (cells(p, 90.0) < 0.16) & ((p[:, 1] > eye_c[1] + 0.02) | hands)
    spots &= fbm(p * 30.0 + 3.0, 2) > 0.1
    col[spots] = col[spots] * np.array([0.82, 0.72, 0.62])
    # Bartstoppeln: graue Pünktchen in der Bartregion
    ed = 0.006 * fbm(p * 45.0, 3)
    bw = smooth(0, 1, 1, (nose[1] - 0.002 + ed - p[:, 1]) / 0.012) * smooth(0, 1, 1, (p[:, 2] - eye_c[2] + 0.085 + ed) / 0.03) * on_head
    side_ = np.abs(p[:, 0]) / 0.035                              # Wangen: Bartgrenze fällt vom Ohr zum Mund ab
    bw *= smooth(0, 1, 1, (mouth[1] + 0.018 + 0.012 * side_ + ed - p[:, 1]) / 0.012) * (1 - np.clip(lip * 2, 0, 1)) * smooth(0, 1, 1, (p[:, 1] - HEAD["neck03"][1] + 0.02) / 0.02)
    stub = (cells(p, 620.0) < 0.22) * bw
    col = col * (1 - bw[:, None] * np.array([0.13, 0.11, 0.08]))
    col = col * (1 - 0.5 * stub[:, None]) + 0.5 * stub[:, None] * np.array([0.42, 0.41, 0.40])
    # leichter Grauschleier auf der Kopfhaut
    scalp = on_head & (p[:, 1] > eye_c[1] + 0.05)
    col[scalp] *= np.array([0.97, 0.95, 0.95])
    if hair is not None:
        hw = hair(p)[:, None]
        col = col * (1 - hw) + hw * np.array([0.36, 0.33, 0.3]) * (0.85 + 0.3 * fbm(p * 300.0, 2)[:, None])
    col = np.clip(col, 0, 1)

    # Höhe: Poren + Falten
    hgt = 0.25 * (cells(p, 1100.0) > 0.25).astype(float) + 0.25 * fbm(p * 400.0, 2)
    dfore = (p[:, 1] > eye_c[1] + 0.025) & front & (p[:, 1] < eye_c[1] + 0.075)
    hgt += dfore * 0.45 * (0.6 + 0.4 * fbm(p * 25.0, 2)) * np.sin(p[:, 1] * 2 * np.pi / 0.009 + 2.0 * fbm(p * 50.0, 2)) * smooth(0.0, 0.01, 1, (p[:, 1] - eye_c[1] - 0.02) / 0.02)
    for e, sx in ((eyeL, 1.0), (eyeR, -1.0)):
        q = p - (e + np.array([sx * 0.026, -0.002, -0.012]))
        r = np.linalg.norm(q, axis=1)
        ang = np.arctan2(q[:, 1], q[:, 0] * sx)
        crow = np.exp(-((r - 0.016) / 0.01) ** 2) * (np.abs(ang) < 1.0) * (sx * q[:, 0] > 0)
        hgt += crow * 0.8 * np.sin(ang * 14.0)
    # Nasolabialfalten
    for sx in (1.0, -1.0):
        a = nose + np.array([sx * 0.018, -0.008, -0.012]); b = mouth + np.array([sx * 0.028, -0.006, -0.012])
        ab = b - a; t = np.clip(((p - a) @ ab) / (ab @ ab), 0, 1)
        dist = np.linalg.norm(p - (a + t[:, None] * ab), axis=1)
        hgt -= 1.6 * np.exp(-(dist / 0.0035) ** 2) * front
    neck = (p[:, 2] < mouth[2] - 0.05) & (p[:, 1] < HEAD["neck03"][1] + 0.02) & (p[:, 1] > HEAD["neck01"][1] - 0.04)
    hgt += neck * 0.6 * np.sin(p[:, 1] * 2 * np.pi / 0.011 + fbm(p * 40.0, 2))
    hgt += hands * 0.5 * fbm(p * 220.0, 3)

    rough = 0.6 - 0.12 * np.exp(-(d_nose / 0.03) ** 2) - 0.08 * dfore - 0.12 * lip + 0.06 * fbm(p * 80.0, 2)

    C = np.zeros((size, size, 3), np.float32); C[mask] = col
    Hh = np.zeros((size, size), np.float32); Hh[mask] = hgt
    R = np.zeros((size, size), np.float32); R[mask] = rough
    C = dilate(C, mask, 10)
    Hh = dilate(Hh[..., None], mask, 10)[..., 0]
    R = dilate(R[..., None], mask, 10)[..., 0]
    Nn = height_to_normal(Hh, mask, 1.5)
    orm = np.stack([np.ones_like(R), R, np.zeros_like(R)], 2)
    return {"albedo": to_img(C), "normal": to_img(Nn * 0.5 + 0.5), "orm": to_img(orm),
            "landmarks": {"nose": nose, "mouth": mouth, "chin": chin, "head_c": head_c}}

def age_eye(img):
    a = np.asarray(img).astype(np.float32) / 255.0
    # Augenweiß leicht gelblich/rötlich, Iris etwas blasser
    a[..., :3] = a[..., :3] * np.array([1.0, 0.95, 0.86])
    return Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))

def fabric(size, base, kind="wool", seed=0):
    # kachelbarer Stoff: Farbe + Normal + ORM
    y, x = np.mgrid[0:size, 0:size] / size
    p = np.stack([np.cos(2 * np.pi * x), np.sin(2 * np.pi * x), np.cos(2 * np.pi * y), np.sin(2 * np.pi * y)], -1)
    pp = np.stack([p[..., 0] * 3 + p[..., 2] * 0.0, p[..., 1] * 3, p[..., 2] * 3 + p[..., 3] * 3 * 0.37], -1).reshape(-1, 3)
    n1 = fbm(pp * 2.0 + seed, 5).reshape(size, size)
    n2 = fbm(np.stack([p[..., 2] * 20, p[..., 3] * 20, p[..., 0] * 0.5], -1).reshape(-1, 3), 2).reshape(size, size)
    if kind == "wool":
        weave = np.sin(x * size * np.pi * 0.5) * np.sin(y * size * np.pi * 0.5)
        h = 0.35 * weave + 0.4 * n1 + 0.25 * n2
        col = np.array(base) * (0.86 + 0.14 * n1[..., None]) * (0.95 + 0.05 * weave[..., None])
        rough = 0.86 + 0.08 * n2
    else:  # Leder
        cr = fbm(np.stack([p[..., 0] * 8, p[..., 1] * 8, p[..., 2] * 8], -1).reshape(-1, 3), 4).reshape(size, size)
        h = 0.6 * cr + 0.2 * n2
        col = np.array(base) * (0.8 + 0.25 * cr[..., None])
        rough = 0.45 + 0.25 * np.clip(cr, 0, 1)
    nrm = height_to_normal(h, None, 1.4 if kind == "wool" else 0.8)
    orm = np.stack([np.ones_like(rough), rough, np.zeros_like(rough)], 2)
    return to_img(np.clip(col, 0, 1)), to_img(nrm * 0.5 + 0.5), to_img(np.clip(orm, 0, 1))
