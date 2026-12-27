# Trimagisches Hausmeister-Turnier (freies Spiel, Jahr 4 bis 6): Wenn die Champions schon um einen Pokal kämpfen, können die Leute mit den Mopps das auch.
# Drei Prüfungen, eine pro Tag: Wettwischen im Korridor, Schülerfangen im Hof, Eimerlauf durch beides. Punkte 3/2/1, dem Sieger der Goldene Eimer.
class_name HmTurnier
extends Node3D

const NAMEN := ["Argus Filch", "Monsieur Balai", "Igor Schrubb"]
const TITEL := ["Das Wettwischen", "Die Nachsitzer", "Der Eimerlauf"]
const INFO := ["Drei Bahnen im Korridor, eine pro Hausmeister. Der Mopp wischt beim Laufen von selbst.\nWer seine Bahn zuerst sauber hat, gewinnt. Hin UND zurück – die Bahn ist breiter als der Mopp.",
	"Neun Schüler schwänzen im Hof. 75 Sekunden. Wer einen berührt, dem gehört er.\nRennen hilft, in die Ecke treiben hilft mehr.",
	"Ein voller Eimer, zehn Tore durch Korridor und Hof. Gewertet wird Zeit plus Verschüttetes.\nGehen verschüttet fast nichts. Rennen schwappt – am schlimmsten in Kurven."]
const PLATZ := [Vector3(-7.4, 0, -14.2), Vector3(-9.0, 0, -13.2)]
const TISCH := Vector3(-8.6, 0, -15.6)
# Wettwischen
const BAHN_X := [0.0, -1.78, 1.78]      # Filch in der Mitte
const Z0 := -57.0
const Z1 := -35.0
const BREIT := 1.64
const PX := 12.0
# Nachsitzer
const PUNKTE := [Vector3(-6, 0, -13), Vector3(4, 0, -15), Vector3(16, 0, -10), Vector3(16, 0, 10), Vector3(-5.5, 0, 6), Vector3(-13, 0, 13), Vector3(8, 0, 16.6),
	Vector3(-1, 0, 16.5), Vector3(-5.5, 0, -6), Vector3(12.5, 0, -10.5), Vector3(9, 0, -16.5), Vector3(0, 0, -8)]
const FANGZEIT := 75.0
# Eimerlauf
const TORE := [Vector3(-1.2, 0, -44), Vector3(1.2, 0, -31), Vector3(0, 0, -19.5), Vector3(-5.5, 0, -6.0), Vector3(-1.0, 0, 16.5), Vector3(15.1, 0, 16.0), Vector3(15.1, 0, -1.0), Vector3(12.0, 0, -11.0), Vector3(0, 0, -21.0), Vector3(0, 0, -48)]

var g
var fr
var leute: Array = []        # [Balai, Schrubb]
var its: Array = []
var deko: Array = []
var an := -1                 # laufende Prüfung
var los := false
var uhr := 0.0
var bild: Image
var tex: ImageTexture
var schicht: MeshInstance3D
var neu := false
var rest := [1.0, 1.0, 1.0]
var fertig := [-1.0, -1.0, -1.0]
var zug := [{}, {}, {}]      # Gegner: Wegpunkte, Pausen
var flucht: Array = []
var beute := [0, 0, 0]
var eimer: Node3D
var voll := 100.0
var tor := 0
var mk := {}
var ring: MeshInstance3D
var alt_yaw := 0.0
var strecke := 0.0
var versteckt: Array = []

func setup(game, f) -> void:
	g = game
	fr = f
	name = "HmTurnier"

func _w(k: String, d = 0):
	return g.ruf.wege.get("ht_" + k, d)

func punkte() -> Array:
	return _w("p", [0, 0, 0])

func da() -> bool:
	return int(g.chapter) >= 7 and int(g.chapter) <= 9 and g.story_done and not g.dark_level and g.castle != null

func liste() -> Array:
	if not da():
		return []
	var n := int(_w("n"))
	var p := punkte()
	var d := "Beauxbatons und Durmstrang haben ihre Hausmeister dagelassen. Die drei tragen im Hof ein eigenes Turnier aus: eine Prüfung pro Tag, drei insgesamt. Sie stehen im Hof neben dem Korridoreingang, beim Goldenen Eimer."
	if n > 0 and n < 3:
		d += "\nStand nach %d von 3: Filch %d · Balai %d · Schrubb %d. Als Nächstes: %s." % [n, p[0], p[1], p[2], TITEL[n]]
	if int(_w("siege")) > 0:
		d += "\nTurniersiege: %d. Der Goldene Eimer steht im Büro." % int(_w("siege"))
	return [{ "id": "turnier", "title": "Hausmeister-Turnier", "area": "castle", "status": "open", "pay": "3 bis 10 Sickel je Prüfung, 25 für den Sieg", "desc": d, "spawn": Callable() }]

func spawn() -> void:
	_raeumen()
	pokal()
	if not da():
		return
	for i in 2:
		var n: Npc = g.make_npc(["g_balai", "g_schrubb"][i], PLATZ[i], 0.6 - i * 0.5, "adult")
		n.set_map(NAMEN[i + 1], true)
		n.rig.idle_type = ["hips", "arms"][i]
		n.look_target = g.filch
		leute.append(n)
		var nr := i
		its.append(g.add_interact({ "pos": func(): return n.global_position if is_instance_valid(n) else Vector3(0, -999, 0), "r": 1.9, "who": "filch", "extra": true,
			"label": func(): return ("Turnier: %s" % TITEL[int(_w("n")) % 3]) if not g.day_done.has("ht") else "Mit %s reden" % NAMEN[nr + 1],
			"cond": func(): return an < 0 and is_instance_valid(n), "on_done": func(): _ansprechen(nr) }))
	var s := HdProps.make("Statue_Sockel", TISCH, 0.0, { "size": Vector3(0.6, 0.9, 0.6) })
	g.lnode(s)
	deko.append(s)
	var e := goldeimer(TISCH + Vector3(0, 0.9, 0), 0.4)
	g.lnode(e)
	deko.append(e)

static func goldeimer(p: Vector3, yaw := 0.0) -> Node3D:
	var gold := HdProps.material("Gold")
	return HdProps.make("Eimer", p, yaw, { "mat": { "Blech": gold, "Eisen": gold } })

# Siegerpokal auf dem Aktenschrank im Büro
func pokal() -> void:
	if fr.annex == null or int(_w("siege")) == 0 or g.level_root.find_child("GoldEimer", false, false):
		return
	var e := goldeimer(Vector3(-3.6, Annex.Y0 + 2.11, -61.35), 0.5)
	e.name = "GoldEimer"
	g.lnode(e)

func _raeumen() -> void:
	if an >= 0:
		_ende_still()
	for i in its:
		g.remove_interact(i)
	its.clear()
	for n in leute + deko:
		if is_instance_valid(n):
			n.queue_free()
	leute.clear()
	deko.clear()

func _exit_tree() -> void:
	if an >= 0:
		_ende_still()

# ---------------- Reden ----------------
const SPRUCH := [["In Beauxbatons wir 'aben kein Schmutz. Wir 'aben nur… Patina.", "Dieser Boden ist eine Beleidigung. Isch weine. Innerlisch.", "Mein Mopp 'eißt Geneviève.", "Bei uns die Schüler wischen SELBST die Füße ab. Mit Seide.", "Isch 'abe gesehen Ihre Seife. Mein Beileid."],
	["Durmstrang hat kein Fenster. Kein Fenster, kein Fenster putzen.", "Bei uns Schüler frieren am Boden fest. Dann ich wische drumherum.", "Gutes Schloss. Zu warm.", "Ich habe Seeungeheuer aus Abfluss gezogen. Zweimal. Dasselbe.", "Deine Katze guckt wie meine Mutter. Ist Kompliment."]]

func _ansprechen(i: int) -> void:
	var n: Npc = leute[i]
	n.face_point(g.filch.global_position)
	if g.day_done.has("ht"):
		g.bubble(n, (SPRUCH[i] as Array).pick_random(), 4.0, 2.4 + i * 0.15)
		return
	if (fr.vf and fr.vf.art != "") or (fr.ko and fr.ko.laeuft) or (fr.ns and fr.ns.laeuft):
		g.bubble(n, ["Erst Ihr kleines… Problem, Monsieur. Dann das Turnier.", "Du hast Chaos im Haus. Mach Chaos weg. Dann Turnier."][i], 4.0, 2.4)
		return
	if int(_w("n")) >= 3:            # neues Turnier
		g.ruf.wege["ht_n"] = 0
		g.ruf.wege["ht_p"] = [0, 0, 0]
	var nr := int(_w("n"))
	if not _w("da", false):
		g.ruf.wege["ht_da"] = true
		await g.say([["balai", "Ah! Der Kollege! Monsieur Filsch!"], ["filch", "Filch."], ["balai", "Das sagte isch. Balai, Beauxbatons. Das 'ier ist Schrubb."], ["schrubb", "Schrubb."],
			["filch", "Was wollt ihr hier? Euer Turnier ist da hinten. Mit den Drachen."], ["balai", "DAS Turnier ist für Kinder. Drei Jugendlische rennen durch eine 'ecke, und wer macht danach die 'ecke sauber?"],
			["schrubb", "Wir."], ["filch", "…Wir."], ["balai", "Also: Trimagisches 'ausmeister-Turnier. Drei Prüfungen. Ein Pokal."], ["schrubb", "Eimer. Aus Gold."],
			["filch", "Gold rostet nicht."], ["schrubb", "Jetzt er versteht."]])
	elif nr == 1:
		await g.say([["balai", "Die Nachsitzer! Eine Prüfung für das 'erz."], ["schrubb", "Für Beine."], ["filch", "Neun Schwänzer in meinem Hof. Weihnachten kommt dieses Jahr früh."]])
	elif nr == 2:
		await g.say([["balai", "Die letzte Prüfung. Ein voller Eimer. Kein Tropfen auf den Boden."], ["schrubb", "Tropfen ist Schande."], ["filch", "Ich trage seit dreißig Jahren Eimer durch dieses Schloss. Meistens mit Kröte drin."]])
	if an >= 0 or not is_instance_valid(n):
		return
	var c: int = await g.choose("%d. Prüfung: %s" % [nr + 1, TITEL[nr]], ["Antreten!"], INFO[nr])
	if c == 0 and is_instance_valid(n) and an < 0:
		_start(nr)

# ---------------- Ablauf ----------------
func _platz_machen(alles: bool) -> void:       # Schüler räumen den Korridor (oder alles)
	versteckt.clear()
	if g.crowd == null:
		return
	g.crowd.process_mode = Node.PROCESS_MODE_DISABLED
	for e in g.crowd.npcs:
		var n = e.npc
		if is_instance_valid(n) and n.visible and (alles or n.global_position.z < -20.5):
			n.visible = false
			n.set_solid(false)
			versteckt.append(n)

func _start(nr: int) -> void:
	an = nr
	los = false
	g.turnier_an = true
	g.control_lock = true
	g.no_switch = true
	await g.ui.fade(1.0, 0.35)
	if an != nr:
		return
	_platz_machen(nr == 1)
	uhr = 0.0
	fertig = [-1.0, -1.0, -1.0]
	g.stamina = 1.0
	for n: Npc in leute:
		n.path.clear()
		n.look_target = null
	match nr:
		0: _wischen_auf()
		1: _fangen_auf()
		2: _eimer_auf()
	g.set_camera_behind(g.filch)
	await g.ui.fade(0.0, 0.35)
	for s in ["3", "2", "1"]:
		if an != nr:
			return
		g.ui.toast("[font_size=44][b]%s[/b][/font_size]" % s, 0.8)
		g.audio.play("click")
		await g.get_tree().create_timer(0.8).timeout
	if an != nr:
		return
	g.ui.toast("[font_size=44][b]%s[/b][/font_size]" % ["WISCHT!", "FASST SIE!", "LOS!"][nr], 0.9)
	g.audio.play("hupe", -8.0)
	g.control_lock = false
	los = true
	if nr == 0:
		g.dauerwischen = true
		for n: Npc in leute:
			n.wischt(true)

func _process(dt: float) -> void:
	if g == null or an < 0 or not los or g.state != "play" or g.ui.dialog_active:
		return
	dt = minf(dt, 0.06)
	uhr += dt
	if absf(g.filch.global_position.y) > 9.0 or uhr > 240.0 or leute.size() < 2 or not is_instance_valid(leute[0]):
		_ende_still()
		return
	match an:
		0: _wischen(dt)
		1: _fangen(dt)
		2: _tragen(dt)

func _ende_still() -> void:
	an = -1
	los = false
	g.turnier_an = false
	g.no_switch = false
	g.control_lock = false
	g.dauerwischen = false
	g.filch.speed_mul = 1.0
	if g.crowd and is_instance_valid(g.crowd):
		g.crowd.process_mode = Node.PROCESS_MODE_INHERIT
	for n in versteckt:
		if is_instance_valid(n):
			n.visible = true
			n.set_solid(true)
	versteckt.clear()
	if is_instance_valid(eimer):
		if g.filch.carried == eimer:
			g.filch.drop_carried()
		eimer.queue_free()
	eimer = null
	for x in [schicht, ring]:
		if is_instance_valid(x):
			x.queue_free()
	schicht = null
	ring = null
	for e in flucht:
		if is_instance_valid(e.npc):
			e.npc.queue_free()
	flucht.clear()
	if not mk.is_empty():
		g.remove_marker(mk)
		mk = {}
	for i in leute.size():
		var n: Npc = leute[i]
		if is_instance_valid(n) and n.is_inside_tree():
			n.wischt(false)
			n.path.clear()
			n.rig.carrying = false
			for k in n.find_children("TurnierEimer", "Node3D", true, false):
				k.queue_free()
			n.global_position = PLATZ[i]
			n.face(0.6 - i * 0.5)
			n.look_target = g.filch
	g.ui.set_objective("")

# reihe: Index der Hausmeister vom ersten zum letzten Platz
func _wertung(reihe: Array, text: String) -> void:
	var nr := an
	los = false
	g.control_lock = true
	var platz := reihe.find(0)
	g.audio.play("success" if platz == 0 else ("pickup" if platz == 1 else "fail"))
	await g.get_tree().create_timer(1.3).timeout
	if an != nr:
		return
	await g.ui.fade(1.0, 0.35)
	if an != nr:
		return
	_ende_still()
	g.place_actor(g.filch, PLATZ[0] + Vector3(0.6, 0, 2.6), PI + 0.35)
	g.set_camera_behind(g.filch)
	var p := punkte().duplicate()
	for k in 3:
		p[reihe[k]] = int(p[reihe[k]]) + 3 - k
	g.ruf.wege["ht_p"] = p
	g.ruf.wege["ht_n"] = nr + 1
	g.day_done["ht"] = 1
	await g.ui.fade(0.0, 0.35)
	g.ui.toast("[b]%s: %d. Platz[/b]\n[font_size=18]%s\nPunkte: Filch %d · Balai %d · Schrubb %d[/font_size]" % [TITEL[nr], platz + 1, text, p[0], p[1], p[2]], 5.0)
	g.add_sickel([10, 6, 3][platz], "%s: %d. Platz" % [TITEL[nr], platz + 1])
	await g.get_tree().create_timer(1.4).timeout
	if leute.is_empty() or not is_instance_valid(leute[0]):
		return
	if nr < 2:
		var spr := [["balai", "Magnifique! Wie ein Tänzer. Ein sehr alter, wütender Tänzer."], ["schrubb", "Nicht schlecht. Für Mann mit Rücken."], ["balai", "Letzter! Das passiert den Besten. Und Ihnen."]]
		await g.say([spr[platz], ["schrubb", "Morgen nächste Prüfung."], ["filch", ["Der Pokal passt genau auf meinen Schrank.", "Morgen. Morgen wisch ich euch WEG.", "Mein Mopp war verstimmt."][platz]]])
		return
	await _siegerehrung(p)

func _siegerehrung(p: Array) -> void:
	if p[0] >= p[1] and p[0] >= p[2]:
		var erst := int(_w("siege")) == 0
		g.ruf.wege["ht_siege"] = int(_w("siege")) + 1
		g.audio.play("theme", -6.0)
		if erst:
			await g.say([["balai", "%d Punkte. Der Gewinner ist… 'ogwarts. Isch muss misch setzen." % p[0]], ["schrubb", "Eimer gehört dir."], ["filch", "…Mir?"], ["schrubb", "Ist nur Eimer."],
				["erzaehler", "Es ist nicht nur ein Eimer."], ["filch", "Dreißig Jahre. Sie haben mir einen Kalender geschenkt. Einmal eine Kerze. Gebraucht."], ["balai", "Kollege. Weinen Sie?"],
				["filch", "Das ist SEIFE."], ["norris", "Miau."], ["erzaehler", "Übersetzung: „Es ist keine Seife.“"]])
		else:
			await g.say([["balai", "Schon wieder! Isch schreibe an das Ministerium."], ["schrubb", "Ministerium liest nicht. Gut gewischt, Filch."], ["filch", "Übt weiter, Mädels."]])
		g.erfolge.gib("eimer")
		g.add_sickel(25, "Sieger des Hausmeister-Turniers")
		g.add_ansehen(4.0, "Sieger des Hausmeister-Turniers")
		Zeugnis.plus(g, "putzen", 1)
		if is_instance_valid(deko[1] if deko.size() > 1 else null):
			deko[1].visible = false
		pokal()
	else:
		var s: int = 1 if p[1] >= p[2] else 2
		await g.say([[["balai", "schrubb"][s - 1], ["Der Eimer geht nach Frankreisch! Isch werde Rosen 'ineinstellen.", "Durmstrang gewinnt. Ich fülle Eimer mit Suppe."][s - 1]],
			["filch", "BETRUG! Das war MEIN Boden!"], ["schrubb", "Dann Revanche. Morgen."], ["erzaehler", "Hausmeister haben immer morgen Zeit."]])

# ---------------- 1. Wettwischen ----------------
func _wischen_auf() -> void:
	var lang := Z1 - Z0
	bild = Image.create(int(5.4 * PX), int(lang * PX), false, Image.FORMAT_L8)
	bild.fill(Color.BLACK)
	for b in 3:
		for y in bild.get_height():
			for x in bild.get_width():
				if absf((x + 0.5) / PX - 2.7 - BAHN_X[b]) < BREIT / 2:
					bild.set_pixel(x, y, Color.WHITE)
	tex = ImageTexture.create_from_image(bild)
	schicht = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(5.4, lang)
	schicht.mesh = pm
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/schmutzboden.gdshader")
	m.set_shader_parameter("maske", tex)
	m.set_shader_parameter("dreck", HdMat.tex("forrest_ground_01", "diff"))
	m.set_shader_parameter("dreck_n", HdMat.tex("forrest_ground_01", "nor_gl"))
	m.set_shader_parameter("mass", Vector2(5.4, lang))
	schicht.material_override = m
	schicht.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.lnode(schicht)
	schicht.global_position = Vector3(0, g.ground_at(0, -45, 0.5) + 0.012, (Z0 + Z1) / 2)
	rest = [1.0, 1.0, 1.0]
	g.place_actor(g.filch, Vector3(BAHN_X[0], 0, Z0 - 1.0), 0.0)
	for i in 2:
		var n: Npc = leute[i]
		var x: float = BAHN_X[i + 1]
		n.global_position = Vector3(x - 0.4, 0, Z0 - 1.0)
		n.face(0.0)
		# Balai: gleichmäßig, eine Pirouette je Wende. Schrubb: schneller, rutscht einmal aus.
		zug[i + 1] = { "pkt": [Vector3(x - 0.4, 0, Z1 - 0.4), Vector3(x + 0.4, 0, Z1 - 0.4), Vector3(x + 0.4, 0, Z0 + 0.3)], "v": [2.85, 3.2][i] * randf_range(0.97, 1.05), "pause": 0.0,
			"bei": randf_range(Z0 + 7.0, Z1 - 6.0), "tat": false }

func _klecks(p: Vector3, r: float) -> void:
	var cx := (p.x + 2.7) * PX
	var cy := (p.z - Z0) * PX
	var k := r * PX
	for y in range(maxi(0, int(cy - k)), mini(bild.get_height(), int(cy + k) + 1)):
		for x in range(maxi(0, int(cx - k)), mini(bild.get_width(), int(cx + k) + 1)):
			var d := Vector2(x + 0.5 - cx, y + 0.5 - cy).length() / k
			if d < 1.0:
				var a := bild.get_pixel(x, y).r
				var n := minf(a, smoothstep(0.8, 1.0, d))
				if n < a:
					bild.set_pixel(x, y, Color(n, n, n))
					neu = true

func _anteil(b: int) -> float:       # wie viel Dreck liegt noch auf Bahn b
	var s := 0.0
	var c := 0
	var x0 := int((2.7 + BAHN_X[b] - BREIT / 2) * PX) + 1
	var x1 := int((2.7 + BAHN_X[b] + BREIT / 2) * PX) - 1
	for y in range(1, bild.get_height() - 1, 3):
		for x in range(x0, x1, 2):
			s += bild.get_pixel(x, y).r
			c += 1
	return s / c

var _mess := 0.0
func _wischen(dt: float) -> void:
	var f: Actor = g.filch
	if Vector2(f.velocity.x, f.velocity.z).length() > 0.3:
		_klecks(f.global_position + Vector3(sin(f.yaw), 0, cos(f.yaw)) * 0.5, 0.64)
	for i in 2:
		var n: Npc = leute[i]
		var z: Dictionary = zug[i + 1]
		if z.pause > 0.0:
			z.pause -= dt
			if i == 0:
				n.face(n.yaw + dt * 9.0)
			continue
		if z.pkt.is_empty():
			if fertig[i + 1] < 0.0:
				fertig[i + 1] = uhr
				n.wischt(false)
				g.bubble(n, ["Voilà.", "Fertig."][i], 3.0, 2.4)
			continue
		var d: Vector3 = z.pkt[0] - n.global_position
		d.y = 0
		if not z.tat and n.global_position.z > z.bei:
			z.tat = true
			z.pause = [1.4, 3.2][i]
			n.path.clear()
			if i == 0:
				g.bubble(n, "Pirouette!", 1.6, 2.4)
			else:
				g.audio.play("splat", -4.0)
				g.bubble(n, "Seife. Feind von innen.", 2.8, 2.5)
		elif d.length() < 0.25:
			z.pkt.pop_front()
			n.path.clear()
		elif n.arrived():
			n.go([z.pkt[0]], z.v)
		_klecks(n.global_position + Vector3(sin(n.yaw), 0, cos(n.yaw)) * 0.5, 0.56)
	if neu:
		neu = false
		tex.update(bild)
	_mess -= dt
	if _mess <= 0.0:
		_mess = 0.25
		for b in 3:
			rest[b] = _anteil(b)
	var pr := []
	for b in 3:
		pr.append(100 if fertig[b] >= 0.0 else mini(99, int((1.0 - rest[b]) * 106.0)))
	g.ui.set_objective("[b]Wischt eure Bahn![/b] · %.0f s\nFilch %d %%  ·  Balai %d %%  ·  Schrubb %d %%" % [uhr, pr[0], pr[1], pr[2]])
	if rest[0] < 0.07 and fertig[0] < 0.0:
		fertig[0] = uhr
	if fertig[0] >= 0.0 or uhr > 90.0:
		g.dauerwischen = false
		for b in 3:                 # wer noch wischt, wird nach dem Stand gewertet
			if fertig[b] < 0.0:
				fertig[b] = 100.0 + rest[b] * 100.0
		_wertung(_reihe(fertig), "Fertig nach %.1f Sekunden." % uhr if fertig[0] < 100.0 else "Die Bahn war nicht sauber. In drei Schulen nicht.")

func _reihe(w: Array) -> Array:      # kleinster Wert zuerst, bei Gleichstand Heimrecht
	var r := [0, 1, 2]
	r.sort_custom(func(a, b): return w[a] < w[b] if not is_equal_approx(w[a], w[b]) else a < b)
	return r

# ---------------- 2. Die Nachsitzer ----------------
func _fangen_auf() -> void:
	beute = [0, 0, 0]
	g.place_actor(g.filch, Vector3(0, 0, -16.5), 0.0)
	for i in 2:
		leute[i].global_position = Vector3([-2.6, 2.6][i], 0, -16.0)
		leute[i].face(0.0)
		zug[i + 1] = { "ziel": -1, "pause": [1.2, 0.8][i], "v": [3.5, 3.75][i], "t": 0.0 }
	for i in 9:
		var p: Vector3 = PUNKTE[[2, 3, 4, 5, 6, 7, 8, 9, 10][i]] + Vector3(randf_range(-0.5, 0.5), 0, randf_range(-0.5, 0.5))
		var n: Npc = g.make_npc("s%d" % (i % 8), p, randf() * TAU, "student")
		n.set_solid(false)
		flucht.append({ "npc": n, "t": randf(), "weg": -1.0, "puste": 1.0, "angst": false })

func _jaeger() -> Array:
	return [g.filch.global_position, leute[0].global_position, leute[1].global_position]

static func _fl(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

func _fangen(dt: float) -> void:
	var J := _jaeger()
	var frei := 0
	for k in flucht.size():
		var e: Dictionary = flucht[k]
		var n: Npc = e.npc
		if e.weg >= 0.0:
			e.weg -= dt
			if e.weg <= 0.0 and n.visible:
				n.visible = false
			e.weg = maxf(e.weg, 0.0)
			continue
		frei += 1
		var p := n.global_position
		var dm := 99.0
		var wer := 0
		for h in 3:
			var d := _fl(J[h], p)
			if d < dm:
				dm = d
				wer = h
		if dm < 0.95 and absf(J[wer].y - p.y) < 1.2 and (wer == 0 or zug[wer].pause <= 0.0):
			_erwischt(e, wer)
			continue
		e.t -= dt
		var angst := dm < 7.5
		if angst and not e.angst:
			e.t = minf(e.t, 0.12)
		e.angst = angst
		e.puste = clampf(e.puste + (-0.075 if angst else 0.12) * dt, 0.0, 1.0)
		n.move_speed = lerpf(2.3, 3.7, e.puste) if angst else 1.5
		if (angst and n.arrived()) or (e.t <= 0.0 and (n.arrived() or angst)):
			e.t = randf_range(0.9, 1.5)
			var best := p
			var bw := -1e9
			for q: Vector3 in PUNKTE:
				if _fl(q, p) < 2.0:
					continue
				var w := randf() * 2.5 - _fl(q, p) * 0.25
				for h in 3:
					var hd := _fl(J[h], p)
					w += minf(_fl(q, J[h]), 12.0) * 0.35
					if hd < 9.0:                  # nicht am Jäger vorbei
						var r := Vector2(q.x - p.x, q.z - p.z).normalized()
						var zu := Vector2(J[h].x - p.x, J[h].z - p.z).normalized()
						w -= maxf(0.0, r.dot(zu)) * (9.0 - hd) * 2.0
				if w > bw:
					bw = w
					best = q
			n.go([best], n.move_speed)
	for i in 2:
		_jagen(i, dt)
	g.ui.set_objective("[b]Fang die Schwänzer![/b] · noch %d s\nFilch %d  ·  Balai %d  ·  Schrubb %d  ·  frei: %d" % [maxi(0, int(ceil(FANGZEIT - uhr))), beute[0], beute[1], beute[2], frei])
	if frei == 0 or uhr >= FANGZEIT:
		for n: Npc in leute:
			n.path.clear()
		var b := beute.duplicate()
		_wertung(_reihe([-b[0], -b[1], -b[2]]), "%d von 9 gehören Filch." % b[0])

func _erwischt(e: Dictionary, wer: int) -> void:
	var n: Npc = e.npc
	e.weg = 1.8
	beute[wer] += 1
	n.path.clear()
	n.face_point(_jaeger()[wer])
	n.say_bubble([["Och MANN!", "Ich war auf dem Weg zur Eule!", "Ich hab ein Attest!", "Das zählt nicht, ich hatte Klick!"], ["Pardon?!", "Wer SIND Sie überhaupt?", "Der riecht nach Lavendel!"], ["Aaah! Ein Bär!", "Runterlassen!", "Nicht wehtun!"]][wer].pick_random(), 1.8)
	g.audio.play("stempel", -3.0 if wer == 0 else -12.0, 1.0 + 0.06 * beute[0])
	if wer == 0:
		g.bubble(g.filch, ["NACHSITZEN!", "HAB ich dich!", "Name! Haus! HALS!", "Und NOCH einer!"].pick_random(), 1.6, 2.25)
	else:
		zug[wer].pause = randf_range(5.0, 7.5)
		zug[wer].ziel = -1
		leute[wer - 1].path.clear()
		g.bubble(leute[wer - 1], [["Enchanté. Nachsitzen.", "Un, deux, trois, erwischt!"], ["Du. Eimer. Jetzt.", "Meiner."]][wer - 1].pick_random(), 2.0, 2.4)

func _jagen(i: int, dt: float) -> void:
	var z: Dictionary = zug[i + 1]
	var n: Npc = leute[i]
	if z.pause > 0.0:
		z.pause -= dt
		return
	z.t -= dt
	if z.ziel < 0 or flucht[z.ziel].weg >= 0.0 or z.t <= 0.0:
		z.t = 6.0
		z.ziel = -1
		var bd := 1e9
		for k in flucht.size():
			if flucht[k].weg >= 0.0 or zug[2 - i].get("ziel", -1) == k:
				continue
			var d := _fl(flucht[k].npc.global_position, n.global_position)
			if d < bd:
				bd = d
				z.ziel = k
	if z.ziel >= 0:
		n.go([flucht[z.ziel].npc.global_position], z.v)

# ---------------- 3. Der Eimerlauf ----------------
func _voller_eimer() -> Node3D:
	var e := Node3D.new()
	e.name = "TurnierEimer"
	e.add_child(HdProps.make("Eimer", Vector3.ZERO, 0.0))
	var w := HdProps.make("Eimer_Wasser", Vector3.ZERO, 0.0)
	w.name = "Wasser"
	e.add_child(w)
	return e

func _eimer_auf() -> void:
	voll = 100.0
	tor = 0
	var start := Vector3(0, 0, -57.0)
	g.place_actor(g.filch, start, 0.0)
	alt_yaw = 0.0
	eimer = _voller_eimer()
	g.filch.carry(eimer, Vector3(0, 0.88, 0.36))
	g.filch.speed_mul = 1.12
	strecke = 0.0
	var weg: Array = []
	var von := start
	for t: Vector3 in TORE:
		var p: Array = g.castle.find_path(von, t)
		if p.is_empty():
			p = [t]
		weg.append_array(p)
		von = t
	var a := start
	for q: Vector3 in weg:
		strecke += _fl(a, q)
		a = q
	for i in 2:
		var n: Npc = leute[i]
		n.global_position = start + Vector3([-1.5, 1.5][i], 0, 0)
		n.face(0.0)
		var e := _voller_eimer()
		n.model.add_child(e)
		e.position = Vector3(0, [0.90, 0.98][i], [0.38, 0.44][i])
		n.rig.carrying = true
		var versatz := Vector3([-0.7, 0.7][i], 0, 0)
		var w2 := weg.duplicate()
		for k in w2.size():
			if w2[k].z < -23.0 and k < 12:
				w2[k] += versatz
		zug[i + 1] = { "pkt": w2, "v": [2.42, 2.95][i] * randf_range(0.97, 1.04), "leer": [randf_range(5.0, 10.0), randf_range(42.0, 58.0)][i] }
	_tor_zeichen()

func _tor_zeichen() -> void:
	if not mk.is_empty():
		g.remove_marker(mk)
	mk = g.add_marker(TORE[tor], 1.9)
	if not is_instance_valid(ring):
		ring = MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 1.32
		tm.outer_radius = 1.4
		tm.rings = 48
		tm.ring_segments = 6
		ring.mesh = tm
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(1.0, 0.78, 0.3, 0.75)
		ring.material_override = m
		ring.scale.y = 0.25
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.lnode(ring)
	ring.global_position = TORE[tor] + Vector3(0, g.ground_at(TORE[tor].x, TORE[tor].z, 1.0) + 0.06, 0)

func _tragen(dt: float) -> void:
	var f: Actor = g.filch
	var v := Vector2(f.velocity.x, f.velocity.z).length()
	f.speed_mul = 1.7 if f.want_run else 1.12
	var dreh := absf(wrapf(f.yaw - alt_yaw, -PI, PI))
	alt_yaw = f.yaw
	var weg := maxf(0.0, v - 2.5) * 0.8 * dt + dreh * maxf(0.0, v - 1.9) * 2.0 + (6.0 * dt if not f.is_on_floor() else 0.0)
	var alt := int(voll / 10.0)
	voll = maxf(0.0, voll - weg)
	if int(voll / 10.0) < alt:
		g.audio.play("splat", -10.0, 1.4)
	if is_instance_valid(eimer):
		eimer.get_node("Wasser").position.y = -0.17 * (1.0 - voll / 100.0)
		eimer.rotation = Vector3(sin(uhr * 7.0) * 0.02 * v, 0, sin(uhr * 5.3) * 0.02 * v)
	for i in 2:
		var z: Dictionary = zug[i + 1]
		var n: Npc = leute[i]
		if n.arrived():
			if not z.pkt.is_empty():
				n.go(z.pkt, z.v)
				z.pkt = []
			elif fertig[i + 1] < 0.0:
				fertig[i + 1] = uhr + z.leer * 0.4
				g.bubble(n, ["Kein Tropfen! Fast.", "Schnell. Bisschen nass."][i], 3.0, 2.4)
	if _fl(f.global_position, TORE[tor]) < 1.6:
		tor += 1
		g.audio.play("click", -2.0, 1.0 + tor * 0.05)
		if tor >= TORE.size():
			var e := uhr + (100.0 - voll) * 0.4
			fertig[0] = e
			for i in 2:               # noch unterwegs: Reststrecke hochrechnen
				if fertig[i + 1] < 0.0:
					fertig[i + 1] = maxf(uhr + 0.5, strecke / zug[i + 1].v) + zug[i + 1].leer * 0.4
			_wertung(_reihe(fertig), "%.1f s gelaufen, %d %% verschüttet: %.1f Punkte-Sekunden. Balai %.1f · Schrubb %.1f." % [uhr, int(100.0 - voll), e, fertig[1], fertig[2]])
			return
		_tor_zeichen()
	g.ui.set_objective("[b]Tor %d von %d[/b] · %.1f s\nEimer: %d %% voll%s" % [tor + 1, TORE.size(), uhr, int(voll), "  ·  [color=#ff9060]Es schwappt![/color]" if weg / dt > 2.0 else ""])
