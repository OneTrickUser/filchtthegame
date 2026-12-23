# Partikel-Effekte: Fackelflamme (+ Glut, Rauch), Schneefall, Atemwolke
class_name Fx
extends RefCounted

static var _soft: Texture2D
static var _flame: Texture2D

static func soft_tex() -> Texture2D:
	if _soft:
		return _soft
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var d := Vector2(x - 31.5, y - 31.5).length() / 31.5
			var a := clampf(1.0 - d, 0.0, 1.0)
			a = a * a * (3.0 - 2.0 * a)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	_soft = ImageTexture.create_from_image(img)
	return _soft

static func flame_tex() -> Texture2D:
	if _flame:
		return _flame
	var img := Image.create(64, 128, false, Image.FORMAT_RGBA8)
	for y in 128:
		for x in 64:
			var u := (x - 31.5) / 31.5
			var v := y / 127.0          # 0 oben, 1 unten
			var w := 0.25 + 0.75 * pow(v, 0.7)
			var a := clampf(1.0 - absf(u) / maxf(w, 0.01), 0.0, 1.0)
			a *= smoothstep(0.0, 0.35, v) * smoothstep(1.0, 0.8, v)
			img.set_pixel(x, y, Color(1, 1, 1, a * a))
	_flame = ImageTexture.create_from_image(img)
	return _flame

static func _ramp(cols: Array, offs: Array) -> GradientTexture1D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array(offs)
	g.colors = PackedColorArray(cols)
	var t := GradientTexture1D.new()
	t.gradient = g
	return t

static func _curve(pts: Array) -> CurveTexture:
	var c := Curve.new()
	for p in pts:
		c.add_point(p)
	var t := CurveTexture.new()
	t.curve = c
	return t

static func _billboard_mat(tex: Texture2D, additive: bool, emit := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if additive:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = tex
	m.albedo_color = Color(emit, emit, emit)
	m.disable_receive_shadows = true
	return m

static func flame() -> Node3D:
	var root := Node3D.new()
	# Flamme
	var p := GPUParticles3D.new()
	p.amount = 28
	p.lifetime = 0.45
	p.local_coords = false
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.035
	pm.direction = Vector3.UP
	pm.spread = 8.0
	pm.initial_velocity_min = 0.5
	pm.initial_velocity_max = 0.9
	pm.gravity = Vector3(0, 1.2, 0)
	pm.damping_min = 0.5
	pm.damping_max = 1.0
	pm.scale_min = 0.8
	pm.scale_max = 1.2
	pm.scale_curve = _curve([Vector2(0, 0.6), Vector2(0.25, 1.0), Vector2(1, 0.1)])
	pm.color_ramp = _ramp([Color(1.0, 0.9, 0.6, 0.0), Color(1.0, 0.72, 0.3, 1.0), Color(1.0, 0.4, 0.1, 0.8), Color(0.6, 0.12, 0.02, 0.0)], [0.0, 0.15, 0.55, 1.0])
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.6
	pm.turbulence_noise_scale = 4.0
	pm.turbulence_influence_min = 0.05
	pm.turbulence_influence_max = 0.15
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.16, 0.3)
	q.material = _billboard_mat(flame_tex(), true, 3.5)
	p.draw_pass_1 = q
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(p)
	# Glut-Funken
	var e := GPUParticles3D.new()
	e.amount = 10
	e.lifetime = 1.6
	e.local_coords = false
	var em := ParticleProcessMaterial.new()
	em.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	em.emission_sphere_radius = 0.05
	em.direction = Vector3.UP
	em.spread = 25.0
	em.initial_velocity_min = 0.6
	em.initial_velocity_max = 1.4
	em.gravity = Vector3(0, 0.4, 0)
	em.scale_min = 0.5
	em.scale_max = 1.0
	em.turbulence_enabled = true
	em.turbulence_noise_strength = 1.5
	em.color_ramp = _ramp([Color(1, 0.8, 0.4, 1), Color(1, 0.45, 0.1, 1), Color(0.6, 0.1, 0.0, 0)], [0.0, 0.5, 1.0])
	e.process_material = em
	var eq := QuadMesh.new()
	eq.size = Vector2(0.018, 0.018)
	eq.material = _billboard_mat(soft_tex(), true, 6.0)
	e.draw_pass_1 = eq
	e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(e)
	# Rauch
	var s := GPUParticles3D.new()
	s.amount = 8
	s.lifetime = 2.4
	s.local_coords = false
	s.position = Vector3(0, 0.25, 0)
	var sm := ParticleProcessMaterial.new()
	sm.direction = Vector3.UP
	sm.spread = 12.0
	sm.initial_velocity_min = 0.3
	sm.initial_velocity_max = 0.5
	sm.gravity = Vector3(0, 0.15, 0)
	sm.scale_curve = _curve([Vector2(0, 0.3), Vector2(1, 1.0)])
	sm.color_ramp = _ramp([Color(0.1, 0.09, 0.08, 0.0), Color(0.1, 0.09, 0.08, 0.35), Color(0.12, 0.12, 0.12, 0.0)], [0.0, 0.2, 1.0])
	sm.turbulence_enabled = true
	sm.turbulence_noise_strength = 0.5
	s.process_material = sm
	var sq := QuadMesh.new()
	sq.size = Vector2(0.35, 0.35)
	var smat := _billboard_mat(soft_tex(), false, 1.0)
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	sq.material = smat
	s.draw_pass_1 = sq
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(s)
	return root

static func snow() -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = 6000
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.local_coords = false
	p.visibility_aabb = AABB(Vector3(-30, -40, -30), Vector3(60, 60, 60))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(22, 1, 22)
	pm.direction = Vector3(0.15, -1, 0.05)
	pm.spread = 10.0
	pm.initial_velocity_min = 0.6
	pm.initial_velocity_max = 1.1
	pm.gravity = Vector3(0.12, -0.7, 0.04)
	pm.damping_min = 0.3
	pm.damping_max = 0.6
	pm.scale_min = 0.5
	pm.scale_max = 1.3
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.8
	pm.turbulence_noise_scale = 6.0
	pm.turbulence_influence_min = 0.05
	pm.turbulence_influence_max = 0.15
	pm.collision_mode = ParticleProcessMaterial.COLLISION_HIDE_ON_CONTACT
	pm.color = Color(0.85, 0.88, 0.95, 0.9)
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.03, 0.03)
	var m := _billboard_mat(soft_tex(), false, 1.0)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	m.albedo_color = Color(1.3, 1.3, 1.4)
	q.material = m
	p.draw_pass_1 = q
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p

static func breath() -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = 14
	p.lifetime = 1.6
	p.one_shot = true
	p.emitting = false
	p.explosiveness = 0.75
	p.local_coords = false
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 0.1, 1)
	pm.spread = 14.0
	pm.initial_velocity_min = 0.35
	pm.initial_velocity_max = 0.6
	pm.gravity = Vector3(0, 0.12, 0)
	pm.damping_min = 0.5
	pm.damping_max = 0.8
	pm.scale_curve = _curve([Vector2(0, 0.25), Vector2(1, 1.0)])
	pm.color_ramp = _ramp([Color(0.8, 0.82, 0.88, 0.0), Color(0.8, 0.82, 0.88, 0.18), Color(0.8, 0.82, 0.88, 0.0)], [0.0, 0.2, 1.0])
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.22, 0.22)
	var m := _billboard_mat(soft_tex(), false, 1.0)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	q.material = m
	p.draw_pass_1 = q
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p
