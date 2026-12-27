# Das Denkarium in Dumbledores Büro: einmal am Tag eine von Filchs eigenen Erinnerungen ansehen.
# Jede Erinnerung ist eine kleine Szene auf einer Insel im silbrigen Nebel und hinterlässt etwas:
#   1 Der Brief, der nie kam      mehr Leben (er hat Schlimmeres überstanden)
#   2 Ein nasses Bündel           Rettungspunkte (Dumbledore zeigt sie dem Schulrat)
#   3 Das Vorstellungsgespräch    Ansehen + Sickel
#   4 Ein altes Stück Pergament   Schüler-Ansehen (er war auch mal … nein, war er nicht)
class_name Denkarium
extends RefCounted

const O := Vector3(0, -700, 0)          # Bühne weit unter allem anderen
const TITEL := ["Der Brief, der nie kam", "Ein nasses Bündel", "Das Vorstellungsgespräch", "Ein altes Stück Pergament"]

var g
var root: Node3D
var _alt := {}
var _nebel: Array = []

func _init(game) -> void:
	g = game

static func gesehen(game) -> int:
	return int(game.ruf.wege.get("denkarium", 0)) if game.ruf else 0

func schau() -> void:
	var nr := gesehen(g)
	if g.day_done.has("denkarium"):
		await g.say([["dumbledore", "Eine am Tag, Argus. Erinnerungen sind wie Zitronendrops: Zu viele, und einem wird schlecht."]])
		return
	if nr >= TITEL.size():
		await g.say([["filch", "Nur noch mein eigenes Gesicht. Das kenne ich schon."], ["dumbledore", "Ein gutes Gesicht, Argus. Man muss es nur lange genug ansehen."], ["filch", "Wie lange?"], ["dumbledore", "Oh. Lange."]])
		return
	if nr == 0:
		await g.say([["dumbledore", "Das Denkarium. Es zeigt, was man nicht vergessen kann. Nur zu. Beugen Sie sich vor."],
			["filch", "Da ist Wasser drin. Wehe, das tropft auf den Boden. Den habe ich heute schon gewischt."]])
	g.day_done["denkarium"] = 1
	await spiele(nr)
	if g.ruf:
		g.ruf.wege["denkarium"] = nr + 1
	await _danach(nr)

func _danach(nr: int) -> void:
	match nr:
		0:
			await g.say([["filch", "…"], ["dumbledore", "Mein Brief an Sie kam erst fünfundzwanzig Jahre später, Argus. Aber er kam."], ["filch", "Das war eine Stellenausschreibung."], ["dumbledore", "Mit Eule!"]])
			g.hp = 100.0
			g.perks["zaeh"] = true
			g.ui.toast("[b]Zäh.[/b] Wer das überstanden hat, übersteht auch Treppen: Stürze tun weniger weh.", 3.4)
		1:
			await g.say([["dumbledore", "Diese würde ich gern dem Schulrat vorspielen. Wenn Sie erlauben."], ["filch", "Alles? Auch wie ich … geheult habe?"], ["dumbledore", "Welches Heulen? Es hat doch geregnet."]])
			g.ruf.add_rescue(8, "Dumbledore zeigt dem Schulrat, wie Filch sein Kätzchen fand")
		2:
			await g.say([["dumbledore", "Die beste Einstellung meines Lebens. Nach dem Mann, der die Zitronendrops liefert."], ["filch", "Und die Gehaltserhöhung?"], ["dumbledore", "Sehen Sie, da ist sie schon wieder weg, die Erinnerung."]])
			g.add_sickel(15, "Vorschuss von 1973 – endlich ausgezahlt")
			g.add_ansehen(4.0, "Dumbledore schwärmt von seinem Hausmeister")
		3:
			await g.say([["filch", "Diese vier. Und die Weasleys haben es mir später aus dem Schrank geklaut. Ich WUSSTE, dass es kein Einwickelpapier ist."],
				["dumbledore", "Manche Dinge finden immer den Weg zu denen, die Unfug im Sinn haben."], ["filch", "Eben. Und danach muss ICH den Weg wischen."]])
			g.ruf.add("schueler", 6.0, "Filch grinst neuerdings, wenn jemand „Unfug“ sagt")

# ---------------- Bühne ----------------
func spiele(nr: int) -> void:
	g.nebenszene = true
	g.audio.stille = true
	g.control_lock = true
	g.audio.play("whoosh", -6.0, 0.45)
	await g.ui.fade(1.0, 0.7)
	_buehne_an()
	g.cine_begin()
	g.ui.show_card("Erinnerung", TITEL[nr], "", 2.4)
	match nr:
		0: await _brief()
		1: await _buendel()
		2: await _gespraech()
		3: await _karte()
	await g.ui.fade(1.0, 0.8)
	g.cine_end()
	g.control_lock = true
	_buehne_aus()
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	await g.ui.fade(0.0, 0.7)
	g.control_lock = false
	g.nebenszene = false
	g.audio.stille = false

func _buehne_an() -> void:
	root = Node3D.new()
	root.name = "Denkarium"
	g.lnode(root)
	root.global_position = O
	var env: Environment = g.world_env.environment
	_alt = { "bg": env.background_mode, "sonne": g.sun.visible, "refl": env.reflected_light_source, "amb": env.ambient_light_source, "ambc": env.ambient_light_color }
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.012, 0.018, 0.035)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.45, 0.55, 0.75)
	env.ambient_light_energy = 0.35
	env.adjustment_saturation = 0.42
	env.fog_light_color = Color(0.05, 0.07, 0.12)
	env.fog_density = 0.03
	env.volumetric_fog_density = 0.02
	env.tonemap_exposure = 1.35
	g.sun.visible = false
	# Boden: verläuft am Rand in Nichts
	var fl := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(26, 26)
	fl.mesh = pm
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/erinnerung.gdshader")
	fl.material_override = m
	root.add_child(fl)
	var ml := SpotLight3D.new()
	ml.position = Vector3(-4.5, 7.5, 4.0)
	ml.light_color = Color(0.72, 0.82, 1.0)
	ml.light_energy = 9.0
	ml.spot_range = 22.0
	ml.spot_angle = 38.0
	ml.shadow_enabled = true
	root.add_child(ml)
	ml.look_at(O + Vector3(0, 0.6, 0))
	# silbrige Schwaden rundherum
	var tex: Texture2D = Station.puff_tex()
	for i in 34:
		var a := TAU * i / 34.0 + randf() * 0.2
		var r := randf_range(6.0, 11.0)
		var s := Sprite3D.new()
		s.texture = tex
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.pixel_size = randf_range(3.5, 7.0) / maxf(tex.get_width(), 1.0)
		s.modulate = Color(0.55, 0.66, 0.85, randf_range(0.05, 0.13))
		s.position = Vector3(cos(a) * r, randf_range(-0.4, 2.6), sin(a) * r)
		root.add_child(s)
		var tw := s.create_tween().set_loops()
		var z := s.position + Vector3(randf_range(-1.2, 1.2), randf_range(-0.3, 0.6), randf_range(-1.2, 1.2))
		tw.tween_property(s, "position", z, randf_range(5.0, 9.0)).set_trans(Tween.TRANS_SINE)
		tw.tween_property(s, "position", s.position, randf_range(5.0, 9.0)).set_trans(Tween.TRANS_SINE)

func _buehne_aus() -> void:
	if is_instance_valid(root):
		root.queue_free()
	var env: Environment = g.world_env.environment
	g._set_sky(g.sky_mode)
	env.background_mode = _alt.bg
	env.ambient_light_source = _alt.amb
	env.ambient_light_color = _alt.ambc
	env.reflected_light_source = _alt.refl
	g.sun.visible = _alt.sonne

func _pr(n: String, p: Vector3, yaw := 0.0, o := {}) -> MeshInstance3D:
	var mi := HdProps.make(n, p, yaw, o)
	root.add_child(mi)
	return mi

func _wer(datei: String, p: Vector3, yaw: float, kind := "adult", gr := 1.0) -> Npc:
	var n: Npc = g.make_npc(datei, O + p, yaw, kind)
	n.reparent(root)
	n.ground = func(_x, _z, _y): return 0.0      # örtlich: die Figur hängt unter der Bühne
	n.set_solid(false)
	n.set_map("", false)
	n.manual = false
	n.scale = Vector3.ONE * gr
	n.geist = true
	return n

func _katze(p: Vector3, yaw: float, gr: float) -> Node3D:
	var c := HD.norris()
	root.add_child(c)
	c.position = p
	c.rotation.y = yaw
	c.scale *= gr
	return c

func _licht(p: Vector3, c: Color, e: float, r: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = p
	l.light_color = c
	l.light_energy = e
	l.omni_range = r
	l.shadow_enabled = true
	root.add_child(l)
	return l

func _cam(p: Vector3, l: Vector3, fov := 45.0) -> void:
	g.cine_shot(O + p, O + l, fov)

func _fahrt(p0: Vector3, l0: Vector3, p1: Vector3, l1: Vector3, sec: float, f0 := 45.0, f1 := 45.0) -> void:
	await g.cine_move(O + p0, O + l0, O + p1, O + l1, sec, f0, f1)

func _say(z: Array) -> void:
	if g.cine_skip:
		return
	await g.ui.say(z)
	g.control_lock = true

func _auf() -> void:
	g.ui.fade(0.0, 1.0)

# 1 ── Küche in der Nacht, ein Elfjähriger am Fenster
func _brief() -> void:
	_pr("Lesetisch", Vector3(0.6, 0, 0), 0.0)
	_pr("Kerzenhalter", Vector3(0.3, 0.77, 0.1))
	HdProps.flammen(root, [Vector3(0.3, 1.02, 0.1)], 0.3)
	_licht(Vector3(0.3, 1.25, 0.2), Color(1.0, 0.66, 0.34), 1.6, 5.0)
	_pr("Bogenfenster", Vector3(-2.2, 0.35, -1.6), 0.0, { "mat": { "Glas_Tag": HdProps.material("Glas_Klar") } })   # man muss die Eule sehen
	_pr("Ofen", Vector3(2.9, 0, -1.4), -0.5)
	_pr("Buecherstapel", Vector3(1.1, 0.77, -0.1), 0.4)
	var bub := _wer("kid3", Vector3(-1.6, 0, 0.0), PI + 0.35, "student", 0.92)
	var mum := _wer("mum", Vector3(2.0, 0, 1.0), -1.9)
	_auf()
	await _fahrt(Vector3(3.8, 1.9, 4.6), Vector3(0, 1.0, 0), Vector3(1.6, 1.5, 3.2), Vector3(-1.2, 1.1, -0.4), 4.0)
	await _say([["erzaehler", "Ein Küchenfenster, Ende August. Alle anderen Kinder der Straße schlafen schon."],
		["argus", "Bei den Nachbarn war heute wieder eine Eule. Beim Bertram! Der isst Kleister!"],
		["mutter", "Deine Eule hat bestimmt Gegenwind, Argus."],
		["argus", "Seit drei Wochen?"]])
	var eule := _eule(Vector3(-7.5, 3.4, -3.0), Vector3(5.5, 3.8, -4.2), 3.2)
	_cam(Vector3(-0.3, 1.35, 1.9), Vector3(-1.9, 1.5, -1.2), 42.0)
	bub.look_target = null
	await g.cine_wait(3.0)
	if is_instance_valid(eule):
		eule.queue_free()
	await _say([["argus", "Da! Da ist sie! Mama, da ist— sie fliegt weiter."],
		["mutter", "…"],
		["argus", "Ich stell trotzdem noch einen Keks raus. Falls sie zurückkommt."]])
	mum.go([O + Vector3(-0.7, 0, 0.5)], 1.1)
	await _fahrt(Vector3(-3.4, 1.5, 2.8), Vector3(-1.4, 1.1, 0), Vector3(-4.6, 2.3, 4.6), Vector3(-1.0, 1.0, 0), 4.5)
	await _say([["erzaehler", "Er hat den Keks bis Oktober jeden Abend rausgestellt. Danach hat er das Fensterbrett geputzt. Gründlich."]])

func _eule(a: Vector3, b: Vector3, sec: float) -> Node3D:
	var e := Node3D.new()
	root.add_child(e)
	var kern := HdProps.make("Eule", Vector3.ZERO, 0.0, { "scale": 1.3 })
	e.add_child(kern)
	e.position = a
	e.rotation.y = atan2(b.x - a.x, b.z - a.z)
	var tw := e.create_tween()
	tw.tween_property(e, "position", b, sec)
	return e

# 2 ── Regen am Schultor, ein Bündel im Rinnstein
func _buendel() -> void:
	_pr("Laterne_Arm", Vector3(-1.9, 2.6, -1.2), 0.0)
	_licht(Vector3(-1.6, 2.5, -0.8), Color(1.0, 0.7, 0.38), 3.2, 7.0)
	var vorn := _licht(Vector3(1.8, 1.9, 2.4), Color(0.62, 0.74, 1.0), 1.5, 6.0)     # damit Filchs Gesicht nicht im Schwarz absäuft
	vorn.shadow_enabled = false
	_pr("Fass", Vector3(1.6, 0, -1.3))
	_pr("Eimer", Vector3(0.9, 0, -1.5), 0.6)
	_pr("Karren", Vector3(3.4, 0, -1.8), 0.7)
	var kz := _katze(Vector3(0.45, 0.02, -0.7), 0.4, 0.45)
	var f := _wer("filch", Vector3(-5.2, 0, 1.4), PI / 2)
	HD.jung(f.model)
	_regen()
	_auf()
	f.go([O + Vector3(-0.8, 0, 0.35)], 1.5)
	await _fahrt(Vector3(1.8, 0.5, 2.6), Vector3(-2.0, 1.2, 0), Vector3(1.5, 0.6, 1.7), Vector3(-0.2, 0.8, -0.2), 4.8)
	await _say([["filch", "Dreckswetter. Drecksjob. Drecks… was war das?"], ["norris", "miu."],
		["filch", "Weg da. Das ist mein Rinnstein. Den hab ich heute gefegt."], ["norris", "miu!"]])
	_cam(Vector3(1.25, 0.28, 0.35), Vector3(0.4, 0.16, -0.7), 34.0)
	await g.cine_wait(2.2)
	await _say([["filch", "Nass bist du. Und dürr. Und hässlich. Und keiner will dich."], ["filch", "… Na toll."]])
	f.rig.crouch = 0.7
	f.face_point(O + Vector3(0.45, 0, -0.7))
	await _fahrt(Vector3(2.5, 1.15, 2.6), Vector3(-0.25, 0.85, -0.2), Vector3(2.0, 1.0, 2.2), Vector3(-0.25, 0.8, -0.25), 3.0)
	await _say([["filch", "Eine Nacht. EINE. Und wehe, du haarst."], ["norris", "Mrrrrr."],
		["filch", "Du brauchst einen Namen. Was Anständiges. Was mit „Mrs.“, dann sind die Leute höflicher."]])
	await _fahrt(Vector3(2.0, 1.0, 2.2), Vector3(-0.25, 0.8, -0.25), Vector3(3.8, 2.6, 5.0), Vector3(-0.2, 0.7, 0), 4.0)
	await _say([["erzaehler", "Aus einer Nacht wurden ziemlich viele. Und gehaart hat sie auch."]])
	kz.set_meta("fertig", true)

func _regen() -> void:
	var p := GPUParticles3D.new()
	p.amount = 700
	p.lifetime = 0.7
	p.preprocess = 0.7
	p.visibility_aabb = AABB(Vector3(-9, -8, -9), Vector3(18, 16, 18))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(6, 0.1, 6)
	pm.direction = Vector3(0.12, -1, 0)
	pm.spread = 1.0
	pm.initial_velocity_min = 9.0
	pm.initial_velocity_max = 11.0
	p.process_material = pm
	var q := BoxMesh.new()
	q.size = Vector3(0.006, 0.28, 0.006)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.6, 0.72, 0.95, 0.35)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	q.material = m
	p.draw_pass_1 = q
	p.position = Vector3(0, 6.5, 0)
	root.add_child(p)

# 3 ── Dumbledores Büro, 1973
func _gespraech() -> void:
	_pr("Schulleitertisch", Vector3(1.2, 0, 0), -PI / 2)
	_pr("Kerzenhalter", Vector3(1.2, 0.8, 0.7))
	_licht(Vector3(1.1, 1.7, 0.6), Color(1.0, 0.72, 0.42), 2.2, 6.0)
	_pr("Globus", Vector3(2.6, 0, -1.9))
	_pr("Vogelstange", Vector3(3.4, 0, 1.6))
	_pr("Fawkes", Vector3(3.4, 1.68, 1.6), -2.0)
	_pr("Bonbonschale", Vector3(0.95, 0.82, -0.45))
	var dd := _wer("g_dumbledore", Vector3(2.5, 0, 0), -PI / 2)
	dd.rig.idle_type = "talk"
	var f := _wer("filch", Vector3(-1.1, 0, 0.1), PI / 2)
	HD.jung(f.model)
	var kz := _katze(Vector3(-1.35, 0.02, 0.75), 1.3, 0.75)
	_auf()
	await _fahrt(Vector3(-3.6, 2.0, 3.8), Vector3(0.6, 1.1, 0), Vector3(-2.2, 1.7, 2.6), Vector3(1.0, 1.2, 0), 4.0)
	await _say([["dumbledore", "Mr. Filch. Ihre Bewerbung ist … kurz. Hier steht nur: „Ich kann putzen.“"], ["filch", "Kann ich."],
		["dumbledore", "Können Sie zaubern?"]])
	_cam(Vector3(0.7, 1.62, 0.55), Vector3(-1.1, 1.52, 0.1), 32.0)
	await g.cine_wait(1.6)
	await _say([["filch", "… Nein."]])
	_cam(Vector3(0.0, 1.6, -0.7), Vector3(2.5, 1.55, 0), 34.0)
	await _say([["dumbledore", "Ausgezeichnet! Der letzte Hausmeister hat die Vorhänge verbrannt. Der davor den Hausmeister davor."],
		["filch", "Heißt das …?"], ["dumbledore", "Hier leben tausend Leute, die mit einem Wink alles kaputt machen können. Ich suche einen, der es wieder ganz macht."],
		["filch", "Ich hab eine Katze."], ["dumbledore", "Dann suche ich zwei."]])
	kz.rotation.y = 2.0
	await _fahrt(Vector3(-2.0, 0.5, 2.6), Vector3(-1.2, 0.5, 0.5), Vector3(-3.2, 1.6, 4.2), Vector3(0.4, 1.0, 0), 3.8)
	await _say([["norris", "Mrau."], ["dumbledore", "Zitronendrops?"], ["filch", "Zieht das vom Lohn ab?"], ["erzaehler", "Es zog vom Lohn ab."]])
	f.rig.crouch = 0.0

# 4 ── Korridor, vier Jungs und ein leeres Pergament
func _karte() -> void:
	_pr("Saeule", Vector3(-2.8, 0, -2.0), 0.0)
	_pr("Saeule", Vector3(2.8, 0, -2.0), 0.0)
	_pr("Portraet_0", Vector3(0.0, 2.2, -2.3), 0.0)
	_licht(Vector3(0.0, 2.7, -0.6), Color(1.0, 0.7, 0.4), 2.6, 7.0)
	var f := _wer("filch", Vector3(-1.3, 0, 0.6), PI / 2)
	HD.jung(f.model)
	var jungs: Array = []
	for e in [["p_james", 1.1, 0.0], ["p_sirius", 1.7, 0.75], ["p_peter", 1.9, -0.55], ["p_remus", 2.5, 0.2]]:
		var k := _wer(e[0], Vector3(e[1], 0, e[2]), -PI / 2, "student", 1.0)
		k.look_target = f
		jungs.append(k)
	# das leere Pergament: leicht gewelltes Blatt in Filchs Hand
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ix in 8:
		for iz in 6:
			for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var u := Vector2((ix + q[0]) / 8.0, (iz + q[1]) / 6.0)
				st.set_uv(u)
				st.add_vertex(Vector3((u.x - 0.5) * 0.3, 0.018 * sin(u.x * TAU) + 0.03 * absf(u.y - 0.5), (u.y - 0.5) * 0.22))
	st.generate_normals()
	st.generate_tangents()
	var pm := StandardMaterial3D.new()
	pm.albedo_texture = load("res://textures/parchment.png")
	pm.roughness = 0.9
	pm.cull_mode = BaseMaterial3D.CULL_DISABLED
	var blatt := MeshInstance3D.new()
	blatt.mesh = st.commit()
	blatt.material_override = pm
	blatt.position = Vector3(-0.92, 1.12, 0.52)
	blatt.rotation = Vector3(0.5, 0.6, 0.35)
	root.add_child(blatt)
	_auf()
	await _fahrt(Vector3(0.4, 2.1, 5.4), Vector3(0.3, 1.1, 0), Vector3(0.2, 1.65, 3.6), Vector3(0.2, 1.2, 0), 3.6)
	await _say([["filch", "Taschen leer! Stinkbomben, Zunderkekse … und was ist DAS?"], ["junge", "Ein leeres Stück Pergament, Sir. Für … Hausaufgaben."],
		["filch", "Ihr macht keine Hausaufgaben."], ["junge", "Deshalb ist es ja leer."]])
	_cam(Vector3(-1.75, 1.72, 1.15), Vector3(-0.75, 1.15, 0.45), 36.0)
	g.audio.play("paper", -4.0)
	await _say([["filch", "Da steht was. „Mr. Moony lässt grüßen und bittet Mr. Filch, seine ungewöhnlich große Nase …“"], ["filch", "„Mr. Prongs ergänzt, dass Mr. Filch ein hässlicher Trottel ist.“ WER WAR DAS?!"]])
	for i in jungs.size():
		(jungs[i] as Npc).look_target = null
		(jungs[i] as Npc).go([O + Vector3(9.0, 0, 1.6 - i * 0.9)], 4.0)
	await _fahrt(Vector3(-2.6, 1.9, 2.4), Vector3(1.4, 1.1, 0), Vector3(-3.2, 2.2, 3.2), Vector3(2.2, 1.0, 0), 2.8)
	await _say([["filch", "Konfisziert! Und zwar in die Schublade „Höchst gefährlich“!"], ["erzaehler", "Dort lag es, bis zwei Rothaarige kamen. Zwischen einem Fangzahn-Frisbee und Filchs Steuererklärung."]])
