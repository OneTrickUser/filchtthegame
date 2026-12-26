# Kleiner glTF-2.0-Schreiber (.glb) für Meshes mit Skin, Materialien, Texturen und Animationen
import json, struct, io
import numpy as np

class GLB:
    def __init__(self):
        self.j = {"asset": {"version": "2.0", "generator": "filch-tools"}, "scenes": [{"nodes": []}], "scene": 0,
                  "nodes": [], "meshes": [], "accessors": [], "bufferViews": [], "buffers": [], "materials": [],
                  "textures": [], "images": [], "samplers": [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}],
                  "skins": [], "animations": []}
        self.bin = bytearray()

    def _view(self, data: bytes, target=None):
        while len(self.bin) % 4:
            self.bin += b"\0"
        v = {"buffer": 0, "byteOffset": len(self.bin), "byteLength": len(data)}
        if target:
            v["target"] = target
        self.bin += data
        self.j["bufferViews"].append(v)
        return len(self.j["bufferViews"]) - 1

    def accessor(self, arr, kind, target=None, minmax=False, normalized=False):
        arr = np.ascontiguousarray(arr)
        ct = {np.dtype("int16"): 5122, np.dtype("float32"): 5126, np.dtype("uint16"): 5123, np.dtype("uint32"): 5125, np.dtype("uint8"): 5121}[arr.dtype]
        bv = self._view(arr.tobytes(), target)
        a = {"bufferView": bv, "componentType": ct, "count": int(arr.shape[0]), "type": kind}
        if normalized:
            a["normalized"] = True
        if minmax:
            a["min"] = arr.min(axis=0).tolist() if arr.ndim > 1 else [float(arr.min())]
            a["max"] = arr.max(axis=0).tolist() if arr.ndim > 1 else [float(arr.max())]
        self.j["accessors"].append(a)
        return len(self.j["accessors"]) - 1

    def image(self, png_bytes, name):
        bv = self._view(png_bytes)
        mime = "image/jpeg" if png_bytes[:2] == b"\xff\xd8" else "image/png"
        self.j["images"].append({"bufferView": bv, "mimeType": mime, "name": name})
        self.j["textures"].append({"source": len(self.j["images"]) - 1, "sampler": 0})
        return len(self.j["textures"]) - 1

    def material(self, m):
        self.j["materials"].append(m)
        return len(self.j["materials"]) - 1

    def mesh(self, name, prims):
        # prims: list of dict(pos, nrm, uv, idx, joints, weights, material, tangent?)
        out = []
        for p in prims:
            attr = {"POSITION": self.accessor(p["pos"].astype(np.float32), "VEC3", 34962, minmax=True),
                    "NORMAL": self.accessor(p["nrm"].astype(np.float32), "VEC3", 34962)}
            if p.get("uv") is not None:
                attr["TEXCOORD_0"] = self.accessor(p["uv"].astype(np.float32), "VEC2", 34962)
            if p.get("tan") is not None:
                attr["TANGENT"] = self.accessor(p["tan"].astype(np.float32), "VEC4", 34962)
            if p.get("col") is not None:
                attr["COLOR_0"] = self.accessor(p["col"].astype(np.float32), "VEC4", 34962)
            if p.get("joints") is not None:
                attr["JOINTS_0"] = self.accessor(p["joints"].astype(np.uint16), "VEC4", 34962)
                attr["WEIGHTS_0"] = self.accessor(p["weights"].astype(np.float32), "VEC4", 34962)
            idx = p["idx"].astype(np.uint32).reshape(-1)
            out.append({"attributes": attr, "indices": self.accessor(idx, "SCALAR", 34963), "material": p["material"]})
        self.j["meshes"].append({"name": name, "primitives": out})
        return len(self.j["meshes"]) - 1

    def node(self, n, root=False):
        self.j["nodes"].append(n)
        i = len(self.j["nodes"]) - 1
        if root:
            self.j["scenes"][0]["nodes"].append(i)
        return i

    def skin(self, joints, ibm, skeleton):
        a = self.accessor(ibm.astype(np.float32).reshape(-1, 16), "MAT4")
        self.j["skins"].append({"joints": joints, "inverseBindMatrices": a, "skeleton": skeleton})
        return len(self.j["skins"]) - 1

    def animation(self, name, times, channels):
        # channels: list of (node, path, values ndarray)
        t = self.accessor(times.astype(np.float32), "SCALAR", minmax=True)
        samplers, chans = [], []
        for node, path, vals in channels:
            kind = "VEC4" if path == "rotation" else "VEC3"
            o = self.accessor(vals.astype(np.float32), kind)
            samplers.append({"input": t, "output": o, "interpolation": "LINEAR"})
            chans.append({"sampler": len(samplers) - 1, "target": {"node": node, "path": path}})
        self.j["animations"].append({"name": name, "samplers": samplers, "channels": chans})

    def aufraeumen(self):
        # nicht mehr benutzte Daten (alte Animationen) aus der Datei werfen
        j = self.j; use = set()
        for m in j.get("meshes", []):
            for p in m["primitives"]:
                use |= set(p["attributes"].values()) | ({p["indices"]} if "indices" in p else set())
                for t in p.get("targets", []): use |= set(t.values())
        for s in j.get("skins", []): use |= {s["inverseBindMatrices"]} if "inverseBindMatrices" in s else set()
        for a in j.get("animations", []):
            for s in a["samplers"]: use |= {s["input"], s["output"]}
        am = {o: n for n, o in enumerate(sorted(use))}; acc = [j["accessors"][o] for o in sorted(use)]
        vs = sorted({a["bufferView"] for a in acc if "bufferView" in a} | {i["bufferView"] for i in j.get("images", []) if "bufferView" in i}); vm = {o: n for n, o in enumerate(vs)}
        neu = bytearray(); views = []
        for o in vs:
            v = dict(j["bufferViews"][o]); d = self.bin[v.get("byteOffset", 0):v.get("byteOffset", 0) + v["byteLength"]]
            while len(neu) % 4: neu += b"\0"
            v["byteOffset"] = len(neu); neu += d; views.append(v)
        for a in acc:
            if "bufferView" in a: a["bufferView"] = vm[a["bufferView"]]
        for i in j.get("images", []):
            if "bufferView" in i: i["bufferView"] = vm[i["bufferView"]]
        for m in j.get("meshes", []):
            for p in m["primitives"]:
                p["attributes"] = {k: am[v] for k, v in p["attributes"].items()}
                if "indices" in p: p["indices"] = am[p["indices"]]
                if "targets" in p: p["targets"] = [{k: am[v] for k, v in t.items()} for t in p["targets"]]
        for s in j.get("skins", []):
            if "inverseBindMatrices" in s: s["inverseBindMatrices"] = am[s["inverseBindMatrices"]]
        for a in j.get("animations", []):
            for s in a["samplers"]: s["input"], s["output"] = am[s["input"]], am[s["output"]]
        j["accessors"], j["bufferViews"], self.bin = acc, views, neu

    def save(self, path):
        for k in ["skins", "animations", "textures", "images", "materials"]:
            if not self.j[k]:
                del self.j[k]
        if "textures" not in self.j:
            del self.j["samplers"]
        while len(self.bin) % 4:
            self.bin += b"\0"
        self.j["buffers"] = [{"byteLength": len(self.bin)}]
        js = json.dumps(self.j).encode()
        while len(js) % 4:
            js += b" "
        with open(path, "wb") as f:
            f.write(struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(js) + 8 + len(self.bin)))
            f.write(struct.pack("<II", len(js), 0x4E4F534A)); f.write(js)
            f.write(struct.pack("<II", len(self.bin), 0x004E4942)); f.write(bytes(self.bin))

def load(path):
    # vorhandene .glb einlesen (zum Austauschen der Animationen)
    data = open(path, "rb").read()
    jl = struct.unpack("<I", data[12:16])[0]
    g = GLB()
    g.j = json.loads(data[20:20 + jl])
    bl = struct.unpack("<I", data[20 + jl:24 + jl])[0]
    g.bin = bytearray(data[28 + jl:28 + jl + bl])
    for k in ["skins", "animations", "textures", "images", "materials"]:
        g.j.setdefault(k, [])
    g.j.setdefault("samplers", [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}])
    return g
