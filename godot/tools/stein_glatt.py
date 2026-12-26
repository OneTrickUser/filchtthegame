# Einzelne helle Steine in castle_wall_slates angleichen (fielen als wiederkehrende helle Flecken auf den Wänden auf). Einmal auf die Originaltextur anwenden.
import os
import numpy as np
from PIL import Image, ImageFilter
f = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "tex", "castle_wall_slates", "castle_wall_slates_diff_1k.jpg")
im = Image.open(f).convert("RGB"); a = np.asarray(im).astype(float)
g = np.asarray(im.convert("L").filter(ImageFilter.GaussianBlur(9))).astype(float); med = np.median(g)
wide = np.asarray(im.filter(ImageFilter.GaussianBlur(9))).astype(float); mean = np.median(wide.reshape(-1, 3), axis=0)
k = np.clip((g - med * 1.13) / (med * 0.22), 0, 1)[..., None]
b = a * (1 - k) + a / np.maximum(wide, 1) * mean * 0.93 * k
Image.fromarray(np.clip(b, 0, 255).astype(np.uint8)).save(f, quality=94)
