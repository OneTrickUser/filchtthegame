# Eulerei von innen (freie Zeit, ab Jahr 1): runder Turmraum über den Ländereien, zweiundzwanzig Eulen, die einem alle nachsehen.
# Nebenjob „Eulerei ausmisten“ (täglich): fünf Misthaufen wegschaufeln, drei Näpfe füllen. Währenddessen zielen die Eulen: Schatten am Boden = weg da!
# Sammelaufgabe „Verirrte Post“ (einmalig): eine Kiste mit zehn Briefen, die nie angekommen sind. Filch stellt sie im ganzen Schloss zu. Ganz unten klebt noch einer.
class_name Eulerei
extends Node3D

const Y0 := Annex.Y0
const M0 := Vector3(391.0, Y0, -14.0)                    # Mitte des Turmraums
const REIN := Vector3(391.0, Y0, -10.3)
const AUSSEN := Vector3(-54.4, Grounds.Y, -31.8)          # vor der Tür des Turms auf den Ländereien
const R := 5.2
const KISTE := Vector3(-2.75, 0.0, 3.35)
const STANGEN := [[3.05, Vector2(-4.41, -3.03), Vector2(-1.42, 5.16)], [3.05, Vector2(1.42, -5.16), Vector2(4.41, 3.03)], [4.25, Vector2(-5.17, 1.39), Vector2(4.68, 2.58)],
	[4.25, Vector2(-4.68, -2.58), Vector2(5.17, -1.39)], [5.45, Vector2(-2.34, 4.81), Vector2(3.95, -3.61)], [5.45, Vector2(-3.95, 3.61), Vector2(2.34, -4.81)]]
const ARTEN := [["Eule_Kauz", 0.95], ["Eule_Schleier", 0.88], ["Eule_Schnee", 1.25], ["Eule_Uhu", 1.45]]
const HAUFEN := [Vector3(-2.3, 0, -1.9), Vector3(1.9, 0, -2.6), Vector3(3.1, 0, 0.7), Vector3(0.2, 0, 0.5), Vector3(-3.3, 0, 0.9)]
const NAEPFE := [Vector3(-4.25, 0, -1.2), Vector3(0.3, 0, -4.4), Vector3(4.3, 0, -1.1)]

# Kennung, Anschrift, Poststempel, Hinweis fürs Notizbuch
const POST := [
	["myrte", "An Myrte, Mädchenklo, hintere Kabine", "1943", "Das Mädchenklo im ersten Stock. Man hört sie."],
	["mond", "An den Mond, ganz oben", "1971", "Näher als auf dem Astronomieturm komme ich nicht ran."],
	["dumbledore", "An A. Dumbledore, Gryffindor", "1895", "Er wohnt nicht mehr im Schlafsaal. Er hat jetzt ein Büro."],
	["kueche", "An die Küche, von Tisch vier", "1958", "Hinter dem Obstbild unten im Treppenhaus. Birne kitzeln."],
	["krake", "An das Vieh im See", "1983", "Am besten vom Steg am Bootshaus. Mit Abstand."],
	["snape", "An S. Snape, Kerker", "1978", "Seine Vorratskammer im Kerker. Wenn er nicht drin ist."],
	["dame", "An die fette Dame, großer Rahmen", "1820", "Treppenhaus, vierter Absatz, Südgalerie."],
	["ruestung", "An die Rüstung im Korridor, vorne links", "1702", "Der Korridor im Erdgeschoss, die erste gleich beim Hof."],
	["hagrid", "An Rubeus Hagrid, Hütte", "1965", "Die Hütte bei den Kürbissen."],
	["weide", "An den Baum, der mich geschlagen hat", "1974", "Davon haben wir hier genau einen."],
]

var g
var fr
var an: Annex
var arbeit := false
var treffer := 0
var n_haufen := 0
var n_napf := 0
var kram: Array = []
var its: Array = []
var post_its: Array = []
var eulen: Array = []             # { art, i, p, yaw, kopf, ziel, warte }
var mm_kopf := {}
var klecksliste: Array = []
var schuss := 3.0
var himmel: ShaderMaterial
var sonne: SpotLight3D
var schaufel: Node3D

# ---------------- fester Teil ----------------
static func raum(a: Annex) -> void:
	var c := Vector3(M0.x, 0, M0.z)
	a.pr("Eulerei_Innen", c)
	a.pr("Eulerei_Balken", c)
	a.solid(c.x - 6.2, c.x + 6.2, c.z - 6.2, c.z + 6.2, -0.5, 0.0, null)
	for i in 40:                               # runde Wand aus Kästen
		var w := TAU * i / 40.0
		var p := c + Vector3(sin(w), 0, cos(w)) * 5.86
		a.solid(p.x - 0.48, p.x + 0.48, p.z - 0.48, p.z + 0.48, 0.0, 7.4, null)
	a.raumlicht("eulerei", Color(0.40, 0.42, 0.46), 0.95, [[c + Vector3(0, 4.6, 0.0), 1.5, 9.0, Color(0.95, 0.93, 0.88)], [c + Vector3(0, 1.9, 3.2), 0.9, 5.5, Color(1.0, 0.80, 0.55)]])
	a.door_mesh(c + Vector3(0, 0, R - 0.02), PI, 1.3, 2.3, "buero")
	a.sign_text("Ländereien", c + Vector3(0, 2.95, R - 0.1), PI, 22)
	a.torch(c + Vector3(-1.75, 2.1, 4.72), true)
	a.torch(c + Vector3(1.75, 2.1, 4.72), false)
	a.pr("Postkiste", c + KISTE, 0.68)
	a.solid(c.x + KISTE.x - 0.42, c.x + KISTE.x + 0.42, c.z + KISTE.z - 0.38, c.z + KISTE.z + 0.38, 0.0, 0.42, null)
	a.sign_text("Unzustellbar", c + Vector3(-3.05, 1.35, 4.02), PI - 0.65, 16)
	for i in NAEPFE.size():
		a.pr("Futternapf", c + NAEPFE[i], i * 1.1)
	a.pr("Strohballen", c + Vector3(3.35, 0, 3.0), 0.9) if HdProps.has("Strohballen") else null
	a.solid(c.x + 2.95, c.x + 3.75, c.z + 2.6, c.z + 3.4, 0.0, 0.5, null)
	a.labels.append(["Eulerei", Vector2(c.x, c.z), 12, 0.0, "eulerei"])

static func tueren(a: Annex) -> void:
	a.add_door(AUSSEN, "Eulerei (Nase zu)", REIN, PI)
	a.add_door(Vector3(M0.x, Y0, M0.z + 4.55), "Hinaus auf die Ländereien", AUSSEN + Vector3(0.7, 0, 0.7), PI / 4)

const HIMMEL := "shader_type spatial;\nrender_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;\nuniform vec3 oben = vec3(0.30, 0.50, 0.80);\nuniform vec3 unten = vec3(0.80, 0.87, 0.92);\nuniform vec3 berg = vec3(0.16, 0.22, 0.20);\nvarying vec3 p;\nvoid vertex(){ p = VERTEX; }\nvoid fragment(){ float a = atan(p.x, p.z); float h = clamp((p.y + 3.5) / 7.0, 0.0, 1.0); float k = 0.42 + 0.05 * sin(a * 5.0) + 0.035 * sin(a * 11.0 + 1.0) + 0.012 * sin(a * 31.0); float k2 = 0.36 + 0.04 * sin(a * 7.0 + 2.0) + 0.01 * sin(a * 43.0); vec3 c = mix(unten, oben, smoothstep(0.38, 0.95, h)); float w = smoothstep(0.0, 0.9, sin(a * 3.0 + h * 9.0) * sin(a * 7.0 - h * 14.0 + 1.7)); c = mix(c, mix(c, vec3(1.0), 0.55), w * 0.5 * step(k, h)); c = mix(mix(berg, unten, 0.45), c, smoothstep(k - 0.004, k + 0.004, h)); c = mix(berg, c, smoothstep(k2 - 0.004, k2 + 0.004, h)); ALBEDO = c; }"

func setup(game, f) -> void:
	g = game
	fr = f
	an = f.annex
	name = "Eulerei"
	if an == null:
		return
	# Himmel hinter den Bögen
	himmel = ShaderMaterial.new()
	himmel.shader = Shader.new()
	himmel.shader.code = HIMMEL
	var z := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 8.5
	cy.bottom_radius = 8.5
	cy.height = 7.0
	cy.cap_top = false
	cy.cap_bottom = false
	z.mesh = cy
	z.material_override = himmel
	z.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.position = M0 + Vector3(0, 3.4, 0)
	add_child(z)
	sonne = SpotLight3D.new()
	sonne.position = M0 + Vector3(-3.4, 6.4, -6.0)
	add_child(sonne)
	sonne.look_at_from_position(sonne.position, M0 + Vector3(0.6, 0, 1.0))
	sonne.spot_range = 14.0
	sonne.spot_angle = 34.0
	sonne.shadow_enabled = true
	# Eulen auf den Balken; der Kopf ist ein eigenes Teil und dreht sich mit
	var r := RandomNumberGenerator.new()
	r.seed = 4711
	var xf := {}
	for s in STANGEN.size():
		var st: Array = STANGEN[s]
		var teil: Array = [0.17, 0.33, 0.50, 0.68, 0.84] if s < 2 else ([0.14, 0.30, 0.55, 0.80] if s < 4 else [0.25, 0.75])
		for t: float in teil:
			var q: Vector2 = (st[1] as Vector2).lerp(st[2], t + r.randf_range(-0.03, 0.03))
			var art := r.randi() % 4 if eulen.size() > 3 else eulen.size()
			var quer := (st[2] as Vector2 - st[1] as Vector2).normalized()
			var yaw := atan2(quer.y, -quer.x)                      # quer zum Balken, Gesicht zur Mitte
			if Vector2(sin(yaw), cos(yaw)).dot(-q) < 0.0:
				yaw += PI
			yaw += r.randf_range(-0.35, 0.35)
			var a: String = ARTEN[art][0]
			var k: float = float(ARTEN[art][1]) * r.randf_range(0.92, 1.08)
			var p := M0 + Vector3(q.x, float(st[0]) + 0.055, q.y)
			if not xf.has(a):
				xf[a] = []
			eulen.append({ "art": a, "i": xf[a].size(), "p": p, "yaw": yaw, "k": k, "kopf": 0.0, "warte": r.randf() * 0.7, "neig": 0.0 })
			xf[a].append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * k), p))
	for a in xf:
		HdProps.viele(self, a, xf[a])
		mm_kopf[a] = HdProps.viele(self, "%s_Kopf" % a, xf[a])
	_licht()
	_federn()

func _federn() -> void:                    # einzelne Flaumfedern schweben herunter
	var pa := GPUParticles3D.new()
	pa.amount = 16
	pa.lifetime = 14.0
	pa.preprocess = 10.0
	pa.position = M0 + Vector3(0, 5.6, 0)
	pa.visibility_aabb = AABB(Vector3(-5, -6, -5), Vector3(10, 8, 10))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(3.2, 0.4, 3.2)
	pm.gravity = Vector3(0, -0.02, 0)
	pm.initial_velocity_min = 0.25
	pm.initial_velocity_max = 0.4
	pm.direction = Vector3.DOWN
	pm.spread = 25.0
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = -40.0
	pm.angular_velocity_max = 40.0
	pa.process_material = pm
	var qu := QuadMesh.new()
	qu.size = Vector2(0.025, 0.07)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.92, 0.90, 0.84)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	qu.material = m
	pa.draw_pass_1 = qu
	add_child(pa)

func _licht() -> void:
	if himmel == null:
		return
	var nacht: bool = g.dark_level
	himmel.set_shader_parameter("oben", Vector3(0.010, 0.015, 0.045) if nacht else Vector3(0.24, 0.42, 0.72))
	himmel.set_shader_parameter("unten", Vector3(0.035, 0.05, 0.10) if nacht else Vector3(0.72, 0.80, 0.86))
	himmel.set_shader_parameter("berg", Vector3(0.006, 0.010, 0.016) if nacht else Vector3(0.10, 0.15, 0.12))
	sonne.light_color = Color(0.55, 0.68, 1.0) if nacht else Color(1.0, 0.90, 0.72)
	sonne.light_energy = 1.6 if nacht else 6.0

# ---------------- Notizbuch ----------------
func da() -> bool:
	return an != null and int(g.chapter) >= 3 and int(g.chapter) <= 10

func fertig() -> bool:
	return g.day_done.has("eulen")

func buch() -> Dictionary:                 # Stand der verirrten Post (liegt im Spielstand)
	if not g.ruf.wege.has("post"):
		g.ruf.wege["post"] = { "an": 0, "weg": [], "ende": 0 }
	return g.ruf.wege["post"]

func _kann(id: String) -> bool:            # manche Empfänger gibt es nicht in jedem Jahr
	if id == "kueche":
		return int(g.chapter) >= 4
	return id != "dumbledore" or Zeit.leiter(int(g.chapter)) == "g_dumbledore"

func liste() -> Array:
	if not da():
		return []
	var s := ""
	if arbeit:
		s = "\nMisthaufen: %d von %d · Näpfe: %d von %d · Getroffen: %d-mal." % [n_haufen, HAUFEN.size(), n_napf, NAEPFE.size(), treffer]
	var l := [{ "id": "eulen", "title": "Eulerei ausmisten", "area": "grounds", "status": "done" if fertig() else ("zu" if g.dark_level else "open"), "pay": "8 Sickel (täglich), jeder Treffer kostet einen",
		"desc": "Der Turm im Nordwesten der Ländereien. Fünf Misthaufen wegschaufeln, drei Futternäpfe füllen. Die Eulen sitzen oben und ZIELEN: Wenn ein Schatten auf dem Boden erscheint, zur Seite! Unter den Augen von Mrs. Norris traut sich keine." + s, "spawn": Callable() }]
	var b := buch()
	if int(b.an) == 1:
		var z := ""
		for e in POST:
			var ok: bool = (b.weg as Array).has(e[0])
			z += "\n" + ("[color=#5a7a3a]✓ %s[/color]" % e[1] if ok else "• [b]%s[/b] (%s)\n   [i]%s[/i]" % [e[1], e[2], e[3] if _kann(e[0]) else "Geht gerade nicht. Vielleicht später im Jahr."])
		if (b.weg as Array).size() >= POST.size():
			z = "\nAlle zehn Briefe sind da, wo sie hingehören." + ("\nGanz unten in der Kiste klebt noch einer." if int(b.ende) == 0 else ("\nEin letzter Brief: [b]An die Schule Hogwarts[/b]. Der Schulleiter sollte ihn bekommen." if int(b.ende) == 1 else ""))
		l.append({ "id": "post", "title": "Verirrte Post (%d von %d)" % [(b.weg as Array).size(), POST.size()], "area": "castle", "status": "done" if int(b.ende) >= 2 else "open", "pay": "3 Sickel Nachporto je Brief, und etwas Unbezahlbares",
			"desc": "Zehn Briefe, die nie angekommen sind. Manche warten seit Jahrhunderten. Hingehen, zustellen, Nachporto kassieren." + z, "spawn": Callable() })
	return l

# ---------------- Tag ----------------
func spawn() -> void:
	_weg()
	if not da() or himmel == null:
		return
	_licht()
	var heute: bool = not fertig() and not g.dark_level
	for i in HAUFEN.size():
		if heute:
			_haufen(i)
	for i in NAEPFE.size():
		if heute:
			_napf(i)
		else:
			_keks(i)
	schaufel = HdProps.make("Mistschaufel", M0 + Vector3(2.35, 0.03, 4.28), PI)
	schaufel.rotation.x = 0.16
	add_child(schaufel)
	kram.append(schaufel)
	its.append(g.add_interact({ "pos": M0 + Vector3(KISTE.x * 0.84, 0, KISTE.z * 0.80), "r": 1.35, "who": "filch", "extra": true, "immer": true, "sound": "paper", "on_done": _kiste, "cond": func(): return not g.ui.dialog_active and _kiste_text() != "",
		"label": _kiste_text }))
	_zustellen()

func _weg() -> void:
	arbeit = false
	treffer = 0
	n_haufen = 0
	n_napf = 0
	for i in its + post_its:
		g.remove_interact(i)
	its.clear()
	post_its.clear()
	for k in kram + klecksliste:
		if is_instance_valid(k):
			k.queue_free()
	kram.clear()
	klecksliste.clear()

func _keks(i: int) -> void:
	var o := HdProps.make("Eulenkekse", M0 + NAEPFE[i], i * 1.7)
	add_child(o)
	kram.append(o)

func _haufen(i: int) -> void:
	var o := HdProps.make("Eulenmist_A" if i % 2 == 0 else "Eulenmist_B", M0 + HAUFEN[i], i * 1.3, { "scale": 1.0 + 0.12 * (i % 3) })
	add_child(o)
	kram.append(o)
	its.append(g.add_interact({ "pos": M0 + HAUFEN[i], "r": 1.35, "who": "filch", "extra": true, "hold": 1.3, "anim": "mop", "sound": "mop", "label": "Mist wegschaufeln", "on_done": func():
		o.queue_free()
		n_haufen += 1
		_los()
		g.bubble(g.filch, ["Das ist kein Mist. Das ist eine SCHICHT.", "Da ist ja ein Fußboden drunter!", "Gewölle. Mit Schwänzchen. Reizend.", "Und DAS war mal ein Brief an den Minister.", "Hundert Eulen. Und keine einzige kennt ein KLO."][mini(n_haufen - 1, 4)], 2.6, 2.25)
		_stand() }))

func _napf(i: int) -> void:
	var p: Vector3 = NAEPFE[i]
	its.append(g.add_interact({ "pos": M0 + p * 0.86, "r": 1.2, "who": "filch", "extra": true, "hold": 0.8, "sound": "klirr0", "label": "Eulenkekse nachfüllen", "on_done": func():
		_keks(i)
		n_napf += 1
		_los()
		g.bubble(g.filch, ["Hier. Fresst. Und zielt woanders hin.", "Vorne rein. Hinten auf MICH.", "Sieben Sorten Keks. Ich krieg eine Sorte Brot."][mini(n_napf - 1, 2)], 2.6, 2.25)
		_stand() }))

func _los() -> void:
	if arbeit:
		return
	arbeit = true
	schuss = 1.8
	if not g.ruf.wege.has("eulen_n"):
		g.ui.tip("Oben wird [b]gezielt[/b]! Siehst du einen [b]Schatten[/b] auf dem Boden, geh zur Seite. Jeder Treffer kostet einen Sickel.", 5.0)

func _stand() -> void:
	if n_haufen < HAUFEN.size() or n_napf < NAEPFE.size():
		g.ui.toast("Misthaufen: %d von %d · Näpfe: %d von %d" % [n_haufen, HAUFEN.size(), n_napf, NAEPFE.size()], 1.6)
		return
	arbeit = false
	g.day_done["eulen"] = 1
	var n := int(g.ruf.wege.get("eulen_n", 0)) + 1
	g.ruf.wege["eulen_n"] = n
	g.audio.play("success")
	await g.wait(1.4)
	if treffer == 0:
		await g.say([["filch", "Fertig. Und KEIN einziger Treffer."], ["erzaehler", "Hundert Eulen sehen sehr enttäuscht aus."]])
	else:
		await g.say([["filch", ["Der war neu, der Mantel. 1974 war der neu!", "Fertig. Ich rieche wie ein Briefkasten.", "Das zählen die. Ich seh doch, dass die das ZÄHLEN!"][mini(treffer - 1, 2)]]])
	g.add_sickel(maxi(2, 8 - treffer), "Eulerei ausgemistet")
	g.add_ansehen(1.0, "Die Post kommt wieder pünktlich")
	if n == 1 and int(buch().an) == 0:
		g.ui.toast("Neben der Tür steht eine Kiste: „Unzustellbar“.", 3.0)
	g.autosave()

# ---------------- Die Eulen ----------------
func _process(dt: float) -> void:
	if g == null or himmel == null or eulen.is_empty() or g.state != "play" or an.zone_of(g.active.global_position) != "eulerei":
		return
	var wer: Vector3 = g.active.global_position + Vector3.UP * (1.6 if g.active == g.filch else 0.3)
	for e in eulen:
		var d: Vector3 = wer - (e.p as Vector3)
		var soll := clampf(wrapf(atan2(d.x, d.z) - float(e.yaw), -PI, PI), -2.7, 2.7)
		e.warte = float(e.warte) - dt
		if e.warte <= 0.0 and absf(soll - float(e.kopf)) > 0.10:
			var schritt := 5.5 * dt                        # ruckartig, wie echte Eulen
			e.kopf = move_toward(e.kopf, soll, schritt)
			if absf(soll - float(e.kopf)) < 0.02:
				e.warte = randf_range(0.15, 0.8)
		e.neig = lerpf(e.neig, clampf(-d.y / maxf(1.0, Vector2(d.x, d.z).length()) * 0.30, 0.0, 0.45), 1.0 - exp(-3.0 * dt))
		var b := Basis(Vector3.UP, float(e.yaw) + float(e.kopf))
		var hals := Vector3(0, 0.33, 0)                     # nickt um den Halsansatz
		var q := b * Basis(Vector3.RIGHT, float(e.neig))
		(mm_kopf[e.art] as MultiMeshInstance3D).multimesh.set_instance_transform(e.i, Transform3D(q.scaled(Vector3.ONE * float(e.k)), (e.p as Vector3) + (hals - q * hals) * float(e.k)))
	if not arbeit or g.active != g.filch or g.ui.dialog_active or g.control_lock:
		return
	if is_instance_valid(g.cat) and g.cat.global_position.distance_to(M0) < 5.5 and g.cat.global_position.distance_to(g.filch.global_position) < 1.1:
		return                                            # Mrs. Norris sitzt dicht dabei und schaut hinauf
	schuss -= dt
	if schuss <= 0.0:
		schuss = randf_range(2.6, 4.6) * g.schwer(1.35, 0.75)
		_zielen()

func _zielen() -> void:
	var vor: Vector3 = g.filch.velocity if "velocity" in g.filch else Vector3.ZERO
	var p: Vector3 = g.filch.global_position + Vector3(vor.x, 0, vor.z) * 0.35
	var ab := Vector2(p.x - M0.x, p.z - M0.z).limit_length(4.6)
	p = Vector3(M0.x + ab.x, Y0, M0.z + ab.y)
	var oben: Dictionary = eulen[0]
	for e in eulen:
		if Vector2(e.p.x - p.x, e.p.z - p.z).length() < Vector2(oben.p.x - p.x, oben.p.z - p.z).length():
			oben = e
	var s := MeshInstance3D.new()
	var qu := QuadMesh.new()
	qu.size = Vector2(1.0, 1.0)
	qu.orientation = PlaneMesh.FACE_Y
	s.mesh = qu
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "shader_type spatial;\nrender_mode unshaded, shadows_disabled, depth_draw_never;\nuniform float k = 0.0;\nvoid fragment(){ float d = length(UV - 0.5) * 2.0; ALBEDO = vec3(0.02, 0.015, 0.01); ALPHA = (1.0 - smoothstep(0.55, 1.0, d)) * (0.25 + 0.55 * k); }"
	s.material_override = m
	add_child(s)
	s.global_position = p + Vector3.UP * 0.02
	s.scale = Vector3.ONE * 1.7
	kram.append(s)
	g.audio.play("eule", -8.0, randf_range(0.85, 1.2))
	var tw := s.create_tween()
	tw.set_parallel(true)
	tw.tween_property(s, "scale", Vector3.ONE * 0.75, 1.05)
	tw.tween_method(func(k: float): m.set_shader_parameter("k", k), 0.0, 1.0, 1.05)
	await g.wait(0.72)
	if not is_instance_valid(s):
		return
	var tropf := MeshInstance3D.new()
	var ku := SphereMesh.new()
	ku.radius = 0.045
	ku.height = 0.15
	tropf.mesh = ku
	tropf.material_override = HdProps.material("Klecks_Frisch")
	add_child(tropf)
	kram.append(tropf)
	tropf.global_position = Vector3(p.x, (oben.p as Vector3).y, p.z)
	var ft := tropf.create_tween()
	ft.tween_property(tropf, "global_position:y", Y0 + 0.02, 0.36).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await g.wait(0.36)
	if is_instance_valid(s):
		s.queue_free()
	if not is_instance_valid(tropf):
		return
	tropf.queue_free()
	g.audio.play("schlupp", -7.0, randf_range(1.2, 1.5))
	var ist: Vector3 = g.filch.global_position
	if arbeit and Vector2(ist.x - p.x, ist.z - p.z).length() < 0.42:
		treffer += 1
		g.bubble(g.filch, ["AUF DEN HUT! Ich hab nicht mal einen HUT!", "Das war ABSICHT!", "WARM! Es ist WARM!", "Die Weiße war's! Ich hab's GESEHEN!", "Ich mach KISSEN aus euch!"][(treffer - 1) % 5], 2.4, 2.25)
		g.ui.toast("Getroffen! −1 Sickel", 1.4)
		return
	var kl := HdProps.make(["Eulenklecks_A", "Eulenklecks_B"][randi() % 2], p + Vector3(0, 0.004, 0), randf() * TAU, { "scale": randf_range(0.9, 1.5) })
	add_child(kl)
	klecksliste.append(kl)
	if klecksliste.size() > 14:
		var alt = klecksliste.pop_front()
		if is_instance_valid(alt):
			alt.queue_free()

# ---------------- Verirrte Post ----------------
func _kiste_text() -> String:
	var b := buch()
	if int(b.an) == 0:
		return "In die Kiste „Unzustellbar“ sehen"
	if (b.weg as Array).size() < POST.size():
		return "In der Kiste wühlen"
	return "Ganz unten klebt noch ein Brief" if int(b.ende) == 0 else ""

func _kiste() -> void:
	var b := buch()
	if int(b.an) == 0:
		await g.say([["erzaehler", "Eine Kiste voller Umschläge. Vergilbt, bekleckert, angenagt. Auf dem Deckel steht: „Unzustellbar. Später.“"], ["filch", "„Später“. Das Schild ist von 1702."],
			["filch", "Zehn davon kann man noch lesen. … Und auf jedem fehlt Porto. Nachporto. Drei Sickel. Zahlt der Empfänger."], ["filch", "Plötzlich interessiert mich Post."]])
		b.an = 1
		g.audio.play("paper")
		g.ui.tip("Zehn Briefe eingesteckt. Die Anschriften stehen im Notizbuch ([b]J[/b]) unter [b]Verirrte Post[/b].", 5.0)
		_zustellen()
		g.autosave()
		return
	if (b.weg as Array).size() < POST.size():
		await g.say([["filch", "Der Rest ist unlesbar. Oder angefressen. Erst die, die ich in der Tasche hab: noch %d." % (POST.size() - (b.weg as Array).size())]])
		return
	await _letzter()

func _ort(id: String):
	match id:
		"myrte": return Vector3(18.0, Y0, -17.2)
		"mond": return Sternwarte.ORT + Vector3(-2.6, 0, 1.2)
		"dumbledore": return Vector3(51.0, Y0 + 0.3, -5.5)
		"kueche": return Kueche.M0 + Vector3(-1.75, 0, 2.4)
		"krake": return Vector3(64.0, Grounds.Y, 74.4)
		"snape": return Vector3(-17.9, Y0, 12.75)
		"dame": return Haeuser.HAUS.g.vor
		"ruestung":
			var a: Dictionary = g.castle.data.armor[0]
			return Vector3(float(a.p[0]) - signf(float(a.p[0])) * 0.9, 0.0, float(a.p[2]))
		"hagrid": return Grounds.HUT_DOOR
		"weide": return Weide.ORT + Vector3(-10.4, 0, 0)
	return null

func _zustellen() -> void:
	for i in post_its:
		g.remove_interact(i)
	post_its.clear()
	var b := buch()
	if int(b.an) == 0:
		return
	for e in POST:
		if (b.weg as Array).has(e[0]) or not _kann(e[0]):
			continue
		var id: String = e[0]
		var p = _ort(id)
		if p == null:
			continue
		post_its.append(g.add_interact({ "pos": p, "r": 1.9 if id in ["weide", "krake", "hagrid"] else 1.6, "who": "filch", "extra": true, "immer": true, "rang": -1.0, "sound": "paper", "label": "Brief zustellen: „%s“" % e[1],
			"cond": func(): return not g.ui.dialog_active and g.frei(), "on_done": func(): await _brief(id) }))
	if int(b.ende) == 1 and _kann("dumbledore"):
		post_its.append(g.add_interact({ "pos": _ort("dumbledore"), "r": 1.6, "who": "filch", "extra": true, "immer": true, "rang": -1.0, "sound": "paper", "label": "Den letzten Brief abgeben", "cond": func(): return not g.ui.dialog_active and g.frei(), "on_done": _antwort }))

const SZENE := {
	"myrte": [["postbrief", "„Liebe Myrte. Das mit der Brille war gemein. Komm bitte wieder raus, es gibt Pudding. Olive Hornby.“"], ["filch", "Von 1943. Der Pudding ist weg."],
		["myrte", "Olive hat sich ENTSCHULDIGT? Und ich hab sie JAHRE lang verfolgt! Ich war bei der Hochzeit ihres Bruders! In der TORTE!"], ["myrte", "… Das war eigentlich ganz schön."], ["filch", "Drei Sickel Nachporto. Aus dem Abfluss nehm ich auch."]],
	"mond": [["postbrief", "„Lieber Mond. Könntest du diesen Monat bitte ausfallen? Nur ein einziges Mal. Ich habe am Samstag etwas vor. R. J. Lupin, 1. Klasse.“"], ["filch", "Wer schreibt denn dem MOND."],
		["erzaehler", "Filch legt den Brief auf die Brüstung. Ein Windstoß nimmt ihn mit. Nach oben."], ["filch", "… Zugestellt."]],
	"dumbledore": [["postbrief", "„Mahnung. Das Buch ‚Socken für Fortgeschrittene‘ ist seit zwei Wochen überfällig. Gebühr: ein Knut je Tag. Die Bibliothek, 1895.“"], ["filch", "Das sind sechsundneunzig Jahre. Fünfunddreißigtausend Knuts."],
		["dumbledore", "Einundsiebzig Galleonen. Das teuerste Paar Socken, das ich je gestrickt habe."], ["filch", "Soll ich's Madam Pince sagen?"], ["dumbledore", "Argus. Ich bitte Sie. Ich möchte noch ein wenig LEBEN."]],
	"kueche": [["postbrief", "„Liebe Küche. Danke für das Essen. Es sagt nie einer, aber es ist sehr gut. Besonders die Kartoffeln. Ein Erstklässler.“"], ["erzaehler", "Es wird sehr still. Dann weinen hundert Elfen. Gleichzeitig. In die Suppe."],
		["koch", "Der Brief wird GERAHMT, Sir! Und der Hausmeister kriegt Kartoffeln! Bis er STIRBT, Sir!"], ["filch", "Drei Sickel hätten gereicht."]],
	"krake": [["postbrief", "„Sehr geehrtes Vieh. Sie haben noch meinen linken Schuh, Größe 38. Ich bitte um Rückgabe. Hochachtungsvoll, B. Jorkins.“"], ["erzaehler", "Ein Fangarm kommt aus dem Wasser, nimmt den Brief und legt etwas Nasses auf den Steg."],
		["filch", "Ein Schuh. Es GEHT doch."], ["filch", "… Das ist der RECHTE!"]],
	"snape": [["postbrief", "„Probieren Sie Seidenglatts Zauberhaar! Gratisprobe für besonders schwierige Fälle.“"], ["filch", "„Für besonders schwierige Fälle.“"], ["erzaehler", "Filch stellt das Fläschchen ganz vorn ins Regal, zwischen zwei Gläser mit Augen."],
		["filch", "Nachporto hol ich mir bei Gelegenheit. In zehn Jahren. Wenn's gewirkt hat."]],
	"dame": [["postbrief", "„Teure! Eure Stimme zerspringt mir die Gläser und das Herz. Euer Ritter mit dem kleinen, dicken Pferd. Siebter Stock, links.“"], ["dame", "Ein BEWUNDERER! Den Satz mit dem Herz. Noch einmal."], ["filch", "Nein."],
		["dame", "Dann SINGE ich."], ["filch", "„EURE STIMME ZERSPRINGT MIR DIE GLÄSER UND DAS HERZ!“"], ["dame", "Aus Ihrem Mund klingt es wie eine Drohung. Herrlich."]],
	"ruestung": [["postbrief", "„Werter Herr. Euer linkes Knie liegt seit vierzig Jahren zur Abholung bereit. Schmiede zu Hogsmeade, 1702.“"], ["ruestung", "*klapper* … *quiiietsch*"], ["filch", "DESHALB humpelt der! Ich hab gedacht, das ist STIL."],
		["erzaehler", "Aus dem Helm fallen drei Sickel. Von 1688."]],
	"hagrid": [["postbrief", "„Ihr Antrag auf Haltung eines ‚kleinen, ganz lieben‘ Drachen wird abgelehnt. Zum einunddreißigsten Mal. Zaubereiministerium.“"], ["hagrid", "Einunddreißig? Dreißig hab ich gekriegt! Ich hab mich schon gewundert!"],
		["filch", "Und wo ist der Drache?"], ["hagrid", "Welcher Drache? Hier war nie'n Drache. … Wer hat was gesagt?"]],
	"weide": [["postbrief", "„Lieber Baum. Mama sagt, ich muss mich entschuldigen, weil ich dich angefasst habe. Es tut mir leid. Mein Auge ist wieder gut. D. Gudgeon.“"], ["erzaehler", "Die Weide hält einen Moment still. Dann nimmt sie Filch den Brief aus der Hand. Fast höflich."],
		["filch", "Siehst du? Man kann auch NEHMEN, ohne zu schlagen."], ["erzaehler", "Die Weide schlägt."]],
}

func _brief(id: String) -> void:
	var b := buch()
	if (b.weg as Array).has(id):
		return
	(b.weg as Array).append(id)
	await g.say(SZENE[id])
	g.add_sickel(3, "Nachporto")
	match id:
		"kueche": g.ruf.add("schueler", 1.0, "In der Küche hängt ein Brief im Goldrahmen")
		"mond", "myrte": g.ruf.add("schueler", 1.0, "Filch stellt Post zu. Sogar die von damals")
		"weide":
			if g.grounds != null and g.grounds.weide != null:
				g.audio.play("whoosh", -4.0, 0.7)
	var n := (b.weg as Array).size()
	if n < POST.size():
		g.ui.toast("Verirrte Post: %d von %d" % [n, POST.size()], 2.2)
	else:
		g.ui.toast("Alle zehn zugestellt. In der Kiste in der Eulerei liegt noch etwas.", 3.6)
	_zustellen()
	g.autosave()

func _letzter() -> void:
	var b := buch()
	await g.say([["erzaehler", "Ganz unten klebt ein letzter Umschlag am Holz. Kinderschrift. Nie geöffnet. „An die Schule Hogwarts.“"],
		["argus", "„Sehr geehrte Schule. Ich glaube, meine Eule hat sich verflogen. Ich bin schon elf. Ich warte jeden Tag am Fenster.“"],
		["argus", "„Zaubern kann ich noch nicht. Aber ich kann fegen. Falls Sie so jemanden brauchen. Hochachtungsvoll, Argus Filch.“"],
		["erzaehler", "Es ist sehr still in der Eulerei. Hundert Eulen sehen woandershin."], ["filch", "… Unzustellbar. Aha."]])
	var w: int = await g.choose("Der letzte Brief", ["Dem Schulleiter bringen. Post ist Post.", "Behalten. Der ist angekommen."], "Das Papier ist an den Ecken weich. Er hat ihn damals oft in der Hand gehabt.")
	if w < 0:
		return
	if w == 1:
		await g.say([["erzaehler", "Filch holt den Eingangsstempel aus der Manteltasche. Es klackt einmal."], ["filch", "Eingegangen. Bearbeitet. Bewerber wird genommen."], ["filch", "Dienstbeginn: 1973. … Hat halt gedauert."]])
		_ende()
		return
	b.ende = 1
	g.ui.tip("Ein Brief ist noch zuzustellen: beim [b]Schulleiter[/b].", 4.0)
	_zustellen()
	g.autosave()

func _antwort() -> void:
	await g.say([["erzaehler", "Dumbledore liest den Brief. Dann liest er ihn noch einmal."], ["dumbledore", "Dieser Brief ist nie angekommen, Argus."], ["filch", "Die Eulen. Unzuverlässig. Sag ich doch immer."],
		["dumbledore", "Er verdient eine Antwort. … „Sehr geehrter Mr. Filch. Wir freuen uns, Ihnen mitteilen zu können, dass Sie an der Hogwarts-Schule für Hexerei und Zauberei gebraucht werden.“"],
		["dumbledore", "„Bitte bringen Sie mit: einen Besen. Eine Katze ist erlaubt.“"], ["erzaehler", "Grüne Tinte. Rotes Siegel. Filch hält das Papier, als könnte es zerbrechen."],
		["filch", "Da ist ein Fehler drin."], ["dumbledore", "Wo denn?"], ["filch", "… Nirgends. Ich muss wischen."]])
	_ende()

func _ende() -> void:
	var b := buch()
	b.ende = 2
	_zustellen()
	g.audio.play("success")
	g.add_ansehen(4.0, "Alle Post zugestellt. Auch die ganz alte")
	g.erfolge.gib("post")
	g.autosave()
