# Große Halle im freien Spiel: alle paar Tage beim Wechsel in die Nacht ein Abendessen.
#  - Dumbledore macht Ansagen (Gags + echte Hinweise: Anhörung, Überprüfung, Peeves, Tränke …)
#  - manchmal bricht eine Essensschlacht los: Filch wischt die Flecken weg, während Pudding fliegt
# Die Halle ist die Kulisse aus Kapitel 1 (GreatHall, hoch über dem Schloss) – hier mit Kollision begehbar.
class_name Halle
extends Node

const EVERY := 4                 # alle 4 Tage
const SPLATS := 8
const FIGHT_SEC := 80.0
const SPLAT_COLS := [Color(0.45, 0.28, 0.12), Color(0.35, 0.6, 0.2), Color(0.75, 0.18, 0.12), Color(0.9, 0.82, 0.55)]
const SPLAT_NAMES := ["Schokopudding", "Erbsenpüree", "Tomatensoße", "Vanillepudding"]
const NEWS := [
	"Der Verbotene Wald ist verboten. Daher der Name. Wer es trotzdem versucht, darf mit Mr. Filch nachts Kräuter sammeln.",
	"Mr. Filch bittet mich, Sie daran zu erinnern: Kauknallbonbons, Bumerangs und Zischende Wissbies sind in den Korridoren verboten. Die Liste hängt an seiner Bürotür. Sie hat 437 Punkte.",
	"Der Duellierclub für … ähm … Nichtmagier sucht neue Mitglieder. Bringen Sie einen Flummi mit.",
	"Wer im Pokalzimmer Kaugummi unter den Quidditch-Pokal klebt, wird ihn persönlich abkratzen. Mit der Zunge. Sagt Mr. Filch.",
	"Die Toilette im ersten Stock bleibt geschlossen. Die Maulende Myrte hat wieder geweint. Viel.",
	"Und nun ein paar Worte: Schwabbelspeck! Krimskrams! Quiekquiek! Danke.",
	"Bitte füttern Sie Mrs. Norris nicht. Und bitte treten Sie Mrs. Norris auch nicht. Beides wurde beobachtet.",
	"Ein Schüler hat gefragt, ob man Bertie Botts Bohnen mit Ohrenschmalz-Geschmack zurückgeben kann. Nein.",
]

var g
var fr
var hall: GreatHall
var splats: Array = []           # { node, it }
var fighting := false
var fight_t := 0.0
var _throw_cd := 0.0
var cleaned := 0
var hits := 0
var _ret_pos := Vector3.ZERO

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Halle"

func due() -> bool:
	return int(g.chapter) >= 3 and g.day >= 4 and g.day % EVERY == 0 and not g.day_done.has("halle")

func W(p: Vector3) -> Vector3:
	return GreatHall.AT + p

func _build() -> void:
	hall = GreatHall.new()
	hall.weihnacht = Jahreszeit.schmuck(g) == "weihnachten"
	hall.build_feast(g.level_root)
	hall.seat(g)
	var L := GreatHall.L
	var Wd := GreatHall.W
	# begehbar: Boden, Wände, Tische mit Bänken, Podest
	hall.add_collider(Vector3(0, -0.1, -L / 2), Vector3(Wd, 0.2, L + 2))
	hall.add_collider(Vector3(-Wd / 2 - 0.4, 3, -L / 2), Vector3(0.8, 6, L + 2))
	hall.add_collider(Vector3(Wd / 2 + 0.4, 3, -L / 2), Vector3(0.8, 6, L + 2))
	hall.add_collider(Vector3(0, 3, 1.2), Vector3(Wd + 1.6, 6, 0.8))
	hall.add_collider(Vector3(0, 3, -L - 1.2), Vector3(Wd + 1.6, 6, 0.8))
	for tx in GreatHall.TABLE_X:
		hall.add_collider(Vector3(tx, 0.4, -17.0), Vector3(2.3, 0.8, 30.0))
	hall.add_collider(Vector3(0, 0.6, -L + 2.5), Vector3(Wd - 1.0, 1.2, 5.0))
	for sx in [-1.0, 1.0]:                # Stundengläser der Häuser
		hall.add_collider(Vector3(sx * 8.25, 1.2, -37.35), Vector3(1.0, 2.4, 2.6))

func _free() -> void:
	for s in splats:
		if s.it != null:
			g.remove_interact(s.it)
		if is_instance_valid(s.node):
			s.node.queue_free()
	splats.clear()
	if hall:
		hall.free_hall()
		hall = null

func _news() -> Array:
	var r: Ruf = g.ruf
	var lines: Array = []
	var pool := NEWS.duplicate()
	pool.shuffle()
	if Zeit.HALLE.has(int(g.chapter)) and randf() < 0.75:      # Neuigkeiten des Schuljahrs
		pool.push_front((Zeit.HALLE[int(g.chapter)] as Array).pick_random())
	lines.append(["dumbledore", "Bevor wir uns dem Pudding widmen, ein paar Ankündigungen."])
	lines.append(["dumbledore", pool[0]])
	var left: int = r.hearing_day() - g.day
	if not r.verdict_done():
		if left > 0:
			lines.append(["dumbledore", "In %d Tagen tagt der Schulrat. Es geht um eine gewisse Katze. Ich bitte um … wohlwollende Gedanken." % left])
		if r.rettung >= Ruf.RESCUE_GOAL:
			lines.append(["mcgonagall", "(leise) Hören Sie, der Stapel Briefe für die Katze ist inzwischen höher als Hagrid."])
	if g.ruf.wege.get("boss_active", false):
		lines.append(["dumbledore", "Peeves hat ein Katzenhalsband gestohlen. Wer es findet, gebe es bitte Mr. Filch. Bevor er … weint."])
	elif int(g.items.get("trank_schulrat", 0)) >= 2:
		lines.append(["snape", "(murmelt) Aus meinem Vorrat fehlen schon wieder Zutaten. Ich werde es herausfinden."])
	elif r.schueler < 20.0:
		lines.append(["dumbledore", "Und bitte hören Sie auf, Mr. Filchs Tür mit Stinkbomben zu bewerfen. Er hat nur eine."])
	else:
		lines.append(["dumbledore", "Ach, und: Mr. Filch hat diese Woche %d Sachen konfisziert. Applaus!" % maxi(3, g.stored_conf())])
	lines.append(["dumbledore", "Und nun: Haut rein!"])
	if Zeit.trauer(int(g.chapter)):
		return [["mcgonagall", "Professor Dumbledore hat an dieser Stelle immer etwas Unsinniges gesagt. Ich habe es geübt."],
			["mcgonagall", "Schwachkopf. Schwabbelspeck. Krimskrams. Quiek."], ["filch", "… Das Letzte hat gestimmt."], ["mcgonagall", "Danke, Argus. Guten Appetit."]]
	if int(g.chapter) == 10:             # neunzehn Jahre später
		for z in lines:
			if z[0] == "dumbledore":
				z[0] = "mcgonagall"
		lines = lines.filter(func(z): return z[0] != "snape")
	return lines

func evening() -> void:
	g.day_done["halle"] = 1
	_ret_pos = g.filch.global_position
	g.control_lock = true
	await g.ui.fade(1.0, 0.6)
	_build()
	await g.ui.show_card("Große Halle", "Abendessen", "Der Hausmeister steht an der Wand. Wie immer. Mit Mopp.", 2.4)
	var fp := W(Vector3(8.2, 0.05, -36.0))
	g.place_actor(g.filch, fp, PI)
	g.place_actor(g.cat, fp + Vector3(-0.6, 0, 0.6), PI)
	g.filch.set_lantern_mode(2)
	g.cine_begin()
	var p0 := W(Vector3(0, 3.2, -4.0))
	var l0 := W(Vector3(0, 1.6, -L()))
	g.cine_shot(p0, l0, 55.0)
	g.ui.fade(0.0, 0.6)
	await g.cine_move(p0, l0, W(Vector3(0, 2.4, -30.0)), W(Vector3(0, 2.2, -44.0)), 4.0, 55.0, 45.0)
	var dd: Npc = hall.dumbledore
	if dd and dd.rig:
		var up: Tween = dd.create_tween()
		up.tween_property(dd.rig, "sit", 0.0, 0.7).set_trans(Tween.TRANS_SINE)
	g.cine_shot(W(Vector3(1.6, 2.4, -33.0)), W(Vector3(0, 2.2, -42.0)), 45.0)
	g.cine_end()
	g.control_lock = true
	await g.say(_news())
	if dd and dd.rig:
		var dn: Tween = dd.create_tween()
		dn.tween_property(dd.rig, "sit", 1.0, 0.7)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	if randf() < 0.6 or g.ruf.schueler < 30.0:
		await _food_fight()
	else:
		await g.say([["filch", "Kein Pudding an der Decke. Keine Erbsen in der Rüstung. Ein guter Abend."], ["norris", "Mrrrau."]])
	await _leave()

func L() -> float:
	return GreatHall.L

func _food_fight() -> void:
	var zw := Zeit.ist("fred", int(g.chapter))
	await g.say([
		["fred" if zw else "schueler", ("Hey George …" if zw else "Du …") + " der Pudding da. Der sieht aus, als wollte er fliegen."],
		["george" if zw else "schueler", "Wer sind wir, ihm das zu verbieten?"],
		["filch", "NEIN. Wagt es nicht. WAGT ES NICHT—"],
	])
	g.audio.play("whoosh", -2.0, 0.8)
	g.cam_shake = 0.4
	g.ui.show_card("", "ESSENSSCHLACHT!", "", 1.2)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var lanes := [0.0, -4.0, 4.0, 8.1, -8.1]
	for i in SPLATS:
		var x: float = lanes[i % lanes.size()]
		var z := rng.randf_range(-6.0, -34.0)
		_add_splat(Vector3(x + rng.randf_range(-0.3, 0.3), 0.0, z), i % SPLAT_COLS.size())
	cleaned = 0
	hits = 0
	fight_t = FIGHT_SEC
	_throw_cd = 2.0
	fighting = true
	g.control_lock = false
	g.ui.tip("Alle [b]%d Flecken[/b] wegwischen, bevor der Pudding trocknet! Fliegendem Essen ausweichen." % SPLATS, 4.0)
	while fighting and fight_t > 0.0 and cleaned < SPLATS:
		g.ui.set_objective("Essensschlacht! Flecken: [b]%d/%d[/b] · noch %d s" % [cleaned, SPLATS, int(ceil(fight_t))])
		await g.get_tree().process_frame
	fighting = false
	g.ui.set_objective("")
	g.control_lock = true
	if cleaned >= SPLATS:
		g.audio.play("success")
		await g.say([["mcgonagall", "Bemerkenswert, Argus. Die Halle glänzt. %s – Nachsitzen. Bei Mr. Filch." % ("Weasleys" if Zeit.ist("fred", int(g.chapter)) else "Und Sie da hinten")], ["filch", "Mit Vergnügen, Professor. MIT VERGNÜGEN."]])
		g.add_sickel(SPLATS, "Halle geputzt")
		g.add_ansehen(4.0, "Die Große Halle blitzt wieder")
		g.ruf.add_rescue(3, "Essensschlacht aufgewischt – McGonagall ist beeindruckt")
	else:
		await g.say([["filch", "Der Pudding … ist … angetrocknet. Das krieg ich nie wieder ab."], ["norris", "Mrau."]])
		g.add_sickel(cleaned, "Wenigstens ein bisschen geputzt")
		g.add_ansehen(-2.0, "Die Halle klebt noch")
	if hits >= 4:
		g.ruf.add("schueler", 2.0, "„Hast du Filch gesehen? Voller Pudding!“")

func _brei(c: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = HdProps.material("Klecks").duplicate()
	m.albedo_color = c.darkened(0.2)
	return m

func _add_splat(lp: Vector3, ci: int) -> void:
	var mi := HdProps.make("Klecks", Vector3.ZERO, randf() * TAU)
	mi.material_override = _brei(SPLAT_COLS[ci])
	mi.scale = Vector3(randf_range(0.8, 1.3), 1.0, randf_range(0.7, 1.2))
	hall.root.add_child(mi)
	mi.position = lp + Vector3(0, 0.005, 0)
	var s := { "node": mi, "it": null }
	s.it = g.add_interact({ "pos": W(lp), "r": 1.3, "hold": 1.1, "label": "%s aufwischen" % SPLAT_NAMES[ci], "who": "filch", "extra": true,
		"on_done": func():
			s.it = null
			if is_instance_valid(mi):
				mi.queue_free()
			cleaned += 1
			g.audio.play("pickup", -8.0, 0.9) })
	splats.append(s)

func _process(dt: float) -> void:
	if not fighting or g.state != "play" or hall == null:
		return
	fight_t -= dt
	_throw_cd -= dt
	if _throw_cd <= 0.0 and not hall.npcs.is_empty():
		_throw_cd = randf_range(1.6, 3.0)
		_throw(hall.npcs.pick_random())

func _throw(from: Npc) -> void:
	if not is_instance_valid(from):
		return
	var a: Vector3 = from.global_position + Vector3(0, 1.0, 0)
	var target: Vector3 = g.filch.global_position + Vector3(0, 1.2, 0) + g.filch.velocity * 0.6
	var ball := HdProps.make("Papierknaeuel", Vector3.ZERO, randf() * TAU, { "scale": 1.3 })
	ball.material_override = _brei(SPLAT_COLS.pick_random())
	hall.root.add_child(ball)
	ball.global_position = a
	var dur := clampf(a.distance_to(target) / 11.0, 0.35, 1.2)
	var tw := ball.create_tween()
	tw.tween_method(func(k: float):
		if is_instance_valid(ball):
			ball.global_position = a.lerp(target, k) + Vector3(0, sin(k * PI) * 1.4, 0), 0.0, 1.0, dur)
	await tw.finished
	if not is_instance_valid(ball):
		return
	ball.queue_free()
	if fighting and ball.global_position.distance_to(g.filch.global_position + Vector3(0, 1.2, 0)) < 0.8:
		hits += 1
		g.stamina = maxf(0.0, g.stamina - 0.08)
		g.audio.play("whoosh", -6.0, 1.4)
		g.cam_shake = 0.25
		g.bubble(g.filch, ["PFUI!", "Pudding! In meinem OHR!", "Ich sehe nichts! Ich sehe NICHTS!", "Das gibt NACHSITZEN! Für ALLE!", "Ihr kleinen Mistkröten!"].pick_random(), 1.6, 2.25)

func _leave() -> void:
	await g.ui.fade(1.0, 0.6)
	_free()
	g.place_actor(g.filch, _ret_pos, PI / 2)
	g.place_actor(g.cat, _ret_pos + Vector3(0.6, 0, 0.4), PI / 2)
	g.filch.set_lantern_mode(0)
	if fr.annex:
		fr.annex._update_zone()
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	await g.get_tree().process_frame
	await g.ui.fade(0.0, 0.6)
	g.control_lock = false
