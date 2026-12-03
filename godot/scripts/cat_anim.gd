# Mrs. Norris: Gang- und Galopp-Animation (Teile aus dem Browser-Modell)
class_name CatAnim
extends RefCounted

var legs: Array = []
var body: Node3D
var head: Node3D
var tail: Array = []
var phase := 0.0
var amp := 0.0
var gal := 0.0
var air_k := 0.0
var air := false
var crouch := 0.0
var body_y := 0.3

func _init(m: Node3D) -> void:
	for n in ["legFL", "legFR", "legBL", "legBR"]:
		legs.append(m.find_child(n, true, false))
	body = m.find_child("body", true, false)
	head = m.find_child("head", true, false)
	for i in 12:
		var s := m.find_child("tail%d" % i, true, false)
		if s:
			tail.append(s)
	if body:
		body_y = body.position.y

func animate(speed: float, dt: float, t: float) -> void:
	phase += dt * speed * TAU / (0.75 + 0.14 * speed)
	var tgt := minf(0.75, 0.3 + speed * 0.08) if speed > 0.05 else 0.0
	amp += (tgt - amp) * minf(1.0, dt * 6.0)
	gal += (clampf((speed - 4.5) / 1.5, 0.0, 1.0) - gal) * minf(1.0, dt * 5.0)
	air_k += ((1.0 if air else 0.0) - air_k) * minf(1.0, dt * 12.0)
	var a := amp * (1.0 - air_k)
	var s := sin(phase)
	var sb := sin(phase - 1.3)
	var g := gal
	if legs[0]: legs[0].rotation.x = s * a - air_k * 0.7
	if legs[1]: legs[1].rotation.x = (-s * (1 - g) + s * g) * a - air_k * 0.7
	if legs[2]: legs[2].rotation.x = (-s * (1 - g) + sb * g) * a + air_k * 0.7
	if legs[3]: legs[3].rotation.x = (s * (1 - g) + sb * g) * a + air_k * 0.7
	if body:
		body.rotation.x = g * sin(phase - 0.6) * 0.12 * (1 - air_k) - air_k * 0.15
		body.position.y = body_y - crouch * 0.08 + (absf(cos(phase)) * 0.02 * (1 - g * 0.5) if speed > 0.05 else 0.0)
	for i in tail.size():
		if i > 0:
			tail[i].rotation.z = sin(t * 2.0 + i * 0.6) * 0.12
	if head:
		head.rotation.y = 0.0 if speed > 0.05 else sin(t * 0.7) * 0.4
