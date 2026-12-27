# Nur für die Entwicklung: spielt Teile automatisch ab und speichert Bildschirmfotos.
# Start: godot --path . -- --dev=shots|mech|story   (Bilder landen in SHOT_DIR oder user://)
class_name DevRun
extends RefCounted

var m
var dir := ""

func out(s: String) -> void:
	print("DEV: ", s)

var schnell := false           # 3D nur kurz vor jeder Aufnahme rechnen (Software-Grafik ist langsam)
func shot(name: String) -> void:
	if DisplayServer.get_name() == "headless":      # reiner Logiktest ohne Bild
		out("shot " + name)
		return
	if schnell:
		m.get_viewport().disable_3d = false
		await frames(5)
	await RenderingServer.frame_post_draw
	m.get_viewport().get_texture().get_image().save_png(dir + "/" + name + ".png")
	m.get_viewport().disable_3d = schnell
	out("shot " + name)

# n Bilder im Abstand dt (dazwischen kein 3D, das ist mit Software-Grafik langsam)
func serie(name: String, n: int, dt: float) -> void:
	for i in n:
		m.get_viewport().disable_3d = true
		await secs(dt)
		m.get_viewport().disable_3d = false
		for q in 2:
			await m.get_tree().process_frame
		await shot("%s_%d" % [name, i])
	m.get_viewport().disable_3d = true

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
	elif mode == "follow":
		await follow_test()
	elif mode == "climb":
		await climb_test()
	elif mode == "props":
		await props_test()
	elif mode == "peek":
		await peek()
	elif mode == "cine":
		await cine_test()
	elif mode == "rooms":
		await rooms_test()
	elif mode == "ramp":
		await ramp_test()
	elif mode == "adults":
		await adults_test()
	elif mode == "armor":
		castle_mode()
		var c := Chapter1.new(m)
		c.castle = m.castle
		c.armor = m.castle.make_armor()
		m.lnode(c.armor)
		c.armor.global_position = m.castle.spots.brokenArmor + Vector3(0, 0.15, 0)
		c.armor.rotation.y = PI / 2
		place(m.filch, m.castle.spots.brokenArmor + Vector3(3.2, 0, 1.5), -PI / 2)
		m.filch.visible = false
		m.dev_drive = true
		cam(PI / 2 + 0.25, -0.3, 1.6)
		await secs(1.0)
		await shot("arm_0")
		c.collapse_armor(true)
		await secs(0.25)
		await shot("arm_1")
		await secs(1.5)
		await shot("arm_2")
		m.filch.visible = true
		place(m.filch, m.castle.spots.brokenArmor + Vector3(2.6, 0, 1.0), -PI / 2)
		m.filch.mopping = true
		cam(PI / 2 + 0.9, -0.3, 2.6)
		for q in 1:
			await secs(0.45)
			await shot("mopp_%d" % q)
		OS.kill(OS.get_process_id())
	elif mode == "duel":
		await duel_test()
	elif mode == "hitbox":
		await hitbox_test()
	elif mode == "ruf":
		await ruf_test()
	elif mode == "uw":
		await uw_test()
	elif mode == "rettung":
		await rettung_test()
	elif mode == "rundee":
		await rundee_test()
	elif mode == "rundeg":
		await rundeg_test()
	elif mode == "rundeh":
		await rundeh_test()
	elif mode == "rundei":
		await rundei_test()
	elif mode == "rundej":
		await rundej_test()
	elif mode == "rundek":
		await rundek_test()
	elif mode == "rundel":
		await rundel_test()
	elif mode == "rundem":
		await rundem_test()
	elif mode == "koop":
		await koop_test()
	elif mode == "feld":
		await feld_test()
	elif mode == "catlook":
		await catlook_test()
	elif mode == "dorf":
		await dorf_test()
	elif mode == "extras":
		await extras_test()
	elif mode == "schneespur":        # Filch und Mrs. Norris laufen über den verschneiten Hof
		m.start_game(3, 2, true)
		var vps: Viewport = m.get_viewport()
		vps.disable_3d = true
		await secs(6.0)
		for lauf in [[m.cat, Vector3(1.0, 0.1, -2.0)], [m.filch, Vector3(0.0, 0.1, -3.0)]]:
			if m.active != lauf[0]:
				m.switch_actor(lauf[0])
			place(lauf[0], lauf[1], 0.0)
			cam(PI, -0.3, 3.0)
			await secs(0.4)
			Input.action_press("move_f")
			await secs(3.4)
			Input.action_release("move_f")
		for sp in m.level_root.find_children("*", "Schneespur", true, false):
			out("Spuren: %d · %s · %s · Farbe %s · Ebene %d sichtbar %s" % [sp._nr, sp.multimesh.get_instance_transform(1), sp.wer.global_position, sp.multimesh.get_instance_color(1), sp.layers, sp.is_visible_in_tree()])
		cam(2.7, -0.7, 2.6)
		await secs(0.6)
		vps.disable_3d = false
		for q in 3:
			await m.get_tree().process_frame
		await shot("view_0")
		OS.kill(OS.get_process_id())
	elif mode == "views":
		# VIEWS="x,y,z,camyaw,pitch,dist;..."  DEV_START=ch,step
		var stv := OS.get_environment("DEV_START").split(",")
		m.start_game(int(stv[0]), int(stv[1]), true)
		# Beim Warten kein 3D zeichnen (Software-Grafik ist langsam), nur für die Bilder
		var vp3: Viewport = m.get_viewport()
		vp3.disable_3d = true
		await secs(float(OS.get_environment("VIEW_WAIT")) if OS.has_environment("VIEW_WAIT") else 6.0)
		m.dev_drive = true
		var vi := 0
		for v in OS.get_environment("VIEWS").split(";"):
			var f := v.split(",")
			var wer = m.cat if f.size() > 6 and f[6] == "k" else m.filch
			if m.active != wer:
				m.switch_actor(wer)
			place(wer, Vector3(float(f[0]), float(f[1]), float(f[2])), float(f[3]))
			if f.size() > 6 and f[6] == "l":
				m.filch.set_lantern_mode(1)
			cam(float(f[3]) + PI, float(f[4]), float(f[5]))
			await secs(1.2)
			cam(float(f[3]) + PI, float(f[4]), float(f[5]))
			vp3.disable_3d = false
			for q in 3:
				await m.get_tree().process_frame
			await shot("view_%d" % vi)
			if vi == 0 or OS.has_environment("ZAHLEN"):
				if OS.has_environment("ZAHLEN"):
					for q in 5:           # die Schatten ruhender Lampen sind nach ein paar Bildern fertig
						await m.get_tree().process_frame
				var ri := func(ty: int, w: int) -> int: return RenderingServer.viewport_get_render_info(vp3.get_viewport_rid(), ty, w)
				out("Bild: %d Aufrufe, %.2f Mio Dreiecke · Schatten: %d Aufrufe, %.2f Mio Dreiecke" % [ri.call(0, 2), ri.call(0, 1) / 1e6, ri.call(1, 2), ri.call(1, 1) / 1e6])
				if OS.get_environment("ZAHLEN") == "2":   # wer kostet die Schatten?
					var mess := func(was: String):
						for q in 3:
							await m.get_tree().process_frame
						out("   %s: Schatten %d Aufrufe, %.2f Mio" % [was, ri.call(1, 2), ri.call(1, 1) / 1e6])
					m.sun.shadow_enabled = false
					await mess.call("ohne Sonne")
					var om := []
					for l in m.level_root.find_children("*", "OmniLight3D", true, false):
						if l.shadow_enabled:
							l.shadow_enabled = false
							om.append(l)
					await mess.call("ohne %d Lampen" % om.size())
					m.sun.shadow_enabled = true
					await mess.call("nur Sonne")
					for n in m.level_root.find_children("*", "Skeleton3D", true, false):
						n.visible = false
					await mess.call("nur Sonne, ohne Figuren")
					for n in m.level_root.find_children("*", "MultiMeshInstance3D", true, false):
						n.visible = false
					await mess.call("… und ohne Mengen")
			vp3.disable_3d = true
			vi += 1
		out("fertig")
		OS.kill(OS.get_process_id())     # sofort weg: die Software-Grafik übersetzt sonst minutenlang Shader weiter
	elif mode == "portraets":
		var ks := []
		for k in m.ui.portraits:
			ks.append(k)
		var bl := Image.create(256 * 5, 256 * 3, false, Image.FORMAT_RGBA8)
		for i in ks.size():
			var im: Image = m.ui.portraits[ks[i]].get_image()
			im.convert(Image.FORMAT_RGBA8)
			bl.blit_rect(im, Rect2i(0, 0, 256, 256), Vector2i(i % 5 * 256, i / 5 * 256))
		bl.save_png(dir + "/portraets.png")
		out("fertig " + ",".join(ks))
		OS.kill(OS.get_process_id())
	elif mode == "ebenen":           # sehr hohe Netze und ihre Zuordnung
		m.start_game(3, 2, true)
		await secs(8.0)
		for n in m.level_root.find_children("*", "GeometryInstance3D", true, false):
			var bb: AABB = n.global_transform * n.get_aabb()
			if bb.size.y > 25.0 or bb.position.y < -13.5 - 27.0 and bb.end.y > -13.5:
				out("%s y %.0f … %.0f Ebene %d" % [m.level_root.get_path_to(n), bb.position.y, bb.end.y, n.layers])
	elif mode == "kamera":           # KAM="x,y,z;…": woran stößt der Kameraarm (Radius 5 m rundum)?
		var stc := OS.get_environment("DEV_START").split(",")
		m.start_game(int(stc[0]), int(stc[1]), true)
		await secs(6.0)
		for v in OS.get_environment("KAM").split(";"):
			var f := v.split(",")
			var c := Vector3(float(f[0]), float(f[1]), float(f[2]))
			place(m.filch, c, 0.0)
			await secs(1.0)
			c = m.filch.global_position + Vector3.UP * 1.55
			for i in 12:
				var r := Vector3(sin(i * TAU / 12.0), 0.15, cos(i * TAU / 12.0)) * 5.0
				var q := PhysicsRayQueryParameters3D.create(c, c + r, m.spring.collision_mask)
				var h: Dictionary = m.get_world_3d().direct_space_state.intersect_ray(q)
				out("%s %3d°: %s" % [v, i * 30, "frei" if h.is_empty() else "%.1f m %s" % [c.distance_to(h.position), str(h.collider.get_path()).right(70)]])
	elif mode == "leck":             # wächst der Speicher beim Spielen?
		var stk := OS.get_environment("DEV_START").split(",")
		m.get_viewport().disable_3d = OS.get_environment("MIT3D") == ""
		m.start_game(int(stk[0]), int(stk[1]), true)
		for i in 14:
			for q in 40:
				await m.get_tree().process_frame
			out("Speicher %d MB · Grafik %d MB (Texturen %d, Puffer %d) · Objekte %d · Knoten %d · Bilder %d" % [Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576, Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576, Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576, Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Engine.get_process_frames()])
	elif mode == "zaehlen":          # größte Dreiecksfresser je Level (geht headless nicht: dort sind Netze leer)
		var stz := OS.get_environment("DEV_START").split(",")
		m.get_viewport().disable_3d = true
		m.start_game(int(stz[0]), int(stz[1]), true)
		await secs(6.0)
		var sum := {}
		for n in m.get_tree().root.find_children("*", "GeometryInstance3D", true, false):
			var me: Mesh = null
			var c := 1
			if n is MeshInstance3D:
				me = n.mesh
			elif n is MultiMeshInstance3D and n.multimesh:
				me = n.multimesh.mesh
				c = n.multimesh.instance_count
			if me == null or not n.is_visible_in_tree():
				continue
			var t := 0
			for i in me.get_surface_count():
				var l: int = me.surface_get_array_index_len(i) if me is ArrayMesh else 0
				t += (l if l > 0 else (me.surface_get_array_len(i) if me is ArrayMesh else 300)) / 3
			var key := "%s|%s" % [me.resource_path.get_file(), me.resource_name if me.resource_name != "" else str(n.name)]
			var e: Array = sum.get(key, [0, 0, 0])
			sum[key] = [e[0] + t * c, e[1] + c, e[2] + 1]
		var ks := sum.keys()
		ks.sort_custom(func(a, b): return sum[a][0] > sum[b][0])
		var ges := 0
		for k in ks:
			ges += sum[k][0]
		out("Gesamt %.2f Mio Dreiecke, %d Netze" % [ges / 1e6, ks.size()])
		for k in ks.slice(0, 26):
			out("%8d k · %5d Stück · %4d Objekte · %s" % [sum[k][0] / 1000, sum[k][1], sum[k][2], k])
	elif mode == "skript":           # beliebiger Testablauf aus einer Datei (SKRIPT=/pfad.gd mit func lauf(m, d))
		var gs := GDScript.new()
		gs.source_code = FileAccess.get_file_as_string(OS.get_environment("SKRIPT"))
		schnell = DisplayServer.get_name() != "headless" and not OS.has_environment("LANGSAM")
		m.get_viewport().disable_3d = schnell
		if gs.reload() == OK:
			await gs.new().lauf(m, self)
		out("fertig")
		OS.kill(OS.get_process_id())
	elif mode == "ride":
		m.start_game(0, Prologue.ARRIVAL, true)
		for k in (int(OS.get_environment("BILDER")) if OS.has_environment("BILDER") else 24):
			m.get_viewport().disable_3d = true
			await secs(2.7)
			m.get_viewport().disable_3d = false
			await secs(0.3)
			await shot("ride_%02d" % k)
	elif mode == "trollcatch":
		m.start_game(2, 4, true)
		await secs(7.0)
		var trs: Array = m.get_tree().root.find_children("*", "Node3D", true, false).filter(func(n): return n is Troll)
		var T: Troll = trs[0]
		var f: Vector3 = T.global_position + Vector3(sin(T.yaw), 0, cos(T.yaw)) * 7.0
		place(m.filch, f, T.yaw + PI)
		m.filch.lantern_mode = 1
		cam(T.yaw + PI + PI + 0.6, -0.15, 5.0)
		await secs(0.5)
		T.spotted.emit()
		for k in 10:
			await secs(0.22)
			await shot("tc_%02d" % k)
		await secs(3.0)
		m.skip_task()
		var t0 := Time.get_ticks_msec()
		var k2 := 0
		while Time.get_ticks_msec() - t0 < 14000:
			await secs(0.35)
			await shot("tk_%02d" % k2)
			k2 += 1
	elif mode == "still":
		await still()
	elif mode == "levels":
		m.show_title()
		await secs(2.0)
		await shot("lv_title")
		m._on_menu("levels")
		await secs(1.0)
		await shot("lv_list")
		m._on_menu("levels_back")
		m._on_menu("settings")
		await secs(0.5)
		var sc: Array = m.ui.settings_screen.find_children("*", "ScrollContainer", true, false)
		if not sc.is_empty():
			(sc[0] as ScrollContainer).scroll_vertical = 2000
		await secs(0.5)
		await shot("lv_keys")
	elif mode == "restart":
		var flag := dir + "/restart.flag"
		if FileAccess.file_exists(flag):
			DirAccess.remove_absolute(flag)
			out("nach Neustart: boot_action=%s args=%s" % [m.boot_action, OS.get_cmdline_user_args()])
		else:
			FileAccess.open(flag, FileAccess.WRITE).store_string("1")
			out("starte neu (Checkpoint) …")
			m._restart(true)
			return
	elif mode == "lantern":
		level_mode("village")
		var f = m.filch
		out("Laterne: %s, Licht=%s" % [f.lantern != null, f.lantern_light != null])
		place(f, Vector3(10, 0, -60), PI)
		cam(PI * 0.15, -0.15, 3.2)
		for md in 3:
			f.set_lantern_mode(md)
			await secs(2.5)
			await shot("l%d" % md)
	elif mode == "title":
		m.show_title()
		await secs(4.0)
		await shot("t_title")
	elif mode == "settings":
		m.show_title()
		await secs(2.0)
		m._on_menu("settings")
		await secs(1.0)
		await shot("s_menu")
		for q in [0, 1, 2]:
			m.settings.v.quality = q
			m.settings.apply(m)
			out("Qualität %d angewendet: msaa=%d skalierung=%.2f" % [q, m.get_viewport().msaa_3d, m.get_viewport().scaling_3d_scale])
		m.settings.v.vol_music = 0.3
		m.settings.apply(m)
		out("Musik-Bus dB: %.1f" % AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Musik")))
		m._on_menu("settings_back")
		await secs(0.5)
		await shot("s_back")
	m.get_tree().quit()

# Standbilder: Level laden, freie Kameras. LEVEL=station|village|ride|castle|dusk|schloss (alles aus Kapitel 3)|fest
# CAMS="x,y,z,zielx,ziely,zielz[,fov];..."  mit „a“ davor: Höhe relativ zu den Innenräumen (Annex)
func still() -> void:
	var t0 := Time.get_ticks_msec()
	var lv := OS.get_environment("LEVEL")
	m.state = "title" if lv == "dusk" else "play"
	m.load_level("castle" if lv in ["castle", "dusk", "schloss", "fest"] else lv)
	m.state = "play"
	m.ui.show_hud(false)
	m.ui.fade_rect.color.a = 0.0
	if lv == "schloss":
		var C := Chapter3.new(m)
		var an := Annex.new()
		C.annex = an
		m.lnode(an)
		an.build(m)
		an.build_library()
		an.fill_shelf(12)
		an.castle_door_meshes()
		an.make_doors(func(): return true, func(): return true)
		var tun := Tunnels.new()
		m.lnode(tun)
		tun.setup(m, true)
		m.grounds = Grounds.new()
		m.lnode(m.grounds)
		m.grounds.build(m, OS.get_environment("SOMMER") == "")
		m.freeroam = FreeRoam.new()
		m.lnode(m.freeroam)
		m.freeroam.setup(m, an, m.grounds)
		if OS.get_environment("SKY") != "":
			m._set_sky(OS.get_environment("SKY"))
	elif lv == "fest":
		var hall := GreatHall.new()
		hall.build_feast(m.level_root)
		hall.seat(m)
	out("Level gebaut: %d ms" % (Time.get_ticks_msec() - t0))
	var vp: Viewport = m.get_viewport()
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = 1.0
	var env: Environment = m.world_env.environment
	if OS.get_environment("VOLL") == "":
		env.ssil_enabled = false
		env.ssr_enabled = false
		env.sdfgi_enabled = false
		env.volumetric_fog_enabled = false
		RenderingServer.environment_set_ssao_quality(RenderingServer.ENV_SSAO_QUALITY_LOW, true, 0.5, 2, 50, 300)
	if OS.get_environment("SPL") != "":
		m.sun.directional_shadow_split_1 = float(OS.get_environment("SPL"))
	if OS.get_environment("PAN") != "":
		m.sun.directional_shadow_pancake_size = float(OS.get_environment("PAN"))
	if OS.get_environment("NOSUN") != "":
		m.sun.visible = false
	var c := Camera3D.new()
	m.add_child(c)
	c.far = 1500.0
	for i in 5:
		await m.get_tree().physics_frame
	for i in int(OS.get_environment("VORLAUF")) if OS.get_environment("VORLAUF") != "" else 4:
		await m.get_tree().process_frame
	out("Fackeln ohne Wand: %s" % [Castle.torch_check])
	if OS.has_environment("TIERE"):      # Tiere auf die Lichtung stellen
		var k := 0
		for n in ["Einhorn", "Thestral", "Ratte", "Waldkraut"]:
			m.add_child(HdProps.make(n, Vector3(-103.0 + k * 2.2, Grounds.Y + 0.07, 62.0), 0.7, { "scale": 1.0 if k < 2 else 3.0 }))
			k += 1
	if OS.has_environment("KRAM"):       # Kleinteile in Reihen auf einer Platte (Kamera: „d…“ mit y ab 60)
		var pl := Station.new()
		pl.root = Node3D.new()
		m.lnode(pl.root)
		pl.root.global_position = Vector3(0, 460, 0)
		pl.box(Vector3(0, -0.05, 0), Vector3(8, 0.1, 6), HdMat.surf("slab", Color(0.3, 0.29, 0.27)), false)
		var nk := 0
		for n in OS.get_environment("KRAM").split(","):
			pl.prop(n, Vector3(-1.75 + (nk % 8) * 0.5, 0, -0.75 + (nk / 8) * 0.55), 0.35)
			nk += 1
		for q in [Vector3(-2, 2.2, 2.0), Vector3(2.4, 1.8, 1.0)]:
			var ol := OmniLight3D.new()
			ol.position = q
			ol.light_energy = 2.2
			ol.light_color = Color(1.0, 0.85, 0.68)
			ol.omni_range = 9.0
			ol.shadow_enabled = true
			pl.root.add_child(ol)
	if OS.has_environment("DORF"):
		m.freeroam.dorf._build()
	for q in 3:
		await m.get_tree().process_frame
	m.get_tree().paused = true
	var i := 0
	for v in OS.get_environment("CAMS").split(";"):
		var up := Annex.Y0 if v.begins_with("a") else (Grounds.Y if v.begins_with("g") else (400.0 if v.begins_with("d") else 0.0))
		var f := v.trim_prefix("a").trim_prefix("d").trim_prefix("g").trim_prefix("c").trim_prefix("e").split_floats(",")
		var p := Vector3(f[0], f[1] + up, f[2])
		c.fov = f[6] if f.size() > 6 else 65.0
		c.global_position = p
		c.look_at(Vector3(f[3], f[4] + up, f[5]))
		if v.begins_with("c") or v.begins_with("e"):      # Zugfahrt: c = im Abteil, e = Schlusseinstellung (Werte = Anteil 0..1)
			var r: TrainRide = m.level_root.get_node("TrainRide")
			if v.begins_with("c"):
				r.cars[2].ext.visible = false
				m.sun.light_energy *= 0.25
				var tf := r.compartment.global_transform
				c.global_position = tf * p
				c.look_at(tf * Vector3(f[3], f[4], f[5]))
			else:
				r.cars[2].ext.visible = true
				var es := r.end_shot(f[0])
				c.fov = es[2]
				c.global_position = es[0]
				c.look_at(es[1])
		c.current = true
		if m.grounds and OS.get_environment("FILCH") == "1":
			pass
		if OS.get_environment("FILCH") == "1":
			m.filch.global_position = Vector3(f[3], f[4] + up - 1.0, f[5])
		for k in int(OS.get_environment("FR")) if OS.get_environment("FR") != "" else (5 if i == 0 else 2):
			await frames(1)
			out("Bild %d.%d: %d ms" % [i, k, Time.get_ticks_msec() - t0])
		await shot("view_%d" % i)
		i += 1
	out("fertig: %d ms" % (Time.get_ticks_msec() - t0))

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

func walk_near(a, target: Vector3, sec: float) -> void:
	var t0 := 0.0
	while t0 < sec:
		var d: Vector3 = target - a.global_position
		d.y = 0
		if d.length() < 0.35:
			break
		a.input_dir = d.normalized()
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
	var st := OS.get_environment("DEV_START").split(",")
	if st.size() == 2:
		m.start_game(int(st[0]), int(st[1]), false)
	else:
		m.start_game(0, 0, true)
	var t0 := Time.get_ticks_msec()
	var last := ""
	var n := 0
	while not (m.story_done and m.chapter == (10 if m.JAHR7 or m.chapter == 10 else 9 if m.JAHR6 or m.chapter == 9 else 8 if m.JAHR5 or m.chapter == 8 else 7 if m.JAHR4 or m.chapter == 7 else (6 if m.JAHR3 or m.chapter == 6 else 5))) and Time.get_ticks_msec() - t0 < 2400000:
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

# Mrs. Norris folgt über die Trittsteine, ein Zwilling rennt über Stamm und Bach
func follow_test() -> void:
	level_mode("village")
	m.dev_drive = true
	m.dev_cat_follow = true
	var v: Village = m.village
	await v.fall_tree()
	place(m.filch, Vector3(13.1, 0, -86.4), PI)
	place(m.cat, Vector3(13.8, 0, -84.5), PI)
	await frames(5)
	var tr := { "wet": false }
	var pts := [Vector3(13.2, 0, -89.4), Vector3(12.7, 0, -91.0), Vector3(13.3, 0, -92.6), Vector3(13.0, 0, -97.0)]
	for pt in pts:
		await run_to(m.filch, pt, 1.6, true, tr)
	var cat_wet := false
	var t0 := 0.0
	while t0 < 8.0:
		var cp: Vector3 = m.cat.global_position
		if v.in_stream(cp) and cp.y < 0.2:
			cat_wet = true
		if t0 > 1.0 and t0 < 1.1:
			cam(PI * 0.5, -0.25, 6.0)
			await shot("f1_katze")
		await m.get_tree().process_frame
		t0 += m.get_process_delta_time()
	out("Katze: z=%.1f nass=%s (soll z<-94, nass=false)" % [m.cat.global_position.z, cat_wet])
	var fred: Npc = m.make_npc("fred", Vector3(11.0, 0, -58.0), PI)
	fred.set_solid(false)
	fred.hop = true
	fred.water = v.in_stream
	var run: Array = []
	for p in Village.PATH.slice(1):
		run.append(Vector3(p.x, 0, p.y))
	fred.go(run, 5.6)
	var max_log := 0.0
	var wet_n := 0
	t0 = 0.0
	while t0 < 14.0 and not fred.arrived():
		var fp: Vector3 = fred.position
		if Vector2(fp.x, fp.z).distance_to(Village.LOG_C) < 2.0:
			max_log = maxf(max_log, fp.y)
		if v.in_stream(fp) and fp.y < 0.12 and not fred.air:
			wet_n += 1
		await m.get_tree().process_frame
		t0 += m.get_process_delta_time()
	out("Zwilling: Stamm max y=%.2f (soll >0.85), Bodenkontakt im Wasser=%d Bilder (soll ~0), z=%.1f" % [max_log, wet_n, fred.position.z])

# Kletter-Tutorial: Filch zieht sich auf den Gepäckberg
func climb_test() -> void:
	level_mode("station")
	m.dev_drive = true
	var st: Station = m.station
	var front: Vector3 = st.spots.pile_front
	place(m.filch, front + Vector3(0, 0, 1.5), PI)
	cam(PI * 0.8, -0.2, 5.0)
	await frames(5)
	await shot("k0_berg")
	var t0 := 0.0
	while t0 < 4.0 and m.filch.global_position.y < 1.2:
		var d: Vector3 = st.spots.trunk - m.filch.global_position
		d.y = 0
		m.filch.input_dir = d.normalized()
		if m.filch.is_on_floor() and m.filch.global_position.distance_to(front) < 1.2:
			m.filch.jump()
		await m.get_tree().process_frame
		t0 += m.get_process_delta_time()
	m.filch.input_dir = Vector3.ZERO
	await secs(1.0)
	await shot("k1_oben")
	out("Klettern: y=%.2f (soll ~1.4)" % m.filch.global_position.y)

# Requisiten: Truhe tragen, Mopp, Baumkrone, Galerie-Schilder
func props_test() -> void:
	level_mode("station")
	m.dev_drive = true
	var box := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.9, 0.55, 0.5)
	box.mesh = bm
	var bx := Node3D.new()
	bx.add_child(box)
	box.position.y = 0.3
	m.level_root.add_child(bx)
	place(m.filch, Vector3(5, 0, -10), PI * 0.5)
	m.filch.carry(bx, Vector3(0, 0.6, 0.62))
	cam(PI * 0.5 + 1.2, -0.15, 3.0)
	await secs(1.5)
	await shot("p1_truhe")
	m.filch.drop_carried()
	place(m.filch, Vector3(-1.0, 0, -18), PI * 0.5)
	m.filch.mopping = true
	await secs(0.3)
	var f = m.filch
	out("Mopp: sichtbar=%s pos=%s filch=%s" % [f.mop.visible, f.mop.global_position, f.global_position])
	var sk: Skeleton3D = f.model.find_child("Skeleton3D", true, false)
	if sk:
		var L: Vector3 = f.model.to_local(sk.global_transform * sk.get_bone_global_pose(sk.find_bone("wrist.L")).origin)
		var R: Vector3 = f.model.to_local(sk.global_transform * sk.get_bone_global_pose(sk.find_bone("wrist.R")).origin)
		var mh: Vector3 = f.model.to_local(f.mop.global_position)
		var mt: Vector3 = f.model.to_local(f.mop.global_position + f.mop.global_transform.basis.y.normalized())
		var dl: float = (L - mh).cross((mt - mh).normalized()).length()
		out("Modellraum (x=Seite, y=Höhe, z=vorn): L=%s R=%s Moppkopf=%s, Abstand L-Hand zum Stiel=%.2f" % [L, R, mh, dl])
	cam(PI * 0.5 + 1.9, -0.1, 2.6)
	for i in 4:
		await secs(0.25)
		await shot("p2_mopp%d" % i)
	cam(PI * 0.5 + 0.2, -0.25, 2.6)
	await secs(0.3)
	await shot("p2_mopp_vorn")
	m.filch.mopping = false
	level_mode("village")
	await m.village.fall_tree()
	place(m.filch, Vector3(8.0, 0, -58.0), PI * 0.8)
	cam(PI * 0.8 + 0.6, -0.35, 9.0)
	await secs(1.0)
	await shot("p3_baum")
	m.state = "play"
	castle_mode()
	m.gallery.open()
	place(m.filch, Vector3(7.0, 0, -42.5), -PI / 2)
	await secs(8.0)
	place(m.filch, Vector3(12.0, 0, -42.5), -PI / 2)
	cam(-PI / 2 + 0.25, -0.1, 2.2)
	await secs(2.0)
	await shot("p4_schilder")

func _hand(f, sk: Skeleton3D, n: String) -> Vector3:
	return f.model.to_local(sk.global_transform * sk.get_bone_global_pose(sk.find_bone(n)).origin)

func peek() -> void:
	castle_mode()
	m.state = "play"
	m.cine_begin()
	var spec := OS.get_environment("PEEK")
	if spec == "":
		spec = "0,14,28>0,6,-22;0,8,6>0,6,-22;22,10,2>0,5,-20;-22,10,2>0,5,-20"
	var i := 0
	for part in spec.split(";"):
		var ab := part.split(">")
		var a := ab[0].split(",")
		var b := ab[1].split(",")
		m.cine_shot(Vector3(float(a[0]), float(a[1]), float(a[2])), Vector3(float(b[0]), float(b[1]), float(b[2])))
		await secs(1.2)
		await shot("peek%d" % i)
		i += 1

# Zwischensequenzen abspielen, alle 0,6 s ein Bild (CINE=1,2,3 wählt aus)
var _snap_on := false
var _snap_gen := 0
func _snapper(tag: String) -> void:
	var i := 0
	_snap_on = true
	_snap_gen += 1
	var gen := _snap_gen
	while _snap_on and gen == _snap_gen:
		await secs(0.6)
		if _snap_on and gen == _snap_gen:
			await shot("%s_%02d" % [tag, i])
			i += 1

func cine_test() -> void:
	var which := OS.get_environment("CINE")
	if which == "":
		which = "1,2,3"
	if "1" in which or "2" in which:
		level_mode("station")
		var P := Prologue.new(m)
		P.S = m.station.spots
		P._make_percy()
		if "1" in which:
			place(m.filch, Vector3(4.5, 0, 13.1), PI)
			place(m.cat, Vector3(3.6, 0, 13.5), PI)
			P.place_percy(Vector3(5.5, 0, 13.4), PI)
			_snapper("w")
			await P.cine_barrier()
			_snap_on = false
			out("Wand: Filch bei %s, Percy %s" % [m.filch.global_position, P.percy.global_position])
		if "2" in which:
			m.ui.fade_rect.color.a = 0.0
			place(m.filch, m.station.spots.barrier_through, PI)
			m.set_camera_behind(m.filch)
			P.place_percy(Vector3(5.5, 0, -0.8), PI)
			_snapper("k")
			await P.cine_cart()
			_snap_on = false
			out("Karren fertig")
	if "3" in which:
		castle_mode()
		m.state = "play"
		m.load_level("castle")
		place(m.filch, Vector3(0, 0, -14), 0.0)
		m.set_camera_behind(m.filch)
		var C := Chapter1.new(m)
		var hall := GreatHall.new()
		hall.build_feast(m.level_root)
		hall.seat(m)
		out("Halle: %d Figuren" % hall.npcs.size())
		_snapper("h")
		await C.cine_feast(hall)
		_snap_on = false
		out("Festessen fertig")
	await secs(1.0)
	await shot("c_end")

# Kapitel-2-Räume ansehen
func rooms_test() -> void:
	castle_mode()
	m.state = "play"
	var C := Chapter2.new(m)
	C.castle = m.castle
	C.c1 = Chapter1.new(m)
	C.annex = Annex.new()
	m.lnode(C.annex)
	C.annex.build(m)
	C.annex.fill_shelf(12)
	C._make_doors()
	var Y := Annex.Y0
	var views := [
		["r_buero", Vector3(0.6, Y, -62.2), PI, PI + 0.5, -0.3, 3.5],
		["r_kerker", Vector3(-21.0, Y, 20.0), PI, PI, -0.15, 4.5],
		["r_treppen", Vector3(20.0, Y, 16.0), PI * 0.85, PI * 0.85, -0.05, 9.0],
		["r_treppen2", Vector3(35.0, Y + 5.0, 0.0), -PI / 2, -PI / 2 + 0.3, -0.15, 7.0],
		["r_treppen3", Vector3(11.0, Y + 10.0, 2.0), PI / 2, PI / 2 + 0.5, -0.25, 8.0],
		["r_treppen4", Vector3(16.0, Y + 15.0, 22.0), PI, PI + 0.4, -0.5, 9.0],
		["r_senke", Vector3(11.5, Y, 1.0), PI, PI, -0.3, 5.0],
		["r_stock1", Vector3(12.0, Y, -16.0), PI / 2, PI / 2, -0.2, 4.0],
		["r_korridor", Vector3(0, 0, -45), PI, PI, -0.1, 4.0],
	]
	C._spawn_troll()
	for v in views:
		place(m.filch, v[1], v[2])
		cam(v[3], v[4], v[5])
		await secs(1.5)
		await shot(v[0])
		out("%s: Zone=%s Boden=%.2f" % [v[0], C.annex.zone, m.filch.global_position.y])
	# Troll aus der Nähe, bewegliche Treppe in Stellung 2
	place(m.filch, Vector3(-21.0, Y, 2.0), PI)
	cam(0.3, -0.1, 6.0)
	C.troll.watching = true
	await secs(2.0)
	await shot("r_troll")

# Treppenhaus zu Fuß: feste Treppe, dann über alle drei beweglichen Treppen bis zur Nordgalerie; danach gesperrte Stellung
func ramp_test() -> void:
	castle_mode()
	m.state = "play"
	var an := Annex.new()
	m.lnode(an)
	an.build(m)
	an.ramps_frozen = true
	m.dev_drive = true
	var Y := Annex.Y0
	place(m.filch, Vector3(25.0, Y, 0.0), PI)
	await frames(10)
	var route := [[Vector3(18.4, Y, -8.75), "Treppenfuß", 0.0], [Vector3(34.4, Y, -8.75), "feste Treppe oben", 5.0],
		[Vector3(34.2, Y, 8.5), "Ostabsatz an R1", 5.0], [Vector3(32.4, Y, 8.0), "R1 Anfang", 5.1], [Vector3(26.0, Y, 4.2), "R1 Ende", 7.5],
		[Vector3(23.0, Y, 4.0), "Südinsel", 7.5], [Vector3(21.9, Y, 4.2), "R2 unten", 7.5], [Vector3(14.0, Y, 8.1), "R2 oben", 10.0],
		[Vector3(11.0, Y, 9.0), "Westgalerie", 10.0], [Vector3(11.5, Y, 12.6), "vor R3", 10.0], [Vector3(13.6, Y, 13.5), "R3 unten", 10.2],
		[Vector3(22.6, Y, 19.4), "R3 oben", 15.0], [Vector3(22.0, Y, 22.0), "Nordgalerie", 15.0]]
	for r in route:
		await walk_near(m.filch, r[0], 14.0)
		out("%s: %s (soll y~%.1f)" % [r[1], m.filch.global_position, Y + r[2]])
	cam(PI + 0.5, -0.35, 9.0)
	await secs(0.5)
	await shot("ramp_top")
	# Osttreppe zum Ostbalkon
	place(m.filch, Vector3(34.2, Y + 5.2, -4.0), 0.0)
	await frames(10)
	await walk_near(m.filch, Vector3(36.7, Y, -3.5), 3.0)
	await walk_near(m.filch, Vector3(36.7, Y, 13.5), 10.0)
	await walk_near(m.filch, Vector3(34.0, Y, 13.4), 3.0)
	out("Ostbalkon: %s (soll y~%.1f)" % [m.filch.global_position, Y + 10.0])
	# R3 nach Osten schwenken und von dort hoch
	an._set_ramp(an.ramps[2], 1, true)
	await frames(5)
	var r3: Dictionary = an.ramps[2]
	out("R3 Spitze: %s Drehung %.3f Gate aus %s" % [r3.body.to_global(an.ramp_local(r3, 1.0)), r3.body.rotation.y, r3.gate.disabled])
	cam(-PI / 2, -0.3, 6.0)
	await secs(0.5)
	await shot("r3_east")
	await walk_near(m.filch, Vector3(32.9, Y, 13.5), 2.0)
	await walk_near(m.filch, Vector3(23.7, Y, 19.4), 10.0)
	out("R3 Ost oben: %s (soll y~%.1f)" % [m.filch.global_position, Y + 15.0])
	# Mitfahren: auf R1 stehen, Treppe schwenkt zur Nordinsel
	an._set_ramp(an.ramps[0], 0, true)
	var r1: Dictionary = an.ramps[0]
	place(m.filch, r1.body.to_global(an.ramp_local(r1, 0.6)) + Vector3(0, 0.3, 0), 0.0)
	await secs(1.0)
	var lp0: Vector3 = r1.body.to_local(m.filch.global_position)
	an.ramps_frozen = false
	r1.t = 100.0
	await secs(3.6)
	an.ramps_frozen = true
	var lp1: Vector3 = r1.body.to_local(m.filch.global_position)
	out("Mitfahren: lokal vorher %s nachher %s, Stellung %d, global %s" % [lp0, lp1, r1.i, m.filch.global_position])
	await walk_near(m.filch, r1.body.to_global(an.ramp_local(r1, 1.0)), 4.0)
	var ziel: Vector3 = [Annex.INSELN[0], Annex.INSELN[1], Annex.INSELN[3]][r1.i]
	await walk_near(m.filch, Vector3(ziel.x, Y, ziel.z), 3.0)
	out("Insel %d: %s (soll y~%.1f)" % [r1.i, m.filch.global_position, Y + ziel.y])
	# jede Treppe in jeder Stellung einmal hoch oder runter laufen
	for ri in an.ramps.size():
		var r: Dictionary = an.ramps[ri]
		for zi in r.ziele.size():
			for q in an.ramps:           # die anderen aus dem Weg
				if q != r:
					an._set_ramp(q, 0, true)
			an._set_ramp(r, zi, true)
			await frames(4)
			place(m.filch, r.body.to_global(an.ramp_local(r, 0.15)) + Vector3(0, 0.3, 0), 0.0)
			await frames(6)
			var tip: Vector3 = r.body.to_global(Vector3(-r.L - 0.6, r.rise, 0))
			await walk_near(m.filch, tip, 6.0)
			var d: float = m.filch.global_position.distance_to(tip)
			out("Treppe %d Stellung %d: Abstand %.2f %s" % [ri + 1, zi, d, "OK" if d < 1.0 else "FEHLER %s soll %s" % [m.filch.global_position, tip]])
	# Fallschaden: von der Nordgalerie-Höhe in die Tiefe
	m.hp = 100.0
	place(m.filch, Vector3(18.0, Y + 15.2, 0.0), 0.0)
	await secs(2.5)
	out("Sturz 15 m: y=%.2f Leben %.0f (soll ~55, kein Hochteleportieren)" % [m.filch.global_position.y, m.hp])
	await shot("ramp_locked")

# Erwachsene nebeneinander (Arme, Requisiten)
func adults_test() -> void:
	castle_mode()
	m.state = "play"
	var files := ["g_hagrid", "g_mcgonagall", "g_dumbledore", "g_snape", "s1"]
	var ns := []
	for i in files.size():
		var n: Npc = m.make_npc(files[i], Vector3(-3.2 + i * 1.6, 0, 6.0), 0.0, "student" if files[i] == "s1" else "adult")
		n.look_target = null
		ns.append(n)
	place(m.filch, Vector3(0, 0, 10.5), PI)
	m.filch.visible = false
	m.dev_drive = true
	m.cam_dist = 7.0
	cam(0.0, -0.05, 2.0)
	await secs(1.5)
	await shot("ad_front")
	place(m.filch, Vector3(4.5, 0, 6.0), PI)
	cam(PI / 2, -0.05, 2.0)
	await secs(1.0)
	await shot("ad_side")
	ns[0].go([Vector3(-4, 0, 0)], 1.4)
	ns[1].go([Vector3(-2, 0, 0)], 1.4)
	await secs(1.2)
	await shot("ad_walk")

# Kollisionstest: Kordel, Felsturm, Portal, Hoftür, Kerkertür (headless-fähig, Ausgabe per out)
func _go(a, target: Vector3, sec: float, jump_at := -1.0) -> void:
	var t0 := 0.0
	while t0 < sec:
		var d: Vector3 = target - a.global_position
		d.y = 0
		if d.length() < 0.25:
			break
		a.input_dir = d.normalized()
		if jump_at > 0.0 and d.length() < jump_at and a.is_on_floor():
			a.jump()
		await m.get_tree().process_frame
		t0 += m.get_process_delta_time()
	a.input_dir = Vector3.ZERO

func hitbox_test() -> void:
	m.start_game(3, 1, true)
	await secs(6.0)
	m.dev_drive = true
	var f = m.filch
	m.chapter_ref._mushroom_spots()
	await frames(3)
	place(f, Vector3(0.0, -30, -4.0), -PI / 2)
	await frames(5)
	await _go(f, Vector3(-6.0, -30, -4.0), 3.0)
	out("Kordel ohne Sprung: x=%.2f (soll > -3)" % f.global_position.x)
	place(f, Vector3(-1.0, -30, -4.0), -PI / 2)
	await frames(5)
	await _go(f, Vector3(-6.0, -30, -4.0), 3.0, 3.6)
	out("Kordel mit Sprung: x=%.2f (soll < -3.2)" % f.global_position.x)
	var Yg := Grounds.Y
	place(f, Vector3(-47.0, Yg, 54.0), -0.6)
	await frames(5)
	for e in [[-49.0, 56.0], [-50.6, 58.4], [-52.9, 59.6], [-55.2, 61.0], [-57.4, 63.0]]:
		await _go(f, Vector3(e[0], Yg, e[1]), 2.5, 2.2)
		await secs(0.4)
		out("Turm Stufe (%.1f,%.1f): pos=(%.1f, h=%.2f, %.1f)" % [e[0], e[1], f.global_position.x, f.global_position.y - Yg, f.global_position.z])
	place(f, Vector3(0.0, Yg, -38.0), PI)
	await frames(5)
	await _go(f, Vector3(0.0, Yg, -47.0), 4.0)
	out("Portal: z=%.2f h=%.2f (soll z>-44.6, h~0.6)" % [f.global_position.z, f.global_position.y - Yg])
	place(f, Vector3(3.0, Yg, -38.0), PI)
	await frames(5)
	await _go(f, Vector3(4.0, Yg, -46.0), 4.0)
	out("Pilaster: z=%.2f (soll > -44.1)" % f.global_position.z)
	place(f, Vector3(-4.0, 0, 16.0), 0.0)
	await frames(5)
	await _go(f, Vector3(-4.0, 0, 22.0), 3.0)
	out("Hoftür: z=%.2f" % f.global_position.z)
	place(f, Vector3(-0.5, 0, -50.0), -PI / 2)
	await frames(5)
	await _go(f, Vector3(-5.0, 0, -50.0), 3.0)
	out("Kerkertür: x=%.2f (soll > -3.3)" % f.global_position.x)
	var an = m.chapter_ref.annex
	m.add_item("rezept", 1); m.add_item("zwielichtpilz", 2)
	an.special_brew = { "name": "Besänftigungstrank", "needs": { "rezept": 1, "hornpulver": 1, "zwielichtpilz": 3 },
		"names": { "rezept": "Rezeptseite", "hornpulver": "Hornpulver", "zwielichtpilz": "Zwielichtpilze" }, "brew": func(): pass }
	place(f, Vector3(2.0, -40, -64.6), PI)
	await frames(5)
	an._use_station("brauen", Vector3(2.0, -40, -65.0), "Am Kessel brauen")
	await secs(1.0)
	await shot("kessel")
	m.get_tree().quit()

# Duellierclub: Bot spielt (fängt, wirft auf freie Bahn), dann absichtlich 3 Fehler
func _tap(action: String) -> void:
	Input.action_press(action)
	await frames(2)
	Input.action_release(action)

func _find_it(label: String):
	for it in m.interactables:
		if typeof(it.label) == TYPE_STRING and it.label == label:
			return it
	return null

func ruf_test() -> void:
	m.start_game(3, 1, true)
	await secs(6.0)
	m.dev_drive = false
	var r: Ruf = m.ruf
	if m.crowd == null:
		m.chapter_ref._day()
		await secs(3.0)
	# 1) Lehrerkontrolle
	m.add_item("drachenblut", 1)
	var teacher = null
	for n in m.crowd.npcs:
		if n.teacher and n.file == "g_quirrell":
			teacher = n
	out("Quirrell da: %s" % (teacher != null))
	var a0: float = m.ansehen
	for k in 6:
		if not m.items.has("drachenblut"):
			break
		r._check_cool.clear()
		var tp: Vector3 = teacher.npc.global_position
		m.place_actor(m.filch, tp + Vector3(1.2, 0, 0), -PI / 2)
		m.set_camera_behind(m.filch)
		await secs(1.0)
		if k == 0:
			await shot("ruf_check")
		await secs(3.0)
	out("Kontrolle: Phiole weg=%s Ansehen %.1f -> %.1f" % [not m.items.has("drachenblut"), a0, m.ansehen])
	# 2) Schublade
	m.add_item("stinkbombe", 2); m.add_item("ring", 1)
	out("eingelagert: %d · Schublade: %s" % [r.store_all(), r.lager_text().replace("\n", " | ")])
	# 3) Einbruch
	r.schueler = 5.0
	m.sickel = 20
	for k in 8:
		var before := r.einbrueche.size()
		await r._break_in()
		if r.einbrueche.size() > before:
			break
	out("Einbrüche: %s · Sickel %d · Schublade: %s" % [str(r.einbrueche), m.sickel, r.lager_text().replace("\n", " | ")])
	# 4) Tarnumhang
	m.add_item("tarnumhang", 2)
	r.use_cloak()
	await secs(1.0)
	m.place_actor(m.filch, m.filch.global_position, 0.0)
	await shot("ruf_cloak")
	out("Umhang aktiv %.1f · Rest %d" % [r.cloak_t, int(m.items.get("tarnumhang", 0))])
	r.cloak_t = 0.05
	await secs(0.5)
	# 5) Fundsache
	var it = _find_it("Schnüffeln … Fundsache!")
	out("Fundsache-Interaktion: %s" % (it != null))
	if it:
		it.on_done.call()
		var s0 := r.schueler
		var l0: float = m.ansehen
		m.freeroam._deliver_lost()
		out("Fund abgegeben: Schüler %.1f->%.1f Lehrer %.1f->%.1f gute Taten %d" % [s0, r.schueler, l0, m.ansehen, r.gute_taten])
	# 6) Schultaschen
	it = _find_it("In den Schultaschen wühlen")
	out("Taschen-Interaktion: %s" % (it != null))
	if it:
		var s1 := r.schueler
		it.on_done.call()
		out("Taschen: Schüler %.1f->%.1f Items %s" % [s1, r.schueler, str(m.items)])
	# 7) verbotene Fundstücke
	for lb in ["Knurrendes Buch schnappen", "Phiole stibitzen", "Socke klauen"]:
		out("%s: %s" % [lb, _find_it(lb) != null])
	# 8) Büro mit Schublade
	m.place_actor(m.filch, Vector3(0.5, Annex.Y0, -61.0), -PI * 0.75)
	m.set_camera_behind(m.filch)
	m.cam_dist = 2.5
	await secs(2.0)
	await shot("ruf_drawer")
	m.journal.open("misc")
	await secs(3.0)
	await shot("ruf_journal")
	m.journal.close()

func _pick_seq(a: Array) -> void:
	for i in a:
		await secs(2.5)
		m.ui.choice_made.emit(i)

func _pick(i: int) -> void:
	await secs(0.8)
	m.ui.choice_made.emit(i)
	await secs(0.4)

func uw_test() -> void:
	m.start_game(3, 1, true)
	await secs(6.0)
	m.dev_drive = false
	var fr: FreeRoam = m.freeroam
	var uw: Unterwelt = fr.uw
	var r: Ruf = m.ruf
	m.add_item("stinkbombe", 3); m.add_item("kracher", 1)
	var tp := Unterwelt.PEEVES_TALK + Vector3(0, Annex.Y0, 0)
	m.place_actor(m.filch, tp + Vector3(1.2, 0, 1.0), -PI * 0.75)
	m.set_camera_behind(m.filch)
	m.level_root.get_node("Annex")._update_zone()
	await secs(2.0)
	await shot("uw_peeves")
	uw._peeves()
	await secs(1.0)
	await shot("uw_peeves_menu")
	for k in 3:
		await _pick(0)
	out("Peeves nach 3 Stinkbomben: %.1f · Lehrer %.1f" % [r.peeves, m.ansehen])
	await _pick(1)          # Kracher? nein: [Kracher, Schmiere, Tschüss] -> Schmiere
	out("Schmiere: guard %.0f traitor %s peeves %.1f" % [r.peeves_guard, r.peeves_traitor, r.peeves])
	# Nacht: der Mann am Bootshaus
	fr.set_daytime(false)
	await secs(2.0)
	out("Händler da: %s" % (uw.dealer != null and is_instance_valid(uw.dealer)))
	m.place_actor(m.filch, Vector3(66.6, Grounds.Y, 58.8), 0.0)
	m.set_camera_behind(m.filch)
	await secs(3.0)
	await shot("uw_dealer")
	m.add_item("ring", 1); r.lager["socke"] = 1
	r.unterwelt = 30.0
	m.sickel = 5
	uw._dealer(fr)
	await secs(1.0)
	await shot("uw_dealer_menu")
	await _pick(0)
	out("Nach Verkauf: Sickel %d Unterwelt %.1f Tasche %s Schrank %s" % [m.sickel, r.unterwelt, str(m.items), str(r.lager)])
	await _pick(4)
	out("Gekauft: %s Sickel %d" % [str(m.items), m.sickel])
	await _pick(-1)
	m.journal.open("katze")
	await secs(2.0)
	await shot("uw_journal")
	m.journal.close()

func rettung_test() -> void:
	m.start_game(3, 1, true)
	await secs(6.0)
	m.dev_drive = false
	var fr: FreeRoam = m.freeroam
	var rt: Rettung = fr.rt
	var r: Ruf = m.ruf
	if m.crowd == null:
		fr.set_daytime(true)
		await secs(3.0)
	# Briefe
	m.add_item("briefpapier", 1)
	r.schueler = 80.0
	rt._desk()
	await secs(1.0)
	await shot("rt_desk")
	await _pick(0)          # Brief auf Papier
	out("Brief: Rettung %d · Briefe %d" % [r.rettung, int(r.wege.get("letters", 0))])
	await _pick(0)          # (kein Brief mehr heute) -> Petition aufsetzen
	out("Petition: %s" % str(r.wege.get("petition", -1)))
	await _pick(0)          # Kampagne
	await secs(6.0)
	out("Kampagne: Rettung %d" % r.rettung)
	await _pick(-1)
	# Petition: alle Unterschriften
	var signs := 0
	for k in 3:
		for it in m.interactables.duplicate():
			if typeof(it.label) == TYPE_STRING and it.label == "Petition unterschreiben lassen":
				it.on_done.call()
				signs += 1
		m.day_done.clear()
	out("Unterschriften: %d (Versuche %d)" % [int(r.wege.petition), signs])
	r.wege["petition"] = Rettung.PETITION_GOAL
	await rt._teachers()
	out("Petition abgegeben: Rettung %d" % r.rettung)
	# Ratten
	m.add_item("ratten", 1)
	for n in m.crowd.npcs:
		if n.teacher and is_instance_valid(n.npc):
			n.npc.global_position = Vector3(30, 0, 30)   # Lehrer weg
	m.place_actor(m.filch, Rettung.RAT_SPOT + Vector3(1.5, 0, 0), -PI / 2)
	m.set_camera_behind(m.filch)
	rt._release_rats()
	await secs(2.0)
	await shot("rt_rats")
	for e in rt.rats.duplicate():
		if rt.rats.size() > 1:
			rt._catch(e)
	await secs(1.0)
	out("Ratten übrig %d, gefangen %d" % [rt.rats.size(), int(r.wege.caught)])
	rt._catch(rt.rats[0])
	out("Ratten fertig: Rettung %d" % r.rettung)
	# Hagrid
	await rt._hagrid()
	m.add_item("drachenblut", 1)
	await rt._hagrid()
	out("Hagrid: Stufe %d · Rettung %d" % [int(r.wege.hagrid), r.rettung])
	# Erpressung
	m.add_item("akte", 1)
	r.unterwelt = 45.0
	out("Erpressung möglich: %s" % rt.can_blackmail())
	await rt.blackmail()
	out("Nach Erpressung: Rettung %d · Log %d Einträge" % [r.rettung, r.rescue_log.size()])
	m.journal.open("katze")
	await secs(2.0)
	await shot("rt_journal")
	m.journal.close()

func rundee_test() -> void:
	m.start_game(3, 1, true)
	await secs(6.0)
	m.dev_drive = false
	var fr: FreeRoam = m.freeroam
	var r: Ruf = m.ruf
	if m.crowd == null:
		fr.set_daytime(true)
		await secs(3.0)
	# Schlafsaal: Katze vor die Klappe, durch, Koffer
	m.switch_actor(m.cat)
	m.place_actor(m.cat, Vector3(16.0, Annex.Y0 + 15.0, 22.6), 0.0)
	m.place_actor(m.filch, Vector3(18.0, Annex.Y0 + 15.0, 21.5), 0.0)
	m.set_camera_behind(m.cat)
	await secs(2.0)
	await shot("e_flap_out")
	var it = _find_it("Durch die Katzenklappe")
	out("Klappe außen: %s" % (it != null))
	if it:
		await it.on_done.call()
	await secs(1.5)
	out("Katze im Schlafsaal: zone=%s pos=%s" % [m.level_root.get_node("Annex").zone_of(m.cat.global_position), str(m.cat.global_position)])
	await shot("e_dorm")
	m.cam_yaw = PI + 0.6
	m.cam_dist = 5.0
	await secs(1.0)
	await shot("e_dorm2")
	var n := 0
	for k in m.interactables.duplicate():
		if typeof(k.label) == TYPE_STRING and k.label.begins_with("Koffer durchwühlen"):
			n += 1
			if n <= 2:
				k.on_done.call()
	out("Koffer: %d · Items %s · Schüler %.1f" % [n, str(m.items), r.schueler])
	m.switch_actor(m.filch)
	# Troll
	out("Troll-Funde: %s %s" % [_find_it("Was ist das da unter dem Waschbecken …?") != null, _find_it("Holzsplitter aufheben") != null])
	m.place_actor(m.filch, Vector3(26.5, Annex.Y0, -19.5), PI * 0.6)
	m.set_camera_behind(m.filch)
	m.level_root.get_node("Annex")._update_zone()
	await secs(2.0)
	await shot("e_troll")
	# Peeves-Chaos
	var l0: int = m.crowd.litter.size()
	await fr.uw.chaos()
	await secs(1.0)
	out("Chaos: Müll %d -> %d" % [l0, m.crowd.litter.size()])
	# Anhörung: zu wenig, dann genug
	r.rettung = 40
	await r.hearing()
	out("Urteil 1: %s Tag %d Fehl %d" % [str(r.wege.get("urteil", "")), r.hearing_day(), int(r.wege.get("fehlurteile", 0))])
	r.rettung = 104
	await r.hearing()
	out("Urteil 2: %s perk %s" % [str(r.wege.get("urteil", "")), m.perks.has("norris_bleibt")])

func rundeg_test() -> void:
	m.start_game(3, 1, true)
	await secs(6.0)
	m.dev_drive = false
	var fr: FreeRoam = m.freeroam
	var r: Ruf = m.ruf
	if m.crowd == null:
		fr.set_daytime(true)
		await secs(3.0)
	var kk: Kleinkram = fr.kk
	out("Fallen: %d · Karten-Interacts: %d · Kürbis: %s" % [kk.traps.size(), _count_it("Sammelkarte aufheben"), _find_it("Kürbis ernten (Hagrid merkt das nicht)") != null])
	# Stolperdraht: Filch läuft drüber
	var tr: Dictionary = kk.traps[0]
	var c: Vector3 = (tr.a + tr.b) * 0.5
	m.place_actor(m.filch, c + Vector3(0, 0.05, 0), 0.0)
	m.set_camera_behind(m.filch)
	await secs(2.5)
	await shot("g_trip")
	out("Nach Draht: Fallen %d · Puste %.2f · Ansehen %.1f" % [kk.traps.size(), m.stamina, m.ansehen])
	# Katze entdeckt Draht 2
	var tr2: Dictionary = kk.traps[0]
	var c2: Vector3 = (tr2.a + tr2.b) * 0.5
	m.switch_actor(m.cat)
	m.place_actor(m.cat, c2 + Vector3(1.5, 0.05, 0), 0.0)
	m.set_camera_behind(m.cat)
	await secs(1.5)
	await shot("g_glow")
	out("Draht gesehen: %s" % tr2.seen)
	m.switch_actor(m.filch)
	m.place_actor(m.filch, c2 + Vector3(0, 0.05, 1.2), 0.0)
	await secs(0.5)
	tr2.it.on_done.call()
	out("Entschärft: Fallen %d · Items %s" % [kk.traps.size(), str(m.items)])
	# Kürbis + Saft
	var ki = _find_it("Kürbis ernten (Hagrid merkt das nicht)")
	if ki:
		ki.on_done.call()
	kk.press_juice()
	m.stamina = 0.0
	await secs(0.5)
	out("Saft: Puste %.2f · Saft übrig %d · juice_t %.0f" % [m.stamina, int(m.items.get("kuerbissaft", 0)), kk.juice_t])
	# Öl
	m.ui.obj_panel.visible = false
	r.oil = 0.5
	m.filch.set_lantern_mode(0)
	await secs(1.0)
	out("Öl leer: Laterne-Modus %d · Öl %.1f" % [m.filch.lantern_mode, r.oil])
	kk.add_oil(100.0, "Test")
	# Karten einsammeln
	for k in m.interactables.duplicate():
		if typeof(k.label) == TYPE_STRING and k.label == "Sammelkarte aufheben":
			k.on_done.call()
			await secs(0.2)
	await secs(4.5)
	out("Karten: %d · Sickel %d" % [kk.cards_found(), m.sickel])
	m.journal.open("misc")
	out("journal offen")
	await secs(1.0)
	out("nach secs")
	await shot("g_journal")
	m.journal.close()
	# Stolpern mit Umfallen
	var tr3: Dictionary = kk.traps[0]
	m.place_actor(m.filch, (tr3.a + tr3.b) * 0.5 + Vector3(0, 0.05, 0), 0.0)
	await secs(0.8)
	await shot("g_fall")
	await secs(3.0)
	out("wieder auf: frozen %s lock %s" % [m.filch.frozen, m.control_lock])
	# Bohnen-Benny + Spuckrohr
	m.items["bohne"] = 20
	m.place_actor(m.filch, Kleinkram.BENNY_POS + Vector3(0, 0.05, 2.2), PI)
	m.set_camera_behind(m.filch)
	await secs(1.5)
	await shot("h_benny")
	var bi = _find_it("Mit Bohnen-Benny handeln")
	out("Benny: %s" % (bi != null))
	if bi:
		_pick_seq([1, 3, 4])
		await bi.on_done.call()
	await secs(1.0)
	out("nach Gerücht+Essen: Bohnen %d" % int(m.items.get("bohne", 0)))
	m.perks["spuckrohr"] = true
	var tgt = null
	for n in m.crowd.npcs:
		if is_instance_valid(n.npc) and not n.adult:
			tgt = n; break
	var tp: Vector3 = tgt.npc.global_position
	var dir := Vector3(0, 0, 3.0)
	m.place_actor(m.filch, tp + dir, PI)
	await secs(0.3)
	out("fwd %s zum Ziel %s" % [str(m.filch.forward()), str((tp - m.filch.global_position).normalized())])
	m.set_camera_behind(m.filch)
	var s0: float = m.ruf.schueler
	await fr.kk.spit()
	await secs(0.3)
	await shot("h_spit")
	out("Spuck: Schüler %.1f -> %.1f" % [s0, m.ruf.schueler])

func rundeh_test() -> void:
	m.start_game(3, 1, true)
	await secs(6.0)
	m.dev_drive = false
	var fr: FreeRoam = m.freeroam
	if m.crowd == null:
		fr.set_daytime(true)
	await secs(3.0)
	if OS.has_environment("DREAM_ONLY"):
		m.control_lock = true
		await m.ui.fade(1.0, 0.3)
		fr.kk.dream_len = 9.0
		_dream_poke()
		await fr.kk.dream()
		await _dream_after()
		return
	m.items["bohne"] = 20
	m.place_actor(m.filch, Kleinkram.BENNY_POS + Vector3(0, 0.05, 2.4), PI)
	m.set_camera_behind(m.filch)
	await secs(1.5)
	await shot("h_benny")
	var bi = _find_it("Mit Bohnen-Benny handeln")
	out("Benny: %s" % (bi != null))
	if bi:
		_pick_seq([0, 1, 4, 5])
		await bi.on_done.call()
	await secs(1.0)
	out("nach Handel: Bohnen %d · Saft %d" % [int(m.items.get("bohne", 0)), int(m.items.get("kuerbissaft", 0))])
	# Albtraum
	m.control_lock = true
	await m.ui.fade(1.0, 0.3)
	_dream_poke()
	await fr.kk.dream()
	await _dream_after()

func _dream_poke() -> void:
	await secs(4.0)
	await shot("h_dream")
	var lit := _count_it("Müll aufheben")
	var k := 0
	for it in m.interactables.duplicate():
		if typeof(it.label) == TYPE_STRING and it.label == "Müll aufheben" and k < 3:
			it.on_done.call(); k += 1
	out("Traum-Müll: %d -> %d" % [lit, _count_it("Müll aufheben")])

func _dream_after() -> void:
	await m.ui.fade(0.0, 0.3)
	out("Traum vorbei: Müll %d · lock %s" % [_count_it("Müll aufheben"), m.control_lock])

func rundei_test() -> void:
	m.start_game(3, 1, true)
	await secs(6.0)
	m.dev_drive = false
	var fr: FreeRoam = m.freeroam
	# Büro einrichten
	m.sickel = 100
	_pick_seq([0, 0, 0, 0])
	await fr.buero.menu()
	await secs(4.0)
	out("Büro: %d Stück · schick %s · Rettung %d · Sickel %d" % [fr.buero.owned(), fr.buero.fancy(), m.ruf.rettung, m.sickel])
	m.place_actor(m.filch, Vector3(0.0, Annex.Y0, -60.2), PI)
	m.set_camera_behind(m.filch)
	m.cam_dist = 3.5
	await secs(1.5)
	await shot("i_office")
	m.place_actor(m.filch, Vector3(-0.5, Annex.Y0, -65.5), 0.0)
	m.set_camera_behind(m.filch)
	await secs(1.0)
	await shot("i_office2")
	# Peeves-Endkampf
	m.ruf.wege["boss_active"] = true
	fr.boss.spawn()
	m.place_actor(m.filch, Vector3(24.0, Annex.Y0 + 15.0, 20.3), 0.0)
	m.set_camera_behind(m.filch)
	m.level_root.get_node("Annex")._update_zone()
	await secs(1.5)
	await shot("i_boss0")
	var bi = _find_it("Peeves stellen: Halsband her!")
	out("Boss-Interact: %s" % (bi != null))
	if bi:
		await bi.on_done.call()
	await secs(2.0)
	m.perks["spuckrohr"] = true
	m.items["bohne"] = 5
	for i in 4:
		var sp: Vector3 = PeevesBoss.SPOTS[fr.boss.spot] + Vector3(0, Annex.Y0, 0)
		m.place_actor(m.filch, sp + Vector3(0, 0.05, -2.0), 0.0)
		m.set_camera_behind(m.filch)
		m.level_root.get_node("Annex")._update_zone()
		await secs(2.5)
		if i == 1:
			await fr.kk.spit()
			out("Betäubt: %.1f" % fr.boss.stun)
		await shot("i_boss%d" % (i + 1))
		var it = _find_it("Peeves schnappen!")
		out("Treffer %d: interact %s spot %d stamina %.2f" % [i + 1, it != null, fr.boss.spot, m.stamina])
		if it:
			m.remove_interact(it)
			await it.on_done.call()
		await secs(2.0)
	await secs(5.0)
	out("Boss: aktiv %s fertig %s Rettung %d Peeves %.0f" % [fr.boss.active, m.ruf.wege.get("boss_done", false), m.ruf.rettung, m.ruf.peeves])

func rundej_test() -> void:
	m.start_game(3, 1, true)
	await secs(6.0)
	m.dev_drive = false
	var fr: FreeRoam = m.freeroam
	m.day = 3
	if not m.dark_level:
		fr.set_daytime(false)
	else:
		fr.refresh_day()
	await secs(2.0)
	var wd: Wald = fr.wald
	out("Gatter: %s · Kräuter %d · Einhorn %s · Strafarbeit %s" % [_find_it("In den Verbotenen Wald") != null, _count_it("Waldkräuter pflücken"), wd.unicorn.visible, _find_it("Strafarbeit: zwei Schüler in den Wald führen") != null])
	# Strafarbeit starten
	m.place_actor(m.filch, Grounds.ENTRY + Vector3(0, 0.05, 2.0), PI)
	var si = _find_it("Strafarbeit: zwei Schüler in den Wald führen")
	if si:
		await si.on_done.call()
	await secs(1.0)
	# zum Gatter laufen (teleportieren), Schüler folgen
	m.place_actor(m.filch, Grounds.FOREST_GATE + Vector3(3.0, 0.05, 0), -PI / 2)
	m.set_camera_behind(m.filch)
	await secs(4.0)
	await shot("j_gate")
	var gi = _find_it("In den Verbotenen Wald")
	if gi:
		await wd._go(true)
	await secs(2.5)
	out("Drin: inside %s · Kinder-Abstand %s" % [wd.inside, str(wd.duty.kids.map(func(k): return snappedf(k.npc.global_position.distance_to(m.filch.global_position), 0.1)))])
	await shot("j_inside")
	for p in Wald.PATH:
		var q: Vector3 = wd.W(p.x, p.y)
		q.y = m.ground_at(q.x, q.z, q.y + 1.0) + 0.05
		m.place_actor(m.filch, q, -PI / 2)
		await secs(3.0)
	m.set_camera_behind(m.filch)
	await secs(3.0)
	await shot("j_clearing")
	out("Phase %s · Abstände %s" % [wd.duty.phase, str(wd.duty.kids.map(func(k): return snappedf(k.npc.global_position.distance_to(m.filch.global_position), 0.1)))])
	# Flucht simulieren und einfangen
	var k: Dictionary = wd.duty.kids[0]
	wd.duty.flee_cd = 0.0
	wd.duty.phase = "zurueck"
	await secs(3.0)
	var runner = null
	for kk in wd.duty.kids:
		if kk.flee:
			runner = kk
	out("Flucht: %s" % (runner != null))
	if runner:
		m.place_actor(m.filch, runner.npc.global_position + Vector3(1.0, 0.05, 0), 0.0)
		await secs(1.0)
		out("eingefangen: %s" % (not runner.flee))
	# zurück
	var rp := Wald.PATH.duplicate()
	rp.reverse()
	for p in rp:
		var q: Vector3 = wd.W(p.x, p.y)
		q.y = m.ground_at(q.x, q.z, q.y + 1.0) + 0.05
		m.place_actor(m.filch, q, PI / 2)
		await secs(3.0)
	await wd._go(false)
	await secs(3.0)
	m.place_actor(m.filch, Grounds.FOREST_GATE + Vector3(4.0, 0.05, 0), PI / 2)
	await secs(3.0)
	out("Strafarbeit vorbei: %s · Rettung %d · Kräuter %d" % [wd.duty.is_empty(), m.ruf.rettung, int(m.items.get("waldkraut", 0))])
	# Spinne + Einhorn
	await wd._go(true)
	var np: Vector3 = wd.W(Wald.NEST.x + 9.0, Wald.NEST.z)
	np.y = m.ground_at(np.x, np.z, np.y + 1.0) + 0.05
	m.place_actor(m.filch, np, -PI / 2)
	m.set_camera_behind(m.filch)
	await secs(1.0)
	m.place_actor(m.filch, np + Vector3(-2.5, 0, 0), -PI / 2)
	await secs(1.2)
	await shot("j_spider")
	out("Spinne: Puste %.2f" % m.stamina)
	var up: Vector3 = wd.W(Wald.UNICORN.x + 3.0, Wald.UNICORN.z + 3.0)
	up.y = m.ground_at(up.x, up.z, up.y + 1.0) + 0.05
	m.switch_actor(m.cat)
	m.place_actor(m.cat, up, -PI * 0.75)
	m.place_actor(m.filch, up + Vector3(4, 0, 4), 0.0)
	m.set_camera_behind(m.cat)
	await secs(1.5)
	await shot("j_unicorn")
	var ui_ = _find_it("Ganz leise anschleichen …")
	if ui_:
		ui_.on_done.call()
	await secs(4.0)
	out("Einhornhaar: %d" % int(m.items.get("einhornhaar", 0)))
	m.toggle_map()
	await secs(0.5)
	out("Karte offen im Wald: %s" % m.map_view.is_open)

func rundek_test() -> void:
	m.start_game(3, 1, true)
	await secs(6.0)
	m.dev_drive = false
	var fr: FreeRoam = m.freeroam
	m.day = 5
	m.items["trank_schulrat"] = 1
	if not m.dark_level:
		fr.set_daytime(false)
	else:
		fr.refresh_day()
	await secs(2.0)
	# Mrs. Norris Nahaufnahme
	m.switch_actor(m.cat)
	m.place_actor(m.cat, Vector3(0.0, Annex.Y0 + 0.05, -62.0), 0.6)
	m.level_root.get_node("Annex")._update_zone()
	m.cam_dist = 2.0
	m.cam_pitch = -0.12
	for k in 3:
		m.cam_yaw = m.cat.yaw + [0.0, 1.2, 2.4][k]
		await secs(1.2)
		await shot("k_cat%d" % k)
	m.cam_dist = 4.4
	m.cam_pitch = -0.25
	m.switch_actor(m.filch)
	out("Rezept am Kessel: %s" % fr.annex.special_brew.get("name", "-"))
	# Wald: Spinne weglocken
	var wd: Wald = fr.wald
	await wd._go(true)
	await secs(1.0)
	out("Gift-Interact: %s" % (_find_it("Giftbeutel aus dem Netz zupfen") != null))
	var fp: Vector3 = wd.W(Wald.NEST.x + 11.0, Wald.NEST.z)
	fp.y = m.ground_at(fp.x, fp.z, fp.y + 1.0) + 0.05
	m.place_actor(m.filch, fp, -PI / 2)
	m.filch.set_lantern_mode(0)
	m.set_camera_behind(m.filch)
	await secs(5.0)
	out("gelockt: %s · weg vom Nest: %s" % [wd._lured, wd._spider_away()])
	await shot("k_lure")
	m.switch_actor(m.cat)
	var cp: Vector3 = wd.W(Wald.NEST.x + 1.5, Wald.NEST.z + 1.0)
	cp.y = m.ground_at(cp.x, cp.z, cp.y + 1.0) + 0.05
	m.place_actor(m.cat, cp, PI)
	m.set_camera_behind(m.cat)
	await secs(1.0)
	await shot("k_nest")
	var gi = _find_it("Giftbeutel aus dem Netz zupfen")
	out("Gift cond: %s" % (gi != null and gi.cond.call()))
	if gi:
		m.remove_interact(gi)
		gi.on_done.call()
	await secs(9.0)
	out("Spinnengift %d · Puste %.2f · gelockt %s" % [int(m.items.get("spinnengift", 0)), m.stamina, wd._lured])
	m.switch_actor(m.filch)
	await wd._go(false)
	# Trank 2
	m.add_item("trollzahn", 1); m.add_item("waldkraut", 4)
	fr.kk.setup_brew()
	out("Rezept jetzt: %s · fehlt %s" % [fr.annex.special_brew.get("name", "-"), str(fr.annex._special_missing())])
	var cb: Callable = fr.annex.special_brew.brew
	fr.annex.special_brew = {}
	await cb.call()
	await secs(1.0)
	out("Trank2: Tränke %d · trank2 %s · Rettung %d · Rezept nun %s" % [int(m.items.get("trank_schulrat", 0)), m.ruf.wege.get("trank2", false), m.ruf.rettung, fr.annex.special_brew.get("name", "-")])
	# Peeves-Sieg → Schleim, Einhorn → Trank 3
	await fr.boss._win()
	await secs(3.0)
	m.add_item("einhornhaar", 1)
	fr.kk.setup_brew()
	out("Schleim %d · fehlt %s" % [int(m.items.get("poltergeist_schleim", 0)), str(fr.annex._special_missing())])
	cb = fr.annex.special_brew.brew
	fr.annex.special_brew = {}
	await cb.call()
	await secs(1.0)
	out("Trank3: Tränke %d · Rezept nun '%s'" % [int(m.items.get("trank_schulrat", 0)), fr.annex.special_brew.get("name", "-")])
	out(m.journal._quest_text().substr(0, 900))
	m.journal.open("quest")
	await secs(1.5)
	await shot("k_journal")

func rundel_test() -> void:
	m.start_game(3, 1, true)
	await secs(6.0)
	m.dev_drive = false
	var fr: FreeRoam = m.freeroam
	m.day = 4
	m.ruf.schueler = 10.0
	m.day_done = {}
	out("Halle fällig: %s" % fr.halle.due())
	var hl: Halle = fr.halle
	var done := { "v": false }
	var run := func():
		await hl.evening()
		done.v = true
	run.call()
	var shots := 0
	while not hl.fighting and not done.v:
		await secs(2.0)
		if hl.hall and shots < 3:
			shots += 1
			await shot("l_hall%d" % shots)
	out("Essensschlacht: %s · Flecken %d" % [hl.fighting, hl.splats.size()])
	await secs(4.0)
	await shot("l_fight0")
	for s in hl.splats.duplicate():
		if s.it != null:
			m.place_actor(m.filch, s.it.pos + Vector3(0.6, 0.05, 0), 0.0)
			await secs(1.0)
			var it = s.it
			m.remove_interact(it)
			it.on_done.call()
	await secs(1.0)
	await shot("l_fight1")
	out("geputzt %d · Treffer %d · fighting %s" % [hl.cleaned, hl.hits, hl.fighting])
	var w := 0
	while not done.v and w < 60:
		await secs(1.0)
		w += 1
	out("Halle fertig: %s · Halle weg %s · Filch y %.1f · Rettung %d" % [done.v, hl.hall == null, m.filch.global_position.y, m.ruf.rettung])
	await shot("l_back")
	# Katze bei Tageslicht im Hof
	fr.set_daytime(true)
	await secs(2.0)
	m.switch_actor(m.cat)
	m.place_actor(m.cat, Vector3(-2.0, 0.05, 8.0), 0.3)
	m.place_actor(m.filch, Vector3(1.5, 0.05, 6.0), 0.0)
	m.cam_dist = 2.2
	m.cam_pitch = -0.1
	for k in 2:
		m.cam_yaw = m.cat.yaw + [0.3, 1.4][k]
		await secs(1.2)
		await shot("l_cat%d" % k)

func rundem_test() -> void:
	m.start_game(3, 1, true)
	await secs(6.0)
	m.dev_drive = false
	var fr: FreeRoam = m.freeroam
	m.day = 5
	if m.dark_level:
		fr.set_daytime(true)
		m.day = 5
	fr.refresh_day()
	await secs(2.0)
	var vs: Verschwoerung = fr.vs
	var ci = _find_it("Riss in der Wand untersuchen")
	out("Riss: %s" % (ci != null))
	m.place_actor(m.filch, Verschwoerung.CRACK + Vector3(1.6, 0.05, 0), -PI / 2)
	m.set_camera_behind(m.filch)
	await secs(1.5)
	await shot("m_crack")
	if ci:
		m.remove_interact(ci)
		await ci.on_done.call()
	out("Stufe %d · Fährte %s" % [vs.stage(), _find_it("Fährte aufnehmen (Haaröl …)") != null])
	m.switch_actor(m.cat)
	for i in 4:
		var ti = _find_it("Fährte aufnehmen (Haaröl …)")
		if ti == null:
			ti = _find_it("Hinter der Rüstung kratzen")
		if ti == null:
			break
		m.place_actor(m.cat, ti.pos + Vector3(0.5, 0.05, 0.5), 0.0)
		m.set_camera_behind(m.cat)
		await secs(1.0)
		if i == 0:
			await shot("m_trail")
		m.remove_interact(ti)
		await ti.on_done.call()
		await secs(0.5)
	out("Stufe %d · Brief %d" % [vs.stage(), int(m.items.get("vs_brief", 0))])
	m.switch_actor(m.filch)
	fr.set_daytime(false)
	await secs(2.0)
	out("Lucius da: %s" % (vs.lucius != null))
	# erst erwischen lassen (Laterne an)
	m.filch.set_lantern_mode(0)
	m.place_actor(m.filch, Verschwoerung.SAW_AT + Vector3(-1.5, 0.05, 6.0), PI)
	m.set_camera_behind(m.filch)
	var w := 0
	while vs.lucius != null and not vs._spotted and w < 20:
		await secs(1.0)
		w += 1
	await shot("m_caught")
	out("erwischt: %s · fail %d" % [vs._spotted, int(m.ruf.wege.get("vs_fail", -1))])
	await secs(8.0)
	# nächste Nacht: leise beobachten
	m.ruf.wege["vs_fail"] = -1
	fr.refresh_day()
	await secs(1.0)
	m.filch.set_lantern_mode(1)
	m.sneak_on = true
	m.place_actor(m.filch, Verschwoerung.SAW_AT + Vector3(-1.5, 0.05, 7.0), PI)
	m.set_camera_behind(m.filch)
	w = 0
	while vs.stage() == 2 and not vs._spotted and w < 40:
		await secs(1.0)
		w += 1
		if w == 3:
			await shot("m_watch")
	out("Stufe %d · watch %.1f · erwischt %s" % [vs.stage(), vs.watch, vs._spotted])
	await secs(6.0)
	_pick(0)
	await vs.decide()
	await secs(2.0)
	out("Ergebnis %s · Stufe %d · Rettung %d" % [m.ruf.wege.get("vs_res", "-"), vs.stage(), m.ruf.rettung])
	out(m.journal._quest_text().substr(0, 1200))

func koop_test() -> void:
	m.start_game(3, 1, true)
	await secs(6.0)
	m.dev_drive = false
	m.settings.v["koop"] = true
	m.place_actor(m.filch, Vector3(0.0, 0.05, 6.0), PI)
	m.place_actor(m.cat, Vector3(0.8, 0.05, 6.0), PI)
	m.set_camera_behind(m.filch)
	m.koop.fake = { "x": 0.0, "y": -1.0, "buttons": [JOY_BUTTON_RIGHT_SHOULDER] }
	var c0: Vector3 = m.cat.global_position
	await secs(2.5)
	out("Koop an: %s · Katze lief %.1f m · Filch bewegt %.1f" % [m.koop.on(), m.cat.global_position.distance_to(c0), m.filch.global_position.distance_to(Vector3(0.0, 0.05, 6.0))])
	m.koop.fake = { "x": 0.0, "y": 0.0, "buttons": [] }
	await secs(0.5)
	var done := { "v": false }
	m.add_interact({ "pos": m.cat.global_position + Vector3(0.3, 0, 0), "r": 1.5, "who": "cat", "hold": 1.0, "label": "Testding beschnuppern", "extra": true,
		"on_done": func(): done.v = true })
	await secs(0.5)
	await shot("koop0")
	out("Label: %s '%s'" % [m.koop.label.visible, m.koop.label.text])
	m.koop.fake = { "x": 0.0, "y": 0.0, "buttons": [JOY_BUTTON_X] }
	await secs(2.0)
	out("Katzen-Aktion per Gamepad: %s" % done.v)
	m.koop.fake = { "x": 0.0, "y": 0.0, "buttons": [] }
	m.place_actor(m.cat, m.filch.global_position + Vector3(40, 0, 0), 0.0)
	await secs(0.5)
	out("Leine: Abstand %.1f" % m.cat.global_position.distance_to(m.filch.global_position))
	m.settings.v["koop"] = false
	m.koop.fake = {}
	# Verschwörung: Entscheidung
	for pick in [0, 1, 2]:
		m.ruf.wege["vs"] = 3
		var r0: int = m.ruf.rettung
		_pick(pick)
		await m.freeroam.vs.decide()
		await secs(1.0)
		out("Wahl %d: %s · Rettung +%d · Stufe %d" % [pick, m.ruf.wege.get("vs_res", "-"), m.ruf.rettung - r0, m.freeroam.vs.stage()])
	m.ruf.wege["vs"] = 3
	out("Schreibtisch-Option: %s" % m.freeroam.vs.desk_option())

func feld_test() -> void:
	m.start_game(3, 1, true)
	await secs(6.0)
	m.dev_drive = false
	var fr: FreeRoam = m.freeroam
	m.day = 2
	if m.dark_level:
		fr.set_daytime(true)
	else:
		fr.set_daytime(false)
		fr.set_daytime(true)
	await secs(1.5)
	out("Tag %d · Spieltag %s · Sachen %d · Tor %s" % [m.day, fr.feld.match_day(), fr.feld.left, _find_it("Zum Quidditch-Feld") != null])
	await fr.feld._go(true)
	await secs(4.0)
	await shot("f_in")
	var s0: int = m.sickel
	var labels := []
	for e in Feld.STUFF:
		labels.append(e[0])
	for k in 20:
		var it = null
		for x in m.interactables:
			if typeof(x.label) == TYPE_STRING and labels.has(x.label):
				it = x
				break
		if it == null:
			break
		m.place_actor(m.filch, it.pos + Vector3(0.5, 0.05, 0), 0.0)
		await secs(0.3)
		if k == 0:
			m.set_camera_behind(m.filch)
			await secs(1.0)
			await shot("f_litter")
		m.remove_interact(it)
		it.on_done.call()
	await secs(1.0)
	out("übrig %d · Sickel +%d · erledigt %s" % [fr.feld.left, m.sickel - s0, m.day_done.has("tribuene")])
	await fr.feld._go(false)
	await secs(1.0)
	out("zurück: x %.1f" % m.filch.global_position.x)

func catlook_test() -> void:
	m.start_game(3, 1, true)
	await secs(6.0)
	m.dev_drive = false
	if m.dark_level:
		m.freeroam.set_daytime(true)
	await secs(1.5)
	m.switch_actor(m.cat)
	m.place_actor(m.cat, Vector3(-2.0, 0.05, 8.0), 0.3)
	m.place_actor(m.filch, Vector3(1.5, 0.05, 6.0), 0.0)
	m.cam_dist = 2.2
	m.cam_pitch = -0.1
	for k in 3:
		m.cam_yaw = m.cat.yaw + [0.3, 1.4, 2.8][k]
		await secs(1.2)
		await shot("c_cat%d" % k)
	m.cam_dist = 4.4
	m.cam_pitch = -0.25
	m.switch_actor(m.filch)
	m.settings.v["koop"] = true
	m.place_actor(m.filch, Vector3(0.0, 0.05, 6.0), PI)
	m.place_actor(m.cat, Vector3(0.8, 0.05, 6.0), PI)
	m.set_camera_behind(m.filch)
	m.koop.fake = { "x": 0.6, "y": -0.8, "buttons": [] }
	await secs(2.5)
	m.koop.fake = { "x": 0.0, "y": 0.0, "buttons": [] }
	await secs(1.0)
	await shot("c_koop")
	out("Abstand Katze %.1f" % m.cat.global_position.distance_to(m.filch.global_position))
	m.settings.v["koop"] = false
	m.koop.fake = {}

func dorf_test() -> void:
	m.start_game(3, 1, true)
	await secs(6.0)
	m.dev_drive = false
	var fr: FreeRoam = m.freeroam
	m.day = 4
	if m.dark_level:
		fr.set_daytime(true)
	await secs(1.5)
	var dorf: Dorf = fr.dorf
	m.place_actor(m.filch, Dorf.STATUE + Vector3(-1.6, 0.05, 1.5), PI * 0.75)
	m.set_camera_behind(m.filch)
	await secs(1.5)
	await shot("d_statue")
	var si = _find_it("An der buckligen Hexe schnuppern (Luftzug?)")
	out("Schnupper-Interact: %s" % (si != null))
	if si:
		m.remove_interact(si)
		await si.on_done.call()
	var gi = _find_it("„Dissendium!“ – Geheimgang nach Hogsmeade")
	out("Gang bekannt %s · Interact %s" % [dorf.known(), gi != null])
	m.sickel = 40
	m.conf = 6
	m.conf_carried = 0
	if gi:
		m.remove_interact(gi)
		await gi.on_done.call()
	await secs(2.0)
	out("im Dorf: %s · y %.0f" % [dorf.inside, m.filch.global_position.y])
	await shot("d_street")
	m.place_actor(m.filch, Dorf.AT + Vector3(0, 0.05, -18.0), PI)
	m.set_camera_behind(m.filch)
	await secs(1.5)
	await shot("d_street2")
	for e in [["Drei Besen", 0], ["Zonkos Scherzartikelladen", 0], ["Eulenpost", 0], ["Derwisch & Banges", 1], ["Honigtopf", 0]]:
		var s0: int = m.sickel
		var r0: int = m.ruf.rettung
		_pick(e[1])
		await dorf._shop(e[0])
		await secs(0.5)
		out("%s: Sickel %+d · Rettung %+d · Schloss %d · Lager %d" % [e[0], m.sickel - s0, m.ruf.rettung - r0, m.ruf.schloss, m.stored_conf()])
	_pick(1)
	await dorf._shop("Drei Besen")
	var bi = _find_it("Zurück durch den Geheimgang")
	out("Rückweg: %s" % (bi != null))
	if bi:
		m.remove_interact(bi)
		await bi.on_done.call()
	await secs(1.5)
	out("zurück: im Dorf %s · Pos %s" % [dorf.inside, str(m.filch.global_position.snapped(Vector3.ONE * 0.1))])

func extras_test() -> void:
	m.start_game(3, 1, true)
	await secs(6.0)
	m.dev_drive = false
	var fr: FreeRoam = m.freeroam
	m.day = 4
	if not m.dark_level:
		fr.set_daytime(false)
	else:
		fr.refresh_day()
	await secs(1.5)
	var ex: Extras = fr.ex
	out("Pärchen: %d · Thestral %s" % [ex.couples.size(), ex.thestral != null])
	if ex.couples.size() >= 2:
		var c0: Dictionary = ex.couples[0]
		m.filch.set_lantern_mode(1)
		m.sneak_on = true
		m.place_actor(m.filch, c0.pos + Vector3(0, 0.05, 6.0), 0.0)
		m.set_camera_behind(m.filch)
		m.level_root.get_node("Annex")._update_zone()
		await secs(2.0)
		await shot("e_couple")
		out("nach 6 m: geflohen %s" % c0.fled)
		m.place_actor(m.filch, c0.pos + Vector3(0, 0.05, 2.0), 0.0)
		await secs(8.0)
		out("Paar 1 erwischt: %s" % c0.caught)
		var c1: Dictionary = ex.couples[1]
		m.sneak_on = false
		m.filch.set_lantern_mode(0)
		m.place_actor(m.filch, c1.pos + Vector3(0, 0.05, 7.0), 0.0)
		m.level_root.get_node("Annex")._update_zone()
		await secs(2.0)
		out("Paar 2 (laut): geflohen %s" % c1.fled)
	# Thestral
	if ex.thestral:
		await fr.wald._go(true)
		var tp: Vector3 = ex.thestral.global_position
		m.switch_actor(m.cat)
		m.place_actor(m.cat, tp + Vector3(1.5, 0.3, -3.0), 0.0)
		m.place_actor(m.filch, tp + Vector3(3.0, 0.3, -4.0), 0.0)
		m.set_camera_behind(m.cat)
		await secs(1.5)
		await shot("e_thestral")
		out("Thestral sichtbar als Katze: %s" % ex.thestral.visible)
		m.switch_actor(m.filch)
		await secs(0.5)
		out("… als Filch: %s" % ex.thestral.visible)
		var ti = _find_it("Das unsichtbare Ding anschnurren")
		if ti:
			m.remove_interact(ti)
			ti.on_done.call()
		await secs(4.0)
		out("Thestralhaar %d" % int(m.items.get("thestralhaar", 0)))
		await fr.wald._go(false)
	# Schneeballschlacht (Tag 7 = 5*1+2)
	m.day = 6
	fr.set_daytime(true)
	await secs(1.5)
	out("Tag %d · Schnee %s" % [m.day, not ex.snow.is_empty()])
	if not ex.snow.is_empty():
		m.place_actor(m.filch, Extras.SNOW_AT + Vector3(0, 0.05, 12.0), 0.0)
		m.set_camera_behind(m.filch)
		await secs(6.0)
		await shot("e_snow")
		out("Schneeball läuft %s · Treffer %d" % [ex.snow.on, ex.snow.hits])
		for k in ex.snow.kids.duplicate():
			if is_instance_valid(k.npc):
				m.place_actor(m.filch, k.npc.global_position + Vector3(1.0, 0.05, 0), 0.0)
				await secs(1.0)
		await secs(2.0)
		out("Schnee vorbei: %s · erledigt %s" % [ex.snow.is_empty(), m.day_done.has("schnee")])

func _count_it(label: String) -> int:
	var n := 0
	for k in m.interactables:
		if typeof(k.label) == TYPE_STRING and k.label == label:
			n += 1
	return n

func duel_test() -> void:
	m.start_game(3, 1, true)
	await secs(6.0)
	m.dev_drive = false
	var d: Duel = m.freeroam.duel
	m.place_actor(m.filch, d.W(45.2, 0, 21.0), PI / 2)
	await secs(1.0)
	await shot("duel_room")
	m.perks["duel_intro"] = true
	d.start()
	await secs(1.5)
	await shot("duel_real")
	var acts := 0
	var shot_f := false
	var t0 := Time.get_ticks_msec()
	while acts < 40 and Time.get_ticks_msec() - t0 < 900000:
		if d.phase == "in" and d.dur - d.pt < 0.1:
			if d.lane == 3:
				Input.action_press("move_b")
				while d.phase == "in":
					await frames(1)
				Input.action_release("move_b")
			else:
				await _tap(["move_l", "move_f", "move_r"][d.lane])
			acts += 1
		elif d.phase == "hold":
			await frames(10)
			var free := (d.lid_lane + 1) % 3
			await _tap(["move_l", "move_f", "move_r"][free])
		if d.fantasy and not shot_f and d.phase == "in" and d.pt > 0.2:
			shot_f = true
			await shot("duel_fantasy")
		await frames(1)
	out("Duell: Punkte %d, Combo %d, Fantasie gesehen %s" % [d.score, d.combo, shot_f])
	# jetzt nichts mehr drücken -> 3 Fehler
	t0 = Time.get_ticks_msec()
	while d.playing and Time.get_ticks_msec() - t0 < 300000:
		await secs(1.0)
		out("phase=%s pt=%.2f dur=%.2f lane=%d err=%d fps=%d" % [d.phase, d.pt, d.dur, d.lane, d.errors, Engine.get_frames_per_second()])
	await secs(1.0)
	await shot("duel_end")
	await secs(4.0)
	out("Duell Ende: best=%d flummi=%s sickel=%d" % [int(m.perks.get("duel_best", 0)), m.perks.has("flummi"), m.sickel])
	await shot("duel_after")
	m.get_tree().quit()
