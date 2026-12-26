# Die Karte (M): Pergament mit Tinte, das sich auffaltet; Grundriss der Gegend, Fußspuren mit Namensbändern,
# Aufgaben-Markierung. Zeigt nur, wohin – hinlaufen muss man selbst.
class_name MapView
extends Control

const INK := Color(0.25, 0.13, 0.05)
const INK_RED := Color(0.5, 0.08, 0.04)
const PAPER_HI := Color(0.96, 0.9, 0.74)
const STRIDE_PX := 11.0

var g
var info := {}
var is_open := false
var scripted := false         # Story steuert die Karte (nicht automatisch schließen)
var greet_lines: Array = []
var greet_n := 0.0            # schon geschriebene Zeichen
var ink_t := 0.0
var alpha := 0.0
var unfold := 0.0
var reveal := 0.0
var t := 0.0
var trails := {}              # instance_id -> { pts: [[Vector2, yaw, side]], last: Vector2, side, still }
var tex: Texture2D = load("res://textures/parchment.png")
var f_hand: Font = load("res://fonts/HomemadeApple.woff")
var f_name: Font = load("res://fonts/Caveat-Bold.woff")
var f_note: Font = load("res://fonts/Caveat.woff")
var f_title: Font = load("res://fonts/IMFellEnglish.woff")
var f_title_i: Font = load("res://fonts/IMFellEnglish-Italic.woff")
var f_ui: Font = load("res://fonts/Caladea-Regular.ttf")
# Layout
var paper := Rect2()
var origin := Vector2.ZERO
var sc := 1.0
var k := 1.0                  # Schriftskalierung (Bezug 1080p)
var center := Vector2.ZERO
var radius := 1000.0
var base_xf := Transform2D.IDENTITY

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

func set_info(d: Dictionary) -> void:
	info = d
	trails.clear()

func available() -> bool:
	return not info.is_empty()

func toggle() -> void:
	if is_open:
		close()
	else:
		open()

func open() -> void:
	if is_open or info.is_empty():
		return
	is_open = true
	unfold = 0.0
	reveal = 0.0
	visible = true
	g.audio.play("paper", -2.0)
	_ink_sound()

func _ink_sound() -> void:
	await get_tree().create_timer(0.35).timeout
	if is_open:
		g.audio.play("ink", -6.0)

# Das Pergament schreibt erst ein paar Zeilen an Filch, dann erscheint die Karte
func greet(lines: Array) -> void:
	scripted = true
	greet_lines = lines
	greet_n = 0.0
	open()
	var total := 0
	for l in lines:
		total += l.length()
	total += lines.size() * 8
	greet_fertig = false
	_klick = false
	while greet_n < total:
		if not is_open:
			open()   # falls doch zugeklappt wurde: wieder auf, sonst bliebe die Szene stehen
		if _klick:       # Klick beim Schreiben: Rest sofort zeigen
			greet_n = total
		await get_tree().process_frame
	# in Ruhe lesen lassen – weiter geht es erst mit Linksklick
	greet_fertig = true
	_klick = false
	var warte := 0.0
	while not _klick and not (g.dev_mode != "" and warte > 0.5):
		if not is_open:
			open()
		warte += get_process_delta_time()
		await get_tree().process_frame
	greet_fertig = false
	greet_lines = []
	reveal = 0.0
	g.audio.play("ink", -4.0)
	# auch die Karte selbst bleibt offen, bis man klickt
	await get_tree().create_timer(1.4).timeout
	greet_fertig = true
	_klick = false
	warte = 0.0
	while is_open and not _klick and not (g.dev_mode != "" and warte > 1.0):
		warte += get_process_delta_time()
		await get_tree().process_frame
	greet_fertig = false
	scripted = false

var greet_fertig := false
var _klick := false
func _input(e: InputEvent) -> void:
	if not scripted or not is_open:
		return
	if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or e.is_action_pressed("interact") or e.is_action_pressed("jump"):
		_klick = true
		get_viewport().set_input_as_handled()

func close() -> void:
	if not is_open:
		return
	is_open = false
	g.audio.play("paper", -4.0, 0.9)

# ---------------- Personen ----------------
func people() -> Array:
	var out: Array = []
	if g.filch:
		out.append({ "n": g.filch, "name": "Argus Filch", "imp": true, "cat": false })
	if g.cat:
		out.append({ "n": g.cat, "name": "Mrs. Norris", "imp": true, "cat": true })
	for n in get_tree().get_nodes_in_group("map_people"):
		if is_instance_valid(n) and n.is_inside_tree() and n.visible and n.get("map_name") != "":
			out.append({ "n": n, "name": n.map_name, "imp": n.map_important, "cat": false })
	# Ebenen: Räume tief unter dem Schloss liegen in denselben x/z-Koordinaten – nur die eigene Ebene zeigen
	if info.has("ylo"):
		out = out.filter(func(o): return o.n.global_position.y >= info.ylo and o.n.global_position.y <= info.yhi)
	return out

func _yaw_of(n: Node3D) -> float:
	var y = n.get("yaw")
	return y if y != null else n.rotation.y

func _update_trails(dt: float) -> void:
	if sc <= 0.0:
		return
	var stride := STRIDE_PX / sc
	var seen := {}
	for p in people():
		var n: Node3D = p.n
		var id := n.get_instance_id()
		seen[id] = true
		var pos := Vector2(n.global_position.x, n.global_position.z)
		if not trails.has(id):
			trails[id] = { "pts": [], "last": pos, "side": 1.0, "still": 0.0 }
		var tr: Dictionary = trails[id]
		var d: float = pos.distance_to(tr.last)
		if d > 8.0:
			tr.pts.clear()
			tr.last = pos
		elif d >= stride * (0.6 if p.cat else 1.0):
			tr.side = -tr.side
			tr.pts.append([pos, atan2(pos.x - tr.last.x, pos.y - tr.last.y), tr.side])
			if tr.pts.size() > 7:
				tr.pts.pop_front()
			tr.last = pos
			tr.still = 0.0
		else:
			tr.still += dt
			if tr.still > 1.2 and not tr.pts.is_empty():
				tr.pts.pop_front()
				tr.still = 0.9
	for id in trails.keys():
		if not seen.has(id):
			trails.erase(id)

# ---------------- Ablauf ----------------
func _process(dt: float) -> void:
	t += dt
	_layout()
	_update_trails(dt)
	alpha = move_toward(alpha, 1.0 if is_open else 0.0, dt * (4.0 if is_open else 5.0))
	if is_open:
		unfold = minf(1.0, unfold + dt * 2.6)
		if not greet_lines.is_empty():
			if unfold >= 1.0:
				greet_n += dt * 30.0
				ink_t -= dt
				if ink_t <= 0.0:
					ink_t = 0.8
					g.audio.play("ink", -8.0, randf_range(0.9, 1.15))
		elif unfold > 0.7:
			reveal = minf(1.0, reveal + dt * 0.9)
	else:
		unfold = maxf(0.0, unfold - dt * 3.0)
	visible = alpha > 0.001
	if visible:
		queue_redraw()

func _layout() -> void:
	if info.is_empty():
		return
	var S := get_viewport_rect().size
	k = S.y / 1080.0
	var b: Rect2 = info.bounds
	var pad_x := 46.0 * k
	var pad_t := 104.0 * k
	var pad_b := 70.0 * k
	var aw := S.x * 0.9 - pad_x * 2.0
	var ah := S.y * 0.9 - pad_t - pad_b
	sc = minf(aw / b.size.x, ah / b.size.y)
	var pw := maxf(b.size.x * sc + pad_x * 2.0, 520.0 * k)
	var ph := b.size.y * sc + pad_t + pad_b
	paper = Rect2((S - Vector2(pw, ph)) / 2.0 - Vector2(0, 10.0 * k), Vector2(pw, ph))
	origin = paper.position + Vector2((pw - b.size.x * sc) / 2.0, pad_t)
	center = paper.get_center()
	radius = paper.size.length() * 0.55 + 140.0 * k

func w2s(v: Vector2) -> Vector2:
	var b: Rect2 = info.bounds
	return origin + (v - b.position) * sc

func v3(p: Vector3) -> Vector2:
	return w2s(Vector2(p.x, p.z))

# Tinte breitet sich von der Mitte aus
func ink_a(at: Vector2) -> float:
	var front := reveal * radius
	return clampf((front - at.distance_to(center)) / (160.0 * k), 0.0, 1.0) * alpha

func ic(a: float, c := INK) -> Color:
	return Color(c.r, c.g, c.b, c.a * a)

# ---------------- Zeichnen ----------------
func _draw() -> void:
	if info.is_empty():
		return
	var S := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, S), Color(0.02, 0.01, 0.0, 0.62 * alpha))
	var sx := 0.18 + 0.82 * ease(unfold, -2.0)
	base_xf = Transform2D(0.0, Vector2(sx, 1.0), 0.0, Vector2(center.x * (1.0 - sx), 0.0))
	draw_set_transform_matrix(base_xf)
	# Schatten + Pergament
	draw_rect(Rect2(paper.position + Vector2(10, 14) * k, paper.size), Color(0, 0, 0, 0.35 * alpha))
	draw_texture_rect(tex, paper, false, Color(1, 1, 1, alpha))
	_folds()
	if not greet_lines.is_empty():
		_greeting()
	elif reveal > 0.0:
		_header()
		for s in info.shapes:
			_shape(s)
		_people()
		_objectives()
		_footer()
	draw_set_transform_matrix(Transform2D.IDENTITY)
	var hint := "[M] Karte zusammenfalten"
	if scripted:
		hint = "[Linksklick] weiter" if greet_fertig else ""
	var hs := f_ui.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, int(18 * k))
	draw_string(f_ui, Vector2((S.x - hs.x) / 2.0, paper.end.y + 34.0 * k), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, int(18 * k), Color(1, 0.95, 0.85, 0.8 * alpha))

func _greeting() -> void:
	var w := paper.size.x * 0.8
	# Schriftgröße so wählen, dass alle Zeilen aufs Pergament passen
	var fs := int(27 * k)
	var gap := 26.0 * k
	var total := 0.0
	while fs > 10:
		total = 0.0
		for l in greet_lines:
			total += f_hand.get_multiline_string_size(l, HORIZONTAL_ALIGNMENT_CENTER, w, fs).y + gap
		if total - gap <= paper.size.y * 0.78:
			break
		fs -= 1
		gap = 26.0 * k * fs / (27.0 * k)
	var y := paper.position.y + maxf(paper.size.y * 0.08, (paper.size.y - (total - gap)) / 2.0)
	var left := greet_n
	for l in greet_lines:
		if left <= 0.0:
			break
		var s: String = l.substr(0, int(left))
		left -= l.length() + 8.0
		var sz := f_hand.get_multiline_string_size(l, HORIZONTAL_ALIGNMENT_CENTER, w, fs)
		draw_multiline_string(f_hand, Vector2(paper.get_center().x - w / 2.0, y + fs), s, HORIZONTAL_ALIGNMENT_CENTER, w, fs, -1, ic(alpha))
		y += sz.y + gap

func _folds() -> void:
	# senkrechte Faltkanten (die Karte faltet sich in Bahnen)
	var n := 4
	for i in range(1, n):
		var x := paper.position.x + paper.size.x * i / n
		var y0 := paper.position.y
		var y1 := paper.end.y
		var w := 26.0 * k
		draw_polygon(PackedVector2Array([Vector2(x - w, y0), Vector2(x, y0), Vector2(x, y1), Vector2(x - w, y1)]),
			PackedColorArray([Color(0, 0, 0, 0), Color(0.2, 0.1, 0, 0.09 * alpha), Color(0.2, 0.1, 0, 0.09 * alpha), Color(0, 0, 0, 0)]))
		draw_polygon(PackedVector2Array([Vector2(x, y0), Vector2(x + w * 0.6, y0), Vector2(x + w * 0.6, y1), Vector2(x, y1)]),
			PackedColorArray([Color(1, 0.97, 0.85, 0.14 * alpha), Color(1, 1, 1, 0), Color(1, 1, 1, 0), Color(1, 0.97, 0.85, 0.14 * alpha)]))

func _text(font: Font, s: String, at: Vector2, size: float, col: Color, rot := 0.0, centered := true) -> void:
	var fs := int(size * k)
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_set_transform_matrix(base_xf * Transform2D(rot, at))
	draw_string(font, Vector2(-w / 2.0 if centered else 0.0, fs * 0.32), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	draw_set_transform_matrix(base_xf)

func _header() -> void:
	var top := paper.position.y
	var cx := paper.get_center().x
	var a := ink_a(Vector2(cx, top + 30.0 * k))
	_text(f_title_i, "Die Herren Kartenmacher präsentieren mit Stolz", Vector2(cx, top + 34.0 * k), 19.0, ic(a))
	var tw36 := f_title.get_string_size(info.title, HORIZONTAL_ALIGNMENT_LEFT, -1, int(36 * k)).x
	var tsize := minf(36.0, 36.0 * (paper.size.x - 70.0 * k) / maxf(1.0, tw36))
	_text(f_title, info.title, Vector2(cx, top + 70.0 * k), tsize, ic(a))
	# Windrose
	var c := Vector2(paper.end.x - 44.0 * k, paper.end.y - 92.0 * k)
	var r := 20.0 * k
	draw_arc(c, r, 0, TAU, 32, ic(a * 0.7), 1.2)
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r * 1.5), c + Vector2(r * 0.28, 0), c + Vector2(-r * 0.28, 0)]), ic(a))
	draw_polyline(PackedVector2Array([c + Vector2(0, r * 1.3), c + Vector2(r * 0.28, 0), c + Vector2(-r * 0.28, 0), c + Vector2(0, r * 1.3)]), ic(a), 1.2)
	_text(f_title, "N", c + Vector2(0, -r * 2.1), 18.0, ic(a))

func _footer() -> void:
	var obj: String = g.ui.obj_text.text if g.ui.obj_panel.visible else ""
	obj = RegEx.create_from_string("\\[[^\\]]*\\]").sub(obj, "", true).replace("(Q)", "").strip_edges()
	var y := paper.end.y - 32.0 * k
	var a := ink_a(Vector2(paper.get_center().x, y))
	if obj != "":
		_text(f_note, "Aufgabe: " + obj, Vector2(paper.get_center().x, y), 27.0, ic(a, INK_RED))
	else:
		_text(f_note, "Unfug verwaltet. Hausmeister im Dienst.", Vector2(paper.get_center().x, y), 24.0, ic(a * 0.7))

# ---------------- Formen ----------------
func inb(w: Vector2) -> bool:
	return (info.bounds as Rect2).has_point(w)

func _srect(r: Rect2) -> Rect2:
	r = r.intersection(info.bounds)
	var a := w2s(r.position)
	var b := w2s(r.end)
	return Rect2(a, b - a).abs()

func _shape(s: Dictionary) -> void:
	if s.has("cond") and not s.cond.call():
		return
	match s.t:
		"stream":
			var r := _srect(s.r)
			var a := ink_a(r.get_center())
			var o := PackedVector2Array()
			var u := PackedVector2Array()
			var x := r.position.x
			while x <= r.end.x:
				var w0 := sin(x * 0.05 / k) * 1.6 * k
				o.append(Vector2(x, r.position.y + w0))
				u.append(Vector2(x, r.end.y + w0))
				x += 4.0 * k
			u.reverse()
			_flaeche(o + u, WASSER, a)
		"stones":
			for w in s.pts:
				var p := w2s(w)
				draw_circle(p, 2.2 * k, ic(ink_a(p) * 0.75))
		"line":
			var a := w2s(s.pts[0])
			var b := w2s(s.pts[1])
			draw_line(a, b, ic(ink_a((a + b) / 2.0) * 0.85), s.get("w", 2.0) * k)
		"rect":
			if not (s.r as Rect2).intersects(info.bounds):
				return
			var r := _srect(s.r)
			if s.has("dyn") and is_instance_valid(s.dyn):
				var c: Vector2 = v3(s.dyn.global_position)
				r = Rect2(c - r.size / 2.0, r.size)
			var a := ink_a(r.get_center())
			if a <= 0.0:
				return
			var f: float = s.get("fill", 0.0)
			# Mauern und Häuser als ruhige, satte Flächen; Niedriges nur als Hauch – keine Schraffur, keine Strichreste
			if f <= 0.0:
				if r.size.x * r.size.y > 90.0 * k * k:
					draw_rect(r, ic(a * 0.07))
				return
			draw_rect(r, MAUER.lerp(PAPER_HI, 0.55 * (1.0 - f)) * Color(1, 1, 1, a))
		"water":
			var r := _srect(s.r)
			var a := ink_a(r.get_center())
			var pts := PackedVector2Array()
			for i in 49:
				var ang := TAU * i / 48.0
				var wob := 1.0 + 0.06 * sin(ang * 5.0) + 0.04 * sin(ang * 9.0 + 1.0)
				pts.append(r.get_center() + Vector2(cos(ang) * r.size.x * 0.5, sin(ang) * r.size.y * 0.5) * wob * 0.96)
			_flaeche(pts, WASSER, a)
			_text(f_hand, s.label, r.get_center(), 24.0, ic(a * 0.9))
		"rails":
			var b: Rect2 = info.bounds
			var a0 := w2s(Vector2(s.x, minf(s.z0, b.end.y)))
			var a1 := w2s(Vector2(s.x, maxf(s.z1, b.position.y)))
			var a := ink_a((a0 + a1) / 2.0)
			var o := Vector2(3.0 * k, 0)
			draw_line(a0 - o, a1 - o, ic(a * 0.8), 1.0)
			draw_line(a0 + o, a1 + o, ic(a * 0.8), 1.0)
		"path":
			var pts := PackedVector2Array()
			for p in s.pts:
				pts.append(w2s(p))
			var a := ink_a(pts[pts.size() / 2])
			draw_polyline(pts, Color(0.6, 0.42, 0.22, 0.34 * a), s.w * sc, true)
		"fence", "lamps":
			pass            # Kleinkram: machte die Karte nur unruhig
		"wall":
			var bb: Rect2 = info.bounds
			var a := w2s(Vector2(clampf(s.pts[0].x, bb.position.x, bb.end.x), s.pts[0].y))
			var b := w2s(Vector2(clampf(s.pts[1].x, bb.position.x, bb.end.x), s.pts[1].y))
			var al := ink_a((a + b) / 2.0)
			draw_line(a, b, ic(al * 0.9), 4.0 * k)
		"gate":
			var p := w2s(s.p)
			var al := ink_a(p)
			for sd in [-1.0, 1.0]:
				draw_rect(Rect2(p + Vector2(sd * 3.0 / 1.0 * sc - 3.0 * k, -3.0 * k), Vector2(6, 6) * k), ic(al))
			draw_arc(p, 2.4 * sc, PI, TAU, 12, ic(al * 0.7), 1.0)
		"trees":
			for w in s.pts:
				if not inb(w):
					continue
				var p := w2s(w)
				var al := ink_a(p)
				if al <= 0.0:
					continue
				draw_circle(p + Vector2(0.8, 1.0) * k, 4.6 * k, Color(LAUB.r * 0.8, LAUB.g * 0.8, LAUB.b * 0.8, 0.35 * al))
				draw_circle(p, 4.2 * k, Color(LAUB.r, LAUB.g, LAUB.b, 0.6 * al))
		"label":
			var p := w2s(s.p)
			_text(f_hand, s.text, p, s.size, ic(ink_a(p) * 0.92), s.get("rot", 0.0))

const MAUER := Color(0.47, 0.33, 0.2)
const WASSER := Color(0.42, 0.52, 0.5)
const LAUB := Color(0.5, 0.52, 0.3)

# Tuschefläche mit weichem, etwas dunklerem Rand
func _flaeche(pts: PackedVector2Array, c: Color, a: float) -> void:
	if pts.size() < 3 or a <= 0.0:
		return
	draw_colored_polygon(pts, Color(c.r, c.g, c.b, 0.38 * a))
	var rand := pts.duplicate()
	rand.append(pts[0])
	draw_polyline(rand, Color(c.r * 0.7, c.g * 0.7, c.b * 0.7, 0.55 * a), 1.6 * k, true)

# ---------------- Fußspuren ----------------
func _ellipse(c: Vector2, rx: float, ry: float, ang: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := TAU * i / 10.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry).rotated(ang))
	draw_colored_polygon(pts, col)

func _foot(p: Vector2, yaw: float, side: float, a: float, cat: bool) -> void:
	var dir := Vector2(sin(yaw), cos(yaw))
	var perp := Vector2(-dir.y, dir.x)
	var ang := dir.angle() - PI / 2.0
	if cat:
		var c := p + perp * side * 1.6 * k
		draw_circle(c, 1.7 * k, ic(a))
		for j in [-1.0, 0.0, 1.0]:
			draw_circle(c + dir * 2.4 * k + perp * j * 1.5 * k, 0.8 * k, ic(a))
		return
	var c := p + perp * side * 2.6 * k
	_ellipse(c + dir * 2.0 * k, 2.4 * k, 3.6 * k, ang, ic(a))
	_ellipse(c - dir * 3.4 * k, 1.9 * k, 2.0 * k, ang, ic(a))

func _people() -> void:
	var list := people()
	# erst die unwichtigen, dann die wichtigen obendrauf
	list.sort_custom(func(x, y): return (not x.imp) and y.imp)
	var b: Rect2 = info.bounds
	placed.clear()
	var later: Array = []
	for p in list:
		var n: Node3D = p.n
		var w := Vector2(n.global_position.x, n.global_position.z)
		if not b.grow(2.0).has_point(w):
			continue
		var sp := w2s(w)
		var a := ink_a(sp) * (1.0 if p.imp else 0.55)
		if a <= 0.0:
			continue
		var tr = trails.get(n.get_instance_id())
		if tr:
			var cnt: int = tr.pts.size()
			for i in cnt:
				var f: Array = tr.pts[i]
				_foot(w2s(f[0]), f[1], f[2], a * float(i + 1) / (cnt + 1), p.cat)
		# stehendes Paar an der aktuellen Stelle
		var y := _yaw_of(n)
		_foot(sp, y, -1.0, a, p.cat)
		_foot(sp + Vector2(sin(y), cos(y)) * 1.5 * k, y, 1.0, a, p.cat)
		later.append([sp, p.name, a, p.imp])
	# Bänder erst nach allen Spuren, Wichtige zuerst platzieren (bekommen die besten Plätze)
	later.reverse()
	for e in later:
		_banner(e[0], e[1], e[2], e[3])

var placed: Array = []
func _free_spot(sp: Vector2, size: Vector2) -> Vector2:
	var offs := [-15.0, 17.0, -37.0, 39.0, -59.0, 61.0]
	for o in offs:
		var c := sp + Vector2(0, o * k)
		var r := Rect2(c - size / 2.0, size).grow(2.0 * k)
		var ok := true
		for q in placed:
			if r.intersects(q):
				ok = false
				break
		if ok:
			placed.append(r)
			return c
	return sp + Vector2(0, -15.0 * k)

func _banner(sp: Vector2, s: String, a: float, imp: bool) -> void:
	if not imp:
		var w := f_note.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(16 * k)).x
		var at0 := _free_spot(sp, Vector2(w, 14.0 * k))
		_text(f_note, s, at0, 16.0, ic(a * 0.9))
		return
	var fs := int(20 * k)
	var tw := f_name.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var at := _free_spot(sp, Vector2(tw + 34.0 * k, 23.0 * k))
	if absf(at.y - sp.y) > 20.0 * k:
		draw_line(sp, at + Vector2(0, (11.0 if at.y < sp.y else -11.0) * k), ic(a * 0.5), 1.0)
	var r := Rect2(at - Vector2(tw / 2.0 + 8.0 * k, 11.0 * k), Vector2(tw + 16.0 * k, 21.0 * k))
	# Bandenden
	for sd in [-1.0, 1.0]:
		var ex := r.position.x if sd < 0 else r.end.x
		var tail := PackedVector2Array([Vector2(ex, r.position.y + 4.0 * k), Vector2(ex + sd * 9.0 * k, r.position.y + 2.0 * k),
			Vector2(ex + sd * 5.0 * k, r.get_center().y + 3.0 * k), Vector2(ex + sd * 9.0 * k, r.end.y + 3.0 * k), Vector2(ex, r.end.y)])
		draw_colored_polygon(tail, Color(PAPER_HI.r * 0.9, PAPER_HI.g * 0.86, PAPER_HI.b * 0.8, a))
		tail.append(tail[0])
		draw_polyline(tail, ic(a * 0.8), 1.0, true)
	draw_rect(r, Color(PAPER_HI.r, PAPER_HI.g, PAPER_HI.b, a))
	draw_rect(r, ic(a * 0.9), false, 1.2)
	_text(f_name, s, r.get_center() + Vector2(0, 0.5 * k), 20.0, ic(a))

# ---------------- Aufgaben ----------------
func _objectives() -> void:
	var b: Rect2 = info.bounds
	var an = g.level_root.get_node_or_null("Annex") if g.level_root else null
	for m in g.markers:
		var pv = m.pos
		var v: Vector3 = pv.call() if pv is Callable else pv
		if an and g.active:
			# Ziel in einem anderen Abschnitt: auf der Karte nur die Tür dorthin zeigen
			var fz: String = an.zone_of(g.active.global_position)
			var mz: String = an.zone_of(v)
			if fz != mz:
				var d = an.door_toward(fz, mz)
				if d == null:
					continue
				var dp := w2s(Vector2(d.at.x, d.at.z))
				var da := ink_a(dp)
				var rr := (10.0 + sin(t * 4.0) * 2.0) * k
				draw_arc(dp, rr, 0, TAU, 24, ic(da, INK_RED), 2.0, true)
				_text(f_hand, "→ " + an.zone_title(mz), dp + Vector2(0, -rr - 14.0 * k), 18.0, ic(da, INK_RED))
				continue
		var w := Vector2(v.x, v.z)
		if b.has_point(w):
			var p := w2s(w)
			var a := ink_a(p)
			var r := (12.0 + sin(t * 4.0) * 2.0) * k
			draw_arc(p, r, 0, TAU, 28, ic(a, INK_RED), 2.0, true)
			draw_arc(p, r + 4.0 * k, 0.3, TAU - 0.4, 28, ic(a * 0.6, INK_RED), 1.2, true)
			draw_line(p + Vector2(-5, -5) * k, p + Vector2(5, 5) * k, ic(a, INK_RED), 2.0)
			draw_line(p + Vector2(-5, 5) * k, p + Vector2(5, -5) * k, ic(a, INK_RED), 2.0)
			_text(f_hand, "Hier!", p + Vector2(0, -r - 14.0 * k), 20.0, ic(a, INK_RED))
		else:
			# Pfeil am Kartenrand
			var c := w2s(b.get_center())
			var tgt := w2s(w)
			var d := (tgt - c).normalized()
			var half := b.size * sc * 0.5 - Vector2(18, 18) * k
			var f := minf(half.x / maxf(0.001, absf(d.x)), half.y / maxf(0.001, absf(d.y)))
			var p := c + d * f
			var a := ink_a(p)
			var perp := Vector2(-d.y, d.x)
			draw_colored_polygon(PackedVector2Array([p + d * 12.0 * k, p - d * 6.0 * k + perp * 8.0 * k, p - d * 6.0 * k - perp * 8.0 * k]), ic(a, INK_RED))
			_text(f_hand, "dort entlang", p - d * 26.0 * k, 16.0, ic(a, INK_RED))
