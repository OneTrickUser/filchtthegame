# Burghof + Korridor: lädt das Blender-Modell, setzt Fotoscan-Materialien, Licht, Nebel, Fackeln, Schneefall.
class_name World
extends Node3D

const TEX := "res://assets/tex/"
var env: Environment
var moon: DirectionalLight3D
var torches: Array = []      # [OmniLight3D, base_energy, seed]
var spawn := Vector3(0, 0.1, 4)
var spawn_yaw := PI
var interact: Array = []     # {pos, text, sound, label}

const LINES := {
	"KTuer": ["Abgeschlossen. Gut so.", "Verriegelt. Wie es sich gehört.", "Zu. Niemand schleicht hier durch – außer mir."],
	"Haupttor": ["Das Haupttor ist nachts verriegelt. Ich hab den Schlüssel. Nur ich.", "Fest zu. Kein Schüler kommt hier raus."],
	"Ruestung": ["*klonk* So. Gerade gerückt. Peeves, du Mistkerl.", "Wieder schief. Irgendwer hat am Helm gedreht."],
	"Bild": ["Der feine Herr glotzt mich wieder an.", "„Gute Nacht, Argus.“ – „Halt die Klappe.“", "Staubig. Morgen abwischen. Vielleicht."],
	"Brunnen": ["Zugefroren. Kein Wasser bis zum Frühling.", "Da unten liegt bestimmt wieder ein Kaugummi."],
	"Fass": ["Leer. Irgendwer hat das Butterbier gefunden.", "Riecht nach Stinkbombe. Weasleys."],
}
var snow_fx: GPUParticles3D
var quality := 2
var _tex_cache := {}

func _tex(n: String, kind: String) -> Texture2D:
	var p := "%s%s/%s_%s_1k.jpg" % [TEX, n, n, kind]
	if not _tex_cache.has(p):
		_tex_cache[p] = load(p)
	return _tex_cache[p]

func _tri(tex: String, o := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/tri.gdshader")
	m.set_shader_parameter("tex_albedo", _tex(tex, "diff"))
	m.set_shader_parameter("tex_normal", _tex(tex, "nor_gl"))
	m.set_shader_parameter("tex_arm", _tex(tex, "arm"))
	m.set_shader_parameter("snow_albedo", _tex("snow_02", "diff"))
	m.set_shader_parameter("snow_normal", _tex("snow_02", "nor_gl"))
	for k in o:
		m.set_shader_parameter(k, o[k])
	return m

func _std(col: Color, rough: float, metal := 0.0, emit := Color.BLACK, emit_e := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if emit_e > 0.0:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_e
	return m

func _glass(warm: float, alpha: float, seed: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/glass.gdshader")
	m.set_shader_parameter("warm", warm)
	m.set_shader_parameter("alpha_glass", alpha)
	m.set_shader_parameter("flicker_seed", seed)
	if warm <= 0.0:
		m.set_shader_parameter("glass", Color(0.08, 0.1, 0.14))
	return m

var _mats := {}
func material_for(name: String) -> Material:
	if _mats.has(name):
		return _mats[name]
	var m: Material
	match name:
		"Stein_Wand": m = _tri("castle_wall_slates", {"scale": 0.36, "snow": 0.9, "bright": 0.95})
		"Stein_Trim": m = _tri("stone_tiles_02", {"scale": 0.7, "snow": 1.0, "bright": 0.78, "grime": 0.1})
		"Pflaster": m = _tri("cobblestone_floor_08", {"scale": 0.45, "vcol_snow": 1.0, "bright": 0.85, "grime": 0.0, "wet": 0.05})
		"Platten": m = _tri("monastery_stone_floor", {"scale": 0.38, "bright": 0.95, "grime": 0.0})
		"Platten_Innen": m = _tri("monastery_stone_floor", {"scale": 0.42, "bright": 1.0, "grime": 0.0, "rough_mul": 0.75})
		"Putz": m = _tri("plastered_stone_wall", {"scale": 0.33, "bright": 2.2, "grime": 0.0})
		"Holz_Tuer": m = _tri("medieval_wood", {"scale": 0.55, "bright": 0.8})
		"Holz_Balken": m = _tri("rough_wood", {"scale": 0.8, "bright": 0.55, "tint": Color(0.75, 0.55, 0.38), "tint_mix": 0.6, "snow": 0.8})
		"Holz_Fass": m = _tri("old_planks_02", {"scale": 1.1, "bright": 0.85, "tint": Color(0.8, 0.6, 0.4), "tint_mix": 0.5, "snow": 1.0})
		"Holz_Kiste": m = _tri("old_planks_02", {"scale": 1.2, "bright": 1.0, "snow": 1.0})
		"Holz_Taefel": m = _tri("dark_wood", {"scale": 0.55, "bright": 0.45, "rough_mul": 0.8, "grime": 0.0})
		"Dach": m = _tri("roof_slates_02", {"scale": 0.45, "snow": 1.0, "bright": 0.7, "blend_sharp": 3.0})
		"Eisen": m = _tri("rusty_metal_02", {"scale": 1.6, "bright": 0.3, "metal": 1.0, "rough_add": 0.1, "grime": 0.0, "snow": 0.6})
		"Schnee": m = _tri("snow_02", {"scale": 0.45, "bright": 1.0, "snow": 1.0, "grime": 0.0, "sparkle": 1.0})
		"Teppich":
			var cm := ShaderMaterial.new()
			cm.shader = preload("res://shaders/carpet.gdshader")
			cm.set_shader_parameter("fibre_n", _tex("wool_boucle", "nor_gl"))
			cm.set_shader_parameter("fibre_a", _tex("wool_boucle", "diff"))
			m = cm
		"Banner0": m = _tri("velour_velvet", {"scale": 1.0, "bright": 0.3, "tint": Color(0.45, 0.06, 0.05), "tint_mix": 0.7, "grime": 0.0, "normal_strength": 1.5})
		"Banner1": m = _tri("velour_velvet", {"scale": 1.0, "bright": 0.5, "tint": Color(0.15, 0.55, 0.25), "tint_mix": 1.0, "grime": 0.0})
		"Banner2": m = _tri("velour_velvet", {"scale": 1.0, "bright": 0.5, "tint": Color(0.18, 0.3, 0.75), "tint_mix": 1.0, "grime": 0.0})
		"Banner3": m = _tri("velour_velvet", {"scale": 1.0, "bright": 0.7, "tint": Color(1.0, 0.85, 0.2), "tint_mix": 1.0, "grime": 0.0})
		"Ruestung": m = _std(Color(0.6, 0.6, 0.62), 0.3, 1.0)
		"Rahmen_Gold": m = _std(Color(0.72, 0.52, 0.24), 0.32, 1.0)
		"Glas_Warm": m = _glass(1.0, 1.0, randf())
		"Glas_Dunkel": m = _glass(0.0, 0.92, 0.0)
		"Glas_Mond": m = _glass(0.0, 0.18, 0.0)
		"Glas_Laterne": m = _std(Color(1, 0.8, 0.5), 0.2, 0.0, Color(1.0, 0.62, 0.3), 4.0)
		"Wasser": m = _std(Color(0.42, 0.5, 0.58), 0.06, 0.0)
		"Seil": m = _std(Color(0.35, 0.27, 0.18), 0.95)
		_:
			if name.begins_with("Gemaelde"):
				var pm := ShaderMaterial.new()
				pm.shader = preload("res://shaders/painting.gdshader")
				var k := int(name.substr(8))
				pm.set_shader_parameter("kind", k % 3)
				pm.set_shader_parameter("size", Vector2(1.3, 1.7) if k != 1 else Vector2(2.0, 1.4))
				m = pm
			else:
				m = _std(Color(0.5, 0.5, 0.5), 0.8)
	_mats[name] = m
	return m

func build(q: int) -> void:
	quality = q
	var scene: Node3D = load("res://assets/env/hof.glb").instantiate()
	add_child(scene)
	var lit_seed := 0.0
	for n in scene.find_children("*", "", true, false):
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			for i in mi.mesh.get_surface_count():
				var sm := mi.mesh.surface_get_material(i)
				var nm := sm.resource_name if sm else ""
				mi.set_surface_override_material(i, material_for(nm))
				if nm.begins_with("Glas") or nm == "Schnee" or nm == "Teppich":
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if mi.name.begins_with("Fern"):
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_maybe_interact(mi)
		elif n is Node3D and not (n is StaticBody3D) and not (n is CollisionShape3D):
			var nn := String(n.name)
			if nn.begins_with("Fackel"):
				_torch(n as Node3D)
			elif nn.begins_with("Fenster_warm") and n.get_child_count() == 0:
				_window_light(n as Node3D, lit_seed)
				lit_seed += 1.0
			elif nn.begins_with("Laterne"):
				_lamp(n as Node3D)
			elif nn.begins_with("Mondfenster"):
				_moon_fill(n as Node3D)
			elif nn == "Spawn":
				spawn = (n as Node3D).global_position
	_armors(scene)
	_environment()
	_moon()
	_probes()
	_snowfall()
	_fog_volumes()

# ---------- Rüstungen ----------
func _armors(scene: Node3D) -> void:
	for n in scene.find_children("Ruestung*_Sockel*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		var bb := mi.global_transform * mi.get_aabb()
		var a := Armor.make()
		add_child(a)
		a.position = Vector3(bb.get_center().x, bb.end.y, bb.get_center().z)
		a.rotation.y = PI / 2.0      # Blick in den Gang
		interact.append({"pos": bb.get_center() + Vector3.UP, "key": "Ruestung", "label": "Rüstung zurechtrücken", "sound": "clank", "n": 0})
		# unsichtbare Wand um die Figur, damit man nicht hindurchläuft
		var sb := StaticBody3D.new(); var cs := CollisionShape3D.new(); var bx := BoxShape3D.new()
		bx.size = Vector3(0.6, 1.85, 0.6); cs.shape = bx; sb.add_child(cs); a.add_child(sb)
		cs.position.y = 0.93

# ---------- Interaktion (E) ----------
func _maybe_interact(mi: MeshInstance3D) -> void:
	var nm := String(mi.name)
	var key := ""
	var label := ""
	var snd := "clank"
	if nm.begins_with("KTuer") and nm.contains("Tuer") and not nm.contains("Band"):
		key = "KTuer"; label = "Tür prüfen"
	elif nm.begins_with("Haupttor_Tuer"):
		key = "Haupttor"; label = "Tor prüfen"
	elif nm.begins_with("Bild") and nm.length() <= 5:
		key = "Bild"; label = "Gemälde ansehen"; snd = ""
	elif nm.begins_with("Brunnen") and not nm.contains("Pfosten") and not nm.contains("Dach"):
		key = "Brunnen"; label = "In den Brunnen schauen"; snd = ""
	elif nm.begins_with("Fass") and nm.length() <= 5:
		key = "Fass"; label = "Fass prüfen"; snd = "clank"
	if key == "":
		return
	var aabb := mi.global_transform * mi.get_aabb()
	var c := aabb.get_center()
	for it in interact:
		if it.key == key and (it.pos as Vector3).distance_to(c) < 1.0:
			return
	interact.append({"pos": c, "key": key, "label": label, "sound": snd, "n": 0})

func interact_near(p: Vector3, maxd := 1.9) -> Dictionary:
	var best := {}
	var bd := maxd
	for it in interact:
		var q: Vector3 = it.pos
		var d := Vector2(q.x - p.x, q.z - p.z).length()
		if d < bd and absf(q.y - p.y) < 3.0:
			bd = d
			best = it
	return best

func interact_line(it: Dictionary) -> String:
	var l: Array = LINES[it.key]
	var s: String = l[it.n % l.size()]
	it.n += 1
	return s

# ---------- Licht ----------
func _environment() -> void:
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ShaderMaterial.new()
	sm.shader = preload("res://shaders/sky.gdshader")
	sm.set_shader_parameter("moon_dir", MOON_DIR)
	sky.sky_material = sm
	sky.radiance_size = Sky.RADIANCE_SIZE_256
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.9
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.25
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_strength = 1.0
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.1
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 0.95
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	apply_quality(quality)

func apply_quality(q: int) -> void:
	quality = q
	if env == null:
		return
	var hi := q >= 2
	var mid := q >= 1
	env.ssao_enabled = mid
	env.ssao_radius = 1.2
	env.ssao_intensity = 2.2
	env.ssil_enabled = hi
	env.ssr_enabled = hi
	env.ssr_max_steps = 48
	env.sdfgi_enabled = mid
	env.sdfgi_use_occlusion = true
	env.sdfgi_cascades = 4 if hi else 3
	env.sdfgi_min_cell_size = 0.15
	env.sdfgi_energy = 1.0
	env.sdfgi_bounce_feedback = 0.4
	env.volumetric_fog_enabled = mid
	env.volumetric_fog_density = 0.012
	env.volumetric_fog_albedo = Color(0.72, 0.76, 0.86)
	env.volumetric_fog_emission = Color(0.012, 0.014, 0.022)
	env.volumetric_fog_emission_energy = 1.0
	env.volumetric_fog_anisotropy = 0.55
	env.volumetric_fog_length = 70.0
	env.volumetric_fog_gi_inject = 0.6
	env.volumetric_fog_temporal_reprojection_enabled = true
	env.fog_enabled = not mid
	env.fog_light_color = Color(0.06, 0.07, 0.1)
	env.fog_density = 0.01
	if moon:
		moon.shadow_enabled = true
		moon.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if mid else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	for t in torches:
		(t[0] as OmniLight3D).shadow_enabled = hi or (mid and t[3])
	if snow_fx:
		snow_fx.amount = 6000 if hi else (3000 if mid else 1200)

const MOON_DIR := Vector3(-0.74, 0.5, 0.36)
func _moon() -> void:
	moon = DirectionalLight3D.new()
	add_child(moon)
	moon.look_at_from_position(Vector3.ZERO, -MOON_DIR.normalized(), Vector3.UP)
	moon.light_color = Color(0.62, 0.72, 1.0)
	moon.light_energy = 0.55
	moon.light_volumetric_fog_energy = 1.6
	moon.shadow_enabled = true
	moon.shadow_blur = 1.5
	moon.directional_shadow_max_distance = 70.0
	moon.directional_shadow_split_1 = 0.06
	moon.directional_shadow_split_2 = 0.18
	moon.directional_shadow_split_3 = 0.45
	moon.light_angular_distance = 0.6
	apply_quality(quality)

func _torch(m: Node3D) -> void:
	var l := OmniLight3D.new()
	m.add_child(l)
	l.position = Vector3(0, 0.25, 0)
	l.light_color = Color(1.0, 0.56, 0.24)
	l.light_energy = 2.4
	l.omni_range = 9.0
	l.omni_attenuation = 1.3
	l.light_volumetric_fog_energy = 0.6
	l.shadow_enabled = true
	l.shadow_blur = 1.2
	l.light_size = 0.08
	var important := String(m.name).begins_with("Fackel_K") or String(m.name).begins_with("Fackel_Haupt")
	torches.append([l, 2.4, randf() * 100.0, important])
	m.add_child(Fx.flame())

func _window_light(m: Node3D, seed: float) -> void:
	var l := OmniLight3D.new()
	m.add_child(l)
	l.light_color = Color(1.0, 0.62, 0.3)
	l.light_energy = 0.9
	l.omni_range = 7.0
	l.light_volumetric_fog_energy = 0.4
	l.shadow_enabled = false
	torches.append([l, 0.9, seed * 13.0, false])

func _lamp(m: Node3D) -> void:
	var l := OmniLight3D.new()
	m.add_child(l)
	l.light_color = Color(1.0, 0.66, 0.34)
	l.light_energy = 1.8
	l.omni_range = 8.0
	l.light_size = 0.1
	l.shadow_enabled = true
	torches.append([l, 1.8, randf() * 50.0, true])

func _moon_fill(m: Node3D) -> void:
	# etwas kaltes Streulicht vor den Korridorfenstern
	var l := OmniLight3D.new()
	m.add_child(l)
	l.position = Vector3(2.0, -0.6, 0)
	l.light_color = Color(0.55, 0.65, 1.0)
	l.light_energy = 0.35
	l.omni_range = 5.0
	l.shadow_enabled = false
	l.light_volumetric_fog_energy = 0.3

func _probes() -> void:
	for d in [[Vector3(0, 7, -5.5), Vector3(34, 16, 32)], [Vector3(0, 3.5, -40), Vector3(7.4, 8, 37)]]:
		var p := ReflectionProbe.new()
		add_child(p)
		p.position = d[0]
		p.size = d[1]
		p.box_projection = true
		p.interior = d[0].z < -30
		p.update_mode = ReflectionProbe.UPDATE_ONCE
		p.intensity = 0.8

func _fog_volumes() -> void:
	var fv := FogVolume.new()
	add_child(fv)
	fv.position = Vector3(0, 3.5, -40)
	fv.size = Vector3(7, 8, 37)
	var fm := FogMaterial.new()
	fm.density = 0.035
	fm.albedo = Color(0.8, 0.8, 0.85)
	fv.material = fm

func _snowfall() -> void:
	snow_fx = Fx.snow()
	add_child(snow_fx)
	var hf := GPUParticlesCollisionHeightField3D.new()
	add_child(hf)
	hf.position = Vector3(0, 10, -8)
	hf.size = Vector3(40, 30, 48)
	hf.resolution = GPUParticlesCollisionHeightField3D.RESOLUTION_512
	hf.update_mode = GPUParticlesCollisionHeightField3D.UPDATE_MODE_WHEN_MOVED
	apply_quality(quality)

func _process(dt: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for e in torches:
		var l: OmniLight3D = e[0]
		var s: float = e[2]
		var f := 0.82 + 0.1 * sin(t * 7.1 + s) * sin(t * 3.3 + s * 1.7) + 0.08 * sin(t * 17.0 + s * 3.0)
		l.light_energy = e[1] * f
	var cam := get_viewport().get_camera_3d()
	if cam and snow_fx:
		snow_fx.global_position = cam.global_position + Vector3(0, 9, 0) - cam.global_transform.basis.z * 6.0
