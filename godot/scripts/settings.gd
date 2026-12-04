# Einstellungen: Grafik, Lautstärke, Maus/Kamera, Anzeige. Gespeichert in user://einstellungen.cfg.
class_name Settings
extends RefCounted

const PATH := "user://einstellungen.cfg"
const QUALITY_NAMES := ["Niedrig", "Mittel", "Hoch"]

var v := {
	"quality": 2,
	"vol_master": 1.0, "vol_music": 0.8, "vol_sfx": 1.0, "vol_voice": 1.0,
	"mouse_sens": 1.0, "invert_y": false, "fov": 62.0,
	"fullscreen": false, "vsync": true, "show_fps": false,
}

func load_file() -> void:
	# Wer mit „einfacher Grafik“ startet (OpenGL), bekommt als Vorgabe die niedrige Stufe
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		v.quality = 0
	var cf := ConfigFile.new()
	if cf.load(PATH) != OK:
		return
	for k in v.keys():
		if cf.has_section_key("s", k):
			v[k] = cf.get_value("s", k)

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
	# Lautstärke
	_vol("Master", v.vol_master)
	_vol("Musik", v.vol_music)
	_vol("Effekte", v.vol_sfx)
	_vol("Stimmen", v.vol_voice)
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
	var vp: Viewport = g.get_viewport()
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][q]
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if q < 2 else Viewport.SCREEN_SPACE_AA_DISABLED
	vp.scaling_3d_scale = [0.75, 0.9, 1.0][q]
	RenderingServer.directional_shadow_atlas_set_size([2048, 4096, 4096][q], true)
	RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_HIGH][q])
	RenderingServer.positional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM][q])
	if g.sun:
		g.sun.directional_shadow_max_distance = [35.0, 55.0, 70.0][q]
		g.sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if q == 0 else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	var env: Environment = g.world_env.environment
	env.ssao_enabled = q >= 1
	env.ssil_enabled = q >= 2
	env.volumetric_fog_enabled = q >= 2
	env.glow_enabled = q >= 1
	if g.camera:
		g.camera.far = [300.0, 800.0, 1500.0][q]
