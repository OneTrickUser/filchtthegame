# Einstellungen: Grafik, Lautstärke, Maus/Kamera, Anzeige. Gespeichert in user://einstellungen.cfg.
class_name Settings
extends RefCounted

const PATH := "user://einstellungen.cfg"
const QUALITY_NAMES := ["Niedrig", "Mittel", "Hoch"]
const SCHWER_NAMES := ["Gemütlich", "Normal", "Streng"]
# Tastenbelegung: Aktion -> [Anzeigename, Standardtaste, feste Zusatztasten]
const BINDS := [
	["move_f", "Vorwärts", KEY_W, [KEY_UP]], ["move_b", "Rückwärts", KEY_S, [KEY_DOWN]],
	["move_l", "Links", KEY_A, [KEY_LEFT]], ["move_r", "Rechts", KEY_D, [KEY_RIGHT]],
	["run", "Rennen", KEY_SHIFT, []], ["sneak", "Schleichen an/aus", KEY_CTRL, []], ["jump", "Springen", KEY_SPACE, []],
	["interact", "Benutzen", KEY_E, []], ["switch", "Filch ↔ Mrs. Norris", KEY_Q, []], ["map", "Karte", KEY_M, []],
	["lantern", "Laterne", KEY_L, []], ["journal", "Notizbuch", KEY_J, []], ["inventar", "Inventar", KEY_I, []], ["skip", "Aufgabe überspringen", KEY_N, []],
	["cloak", "Tarnumhang", KEY_T, []], ["spit", "Spuckrohr", KEY_G, []], ["zuhalten", "Augen / Ohren zuhalten", KEY_R, []],
]
# alte Standardtasten, wie sie in Hinweistexten stehen
const TEXT_KEYS := {"sneak": "C", "lantern": "L", "switch": "Q", "map": "M", "interact": "E", "skip": "N", "journal": "J", "inventar": "I", "cloak": "T", "spit": "G", "zuhalten": "R"}

var v := {
	"quality": 2,
	"vol_master": 1.0, "vol_music": 0.8, "vol_sfx": 1.0, "vol_voice": 1.0,
	"mouse_sens": 1.0, "invert_y": false, "fov": 62.0,
	"fullscreen": false, "vsync": true, "show_fps": false,
	"text_size": 1.0, "keys": {}, "speech": true, "koop": false, "kalender": true, "auto_aufl": true,
	"sprache": "",                     # "" = nach Windows, sonst "de"/"en" (siehe start.gd)
	"schwer": 1,                       # 0 gemütlich, 1 normal, 2 streng
}

var auto := AutoAufl.new()
var _auto_q := -1

func load_file() -> void:
	# Wer mit „einfacher Grafik“ startet (OpenGL), bekommt als Vorgabe die niedrige Stufe
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		v.quality = 0
	# eingebaute Laptop-Grafik: beim ersten Start sparsam anfangen, hochstellen geht immer
	elif RenderingServer.get_video_adapter_type() == RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU:
		v.quality = 0
	var cf := ConfigFile.new()
	if cf.load(PATH) != OK:
		return
	for k in v.keys():
		if cf.has_section_key("s", k):
			v[k] = cf.get_value("s", k)

static func englisch() -> bool:
	return String(Engine.get_meta("sprache", "de")) == "en"

static func default_key(action: String) -> int:
	for b in BINDS:
		if b[0] == action:
			return b[2]
	return 0

func key_of(action: String) -> int:
	var k: Dictionary = v.keys
	return int(k.get(action, default_key(action)))

static func key_label(code: int) -> String:
	match code:
		KEY_CTRL: return "Strg"
		KEY_SHIFT: return "Shift"
		KEY_SPACE: return "Leertaste"
		KEY_ALT: return "Alt"
		KEY_TAB: return "Tab"
		KEY_ENTER: return "Enter"
		KEY_BACKSPACE: return "Rücktaste"
		KEY_CAPSLOCK: return "Feststell"
		KEY_UP: return "↑"
		KEY_DOWN: return "↓"
		KEY_LEFT: return "←"
		KEY_RIGHT: return "→"
	return OS.get_keycode_string(code)

func set_key(action: String, code: int) -> void:
	# doppelte Belegung: die andere Aktion bekommt die alte Taste
	var old := key_of(action)
	for b in BINDS:
		if b[0] != action and key_of(b[0]) == code:
			v.keys[b[0]] = old
	v.keys[action] = code

func apply_keys() -> void:
	for b in BINDS:
		var a: String = b[0]
		if not InputMap.has_action(a):
			InputMap.add_action(a)
		InputMap.action_erase_events(a)
		for code in [key_of(a)] + b[3]:
			var ev := InputEventKey.new()
			ev.physical_keycode = code
			InputMap.action_add_event(a, ev)
	# Gamepad dazu – außer es steuert als zweiter Spieler Mrs. Norris
	for a in Pad.PLAN:
		if not InputMap.has_action(a):
			InputMap.add_action(a)
		for e in InputMap.action_get_events(a):
			if e is InputEventJoypadButton or e is InputEventJoypadMotion:
				InputMap.action_erase_event(a, e)
		if not v.koop:
			InputMap.action_add_event(a, Pad.ereignis(a))
		InputMap.action_set_deadzone(a, 0.22 if a.begins_with("move_") else 0.4)

# Taste oder Pad-Knopf einer Aktion – je nachdem, womit gerade gespielt wird
func name_von(a: String) -> String:
	return Pad.label(a) if Pad.an else key_label(key_of(a))

# Hinweistexte an die aktuelle Belegung anpassen ("(C)" -> "(Strg)")
func fix_text(s: String) -> String:
	for a in TEXT_KEYS:
		var cur := name_von(a)
		var old: String = TEXT_KEYS[a]
		if cur == old:
			continue
		s = s.replace("[b]%s[/b]" % old, "[b]%s[/b]" % cur).replace("(%s)" % old, "(%s)" % cur).replace("[b]%s (halten)[/b]" % old, "[b]%s (halten)[/b]" % cur)
	if key_of("run") != KEY_SHIFT or Pad.an:
		s = s.replace("Shift", name_von("run"))
	if key_of("jump") != KEY_SPACE or Pad.an:
		s = s.replace("Leertaste", name_von("jump"))
	if Pad.an:
		s = s.replace("[b]Esc[/b]", "[b]Menü[/b]").replace("die [b]A[/b]", "[b]A[/b]").replace("der [b]A[/b]", "[b]A[/b]")
	return s

func save_file() -> void:
	var cf := ConfigFile.new()
	for k in v.keys():
		cf.set_value("s", k, v[k])
	cf.save(PATH)

static func _bus(name: String) -> int:
	var i := AudioServer.get_bus_index(name)
	if i < 0:
		AudioServer.add_bus()
		i = AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, name)
		AudioServer.set_bus_send(i, "Master")
	return i

static func setup_buses() -> void:
	for b in ["Musik", "Effekte", "Stimmen"]:
		_bus(b)

static func _vol(bus: String, f: float) -> void:
	var i := _bus(bus) if bus != "Master" else 0
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(f, 0.0001)))
	AudioServer.set_bus_mute(i, f <= 0.001)

func apply(g) -> void:
	apply_keys()
	g.ui.text_scale = float(v.text_size)
	# Lautstärke
	_vol("Master", v.vol_master)
	_vol("Musik", v.vol_music)
	_vol("Effekte", v.vol_sfx)
	_vol("Stimmen", v.vol_voice)
	if g.audio:
		g.audio.voice_on = bool(v.speech)
	# Kamera
	if g.camera:
		g.camera.fov = v.fov
	# Anzeige
	var mode := DisplayServer.window_get_mode()
	var want_fs: bool = v.fullscreen
	var is_fs := mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	if want_fs != is_fs and not OS.has_feature("headless"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if want_fs else DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if v.vsync else DisplayServer.VSYNC_DISABLED)
	g.ui.fps_lbl.visible = v.show_fps
	# Grafik
	var q: int = v.quality
	# Niedrig: sparsame Figuren und halb so viel Gras (gilt ab dem nächsten Laden eines Kapitels)
	Leute.immer_fern = q == 0 or OS.get_environment("LEUTE_FERN") != ""
	HdPlants.duenn = q == 0
	Wiese.dichte = [0.35, 0.65, 1.0][q]
	var vp: Viewport = g.get_viewport()
	# FSR2 statt MSAA/TAA: glättet auch Haare, Fell und Stoff und bleibt scharf
	var fplus := RenderingServer.get_current_rendering_method() == "forward_plus"
	vp.msaa_3d = Viewport.MSAA_DISABLED if fplus else [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][q]
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED if fplus else Viewport.SCREEN_SPACE_AA_FXAA
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2 if fplus else Viewport.SCALING_3D_MODE_BILINEAR
	vp.fsr_sharpness = 0.3
	if _auto_q != q or not v.auto_aufl:
		_auto_q = q
		auto.neu()
	aufloesung(vp)
	if g.filch and g.filch.lantern_light:
		g.filch.lantern_light.shadow_enabled = q >= 1
	RenderingServer.directional_shadow_atlas_set_size([2048, 4096, 4096][q], true)
	RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_HIGH][q])
	RenderingServer.positional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM][q])
	if g.sun:
		g.sun.directional_shadow_max_distance = [35.0, 55.0, 70.0][q]
		g.sun.directional_shadow_mode = [DirectionalLight3D.SHADOW_ORTHOGONAL, DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS][q]
	var env: Environment = g.world_env.environment
	env.ssao_enabled = q >= 1
	env.ssil_enabled = q >= 2
	env.sdfgi_enabled = q >= 1 and fplus      # Licht prallt von Wänden ab, Innenräume bekommen kein Himmelslicht
	env.sdfgi_use_occlusion = true
	env.sdfgi_cascades = 4 if q >= 2 else 3
	env.sdfgi_min_cell_size = 0.2
	env.sdfgi_bounce_feedback = 0.4
	env.ssr_enabled = q >= 2
	env.ssr_max_steps = 48
	env.volumetric_fog_enabled = q >= 1
	env.glow_enabled = q >= 1
	if g.camera:
		g.camera.far = [300.0, 800.0, 1500.0][q]

func aufloesung(vp: Viewport) -> void:
	vp.scaling_3d_scale = maxf(0.5, [0.67, 0.85, 1.0][int(v.quality)] * auto.faktor)
