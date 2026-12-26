# Hogsmeade am Abend: kleiner Bahnhof, Zug, Kutschen ohne Pferde, Weg zum Schlosstor (Zäune, Laternen, Bäume),
# See, Dorf in der Ferne, Schloss-Silhouette auf dem Hügel. Liefert auch die Zeichnung für die Karte.
class_name Village
extends Station

# Mittellinie des Weges (x, z) vom Bahnhofshof bis zum Tor
const PATH := [Vector2(10, -50), Vector2(10, -60), Vector2(16, -72), Vector2(13, -86), Vector2(13, -97), Vector2(18, -104), Vector2(20, -110)]
const PATH_W := 4.0
# Fortsetzung hinter dem Tor bis zum Schlosshügel (nur zum Anschauen – die Kutschen fahren dort hinauf)
const PATH2 := [Vector2(20, -110), Vector2(20, -124), Vector2(27, -140), Vector2(24, -158), Vector2(30, -176), Vector2(27, -192), Vector2(25, -204)]
# Bach quer über den Weg (fließt in den See) mit Trittsteinen
const STREAM := Rect2(-30, -94, 74, 6)
const STONES := [Vector2(13.2, -89.4), Vector2(12.7, -91.0), Vector2(13.3, -92.6)]
const STONE_TOP := 0.4
# umstürzender toter Baum: Fuß westlich des Weges, fällt quer darüber
const LOG_C := Vector2(13, -66)
var log_fallen := false
var log_pivot: Node3D
var log_a := Vector2.ZERO
var log_b := Vector2.ZERO
const GATE := Vector3(20, 0, -112)
var trees: Array = []          # Vector2
var houses: Array = []         # Rect2 (Weltkoordinaten x/z)
var lamps: Array = []          # Vector2
var coaches: Array = []        # Node3D
var gate_l: Node3D
var gate_r: Node3D
var gate_col: StaticBody3D

func build(parent: Node3D) -> void:
	root = Node3D.new()
	root.name = "Village"
	parent.add_child(root)
	M.brick = tex_mat("brick", Color(0.92, 0.9, 0.88), 0.3)
	M.stone = hd("stone", Color(0.36, 0.34, 0.31))
	M.slab = tex_mat("slab", Color(0.66, 0.64, 0.6), 0.3)
	M.wood = tex_mat("wood", Color(1, 1, 1), 0.6)
	M.dark_wood = hd("wood_dark", Color(0.2, 0.13, 0.08))
	M.gravel = tex_mat("gravel", Color(0.8, 0.78, 0.74), 0.8)
	M.dirt = hd("dirt", Color(0.24, 0.18, 0.12))
	M.red = tex_mat("paint", Color(0.55, 0.06, 0.07), 0.3)
	M.red.metallic = 0.2
	M.black = tex_mat("paint", Color(0.07, 0.07, 0.08), 0.3)
	M.black.metallic = 0.4
	M.green_iron = tex_mat("paint", Color(0.12, 0.25, 0.18), 0.4)
	M.gold = col_mat(Color(0.85, 0.65, 0.25), 0.35, 0.8)
	M.steel = col_mat(Color(0.55, 0.56, 0.58), 0.3, 0.9)
	M.iron = col_mat(Color(0.1, 0.1, 0.11), 0.5, 0.7)
	M.window = col_mat(Color(0.9, 0.7, 0.4), 0.2, 0.0, Color(1.0, 0.66, 0.32), 0.9)
	M.leather = HdMat.paint(Color(0.35, 0.2, 0.12), "brown_leather", 1.6)
	M.tweed = HdMat.paint(Color(0.3, 0.32, 0.22), "poly_wool_herringbone", 2.0)
	M.lamp = col_mat(Color(1, 0.9, 0.7), 0.3, 0.0, Color(1.0, 0.8, 0.5), 4.0)
	M.roof = hd("roof", Color(0.15, 0.135, 0.14))
	M.leaf = hd("hedge", Color(0.12, 0.2, 0.1))
	M.pine = col_mat(Color(0.08, 0.15, 0.1), 0.9)
	M.bark = hd("bark", Color(0.25, 0.19, 0.13))
	M.castle = hd("stone", Color(0.2, 0.2, 0.25), {"scale": 0.15})
	M.castle_win = col_mat(Color(1, 0.8, 0.45), 0.5, 0.0, Color(1.0, 0.75, 0.4), 5.0)
	var water := ShaderMaterial.new()
	water.shader = load("res://shaders/wasser.gdshader")
	water.set_shader_parameter("tief", Color(0.012, 0.03, 0.045))
	water.set_shader_parameter("flach", Color(0.03, 0.06, 0.075))
	water.set_shader_parameter("wellen", 2.2)
	water.set_shader_parameter("alpha", 1.0)
	M.water = water
	M.wood_roof = hd("wood_dark", Color(0.36, 0.23, 0.14))
	M.grass = _grass_mat()
	M.stone_trim = hd("trim", Color(0.37, 0.35, 0.32))
	build_ground()
	build_station()
	build_train()
	build_yard_fences()
	build_path()
	build_gate()
	build_stream()
	build_dead_tree()
	build_scenery()
	spots.exit_train = Vector3(-1.6, 0, -24.0)
	spots.in_train = Vector3(-3.2, 0, -24.0)
	spots.drop = Vector3(13.5, 0, -82.0)
	spots.gate = GATE + Vector3(0, 0, 1.8)
	spots.coach_end = Vector3(20, 0, -110)

func _grass_mat() -> Material:
	return HdMat.surf("grass", Color(0.21, 0.26, 0.12), {"scale": 0.22})

# ---------------- Boden ----------------
func build_ground() -> void:
	# Hof + Weg-Gelände (Oberkante 0), Gleisbett liegt tiefer
	box(Vector3(31.2, -0.5, -55), Vector3(67.2, 1.0, 170), M.grass)             # x -2.6..65
	box(Vector3(-35, -0.5, -107.5), Vector3(60, 1.0, 65), M.grass)              # Westen hinter dem Zugende
	box(Vector3(-35, -0.5, -20), Vector3(52, 1.0, 100), M.grass)                # hinter dem Gleis
	# Bahnsteig
	box(Vector3(1.2, -0.54, -22), Vector3(7.6, 1.1, 64), M.slab)   # 1 cm über der Wiese (kein Flimmern)
	# Gleisbett
	box(Vector3(-6.0, -1.15, -30), Vector3(6.8, 0.1, 90), M.gravel)
	for x in [-4.92, -3.48]:
		box(Vector3(x, -1.0, -30), Vector3(0.08, 0.16, 90), M.steel, false)
	for i in 58:
		box(Vector3(-4.2, -1.07, 13.5 - i * 1.5), Vector3(2.4, 0.08, 0.25), M.wood, false)
	add_collider(Vector3(-2.6, 0.6, -22), Vector3(0.1, 1.2, 64))
	# See im Westen
	var lake := box(Vector3(-30, 0.02, -95), Vector3(56, 0.02, 60), M.water, false)
	lake.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# ---------------- Bahnhof ----------------
func build_station() -> void:
	# Bahnhofshäuschen
	prop("Bahnhof_Hogsmeade", Vector3(9.0, 0, -9.0))
	add_collider(Vector3(9.0, 1.8, -9.0), Vector3(6.0, 3.6, 10.0))
	houses.append(Rect2(6.0, -14.0, 6.0, 10.0))
	for z in [-5.6, -12.4]:
		var ol := OmniLight3D.new()
		ol.position = Vector3(5.2, 2.0, z)
		ol.light_color = Color(1.0, 0.7, 0.4)
		ol.light_energy = 0.8
		ol.omni_range = 5.0
		root.add_child(ol)
	sign_board(Vector3(4.66, 3.62, -9.0), 3.0, 0.5, "HOGSMEADE", -PI / 2, Color(0.12, 0.08, 0.05), 80)
	# Bahnsteiglampen
	for z in [4.0, -8.0, -20.0, -32.0, -44.0]:
		lamp_post(Vector2(3.8, z), z == -20.0 or z == -44.0)
	for z in [-2.0, -38.0]:
		bench(Vector3(4.3, 0, z), -PI / 2)
	# Kutschen ohne Pferde (ziehen gleich los)
	for i in 3:
		var c := coach(Vector3(12.8, 0, -22.0 - i * 6.5), PI)
		coaches.append(c)
	spots.board_door = Vector3(-2.0, 0, -24.0)
	spots.van_door = Vector3(-2.0, 0, -8.0)

func coach(p: Vector3, rot_y: float) -> Node3D:
	var g := Node3D.new()
	g.position = p
	g.rotation.y = rot_y
	root.add_child(g)
	prop("Kutsche", Vector3.ZERO, 0.0, {}, g)
	return g

func lamp_post(p: Vector2, light := true) -> void:
	prop("Laternenpfahl", Vector3(p.x, 0, p.y), sin(p.x * 3.0 + p.y) * 1.5)
	lamps.append(p)
	if light:
		var ol := OmniLight3D.new()
		ol.position = Vector3(p.x, 3.0, p.y)
		ol.light_color = Color(1.0, 0.75, 0.45)
		ol.light_energy = 2.8
		ol.omni_range = 11.0
		root.add_child(ol)

# ---------------- Zäune ----------------
func fence(a: Vector2, b: Vector2, posts := true) -> void:
	var d := b - a
	var L := d.length()
	if L < 0.05:
		return
	var yaw := atan2(d.x, d.y)
	var mid := (a + b) / 2.0
	if posts:
		var n := maxi(1, roundi(L / 2.4))
		for i in n + 1:
			var p := a.lerp(b, float(i) / n)
			prop("Zaunpfosten", Vector3(p.x, 0, p.y), p.x * 7.0 + p.y)
			if i < n:
				var q := a.lerp(b, (i + 0.5) / n)
				var f := prop("Zaunfeld", Vector3(q.x, 0, q.y), yaw + (PI if i % 2 else 0.0))
				f.scale.z = L / n / 2.4
	add_collider(Vector3(mid.x, 0.8, mid.y), Vector3(0.3, 1.6, L + 0.3), yaw)

func build_yard_fences() -> void:
	fence(Vector2(-2.6, 10), Vector2(14, 10))
	fence(Vector2(14, 10), Vector2(14, -50))
	fence(Vector2(-2.6, -54), Vector2(7.4, -50))
	fence(Vector2(14, -50), Vector2(12.6, -50))

# ---------------- Weg ----------------
func _offset(pts: Array, d: float) -> Array:
	var out: Array = []
	for i in pts.size():
		var a: Vector2 = pts[maxi(0, i - 1)]
		var b: Vector2 = pts[mini(pts.size() - 1, i + 1)]
		var t := (b - a).normalized()
		var n := Vector2(-t.y, t.x)
		out.append(pts[i] + n * d)
	return out

# Catmull-Rom-Kurve durch die Wegpunkte, gleichmäßig abgetastet
static func spline(pts: Array, step := 0.7) -> Array:
	var out: Array = []
	for i in pts.size() - 1:
		var p0: Vector2 = pts[maxi(0, i - 1)]
		var p1: Vector2 = pts[i]
		var p2: Vector2 = pts[i + 1]
		var p3: Vector2 = pts[mini(pts.size() - 1, i + 2)]
		var n := maxi(2, int(p1.distance_to(p2) / step))
		for k in n:
			var t := float(k) / n
			var t2 := t * t
			var t3 := t2 * t
			out.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	out.append(pts[-1])
	return out

# Weg als weiches Band: unregelmäßige Breite, Ränder blenden ins Gras über (keine Rechtecke mehr)
func _ribbon(sp: Array, w: float, y: float) -> void:
	var core := SurfaceTool.new()
	core.begin(Mesh.PRIMITIVE_TRIANGLES)
	var edge := SurfaceTool.new()
	edge.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev := {}
	var acc := 0.0
	for i in sp.size():
		var a: Vector2 = sp[maxi(0, i - 1)]
		var b: Vector2 = sp[mini(sp.size() - 1, i + 1)]
		var t := (b - a).normalized()
		var nrm := Vector2(-t.y, t.x)
		var c: Vector2 = sp[i]
		if i > 0:
			acc += c.distance_to(sp[i - 1])
		var hw := w / 2.0 * (1.0 + 0.12 * sin(acc * 0.37) + 0.07 * sin(acc * 1.3 + 1.0))
		var gap := STREAM.grow(0.2).has_point(c)
		var cur := { "l": c + nrm * hw, "r": c - nrm * hw, "lo": c + nrm * (hw + 0.9), "ro": c - nrm * (hw + 0.9), "gap": gap }
		if not prev.is_empty() and not gap and not prev.gap:
			var P := func(v: Vector2) -> Vector3: return Vector3(v.x, y, v.y)
			for q in [[prev.l, prev.r, cur.r], [prev.l, cur.r, cur.l]]:
				for v in q:
					core.set_normal(Vector3.UP)
					core.add_vertex(P.call(v))
			for sd in [["l", "lo"], ["r", "ro"]]:
				var i0: Vector2 = prev[sd[0]]; var o0: Vector2 = prev[sd[1]]
				var i1: Vector2 = cur[sd[0]]; var o1: Vector2 = cur[sd[1]]
				var quad := [[i0, 1.0], [o0, 0.0], [o1, 0.0], [i0, 1.0], [o1, 0.0], [i1, 1.0]]
				if sd[0] == "r":
					quad = [[i0, 1.0], [o1, 0.0], [o0, 0.0], [i0, 1.0], [i1, 1.0], [o1, 0.0]]
				for v in quad:
					edge.set_color(Color(1, 1, 1, v[1]))
					edge.set_normal(Vector3.UP)
					edge.add_vertex(Vector3(v[0].x, y - 0.002, v[0].y))
		prev = cur
	var mc := MeshInstance3D.new()
	mc.mesh = core.commit()
	var cm := HdMat.std("dirt", Color(0.27, 0.21, 0.145))
	cm.cull_mode = BaseMaterial3D.CULL_DISABLED
	mc.material_override = cm
	mc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mc)
	var em := HdMat.std("dirt", Color(0.27, 0.21, 0.145))
	em.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	em.vertex_color_use_as_albedo = true
	em.cull_mode = BaseMaterial3D.CULL_DISABLED
	var me := MeshInstance3D.new()
	me.mesh = edge.commit()
	me.material_override = em
	me.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(me)

func build_path() -> void:
	_ribbon(spline([Vector2(9.0, -24.0), Vector2(9.0, -40.0)] + PATH + PATH2.slice(1)), PATH_W, 0.016)
	for side in [-1.0, 1.0]:
		var o := _offset(PATH, side * (PATH_W / 2.0 + 0.6))
		for i in o.size() - 1:
			fence(o[i], o[i + 1])
	# Laternen abwechselnd links/rechts
	var k := 0
	for i in PATH.size() - 1:
		var a: Vector2 = PATH[i]
		var b: Vector2 = PATH[i + 1]
		var n := int(a.distance_to(b) / 7.0)
		for j in n:
			var p := a.lerp(b, (j + 0.5) / n)
			var t := (b - a).normalized()
			var side := 1.0 if k % 2 == 0 else -1.0
			var lp := p + Vector2(-t.y, t.x) * side * (PATH_W / 2.0 + 0.2)
			if STREAM.grow(1.0).has_point(lp):
				continue
			lamp_post(lp, k % 2 == 0)
			k += 1

# ---------------- Tor ----------------
func build_gate() -> void:
	var g := GATE
	for s in [-1.0, 1.0]:
		var px: float = g.x + s * 3.0
		prop("Torpfeiler", Vector3(px, 0, g.z))
		add_collider(Vector3(px, 2.25, g.z), Vector3(1.2, 4.5, 1.2))
		prop("Laterne_Arm", Vector3(px, 3.3, g.z + 0.5), 0.0, { "scale": 1.3 })
	var ol := OmniLight3D.new()
	ol.position = g + Vector3(0, 3.6, 1.6)
	ol.light_color = Color(1.0, 0.75, 0.45)
	ol.light_energy = 2.4
	ol.omni_range = 12.0
	ol.shadow_enabled = true
	ol.shadow_bias = 0.35
	ol.shadow_normal_bias = 2.5
	root.add_child(ol)
	# Mauer links und rechts
	box(Vector3((g.x - 3.6 - 45.0) / 2.0, 1.5, g.z), Vector3(g.x - 3.6 + 45.0, 3.0, 0.8), M.stone)
	box(Vector3((g.x + 3.6 + 70.0) / 2.0, 1.5, g.z), Vector3(70.0 - g.x - 3.6, 3.0, 0.8), M.stone)
	for r in [[g.x - 3.7, -45.0], [70.0, g.x + 3.7]]:
		var L: float = r[0] - r[1]
		box(Vector3((r[0] + r[1]) / 2.0, 3.08, g.z), Vector3(L, 0.18, 1.05), M.stone_trim, false)
		box(Vector3((r[0] + r[1]) / 2.0, 0.25, g.z), Vector3(L, 0.5, 1.0), M.stone_trim, false)
		for i in int(L / 6.0):
			box(Vector3(r[1] + 3.0 + i * 6.0, 1.6, g.z), Vector3(0.7, 3.2, 1.1), M.stone_trim, false)
	# Flügel (drehen an den Pfeilern)
	gate_l = Node3D.new()
	gate_l.position = Vector3(g.x - 2.4, 0, g.z)
	root.add_child(gate_l)
	gate_r = Node3D.new()
	gate_r.position = Vector3(g.x + 2.4, 0, g.z)
	root.add_child(gate_r)
	for pair in [[gate_l, 1.0], [gate_r, -1.0]]:
		var leaf: Node3D = pair[0]
		var dir: float = pair[1]
		prop("Torfluegel", Vector3.ZERO, 0.0 if dir > 0.0 else PI, {}, leaf)
	gate_col = add_collider(Vector3(g.x, 1.7, g.z), Vector3(4.8, 3.4, 0.4))

func open_gate() -> void:
	gate_col.queue_free()
	var tw := root.create_tween().set_parallel(true)
	tw.tween_property(gate_l, "rotation:y", 1.6, 2.0).set_trans(Tween.TRANS_SINE)
	tw.tween_property(gate_r, "rotation:y", -1.6, 2.0).set_trans(Tween.TRANS_SINE)

# ---------------- Landschaft ----------------
func _near_path(p: Vector2, d: float) -> bool:
	for i in PATH.size() - 1:
		var a: Vector2 = PATH[i]
		var b: Vector2 = PATH[i + 1]
		var ab := b - a
		var k := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		if p.distance_to(a + ab * k) < d:
			return true
	return false

func tree(p: Vector2, s: float, pine: bool) -> void:
	trees.append(p)
	var h := absf(sin(p.x * 12.9898 + p.y * 78.233))
	var kind := (["Tanne_A", "Tanne_B", "Tanne_B"] if pine else ["Baum_A", "Baum_B", "Baum_A"])[int(h * 2.99)] as String
	var f := s * (0.62 if kind == "Tanne_A" else (0.8 if pine else 1.05))
	if not _plant.has(kind):
		_plant[kind] = []
	(_plant[kind] as Array).append(Transform3D(Basis(Vector3.UP, h * TAU).scaled(Vector3.ONE * f), Vector3(p.x, -0.05, p.y)))
	add_collider(Vector3(p.x, 1.5, p.y), Vector3(0.5 * s, 3.0, 0.5 * s))

# gesammelte Pflanzen als wenige große Objekte anlegen
var _plant := {}
func _plant_all(shadow := true) -> void:
	for k in _plant:
		# in Gruppen teilen, damit die Kamera ganze Gruppen auslassen kann
		var cells := {}
		for x: Transform3D in _plant[k]:
			var c := Vector2i(floori(x.origin.x / 40.0), floori(x.origin.z / 40.0))
			if not cells.has(c):
				cells[c] = []
			(cells[c] as Array).append(x)
		for c in cells:
			var n := HdPlants.many(k, cells[c], {"bright": 0.5, "tint": Color(1.0, 0.92, 0.72)} if k == "Gras" else {}, shadow and k != "Gras")
			if k == "Gras":
				n.visibility_range_end = 45.0
				n.visibility_range_end_margin = 8.0
				n.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
			root.add_child(n)
	_plant = {}

# Grasbüschel in einem Rechteck verstreuen; frei(p) entscheidet, wo nichts wächst
func scatter_grass(r: Rect2, n: int, frei: Callable, smin := 0.4, smax := 0.95, kind := "Gras") -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(r.position.x * 31 + r.position.y * 17 + n)
	if not _plant.has(kind):
		_plant[kind] = []
	for i in n:
		var p := Vector2(rng.randf_range(r.position.x, r.end.x), rng.randf_range(r.position.y, r.end.y))
		if frei.call(p):
			(_plant[kind] as Array).append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(smin, smax)), Vector3(p.x, 0.0, p.y)))

func rock(p: Vector3, s: float, k := -1) -> MeshInstance3D:
	var h := absf(sin(p.x * 91.7 + p.z * 47.3))
	return prop("Fels_%s" % "ABCD"[k if k >= 0 else int(h * 3.99)], p, h * TAU, { "scale": s })

func house(c: Vector2, w: float, d: float, h: float, rot := 0.0) -> void:
	var nm := "Haus_%s" % "ABC"[houses.size() % 3]
	var m := prop(nm, Vector3(c.x, 0, c.y), rot)
	var nat: Vector3 = { "Haus_A": Vector3(5, 4, 7), "Haus_B": Vector3(6, 5, 8), "Haus_C": Vector3(5, 3.6, 6) }[nm]
	m.scale = Vector3(w, h, d) / nat
	houses.append(Rect2(c.x - w / 2, c.y - d / 2, w, d))
	var ol := OmniLight3D.new()
	ol.position = Vector3(c.x - w / 2 - 1.2, 1.8, c.y)
	ol.light_color = Color(1.0, 0.68, 0.38)
	ol.light_energy = 1.0
	ol.omni_range = 6.0
	root.add_child(ol)

func build_beyond_gate() -> void:
	# Wiese hinter dem Tor bis zum Schlosshügel
	box(Vector3(20, -0.5, -220), Vector3(220, 1.0, 160), M.grass, false)
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var sp := spline(PATH2)
	var k := 0
	for i in range(8, sp.size() - 4, 11):
		var a: Vector2 = sp[i - 1]
		var b: Vector2 = sp[i + 1]
		var t := (b - a).normalized()
		var side := 1.0 if k % 2 == 0 else -1.0
		lamp_post(sp[i] + Vector2(-t.y, t.x) * side * (PATH_W / 2.0 + 0.4), k % 3 == 0)
		k += 1
	var n := 0
	var tries := 0
	while n < 60 and tries < 1500:
		tries += 1
		var p := Vector2(rng.randf_range(-30, 75), rng.randf_range(-118, -200))
		if p.distance_to(Vector2(25, -215)) < 48.0:
			continue
		var near := false
		for q in sp:
			if p.distance_to(q) < PATH_W / 2.0 + 2.5:
				near = true
				break
		if near or absf(p.y - GATE.z) < 5.0:
			continue
		tree(p, rng.randf_range(0.8, 1.4), rng.randf() < 0.7)
		n += 1

func build_scenery() -> void:
	build_beyond_gate()
	var rng := RandomNumberGenerator.new()
	rng.seed = 4711
	var n := 0
	var tries := 0
	while n < 70 and tries < 2000:
		tries += 1
		var p := Vector2(rng.randf_range(-6, 34), rng.randf_range(-118, 14))
		if p.x < 15.0 and p.y > -52.0:
			continue   # Bahnhofshof
		if p.x < 3.0 and p.y > -64.0:
			continue
		if p.x < 4.0 and p.y < -64.0 and p.y > -126.0 and p.x < 0.0:
			continue   # See
		if _near_path(p, PATH_W / 2.0 + 3.4) or p.distance_to(Vector2(GATE.x, GATE.z)) < 8.0:
			continue
		if STREAM.grow(1.5).has_point(p) or p.distance_to(LOG_C) < 6.0:
			continue
		if p.x > 26.0 and p.y > -80.0 and p.y < -30.0:
			continue   # Dorf
		tree(p, rng.randf_range(0.8, 1.3), rng.randf() < 0.55)
		n += 1
	# Hogsmeade-Häuser östlich
	for h in [[Vector2(31, -36), 5.0, 7.0, 4.0, 0.1], [Vector2(36, -48), 6.0, 8.0, 5.0, -0.1], [Vector2(31, -58), 5.0, 6.0, 3.6, 0.05],
		[Vector2(38, -66), 6.5, 7.5, 4.6, 0.2], [Vector2(32, -76), 5.0, 6.0, 4.0, -0.15]]:
		house(h[0], h[1], h[2], h[3], h[4])
	# Hügel
	for hl in [[Vector3(55, -6, -60), 30.0], [Vector3(-60, -10, -40), 34.0], [Vector3(60, -8, -140), 40.0], [Vector3(-40, -12, -170), 45.0]]:
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = hl[1]
		sm.height = hl[1] * 0.8
		mi.mesh = sm
		mi.material_override = M.grass
		mi.position = hl[0]
		root.add_child(mi)
	# Schloss auf dem Hügel in der Ferne
	var hill := MeshInstance3D.new()
	var hm := SphereMesh.new()
	hm.radius = 60.0
	hm.height = 40.0
	hill.mesh = hm
	hill.material_override = M.grass
	hill.position = Vector3(25, -6, -220)
	root.add_child(hill)
	prop("Schloss_Fern", Vector3(25, 13, -215), 0.12, { "scale": 0.85 })
	var glow := OmniLight3D.new()
	glow.position = Vector3(25, 20, -192)
	glow.light_color = Color(1.0, 0.7, 0.4)
	glow.light_energy = 3.0
	glow.omni_range = 34.0
	root.add_child(glow)
	# Wald auf den Hügeln
	for hl in [[Vector3(55, -6, -60), 30.0, 12.0], [Vector3(-60, -10, -40), 34.0, 13.6], [Vector3(60, -8, -140), 40.0, 16.0], [Vector3(-40, -12, -170), 45.0, 18.0], [Vector3(25, -6, -220), 60.0, 20.0]]:
		for i in 46:
			var a := rng.randf() * TAU
			var r := sqrt(rng.randf()) * 0.95
			var p: Vector3 = hl[0] + Vector3(cos(a) * r * hl[1], sqrt(1.0 - r * r) * hl[2] - 0.4, sin(a) * r * hl[1])
			if p.y < 0.0 or (hl[1] == 60.0 and (r < 0.62 or p.z > -190.0 and absf(p.x - 26.0) < 9.0)) or (hl[1] == 30.0 and p.x < 40.0):
				continue
			_add_plant(["Tanne_A", "Tanne_B", "Tanne_C"][i % 3], p, rng.randf() * TAU, rng.randf_range(0.6, 0.95))
	# Gras: Hof, Wegränder, Dorfwiese; Schilf und Steine am Seeufer
	var free := func(p: Vector2) -> bool:
		if p.x < 5.3 and p.y > -54.2 or _near_path(p, PATH_W / 2.0 + 0.1) or absf(p.x - 9.0) < 2.3 and p.y < -22.0 and p.y > -52.0:
			return false
		if STREAM.grow(0.1).has_point(p) or absf(p.y - GATE.z) < 0.8 or p.x < -1.8 and p.y < -64.0:
			return false
		for h in houses:
			if (h as Rect2).grow(0.5).has_point(p):
				return false
		return true
	scatter_grass(Rect2(5, -56, 24, 68), 12000, free, 0.25, 0.7)
	scatter_grass(Rect2(0, -112, 34, 56), 14000, free, 0.25, 0.7)
	scatter_grass(Rect2(6, -150, 40, 38), 4000, free, 0.25, 0.7)
	for i in 120:
		var z := rng.randf_range(-124, -65)
		if STREAM.grow(0.5).has_point(Vector2(0, z)):
			continue
		if i % 3 == 0:
			rock(Vector3(-2.0 + rng.randf_range(-0.7, 0.4), -0.1, z), rng.randf_range(0.4, 1.3))
		else:
			_add_plant("Gras", Vector3(-2.2 + rng.randf_range(-0.9, 0.5), 0, z), rng.randf() * TAU, rng.randf_range(1.2, 2.2))
	_plant_all()

func _add_plant(kind: String, p: Vector3, yaw: float, s: float) -> void:
	if not _plant.has(kind):
		_plant[kind] = []
	(_plant[kind] as Array).append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), p))

# ---------------- Karte ----------------
# ---------------- Bach mit Trittsteinen ----------------
func build_stream() -> void:
	var wm: ShaderMaterial = M.water.duplicate()
	wm.set_shader_parameter("flow", Vector2(-1.4, 0.15))
	wm.set_shader_parameter("wellen", 1.3)
	var w := box(Vector3(STREAM.get_center().x, 0.075, STREAM.get_center().y), Vector3(STREAM.size.x, 0.02, STREAM.size.y), wm, false)
	w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Ufersteine
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var stone_m := hd("trim", Color(0.27, 0.27, 0.28))
	M.stone_round = stone_m
	for i in 110:
		var x := rng.randf_range(-2, 34)
		var z: float = STREAM.position.y + (0.0 if i % 2 == 0 else STREAM.size.y) + rng.randf_range(-0.3, 0.3)
		if absf(x - 13.0) < 2.4:
			continue
		var r := rng.randf_range(0.15, 0.35)
		rock(Vector3(x, -0.06, z), r * 2.6)
	# Trittsteine
	for s in STONES:
		prop("Trittstein", Vector3(s.x, 0, s.y), s.y * 5.0, { "mat": { "Fels": stone_m } })
		add_collider(Vector3(s.x, STONE_TOP / 2.0, s.y), Vector3(0.8, STONE_TOP, 0.8))
	sign_board(Vector3(15.6, 1.2, -86.2), 1.3, 0.4, "Vorsicht, nass!", PI, Color(0.2, 0.13, 0.07), 40)

func in_stream(p: Vector3) -> bool:
	return STREAM.has_point(Vector2(p.x, p.z))

# ---------------- Toter Baum ----------------
func _log_dir() -> Vector2:
	var d := (Vector2(16, -72) - Vector2(10, -60)).normalized()
	return Vector2(-d.y, d.x)   # quer zum Weg, nach Osten

func build_dead_tree() -> void:
	var n := _log_dir()
	var base := LOG_C - n * 3.9
	log_a = base
	log_b = base + n * 8.0
	log_pivot = Node3D.new()
	log_pivot.position = Vector3(base.x, 0, base.y)
	root.add_child(log_pivot)
	prop("Baum_Tot", Vector3.ZERO, 0.6, {}, log_pivot)
	add_collider(Vector3(base.x, 2.0, base.y), Vector3(0.8, 4.0, 0.8))

func fall_tree() -> void:
	var n := _log_dir()
	var axis := Vector3(n.y, 0, -n.x).normalized()
	var tw := root.create_tween()
	tw.tween_method(func(a: float): log_pivot.basis = Basis(axis, a), 0.0, PI / 2.0 - 0.06, 1.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	var mid := (log_a + log_b) / 2.0
	add_collider(Vector3(mid.x, 0.45, mid.y), Vector3(0.75, 0.9, 8.0), atan2(n.x, n.y))
	log_fallen = true

func past_log(p: Vector3) -> bool:
	var d := (Vector2(16, -72) - Vector2(10, -60)).normalized()
	return (Vector2(p.x, p.z) - LOG_C).dot(d) > 0.8

# Bodenhöhe für Figuren ohne Physik (Zwillinge hüpfen über Stamm und Steine)
func ground_at(x: float, z: float, _y: float) -> float:
	var p := Vector2(x, z)
	if log_fallen:
		var ab := log_b - log_a
		var k := clampf((p - log_a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		if p.distance_to(log_a + ab * k) < 0.9:
			return 0.9
	for s in STONES:
		if p.distance_to(s) < 0.55:
			return STONE_TOP
	return 0.0

func map_info() -> Dictionary:
	var shapes: Array = []
	shapes.append({ "t": "stream", "r": STREAM })
	shapes.append({ "t": "stones", "pts": STONES })
	shapes.append({ "t": "line", "pts": [log_a, log_b], "w": 5.0, "cond": func(): return log_fallen })
	shapes.append({ "t": "water", "r": Rect2(-58, -125, 56, 60), "label": "Der See" })
	shapes.append({ "t": "rect", "r": Rect2(-2.6, -54, 7.6, 64), "fill": 0.0, "w": 1.5 })   # Bahnsteig
	shapes.append({ "t": "rails", "x": -4.2, "z0": 14.0, "z1": -74.0 })
	shapes.append({ "t": "rect", "r": Rect2(-5.6, -67.5, 2.8, 75.5), "fill": 0.55, "w": 1.5 })   # Zug
	for h in houses:
		shapes.append({ "t": "rect", "r": h, "fill": 1.0, "w": 2.0 })
	for c in coaches:
		shapes.append({ "t": "rect", "r": Rect2(c.position.x - 0.8, c.position.z - 1.2, 1.6, 2.4), "fill": 0.5, "w": 1.0, "dyn": c })
	shapes.append({ "t": "path", "pts": [Vector2(9, -26)] + PATH, "w": PATH_W })
	shapes.append({ "t": "fence", "pts": [Vector2(-2.6, 10), Vector2(14, 10), Vector2(14, -50), Vector2(12.6, -50)] })
	shapes.append({ "t": "fence", "pts": [Vector2(7.4, -50), Vector2(-2.6, -54)] })
	for side in [-1.0, 1.0]:
		shapes.append({ "t": "fence", "pts": _offset(PATH, side * (PATH_W / 2.0 + 0.6)) })
	shapes.append({ "t": "wall", "pts": [Vector2(-45, GATE.z), Vector2(GATE.x - 3.6, GATE.z)] })
	shapes.append({ "t": "wall", "pts": [Vector2(GATE.x + 3.6, GATE.z), Vector2(70, GATE.z)] })
	shapes.append({ "t": "gate", "p": Vector2(GATE.x, GATE.z) })
	shapes.append({ "t": "trees", "pts": trees })
	shapes.append({ "t": "lamps", "pts": lamps })
	var labels := [
		["Bahnhof Hogsmeade", Vector2(6, 14.5), 26, 0.0], ["Hogwarts-Express", Vector2(-9.5, -28), 20, -PI / 2],
		["Kutschen", Vector2(20, -30), 20, 0.0], ["Dorf Hogsmeade", Vector2(35, -80.5), 26, 0.0], ["Weg zum Schloss", Vector2(4.5, -76), 22, -1.35],
		["Schlosstor", Vector2(33, -108.6), 22, 0.0], ["↑ nach Hogwarts", Vector2(20, -120.5), 20, 0.0], ["Bach", Vector2(26, -91), 20, 0.0],
	]
	for l in labels:
		shapes.append({ "t": "label", "text": l[0], "p": l[1], "size": l[2], "rot": l[3] })
	return { "title": "Hogsmeade & der Weg hinauf", "bounds": Rect2(-30, -124, 74, 142), "shapes": shapes }
