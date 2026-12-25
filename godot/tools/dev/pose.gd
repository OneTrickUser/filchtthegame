extends Node3D
# Studio für Haltungen: POSES="idle,walk,mop,…"  OUTD=Ordner
func _ready():
	var we := WorldEnvironment.new(); var e := Environment.new(); we.environment = e; add_child(we)
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(.12,.12,.14); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.6,.62,.7); e.ambient_light_energy = .5; e.tonemap_mode = Environment.TONE_MAPPER_ACES
	for l in [[Vector3(2.2,3.2,2.6),Color(1,.86,.68),9.0],[Vector3(-2.8,2.2,1.2),Color(.55,.68,1),4.0],[Vector3(-.6,2.8,-2.8),Color(.8,.88,1),8.0]]:
		var s := SpotLight3D.new(); add_child(s); s.look_at_from_position(l[0], Vector3(0,1.0,0)); s.light_color=l[1]; s.light_energy=l[2]; s.spot_range=12; s.spot_angle=38; s.shadow_enabled=true
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size=Vector2(12,12); fl.mesh=pm; var fm := StandardMaterial3D.new(); fm.albedo_color=Color(.2,.2,.21); fl.material_override=fm; add_child(fl)
	var cam := Camera3D.new(); add_child(cam); cam.fov=30; cam.current=true
	get_viewport().msaa_3d = Viewport.MSAA_4X
	for ps in OS.get_environment("POSES").split(","):
		var m := HD.filch(); add_child(m); var r := RigHD.new(m, "filch"); var mop := HD.mop(); m.add_child(mop); mop.visible = ps == "mop"
		var lan := HdLantern.attach(m.find_child("Skeleton3D", true, false)); var box: MeshInstance3D = null
		await get_tree().process_frame
		var sp := 0.0
		match ps:
			"walk": sp = 2.5
			"run": sp = 4.3
			"sneak": sp = 1.3; r.crouch = 1.0
			"mop": r.mopping = true
			"tinker": r.tinker = true
			"carry":
				r.carrying = true; box = MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(.38,.26,.28); box.mesh = bm; m.add_child(box); box.position = Vector3(0,1.05,.38)
			"sit": r.sit = 1.0; r.seat_h = 0.53
			"talk": r.talk = true
			"wand": r.idle_type = "wand"
			"look": r.head_yaw = 0.9
		lan.at_hip = r.mopping or r.carrying or r.tinker
		var cs: CoatSim = m.find_child("Mantelstoff", true, false)
		var ap: AnimationTree = r.anim.tree
		ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		for i in 70:
			if ps == "climb": r.climb_ref = {"T1": .6, "T2": .35, "k": .55}
			if ps == "air": r.air = true
			r.animate(sp, 1.0/30.0, i / 30.0); ap.advance(1.0/30.0)
			if i > 55: await get_tree().process_frame
			if mop.visible: mop.transform = r.mop_xf
		for v in [["a", Vector3(1.6,1.25,3.4)], ["b", Vector3(-2.9,1.3,1.4)]]:
			cam.look_at_from_position(v[1], Vector3(0,.9,.1))
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(OS.get_environment("OUTD")+"/"+ps+"_"+v[0]+".png")
		m.queue_free()
		await get_tree().process_frame
	get_tree().quit()
