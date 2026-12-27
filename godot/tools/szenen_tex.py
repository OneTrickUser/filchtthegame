# Gemalte Landschaften und Szenen fürs Treppenhaus: eigene Spielansichten → Ölgemälde. Aufruf: szenen_tex.py <ordner mit ansichten>
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image, ImageFilter
HIER = os.path.dirname(os.path.abspath(__file__)); exec(open(os.path.join(HIER, "portraet_tex.py")).read().split("# --atlas")[0])      # noise, kuwahara
D = sys.argv[1]; W, H = 528, 384
# (Datei, Ausschnitt x, y, Breite (Anteile), Helligkeit, Farbstimmung)
S = [("land1/view_0", .14, .02, .72, 1.5, (1.0, .95, .80)), ("land2/view_0", .10, .05, .78, 1.5, (1.05, .92, .72)), ("land2/view_1", .05, .02, .85, 1.7, (1.08, .92, .70)), ("land1/view_5", .10, .02, .80, 1.6, (.95, .98, .82)),
     ("wld/f_3", .0, .0, .95, 1.0, (1.08, .95, .75)), ("wald1/view_0", .12, .05, .72, 2.0, (.88, 1.0, .86)), ("wald1/view_2", .10, .02, .80, 1.9, (.90, .98, .90)), ("ufer2/view_1", .0, .0, .95, 1.9, (.92, 1.0, .88)),
     ("dorf1/view_0", .02, .0, .9, 1.35, (1.05, .94, .76)), ("dorf1/view_4", .05, .0, .9, 1.35, (1.05, .92, .72)), ("land1/view_1", .08, .0, .85, 1.5, (1.03, .94, .80)), ("xm/f_2", .05, .0, .9, .95, (1.04, .97, .78)),
     ("ufer/view_2", .0, .0, .95, 2.0, (.95, 1.0, .82)), ("wt/t0", .12, .0, .76, 1.7, (1.05, .92, .78)), ("wald1/view_6", .10, .05, .76, 1.8, (.95, 1.0, .75)), ("ride/ride_06", .26, .12, .58, 1.8, (1.06, .92, .76))]
A = np.zeros((H * 4, W * 4, 3), np.uint8); yy, xx = np.mgrid[0:H, 0:W]; r = np.hypot(xx / W - .5, yy / H - .5)
for j, (f, x, y, b, hell, ton) in enumerate(S):
    im = Image.open(os.path.join(D, f + ".png")).convert("RGB"); w, h = im.size; bw = b * w; bh = bw * H / W
    if bh > h * (1 - y): bh = h * (1 - y); bw = bh * W / H
    a = np.asarray(im.crop((int(x * w), int(y * h), int(x * w + bw), int(y * h + bh))).resize((W, H), Image.LANCZOS)).astype(float) / 255
    a = 1 - np.exp(-a * hell * 1.25); l = a.mean(2, keepdims=True); a = np.clip(l + (a - l) * 1.25, 0, 1)          # Nacht aufhellen, Farben sattmalen
    a = a * 255 + (noise(H, W, 60)[..., None] - .5) * 34
    a = kuwahara(kuwahara(a, 4), 2) * (.90 + .2 * noise(H, W, 80)[..., None])
    strich = np.asarray(Image.fromarray((np.random.default_rng(j).random((H, W)) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.1))).astype(float); a += (strich - strich.mean())[..., None] * .16
    a = a * np.array(ton) * (1.06 - .55 * np.clip(r - .35, 0, 1)[..., None])
    A[(j // 4) * H:(j // 4 + 1) * H, (j % 4) * W:(j % 4 + 1) * W] = np.clip(a, 0, 255)
Image.fromarray(A).save(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "bilder", "szenen_atlas.jpg"), quality=90)
