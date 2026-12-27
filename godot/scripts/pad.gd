# Gamepad: das ganze Spiel mit einem Controller (Belegung wie Xbox-Pads, andere Pads werden darauf umgerechnet).
# Die Aktionen selbst hängt Settings.apply_keys() zusätzlich zu den Tasten an. Hier: Kamera, Menüs, Anzeige, Rütteln.
# Ist „Gamepad steuert Mrs. Norris“ an, gehört das erste Pad der Katze (Koop) und hier passiert nichts.
class_name Pad
extends Node

# Aktion: [Anzeige, Knopf oder Achse, Richtung] (Richtung 0 = Knopf)
const PLAN := {
	"move_f": ["L-Stick", JOY_AXIS_LEFT_Y, -1], "move_b": ["L-Stick", JOY_AXIS_LEFT_Y, 1],
	"move_l": ["L-Stick", JOY_AXIS_LEFT_X, -1], "move_r": ["L-Stick", JOY_AXIS_LEFT_X, 1],
	"run": ["RT", JOY_AXIS_TRIGGER_RIGHT, 1], "zuhalten": ["LT", JOY_AXIS_TRIGGER_LEFT, 1],
	"jump": ["A", JOY_BUTTON_A, 0], "sneak": ["B", JOY_BUTTON_B, 0], "interact": ["X", JOY_BUTTON_X, 0], "switch": ["Y", JOY_BUTTON_Y, 0],
	"lantern": ["LB", JOY_BUTTON_LEFT_SHOULDER, 0], "spit": ["RB", JOY_BUTTON_RIGHT_SHOULDER, 0],
	"map": ["Ansicht", JOY_BUTTON_BACK, 0], "pause": ["Menü", JOY_BUTTON_START, 0],
	"journal": ["Kreuz ↓", JOY_BUTTON_DPAD_DOWN, 0], "cloak": ["Kreuz ←", JOY_BUTTON_DPAD_LEFT, 0], "skip": ["Kreuz →", JOY_BUTTON_DPAD_RIGHT, 0],
}
const WEITEN := [2.6, 4.2, 6.5]      # Kreuz ↑ schaltet den Kamera-Abstand durch
const TOT := 0.16

static var an := false               # zuletzt benutzt: Gamepad (true) oder Tastatur/Maus

var g
var fokus: Control                   # zuletzt gewählter Knopf im obersten Menü
var wurzel: Control
var blick := Vector2.ZERO
var weite := 1
var roll := 0.0

func setup(game) -> void:
	g = game
	name = "Pad"
	process_mode = Node.PROCESS_MODE_ALWAYS
	# A drückt den gewählten Knopf (fehlt in den Vorgaben von Godot 4.4)
	if not InputMap.action_get_events("ui_accept").any(func(e): return e is InputEventJoypadButton):
		InputMap.action_add_event("ui_accept", ereignis("jump"))

# Pad-Ereignisse zu einer Aktion (für Settings.apply_keys)
static func ereignis(aktion: String) -> InputEvent:
	if not PLAN.has(aktion):
		return null
	var p: Array = PLAN[aktion]
	if p[2] == 0:
		var b := InputEventJoypadButton.new()
		b.button_index = p[1]
		b.device = -1
		return b
	var a := InputEventJoypadMotion.new()
	a.axis = p[1]
	a.axis_value = p[2]
	a.device = -1
	return a

# Antworten 1/2/3 in Minispielen: Zifferntasten, am Pad Steuerkreuz links/oben/rechts. Solange danach gefragt wird, gehört das Kreuz dem Minispiel.
const KREUZ := [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT]
static var _zif := -1000

static func ziffer(i: int) -> bool:
	_zif = Time.get_ticks_msec()
	if Input.is_physical_key_pressed(KEY_1 + i) or Input.is_physical_key_pressed(KEY_KP_1 + i):
		return true
	return an and i < 3 and [0, 1, 2, 3].any(func(d): return Input.is_joy_button_pressed(d, KREUZ[i]))

static func ziffer_name(i: int) -> String:
	return "Kreuz %s" % ["←", "↑", "→"][i] if an and i < 3 else str(i + 1)

static func label(aktion: String) -> String:
	return PLAN[aktion][0] if PLAN.has(aktion) else "?"

func pads() -> Array:
	var p: Array = Input.get_connected_joypads()
	return [0] if p.is_empty() and g.dev_mode != "" else p      # Test ohne echtes Pad

func _frei() -> bool:                # gehört das Pad Filch?
	return not bool(g.settings.v.get("koop", false))

func _setze(v: bool) -> void:
	if an == v:
		return
	an = v
	g.ui.geraet_gewechselt()
	if not v:
		var f := get_viewport().gui_get_focus_owner()
		if f and g.ui.choice_panel == null:
			f.release_focus()

func _input(e: InputEvent) -> void:
	if g == null or not _frei():
		return
	if (e is InputEventJoypadButton and e.pressed) or (e is InputEventJoypadMotion and absf(e.axis_value) > 0.5):
		_setze(true)
	elif (e is InputEventKey and e.pressed) or (e is InputEventMouseButton and e.pressed) or (e is InputEventMouseMotion and e.relative.length() > 6.0):
		_setze(false)
	if not (e is InputEventJoypadButton) or not e.pressed:
		return
	if e.button_index in KREUZ and Time.get_ticks_msec() - _zif < 200:
		get_viewport().set_input_as_handled()
	elif e.button_index == JOY_BUTTON_B and _zurueck():
		get_viewport().set_input_as_handled()
	elif e.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER] and g.journal.is_open:
		g.journal.blaettern(-1 if e.button_index == JOY_BUTTON_LEFT_SHOULDER else 1)
		get_viewport().set_input_as_handled()
	elif e.button_index == JOY_BUTTON_DPAD_UP and _blick_frei():
		weite = (weite + 1) % WEITEN.size()
		g.create_tween().tween_property(g, "cam_dist", WEITEN[weite], 0.25)

# B: oberstes Fenster schließen
func _zurueck() -> bool:
	var ui = g.ui
	if ui.choice_panel != null:
		if not ui.choice_panel.get_meta("pflicht", false):
			ui.choice_made.emit(-1)
		return true
	if ui.settings_screen and ui.settings_screen.visible:
		ui.menu.emit("settings_back")
		return true
	if ui.level_screen.visible:
		ui.menu.emit("levels_back")
		return true
	if ui.ctrl_screen.visible:
		ui.menu.emit("back")
		return true
	if g.journal.is_open:
		g.journal.close()
		return true
	if g.map_view.is_open and not g.map_view.scripted:
		g.map_view.close()
		return true
	if g.state == "pause" and ui.pause_menu.visible:
		g.resume()
		return true
	return false

func _blick_frei() -> bool:
	return g.state == "play" and not g.in_cine and not g.map_view.is_open and not g.journal.is_open and g.ui.choice_panel == null and not get_tree().paused

func _achse(a: JoyAxis) -> float:
	var w := 0.0
	for d in pads():
		var x := Input.get_joy_axis(d, a)
		if absf(x) > absf(w):
			w = x
	return w

func stick_rechts() -> Vector2:
	var v := Vector2(_achse(JOY_AXIS_RIGHT_X), _achse(JOY_AXIS_RIGHT_Y))
	var l := v.length()
	if l < TOT:
		return Vector2.ZERO
	return v / l * pow(clampf((l - TOT) / (0.95 - TOT), 0.0, 1.0), 1.6)      # feinfühlig in der Mitte, schnell am Rand

func _process(dt: float) -> void:
	if g == null or not an or not _frei():
		return
	var r := stick_rechts()
	if _blick_frei():
		blick = blick.lerp(r, 1.0 - exp(-18.0 * dt))
		var s: float = g.settings.v.mouse_sens
		g.cam_yaw -= blick.x * 2.9 * s * dt
		g.cam_pitch = clampf(g.cam_pitch - blick.y * 1.9 * s * dt * (-1.0 if g.settings.v.invert_y else 1.0), -1.2, 0.45)
	else:
		blick = Vector2.ZERO
		_rollen(r.y, dt)
	_fokus()

func _oben() -> Control:
	var ui = g.ui
	if not ui.visible:
		return null
	for c in [ui.choice_panel, ui.settings_screen, ui.level_screen, ui.ctrl_screen, g.journal if g.journal.is_open else null, ui.pause_menu, ui.title_menu]:
		if c != null and is_instance_valid(c) and c.is_visible_in_tree():
			return c
	return null

# Es ist immer genau ein Knopf im obersten Menü gewählt
func _fokus() -> void:
	var w := _oben()
	var jetzt := get_viewport().gui_get_focus_owner()
	if w == null:
		if jetzt:
			jetzt.release_focus()
		wurzel = null
		return
	if g.ui.rebinding != "":
		return
	if w != wurzel:
		wurzel = w
		fokus = null
	if jetzt and w.is_ancestor_of(jetzt) and jetzt.is_visible_in_tree() and not (jetzt is ScrollContainer):
		fokus = jetzt
		return
	if fokus and is_instance_valid(fokus) and fokus.is_visible_in_tree() and w.is_ancestor_of(fokus):
		fokus.grab_focus()
		return
	for k in w.find_children("*", "Control", true, false):
		if (k is BaseButton and not k.disabled or k is Slider) and k.focus_mode == Control.FOCUS_ALL and k.is_visible_in_tree():
			k.grab_focus()
			return

func _rollen(y: float, dt: float) -> void:
	var w := _oben()
	if w == null or absf(y) < 0.05:
		return
	roll += y * 900.0 * dt
	var px := int(roll)
	roll -= px
	for s in w.find_children("*", "ScrollContainer", true, false):
		if s.is_visible_in_tree():
			s.scroll_vertical += px
			return

# kurzes Rütteln (Treffer, Knall)
func ruettel(stark: float, sek: float) -> void:
	if an and _frei():
		for d in pads():
			Input.start_joy_vibration(d, stark * 0.6, stark, sek)
