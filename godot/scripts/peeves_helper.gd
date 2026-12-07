# Peeves als halber Verbündeter: lenkt die Zwillinge auf Wunsch ab – meistens. Ab und zu verpetzt er Filch.
class_name PeevesHelper
extends Node

const TAUNT_TWINS := ["Huhu, Weasleys! Hier oben! Bäääh!", "Rotschöpfe, Rotschöpfe, Stinkbombendiebe!", "Wer hat Peevesys Stinkbomben geklaut? IHR!", "Hey, ihr zwei! Eure Mama hat angerufen! Hihi!", "Ich kenn ein Lied, das geht jedem auf die Nerven …"]
const DONE := ["Den Rest machst du, Filchi! Hihi!", "Schnell jetzt, Hausmeisterchen!", "Peevesy war nie hier!"]
const BETRAY := ["… und FILCHI ist übrigens DA DRÜBEN! Hihihi!", "Oh – psst, Filch schleicht sich gerade an! Ups. Hihi!"]

var g
var T: Twins
var pv: Peeves
var state := "away"
var next := 0.0
var uses := 0
var helped := false
var introduced := false
var it = null
var target := Vector3.ZERO
var stopped := false
var betray := false
var taunted := false
var phase_t := 0.0
var t := 0.0
var betray_at := -1.0

func setup(game, twins: Twins, delay := 6.0) -> void:
	g = game
	T = twins
	pv = Peeves.new()
	pv.scale = Vector3.ONE * 1.2
	pv.visible = false
	g.lnode(pv)
	next = delay

func hover_spot() -> Vector3:
	var f: Vector3 = g.filch.global_position
	var yaw: float = g.filch.yaw
	return Vector3(f.x - sin(yaw + 0.9) * 1.6, f.y + 1.7, f.z - cos(yaw + 0.9) * 1.6)

# Ablenkpunkt: von George aus möglichst weg von Filch, mit freier Sicht
func distract_spot() -> Vector3:
	var gp := T.george.global_position
	var f: Vector3 = g.filch.global_position
	var away := atan2(gp.x - f.x, gp.z - f.z)
	var best_a := away
	var best_d := 2.0
	var bs := -1.0
	for da in [0.0, 0.5, -0.5, 1.0, -1.0, 1.5, -1.5]:
		var a: float = away + da
		var free: float = g.castle.sight_dist(gp.x, gp.z, gp.y + 1.6, sin(a), cos(a), 5.0, gp.y)
		var sc: float = minf(free, 4.0) - absf(da) * 0.4
		if sc > bs:
			bs = sc
			best_a = a
			best_d = clampf(free - 0.6, 1.8, 4.0)
	return Vector3(gp.x + sin(best_a) * best_d, gp.y + 2.2, gp.z + cos(best_a) * best_d)

func offer() -> void:
	if it != null:
		return
	it = g.add_interact({ "pos": func(): return Vector3(pv.global_position.x, g.filch.global_position.y, pv.global_position.z), "r": 2.6,
		"label": "Peeves: Ablenken!", "extra": true,
		"cond": func(): return state == "hover" and T.state == "idle" and g.active == g.filch,
		"on_done": func(): it = null; distract() })

func distract() -> void:
	uses += 1
	state = "distract"
	target = distract_spot()
	g.audio.play("whoosh")
	betray = uses > 1 and randf() < 0.25
	phase_t = t

func arrive(first: bool) -> void:
	state = "arrive"
	pv.visible = true
	var f: Vector3 = g.filch.global_position
	pv.global_position = Vector3(f.x + 8, f.y + 7, f.z + 8)
	target = hover_spot()
	g.audio.play("cackle")
	if first:
		var t0 := t
		await g.wait_until(func(): return pv.global_position.distance_to(hover_spot()) < 1.5 or t - t0 > 4.0)
		await g.say([
			["peeves", "Pssssst! Filchi! Die zwei Rotschöpfe haben Peevesys Stinkbomben geklaut! MEINE Stinkbomben!"],
			["filch", "DEINE? Die hast du mir vorhin noch in den Hof geworfen!"],
			["peeves", "Eben! Stinkbomben werfen darf nur Peevesy. Peevesy lenkt sie ab – und du schnappst sie dir."],
			["filch", "Ich mache keine Geschäfte mit Poltergeistern."],
			["peeves", "Dann eben nicht! … Peevesy schwebt trotzdem hier rum. Falls du es dir anders überlegst. Hihi!"],
		])
		g.ui.tip("Geh zu [b]Peeves[/b] und drück [b]E[/b]: Er lenkt die Zwillinge kurz ab – meistens jedenfalls.", 9.0)
	else:
		g.bubble(pv, "Peevesy ist wieder daaa!", 2.0, 1.9)
	if stopped:
		return
	state = "hover"
	offer()

func stop() -> void:
	stopped = true
	if it != null:
		g.remove_interact(it)
	T.distract = null
	pv.queue_free()

func _leave() -> void:
	state = "leave"
	target = pv.global_position + Vector3(6, 9, 6)
	phase_t = t

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	t += dt
	if stopped:
		return
	if state == "away":
		if t > next and T.state == "idle" and not g.ui.dialog_active and g.state == "play":
			var first := not introduced
			introduced = true
			arrive(first)
		return
	if state == "hover" or state == "arrive":
		target = hover_spot()
	var k := minf(1.0, dt * (2.2 if state == "distract" else 1.8))
	pv.global_position = pv.global_position.lerp(target, k)
	pv.look_at_target = T.george if state == "distract" else g.filch
	if state == "distract":
		var arrived := pv.global_position.distance_to(target) < 0.8
		if arrived and not taunted:
			taunted = true
			phase_t = t
			g.audio.play("cackle")
			g.bubble(pv, TAUNT_TWINS.pick_random(), 2.8, 1.9)
			T.distract = { "pos": pv, "until": T.t + 7.0 }
			betray_at = t + 3.0 if betray else -1.0
		if betray_at > 0.0 and t > betray_at:
			betray_at = -1.0
			if T.state == "idle":
				g.bubble(pv, BETRAY.pick_random(), 2.6, 1.9)
				T.distract = null
				T.meter = maxf(T.meter, 0.55)
		if taunted and t - phase_t > 7.2:
			taunted = false
			helped = true
			if not betray:
				g.bubble(pv, DONE.pick_random(), 2.2, 1.9)
			_leave()
		if T.state != "idle":
			T.distract = null
			taunted = false
			_leave()
	elif state == "leave" and t - phase_t > 2.5:
		pv.visible = false
		state = "away"
		next = t + 20.0
