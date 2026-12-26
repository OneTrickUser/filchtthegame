# Der Basilisk: Kopf und Glieder gleiten einem Weg nach. Filch sieht ihn nie – ihm kommen immer gerade die Tränen.
class_name Basilisk
extends Node3D

const GLIEDER := 23
const ABSTAND := 0.62

var g
var kopf: Node3D
var kiefer: Node3D
var glieder: Array = []        # [Knoten, Skala, Abstand hinter dem Kopf]
var bahn: Curve3D
var s := 0.0
var tempo := 3.0
var unterwegs := false
var t := 0.0
var _ton := 0.0

func setup(game) -> void:
	g = game
	name = "Basilisk"
	kopf = Node3D.new()
	add_child(kopf)
	kopf.add_child(HdProps.make("Basilisk_Kopf", Vector3.ZERO))
	kiefer = Node3D.new()
	kopf.add_child(kiefer)
	kiefer.position = Vector3(0, -0.12, 0.25)
	kiefer.add_child(HdProps.make("Basilisk_Kiefer", Vector3.ZERO))
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.85, 0.2)
	l.light_energy = 0.7
	l.omni_range = 3.2
	l.position = Vector3(0, 0.35, 1.5)
	kopf.add_child(l)
	for i in GLIEDER + 1:
		var n := Node3D.new()
		add_child(n)
		n.add_child(HdProps.make("Basilisk_Glied" if i < GLIEDER else "Basilisk_Schwanz", Vector3.ZERO))
		var u := float(i) / GLIEDER
		var sc := lerpf(0.86, 1.12, smoothstep(0.0, 0.3, u)) * lerpf(1.0, 0.42, smoothstep(0.45, 1.0, u))
		n.scale = Vector3(sc, sc, 1.0)
		glieder.append([n, sc, 0.35 + i * ABSTAND])
	visible = false

func laenge() -> float:
	return 0.35 + GLIEDER * ABSTAND + 2.8

# Weg in Weltkoordinaten; Anfang und Ende liegen in einem Rohr (unsichtbar)
func los(punkte: Array, v := 3.0) -> void:
	bahn = Curve3D.new()
	for i in punkte.size():
		var a: Vector3 = punkte[maxi(0, i - 1)]
		var b: Vector3 = punkte[mini(punkte.size() - 1, i + 1)]
		var h := (b - a) / 6.0
		bahn.add_point(punkte[i], -h, h)
	bahn.bake_interval = 0.1
	s = 0.0
	tempo = v
	unterwegs = true
	visible = true
	_lege()

func weg() -> void:
	unterwegs = false
	visible = false

func _stelle(n: Node3D, d: float, hoch: float) -> void:
	var L := bahn.get_baked_length()
	n.visible = d > 0.25 and d < L - 0.25
	if not n.visible:
		return
	var p := bahn.sample_baked(d)
	var q := bahn.sample_baked(minf(L, d + 0.15)) - bahn.sample_baked(maxf(0.0, d - 0.15))
	n.global_position = p + Vector3(0, hoch, 0)
	n.rotation = Vector3(-atan2(q.y, Vector2(q.x, q.z).length()), atan2(q.x, q.z), 0)

func _lege() -> void:
	var heb := 0.55 + 0.12 * sin(t * 1.7)
	_stelle(kopf, s, 0.42 + heb)
	kopf.rotation.x += 0.10 + 0.05 * sin(t * 2.3)
	kopf.rotation.y += 0.22 * sin(t * 1.1)
	kiefer.rotation.x = 0.12 + 0.12 * maxf(0.0, sin(t * 1.4))
	for i in glieder.size():
		var e: Array = glieder[i]
		var hals := heb * (1.0 - smoothstep(0.0, 4.0, float(e[2])))       # der Hals ist aufgerichtet
		_stelle(e[0], s - float(e[2]), 0.40 * float(e[1]) + hals)
		(e[0] as Node3D).scale = Vector3(e[1], float(e[1]) * (1.0 + 0.02 * sin(t * 3.0 - i * 0.6)), 1.0)

func _process(dt: float) -> void:
	if not unterwegs or g.state != "play" and g.state != "":
		return
	t += dt
	s += tempo * dt
	_lege()
	_ton -= dt
	if _ton <= 0.0:
		_ton = randf_range(1.0, 1.7)
		var d: float = g.active.global_position.distance_to(kopf.global_position)
		g.audio.play("zischen", clampf(2.0 - d * 0.7, -26.0, 1.0), randf_range(0.7, 0.95))
	if s > bahn.get_baked_length() + laenge():
		weg()

# schaut der Kopf den Punkt an?
func sieht(p: Vector3, weit := 15.0) -> bool:
	if not unterwegs or not kopf.visible:
		return false
	var d := p - kopf.global_position
	var f := Vector2(d.x, d.z)
	if f.length() > weit:
		return false
	return absf(wrapf(atan2(f.x, f.y) - kopf.rotation.y, -PI, PI)) < 1.3 and (g.castle as Castle).sight_clear(kopf.global_position, p)

# Abstand eines Punktes zum Körper
func naehe(p: Vector3) -> float:
	var best := 1e9
	if not unterwegs:
		return best
	for e in glieder:
		if (e[0] as Node3D).visible:
			var q: Vector3 = (e[0] as Node3D).global_position
			best = minf(best, Vector2(p.x - q.x, p.z - q.z).length() - 0.42 * float(e[1]))
	return best
