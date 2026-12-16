# „Soft-Koop“: Spieler 1 spielt Filch (Tastatur/Maus), Spieler 2 steuert Mrs. Norris mit einem Gamepad.
# Einstellung „Koop (Gamepad steuert Mrs. Norris)“. Ohne Gamepad oder ohne Einstellung läuft die Katze wie immer hinterher.
#   Linker Stick laufen · A springen · X halten = Katzen-Aktion · RB rennen · LB schleichen · Y miauen
# Die Kamera bleibt bei Filch; läuft die Katze zu weit weg, kommt sie zurück.
class_name Koop
extends RefCounted

const LEASH := 32.0
const DEAD := 0.22

var g
var label: Label3D
var _a_was := false
var _y_was := false
var _it = null
var _meow_t := 0.0

func _init(game) -> void:
	g = game

var fake := {}          # nur für Tests: { "x": float, "y": float, "buttons": [JoyButton …] }

func _axis(dev: int, ax: int) -> float:
	if not fake.is_empty():
		return float(fake.get("x" if ax == JOY_AXIS_LEFT_X else "y", 0.0))
	return Input.get_joy_axis(dev, ax)

func _btn(dev: int, b: int) -> bool:
	if not fake.is_empty():
		return fake.get("buttons", []).has(b)
	return Input.is_joy_button_pressed(dev, b)

func pad() -> int:
	if not fake.is_empty():
		return 0
	var pads := Input.get_connected_joypads()
	return pads[0] if not pads.is_empty() else -1

func on() -> bool:
	return bool(g.settings.v.get("koop", false)) and pad() >= 0 and g.active == g.filch and g.state == "play"

func _label() -> Label3D:
	if label == null or not is_instance_valid(label):
		label = Label3D.new()
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.font_size = 40
		label.pixel_size = 0.004
		label.outline_size = 8
		label.modulate = Color(0.75, 0.92, 1.0)
		label.position = Vector3(0, 0.75, 0)
		g.cat.add_child(label)
	return label

func hide() -> void:
	if label and is_instance_valid(label):
		label.visible = false

func drive(dt: float, can_move: bool) -> void:
	var dev := pad()
	var c: Actor = g.cat
	var stick := Vector2(_axis(dev, JOY_AXIS_LEFT_X), _axis(dev, JOY_AXIS_LEFT_Y))
	if stick.length() < DEAD or not can_move:
		stick = Vector2.ZERO
	var fwd := Vector3(-sin(g.cam_yaw), 0, -cos(g.cam_yaw))
	var right := Vector3(cos(g.cam_yaw), 0, -sin(g.cam_yaw))
	c.input_dir = (fwd * -stick.y + right * stick.x).limit_length(1.0)
	c.want_run = can_move and _btn(dev, JOY_BUTTON_RIGHT_SHOULDER)
	c.sneaking = can_move and _btn(dev, JOY_BUTTON_LEFT_SHOULDER)
	var a := _btn(dev, JOY_BUTTON_A)
	if a and not _a_was and can_move and c.is_on_floor():
		c.jump()
	_a_was = a
	_meow_t -= dt
	var y := _btn(dev, JOY_BUTTON_Y)
	if y and not _y_was and _meow_t <= 0.0:
		_meow_t = 1.0
		g.audio.play("meow", -4.0, randf_range(0.9, 1.15))
		g.bubble(c, ["Miau!", "Mrrrau!", "Mau.", "*schnurr*"].pick_random(), 1.2, 0.7)
	_y_was = y
	# Katzen-Aktionen (who: cat / any) in der Nähe der Katze
	var it = _nearest() if can_move else null
	var lb := _label()
	if it == null:
		lb.visible = false
		_it = null
	else:
		if it != _it and _it != null:
			_it.progress = 0.0
		_it = it
		var txt: String = it.label.call() if it.label is Callable else it.label
		var x := _btn(dev, JOY_BUTTON_X)
		if it.hold > 0.0:
			if x:
				it.progress = minf(it.hold, it.progress + dt)
				if it.progress >= it.hold:
					g.remove_interact(it)
					_it = null
					lb.visible = false
					it.on_done.call()
					return
			lb.text = "[X] %s  %d%%" % [txt, int(it.progress / it.hold * 100.0)]
		else:
			lb.text = "[X] %s" % txt
			if x and not it.get("_kx", false):
				g.remove_interact(it)
				_it = null
				lb.visible = false
				it.on_done.call()
				return
		lb.visible = true
	# Leine
	var d: float = c.global_position.distance_to(g.filch.global_position)
	if d > LEASH or absf(c.global_position.y - g.filch.global_position.y) > 12.0:
		g.place_actor(c, g.filch.global_position - g.filch.forward() * 0.8 + Vector3.UP * 0.1)
		g.ui.toast("Mrs. Norris kommt zurück zu Filch.", 1.4)

func _nearest():
	var best = null
	var bd := 1e9
	var cp: Vector3 = g.cat.global_position
	for it in g.interactables:
		if it.who == "filch":
			continue
		if it.cond.is_valid() and not it.cond.call():
			continue
		var p: Vector3 = g.it_pos(it)
		var d := Vector2(p.x - cp.x, p.z - cp.z).length()
		if d < it.r and absf(p.y - cp.y) < 2.0 and d < bd:
			bd = d
			best = it
	return best
