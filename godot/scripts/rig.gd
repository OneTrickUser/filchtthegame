# Skelett-Animation per Code (wie im Browser-Spiel): Gehen, Rennen, Ducken, Springen, Tragen, Hochziehen.
class_name Rig
extends RefCounted

var step_off := 0.0   # weiches Absetzen nach Stufen (vom Actor gesetzt)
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
var mop_ly := 0.0
var mop_sweep := 1.0
var mop_ry := -0.5
var mop_r := Vector3(-1.1, -0.3, -1.4)   # rechter Arm: Hand oben am Stiel vor der Brust
var mop_l := Vector3(-0.6, 0.4, -0.9)   # linker Arm: Hand weiter unten am Stiel (Werte per --dev=mopsearch gesucht)
var climb_k := 0.0
var head_yaw := 0.0
var talk := false
var tinker := false
var sit := 0.0               # 0 stehen … 1 sitzen (Zugabteil)
var sit_drop := 0.45         # so weit sinkt die Hüfte beim Sitzen (Ersatz, falls kein Hüftknochen gefunden wird)
var seat_h := -1.0           # Höhe der Sitzfläche über dem Fußpunkt (>= 0: Hüfte landet genau darauf)
var _hip_h := -1.0           # Hüfthöhe im Stehen über dem Fußpunkt
var _hip_local := 0.0
var _cloaks: Array = []      # lange Umhänge: [MeshInstance3D, oben, unten] – werden beim Sitzen bis zur Sitzfläche gekürzt
var mopping := false
var idle_type := ""          # look, arms, wand, sway, tap, hips, scratch, talk, listen
var idle_rate := 1.0
var idle_off := randf() * 100.0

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

# Hüfthöhe aus dem Skelett und lange Umhänge suchen (einmal, beim ersten Hinsetzen)
func _measure_hip() -> void:
	_hip_h = 0.0
	if not model.is_inside_tree():
		return
	for sk: Skeleton3D in skels:
		var i := sk.find_bone("thighL")
		if i < 0:
			i = sk.find_bone("thigh.L")
		if i < 0:
			continue
		var gp: Vector3 = sk.global_transform * sk.get_bone_global_rest(i).origin
		_hip_local = (model.global_transform.affine_inverse() * gp).y
		_hip_h = _hip_local * model.scale.y + base_y
		break
	if _hip_h <= 0.0:
		return
	# Umhänge hängen am Skelett (Skinning) – deshalb nicht kürzen, sondern per Shader unter der Sitzfläche abschneiden
	var sh: Shader = load("res://shaders/cloak_clip.gdshader")
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or mi.get_parent() is BoneAttachment3D:
			continue
		var bb := mi.mesh.get_aabb()
		if not (bb.position.y < _hip_local - 0.25 and bb.end.y > _hip_local + 0.25 and bb.size.x > 0.3):
			continue
		for si in mi.mesh.get_surface_count():
			var src: Material = mi.get_surface_override_material(si)
			if src == null:
				src = mi.mesh.surface_get_material(si)
			var sm := ShaderMaterial.new()
			sm.shader = sh
			if src is BaseMaterial3D:
				var b: BaseMaterial3D = src
				sm.set_shader_parameter("albedo", b.albedo_color)
				sm.set_shader_parameter("tex", b.albedo_texture)
				sm.set_shader_parameter("use_tex", b.albedo_texture != null)
				sm.set_shader_parameter("use_vcol", b.vertex_color_use_as_albedo)
				sm.set_shader_parameter("rough", b.roughness)
				sm.set_shader_parameter("metal", b.metallic)
				sm.set_shader_parameter("uv_scale", b.uv1_scale)
				sm.set_shader_parameter("uv_offset", b.uv1_offset)
			if src:
				sm.next_pass = src.next_pass
			_cloaks.append([mi, si, src, sm])

func _fold_cloaks(k: float) -> void:
	var cy := model.global_position.y + (_hip_local - 0.05) * model.global_basis.get_scale().y
	for c in _cloaks:
		var mi: MeshInstance3D = c[0]
		var sm: ShaderMaterial = c[3]
		var on := k > 0.5
		var want: Material = sm if on else c[2]
		if mi.get_surface_override_material(c[1]) != want:
			mi.set_surface_override_material(c[1], want)
		if on:
			sm.set_shader_parameter("clip_y", cy)
			if sm.next_pass is ShaderMaterial:
				(sm.next_pass as ShaderMaterial).set_shader_parameter("clip_y", cy)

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
	model.position.y = base_y + bob - cr * 0.28 + step_off
	# Oberkörper
	var lean := (run_f * 0.2 if kind == "filch" else run_f * 0.12) + cr * 0.35 + (0.3 if tinker else 0.0)
	pose("spine", lean, s * 0.08 if moving else 0.0, 0.0)
	pose("chest", lean * 0.3, 0.0, s * 0.03 if moving else sin(tt * 1.5) * 0.01)
	pose("neck", -lean * 0.6, head_yaw * 0.5, 0.0)
	pose("head", (sin(tt * 7.0) * 0.04 if talk else 0.0), head_yaw * 0.5, 0.0)
	# Arme
	if mopping:
		# rechte Hand oben am Stiel (vor der Brust), linke weiter unten; gewischt wird aus dem Oberkörper
		var w := sin(t * 3.2) * mop_sweep
		pose("chest", lean * 0.3 + 0.1, w * 0.32, 0.0)
		pose("upper_arm.R", mop_r.x, mop_ry, mop_r.y); pose("forearm.R", mop_r.z)
		pose("upper_arm.L", mop_l.x, mop_ly, mop_l.y); pose("forearm.L", mop_l.z)
	elif tinker:
		pose("upper_arm.L", -1.1 + sin(t * 5.0) * 0.2, 0, -0.15); pose("forearm.L", -0.9)
		pose("upper_arm.R", -1.0 + cos(t * 5.0) * 0.2, 0, 0.15); pose("forearm.R", -1.0)
	elif carrying:
		# mit beiden Armen vor dem Bauch tragen
		pose("upper_arm.L", -0.55, 0, -0.22); pose("forearm.L", -0.95)
		pose("upper_arm.R", -0.55, 0, 0.22); pose("forearm.R", -0.95)
	else:
		var lan := 0.35 if kind == "filch" else 1.0
		var ai := 0.17 if kind == "adult" else 0.0     # Erwachsene: Arme näher am Körper, Ellbogen locker
		var el := 0.12 if kind == "adult" else 0.0
		pose("upper_arm.L", -s * a * 0.7 - air_k * 0.5 - el * 0.4, 0, -0.06 + ai - air_k * 0.4)
		pose("upper_arm.R", s * a * 0.7 * lan - (0.15 if kind == "filch" else 0.0) - air_k * 0.3 - el * 0.4, 0, 0.06 - ai + air_k * 0.3)
		pose("forearm.L", -(0.15 + el + maxf(0.0, s) * a * 0.6))
		pose("forearm.R", -(0.15 + el + maxf(0.0, -s) * a * 0.6 * lan))
		if talk and not moving:
			var g := sin(tt * 3.1)
			pose("upper_arm.R", -0.35 + g * 0.15, 0, 0.15); pose("forearm.R", -0.9 + g * 0.2)
	if idle_type != "" and not moving and not mopping and not tinker and not carrying:
		_idle(t)
	# Sitzen: Oberschenkel waagrecht, Unterschenkel senkrecht, Hüfte abgesenkt
	if sit > 0.01:
		if _hip_h < 0.0:
			_measure_hip()
		var drop := sit_drop
		if seat_h >= 0.0 and _hip_h > 0.0:
			drop = maxf(0.0, _hip_h - 0.07 - seat_h)
		model.position.y -= sit * drop
		_fold_cloaks(sit)
		for sd in ["L", "R"]:
			pose("thigh." + sd, -1.5 * sit, 0, (0.08 if sd == "L" else -0.08) * sit)
			pose("shin." + sd, 1.5 * sit)
			pose("foot." + sd, 0.0)
		pose("spine", 0.12 * sit)
	elif not _cloaks.is_empty():
		_fold_cloaks(0.0)
	# Hochziehen an einer Kante
	var ck := climb_k
	if ck > 0.01:
		pose("upper_arm.L", -2.7 * ck, 0, -0.15 * ck); pose("forearm.L", -0.5 * ck)
		pose("upper_arm.R", -2.7 * ck, 0, 0.15 * ck); pose("forearm.R", -0.5 * ck)
		pose("thigh.L", -1.2 * ck); pose("shin.L", 1.4 * ck)
		pose("thigh.R", -0.5 * ck); pose("shin.R", 0.9 * ck)
		pose("spine", 0.35 * ck)

static func _sm(a: float) -> float:
	a = clampf(a, 0.0, 1.0)
	return a * a * (3.0 - 2.0 * a)

func _head(y: float, x := 0.0) -> void:
	pose("neck", x * 0.5, y * 0.5, 0)
	pose("head", x * 0.5, y * 0.5, 0)

# Leerlauf-Gesten (wie im Browser): jede Figur mit eigenem Tempo und Versatz
func _idle(t: float) -> void:
	var k := t * idle_rate + idle_off
	var br := sin(k * 1.7)
	var cyc := fposmod(k * 0.11, 1.0)
	var g := _sm((sin(cyc * TAU) - 0.1) / 0.5)
	model.position.y = base_y + br * 0.005 + step_off
	pose("chest", br * 0.025, 0, sin(k * 0.6) * 0.015)
	match idle_type:
		"look":
			_head(sin(k * 0.5) * 0.7 * _sm(absf(sin(k * 0.25)) * 1.6) + head_yaw, sin(k * 0.33) * 0.12)
			pose("spine", 0, sin(k * 0.5) * 0.08, 0)
		"arms":
			pose("upper_arm.L", -0.55, 0.25, -0.15); pose("forearm.L", -1.75)
			pose("upper_arm.R", -0.6, -0.25, 0.15); pose("forearm.R", -1.7)
			_head(sin(k * 2.2) * 0.18 * g + head_yaw, 0.05)
		"wand":
			pose("upper_arm.R", -(0.15 + 1.0 * g), 0, 0.08 + 0.15 * g); pose("forearm.R", -(0.25 + 0.6 * g))
			pose("hand.R", sin(k * 6.0) * 0.5 * g, cos(k * 6.0) * 0.4 * g, 0)
			_head(-0.1 * g + head_yaw, -0.12 * g)
		"sway":
			pose("spine", 0, 0, sin(k * 0.8) * 0.06)
			pose("thigh.L", 0, 0, sin(k * 0.8) * 0.05); pose("thigh.R", 0, 0, sin(k * 0.8) * 0.05)
			_head(sin(k * 0.4) * 0.25 + head_yaw)
		"tap":
			pose("foot.R", -maxf(0.0, sin(k * 9.0)) * 0.35 * g)
			pose("thigh.R", -0.05 * g)
			_head(sin(k * 0.6) * 0.3 + head_yaw, 0.05)
		"hips":
			pose("upper_arm.L", 0.1, 0, -0.55); pose("forearm.L", -1.3, 0.4, 0)
			pose("upper_arm.R", 0.1, 0, 0.55); pose("forearm.R", -1.3, -0.4, 0)
			_head(sin(k * 0.45) * 0.4 * g + head_yaw)
		"talk":
			var gest := _sm(absf(sin(k * 0.7)) * 1.4)
			pose("upper_arm.R", -(0.25 + 0.45 * gest + sin(k * 3.1) * 0.12 * gest), 0, 0.12)
			pose("forearm.R", -(0.6 + 0.5 * gest))
			pose("upper_arm.L", -(0.1 + 0.25 * gest * maxf(0.0, sin(k * 1.3))), 0, -0.1)
			pose("forearm.L", -(0.4 + 0.4 * gest))
			_head(head_yaw + sin(k * 1.9) * 0.12, sin(k * 2.6) * 0.06 * gest)
		"listen":
			_head(head_yaw + sin(k * 0.3) * 0.08, maxf(0.0, sin(k * 3.2)) * 0.12 * _sm(sin(k * 0.5) * 2.0))
			pose("spine", 0, 0, sin(k * 0.7) * 0.03)
		"scratch":
			pose("upper_arm.R", -(0.2 + 1.9 * g), 0, 0.25 * g); pose("forearm.R", -(0.3 + 1.5 * g))
			pose("hand.R", sin(k * 10.0) * 0.25 * g)
			_head(0.15 * g + head_yaw, 0.15 * g)
