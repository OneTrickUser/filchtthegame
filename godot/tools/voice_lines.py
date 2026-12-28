#!/usr/bin/env python3
"""Sammelt alle Sprechzeilen aus scripts/*.gd und ordnet ihnen eine Stimme zu.
Schlüssel = md5("<wer>|<text>")[:16] – genauso rechnet audio.gd zur Laufzeit.
Sprechblasen (g.bubble / say_bubble) laufen unter wer = "bubble"."""
import hashlib, json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPEAKERS = {"trolley", "filch", "peeves", "percy", "fred", "george", "schueler", "erzaehler", "hagrid", "quirrell",
            "mcgonagall", "snape", "hermine", "dumbledore", "bones", "umbridge", "brief", "g_mcgonagall", "g_snape", "g_quirrell", ""}
# Konstanten-Listen mit Sprüchen → Stimme
CONSTS = {
    "SCOLD": "filch", "CAUGHT_FILCH": "filch",
    "REPLY": "kid", "PASS_FILCH": "whisper", "RUDE": "kid", "LITTER_SAY": "kid", "PASS_CAT": "whisper",
    "CLOAK_KID": "kid", "CAUGHT_KID": "kid", "SPOT_KID": "kid",
    "PASS_TEACHER": "teacher", "PASS_TEACHER_CAT": "teacher", "PASS_PARENT": "adult",
    "TAUNT_TWINS": "peeves", "BETRAY": "peeves", "DONE": "peeves",
    "SIGN_YES": "kid", "SIGN_NO": "kid", "PEEVES_HI": "peeves", "PEEVES_THX": "peeves", "PEEVES_BETRAY": "peeves",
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

# Gesprochen werden NUR direkte Zitate (Fan-Synchro-Anspielungen) + die zwei Wand-/Dumbledore-Sätze.
# (wer, Text genau wie im Skript, Stimme). wer = "bubble" für Sprechblasen, sonst die Sprecher-ID im Dialog.
QUOTES = [
    ("filch", "Die Fahrkarten, bitte!", "filch"), ("filch", "SCHWARZFAHRER!", "filch!"), ("filch", "DANN DIE FLUGKARTEN!!!", "filch!"), ("imbiss", "Was Süßes gefällig, mein Lieber?", "trolley"),
    ("filch", "EINSPRUCH!", "filch!"), ("bones", "FREISPRUCH! In allen neun Leben!", "mcgonagall"), ("umbridge", "Das war … mein MAGEN.", "trolley"),
    ("bubble", "Hagrid? Ist das nicht dieser hässliche, haarige Kerl?", "mcgonagall"),
    ("bubble", "Sie haben „fett“ vergessen.", "dumbledore"),
    ("bubble", "Ich hasse Dumbledore.", "murmur"),
    ("bubble", "… Ich hasse diese Wand.", "filch"),
    ("bubble", "Das ist dein Problem, mein Freund.", "filch"),
    ("filch", "Ich bin so auffällig unauffällig.", "filch"),
    ("filch", "Scheiß Quietscheschuhe!", "filch!"),
    ("dumbledore", "Zitronenbonbons?", "dumbledore"),
    ("dumbledore", "Ne Geleebanane … lecker.", "dumbledore"),
    ("dumbledore", "Das ist eine gute Frage – 10 Punkte für Gryffindor!", "dumbledore"),
    ("hagrid", "Der Malfoy-Junge? Der ist böse und der bleibt auch böse!", "hagrid"),
    ("trolley", "Wollt ihr Kinder WOAS ZUM NOASCHEN?!", "trolley"),
    ("bubble", "Ich kenn ein Lied, das geht jedem auf die Nerven …", "peeves"),
    ("bubble", "Wir haben Koffer, wir haben Koffer!", "kid_g"),
    ("bubble", "Schinken.", "kid_b"),
    ("bubble", "Ey HALLO, ein Schwein!", "kid_b"),
    ("bubble", "Alter, ich kann kein Englisch!", "kid_a"),
    ("bubble", "Ich hab glaub ich grade meine Zunge verschluckt … das ist nicht gut.", "kid_c"),
    ("bubble", "Ich kack Fische.", "kid_b"),
    ("bubble", "Ich hab nen Freischwimmer.", "kid_a"),
    ("bubble", "Ich hab seit drei Jahren nicht gekackt und mir geht's PRIMA.", "kid_a"),
    ("bubble", "Ron, du kannst doch gar nix! Das ist so n einfacher Satz!", "kid_g"),
    ("bubble", "Deine Mom ist n einfacher Satz!", "kid_a"),
    ("bubble", "Guten Tag Amanda!", "kid_c"),
    ("bubble", "Wer zum Teufel ist Amanda?", "kid_g"),
    ("snape", "Kutscher, fahre weiter!", "snape"),
    ("lucius", "Kutscher, fahre weiter!", "snape"),
    ("bubble", "Harry, Giiirl! Deine Augenbrauen!", "kid_g"),
    ("bubble", "Ich mag die Wand. Die ist so schön kalt und steinig.", "kid_c"),
    ("bubble", "Rosinen?!", "kid_b"),
    ("bubble", "Aber NUR NUSS!", "kid_a"),
    ("bubble", "Herzlichen Kuchen!", "kid_c"),
    ("bubble", "Hehehe … Popobums.", "kid_b"),
    ("bubble", "Existenztheorie: Ist etwas da, nur weil wir es sehen?", "kid_g"),
    ("bubble", "Ich darf über sowas nicht nachdenken, sonst platzt mein Gehirn.", "kid_a"),
    ("bubble", "In den Pestbeulen sind Maden!", "kid_c"),
    ("bubble", "Den Maden geht's doch gut.", "kid_b"),
    ("bubble", "Erstmal ne Pepsi.", "kid_a"),
    ("bubble", "Reg dich ab und bestell dir ne Cola.", "kid_g"),
    ("bubble", "ICH! Als POKALPOLIERER!", "filch!"),
    ("bubble", "ICH! Als UNSICHTBARER HAUSMEISTER!", "filch!"),
    ("bubble", "Mein Bein hab ich beim Kartoffelschälen verloren …", "filch"),
    ("filch", "Hey, die Wolke da sieht aus wie ich! Na los Hagrid, salutier!", "filch"),
    ("hagrid", "Jawohl, Sir!", "hagrid"),
    ("filch", "Gut gemacht, Soldat.", "filch"),
    ("filch", "Hi Madame.", "filch"),
    ("filch", "Wenn die alten nicht kaputt sind, werden die gefälligst weiterbenutzt! Geld wächst nicht auf Bäumen!", "filch!"),
    ("filch", "Halt die Fresse.", "filch"),
    ("george", "Wir sind nicht mehr Fred und George. Wir sind jetzt Tim und Struppi.", "kid_a"),
    ("bubble", "Los Drache, verbrenn Harry, ICH WILL FLEISCH!", "kid_b"),
    ("bubble", "Ich komm da gleich hoch und GEB DIR FLEISCH!", "kid_a"),
    ("bubble", "Guten Morgen Kinder, ich bin der Udo!", "kid_a"),
    ("bubble", "Da steht gar nicht Udo!", "kid_c"),
    ("bubble", "Da steht gar nicht Eier!", "kid_b"),
    ("bubble", "Ich hab gesagt, du sollst die Schnauze halten!", "kid_a"),
    ("hagrid", "Das hätt ich jetz' nich' sagen sollen.", "hagrid"),
    ("filch", "ICH. HAB. ALLES. GESEHEN.", "filch!"),
    ("filch", "Meine Katze. MEINE KATZE! Was habt ihr mit Mrs. Norris gemacht?!", "filch!"),
    ("dumbledore", "ARGUS.", "dumbledore"),
    ("dobby", "Master hat Dobby eine Socke gegeben! Dobby ist FREI!", "dobby"),
    ("filch", "SCHÜLER NICHT IM BETT! SCHÜLER AUF DEM KORRIDOR!", "filch!"),
    ("bubble", "STEMPELN, STEMPELN! DU SCHEISS FORMULAR, ICH STEMPEL DICH TOT!", "filch"),
]
# Aussprache-Hilfen für die Sprachsynthese (Text im Spiel bleibt gleich)
SAY = {"SCHWARZFAHRER!": "Schwarzfahrer!", "DANN DIE FLUGKARTEN!!!": "Dann die Fluhgkarten!", "EINSPRUCH!": "Einspruch!", "FREISPRUCH!": "Freispruch!", "MAGEN": "Magen", "ICH. HAB. ALLES. GESEHEN.": "Ich, hab, alles, gesehen!", "ARGUS.": "Argus!", "MEINE KATZE": "Meine Katze", "FREI!": "frei!", "SCHÜLER NICHT IM BETT! SCHÜLER AUF DEM KORRIDOR!": "Schüler, nicht im Bett! Schüler, auf dem Korridor!", "jetz' nich'": "jetz nich", "Hagrid?": "Haagried?", "WOAS ZUM NOASCHEN": "woas zum Noaschen", "HALLO": "hallo", "PRIMA": "prima", "ICH WILL FLEISCH!": "ich will Fleisch!", "GEB DIR FLEISCH!": "geb dir Fleisch!", "STEMPELN, STEMPELN! DU SCHEISS FORMULAR, ICH STEMPEL DICH TOT!": "Stempeln, stempeln! Du Scheiß Formular, ich stempel dich tot!", "Gryffindor": "Griffindor", "10": "zehn",
       "„fett“": ", fett,", "Dumbledore.": "Dumbledor.", "Geleebanane": "Gelee-Banane", "Malfoy": "Malfoi", "Tag Amanda": "Tag, Amanda", "nen Frei": "'nen Frei", "NUR NUSS": "nur Nuss", "Giiirl": "Görl", "ICH!": "Ich!", "POKALPOLIERER": "Pokalpolierer", "UNSICHTBARER HAUSMEISTER": "unsichtbarer Hausmeister", "ne Pepsi": "'ne Pepsi", "ne Cola": "'ne Cola"}

def spoken():
    all_lines = collect()
    out = {}
    for who, text, voice in QUOTES:
        k = key(who, text)
        if k not in all_lines:
            print("WARNUNG: Zitat nicht im Spiel gefunden:", who, text, file=sys.stderr)
        say = text
        for a, b in SAY.items():
            say = say.replace(a, b)
        out[k] = {"who": who, "voice": voice, "text": text, "say": say}
    return out

# Englische Fassung: dieselben Zitate, Text aus docs/englisch/en.json (Schlüssel = md5(wer|englischer Text))
def spoken_en():
    en = json.load(open(os.path.join(ROOT, "..", "docs", "englisch", "en.json"), encoding="utf-8"))
    out = {}
    for who, text, voice in QUOTES:
        t = en.get(text)
        if t is None:
            print("WARNUNG: Zitat ohne englischen Text:", text, file=sys.stderr)
            continue
        say = re.sub(r"\b[A-Z][A-Z']+\b", lambda m: m.group(0) if m.group(0) == "I'LL" else m.group(0).lower(), t)   # Großschreibung würde buchstabiert
        say = say.replace("I'LL", "I'll")
        out[key(who, t)] = {"who": who, "voice": "en:" + voice, "text": t, "say": say[:1].upper() + say[1:], "lang": "en"}
    return out

if __name__ == "__main__":
    L = spoken() if "--spoken" in sys.argv else collect()
    sys.argv = [a for a in sys.argv if a != "--spoken"]
    json.dump(L, open(sys.argv[1], "w", encoding="utf-8") if len(sys.argv) > 1 else sys.stdout, ensure_ascii=False, indent=1)
    from collections import Counter
    print(len(L), Counter(v["voice"] for v in L.values()), file=sys.stderr)
