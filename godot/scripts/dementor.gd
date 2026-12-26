# Dementor: schwebt seine Runde, wird vom nächsten Unglücklichen angezogen und meidet helles Licht (brennende Laternen).
class_name Dementor
extends Node3D

var g
var bahn: Array = []           # Runde (Weltpunkte)
var i := 0
var t := 0.0
var lichter: Callable          # -> Array[Vector3] der brennenden Laternen
var reichweite := 9.0
var tempo := 1.5
var jagt := false
var arme: Array = []
var leib: Node3D
var yaw := 0.0
var satt := 0.0                # > 0: hat gerade genug von Filch

func setup(game, runde: Array, phase := 0.0) -> void:
	g = game
	bahn = runde
	t = phase * 7.0
	leib = Node3D.new()
	add_child(leib)
	leib.add_child(HdProps.make("Dementor", Vector3.ZERO))
	for s in [-1.0, 1.0]:
		var a := Node3D.new()
		leib.add_child(a)
		a.position = Vector3(s * 0.36, 2.12, 0.05)
		var m := HdProps.make("Dementor_Arm", Vector3.ZERO)
		m.scale.x = s
		a.add_child(m)
		arme.append(a)
	var nebel := GPUParticles3D.new()      # kalter Dunst am Saum
	nebel.amount = 14
	nebel.lifetime = 3.0
	nebel.preprocess = 3.0
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.7
	pm.gravity = Vector3(0, -0.12, 0)
	pm.initial_velocity_max = 0.25
	pm.scale_min = 0.7
	pm.scale_max = 1.6
	pm.color = Color(0.45, 0.52, 0.62, 0.10)
	nebel.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(1.3, 1.3)
	var m := StandardMaterial3D.new()
	m.albedo_texture = Station.puff_tex()
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	q.material = m
	nebel.draw_pass_1 = q
	nebel.position.y = 0.5
	add_child(nebel)
	if not bahn.is_empty():
		global_position = bahn[0]

func _process(dt: float) -> void:
	t += dt
	satt = maxf(0.0, satt - dt)
	leib.position.y = 0.25 + 0.14 * sin(t * 1.1)
	leib.rotation = Vector3(0.10 + 0.03 * sin(t * 0.9), 0, 0.05 * sin(t * 0.7))
	var greif := 0.0
	if g.state == "play" and not g.control_lock and not bahn.is_empty():
		var f: Vector3 = g.filch.global_position
		var ziel: Vector3 = bahn[i % bahn.size()]
		var d := f - global_position
		d.y = 0
		jagt = satt <= 0.0 and d.length() < reichweite and absf(f.y - global_position.y) < 6.0
		if jagt:
			ziel = f
		elif global_position.distance_to(ziel) < 0.6:
			i += 1
		var r := ziel - global_position
		r.y = 0
		var v := r.normalized() * (tempo * (1.25 if jagt else 1.0))
		if jagt and r.length() < 1.3:
			v = Vector3.ZERO
			greif = 1.0
		if lichter.is_valid():             # Licht drängt ihn weg
			for l: Vector3 in lichter.call():
				var w := global_position - l
				w.y = 0
				if w.length() < 6.5:
					v += w.normalized() * (6.5 - w.length()) * 1.3
		global_position += v * dt
		if v.length() > 0.1:
			yaw = lerp_angle(yaw, atan2(r.x, r.z), 1.0 - exp(-3.0 * dt))
	rotation.y = yaw
	var heb := 1.0 if jagt else 0.0
	for k in 2:
		var a: Node3D = arme[k]
		var s := -1.0 if k == 0 else 1.0
		var x := lerpf(1.15, lerpf(0.18, -0.05, greif), heb) + 0.06 * sin(t * 1.7 + k)
		a.rotation = Vector3(lerpf(a.rotation.x, x, 1.0 - exp(-4.0 * dt)), -s * 0.12 * heb + s * 0.1 * (1.0 - heb), 0)

func abstand() -> float:
	var d: Vector3 = g.filch.global_position - global_position
	return Vector2(d.x, d.z).length() if absf(d.y) < 6.0 else 99.0
