# Nachtpatrouille: Schüler schleichen nachts durchs Schloss (manche unter einem Tarnumhang).
# Wer Filch kommen sieht, haut ab. Wer sich erwischen lässt, bekommt Nachsitzen (+Ansehen).
# Tarnumhänge: unsichtbar, aber Fußspuren, die Karte zeigt sie – und Mrs. Norris wittert sie.
class_name Patrol
extends Node

const SPOTS := [Vector3(-12, 0, -16), Vector3(12, 0, -14), Vector3(-2, 0, 10), Vector3(16, 0, 16), Vector3(6, 0, 4),
	Vector3(-8, 0, 3), Vector3(12, 0, 17), Vector3(-2, 0, 16), Vector3(6, 0, -11), Vector3(0, 0, -30), Vector3(-1.5, 0, -51), Vector3(18.5, 0, -18)]
const ENTRY := [Vector3(0, 0, -50), Vector3(-1.5, 0, -40), Vector3(1.5, 0, -26)]
const CAUGHT_FILCH := ["Hab ich dich! Nachts im Schloss!", "Stehen bleiben! Wohin so spät, hm?", "Ertappt! Das gibt Nachsitzen.", "Na, wen haben wir denn da?",
	"Sperrstunde! Schon mal gehört?"]
const CAUGHT_KID := ["Ich wollte nur … aufs Klo!", "Oh nein. Nicht Filch.", "Ich hab mich verlaufen, ehrlich!", "Bitte nicht die Ketten!", "Mist."]
const SPOT_KID := ["FILCH! Weg hier!", "Die Laterne – lauf!", "Er kommt!", "Oh Mist, oh Mist!"]
const CLOAK_KID := ["He! Das ist MEIN Umhang!", "Wie haben Sie mich gesehen?!", "Die blöde Katze!"]

var g
var castle: Castle
var active := false
var max_active := 3
var list: Array = []       # { npc, state, cloak, target, wait, it, t_flee, foot_d, last_pos, revealed }
var caught := 0
var escaped := 0
var force_cloak := 0       # so viele der nächsten Schüler tragen sicher einen Tarnumhang
var cloak_chance := 0.3
var spawn_cd := 2.0
var t := 0.0
var cat_alert_t := -99.0
var foot_mat: StandardMaterial3D
var spawned := 0
var neben := false         # Nachtschicht: kein Ansehen, keine Beute, eigene Punkte
var sicht := 1.0           # wie weit die Schüler sehen (Blendlaterne)
var tempo := 1.0           # wie schnell neue Schüler nachkommen

func setup(game) -> void:
	g = game
	castle = g.castle
	foot_mat = Prints.material(Prints.shoe(), Color(0.12, 0.1, 0.08, 0.6))

func clear() -> void:
	for s in list:
		if s.it != null:
			g.remove_interact(s.it)
		if is_instance_valid(s.npc):
			s.npc.queue_free()
	list.clear()

func count_sneaking() -> int:
	return list.filter(func(s): return s.state == "sneak").size()

func _spawn() -> void:
	var fp: Vector3 = g.filch.global_position
	var start: Vector3 = ENTRY[randi() % ENTRY.size()]
	for e in ENTRY.duplicate():
		if e.distance_to(fp) > start.distance_to(fp):
			start = e
	if start.distance_to(fp) < 10.0:
		return
	var cloak := force_cloak > 0 or randf() < cloak_chance
	if force_cloak > 0:
		force_cloak -= 1
	var file := "s%d" % (spawned % 8)
	spawned += 1
	var npc: Npc = g.make_npc(file, start, PI)
	npc.look_target = null
	npc.set_map(npc.map_name + (" (Tarnumhang)" if cloak else ""), true)
	npc.rig.crouch = 0.45
	var s := { "npc": npc, "state": "sneak", "cloak": cloak, "target": Vector3.ZERO, "wait": 0.0, "it": null, "t_flee": 0.0,
		"foot_d": 0.0, "last_pos": start, "revealed": false, "foot_side": 1.0 }
	list.append(s)
	if cloak:
		npc.model.visible = false
	_next_target(s)
	_offer(s)

func _next_target(s: Dictionary) -> void:
	var npc: Npc = s.npc
	var fp: Vector3 = g.filch.global_position
	var best: Vector3 = SPOTS[randi() % SPOTS.size()]
	for i in 3:
		var c: Vector3 = SPOTS[randi() % SPOTS.size()]
		if c.distance_to(npc.global_position) > 6.0 and c.distance_to(fp) > best.distance_to(fp):
			best = c
	s.target = best
	var path: Array = castle.find_path(npc.global_position, best, 0.28)
	if path.is_empty():
		path = [best]
	npc.go(schlendern(g, npc.global_position, path), 1.15)

# Aus einer geraden Strecke wird ein Schlängelweg: alle paar Meter ein Schlenker nach links oder rechts
static func schlendern(g_, von: Vector3, path: Array, weite := 1.5) -> Array:
	var sp: PhysicsDirectSpaceState3D = g_.get_viewport().world_3d.direct_space_state
	var out: Array = []
	var a := von
	var seite := 1.0 if randf() < 0.5 else -1.0
	for b: Vector3 in path:
		var L := Vector2(b.x - a.x, b.z - a.z).length()
		var n := int(L / 2.6)
		for i in range(1, n + 1):
			var m := a.lerp(b, float(i) / (n + 1))
			var q := (b - a).cross(Vector3.UP).normalized() * seite * randf_range(0.4, 1.0) * weite
			seite = -seite
			var von_hier: Vector3 = out.back() if not out.is_empty() else von
			if Wege.gerade(sp, von_hier, m + q, 0.3) and Wege.gerade(sp, m + q, b, 0.3):
				out.append(m + q)
		out.append(b)
		a = b
	return out

func _offer(s: Dictionary) -> void:
	var lbl := func(): return "Tarnumhang wegziehen!" if s.cloak and not s.revealed else "Erwischt!"
	var done := func(): _catch(s)
	s.it = g.add_interact({ "pos": func(): return s.npc.global_position if is_instance_valid(s.npc) else Vector3(0, -999, 0), "r": 1.7, "label": lbl,
		"cond": func(): return s.state == "sneak" or s.state == "flee", "on_done": done })

func _catch(s: Dictionary) -> void:
	s.it = null
	s.state = "caught"
	var npc: Npc = s.npc
	npc.path = []
	npc.rig.crouch = 0.0
	npc.face_point(g.filch.global_position)
	caught += 1
	if not neben:
		g.kartei.neu()
	g.audio.play("success", -6.0)
	if s.cloak:
		npc.model.visible = true
		_ghost(npc, false)
		g.bubble(g.filch, "Ein TARNUMHANG! Konfisziert!", 2.4)
		if not neben:
			g.add_conf(1)
			g.add_ansehen(5, "Tarnumhang-Schleicher erwischt")
		await g.wait(0.8)
		if is_instance_valid(npc):
			g.bubble(npc, CLOAK_KID.pick_random(), 2.2)
	else:
		g.bubble(g.filch, CAUGHT_FILCH.pick_random(), 2.2)
		if not neben:
			g.add_ansehen(3, "Schüler nach der Sperrstunde erwischt")
		await g.wait(0.8)
		if is_instance_valid(npc):
			g.bubble(npc, CAUGHT_KID.pick_random(), 2.2)
	await g.wait(2.0)
	if not is_instance_valid(npc):
		return
	# zurück in den Schlafsaal: Richtung Korridor und verschwinden
	s.state = "leave"
	npc.set_map(npc.map_name.replace(" (Tarnumhang)", ""), false)
	var path: Array = castle.find_path(npc.global_position, Vector3(0, 0, -50), 0.28)
	npc.go(path if not path.is_empty() else [Vector3(0, 0, -50)], 1.9)

func _flee(s: Dictionary) -> void:
	s.state = "flee"
	s.t_flee = 0.0
	s["haken"] = 0.0
	s["dauer"] = randf_range(9.0, 13.0)
	var npc: Npc = s.npc
	npc.rig.crouch = 0.0
	g.bubble(npc, SPOT_KID.pick_random(), 1.8)
	g.audio.play("alert", -6.0)
	if not neben:
		g.add_ansehen(-1)
	_haken(s)

# Panik: der Schüler schlägt Haken, mal links, mal rechts, manchmal stolpert er – wer dranbleibt, erwischt ihn
func _haken(s: Dictionary) -> void:
	var npc: Npc = s.npc
	var fp: Vector3 = g.filch.global_position
	var p := npc.global_position
	s.haken = t + randf_range(0.9, 1.7)
	if randf() < 0.22 and s.t_flee > 1.0:
		npc.path = []
		s.haken = t + 0.75
		g.bubble(npc, ["Äh – links? RECHTS!", "Mein Schuh!", "Wo geht's hier raus?!"].pick_random(), 1.0)
		return
	var weg := Vector3(p.x - fp.x, 0, p.z - fp.z).normalized()
	var sp: PhysicsDirectSpaceState3D = g.get_viewport().world_3d.direct_space_state
	s["dreh"] = -float(s.get("dreh", 1.0 if randf() < 0.5 else -1.0))
	for i in 10:
		var a: float = s.dreh * randf_range(0.6, 1.5) * (1.0 if i < 5 else -1.0) * (1.0 + i * 0.12)
		var q := p + weg.rotated(Vector3.UP, a) * randf_range(3.0, 5.0)
		if _drin(q) and Wege.gerade(sp, p, q, 0.3):
			npc.go([q], 3.7)
			return
	_weit_weg(s)

func _drin(q: Vector3) -> bool:      # Hof oder Korridor
	return (absf(q.x) < 19.3 and absf(q.z) < 19.3) or (absf(q.x) < 3.2 and q.z > -57.0 and q.z < 19.0)

func _weit_weg(s: Dictionary) -> void:
	var npc: Npc = s.npc
	var fp: Vector3 = g.filch.global_position
	var far: Vector3 = SPOTS[0]
	for c in SPOTS:
		if c.distance_to(fp) > far.distance_to(fp):
			far = c
	var path: Array = castle.find_path(npc.global_position, far, 0.28)
	npc.go(path if not path.is_empty() else [far], 4.2)

func _ghost(npc: Npc, an: bool) -> void:
	if an and not npc.has_meta("geist"):
		npc.set_meta("geist", Geist.an(npc.model))
	elif not an and npc.has_meta("geist"):
		Geist.aus(npc.get_meta("geist"))
		npc.remove_meta("geist")

func _sees_filch(npc: Npc) -> bool:
	var f: Vector3 = g.filch.global_position
	var p := npc.global_position
	var d := Vector2(f.x - p.x, f.z - p.z)
	var rng: float = (8.0 if g.filch.lantern_mode == 0 else 4.5) * sicht * g.schwer(0.8, 1.2)
	if g.filch.sneaking:
		rng *= 0.65
	if d.length() > rng or absf(f.y - p.y) > 2.0:
		return d.length() < 4.5 and not g.filch.sneaking and g.filch.speed > 3.0   # gehört
	if absf(wrapf(atan2(d.x, d.y) - npc.yaw, -PI, PI)) > 1.0:
		return d.length() < 4.5 and not g.filch.sneaking and g.filch.speed > 3.0
	return castle.sight_clear(p + Vector3.UP * 1.5, f + Vector3.UP * 1.2)

func _footprint(s: Dictionary) -> void:
	var npc: Npc = s.npc
	var m := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(0.11, 0.26)
	m.mesh = pm
	m.material_override = foot_mat.duplicate()
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.lnode(m)
	s.foot_side = -s.foot_side
	var side: Vector3 = Vector3(cos(npc.yaw), 0, -sin(npc.yaw)) * 0.1 * float(s.foot_side)
	m.global_position = npc.global_position + side + Vector3.UP * 0.025
	m.rotation.y = npc.yaw
	m.scale.x = -1.0 if s.foot_side < 0.0 else 1.0
	var tw := m.create_tween()
	tw.tween_interval(4.0)
	tw.tween_property(m.material_override, "albedo_color:a", 0.0, 3.0)
	tw.tween_callback(m.queue_free)

func _process(dt: float) -> void:
	if g == null or g.get_tree().paused:
		return
	dt = minf(dt, 0.05)
	t += dt
	if active:
		spawn_cd -= dt
		if spawn_cd <= 0.0 and count_sneaking() < max_active:
			spawn_cd = randf_range(6.0, 12.0) / tempo
			_spawn()
	var cat_on: bool = g.active == g.cat
	for s in list.duplicate():
		var npc: Npc = s.npc
		if not is_instance_valid(npc):
			list.erase(s)
			continue
		match s.state:
			"sneak":
				if npc.arrived():
					s.wait += dt
					npc.rig.idle_type = "look"
					if s.wait > 9.0:
						s.wait = 0.0
						_next_target(s)
				if not g.ui.dialog_active and not g.control_lock and _sees_filch(npc):
					_flee(s)
			"flee":
				s.t_flee += dt
				if s.t_flee < s.dauer:
					if t > s.haken or npc.arrived():
						_haken(s)
				elif not s.has("fort"):
					s["fort"] = true
					_weit_weg(s)
				elif (npc.arrived() or s.t_flee > s.dauer + 9.0) and npc.global_position.distance_to(g.filch.global_position) > 7.0:
					escaped += 1
					_remove(s)
			"leave":
				if npc.arrived():
					_remove(s)
		# Tarnumhang: Fußspuren, Katze sieht sie
		if s.cloak and s.state != "caught" and s.state != "leave" and is_instance_valid(npc):
			var moved := Vector2(npc.global_position.x - s.last_pos.x, npc.global_position.z - s.last_pos.z).length()
			s.last_pos = npc.global_position
			s.foot_d += moved
			if s.foot_d > 0.55:
				s.foot_d = 0.0
				_footprint(s)
			var near_cat: bool = npc.global_position.distance_to(g.cat.global_position) < 9.0
			var show := cat_on and near_cat
			if show != s.revealed:
				s.revealed = show
				npc.model.visible = show
				_ghost(npc, show)
			if not cat_on and npc.global_position.distance_to(g.cat.global_position) < 6.0 and t - cat_alert_t > 12.0 and not g.ui.dialog_active:
				cat_alert_t = t
				g.audio.play("meow", -2.0, 1.15)
				g.bubble(g.cat, "Mrrrau?! (Da ist jemand!)", 2.2, 0.9)

func _remove(s: Dictionary) -> void:
	if s.it != null:
		g.remove_interact(s.it)
	if is_instance_valid(s.npc):
		s.npc.queue_free()
	list.erase(s)
