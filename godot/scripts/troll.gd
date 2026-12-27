# Bergtroll aus Grundformen: watschelt eine Route ab, schnüffelt, schleift die Keule.
# Sichtkegel wie bei den Zwillingen (an Wänden abgeschnitten), Entdeckungsmesser -> Signal "spotted".
class_name Troll
extends Node3D

signal spotted

const HALF := 0.55
const SEG := 40
var g
var castle: Castle
var body: Node3D
var head: Node3D
var arm_l: Node3D
var arm_r: Node3D
var leg_l: Node3D
var leg_r: Node3D
var route: Array = []
var leg := 0
var speed := 1.25
var yaw := 0.0
var t := 0.0
var wait := 0.0
var moving := 0.0
var sniff := 0.0
var watching := false
var meter := 0.0
var look := 0.0
var cone: MeshInstance3D
var cone_mesh: ImmediateMesh
var cone_mat: StandardMaterial3D
var ko := false          # bewusstlos (am Ende)
var manual := false      # Skript steuert die Bewegung
var hd: Puppe            # HD-Körper; die alten Gelenke bleiben als unsichtbare Steuerung
var swinging := false    # Keulenschlag läuft (Arm wird nicht vom Watscheln überschrieben)

func setup(game) -> void:
	g = game
	castle = g.castle
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.46, 0.5, 0.42)
	skin.roughness = 0.95
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.32, 0.24, 0.16)
	dark.roughness = 0.95
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.4, 0.28, 0.17)
	wood.roughness = 0.9
	var eye := StandardMaterial3D.new()
	eye.albedo_color = Color(0.9, 0.85, 0.3)
	eye.emission_enabled = true
	eye.emission = Color(0.6, 0.5, 0.1)
	body = Node3D.new()
	add_child(body)
	_blob(body, Vector3(0, 2.15, 0), Vector3(1.05, 1.0, 0.8), skin)           # Bauch
	_blob(body, Vector3(0, 2.85, -0.05), Vector3(0.95, 0.65, 0.7), skin)       # Schultern
	_box(body, Vector3(0, 1.45, 0), Vector3(1.5, 0.45, 1.0), dark)              # Lendenschurz
	_blob(body, Vector3(0, 3.38, 0.2), Vector3(0.36, 0.3, 0.34), skin)          # kurzer, dicker Nacken
	head = Node3D.new()
	body.add_child(head)
	head.position = Vector3(0, 3.72, 0.38)
	_blob(head, Vector3(0, 0, 0), Vector3(0.36, 0.31, 0.35), skin)
	_blob(head, Vector3(0, -0.16, 0.12), Vector3(0.3, 0.14, 0.27), skin)      # Unterkiefer
	_blob(head, Vector3(0, -0.05, 0.27), Vector3(0.1, 0.1, 0.16), skin)        # Knollennase
	for sx in [-1.0, 1.0]:
		_blob(head, Vector3(sx * 0.12, 0.07, 0.25), Vector3(0.05, 0.05, 0.05), eye)
		_blob(head, Vector3(sx * 0.33, 0.05, 0.0), Vector3(0.06, 0.16, 0.1), skin)   # Ohren
	arm_l = _limb(body, Vector3(1.05, 3.0, 0), 1.9, 0.28, skin)
	arm_r = _limb(body, Vector3(-1.05, 3.0, 0), 1.9, 0.28, skin)
	leg_l = _limb(self, Vector3(0.48, 1.35, 0), 1.35, 0.33, skin)
	leg_r = _limb(self, Vector3(-0.48, 1.35, 0), 1.35, 0.33, skin)
	# Keule in der rechten Hand
	var club := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.22
	cm.bottom_radius = 0.08
	cm.height = 1.8
	club.mesh = cm
	club.material_override = wood
	arm_r.add_child(club)
	club.position = Vector3(0, -2.0, 0.55)
	club.rotation.x = 1.25
	if ResourceLoader.exists("res://assets/leute/troll.glb"):
		for mi in find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).visible = false
		hd = Puppe.new("troll")
		add_child(hd.model)
	# Körper zum Anrempeln (Filch läuft nicht durch den Troll hindurch)
	var sb := StaticBody3D.new()
	sb.collision_layer = 16
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.85
	cap.height = 3.4
	cs.shape = cap
	cs.position.y = 1.7
	sb.add_child(cs)
	add_child(sb)
	for n in find_children("*", "MeshInstance3D", true, false):
		(n as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	# Sichtkegel
	cone_mesh = ImmediateMesh.new()
	cone = MeshInstance3D.new()
	cone.mesh = cone_mesh
	cone_mat = StandardMaterial3D.new()
	cone_mat.albedo_color = Color(1.0, 0.5, 0.25, 0.18)
	cone_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cone_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cone_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	cone_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	cone.material_override = cone_mat
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cone.visible = false
	g.lnode(cone)

func _blob(p: Node3D, c: Vector3, r: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.0
	sm.radial_segments = 16
	sm.rings = 8
	mi.mesh = sm
	mi.material_override = mat
	mi.scale = r
	mi.position = c
	p.add_child(mi)
	return mi

func _box(p: Node3D, c: Vector3, s: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = s
	mi.mesh = bm
	mi.material_override = mat
	mi.position = c
	p.add_child(mi)
	return mi

# Glied mit Gelenk oben (dreht um x), hängt nach unten
func _limb(p: Node3D, at: Vector3, length: float, r: float, mat: Material) -> Node3D:
	var j := Node3D.new()
	p.add_child(j)
	j.position = at
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = r
	cm.height = length
	mi.mesh = cm
	mi.material_override = mat
	mi.position = Vector3(0, -length / 2.0 + r * 0.5, 0)
	j.add_child(mi)
	var fist := _blob(j, Vector3(0, -length + r * 0.6, 0.05), Vector3(r * 1.35, r * 1.2, r * 1.35), mat)
	fist.name = "Faust"
	return j

var duck := 0.0                  # 0 aufrecht … 1 zieht unter dem Mauerloch den Kopf ein
func _hd_pose() -> void:
	if hd == null:
		return
	var l := leg_l.rotation.x
	var r := leg_r.rotation.x
	hd.model.position.y = body.position.y - 0.30 * duck
	l -= 0.55 * duck                 # tief in die Knie, Rücken krumm, Kopf eingezogen
	r -= 0.55 * duck
	var al := arm_l.rotation.x
	var ar := arm_r.rotation.x
	hd.pose(body.rotation + Vector3(0.10 + 0.62 * duck, 0, 0), head.rotation - Vector3(0.45 * duck, 0, 0), [Vector3(al, 0, 0), Vector3(ar, 0, 0)], [Vector3(l, 0, 0), Vector3(r, 0, 0)],
		[-0.30 + minf(0.0, al) * 0.15, -0.35 + minf(0.0, ar) * 0.10], [0.12 + maxf(0.0, -l) * 0.7 + maxf(0.0, l) * 0.9, 0.12 + maxf(0.0, -r) * 0.7 + maxf(0.0, r) * 0.9])

func face(y: float) -> void:
	yaw = y
	rotation.y = y

func go_route(pts: Array) -> void:
	route = pts
	leg = 0

func knock_out() -> void:
	for c in find_children("*", "CollisionShape3D", true, false):
		c.disabled = true
	ko = true
	manual = true
	watching = false
	cone.visible = false
	# flach auf dem Rücken, Arme und Beine von sich gestreckt
	rotation = Vector3(-PI / 2.0, yaw, 0.0)
	position.y += KO_H
	_ko_kollision()

const KO_H := 0.47          # halbe Rückendicke
func _ko_kollision() -> void:
	var sb := StaticBody3D.new()
	sb.collision_layer = 1 | 16
	for k in [[Vector3(0, 2.35, 0.1), Vector3(1.7, 2.2, 1.15)], [Vector3(0, 3.75, 0.1), Vector3(0.7, 0.8, 0.8)], [Vector3(0, 0.65, 0.0), Vector3(1.2, 1.4, 0.8)]]:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = k[1]
		cs.shape = bs
		cs.position = k[0]
		sb.add_child(cs)
	add_child(sb)

func _ko_pose() -> void:
	if hd == null:
		return
	var atem := sin(t * 1.1) * 0.025
	hd.model.position.y = 0.0
	hd.model.scale = Vector3(1.0, 1.0, 1.0 + atem)      # Bauch hebt und senkt sich
	hd.pose(Vector3(-0.04, 0, 0.03), Vector3(-0.12, 0.35 + sin(t * 0.7) * 0.05, 0.1), [Vector3(-0.12, 0, 1.05), Vector3(-0.1, 0, -0.8)], [Vector3(0.02, 0, 0.26), Vector3(0.0, 0, -0.2)],
		[Vector3(0, 0.62, 0), Vector3(0, -0.76, 0)], [0.05, 0.1])      # Unterarme liegen schlaff am Boden

func _move_to(tgt: Vector3, dt: float) -> bool:
	var d := Vector3(tgt.x - global_position.x, 0, tgt.z - global_position.z)
	if d.length() < 0.2:
		return true
	var want := atan2(d.x, d.z)
	yaw = lerp_angle(yaw, want, minf(1.0, dt * 2.5))
	if absf(wrapf(want - yaw, -PI, PI)) < 0.6:
		global_position += d.normalized() * minf(d.length(), speed * dt)
		moving = 1.0
	return false

func walk_to(tgt: Vector3) -> void:
	manual = true
	while is_instance_valid(self) and not _move_to(tgt, minf(get_process_delta_time(), 0.05)):
		await get_tree().process_frame
	moving = 0.0

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	t += dt
	if ko:
		_ko_pose()                             # schnarcht
		return
	moving = maxf(0.0, moving - dt * 4.0)
	if not manual and not route.is_empty():
		if wait > 0.0:
			wait -= dt
			sniff = minf(1.0, sniff + dt * 2.0)
		elif _move_to(route[leg], dt):
			leg = (leg + 1) % route.size()
			wait = 2.2
		else:
			sniff = maxf(0.0, sniff - dt * 2.0)
	rotation.y = yaw
	# Watscheln
	var ph := t * 3.6
	var w := moving
	leg_l.rotation.x = sin(ph) * 0.45 * w
	leg_r.rotation.x = -sin(ph) * 0.45 * w
	arm_l.rotation.x = -sin(ph) * 0.3 * w + sin(t * 0.8) * 0.05
	if not swinging:
		arm_r.rotation.x = sin(ph) * 0.2 * w - 0.15
	body.rotation.z = sin(ph) * 0.07 * w
	body.position.y = absf(sin(ph)) * 0.08 * w
	look = sin(t * 0.9) * 0.6 * sniff
	head.rotation.y = look
	head.rotation.x = -0.25 * sniff + sin(t * 6.0) * 0.05 * sniff
	_hd_pose()
	if watching:
		_watch(dt)

# ---------------- Sehen ----------------
func _view() -> Dictionary:
	var rng := 9.0
	if g.filch.lantern_mode != 0:
		rng = 5.5
	if g.filch.sneaking:
		rng *= 0.7
	return { "yaw": yaw + look, "range": rng, "gx": global_position.x, "gz": global_position.z, "hy": global_position.y + 3.0, "base": global_position.y }

func _dist(v: Dictionary, a: float) -> float:
	var wa: float = a + v.yaw
	return castle.sight_dist(v.gx, v.gz, v.hy, sin(wa), cos(wa), v.range, v.base, true)

var gewarnt := false
func _watch(dt: float) -> void:
	var v := _view()
	castle.set_focus(v.gx, v.gz, v.range + 2.0)
	cone.visible = true
	cone.global_position = global_position + Vector3.UP * 0.06
	cone_mesh.clear_surfaces()
	cone_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var pa = null
	for i in SEG + 1:
		var a := -HALF + 2.0 * HALF * i / SEG
		var d := _dist(v, a)
		var p := Vector3(sin(a) * d, 0, cos(a) * d)
		if pa != null:
			cone_mesh.surface_add_vertex(Vector3.ZERO)
			cone_mesh.surface_add_vertex(pa)
			cone_mesh.surface_add_vertex(p)
		pa = p
	cone_mesh.surface_end()
	cone.rotation.y = v.yaw
	if g.ui.dialog_active or g.control_lock:
		return
	var f: Vector3 = g.filch.global_position
	var dx: float = f.x - v.gx
	var dz: float = f.z - v.gz
	var dist := Vector2(dx, dz).length()
	var diff := wrapf(atan2(dx, dz) - v.yaw, -PI, PI)
	var seen: bool = dist < v.range and absf(diff) < HALF and absf(f.y - global_position.y) < 3.0 and dist < _dist(v, diff) + 0.25
	var heard: bool = not g.filch.sneaking and g.filch.speed > 3.0 and dist < 6.0
	# wer im Versteck aufrecht steht, den hört er aus der Nähe schnaufen; geduckt hält Filch die Luft an
	var schnauft: bool = not seen and not heard and not g.filch.sneaking and dist < 5.5 and absf(f.y - global_position.y) < 3.0
	if schnauft:
		meter += dt * 0.55 * (1.3 - dist / 5.5) * g.sneak_mul()
		sniff = minf(1.0, sniff + dt * 3.0)
		if not gewarnt and meter > 0.3:
			gewarnt = true
			g.bubble(g.filch, "Er hört mich schnaufen … ducken!", 2.2, 2.25)
	elif seen or heard:
		meter += (dt * (1.1 if g.filch.sneaking else 1.8) * (1.4 - minf(1.0, dist / 9.0)) + (dt * 1.0 if heard else 0.0)) * g.sneak_mul()
	else:
		meter = maxf(0.0, meter - dt * 0.4)
	cone_mat.albedo_color = Color(1.0, 0.3, 0.2, 0.2 + meter * 0.25) if meter > 0.05 else Color(1.0, 0.5, 0.25, 0.18)
	g.ui.detect(g.screen_pos(global_position + Vector3.UP * 4.0) if meter > 0.02 else null, minf(1.0, meter))
	if meter >= 1.0:
		meter = 0.0
		g.ui.detect(null)
		spotted.emit()

# Zum Ziel drehen, ein paar schnelle Schritte darauf zu, Keule hoch – und runter
# Keulenschlag: Anlauf bis kurz vor das Ziel (höchstens `reach` Meter), ausholen, zuschlagen.
# on_hit wird im Moment des Aufpralls aufgerufen.
func swing(target: Vector3, reach := 3.0, on_hit := Callable()) -> void:
	var was_manual := manual
	manual = true
	swinging = true
	var d := target - global_position
	d.y = 0.0
	yaw = atan2(d.x, d.z)
	rotation.y = yaw
	var lunge := clampf(d.length() - 1.9, 0.0, reach)
	var dest := global_position + d.normalized() * lunge
	var dur := 0.45 + lunge * 0.09
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "global_position", dest, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(arm_r, "rotation:x", -2.7, dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(body, "rotation:x", -0.15, dur)
	await tw.finished
	await get_tree().create_timer(0.12).timeout
	var tw2 := create_tween().set_parallel(true)
	tw2.tween_property(arm_r, "rotation:x", -0.9, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw2.tween_property(body, "rotation:x", 0.25, 0.14)
	await tw2.finished
	g.audio.play("clank", 2.0, 0.35)
	g.cam_shake = 0.9
	if on_hit.is_valid():
		on_hit.call()
	await get_tree().create_timer(0.5).timeout
	var tw3 := create_tween().set_parallel(true)
	tw3.tween_property(arm_r, "rotation:x", -0.15, 0.5)
	tw3.tween_property(body, "rotation:x", 0.0, 0.5)
	await tw3.finished
	swinging = false
	manual = was_manual

func stop_watch() -> void:
	watching = false
	cone.visible = false
	meter = 0.0
	g.ui.detect(null)
