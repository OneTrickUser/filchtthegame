# Alte Truhen im Schloss: jeden Tag haben drei von ihnen etwas drin (Kleingeld, Fundsachen, mal ein Trank). Eine beißt manchmal.
class_name Truhen
extends Node3D

# [Ort, Blickrichtung (Vorderseite), Name des Verstecks]
const Y0 := Annex.Y0
const ORTE := [
	[Vector3(-25.69, Y0, 5.75), PI / 2, "Kerker"], [Vector3(-25.69, Y0, -13.25), PI / 2, "Kerker"], [Vector3(14.75, Y0, 23.69), PI, "Treppenhaus"], [Vector3(37.69, Y0 + 5, 20.25), -PI / 2, "Treppenhaus"],
	[Vector3(8.31, Y0 + 10, 17.75), PI / 2, "Treppenhaus"], [Vector3(20.25, Y0 + 15, 23.69), PI, "Treppenhaus"], [Vector3(10.75, Y0, -24.69), 0.0, "Erster Stock"], [Vector3(-6.75, Y0 + 10, -11.69), 0.0, "Bibliothek"],
]
const JE_TAG := 3
const LEER := ["Leer. Bis auf eine Socke. Eine EINZELNE.", "Eine Truhe voller Luft. Alte Luft.", "Nur ein Zettel: „Ätsch.“ Peeves.", "Eine Motte. Sie wirkt enttäuscht."]
const OH := ["Na, wer sagt's denn!", "Finderlohn. Für mich. Von mir.", "Das hat hier seit 1742 keiner vermisst.", "Meins. Hausmeisterrecht."]

var g
var fr
var alle: Array = []          # { node, deckel, it, i }
var tag := -1

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Truhen"
	if fr.annex == null:
		return
	for i in ORTE.size():
		var o: Array = ORTE[i]
		var n := Node3D.new()
		add_child(n)
		n.position = o[0]
		n.rotation.y = o[1]
		var kasten := HdProps.make("Schatztruhe", Vector3.ZERO)
		n.add_child(kasten)
		var d := HdProps.make("Schatztruhe_Deckel", Vector3(0, 0.425, -0.27))
		n.add_child(d)
		Annex.fest(kasten)
		alle.append({ "node": n, "deckel": d, "it": null, "i": i, "auf": false })

func _process(_dt: float) -> void:
	if g and g.day != tag and not alle.is_empty():
		tag = g.day
		_neuer_tag()

# welche Truhen heute etwas enthalten (fest je Tag, damit Laden nichts ändert)
func heute() -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = g.day * 4421 + 17
	var l := range(ORTE.size())
	var out: Array = []
	while out.size() < JE_TAG:
		out.append(l.pop_at(rng.randi() % l.size()))
	return out

func _neuer_tag() -> void:
	for t in alle:
		_punkt(t, false)

func _punkt(t: Dictionary, zu_klappen := true) -> void:
	if t.it != null:
		g.remove_interact(t.it)
		t.it = null
	if t.auf and not zu_klappen:
		t.auf = false
		t.deckel.rotation.x = 0.0
	if g.day_done.has("truhe_%d" % t.i):
		return
	var o: Array = ORTE[t.i]
	var vor: Vector3 = (o[0] as Vector3) + Vector3(sin(o[1]), 0, cos(o[1])) * 0.85
	t.it = g.add_interact({ "pos": vor, "r": 1.0, "who": "filch", "extra": true, "hold": 0.7, "label": "Truhe öffnen", "sound": "", "on_done": func():
		t.it = null
		await _oeffnen(t) })

func _oeffnen(t: Dictionary) -> void:
	g.day_done["truhe_%d" % t.i] = 1
	t.auf = true
	g.audio.play("door", -10.0, 1.25)
	var voll: bool = t.i in heute()
	var beisst := not voll and randf() < 0.12
	var tw := create_tween()
	tw.tween_property(t.deckel, "rotation:x", -1.85, 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await tw.finished
	if beisst:
		var b := create_tween()
		for k in 3:
			b.tween_property(t.deckel, "rotation:x", -0.35, 0.09)
			b.tween_callback(func(): g.audio.play("clank", -8.0, 0.8))
			b.tween_property(t.deckel, "rotation:x", -1.1, 0.13)
		b.tween_property(t.deckel, "rotation:x", 0.0, 0.12)
		g.bubble(g.filch, "AUA! Die BEISST!", 2.2, 2.25)
		g.hurt(6.0, "") if g.has_method("hurt") else null
		await b.finished
		g.ui.toast("Eine beißende Truhe. Steht jetzt auf der Liste. Platz 438.", 2.4)
		return
	if not voll:
		g.bubble(g.filch, LEER.pick_random(), 2.6, 2.25)
		return
	var schein := OmniLight3D.new()
	schein.light_color = Color(1.0, 0.76, 0.36)
	schein.omni_range = 1.6
	schein.light_energy = 0.0
	t.node.add_child(schein)
	schein.position = Vector3(0, 0.38, 0.05)
	var s := create_tween()
	s.tween_property(schein, "light_energy", 1.3, 0.25)
	s.tween_property(schein, "light_energy", 0.0, 1.8)
	s.tween_callback(schein.queue_free)
	g.audio.play("pickup", -6.0, 1.1)
	g.bubble(g.filch, OH.pick_random(), 2.4, 2.25)
	g.ui.toast("In der Truhe: " + ", ".join(inhalt()), 3.2)

# Kleinkram, nichts Übermächtiges: immer ein paar Sickel, dazu eine Fundsache, selten ein Trank
func inhalt() -> Array:
	var out: Array = []
	var geld := randi_range(2, 6)
	g.add_sickel(geld)
	out.append("[b]%d Sickel[/b]" % geld)
	var w := randf()
	if w < 0.55:
		var a: String = Funde.ZUFALL.pick_random()
		g.add_conf(1, a)
		out.append("[b]%s[/b]" % Funde.ARTEN[a][0])
	elif w < 0.78:
		g.add_item("waldkraut", 1)
		out.append("[b]ein getrocknetes Waldkraut[/b]")
	elif w < 0.95:
		g.add_item("kuerbissaft", 1)
		out.append("[b]eine Flasche Kürbissaft[/b] (Jahrgang 1987)")
	else:
		g.add_item("muntermacher", 1)
		out.append("[b]ein Muntermacher[/b]")
	return out
