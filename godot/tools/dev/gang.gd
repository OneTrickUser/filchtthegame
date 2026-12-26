extends Node3D
# Gangstudio: WER=filch|katze|<leute>  V=2.5  BILDER=10  ART=gehen|sprung|schleich  OUTD=Ordner – Filmstreifen von der Seite über einen Doppelschritt
var mop: Node3D
var la: HdLantern
func _ready():
	var we := WorldEnvironment.new(); var e := Environment.new(); we.environment = e; add_child(we)
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(.3,.32,.35); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.8,.82,.9); e.ambient_light_energy = .9
	var su := DirectionalLight3D.new(); add_child(su); su.rotation = Vector3(-.8, .6, 0); su.light_energy = 1.4; su.shadow_enabled = true
	for i in range(-40, 160):
		var st := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(4, .02, .25); st.mesh = bm; st.position = Vector3(0, -.011, i * .25)
		var mt := StandardMaterial3D.new(); mt.albedo_color = Color(.36,.36,.36) if i % 2 else Color(.24,.24,.26); st.material_override = mt; add_child(st)
	var cam := Camera3D.new(); add_child(cam); cam.current = true; cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	var wer := OS.get_environment("WER"); var v := float(OS.get_environment("V")); var art := OS.get_environment("ART"); var n := int(OS.get_environment("BILDER"))
	var m: Node3D; var rig; var h := 1.8
	if wer == "katze": m = HD.norris(); add_child(m); rig = CatHD.new(m); h = .55
	elif wer == "filch": m = HD.filch(); add_child(m); rig = RigHD.new(m, "filch"); la = HdLantern.attach(m.find_child("Skeleton3D", true, false)); la.set_on(true); rig.laterne_in_hand = art != "wischen"; la.at_hip = art == "wischen"
	else: m = Leute.make(wer); add_child(m); rig = RigLeute.new(m, "npc"); h = float(m.get_meta("info").h)
	cam.size = h * 1.25
	if art == "wischen": mop = HD.mop(); m.add_child(mop)
	var dt := 1.0 / 60.0; var z := 0.0; var y := 0.0; var t := 0.0; var a: AnimCtl = m.get_meta("anim")
	await get_tree().process_frame
	if not rig is RigLeute: a.tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	get_viewport().disable_3d = true
	for i in 90:
		t += dt; z += v * dt; m.position.z = z
		if art == "schleich": rig.crouch = 1.0
		if art == "wischen": rig.mopping = true
		if art == "wischen" and mop: mop.transform = rig.mop_xf
		_an(rig, v, dt, t); await get_tree().process_frame
	var per := 1.0 / maxf(.3, float(a.tree.get("parameters/ts_%s/scale" % ("sneak" if art == "schleich" else "loco"))))
	if art == "wischen": per = TAU / 3.2
	if art == "sprung": per = 2.0 * 6.6 / 22.0 + .45
	print("Takt %.2f s je Doppelschritt, Mischung %.2f" % [per, a.b_k])
	var k := 0; var u := 0.0; var vy := 6.6 if art == "sprung" else 0.0; var land := false
	while k < n:
		if u - 0.001 + 1.0 / 120.0 >= per * k / n:
			var vorn := OS.get_environment("SICHT")
			var c: Vector3 = m.position; c.y = h * .52 + (.35 if art == "sprung" else 0.0)
			cam.position = c + (Vector3(0, .1, 5) if vorn == "vorn" else (Vector3(0, .1, -5) if vorn == "hinten" else Vector3(5, .1, 0))); cam.look_at(c)
			cam.size = h * (1.65 if art == "sprung" else 1.25)
			get_viewport().disable_3d = false
			if vorn == "hand":
				var hb := (m.find_child("Skeleton3D", true, false) as Skeleton3D); var hp: Vector3 = hb.global_transform * hb.get_bone_global_pose(hb.find_bone("wrist.R")).origin
				cam.size = .8 if mop else .45; cam.position = hp + (Vector3(.7, .5, 2.0) if mop else Vector3(-1.6, .1, 1.0)); cam.look_at(hp + (Vector3(.05, -.12, 0) if mop else Vector3(0, -.13, 0)))
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(OS.get_environment("OUTD") + "/%02d.png" % k); k += 1; get_viewport().disable_3d = true; continue
		dt = 1.0 / 60.0
		t += dt; u += dt; z += v * dt; m.position.z = z
		if art == "sprung" and not land:
			vy -= 22.0 * dt; y += vy * dt
			if y <= 0.0 and vy < 0.0: y = 0.0; land = true; vy = 0.0; rig.land()
			rig.air = not land
			rig.vy = vy
		m.position.y = y; m.position.z = z
		if mop: mop.transform = rig.mop_xf
		_an(rig, v, dt, t, y); await get_tree().process_frame
	get_tree().quit()

func _an(rig, v: float, dt: float, t: float, y := 0.0):
	if rig is Rig: rig.base_y = y
	rig.animate(v, dt, t)
	if not rig is RigLeute: rig.anim.tree.advance(dt)
