# Bäume, Hecken, Efeu, Gras (Modelle aus tools/build_plants.py)
class_name HdPlants
extends RefCounted

const SCN := "res://assets/env/pflanzen.glb"
const LEAF := {"Laub": "laub", "Buchs": "buchs", "Efeu": "efeu", "Nadeln": "tanne", "Gras": "gras"}
static var _mesh := {}
static var _mat := {}

static func _load() -> void:
	if not _mesh.is_empty():
		return
	var s: Node = load(SCN).instantiate()
	for mi in s.find_children("*", "MeshInstance3D", true, false):
		_mesh[String(mi.name)] = (mi as MeshInstance3D).mesh
	s.free()

static func leaf_mat(kind: String, o := {}) -> Material:
	var key := "%s|%s" % [kind, o]
	if _mat.has(key):
		return _mat[key]
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/foliage.gdshader")
	m.set_shader_parameter("tex", load("res://assets/pflanzen/%s.png" % LEAF[kind]))
	m.set_shader_parameter("tex_n", load("res://assets/pflanzen/%s_n.png" % LEAF[kind]))
	for k in o:
		m.set_shader_parameter(k, o[k])
	_mat[key] = m
	return m

# Mesh mit fertigen Materialien; o: snow, tint, bright, wind
static func mesh(name: String, o := {}) -> Mesh:
	_load()
	var key := "%s|%s" % [name, o]
	if _mesh.has(key):
		return _mesh[key]
	var m: Mesh = (_mesh[name] as Mesh).duplicate()
	for i in m.get_surface_count():
		var nm := (_mesh[name] as Mesh).surface_get_material(i).resource_name
		var mt: Material
		match nm:
			"Rinde": mt = HdMat.surf("bark", Color(0.27, 0.21, 0.15), {"local_space": true, "snow": float(o.get("snow", 0.0))})
			"Rinde_Tanne": mt = HdMat.surf("bark_pine", Color(0.24, 0.18, 0.13), {"local_space": true})
			"Kern":
				var k := StandardMaterial3D.new()
				k.albedo_color = Color(0.022, 0.036, 0.012) * float(o.get("bright", 1.0)) * (2.0 if o.has("innen") else 1.0)
				k.roughness = 1.0
				k.metallic_specular = 0.0             # sonst glänzt das Heckeninnere im Mondlicht grau
				k.cull_mode = BaseMaterial3D.CULL_DISABLED
				mt = k
			_: mt = leaf_mat(nm, o)
		m.surface_set_material(i, mt)
	_mesh[key] = m
	return m

static func make(name: String, pos: Vector3, yaw := 0.0, scale := 1.0, o := {}) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh(name, o)
	mi.position = pos
	mi.rotation.y = yaw
	mi.scale = Vector3.ONE * scale
	return mi

# viele gleiche Pflanzen als ein Objekt
static var duenn := false            # niedrige Qualität: nur jeder zweite Grasbüschel
static func many(name: String, xf: Array, o := {}, shadow := true) -> MultiMeshInstance3D:
	if duenn and name == "Gras":
		var halb := []
		for i in range(0, xf.size(), 2):
			halb.append(xf[i])
		xf = halb
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh(name, o)
	mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
