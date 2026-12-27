# „Aushang des Tages“: Jeden Tag steht eine andere Bonusgeschichte mit einer Zielpunktzahl am Brett. Wer sie schafft, bekommt
# einen Stempel ins Dienstheft. Verpasste Tage kosten nichts, die Stempel werden einfach gezählt.
class_name Tagesheft
extends RefCounted

const RANG := [[0, "Aushilfe"], [3, "Hilfskraft"], [7, "Fachkraft"], [14, "Vorarbeiter"], [21, "Oberhausmeister"], [30, "Legende mit Mopp"]]
const SPRUCH := ["Pünktlich. Geht doch.", "Das kommt in die Akte. In die GUTE.", "Weitermachen.", "So was nennt man Dienstauffassung.", "Mrs. Norris hat genickt. Ich hab’s gesehen."]

static func tag() -> String:
	var k := OS.get_environment("KALENDER")
	var t := Time.get_datetime_dict_from_system()
	return "%04d-%02d-%02d" % [t.year, t.month, t.day] if k == "" else "%04d-%s" % [t.year, k]

# { key, name, ziel }
static func heute(g) -> Dictionary:
	var wahl: Array = g.BONUS.filter(func(e): return String(e[4]).ends_with("von 100"))
	var d := tag()
	var nr := int(Time.get_unix_time_from_datetime_string(d + "T12:00:00") / 86400.0)
	# feste Reihenfolge, die sich alle n Tage neu mischt: keine Wiederholung innerhalb einer Runde
	var rng := RandomNumberGenerator.new()
	rng.seed = nr / wahl.size() * 7919 + 1973
	var reihe := range(wahl.size())
	for i in range(reihe.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var x: int = reihe[i]
		reihe[i] = reihe[j]
		reihe[j] = x
	var e: Array = wahl[reihe[nr % wahl.size()]]
	if d.ends_with("12-31"):
		e = wahl.filter(func(b): return b[3] == "silvester")[0]
	elif d.ends_with("12-24"):
		e = wahl.filter(func(b): return b[3] == "allein")[0]
	return { "key": e[3], "name": e[1], "ziel": [50, 60, 70, 75][(nr * 13) % 4], "tag": d }

static func stempel(p: Dictionary) -> Array:
	return p.get("tagesheft", [])

static func rang(n: int) -> String:
	var r := ""
	for e in RANG:
		if n >= e[0]:
			r = e[1]
	return r

static func erledigt(g) -> bool:
	return tag() in stempel(g._progress())

static func zeile(g) -> String:
	var h := heute(g)
	var n := stempel(g._progress()).size()
	if erledigt(g):
		return "Aushang des Tages: [b]%s[/b], erledigt!   ·   Dienstheft: [b]%d[/b] Stempel, Rang: [b]%s[/b]" % [h.name, n, rang(n)]
	return "Aushang des Tages: [b]%s[/b], mindestens [b]%d[/b] Punkte   ·   Dienstheft: [b]%d[/b] Stempel, Rang: [b]%s[/b]" % [h.name, h.ziel, n, rang(n)]

# Ergebnis einer Bonusgeschichte: passt es zum Aushang?
static func melden(g, key: String, punkte: int) -> bool:
	var h := heute(g)
	var p: Dictionary = g._progress()
	var st: Array = stempel(p)
	if h.key != key or punkte < int(h.ziel) or h.tag in st:
		return false
	st.append(h.tag)
	p["tagesheft"] = st
	g._store_progress(p)
	var n := st.size()
	if g.dev_mode != "":
		print("DEV: Stempel für %s, %d Punkte" % [key, punkte])
	g.audio.play("stempel", -4.0)
	var neu := rang(n) != rang(n - 1)
	g.ui.toast("Aushang des Tages geschafft! Stempel Nr. %d ins Dienstheft.%s  „%s“" % [n, ("  Neuer Rang: %s!" % rang(n)) if neu else "", SPRUCH[n % SPRUCH.size()]], 6.0)
	g.erfolge.gib("heft1", true)
	if n >= 7:
		g.erfolge.gib("heft7", true)
	if n >= 30:
		g.erfolge.gib("heft30", true)
	return true
