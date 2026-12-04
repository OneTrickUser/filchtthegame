# Nur für die Entwicklung: spielt Teile automatisch ab und speichert Bildschirmfotos.
# Start: godot --path . -- --dev=shots|mech|story   (Bilder landen in SHOT_DIR oder user://)
class_name DevRun
extends RefCounted

var m
var dir := ""

func out(s: String) -> void:
	print("DEV: ", s)

func shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	m.get_viewport().get_texture().get_image().save_png(dir + "/" + name + ".png")
	out("shot " + name)

func frames(n: int) -> void:
	for i in n:
		await m.get_tree().process_frame

func secs(s: float) -> void:
	await m.get_tree().create_timer(s).timeout

func place(a, pos: Vector3, yaw: float) -> void:
	m.place_actor(a, pos, yaw)

func cam(yaw: float, pitch: float, dist: float) -> void:
	m.cam_yaw = yaw
	m.cam_pitch = pitch
	m.cam_dist = dist
	m.spring.spring_length = dist
	m.cam_pivot.global_position = m.active.global_position + Vector3.UP * 1.55

func auto_advance() -> void:
	while true:
		await m.get_tree().create_timer(0.2).timeout
		if m.ui.dialog_active:
			m.ui.advance()

func run(main, mode: String) -> void:
	m = main
	out("run " + mode)
	dir = OS.get_environment("SHOT_DIR")
	if dir == "":
		dir = OS.get_user_data_dir()
	auto_advance()
	if mode == "shots":
		await shots()
	elif mode == "mech":
		await mech()
	elif mode == "story":
		await story()
	elif mode == "map":
		await map_shots()
	elif mode == "jump":
		await jump_test()
	elif mode == "title":
		m.show_title()
		await secs(4.0)
		await shot("t_title")
	m.get_tree().quit()

func castle_mode() -> void:
	m.load_level("castle")
	m.state = "play"
	m.camera.current = true
	m.ui.show_hud(true)
	m.ui.fade_rect.color.a = 0.0

func shots() -> void:
	castle_mode()
	m.ui.set_objective("Mach deine Abendrunde durch den Schlosshof.")
	place(m.filch, Vector3(0, 0, 8), PI)
	place(m.cat, Vector3(1, 0, 8.5), PI)
	cam(0.3, -0.2, 6.0)
	await secs(1.5)
	await shot("c1_hof")
	place(m.filch, Vector3(-6, 0, -1), -PI / 2)
	cam(-PI / 2 + 0.6, -0.25, 7.0)
	await secs(1.0)
	await shot("c2_treppe")
	place(m.filch, Vector3(0, 0, -30), PI)
	cam(0.0, -0.1, 4.5)
	await secs(1.2)
	await shot("c3_korridor")
	place(m.filch, Vector3(0, 0, -45), PI)
	cam(PI + 0.2, -0.15, 4.5)
	await secs(1.0)
	await shot("c4_korridor_hinten")
	m.gallery.open()
	place(m.filch, Vector3(7.0, 0, -42.5), -PI / 2)
	await secs(6.0)
	cam(-PI / 2 + 0.3, -0.12, 3.0)
	place(m.filch, Vector3(10.0, 0, -42.5), -PI / 2)
	await secs(2.0)
	await shot("c5_galerie")
	# Zwillinge mit Sichtkegel
	var tw := Twins.new()
	m.lnode(tw)
	tw.setup(m)
	tw.cone.visible = true
	tw.detect_on = true
	tw.place(1)
	place(m.filch, Vector3(7.0, 0, 3.0), 0.6)
	cam(PI + 0.6, -0.45, 7.0)
	await secs(1.0)
	await shot("c6_zwillinge")
	# Bahnhof
	m.load_level("station")
	place(m.filch, Vector3(4.5, 0, 14.0), PI)
	cam(0.3, -0.12, 5.0)
	await secs(1.0)
	await shot("s1_halle")
	place(m.filch, Vector3(5.0, 0, -27.0), PI)
	cam(0.2, -0.3, 6.0)
	await secs(1.0)
	await shot("s2_anschleichen")
	m.ui.say([["filch", "Ein neues Schuljahr. Dreihundert neue Gründe, warum mein Rücken schmerzt."]])
	await secs(1.5)
	await shot("s3_dialog")

func walk_to(a, target: Vector3, sec: float) -> void:
	var t0 := 0.0
	while t0 < sec:
		var d: Vector3 = target - a.global_position
		d.y = 0
		a.input_dir = d.normalized() if d.length() > 0.3 else Vector3.ZERO
		await m.get_tree().process_frame
		t0 += m.get_process_delta_time()
	a.input_dir = Vector3.ZERO

func mech() -> void:
	castle_mode()
	m.dev_drive = true
	# 1) Treppe zur Terrasse hoch
	place(m.filch, Vector3(-6, 0, -1), -PI / 2)
	await frames(5)
	await walk_to(m.filch, Vector3(-12, 0, -1), 4.0)
	out("Treppe hoch: y=%.2f (soll 1.2)" % m.filch.global_position.y)
	# 2) Absturz-Sicherung
	place(m.filch, Vector3(0, 0, 0), 0.0)
	await frames(10)
	m.filch.global_position = Vector3(0, -30, 0)
	await frames(10)
	out("Sicherheitsnetz: y=%.2f (soll ~0)" % m.filch.global_position.y)
	# 3) Wegsuche
	var t0 := Time.get_ticks_msec()
	var p: Array = m.castle.find_path(Vector3(13, 0, 9.6), Vector3(0, 0, -30), 0.28)
	out("Wegsuche: %d Punkte in %d ms" % [p.size(), Time.get_ticks_msec() - t0])
	# 4) Bahnhof: Durchgang ist für Filch eine Wand, Boden ist da
	m.load_level("station")
	place(m.filch, Vector3(4.5, 0, 13.5), PI)
	await frames(5)
	await walk_to(m.filch, Vector3(4.5, 0, 8.0), 2.0)
	out("Absperrung: z=%.2f (soll > 11.4), y=%.2f" % [m.filch.global_position.z, m.filch.global_position.y])
	place(m.filch, Vector3(4.5, 0.5, 10.75), PI)
	await frames(30)
	out("Boden im Durchgang: y=%.2f (soll ~0)" % m.filch.global_position.y)

func story() -> void:
	# komplettes Spiel mit N (überspringen) durchklicken
	m.start_game(0, 0, true)
	var t0 := Time.get_ticks_msec()
	var last := ""
	var n := 0
	while not m.story_done and Time.get_ticks_msec() - t0 < 520000:
		await m.get_tree().create_timer(0.5).timeout
		var o: String = m.ui.obj_text.text if m.ui.obj_panel.visible else ""
		if o != last:
			out("Aufgabe: " + o)
			last = o
			n += 1
			if n % 3 == 0:
				await shot("st_%02d" % n)
		if not m.ui.dialog_active:
			m.skip_task()
	out("Ende erreicht: %s · Ansehen %d · Konfisziert %d" % [m.story_done, m.ansehen, m.conf])
	await secs(2.0)
	await shot("st_end")

func level_mode(which: String) -> void:
	m.load_level(which)
	m.state = "play"
	m.camera.current = true
	m.ui.show_hud(true)
	m.ui.fade_rect.color.a = 0.0
	m.has_map = true

func map_shots() -> void:
	level_mode("village")
	place(m.filch, Vector3(8.5, 0, -42), PI)
	place(m.cat, Vector3(9.3, 0, -41.5), PI)
	cam(0.5, -0.18, 5.0)
	await secs(2.0)
	await shot("v1_bahnhof")
	place(m.filch, Vector3(15.0, 0, -70), PI * 0.95)
	place(m.cat, Vector3(15.6, 0, -69.5), PI)
	cam(0.1, -0.12, 5.0)
	await secs(1.5)
	await shot("v2_weg")
	await m.village.fall_tree()
	place(m.filch, Vector3(10.6, 0, -60.5), PI * 0.9)
	place(m.cat, Vector3(9.8, 0, -60.0), PI)
	cam(0.25, -0.2, 5.0)
	await secs(1.5)
	await shot("v4_baum")
	place(m.filch, Vector3(13.4, 0, -86.4), PI)
	place(m.cat, Vector3(12.4, 0, -86.0), PI)
	cam(-0.2, -0.3, 5.0)
	await secs(1.5)
	await shot("v5_bach")
	place(m.filch, Vector3(19.5, 0, -103), PI)
	place(m.cat, Vector3(20.3, 0, -102.5), PI)
	cam(0.15, -0.1, 5.5)
	await secs(1.5)
	await shot("v3_tor")
	place(m.filch, Vector3(14.5, 0, -76), PI)
	place(m.cat, Vector3(15.2, 0, -75.5), PI)
	var fr: Npc = m.make_npc("fred", Vector3(17.0, 0, -94), PI)
	var ge: Npc = m.make_npc("george", Vector3(17.6, 0, -93), PI)
	fr.go([Vector3(18, 0, -100), Vector3(20, 0, -110)], 1.0)
	ge.go([Vector3(18.6, 0, -100), Vector3(20.6, 0, -110)], 1.0)
	m.add_marker(m.village.spots.gate)
	m.ui.set_objective("Geh zum [b]Schlosstor[/b].")
	m.filch.input_dir = Vector3(0, 0, -1)
	await secs(1.5)
	m.filch.input_dir = Vector3.ZERO
	m.map_view.open()
	await secs(2.8)
	await shot("m1_karte")
	m.map_view.close()
	await secs(0.6)
	m.map_view.greet(["Die Herren Kartenmacher grüßen Mr. Argus Filch", "und bitten ihn höflichst, seine Hakennase aus fremden Pergamenten herauszuhalten.",
		"Ein Herr fügt hinzu: Haare waschen würde auch nicht schaden.", "Ein weiterer Herr findet die Katze hässlich."])
	await secs(6.0)
	await shot("m2_gruss")
	await secs(4.0)
	m.map_view.close()
	level_mode("castle")
	place(m.filch, Vector3(2, 0, -8), PI)
	place(m.cat, Vector3(3, 0, -8), PI)
	m.add_marker(Vector3(-3.3, 0, -42))
	m.ui.set_objective("Sieh im Korridor nach dem Rechten.")
	await secs(1.0)
	m.map_view.open()
	await secs(2.8)
	await shot("m3_schloss")

# läuft geradeaus, springt optional, wenn ein Hindernis direkt vor einem liegt
func run_to(a, target: Vector3, sec: float, auto_jump: bool, track: Dictionary = {}) -> void:
	var t0 := 0.0
	while t0 < sec:
		var d: Vector3 = target - a.global_position
		d.y = 0
		a.input_dir = d.normalized() if d.length() > 0.3 else Vector3.ZERO
		if auto_jump and a.is_on_floor():
			var q := PhysicsRayQueryParameters3D.create(a.global_position + Vector3.UP * 0.25, a.global_position + Vector3.UP * 0.25 + d.normalized() * 0.75, 1)
			q.exclude = [a.get_rid()]
			var hit: bool = not m.get_world_3d().direct_space_state.intersect_ray(q).is_empty()
			var v: Village = m.village
			var p: Vector3 = a.global_position
			var water_ahead: bool = v.in_stream(p + d.normalized() * 0.5) and not v.in_stream(p) or (v.in_stream(p + d.normalized() * 0.55) and p.y > 0.3)
			if hit or water_ahead:
				a.jump()
		if not track.is_empty() and m.village.in_stream(a.global_position) and a.is_on_floor() and a.global_position.y < 0.2:
			track.wet = true
		await m.get_tree().process_frame
		t0 += m.get_process_delta_time()
	a.input_dir = Vector3.ZERO

func jump_test() -> void:
	level_mode("village")
	m.dev_drive = true
	var v: Village = m.village
	await v.fall_tree()
	place(m.filch, Vector3(11.0, 0, -61.0), PI)
	await frames(5)
	await run_to(m.filch, Vector3(15.0, 0, -71.0), 4.0, false)
	out("Baum ohne Sprung: drüber=%s (soll false)" % v.past_log(m.filch.global_position))
	place(m.filch, Vector3(11.0, 0, -61.0), PI)
	await frames(5)
	await run_to(m.filch, Vector3(15.0, 0, -71.0), 5.0, true)
	out("Baum mit Sprung: drüber=%s (soll true)" % v.past_log(m.filch.global_position))
	place(m.filch, Vector3(13.0, 0, -86.5), PI)
	await frames(5)
	var tr := { "wet": false }
	await run_to(m.filch, Vector3(13.0, 0, -96.5), 6.0, false, tr)
	out("Bach ohne Sprung: nass=%s (soll true)" % tr.wet)
	for attempt in 3:
		place(m.filch, Vector3(13.1, 0, -87.0), PI)
		await frames(5)
		tr = { "wet": false }
		var pts := [Vector3(13.2, 0, -89.4), Vector3(12.7, 0, -91.0), Vector3(13.3, 0, -92.6), Vector3(13.0, 0, -96.0)]
		for pt in pts:
			await run_to(m.filch, pt, 1.6, true, tr)
		out("Bach mit Sprüngen: nass=%s, z=%.1f (soll nass=false, z<-94.6)" % [tr.wet, m.filch.global_position.z])
