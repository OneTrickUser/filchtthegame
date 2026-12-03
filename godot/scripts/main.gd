# Godot-Test: Prolog am Gleis 9¾ (Laufen, Springen, Hochziehen, Tragen, Mrs. Norris, Einsteigen)
extends Node3D

var station: Station
var ui: GameUI
var filch: Actor
var cat: Actor
var active: Actor
var percy: Npc
var npcs: Array = []
var cam_pivot: Node3D
var spring: SpringArm3D
var camera: Camera3D
var cam_yaw := PI
var cam_pitch := -0.25
var cam_dist := 4.2
var interactables: Array = []
var markers: Array = []
var skip_requested := false
var t := 0.0
var trunk: Node3D
var keys: Node3D
var passed_barrier := false
var cat_stuck := 0.0
var dev_mode := ""
var dev_drive := false
var story_done := false

func _ready() -> void:
	setup_input()
	setup_environment()
	station = Station.new()
	station.build(self)
	ui = GameUI.new()
	add_child(ui)
	spawn_people()
	setup_camera()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dev="):
			dev_mode = a.substr(6)
	if dev_mode != "":
		DevRun.new().run(self, dev_mode)
	else:
		story()

# ---------------- Eingabe ----------------
func add_key(action: String, keys_list: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for k in keys_list:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)

func setup_input() -> void:
	add_key("move_f", [KEY_W, KEY_UP])
	add_key("move_b", [KEY_S, KEY_DOWN])
	add_key("move_l", [KEY_A, KEY_LEFT])
	add_key("move_r", [KEY_D, KEY_RIGHT])
	add_key("run", [KEY_SHIFT])
	add_key("sneak", [KEY_C])
	add_key("jump", [KEY_SPACE])
	add_key("interact", [KEY_E])
	add_key("switch", [KEY_Q])
	add_key("skip", [KEY_N])

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not ui.dialog_active:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		cam_yaw -= e.relative.x * 0.0035
		cam_pitch = clampf(cam_pitch - e.relative.y * 0.003, -1.2, 0.5)
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: cam_dist = maxf(1.8, cam_dist - 0.4)
		if e.button_index == MOUSE_BUTTON_WHEEL_DOWN: cam_dist = minf(8.0, cam_dist + 0.4)
	if e is InputEventKey and e.pressed and e.physical_keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if ui.dialog_active:
		return
	if e.is_action_pressed("sneak") and active == filch:
		filch.sneaking = not filch.sneaking
	if e.is_action_pressed("jump"):
		active.jump()
	if e.is_action_pressed("switch"):
		switch_actor()
	if e.is_action_pressed("skip"):
		skip_requested = true
	if e.is_action_pressed("interact"):
		var it = current_interact()
		if it:
			interactables.erase(it)
			it.on_done.call()

# ---------------- Licht & Atmosphäre ----------------
func setup_environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.42, 0.52, 0.66)
	sm.sky_horizon_color = Color(0.78, 0.8, 0.82)
	sm.ground_horizon_color = Color(0.6, 0.6, 0.6)
	sm.ground_bottom_color = Color(0.3, 0.3, 0.3)
	sm.sun_angle_max = 20.0
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.9
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.05
	env.ssao_enabled = true
	env.ssao_radius = 1.2
	env.ssao_intensity = 2.0
	env.ssil_enabled = true
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.glow_bloom = 0.05
	env.fog_enabled = true
	env.fog_light_color = Color(0.72, 0.74, 0.78)
	env.fog_density = 0.006
	env.fog_sky_affect = 0.3
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.012
	env.volumetric_fog_albedo = Color(0.9, 0.9, 0.92)
	env.volumetric_fog_anisotropy = 0.5
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.05
	env.adjustment_contrast = 1.05
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -62, 0)
	sun.light_color = Color(1.0, 0.93, 0.82)
	sun.light_energy = 1.45
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	sun.light_volumetric_fog_energy = 1.5
	add_child(sun)

# ---------------- Figuren ----------------
func spawn_people() -> void:
	filch = Actor.new()
	filch.setup("filch", "res://models/filch.glb")
	add_child(filch)
	filch.global_position = station.spots.muggle_start
	filch.yaw = PI
	cat = Actor.new()
	cat.setup("cat", "res://models/cat.glb")
	add_child(cat)
	cat.global_position = station.spots.muggle_start + Vector3(0.8, 0, 0.6)
	cat.yaw = PI
	active = filch
	percy = make_npc("percy", station.spots.muggle_start + Vector3(-1.2, 0, -0.6), PI)
	# ein paar Leute in der Halle und auf dem Bahnsteig
	var mum := make_npc("mum", Vector3(7.5, 0, -1.0), -2.2, "adult")
	var k1 := make_npc("kid1", Vector3(6.7, 0, -1.6), -0.9)
	var k2 := make_npc("kid2", Vector3(8.2, 0, -2.0), 0.4)
	for n in [mum, k1, k2]:
		n.look_target = filch
	var k3 := make_npc("kid3", Vector3(-5.0, 0, 18.0), 1.2)
	k3.look_target = filch
	var k4 := make_npc("kid4", Vector3(5.0, 0, -30.0), 0.0)
	k4.look_target = filch
	k4.set_meta("route", [Vector3(5.0, 0, -30.0), Vector3(8.5, 0, -24.0), Vector3(5.5, 0, -12.0), Vector3(4.0, 0, -24.0)])
	var b := make_npc("bomber", Vector3(1.2, 0, -40.0), 2.6)
	b.look_target = filch
	percy.look_target = filch

func make_npc(file: String, pos: Vector3, y: float, kind := "student") -> Npc:
	var n := Npc.new()
	n.setup("res://models/%s.glb" % file, kind, 2.05 if kind == "adult" else 1.9)
	add_child(n)
	n.global_position = pos
	n.face(y)
	npcs.append(n)
	return n

func switch_actor() -> void:
	active = cat if active == filch else filch
	ui.toast("Mrs. Norris" if active == cat else "Argus Filch", 1.2)

# ---------------- Kamera ----------------
func setup_camera() -> void:
	cam_pivot = Node3D.new()
	add_child(cam_pivot)
	spring = SpringArm3D.new()
	spring.spring_length = cam_dist
	spring.collision_mask = 1
	spring.margin = 0.2
	var sh := SphereShape3D.new()
	sh.radius = 0.2
	spring.shape = sh
	cam_pivot.add_child(spring)
	camera = Camera3D.new()
	camera.fov = 62.0
	camera.near = 0.05
	spring.add_child(camera)
	camera.current = true
	cam_pivot.global_position = active.global_position + Vector3.UP * 1.5

func update_camera(dt: float) -> void:
	var h := 1.55 if active == filch else 0.6
	if active == filch and filch.sneaking:
		h = 1.2
	var tgt := active.global_position + Vector3.UP * h
	cam_pivot.global_position = cam_pivot.global_position.lerp(tgt, minf(1.0, dt * 10.0))
	cam_pivot.rotation = Vector3(cam_pitch, cam_yaw, 0)
	var want := cam_dist if active == filch else cam_dist * 0.7
	spring.spring_length = lerpf(spring.spring_length, want, minf(1.0, dt * 6.0))

# ---------------- Spielschleife ----------------
func _process(dt: float) -> void:
	t += dt
	var move := Vector2.ZERO
	if not ui.dialog_active:
		move = Input.get_vector("move_l", "move_r", "move_b", "move_f")
	# Bewegung relativ zur Kamera (Kamera schaut entlang -Z ihres Pivots)
	var fwd := Vector3(-sin(cam_yaw), 0, -cos(cam_yaw))
	var right := Vector3(cos(cam_yaw), 0, -sin(cam_yaw))
	var dir := fwd * move.y + right * move.x
	if dev_drive:
		update_camera(dt)
		return
	active.input_dir = dir
	active.want_run = Input.is_action_pressed("run")
	if active == filch and active.want_run and dir.length() > 0.1:
		filch.sneaking = false
	var other := cat if active == filch else filch
	other.want_run = false
	other.sneaking = false
	if other == cat:
		cat_follow(dt)
	else:
		other.input_dir = Vector3.ZERO
	for n in npcs:
		if n.has_meta("route") and n.arrived():
			var r: Array = n.get_meta("route")
			var i: int = n.get_meta("ri", 0)
			n.set_meta("ri", (i + 1) % r.size())
			n.go([r[(i + 1) % r.size()]], 1.3)
	update_camera(dt)
	update_interact()
	update_markers(dt)
	check_barrier()

func cat_follow(dt: float) -> void:
	var tgt := filch.global_position - filch.forward() * 0.9 + Vector3(sin(filch.yaw + 1.6), 0, cos(filch.yaw + 1.6)) * 0.6
	var d := tgt - cat.global_position
	d.y = 0
	var dist := d.length()
	if dist > 0.5:
		cat.input_dir = d.normalized() * clampf(dist / 1.5, 0.3, 1.0)
		cat.want_run = dist > 4.0
		if cat.speed < 0.3 and cat.is_on_floor():
			cat_stuck += dt
			if cat_stuck > 0.4: cat.jump()
		else:
			cat_stuck = 0.0
	else:
		cat.input_dir = Vector3.ZERO
		cat_stuck = 0.0
	if dist > 14.0 or cat_stuck > 2.0 or absf(cat.global_position.y - filch.global_position.y) > 3.0 and dist > 4.0:
		cat.global_position = filch.global_position - filch.forward() * 1.0 + Vector3.UP * 0.2
		cat.velocity = Vector3.ZERO
		cat_stuck = 0.0

func check_barrier() -> void:
	# Durch die Absperrung zwischen Gleis 9 und 10 laufen
	if not passed_barrier and active.global_position.z < 11.0 and active.global_position.z > 9.5 and absf(active.global_position.x - 4.5) < 1.6:
		passed_barrier = true
		ui.flash()

# ---------------- Interaktionen & Marker ----------------
func add_interact(pos, label: String, on_done: Callable, who := "filch", r := 1.6, cond := Callable()) -> Dictionary:
	var it := { "pos": pos, "label": label, "on_done": on_done, "who": who, "r": r, "cond": cond }
	interactables.append(it)
	return it

func it_pos(it: Dictionary) -> Vector3:
	return it.pos.call() if it.pos is Callable else it.pos

func current_interact():
	if ui.dialog_active:
		return null
	var best = null
	var bd := 1e9
	for it in interactables:
		if it.who != "any" and ((it.who == "filch") != (active == filch)):
			continue
		if it.cond.is_valid() and not it.cond.call():
			continue
		var p := it_pos(it)
		var d := Vector2(p.x - active.global_position.x, p.z - active.global_position.z).length()
		if d < it.r and absf(p.y - active.global_position.y) < 2.0 and d < bd:
			bd = d
			best = it
	return best

func update_interact() -> void:
	var it = current_interact()
	ui.set_prompt(it.label if it else "")

func add_marker(pos) -> Node3D:
	var m := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.0
	cm.bottom_radius = 0.18
	cm.height = 0.35
	m.mesh = cm
	m.rotation.x = PI
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1, 0.85, 0.3)
	mat.emission_enabled = true
	mat.emission = Color(1, 0.75, 0.2)
	mat.emission_energy_multiplier = 2.5
	mat.no_depth_test = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material_override = mat
	m.set_meta("pos", pos)
	add_child(m)
	markers.append(m)
	return m

func remove_marker(m: Node3D) -> void:
	markers.erase(m)
	m.queue_free()

func update_markers(_dt: float) -> void:
	for m in markers:
		var p = m.get_meta("pos")
		var v: Vector3 = p.call() if p is Callable else p
		m.global_position = v + Vector3.UP * (2.4 + sin(t * 3.0) * 0.12)
		m.rotation.y = t * 1.5

# ---------------- Ablauf ----------------
func wait_until(cond: Callable) -> void:
	skip_requested = false
	while not cond.call() and not skip_requested:
		await get_tree().process_frame
	skip_requested = false

func wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func story() -> void:
	ui.set_objective("")
	await get_tree().process_frame
	ui.fade(0.0, 2.0)
	await ui.show_card("Prolog", "Gleis 9¾", "1. September, King's Cross. Ein Hausmeister fährt mit – ob er will oder nicht.", 3.0)
	await ui.say([
		["percy", "Mr. Filch! Professor Dumbledore lässt ausrichten, dass Sie dieses Jahr im Zug mitfahren. Zur … Aufsicht."],
		["filch", "Aufsicht. Dreihundert Bälger in einem Blechkasten. Das nennt er Aufsicht."],
		["percy", "Der Durchgang ist zwischen Gleis 9 und 10. Einfach geradewegs auf die Absperrung zu!"],
		["norris", "Miau."],
	])
	ui.tip("Klick ins Bild für die Maus-Kamera. [b]WASD[/b] laufen · [b]Shift[/b] rennen", 7.0)
	ui.set_objective("Lauf durch die [b]Absperrung zwischen Gleis 9 und 10[/b].")
	var mk := add_marker(station.spots.barrier)
	percy.go([Vector3(3.0, 0, 13.5)], 1.4)
	await wait_until(func(): return filch.global_position.z < 9.0)
	if not passed_barrier:
		passed_barrier = true
		ui.flash()
	remove_marker(mk)
	if filch.global_position.z > 9.0:
		filch.global_position = station.spots.barrier_through
	percy.global_position = Vector3(3.0, 0, 8.0)
	percy.go([Vector3(2.8, 0, 6.0)])
	if cat.global_position.z > 10.0:
		cat.global_position = filch.global_position + Vector3(0.8, 0, 0.5)
	await ui.say([
		["percy", "Willkommen auf Gleis 9¾! Ach – da haben die Erstklässler ihre Koffer quer über den Bahnsteig gestellt."],
		["filch", "Natürlich haben sie das."],
	])
	# Koffer-Reihe
	ui.tip("Mit [b]Leertaste[/b] über die Koffer springen.", 6.0)
	ui.set_objective("Spring über die [b]Kofferreihe[/b].")
	await wait_until(func(): return filch.global_position.z < 2.4)
	percy.global_position = Vector3(2.0, 0, 1.5)
	percy.go([Vector3(5.0, 0, -3.5)])
	await ui.say([
		["percy", "Der Schrankkoffer ganz oben auf den Kisten gehört in den Gepäckwagen."],
		["filch", "Und wer hat ihn da raufgestellt? Ein Troll?"],
	])
	ui.tip("Lauf an die Kisten und drück [b]Leertaste[/b], um dich an der Kante hochzuziehen.", 8.0)
	ui.set_objective("Kletter auf den [b]Kistenstapel[/b] und nimm den [b]Schrankkoffer[/b].")
	trunk = make_trunk()
	add_child(trunk)
	trunk.global_position = station.spots.trunk
	mk = add_marker(station.spots.trunk)
	var got := { "v": false }
	var on_got := func(): got.v = true
	var on_top := func(): return filch.global_position.y > 1.3
	add_interact(station.spots.trunk, "Schrankkoffer nehmen", on_got, "filch", 1.4, on_top)
	await wait_until(func(): return got.v)
	remove_marker(mk)
	filch.carry(trunk)
	ui.set_objective("Bring den Koffer zum [b]Gepäckwagen[/b].")
	mk = add_marker(station.spots.van_door)
	var loaded := { "v": false }
	var on_load := func(): loaded.v = true
	add_interact(station.spots.van_door, "Koffer einladen", on_load, "filch", 1.8)
	await wait_until(func(): return loaded.v)
	remove_marker(mk)
	var tr := filch.drop_carried()
	if tr: tr.queue_free()
	# Schlüssel – nur Mrs. Norris passt durch die Lücke
	percy.global_position = Vector3(1.5, 0, -10.0)
	percy.go([Vector3(5.5, 0, -12.5)])
	await ui.say([
		["percy", "Oh nein. Meine Vertrauensschüler-Schlüssel! Die sind mir hinter die Kisten gefallen."],
		["filch", "Da komme ich nicht durch. Aber jemand anders schon … meine Süße?"],
		["norris", "Miau."],
	])
	ui.tip("Mit [b]Q[/b] zu Mrs. Norris wechseln. Sie passt durch die schmale Lücke.", 8.0)
	ui.set_objective("Hol als [b]Mrs. Norris[/b] die Schlüssel aus der Kistennische und bring sie zu Filch.")
	keys = make_keys()
	add_child(keys)
	keys.global_position = station.spots.keys
	mk = add_marker(station.spots.keys)
	var have := { "v": false }
	var on_have := func(): have.v = true
	add_interact(station.spots.keys, "Schlüssel schnappen", on_have, "cat", 1.0)
	await wait_until(func(): return have.v)
	remove_marker(mk)
	cat.carry(keys, Vector3(0, 0.32, 0.32))
	var filch_pos := func(): return filch.global_position
	mk = add_marker(filch_pos)
	var brought := { "v": false }
	var on_brought := func(): brought.v = true
	add_interact(filch_pos, "Schlüssel bringen", on_brought, "cat", 1.4)
	await wait_until(func(): return brought.v)
	remove_marker(mk)
	var kk := cat.drop_carried()
	if kk: kk.queue_free()
	if active == cat:
		switch_actor()
	await ui.say([
		["filch", "Brave Katze."],
		["percy", "Danke, Mr. Filch! Äh … und Mrs. Norris. Wir sollten einsteigen, der Zug fährt gleich!"],
	])
	percy.go([Vector3(-1.4, 0, -20.0), Vector3(-1.6, 0, -23.0)])
	ui.set_objective("Steig in den [b]Hogwarts-Express[/b] (Tür am zweiten Wagen).")
	mk = add_marker(station.spots.board_door)
	var boarded := { "v": false }
	var on_board := func(): boarded.v = true
	add_interact(station.spots.board_door, "Einsteigen", on_board, "filch", 1.8)
	await wait_until(func(): return boarded.v)
	remove_marker(mk)
	ui.set_objective("")
	for e in station.steam_emitters:
		e.amount_ratio = 1.0
	await ui.say([
		["filch", "Sieben Stunden Zugfahrt. Mit Schülern. Komm, meine Süße – wir suchen uns ein Abteil ganz hinten."],
	])
	await ui.fade(1.0, 1.5)
	story_done = true
	await ui.show_card("Ende des Godot-Tests", "Danke fürs Ausprobieren!", "Gleiche Figuren wie im Browser – neue Engine, neues Licht.", 5.0)

func make_trunk() -> Node3D:
	var g := Node3D.new()
	station.box(Vector3(0, 0.3, 0), Vector3(0.9, 0.55, 0.5), station.M.leather, false, g)
	station.box(Vector3(0, 0.3, 0), Vector3(0.92, 0.06, 0.52), station.M.gold, false, g)
	for x in [-0.42, 0.42]:
		station.box(Vector3(x, 0.3, 0), Vector3(0.06, 0.57, 0.52), station.M.black, false, g)
	return g

func make_keys() -> Node3D:
	var g := Node3D.new()
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.035
	tm.outer_radius = 0.05
	ring.mesh = tm
	ring.material_override = station.M.gold
	ring.rotation.x = PI / 2
	g.add_child(ring)
	for i in 3:
		station.box(Vector3(0.04 + i * 0.02, -0.06, 0), Vector3(0.015, 0.1, 0.005), station.M.gold, false, g).rotation.z = 0.3 - i * 0.3
	return g
