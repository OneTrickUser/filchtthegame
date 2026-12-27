# Der Hogwarts-Express von innen (Bonusgeschichte „Die Fahrkarten, bitte!“): Dienstwagen und drei Wagen mit je vier Abteilen, innen größer als
# außen. Der Zug steht, die Landschaft zieht vorbei (vier Stücke zu 160 m, die immer wieder vorn angesetzt werden). Fahrtrichtung −z.
# Dazu das Dach: Wagen von außen, Laufbohle auf DACH_Y. Innen und außen werden nie gleichzeitig gezeigt.
class_name Expresszug
extends Station

const TEIL := 3.1               # Länge eines Abteils
const VOR := 1.4                # Vorraum an jedem Wagenende
const WAGEN := 4 * TEIL + 2 * VOR
const LUECKE := 1.0
const TAKT := WAGEN + LUECKE
const GANG_X := -1.7
const WAND_X := -0.70           # Gangwand der Abteile
const AUSSEN := 2.75
const STUECK := 160.0
const STUECKE := 4
const DACH_Y := 3.5
const D_TAKT := 18.1
const D_ZAHL := 8

var innen: Node3D
var dach: Node3D
var land: Node3D
var stuecke: Array = []
var fahrt := 22.0               # m/s
var weg := 0.0
var lampen: Array = []
var netze: Array = []           # Plätze im Gepäcknetz: { p, yaw, wagen, abteil }
var innen_koll: Array = []
var dach_koll: Array = []
var wc_tuer: Node3D
var _noise := FastNoiseLite.new()

static func wagen_z(w: int) -> float:
	return -w * TAKT

# Mitte des Abteils a (0 hinten … 3 vorn) in Wagen w (1 … 3)
static func abteil(w: int, a: int) -> Vector3:
	return Vector3(1.05, 0, wagen_z(w) + (1.5 - a) * TEIL)

# Sitzplatz: seite −1 vordere Bank (Blick nach hinten, +z), +1 hintere Bank; platz 0 Fenster … 2 Gang. [Ort, Blickrichtung]
static func platz(w: int, a: int, seite: int, pl: int) -> Array:
	return [abteil(w, a) + Vector3(1.05 - pl * 0.82, 0, seite * 1.02), 0.0 if seite < 0 else PI]

func build(parent: Node3D) -> void:
	root = Node3D.new()
	root.name = "Expresszug"
	parent.add_child(root)
	make_mats()
	_landschaft()
	innen = Node3D.new()
	root.add_child(innen)
	for w in 4:
		_wagen(w)
	dach = Node3D.new()
	root.add_child(dach)
	_dach()
	zeige_dach(false)
	spots.start = Vector3(-0.6, 0, 3.0)

func ground_at(_x: float, _z: float, _y: float) -> float:
	return DACH_Y if dach and dach.visible else 0.0

func zeige_dach(an: bool) -> void:
	dach.visible = an
	innen.visible = not an
	for b in innen_koll:
		(b as StaticBody3D).process_mode = Node.PROCESS_MODE_DISABLED if an else Node.PROCESS_MODE_INHERIT
	for b in dach_koll:
		(b as StaticBody3D).process_mode = Node.PROCESS_MODE_INHERIT if an else Node.PROCESS_MODE_DISABLED

# ---------------- Bauhelfer ----------------
func _p(nm: String, p: Vector3, yaw := 0.0, sk := Vector3.ONE, eltern: Node3D = null) -> MeshInstance3D:
	var n: MeshInstance3D = HdProps.make(nm, p, yaw)
	n.scale = sk
	(eltern if eltern else innen).add_child(n)
	return n

func _k(c: Vector3, s: Vector3, liste: Array) -> void:
	liste.append(add_collider(c, s))

func _wagen(w: int) -> void:
	var z := wagen_z(w)
	var ik := innen_koll
	var holz: Material = HdProps.material("Holz_Hell")
	# Boden mit Läufer, Unterseite; Decke trägt die Sonne nicht durch
	box(Vector3(0, -0.05, z), Vector3(5.6, 0.1, WAGEN), HdMat.surf("wood_dark", Color(0.24, 0.13, 0.075), {"scale": 1.1, "rough_mul": 0.7}), false, innen)
	_k(Vector3(0, -0.25, z), Vector3(5.6, 0.5, WAGEN + LUECKE + 0.1), ik)
	box(Vector3(GANG_X, 0.008, z), Vector3(1.15, 0.016, WAGEN - 0.1), HdProps.material("Stoff_Rot"), false, innen)
	for s in [-1.0, 1.0]:
		box(Vector3(GANG_X + s * 0.53, 0.010, z), Vector3(0.05, 0.016, WAGEN - 0.1), HdProps.material("Goldborte"), false, innen)
	box(Vector3(0, 3.36, z), Vector3(5.7, 0.08, WAGEN + 0.1), holz, false, innen)
	_k(Vector3(0, 3.3, z), Vector3(5.7, 0.2, WAGEN + LUECKE), ik)
	for i in 5:
		_p("Zug_Decke", Vector3(0, 0, z + (i - 2) * TEIL), 0.0, Vector3(1, 1, 1.0), innen)
	# Außenwände: Fenster im Gang gegenüber jedem Abteil, Vorräume geschlossen
	for i in 4:
		var az := z + (1.5 - i) * TEIL
		_p("Zugwand_Fenster", Vector3(-AUSSEN, 0, az), PI / 2)
		_p("Zugglas", Vector3(-AUSSEN - 0.02, 0, az), PI / 2)
		if w > 0 or i < 2:
			_p("Zugwand_Fenster", Vector3(AUSSEN, 0, az), -PI / 2)
			_p("Zugglas", Vector3(AUSSEN + 0.02, 0, az), -PI / 2)
		else:
			_p("Zugwand", Vector3(AUSSEN, 0, az), -PI / 2)
	for s in [-1.0, 1.0]:
		var vz: float = z + s * (2.0 * TEIL + VOR / 2.0)
		_p("Zugwand", Vector3(-AUSSEN, 0, vz), PI / 2, Vector3(VOR / 3.1, 1, 1))
		_p("Zugwand", Vector3(AUSSEN, 0, vz), -PI / 2, Vector3(VOR / 3.1, 1, 1))
		_k(Vector3(s * (AUSSEN + 0.05), 1.6, z), Vector3(0.2, 3.4, WAGEN + LUECKE), ik)
		# Stirnwand mit Durchgang; ganz hinten und ganz vorn zu
		var sz: float = z + s * (WAGEN / 2.0 - 0.02)
		_p("Zug_Stirnwand", Vector3(0, 0, sz), 0.0)
		_k(Vector3(-2.52, 1.6, sz), Vector3(0.5, 3.4, 0.16), ik)
		_k(Vector3(0.83, 1.6, sz), Vector3(3.9, 3.4, 0.16), ik)
		_k(Vector3(GANG_X, 2.8, sz), Vector3(1.3, 1.1, 0.16), ik)
		if (w == 0 and s > 0.0) or (w == 3 and s < 0.0):
			var t := _p("WC_Tuer", Vector3(GANG_X, 0, sz + s * 0.03), 0.0 if s < 0.0 else PI, Vector3(1.38, 1.05, 1))
			t.set_meta("vorn", s < 0.0)
			_k(Vector3(GANG_X, 1.1, sz), Vector3(1.2, 2.3, 0.16), ik)
	if w < 3:                               # Übergang nach vorn
		var gz := z - TAKT / 2.0
		_p("Faltenbalg", Vector3(GANG_X, 0, gz))
		for s in [-1.0, 1.0]:
			for k in 7:
				box(Vector3(GANG_X + s * (0.72 + 0.03 * (k % 2)), 1.15, gz - 0.42 + k * 0.14), Vector3(0.05, 2.4, 0.10), HdProps.material("Leder_Schwarz"), false, innen)
			_k(Vector3(GANG_X + s * 0.75, 1.2, gz), Vector3(0.14, 2.6, LUECKE), ik)
		for k in 7:
			box(Vector3(GANG_X, 2.36 + 0.03 * (k % 2), gz - 0.42 + k * 0.14), Vector3(1.55, 0.05, 0.10), HdProps.material("Leder_Schwarz"), false, innen)
	if w == 0:
		_dienstwagen(z)
	else:
		_abteile(w, z)
	# Licht: warme Lampen im Gang und je Abteil eine, dazu gerichtetes Raumlicht
	var rp := ReflectionProbe.new()
	rp.size = Vector3(5.9, 3.7, WAGEN + 0.6)
	rp.position = Vector3(0, 1.6, z)
	rp.interior = true
	rp.box_projection = true
	rp.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	rp.ambient_color = Color(0.62, 0.50, 0.38)
	rp.ambient_color_energy = 0.55
	rp.update_mode = ReflectionProbe.UPDATE_ONCE
	rp.intensity = 0.7
	innen.add_child(rp)
	for i in 5:
		var lz := z + (i - 2) * TEIL
		_p("Zuglampe", Vector3(-AUSSEN + 0.06, 1.95, lz), PI / 2)
		if i % 2 == 0:
			_lampe(Vector3(GANG_X, 2.25, lz), 1.1, 4.6)
	for i in 4:
		_lampe(Vector3(1.05, 2.45, z + (1.5 - i) * TEIL), 1.9, 3.9)

func _lampe(p: Vector3, e: float, r: float) -> void:
	var o := OmniLight3D.new()
	o.position = p
	o.light_color = Color(1.0, 0.74, 0.46)
	o.light_energy = e
	o.omni_range = r
	o.light_specular = 0.2
	o.light_volumetric_fog_energy = 0.0
	o.set_meta("e", e)
	innen.add_child(o)
	lampen.append(o)

func _abteile(w: int, z: float) -> void:
	var ik := innen_koll
	for i in 5:                             # Trennwände
		var tz := z + (2 - i) * TEIL
		_p("Abteil_Trennwand", Vector3((WAND_X + AUSSEN) / 2.0, 0, tz), 0.0, Vector3((AUSSEN - WAND_X) / 3.2, 1.02, 1))
		_k(Vector3((WAND_X + AUSSEN) / 2.0, 1.6, tz), Vector3(AUSSEN - WAND_X, 3.4, 0.1), ik)
	for a in 4:
		var m := abteil(w, a)
		_p("Abteil_Front", Vector3(WAND_X, 0, m.z), -PI / 2)
		_p("Abteil_Glas", Vector3(WAND_X, 0, m.z), -PI / 2)
		label("%d" % ((w - 1) * 4 + a + 1), Vector3(WAND_X - 0.078, 2.62, m.z), 40, Color(0.16, 0.08, 0.03), -PI / 2).reparent(innen)
		for s in [-1.0, 1.0]:
			_k(Vector3(WAND_X, 1.6, m.z + s * 1.05), Vector3(0.1, 3.4, 1.0), ik)
			_p("Abteilbank", Vector3(1.42, 0, m.z + s * 1.245), 0.0 if s < 0.0 else PI, Vector3(1.02, 1, 1))
			_k(Vector3(1.42, 0.25, m.z + s * 1.2), Vector3(2.55, 0.5, 0.62), ik)
			for q in 3:
				netze.append({ "p": Vector3(0.62 + q * 0.80, 1.945, m.z + s * 1.22), "yaw": 0.0 if s < 0.0 else PI, "wagen": w, "abteil": a })
		_k(Vector3(WAND_X, 2.8, m.z), Vector3(0.1, 1.1, 1.1), ik)
	# Vorraum hinten: Koffer; Vorraum vorn: Klo (nur Wagen 2 mit Geschichte)
	var vz := z - (2.0 * TEIL + VOR / 2.0)
	# Klowand entlang des Gangs mit Tür
	for s in [-1.0, 1.0]:
		box(Vector3(WAND_X, 1.5, vz + s * 0.545), Vector3(0.07, 3.0, 0.31), HdProps.material("Holz_Zug"), false, innen)
	box(Vector3(WAND_X, 2.55, vz), Vector3(0.07, 0.95, 0.8), HdProps.material("Holz_Zug"), false, innen)
	var t := _p("WC_Tuer", Vector3(WAND_X, 0, vz), -PI / 2)
	label("WC", Vector3(WAND_X - 0.045, 2.24, vz), 60, Color(0.85, 0.66, 0.3), -PI / 2).reparent(innen)
	_k(Vector3(WAND_X, 1.6, vz), Vector3(0.1, 3.4, VOR), ik)
	if w == 2:
		wc_tuer = t
	var hz := z + (2.0 * TEIL + VOR / 2.0)
	for k in 5:
		_p(["Koffer", "Koffer_B"][k % 2], Vector3(0.1 + (k % 3) * 0.92, 0.0 + (k / 3) * 0.42, hz + 0.12), 0.06 * (k - 2), Vector3.ONE)
	_k(Vector3(1.0, 0.45, hz + 0.1), Vector3(2.9, 0.9, 0.8), ik)

func _dienstwagen(z: float) -> void:
	var ik := innen_koll
	var tz := z + 0.0
	# Dienstabteil hinten (zwei Fenster), vorn Gepäckraum hinter einem Gitter
	_p("Abteil_Trennwand", Vector3((WAND_X + AUSSEN) / 2.0, 0, tz), 0.0, Vector3((AUSSEN - WAND_X) / 3.2, 1.02, 1))
	_k(Vector3((WAND_X + AUSSEN) / 2.0, 1.6, tz), Vector3(AUSSEN - WAND_X, 3.4, 0.1), ik)
	_p("Abteilbank", Vector3(1.42, 0, tz + 0.31), 0.0)
	_k(Vector3(1.42, 0.25, tz + 0.36), Vector3(2.55, 0.5, 0.62), ik)
	var tisch: MeshInstance3D = HdProps.make("Schreibtisch", Vector3(1.55, 0, tz + 2.6), PI)
	innen.add_child(tisch)
	_k(Vector3(1.55, 0.4, tz + 2.6), Vector3(2.3, 0.8, 1.0), ik)
	# Gepäck: Kofferstapel, Käfige, ein Besen, der nicht hierhergehört
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	for i in 5:
		for j in 3:
			var h := 0.0
			for s in 1 + rng.randi() % 4:
				_p(["Koffer", "Koffer_B"][rng.randi() % 2], Vector3(0.0 + j * 0.98, h, tz - 1.0 - i * 1.18), rng.randf_range(-0.12, 0.12) + (PI if rng.randf() < 0.5 else 0.0))
				h += 0.42
	_k(Vector3(1.05, 1.0, tz - 3.6), Vector3(3.3, 2.0, 6.2), ik)

# ---------------- Dach ----------------
static func dach_z(i: int) -> float:         # Mitte des Dachwagens i (0 hinten)
	return -i * D_TAKT

func _dach() -> void:
	# Außenwagen so tief, dass ihre Räder auf den Schienen stehen; die Laufbohle liegt knapp über ihrem Dach
	var unten := Node3D.new()
	unten.position.y = -0.30
	dach.add_child(unten)
	var alt := root
	root = unten
	for i in D_ZAHL:
		carriage(0.0, dach_z(i) + 8.5, dach_z(i) - 8.5, true)
	locomotive(0.0, dach_z(D_ZAHL - 1) - 9.6)
	root = alt
	for i in D_ZAHL:
		var z := dach_z(i)
		_p("Zugdach", Vector3(0, DACH_Y, z), 0.0, Vector3.ONE, dach)
		_k(Vector3(0, DACH_Y - 0.25, z), Vector3(1.3, 0.5, 17.0), dach_koll)
		for s in [-1.0, 1.0]:
			_k(Vector3(s * 0.98, DACH_Y - 0.36, z), Vector3(0.74, 0.5, 17.0), dach_koll)

# ---------------- Landschaft ----------------
func _hoehe(x: float, z: float) -> float:      # nahtlos nach STUECK * STUECKE Metern
	var u := TAU * z / (STUECK * STUECKE)
	var r := STUECK * STUECKE / TAU
	var n := _noise.get_noise_3d(x, cos(u) * r, sin(u) * r)
	var f := _noise.get_noise_3d(x * 3.3 + 90.0, cos(u) * r * 3.3, sin(u) * r * 3.3)
	var k := smoothstep(6.0, 95.0, absf(x))
	return lerpf(-1.6, -2.0 + (n * 0.5 + 0.35) * 46.0 * smoothstep(5.0, 260.0, absf(x)) + f * 4.0, k)

func _landschaft() -> void:
	_noise.seed = 12
	_noise.frequency = 0.0062
	land = Node3D.new()
	root.add_child(land)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var mat: Material = HdMat.terrain(Color(0.19, 0.25, 0.10), Color(0.32, 0.31, 0.15), Color(0.3, 0.28, 0.27), Color(0.27, 0.22, 0.16))
	var xs: Array = []
	for i in range(-34, 35):                 # außen gröber
		xs.append(signf(i) * pow(absf(i) / 34.0, 1.8) * 330.0)
	for s in STUECKE:
		var st_ := Node3D.new()
		land.add_child(st_)
		stuecke.append(st_)
		var z0 := s * STUECK
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var N := 20
		for j in N + 1:
			for x in xs:
				var gz := z0 + STUECK * j / N
				tool.set_color(Color(0, 1.0 - smoothstep(3.6, 7.0, absf(x)), 0))
				var e := 0.6                 # Normale aus der Höhenfunktion: keine Naht
				tool.set_normal(Vector3(_hoehe(x - e, gz) - _hoehe(x + e, gz), 2.0 * e, _hoehe(x, gz - e) - _hoehe(x, gz + e)).normalized())
				tool.add_vertex(Vector3(x, _hoehe(x, gz), STUECK * j / N))
		var W := xs.size()
		for j in N:
			for i in W - 1:
				var q := j * W + i
				for v in [q, q + 1, q + W, q + 1, q + W + 1, q + W]:
					tool.add_index(v)
		var mi := MeshInstance3D.new()
		mi.mesh = tool.commit()
		mi.material_override = mat
		st_.add_child(mi)
		# Schotter, Schwellen, Schienen
		box(Vector3(0, -1.72, STUECK / 2.0), Vector3(4.6, 0.5, STUECK), hd("gravel", Color(0.32, 0.29, 0.26), {"normal_strength": 1.8}), false, st_)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var bm := BoxMesh.new()
		bm.size = Vector3(2.6, 0.12, 0.25)
		mm.mesh = bm
		mm.instance_count = 228
		for k in 228:
			mm.set_instance_transform(k, Transform3D(Basis.IDENTITY, Vector3(0, -1.43, (k + 0.5) * STUECK / 228.0)))
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = HdMat.surf("beam", Color(0.2, 0.15, 0.11), {"scale": 1.2})
		st_.add_child(mmi)
		for sd in [-0.72, 0.72]:
			box(Vector3(sd, -1.32, STUECK / 2.0), Vector3(0.09, 0.14, STUECK), M.steel, false, st_)
		# Bäume, Büsche, Gras, Telegrafenmasten
		var z := {}
		for i in 230:
			var x := (1.0 if rng.randf() < 0.5 else -1.0) * (11.0 + 250.0 * pow(rng.randf(), 1.5))
			var tz := rng.randf() * STUECK
			if _noise.get_noise_2d(x * 2.0 + 300.0, (z0 + tz) * 2.0) < -0.12 and absf(x) < 160.0:
				continue
			var kind := "Tanne_%s" % "ABC"[rng.randi() % 3] if rng.randf() < 0.72 else "Baum_%s" % "AB"[rng.randi() % 2]
			var sc := rng.randf_range(0.7, 1.4)
			if not z.has(kind):
				z[kind] = []
			(z[kind] as Array).append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc, sc)), Vector3(x, _hoehe(x, z0 + tz) - 0.3, tz)))
		for kind in z:
			st_.add_child(HdPlants.many(kind, z[kind], {}, false))
		var bu := []
		for i in 80:
			var x := (1.0 if i % 2 else -1.0) * rng.randf_range(5.5, 26.0)
			var tz := rng.randf() * STUECK
			bu.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.6, 1.5)), Vector3(x, _hoehe(x, z0 + tz) - 0.15, tz)))
		st_.add_child(HdPlants.many("Busch_A", bu, {}, false))
		var gr := []
		for i in 2600:
			var x := (1.0 if i % 2 else -1.0) * (4.0 + 18.0 * pow(rng.randf(), 1.6))
			var tz := rng.randf() * STUECK
			gr.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.5, 1.2)), Vector3(x, _hoehe(x, z0 + tz) - 0.05, tz)))
		st_.add_child(HdPlants.many("Gras", gr, {"bright": 0.36, "tint": Color(1.0, 0.88, 0.6)}, false))
		for k in 4:
			var mz := 20.0 + k * 40.0
			var mx := 7.4
			cyl(Vector3(mx, _hoehe(mx, z0 + mz) + 3.4, mz), 0.10, 7.6, HdProps.material("Holz_Verwittert"), "y", st_, 0.075, 12)
			box(Vector3(mx, _hoehe(mx, z0 + mz) + 6.6, mz), Vector3(1.5, 0.1, 0.1), HdProps.material("Holz_Verwittert"), false, st_)
		for g_ in st_.find_children("*", "GeometryInstance3D", true, false):
			(g_ as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	schieben(0.0)

# Landschaft weiterschieben (die Strecke kommt von vorn, −z, und zieht nach +z)
func schieben(dt: float) -> void:
	weg = fposmod(weg + fahrt * dt, STUECK * STUECKE)
	for s in stuecke.size():
		var z := fposmod(s * STUECK + weg, STUECK * STUECKE)
		(stuecke[s] as Node3D).position.z = z - STUECK * (STUECKE - 1.5) - 40.0

func map_info() -> Dictionary:
	return {}
