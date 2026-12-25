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
	[Vector2(-30, 22), Vector2(-31.5, 28), Vector2(-32.7, 34.5), Vector2(-40, 40), Vector2(-50, 46), Vector2(-64, 52)],
]

var g
var castle: Castle
var st: Station
var M := {}
var winter := true
var trees: Array = []
var forest_pts: Array = []    # alle Baumstandorte (Wald.gd braucht sie für Kollision)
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
	var snow := Color(0.52, 0.54, 0.6)
	M.ground = st.hd("snow", Color(0.6, 0.62, 0.68)) if winter else st.hd("grass", Color(0.3, 0.4, 0.2))
	M.path = st.hd("dirt", Color(0.36, 0.34, 0.33)) if winter else st.hd("path", Color(0.42, 0.36, 0.27))
	M.stone = st.hd("stone", Color(0.36, 0.34, 0.31), {"snow": 0.9} if winter else {})
	M.stone_dark = st.hd("stone", Color(0.24, 0.23, 0.22), {"snow": 0.9} if winter else {})
	M.roof = st.hd("roof", Color(0.17, 0.18, 0.23), {"snow": 0.9} if winter else {})
	M.wood = st.hd("crate", Color(0.26, 0.18, 0.12), {"snow": 0.9} if winter else {})
	M.wood_dark = st.hd("wood_dark", Color(0.17, 0.12, 0.08), {"snow": 0.9} if winter else {})
	M.window = st.col_mat(Color(1.0, 0.8, 0.45), 0.4, 0.0, Color(1.0, 0.72, 0.35), 2.5)
	M.iron = st.col_mat(Color(0.15, 0.15, 0.17), 0.4, 0.8)
	M.pine = st.col_mat(Color(0.12, 0.25, 0.16), 0.9)
	M.pine_snow = st.col_mat(Color(0.4, 0.5, 0.48), 0.9)
	M.bark = st.hd("bark_pine", Color(0.27, 0.2, 0.15))
	M.water = st.col_mat(Color(0.46, 0.56, 0.66), 0.3, 0.0) if winter else st.col_mat(Color(0.12, 0.2, 0.28), 0.05, 0.2)
	M.pumpkin = st.col_mat(Color(0.9, 0.45, 0.08), 0.6)
	M.castle = st.hd("block", Color(0.36, 0.35, 0.32), {"snow": 0.9} if winter else {})
	M.castle_dark = st.hd("trim", Color(0.24, 0.23, 0.22), {"snow": 0.9} if winter else {})
	M.rock = st.hd("rock", Color(0.24, 0.23, 0.23), {"snow": 0.9} if winter else {})
	M.roof_snow = st.hd("snow", Color(0.6, 0.63, 0.7)) if winter else st.hd("roof", Color(0.17, 0.18, 0.23))
	M.clock = st.col_mat(Color(0.92, 0.88, 0.75), 0.5, 0.0, Color(1.0, 0.85, 0.55), 0.6)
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
	_details()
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
	# Schloss auf einem Felssockel: Front (begehbar bis zum Portal), Flügel, Torturm mit Uhr, Große Halle,
	# viele Türme mit Kegeldächern – dahinter weitere Türme als Silhouette für die Fernsicht.
	var wall: Material = M.castle
	var dark: Material = M.castle_dark
	# Felssockel hinter/unter dem Schloss
	for r in [[-60.0, -95.0, 70.0, 10.0], [10.0, -110.0, 90.0, 12.0], [80.0, -95.0, 60.0, 9.0], [-20.0, -150.0, 80.0, 14.0]]:
		var rock := st.cyl(v(r[0], r[3] * 0.5 - 2.0, r[1]), r[2] * 0.42, r[3] + 4.0, M.rock, "y", null, r[2] * 0.55, 9)
		rock.scale.z = 0.7
	# Front: Hauptbau (Kollision), Strebepfeiler, Gesimse, Zinnen
	solid(-42, 42, -60, -46, 0, 24, wall)
	solid(-75, -42, -64, -50, 0, 18, wall)
	solid(42, 95, -64, -50, 0, 18, wall)
	st.box(v(0, 0.6, -45.6), Vector3(86, 1.2, 0.8), dark, false)          # Sockel
	for y in [12.0, 18.6]:
		st.box(v(0, y, -45.85), Vector3(84.4, 0.35, 0.5), dark, false)
	for x in range(-38, 39, 8):
		if absf(x) < 8:
			continue
		var bp := st.box(v(x, 10.0, -45.2), Vector3(1.3, 20.0, 1.6), wall, false)
		st.box(v(x, 20.4, -45.6), Vector3(1.1, 1.0, 0.9), dark, false).rotation.x = 0.5
		castle.add_box_collider({ "minX": x - 0.65, "maxX": x + 0.65, "minZ": -46.0, "maxZ": -44.4, "top": Y + 20.0, "bottom": Y }, true, 5)
		bp.name = "Strebe"
	_battlement(Vector2(-42, -45.9), Vector2(42, -45.9), 24.0)
	_battlement(Vector2(-75, -49.9), Vector2(-42, -49.9), 18.0)
	_battlement(Vector2(42, -49.9), Vector2(95, -49.9), 18.0)
	_gable(v(0, 24.0, -53.0), 84.0, 14.0, 7.0, M.roof_snow)
	_gable(v(-58.5, 18.0, -57.0), 33.0, 14.0, 6.0, M.roof_snow)
	_gable(v(68.5, 18.0, -57.0), 53.0, 14.0, 6.0, M.roof_snow)
	# Spitzbogenfenster
	for row in 2:
		for i in 16:
			var x := -37.5 + i * 5.0
			if absf(x) < 7.0:
				continue
			_gothic_window(v(x, 5.0 + row * 8.6, -45.92), 1.5, 3.6)
	for i in 6:
		_gothic_window(v(-71.0 + i * 5.0, 7.5, -49.92), 1.3, 3.0)
	for i in 10:
		_gothic_window(v(47.0 + i * 5.0, 7.5, -49.92), 1.3, 3.0)
	# Torturm über dem Portal mit Uhr
	solid(-7, 7, -58, -45.4, 0, 38, wall)
	_battlement(Vector2(-7, -45.3), Vector2(7, -45.3), 38.0)
	_gable(v(0, 38.0, -51.7), 14.0, 12.6, 6.0, M.roof_snow)
	var face := st.cyl(v(0, 30.0, -45.2), 3.2, 0.3, M.clock, "z", null, -1.0, 32)
	face.name = "Uhr"
	st.cyl(v(0, 30.0, -45.05), 3.5, 0.2, dark, "z", null, -1.0, 32)
	for k in 12:
		var a := k * TAU / 12.0
		st.box(v(sin(a) * 2.7, 30.0 + cos(a) * 2.7, -44.95), Vector3(0.22, 0.5, 0.06), M.iron, false).rotation.z = -a
	var hand1 := st.box(v(0.0, 30.9, -44.9), Vector3(0.18, 1.8, 0.05), M.iron, false)
	hand1.rotation.z = 0.0
	var hand2 := st.box(v(0.7, 30.0, -44.88), Vector3(1.4, 0.14, 0.05), M.iron, false)
	hand2.name = "Zeiger"
	_gothic_window(v(0, 21.5, -45.2), 2.2, 5.0)
	# Portal: tiefer Spitzbogen, Flügeltür, Pilaster, Treppe, Laternen, Wappenbanner
	st.box(v(0, 4.0, -45.3), Vector3(6.6, 8.0, 0.4), dark, false)
	var arch := st.box(v(0, 8.0, -45.25), Vector3(4.67, 4.67, 0.42), dark, false)
	arch.rotation.z = PI / 4
	st.box(v(0, 3.6, -45.05), Vector3(5.2, 7.2, 0.3), st.col_mat(Color(0.03, 0.025, 0.02), 1.0), false)
	for sd in [-1.0, 1.0]:
		var leaf := st.box(v(sd * 1.3, 3.0, -44.8), Vector3(2.5, 6.0, 0.18), M.wood_dark, false)
		leaf.rotation.y = sd * 0.2
		st.box(v(sd * 4.0, 5.0, -44.9), Vector3(1.0, 10.0, 1.0), wall, false)
		st.cyl(v(sd * 4.0, 10.4, -44.9), 0.0, 1.6, dark, "y", null, 0.7, 4)
		# Laterne am Portal
		st.box(v(sd * 4.0, 3.4, -44.2), Vector3(0.36, 0.5, 0.36), M.window, false)
		var pl := OmniLight3D.new()
		pl.position = v(sd * 4.0, 3.4, -43.6)
		pl.light_color = Color(1.0, 0.72, 0.4)
		pl.light_energy = 1.8
		pl.omni_range = 9.0
		add_child(pl)
	var house_cols := [Color(0.55, 0.08, 0.08), Color(0.1, 0.35, 0.18), Color(0.12, 0.2, 0.5), Color(0.75, 0.6, 0.1)]
	for i in 4:
		var bx: float = [-16.0, -11.0, 11.0, 16.0][i]
		st.box(v(bx, 15.0, -45.75), Vector3(2.2, 6.0, 0.06), st.col_mat(house_cols[i], 0.85), false)
		st.box(v(bx, 18.1, -45.75), Vector3(2.6, 0.18, 0.18), M.iron, false)
		var tip := st.box(v(bx, 11.9, -45.75), Vector3(1.56, 1.56, 0.06), st.col_mat(house_cols[i], 0.85), false)
		tip.rotation.z = PI / 4
	# Treppe: zwei Stufen + Podest bis zur Tür, alles begehbar (Stufen 0,2 m < Stufenhöhe)
	solid(-5.0, 5.0, -45.4, -42.6, 0.0, 0.6, M.castle_dark)
	solid(-5.6, 5.6, -42.6, -42.0, 0.0, 0.4, M.castle_dark)
	solid(-6.2, 6.2, -42.0, -41.4, 0.0, 0.2, M.castle_dark)
	# Tür, Pilaster und Laternen sind massiv – man läuft nicht mehr hinein
	solid(-3.4, 3.4, -45.4, -44.5, 0.0, 8.0, null)
	for sd in [-1.0, 1.0]:
		solid(sd * 4.0 - 0.55, sd * 4.0 + 0.55, -45.4, -43.95, 0.0, 10.0, null)
	st.label("Hogwarts", v(0, 12.6, -45.0), 80, Color(0.9, 0.82, 0.55), 0.0, 8)
	# Ecktürme der Front
	for t in [[-42.0, -52.0, 6.0, 32.0], [42.0, -52.0, 6.0, 32.0], [-75.0, -57.0, 5.0, 27.0], [95.0, -57.0, 5.0, 27.0]]:
		_tower(t[0], t[1], t[2], t[3], true)
	# Große Halle (lang, steiles Dach) und Türme dahinter
	solid(-8, 30, -96, -62, 0, 22, null)
	st.box(v(11, 11.0, -79), Vector3(38, 22, 34), wall, false)
	_gable(v(11, 22.0, -79), 38.0, 34.0, 14.0, M.roof_snow, true)
	for i in 6:
		_gothic_window(v(-8.05, 9.0, -92.0 + i * 5.4), 1.6, 7.0, -PI / 2)
		_gothic_window(v(30.05, 9.0, -92.0 + i * 5.4), 1.6, 7.0, PI / 2)
	for t in [[-30.0, -88.0, 6.5, 54.0], [-55.0, -80.0, 4.5, 44.0], [40.0, -86.0, 3.6, 72.0], [70.0, -90.0, 5.5, 48.0],
			[10.0, -118.0, 8.0, 60.0], [-12.0, -140.0, 5.0, 50.0], [55.0, -125.0, 6.0, 40.0], [-45.0, -120.0, 5.0, 38.0],
			[90.0, -80.0, 4.0, 34.0], [-80.0, -78.0, 4.5, 30.0]]:
		_tower(t[0], t[1], t[2], t[3], false)
	# Verbindungsmauern zwischen den hinteren Türmen
	for seg in [[Vector2(-30, -88), Vector2(-8, -80), 20.0], [Vector2(30, -80), Vector2(40, -86), 18.0], [Vector2(40, -86), Vector2(70, -90), 18.0],
			[Vector2(10, -118), Vector2(-12, -140), 22.0], [Vector2(10, -118), Vector2(55, -125), 20.0], [Vector2(-30, -88), Vector2(-55, -80), 16.0]]:
		var a2: Vector2 = seg[0]
		var b2: Vector2 = seg[1]
		var d := b2 - a2
		var wm := st.box(v((a2.x + b2.x) / 2.0, seg[2] / 2.0, (a2.y + b2.y) / 2.0), Vector3(4.0, seg[2], d.length()), wall, false)
		wm.rotation.y = atan2(d.x, d.y)
	_flush_batches()

# Rundturm: Körper, Kragen mit Zinnen, Kegeldach (mit Schnee), Fenster in Spirale
func _tower(x: float, z: float, r: float, h: float, collide: bool) -> void:
	st.cyl(v(x, h / 2.0, z), r, h, M.castle, "y", null, r * 1.06, 18)
	st.cyl(v(x, h + 0.6, z), r + 0.7, 1.2, M.castle_dark, "y", null, r + 0.2, 18)
	for k in 14:
		var a := k * TAU / 14.0
		_batch(M.castle, Transform3D(Basis(Vector3.UP, a).scaled(Vector3(1.0, 1.1, 0.6)), v(x + cos(a) * (r + 0.45), h + 1.75, z + sin(a) * (r + 0.45))))
	st.cyl(v(x, h + 1.2 + r * 0.9, z), 0.0, r * 1.8, M.roof_snow, "y", null, r + 0.9, 18)
	st.cyl(v(x, h + 1.2 + r * 1.8 + 0.6, z), 0.04, 1.2, M.iron, "y", null, 0.04, 4)
	var n := int(h / 6.0)
	for k in n:
		var a := 1.4 + k * 0.9
		var wp := v(x + cos(a) * (r + 0.02), 4.0 + k * 5.5, z + sin(a) * (r + 0.02))
		var wb := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.9, 1.8, 0.12)
		wb.mesh = bm
		wb.material_override = M.window
		add_child(wb)
		wb.position = wp
		wb.rotation.y = -a + PI / 2
	if collide:
		castle.add_box_collider({ "minX": x - r, "maxX": x + r, "minZ": z - r, "maxZ": z + r, "top": Y + h, "bottom": Y }, true, 5)

# Zinnen auf einer Mauerkrone (MultiMesh)
func _battlement(a: Vector2, b: Vector2, top: float) -> void:
	var d := b - a
	var L := d.length()
	var n := int(L / 2.4)
	var ang := atan2(d.x, d.y)
	for k in n + 1:
		var p := a + d * (float(k) / float(maxi(n, 1)))
		_batch(M.castle, Transform3D(Basis(Vector3.UP, ang).scaled(Vector3(0.9, 1.3, 1.2)), v(p.x, top + 0.65, p.y)))
	var w := st.box(v((a.x + b.x) / 2.0, top + 0.12, (a.y + b.y) / 2.0), Vector3(0.9, 0.24, L), M.castle_dark, false)
	w.rotation.y = ang

# Satteldach als Prisma (längs x oder längs z)
func _gable(base: Vector3, length: float, depth: float, h: float, mat: Material, along_z := false) -> void:
	var pr := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(depth, h, length)
	pr.mesh = pm
	pr.material_override = mat
	add_child(pr)
	pr.position = base + Vector3(0, h / 2.0, 0)
	pr.rotation.y = 0.0 if along_z else PI / 2

# Spitzbogenfenster: leuchtende Scheibe + Spitze + Steinrahmen
func _gothic_window(c: Vector3, w: float, h: float, rot := 0.0) -> void:
	var n := Node3D.new()
	add_child(n)
	n.position = c
	n.rotation.y = rot
	var frame := MeshInstance3D.new()
	var fb := BoxMesh.new()
	fb.size = Vector3(w + 0.5, h + 0.4, 0.1)
	frame.mesh = fb
	frame.material_override = M.castle_dark
	frame.position = Vector3(0, 0, -0.02)
	n.add_child(frame)
	var pane := MeshInstance3D.new()
	var pb := BoxMesh.new()
	pb.size = Vector3(w, h, 0.12)
	pane.mesh = pb
	pane.material_override = M.window
	n.add_child(pane)
	for m in [[M.castle_dark, w + 0.5, -0.02], [M.window, w, 0.0]]:
		var tipm := MeshInstance3D.new()
		var tb := BoxMesh.new()
		tb.size = Vector3(m[1] * 0.7071, m[1] * 0.7071, 0.12 if m[2] == 0.0 else 0.1)
		tipm.mesh = tb
		tipm.material_override = m[0]
		tipm.position = Vector3(0, h / 2.0, m[2])
		tipm.rotation.z = PI / 4
		n.add_child(tipm)
	var bar := MeshInstance3D.new()
	var bb := BoxMesh.new()
	bb.size = Vector3(0.08, h, 0.14)
	bar.mesh = bb
	bar.material_override = M.castle_dark
	n.add_child(bar)

# Viele gleiche Kästen (Zinnen) gebündelt zeichnen
var _batches := {}
func _batch(mat: Material, tr: Transform3D) -> void:
	if not _batches.has(mat):
		_batches[mat] = []
	_batches[mat].append(tr)

func _flush_batches() -> void:
	for mat in _batches:
		var list: Array = _batches[mat]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = BoxMesh.new()
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, list[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = mat
		add_child(mmi)
	_batches.clear()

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
	forest_pts = pts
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
	pm.size = Vector2(210, 160)
	var w := MeshInstance3D.new()
	w.mesh = pm
	w.material_override = M.water
	w.position = v(120, 0.03, 150)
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

# ---------------- Kleinkram: Felsen, Büsche, Schneemann, Weihnachtsbaum, Eulerei, Bootshaus, Bänke ----------------
func _near_path(p: Vector2, d: float) -> bool:
	for pts in PATHS:
		for i in pts.size() - 1:
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			var t := clampf((p - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
			if p.distance_to(a + (b - a) * t) < d:
				return true
	return false

func _details() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var snow_m: Material = M.ground
	var bush_m := st.col_mat(Color(0.16, 0.26, 0.17), 0.9)
	# Felsen mit Schneehaube
	var placed := 0
	var tries := 0
	while placed < 26 and tries < 400:
		tries += 1
		var p := Vector2(rng.randf_range(-64, 86), rng.randf_range(-30, 118))
		if _near_path(p, 4.0) or p.distance_to(Vector2(HUT.x, HUT.z)) < 9.0 or (p.x > 14 and p.y > 66) or (p.x > 28 and p.x < 54 and p.y < -15):
			continue
		var r := rng.randf_range(0.5, 1.6)
		var rock := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = r
		sm.height = r * 1.3
		sm.radial_segments = 7
		sm.rings = 4
		rock.mesh = sm
		rock.material_override = M.rock
		add_child(rock)
		rock.position = v(p.x, r * 0.35, p.y)
		rock.rotation = Vector3(rng.randf() * 0.4, rng.randf() * TAU, rng.randf() * 0.4)
		var cap := MeshInstance3D.new()
		var cm := SphereMesh.new()
		cm.radius = r * 0.8
		cm.height = r * 0.5
		cm.radial_segments = 7
		cm.rings = 3
		cap.mesh = cm
		cap.material_override = snow_m
		add_child(cap)
		cap.position = v(p.x, r * 0.35 + r * 0.5, p.y)
		if r > 0.8:
			castle.add_box_collider({ "minX": p.x - r * 0.7, "maxX": p.x + r * 0.7, "minZ": p.y - r * 0.7, "maxZ": p.y + r * 0.7, "top": Y + r * 0.9, "bottom": Y }, true, 5)
		placed += 1
	# Büsche vor der Schlossfront
	for i in 18:
		var x := -40.0 + i * 4.8 + rng.randf_range(-0.6, 0.6)
		if absf(x) < 7.5:
			continue
		var b := MeshInstance3D.new()
		var bm := SphereMesh.new()
		bm.radius = 1.0
		bm.height = 1.5
		bm.radial_segments = 8
		bm.rings = 4
		b.mesh = bm
		b.material_override = bush_m
		add_child(b)
		b.position = v(x, 0.6, -43.4)
		var bc := MeshInstance3D.new()
		var bcm := SphereMesh.new()
		bcm.radius = 0.85
		bcm.height = 0.6
		bc.mesh = bcm
		bc.material_override = snow_m
		add_child(bc)
		bc.position = v(x, 1.25, -43.4)
		castle.add_box_collider({ "minX": x - 0.9, "maxX": x + 0.9, "minZ": -44.3, "maxZ": -42.5, "top": Y + 1.3, "bottom": Y }, true, 5)
	# Schneemann (mit Hut und Möhre) und geschmückter Weihnachtsbaum neben dem Portal
	if winter:
		var sp := Vector2(9.0, -35.0)
		for k in 3:
			var rr: float = [0.75, 0.55, 0.38][k]
			var yy: float = [0.6, 1.5, 2.2][k]
			var ball := st.cyl(v(sp.x, yy, sp.y), 0.0, 0.0, snow_m)
			var bsm := SphereMesh.new()
			bsm.radius = rr
			bsm.height = rr * 2.0
			ball.mesh = bsm
		st.cyl(v(sp.x, 2.75, sp.y), 0.3, 0.45, st.col_mat(Color(0.05, 0.05, 0.06), 0.6), "y", null, 0.3, 12)
		st.cyl(v(sp.x, 2.53, sp.y), 0.48, 0.05, st.col_mat(Color(0.05, 0.05, 0.06), 0.6), "y", null, -1.0, 12)
		var nose := st.cyl(v(sp.x, 2.2, sp.y + 0.48), 0.0, 0.3, st.col_mat(Color(0.95, 0.45, 0.1), 0.6), "z", null, 0.06, 6)
		nose.rotation.x = PI / 2
		for sd in [-1.0, 1.0]:
			st.box(v(sp.x + sd * 0.13, 2.33, sp.y + 0.34), Vector3(0.07, 0.07, 0.04), st.col_mat(Color(0.02, 0.02, 0.02), 0.5), false)
			var arm := st.cyl(v(sp.x + sd * 0.8, 1.7, sp.y), 0.03, 0.9, M.bark, "x", null, 0.03, 5)
			arm.rotation.z = PI / 2 + sd * 0.4
		var scarf := st.cyl(v(sp.x, 1.98, sp.y), 0.42, 0.14, st.col_mat(Color(0.6, 0.08, 0.08), 0.9), "y", null, 0.42, 12)
		scarf.name = "Schal"
		castle.add_box_collider({ "minX": sp.x - 0.7, "maxX": sp.x + 0.7, "minZ": sp.y - 0.7, "maxZ": sp.y + 0.7, "top": Y + 2.9, "bottom": Y }, true, 5)
		var tp := Vector2(-10.0, -36.0)
		for k in 4:
			st.cyl(v(tp.x, 1.4 + k * 1.5, tp.y), 0.0, 2.6, M.pine, "y", null, 2.6 - k * 0.55, 10)
		st.cyl(v(tp.x, 0.5, tp.y), 0.25, 1.0, M.bark, "y", null, 0.3, 6)
		var star := st.box(v(tp.x, 7.9, tp.y), Vector3(0.5, 0.5, 0.1), st.col_mat(Color(1, 0.85, 0.3), 0.3, 0.0, Color(1, 0.8, 0.3), 3.0), false)
		star.rotation.z = PI / 4
		var cols := [Color(1, 0.2, 0.2), Color(1, 0.85, 0.2), Color(0.3, 0.6, 1), Color(0.3, 1, 0.4)]
		for k in 40:
			var hh := rng.randf_range(0.6, 6.8)
			var rad := (2.6 - (hh - 0.4) / 6.6 * 2.4) * 0.95
			var a := rng.randf() * TAU
			var bulb := MeshInstance3D.new()
			var bs := SphereMesh.new()
			bs.radius = 0.09
			bs.height = 0.18
			bulb.mesh = bs
			var c: Color = cols[k % 4]
			bulb.material_override = st.col_mat(c, 0.3, 0.0, c, 3.0)
			add_child(bulb)
			bulb.position = v(tp.x + cos(a) * rad, hh, tp.y + sin(a) * rad)
		var tl := OmniLight3D.new()
		tl.position = v(tp.x, 3.0, tp.y + 2.5)
		tl.light_color = Color(1.0, 0.8, 0.6)
		tl.light_energy = 1.2
		tl.omni_range = 8.0
		add_child(tl)
		castle.add_box_collider({ "minX": tp.x - 1.6, "maxX": tp.x + 1.6, "minZ": tp.y - 1.6, "maxZ": tp.y + 1.6, "top": Y + 7.0, "bottom": Y }, true, 5)
	# Eulerei auf einer Anhöhe (Nordwesten)
	var ow := Vector2(-58.0, -36.0)
	st.cyl(v(ow.x, -0.1, ow.y), 6.0, 1.0, M.rock, "y", null, 7.5, 10)
	st.cyl(v(ow.x, 8.0, ow.y), 3.2, 14.0, M.castle, "y", null, 3.5, 14)
	st.cyl(v(ow.x, 15.6, ow.y), 3.7, 1.0, M.castle_dark, "y", null, 3.3, 14)
	st.cyl(v(ow.x, 18.4, ow.y), 0.0, 4.6, M.roof_snow, "y", null, 4.0, 14)
	for k in 10:
		var a := k * TAU / 10.0
		var hole := st.box(v(ow.x + cos(a) * 3.3, 10.0 + (k % 3) * 1.6, ow.y + sin(a) * 3.3), Vector3(0.5, 0.7, 0.15), st.col_mat(Color(0.03, 0.03, 0.03), 1.0), false)
		hole.rotation.y = -a + PI / 2
	castle.add_box_collider({ "minX": ow.x - 3.6, "maxX": ow.x + 3.6, "minZ": ow.y - 3.6, "maxZ": ow.y + 3.6, "top": Y + 15.0, "bottom": Y }, true, 5)
	put_sign("Eulerei", v(ow.x + 4.5, 1.6, ow.y + 5.0), PI / 4, 32)
	placeholder(v(ow.x + 3.6, 0, ow.y + 4.2), "Eulerei",
		"Eulendreck bis zu den Knöcheln. Wer hier putzt? Der Hausmeister. Irgendwann. Gegen Bezahlung.")
	# Bootshaus mit Steg am See
	var bh := Vector2(64.0, 66.0)
	solid(bh.x - 4.0, bh.x + 4.0, bh.y - 3.0, bh.y + 3.0, 0, 3.0, M.wood_dark)
	_gable(v(bh.x, 3.0, bh.y), 8.6, 6.6, 2.2, M.roof_snow)
	st.box(v(bh.x, 1.2, bh.y - 3.02), Vector3(1.4, 2.2, 0.06), M.wood, false)
	for k in 6:
		st.box(v(bh.x, 0.08, bh.y + 4.0 + k * 1.2), Vector3(2.0, 0.12, 1.0), M.wood, false)
	put_sign("Bootshaus", v(bh.x - 5.0, 1.6, bh.y - 3.5), 0.0, 30)
	# Bänke an den Wegen
	for bp in [[Vector2(-14, -9), 0.5], [Vector2(16, 20), -1.6], [Vector2(6, 70), 1.4], [Vector2(-44, 38), 0.7]]:
		var c2: Vector2 = bp[0]
		var bn := Node3D.new()
		add_child(bn)
		bn.position = v(c2.x, 0, c2.y)
		bn.rotation.y = bp[1]
		var seat := MeshInstance3D.new()
		var sbm := BoxMesh.new()
		sbm.size = Vector3(1.8, 0.08, 0.5)
		seat.mesh = sbm
		seat.material_override = M.wood
		seat.position = Vector3(0, 0.45, 0)
		bn.add_child(seat)
		var back := MeshInstance3D.new()
		var bbm := BoxMesh.new()
		bbm.size = Vector3(1.8, 0.5, 0.06)
		back.mesh = bbm
		back.material_override = M.wood
		back.position = Vector3(0, 0.75, -0.24)
		bn.add_child(back)
		for sd in [-0.8, 0.8]:
			var leg := MeshInstance3D.new()
			var lbm := BoxMesh.new()
			lbm.size = Vector3(0.08, 0.45, 0.45)
			leg.mesh = lbm
			leg.material_override = M.iron
			leg.position = Vector3(sd, 0.22, 0)
			bn.add_child(leg)
		var snowcap := MeshInstance3D.new()
		var scm := BoxMesh.new()
		scm.size = Vector3(1.7, 0.06, 0.4)
		snowcap.mesh = scm
		snowcap.material_override = snow_m
		snowcap.position = Vector3(0, 0.52, 0.02)
		bn.add_child(snowcap)
		castle.add_box_collider({ "minX": c2.x - 0.9, "maxX": c2.x + 0.9, "minZ": c2.y - 0.9, "maxZ": c2.y + 0.9, "top": Y + 0.5, "bottom": Y }, true, 5)

# ---------------- Karte ----------------
func map_info() -> Dictionary:
	var shapes: Array = []
	shapes.append({ "t": "rect", "r": Rect2(-75, -64, 170, 18), "fill": 1.0, "w": 2.0 })
	shapes.append({ "t": "rect", "r": Rect2(HUT.x - 3.6, HUT.z - 3.6, 7.2, 7.2), "fill": 1.0, "w": 2.0 })
	shapes.append({ "t": "rect", "r": Rect2(29, -25.2, 23.4, 6.4), "fill": 0.5, "w": 1.2 })
	shapes.append({ "t": "rect", "r": Rect2(-61.6, -39.6, 7.2, 7.2), "fill": 1.0, "w": 2.0 })
	shapes.append({ "t": "rect", "r": Rect2(60, 63, 8, 6), "fill": 1.0, "w": 1.5 })
	shapes.append({ "t": "water", "r": Rect2(15, 70, 80, 58), "label": "Der See" })
	for pts in PATHS:
		shapes.append({ "t": "path", "pts": pts, "w": 2.6 })
	shapes.append({ "t": "fence", "pts": [Vector2(89.5, -46), Vector2(89.5, 126)] })
	shapes.append({ "t": "wall", "pts": [Vector2(-6, 122), Vector2(6, 122)] })
	shapes.append({ "t": "trees", "pts": trees.filter(func(p): return p.x > -100 and p.y < 140) })
	shapes.append({ "t": "lamps", "pts": lamps })
	for l in [["Schlossportal", Vector2(0, -42), 24, 0.0], ["Hagrids Hütte", Vector2(-38, 22), 20, 0.0], ["Kürbisbeet", Vector2(-27, 47), 16, 0.0],
			["Verbotener Wald", Vector2(-62, 70), 22, -PI / 2], ["→ Quidditch-Feld", Vector2(78, 4), 18, 0.0],
			["↓ nach Hogsmeade", Vector2(0, 116), 18, 0.0], ["Gewächshäuser", Vector2(40, -28), 16, 0.0],
			["Eulerei", Vector2(-58, -28), 16, 0.0], ["Bootshaus", Vector2(64, 60), 14, 0.0]]:
		shapes.append({ "t": "label", "text": l[0], "p": l[1], "size": l[2], "rot": l[3] })
	return { "title": "Die Ländereien", "bounds": Rect2(-72, -50, 166, 180), "shapes": shapes, "ylo": Y - 5.0, "yhi": Y + 30.0 }

func _process(_dt: float) -> void:
	if smoke:
		smoke.emitting = g != null and g.active != null and g.active.global_position.y < -200.0
