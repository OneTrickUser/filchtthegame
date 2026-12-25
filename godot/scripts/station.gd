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
	var b := box(pos, Vector3(w, h, 0.08), col_mat(bg, 0.5), false)
	b.rotation.y = rot_y
	var fwd := Vector3(sin(rot_y), 0, cos(rot_y))
	label(text, pos + fwd * 0.05, fs, Color(0.97, 0.95, 0.88), rot_y)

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
	# gegenüberliegende Wand hinter dem Gleis
	box(Vector3(-9.8, 3.0, -30), Vector3(0.6, 9.0, 80), M.brick_dark)
	# Stirnwand am Ende
	box(Vector3(1.0, 3.5, -70.3), Vector3(22, 9, 0.6), M.brick_dark)
	# Bahnsteigdach: Säulen, Träger, Holzdecke, Glasband
	for i in 7:
		var z := 6.0 - i * 8.0
		cyl(Vector3(2.4, 2.9, z), 0.12, 5.8, M.green_iron)
		cyl(Vector3(2.4, 0.15, z), 0.22, 0.3, M.green_iron)
		add_collider(Vector3(2.4, 2.9, z), Vector3(0.3, 5.8, 0.3))
		box(Vector3(6.8, 5.75, z), Vector3(8.8, 0.25, 0.2), M.green_iron, false)
		# Laterne an der Säule
		var lamp := cyl(Vector3(2.4, 4.6, z + 0.25), 0.12, 0.3, M.lamp, "y", null, 0.08, 8)
		var ol := OmniLight3D.new()
		ol.position = Vector3(2.4, 4.4, z + 0.6)
		ol.light_color = Color(1.0, 0.78, 0.5)
		ol.light_energy = 1.6
		ol.omni_range = 9.0
		root.add_child(ol)
	box(Vector3(6.8, 6.0, -18), Vector3(9.0, 0.15, 52), M.wood, false)
	box(Vector3(6.8, 5.9, -18), Vector3(2.0, 0.04, 50), M.glass, false)
	# Schilder
	sign_board(Vector3(2.4, 3.4, 2.0), 1.6, 0.6, "Gleis 9¾", PI / 2)
	sign_board(Vector3(2.4, 3.4, -26.0), 1.6, 0.6, "Gleis 9¾", PI / 2)
	sign_board(Vector3(10.95, 3.6, -10.0), 2.6, 0.7, "Hogwarts-Express · Abfahrt 11 Uhr", -PI / 2, Color(0.35, 0.05, 0.06), 70)
	# Bänke
	for z in [-2.0, -34.0]:
		bench(Vector3(9.9, 0, z), -PI / 2)

func bench(p: Vector3, rot_y: float) -> void:
	var g := Node3D.new()
	g.position = p
	g.rotation.y = rot_y
	root.add_child(g)
	box(Vector3(0, 0.45, 0), Vector3(1.8, 0.08, 0.45), M.wood, false, g)
	box(Vector3(0, 0.75, -0.2), Vector3(1.8, 0.5, 0.06), M.wood, false, g)
	for x in [-0.8, 0.8]:
		box(Vector3(x, 0.22, 0), Vector3(0.06, 0.45, 0.4), M.black, false, g)
	add_collider(p + Vector3(0, 0.4, 0), Vector3(0.5, 0.8, 1.8) if absf(rot_y) > 0.1 else Vector3(1.8, 0.8, 0.5))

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
	box(Vector3(1.0, 9.1, 22), Vector3(21.5, 0.2, 21), M.wood, false)
	# Oberlichter
	for i in 3:
		box(Vector3(1.0, 8.98, 15 + i * 6.5), Vector3(14, 0.06, 2.5), M.glass, false)
	# Hallenlampen
	for x in [-4.0, 6.0]:
		for z in [16.0, 26.0]:
			cyl(Vector3(x, 7.2, z), 0.05, 1.8, M.black, "y", null, -1.0, 6)
			cyl(Vector3(x, 6.2, z), 0.45, 0.3, M.lamp, "y", null, 0.15, 16)
			var ol := OmniLight3D.new()
			ol.position = Vector3(x, 5.8, z)
			ol.light_color = Color(1.0, 0.82, 0.55)
			ol.light_energy = 2.2
			ol.omni_range = 12.0
			ol.shadow_enabled = false
			root.add_child(ol)
	# Uhr
	var clock := cyl(Vector3(1.0, 6.8, 32.25), 0.9, 0.12, col_mat(Color(0.95, 0.93, 0.85), 0.4), "z")
	cyl(Vector3(1.0, 6.8, 32.18), 1.0, 0.1, M.gold, "z")
	box(Vector3(1.0, 7.05, 32.15), Vector3(0.05, 0.55, 0.02), M.black, false)
	var hand := box(Vector3(1.2, 6.8, 32.13), Vector3(0.45, 0.05, 0.02), M.black, false)
	hand.rotation.z = 0.3
	sign_board(Vector3(-9.45, 4.0, 22), 4.0, 0.9, "King's Cross · Gleise 9 – 11", PI / 2)
	sign_board(Vector3(11.15, 4.0, 22), 4.0, 0.9, "Fahrkarten  →", -PI / 2)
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
	box(Vector3(0, 0.35, 0), Vector3(0.7, 0.06, 1.1), M.steel, false, g)
	box(Vector3(0, 0.9, -0.55), Vector3(0.7, 1.1, 0.04), M.steel, false, g)
	for x in [-0.3, 0.3]:
		for z in [-0.45, 0.45]:
			cyl(Vector3(x, 0.12, z), 0.12, 0.05, M.black, "x", g)
	box(Vector3(0, 0.6, 0.05), Vector3(0.62, 0.45, 0.9), M.leather, false, g)
	box(Vector3(0, 0.98, 0.1), Vector3(0.5, 0.3, 0.7), M.tweed, false, g)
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
	spots.board_door = Vector3(-2.0, 0, -24.0)

func carriage(tx: float, z0: float, z1: float, passenger: bool) -> void:
	var L := z0 - z1
	var zc := (z0 + z1) / 2.0
	var g := Node3D.new()
	g.position = Vector3(tx, 0, zc)
	root.add_child(g)
	box(Vector3(0, 1.55, 0), Vector3(2.9, 2.9, L), M.red, false, g)
	box(Vector3(0, 0.12, 0), Vector3(2.7, 0.18, L - 0.3), M.black, false, g)
	# Dach: gewölbt
	var roof := cyl(Vector3(0, 3.0, 0), 1.55, L, M.black, "z", g, -1.0, 32)
	roof.scale = Vector3(1, 1, 0.35)
	roof.rotation = Vector3(PI / 2, 0, 0)
	roof.scale = Vector3(1.0, 1.0, 0.33)
	# Zierlinien
	for y in [0.45, 2.75]:
		box(Vector3(1.46, y, 0), Vector3(0.02, 0.05, L - 0.2), M.gold, false, g)
	# Fenster (Bahnsteigseite x+) und Türen
	if passenger:
		var n := int(L / 2.2)
		for i in n:
			var z := -L / 2 + 1.1 + i * (L - 2.2) / maxf(1, n - 1)
			box(Vector3(1.457, 1.95, z), Vector3(0.02, 0.97, 1.42), M.black, false, g)
			box(Vector3(1.466, 1.95, z), Vector3(0.02, 0.85, 1.3), M.window, false, g)
	else:
		label("GEPÄCK", Vector3(tx + 1.47, 2.3, zc + 3.0), 110, Color(0.95, 0.8, 0.4), PI / 2)
	for dz in ([-L / 2 + 0.9, L / 2 - 0.9] if passenger else [-8.0 - zc]):
		box(Vector3(1.47, 1.45, dz), Vector3(0.03, 2.2, 0.9), M.red, false, g)
		box(Vector3(1.5, 1.4, dz + 0.3), Vector3(0.04, 0.05, 0.12), M.gold, false, g)
	# Drehgestelle mit Rädern
	for bz in [-L / 2 + 2.0, L / 2 - 2.0]:
		box(Vector3(0, -0.35, bz), Vector3(2.2, 0.35, 2.4), M.black, false, g)
		for wz in [-0.8, 0.8]:
			for wx in [-0.72, 0.72]:
				cyl(Vector3(wx, -0.55, bz + wz), 0.45, 0.12, M.black, "x", g)
	# Puffer
	for zz in [-L / 2 - 0.15, L / 2 + 0.15]:
		for xx in [-0.9, 0.9]:
			cyl(Vector3(xx, 0.35, zz), 0.15, 0.3, M.steel, "z", g)

func locomotive(tx: float, z0: float) -> void:
	var g := Node3D.new()
	g.position = Vector3(tx, 0, z0)
	root.add_child(g)
	# Tender
	box(Vector3(0, 1.4, -2.5), Vector3(2.8, 2.6, 4.6), M.red, false, g)
	box(Vector3(0, 2.75, -2.5), Vector3(2.6, 0.3, 4.2), col_mat(Color(0.05, 0.05, 0.05), 0.9), false, g)
	# Führerhaus
	box(Vector3(0, 2.1, -6.3), Vector3(2.9, 3.0, 2.8), M.red, false, g)
	box(Vector3(0, 3.65, -6.3), Vector3(3.1, 0.15, 3.0), M.black, false, g)
	box(Vector3(1.46, 2.6, -6.3), Vector3(0.03, 0.8, 0.9), M.window, false, g)
	# Kessel
	cyl(Vector3(0, 2.0, -11.3), 1.05, 7.2, M.red, "z", g, -1.0, 32)
	for bz in [-8.5, -11.0, -13.5]:
		cyl(Vector3(0, 2.0, bz), 1.08, 0.08, M.gold, "z", g, -1.0, 32)
	cyl(Vector3(0, 2.0, -15.4), 1.1, 1.1, M.black, "z", g, -1.0, 32)
	cyl(Vector3(0, 2.0, -16.0), 0.85, 0.08, M.black, "z", g, -1.0, 32)
	# Schornstein, Dom, Pfeife
	cyl(Vector3(0, 3.55, -15.2), 0.32, 1.1, M.black, "y", g, 0.26, 16)
	cyl(Vector3(0, 3.25, -12.2), 0.42, 0.6, M.gold, "y", g, 0.5, 16)
	cyl(Vector3(0, 3.2, -9.0), 0.3, 0.4, M.red, "y", g, 0.36, 16)
	# Räder mit Stangen
	for wz in [-9.0, -11.2, -13.4]:
		for wx in [-1.0, 1.0]:
			cyl(Vector3(wx, 0.0, wz), 0.95, 0.14, M.red, "x", g, -1.0, 32)
			cyl(Vector3(wx * 1.06, 0.0, wz), 0.6, 0.06, M.black, "x", g, -1.0, 24)
	for wx in [-1.12, 1.12]:
		box(Vector3(wx, 0.0, -11.2), Vector3(0.06, 0.12, 4.6), M.steel, false, g)
	# Pufferbohle + Laternen
	box(Vector3(0, 0.6, -16.2), Vector3(2.9, 0.5, 0.3), M.red, false, g)
	for xx in [-0.9, 0.9]:
		cyl(Vector3(xx, 0.6, -16.5), 0.15, 0.4, M.steel, "z", g)
		cyl(Vector3(xx, 1.4, -16.25), 0.12, 0.18, M.lamp, "z", g)
	box(Vector3(0, 0.1, -12.0), Vector3(2.0, 0.6, 9.0), M.black, false, g)
	var plate := label("HOGWARTS-EXPRESS", Vector3(tx + 1.49, 2.0, z0 - 6.3), 52, Color(0.95, 0.8, 0.4), PI / 2)
	plate.position.y = 1.2
	# Dampf aus dem Schornstein und zischend an den Zylindern
	steam_emitters.append(make_steam(Vector3(tx, 4.2, z0 - 15.2), 0.9, 4.0, 60))
	steam_emitters.append(make_steam(Vector3(tx + 1.4, 0.2, z0 - 14.0), 1.6, 1.2, 40))
	steam_emitters.append(make_steam(Vector3(tx + 1.4, 0.0, z0 - 3.0), 1.2, 0.8, 24))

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
	gr.set_color(0, Color(1, 1, 1, 0.55))
	gr.set_color(1, Color(1, 1, 1, 0.0))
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
	var rg := Gradient.new()
	rg.set_color(0, Color(1, 1, 1, 1))
	rg.set_color(1, Color(1, 1, 1, 0))
	var rt := GradientTexture2D.new()
	rt.gradient = rg
	rt.fill = GradientTexture2D.FILL_RADIAL
	rt.fill_from = Vector2(0.5, 0.5)
	rt.fill_to = Vector2(0.5, 0.0)
	rt.width = 64
	rt.height = 64
	m.albedo_texture = rt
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
		var m: Material = M.leather if i % 2 == 0 else M.tweed
		var c := box(Vector3(x + w / 2, h / 2, 3.0), Vector3(w - 0.05, h, 0.55), m, false)
		c.rotation.y = sin(i * 2.3) * 0.12   # nicht ganz ordentlich – sie sind ja umgefallen
		row_cases.append([c, c.transform, h])
		x += w
		i += 1
	add_collider(Vector3((x - 2.2) / 2.0, 0.26, 3.0), Vector3(x + 2.2, 0.52, 0.6))
	# der Gepäckwagen, von dem alles heruntergefallen ist (Drehpunkt an der Kante, liegt in Endlage auf der Seite)
	cart_node = Node3D.new()
	cart_node.position = CART_AT + Vector3(-0.5, 0, 0)
	root.add_child(cart_node)
	box(Vector3(0.5, 0.38, 0), Vector3(1.0, 0.08, 1.8), M.wood, false, cart_node)
	box(Vector3(0.5, 0.75, -0.88), Vector3(1.0, 0.7, 0.05), M.wood, false, cart_node)
	box(Vector3(0.5, 1.2, -0.88), Vector3(1.0, 0.05, 0.05), M.black, false, cart_node)
	for wz in [-0.65, 0.65]:
		for wx in [0.15, 0.85]:
			cyl(Vector3(wx, 0.17, wz), 0.16, 0.06, M.black, "x", cart_node)
	cart_node.rotation.z = 1.35
	add_collider(CART_AT + Vector3(-0.6, 0.5, 0), Vector3(2.2, 1.0, 1.9))
	spots.row = Vector3(4.0, 0, 4.4)
	# Kistenstapel (nur Deko)
	box(Vector3(7.5, 0.45, -5.0), Vector3(1.6, 0.9, 1.4), M.wood)
	box(Vector3(7.5, 1.3, -5.0), Vector3(1.4, 0.8, 1.2), M.wood)
	# Gepäckberg hinten am Bahnsteig (Kletter-Tutorial): oben liegt Filchs Truhe, die Karre ist umgekippt
	var pile := Vector3(8.6, 0, -25.5)
	box(pile + Vector3(-0.55, 0.35, 0.0), Vector3(1.05, 0.7, 1.75), M.leather, false)
	box(pile + Vector3(0.55, 0.35, 0.05), Vector3(1.05, 0.7, 1.7), M.tweed, false)
	box(pile + Vector3(-0.3, 1.05, -0.05), Vector3(1.5, 0.7, 1.6), M.tweed, false)
	box(pile + Vector3(0.75, 1.05, 0.0), Vector3(0.6, 0.7, 1.6), M.leather, false)
	for sx in [-0.55, 0.55]:
		box(pile + Vector3(sx, 0.35, 0.89), Vector3(0.3, 0.05, 0.02), M.gold, false)
	add_collider(pile + Vector3(0, 0.7, 0), Vector3(2.2, 1.4, 1.8))
	spots.trunk = pile + Vector3(0.1, 1.4, -0.2)
	spots.pile_front = pile + Vector3(0, 0, 1.6)
	# umgekippte Gepäckkarre daneben
	var cart := Vector3(6.6, 0, -25.2)
	var ct := box(cart + Vector3(0, 0.5, 0), Vector3(0.08, 1.0, 1.6), M.wood, false)
	ct.rotation.z = 0.35
	for cz in [-0.6, 0.6]:
		cyl(cart + Vector3(0.4, 0.15, cz), 0.15, 0.06, M.black, "x")
	add_collider(cart + Vector3(0, 0.4, 0), Vector3(0.5, 0.8, 1.6))
	# Nische aus Kisten: nur die Katze passt durch die Lücke
	box(Vector3(8.2, 1.3, -14.5), Vector3(1.6, 2.6, 0.6), M.wood)
	box(Vector3(10.2, 1.3, -14.5), Vector3(1.4, 2.6, 0.6), M.wood)
	box(Vector3(7.7, 1.3, -17.5), Vector3(0.6, 2.6, 5.4), M.wood)
	box(Vector3(9.5, 1.3, -20.3), Vector3(3.6, 2.6, 0.6), M.wood)
	spots.nook_gap = Vector3(9.25, 0, -13.9)
	# Anschleichen: Kofferstapel als Deckung vor dem Schüler mit der Stinkbombe
	for c in [[Vector3(3.4, 0, -32.5), Vector3(1.5, 1.25, 0.8)], [Vector3(6.9, 0, -35.5), Vector3(1.7, 1.35, 0.9)], [Vector3(3.9, 0, -38.6), Vector3(1.3, 1.2, 0.8)], [Vector3(8.6, 0, -39.5), Vector3(1.2, 1.1, 0.8)]]:
		var p: Vector3 = c[0]
		var sz: Vector3 = c[1]
		box(p + Vector3(0, sz.y * 0.3, 0), Vector3(sz.x, sz.y * 0.6, sz.z), M.leather)
		box(p + Vector3(0.05, sz.y * 0.8, 0.02), Vector3(sz.x * 0.8, sz.y * 0.4, sz.z * 0.85), M.tweed)
	spots.sneak_start = Vector3(5.0, 0, -28.5)
	spots.bomber = Vector3(5.2, 0, -43.0)
	spots.keys = Vector3(9.6, 0.05, -18.0)
