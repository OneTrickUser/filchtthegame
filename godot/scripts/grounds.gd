# Die Ländereien vor dem Schloss – frei begehbar (offene Welt). Gebaut weit unter dem Schloss (y = Y),
# erreichbar über eine Tür im Schlosshof. Kollision läuft über die Kollider des Schlosses.
# Platzhalter für später: Verbotener Wald, Quidditch-Feld, Weg nach Hogsmeade, Gewächshäuser.
class_name Grounds
extends Node3D

const Y := -300.0
const HUT := Vector3(-38.0, Y, 30.0)
const HUT_DOOR := Vector3(-34.2, Y, 27.2)
const ENTRY := Vector3(0.0, Y, -38.5)          # vor dem Schlossportal
const FOREST_GATE := Vector3(-64.0, Y, 52.0)
const PITCH_GATE := Vector3(86.0, Y, 10.0)
const ROAD_GATE := Vector3(0.0, Y, 122.0)
const PATCH := Vector3(-27.0, Y, 40.0)          # Hagrids Kürbisbeet
# Wege (x, z) – vom Portal zu den Zielen
const PATHS := [
	[Vector2(0, -38), Vector2(-6, -18), Vector2(-18, 4), Vector2(-30, 22), Vector2(-34, 27)],
	[Vector2(-6, -18), Vector2(10, 10), Vector2(14, 40), Vector2(4, 80), Vector2(0, 122)],
	[Vector2(10, 10), Vector2(40, 12), Vector2(86, 10)],
	[Vector2(14, 40), Vector2(36, 62)],
	[Vector2(-30, 22), Vector2(-50, 44), Vector2(-64, 52)],
]

var g
var castle: Castle
var st: Station
var M := {}
var winter := true
var trees: Array = []
var lamps: Array = []
var placeholders: Array = []
var smoke: GPUParticles3D

func build(game, is_winter := true) -> void:
	g = game
	castle = g.castle
	winter = is_winter
	name = "Grounds"
	st = Station.new()
	st.root = self
	var snow := Color(0.58, 0.6, 0.66)
	M.ground = st.col_mat(snow if winter else Color(0.32, 0.45, 0.22), 0.95)
	M.path = st.col_mat(Color(0.36, 0.34, 0.33) if winter else Color(0.45, 0.38, 0.28), 1.0)
	M.stone = st.tex_mat("brick", Color(0.55, 0.53, 0.52), 0.3)
	M.stone_dark = st.tex_mat("brick", Color(0.36, 0.35, 0.34), 0.3)
	M.roof = st.col_mat(Color(0.16, 0.17, 0.22), 0.8)
	M.wood = st.tex_mat("wood", Color(0.5, 0.36, 0.24), 0.6)
	M.wood_dark = st.tex_mat("wood", Color(0.3, 0.21, 0.14), 0.6)
	M.window = st.col_mat(Color(1.0, 0.8, 0.45), 0.4, 0.0, Color(1.0, 0.72, 0.35), 2.5)
	M.iron = st.col_mat(Color(0.15, 0.15, 0.17), 0.4, 0.8)
	M.pine = st.col_mat(Color(0.12, 0.25, 0.16), 0.9)
	M.pine_snow = st.col_mat(Color(0.4, 0.5, 0.48), 0.9)
	M.bark = st.col_mat(Color(0.3, 0.22, 0.15), 1.0)
	M.water = st.col_mat(Color(0.45, 0.55, 0.62) if winter else Color(0.12, 0.2, 0.28), 0.25 if winter else 0.05, 0.2)
	M.pumpkin = st.col_mat(Color(0.9, 0.45, 0.08), 0.6)
	M.glass = st.col_mat(Color(0.7, 0.85, 0.8, 0.35), 0.1, 0.1)
	M.glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ground()
	_castle_front()
	_paths()
	_hut()
	_forest()
	_lake()
	_pitch()
	_road_gate()
	_greenhouses()
	for p in [Vector2(-3, -28), Vector2(-12, -6), Vector2(-24, 13), Vector2(8, 4), Vector2(13, 30), Vector2(9, 62), Vector2(2, 100), Vector2(-46, 40)]:
		_lamp(p)

# ---------------- Helfer ----------------
func v(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, Y + y, z)

func solid(x0: float, x1: float, z0: float, z1: float, b: float, t: float, mat: Material) -> void:
	castle.add_box_collider({ "minX": x0, "maxX": x1, "minZ": z0, "maxZ": z1, "top": Y + t, "bottom": Y + b }, true, 5)
	if mat:
		st.box(v((x0 + x1) / 2.0, (b + t) / 2.0, (z0 + z1) / 2.0), Vector3(x1 - x0, t - b, z1 - z0), mat, false)

func wall_line(a: Vector2, b: Vector2, h := 3.0) -> void:
	# unsichtbare Begrenzung (z. B. Seeufer, Waldrand)
	castle.add_box_collider({ "minX": minf(a.x, b.x) - 0.3, "maxX": maxf(a.x, b.x) + 0.3, "minZ": minf(a.y, b.y) - 0.3, "maxZ": maxf(a.y, b.y) + 0.3,
		"top": Y + h, "bottom": Y }, true, 5)

func put_sign(text: String, p: Vector3, rot_y: float, size := 40) -> void:
	st.box(p + Vector3(0, -0.9, 0), Vector3(0.12, 1.8, 0.12), M.wood_dark, false)
	var b := st.box(p, Vector3(1.6, 0.6, 0.06), M.wood, false)
	b.rotation.y = rot_y
	var l := st.label(text, p + Vector3(sin(rot_y), 0, cos(rot_y)) * 0.05, size, Color(0.15, 0.1, 0.05), rot_y)
	l.pixel_size = 0.0032

# Platzhalter: Ort ist schon da, Inhalt kommt später
func placeholder(at: Vector3, label: String, msg: String) -> void:
	var o := { "pos": at, "r": 2.0, "label": label, "extra": true }
	o["on_done"] = func():
		g.ui.toast(msg, 3.2)
		placeholder(at, label, msg)
	placeholders.append(g.add_interact(o))

# ---------------- Boden ----------------
func _ground() -> void:
	castle.add_box_collider({ "minX": -78.0, "maxX": 96.0, "minZ": -48.0, "maxZ": 130.0, "top": Y, "bottom": Y - 1.0 }, true, 5)
	var pm := PlaneMesh.new()
	pm.size = Vector2(700, 700)
	var gp := MeshInstance3D.new()
	gp.mesh = pm
	gp.material_override = M.ground
	gp.position = v(10, 0, 40)
	add_child(gp)
	# Begrenzung: Schloss (N), Wald (W), Feldzaun (O), Tor (S)
	wall_line(Vector2(-70, -46), Vector2(92, -46))
	wall_line(Vector2(-68, -46), Vector2(-68, 128))
	wall_line(Vector2(90, -46), Vector2(90, 128))
	wall_line(Vector2(-70, 126), Vector2(92, 126))
	# sanfte Hügel ringsum (nur Kulisse)
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	for i in 18:
		var a := float(i) / 18.0 * TAU
		var p := Vector3(cos(a) * 240.0 + 20.0, -6.0, sin(a) * 240.0 + 60.0)
		var hill := st.cyl(v(p.x, p.y, p.z), 10.0, 26.0 + rng.randf() * 22.0, M.ground, "y", null, 70.0 + rng.randf() * 30.0, 14)
		hill.position.y = Y + 4.0

# ---------------- Schlossfassade ----------------
func _castle_front() -> void:
	var wall: Material = M.stone
	solid(-42, 42, -60, -46, 0, 24, wall)                    # Hauptbau
	solid(-75, -42, -64, -50, 0, 18, wall)                   # Westflügel
	solid(42, 95, -64, -50, 0, 18, wall)                     # Ostflügel
	st.box(v(0, 25.5, -53), Vector3(86, 3, 15), M.roof, false)
	for tx in [-42.0, 42.0, -75.0, 95.0]:
		st.cyl(v(tx, 15.0, -52.0), 6.0, 30.0, wall, "y", null, -1.0, 16)
		st.cyl(v(tx, 34.0, -52.0), 0.0, 9.0, M.roof, "y", null, 7.0, 16)
	st.cyl(v(-18, 28, -72), 7.0, 56.0, wall, "y", null, -1.0, 16)     # großer Turm
	st.cyl(v(-18, 61, -72), 0.0, 12.0, M.roof, "y", null, 8.5, 16)
	st.cyl(v(22, 22, -70), 5.0, 44.0, wall, "y", null, -1.0, 16)
	st.cyl(v(22, 48, -70), 0.0, 9.0, M.roof, "y", null, 6.2, 16)
	# Fensterreihen (leuchten abends)
	for row in 3:
		for i in 14:
			var x := -38.0 + i * 5.85
			if absf(x) < 5.0 and row == 0:
				continue
			st.box(v(x, 6.0 + row * 6.0, -45.95), Vector3(1.4, 2.6, 0.12), M.window, false)
	# Portal mit Stufen
	st.box(v(0, 3.2, -45.9), Vector3(5.2, 6.4, 0.3), st.col_mat(Color(0.05, 0.04, 0.03), 1.0), false)
	for sd in [-1.0, 1.0]:
		var leaf := st.box(v(sd * 1.25, 2.8, -45.7), Vector3(2.4, 5.6, 0.18), M.wood_dark, false)
		leaf.rotation.y = sd * 0.15
	st.box(v(0, 0.08, -44.6), Vector3(12, 0.16, 3.0), M.stone_dark, false)
	st.label("Hogwarts", v(0, 7.4, -45.7), 90, Color(0.9, 0.82, 0.55), 0.0, 8)

# ---------------- Wege ----------------
func _paths() -> void:
	for pts in PATHS:
		for i in pts.size() - 1:
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			var d := b - a
			var seg := st.box(v((a.x + b.x) / 2.0, 0.012 + i * 0.001, (a.y + b.y) / 2.0), Vector3(2.6, 0.02, d.length() + 2.4), M.path, false)
			seg.rotation.y = atan2(d.x, d.y)

func _lamp(p: Vector2) -> void:
	lamps.append(p)
	st.cyl(v(p.x, 1.5, p.y), 0.07, 3.0, M.iron, "y", null, 0.09, 8)
	st.cyl(v(p.x, 3.15, p.y), 0.16, 0.35, M.window, "y", null, 0.1, 6)
	var ol := OmniLight3D.new()
	ol.position = v(p.x, 3.0, p.y)
	ol.light_color = Color(1.0, 0.75, 0.45)
	ol.light_energy = 1.6
	ol.omni_range = 11.0
	add_child(ol)
	castle.add_box_collider({ "minX": p.x - 0.15, "maxX": p.x + 0.15, "minZ": p.y - 0.15, "maxZ": p.y + 0.15, "top": Y + 3.0, "bottom": Y }, true, 5)

# ---------------- Hagrids Hütte ----------------
func _hut() -> void:
	var c := HUT
	st.cyl(c + Vector3(0, 1.7, 0), 3.6, 3.4, M.stone, "y", null, 3.8, 18)
	castle.add_box_collider({ "minX": c.x - 3.4, "maxX": c.x + 3.4, "minZ": c.z - 3.4, "maxZ": c.z + 3.4, "top": Y + 3.4, "bottom": Y }, true, 5)
	st.cyl(c + Vector3(0, 4.9, 0), 0.3, 3.2, M.roof if not winter else M.pine_snow, "y", null, 4.8, 18)
	st.cyl(c + Vector3(2.0, 5.6, -1.2), 0.45, 2.4, M.stone_dark, "y", null, -1.0, 8)       # Schornstein
	# Tür (zum Schloss hin) und Fenster
	var dd := Vector2(HUT_DOOR.x - c.x, HUT_DOOR.z - c.z).normalized()
	var door := st.box(c + Vector3(dd.x * 3.72, 1.2, dd.y * 3.72), Vector3(1.4, 2.4, 0.2), M.wood_dark, false)
	door.rotation.y = atan2(dd.x, dd.y)
	for a in [0.5, 2.4, 3.8]:
		var wp := c + Vector3(cos(a) * 3.72, 1.8, sin(a) * 3.72)
		var w := st.box(wp, Vector3(0.9, 0.8, 0.1), M.window, false)
		w.rotation.y = -a + PI / 2
	var ol := OmniLight3D.new()
	ol.position = HUT_DOOR + Vector3(0.6, 2.6, -0.4)
	ol.light_color = Color(1.0, 0.7, 0.4)
	ol.light_energy = 2.0
	ol.omni_range = 9.0
	add_child(ol)
	# Rauch
	smoke = GPUParticles3D.new()
	smoke.amount = 30
	smoke.lifetime = 4.0
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.2, 1, 0)
	pm.spread = 12.0
	pm.initial_velocity_min = 0.8
	pm.initial_velocity_max = 1.4
	pm.gravity = Vector3(0.3, 0.2, 0)
	pm.scale_min = 0.8
	pm.scale_max = 2.0
	smoke.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.8, 0.8)
	var qm := StandardMaterial3D.new()
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	qm.albedo_color = Color(0.6, 0.6, 0.62, 0.25)
	q.material = qm
	smoke.draw_pass_1 = q
	smoke.position = c + Vector3(2.0, 7.0, -1.2)
	add_child(smoke)
	# Kürbisbeet mit Zaun (im Winter unter Schnee: ein paar Riesenkürbisse übrig)
	for i in 5:
		var pp := PATCH + Vector3((i % 3) * 2.2 - 2.2, 0.0, (i / 3) * 2.4 - 1.2)
		var pk := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.7 + (i % 2) * 0.35
		sm.height = sm.radius * 1.5
		pk.mesh = sm
		pk.material_override = M.pumpkin
		pk.position = pp + Vector3(0, sm.height * 0.45, 0)
		add_child(pk)
	for e in [[Vector2(-31, 36.5), Vector2(-23, 36.5)], [Vector2(-31, 43.5), Vector2(-23, 43.5)], [Vector2(-31, 36.5), Vector2(-31, 43.5)], [Vector2(-23, 36.5), Vector2(-23, 43.5)]]:
		_fence(e[0], e[1])
	put_sign("Hagrid – Wildhüter", HUT_DOOR + Vector3(2.4, 1.4, 1.6), -0.85 + PI, 30)

func _fence(a: Vector2, b: Vector2) -> void:
	var d := b - a
	var L := d.length()
	var mid := (a + b) / 2.0
	var n := maxi(1, int(L / 2.0))
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		st.box(v(p.x, 0.5, p.y), Vector3(0.12, 1.0, 0.12), M.wood_dark, false)
	for y in [0.4, 0.8]:
		var r := st.box(v(mid.x, y, mid.y), Vector3(0.05, 0.08, L), M.wood_dark, false)
		r.rotation.y = atan2(d.x, d.y)
	castle.add_box_collider({ "minX": minf(a.x, b.x) - 0.15, "maxX": maxf(a.x, b.x) + 0.15, "minZ": minf(a.y, b.y) - 0.15, "maxZ": maxf(a.y, b.y) + 0.15,
		"top": Y + 1.0, "bottom": Y }, true, 5)

# ---------------- Verbotener Wald (noch gesperrt) ----------------
func _forest() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cone := CylinderMesh.new()
	cone.top_radius = 0.05
	cone.bottom_radius = 2.2
	cone.height = 7.0
	cone.radial_segments = 7
	mm.mesh = cone
	var pts: Array = []
	for i in 420:
		var x := rng.randf_range(-150.0, -69.0)
		var z := rng.randf_range(-40.0, 200.0)
		if i > 300:
			x = rng.randf_range(-150.0, 120.0)
			z = rng.randf_range(132.0, 220.0)
			if absf(x) < 6.0:
				continue
		pts.append(Vector3(x, 0, z))
	mm.instance_count = pts.size()
	for i in pts.size():
		var s := rng.randf_range(0.8, 1.6)
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(s, s, s)), v(pts[i].x, 3.5 * s + 1.0, pts[i].z)))
		if i % 6 == 0:
			trees.append(Vector2(pts[i].x, pts[i].z))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = M.pine_snow if winter else M.pine
	add_child(mmi)
	var trunk := MultiMesh.new()
	trunk.transform_format = MultiMesh.TRANSFORM_3D
	var tm := CylinderMesh.new()
	tm.top_radius = 0.25; tm.bottom_radius = 0.35; tm.height = 2.0; tm.radial_segments = 6
	trunk.mesh = tm
	trunk.instance_count = pts.size()
	for i in pts.size():
		trunk.set_instance_transform(i, Transform3D(Basis(), v(pts[i].x, 1.0, pts[i].z)))
	var tmi := MultiMeshInstance3D.new()
	tmi.multimesh = trunk
	tmi.material_override = M.bark
	add_child(tmi)
	# Gatter am Waldrand
	for sd in [-1.0, 1.0]:
		st.box(FOREST_GATE + Vector3(0, 1.2, sd * 1.8), Vector3(0.3, 2.4, 0.3), M.wood_dark, false)
	var bar := st.box(FOREST_GATE + Vector3(0, 1.0, 0), Vector3(0.12, 0.12, 3.6), M.wood_dark, false)
	bar.rotation.x = 0.15
	put_sign("Verbotener Wald", FOREST_GATE + Vector3(2.0, 1.6, -2.8), PI / 2, 32)
	placeholder(FOREST_GATE + Vector3(2.0, 0, 0), "Verbotener Wald",
		"Da geh ich nicht rein. Nicht ohne Laterne, nicht ohne Grund – und nicht vor dem nächsten Kapitel.")

# ---------------- See ----------------
func _lake() -> void:
	var pm := PlaneMesh.new()
	pm.size = Vector2(220, 160)
	var w := MeshInstance3D.new()
	w.mesh = pm
	w.material_override = M.water
	w.position = v(110, 0.03, 150)
	add_child(w)
	var w2 := MeshInstance3D.new()
	var pm2 := PlaneMesh.new()
	pm2.size = Vector2(80, 60)
	w2.mesh = pm2
	w2.material_override = M.water
	w2.position = v(55, 0.03, 100)
	add_child(w2)
	wall_line(Vector2(15, 70), Vector2(92, 70), 1.4)
	wall_line(Vector2(15, 70), Vector2(15, 126), 1.4)
	put_sign("Der Schwarze See" + (" (zugefroren)" if winter else ""), v(36, 1.6, 66), PI, 30)

# ---------------- Quidditch-Feld (Kulisse) ----------------
func _pitch() -> void:
	var c := v(150, 0, 10)
	var cols := [Color(0.6, 0.1, 0.1), Color(0.1, 0.4, 0.2), Color(0.15, 0.25, 0.6), Color(0.8, 0.65, 0.1)]
	for i in 12:
		var a := float(i) / 12.0 * TAU
		var p := c + Vector3(cos(a) * 48.0, 0, sin(a) * 30.0)
		st.box(p + Vector3(0, 7, 0), Vector3(7, 14, 7), M.wood, false)
		st.cyl(p + Vector3(0, 16.5, 0), 0.2, 5.0, st.col_mat(cols[i % 4], 0.8), "y", null, 5.2, 4)
	for sd in [-1.0, 1.0]:
		for k in 3:
			var hp := c + Vector3(sd * 40.0, 0, (k - 1) * 7.0)
			var hh := 16.0 + (3.0 if k == 1 else 0.0)
			st.cyl(hp + Vector3(0, hh / 2.0, 0), 0.25, hh, M.iron, "y", null, -1.0, 6)
			var ring := MeshInstance3D.new()
			var tor := TorusMesh.new()
			tor.inner_radius = 1.6
			tor.outer_radius = 1.9
			ring.mesh = tor
			ring.material_override = st.col_mat(Color(0.85, 0.7, 0.3), 0.3, 0.8)
			ring.position = hp + Vector3(0, hh + 1.9, 0)
			ring.rotation.z = PI / 2
			add_child(ring)
	# Zaun mit Tor
	for z in [-40.0, -2.0, 22.0, 60.0]:
		st.box(v(89.5, 0.8, z + 9.0), Vector3(0.15, 1.6, 18.0 if z != -2.0 else 8.0), M.wood_dark, false)
	put_sign("Quidditch-Feld", PITCH_GATE + Vector3(-1.5, 1.6, -3.0), -PI / 2, 32)
	placeholder(PITCH_GATE, "Zum Quidditch-Feld",
		"Abgesperrt. „Tribünen fegen nach dem Spiel – Bewerbungen beim Hausmeister.“ Na, das bin ja ich. Später.")

# ---------------- Weg nach Hogsmeade ----------------
func _road_gate() -> void:
	for sd in [-1.0, 1.0]:
		st.box(ROAD_GATE + Vector3(sd * 3.2, 2.2, 0), Vector3(1.4, 4.4, 1.4), M.stone, false)
		st.box(ROAD_GATE + Vector3(sd * 3.2, 4.7, 0), Vector3(1.0, 0.6, 1.0), M.stone_dark, false)
		var gate := st.box(ROAD_GATE + Vector3(sd * 1.3, 1.6, 0.1), Vector3(2.6, 3.0, 0.08), M.iron, false)
		gate.rotation.y = sd * 0.04
	put_sign("Nach Hogsmeade", ROAD_GATE + Vector3(4.5, 1.6, -2.0), PI, 32)
	placeholder(ROAD_GATE + Vector3(0, 0, -1.5), "Tor nach Hogsmeade",
		"Zu. Und den Schlüssel hat Hagrid. Aber irgendwo im Schloss soll es einen Gang ins Dorf geben …")

# ---------------- Gewächshäuser ----------------
func _greenhouses() -> void:
	for i in 2:
		var c := v(34.0 + i * 13.0, 0, -22.0)
		st.box(c + Vector3(0, 0.25, 0), Vector3(10.4, 0.5, 6.4), M.stone_dark, false)
		st.box(c + Vector3(0, 1.75, 0), Vector3(10, 2.5, 6), M.glass, false)
		var roof := st.cyl(c + Vector3(0, 3.0, 0), 3.4, 10.0, M.glass, "x", null, -1.0, 3)
		roof.scale = Vector3(1.0, 1.0, 0.45)
		castle.add_box_collider({ "minX": c.x - 5.2, "maxX": c.x + 5.2, "minZ": c.z - 3.2, "maxZ": c.z + 3.2, "top": Y + 4.0, "bottom": Y }, true, 5)
	put_sign("Gewächshäuser", v(32.0, 1.6, -18.0), 0.0, 32)
	placeholder(v(34.0, 0, -18.4), "Gewächshaus",
		"Abgeschlossen. Professor Sprout gießt nachts selbst. Hier gibt's bestimmt bald was zu holen.")

# ---------------- Karte ----------------
func map_info() -> Dictionary:
	var shapes: Array = []
	shapes.append({ "t": "rect", "r": Rect2(-75, -64, 170, 18), "fill": 1.0, "w": 2.0 })
	shapes.append({ "t": "rect", "r": Rect2(HUT.x - 3.6, HUT.z - 3.6, 7.2, 7.2), "fill": 1.0, "w": 2.0 })
	shapes.append({ "t": "rect", "r": Rect2(29, -25.2, 23.4, 6.4), "fill": 0.5, "w": 1.2 })
	shapes.append({ "t": "water", "r": Rect2(15, 70, 80, 58), "label": "Der See" })
	for pts in PATHS:
		shapes.append({ "t": "path", "pts": pts, "w": 2.6 })
	shapes.append({ "t": "fence", "pts": [Vector2(89.5, -46), Vector2(89.5, 126)] })
	shapes.append({ "t": "wall", "pts": [Vector2(-6, 122), Vector2(6, 122)] })
	shapes.append({ "t": "trees", "pts": trees.filter(func(p): return p.x > -100 and p.y < 140) })
	shapes.append({ "t": "lamps", "pts": lamps })
	for l in [["Schlossportal", Vector2(0, -42), 24, 0.0], ["Hagrids Hütte", Vector2(-38, 22), 20, 0.0], ["Kürbisbeet", Vector2(-27, 47), 16, 0.0],
			["Verbotener Wald", Vector2(-62, 70), 22, -PI / 2], ["→ Quidditch-Feld", Vector2(78, 4), 18, 0.0],
			["↓ nach Hogsmeade", Vector2(0, 116), 18, 0.0], ["Gewächshäuser", Vector2(40, -28), 16, 0.0]]:
		shapes.append({ "t": "label", "text": l[0], "p": l[1], "size": l[2], "rot": l[3] })
	return { "title": "Die Ländereien", "bounds": Rect2(-72, -50, 166, 180), "shapes": shapes, "ylo": Y - 5.0, "yhi": Y + 30.0 }

func _process(_dt: float) -> void:
	if smoke:
		smoke.emitting = g != null and g.active != null and g.active.global_position.y < -200.0
