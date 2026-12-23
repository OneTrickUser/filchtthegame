# Materialien der Figuren: ersetzt die glTF-Materialien nach Namen durch PBR-Stoffe (Poly Haven, CC0),
# Haut mit Lichtstreuung unter der Oberfläche, Haare mit Alpha-Antialiasing.
class_name CharMats
extends RefCounted

static var _cache := {}

static func _tex(name: String, kind: String) -> Texture2D:
	var p := "res://assets/tex/%s/%s_%s_1k.jpg" % [name, name, kind]
	return load(p) if ResourceLoader.exists(p) else null

static func _fabric(key: String, tex: String, tint: Color, uv: float, rough := 1.0, nstrength := 1.0) -> StandardMaterial3D:
	if _cache.has(key):
		return _cache[key]
	var m := StandardMaterial3D.new()
	m.resource_name = key
	var d := _tex(tex, "diff")
	if d:
		m.albedo_texture = d
	m.albedo_color = tint
	var n := _tex(tex, "nor_gl")
	if n:
		m.normal_enabled = true
		m.normal_texture = n
		m.normal_scale = nstrength
	var a := _tex(tex, "arm")
	if a:
		m.roughness_texture = a
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		m.ao_enabled = true
		m.ao_texture = a
		m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		m.ao_light_affect = 0.6
	m.roughness = rough
	m.uv1_scale = Vector3(uv, uv, 1)
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = false
	m.rim_enabled = true
	m.rim = 0.25
	m.rim_tint = 0.6
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_cache[key] = m
	return m

static func fur(shells: int) -> Material:
	var sh: Shader = load("res://shaders/fur.gdshader")
	var base := ShaderMaterial.new()
	base.shader = sh
	base.set_shader_parameter("shell", 0.0)
	var prev := base
	for k in shells:
		var m := ShaderMaterial.new()
		m.shader = sh
		m.set_shader_parameter("shell", float(k + 1) / float(shells))
		prev.next_pass = m
		prev = m
	return base

static func apply(mi: MeshInstance3D) -> void:
	var mesh := mi.mesh
	if mesh == null:
		return
	for i in mesh.get_surface_count():
		var src := mesh.surface_get_material(i)
		if src == null:
			continue
		var nm := src.resource_name
		var m: Material = null
		match nm:
			"Mantel":
				m = _fabric("Mantel", "poly_wool_herringbone", Color(0.52, 0.42, 0.32), 1.0, 1.0, 1.5)
			"Schal":
				m = _fabric("Schal", "wool_boucle", Color(0.62, 0.22, 0.18), 1.6, 1.0, 1.4)
			"Hose":
				m = _fabric("Hose", "velour_velvet", Color(0.26, 0.24, 0.23), 1.2, 1.0, 0.8)
			"Stiefel", "Leder":
				var sm := (src as StandardMaterial3D).duplicate() as StandardMaterial3D
				var n := _tex("brown_leather", "nor_gl")
				if n:
					sm.normal_enabled = true
					sm.normal_texture = n
				sm.vertex_color_use_as_albedo = true
				sm.roughness = 0.5 if nm == "Leder" else 0.7
				m = sm
			"Haut":
				var sm := (src as StandardMaterial3D).duplicate() as StandardMaterial3D
				sm.subsurf_scatter_enabled = true
				sm.subsurf_scatter_strength = 0.4
				sm.subsurf_scatter_skin_mode = true
				sm.vertex_color_use_as_albedo = false
				sm.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
				m = sm
			"Haare":
				var sm := (src as StandardMaterial3D).duplicate() as StandardMaterial3D
				sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				sm.alpha_scissor_threshold = 0.35
				sm.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE
				sm.cull_mode = BaseMaterial3D.CULL_DISABLED
				sm.albedo_color = Color(0.72, 0.7, 0.68)
				sm.roughness = 0.72
				sm.metallic_specular = 0.3
				sm.backlight_enabled = true
				sm.backlight = Color(0.25, 0.22, 0.2)
				m = sm
			"Auge":
				var sm := (src as StandardMaterial3D).duplicate() as StandardMaterial3D
				sm.clearcoat_enabled = true
				sm.clearcoat = 1.0
				sm.clearcoat_roughness = 0.05
				m = sm
			"Fell":
				m = fur(10)
			"Eisen", "Knopf":
				var sm := (src as StandardMaterial3D).duplicate() as StandardMaterial3D
				sm.vertex_color_use_as_albedo = true
				m = sm
		if m:
			mi.set_surface_override_material(i, m)
