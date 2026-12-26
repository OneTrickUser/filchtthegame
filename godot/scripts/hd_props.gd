# Requisiten-Bibliothek: Modelle aus assets/env/{moebel,zug,…}.glb mit Fotoscan-Materialien.
#   HdProps.make("Truhe", pos, yaw, {"size": Vector3, "mat": {"Leder": Material}})
class_name HdProps
extends RefCounted

const LIBS := ["moebel", "zug", "haus"]
# Materialname → [Art, Farbe, Werte] (Muster klebt am Objekt)
const MAT := {
	"Holz": ["wood_dark", Color(0.33, 0.2, 0.115), {"scale": 1.4}],
	"Holz_Dunkel": ["wood_dark", Color(0.2, 0.12, 0.075), {"scale": 1.2}],
	"Holz_Hell": ["wood", Color(0.46, 0.31, 0.19), {"scale": 1.2}],
	"Holz_Kiste": ["crate", Color(0.42, 0.31, 0.2), {"scale": 1.3}],
	"Holz_Fass": ["wood_dark", Color(0.3, 0.19, 0.11), {"scale": 1.6}],
	"Holz_Weiss": ["wood_dark", Color(0.72, 0.7, 0.62), {"scale": 1.4}],
	"Holz_Zug": ["wood_dark", Color(0.26, 0.13, 0.07), {"scale": 2.0, "rough_mul": 0.6}],
	"Holz_Balken": ["beam", Color(0.22, 0.145, 0.095), {}],
	"Eisen": ["iron", Color(0.15, 0.145, 0.15), {"rough_mul": 0.9, "scale": 2.0}],
	"Kohle": ["rock", Color(0.028, 0.028, 0.032), {"scale": 2.0, "rough_mul": 0.7}],
	"Stein": ["trim", Color(0.4, 0.38, 0.34), {"scale": 0.9}],
	"Ziegel_Hell": ["brick", Color(0.42, 0.24, 0.16), {}],
	"Ziegel_Dunkel": ["brick", Color(0.27, 0.15, 0.11), {}],
	"Ziegel": ["brick", Color(0.33, 0.19, 0.14), {}],
	"Stein_Bruch": ["stone", Color(0.4, 0.36, 0.3), {"scale": 0.5}],
	"Stein_Quader": ["block", Color(0.36, 0.34, 0.31), {"scale": 0.6}],
	"Putz": ["plaster", Color(0.62, 0.55, 0.42), {"grime": 0.5}],
	"Laden": ["wood_dark", Color(0.12, 0.2, 0.16), {"scale": 2.0}],
	"Laubwerk": ["leaves", Color(0.12, 0.2, 0.07), {"scale": 3.0}],
	"Bluete": ["leaves", Color(0.55, 0.12, 0.14), {"scale": 3.0}],
	"Fels": ["rock", Color(0.28, 0.28, 0.27), {"scale": 0.7}],
	"Rinde_Tot": ["bark", Color(0.36, 0.33, 0.29), {}],
	"Holz_Verwittert": ["beam", Color(0.27, 0.23, 0.19), {"scale": 1.6}],
	"Stein_Fern": ["stone", Color(0.27, 0.26, 0.27), {"scale": 0.14, "normal_strength": 1.6}],
	"Dach_Fern": ["roof", Color(0.13, 0.14, 0.19), {"scale": 0.14}],
	"Stoff_Rot": ["velvet", Color(0.34, 0.05, 0.06), {"scale": 1.6}],
	"Stoff_Sack": ["sack", Color(0.45, 0.36, 0.23), {}],
	"Stroh": ["thatch", Color(0.55, 0.42, 0.2), {"scale": 1.4}],
}
static var _mesh := {}
static var _mat := {}

static func _load() -> void:
	if not _mesh.is_empty():
		return
	for l in LIBS:
		var p := "res://assets/env/%s.glb" % l
		if not ResourceLoader.exists(p):
			continue
		var s: Node = load(p).instantiate()
		for mi in s.find_children("*", "MeshInstance3D", true, false):
			_mesh[String(mi.name)] = (mi as MeshInstance3D).mesh
		s.free()

static func material(nm: String) -> Material:
	if _mat.has(nm):
		return _mat[nm]
	var m: Material
	if MAT.has(nm):
		var o: Dictionary = (MAT[nm][2] as Dictionary).duplicate()
		o["local_space"] = true
		m = HdMat.surf(MAT[nm][0], MAT[nm][1], o)
	else:
		match nm:
			"Leder": m = _p(Color(0.3, 0.155, 0.08), "brown_leather", 2.2, 0.75)
			"Leder_Dunkel": m = _p(Color(0.11, 0.06, 0.035), "brown_leather", 3.0, 0.7)
			"Stoff_Koffer": m = _p(Color(0.2, 0.23, 0.17), "poly_wool_herringbone", 3.0, 1.0)
			"Lack_Rot": m = _p(Color(0.3, 0.02, 0.026), "painted_plaster_wall", 0.8, 0.42, 0.18); m.clearcoat_enabled = true; m.clearcoat = 0.7; m.clearcoat_roughness = 0.18
			"Lack_Schwarz": m = _p(Color(0.018, 0.018, 0.02), "rusty_metal_02", 1.0, 0.62, 0.35)
			"Lack_Dach": m = _p(Color(0.07, 0.068, 0.07), "painted_plaster_wall", 0.8, 0.85, 0.5)
			"Gusseisen": m = _p(Color(0.03, 0.095, 0.062), "rusty_metal_02", 1.4, 0.6, 0.5); m.clearcoat_enabled = true; m.clearcoat = 0.35; m.clearcoat_roughness = 0.35
			"Gold", "Messing": m = _p(Color(0.72, 0.5, 0.2), "rusty_metal_02", 2.5, 0.42, 0.18); m.metallic = 1.0
			"Stahl": m = _p(Color(0.4, 0.4, 0.42), "rusty_metal_02", 2.0, 0.5, 0.25); m.metallic = 0.9
			"Kupfer": m = _p(Color(0.75, 0.36, 0.2), "rusty_metal_02", 2.0, 0.38, 0.2); m.metallic = 1.0
			"Silber": m = _p(Color(0.72, 0.72, 0.74), "rusty_metal_02", 2.5, 0.35, 0.15); m.metallic = 1.0
			"Holz_Lack": m = _p(Color(0.045, 0.028, 0.022), "medieval_wood", 1.2, 0.5, 0.4); m.clearcoat_enabled = true; m.clearcoat = 0.5
			"Glas_Kutsche": m = _s(Color(0.03, 0.03, 0.04), 0.05); m.emission_enabled = true; m.emission = Color(0.9, 0.5, 0.2); m.emission_energy_multiplier = 0.12
			"Glas_Fern": m = _e(Color(0.5, 0.35, 0.15), Color(1.0, 0.66, 0.3), 2.6)
			"Emaille": m = _s(Color(0.86, 0.84, 0.77), 0.28)
			"Gummi": m = _s(Color(0.03, 0.03, 0.03), 0.85)
			"Papier": m = _s(Color(0.78, 0.7, 0.54), 0.95)
			"Wachs": m = _s(Color(0.86, 0.79, 0.62), 0.5); m.subsurf_scatter_enabled = true; m.subsurf_scatter_strength = 0.4
			"Lampe": m = _e(Color(1.0, 0.86, 0.62), Color(1.0, 0.72, 0.4), 3.2)
			"Glas_Tag": m = _e(Color(0.5, 0.56, 0.6), Color(0.8, 0.9, 1.0), 0.9)
			"Glut": m = _e(Color(0.5, 0.1, 0.02), Color(1.0, 0.3, 0.06), 3.0)
			"Fenster_Zug", "Fenster_Tuer":
				var t: Texture2D = load("res://assets/bilder/%s.jpg" % ("zugfenster" if nm == "Fenster_Zug" else "zugtuer"))
				var w := StandardMaterial3D.new()
				w.albedo_texture = t
				w.albedo_color = Color(0.35, 0.35, 0.35)
				w.emission_enabled = true
				w.emission_texture = t
				w.emission_energy_multiplier = 0.85
				w.roughness = 0.06
				w.metallic_specular = 0.8
				var s := Vector2(1.3, 0.85) if nm == "Fenster_Zug" else Vector2(0.56, 0.75)
				w.uv1_scale = Vector3(1.0 / s.x, -1.0 / s.y, 1)
				w.uv1_offset = Vector3(0.5, 1.0, 0)
				m = w
			_:
				m = Castle.hd_material(nm)
	_mat[nm] = m
	return m

static func _p(c: Color, tex: String, sc: float, rough := 1.0, nstr := 1.0) -> StandardMaterial3D:
	var m := HdMat.paint(c, tex, sc, rough, nstr)
	m.uv1_world_triplanar = false
	return m
static func _s(c: Color, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m
static func _e(c: Color, e: Color, en: float) -> StandardMaterial3D:
	var m := _s(c, 0.4)
	m.emission_enabled = true
	m.emission = e
	m.emission_energy_multiplier = en
	return m

static func has(name: String) -> bool:
	_load()
	return _mesh.has(name)

static func mesh(name: String) -> Mesh:
	_load()
	var key := "§" + name
	if _mesh.has(key):
		return _mesh[key]
	var m: Mesh = (_mesh[name] as Mesh).duplicate()
	for i in m.get_surface_count():
		m.surface_set_material(i, material((_mesh[name] as Mesh).surface_get_material(i).resource_name))
	_mesh[key] = m
	return m

static func size(name: String) -> Vector3:
	return mesh(name).get_aabb().size

# o.size: auf dieses Maß bringen (Vector3), o.scale: Faktor, o.mat: {Materialname: Material}
static func make(name: String, pos: Vector3, yaw := 0.0, o := {}) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh(name)
	mi.position = pos
	mi.rotation.y = yaw
	if o.has("size"):
		mi.scale = (o.size as Vector3) / size(name)
	elif o.has("scale"):
		mi.scale = Vector3.ONE * float(o.scale)
	if o.has("mat"):
		for i in mi.mesh.get_surface_count():
			var nm := (_mesh[name] as Mesh).surface_get_material(i).resource_name
			if o.mat.has(nm):
				mi.set_surface_override_material(i, o.mat[nm])
	return mi
