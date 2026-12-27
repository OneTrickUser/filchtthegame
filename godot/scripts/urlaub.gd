# Urlaub: Bonusgeschichte aus dem Hauptmenü. Dumbledore hat Filch in die Ferien geschickt – ans Meer, unter Muggel.
# Filch erholt sich, indem er arbeitet: Handtücher räumen, Müll sammeln, Löcher zuschütten. Dann klaut eine Möwe den Schlüsselbund,
# und Mrs. Norris muss ihn zurückholen. Schreibt NIE den Spielstand der Geschichte, nur das beste Ergebnis im Fortschritt.
class_name Urlaub
extends RefCounted

const MUELL := [
	["Muell_Flasche", Vector3(-19.5, 0, -14.0), "Eine Flasche. Ohne Post drin. Nicht mal DAS."],
	["Papierknaeuel", Vector3(3.8, 0, -13.5), "Zeitungspapier. Riecht nach Kabeljau und Verfall."],
	["Fisch_Pommes", Vector3(25.0, 0, -4.2), "Halb gegessen! HALB! Das ist kein Müll, das ist ein Charakterfehler."],
	["Eistuete", Vector3(-7.6, 0, -3.4), "Eis auf dem Pflaster. Zwanzig Minuten, und es ist Teil des Pflasters."],
	["Bonbonpapier", Vector3(1.4, 0, -27.0), "Bonbonpapier. Überall auf der Welt dasselbe Bonbonpapier."],
	["Muell_Flasche", Vector3(33.5, 0, -23.5), "Leergut. In freier Wildbahn."],
	["Papierknaeuel", Vector3(-1.6, 0, -49.0), "Mitten auf der Brücke. Da war jemand STOLZ drauf."],
	["Bonbonpapier", Vector3(-28.0, 0, -17.0), "Noch eins. Ich folge der Spur. Am Ende sitzt ein Kind."]]
const LOECHER := [Vector3(-14.0, 0, -18.0), Vector3(-7.2, 0, -22.6), Vector3(-17.4, 0, -22.2)]
const TUCH_SPRUCH := ["Reserviert seit halb sechs! Kein Mensch weit und breit. Nur FROTTEE.", "Auf dem steht „Heinz“. Heinz ist nicht hier. Heinz' Handtuch ist hier.",
	"Noch eins. Das ist keine Erholung, das ist LANDNAHME.", "Weg damit. Eine Liege ist zum Liegen da. Steht ja drauf. Quasi.", "Ein Handtuch mit Anker. Der hat auch nicht geholfen.", "Und das letzte. Alle Liegen frei. Es ist wunderschön."]
# Der Admiral: Rastplätze der Diebin, immer weiter hinaus
const RAST := [Vector3(12.0, 0, -22.6), Vector3(-5.6, 0, -13.6), Vector3(1.6, 0, -20.0), Vector3(-1.5, 0, -39.0), Vector3(4.2, 0, -70.4)]
const KIND_LOCH := ["Wir graben nach AUSTRALIEN!", "Das ist kein Loch. Das ist ein HAFEN.", "Da soll Papa reinfallen."]
const KIND_ZU := ["Och Mann! Wir waren schon fast in Neuseeland!", "Na toll. Jetzt haben die Krebse keine Wohnung.", "Papa hätte so lustig geguckt …"]

var g
var see: Seebad
var its: Array = []
var npcs := {}
var moewen: Array = []
var admiral: Moewe
var tuecher := 0
var muell := 0
var traegt := 0
var loecher := 0
var erh := 5                    # Erholungswert in Prozent (steigt durch Arbeit)
var stapel: Node3D
var zustand := "ordnung"
var treffer := 0
var verscheucht := 0            # so oft war die Katze zu laut
var rast_i := 0
var schluessel: Node3D
var uhr := 0.0
var meld := ""
var rausch: AudioStreamPlayer
var fuss_t := 0.0
var liege_zu := {}

func _init(game) -> void:
	g = game

func run(_start := 0) -> void:
	see = g.seebad
	rausch = AudioStreamPlayer.new()
	rausch.stream = load("res://audio/meer.wav")
	rausch.volume_db = -14.0
	rausch.bus = "Effekte"
	see.root.add_child(rausch)
	rausch.play()
	while true:
		await _tag()

func _it(o: Dictionary) -> Dictionary:
	var i: Dictionary = g.add_interact(o)
	its.append(i)
	return i

func _weg(i: Dictionary) -> void:
	g.remove_interact(i)
	its.erase(i)

func _y(p: Vector3) -> Vector3:
	return Vector3(p.x, see.ground_at(p.x, p.z, 0.0), p.z)

func _npc(key: String, datei: String, p: Vector3, yaw: float, art := "adult", nm := "") -> Npc:
	var n: Npc = g.make_npc(datei, _y(p), yaw, art)
	n.base_yaw = yaw
	n.set_map(nm if nm != "" else "Urlauber", nm != "")
	npcs[key] = n
	return n

func _sitz(n: Npc, h: float) -> void:
	n.rig.sit = 1.0
	n.rig.seat_h = h
	n.turn_body = false

func erholung(n: int, warum := "") -> void:
	erh = clampi(erh + n, 0, 100)
	g.ui.toast("Erholung %+d %%%s" % [n, "  –  " + warum if warum != "" else ""], 2.2)

# ---------------- Aufbau eines Urlaubstags ----------------
func _leeren() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	for n in npcs.values() + moewen:
		if is_instance_valid(n):
			n.queue_free()
	npcs.clear()
	moewen.clear()
	for n in liege_zu.values():
		if is_instance_valid(n):
			n.queue_free()
	liege_zu.clear()
	if is_instance_valid(schluessel):
		schluessel.queue_free()
	if is_instance_valid(stapel):
		stapel.queue_free()
	tuecher = 0; muell = 0; traegt = 0; loecher = 0; erh = 5; treffer = 0; verscheucht = 0; rast_i = 0; uhr = 0.0; meld = ""; zustand = "ordnung"

func _aufstellen() -> void:
	_npc("wirtin", "b_wirtin", Vector3(-0.2, 0, 2.2), PI, "adult", "Mrs. Pickering")
	_npc("kurt", "b_kurt", Vector3(27.0, 0, -4.6), PI, "adult", "Mr. Heinz Boggs")
	_npc("mutter", "mum", Vector3(30.4, 0, -19.6), PI * 0.8)
	_npc("k1", "kid1", LOECHER[0] + Vector3(1.0, 0, 0.4), -1.9, "student")
	_npc("k2", "kid2", LOECHER[1] + Vector3(-1.0, 0, 0.3), 1.8, "student")
	_npc("k3", "kid3", LOECHER[2] + Vector3(0.9, 0, -0.5), -1.2, "student")
	_npc("k4", "kid4", Vector3(7.0, 0, -4.2), 0.5, "student")
	var eis := HdProps.make("Eistuete", Vector3.ZERO)
	npcs.k4.in_hand(eis, Vector3.ZERO)
	for i in 3:
		(npcs["k%d" % (i + 1)] as Npc).rig.crouch = 1.0
	for e in [[Vector3(-24.0, 5.0, -34.0), 13.0, 0.30], [Vector3(14.0, 7.0, -30.0), 17.0, -0.24], [Vector3(-4.0, 8.0, -62.0), 11.0, 0.34], [Vector3(66.0, 16.0, -58.0), 9.0, 0.4]]:
		var m := Moewe.new(1.25)
		m.kreist = true
		m.mitte = e[0]
		m.radius = e[1]
		m.tempo = e[2]
		moewen.append(m)
		g.lnode(m)
	for p in [Vector3(-26.0, 0, -24.4), Vector3(-23.6, 0, -25.6), Vector3(17.6, 0, -25.4), Vector3(35.0, 0, -15.0), Vector3(-6.8, 0, -69.4), Vector3(2.0, 0, -30.0)]:
		var m := Moewe.new(1.15)
		moewen.append(m)
		g.lnode(m)
		m.global_position = _y(p)
		m.rast = [_y(p), _y(p + Vector3(5.5, 0, 1.5) * (-1.0 if p.x > 0 else 1.0))]
	admiral = Moewe.new(1.55)
	g.lnode(admiral)
	moewen.append(admiral)
	admiral.global_position = Vector3(8.9, 2.42, -2.6)           # sitzt auf dem Dach des Eiswagens
	stapel = Node3D.new()
	g.lnode(stapel)
	stapel.global_position = Vector3(18.0, 0, -4.7)

func _loch(p: Vector3) -> Node3D:
	var n := Node3D.new()
	var sand := HdProps.material("Sand_Nass")
	var t := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.36
	tm.outer_radius = 0.78
	t.mesh = tm
	t.scale.y = 0.6
	t.material_override = sand
	n.add_child(t)
	var d := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.46
	cm.bottom_radius = 0.46
	cm.height = 0.02
	d.mesh = cm
	d.position.y = 0.025
	d.material_override = HdMat.paint(Color(0.10, 0.075, 0.045), "rock_face_03", 2.0)
	n.add_child(d)
	var h := HdProps.make("Schaeufelchen", Vector3(0.7, 0.06, 0.55), randf() * TAU)
	n.add_child(h)
	g.lnode(n)
	n.global_position = _y(p)
	return n

func _muell_yaw(i: int) -> float:
	return float(i) * 1.7

func _ordnung() -> void:
	for i in see.liegen.size():
		var t: Node3D = see.liegen[i]
		t.visible = true
		var o := {}
		o = _it({ "pos": t.global_position + Vector3(0, 0, 0), "r": 1.6, "hold": 0.8, "label": "Handtuch von der Liege räumen", "on_done": func(): _tuch(t) })
	for i in MUELL.size():
		var e: Array = MUELL[i]
		var n: MeshInstance3D = HdProps.make(e[0], Vector3.ZERO, _muell_yaw(i))
		g.lnode(n)
		n.global_position = _y(e[1]) + Vector3.UP * 0.01
		if e[0] == "Eistuete":                       # liegt auf der Seite
			n.rotation.x = PI / 2
			n.global_position.y += 0.035
			n.scale = Vector3.ONE * 1.5
		elif e[0] == "Muell_Flasche":
			n.global_position.y += 0.02
		liege_zu["m%d" % i] = n
		_it({ "pos": n.global_position, "r": 1.4, "label": "Aufheben", "on_done": func():
			n.queue_free()
			liege_zu.erase("m%d" % i)
			traegt += 1
			g.audio.play("pickup", -6.0)
			g.bubble(g.filch, e[2], 3.0) })
	for p in Seebad.KOERBE:
		_it({ "pos": _y(p), "r": 1.5, "immer": true, "label": func(): return "In den Abfallkorb werfen (%d)" % traegt, "cond": func(): return traegt > 0, "on_done": func():
			muell += traegt
			erholung(traegt * 3, "%d Teile fachgerecht entsorgt" % traegt if traegt > 1 else "fachgerecht entsorgt")
			traegt = 0
			g.audio.play("clank", -10.0, 1.3) })
	for i in LOECHER.size():
		var n := _loch(LOECHER[i])
		liege_zu["l%d" % i] = n
		var kind: Npc = npcs["k%d" % (i + 1)]
		_it({ "pos": n.global_position, "r": 1.9, "hold": 1.6, "label": "Loch zuschütten", "sound": "", "on_done": func():
			liege_zu.erase("l%d" % i)
			n.queue_free()
			loecher += 1
			g.audio.play("splat", -12.0, 0.7)
			kind.rig.crouch = 0.0
			g.bubble(kind, KIND_ZU[i], 3.4)
			erholung(5, "Stolperfalle beseitigt")
			await g.wait(2.4)
			if is_instance_valid(kind) and zustand == "ordnung":
				kind.go([_y(Vector3(-10.6 + cos(i * 2.1) * 1.6, 0, -20.4 + sin(i * 2.1) * 1.6))], 2.2) })
	_it({ "pos": npcs.wirtin.global_position, "r": 1.7, "immer": true, "extra": true, "label": "Mrs. Pickering nach der Strandordnung fragen", "cond": func(): return zustand == "ordnung", "on_done": func():
		await g.say([["wirtin", ["Eine Strandordnung? Die ist '62 ins Meer geweht. Seitdem geht's allen prima.", "Trinken Sie doch einen Tee, Mr. Filch. Oder zwei. Aber hören Sie auf, meine Fußmatte auszurichten."].pick_random()], ["filch", ["Ins MEER geweht. Und niemand ist hinterher?!", "Die lag SCHIEF."].pick_random()]]) })
	_it({ "pos": npcs.k4.global_position, "r": 1.6, "immer": true, "extra": true, "label": "Eis kaufen", "cond": func(): return zustand == "ordnung", "on_done": func():
		var c: int = await g.choose("Eiswagen", ["Vanille", "Erdbeer", "Einmal OHNE, bitte"], "Am Eiswagen steht nur ein Kind. Der Eismann ist im Urlaub.")
		if c == 2:
			await g.say([["filch", "Einmal ohne."], ["schueler", "Ohne was?"], ["filch", "Ohne Kleckern."]])
			erholung(1)
		elif c >= 0:
			await g.say([["filch", "Das tropft."], ["schueler", "Das ist EIS."], ["filch", "Das ist ein WISCHAUFTRAG in Zeitlupe."]]) })
	_it({ "pos": _y(Vector3(-4.6, 0, -5.4)), "r": 1.3, "immer": true, "extra": true, "label": "Durch das Münzfernrohr sehen (gratis, klemmt)", "on_done": func(): await _fernrohr() })
	for i in see.liegen.size():
		var t: Node3D = see.liegen[i]
		_it({ "pos": t.global_position, "r": 1.4, "immer": true, "extra": true, "label": "Hinlegen und nichts tun", "cond": func(): return zustand == "ordnung" and not t.visible, "on_done": func(): await _liegen(t) })

func _fernrohr() -> void:
	g.control_lock = true
	g.cine_begin()
	g.cine_shot(Vector3(-4.6, 1.6, -6.4), Vector3(66.0, 13.0, -58.0), 14.0)
	await g.cine_wait(1.2)
	await g.ui.say([["filch", ["Ein Leuchtturm. EINE Lampe. EIN Knopf. Der Mann hat's geschafft.", "Der Leuchtturm ist unten schmutziger als oben. Typisch. Oben war wieder keiner.", "Kein einziger Schüler am Horizont. Ich schau noch mal."].pick_random()]])
	g.cine_end()
	g.control_lock = false

func _hinlegen(a: Actor, p: Vector3, yaw: float) -> void:
	a.setzen(p + Vector3(sin(yaw), 0, cos(yaw)) * 0.04, yaw, 0.30)

func _aufstehen(p: Vector3, yaw: float) -> void:
	var f: Actor = g.filch
	f.aufstehen()
	g.place_actor(f, _y(p + Vector3(sin(yaw), 0, cos(yaw)) * 1.1) + Vector3.UP * 0.05, yaw)
	g.set_camera_behind(f)

func _liegen(t: Node3D) -> void:
	g.control_lock = true
	var p := t.global_position
	var yaw := t.rotation.y
	await g.ui.fade(1.0, 0.3)
	_hinlegen(g.filch, p, yaw)
	g.cine_begin()
	g.cine_shot(p + Vector3(1.7, 1.25, -2.1), p + Vector3(0, 0.75, 0.1), 40.0)
	g.ui.fade(0.0, 0.4)
	await g.cine_wait(1.6)
	await g.ui.say([["filch", ["So. Ich liege. … Und jetzt? … JETZT?!", "Vierzig Jahre Rücken, und dann baut einer einen Stuhl, der das HINTERTEIL auf den Boden hängt.", "Ich höre einen Tropfen. Irgendwo tropft was. Ach. Das Meer."].pick_random()]])
	erholung(-4, "Nichtstun ist anstrengend")
	await g.ui.fade(1.0, 0.3)
	g.cine_end()
	_aufstehen(p, yaw)
	g.ui.fade(0.0, 0.4)
	g.control_lock = false

func _tuch(t: Node3D) -> void:
	t.visible = false
	g.audio.play("whoosh", -14.0, 0.8)
	var n := HdProps.make("Handtuch_Stapel", Vector3(0, tuecher * 0.12, 0), PI / 2 + randf_range(-0.15, 0.15), { "mat": { "Handtuch": HdProps.streifen(Color(0.74, 0.7, 0.62), Seebad.FARBEN[(tuecher + 3) % 6], 1.0, 0.0 if tuecher % 2 else 0.4, 0.05) } })
	n.scale.y = 0.9
	stapel.add_child(n)
	g.bubble(g.filch, TUCH_SPRUCH[tuecher], 3.0)
	tuecher += 1
	erholung(5, "eine Liege befreit")
	if tuecher == 3:
		_kurt()

func _kurt() -> void:
	var k: Npc = npcs.kurt
	await g.wait(1.5)
	while g.ui.dialog_active or g.control_lock:
		await g.get_tree().process_frame
	if zustand != "ordnung" or not is_instance_valid(k):
		return
	g.bubble(k, "HE! Sie da! MEIN HANDTUCH!", 3.0)
	k.go([Vector3(20.0, 0, -4.6), Vector3(16.0, 0, -5.4), _y(Vector3(16.0, 0, -10.6)), _y(g.filch.global_position + Vector3(0.6, 0, 1.4))], 2.9)
	var t := 0.0
	while not k.arrived() and t < 14.0 and k.global_position.distance_to(g.filch.global_position) > 1.8:
		await g.get_tree().process_frame
		t += g.get_process_delta_time()
	k.path = []
	if k.global_position.distance_to(g.filch.global_position) > 4.0:      # Filch ist längst woanders
		g.bubble(k, "Weg ist er. Mitsamt dem Frottee!", 3.0)
		return
	k.face_point(g.filch.global_position)
	await g.say([["kurt", "Diese Liege ist RESERVIERT. Seit halb sechs. Seit 1971, wenn man es genau nimmt."]])
	var c: int = await g.choose("Mr. Heinz Boggs, Dauergast", ["„Paragraph eins: Handtücher haben keinen Hintern.“", "„Beschlagnahmt. Abholung am Ende des Schuljahres.“", "„Schönes Handtuch. Selbst gewebt?“"], "Er ist rot. Teils aus Wut, teils aus Sonne.", false)
	match c:
		0:
			await g.say([["filch", "Paragraph eins: Eine Liege gehört dem, der liegt. Handtücher haben keinen HINTERN."], ["kurt", "Das … das ist bestechend. Wo steht das?"], ["filch", "Hier. Seit eben."]])
			erholung(8, "eine Regel erfunden")
		1:
			await g.say([["filch", "Beschlagnahmt. Abholung am Ende des Schuljahres."], ["kurt", "Welches Schuljahr?!"], ["filch", "Das ist die richtige Einstellung. Nachsitzen: morgen, acht Uhr, mit Eimer."], ["kurt", "… Um acht liegt da mein Handtuch."]])
			erholung(10, "Nachsitzen verteilt")
		_:
			await g.say([["filch", "Schönes … Handtuch. Selbst gewebt?"], ["kurt", "Von meiner Hilde. Gott hab sie selig. Sie hat immer gesagt: Heinz, geh doch wenigstens mal INS WASSER."], ["filch", "Und?"], ["kurt", "Zu nass."], ["filch", "Ein vernünftiger Mann."]])
			erholung(3, "ein Gespräch überstanden")
	k.go([_y(Vector3(16.0, 0, -10.6)), Vector3(16.0, 0, -5.4), Vector3(18.6, 0, -4.2)], 1.4)

# ---------------- Ablauf ----------------
func _tag() -> void:
	var ui: GameUI = g.ui
	_leeren()
	g.control_lock = true
	ui.show_hud(false)
	await ui.fade(1.0, 0.3)
	g._set_sky("meer")
	see.abend(false)
	g.dark_level = false
	g.solo = false
	g.no_switch = true
	g.cat_pinned = false
	g.active = g.filch
	ui.set_bonus("urlaub")
	_aufstellen()
	_ordnung()
	g.filch.set_lantern_mode(2)
	g.place_actor(g.filch, see.spots.start, PI)
	g.place_actor(g.cat, see.spots.start + Vector3(1.0, 0, 0.5), PI)
	g.set_camera_behind(g.filch)
	await ui.show_card("Eine Bonusgeschichte", "Urlaub", "Nach fünfundzwanzig Jahren ohne einen einzigen freien Tag\nhat Professor Dumbledore Argus Filch ans Meer geschickt.\nEs war keine Bitte.", 3.8)
	g.cine_begin()
	g.cine_shot(Vector3(-9.5, 2.6, -36.0), Vector3(4.0, 1.4, 0.0), 58.0)
	ui.fade(0.0, 0.9)
	await g.cine_wait(2.6)
	g.cine_shot(Vector3(0.6, 1.7, -3.4), Vector3(-0.9, 1.35, 1.2), 44.0)
	(npcs.wirtin as Npc).face_point(g.filch.global_position)
	await ui.say([
		["erzaehler", "Klamm-on-Sea. Ein Seebad der Muggel. Hier kann niemand zaubern, und es ist noch keinem aufgefallen."],
		["wirtin", "Mr. Filch! Ihr Zimmer ist fertig. Frühstück um acht, und tagsüber: erholen Sie sich!"],
		["filch", "Wie?"],
		["wirtin", "Na … hinlegen. Aufs Wasser gucken. NICHTS tun."],
		["filch", "Nichts. … Und wer passt so lange auf den Strand auf?"],
		["wirtin", "Niemand, Mr. Filch. Das ist ein STRAND."],
	])
	g.cine_shot(Vector3(6.5, 0.9, -8.2), Vector3(14.0, -1.4, -18.0), 48.0)
	await ui.say([
		["filch", "Niemand. … Handtücher auf leeren Liegen. Papier im Sand. LÖCHER. Da fällt doch jemand REIN!"],
		["filch", "Komm, meine Süße. Wir erholen uns jetzt. Und zwar GRÜNDLICH."],
	])
	g.cine_end()
	g.set_camera_behind(g.filch)
	g.control_lock = false
	ui.show_hud(true)
	ui.set_bonus("urlaub")
	ui.tip("Räum [b]Handtücher[/b] weg, wirf [b]Müll[/b] in die Körbe und schütte [b]Löcher[/b] zu. Filch erholt sich nur beim Arbeiten.", 9.0)
	while tuecher < see.liegen.size() or muell < MUELL.size() or loecher < LOECHER.size():
		await _bild()
	await _burg()
	await _diebstahl()
	while treffer < 3 or zustand != "zurueck":
		await _bild()
		_jagd()
	while zustand == "zurueck":
		await _bild()
	await _abend()
	await _ergebnis()

func _bild() -> void:
	await g.get_tree().process_frame
	var dt: float = minf(g.get_process_delta_time(), 0.05)
	if g.state != "play" or g.control_lock or g.ui.dialog_active:
		return
	uhr += dt
	_tafel()
	_schar(dt)
	_nass(dt)
	if zustand == "ordnung" and Engine.get_process_frames() % 500 == 0:
		var k: int = randi() % 3
		var n: Npc = npcs["k%d" % (k + 1)]
		if liege_zu.has("l%d" % k) and n.global_position.distance_to(g.filch.global_position) < 14.0:
			g.bubble(n, KIND_LOCH[k], 3.0)

func _tafel() -> void:
	var s := ""
	if zustand == "ordnung":
		s = "[b]Erholung: %d %%[/b]\nHandtücher geräumt: %d/%d\nMüll im Korb: %d/%d%s\nLöcher zugeschüttet: %d/%d" % [erh, tuecher, see.liegen.size(), muell, MUELL.size(), "  (in der Hand: %d)" % traegt if traegt > 0 else "", loecher, LOECHER.size()]
	elif zustand == "jagd":
		s = "[b]Der Schlüsselbund![/b]\nDie Möwe hat ihn. Anschleichen (%s) und anspringen!\nErwischt: %d/3" % [g.settings.name_von("sneak"), treffer]
	elif zustand == "zurueck":
		s = "Bring Filch seinen [b]Schlüsselbund[/b]. Er wartet auf der Promenade am Eiswagen."
	if s != meld:
		meld = s
		g.ui.set_objective(s)

# gewöhnliche Möwen: fliegen auf, wenn jemand zu nah kommt
func _schar(_dt: float) -> void:
	for m: Moewe in moewen:
		if m == admiral or m.kreist or m.fliegt or m.rast.is_empty():
			continue
		for a: Actor in [g.filch, g.cat]:
			if a.global_position.distance_to(m.global_position) < (1.5 if a.speed < 1.5 else 3.0):
				var z: Vector3 = m.rast[0] if m.global_position.distance_to(m.rast[0]) > 1.0 else m.rast[1]
				m.flieg(z, 0.0, 3.0)
				g.audio.play("moewe2", -12.0, randf_range(0.95, 1.1))
				break

# Brandung: nasse Schuhe
func _nass(dt: float) -> void:
	var p: Vector3 = g.active.global_position
	var drin: bool = p.z < Seebad.UFER + 0.4 and p.y < -2.0 and absf(p.x) < Seebad.RAND
	g.filch.wasser_mul = 0.6 if drin and g.active == g.filch else 1.0
	if not drin:
		fuss_t = 0.0
		return
	if fuss_t == 0.0:
		g.bubble(g.active, "Nass. Alles nass. Und SALZIG. Wer hat das genehmigt?" if g.active == g.filch else "FAUCH!", 2.6, 0.0 if g.active == g.filch else 0.9)
	fuss_t += dt
	if g.active.speed > 0.4 and fmod(fuss_t, 0.5) < dt:
		g.audio.play("splat", -18.0, 1.9)

func _burg() -> void:
	await g.wait(1.0)
	g.control_lock = true
	zustand = "szene"
	await g.ui.fade(1.0, 0.35)
	for i in 3:
		var n: Npc = npcs["k%d" % (i + 1)]
		n.path = []
		n.rig.crouch = 0.0
		n.global_position = _y(Vector3(-12.0 + i * 1.35, 0, -22.0 + absf(i - 1) * 0.35))
		n.face_point(Vector3(-10.6, 0, -18.4))
	g.place_actor(g.filch, _y(Vector3(-10.7, 0, -18.6)) + Vector3.UP * 0.03, PI)
	g.place_actor(g.cat, _y(Vector3(-9.6, 0, -18.4)) + Vector3.UP * 0.03, PI)
	g.cine_begin()
	g.cine_shot(Vector3(-7.4, -0.55, -18.0), Vector3(-10.9, -1.35, -20.6), 48.0)
	g.ui.fade(0.0, 0.5)
	await g.ui.say([["schueler", "Herr Aufseher? Können Sie unsere Burg angucken?"], ["filch", "Ich bin kein Aufseher. Ich bin im URLAUB."], ["schueler", "Sie haben einen Schlüsselbund mit vierzig Schlüsseln."], ["filch", "… Zeig her."]])
	var c: int = await g.choose("Eine Sandburg", ["„Tadellos. Vier Türme, keine Schüler.“", "„Der Nordturm ist schief.“", "„Und wer fegt das?“"], "Drei Kinder warten auf ein Urteil.", false)
	match c:
		0:
			await g.ui.say([["filch", "Vier Türme. Ein Graben. Zugbrücke fehlt, aber … tadellos. Und das Beste: keine Schüler drin."], ["schueler", "Wollen Sie der König sein?"], ["filch", "Nein. Der Hausmeister. Der König wechselt."]])
			erholung(10, "ein Schloss ohne Schüler")
		1:
			await g.ui.say([["filch", "Der Nordturm ist schief."], ["schueler", "Welcher ist der Nordturm?"], ["filch", "Der SCHIEFE. An dem bei uns fehlt auch ein Eimer Mörtel. Seit 1612."], ["schueler", "Bei Ihnen? Wohnen Sie in einem SCHLOSS?"], ["filch", "Ich WISCHE in einem Schloss. Das ist nicht dasselbe. Es ist größer."]])
			erholung(7, "Bauabnahme")
		_:
			await g.ui.say([["filch", "Und wer fegt das?"], ["schueler", "Die Flut. Jeden Abend um sechs."], ["filch", "… Jeden Abend? Alles? Von ALLEIN?"], ["filch", "Das Meer … ist der beste Hausmeister, den ich je gesehen habe."]])
			erholung(12, "einen Kollegen gefunden")
	g.cine_end()

func _schluessel_an(ort: Node3D, p: Vector3) -> void:
	if not is_instance_valid(schluessel):
		schluessel = HdProps.make("Schluesselbund", Vector3.ZERO)
	if schluessel.get_parent():
		schluessel.get_parent().remove_child(schluessel)
	ort.add_child(schluessel)
	schluessel.position = p
	schluessel.scale = Vector3.ONE

func _diebstahl() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.35)
	for i in its.duplicate():
		_weg(i)
	var tisch := Vector3(12.6, 0, -4.2)
	g.place_actor(g.filch, tisch, PI)
	g.place_actor(g.cat, tisch + Vector3(1.1, 0, 0.3), PI * 0.9)
	(npcs.k4 as Npc).global_position = Vector3(6.6, 0, -4.0)
	admiral.global_position = tisch + Vector3(-1.2, 0.0, -0.6)
	admiral.yaw = PI / 2
	_schluessel_an(g.level_root, Vector3.ZERO)
	schluessel.global_position = tisch + Vector3(-0.62, 0.03, -0.75)
	var fisch := HdProps.make("Fisch_Pommes", Vector3.ZERO, 0.4)
	g.lnode(fisch)
	fisch.global_position = tisch + Vector3(0.1, 0.0, -0.8)
	g.cine_begin()
	g.cine_shot(tisch + Vector3(1.6, 1.0, -3.2), tisch + Vector3(-0.2, 0.75, -0.2), 46.0)
	ui.fade(0.0, 0.5)
	await ui.say([["filch", "Der Strand ist sauber. Die Liegen sind leer. … Es ist so schön, ich könnte GLATT hierbleiben."], ["filch", "Fisch und Pommes, meine Süße. Leg ich mal kurz die Schlüssel ab …"]])
	g.cine_shot(tisch + Vector3(0.5, 0.45, -2.1), tisch + Vector3(-0.9, 0.22, -0.6), 40.0)
	await g.cine_wait(0.9)
	g.audio.play("moewe2", -4.0)
	admiral.flieg(schluessel.global_position + Vector3(-0.12, 0, 0), 0.7, 0.25)
	await g.cine_wait(0.8)
	g.audio.play("clank", -8.0, 1.6)
	_schluessel_an(admiral.leib, Vector3(0, 0.20, 0.30))
	await g.cine_wait(0.3)
	g.cine_shot(tisch + Vector3(3.2, 1.5, -1.6), Vector3(9.0, 1.2, -12.0), 56.0)
	g.audio.play("moewe0", -2.0)
	admiral.flieg(_y(RAST[0]), 3.4, 4.0)
	await g.cine_wait(1.7)
	g.filch.yaw = PI
	await ui.say([["filch", "MEINE SCHLÜSSEL! Das ist der Schlüssel zum KERKER! Du … du gefiederter PEEVES!"], ["wirtin", "Ach, das ist der Admiral. Der klaut alles. Letzten Sommer hatte er ein Gebiss."], ["filch", "Mrs. Norris. … FASS."]])
	fisch.queue_free()
	g.cine_end()
	zustand = "jagd"
	rast_i = 0
	treffer = 0
	g.solo = true
	g.cat_pinned = true
	g.filch.input_dir = Vector3.ZERO
	g.active = g.cat
	ui.show_hud(true)
	ui.set_bonus("katze")
	g.place_actor(g.cat, Vector3(14.6, 0, -5.4), PI)
	g.set_camera_behind(g.cat)
	g.control_lock = false
	g.sneak_on = false
	ui.tip("Du bist jetzt [b]Mrs. Norris[/b]. Wer rennt, scheucht den Admiral auf. [b]Schleich[/b] dich an und spring ihn mit [b]E[/b] an.", 8.0)
	g.add_marker(func(): return admiral.global_position if is_instance_valid(admiral) else Vector3.ZERO, 1.1)
	_it({ "pos": func(): return admiral.global_position, "r": 1.5, "who": "cat", "immer": true, "label": "ANSPRINGEN!", "cond": func(): return zustand == "jagd" and not admiral.fliegt, "on_done": func(): _sprung() })

func _jagd() -> void:
	if zustand != "jagd" or admiral.fliegt or g.control_lock:
		return
	var d: float = g.cat.global_position.distance_to(admiral.global_position)
	if d < 4.6 and g.cat.speed > 2.3:
		verscheucht += 1
		g.bubble(admiral, ["KJAAAH!", "KIAH-KIAH-KIAH!", "*lacht. Möwen lachen wirklich.*"].pick_random(), 2.0, 0.7)
		g.audio.play("moewe0", -4.0)
		_weiter()
		if verscheucht in [1, 4]:
			g.ui.toast("Zu schnell! Schleichen – dann merkt sie nichts.", 3.0)

func _weiter() -> void:
	rast_i = (rast_i + 1) % RAST.size()
	admiral.flieg(_y(RAST[rast_i]))

func _sprung() -> void:
	treffer += 1
	g.cat.velocity = Vector3.UP * 3.6
	g.audio.play("meow", -3.0, 0.9)
	g.audio.play("moewe1", -4.0, 1.15)
	for i in 5:
		var f := HdProps.make("Feder_Weiss", Vector3.ZERO, randf() * TAU)
		g.lnode(f)
		f.global_position = admiral.global_position + Vector3(randf_range(-0.3, 0.3), 0.4, randf_range(-0.3, 0.3))
		var tw: Tween = g.create_tween()
		tw.set_parallel(true)
		tw.tween_property(f, "global_position", admiral.global_position + Vector3(randf_range(-0.9, 0.9), 0.03, randf_range(-0.9, 0.9)), randf_range(1.0, 2.0))
		tw.tween_property(f, "rotation:y", f.rotation.y + 5.0, 2.0)
		tw.chain().tween_interval(8.0)
		tw.chain().tween_callback(f.queue_free)
	if treffer < 3:
		g.bubble(admiral, ["KRÄH?! KATZE!", "KIAAAH! Meins! MEINS!"][treffer - 1], 2.4, 0.7)
		_weiter()
		return
	# losgelassen: die Schlüssel liegen da, der Admiral gibt auf
	var p := admiral.global_position
	_schluessel_an(g.level_root, Vector3.ZERO)
	schluessel.global_position = p + Vector3(0, 0.03, 0)
	g.audio.play("clank", -4.0, 1.2)
	admiral.flieg(Vector3(66.0, 23.6, -58.0), 9.0, 6.0)
	zustand = "fallen"
	for m in g.markers.duplicate():
		g.remove_marker(m)
	g.add_marker(schluessel.global_position, 0.8)
	_it({ "pos": schluessel.global_position, "r": 1.3, "who": "cat", "label": "Schlüsselbund ins Maul nehmen", "on_done": func():
		for m in g.markers.duplicate():
			g.remove_marker(m)
		schluessel.visible = false
		g.audio.play("pickup", -4.0)
		g.bubble(g.cat, "Mrrrrau.", 2.0, 0.8)
		zustand = "zurueck"
		g.add_marker(g.filch.global_position, 2.4)
		_it({ "pos": g.filch.global_position, "r": 1.7, "who": "cat", "label": "Argus den Schlüsselbund bringen", "on_done": func(): zustand = "abend" }) })

func _abend() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	for m in g.markers.duplicate():
		g.remove_marker(m)
	for i in its.duplicate():
		_weg(i)
	(g.filch as Actor).face_yaw(atan2(g.cat.global_position.x - g.filch.global_position.x, g.cat.global_position.z - g.filch.global_position.z)) if g.filch.has_method("face_yaw") else null
	await ui.say([["filch", "Alle vierzig! Und nur EINER angeknabbert. … Du bist die beste Angestellte, die dieses Schloss je hatte."]])
	erholung(100 - erh if erh > 88 else 12, "vierzig Schlüssel, vollzählig")
	await ui.fade(1.0, 0.6)
	ui.show_hud(false)
	g._set_sky("meerabend")
	see.abend(true)
	g.solo = true
	g.active = g.filch
	var st: Array = []
	var a := Seebad.PAV + Vector3(-0.75, 0, -1.7)
	for k in 2:
		var l := HdProps.make("Liegestuhl", a + Vector3(k * 1.5, 0, 0), PI + (0.12 if k == 0 else -0.12))
		g.level_root.add_child(l)
		st.append(l)
	_hinlegen(g.filch, a, PI + 0.12)
	g.place_actor(g.cat, a + Vector3(0.72, 0.02, -0.55), PI)
	var w: Npc = npcs.wirtin
	w.global_position = a + Vector3(2.6, 0, 1.1)
	w.face_point(a)
	(npcs.kurt as Npc).global_position = a + Vector3(1.5, 0, -0.04)
	(npcs.kurt as Npc).face(PI - 0.12)
	_sitz(npcs.kurt, 0.30)
	g.cine_begin()
	g.cine_shot(a + Vector3(1.1, 1.9, 4.6), a + Vector3(0.7, 0.9, -3.0), 50.0)
	await g.wait(0.4)
	ui.fade(0.0, 1.2)
	await g.cine_wait(2.4)
	await ui.say([["erzaehler", "Um sechs kam die Flut und fegte den Strand. Alles. Von allein."], ["filch", "… Saubere Arbeit."]])
	g.cine_shot(a + Vector3(-1.9, 1.0, -2.3), a + Vector3(0.35, 0.72, 0.0), 42.0)
	await ui.say([
		["wirtin", "Na, Mr. Filch? Erholt?"],
		["filch", "Sagen Sie … fällt Ihnen an mir etwas auf?"],
		["wirtin", "Sie sortieren die Muscheln der Größe nach. Sonst nichts."],
		["filch", "Ich kann nämlich nicht … da, wo ich arbeite, können alle etwas, das ich nicht kann. Alle. Sogar die Elfjährigen."],
		["wirtin", "Hier kann das auch keiner, Schätzchen."],
		["filch", "Nein. … Hier kann das keiner."],
	])
	g.cine_shot(a + Vector3(0.75, 0.75, 1.9), a + Vector3(0.35, 0.62, -8.0), 46.0)
	await g.cine_wait(1.8)
	var c: int = await g.choose("Mrs. Pickering sucht einen Strandwart. Ganzjährig, mit Zimmer.", ["„Ich habe schon einen Strand. Er hat nur siebenhundert Fenster.“", "„Fragen Sie mich nächsten Sommer noch einmal.“"], "Das Meer rauscht. Mrs. Norris schnurrt.", false)
	if c == 0:
		await ui.say([["filch", "Danke. Aber ich habe schon eine Stelle. Vierhundert Kinder, ein Poltergeist, und keiner putzt sich die Schuhe ab."], ["wirtin", "Klingt furchtbar."], ["filch", "Ja. … Um sieben geht mein Zug."]])
	else:
		await ui.say([["filch", "Fragen Sie mich nächsten Sommer noch einmal."], ["wirtin", "Sie kommen also wieder?"], ["filch", "Irgendwer muss doch auf den Kollegen aufpassen."], ["erzaehler", "Er meinte das Meer."]])
	g.audio.play("schnurren", -6.0)
	await g.cine_wait(1.6)
	await ui.fade(1.0, 1.0)
	for l in st:
		l.queue_free()
	g.filch.aufstehen()
	g.cine_end()

func _ergebnis() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	ui.show_hud(false)
	var p := clampi(erh - verscheucht * 2 - maxi(0, int((uhr - 540.0) / 20.0)), 0, 100)
	var sterne := 1 + p / 24
	g.erfolge.gib("urlaub", true)
	var pd: Dictionary = g._progress()
	var best := maxi(p, int(pd.get("urlaub", 0)))
	pd["urlaub"] = best
	g._store_progress(pd)
	if g.dev_mode != "":
		print("DEV: Urlaub %d Punkte, Erholung %d, verscheucht %d, %d s" % [p, erh, verscheucht, int(uhr)])
	var info := "Erholung: %d %%   ·   Dauer: %d:%02d Minuten\nMöwe aufgescheucht: %d×\n\nEintrag im Gästebuch: [b]%s[/b] [i]„%s“[/i]\nBester Urlaub bisher: %d von 100" % [erh, int(uhr) / 60, int(uhr) % 60, verscheucht, "%d von 5 Sternen." % mini(5, sterne),
		["Zu viel Sand. Am Strand.", "Das Bett war ordentlich. Der Rest nicht. Jetzt schon.", "Ruhig, bis auf das Meer.", "Saubere Liegen. Möwen: mangelhaft.", "Kein einziger Schüler. Ich habe NICHT geweint."][mini(5, sterne) - 1], best]
	var c: int = await g.choose("Urlaub: %d von 100" % p, ["Noch ein Tag am Meer", "Hauptmenü"], info, false)
	g.control_lock = true
	if c == 1:
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
