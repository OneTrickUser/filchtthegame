# HD-Figuren laden: Modell + Materialien + Animation in einer Hülle, die sich wie die alten Modelle verhält.
class_name HD
extends RefCounted

static func filch() -> Node3D:
	var w := _wrap("res://assets/char/filch.glb", "filch")
	var sk := w.find_child("Skeleton3D", true, false) as Skeleton3D
	var body := HdBody.new()
	body.name = "Haltung"
	sk.add_child(body)
	sk.move_child(body, 0)          # vor der Mantelphysik
	w.set_meta("body", body)
	return w

# Filch mit Anfang dreißig (Bonusgeschichte 1973): glatte Haut, braunes Haar, sauberer Mantel, Schiebermütze statt Glatze
static func jung(w: Node3D) -> void:
	var stoff := {
		"Mantel": [ "poly_wool_herringbone", Color(0.20, 0.215, 0.235), Color(0.25, 0.265, 0.285), 1.0, 1.4 ],
		"Flicken": [ "poly_wool_herringbone", Color(0.20, 0.215, 0.235), Color(0.25, 0.265, 0.285), 1.0, 1.4 ],
		"Naht": [ "wool_boucle", Color(0.15, 0.16, 0.175), Color(0.18, 0.19, 0.2), 4.0, 0.5 ],
		"Kragen": [ "velour_velvet", Color(0.075, 0.06, 0.05), Color(0.12, 0.10, 0.08), 1.0, 0.8 ],
		"Schal": [ "wool_boucle", Color(0.42, 0.29, 0.07), Color(0.48, 0.35, 0.12), 1.0, 1.0 ] }
	for mi: MeshInstance3D in w.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i)
			var nm := src.resource_name if src else ""
			if stoff.has(nm):
				var s: Array = stoff[nm]
				mi.set_surface_override_material(i, CharMats._cloth("jung_" + nm, s[0], s[1], s[2], s[3], s[4]))
			elif nm == "Haut":
				var m := mi.get_surface_override_material(i).duplicate() as StandardMaterial3D
				m.albedo_texture = load("res://assets/leute/haut_farbe.jpg")
				m.albedo_color = Color(0.97, 0.80, 0.70)
				m.normal_texture = load("res://assets/leute/haut_normal_jung.png")
				mi.set_surface_override_material(i, m)
			elif nm == "Haare":
				var h := mi.get_surface_override_material(i).duplicate() as ShaderMaterial
				h.set_shader_parameter("tint", Color(0.80, 0.47, 0.27))
				h.set_shader_parameter("glanz_ton", 1.0)
				mi.set_surface_override_material(i, h)
	var sk := w.find_child("Skeleton3D", true, false) as Skeleton3D
	var ba := BoneAttachment3D.new()
	ba.name = "Muetze"
	sk.add_child(ba)
	ba.bone_name = "head"
	var mz := HdProps.make("Schiebermuetze", Vector3.ZERO)
	for x: MeshInstance3D in ([mz] if mz is MeshInstance3D else []) + mz.find_children("*", "MeshInstance3D", true, false):
		x.layers = 3
	ba.add_child(mz)
	# Lage im Modellraum (Ruhehaltung): knapp über den Augenbrauen, leicht in den Nacken
	var ruhe := sk.get_bone_global_rest(sk.find_bone("head"))
	var auge := sk.get_bone_global_rest(sk.find_bone("eye.L")).origin
	mz.transform = ruhe.affine_inverse() * Transform3D(Basis(Vector3.RIGHT, -0.10), Vector3(0.0, auge.y + MUETZE.y, auge.z + MUETZE.z))
const MUETZE := Vector3(0, 0.052, -0.082)

# Mrs. Norris als Kätzchen: klein, großer Kopf, kurze Beine
static func kaetzchen(w: Node3D, kopf := 1.34) -> void:
	var sk := w.find_child("Skeleton3D", true, false) as Skeleton3D
	sk.set_bone_pose_scale(sk.find_bone("head"), Vector3.ONE * kopf)
	for b in ["tail1", "tail3"]:
		sk.set_bone_pose_scale(sk.find_bone(b), Vector3.ONE * 0.82)

static func norris() -> Node3D:
	return _wrap("res://assets/char/norris.glb", "cat")

static func _wrap(path: String, kind: String) -> Node3D:
	var w := Node3D.new()
	w.name = "HD_" + kind
	w.set_meta("hd", kind)
	var inst: Node3D = load(path).instantiate()
	w.add_child(inst)
	for mi: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mi.layers = 3                 # Ebene 2: Führungslicht nur für die Figuren
		CharMats.apply(mi)
	var a := AnimCtl.new()
	a.setup(inst, kind)
	w.add_child(a.tree)
	w.set_meta("anim", a)
	return w

static func mop() -> Node3D:
	var n: Node3D = load("res://assets/char/mopp.glb").instantiate()
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		mi.layers = 3
		CharMats.lantern(mi)
	return n

# Zauberstab, Schlüssel … an die rechte Hand
static func hand_bone(sk: Skeleton3D) -> int:
	return sk.find_bone("wrist.R")
