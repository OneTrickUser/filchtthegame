# HD-Demo: Burghof + Korridor bei Nacht. Steuerung und Kamera 1:1 wie im Hauptspiel (godot/scripts/main.gd):
# WASD/Pfeile laufen · Shift rennen (Puste) · Strg schleichen (umschalten) · Leertaste springen/hochziehen ·
# Q Mrs. Norris/Filch · L Laterne (an/aus/weg) · Maus Kamera · Mausrad Zoom · Esc Pause
extends Node3D

var world: World
var camera: Camera3D
var cam_pivot: Node3D
var spring: SpringArm3D
var cam_yaw := PI
var cam_pitch := -0.25
var cam_dist := 4.4
var filch: Actor
var cat: Actor
var active: Actor
var sneak_on := false
var stamina := 1.0
var eye_strain := 0.0
var exhausted := false
var t := 0.0
var step_acc := 0.0
var paused := false
var quality := 2
var mouse_sens := 1.0
var invert_y := false
var shots := false
var hud: Hud
var audio: Node
var steps: Array = []
var step_player: AudioStreamPlayer
var wind: AudioStreamPlayer
var breath: GPUParticles3D
var breath_t := 2.0
var inside := false
var cat_stuck := 0.0
var cat_last_dist := 0.0
var fps_acc := 0.0
var fps_n := 0
var auto_done := false
var prints: Prints
var foot_side := 1.0
var cat_step_acc := 0.0

func _ready() -> void:
	shots = "--shots" in OS.get_cmdline_user_args() or "--preview" in OS.get_cmdline_user_args()
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_settings()
	setup_input()
	world = World.new()
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world)
	world.build(quality)
	setup_camera()
	if ResourceLoader.exists("res://assets/char/filch.glb"):
		filch = Actor.new()
		filch.name = "Filch"
		filch.setup("filch", "res://assets/char/filch.glb")
		filch.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(filch)
		_lantern_setup()
		place_actor(filch, world.spawn, PI)
		spring.add_excluded_object(filch.get_rid())
		active = filch
	if ResourceLoader.exists("res://assets/char/norris.glb"):
		cat = Actor.new()
		cat.name = "Norris"
		cat.setup("cat", "res://assets/char/norris.glb")
		cat.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(cat)
		place_actor(cat, world.spawn + Vector3(0.8, 0, 0.6), PI)
		spring.add_excluded_object(cat.get_rid())
	if filch:
		set_camera_behind(filch)
		breath = Fx.breath()
		add_child(breath)
	prints = Prints.new()
	add_child(prints)
	hud = Hud.new()
	add_child(hud)
	hud.main = self
	_audio()
	if "--shots" in OS.get_cmdline_user_args():
		await _shots()
	elif "--preview" in OS.get_cmdline_user_args():
		await _preview()
	elif "--test" in OS.get_cmdline_user_args():
		await _selftest()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		hud.intro()

# ---------------- Einstellungen ----------------
func _load_settings() -> void:
	var cf := ConfigFile.new()
	if cf.load("user://hd_einstellungen.cfg") == OK:
		quality = int(cf.get_value("grafik", "stufe", 2))
		mouse_sens = float(cf.get_value("maus", "empfindlichkeit", 1.0))
		invert_y = bool(cf.get_value("maus", "invert_y", false))
		auto_done = bool(cf.get_value("grafik", "auto_done", false))
	if "--low" in OS.get_cmdline_user_args():
		quality = 0
		auto_done = true

func save_settings() -> void:
	var cf := ConfigFile.new()
	cf.set_value("grafik", "stufe", quality)
	cf.set_value("grafik", "auto_done", auto_done)
	cf.set_value("maus", "empfindlichkeit", mouse_sens)
	cf.set_value("maus", "invert_y", invert_y)
	cf.save("user://hd_einstellungen.cfg")

func set_quality(q: int) -> void:
	quality = clampi(q, 0, 2)
	world.apply_quality(quality)
	get_viewport().use_taa = false      # Godots TAA verwischt Gesicht, Haare und Stoff
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if quality == 0 else Viewport.SCREEN_SPACE_AA_DISABLED
	get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2
	get_viewport().fsr_sharpness = 0.3
	get_viewport().scaling_3d_scale = [0.67, 0.85, 1.0][quality]
	RenderingServer.directional_shadow_atlas_set_size(8192 if quality == 2 else 4096, true)
	if filch and filch.lantern_light:
		filch.lantern_light.shadow_enabled = quality >= 1
	save_settings()

# ---------------- Eingabe (wie Hauptspiel) ----------------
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
	add_key("sneak", [KEY_CTRL])
	add_key("jump", [KEY_SPACE])
	add_key("switch", [KEY_Q])
	add_key("lantern", [KEY_L])
	add_key("interact", [KEY_E])
	add_key("map", [KEY_M])
	add_key("journal", [KEY_J])
	add_key("pause", [KEY_ESCAPE, KEY_P])
	add_key("quality", [KEY_F1])
	add_key("fullscreen", [KEY_F11])

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("fullscreen"):
		var w := get_window()
		w.mode = Window.MODE_WINDOWED if w.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		return
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F3:
		hud.fps_l.visible = not hud.fps_l.visible
		return
	if e.is_action_pressed("pause"):
		toggle_pause()
		return
	if paused:
		return
	if e.is_action_pressed("quality"):
		set_quality((quality + 2) % 3)
		hud.toast("Grafik: " + ["Niedrig", "Mittel", "Hoch"][quality], 1.4)
		return
	if e is InputEventMouseButton and e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		cam_yaw -= e.relative.x * 0.0035 * mouse_sens
		cam_pitch = clampf(cam_pitch - e.relative.y * 0.003 * mouse_sens * (-1.0 if invert_y else 1.0), -1.2, 0.45)
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: cam_dist = maxf(1.8, cam_dist - 0.4)
		if e.button_index == MOUSE_BUTTON_WHEEL_DOWN: cam_dist = minf(9.0, cam_dist + 0.4)
	if active == null:
		return
	if e.is_action_pressed("sneak"):
		sneak_on = not sneak_on
	if e.is_action_pressed("jump"):
		if active.jump() and active == filch:
			stamina = maxf(0.0, stamina - (0.02 if not active.climb.is_empty() else 0.01))
	if e.is_action_pressed("interact") and active == filch:
		var it := world.interact_near(filch.global_position)
		if not it.is_empty():
			hud.say(world.interact_line(it))
			if it.sound == "clank" and audio_clank:
				audio_clank.play()
	if e.is_action_pressed("map"):
		hud.toggle_map()
		if audio_paper: audio_paper.play()
	if e.is_action_pressed("journal"):
		hud.toggle_journal()
		if audio_paper: audio_paper.play()
	if e.is_action_pressed("switch") and cat:
		switch_actor(cat if active == filch else filch)
	if e.is_action_pressed("lantern") and filch:
		filch.set_lantern_mode((filch.lantern_mode + 1) % 3)
		hud.toast(["Laterne an", "Laterne aus", "Laterne weggesteckt"][filch.lantern_mode], 1.0)

func toggle_pause() -> void:
	paused = not paused
	get_tree().paused = paused
	hud.show_pause(paused)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED

func switch_actor(to: Actor) -> void:
	if to == active:
		return
	active = to
	hud.toast("Mrs. Norris" if to == cat else "Argus Filch", 1.2)
	if to == cat and audio_meow:
		audio_meow.play()

func place_actor(a: Actor, p: Vector3, yaw = null) -> void:
	a.global_position = p
	a.velocity = Vector3.ZERO
	a.climb = {}
	a.last_safe = p
	a.air_peak = p.y
	if yaw != null:
		a.yaw = yaw
		a.model.rotation.y = yaw

func set_camera_behind(a: Actor) -> void:
	cam_yaw = a.yaw + PI

# ---------------- Kamera (wie Hauptspiel) ----------------
func setup_camera() -> void:
	cam_pivot = Node3D.new()
	add_child(cam_pivot)
	spring = SpringArm3D.new()
	spring.spring_length = cam_dist
	spring.collision_mask = 1
	spring.margin = 0.25
	var sh := SphereShape3D.new()
	sh.radius = 0.2
	spring.shape = sh
	cam_pivot.add_child(spring)
	camera = Camera3D.new()
	camera.fov = 62.0
	camera.near = 0.05
	camera.far = 800.0
	spring.add_child(camera)
	var attr := CameraAttributesPractical.new()
	attr.dof_blur_far_enabled = false
	camera.attributes = attr
	set_quality(quality)

# Führungslicht nur für die Figuren (Ebene 2): weiches Licht von vorn-seitlich + Kante von hinten, wie am Filmset.
var fill: OmniLight3D
var rim: OmniLight3D
func _figure_light() -> void:
	if fill == null:
		for k in 2:
			var l := OmniLight3D.new()
			l.light_cull_mask = 2
			l.light_volumetric_fog_energy = 0.0
			l.light_indirect_energy = 0.0
			l.omni_range = 6.0
			l.omni_attenuation = 1.0
			l.light_size = 0.05
			l.light_specular = 0.25 if k == 0 else 0.6
			l.shadow_caster_mask = 2
			l.shadow_blur = 1.5
			add_child(l)
			if k == 0: fill = l
			else: rim = l
	var c := get_viewport().get_camera_3d()
	if c == null or active == null:
		return
	var p := active.global_position + Vector3.UP * (1.2 if active == filch else 0.3)
	var back := c.global_position - p
	back.y = 0.0
	back = back.normalized() if back.length() > 0.05 else Vector3.BACK
	var side := back.cross(Vector3.UP)
	fill.global_position = p + back * 1.2 - side * 2.0 + Vector3.UP * 1.7
	rim.global_position = p - back * 1.6 + side * 1.3 + Vector3.UP * 1.2
	fill.light_color = Color(1.0, 0.84, 0.68)
	fill.light_energy = 1.0
	fill.shadow_enabled = quality >= 1
	rim.light_color = Color(0.62, 0.75, 1.0) if not inside else Color(1.0, 0.78, 0.55)
	rim.light_energy = 1.1

func update_camera(dt: float) -> void:
	if active == null:
		return
	_figure_light()
	var h := 1.55 if active == filch else 0.6
	if active == filch and filch.sneaking:
		h = 1.25
	var tgt := active.global_position + Vector3.UP * h
	cam_pivot.global_position = cam_pivot.global_position.lerp(tgt, minf(1.0, dt * 10.0))
	if cam_pivot.global_position.distance_to(tgt) > 6.0:
		cam_pivot.global_position = tgt
	cam_pivot.rotation = Vector3(cam_pitch, cam_yaw, 0)
	var want := cam_dist if active == filch else cam_dist * 0.68
	spring.spring_length = lerpf(spring.spring_length, want, minf(1.0, dt * 6.0))

# ---------------- Spielschleife (wie Hauptspiel) ----------------
func _process(dt: float) -> void:
	if paused or shots:
		if shots:
			update_camera(dt)
		return
	dt = minf(dt, 0.05)
	t += dt
	_auto_quality(dt)
	if active == null:
		return
	var move := Input.get_vector("move_l", "move_r", "move_b", "move_f")
	var fwd := Vector3(-sin(cam_yaw), 0, -cos(cam_yaw))
	var right := Vector3(cos(cam_yaw), 0, -sin(cam_yaw))
	var dir := fwd * move.y + right * move.x
	active.input_dir = dir
	var running := Input.is_action_pressed("run") and dir.length() > 0.1
	if running:
		sneak_on = false
	if stamina <= 0.02:
		exhausted = true
	if exhausted and stamina > 0.3:
		exhausted = false
	if active == filch and running and not exhausted:
		stamina = maxf(0.0, stamina - dt * 0.012)
	else:
		if active == filch:
			running = false
		var standing := dir.length() < 0.1 or active != filch
		stamina = minf(1.0, stamina + dt * (0.2 if standing else 0.08))
	hud.set_stamina(stamina)
	# rote Augen als kleiner Hinweis auf Erschöpfung
	eye_strain = move_toward(eye_strain, 1.0 if exhausted else smoothstep(0.55, 0.08, stamina), dt * 0.8)
	if CharMats.eye_mat:
		CharMats.eye_mat.set_shader_parameter("strain", eye_strain)
	active.want_run = running
	filch.sneaking = sneak_on and active == filch
	if cat:
		var other := cat if active == filch else filch
		other.want_run = false
		other.sneaking = false
		if other == cat:
			cat_follow(dt)
		else:
			other.input_dir = Vector3.ZERO
	if active.speed > 0.3 and active.is_on_floor():
		step_acc += dt * active.speed * (1.4 if active == cat else (1.2 if active.speed < 3.0 else 0.9))
		if step_acc > 1.0:
			step_acc = 0.0
			if not filch.sneaking or active == cat:
				_step(active == cat)
			else:
				_footprint(filch)
	if cat and cat != active and cat.speed > 0.3 and cat.is_on_floor():
		cat_step_acc += dt * cat.speed * 1.4
		if cat_step_acc > 1.0:
			cat_step_acc = 0.0
			_footprint(cat)
	update_camera(dt)
	var ins := active.global_position.z < -21.5
	if ins != inside:
		inside = ins
		var tw := create_tween()
		tw.tween_property(wind, "volume_db", -28.0 if ins else -16.0, 1.2)
	_lantern(dt)
	_breath(dt)
	var near := world.interact_near(filch.global_position) if active == filch else {}
	hud.prompt("E – " + near.label if not near.is_empty() else "")

func cat_follow(dt: float) -> void:
	var tgt := filch.global_position - filch.forward() * 1.1 + Vector3(sin(filch.yaw + 1.6), 0, cos(filch.yaw + 1.6)) * 0.7
	var d := tgt - cat.global_position
	d.y = 0
	var dist := d.length()
	if dist > 0.5:
		cat.input_dir = d.normalized() * clampf(dist / 1.5, 0.3, 1.0)
		cat.want_run = dist > 4.0
		if dist > 1.4 and cat_last_dist - dist < dt * 0.3:
			cat_stuck += dt
			if cat_stuck > 0.4 and cat.is_on_floor():
				cat.jump()
		else:
			cat_stuck = 0.0
	else:
		cat.input_dir = Vector3.ZERO
		cat_stuck = 0.0
	cat_last_dist = dist
	if dist > 18.0 or cat_stuck > 1.6 or (absf(cat.global_position.y - filch.global_position.y) > 3.0 and dist > 4.0):
		place_actor(cat, filch.global_position - filch.forward() * 0.8 + Vector3.UP * 0.1)
		cat_stuck = 0.0

# ---------------- Laterne ----------------
func _lantern_setup() -> void:
	var sk := filch.model.find_child("Skeleton3D", true, false) as Skeleton3D
	if sk == null:
		return
	var ba := BoneAttachment3D.new()
	ba.bone_name = "wrist.R" if sk.find_bone("wrist.R") >= 0 else sk.get_bone_name(0)
	sk.add_child(ba)
	var lan: Node3D
	if ResourceLoader.exists("res://assets/char/laterne.glb"):
		lan = load("res://assets/char/laterne.glb").instantiate()
	else:
		lan = Node3D.new()
	ba.add_child(lan)
	for mi in lan.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		CharMats.lantern(mi as MeshInstance3D)
	lantern_ba = ba
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.66, 0.34)
	l.omni_range = 7.0
	l.light_energy = 0.0
	l.light_size = 0.05
	l.shadow_enabled = quality >= 1
	l.shadow_bias = 0.08
	var holder := Node3D.new()
	holder.name = "LaterneLicht"
	lan.add_child(holder)
	holder.add_child(l)
	var mk := lan.find_child("Licht", true, false) as Node3D
	if mk:
		holder.position = mk.position
	else:
		holder.position = Vector3(0, -0.3, 0)
	filch.lantern = lan
	filch.lantern_light = l
	filch.set_lantern_mode(0)

var lantern_ba: Node3D
var swing := Vector2.ZERO
var swing_v := Vector2.ZERO
var hand_prev := Vector3.ZERO
var hand_vel := Vector3.ZERO

func _lantern(dt: float) -> void:
	if filch == null or filch.lantern_light == null:
		return
	# Laterne hängt am Griff und pendelt frei (Feder-Pendel, angetrieben von der Handbewegung)
	if lantern_ba and dt > 0.0:
		var hp := lantern_ba.global_position
		var v := (hp - hand_prev) / dt
		var acc := (v - hand_vel) / dt
		hand_prev = hp
		hand_vel = v
		acc = acc.limit_length(25.0)      # Ruckler/niedrige Bildrate sollen die Laterne nicht hochschleudern
		var yb := Basis(Vector3.UP, filch.yaw)
		var la := yb.inverse() * acc
		swing_v += (Vector2(la.z, -la.x) * 0.05 - swing * 38.0 - swing_v * 3.2) * dt
		swing += swing_v * dt
		swing = swing.limit_length(0.3)
		filch.lantern.global_basis = yb * Basis(Vector3.RIGHT, swing.x) * Basis(Vector3.BACK, swing.y)
		filch.lantern.global_position = hp + Vector3(0, -0.06, 0) + yb * Vector3(0, 0, 0.03)
	var want := 0.0
	if filch.lantern_mode == 0:
		want = 1.5 if inside else 1.1
		want *= 0.9 + 0.06 * sin(t * 9.0) + 0.04 * sin(t * 23.0)
	filch.lantern_light.light_energy = lerpf(filch.lantern_light.light_energy, want, minf(1.0, dt * 6.0))

func _breath(dt: float) -> void:
	if breath == null or inside:
		return
	breath_t -= dt * (1.0 + filch.speed * 0.25)
	if breath_t <= 0.0:
		breath_t = randf_range(2.6, 3.6)
		var sk := filch.model.find_child("Skeleton3D", true, false) as Skeleton3D
		var p := filch.global_position + Vector3.UP * 1.6 + filch.forward() * 0.12
		if sk and sk.find_bone("head") >= 0:
			var bp := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("head"))
			p = bp.origin + Vector3.UP * 0.06 + filch.forward() * 0.13
		breath.global_position = p
		breath.global_basis = Basis.looking_at(-filch.forward())
		breath.restart()

# ---------------- Ton ----------------
var audio_meow: AudioStreamPlayer
var audio_clank: AudioStreamPlayer
var audio_paper: AudioStreamPlayer
func _audio() -> void:
	for i in 4:
		steps.append(load("res://assets/audio/step%d.wav" % i))
	step_player = AudioStreamPlayer.new()
	step_player.volume_db = -10.0
	add_child(step_player)
	wind = AudioStreamPlayer.new()
	# Loop kommt aus den Importeinstellungen (Datenlänge taugt nicht: der Import ist komprimiert)
	wind.stream = load("res://assets/audio/wind.wav")
	wind.volume_db = -16.0
	add_child(wind)
	if not shots:
		wind.play()
	audio_meow = AudioStreamPlayer.new()
	audio_meow.stream = load("res://assets/audio/meow.wav")
	audio_meow.volume_db = -6.0
	add_child(audio_meow)
	audio_clank = AudioStreamPlayer.new()
	audio_clank.stream = load("res://assets/audio/clank.wav")
	audio_clank.volume_db = -8.0
	add_child(audio_clank)
	audio_paper = AudioStreamPlayer.new()
	audio_paper.stream = load("res://assets/audio/paper.wav")
	audio_paper.volume_db = -8.0
	add_child(audio_paper)

func _footprint(a: Actor) -> void:
	if a.global_position.z < -21.2 or a.global_position.y > 0.3 or not a.is_on_floor():
		return
	var side := Vector3(cos(a.yaw), 0, -sin(a.yaw))
	if a == cat:
		for k in 2:
			foot_side = -foot_side
			prints.add(a.global_position + side * 0.045 * foot_side + a.forward() * (0.12 if k == 0 else -0.1), a.yaw, true)
	else:
		foot_side = -foot_side
		prints.add(a.global_position + side * 0.11 * foot_side, a.yaw, false)

func _step(is_cat: bool) -> void:
	_footprint(cat if is_cat else filch)
	if is_cat:
		return
	step_player.stream = steps[randi() % steps.size()]
	step_player.pitch_scale = randf_range(0.72, 0.82) if not inside else randf_range(0.92, 1.05)
	step_player.play()

# ---------------- automatische Grafikstufe ----------------
func _auto_quality(dt: float) -> void:
	if auto_done or t < 4.0:
		return
	fps_acc += dt
	fps_n += 1
	if fps_acc >= 4.0:
		var fps := fps_n / fps_acc
		fps_acc = 0.0
		fps_n = 0
		if fps < 32.0 and quality > 0:
			set_quality(quality - 1)
			hud.toast("Grafik automatisch auf „%s“ gestellt (%d FPS). F1 wechselt." % [["Niedrig", "Mittel", "Hoch"][quality], int(fps)], 3.0)
		else:
			auto_done = true
			save_settings()

# ---------------- Testbilder ----------------
func _shot(nm: String, frames := 40) -> void:
	for i in frames:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(OS.get_environment("SHOT_DIR") + "/" + nm + ".png")
	print("shot ", nm)

func _shots() -> void:
	var views := [
		["h_tor", Vector3(0, 1.7, 7), Vector3(0, 3, -10)],
		["h_ost", Vector3(-6, 1.7, -2), Vector3(12, 2.5, -8)],
		["h_hoch", Vector3(10, 9, 6), Vector3(-2, 1, -10)],
		["h_arkade", Vector3(-13.8, 1.7, 6), Vector3(-13.5, 1.6, -12)],
		["k_gang", Vector3(0, 1.7, -24.5), Vector3(0, 2.0, -45)],
		["k_fenster", Vector3(2.2, 1.6, -30), Vector3(-3.5, 2.2, -36)],
	]
	var cam := Camera3D.new()
	cam.fov = 62
	cam.near = 0.05
	cam.far = 800
	add_child(cam)
	cam.attributes = camera.attributes
	cam.current = true
	for v in views:
		cam.look_at_from_position(v[1], v[2], Vector3.UP)
		await _shot(v[0])
	get_tree().quit()

# Figur ansehen: Nahaufnahmen + Bewegungen
func _wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func _preview() -> void:
	shots = true
	var cam := Camera3D.new()
	cam.fov = 35
	cam.near = 0.02
	add_child(cam)
	cam.attributes = camera.attributes
	cam.current = true
	place_actor(filch, Vector3(1.5, 0.1, -16.5), 0.0)
	await _wait(10)
	var p := filch.global_position
	var f := filch.forward()
	var r := f.cross(Vector3.UP)
	var only := OS.get_environment("ONLY")
	var views := [
		["p_front", p + f * 3.4 + Vector3.UP * 1.1, p + Vector3.UP * 0.92],
		["p_nah", p + f * 1.9 + r * 0.75 + Vector3.UP * 1.45, p + Vector3.UP * 1.22],
		["p_face", p + f * 0.75 + r * 0.25 + Vector3.UP * 1.62, p + Vector3.UP * 1.6],
		["p_side", p + r * 3.4 + Vector3.UP * 1.1, p + Vector3.UP * 0.92],
		["p_back", p - f * 2.6 + r * 0.8 + Vector3.UP * 1.5, p + Vector3.UP * 1.1],
	]
	if cat:
		place_actor(cat, p + r * 0.9 + f * 0.6, 0.0)
		views.append(["p_cat", p + r * 0.9 + f * 1.9 + Vector3.UP * 0.45, p + r * 0.9 + f * 0.6 + Vector3.UP * 0.22])
		views.append(["p_cat_side", p + r * 2.2 + f * 0.6 + Vector3.UP * 0.4, p + r * 0.9 + f * 0.6 + Vector3.UP * 0.22])
	for v in views:
		if only != "" and not (v[0] in only):
			continue
		cam.look_at_from_position(v[1], v[2], Vector3.UP)
		await _shot(v[0], 24)
	if only == "" or "move" in only:
		for mode in [["p_walk", false, false], ["p_run", true, false], ["p_sneak", false, true]]:
			place_actor(filch, Vector3(-6, 0.1, -2), PI * 0.5)
			filch.want_run = mode[1]
			filch.sneaking = mode[2]
			for i in 50:
				filch.input_dir = Vector3(1, 0, 0)
				await get_tree().process_frame
			var q := filch.global_position
			cam.look_at_from_position(q + Vector3(0.4, 1.2, 3.6), q + Vector3(0.4, 0.9, 0), Vector3.UP)
			await _shot(mode[0], 1)
		filch.input_dir = Vector3.ZERO
	if "ruest" in only:
		cam.look_at_from_position(Vector3(0.9, 1.6, -30.6), Vector3(-2.6, 1.1, -33.0), Vector3.UP)
		await _shot("p_ruest", 24)
	if only == "" or "game" in only:
		# normale Spielkamera hinter Filch
		place_actor(filch, Vector3(0, 0.1, 6.0), PI)
		if cat:
			place_actor(cat, Vector3(0.8, 0.1, 6.6), PI)
		cam_yaw = 0.0
		camera.current = true
		shots = false
		Input.action_press("move_f")
		await _sec(2.2)
		Input.action_release("move_f")
		await _sec(0.5)
		shots = true
		for i in 20:
			update_camera(1.0 / 30.0)
			await get_tree().process_frame
		await _shot("p_game", 1)
		var cam2 := Camera3D.new()
		add_child(cam2)
		cam2.attributes = camera.attributes
		cam2.current = true
		var fp := filch.global_position
		cam2.look_at_from_position(fp + Vector3(1.2, 1.5, 2.6), fp + Vector3(0, 0, 2.0), Vector3.UP)
		await _shot("p_spuren", 12)
		camera.current = true
		place_actor(filch, Vector3(0, 0.1, -30.0), PI)
		for i in 30:
			update_camera(1.0 / 30.0)
			await get_tree().process_frame
		await _shot("p_game_gang", 1)
		hud.toggle_map()
		await _shot("p_map", 3)
		hud.toggle_journal()
		await _shot("p_journal", 3)
		hud.toggle_journal()
		var it := world.interact_near(Vector3(2.4, 0, -33.2))
		place_actor(filch, Vector3(2.4, 0.1, -33.2), PI * 0.5)
		hud.say(world.interact_line(it))
		hud.prompt("E – " + it.label)
		for i in 10:
			update_camera(1.0 / 30.0)
			await get_tree().process_frame
		await _shot("p_tuer", 2)
	get_tree().quit()

# ---------------- Selbsttest der Steuerung (headless) ----------------
var _fails := 0
func _check(name: String, ok: bool, info := "") -> void:
	print(("OK   " if ok else "FEHL ") + name + "  " + info)
	if not ok:
		_fails += 1

func _sec(t: float) -> void:
	await get_tree().create_timer(t).timeout

func _tap(action: String) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	Input.parse_input_event(e)
	await get_tree().process_frame
	var e2 := InputEventAction.new()
	e2.action = action
	e2.pressed = false
	Input.parse_input_event(e2)
	await get_tree().process_frame

func _selftest() -> void:
	auto_done = true
	place_actor(filch, Vector3(5.0, 0.1, 6.0), PI)
	await _sec(1.0)
	_check("Filch steht auf dem Boden", filch.is_on_floor(), str(filch.global_position))
	cam_yaw = 0.0
	Input.action_press("move_f")
	await _sec(1.5)
	_check("Gehen ~2.5 m/s", absf(filch.speed - 2.5) < 0.3, "%.2f" % filch.speed)
	_check("Richtung -Z (Kamera)", filch.velocity.z < -2.0, str(filch.velocity))
	Input.action_press("run")
	var st0 := stamina
	await _sec(1.5)
	_check("Rennen ~4.3 m/s", absf(filch.speed - 4.3) < 0.4, "%.2f" % filch.speed)
	_check("Puste sinkt beim Rennen", stamina < st0, "%.3f -> %.3f" % [st0, stamina])
	var st1 := stamina
	stamina = 0.05
	await _sec(1.5)
	_check("Rote Augen bei Erschöpfung", eye_strain > 0.7, "%.2f" % eye_strain)
	stamina = st1
	_check("Fußspuren im Schnee", prints.items.size() > 3, str(prints.items.size()))
	Input.action_release("run")
	Input.action_release("move_f")
	await _sec(0.6)
	await _tap("sneak")
	_check("Schleichen an", sneak_on and filch.sneaking)
	Input.action_press("move_b")
	await _sec(1.2)
	_check("Schleichen ~1.3 m/s", absf(filch.speed - 1.3) < 0.25, "%.2f" % filch.speed)
	Input.action_press("run")
	await _sec(0.3)
	_check("Rennen beendet Schleichen", not sneak_on)
	Input.action_release("run")
	Input.action_release("move_b")
	await _sec(0.8)
	var y0 := filch.global_position.y
	await _tap("jump")
	await _sec(0.25)
	_check("Sprung hebt ab", filch.global_position.y > y0 + 0.4, "%.2f" % (filch.global_position.y - y0))
	await _sec(1.0)
	_check("Landung", filch.is_on_floor())
	# Fass (1 m) hochziehen
	place_actor(filch, Vector3(-9.6, 0.1, 5.3), 0.0)
	cam_yaw = PI
	await _sec(0.5)
	Input.action_press("move_f")
	await _sec(0.45)
	await _tap("jump")
	Input.action_release("move_f")
	_check("Hochziehen startet", not filch.climb.is_empty())
	await _sec(1.6)
	_check("Auf das Fass geklettert", filch.global_position.y > 0.9, str(filch.global_position))
	place_actor(filch, world.spawn, PI)
	await _sec(0.6)
	# Katze
	if cat:
		await _sec(1.5)
		_check("Katze folgt (nah)", cat.global_position.distance_to(filch.global_position) < 4.0, "%.2f" % cat.global_position.distance_to(filch.global_position))
		await _tap("switch")
		_check("Q wechselt zur Katze", active == cat)
		Input.action_press("move_f")
		await _sec(1.2)
		_check("Katze geht ~3.6 m/s", absf(cat.speed - 3.6) < 0.4, "%.2f" % cat.speed)
		Input.action_release("move_f")
		await _tap("switch")
		_check("Q zurück zu Filch", active == filch)
	else:
		_check("Katze vorhanden", false)
	# Laterne
	var coat := filch.find_child("Mantelstoff", true, false) as CoatSim
	var t0 := Time.get_ticks_usec()
	for i in 60:
		coat.step(1.0 / 60.0)
	var ms := (Time.get_ticks_usec() - t0) / 60000.0
	var worst := 0.0
	for i in coat.pos.size():
		worst = maxf(worst, coat.pos[i].distance_to(filch.global_position))
	_check("Mantelstoff stabil (max. Abstand m)", worst < 1.6, "%.2f" % worst)
	_check("Mantelstoff Rechenzeit ms/Bild", ms < 4.0, "%.2f" % ms)
	await _tap("lantern")
	_check("L: Laterne aus", filch.lantern_mode == 1)
	await _tap("lantern")
	_check("L: Laterne weg", filch.lantern_mode == 2 and not filch.lantern.visible)
	await _tap("lantern")
	_check("L: Laterne an", filch.lantern_mode == 0 and filch.lantern.visible)
	# durch die Tür in den Korridor
	place_actor(filch, Vector3(0, 0.1, -17.5), PI)
	cam_yaw = 0.0          # Blick nach -Z
	await _sec(0.5)
	Input.action_press("move_f")
	await _sec(5.0)
	Input.action_release("move_f")
	_check("Durch die Tür in den Korridor", filch.global_position.z < -26.0 and inside, str(filch.global_position))
	Input.action_press("move_f")
	await _sec(14.0)
	Input.action_release("move_f")
	_check("Korridor-Ende erreicht, nicht durchgefallen", filch.global_position.z < -50.0 and filch.global_position.y > -0.5, str(filch.global_position))
	_check("Wind läuft nahtlos (Loop = ganze Länge)", (wind.stream as AudioStreamWAV).loop_end >= int(wind.stream.get_length() * (wind.stream as AudioStreamWAV).mix_rate) - 2, str((wind.stream as AudioStreamWAV).loop_end))
	# Interaktion, Karte, Tagebuch
	_check("Interaktionspunkte gefunden", world.interact.size() >= 6, str(world.interact.size()))
	place_actor(filch, Vector3(2.4, 0.1, -33.2), PI)
	await _sec(0.3)
	var it := world.interact_near(filch.global_position)
	_check("Tür in Reichweite", not it.is_empty() and it.key == "KTuer", str(it.get("key", "")))
	await _tap("interact")
	_check("E zeigt Text", hud.say_l.text != "", hud.say_l.text)
	await _tap("map")
	_check("M öffnet Karte", hud.map_box.visible)
	await _tap("map")
	_check("M schließt Karte", not hud.map_box.visible)
	await _tap("journal")
	_check("J öffnet Tagebuch", hud.journal_box.visible)
	await _tap("journal")
	# Pause
	await _tap("pause")
	_check("Pause an", get_tree().paused)
	await _tap("pause")
	_check("Pause aus", not get_tree().paused)
	print("SELBSTTEST: %d Fehler" % _fails)
	get_tree().quit()
