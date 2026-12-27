# Baut den Bahnhof: Muggel-Halle, Absperrung mit Durchgang, Gleis 9¾, Zug und Hindernisse.
# Alles aus Grundformen mit Welt-Texturen (triplanar), Kollision über StaticBody3D.
class_name Station
extends RefCounted

var root: Node3D
var M := {}
var spots := {}
var steam_emitters: Array = []
var barrier_body: StaticBody3D
# Zwischensequenz „Gepäckwagen kippt“: Koffer der Reihe (Mesh + Endlage) und der Wagen
var row_cases: Array = []
var cart_node: Node3D
const CART_AT := Vector3(9.4, 0, 1.4)

# Fotoscan-Oberfläche; „tint“ färbt relativ zur alten gemalten Textur (so bleibt die Farbstimmung der Level gleich)
func tex_mat(name: String, tint := Color.WHITE, _scale := 0.5, rough := 1.0, o := {}) -> Material:
	var t := tint.srgb_to_linear()
	if name == "paint":
		return HdMat.paint(Color(tint.r * 0.89, tint.g * 0.89, tint.b * 0.89), "painted_plaster_wall", 0.8, rough * 0.85, 0.6)
	var old: Vector3 = HdMat.OLD.get(name, HdMat.OLD.slab)
	return HdMat.surf_lin(name, Vector3(old.x * t.r, old.y * t.g, old.z * t.b), o)

# Fotoscan-Oberfläche mit direkter Zielfarbe
func hd(kind: String, col: Color, o := {}) -> Material:
	return HdMat.surf(kind, col, o)

func col_mat(c: Color, rough := 0.7, metal := 0.0, emit := Color.BLACK, emit_e := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	if emit_e > 0.0:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_e
	return m

func box(center: Vector3, size: Vector3, mat: Material, collide := true, parent: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = HdMat.box(size)
	mi.material_override = mat
	mi.position = center
	(parent if parent else root).add_child(mi)
	if collide:
		add_collider(center, size)
	return mi

func add_collider(center: Vector3, size: Vector3, rot_y := 0.0) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.collision_layer = 5
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	sb.add_child(cs)
	sb.position = center
	sb.rotation.y = rot_y
	root.add_child(sb)
	return sb

func cyl(center: Vector3, r: float, h: float, mat: Material, axis := "y", parent: Node3D = null, r2 := -1.0, seg := 24) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r if r2 < 0 else r2
	cm.height = h
	cm.radial_segments = seg
	mi.mesh = cm
	mi.material_override = mat
	mi.position = center
	if axis == "z":
		mi.rotation.x = PI / 2
	elif axis == "x":
		mi.rotation.z = PI / 2
	(parent if parent else root).add_child(mi)
	return mi

func label(text: String, pos: Vector3, size := 64, col := Color(0.95, 0.93, 0.85), rot_y := 0.0, outline := 0) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = load("res://fonts/Caladea-Bold.ttf")
	l.font_size = size
	l.pixel_size = 0.004
	l.modulate = col
	l.outline_size = outline
	l.position = pos
	l.rotation.y = rot_y
	l.shaded = false
	l.double_sided = false
	root.add_child(l)
	return l

func sign_board(pos: Vector3, w: float, h: float, text: String, rot_y: float, bg := Color(0.08, 0.12, 0.25), fs := 90) -> void:
	var fwd := Vector3(sin(rot_y), 0, cos(rot_y))
	var l := label(text, pos + fwd * 0.05, fs, Color(0.97, 0.95, 0.88), rot_y)
	l.outline_size = 0
	# Schrift passt immer aufs Brett
	var br := l.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.font_size).x * l.pixel_size
	if br > w - 0.24:
		l.pixel_size *= (w - 0.24) / br
	var b := box(pos, Vector3(w, h, 0.08), HdMat.paint(bg * 1.5, "painted_plaster_wall", 2.0, 0.55, 0.4), false)
	b.rotation.y = rot_y
	# Messingrahmen
	for q in [-1.0, 1.0]:
		box(Vector3(0, q * h * 0.5, 0), Vector3(w + 0.05, 0.045, 0.12), HdProps.material("Messing"), false, b)
		box(Vector3(q * w * 0.5, 0, 0), Vector3(0.045, h, 0.12), HdProps.material("Messing"), false, b)

# Requisite aus der HD-Bibliothek
func prop(name: String, pos: Vector3, yaw := 0.0, o := {}, parent: Node3D = null) -> MeshInstance3D:
	var mi := HdProps.make(name, pos, yaw, o)
	(parent if parent else root).add_child(mi)
	return mi

# Kiste mit Kollision (Maße wie vorher der Klotz); große Stapel werden aus mehreren Kisten gebaut
func crate(center: Vector3, size: Vector3) -> void:
	add_collider(center, size)
	var n := Vector3i(maxi(1, roundi(size.x / 1.0)), maxi(1, roundi(size.y / 0.95)), maxi(1, roundi(size.z / 1.0)))
	var c := size / Vector3(n)
	for i in n.x:
		for j in n.y:
			for k in n.z:
				if i > 0 and i < n.x - 1 and k > 0 and k < n.z - 1 and j < n.y - 1:
					continue
				var p := center - size / 2.0 + Vector3(c.x * (i + 0.5), c.y * j, c.z * (k + 0.5))
				var h := sin(p.x * 12.9 + p.y * 7.7 + p.z * 4.1)
				var m := prop("Kiste", p, 0.0, { "size": c * Vector3(0.985, 0.995, 0.985) })
				m.rotation.y = (PI if h > 0.0 else 0.0) + h * 0.012

func trunk_prop(center: Vector3, size: Vector3, b := false, parent: Node3D = null) -> Node3D:
	# lange Seite des Koffers = lange Seite des Maßes
	var h := Node3D.new()
	h.position = center
	(parent if parent else root).add_child(h)
	var turn := size.z > size.x
	var s := Vector3(size.z, size.y, size.x) if turn else size
	prop("Truhe_B" if b else "Truhe", Vector3(0, -size.y / 2.0, 0), PI / 2 if turn else 0.0, { "size": s }, h)
	return h

func poster(name: String, pos: Vector3, yaw: float, sc := 1.0) -> void:
	var f := prop("Plakatrahmen", pos, yaw, { "scale": sc })
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.82, 1.2)
	q.mesh = qm
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/bilder/%s.jpg" % name)
	m.roughness = 0.55
	q.material_override = m
	q.position = Vector3(0, 0.6, 0.012)
	f.add_child(q)

func build(parent: Node3D) -> void:
	root = Node3D.new()
	root.name = "Station"
	parent.add_child(root)
	make_mats()
	build_platform()
	build_hall()
	build_train()
	build_obstacles()

func make_mats() -> void:
	M.brick = tex_mat("brick", Color(0.92, 0.9, 0.88), 0.3)
	M.brick_dark = tex_mat("brick", Color(0.66, 0.63, 0.6), 0.3)
	M.slab = tex_mat("slab", Color(0.72, 0.71, 0.69), 0.3)
	M.terrazzo = tex_mat("terrazzo", Color(0.78, 0.76, 0.72), 0.25)
	M.wood = tex_mat("wood", Color(1, 1, 1), 0.6)
	M.wood_roof = hd("wood_dark", Color(0.36, 0.23, 0.14))
	M.stone = hd("trim", Color(0.5, 0.46, 0.4))
	M.gravel = tex_mat("gravel", Color(0.9, 0.88, 0.85), 0.8)
	M.red = tex_mat("paint", Color(0.55, 0.06, 0.07), 0.3)
	M.red.metallic = 0.2
	M.black = tex_mat("paint", Color(0.07, 0.07, 0.08), 0.3)
	M.black.metallic = 0.4
	M.green_iron = tex_mat("paint", Color(0.12, 0.25, 0.18), 0.4)
	M.green_iron.metallic = 0.3
	M.gold = col_mat(Color(0.85, 0.65, 0.25), 0.35, 0.8)
	M.steel = col_mat(Color(0.55, 0.56, 0.58), 0.3, 0.9)
	M.window = col_mat(Color(0.9, 0.75, 0.45), 0.2, 0.0, Color(1.0, 0.75, 0.4), 1.4)
	M.leather = HdMat.paint(Color(0.35, 0.2, 0.12), "brown_leather", 1.6)
	M.tweed = HdMat.paint(Color(0.3, 0.32, 0.22), "poly_wool_herringbone", 2.0)
	M.yellow = col_mat(Color(0.95, 0.78, 0.15), 0.6)
	M.glass = col_mat(Color(0.85, 0.9, 0.95), 0.2, 0.0, Color(0.85, 0.92, 1.0), 1.1)
	M.lamp = col_mat(Color(1, 0.9, 0.7), 0.3, 0.0, Color(1.0, 0.8, 0.5), 3.0)

# ---------------- Bahnsteig ----------------
func build_platform() -> void:
	# Bahnsteig (Oberkante y = 0)
	box(Vector3(4.25, -0.55, -30), Vector3(13.5, 1.1, 80), M.slab)
	# gelbe Sicherheitslinie
	box(Vector3(-2.15, 0.005, -30), Vector3(0.18, 0.01, 80), M.yellow, false)
	# Gleisbett
	box(Vector3(-6.0, -1.15, -30), Vector3(7.0, 0.1, 80), M.gravel)
	for x in [-4.92, -3.48]:
		box(Vector3(x, -1.0, -30), Vector3(0.08, 0.16, 80), M.steel, false)
	for i in 54:
		box(Vector3(-4.2, -1.07, 9.5 - i * 1.5), Vector3(2.4, 0.08, 0.25), M.wood, false)
	# Unsichtbare Kante, damit niemand aufs Gleis fällt
	add_collider(Vector3(-2.6, 0.6, -30), Vector3(0.1, 1.2, 80))
	# Rückwand mit Pfeilern
	box(Vector3(11.3, 3.75, -30), Vector3(0.6, 7.5, 80), M.brick)
	for i in 11:
		box(Vector3(10.85, 3.0, 8 - i * 7.5), Vector3(0.5, 6.0, 0.9), M.brick_dark, false)
		box(Vector3(10.82, 0.35, 8 - i * 7.5), Vector3(0.6, 0.7, 1.05), M.stone, false)
		box(Vector3(10.82, 6.05, 8 - i * 7.5), Vector3(0.62, 0.22, 1.1), M.stone, false)
	box(Vector3(10.96, 0.3, -30), Vector3(0.14, 0.6, 80), M.stone, false)
	box(Vector3(10.93, 7.4, -30), Vector3(0.3, 0.3, 80), M.stone, false)
	for i in 10:
		var pz := 4.25 - i * 7.5
		if i % 2 == 1:
			prop("Bogenfenster", Vector3(10.99, 1.5, pz), -PI / 2, { "scale": 0.92 })
		else:
			for k in 2:
				poster(["plakat_zug", "plakat_bier", "plakat_eule", "plakat_besen"][(i + k * 2 + i / 2) % 4], Vector3(10.98, 1.45, pz - 0.75 + k * 1.5), -PI / 2, 1.15)
	# gegenüberliegende Wand hinter dem Gleis
	box(Vector3(-9.8, 3.0, -30), Vector3(0.6, 9.0, 80), M.brick_dark)
	for i in 13:
		box(Vector3(-9.45, 3.2, 6 - i * 6.0), Vector3(0.35, 8.6, 0.9), M.brick, false)
	box(Vector3(-9.4, 7.35, -30), Vector3(0.5, 0.35, 80), M.stone, false)
	# Stirnwand am Ende
	box(Vector3(1.0, 3.5, -70.3), Vector3(22, 9, 0.6), M.brick_dark)
	# Bahnsteigdach: Säulen, Träger, Holzdecke, Glasband
	for i in 7:
		var z := 6.0 - i * 8.0
		add_collider(Vector3(2.4, 2.9, z), Vector3(0.3, 5.8, 0.3))
		prop("Saeule", Vector3(2.4, 0, z))
		prop("Binder", Vector3(2.35, 5.52, z), 0.0, { "size": Vector3(8.7, 0.45, 0.15) })
		# Laterne an der Säule
		prop("Laterne_Arm", Vector3(2.4, 4.45, z), 0.0, { "scale": 1.25 })
		var ol := OmniLight3D.new()
		ol.position = Vector3(2.4, 4.2, z + 0.75)
		ol.light_color = Color(1.0, 0.78, 0.5)
		ol.light_energy = 1.6
		ol.omni_range = 9.0
		root.add_child(ol)
	box(Vector3(4.05, 6.05, -18), Vector3(3.5, 0.12, 52), M.wood_roof, false)
	box(Vector3(9.55, 6.05, -18), Vector3(3.5, 0.12, 52), M.wood_roof, false)
	for i in 52:
		prop("Oberlicht", Vector3(6.8, 6.05, 7.5 - i))
		prop("Blende", Vector3(2.28, 6.16, 7.5 - i))
	# Schilder
	for z in [-2.0, -26.0]:            # hängen an Stangen von den Bindern, von beiden Seiten lesbar
		for x in [4.1, 5.3]:
			cyl(Vector3(x, 4.95, z), 0.018, 1.0, M.steel, "y", null, -1.0, 8)
		sign_board(Vector3(4.7, 4.2, z), 1.6, 0.6, "Gleis 9¾", 0.0)
		sign_board(Vector3(4.7, 4.2, z), 1.6, 0.6, "Gleis 9¾", PI)
	sign_board(Vector3(10.95, 3.7, -10.75), 2.6, 0.7, "Hogwarts-Express · Abfahrt 11 Uhr", -PI / 2, Color(0.35, 0.05, 0.06), 70)
	kamera_wand(Vector3(6.8, 6.4, -30), Vector3(9.4, 0.8, 80))
	kamera_wand(Vector3(-3.8, 7.6, -30), Vector3(12.0, 0.8, 80))
	# Bänke
	for z in [-2.0, -34.0]:
		bench(Vector3(9.9, 0, z), -PI / 2)

func bench(p: Vector3, rot_y: float) -> void:
	prop("Bank_Gleis", p, rot_y)
	add_collider(p + Vector3(0, 0.4, 0), Vector3(0.5, 0.8, 1.8) if absf(rot_y) > 0.1 else Vector3(1.8, 0.8, 0.5))

# Nur für die Kamera: hält sie unter Dächern und Decken, Figuren merken davon nichts
func kamera_wand(center: Vector3, size: Vector3) -> void:
	add_collider(center, size).collision_layer = 4

# ---------------- Muggel-Halle + Absperrung ----------------
func build_hall() -> void:
	# Absperrung zwischen Halle und Gleis (z 10..11.5) mit magischem Durchgang bei x 3..6
	box(Vector3(-3.25, 3.75, 10.75), Vector3(12.5, 7.5, 1.5), M.brick)
	box(Vector3(8.8, 3.75, 10.75), Vector3(5.6, 7.5, 1.5), M.brick)
	box(Vector3(4.5, 5.35, 10.75), Vector3(3.0, 4.3, 1.5), M.brick)
	# der "Durchgang": sieht aus wie Mauer, hat aber keine Kollision
	# (für einen Squib ist die Wand eine Wand – durch kommt Filch nur mit Percy)
	var magic := box(Vector3(4.5, 1.6, 10.75), Vector3(3.0, 3.2, 1.5), M.brick, false)
	magic.name = "Barrier"
	box(Vector3(0, -1.25, 0.8), Vector3(3.0, 0.7, 0.14), M.stone, false, magic)
	barrier_body = add_collider(Vector3(4.5, 1.6, 10.75), Vector3(3.0, 3.2, 1.5))
	# Boden im Durchgang (vorher fehlte er hier – man fiel ins Nichts)
	box(Vector3(4.5, -0.1, 10.75), Vector3(3.4, 0.2, 1.8), M.terrazzo)
	spots.barrier = Vector3(4.5, 0, 12.4)
	spots.barrier_through = Vector3(4.5, 0, 8.6)
	label("9", Vector3(1.6, 4.2, 11.52), 160, Color(0.97, 0.95, 0.88), 0.0, 12)
	label("10", Vector3(7.4, 4.2, 11.52), 160, Color(0.97, 0.95, 0.88), 0.0, 12)
	sign_board(Vector3(4.5, 6.2, 11.55), 3.2, 0.7, "Gleis 9  |  Gleis 10", 0.0)
	# Hallenboden, Wände, Dach
	box(Vector3(1.0, -0.1, 22), Vector3(21.5, 0.2, 21), M.terrazzo)
	box(Vector3(-9.8, 4.5, 22), Vector3(0.6, 9, 21), M.brick)
	box(Vector3(11.5, 4.5, 22), Vector3(0.6, 9, 21), M.brick)
	box(Vector3(1.0, 4.5, 32.6), Vector3(21.5, 9, 0.6), M.brick)
	prop("Hallendach", Vector3(0.85, 9.0, 22))
	# Sockel, Gesims, Pfeiler, Fenster
	for x in [-9.45, 11.15]:
		var sg := 1.0 if x < 0.0 else -1.0
		box(Vector3(x, 0.35, 22), Vector3(0.16, 0.7, 21), M.stone, false)
		box(Vector3(x, 8.7, 22), Vector3(0.4, 0.3, 21), M.stone, false)
		for i in 5:
			box(Vector3(x + sg * 0.05, 3.7, 11.85 + i * 5.1), Vector3(0.4, 7.4, 0.8), M.brick_dark, false)
			box(Vector3(x + sg * 0.05, 0.4, 11.85 + i * 5.1), Vector3(0.52, 0.8, 0.95), M.stone, false)
		for z in [14.4, 29.7]:
			prop("Bogenfenster", Vector3(x - sg * 0.05, 3.2, z), PI / 2 * sg)
	box(Vector3(0.85, 0.35, 32.25), Vector3(20.6, 0.7, 0.16), M.stone, false)
	box(Vector3(0.85, 8.7, 32.2), Vector3(20.6, 0.3, 0.4), M.stone, false)
	for x in [-5.6, 7.6]:
		prop("Bogenfenster", Vector3(x, 3.0, 32.3), PI, { "scale": 1.1 })
	box(Vector3(-3.25, 0.35, 11.55), Vector3(12.4, 0.7, 0.14), M.stone, false)
	box(Vector3(8.65, 0.35, 11.55), Vector3(5.1, 0.7, 0.14), M.stone, false)
	box(Vector3(0.85, 7.35, 11.6), Vector3(20.6, 0.3, 0.3), M.stone, false)
	poster("plakat_zug", Vector3(-4.0, 1.5, 11.52), 0.0, 1.3)
	poster("plakat_eule", Vector3(-6.0, 1.5, 11.52), 0.0, 1.3)
	poster("plakat_besen", Vector3(10.0, 1.5, 11.52), 0.0, 1.2)
	# Hallenlampen
	for x in [-4.0, 6.0]:
		for z in [16.0, 26.0]:
			prop("Haengelampe", Vector3(x, 9.0, z))
			var ol := OmniLight3D.new()
			ol.position = Vector3(x, 5.8, z)
			ol.light_color = Color(1.0, 0.82, 0.55)
			ol.light_energy = 2.2
			ol.omni_range = 12.0
			ol.shadow_enabled = false
			root.add_child(ol)
	prop("Uhr", Vector3(1.0, 6.6, 32.3), PI)
	sign_board(Vector3(-9.45, 4.0, 24.6), 3.9, 0.9, "King's Cross · Gleise 9 – 11", PI / 2)
	sign_board(Vector3(11.15, 4.0, 19.5), 3.9, 0.9, "Fahrkarten  →", -PI / 2)
	kamera_wand(Vector3(1.0, 9.2, 22), Vector3(21.5, 0.8, 22))
	# Bänke + Gepäckwagen
	bench(Vector3(-7.5, 0, 20), PI / 2)
	bench(Vector3(-7.5, 0, 26), PI / 2)
	trolley(Vector3(8.0, 0, 15.0), 0.4)
	spots.muggle_start = Vector3(4.5, 0, 28.5)

func trolley(p: Vector3, rot_y: float) -> void:
	var g := Node3D.new()
	g.position = p
	g.rotation.y = rot_y
	root.add_child(g)
	prop("Trolley", Vector3.ZERO, 0.0, {}, g)
	trunk_prop(Vector3(0, 0.56, 0.0), Vector3(0.6, 0.48, 0.95), false, g)
	prop("Koffer_B", Vector3(0.03, 0.8, 0.1), PI / 2 + 0.1, {}, g)
	add_collider(p + Vector3(0, 0.6, 0), Vector3(0.9, 1.2, 1.2), rot_y)

# ---------------- Zug ----------------
func build_train() -> void:
	var tx := -4.2
	carriage(tx, 8.0, -1.0, true)
	carriage(tx, -2.0, -14.5, false)   # Gepäckwagen
	carriage(tx, -15.5, -32.5, true)
	carriage(tx, -33.5, -50.5, true)
	locomotive(tx, -51.5)
	add_collider(Vector3(tx, 1.6, -30), Vector3(2.9, 4.5, 80))
	spots.van_door = Vector3(-2.0, 0, -8.0)
	spots.board_door = Vector3(-2.0, 0, -16.4)      # hier ist wirklich eine Tür

func carriage(tx: float, z0: float, z1: float, passenger: bool) -> void:
	var L := z0 - z1
	var zc := (z0 + z1) / 2.0
	var nm := "Wagen" if passenger else "Wagen_Kurz"
	var w := prop(nm, Vector3(tx, 0, zc))
	w.scale.z = L / (17.0 if passenger else 12.5)
	if passenger:
		label("HOGWARTS-EXPRESS", Vector3(tx + 1.47, 2.68, zc), 40, Color(0.9, 0.72, 0.35), PI / 2)
	else:
		label("GEPÄCK", Vector3(tx + 1.47, 2.1, zc + 3.0), 110, Color(0.9, 0.72, 0.35), PI / 2)

func locomotive(tx: float, z0: float) -> void:
	prop("Lok", Vector3(tx, 0, z0))
	label("HOGWARTS CASTLE", Vector3(tx + 1.47, 1.45, z0 - 6.3), 30, Color(0.92, 0.75, 0.38), PI / 2)
	label("5972", Vector3(tx, 2.62, z0 - 16.135), 26, Color(0.92, 0.75, 0.38), PI)
	label("Hogwarts-Express", Vector3(tx, 3.13, z0 - 16.16), 36, Color(0.95, 0.85, 0.55), PI)
	# Dampf aus dem Schornstein und zischend an den Zylindern
	steam_emitters.append(make_steam(Vector3(tx, 4.2, z0 - 15.2), 0.9, 4.0, 60))
	steam_emitters.append(make_steam(Vector3(tx + 1.4, 0.2, z0 - 14.0), 1.6, 1.2, 40))
	steam_emitters.append(make_steam(Vector3(tx + 1.4, 0.0, z0 - 3.0), 1.2, 0.8, 24))

# weiche, unregelmäßige Dampfwolke
static var _puff: Texture2D
static func puff_tex() -> Texture2D:
	if _puff:
		return _puff
	var n := FastNoiseLite.new()
	n.seed = 7
	n.frequency = 0.022
	n.fractal_octaves = 5
	var img := Image.create(128, 128, true, Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var d := Vector2(x - 63.5, y - 63.5).length() / 63.5
			var v := n.get_noise_2d(x, y) * 0.5 + 0.5
			var a := smoothstep(1.0, 0.1, d + (v - 0.5) * 0.9) * smoothstep(1.0, 0.75, d)
			var l := 0.72 + 0.28 * clampf(v * 1.3 + (63.5 - y) / 200.0, 0.0, 1.0)
			img.set_pixel(x, y, Color(l, l, l, a * 0.8))
	img.generate_mipmaps()
	_puff = ImageTexture.create_from_image(img)
	return _puff

func make_steam(pos: Vector3, spread: float, rise: float, amount: int) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.position = pos
	p.amount = amount
	p.lifetime = 4.0
	p.visibility_aabb = AABB(Vector3(-8, -2, -8), Vector3(16, 14, 16))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = spread * 0.3
	pm.direction = Vector3(0.3, 1, 0)
	pm.spread = 25.0
	pm.initial_velocity_min = rise * 0.4
	pm.initial_velocity_max = rise * 0.8
	pm.gravity = Vector3(0.4, 0.15, 0)
	pm.damping_min = 0.4
	pm.damping_max = 0.8
	var sc := Curve.new()
	sc.add_point(Vector2(0, 0.4))
	sc.add_point(Vector2(1, 2.6))
	var sct := CurveTexture.new()
	sct.curve = sc
	pm.scale_curve = sct
	pm.scale_min = spread * 0.8
	pm.scale_max = spread * 1.3
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 0.12, 1.0])
	gr.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.5), Color(1, 1, 1, 0.0)])
	var gt := GradientTexture1D.new()
	gt.gradient = gr
	pm.color_ramp = gt
	pm.angle_min = 0
	pm.angle_max = 360
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(0.92, 0.93, 0.95)
	m.albedo_texture = puff_tex()
	m.proximity_fade_enabled = true
	m.proximity_fade_distance = 0.6
	q.material = m
	p.draw_pass_1 = q
	root.add_child(p)
	return p

# ---------------- Tutorial-Hindernisse ----------------
func build_obstacles() -> void:
	# umgekippte Kofferreihe quer über den ganzen Bahnsteig (drüberspringen – Sprung-Tutorial)
	var x := -2.2
	var i := 0
	while x < 11.0:
		var w := 0.8 + fmod(i * 0.37, 0.5)
		var h := 0.45 + fmod(i * 0.23, 0.15)
		var c := trunk_prop(Vector3(x + w / 2, h / 2, 3.0), Vector3(w - 0.05, h, 0.55), i % 2 == 1)
		c.rotation.y = sin(i * 2.3) * 0.12   # nicht ganz ordentlich – sie sind ja umgefallen
		row_cases.append([c, c.transform, h])
		x += w
		i += 1
	add_collider(Vector3((x - 2.2) / 2.0, 0.26, 3.0), Vector3(x + 2.2, 0.52, 0.6))
	# der Gepäckwagen, von dem alles heruntergefallen ist (Drehpunkt an der Kante, liegt in Endlage auf der Seite)
	cart_node = Node3D.new()
	cart_node.position = CART_AT + Vector3(-0.5, 0, 0)
	root.add_child(cart_node)
	prop("Karren", Vector3(0.5, 0, 0), 0.0, {}, cart_node)
	cart_node.rotation.z = 1.35
	add_collider(CART_AT + Vector3(-0.6, 0.5, 0), Vector3(2.2, 1.0, 1.9))
	spots.row = Vector3(4.0, 0, 4.4)
	# Kistenstapel (nur Deko)
	crate(Vector3(7.5, 0.45, -5.0), Vector3(1.6, 0.9, 1.4))
	crate(Vector3(7.5, 1.3, -5.0), Vector3(1.4, 0.8, 1.2))
	# Gepäckberg hinten am Bahnsteig (Kletter-Tutorial): oben liegt Filchs Truhe, die Karre ist umgekippt
	var pile := Vector3(8.6, 0, -25.5)
	trunk_prop(pile + Vector3(-0.55, 0.35, 0.0), Vector3(1.05, 0.7, 1.75))
	trunk_prop(pile + Vector3(0.55, 0.35, 0.05), Vector3(1.05, 0.7, 1.7), true)
	trunk_prop(pile + Vector3(-0.3, 1.05, -0.05), Vector3(1.5, 0.7, 1.6), true)
	trunk_prop(pile + Vector3(0.75, 1.05, 0.0), Vector3(0.6, 0.7, 1.6))
	add_collider(pile + Vector3(0, 0.7, 0), Vector3(2.2, 1.4, 1.8))
	spots.trunk = pile + Vector3(0.1, 1.4, -0.2)
	spots.pile_front = pile + Vector3(0, 0, 1.6)
	# umgekippte Gepäckkarre daneben
	var cart := Vector3(6.6, 0, -25.2)
	var ct := prop("Karren", cart + Vector3(0.42, 0.42, 0))
	ct.rotation.z = 1.22
	add_collider(cart + Vector3(0, 0.4, 0), Vector3(0.5, 0.8, 1.6))
	# Nische aus Kisten: nur die Katze passt durch die Lücke
	crate(Vector3(8.2, 1.3, -14.5), Vector3(1.6, 2.6, 0.6))
	crate(Vector3(10.2, 1.3, -14.5), Vector3(1.4, 2.6, 0.6))
	crate(Vector3(7.7, 1.3, -17.5), Vector3(0.6, 2.6, 5.4))
	crate(Vector3(9.5, 1.3, -20.3), Vector3(3.6, 2.6, 0.6))
	spots.nook_gap = Vector3(9.25, 0, -13.9)
	# Anschleichen: Kofferstapel als Deckung vor dem Schüler mit der Stinkbombe
	for c in [[Vector3(3.4, 0, -32.5), Vector3(1.5, 1.25, 0.8)], [Vector3(6.9, 0, -35.5), Vector3(1.7, 1.35, 0.9)], [Vector3(3.9, 0, -38.6), Vector3(1.3, 1.2, 0.8)], [Vector3(8.6, 0, -39.5), Vector3(1.2, 1.1, 0.8)]]:
		var p: Vector3 = c[0]
		var sz: Vector3 = c[1]
		add_collider(p + Vector3(0, sz.y * 0.5, 0), sz)
		trunk_prop(p + Vector3(0, sz.y * 0.3, 0), Vector3(sz.x, sz.y * 0.6, sz.z))
		trunk_prop(p + Vector3(0.05, sz.y * 0.8, 0.02), Vector3(sz.x * 0.8, sz.y * 0.4, sz.z * 0.85), true)
	spots.sneak_start = Vector3(5.0, 0, -28.5)
	spots.bomber = Vector3(5.2, 0, -43.0)
	spots.keys = Vector3(9.6, 0.05, -18.0)
