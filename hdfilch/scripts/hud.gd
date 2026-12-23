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

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 5
	font = SystemFont.new()
	(font as SystemFont).font_names = PackedStringArray(["Georgia", "Times New Roman", "DejaVu Serif", "serif"])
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
	_build_pause()

func intro() -> void:
	intro_l.text = "FILCH – HD-Demo\nWASD laufen · Shift rennen · Strg schleichen · Leertaste springen/hochziehen\nQ Mrs. Norris · L Laterne · Maus Kamera · Mausrad Zoom · F1 Grafik · F11 Vollbild · Esc Pause"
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

func _process(dt: float) -> void:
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
