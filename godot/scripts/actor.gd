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
var speed_mul := 1.0      # z. B. Humpeln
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
var carried: Node3D = null
var frozen := false
var t := 0.0
var last_safe := Vector3.ZERO
var mop: Node3D
var mop_base: Transform3D
var lantern: Node3D
var lantern_glass: MeshInstance3D
var lantern_light: OmniLight3D
var mopping := false
var grab_cd := 0.0
var lantern_mode := 0   # 0 an, 1 aus, 2 weggesteckt
var step_h := 0.5
var air_peak := 0.0          # höchster Punkt im aktuellen Flug (für Fallschaden)
signal landed(drop: float)
var step_vis := 0.0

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
		CatAnim.restyle(model)
		cat_anim = CatAnim.new(model)
	else:
		rig = Rig.new(model, kind)
	mop = model.find_child("mop", true, false)
	if mop:
		mop_base = mop.transform
		mop.visible = false
	_find_lantern()
	floor_snap_length = 0.35
	floor_max_angle = deg_to_rad(50)
	safe_margin = 0.02

# Der Import macht aus den Laternenteilen Knochen + BoneAttachment3D (der Knoten "lantern" wird zum Knochen).
# Teile = alle Anhänge, deren Knochen am Knochen "lantern" hängt.
var lantern_parts: Array = []
func _find_lantern() -> void:
	var sk: Skeleton3D = model.find_child("Skeleton3D", true, false) as Skeleton3D
	var li := sk.find_bone("lantern") if sk else -1
	if li < 0:
		return
	for ba: BoneAttachment3D in sk.find_children("*", "BoneAttachment3D", false, false):
		var bi := sk.find_bone(ba.bone_name)
		if bi >= 0 and (bi == li or sk.get_bone_parent(bi) == li):
			lantern_parts.append(ba)
			if ba.bone_name == "lanternGlass":
				lantern = ba
				for c in ba.get_children():
					if c is MeshInstance3D:
						lantern_glass = c
	if lantern_parts.is_empty():
		return
	if lantern == null:
		lantern = lantern_parts[0]
	if lantern_glass:
		var mat := lantern_glass.get_active_material(0)
		if mat is StandardMaterial3D:
			lantern_glass.material_override = mat.duplicate()
	lantern_light = OmniLight3D.new()
	lantern_light.light_color = Color(1.0, 0.7, 0.32)
	lantern_light.omni_range = 7.0
	lantern_light.light_energy = 0.0
	lantern_light.shadow_enabled = false
	lantern.add_child(lantern_light)

# Wischen: Mopp-Kopf schwingt vor Filch über den Boden, der Stiel zeigt immer in die Hände
var _skel: Skeleton3D
func _place_mop() -> void:
	if _skel == null:
		_skel = model.find_child("Skeleton3D", true, false) as Skeleton3D
	var par := mop.get_parent() as Node3D
	if _skel == null or par == null:
		return
	var bl := _skel.find_bone("handL")
	var br := _skel.find_bone("handR")
	if bl < 0 or br < 0:
		return
	# Handmitte statt Handgelenk (Knochen zeigen entlang ihrer y-Achse)
	var pl := _skel.get_bone_global_pose(bl)
	var pr := _skel.get_bone_global_pose(br)
	var hl := _skel.global_transform * (pl.origin + pl.basis.y.normalized() * 0.07)
	var hr := _skel.global_transform * (pr.origin + pr.basis.y.normalized() * 0.07)
	# Der Stiel läuft durch beide Hände (rechts oben, links tiefer); der Kopf sitzt dort, wo die Linie den Boden trifft
	var top := par.to_local(hr)
	var low := par.to_local(hl)
	var up := top - low
	if up.length() < 0.05:
		return
	up = up.normalized()
	var floor_y := par.to_local(model.to_global(Vector3(0, 0.03, 0))).y
	var head := low - up * ((low.y - floor_y) / maxf(up.y, 0.3))
	var fwd := par.to_local(model.to_global(Vector3(0, 0, 1))) - par.to_local(model.to_global(Vector3.ZERO))
	var x := up.cross(fwd).normalized()
	var z := x.cross(up).normalized()
	mop.transform = Transform3D(Basis(x, up, z), head)

func set_lantern_mode(mode: int) -> void:
	lantern_mode = mode
	if lantern_glass and lantern_glass.material_override is StandardMaterial3D:
		var m := lantern_glass.material_override as StandardMaterial3D
		m.emission_energy_multiplier = 1.6 if mode == 0 else 0.0
		m.albedo_color = Color(1, 0.64, 0.19, 0.85) if mode == 0 else Color(0.35, 0.3, 0.24, 0.6)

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
		target *= speed_mul
	grab_cd -= dt
	if not is_on_floor() and input_dir.length() > 0.3 and velocity.y < 2.5 and grab_cd <= 0.0 and carried == null and not frozen:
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
	# Stufen nur im Gehen automatisch nehmen – im Sprung nicht (sonst „ploppt“ man auf Kisten)
	if was_floor and is_on_wall() and hv.length() > 0.2:
		_try_step(hv, dt)
	if not was_floor and is_on_floor():
		landed.emit(air_peak - global_position.y)
		air_peak = global_position.y
	# Stufen hoch/runter: Körper gleitet sanft nach, statt zu springen
	var dy := global_position.y - y0
	if was_floor and is_on_floor() and velocity.y < 1.0 and absf(dy) > 0.06 and absf(dy) < 0.8 and climb.is_empty():
		step_vis -= dy
	step_vis = clampf(move_toward(step_vis, 0.0, dt * (2.6 + absf(step_vis) * 6.0)), -0.7, 0.7)
	if rig:
		rig.step_off = step_vis
	if is_on_floor():
		last_safe = global_position
	elif global_position.y < last_safe.y - 30.0:
		# Sicherheitsnetz: ins Leere gefallen -> zurück an die letzte sichere Stelle
		global_position = last_safe + Vector3.UP * 0.1
		velocity = Vector3.ZERO
		air_peak = global_position.y
	speed = Vector2(velocity.x, velocity.z).length()
	if input_dir.length() > 0.05 and not frozen:
		yaw = lerp_angle(yaw, atan2(input_dir.x, input_dir.z), minf(1.0, dt * 10.0))
	model.rotation.y = yaw
	_animate(dt)

# Treppenstufen: kurz anheben, vorwärts, wieder absetzen
func _try_step(hv: Vector3, dt: float) -> void:
	# weit genug nach vorn, dass die Kapsel ganz über der Stufenkante steht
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
	if rig:
		rig.air = air
		rig.crouch = lerpf(rig.crouch, 1.0 if sneaking else 0.0, minf(1.0, dt * 8.0))
		rig.carrying = carried != null
		rig.mopping = mopping
		rig.animate(speed, dt, t)
		if mop:
			mop.visible = mopping
			if mopping:
				_place_mop()
		var lv := not mopping and lantern_mode != 2
		for p: Node3D in lantern_parts:
			p.visible = lv
	elif cat_anim:
		cat_anim.air = air
		cat_anim.crouch = lerpf(cat_anim.crouch, 1.0 if sneaking else 0.0, minf(1.0, dt * 8.0))
		cat_anim.animate(speed, dt, t)

# Springen – oder, wenn vorne eine passende Kante ist, hochziehen
func jump() -> bool:
	if not climb.is_empty() or frozen or no_jump:
		return false
	if is_on_floor() and find_ledge():
		return true
	if is_on_floor():
		velocity.y = jump_v
		return true
	return false

func find_ledge(lmin := -1.0, lmax := -1.0, vault := false) -> bool:
	if carried != null:
		return false
	if lmin < 0.0:
		lmin = ledge_min
	if lmax < 0.0:
		lmax = ledge_max
	var space := get_world_3d().direct_space_state
	var p := global_position
	var f := forward()
	# 1) Wand vor uns?
	var wy := maxf(0.1, lmin * 0.6)
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * wy, p + Vector3.UP * wy + f * (radius + 0.55), 1)
	q.exclude = [get_rid()]
	var wall := space.intersect_ray(q)
	if wall.is_empty():
		return false
	# 2) Oberkante suchen
	var probe := Vector3(wall.position.x, p.y, wall.position.z) + f * 0.3
	q = PhysicsRayQueryParameters3D.create(probe + Vector3.UP * (lmax + 0.3), probe + Vector3.UP * (lmin - 0.05), 1)
	q.exclude = [get_rid()]
	var top := space.intersect_ray(q)
	if top.is_empty() or top.normal.y < 0.7:
		return false
	var h: float = top.position.y - p.y
	if h < lmin or h > lmax:
		return false
	# 3) Platz oben?
	q = PhysicsRayQueryParameters3D.create(top.position + Vector3.UP * 0.05, top.position + Vector3.UP * (height * 0.9), 1)
	q.exclude = [get_rid()]
	if not space.intersect_ray(q).is_empty():
		return false
	# Im Sprung über niedrige Hindernisse (Koffer): kein Hochzieh-Ruck, nur etwas mehr Schwung
	if vault and h < 0.6:
		velocity.y = maxf(velocity.y, sqrt(2.0 * gravity * (h + 0.12)))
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
			air_peak = global_position.y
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
