# Geheimgänge: erst finden (untersuchen; Mrs. Norris wittert sie und lässt sie glitzern), danach als Schnellreise nutzbar.
# Einmal gefunden bleibt ein Gang für immer bekannt (in der Fortschrittsdatei gespeichert).
class_name Tunnels
extends Node3D

const Y0 := Annex.Y0
# id, Name, Art, Objekt-Position, Blickrichtung des Objekts (lokal +z zeigt vom Objekt weg), Standpunkt, im Annex?
const DEFS := [
	{ "id": "korridor", "name": "Wandteppich im Korridor", "kind": "tapestry", "obj": Vector3(3.74, 0.0, -38.0), "yaw": -PI / 2, "stand": Vector3(3.0, 0.0, -38.0), "annex": false },
	{ "id": "hof", "name": "Statue im Schlosshof", "kind": "statue", "obj": Vector3(19.3, 0.0, -12.0), "yaw": -PI / 2, "stand": Vector3(17.9, 0.0, -12.0), "annex": false },
	{ "id": "buero", "name": "Falltür im Büro", "kind": "trapdoor", "obj": Vector3(2.6, Y0, -65.6), "yaw": 0.0, "stand": Vector3(2.6, Y0, -64.4), "annex": true },
	{ "id": "kerker", "name": "Lockerer Stein im Kerker", "kind": "stone", "obj": Vector3(-19.5, Y0, 23.98), "yaw": PI, "stand": Vector3(-19.5, Y0, 22.9), "annex": true },
	{ "id": "treppen", "name": "Ritterstatue im 3. Stock", "kind": "statue", "obj": Vector3(37.3, Y0 + 15.0, 21.8), "yaw": -PI / 2, "stand": Vector3(36.0, Y0 + 15.0, 21.8), "annex": true },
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

func _mat(c: Color, rough := 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m

func _box(p: Node3D, c: Vector3, s: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = s
	mi.mesh = bm
	mi.material_override = m
	mi.position = c
	p.add_child(mi)
	return mi

# Öffnung als einzelne Fläche (UV 0..1 über die ganze Öffnung – für den Gang-Shader)
func _hole(p: Node3D, c: Vector3, size: Vector2, m: Material, flat := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	if flat:
		var pm := PlaneMesh.new()
		pm.size = size
		mi.mesh = pm
	else:
		var q := QuadMesh.new()
		q.size = size
		mi.mesh = q
	mi.material_override = m
	mi.position = c
	p.add_child(mi)
	return mi

func _build(d: Dictionary) -> void:
	var n := Node3D.new()
	add_child(n)
	n.global_position = d.obj
	n.rotation.y = d.yaw + PI      # lokal +z zeigt zum Standpunkt
	var mover := Node3D.new()
	n.add_child(mover)
	var dark := ShaderMaterial.new()
	dark.shader = HOLE_SHADER
	var hole: MeshInstance3D
	match d.kind:
		"tapestry":
			hole = _hole(n, Vector3(0, 1.1, 0.012), Vector2(1.0, 2.0), dark)
			mover.position = Vector3(0, 2.55, 0.03)
			var cloth := _mat(Color(0.42, 0.1, 0.12), 0.95)
			_box(mover, Vector3(0, -1.15, 0), Vector3(1.4, 2.3, 0.03), cloth)
			_box(mover, Vector3(0, -1.15, 0.02), Vector3(1.1, 1.9, 0.01), _mat(Color(0.75, 0.6, 0.2), 0.6))
			_box(mover, Vector3(0, -1.15, 0.03), Vector3(0.9, 1.7, 0.01), cloth)
			_box(mover, Vector3(0, 0.02, 0), Vector3(1.6, 0.06, 0.06), _mat(Color(0.3, 0.2, 0.1)))
		"statue":
			hole = _hole(n, Vector3(0, 1.05, -0.04), Vector2(0.9, 1.9), dark)
			var stone := _mat(Color(0.55, 0.54, 0.5), 0.9)
			_box(mover, Vector3(0, 0.35, 0.3), Vector3(0.9, 0.7, 0.7), stone)
			var body := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.18; cm.bottom_radius = 0.34; cm.height = 1.2
			body.mesh = cm
			body.material_override = stone
			body.position = Vector3(0, 1.3, 0.3)
			mover.add_child(body)
			var head := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.17; sm.height = 0.34
			head.mesh = sm
			head.material_override = stone
			head.position = Vector3(0, 2.05, 0.32)
			mover.add_child(head)
			var hat := MeshInstance3D.new()
			var hm := CylinderMesh.new()
			hm.top_radius = 0.0; hm.bottom_radius = 0.2; hm.height = 0.4
			hat.mesh = hm
			hat.material_override = stone
			hat.position = Vector3(0.03, 2.35, 0.3)
			hat.rotation.z = -0.25
			mover.add_child(hat)
		"stone":
			hole = _hole(n, Vector3(0, 0.55, 0.012), Vector2(0.7, 0.9), dark)
			_box(mover, Vector3(0, 0.55, 0.04), Vector3(0.72, 0.42, 0.1), _mat(Color(0.33, 0.3, 0.28), 0.95))
			_box(mover, Vector3(0, 0.55, 0.095), Vector3(0.05, 0.05, 0.02), _mat(Color(0.2, 0.18, 0.15)))   # kleines Zeichen
		"trapdoor":
			hole = _hole(n, Vector3(0, 0.008, 0), Vector2(0.9, 0.9), dark, true)
			mover.position = Vector3(0, 0.02, -0.45)
			_box(mover, Vector3(0, 0, 0.45), Vector3(0.95, 0.04, 0.95), _mat(Color(0.35, 0.25, 0.15), 0.9))
			_box(mover, Vector3(0, 0.03, 0.75), Vector3(0.16, 0.03, 0.04), _mat(Color(0.2, 0.2, 0.22), 0.4))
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

func _open(e: Dictionary, animate: bool) -> void:
	var mv: Node3D = e.mover
	var to_pos := mv.position
	var to_rot := mv.rotation
	match e.def.kind:
		"tapestry":
			to_rot = Vector3(-1.1, 0, 0)
		"statue":
			to_pos = Vector3(0.95, 0, 0)
		"stone":
			to_pos = Vector3(0, 0, -0.25)
		"trapdoor":
			to_rot = Vector3(-1.9, 0, 0)
	e.hole.visible = true
	var hm: ShaderMaterial = (e.hole as MeshInstance3D).material_override
	if animate:
		var fade := mv.create_tween()
		fade.tween_method(func(k: float): hm.set_shader_parameter("open_k", k), 0.0, 1.0, 0.6)
		var tw := mv.create_tween().set_parallel(true)
		tw.tween_property(mv, "position", to_pos, 0.9).set_trans(Tween.TRANS_SINE)
		tw.tween_property(mv, "rotation", to_rot, 0.9).set_trans(Tween.TRANS_SINE)
	else:
		hm.set_shader_parameter("open_k", 1.0)
		mv.position = to_pos
		mv.rotation = to_rot

# wieder zu: der Gang ist danach von außen nicht mehr zu erkennen
func _close(e: Dictionary, delay := 0.0) -> void:
	var mv: Node3D = e.mover
	var tw := mv.create_tween()
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.set_parallel(true)
	tw.tween_property(mv, "position", e.rest_pos, 0.9).set_trans(Tween.TRANS_SINE)
	tw.tween_property(mv, "rotation", e.rest_rot, 0.9).set_trans(Tween.TRANS_SINE)
	var hm: ShaderMaterial = (e.hole as MeshInstance3D).material_override
	tw.chain().tween_method(func(k: float): hm.set_shader_parameter("open_k", k), 1.0, 0.0, 0.4)
	tw.chain().tween_callback(func(): e.hole.visible = false)

func _offer_search(e: Dictionary) -> void:
	var find := func():
		e.it = null
		g.add_tunnel(e.def.id)
		e.sparks.emitting = false
		g.audio.play("whoosh", -6.0, 0.6)
		_open(e, true)
		_close(e, 3.0)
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

func _use(e: Dictionary) -> void:
	var opts: Array = []
	for id in items:
		if id != e.def.id and id in g.tunnels_found:
			opts.append(items[id])
	if opts.is_empty():
		g.ui.toast("Der Gang führt in die Dunkelheit … aber zu keinem Ausgang, den du kennst. Finde weitere Geheimgänge!", 3.5)
		return
	var names: Array = []
	for o in opts:
		names.append(o.def.name)
	var pick: int = await g.choose("Geheimgang – wohin?", names)
	if pick < 0:
		return
	var d: Dictionary = opts[pick].def
	g.control_lock = true
	g.audio.play("whoosh", -8.0, 0.5)
	_open(e, true)
	await g.wait(0.6)
	await g.ui.fade(1.0, 0.35)
	_close(e)
	var dest: Dictionary = opts[pick]
	_open(dest, false)
	_close(dest, 1.0)
	var face: float = d.yaw + PI
	g.place_actor(g.filch, d.stand, face)
	g.place_actor(g.cat, d.stand + Vector3(cos(face), 0, -sin(face)) * 0.8, face)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	await g.get_tree().process_frame
	g.ui.fade(0.0, 0.4)
	g.control_lock = false
	g.ui.toast(d.name, 1.6)

func _process(dt: float) -> void:
	if g == null or g.state != "play":
		return
	t += dt
	if fmod(t, 0.25) > dt:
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
