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
				if g.state == "play" and g.filch.global_position.distance_to(M) < 85.0 and not g.ui.dialog_active:
					g.ui.toast("[b]TOR für %s![/b] %d : %d" % [["Gryffindor", "Slytherin"][team], stand[0], stand[1]], 2.6)
					sag = maxf(sag, 6.0)
			_fang((1 - team) * 4 + rng.randi_range(0, 3))

func _fang(i: int) -> void:
	hat = i
	ball_t = rng.randf_range(2.0, 4.5)
	reiter[i].z = _ring(reiter[i].team).lerp(M, 0.25)
