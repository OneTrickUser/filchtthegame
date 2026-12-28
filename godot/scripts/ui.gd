# Oberfläche: HUD, Dialoge mit Porträts, Aufgabe, Hinweise, Interaktion, Entdeckt-Anzeige, Menüs, Überblendungen.
class_name GameUI
extends CanvasLayer

const SPEAKERS := {
	"filch": ["Argus Filch", Color(0.85, 0.7, 0.45)],
	"norris": ["Mrs. Norris", Color(0.75, 0.75, 0.8)],
	"baron": ["Der Blutige Baron", Color(0.7, 0.8, 0.9)],
	"katze": ["Mrs. Norris (denkt)", Color(0.86, 0.82, 0.95)],
	"pince": ["Madam Pince", Color(0.80, 0.70, 0.86)],
	"pomfrey": ["Madam Pomfrey", Color(0.92, 0.72, 0.72)],
	"krummbein": ["Krummbein", Color(0.95, 0.6, 0.3)],
	"percy": ["Percy Weasley", Color(0.95, 0.55, 0.3)],
	"peeves": ["Peeves", Color(1.0, 0.55, 0.15)],
	"fred": ["Fred Weasley", Color(0.95, 0.5, 0.25)],
	"george": ["George Weasley", Color(0.95, 0.5, 0.25)],
	"schueler": ["Schüler", Color(0.4, 0.65, 0.35)],
	"argus": ["Argus, elf Jahre", Color(0.85, 0.7, 0.45)],
	"mutter": ["Mrs. Filch", Color(0.8, 0.6, 0.55)],
	"junge": ["Ein Junge mit Brille", Color(0.9, 0.6, 0.45)],
	"erzaehler": ["", Color(0.9, 0.88, 0.8)],
	"sinistra": ["Professor Sinistra", Color(0.62, 0.70, 0.95)],
	"koenig": ["Der weiße König", Color(0.93, 0.88, 0.74)],
	"myrte": ["Maulende Myrte", Color(0.66, 0.82, 0.95)],
	"nick": ["Der Fast Kopflose Nick", Color(0.66, 0.82, 0.95)],
	"moench": ["Der Dicke Mönch", Color(0.66, 0.82, 0.95)],
	"hagrid": ["Rubeus Hagrid", Color(0.75, 0.55, 0.35)],
	"quirrell": ["Professor Quirrell", Color(0.7, 0.55, 0.75)],
	"mcgonagall": ["Professor McGonagall", Color(0.45, 0.7, 0.45)],
	"trelawney": ["Professor Trelawney", Color(0.75, 0.62, 0.85)],
	"snape": ["Professor Snape", Color(0.6, 0.6, 0.65)],
	"hermine": ["Hermine Granger", Color(0.9, 0.6, 0.45)],
	"dumbledore": ["Albus Dumbledore", Color(0.75, 0.7, 0.95)],
	"draco": ["Draco Malfoy", Color(0.8, 0.85, 0.75)],
	"lucius": ["Lucius Malfoy (Schulrat)", Color(0.85, 0.85, 0.8)],
	"troll": ["Troll", Color(0.55, 0.62, 0.42)],
	"feder": ["Protokollant Kniffel", Color(0.72, 0.62, 0.48)],
	"turban": ["Eine gedämpfte Stimme", Color(0.62, 0.45, 0.80)],
	"postbrief": ["Der Brief", Color(0.86, 0.78, 0.60)],
	"brief": ["Brief vom Schulrat", Color(0.55, 0.8, 0.55)],
	"harry": ["Harry Potter", Color(0.85, 0.65, 0.45)],
	"ron": ["Ron Weasley", Color(0.95, 0.55, 0.3)],
	"lockhart": ["Gilderoy Lockhart", Color(0.95, 0.8, 0.45)],
	"lupin": ["Remus Lupin", Color(0.8, 0.7, 0.5)],
	"moody": ["Alastor Moody", Color(0.85, 0.65, 0.4)],
	"fleur": ["Fleur Delacour", Color(0.6, 0.8, 1.0)],
	"balai": ["Monsieur Balai (Beauxbatons)", Color(0.6, 0.78, 1.0)],
	"schrubb": ["Igor Schrubb (Durmstrang)", Color(0.8, 0.45, 0.35)],
	"krum": ["Viktor Krum", Color(0.85, 0.4, 0.35)],
	"dame": ["Die fette Dame", Color(0.95, 0.6, 0.75)],
	"dobby": ["Dobby", Color(0.7, 0.8, 0.6)],
	"koch": ["Tilly, Küchenchef", Color(0.85, 0.75, 0.55)],
	"winky": ["Winky", Color(0.75, 0.8, 0.95)],
	"neville": ["Neville Longbottom", Color(0.75, 0.6, 0.45)],
	"tonks": ["Nymphadora Tonks", Color(0.95, 0.5, 0.8)],
	"umbridge": ["Dolores Umbridge (Schulrat)", Color(1.0, 0.65, 0.78)],
	"slughorn": ["Horace Slughorn (Schulrat)", Color(0.85, 0.75, 0.45)],
	"molly": ["Mrs. Weasley", Color(0.95, 0.6, 0.35)],
	"augusta": ["Mrs. Longbottom (Augusta)", Color(0.65, 0.75, 0.55)],
	"xeno": ["Xenophilius Lovegood", Color(1.0, 0.85, 0.4)],
	"filch_alt": ["Filch", Color(0.95, 0.75, 0.4)],
	"pringle": ["Apollyon Pringle", Color(0.8, 0.78, 0.7)],
	"james": ["James Potter", Color(0.95, 0.6, 0.45)],
	"sirius": ["Sirius Black", Color(0.75, 0.75, 0.9)],
	"remus": ["Remus Lupin", Color(0.85, 0.75, 0.55)],
	"peter": ["Peter Pettigrew", Color(0.8, 0.7, 0.6)],
	"gryf": ["Godric Gryffindor", Color(0.92, 0.45, 0.32)], "sly": ["Salazar Slytherin", Color(0.55, 0.80, 0.55)], "huff": ["Helga Hufflepuff", Color(0.95, 0.80, 0.35)], "rav": ["Rowena Ravenclaw", Color(0.55, 0.68, 0.98)], "humble": ["Hankerton Humble", Color(0.88, 0.76, 0.58)], "peevesb": ["Peeves (gemalt)", Color(0.95, 0.65, 0.35)],
	"s3": ["Theo Quirl", Color(0.85, 0.75, 0.55)],
	"amycus": ["Amycus Carrow", Color(0.85, 0.42, 0.36)],
	"alecto": ["Alecto Carrow", Color(0.90, 0.45, 0.50)],
	"funk": ["Aus dem Radio", Color(0.95, 0.80, 0.45)],
	"norman": ["Norman Feudel", Color(0.62, 0.78, 0.74)],
	"gus": ["Gus Besen", Color(0.98, 0.84, 0.42)], "gusalt": ["Gus Besen", Color(0.98, 0.84, 0.42)], "tilly": ["Tilly Butterblum", Color(1.0, 0.86, 0.55)], "tillyg": ["Tilly Butterblum", Color(1.0, 0.86, 0.55)], "oskar": ["Oskar Kesselflick", Color(0.86, 0.72, 0.56)], "bea": ["Bea Mohnfeld", Color(0.96, 0.66, 0.52)], "flitwick": ["Professor Flitwick", Color(0.60, 0.72, 1.0)], "hut": ["Der Sprechende Hut", Color(0.80, 0.66, 0.46)],
	"dung": ["Mundungus Fletcher", Color(0.86, 0.60, 0.40)], "willy": ["Willy Widdershins", Color(0.66, 0.74, 0.84)],
	"colin": ["Colin Creevey", Color(0.95, 0.80, 0.45)], "goyle": ["Gregory Goyle", Color(0.62, 0.72, 0.55)], "luna": ["Luna Lovegood", Color(0.80, 0.86, 1.0)], "ginny": ["Ginny Weasley", Color(1.0, 0.62, 0.35)],
	"klo": ["Stimme aus dem WC", Color(0.7, 0.8, 0.6)], "gred": ["„Gred“ Weasley", Color(0.95, 0.5, 0.25)], "imbiss": ["Die Dame mit dem Imbisswagen", Color(0.98, 0.70, 0.45)],
	"kind": ["Kind", Color(0.55, 0.75, 0.95)],
	"ruestung": ["Die Rüstungen", Color(0.70, 0.76, 0.84)], "bones": ["Amelia Bones (Vorsitz)", Color(0.80, 0.66, 0.78)], "teller": ["Teller Nr. 7", Color(1.0, 0.72, 0.80)],
	"wirtin": ["Mrs. Pickering (Pension Möwenblick)", Color(0.9, 0.65, 0.75)],
	"roberts": ["Mr. Roberts", Color(0.80, 0.72, 0.52)], "arthur": ["Arthur Weasley", Color(0.86, 0.60, 0.34)], "bagman": ["Ludo Bagman", Color(0.95, 0.80, 0.30)], "crouch": ["Bartemius Crouch", Color(0.72, 0.74, 0.78)],
	"archie": ["Archie", Color(0.90, 0.66, 0.74)], "ire": ["Mr. Finnigan", Color(0.45, 0.80, 0.42)], "bulgare": ["Bulgare", Color(0.86, 0.36, 0.32)], "cedric": ["Cedric Diggory", Color(0.92, 0.82, 0.45)], "fawcett": ["Mrs. Fawcett", Color(0.72, 0.70, 0.86)], "maske": ["Vermummter", Color(0.70, 0.72, 0.76)],
	"ollivander": ["Mr. Ollivander", Color(0.80, 0.82, 0.90)],
	"grip": ["Griphook", Color(0.70, 0.78, 0.62)],
	"kobold": ["Kobold am Hauptschalter", Color(0.78, 0.74, 0.60)],
	"stan": ["Stan Shunpike", Color(0.75, 0.60, 0.92)],
	"wirt": ["Tom (Tropfender Kessel)", Color(0.85, 0.70, 0.52)],
	"fortescue": ["Florean Fortescue", Color(0.98, 0.70, 0.75)],
	"potage": ["Mr. Potage (Kesselladen)", Color(0.86, 0.66, 0.45)],
	"eulop": ["Mrs. Eeylop (Eulenkaufhaus)", Color(0.80, 0.75, 0.62)],
	"skower": ["Mrs. Skower (Haus der Reinlichkeit)", Color(0.60, 0.88, 0.92)],
	"jigger": ["Mr. Jigger (Apotheke)", Color(0.62, 0.80, 0.55)],
	"blotts": ["Mr. Blotts", Color(0.78, 0.66, 0.52)],
	"menagerie": ["Hexe von der Menagerie", Color(0.80, 0.62, 0.90)],
	"prod": ["D. J. Prod (Kwikzauber)", Color(0.85, 0.62, 0.90)],
	"kurt": ["Mr. Heinz Boggs (Dauergast)", Color(0.95, 0.75, 0.5)],
	"granger": ["Dr. Granger (Zahnarzt)", Color(0.6, 0.75, 0.95)],
	"rosmerta": ["Madam Rosmerta", Color(0.95, 0.7, 0.5)],
}
# Einträge mit "@aktion" zeigen die aktuelle Taste
const CONTROLS := [
	["@move", "Laufen"], ["Maus", "Kamera (Klick ins Bild fängt die Maus)"], ["@run", "Rennen (kostet Puste)"],
	["@sneak", "Schleichen an/aus"], ["@map", "Karte auf-/zuklappen"], ["@jump", "Springen / an Kanten hochziehen"], ["@interact", "Benutzen / Wischen / Aufheben (halten)"],
	["@switch", "Wechsel Filch ↔ Mrs. Norris"], ["Leertaste / E / Klick", "Dialog weiter"], ["@lantern", "Laterne an / aus / an den Gürtel hängen"], ["@journal", "Notizbuch (Hauptsache, Nebenjobs, Sickel)"], ["@inventar", "Inventar: was habe ich, reicht es zum Brauen/Basteln?"],
	["@skip", "Aufgabe sofort erledigen"], ["Mausrad", "Kamera-Abstand"], ["Esc", "Pause (dort auch Einstellungen, Tastenbelegung)"],
]
const CONTROLS_PAD := [
	["@move", "Laufen"], ["R-Stick", "Kamera"], ["@run", "Rennen (kostet Puste)"], ["@sneak", "Schleichen an/aus · im Menü: zurück"],
	["@jump", "Springen / an Kanten hochziehen · im Menü: wählen"], ["@interact", "Benutzen / Wischen / Aufheben (halten)"], ["@switch", "Wechsel Filch ↔ Mrs. Norris"],
	["@lantern", "Laterne an / aus / an den Gürtel hängen"], ["@spit", "Spuckrohr"], ["@zuhalten", "Augen / Ohren zuhalten"], ["@map", "Karte auf-/zuklappen"],
	["@journal", "Notizbuch (LB / RB blättern)"], ["@cloak", "Tarnumhang"], ["@skip", "Aufgabe sofort erledigen"], ["Kreuz ↑", "Kamera-Abstand"], ["@pause", "Pause"],
]
var text_scale := 1.0:
	set(v):
		text_scale = v
		_apply_text_scale()

var audio: Sfx
var portraits := {}
var font_r: Font = load("res://fonts/Caladea-Regular.ttf")
var font_b: Font = load("res://fonts/Caladea-Bold.ttf")
var font_i: Font = load("res://fonts/Caladea-Italic.ttf")
var full: Control
var hud: Control
var fade_rect: ColorRect
var flash_rect: ColorRect
var card: VBoxContainer
var card_small: Label
var card_big: Label
var card_sub: RichTextLabel
var obj_panel: PanelContainer
var obj_text: RichTextLabel
var tip_panel: PanelContainer
var tip_text: RichTextLabel
var tip_until := 0.0
var prompt_box: VBoxContainer
var prompt: Label
var prompt_bar: ProgressBar
var dlg: PanelContainer
var dlg_pt: TextureRect
var dlg_pt_box: Control
var dlg_name: Label
var dlg_text: RichTextLabel
var toast_lbl: RichTextLabel
var sub_lbl: RichTextLabel      # Untertitel in Zwischensequenzen
var sub_until := 0.0
var toast_until := 0.0
var help: Label
var char_name: Label
var char_pt: TextureRect
var ans_bar: ProgressBar
var ans_lbl: Label
var sch_bar: ProgressBar
var sch_row: HBoxContainer
var conf_lbl: Label
var money_lbl: Label
var stam_bar: ProgressBar
var hp_bar: ProgressBar
var q_hint: Label
var detect_ctl: Control
var detect_f := 0.0
var title_menu: Control
var ctrl_screen: Control
var pause_menu: Control
var btn_cont: Button
var level_screen: Control
var level_list: VBoxContainer
var settings_screen: Control
var settings: Settings
var fps_lbl: Label
signal settings_changed
var dialog_active := false
var _advance := false
var now := 0.0
signal menu(action: String)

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

# Fortschrittsbalken: dunkle Rinne, farbige Füllung (Farbe später mit balken_farbe ändern)
func balken(b: ProgressBar, farbe: Color) -> void:
	b.show_percentage = false
	var r := StyleBoxFlat.new()
	r.bg_color = Color(0.16, 0.11, 0.07, 0.85)
	r.set_corner_radius_all(4)
	b.add_theme_stylebox_override("background", r)
	var f := StyleBoxFlat.new()
	f.bg_color = farbe
	f.set_corner_radius_all(4)
	b.add_theme_stylebox_override("fill", f)

func balken_farbe(b: ProgressBar, farbe: Color) -> void:
	(b.get_theme_stylebox("fill") as StyleBoxFlat).bg_color = farbe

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
	for k in ["normal_font_size", "bold_font_size", "italics_font_size"]:
		r.add_theme_font_size_override(k, size)
	r.add_theme_color_override("default_color", col)
	r.hint_underlined = false
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

func lbl(size: int, col: Color, f: Font = null) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", f if f else font_r)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func outline(c: Control, sz := 8) -> void:
	c.add_theme_constant_override("outline_size", sz)
	c.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.04))

func place(c: Control, preset: int, l: float, t: float, r: float, b: float) -> void:
	c.set_anchors_preset(preset)
	c.offset_left = l; c.offset_top = t; c.offset_right = r; c.offset_bottom = b

func bar(fg: Color, w: float, h: float) -> ProgressBar:
	var p := ProgressBar.new()
	p.show_percentage = false
	p.custom_minimum_size = Vector2(w, h)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.06, 0.05, 0.75)
	bg.set_corner_radius_all(4)
	bg.border_color = Color(0.7, 0.55, 0.3, 0.8)
	bg.set_border_width_all(1)
	var f := StyleBoxFlat.new()
	f.bg_color = fg
	f.set_corner_radius_all(4)
	p.add_theme_stylebox_override("background", bg)
	p.add_theme_stylebox_override("fill", f)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

func button(text: String, action: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(360, 58)
	b.add_theme_font_override("font", font_b)
	b.add_theme_font_size_override("font_size", 28)
	var n := parchment(0.95)
	var h := parchment(1.0)
	h.bg_color = Color(1.0, 0.95, 0.82)
	h.border_color = Color(0.75, 0.5, 0.15)
	h.set_border_width_all(3)
	var d := parchment(0.6)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("focus", h)
	b.add_theme_stylebox_override("pressed", h)
	b.add_theme_stylebox_override("disabled", d)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, Color(0.3, 0.18, 0.08))
	b.add_theme_color_override("font_disabled_color", Color(0.5, 0.42, 0.35))
	b.pressed.connect(func(): menu.emit(action))
	return b

# Levelauswahl füllen: chapters = [[Titel, [Schrittnamen...]], ...]; reached(ch, step) -> bool
func fill_levels(chapters: Array, reached: Callable) -> void:
	for c in level_list.get_children():
		c.queue_free()
	for ci in chapters.size():
		var head := lbl(30, Color(0.45, 0.15, 0.08), font_b)
		head.text = chapters[ci][0]
		level_list.add_child(head)
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 12)
		grid.add_theme_constant_override("v_separation", 6)
		var names: Array = chapters[ci][1]
		for si in names.size():
			var open: bool = reached.call(ci, si)
			var b := button("%d. %s" % [si + 1, names[si]] if open else "%d. ???" % (si + 1), "level:%d:%d" % [ci, si])
			b.custom_minimum_size = Vector2(400, 46)
			b.add_theme_font_size_override("font_size", 22)
			b.disabled = not open
			grid.add_child(b)
		level_list.add_child(grid)

func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	full = Control.new()
	full.set_anchors_preset(Control.PRESET_FULL_RECT)
	full.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(full)
	hud = Control.new()
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	full.add_child(hud)
	_build_hud()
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
	hud.add_child(obj_panel)
	# Hinweis (oben Mitte)
	tip_panel = PanelContainer.new()
	tip_panel.add_theme_stylebox_override("panel", dark())
	place(tip_panel, Control.PRESET_CENTER_TOP, -310, 128, 310, 128)
	tip_panel.custom_minimum_size = Vector2(620, 0)
	tip_text = rich(19, Color(0.96, 0.92, 0.82))
	tip_text.custom_minimum_size = Vector2(570, 0)
	tip_panel.add_child(tip_text)
	tip_panel.visible = false
	hud.add_child(tip_panel)
	# Interaktion (unten Mitte)
	prompt_box = VBoxContainer.new()
	place(prompt_box, Control.PRESET_CENTER_BOTTOM, -400, -260, 400, -200)
	prompt_box.alignment = BoxContainer.ALIGNMENT_CENTER
	prompt_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt = lbl(26, Color(1, 0.96, 0.85), font_b)
	outline(prompt)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_box.add_child(prompt)
	prompt_bar = bar(Color(0.95, 0.75, 0.3), 260, 12)
	prompt_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	prompt_bar.max_value = 1.0
	prompt_bar.step = 0.0
	prompt_bar.visible = false
	prompt_box.add_child(prompt_bar)
	hud.add_child(prompt_box)
	# Toast
	toast_lbl = rich(24, Color(1, 0.92, 0.7))
	toast_lbl.add_theme_constant_override("outline_size", 8)
	toast_lbl.add_theme_color_override("font_outline_color", Color(0.1, 0.07, 0.04))
	toast_lbl.add_theme_stylebox_override("normal", _schleier())
	toast_lbl.visible = false
	place(toast_lbl, Control.PRESET_CENTER, -440, -286, 440, -240)          # über der Sprechblase der Figur
	full.add_child(toast_lbl)
	sub_lbl = rich(26, Color(1, 0.97, 0.9))
	sub_lbl.add_theme_constant_override("outline_size", 9)
	sub_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.03))
	place(sub_lbl, Control.PRESET_CENTER_BOTTOM, -520, -150, 520, -70)
	full.add_child(sub_lbl)
	# Entdeckt-Anzeige
	detect_ctl = Control.new()
	detect_ctl.size = Vector2(40, 52)
	detect_ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detect_ctl.visible = false
	detect_ctl.draw.connect(_draw_detect)
	full.add_child(detect_ctl)
	# Dialog (unten)
	dlg = PanelContainer.new()
	dlg.add_theme_stylebox_override("panel", parchment(0.95))
	place(dlg, Control.PRESET_CENTER_BOTTOM, -600, -236, 600, -36)
	dlg.custom_minimum_size = Vector2(1200, 160)
	var dh := HBoxContainer.new()
	dh.add_theme_constant_override("separation", 18)
	var pr := portraetrahmen(136.0, Color(0.45, 0.32, 0.18), 4)
	dlg_pt_box = pr[0]
	dlg_pt = pr[1]
	dh.add_child(dlg_pt_box)
	var dv := VBoxContainer.new()
	dv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dlg_name = lbl(24, Color(0.55, 0.12, 0.1), font_b)
	dv.add_child(dlg_name)
	dlg_text = rich(25, Color(0.18, 0.12, 0.07))
	dlg_text.custom_minimum_size = Vector2(900, 70)
	dv.add_child(dlg_text)
	dlg_hint = lbl(15, Color(0.45, 0.35, 0.25), font_i)
	dlg_hint.text = "Leertaste / E / Klick: weiter"
	dlg_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	dv.add_child(dlg_hint)
	dh.add_child(dv)
	dlg.add_child(dh)
	dlg.visible = false
	full.add_child(dlg)
	# Titelkarte
	card = VBoxContainer.new()
	place(card, Control.PRESET_CENTER, -650, -200, 650, 200)
	card.custom_minimum_size = Vector2(1300, 400)
	card.alignment = BoxContainer.ALIGNMENT_CENTER
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_small = lbl(28, Color(0.85, 0.7, 0.45), font_b)
	card_big = lbl(76, Color(0.97, 0.93, 0.82), font_b)
	for l in [card_small, card_big]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		outline(l, 10)
		card.add_child(l)
	card_sub = rich(26, Color(0.92, 0.87, 0.77))
	card_sub.add_theme_constant_override("outline_size", 8)
	card_sub.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.03))
	card.add_child(card_sub)
	card.modulate.a = 0.0
	# Kinobalken für Zwischensequenzen
	for top in [true, false]:
		var bar_r := ColorRect.new()
		bar_r.color = Color(0, 0, 0, 1)
		bar_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar_r.set_anchors_preset(Control.PRESET_TOP_WIDE if top else Control.PRESET_BOTTOM_WIDE)
		bar_r.anchor_bottom = 0.0 if top else 1.0
		bar_r.anchor_top = 0.0 if top else 1.0
		bar_r.offset_top = 0.0
		bar_r.offset_bottom = 0.0
		full.add_child(bar_r)
		cine_bars.append(bar_r)
	cine_hint = lbl(15, Color(1, 1, 1, 0.55))
	cine_hint.text = "[Leertaste] überspringen"
	cine_hint.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	cine_hint.position = Vector2(-230, -34)
	cine_hint.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	cine_hint.modulate.a = 0.0
	full.add_child(cine_hint)
	full.move_child(dlg, cine_hint.get_index())      # Dialog liegt über den Kinobalken
	# Blitz + Schwarzblende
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
	_build_menus()

# rundes Porträt: das Bild füllt den Kreis ganz, der Rahmen liegt als geschlossener Ring darüber
func portraetrahmen(d: float, farbe: Color, dicke: int) -> Array:
	var box := Control.new()
	box.custom_minimum_size = Vector2(d, d)
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var teile: Array = []
	for i in 2:
		var pn := Panel.new()
		var st := StyleBoxFlat.new()
		st.set_corner_radius_all(int(d / 2.0) + 1)
		st.corner_detail = 24
		st.anti_aliasing_size = 1.2
		if i == 0:
			st.bg_color = Color(0.10, 0.07, 0.045)
			pn.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		else:
			st.draw_center = false
			st.border_color = farbe
			st.set_border_width_all(dicke)
			st.shadow_color = Color(0, 0, 0, 0.35)
			st.shadow_size = 3
		pn.add_theme_stylebox_override("panel", st)
		pn.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(pn)
		pn.set_anchors_preset(Control.PRESET_FULL_RECT)
		if i == 0:                       # das Bild bleibt einen Hauch innerhalb des Rings
			pn.offset_left = 1; pn.offset_top = 1; pn.offset_right = -1; pn.offset_bottom = -1
		teile.append(pn)
	var bild := TextureRect.new()
	bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bild.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(teile[0] as Panel).add_child(bild)
	bild.set_anchors_preset(Control.PRESET_FULL_RECT)
	return [box, bild]

func _build_hud() -> void:
	# oben links: Figur, Ansehen, Konfisziert, Puste
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", dark(0.7))
	place(p, Control.PRESET_TOP_LEFT, 24, 24, 24, 24)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	var pr := portraetrahmen(104.0, Color(0.7, 0.55, 0.3), 3)
	var ptb: Control = pr[0]
	char_pt = pr[1]
	h.add_child(ptb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	char_name = lbl(22, Color(0.98, 0.92, 0.78), font_b)
	char_name.text = "Argus Filch"
	v.add_child(char_name)
	var r0 := HBoxContainer.new()
	var hl := lbl(15, Color(0.9, 0.82, 0.65))
	hl.text = "Leben"
	hl.custom_minimum_size = Vector2(92, 0)
	r0.add_child(hl)
	hp_bar = bar(Color(0.78, 0.2, 0.16), 170, 12)
	hp_bar.max_value = 100
	hp_bar.step = 0.0
	hp_bar.value = 100
	hp_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r0.add_child(hp_bar)
	v.add_child(r0)
	var r1 := HBoxContainer.new()
	var al := lbl(15, Color(0.9, 0.82, 0.65))
	al.text = "Ansehen"
	ans_lbl = al
	al.custom_minimum_size = Vector2(92, 0)
	r1.add_child(al)
	ans_bar = bar(Color(0.85, 0.65, 0.2), 170, 14)
	ans_bar.max_value = 100
	ans_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r1.add_child(ans_bar)
	v.add_child(r1)
	sch_row = HBoxContainer.new()
	var scl := lbl(15, Color(0.9, 0.82, 0.65))
	scl.text = "Schüler"
	scl.custom_minimum_size = Vector2(92, 0)
	sch_row.add_child(scl)
	sch_bar = bar(Color(0.55, 0.75, 0.35), 170, 12)
	sch_bar.max_value = 100
	sch_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sch_row.add_child(sch_bar)
	sch_row.visible = false
	v.add_child(sch_row)
	var r2 := HBoxContainer.new()
	var sl := lbl(15, Color(0.9, 0.82, 0.65))
	sl.text = "Puste"
	sl.custom_minimum_size = Vector2(92, 0)
	r2.add_child(sl)
	stam_bar = bar(Color(0.45, 0.7, 0.85), 170, 10)
	stam_bar.max_value = 1.0
	stam_bar.step = 0.0
	stam_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r2.add_child(stam_bar)
	v.add_child(r2)
	conf_lbl = lbl(16, Color(0.75, 0.95, 0.55), font_b)
	conf_lbl.text = "Konfisziert: 0"
	v.add_child(conf_lbl)
	money_lbl = lbl(16, Color(0.95, 0.82, 0.4), font_b)
	money_lbl.text = "Sickel: 0"
	money_lbl.visible = false
	v.add_child(money_lbl)
	h.add_child(v)
	p.add_child(h)
	hud.add_child(p)
	# unten links: Hinweise
	help = lbl(15, Color(1, 0.95, 0.85, 0.75))
	outline(help, 6)
	help.text = "[Q] Mrs. Norris · [C] Schleichen · [M] Karte · [L] Laterne · [N] Aufgabe überspringen · [Esc] Pause"
	place(help, Control.PRESET_BOTTOM_LEFT, 20, -34, 1200, -10)
	hud.add_child(help)
	q_hint = help

func _build_menus() -> void:
	# Hauptmenü
	title_menu = Control.new()
	title_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.05, 0.03, 0.08, 0.35)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_menu.add_child(shade)
	var tv := VBoxContainer.new()
	place(tv, Control.PRESET_CENTER_LEFT, 120, -405, 760, 405)
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.add_theme_constant_override("separation", 8)
	var t1 := lbl(108, Color(0.98, 0.9, 0.7), font_b)
	t1.text = "Filch"
	outline(t1, 14)
	tv.add_child(t1)
	var t2 := lbl(38, Color(0.92, 0.82, 0.62), font_i)
	t2.text = "Sieben Jahre Hogwarts"
	outline(t2, 10)
	tv.add_child(t2)
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 12)
	tv.add_child(sp)
	tv.add_child(button("Neues Spiel", "new"))
	btn_cont = button("Fortsetzen", "continue")
	tv.add_child(btn_cont)
	tv.add_child(button("Laden", "loadslot"))
	tv.add_child(button("Levelauswahl", "levels"))
	tv.add_child(button("Bonus: Katze, Peeves, Nachtschicht", "bonus"))
	tv.add_child(button("Einstellungen", "settings"))
	tv.add_child(button("Steuerung", "controls"))
	tv.add_child(button("Sprache: Deutsch" if Settings.englisch() else "Language: English", "sprache"))
	tv.add_child(button("Beenden", "quit"))
	var note := lbl(16, Color(0.95, 0.9, 0.8, 0.75), font_i)
	note.text = "Ein inoffizielles, nicht-kommerzielles Fan-Projekt."
	outline(note, 6)
	tv.add_child(note)
	title_menu.add_child(tv)
	title_menu.visible = false
	full.add_child(title_menu)
	# Steuerung
	ctrl_screen = PanelContainer.new()
	ctrl_screen.add_theme_stylebox_override("panel", parchment(0.97))
	place(ctrl_screen, Control.PRESET_CENTER, -440, -380, 440, 380)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 10)
	var ch := lbl(40, Color(0.45, 0.15, 0.08), font_b)
	ch.text = "Steuerung"
	cv.add_child(ch)
	ctrl_grid = GridContainer.new()
	ctrl_grid.columns = 2
	ctrl_grid.add_theme_constant_override("h_separation", 30)
	ctrl_grid.add_theme_constant_override("v_separation", 6)
	cv.add_child(ctrl_grid)
	var bb := button("Zurück", "back")
	bb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cv.add_child(bb)
	ctrl_screen.add_child(cv)
	ctrl_screen.visible = false
	full.add_child(ctrl_screen)
	# Levelauswahl
	level_screen = PanelContainer.new()
	level_screen.add_theme_stylebox_override("panel", parchment(0.97))
	place(level_screen, Control.PRESET_CENTER, -460, -400, 460, 400)
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 10)
	var lh := lbl(40, Color(0.45, 0.15, 0.08), font_b)
	lh.text = "Levelauswahl"
	lv.add_child(lh)
	var lsc := ScrollContainer.new()
	lsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lsc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	level_list = VBoxContainer.new()
	level_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	level_list.add_theme_constant_override("separation", 6)
	lsc.add_child(level_list)
	lv.add_child(lsc)
	var lb := button("Zurück", "levels_back")
	lb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	lv.add_child(lb)
	level_screen.add_child(lv)
	level_screen.visible = false
	full.add_child(level_screen)
	# Pause
	pause_menu = Control.new()
	pause_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	var ps := ColorRect.new()
	ps.color = Color(0, 0, 0, 0.55)
	ps.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_menu.add_child(ps)
	var pv := VBoxContainer.new()
	place(pv, Control.PRESET_CENTER, -190, -300, 190, 300)
	pv.add_theme_constant_override("separation", 14)
	var ph := lbl(54, Color(0.98, 0.9, 0.7), font_b)
	ph.text = "Pause"
	ph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	outline(ph, 10)
	pv.add_child(ph)
	pv.add_child(button("Weiter", "resume"))
	pv.add_child(button("Speichern", "saveslot"))
	pv.add_child(button("Fotomodus", "foto"))
	pv.add_child(button("Einstellungen", "settings"))
	pv.add_child(button("Steuerung", "controls"))
	pv.add_child(button("Letzter Checkpoint", "checkpoint"))
	pv.add_child(button("Hauptmenü", "mainmenu"))
	pause_menu.add_child(pv)
	pause_menu.visible = false
	full.add_child(pause_menu)
	# Bildrate (oben links, nur wenn eingeschaltet)
	fps_lbl = lbl(16, Color(1, 1, 0.8))
	outline(fps_lbl, 6)
	fps_lbl.position = Vector2(8, 4)
	fps_lbl.visible = false
	full.add_child(fps_lbl)

var ctrl_grid: GridContainer
func fill_controls() -> void:
	for c in ctrl_grid.get_children():
		c.queue_free()
	for c in (CONTROLS_PAD if Pad.an else CONTROLS):
		var k := lbl(21, Color(0.35, 0.18, 0.06), font_b)
		var key: String = c[0]
		if key == "@move":
			key = Pad.label("move_f") if Pad.an else " ".join(["move_f", "move_l", "move_b", "move_r"].map(func(a): return Settings.key_label(settings.key_of(a))))
		elif key.begins_with("@"):
			key = settings.name_von(key.substr(1))
		k.text = key
		ctrl_grid.add_child(k)
		var d := lbl(21, Color(0.22, 0.15, 0.08))
		d.text = c[1]
		ctrl_grid.add_child(d)

func _apply_text_scale() -> void:
	var pairs := [[obj_text, 21], [tip_text, 19], [toast_lbl, 24], [dlg_text, 25]]
	for p in pairs:
		var r: RichTextLabel = p[0]
		if r == null:
			continue
		for k in ["normal_font_size", "bold_font_size", "italics_font_size"]:
			r.add_theme_font_size_override(k, int(p[1] * text_scale))

func _fix(t: String) -> String:
	return settings.fix_text(t) if settings else t

# Läuft das Spiel 15 s am Stück unter 27 Bildern/s, kommt einmal je Qualitätsstufe ein Hinweis auf die Grafik-Einstellung
var spielt := Callable()      # setzt main.gd: läuft gerade wirklich das Spiel?
var _ruckel := 0.0
var _ruckel_stufe := 99
func _ruckel_wache(dt: float) -> void:
	if settings == null or not spielt.is_valid() or not spielt.call():
		return
	if settings.v.auto_aufl and DisplayServer.window_is_focused() and settings.auto.bild(dt):
		settings.aufloesung(get_viewport())
	if dialog_active or tip_panel.visible or (settings.v.auto_aufl and not settings.auto.aus and settings.auto.faktor > AutoAufl.UNTEN + 0.001):
		return
	var q := int(settings.v.quality)
	if q == 0 or q >= _ruckel_stufe or not DisplayServer.window_is_focused():
		return
	_ruckel = _ruckel + dt if Engine.get_frames_per_second() < 27 else maxf(0.0, _ruckel - dt * 2.0)
	if _ruckel > 15.0:
		_ruckel = 0.0
		_ruckel_stufe = q
		tip("Ruckelt es? Mit [b]Esc[/b] → [b]Einstellungen[/b] → Grafik [b]„%s“[/b] läuft es deutlich flüssiger." % Settings.QUALITY_NAMES[q - 1], 9.0)

func _process(dt: float) -> void:
	now += dt
	if fps_lbl.visible:
		fps_lbl.text = "%d FPS  ·  %s  ·  %s  ·  3D %d %%" % [Engine.get_frames_per_second(), RenderingServer.get_video_adapter_name(), Settings.QUALITY_NAMES[int(settings.v.quality)] if settings else "", roundi(get_viewport().scaling_3d_scale * 100)]
	_ruckel_wache(dt)
	if tip_panel.visible and now > tip_until:
		tip_panel.visible = false
	if toast_lbl.text != "" and now > toast_until:
		toast_lbl.text = ""
		toast_lbl.visible = false
	if sub_lbl.text != "" and now > sub_until:
		sub_lbl.text = ""

func _unhandled_input(e: InputEvent) -> void:
	if not dialog_active:
		return
	if e.is_action_pressed("jump") or e.is_action_pressed("interact") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		_advance = true
		get_viewport().set_input_as_handled()

func advance() -> void:
	_advance = true

var cine_bars: Array = []
var cine_hint: Label
var dlg_hint: Label
var _lb_tw: Tween

# Kinobalken ein-/ausfahren (oben und unten je 11 % der Bildhöhe)
func letterbox(on: bool, sec := 0.6) -> void:
	var h := get_viewport().get_visible_rect().size.y * 0.11 if on else 0.0
	if _lb_tw and _lb_tw.is_valid():
		_lb_tw.kill()
	var tw := create_tween().set_parallel(true)
	_lb_tw = tw
	tw.tween_property(cine_bars[0], "offset_bottom", h, sec).set_trans(Tween.TRANS_SINE)
	tw.tween_property(cine_bars[1], "offset_top", -h, sec).set_trans(Tween.TRANS_SINE)
	tw.tween_property(cine_hint, "modulate:a", 1.0 if on else 0.0, sec)

func show_hud(v: bool) -> void:
	hud.visible = v

func set_objective(t: String) -> void:
	obj_panel.visible = t != ""
	obj_text.text = _fix(t)
	_refit(obj_panel)

# RichTextLabel (fit_content) kennt seine Höhe erst nach dem Umbruch -> Kasten danach neu anpassen
func _refit(c: Control) -> void:
	for i in 2:
		await get_tree().process_frame
		if is_instance_valid(c):
			c.reset_size()

func tip(t: String, sec := 8.0) -> void:
	tip_text.text = "[center]" + _fix(t) + "[/center]"
	tip_panel.visible = true
	tip_until = now + sec
	_refit(tip_panel)

func subtitle(who: String, t: String, sec := 2.5) -> void:
	sub_lbl.text = "[center]" + ("[color=#f0c870]%s:[/color] " % who if who != "" else "") + _fix(t) + "[/center]"
	sub_until = now + sec

# dunkler Streifen, der nach links und rechts ausläuft: Hinweise bleiben lesbar, auch wenn Filch gerade dahinter redet
func _schleier() -> StyleBoxTexture:
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 0.22, 0.78, 1.0])
	gr.colors = PackedColorArray([Color(0.05, 0.03, 0.02, 0.0), Color(0.05, 0.03, 0.02, 0.80), Color(0.05, 0.03, 0.02, 0.80), Color(0.05, 0.03, 0.02, 0.0)])
	var tx := GradientTexture2D.new()
	tx.gradient = gr
	tx.width = 256
	tx.height = 4
	var sb := StyleBoxTexture.new()
	sb.texture = tx
	sb.content_margin_top = 7
	sb.content_margin_bottom = 9
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	return sb

func toast(t: String, sec := 2.0) -> void:
	toast_lbl.text = "[center]" + _fix(t) + "[/center]"
	toast_lbl.visible = t != ""
	toast_until = now + sec

func set_prompt(t: String, progress := -1.0) -> void:
	var kl: String = settings.name_von("interact") if settings else "E"
	prompt.text = ("[%s]  %s" % [kl, t]) if t != "" else ""
	prompt_bar.visible = t != "" and progress >= 0.0
	if progress >= 0.0:
		prompt_bar.value = progress

var bonus := ""               # Bonusmodus: "katze" oder "spuk" (andere Tastenhinweise, keine Sickel)
func set_bonus(art: String) -> void:
	bonus = art
	for n in [hp_bar.get_parent(), ans_bar.get_parent(), sch_row, conf_lbl, money_lbl]:
		n.visible = false
	stam_bar.get_parent().visible = art in ["katze", "urlaub"]
	set_char(art != "urlaub")
	if art == "spuk":
		char_name.text = "Peeves"
		char_pt.texture = portraits.get("peeves", portraits.get("norris"))

func set_char(cat: bool) -> void:
	char_name.text = "Mrs. Norris" if cat else "Argus Filch"
	char_pt.texture = portraits.get("norris" if cat else "filch")
	_hilfe(cat)

func _hilfe(cat: bool) -> void:
	var k := func(a: String, alt: String) -> String: return settings.name_von(a) if settings else alt
	if bonus == "katze":
		help.text = "[%s] Witterung · [%s] Springen · [%s] Schleichen · [%s] Karte · [%s] Pause" % [k.call("lantern", "L"), k.call("jump", "Leertaste"), k.call("sneak", "C"), k.call("map", "M"), Pad.label("pause") if Pad.an else "Esc"]
		return
	if bonus == "spuk":
		help.text = "[%s] Höher · [%s] Tiefer · [%s] Schneller · [%s] Wasserbombe · [%s] Streich · [%s] Pause" % [k.call("jump", "Leertaste"), k.call("sneak", "C"), k.call("run", "Shift"),
			k.call("spit", "G") + ("" if Pad.an else "/Maus"), k.call("interact", "E"), Pad.label("pause") if Pad.an else "Esc"]
		return
	help.text = "[%s] %s · [%s] Schleichen · [%s] Karte · [%s] Laterne · [%s] Aufgabe überspringen · [%s] Pause" % [k.call("switch", "Q"), "Filch" if cat else "Mrs. Norris",
		k.call("sneak", "C"), k.call("map", "M"), k.call("lantern", "L"), k.call("skip", "N"), Pad.label("pause") if Pad.an else "Esc"]

# Wechsel zwischen Gamepad und Tastatur: alle dauerhaften Tastenhinweise neu schreiben
func geraet_gewechselt() -> void:
	_hilfe(char_name.text == "Mrs. Norris")
	dlg_hint.text = "A / X: weiter" if Pad.an else "Leertaste / E / Klick: weiter"
	cine_hint.text = "[%s] überspringen" % (Pad.label("jump") if Pad.an else "Leertaste")
	if ctrl_screen.visible:
		fill_controls()

func set_ansehen(v: float) -> void:
	ans_bar.value = v

# Ab Kapitel 3: zwei Ansehen-Balken (Lehrer / Schüler)
func set_schueler(v: float, show = null) -> void:
	sch_bar.value = v
	if show != null:
		sch_row.visible = bool(show) and bonus == ""
		ans_lbl.text = "Lehrer" if bool(show) else "Ansehen"

func set_conf(carried: int, stored := -1) -> void:
	if stored < 0:
		conf_lbl.text = "Konfisziert: %d" % carried
	else:
		conf_lbl.text = "Konfisziert: %d dabei · %d im Büro" % [carried, stored]

func set_money(n: int, show = null) -> void:
	money_lbl.text = "Sickel: %d  ·  [J] Notizbuch" % n
	if show != null:
		money_lbl.visible = bool(show) and bonus == ""

func set_hp(v: float) -> void:
	hp_bar.value = v

func set_stamina(f: float) -> void:
	stam_bar.value = f

func detect(screen, f := 0.0) -> void:
	if screen == null:
		detect_ctl.visible = false
		return
	detect_ctl.visible = true
	detect_ctl.position = screen - Vector2(20, 52)
	detect_f = f
	detect_ctl.queue_redraw()

func _draw_detect() -> void:
	# Ausrufezeichen-Tropfen, füllt sich von unten
	var pts := PackedVector2Array()
	# Bogen zwischen den Tangentenpunkten zur Spitze (sonst schneidet sich das Polygon selbst)
	var t0 := acos(16.0 / 34.0)
	for i in 23:
		var a := t0 + (TAU - 2.0 * t0) * i / 22.0
		pts.append(Vector2(20 + sin(a) * 16, 34 - cos(a) * 16))
	pts.append(Vector2(20, 0))
	var col := Color(0.88, 0.16, 0.1) if detect_f > 0.7 else Color(0.91, 0.69, 0.13)
	detect_ctl.draw_colored_polygon(pts, Color(0.1, 0.07, 0.05, 0.8))
	var clip := 50.0 - 50.0 * detect_f
	var rect := PackedVector2Array([Vector2(0, clip), Vector2(40, clip), Vector2(40, 60), Vector2(0, 60)])
	for fill in Geometry2D.intersect_polygons(pts, rect):
		if fill.size() >= 3:
			detect_ctl.draw_colored_polygon(fill, col)
	detect_ctl.draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0.1, 0.07, 0.05), 2.5, true)
	detect_ctl.draw_string(font_b, Vector2(14, 44), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(1, 1, 1, 0.95))

func fade(to: float, sec := 1.0) -> void:
	var tw := create_tween()
	tw.tween_property(fade_rect, "color:a", to, sec)
	await tw.finished

func flash() -> void:
	var tw := create_tween()
	tw.tween_property(flash_rect, "color:a", 0.85, 0.12)
	tw.tween_property(flash_rect, "color:a", 0.0, 0.6)

func show_card(small: String, big: String, sub: String, sec := 3.5, keep := false) -> void:
	card_small.text = small
	card_big.text = big
	card_sub.text = "[center]" + sub + "[/center]"
	var tw := create_tween()
	tw.tween_property(card, "modulate:a", 1.0, 0.8)
	tw.tween_interval(sec)
	if not keep:
		tw.tween_property(card, "modulate:a", 0.0, 0.8)
	await tw.finished

func hide_card() -> void:
	card.modulate.a = 0.0

var gebruell := Callable()            # zählt Filchs GROSSBUCHSTABEN (Bilanz)
var spricht := false                  # immer nur ein Gespräch: ein zweites wartet, bis das erste zu Ende ist
func say(lines: Array) -> void:
	while spricht:
		await get_tree().process_frame
	spricht = true
	dialog_active = true
	dlg.visible = true
	prompt.text = ""
	prompt_bar.visible = false
	for ln in lines:
		var who: String = ln[0]
		var sp: Array = SPEAKERS.get(who, [who.capitalize(), Color.WHITE])
		dlg_name.text = sp[0]
		dlg_pt_box.visible = portraits.has(who)
		dlg_pt.texture = portraits.get(who)
		var text: String = ln[1]
		if who == "filch" and gebruell.is_valid():
			gebruell.call(text)
		dlg_text.text = ("[i]" + text + "[/i]") if who == "erzaehler" else text
		dlg_text.visible_characters = 0
		if who == "norris" and audio:
			audio.play("meow", -2.0, randf_range(0.95, 1.1))
		if ln.size() > 2 and ln[2] is Callable:
			ln[2].call()
		_advance = false
		var n := text.length()
		var shown := 0.0
		var last := 0
		var spoken: bool = audio != null and audio.speak(who, text) > 0.0
		while int(shown) < n:
			await get_tree().process_frame
			dialog_active = true
			shown += get_process_delta_time() * 38.0
			dlg_text.visible_characters = int(shown)
			if audio and not spoken and who != "norris" and who != "katze" and int(shown) / 2 != last and int(shown) < n and text[int(shown)] != " ":
				last = int(shown) / 2
				audio.voice(who)
			if _advance:
				_advance = false
				break
		dlg_text.visible_characters = -1
		while not _advance:
			await get_tree().process_frame
			dialog_active = true
		_advance = false
		if audio:
			audio.stop_voice()
	dlg.visible = false
	dialog_active = false
	spricht = false

# ---------------- Einstellungen ----------------
# Wird beim ersten Öffnen gebaut (dann sind die Werte aus der Datei schon geladen).
func open_settings() -> void:
	if settings_screen == null:
		_build_settings()
	settings_screen.visible = true

func _build_settings() -> void:
	var th := Theme.new()
	th.default_font = font_r
	th.default_font_size = 22
	var ink := Color(0.25, 0.15, 0.07)
	for t in ["Label", "CheckBox"]:
		th.set_color("font_color", t, ink)
	for k in ["font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		th.set_color(k, "CheckBox", Color(0.45, 0.2, 0.05))
	settings_screen = PanelContainer.new()
	settings_screen.theme = th
	settings_screen.add_theme_stylebox_override("panel", parchment(0.97))
	place(settings_screen, Control.PRESET_CENTER, -470, -400, 470, 400)
	settings_screen.grow_horizontal = Control.GROW_DIRECTION_BOTH      # breiter Inhalt (Englisch) bleibt in der Mitte
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	var h := lbl(40, Color(0.45, 0.15, 0.08), font_b)
	h.text = "Einstellungen"
	outer.add_child(h)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 8)
	sc.add_child(grid)
	outer.add_child(sc)
	_section(grid, "Spiel")
	var sp := OptionButton.new()
	for n in ["Deutsch", "English"]:
		sp.add_item(n)
	sp.selected = 1 if Settings.englisch() else 0
	sp.item_selected.connect(func(i): menu.emit("sprache_en" if i == 1 else "sprache_de"))
	_row(grid, "Sprache / Language", sp, "Das Spiel startet dafür neu")
	var sw := OptionButton.new()
	for n in Settings.SCHWER_NAMES:
		sw.add_item(n)
	sw.selected = clampi(int(settings.v.schwer), 0, 2)
	sw.item_selected.connect(func(i): _set_opt("schwer", i))
	_row(grid, "Schwierigkeit", sw, "Schaden, Puste, Entdeckung. Jederzeit änderbar")
	_section(grid, "Grafik")
	var ob := OptionButton.new()
	for n in Settings.QUALITY_NAMES:
		ob.add_item(n)
	ob.selected = int(settings.v.quality)
	ob.item_selected.connect(func(i): _set_opt("quality", i))
	_row(grid, "Qualität", ob, "Schatten, Kantenglättung, Sichtweite")
	_check(grid, "3D-Auflösung automatisch anpassen (gegen Ruckeln)", "auto_aufl")
	_section(grid, "Lautstärke")
	_slider(grid, "Gesamt", "vol_master", 0.0, 1.0, 0.05, "%d %%", 100.0)
	_slider(grid, "Musik", "vol_music", 0.0, 1.0, 0.05, "%d %%", 100.0)
	_slider(grid, "Geräusche", "vol_sfx", 0.0, 1.0, 0.05, "%d %%", 100.0)
	_slider(grid, "Stimmen", "vol_voice", 0.0, 1.0, 0.05, "%d %%", 100.0)
	_check(grid, "Sprachausgabe (gesprochene Sätze)", "speech")
	_section(grid, "Maus, Stick & Kamera")
	_slider(grid, "Empfindlichkeit", "mouse_sens", 0.3, 2.5, 0.05, "%.2f×", 1.0)
	_check(grid, "Y-Achse umkehren", "invert_y")
	_slider(grid, "Sichtfeld", "fov", 50.0, 90.0, 1.0, "%d°", 1.0)
	_section(grid, "Anzeige")
	_check(grid, "Vollbild", "fullscreen")
	_check(grid, "VSync", "vsync")
	_check(grid, "Bildrate anzeigen", "show_fps")
	_slider(grid, "Textgröße", "text_size", 0.8, 1.5, 0.05, "%d %%", 100.0)
	_section(grid, "Koop")
	_check(grid, "Jahreszeiten nach Kalender (nächster Start)", "kalender")
	_check(grid, "Gamepad steuert Mrs. Norris (2. Spieler)", "koop")
	_section(grid, "Tastenbelegung")
	key_btns.clear()
	for b in Settings.BINDS:
		var kb := Button.new()
		kb.add_theme_font_override("font", font_b)
		kb.add_theme_font_size_override("font_size", 20)
		var act: String = b[0]
		kb.pressed.connect(func(): _start_rebind(act))
		key_btns[act] = kb
		_row(grid, b[1], kb)
	var rb := Button.new()
	rb.text = "Standard wiederherstellen"
	rb.pressed.connect(func():
		settings.v.keys = {}
		_refresh_keys()
		settings_changed.emit())
	_row(grid, "", rb)
	_refresh_keys()
	var bb := button("Zurück", "settings_back")
	bb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	outer.add_child(bb)
	settings_screen.add_child(outer)
	settings_screen.visible = false
	full.add_child(settings_screen)

var key_btns := {}
var rebinding := ""

func _refresh_keys() -> void:
	for a in key_btns:
		key_btns[a].text = "… Taste drücken (Esc = abbrechen)" if a == rebinding else Settings.key_label(settings.key_of(a))

func _start_rebind(action: String) -> void:
	rebinding = action
	_refresh_keys()

func _eng(b: Button) -> void:
	b.custom_minimum_size.y = 42
	b.add_theme_font_size_override("font_size", 20)
	for z in ["normal", "hover", "focus", "pressed", "disabled"]:
		var st: StyleBox = b.get_theme_stylebox(z).duplicate()
		st.content_margin_top = 5
		st.content_margin_bottom = 5
		b.add_theme_stylebox_override(z, st)

# Ist das Fenster trotzdem höher als der Schirm, wird es im Ganzen verkleinert
func _wahl_passend(p: Control) -> void:
	p.pivot_offset = p.size * 0.5
	p.scale = Vector2.ONE * minf(1.0, (full.size.y - 30.0) / maxf(p.size.y, 1.0))

# Auswahlliste (z. B. Geheimgang-Ziel). Liefert den Index oder -1 (Abbrechen / Esc).
signal choice_made(i: int)
var choice_panel: Control
func choose(title: String, options: Array, info := "", abbrechen := true) -> int:
	choice_panel = PanelContainer.new()
	choice_panel.add_theme_stylebox_override("panel", parchment(0.97))
	place(choice_panel, Control.PRESET_CENTER, -260, 0, 260, 0)      # Höhe ergibt sich aus dem Inhalt
	choice_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	choice_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	var v := VBoxContainer.new()
	var eng := options.size() + int(abbrechen) > 6      # lange Listen enger setzen, damit sie auf den Schirm passen
	v.add_theme_constant_override("separation", 5 if eng else 10)
	var h := lbl(32, Color(0.45, 0.15, 0.08), font_b)
	h.text = title
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if title.length() > 44:            # ganze Sätze als Frage: kleiner und umbrechen, sonst läuft das Feld aus dem Bild
		h.add_theme_font_size_override("font_size", 25)
		h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		h.custom_minimum_size.x = 640
	v.add_child(h)
	if info != "":
		var inf := RichTextLabel.new()
		inf.bbcode_enabled = true
		inf.fit_content = true
		inf.scroll_active = false
		inf.custom_minimum_size = Vector2(440, 0)
		inf.add_theme_font_override("normal_font", font_r)
		inf.add_theme_font_override("bold_font", font_b)
		inf.add_theme_font_override("italics_font", font_i)
		inf.add_theme_font_size_override("italics_font_size", 18)
		inf.add_theme_font_size_override("normal_font_size", 18)
		inf.add_theme_font_size_override("bold_font_size", 18)
		inf.add_theme_color_override("default_color", Color(0.22, 0.16, 0.1))
		inf.text = info
		v.add_child(inf)
	for i in options.size():
		var b := button(options[i], "")
		b.custom_minimum_size = Vector2(440, 50)
		b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(func(): choice_made.emit(i))
		if eng:
			_eng(b)
		v.add_child(b)
		if i == 0:
			b.call_deferred("grab_focus")
	if abbrechen:
		var c := button("Abbrechen", "")
		c.custom_minimum_size = Vector2(440, 46)
		c.pressed.connect(func(): choice_made.emit(-1))
		if eng:
			_eng(c)
		v.add_child(c)
	choice_panel.set_meta("pflicht", not abbrechen)
	choice_panel.add_child(v)
	full.add_child(choice_panel)
	choice_panel.resized.connect(_wahl_passend.bind(choice_panel))
	_wahl_passend(choice_panel)
	var r: int = await choice_made
	choice_panel.queue_free()
	choice_panel = null
	return r

func _input(e: InputEvent) -> void:
	if choice_panel != null and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if not choice_panel.get_meta("pflicht", false):
			choice_made.emit(-1)
		return
	if rebinding == "" or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	get_viewport().set_input_as_handled()
	var code: int = e.physical_keycode if e.physical_keycode != 0 else e.keycode
	if code != KEY_ESCAPE and code != KEY_P:
		settings.set_key(rebinding, code)
		settings_changed.emit()
	rebinding = ""
	_refresh_keys()

func _set_opt(key: String, val) -> void:
	settings.v[key] = val
	settings_changed.emit()

func _section(grid: GridContainer, title: String) -> void:
	for i in 3:
		var l := lbl(26, Color(0.55, 0.12, 0.1), font_b)
		l.text = title if i == 0 else ""
		grid.add_child(l)

func _row(grid: GridContainer, title: String, ctl: Control, note := "") -> void:
	var l := Label.new()
	l.text = title
	l.custom_minimum_size = Vector2(230, 0)
	grid.add_child(l)
	ctl.custom_minimum_size = Vector2(380, 0)
	ctl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(ctl)
	var n := Label.new()
	n.text = note
	n.add_theme_font_size_override("font_size", 17)
	n.custom_minimum_size = Vector2(150, 0)
	grid.add_child(n)

func _slider(grid: GridContainer, title: String, key: String, lo: float, hi: float, step: float, fmt: String, mul: float) -> void:
	var sl := HSlider.new()
	sl.min_value = lo
	sl.max_value = hi
	sl.step = step
	sl.value = float(settings.v[key])
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_row(grid, title, sl)
	var val: Label = grid.get_child(grid.get_child_count() - 1)
	var show := func(x: float):
		val.text = fmt % (x * mul) if fmt.contains("%.") else fmt % int(round(x * mul))
	show.call(sl.value)
	var changed := func(x: float):
		show.call(x)
		_set_opt(key, x)
	sl.value_changed.connect(changed)

func _check(grid: GridContainer, title: String, key: String) -> void:
	var cb := CheckBox.new()
	cb.text = "an"
	cb.button_pressed = bool(settings.v[key])
	cb.toggled.connect(func(on: bool): _set_opt(key, on))
	_row(grid, title, cb)

# ---------------- Messbalken oben in der Mitte (Lärm, Schlaf, Verdacht …), im Stil von Leben und Puste ----------------
var _messer: PanelContainer
var _messer_lbl: Label
var _messer_bar: ProgressBar
func messer(titel: String, v: float, farbe: Color, breite := 380.0) -> void:
	if _messer == null:
		_messer = PanelContainer.new()
		_messer.add_theme_stylebox_override("panel", dark(0.7))
		_messer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var z := HBoxContainer.new()
		z.add_theme_constant_override("separation", 12)
		_messer.add_child(z)
		_messer_lbl = lbl(20, Color(0.98, 0.92, 0.78), font_b)
		z.add_child(_messer_lbl)
		_messer_bar = bar(farbe, breite, 20)
		_messer_bar.max_value = 1.0
		_messer_bar.step = 0.0
		_messer_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		z.add_child(_messer_bar)
		full.add_child(_messer)
		place(_messer, Control.PRESET_CENTER_TOP, 0, 24, 0, 24)
		_messer.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_messer.visible = true
	_messer_lbl.text = titel
	_messer_bar.value = clampf(v, 0.0, 1.0)
	balken_farbe(_messer_bar, farbe)

func messer_weg() -> void:
	if _messer:
		_messer.visible = false

static func ampel(v: float) -> Color:              # 0 gut (grün) … 1 schlecht (rot)
	return Color(0.42, 0.66, 0.28).lerp(Color(0.86, 0.62, 0.16), clampf(v * 2.0, 0.0, 1.0)).lerp(Color(0.80, 0.20, 0.15), clampf(v * 2.0 - 1.0, 0.0, 1.0))

# ---------------- Tausch und Laden mit Symbolen ----------------
# karten: [{ "gibt": [[id, Name, Anzahl, vorhanden]], "kriegt": [[id, Name, Anzahl]], "text": String, "geht": bool }]
# eigenes: [[id, Name, Anzahl]] – klappt auf Knopfdruck auf. Der Name steht beim Drüberfahren und unten in der Zeile.
var kram_offen := false
func symbol(id: String, name_: String, n := 1, da := -1, px := 60) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(px, px)
	c.tooltip_text = name_
	c.mouse_filter = Control.MOUSE_FILTER_PASS
	var t := TextureRect.new()
	t.texture = Icons.bild(id)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(t)
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if n > 1 or da >= 0:
		var l := lbl(17, Color(1, 0.97, 0.88), font_b)
		l.text = "×%d" % n if da < 0 else "%d/%d" % [mini(da, n), n]
		if da >= 0:
			l.add_theme_color_override("font_color", Color(0.62, 0.95, 0.5) if da >= n else Color(1.0, 0.55, 0.45))
		outline(l, 6)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(l)
		l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		l.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		l.grow_vertical = Control.GROW_DIRECTION_BEGIN
	return c

func choose_karten(title: String, info: String, karten: Array, eigenes: Array, zu := "Fertig") -> int:
	choice_panel = PanelContainer.new()
	choice_panel.add_theme_stylebox_override("panel", parchment(0.97))
	place(choice_panel, Control.PRESET_CENTER, -300, 0, 300, 0)
	choice_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	choice_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	var quer := HBoxContainer.new()
	quer.add_theme_constant_override("separation", 22)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
	quer.add_child(v)
	var h := lbl(30, Color(0.45, 0.15, 0.08), font_b)
	h.text = title
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(h)
	if info != "":
		var inf := lbl(17, Color(0.25, 0.18, 0.11))
		inf.text = info
		inf.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		inf.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		inf.custom_minimum_size.x = 560
		v.add_child(inf)
	var zeile := lbl(18, Color(0.35, 0.2, 0.08), font_b)
	zeile.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	zeile.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	zeile.custom_minimum_size = Vector2(560, 50)
	var px := 58 if karten.size() <= 5 else 44
	var liste := v
	if karten.size() > 7:
		var sc := ScrollContainer.new()
		sc.custom_minimum_size = Vector2(572, 430)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		sc.follow_focus = true
		liste = VBoxContainer.new()
		liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sc.add_child(liste)
		v.add_child(sc)
	for i in karten.size():
		var k: Dictionary = karten[i]
		var b := button("", "")
		b.custom_minimum_size = Vector2(560, px + 14)
		b.pressed.connect(func(): choice_made.emit(i))
		var z := HBoxContainer.new()
		z.add_theme_constant_override("separation", 8)
		z.mouse_filter = Control.MOUSE_FILTER_PASS
		b.add_child(z)
		z.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		z.offset_left = 14
		z.offset_right = -14
		for e in k.get("gibt", []):
			z.add_child(symbol(e[0], e[1], e[2], e[3] if e.size() > 3 else -1, px))
		if not k.get("gibt", []).is_empty() and not k.get("kriegt", []).is_empty():
			var pf := lbl(30, Color(0.55, 0.3, 0.1), font_b)
			pf.text = "→"
			pf.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			pf.mouse_filter = Control.MOUSE_FILTER_IGNORE
			z.add_child(pf)
		for e in k.get("kriegt", []):
			z.add_child(symbol(e[0], e[1], e[2], -1, px))
		var tx := lbl(18, Color(0.3, 0.18, 0.08), font_b)
		tx.text = k.get("text", "")
		tx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tx.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tx.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if not (k.get("gibt", []).is_empty() and k.get("kriegt", []).is_empty()) else HORIZONTAL_ALIGNMENT_CENTER
		tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tx.mouse_filter = Control.MOUSE_FILTER_IGNORE
		z.add_child(tx)
		if not k.get("geht", true):
			z.modulate = Color(1, 1, 1, 0.55)
		var teile := func(l: Array) -> String: return " + ".join(l.map(func(e): return ("%d× " % e[2] if int(e[2]) > 1 else "") + String(e[1])))
		var satz: String = k.get("satz", "")
		if satz == "":
			satz = " → ".join([teile.call(k.get("gibt", [])), teile.call(k.get("kriegt", []))].filter(func(x): return x != ""))
		b.focus_entered.connect(func(): zeile.text = satz)
		b.mouse_entered.connect(func(): zeile.text = satz)
		liste.add_child(b)
		if i == 0:
			b.call_deferred("grab_focus")
	v.add_child(zeile)
	# eigene Sachen
	var fach := VBoxContainer.new()
	fach.visible = kram_offen
	fach.custom_minimum_size = Vector2(300, 0)
	var fk := lbl(22, Color(0.45, 0.15, 0.08), font_b)
	fk.text = "Meine Sachen"
	fk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fach.add_child(fk)
	var gr := GridContainer.new()
	gr.columns = 4 if eigenes.size() <= 20 else 6
	for e in eigenes:
		var sy := symbol(e[0], e[1], e[2], -1, 66)
		(sy as Control).mouse_filter = Control.MOUSE_FILTER_STOP
		sy.mouse_entered.connect(func(): zeile.text = "%d× %s" % [e[2], e[1]])
		if int(e[2]) == 1:
			pass
		gr.add_child(sy)
	if eigenes.is_empty():
		var l := lbl(18, Color(0.35, 0.25, 0.15))
		l.text = "Fusseln. Und ein Faden."
		fach.add_child(l)
	fach.add_child(gr)
	quer.add_child(fach)
	var unten := HBoxContainer.new()
	unten.alignment = BoxContainer.ALIGNMENT_CENTER
	unten.add_theme_constant_override("separation", 12)
	var kn := button("Meine Sachen ▸" if not kram_offen else "◂ Einklappen", "")
	kn.custom_minimum_size = Vector2(270, 46)
	kn.add_theme_font_size_override("font_size", 21)
	kn.pressed.connect(func():
		kram_offen = not kram_offen
		fach.visible = kram_offen
		kn.text = "Meine Sachen ▸" if not kram_offen else "◂ Einklappen"
		choice_panel.reset_size())
	unten.add_child(kn)
	var c := button(zu, "")
	c.custom_minimum_size = Vector2(270, 46)
	c.add_theme_font_size_override("font_size", 21)
	c.pressed.connect(func(): choice_made.emit(-1))
	unten.add_child(c)
	v.add_child(unten)
	if karten.is_empty():
		c.call_deferred("grab_focus")
	choice_panel.set_meta("pflicht", false)
	choice_panel.add_child(quer)
	full.add_child(choice_panel)
	choice_panel.resized.connect(_wahl_passend.bind(choice_panel))
	_wahl_passend(choice_panel)
	var r: int = await choice_made
	choice_panel.queue_free()
	choice_panel = null
	return r
