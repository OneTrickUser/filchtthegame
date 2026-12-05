#!/usr/bin/env python3
"""Erzeugt deutsche Sprachausgabe für alle Sprechzeilen mit Piper (lokal, offline).
Aufruf:  PIPER_VOICES=/pfad/zu/den/onnx  <python-mit-piper-tts>  godot/tools/make_voices.py
Stimmen (Piper, frei lizenziert): de_DE-thorsten_emotional-medium, de_DE-thorsten-high, de_DE-kerstin-low, de_DE-mls-medium.
Ergebnis: godot/audio/voice/<schlüssel>.ogg (nur fehlende werden neu gemacht; veraltete werden gelöscht)."""
import hashlib, io, os, re, subprocess, sys, tempfile, wave
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import voice_lines
from piper import PiperVoice, SynthesisConfig

ROOT = voice_lines.ROOT
OUT = os.path.join(ROOT, "audio", "voice")
VD = os.environ.get("PIPER_VOICES", ".")
ECHO = "highpass=f=90,aecho=0.6:0.5:18:0.15"
# Stimme → (Modell, Sprecher, Halbtöne, Tempo, Filter)
VOICES = {
    "filch": ("thorsten_emotional-medium", 2, -2.5, 0.95, ECHO),
    "filch!": ("thorsten_emotional-medium", 1, -2.5, 0.95, ECHO),
    "erzaehler": ("thorsten-high", None, 0, 0.92, None),
    "brief": ("thorsten-high", None, -1, 0.9, None),
    "mcgonagall": ("kerstin-low", None, -0.5, 0.92, None),
    "dumbledore": ("mls-medium", 12, -3, 0.85, "aecho=0.7:0.6:40:0.2"),
    "snape": ("thorsten-high", None, -4, 0.82, None),
    "quirrell": ("mls-medium", 101, -1, 0.95, None),
    "hagrid": ("thorsten_emotional-medium", 4, -5, 0.9, None),
    "peeves": ("thorsten_emotional-medium", 0, 5, 1.15, None),
    "percy": ("mls-medium", 40, 1, 1.05, None),
    "fred": ("mls-medium", 7, 2, 1.1, None),
    "george": ("mls-medium", 7, 2.4, 1.1, None),
    "hermine": ("mls-medium", 101, 3, 1.15, None),
    "whisper": ("thorsten_emotional-medium", 7, 4, 1.1, "highpass=f=200,volume=0.8"),
    "murmur": ("thorsten_emotional-medium", 2, -1.5, 0.9, "lowpass=f=2500,aecho=0.8:0.7:60:0.35"),
    "kid0": ("mls-medium", 40, 4, 1.08, None),
    "kid1": ("mls-medium", 101, 3, 1.1, None),
    "kid2": ("mls-medium", 7, 3.5, 1.05, None),
    "teacher0": ("kerstin-low", None, -0.5, 0.95, None),
    "teacher1": ("thorsten-high", None, -2, 0.92, None),
    "adult0": ("thorsten_emotional-medium", 4, 0, 1.0, None),
    "adult1": ("kerstin-low", None, 0.5, 1.0, None),
}
_models = {}

def model(name):
    if name not in _models:
        _models[name] = PiperVoice.load(os.path.join(VD, "de_DE-%s.onnx" % name))
    return _models[name]

def clean(t):
    t = re.sub(r"\[/?\w+[^\]]*\]", "", t)           # BBCode
    t = re.sub(r"\*[^*]*\*", "", t)                 # *murmelt*
    t = t.replace("Mrs.", "Missis").replace("Mr.", "Mister").replace("…", "...").replace("–", ",").replace("„", "").replace("“", "")
    return t.strip(" .,") and t.strip()

def pick(v, text):
    h = int(hashlib.md5(text.encode()).hexdigest(), 16)
    if v in ("kid", "schueler"):
        return "kid%d" % (h % 3)
    if v in ("teacher", "adult"):
        return "%s%d" % (v, h % 2)
    if v == "filch" and "!" in text:
        return "filch!"
    return v

def render(voice, text, out):
    m, spk, st, tempo, flt = VOICES[voice]
    pv = model(m)
    buf = io.BytesIO()
    with wave.open(buf, "wb") as w:
        pv.synthesize_wav(text, w, SynthesisConfig(speaker_id=spk) if spk is not None else None)
    sr = pv.config.sample_rate
    f = 2 ** (st / 12.0)
    af = "asetrate=%d*%f,aresample=44100,atempo=%f" % (sr, f, tempo / f)
    if flt:
        af += "," + flt
    af += ",loudnorm=I=-18:TP=-2,aresample=32000"
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", "pipe:0", "-af", af, "-ac", "1",
                    "-c:a", "libvorbis", "-q:a", "3", out], input=buf.getvalue(), check=True)

def main():
    os.makedirs(OUT, exist_ok=True)
    lines = voice_lines.spoken()
    keep = set()
    n = 0
    for k, ln in lines.items():
        text = clean(ln["text"])
        if not text:
            continue
        keep.add(k + ".ogg")
        out = os.path.join(OUT, k + ".ogg")
        if os.path.exists(out):
            continue
        render(pick(ln["voice"], ln["text"]), text, out)
        n += 1
        print(n, ln["voice"], text[:60], flush=True)
    for f in os.listdir(OUT):
        if f.endswith(".ogg") and f not in keep:
            os.remove(os.path.join(OUT, f))
            imp = os.path.join(OUT, f + ".import")
            if os.path.exists(imp):
                os.remove(imp)
    print("fertig:", n, "neu,", len(keep), "insgesamt")

if __name__ == "__main__":
    main()
