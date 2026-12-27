# Lastenaufzug im Treppenhaus (nur für Personal): vier Türen übereinander an der Nordwand. Spart die Treppen.
class_name Lastenaufzug
extends Node3D

const Y0 := Annex.Y0
const X := 36.3
const HALT := [[0.0, "Erdgeschoss", "Kerker, Korridor, Küche"], [5.0, "1. Absatz", "Bibliothek, Besenkammer"], [15.0, "Nordgalerie", "Schlafsaal, Westtreppe"], [25.0, "Turmgalerie", "Adler, Osttreppe zur fetten Dame"]]

var g
var an: Annex
var faehrt := false

static func neu(game, f) -> Lastenaufzug:
	var l := Lastenaufzug.new()
	l.g = game
	l.an = f.annex
	l.name = "Lastenaufzug"
	return l

func _ready() -> void:
	if an == null:
		return
	for i in HALT.size():
		var y: float = HALT[i][0]
		an.door_mesh(Vector3(X, y, 23.94), PI, 1.3, 2.3, "treppen")
		an.sign_text("Nur für Personal", Vector3(X, y + 2.85, 23.86), PI, 22)
		var i_ := i
		g.add_interact({ "pos": Vector3(X, Y0 + y, 23.0), "r": 1.35, "who": "filch", "extra": true, "immer": true, "label": "Lastenaufzug",
			"cond": func(): return not faehrt and not g.ui.dialog_active and g.active == g.filch, "on_done": func(): await _fahren(i_) })

func _fahren(von: int) -> void:
	faehrt = true
	var ziele: Array = []
	for i in HALT.size():
		if i != von:
			ziele.append(i)
	var c: int = await g.choose("Lastenaufzug", ziele.map(func(i): return "%s  ·  %s" % [HALT[i][1], HALT[i][2]]) + ["Doch lieber laufen"], "Höchstlast: ein Hausmeister, eine Katze, ein Eimer.")
	if c >= 0 and c < ziele.size():
		var nach: int = ziele[c]
		g.control_lock = true
		g.audio.play("clank", -8.0, 0.8)
		await g.ui.fade(1.0, 0.25)
		for k in 3:                                # es rumpelt
			g.audio.play("clank", -15.0, 0.55 + 0.08 * k)
			await g.wait(0.28)
		await an.travel(Vector3(X, Y0 + float(HALT[nach][0]), 22.7), PI)
		if randf() < 0.3:
			g.bubble(g.filch, ["Muss ich mal ölen.", "Eines Tages bleibt der stecken. Aber nicht heute.", "Die Schüler dürfen LAUFEN."].pick_random(), 2.4, 2.25)
	faehrt = false
