# HD-Skelett für Figuren, die bisher aus einzelnen Drehgelenken bestanden (Troll, Peeves): Gelenkwinkel -> Knochen.
class_name Puppe
extends RefCounted

var model: Node3D
var sk: Skeleton3D
var haengen := [Quaternion.IDENTITY, Quaternion.IDENTITY]    # Arme aus der Ruhelage an den Körper

func _init(n: String) -> void:
	model = Leute.make(n)
	sk = model.get_meta("skel")
	var a: AnimCtl = model.get_meta("anim")
	model.remove_child(a.tree)
	a.tree.free()
	(model.get_meta("body") as Node).queue_free()
	for s in 2:
		var e: String = [".L", ".R"][s]
		var d := (_rest("wrist" + e) - _rest("upperarm01" + e)).normalized()
		haengen[s] = Quaternion(d, Vector3(0.24 if s == 0 else -0.24, -1.0, 0.05).normalized())

func _rest(b: String) -> Vector3:
	return sk.get_bone_global_rest(sk.find_bone(b)).origin

func dreh(b: String, q: Quaternion) -> void:
	var i := sk.find_bone(b)
	var g := sk.get_bone_global_pose(i)
	sk.set_bone_global_pose(i, Transform3D(Basis(q) * g.basis, g.origin))

# Winkel im Modellraum; arme/beine: [links, rechts] als Euler, dazu Ellbogen/Knie
func pose(rumpf: Vector3, kopf: Vector3, arme: Array, beine: Array, ellbogen: Array, knie: Array) -> void:
	sk.reset_bone_poses()
	for n in ["spine04", "spine02"]:
		dreh(n, Quaternion.from_euler(rumpf * 0.5))
	for n in ["neck01", "head"]:
		dreh(n, Quaternion.from_euler(kopf * 0.5))
	for s in 2:
		var e: String = [".L", ".R"][s]
		dreh("upperarm01" + e, Quaternion.from_euler(arme[s]) * (haengen[s] as Quaternion))
		dreh("lowerarm01" + e, Quaternion.from_euler(ellbogen[s] if ellbogen[s] is Vector3 else Vector3(ellbogen[s], 0, 0)))
		dreh("upperleg01" + e, Quaternion.from_euler(beine[s]))
		dreh("lowerleg01" + e, Quaternion.from_euler(Vector3(knie[s], 0, 0)))
