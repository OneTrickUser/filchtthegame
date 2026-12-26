# Tarnumhang-Look: alle Flächen einer Figur auf „unsichtbar“ stellen und später genau so zurückgeben, wie sie waren.
class_name Geist
extends RefCounted

static var _stoff: ShaderMaterial
static var _haar := {}          # Haartextur → Material

static func _mat(haar: Texture2D) -> ShaderMaterial:
	if _stoff == null:
		_stoff = ShaderMaterial.new()
		_stoff.shader = load("res://shaders/unsichtbar.gdshader")
	if haar == null:
		return _stoff
	if not _haar.has(haar):
		var m: ShaderMaterial = _stoff.duplicate()
		m.set_shader_parameter("haar", true)
		m.set_shader_parameter("t_hair", haar)
		_haar[haar] = m
	return _haar[haar]

# gibt [mi, Fläche, alter Override, alter Schatten] zurück; mit aus() rückgängig
static func an(root: Node) -> Array:
	var alt: Array = []
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or mi.material_override != null:
			continue
		var schatten := mi.cast_shadow
		for si in mi.mesh.get_surface_count():
			var cur: Material = mi.get_surface_override_material(si)
			var src: Material = cur if cur != null else mi.mesh.surface_get_material(si)
			var haar: Texture2D = null
			if src is ShaderMaterial and (src as ShaderMaterial).shader and (src as ShaderMaterial).shader.resource_path.ends_with("/hair.gdshader"):
				haar = (src as ShaderMaterial).get_shader_parameter("t_hair")
			alt.append([mi, si, cur, schatten])
			mi.set_surface_override_material(si, _mat(haar))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return alt

static func aus(alt: Array) -> void:
	for e in alt:
		if is_instance_valid(e[0]):
			(e[0] as MeshInstance3D).set_surface_override_material(e[1], e[2])
			(e[0] as MeshInstance3D).cast_shadow = e[3]
	alt.clear()
