# Realistischer Filch – Testszene: im nächtlichen Burghof herumlaufen und springen
extends Node3D

var player: Player
var world: World
var env: Environment
var sun: DirectionalLight3D
var hud: Label
var fps: Label
var quality := 2

func _ready() -> void:
	_inputs()
	var we := WorldEnvironment.new()
	env = Environment.new()
	var sky := Sky.new()
	var sm := ShaderMaterial.new()
	sm.shader = load("res://scripts/night_sky.gdshader")
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.8
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.1
	env.tonemap_white = 6.0
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.2
	env.ssao_enabled = true
	env.ssao_radius = 1.2
	env.ssao_intensity = 1.6
	env.ssil_enabled = true
	env.ssr_enabled = true
	env.ssr_max_steps = 48
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.018
	env.volumetric_fog_albedo = Color(0.55, 0.6, 0.7)
	env.volumetric_fog_emission = Color(0.006, 0.008, 0.014)
	env.volumetric_fog_anisotropy = 0.4
	env.volumetric_fog_length = 48.0
	env.sdfgi_enabled = true
	env.sdfgi_use_occlusion = true
	env.sdfgi_energy = 0.8
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 0.92
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()   # Mond
	sun.light_color = Color(0.62, 0.72, 1.0)
	sun.light_energy = 0.5
	sun.rotation = Vector3(-0.75, 0.6, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 40.0
	sun.light_angular_distance = 0.5
	add_child(sun)
	world = World.new()
	add_child(world)
	world.build()
	player = Player.new()
	add_child(player)
	player.global_position = Vector3(0, 0.1, 8)
	player.yaw = 0.0
	var cl := CanvasLayer.new()
	add_child(cl)
	hud = Label.new()
	hud.position = Vector2(16, 12)
	hud.text = "WASD laufen · Shift rennen · Leertaste springen · Maus Kamera (klicken) · Mausrad Zoom · L Laterne · F1 Grafik · F11 Vollbild · Esc Maus frei/Beenden"
	hud.add_theme_color_override("font_color", Color(1, 1, 1, 0.75))
	hud.add_theme_font_size_override("font_size", 15)
	cl.add_child(hud)
	fps = Label.new()
	fps.position = Vector2(16, 36)
	fps.add_theme_font_size_override("font_size", 15)
	cl.add_child(fps)
	get_viewport().use_taa = true
	get_viewport().msaa_3d = Viewport.MSAA_2X
	_apply_quality()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if "--preview" in OS.get_cmdline_user_args():
		auto_done = true
		await _preview()

func _inputs() -> void:
	var m := {"vor": [KEY_W, KEY_UP], "zurueck": [KEY_S, KEY_DOWN], "links": [KEY_A, KEY_LEFT], "rechts": [KEY_D, KEY_RIGHT],
		"rennen": [KEY_SHIFT], "springen": [KEY_SPACE]}
	for a in m:
		if not InputMap.has_action(a):
			InputMap.add_action(a)
		for k in m[a]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(a, e)

func _apply_quality() -> void:
	var hi := quality == 2
	env.sdfgi_enabled = hi
	env.ssil_enabled = quality >= 1
	env.ssr_enabled = hi
	env.volumetric_fog_enabled = quality >= 1
	env.ssao_enabled = quality >= 1
	get_viewport().scaling_3d_scale = [0.75, 0.9, 1.0][quality]
	RenderingServer.directional_shadow_atlas_set_size([2048, 4096, 8192][quality], true)
	fps.text = ""

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE:
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			else:
				get_tree().quit()
		elif e.keycode == KEY_F1:
			quality = (quality + 2) % 3
			_apply_quality()
		elif e.keycode == KEY_F11:
			var fs := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if fs else DisplayServer.WINDOW_MODE_FULLSCREEN)

var low_t := 0.0
var auto_done := false
func _process(dt: float) -> void:
	# automatisch eine Stufe runter, wenn es ruckelt
	if not auto_done and Time.get_ticks_msec() > 4000:
		if Engine.get_frames_per_second() < 28:
			low_t += dt
			if low_t > 3.0 and quality > 0:
				quality -= 1
				_apply_quality()
				low_t = 0.0
				if quality == 0:
					auto_done = true
		else:
			low_t = 0.0
		if Time.get_ticks_msec() > 20000:
			auto_done = true
	fps.text = "%d FPS · Grafik: %s" % [Engine.get_frames_per_second(), ["Niedrig", "Mittel", "Hoch"][quality]]

func _shot(name: String) -> void:
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_environment("SHOT_DIR") + "/" + name + ".png")

func _preview() -> void:
	# automatischer Rundgang für Testbilder
	await get_tree().create_timer(1.0).timeout
	await _shot("s_start")
	Input.action_press("vor")
	await get_tree().create_timer(1.2).timeout
	await _shot("s_walk")
	Input.action_press("rennen")
	await get_tree().create_timer(1.0).timeout
	await _shot("s_run")
	Input.action_release("rennen")
	Input.action_press("springen")
	await get_tree().create_timer(0.35).timeout
	Input.action_release("springen")
	await _shot("s_jump")
	Input.action_release("vor")
	await get_tree().create_timer(1.0).timeout
	player.pitch = -0.05
	player.zoom = 1.1
	var sk: Skeleton3D = player.skel
	var hd := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("head"))
	var ey := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("eye.L"))
	print("face=", player.face, " Blickrichtung (Auge-Kopf)=", (ey.origin - hd.origin))
	for yv in [0.0, PI]:
		player.yaw = yv
		await get_tree().create_timer(0.6).timeout
		await _shot("s_face_%d" % int(yv * 10))
	player.yaw = PI * 0.3
	player.zoom = 4.5
	player.pitch = -0.3
	await get_tree().create_timer(0.8).timeout
	await _shot("s_wide")
	get_tree().quit()
