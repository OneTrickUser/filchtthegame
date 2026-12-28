# Geheimgänge: erst finden (untersuchen; Mrs. Norris wittert sie und lässt sie glitzern), danach als Schnellreise nutzbar.
# Gefundene Gänge gehören zum Spielstand – ein neues Spiel muss sie wieder entdecken.
class_name Tunnels
extends Node3D

const Y0 := Annex.Y0
# id, Name, Art, Objekt-Position, Blickrichtung des Objekts (lokal +z zeigt vom Objekt weg), Standpunkt, im Annex?
const DEFS := [
	{ "id": "korridor", "name": "Wandteppich im Korridor", "kind": "tapestry", "obj": Vector3(3.74, 0.0, -38.0), "yaw": -PI / 2, "stand": Vector3(3.0, 0.0, -38.0), "annex": false },
	{ "id": "hof", "name": "Statue im Schlosshof", "kind": "statue", "obj": Vector3(12.3, 0.0, -19.2), "yaw": 0.0, "stand": Vector3(12.3, 0.0, -17.8), "annex": false, "wand": 0.58 },
	{ "id": "buero", "name": "Falltür im Büro", "kind": "trapdoor", "obj": Vector3(2.75, Y0, -63.2), "yaw": 0.0, "stand": Vector3(2.75, Y0, -61.9), "annex": true },
	{ "id": "kerker", "name": "Lockerer Stein im Kerker", "kind": "stone", "obj": Vector3(-19.5, Y0, 23.98), "yaw": PI, "stand": Vector3(-19.5, Y0, 22.9), "annex": true },
	{ "id": "treppen", "name": "Ritterstatue im 3. Stock", "kind": "statue", "obj": Vector3(37.3, Y0 + 15.0, 21.8), "yaw": -PI / 2, "stand": Vector3(36.0, Y0 + 15.0, 21.8), "annex": true, "wand": 0.66 },
]

const HOLE_SHADER := preload("res://shaders/secret_hole.gdshader")
var g
var items := {}          # id -> { def, node, mover, hole, sparks, it }
var hinted := {}
var t := 0.0

func setup(game, have_annex: bool) -> void:
	g = game
	name = "Tunnels"
	for d in DEFS:
		if d.annex and not have_annex:
			continue
		_build(d)

# Öffnung als einzelne Fläche (UV 0..1 über die ganze Öffnung – für den Gang-Shader)
func _hole(p: Node3D, c: Vector3, size: Vector2, m: Material, flat := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	if flat:
		mi.rotation.x = -PI / 2
	m.set_shader_parameter("size", size)
	m.set_shader_parameter("bogen", 0.0 if flat else 1.0)
	m.set_shader_parameter("zacken", 0.0 if flat else 0.05)
	m.set_shader_parameter("tiefe", 3.4 if flat else 5.0)
	m.set_shader_parameter("leiter", 1.0 if flat else 0.0)
	m.set_shader_parameter("stein", HdMat.tex(HdMat.TEX_STEIN, "diff"))
	mi.material_override = m
	mi.position = c
	p.add_child(mi)
	return mi

func _build(d: Dictionary) -> void:
	var n := Node3D.new()
	add_child(n)
	n.global_position = d.obj
	n.rotation.y = d.yaw           # lokal +z zeigt zum Standpunkt
	var mover := Node3D.new()
	n.add_child(mover)
	var dark := ShaderMaterial.new()
	dark.shader = HOLE_SHADER
	var hole: MeshInstance3D
	match d.kind:
		"tapestry":
			hole = _hole(n, Vector3(0, 1.1, 0.012), Vector2(1.0, 2.0), dark)
			mover.position = Vector3(0, 2.55, 0.03)
			mover.add_child(HdProps.make("Wandteppich", Vector3.ZERO))
		"statue":
			hole = _hole(n, Vector3(0, 0.008, 0.3), Vector2(0.80, 0.64), dark, true)      # Schacht genau unter dem Sockel, etwas kleiner als er
			if d.id == "treppen":        # steinerne Ritterrüstung
				var sockel := HdProps.make("Statue_Sockel", Vector3.ZERO)
				mover.add_child(sockel)
				Annex.fest(sockel, 0.05)
				var kn: Node3D = load("res://assets/env/ruestung_lose.glb").instantiate()
				for mi in kn.find_children("*", "MeshInstance3D", true, false):
					(mi as MeshInstance3D).material_override = HdProps.material("Skulptur")
				kn.position = Vector3(0, 0.7, 0.3)
				kn.scale = Vector3.ONE * 0.86
				mover.add_child(kn)
			else:
				var hexe := HdProps.make("Statue_Hexe", Vector3.ZERO)
				mover.add_child(hexe)
				Annex.fest(hexe, 0.1)
		"stone":
			hole = _hole(n, Vector3(0, 0.5, 0.012), Vector2(0.8, 1.0), dark)
			mover.add_child(HdProps.make("Loser_Stein", Vector3.ZERO, 0.0, { "size": Vector3(0.92, 1.1, 0.16) }))
		"trapdoor":
			hole = _hole(n, Vector3(0, 0.008, 0), Vector2(0.9, 0.9), dark, true)
			mover.position = Vector3(0, 0.02, -0.45)
			mover.add_child(HdProps.make("Falltuer", Vector3.ZERO))
	# so hell wie der Raum davor (draußen Tageslicht, drinnen nur Fackeln)
	dark.set_shader_parameter("raum", { "hof": Color(1, 1, 1), "korridor": Color(0.72, 0.6, 0.52), "buero": Color(0.68, 0.56, 0.46), "kerker": Color(0.56, 0.47, 0.4), "treppen": Color(0.54, 0.45, 0.38) }[d.id])
	hole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hole.visible = false
	# Glitzern, wenn Mrs. Norris in der Nähe ist
	var sp := GPUParticles3D.new()
	sp.amount = 18
	sp.lifetime = 1.4
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(0.5, 0.8, 0.2)
	pm.gravity = Vector3(0, 0.15, 0)
	pm.scale_min = 0.4; pm.scale_max = 1.0
	sp.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.06, 0.06)
	var qm := StandardMaterial3D.new()
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	qm.albedo_color = Color(1.0, 0.85, 0.4)
	qm.albedo_texture = Station.puff_tex()
	qm.billboard_keep_scale = true
	q.material = qm
	sp.draw_pass_1 = q
	sp.position = Vector3(0, 0.9 if d.kind != "trapdoor" else 0.3, 0.3)
	sp.emitting = false
	n.add_child(sp)
	var e := { "def": d, "node": n, "mover": mover, "hole": hole, "sparks": sp, "it": null,
		"rest_pos": mover.position, "rest_rot": mover.rotation }
	items[d.id] = e
	if OS.has_environment("TUNNEL_OPEN"):      # Test: alle Gänge offen zeigen
		_open(e, false)
	if d.id in g.tunnels_found:
		_offer_use(e)     # bleibt verschlossen – geht nur beim Benutzen kurz auf
	else:
		_offer_search(e)

# Öffnen als kleine Mechanik: erst ruckt es, dann schiebt sich das Versteck zur Seite und gibt das Loch frei
func _stellung(e: Dictionary, k: float) -> void:
	var mv: Node3D = e.mover
	if not is_instance_valid(mv):
		return
	var a: Vector3 = e.rest_pos
	match e.def.kind:
		"tapestry":                 # wird wie ein Vorhang an der Stange zusammengeschoben
			mv.position = a + Vector3(-0.48 * k, 0, 0)
			mv.scale.x = lerpf(1.0, 0.24, k)
			mv.rotation.z = sin(k * PI) * 0.03
		"statue":
			var ruck := clampf(k * 6.0, 0.0, 1.0)
			mv.position = a + Vector3(1.25 * smoothstep(0.1, 1.0, k), 0, 0)
			mv.rotation.y = e.rest_rot.y + 0.10 * sin(ruck * PI) + 0.35 * k
			mv.rotation.z = 0.012 * sin(k * 60.0) * sin(k * PI)
		"stone":
			var vor := smoothstep(0.0, 0.3, k)
			mv.position = a + Vector3(0.98 * smoothstep(0.3, 1.0, k), 0, 0.13 * vor)
		"trapdoor":
			mv.rotation.x = e.rest_rot.x - 1.9 * smoothstep(0.0, 1.0, k)

func _open(e: Dictionary, animate: bool) -> void:
	if e.has("tw") and e.tw != null and e.tw.is_valid():
		e.tw.kill()
	e.hole.visible = true
	((e.hole as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("open_k", 1.0)
	if not animate:
		_stellung(e, 1.0)
		return
	var stein: bool = e.def.kind in ["statue", "stone"]
	if stein:
		g.audio.play("clank", -8.0, 0.32)
		_staub(e)
		g.cam_shake = 0.25
	else:
		g.audio.play("whoosh", -8.0, 0.8)
	e.tw = create_tween()
	e.tw.tween_method(func(k: float): _stellung(e, k), 0.0, 1.0, 1.5 if stein else 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

# wieder zu: der Gang ist danach von außen nicht mehr zu erkennen
func _close(e: Dictionary, delay := 0.0) -> void:
	var war = e.get("tw")
	var tw := create_tween()
	if war != null and war.is_valid() and delay > 0.0:
		pass                         # Öffnen läuft noch und darf ausschwingen
	if delay > 0.0:
		tw.tween_interval(delay)
	if e.def.kind in ["statue", "stone"]:
		tw.tween_callback(func(): g.audio.play("clank", -12.0, 0.3))
	tw.tween_method(func(k: float): _stellung(e, k), 1.0, 0.0, 1.2).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func(): e.hole.visible = false)
	e.tw = tw

func _staub(e: Dictionary) -> void:
	var s := GPUParticles3D.new()
	e.node.add_child(s)
	s.position = Vector3(0, 0.12, 0.1)
	s.amount = 26
	s.lifetime = 1.8
	s.explosiveness = 0.5
	s.one_shot = true
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(0.7, 0.05, 0.3)
	pm.direction = Vector3(0, 1, 0.6)
	pm.spread = 50.0
	pm.initial_velocity_min = 0.15
	pm.initial_velocity_max = 0.6
	pm.gravity = Vector3(0, -0.12, 0)
	pm.scale_min = 0.5
	pm.scale_max = 1.6
	s.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.4, 0.4)
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.albedo_color = Color(0.62, 0.56, 0.47, 0.28)
	m.albedo_texture = Station.puff_tex()
	m.proximity_fade_enabled = true
	m.proximity_fade_distance = 0.3
	q.material = m
	s.draw_pass_1 = q
	s.emitting = true
	get_tree().create_timer(3.0).timeout.connect(s.queue_free)

func _offer_search(e: Dictionary) -> void:
	var find := func():
		e.it = null
		g.add_tunnel(e.def.id)
		e.sparks.emitting = false
		g.audio.play("whoosh", -6.0, 0.6)
		_open(e, true)
		_close(e, 4.5)
		g.ui.toast("[b]Geheimgang entdeckt:[/b] %s!\nAb jetzt kannst du hier mit [b]E[/b] zu anderen gefundenen Geheimgängen reisen." % e.def.name, 4.5)
		g.add_ansehen(1)
		_offer_use(e)
	var lbl := "Untersuchen"
	e.it = g.add_interact({ "pos": e.def.stand, "r": 1.3, "who": "any", "label": lbl, "on_done": find, "extra": true })

func _offer_use(e: Dictionary) -> void:
	var use := func():
		e.it = null
		await _use(e)
		_offer_use(e)
	e.it = g.add_interact({ "pos": e.def.stand, "r": 1.4, "label": "Geheimgang benutzen", "on_done": use, "extra": true })

func _schacht(e: Dictionary) -> bool:
	return e.def.kind in ["statue", "trapdoor"]

# Mitte der Öffnung auf dem Boden (Schacht) bzw. Fuß der Wandöffnung
func _loch(e: Dictionary) -> Vector3:
	var n: Node3D = e.node
	return n.global_transform * Vector3(0, 0, 0.3 if e.def.kind == "statue" else 0.0)

func _hinein(e: Dictionary) -> void:
	var f = g.filch
	var l := _loch(e)
	f.sneaking = false
	if _schacht(e):
		f.gefuehrt([[Vector3(l.x, e.def.stand.y, l.z), 0.75], [Vector3(l.x, e.def.stand.y - 2.0, l.z), 1.5, true]])
	else:
		var v: Vector3 = l - e.def.stand
		f.gefuehrt([[e.def.stand + v * 1.75, 1.1]])

func _heraus(e: Dictionary) -> void:
	var f = g.filch
	var l := _loch(e)
	var st: Vector3 = e.def.stand
	if _schacht(e):
		g.place_actor(f, Vector3(l.x, st.y - 1.7, l.z), float(e.def.yaw))
		f.gefuehrt([[Vector3(l.x, st.y, l.z), 1.3, true], [st, 0.7]])
	else:
		g.place_actor(f, st + (l - st) * 1.75, float(e.def.yaw))
		f.gefuehrt([[st, 1.1]])

func _use(e: Dictionary) -> void:
	var opts: Array = []
	for id in items:
		if id != e.def.id and id in g.tunnels_found:
			opts.append(items[id])
	# erst geht das Versteck auf, dann kommt die Frage
	g.control_lock = true
	g.filch.input_dir = Vector3.ZERO
	g.filch.yaw = d_von_yaw(e)
	_open(e, true)
	await g.wait(1.1)
	if opts.is_empty():
		g.control_lock = false
		_close(e, 2.2)
		g.ui.toast("Der Gang führt in die Dunkelheit … aber zu keinem Ausgang, den du kennst. Finde weitere Geheimgänge!", 3.5)
		return
	var names: Array = []
	for o in opts:
		names.append(o.def.name)
	var pick: int = await g.choose("Geheimgang – wohin?", names)
	if pick < 0:
		g.control_lock = false
		_close(e, 0.2)
		return
	var dest: Dictionary = opts[pick]
	var d: Dictionary = dest.def
	g.control_lock = true
	_hinein(e)
	await g.wait(1.55 if _schacht(e) else 0.6)
	await g.ui.fade(1.0, 0.45)
	g.filch.gang = []
	_close(e)
	_open(dest, false)
	_heraus(dest)
	var face: float = d.yaw          # kommt aus der Öffnung heraus
	g.place_actor(g.cat, d.stand + Vector3(cos(face), 0, -sin(face)) * 0.8, face)
	g.camera_auf(d.stand, face)
	await g.get_tree().process_frame
	g.ui.fade(0.0, 0.4)
	while not g.filch.gang.is_empty():
		await g.get_tree().process_frame
	_close(dest, 0.4)
	g.control_lock = false
	g.ui.toast(d.name, 1.6)

func d_von_yaw(e: Dictionary) -> float:
	return float(e.def.yaw) + PI

func _process(dt: float) -> void:
	if g == null or g.state != "play":
		return
	t += dt
	if fmod(t, 0.25) > dt or g.in_cine or g.ui.dialog_active:
		return
	for id in items:
		var e: Dictionary = items[id]
		if id in g.tunnels_found:
			continue
		var p: Vector3 = e.def.stand
		var cat_near: bool = g.active == g.cat and g.cat.global_position.distance_to(p) < 7.0
		e.sparks.emitting = cat_near
		if cat_near and not hinted.has(id + "_cat"):
			hinted[id + "_cat"] = true
			g.bubble(g.cat, "Mrrr? *schnupper*", 1.8, 0.9)
		if not hinted.has(id) and g.filch.global_position.distance_to(p) < 3.2:
			hinted[id] = true
			g.ui.toast("Hier zieht es … irgendwo ist ein Spalt.", 2.2)
