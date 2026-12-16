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
	var N := 110
	var x0 := -550.0; var z0 := 120.0; var cs := 10.0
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
				var f := clampf(v.y / 45.0, 0.0, 1.0)
				var c := Color(0.16, 0.22, 0.1).lerp(Color(0.34, 0.31, 0.27), smoothstep(0.55, 0.95, f))
				if v.y < 0.2:
					c = Color(0.25, 0.22, 0.16)
				c = c.darkened(noise.get_noise_2d(v.x * 7.0, v.z * 7.0) * 0.25)
				stool.set_color(c)
				stool.add_vertex(v)
	stool.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = stool.commit()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 1.0
	mi.material_override = m
	add_child(mi)
	# See
	var lake := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(900, 320)
	lake.mesh = pm
	var wm := StandardMaterial3D.new()
	wm.albedo_color = Color(0.08, 0.1, 0.16)
	wm.roughness = 0.05
	wm.metallic = 0.4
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
	ms.material_override = st.col_mat(Color(0.22, 0.16, 0.1), 0.95)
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
	bbm.size = Vector3(4.2, 0.5, 4.1)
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
	mb.material_override = gravel
	add_child(mb)

func _trees(noise: FastNoiseLite) -> void:
	var mm_f := MultiMesh.new()
	mm_f.transform_format = MultiMesh.TRANSFORM_3D
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0; cone.bottom_radius = 2.2; cone.height = 7.0; cone.radial_segments = 7; cone.rings = 1
	mm_f.mesh = cone
	var mm_t := MultiMesh.new()
	mm_t.transform_format = MultiMesh.TRANSFORM_3D
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.18; trunk.bottom_radius = 0.25; trunk.height = 2.0; trunk.radial_segments = 5
	mm_t.mesh = trunk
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
	mm_f.instance_count = xs.size()
	mm_t.instance_count = xs.size()
	for i in xs.size():
		var sc := rng.randf_range(0.7, 1.5)
		var b := Basis().scaled(Vector3(sc, sc * rng.randf_range(0.9, 1.3), sc))
		mm_t.set_instance_transform(i, Transform3D(b, xs[i] + Vector3(0, 1.0 * sc, 0)))
		mm_f.set_instance_transform(i, Transform3D(b.rotated(Vector3.UP, rng.randf() * TAU), xs[i] + Vector3(0, 5.2 * sc, 0)))
	var mf := MultiMeshInstance3D.new()
	mf.multimesh = mm_f
	mf.material_override = st.col_mat(Color(0.07, 0.15, 0.09), 0.95)
	add_child(mf)
	var mt := MultiMeshInstance3D.new()
	mt.multimesh = mm_t
	mt.material_override = st.col_mat(Color(0.2, 0.13, 0.08), 0.95)
	add_child(mt)

func _mountains() -> void:
	var rock := st.col_mat(Color(0.3, 0.29, 0.31), 1.0)
	var snow := st.col_mat(Color(0.85, 0.85, 0.9), 0.8)
	for i in 14:
		var a := rng.randf_range(-PI, PI)
		var c := Vector3(-50, 0, -350) + Vector3(sin(a), 0, cos(a)) * rng.randf_range(650.0, 850.0)
		var h := rng.randf_range(140.0, 260.0)
		var r := h * rng.randf_range(1.1, 1.6)
		st.cyl(c + Vector3(0, h / 2.0 - 10.0, 0), 0.0, h, rock, "y", self, r, 9)
		st.cyl(c + Vector3(0, h - 10.0 - h * 0.12, 0), 0.0, h * 0.24, snow, "y", self, r * 0.24 + 1.0, 9)

# Schloss in der Ferne: dunkle Silhouette auf einem Felsen, warme Fenster
func _castle() -> void:
	var dark := st.col_mat(Color(0.12, 0.12, 0.15), 0.9)
	var roof := st.col_mat(Color(0.08, 0.09, 0.14), 0.8)
	var win := st.col_mat(Color(1, 0.8, 0.45), 0.4, 0.0, Color(1.0, 0.72, 0.35), 4.0)
	castle_root = Node3D.new()
	add_child(castle_root)
	castle_root.position = Vector3(-150, 0, -1080)
	var base := Vector3.ZERO
	st.cyl(base + Vector3(0, 12, 0), 70.0, 70.0, st.col_mat(Color(0.18, 0.17, 0.17), 1.0), "y", castle_root, 120.0, 12)
	var top := base + Vector3(0, 47, 0)
	var parts := [[Vector3(0, 14, 0), Vector3(60, 28, 26)], [Vector3(-28, 22, 8), Vector3(18, 44, 18)], [Vector3(30, 10, -6), Vector3(30, 20, 30)],
		[Vector3(-6, 30, -10), Vector3(22, 30, 14)]]
	for pp in parts:
		st.box(top + pp[0], pp[1], dark, false, castle_root)
	var towers := [[Vector3(-38, 0, 14), 5.0, 62.0], [Vector3(36, 0, 12), 4.0, 46.0], [Vector3(10, 0, -18), 6.0, 70.0], [Vector3(-14, 0, 22), 3.5, 40.0],
		[Vector3(48, 0, -14), 4.5, 38.0], [Vector3(-48, 0, -6), 3.0, 34.0]]
	for tw in towers:
		var p: Vector3 = top + tw[0]
		st.cyl(p + Vector3(0, tw[2] / 2.0, 0), tw[1], tw[2], dark, "y", castle_root, -1.0, 12)
		st.cyl(p + Vector3(0, tw[2] + tw[1] * 1.3, 0), 0.0, tw[1] * 2.6, roof, "y", castle_root, tw[1] * 1.25, 12)
	for i in 70:
		var tw2: Array = towers[i % towers.size()] if i < 24 else []
		var p2: Vector3
		if tw2.is_empty():
			var pp2: Array = parts[i % parts.size()]
			var hb: Vector3 = pp2[1] / 2.0
			p2 = top + pp2[0] + Vector3(rng.randf_range(-hb.x, hb.x), rng.randf_range(-hb.y * 0.7, hb.y * 0.8), hb.z + 0.2)
		else:
			p2 = top + tw2[0] + Vector3(0, rng.randf_range(4.0, tw2[2] - 4.0), tw2[1] + 0.1)
		st.box(p2, Vector3(1.2, 2.2, 0.2), win, false, castle_root)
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
			ext = holder.get_child(holder.get_child_count() - 1)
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
	var wood: Material = st.M.wood
	var panel := st.col_mat(Color(0.33, 0.2, 0.12), 0.6)
	var plush := st.col_mat(Color(0.45, 0.08, 0.1), 0.95)
	var brass: Material = st.M.gold
	var c := compartment
	st.box(Vector3(0, -0.05, 0), Vector3(2.7, 0.1, 2.9), wood, false, c)                 # Boden
	st.box(Vector3(0, 2.45, 0), Vector3(2.7, 0.1, 2.9), st.col_mat(Color(0.85, 0.78, 0.62), 0.8), false, c)   # Decke
	st.box(Vector3(0, 1.2, 1.45), Vector3(2.7, 2.5, 0.1), panel, false, c)              # Stirnwände
	st.box(Vector3(0, 1.2, -1.45), Vector3(2.7, 2.5, 0.1), panel, false, c)
	# Fensterwand (x+) mit Öffnung y 1.0..2.0, z -0.75..0.75
	st.box(Vector3(1.35, 0.5, 0), Vector3(0.1, 1.0, 2.9), panel, false, c)
	st.box(Vector3(1.35, 2.25, 0), Vector3(0.1, 0.5, 2.9), panel, false, c)
	st.box(Vector3(1.35, 1.5, 1.1), Vector3(0.1, 1.0, 0.7), panel, false, c)
	st.box(Vector3(1.35, 1.5, -1.1), Vector3(0.1, 1.0, 0.7), panel, false, c)
	st.box(Vector3(1.3, 1.0, 0), Vector3(0.12, 0.06, 1.6), brass, false, c)
	st.box(Vector3(1.3, 2.0, 0), Vector3(0.12, 0.06, 1.6), brass, false, c)
	# Gangseite (x-) mit Schiebetür und Glas
	st.box(Vector3(-1.35, 1.2, 0), Vector3(0.1, 2.5, 2.9), panel, false, c)
	st.box(Vector3(-1.29, 1.55, 0.35), Vector3(0.02, 0.8, 0.6), st.col_mat(Color(0.2, 0.24, 0.26), 0.1, 0.3), false, c)
	# Bänke
	for sd in [-1.0, 1.0]:
		st.box(Vector3(0, 0.22, sd * 1.05), Vector3(2.5, 0.44, 0.55), panel, false, c)
		st.box(Vector3(0, 0.48, sd * 1.05), Vector3(2.5, 0.1, 0.55), plush, false, c)
		st.box(Vector3(0, 0.95, sd * 1.32), Vector3(2.5, 0.9, 0.14), plush, false, c)
		# Gepäcknetz mit Koffern
		st.box(Vector3(0, 2.05, sd * 1.15), Vector3(2.5, 0.04, 0.45), brass, false, c)
		st.box(Vector3(-0.5 + sd * 0.2, 2.2, sd * 1.15), Vector3(0.7, 0.28, 0.4), st.M.leather, false, c)
	st.box(Vector3(0.95, 0.85, 0), Vector3(0.6, 0.05, 0.45), wood, false, c)               # Klapptischchen am Fenster
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.78, 0.5)
	lamp.light_energy = 1.4
	lamp.omni_range = 4.5
	lamp.position = Vector3(0, 2.2, 0)
	c.add_child(lamp)
	st.cyl(Vector3(0, 2.36, 0), 0.16, 0.12, st.M.lamp, "y", c)
	# Katzenkorb neben Filch
	var basket := st.col_mat(Color(0.55, 0.42, 0.24), 0.9)
	st.cyl(Vector3(0.0, 0.62, 1.05), 0.32, 0.22, basket, "y", c, -1.0, 14)
	st.cyl(Vector3(0.0, 0.7, 1.05), 0.27, 0.08, st.col_mat(Color(0.5, 0.15, 0.2), 0.95), "y", c, -1.0, 14)
	var cat: Node3D = load("res://models/cat.glb").instantiate()
	CatAnim.restyle(cat)
	c.add_child(cat)
	cat.position = Vector3(0.0, 0.6, 1.02)     # tief im Korb: sieht aus, als läge sie eingerollt darin
	cat.rotation.y = -2.4
	cat.scale = Vector3(1.0, 0.8, 1.0)
	var ca := CatAnim.new(cat)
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
		"teachers": [Vector3(1.18, 1.85, 0.1), Vector3(-0.2, 1.0, -1.05), 62.0],
		"filch": [Vector3(0.15, 1.45, -1.32), Vector3(0.45, 1.05, 1.05), 58.0],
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
	await cam_move_local(Vector3(0.15, 1.45, -1.32), Vector3(0.45, 1.05, 1.05), Vector3(0.2, 1.55, 0.55), Vector3(1.4, 1.45, -0.6), 1.4, 58.0, 55.0)
	var shown := { "v": false }
	await cam_move_local(Vector3(0.2, 1.55, 0.55), Vector3(1.4, 1.45, -0.6), Vector3(9.0, 3.4, -2.0), Vector3(0.0, 1.5, -10.0), 2.6, 55.0, 60.0,
		func(e: float):
			if e > 0.35 and not shown.v:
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
	# Schloss für die Schlusseinstellung vor den Zug setzen (auf einem Felsen hinter dem Hügelland)
	var ahead := s_head + 270.0
	castle_root.global_position = global_position + track(ahead) + Vector3(-35.0, -8.0, 0.0)
	for mi in castle_root.find_children("*", "MeshInstance3D", true, false):
		var mm = (mi as MeshInstance3D).material_override if (mi as MeshInstance3D).material_override else (mi as MeshInstance3D).mesh.surface_get_material(0)
		if mm is BaseMaterial3D:
			var m2: BaseMaterial3D = (mm as BaseMaterial3D).duplicate()
			m2.disable_fog = true
			(mi as MeshInstance3D).material_override = m2
	var castle: Vector3 = castle_root.global_position + Vector3(0, 70, 0)
	var T := 7.0
	var t0: float = g.t
	while g.t < t0 + T and not g.cine_skip:
		var k: float = (g.t - t0) / T
		var e := smoothstep(0.0, 1.0, k)
		var tail: Vector3 = (cars[4].holder as Node3D).global_position
		var head: Vector3 = (cars[0].holder as Node3D).global_position
		var fwd: Vector3 = (head - tail).normalized()
		var side := fwd.cross(Vector3.UP).normalized()
		var cp: Vector3 = tail - fwd * lerpf(16.0, 26.0, e) + Vector3.UP * lerpf(5.0, 13.0, e) + side * lerpf(6.0, 2.0, e)
		var look: Vector3 = head.lerp(castle, lerpf(0.15, 0.9, e))
		g.cine_shot(cp, look, lerpf(55.0, 40.0, e))
		await get_tree().process_frame
	await g.cine_wait(0.6)
