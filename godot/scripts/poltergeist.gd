# Poltergeist: Bonusmodus aus dem Hauptmenü, diesmal aus der anderen Sicht. Man spielt PEEVES, und Filch jagt einen mit dem Mopp.
# Fliegen, Wasserbomben werfen, acht Streiche spielen, bis das Chaos voll ist – oder bis der Blutige Baron einen erwischt.
# Schreibt NIE den Spielstand der Geschichte, nur die beste Zeit im Fortschritt.
class_name Poltergeist
extends Chapter2

const DAUER := 300.0
const START := Vector3(2.0, 2.4, 9.0)
const RUFE := ["PEEVES! Komm da RUNTER!", "Ich krieg dich! Ich krieg dich JEDES Jahr FAST!", "Das wisch ICH wieder auf! ICH!", "Fünfundzwanzig Jahre! FÜNFUNDZWANZIG!", "Ich hol den BARON!", "Bleib STEHEN! … Schweb STILL!"]
const NASS := ["IIIH! Meine Haare!", "PEEVES!!", "Das war mein TROCKENER Umhang!", "Ist das … Wasser? Bitte sag, dass das Wasser ist.", "Das kriegt meine Mutter zu hören!", "Mein Aufsatz! Danke!"]
const BARON_WEG := [[Vector3(-13, 1.0, -17), Vector3(0, 1.0, -12), Vector3(12, 1.0, -2), Vector3(6, 1.0, 15), Vector3(-8, 1.0, 15)],
	[Vector3(0, 1.0, -58), Vector3(0, 1.0, -30), Vector3(0, 1.0, -14), Vector3(-6, 1.0, 4), Vector3(-14, 1.0, 13)],
	[Vector3(14, 1.0, 16), Vector3(-4, 1.0, 10), Vector3(0, 1.0, -10), Vector3(0, 1.0, -30), Vector3(0, 1.0, -56)]]

var pv: Peeves
var v := Vector3.ZERO
var chaos := 0.0
var rest := DAUER
var laeuft := false
var bomben := 5.0
var wurf_cd := 0.0
var dreh := 0.0              # noch so lange benommen
var treffer := 0
var geklatscht := 0
var gebeugt := 0             # vor dem Baron verneigt
var streiche: Array = []     # { id, ort, name, da }
var its: Array = []
var da: Array = []
var fliegend: Array = []     # { n, v }
var nass := {}               # Figur → bis wann
var f_weg: Array = []
var f_plan := 0.0
var f_puste := 6.0
var f_ruf := 3.0
var f_nass := 0.0
var f_haengt := 0.0
var f_alt := Vector3.ZERO
var schlag_cd := 0.0
var schlag := 0.0
var baron: Node3D
var b_t := 50.0
var b_i := 0
var b_weg: Array = []
var b_blick := 0.0
var meld := ""
var helfer: Chapter1

func run(_start := 0) -> void:
	castle = g.castle
	annex = Annex.new()
	g.lnode(annex)
	annex.build(g)
	annex.castle_door_meshes()
	g.solo = true
	g.no_switch = true
	g.cat_pinned = true
	g.active = g.cat                       # unsichtbare Trägerin für Kamera und Aktionen: fliegt mit Peeves mit
	g.cat.model.visible = false
	g.cat.set_physics_process(false)
	g.cat.collision_layer = 0
	_day()
	while true:
		await _runde()

func _runde() -> void:
	var ui: GameUI = g.ui
	chaos = 0.0; rest = DAUER; bomben = 5.0; treffer = 0; geklatscht = 0; gebeugt = 0; dreh = 0.0; b_t = 50.0; b_i = randi() % 3; meld = ""; nass = {}
	f_puste = 6.0; f_nass = 0.0; schlag_cd = 0.0; v = Vector3.ZERO
	g.control_lock = true
	ui.show_hud(false)
	await ui.fade(1.0, 0.3)
	_raeumen()
	pv = Peeves.new()
	g.lnode(pv)
	pv.global_position = START
	g.cat.global_position = START
	g.place_actor(g.filch, Vector3(-3.0, 0, -6.0), 0.8)
	g.filch.set_lantern_mode(1)
	g.cam_yaw = 0.0
	g.cam_pitch = -0.25
	g.update_camera(1.0)
	_streiche()
	ui.set_bonus("spuk")
	await ui.show_card("Und jetzt mal andersrum", "Poltergeist", "Heute bist du das Problem.", 2.6)
	ui.fade(0.0, 0.6)
	g.cine_begin()
	g.cine_shot(Vector3(3.6, 2.6, 6.2), START + Vector3(0, 0.7, 0), 46.0)
	pv.look_at_target = g.cine_cam
	g.audio.play("cackle", -2.0)
	await ui.say([
		["peeves", "Filchi hat GEWISCHT! Den ganzen Hof! Den ganzen Gang! Alles BLITZEBLANK!"],
		["peeves", "Wie … wie TRAURIG."],
		["erzaehler", "Peeves hat fünf Minuten, einen Beutel Wasserbomben und noch nie im Leben etwas bereut."]])
	pv.look_at_target = null
	g.cine_end()
	ui.tip("[b]WASD[/b] fliegen, [b]Leertaste[/b] höher, [b]C (halten)[/b] tiefer, [b]Shift[/b] schneller. [b]Linke Maustaste[/b] oder [b]G[/b]: Wasserbombe. Streiche spielst du dicht am Boden mit [b]E[/b]. Und bleib über [b]Filchs Mopp[/b]!", 13.0)
	laeuft = true
	while laeuft:
		await g.get_tree().process_frame
		var dt: float = minf(g.get_process_delta_time(), 0.05)
		if g.state != "play" or g.in_cine:
			continue
		_flug(dt)
		if g.control_lock or g.ui.dialog_active:
			continue
		rest -= dt
		chaos = maxf(0.0, chaos - 0.3 * dt)
		_bomben(dt)
		_filch(dt)
		_baron(dt)
		_tafel()
		if chaos >= 99.5 or rest <= 0.0:
			laeuft = false
	await _schluss()

func _tafel() -> void:
	var farbe := "7a3fa0"
	var n: int = streiche.filter(func(s): return s.da).size()
	var s := "[b]%d:%02d[/b]\nChaos  [color=#%s]%s[/color]\nStreiche: [b]%d/%d[/b] · Wasserbomben: %s" % [int(rest) / 60, int(rest) % 60, farbe, Nachtschicht.balken_(chaos / 100.0), n, streiche.size(), "●".repeat(int(bomben)) + "○".repeat(5 - int(bomben))]
	if s != meld:
		meld = s
		g.ui.set_objective(s)

func _plus(n: float, wo: Vector3, text := "") -> void:
	chaos = clampf(chaos + n, 0.0, 100.0)
	var l := Label3D.new()
	l.text = ("%+d Chaos" % int(n)) + ("\n" + text if text != "" else "")
	l.font = load("res://fonts/Caladea-Bold.ttf")
	l.font_size = 60
	l.pixel_size = 0.005
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.outline_size = 14
	l.modulate = Color(0.85, 0.6, 1.0) if n > 0 else Color(1.0, 0.45, 0.35)
	l.outline_modulate = Color(0.12, 0.05, 0.16)
	g.lnode(l)
	l.global_position = wo + Vector3(0, 1.2, 0)
	var tw := l.create_tween()
	tw.tween_property(l, "global_position:y", wo.y + 2.4, 1.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.5).set_delay(0.7)
	tw.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.5).set_delay(0.7)
	tw.tween_callback(l.queue_free)

# ------------------------------------------------------------- Fliegen
func _flug(dt: float) -> void:
	if not is_instance_valid(pv):
		return
	var will := Vector3.ZERO
	var frei: bool = not g.control_lock and not g.ui.dialog_active and dreh <= 0.0
	if frei:
		var m := Input.get_vector("move_l", "move_r", "move_b", "move_f")
		will = Vector3(-sin(g.cam_yaw), 0, -cos(g.cam_yaw)) * m.y + Vector3(cos(g.cam_yaw), 0, -sin(g.cam_yaw)) * m.x
		will *= 8.6 if Input.is_action_pressed("run") else 5.6
		will.y = (3.6 if Input.is_action_pressed("jump") else 0.0) - (3.6 if Input.is_action_pressed("sneak") else 0.0)
	if dreh > 0.0:
		dreh -= dt
		pv.rotation.y += dt * 14.0
		will = Vector3(0, -0.6, 0)
	v = v.lerp(will, minf(1.0, dt * 4.5))
	var p := pv.global_position
	for achse in [Vector3(v.x, 0, 0), Vector3(0, 0, v.z), Vector3(0, v.y, 0)]:
		var q: Vector3 = p + achse * dt
		if _frei(q):
			p = q
		elif achse.y == 0.0:
			v -= achse * 0.6
	p.x = clampf(p.x, -18.4, 18.4) if p.z > -21.0 else clampf(p.x, -2.9, 2.9)
	p.z = clampf(p.z, -60.2, 18.4)
	p.y = clampf(p.y, castle.ground_at(p.x, p.z, p.y) + 0.12, 6.5 if p.z > -18.4 else 2.7)
	pv.global_position = p
	if dreh <= 0.0 and Vector2(v.x, v.z).length() > 0.5:
		pv.rotation.y = lerp_angle(pv.rotation.y, atan2(v.x, v.z), minf(1.0, dt * 8.0))
	pv.rotation.x = lerpf(pv.rotation.x, clampf(Vector2(v.x, v.z).length() * 0.05, 0.0, 0.4), dt * 5.0)
	g.cat.global_position = p + Vector3(0, 0.25, 0)
	g.cat.velocity = Vector3.ZERO

func _frei(p: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var s := SphereShape3D.new()
	s.radius = 0.3
	q.shape = s
	q.collision_mask = 1
	q.transform.origin = p + Vector3(0, 0.75, 0)
	return g.get_viewport().world_3d.direct_space_state.intersect_shape(q, 1).is_empty()

# ------------------------------------------------------------- Wasserbomben
func _bomben(dt: float) -> void:
	bomben = minf(5.0, bomben + dt * 0.8)
	wurf_cd -= dt
	if wurf_cd <= 0.0 and bomben >= 1.0 and dreh <= 0.0 and (Input.is_action_pressed("spit") or (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not Pad.an)):
		werfen(-g.camera.global_transform.basis.z)
	for b in fliegend.duplicate():
		var n: Node3D = b.n
		b.v.y -= 9.8 * dt
		var a := n.global_position
		var z: Vector3 = a + b.v * dt
		var weg := false
		for o in _opfer():
			var m: Vector3 = o.global_position + Vector3(0, 1.0, 0)
			if absf(z.y - m.y) < 1.1 and Vector2(z.x - m.x, z.z - m.z).length() < 0.7:
				_platsch(z)
				_getroffen(o)
				weg = true
				break
		if not weg:
			var h: Dictionary = g.get_viewport().world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, z, 1))
			if h or z.y < 0.03:
				_platsch(h.position if h else z)
				weg = true
		if weg:
			fliegend.erase(b)
			n.queue_free()
		else:
			n.global_position = z

func werfen(dir: Vector3) -> void:
	wurf_cd = 0.32
	bomben -= 1.0
	var n := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.10
	s.height = 0.22
	n.mesh = s
	var m := StandardMaterial3D.new()
	m.albedo_color = [Color(0.85, 0.2, 0.25), Color(0.2, 0.5, 0.9), Color(0.95, 0.75, 0.15), Color(0.4, 0.75, 0.3)].pick_random()
	m.roughness = 0.15
	n.material_override = m
	g.lnode(n)
	n.global_position = pv.global_position + Vector3(0, 0.8, 0) + dir * 0.35
	fliegend.append({ "n": n, "v": dir * 13.5 + Vector3(0, 1.8, 0) + v * 0.4 })
	g.audio.play("whoosh", -10.0, 1.6)

func _opfer() -> Array:
	var l: Array = [g.filch]
	if g.crowd:
		for e in g.crowd.npcs:
			if is_instance_valid(e.npc) and e.npc.visible:
				l.append(e.npc)
	return l

func _platsch(p: Vector3) -> void:
	g.audio.play("splat", -5.0, randf_range(1.1, 1.4))
	var s := GPUParticles3D.new()
	s.amount = 34
	s.lifetime = 0.6
	s.one_shot = true
	s.explosiveness = 0.95
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3.UP
	pm.spread = 70.0
	pm.initial_velocity_min = 1.2
	pm.initial_velocity_max = 3.6
	pm.gravity = Vector3(0, -9.8, 0)
	pm.scale_min = 0.4
	pm.scale_max = 1.2
	s.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.08, 0.08)
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.albedo_color = Color(0.8, 0.88, 0.96, 0.75)
	m.albedo_texture = Station.puff_tex()
	q.material = m
	s.draw_pass_1 = q
	g.lnode(s)
	s.global_position = p
	s.emitting = true
	g.get_tree().create_timer(1.3).timeout.connect(func(): if is_instance_valid(s): s.queue_free())
	var y: float = castle.ground_at(p.x, p.z, p.y + 0.2)
	var f := MeshInstance3D.new()
	var pl := PlaneMesh.new()
	pl.size = Vector2.ONE * randf_range(0.8, 1.2)
	f.mesh = pl
	var fm := Prints.material(Prints.puddle(), Color(0.10, 0.13, 0.17, 0.75))
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	fm.roughness = 0.05
	f.material_override = fm
	f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.lnode(f)
	f.global_position = Vector3(p.x, y + 0.02, p.z)
	f.rotation.y = randf() * TAU
	var tw := f.create_tween()
	tw.tween_interval(25.0)
	tw.tween_property(fm, "albedo_color:a", 0.0, 2.0)
	tw.tween_callback(f.queue_free)

func _getroffen(o: Node3D) -> void:
	var war: float = nass.get(o, -99.0)
	var jetzt := DAUER - rest
	if o == g.filch:
		if jetzt - war < 4.0:
			return
		nass[o] = jetzt
		f_nass = 3.0
		treffer += 1
		g.bubble(o, ["PFFT! MEIN MANTEL!", "Das war SAUBER! ICH war sauber!", "ICH BIN NASS! ICH BIN SCHON WIEDER NASS!"].pick_random(), 1.8, 2.1)
		_plus(5, o.global_position, "Filch!")
		return
	if jetzt - war < 18.0:              # schon nass
		_plus(1, o.global_position)
		nass[o] = jetzt
		return
	nass[o] = jetzt
	treffer += 1
	var lehrer: bool = String(o.scene_file).get_file().begins_with("g_") and o.head_h > 1.9
	g.bubble(o, "PEEVES! Fünfzig Punkte Abzug für … für NIEMANDEN! ARGH!" if lehrer else NASS.pick_random(), 2.2, 2.25)
	_plus(7 if lehrer else 3, o.global_position, "Lehrer!" if lehrer else "")
	for e in g.crowd.npcs:
		if e.npc == o:
			e.spooked = g.crowd.t + 5.0

# ------------------------------------------------------------- Streiche (alle dicht am Boden – da kommt Filch dran)
func _streich(id: String, nm: String, ort: Vector3, dauer: float, tat: Callable) -> void:
	var s := { "id": id, "ort": ort, "da": false, "mk": g.add_marker(ort, 2.2) }
	streiche.append(s)
	s.it = g.add_interact({ "pos": ort, "r": 1.9, "who": "cat", "hold": dauer, "sound": "click", "label": nm, "cond": func(): return laeuft and dreh <= 0.0, "on_done": func():
		s.da = true
		g.remove_marker(s.mk)
		g.audio.play("cackle", -5.0, 1.15)
		_plus(8, ort, "")
		tat.call() })

func _dazu(n: Node3D, p: Vector3, yaw := 0.0) -> Node3D:
	g.lnode(n)
	n.global_position = p
	n.rotation.y = yaw
	da.append(n)
	return n

func _fallen(n: Node3D, achse: String, wert: float) -> void:
	var tw := n.create_tween()
	tw.tween_property(n, "rotation:" + achse, wert, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	g.audio.play("clank", -2.0, 0.6)

func _streiche() -> void:
	# Fass umwerfen
	var fass := _dazu(HdProps.make("Fass", Vector3.ZERO), Vector3(-6.4, 0, -16.6))
	_streich("fass", "Fass umwerfen", Vector3(-6.4, 0, -15.6), 1.4, func():
		_fallen(fass, "x", PI / 2)
		fass.position.y = 0.28
		for i in 3:
			_platsch(Vector3(-6.4 + randf_range(-0.8, 0.8), 0.1, -15.4 + randf_range(-0.3, 0.8))))
	# Brunnen: Schaumbad
	_streich("schaum", "Seife in den Brunnen kippen", Vector3(16.2, 0, 5.0), 2.0, _schaum)
	# Müllkarren
	var ton := _dazu(HdProps.make("Karren", Vector3.ZERO), Vector3(8.6, 0, 16.4), 0.4)
	_streich("muell", "Müllkarren auskippen", Vector3(7.6, 0, 15.6), 1.6, func():
		_fallen(ton, "z", 0.5)
		for i in 16:
			var m := HdProps.make(["Papierknaeuel", "Bonbonpapier", "Muell_Flasche", "Muell_Popcorn", "Socke"][i % 5], Vector3.ZERO, randf() * TAU, { "scale": 1.3 })
			_dazu(m, Vector3(7.4 + randf_range(-1.6, 1.4), 0.02, 14.6 + randf_range(-1.4, 1.0)), randf() * TAU))
	# Fackeln im Korridor
	_streich("fackeln", "Fackeln auspusten", Vector3(-2.2, 0, -31.0), 1.6, func():
		g.audio.play("whoosh", 0.0, 0.7)
		for o in castle.torches.slice(0, 4):
			o.fl.visible = false
			o.light.visible = false)
	# Rüstung zerlegen
	helfer = Chapter1.new(g)
	helfer.castle = castle
	helfer.armor = castle.make_armor(true)
	_dazu(helfer.armor, castle.spots.brokenArmor + Vector3(0, 0.15, 0), PI / 2)
	_streich("ruestung", "Rüstung zerlegen", castle.spots.brokenArmor + Vector3(1.1, 0, 0), 1.8, func(): helfer.collapse_armor(true))
	# Kreide
	_streich("kreide", "Etwas Nettes an die Wand schreiben", Vector3(2.3, 0, -42.5), 2.2, func():
		var t := Label3D.new()
		t.text = "FILCHI IST DOOF\nund seine KATZE auch"
		t.font = load("res://fonts/Caveat-Bold.woff")
		t.font_size = 110
		t.pixel_size = 0.0042
		t.outline_size = 0
		t.shaded = true
		t.modulate = Color(0.96, 0.95, 0.9, 0.93)
		var h: Dictionary = g.get_viewport().world_3d.direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(0, 1.7, -42.5), Vector3(6, 1.7, -42.5), 1))
		_dazu(t, Vector3((h.position.x if h else 3.4) - 0.05, 1.75, -42.5), -PI / 2))
	# Stinkbombe
	_streich("stink", "Stinkbombe zünden", Vector3(0.4, 0, -50.0), 1.2, func():
		_dazu(HdProps.make("Stinkbombe", Vector3.ZERO, 0.0, { "scale": 1.5 }), Vector3(0.4, 0, -50.0))
		var f := FogVolume.new()
		f.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
		f.size = Vector3(6.0, 3.4, 9.0)
		var fm := FogMaterial.new()
		fm.density = 0.55
		fm.albedo = Color(0.45, 0.62, 0.15)
		fm.emission = Color(0.03, 0.05, 0.0)
		fm.edge_fade = 0.6
		f.material = fm
		_dazu(f, Vector3(0.4, 1.0, -50.0))
		g.audio.play("zischen", -2.0))
	# Kaugummi im Schlüsselloch
	_streich("kaugummi", "Kaugummi ins Schlüsselloch", Vector3(0.4, 0, -60.2), 2.0, func():
		var k := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 0.055
		s.height = 0.08
		k.mesh = s
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.95, 0.42, 0.62)
		m.roughness = 0.35
		k.material_override = m
		_dazu(k, Vector3(0.62, 1.12, -61.05)))

func _schaum() -> void:
	g.audio.play("splat", -2.0, 0.6)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.97, 0.97, 1.0, 0.9)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.25
	m.rim_enabled = true
	m.rim = 0.6
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var s := SphereMesh.new()
	s.radius = 0.5
	s.height = 1.0
	s.radial_segments = 12
	s.rings = 8
	s.material = m
	mm.mesh = s
	mm.instance_count = 170
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 170:
		var w := rng.randf() * PI
		var r := sqrt(rng.randf()) * 2.1
		var hoch := (1.0 - r / 2.3) * 1.1
		var gr := rng.randf_range(0.18, 0.55)
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * gr), Vector3(-sin(w) * r, rng.randf() * hoch, cos(w) * r)))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	_dazu(n, Castle.BRUNNEN + Vector3(-0.1, 0.02, 0))
	n.scale = Vector3(0.8, 0.05, 0.8)
	n.create_tween().tween_property(n, "scale", Vector3.ONE, 3.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)

# ------------------------------------------------------------- Filch
func _filch(dt: float) -> void:
	var f: Actor = g.filch
	var p := pv.global_position
	var a := f.global_position
	schlag_cd -= dt
	f_plan -= dt
	f_ruf -= dt
	f_nass = maxf(0.0, f_nass - dt)
	var d := Vector2(p.x - a.x, p.z - a.z).length()
	if schlag > 0.0:
		schlag -= dt
		f.input_dir = Vector3.ZERO
		f.model.rotation.x = 0.35 * sin(clampf(schlag / 0.5, 0.0, 1.0) * PI)
		if schlag <= 0.0:
			f.model.rotation.x = 0.0
			f.mop.visible = false
		return
	if f_ruf <= 0.0 and d < 16.0:
		f_ruf = randf_range(5.0, 8.0)
		g.bubble(f, RUFE.pick_random(), 2.0, 2.1)
	if d < 1.75 and p.y - a.y < 1.9 and schlag_cd <= 0.0 and f_nass <= 0.0:
		schlag = 0.5
		schlag_cd = 3.4
		f.yaw = atan2(p.x - a.x, p.z - a.z)
		g.audio.play("whoosh", -2.0, 0.8)
		f.mop.visible = true
		if dreh <= 0.0:
			dreh = 1.5
			geklatscht += 1
			g.audio.play("splat", 0.0, 0.8)
			g.cam_shake = 0.4
			v = Vector3(p.x - a.x, 0, p.z - a.z).normalized() * 6.0
			_plus(-8, p, "KLATSCH!")
			g.bubble(f, ["HAB dich!", "HA! Mit dem MOPP!", "Das war für 1973!"].pick_random(), 1.8, 2.1)
			g.bubble(pv, ["Autsch! Nass! BÄH!", "Der Mopp! Nicht der MOPP!"].pick_random(), 1.5, 1.7)
		return
	if f_plan <= 0.0:
		f_plan = 0.7
		var ziel := Vector3(p.x, 0, p.z)
		f_weg = castle.find_path(a, ziel, 0.3, 1500)
		if d > 1.5 and (f_weg.is_empty() or Vector2(f_weg[-1].x - a.x, f_weg[-1].z - a.z).length() < 0.7):
			f_weg = castle.find_path(a, ziel, 0.1, 1500)        # klemmt an einer Ecke
			if f_weg.is_empty() or Vector2(f_weg[-1].x - a.x, f_weg[-1].z - a.z).length() < 0.7:
				f_weg = [Vector3(a.x + randf_range(-1.5, 1.5), a.y, a.z + randf_range(-1.5, 1.5))]
	while f_weg.size() > 0 and Vector2(f_weg[0].x - a.x, f_weg[0].z - a.z).length() < 0.45:
		f_weg.pop_front()
	var z: Vector3 = f_weg[0] if not f_weg.is_empty() else a
	var r := Vector3(z.x - a.x, 0, z.z - a.z)
	f.input_dir = r.normalized() if r.length() > 0.1 and d > 0.9 else Vector3.ZERO
	# hängt an einem Mäuerchen: drüberspringen
	f_haengt = f_haengt + dt if f.input_dir != Vector3.ZERO and Vector2(a.x - f_alt.x, a.z - f_alt.z).length() < 0.6 * dt else maxf(0.0, f_haengt - dt * 2.0)
	f_alt = a
	if f_haengt > 0.35:
		f_haengt = 0.0
		f.jump()
	var renn := f_puste > 0.0 and d > 2.0 and f_nass <= 0.0
	f_puste = f_puste - dt if renn else (f_puste + dt * 0.9 if f_puste > 0.0 else f_puste + dt)
	if renn and f_puste <= 0.0:
		f_puste = -3.0                     # muss verschnaufen
		g.bubble(f, "Hff … hff … gleich … gleich HAB ich …", 2.0, 2.1)
	f_puste = minf(f_puste, 6.0)
	f.want_run = renn

# ------------------------------------------------------------- Der Blutige Baron
func _baron(dt: float) -> void:
	if baron == null:
		b_t -= dt
		if b_t <= 0.0:
			_baron_kommt()
		return
	if b_weg.is_empty():
		_baron_geht()
		return
	var p := baron.global_position
	var z: Vector3 = b_weg[0]
	var d := z - p
	if d.length() < 0.4:
		b_weg.pop_front()
		return
	baron.global_position += d.normalized() * minf(d.length(), dt * 3.0)
	baron.rotation.y = lerp_angle(baron.rotation.y, atan2(d.x, d.z), dt * 2.5)
	if fmod(b_t, 2.4) < dt:
		g.audio.play("clank", -14.0 if p.distance_to(pv.global_position) > 12.0 else -7.0, 0.45)
	b_t += dt
	var q: Vector3 = pv.global_position + Vector3(0, 0.7, 0) - (p + Vector3(0, 1.6, 0))
	var sieht := q.length() < 13.0 and absf(wrapf(atan2(q.x, q.z) - baron.rotation.y, -PI, PI)) < 0.75 and castle.sight_clear(p + Vector3(0, 1.6, 0), pv.global_position + Vector3(0, 0.7, 0))
	b_blick = clampf(b_blick + (dt / 1.1 if sieht else -dt * 0.8), 0.0, 1.0)
	g.ui.detect(g.screen_pos(p + Vector3(0, 2.3, 0)) if b_blick > 0.02 else null, b_blick)
	if b_blick >= 1.0:
		_verbeugen()

func _baron_kommt() -> void:
	var n: Npc = g.make_npc("g_lucius_malfoy", BARON_WEG[b_i][0], 0.0, "adult")
	n.set_map("Der Blutige Baron", true)
	n.manual = true
	n.geist = true
	n.set_process(false)
	Geist.an(n.model)
	baron = n
	b_weg = (BARON_WEG[b_i] as Array).slice(1)
	b_i = (b_i + 1 + randi() % 2) % 3
	b_blick = 0.0
	b_t = 0.0
	g.audio.play("heulen", -6.0, 0.6)
	g.ui.toast("Ketten rasseln … [b]Der Blutige Baron![/b]\n[font_size=18]Der Einzige, vor dem Peeves Angst hat. Raus aus seinem Blick![/font_size]", 3.4)

func _baron_geht() -> void:
	g.ui.detect(null)
	var alt := baron
	baron = null
	b_t = randf_range(38.0, 52.0)
	var tw := alt.create_tween()
	tw.tween_property(alt, "global_position:y", -3.0, 1.6)
	tw.tween_callback(alt.queue_free)

func _verbeugen() -> void:
	gebeugt += 1
	b_blick = 0.0
	b_weg = []
	g.ui.detect(null)
	g.control_lock = true
	v = Vector3.ZERO
	g.filch.input_dir = Vector3.ZERO
	pv.look_at_target = baron
	(baron as Npc).rotation.y = atan2(pv.global_position.x - baron.global_position.x, pv.global_position.z - baron.global_position.z)
	g.audio.play("alert", -4.0, 0.7)
	await g.ui.say([["baron", "PEEVES."], ["peeves", ["Eure Blutigkeit! Herr Baron! Ich … ich habe hier nur … GELÜFTET, Euer Ehren!", "Schon wieder Ihr! Ich meine: Welche FREUDE, Eure Gruseligkeit!", "Ich WOLLTE gerade aufräumen, Euer Schauerlichkeit! Mit einem LAPPEN!"][mini(gebeugt - 1, 2)]], ["baron", "Hmpf."]])
	pv.look_at_target = null
	g.control_lock = false
	_plus(-12, pv.global_position, "Verbeugung")

# ------------------------------------------------------------- Ende
func _raeumen() -> void:
	for s in streiche:
		g.remove_interact(s.it)
		if not s.da:
			g.remove_marker(s.mk)
	streiche.clear()
	for n in da:
		if is_instance_valid(n):
			n.queue_free()
	da.clear()
	if helfer:
		for n in helfer.fallen:
			if is_instance_valid(n):
				n.queue_free()
		helfer = null
	for b in fliegend:
		b.n.queue_free()
	fliegend.clear()
	for o in castle.torches:
		o.fl.visible = true
		o.light.visible = true
	if is_instance_valid(baron):
		baron.queue_free()
	baron = null
	if is_instance_valid(pv):
		pv.queue_free()

static func titel(sieg: bool, uebrig: float, chaos_: float) -> String:
	if sieg:
		return "Seine Unausstehlichkeit" if uebrig > 120.0 else ("Oberpoltergeist" if uebrig > 45.0 else "Geprüfter Unruhestifter")
	return "Halbe Portion Spuk" if chaos_ > 60.0 else ("Zugluft" if chaos_ > 30.0 else "Gardine")

func _schluss() -> void:
	var ui: GameUI = g.ui
	var sieg := chaos >= 99.5
	g.control_lock = true
	ui.detect(null)
	ui.set_objective("")
	var f: Actor = g.filch
	f.input_dir = Vector3.ZERO
	f.model.rotation.x = 0.0
	f.mop.visible = false
	schlag = 0.0
	if is_instance_valid(baron):
		baron.queue_free()
		baron = null
	g.audio.play("success" if sieg else "fail")
	await ui.fade(1.0, 0.6)
	g.place_actor(f, Vector3(-1.0, 0, -4.0), 0.0)
	pv.rotation = Vector3.ZERO
	pv.global_position = Vector3(0.4, 1.5, -3.4)
	g.cat.global_position = pv.global_position
	g.cine_begin()
	g.cine_shot(Vector3(0.6, 1.7, 0.4), Vector3(-0.4, 1.55, -4.0), 44.0)
	ui.fade(0.0, 0.5)
	if sieg:
		g.audio.play("cackle", 0.0)
		await ui.say([
			["filch", "NEIN! Nein, nein, NEIN! Es war SAUBER! Zwei STUNDEN war es sauber! Mein REKORD!"],
			["peeves", "Und Peevesy hat ihn GEBROCHEN! Peevesy bricht ALLES!"],
			["filch", "Fünfundzwanzig Jahre sag ich zu Dumbledore: ER oder ICH!"],
			["peeves", "Und fünfundzwanzig Jahre sagt er: „Eine Zitronenbrause, Argus?“"],
			["erzaehler", "Keiner von beiden würde es zugeben. Aber ohne den anderen wäre es ein sehr langes Jahrhundert."]])
	else:
		await ui.say([
			["filch", "HA! Alles schon wieder sauber! Hörst du? SAUBER!"],
			["peeves", "Pff. War eh nur Aufwärmen."],
			["filch", "… Morgen, gleiche Zeit?"],
			["peeves", "Gleiche Zeit, Filchi."]])
	await ui.fade(1.0, 0.6)
	g.cine_end()
	ui.show_hud(false)
	g.control_lock = true
	var pd: Dictionary = g._progress()
	var best := int(pd.get("poltergeist", 0))
	var punkte := int(chaos * 10.0) + (int(rest) * 5 if sieg else 0)
	if punkte > best:
		best = punkte
		pd["poltergeist"] = best
		g._store_progress(pd)
	if sieg:
		g.erfolge.gib("poltergeist", true)
	if g.dev_mode != "":
		print("DEV: Poltergeist ", "Sieg" if sieg else "Zeit um", " Chaos ", int(chaos), " Rest ", int(rest), " Treffer ", treffer, " geklatscht ", geklatscht, " Baron ", gebeugt)
	var info := "Treffer mit Wasserbomben: %d   ·   Streiche: %d von %d\nVom Mopp erwischt: %d×   ·   Vor dem Baron verneigt: %d×\n\nTitel: [b]%s[/b]\nBestes Ergebnis bisher: %d Punkte" % [treffer, streiche.filter(func(s): return s.da).size(), streiche.size(), geklatscht, gebeugt, titel(sieg, rest, chaos), best]
	var c: int = await g.choose("%s – %d Punkte" % ["Totales Chaos" if sieg else "Zeit um", punkte], ["Noch mal spuken", "Hauptmenü"], info, false)
	g.control_lock = true
	if c == 1:
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
