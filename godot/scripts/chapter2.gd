# Kapitel 2 – Halloween: Brief vom Schulrat (Mrs. Norris soll weg), Hagrids Kürbisse, Nachtpatrouille
# beim Festessen (Schleicher, Tarnumhänge), Troll-Alarm, Schleichen im Kerker, bewegliche Treppe,
# Aufräumen im Mädchenklo, Bericht im Büro.
class_name Chapter2
extends RefCounted

const Y0 := Annex.Y0
const STEPS := ["Brief vom Schulrat", "Hagrids Kürbisse", "Nachtpatrouille", "Troll-Alarm", "Im Kerker", "Die Treppe", "Mädchenklo", "Bericht"]
var g
var castle: Castle
var annex: Annex
var c1: Chapter1          # Helfer (Flecken, Stinkbomben-Wurf)
var patrol: Patrol
var troll: Troll
var quirrell: Npc
var troll_left := false

func _init(game) -> void:
	g = game

func run(start := 0) -> void:
	castle = g.castle
	c1 = Chapter1.new(g)
	# Die Rüstung aus Kapitel 1 liegt immer noch so da, wie sie zusammengekracht ist
	c1.castle = castle
	c1.armor = castle.make_armor()
	g.lnode(c1.armor)
	c1.armor.global_position = castle.spots.brokenArmor + Vector3(0, 0.15, 0)
	c1.armor.rotation.y = PI / 2
	castle._shadows(c1.armor)
	castle.add_box_collider({ "minX": -3.8, "maxX": -2.8, "minZ": -42.5, "maxZ": -41.5, "top": 2.2, "bottom": 0.0 })
	c1.collapse_armor(false)
	annex = Annex.new()
	g.lnode(annex)
	annex.build(g)
	annex.fill_shelf(g.conf)
	_make_doors()
	var tun := Tunnels.new()
	g.lnode(tun)
	tun.setup(g, true)
	patrol = Patrol.new()
	g.lnode(patrol)
	patrol.setup(g)
	if start >= 4:
		troll_left = start >= 5
	Funde.kapitel(g, 2)
	var steps := [step_office, step_pumpkins, step_patrol, step_alarm, step_kerker, step_stairs, step_bathroom, step_outro]
	for i in range(start, steps.size()):
		g.write_save(2, i)
		await steps[i].call(i == start)
		g.ui.set_objective("")    # zwischen Aufgaben: nichts anzeigen

# ---------------- Türen ----------------
func _make_doors() -> void:
	annex.castle_door_meshes()
	annex.make_doors(func(): return kerker_open, func(): return troll_left)

var kerker_open := false

func fresh_place(p: Vector3, yaw: float) -> void:
	g.place_actor(g.filch, p, yaw)
	g.place_actor(g.cat, p + Vector3(0.8, 0, -0.8), yaw)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	g.ui.fade(0.0, 0.8)
	g.ui.show_hud(true)

func _day() -> void:
	g._set_sky("dusk")
	g.dark_level = false
	g.audio.birds = true
	if g.crowd == null:
		g.crowd = Crowd.new()
		g.level_root.add_child(g.crowd)
		g.crowd.setup(g, Crowd.castle_defs())

func _night() -> void:
	g._set_sky("night")
	g.dark_level = true
	g.audio.birds = false
	if g.crowd:
		for n in g.crowd.npcs:
			if is_instance_valid(n.npc):
				n.npc.queue_free()
		for gr in g.crowd.groups:
			if gr.it != null:
				g.remove_interact(gr.it)
		for n in g.crowd.npcs:
			if n.it != null:
				g.remove_interact(n.it)
		g.crowd.queue_free()
		g.crowd = null

func npc(file: String, p: Vector3, yaw: float, kind := "adult") -> Npc:
	var n: Npc = g.make_npc(file, p, yaw, kind)
	n.look_target = g.filch
	return n

# ---------------------------------------------------------------- 0: Büro
func step_office(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	_day()
	g.control_lock = true
	_kuerbishof()
	annex.sperre = "Erst der Brief. Grünes Siegel heißt: Ärger. Und Ärger wird sofort gelesen."
	ui.show_hud(false)
	await ui.fade(1.0, 0.01)
	g.place_actor(g.filch, Vector3(0.6, Y0, -62.2), PI)
	g.place_actor(g.cat, Vector3(1.4, Y0, -61.0), PI * 0.8)
	g.set_camera_behind(g.filch)
	g.cam_pitch = -0.25
	g.update_camera(1.0)
	ui.set_objective("")
	await ui.show_card("Jahr 1", "Halloween", "Ende Oktober. Im Schloss riecht es nach Kürbis.\nIm Büro des Hausmeisters riecht es nach Ärger.", 3.8)
	ui.fade(0.0, 1.2)
	ui.show_hud(true)
	await g.say([
		["filch", "Halloween. Der einzige Abend im Jahr, an dem die Bälger noch mehr Unsinn machen als sonst."],
		["norris", "Miau."],
		["filch", "Und was liegt da auf meinem Schreibtisch? Grünes Siegel … Das ist vom Schulrat."],
	])
	ui.set_objective("Lies den [b]Brief[/b] auf deinem Schreibtisch.")
	var mk = g.add_marker(Vector3(-0.4, Y0 + 0.85, -63.8), 1.2)
	var got := { "v": false }
	g.add_interact({ "pos": Vector3(-0.4, Y0, -63.2), "r": 1.4, "label": "Brief lesen", "on_done": func(): got.v = true })
	g.skip_fn = func(): got.v = true
	await g.wait_until(func(): return got.v)
	g.skip_fn = Callable()
	g.remove_marker(mk)
	annex.sperre = ""
	g.audio.play("paper")
	await g.say([
		["brief", "„Sehr geehrter Mr. Filch, dem Schulrat liegt eine Beschwerde über Ihre Katze vor.“"],
		["brief", "„Das Tier hat den Umhang meines Sohnes Draco zerkratzt und verfolgt Schüler auf Schritt und Tritt, als wäre es ein Aufseher.“"],
		["brief", "„Der Schulrat wird zum Ende des Schuljahres über den Verbleib des Tieres entscheiden. Hochachtungsvoll, Lucius Malfoy.“"],
		["filch", "Über ihren … VERBLEIB?!"],
		["norris", "Mrrr?"],
		["filch", "Nur über meine Leiche, Malfoy. Nur über meine dürre, alte Leiche."],
		["filch", "Keine Angst, meine Süße. Bis zum Sommer finden wir einen Weg, den Schulrat umzustimmen. Irgendeinen."],
	])
	ui.toast("[b]Neues Ziel:[/b] Mrs. Norris retten – der Schulrat muss umgestimmt werden.", 4.0)
	await g.wait(1.0)
	await g.say([
		["filch", "Aber erst die Arbeit. Hagrid wartet im Hof mit seinen Riesenkürbissen. Für das Festessen."],
	])
	ui.tip("In deinem Büro liegen alle Sachen, die du [b]konfisziert[/b] hast. Durch die [b]Tür[/b] (E) geht es zurück in den Korridor.", 8.0)
	ui.set_objective("Geh hinaus in den [b]Schlosshof[/b] zu Hagrid.")
	g.skip_fn = func(): g.place_actor(g.filch, Vector3(0, 0, -16), 0.0)
	await g.wait_until(func(): return g.filch.global_position.y > -5.0 and g.filch.global_position.z > -21.0)
	g.skip_fn = Callable()

# ---------------------------------------------------------------- 1: Kürbisse
const PILE := Vector3(7.5, 0, 3.0)
const PUMPKIN_SPOTS := [Vector3(-2.6, 0, -19.6), Vector3(2.6, 0, -19.6), Vector3(-2.6, 0, -17.0), Vector3(2.6, 0, -17.0)]
var pumpkins: Array = []

func make_pumpkin() -> Node3D:
	var n := Node3D.new()
	var face: StandardMaterial3D = HdProps.material("Kuerbisglut").duplicate()      # leuchtet abends
	face.albedo_color = Color(0.09, 0.04, 0.01)
	face.emission_enabled = false
	n.set_meta("face", face)
	n.add_child(HdProps.make("Kuerbislaterne", Vector3.ZERO, 0.0, { "mat": { "Kuerbisglut": face } }))
	return n

func light_pumpkin(n: Node3D) -> void:
	var face: StandardMaterial3D = n.get_meta("face")
	face.emission_enabled = true
	face.emission_energy_multiplier = 2.6
	face.albedo_color = Color(0.5, 0.2, 0.02)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.6, 0.2)
	l.light_energy = 1.2
	l.omni_range = 3.5
	l.position = Vector3(0, 0.35, 0.5)
	n.add_child(l)

# Hagrid und sein Kürbishaufen stehen schon im Hof, bevor Filch aus dem Büro kommt
var _hagrid: Npc
var _kuerbisberg: Node3D
func _kuerbishof() -> void:
	if is_instance_valid(_hagrid) and is_instance_valid(_kuerbisberg):
		return
	_hagrid = npc("g_hagrid", PILE + Vector3(-1.2, 0, 1.4), PI)
	_hagrid.rig.idle_type = "hips"
	_kuerbisberg = Node3D.new()
	g.lnode(_kuerbisberg)
	_kuerbisberg.global_position = PILE
	for i in 5:
		var p := make_pumpkin()
		_kuerbisberg.add_child(p)
		p.position = Vector3((i % 3) * 0.55 - 0.55, 0.0 if i < 3 else 0.42, (i / 3) * 0.3 - 0.15)
		p.rotation.y = i * 1.3
		p.scale = Vector3.ONE * (1.1 if i < 3 else 0.95)

func step_pumpkins(fresh: bool) -> void:
	var ui: GameUI = g.ui
	_day()
	if fresh:
		fresh_place(Vector3(0, 0, -16), 0.0)
	_kuerbishof()
	var hagrid: Npc = _hagrid
	var pile: Node3D = _kuerbisberg
	var mk = g.add_marker(PILE, 2.0)
	ui.set_objective("Geh zu [b]Hagrid[/b] und seinen Kürbissen.")
	g.skip_fn = func(): g.place_actor(g.filch, PILE + Vector3(-2.0, 0, -1.0), 0.0)
	await g.wait_until(func(): return g.filch.global_position.distance_to(PILE) < 4.0)
	g.skip_fn = Callable()
	g.remove_marker(mk)
	await g.say([
		["hagrid", "'n Abend, Argus! Na, was sagste? Prachtkerle, oder? Hab sie mit 'nem kleinen … ähm … Wachstumsdünger gegossen."],
		["filch", "Wachstumsdünger. Natürlich. Und wer schleppt die Dinger rein?"],
		["hagrid", "Ich würd ja selber, aber ich muss noch die Fledermäuse für die Halle holen. Vier Stück an den Korridor-Eingang, ja?"],
		["filch", "Vier Kürbisse. Mein Rücken dankt es dir, Hagrid."],
	])
	hagrid.go([Vector3(-6, 0, -3), Vector3(0, 0, -28), Vector3(0, 0, -45)], 1.9)
	ui.tip("Am Haufen [b]E[/b]: Kürbis nehmen. Am Ziel [b]E[/b]: abstellen. Mit Last bist du langsamer – und springen geht nicht.", 9.0)
	var st := { "placed": 0, "peeves_done": false }
	var slots := []
	for i in 4:
		slots.append(null)
	var upd := func(): ui.set_objective("Stell die Kürbisse am Korridor-Eingang ab [b](%d/4)[/b]" % st.placed)
	upd.call()
	var take_it := { "it": null }
	var place_its: Array = []
	var markers: Array = []
	for i in 4:
		markers.append(null)
	# Der Haufen ist endlich: es wird wirklich der oberste Kürbis weggenommen
	var take := func():
		take_it.it = null
		var p: Node3D
		if pile.get_child_count() > 0:
			p = pile.get_child(pile.get_child_count() - 1)
			pile.remove_child(p)
			p.scale = Vector3.ONE
			p.rotation = Vector3.ZERO
		else:
			p = make_pumpkin()
		g.lnode(p)
		g.filch.carry(p, Vector3(0, 0.62, 0.6))
		g.audio.play("pickup", -6.0)
	var refresh := func():
		for i in 4:
			var want: bool = slots[i] == null and g.filch.carried != null
			if want and markers[i] == null:
				markers[i] = g.add_marker(PUMPKIN_SPOTS[i], 1.4)
			elif not want and markers[i] != null:
				g.remove_marker(markers[i])
				markers[i] = null
	for i in 4:
		var put := func():
			var p: Node3D = g.filch.drop_carried()
			if p == null:
				return
			g.lnode(p)
			p.global_position = PUMPKIN_SPOTS[i]
			p.rotation.y = randf() * 0.5 - 0.25 - signf(PUMPKIN_SPOTS[i].x) * 0.25
			slots[i] = p
			st.placed += 1
			upd.call()
			g.audio.play("clank", -10.0, 1.4)
		place_its.append(put)
	g.skip_fn = func():
		for i in 4:
			if slots[i] == null:
				var p := make_pumpkin()
				g.lnode(p)
				p.global_position = PUMPKIN_SPOTS[i]
				slots[i] = p
		st.placed = 4
		st.peeves_done = true
	var put_its: Array = [null, null, null, null]
	while st.placed < 4:
		if take_it.it == null and g.filch.carried == null:
			take_it.it = g.add_interact({ "pos": PILE, "r": 2.0, "label": "Kürbis nehmen", "cond": func(): return g.filch.carried == null and pile.get_child_count() > 0, "on_done": take })
		for i in 4:
			if slots[i] == null and (put_its[i] == null or not g.interactables.has(put_its[i])):
				put_its[i] = g.add_interact({ "pos": PUMPKIN_SPOTS[i], "r": 1.5, "label": "Kürbis abstellen", "cond": func(): return g.filch.carried != null, "on_done": place_its[i] })
		refresh.call()
		# Peeves zerplatzt den zweiten Kürbis
		if st.placed == 2 and not st.peeves_done:
			st.peeves_done = true
			await _peeves_smash(slots, st, upd)
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	for it in put_its:
		if it != null:
			g.remove_interact(it)
	if take_it.it != null:
		g.remove_interact(take_it.it)
	for m in markers:
		if m != null:
			g.remove_marker(m)
	pumpkins = slots.duplicate()
	g.audio.play("success")
	await g.say([["filch", "Vier Kürbisse. Gerade. Sauber. Wehe, einer fasst sie an."]])
	g.add_ansehen(4, "Kürbisse aufgestellt")
	if is_instance_valid(hagrid):
		hagrid.queue_free()
	pile.queue_free()

# Schale bricht in Stücke, Fruchtfleisch und Kerne spritzen, alles rollt aus. Gibt die liegenden Teile zurück.
func _kuerbis_platzt(boden: Vector3) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var teile: Array = []
	var mitte := boden + Vector3(0, 0.25, 0)
	for i in 27:
		var n: Node3D
		var hoehe := 0.02
		if i < 9:
			n = HdProps.make("Kuerbis_Stueck_%d" % i, Vector3.ZERO)
			hoehe = 0.09
		else:
			var mi := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.5; sm.height = 1.0; sm.radial_segments = 10; sm.rings = 6
			mi.mesh = sm
			mi.material_override = HdProps.material("Kuerbisfleisch")
			mi.scale = Vector3(rng.randf_range(0.05, 0.13), rng.randf_range(0.03, 0.06), rng.randf_range(0.05, 0.13)) if i < 17 else Vector3(0.022, 0.01, 0.034)
			n = mi
		g.lnode(n)
		teile.append(n)
		var a := TAU * i / 9.0 + rng.randf_range(-0.35, 0.35)
		var weit := rng.randf_range(0.35, 1.05) if i < 9 else rng.randf_range(0.2, 1.5)
		var von := mitte + Vector3(cos(a) * 0.2, rng.randf_range(-0.1, 0.15), sin(a) * 0.2)
		var nach := boden + Vector3(cos(a) * weit, hoehe, sin(a) * weit)
		var hoch := rng.randf_range(0.25, 0.8)
		var masse := n.scale
		var liegt := Basis.from_euler(Vector3(rng.randf_range(-0.3, 0.3) + (PI if i % 3 == 0 and i < 9 else 0.0), rng.randf() * TAU, rng.randf_range(-0.3, 0.3)))
		var achse := Vector3(sin(a), 0, -cos(a))
		var dreh := rng.randf_range(3.0, 8.0)
		var flug := func(k: float):
			var s := 1.0 - pow(1.0 - k, 1.7)
			var huepf := absf(sin(minf(k * 1.55, 1.0) * PI)) * hoch if k < 0.645 else absf(sin((k - 0.645) / 0.355 * PI)) * hoch * 0.18
			n.global_position = von.lerp(nach, s) + Vector3.UP * huepf
			n.basis = Basis(achse, -dreh * (1.0 - s)) * liegt * Basis.from_scale(masse)
		flug.call(0.0)
		var tw := n.create_tween()
		tw.tween_method(flug, 0.0, 1.0, rng.randf_range(0.7, 1.05))
	return teile

func _peeves_smash(slots: Array, st: Dictionary, upd: Callable) -> void:
	var idx := -1
	for i in 4:
		if slots[i] != null:
			idx = i
	if idx < 0:
		return
	var target: Node3D = slots[idx]
	var pv := Peeves.new()
	g.lnode(pv)
	pv.scale = Vector3.ONE * 1.3
	pv.global_position = target.global_position + Vector3(6, 7, 6)
	pv.look_at_target = g.filch
	g.audio.play("cackle")
	# Peeves saust über den Kürbis, reißt ihn hoch, hält ihn kurz über den Boden – und lässt los
	var boden: Vector3 = target.global_position
	await g.tween_pos(pv, boden + Vector3(0, 1.15, 0.45), 1.1)
	var hoch : Tween = g.create_tween().set_parallel(true)
	hoch.tween_property(target, "global_position", boden + Vector3(0, 2.6, 0), 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	hoch.tween_property(target, "rotation", target.rotation + Vector3(0.25, 0.9, -0.2), 0.9)
	hoch.tween_property(pv, "global_position", boden + Vector3(0, 3.3, 0.45), 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await hoch.finished
	g.bubble(pv, "FANG!", 1.0, 1.6)
	await g.wait(0.45)
	var fall : Tween = g.create_tween().set_parallel(true)
	fall.tween_property(target, "global_position", boden + Vector3(0, 0.02, 0), 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_property(target, "rotation:x", target.rotation.x + 0.5, 0.6)
	await fall.finished
	g.audio.play("splat", 2.0, 0.75)
	g.cam_shake = 0.3
	target.queue_free()
	var matsch := _kuerbis_platzt(boden)
	slots[idx] = null
	st.placed -= 1
	upd.call()
	var stain := c1.make_stain(PUMPKIN_SPOTS[idx], 1)
	stain.modulate = Color(1.0, 0.6, 0.2)
	await g.say([
		["peeves", "KÜRBISMUS! Ups, der ist mir runtergefallen. Aus Versehen. Mit Absicht."],
		["filch", "PEEVES! Den räumst du — … er ist weg. Natürlich ist er weg."],
	])
	var leave := func():
		await g.tween_pos(pv, Vector3(20, 25, 20), 2.0)
		if is_instance_valid(pv):
			pv.queue_free()
	leave.call()
	# erst wischen, dann neuen Kürbis holen
	var wiped := { "v": false }
	var prog := func(p: float):
		stain.scale = Vector3.ONE * (1.0 - p * 0.75)
		for i in matsch.size():          # die Brocken verschwinden nacheinander im Eimer
			if is_instance_valid(matsch[i]) and p > float(i + 1) / (matsch.size() + 1):
				matsch[i].queue_free()
	var done := func():
		stain.queue_free()
		for m in matsch:
			if is_instance_valid(m):
				m.queue_free()
		wiped.v = true
	var mk = g.add_marker(PUMPKIN_SPOTS[idx], 1.4)
	g.ui.set_objective("Wisch den [b]Kürbismatsch[/b] weg (E halten).")
	if g.filch.carried != null:
		var p: Node3D = g.filch.drop_carried()
		g.lnode(p)
		p.global_position = g.filch.global_position + g.filch.forward() * 0.8
		var back := p
		var grab := func():
			if g.filch.carried == null and is_instance_valid(back):
				g.filch.carry(back, Vector3(0, 0.62, 0.6))
		g.add_interact({ "pos": p.global_position, "r": 1.4, "label": "Kürbis wieder aufheben", "on_done": grab, "extra": true })
	g.add_interact({ "pos": PUMPKIN_SPOTS[idx], "r": 1.4, "hold": 1.6, "label": "Wischen", "on_progress": prog, "on_done": done })
	await g.wait_until(func(): return wiped.v or st.placed >= 4)
	g.remove_marker(mk)
	upd.call()

# ---------------------------------------------------------------- 2: Nachtpatrouille beim Festessen
func step_patrol(fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.8)
	_night()
	if fresh or pumpkins.is_empty():
		pumpkins = []
		for i in 4:
			var p := make_pumpkin()
			g.lnode(p)
			p.global_position = PUMPKIN_SPOTS[i]
			p.rotation.y = -signf(PUMPKIN_SPOTS[i].x) * 0.25
			pumpkins.append(p)
	for p in pumpkins:
		if is_instance_valid(p):
			light_pumpkin(p)
	g.place_actor(g.filch, Vector3(0, 0, -14), 0.0)
	g.place_actor(g.cat, Vector3(1, 0, -15), 0.0)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	ui.show_hud(false)
	await ui.show_card("Am Abend", "Das Halloween-Festessen", "Die Schüler sitzen in der Großen Halle. Fast alle.", 3.0)
	ui.fade(0.0, 1.0)
	ui.show_hud(true)
	g.control_lock = false
	await g.say([
		["filch", "Festessen. Das heißt: Die Gänge sind leer. Und wer jetzt draußen herumschleicht, hat etwas vor."],
		["filch", "Laterne an, Augen auf. Heute Nacht entkommt mir keiner."],
	])
	ui.tip("Schüler schleichen sich vom Festessen weg. Pirsch dich an und drück [b]E[/b]. Mit [b]Laterne aus (L)[/b] und [b]Schleichen (C)[/b] sehen sie dich später.", 10.0)
	patrol.active = true
	patrol.max_active = 3
	patrol.spawn_cd = 1.0
	var goal := 3
	var told_cloak := { "v": false }
	g.skip_fn = func(): patrol.caught = maxi(patrol.caught, goal)
	var last := -1
	while patrol.caught < goal:
		if patrol.caught != last:
			last = patrol.caught
			ui.set_objective("Erwische Schüler, die nachts herumschleichen [b](%d/%d)[/b]\n[font_size=16]Entwischt: %d[/font_size]" % [patrol.caught, goal, patrol.escaped])
			if patrol.caught == 1:
				patrol.force_cloak = 1
		if not told_cloak.v:
			for s in patrol.list:
				if s.cloak and s.npc.global_position.distance_to(g.filch.global_position) < 14.0:
					told_cloak.v = true
					await g.say([
						["filch", "Fußspuren … aber da ist niemand. Ein TARNUMHANG! Diese Gören werden immer dreister."],
						["norris", "Mrrrau."],
					])
					ui.tip("Unsichtbare Schleicher: Folge den [b]Fußspuren[/b], schau auf die [b]Karte (M)[/b] – oder wechsle zu [b]Mrs. Norris (Q)[/b], sie sieht sie.", 11.0)
					break
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	g.audio.play("success")
	await g.say([["filch", "Drei auf einen Streich. Das Nachsitzen wird ein Fest. Ein besseres als da drin."]])
	g.add_ansehen(5, "Nachtpatrouille")

# ---------------------------------------------------------------- 3: Troll-Alarm
func step_alarm(fresh: bool) -> void:
	var ui: GameUI = g.ui
	if fresh:
		_night()
	patrol.active = false
	g.control_lock = true
	await ui.fade(1.0, 0.5)
	patrol.clear()
	g.place_actor(g.filch, Vector3(0.5, 0, -36), PI)
	g.place_actor(g.cat, Vector3(1.4, 0, -35), PI)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	quirrell = npc("g_quirrell", Vector3(-3.0, 0, -50), 0.0)
	quirrell.look_target = null
	g.cine_begin()
	g.cine_shot(Vector3(2.6, 1.8, -39.5), Vector3(-1.0, 1.2, -46.0))
	ui.fade(0.0, 0.5)
	g.audio.play("v_default0", -2.0, 1.4)
	quirrell.go([Vector3(-0.5, 0, -45), Vector3(0.2, 0, -38.0)], 4.0)
	g.bubble(quirrell, "TROLL! TROLL!", 1.6)
	await g.cine_move(Vector3(2.6, 1.8, -39.5), Vector3(-1.0, 1.2, -46.0), Vector3(2.0, 1.7, -35.0), Vector3(0.2, 1.4, -38.5), 2.0)
	await g.wait_until(func(): return quirrell.arrived() or g.cine_skip)
	g.cine_end()
	quirrell.face_point(g.filch.global_position)
	await g.say([
		["quirrell", "T-T-TROLL! Im K-K-Kerker! … D-dachte, Sie sollten es wissen."],
	])
	# Quirrell fällt in Ohnmacht
	quirrell.manual = true
	quirrell.auto_anim = false
	var tw := quirrell.create_tween()
	tw.tween_property(quirrell.model, "rotation:x", -PI / 2.0, 0.6).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	g.audio.play("clank", -6.0, 0.6)
	await g.wait(0.8)
	await g.say([
		["filch", "Ein Troll. Im Kerker. In MEINEM Kerker. Wo meine guten Ketten hängen!"],
		["erzaehler", "Dumbledores Stimme hallt magisch verstärkt durch das ganze Schloss: „Vertrauensschüler! Bringt eure Häuser sofort in die Schlafsäle!“"],
		["filch", "Und die Ausreißer, die noch draußen herumlungern? Die sammelt natürlich der Hausmeister ein."],
	])
	# verängstigte Schüler in die Schlafsäle schicken: drei im Hof/Korridor, drei im Treppenhaus
	var spots := [Vector3(-12, 0, -16), Vector3(12, 0, 17), Vector3(-1.5, 0, -27),
		Vector3(20.0, Y0, 12.0), Vector3(34.3, Y0 + 5.0, 0.0), Vector3(24.0, Y0 + 7.5, 4.6)]
	var NK := spots.size()
	var st := { "n": 0 }
	var upd := func(): ui.set_objective("Schick die herumirrenden Schüler in die [b]Schlafsäle[/b] [b](%d/%d)[/b]\n[font_size=16]Drei im Hof und Korridor, drei im Treppenhaus[/font_size]" % [mini(st.n, NK), NK])
	upd.call()
	var kids: Array = []
	for i in NK:
		var sp: Vector3 = spots[i]
		sp.y = castle.ground_at(sp.x, sp.z, sp.y + 1.5)
		var k := npc("s%d" % ((i * 2 + 1) % 8), sp, randf() * TAU, "student")
		k.rig.idle_type = "look"
		var mk = g.add_marker(func(): return k.global_position if is_instance_valid(k) else Vector3(0, -100, 0))
		var send := func():
			g.remove_marker(mk)
			st.n += 1
			upd.call()
			g.bubble(g.filch, ["Ab in den Schlafsaal! Sofort!", "Troll-Alarm! Lauf, du Wurm!", "Rein mit dir, aber zackig!",
				"Runter von meiner Treppe! Schlafsaal!", "Was stehst du hier rum? Troll! LAUF!", "Von der Insel runter und ab ins Bett!"][i], 2.0)
			await g.wait(0.6)
			if is_instance_valid(k):
				g.bubble(k, ["Ja, Mr. Filch!", "Ein TROLL?!", "Mama!", "Die Treppe hat sich gedreht!", "Bin schon weg!", "Ich komm hier nicht runter!"][i], 1.6)
				if k.global_position.y < -20.0:
					# im Treppenhaus: zur nächsten Tür laufen und hindurchgehen
					var exits := { 3: [Vector3(9.0, Y0, 15.0)],
						4: [Vector3(34.3, Y0 + 5.0, 14.5), Vector3(37.4, Y0 + 5.0, 16.0)],
						5: [Vector3(26.3, Y0 + 7.5, 4.0), Vector3(32.9, Y0 + 5.0, 8.4), Vector3(34.3, Y0 + 5.0, 12.0),
							Vector3(34.3, Y0 + 5.0, 14.5), Vector3(37.4, Y0 + 5.0, 16.0)] }
					if i == 5:
						# erst losrennen, wenn die Drehtreppe an der Insel anliegt
						var r1: Dictionary = annex.ramps[0]
						await g.wait_until(func(): return not is_instance_valid(k) or (r1.i == 0 and not r1.turning and r1.t < r1.period - 2.6))
					if is_instance_valid(k):
						k.go(exits[i], 3.4)
						await g.wait_until(func(): return not is_instance_valid(k) or k.arrived())
						if is_instance_valid(k):
							g.audio.play("whoosh", -16.0, 0.7)
							k.visible = false
							k.queue_free()
				else:
					var path: Array = castle.find_path(k.global_position, Vector3(0, 0, -50), 0.28)
					k.go(path if not path.is_empty() else [Vector3(0, 0, -50)], 3.6)
		g.add_interact({ "pos": func(): return k.global_position if is_instance_valid(k) else Vector3(0, -100, 0), "r": 1.9, "label": "In den Schlafsaal schicken", "on_done": send })
		kids.append(k)
	ui.tip("Die Schüler sind auf der [b]Karte (M)[/b] und mit Markierungen zu sehen. Ins [b]Treppenhaus[/b] kommst du über die Tür im Korridor.", 7.0)
	g.skip_fn = func(): st.n = NK
	await g.wait_until(func(): return st.n >= NK)
	g.skip_fn = Callable()
	await g.wait(1.5)
	for k in kids:
		if is_instance_valid(k):
			k.queue_free()
	g.interactables = g.interactables.filter(func(it): return not (it.label is String and it.label == "In den Schlafsaal schicken"))
	await g.say([
		["filch", "So. Alle weg. Und jetzt sehe ich nach, was dieses Vieh mit meinen Ketten anstellt."],
		["norris", "Miau?"],
		["filch", "Ja, ich weiß, dass Trolle gefährlich sind. Deswegen gehen wir ja auch LEISE."],
	])
	kerker_open = true
	ui.set_objective("Geh zur [b]Kerkertreppe[/b] im Korridor.")
	var mk2 = g.add_marker(Vector3(-3.3, 0, -50), 2.4)
	g.skip_fn = func(): g.place_actor(g.filch, Vector3(-21.0, Y0, 22.4), PI)
	await g.wait_until(func(): return annex.zone == "kerker")
	g.skip_fn = Callable()
	g.remove_marker(mk2)
	if is_instance_valid(quirrell):
		quirrell.queue_free()

# ---------------------------------------------------------------- 4: Kerker
const KAMMER := Rect2(-26.0, -11.8, 2.9, 5.1)    # Filchs Kettenkammer (hinterste Zelle links, ganz am Südende)
func _spawn_troll() -> void:
	troll = Troll.new()
	g.lnode(troll)
	troll.setup(g)
	troll.global_position = Vector3(-21.0, Y0, -9.0)
	troll.face(0.0)
	troll.go_route([Vector3(-21.0, Y0, 17.5), Vector3(-21.0, Y0, -7.5)])

func step_kerker(fresh: bool) -> void:
	var ui: GameUI = g.ui
	kerker_open = true
	if fresh:
		_night()
		fresh_place(Vector3(-21.0, Y0, 22.4), PI)
	_spawn_troll()
	await g.wait(0.6)
	g.audio.play("clank", -2.0, 0.45)
	g.cam_shake = 0.3
	await g.say([
		["filch", "Da ist er. Groß, grau und … meine Güte, der stinkt ja schlimmer als Peeves' Stinkbomben."],
		["filch", "Meine Kettenkammer ist ganz hinten links, am anderen Ende. Ich muss nachsehen, ob er da drin war. Ganz leise …"],
	])
	ui.tip("Bleib aus dem [b]roten Sichtfeld[/b] des Trolls. Versteck dich in den [b]Zellen[/b] und bleib dort [b]geduckt (C)[/b]: Stehst du aufrecht, hört er dich schnaufen. Mit [b]Laterne aus (L)[/b] sieht er dich schlechter.", 11.0)
	ui.set_objective("Schleich dich zu deiner [b]Kettenkammer[/b], ohne dass der Troll dich sieht.")
	var mk = g.add_marker(Vector3(-24.6, Y0, -9.25), 1.6)
	troll.watching = true
	var st := { "caught": false, "done": false }
	troll.spotted.connect(func(): st.caught = true)
	g.skip_fn = func(): st.done = true
	while not st.done:
		var p: Vector3 = g.filch.global_position
		if KAMMER.has_point(Vector2(p.x, p.z)) and p.y < -20.0:
			st.done = true
		if st.caught:
			st.caught = false
			troll.stop_watch()
			g.control_lock = true
			g.audio.play("alert", 0.0, 0.5)
			g.cam_shake = 0.6
			g.bubble(troll, "HRRROOAAAR!", 1.6, 4.8)
			# der Troll stürmt heran und trifft – Filch fliegt um und bleibt liegen
			var knock := func():
				var away: Vector3 = g.filch.global_position - troll.global_position
				away.y = 0.0
				g.filch.frozen = true
				g.audio.play("splat", 0.0, 0.6)
				g.bubble(g.filch, "UAAH!", 1.0)
				var ktw: Tween = g.filch.create_tween().set_parallel(true)
				ktw.tween_property(g.filch, "global_position", g.filch.global_position + away.normalized() * 2.2, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				ktw.tween_property(g.filch.model, "rotation:x", -PI / 2.0, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			await troll.swing(g.filch.global_position, 14.0, knock)
			await g.wait(0.9)
			await ui.fade(1.0, 0.5)
			g.filch.model.rotation.x = 0.0
			g.filch.frozen = false
			g.place_actor(g.filch, Vector3(-21.0, Y0, 22.4), PI)
			g.place_actor(g.cat, Vector3(-20.2, Y0, 22.9), PI)
			g.set_camera_behind(g.filch)
			troll.global_position = Vector3(-21.0, Y0, -9.0)
			troll.leg = 0
			ui.toast("BUMM. Der Troll hat dich erwischt! Filch rappelt sich am Kerkereingang wieder auf. Nochmal – leiser.", 3.5)
			ui.fade(0.0, 0.5)
			g.control_lock = false
			g.add_ansehen(-1)
			troll.watching = true
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	g.remove_marker(mk)
	troll.stop_watch()
	g.audio.play("success", -4.0)
	await g.say([
		["filch", "Meine Ketten! Unversehrt. Gut geölt. Gott sei Dank."],
		["filch", "Moment. Was macht der da …?"],
	])
	# Zwischensequenz (kurz): der Troll wittert etwas, stapft zur Tür am Südende und bricht hindurch
	g.cine_begin()
	g.cine_shot(Vector3(-20.2, Y0 + 4.1, -1.5), Vector3(-21.0, Y0 + 1.3, -13.6))
	troll.manual = true
	troll.sniff = 1.0
	troll.speed = 2.4
	troll.global_position = Vector3(-21.0, Y0, -7.6)
	troll.face(PI)
	await g.cine_wait(0.5)
	if not g.cine_skip:
		await troll.walk_to(Vector3(-21.0, Y0, -12.2))
		await troll.swing(Vector3(-21.0, Y0, -14.5))
	break_kerker_door(true)
	await g.cine_wait(0.9)
	if not g.cine_skip:
		troll.create_tween().tween_property(troll, "duck", 1.0, 0.7).set_trans(Tween.TRANS_SINE)
		await g.cine_wait(0.45)
		await troll.walk_to(Vector3(-21.0, Y0, -17.6))
	troll.visible = false
	g.cine_end()
	troll_left = true
	await g.say([
		["filch", "Er bricht durch MEINE Tür! Ins Treppenhaus! Der will nach oben – zu den Schülern!"],
		["filch", "Hinterher, meine Süße. Irgendwer muss ja aufschreiben, was er alles kaputt macht."],
	])
	troll.queue_free()

# Kerkertür zertrümmert: Blatt fliegt nach draußen, Splitter und ein schief hängendes Brett bleiben
var _door_broken := false
func break_kerker_door(animate: bool) -> void:
	if _door_broken:
		return
	_door_broken = true
	var door: Node3D = annex.kerker_exit_door
	var leaf: Node3D = door.get_meta("leaf")
	annex.kerker_durchbruch(animate)
	if animate:
		g.audio.play("clank", 2.0, 0.4)
		g.audio.play("clank", 0.0, 0.7)
		g.cam_shake = 0.9
		var tw := leaf.create_tween().set_parallel(true)
		tw.tween_property(leaf, "rotation:x", -PI / 2.0, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(leaf, "position:z", leaf.position.z - 1.2, 0.3)
		tw.chain().tween_callback(func(): leaf.visible = false)
	else:
		leaf.visible = false
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for k in 14:
		var sp := HdProps.make("Splitter_A" if k % 2 else "Splitter_B", Vector3.ZERO)
		sp.scale = Vector3(rng.randf_range(0.8, 1.6), rng.randf_range(0.8, 1.4), rng.randf_range(0.7, 1.2))
		g.lnode(sp)
		var to := Vector3(-21.0 + rng.randf_range(-1.6, 1.6), Y0 + 0.02, -13.4 + rng.randf_range(0.0, 2.6))
		sp.rotation.y = rng.randf() * TAU
		if animate:
			sp.global_position = Vector3(-21.0 + rng.randf_range(-0.6, 0.6), Y0 + rng.randf_range(0.8, 2.2), -13.8)
			var t2 := sp.create_tween()
			t2.tween_property(sp, "global_position", to, rng.randf_range(0.35, 0.6)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		else:
			sp.global_position = to
	# auf der Treppenhaus-Seite: Tür weg, Splitter auf dem Boden
	(annex.treppen_kerker_door.get_meta("leaf") as Node3D).visible = false
	for k in 8:
		var sp2 := HdProps.make("Splitter_A" if k % 2 else "Splitter_B", Vector3.ZERO)
		sp2.scale = Vector3(rng.randf_range(0.8, 1.6), 1.0, rng.randf_range(0.7, 1.3))
		g.lnode(sp2)
		sp2.global_position = Vector3(11.5 + rng.randf_range(-1.5, 1.5), Y0 - Annex.PIT_D + 0.02, -9.4 + rng.randf_range(0.0, 2.2))
		sp2.rotation.y = rng.randf() * TAU

# ---------------------------------------------------------------- 5: Treppenhaus
func _troll_tracks() -> void:
	var mat := Prints.material(Prints.troll(), Color(0.3, 0.42, 0.16, 0.8))
	var pts: Array = []    # [x, z, Laufrichtung, y-Schätzung]
	var z := -8.6
	while z < -2.4:
		pts.append([11.5, z, 0.0, -Annex.PIT_D + 0.2])
		z += 1.3
	for p in [[13.2, -1.2], [15.4, -3.6], [17.6, -6.0]]:
		pts.append([p[0], p[1], 2.4, 0.0])
	var x := 19.5
	while x < 33.0:
		pts.append([x, -8.75, PI / 2, 5.0 * (x - 18.5) / 14.0])
		x += 1.6
	for zz in [-6.5, -4.5, -2.5, -0.5, 1.5, 3.5, 5.5, 7.5]:
		pts.append([34.4, zz, 0.0, 5.0])
	pts.append([24.8, 4.0, -PI / 2, 7.5])
	pts.append([23.2, 4.0, -PI / 2, 7.5])
	for e in [[12.4, 8.2], [11.0, 7.0], [9.8, 6.2]]:
		pts.append([e[0], e[1], -2.2, 10.0])
	# Spuren auf den Drehtreppen fahren mit (R1 Ostabsatz → Südinsel, R2 Südinsel → Westgalerie)
	for ri in 2:
		var r: Dictionary = annex.ramps[ri]
		var nn := 7 if ri == 0 else 9
		for k in nn:
			var f := (k + 0.6) / (nn + 0.2)
			var pm2 := PlaneMesh.new()
			pm2.size = Vector2(0.62, 0.72)
			var m2 := MeshInstance3D.new()
			m2.mesh = pm2
			m2.material_override = mat
			m2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			r.body.add_child(m2)
			var ab := Vector3(0, 0.02, 0.32 if k % 2 == 0 else -0.32)
			m2.position = annex.ramp_local(r, f) + ab
			r.marken.append([m2, f, ab])
			m2.rotation.y = (-PI / 2 if ri == 0 else PI / 2) + randf_range(-0.2, 0.2)
			m2.scale.x = 1.0 if k % 2 == 0 else -1.0
	var i := 0
	for e in pts:
		var dir: float = e[2]
		var gy: float = castle.ground_at(e[0], e[1], Y0 + e[3] + 1.0)
		var m := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2(0.62, 0.72)
		m.mesh = pm
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.lnode(m)
		var side := Vector3(cos(dir), 0, -sin(dir)) * (0.32 if i % 2 == 0 else -0.32)
		m.global_position = Vector3(e[0], gy + 0.02, e[1]) + side
		m.rotation.y = dir + randf_range(-0.2, 0.2)
		m.scale.x = 1.0 if i % 2 == 0 else -1.0
		i += 1

func step_stairs(fresh: bool) -> void:
	var ui: GameUI = g.ui
	troll_left = true
	if fresh:
		_night()
		break_kerker_door(false)
		fresh_place(Vector3(-21.0, Y0, -11.5), PI)
	_troll_tracks()
	ui.set_objective("Folge dem Troll durch das [b]Treppenhaus[/b] hinauf in den [b]1. Stock[/b] (Westgalerie).")
	var mk = g.add_marker(Vector3(-21.0, Y0, -13.3), 2.4)
	g.skip_fn = func(): g.place_actor(g.filch, Vector3(11.5, Y0 - Annex.PIT_D, -8.6), 0.0)
	await g.wait_until(func(): return annex.zone == "treppen")
	g.remove_marker(mk)
	await g.say([
		["filch", "Trollspuren. Die Treppe hoch. Und dann über die … natürlich."],
		["filch", "Die Drehtreppen. Die machen, was sie wollen. Wie alles in diesem Schloss."],
	])
	ui.tip("Die [b]Treppen schwenken[/b] zwischen den Absätzen hin und her – auch wenn du drauf stehst. Liegt eine gerade woanders an, warte oder nimm einen anderen Weg. Während sie schwenkt, sperrt eine [b]Kette[/b] das Ende.", 12.0)
	var mk2 = g.add_marker(Vector3(9.6, Y0 + 10.0, 6.0), 2.4)
	g.skip_fn = func(): g.place_actor(g.filch, Vector3(9.2, Y0, -18.0), PI / 2)
	await g.wait_until(func(): return annex.zone == "stock1")
	g.skip_fn = Callable()
	g.remove_marker(mk2)

# ---------------------------------------------------------------- 6: Mädchenklo
func step_bathroom(fresh: bool) -> void:
	var ui: GameUI = g.ui
	if fresh:
		_night()
	# Filch steht etwas abseits der Tür – gleich gehen alle anderen hier hinaus
	fresh_place(Vector3(11.2, Y0, -15.6), PI / 2)
	# Was der Troll hinterlassen hat
	const KAPUTT := [1, 2]          # nur zwei Becken hat es erwischt, dafür auch zwei Kabinen
	for i in KAPUTT:
		annex.break_sink(i, true)
	annex.kabine_bruch(1)
	annex.kabine_bruch(2)
	annex.set_bath_door(true)
	troll = Troll.new()
	g.lnode(troll)
	troll.setup(g)
	troll.global_position = Vector3(27.6, Y0, -18.0)
	troll.face(PI / 2)
	troll.knock_out()
	var mc := npc("g_mcgonagall", Vector3(18.4, Y0, -17.2), -PI / 2)
	var sn := npc("g_snape", Vector3(19.4, Y0, -20.4), -2.0)
	var qu := npc("g_quirrell", Vector3(22.0, Y0, -22.4), -1.0)
	var trio: Array = [npc("g_harry", Vector3(13.4, Y0, -16.6), PI / 2, "student"), npc("g_ron", Vector3(13.4, Y0, -17.8), PI / 2, "student"),
		npc("g_hermine", Vector3(13.6, Y0, -19.0), PI / 2, "student")]
	for k in trio:
		k.look_target = mc
	g.audio.play("clank", 0.0, 0.5)
	g.cam_shake = 0.6
	await g.wait(0.4)
	g.audio.play("clank", -2.0, 0.35)
	await g.say([
		["erzaehler", "Ein gewaltiges Krachen. Dann Stille."],
		["mcgonagall", "Mr. Filch. Gut, dass Sie da sind. Der Troll ist … erledigt."],
		["filch", "Erledigt. Und wer erledigt DAS hier? Die Waschbecken! Die Kabinen! Die Tür! Dieser … GERUCH!"],
		["snape", "Ich würde mich beeilen, Argus. Trollrotz trocknet schnell. Und dann hält er ewig."],
		["quirrell", "Ich g-g-glaube, ich m-muss mich setzen …"],
		["hermine", "Es war meine Schuld, Professor. Ich wollte ihn mir aus der Nähe ansehen …"],
		["mcgonagall", "Fünf Punkte Abzug für Gryffindor. Und jetzt ab in die Schlafsäle. Alle drei."],
		["filch", "(Drei Erstklässler. Gegen einen Bergtroll. Und ICH darf putzen.)"],
	])
	# alle gehen nacheinander durch die Tür zum Treppenhaus hinaus (Tür schwingt auf, danach wieder zu)
	var leavers: Array = trio + [mc, sn, qu]
	for n in leavers:
		n.look_target = null
	var leave := func():
		var door: Node3D = annex.stock1_exit
		var tw := door.create_tween()
		tw.tween_method(func(k: float): annex.swing_door(door, k), 0.0, 1.0, 0.6)
		for i in leavers.size():
			var n: Npc = leavers[i]
			if is_instance_valid(n):
				var lane := -18.0 + (0.25 if i % 2 == 0 else -0.25)
				n.go([Vector3(10.4, Y0, lane), Vector3(9.3, Y0, -18.0), Vector3(6.6, Y0, -18.0)], 2.0 if i < 3 else 1.6)
			await g.wait(0.7)
		var t_end: float = g.t + 9.0
		while g.t < t_end:
			var any := false
			for n in leavers:
				if is_instance_valid(n):
					if n.global_position.x < 7.6:
						n.queue_free()
					else:
						any = true
			if not any:
				break
			await g.get_tree().process_frame
		for n in leavers:
			if is_instance_valid(n):
				n.queue_free()
		if not is_instance_valid(door):
			return
		var tw2 := door.create_tween()
		tw2.tween_method(func(k: float): annex.swing_door(door, k), 1.0, 0.0, 0.7)
		g.audio.play("clank", -12.0, 1.3)
	leave.call()
	# Aufräumen: Trollrotz wischen, Waschbecken reparieren, Tür wieder einhängen
	var stains := [Vector3(20.5, Y0, -15.2), Vector3(24.8, Y0, -14.4), Vector3(23.0, Y0, -21.0), Vector3(18.6, Y0, -22.0), Vector3(28.4, Y0, -14.0), Vector3(13.0, Y0, -17.4)]
	var NS: int = KAPUTT.size()
	var st := { "wipe": 0, "fix": 0, "door": false }
	var upd := func(): ui.set_objective("Räum das Mädchenklo auf: [b]Trollrotz wischen (%d/%d)[/b] · [b]Waschbecken reparieren (%d/%d)[/b] · [b]Tür einhängen (%d/1)[/b]" % [st.wipe, stains.size(), st.fix, NS, 1 if st.door else 0])
	upd.call()
	for i in stains.size():
		var sp: Vector3 = stains[i]
		var d := c1.make_stain(sp, i)
		d.modulate = Color(0.55, 0.85, 0.35)
		d.scale = Vector3.ONE * 1.2
		var mk = g.add_marker(sp, 1.4)
		var prog := func(p: float):
			d.scale = Vector3.ONE * 1.2 * (1.0 - p * 0.75)
		var done := func():
			d.queue_free()
			g.remove_marker(mk)
			st.wipe += 1
			upd.call()
			g.add_ansehen(1)
		g.add_interact({ "pos": sp, "r": 1.4, "hold": 1.8, "label": "Trollrotz wischen", "on_progress": prog, "on_done": done })
	# Reparieren: das Becken wird Stück für Stück aufgerichtet (mit Wackeln), Filch werkelt daran
	for i: int in KAPUTT:
		var sp2: Vector3 = annex.sinks[i].global_position
		var mk3 = g.add_marker(sp2, 2.0)
		var prog2 := func(p: float):
			var k := clampf(p * 1.15 - 0.1, 0.0, 1.0)
			annex.sink_k(i, k + sin(p * 40.0) * 0.03 * (1.0 - k))
		var fix := func():
			annex.sink_k(i, 1.0)
			g.audio.play("success", -14.0, 1.4)
			g.remove_marker(mk3)
			st.fix += 1
			upd.call()
			g.add_ansehen(1)
		g.add_interact({ "pos": sp2 + Vector3(0, 0, -0.6), "r": 1.6, "hold": 2.6, "label": "Waschbecken reparieren", "sound": "clank", "anim": "tinker", "on_progress": prog2, "on_done": fix })
	var dmk = g.add_marker(Vector3(18.0, Y0, -18.0), 1.6)
	var dprog := func(p: float):
		annex._bath_door_k(clampf(p, 0.0, 1.0))
	var ddone := func():
		annex.set_bath_door(false)
		g.remove_marker(dmk)
		st.door = true
		upd.call()
		g.add_ansehen(2)
	g.add_interact({ "pos": Vector3(18.0, Y0, -18.0), "r": 1.8, "hold": 3.0, "label": "Tür wieder einhängen", "sound": "clank", "anim": "tinker", "on_progress": dprog, "on_done": ddone })
	ui.tip("[b]E halten[/b]: wischen, reparieren, Tür einhängen. Der Troll schläft – keine Sorge.", 7.0)
	g.skip_fn = func():
		st.wipe = stains.size()
		st.fix = NS
		st.door = true
		for i: int in KAPUTT:
			annex.sink_k(i, 1.0)
		annex.set_bath_door(false)
	await g.wait_until(func(): return st.wipe >= stains.size() and st.fix >= NS and st.door)
	g.skip_fn = Callable()
	g.interactables = g.interactables.filter(func(it): return not (it.label in ["Trollrotz wischen", "Waschbecken reparieren", "Tür wieder einhängen"]))
	for mk in g.markers.duplicate():
		g.remove_marker(mk)
	g.audio.play("success")
	await g.say([
		["filch", "Sauber. Bis auf den Troll. Der passt nicht in meinen Eimer."],
		["norris", "Miau."],
		["filch", "Komm, meine Süße. Feierabend. Und ein Bericht an den Schulrat – damit Malfoy sieht, wer in diesem Schloss die Arbeit macht."],
	])
	g.add_ansehen(8, "Mädchenklo nach Troll-Besuch geputzt")

# ---------------------------------------------------------------- 7: Bericht im Büro
func step_outro(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 1.0)
	_night()
	annex.fill_shelf(g.conf)
	g.place_actor(g.filch, Vector3(-0.7, Y0, -62.8), PI)
	g.place_actor(g.cat, Vector3(1.4, Y0, -61.0), PI)
	g.set_camera_behind(g.filch)
	g.cam_pitch = -0.3
	g.update_camera(1.0)
	ui.set_objective("")
	ui.fade(0.0, 1.0)
	await g.say([
		["filch", "„Bericht an den Schulrat. Halloween. Ein Troll im Kerker, Schäden im Treppenhaus und in der Mädchentoilette.“"],
		["filch", "„Alles beseitigt vom Hausmeister. Mit Unterstützung seiner Katze, die mehr Schüler aufspürt als das gesamte Kollegium.“"],
		["filch", "„Offen: die Kerkertür. Zertrümmert. Wird morgen früh neu eingehängt. Vom Hausmeister. Natürlich.“"],
		["norris", "Mrrrau."],
		["filch", "Das wird Malfoy nicht umstimmen. Aber es ist ein Anfang."],
		["filch", "Und wenn Worte nicht reichen … es gibt da noch andere Mittel. Ein paar alte Rezepte. Ein paar … Zutaten."],
	])
	await ui.fade(1.0, 1.5)
	ui.show_hud(false)
	await ui.show_card("Ende von Kapitel 2", "Halloween",
		"[b]Ansehen:[/b] %d / 100   ·   [b]Konfisziert:[/b] %d" % [int(g.ansehen), g.conf], 3.5)
	g.control_lock = false
