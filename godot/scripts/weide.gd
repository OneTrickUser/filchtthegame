# Die Peitschende Weide: steht in den Ländereien und schlägt nach allem, was ihr zu nahe kommt.
# Ein roter Schatten am Boden zeigt den Schlag vorher an. Mrs. Norris kommt an den Knoten am Stamm – dann hält der Baum kurz still.
class_name Weide
extends Node3D

const ORT := Vector3(46.0, -300.0, 36.0)
const L1 := 3.4
const L2 := 3.75
const HOCH := 4.5
const REICH := 7.4            # so weit reicht ein Ast (vom Stamm aus)

var g
var aeste: Array = []          # { a, b, win, k, ziel, ring, phase, t, ph }
var ruhe_t := 0.0             # > 0: Knoten gedrückt, Baum hält still
var wut := 1.0                # 1 = normal, mehr = schneller (Geschichte)
var getroffen := 0
var zahm := false             # in Zwischensequenzen nicht schlagen
var beute: Node3D = null      # Werwolf (Kapitel 6): schlägt am liebsten nach ihm
var t := 0.0
var _cd := 1.5
var _knoten_it = null
var _gesagt := false

func setup(game, gr: Grounds) -> void:
	g = game
	name = "Weide"
	position = ORT
	add_child(HdProps.make("Weide_Stamm", Vector3.ZERO, 0.6, { "schnee": 0.7 } if gr.winter else {}))
	for i in 6:
		var a := Node3D.new()
		add_child(a)
		var w := i * TAU / 6.0 + 0.3
		a.position = Vector3(sin(w) * 0.75, HOCH + 0.25 * sin(i * 2.4), cos(w) * 0.75)
		a.add_child(HdProps.make("Weide_Ast_A", Vector3.ZERO))
		var b := Node3D.new()
		a.add_child(b)
		b.position = Vector3(0, 0, L1)
		b.add_child(HdProps.make("Weide_Ast_B", Vector3.ZERO, 0.0))
		var ring := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2(3.4, 3.4)
		ring.mesh = pm
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_texture = _ring_tex()
		m.albedo_color = Color(0.9, 0.12, 0.05, 0.0)
		ring.material_override = m
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(ring)
		ring.visible = false
		aeste.append({ "a": a, "b": b, "win": w, "phase": "ruhe", "t": 0.0, "ph": i * 1.7, "ring": ring, "ziel": Vector3.ZERO, "yaw": w, "p1": -0.55, "p2": 0.5 })
	var c: Castle = g.castle
	c.add_box_collider({ "minX": ORT.x - 0.95, "maxX": ORT.x + 0.95, "minZ": ORT.z - 0.95, "maxZ": ORT.z + 0.95, "top": ORT.y + 6.0, "bottom": ORT.y }, true, 5)
	gr.put_sign("Nicht anfassen. Ernsthaft.", ORT + Vector3(-10.4, 1.6, 0.0), -PI / 2, 26)
	_knoten()

static var _tex: Texture2D
static func _ring_tex() -> Texture2D:
	if _tex == null:
		var im := Image.create(128, 128, false, Image.FORMAT_RGBA8)
		for y in 128:
			for x in 128:
				var r := Vector2(x - 63.5, y - 63.5).length() / 63.5
				var al := 0.35 * smoothstep(1.0, 0.9, r) + 0.65 * smoothstep(0.80, 0.90, r) * smoothstep(1.0, 0.93, r)
				im.set_pixel(x, y, Color(1, 1, 1, al))
		_tex = ImageTexture.create_from_image(im)
	return _tex

# Knoten unten am Stamm: nur Mrs. Norris ist klein und schnell genug
func _knoten() -> void:
	_knoten_it = g.add_interact({ "pos": ORT + Vector3(-1.5, 0, 0), "r": 1.3, "who": "cat", "label": "Auf den Knoten drücken (Baum hält still)", "extra": true, "on_done": func():
		ruhe_t = 16.0
		g.audio.play("meow", -4.0)
		g.ui.toast("Der Baum erstarrt. [b]16 Sekunden.[/b] Ungefähr.", 2.4)
		g.get_tree().create_timer(16.5).timeout.connect(func(): if is_inside_tree(): _knoten()) })

func boden(p: Vector3) -> Vector3:
	return Vector3(p.x, ORT.y, p.z)

# Winkel für beide Astteile, damit die Spitze das Ziel trifft (z = Astrichtung, x = Kippachse; positiv = nach unten)
func _winkel(e: Dictionary, ziel: Vector3) -> Vector3:
	var s: Vector3 = (e.a as Node3D).position
	var d := ziel - ORT - s
	var yaw := atan2(d.x, d.z)
	var hor := Vector2(d.x, d.z).length()
	var D := clampf(Vector2(hor, d.y).length(), 1.2, L1 + L2 - 0.05)
	var tief := atan2(-d.y, hor)
	var b1 := acos(clampf((L1 * L1 + D * D - L2 * L2) / (2.0 * L1 * D), -1.0, 1.0))
	var b2 := acos(clampf((L1 * L1 + L2 * L2 - D * D) / (2.0 * L1 * L2), -1.0, 1.0))
	return Vector3(yaw, tief - b1, PI - b2)

func _process(dt: float) -> void:
	t += dt
	var cam: Vector3 = g.active.global_position
	if absf(cam.y - ORT.y) > 60.0:
		return
	ruhe_t = maxf(0.0, ruhe_t - dt)
	var an: bool = g.state == "play" and not g.control_lock and not g.in_cine and not zahm and ruhe_t <= 0.0
	if an:
		_cd -= dt * wut
		if _cd <= 0.0:
			_cd = randf_range(0.55, 1.15)
			_schlag()
	for e in aeste:
		_ast(e, dt)

func _schlag() -> void:
	var opfer: Actor = null
	var best := REICH + 0.6
	for a: Actor in [g.filch, g.cat]:
		var d := Vector2(a.global_position.x - ORT.x, a.global_position.z - ORT.z).length()
		if absf(a.global_position.y - ORT.y) < 3.0 and d < best - (0.0 if a == g.filch else 1.2):
			best = d
			opfer = a
	var wolf: bool = beute != null and is_instance_valid(beute) and Vector2(beute.global_position.x - ORT.x, beute.global_position.z - ORT.z).length() < REICH + 0.4 and (opfer == null or randf() < 0.6)
	if opfer == null and not wolf:
		return
	if not _gesagt and opfer == g.filch:
		_gesagt = true
		g.ui.tip("Die [b]Peitschende Weide[/b]! Roter Kreis = da schlägt sie hin. Mrs. Norris ([b]Q[/b]) kann den [b]Knoten[/b] am Stamm drücken.", 7.0)
	# etwas vorhalten – aber nie genau
	var z := beute.global_position + Vector3(sin(beute.yaw), 0, cos(beute.yaw)) * float(beute.speed) * randf_range(0.0, 1.5) if wolf else opfer.global_position + Vector3(opfer.velocity.x, 0, opfer.velocity.z) * randf_range(0.25, 0.75) + Vector3(randf_range(-0.7, 0.7), 0, randf_range(-0.7, 0.7))
	var r := Vector2(z.x - ORT.x, z.z - ORT.z)
	r = r.normalized() * clampf(r.length(), 1.9, REICH - 0.3)
	z = Vector3(ORT.x + r.x, ORT.y, ORT.z + r.y)
	var yaw := atan2(r.x, r.y)
	var wahl = null
	var wd := 1.6
	for e in aeste:
		var q := absf(wrapf(float(e.win) - yaw, -PI, PI))
		if e.phase == "ruhe" and q < wd:
			wd = q
			wahl = e
	if wahl == null:
		return
	wahl.phase = "holt"
	wahl.t = 0.0
	wahl.ziel = z
	(wahl.ring as MeshInstance3D).global_position = z + Vector3(0, 0.06, 0)
	(wahl.ring as MeshInstance3D).visible = true
	g.audio.play("whoosh", -10.0, 0.5)

func _ast(e: Dictionary, dt: float) -> void:
	var a: Node3D = e.a
	var b: Node3D = e.b
	var still := ruhe_t > 0.0
	var wind := 0.0 if still else 1.0
	var zy: float = e.win + 0.12 * wind * sin(t * 0.7 + e.ph)
	var z1: float = (-0.62 + 0.10 * sin(t * 0.9 + e.ph * 1.3)) if not still else -0.35
	var z2: float = (0.55 + 0.16 * sin(t * 1.1 + e.ph)) if not still else 0.85
	var tempo := 2.2
	e.t += dt * (wut if e.phase != "ruhe" else 1.0)
	var ring: MeshInstance3D = e.ring
	match e.phase:
		"holt":
			if still:
				e.phase = "ruhe"
				ring.visible = false
			var w := _winkel(e, e.ziel)
			zy = w.x
			z1 = -1.25
			z2 = -0.35
			tempo = 5.0
			(ring.material_override as StandardMaterial3D).albedo_color.a = 0.85 * smoothstep(0.0, 0.5, e.t) * (0.75 + 0.25 * sin(t * 16.0))
			if e.t > 1.05:
				e.phase = "haut"
				e.t = 0.0
				g.audio.play("whoosh", 0.0, 0.7)
		"haut":
			var w := _winkel(e, e.ziel)
			zy = w.x
			z1 = w.y
			z2 = w.z
			tempo = 22.0
			if e.t > 0.17:
				e.phase = "liegt"
				e.t = 0.0
				ring.visible = false
				_treffer(e.ziel)
		"liegt":
			var w := _winkel(e, e.ziel)
			zy = w.x
			z1 = w.y
			z2 = w.z
			tempo = 22.0
			if e.t > 0.45:
				e.phase = "ruhe"
	var k := 1.0 - exp(-tempo * dt)
	e.yaw = float(e.yaw) + wrapf(zy - float(e.yaw), -PI, PI) * k
	e.p1 = lerpf(e.p1, z1, k)
	e.p2 = lerpf(e.p2, z2, k)
	a.rotation = Vector3(e.p1, e.yaw, 0)
	b.rotation = Vector3(e.p2, 0, 0)

func _treffer(p: Vector3) -> void:
	var weit: float = g.active.global_position.distance_to(p)
	g.audio.play("clank", -4.0 - weit * 0.5, 0.42)
	g.cam_shake = maxf(g.cam_shake, clampf(0.5 - weit * 0.04, 0.0, 0.45))
	_staub(p)
	if beute != null and is_instance_valid(beute) and Vector2(beute.global_position.x - p.x, beute.global_position.z - p.z).length() < 1.9:
		beute.haue(ORT)
	for a: Actor in [g.filch, g.cat]:
		var d := Vector2(a.global_position.x - p.x, a.global_position.z - p.z)
		if d.length() < 1.45 and absf(a.global_position.y - p.y) < 2.0:
			getroffen += 1
			if a == g.filch:
				g.hurt(13.0, "Die Peitschende Weide hat dich erwischt!")
			else:
				g.audio.play("meow", 0.0, 1.3)
			var weg := Vector3(a.global_position.x - ORT.x, 0, a.global_position.z - ORT.z).normalized() * 2.6
			var ziel := a.global_position + weg
			if Wege.gerade(g.get_world_3d().direct_space_state, a.global_position + Vector3.UP * 0.1, ziel + Vector3.UP * 0.1, 0.3):
				var tw := a.create_tween()
				tw.tween_property(a, "global_position", ziel, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _staub(p: Vector3) -> void:
	var s := GPUParticles3D.new()
	s.one_shot = true
	s.explosiveness = 0.95
	s.amount = 26
	s.lifetime = 1.3
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3.UP
	pm.spread = 75.0
	pm.initial_velocity_min = 1.0
	pm.initial_velocity_max = 3.2
	pm.gravity = Vector3(0, -2.5, 0)
	pm.damping_min = 1.5
	pm.damping_max = 2.5
	pm.scale_min = 0.5
	pm.scale_max = 1.4
	s.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.8, 0.8)
	var m := StandardMaterial3D.new()
	m.albedo_texture = Station.puff_tex()
	m.albedo_color = Color(0.34, 0.28, 0.2, 0.4)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	q.material = m
	s.draw_pass_1 = q
	add_child(s)
	s.global_position = p + Vector3(0, 0.2, 0)
	s.emitting = true
	g.get_tree().create_timer(2.0).timeout.connect(func(): if is_instance_valid(s): s.queue_free())
