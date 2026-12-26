# Der Werwolf (Filch: „Noch so ein Köter!“): jagt Filch, springt an, lässt sich unter die Peitschende Weide locken.
class_name Werwolf
extends Node3D

var g
var rumpf: Node3D
var kopf: Node3D
var kiefer: Node3D
var arme: Array = []           # [oben, unten]
var beine: Array = []
var t := 0.0
var gang := 0.0
var speed := 0.0
var tempo := 3.55              # etwas langsamer als rennender Filch, schneller als gehender
var yaw := 0.0
var phase := "steht"          # steht, jagt, holt, springt, taumelt, weg
var pt := 0.0
var treffer := 0
var _sprung := Vector3.ZERO
var _weg_t := 0.0
var _pfad: Array = []
var _biss := false
signal getroffen

func setup(game, p: Vector3, y: float) -> void:
	g = game
	name = "Werwolf"
	rumpf = Node3D.new()
	add_child(rumpf)
	rumpf.position = Vector3(0, 1.12, 0)
	rumpf.add_child(HdProps.make("Wolf_Rumpf", Vector3.ZERO))
	kopf = Node3D.new()
	rumpf.add_child(kopf)
	kopf.position = Vector3(0, 1.0, 0.50)
	kopf.add_child(HdProps.make("Wolf_Kopf", Vector3.ZERO))
	kiefer = Node3D.new()
	kopf.add_child(kiefer)
	kiefer.position = Vector3(0, -0.01, 0.16)
	kiefer.add_child(HdProps.make("Wolf_Kiefer", Vector3.ZERO))
	for s in [1.0, -1.0]:
		var o := Node3D.new()
		rumpf.add_child(o)
		o.position = Vector3(s * 0.31, 0.71, 0.20)
		o.add_child(HdProps.make("Wolf_Arm_O", Vector3.ZERO))
		var u := Node3D.new()
		o.add_child(u)
		u.position = Vector3(0, -0.42, 0)
		u.add_child(HdProps.make("Wolf_Arm_U", Vector3.ZERO))
		arme.append([o, u])
		var bo := Node3D.new()
		add_child(bo)
		bo.position = Vector3(s * 0.14, 1.06, 0)
		bo.add_child(HdProps.make("Wolf_Bein_O", Vector3.ZERO))
		var bu := Node3D.new()
		bo.add_child(bu)
		bu.position = Vector3(0, -0.46, 0.06)
		bu.add_child(HdProps.make("Wolf_Bein_U", Vector3.ZERO))
		bu.add_child(HdProps.make("Wolf_Kralle", Vector3.ZERO))
		beine.append([bo, bu])
	global_position = p
	yaw = y

func setze(ph: String) -> void:
	phase = ph
	pt = 0.0

# Ast der Weide hat ihn erwischt
func haue(von: Vector3) -> void:
	if phase == "taumelt" or phase == "weg":
		return
	treffer += 1
	setze("taumelt")
	g.audio.play("bellen", 2.0, 1.7)
	var d := global_position - von
	d.y = 0
	_sprung = d.normalized() * 5.0
	getroffen.emit()

func _boden(dt: float) -> void:
	var y := Wege.boden(get_world_3d().direct_space_state, global_position.x, global_position.z, global_position.y)
	if not is_nan(y):
		global_position.y = lerpf(global_position.y, y, 1.0 - exp(-14.0 * dt))

func _schieb(v: Vector3, dt: float) -> void:
	var sp := get_world_3d().direct_space_state
	var n := global_position + v * dt
	if Wege.frei(sp, n, 0.35):
		global_position = n
	else:
		for q in [Vector3(v.x, 0, 0), Vector3(0, 0, v.z)]:
			if Wege.frei(sp, global_position + q * dt, 0.35):
				global_position += q * dt
				break

func _process(dt: float) -> void:
	t += dt
	pt += dt
	var v := 0.0
	var f: Vector3 = g.filch.global_position
	var d := Vector3(f.x - global_position.x, 0, f.z - global_position.z)
	if g.state == "play" and not g.control_lock:
		match phase:
			"jagt":
				_weg_t -= dt
				if _weg_t <= 0.0:
					_weg_t = 0.5
					var sp := get_world_3d().direct_space_state
					_pfad = [] if Wege.gerade(sp, global_position, f, 0.35) else Wege.weg(sp, global_position, f, 0.35)
				var r := d
				while not _pfad.is_empty():
					r = Vector3(_pfad[0].x - global_position.x, 0, _pfad[0].z - global_position.z)
					if r.length() > 0.5:
						break
					_pfad.pop_front()
					r = d
				v = tempo
				yaw = lerp_angle(yaw, atan2(r.x, r.z), 1.0 - exp(-6.0 * dt))
				_schieb(r.normalized() * v, dt)
				if d.length() < 3.4 and _pfad.is_empty() and pt > 1.2:
					setze("holt")
					g.audio.play("bellen", 0.0, 0.62)
			"holt":                    # duckt sich – der Spieler sieht es kommen
				yaw = lerp_angle(yaw, atan2(d.x, d.z), 1.0 - exp(-5.0 * dt))
				if pt > 0.75:
					_sprung = Vector3(sin(yaw), 0, cos(yaw)) * 8.2
					_biss = false
					setze("springt")
					g.audio.play("whoosh", -2.0, 0.7)
			"springt":
				_schieb(_sprung, dt)
				if not _biss and d.length() < 1.0:
					_biss = true
					g.hurt(16.0, "Der Köter hat gebissen! Ohne Maulkorb!")
				if pt > 0.55:
					setze("lauert")
			"lauert":
				if pt > 1.3:
					setze("jagt")
	if phase == "taumelt":
		_schieb(_sprung * maxf(0.0, 1.0 - pt * 1.6), dt)
		if pt > 3.2:
			setze("jagt")
	_boden(dt)
	speed = lerpf(speed, v, 1.0 - exp(-7.0 * dt))
	gang += dt * (1.5 + speed * 2.1)
	rotation.y = yaw
	_pose(dt)

func _pose(dt: float) -> void:
	var k := clampf(speed / 2.0, 0.0, 1.0)
	var duck := 1.0 if phase == "holt" else 0.0
	var luft := sin(clampf(pt / 0.55, 0.0, 1.0) * PI) if phase == "springt" else 0.0
	var ko := clampf(pt * 4.0, 0.0, 1.0) * clampf((3.2 - pt) * 1.5, 0.0, 1.0) if phase == "taumelt" else 0.0
	var e := 1.0 - exp(-14.0 * dt)
	rumpf.position.y = lerpf(rumpf.position.y, 1.12 - 0.30 * duck + 0.55 * luft - 0.62 * ko + 0.05 * absf(sin(gang)) * k, e)
	rumpf.rotation = rumpf.rotation.lerp(Vector3(0.28 + 0.35 * k + 0.3 * duck + 0.5 * luft + 0.75 * ko, 0.10 * sin(gang) * k, 0.45 * ko + 0.02 * sin(t * 1.7)), e)
	kopf.rotation = kopf.rotation.lerp(Vector3(-rumpf.rotation.x * 0.75 + 0.06 * sin(t * 2.0) + 0.6 * ko, 0.12 * sin(t * 0.9) * (1.0 - k), 0), e)
	kiefer.rotation.x = lerpf(kiefer.rotation.x, 0.12 + 0.55 * maxf(duck, luft) + 0.08 * sin(t * 5.0), e)
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		var sw := sin(gang + (0.0 if i == 0 else PI))
		var o: Node3D = arme[i][0]
		var u: Node3D = arme[i][1]
		o.rotation = o.rotation.lerp(Vector3(-rumpf.rotation.x - 0.25 + 0.7 * sw * k - 1.9 * luft + 0.5 * duck, 0, s * (0.16 + 0.35 * luft)), e)
		u.rotation = u.rotation.lerp(Vector3(-0.55 - 0.3 * k + 0.2 * luft, 0, 0), e)
		var bo: Node3D = beine[i][0]
		var bu: Node3D = beine[i][1]
		bo.position.y = rumpf.position.y - 0.06
		var beug := clampf((1.12 - rumpf.position.y) * 1.6, 0.0, 1.0)
		bo.rotation = bo.rotation.lerp(Vector3(-0.85 * sw * k - 0.75 * beug + 0.6 * luft, 0, s * 0.05), e)
		bu.rotation = bu.rotation.lerp(Vector3(0.55 * maxf(0.0, -sw) * k + 1.2 * beug, 0, 0), e)

func heul() -> void:
	g.audio.play("heulen", 0.0)
