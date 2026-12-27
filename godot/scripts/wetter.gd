# Wetter in der offenen Welt (ab Kapitel 4, im Winter schneit es ja): an manchen Tagen regnet es, an manchen liegt Nebel.
# Regen macht Hof und Ländereien nass (globaler Shaderwert „nass“) – und die Schüler tragen Matsch in Filchs Korridor.
class_name Wetter
extends Node3D

const GRUND := preload("res://audio/regen.wav")
const NASS_FILCH := ["Regen. Und wer wischt's? ICH wisch's.", "Mein Knie wusste es schon gestern.", "Füße abtreten! ALLE!", "Nass. Alles nass. Und dann kommen die mit den Schuhen."]
const NEBEL_FILCH := ["Nebel. Da schleichen sie am liebsten.", "Man sieht die eigene Hand nicht. Schade um die Hand.", "Wer da? … Ach. Ein Busch."]
const NASS_KATZE := ["*schüttelt sich* Mrrr!", "Miau?! (Nass!)", "*vorwurfsvoller Blick*"]

var g
var fr
var art := "klar"                    # klar, regen, nebel
var gewitter := false
var aus := 0.0                       # Kamera draußen? weich 0…1
var _aus_alt := -1.0
var regen: GPUParticles3D
var ton: AudioStreamPlayer
var blitz_t := 20.0
var gesagt := false
var matsch := 0

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Wetter"
	g.wetter = self

func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set("nass", 0.0)
	if g and g.wetter == self:
		g.wetter = null

# Fester Zufallswurf 0…99 zu einem Schlüssel. (hash() allein gibt für Tag 2, 3, 4 fast dieselbe Zahl – dann regnet es wochenlang.)
static func wurf(k: String) -> int:
	return absi(k.md5_text().left(8).hex_to_int()) % 100

# Wetter des Tages: steht fest, damit Laden nichts ändert. Tag 1 ist immer klar.
func heute() -> String:
	var zwang := OS.get_environment("WETTER") if g.dev_mode != "" else ""
	if zwang != "":
		return zwang
	if g.grounds == null or g.grounds.winter or int(g.chapter) < 4 or g.day < 2:
		return "klar"
	var h: int = wurf("w%d-%d" % [int(g.chapter), g.day])
	return "regen" if h < 21 else ("nebel" if h < 31 else "klar")

func spawn() -> void:
	var neu := heute()
	gesagt = false
	gewitter = neu == "regen" and absi(hash(g.day * 31 + int(g.chapter))) % 2 == 0
	if neu != art:
		art = neu
		_aus_alt = -1.0
		RenderingServer.global_shader_parameter_set("nass", 1.0 if art == "regen" else 0.0)
		g._set_sky(g.sky_mode)
		if art == "regen":
			_bauen()
		if regen:
			regen.emitting = art == "regen"
			regen.visible = art == "regen"
	if art == "regen" and not g.dark_level and not g.day_done.has("matsch"):
		_matsch()

# Eintrag im Notizbuch (nur an Regentagen)
func liste() -> Array:
	if heute() != "regen":
		return []
	return [{ "id": "matsch", "title": "Matsch im Korridor", "area": "castle", "status": "open", "pay": "9 Sickel (an Regentagen), Ansehen bei den Lehrern",
		"desc": "Es regnet. Hundert Schüler, zweihundert Schuhe, eine Fußmatte. Sieben Matschspuren im Korridor, alle für dich.", "spawn": Callable() }]

func draussen(p: Vector3) -> bool:     # wie im Shader
	return p.y < -200.0 or (p.y > -3.0 and p.y < 90.0 and p.z > -20.6)

func _bauen() -> void:
	if regen:
		return
	regen = GPUParticles3D.new()
	regen.amount = 3200
	regen.lifetime = 1.05
	regen.preprocess = 1.0
	regen.local_coords = false
	regen.visibility_aabb = AABB(Vector3(-18, -18, -18), Vector3(36, 24, 36))
	regen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(13, 0.6, 13)
	pm.direction = Vector3(0.10, -1, 0.04)
	pm.spread = 1.2
	pm.initial_velocity_min = 13.0
	pm.initial_velocity_max = 16.5
	regen.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.011, 0.42)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/regen.gdshader")
	q.material = m
	regen.draw_pass_1 = q
	add_child(regen)
	ton = AudioStreamPlayer.new()
	ton.stream = g.audio._loop(GRUND)
	ton.bus = "Effekte"
	ton.volume_db = -60.0
	add_child(ton)
	ton.play()

# wird nach jedem _set_sky() aufgerufen: legt das Wetter über den gewählten Himmel
func himmel() -> void:
	if art == "klar":
		return
	var k: Dictionary = g.SKIES.get(g.sky_mode, g.SKIES.tag)
	var env: Environment = g.world_env.environment
	var nacht: bool = g.sky_mode == "night"
	var r := art == "regen"
	var grau := (Color(0.045, 0.055, 0.08) if nacht else Color(0.36, 0.40, 0.45)) if r else (Color(0.10, 0.12, 0.16) if nacht else Color(0.62, 0.65, 0.68))
	var sm: ShaderMaterial = g.sky_mat
	for n in ["top", "mid", "horizon"]:
		sm.set_shader_parameter(n, (k[n] as Color).lerp(grau, 0.85))
	sm.set_shader_parameter("cloud", 0.97)
	sm.set_shader_parameter("cloud_lit", grau * 1.25)
	sm.set_shader_parameter("cloud_dark", grau * (0.6 if r else 0.9))
	sm.set_shader_parameter("halo", 0.0)
	sm.set_shader_parameter("stars", 0.0)
	sm.set_shader_parameter("moon", 0.0)
	sm.set_shader_parameter("disc_col", grau)
	g.sun.light_energy = k.le * ((0.4 if nacht else 0.2) if r else 0.35)
	g.sun.light_color = (k.light as Color).lerp(Color(0.8, 0.86, 0.95), 0.7)
	g.sun.shadow_opacity = 0.45 if r else 0.3        # bedeckt: weiche, blasse Schatten
	env.fog_light_color = grau * 1.1
	env.fog_density = lerpf(k.fd, 0.010 if r else 0.025, aus)
	env.fog_sky_affect = lerpf(k.fs, 0.35 if r else 0.9, aus)
	env.volumetric_fog_density = lerpf(k.vd, 0.010 if r else 0.017, aus)
	env.adjustment_saturation = k.sat * (0.86 if r else 0.82)
	env.tonemap_exposure = k.exp * 1.12
	Castle.shaft_tint(Color(0.6, 0.68, 0.8) * (0.12 if r else 0.25))

func _process(dt: float) -> void:
	if g == null or art == "klar":
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var c := cam.global_position
	var ist := draussen(c)
	aus = move_toward(aus, 1.0 if ist else 0.0, dt * 1.6)
	if absf(aus - _aus_alt) > 0.02 or (aus != _aus_alt and (aus == 0.0 or aus == 1.0)):
		_aus_alt = aus
		himmel()
	if not gesagt and ist and g.state == "play" and not g.in_cine and not g.ui.dialog_active and not g.control_lock and draussen(g.filch.global_position):
		gesagt = true
		g.bubble(g.filch, (NASS_FILCH if art == "regen" else NEBEL_FILCH).pick_random(), 2.8, 2.2)
		if art == "regen":
			get_tree().create_timer(3.4).timeout.connect(func():
				if is_inside_tree() and draussen(g.cat.global_position):
					g.bubble(g.cat, NASS_KATZE.pick_random(), 2.2, 0.8))
	if art != "regen":
		return
	var vorn := -cam.global_basis.z
	regen.global_position = c + Vector3(vorn.x, 0, vorn.z) * 7.0 + Vector3(0, 8.0, 0)
	regen.amount_ratio = [0.3, 0.6, 1.0][clampi(int(g.settings.v.quality), 0, 2)]
	regen.visible = ist or (c.y > -3.0 and c.y < 60.0 and c.z > -48.0)     # auch durchs Tor zu sehen
	var ziel := -10.0 if ist else (-21.0 if c.y > -3.0 and c.y < 60.0 else (-26.0 if c.y > 100.0 else -34.0))
	ton.volume_db = lerpf(ton.volume_db, ziel, 1.0 - exp(-3.0 * dt))
	if gewitter and g.state == "play":
		blitz_t -= dt
		if blitz_t <= 0.0:
			blitz_t = randf_range(24.0, 55.0)
			_blitz(ist)

# ein sanftes Aufleuchten (kein Stroboskop), dann der Donner
func _blitz(ist: bool) -> void:
	var nah := randf() < 0.35
	if ist:
		var e: float = g.sun.light_energy
		var tw := create_tween()
		tw.tween_property(g.sun, "light_energy", e + (3.2 if nah else 1.4), 0.07)
		tw.tween_property(g.sun, "light_energy", e, 0.55)
	await get_tree().create_timer(randf_range(0.5, 1.0) if nah else randf_range(1.6, 3.0)).timeout
	if is_inside_tree():
		g.audio.play("donner0" if nah else "donner1", (-3.0 if nah else -8.0) - (0.0 if draussen(g.camera.global_position) else 9.0), randf_range(0.9, 1.08))

# ---------------- Matsch im Korridor
func _matsch() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = hash("matsch%d-%d" % [int(g.chapter), g.day])
	matsch = 0
	var viele := 4 if g.perks.has("sc_matte") else 7
	for i in viele:
		var p := Vector3(r.randf_range(-1.9, 1.9), 0.0, -24.5 - i * (4.6 if viele == 7 else 8.0) + r.randf_range(-1.0, 1.0))
		var n := _spur(r)
		g.lnode(n)
		n.global_position = p
		n.rotation.y = r.randf_range(-0.5, 0.5) + (PI if r.randf() < 0.6 else 0.0)
		fr.nodes.append(n)
		fr._add({ "pos": p, "r": 1.3, "who": "filch", "hold": 1.2, "label": "Matsch wegwischen", "on_done": func():
			if is_instance_valid(n):
				n.queue_free()
			matsch += 1
			if matsch < viele:
				g.add_sickel(1, "Matsch gewischt (%d/%d)" % [matsch, viele])
				if matsch in [2, 5]:
					g.bubble(g.filch, ["Größe 38. Weasley. Oder ein Troll.", "Es gibt eine MATTE! Da steht MATTE drauf!", "Ich nagel denen die Schuhe fest.", "Wer hat hier GETANZT?"].pick_random(), 2.2, 2.2)
				return
			fr._mark("matsch")
			g.add_sickel(3 if viele == 7 else 6, "Der Korridor ist wieder sauber")
			g.add_ansehen(2.0, "Kein Krümel Matsch, trotz Regen") })

# Fußspur aus Schlamm (tools/matsch_tex.py): liegt flach auf Stein und Läufer
func _spur(r: RandomNumberGenerator) -> Node3D:
	var v := r.randi() % 3
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://textures/matsch_%d.png" % v)
	m.normal_enabled = true
	m.normal_texture = load("res://textures/matsch_%d_n.png" % v)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.42
	m.metallic_specular = 0.4
	var q := MeshInstance3D.new()
	var pl := PlaneMesh.new()
	pl.size = Vector2(1.3, 2.4)
	q.mesh = pl
	q.material_override = m
	q.position.y = 0.036
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var n := Node3D.new()
	n.add_child(q)
	return n
