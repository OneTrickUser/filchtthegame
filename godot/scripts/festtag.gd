# Post an echten Feiertagen: Das Spiel schaut auf den Kalender des Rechners. Je Fest einmal im Jahr liegt ein Päckchen im Büro.
class_name Festtag
extends RefCounted

const ORT := Vector3(-1.5, 0, -61.6)
# Kennung: [Absender, Text, Sickel, Filch sagt dazu]
const FESTE := {
	"neujahr": ["Peeves", "PROST NEUJAHR, FILCHI! Ich hab mir vorgenommen, dieses Jahr nur noch JEDEN Tag was umzuwerfen.", 5, "Drei Knallfrösche und ein Vorsatz. Immerhin ehrlich."],
	"valentin": ["Irma Pince, Bibliothek", "Argus. Anbei ein Lesezeichen. Es bedeutet nichts. Bitte nicht knicken. (Es bedeutet doch etwas.)", 5, "… Mrs. Norris, guck weg. Ich … hab was im Auge."],
	"april": ["Fred & George Weasley", "Lieber Mr. Filch! Heute haben WIR Geburtstag, aber das Geschenk kriegen SIE.\nIhr Spielstand wurde soeben gelöscht.\n\n…\n\nApril, April. Das Päckchen explodiert auch fast gar nicht.", 11, "Ich HASSE den ersten April. Ich hasse ihn mit GENAUIGKEIT."],
	"september": ["Hogwarts-Express, Gleis 9¾", "Sehr geehrter Mr. Filch, heute um elf fährt der Zug. Mit allen. Schon wieder. Unser Beileid.", 5, "Elf Uhr. Noch sieben Stunden Ruhe. Noch sechs. Noch …"],
	"halloween": ["Sir Nicholas de Mimsy-Porpington", "Ich lade herzlich zu meiner Todestagsfeier. Es gibt Buffet. Verschimmelt. Sie werden sich wie zu Hause fühlen.", 8, "Endlich einer, der weiß, was ich gern esse. Moment."],
	"nikolaus": ["Unbekannt, aber mit Bart", "In Ihrem Stiefel war kein Platz. Da war ein Fuß drin. Deshalb dieses Päckchen.", 6, "Schokolade. Und eine Rute. Die Rute behalte ich."],
	"weihnachten": ["Albus Dumbledore", "Frohe Weihnachten, Argus! Alle schenken einander immer nur Bücher. Deshalb: Socken. Dick, warm, und eine davon für Mrs. Norris.\n(Das sind also drei.)", 15, "Socken. Er hat an die Socken gedacht. … Es zieht hier. Meine Augen tränen vom ZUG."],
	"silvester": ["Rubeus Hagrid", "Guten Rutsch, Argus! Bitte nich’ wörtlich nehmen wie letztes Jahr auf der Treppe. Anbei Felsenkekse. Vorsicht, Zähne.", 6, "Damit kann man Türen aufhalten. Praktischer Mann."],
	"freitag13": ["Sibyll Trelawney", "Ich habe Ihr Unglück im Teesatz gesehen, Argus. Es war rund, laut und trug eine Brille.", 13, "Dafür brauch ich keinen Teesatz. Das seh ich jeden Dienstag."],
}

static func heute(g) -> String:
	var zwang := OS.get_environment("FESTTAG")
	if zwang != "" and g.dev_mode != "":
		return zwang
	if g.dev_mode != "":
		return ""
	var d := Time.get_datetime_dict_from_system()
	return fuer(int(d.month), int(d.day), int(d.weekday))

static func fuer(m: int, t: int, wochentag: int) -> String:
	match [m, t]:
		[1, 1], [1, 2]: return "neujahr"
		[2, 14]: return "valentin"
		[4, 1]: return "april"
		[9, 1]: return "september"
		[10, 31]: return "halloween"
		[12, 6]: return "nikolaus"
		[12, 24], [12, 25], [12, 26]: return "weihnachten"
		[12, 31]: return "silvester"
	return "freitag13" if t == 13 and wochentag == Time.WEEKDAY_FRIDAY else ""

# von FreeRoam an jedem Spieltag gerufen
static func spawn(g, fr) -> void:
	var f := heute(g)
	if f == "" or not FESTE.has(f) or fr.annex == null:
		return
	var p: Dictionary = g._progress()
	var schon: Dictionary = p.get("feste", {})
	var jahr := int(Time.get_datetime_dict_from_system().year)
	if int(schon.get(f, 0)) == jahr:
		return
	var n := HdProps.make("Paeckchen", Vector3.ZERO, 0.5)
	g.lnode(n)
	n.global_position = ORT + Vector3(0, Annex.Y0, 0)
	fr.nodes.append(n)
	g.ui.toast("Heute ist ein besonderer Tag. Im Büro liegt ein Päckchen.", 3.5)
	fr._add({ "pos": n.global_position, "r": 1.3, "label": "Päckchen aufmachen", "on_done": func():
		var e: Array = FESTE[f]
		n.queue_free()
		var q: Dictionary = g._progress()
		var s: Dictionary = q.get("feste", {})
		s[f] = jahr
		q["feste"] = s
		g._store_progress(q)
		g.audio.play("paper")
		g.control_lock = true
		await g.ui.show_card("Eulenpost", e[0], e[1], 7.0)
		g.control_lock = false
		g.add_sickel(e[2], "Lag im Päckchen")
		g.bubble(g.filch, e[3], 4.0, 2.25) })
