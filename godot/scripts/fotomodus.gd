# Fotomodus (Pausenmenü): Das Spiel steht still, die Kamera fliegt frei um Filch herum.
# Bilder landen im Bilder-Ordner unter „Filch“.
class_name Fotomodus
extends CanvasLayer

const WEIT := 14.0         # so weit darf die Kamera von Filch weg
const FILTER := ["Ohne Filter", "Tagesprophet (schwarz-weiß)", "Altes Foto", "Mondlicht", "Kräftig"]

const POSEN := ["Wie gerade eben", "Wischen", "Schimpfen", "Schleichen", "Werkeln", "Sitzen"]

var pose := 0
var pose_an := false
var g
var cam: Camera3D
var alt: Camera3D
var env: Environment
var env_alt := {}
var leiste: PanelContainer
var info: Label
var blitz: ColorRect
var yaw := 0.0
var neigung := 0.0
var roll := 0.0
var filter := 0
var bild_nr := 0
var speichert := false
var gut := false
var zeit := 0.0

static func start(game) -> void:
	var f := Fotomodus.new()
	f.g = game
	game.add_child(f)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 50
	alt = g.get_viewport().get_camera_3d()
	cam = Camera3D.new()
	g.add_child(cam)
	cam.global_transform = alt.global_transform
	cam.fov = alt.fov
	cam.near = 0.03
	cam.far = alt.far
	cam.cull_mask = alt.cull_mask
	cam.process_mode = Node.PROCESS_MODE_ALWAYS
	cam.current = true
	var e := cam.global_basis.get_euler()
	neigung = e.x
	yaw = e.y
	g._figur_ebene(g.active, false)
	env = g.world_env.environment
	for k in ["adjustment_enabled", "adjustment_saturation", "adjustment_contrast", "adjustment_brightness", "adjustment_color_correction"]:
		env_alt[k] = env.get(k)
	g.ui.pause_menu.visible = false
	g.ui.visible = false
	_bauen()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _bauen() -> void:
	leiste = PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.07, 0.05, 0.04, 0.82)
	st.border_color = Color(0.72, 0.56, 0.28)
	st.set_border_width_all(2)
	st.set_corner_radius_all(6)
	st.set_content_margin_all(12)
	leiste.add_theme_stylebox_override("panel", st)
	leiste.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	leiste.grow_horizontal = Control.GROW_DIRECTION_BOTH
	leiste.grow_vertical = Control.GROW_DIRECTION_BEGIN
	leiste.offset_bottom = -22
	info = Label.new()
	info.add_theme_font_override("font", load("res://fonts/Caladea-Bold.ttf"))
	info.add_theme_font_size_override("font_size", 19)
	info.add_theme_color_override("font_color", Color(0.98, 0.92, 0.78))
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	leiste.add_child(info)
	add_child(leiste)
	blitz = ColorRect.new()
	blitz.color = Color(1, 1, 1, 0)
	blitz.set_anchors_preset(Control.PRESET_FULL_RECT)
	blitz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(blitz)
	_text()

func _text(extra := "") -> void:
	var t := "[Maus] Blick · [W A S D] fliegen · [R/F] hoch/runter · [Mausrad] Zoom · [Q/E] kippen · [Tab] %s · [P] Pose: %s\n[Enter/Linksklick] Foto · [H] Leiste ausblenden · [Esc] zurück"
	if Pad.an:
		t = "[R-Stick] Blick · [L-Stick] fliegen · [RT/LT] hoch/runter · [Kreuz ↑↓] Zoom · [LB/RB] kippen · [X] %s · [Y] Pose: %s\n[A] Foto · [R-Stick drücken] Leiste ausblenden · [B] zurück"
	info.text = (extra + "\n" if extra != "" else "") + t % [FILTER[filter], POSEN[pose]]

func _input(e: InputEvent) -> void:
	get_viewport().set_input_as_handled()
	if speichert or zeit < 0.25:
		return
	if e is InputEventMouseMotion:
		var k: float = 0.0022 * cam.fov / 60.0
		yaw -= e.relative.x * k
		neigung = clampf(neigung - e.relative.y * k, -1.45, 1.45)
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam.fov = maxf(12.0, cam.fov * 0.93)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam.fov = minf(100.0, cam.fov / 0.93)
		elif e.button_index == MOUSE_BUTTON_LEFT:
			foto()
	elif e is InputEventJoypadButton and e.pressed:
		match e.button_index:
			JOY_BUTTON_B, JOY_BUTTON_START:
				ende()
			JOY_BUTTON_A:
				foto()
			JOY_BUTTON_X:
				setze_filter((filter + 1) % FILTER.size())
			JOY_BUTTON_Y:
				setze_pose((pose + 1) % POSEN.size())
			JOY_BUTTON_RIGHT_STICK:
				leiste.visible = not leiste.visible
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_ESCAPE:
				ende()
			KEY_ENTER, KEY_KP_ENTER:
				foto()
			KEY_H:
				leiste.visible = not leiste.visible
			KEY_P:
				setze_pose((pose + 1) % POSEN.size())
			KEY_TAB:
				setze_filter((filter + 1) % FILTER.size())

func setze_filter(i: int) -> void:
	filter = i
	for k in env_alt:
		env.set(k, env_alt[k])
	env.adjustment_enabled = true
	match i:
		1:
			env.adjustment_saturation = 0.0
			env.adjustment_contrast = 1.28
		2:
			env.adjustment_saturation = 0.0
			env.adjustment_contrast = 1.18
			env.adjustment_color_correction = _verlauf(Color(0.10, 0.055, 0.03), Color(0.66, 0.49, 0.32), Color(1.0, 0.93, 0.76))
		3:
			env.adjustment_saturation = 0.25
			env.adjustment_color_correction = _verlauf(Color(0.0, 0.01, 0.05), Color(0.30, 0.43, 0.60), Color(0.88, 0.97, 1.0))
		4:
			env.adjustment_saturation = 1.4
			env.adjustment_contrast = 1.16
	_text()

# Filch posiert, während der Rest der Welt stillsteht
func setze_pose(i: int) -> void:
	var f: Actor = g.filch
	if g.active != f:            # Mrs. Norris posiert nicht auf Befehl
		_text("Mrs. Norris ist eine Katze. Sie macht, was SIE will.")
		return
	pose = i
	pose_an = true
	f.process_mode = Node.PROCESS_MODE_ALWAYS
	f.set_physics_process(false)
	f.mopping = i == 1
	f.rig.talk = i == 2
	f.sneaking = i == 3
	f.rig.tinker = i == 4
	f.rig.sit = 1.0 if i == 5 else 0.0
	f.rig.seat_h = 0.30 if i == 5 else -1.0
	_text()

func _pose_ende() -> void:
	var f: Actor = g.filch
	if not pose_an:
		return
	f.mopping = false
	f.rig.talk = false
	f.rig.tinker = false
	f.sneaking = false
	f.rig.sit = 0.0
	f.rig.seat_h = -1.0
	f.process_mode = Node.PROCESS_MODE_PAUSABLE
	f.set_physics_process(true)

func _verlauf(a: Color, b: Color, c: Color) -> GradientTexture1D:
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	gr.colors = PackedColorArray([a, b, c])
	var t := GradientTexture1D.new()
	t.gradient = gr
	t.width = 256
	return t

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	zeit += dt
	if pose_an:
		var f: Actor = g.filch
		f.t += dt
		f.speed = 0.0
		f._animate(dt)
	if speichert:
		return
	var v := Vector3.ZERO
	var taste := func(k: Key) -> float: return 1.0 if Input.is_physical_key_pressed(k) else 0.0
	v.x = taste.call(KEY_D) - taste.call(KEY_A)
	v.z = taste.call(KEY_S) - taste.call(KEY_W)
	v.y = taste.call(KEY_R) - taste.call(KEY_F)
	roll = clampf(roll + (taste.call(KEY_Q) - taste.call(KEY_E)) * dt * 0.6, -0.8, 0.8)
	if Pad.an and g.pad:
		var p: Pad = g.pad
		var l := Vector2(p._achse(JOY_AXIS_LEFT_X), p._achse(JOY_AXIS_LEFT_Y))
		if l.length() > 0.2:
			v += Vector3(l.x, 0, l.y)
		v.y += p._achse(JOY_AXIS_TRIGGER_RIGHT) - p._achse(JOY_AXIS_TRIGGER_LEFT)
		var r := p.stick_rechts() * dt * 1.8 * cam.fov / 60.0
		yaw -= r.x
		neigung = clampf(neigung - r.y, -1.45, 1.45)
		var knopf := func(b: JoyButton) -> float: return 1.0 if p.pads().any(func(d): return Input.is_joy_button_pressed(d, b)) else 0.0
		roll = clampf(roll + (knopf.call(JOY_BUTTON_LEFT_SHOULDER) - knopf.call(JOY_BUTTON_RIGHT_SHOULDER)) * dt * 0.6, -0.8, 0.8)
		cam.fov = clampf(cam.fov * (1.0 + (knopf.call(JOY_BUTTON_DPAD_DOWN) - knopf.call(JOY_BUTTON_DPAD_UP)) * dt), 12.0, 100.0)
	bewege(v * dt * (4.5 if Input.is_physical_key_pressed(KEY_SHIFT) else 1.8))

func bewege(v: Vector3) -> void:
	cam.global_basis = Basis.from_euler(Vector3(neigung, yaw, 0.0)) * Basis(Vector3.BACK, roll)
	if v == Vector3.ZERO:
		return
	var von := cam.global_position
	var ziel := von + Basis(Vector3.UP, yaw) * Vector3(v.x, 0, 0) + cam.global_basis * Vector3(0, 0, v.z) + Vector3(0, v.y, 0)
	var mitte: Vector3 = g.active.global_position + Vector3(0, 1.2, 0)
	if ziel.distance_to(mitte) > WEIT and ziel.distance_to(mitte) > von.distance_to(mitte):
		return
	# nicht durch Wände und Boden fliegen
	var q := PhysicsRayQueryParameters3D.create(von, ziel + (ziel - von).normalized() * 0.18, 1 | 4)
	var h := cam.get_world_3d().direct_space_state.intersect_ray(q)
	if not h.is_empty():
		return
	cam.global_position = ziel

func ordner() -> String:
	var b := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	if b == "" or not DirAccess.dir_exists_absolute(b):
		b = OS.get_user_data_dir()
	b = b.path_join("Filch")
	DirAccess.make_dir_recursive_absolute(b)
	return b

func foto() -> void:
	if speichert:
		return
	speichert = true
	var war := leiste.visible
	leiste.visible = false
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := g.get_viewport().get_texture().get_image() as Image
	bild_nr += 1
	var t := Time.get_datetime_dict_from_system()
	var name_ := "Filch_%04d-%02d-%02d_%02d-%02d-%02d.png" % [t.year, t.month, t.day, t.hour, t.minute, t.second]
	var pfad := ordner().path_join(name_)
	var ok := img != null and img.save_png(pfad) == OK
	g.audio.play("click", 0.0, 1.3)
	blitz.color.a = 0.85
	create_tween().tween_property(blitz, "color:a", 0.0, 0.35)
	leiste.visible = war
	_text("Gespeichert: %s" % pfad if ok else "Das Foto konnte nicht gespeichert werden.")
	speichert = false
	gut = gut or ok

func ende() -> void:
	_pose_ende()
	for k in env_alt:
		env.set(k, env_alt[k])
	if is_instance_valid(alt):
		alt.current = true
	cam.queue_free()
	g.ui.visible = true
	g.ui.pause_menu.visible = true
	g.pause_time = Time.get_ticks_msec()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if gut:
		g.erfolge.gib("foto")
	queue_free()
