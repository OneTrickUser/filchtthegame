extends Node3D
# Vorlagen für die Wandbilder („Frühjahrsputz“): stellt je Bild Figuren und Dinge auf und fotografiert vor Grün und Lila (Maske aus dem Unterschied).
# OUTD=Ordner [NUR=0,3]. Danach tools/make_fresken.py. Die Figuren f_* baut tools/build_people.py (liegen nicht im Spiel).
# Figur: [Name, x, y, Gier°, Haltung, Größe]; Haltung: idle_type | mopp | rede | sitz | tink. Ding: [Name, x, y, z, Gier°, {opts}]
const B := [
	{ "leute": [["f_gryf", -1.25, 0, 18, "wand", 1.0], ["f_huff", -0.42, 0, 8, "hips", 1.0], ["f_rav", 0.42, 0, -8, "talk", 1.0], ["f_sly", 1.28, 0, -20, "arms", 1.0]], "dinge": [] },
	{ "leute": [["f_gryf", -1.35, 0, -35, "scratch2", 1.0], ["f_rav", -0.55, 0, 25, "hips", 1.0], ["f_huff", 0.45, 0, -20, "rede", 1.0], ["f_sly", 1.35, 0, 40, "arms", 1.0]], "dinge": [["Ratte", -0.95, 0, 0.7, 70, { "scale": 2.0 }], ["Ratte", 0.95, 0, 0.7, -60, { "scale": 2.0 }], ["Eimer", 0.0, 0, 0.6, 0, {}], ["Fass", -1.75, 0, -0.4, 0, {}]] },
	{ "leute": [["f_gryf", -1.45, 0, 50, "rede", 1.0], ["f_huff", -0.72, 0, 40, "talk", 1.0], ["f_humble", 0.12, 0, 0, "mopp", 1.08], ["f_rav", 0.92, 0, -40, "hips", 1.0], ["f_sly", 1.55, 0, -50, "arms", 1.0]], "dinge": [["Eimer_Wasser", 0.62, 0, 0.5, 0, {}]] },
	{ "leute": [["f_sly", -0.95, 0, 50, "wand", 1.05], ["f_humble", 1.15, 0, -45, "mopp", 1.05]], "dinge": [["Toilette", 0.12, 0, 0.1, 0, { "scale": 1.15 }]] },
	{ "leute": [["peeves", 0.1, 1.12, 0, "", 0.85], ["f_gryf", -1.35, 0, 40, "scratch2", 0.95], ["f_humble", 0.95, 0, -30, "mopp", 1.05], ["f_huff", 1.62, 0, -40, "rede", 0.95]], "dinge": [["Eimer", -0.55, 0.25, 0.3, 0, {}], ["Nachttopf", -0.75, 1.05, 0.2, 40, { "size": Vector3(0.3, 0.2, 0.3) }]] },
	{ "leute": [["f_gryf", -1.2, 0, 70, "wand", 1.05], ["f_sly", 1.2, 0, -70, "wand", 1.08], ["f_humble", 0.0, 0, 0, "mopp", 0.98]], "dinge": [["Eimer_Wasser", 0.5, 0, 0.5, 0, {}]] },
	{ "leute": [["f_humble", 0.0, 0, 15, "mopp", 1.22]], "dinge": [["Eimer", 0.95, 0.30, 0.3, 20, { "scale": 1.3 }], ["Ratte", 0.95, 0.72, 0.3, -30, { "scale": 1.8 }]] },
	{ "leute": [["f_gryf", -1.45, 0, 8, "sitz", 1.0], ["f_huff", -0.75, 0, 5, "sitz", 1.0], ["f_humble", 0.0, 0.10, 0, "sitz", 1.12], ["f_rav", 0.75, 0, -5, "sitz", 1.0], ["f_sly", 1.45, 0, -8, "sitz", 1.0]], "dinge": [] },
]

func _ready() -> void:
	var we := WorldEnvironment.new()
	var e := Environment.new()
	we.environment = e
	add_child(we)
	e.background_mode = Environment.BG_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.95, 0.92, 0.88)
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	for l in [[Vector3(2.0, 3.0, 4.0), 0.75], [Vector3(-3.0, 1.5, 3.0), 0.25]]:
		var s := DirectionalLight3D.new()
		add_child(s)
		s.look_at_from_position(l[0], Vector3(0, 1, 0))
		s.light_energy = l[1]
	get_viewport().msaa_3d = Viewport.MSAA_4X
	var cam := Camera3D.new()
	add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 2.75
	cam.look_at_from_position(Vector3(0, 1.32, 6.0), Vector3(0, 1.14, 0))
	cam.current = true
	var nur := OS.get_environment("NUR")
	for i in B.size():
		if nur != "" and not (str(i) in nur.split(",")):
			continue
		var w := Node3D.new()
		add_child(w)
		for f in B[i].leute:
			_figur(w, f)
		for d in B[i].dinge:
			w.add_child(HdProps.make(d[0], Vector3(d[1], d[2], d[3]), deg_to_rad(d[4]), d[5]))
		for m in w.get_children():               # Augenpunkte für die gemalten Gesichter
			if m.has_meta("skel") and not m.has_meta("peeves"):
				var sk: Skeleton3D = m.get_meta("skel")
				var z := ""
				for b in ["eye.L", "eye.R"]:
					var kn := sk.find_bone(b)
					if kn >= 0:
						var q := cam.unproject_position(sk.global_transform * sk.get_bone_global_pose(kn).origin)
						z += " %.1f %.1f" % [q.x, q.y]
				if z != "":
					print("AUGE %d %s %.1f%s" % [i, m.get_meta("wer", "?"), rad_to_deg(m.rotation.y), z])
		for k in 3:
			await get_tree().process_frame
		for gk in 2:
			e.background_color = [Color(0, 0.6, 0), Color(0.6, 0, 0.6)][gk]
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(OS.get_environment("OUTD") + "/f%d_g%d.png" % [i, gk])
		w.queue_free()
		await get_tree().process_frame
	get_tree().quit()

func _figur(w: Node3D, f: Array) -> void:
	if f[0] == "peeves":
		var pu := Puppe.new("peeves")
		w.add_child(pu.model)
		pu.pose(Vector3(0.1, 0, 0.1), Vector3(0, 0, 0.15), [Vector3(-0.5, 0, 1.1), Vector3(-0.6, 0, -0.9)], [Vector3(-0.6, 0, 0.12), Vector3(-0.4, 0, -0.12)], [-1.1, -0.7], [1.0, 0.7])
		pu.model.position = Vector3(f[1], f[2], 0.2)
		pu.model.scale *= f[5]
		return
	var m := Leute.make(f[0])
	w.add_child(m)
	m.set_meta("wer", f[0])
	m.position = Vector3(f[1], f[2], 0)
	m.rotation.y = deg_to_rad(f[3])
	m.scale *= f[5]
	var r := RigLeute.new(m, "npc")
	var mo: Node3D = null
	match f[4]:
		"mopp":
			r.mopping = true
			mo = HD.mop()
			m.add_child(mo)
		"rede": r.talk = true
		"sitz":
			r.sit = 1.0
			r.seat_h = 0.50
		"scratch2": r.idle_type = "scratch"
		_: r.idle_type = f[4]
	var t0: float = {"wand": 0.8, "scratch2": 2.0, "scratch": 2.0, "talk": 0.7}.get(f[4], 0.4)
	for i in 50:
		r.animate(0.0, 1.0 / 30.0, t0 + i / 300.0)
		r.vorspulen(1.0 / 30.0)
	if mo:
		mo.transform = r.mop_xf
