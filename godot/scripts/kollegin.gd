# Tilly Butterblum im freien Spiel nach dem Finale (2017): Sie hat seit elf Jahren die Tagschicht. Reden und Wettwischen im Hof.
class_name Kollegin
extends Node3D

const REDEN := [
	[["tillyg", "Guten Morgen, Mr. Filch! Sie haben Nachtschicht."], ["filch", "Ich weiß."], ["tillyg", "Es ist zehn Uhr früh."], ["filch", "Ich bin gern PÜNKTLICH."]],
	[["tillyg", "Elf Jahre, Mr. Filch. Bin ich eigentlich noch auf Probe?"], ["filch", "Ja."], ["tillyg", "Wie lange denn noch?"], ["filch", "Bis ich was finde."]],
	[["filch", "Du wringst links herum."], ["tillyg", "Ich bin Linkshänderin."], ["filch", "Der EIMER nicht."]],
	[["tillyg", "Ich hab heute drei Kindern gesagt, dass sie toll gewischt haben."], ["filch", "Hatten sie?"], ["tillyg", "Nein."], ["filch", "… Ist das eine FOLTERMETHODE?"], ["tillyg", "Sie kommen morgen freiwillig wieder."], ["filch", "Also ja."]],
	[["tillyg", "Mrs. Norris hat heute Nacht bei mir geschlafen."], ["filch", "…"], ["filch", "Auf den FÜSSEN?"], ["tillyg", "Auf den Füßen."], ["filch", "Gut. Dann war's nur beruflich."]],
	[["tillyg", "Der Eimer mit dem Riss ist kaputt. Ganz."], ["filch", "Rechts getragen?"], ["tillyg", "Elf Jahre lang."], ["filch", "Dann ist er an ALTERSSCHWÄCHE gestorben. Schöner Tod."]],
	[["filch", "Was ist DAS da für ein Schild?"], ["tillyg", "‚Bitte Füße abtreten. Danke!‘"], ["filch", "DANKE?!"], ["tillyg", "Seit da ‚Danke‘ steht, machen sie es."], ["filch", "Vierundvierzig Jahre. Und es war das DANKE."]],
	[["tillyg", "Warum haben Sie mich damals eigentlich genommen, Mr. Filch?"], ["filch", "Du hast dir die Füße abgetreten."], ["tillyg", "Das war alles?"], ["filch", "ZWEIMAL."]],
]
const PLATZ := Vector3(-3.6, 0, -9.0)
const GEBIET := Rect2(-12.5, -15.5, 14.0, 27.0)
const HAUFEN := 15

var g
var fr
var tilly: Npc
var laeuft := false
var redet := false            # Gespräch wird vorbereitet oder läuft
var auto := false
var teile: Array = []          # { o, p, it, weg }
var ich := 0
var sie := 0
var _it_r
var _it_w
var _ziel = null
var _wisch := 0.0
var _anz: Label
var _start := 0.0
var _putzpause := 0.0
var _sieh := 0.0

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Kollegin"

func buch() -> Dictionary:
	if not g.ruf.wege.has("tilly"):
		g.ruf.wege["tilly"] = { "rede": 0, "siege": 0, "runden": 0 }
	return g.ruf.wege["tilly"]

func _da() -> bool:
	return int(g.chapter) == 10 and g.story_done and not g.dark_level and g.castle != null

func _abraeumen() -> void:
	for it in [_it_r, _it_w]:
		if it:
			g.remove_interact(it)
	_it_r = null
	_it_w = null
	_teile_weg()
	if tilly and is_instance_valid(tilly):
		tilly.queue_free()
	tilly = null
	if _anz and is_instance_valid(_anz):
		_anz.queue_free()
	_anz = null
	laeuft = false

func spawn() -> void:
	_abraeumen()
	if not _da():
		return
	tilly = g.make_npc("h_tilly", PLATZ, 0.6, "teacher")
	tilly.set_map("Tilly Butterblum", false)
	tilly.look_range = 3.5
	tilly.wischt(true)
	var wo := func(): return tilly.global_position if tilly and is_instance_valid(tilly) else Vector3(0, -999, 0)
	_it_r = g.add_interact({ "pos": wo, "r": 2.0, "who": "filch", "extra": true, "rang": -0.2, "label": "Mit Tilly reden",
		"cond": func(): return not laeuft and not redet and not g.day_done.has("tilly_rede") and not g.ui.dialog_active, "on_done": _reden })
	_it_w = g.add_interact({ "pos": wo, "r": 2.0, "who": "filch", "extra": true, "rang": -0.1, "label": "Tilly zum Wettwischen herausfordern",
		"cond": func(): return not laeuft and not redet and g.day_done.has("tilly_rede") and int(g.day_done.get("tilly_wett", 0)) < 3 and not g.ui.dialog_active, "on_done": starten })

func _bild_da() -> void:
	if not g.ui.portraits.has("tillyg"):
		await g.make_portraits([["tillyg", "res://models/h_tilly.glb", 0.08, 0.24]])

func _reden() -> void:
	g.day_done["tilly_rede"] = 1
	redet = true
	var b := buch()
	tilly.wischt(false)
	tilly.go([], 0.0)
	tilly.face_point(g.filch.global_position)
	await _bild_da()
	var i := int(b.rede)
	b["rede"] = i + 1
	await g.say(REDEN[i % REDEN.size()])
	redet = false
	if tilly and not laeuft:
		tilly.wischt(true)
	g.ui.toast("Tilly wettet, dass sie schneller wischt als du.", 2.6)

# ---------------- Wettwischen
func _teile_weg() -> void:
	for t in teile:
		if t.it:
			g.remove_interact(t.it)
		if is_instance_valid(t.o):
			t.o.queue_free()
	teile.clear()

func _frei(p: Vector3) -> bool:
	for c in g.castle.cands(p.x, p.z, 1.0):
		if c.top > 0.12 and c.bottom < 1.5 and p.x > c.minX - 0.8 and p.x < c.maxX + 0.8 and p.z > c.minZ - 0.8 and p.z < c.maxZ + 0.8:
			return false
	for t in teile:
		if t.p.distance_to(p) < 2.0:
			return false
	return absf(g.castle.ground_at(p.x, p.z, 0.6)) < 0.15

func starten() -> void:
	if laeuft or tilly == null:
		return
	laeuft = true
	g.day_done["tilly_wett"] = int(g.day_done.get("tilly_wett", 0)) + 1
	var b := buch()
	b["runden"] = int(b.runden) + 1
	tilly.go([], 0.0)
	tilly.face_point(g.filch.global_position)
	await _bild_da()
	await g.say([["filch", "Der ganze Hof. Du links, ich überall."], ["tillyg", "Der Verlierer trägt die Eimer hoch."], ["filch", "Du trägst sie IMMER hoch."], ["tillyg", "Eben. Heute nicht."]] if int(b.runden) == 1 else [["tillyg", "Noch mal, Mr. Filch?"], ["filch", "Ich hab das letzte Mal nur ÜBERLEGT."]])
	if tilly == null or not _da():
		laeuft = false
		return
	tilly.wischt(false)
	ich = 0
	sie = 0
	var versuch := 0
	while teile.size() < HAUFEN and versuch < 900:
		versuch += 1
		var p := Vector3(randf_range(GEBIET.position.x, GEBIET.end.x), 0, randf_range(GEBIET.position.y, GEBIET.end.y))
		if not _frei(p):
			continue
		var o := HdProps.make("Dreckhaufen", p + Vector3(0, 0.01, 0), randf() * TAU, { "scale": randf_range(0.8, 1.15) })
		add_child(o)
		var t := { "o": o, "p": p, "it": null, "weg": false }
		t.it = g.add_interact({ "pos": p + Vector3.UP * 0.3, "r": 1.6, "who": "filch", "extra": true, "rang": 0.5, "hold": 0.75, "label": "Wegwischen", "on_done": func(): _weg(t, true) })
		teile.append(t)
	_anz = g.ui.lbl(30, Color(1.0, 0.95, 0.80), g.ui.font_b)
	_anz.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	g.ui.outline(_anz, 8)
	g.ui.place(_anz, Control.PRESET_CENTER_TOP, -400, 22, 400, 66)
	g.ui.full.add_child(_anz)
	_ziel = null
	_wisch = 0.0
	_start = 1.6 * g.schwer(1.6, 0.4)
	g.audio.play("pfiff", -10.0)
	_zeigen()

func _zeigen() -> void:
	if _anz and is_instance_valid(_anz):
		_anz.text = "Filch %d  :  %d Tilly     (noch %d)" % [ich, sie, teile.filter(func(t): return not t.weg).size()]

func _weg(t: Dictionary, von_mir: bool) -> void:
	if t.weg:
		return
	t.weg = true
	g.remove_interact(t.it)
	t.it = null
	if is_instance_valid(t.o):
		t.o.queue_free()
	g.audio.play("mop", -6.0 if von_mir else -14.0)
	if von_mir:
		ich += 1
	else:
		sie += 1
		if sie % 4 == 2:
			tilly.say_bubble(["Meiner!", "Zu langsam, Mr. Filch!", "Essig wirkt!", "Und weg!"].pick_random(), 1.6)
	_zeigen()
	if teile.all(func(x): return x.weg):
		_fertig()

func _fertig() -> void:
	var gewonnen := ich > sie
	laeuft = false
	_teile_weg()
	if _anz and is_instance_valid(_anz):
		_anz.queue_free()
	_anz = null
	tilly.go([], 0.0)
	tilly.wischt(false)
	tilly.face_point(g.filch.global_position)
	g.audio.play("success" if gewonnen else "fail", -8.0)
	var b := buch()
	if gewonnen:
		b["siege"] = int(b.siege) + 1
		g.add_sickel(6, "%d zu %d gegen Tilly" % [ich, sie])
		g.erfolge.gib("wettwischen")
		await g.say([["tillyg", "Puh. Gewonnen, Mr. Filch."], ["filch", "Natürlich. Vierundvierzig Jahre Vorsprung."]] if int(b.siege) % 2 == 1 else [["filch", "HA!"], ["tillyg", "Ich hab Sie gewinnen lassen."], ["filch", "Das hab ich GESEHEN. Zählt trotzdem."]])
	else:
		await g.say([["tillyg", "%d zu %d!" % [sie, ich]], ["filch", "Du hast an den Rändern geschludert."], ["tillyg", "Wo denn?"], ["filch", "… Ich finde schon noch was."]])
	if tilly and is_instance_valid(tilly):
		tilly.wischt(true)

func _abbruch(satz: String) -> void:
	laeuft = false
	_teile_weg()
	if _anz and is_instance_valid(_anz):
		_anz.queue_free()
	_anz = null
	tilly.go([], 0.0)
	tilly.wischt(true)
	g.ui.toast(satz, 2.4)

func _process(dt: float) -> void:
	if g == null:
		return
	_sieh -= dt
	if _sieh <= 0.0:                    # Tag und Nacht: abends geht sie heim
		_sieh = 1.0
		if (tilly == null) == _da():
			spawn()
	if tilly == null or not is_instance_valid(tilly) or g.state != "play" or g.ui.dialog_active:
		return
	if not laeuft:
		_alltag(dt)
		return
	if teile.is_empty():
		return
	if g.filch.global_position.distance_to(Vector3(-5, 0, -2)) > 34.0:
		_abbruch("Tilly wischt allein zu Ende. Und merkt sich das.")
		return
	_start -= dt
	if _start > 0.0:
		return
	if _ziel == null or _ziel.weg:
		_ziel = null
		_wisch = 0.0
		tilly.rig.mopping = false
		var bd := 1e9
		for t in teile:
			if t.weg:
				continue
			var d: float = t.p.distance_to(tilly.global_position)
			if t.p.distance_to(g.filch.global_position) < 1.6:
				d += 6.0
			if d < bd:
				bd = d
				_ziel = t
		if _ziel:
			var hin: Vector3 = _ziel.p - tilly.global_position
			hin.y = 0.0
			tilly.go([_ziel.p - hin.normalized() * minf(0.7, hin.length())], 3.1 * g.schwer(0.8, 1.18))
		return
	if tilly.arrived():
		if not tilly.rig.mopping:
			tilly.wischt(true)
			tilly.face_point(_ziel.p)
		_wisch += dt
		if _wisch > 1.0 * g.schwer(1.25, 0.85):
			_weg(_ziel, false)

# Außerhalb des Wettkampfs wischt sie sich gemächlich durch den Hof
func _alltag(dt: float) -> void:
	if g.filch.global_position.distance_to(tilly.global_position) < 3.0:
		_putzpause = maxf(_putzpause, 2.0)
		if not tilly.arrived():
			tilly.go([], 0.0)
	if not tilly.arrived():
		tilly.rig.mopping = false
		return
	if not tilly.rig.mopping and _putzpause > 0.0:
		tilly.wischt(true)
	_putzpause -= dt
	if _putzpause <= 0.0:
		_putzpause = randf_range(6.0, 13.0)
		for v in 12:
			var p := tilly.global_position + Vector3(randf_range(-3.5, 3.5), 0, randf_range(-3.5, 3.5))
			if GEBIET.has_point(Vector2(p.x, p.z)) and _frei(p):
				tilly.go([p], 1.1)
				break
