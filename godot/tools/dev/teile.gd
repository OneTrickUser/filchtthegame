extends Node3D
# Studio für Requisiten: TEILE="Name1,Name2" → OUTD/view_<i>.png (aus HdProps, Kamera passt sich an)
func _ready() -> void:
	var we := WorldEnvironment.new(); var e := Environment.new(); we.environment = e; add_child(we)
	var sky := Sky.new(); var pm := ProceduralSkyMaterial.new(); sky.sky_material = pm; pm.sky_top_color = Color(0.35, 0.45, 0.6); pm.sky_horizon_color = Color(0.75, 0.75, 0.72); pm.ground_bottom_color = Color(0.2, 0.18, 0.16); pm.ground_horizon_color = Color(0.6, 0.58, 0.55)
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.30, 0.31, 0.33); e.sky = sky; e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; e.ambient_light_energy = 0.7; e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var so := DirectionalLight3D.new(); so.rotation = Vector3(-0.8, 0.7, 0); so.light_energy = 1.9; so.shadow_enabled = true; add_child(so)
	var cam := Camera3D.new(); cam.fov = 30; add_child(cam); cam.make_current()
	var i := 0
	for z in OS.get_environment("TEILE").split(","):
		var a: PackedStringArray = z.split(":"); var gier := a[1].to_float() if a.size() > 1 else 0.6
		var n := HdProps.make(a[0], Vector3.ZERO); add_child(n)
		for s in n.mesh.get_surface_count():
			var m = n.get_active_material(s)
			if a.size() > 2 and m is ShaderMaterial: m.set_shader_parameter("k1", a[2].to_float()); m.set_shader_parameter("welle", a[3].to_float() if a.size() > 3 else 0.0)
		var b: AABB = n.get_aabb(); var c := b.get_center(); var r := b.size.length() * 0.5
		cam.position = c + Vector3(sin(gier), 0.25, cos(gier)).normalized() * r * (4.0 if a.size() < 3 else 4.6); cam.look_at(c)
		for k in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(OS.get_environment("OUTD") + "/view_%d.png" % i); i += 1; n.queue_free()
	get_tree().quit()
