# Möwe: sitzt, läuft, fliegt auf und landet anderswo. Bewegung rein im Code (Rumpf + zwei Flügel).
class_name Moewe
extends Node3D

var leib: MeshInstance3D
var an: MeshInstance3D          # angelegte Flügel
var fl: Array = []
var fliegt := false
var tr := 0.0
var von := Vector3.ZERO
var nach := Vector3.ZERO
var dauer := 1.0
var hoch := 4.0
var phase := randf() * 6.0
var yaw := randf() * TAU
var kreist := false             # zieht nur Kreise am Himmel
var mitte := Vector3.ZERO
var radius := 14.0
var tempo := 0.3
var rast: Array = []            # Plätze, zwischen denen sie wechselt
var ruf_t := randf_range(4.0, 14.0)
var pick_t := randf() * 5.0

func _init(sc := 1.0) -> void:
	leib = HdProps.make("Moewe_Rumpf", Vector3.ZERO)
	add_child(leib)
	an = HdProps.make("Moewe_Angelegt", Vector3.ZERO)
	leib.add_child(an)
	for s in [1.0, -1.0]:
		var f := HdProps.make("Moewe_Fluegel_L" if s > 0 else "Moewe_Fluegel_R", Vector3(s * 0.05, 0.235, 0.02))
		f.visible = false
		leib.add_child(f)
		fl.append(f)
	scale = Vector3.ONE * sc

func _offen(v: bool) -> void:
	an.visible = not v
	for f in fl:
		f.visible = v

func flieg(ziel: Vector3, sek := 0.0, h := 0.0) -> void:
	von = global_position
	nach = ziel
	var d := von.distance_to(ziel)
	dauer = sek if sek > 0.0 else clampf(d / 7.0, 1.2, 6.0)
	hoch = h if h > 0.0 else clampf(d * 0.22, 1.5, 7.0)
	tr = 0.0
	fliegt = true
	_offen(true)

func _process(dt: float) -> void:
	phase += dt
	if kreist:
		_offen(true)
		var a := phase * tempo
		position = mitte + Vector3(cos(a) * radius, sin(phase * 0.4) * 1.2, sin(a) * radius)
		rotation = Vector3(0, -a, 0)
		if tempo < 0.0:
			rotation.y += PI
		leib.rotation.z = 0.35 * signf(tempo)
		_schlag(0.35 if fmod(phase, 7.0) < 2.2 else 0.06, 9.0)
	elif fliegt:
		tr = minf(1.0, tr + dt / dauer)
		var k := smoothstep(0.0, 1.0, tr)
		var p := von.lerp(nach, k)
		p.y += sin(k * PI) * hoch
		var v := p - global_position
		global_position = p
		if Vector2(v.x, v.z).length() > 0.001:
			yaw = lerp_angle(yaw, atan2(v.x, v.z), minf(1.0, dt * 6.0))
		rotation.y = yaw
		leib.rotation.x = clampf(-v.y / maxf(dt, 0.001) * 0.10, -0.6, 0.5)
		_schlag(0.75, 17.0)
		if tr >= 1.0:
			fliegt = false
			leib.rotation = Vector3.ZERO
			_offen(false)
	else:
		# sitzen: Kopf kippt mit dem ganzen Leib, ab und zu ein Schrittchen, ab und zu picken
		pick_t -= dt
		if pick_t < 0.0:
			pick_t = randf_range(2.0, 6.0)
			yaw += randf_range(-0.9, 0.9)
		rotation.y = lerp_angle(rotation.y, yaw, minf(1.0, dt * 5.0))
		leib.rotation.x = 0.55 * smoothstep(0.35, 0.15, absf(pick_t - 1.2)) if pick_t < 1.6 else 0.0
		leib.position.y = 0.006 * sin(phase * 5.0)
	ruf_t -= dt
	if ruf_t < 0.0:
		ruf_t = randf_range(7.0, 22.0)
		if Sfx.inst and is_visible_in_tree():
			var c := get_viewport().get_camera_3d()
			var d := c.global_position.distance_to(global_position) if c else 40.0
			Sfx.inst.play("moewe%d" % (randi() % 3), -9.0 - d * 0.35, randf_range(0.92, 1.1))

func _schlag(weite: float, takt: float) -> void:
	var w := sin(phase * takt) * weite + 0.12
	(fl[0] as Node3D).rotation.z = w
	(fl[1] as Node3D).rotation.z = -w
