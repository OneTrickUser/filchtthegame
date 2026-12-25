# Spielfigur – Bewegungslogik 1:1 aus dem Hauptspiel (godot/scripts/actor.gd): gleiche Geschwindigkeiten,
# Sprung, Hochziehen an Kanten, Stufen, Schleichen. Nur die Darstellung ist neu (Mocap-Animationen statt Code-Rig).
class_name Actor
extends CharacterBody3D

var kind := "filch"
var model: Node3D
var anim: AnimCtl
var radius := 0.32
var height := 1.7
var walk_speed := 2.5
var speed_mul := 1.0
var no_jump := false
var run_speed := 4.3
var sneak_speed := 1.3
var jump_v := 6.6
var gravity := 22.0
var ledge_min := 0.95
var ledge_max := 1.9
var yaw := 0.0
var speed := 0.0
var input_dir := Vector3.ZERO
var want_run := false
var sneaking := false
var climb := {}
var frozen := false
var t := 0.0
var last_safe := Vector3.ZERO
var grab_cd := 0.0
var step_h := 0.5
var air_peak := 0.0
signal landed(drop: float)
var step_vis := 0.0
var crouch := 0.0
var lantern: Node3D
var lantern_light: OmniLight3D
var lantern_mode := 0

func setup(k: String, scene_path: String) -> void:
	kind = k
	collision_layer = 2
	collision_mask = 1
	if kind == "cat":
		radius = 0.18; height = 0.45
		walk_speed = 3.6; run_speed = 6.5; sneak_speed = 2.0; jump_v = 6.8
		ledge_min = 0.5; ledge_max = 1.6
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = radius
	cap.height = maxf(height, radius * 2.0 + 0.01)
	cs.shape = cap
	cs.position.y = cap.height / 2.0
	add_child(cs)
	model = Node3D.new()
	add_child(model)
	var inst: Node3D = load(scene_path).instantiate()
	model.add_child(inst)
	for mi in inst.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		(mi as MeshInstance3D).layers = 2       # keine Fußspur-Decals auf der Figur
		CharMats.apply(mi as MeshInstance3D)
	anim = AnimCtl.new()
	anim.setup(inst, kind)
	anim.walk_ref = walk_speed
	anim.run_ref = run_speed
	anim.sneak_ref = sneak_speed
	add_child(anim.tree)
	floor_snap_length = 0.35
	floor_max_angle = deg_to_rad(50)
	safe_margin = 0.02

func forward() -> Vector3:
	return Vector3(sin(yaw), 0, cos(yaw))

func set_lantern_mode(mode: int) -> void:
	lantern_mode = mode
	if lantern:
		lantern.visible = mode != 2
		for mi in lantern.find_children("*", "MeshInstance3D", true, false):
			if String(mi.name).begins_with("Flamme"):
				(mi as MeshInstance3D).visible = mode == 0
			var m = (mi as MeshInstance3D).get_active_material(0)
			if m is ShaderMaterial:
				(m as ShaderMaterial).set_shader_parameter("on", 1.0 if mode == 0 else 0.0)

func _physics_process(dt: float) -> void:
	t += dt
	if not climb.is_empty():
		_update_climb(dt)
		_animate(dt)
		return
	var target := 0.0
	if input_dir.length() > 0.05 and not frozen:
		target = sneak_speed if sneaking else (run_speed if want_run else walk_speed)
		target *= speed_mul
	grab_cd -= dt
	if not is_on_floor() and input_dir.length() > 0.3 and velocity.y < 2.5 and grab_cd <= 0.0 and not frozen:
		grab_cd = 0.08
		if find_ledge(0.15, 1.15 if kind == "filch" else 0.8, true):
			_animate(dt)
			return
	var hv := input_dir.limit_length(1.0) * target
	var k := minf(1.0, dt * (10.0 if is_on_floor() else 5.0))
	velocity.x = lerpf(velocity.x, hv.x, k)
	velocity.z = lerpf(velocity.z, hv.z, k)
	if not is_on_floor():
		velocity.y -= gravity * dt
	var y0 := global_position.y
	var was_floor := is_on_floor()
	if was_floor:
		air_peak = y0
	else:
		air_peak = maxf(air_peak, y0)
	move_and_slide()
	if was_floor and is_on_wall() and hv.length() > 0.2:
		_try_step(hv, dt)
	if not was_floor and is_on_floor():
		landed.emit(air_peak - global_position.y)
		anim.land()
		air_peak = global_position.y
	var dy := global_position.y - y0
	if was_floor and is_on_floor() and velocity.y < 1.0 and absf(dy) > 0.06 and absf(dy) < 0.8 and climb.is_empty():
		step_vis -= dy
	step_vis = clampf(move_toward(step_vis, 0.0, dt * (2.6 + absf(step_vis) * 6.0)), -0.7, 0.7)
	model.position.y = step_vis
	if is_on_floor():
		last_safe = global_position
	elif global_position.y < last_safe.y - 30.0:
		global_position = last_safe + Vector3.UP * 0.1
		velocity = Vector3.ZERO
		air_peak = global_position.y
	speed = Vector2(velocity.x, velocity.z).length()
	if input_dir.length() > 0.05 and not frozen:
		yaw = lerp_angle(yaw, atan2(input_dir.x, input_dir.z), minf(1.0, dt * 10.0))
	model.rotation.y = yaw
	_animate(dt)

func _try_step(hv: Vector3, dt: float) -> void:
	var motion := hv.normalized() * maxf(hv.length() * dt, radius * 0.75)
	var from := global_transform
	if test_move(from, Vector3.UP * step_h):
		return
	var up := from.translated(Vector3.UP * step_h)
	if test_move(up, motion):
		return
	var moved := up.translated(motion)
	var kc := KinematicCollision3D.new()
	if test_move(moved, Vector3.DOWN * (step_h + 0.05), kc) and kc.get_normal().y > 0.7:
		var np := moved.origin + kc.get_travel()
		if np.y > global_position.y + 0.02:
			global_position = np
			velocity.y = 0.0

func _animate(dt: float) -> void:
	var air := not is_on_floor() and climb.is_empty()
	crouch = lerpf(crouch, 1.0 if sneaking else 0.0, minf(1.0, dt * 8.0))
	anim.update(dt, speed, air, crouch, velocity.y, climb)

func jump() -> bool:
	if not climb.is_empty() or frozen or no_jump:
		return false
	if is_on_floor() and find_ledge():
		return true
	if is_on_floor():
		velocity.y = jump_v
		anim.jump()
		return true
	return false

func find_ledge(lmin := -1.0, lmax := -1.0, vault := false) -> bool:
	if lmin < 0.0:
		lmin = ledge_min
	if lmax < 0.0:
		lmax = ledge_max
	var space := get_world_3d().direct_space_state
	var p := global_position
	var f := forward()
	var wy := maxf(0.1, lmin * 0.6)
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * wy, p + Vector3.UP * wy + f * (radius + 0.55), 1)
	q.exclude = [get_rid()]
	var wall := space.intersect_ray(q)
	if OS.has_environment("LEDGE_DEBUG"):
		print("ledge wall ", p, " ", wall.get("position"), " ", wall.get("normal"))
	if wall.is_empty():
		return false
	var probe := Vector3(wall.position.x, p.y, wall.position.z) + f * 0.3
	q = PhysicsRayQueryParameters3D.create(probe + Vector3.UP * (lmax + 0.3), probe + Vector3.UP * (lmin - 0.05), 1)
	q.exclude = [get_rid()]
	var top := space.intersect_ray(q)
	if OS.has_environment("LEDGE_DEBUG"):
		print("ledge top ", top.get("position"), " ", top.get("normal"))
	if top.is_empty() or top.normal.y < 0.7:
		return false
	var h: float = top.position.y - p.y
	if h < lmin or h > lmax:
		return false
	q = PhysicsRayQueryParameters3D.create(top.position + Vector3.UP * 0.05, top.position + Vector3.UP * (height * 0.9), 1)
	q.exclude = [get_rid()]
	var above := space.intersect_ray(q)
	if OS.has_environment("LEDGE_DEBUG"):
		print("ledge above ", above.get("position"), " ", above.get("collider"))
	if not above.is_empty():
		return false
	if vault and h < 0.6:
		velocity.y = maxf(velocity.y, sqrt(2.0 * gravity * (h + 0.12)))
		return false
	var dest: Vector3 = top.position + f * (radius + 0.05)
	climb = { "start": p, "up": Vector3(p.x, top.position.y, p.z) - f * 0.02, "dest": dest, "k": 0.0, "T1": 0.6 if kind == "filch" else 0.28, "T2": 0.35 if kind == "filch" else 0.18, "h": h }
	velocity = Vector3.ZERO
	return true

func _update_climb(dt: float) -> void:
	var c := climb
	c.k += dt
	var T1: float = c.T1
	var T2: float = c.T2
	if c.k < T1:
		var e := smoothstep(0.0, 1.0, c.k / T1)
		global_position = (c.start as Vector3).lerp(c.up, e)
	else:
		var e2 := smoothstep(0.0, 1.0, (c.k - T1) / T2)
		global_position = (c.up as Vector3).lerp(c.dest, e2)
		if c.k >= T1 + T2:
			climb = {}
			air_peak = global_position.y
	speed = 0.0
