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
    # Nur Einzelsprecher-Modelle: das Mehrsprecher-Modell (mls) verschluckt ganze Wörter.
    "filch": ("thorsten_emotional-medium", 2, -2.5, 0.95, ECHO),
    "filch!": ("thorsten_emotional-medium", 1, -2.5, 0.95, ECHO),
    "erzaehler": ("thorsten-high", None, 0, 0.92, None),
    "mcgonagall": ("eva_k-x_low", None, 0, 0.97, None),
    "dumbledore": ("thorsten-high", None, -3, 0.88, "aecho=0.7:0.6:40:0.15"),
    "hagrid": ("pavoque-low", None, -3, 0.95, "bass=g=4"),
    "snape": ("karlsson-low", None, -3, 0.85, None),
    "peeves": ("thorsten_emotional-medium", 0, 5, 1.1, None),
    "trolley": ("kerstin-low", None, 2, 1.0, "highpass=f=150,aecho=0.6:0.4:30:0.2"),
    "murmur": ("thorsten_emotional-medium", 2, -1.5, 0.9, "lowpass=f=2500,aecho=0.8:0.7:60:0.35"),
    "dobby": ("thorsten_emotional-medium", 0, 6, 1.08, "highpass=f=180"),
    "kid_a": ("pavoque-low", None, 5, 1.05, None),
    "kid_b": ("thorsten_emotional-medium", 0, 3, 1.05, None),
    "kid_c": ("karlsson-low", None, 3, 1.05, None),
    "kid_g": ("eva_k-x_low", None, 4, 1.05, None),
}
# Englische Stimmen (Piper en_GB, frei lizenziert): alan, alba (schottisch), northern_english_male, semaine, cori
VOICES.update({
    "en:filch": ("en_GB-northern_english_male-medium", None, -2.5, 0.95, ECHO),
    "en:filch!": ("en_GB-northern_english_male-medium", None, -1.5, 1.05, ECHO),
    "en:murmur": ("en_GB-northern_english_male-medium", None, -2.5, 0.9, "lowpass=f=2500,aecho=0.8:0.7:60:0.35"),
    "en:hagrid": ("en_GB-northern_english_male-medium", None, -5, 0.9, "bass=g=5"),
    "en:mcgonagall": ("en_GB-alba-medium", None, -1, 0.95, None),
    "en:dumbledore": ("en_GB-alan-medium", None, -3, 0.85, "aecho=0.7:0.6:40:0.15"),
    "en:snape": ("en_GB-semaine-medium", 2, -2, 0.85, None),
    "en:peeves": ("en_GB-semaine-medium", 1, 5, 1.05, None),
    "en:dobby": ("en_GB-alan-medium", None, 7, 1.05, "highpass=f=180"),
    "en:trolley": ("en_GB-semaine-medium", 0, 2, 0.95, "highpass=f=150,aecho=0.6:0.4:30:0.2"),
    "en:kid_a": ("en_GB-alan-medium", None, 5, 1.05, None),
    "en:kid_b": ("en_GB-northern_english_male-medium", None, 5, 1.05, None),
    "en:kid_c": ("en_GB-cori-medium", None, 3, 1.0, None),
    "en:kid_g": ("en_GB-semaine-medium", 3, 3, 1.0, None),
})
_models = {}

def model(name):
    if name not in _models:
        _models[name] = PiperVoice.load(os.path.join(VD, ("%s.onnx" if name.startswith("en_") else "de_DE-%s.onnx") % name))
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
    f = 2 ** (st / 12.0)
    # Tempo über die Synthese selbst (length_scale) statt atempo – klingt deutlich sauberer
    with wave.open(buf, "wb") as w:
        pv.synthesize_wav(text, w, SynthesisConfig(speaker_id=spk, length_scale=f / tempo))
    sr = pv.config.sample_rate
    af = "asetrate=%d*%f,aresample=44100" % (sr, f)
    if flt:
        af += "," + flt
    af += ",loudnorm=I=-18:TP=-2,aresample=32000"
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", "pipe:0", "-af", af, "-ac", "1",
                    "-c:a", "libvorbis", "-q:a", "3", out], input=buf.getvalue(), check=True)

# Optional: mehrere Aufnahmen je Zeile, die verständlichste behalten (braucht faster-whisper).
# VOICE_TAKES=6 python make_voices.py
TAKES = int(os.environ.get("VOICE_TAKES", "1"))
_asr = None

def intelligibility(path, text, lang="de"):
    global _asr
    import numpy as np, difflib
    if _asr is None:
        from faster_whisper import WhisperModel
        _asr = WhisperModel("small", device="cpu", compute_type="int8")
    raw = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", path, "-f", "s16le", "-ac", "1", "-ar", "16000", "-"], capture_output=True).stdout
    a = np.frombuffer(raw, np.int16).astype(np.float32) / 32768
    segs, _ = _asr.transcribe(a, language=lang, beam_size=1)
    norm = lambda s: re.sub(r"[^a-zäöüß ]", "", s.lower()).split()
    return difflib.SequenceMatcher(None, norm(text), norm(" ".join(x.text for x in segs))).ratio()

def render_best(voice, say, text, out):
    lang = "en" if voice.startswith("en:") else "de"
    if TAKES <= 1:
        render(voice, say, out)
        return 1.0
    best = -1.0
    for i in range(TAKES):
        tmp = out + ".take.ogg"
        render(voice, say, tmp)
        r = intelligibility(tmp, text, lang)
        if r > best:
            best = r
            os.replace(tmp, out)
        if best >= 0.99:
            break
    if os.path.exists(out + ".take.ogg"):
        os.remove(out + ".take.ogg")
    return best

def main():
    os.makedirs(OUT, exist_ok=True)
    lines = voice_lines.spoken()
    lines.update(voice_lines.spoken_en())
    keep = set()
    n = 0
    for k, ln in lines.items():
        text = clean(ln.get("say", ln["text"]))
        if ln.get("lang") == "en":
            text = text.replace("Missis", "Missus")
        if not text:
            continue
        keep.add(k + ".ogg")
        out = os.path.join(OUT, k + ".ogg")
        if os.path.exists(out):
            continue
        q = render_best(ln["voice"], text, clean(ln["text"]), out)
        n += 1
        print(n, ln["voice"], "%.2f" % q, text[:60], flush=True)
    for f in os.listdir(OUT):
        if f.endswith(".ogg") and f not in keep:
            os.remove(os.path.join(OUT, f))
            imp = os.path.join(OUT, f + ".import")
            if os.path.exists(imp):
                os.remove(imp)
    print("fertig:", n, "neu,", len(keep), "insgesamt")

if __name__ == "__main__":
    main()
