# Zwischensequenz „Fahrt nach Hogsmeade“: erst im Abteil (Filch, Mrs. Norris im Katzenkorb, drei Lehrer),
# dann durchs Fenster hinaus – der Zug schlängelt sich in der Abenddämmerung durch Hügel und Wälder,
# am Ende taucht hinter dem See das Schloss mit erleuchteten Fenstern auf.
class_name TrainRide
extends Node3D

const A := 90.0          # Ausschlag der Strecke (S-Kurven)
const R := 260.0
const SPEED := 13.0
const CAR_L := 17.0

var g
var st := Station.new()
var cars: Array = []      # { holder, off, ext }
var s_head := 70.0
var compartment: Node3D   # hängt am 2. Wagen
var puppets := {}
var rng := RandomNumberGenerator.new()
var cam_req: Array = []   # [p, look, fov] im Abteil – nach dem Zug-Update noch einmal setzen (sonst hinkt die Kamera ein Bild hinterher)
var sun_e := -1.0
var castle_root: Node3D

static func track(s: float) -> Vector3:
	return Vector3(A * sin(s / R), 0.0, -s)

static func track_dir(s: float) -> Vector3:
	return Vector3(A / R * cos(s / R), 0.0, -1.0).normalized()

# Gelände: Hügel, an der Strecke eingeebnet, hinten ein See
static func height(x: float, z: float, noise: FastNoiseLite) -> float:
	var off := absf(x - A * sin(-z / R))
	var k := smoothstep(9.0, 70.0, off)
	var h := (noise.get_noise_2d(x, z) * 0.5 + 0.5) * 48.0 + noise.get_noise_2d(x * 3.1, z * 3.1) * 5.0
	h = lerpf(-0.6, h, k)
	if z < -760.0:
		h = lerpf(h, -6.0, smoothstep(-760.0, -800.0, z))
	return h

func build(game) -> void:
	g = game
	name = "TrainRide"
	rng.seed = 11
	st.root = self
	st.make_mats()
	var noise := FastNoiseLite.new()
	noise.seed = 5
	noise.frequency = 0.0042
	_terrain(noise)
	_track()
	_trees(noise)
	_mountains()
	_castle()
	_train()
	_compartment()
	_place_train()

func _terrain(noise: FastNoiseLite) -> void:
	var stool := SurfaceTool.new()
	stool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var N := 184
	var x0 := -550.0; var z0 := 120.0; var cs := 6.0
	var hs := []
	for j in N + 1:
		var row := []
		for i in N + 1:
			row.append(height(x0 + i * cs, z0 - j * cs, noise))
		hs.append(row)
	for j in N:
		for i in N:
			var p := [Vector3(x0 + i * cs, hs[j][i], z0 - j * cs), Vector3(x0 + (i + 1) * cs, hs[j][i + 1], z0 - j * cs),
				Vector3(x0 + (i + 1) * cs, hs[j + 1][i + 1], z0 - (j + 1) * cs), Vector3(x0 + i * cs, hs[j + 1][i], z0 - (j + 1) * cs)]
			for idx in [0, 2, 1, 0, 3, 2]:
				var v: Vector3 = p[idx]
				var bed := 1.0 - smoothstep(4.0, 9.0, absf(v.x - A * sin(-v.z / R)))
				stool.set_color(Color(0, maxf(bed, smoothstep(1.0, -3.0, v.y)), 0))
				stool.add_vertex(v)
	stool.index()
	stool.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = stool.commit()
	mi.material_override = HdMat.terrain(Color(0.2, 0.25, 0.11), Color(0.33, 0.31, 0.16), Color(0.3, 0.28, 0.27), Color(0.27, 0.22, 0.16))
	add_child(mi)
	# See
	var lake := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(900, 320)
	lake.mesh = pm
	var wm := ShaderMaterial.new()
	wm.shader = load("res://shaders/wasser.gdshader")
	wm.set_shader_parameter("tief", Color(0.02, 0.05, 0.07))
	wm.set_shader_parameter("flach", Color(0.05, 0.09, 0.11))
	wm.set_shader_parameter("wellen", 1.6)
	wm.set_shader_parameter("alpha", 1.0)
	lake.material_override = wm
	lake.position = Vector3(-60, -2.2, -950)
	add_child(lake)

func _track() -> void:
	var gravel: Material = st.M.gravel
	var steel: Material = st.M.steel
	var mm_sl := MultiMesh.new()
	mm_sl.transform_format = MultiMesh.TRANSFORM_3D
	var sbm := BoxMesh.new()
	sbm.size = Vector3(2.6, 0.12, 0.25)
	mm_sl.mesh = sbm
	var n := 1100
	mm_sl.instance_count = n
	for k in n:
		var s := k * 0.7 - 40.0
		var d := track_dir(s)
		mm_sl.set_instance_transform(k, Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.z)), track(s) + Vector3(0, -0.45, 0)))
	var ms := MultiMeshInstance3D.new()
	ms.multimesh = mm_sl
	ms.material_override = HdMat.surf("beam", Color(0.2, 0.15, 0.11), {"scale": 1.2})
	add_child(ms)
	# Schienen + Schotterbett als Segmente
	var mm_r := MultiMesh.new()
	mm_r.transform_format = MultiMesh.TRANSFORM_3D
	var rbm := BoxMesh.new()
	rbm.size = Vector3(0.09, 0.14, 4.05)
	mm_r.mesh = rbm
	var mm_b := MultiMesh.new()
	mm_b.transform_format = MultiMesh.TRANSFORM_3D
	var bbm := BoxMesh.new()
	bbm.size = Vector3(4.6, 0.5, 4.1)
	mm_b.mesh = bbm
	var seg := 200
	mm_r.instance_count = seg * 2
	mm_b.instance_count = seg
	for k in seg:
		var s := k * 4.0 - 40.0 + 2.0
		var d := track_dir(s)
		var b := Basis(Vector3.UP, atan2(-d.x, -d.z))
		var c := track(s)
		mm_b.set_instance_transform(k, Transform3D(b, c + Vector3(0, -0.75, 0)))
		for sd in 2:
			mm_r.set_instance_transform(k * 2 + sd, Transform3D(b, c + b.x * (0.72 if sd == 0 else -0.72) + Vector3(0, -0.33, 0)))
	var mr := MultiMeshInstance3D.new()
	mr.multimesh = mm_r
	mr.material_override = steel
	add_child(mr)
	var mb := MultiMeshInstance3D.new()
	mb.multimesh = mm_b
	mb.material_override = HdMat.surf("gravel", Color(0.32, 0.29, 0.26), {"normal_strength": 1.8})
	add_child(mb)

func _trees(noise: FastNoiseLite) -> void:
	var xs := []
	var tries := 0
	while xs.size() < 1700 and tries < 9000:
		tries += 1
		var z := rng.randf_range(80.0, -760.0)
		var x := rng.randf_range(-520.0, 520.0)
		var off := absf(x - A * sin(-z / R))
		if off < 14.0:
			continue
		# Waldstücke statt gleichmäßiger Verteilung
		if noise.get_noise_2d(x * 2.0 + 300.0, z * 2.0) < -0.05:
			continue
		var h := height(x, z, noise)
		if h > 40.0:
			continue
		xs.append(Vector3(x, h, z))
	# in Feldern zu 80 m: weit entfernte Felder nehmen automatisch einfachere Modelle
	var cells := {}
	for i in xs.size():
		var p: Vector3 = xs[i]
		var off := absf(p.x - A * sin(-p.z / R))
		var kind := "Tanne_%s" % "ABC"[rng.randi() % 3]
		if off < 60.0 and rng.randf() < 0.22:
			kind = "Baum_%s" % "AB"[rng.randi() % 2]
		var k := [kind, floori(p.x / 80.0), floori(p.z / 80.0)]
		if not cells.has(k):
			cells[k] = []
		var sc := rng.randf_range(0.7, 1.35)
		(cells[k] as Array).append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc * rng.randf_range(0.9, 1.2), sc)), p - Vector3(0, 0.3, 0)))
	for k in cells:
		var near: bool = absf(k[1] * 80.0 + 40.0 - A * sin(-(k[2] * 80.0 + 40.0) / R)) < 160.0
		add_child(HdPlants.many(k[0], cells[k], {}, near))
	# Büsche und Felsen entlang der Strecke
	var bush := []
	for i in 340:
		var z := rng.randf_range(80.0, -740.0)
		var x := A * sin(-z / R) + (1.0 if i % 2 else -1.0) * rng.randf_range(7.0, 30.0)
		var p := Vector3(x, height(x, z, noise) - 0.15, z)
		if i % 4 == 0:
			var f := HdProps.make("Fels_%s" % "ABCD"[i / 4 % 4], p, rng.randf() * TAU, { "scale": rng.randf_range(0.8, 3.2) })
			f.visibility_range_end = 260.0
			add_child(f)
		else:
			bush.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 1.6)), p))
	add_child(HdPlants.many("Busch_A", bush))
	# Gras am Bahndamm
	var gr := {}
	for i in 26000:
		var z := rng.randf_range(60.0, -560.0)
		var x := A * sin(-z / R) + (1.0 if i % 2 else -1.0) * (4.2 + 22.0 * pow(rng.randf(), 1.6))
		var c := floori(z / 40.0)
		if not gr.has(c):
			gr[c] = []
		(gr[c] as Array).append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.5, 1.3)), Vector3(x, height(x, z, noise) - 0.05, z)))
	for c in gr:
		var n := HdPlants.many("Gras", gr[c], {"bright": 0.36, "tint": Color(1.0, 0.88, 0.6)}, false)
		n.visibility_range_end = 110.0
		n.visibility_range_end_margin = 15.0
		n.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		add_child(n)

# zerklüftete Berge als ein Netz: Ringgebirge aus Rauschen
func _mountains() -> void:
	var n := FastNoiseLite.new()
	n.seed = 21
	n.frequency = 0.0032
	n.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	n.fractal_octaves = 5
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var C := Vector3(-50, 0, -400)
	var na := 220
	var nr := 26
	for i in na + 1:
		for j in nr + 1:
			var a := TAU * i / na
			var r := 560.0 + 720.0 * j / nr
			var p := C + Vector3(sin(a) * r, 0, cos(a) * r)
			var env := sin(PI * clampf((r - 560.0) / 720.0, 0.0, 1.0))
			# nach vorne (Richtung Schloss) flacher, damit der See offen bleibt
			var open := smoothstep(0.35, 0.75, absf(angle_difference(a, PI)))
			var qa := Vector3(sin(a) * r, 0, cos(a) * r)
			p.y = -14.0 + env * (40.0 + 230.0 * pow(clampf(n.get_noise_2d(qa.x, qa.z) * 0.5 + 0.5, 0.0, 1.0), 1.7)) * lerpf(0.4, 1.0, open)
			tool.set_color(Color.BLACK)
			tool.add_vertex(p)
	for i in na:
		for j in nr:
			var q := i * (nr + 1) + j
			for v in [q, q + 1, q + nr + 2, q, q + nr + 2, q + nr + 1]:
				tool.add_index(v)
	tool.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = tool.commit()
	mi.material_override = HdMat.terrain(Color(0.17, 0.2, 0.11), Color(0.24, 0.22, 0.14), Color(0.27, 0.26, 0.28), Color(0.25, 0.22, 0.18), { "schnee_y": 150.0, "steil": 0.86, "fels_scale": 0.012 })
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

# Schloss in der Ferne: dunkle Silhouette auf einem Felsen, warme Fenster
func _castle() -> void:
	castle_root = Node3D.new()
	add_child(castle_root)
	castle_root.position = Vector3(-150, 0, -1080)
	# Felskuppe
	var n := FastNoiseLite.new()
	n.seed = 3
	n.frequency = 0.02
	n.fractal_octaves = 5
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var na := 72
	var nr := 24
	for i in na + 1:
		for j in nr + 1:
			var a := TAU * i / na
			var k := float(j) / nr
			var r := lerpf(0.0, 150.0, k)
			var h := 47.0 * (1.0 - smoothstep(0.34, 1.0, k + n.get_noise_2d(cos(a) * r, sin(a) * r) * 0.22 * smoothstep(0.3, 0.5, k))) - 22.0 * smoothstep(0.8, 1.0, k)
			tool.set_color(Color.BLACK)
			tool.add_vertex(Vector3(sin(a) * r, h, cos(a) * r))
	for i in na:
		for j in nr:
			var q := i * (nr + 1) + j
			for v in [q, q + nr + 2, q + 1, q, q + nr + 1, q + nr + 2]:
				tool.add_index(v)
	tool.generate_normals()
	var hill := MeshInstance3D.new()
	hill.mesh = tool.commit()
	hill.material_override = HdMat.terrain(Color(0.14, 0.18, 0.09), Color(0.22, 0.2, 0.12), Color(0.24, 0.22, 0.22), Color(0.2, 0.17, 0.13), { "fels_scale": 0.03 })
	castle_root.add_child(hill)
	var top := Vector3(0, 46, 0)
	castle_root.add_child(HdProps.make("Schloss_Fern", top, 0.0, { "scale": 1.85 }))
	var fir := []
	for i in 260:
		var a := rng.randf() * TAU
		var r := rng.randf_range(64.0, 128.0)
		var k := r / 150.0
		var h := 47.0 * (1.0 - smoothstep(0.34, 1.0, k + n.get_noise_2d(cos(a) * r, sin(a) * r) * 0.22 * smoothstep(0.3, 0.5, k))) - 22.0 * smoothstep(0.8, 1.0, k)
		fir.append(Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * rng.randf_range(0.7, 1.1)), Vector3(sin(a) * r, h - 1.0, cos(a) * r)))
	castle_root.add_child(HdPlants.many("Tanne_B", fir, {}, false))
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.7, 0.4)
	l.light_energy = 3.0
	l.omni_range = 120.0
	l.position = top + Vector3(0, 30, 50)
	castle_root.add_child(l)

func _train() -> void:
	var specs := [["loco", 8.25], ["car", 0.0], ["car", 0.0], ["car", 0.0], ["car", 0.0]]
	var off := 0.0
	for i in specs.size():
		var holder := Node3D.new()
		add_child(holder)
		st.root = holder
		var ext: Node3D
		var L: float
		if specs[i][0] == "loco":
			L = 16.5
			st.locomotive(0.0, 8.25)
			ext = holder
		else:
			L = CAR_L
			st.carriage(0.0, L / 2.0, -L / 2.0, true)
			ext = Node3D.new()      # alles vom Wagen zusammenfassen (Modell, Schrift), damit es im Abteil unsichtbar werden kann
			for ch in holder.get_children():
				holder.remove_child(ch)
				ext.add_child(ch)
			holder.add_child(ext)
		cars.append({ "holder": holder, "off": off + L / 2.0, "ext": ext })
		off += L + 1.1
	st.root = self
	for e in st.steam_emitters:
		e.amount_ratio = 1.0

# Abteil im 2. Wagen: Holzvertäfelung, zwei Sitzbänke, Gepäcknetz, Fenster (x+) mit echtem Blick nach draußen
func _compartment() -> void:
	var holder: Node3D = cars[2].holder
	compartment = Node3D.new()
	holder.add_child(compartment)
	compartment.position = Vector3(0, 0.22, 2.0)
	var wood: Material = HdProps.material("Holz")
	var panel: Material = HdProps.material("Holz_Zug")
	var plush: Material = HdProps.material("Stoff_Rot")
	var brass: Material = HdProps.material("Messing")
	var c := compartment
	st.box(Vector3(0, -0.05, 0), Vector3(2.7, 0.1, 2.9), wood, false, c)                 # Boden
	st.box(Vector3(0, 2.45, 0), Vector3(2.7, 0.1, 2.9), HdMat.surf("plaster", Color(0.72, 0.64, 0.48), {"local_space": true, "grime": 0.0}), false, c)   # Decke
	st.box(Vector3(0, 1.2, 1.45), Vector3(2.7, 2.5, 0.1), panel, false, c)              # Stirnwände
	st.box(Vector3(0, 1.2, -1.45), Vector3(2.7, 2.5, 0.1), panel, false, c)
	# Fensterwand (x+) mit Öffnung y 1.0..2.0, z -0.75..0.75
	st.box(Vector3(1.35, 0.5, 0), Vector3(0.1, 1.0, 2.9), panel, false, c)
	st.box(Vector3(1.35, 2.25, 0), Vector3(0.1, 0.5, 2.9), panel, false, c)
	st.box(Vector3(1.35, 1.5, 1.1), Vector3(0.1, 1.0, 0.7), panel, false, c)
	st.box(Vector3(1.35, 1.5, -1.1), Vector3(0.1, 1.0, 0.7), panel, false, c)
	for y in [1.0, 2.0]:
		st.box(Vector3(1.29, y, 0), Vector3(0.1, 0.07, 1.62), panel, false, c)
		st.box(Vector3(1.25, y, 0), Vector3(0.03, 0.025, 1.5), brass, false, c)
	for z in [-0.77, 0.0, 0.77]:
		st.box(Vector3(1.29, 1.5, z), Vector3(0.09, 1.0, 0.07 if z != 0.0 else 0.035), panel, false, c)
	# Kassetten, Leisten und Vorhänge
	for sd in [-1.0, 1.0]:
		for k in 4:
			st.box(Vector3(-0.98 + k * 0.65, 1.68, sd * 1.392), Vector3(0.56, 0.5, 0.02), HdProps.material("Holz"), false, c)
			st.box(Vector3(-0.98 + k * 0.65, 1.68, sd * 1.378), Vector3(0.42, 0.36, 0.015), panel, false, c)
			if k in [1, 2]:                # gerahmte Landschaft über der Lehne
				st.box(Vector3(-0.98 + k * 0.65, 1.68, sd * 1.374), Vector3(0.44, 0.38, 0.016), brass, false, c)
				var bild := MeshInstance3D.new()
				var bq := QuadMesh.new()
				bq.size = Vector2(0.4, 0.34)
				bild.mesh = bq
				var bm := StandardMaterial3D.new()
				bm.albedo_texture = load("res://assets/bilder/abteil_%d.jpg" % ((k + (1 if sd > 0.0 else 0)) % 2))
				bm.roughness = 0.45
				bild.material_override = bm
				bild.position = Vector3(-0.98 + k * 0.65, 1.68, sd * 1.365)
				bild.rotation.y = PI if sd > 0.0 else 0.0
				c.add_child(bild)
		st.box(Vector3(0, 2.36, sd * 1.37), Vector3(2.7, 0.08, 0.08), brass, false, c)
		for k in 7:
			var fold := st.cyl(Vector3(1.24 - 0.012 * (k % 2), 1.5, sd * (0.6 + k * 0.042)), 0.03, 1.08, plush, "y", c, 0.024, 10)
			fold.rotation.x = sd * 0.02 * (k - 3)
	st.cyl(Vector3(1.22, 2.06, 0), 0.012, 1.9, brass, "z", c, -1.0, 10)
	# Gangseite (x-) mit Schiebetür und Glas
	st.box(Vector3(-1.35, 1.2, 0), Vector3(0.1, 2.5, 2.9), panel, false, c)
	st.box(Vector3(-1.29, 1.05, 0.0), Vector3(0.03, 2.0, 0.95), HdProps.material("Holz"), false, c)
	st.box(Vector3(-1.265, 1.45, 0.0), Vector3(0.02, 0.8, 0.66), st.col_mat(Color(0.08, 0.075, 0.07), 0.08, 0.2, Color(0.6, 0.38, 0.18), 0.25), false, c)
	st.box(Vector3(-1.25, 1.0, 0.38), Vector3(0.03, 0.16, 0.03), brass, false, c)
	# Bänke
	for sd in [-1.0, 1.0]:
		st.box(Vector3(0, 0.22, sd * 1.05), Vector3(2.5, 0.44, 0.55), panel, false, c)
		st.box(Vector3(0, 0.48, sd * 1.05), Vector3(2.5, 0.1, 0.55), plush, false, c)
		for k in 4:
			var px := -0.94 + k * 0.625
			var bk := st.box(Vector3(px, 0.95, sd * 1.32), Vector3(0.615, 0.9, 0.16), plush, false, c)
			bk.mesh = HdMat.box(Vector3(0.615, 0.9, 0.16), 0.035)
			var se := st.box(Vector3(px, 0.5, sd * 1.04), Vector3(0.615, 0.13, 0.6), plush, false, c)
			se.mesh = HdMat.box(Vector3(0.615, 0.13, 0.6), 0.04)
			for q in 4:
				st.cyl(Vector3(px + (-0.14 if q % 2 else 0.14), 0.78 + 0.3 * (q / 2), sd * 1.238), 0.014, 0.012, brass, "z", c, -1.0, 10)
		# Gepäcknetz mit Koffern
		for k in 7:
			st.cyl(Vector3(0, 2.03, sd * (0.94 + k * 0.07)), 0.007, 2.6, brass, "x", c, -1.0, 8)
		for x in [-1.2, -0.4, 0.4, 1.2]:
			st.cyl(Vector3(x, 2.03, sd * 1.15), 0.009, 0.45, brass, "z", c, -1.0, 8)
		c.add_child(HdProps.make("Koffer", Vector3(-0.5 + sd * 0.2, 2.045, sd * 1.15), 0.0, { "size": Vector3(0.7, 0.24, 0.38) }))
		c.add_child(HdProps.make("Koffer_B", Vector3(0.55, 2.045, sd * 1.15), 0.0, { "size": Vector3(0.52, 0.2, 0.34) }))
	st.box(Vector3(0.95, 0.85, 0), Vector3(0.6, 0.05, 0.45), wood, false, c)               # Klapptischchen am Fenster
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.78, 0.5)
	lamp.light_energy = 1.4
	lamp.omni_range = 4.5
	lamp.position = Vector3(0, 2.2, 0)
	c.add_child(lamp)
	st.cyl(Vector3(0, 2.385, 0), 0.16, 0.03, brass, "y", c, -1.0, 24)
	st.cyl(Vector3(0, 2.32, 0), 0.09, 0.1, HdProps.material("Lampe"), "y", c, 0.13, 24)
	# Katzenkorb neben Filch
	c.add_child(HdProps.make("Katzenkorb", Vector3(0.0, 0.565, 1.05), 0.0, { "scale": 0.86 }))
	_zeitung(c, Vector3(0.75, 0.68, 0.765))
	var cat: Node3D = HD.norris()
	c.add_child(cat)
	cat.position = Vector3(0.74, 0.655, -0.71)     # der Korb bleibt leer: sie liegt auf McGonagalls Umhang (Beine im Schoß versunken)
	cat.rotation.y = 1.3
	var ca := CatHD.new(cat)
	ca.crouch = 1.0
	ca.animate(0.0, 0.016, 0.0)
	puppets.cat = cat
	puppets.cat_anim = ca
	# Figuren: Filch am Fenster, gegenüber drei Lehrer
	var seats := [["filch", Vector3(0.75, 0, 1.08), PI, "filch"], ["g_mcgonagall", Vector3(0.75, 0, -1.0), 0.0, "adult"],
		["g_snape", Vector3(0.0, 0, -1.0), 0.0, "adult"], ["g_quirrell", Vector3(-0.75, 0, -1.0), 0.0, "adult"]]
	for sdef in seats:
		var n: Npc = g.make_npc(sdef[0], Vector3.ZERO, 0.0, sdef[3])
		n.ground = Callable()
		n.reparent(c, false)
		n.position = sdef[1]
		n.face(sdef[2])
		n.rig.sit = 1.0
		n.rig.seat_h = 0.53
		n.rig.idle_type = ""
		n.look_range = 0.0
		puppets[sdef[0]] = n
	# Abteil: keine Sonnenschatten (die „schwimmen“ bei fahrendem, schaukelndem Wagen) – Licht kommt von der Lampe
	for mi in c.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# Tagesprophet, aufgeschlagen über den Knien: hängt links, rechts und vorn über
func _zeitung(c: Node3D, p: Vector3) -> void:
	var sf := SurfaceTool.new()
	sf.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 28
	var nz := 18
	for j in nz + 1:
		for i in nx + 1:
			var u := float(i) / nx
			var v := float(j) / nz
			var x := (u - 0.5) * 0.62
			var z := (v - 0.5) * 0.44
			var y := -1.3 * pow(maxf(0.0, absf(x) - 0.17), 1.4)                  # Seiten hängen
			y -= 1.6 * pow(maxf(0.0, -z - 0.08), 1.4)                           # Vorderkante fällt über die Knie
			y += 0.014 * cos(x * 21.0) - 0.012 * exp(-x * x * 900.0) + 0.05 * maxf(0.0, z)
			sf.set_uv(Vector2(1.0 - u, 1.0 - v))
			sf.add_vertex(Vector3(x, y, z))
	for j in nz:
		for i in nx:
			var k := j * (nx + 1) + i
			for q in [k, k + nx + 1, k + 1, k + 1, k + nx + 1, k + nx + 2]:
				sf.add_index(q)
	sf.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = sf.commit()
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/bilder/tagesprophet.jpg")
	m.roughness = 0.92
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	mi.position = p
	c.add_child(mi)

func _place_train() -> void:
	for cdef in cars:
		var s: float = s_head - cdef.off
		var d := track_dir(s)
		var h: Node3D = cdef.holder
		h.global_position = global_position + track(s) + Vector3(0, 0.55, 0)
		h.rotation = Vector3(0, atan2(-d.x, -d.z), 0)
		# leichtes Schaukeln
		h.rotation.z = sin(s * 0.35 + cdef.off) * 0.004

func _process(dt: float) -> void:
	s_head += SPEED * minf(dt, 0.05)
	_place_train()
	if not cam_req.is_empty():
		var tf: Transform3D = compartment.global_transform
		g.cine_shot(tf * (cam_req[0] as Vector3), tf * (cam_req[1] as Vector3), cam_req[2])
	if puppets.has("cat_anim"):
		puppets.cat_anim.animate(0.0, dt, Time.get_ticks_msec() / 1000.0)

# --------------- Kameraführung ---------------
func cam_local(p: Vector3, look: Vector3, fov := 55.0) -> void:
	cam_req = [p, look, fov]
	var tf: Transform3D = compartment.global_transform
	g.cine_shot(tf * p, tf * look, fov)

func cam_move_local(p0: Vector3, l0: Vector3, p1: Vector3, l1: Vector3, sec: float, fov0 := 55.0, fov1 := 55.0, on_k := Callable()) -> void:
	var k := 0.0
	while k < 1.0 and not g.cine_skip:
		k = minf(1.0, k + minf(get_process_delta_time(), 0.05) / sec)
		var e := smoothstep(0.0, 1.0, k)
		cam_local(p0.lerp(p1, e), l0.lerp(l1, e), lerpf(fov0, fov1, e))
		if on_k.is_valid():
			on_k.call(e)
		await get_tree().process_frame

func hold_local(p: Vector3, look: Vector3, sec: float, fov := 55.0) -> void:
	var end: float = g.t + sec
	while g.t < end and not g.cine_skip:
		cam_local(p, look, fov)
		await get_tree().process_frame

func _line(who: String, text: String, sec: float) -> void:
	if puppets.has(who) and is_instance_valid(puppets[who]):
		(puppets[who] as Npc).say_bubble(text, sec)

func play() -> void:
	g.cine_begin()
	cars[2].ext.visible = false     # Wagen von außen ausblenden, solange wir im Abteil sind
	# im Abteil: Sonne gedämpft (Wände werfen hier keine Schatten), Lampe trägt das Licht
	sun_e = g.sun.light_energy
	g.sun.light_energy = sun_e * 0.25
	# 1) im Abteil: kurz – Schuss/Gegenschuss
	const NAMES := { "trolley": "Vom Gang", "filch": "Filch", "g_mcgonagall": "McGonagall", "g_snape": "Snape", "g_quirrell": "Quirrell" }
	var shots := {
		"teachers": [Vector3(0.50, 1.52, 0.52), Vector3(0.28, 0.90, -1.0), 60.0],
		"filch": [Vector3(0.1, 1.5, -0.55), Vector3(0.55, 1.05, 1.05), 58.0],
	}
	var talk := func(lines: Array) -> void:
		for ln in lines:
			if g.cine_skip:
				return
			var vlen: float = g.audio.speak(ln[0], ln[1])
			var dur: float = maxf(ln[2], vlen + 0.3)
			g.ui.subtitle(NAMES.get(ln[0], ""), ln[1], dur)
			var shot: Array = shots[ln[3]]
			var end: float = g.t + dur
			while g.t < end and not g.cine_skip:
				cam_local(shot[0], shot[1], shot[2])
				await get_tree().process_frame
	await talk.call([
		["g_mcgonagall", "Argus, Ihre Katze sitzt auf meinem Umhang.", 2.4, "teachers"],
		["filch", "Mrs. Norris sitzt, wo sie will.", 2.0, "filch"],
		["trolley", "Wollt ihr Kinder WOAS ZUM NOASCHEN?!", 2.2, "filch"],
	])
	g.ui.subtitle("", "", 0.0)
	# 2) Filch schaut aus dem Fenster – Kamera folgt seinem Blick nach draußen
	await cam_move_local(Vector3(0.1, 1.5, -0.55), Vector3(0.55, 1.05, 1.05), Vector3(0.2, 1.55, 0.55), Vector3(1.4, 1.45, -0.6), 1.4, 58.0, 55.0)
	var shown := { "v": false }
	await cam_move_local(Vector3(0.2, 1.55, 0.55), Vector3(1.4, 1.45, -0.6), Vector3(9.0, 3.4, -2.0), Vector3(0.0, 1.5, -10.0), 2.6, 55.0, 60.0,
		func(e: float):
			if lerpf(0.2, 9.0, e) > 1.42 and not shown.v:      # genau beim Durchqueren des Fensters
				shown.v = true
				cars[2].ext.visible = true
				g.sun.light_energy = sun_e)
	cars[2].ext.visible = true
	g.sun.light_energy = sun_e
	# 3) außen: kurz neben dem Zug her …
	var end1: float = g.t + 2.5
	while g.t < end1 and not g.cine_skip:
		var k: float = 1.0 - (end1 - g.t) / 2.5
		cam_local(Vector3(9.0 + k * 6.0, 3.4 + k * 3.0, -2.0 - k * 6.0), Vector3(0.0, 1.5, -10.0 - k * 14.0), 60.0)
		await get_tree().process_frame
	cam_req = []
	# 4) … dann hinter und über dem Zug: vorne taucht hinter dem See das Schloss auf, der Zug fährt darauf zu
	_castle_ahead()
	var T := 7.0
	var t0: float = g.t
	while g.t < t0 + T and not g.cine_skip:
		var es := end_shot((g.t - t0) / T)
		g.cine_shot(es[0], es[1], es[2])
		await get_tree().process_frame
	await g.cine_wait(0.6)

# Schloss für die Schlusseinstellung vor den Zug setzen (auf einem Felsen hinter dem Hügelland)
var _castle_set := false
func _castle_ahead() -> void:
	if _castle_set:
		return
	_castle_set = true
	castle_root.global_position = global_position + track(s_head + 270.0) + Vector3(-35.0, -8.0, 0.0)

# Schlusseinstellung [Ort, Blick, Winkel] bei Anteil k: hinter und über dem Zug aufs Schloss zu
func end_shot(k: float) -> Array:
	_castle_ahead()
	var castle: Vector3 = castle_root.global_position + Vector3(0, 70, 0)
	var e := smoothstep(0.0, 1.0, k)
	var tail: Vector3 = (cars[4].holder as Node3D).global_position
	var head: Vector3 = (cars[0].holder as Node3D).global_position
	var fwd: Vector3 = (head - tail).normalized()
	var side := fwd.cross(Vector3.UP).normalized()
	return [tail - fwd * lerpf(16.0, 26.0, e) + Vector3.UP * lerpf(5.0, 13.0, e) + side * lerpf(6.0, 2.0, e), head.lerp(castle, lerpf(0.15, 0.9, e)), lerpf(55.0, 40.0, e)]
