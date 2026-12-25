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
	if kind == "cat":
		a.walk_ref = 3.6; a.run_ref = 6.5; a.sneak_ref = 2.0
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
