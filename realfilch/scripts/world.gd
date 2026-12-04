# Nächtlicher Burghof: Steinplatten, Mauern mit Fackeln, Arkade, Treppe, Kisten und Fässer zum Draufspringen, Brunnen
class_name World
extends Node3D

var torches: Array = []
var mats := {}
var t := 0.0

func tex_mat(name: String, uv: float, triplanar := false) -> StandardMaterial3D:
	var key := "%s_%s_%s" % [name, uv, triplanar]
	if mats.has(key):
		return mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/tex/%s_albedo.png" % name)
	m.normal_enabled = true
	m.normal_texture = load("res://assets/tex/%s_normal.png" % name)
	m.normal_scale = 1.2
	m.roughness_texture = load("res://assets/tex/%s_orm.png" % name)
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	m.ao_enabled = true
	m.ao_texture = m.roughness_texture
	m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if triplanar:
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE * uv
		m.uv1_triplanar_sharpness = 4.0
	else:
		m.uv1_scale = Vector3(uv, uv, uv)
	mats[key] = m
	return m

func box(pos: Vector3, size: Vector3, mat: Material, collide := true, rot := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation.y = rot
	add_child(mi)
	if collide:
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		sb.add_child(cs)
		mi.add_child(sb)
	return mi

func cyl(pos: Vector3, r: float, h: float, mat: Material, collide := true, seg := 24) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r; cm.bottom_radius = r; cm.height = h; cm.radial_segments = seg
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	add_child(mi)
	if collide:
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var sh := CylinderShape3D.new()
		sh.radius = r; sh.height = h
		cs.shape = sh
		sb.add_child(cs)
		mi.add_child(sb)
	return mi

func build() -> void:
	var stone := tex_mat("mauer", 0.33, true)
	var floor_m := tex_mat("boden", 0.25, true)
	floor_m.roughness = 1.0
	var wood := tex_mat("holz", 0.8, true)
	# Boden
	box(Vector3(0, -0.25, 0), Vector3(60, 0.5, 60), floor_m)
	# Mauern
	var S := 16.0
	var H := 10.0
	box(Vector3(0, H / 2, -S), Vector3(2 * S + 2, H, 2), stone)
	box(Vector3(0, H / 2, S), Vector3(2 * S + 2, H, 2), stone)
	box(Vector3(-S, H / 2, 0), Vector3(2, H, 2 * S), stone)
	box(Vector3(S, H / 2, 0), Vector3(2, H, 2 * S), stone)
	# Gesims oben
	for z in [-S + 1.1, S - 1.1]:
		box(Vector3(0, H - 0.4, z), Vector3(2 * S, 0.3, 0.5), stone, false)
	# Arkade an der Nordseite: Säulen mit Bögen (CSG)
	var arc := CSGCombiner3D.new()
	arc.use_collision = true
	add_child(arc)
	var wall := CSGBox3D.new()
	wall.size = Vector3(2 * S - 2, 4.6, 1.0)
	wall.position = Vector3(0, 2.3, -S + 4.0)
	wall.material = stone
	arc.add_child(wall)
	for i in range(-6, 7):
		var hole := CSGCylinder3D.new()
		hole.operation = CSGShape3D.OPERATION_SUBTRACTION
		hole.radius = 1.0
		hole.height = 1.2
		hole.sides = 24
		hole.rotation.x = PI / 2
		hole.position = Vector3(i * 2.4, 2.9, -S + 4.0)
		hole.material = stone
		arc.add_child(hole)
		var hb := CSGBox3D.new()
		hb.operation = CSGShape3D.OPERATION_SUBTRACTION
		hb.size = Vector3(2.0, 2.9, 1.2)
		hb.position = Vector3(i * 2.4, 1.45, -S + 4.0)
		hb.material = stone
		arc.add_child(hb)
	box(Vector3(0, 4.75, -S + 2.5), Vector3(2 * S - 2, 0.3, 4.0), stone)   # Dach der Arkade
	# Fenster mit warmem Licht
	var win := StandardMaterial3D.new()
	win.albedo_color = Color(0.1, 0.07, 0.04)
	win.emission_enabled = true
	win.emission = Color(1.0, 0.65, 0.3)
	win.emission_energy_multiplier = 0.9
	for i in range(-5, 6, 2):
		box(Vector3(i * 2.6, 7.0, S - 0.99), Vector3(0.9, 1.8, 0.05), win, false)
		box(Vector3(-S + 0.99, 6.5, i * 2.6), Vector3(0.05, 1.6, 0.8), win, false)
	# Treppe zu einer Plattform an der Ostmauer
	for k in 8:
		var h := (k + 1) * 0.2
		box(Vector3(S - 4.0, h / 2.0, 6.0 - k * 0.35), Vector3(3.0, h, 0.35), stone)
	box(Vector3(S - 4.0, 0.8, 1.4), Vector3(5.0, 1.6, 3.6), stone)
	# Kisten und Fässer
	var crates := [[Vector3(-6, 0.4, 4), 0.8, 0.3], [Vector3(-5.2, 0.4, 4.6), 0.8, -0.2], [Vector3(-5.6, 1.2, 4.3), 0.8, 0.6],
		[Vector3(5, 0.35, -5), 0.7, 0.1], [Vector3(-9, 0.45, -6), 0.9, 0.4]]
	for c in crates:
		box(c[0], Vector3.ONE * c[1], wood, true, c[2])
	for b in [Vector3(-7.2, 0.5, 3.0), Vector3(6.2, 0.5, -4.2), Vector3(6.6, 0.5, -3.3)]:
		cyl(b, 0.35, 1.0, wood)
	# Brunnen
	var well := CSGCombiner3D.new()
	well.use_collision = true
	add_child(well)
	var outer := CSGCylinder3D.new()
	outer.radius = 1.6; outer.height = 0.8; outer.sides = 32; outer.position = Vector3(2, 0.4, 2); outer.material = stone
	well.add_child(outer)
	var inner := CSGCylinder3D.new()
	inner.operation = CSGShape3D.OPERATION_SUBTRACTION
	inner.radius = 1.3; inner.height = 0.8; inner.sides = 32; inner.position = Vector3(2, 0.6, 2); inner.material = stone
	well.add_child(inner)
	var water := MeshInstance3D.new()
	var wm := CylinderMesh.new()
	wm.top_radius = 1.3; wm.bottom_radius = 1.3; wm.height = 0.02; wm.radial_segments = 32
	water.mesh = wm
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.03, 0.05, 0.06)
	wmat.roughness = 0.02
	wmat.metallic = 0.2
	water.material_override = wmat
	water.position = Vector3(2, 0.55, 2)
	add_child(water)
	# Fackeln
	var spots := [Vector3(-S + 1.05, 2.6, -6), Vector3(-S + 1.05, 2.6, 6), Vector3(S - 1.05, 2.6, -6), Vector3(S - 1.05, 3.4, 8),
		Vector3(-8, 2.6, S - 1.05), Vector3(8, 2.6, S - 1.05), Vector3(-6, 2.3, -S + 4.6), Vector3(6, 2.3, -S + 4.6)]
	for i in spots.size():
		torch(spots[i], i < 5)

func torch(p: Vector3, shadow: bool) -> void:
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.08, 0.07, 0.06)
	iron.metallic = 0.7
	iron.roughness = 0.5
	var n := Node3D.new()
	add_child(n)
	n.position = p
	var stick := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.04; sm.bottom_radius = 0.025; sm.height = 0.5
	stick.mesh = sm
	stick.material_override = iron
	n.add_child(stick)
	var fire := GPUParticles3D.new()
	fire.amount = 40
	fire.lifetime = 0.6
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 12.0
	pm.initial_velocity_min = 0.5
	pm.initial_velocity_max = 0.9
	pm.gravity = Vector3(0, 0.6, 0)
	pm.scale_min = 0.5
	pm.scale_max = 1.0
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.05
	var curve := CurveTexture.new()
	var c := Curve.new()
	c.add_point(Vector2(0, 0.6)); c.add_point(Vector2(0.3, 1.0)); c.add_point(Vector2(1, 0.0))
	curve.curve = c
	pm.scale_curve = curve
	var grad := GradientTexture1D.new()
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 0.9, 0.5, 1.0))
	g.set_color(1, Color(0.8, 0.2, 0.05, 0.0))
	grad.gradient = g
	pm.color_ramp = grad
	fire.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.16, 0.22)
	var fm := StandardMaterial3D.new()
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	fm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	fm.vertex_color_use_as_albedo = true
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fm.albedo_texture = _soft_dot()
	q.material = fm
	fire.draw_pass_1 = q
	fire.position.y = 0.3
	n.add_child(fire)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.55, 0.22)
	l.light_energy = 2.2
	l.omni_range = 9.0
	l.omni_attenuation = 1.3
	l.shadow_enabled = shadow
	l.light_size = 0.08
	l.light_volumetric_fog_energy = 2.0
	l.position = Vector3(0, 0.45, 0) + (Vector3(0, 0, 0))
	n.add_child(l)
	torches.append(l)

var _dot: Texture2D
func _soft_dot() -> Texture2D:
	if _dot:
		return _dot
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var d := Vector2(x - 31.5, y - 31.5).length() / 32.0
			var a := clampf(1.0 - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a * a))
	_dot = ImageTexture.create_from_image(img)
	return _dot

func _process(dt: float) -> void:
	t += dt
	for i in torches.size():
		var l: OmniLight3D = torches[i]
		l.light_energy = 2.2 * (0.85 + 0.1 * sin(t * 13.0 + i * 1.7) + 0.05 * sin(t * 31.0 + i))
