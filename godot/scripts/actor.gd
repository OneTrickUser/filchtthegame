# Spielbare Figur (Filch oder Mrs. Norris): Physik über CharacterBody3D, Animation per Code.
class_name Actor
extends CharacterBody3D

var kind := "filch"
var model: Node3D
var rig: RigHD
var cat_anim: CatHD
var radius := 0.32
var height := 1.7
var walk_speed := 2.5
var speed_mul := 1.0      # z. B. Humpeln
var schleich_plus := 1.0  # „Auf Socken“ aus der Bibliothek
var tempo_plus := 1.0     # gebastelte Stiefel, Gleitwachs, Sprungfedern
var wasser_mul := 1.0     # watet durchs Wasser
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
var trag_flott := false              # trägt etwas, darf damit aber rennen (Butterbier)
var frozen := false
var sitzt := false             # auf Stuhl, Liege …: keine Physik, nur die Haltung
var t := 0.0
var last_safe := Vector3.ZERO
var mop: Node3D
var lantern: HdLantern
var lantern_light: OmniLight3D
var mopping := false
var grab_cd := 0.0
var lantern_mode := 0   # 0 an, 1 aus, 2 weggesteckt (hängt aus am Gürtel), 3 nicht dabei
var step_h := 0.5
var air_peak := 0.0          # höchster Punkt im aktuellen Flug (für Fallschaden)
signal landed(drop: float)
var step_vis := 0.0

func setup(k: String, scene_path: String) -> void:
	kind = k
	collision_layer = 2
	collision_mask = 1 | 16   # Welt + Figuren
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
	if kind == "cat":
		model = HD.norris()
		add_child(model)
		cat_anim = CatHD.new(model)
	else:
		model = HD.filch()
		add_child(model)
		rig = RigHD.new(model, kind)
		mop = HD.mop()
		mop.name = "mop"
		mop.visible = false
		model.add_child(mop)
		lantern = HdLantern.attach(model.find_child("Skeleton3D", true, false) as Skeleton3D)
		lantern_light = lantern.light
	floor_snap_length = 0.35
	floor_max_angle = deg_to_rad(50)
	safe_margin = 0.02

func set_lantern_mode(mode: int) -> void:
	lantern_mode = mode
	if lantern:
		lantern.visible = mode != 3
		lantern.set_on(mode == 0)

func forward() -> Vector3:
	return Vector3(sin(yaw), 0, cos(yaw))

# Hinsetzen (p = Fußpunkt unter der Sitzfläche, h = Sitzhöhe) und wieder aufstehen (danach place_actor)
func setzen(p: Vector3, y: float, h: float) -> void:
	sitzt = true
	frozen = true
	input_dir = Vector3.ZERO
	velocity = Vector3.ZERO
	climb = {}
	global_position = p
	yaw = y
	model.rotation.y = y
	rig.sit = 1.0
	rig.seat_h = h

func aufstehen() -> void:
	sitzt = false
	frozen = false
	rig.sit = 0.0
	rig.seat_h = -1.0

# Geführter Weg ohne Kollision (Leiter hinunter, durch ein Loch in der Wand): Punkte in Weltkoordinaten, je Teilstück Sekunden.
# Unter dem Boden verdeckt ihn der Boden selbst, hinter der Wand die Wand.
var gang: Array = []      # [[von, bis, Dauer, k, sprossen]]
signal gang_fertig
var gang_pause := 0.0
var gang_y := 0.0        # Bodenhöhe: die Kamera taucht nicht mit in den Schacht
func gefuehrt(weg: Array) -> void:
	gang = []
	var von := global_position
	gang_y = von.y
	for w in weg:
		gang_y = maxf(gang_y, (w[0] as Vector3).y)
		gang.append([von, w[0], float(w[1]), 0.0, bool(w[2]) if w.size() > 2 else false])
		von = w[0]
	velocity = Vector3.ZERO
	input_dir = Vector3.ZERO
	climb = {}

func _update_gang(dt: float) -> void:
	var a: Array = gang[0]
	a[3] = minf(1.0, float(a[3]) + dt / maxf(0.01, a[2]))
	var k: float = a[3]
	var alt := global_position
	if a[4]:      # Sprosse für Sprosse
		var n := maxf(1.0, roundf(absf((a[1] as Vector3).y - (a[0] as Vector3).y) / 0.27))
		var f := fmod(k * n, 1.0)
		k = minf(1.0, (floorf(k * n) + smoothstep(0.1, 0.9, f)) / n)
	global_position = (a[0] as Vector3).lerp(a[1], k)
	velocity = Vector3.ZERO
	var h := Vector2(global_position.x - alt.x, global_position.z - alt.z)
	speed = h.length() / maxf(dt, 0.001)
	if speed > 0.2 and not a[4]:
		yaw = lerp_angle(yaw, atan2(h.x, h.y), minf(1.0, dt * 10.0))
	model.rotation.y = yaw
	if a[3] >= 1.0:
		gang.pop_front()
		if gang.is_empty():
			air_peak = global_position.y
			speed = 0.0
			gang_fertig.emit()

func _physics_process(dt: float) -> void:
	t += dt
	gang_pause -= dt
	if not gang.is_empty():
		gang_pause = 0.2
		_update_gang(dt)
		_animate(dt)
		return
	if sitzt:
		velocity = Vector3.ZERO
		speed = 0.0
		_animate(dt)
		return
	if not climb.is_empty():
		_update_climb(dt)
		_animate(dt)
		return
	var target := 0.0
	if input_dir.length() > 0.05 and not frozen:
		target = sneak_speed if sneaking else (run_speed if want_run else walk_speed)
		if carried and not trag_flott:
			target = minf(target, walk_speed * 0.85)
		target *= speed_mul * (schleich_plus if sneaking else tempo_plus)
	target *= wasser_mul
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
	klemm_t = klemm_t + dt if not is_on_floor() and absf(global_position.y - y0) < 0.004 and velocity.y <= 0.0 else 0.0
	if klemm_t > 0.12:
		velocity.y = maxf(velocity.y, -1.0)
	# Stufen nur im Gehen automatisch nehmen – im Sprung nicht (sonst „ploppt“ man auf Kisten)
	if was_floor and is_on_wall() and hv.length() > 0.2:
		_try_step(hv, dt)
	if not was_floor and is_on_floor():
		landed.emit(air_peak - global_position.y)
		if rig: rig.land()
		elif cat_anim: cat_anim.land()
		air_peak = global_position.y
	# Stufen hoch/runter: Körper gleitet sanft nach, statt zu springen
	var dy := global_position.y - y0
	if was_floor and is_on_floor() and velocity.y < 1.0 and absf(dy) > 0.06 and absf(dy) < 0.8 and climb.is_empty():
		step_vis -= dy
	step_vis = clampf(move_toward(step_vis, 0.0, dt * (2.6 + absf(step_vis) * 6.0)), -0.7, 0.7)
	if rig:
		rig.step_off = step_vis
	elif cat_anim:
		model.position.y = step_vis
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
	var air := not is_on_floor() and climb.is_empty() and not sitzt and gang.is_empty() and gang_pause <= 0.0
	if rig:
		rig.air = air
		rig.vy = velocity.y
		rig.climb_ref = climb
		rig.limp = speed_mul < 0.9      # Humpeln nach einem Sturz
		rig.crouch = lerpf(rig.crouch, 1.0 if sneaking else 0.0, minf(1.0, dt * 8.0))
		rig.carrying = carried != null
		rig.mopping = mopping
		rig.animate(speed, dt, t)
		if mop:
			mop.visible = mopping
			if mopping:
				mop.transform = (rig as RigHD).mop_xf
		if lantern:
			lantern.at_hip = lantern_mode == 2 or mopping or carried != null or rig.tinker or not climb.is_empty() or rig.idle_type == "wand" or rig.angel > 0.5
			rig.laterne_in_hand = lantern.visible and not lantern.at_hip
	elif cat_anim:
		cat_anim.air = air
		cat_anim.vy = velocity.y
		cat_anim.crouch = lerpf(cat_anim.crouch, 1.0 if sneaking else 0.0, minf(1.0, dt * 8.0))
		cat_anim.animate(speed, dt, t)

# Springen – oder, wenn vorne eine passende Kante ist, hochziehen
func jump() -> bool:
	if not climb.is_empty() or frozen or no_jump:
		return false
	if steht() and find_ledge():
		return true
	if steht():
		velocity.y = jump_v * jump_mul
		klemm_t = 0.0
		return true
	return false

# auf dem Boden – oder zwischen zwei Sachen eingeklemmt (sinkt nicht mehr, hat aber keinen „Boden“): auch da muss man wegkommen
var klemm_t := 0.0
var jump_mul := 1.0
func steht() -> bool:
	return is_on_floor() or klemm_t > 0.12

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
	var anlauf := 0.6 if kind == "filch" and want_run and is_on_floor() and speed > walk_speed else 0.0      # im Lauf darf man etwas früher abspringen
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * wy, p + Vector3.UP * wy + f * (radius + 0.55 + anlauf), 1)
	q.exclude = [get_rid()]
	var wall := space.intersect_ray(q)
	if wall.is_empty():
		return false
	# 2) Oberkante suchen (Zäune sind nur eine Handbreit dick)
	var top := {}
	for tiefe in ([0.3, 0.06] if kind == "filch" else [0.3]):
		var probe := Vector3(wall.position.x, p.y, wall.position.z) + f * float(tiefe)
		q = PhysicsRayQueryParameters3D.create(probe + Vector3.UP * (lmax + 0.3), probe + Vector3.UP * (lmin - 0.05), 1)
		q.exclude = [get_rid()]
		top = space.intersect_ray(q)
		if not top.is_empty():
			break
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
	# Strahlen aus dem Inneren eines Körpers treffen ihn nicht: Kante im Inneren einer Wand (Kasten in Kasten) ausschließen
	var innen := PhysicsPointQueryParameters3D.new()
	innen.exclude = [get_rid()]
	innen.collision_mask = 1
	for hh in [0.08, height * 0.5, height * 0.85]:
		innen.position = top.position + Vector3.UP * hh
		if not space.intersect_point(innen, 1).is_empty():
			return false
	# Im Sprung über niedrige Hindernisse (Koffer): kein Hochzieh-Ruck, nur etwas mehr Schwung
	if vault and h < 0.6:
		velocity.y = maxf(velocity.y, sqrt(2.0 * gravity * (h + 0.12)))
		return false
	# Zielplatz muss für den ganzen Körper frei sein – steht eine Wand dahinter, weiter vorn auf der Kante bleiben
	var dest := Vector3.INF
	var platz := PhysicsShapeQueryParameters3D.new()
	var kap := CapsuleShape3D.new()
	kap.radius = radius * 0.92
	kap.height = maxf(height - 0.06, kap.radius * 2.0 + 0.01)
	platz.shape = kap
	platz.collision_mask = 1
	platz.exclude = [get_rid()]
	for vor in [radius + 0.05, radius * 0.5, 0.0, -0.15]:
		var z: Vector3 = top.position + f * vor
		platz.transform = Transform3D(Basis(), z + Vector3.UP * (kap.height * 0.5 + 0.05))
		if space.intersect_shape(platz, 1).is_empty():
			dest = z
			break
	if dest == Vector3.INF:
		return false
	if kind == "filch":
		return _kletterart(p, f, h, Vector3(wall.position.x, p.y, wall.position.z), top.position, dest)
	climb = { "start": p, "up": Vector3(p.x, top.position.y, p.z) - f * 0.02, "dest": dest, "k": 0.0, "T1": 0.6 if kind == "filch" else 0.28, "T2": 0.35 if kind == "filch" else 0.18 }
	velocity = Vector3.ZERO
	return true

# Filch klettert je nach Höhe anders: aufsteigen (bis 0,8 m), mit Schwung über Zäune (Flanke), hochstemmen (bis 1,35 m), hochziehen (Mauer)
func _kletterart(p: Vector3, f: Vector3, h: float, wand: Vector3, oben: Vector3, dest: Vector3) -> bool:
	var lauf := Vector2(velocity.x, velocity.z).length()
	velocity = Vector3.ZERO
	if h > 0.5 and h < 1.4 and input_dir.length() > 0.3 and input_dir.normalized().dot(f) > 0.6:
		var ziel := _dahinter(p, f, wand, oben)
		if ziel != Vector3.INF:
			var tempo := maxf(lauf, walk_speed)
			climb = { "start": p, "up": Vector3(p.x, oben.y, p.z), "dest": ziel, "k": 0.0, "T1": clampf(p.distance_to(ziel) / (tempo * 0.75), 0.48, 0.72), "T2": 0.0, "clip": "flanke", "tempo": tempo }
			return true
	if p.distance_to(wand) > radius + 0.56:
		velocity = Vector3(f.x * lauf, 0, f.z * lauf)
		return false
	var art: Array = [0.26, 0.30, "steigen"] if h < 0.8 else ([0.44, 0.32, "climb"] if h < 1.35 else [0.68, 0.38, "climb"])
	climb = { "start": p, "up": Vector3(p.x, oben.y, p.z) - f * 0.02, "dest": dest, "k": 0.0, "T1": art[0], "T2": art[1], "clip": art[2], "tempo": minf(lauf, walk_speed) if h < 0.8 else 0.0 }
	return true

# Ist das Hindernis dünn (Zaun, niedrige Mauer) und dahinter freier Boden auf etwa gleicher Höhe? → Landeplatz
func _dahinter(p: Vector3, f: Vector3, wand: Vector3, oben: Vector3) -> Vector3:
	var space := get_world_3d().direct_space_state
	var kap := CapsuleShape3D.new()
	kap.radius = radius * 0.95
	kap.height = maxf(height - 0.06, kap.radius * 2.0 + 0.01)
	var pq := PhysicsShapeQueryParameters3D.new()
	pq.shape = kap
	pq.collision_mask = 1
	pq.exclude = [get_rid()]
	for dicke in [0.2, 0.35, 0.5, 0.65]:
		var hin: Vector3 = wand + f * (dicke + radius + 0.12)
		var q := PhysicsRayQueryParameters3D.create(Vector3(hin.x, oben.y + 0.3, hin.z), Vector3(hin.x, p.y - 0.7, hin.z), 1)
		q.exclude = [get_rid()]
		var boden := space.intersect_ray(q)
		if boden.is_empty() or boden.normal.y < 0.75 or absf(boden.position.y - p.y) > 0.6 or oben.y - boden.position.y < 0.45:
			continue
		pq.transform = Transform3D(Basis(), boden.position + Vector3.UP * (kap.height * 0.5 + 0.06))
		if not space.intersect_shape(pq, 1).is_empty():
			continue
		# über dem Hindernis muss Platz für den gebückten Körper sein
		var frei := PhysicsRayQueryParameters3D.create(p + Vector3.UP * (oben.y - p.y + 0.75), Vector3(hin.x, oben.y + 0.75, hin.z), 1)
		frei.exclude = [get_rid()]
		if space.intersect_ray(frei).is_empty():
			return boden.position
	return Vector3.INF

func _update_climb(dt: float) -> void:
	var c := climb
	c.k += dt
	if c.get("clip", "") == "flanke":
		var a: Vector3 = c.start
		var b: Vector3 = c.dest
		var x := clampf(c.k / c.T1, 0.0, 1.0)
		var e := lerpf(x, smoothstep(0.0, 1.0, x), 0.35)
		var hoch: float = c.up.y - 0.34                      # Beine sind angezogen: die Füße streifen knapp über die Kante
		var bogen: float = maxf(0.0, hoch - lerpf(a.y, b.y, 0.5)) * 4.0 * e * (1.0 - e)
		global_position = a.lerp(b, e) + Vector3.UP * bogen
		if rig: rig.climb_k = minf(1.0, rig.climb_k + dt * 10.0)
		speed = c.tempo
		if x >= 1.0:
			climb = {}
			air_peak = global_position.y
			velocity = forward() * float(c.tempo)
			if rig: rig.climb_k = 0.0
		return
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
			velocity = forward() * float(c.get("tempo", 0.0)) if input_dir.length() > 0.3 else Vector3.ZERO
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
	trag_flott = false
	if n and n.get_parent():
		n.get_parent().remove_child(n)
	return n
