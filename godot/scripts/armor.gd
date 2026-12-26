# Rüstung: Materialien zuweisen (Platten, Kettengeflecht, Leder)
class_name Armor
extends RefCounted

static func make(path := "res://assets/env/ruestung_teile.glb") -> Node3D:
	var n: Node3D = load(path).instantiate()
	for c in n.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var nm := mi.mesh.surface_get_material(i).resource_name
			var m: Material
			match nm:
				"Platte":
					m = ShaderMaterial.new(); (m as ShaderMaterial).shader = load("res://shaders/armor.gdshader")
				"Kette":
					m = ShaderMaterial.new(); (m as ShaderMaterial).shader = load("res://shaders/mail.gdshader")
				_:
					var s := StandardMaterial3D.new()
					s.albedo_color = Color(0.11, 0.065, 0.04) if nm == "Leder" else Color(0.006, 0.006, 0.007)
					s.roughness = 0.62 if nm == "Leder" else 1.0
					if nm == "Dunkel": s.metallic_specular = 0.0
					m = s
			mi.set_surface_override_material(i, m)
	return n
