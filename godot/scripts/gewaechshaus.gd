# Gewächshaus drei (ab Jahr 1): begehbare Glashalle voller Pflanzen, die lieber selbst jemanden gießen würden.
# Täglicher Nebenjob: vier Pflanzen gießen (die Geranie beißt, die Tentakula schlägt nach allem, was nicht schleicht), vier ausgebüxte Hüpfknollen
# einfangen und die Teufelsschlinge stutzen. Die Schlinge kriecht auf Filch zu und weicht nur vor seiner brennenden Laterne zurück.
# Mit der Gießkanne in der Hand hängt die Laterne am Gürtel und reicht kaum einen Meter: erst die Schlinge, dann das Wasser.
class_name Gewaechshaus
extends Node3D

const Y0 := Annex.Y0
const M0 := Vector3(418.0, Y0, -14.0)
const REIN := Vector3(418.0, Y0, -10.2)
const AUSSEN := Vector3(30.9, Grounds.Y, -17.9)
const TROG := Vector3(-5.6, 0, -0.2)
const KANNE := Vector3(1.55, 0, 3.75)
const GERANIE := Vector3(5.35, 0, 0.0)
const TENTAKULA := Vector3(-6.7, 0, -3.7)
const TISCHE := [Vector3(0.0, 0, 0.0), Vector3(2.7, 0, 0.0), Vector3(-2.45, 0, 4.38), Vector3(-5.0, 0, 4.38), Vector3(3.2, 0, 4.38), Vector3(5.75, 0, 4.38)]
const SCHOTE := Vector3(0.1, 0.88, 0.0)
const LEUCHT := Vector3(3.2, 0.88, 4.30)
const PFLANZEN := [["geranie", "Die Geranie gießen", GERANIE, 1.25], ["schote", "Die Kicherschoten gießen", Vector3(0.1, 0, 0.0), 1.35], ["tentakula", "Die Giftige Tentakula gießen", TENTAKULA, 1.75], ["leucht", "Die Mondglocken gießen", Vector3(3.2, 0, 3.9), 1.2]]

var g
var fr
var an: Annex
var arbeit := false
var bisse := 0
var gegossen := {}
var gefangen := 0
var its: Array = []
var kram: Array = []
var knollen: Array = []           # { n, p, z, t, ph }
var arme: Array = []              # Ranken { m, mi, anker, spitze, ruhe, ab, warte, lang, hell }
var maul_o: Node3D
var maul_u: Node3D
var maul := 0.0                   # 0 zu, 1 offen
var maul_t := 0.0
var schoten: Node3D
var tenta: Node3D
var leucht: Node3D
var leucht_l: OmniLight3D
var himmel: ShaderMaterial
var sonne: SpotLight3D
var kanne: Node3D
var in_hand := false
var fessel := 0.0
var schlag := 0.0
var t := 0.0

# ---------------- fester Teil ----------------
static func raum(a: Annex) -> void:
	var c := Vector3(M0.x, 0, M0.z)
	a.pr("Glashalle", c)
	# Boden: Pflaster, in der Mitte ein Weg aus Ziegeln
	a.solid(c.x - 8.3, c.x + 8.3, c.z - 5.3, c.z + 5.3, -0.4, 0.0, a.M.slab)
	a.deco(c + Vector3(0, 0.008, 2.2), Vector3(13.4, 0.016, 1.9), HdProps.material("Ziegel_Dunkel"))
	a.deco(c + Vector3(1.2, 0.008, -2.1), Vector3(9.6, 0.016, 1.9), HdProps.material("Ziegel_Dunkel"))
	for s in [-1.0, 1.0]:
		a.solid(c.x - 8.4, c.x + 8.4, c.z + s * 5.2 - 0.25, c.z + s * 5.2 + 0.25, 0.0, 6.0, null)
		a.solid(c.x + s * 8.2 - 0.25, c.x + s * 8.2 + 0.25, c.z - 5.4, c.z + 5.4, 0.0, 6.0, null)
	a.raumlicht("glas", Color(0.42, 0.50, 0.40), 0.95, [[c + Vector3(-4.0, 3.4, 0.0), 1.1, 8.0, Color(0.85, 1.0, 0.78)], [c + Vector3(3.6, 3.4, 0.0), 1.3, 8.0, Color(0.95, 1.0, 0.82)]])
	a.door_mesh(c + Vector3(0, 0, 4.93), PI, 1.6, 2.6, "buero")
	a.torch(c + Vector3(-7.6, 2.0, 0.0), false)
	a.torch(c + Vector3(7.6, 2.0, -0.1), true)
	a.pr("Beet_Lang", c + Vector3(1.6, 0, -4.32))
	a.solid(c.x - 1.9, c.x + 5.1, c.z - 5.0, c.z - 3.66, 0.0, 0.45, null)
	a.pr("Beet_Kurz", c + Vector3(7.36, 0, -1.9), -PI / 2)
	a.solid(c.x + 6.74, c.x + 8.0, c.z - 3.5, c.z - 0.3, 0.0, 0.45, null)
	for i in TISCHE.size():
		a.pr("Pflanztisch", c + TISCHE[i])
		a.solid(c.x + TISCHE[i].x - 1.22, c.x + TISCHE[i].x + 1.22, c.z + TISCHE[i].z - 0.42, c.z + TISCHE[i].z + 0.42, 0.0, 0.9, null)
	a.pr("Schlingentrog", c + TROG)
	a.solid(c.x + TROG.x - 0.98, c.x + TROG.x + 0.98, c.z + TROG.z - 0.74, c.z + TROG.z + 0.74, 0.0, 0.8, null)
	a.sign_text("NICHT GIESSEN!", c + TROG + Vector3(0, 0.36, 0.665), 0.0, 22)
	for q in [GERANIE + Vector3(0.20, 0.30, 0.16), SCHOTE + Vector3(0.18, 0.20, 0.14), LEUCHT + Vector3(0.14, 0.18, -0.12), TENTAKULA + Vector3(0.36, 0.48, 0.22)]:      # blaue Fähnchen: bitte gießen
		a.deco(c + q + Vector3(0, 0.17, 0), Vector3(0.012, 0.36, 0.012), HdProps.material("Holz_Hell"))
		a.deco(c + q + Vector3(0.062, 0.30, 0), Vector3(0.115, 0.075, 0.006), a.st.col_mat(Color(0.08, 0.22, 0.62), 0.85))
	# Bepflanzung
	var r := RandomNumberGenerator.new()
	r.seed = 33
	var xf := {}
	var hin := func(n: String, p: Vector3, k: float):
		if not xf.has(n):
			xf[n] = []
		xf[n].append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * k * r.randf_range(0.9, 1.12)), c + p + Vector3(0, Y0, 0)))
	for i in 9:
		hin.call(["Riesenblatt_A", "Riesenblatt_B", "Riesenblatt_C"][i % 3], Vector3(-1.4 + i * 0.75, 0.0, -4.45 + 0.16 * (i % 2)), 1.0)
	for i in 8:
		hin.call("Farn_Gross", Vector3(-1.2 + i * 0.86, 0.26, -4.02), 0.62)
	for i in 4:
		hin.call(["Riesenblatt_B", "Riesenblatt_A"][i % 2], Vector3(7.45, 0.0, -3.1 + i * 0.8), 0.95)
		hin.call("Farn_Gross", Vector3(7.02, 0.26, -2.9 + i * 0.72), 0.5)
	for q in [Vector3(-4.0, 0, -4.3), Vector3(-2.9, 0, -4.35), Vector3(7.1, 0, 2.5), Vector3(7.2, 0, 3.6)]:
		hin.call("Riesenblatt_A" if q.x < 0 else "Riesenblatt_C", q, 1.1)
		a.solid(c.x + q.x - 0.24, c.x + q.x + 0.24, c.z + q.z - 0.24, c.z + q.z + 0.24, 0.0, 0.5, null)
	for q in [Vector3(-0.8, 0.88, 0.1), Vector3(2.0, 0.88, -0.12), Vector3(-3.2, 0.88, 4.4), Vector3(5.2, 0.88, 4.42), Vector3(-5.7, 0.88, 4.36)]:
		hin.call("Riesenblatt_C" if q.z < 1 else "Riesenblatt_B", q, 0.55)
	for q in [Vector3(0.75, 0.88, -0.1), Vector3(3.5, 0.88, 0.08), Vector3(-1.8, 0.88, 4.35), Vector3(-4.6, 0.88, 4.45), Vector3(6.4, 0.88, 4.4)]:
		hin.call("Farn_Gross", q + Vector3(0, 0.10, 0), 0.42)
	for i in 7:
		hin.call("Haengeampel", Vector3(-6.0 + i * 2.0, 3.05 + 0.35 * (i % 2), 1.6 if i % 2 else -1.5), 1.0)
	for q in [Vector3(2.9, 0.88, -0.05), Vector3(-2.4, 0.88, 4.3), Vector3(4.6, 0.88, 4.45), Vector3(-2.2, 0, -3.6), Vector3(6.9, 0, 0.55)]:
		hin.call("Topfstapel", q, 1.0)
	hin.call("Erdsack", Vector3(-1.25, 0, 4.0), 1.0)
	hin.call("Erdsack", Vector3(7.0, 0, 1.3), 1.05)
	for n in xf:
		HdProps.viele(a, n, xf[n])
	a.labels.append(["Gewächshaus drei", Vector2(c.x, c.z), 12, 0.0, "glas"])

static func tueren(a: Annex) -> void:
	a.add_door(AUSSEN, "Gewächshaus drei (Finger weg von der Geranie)", REIN, PI)
	a.add_door(Vector3(M0.x, Y0, M0.z + 4.45), "Hinaus auf die Ländereien", AUSSEN + Vector3(0, 0, 0.9), 0.0)

static func schlauch() -> ArrayMesh:              # gerader Schlauch mit Blättchen für den Rankenshader
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 72
	const K := 10
	for i in N + 1:
		for k in K + 1:
			var w := TAU * k / K
			st.set_color(Color(0, 0, 0))
			st.set_uv(Vector2(float(k) / K, float(i) / N))
			st.set_normal(Vector3(cos(w), sin(w), 0))
			st.add_vertex(Vector3(cos(w), sin(w), 0))
	for i in N:
		for k in K:
			var o := i * (K + 1) + k
			for q in [o, o + 1, o + K + 1, o + 1, o + K + 2, o + K + 1]:
				st.add_index(q)
	var n := (N + 1) * (K + 1)
	var r := RandomNumberGenerator.new()
	r.seed = 5
	for i in 46:                                    # Blättchen: Raute aus zwei Dreiecken, sitzt auf der Ranke
		var u := 0.06 + 0.92 * i / 46.0
		var w := r.randf() * TAU
		var q := Vector3(cos(w), sin(w), 0)
		var s := Vector3(-sin(w), cos(w), 0)
		var l := r.randf_range(0.09, 0.17)
		var vor := Vector3(0, 0, 0.55)
		var ps := [q * 0.02, (q + vor) * l * 0.5 + s * l * 0.30, (q + vor) * l * 0.5 - s * l * 0.30, (q + vor * 1.6) * l]
		for j in 4:
			st.set_color(Color(1, 0, 0))
			st.set_uv(Vector2([0.0, 0.5, 0.5, 1.0][j], u))
			st.set_normal((Vector3(0, 0, 1) - q * 0.4).normalized())
			st.add_vertex(ps[j])
		for j in [0, 1, 2, 1, 3, 2]:
			st.add_index(n + j)
		n += 4
	return st.commit()

func setup(game, f) -> void:
	g = game
	fr = f
	an = f.annex
	name = "Gewaechshaus"
	if an == null:
		return
	himmel = ShaderMaterial.new()
	himmel.shader = Shader.new()
	himmel.shader.code = Eulerei.HIMMEL
	var z := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 12.5
	cy.bottom_radius = 12.5
	cy.height = 7.0
	cy.cap_bottom = false
	z.mesh = cy
	z.material_override = himmel
	z.scale.y = 1.35
	z.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.position = M0 + Vector3(0, 3.6, 0)
	add_child(z)
	sonne = SpotLight3D.new()
	add_child(sonne)
	sonne.look_at_from_position(M0 + Vector3(5.0, 7.6, -5.5), M0 + Vector3(-0.8, 0, 0.8))
	sonne.spot_range = 19.0
	sonne.spot_angle = 48.0
	sonne.shadow_enabled = true
	# die vier Pfleglinge
	add_child(HdProps.make("Geranie", M0 + GERANIE, 0.0, { "scale": 1.35 }))
	g.castle.add_box_collider({ "minX": M0.x + GERANIE.x - 0.26, "maxX": M0.x + GERANIE.x + 0.26, "minZ": M0.z - 0.26, "maxZ": M0.z + 0.26, "top": Y0 + 0.9, "bottom": Y0 }, true, 5)
	maul_u = HdProps.make("Geranie_Unten", M0 + GERANIE + Vector3(0, 1.09, 0.05), 0.0, { "scale": 1.7 })
	maul_o = HdProps.make("Geranie_Oben", M0 + GERANIE + Vector3(0, 1.12, 0.05), 0.0, { "scale": 1.7 })
	add_child(maul_u)
	add_child(maul_o)
	schoten = HdProps.make("Kicherschote", M0 + SCHOTE, 0.4, { "scale": 1.0 })
	add_child(schoten)
	tenta = HdProps.make("Tentakula", M0 + TENTAKULA, 0.0, { "scale": 1.35 })
	add_child(tenta)
	g.castle.add_box_collider({ "minX": M0.x + TENTAKULA.x - 0.42, "maxX": M0.x + TENTAKULA.x + 0.42, "minZ": M0.z + TENTAKULA.z - 0.42, "maxZ": M0.z + TENTAKULA.z + 0.42, "top": Y0 + 1.0, "bottom": Y0 }, true, 5)
	add_child(HdProps.make("Leuchtblume_Topf", M0 + LEUCHT, 0.0, { "scale": 1.25 }))
	leucht = HdProps.make("Leuchtblume", M0 + LEUCHT, 0.0, { "scale": 1.25 })
	add_child(leucht)
	leucht_l = OmniLight3D.new()
	leucht_l.position = M0 + LEUCHT + Vector3(0, 0.75, 0)
	leucht_l.light_color = Color(0.45, 0.80, 1.0)
	leucht_l.light_energy = 0.0
	leucht_l.omni_range = 3.6
	add_child(leucht_l)
	# fünf Ranken: Wurzel im Trog, Spitze irgendwo im Gang
	var sl := schlauch()
	var ruhe := [Vector3(-3.4, 0.05, 2.0), Vector3(-2.6, 0.05, -2.2), Vector3(-7.1, 0.05, 1.7), Vector3(-6.1, 0.05, -2.4), Vector3(-1.9, 0.05, 1.5)]
	for i in 5:
		var w := TAU * i / 5.0 + 0.4
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/schlinge.gdshader")
		m.set_shader_parameter("rinde_n", HdMat.tex("bark_brown_02", "nor_gl"))
		m.set_shader_parameter("versatz", i * 2.3)
		m.set_shader_parameter("dicke", 0.085 - 0.008 * i)
		var mi := MeshInstance3D.new()
		mi.mesh = sl
		mi.material_override = m
		mi.custom_aabb = AABB(Vector3(-9, -1, -6), Vector3(18, 7, 12))
		add_child(mi)
		mi.position = M0
		var anker := TROG + Vector3(cos(w) * 0.62, 0.55, sin(w) * 0.34)
		arme.append({ "m": m, "mi": mi, "anker": anker, "spitze": ruhe[i], "ruhe": ruhe[i], "ab": false, "warte": 0.0, "lang": 1.0, "hell": 0.0 })
	_licht()
	for a in arme:
		_ranke(a)

func _licht() -> void:
	if himmel == null:
		return
	var nacht: bool = g.dark_level
	himmel.set_shader_parameter("oben", Vector3(0.010, 0.015, 0.045) if nacht else Vector3(0.24, 0.42, 0.72))
	himmel.set_shader_parameter("unten", Vector3(0.035, 0.05, 0.10) if nacht else Vector3(0.70, 0.79, 0.82))
	himmel.set_shader_parameter("berg", Vector3(0.006, 0.010, 0.016) if nacht else Vector3(0.08, 0.15, 0.08))
	sonne.light_color = Color(0.50, 0.66, 1.0) if nacht else Color(1.0, 0.92, 0.74)
	sonne.light_energy = 1.8 if nacht else 7.0
	leucht_l.light_energy = 1.4 if nacht or gegossen.has("leucht") else 0.0

# ---------------- Notizbuch ----------------
func da() -> bool:
	return an != null and int(g.chapter) >= 3 and int(g.chapter) <= 10

func fertig() -> bool:
	return g.day_done.has("glas3")

func liste() -> Array:
	if not da():
		return []
	var s := ""
	if arbeit:
		s = "\nGegossen: %d von 4 · Hüpfknollen: %d von 4 · Ranken: %d von 5 · Gebissen: %d-mal." % [gegossen.size(), gefangen, _ab(), bisse]
	return [{ "id": "glas3", "title": "Gewächshaus drei", "area": "grounds", "status": "done" if fertig() else "open", "pay": "10 Sickel (täglich), jeder Biss kostet einen",
		"desc": "Die Glashäuser im Nordosten der Ländereien. Vier Pflanzen gießen, vier ausgebüxte Hüpfknollen einfangen, die Teufelsschlinge stutzen. Die Schlinge mag kein Licht: [b]Laterne an[/b] und anleuchten. Mit der Gießkanne in der Hand reicht das Licht kaum einen Schritt weit. Zur Tentakula nur [b]schleichen[/b], und die Geranie erst gießen, wenn das Maul zu ist." + s, "spawn": Callable() }]

func _ab() -> int:
	return arme.filter(func(a): return a.ab).size()

# ---------------- Tag ----------------
func spawn() -> void:
	_weg()
	if himmel == null:
		return
	_licht()
	if not da():
		return
	var heute := not fertig()
	for a in arme:
		a.ab = not heute
	its.append(g.add_interact({ "pos": M0 + Vector3(-2.1, 0, 3.75), "r": 1.1, "who": "filch", "extra": true, "immer": true, "sound": "paper", "label": "Zettel von Professor Sprout lesen", "on_done": _zettel, "cond": func(): return not g.ui.dialog_active and not in_hand }))
	if not heute:
		gegossen = { "geranie": 1, "schote": 1, "tentakula": 1, "leucht": 1 }
		_licht()
		return
	_kanne_hin(M0 + KANNE)
	its.append(g.add_interact({ "pos": func(): return kanne.global_position if is_instance_valid(kanne) and not in_hand else Vector3(0, -999, 0), "r": 1.2, "who": "filch", "extra": true, "immer": true, "label": "Gießkanne nehmen", "cond": func(): return not in_hand and gegossen.size() < 4, "on_done": _kanne_nehmen }))
	for e in PFLANZEN:
		var id: String = e[0]
		its.append(g.add_interact({ "pos": M0 + (e[2] as Vector3), "r": e[3], "who": "filch", "extra": true, "immer": true, "rang": -0.5, "hold": 1.1, "sound": "", "label": e[1], "cond": func(): return in_hand and not gegossen.has(id), "on_done": func(): _giessen(id) }))
	its.append(g.add_interact({ "pos": func(): return g.filch.global_position if in_hand else Vector3(0, -999, 0), "r": 1.0, "who": "filch", "extra": true, "immer": true, "rang": 2.0, "label": "Gießkanne abstellen", "cond": func(): return in_hand, "on_done": _kanne_weg }))
	for i in 4:
		_knolle(i)
	for i in arme.size():
		var a: Dictionary = arme[i]
		its.append(g.add_interact({ "pos": func(): return M0 + a.anker + ((a.spitze as Vector3) - (a.anker as Vector3)).limit_length(0.75) * Vector3(1, 0, 1) if not a.ab else Vector3(0, -999, 0), "r": 1.35, "who": "filch", "extra": true, "immer": true, "hold": 1.1, "anim": "tinker", "label": "Ranke stutzen", "sound": "schlupp",
			"cond": func(): return not a.ab and float(a.lang) < 0.45, "on_done": func(): _stutzen(a) }))

func _weg() -> void:
	arbeit = false
	bisse = 0
	gefangen = 0
	gegossen = {}
	fessel = 0.0
	if in_hand:
		in_hand = false
		var k: Node3D = g.filch.drop_carried()
		if is_instance_valid(k):
			k.queue_free()
	for i in its:
		g.remove_interact(i)
	its.clear()
	for k in kram:
		if is_instance_valid(k):
			k.queue_free()
	kram.clear()
	for k in knollen:
		if is_instance_valid(k.n):
			k.n.queue_free()
	knollen.clear()

func _zettel() -> void:
	await g.say([["postbrief", "„Lieber Argus! Bitte die vier mit den blauen Fähnchen gießen. Die Geranie beißt nur, wenn sie wach ist. Die Tentakula mag keine Eile.“"],
		["postbrief", "„Die Hüpfknollen sind wieder draußen. Und die TEUFELSSCHLINGE nicht gießen! Die braucht der Schulleiter noch. Fragen Sie nicht, wofür. Herzlich, Pomona Sprout.“"],
		["filch", "Wofür braucht man SO WAS?"], ["filch", "… Und warum riecht es hier unten nach nassem Hund?"]])

func _los() -> void:
	if arbeit:
		return
	arbeit = true
	if not g.ruf.wege.has("glas_n"):
		g.ui.tip("Die Teufelsschlinge kriecht auf dich zu. [b]Laterne an[/b] und anleuchten, dann zieht sie sich zurück. Kurze Ranken kannst du stutzen.", 6.0)

# ---------------- Gießen ----------------
func _kanne_hin(p: Vector3) -> void:
	kanne = HdProps.make("Giesskanne", p, 0.6)
	add_child(kanne)
	kram.append(kanne)

func _kanne_nehmen() -> void:
	if in_hand or not is_instance_valid(kanne):
		return
	in_hand = true
	kram.erase(kanne)
	remove_child(kanne)
	g.filch.carry(kanne, Vector3(0.0, -0.18, 0.05))
	g.audio.play("blech0", -12.0, 1.2)
	_los()

func _kanne_weg() -> void:
	if not in_hand:
		return
	in_hand = false
	var k: Node3D = g.filch.drop_carried()
	if is_instance_valid(k):
		k.queue_free()
	var vor: Vector3 = Vector3(sin(g.filch.model.rotation.y), 0, cos(g.filch.model.rotation.y))
	var p: Vector3 = g.filch.global_position + vor * 0.35
	_kanne_hin(Vector3(p.x, Y0, p.z))
	g.audio.play("blech0", -12.0, 1.0)

func _giessen(id: String) -> void:
	if gegossen.has(id):
		return
	if id == "geranie" and maul > 0.35:
		maul_t = 0.0
		_biss("SIE HAT MICH GEBISSEN! Eine TOPFPFLANZE!", 5.0)
		return
	gegossen[id] = 1
	g.audio.play("schlupp", -8.0, 0.8)
	match id:
		"geranie": g.bubble(g.filch, "Trink. Und kau nicht dabei.", 2.4, 2.25)
		"schote":
			g.audio.play("lachen0", -10.0, 1.5)
			g.bubble(schoten, "Hihihihi!", 2.0, 0.9)
			g.bubble(g.filch, "Da gibt's nichts zu lachen.", 2.4, 2.25)
		"tentakula": g.bubble(g.filch, "Brav. Ich bin ein Baum. Ein langweiliger, alter Baum.", 2.8, 2.25)
		"leucht":
			g.bubble(g.filch, "… Oh. … HÜBSCH ist hier trotzdem nicht erlaubt.", 2.8, 2.25)
			var tw := create_tween()
			tw.tween_property(leucht_l, "light_energy", 1.4, 1.2)
	if gegossen.size() == 4:
		_kanne_weg()
	_stand()

func _biss(s: String, weh: float) -> void:
	bisse += 1
	g.hurt(weh, "Gebissen! −1 Sickel")
	g.bubble(g.filch, s, 2.6, 2.25)

# ---------------- Hüpfknollen ----------------
func _knolle(i: int) -> void:
	var p: Vector3 = [Vector3(1.0, 0, -2.0), Vector3(4.2, 0, 2.1), Vector3(-1.6, 0, 2.6), Vector3(5.6, 0, -2.4)][i]
	var n := HdProps.make("Huepfknolle", M0 + p, randf() * TAU, { "scale": 1.25 })
	add_child(n)
	var k := { "n": n, "p": p, "z": p, "von": p, "t": randf() * 0.4, "dauer": 0.42, "weg": false }
	knollen.append(k)
	its.append(g.add_interact({ "pos": func(): return M0 + k.p if not k.weg else Vector3(0, -999, 0), "r": 0.95, "who": "any", "extra": true, "immer": true, "rang": -0.8, "label": "Hüpfknolle schnappen", "sound": "quietsch", "cond": func(): return not k.weg, "on_done": func():
		if k.weg:
			return
		k.weg = true
		(k.n as Node3D).queue_free()
		gefangen += 1
		_los()
		if g.active == g.filch:
			g.bubble(g.filch, ["HAB DICH! Du ZWIEBEL!", "Zappel nicht. Ich hab schon Erstklässler gefangen, die waren schneller.", "Zurück in den Topf. Und zwar mit den Füßen nach UNTEN.", "Vier. Alle vier. Suppe wär einfacher."][mini(gefangen - 1, 3)], 2.6, 2.25)
		_stand() }))

func _frei(p: Vector3) -> bool:
	if absf(p.x) > 6.9 or p.z > 3.6 or p.z < -3.3:
		return false
	if absf(p.z) < 0.75 and p.x > -1.6 and p.x < 5.9:                 # Tische in der Mitte und die Geranie
		return false
	if absf(p.x - TROG.x) < 1.35 and absf(p.z - TROG.z) < 1.1:
		return false
	return not (p.x < -5.8 and p.z < -2.7) and not (p.x > 6.4 and p.z < 0.0)

func _huepf(k: Dictionary, dt: float) -> void:
	k.t = float(k.t) + dt
	var f := clampf(float(k.t) / float(k.dauer), 0.0, 1.0)
	k.p = (k.von as Vector3).lerp(k.z, f)
	(k.n as Node3D).global_position = M0 + (k.p as Vector3) + Vector3(0, 0.30 * sin(PI * f), 0)
	(k.n as Node3D).scale.y = 1.25 * (1.0 - 0.22 * maxf(0.0, 1.0 - 8.0 * minf(f, 1.0 - f)))
	if float(k.t) < float(k.dauer) + float(k.get("pause", 0.1)):
		return
	k.von = k.p
	k.t = 0.0
	var wer: Vector3 = g.active.global_position - M0
	var ab: Vector3 = (k.p as Vector3) - wer
	ab.y = 0.0
	var nah := ab.length()
	var bestes: Vector3 = k.p
	var wert := -99.0
	for i in 9:
		var w := randf() * TAU
		var q: Vector3 = (k.p as Vector3) + Vector3(sin(w), 0, cos(w)) * (0.72 if nah < 2.4 else 0.4)
		if not _frei(q):
			continue
		var gut := (q - wer).length() * (1.0 if nah < 2.4 else 0.0) + randf() * 0.5
		if gut > wert:
			wert = gut
			bestes = q
	k.z = bestes
	k.pause = 0.10 if nah < 2.4 else randf_range(0.4, 1.4)
	var d: Vector3 = (k.z as Vector3) - (k.p as Vector3)
	if d.length() > 0.05:
		(k.n as Node3D).rotation.y = atan2(d.x, d.z)

# ---------------- Teufelsschlinge ----------------
func _ranke(a: Dictionary) -> void:
	var an_: Vector3 = a.anker
	var sp: Vector3 = a.spitze
	var fl := Vector2(sp.x - an_.x, sp.z - an_.z).length()
	var m: ShaderMaterial = a.m
	m.set_shader_parameter("a", an_ - Vector3(0, 0.15, 0))
	m.set_shader_parameter("b", an_ + Vector3((sp.x - an_.x) * 0.12, 0.55 + 0.16 * fl, (sp.z - an_.z) * 0.12))
	m.set_shader_parameter("c", Vector3(lerpf(an_.x, sp.x, 0.55), 0.10, lerpf(an_.z, sp.z, 0.55)))
	m.set_shader_parameter("d", sp + Vector3(0, 0.03, 0))
	m.set_shader_parameter("hell", a.hell)
	(a.mi as MeshInstance3D).visible = float(a.lang) > 0.03

func _licht_trifft(p: Vector3) -> bool:           # leuchtet Filchs Laterne dorthin?
	if g.filch.lantern_mode != 0:
		return false
	var d: Vector3 = p - (g.filch.global_position - M0)
	d.y = 0.0
	if g.filch.carried != null:
		return d.length() < 0.7
	var vor := Vector3(sin(g.filch.model.rotation.y), 0, cos(g.filch.model.rotation.y))
	return d.length() < 1.2 or (d.length() < 3.4 and vor.dot(d.normalized()) > 0.55)

func _stutzen(a: Dictionary) -> void:
	if a.ab:
		return
	a.ab = true
	_los()
	g.audio.play("schlupp", -5.0, 0.7)
	g.bubble(g.filch, ["Schnipp. Haare schneiden kann ich auch.", "Und DU gehst mir nicht mehr an die Wade.", "Licht aus, Hand am Hals. Licht an, brav. Kenn ich von Schülern.", "Vier Stück. Wie viele ARME hat das Ding?!", "So. Jetzt sieht's aus wie Efeu. Mit Hintergedanken."][clampi(_ab() - 1, 0, 4)], 2.8, 2.25)
	_stand()

func _schlinge(dt: float) -> void:
	var f: Vector3 = g.filch.global_position - M0
	var jagt: bool = da() and not fertig() and g.active == g.filch and not g.ui.dialog_active and not g.control_lock
	var haelt := false
	for a in arme:
		var ziel: Vector3 = a.ruhe
		var tempo := 0.5
		var hell := false
		if a.ab:
			ziel = a.anker
			tempo = 2.6
		else:
			a.warte = maxf(0.0, float(a.warte) - dt)
			for q in [0.55, 0.8, 1.0]:
				if _licht_trifft((a.anker as Vector3).lerp(a.spitze, q)):
					hell = true
			var reich := Vector2(f.x - TROG.x, f.z - TROG.z).length()
			if hell or float(a.warte) > 0.0:
				ziel = a.anker
				tempo = 2.4 if hell else 1.4
			elif jagt and reich < 5.2:
				ziel = Vector3(f.x, 0.05, f.z)
				tempo = 0.95 * g.schwer(0.75, 1.3)
		a.hell = move_toward(a.hell, 1.0 if hell else 0.0, dt * 3.0)
		var sp: Vector3 = a.spitze
		sp = sp.move_toward(Vector3(ziel.x, sp.y, ziel.z), tempo * dt)
		var rest := Vector2(sp.x - a.anker.x, sp.z - a.anker.z).length()
		a.lang = clampf(rest / 1.6, 0.0, 1.0)
		sp.y = lerpf(0.62, 0.05, clampf(rest / 0.9, 0.0, 1.0))
		a.spitze = sp
		(a.m as ShaderMaterial).set_shader_parameter("lang", clampf(0.12 + float(a.lang), 0.0, 1.0) if not a.ab else a.lang)
		_ranke(a)
		if hell and randf() < dt * 1.2:
			g.audio.play("zischen", -18.0, randf_range(1.2, 1.5))
		if not a.ab and jagt and not hell and float(a.warte) <= 0.0 and Vector2(sp.x - f.x, sp.z - f.z).length() < 0.32:
			haelt = true
			var zug: Vector3 = (a.anker as Vector3) - f
			zug.y = 0.0
			if zug.length() > 1.3:
				g.filch.move_and_collide(zug.normalized() * 1.25 * dt)
	if haelt:
		if fessel <= 0.0:
			g.audio.play("quietsch", -10.0, 0.6)
			g.ui.toast("Sie hat dich! Laterne an und umdrehen!", 1.8)
		fessel += dt
		if fessel > 2.6:
			fessel = 0.0
			for a in arme:
				a.warte = 5.0
			_biss(["FINGER WEG! Du hast ja gar keine! WAS IST DAS?!", "Mein BEIN! Das brauch ich noch!", "Loslassen! Ich bin kein SPALIER!"].pick_random(), 6.0)
	else:
		fessel = maxf(0.0, fessel - dt)

# ---------------- Alles zusammen ----------------
func _process(dt: float) -> void:
	if g == null or himmel == null or g.state != "play" or an.zone_of(g.active.global_position) != "glas":
		return
	t += dt
	var f: Vector3 = g.active.global_position - M0
	_schlinge(dt)
	for k in knollen:
		if not k.weg:
			_huepf(k, dt)
	# Geranie: dreht sich mit, reißt das Maul auf, klappt es zu
	var d := f - GERANIE
	d.y = 0.0
	var wach := d.length() < 2.3 and not gegossen.has("geranie")
	maul_t += dt
	var takt := fmod(maul_t, 2.6)
	var soll := (1.0 if takt < 1.1 else 0.0) if wach else 0.12 + 0.10 * sin(t * 1.1)
	if wach and takt >= 1.1 and takt - dt < 1.1:
		g.audio.play("clank", -14.0, 1.7)
	maul = move_toward(maul, soll, dt * (3.0 if soll > maul else 9.0))
	var yaw := atan2(d.x, d.z) if wach else 0.4 * sin(t * 0.4)
	for m in [maul_o, maul_u]:
		m.rotation.y = lerp_angle(m.rotation.y, yaw, 1.0 - exp(-5.0 * dt))
	maul_o.rotation.x = -0.75 * maul
	maul_u.rotation.x = 0.45 * maul
	# Kicherschoten schütteln sich, wenn jemand nah ist
	var nah := (f - Vector3(SCHOTE.x, 0, SCHOTE.z)).length() < 1.6
	schoten.rotation.z = (0.07 if nah else 0.015) * sin(t * (17.0 if nah else 1.4))
	# Tentakula: schlägt nach allem, was nicht schleicht
	var td := f - TENTAKULA
	td.y = 0.0
	tenta.rotation.z = 0.03 * sin(t * 0.9)
	schlag = maxf(0.0, schlag - dt)
	var ts := 1.0 + 0.10 * maxf(0.0, schlag - 2.2) / 0.8
	tenta.scale = Vector3(1.35 * ts, 1.35 / ts, 1.35 * ts)
	if g.active == g.filch and td.length() < 1.75 and schlag <= 0.0 and not gegossen.has("tentakula") and not fertig() and da() and not g.filch.sneaking and Vector2(g.filch.velocity.x, g.filch.velocity.z).length() > 0.4 and not g.ui.dialog_active:
		schlag = 3.0
		g.audio.play("whoosh", -6.0, 1.2)
		_biss("AU! Mit STACHELN! Die hat's auf den Hintern abgesehen!", 6.0)

func _stand() -> void:
	if gegossen.size() < 4 or gefangen < 4 or _ab() < arme.size():
		g.ui.toast("Gegossen: %d von 4 · Hüpfknollen: %d von 4 · Ranken: %d von 5" % [gegossen.size(), gefangen, _ab()], 1.8)
		return
	arbeit = false
	g.day_done["glas3"] = 1
	var n := int(g.ruf.wege.get("glas_n", 0)) + 1
	g.ruf.wege["glas_n"] = n
	g.audio.play("success")
	await g.wait(1.6)
	if bisse == 0:
		await g.say([["filch", "Fertig. Alles nass, was nass sein soll. Alles kurz, was kurz sein soll. Und ich hab noch alle Finger."]])
		g.erfolge.gib("glas3")
	else:
		await g.say([["filch", ["Ein Loch im Ärmel. Das zieh ich der Geranie vom Dünger ab.", "Zwei Bisse. In der Winkelgasse zahlt man für so was Eintritt.", "Pflanzen! Die Leute stellen sich das FREIWILLIG ins Haus!"][mini(bisse - 1, 2)]]])
	g.add_sickel(maxi(3, 10 - bisse), "Gewächshaus versorgt")
	g.add_ansehen(1.5, "Professor Sprout schickt einen Kürbis. Er schnarcht")
	g.autosave()
