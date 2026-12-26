# Kapitel 1 – "Der erste Abend": Abendrunde, Peeves' Schleim, die Rüstung, die Spur, Erwischt!, Feierabend
class_name Chapter1
extends RefCounted

const STEPS := ["Ankunft", "Peeves-Chaos", "Die Rüstung", "Die Spur", "Erwischt!", "Feierabend"]
var g
var castle: Castle
var armor: Node3D
var armor_done := false
var twins: Twins

func _init(game) -> void:
	g = game

var annex: Annex

func run(start := 0) -> void:
	castle = g.castle
	# Büro, Kerker (zu), Treppenhaus-Zentrale und 1. Stock sind auch am ersten Abend zugänglich; dazu die Geheimgänge
	annex = Annex.new()
	g.lnode(annex)
	annex.build(g)
	annex.castle_door_meshes()
	annex.make_doors(func(): return false, func(): return false)
	var tun := Tunnels.new()
	g.lnode(tun)
	tun.setup(g, true)
	# Ritterrüstung im Korridor (wird gleich auseinanderfallen)
	armor = castle.make_armor()
	g.lnode(armor)
	armor.global_position = castle.spots.brokenArmor + Vector3(0, 0.15, 0)
	armor.rotation.y = PI / 2
	castle._shadows(armor)
	castle.add_box_collider({ "minX": -3.8, "maxX": -2.8, "minZ": -42.5, "maxZ": -41.5, "top": 2.2, "bottom": 0.0 })
	# Sammelobjekte: liegengebliebene Stinkbomben
	var sb := [Vector3(-12, 0, -16), Vector3(12, 0, -14), Vector3(-2, 0, 10), Vector3(16, 0, 16), Vector3(-17, 1.2, -18), Vector3(6, 0, 4),
		Vector3(0, 0, -30), Vector3(2.5, 0, -56), Vector3(-18, 1.2, 2), Vector3(18.5, 0, -18)]
	for i in sb.size():
		var on_pick := func():
			g.add_conf(1)
			g.ansehen = minf(100.0, g.ansehen + 1.0)
			g.ui.set_ansehen(g.ansehen)
			g.ui.toast("Stinkbombe konfisziert!", 1.2)
		g.add_pickup("c1_sb_%d" % i, make_stinkbomb(), sb[i], on_pick)
	if start >= 3:
		armor_done = true
	var steps := [step_intro, step_peeves, step_armor, step_trail, step_catch, step_outro]
	for i in range(start, steps.size()):
		g.write_save(1, i)
		await steps[i].call(i == start)
		g.ui.set_objective("")    # zwischen Aufgaben: nichts anzeigen

func fresh_place(p: Vector3, yaw: float) -> void:
	g.place_actor(g.filch, p, yaw)
	g.place_actor(g.cat, p + Vector3(1, 0, -1), yaw)
	g.set_camera_behind(g.filch)
	g.ui.fade(0.0, 0.8)
	g.ui.show_hud(true)

# ---------------------------------------------------------------
func step_intro(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.place_actor(g.filch, Vector3(0, 0, -14), 0.0)
	g.place_actor(g.cat, Vector3(1, 0, -15), 0.0)
	g.set_camera_behind(g.filch)
	g.cam_pitch = -0.22
	g.control_lock = true
	ui.show_hud(false)
	await ui.fade(1.0, 0.01)
	var hall := GreatHall.new()
	hall.build_feast(g.level_root)
	hall.seat(g)
	await ui.show_card("Jahr 1", "Der erste Abend", "Während oben in der Großen Halle das Festessen beginnt,\nbeginnt für einen Mann die Arbeit.", 3.8)
	await cine_feast(hall)
	ui.fade(0.0, 1.5)
	ui.show_hud(true)
	ui.set_objective("")
	await g.say([
		["filch", "Ein neues Schuljahr. Dreihundert neue Gründe, warum mein Rücken schmerzt."],
		["filch", "Und jeder dieser kleinen Bälger hat einen Zauberstab. Einen ZAUBERSTAB! Und was hab ich? Einen Mopp."],
		["norris", "Miau."],
		["filch", "Ja, meine Süße. Du und ich. Wie jedes Jahr."],
	])
	ui.tip("[b]WASD[/b] laufen · [b]Maus[/b] Kamera · [b]Shift[/b] rennen · [b]C[/b] schleichen an/aus · [b]L[/b] Laterne", 9.0)
	ui.set_objective("Mach deine Abendrunde durch den Schlosshof.")
	await g.wait(5.0)

# Kamerafahrt: über den Hof zum Schloss, durch ein Fenster in die Große Halle zum Festessen – und wieder hinaus zu Filch
const HALL_WINDOW := Vector3(7.9, 11.0, -22.0)
func cine_feast(hall: GreatHall) -> void:
	var ui: GameUI = g.ui
	g.cine_begin()
	var A := Vector3(0, 16, 30)
	var B := Vector3(4.0, 12.0, 0.0)
	g.cine_shot(A, Vector3(0, 7, -22))
	ui.fade(0.0, 1.2)
	await g.cine_move(A, Vector3(0, 7, -22), B, HALL_WINDOW, 4.0)
	await g.cine_move(B, HALL_WINDOW, HALL_WINDOW + Vector3(0, 0.05, 2.2), HALL_WINDOW + Vector3(0, 0, -3), 2.4, 55.0, 38.0)
	if not g.cine_skip:
		await ui.fade(1.0, 0.3)
	# in der Halle
	var p0 := hall.global(Vector3(7.4, 8.5, -4.5))
	var l0 := hall.global(Vector3(0, 1.0, -16))
	var p1 := hall.global(Vector3(0.9, 2.5, -7.5))
	var l1 := hall.global(Vector3(0, 1.4, -30))
	g.cine_shot(p0, l0, 50.0)
	if not g.cine_skip:
		ui.fade(0.0, 0.5)
		g.audio.play("v_kid%d" % (randi() % 4), -8.0)
		# irgendwo an einem Haustisch murmelt jemand …
		var far := Node3D.new()
		g.lnode(far)
		far.global_position = hall.global(Vector3(2.6, 1.2, -9.5))
		g.get_tree().create_timer(1.6).timeout.connect(func(): if is_instance_valid(far): g.audio.speak_at(far, "Ich hasse Dumbledore."))
		g.get_tree().create_timer(6.0).timeout.connect(far.queue_free)
	await g.cine_move(p0, l0, p1, l1, 4.0, 50.0, 55.0)
	var dumbledore: Npc = hall.dumbledore
	if dumbledore and not g.cine_skip:
		var up: Tween = dumbledore.create_tween()
		up.tween_property(dumbledore.rig, "sit", 0.0, 0.7).set_trans(Tween.TRANS_SINE)
		dumbledore.say_bubble("Und nun: Haut rein!", 3.0)
	await g.cine_move(p1, l1, hall.global(Vector3(0, 2.0, -28.0)), hall.global(Vector3(0, 2.6, -44)), 4.5)
	if not g.cine_skip:
		await ui.fade(1.0, 0.4)
	hall.free_hall()
	# wieder hinaus: vom Fenster zurück zu Filch im leeren Hof
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	var fl: Vector3 = g.filch.global_position + Vector3.UP * 1.2
	var w0 := HALL_WINDOW + Vector3(0, 0.1, 2.4)
	g.cine_shot(w0, fl)
	if not g.cine_skip:
		ui.fade(0.0, 0.5)
	var cp: Vector3 = g.camera.global_position
	await g.cine_move(w0, fl, cp, cp - g.camera.global_basis.z * 5.0, 3.2, 55.0, g.settings.v.fov)
	ui.fade(0.0, 0.3)
	g.cine_end()

func step_peeves(fresh: bool) -> void:
	var ui: GameUI = g.ui
	if fresh:
		fresh_place(Vector3(0, 0, -10), 0.0)
	var pv := Peeves.new()
	g.lnode(pv)
	pv.scale = Vector3.ONE * 1.3
	pv.global_position = Vector3(-30, 12, 10)
	pv.look_at_target = g.filch
	g.audio.play("cackle")
	ui.toast("Hihihihi!", 1.2)
	var fp: Vector3 = g.filch.global_position
	await g.tween_pos(pv, Vector3(fp.x - 3, 4.2, fp.z + 5), 2.4)
	await g.say([
		["peeves", "Oooooh! Filchi-Filch, der alte Knilch! Peevesy hat dir ein Willkommensgeschenk mitgebracht!"],
		["filch", "PEEVES! Wag es ja nicht —"],
	])
	g.control_lock = true
	var stain_pos := [Vector3(-5, 0, -8), Vector3(3, 0, -15), Vector3(-3, 0, 5), Vector3(14.5, 0, -8), Vector3(4, 0, 16), Vector3(-15, 1.2, -6)]
	var stains: Array = []
	var flying := { "n": 0 }
	for i in stain_pos.size():
		var sp: Vector3 = stain_pos[i]
		await g.tween_pos(pv, Vector3(sp.x * 0.7, 4.0 + randf(), sp.z * 0.7), 0.55)
		g.audio.play("whoosh", -4.0)
		flying.n += 1
		var landed := func():
			flying.n -= 1
			g.audio.play("splat")
			stains.append(make_stain(sp, i))
		throw_bomb(pv.global_position, sp + Vector3.UP * 0.05, landed)
	await g.wait_until(func(): return flying.n == 0)
	g.audio.play("cackle")
	await g.say([["peeves", "Stinkbomben-Schleim! Frisch und duftig! Viel Spaß beim Wischen, Hausmeisterchen!"]])
	var leave := func():
		await g.tween_pos(pv, Vector3(10, 25, 30), 2.5)
		if is_instance_valid(pv): pv.queue_free()
	leave.call()
	await g.say([
		["filch", "Eines Tages … eines Tages wirft Dumbledore dich raus. Und an dem Tag werde ich TANZEN."],
		["filch", "Na schön. Der Mopp. Wieder mal."],
	])
	ui.tip("Stell dich auf einen Fleck und [b]halte E[/b], um zu wischen. Liegengebliebene [b]Stinkbomben[/b] sammelst du durch Drüberlaufen ein.", 8.0)
	var st := { "done": 0 }
	var total := stains.size()
	var upd := func(): ui.set_objective("Wische Peeves' Schleim weg [b](%d/%d)[/b]" % [st.done, total])
	upd.call()
	for m: Decal in stains:
		var mk = g.add_marker(m.global_position, 1.6)
		var prog := func(p: float):
			m.scale = Vector3.ONE * (1.0 - p * 0.75)
			m.modulate.a = 1.0 - p * 0.6
		var done := func():
			m.queue_free()
			g.remove_marker(mk)
			st.done += 1
			upd.call()
			g.add_ansehen(2)
		g.add_interact({ "pos": m.global_position, "r": 1.4, "hold": 1.6, "label": "Wischen", "on_progress": prog, "on_done": done })
	await g.wait_until(func(): return st.done >= total)
	g.audio.play("success")
	await g.say([["filch", "Sauber. Bis morgen früh. Dann fängt alles wieder von vorne an."]])
	g.add_ansehen(5, "Schlosshof geputzt")

func step_armor(fresh: bool) -> void:
	var ui: GameUI = g.ui
	if fresh:
		fresh_place(Vector3(0, 0, -12), PI)
	var names := { "helm": "Helm", "chest": "Brustpanzer", "shield": "Schild" }
	var floor_pos := { "helm": [Vector3(1.8, 0.24, -36.5), Vector3(0.3, 0, 1.4)], "chest": [Vector3(-1.4, 0.3, -47.5), Vector3(PI / 2, 0.3, 0)], "shield": [Vector3(2.4, 0.05, -51), Vector3(PI / 2, 0, 0)] }
	var loose := {}
	for n in names:
		var part := armor.find_child(n, true, false) as Node3D
		part.visible = false
		var c := part.duplicate() as Node3D
		c.visible = true
		g.lnode(c)
		c.global_position = floor_pos[n][0]
		c.rotation = floor_pos[n][1]
		loose[n] = c
	g.audio.play("clank")
	await g.wait(0.25)
	g.audio.play("clank", -2.0, 0.9)
	await g.say([["filch", "Was war DAS? … Das kam aus dem Korridor. Aus MEINEM Korridor!"]])
	ui.set_objective("Sieh im Korridor nach dem Rechten.")
	var mk = g.add_marker(Vector3(0, 0, -24))
	g.skip_fn = func():
		g.switch_actor(g.filch)
		g.place_actor(g.filch, Vector3(0, 0, -32))
		g.place_actor(g.cat, Vector3(1, 0, -31))
	await g.wait_until(func(): return g.filch.global_position.z < -31.0)
	g.skip_fn = Callable()
	g.remove_marker(mk)
	await g.say([
		["filch", "Meine Rüstung! Frisch poliert! Drei Stunden hab ich daran gewienert!"],
		["norris", "Miau."],
		["filch", "Du hast recht. Erst aufräumen. Dann Rache."],
	])
	var stand: Vector3 = castle.spots.brokenArmor + Vector3(0.9, 0, 0)
	var st := { "placed": 0, "mk": null, "carry": "" }
	var upd := func(): ui.set_objective("Bau die Ritterrüstung wieder zusammen [b](%d/3)[/b]\n[font_size=16]Teile aufheben (E) und zum Sockel tragen[/font_size]" % st.placed)
	upd.call()
	var add_stand := func(self_ref: Callable):
		var place := func():
			var key: String = st.carry
			var n: Node3D = g.filch.drop_carried()
			if n: n.queue_free()
			st.carry = ""
			(armor.find_child(key, true, false) as Node3D).visible = true
			g.audio.play("clank")
			if st.mk != null:
				g.remove_marker(st.mk)
				st.mk = null
			st.placed += 1
			upd.call()
			if st.placed < 3:
				self_ref.call(self_ref)
		g.add_interact({ "pos": stand, "r": 1.9, "label": func(): return "%s anbringen" % names.get(st.carry, ""), "cond": func(): return st.carry != "", "on_done": place })
	add_stand.call(add_stand)
	for n in loose:
		var c: Node3D = loose[n]
		var pmk = g.add_marker(c.global_position, 1.2)
		var pick := func():
			g.remove_marker(pmk)
			st.carry = n
			g.filch.carry(c, Vector3(0, 1.0, 0.45))
			c.rotation = Vector3.ZERO
			g.audio.play("pickup", -4.0)
			st.mk = g.add_marker(stand)
		g.add_interact({ "pos": c.global_position, "r": 1.5, "label": "%s aufheben" % names[n], "cond": func(): return st.carry == "", "on_done": pick })
	await g.wait_until(func(): return st.placed >= 3)
	armor_done = true
	g.audio.play("success")
	g.add_ansehen(8, "Rüstung repariert")
	await g.say([["filch", "Na bitte. Wie neu."]])
	# … hält kurz, zittert und kracht wieder zusammen
	g.control_lock = true
	var tw := armor.create_tween()
	for i in 8:
		tw.tween_property(armor, "rotation:z", 0.05 * (1.0 if i % 2 == 0 else -1.0) * (1.0 + i * 0.25), 0.09)
	tw.tween_property(armor, "rotation:z", 0.0, 0.08)
	g.audio.play("clank", -10.0, 1.4)
	await g.wait(0.85)
	await collapse_armor(true)
	await g.wait(0.6)
	g.control_lock = false
	await g.say([
		["filch", "…"],
		["filch", "NEIN! Drei Stunden! DREI STUNDEN hab ich daran gewienert!"],
		["norris", "Miau."],
		["filch", "Lass sie liegen. Das war kein Zufall. Das riecht nach Absicht. Und ich weiß auch schon, nach wessen."],
	])

# Lage der heruntergefallenen Teile (relativ zum Sockel; die Wand ist auf der -x-Seite)
const FALLEN := { "helm": [Vector3(1.35, 0.22, 0.75), Vector3(0.3, 0.8, 1.5)], "chest": [Vector3(0.85, 0.3, -0.35), Vector3(PI / 2, 0.5, 0)],
	"shield": [Vector3(0.55, 0.05, 0.55), Vector3(PI / 2, 0, 0.4)] }
var fallen := []

# Helm, Brustpanzer und Schild fallen herunter (animiert) oder liegen gleich am Boden (Kapitelstart)
func collapse_armor(animate: bool) -> void:
	if not fallen.is_empty():
		return
	var base: Vector3 = armor.global_position
	for n in FALLEN:
		var part := armor.find_child(n, true, false) as Node3D
		if part == null:
			continue
		var c := part.duplicate() as Node3D
		part.visible = false
		g.lnode(c)
		c.visible = true
		fallen.append(c)
		var to: Vector3 = base + FALLEN[n][0]
		to.y = base.y + FALLEN[n][0].y
		if animate:
			c.global_transform = part.global_transform
			var t := c.create_tween().set_parallel(true)
			t.tween_property(c, "global_position", to, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_property(c, "rotation", FALLEN[n][1], 0.42)
			await g.wait(0.18)
			g.audio.play("clank", -2.0, randf_range(0.85, 1.15))
		else:
			c.global_position = to
			c.rotation = FALLEN[n][1]
	if animate:
		await g.wait(0.3)
		g.audio.play("clank", 0.0, 0.8)

func spawn_twins() -> Twins:
	if twins:
		return twins
	twins = Twins.new()
	g.lnode(twins)
	twins.setup(g)
	g.dbg.twins = twins
	return twins

func step_trail(fresh: bool) -> void:
	var ui: GameUI = g.ui
	if fresh:
		fresh_place(Vector3(0, 0, -38), 0.0)
		g.audio.set_outdoors(false)
	if armor_done:
		collapse_armor(false)
	var T := spawn_twins()
	T.detect_on = true
	await g.say([
		["norris", "Miau! Miaaau!"],
		["filch", "Was ist, meine Süße? …"],
		["filch", "*schnüffel* … Stinkbomben. Frisch gezündet. Draußen im Hof."],
		["filch", "Das riecht nach … WEASLEY."],
		["filch", "Lauf, meine Liebe. Finde sie. Du bist leiser als ich. Und hübscher."],
	])
	ui.tip("Drücke [b]Q[/b], um [b]Mrs. Norris[/b] zu steuern. Schüler beachten die Katze nicht – Filch dagegen hören sie von Weitem!", 10.0)
	ui.set_objective("Spüre mit [b]Mrs. Norris[/b] die Zwillinge im Schlosshof auf. [font_size=16](Q)[/font_size]")
	g.skip_fn = func():
		if T.state != "idle": T.place(T.spot)
		var gp := T.george.global_position
		var d := Vector3(-gp.x, 0, -gp.z).normalized()
		g.switch_actor(g.cat)
		var x := gp.x + d.x * 4.0
		var z := gp.z + d.z * 4.0
		g.place_actor(g.cat, Vector3(x, castle.ground_at(x, z, gp.y + 0.5) + 0.05, z))
	await g.wait_until(func(): return g.active == g.cat and g.cat.global_position.distance_to(T.george.global_position) < 5.5 and T.state == "idle")
	g.skip_fn = Callable()
	g.cat_pinned = true
	await g.say([
		["fred", "Sieh mal, George. Die Katze."],
		["george", "Ach, die. Die kann uns doch nicht verpetzen. Katzen können nicht reden."],
		["fred", "Ich schwör dir, die läuft jedes Mal direkt zu Filch."],
		["george", "Und? Bis der alte Knacker hier ist, sind wir längst fertig. Der braucht doch zehn Minuten für eine Treppe."],
		["norris", "… Miau."],
	])
	g.cat_pinned = false

func step_catch(fresh: bool) -> void:
	var ui: GameUI = g.ui
	var T := spawn_twins()
	if fresh:
		fresh_place(Vector3(0, 0, -12), PI * 1.5)
	T.detect_on = true
	T.cone.visible = true
	var mk = g.add_marker(func(): return T.george.global_position if T.state == "idle" else Vector3(0, -100, 0))
	ui.tip("Wechsle zu [b]Filch (Q)[/b]. Schleiche mit [b]C[/b] und bleib aus dem [b]gelben Sichtfeld[/b]. Dann [b]E[/b] zum Erwischen!", 10.0)
	ui.set_objective("Schleich dich an die Zwillinge heran und [b]erwische sie auf frischer Tat![/b]")
	var helper := PeevesHelper.new()
	g.lnode(helper)
	helper.setup(g, T, 7.0)
	g.dbg.helper = helper
	var caught := { "v": false }
	g.skip_fn = func(): caught.v = true
	var catch_it := { "it": null }
	while not caught.v:
		if catch_it.it == null or not g.interactables.has(catch_it.it):
			catch_it.it = g.add_interact({ "pos": func(): return T.george.global_position, "r": 1.8, "label": "Erwischen!",
				"cond": func(): return T.state == "idle", "on_done": func(): caught.v = true })
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	if catch_it.it != null:
		g.remove_interact(catch_it.it)
	helper.stop()
	T.state = "caught"
	T.cone.visible = false
	ui.detect(null)
	g.remove_marker(mk)
	for s: Npc in [T.fred, T.george]:
		s.face_point(g.filch.global_position)
		s.rig.crouch = 0.0
		s.rig.tinker = false
		s.rig.head_yaw = 0.0
	g.audio.play("success")
	await g.say([
		["filch", "HAB ICH EUCH! Stinkbomben! Im Schlosshof! Am ERSTEN ABEND!"],
		["fred", "Guten Abend, Mr. Filch. Schicker Mantel heute."],
		["george", "Neu? Bringt Ihre Augen richtig zur Geltung."],
		["filch", "Spart euch das! Früher hat man Schüler wie euch an den Fußgelenken im Kerker aufgehängt. Die Ketten hab ich noch. Gut geölt. Für alle Fälle …"],
		["fred", "Wir freuen uns schon riesig drauf."],
		["filch", "Nachsitzen! Alle beide! Namen?"],
		["george", "Wir sind nicht mehr Fred und George. Wir sind jetzt Tim und Struppi."],
		["filch", "Nachsitzen, Tim. Nachsitzen, Struppi. Und die Kiste hier wird BESCHLAGNAHMT."],
	])
	if helper.helped:
		await g.say([
			["peeves", "Hihihi! Gut gemacht, Filchi! Aber kein Wort zu niemandem – Peevesy hat einen RUF zu verlieren!"],
			["filch", "Und die Stinkbomben bleiben trotzdem beschlagnahmt."],
			["peeves", "Spielverderber! PFFFRRT!"],
		])
	g.add_conf(5)
	g.add_ansehen(15, "Weasley-Zwillinge erwischt!")
	T.crate.visible = false
	T._crate_solid(false)
	castle.dyn = []
	# Zwillinge trotten ab – echte Wegsuche über Treppen und durch die Tür ins Schloss
	T.state = "leave"
	var out := Vector3(0, 0, -30)
	var i := 0
	for s: Npc in [T.fred, T.george]:
		s.set_solid(false)
		s.manual = false
		s.look_target = null
		var path: Array = castle.find_path(s.global_position, out, 0.28)
		if path.is_empty():
			path = [out]
		var go_later := func(npc: Npc, pts: Array, delay: float):
			await g.wait(delay)
			npc.go(pts, 2.2)
			await g.wait_until(func(): return not is_instance_valid(npc) or npc.arrived())
			if is_instance_valid(npc):
				npc.visible = false
		go_later.call(s, path, i * 0.7)
		i += 1
	await g.wait(2.5)

func step_outro(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	ui.set_objective("")
	await g.say([
		["filch", "Wieder ein Tag geschafft, meine Süße."],
		["filch", "Weißt du … manchmal seh ich ihnen zu. Ein Schlenker mit dem Zauberstab, und der ganze Dreck ist weg. Ein Schlenker."],
		["filch", "Und ich schrubbe drei Stunden."],
		["norris", "Miau."],
		["filch", "Ja. Du hast recht. Ohne uns würde dieses Schloss im Chaos versinken. Auch wenn es keiner merkt."],
	])
	g.control_lock = true
	await ui.fade(1.0, 1.5)
	ui.show_hud(false)
	await ui.show_card("Ende von Kapitel 1", "Der erste Abend",
		"[b]Ansehen:[/b] %d / 100   ·   [b]Konfisziert:[/b] %d" % [int(g.ansehen), g.conf], 3.5)
	g.control_lock = false

# ---------------------------------------------------------------
func bomb_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("6fa83a")
	m.roughness = 0.5
	m.emission_enabled = true
	m.emission = Color("1a3a08")
	return m

func make_stinkbomb() -> Node3D:
	var n := Node3D.new()
	var b := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.17
	sm.height = 0.34
	b.mesh = sm
	b.material_override = bomb_mat()
	n.add_child(b)
	var f := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.015
	cm.bottom_radius = 0.015
	cm.height = 0.14
	f.mesh = cm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color("c8a060")
	f.material_override = fm
	f.position.y = 0.2
	n.add_child(f)
	var s := MeshInstance3D.new()
	var ss := SphereMesh.new()
	ss.radius = 0.03
	ss.height = 0.06
	s.mesh = ss
	var em := StandardMaterial3D.new()
	em.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	em.albedo_color = Color(1.0, 0.75, 0.2)
	s.material_override = em
	s.position.y = 0.28
	n.add_child(s)
	return n

func throw_bomb(from: Vector3, to: Vector3, done: Callable) -> void:
	var b := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.15
	sm.height = 0.3
	b.mesh = sm
	b.material_override = bomb_mat()
	g.lnode(b)
	var k := 0.0
	while k < 1.0:
		await g.get_tree().process_frame
		if not is_instance_valid(b):
			return
		k = minf(1.0, k + g.get_process_delta_time() / 0.8)
		b.global_position = from.lerp(to, k) + Vector3.UP * sin(k * PI) * 2.5
	b.queue_free()
	done.call()

func make_stain(p: Vector3, i: int) -> Decal:
	var d := Decal.new()
	d.texture_albedo = load("res://textures/stain%d.png" % (i % 3))
	d.size = Vector3(2.0, 0.8, 2.0)
	d.albedo_mix = 1.0
	d.normal_fade = 0.3
	g.lnode(d)
	d.global_position = p + Vector3.UP * 0.1
	d.rotation.y = randf() * TAU
	d.scale = Vector3.ONE * 0.1
	var tw := d.create_tween()
	tw.tween_property(d, "scale", Vector3.ONE, 0.25)
	return d
