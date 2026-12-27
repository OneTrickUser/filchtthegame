# Filchs Hosenbeine unter dem Mantel enger machen (sichtbar ist nur, was unter dem Saum herausschaut): der Stoff hat dann mehr Luft.
# Aufruf: hose_enger.py <filch.glb>  – ändert nur die Punkte des Materials „Hose“ oberhalb von 0,40 m; ein zweiter Aufruf tut nichts.
import sys, json, struct, numpy as np
f = sys.argv[1]; b = bytearray(open(f, "rb").read()); n = struct.unpack("<I", b[12:16])[0]; js = json.loads(b[20:20 + n]); off = 20 + n + 8
if js["asset"].get("extras", {}).get("hose"): sys.exit("schon gemacht")
for me in js["meshes"]:
    for p in me["primitives"]:
        if js["materials"][p["material"]]["name"] != "Hose": continue
        a = js["accessors"][p["attributes"]["POSITION"]]; v = js["bufferViews"][a["bufferView"]]; assert a["componentType"] == 5126 and "byteStride" not in v
        s = off + v.get("byteOffset", 0) + a.get("byteOffset", 0); P = np.frombuffer(bytes(b[s:s + a["count"] * 12]), np.float32).reshape(-1, 3).copy()
        for seite in (P[:, 0] > 0, P[:, 0] <= 0):
            for lo in np.arange(.36, .95, .02):
                m = seite & (P[:, 1] >= lo) & (P[:, 1] < lo + .02)
                nah = seite & (abs(P[:, 1] - lo - .01) < .05)
                if m.sum() == 0: continue
                c = (P[nah][:, [0, 2]].max(0) + P[nah][:, [0, 2]].min(0)) / 2; k = 1 - .30 * np.clip((P[m][:, 1] - .38) / .10, 0, 1) * np.clip((.86 - P[m][:, 1]) / .12, 0, 1)
                P[m, 0] = c[0] + (P[m, 0] - c[0]) * k; P[m, 2] = c[1] + (P[m, 2] - c[1]) * k
        b[s:s + a["count"] * 12] = P.astype(np.float32).tobytes(); a["min"] = [float(x) for x in P.min(0)]; a["max"] = [float(x) for x in P.max(0)]; print(me.get("name"), a["count"], "Punkte")
js["asset"].setdefault("extras", {})["hose"] = 1; j = json.dumps(js, separators=(",", ":"), ensure_ascii=False).encode(); j += b" " * (-len(j) % 4); rest = bytes(b[20 + n:])
open(f, "wb").write(b"glTF" + struct.pack("<II", 2, 20 + len(j) + len(rest)) + struct.pack("<I", len(j)) + b"JSON" + j + rest)
