# Skelett-Animation per Code (wie im Browser-Spiel): Gehen, Rennen, Ducken, Springen, Tragen, Hochziehen.
class_name Rig
extends RefCounted

var model: Node3D
var skels: Array = []
var rest := {}          # Knochenname -> Ruhe-Rotation (pro Skelett)
var phase := 0.0
var amp := 0.0
var air_k := 0.0
var stride := 5.0
var limp := false
var kind := "student"
var idle_ph := randf() * 60.0
var base_y := 0.0
# Zustände, die das Spiel setzt
var crouch := 0.0
var air := false
var carrying := false
var climb_k := 0.0
var head_yaw := 0.0
var talk := false

func _init(m: Node3D, k: String) -> void:
	model = m
	kind = k
	stride = 5.0 if k == "filch" else (4.6 if k == "adult" else 5.5)
	limp = k == "filch"
	base_y = m.position.y
	for s in m.find_children("*", "Skeleton3D", true, false):
		skels.append(s)
		var r := {}
		for i in s.get_bone_count():
			r[s.get_bone_name(i)] = s.get_bone_rest(i).basis.get_rotation_quaternion()
		rest[s] = r

func pose(bone: String, x := 0.0, y := 0.0, z := 0.0) -> void:
	var q := Quaternion(Vector3.RIGHT, x) * Quaternion(Vector3.UP, y) * Quaternion(Vector3(0, 0, 1), z)
	for s in skels:
		var r: Dictionary = rest[s]
		bone = bone.replace(".", "")
		if not r.has(bone):
			continue
		s.set_bone_pose_rotation(s.find_bone(bone), r[bone] * q)

func animate(speed: float, dt: float, t: float) -> void:
	var tt := t + idle_ph
	var moving := speed > 0.05
	phase += dt * speed * (stride / 5.0) * TAU / (1.3 + 0.28 * speed)
	var run_f := minf(1.0, speed / 4.0)
	var target := (0.35 + run_f * 0.4) if moving else 0.0
	amp += (target - amp) * minf(1.0, dt * 6.0)
	air_k += ((1.0 if air else 0.0) - air_k) * minf(1.0, dt * 12.0)
	var ga := 1.0 - air_k
	var a := amp * ga
	var s := sin(phase)
	var c := cos(phase)
	var cr := crouch
	# Beine
	pose("thigh.L", s * a - cr * 0.9 - air_k * 0.6)
	pose("thigh.R", -s * a - cr * 0.9 - air_k * 0.25)
	pose("shin.L", maxf(0.0, -c) * a * 1.3 + cr * 1.5 + air_k * 0.9)
	pose("shin.R", maxf(0.0, c) * a * 1.3 + cr * 1.5 + air_k * 0.5)
	pose("foot.L", cr * 0.6)
	pose("foot.R", cr * 0.6)
	# Wippen + Hinken
	var bob := (absf(c) * 0.035 * (0.6 + run_f) * ga) if moving else sin(tt * 2.0) * 0.004
	if limp and moving:
		bob += (0.5 + 0.5 * tanh(s * 4.0)) * 0.018 * ga
	model.position.y = base_y + bob - cr * 0.28
	# Oberkörper
	var lean := (run_f * 0.2 if kind == "filch" else run_f * 0.12) + cr * 0.35
	pose("spine", lean, s * 0.08 if moving else 0.0, 0.0)
	pose("chest", lean * 0.3, 0.0, s * 0.03 if moving else sin(tt * 1.5) * 0.01)
	pose("neck", -lean * 0.6, head_yaw * 0.5, 0.0)
	pose("head", (sin(tt * 7.0) * 0.04 if talk else 0.0), head_yaw * 0.5, 0.0)
	# Arme
	if carrying:
		pose("upper_arm.L", -0.4, 0, -0.25); pose("forearm.L", -0.85)
		pose("upper_arm.R", -s * a * 0.6, 0, 0.08); pose("forearm.R", -0.25)
	else:
		var lan := 0.35 if kind == "filch" else 1.0
		pose("upper_arm.L", -s * a * 0.7 - air_k * 0.5, 0, -0.06 - air_k * 0.4)
		pose("upper_arm.R", s * a * 0.7 * lan - (0.15 if kind == "filch" else 0.0) - air_k * 0.3, 0, 0.06 + air_k * 0.3)
		pose("forearm.L", -(0.15 + maxf(0.0, s) * a * 0.6))
		pose("forearm.R", -(0.15 + maxf(0.0, -s) * a * 0.6 * lan))
		if talk and not moving:
			var g := sin(tt * 3.1)
			pose("upper_arm.R", -0.35 + g * 0.15, 0, 0.15); pose("forearm.R", -0.9 + g * 0.2)
	# Hochziehen an einer Kante
	var ck := climb_k
	if ck > 0.01:
		pose("upper_arm.L", -2.7 * ck, 0, -0.15 * ck); pose("forearm.L", -0.5 * ck)
		pose("upper_arm.R", -2.7 * ck, 0, 0.15 * ck); pose("forearm.R", -0.5 * ck)
		pose("thigh.L", -1.2 * ck); pose("shin.L", 1.4 * ck)
		pose("thigh.R", -0.5 * ck); pose("shin.R", 0.9 * ck)
		pose("spine", 0.35 * ck)
