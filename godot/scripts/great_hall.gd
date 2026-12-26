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
var weihnacht := false       # Tannen an den Wänden
var pulte: Array = []        # Kapitel 4: Sitzplätze der Prüflinge bzw. Mitte der Zuschauerbänke (örtlich)

func build_feast(parent: Node3D, art := "fest") -> void:
	root = Node3D.new()
	root.name = "GreatHall"
	root.position = AT
	parent.add_child(root)
	M.floor = hd("flag", Color(0.3, 0.265, 0.22), {"rough_mul": 0.62})
	box(Vector3(0, -0.1, -L / 2), Vector3(W + 1.0, 0.2, L + 3), M.floor, false)
	_raum()
	match art:
		"pruefung": _pulte()
		"gericht": _baenke()
		"ball": _ballsaal()
		_:
			_tische()
			if weihnacht:
				var rng := RandomNumberGenerator.new()
				rng.seed = 12
				_tannen([Vector3(-8.05, 0, -11.0), Vector3(8.05, 0, -11.0), Vector3(-8.05, 0, -25.0), Vector3(8.05, 0, -25.0), Vector3(-8.05, 0, -36.0), Vector3(8.05, 0, -36.0)], 3.7, 0.98, rng)
	_podest(art == "fest")
	_kerzen()
	var rp := ReflectionProbe.new()          # Gold und Glas spiegeln die Halle statt den Nachthimmel
	rp.size = Vector3(W + 1.6, 16.0, L + 2.0)
	rp.position = Vector3(0, 7.9, -L / 2)
	rp.origin_offset = Vector3(0, -4.5, 6.0)
	rp.interior = true
	rp.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	rp.ambient_color = Color(0.32, 0.25, 0.2)
	rp.ambient_color_energy = 0.55
	rp.update_mode = ReflectionProbe.UPDATE_ONCE
	root.add_child(rp)
	for i in 6:
		var ol := OmniLight3D.new()
		ol.position = Vector3(-3.4 if i % 2 == 0 else 3.4, 6.2, -4.0 - i * 7.0)
		ol.light_color = Color(1.0, 0.72, 0.42)
		ol.light_energy = 4.4
		ol.omni_range = 16.0
		ol.light_specular = 0.25
		ol.omni_attenuation = 0.9
		ol.shadow_enabled = i == 1 or i == 5
		ol.shadow_blur = 2.0
		root.add_child(ol)

# Wände mit Maßwerkfenstern, Stirnwände, Hammerbalken-Binder unter dem verzauberten Himmel, Banner
func _raum() -> void:
	for i in 6:
		var z := -4.0 - i * 7.0
		prop("Halle_Joch_A" if i % 2 == 0 else "Halle_Joch_B", Vector3(-W / 2, 0, z), PI / 2)
		prop("Halle_Joch_B" if i % 2 == 0 else "Halle_Joch_A", Vector3(W / 2, 0, z), -PI / 2)
	prop("Halle_Pfeiler", Vector3(-W / 2, 0, -42.5), PI / 2)
	prop("Halle_Pfeiler", Vector3(W / 2, 0, -0.5), -PI / 2)
	for sx in [-1.0, 1.0]:
		for r in [[0.15, 1.3], [-43.65, 2.3]]:
			prop("Halle_Rest", Vector3(sx * W / 2, 0, r[0]), -sx * PI / 2).scale.x = r[1]
	prop("Halle_Stirn_Tuer", Vector3(0, 0, 0.8), PI)
	prop("Halle_Stirn_Fenster", Vector3(0, 0, -L - 0.8))
	var bx: Array = []
	for i in 7:
		bx.append(Transform3D(Basis(), Vector3(0, 9.02, -0.5 - i * 7.0)))
	HdProps.viele(root, "Halle_Binder", bx)
	# Hausbanner: über dem Eingang und an den Hammerbalken, das Schulwappen neben dem großen Fenster
	var hb := ["g", "h", "r", "s"]
	for i in 4:
		prop("Hallenbanner_" + hb[i], Vector3([-6.7, -3.5, 3.5, 6.7][i], 12.0, 0.6), PI)
	for q in [[-14.5, 0], [-28.5, 1]]:
		for k in 2:
			prop("Hallenbanner_" + hb[(q[1] * 2 + k)], Vector3(-7.4 if k == 0 else 7.4, 11.2, q[0] + 0.32))
	for sx in [-1.0, 1.0]:
		prop("Hallenbanner_w", Vector3(sx * 6.9, 11.6, -L - 0.5))

# Vier Haustische mit Bänken, Gedecken, Speisen und Armleuchtern
func _tische() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var tisch: Array = []
	var bank: Array = []
	var gedeck: Array = []
	var leucht: Array = []
	var fl: Array = []
	const SPEISEN := ["Speise_Braten", "Speise_Kartoffeln", "Speise_Erbsen", "Speise_Pastete", "Speise_Obst", "Speise_Brot", "Speise_Pudding", "Kanne_Gold"]
	var sp := {}
	for n in SPEISEN:
		sp[n] = []
	for tx: float in TABLE_X:
		for i in 10:
			var z := -3.5 - i * 3.0
			tisch.append(Transform3D(Basis(Vector3.UP, PI if i % 2 else 0.0), Vector3(tx, 0, z)))
			for sx in [-0.95, 0.95]:
				bank.append(Transform3D(Basis(Vector3.UP, PI if (i + int(sx > 0)) % 2 else 0.0), Vector3(tx + sx, 0, z)))
			for k in 4:
				for side in [-1.0, 1.0]:
					var gz := z - 1.12 + k * 0.75
					gedeck.append(Transform3D(Basis(Vector3.UP, side * PI / 2 + rng.randf_range(-0.05, 0.05)), Vector3(tx + side * 0.37, 0.767, gz + rng.randf_range(-0.03, 0.03))))
			leucht.append(Transform3D(Basis(Vector3.UP, rng.randf() * 1.5), Vector3(tx, 0.767, z)))
			for d in [Vector3(0, 0.36 + 0.205, 0), Vector3(0.15, 0.475, 0), Vector3(-0.15, 0.475, 0), Vector3(0, 0.475, 0.15), Vector3(0, 0.475, -0.15)]:
				fl.append((leucht[-1] as Transform3D) * d)
			var letzte := ""
			for dz in [-1.05, -0.5, 0.5, 1.05]:
				var n: String = SPEISEN[rng.randi() % SPEISEN.size()]
				if n == letzte:
					n = SPEISEN[(SPEISEN.find(n) + 1) % SPEISEN.size()]
				letzte = n
				sp[n].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU if n != "Speise_Braten" else PI / 2 + rng.randf_range(-0.2, 0.2)), Vector3(tx + rng.randf_range(-0.03, 0.03), 0.767, z + dz)))
	HdProps.viele(root, "Haustisch", tisch)
	HdProps.viele(root, "Hallenbank", bank)
	HdProps.viele(root, "Gedeck", gedeck, false)
	HdProps.viele(root, "Armleuchter", leucht)
	for n in SPEISEN:
		HdProps.viele(root, n, sp[n], false)
	HdProps.flammen(root, fl, 0.26, 0.0, [], 0.07)

# Prüfung: Einzelpulte in Reih und Glied
func _pulte() -> void:
	pulte.clear()
	var tisch: Array = []
	var hock: Array = []
	for i in 5:
		for x in [-5.1, -1.8, 1.8, 5.1]:
			var z := -8.0 - i * 5.2
			tisch.append(Transform3D(Basis(Vector3.UP, 0.0), Vector3(x, 0, z - 0.52)))
			hock.append(Transform3D(Basis(Vector3.UP, x + i), Vector3(x, 0, z)))
			pulte.append(Vector3(x, 0, z))
			add_collider(Vector3(x, 0.4, z - 0.4), Vector3(0.92, 0.8, 0.8))
	HdProps.viele(root, "Pruefungspult", tisch)
	HdProps.viele(root, "Hocker", hock)

# Verhandlung: zwei Blöcke Zuschauerbänke
func _baenke() -> void:
	pulte.clear()
	var bank: Array = []
	for i in 6:
		for x in [-3.4, 3.4]:
			for dx in [-1.4, 1.4]:
				var p := Vector3(x + dx, 0, -14.0 - i * 2.6)
				bank.append(Transform3D(Basis(Vector3.UP, PI / 2), p))
				pulte.append(p)
	HdProps.viele(root, "Hallenbank", bank)

# Geschmückte Tannen: Kugeln und Kerzen spiralförmig verteilt
func _tannen(wo: Array, hoch: float, breit_max: float, rng: RandomNumberGenerator) -> void:
	var tanne := HdPlants.mesh("Tanne_B", { "snow": 0.55 }).get_aabb()
	var k := hoch / tanne.end.y
	var breit := minf(breit_max, maxf(tanne.size.x, tanne.size.z) * 0.5 * k)
	var kugeln: Array = []
	var farben: Array = []
	var fl: Array = []
	for p: Vector3 in wo:
		root.add_child(HdPlants.make("Tanne_B", p, rng.randf() * TAU, k, { "snow": 0.55 }))
		add_collider(p + Vector3(0, 1.0, 0), Vector3(breit * 1.1, 2.0, breit * 1.1))
		for i in 54:
			var f := (i + 0.5) / 54.0
			var y := lerpf(0.75, hoch * 0.95, 1.0 - pow(1.0 - f, 1.5))
			var a := i * 2.39996 + rng.randf() * 0.4
			var r := breit * (1.0 - y / hoch) * rng.randf_range(0.97, 1.10)
			var q := p + Vector3(cos(a) * r, y, sin(a) * r)
			if i % 3 == 0:
				fl.append(q + Vector3(0, 0.08, 0))
			else:
				kugeln.append(Transform3D(Basis().scaled(Vector3.ONE * rng.randf_range(0.8, 1.25)), q))
				farben.append([Color(0.95, 0.66, 0.22), Color(0.82, 0.86, 0.92), Color(0.55, 0.72, 0.95)][i % 3 if rng.randf() < 0.7 else 0])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var sp := SphereMesh.new()
	sp.radius = 0.075
	sp.height = 0.15
	sp.radial_segments = 20
	sp.rings = 10
	var km := StandardMaterial3D.new()
	km.vertex_color_use_as_albedo = true
	km.metallic = 0.55
	km.roughness = 0.16
	sp.material = km
	mm.mesh = sp
	mm.instance_count = kugeln.size()
	for i in kugeln.size():
		mm.set_instance_transform(i, kugeln[i])
		mm.set_instance_color(i, farben[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	root.add_child(mi)
	HdProps.flammen(root, fl, 0.85, 0.0, [], 0.22)

# Weihnachtsball: Tanzfläche frei, Bänke an den Wänden, verschneite Tannen mit Kugeln und Kerzen, Schnee vom Zauberhimmel
func _ballsaal() -> void:
	pulte.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 25
	var bank: Array = []
	for sx in [-1.0, 1.0]:
		for z in [-14.0, -16.9, -23.6, -26.5]:
			bank.append(Transform3D(Basis(Vector3.UP, PI if sx > 0 else 0.0), Vector3(sx * 7.75, 0, z)))
	HdProps.viele(root, "Hallenbank", bank)
	var wo: Array = []
	for sx in [-1.0, 1.0]:
		for z in [-10.2, -20.3, -30.6]:
			wo.append(Vector3(sx * 7.1, 0, z))
	_tannen(wo, 5.6, 1.45, rng)
	for sx in [-1.0, 1.0]:       # kühles Winterlicht zwischen den Tannen
		var ol := OmniLight3D.new()
		ol.position = Vector3(sx * 4.6, 3.4, -21.0)
		ol.light_color = Color(0.62, 0.78, 1.0)
		ol.light_energy = 2.6
		ol.omni_range = 13.0
		root.add_child(ol)
	var s := GPUParticles3D.new()
	s.amount = 700
	s.lifetime = 9.0
	s.preprocess = 9.0
	s.visibility_aabb = AABB(Vector3(-10, -10, -22), Vector3(20, 14, 44))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(W * 0.45, 0.2, L * 0.44)
	pm.direction = Vector3.DOWN
	pm.spread = 12.0
	pm.initial_velocity_min = 0.5
	pm.initial_velocity_max = 0.75
	pm.gravity = Vector3.ZERO
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.25
	pm.turbulence_noise_scale = 3.0
	pm.scale_min = 0.6
	pm.scale_max = 1.5
	var gr := Gradient.new()       # schmilzt kurz über den Köpfen
	gr.offsets = PackedFloat32Array([0.0, 0.1, 0.8, 1.0])
	gr.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.8), Color(1, 1, 1, 0)])
	var gt := GradientTexture1D.new()
	gt.gradient = gr
	pm.color_ramp = gt
	s.process_material = pm
	var q2 := QuadMesh.new()
	q2.size = Vector2.ONE * 0.065
	var sm := StandardMaterial3D.new()
	sm.albedo_texture = Station.puff_tex()
	sm.vertex_color_use_as_albedo = true
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	q2.material = sm
	s.draw_pass_1 = q2
	s.position = Vector3(0, 8.2, -L / 2)
	root.add_child(s)

# Podest mit Lehrertisch, Eulenpult und den Stundengläsern der Häuser
func _podest(gedeckt := true) -> void:
	var pd := prop("Podest", Vector3(0, 0, -L + 1.83))
	pd.scale = Vector3(1.02, 1.0, 1.05)
	prop("Lehrertisch", Vector3(0, 0.5, -L + 2.6))
	prop("Tischlaeufer", Vector3(0, 0.5, -L + 2.6))
	prop("Eulenpult", Vector3(-4.9, 0.5, -L + 4.0))
	var fl: Array = []
	for x in ([-4.4, -2.25, -0.75, 0.95, 2.6, 4.5] if gedeckt else [-5.2, 5.2]):
		prop("Armleuchter", Vector3(x, 1.305, -L + 2.45), x)
		for d in [Vector3(0, 0.565, 0), Vector3(0.15, 0.475, 0), Vector3(-0.15, 0.475, 0), Vector3(0, 0.475, 0.15), Vector3(0, 0.475, -0.15)]:
			fl.append(Vector3(x, 1.305, -L + 2.45) + Basis(Vector3.UP, x) * d)
	HdProps.flammen(root, fl, 0.26, 0.0, [], 0.07)
	if gedeckt:
		for x in [-3.0, -1.5, 0.0, 1.8, 3.4]:
			prop("Gedeck", Vector3(x, 1.305, -L + 2.3), PI)
	var q := ["Speise_Obst", "Speise_Pastete", "Speise_Braten", "Speise_Brot", "Speise_Pudding", "Kanne_Gold", "Speise_Kartoffeln"]
	for i in (q.size() if gedeckt else 0):
		prop(q[i], Vector3(-5.2 + i * 1.72, 1.305, -L + 2.86), i * 0.7)
	for i in 4:
		var p := Vector3(-8.25 if i < 2 else 8.25, 0, -36.6 - (i % 2) * 1.5)
		prop("Stundenglas", p, PI / 2)
		var e: StandardMaterial3D = HdProps.material("Edelstein").duplicate()
		e.albedo_color = [Color(0.65, 0.02, 0.03), Color(0.85, 0.55, 0.06), Color(0.04, 0.12, 0.6), Color(0.02, 0.4, 0.12)][i]
		e.emission = e.albedo_color * 0.7
		prop("Edelsteine", p, i * 1.1, { "mat": { "Edelstein": e } })

# Schwebende Kerzen: wippen sacht unter dem Himmel
func _kerzen() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = HdProps.mesh("Schwebekerze").duplicate()
	var km := ShaderMaterial.new()
	km.shader = load("res://shaders/schwebekerze.gdshader")
	mm.mesh.surface_set_material(0, km)
	mm.instance_count = 240
	var pt: Array = []
	var ph: Array = []
	for i in 240:
		var p := Vector3(rng.randf_range(-W / 2 + 1.0, W / 2 - 1.0), rng.randf_range(4.2, 8.2), rng.randf_range(-L + 1.0, -1.0))
		if absf(p.x) > 6.0 and (absf(p.z + 14.2) < 0.8 or absf(p.z + 28.2) < 0.8):
			p.z += 1.8
		var f := rng.randf() * TAU
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, f), p))
		mm.set_instance_custom_data(i, Color(f, 0, 0, 0))
		pt.append(p + Vector3(0, 0.345, 0))
		ph.append(f)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	HdProps.flammen(root, pt, 0.5, 0.05, ph, 0.12)

# Schüler auf die Bänke setzen , Lehrer an den Lehrertisch
func seat(g) -> void:
	var k := 0
	for tx in TABLE_X:
		for side in [-1.0, 1.0]:
			var z := -3.6 - fmod(k * 0.37, 0.6)
			while z > -31.0:
				var file: String = STUDENTS[k % (8 if g and int(g.chapter) == 10 else STUDENTS.size())]
				var hd_s := Leute.has(file)
				var n := _npc(file, Vector3(tx + side * 0.95, 0.0 if hd_s else -0.36, z), atan2(-side, 0.0), "student", true)
				if hd_s:                    # HD-Figuren sitzen richtig auf der Bank
					n.rig.sit = 1.0
					n.rig.seat_h = 0.44
				n.rig.idle_type = "talk" if k % 3 == 0 else "listen"
				k += 1
				z -= 1.55 + fmod(k * 0.53, 0.6)
	# Lehrer sitzen auf Stühlen, Dumbledore in der Mitte auf seinem goldenen Lehnstuhl
	var kap := int(g.chapter) if g else 1
	var chef := Zeit.leiter(kap)
	var staff := [["g_mcgonagall", -3.0], ["g_snape", -1.5], [chef, 0.0], ["g_hagrid", 1.8], [Zeit.tisch(kap), 3.4]]
	if kap == 10:
		staff[0][0] = "g_trelawney"
		staff[1][0] = "g_neville"             # Professor Longbottom, Kräuterkunde
	elif Zeit.trauer(kap):
		staff[0][0] = "g_trelawney"
		staff.remove_at(1)
	for s in staff:
		var dd: bool = s[0] == chef
		var x: float = s[1]
		var cz := -L + 1.72
		prop("Thron" if dd else "Lehrerstuhl", Vector3(x, 0.5, cz - 0.04), 0.0, { "scale": 1.35 if s[0] == "g_hagrid" else 1.0 })
		var n := _npc(s[0], Vector3(x, 0.5, cz), 0.0, "adult")
		n.rig.sit = 1.0
		n.rig.seat_h = 0.60 if s[0] == "g_hagrid" else 0.45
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
