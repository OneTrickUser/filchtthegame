extends Node3D
# Studio: LOOK=armor|filch|cat, VIEWS="name:cx,cy,cz:tx,ty,tz;..."
func _ready():
	var we := WorldEnvironment.new(); var e := Environment.new(); we.environment = e; add_child(we)
	var sky := Sky.new(); var ps := ProceduralSkyMaterial.new(); ps.sky_top_color = Color(.25,.3,.38); ps.sky_horizon_color = Color(.75,.62,.5); ps.ground_bottom_color = Color(.06,.05,.05); ps.ground_horizon_color = Color(.3,.24,.2); ps.sky_energy_multiplier=.6; sky.sky_material = ps
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(.035,.035,.04); e.sky = sky; e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; e.ambient_light_energy=.5; e.tonemap_mode = Environment.TONE_MAPPER_ACES; e.ssao_enabled = true
	for l in [[Vector3(2.2,3.2,2.6),Color(1,.86,.68),9.0],[Vector3(-2.8,2.2,1.2),Color(.55,.68,1),3.5],[Vector3(-.6,2.8,-2.8),Color(.8,.88,1),8.0]]:
		var s := SpotLight3D.new(); add_child(s); s.look_at_from_position(l[0], Vector3(0,1.0,0)); s.light_color=l[1]; s.light_energy=l[2]; s.spot_range=12; s.spot_angle=38; s.shadow_enabled=true; s.light_size=.15
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size=Vector2(12,12); fl.mesh=pm; var fm := StandardMaterial3D.new(); fm.albedo_color=Color(.09,.09,.1); fm.roughness=.8; fl.material_override=fm; add_child(fl)
	var what := OS.get_environment("LOOK")
	if what == "armor": add_child(Armor.make())
	elif what == "laterne":
		var ln: Node3D = load("res://assets/char/laterne.glb").instantiate(); add_child(ln); ln.position.y = 0.5
		for m in ln.find_children("*", "MeshInstance3D", true, false): CharMats.lantern(m)
	else:
		var n: Node3D = load("res://assets/char/%s.glb" % ("filch" if what=="filch" else "norris")).instantiate(); add_child(n)
		for m in n.find_children("*","MeshInstance3D",true,false): CharMats.apply(m)
		var ap: AnimationPlayer = n.find_children("*","AnimationPlayer",true,false)[0]; ap.play(OS.get_environment("ANIM") if OS.has_environment("ANIM") else "idle"); ap.seek(0.0, true)
		var cs = n.find_child("Mantelstoff", true, false)
		for i in 84:
			ap.advance(1.0 / 60.0)
			if cs: cs.step(1.0 / 60.0)
		ap.speed_scale=0.0
	if CharMats.eye_mat and OS.has_environment("STRAIN"): CharMats.eye_mat.set_shader_parameter("strain", OS.get_environment("STRAIN").to_float())
	var cam := Camera3D.new(); add_child(cam); cam.fov=32; cam.current=true
	get_viewport().msaa_3d = Viewport.MSAA_4X
	for v in OS.get_environment("VIEWS").split(";"):
		var p = v.split(":"); var a = p[1].split_floats(","); var b = p[2].split_floats(",")
		cam.look_at_from_position(Vector3(a[0],a[1],a[2]), Vector3(b[0],b[1],b[2]))
		for i in 8: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(OS.get_environment("OUTD")+"/"+p[0]+".png")
	get_tree().quit()
