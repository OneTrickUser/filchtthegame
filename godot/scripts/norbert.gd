# Nebengeschichte „Norbert“ (nur Jahr 1, freies Frühjahr). Vier Etappen an verschiedenen Tagen:
#   0 Rauch über Hagrids Hütte: durchs Fenster spähen, das Ei im Kessel sehen, Hagrid zur Rede stellen (melden oder schweigen)
#   1 Norbert ist ausgebüxt: Eimer mit Schnaps und Hühnerblut holen, anschleichen, hinstellen, Abstand halten, den Schlafenden zurücktragen
#   2 Draco Malfoy petzt: im Korridor mit ihm reden
#   3 Mitternacht am Astronomieturm: im Dunkeln auf der Galerie im dritten Stock lauern und zwei Schüler packen
# Spielstand in g.ruf.wege: "norbert" (0 bis 4), "norbert_tag" (Tag der letzten Etappe), "norbert_still" (Filch hat Hagrid nicht verraten).
class_name Norbert
extends Node3D

const Y := Grounds.Y
const HUETTE := Grounds.HUT_DOOR
const PLAETZE := [Vector3(-26.0, Y, 31.0), Vector3(-19.5, Y, 38.0), Vector3(-27.0, Y, 47.5), Vector3(-36.5, Y, 43.5), Vector3(-46.0, Y, 34.0), Vector3(-44.5, Y, 21.5), Vector3(-29.0, Y, 17.5), Vector3(-18.0, Y, 26.0)]
const STUBE := Vector3(-38.0, -640.0, 30.0)          # kleine Bühne für den Blick durchs Fenster
const GAL := Annex.Y0 + 15.0
const TURM := Vector3(34.0, GAL, 22.2)
const PETZE := Vector3(-2.6, 0.0, -34.0)
const EIMER_GR := 0.34

var g
var fr
var an
var laeuft := false
# Drache
var n: Node3D
var rumpf: Node3D
var kopf: Node3D
var fl: Array = []
var feuer: GPUParticles3D
var schein: OmniLight3D
var zustand := ""            # sitzt, fliegt, geht, trinkt, schlaeft, getragen
var ruhe := 0.0
var von := Vector3.ZERO
var nach := Vector3.ZERO
var flug := 0.0
var flug_d := 1.0
var platz := 0
var spei_t := 0.0
var hicks := 3.0
var t := 0.0
var eimer: Node3D
var hat_eimer := false
var trank := 0.0
# Turm
var kinder: Array = []
var wache := ""              # "", lauert, kommen, weg
var wache_t := 0.0
var petze: Npc

func setup(game, f) -> void:
	g = game
	fr = f
	an = f.annex
	name = "Norbert"

func stufe() -> int:
	return int(g.ruf.wege.get("norbert", 0)) if g.ruf else 0

func darf() -> bool:
	return g.grounds != null and an != null and int(g.chapter) == 4 and g.frei() and not g.story_done

func heute() -> bool:
	return int(g.ruf.wege.get("norbert_tag", -99)) == int(g.day)

func bereit() -> bool:              # ist die aktuelle Etappe jetzt spielbar?
	match stufe():
		0: return not g.dark_level
		1: return not g.dark_level and not heute()
		2: return not g.dark_level and not heute()
		3: return g.dark_level
	return false

func liste() -> Array:
	if not darf():
		return []
	var s := stufe()
	return [{ "id": "norbert", "title": ["Rauch über Hagrids Hütte", "Norbert ist ausgebüxt", "Draco Malfoy will petzen", "Mitternacht am Astronomieturm", "Norbert"][mini(s, 4)],
		"area": ["grounds", "grounds", "castle", "annex", "grounds"][mini(s, 4)], "status": "done" if s >= 4 else ("open" if bereit() else "zu"), "pay": ["Neugier", "12 Sickel, Hagrids Dank", "5 Sickel wollte ER haben", "20 Sickel, Ansehen bei den Lehrern", ""][mini(s, 4)],
		"desc": ["Es ist April, die Sonne scheint, und bei Hagrid qualmt der Schornstein wie im Januar. Vorhänge zu. Da stimmt was nicht. Tagsüber hingehen und durchs Fenster spähen.",
			"Hagrids … Haustier ist weg. Es ist schwarz, hat Flügel und schlechte Laune. An Hagrids Tür gibt es einen Eimer mit Schnaps und Hühnerblut: anschleichen [C], Eimer hinstellen, Abstand halten, warten. Und den Schlafenden zurücktragen.",
			"Der junge Malfoy lungert im Korridor herum und grinst. Er weiß was. Tagsüber mit ihm reden.",
			"Heute Nacht wollen zwei Schüler eine Kiste auf den Astronomieturm bringen. Nachts in den dritten Stock, vor die Turmtür. Laterne aus, nicht bewegen, und wenn sie nah genug sind: PACKEN.",
			"Hagrids Hund ist jetzt in Rumänien. „Hund“."][mini(s, 4)] + ("\n[i]Erst morgen.[/i]" if s in [1, 2] and heute() else ("\n[i]Nur bei Tag.[/i]" if s < 3 and g.dark_level else ("\n[i]Erst wenn es Nacht ist.[/i]" if s == 3 and not g.dark_level else ""))), "spawn": Callable() }]

func ziel() -> Vector3:
	match stufe():
		0: return _fenster()
		1: return HUETTE + Vector3(0.9, 0, -1.2)
		2: return PETZE
	return TURM

func _fenster() -> Vector3:
	var c := Grounds.HUT
	var yaw := atan2(HUETTE.x - c.x, HUETTE.z - c.z)
	return c + Basis(Vector3.UP, yaw) * Vector3(-2.5, 0, 4.55)

func spawn() -> void:
	_weg()
	if not darf() or stufe() >= 4 or not bereit():
		return
	match stufe():
		0:
			fr._add({ "pos": _fenster(), "r": 1.3, "who": "filch", "hold": 0.5, "label": "Durchs Fenster spähen", "on_done": _spaehen, "rang": -5.0 })
		1:
			_drache_da(PLAETZE[g.day % PLAETZE.size()])
			platz = g.day % PLAETZE.size()
			fr._add({ "pos": HUETTE + Vector3(0.9, 0, -1.2), "r": 1.5, "who": "filch", "sound": "clank", "immer": true, "label": "Eimer mit Schnaps und Hühnerblut nehmen", "cond": func(): return not hat_eimer and eimer == null and zustand in ["sitzt", "fliegt"], "on_done": _eimer_nehmen })
			fr._add({ "pos": func(): return g.filch.global_position, "r": 1.0, "who": "filch", "immer": true, "rang": 15.0, "label": "Eimer hinstellen", "cond": func(): return hat_eimer and _weit() < 10.0, "on_done": _eimer_hin })
			fr._add({ "pos": func(): return eimer.global_position if is_instance_valid(eimer) else Vector3(0, -999, 0), "r": 1.4, "who": "filch", "immer": true, "label": "Eimer wieder mitnehmen", "cond": func(): return is_instance_valid(eimer) and not hat_eimer and zustand in ["sitzt", "fliegt"], "on_done": _eimer_auf })
			fr._add({ "pos": func(): return n.global_position if is_instance_valid(n) else Vector3(0, -999, 0), "r": 1.6, "who": "filch", "immer": true, "hold": 0.8, "label": "Norbert hochheben", "cond": func(): return zustand == "schlaeft", "on_done": _heben })
			fr._add({ "pos": HUETTE + Vector3(-0.4, 0, -1.6), "r": 2.0, "who": "filch", "immer": true, "rang": -20.0, "label": "Norbert abgeben", "cond": func(): return zustand == "getragen", "on_done": _abgeben })
		2:
			petze = g.make_npc("g_draco", PETZE, 0.6, "student")
			petze.look_target = g.filch
			petze.look_range = 7.0
			fr._add({ "pos": PETZE, "r": 1.9, "who": "filch", "rang": -5.0, "label": "Draco Malfoy ansprechen", "on_done": _petzen })
		3:
			fr._add({ "pos": TURM + Vector3(-1.6, 0, 0), "r": 2.4, "who": "filch", "rang": -5.0, "label": "An der Turmtür lauschen", "on_done": _lauern })

func _weg() -> void:
	for k in kinder:
		if is_instance_valid(k):
			k.queue_free()
	kinder.clear()
	wache = ""
	if is_instance_valid(petze):
		petze.queue_free()
	petze = null
	if hat_eimer or zustand == "getragen":
		g.filch.drop_carried()
	if is_instance_valid(eimer):
		eimer.queue_free()
	eimer = null
	hat_eimer = false
	if is_instance_valid(n):
		n.queue_free()
	n = null
	zustand = ""

func _weiter(s: int) -> void:
	g.ruf.wege["norbert"] = s
	g.ruf.wege["norbert_tag"] = int(g.day)
	g.autosave()

# ---------------- 1. Das Ei ----------------
func _spaehen() -> void:
	laeuft = true
	g.control_lock = true
	await g.ui.fade(1.0, 0.4)
	var st := Node3D.new()
	add_child(st)
	st.global_position = STUBE
	var p := func(nm: String, o: Vector3, yaw := 0.0, w := {}) -> MeshInstance3D:
		var mi := HdProps.make(nm, o, yaw, w)
		st.add_child(mi)
		return mi
	an.deco(Vector3(0, -0.05, 0), Vector3(7, 0.1, 7), an.M.wood, st)
	an.deco(Vector3(0, 1.6, -2.6), Vector3(7, 3.4, 0.3), HdMat.surf("block", Color(0.30, 0.27, 0.23), { "local_space": true, "scale": 0.9 }), st)
	an.deco(Vector3(-3.2, 1.6, 0), Vector3(0.3, 3.4, 7), an.M.wood_dark, st)
	an.deco(Vector3(0, 0.9, -2.3), Vector3(2.4, 1.8, 0.35), HdMat.surf("block", Color(0.24, 0.215, 0.19), { "local_space": true, "scale": 1.0 }), st)
	an.deco(Vector3(0, 0.72, -2.1), Vector3(1.5, 1.3, 0.06), an.st.col_mat(Color(0.012, 0.01, 0.01), 1.0), st)
	an.deco(Vector3(0, 1.86, -2.2), Vector3(2.7, 0.14, 0.7), an.M.wood_dark, st)
	p.call("Kessel", Vector3(0, 0.16, -1.75), 0.3, { "size": Vector3(0.95, 0.80, 0.95) })
	var ei: MeshInstance3D = p.call("Drachenei", Vector3(0, 0.78, -1.75), 0.0, { "scale": 1.5 })
	for q in [[-0.75, 1.93, "Einmachglas"], [0.8, 1.93, "Einmachglas"], [0.45, 1.93, "Einmachglas"]]:
		if HdProps.has(q[2]):
			p.call(q[2], Vector3(q[0], q[1], -2.15), 0.0)
	p.call("Fass", Vector3(-2.3, 0, -1.7), 0.4)
	var glut := Drache._feuer(22, 0.8, false)
	glut.position = Vector3(0, 0.12, -1.75)
	glut.scale = Vector3.ONE * 0.6
	st.add_child(glut)
	var fl_ := OmniLight3D.new()
	fl_.position = Vector3(0, 0.75, -0.95)
	fl_.light_color = Color(1.0, 0.52, 0.18)
	fl_.light_energy = 3.2
	fl_.omni_range = 6.0
	fl_.shadow_enabled = true
	st.add_child(fl_)
	var hg: Npc = g.make_npc("g_hagrid", STUBE + Vector3(1.75, 0, -0.9), -2.1, "teacher")
	hg.reparent(st)
	hg.ground = func(_x, _z, _y): return STUBE.y
	hg.set_solid(false)
	hg.set_map("", false)
	hg.geist = true
	hg.look_target = ei
	hg.look_range = 9.0
	# Fensterkreuz vor der Linse
	for b in [[Vector3(0.0, 1.45, 2.6), Vector3(0.05, 1.9, 0.05)], [Vector3(0.0, 1.62, 2.6), Vector3(2.2, 0.05, 0.05)], [Vector3(-0.98, 1.45, 2.6), Vector3(0.5, 2.4, 0.08)], [Vector3(0.98, 1.45, 2.6), Vector3(0.5, 2.4, 0.08)]]:
		an.deco(b[0], b[1], an.M.wood_dark, st)
	g.cine_begin()
	g.cine_shot(STUBE + Vector3(0.16, 1.55, 3.7), STUBE + Vector3(0.15, 0.95, -1.7), 44.0)
	await g.ui.fade(0.0, 0.5)
	await g.say([["filch", "Vorhänge zu. Aber nicht GANZ zu. Amateur."], ["filch", "Hitze wie im Kesselraum. Und da, im Feuer. Im Topf."]])
	g.cine_move(STUBE + Vector3(0.16, 1.55, 3.7), STUBE + Vector3(0.15, 0.95, -1.7), STUBE + Vector3(0.25, 1.45, 1.1), STUBE + Vector3(0.02, 0.95, -1.75), 3.0, 44.0, 36.0)
	await g.wait(1.4)
	await g.say([["filch", "Ein Ei. Ein RIESENEI. Wer frühstückt denn so was?"], ["hagrid", "(drinnen) Na, mein Kleiner? Is' dir auch warm genug? Mami is' ja da …"], ["filch", "„Mami“."]])
	await g.ui.fade(1.0, 0.4)
	st.queue_free()
	var tuer: Vector3 = HUETTE + Vector3(-0.4, 0, -1.4)
	g.place_actor(g.filch, tuer + Vector3(1.5, 0.05, -1.4), 0.0)
	g.filch.yaw = atan2(tuer.x - g.filch.global_position.x, tuer.z - g.filch.global_position.z)
	g.filch.model.rotation.y = g.filch.yaw
	var ha: Npc = g.make_npc("g_hagrid", tuer, 0.0, "teacher")
	ha.face_point(g.filch.global_position)
	var m: Vector3 = (tuer + g.filch.global_position) * 0.5
	var seit: Vector3 = (g.filch.global_position - tuer).cross(Vector3.UP).normalized()
	g.cine_shot(m + seit * 4.2 + Vector3(0, 2.0, 0), m + Vector3(0, 1.45, 0), 46.0)
	await g.ui.fade(0.0, 0.4)
	await g.say([["hagrid", "Argus! Was machst'n du hier? Ich hab grad … gelüftet."], ["filch", "Du hast einen Topf mit einem Ei auf dem Feuer. Und du hast ihm ein LIED gesungen."],
		["hagrid", "Das is'n … Straußenei. Vom Metzger. Gewonnen. Beim Kartenspielen. Von 'nem Fremden mit Kapuze."], ["filch", "Es ist schwarz. Und es hat gerade GEKLOPFT."],
		["hagrid", "Bitte, Argus. Der hat doch sonst keinen. Is'n Norwegischer … Strauß."]])
	var w: int = await g.choose("Was macht Filch?", ["Den Mund halten. Vorerst.", "McGonagall Bescheid sagen."], "Verboten seit 1709. Aber er hat dem Ei ein Lied gesungen.", false)
	if w != 1:
		g.ruf.wege["norbert_still"] = 1
		await g.say([["filch", "Ich hab nichts gesehen. Die Scheibe war dreckig. Und das ist DEINE Schuld."], ["hagrid", "Du bist 'n Guter, Argus. Ich hab's immer gesagt. Also, einmal hab ich's gesagt."]])
		g.ruf.add_rescue(6, "Hagrid schuldet Filch etwas")
	else:
		await g.say([["filch", "Das melde ich. Artikel 3. Und 4. Und alle anderen."], ["hagrid", "Und was willste sagen? „Hagrid hat'n Ei“?"], ["filch", "… Ich sage „ein GROSSES Ei“."]])
		g.add_ansehen(3.0, "McGonagall notiert: „Ei. Groß.“ Und seufzt.")
	g.cine_end()
	g.camera_auf(g.filch.global_position, g.filch.yaw)
	if is_instance_valid(ha):
		ha.queue_free()
	laeuft = false
	_weiter(1)
	g.ui.toast("Das Ei hat geklopft. Morgen noch einmal vorbeischauen.", 3.4)
	fr.refresh_day()

# ---------------- 2. Der Drache ----------------
func _drache_da(p: Vector3) -> void:
	n = Node3D.new()
	add_child(n)
	n.scale = Vector3.ONE * 1.45
	rumpf = HdProps.make("Norbert_Rumpf", Vector3.ZERO)
	n.add_child(rumpf)
	kopf = HdProps.make("Norbert_Kopf", Vector3(0, 0.20, 0.11))
	n.add_child(kopf)
	fl.clear()
	for s in [1.0, -1.0]:
		var k := Node3D.new()
		k.position = Vector3(0.036 * s, 0.205, 0.03)
		n.add_child(k)
		k.scale = Vector3(s, 1, 1)
		k.add_child(HdProps.make("Norbert_Fluegel", Vector3.ZERO))
		fl.append(k)
	feuer = Drache._feuer(26, 0.42, true)
	feuer.position = Vector3(0, 0.075, 0.21)
	feuer.scale = Vector3.ONE * 0.16
	var pm := feuer.process_material as ParticleProcessMaterial
	pm.initial_velocity_min = 2.4
	pm.initial_velocity_max = 3.6
	pm.emission_sphere_radius = 0.02
	(feuer.draw_pass_1 as QuadMesh).size = Vector2.ONE * 0.42
	feuer.emitting = false
	kopf.add_child(feuer)
	schein = OmniLight3D.new()
	schein.light_color = Color(1.0, 0.55, 0.2)
	schein.light_energy = 0.0
	schein.omni_range = 3.5
	schein.position = Vector3(0, 0.1, 0.35)
	kopf.add_child(schein)
	n.global_position = Vector3(p.x, _boden(p), p.z)
	n.rotation.y = 0.8
	zustand = "sitzt"
	ruhe = 3.0

func _boden(p: Vector3) -> float:
	return g.castle.ground_at(p.x, p.z, Y + 1.0)

func _weit(p := Vector3.INF) -> float:
	if not is_instance_valid(n):
		return 999.0
	var q: Vector3 = g.filch.global_position if p == Vector3.INF else p
	return Vector2(q.x - n.global_position.x, q.z - n.global_position.z).length()

func _eimer_nehmen() -> void:
	hat_eimer = true
	var e := HdProps.make("Eimer_Wasser", Vector3.ZERO)
	var s: Vector3 = HdProps.size("Eimer_Wasser")
	e.scale = Vector3.ONE * EIMER_GR / maxf(0.01, s.y)
	g.filch.carry(e, Vector3(0, 0.80, 0.42))
	g.bubble(g.filch, "Schnaps mit Hühnerblut. Riecht wie die Weihnachtsfeier.", 2.8, 2.25)
	if not g.ruf.wege.has("norbert_tipp"):
		g.ruf.wege["norbert_tipp"] = 1
		g.ui.tip("Schleichen [C], bis Norbert höchstens zehn Schritte weg ist. Eimer hinstellen und zurückgehen.", 5.0)

func _eimer_hin() -> void:
	hat_eimer = false
	var e: Node3D = g.filch.drop_carried()
	add_child(e)
	var p: Vector3 = g.filch.global_position + g.filch.forward() * 0.7
	e.global_position = Vector3(p.x, _boden(p), p.z)
	e.rotation = Vector3.ZERO
	eimer = e
	trank = 0.0
	g.audio.play("clank", -6.0, 0.7)
	g.bubble(g.filch, "So. Und jetzt bin ich ein Busch.", 2.2, 2.25)

func _eimer_auf() -> void:
	if is_instance_valid(eimer):
		eimer.queue_free()
	eimer = null
	_eimer_nehmen()

func _spei(sek := 0.7) -> void:
	feuer.emitting = true
	spei_t = sek
	g.audio.play("zischen", -8.0, 1.5)

func _abflug() -> void:
	var best := platz
	var bd := -1.0
	for i in PLAETZE.size():
		if i == platz:
			continue
		var d: float = Vector2(PLAETZE[i].x - g.filch.global_position.x, PLAETZE[i].z - g.filch.global_position.z).length()
		var h: float = Vector2(PLAETZE[i].x - n.global_position.x, PLAETZE[i].z - n.global_position.z).length()
		var wert := d - maxf(0.0, h - 14.0) * 1.2 + randf() * 3.0
		if wert > bd:
			bd = wert
			best = i
	platz = best
	von = n.global_position
	nach = Vector3(PLAETZE[best].x, _boden(PLAETZE[best]), PLAETZE[best].z)
	flug = 0.0
	flug_d = maxf(1.0, von.distance_to(nach) / 7.0)
	zustand = "fliegt"
	g.audio.play("whoosh", -8.0, 1.4)
	g.bubble(g.filch, ["Hiergeblieben, du … Handtasche!", "Er FLIEGT! Seit wann fliegt der?!", "Schuhe ausziehen wäre besser gewesen."].pick_random(), 2.0, 2.25)

func _process(dt: float) -> void:
	if g == null or g.state != "play":
		return
	if wache != "":
		_wache_tick(dt)
	if not is_instance_valid(n):
		return
	t += dt
	var F: Actor = g.filch
	var d := _weit()
	var schlag := 0.0          # Flügel: 0 angelegt, 1 schlägt
	spei_t = maxf(0.0, spei_t - dt)
	if spei_t <= 0.0:
		feuer.emitting = false
	schein.light_energy = lerpf(schein.light_energy, 2.6 if spei_t > 0.0 else 0.0, 1.0 - exp(-14.0 * dt))
	var kn := 0.0              # Kopf nicken
	var kg := 0.0              # Kopf drehen
	match zustand:
		"sitzt":
			ruhe -= dt
			var eim: bool = is_instance_valid(eimer) and _weit(eimer.global_position) < 11.0
			var laut: float = 7.0 if F.speed > 3.6 else (4.2 if not F.sneaking and F.speed > 0.3 else 1.7)
			kg = clampf(wrapf(atan2(F.global_position.x - n.global_position.x, F.global_position.z - n.global_position.z) - n.rotation.y, -PI, PI), -0.9, 0.9) if d < 9.0 else 0.5 * sin(t * 0.7)
			if d < laut and not g.control_lock:
				if d < 2.4 and spei_t <= 0.0 and ruhe < 2.0:
					n.rotation.y = atan2(F.global_position.x - n.global_position.x, F.global_position.z - n.global_position.z)
					_spei()
					g.hurt(6.0, "Norbert hat gespuckt")
					g.bubble(F, "Meine AUGENBRAUEN!", 1.8, 2.25)
				_abflug()
			elif eim and ruhe < 1.5 and F.global_position.distance_to(eimer.global_position) > 3.4:
				zustand = "geht"
				ruhe = 0.0
			elif ruhe <= 0.0:
				ruhe = randf_range(3.0, 6.0)
				if randf() < 0.4 and d < 25.0:
					_spei(0.5)
		"fliegt":
			flug += dt / flug_d
			var k := smoothstep(0.0, 1.0, minf(flug, 1.0))
			n.global_position = von.lerp(nach, k) + Vector3(0, sin(minf(flug, 1.0) * PI) * 2.6 + 0.12 * sin(t * 17.0) * sin(minf(flug, 1.0) * PI), 0)
			n.rotation.y = lerp_angle(n.rotation.y, atan2(nach.x - von.x, nach.z - von.z), 1.0 - exp(-7.0 * dt))
			schlag = 1.0
			if flug >= 1.0:
				zustand = "sitzt"
				ruhe = 2.6
		"geht":
			if not is_instance_valid(eimer):
				zustand = "sitzt"
			else:
				var z: Vector3 = eimer.global_position - n.global_position
				z.y = 0
				if z.length() < 0.62:
					zustand = "trinkt"
					trank = 0.0
				else:
					var v := z.normalized()
					n.rotation.y = lerp_angle(n.rotation.y, atan2(v.x, v.z), 1.0 - exp(-6.0 * dt))
					n.global_position += v * dt * 1.25
					n.global_position.y = _boden(n.global_position) + absf(sin(t * 9.0)) * 0.03
					rumpf.rotation.z = 0.10 * sin(t * 9.0)
				_schreck(F, d)
		"trinkt":
			trank += dt
			kn = 0.75 + 0.12 * sin(t * 10.0)
			if int(trank * 1.4) != int((trank - dt) * 1.4):
				g.audio.play("schlupp", -12.0, 1.3)
			_schreck(F, d)
			if trank > 5.0 and zustand == "trinkt":
				zustand = "schlaeft"
				g.bubble(F, "Er schläft. Wie ein Baby. Ein Baby mit FAHNE.", 3.0, 2.25)
				g.audio.play("schnarchen", -12.0, 1.7)
		"schlaeft", "getragen":
			kn = 0.55 + 0.05 * sin(t * 2.0)
			hicks -= dt
			if hicks <= 0.0:
				hicks = randf_range(3.0, 5.5)
				_spei(0.22)
				if zustand == "getragen":
					g.bubble(F, ["*hicks*", "Nicht in den BART!", "*hicks* … Das war er. Nicht ich."].pick_random(), 1.4, 2.25)
	# Haltung
	rumpf.rotation.z = lerpf(rumpf.rotation.z, 0.0, 1.0 - exp(-8.0 * dt)) if zustand != "geht" else rumpf.rotation.z
	rumpf.scale.y = 1.0 + 0.02 * sin(t * 2.4)
	kopf.rotation.x = lerpf(kopf.rotation.x, kn, 1.0 - exp(-7.0 * dt))
	kopf.rotation.y = lerp_angle(kopf.rotation.y, kg, 1.0 - exp(-5.0 * dt))
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		var ziel_z := (0.55 + 0.75 * sin(t * 17.0)) if schlag > 0.0 else 0.62 + 0.03 * sin(t * 2.4)
		var ziel_y := 0.0 if schlag > 0.0 else 1.05                 # angelegt: nach hinten geklappt
		fl[i].rotation.z = lerpf(fl[i].rotation.z, ziel_z * s, 1.0 - exp(-22.0 * dt))
		fl[i].rotation.y = lerpf(fl[i].rotation.y, ziel_y * s, 1.0 - exp(-9.0 * dt))

func _schreck(F: Actor, d: float) -> void:
	if g.control_lock:
		return
	if d < (5.0 if F.speed > 3.6 else (2.6 if not F.sneaking and F.speed > 0.3 else 1.1)):
		_abflug()

func _heben() -> void:
	zustand = "getragen"
	hicks = 2.0
	g.filch.carry(n, Vector3(0, 0.92, 0.36))
	n.rotation = Vector3(0, PI / 2, 0)
	if is_instance_valid(eimer):
		eimer.queue_free()
	eimer = null
	g.bubble(g.filch, "Komm, du kleines Feuerzeug. Zurück zu Mami.", 2.6, 2.25)

func _abgeben() -> void:
	laeuft = true
	g.control_lock = true
	var hp: Vector3 = HUETTE + Vector3(-0.4, 0, -0.2)
	var ha: Npc = g.make_npc("g_hagrid", hp, 0.0, "teacher")
	ha.face_point(g.filch.global_position)
	await g.say([["hagrid", "NORBERT! Mein Kleiner! Mami hat sich solche SORGEN gemacht!"], ["filch", "Er hat gespuckt. Feuer. Auf MICH. Und dann hat er sich an mich gekuschelt. Ich weiß nicht, was schlimmer war."],
		["hagrid", "Der wächst so schnell, Argus. Drei Wochen, und er is' so lang wie die Hütte. Charlie Weasley nimmt ihn. In Rumänien. Sonnabend."], ["filch", "Sonnabend. Aha. Und wie kommt er da hin?"], ["hagrid", "Das … hätt ich jetz' nich' sagen sollen."]])
	g.filch.drop_carried()
	n.queue_free()
	n = null
	zustand = ""
	g.add_sickel(12, "Norbert zurückgebracht")
	if g.ruf.wege.has("norbert_still"):
		g.ruf.add_rescue(6, "Hagrid schreibt dem Schulrat einen Brief. Mit Tränenflecken.")
	else:
		g.ruf.add("lehrer", 2.0, "Hagrid erzählt überall, wie sanft Filch mit Tieren ist")
	g.erfolge.gib("norbert")
	g.control_lock = false
	if is_instance_valid(ha):
		ha.queue_free()
	laeuft = false
	_weiter(2)
	fr.refresh_day()

# ---------------- 3. Die Petze ----------------
func _petzen() -> void:
	laeuft = true
	await g.say([["draco", "Mr. Filch. Ich wüsste da etwas. Über Potter. Es kostet fünf Sickel."], ["filch", "Es kostet gleich fünf Stunden Pokale. MIT Zunge."],
		["draco", "Schon gut! Sonnabend, Mitternacht. Der höchste Turm. Potter und Granger. Mit einer Kiste. Und in der Kiste …"], ["filch", "… ist ein Strauß."], ["draco", "Ein was?"],
		["filch", "Mitternacht, sagst du. Und woher weißt DU, was um Mitternacht auf den Türmen los ist, Malfoy?"], ["draco", "…"]])
	if is_instance_valid(petze):
		petze.go([Vector3(-2.6, 0, -20.0)], 2.2)
	laeuft = false
	_weiter(3)
	g.ui.toast("Heute Nacht vor der Turmtür im dritten Stock.\n[font_size=18]Laterne aus. Nicht rühren.[/font_size]", 3.8)
	fr.refresh_day()

# ---------------- 4. Der Turm ----------------
func _lauern() -> void:
	g.control_lock = true
	await g.say([["filch", "Sie sind oben. Ich hör es. Zwei Paar Füße. Und etwas, das kratzt und rülpst."], ["filch", "Jetzt einfach hier stehen. Im Dunkeln. Wie früher. Meine zweitliebste Beschäftigung."]])
	g.control_lock = false
	wache = "lauert"
	wache_t = 9.0
	g.ui.tip("Laterne aus [L] und stillstehen, irgendwo auf der Galerie. Sobald sie nah sind: [E].", 6.0)
	fr._add({ "pos": func(): return _naechstes().global_position if _naechstes() else Vector3(0, -999, 0), "r": 2.7, "who": "filch", "immer": true, "rang": -30.0, "sound": "whoosh", "label": "PACKEN!", "cond": func(): return wache in ["kommen", "weg"] and not laeuft, "on_done": _gepackt })

func _naechstes() -> Npc:
	var b: Npc = null
	for k in kinder:
		if is_instance_valid(k) and (b == null or k.global_position.distance_to(g.filch.global_position) < b.global_position.distance_to(g.filch.global_position)):
			b = k
	return b

func _wache_tick(dt: float) -> void:
	if laeuft or g.control_lock:
		return
	var F: Actor = g.filch
	if an.zone_of(F.global_position) != "treppen" or absf(F.global_position.y - GAL) > 2.0:
		for k in kinder:
			if is_instance_valid(k):
				k.queue_free()
		kinder.clear()
		wache = ""
		g.ui.toast("Weg vom Posten. Zurück an die Turmtür.", 2.4)
		fr._add({ "pos": TURM + Vector3(-1.6, 0, 0), "r": 2.4, "who": "filch", "rang": -5.0, "label": "An der Turmtür lauschen", "on_done": _lauern })
		return
	wache_t -= dt
	match wache:
		"lauert":
			if wache_t <= 0.0:
				wache = "kommen"
				g.audio.play("quietsch", -8.0, 0.8)
				for i in 2:
					var k: Npc = g.make_npc(["g_harry", "g_hermine"][i], TURM + Vector3(0.45 - i * 0.9, 0, 0.35), -PI / 2, "student")
					k.go([Vector3(30.0, GAL, 21.6 + i * 0.8), Vector3(20.0, GAL, 21.4 + i * 0.8), Vector3(10.2, GAL, 21.2 + i * 0.8)], 1.35)
					kinder.append(k)
				kinder[0].say_bubble("Er ist weg! Wir haben es geschafft!", 3.0)
				wache_t = 0.0
		"kommen":
			var k := _naechstes()
			if k == null:
				return
			var d: float = k.global_position.distance_to(F.global_position)
			if wache_t < -4.0 and wache_t + dt >= -4.0:
				kinder[1].say_bubble("Harry … hast du den Umhang?", 3.0)
			if wache_t < -7.5 and wache_t + dt >= -7.5:
				kinder[0].say_bubble("Den hab ich oben … Oh nein.", 3.0)
			var licht: bool = F.lantern_mode == 0
			if d < 0.95:
				_gepackt()
			elif d < (10.0 if licht else (5.5 if F.speed > 0.4 and not F.sneaking else 0.0)):
				wache = "weg"
				k.say_bubble("FILCH!!" if not licht else "Da ist LICHT! Lauf!", 2.0)
				g.audio.play("alert", -8.0)
				for q in kinder:
					q.go([Vector3(10.2, GAL, 21.6)] if q.global_position.x < F.global_position.x or q.global_position.x < 27.0 else [TURM + Vector3(0, 0, 0.4)], 4.6)
			elif k.arrived() and wache_t < -6.0:
				_entwischt()
		"weg":
			var weg := true
			for q in kinder:
				if is_instance_valid(q) and not q.arrived():
					weg = false
			if weg:
				_entwischt()

func _entwischt() -> void:
	wache = ""
	for k in kinder:
		if is_instance_valid(k):
			k.queue_free()
	kinder.clear()
	g.bubble(g.filch, "Weg. WEG! … Na wartet. Ihr habt oben was vergessen. Ihr kommt wieder.", 3.4, 2.25)
	fr._add({ "pos": TURM + Vector3(-1.6, 0, 0), "r": 2.4, "who": "filch", "rang": -5.0, "label": "Noch einmal lauern", "on_done": _lauern })

func _gepackt() -> void:
	if laeuft:
		return
	laeuft = true
	wache = ""
	var F: Actor = g.filch
	F.set_lantern_mode(0)
	for i in kinder.size():
		if is_instance_valid(kinder[i]):
			kinder[i].path.clear()
	var p: Vector3 = F.global_position
	var ri := 1.0 if _naechstes().global_position.x > p.x else -1.0
	p.x = clampf(p.x, 11.5, 34.0)
	g.place_actor(F, Vector3(p.x, GAL + 0.05, 21.8), PI / 2 * ri)
	for i in kinder.size():
		kinder[i].set_solid(false)
		kinder[i].global_position = Vector3(p.x + ri * 1.5, GAL, 21.4 + i * 0.75)
		kinder[i].face(-PI / 2 * ri)
	g.cine_begin()
	g.cine_shot(Vector3(p.x + ri * 0.7, GAL + 1.85, 19.9 - 0.2), Vector3(p.x + ri * 0.7, GAL + 1.35, 21.9), 62.0)
	g.audio.play("alert", -4.0)
	await g.say([["filch", "Soso. Soso, soso. Da STECKEN wir aber in Schwierigkeiten."], ["harry", "Wir … haben Sterne geguckt."], ["filch", "Es ist BEWÖLKT, Potter."], ["hermine", "Theoretisch. Wir haben sie uns theoretisch angeguckt."]])
	var dr: Npc = g.make_npc("g_draco", Vector3(p.x - ri * 2.6, GAL, 22.6), PI / 2 * ri, "student")
	dr.set_solid(false)
	dr.go([Vector3(p.x - ri * 1.0, GAL, 22.7)], 1.6)
	await g.say([["draco", "Ha! Ich hab's Ihnen doch GESAGT, Mr. Filch!"], ["filch", "Stimmt. Und jetzt sag mir noch, wie spät es ist."], ["draco", "Zwölf Uhr … oh."], ["filch", "Drei. DREI auf einmal! Mrs. Norris, hol das gute Notizbuch!"]])
	var still: bool = g.ruf.wege.has("norbert_still")
	var w: int = await g.choose("McGonagall fragt gleich: „Was wollten sie da oben?“", ["„Sterne gucken. Theoretisch.“", "„Einen Drachen verschicken. Von Hagrid.“"], "Hagrid hat den ganzen Abend geweint. Man hört es bis zum See.", false)
	await g.say([["mcgonagall", "Fünfzig Punkte Abzug. Für JEDEN. Und Strafarbeit. Mr. Filch, was hatten die drei da oben zu suchen?"]])
	if w != 1:
		await g.say([["filch", "Sterne, Professor. Sie wollten Sterne gucken."], ["mcgonagall", "Bei Regen?"], ["filch", "Die Jugend von heute. Kein Verstand."]])
		g.ruf.add_rescue(10, "Hagrid hat gehört, was Filch NICHT gesagt hat")
	else:
		await g.say([["filch", "Ein DRACHE, Professor! In einer Kiste! Aus Hagrids Hütte!"], ["mcgonagall", "Ein Drache. Natürlich, Argus. Gehen Sie zu Bett."], ["filch", "Aber … er hat mir die AUGENBRAUEN …!"]])
		g.add_ansehen(-1.0, "McGonagall glaubt kein Wort")
	g.add_sickel(20, "Drei Schüler, eine Nacht, hundertfünfzig Punkte")
	g.add_ansehen(6.0, "Rekord: hundertfünfzig Punkte in einer Nacht")
	g.ruf.add("schueler", -3.0, "Gryffindor ist nicht begeistert. Slytherin auch nicht.")
	g.erfolge.gib("turmnacht")
	g.cine_end()
	for k in kinder + [dr]:
		if is_instance_valid(k):
			k.queue_free()
	kinder.clear()
	laeuft = false
	_weiter(4)
	if still:
		g.ui.toast("[b]Norbert ist in Rumänien.[/b] Hagrid winkt jetzt immer, wenn er Filch sieht. Mit beiden Armen.", 4.4)
	else:
		g.ui.toast("[b]Norbert ist in Rumänien.[/b] Und Filchs Augenbrauen wachsen nach.", 4.0)
