# Holt die HD-Figuren, Stoffe und Shader aus ../hdfilch (dort werden sie gebaut) ins Hauptspiel. Aufruf: python3 tools/sync_hd.py
import os, shutil, filecmp
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "hdfilch"); B = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
def cp(rel, to=None):
    s, d = os.path.join(A, rel), os.path.join(B, to or rel)
    if os.path.isdir(s):
        for f in sorted(os.listdir(s)): cp(rel + "/" + f)
        return
    os.makedirs(os.path.dirname(d), exist_ok=True)
    if not os.path.exists(d) or not filecmp.cmp(s, d, False): shutil.copyfile(s, d); print("neu:", rel)
for d in ["assets/char", "assets/tex", "assets/env/ruestung.glb", "assets/env/ruestung.glb.import", "assets/env/ruestung_teile.glb"]: cp(d)
for f in ["cloth", "leather", "hair", "char_metal", "eye", "cat_eye", "fur", "armor", "mail", "lantern_glass", "tri", "glass", "painting", "carpet"]:
    cp("shaders/%s.gdshader" % f)
cp("shaders/flame.gdshader", "shaders/candle.gdshader")
for f in ["coat_sim", "anim_ctl", "armor"]: cp("scripts/%s.gd" % f)
s = open(os.path.join(A, "scripts/char_mats.gd")).read().replace("res://shaders/flame.gdshader", "res://shaders/candle.gdshader")
open(os.path.join(B, "scripts/char_mats.gd"), "w").write(s)
