# Materialien der Figuren: ersetzt die glTF-Materialien nach Namen durch PBR-Stoffe (Poly Haven, CC0),
# Haut mit Lichtstreuung unter der Oberfläche, Haare mit Alpha-Antialiasing.
class_name CharMats
extends RefCounted

static var _cache := {}
static var eye_mat: ShaderMaterial      # Filchs Augen; „strain“ 0..1 färbt sie rot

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

static func _cloth(key: String, tex: String, tint: Color, worn: Color, uv := 1.0, nstr := 1.0, rough := 0.95, sheen := 0.25, knit := 0.0) -> Material:
	if _cache.has(key):
		return _cache[key]
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/cloth.gdshader")
	m.set_shader_parameter("t_diff", _tex(tex, "diff"))
	m.set_shader_parameter("t_nor", _tex(tex, "nor_gl"))
	m.set_shader_parameter("t_arm", _tex(tex, "arm"))
	for kv in [["tint", tint], ["worn", worn], ["uvs", uv], ["nstr", nstr], ["rough", rough], ["sheen", sheen], ["knit", knit]]:
		m.set_shader_parameter(kv[0], kv[1])
	_cache[key] = m
	return m

static func _leather(key: String, tint: Color, worn: Color, gloss: float) -> Material:
	if _cache.has(key):
		return _cache[key]
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/leather.gdshader")
	m.set_shader_parameter("t_nor", _tex("brown_leather", "nor_gl"))
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("worn", worn)
	m.set_shader_parameter("gloss", gloss)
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
	var sk := mi.get_node_or_null(mi.skeleton) as Skeleton3D
	if sk and sk.find_bone("rock_0_0") >= 0 and not sk.has_node("Mantelstoff"):
		var cs := CoatSim.new()
		cs.name = "Mantelstoff"
		sk.add_child(cs)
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
			"Mantel": m = _cloth(nm, "poly_wool_herringbone", Color(0.27, 0.215, 0.165), Color(0.42, 0.35, 0.275), 1.0, 1.4)
			"Kragen": m = _cloth(nm, "velour_velvet", Color(0.13, 0.085, 0.06), Color(0.36, 0.26, 0.18), 1.0, 0.8, 0.8, 0.5)
			"Flicken": m = _cloth(nm, "wool_boucle", Color(0.155, 0.165, 0.125), Color(0.3, 0.28, 0.22), 1.0, 1.2)
			"Naht": m = _cloth(nm, "wool_boucle", Color(0.30, 0.24, 0.17), Color(0.36, 0.3, 0.22), 4.0, 0.5)
			"Schal": m = _cloth(nm, "wool_boucle", Color(0.36, 0.085, 0.07), Color(0.5, 0.25, 0.18), 1.0, 1.0, 0.95, 0.4, 1.0)
			"Handschuh": m = _cloth(nm, "wool_boucle", Color(0.11, 0.115, 0.12), Color(0.25, 0.24, 0.23), 1.0, 1.0, 0.95, 0.35, 0.6)
			"Hose": m = _cloth(nm, "velour_velvet", Color(0.075, 0.07, 0.07), Color(0.17, 0.15, 0.13), 1.2, 0.8)
			"Stiefel": m = _leather(nm, Color(0.085, 0.052, 0.034), Color(0.33, 0.22, 0.14), 0.75)
			"Leder": m = _leather(nm, Color(0.17, 0.088, 0.045), Color(0.46, 0.29, 0.17), 0.55)
			"Sohle": m = _leather(nm, Color(0.035, 0.027, 0.022), Color(0.13, 0.1, 0.08), 0.1)
			"Haut":
				var sm := (src as StandardMaterial3D).duplicate() as StandardMaterial3D
				sm.subsurf_scatter_enabled = true
				sm.subsurf_scatter_strength = 0.4
				sm.subsurf_scatter_skin_mode = true
				sm.vertex_color_use_as_albedo = false
				sm.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
				m = sm
			"Haare":
				var hm := ShaderMaterial.new()
				hm.shader = load("res://shaders/hair.gdshader")
				hm.set_shader_parameter("t_hair", (src as StandardMaterial3D).albedo_texture)
				m = hm
			"Auge":
				eye_mat = ShaderMaterial.new()
				eye_mat.shader = load("res://shaders/eye.gdshader")
				eye_mat.set_shader_parameter("t_eye", (src as StandardMaterial3D).albedo_texture)
				m = eye_mat
			"Fell":
				m = fur(14)
			"Augen":
				var ce := ShaderMaterial.new()
				ce.shader = load("res://shaders/cat_eye.gdshader")
				m = ce
			"Eisen", "Messing":
				var am := ShaderMaterial.new()
				am.shader = load("res://shaders/char_metal.gdshader")
				am.set_shader_parameter("base", Color(0.46, 0.44, 0.42) if nm == "Eisen" else Color(0.66, 0.46, 0.2))
				m = am
		if m:
			mi.set_surface_override_material(i, m)

static func lantern(mi: MeshInstance3D) -> void:
	for i in mi.mesh.get_surface_count():
		var src := mi.mesh.surface_get_material(i)
		var nm := src.resource_name if src else ""
		if not _cache.has(nm):
			var m: Material = src
			if nm in ["Laterne_Eisen", "Laterne_Messing"]:
				m = ShaderMaterial.new()
				m.shader = load("res://shaders/char_metal.gdshader")
				m.set_shader_parameter("base", Color(0.16, 0.15, 0.145) if nm == "Laterne_Eisen" else Color(0.6, 0.42, 0.18))
			elif nm == "Laterne_Glas":
				m = ShaderMaterial.new()
				m.shader = load("res://shaders/lantern_glass.gdshader")
			elif nm == "Laterne_Flamme":
				m = ShaderMaterial.new()
				m.shader = load("res://shaders/candle.gdshader")
			_cache[nm] = m
		mi.set_surface_override_material(i, _cache[nm])
