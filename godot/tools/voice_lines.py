#!/usr/bin/env python3
"""Sammelt alle Sprechzeilen aus scripts/*.gd und ordnet ihnen eine Stimme zu.
Schlüssel = md5("<wer>|<text>")[:16] – genauso rechnet audio.gd zur Laufzeit.
Sprechblasen (g.bubble / say_bubble) laufen unter wer = "bubble"."""
import hashlib, json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPEAKERS = {"filch", "peeves", "percy", "fred", "george", "schueler", "erzaehler", "hagrid", "quirrell",
            "mcgonagall", "snape", "hermine", "dumbledore", "brief", "g_mcgonagall", "g_snape", "g_quirrell", ""}
# Konstanten-Listen mit Sprüchen → Stimme
CONSTS = {
    "SCOLD": "filch", "CAUGHT_FILCH": "filch",
    "REPLY": "kid", "PASS_FILCH": "whisper", "RUDE": "kid", "LITTER_SAY": "kid", "PASS_CAT": "whisper",
    "CLOAK_KID": "kid", "CAUGHT_KID": "kid", "SPOT_KID": "kid",
    "PASS_TEACHER": "teacher", "PASS_TEACHER_CAT": "teacher", "PASS_PARENT": "adult",
    "TAUNT_TWINS": "peeves", "BETRAY": "peeves", "DONE": "peeves",
}
# erstes Argument von g.bubble(...) → Stimme
TARGET = {"g.filch": "filch", "quirrell": "quirrell", "fred": "fred", "george": "george", "percy": "percy",
          "pv": "peeves", "k": "kid", "npc": "kid", "who.npc": "kid"}
STR = r'"((?:[^"\\]|\\.)*)"'

def unesc(s):
    return s.encode("utf-8").decode("unicode_escape").encode("latin-1").decode("utf-8") if "\\" in s else s

def key(who, text):
    return hashlib.md5((who + "|" + text).encode("utf-8")).hexdigest()[:16]

def collect():
    lines = {}
    def add(who, voice, text):
        if not text.strip() or "%" in text or text.startswith("Mrr") or "HRRRO" in text:
            return
        k = key(who, text)
        lines[k] = {"who": who, "voice": voice, "text": text}
    for fn in sorted(os.listdir(os.path.join(ROOT, "scripts"))):
        if not fn.endswith(".gd"):
            continue
        src = open(os.path.join(ROOT, "scripts", fn), encoding="utf-8").read()
        # Dialogzeilen: ["wer", "Text" ...]
        for m in re.finditer(r'\[\s*"(\w*)",\s*' + STR, src):
            who, text = m.group(1), unesc(m.group(2))
            if who in SPEAKERS and (who != "" or fn == "train_ride.gd"):
                v = who[2:] if who.startswith("g_") else (who or "erzaehler")
                add(who, v, text)
        # Konstanten-Listen
        for m in re.finditer(r'const (\w+) := \[(.*?)\]\n', src, re.S):
            if m.group(1) in CONSTS:
                for s in re.findall(STR, m.group(2)):
                    add("bubble", CONSTS[m.group(1)], unesc(s))
        # g.bubble(ziel, "Text" | [..][i] | ...)
        for m in re.finditer(r'g\.bubble\(([\w.]+),\s*(\[[^\]]*\]|' + STR + ')', src):
            v = TARGET.get(m.group(1))
            if v is None:
                continue
            for s in re.findall(STR, m.group(2)):
                add("bubble", v, unesc(s))
        # Antwort-Pools im Ermahnen (Erwachsene / Unschuldige)
        for m in re.finditer(r'(?:var pool: Array = |pool = )\[([^\]]*)\]', src):
            adult = "Besuch" in m.group(1)
            for s in re.findall(STR, m.group(1)):
                add("bubble", "adult" if adult else "kid", unesc(s))
        for m in re.finditer(r'(\w+)\.say_bubble\(' + STR, src):
            add("bubble", "dumbledore" if m.group(1) == "dumbledore" else "kid", unesc(m.group(2)))
    add("bubble", "murmur", "Ich hasse Dumbledore.")
    return lines

# Nur wenige Zeilen werden wirklich gesprochen (Wunsch: sparsam) – der Rest bleibt Text mit Gebrabbel.
SPOKEN = {"whisper", "murmur"}
SPOKEN_TEXT = {"… Ich hasse diese Wand."}

def spoken():
    return {k: v for k, v in collect().items() if v["voice"] in SPOKEN or v["text"] in SPOKEN_TEXT}

if __name__ == "__main__":
    L = spoken() if "--spoken" in sys.argv else collect()
    sys.argv = [a for a in sys.argv if a != "--spoken"]
    json.dump(L, open(sys.argv[1], "w", encoding="utf-8") if len(sys.argv) > 1 else sys.stdout, ensure_ascii=False, indent=1)
    from collections import Counter
    print(len(L), Counter(v["voice"] for v in L.values()), file=sys.stderr)
