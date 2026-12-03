# Spielbare Figur (Filch oder Mrs. Norris): Physik über CharacterBody3D, Animation per Code.
class_name Actor
extends CharacterBody3D

var kind := "filch"
var model: Node3D
var rig: Rig
var cat_anim: CatAnim
var radius := 0.32
var height := 1.7
var walk_speed := 2.5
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
var carried: Node3D = null
var frozen := false
var t := 0.0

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
	model = load(scene_path).instantiate()
	add_child(model)
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if kind == "cat":
		cat_anim = CatAnim.new(model)
	else:
		rig = Rig.new(model, kind)
	floor_snap_length = 0.35
	floor_max_angle = deg_to_rad(50)
	safe_margin = 0.02

func forward() -> Vector3:
	return Vector3(sin(yaw), 0, cos(yaw))

func _physics_process(dt: float) -> void:
	t += dt
	if not climb.is_empty():
		_update_climb(dt)
		_animate(dt)
		return
	var target := 0.0
	if input_dir.length() > 0.05 and not frozen:
		target = sneak_speed if sneaking else (run_speed if want_run else walk_speed)
		if carried:
			target = minf(target, walk_speed * 0.85)
	var hv := input_dir.limit_length(1.0) * target
	var k := minf(1.0, dt * (10.0 if is_on_floor() else 5.0))
	velocity.x = lerpf(velocity.x, hv.x, k)
	velocity.z = lerpf(velocity.z, hv.z, k)
	if not is_on_floor():
		velocity.y -= gravity * dt
	move_and_slide()
	speed = Vector2(velocity.x, velocity.z).length()
	if input_dir.length() > 0.05 and not frozen:
		yaw = lerp_angle(yaw, atan2(input_dir.x, input_dir.z), minf(1.0, dt * 10.0))
	model.rotation.y = yaw
	_animate(dt)

func _animate(dt: float) -> void:
	var air := not is_on_floor() and climb.is_empty()
	if rig:
		rig.air = air
		rig.crouch = lerpf(rig.crouch, 1.0 if sneaking else 0.0, minf(1.0, dt * 8.0))
		rig.carrying = carried != null
		rig.animate(speed, dt, t)
	elif cat_anim:
		cat_anim.air = air
		cat_anim.crouch = lerpf(cat_anim.crouch, 1.0 if sneaking else 0.0, minf(1.0, dt * 8.0))
		cat_anim.animate(speed, dt, t)

# Springen – oder, wenn vorne eine passende Kante ist, hochziehen
func jump() -> void:
	if not climb.is_empty() or frozen:
		return
	if find_ledge():
		return
	if is_on_floor() and carried == null:
		velocity.y = jump_v

func find_ledge() -> bool:
	if carried != null:
		return false
	var space := get_world_3d().direct_space_state
	var p := global_position
	var f := forward()
	# 1) Wand vor uns?
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * (ledge_min * 0.6), p + Vector3.UP * (ledge_min * 0.6) + f * (radius + 0.55), 1)
	var wall := space.intersect_ray(q)
	if wall.is_empty():
		return false
	# 2) Oberkante suchen
	var probe := Vector3(wall.position.x, p.y, wall.position.z) + f * 0.3
	q = PhysicsRayQueryParameters3D.create(probe + Vector3.UP * (ledge_max + 0.3), probe + Vector3.UP * (ledge_min - 0.05), 1)
	var top := space.intersect_ray(q)
	if top.is_empty() or top.normal.y < 0.7:
		return false
	var h: float = top.position.y - p.y
	if h < ledge_min or h > ledge_max:
		return false
	# 3) Platz oben?
	q = PhysicsRayQueryParameters3D.create(top.position + Vector3.UP * 0.05, top.position + Vector3.UP * (height * 0.9), 1)
	if not space.intersect_ray(q).is_empty():
		return false
	var dest: Vector3 = top.position + f * (radius + 0.05)
	climb = { "start": p, "up": Vector3(p.x, top.position.y, p.z) - f * 0.02, "dest": dest, "k": 0.0, "T1": 0.6 if kind == "filch" else 0.28, "T2": 0.35 if kind == "filch" else 0.18 }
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
		if rig: rig.climb_k = minf(1.0, rig.climb_k + dt * 8.0)
	else:
		var e2 := smoothstep(0.0, 1.0, (c.k - T1) / T2)
		global_position = (c.up as Vector3).lerp(c.dest, e2)
		if rig: rig.climb_k = 1.0 - e2
		if c.k >= T1 + T2:
			climb = {}
			if rig: rig.climb_k = 0.0
	speed = 0.0

func carry(n: Node3D, offset := Vector3(0, 1.05, 0.38)) -> void:
	carried = n
	if n.get_parent():
		n.get_parent().remove_child(n)
	model.add_child(n)
	n.position = offset
	n.rotation = Vector3.ZERO

func drop_carried() -> Node3D:
	var n := carried
	carried = null
	if n and n.get_parent():
		n.get_parent().remove_child(n)
	return n
