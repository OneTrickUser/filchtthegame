# Quidditch an Spieltagen: acht Spieler auf Besen kreisen über dem Feld, werfen sich den Quaffel zu und treffen (selten) die Ringe.
# Entsteht nur, wenn Filch bei Tag in der Nähe ist (Feld._process), und verschwindet danach wieder.
class_name Quidditch
extends Node3D

const M := Vector3(150.0, Grounds.Y + 11.0, 10.0)        # Mitte des Feldes, Flughöhe
const ROT := ["g_harry", "g_ginny", "fred", "george"]
const GRUEN := ["g_draco", "s1", "s5", "s3"]
const SPRUCH := ["„Gryffindor im Ballbesitz! Slytherin im Besitz schlechter Manieren!“", "„Und Potter fliegt … gegen NICHTS! Heute mal nichts!“", "„Klatscher! Klatscher! Der war für die Zähne!“",
	"„Unter der Tribüne steht der Hausmeister. Winkt ihm mal alle! … Er winkt nicht zurück.“", "„Malfoy hat den Schnatz gesehen! Nein. Das war ein Bonbonpapier.“", "„Professor McGonagall, ich sage nur, was ALLE denken!“",
	"„Madam Hooch pfeift. Keiner weiß, wieso. Sie auch nicht.“", "„Wer Popcorn wirft, fegt es auf! … Hahaha! Nein. Das macht Filch.“"]

var g
var reiter: Array = []         # { n, z, v, team }
var quaffel: MeshInstance3D
var schnatz: Node3D
var hat := 0                   # wer den Quaffel hat (Index) oder -1 im Flug
var ball_v := Vector3.ZERO
var ball_t := 0.0
var wurf_ziel := -1            # Index des Fängers, -2 = Ring
var stand := [0, 0]
var sag := 6.0
var t := 0.0
var rng := RandomNumberGenerator.new()

func setup(game) -> void:
	g = game
	name = "Quidditch"
	rng.randomize()
	for i in 8:
		var team := i / 4
		var name_: String = (ROT if team == 0 else GRUEN)[i % 4]
		if int(g.chapter) == 10:                 # neunzehn Jahre später spielt niemand mehr davon
			name_ = "s%d" % i
		elif not Zeit.ist(name_, int(g.chapter)):
			name_ = "g_ron" if name_ == "fred" else "s2"
		var n := Puppe.besenreiter(name_, true)
		add_child(n)
		# Umhang in Mannschaftsfarbe
		var tuch := MeshInstance3D.new()
		tuch.mesh = _tuch()
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.55, 0.03, 0.04) if team == 0 else Color(0.03, 0.30, 0.12)
		m.roughness = 0.9
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		tuch.material_override = m
		tuch.position = Vector3(0, 0.55, 0.12)
		n.add_child(tuch)
		n.global_position = _punkt()
		reiter.append({ "n": n, "z": _punkt(), "v": Vector3(0, 0, 6), "team": team, "tuch": tuch })
	quaffel = MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.16
	s.height = 0.32
	quaffel.mesh = s
	var qm := StandardMaterial3D.new()
	qm.albedo_color = Color(0.45, 0.05, 0.04)
	qm.roughness = 0.55
	quaffel.material_override = qm
	add_child(quaffel)
	schnatz = MeshInstance3D.new()
	var k := SphereMesh.new()
	k.radius = 0.05
	k.height = 0.1
	(schnatz as MeshInstance3D).mesh = k
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(1.0, 0.75, 0.2)
	gm.metallic = 0.9
	gm.roughness = 0.2
	gm.emission_enabled = true
	gm.emission = Color(1.0, 0.7, 0.15)
	gm.emission_energy_multiplier = 1.4
	(schnatz as MeshInstance3D).material_override = gm
	add_child(schnatz)
	_publikum()

# ---------------- Zuschauer auf den Türmen: einmal in Jubelpose gebackene Schüler, viele Kopien, hüpfen bei Toren
static var _fans: Array = []           # je Schüler: [[Mesh, Lage], …]
var fan_mm: Array = []                 # { mm: [MultiMesh, …], teile: [Transform3D, …], x: [Transform3D, …] }
var jubel := 0.0

func _publikum() -> void:
	if DisplayServer.get_name() == "headless":     # ohne Grafik lässt sich nichts backen
		return
	for i in range(_fans.size(), 8):   # eins pro Bild, damit nichts ruckelt
		await get_tree().process_frame
		if not is_inside_tree():
			return
		var p := Puppe.new("s%d" % i, true)
		add_child(p.model)
		p.model.global_position = M - Vector3(0, 60, 0)
		p.model.process_mode = Node.PROCESS_MODE_DISABLED
		if i % 2 == 0:                 # beide Arme hoch
			p.pose(Vector3(-0.08, 0, 0), Vector3(-0.1, 0, 0), [Vector3(-2.7, 0, 0.25), Vector3(-2.7, 0, -0.25)], [Vector3.ZERO, Vector3.ZERO], [-0.3, -0.3], [0.0, 0.0])
		else:                          # eine Faust hoch
			p.pose(Vector3(0.06, 0.12, 0), Vector3(0, 0.1, 0), [Vector3(-0.7, 0, 0.1), Vector3(-2.5, 0, -0.2)], [Vector3.ZERO, Vector3.ZERO], [-0.9, -0.7], [0.0, 0.0])
		p.sk.force_update_all_bone_transforms()
		await get_tree().process_frame             # Pose muss erst beim Zeichner ankommen
		if not is_inside_tree():
			return
		var teile := []
		for mi: MeshInstance3D in p.model.find_children("*", "MeshInstance3D", true, false):
			if not mi.visible or mi.skin == null:
				continue
			var am: ArrayMesh = mi.bake_mesh_from_current_skeleton_pose()
			if am == null:
				continue
			am = _duenn(am, mi)
			teile.append([am, p.model.global_transform.affine_inverse() * mi.global_transform])
		_fans.append(teile)
		p.model.queue_free()
	if not is_inside_tree():
		return
	var lagen := []
	for i in 8:
		lagen.append([])
	var c := Vector3(M.x, Grounds.Y, M.z)
	for i in 12:                       # dieselben Türme wie in Grounds._pitch()
		var a := float(i) / 12.0 * TAU
		var o := c + Vector3(cos(a) * 48.0, 10.4, sin(a) * 30.0)
		var yaw: float = round(atan2(c.x - o.x, c.z - o.z) / (PI / 2)) * (PI / 2)
		var b := Basis(Vector3.UP, yaw)
		for k in 7:
			if rng.randf() < 0.12:
				continue
			var l := Vector3(-2.55 + k * 1.7, 0, 2.75) if k < 4 else Vector3(-1.7 + (k - 4) * 1.7, 0, 1.55)
			l += Vector3(rng.randf_range(-0.25, 0.25), 0, rng.randf_range(-0.15, 0.1))
			lagen[rng.randi() % 8].append(Transform3D(b * Basis(Vector3.UP, rng.randf_range(-0.35, 0.35)), o + b * l))
	for i in 8:
		var f := { "mm": [], "teile": [], "x": lagen[i] }
		for e in _fans[i]:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = e[0]
			mm.instance_count = lagen[i].size()
			var n := MultiMeshInstance3D.new()
			n.multimesh = mm
			n.custom_aabb = AABB(Vector3(M.x - 55, Grounds.Y, M.z - 37), Vector3(110, 16, 74))
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.top_level = true
			add_child(n)
			n.global_transform = Transform3D.IDENTITY
			f.mm.append(mm)
			f.teile.append(e[1])
		fan_mm.append(f)
	_huepfen()

# weniger Dreiecke: die Zuschauer sieht man nie aus der Nähe (höchstens ein Fünftel der Vorlage)
static func _duenn(am: ArrayMesh, mi: MeshInstance3D) -> ArrayMesh:
	var im := ImporterMesh.new()
	for k in am.get_surface_count():
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, am.surface_get_arrays(k))
	im.generate_lods(60.0, 25.0, [])
	var neu := ArrayMesh.new()
	for k in am.get_surface_count():
		var stoff: String = mi.mesh.surface_get_material(k).resource_name
		if stoff == "Braue":
			continue
		var arr: Array = am.surface_get_arrays(k)
		var alt: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		if stoff == "Haare":               # Haarkarten lassen sich nicht vereinfachen: nur jede dritte Strähne
			var ix := PackedInt32Array()
			var karte := 0
			for d in range(0, alt.size(), 3):
				if d > 0:
					var vor := alt.slice(d - 3, d)
					if not (alt[d] in vor or alt[d + 1] in vor or alt[d + 2] in vor):
						karte += 1
				if karte % 3 == 0:
					ix.append_array(alt.slice(d, d + 3))
			arr[Mesh.ARRAY_INDEX] = ix
		else:
			for l in im.get_surface_lod_count(k):
				var ix := im.get_surface_lod_indices(k, l)
				if ix.size() < alt.size() / 10 or ix.size() < 60:
					break
				arr[Mesh.ARRAY_INDEX] = ix
				if ix.size() <= alt.size() / 5:
					break
		neu.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		neu.surface_set_material(neu.get_surface_count() - 1, mi.get_active_material(k))
	return neu

func _huepfen() -> void:
	for i in fan_mm.size():
		var f: Dictionary = fan_mm[i]
		for j in f.x.size():
			var ph: float = t * 6.0 + i * 1.7 + j * 2.3
			var h: float = maxf(0.0, sin(ph)) * (0.05 + 0.22 * jubel) if jubel > 0.02 or (i + j) % 3 == 0 else 0.0
			var x: Transform3D = f.x[j]
			x.origin.y += h
			for k in f.mm.size():
				(f.mm[k] as MultiMesh).set_instance_transform(j, x * f.teile[k])

# wehender Umhang: gewölbtes Stück Stoff nach hinten
static var _stoff: ArrayMesh
static func _tuch() -> ArrayMesh:
	if _stoff:
		return _stoff
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var p := func(u: float, v: float) -> Vector3: return Vector3((u - 0.5) * (0.34 + 0.5 * v), -0.10 * v + 0.05 * sin(v * 7.0) + 0.05 * cos(u * 9.0) * v - 0.14 * absf(u - 0.5) * 2.0, -v * 1.15)
	for i in 6:
		for j in 8:
			var a := Vector2(i / 6.0, j / 8.0)
			var q := [p.call(a.x, a.y), p.call(a.x + 1 / 6.0, a.y), p.call(a.x + 1 / 6.0, a.y + 0.125), p.call(a.x, a.y + 0.125)]
			for e in [0, 1, 2, 0, 2, 3]:
				st.set_smooth_group(0)
				st.add_vertex(q[e])
	st.index()
	st.generate_normals()
	_stoff = st.commit()
	return _stoff

func _punkt() -> Vector3:
	var a := rng.randf() * TAU
	return M + Vector3(cos(a) * rng.randf_range(4.0, 36.0), rng.randf_range(-6.0, 6.0), sin(a) * rng.randf_range(3.0, 19.0))

func _ring(team: int) -> Vector3:      # Rot greift die Ringe bei +x an, Grün die bei −x
	var k := rng.randi_range(0, 2)
	return Vector3(150.0 + (40.0 if team == 0 else -40.0), Grounds.Y + (15.0 if k == 1 else 12.0), 10.0 + (k - 1) * 7.0)

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	t += dt
	for i in reiter.size():
		var r: Dictionary = reiter[i]
		var n: Node3D = r.n
		var d: Vector3 = r.z - n.global_position
		if d.length() < 3.0 or rng.randf() < dt * 0.06:
			r.z = _punkt() if i != hat else _ring(r.team).lerp(M, 0.25)
		var soll: Vector3 = d.normalized() * (11.0 if i == hat else 8.5)
		var alt: Vector3 = r.v
		r.v = alt.lerp(soll, 1.0 - exp(-1.3 * dt))
		n.global_position += r.v * dt
		n.global_position.y = clampf(n.global_position.y, Grounds.Y + 3.5, Grounds.Y + 22.0)
		var f: Vector3 = (r.v as Vector3).normalized()
		var kurve: float = alt.cross(r.v).y / maxf(0.001, dt) * 0.012
		n.global_basis = Basis.looking_at(-f, Vector3.UP).rotated(f, clampf(-kurve, -0.9, 0.9))
		(r.tuch as Node3D).rotation.x = 0.10 * sin(t * 9.0 + i)
	jubel = maxf(0.0, jubel - dt * 0.22)
	_huepfen()
	_ball(dt)
	schnatz.global_position = M + Vector3(cos(t * 0.9) * 26.0 + sin(t * 3.7) * 3.0, sin(t * 1.7) * 5.0 + cos(t * 5.1), sin(t * 1.3) * 14.0 + cos(t * 4.3) * 2.0)
	sag -= dt
	if sag <= 0.0:
		sag = rng.randf_range(15.0, 24.0)
		if g.state == "play" and not g.ui.dialog_active and not g.control_lock and g.filch.global_position.distance_to(M) < 85.0:
			var sp: Array = SPRUCH.filter(func(x): return int(g.chapter) != 10 or not (x.contains("Malfoy") or x.contains("Potter")))
			g.ui.toast("[i]Stadionsprecher: %s[/i]" % sp.pick_random(), 3.4)

func _ball(dt: float) -> void:
	if hat >= 0:
		var n: Node3D = reiter[hat].n
		quaffel.global_position = n.global_transform * Vector3(0.3, 0.3, 0.42)
		ball_t -= dt
		if ball_t <= 0.0:                          # abspielen oder aufs Tor werfen
			var team: int = reiter[hat].team
			var tor := _ring(team)
			if quaffel.global_position.distance_to(tor) < 17.0:
				wurf_ziel = -2
				ball_v = (tor - quaffel.global_position).normalized() * 19.0
				ball_t = quaffel.global_position.distance_to(tor) / 19.0
			else:
				wurf_ziel = team * 4 + rng.randi_range(0, 3) if rng.randf() < 0.8 else rng.randi_range(0, 7)
				ball_t = 2.4
			hat = -1
		return
	ball_t -= dt
	if wurf_ziel >= 0:
		var z: Vector3 = (reiter[wurf_ziel].n as Node3D).global_transform * Vector3(0.3, 0.3, 0.42)
		quaffel.global_position = quaffel.global_position.move_toward(z, 21.0 * dt)
		if quaffel.global_position.distance_to(z) < 0.4 or ball_t <= 0.0:
			_fang(wurf_ziel)
	else:
		quaffel.global_position += ball_v * dt
		if ball_t <= 0.0:
			var team := 0 if quaffel.global_position.x > 150.0 else 1
			if rng.randf() < 0.25:
				stand[team] += 10
				jubel = 1.0
				if g.state == "play" and g.filch.global_position.distance_to(M) < 85.0 and not g.ui.dialog_active:
					g.ui.toast("[b]TOR für %s![/b] %d : %d" % [["Gryffindor", "Slytherin"][team], stand[0], stand[1]], 2.6)
					sag = maxf(sag, 6.0)
			_fang((1 - team) * 4 + rng.randi_range(0, 3))

func _fang(i: int) -> void:
	hat = i
	ball_t = rng.randf_range(2.0, 4.5)
	reiter[i].z = _ring(reiter[i].team).lerp(M, 0.25)
