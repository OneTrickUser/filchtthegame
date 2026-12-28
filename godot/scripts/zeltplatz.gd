# Zeltplatz der Quidditch-Weltmeisterschaft 1994 (Bonusgeschichte „Platzwart“): Muggelwiese in Dartmoor.
#   Tor und Platzhütte im Süden (+z), Hauptweg nach Norden zum Wald (−z), links Iren, rechts Bulgaren, vorn gemischtes Volk.
#   Hinter dem Wald das goldene Stadion. Boden auf der Wiese überall y = 0.
class_name Zeltplatz
extends Station

const FELD := Rect2(-46, -40, 92, 82)          # begehbare Wiese; der Wald davor ist auch begehbar
const WALD_Z := -40.0
const SAMMEL := Vector3(0, 0, -57.0)           # Lichtung im Wald
const HUETTE := Vector3(-5.6, 0, 33.0)
const TRESEN := Vector3(-3.3, 0, 33.0)         # davor stehen die Gäste
const WASSER := Vector3(4.6, 0, 9.4)
const KLO := Vector3(20.0, 0, 33.6)            # erstes Häuschen, weitere alle KLO_AB Meter nach Osten; Türen nach Norden (−z)
const KLO_AB := 2.6
const KLOS := 5
const FANWAGEN := Vector3(5.4, 0, 21.5)
const FEUER := Vector3(-4.6, 0, 2.6)
const PALAST := Vector3(27.0, 0, 17.0)
const TURM := Vector3(-22.0, 0, 16.0)
const SCHORNSTEIN := Vector3(-34.0, 0, 7.0)
# Sechs freie Plätze für die Platzvergabe: hintere Reihe am Wald, vordere am Querweg
const PLAETZE := [Vector3(-12.2, 0, -32.6), Vector3(-5.6, 0, -33.4), Vector3(8.0, 0, -33.0), Vector3(-8.0, 0, 14.0), Vector3(13.0, 0, 32.0), Vector3(9.6, 0, 14.6)]
const WEGE := [[Vector2(0, 46), Vector2(0, -57)], [Vector2(-41, 5), Vector2(41, 5)], [Vector2(-40, -21), Vector2(40, -21)], [Vector2(0, 27), Vector2(34, 27)], [Vector2(-40, 5), Vector2(-40, -21)], [Vector2(40, 5), Vector2(40, -21)]]

var licht: Array = []                          # [Licht, Energie bei Nacht]
var klo_tuer: Array = []                       # Angelpunkte der Türen
var zelte: Array = []                          # { n, p, art }
var pfauen: Array = []
var stadion: Node3D
var rauch: GPUParticles3D

func build(parent: Node3D) -> void:
	root = Node3D.new()
	root.name = "Zeltplatz"
	parent.add_child(root)
	spots = { "tor": { "pos": Vector3(0, 0, 38.0), "yaw": PI }, "start": { "pos": Vector3(0, 0, 38.0), "yaw": PI } }
	_boden()
	_wald()
	_tor()
	_klos()
	_kram()
	_iren()
	_bulgaren()
	_gemischt()
	stadion = prop("Stadion_Fern", Vector3(10, -6, -250), 0.0, {"mat": {"Fahnenstoff": HdProps._zelt(Color(0.5, 0.1, 0.05), 0.5)}})
	stadion.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for q in [[0, 1.5, 43.6, 100, 3, 0.4], [-47.4, 1.5, 0, 0.4, 3, 90], [47.4, 1.5, 0, 0.4, 3, 90]]:
		kamera_wand(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5]))
		add_collider(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5]))
	# Der Wald ist nur entlang des Pfads offen
	for s in [-1.0, 1.0]:
		add_collider(Vector3(s * 28.0, 1.5, -44.0), Vector3(45.0, 3.0, 0.4))
		add_collider(Vector3(s * 8.4, 1.5, -54.0), Vector3(0.4, 3.0, 20.0))
	add_collider(Vector3(0, 1.5, -64.0), Vector3(18, 3, 0.4))

func ground_at(_x: float, _z: float, _y: float) -> float:
	return 0.0

func weg_naehe(x: float, z: float) -> float:
	var p := Vector2(x, z)
	var d := 99.0
	for w in WEGE:
		d = minf(d, Geometry2D.get_closest_point_to_segment(p, w[0], w[1]).distance_to(p) - (1.7 if w == WEGE[0] else 1.2))
	return d

func huegel(x: float, z: float) -> float:
	var r := maxf(maxf(absf(x) - 50.0, 0.0), maxf(z - 46.0, 0.0))
	r = maxf(r, maxf(-70.0 - z, 0.0))
	if r <= 0.0:
		return 0.0
	return (0.5 - 0.5 * cos(minf(r / 70.0, 1.0) * PI)) * (6.0 + 5.0 * sin(x * 0.021 + 1.0) + 4.0 * cos(z * 0.027 + x * 0.01))

func _boden() -> void:
	var xs := PackedFloat32Array()
	var zs := PackedFloat32Array()
	var a := -330.0
	while a < 330.0:
		xs.append(a)
		a += 0.8 if absf(a) < 49.0 else (4.0 if absf(a) < 90.0 else 16.0)
	a = -330.0
	while a < 330.0:
		zs.append(a)
		a += 0.8 if a > -66.0 and a < 46.0 else (4.0 if absf(a) < 100.0 else 16.0)
	var nx := xs.size()
	var nz := zs.size()
	var pos := PackedVector3Array(); var nor := PackedVector3Array(); var col := PackedColorArray(); var idx := PackedInt32Array()
	for z in zs:
		for x in xs:
			pos.append(Vector3(x, huegel(x, z), z))
			nor.append(Vector3(huegel(x - 0.5, z) - huegel(x + 0.5, z), 1.0, huegel(x, z - 0.5) - huegel(x, z + 0.5)).normalized())
			var w := 1.0 - smoothstep(-0.5, 0.7, weg_naehe(x, z))
			for q in [[TRESEN, 2.6], [WASSER, 2.6], [SAMMEL, 5.0], [KLO + Vector3(5, 0, -2.4), 5.4]]:
				w = maxf(w, 0.85 * (1.0 - smoothstep(q[1] * 0.5, q[1], Vector2(x - q[0].x, (z - q[0].z) * (2.4 if q[1] > 5.2 else 1.0)).length())))
			col.append(Color(0, w, 0))
	for j in nz - 1:
		for i in nx - 1:
			var k := j * nx + i
			idx.append_array([k, k + 1, k + nx, k + 1, k + nx + 1, k + nx])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos; arr[Mesh.ARRAY_NORMAL] = nor; arr[Mesh.ARRAY_COLOR] = col; arr[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new()
	mi.name = "Boden"
	mi.mesh = am
	mi.material_override = HdMat.terrain(Color(0.20, 0.27, 0.10), Color(0.29, 0.31, 0.13), Color(0.27, 0.26, 0.25), Color(0.30, 0.24, 0.16))
	root.add_child(mi)
	add_collider(Vector3(0, -0.5, 0), Vector3(150, 1, 160))
	# Grasbüschel, dichter an Zelten und Zäunen
	var rng := RandomNumberGenerator.new()
	rng.seed = 94
	var gr: Array = []
	while gr.size() < 620:
		var x := rng.randf_range(-48, 48)
		var z := rng.randf_range(-62, 44)
		if weg_naehe(x, z) < 0.5 or z < -44.0 and absf(x) > 12.0:
			continue
		var s := rng.randf_range(0.45, 1.0)
		gr.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.6, 1.0), s)), Vector3(x, 0, z)))
	root.add_child(HdPlants.many("Gras", gr, {"bright": 0.55}, false))

func _wald() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var by := {}
	for i in 330:
		var x: float
		var z: float
		if i < 150:                                   # dichter Streifen hinter der Wiese, Pfad und Lichtung frei
			x = rng.randf_range(-62, 62)
			z = rng.randf_range(-92, -46)
			if absf(x) < 9.6 and z > -66.0:
				x = signf(x if x != 0.0 else 1.0) * rng.randf_range(9.6, 17.0)
		elif i < 250:                                 # Baumreihen an den Seiten und hinter der Straße
			var s := -1.0 if i % 2 else 1.0
			x = s * rng.randf_range(53, 90)
			z = rng.randf_range(-70, 60)
			if i % 5 == 0:
				x = rng.randf_range(-90, 90)
				z = rng.randf_range(60, 90)
		else:
			var w := rng.randf() * TAU
			x = cos(w) * rng.randf_range(110, 200)
			z = sin(w) * rng.randf_range(100, 170)
		var art: String = ["Baum_A", "Tanne_A", "Baum_B", "Tanne_B", "Baum_C", "Tanne_C"][rng.randi() % 6]
		var k := rng.randf_range(0.85, 1.35)
		(by.get_or_add(art, []) as Array).append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(k, k, k)), Vector3(x, huegel(x, z) - 0.05, z)))
	for art in by:
		root.add_child(HdPlants.many(art, by[art]))
	var bu: Array = []
	for i in 90:
		var s := -1.0 if i % 2 else 1.0
		var x := s * rng.randf_range(7.8, 46.0)
		var z := rng.randf_range(-46.5, -43.6)
		if i < 30:
			x = s * rng.randf_range(7.6, 9.4)
			z = rng.randf_range(-63.0, -44.0)
		var k := rng.randf_range(0.7, 1.25)
		bu.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(k, k, k)), Vector3(x, -0.05, z)))
	root.add_child(HdPlants.many("Busch_A", bu.slice(0, 45)))
	root.add_child(HdPlants.many("Busch_B", bu.slice(45)))
	for q in [Vector3(-3.2, 0, -59.6), Vector3(3.4, 0, -58.8), Vector3(0.4, 0, -61.4)]:
		prop("Sitzstamm", q, q.x * 0.35)
		add_collider(q + Vector3(0, 0.2, 0), Vector3(1.8, 0.4, 0.45), q.x * 0.35)
	for z in [-46.0, -52.0, -58.0]:                  # Laternen am Pfad zum Stadion
		_lampion(Vector3(-2.4 if int(z) % 4 else 2.4, 0, z), 1.6)

# Laterne an einem Pfosten; abends an
func _lampion(p: Vector3, e := 1.4) -> void:
	cyl(p + Vector3(0, 1.0, 0), 0.035, 2.0, HdProps.material("Holz_Dunkel"))
	prop("Laterne_Arm", p + Vector3(0, 1.62, -0.05))
	add_collider(p + Vector3.UP, Vector3(0.14, 2.0, 0.14))
	var l := OmniLight3D.new()
	l.position = p + Vector3(0, 1.9, 0.2)
	l.light_color = Color(1.0, 0.72, 0.40)
	l.omni_range = 9.0
	l.light_energy = 0.0
	root.add_child(l)
	licht.append([l, e])
	lamps.append(Vector2(p.x, p.z))

var lamps: Array = []

func _tor() -> void:
	prop("Platzhuette", HUETTE, PI / 2)
	add_collider(HUETTE + Vector3(1.13, 0.55, 0), Vector3(0.45, 1.1, 3.0))
	for s in [-1.0, 1.0]:
		add_collider(HUETTE + Vector3(0, 1.2, s * 1.45), Vector3(2.2, 2.4, 0.12))
	add_collider(HUETTE + Vector3(-1.08, 1.2, 0), Vector3(0.12, 2.4, 2.9))
	kamera_wand(HUETTE + Vector3(0, 2.55, 0), Vector3(2.6, 0.12, 3.2))
	label("ANMELDUNG", HUETTE + Vector3(1.135, 2.18, 0), 60, Color(0.86, 0.8, 0.66), PI / 2)
	# Feldzaun: Pfosten und zwei Latten rundherum, Tor in der Mitte
	var pf: Array = []
	var la: Array = []
	var linien := [[Vector2(-46.6, 42.6), Vector2(-3.0, 42.6)], [Vector2(3.0, 42.6), Vector2(46.6, 42.6)], [Vector2(-46.6, 42.6), Vector2(-46.6, -42.6)], [Vector2(46.6, 42.6), Vector2(46.6, -42.6)]]
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for li in linien:
		var a: Vector2 = li[0]
		var b: Vector2 = li[1]
		var n := int(a.distance_to(b) / 2.4)
		for i in n + 1:
			var q := a.lerp(b, float(i) / n)
			pf.append(Transform3D(Basis(Vector3(1, 0, 0), rng.randf_range(-0.04, 0.04)), Vector3(q.x, 0.62, q.y)))
			if i < n:
				var m := a.lerp(b, (i + 0.5) / n)
				for h in [0.55, 1.0]:
					la.append(Transform3D(Basis(Vector3.UP, atan2(b.x - a.x, b.y - a.y) + PI / 2) * Basis(Vector3(0, 0, 1), rng.randf_range(-0.02, 0.02)), Vector3(m.x, h, m.y)))
	_viele(HdMat.box(Vector3(0.12, 1.3, 0.12)), pf)
	_viele(HdMat.box(Vector3(2.5, 0.12, 0.05)), la)
	for s in [-1.0, 1.0]:
		box(Vector3(s * 2.9, 1.5, 42.6), Vector3(0.2, 3.0, 0.2), HdProps.material("Holz_Dunkel"))
	sign_board(Vector3(0, 2.95, 42.55), 5.6, 0.62, "ROBERTS ZELTPLATZ", PI, Color(0.16, 0.10, 0.05), 80)
	sign_board(Vector3(0, 2.95, 42.65), 5.6, 0.62, "ROBERTS ZELTPLATZ", 0.0, Color(0.16, 0.10, 0.05), 80)
	for s in [-1.0, 1.0]:                            # offene Torflügel
		for h in [0.35, 0.7, 1.05]:
			var t := box(Vector3(s * 3.0, h, 41.3), Vector3(0.05, 0.12, 2.5), HdProps.material("Holz_Hell"), false)
			t.rotation.y = s * 0.1
	sign_board(Vector3(-3.2, 1.25, 28.2), 1.7, 0.95, "KEINE ZAUBEREI!\nMuggel sehen zu.\nHerunterspülen!", 0.35, Color(0.32, 0.05, 0.04), 44)
	cyl(Vector3(-3.2, 0.5, 28.2), 0.04, 1.0, HdProps.material("Holz_Dunkel"))
	_lampion(Vector3(2.6, 0, 36.0))

func _viele(me: Mesh, xf: Array) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = me
	mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = HdProps.material("Holz_Dunkel")
	root.add_child(mi)

func klo_pos(i: int) -> Vector3:
	return KLO + Vector3(i * KLO_AB, 0, 0)

func _klos() -> void:
	for i in KLOS:
		var p := klo_pos(i)
		prop("Klohaus", p, PI)
		for s in [-1.0, 1.0]:
			add_collider(p + Vector3(s * 0.58, 1.1, 0), Vector3(0.08, 2.2, 1.26))
		add_collider(p + Vector3(0, 1.1, 0.62), Vector3(1.2, 2.2, 0.08))
		add_collider(p + Vector3(0, 0.25, 0.32), Vector3(1.1, 0.5, 0.56))
		var an := Node3D.new()                       # Angel an der (von vorn) linken Seite
		an.position = p + Vector3(0.46, 0.02, -0.63)
		an.rotation.y = PI
		root.add_child(an)
		an.add_child(HdProps.make("Klohaus_Tuer", Vector3.ZERO))
		klo_tuer.append(an)
	sign_board(KLO + Vector3(KLO_AB * 2.0, 2.95, -0.3), 3.2, 0.5, "HEXEN · ZAUBERER · SONSTIGE", PI, Color(0.10, 0.16, 0.10), 46)
	for s in [0.6, 3.4]:
		cyl(KLO + Vector3(KLO_AB * s, 2.55, -0.3), 0.03, 0.6, HdProps.material("Holz_Dunkel"))
	_lampion(Vector3(17.6, 0, 30.6))
	_lampion(Vector3(33.4, 0, 30.6))

func _kram() -> void:
	prop("Wasserstelle", WASSER, -PI / 2)
	add_collider(WASSER + Vector3(-0.35, 0.3, 0), Vector3(0.7, 0.6, 1.1))
	add_collider(WASSER + Vector3(0.2, 0.6, 0), Vector3(0.2, 1.2, 0.2))
	prop("Fanwagen", FANWAGEN, -PI / 2, {"mat": {"Zeltstoff": HdProps.streifen(Color(0.1, 0.36, 0.12), Color(0.62, 0.05, 0.04), 7.0, 0.5)}})
	add_collider(FANWAGEN + Vector3(0, 0.6, 0), Vector3(1.1, 1.2, 2.1))
	prop("Feuerstelle", FEUER)
	add_collider(FEUER + Vector3(0, 0.15, 0), Vector3(1.1, 0.3, 1.1))
	for i in 3:
		var w := i * TAU / 3.0 + 0.4
		var p := FEUER + Vector3(sin(w), 0, cos(w)) * 1.9
		prop("Sitzstamm", p, w)
		add_collider(p + Vector3(0, 0.2, 0), Vector3(1.8, 0.4, 0.45), w)
	for q in [[Vector3(-2.6, 0, 24.0), Color(0.05, 0.36, 0.12)], [Vector3(2.8, 0, 24.0), Color(0.55, 0.03, 0.03)], [Vector3(-2.8, 0, -18.4), Color(0.05, 0.36, 0.12)], [Vector3(2.8, 0, -18.4), Color(0.55, 0.03, 0.03)]]:
		prop("Fahne_WM", q[0], 0.5 if q[0].x > 0 else 2.6, {"mat": {"Fahnenstoff": HdProps._zelt(q[1], 0.5)}})
		add_collider(q[0] + Vector3.UP, Vector3(0.16, 2, 0.16))
	for z in [15.5, 2.0, -13.0, -30.0]:
		_lampion(Vector3(2.3 if int(absf(z)) % 2 else -2.3, 0, z))

func _zelt(art: String, p: Vector3, yaw: float, c1: Color, c2 := Color(0.6, 0.56, 0.46), dicht := true) -> MeshInstance3D:
	var n := prop(art, p, yaw, {"mat": {"Zeltstoff": HdProps._zelt(c1), "Zeltstoff_2": HdProps._zelt(c2)}})
	if dicht:
		var g: Vector3 = {"Zelt_First": Vector3(2.7, 1.9, 3.2), "Zelt_Rund": Vector3(3.0, 2.4, 3.0), "Zelt_Haus": Vector3(3.5, 2.4, 4.0), "Zelt_Palast": Vector3(6.6, 4, 6.6), "Zelt_Turm": Vector3(3.9, 5, 3.9)}[art]
		add_collider(p + Vector3(0, g.y / 2, 0), g, yaw)
	zelte.append({ "n": n, "p": p, "art": art, "yaw": yaw })
	return n

# Westen: Iren. Alles grün, alles voller Klee, selbst die Zelte sehen aus wie kleine Hügel
func _iren() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var klee: Array = []
	for i in 9:
		var p := Vector3(-34.0 + (i % 3) * 10.4, 0, -11.0 if i < 3 else (-27.0 if i < 6 else -36.0))
		p += Vector3(rng.randf_range(-0.8, 0.8), 0, rng.randf_range(-0.5, 0.5))
		if i >= 6:
			p.x -= 4.0
		var yaw := rng.randf_range(-0.4, 0.4) + (0.0 if i >= 3 else PI)
		if i >= 3:
			yaw = rng.randf_range(-0.35, 0.35)
		var gruen := Color(0.10 + rng.randf() * 0.08, 0.30 + rng.randf() * 0.10, 0.10)
		_zelt("Zelt_Rund" if i % 3 == 1 else "Zelt_First", p, yaw, gruen, Color(0.55, 0.56, 0.44))
		for k in 7:
			var w := rng.randf() * TAU
			var q := p + Vector3(cos(w), 0, sin(w)) * rng.randf_range(2.2, 3.4)
			if weg_naehe(q.x, q.z) > 1.0 and (Basis(Vector3.UP, -yaw) * (q - p)).z < 1.6:
				klee.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 1.2)), q))
	HdProps.viele(root, "Klee_Busch", klee)
	_lampion(Vector3(-21.0, 0, -18.6))
	_lampion(Vector3(-33.0, 0, -23.4))
	sign_board(Vector3(-9.6, 1.5, -18.2), 2.0, 0.6, "ÉIRE", 0.3, Color(0.03, 0.22, 0.07), 90)
	cyl(Vector3(-9.6, 0.6, -18.2), 0.04, 1.2, HdProps.material("Holz_Dunkel"))

# Osten: Bulgaren. An jedem Zelt hängt dasselbe Plakat: Krum, der finster guckt
func _bulgaren() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	for i in 9:
		var p := Vector3(13.4 + (i % 3) * 10.4, 0, -11.0 if i < 3 else (-27.0 if i < 6 else -36.0)) + Vector3(rng.randf_range(-0.7, 0.7), 0, rng.randf_range(-0.5, 0.5))
		if i >= 6:
			p.x += 4.0
		var yaw := rng.randf_range(-0.3, 0.3) + (PI if i < 3 else 0.0)
		_zelt("Zelt_First" if i % 2 == 0 else "Zelt_Rund", p, yaw, Color(0.42, 0.05 + rng.randf() * 0.03, 0.05), Color(0.58, 0.55, 0.48))
		plakat(p + Basis(Vector3.UP, yaw) * Vector3(1.75, 0, 2.3), yaw + 0.2)
	_lampion(Vector3(20.0, 0, -18.6))
	_lampion(Vector3(33.0, 0, -23.4))
	sign_board(Vector3(9.6, 1.5, -18.2), 2.0, 0.6, "БЪЛГАРИЯ", -0.3, Color(0.30, 0.03, 0.03), 80)
	cyl(Vector3(9.6, 0.6, -18.2), 0.04, 1.2, HdProps.material("Holz_Dunkel"))

static var _krum: Texture2D
func plakat(p: Vector3, yaw: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	for s in [-0.42, 0.42]:
		cyl(p + b * Vector3(s, 0.85, 0), 0.02, 1.7, HdProps.material("Holz_Dunkel"))
	var q := QuadMesh.new()
	q.size = Vector2(0.92, 1.25)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/bilder/krum_plakat.jpg")
	m.roughness = 0.8
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	mi.position = p + b * Vector3(0, 1.05, 0.03)
	mi.rotation.y = yaw
	root.add_child(mi)

# Vorn: Briten und alle, die „ganz unauffällig“ zelten
func _gemischt() -> void:
	var p := PALAST
	_zelt("Zelt_Palast", p, PI + 0.35, Color(0.62, 0.50, 0.16), Color(0.26, 0.06, 0.20))
	_zelt("Zelt_Turm", TURM, 0.5, Color(0.12, 0.20, 0.36), Color(0.55, 0.50, 0.36))
	var h := _zelt("Zelt_Haus", SCHORNSTEIN, 0.4, Color(0.44, 0.36, 0.24))
	rauch = make_steam(h.position + Basis(Vector3.UP, 0.4) * Vector3(0.75, 3.2, -0.7), 0.35, 0.9, 16)
	for q in [[Vector3(-31, 0, 27), 1.1, 0], [Vector3(-20, 0, 31), 0.6, 1], [Vector3(-37, 0, 18), 1.4, 0], [Vector3(-13, 0, 24), 0.9, 1], [Vector3(38, 0, 9.6), -1.2, 0], [Vector3(-13.0, 0, 9.5), 2.6, 0], [Vector3(17.0, 0, 9.8), -2.5, 1], [Vector3(38, 0, 23), -1.2, 0]]:
		_zelt("Zelt_Rund" if q[2] else "Zelt_First", q[0], q[1], [Color(0.42, 0.36, 0.24), Color(0.30, 0.34, 0.22), Color(0.36, 0.28, 0.34)][int(absf(q[0].x)) % 3])
	_lampion(Vector3(24.0, 0, 11.0))
	_lampion(Vector3(-25.0, 0, 9.6))
	_lampion(Vector3(-17.0, 0, 27.4))
	for i in 2:                                       # Pfauen am Eingang des Palasts
		var q := PALAST + Vector3(-5.2 + i * 6.6, 0, -6.2 + i * 1.2)
		var n := Node3D.new()
		n.position = q
		n.rotation.y = PI + 0.6 - i * 1.1
		root.add_child(n)
		n.add_child(HdProps.make("Pfau", Vector3.ZERO))
		var rad := HdProps.make("Pfau_Rad", Vector3(0, 0.46, -0.36))
		n.add_child(rad)
		pfauen.append({ "n": n, "rad": rad, "heim": q })

# Abend und Nacht: Laternen an, Stadion leuchtet
func nacht(v: float) -> void:
	for l in licht:
		(l[0] as OmniLight3D).light_energy = l[1] * v
	for i in stadion.mesh.get_surface_count():
		var m := stadion.get_active_material(i) as StandardMaterial3D
		if m and m.emission_enabled and stadion.mesh.surface_get_material(i) == HdProps.material("Stadiongold"):
			m.emission_energy_multiplier = 0.06 + 0.55 * v

func map_info() -> Dictionary:
	var s: Array = []
	s.append({ "t": "rect", "r": FELD, "fill": 0.06, "w": 3.0 })
	s.append({ "t": "rect", "r": Rect2(-8.2, -64, 16.4, 24), "fill": 0.16, "w": 1.0 })
	for w in WEGE:
		var a: Vector2 = w[0]
		var b: Vector2 = w[1]
		var r := Rect2(a, Vector2.ZERO).expand(b).grow(1.1)
		s.append({ "t": "rect", "r": r, "fill": 0.16, "w": 1.0 })
	for z in zelte:
		var r: float = {"Zelt_Palast": 3.4, "Zelt_Turm": 2.0}.get(z.art, 1.5)
		s.append({ "t": "rect", "r": Rect2(z.p.x - r, z.p.z - r, r * 2, r * 2), "fill": 0.8, "w": 1.0 })
	s.append({ "t": "rect", "r": Rect2(HUETTE.x - 1.2, HUETTE.z - 1.5, 2.4, 3.0), "fill": 1.0, "w": 2.0 })
	s.append({ "t": "rect", "r": Rect2(KLO.x - 0.7, KLO.z - 0.7, KLO_AB * 4 + 1.4, 1.4), "fill": 1.0, "w": 2.0 })
	s.append({ "t": "lamps", "pts": lamps })
	for l in [["Anmeldung", Vector2(-12.5, 36), 20, 0.0], ["Örtlichkeiten", Vector2(25, 37.5), 20, 0.0], ["Iren", Vector2(-26, -16.5), 24, 0.0], ["Bulgaren", Vector2(26, -16.5), 24, 0.0], ["Wald", Vector2(-20, -52), 24, 0.0], ["Zum Stadion", Vector2(0, -62), 18, 0.0], ["Wasser", Vector2(8.6, 9), 18, 0.0]]:
		s.append({ "t": "label", "text": l[0], "p": l[1], "size": l[2], "rot": l[3] })
	return { "title": "Mr. Roberts' Zeltplatz – 25. August 1994", "bounds": Rect2(-48, -66, 96, 110), "shapes": s }
