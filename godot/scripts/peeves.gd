# Peeves: schwebt, wackelt, baumelt mit den Beinen (Teile aus dem Browser-Modell)
class_name Peeves
extends Node3D

var model: Node3D
var hd: Puppe
var win := {}                  # Gelenkwinkel für das HD-Skelett
var parts := {}
var ph := randf() * 10.0
var t := 0.0
var look_at_target: Node3D
var custom_arms := false
var map_name := "Peeves"
var map_important := true

func _ready() -> void:
	add_to_group("map_people")
	if ResourceLoader.exists("res://assets/leute/peeves.glb"):
		hd = Puppe.new("peeves")
		model = hd.model
		for k in ["body", "head", "armL", "armR", "legL", "legR"]:
			win[k] = Vector3.ZERO
	else:
		model = load("res://models/peeves.glb").instantiate()
	add_child(model)
	for k in ["body", "head", "armL", "armR", "legL", "legR"]:
		var n := model.find_child(k, true, false) as Node3D
		if n:
			parts[k] = { "n": n, "base": n.transform }
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var l := OmniLight3D.new()
	l.light_color = Color(0.6, 0.8, 1.0)
	l.light_energy = 0.6
	l.omni_range = 3.0
	l.position.y = 1.2
	add_child(l)

func _rot(k: String, x: float, y: float, z: float, dy := 0.0) -> void:
	if hd:
		win[k] = Vector3(x, y, z)
		if k == "body":
			model.position.y = dy
		return
	if not parts.has(k):
		return
	var p: Dictionary = parts[k]
	var b: Transform3D = p.base
	var n: Node3D = p.n
	n.transform = Transform3D(b.basis * Basis.from_euler(Vector3(x, y, z)), b.origin + Vector3(0, dy, 0))

func _process(dt: float) -> void:
	t += dt
	var T := t + ph
	_rot("body", 0.08 + sin(T * 1.3) * 0.06, 0, sin(T * 1.9) * 0.12, sin(T * 2.6) * 0.1)
	if not custom_arms:
		_rot("armL", sin(T * 4.5) * 0.5 - 0.2, 0, -0.5 - sin(T * 2.2) * 0.2)
		_rot("armR", cos(T * 4.5) * 0.5 - 0.2, 0, 0.5 + cos(T * 2.4) * 0.2)
	_rot("legL", 0.3 + sin(T * 3.1) * 0.25, 0, 0)
	_rot("legR", 0.45 + cos(T * 2.7) * 0.25, 0, 0)
	_rot("head", sin(T * 1.1) * 0.08, 0, sin(T * 1.7) * 0.18)
	if hd:
		hd.pose(win.body, win.head, [win.armL + Vector3(-0.5, 0, 1.0 + sin(T * 2.2) * 0.4), win.armR + Vector3(-0.5, 0, -1.0 - cos(T * 2.4) * 0.4)],
			[Vector3(-win.legL.x - 0.3, 0, 0.12), Vector3(-win.legR.x - 0.1, 0, -0.12)], [-0.9 - 0.4 * sin(T * 3.0), -0.9 + 0.4 * sin(T * 3.4)], [0.9 + 0.3 * sin(T * 3.1), 0.7 + 0.3 * cos(T * 2.7)])
	if look_at_target and is_instance_valid(look_at_target):
		var d := look_at_target.global_position - global_position
		rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), minf(1.0, dt * 5.0))
