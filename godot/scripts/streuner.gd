# Der große schwarze Hund. Filch hält ihn für einen Streuner ohne Hundemarke. Läuft Wege, frisst Wurst, haut ab.
class_name Streuner
extends Node3D

var g
var leib: Node3D
var kopf: Node3D
var schwanz: Node3D
var beine: Array = []
var t := 0.0
var gang := 0.0
var speed := 0.0
var tempo := 4.2
var pfad: Array = []
var yaw := 0.0
var frisst := false
var sitzt := false
var schau: Node3D              # wohin der Kopf blickt
signal angekommen

func setup(game, p: Vector3, y: float) -> void:
	g = game
	name = "Streuner"
	leib = Node3D.new()
	add_child(leib)
	leib.add_child(HdProps.make("Hund_Koerper", Vector3.ZERO))
	kopf = Node3D.new()
	leib.add_child(kopf)
	kopf.position = Vector3(0, 1.02, 0.60)
	kopf.add_child(HdProps.make("Hund_Kopf", Vector3.ZERO))
	schwanz = Node3D.new()
	leib.add_child(schwanz)
	schwanz.position = Vector3(0, 0.80, -0.64)
	schwanz.add_child(HdProps.make("Hund_Schwanz", Vector3.ZERO))
	for e in [["Hund_Bein_V", 0.12, 0.32], ["Hund_Bein_V", -0.12, 0.32], ["Hund_Bein_H", 0.12, -0.50], ["Hund_Bein_H", -0.12, -0.50]]:
		var b := Node3D.new()
		leib.add_child(b)
		b.position = Vector3(e[1], 0.61, e[2])
		b.add_child(HdProps.make(e[0], Vector3.ZERO))
		beine.append(b)
	global_position = p
	yaw = y

func lauf(ziel: Vector3, v := 4.2) -> void:
	tempo = v
	sitzt = false
	frisst = false
	pfad = Wege.weg(get_world_3d().direct_space_state, global_position, ziel, 0.3)
	if pfad.is_empty():
		pfad = [ziel]

func punkte(p: Array, v := 4.2) -> void:
	tempo = v
	sitzt = false
	frisst = false
	pfad = p.duplicate()

func bell() -> void:
	g.audio.play("bellen", 0.0, 1.25)

func _process(dt: float) -> void:
	t += dt
	var v := 0.0
	if not pfad.is_empty() and g.state == "play":
		var z: Vector3 = pfad[0]
		var d := Vector3(z.x - global_position.x, 0, z.z - global_position.z)
		if d.length() < 0.35:
			pfad.pop_front()
			if pfad.is_empty():
				angekommen.emit()
		else:
			v = tempo
			yaw = lerp_angle(yaw, atan2(d.x, d.z), 1.0 - exp(-9.0 * dt))
			global_position += d.normalized() * minf(v * dt, d.length())
			var y := Wege.boden(get_world_3d().direct_space_state, global_position.x, global_position.z, global_position.y)
			if not is_nan(y):
				global_position.y = lerpf(global_position.y, y, 1.0 - exp(-14.0 * dt))
	speed = lerpf(speed, v, 1.0 - exp(-8.0 * dt))
	gang += dt * (3.0 + speed * 1.75)
	rotation.y = yaw
	var k := clampf(speed / 1.5, 0.0, 1.0)
	var renn := smoothstep(3.0, 6.0, speed)
	var weit := lerpf(0.42, 0.75, renn) * k
	for i in 4:
		var ph: float = [0.0, PI, PI, 0.0][i] if renn < 0.5 else [0.0, 0.5, PI, PI + 0.5][i]
		var x := sin(gang + ph) * weit
		if sitzt and i > 1:
			x = -1.25
		(beine[i] as Node3D).rotation.x = lerpf((beine[i] as Node3D).rotation.x, x, 1.0 - exp(-18.0 * dt))
	leib.position.y = absf(sin(gang)) * 0.05 * k * (1.0 + renn) - (0.16 if sitzt else 0.0)
	leib.rotation.x = 0.07 * sin(gang) * renn + (-0.42 if sitzt else 0.0)
	schwanz.rotation = Vector3(0.35 - 0.5 * renn, 0.5 * sin(t * (9.0 if frisst else 2.6)) * (1.0 - 0.7 * renn), 0)
	var nick := 0.95 + 0.12 * sin(t * 9.0) if frisst else 0.05 * sin(gang * 2.0) * k
	var dreh := 0.0
	if schau != null and is_instance_valid(schau) and not frisst:
		var q: Vector3 = schau.global_position - global_position
		dreh = clampf(wrapf(atan2(q.x, q.z) - yaw, -PI, PI), -1.1, 1.1)
	kopf.rotation = Vector3(lerpf(kopf.rotation.x, nick - leib.rotation.x, 1.0 - exp(-8.0 * dt)), lerpf(kopf.rotation.y, dreh, 1.0 - exp(-6.0 * dt)), 0)
	kopf.position.y = lerpf(kopf.position.y, 0.62 if frisst else 1.02, 1.0 - exp(-7.0 * dt))
	kopf.position.z = lerpf(kopf.position.z, 0.72 if frisst else 0.60, 1.0 - exp(-7.0 * dt))
