#!/usr/bin/env python3
# Englische Fassung. Jede Zeichenkette im Code wird 1:1 ersetzt, daraus entsteht ein zweiter Satz Skripte (Paket englisch.pck, siehe scripts/start.gd).
#   uebersetzen.py liste [datei.gd …]   → noch nicht übersetzte Texte, je Zeile ein Text wie im Code
#   uebersetzen.py nummern N datei…     → schreibt die offenen Texte nummeriert (für die Übersetzung) nach docs/englisch/offen.txt
#   uebersetzen.py nimm datei.en        → liest „Nummer|Englisch“ zu offen.txt ein und ergänzt docs/englisch/en.json
#   uebersetzen.py bau ziel/            → schreibt die englischen Skripte nach ziel/scripts
#   uebersetzen.py stand                → Fortschritt je Datei
import re, sys, os, json, glob
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); E = os.path.join(D, "..", "docs", "englisch"); J = os.path.join(E, "en.json")
AUS = {"dev.gd", "rig.gd", "schach_regeln.gd", "reisetest.gd", "start.gd"}
LIT = re.compile(r'"((?:[^"\\\n]|\\.)*)"')
def teile(src):            # (Code/Text, istText) – Kommentare überspringen
    i = 0; n = len(src); out = []; a = 0
    while i < n:
        c = src[i]
        if c == "#":
            j = src.find("\n", i); i = n if j < 0 else j
        elif src.startswith('"""', i):
            j = src.find('"""', i + 3); i = (n if j < 0 else j + 3)
        elif c == '"':
            m = LIT.match(src, i)
            if not m: i += 1; continue
            out.append((src[a:i], False)); out.append((m.group(1), True)); a = i = m.end()
        elif c == "'":
            j = i + 1
            while j < n and src[j] != "'" and src[j] != "\n": j += 2 if src[j] == "\\" else 1
            i = j + 1
        else: i += 1
    out.append((src[a:], False)); return out
# Namen von Modellen, Materialien und Knoten: gleiches Wort kann Anzeige sein („Eimer“). Solche Stellen werden nur ersetzt, wenn sie in docs/englisch/doppelt.txt stehen.
import struct
def _namen():
    N = set("minX maxX minZ maxZ top bottom Annex".split())
    for f in [f for v in ("assets", "world", "models") for f in glob.glob(os.path.join(D, v, "**", "*.glb"), recursive=True)]:
        b = open(f, "rb").read(20); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(open(f, "rb").read(20 + n)[20:])
        for k in ("meshes", "nodes", "materials", "animations"): N |= {x.get("name", "") for x in j.get(k, [])}
    for f in glob.glob(os.path.join(D, "scripts", "*.gd")):
        t = open(f, encoding="utf-8").read(); N |= set(re.findall(r'\.name = "([^"]+)"', t)) | set(re.findall(r"class_name (\w+)", t))
    return N
NAMEN = _namen()
WORT = re.compile(r"[A-Za-zÄÖÜäöüß]{2,}")
MODELL = re.compile(r"(make|pr|has|size|mesh|material|viele|viel|many|get_node|get_node_or_null|find_child|find_children|is_action\w*|set_shader_parameter|tex|surf|p\.call|get_environment|print|out|push_error|begins_with|_tier|_wer|_viele)\($")
def anzeige(t, vor, nach):
    if not WORT.search(re.sub(r"%[\d.+-]*[a-z]|\[/?[a-z_]+[^\]]*\]|\\[ntu]", " ", t)): return False
    if "shader_type" in t or t in ("Bb", "Gm", "Dm", "Am", "hand.R", "hand_R", "Hand.R", "Master", "Effekte", "CheckBox") or t.startswith("@") or t.endswith("_") and " " not in t: return False
    if t in NAMEN or re.fullmatch(r"[A-Z][A-Za-z]*(3D|2D)|(Label|Button|Control|Node|Sprite|Mesh|Panel|ColorRect|Texture|HBox|VBox|Margin|Scroll|Grid)\w*", t): return False
    if re.search(r"res://|user://|\.(gd|glb|png|wav|ogg|tscn|json|gdshader|cfg|mp3)$|^[a-z0-9_/%.:-]+$|^#[0-9a-f]+$|^[A-Z_0-9]+$", t):
        return bool(re.search(r"^[A-ZÄÖÜ]{3,}$", t)) and bool(re.search(r"Ä|Ö|Ü", t))
    if MODELL.search(vor): return False
    if re.match(r"^[A-Z][A-Za-z0-9]*(_[A-Za-z0-9%]+)+_?$", t): return False
    return True
def dateien(): return sorted(f for f in glob.glob(os.path.join(D, "scripts", "*.gd")) if os.path.basename(f) not in AUS)
def texte(f):
    P = teile(open(f, encoding="utf-8").read()); r = []
    for i, (t, s) in enumerate(P):
        if s and anzeige(t, P[i - 1][0].rstrip(" "), P[i + 1][0]): r.append(t)
    return r
def lade(): return json.load(open(J, encoding="utf-8")) if os.path.exists(J) else {}
if __name__ == "__main__":
    en = lade(); a = sys.argv[1:]; A = {os.path.basename(f): f for f in dateien()}
    if a[0] in ("liste", "nummern"):
        N = [x for x in a[1:] if x.endswith(".gd")] or list(A); seen = set(); L = []
        for f in N:
            K = [t for t in texte(A[f]) if t not in en and not (t in seen or seen.add(t))]
            if K: L.append((f, K))
        if a[0] == "liste":
            for f, K in L: print("## " + f); print("\n".join(K))
        else:
            n = 0; o = open(os.path.join(E, "offen.txt"), "w", encoding="utf-8")
            for f, K in L:
                o.write("## " + f + "\n")
                for t in K: n += 1; o.write("%d|%s\n" % (n, t))
            print(n, "Texte")
    elif a[0] == "nimm":
        O = {}
        for z in open(os.path.join(E, "offen.txt"), encoding="utf-8"):
            if not z.startswith("## "): k, t = z.rstrip("\n").split("|", 1); O[k] = t
        fehl = []; neu = 0; F = lambda s: sorted(re.findall(r"%[\d.+*-]*[a-zA-Z%]", s)); T_ = lambda s: sorted(re.findall(r"\[/?(?:b|i|u|center|right|font_size|color|font|url|img|wave|shake|rainbow|s)(?:=[^\]]*)?\]", s))
        for z in open(a[1], encoding="utf-8"):
            z = z.rstrip("\n")
            if not z or z.startswith("##"): continue
            k, t = z.split("|", 1)
            if k not in O: fehl.append((k, "unbekannt")); continue
            if t == "=": t = O[k]                      # bleibt gleich (Name, Schlüssel)
            if re.findall(r"%[\d.+*-]*[a-zA-Z%]", O[k]) != re.findall(r"%[\d.+*-]*[a-zA-Z%]", t): fehl.append((k, "Platzhalter", O[k], t)); continue
            if T_(O[k]) != T_(t): fehl.append((k, "Marken", O[k], t)); continue
            if not LIT.fullmatch('"' + t + '"'): fehl.append((k, "Anführungszeichen", t)); continue
            en[O[k]] = t; neu += 1; O.pop(k)
        json.dump(en, open(J, "w", encoding="utf-8"), ensure_ascii=False, indent=0); print("neu", neu, "· Fehler", len(fehl), "· fehlen", len(O))
        for x in fehl[:40]: print("  ", *x)
        print("  fehlend:", " ".join(list(O)[:60]))
    elif a[0] == "bau":
        DOP = {}; dop_n = set()
        for z in open(os.path.join(E, "doppelt.txt"), encoding="utf-8"):
            if not z.startswith("#") and z.count("|") >= 2: q = z.rstrip("\n").split("|", 3); DOP[(q[0], q[1])] = (q[2], re.compile(q[3]) if len(q) > 3 else None)
        # Mehrzahl-Endungen und Ähnliches: ganze Code-Stellen
        FLICK = {}
        for z in open(os.path.join(E, "flicken.txt"), encoding="utf-8"):
            if z.count("¦") == 2: q = z.rstrip("\n").split("¦"); FLICK.setdefault(q[0], []).append((q[1], q[2]))
        os.makedirs(os.path.join(a[1], "scripts"), exist_ok=True); g = 0
        for f in dateien():
            fn = os.path.basename(f); src = open(f, encoding="utf-8").read()
            for x, y in FLICK.get(fn, []):
                if x not in src: print("FLICKEN passt nicht:", fn, x)
                src = src.replace(x, y)
            P = teile(src); s = []
            for i, (t, ist) in enumerate(P):
                if ist:
                    vor = "".join(s[-6:]); vk = P[i - 1][0].rstrip(" "); d = DOP.get((fn, t)); k = (fn, t)
                    if d is None: d = DOP.get(("*", t)); k = ("*", t)
                    if d is not None and not (MODELL.search(vk) and (d[1] is None or not d[1].search(vor))) and (d[1] is None or d[1].search(vor) or d[1].search(vk)): s.append('"' + d[0] + '"'); g += 1; dop_n.add(k)
                    elif t in en and anzeige(t, vk, P[i + 1][0]): s.append('"' + en[t] + '"'); g += 1
                    else: s.append('"' + t + '"')
                else: s.append(t)
            aus = re.sub(r"(assets/bilder/(?:fresko%d|schrift|tagesprophet))(\.(?:jpg|png))", r"\1_en\2", "".join(s))       # Bilder mit Schrift: <name>_en
            aus = re.sub(r'"(plakat_(?:zug|bier|eule|besen))"', r'"\1_en"', aus)
            open(os.path.join(a[1], "scripts", fn), "w", encoding="utf-8").write(aus)
        for k in DOP:
            if k not in dop_n: print("doppelt.txt ohne Treffer:", *k)
        print("ersetzt", g)
    else:
        S = 0; Z = 0
        for f in A: K = texte(A[f]); o = [t for t in K if t not in en]; S += len(o); Z += sum(map(len, set(o))); print("%-22s %4d offen von %4d" % (f, len(o), len(K))) if o else None
        print("offen", S, "Zeichen", Z, "· übersetzt", len(en))
