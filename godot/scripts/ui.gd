# Oberfläche: Dialoge, Aufgabe, Hinweise, Interaktions-Anzeige, Überblendung und Titelkarten.
class_name GameUI
extends CanvasLayer

const SPEAKERS := {
	"filch": ["Argus Filch", Color(0.85, 0.7, 0.45)],
	"norris": ["Mrs. Norris", Color(0.75, 0.75, 0.8)],
	"percy": ["Percy Weasley", Color(0.95, 0.55, 0.3)],
	"erzaehler": ["", Color(0.9, 0.88, 0.8)],
}
var font_r: Font = load("res://fonts/Caladea-Regular.ttf")
var font_b: Font = load("res://fonts/Caladea-Bold.ttf")
var font_i: Font = load("res://fonts/Caladea-Italic.ttf")
var fade_rect: ColorRect
var flash_rect: ColorRect
var card: VBoxContainer
var card_small: Label
var card_big: Label
var card_sub: Label
var obj_panel: PanelContainer
var obj_text: RichTextLabel
var tip_panel: PanelContainer
var tip_text: RichTextLabel
var tip_until := 0.0
var prompt: Label
var dlg: PanelContainer
var dlg_name: Label
var dlg_text: RichTextLabel
var dlg_hint: Label
var toast_lbl: Label
var toast_until := 0.0
var help: Label
var dialog_active := false
var _advance := false
var now := 0.0

func parchment(alpha := 0.92) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.95, 0.9, 0.78, alpha)
	s.border_color = Color(0.45, 0.32, 0.18)
	s.set_border_width_all(2)
	s.set_corner_radius_all(6)
	s.content_margin_left = 18; s.content_margin_right = 18
	s.content_margin_top = 12; s.content_margin_bottom = 12
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 8
	return s

func dark(alpha := 0.82) -> StyleBoxFlat:
	var s := parchment()
	s.bg_color = Color(0.1, 0.08, 0.06, alpha)
	s.border_color = Color(0.7, 0.55, 0.3)
	return s

func rich(size: int, col: Color) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.add_theme_font_override("normal_font", font_r)
	r.add_theme_font_override("bold_font", font_b)
	r.add_theme_font_override("italics_font", font_i)
	r.add_theme_font_size_override("normal_font_size", size)
	r.add_theme_font_size_override("bold_font_size", size)
	r.add_theme_font_size_override("italics_font_size", size)
	r.add_theme_color_override("default_color", col)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

func lbl(size: int, col: Color, f: Font = null) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", f if f else font_r)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func place(c: Control, preset: int, l: float, t: float, r: float, b: float) -> void:
	c.set_anchors_preset(preset)
	c.offset_left = l; c.offset_top = t; c.offset_right = r; c.offset_bottom = b

func _ready() -> void:
	layer = 10
	var full := Control.new()
	full.set_anchors_preset(Control.PRESET_FULL_RECT)
	full.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(full)
	# Aufgabe (oben rechts)
	obj_panel = PanelContainer.new()
	obj_panel.add_theme_stylebox_override("panel", parchment())
	place(obj_panel, Control.PRESET_TOP_RIGHT, -470, 24, -24, 24)
	obj_panel.custom_minimum_size = Vector2(440, 0)
	var ov := VBoxContainer.new()
	var oh := lbl(15, Color(0.55, 0.12, 0.1), font_b)
	oh.text = "AUFGABE"
	ov.add_child(oh)
	obj_text = rich(21, Color(0.2, 0.13, 0.08))
	obj_text.custom_minimum_size = Vector2(400, 0)
	ov.add_child(obj_text)
	obj_panel.add_child(ov)
	obj_panel.visible = false
	full.add_child(obj_panel)
	# Hinweis (oben Mitte)
	tip_panel = PanelContainer.new()
	tip_panel.add_theme_stylebox_override("panel", dark())
	place(tip_panel, Control.PRESET_CENTER_TOP, -360, 24, 360, 24)
	tip_panel.custom_minimum_size = Vector2(720, 0)
	tip_text = rich(19, Color(0.96, 0.92, 0.82))
	tip_text.custom_minimum_size = Vector2(680, 0)
	tip_panel.add_child(tip_text)
	tip_panel.visible = false
	full.add_child(tip_panel)
	# Interaktion (unten Mitte)
	prompt = lbl(26, Color(1, 0.96, 0.85), font_b)
	prompt.add_theme_constant_override("outline_size", 8)
	prompt.add_theme_color_override("font_outline_color", Color(0.1, 0.07, 0.04))
	place(prompt, Control.PRESET_CENTER_BOTTOM, -400, -250, 400, -210)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	full.add_child(prompt)
	# Toast
	toast_lbl = lbl(24, Color(1, 0.92, 0.7), font_b)
	toast_lbl.add_theme_constant_override("outline_size", 8)
	toast_lbl.add_theme_color_override("font_outline_color", Color(0.1, 0.07, 0.04))
	place(toast_lbl, Control.PRESET_CENTER, -400, -180, 400, -140)
	toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	full.add_child(toast_lbl)
	# Dialog (unten)
	dlg = PanelContainer.new()
	dlg.add_theme_stylebox_override("panel", parchment(0.95))
	place(dlg, Control.PRESET_CENTER_BOTTOM, -560, -230, 560, -40)
	dlg.custom_minimum_size = Vector2(1120, 150)
	var dv := VBoxContainer.new()
	dlg_name = lbl(24, Color(0.55, 0.12, 0.1), font_b)
	dv.add_child(dlg_name)
	dlg_text = rich(24, Color(0.18, 0.12, 0.07))
	dlg_text.custom_minimum_size = Vector2(1080, 70)
	dv.add_child(dlg_text)
	dlg_hint = lbl(15, Color(0.45, 0.35, 0.25), font_i)
	dlg_hint.text = "Leertaste / Klick: weiter"
	dlg_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	dv.add_child(dlg_hint)
	dlg.add_child(dv)
	dlg.visible = false
	full.add_child(dlg)
	# Steuerung (unten links)
	help = lbl(15, Color(1, 0.95, 0.85, 0.75))
	help.add_theme_constant_override("outline_size", 6)
	help.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	help.text = "WASD laufen · Maus Kamera · Shift rennen · C schleichen · Leertaste springen/hochziehen · E benutzen · Q Filch ↔ Mrs. Norris · N Aufgabe überspringen · Esc Maus frei"
	place(help, Control.PRESET_BOTTOM_LEFT, 20, -34, 1500, -10)
	full.add_child(help)
	# Titelkarte
	card = VBoxContainer.new()
	place(card, Control.PRESET_CENTER, -600, -140, 600, 140)
	card.custom_minimum_size = Vector2(1200, 240)
	card.alignment = BoxContainer.ALIGNMENT_CENTER
	card_small = lbl(26, Color(0.85, 0.7, 0.45), font_b)
	card_big = lbl(72, Color(0.97, 0.93, 0.82), font_b)
	card_sub = lbl(26, Color(0.9, 0.85, 0.75), font_i)
	for l in [card_small, card_big, card_sub]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.add_child(l)
	card.modulate.a = 0.0
	# Blitz (Durchgang) + Schwarzblende
	flash_rect = ColorRect.new()
	flash_rect.color = Color(1, 0.97, 0.9, 0)
	flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	full.add_child(flash_rect)
	fade_rect = ColorRect.new()
	fade_rect.color = Color(0, 0, 0, 1)
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	full.add_child(fade_rect)
	full.add_child(card)

func _process(dt: float) -> void:
	now += dt
	if tip_panel.visible and now > tip_until:
		tip_panel.visible = false
	if toast_lbl.text != "" and now > toast_until:
		toast_lbl.text = ""

func _unhandled_input(e: InputEvent) -> void:
	if not dialog_active:
		return
	if e.is_action_pressed("jump") or e.is_action_pressed("interact") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		_advance = true
		get_viewport().set_input_as_handled()

func advance() -> void:
	_advance = true

func set_objective(t: String) -> void:
	obj_panel.visible = t != ""
	obj_text.text = t

func tip(t: String, sec := 8.0) -> void:
	tip_text.text = "[center]" + t + "[/center]"
	tip_panel.visible = true
	tip_until = now + sec

func toast(t: String, sec := 2.0) -> void:
	toast_lbl.text = t
	toast_until = now + sec

func set_prompt(t: String) -> void:
	prompt.text = ("[E]  " + t) if t != "" else ""

func fade(to: float, sec := 1.0) -> void:
	var tw := create_tween()
	tw.tween_property(fade_rect, "color:a", to, sec)
	await tw.finished

func flash() -> void:
	var tw := create_tween()
	tw.tween_property(flash_rect, "color:a", 0.85, 0.12)
	tw.tween_property(flash_rect, "color:a", 0.0, 0.6)

func show_card(small: String, big: String, sub: String, sec := 3.5) -> void:
	card_small.text = small
	card_big.text = big
	card_sub.text = sub
	var tw := create_tween()
	tw.tween_property(card, "modulate:a", 1.0, 0.8)
	tw.tween_interval(sec)
	tw.tween_property(card, "modulate:a", 0.0, 0.8)
	await tw.finished

func say(lines: Array) -> void:
	dialog_active = true
	dlg.visible = true
	prompt.text = ""
	for ln in lines:
		var sp: Array = SPEAKERS.get(ln[0], [ln[0], Color.WHITE])
		dlg_name.text = sp[0]
		dlg_name.add_theme_color_override("font_color", sp[1].darkened(0.45))
		dlg_text.text = ln[1]
		dlg_text.visible_ratio = 0.0
		_advance = false
		var n := float(ln[1].length())
		var shown := 0.0
		while shown < n:
			await get_tree().process_frame
			shown += get_process_delta_time() * 55.0
			dlg_text.visible_ratio = shown / n
			if _advance:
				_advance = false
				break
		dlg_text.visible_ratio = 1.0
		while not _advance:
			await get_tree().process_frame
		_advance = false
	dlg.visible = false
	dialog_active = false
