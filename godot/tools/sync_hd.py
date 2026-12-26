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
# Stoffe, Shader und Rüstung sind im Hauptspiel inzwischen weiter als in der Demo – hier nur noch Figuren und ihre Steuerung.
cp("assets/char"); cp("scripts/anim_ctl.gd")
