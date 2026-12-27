# Tauscht nur die Animationen in assets/char/filch.glb aus (schnell, ohne Stoffsimulation/Texturen).
import os, sys, json
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gltf, anims
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "assets", "char", "filch.glb")
sk = json.load(open(os.path.join(HERE, "filch_skel.json")))
order = sk["order"]; PAR = sk["par"]
HEAD = {n: np.array(v) for n, v in sk["head"].items()}; TAIL = {n: np.array(v) for n, v in sk["tail"].items()}
BI = {n: i for i, n in enumerate(order)}
G = gltf.load(OUT)
byname = {n.get("name"): i for i, n in enumerate(G.j["nodes"])}
jnodes = [byname[n] for n in order]
G.j["animations"] = []
meta = anims.build(G, jnodes, order, BI, HEAD, TAIL, PAR)
G.aufraeumen(); G.save(OUT)
json.dump(meta, open(os.path.join(os.path.dirname(OUT), "filch_anim.json"), "w"))
print("Animationen neu:", meta)
