# Bildschirm-Anzeigen: Puste-Leiste, Hinweise, Start-Einblendung, Pausemenü (Grafik, Maus, Beenden)
class_name Hud
extends CanvasLayer

var main
var bar: ProgressBar
var bar_box: Control
var toast_l: Label
var toast_t := 0.0
var pause_box: Control
var intro_l: Label
var q_btn: Button
var sens_l: Label
var font: Font
var say_l: Label
var say_t := 0.0
var prompt_l: Label
var map_box: Control
var journal_box: Control
var map_draw: Control
var fps_l: Label          # F3: Bilder pro Sekunde, Grafikstufe, Grafikkarte

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 5
	font = SystemFont.new()
	(font as SystemFont).font_names = PackedStringArray(["Georgia", "Times New Roman", "DejaVu Serif", "serif"])
	fps_l = Label.new()
	fps_l.position = Vector2(16, 12)
	fps_l.visible = false
	fps_l.add_theme_color_override("font_color", Color(0.8, 1.0, 0.7))
	fps_l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	fps_l.add_theme_constant_override("outline_size", 6)
	add_child(fps_l)
	var tm := Timer.new()
	tm.wait_time = 0.5
	tm.autostart = true
	tm.timeout.connect(func():
		if fps_l.visible:
			fps_l.text = "%d FPS · %s · %s · %dx%d" % [Engine.get_frames_per_second(), ["Niedrig", "Mittel", "Hoch"][main.quality],
				RenderingServer.get_video_adapter_name(), get_window().size.x, get_window().size.y])
	add_child(tm)
	# Puste
	bar_box = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.04, 0.03, 0.45)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10; sb.content_margin_right = 10; sb.content_margin_top = 6; sb.content_margin_bottom = 6
	bar_box.add_theme_stylebox_override("panel", sb)
	bar_box.anchor_left = 0.0; bar_box.anchor_top = 1.0; bar_box.anchor_bottom = 1.0
	bar_box.offset_left = 24; bar_box.offset_top = -58; bar_box.offset_bottom = -24; bar_box.offset_right = 250
	add_child(bar_box)
	var hb := HBoxContainer.new()
	bar_box.add_child(hb)
	var lb := Label.new()
	lb.text = "Puste"
	lb.add_theme_font_override("font", font)
	lb.add_theme_color_override("font_color", Color(0.92, 0.86, 0.72))
	hb.add_child(lb)
	bar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(160, 12)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.max_value = 1.0
	bar.show_percentage = false
	var fg := StyleBoxFlat.new(); fg.bg_color = Color(0.55, 0.75, 0.9); fg.set_corner_radius_all(4)
	var bg := StyleBoxFlat.new(); bg.bg_color = Color(0.1, 0.1, 0.12, 0.8); bg.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("fill", fg)
	bar.add_theme_stylebox_override("background", bg)
	hb.add_child(bar)
	bar_box.modulate.a = 0.0
	# Hinweise
	toast_l = Label.new()
	toast_l.add_theme_font_override("font", font)
	toast_l.add_theme_font_size_override("font_size", 22)
	toast_l.add_theme_color_override("font_color", Color(0.95, 0.9, 0.78))
	toast_l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	toast_l.add_theme_constant_override("shadow_offset_x", 2)
	toast_l.add_theme_constant_override("shadow_offset_y", 2)
	toast_l.anchor_left = 0.5; toast_l.anchor_right = 0.5; toast_l.anchor_top = 0.78
	toast_l.offset_left = -400; toast_l.offset_right = 400
	toast_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_l.modulate.a = 0.0
	add_child(toast_l)
	intro_l = Label.new()
	intro_l.add_theme_font_override("font", font)
	intro_l.add_theme_font_size_override("font_size", 18)
	intro_l.add_theme_color_override("font_color", Color(0.9, 0.86, 0.76))
	intro_l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	intro_l.add_theme_constant_override("shadow_offset_x", 2)
	intro_l.add_theme_constant_override("shadow_offset_y", 2)
	intro_l.position = Vector2(28, 22)
	intro_l.modulate.a = 0.0
	add_child(intro_l)
	# Filchs Sprechzeile (unten, kursiv-ähnlich)
	say_l = Label.new()
	say_l.add_theme_font_override("font", font)
	say_l.add_theme_font_size_override("font_size", 24)
	say_l.add_theme_color_override("font_color", Color(1.0, 0.93, 0.8))
	say_l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	say_l.add_theme_constant_override("shadow_offset_x", 2)
	say_l.add_theme_constant_override("shadow_offset_y", 2)
	say_l.anchor_left = 0.5; say_l.anchor_right = 0.5; say_l.anchor_top = 0.86
	say_l.offset_left = -520; say_l.offset_right = 520
	say_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	say_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(say_l)
	prompt_l = Label.new()
	prompt_l.add_theme_font_override("font", font)
	prompt_l.add_theme_font_size_override("font_size", 20)
	prompt_l.add_theme_color_override("font_color", Color(0.95, 0.88, 0.62))
	prompt_l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	prompt_l.add_theme_constant_override("shadow_offset_x", 2)
	prompt_l.add_theme_constant_override("shadow_offset_y", 2)
	prompt_l.anchor_left = 0.5; prompt_l.anchor_right = 0.5; prompt_l.anchor_top = 0.62
	prompt_l.offset_left = -300; prompt_l.offset_right = 300
	prompt_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(prompt_l)
	_build_map()
	_build_journal()
	_build_pause()

func intro() -> void:
	intro_l.text = "FILCH – HD-Demo\nWASD laufen · Shift rennen · Strg schleichen · Leertaste springen/hochziehen · E prüfen\nQ Mrs. Norris · L Laterne · M Karte · J Notizen · Maus Kamera · Mausrad Zoom · F1 Grafik · F11 Vollbild · Esc Pause"
	var tw := create_tween()
	tw.tween_property(intro_l, "modulate:a", 1.0, 1.5)
	tw.tween_interval(9.0)
	tw.tween_property(intro_l, "modulate:a", 0.0, 2.0)

func toast(s: String, sec := 1.6) -> void:
	toast_l.text = s
	toast_l.modulate.a = 1.0
	toast_t = sec

func set_stamina(v: float) -> void:
	bar.value = v
	var want := 1.0 if v < 0.98 else 0.0
	bar_box.modulate.a = move_toward(bar_box.modulate.a, want, get_process_delta_time() * 2.0)
	var fg: StyleBoxFlat = bar.get_theme_stylebox("fill")
	fg.bg_color = Color(0.55, 0.75, 0.9) if not main.exhausted else Color(0.85, 0.4, 0.3)

func say(t: String) -> void:
	say_l.text = t
	say_l.modulate.a = 1.0
	say_t = 3.5

func prompt(t: String) -> void:
	if prompt_l.text != t:
		prompt_l.text = t

func _parchment() -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.86, 0.79, 0.62, 0.97)
	sb.border_color = Color(0.45, 0.33, 0.2)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(4)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 12
	sb.content_margin_left = 26; sb.content_margin_right = 26; sb.content_margin_top = 20; sb.content_margin_bottom = 20
	p.add_theme_stylebox_override("panel", sb)
	p.anchor_left = 0.5; p.anchor_right = 0.5; p.anchor_top = 0.5; p.anchor_bottom = 0.5
	p.visible = false
	add_child(p)
	return p

func _ink(l: Label, size: int) -> void:
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color(0.25, 0.15, 0.08))

func _build_map() -> void:
	map_box = _parchment()
	map_box.offset_left = -330; map_box.offset_right = 330; map_box.offset_top = -330; map_box.offset_bottom = 330
	var vb := VBoxContainer.new()
	map_box.add_child(vb)
	var t := Label.new(); t.text = "Burghof & Nordkorridor"; _ink(t, 28)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(t)
	map_draw = Control.new()
	map_draw.custom_minimum_size = Vector2(600, 540)
	map_draw.draw.connect(_draw_map)
	vb.add_child(map_draw)

func _mp(x: float, z: float) -> Vector2:
	# Welt (x -17..17, z 11..-59) -> Karte
	return Vector2(300 + x * 7.2, 40 + (11.0 - z) * 7.0)

func _draw_map() -> void:
	var ink := Color(0.3, 0.18, 0.09)
	var faint := Color(0.3, 0.18, 0.09, 0.35)
	var c := map_draw
	# Hof
	c.draw_rect(Rect2(_mp(-16.5, 10), _mp(16.5, -21) - _mp(-16.5, 10)), ink, false, 3.0)
	for sx in [-1.0, 1.0]:
		c.draw_line(_mp(sx * 11.65, 9.6), _mp(sx * 11.65, -20.6), faint, 2.0)
		for k in 9:
			c.draw_circle(_mp(sx * 11.65, 8.0 - k * 3.55), 2.5, ink)
	c.draw_arc(_mp(0, -4), 1.3 * 7.2, 0, TAU, 24, ink, 2.0)
	c.draw_line(_mp(-2.0, 10), _mp(2.0, 10), Color(0.86, 0.79, 0.62), 4.0)
	# Korridor
	c.draw_rect(Rect2(_mp(-3.3, -22.4), _mp(3.3, -58) - _mp(-3.3, -22.4)), ink, false, 3.0)
	c.draw_line(_mp(-1.7, -21), _mp(1.7, -21), Color(0.86, 0.79, 0.62), 5.0)
	var lbl := func(txt: String, p: Vector2):
		c.draw_string(font, p, txt, HORIZONTAL_ALIGNMENT_CENTER, 200, 16, ink)
	lbl.call("Brunnen", _mp(0, -4) + Vector2(-100, 26))
	lbl.call("Westarkade", _mp(-14, -5) + Vector2(-100, 0))
	lbl.call("Ostarkade", _mp(14, -5) + Vector2(-100, 0))
	lbl.call("Haupttor", _mp(0, 10) + Vector2(-100, 20))
	lbl.call("Nordkorridor", _mp(0, -40) + Vector2(-100, 0))
	# Figuren
	if main and main.filch:
		var p: Vector3 = main.filch.global_position
		var mp := _mp(p.x, p.z)
		var f: Vector3 = main.filch.forward()
		c.draw_circle(mp, 7, Color(0.55, 0.1, 0.08))
		c.draw_line(mp, mp + Vector2(f.x, -f.z) * 16, Color(0.55, 0.1, 0.08), 3.0)
		c.draw_string(font, mp + Vector2(10, -8), "Ich", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.55, 0.1, 0.08))
	if main and main.cat:
		var q: Vector3 = main.cat.global_position
		c.draw_circle(_mp(q.x, q.z), 5, Color(0.35, 0.3, 0.25))
		c.draw_string(font, _mp(q.x, q.z) + Vector2(8, 14), "Mrs. Norris", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.35, 0.3, 0.25))

func toggle_map() -> void:
	journal_box.visible = false
	map_box.visible = not map_box.visible
	map_draw.queue_redraw()

func _build_journal() -> void:
	journal_box = _parchment()
	journal_box.offset_left = -360; journal_box.offset_right = 360; journal_box.offset_top = -260; journal_box.offset_bottom = 260
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	journal_box.add_child(vb)
	var t := Label.new(); t.text = "Nachtrunde – Notizen"; _ink(t, 28)
	vb.add_child(t)
	var b := Label.new()
	b.text = "• Hof: Schnee bis zu den Knöcheln. Spuren prüfen – wer war nach Sperrstunde draußen?\n" + \
		"• Haupttor verriegelt lassen. Schlüssel am Gürtel. NICHT verlieren.\n" + \
		"• Rüstungen im Nordkorridor schon wieder verdreht. Peeves.\n" + \
		"• Fässer an der Westarkade: Stinkbomben-Geruch. Weasleys?\n" + \
		"• Mrs. Norris kontrolliert die Arkaden. Gutes Mädchen.\n\n" + \
		"Tasten: E prüfen · M Karte · J Notizen · L Laterne · Q Mrs. Norris"
	_ink(b, 19)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size = Vector2(660, 0)
	vb.add_child(b)

func toggle_journal() -> void:
	map_box.visible = false
	journal_box.visible = not journal_box.visible

func _process(dt: float) -> void:
	if say_t > 0.0:
		say_t -= dt
		if say_t <= 0.0:
			create_tween().tween_property(say_l, "modulate:a", 0.0, 0.6)
	if map_box.visible:
		map_draw.queue_redraw()
	if toast_t > 0.0:
		toast_t -= dt
		if toast_t <= 0.0:
			create_tween().tween_property(toast_l, "modulate:a", 0.0, 0.5)

func _btn(txt: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = txt
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", 22)
	b.custom_minimum_size = Vector2(340, 46)
	b.pressed.connect(cb)
	return b

func _build_pause() -> void:
	pause_box = ColorRect.new()
	(pause_box as ColorRect).color = Color(0.02, 0.02, 0.04, 0.6)
	pause_box.anchor_right = 1.0; pause_box.anchor_bottom = 1.0
	pause_box.visible = false
	add_child(pause_box)
	var vb := VBoxContainer.new()
	vb.anchor_left = 0.5; vb.anchor_right = 0.5; vb.anchor_top = 0.5; vb.anchor_bottom = 0.5
	vb.offset_left = -170; vb.offset_right = 170; vb.offset_top = -170; vb.offset_bottom = 170
	vb.add_theme_constant_override("separation", 12)
	pause_box.add_child(vb)
	var title := Label.new()
	title.text = "Pause"
	title.add_theme_font_override("font", font)
	title.add_theme_font_size_override("font_size", 40)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(title)
	vb.add_child(_btn("Weiter", func(): main.toggle_pause()))
	q_btn = _btn("", func():
		main.set_quality((main.quality + 2) % 3)
		_refresh())
	vb.add_child(q_btn)
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	var m1 := _btn("–", func():
		main.mouse_sens = maxf(0.2, main.mouse_sens - 0.1); main.save_settings(); _refresh())
	m1.custom_minimum_size = Vector2(46, 46)
	sens_l = Label.new()
	sens_l.add_theme_font_override("font", font)
	sens_l.add_theme_font_size_override("font_size", 20)
	sens_l.custom_minimum_size = Vector2(230, 0)
	sens_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var m2 := _btn("+", func():
		main.mouse_sens = minf(3.0, main.mouse_sens + 0.1); main.save_settings(); _refresh())
	m2.custom_minimum_size = Vector2(46, 46)
	hb.add_child(m1); hb.add_child(sens_l); hb.add_child(m2)
	vb.add_child(hb)
	vb.add_child(_btn("Maus Y umkehren", func():
		main.invert_y = not main.invert_y; main.save_settings(); _refresh()))
	vb.add_child(_btn("Beenden", func(): get_tree().quit()))

func _refresh() -> void:
	q_btn.text = "Grafik: " + ["Niedrig", "Mittel", "Hoch"][main.quality]
	sens_l.text = "Maus: %.1f%s" % [main.mouse_sens, " (Y umgekehrt)" if main.invert_y else ""]

func show_pause(v: bool) -> void:
	_refresh()
	pause_box.visible = v
