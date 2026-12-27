# Das Seebad „Klamm-on-Sea“ (Bonusgeschichte „Urlaub“): Promenade, Pensionen, Strand, Meer, Seebrücke mit Pavillon, Leuchtturm.
# Norden (−z) ist das Meer. Promenade auf 0, der Strand fällt von −1,4 am Fuß der Mauer bis unter den Meeresspiegel (−2,6 bei z = −29).
class_name Seebad
extends Station

const MAUER := -6.5
const UFER := -29.0
const SPIEGEL := -2.6
const GEFAELLE := 0.0533333
const RAND := 42.0             # begehbar von −RAND bis RAND
const TREPPEN := [-16.0, 16.0]
const BR_ENDE := -66.5         # hier beginnt die Plattform mit dem Pavillon
const PAV := Vector3(0, 0, -70.5)
const HAEUSER := [
	["Pension Meeresrauschen", Color(0.62, 0.55, 0.40)], ["Hotel Bellevue (Hofseite)", Color(0.45, 0.55, 0.58)], ["Pension Sturmflut", Color(0.66, 0.62, 0.54)],
	["Haus Sandfloh", Color(0.62, 0.42, 0.38)], ["Pension Möwenblick", Color(0.68, 0.64, 0.52)], ["Strandhotel Ebbe", Color(0.42, 0.52, 0.46)],
	["Pension Zugluft", Color(0.64, 0.52, 0.36)], ["Haus Kurtaxe", Color(0.56, 0.52, 0.60)], ["Pension Ende der Welt", Color(0.60, 0.60, 0.58)]]
const FARBEN := [Color(0.13, 0.33, 0.42), Color(0.48, 0.10, 0.08), Color(0.50, 0.36, 0.08), Color(0.12, 0.32, 0.20), Color(0.42, 0.20, 0.32), Color(0.10, 0.20, 0.40)]
const LIEGEN := [Vector3(8.0, 0, -17.0), Vector3(10.6, 0, -17.5), Vector3(13.2, 0, -16.9), Vector3(21.0, 0, -17.4), Vector3(23.6, 0, -16.8), Vector3(26.2, 0, -17.3)]

var liegen: Array = []         # Handtücher auf den Liegen (Node3D)
var licht: Array = []          # Laternen, abends an
var fenster: Array = []        # Scheiben der Pensionen, abends teils erleuchtet

static func strand_y(x: float, z: float) -> float:
	var y := SPIEGEL + (z - UFER) * GEFAELLE
	var k := smoothstep(-25.0, -18.0, z) * smoothstep(MAUER, MAUER - 1.5, z)
	return y + k * (0.09 * sin(x * 0.31 + z * 0.22) + 0.06 * sin(x * 0.83 - z * 0.47 + 1.7) + 0.03 * sin(x * 1.9 + z * 1.3))

func build(parent: Node3D) -> void:
	root = Node3D.new()
	root.name = "Seebad"
	parent.add_child(root)
	_boden()
	_meer()
	_bruecke()
	_haeuser()
	_strandkram()
	_promenade()
	_leuchtturm()
	spots.start = Vector3(-1.5, 0, 0.6)
	spots.pavillon = PAV

# ---------------- Boden ----------------
func _boden() -> void:
	var platte := hd("flag", Color(0.42, 0.39, 0.34))
	var stein := hd("block", Color(0.38, 0.35, 0.30), {"scale": 0.7})
	var trim := hd("trim", Color(0.46, 0.43, 0.37))
	box(Vector3(0, -1.5, -1.6), Vector3(180, 3.0, 9.8), platte)                       # Promenade z −6,5 … 3,3
	box(Vector3(0, -1.5, 23.3), Vector3(180, 2.96, 40), hd("grass", Color(0.2, 0.26, 0.11)), false)
	# Mauer zum Strand mit Abdeckplatte, offen an den Treppen
	box(Vector3(0, -2.0, MAUER - 0.12), Vector3(180, 3.9, 0.24), stein, false)
	var x0 := -90.0
	for t in TREPPEN + [90.0]:
		var x1: float = t - 1.6 if t < 80.0 else 90.0
		if x0 < 0.0 and x1 > 0.0:            # Lücke für die Brücke
			box(Vector3((x0 - 3.0) / 2.0, 0.04, MAUER + 0.02), Vector3(-3.0 - x0, 0.14, 0.56), trim, false)
			box(Vector3((x1 + 3.0) / 2.0, 0.04, MAUER + 0.02), Vector3(x1 - 3.0, 0.14, 0.56), trim, false)
		else:
			box(Vector3((x0 + x1) / 2.0, 0.04, MAUER + 0.02), Vector3(x1 - x0, 0.14, 0.56), trim, false)
		x0 = t + 1.6
	# Strand als Gitter
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := 150
	var nz := 48
	for j in nz + 1:
		for i in nx + 1:
			var x := lerpf(-90.0, 90.0, float(i) / nx)
			var z := lerpf(MAUER, -54.0, pow(float(j) / nz, 1.25))
			st.set_uv(Vector2(x, z))
			st.add_vertex(Vector3(x, strand_y(x, z), z))
	for j in nz:
		for i in nx:
			var a := j * (nx + 1) + i
			for k in [a, a + nx + 1, a + 1, a + 1, a + nx + 1, a + nx + 2]:
				st.add_index(k)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/sand.gdshader")
	mi.material_override = m
	root.add_child(mi)
	var sb := StaticBody3D.new()
	sb.collision_layer = 5
	var cs := CollisionShape3D.new()
	cs.shape = mi.mesh.create_trimesh_shape()
	(cs.shape as ConcavePolygonShape3D).backface_collision = true
	sb.add_child(cs)
	root.add_child(sb)
	# Treppen: acht Stufen nach unten, unsichtbare Rampe darüber
	for t in TREPPEN:
		for i in 8:
			box(Vector3(t, -0.19 * (i + 1) - 1.0, MAUER - 0.18 - i * 0.36), Vector3(3.2, 2.0, 0.36), stein if i % 2 else trim, false)
		for s in [-1.0, 1.0]:
			box(Vector3(t + s * 1.72, -1.05, MAUER - 1.55), Vector3(0.24, 1.9, 3.1), stein, false)
			add_collider(Vector3(t + s * 1.72, -0.6, MAUER - 1.55), Vector3(0.24, 2.8, 3.1))
		var r := add_collider(Vector3(t, -0.93, MAUER - 1.42), Vector3(3.2, 0.2, 3.4))
		r.rotation.x = -atan2(1.62, 2.9)
	# Rand der Welt: seitlich, hinter dem Wasser, zwischen den Häusern
	for s in [-1.0, 1.0]:
		add_collider(Vector3(s * (RAND + 0.5), 1.0, -20), Vector3(1.0, 8.0, 60))
	for s in [-1.0, 1.0]:
		add_collider(Vector3(s * 24.0, 0, UFER - 2.6), Vector3(41.6, 8.0, 0.6))
	add_collider(Vector3(0, -2.5, UFER - 2.6), Vector3(6.6, 3.0, 0.6))
	add_collider(Vector3(0, 2.0, 3.8), Vector3(180, 6.0, 1.0))
	# Mauerkante als Geländer: nicht versehentlich hinunterlaufen (Katze darf springen)
	for g in [[-RAND - 1.0, -17.6], [-14.4, -3.0], [3.0, 14.4], [17.6, RAND + 1.0]]:
		add_collider(Vector3((g[0] + g[1]) / 2.0, 0.5, MAUER + 0.1), Vector3(g[1] - g[0], 1.05, 0.16))
		var n := int(round((g[1] - g[0]) / 4.0))
		var l: float = (g[1] - g[0]) / n
		for i in n:
			var h := prop("Gelaender", Vector3(g[0] + (i + 0.5) * l, 0.1, MAUER + 0.1), PI / 2)
			h.scale = Vector3(1, 1, l / 4.0)

func _meer() -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/meer.gdshader")
	for e in [[Vector2(180, 14), Vector2i(20, 80), -30.0], [Vector2(900, 700), Vector2i(2, 2), -387.0]]:
		var pm := PlaneMesh.new()
		pm.size = e[0]
		pm.subdivide_width = e[1].x
		pm.subdivide_depth = e[1].y
		var mi := MeshInstance3D.new()
		mi.mesh = pm
		mi.material_override = m
		mi.position = Vector3(0, SPIEGEL, e[2])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)

# ---------------- Seebrücke ----------------
func _bruecke() -> void:
	var felder: Array = []
	var gel: Array = []
	var z := MAUER - 2.0
	while z > BR_ENDE:
		felder.append(Transform3D(Basis(), Vector3(0, 0.0, z)))
		for s in [-1.0, 1.0]:
			gel.append(Transform3D(Basis(), Vector3(s * 2.9, 0, z)))
		z -= 4.0
	for x in [-6.0, 0.0, 6.0]:
		for k in 2:
			felder.append(Transform3D(Basis(), Vector3(x, 0.0, BR_ENDE - 2.0 - k * 4.0)))
	for k in 2:
		for s in [-1.0, 1.0]:
			gel.append(Transform3D(Basis(), Vector3(s * 8.9, 0, BR_ENDE - 2.0 - k * 4.0)))
	var quer := Basis(Vector3.UP, PI / 2)
	for x in [-7.0, -3.0, 1.0, 5.0]:
		gel.append(Transform3D(quer, Vector3(x, 0, BR_ENDE - 7.9)))
	gel.append(Transform3D(quer * Basis.from_scale(Vector3(1, 1, 0.5)), Vector3(8.0, 0, BR_ENDE - 7.9)))
	for s in [-1.0, 1.0]:
		gel.append(Transform3D(quer * Basis.from_scale(Vector3(1, 1, 1.5)), Vector3(s * 5.9, 0, BR_ENDE - 0.1)))
	HdProps.viele(root, "Bruecke_Feld", felder)
	HdProps.viele(root, "Gelaender", gel)
	var l := MAUER - BR_ENDE
	add_collider(Vector3(0, -0.2, MAUER - l / 2.0), Vector3(6, 0.4, l))
	add_collider(Vector3(0, -0.2, BR_ENDE - 4.0), Vector3(18, 0.4, 8.0))
	for s in [-1.0, 1.0]:
		add_collider(Vector3(s * 2.9, 0.6, MAUER - l / 2.0), Vector3(0.14, 1.2, l))
		add_collider(Vector3(s * 8.9, 0.6, BR_ENDE - 4.0), Vector3(0.14, 1.2, 8.0))
		add_collider(Vector3(s * 5.9, 0.6, BR_ENDE - 0.1), Vector3(6.0, 1.2, 0.14))
	add_collider(Vector3(0, 0.6, BR_ENDE - 7.9), Vector3(18, 1.2, 0.14))
	prop("Pavillon", PAV)
	for k in 8:
		var a := PI / 8 + k * PI / 4
		add_collider(PAV + Vector3(cos(a) * 3.7, 1.4, sin(a) * 3.7), Vector3(0.24, 2.8, 0.24))
	for k in 6:
		_laterne(Vector3(2.6 if k % 2 else -2.6, 0, MAUER - 5.0 - k * 10.0), k % 2 == 0)
	for q in [[-2.45, -22.0, PI / 2], [2.45, -34.0, -PI / 2], [-2.45, -46.0, PI / 2], [2.45, -58.0, -PI / 2]]:
		prop("Parkbank", Vector3(q[0], 0, q[1]), q[2])
		add_collider(Vector3(q[0], 0.4, q[1]), Vector3(0.6, 0.8, 1.7))
	prop("Rettungsring", Vector3(-2.78, 0.72, -40.0), PI / 2)
	prop("Rettungsring", Vector3(2.78, 0.72, -52.0), PI / 2)
	for s in [-1.0, 1.0]:
		prop("Muenzfernrohr", Vector3(s * 6.6, 0, -73.3), PI)
		add_collider(Vector3(s * 6.6, 0.8, -73.3), Vector3(0.4, 1.6, 0.4))

# ---------------- Häuser ----------------
func _haeuser() -> void:
	for i in HAEUSER.size():
		var x := (i - 4) * 9.6
		var c: Color = HAEUSER[i][1]
		var wand: Material = HdProps.material("Hauswand").duplicate()
		wand.albedo_color = wand.albedo_color * (c / Color(0.62, 0.56, 0.44))
		var tuer := HdMat.surf("wood_dark", FARBEN[(i * 5 + 1) % 6], {"scale": 1.4, "local_space": true, "rough_mul": 0.7})
		prop("Pension", Vector3(x, 0, 3.4), 0.0, {"mat": {"Hauswand": wand, "Badehaus": tuer, "Glas_Tag": _scheibe(i)}})
		sign_board(Vector3(x, 3.05, 3.24), 4.6, 0.46, HAEUSER[i][0], PI, FARBEN[i % 6] * 0.5, 80)
		for s in [-1.0, 1.0]:
			add_collider(Vector3(x + s * 2.75, 1.4, 3.0), Vector3(2.2, 2.8, 0.9))
	for s in [-1.0, 1.0]:                 # dahinter geht die Stadt weiter
		for k in 3:
			prop("Pension", Vector3(s * (49.5 + k * 9.6), 0, 3.4 + k * 1.2), 0.0, {"mat": {"Glas_Tag": _scheibe(9 + k)}})

# tagsüber spiegelt sich der Himmel in dunklem Glas, abends brennt in manchen Häusern Licht
func _scheibe(i: int) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.055, 0.075, 0.09)
	m.roughness = 0.07
	m.metallic_specular = 0.95
	m.metallic = 0.35
	if i % 3 != 1:
		fenster.append(m)
	return m

# ---------------- Strand ----------------
func auf_sand(name: String, x: float, z: float, yaw := 0.0, o := {}, dy := 0.0) -> MeshInstance3D:
	return prop(name, Vector3(x, strand_y(x, z) + dy, z), yaw, o)

func _strandkram() -> void:
	for i in 7:
		var x := -39.0 + i * 3.1
		var c: Color = FARBEN[i % 6]
		var w := HdMat.surf("wood_dark", c, {"scale": 1.4, "local_space": true, "rough_mul": 0.75})
		auf_sand("Badehaus", x, -9.6, PI, {"mat": {"Badehaus": w}}, 0.26)
		add_collider(Vector3(x, -0.4, -9.6), Vector3(2.0, 3.4, 2.4))
	for i in LIEGEN.size():
		var p: Vector3 = LIEGEN[i]
		p.y = strand_y(p.x, p.z)
		var yaw: float = PI + [0.12, -0.08, 0.2, -0.15, 0.05, 0.1][i]
		prop("Liegestuhl", p, yaw, {"mat": {"Liegentuch": HdProps.streifen(Color(0.7, 0.66, 0.55), FARBEN[i], 5.0, 0.5)}})
		add_collider(p + Vector3(0, 0.35, 0), Vector3(0.62, 0.7, 1.1), yaw)
		liegen.append(prop("Handtuch_Liege", p, yaw, {"mat": {"Handtuch": HdProps.streifen(Color(0.74, 0.7, 0.62), FARBEN[(i + 3) % 6] * 1.3, 4.0, 0.55 if i % 2 else 0.8)}}))
	for q in [[9.3, -18.6, 0], [22.3, -18.4, 1], [-9.0, -16.0, 2], [31.0, -20.0, 3], [-24.0, -19.0, 4]]:
		var a := HdProps.material("Schirm_A").duplicate() as StandardMaterial3D
		a.albedo_color = FARBEN[q[2]] * 1.25
		a.backlight = FARBEN[q[2]] * 0.6
		var s := auf_sand("Sonnenschirm", q[0], q[1], q[2] * 1.3, {"mat": {"Schirm_A": a}})
		s.rotation.x = 0.10
		s.rotation.z = 0.06 * (1 if q[2] % 2 else -1)
		add_collider(s.position + Vector3.UP, Vector3(0.12, 2.0, 0.12))
	auf_sand("Handtuch_Boden", 31.6, -19.2, 0.3, {}, 0.0)
	auf_sand("Handtuch_Boden", -24.6, -18.0, -0.2, {"mat": {"Handtuch": HdProps.streifen(Color(0.7, 0.68, 0.6), FARBEN[3], 5.0, 0.4, 0.05)}})
	auf_sand("Sandburg", -10.6, -20.4, 0.3)
	add_collider(Vector3(-10.6, strand_y(-10.6, -20.4) + 0.2, -20.4), Vector3(1.5, 0.5, 1.5))
	auf_sand("Eimerchen", -9.3, -20.0, 1.0)
	auf_sand("Schaeufelchen", -9.7, -21.3, 0.7)
	auf_sand("Wasserball", 28.4, -21.6)
	var boot := auf_sand("Ruderboot", -32.0, -21.5, 0.9, {}, 0.1)
	boot.rotation.z = 0.12
	add_collider(boot.position + Vector3.UP * 0.3, Vector3(1.4, 0.8, 3.2), 0.9)
	for s in [-1.0, 1.0]:
		for k in 2:
			auf_sand("Buhne", s * (RAND - 0.6), -25.0 - k * 7.0, 0.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var mu: Array = []
	for i in 90:
		var x := rng.randf_range(-RAND, RAND)
		var z := rng.randf_range(-27.5, -18.0) if i % 3 else rng.randf_range(-28.5, -26.0)
		var k := rng.randf_range(0.5, 1.2)
		mu.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * k), Vector3(x, strand_y(x, z) + 0.004, z)))
	HdProps.viele(root, "Muschel", mu, false)
	for q in [[-40.0, -14.0, 0.9], [38.5, -12.0, 1.2], [40.5, -15.0, 0.8], [-41.0, -24.0, 0.7]]:
		var f := auf_sand("Felsblock_%s" % ["A", "B", "C"][int(q[2] * 10) % 3], q[0], q[1], q[0], {"scale": q[2]}, -0.1)
		add_collider(f.position + Vector3.UP * 0.4, Vector3(1.6, 1.2, 1.6) * q[2])

# ---------------- Promenade ----------------
func _laterne(p: Vector3, an := true) -> void:
	prop("Laternenpfahl", p, 0.0)
	add_collider(p + Vector3.UP * 1.3, Vector3(0.2, 2.6, 0.2))
	lamps.append(Vector2(p.x, p.z))
	if an:
		var ol := OmniLight3D.new()
		ol.position = p + Vector3.UP * 3.0
		ol.light_color = Color(1.0, 0.75, 0.45)
		ol.light_energy = 0.0
		ol.omni_range = 11.0
		root.add_child(ol)
		licht.append(ol)

var lamps: Array = []

func _promenade() -> void:
	for x in [-36.0, -26.0, -9.0, 9.0, 26.0, 36.0]:
		_laterne(Vector3(x, 0, -5.6), absf(x) < 30.0)
	for x in [-31.0, -21.5, -6.4, 21.5, 31.0]:
		prop("Parkbank", Vector3(x, 0, -5.3), PI)
		add_collider(Vector3(x, 0.4, -5.3), Vector3(1.7, 0.8, 0.6))
	prop("Eiswagen", Vector3(8.6, 0, -2.6), PI + 0.25)
	add_collider(Vector3(8.6, 0.6, -2.6), Vector3(1.9, 1.2, 0.95), 0.25)
	sign_board(Vector3(8.72, 0.80, -3.03), 1.15, 0.30, "SPEISEEIS", PI + 0.25, Color(0.3, 0.05, 0.05), 60)
	for p in KOERBE:
		var q: Vector3 = p
		if q.z < MAUER:
			q.y = strand_y(q.x, q.z)
		prop("Abfallkorb", q)
		add_collider(q + Vector3.UP * 0.4, Vector3(0.5, 0.85, 0.5))
	prop("Muenzfernrohr", Vector3(-4.6, 0, -5.9), PI)
	add_collider(Vector3(-4.6, 0.8, -5.9), Vector3(0.4, 1.6, 0.4))
	sign_board(Vector3(4.6, 1.9, -5.9), 2.2, 0.9, "Klamm-on-Sea", 0.0, Color(0.05, 0.13, 0.22), 90)
	sign_board(Vector3(4.6, 1.9, -5.98), 2.2, 0.9, "Seebrücke", PI, Color(0.05, 0.13, 0.22), 90)
	for s in [-0.9, 0.9]:
		cyl(Vector3(4.6 + s, 0.95, -5.94), 0.04, 1.9, HdProps.material("Eisen_Weiss"))

const KOERBE := [Vector3(-3.6, 0, -1.8), Vector3(18.6, 0, -5.6), Vector3(-13.4, 0, -11.4), Vector3(19.0, 0, -13.0)]

func _leuchtturm() -> void:
	var fels := hd("rock", Color(0.27, 0.26, 0.25), {"scale": 0.12, "normal_strength": 1.6})
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for i in 26:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * 13.0
		var s := rng.randf_range(3.0, 6.5) * (1.25 - r / 22.0)
		var f := prop("Felsblock_%s" % ["A", "B", "C"][i % 3], Vector3(70.0 + cos(a) * r * 1.5, SPIEGEL - 0.8 - r * 0.05, -58.0 + sin(a) * r), rng.randf() * TAU, {"scale": s})
		f.material_override = fels
	prop("Leuchtturm", Vector3(70, 0.9, -58), PI - 0.6)
	for i in 14:                                      # Klippe auf der anderen Seite
		var f := prop("Felsblock_%s" % ["A", "B", "C"][i % 3], Vector3(-74.0 - rng.randf() * 26.0, SPIEGEL - 1.0, -8.0 - rng.randf() * 34.0), rng.randf() * TAU, {"scale": rng.randf_range(4.0, 9.0)})
		f.material_override = fels

func abend(v: bool) -> void:
	for l in licht:
		l.light_energy = 2.6 if v else 0.0
	for m: StandardMaterial3D in fenster:
		m.emission_enabled = v
		m.emission = Color(1.0, 0.68, 0.34)
		m.emission_energy_multiplier = 0.9

func ground_at(x: float, z: float, y: float) -> float:
	if absf(x) < 3.05 and z < MAUER and y > -0.6 or (absf(x) < 9.0 and z < BR_ENDE):
		return 0.0
	if z > MAUER:
		return 0.0
	for t in TREPPEN:
		if absf(x - t) < 1.7 and z > MAUER - 2.9:
			return maxf(strand_y(x, z), (z - MAUER) / 2.9 * 1.55)
	return strand_y(x, z)

func map_info() -> Dictionary:
	var s: Array = []
	s.append({ "t": "water", "r": Rect2(-46, -82, 92, 82 + UFER), "label": "Das Meer" })
	for i in HAEUSER.size():
		s.append({ "t": "rect", "r": Rect2((i - 4) * 9.6 - 4.5, 3.4, 9.0, 5.0), "fill": 1.0, "w": 2.0 })
	s.append({ "t": "wall", "pts": [Vector2(-46, MAUER), Vector2(-17.6, MAUER)] })
	s.append({ "t": "wall", "pts": [Vector2(-14.4, MAUER), Vector2(-3, MAUER)] })
	s.append({ "t": "wall", "pts": [Vector2(3, MAUER), Vector2(14.4, MAUER)] })
	s.append({ "t": "wall", "pts": [Vector2(17.6, MAUER), Vector2(46, MAUER)] })
	s.append({ "t": "rect", "r": Rect2(-3, BR_ENDE, 6, MAUER - BR_ENDE), "fill": 0.25, "w": 2.0 })
	s.append({ "t": "rect", "r": Rect2(-9, BR_ENDE - 8, 18, 8), "fill": 0.25, "w": 2.0 })
	for i in 7:
		s.append({ "t": "rect", "r": Rect2(-40.0 + i * 3.1, -10.7, 2.0, 2.2), "fill": 0.8, "w": 1.0 })
	for p in LIEGEN:
		s.append({ "t": "rect", "r": Rect2(p.x - 0.3, p.z - 0.6, 0.6, 1.2), "fill": 0.4, "w": 1.0 })
	s.append({ "t": "lamps", "pts": lamps })
	for l in [["Promenade", Vector2(-24, -3.0), 22, 0.0], ["Seebrücke", Vector2(-4.6, -44), 22, -PI / 2], ["Pavillon", Vector2(0, -76.5), 20, 0.0], ["Liegestühle", Vector2(17, -20.5), 20, 0.0], ["Badehäuser", Vector2(-30, -13.0), 20, 0.0], ["Sandburg", Vector2(-11, -23.0), 18, 0.0]]:
		s.append({ "t": "label", "text": l[0], "p": l[1], "size": l[2], "rot": l[3] })
	return { "title": "Klamm-on-Sea – Urlaub (Zutritt für Muggel UND Hausmeister)", "bounds": Rect2(-46, -80, 92, 90), "shapes": s }
