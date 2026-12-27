# Der Verbotene Wald (hinter dem Gatter westlich von Hagrids Hütte).
#  - Dunkel, Nebel, Rascheln, Augen im Dunkeln; die Karte zeigt hier nichts.
#  - Waldkräuter sammeln → im Büro zu „Muntermacher“ brauen (Puste 2 Min. ohne Verbrauch).
#  - Riesenspinne am Nest (gefährlich), Einhorn auf der Lichtung (nur Mrs. Norris kommt nah genug ran → Einhornhaar).
#  - Strafarbeit (manche Nächte): zwei Schüler zur Lichtung führen, aufpassen, dass keiner abhaut, wieder raus.
class_name Wald
extends Node3D

const AREA := Rect2(-126.0, 24.0, 61.0, 72.0)     # x -126..-65, z 24..96
const INSIDE := Vector3(-66.0, 0, 52.0)            # gleich hinter dem Gatter (innen)
const OUTSIDE := Vector3(-61.5, 0, 52.0)           # vor dem Gatter (außen)
const CLEARING := Vector3(-100.0, 0, 60.0)         # Lichtung (Strafarbeit)
const NEST := Vector3(-114.0, 0, 86.0)             # Spinnennest
const UNICORN := Vector3(-117.0, 0, 34.0)          # Einhorn-Lichtung
const PATH := [Vector2(-65, 52), Vector2(-72, 52), Vector2(-82, 55), Vector2(-92, 58), Vector2(-100, 60)]

var g
var gr: Grounds
var fr: FreeRoam
var inside := false
var _fog_prev := {}
var eyes: Array = []          # { a, b, t, on }
var _eye_cd := 3.0
var _rustle_cd := 6.0
var spider: Node3D
var _spider_cd := 0.0
var _lured := false             # Spinne folgt Filchs Laterne weg vom Nest
var _attacking := false
var _stare := 0.0
var unicorn: Node3D
var _uni_gone := false
# Strafarbeit
var duty := {}                # { kids: [ {npc, flee, away} ], phase, work_t, flee_cd, lost_t, prev_obj }

func setup(game, grounds: Grounds, f: FreeRoam) -> void:
	g = game
	gr = grounds
	fr = f
	name = "Wald"
	_build()

func W(x: float, z: float, y := 0.0) -> Vector3:
	return Vector3(x, Grounds.Y + y, z)

func is_inside(p: Vector3) -> bool:
	return absf(p.y - Grounds.Y) < 20.0 and AREA.has_point(Vector2(p.x, p.z))

# ---------------- Aufbau ----------------
func _build() -> void:
	var c: Castle = gr.castle
	c.add_box_collider({ "minX": AREA.position.x - 4.0, "maxX": AREA.end.x + 2.0, "minZ": AREA.position.y - 4.0, "maxZ": AREA.end.y + 4.0, "top": Grounds.Y, "bottom": Grounds.Y - 1.0 }, true, 5)
	gr.wall_line(Vector2(AREA.position.x, AREA.position.y), Vector2(AREA.position.x, AREA.end.y))
	gr.wall_line(Vector2(AREA.position.x, AREA.position.y), Vector2(AREA.end.x, AREA.position.y))
	gr.wall_line(Vector2(AREA.position.x, AREA.end.y), Vector2(AREA.end.x, AREA.end.y))
	# Baumstämme bekommen Kollision (außer auf Weg und Lichtungen)
	var keep := [Vector2(CLEARING.x, CLEARING.z), Vector2(NEST.x, NEST.z), Vector2(UNICORN.x, UNICORN.z), Vector2(INSIDE.x, INSIDE.z)]
	for p in gr.forest_pts:
		var q := Vector2(p.x, p.z)
		if not AREA.grow(-0.5).has_point(q):
			continue
		var free := false
		for k in keep:
			if q.distance_to(k) < 5.0:
				free = true
		for i in PATH.size() - 1:
			if _seg_d(q, PATH[i], PATH[i + 1]) < 2.0:
				free = true
		if free:
			continue
		c.add_box_collider({ "minX": p.x - 0.4, "maxX": p.x + 0.4, "minZ": p.z - 0.4, "maxZ": p.z + 0.4, "top": Grounds.Y + 4.0, "bottom": Grounds.Y }, false, 5)
	# Lichtung: Baumstumpf + Laterne von Hagrid
	gr.pr("Baumstumpf", W(CLEARING.x + 2.0, CLEARING.z - 1.5))
	gr.pr("Laterne_Arm", W(CLEARING.x + 2.0, CLEARING.z - 1.83, 0.98), 0.0, {}, false)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.7, 0.4)
	l.light_energy = 0.8
	l.omni_range = 6.0
	add_child(l)
	l.global_position = W(CLEARING.x + 2.0, CLEARING.z - 1.5, 1.1)
	_build_spider()
	_build_unicorn()
	for i in 4:
		var e := { "a": _eye_mesh(), "b": _eye_mesh(), "t": 0.0, "on": false }
		eyes.append(e)

func _seg_d(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return p.distance_to(a + ab * t)

func _eye_mesh() -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.035; sm.height = 0.07
	mi.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.85, 0.2) if randf() < 0.6 else Color(1.0, 0.25, 0.15)
	mi.material_override = mat
	mi.visible = false
	add_child(mi)
	return mi

func _build_spider() -> void:
	spider = Node3D.new()
	add_child(spider)
	spider.global_position = W(NEST.x, NEST.z)
	spider.add_child(HdProps.make("Spinne_Leib", Vector3.ZERO))
	for k in 8:           # acht Beine, einzeln beweglich
		var side := -1.0 if k < 4 else 1.0
		var hip := Node3D.new()
		var q := k % 4
		hip.position = Vector3(side * 0.3, 1.0, [0.72, 0.46, 0.2, -0.04][q])
		hip.rotation.y = (-side) * [0.85, 0.3, -0.25, -0.85][q] + (0.0 if side > 0.0 else PI)
		hip.add_child(HdProps.make("Spinne_Bein", Vector3.ZERO, 0.0, { "scale": [1.05, 0.98, 0.98, 1.12][q] }))
		spider.add_child(hip)
		legs.append([hip, hip.rotation.y, (q % 2) * PI + (PI if side > 0.0 else 0.0), side])
	_leg_pos = spider.global_position
	# Netze zwischen den Bäumen und ein paar am Boden
	for k in 7:
		var a := k * TAU / 7.0 + 0.4
		var r := 3.2 + 1.6 * absf(sin(k * 2.3))
		var web := HdProps.make("Spinnennetz", W(NEST.x + cos(a) * r, NEST.z + sin(a) * r, 1.7 + 0.5 * sin(k * 3.0)), PI / 2 - a + 0.5 * sin(k * 5.0), { "scale": 1.1 + 0.5 * absf(cos(k * 1.7)) })
		web.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(web)

var legs: Array = []           # [Hüfte, Ruhewinkel, Phase, Seite]
var _leg_pos := Vector3.ZERO
var _leg_t := 0.0
var _leg_amp := 0.0

func _spider_legs(dt: float) -> void:
	var p := spider.global_position
	var v := p.distance_to(_leg_pos) / maxf(dt, 0.001)
	_leg_pos = p
	_leg_amp = lerpf(_leg_amp, clampf(v / 2.0, 0.06, 1.0), 1.0 - exp(-6.0 * dt))
	_leg_t += dt * (1.2 + minf(v, 6.0) * 5.0)
	for l in legs:
		var s := sin(_leg_t + l[2])
		l[0].rotation.y = l[1] + s * 0.3 * _leg_amp
		l[0].rotation.z = maxf(0.0, cos(_leg_t + l[2])) * 0.28 * _leg_amp

func _build_unicorn() -> void:
	unicorn = Node3D.new()
	add_child(unicorn)
	unicorn.global_position = W(UNICORN.x, UNICORN.z)
	unicorn.add_child(HdProps.make("Einhorn", Vector3.ZERO))
	var l := OmniLight3D.new()
	l.light_color = Color(0.75, 0.85, 1.0)
	l.light_energy = 1.0
	l.omni_range = 5.0
	l.position.y = 1.4
	unicorn.add_child(l)

# ---------------- täglich (FreeRoam.refresh_day) ----------------
func spawn() -> void:
	# Gatter: Platzhalter ersetzen
	for ph in gr.placeholders:
		if str(ph.label) == "Verbotener Wald":
			g.remove_interact(ph)
	fr._add({ "pos": Grounds.FOREST_GATE + Vector3(1.6, 0, 0), "r": 3.0, "label": "In den Verbotenen Wald", "who": "any", "immer": true, "on_done": func(): _go(true) })
	fr._add({ "pos": W(INSIDE.x + 0.6, INSIDE.z), "r": 3.4, "label": "Raus aus dem Wald", "who": "any", "immer": true, "on_done": func(): _go(false) })
	_uni_gone = false
	unicorn.visible = g.dark_level and not g.day_done.has("einhorn")
	if unicorn.visible:
		fr._add({ "pos": W(UNICORN.x, UNICORN.z + 2.2), "r": 1.6, "who": "cat", "hold": 2.0, "label": "Ganz leise anschleichen …",
			"cond": func(): return unicorn.visible,
			"on_done": func():
				g.day_done["einhorn"] = 1
				g.add_item("einhornhaar", 1)
				g.audio.play("pickup", -4.0, 1.6)
				g.ui.show_card("Mrs. Norris", "Ein Einhornhaar", "Das Einhorn hat sich streicheln lassen. Von einer KATZE. Der Mann am Bootshaus zahlt dafür viel.", 3.5)
				var tw := unicorn.create_tween()
				tw.tween_property(unicorn, "global_position", unicorn.global_position + Vector3(-6, 0, -4), 2.0)
				tw.tween_callback(func(): unicorn.visible = false; unicorn.global_position = W(UNICORN.x, UNICORN.z)) })
	# Spinnengift: Spinne mit der Laterne weglocken, dann schleicht Mrs. Norris ins Nest
	if not g.day_done.has("spinnengift"):
		fr._add({ "pos": W(NEST.x + 1.5, NEST.z), "r": 1.8, "who": "cat", "hold": 2.5, "label": "Giftbeutel aus dem Netz zupfen",
			"cond": func(): return _spider_away(),
			"on_done": func():
				g.day_done["spinnengift"] = 1
				g.audio.play("pickup", -4.0, 0.7)
				if int(g.chapter) >= 5:
					g.add_sickel(8, "Spinnengift. Snape zahlt und fragt nicht, woher")
					return
				g.add_item("spinnengift", 1)
				g.ui.show_card("Mrs. Norris", "Spinnengift", "Ein prall gefüllter Giftbeutel. Zutat für den zweiten Schulrat-Trank – zusammen mit einem Trollzahn und zwei Waldkräutern.", 3.5)
				if fr.kk:
					fr.kk.setup_brew() })
	# Waldkräuter
	var rng := RandomNumberGenerator.new()
	rng.seed = g.day * 7919 + 3
	for i in 5:
		var key := "kraut_%d" % i
		if g.day_done.has(key):
			continue
		var p := W(rng.randf_range(-118, -76), rng.randf_range(30, 90))
		p.y = g.ground_at(p.x, p.z, p.y + 1.0)
		var plant := Node3D.new()
		add_child(plant)
		plant.global_position = p
		fr.nodes.append(plant)
		plant.add_child(HdProps.make("Waldkraut", Vector3.ZERO, rng.randf() * TAU, { "scale": 1.25 }))
		fr._add({ "pos": p, "r": 1.2, "who": "any", "hold": 0.8, "label": "Waldkräuter pflücken", "on_done": func():
			g.day_done[key] = 1
			if is_instance_valid(plant):
				plant.queue_free()
			g.add_item("waldkraut", 1)
			g.audio.play("pickup", -8.0, 1.1)
			g.ui.toast("+1 Waldkraut (%d). Drei davon → Muntermacher im Büro-Kessel." % int(g.items.waldkraut), 1.8) })
	# Strafarbeit: manche Nächte
	if g.dark_level and g.day >= 3 and g.day % 2 == 1 and not g.day_done.has("strafarbeit"):
		fr._add({ "pos": Grounds.ENTRY + Vector3(0, 0, 3.0), "r": 2.0, "label": "Strafarbeit: zwei Schüler in den Wald führen", "on_done": start_duty })
		g.ui.tip("Heute Nacht: [b]Strafarbeit im Wald[/b]. Zwei Schüler warten vor dem Schlossportal.", 4.0)

func _go(enter: bool) -> void:
	var to := W(INSIDE.x - 2.0, INSIDE.z) if enter else W(OUTSIDE.x, OUTSIDE.z)
	if enter and not g.dark_level and not g.ruf.wege.get("wald_tag", false):
		g.ruf.wege["wald_tag"] = true
		g.ui.toast("Selbst tagsüber ist es da drin dunkel. Laterne an!", 2.4)
	await g.ui.fade(1.0, 0.35)
	var who: Array = [g.filch, g.cat]
	for a in who:
		g.place_actor(a, to + Vector3(0, 0.05, 0) + (Vector3(0, 0, 1.2) if a == g.cat else Vector3.ZERO), -PI / 2 if enter else PI / 2)
	if not duty.is_empty():
		var i := 0
		for k in duty.kids:
			if is_instance_valid(k.npc) and not k.flee:   # Mitläufer kommen mit durchs Gatter
				k.npc.path = []
				k.npc.global_position = to + Vector3(1.5 if enter else -1.5, 0, -1.0 + i * 2.0)
			i += 1
	g.set_camera_behind(g.active)
	g.update_camera(1.0)
	await g.ui.fade(0.0, 0.35)
	if enter and g.dark_level and not g.ruf.wege.get("zentaur", false):
		g.ruf.wege["zentaur"] = true
		await g.wait(2.0)
		g.ui.toast("[i]Eine Stimme aus dem Dunkeln: „Der Mars ist heute sehr hell, Hausmeister.“[/i]", 3.5)
		await g.wait(3.0)
		g.bubble(g.filch, "Mir doch egal. Wer ist da?! … Hallo?!", 2.4, 2.25)

# ---------------- Stimmung, Gefahren ----------------
func _process(dt: float) -> void:
	if g == null or g.state != "play":
		return
	var now := is_inside(g.active.global_position)
	if now != inside:
		inside = now
		_fog(now)
	if not duty.is_empty():
		_duty_tick(dt)
	if not inside:
		for e in eyes:
			e.a.visible = false; e.b.visible = false
		return
	_spider_legs(dt)
	if unicorn.visible:      # ruhiger Atem
		unicorn.scale = Vector3(1.0 + 0.008 * sin(g.t * 1.6), 1.0 + 0.005 * sin(g.t * 1.6), 1.0)
	var fp: Vector3 = g.active.global_position
	# Augen im Dunkeln
	_eye_cd -= dt
	for e in eyes:
		if e.on:
			e.t -= dt
			var d: float = (e.a.global_position - fp).length()
			if e.t <= 0.0 or d < 5.0:
				e.on = false
				e.a.visible = false; e.b.visible = false
				if d < 5.0:
					g.audio.play("whoosh", -12.0, 0.5)
	if _eye_cd <= 0.0:
		_eye_cd = randf_range(3.0, 7.0)
		for e in eyes:
			if not e.on:
				var a := randf() * TAU
				var r := randf_range(9.0, 14.0)
				var p := fp + Vector3(cos(a) * r, 0, sin(a) * r)
				if not AREA.has_point(Vector2(p.x, p.z)):
					break
				p.y = g.ground_at(p.x, p.z, fp.y + 1.0) + randf_range(0.5, 1.8)
				var side := Vector3(-sin(a), 0, cos(a)) * 0.08
				e.a.global_position = p - side; e.b.global_position = p + side
				e.a.visible = true; e.b.visible = true
				e.on = true; e.t = randf_range(2.5, 5.0)
				break
	# Rascheln
	_rustle_cd -= dt
	if _rustle_cd <= 0.0:
		_rustle_cd = randf_range(5.0, 11.0)
		g.audio.play("whoosh", -16.0, randf_range(0.3, 0.6))
		if randf() < 0.25:
			g.bubble(g.filch, ["W-wer ist da?", "Das war nur der Wind. Nur der Wind.", "Mrs. Norris? Bist du das?", "Ich hab keine Angst. Ich hab nur kalte Füße."].pick_random(), 2.0, 2.25)
	# Spinne
	_spider_cd -= dt
	var sd: float = Vector2(g.filch.global_position.x - NEST.x, g.filch.global_position.z - NEST.z).length()
	if not _attacking:
		var lit: bool = g.filch.lantern_mode == 0 and is_inside(g.filch.global_position)
		var to_f: Vector3 = g.filch.global_position - spider.global_position
		to_f.y = 0.0
		if not _lured:
			_stare = 0.0
		if not _lured and lit and sd < 16.0 and sd >= 7.5 and _spider_cd <= 0.0:
			_lured = true
			g.audio.play("whoosh", -8.0, 0.4)
			if not g.day_done.has("spinnengift"):
				g.ui.tip("Die Spinne krabbelt auf das [b]Laternenlicht[/b] zu – jetzt mit [b]Mrs. Norris[/b] ins Nest!", 4.0)
		if _lured:
			var home: Vector3 = W(NEST.x, NEST.z)
			if not lit or sd > 22.0:
				_lured = false
				var back := spider.create_tween()
				back.tween_property(spider, "global_position", home, 2.5)
			elif to_f.length() < 3.0:
				spider.rotation.y = atan2(to_f.x, to_f.z)
				_stare += dt              # starrt erst ins Licht, dann springt sie
				if _stare > 6.0:
					_lured = false
					_stare = 0.0
					_spider_cd = 10.0
					_spider_attack()
			else:
				spider.rotation.y = atan2(to_f.x, to_f.z)
				var np: Vector3 = spider.global_position + to_f.normalized() * 0.8 * dt
				np.y = g.ground_at(np.x, np.z, np.y + 1.0)
				spider.global_position = np
		elif sd < 7.5 and _spider_cd <= 0.0 and g.active == g.filch:
			_spider_cd = 10.0
			_spider_attack()
	# Einhorn flieht vor lautem Filch
	if unicorn.visible and not _uni_gone:
		var ud: float = Vector2(g.filch.global_position.x - UNICORN.x, g.filch.global_position.z - UNICORN.z).length()
		if ud < 7.0 and not g.filch.sneaking:
			_uni_gone = true
			g.ui.toast("Das Einhorn hebt den Kopf – und ist weg. Zu laut, Argus. (Mrs. Norris wäre leiser.)", 3.0)
			var tw := unicorn.create_tween()
			tw.tween_property(unicorn, "global_position", unicorn.global_position + Vector3(-8, 0, -6), 1.5)
			tw.tween_callback(func(): unicorn.visible = false; unicorn.global_position = W(UNICORN.x, UNICORN.z))

func _spider_away() -> bool:
	return Vector2(spider.global_position.x - NEST.x, spider.global_position.z - NEST.z).length() > 4.5

func _spider_attack() -> void:
	_attacking = true
	var to: Vector3 = g.filch.global_position
	var start := spider.global_position
	var dir: Vector3 = to - start
	dir.y = 0.0
	spider.rotation.y = atan2(dir.x, dir.z)
	g.audio.play("alert", -2.0, 0.6)
	g.cam_shake = 0.5
	var tw := spider.create_tween()
	tw.tween_property(spider, "global_position", start + dir.normalized() * maxf(0.0, dir.length() - 1.5), 0.35)
	await tw.finished
	g.bubble(g.filch, ["SPINNE! SPINNE! MAMAAA!", "AAAH! Die hat ACHT Augen!", "Nicht beißen! Ich schmeck nach Öl!"].pick_random(), 2.2, 2.25)
	g.stamina = 0.0
	var push: Vector3 = g.filch.global_position + dir.normalized() * 3.0
	push.y = g.ground_at(push.x, push.z, push.y + 1.0)
	g.place_actor(g.filch, push, g.filch.yaw)
	await g.wait(1.0)
	var back := spider.create_tween()
	back.tween_property(spider, "global_position", W(NEST.x, NEST.z), 1.2)
	await back.finished
	_attacking = false

func _fog(on: bool) -> void:
	var env: Environment = g.world_env.environment
	if on:
		_fog_prev = { "d": env.fog_density, "c": env.fog_light_color }
		env.fog_density = 0.045
		env.fog_light_color = Color(0.06, 0.07, 0.08)
	elif not _fog_prev.is_empty():
		env.fog_density = _fog_prev.d
		env.fog_light_color = _fog_prev.c

# ---------------- Strafarbeit ----------------
func start_duty() -> void:
	g.day_done["strafarbeit"] = 1
	var kids: Array = []
	for i in 2:
		var file: String = g.crowd.next_student() if g.crowd else ["kid1", "kid2"][i]
		var p: Vector3 = Grounds.ENTRY + Vector3(-1.2 + i * 2.4, 0, 4.5)
		var n: Npc = g.make_npc(file, p, PI, "student")
		n.set_meta("map_name", "Nachsitzer")
		kids.append({ "npc": n, "flee": false, "away": 0.0 })
	duty = { "kids": kids, "phase": "hin", "work_t": 0.0, "flee_cd": 25.0, "lost_t": 0.0, "prev_obj": g.ui.obj_text.text if g.ui.obj_panel.visible else "" }
	await g.say([
		["erzaehler", "Zwei Nachsitzer, blass wie Kerzenwachs. „Müssen wir echt in den WALD?“"],
		["filch", "Früher hat man Schüler an den Daumen aufgehängt. Heute gehen wir spazieren. Ihr habt Glück."],
		["filch", "Mir nach. Zur Lichtung. Und wer abhaut, den holt die Spinne. Oder ich. Ich bin schlimmer."],
	])
	g.ui.set_objective("Strafarbeit: die Nachsitzer zur Lichtung im Wald führen (Gatter westlich von Hagrids Hütte).")

func _duty_tick(dt: float) -> void:
	var fp: Vector3 = g.filch.global_position
	var all_near := true
	var i := 0
	for k in duty.kids:
		var n: Npc = k.npc
		if not is_instance_valid(n):
			continue
		var d: float = (n.global_position - fp).length()
		if k.flee:
			if d < 2.0:
				k.flee = false
				n.path = []
				g.bubble(g.filch, ["Zurück in die Reihe, du Made!", "HIERGEBLIEBEN!", "Wohin des Wegs, junger Mann?!"].pick_random(), 1.8, 2.25)
				g.bubble(n, "Ja-ja, schon gut …", 1.6, 2.2)
			elif d > 30.0:
				k.away += dt
		else:
			k.away = maxf(0.0, k.away - dt)
			var off: Vector3 = Vector3(-1.2 + i * 2.4, 0, 0).rotated(Vector3.UP, g.filch.yaw) - g.filch.forward() * 2.0
			var tgt: Vector3 = fp + off
			if (n.global_position - tgt).length() > 1.2:
				n.go([tgt], 3.6 if d > 6.0 else 2.6)
			else:
				n.path = []
				n.face_point(fp)
		if d > 6.0:
			all_near = false
		if k.away > 25.0:
			_duty_end(false)
			return
		i += 1
	# ab und zu haut einer ab (nicht während der Arbeit)
	if duty.phase != "arbeit":
		duty.flee_cd -= dt
		if duty.flee_cd <= 0.0:
			duty.flee_cd = randf_range(22.0, 38.0)
			var k: Dictionary = duty.kids.pick_random()
			if not k.flee and is_instance_valid(k.npc):
				k.flee = true
				var n: Npc = k.npc
				var a := randf() * TAU
				var to := n.global_position + Vector3(cos(a), 0, sin(a)) * 16.0
				n.go([to], 2.6)
				g.bubble(n, ["Da war was! ICH HAU AB!", "AUGEN! Da sind AUGEN!", "Ich geh nach Hause!", "Tschüss, Opa!"].pick_random(), 2.2, 2.2)
	match duty.phase:
		"hin":
			if all_near and Vector2(fp.x - CLEARING.x, fp.z - CLEARING.z).length() < 5.0:
				duty.phase = "arbeit"
				duty.work_t = 14.0
				g.ui.set_objective("Strafarbeit: aufpassen, während die beiden Mondkraut suchen …")
				for k in duty.kids:
					if is_instance_valid(k.npc):
						k.npc.rig.crouch = 1.0
				g.bubble(duty.kids[0].npc, "Das hier ist so unfair. Ich hab nur EINE Stinkbombe geworfen.", 2.6, 2.2)
		"arbeit":
			duty.work_t -= dt
			if duty.work_t <= 0.0:
				duty.phase = "zurueck"
				for k in duty.kids:
					if is_instance_valid(k.npc):
						k.npc.rig.crouch = 0.0
				g.add_item("waldkraut", 2)
				g.ui.toast("Die Nachsitzer haben 2 Waldkräuter gefunden – Filch „verwahrt“ sie.", 2.2)
				g.ui.set_objective("Strafarbeit: die Nachsitzer wieder aus dem Wald bringen (zum Gatter).")
		"zurueck":
			if all_near and not is_inside(fp) and fp.distance_to(Grounds.FOREST_GATE) < 10.0:
				_duty_end(true)

func _duty_end(ok: bool) -> void:
	var prev: String = duty.prev_obj
	for k in duty.kids:
		if is_instance_valid(k.npc):
			k.npc.queue_free()
	duty = {}
	g.ui.set_objective(prev)
	if ok:
		g.audio.play("success")
		g.ui.show_card("Strafarbeit erledigt", "Beide zurück. Beide verstört.", "McGonagall ist zufrieden. Die Nachsitzer werden nie wieder Stinkbomben werfen. Vermutlich.", 3.5)
		g.add_sickel(6, "Strafarbeit beaufsichtigt")
		g.add_ansehen(4.0, "silent")
		g.ruf.add_rescue(4, "Strafarbeit im Wald ordentlich beaufsichtigt")
	else:
		g.ui.toast("Ein Nachsitzer ist im Wald verschwunden! Hagrid findet ihn morgens – schlafend in einem Busch. McGonagall ist NICHT zufrieden.", 3.5)
		g.add_ansehen(-5.0, "Nachsitzer im Wald verloren")
