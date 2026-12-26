extends SceneTree
# Speichert aus world/castle.glb nur die Teile, die der HD-Umbau noch benutzt (Lichtstrahlen, Wiese, Berge)
# Aufruf: godot --headless --path . -s tools/schloss_rest.gd
func _init():
	var w: Node3D = load("res://world/castle.glb").instantiate()
	var c = load("res://scripts/castle.gd").new()
	var neu := Node3D.new(); neu.name = "castle"
	for mi: MeshInstance3D in w.find_children("*", "MeshInstance3D", true, false):
		if not c._keep_old(mi): continue
		var xf := mi.transform; var p := mi.get_parent()
		while p is Node3D and p != w: xf = p.transform * xf; p = p.get_parent()
		var k := MeshInstance3D.new(); k.name = mi.name; k.mesh = mi.mesh; k.transform = w.transform * xf
		neu.add_child(k); k.owner = neu
		var m := mi.mesh.surface_get_material(0) as BaseMaterial3D
		print(mi.name, " ", m.resource_name, " ", m.albedo_texture.resource_path if m.albedo_texture else "-")
	var ps := PackedScene.new(); ps.pack(neu)
	print("OK ", ResourceSaver.save(ps, "res://world/castle_rest.scn", ResourceSaver.FLAG_COMPRESS))
	quit()
