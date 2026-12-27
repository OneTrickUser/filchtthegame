# Nicht spielbare Figur: läuft Wegpunkte ab (auch Treppen), schaut Filch an, Sprechblasen, Leerlauf-Gesten.
class_name Npc
extends Node3D

var model: Node3D
var rig: Rig
var path: Array = []
var move_speed := 1.4
var speed := 0.0
var yaw := 0.0
var base_yaw := 0.0
var look_target: Node3D
var look_range := 5.0
var turn_body := true
var t := 0.0
var bubble: Label3D
var bubble_until := 0.0
var talking_until := 0.0
var body: StaticBody3D
var body_shape: CollisionShape3D
var head_h := 1.95
var scene_file := ""
var ground: Callable          # (x, z, y) -> Bodenhöhe
var manual := false           # Story-Skript steuert Animation/Drehung selbst
var auto_anim := true
var map_name := ""            # Name auf der Karte ("" = nicht eingezeichnet)
var map_important := false
var hop := false              # springt über Hindernisse/Wasser statt hindurchzugleiten
var water: Callable           # (Vector3) -> bool: steht hier Wasser?
var vy := 0.0
static var gold_level := 0.1  # Dumbledores Goldbesatz (wächst mit den Kapiteln)
var air := false
var geist := false            # darf durch Wände (Geister, Absperrung am Gleis)
var _etappe := false          # ist die aktuelle Etappe schon auf Hindernisse geprüft?
var _ziel := Vector3.INF
var _plan_bis := 0.0

func setup(scene_path: String, kind := "student", h := 1.95, fern := false) -> void:
	var hd := scene_path.ends_with("/filch.glb")
	var leute := not hd and Leute.has(scene_path)
	if leute:
		model = Leute.make(Leute.key(scene_path), fern)
		h = model.get_meta("info").h
	else:
		model = HD.filch() if hd else load(scene_path).instantiate()
	scene_file = scene_path
	add_child(model)
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if scene_path.ends_with("g_hagrid.glb"):
		# Hagrid darf nicht zaubern: kein Zauberstab (hängt als Anbauteil an der Hand)
		for ba: BoneAttachment3D in model.find_children("*", "BoneAttachment3D", true, false):
			for mi in ba.find_children("*", "MeshInstance3D", true, false):
				(mi as MeshInstance3D).visible = false
	if scene_path.ends_with("g_dumbledore.glb"):
		gild(model, gold_level)
	if kind == "student" and not leute:
		# hellgrauer Pullover blitzt beim Armschwingen unter den Ärmeln durch -> dunkler
		var torso := model.find_child("mesh_0", true, false) as MeshInstance3D
		if torso and torso.mesh and torso.mesh.surface_get_material(0) is StandardMaterial3D:
			var tm: StandardMaterial3D = (torso.mesh.surface_get_material(0) as StandardMaterial3D).duplicate()
			if tm.albedo_texture != null:
				tm.albedo_color = Color(0.5, 0.5, 0.52)
				torso.material_override = tm
	add_to_group("npc")
	rig = RigHD.new(model, kind) if hd else (RigLeute.new(model, kind) if leute else Rig.new(model, kind))
	head_h = h
	body = StaticBody3D.new()
	body.collision_layer = 16      # eigene Ebene: Figuren versperren sich gegenseitig nicht den Weg
	body_shape = CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.28
	cap.height = 1.6
	body_shape.shape = cap
	body_shape.position.y = 0.8
	body.add_child(body_shape)
	add_child(body)
	bubble = Label3D.new()
	bubble.font = load("res://fonts/Caladea-Bold.ttf")
	bubble.font_size = 40
	bubble.pixel_size = 0.0045
	bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bubble.no_depth_test = true
	bubble.outline_size = 16
	bubble.outline_modulate = Color(0.1, 0.07, 0.05)
	bubble.modulate = Color(1, 0.97, 0.88)
	bubble.width = 600
	bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble.position.y = head_h + 0.35
	bubble.visible = false
	add_child(bubble)
	bubble.add_to_group("sprechblase")

# Anbauteil fest am Kopf (Bart, Maske): versatz ab der Mitte zwischen den Augen, x links, y hoch, z nach vorn (Gesichtsseite)
func am_kopf(o: Node3D, versatz := Vector3.ZERO) -> void:
	_am_knochen(o, "head", ["eye.L", "eye.R"], versatz)

# Hausmeister anderer Schulen: eigener Mopp, wischt solange v gilt (auch im Gehen)
var mopp: Node3D
func wischt(v: bool) -> void:
	if v and mopp == null:
		mopp = HD.mop()
		model.add_child(mopp)
	rig.mopping = v

# Todessermaske mit Kapuze: Haare und Bart darunter werden unsichtbar, sonst stechen sie durch den Stoff
func maskieren() -> void:
	am_kopf(HdProps.make("Todesser_Maske", Vector3.ZERO, 0.0, { "scale": 1.06 }), Vector3(0, -0.03, 0.03))
	var weg := StandardMaterial3D.new()
	weg.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	weg.albedo_color = Color(0, 0, 0, 0)
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i)
			if m != null and m.resource_name in ["Haare", "Bart"]:
				mi.set_surface_override_material(i, weg)

func in_hand(o: Node3D, versatz := Vector3.ZERO) -> void:
	_am_knochen(o, "finger3-2.R", ["finger3-2.R"], versatz)

func _am_knochen(o: Node3D, knochen: String, mitte: Array, versatz: Vector3) -> void:
	var sks := model.find_children("*", "Skeleton3D", true, false)
	var sk: Skeleton3D = sks[0] if not sks.is_empty() else null
	if sk == null or sk.find_bone(knochen) < 0:
		o.position = Vector3(0, head_h * 0.92, 0.1) + versatz
		model.add_child(o)
		return
	var zu := Transform3D.IDENTITY          # Skelett -> Figur (Ruhehaltung, Blick nach +z)
	var k: Node = sk
	while k != self and k is Node3D:
		if k != model:
			zu = (k as Node3D).transform * zu
		else:
			zu = Transform3D(Basis.IDENTITY.scaled(model.scale), Vector3.ZERO) * zu
		k = k.get_parent()
	var c := Vector3.ZERO
	for b in mitte:
		c += zu * sk.get_bone_global_rest(sk.find_bone(b)).origin / mitte.size()
	var ba := BoneAttachment3D.new()
	ba.bone_name = knochen
	sk.add_child(ba)
	var soll := Transform3D(o.transform.basis, c + versatz)
	ba.add_child(o)
	o.transform = (zu * sk.get_bone_global_rest(sk.find_bone(knochen))).affine_inverse() * soll

func set_map(n: String, important := true) -> void:
	map_name = n
	map_important = important
	if not is_in_group("map_people"):
		add_to_group("map_people")

func set_solid(v: bool) -> void:
	body_shape.disabled = not v

func face(y: float) -> void:
	yaw = y
	base_yaw = y
	model.rotation.y = y

func face_point(p: Vector3) -> void:
	face(atan2(p.x - global_position.x, p.z - global_position.z))

func go(points: Array, spd := 1.4) -> void:
	move_speed = spd
	# Verfolger rufen das jedes Bild auf: laufenden Weg behalten, nur das Ende nachziehen
	if points.size() == 1 and not path.is_empty() and t < _plan_bis and _ziel.distance_to(points[0]) < 1.2:
		path[-1] = points[0]
		return
	path = points.duplicate()
	_etappe = false
	_plan_bis = t + 0.6
	_ziel = points[-1] if not points.is_empty() else Vector3.INF

# Etappe prüfen: ist die gerade Linie versperrt, werden Wegpunkte um das Hindernis herum eingefügt
func _pruefe_etappe() -> void:
	_etappe = true
	if geist or hop or not is_inside_tree():
		return
	var a := global_position
	var off := global_position - position
	var b: Vector3 = path[0] + off
	if ground.is_valid():
		b.y = a.y
	if Vector2(a.x - b.x, a.z - b.z).length() < 0.6:
		return
	var sp := get_world_3d().direct_space_state
	if sp == null or Wege.gerade(sp, a, b):
		return
	var w := Wege.weg(sp, a, b)
	if w.is_empty():
		return
	path.pop_front()
	w.reverse()
	for p: Vector3 in w:
		path.push_front(p - off)

func arrived() -> bool:
	return path.is_empty()

func say_bubble(text: String, sec := 3.0) -> void:
	bubble.text = text
	bubble.visible = true
	if Sfx.inst:
		Sfx.inst.speak_at(self, text)
	bubble_until = t + sec
	talking_until = t + sec

func _hop(g: float, dt: float) -> void:
	const GRAV := 14.0
	var wet: bool = water.is_valid() and water.call(position)
	if air:
		vy -= GRAV * dt
		position.y += vy * dt
		if position.y <= g and vy < 0.0:
			position.y = g
			air = false
	elif g > position.y + 0.15 or (wet and speed > 0.0 and g < 0.1) or (g < position.y - 0.15 and wet):
		vy = sqrt(2.0 * GRAV * (maxf(g - position.y, 0.0) + 0.45))
		air = true
	elif g < position.y - 0.15:
		vy = 0.0
		air = true
	else:
		position.y = g
	rig.air = air

func _process(dt: float) -> void:
	t += dt
	speed = 0.0
	if not path.is_empty() and not _etappe and move_speed > 0.0:
		_pruefe_etappe()
	if not path.is_empty():
		var tgt: Vector3 = path[0]
		var d := Vector3(tgt.x - position.x, 0, tgt.z - position.z)
		if d.length() < 0.18:
			path.pop_front()
			_etappe = false
		else:
			var step := minf(d.length(), move_speed * dt)
			position += d.normalized() * step
			speed = move_speed
			yaw = lerp_angle(yaw, atan2(d.x, d.z), minf(1.0, dt * 8.0))
			base_yaw = yaw
	if ground.is_valid():
		var g: float = ground.call(position.x, position.z, position.y)
		if hop:
			_hop(g, dt)
		else:
			position.y = lerpf(position.y, g, minf(1.0, dt * (10.0 if g < position.y else 18.0)))
	if not manual:
		var hy := 0.0
		if look_target and is_instance_valid(look_target):
			var lp := look_target.global_position - global_position
			var dist := Vector2(lp.x, lp.z).length()
			if dist < look_range:
				var want := atan2(lp.x, lp.z)
				if speed == 0.0 and dist < 3.0 and turn_body:
					yaw = lerp_angle(yaw, want, minf(1.0, dt * 2.5))
				hy = clampf(wrapf(want - yaw, -PI, PI), -1.1, 1.1)
			elif speed == 0.0:
				yaw = lerp_angle(yaw, base_yaw, minf(1.0, dt * 1.5))
		rig.head_yaw = lerpf(rig.head_yaw, hy, minf(1.0, dt * 4.0))
	model.rotation.y = yaw
	rig.talk = t < talking_until
	if model.has_meta("skel"):      # Zauberstab nur beim Zaubern in der Hand
		_stab(rig.idle_type == "wand")
	if auto_anim:
		rig.animate(speed, dt, t)
		if mopp:
			mopp.visible = rig.mopping
			if rig is RigLeute:
				mopp.transform = (rig as RigLeute).mop_xf
	if bubble.visible and t > bubble_until:
		bubble.visible = false

# Goldbesatz auf die Robe (nur die äußere, texturierte Lage: Robe + Ärmel)
static func gild(m: Node, lvl: float) -> void:
	if m.has_meta("skel"):
		Leute.gild(m, lvl)
		return
	var sh: Shader = load("res://shaders/gold_trim.gdshader")
	var k := 0
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		if not (mi.name in ["mesh_27", "mesh_28", "mesh_29"]):
			continue
		var base: Material = mi.mesh.surface_get_material(0)
		if base == null:
			continue
		var gm := ShaderMaterial.new()
		gm.shader = sh
		gm.set_shader_parameter("level", lvl)
		gm.set_shader_parameter("hem_y", mi.mesh.get_aabb().position.y + 0.005)
		gm.set_shader_parameter("star_seed", float(k) * 3.7)
		var mat: Material = base.duplicate()
		mat.next_pass = gm
		mi.set_surface_override_material(0, mat)
		k += 1

var _stab_an := false
func _stab(v: bool) -> void:
	if v != _stab_an and not scene_file.ends_with("g_hagrid.glb"):
		_stab_an = v
		Leute.wand(model, v)
