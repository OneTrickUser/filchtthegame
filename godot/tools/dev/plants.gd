# Pflanzen-Studio: rendert alle Pflanzen (OUTD=Ordner)
extends Node3D
func _ready() -> void:
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_SKY; e.sky = Sky.new()
	var sm := ProceduralSkyMaterial.new(); e.sky.sky_material = sm; e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.ssao_enabled = true
	we.environment = e; add_child(we)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-42, -35, 0); s.shadow_enabled = true; s.light_energy = 1.6; s.light_color = Color(1, 0.94, 0.84); s.directional_shadow_max_distance = 90; add_child(s)
	var g := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(200, 200); g.mesh = pm; g.material_override = HdMat.surf("grass", Color(0.28, 0.38, 0.16)); add_child(g)
	var x := 0.0
	for p in [["Baum_A", 5.5], ["Baum_B", 5.0], ["Baum_C", 8.5], ["Tanne_B", 7.0], ["Tanne_A", 9.0]]:
		add_child(HdPlants.make(p[0], Vector3(x, 0, 0))); add_child(HdPlants.make(p[0], Vector3(x, 0, -40), 1.0, 1.0, {"snow": 1.0})); x += p[1]
	add_child(HdPlants.make("Busch_A", Vector3(2.6, 0, 6))); add_child(HdPlants.make("Busch_B", Vector3(0.6, 0, 6)))
	for i in 3: add_child(HdPlants.make("Hecke", Vector3(4.5 + i, 0, 6)))
	var w := MeshInstance3D.new(); w.mesh = HdMat.box(Vector3(6, 7, 0.5)); w.position = Vector3(11, 3.5, 4.7); w.material_override = HdMat.surf("stone", Color(0.5, 0.42, 0.3)); add_child(w)
	add_child(HdPlants.make("Efeu_A", Vector3(10, 0, 4.96))); add_child(HdPlants.make("Efeu_B", Vector3(12.6, 0, 4.96)))
	var xf := []; for i in 900: xf.append(Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3.ONE * randf_range(0.5, 1.0)), Vector3(randf_range(-2, 8), 0, randf_range(6.8, 11))))
	add_child(HdPlants.many("Gras", xf, {}, false))
	var c := Camera3D.new(); add_child(c); c.current = true; c.fov = 55
	var i := 0
	for v in [[Vector3(14, 4, 26), Vector3(13, 6, 0)], [Vector3(5, 2.0, 13), Vector3(6, 1.6, 4)], [Vector3(14, 4, -12), Vector3(13, 6, -40)], [Vector3(1.5, 1.7, 7.5), Vector3(0, 4, 0)]]:
		c.position = v[0]; c.look_at(v[1])
		for k in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(OS.get_environment("OUTD") + "/view_%d.png" % i); i += 1
	get_tree().quit()
