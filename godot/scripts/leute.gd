# HD-Leute (assets/leute): lädt Modell + Farben, baut die Materialien und eine sparsame Bewegungssteuerung.
class_name Leute
extends RefCounted

static var _m := {}
static var _info := {}
static var _anim := {}

static var immer_fern := OS.get_environment("LEUTE_FERN") != ""      # sparsame Modelle überall (niedrige Qualität, Tests)
const FERN := 16.0        # ab hier wird seltener bewegt

static func key(scene_path: String) -> String:
	return scene_path.get_file().get_basename()

static func has(scene_path: String) -> bool:
	return ResourceLoader.exists("res://assets/leute/%s.glb" % key(scene_path))

static func info(n: String) -> Dictionary:
	if not _info.has(n):
		_info[n] = JSON.parse_string(FileAccess.get_file_as_string("res://assets/leute/%s.json" % n))
	return _info[n]

# Modell + Rig in einem: HD-Figur, falls vorhanden, sonst das alte Modell
static func figur(scene_path: String, kind: String, fern := false) -> Array:
	if has(scene_path):
		var m := make(key(scene_path), fern)
		return [m, RigLeute.new(m, kind)]
	var o: Node3D = load(scene_path).instantiate()
	return [o, Rig.new(o, kind)]

static func make(n: String, fern := false) -> Node3D:
	var w := Node3D.new()
	w.name = "HD_" + n
	w.set_meta("hd", n)
	var inf := info(n)
	w.set_meta("info", inf)
	var file := "res://assets/leute/%s_fern.glb" % n
	if not (fern or immer_fern) or not ResourceLoader.exists(file):
		file = "res://assets/leute/%s.glb" % n
	var inst: Node3D = load(file).instantiate()
	w.add_child(inst)
	for mi: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if mi.name == "Stab":
			mi.visible = false
		for i in mi.mesh.get_surface_count():
			var nm: String = mi.mesh.surface_get_material(i).resource_name
			mi.set_surface_override_material(i, mat(n, nm, inf))
	var sk := inst.find_child("Skeleton3D", true, false) as Skeleton3D
	var body := HdBody.new()
	body.name = "Haltung"
	sk.add_child(body)
	w.set_meta("body", body)
	w.set_meta("skel", sk)
	var a := AnimCtl.new()
	a.setup(inst, "", inf.get("anim", {}))
	a.walk_ref = 1.5; a.run_ref = 3.4; a.sneak_ref = 1.0
	w.add_child(a.tree)
	w.set_meta("anim", a)
	return w

static func wand(m: Node, v: bool) -> void:
	var s := m.find_child("Stab", true, false) as MeshInstance3D
	if s:
		s.visible = v

static func _c(h: String) -> Color:
	return Color.html(h)

static func _t(n: String) -> Texture2D:
	return load("res://assets/leute/" + n)

static func _sh(shader: String, p: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % shader)
	for k in p:
		m.set_shader_parameter(k, p[k])
	return m

# Stoffarten: [Foto, uvs, nstr, rough, sheen, strick, Foto-Anteil]
const STOFF := {"wolle": ["poly_wool_herringbone", 1.0, 0.9, 0.95, 0.22, 0.0, 0.55], "strick": ["wool_boucle", 1.0, 1.0, 0.95, 0.3, 1.0, 0.6], "leinen": ["hessian_230", 1.4, 0.35, 0.85, 0.12, 0.0, 0.18],
	"satin": ["velour_velvet", 1.4, 0.4, 0.66, 0.35, 0.0, 0.25], "seide": ["velour_velvet", 1.6, 0.3, 0.42, 0.5, 0.0, 0.2], "samt": ["velour_velvet", 1.2, 0.8, 0.8, 0.8, 0.0, 0.45], "fell": ["velour_velvet", 0.5, 2.4, 1.0, 0.4, 0.0, 0.9], "pelz": ["velour_velvet", 0.6, 2.2, 1.0, 0.6, 0.0, 0.85], "filz": ["velour_velvet", 1.0, 0.7, 0.95, 0.2, 0.0, 0.4]}

static func mat(n: String, nm: String, inf: Dictionary) -> Material:
	var f: Dictionary = inf.farben
	var k := nm + ":" + n
	if f.has(nm) and nm != "Krawatte":
		k = "%s:%s:%s" % ["haar" if f[nm][0] == "haar" else "stoff", f[nm][0], f[nm][1]]
	elif nm in ["Sohle", "Eisen", "Messing", "Glas", "Horn", "Knopf", "Edelstein", "Porzellan", "Blauauge", "Radieschen", "Stab"]:
		k = nm
	if _m.has(k):
		return _m[k]
	var m: Material
	match nm:
		"Haut" when n == "troll":
			m = _sh("trollhaut", {"t_diff": CharMats._tex("rock_face_03", "diff"), "t_nor": CharMats._tex("rock_face_03", "nor_gl"), "t_haut": _t("haut_farbe.jpg"), "ton": _c(inf.haut)})
		"Haut":
			m = _sh("haut", {"t_farbe": _t("haut_farbe.jpg"), "t_jung": _t("haut_normal_jung.png"), "t_alt": _t("haut_normal_alt.png"), "t_m1": _t("haut_maske1.png"), "t_m2": _t("haut_maske2.png"), "t_m3": _t("haut_maske3.png"),
				"ton": _c(inf.haut), "stoppel_farbe": _c(f.Haare[1]), "alt": inf.get("alt", 0.0), "lippe": inf.get("lippe", 0.0), "sommer": inf.get("sommer", 0.0), "stoppel": inf.get("stoppel", 0.0),
				"rot": inf.get("rot", 0.12), "schatten": inf.get("schatten", 0.1), "blitz": 1.0 if inf.get("narbe", 0) == 1 else 0.0, "schnitt": [0.0, 0.0, 0.6, 1.0][int(inf.get("narbe", 0))]})
		"Auge":
			m = _sh("eye", {"t_eye": _t("auge.png"), "iris_col": _c(inf.get("iris", "#6a5a4a")), "weiss": 1.0})
		"Haare", "Bart", "Braue", "Haarkappe":
			var c := _c(f.Haare[1])
			if c.get_luminance() > 0.35 and c.s > 0.12:      # Blond: warm und hell statt oliv
				c = Color(c.r * 1.4, c.g * 1.27, c.b * 1.12)
			if nm == "Haarkappe":
				m = _sh("haarkappe", {"tint": c})
			else:
				m = _sh("hair", {"t_hair": _t("haar.png"), "tint": (c * 1.25 + Color(0.02, 0.017, 0.015)) * {"Braue": 0.8, "Bart": 1.5}.get(nm, 1.0), "gloss": 0.35, "glanz_ton": 1.0})
		"Krawatte":
			m = _sh("krawatte", {"c1": _c(f.Krawatte[1]), "c2": _c(f.Krawatte[2])})
		"Sohle":
			m = _leder(Color(0.035, 0.027, 0.022), Color(0.13, 0.1, 0.08), 0.1)
		"Eisen", "Messing":
			m = _sh("char_metal", {"base": Color(0.30, 0.29, 0.28) if nm == "Eisen" else Color(0.66, 0.46, 0.2)})
		"Glas":
			var g := StandardMaterial3D.new()
			g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			g.albedo_color = Color(0.9, 0.95, 1.0, 0.07)
			g.roughness = 0.04
			g.metallic_specular = 0.9
			g.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = g
		"Stab":
			m = _einfach(Color(0.10, 0.055, 0.03), 0.4)
		"Horn":
			m = _einfach(Color(0.045, 0.028, 0.02), 0.25)
		"Knopf":
			m = _einfach(Color(0.02, 0.02, 0.022), 0.3)
		"Edelstein":
			m = _einfach(Color(0.02, 0.22, 0.09), 0.06)
		"Porzellan":
			m = _einfach(Color(0.85, 0.83, 0.78), 0.08)
		"Blauauge":
			m = _einfach(Color(0.05, 0.25, 0.85), 0.05)
			(m as StandardMaterial3D).emission_enabled = true
			(m as StandardMaterial3D).emission = Color(0.05, 0.25, 0.9)
			(m as StandardMaterial3D).emission_energy_multiplier = 0.6
		"Radieschen":
			m = _einfach(Color(0.6, 0.04, 0.09), 0.3)
		_:
			var d: Array = f.get(nm, ["wolle", "#2a2a2e"])
			var c2 := _c(d[1])
			if d[0] == "raute":
				m = _sh("raute", {"t_nor": CharMats._tex("poly_wool_herringbone", "nor_gl"), "c1": c2, "c2": _c(d[2])})
			elif d[0] == "holz":
				var hm := StandardMaterial3D.new()
				hm.albedo_texture = CharMats._tex("bark_brown_02", "diff")
				hm.albedo_color = c2 * 1.8
				hm.normal_enabled = true
				hm.normal_texture = CharMats._tex("bark_brown_02", "nor_gl")
				hm.normal_scale = 1.4
				hm.roughness = 0.9
				m = hm
			elif d[0] == "leder":
				m = _leder(c2, c2.lerp(Color(0.45, 0.33, 0.24), 0.45), 0.55)
			else:
				var s: Array = STOFF[d[0]]
				m = _sh("cloth", {"t_diff": CharMats._tex(s[0], "diff"), "t_nor": CharMats._tex(s[0], "nor_gl"), "t_arm": CharMats._tex(s[0], "arm"), "tint": c2, "worn": c2.lerp(Color(0.5, 0.45, 0.4), 0.22),
					"uvs": s[1], "nstr": s[2], "rough": s[3], "sheen": s[4], "knit": s[5], "tex_keep": s[6]})
	_m[k] = m
	return m

static func _einfach(c: Color, r: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = r
	return m

static func _leder(c: Color, worn: Color, gloss: float) -> Material:
	return _sh("leather", {"t_nor": CharMats._tex("brown_leather", "nor_gl"), "tint": c, "worn": worn, "gloss": gloss})

# Dumbledores Goldbesatz: zweite Schicht über der Robe
static func gild(m: Node, lvl: float) -> void:
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			if mi.mesh.surface_get_material(i).resource_name != "Robe":
				continue
			var gm := _sh("gold_trim", {"level": lvl, "hem_y": 0.10, "star_seed": 3.7})
			var mt: Material = mi.get_surface_override_material(i).duplicate()
			mt.next_pass = gm
			mi.set_surface_override_material(i, mt)
