# Kleiner Einbruch: Kommt Filch zurück ins Büro, war etwa jedes zehnte Mal jemand drin. Nervig, aber nicht schlimm:
# zwei, drei Sachen fehlen, der Rest liegt auf dem Boden. Wer aufräumt, findet meistens ein Beweisstück.
# Flitwicks Zauberschloss hält zu 100 %, der Zauber lässt aber nach ZAUBER_TAGE Tagen nach.
class_name KleinEinbruch
extends Node

const CHANCE := 0.10
const WEG_MIN := 60.0           # so lange muss Filch weg gewesen sein
const ZAUBER_TAGE := 7
const WER := ["Zwei Slytherins", "Ein Gryffindor mit Freunden", "Jemand mit sehr kleinen Schuhen", "Ein Hufflepuff mit schlechtem Gewissen", "Drei Ravenclaws (mit Plan)", "Die Weasleys. Wer sonst"]
const SPRUCH := ["Meine TÜR! Wer war das?!", "Hier war jemand. Ich RIECHE es. Pfefferminz.", "Alles auf dem Boden. ALLES. Wie bei denen im Schlafsaal!", "Einbrecher! In MEINEM Büro! Kopfüber! An den Knöcheln!"]

var g
var fr                          # FreeRoam
var drin := true
var weg_t := 0.0
var letzter_tag := -1
var stand: Array = []           # was noch auf dem Boden liegt

func setup(game, frei) -> void:
	g = game
	fr = frei
	name = "KleinEinbruch"

static func im_buero(p: Vector3) -> bool:
	var r: Rect2 = Annex.ROOMS["buero"].r
	return p.y < Annex.Y0 + 3.0 and p.y > Annex.Y0 - 1.0 and r.has_point(Vector2(p.x, p.z))

func _process(dt: float) -> void:
	if g == null or not is_instance_valid(g.filch) or fr.annex == null:
		return
	var jetzt := im_buero(g.filch.global_position)
	if jetzt and not drin and weg_t > WEG_MIN and not g.in_cine and not g.ui.dialog_active:
		if g.day != letzter_tag and stand.is_empty() and randf() < CHANCE:
			los()
		weg_t = 0.0
	elif not jetzt:
		weg_t += dt
	drin = jetzt

func los() -> void:
	letzter_tag = g.day
	var r: Ruf = g.ruf
	var wer: String = WER.pick_random()
	if r.schloss >= 2 or (r.schloss == 1 and randf() < 0.7):
		r.einbrueche.append({ "day": g.day, "text": "%s – am Schloss gescheitert." % wer })
		g.bubble(g.filch, "Kratzer am Schloss. Ha! Pech gehabt!" if r.schloss == 1 else "Am Schloss klebt eine Augenbraue. Danke, Flitwick.", 3.0, 2.25)
		g.audio.play("clank", -14.0, 1.2)
		return
	# zwei bis drei Sachen aus dem Regal (nie alles) oder etwas Kleingeld
	var da: Array = []
	for a in g.arten:
		for k in int(g.arten[a]) - int(g.arten_dabei.get(a, 0)):
			da.append(a)
	da.shuffle()
	var fehlt := {}
	for a in da.slice(0, mini(randi_range(1, 3), da.size() / 2)):
		fehlt[a] = int(fehlt.get(a, 0)) + 1
	var text: Array = []
	for a in fehlt:
		g.nimm_art(a, fehlt[a])
		text.append("%d× %s" % [fehlt[a], Funde.ARTEN[a][0 if fehlt[a] == 1 else 1]])
	if text.is_empty() and g.sickel > 4:
		var k := randi_range(1, 4)
		g.sickel -= k
		g.ui.set_money(g.sickel)
		text.append("%d Sickel aus der Kaffeedose" % k)
	if text.is_empty():
		text.append("nichts. Nicht mal das. Beleidigend")
	r.einbrueche.append({ "day": g.day, "text": "Einbruch: %s. Weg: %s." % [wer, ", ".join(text)] })
	g.audio.play("alert", -12.0, 0.7)
	g.bubble(g.filch, SPRUCH.pick_random(), 3.2, 2.25)
	g.ui.toast("[b]Einbruch![/b] Es fehlt: %s.\n[font_size=18]Räum das Durcheinander auf – vielleicht haben sie was verloren.[/font_size]" % ", ".join(text), 4.0)
	# Durcheinander auf dem Boden
	var liegt := [["Pergamente", Vector3(-1.6, 0, -61.6), 0.6], ["Zettel_1", Vector3(1.0, 0, -62.6), 2.1], ["Eimer", Vector3(0.5, 0, -64.0), 1.2]]
	for l in liegt:
		_teil(l[0], l[1], l[2])

func _teil(was: String, p: Vector3, yaw: float) -> void:
	if not HdProps.has(was):
		return
	var n := Node3D.new()
	fr.add_child(n)
	n.global_position = p + Vector3(0, Annex.Y0, 0)
	var mi := HdProps.make(was, Vector3.ZERO, 0.0, {})
	n.add_child(mi)
	var ab: AABB = mi.mesh.get_aabb()
	if was.begins_with("Zettel"):
		mi.rotation = Vector3(-PI / 2, yaw, 0)
		mi.position.y = 0.012
	elif was == "Eimer":              # umgekippt
		mi.rotation = Vector3(PI / 2, yaw, 0)
		mi.position.y = minf(ab.size.x, ab.size.z) * 0.5
	else:
		mi.rotation.y = yaw
		mi.position.y = -ab.position.y
	stand.append(n)
	fr._add({ "pos": n.global_position, "r": 1.0, "hold": 0.8, "label": "Aufräumen", "on_done": func():
		if is_instance_valid(n):
			n.queue_free()
		stand.erase(n)
		g.audio.play("paper" if was != "Eimer" else "clank", -10.0)
		if stand.is_empty():
			_fertig() })

func _fertig() -> void:
	if randf() < 0.75:
		var a: String = ["schal", "karte", "spiegel", "riemen", "quietsch"].pick_random()
		g.add_conf(1, a)
		g.bubble(g.filch, "Aha! Verloren! Gehört jetzt mir.", 2.4, 2.25)
		g.ui.toast("Aufgeräumt. Die Einbrecher haben etwas verloren: [b]%s[/b]." % Funde.ARTEN[a][0], 2.8)
	else:
		g.bubble(g.filch, "So. Als wär nie was gewesen. ICH weiß es trotzdem.", 2.6, 2.25)
	if g.ruf.schloss < 2:
		g.ui.tip("Flitwicks Zauberschloss (Aktenschrank) hält jeden Einbrecher ab – eine Woche lang.")
