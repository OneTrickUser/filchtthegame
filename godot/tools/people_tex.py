# Gemeinsame Texturen aller HD-Leute (Haut, Masken, graue Haarsträhnen, Auge) im MakeHuman-UV-Raum. Die Farbe kommt erst im Shader dazu.
import os, math, numpy as np
from PIL import Image, ImageFilter
from build_people import *
from textures import raster, dilate, smooth, height_to_normal, to_img, fbm, cells
S2 = 2048
s = Person("tex", dict(age=.5, h=1.78, face={})); vi, uv, T = split(BODY); pos, nrm, mask = raster(s.P[vi], s.N[vi], uv, T.tolist(), S2); p = pos[mask]; H = s.HEAD
eL, eR = H["eye.L"], H["eye.R"]; ec = (eL + eR) / 2; P = s.P[USED & s.head_]; mid = P[(np.abs(P[:, 0]) < .008) & (P[:, 1] > ec[1] - .09) & (P[:, 1] < ec[1] - .01)]; nose = mid[np.argmax(mid[:, 2])]
fr = P[(np.abs(P[:, 0]) < .006) & (P[:, 2] > ec[2] - .02)]; fr = fr[np.argsort(-fr[:, 1])]; lipz = fr[(fr[:, 1] < nose[1] - .015) & (fr[:, 1] > nose[1] - .055)]; mouth = np.array([0, H["head"][1], 0]); mouth = lipz[np.argmax(lipz[:, 2])]; print("Nase", nose, "Mund", mouth, "Auge", ec)
# Lippen genau: Netzflächen, deren UV-Insel die Lippen bildet, sind im MH-Netz nicht benannt -> Ellipse um die Mundlinie
def g(c, r): return np.exp(-(np.linalg.norm(p - c, axis=1) / r) ** 2)
head = p[:, 1] > H["neck03"][1] - .01; front = (p[:, 2] > ec[2] - .06) & head; hands = np.abs(p[:, 0]) > .42; ear = head & (np.abs(p[:, 0]) > eL[0] + .037) & (p[:, 2] < ec[2] - .05) & (p[:, 1] < ec[1] + .03) & (p[:, 1] > ec[1] - .05)
sx = np.array([1., 1, 1]); m_ = lambda f: f(1.) + f(-1.)
cheek = m_(lambda q: g(np.array([q * (eL[0] + .012), ec[1] - .038, ec[2] + .004]), .022)); dn = np.linalg.norm(p - nose, axis=1); de = np.minimum(np.linalg.norm(p - eL, axis=1), np.linalg.norm(p - eR, axis=1))
kn = np.zeros(len(p))
for q in ("L", "R"):
    for f in range(1, 6):
        for j in (1, 2):
            n = "finger%d-%d.%s" % (f, j, q); kn = np.maximum(kn, g(H[n], .009))
f1, f2, f3 = fbm(p * 18, 4), fbm(p * 7 + 9, 3), fbm(p * 60, 3); C = np.ones((len(p), 3)) * (1 + .12 * f1)[:, None] * (1 + .09 * f2[:, None] * np.array([.4, 1, 1.2]))
red = .45 * np.exp(-(dn / .017) ** 2) + .30 * cheek * front + .35 * ear + .2 * np.exp(-(de / .022) ** 2) * front + .35 * kn + .10 * hands; red *= .8 + .4 * (f3 * .5 + .5); C *= 1 - red[:, None] * np.array([-.06, .36, .34])
spots = (cells(p, 60.) < .10) & (fbm(p * 20 + 3, 2) > .15); C[spots] *= np.array([.8, .68, .6])
Hy, Hz = np.zeros(len(p)), 0; por = .22 * (cells(p, 1100.) > .25) + .22 * fbm(p * 400, 2) + hands * .35 * fbm(p * 220, 3); jung = por.copy(); alt = por.copy()
fore = sst(0, 1, (p[:, 1] - ec[1] - .028) / .015) * sst(0, 1, (ec[1] + .078 - p[:, 1]) / .015) * front * sst(0, 1, (.055 - np.abs(p[:, 0])) / .02); alt += fore * .55 * (.6 + .5 * fbm(p * 25, 2)) * np.sin(p[:, 1] * 2 * np.pi / .0095 + 2.2 * fbm(p * 30, 2))
for e, q in ((eL, 1.), (eR, -1.)):
    v = p - (e + np.array([q * .024, -.002, -.010])); r = np.linalg.norm(v, axis=1); a = np.arctan2(v[:, 1], v[:, 0] * q); alt += np.exp(-((r - .016) / .010) ** 2) * (np.abs(a) < 1.) * (q * v[:, 0] > 0) * .8 * np.sin(a * 14); u = p - (e + np.array([0, -.017, .006])); alt -= .8 * np.exp(-((np.linalg.norm(u * [.6, 1.6, 1], axis=1) - .009) / .0022) ** 2) * (u[:, 1] < 0) * front
for q in (1., -1.):
    a = nose + np.array([q * .019, -.006, -.014]); b = mouth + np.array([q * .029, -.008, -.014]); ab = b - a; t = np.clip((p - a) @ ab / (ab @ ab), 0, 1); d = np.linalg.norm(p - (a + t[:, None] * ab), axis=1); alt -= 1.5 * np.exp(-(d / .0034) ** 2) * front; jung -= .35 * np.exp(-(d / .004) ** 2) * front
nk = (p[:, 1] < H["neck03"][1] + .02) & (p[:, 1] > H["neck01"][1] - .04) & ~hands; alt += nk * .6 * np.sin(p[:, 1] * 2 * np.pi / .011 + fbm(p * 40, 2)); alt += hands * .5 * fbm(p * np.array([90, 160, 90]), 3)
# Masken
q = p - mouth; w = .0245; bogen = .0062 * (1 - np.clip(np.abs(q[:, 0]) / w, 0, 1) ** 2.2); oben = bogen * (1 - .22 * np.exp(-(q[:, 0] / .003) ** 2) + .1); yl = q[:, 1] + .002; lip = sst(0, 1, np.clip((np.where(yl > 0, oben, bogen * 1.25) - np.abs(yl)) / .0022 + .5, 0, 1)) * front * (np.abs(q[:, 0]) < w) * (q[:, 2] > -.03)
fz = fbm(p * 30, 2); fre = np.clip((.16 - cells(p, 260.)) * 14, 0, 1) * (cells(p + 3.3, 90.) > .2) * np.clip(m_(lambda k: g(np.array([k * .026, ec[1] - .032, ec[2] + .012]), .026)) + np.exp(-(dn / .022) ** 2) + .25 * front + .15 * hands, 0, 1) * front + 0
ed = .006 * fbm(p * 45, 3); side = np.abs(p[:, 0]) / .035; bw = sst(0, 1, (p[:, 2] - ec[2] + .085 + ed) / .03) * head * sst(0, 1, (mouth[1] + .018 + .012 * side + ed - p[:, 1]) / .012) * (1 - np.clip(lip * 2, 0, 1)) * sst(0, 1, (p[:, 1] - H["neck03"][1] + .02) / .02); stub = bw * (.45 + .55 * (cells(p, 620.) < .24))
sh = np.clip(np.exp(-(de / .021) ** 2) * front * 1.1, 0, 1); bag = m_(lambda k: g(np.array([k * eL[0], ec[1] - .017, ec[2] + .006]), .012)) * front; schatten = np.clip(.6 * sh + .7 * bag, 0, 1)
rouge = np.clip(cheek * front + np.exp(-(dn / .016) ** 2) + .6 * ear + .5 * kn, 0, 1)
def linie(pts, r): return max_([np.exp(-(np.linalg.norm((p[:, :2] - (np.array(a) + np.clip(((p[:, :2] - a) @ (np.array(b) - a)) / np.sum((np.array(b) - a) ** 2), 0, 1)[:, None] * (np.array(b) - a))), axis=1) / r) ** 2) for a, b in zip(pts[:-1], pts[1:])]) * front
max_ = lambda L: np.max(L, 0); y0 = ec[1] + .044
blitz = linie([(.014, y0 + .013), (.007, y0 + .003), (.013, y0 + .002), (.005, y0 - .012)], .0011); schnitt = np.maximum.reduce([linie([(.045, ec[1] - .012), (.012, ec[1] - .062)], .0014), linie([(-.03, ec[1] + .05), (-.012, ec[1] + .008)], .0013), linie([(-.02, ec[1] - .025), (-.045, ec[1] - .058)], .0013)]) * .9
def voll(a, it=10): r = np.zeros((S2, S2, a.shape[1]), np.float32); r[mask] = a; return dilate(r, mask, it)
to_img(voll(np.clip(C * .5, 0, 1))).save(OUT + "/haut_farbe.jpg", quality=92)
for n, h in (("jung", jung), ("alt", alt)): hh = voll(h[:, None])[..., 0]; to_img(height_to_normal(hh, mask, 1.35) * .5 + .5).save(OUT + "/haut_normal_%s.png" % n)
for n, L in (("haut_maske1", (lip, fre, stub)), ("haut_maske2", (rouge, schatten, np.maximum(blitz, 0))), ("haut_maske3", (schnitt, fore * 0 + red, head * 1.))): Image.fromarray((np.clip(voll(np.stack(L, 1)), 0, 1) * 255).astype(np.uint8)).resize((1024, 1024), Image.LANCZOS).save(OUT + "/%s.png" % n)
Image.open(mh.MH + "/eyes/materials/brown_eye.png").convert("RGBA").resize((512, 512), Image.LANCZOS).save(OUT + "/auge.png")
# graue Haarsträhnen, 4 Spalten; Farbe kommt als Tönung dazu
R = np.random.default_rng(5); W_, H_ = 512, 1024; img = np.zeros((H_, W_, 4), np.float32); yy = np.arange(H_)
for c in range(4):
    x0 = c * 128
    for k in range(46 - c * 7):
        x = x0 + 8 + R.random() * 112; ph = R.random() * 6.28; amp = 1.5 + R.random() * 3; e = H_ * (.55 + .45 * R.random()); col = R.uniform(.55, 1.0); w = 1.1 + R.random() * 1.5; tl = yy / e; al = np.where(tl < 1, (1 - np.clip(tl, 0, 1) ** 3) * .95, 0); xs = x + amp * np.sin(yy / H_ * 7 + ph) + yy / H_ * R.normal() * 7
        for d in range(-3, 4): xi = (xs + d).astype(int); cov = np.clip(1 - np.abs(xi - xs) / w, 0, 1) * al; ok = (xi >= x0) & (xi < x0 + 128) & (cov > 0); a = cov[ok][:, None]; img[yy[ok], xi[ok], :3] = img[yy[ok], xi[ok], :3] * (1 - a) + col * a; img[yy[ok], xi[ok], 3] = np.maximum(img[yy[ok], xi[ok], 3], cov[ok])
a = img[..., 3:]; bl = lambda z: np.asarray(Image.fromarray((np.clip(z, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(6))).astype(np.float32) / 255; fill = bl(img[..., 0]) / np.maximum(bl(a[..., 0]), .02); g_ = np.where(a[..., 0] > .1, img[..., 0], np.clip(fill, .3, .85)); Image.fromarray((np.stack([g_, g_, g_, a[..., 0]], 2) * 255).astype(np.uint8), "RGBA").save(OUT + "/haar.png")
