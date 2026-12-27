# Filchs Hausordnung: Ab Jahr 2 darf er jeden Tag EINE eigene Regel an die Wand nageln. Die Schüler halten sich dran. Auf ihre Art.
class_name Hausordnung
extends Node3D

const PREIS := 2
const ORT := Vector3(-2.4, 0, -57.9)
const REGELN := [
	{ "id": "gruss", "par": "§ 1", "kurz": "Grüßpflicht", "text": "Der Hausmeister\nwird GEGRÜSST.\nMit „Sir“.", "info": "Alle Schüler grüßen. Freche Sprüche fallen heute aus." },
	{ "id": "muell", "par": "§ 38", "kurz": "Müll in den Eimer", "text": "MÜLL gehört\nin den EIMER.\nNicht in mich.", "info": "Heute wirft keiner etwas auf den Boden." },
	{ "id": "huepfen", "par": "§ 112", "kurz": "Hüpfen verboten", "text": "HÜPFEN\nist verboten.\nAuch einbeinig.", "info": "Vorher hüpfte keiner. Jetzt schon. Bußgeld: 1 Sickel je Hüpfer." },
	{ "id": "lachen", "par": "§ 206", "kurz": "Lachen verboten", "text": "LACHEN ist\nverboten. KICHERN\nzählt doppelt.", "info": "Nichts ist lustiger als ein Lachverbot. Bußgeld: 1 Sickel je Kicherer." },
	{ "id": "katze", "par": "§ 300", "kurz": "Vorfahrt für Mrs. Norris", "text": "Mrs. NORRIS\nhat VORFAHRT.\nIMMER.", "info": "Schüler bleiben stehen, wenn sie kommt. Keine Beschwerden." },
	{ "id": "ruhe", "par": "§ 437", "kurz": "Ruhe!", "text": "RUHE!", "info": "Kein Getuschel, keine Sprüche. Die Lehrer werden es lieben." },
]
const SPRUECHE := {
	"gruss": ["Guten Tag, Mr. Filch, SIR!", "Sir! Sauber heute, Sir!", "Einen wunderschönen, Sir!", "*verbeugt sich* Sir.", "Morgen, Sir. Äh … Abend, Sir. SIR!", "Tach, Sir Filch!"],
	"muell": ["Wo ist denn hier ein EIMER?", "Ich trag das schon seit heute früh mit mir rum …", "Meine Taschen sind VOLL, Mr. Filch.", "Ich hab's aufgegessen. Das Papier."],
	"huepfen": ["Ich hüpfe nicht! Ich gehe NACH OBEN!", "Das ist kein Hüpfen, das ist mein Gang!", "Hopp. Ups.", "Seit wann ist das verboten?! *hüpft*", "Ich kann nicht mehr AUFHÖREN!"],
	"lachen": ["Pff … hihi … nein. Nix.", "*beißt sich auf die Lippe*", "Ich lache nicht, ich hab SCHLUCKAUF! Hihi!", "Nicht hingucken. Nicht hinguck— PFFFT!", "Kicher doppelt, hat er geschrieben! HAHA!"],
	"katze": ["Nach Ihnen, Mrs. Norris.", "Platz da! Die KATZE!", "*macht einen Knicks*", "Links vor rechts? – Nein. KATZE vor rechts.", "Guten Tag, gnädige Frau."],
	"ruhe": ["…", "*nickt stumm*", "*flüstert* … Tschuldigung.", "Pssst!", "*zeigt pantomimisch auf den Zettel*"],
}
const BUSSGELD_MAX := 12

var g
var fr
var it
var zettel: Node3D
var regel := ""

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Hausordnung"

func offen() -> bool:
	return int(g.chapter) >= 5 and g.story_done and not g.dark_level and g.castle != null and g.crowd != null

func liste() -> Array:
	if not offen() or g.day_done.has("ho"):
		return []
	return [{ "id": "hausordnung", "title": "Eigene Hausordnung", "area": "castle", "status": "open", "pay": "kostet %d Sickel, bringt Ordnung (oder Bußgeld)" % PREIS, "spawn": Callable(),
		"desc": "Am Nagel vor dem Büro darf Filch jeden Tag EINE eigene Regel aufhängen. Bisher erlassen: %d von %d." % [erlassen(), REGELN.size()] }]

func erlassen() -> int:
	return REGELN.filter(func(r): return g.ruf.wege.has("ho_" + r.id)).size()

func spawn() -> void:
	if it != null:
		g.remove_interact(it)
		it = null
	if is_instance_valid(zettel):
		zettel.queue_free()
	regel = String(g.day_done.get("ho", "")) if offen() else ""
	if g.crowd:
		g.crowd.regel = regel
	if not offen():
		return
	_haengen(regel)
	if regel == "":
		it = g.add_interact({ "pos": ORT, "r": 1.4, "who": "filch", "label": "Eigene Regel aufhängen", "rang": 0.5, "on_done": func(): await _waehlen() })

func _process(_dt: float) -> void:
	if it == null and regel == "" and zettel == null and Engine.get_process_frames() % 40 == 30 and g.state == "play" and offen():
		spawn()

func _haengen(id: String, schlag := false) -> void:
	if is_instance_valid(zettel):
		zettel.queue_free()
	var h: Dictionary = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(0, 1.6, ORT.z), Vector3(-6, 1.6, ORT.z), 1))
	zettel = Node3D.new()
	add_child(zettel)
	zettel.global_position = Vector3((h.position.x if h else -3.2) + 0.03, 1.6, ORT.z)
	zettel.rotation.y = PI / 2
	var blatt := HdProps.make("Erlass", Vector3.ZERO, 0.0)
	zettel.add_child(blatt)
	var zeilen: Array = [["HAUSORDNUNG", 0.36, 33, Color(0.25, 0.12, 0.05)], ["(noch frei)", 0.04, 34, Color(0.45, 0.38, 0.3)]]
	if id != "":
		var r: Dictionary = REGELN.filter(func(x): return x.id == id)[0]
		zeilen = [["Hausordnung " + r.par, 0.36, 33, Color(0.35, 0.1, 0.05)], [r.text, 0.04, 44, Color(0.08, 0.06, 0.05)], ["A. Filch", -0.36, 40, Color(0.12, 0.12, 0.3)]]
	for e in zeilen:
		var l := Label3D.new()
		l.text = e[0]
		l.font = load("res://fonts/IMFellEnglish.woff" if e[1] > 0.3 else "res://fonts/Caveat-Bold.woff")
		l.font_size = e[2] * 2
		l.pixel_size = 0.00115
		l.modulate = e[3]
		l.outline_size = 0
		l.shaded = true
		l.double_sided = false
		l.position = Vector3(0 if e[1] > -0.3 else -0.12, e[1], 0.036)
		zettel.add_child(l)
	if schlag:
		zettel.scale = Vector3.ONE * 1.12
		zettel.create_tween().tween_property(zettel, "scale", Vector3.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _waehlen() -> void:
	it = null
	var opts: Array = []
	var info := "Pergament und Nagel kosten [b]%d Sickel[/b]. Gilt bis zum Abend.\n" % PREIS
	for r in REGELN:
		opts.append("%s: %s%s" % [r.par, r.kurz, "" if g.ruf.wege.has("ho_" + r.id) else "  (neu)"])
		info += "· [b]%s:[/b] %s\n" % [r.kurz, r.info]
	var c: int = await g.choose("Filchs Hausordnung", opts, info)
	if c < 0 or c >= REGELN.size():
		spawn()
		return
	if g.sickel < PREIS:
		g.audio.play("fail")
		g.ui.toast("Kein Geld für Pergament. Regeln sind teuer.", 2.0)
		spawn()
		return
	g.add_sickel(-PREIS, "Pergament und ein Nagel")
	var r: Dictionary = REGELN[c]
	g.day_done["ho"] = r.id
	g.ruf.wege["ho_" + r.id] = 1
	for i in 3:
		g.audio.play("clank", -8.0 + i * 2.0, 1.3)
		await g.wait(0.22)
	regel = r.id
	g.crowd.regel = regel
	_haengen(regel, true)
	await g.say([["filch", { "gruss": "„Sir“. Fünfundzwanzig Jahre hab ich darauf gewartet. SIR Filch.", "muell": "So. Und wenn sie's jetzt wieder fallen lassen, war's VORSATZ.", "huepfen": "Hüpfen verboten. Hüpft zwar keiner. Aber SICHER ist sicher.",
		"lachen": "Lachen verboten. Ab jetzt ist hier SCHLUSS mit lustig.", "katze": "Schau, Süße. Schwarz auf weiß. Vorfahrt. Wie eine KÖNIGIN.", "ruhe": "RUHE! … Schön. … Hört ihr das? … GENAU."}[r.id]]] + ([["norris", "Mrrrau."]] if r.id == "katze" else []))
	if r.id == "ruhe":
		g.add_ansehen(2, "Himmlische Ruhe im Korridor")
	elif r.id == "huepfen" or r.id == "lachen":
		g.ui.tip("Wer dagegen verstößt, ist fällig: hingehen und [b]Ermahnen[/b]. Je Verstoß 1 Sickel Bußgeld.", 6.0)
	if erlassen() == REGELN.size():
		g.erfolge.gib("hausordnung")

# aus der Schülermenge: ein Regelbrecher wurde ermahnt
func bussgeld() -> void:
	var n := int(g.day_done.get("ho_n", 0))
	if n >= BUSSGELD_MAX:
		g.ui.toast("Die Kasse ist voll. Heute hüpft und kichert ihr UMSONST.", 2.0)
		return
	g.day_done["ho_n"] = n + 1
	g.add_sickel(1, "Bußgeld (Hausordnung)")
