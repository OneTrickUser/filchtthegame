# Lebendige Wiese auf den Ländereien (nicht im Winter): dichtes Gras aus echten Halmen rund um die Kamera, dahinter gröbere Büschel, Blumenfelder, Büsche mit Ginster,
# Farn am Waldrand, Schilf am See. Die Felder (8 × 8 m) entstehen erst, wenn man in die Nähe kommt, und verschwinden wieder. Modelle: tools/build_wiese.py
class_name Wiese
extends Node3D

const F := 8.0                          # Feldgröße
const NAH := 23.0
const FERN := 52.0
const BLUMEN := ["Blume_Gaense", "Blume_Butter", "Blume_Glocke", "Blume_Mohn", "Blume_Distel", "Blume_Fingerhut"]
static var dichte := 1.0                # nach Grafikstufe (Settings)

var gr: Grounds
var g
var felder := {}                        # Vector2i → { n Node3D, nah bool }
var bluehend: Array = []                # Orte mit Blumen (für die Schmetterlinge)
var m_nah: ShaderMaterial
var m_fern: ShaderMaterial
var m_blume: ShaderMaterial
var buesche: Array = []
var _t := 0.0
static var _netz := {}

func setup(grounds: Grounds) -> void:
	gr = grounds
	g = gr.g
	name = "Wiese"
	m_nah = _mat(Vector2(15.0, NAH), Vector2(-2, -1), 1.0)
	m_fern = _mat(Vector2(36.0, FERN - 2.0), Vector2(11.0, 19.0), 1.0)
	m_blume = _mat(Vector2(34.0, 46.0), Vector2(-2, -1), 0.0)
	_buesche()
	_schilf()

func _mat(aus: Vector2, ein: Vector2, gras: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/wiese.gdshader")
	m.set_shader_parameter("aus", aus)
	m.set_shader_parameter("ein", ein)
	m.set_shader_parameter("gras", gras)
	return m

# Netz mit Material: je Material eigene Kopie
func _mesh(nm: String, m: Material) -> Mesh:
	var k := "%s|%d" % [nm, m.get_instance_id()]
	if not _netz.has(k):
		var q: Mesh = (HdProps.mesh(nm) as Mesh).duplicate()
		for i in q.get_surface_count():
			q.surface_set_material(i, m)
		_netz[k] = q
	return _netz[k]

func _viele(eltern: Node3D, nm: String, m: Material, xf: Array, weit: float) -> void:
	if xf.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _mesh(nm, m)
	mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visibility_range_end = weit + F
	eltern.add_child(n)

# Wo darf etwas wachsen? rand = Abstand zu Wegen
func frei(x: float, z: float, rand := 1.55) -> bool:
	if x < -74.0 or x > 93.0 or z < -41.0 or z > 121.0 or (x > 14.0 and z > 64.0 and gr.see(x, z) > -1.2) or gr._near_path(Vector2(x, z), rand):
		return false
	return not _bau(x, z, 0.0)

func _bau(x: float, z: float, d: float) -> bool:
	return Vector2(x - Grounds.HUT.x, z - Grounds.HUT.z).length() < 4.6 + d or (absf(x - Grounds.PATCH.x) < 4.4 + d and absf(z - Grounds.PATCH.z) < 3.9 + d) or (absf(x - 40.5) < 12.0 + d and absf(z + 22.0) < 3.7 + d) \
		or Vector2(x + 58.0, z + 36.0).length() < 4.6 + d or (absf(x - 64.0) < 4.6 + d and absf(z - 66.0) < 3.8 + d) or Vector2(x, z + 40.0).length() < 5.0 + d or Vector2(x - Weide.ORT.x, z - Weide.ORT.z).length() < 1.7 + d

func _process(dt: float) -> void:
	if g == null or g.active == null:
		return
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null or absf(cam.global_position.y - Grounds.Y) > 60.0:
		visible = false
		return
	visible = true
	var w: Vector3 = g.filch.global_position
	for m in [m_nah, m_blume]:
		m.set_shader_parameter("wer", w)
	_t -= dt
	if _t > 0.0:
		return
	_t = 0.12
	var c := cam.global_position
	var mi := Vector2i(floori(c.x / F), floori(c.z / F))
	var soll: Array = []
	var r := ceili(FERN / F)
	for j in range(-r, r + 1):
		for i in range(-r, r + 1):
			var k := mi + Vector2i(i, j)
			var d := Vector2((k.x + 0.5) * F - c.x, (k.y + 0.5) * F - c.z).length()
			if d < FERN + 3.0 and (k.x + 1) * F > -74.0 and k.x * F < 93.0 and (k.y + 1) * F > -41.0 and k.y * F < 121.0:
				var nah := d < NAH + F * 0.72
				if not felder.has(k) or (nah and not felder[k].nah):
					soll.append([d, k, nah])
	soll.sort_custom(func(a, b): return a[0] < b[0])
	var viel: int = 400 if soll.size() > 40 else 4                 # gerade angekommen: alles auf einmal (hinter der Blende)
	for i in mini(viel, soll.size()):
		_feld(soll[i][1], soll[i][2])
	for k: Vector2i in felder.keys():
		var d := Vector2((k.x + 0.5) * F - c.x, (k.y + 0.5) * F - c.z).length()
		if d > FERN + F * 2.0:
			felder[k].n.queue_free()
			felder.erase(k)
		elif felder[k].nah and d > NAH + F * 2.2:
			felder[k].nah = false
			if is_instance_valid(felder[k].dicht):
				felder[k].dicht.queue_free()

func _feld(k: Vector2i, nah: bool) -> void:
	var neu := not felder.has(k)
	if neu:
		var n := Node3D.new()
		add_child(n)
		felder[k] = { "n": n, "nah": false, "dicht": null }
	var e: Dictionary = felder[k]
	var rng := RandomNumberGenerator.new()
	var x0 := k.x * F
	var z0 := k.y * F
	# Wege und Bauten nur prüfen, wenn überhaupt welche in der Nähe sind
	var mitte := Vector2(x0 + F / 2, z0 + F / 2)
	var eng: bool = gr._near_path(mitte, F * 0.71 + 1.6) or _bau(mitte.x, mitte.y, F * 0.71) or mitte.x > 86.0 or mitte.x < -67.0 or mitte.y < -34.0 or mitte.y > 114.0 or (mitte.x > 8.0 and mitte.y > 58.0)
	var ort := func(rand: float) -> Vector3:
		var x := x0 + rng.randf() * F
		var z := z0 + rng.randf() * F
		if eng and not frei(x, z, rand):
			return Vector3.INF
		return Vector3(x, gr.gelaende(x, z) + Grounds.Y - 0.015, z)
	if neu:
		rng.seed = hash(k) + 3
		var weit: Array = []
		for i in int(230 * dichte):
			var p: Vector3 = ort.call(1.6)
			if p != Vector3.INF:
				var s := rng.randf_range(0.8, 1.35)
				weit.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * (0.75 + 0.6 * _wuchs(p)), s)), p))
		_viele(e.n, "Gras_Fern", m_fern, weit, FERN)
		_blumen(k, e.n, rng, ort)
	if nah and not e.nah:
		e.nah = true
		var d := Node3D.new()
		e.n.add_child(d)
		e.dicht = d
		rng.seed = hash(k) + 11
		var l := { "Gras_Kurz": [], "Gras_Lang": [], "Gras_Rispe": [] }
		for i in int(430 * dichte):
			var p: Vector3 = ort.call(1.45)
			if p == Vector3.INF:
				continue
			var h := _wuchs(p)
			var art := "Gras_Kurz" if rng.randf() > h * 0.75 else ("Gras_Rispe" if rng.randf() < 0.22 * h else "Gras_Lang")
			var s := rng.randf_range(0.8, 1.3)
			l[art].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.75, 1.15), s)), p))
		for a in l:
			_viele(d, a, m_nah, l[a], NAH)

# 0 kurz gefressen … 1 hohes Gras (große weiche Flecken)
func _wuchs(p: Vector3) -> float:
	return clampf(0.42 + 1.5 * gr._nz.get_noise_2d(p.x * 5.0 + 31.0, p.z * 5.0), 0.0, 1.0)

func _blumen(k: Vector2i, eltern: Node3D, rng: RandomNumberGenerator, ort: Callable) -> void:
	var l := {}
	var dazu := func(nm: String, p: Vector3, s: float):
		if not l.has(nm):
			l[nm] = []
		l[nm].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), p))
	var wald: bool = k.x * F < -50.0
	for _i in (1 if rng.randf() < 0.55 else 0) + (1 if rng.randf() < 0.22 else 0):                 # Blumenfeld: eine Art, dicht in der Mitte
		var m: Vector3 = ort.call(2.2)
		if m == Vector3.INF:
			continue
		var art: String = BLUMEN[[0, 0, 0, 1, 1, 1, 2, 2, 3, 4, 5][rng.randi() % 11]]
		var gross: bool = art in ["Blume_Distel", "Blume_Fingerhut"]
		for i in int((rng.randi_range(3, 6) if gross else rng.randi_range(9, 26)) * lerpf(0.6, 1.0, dichte)):
			var a := rng.randf() * TAU
			var r := rng.randf_range(0.0, 1.0) * (1.3 if gross else 2.6)
			var x: float = m.x + cos(a) * r
			var z: float = m.z + sin(a) * r
			if frei(x, z, 1.7):
				dazu.call(art, Vector3(x, gr.gelaende(x, z) + Grounds.Y - 0.01, z), rng.randf_range(0.8, 1.2))
		bluehend.append(m)
		if bluehend.size() > 60:
			bluehend.pop_front()
	if gr._nz.get_noise_2d(k.x * 24.0 + 70.0, k.y * 24.0) > 0.16:           # Heidekraut
		for i in int(26 * dichte):
			var p: Vector3 = ort.call(1.8)
			if p != Vector3.INF:
				dazu.call("Heide", p, rng.randf_range(0.8, 1.5))
	for i in (rng.randi_range(3, 9) if wald else (2 if rng.randf() < 0.12 else 0)):
		var p: Vector3 = ort.call(2.0)
		if p != Vector3.INF:
			dazu.call("Farn", p, rng.randf_range(0.8, 1.4))
	for nm in l:
		_viele(eltern, nm, m_blume, l[nm], 46.0)

# ---------------- Büsche: in kleinen Gruppen, manche blühen gelb (Ginster) ----------------
const RUHIG := [Vector2(-28, 27), Vector2(5, 100), Vector2(0, -36), Vector2(46, 36), Vector2(20, 28), Vector2(62, 74), Vector2(-20, 32), Vector2(-46, 30), Vector2(74, 6), Vector2(-52, 52)]      # Schauplätze: Platz lassen
func _buesche() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1992
	var l := { "Busch_A": [], "Busch_B": [] }
	var gelb: Array = []
	var n := 0
	for v_ in 700:
		if n >= 24:
			break
		var c := Vector2(rng.randf_range(-66.0, 86.0), rng.randf_range(-34.0, 116.0))
		if not frei(c.x, c.y, 4.2) or _bau(c.x, c.y, 5.0):
			continue
		var stoert := Geometry2D.get_closest_point_to_segment(c, Vector2(37, 42), Vector2(9, 29)).distance_to(c) < 6.5
		for q in RUHIG:
			stoert = stoert or c.distance_to(q) < 9.0
		for q in Norbert.PLAETZE:
			stoert = stoert or c.distance_to(Vector2(q.x, q.z)) < 4.5
		for q in buesche:
			stoert = stoert or c.distance_to(Vector2(q.x, q.z)) < 9.0
		if stoert:
			continue
		n += 1
		var ginster := rng.randf() < 0.45
		for i in rng.randi_range(1, 4):
			var p := c + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0.0 if i == 0 else 1.0, 0.2 if i == 0 else 2.1)
			if not frei(p.x, p.y, 3.2):
				continue
			var s := rng.randf_range(0.7, 1.45)
			var y: float = gr.gelaende(p.x, p.y)
			var t := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.8, 1.1), s)), Vector3(p.x, y + Grounds.Y - 0.10 * s, p.y))
			l["Busch_A" if ginster or rng.randf() < 0.5 else "Busch_B"].append(t)
			if ginster:
				gelb.append(t)
			buesche.append(t.origin)
			if s > 0.85:
				var h := 0.52 * s
				gr.castle.add_box_collider({ "minX": p.x - h, "maxX": p.x + h, "minZ": p.y - h, "maxZ": p.y + h, "top": Grounds.Y + y + 0.9 * s, "bottom": Grounds.Y - 0.2 }, true, 5)
	for nm in l:
		if not l[nm].is_empty():
			add_child(HdPlants.many(nm, l[nm], { "bright": 1.35, "through": 0.75, "innen": 0.75 }))
	var m := _mat(Vector2(80.0, 100.0), Vector2(-2, -1), 0.0)
	_viele(self, "Ginster_Blueten", m, gelb, 100.0)

func _schilf() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var l: Array = []
	for i in 5200:
		var x := rng.randf_range(14.0, 94.0)
		var z := rng.randf_range(66.0, 124.0)
		var s: float = gr.see(x, z)
		if s < -0.7 or s > 1.5 or gr._nz.get_noise_2d(x * 4.0, z * 4.0) < 0.02 or absf(x - 64.0) < 7.5:
			continue
		var k := rng.randf_range(0.7, 1.15)
		l.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(k, k * rng.randf_range(0.8, 1.1), k)), Vector3(x, gr.gelaende(x, z) + Grounds.Y, z)))
	var m := _mat(Vector2(70.0, 95.0), Vector2(-2, -1), 0.0)
	_viele(self, "Schilf", m, l, 95.0)
