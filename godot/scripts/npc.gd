# Nicht spielbare Figur: läuft Wegpunkte ab, schaut Filch an, kann Sprechblasen zeigen.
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
var t := 0.0
var bubble: Label3D
var bubble_until := 0.0
var talking_until := 0.0
var body: StaticBody3D
var head_h := 1.95

func setup(scene_path: String, kind := "student", h := 1.95) -> void:
	model = load(scene_path).instantiate()
	add_child(model)
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	rig = Rig.new(model, kind)
	head_h = h
	body = StaticBody3D.new()
	body.collision_layer = 1
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.28
	cap.height = 1.6
	cs.shape = cap
	cs.position.y = 0.8
	body.add_child(cs)
	add_child(body)
	bubble = Label3D.new()
	bubble.font = load("res://fonts/Caladea-Bold.ttf")
	bubble.font_size = 40
	bubble.pixel_size = 0.0045
	bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bubble.no_depth_test = true
	bubble.outline_size = 10
	bubble.outline_modulate = Color(0.1, 0.07, 0.05)
	bubble.modulate = Color(1, 0.97, 0.88)
	bubble.width = 600
	bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble.position.y = head_h + 0.35
	bubble.visible = false
	add_child(bubble)

func face(y: float) -> void:
	yaw = y
	base_yaw = y
	model.rotation.y = y

func go(points: Array, spd := 1.4) -> void:
	path = points.duplicate()
	move_speed = spd

func arrived() -> bool:
	return path.is_empty()

func say_bubble(text: String, sec := 3.0) -> void:
	bubble.text = text
	bubble.visible = true
	bubble_until = t + sec
	talking_until = t + sec

func _process(dt: float) -> void:
	t += dt
	speed = 0.0
	if not path.is_empty():
		var tgt: Vector3 = path[0]
		var d := Vector3(tgt.x - position.x, 0, tgt.z - position.z)
		if d.length() < 0.15:
			path.pop_front()
		else:
			var step := minf(d.length(), move_speed * dt)
			position += d.normalized() * step
			speed = move_speed
			yaw = lerp_angle(yaw, atan2(d.x, d.z), minf(1.0, dt * 8.0))
			base_yaw = yaw
	var hy := 0.0
	if look_target and is_instance_valid(look_target):
		var lp := look_target.global_position - global_position
		var dist := Vector2(lp.x, lp.z).length()
		if dist < 5.0:
			var want := atan2(lp.x, lp.z)
			if speed == 0.0 and dist < 3.0:
				yaw = lerp_angle(yaw, want, minf(1.0, dt * 2.5))
			hy = clampf(wrapf(want - yaw, -PI, PI), -1.1, 1.1)
		elif speed == 0.0:
			yaw = lerp_angle(yaw, base_yaw, minf(1.0, dt * 1.5))
	model.rotation.y = yaw
	rig.head_yaw = lerpf(rig.head_yaw, hy, minf(1.0, dt * 4.0))
	rig.talk = t < talking_until
	rig.animate(speed, dt, t)
	if bubble.visible and t > bubble_until:
		bubble.visible = false
