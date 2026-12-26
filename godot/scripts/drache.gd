# Ungarischer Hornschwanz auf dem Nest: dreht den Kopf nach Filch, holt Luft (sichtbar) und speit einen Feuerkegel.
class_name Drache
extends Node3D

const N := 6                    # Halsglieder
const WEITE := 13.0
var g
var hals: Array = []
var kopf: Node3D
var kiefer: Node3D
var fluegel: Array = []
var t := 0.0
var phase := "ruht"            # ruht, zielt, holt, speit
var pt := 0.0
var ziel: Callable             # -> Vector3 (wohin er schaut)
var wach := true
var wut := 1.0
var blick := 0.0               # Kopfrichtung (Welt, um y)
var tief := 0.35
var glut: OmniLight3D
var flamme: GPUParticles3D
var _hit := false
signal gespien(von: Vector3, richtung: Vector3)

func setup(game, p: Vector3, y: float) -> void:
	g = game
	name = "Drache"
	add_child(HdProps.make("Drache_Rumpf", Vector3.ZERO))
	var halter: Node3D = Node3D.new()
	add_child(halter)
	halter.position = Vector3(0, 2.18, 0.95)
	for i in N:
		var s := 1.0 - 0.055 * i
		var n := Node3D.new()
		halter.add_child(n)
		n.position = Vector3.ZERO if i == 0 else Vector3(0, 0, 0.52)
		var m := HdProps.make("Drache_Hals", Vector3.ZERO)
		m.scale = Vector3(s * 1.08, s * 1.08, 1.0)
		n.add_child(m)
		hals.append(n)
		halter = n
	kopf = Node3D.new()
	halter.add_child(kopf)
	kopf.position = Vector3(0, 0, 0.55)
	kopf.add_child(HdProps.make("Drache_Kopf", Vector3.ZERO))
	kiefer = Node3D.new()
	kopf.add_child(kiefer)
	kiefer.position = Vector3(0, -0.12, 0.10)
	kiefer.add_child(HdProps.make("Drache_Kiefer", Vector3.ZERO))
	for s in [1.0, -1.0]:
		var f := Node3D.new()
		add_child(f)
		f.position = Vector3(s * 0.45, 2.25, 0.25)
		var m := HdProps.make("Drache_Fluegel", Vector3.ZERO)
		m.scale.x = s
		f.add_child(m)
		fluegel.append(f)
	glut = OmniLight3D.new()
	glut.light_color = Color(1.0, 0.45, 0.12)
	glut.omni_range = 14.0
	glut.light_energy = 0.0
	kopf.add_child(glut)
	glut.position = Vector3(0, 0, 1.6)
	flamme = _feuer(150, 0.95, true)
	kopf.add_child(flamme)
	flamme.position = Vector3(0, -0.04, 1.15)
	flamme.emitting = false
	global_position = p
	rotation.y = y
	blick = y

static var _rausch: NoiseTexture2D
static func _rauschen() -> NoiseTexture2D:
	if _rausch == null:
		_rausch = NoiseTexture2D.new()
		_rausch.width = 256
		_rausch.height = 256
		_rausch.seamless = true
		_rausch.generate_mipmaps = true
		var nz := FastNoiseLite.new()
		nz.noise_type = FastNoiseLite.TYPE_PERLIN
		nz.frequency = 0.022
		nz.fractal_octaves = 4
		_rausch.noise = nz
	return _rausch

static func feuerfarbe(s: GPUParticles3D, tief: Color, mitte: Color, hell: Color, staerke := 1.0) -> void:
	var m: ShaderMaterial = (s.draw_pass_1 as QuadMesh).material
	m.set_shader_parameter("tief", Vector3(tief.r, tief.g, tief.b))
	m.set_shader_parameter("mitte", Vector3(mitte.r, mitte.g, mitte.b))
	m.set_shader_parameter("hell", Vector3(hell.r, hell.g, hell.b))
	m.set_shader_parameter("staerke", staerke)

static func _feuer(n: int, leben: float, strahl: bool) -> GPUParticles3D:
	var s := GPUParticles3D.new()
	s.amount = n
	s.lifetime = leben
	s.local_coords = false
	s.visibility_aabb = AABB(Vector3(-16, -8, -16), Vector3(32, 16, 32))
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 0, 1) if strahl else Vector3.UP
	pm.spread = 13.0 if strahl else 14.0
	pm.initial_velocity_min = 11.0 if strahl else 1.2
	pm.initial_velocity_max = 15.5 if strahl else 2.4
	pm.gravity = Vector3(0, 1.4 if strahl else 0.9, 0)
	pm.damping_min = 2.0 if strahl else 0.0
	pm.damping_max = 4.0 if strahl else 0.4
	pm.scale_min = 0.6
	pm.scale_max = 1.3
	pm.angle_max = 360.0
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.12 if strahl else 0.45
	var kurve := Curve.new()
	kurve.add_point(Vector2(0, 0.25 if strahl else 0.7))
	kurve.add_point(Vector2(0.6, 1.0))
	kurve.add_point(Vector2(1, 0.5 if strahl else 0.1))
	var kt := CurveTexture.new()
	kt.curve = kurve
	pm.scale_curve = kt
	s.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2.ONE * (1.9 if strahl else 1.15)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/feuer.gdshader")
	m.set_shader_parameter("rausch", _rauschen())
	q.material = m
	s.draw_pass_1 = q
	return s

func maul() -> Vector3:
	return kopf.global_transform * Vector3(0, -0.05, 1.1)

func richtung() -> Vector3:
	return Vector3(sin(blick), 0, cos(blick))

func setze(p: String) -> void:
	phase = p
	pt = 0.0

func im_strahl(p: Vector3) -> bool:
	var d := p - global_position
	d.y = 0
	var w := absf(wrapf(atan2(d.x, d.z) - blick, -PI, PI))
	return d.length() < WEITE and d.length() > 1.0 and w < 0.27

func _process(dt: float) -> void:
	t += dt
	pt += dt
	var heb := 0.0
	var auf := 0.06 + 0.03 * sin(t * 1.3)
	var brennt := false
	if ziel.is_valid():
		var z: Vector3 = ziel.call()
		var d := z - global_position
		d.y = 0
		var soll := rotation.y + clampf(wrapf(atan2(d.x, d.z) - rotation.y, -PI, PI), -1.75, 1.75)
		var flott := 1.9 if phase == "zielt" else (0.5 if phase == "holt" else (0.22 if phase == "speit" else 0.9))
		blick = lerp_angle(blick, soll, 1.0 - exp(-flott * dt))
		if wach and g.state == "play" and not g.control_lock:
			match phase:
				"ruht":
					if pt > 2.3 / wut:
						setze("zielt")
				"zielt":
					if pt > 1.0 / wut:
						setze("holt")
						g.audio.play("roecheln", -2.0, 0.6)
				"holt":
					heb = 1.0
					auf = 0.25
					if pt > 1.15:
						setze("speit")
						g.audio.play("whoosh", 4.0, 0.45)
						g.cam_shake = maxf(g.cam_shake, 0.3)
						gespien.emit(maul(), richtung())
				"speit":
					brennt = true
					auf = 0.62
					if pt > 1.25:
						setze("ruht")
	flamme.emitting = brennt
	glut.light_energy = lerpf(glut.light_energy, (7.0 + 2.0 * sin(t * 31.0)) if brennt else (1.6 if phase == "holt" else 0.0), 1.0 - exp(-10.0 * dt))
	# Hals: S-Bogen nach oben, seitlich auf die Glieder verteilt; zum Speien schnellt er nach vorn unten
	var seite := wrapf(blick - rotation.y, -PI, PI)
	var vor := 1.0 if brennt else 0.0
	var e := 1.0 - exp(-7.0 * dt)
	for i in N:
		var u := float(i) / (N - 1)
		var hoch := lerpf(-0.42, 0.30, u) - 0.10 * heb * (1.0 - u) + vor * lerpf(0.13, -0.05, u) + 0.02 * sin(t * 0.9 + i)
		var n: Node3D = hals[i]
		n.rotation = n.rotation.lerp(Vector3(hoch, seite / N, 0.03 * sin(t * 0.7 + i * 0.8)), e)
	var kw := 0.0
	for i in N:
		kw += (hals[i] as Node3D).rotation.x
	kopf.rotation = kopf.rotation.lerp(Vector3(-kw + tief - 0.35 * heb, 0, 0.05 * sin(t * 0.6)), e)
	kiefer.rotation.x = lerpf(kiefer.rotation.x, auf, 1.0 - exp(-12.0 * dt))
	for k in 2:
		var s := 1.0 if k == 0 else -1.0
		var schlag := sin(t * 1.1) * 0.06 + 0.35 * heb + 0.25 * vor
		(fluegel[k] as Node3D).rotation = (fluegel[k] as Node3D).rotation.lerp(Vector3(-0.15, s * (0.75 - 0.35 * heb - 0.3 * vor), s * (0.25 + schlag)), 1.0 - exp(-4.0 * dt))
