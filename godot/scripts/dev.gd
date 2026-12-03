# Nur für die Entwicklung: spielt Teile automatisch ab und speichert Bildschirmfotos.
# Start: godot --path . -- --dev=shots   (Bilder landen in SHOT_DIR oder user://)
class_name DevRun
extends RefCounted

var m
var dir := ""
var log_lines: Array = []

func out(s: String) -> void:
	print("DEV: ", s)
	log_lines.append(s)

func shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	m.get_viewport().get_texture().get_image().save_png(dir + "/" + name + ".png")
	out("shot " + name)

func frames(n: int) -> void:
	for i in n:
		await m.get_tree().process_frame

func place(a, pos: Vector3, yaw: float) -> void:
	a.global_position = pos
	a.velocity = Vector3.ZERO
	a.yaw = yaw
	a.model.rotation.y = yaw

func cam(yaw: float, pitch: float, dist: float) -> void:
	m.cam_yaw = yaw
	m.cam_pitch = pitch
	m.cam_dist = dist
	m.spring.spring_length = dist

func run(main, mode: String) -> void:
	m = main
	dir = OS.get_environment("SHOT_DIR")
	if dir == "":
		dir = OS.get_user_data_dir()
	m.ui.fade_rect.color.a = 0.0
	# Dialoge automatisch weiterklicken
	var auto := func():
		while true:
			await m.get_tree().create_timer(0.25).timeout
			if m.ui.dialog_active:
				m.ui.advance()
	auto.call()
	if mode == "shots":
		await shots()
	elif mode == "mech":
		await mech()
	elif mode == "story":
		await story()
	m.get_tree().quit()

func shots() -> void:
	await frames(5)
	m.ui.fade_rect.color.a = 0.0
	m.ui.card.modulate.a = 0.0
	place(m.filch, Vector3(4.5, 0, 26.0), PI)
	place(m.cat, Vector3(5.3, 0, 26.5), PI)
	cam(0.25, -0.18, 4.5)
	await frames(40)
	await shot("g1_halle")
	place(m.filch, Vector3(4.5, 0, 15.0), PI)
	cam(0.5, -0.12, 5.0)
	await frames(30)
	await shot("g2_absperrung")
	place(m.filch, Vector3(5.5, 0, -1.0), PI * 1.25)
	place(m.cat, Vector3(6.2, 0, -0.5), PI * 1.25)
	cam(-0.9, -0.15, 6.5)
	await frames(40)
	await shot("g3_bahnsteig")
	place(m.filch, Vector3(0.5, 0, -60.0), -PI / 2)
	cam(-0.6, -0.05, 7.0)
	await frames(60)
	await shot("g4_lok")
	place(m.filch, Vector3(1.0, 0, -6.0), PI / 2)
	cam(-1.3, -0.1, 2.4)
	await frames(30)
	await shot("g5_filch_nah")
	place(m.filch, Vector3(7.0, 0, -24.0), 0.3)
	cam(PI + 0.4, -0.35, 9.0)
	await frames(30)
	await shot("g6_nische")

func mech() -> void:
	await frames(5)
	m.dev_drive = true
	m.ui.card.modulate.a = 0.0
	# 1) Über die Koffer springen
	place(m.filch, Vector3(4.0, 0, 5.2), PI)
	await frames(10)
	m.filch.input_dir = Vector3(0, 0, -1)
	await m.get_tree().create_timer(0.45).timeout
	m.filch.jump()
	await m.get_tree().create_timer(1.2).timeout
	out("Sprung über Koffer: z=%.2f (soll < 2.4)" % m.filch.global_position.z)
	# 2) Kistenstapel hochziehen
	place(m.filch, Vector3(7.5, 0, -3.75), PI)
	await frames(10)
	var ok: bool = m.filch.find_ledge()
	await m.get_tree().create_timer(1.3).timeout
	out("Hochziehen: Kante gefunden=%s, y=%.2f (soll ~1.7)" % [ok, m.filch.global_position.y])
	await shot("m1_stapel")
	# 3) Katze durch die Lücke, Filch nicht
	place(m.filch, Vector3(9.25, 0, -12.8), PI)
	place(m.cat, Vector3(8.5, 0, -12.6), PI)
	m.active = m.cat
	await frames(5)
	var t0 := 0.0
	while t0 < 2.5:
		m.cat.input_dir = (Vector3(9.25, 0, -17.0) - m.cat.global_position).normalized()
		m.filch.input_dir = Vector3(0, 0, -1)
		await m.get_tree().process_frame
		t0 += m.get_process_delta_time()
	out("Katze in der Nische: z=%.2f (soll < -15)" % m.cat.global_position.z)
	out("Filch an der Lücke gestoppt: z=%.2f (soll > -14.3)" % m.filch.global_position.z)
	m.cam_yaw = PI + 0.3
	await shot("m2_luecke")

func story() -> void:
	# Ablauf mit N (überspringen) bis zum Ende durchklicken
	m.story()
	var t0 := Time.get_ticks_msec()
	var last := ""
	while not m.story_done and Time.get_ticks_msec() - t0 < 120000:
		await m.get_tree().create_timer(0.8).timeout
		var o: String = m.ui.obj_text.text
		if o != last:
			out("Aufgabe: " + o)
			last = o
		if not m.ui.dialog_active:
			m.skip_requested = true
	out("Ende erreicht: %s" % m.story_done)
	await shot("s_end")
