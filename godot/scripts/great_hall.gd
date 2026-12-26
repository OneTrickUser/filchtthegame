# Die Große Halle beim Festessen – nur als Kulisse für die Kamerafahrt zu Beginn von Kapitel 1.
# Steht hoch über dem Schloss (niemand läuft hin), offene Decke = verzauberter Nachthimmel.
# Vier Haustische mit Schülern, Lehrertisch, schwebende Kerzen. Nach der Szene wird alles wieder entfernt.
class_name GreatHall
extends Station

const AT := Vector3(0, 200, 0)
const W := 18.0      # Breite (x)
const L := 44.0      # Länge (z, Lehrertisch bei -L)
const H := 13.0      # Wandhöhe
const TABLE_X := [-6.0, -2.0, 2.0, 6.0]
const HOUSE_COL := [Color(0.55, 0.08, 0.08), Color(0.75, 0.6, 0.12), Color(0.12, 0.2, 0.5), Color(0.1, 0.38, 0.2)]
const STUDENTS := ["s0", "s1", "s2", "s3", "s4", "s5", "s6", "s7", "g_ron", "g_hermine", "g_neville", "g_ginny"]

var npcs: Array = []
var dumbledore: Npc

func build_feast(parent: Node3D) -> void:
	root = Node3D.new()
	root.name = "GreatHall"
	root.position = AT
	parent.add_child(root)
	M.floor = hd("flag", Color(0.28, 0.25, 0.22))
	M.wall = hd("block", Color(0.36, 0.3, 0.23))
	M.wood = hd("wood", Color(0.31, 0.19, 0.1))
	M.gold = col_mat(Color(0.85, 0.65, 0.25), 0.35, 0.8)
	M.plate = col_mat(Color(0.9, 0.75, 0.35), 0.3, 0.9)
	M.candle = col_mat(Color(1, 0.95, 0.85), 0.5, 0.0, Color(1.0, 0.85, 0.55), 1.2)
	M.flame = col_mat(Color(1, 0.8, 0.4), 0.5, 0.0, Color(1.0, 0.7, 0.3), 6.0)
	M.win = col_mat(Color(0.2, 0.25, 0.45), 0.2, 0.0, Color(0.25, 0.32, 0.6), 0.9)
	M.food = col_mat(Color(0.6, 0.35, 0.15), 0.7)
	M.food2 = col_mat(Color(0.75, 0.55, 0.2), 0.7)
	# Boden, Wände (ohne Decke), Fenster an den Längsseiten
	box(Vector3(0, -0.1, -L / 2), Vector3(W, 0.2, L + 2), M.floor, false)
	box(Vector3(-W / 2 - 0.4, H / 2, -L / 2), Vector3(0.8, H, L + 2), M.wall, false)
	box(Vector3(W / 2 + 0.4, H / 2, -L / 2), Vector3(0.8, H, L + 2), M.wall, false)
	box(Vector3(0, H / 2, 1.2), Vector3(W + 1.6, H, 0.8), M.wall, false)
	box(Vector3(0, H / 2, -L - 1.2), Vector3(W + 1.6, H, 0.8), M.wall, false)
	for i in 6:
		var z := -4.0 - i * 7.0
		for sx in [-1.0, 1.0]:
			var wn := box(Vector3(sx * (W / 2 - 0.02), 7.5, z), Vector3(0.06, 5.0, 1.6), M.win, false)
			wn.rotation.y = 0.0
			box(Vector3(sx * (W / 2 - 0.05), 10.2, z), Vector3(0.1, 0.4, 1.9), M.wall, false)
	# Hausbanner über den Tischen an der Stirnwand hinter dem Eingang
	for i in 4:
		box(Vector3(TABLE_X[i], 8.0, 0.75), Vector3(1.6, 4.0, 0.06), col_mat(HOUSE_COL[i], 0.7), false)
		box(Vector3(TABLE_X[i], 10.05, 0.74), Vector3(1.7, 0.12, 0.08), M.gold, false)
	# Haustische mit Bänken, Tellern und Essen
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for tx in TABLE_X:
		box(Vector3(tx, 0.72, -17.0), Vector3(1.1, 0.06, 30.0), M.wood, false)
		box(Vector3(tx, 0.35, -17.0), Vector3(0.7, 0.7, 29.4), M.wood, false)
		for sx in [-0.95, 0.95]:
			box(Vector3(tx + sx, 0.22, -17.0), Vector3(0.42, 0.44, 30.0), M.wood, false)
		var z := -3.4
		while z > -31.0:
			for sx in [-0.32, 0.32]:
				cyl(Vector3(tx + sx, 0.76, z), 0.14, 0.02, M.plate, "y", null, -1.0, 12)
			if rng.randf() < 0.45:
				cyl(Vector3(tx, 0.82, z + 0.5), 0.16, 0.1, M.food if rng.randf() < 0.5 else M.food2, "y", null, 0.2, 10)
			z -= 1.3
	# Lehrertisch auf dem Podest
	box(Vector3(0, 0.25, -L + 2.5), Vector3(W - 1.0, 0.5, 5.0), M.wood, false)
	box(Vector3(0, 1.22, -L + 2.2), Vector3(12.0, 0.06, 1.2), M.wood, false)
	box(Vector3(0, 0.85, -L + 2.2), Vector3(11.6, 0.7, 0.9), M.wood, false)
	box(Vector3(0, 2.6, -L + 0.6), Vector3(1.4, 2.2, 0.3), M.gold, false)
	# schwebende Kerzen (eine MultiMesh für alle) + ein paar warme Lichter
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cm := CylinderMesh.new()
	cm.top_radius = 0.045
	cm.bottom_radius = 0.045
	cm.height = 0.32
	cm.radial_segments = 6
	cm.material = M.candle
	mm.mesh = cm
	mm.instance_count = 140
	var fm := MultiMesh.new()
	fm.transform_format = MultiMesh.TRANSFORM_3D
	var sm := SphereMesh.new()
	sm.radius = 0.04
	sm.height = 0.1
	sm.radial_segments = 6
	sm.rings = 3
	sm.material = M.flame
	fm.mesh = sm
	fm.instance_count = 140
	for i in 140:
		var p := Vector3(rng.randf_range(-W / 2 + 1.0, W / 2 - 1.0), rng.randf_range(4.0, 7.5), rng.randf_range(-L + 1.0, -1.0))
		mm.set_instance_transform(i, Transform3D(Basis(), p))
		fm.set_instance_transform(i, Transform3D(Basis(), p + Vector3(0, 0.2, 0)))
	for m in [mm, fm]:
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	for i in 6:
		var ol := OmniLight3D.new()
		ol.position = Vector3(-4.0 if i % 2 == 0 else 4.0, 6.0, -4.0 - i * 7.0)
		ol.light_color = Color(1.0, 0.78, 0.5)
		ol.light_energy = 3.6
		ol.omni_range = 15.0
		root.add_child(ol)

# Schüler auf die Bänke setzen (tiefer gestellt, Beine stecken in der Bank), Lehrer an den Lehrertisch
func seat(g) -> void:
	var k := 0
	for tx in TABLE_X:
		for side in [-1.0, 1.0]:
			var z := -3.6 - fmod(k * 0.37, 0.6)
			while z > -31.0:
				var file: String = STUDENTS[k % STUDENTS.size()]
				var hd_s := Leute.has(file)
				var n := _npc(file, Vector3(tx + side * 0.95, 0.0 if hd_s else -0.36, z), atan2(-side, 0.0), "student", true)
				if hd_s:                    # HD-Figuren sitzen richtig auf der Bank
					n.rig.sit = 1.0
					n.rig.seat_h = 0.44
				n.rig.idle_type = "talk" if k % 3 == 0 else "listen"
				k += 1
				z -= 1.55 + fmod(k * 0.53, 0.6)
	# Lehrer sitzen auf Stühlen, Dumbledore in der Mitte auf seinem goldenen Lehnstuhl
	var staff := [["g_mcgonagall", -3.0], ["g_snape", -1.5], ["g_dumbledore", 0.0], ["g_hagrid", 1.8], ["g_quirrell", 3.4]]
	for s in staff:
		var dd: bool = s[0] == "g_dumbledore"
		var x: float = s[1]
		var cz := -L + 1.98
		box(Vector3(x, 0.72, cz - 0.02), Vector3(0.62 if dd else 0.55, 0.44, 0.56), M.gold if dd else M.wood, false)
		box(Vector3(x, 1.5 if dd else 1.3, cz - 0.3), Vector3(0.7 if dd else 0.55, 1.6 if dd else 1.2, 0.08), M.gold if dd else M.wood, false)
		var n := _npc(s[0], Vector3(x, 0.5, cz), 0.0, "adult")
		n.rig.sit = 1.0
		n.rig.seat_h = 0.44
		n.rig.idle_type = "talk" if dd else "look"
		if dd:
			dumbledore = n

func _npc(file: String, p: Vector3, yaw: float, kind: String, fern := false) -> Npc:
	var n := Npc.new()
	n.setup("res://models/%s.glb" % file, kind, 2.05 if kind == "adult" else 1.9, fern)
	n.set_solid(false)
	root.add_child(n)
	n.position = p
	n.face(yaw)
	n.rig.idle_rate = 0.8 + fmod(npcs.size() * 0.31, 0.5)
	npcs.append(n)
	return n

func global(p: Vector3) -> Vector3:
	return AT + p

func free_hall() -> void:
	if is_instance_valid(root):
		root.queue_free()
	npcs.clear()
