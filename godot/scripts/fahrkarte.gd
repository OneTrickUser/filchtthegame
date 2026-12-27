# Fahrkarte des Hogwarts-Express als gezeichnete Karte mit anklickbaren Feldern („Die Fahrkarten, bitte!“).
# Felder: name, gleis, datum, strecke, preis, siegel ("eule" echt, "huhn", "zahn"), vermerk (nie falsch, nur Text), rand ("biss", "folie", "foto")
class_name Fahrkarte
extends Control

signal gewaehlt(feld: String)
const FELDER := [["name", "FAHRGAST"], ["gleis", "GLEIS"], ["datum", "GÜLTIG AM"], ["strecke", "STRECKE"], ["preis", "PREIS"], ["siegel", "SIEGEL"]]
const RECHT := { "name": Rect2(34, 78, 470, 64), "gleis": Rect2(34, 158, 150, 64), "datum": Rect2(200, 158, 304, 64), "strecke": Rect2(34, 238, 470, 64), "preis": Rect2(34, 318, 300, 64), "siegel": Rect2(536, 92, 190, 190) }
var ui
var k := {}
var loch := 0.0                 # Loch der Zange (0 … 1)
var knoepfe := {}

func setup(u, karte: Dictionary) -> void:
	ui = u
	k = karte
	custom_minimum_size = Vector2(760, 440)
	for f in FELDER:
		var b := Button.new()
		b.flat = true
		var r: Rect2 = RECHT[f[0]]
		b.position = r.position
		b.size = r.size
		b.tooltip_text = "Hier stimmt was nicht!"
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.7, 0.1, 0.05, 0.10)
		sb.border_color = Color(0.62, 0.08, 0.05, 0.9)
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(6)
		b.add_theme_stylebox_override("hover", sb)
		b.add_theme_stylebox_override("focus", sb)
		b.add_theme_stylebox_override("pressed", sb)
		b.pressed.connect(func(): gewaehlt.emit(f[0]))
		b.set_meta("feld", f[0])
		add_child(b)
		knoepfe[f[0]] = b

func _draw() -> void:
	var tinte := Color(0.13, 0.08, 0.05)
	var rot := Color(0.55, 0.10, 0.07)
	var R := Rect2(6, 6, 748, 428)
	draw_rect(R.grow(3), Color(0, 0, 0, 0.25))
	draw_rect(R, Color(0.90, 0.80, 0.58))
	for i in 60:                                # Papierfasern
		var a := Vector2(fmod(i * 137.7, 740.0) + 8.0, fmod(i * 61.3, 420.0) + 8.0)
		draw_line(a, a + Vector2(14, 3).rotated(i), Color(0.55, 0.42, 0.24, 0.12), 1.0)
	draw_rect(R.grow(-10), rot, false, 3.0)
	draw_rect(R.grow(-16), Color(rot, 0.6), false, 1.0)
	draw_string(ui.font_b, Vector2(34, 54), "HOGWARTS-EXPRESS", HORIZONTAL_ALIGNMENT_LEFT, 480, 32, rot)
	draw_string(ui.font_r, Vector2(536, 52), "Nr. %05d" % (hash(k.get("name", "")) % 90000 + 10000 if hash(k.get("name", "")) > 0 else 4711), HORIZONTAL_ALIGNMENT_LEFT, 190, 20, tinte)
	for f in FELDER:
		var r: Rect2 = RECHT[f[0]]
		if f[0] == "siegel":
			_siegel(r, k.get("siegel", "eule"))
			continue
		draw_string(ui.font_r, r.position + Vector2(8, 18), f[1], HORIZONTAL_ALIGNMENT_LEFT, r.size.x, 15, Color(rot, 0.9))
		var t: String = k.get(f[0], "")
		var gr := 28
		while gr > 15 and (ui.font_b as Font).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x > r.size.x - 16.0:
			gr -= 1
		draw_string(ui.font_b, r.position + Vector2(8, 50), t, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 8.0, gr, tinte)
		draw_line(r.position + Vector2(6, 60), r.position + Vector2(r.size.x - 6.0, 60), Color(tinte, 0.35), 1.0)
	if k.has("vermerk"):
		draw_string(ui.font_i, Vector2(42, 414), "Vermerk: " + k.vermerk, HORIZONTAL_ALIGNMENT_LEFT, 680, 20, Color(0.16, 0.18, 0.42))
	match k.get("rand", ""):
		"biss":                                  # angeknabbert
			for i in 5:
				draw_circle(Vector2(756, 330 + i * 21), 15.0 + (i % 2) * 6.0, Color(0.42, 0.33, 0.22))
		"folie":
			for i in 5:
				draw_line(Vector2(100 + i * 150, 6), Vector2(40 + i * 150, 434), Color(1, 1, 1, 0.20), 16.0 - i * 2.0)
			draw_rect(Rect2(0, 0, 760, 440), Color(0.8, 0.9, 1.0, 0.35), false, 5.0)
		"herz":
			for i in 7:
				_herz(Vector2(560 + (i % 4) * 46, 322 + (i / 4) * 40), 9.0, Color(0.85, 0.3, 0.45))
	if loch > 0.0:
		draw_circle(Vector2(690, 372), 17.0 * minf(1.0, loch), Color(0.12, 0.09, 0.07))
		draw_arc(Vector2(690, 372), 18.0 * minf(1.0, loch), 0, TAU, 24, Color(0.6, 0.48, 0.3), 2.0)

func _herz(p: Vector2, r: float, c: Color) -> void:
	draw_circle(p + Vector2(-r * 0.5, 0), r * 0.62, c)
	draw_circle(p + Vector2(r * 0.5, 0), r * 0.62, c)
	draw_colored_polygon([p + Vector2(-r * 1.05, r * 0.25), p + Vector2(r * 1.05, r * 0.25), p + Vector2(0, r * 1.5)], c)

func _siegel(r: Rect2, art: String) -> void:
	var m := r.get_center()
	var w := Color(0.60, 0.07, 0.06)
	var d := Color(0.36, 0.02, 0.02)
	var h := Color(0.86, 0.36, 0.30)
	var P := PackedVector2Array()
	for i in 40:
		var a := TAU * i / 40.0
		P.append(m + Vector2(cos(a), sin(a)) * (82.0 + 5.0 * sin(a * 5.0 + 1.0) + 3.0 * sin(a * 9.0)))
	draw_colored_polygon(P, w)
	draw_arc(m, 66.0, 0, TAU, 40, d, 3.0, true)
	draw_arc(m + Vector2(-1, -1.5), 66.0, PI, 1.6 * PI, 24, h, 2.0, true)
	match art:
		"eule":
			var k_ := PackedVector2Array()
			for i in 30:
				var a := TAU * i / 30.0
				k_.append(m + Vector2(cos(a) * 34.0, 8.0 + sin(a) * 44.0))
			draw_colored_polygon(k_, d)
			for s in [-1.0, 1.0]:
				draw_colored_polygon([m + Vector2(s * 10, -30), m + Vector2(s * 34, -14), m + Vector2(s * 31, -50)], d)
				draw_circle(m + Vector2(s * 15, -12), 14.0, h)
				draw_circle(m + Vector2(s * 15, -12), 7.0, d)
				draw_arc(m + Vector2(s * 26, 18), 22.0, -0.8 if s > 0 else PI - 0.6, 0.8 if s > 0 else PI + 0.8, 10, h, 2.0)
			draw_colored_polygon([m + Vector2(-5, -4), m + Vector2(5, -4), m + Vector2(0, 9)], Color(0.95, 0.6, 0.3))
			for j in 3:
				for i in 4 - j % 2:
					draw_arc(m + Vector2(-15 + i * 10 + (j % 2) * 5, 18 + j * 9), 5.0, 0, PI, 6, h, 1.5)
		"huhn":
			draw_circle(m + Vector2(6, 18), 34.0, d)
			draw_circle(m + Vector2(-20, -18), 18.0, d)
			draw_colored_polygon([m + Vector2(-34, -10), m + Vector2(-6, -14), m + Vector2(-6, 22), m + Vector2(-28, 20)], d)
			draw_colored_polygon([m + Vector2(-38, -20), m + Vector2(-36, -10), m + Vector2(-54, -12)], Color(0.95, 0.6, 0.3))
			for i in 3:
				draw_circle(m + Vector2(-28 + i * 8, -38 + absf(i - 1) * 3), 6.5, h)
			draw_circle(m + Vector2(-25, -21), 4.0, h)
			draw_circle(m + Vector2(-37, -4), 4.0, h)
			for i in 3:
				draw_line(m + Vector2(30, 0), m + Vector2(54, -28 + i * 13), d, 9.0)
			draw_arc(m + Vector2(12, 14), 15.0, 0.0, 2.6, 10, h, 2.5)
			for x in [-2.0, 14.0]:
				draw_line(m + Vector2(x, 50), m + Vector2(x, 62), Color(0.95, 0.6, 0.3), 3.0)
		"zahn":                                # Lockharts Lächeln
			draw_circle(m + Vector2(0, -6), 40.0, d)
			for s in [-1.0, 1.0]:
				draw_circle(m + Vector2(s * 14, -18), 5.0, h)
				for i in 4:
					draw_arc(m + Vector2(s * (8 + i * 9), -44 + i * 5), 9.0, 0, TAU, 10, h, 3.0)
			draw_colored_polygon([m + Vector2(-26, 0), m + Vector2(26, 0), m + Vector2(16, 20), m + Vector2(-16, 20)], Color(0.96, 0.94, 0.88))
			for i in 5:
				draw_line(m + Vector2(-18 + i * 9, 0), m + Vector2(-13 + i * 6.5, 20), d, 1.5)
			for i in 4:
				draw_line(m + Vector2(38, -40), m + Vector2(38, -40) + Vector2(14, 0).rotated(i * PI / 4.0), Color(1, 0.95, 0.8), 2.0)
				draw_line(m + Vector2(38, -40), m + Vector2(38, -40) - Vector2(14, 0).rotated(i * PI / 4.0), Color(1, 0.95, 0.8), 2.0)
