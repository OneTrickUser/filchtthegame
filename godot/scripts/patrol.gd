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

func setup(game) -> void:
	g = game
	castle = g.castle
	foot_mat = StandardMaterial3D.new()
	foot_mat.albedo_color = Color(0.12, 0.1, 0.08, 0.55)
	foot_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	foot_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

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
	npc.go(path, 1.15)

func _offer(s: Dictionary) -> void:
	var lbl := func(): return "Tarnumhang wegziehen!" if s.cloak and not s.revealed else "Erwischt!"
	var done := func(): _catch(s)
	s.it = g.add_interact({ "pos": func(): return s.npc.global_position if is_instance_valid(s.npc) else Vector3(0, -999, 0), "r": 1.7, "label": lbl,
		"cond": func(): return s.state == "sneak", "on_done": done })

func _catch(s: Dictionary) -> void:
	s.it = null
	s.state = "caught"
	var npc: Npc = s.npc
	npc.path = []
	npc.rig.crouch = 0.0
	npc.face_point(g.filch.global_position)
	caught += 1
	g.audio.play("success", -6.0)
	if s.cloak:
		npc.model.visible = true
		_ghost(npc, 0.0)
		g.bubble(g.filch, "Ein TARNUMHANG! Konfisziert!", 2.4)
		g.add_conf(1)
		g.add_ansehen(5, "Tarnumhang-Schleicher erwischt")
		await g.wait(0.8)
		if is_instance_valid(npc):
			g.bubble(npc, CLOAK_KID.pick_random(), 2.2)
	else:
		g.bubble(g.filch, CAUGHT_FILCH.pick_random(), 2.2)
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
	escaped += 1
	var npc: Npc = s.npc
	npc.rig.crouch = 0.0
	g.bubble(npc, SPOT_KID.pick_random(), 1.8)
	g.audio.play("alert", -6.0)
	g.add_ansehen(-1)
	var fp: Vector3 = g.filch.global_position
	var far: Vector3 = SPOTS[0]
	for c in SPOTS:
		if c.distance_to(fp) > far.distance_to(fp):
			far = c
	var path: Array = castle.find_path(npc.global_position, far, 0.28)
	npc.go(path if not path.is_empty() else [far], 4.2)

func _ghost(npc: Npc, tr: float) -> void:
	for mi: MeshInstance3D in npc.model.find_children("*", "MeshInstance3D", true, false):
		mi.transparency = tr

func _sees_filch(npc: Npc) -> bool:
	var f: Vector3 = g.filch.global_position
	var p := npc.global_position
	var d := Vector2(f.x - p.x, f.z - p.z)
	var rng := 8.0 if g.filch.lantern_mode == 0 else 4.5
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
	pm.size = Vector2(0.11, 0.24)
	m.mesh = pm
	m.material_override = foot_mat.duplicate()
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.lnode(m)
	s.foot_side = -s.foot_side
	var side: Vector3 = Vector3(cos(npc.yaw), 0, -sin(npc.yaw)) * 0.1 * float(s.foot_side)
	m.global_position = npc.global_position + side + Vector3.UP * 0.025
	m.rotation.y = npc.yaw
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
			spawn_cd = randf_range(6.0, 12.0)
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
				if npc.arrived() or s.t_flee > 7.0:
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
				_ghost(npc, 0.55 if show else 0.0)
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
