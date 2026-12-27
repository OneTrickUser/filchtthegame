# Platzwart: Bonusgeschichte aus dem Hauptmenü. 25. August 1994, Endspiel der Quidditch-Weltmeisterschaft. Das Ministerium leiht sich
# den einzigen Mann aus, der aussieht wie ein Muggel und Hausordnungen auswendig kann. Plätze vergeben, Zauberei verstecken, Klodienst,
# Koboldgold, und dann die Nacht, in der das Fest aufhört. Schreibt NIE den Spielstand der Geschichte.
class_name Platzwart
extends RefCounted

# Voranmeldungen: Figur, Name, Wunsch und was gesagt wird, wenn es passt / nicht passt. Genau eine Verteilung erfüllt alles.
const GAESTE := [
	{ "id": "finn", "npc": "z_ire", "name": "Finnigan", "wunsch": "„Direkt bei den anderen IREN. Sonst singen wir lauter.“", "gut": "Bei den Jungs! Sláinte, Herr Platzwart!", "schlecht": "Hier hört uns ja keiner! Dann eben LAUTER!" },
	{ "id": "wea", "npc": "z_arthur", "name": "Weasley", "wunsch": "„Hinten am WALD, da ist man schnell im Stadion. Aber NICHT neben den Bulgaren. Ron fällt sonst in Ohnmacht.“", "gut": "Fabelhaft! Und so ein echter HERING! Darf ich den behalten?", "schlecht": "Oh. Nun ja. Wir sind Kummer gewohnt." },
	{ "id": "dig", "npc": "g_cedric", "name": "Diggory", "wunsch": "„NEBEN den Weasleys, bitte. Vater will Arthur was erzählen. Es geht um mich.“", "gut": "Danke, Sir. Er erzählt schon.", "schlecht": "Dann ruft er eben rüber. Tut mir leid." },
	{ "id": "faw", "npc": "mum", "name": "Fawcett", "wunsch": "„VORDERE Reihe, weit weg von diesen Weasley-Zwillingen. Und NICHT neben dem Klo!“", "gut": "Sauber. Ruhig. Windstill. Sie verstehen Ihr Handwerk.", "schlecht": "Das ist ja wohl nicht Ihr Ernst. Riechen Sie das?!" },
	{ "id": "arch", "npc": "z_archie", "name": "Archie", "wunsch": "„Ans KLO, mein Junge. Meine Blase ist älter als das Ministerium.“", "gut": "Sieben Schritte. Ich hab gezählt. Guter Mann.", "schlecht": "So weit? Dann nehm ich die Hecke. Sie haben's so gewollt." },
	{ "id": "love", "npc": "e_xeno", "name": "Lovegood", "wunsch": "„Nicht am Klo, nicht am WASSER. Im Hahn wohnen Plimpies. Sie haben mich schon angesehen.“", "gut": "Am Feuer. Weise. Feuer mögen sie nicht.", "schlecht": "Es gluckert. Hören Sie? Es gluckert MEINEN Namen." }]
const PLATZ_INFO := [["Platz 1", "am Wald · neben den Iren"], ["Platz 2", "am Wald · am Pfad"], ["Platz 3", "am Wald · neben den Bulgaren"], ["Platz 4", "vordere Reihe · am Feuer"], ["Platz 5", "vordere Reihe · neben dem Klo"], ["Platz 6", "vordere Reihe · am Wasserhahn"]]
const LOESUNG := { "finn": [0], "wea": [0, 1], "dig": [], "faw": [3, 5], "arch": [4], "love": [0, 1, 2, 3] }
const ZELTFARBE := [Color(0.10, 0.32, 0.10), Color(0.46, 0.36, 0.20), Color(0.48, 0.40, 0.12), Color(0.36, 0.28, 0.34), Color(0.50, 0.30, 0.30), Color(0.52, 0.46, 0.16)]
const RUNDE := [Vector3(0, 0, 27), Vector3(16, 0, 27), Vector3(31, 0, 27), Vector3(16, 0, 27.4), Vector3(0, 0, 26), Vector3(0, 0, 13), Vector3(0, 0, 5), Vector3(-13, 0, 5), Vector3(-22, 0, 6.6), Vector3(-30, 0, 5), Vector3(-13, 0, 4.6), Vector3(6, 0, 5), Vector3(22, 0, 5), Vector3(6, 0, 4.6), Vector3(0, 0, 14), Vector3(0, 0, 30)]
const KUNDEN := ["s1", "z_ire", "mum", "s4", "z_bulgare", "kid2", "w_tom", "s6", "z_bagman", "e_augusta", "z_ire", "s3", "w_prod", "s5"]
const VERSTECKE := [Vector3(-36.5, 0, 12.5), Vector3(-24.0, 0, -31.5), Vector3(24.5, 0, -31.5), Vector3(33.0, 0, 15.5), Vector3(-26.0, 0, 21.5)]
const BRENNT := [Vector3(-34.0, 0, -11.0), Vector3(23.8, 0, -11.0), Vector3(-13.0, 0, 9.5), Vector3(34.2, 0, -27.0)]
const MARSCH := [Vector3(0, 0, 20), Vector3(0, 0, 5), Vector3(-40, 0, 5), Vector3(-40, 0, -21), Vector3(0, 0, -21), Vector3(40, 0, -21), Vector3(40, 0, 5), Vector3(0, 0, 5)]
const ALLEIN := [[Vector3(-17, 0, 20), Vector3(-27.5, 0, 20.5), Vector3(-28, 0, 11), Vector3(-17, 0, 11)], [Vector3(20, 0, 12), Vector3(33.4, 0, 11.6), Vector3(33.6, 0, 22.8), Vector3(20.5, 0, 22.8)]]
const GRUBE := Vector3(39.6, 0, 31.6)
const RIEGEL := Vector3(43.6, 0, 31.6)

var g
var zp: Zeltplatz
var its: Array = []
var npcs := {}
var dinge: Array = []
var _mk := {}
var _meld := ""
var uhr := 0.0
var pk := {}
var schnell := false             # Test: Szenen abkürzen
var nur := ""                    # Test: nur diesen Teil spielen
var belegung := {}               # Gast → Platz
var gold := 0
var wette := -1
var brief := -1
var gerettet := 0
var mal: MeshInstance3D

func _init(game) -> void:
	g = game

func run(_start := 0) -> void:
	zp = g.zeltplatz
	g.ui.set_bonus("urlaub")
	g.make_portraits([["roberts", "res://models/z_roberts.glb", 0.08, 0.24], ["arthur", "res://models/z_arthur.glb", 0.08, 0.24], ["bagman", "res://models/z_bagman.glb", 0.08, 0.25], ["crouch", "res://models/z_crouch.glb", 0.08, 0.24],
		["archie", "res://models/z_archie.glb", 0.08, 0.25], ["ire", "res://models/z_ire.glb", 0.08, 0.24], ["bulgare", "res://models/z_bulgare.glb", 0.08, 0.24], ["cedric", "res://models/g_cedric.glb", 0.08, 0.24],
		["fawcett", "res://models/mum.glb", 0.08, 0.24], ["maske", "res://models/z_maske.glb", 0.08, 0.26]])
	while true:
		await _tag()

func _it(o: Dictionary) -> Dictionary:
	var i: Dictionary = g.add_interact(o)
	its.append(i)
	return i

func _weg(i) -> void:
	if i != null:
		g.remove_interact(i)
		its.erase(i)

func _npc(key: String, datei: String, p: Vector3, yaw: float, nm := "") -> Npc:
	var n: Npc = g.make_npc(datei, p, yaw, "student" if datei.begins_with("kid") else "adult")
	n.base_yaw = yaw
	n.set_map(nm if nm != "" else "Leute", nm != "")
	npcs[key] = n
	return n

func _npc_weg(key: String) -> void:
	if npcs.has(key):
		if is_instance_valid(npcs[key]):
			npcs[key].queue_free()
		npcs.erase(key)

func _marke(key: String, p: Vector3, h := 3.0) -> void:
	_marke_weg(key)
	_mk[key] = g.add_marker(p, h)

func _marke_weg(key: String) -> void:
	if _mk.has(key):
		g.remove_marker(_mk[key])
		_mk.erase(key)

func _ding(n: Node3D) -> Node3D:
	zp.root.add_child(n)
	dinge.append(n)
	return n

func _bild() -> float:
	await g.get_tree().process_frame
	if g.state == "play" and not g.control_lock and not g.ui.dialog_active:
		var dt := minf(g.get_process_delta_time(), 0.05)
		uhr += dt
		return dt
	return 0.0

func _tafel(t: String) -> void:
	if t != _meld:
		_meld = t
		g.ui.set_objective(t)

func _leeren() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	for k in _mk.keys():
		_marke_weg(k)
	for k in npcs.keys():
		_npc_weg(k)
	for d in dinge:
		if is_instance_valid(d):
			d.queue_free()
	dinge.clear()
	mal = null
	uhr = 0.0; pk = {}; belegung = {}; gold = 0; wette = -1; brief = -1; gerettet = 0; _meld = ""

func _setz(p: Vector3, yaw: float, katze := Vector3(0.9, 0, -0.5)) -> void:
	g.place_actor(g.filch, p + Vector3.UP * 0.05, yaw)
	g.place_actor(g.cat, p + Vector3.UP * 0.05 + Basis(Vector3.UP, yaw) * katze, yaw)
	g.set_camera_behind(g.filch)

# ---------------------------------------------------------------- Ablauf
func _tag() -> void:
	# neu laden: Zelte und Pfauen stehen nach dem ersten Durchgang nicht mehr, wo sie standen
	if not pk.is_empty():
		_leeren()
		g.load_level("zelt")
		zp = g.zeltplatz
	g.control_lock = true
	g.ui.set_objective("")
	if g.active != g.filch:
		g.switch_actor(g.filch)
	if nur == "" or nur == "a":
		await _anreise()
		await _vergabe()
	if nur == "" or nur == "b":
		await _unauffaellig()
	if nur == "" or nur == "c":
		await _klodienst()
	if nur == "" or nur == "d":
		await _abend()
	if nur == "" or nur == "e":
		await _nacht()
	await _morgen()

# ---------------------------------------------------------------- 1: Ankunft mit dem Stiefel
func _anreise() -> void:
	var ui: GameUI = g.ui
	g._set_sky("moor")
	zp.nacht(0.7)
	var o := Vector3(0, 0, 36.6)
	var ro := _npc("roberts", "z_roberts", Zeltplatz.HUETTE + Vector3(1.7, 0, 2.7), 0.6, "Mr. Roberts")
	var cr := _npc("crouch", "z_crouch", o + Vector3(1.9, 0, -1.4), -0.94, "Bartemius Crouch")
	_setz(o, PI, Vector3(1.0, 0, 0.7))
	g.filch.visible = false
	g.cat.visible = false
	g.cine_begin()
	g.cine_shot(o + Vector3(-3.4, 1.5, -4.6), o + Vector3(0.7, 1.1, 0.0), 50.0)
	await ui.fade(0.0, 0.8)
	ui.show_card("Bonusgeschichte", "Platzwart", "25. August 1994, sieben Uhr früh. Heute Abend ist Endspiel. Hunderttausend Zauberer, und alle müssen mal.", 4.6)
	await g.cine_wait(5.0)
	# Portschlüssel: ein alter Stiefel, und dann zwei, die daran hängen
	g.audio.play("whoosh", 0.0, 0.8)
	var st := HdProps.make("Stiefel_Alt", o + Vector3(0.1, 2.4, -0.7), 0.7)
	_ding(st)
	g.filch.visible = true
	g.cat.visible = true
	var y0: float = o.y + 1.8
	var t := 0.0
	while t < 0.55 and not g.cine_skip:
		await g.get_tree().process_frame
		t += minf(g.get_process_delta_time(), 0.05)
		var k := clampf(t / 0.5, 0, 1)
		g.filch.global_position = o + Vector3(0, lerpf(y0, 0.05, k * k), 0)
		g.cat.global_position = o + Vector3(1.0, lerpf(y0 + 0.6, 0.05, k), 0.7)
		st.position.y = lerpf(2.4, 0.09, k * k)
	st.position.y = 0.09
	g.place_actor(g.filch, o + Vector3.UP * 0.05, PI)
	g.audio.play("splat", 0.0, 0.8)
	g.audio.play("meow", -4.0, 1.2)
	g.cam_shake = 0.4
	await ui.say([
		["filch", "Ein STIEFEL. Die schicken mir einen STIEFEL. Und der hat noch nicht mal ein Paar."],
		["norris", "Mrau."], ["filch", "Ja, meine Süße. Mir auch. Bis hoch in die Ohren."]])
	g.cine_shot(o + Vector3(-1.5, 1.65, -2.6), o + Vector3(1.0, 1.45, -0.6), 46.0)
	await ui.say([
		["crouch", "Mr. Filch. Sieben Uhr und zwei. Sie sind zu spät."], ["filch", "Der Stiefel ist zu spät."],
		["crouch", "Crouch, Ministerium. Professor Dumbledore sagt, Sie seien der ideale Mann für diese Aufgabe. Sie können Vorschriften. Und Sie haben … keinerlei Zauberkraft."],
		["filch", "…"], ["crouch", "Das ist ein KOMPLIMENT. Der Besitzer dieses Platzes ist ein Muggel. Er darf nichts merken. Wir mussten ihm heute schon viermal das Gedächtnis verändern. Er wünscht uns inzwischen frohe Ostern."],
		["crouch", "Sie sind der Platzwart. Sie geben die Plätze aus, Sie halten den Platz UNAUFFÄLLIG, und Sie kümmern sich um die … Örtlichkeiten."], ["filch", "Um die Klos."],
		["crouch", "Um die Örtlichkeiten. Hunderttausend Besucher. Fünf Häuschen."], ["filch", "… Wer hat das ausgerechnet?"], ["crouch", "Ludo Bagman."]])
	await ui.fade(1.0, 0.5)
	g.cine_end()
	_npc_weg("crouch")
	st.queue_free()
	ro.face(0.6)

# ---------------------------------------------------------------- 2: Platzvergabe (Knobelei)
func _passt(id: String, p: int) -> bool:
	if id == "dig":
		return p in [0, 1, 2] and belegung.has("wea") and absi(p - int(belegung.wea)) == 1
	if id == "faw":
		return p in LOESUNG.faw
	return p in LOESUNG[id]

func _vergabe() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	g._set_sky("station")
	zp.nacht(0.0)
	var h := Zeltplatz.HUETTE
	_setz(h + Vector3(0.1, 0, 0.35), PI / 2, Vector3(-0.2, 0, -1.0))
	g.place_actor(g.cat, h + Vector3(1.05, 1.12, -0.95), PI / 2)
	g.cat_pinned = true
	var ro: Npc = npcs.get("roberts", null)
	if ro == null:
		ro = _npc("roberts", "z_roberts", h + Vector3(2.9, 0, 2.6), 0.6, "Mr. Roberts")
	ro.global_position = h + Vector3(2.5, 0, 2.5)
	ro.face(-2.2)
	for i in GAESTE.size():
		var n := _npc("gast%d" % i, GAESTE[i].npc, Zeltplatz.TRESEN + Vector3(0.0 + (i % 2) * 0.5, 0, -0.2 - i * 0.95), -PI / 2 if i == 0 else 0.0, GAESTE[i].name)
		n.look_target = g.filch
	g.cine_begin()
	g.cine_shot(h + Vector3(4.6, 1.9, 3.9), h + Vector3(0.8, 1.35, 0.0), 48.0)
	await ui.fade(0.0, 0.5)
	await ui.say([
		["roberts", "Zelten Sie auch? … Nein, Sie arbeiten hier. Seit wann arbeiten Sie hier?"], ["filch", "Schon immer."], ["roberts", "Ah. Stimmt. Schon immer."],
		["roberts", "Komische Leute heute. Einer wollte mit Radkappen bezahlen. Aus Gold. So groß wie mein Kopf."], ["filch", "Ausländer."], ["roberts", "Der eine trug einen Kilt. Und einen Poncho."], ["filch", "Ausländer mit GESCHMACK."],
		["erzaehler", "Mr. Roberts geht seine Runde. Vor dem Tresen steht eine Schlange. Sechs Zelte, sechs Plätze, und jeder hat einen Wunsch."]])
	g.cine_shot(h + Vector3(-0.85, 1.95, -0.75), Zeltplatz.TRESEN + Vector3(0.6, 1.2, -1.0), 60.0)
	ro.go([Vector3(0, 0, 27), Vector3(16, 0, 27)], 1.3)
	g.control_lock = true
	await _plan()
	g.control_lock = true
	# Auswertung: jeder sagt, was er davon hält; dann stehen die Zelte
	var gut := 0
	for i in GAESTE.size():
		var e: Dictionary = GAESTE[i]
		var ok := _passt(e.id, int(belegung[e.id]))
		gut += int(ok)
	var rede: Array = []
	var wer := { "finn": "ire", "wea": "arthur", "dig": "cedric", "faw": "fawcett", "arch": "archie", "love": "xeno" }
	for i in GAESTE.size():
		var e: Dictionary = GAESTE[i]
		var ok := _passt(e.id, int(belegung[e.id]))
		if not ok or rede.size() < 3:
			rede.append([wer[e.id], e.gut if ok else e.schlecht])
	await ui.say(rede)
	pk["Plätze"] = gut * 3
	if g.dev_mode != "":
		print("DEV: Plätze ", belegung, " passend ", gut)
	if gut == GAESTE.size():
		g.erfolge.gib("platzwart_plan")
		await ui.say([["filch", "Sechs Zelte. Sechs Plätze. KEINE Beschwerde. Das trag ich mir ein. In ROT."]])
	else:
		await ui.say([["filch", "Beschwerden bitte schriftlich. Auf Pergament. Und dann ins FEUER damit."]])
	await ui.fade(1.0, 0.5)
	g.cine_end()
	g.cat_pinned = false
	_zelte_auf()
	for i in GAESTE.size():
		_npc_weg("gast%d" % i)

func _zelte_auf() -> void:
	if belegung.is_empty():
		belegung = { "finn": 0, "wea": 1, "dig": 2, "faw": 5, "arch": 4, "love": 3 }
	for i in GAESTE.size():
		var pl := int(belegung[GAESTE[i].id])
		var p: Vector3 = Zeltplatz.PLAETZE[pl]
		var yaw: float = [0.1, -0.12, 0.1, 0.0, PI + 0.1, 0.1][pl]
		zp._zelt("Zelt_First" if i != 5 else "Zelt_Rund", p, yaw, ZELTFARBE[i])
	g.map_view.set_info(zp.map_info())

# Der Lageplan: Karte anklicken, dann Platz anklicken
func _plan() -> void:
	var ui: GameUI = g.ui
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var pa := PanelContainer.new()
	pa.add_theme_stylebox_override("panel", ui.parchment(0.98))
	ui.place(pa, Control.PRESET_CENTER, -720, -400, 720, 400)
	ui.full.add_child(pa)
	ui.choice_panel = pa
	var alles := VBoxContainer.new()
	alles.add_theme_constant_override("separation", 8)
	pa.add_child(alles)
	var ti: Label = ui.lbl(34, Color(0.45, 0.15, 0.08), ui.font_b)
	ti.text = "Lageplan – wer zeltet wo?"
	ti.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	alles.add_child(ti)
	var un: Label = ui.lbl(19, Color(0.3, 0.22, 0.14), ui.font_i)
	un.text = "Links eine Anmeldung wählen, rechts einen Platz. Noch mal klicken räumt den Platz."
	un.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	alles.add_child(un)
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 22)
	alles.add_child(reihe)
	var li := VBoxContainer.new()
	li.add_theme_constant_override("separation", 7)
	reihe.add_child(li)
	var st := { "wahl": 0, "fertig": false }
	var karten: Array = []
	var felder: Array = []
	var gruppe := ButtonGroup.new()
	var auf := {}
	for i in GAESTE.size():
		var b: Button = ui.button("", "")
		b.custom_minimum_size = Vector2(610, 88)
		b.toggle_mode = true
		b.button_group = gruppe
		b.button_pressed = i == 0
		var gew: StyleBoxFlat = ui.parchment(1.0)
		gew.bg_color = Color(1.0, 0.88, 0.55)
		gew.border_color = Color(0.6, 0.2, 0.08)
		gew.set_border_width_all(3)
		b.add_theme_stylebox_override("pressed", gew)
		var r: RichTextLabel = ui.rich(18, Color(0.2, 0.14, 0.08))
		r.set_anchors_preset(Control.PRESET_FULL_RECT)
		r.offset_left = 16; r.offset_right = -14; r.offset_top = 9
		b.add_child(r)
		karten.append([b, r])
		b.pressed.connect(func(): st.wahl = i)
		li.add_child(b)
	# rechts der Plan: Wald oben, Iren links, Bulgaren rechts, Querweg, vordere Reihe, Tor unten
	var plan := Control.new()
	plan.custom_minimum_size = Vector2(740, 580)
	plan.clip_contents = true
	reihe.add_child(plan)
	plan.draw.connect(func():
		plan.draw_rect(Rect2(0, 0, 740, 580), Color(0.80, 0.82, 0.58))
		plan.draw_rect(Rect2(0, 0, 740, 92), Color(0.42, 0.52, 0.30))
		var w := Color(0.86, 0.76, 0.56)
		plan.draw_rect(Rect2(464, 40, 26, 540), w)
		plan.draw_rect(Rect2(0, 262, 740, 26), w)
		for i in 23:
			var c := Vector2(16 + i * 32.6, 30 + 14 * sin(i * 2.3))
			plan.draw_circle(c, 17, Color(0.27, 0.38, 0.20))
			plan.draw_arc(c, 17, 0, TAU, 18, Color(0.14, 0.2, 0.1), 1.6)
		plan.draw_circle(Vector2(261, 334), 15, Color(0.85, 0.42, 0.12))
		plan.draw_circle(Vector2(261, 334), 7, Color(1.0, 0.8, 0.3))
		plan.draw_circle(Vector2(716, 303), 9, Color(0.25, 0.45, 0.62))
		for i in 5:
			plan.draw_rect(Rect2(610 + i * 25, 528, 19, 26), Color(0.42, 0.28, 0.15))
		plan.draw_rect(Rect2(0, 0, 740, 580), Color(0.4, 0.28, 0.15), false, 3.0))
	for e in [["WALD  ·  ZUM STADION", Vector2(370, 60), 20], ["IREN", Vector2(8, 232), 20], ["BULGAREN", Vector2(612, 232), 20], ["Tor", Vector2(424, 550), 18], ["Feuer", Vector2(284, 322), 16], ["Wasser", Vector2(630, 292), 16], ["Örtlichkeiten", Vector2(494, 540), 16]]:
		var l: Label = ui.lbl(e[2], Color(0.22, 0.15, 0.08), ui.font_b)
		l.text = e[0]
		l.position = e[1]
		plan.add_child(l)
	var orte := [Vector2(6, 100), Vector2(232, 100), Vector2(504, 100), Vector2(150, 356), Vector2(504, 426), Vector2(504, 318)]
	for i in 6:
		var b: Button = ui.button("", "")
		b.position = orte[i]
		b.custom_minimum_size = Vector2(222, 122 if i < 3 else 98)
		b.set_deferred("size", b.custom_minimum_size)
		b.add_theme_font_size_override("font_size", 20)
		plan.add_child(b)
		felder.append(b)
		b.pressed.connect(func():
			g.audio.play("click", -4.0, 1.1)
			for k in auf.keys():
				if auf[k] == i:
					auf.erase(k)
					if k == st.wahl:
						return
			auf[st.wahl] = i
			# nächste offene Anmeldung vorwählen
			for q in GAESTE.size():
				if not auf.has((st.wahl + q) % GAESTE.size()):
					st.wahl = (st.wahl + q) % GAESTE.size()
					(karten[st.wahl][0] as Button).button_pressed = true
					break)
	var ok: Button = ui.button("Schlüssel ausgeben", "")
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ok.pressed.connect(func(): st.fertig = true)
	alles.add_child(ok)
	(karten[0][0] as Button).call_deferred("grab_focus")
	pa.set_meta("plan", [auf, st])
	while not (st.fertig and auf.size() == GAESTE.size()):
		st.fertig = false
		for i in GAESTE.size():
			var t := "[b]%s[/b]%s\n[i]%s[/i]" % [GAESTE[i].name, "   →  %s" % PLATZ_INFO[auf[i]][0] if auf.has(i) else "", GAESTE[i].wunsch]
			if karten[i][1].text != t:
				karten[i][1].text = t
		for i in 6:
			var wer = auf.find_key(i)
			felder[i].text = "%s\n%s" % [PLATZ_INFO[i][0] if wer == null else GAESTE[wer].name, (PLATZ_INFO[i][1] as String).replace(" · ", "\n")]
		ok.disabled = auf.size() < GAESTE.size()
		await g.get_tree().process_frame
	for i in GAESTE.size():
		belegung[GAESTE[i].id] = auf[i]
	pa.queue_free()
	ui.choice_panel = null
	g.audio.play("success", -6.0)
	if g.dev_mode == "":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

# ---------------------------------------------------------------- 3: Unauffällig bleiben
# Mr. Roberts geht seine Runde. Was er an Zauberei sieht, kostet ihn ein Stück Gedächtnis und Filch Punkte.
func _unauffaellig() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	g._set_sky("tag")
	zp.nacht(0.0)
	if belegung.is_empty():
		_zelte_auf()
	_npc_weg("roberts")
	var ro := _npc("roberts", "z_roberts", Zeltplatz.HUETTE + Vector3(3.2, 0, -3.0), PI, "Mr. Roberts")
	ro.look_target = null
	_setz(Vector3(0.6, 0, 29.0), PI)
	var faelle: Array = []                    # { ort: Callable/Vector3, name, weg: Callable, sieht: Callable→Vector3, erledigt }
	var fa := func(id: String, nm: String, ort: Vector3) -> Dictionary:
		var f := { "id": id, "name": nm, "ort": ort, "ok": false, "gesehen": false, "it": null }
		faelle.append(f)
		return f
	# Schornstein mit Rauch
	var f1: Dictionary = fa.call("schornstein", "Ein Zelt mit rauchendem Schornstein", Zeltplatz.SCHORNSTEIN)
	f1["weg"] = func(): zp.rauch.emitting = false
	f1.it = _it({ "pos": Zeltplatz.SCHORNSTEIN + Basis(Vector3.UP, 0.4) * Vector3(2.5, 0, -0.7), "r": 1.9, "label": "Schornstein mit dem Mopp zustopfen", "hold": 1.6, "sound": "mop", "on_done": func():
		_erledigt(f1)
		g.bubble(g.filch, "Da drin hustet einer. GUT so.", 2.4) })
	# Dreistöckiges Zelt
	var turm: Dictionary = zp.zelte.filter(func(z): return z.art == "Zelt_Turm")[0]
	var f2: Dictionary = fa.call("turm", "Ein Zelt mit drei Stockwerken", Zeltplatz.TURM)
	f2["weg"] = func():
		var staub := zp.make_steam(Zeltplatz.TURM + Vector3(0, 0.6, 0), 1.6, 1.4, 30)
		staub.one_shot = true
		var n: MeshInstance3D = turm.n
		var tw: Tween = n.create_tween()
		tw.tween_property(n, "scale", Vector3(1.05, 0.30, 1.05), 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func():
			n.visible = false
			var neu := HdProps.make("Zelt_First", Zeltplatz.TURM, 0.5, { "mat": { "Zeltstoff": HdProps._zelt(Color(0.12, 0.20, 0.36)) } })
			_ding(neu))
	f2.it = _it({ "pos": Zeltplatz.TURM + Basis(Vector3.UP, 0.5) * Vector3(0, 0, 2.7), "r": 1.9, "label": "Hering ziehen (zwei Stockwerke zu viel)", "hold": 1.4, "anim": "tinker", "on_done": func():
		_erledigt(f2)
		g.audio.play("clank", 0.0, 0.6)
		g.bubble(g.filch, "EIN Stockwerk. Wie alle andern.", 2.4) })
	# Zwei Pfauen vor dem Palast
	for i in 2:
		var pf: Dictionary = zp.pfauen[i]
		var f3: Dictionary = fa.call("pfau%d" % i, "Ein Pfau vor einem Seidenpalast", pf.heim)
		f3["weg"] = func():
			var ziel := Zeltplatz.PALAST + Basis(Vector3.UP, PI + 0.35) * Vector3(0, 0, 2.6)
			var n: Node3D = pf.n
			var d := ziel - n.position
			n.rotation.y = atan2(d.x, d.z)
			(pf.rad as Node3D).scale = Vector3(0.12, 0.7, 1.0)
			var tw := n.create_tween()
			tw.tween_property(n, "position", ziel, d.length() / 3.2)
			tw.tween_callback(func(): n.visible = false)
		f3.it = _it({ "pos": pf.heim, "r": 2.0, "who": "any", "label": "KSCH! (Pfau ins Zelt scheuchen)", "on_done": func():
			_erledigt(f3)
			g.audio.play("alert", -4.0, 1.7)
			if g.active == g.cat:
				g.bubble(g.cat, "FAUCH.", 1.6)
			else:
				g.bubble(g.filch, "Rein da! Muggel haben HÜHNER!", 2.2) })
	# Kind auf dem Spielzeugbesen
	var kind := _npc("kind", "kid2", Vector3(10, 0, -3.6), 0.0, "Kind auf Besen")
	kind.look_target = null
	kind.manual = true
	kind.set_solid(false)
	kind.rig.sit = 1.0
	kind.rig.seat_h = 0.42
	kind.ground = Callable()
	var bs := HdProps.make("Besen", Vector3(0, 0.40, 0.75), 0.0, { "scale": 0.8 })
	bs.rotation = Vector3(-PI / 2, 0, 0)
	kind.model.add_child(bs)
	var f4: Dictionary = fa.call("besen", "Ein Kind, das FLIEGT", Vector3(9, 0, -3.6))
	f4["weg"] = func():
		kind.set_meta("unten", true)
	f4.it = _it({ "pos": func(): return Vector3(kind.global_position.x, 0, kind.global_position.z), "r": 1.7, "label": "Am Reisig festhalten!", "on_done": func():
		_erledigt(f4)
		g.audio.play("clank", -6.0, 1.4)
		g.bubble(kind, "Mama hat gesagt, ich darf!", 2.2, 1.9)
		g.bubble(g.filch, "Und ICH hab gesagt: LANDEN.", 2.4) })
	# Archie im Nachthemd
	var ar := _npc("archie", "z_archie", Zeltplatz.WASSER + Vector3(2.0, 0, 0.4), -PI / 2, "Archie")
	var f5: Dictionary = fa.call("archie", "Ein alter Herr im geblümten Nachthemd", ar.global_position)
	f5["weg"] = func():
		ar.go([Vector3(12, 0, 5), Vector3(20, 0, 5.0)], 1.5)
	f5.it = _it({ "pos": ar.global_position, "r": 2.2, "label": "Archie auf die Hose ansprechen", "on_done": func(): _archie(f5, ar) })
	# Arthur und die Streichhölzer
	var at := _npc("arthur", "z_arthur", Zeltplatz.FEUER + Vector3(1.75, 0, 0.1), -PI / 2, "Arthur Weasley")
	at.rig.crouch = 0.8
	var f6: Dictionary = fa.call("feuer", "Arthur Weasley, kurz davor, mit dem Zauberstab Feuer zu machen", Zeltplatz.FEUER)
	f6["weg"] = func():
		dinge.append(HdProps.holzfeuer(zp.root, Zeltplatz.FEUER + Vector3(0, 0.1, 0), Vector2(0.28, 0.28), 0.8, 34))
		at.rig.crouch = 0.0
	f6.it = _it({ "pos": at.global_position, "r": 2.0, "label": "Zeigen, wie ein Streichholz geht", "hold": 1.3, "anim": "tinker", "on_done": func():
		_erledigt(f6)
		g.bubble(at, "Es BRENNT! Ganz ohne Stab! GENIAL!", 3.0)
		g.bubble(g.filch, "Vierzig Jahre mach ich das. Nie hat einer geklatscht.", 3.4, 2.5) })
	ui.show_hud(true)
	g.cine_begin()
	g.cine_shot(Vector3(14.0, 10.5, 33.0), Vector3(-6.0, 0.0, 6.0), 62.0)
	await ui.fade(0.0, 0.6)
	await ui.say([
		["erzaehler", "Mittag. Der Platz ist voll. Unauffällig ist hier niemand."],
		["crouch", "Mr. Filch. Der Muggel beginnt seine Runde. Wenn er noch EINMAL etwas sieht, vergisst er seinen Vornamen."], ["filch", "Pfauen. Schornsteine. Ein Nachthemd. Ich hab's GESEHEN."]] if nur == "" else [["filch", "Pfauen. Schornsteine. Ein Nachthemd. Ich hab's GESEHEN."]])
	g.cine_end()
	g.control_lock = false
	g.set_camera_behind(g.filch)
	ui.tip("Räum die [b]Zauberei[/b] weg, bevor [b]Mr. Roberts[/b] sie auf seiner Runde sieht. Er ist auf der Karte. Du kannst ihn [b]ablenken[/b]. Pfauen fürchten auch die Katze.", 10.0)
	var ab := { "bis": 0.0, "cd": 0.0, "wirr": 0.0 }
	var frage := _it({ "pos": func(): return ro.global_position, "r": 2.2, "label": "Mr. Roberts ablenken", "immer": true, "cond": func(): return ab.cd <= 0.0 and ab.wirr <= 0.0, "on_done": func():
		ab.bis = 9.0
		ab.cd = 26.0
		var i := randi() % 4
		g.bubble(g.filch, ["Was kostet hier eigentlich das Kurzparken?", "Ist das da Ihr Zaun? SCHÖNER Zaun.", "Erzählen Sie noch mal von der Radkappe.", "Darf man hier grillen? Und WAS?"][i], 2.6)
		g.bubble(ro, ["Kurzparken? Na, das kommt drauf an, wie kurz …", "Den hat mein Großvater gesetzt. Also, den dritten Pfosten …", "So groß wie mein Kopf! Und dann sagt der zu mir …", "Würstchen ja. Pfauen nein. … Wieso sag ich Pfauen?"][i], 5.0) })
	var pi_ := 0
	var schluss := { "s": false }
	g.skip_fn = func(): schluss.s = true
	var w := 0.0
	while not schluss.s:
		var dt := await _bild()
		if dt <= 0.0:
			continue
		# Kind fliegt Kreise in Kopfhöhe
		if not f4.ok:
			w += dt * 0.62
			var p := Vector3(9.0 + cos(w) * 3.2, 0.55 + 0.25 * sin(w * 2.7), -3.4 + sin(w) * 2.0)
			var v := Vector3(-sin(w) * 3.2, 0, cos(w) * 2.0)
			kind.global_position = p
			kind.yaw = atan2(v.x, v.z)
			kind.model.rotation.y = kind.yaw
			f4.ort = Vector3(p.x, 0, p.z)
		elif kind.has_meta("unten") and kind.manual:
			kind.manual = false
			kind.rig.sit = 0.0
			kind.global_position.y = 0.0
			bs.visible = false
			kind.ground = zp.ground_at
			kind.go([Vector3(4.0, 0, 4.0)], 1.6)
		ab.cd -= dt
		if ab.wirr > 0.0:
			ab.wirr -= dt
			ro.path = []
		elif ab.bis > 0.0:
			ab.bis -= dt
			ro.path = []
			ro.face_point(g.active.global_position)
		elif ro.arrived():
			if pi_ >= RUNDE.size():
				break
			ro.go([RUNDE[pi_]], 1.6)
			pi_ += 1
		else:
			for f in faelle:
				if f.ok:
					continue
				var d: Vector3 = f.ort - ro.global_position
				d.y = 0
				if d.length() < (13.5 if f.id.begins_with("pfau") else 10.5):
					_gesehen(f, ro)
					ab.wirr = 5.5
					break
		var rest := faelle.filter(func(f): return not f.ok)
		if rest.is_empty():
			break
		_tafel("Zauberei verschwinden lassen: [b]%d/%d[/b]\n[font_size=18]%s[/font_size]" % [faelle.size() - rest.size(), faelle.size(), "\n".join(rest.slice(0, 7).map(func(f): return "• " + f.name))])
		for f in faelle:
			if not f.ok and not _mk.has(f.id):
				_marke(f.id, f.ort, 3.0)
	g.skip_fn = Callable()
	_weg(frage)
	for f in faelle:
		_weg(f.it)
		_marke_weg(f.id)
	var gut := faelle.filter(func(f): return f.ok and not f.gesehen).size()
	var gesehen := faelle.filter(func(f): return f.gesehen).size()
	pk["Unauffällig"] = gut * 2 + (2 if gesehen == 0 and gut == faelle.size() else 0)
	if g.dev_mode != "":
		print("DEV: Unauffällig %d, gesehen %d von %d, %d s" % [gut, gesehen, faelle.size(), int(uhr)])
	if gesehen == 0 and gut == faelle.size():
		g.erfolge.gib("muggelgerecht")
	_tafel("")
	g.control_lock = true
	await ui.say([["roberts", "Schöner Platz, sag ich immer. Ruhig. Normale Leute."], ["filch", "Ganz normale Leute."]] if gesehen < 3 else [["roberts", "Schöner Tag … Herr … wie heiß ICH noch mal?"], ["filch", "Roberts."], ["roberts", "Das klingt gut. Das nehm ich."]])
	g.control_lock = false

func _erledigt(f: Dictionary) -> void:
	if f.ok:
		return
	f.ok = true
	_marke_weg(f.id)
	g.audio.play("success", -8.0, 1.1)
	(f.weg as Callable).call()

func _gesehen(f: Dictionary, ro: Npc) -> void:
	f.gesehen = true
	f.ok = true
	_weg(f.it)
	_marke_weg(f.id)
	ro.path = []
	ro.face_point(f.ort)
	g.audio.play("alert", -2.0)
	g.bubble(ro, "WAS ist DAS denn?!", 2.0)
	g.ui.toast("%s. Mr. Roberts hat es gesehen." % f.name, 3.0)
	await g.wait(2.2)
	if not is_instance_valid(ro) or not npcs.has("roberts"):
		return
	g.audio.play("whoosh", -2.0, 1.5)
	var l := OmniLight3D.new()
	l.light_color = Color(0.85, 0.95, 1.0)
	l.light_energy = 6.0
	l.omni_range = 5.0
	_ding(l)
	l.global_position = ro.global_position + Vector3(0, 1.9, 0.3)
	var tw := l.create_tween()
	tw.tween_property(l, "light_energy", 0.0, 0.7)
	tw.tween_callback(l.queue_free)
	g.bubble(ro, ["Ich … wollte ich nicht was?", "Schönen Feierabend. Oder guten Morgen?", "Frohe Ostern!", "Wer sind Sie? Wer bin ICH?"].pick_random(), 3.2)
	(f.weg as Callable).call()

func _archie(f: Dictionary, ar: Npc) -> void:
	ar.face_point(g.filch.global_position)
	await g.say([["filch", "Sie. SIE da. Was ist DAS?"], ["archie", "Das hab ich in einem Muggelladen gekauft. Muggel tragen so was."], ["filch", "Muggel-FRAUEN tragen so was. Nachts. Mit fünfundachtzig."], ["archie", "Mir ist egal, wer es trägt. Ich hab gern eine frische Brise um den Allerwertesten."]])
	var c: int = await g.choose("Archie weigert sich. Der Wind frischt auf.", ["Die Ersatzhose vom Haken (Mr. Roberts vermisst sie schon)", "„Dann sind Sie eben eine Vogelscheuche. Arme HOCH.“", "„Ich hab auch gern eine Brise. Aber DRIN.“"], "", false)
	if c == 0:
		await g.say([["archie", "Kratzt."], ["filch", "Das ist der SINN von Hosen."]])
	elif c == 1:
		await g.say([["archie", "So?"], ["filch", "Höher. Und wenn der Muggel kommt: nicht blinzeln."], ["erzaehler", "Archie steht den Rest des Tages im Bulgarenviertel. Es landen drei Krähen auf ihm."]])
	else:
		await g.say([["archie", "… Sie sind ein Mann von Welt."], ["archie", "Also gut. Ich geh rein. Aber der Reißverschluss vom Zelt bleibt OFFEN."]])
	_erledigt(f)

# ---------------------------------------------------------------- 4: Klodienst
func _klodienst() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.4)
	g._set_sky("gasse")
	zp.nacht(0.0)
	if belegung.is_empty():
		_zelte_auf()
	for k in ["kind", "archie", "arthur", "roberts"]:
		_npc_weg(k)
	var K := Zeltplatz.KLO
	_setz(K + Vector3(5.2, 0, -3.4), 0.0)
	var ba := _npc("bagman", "z_bagman", K + Vector3(3.0, 0, -4.2), 0.6, "Ludo Bagman")
	var st := { "rollen": 3, "gut": 0, "busch": 0, "ab": false }
	var kab: Array = []
	for i in Zeltplatz.KLOS:
		var sch := zp.label("FREI", zp.klo_pos(i) + Vector3(0, 2.33, -0.76), 34, Color(0.5, 0.95, 0.5), PI, 10)
		sch.pixel_size = 0.006
		dinge.append(sch)
		kab.append({ "st": "frei", "t": 0.0, "wer": null, "l": sch, "auf": 1.0 })
	# Klorollen-Stapel am Zaun links
	var stapel := K + Vector3(-1.9, 0, -0.9)
	for i in 9:
		_ding(HdProps.make("Klorolle", stapel + Vector3((i % 3) * 0.13 - 0.13, (i / 3) * 0.112 + 0.42, 0), 0.0))
	_ding(HdProps.make("Kiste", stapel, 0.0, { "size": Vector3(0.62, 0.42, 0.42) }))
	var its4: Array = []
	its4.append(_it({ "pos": stapel, "r": 1.6, "label": "Klorollen holen (3)", "immer": true, "hold": 0.4, "cond": func(): return st.rollen < 3, "on_done": func():
		st.rollen = 3
		g.audio.play("paper", -2.0) }))
	for i in Zeltplatz.KLOS:
		var k: Dictionary = kab[i]
		var vor := zp.klo_pos(i) + Vector3(0, 0, -1.25)
		its4.append(_it({ "pos": vor, "r": 1.35, "label": "Rolle unter der Tür durchschieben", "immer": true, "hold": 0.45, "sound": "paper", "cond": func(): return k.st == "papier" and st.rollen > 0, "on_done": func():
			st.rollen -= 1
			k.st = "besetzt"
			k.t = 2.2
			g.audio.play("paper")
			g.bubble(g.filch, ["Zwei Blatt pro Person!", "Da. Und SPAREN.", "Nicht aufwickeln. FALTEN."].pick_random(), 1.8) }))
		its4.append(_it({ "pos": vor, "r": 1.35, "label": "Pömpeln!", "immer": true, "hold": 1.5, "anim": "tinker", "sound": "splat", "cond": func(): return k.st == "verstopft", "on_done": func():
			k.st = "frei"
			g.audio.play("splat", 0.0, 0.7)
			g.bubble(g.filch, ["Ein HUT. Wer macht so was.", "Das war mal ein Omniglas.", "Ein Frosch. Der lebt noch!", "Ich frag nicht."].pick_random(), 2.0) }))
		its4.append(_it({ "pos": vor, "r": 1.35, "label": "Auswischen", "immer": true, "hold": 1.0, "sound": "mop", "cond": func(): return k.st == "dreckig", "on_done": func():
			k.st = "frei"
			g.audio.play("mop") }))
	g.cine_begin()
	g.cine_shot(K + Vector3(1.4, 2.1, -8.4), K + Vector3(5.6, 1.1, 0.0), 58.0)
	await ui.fade(0.0, 0.5)
	await ui.say([
		["bagman", "Ah, der Klomann! Ludo Bagman, magische Sportarten! Fünf Häuschen für alle, hab ich ausgerechnet! Man geht ja nur einmal am Tag!"], ["filch", "WER geht nur einmal am Tag?"], ["bagman", "Ich! Meistens!"],
		["erzaehler", "Vier Uhr nachmittags. Es gab Kürbissaft. Für alle. Umsonst."]])
	g.cine_end()
	ba.go([K + Vector3(-6, 0, -6.4), Vector3(0, 0, 24)], 2.0)
	g.control_lock = false
	g.set_camera_behind(g.filch)
	ui.tip("Halte die [b]Häuschen[/b] in Betrieb: [b]Papier[/b] durchschieben, [b]pömpeln[/b], [b]wischen[/b]. Wer zu lange wartet, geht in den [b]Busch[/b]. Neue Rollen liegen links.", 9.0)
	g.skip_fn = func(): st.ab = true
	var schlange: Array = []          # { n, geduld, st, i, kab }
	var alle: Array = []
	var neu := 0.0
	var nr := 0
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	while not st.ab and (nr < KUNDEN.size() or not alle.is_empty()):
		var dt := await _bild()
		if dt <= 0.0:
			continue
		neu -= dt
		if neu <= 0.0 and nr < KUNDEN.size() and schlange.size() < 7:
			neu = lerpf(4.0, 1.7, float(nr) / KUNDEN.size())
			var n: Npc = g.make_npc(KUNDEN[nr], Vector3(-1.0 + rng.randf() * 2.0, 0, 26.0 + rng.randf()), PI / 2, "student" if KUNDEN[nr].begins_with("kid") else "adult")
			n.set_map("Gast", false)
			n.set_solid(false)
			n.look_target = null
			var q := { "n": n, "geduld": 17.0, "st": "wartet", "kab": -1, "nr": nr }
			npcs["kunde%d" % nr] = n
			schlange.append(q)
			alle.append(q)
			nr += 1
		# Schlange: aufrücken, der erste nimmt das nächste freie Häuschen
		for i in schlange.size():
			var q: Dictionary = schlange[i]
			var ziel := K + Vector3(-1.6 - i * 1.05, 0, -4.6)
			if (q.n as Npc).global_position.distance_to(ziel) > 0.4:
				(q.n as Npc).go([ziel], 2.6)
			elif q.n.arrived():
				q.n.face_point(K + Vector3(5, 0, -1))
				q.n.rig.crouch = 0.12 * (0.5 + 0.5 * sin(g.t * 7.0 + i)) if q.geduld < 11.0 else 0.0
			q.geduld -= dt
			if q.geduld < 9.0 and not q.has("ruf"):
				q["ruf"] = true
				g.bubble(q.n, ["Ich halt's nicht mehr!", "Dauert das noch LANGE?", "Ich tanze nicht. Ich MUSS.", "Nix verstehen! Nix … oh. OH."][rng.randi() % 4], 2.6)
		for q in schlange.duplicate():
			if q.geduld <= 0.0:
				schlange.erase(q)
				q.st = "busch"
				st.busch += 1
				g.bubble(q.n, "Dann eben der BUSCH!", 2.4)
				g.audio.play("fail", -8.0)
				q.n.rig.crouch = 0.0
				q.n.go([Vector3(9.0, 0, 38.0)], 4.2)
		if not schlange.is_empty():
			for i in kab.size():
				if kab[i].st == "frei":
					var q: Dictionary = schlange.pop_front()
					q.st = "hin"
					q.kab = i
					q.n.rig.crouch = 0.0
					kab[i].st = "kommt"
					kab[i].wer = q
					q.n.go([zp.klo_pos(i) + Vector3(0, 0, -1.7), zp.klo_pos(i) + Vector3(0, 0, -0.35)], 2.8)
					break
		for q in alle.duplicate():
			if q.st == "hin" and q.n.arrived():
				q.st = "drin"
				var k: Dictionary = kab[q.kab]
				q.n.visible = false
				g.audio.play("clank", -10.0, 1.2)
				if rng.randf() < 0.5:
					k.st = "papier"
					g.bubble(q.n, "", 0.1)
				else:
					k.st = "besetzt"
				k.t = rng.randf_range(4.0, 7.0)
			elif q.st in ["busch", "fertig"] and q.n.arrived():
				alle.erase(q)
				npcs.erase("kunde%d" % q.nr)
				q.n.queue_free()
		for i in kab.size():
			var k: Dictionary = kab[i]
			if k.st == "besetzt":
				k.t -= dt
				if k.t <= 0.0:
					var q: Dictionary = k.wer
					q.st = "fertig"
					q.n.visible = true
					q.n.go([zp.klo_pos(i) + Vector3(0, 0, -2.0), K + Vector3(-3.0, 0, -6.6), Vector3(1.0, 0, 25.0)], 1.9)
					st.gut += 1
					g.audio.play("pickup", -6.0, 1.0 + st.gut * 0.03)
					if rng.randf() < 0.35:
						g.bubble(q.n, ["Ah.", "Ein neuer Mensch.", "Da drin wohnt was.", "Fünf Sterne.", "Ich würde da jetzt nicht rein."][rng.randi() % 5], 2.0)
					var r := rng.randf()
					k.st = "verstopft" if r < 0.42 else ("dreckig" if r < 0.80 else "frei")
					k.wer = null
			elif k.st == "papier":
				k.t -= dt
				if k.t <= 0.0:
					k.t = 4.5
					g.bubble(k.l, ["PAPIER!", "Hallo?! HALLO?!", "Hier ist nur noch die ROLLE!", "Ich nehm auch den Tagespropheten!"][rng.randi() % 4], 2.4, 0.5)
			var t: Array = { "frei": ["FREI", Color(0.5, 0.95, 0.5)], "kommt": ["FREI", Color(0.5, 0.95, 0.5)], "besetzt": ["BESETZT", Color(0.9, 0.86, 0.7)], "papier": ["PAPIER!", Color(1.0, 0.75, 0.25)], "verstopft": ["VERSTOPFT", Color(1.0, 0.4, 0.3)], "dreckig": ["DRECKIG", Color(0.85, 0.6, 0.35)] }[k.st]
			if k.l.text != t[0]:
				k.l.text = t[0]
				k.l.modulate = t[1]
			k.auf = move_toward(k.auf, 0.0 if k.st in ["besetzt", "papier"] else (1.0 if k.st != "dreckig" else 0.6), dt * 4.0)
			(zp.klo_tuer[i] as Node3D).rotation.y = PI + k.auf * 1.9
		_tafel("Klodienst: [b]%d/%d[/b] zufrieden   Busch: [b]%d[/b]\n[font_size=18]Rollen im Mantel: %s   Schlange: %d[/font_size]" % [st.gut, KUNDEN.size(), st.busch, "●".repeat(st.rollen) + "○".repeat(3 - st.rollen), schlange.size()])
	g.skip_fn = Callable()
	for i in its4:
		_weg(i)
	for q in alle:
		npcs.erase("kunde%d" % q.nr)
		if is_instance_valid(q.n):
			q.n.queue_free()
	for k in kab:
		if is_instance_valid(k.l):
			k.l.queue_free()
	for t in zp.klo_tuer:
		t.rotation.y = PI
	pk["Klodienst"] = clampi(roundi(20.0 * st.gut / KUNDEN.size()), 0, 20)
	if g.dev_mode != "":
		print("DEV: Klodienst %d zufrieden, %d Busch, %d s" % [st.gut, st.busch, int(uhr)])
	if st.busch == 0 and st.gut == KUNDEN.size():
		g.erfolge.gib("klodienst")
	_tafel("")
	g.control_lock = true
	await ui.say([["filch", "Vierzehn Leute. Einundzwanzig Rollen. Und EIN Omniglas."] if st.busch < 3 else ["filch", "Der Busch dahinten ist hinüber. Den gießt morgen KEINER."], ["filch", "Und wer sagt Danke? KEINER sagt Danke."]])
	_npc_weg("bagman")

# ---------------------------------------------------------------- 5: Abend, Wette, Goldregen
func _abend() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.5)
	g._set_sky("meerabend")
	zp.nacht(1.0)
	if belegung.is_empty():
		_zelte_auf()
	var F := Zeltplatz.FEUER
	var feuer: GPUParticles3D = HdProps.holzfeuer(zp.root, F + Vector3(0, 0.1, 0), Vector2(0.28, 0.28), 0.9, 40)
	dinge.append(feuer)
	var fl := OmniLight3D.new()
	fl.light_color = Color(1.0, 0.62, 0.3)
	fl.light_energy = 2.4
	fl.omni_range = 8.0
	_ding(fl)
	fl.position = F + Vector3(0, 0.9, 0)
	var ba := _npc("bagman", "z_bagman", F + Vector3(2.6, 0, -1.6), -1.0, "Ludo Bagman")
	_npc_weg("roberts")
	var ro := _npc("roberts", "z_roberts", F + Vector3(-1.88, 0, -0.24), 1.45, "Mr. Roberts")
	ro.rig.sit = 1.0
	ro.rig.seat_h = 0.40
	_setz(F + Vector3(0.74, 0, 1.75), PI + 0.4, Vector3(-0.9, 0, 0.0))
	g.filch.setzen(F + Vector3(0.74, 0.05, 1.75), PI + 0.4, 0.42)
	g.cat_pinned = true
	g.cine_begin()
	g.cine_shot(F + Vector3(-2.6, 1.9, 4.9), F + Vector3(0.9, 0.95, -0.4), 50.0)
	await ui.fade(0.0, 0.8)
	await ui.say([
		["erzaehler", "Um neun leuchten im Wald die Laternen. Hunderttausend Menschen gehen hinein. Zwei bleiben am Feuer sitzen."],
		["roberts", "Alle weg. Wo gehen die hin?"], ["filch", "Pilze suchen."], ["roberts", "Hunderttausend Leute?"], ["filch", "Sind GROSSE Pilze."],
		["bagman", "Mr. Filch! Der letzte Mann ohne Wette! Irland oder Bulgarien? Wer fängt den Schnatz? Ich nehme auch Stiefel!"]])
	var c: int = await g.choose("Bagmans Wettbuch", ["Irland gewinnt", "Bulgarien gewinnt", "Irland gewinnt. ABER Krum fängt den Schnatz"], "Einsatz: der Lohn von heute. Fünf Galleonen.\n[i]„Das Letzte ist UNMÖGLICH, das haben mir heute schon zwei Rotschöpfe angedreht!“[/i]", false)
	g.control_lock = true
	wette = clampi(c, 0, 2)
	await ui.say([["bagman", ["Solide! Langweilig, aber solide!", "Mutig! Krum allein gegen sieben! Mutig!", "SCHON WIEDER?! Was wissen Sie alle?!"][wette]], ["filch", "Ich hab die Klos geputzt. Da hört man ALLES."]])
	_npc_weg("bagman")
	g.cine_shot(Vector3(-4.0, 2.2, 7.6), Vector3(3.0, 9.0, -40.0), 62.0)
	g.audio.play("cackle", -16.0, 0.5)
	await ui.say([
		["erzaehler", "Hinter dem Wald brüllt das Stadion. Man hört eine Stimme, sehr groß und sehr fern: „TROY! … MULLET! … MORAN! …“"], ["roberts", "Laut, die Pilze."],
		["erzaehler", "Dann ein Geräusch, als ob der Himmel Luft holt."], ["erzaehler", "„KRUM FÄNGT DEN SCHNATZ – ABER IRLAND GEWINNT!“"],
		["filch", ["Fünf Galleonen Gewinn. Endlich zahlt sich was AUS.", "Pah. War klar. War mir sowas von klar.", "HA! HAHA! Fünfzig Galleonen! FÜNFZIG!"][wette]]])
	gold = [10, 0, 50][wette]
	await ui.say([["erzaehler", "Und dann ziehen die Kobolde der Iren über den Platz, und es regnet Gold."]])
	g.cine_end()
	g.cat_pinned = false
	g.filch.aufstehen()
	g.control_lock = true
	g._set_sky("night")
	g.dark_level = false
	_setz(Vector3(0, 0, 8.0), PI)
	await _goldregen()
	g.control_lock = true
	await ui.say([["filch", "%d Galleonen. Ich bin REICH, meine Süße. REICH!" % gold], ["filch", "Weißt du, was das heißt? Das heißt, ich KÜNDIGE."]] if gold > 0 else [["filch", "Alles für die anderen. Wie IMMER."], ["filch", "Aber wenn ich reich WÄR, würd ich kündigen. Ich schreib den Brief schon mal."]])
	var b: int = await g.choose("Kündigung", ["„Sehr geehrter Dumbledore. Wischen Sie SELBER.“", "„Hiermit kündige ich. Der Mopp gehört MIR.“", "„Danke für alles. Nein. Danke für NICHTS. Doch. Für die Katze.“"], "Ein Bogen Briefpapier vom Ministerium. Auf der Rückseite ein Lageplan der Klos.", false)
	g.control_lock = true
	brief = clampi(b, 0, 2)
	g.audio.play("ink", -2.0)
	await ui.say([["filch", "Den bringst du morgen zur Eule, meine Süße. Gleich als Erstes."], ["norris", "…"], ["erzaehler", "Mrs. Norris nimmt den Umschlag ins Maul. Sie sieht nicht begeistert aus. Das heißt nichts. Sie sieht nie begeistert aus."]])

# Leprechan-Gold: es prasselt eine halbe Minute; einsammeln durch Drüberlaufen
func _goldregen() -> void:
	var ui: GameUI = g.ui
	var mu: Array = []
	var bl := CylinderMesh.new()
	bl.top_radius = 0.075
	bl.bottom_radius = 0.075
	bl.height = 0.018
	bl.radial_segments = 20
	var mt := StandardMaterial3D.new()
	mt.albedo_color = Color(1.0, 0.74, 0.24)
	mt.metallic = 1.0
	mt.roughness = 0.22
	mt.emission_enabled = true
	mt.emission = Color(1.0, 0.7, 0.2)
	mt.emission_energy_multiplier = 0.35
	bl.material = mt
	var gr := OmniLight3D.new()
	gr.light_color = Color(0.45, 1.0, 0.4)
	gr.light_energy = 1.6
	gr.omni_range = 26.0
	_ding(gr)
	gr.position = Vector3(0, 11, 2)
	var leute: Array = []
	for i in 5:
		var n := _npc("fest%d" % i, ["z_ire", "s2", "z_ire", "s6", "kid3"][i], Vector3(-6.0 + i * 3.3, 0, 1.2 - (i % 2) * 5.0), randf() * TAU)
		n.look_target = null
		leute.append(n)
	await ui.fade(0.0, 0.4)
	g.cine_end()
	g.control_lock = false
	ui.tip("Es regnet [b]Gold[/b]! Lauf drüber, solange es liegt.", 5.0)
	var t := 0.0
	var neu := 0.0
	var start := gold
	var st := { "ab": false }
	g.skip_fn = func(): st.ab = true
	while t < 32.0 and not st.ab:
		var dt := await _bild()
		t += dt
		neu -= dt
		if neu <= 0.0 and t < 27.0:
			neu = 0.16
			var m := MeshInstance3D.new()
			m.mesh = bl
			_ding(m)
			var c := g.filch.global_position as Vector3
			m.position = Vector3(clampf(c.x + randf_range(-9, 9), -40, 40), 9.0 + randf() * 3.0, clampf(c.z + randf_range(-9, 9), -8.0, 28.0))
			m.rotation = Vector3(randf() * TAU, randf() * TAU, 0)
			mu.append({ "n": m, "v": 0.0, "da": 0.0 })
		for i in range(mu.size() - 1, -1, -1):
			var e: Dictionary = mu[i]
			var m: MeshInstance3D = e.n
			if m.position.y > 0.03:
				e.v += 9.0 * dt
				m.position.y = maxf(0.03, m.position.y - e.v * dt)
				m.rotation.x += 7.0 * dt
				if m.position.y <= 0.03:
					m.rotation = Vector3(0.06, m.rotation.y, 0)
			else:
				e.da += dt
				var d := Vector2(m.position.x - g.active.global_position.x, m.position.z - g.active.global_position.z).length()
				if d < 0.95:
					gold += 1
					g.audio.play("click", -6.0, 1.6 + randf() * 0.4)
					m.queue_free()
					mu.remove_at(i)
				elif e.da > 9.0:
					m.queue_free()
					mu.remove_at(i)
		for n: Npc in leute:
			if n.arrived():
				n.go([Vector3(randf_range(-9, 9), 0, randf_range(-6, 5))], 2.4)
		_tafel("Goldregen!   [b]%d Galleonen[/b]\n[font_size=18]Noch %d Sekunden[/font_size]" % [gold, ceili(maxf(0.0, 32.0 - t))])
	g.skip_fn = Callable()
	for e in mu:
		e.n.queue_free()
	for i in 5:
		_npc_weg("fest%d" % i)
	gr.queue_free()
	_tafel("")
	if g.dev_mode != "":
		print("DEV: Goldregen +%d" % (gold - start))

# ---------------------------------------------------------------- 6: Die Nacht
func _nacht() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.7)
	g._set_sky("night")
	g.dark_level = true
	g.hp = 100.0
	ui.set_hp(100.0)
	zp.nacht(0.35)
	g.audio.set_track("titel")
	if belegung.is_empty():
		_zelte_auf()
	for k in ["roberts", "bagman"]:
		_npc_weg(k)
	for b in BRENNT:
		dinge.append(HdProps.holzfeuer(zp.root, b + Vector3(0, 0.7, 0), Vector2(1.0, 1.1), 2.6, 70))
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.5, 0.2)
		l.light_energy = 4.5
		l.omni_range = 15.0
		_ding(l)
		l.position = b + Vector3(0, 2.6, 0)
	# Der Zug: fünf Masken, darüber schwebt Mr. Roberts
	var zug: Array = []
	for i in 5:
		var n := _npc("maske%d" % i, "z_maske", MARSCH[0] + _reih(i), PI, "Vermummter" if i == 0 else "")
		n.look_target = null
		n.maskieren()
		n.set_solid(false)
		zug.append({ "n": n, "cd": 1.5 + i * 0.5 })
	var ro := _npc("roberts", "z_roberts", MARSCH[0] + Vector3(0, 4.0, 0), 0.0, "Mr. Roberts")
	ro.manual = true
	ro.ground = Callable()
	ro.look_target = null
	ro.set_solid(false)
	var kinder: Array = []
	for i in VERSTECKE.size():
		var n := _npc("klein%d" % i, "kid%d" % (1 + i % 4), VERSTECKE[i], randf() * TAU, "")
		n.look_target = null
		n.scale = Vector3.ONE * 0.86
		n.rig.crouch = 1.0
		n.set_solid(false)
		kinder.append({ "n": n, "st": "da", "ruf": randf() * 4.0, "i": i })
	_grube_bauen()
	_setz(Vector3(-6.0, 0, 30.2), PI - 0.2)
	g.cine_begin()
	g.cine_shot(Vector3(-4.6, 1.5, 27.2), Vector3(-6.2, 1.5, 30.2), 40.0)
	await ui.fade(0.0, 1.0)
	await ui.say([
		["filch", "Geld macht müde, meine Süße. Wieso SINGEN die Iren denn nicht mehr?"], ["norris", "MRAU!"]])
	g.cine_shot(Vector3(4.2, 1.7, 27.5), Vector3(-0.2, 2.9, 19.0), 50.0)
	await ui.say([
		["erzaehler", "Das ist kein Gesang. Mitten auf dem Hauptweg marschieren Vermummte. Es brennt."], ["erzaehler", "Über ihnen in der Luft dreht sich Mr. Roberts, langsam, wie ein Drachen an einer Schnur. Sie lachen."],
		["filch", "Das ist MEIN Platzwart."], ["arthur", "Filch! Die Kinder! Sie haben sich zwischen den Zelten versteckt! In den WALD mit ihnen!"], ["filch", "Kinder. … Immer die KINDER."]])
	g.cine_end()
	g.control_lock = false
	g.set_camera_behind(g.filch)
	ui.tip("Fünf [b]Kinder[/b] verstecken sich zwischen den Zelten. Führ sie zur [b]Lichtung im Wald[/b]. Schleich und mach die Laterne aus, wenn der [b]Zug[/b] kommt. [b]Mrs. Norris[/b] sieht keiner, und sie wittert die Kinder.", 11.0)
	var st := { "da": 0, "ab": false }
	g.skip_fn = func(): st.ab = true
	_marke("sammel", Zeltplatz.SAMMEL, 3.4)
	for k in kinder:
		k["it"] = _it({ "pos": func(): return k.n.global_position, "r": 1.9, "label": "„Psst. Mitkommen.“", "immer": true, "cond": func(): return k.st == "da", "on_done": func():
			k.st = "mit"
			k.n.rig.crouch = 0.0
			_marke_weg("kind%d" % k.i)
			g.bubble(k.n, ["Bist du auch ein Böser?", "Ich will zu Mama.", "Ich hab in die Hose gemacht.", "Ist das deine Katze?", "Du riechst nach Klo."][k.i], 2.4, 1.8)
			g.bubble(g.filch, ["Schlimmer. Ich bin HAUSMEISTER.", "Die ist im Wald. Komm.", "Macht nichts. Ich hab Papier.", "Umgekehrt. Ich bin ihr Mensch.", "Das ist EHRLICHE Arbeit. Lauf."][k.i], 2.6, 2.2) })
	var spur: Array = []
	var flueche: Array = []
	var sg := { "k": 0, "zorn": 0.0, "pos": MARSCH[0], "yaw": PI, "runde": MARSCH, "v": 1.6, "halt": 2.0, "neu": 0.0, "weg": [] }
	# Zwei Nachzügler durchsuchen die Zelte auf eigene Faust
	var allein: Array = []
	for i in 2:
		var n := _npc("allein%d" % i, "z_maske", ALLEIN[i][0], 0.0, "Vermummter")
		n.look_target = null
		n.maskieren()
		n.set_solid(false)
		allein.append({ "zug": [{ "n": n, "cd": 2.0 }], "sg": { "k": 1, "zorn": 0.0, "pos": ALLEIN[i][0], "yaw": 0.0, "runde": ALLEIN[i], "v": 1.15, "halt": 2.0, "neu": 0.0, "weg": [] } })
	while st.da < kinder.size() and not st.ab:
		var dt := await _bild()
		if dt <= 0.0:
			continue
		var f: Vector3 = g.filch.global_position
		if spur.is_empty() or (spur[0] as Vector3).distance_to(f) > 0.35:
			spur.push_front(f)
			if spur.size() > 40:
				spur.pop_back()
		var m := 0
		for k in kinder:
			var n: Npc = k.n
			if k.st == "da":
				k.ruf -= dt
				var nah: bool = g.cat.global_position.distance_to(n.global_position) < (13.0 if g.active == g.cat else 5.0)
				if k.ruf <= 0.0 and g.active.global_position.distance_to(n.global_position) < 20.0:
					k.ruf = randf_range(4.0, 7.0)
					g.bubble(n, ["*schnief*", "*wimmer*", "Mama?", "*schluchz*"].pick_random(), 2.0, 1.6)
				if nah and not _mk.has("kind%d" % k.i):
					_marke("kind%d" % k.i, n.global_position, 2.2)
					g.audio.play("meow", -4.0, 1.1)
					ui.toast("Mrs. Norris hat jemanden gewittert.", 2.0)
			elif k.st == "mit":
				m += 1
				var z: Vector3 = spur[mini(spur.size() - 1, 2 + m * 3)]
				var d := z - n.global_position
				d.y = 0
				if d.length() > 0.25:
					n.global_position += d.limit_length(minf(5.2, d.length() * 3.0) * dt)
					n.face(atan2(d.x, d.z))
					n.speed = minf(4.0, d.length() * 3.0)
				if n.global_position.distance_to(Zeltplatz.SAMMEL) < 6.5 and n.global_position.z < -50.0:
					k.st = "sicher"
					st.da += 1
					g.audio.play("success", -6.0, 1.0 + st.da * 0.05)
					n.go([Zeltplatz.SAMMEL + Vector3(-2.0 + k.i * 1.0, 0, -1.2 - (k.i % 2) * 0.8)], 2.4)
		_marschieren(zug, ro, sg, dt)
		_sehen(zug, sg, dt, f, flueche, kinder)
		for a in allein:
			_marschieren(a.zug, null, a.sg, dt)
			_sehen(a.zug, a.sg, dt, f, flueche, kinder)
		_flueche(flueche, dt, f)
		_tafel("Kinder in Sicherheit: [b]%d/%d[/b]%s" % [st.da, kinder.size(), "\n[font_size=18]Bei dir: %d. Zur Lichtung im Wald![/font_size]" % m if m > 0 else "\n[font_size=18]Leise Stimmen zwischen den Zelten … die Katze hilft (Tausch)[/font_size]"])
	gerettet = st.da
	pk["Kinder"] = st.da * 4
	_marke_weg("sammel")
	for i in 2:
		_npc_weg("allein%d" % i)
	for k in kinder:
		_weg(k.it)
		_marke_weg("kind%d" % k.i)
	if not st.ab:
		g.control_lock = true
		await ui.say([["arthur", "Alle fünf. Merlin sei Dank. Bleiben Sie hier, Filch, die Auroren sind unterwegs."], ["filch", "Und mein Platzwart?"], ["arthur", "Wir kommen nicht an sie ran. Es sind zu viele Schilde."], ["filch", "Schilde. … Haben die auch Schilde nach UNTEN?"],
			["erzaehler", "Hinten rechts am Zaun, hinter den Örtlichkeiten, liegt die Sickergrube. Hunderttausend Besucher. Ein Tag. Darüber: vier Bretter und ein Riegel."]])
		g.control_lock = false
		await _falle(zug, ro, sg, flueche, st)
	else:
		pk["Grube"] = 0
	for u in flueche:
		if is_instance_valid(u.n):
			u.n.queue_free()
	g.skip_fn = Callable()
	_tafel("")
	await _das_mal(zug, ro)

func _reih(i: int) -> Vector3:
	return [Vector3(0, 0, 1.4), Vector3(-0.9, 0, 0.2), Vector3(0.9, 0, 0.2), Vector3(-0.5, 0, -1.2), Vector3(0.6, 0, -1.2)][i]

# Der Zug läuft als Block den Rundweg ab; jede Maske hält ihren Platz im Block
func _marschieren(zug: Array, ro: Npc, sg: Dictionary, dt: float, ziel = null) -> void:
	var weg: Array = sg.runde
	var z: Vector3 = ziel if ziel != null else weg[sg.k]
	var d: Vector3 = z - sg.pos
	d.y = 0
	var v: float = (3.1 if ziel != null else sg.v) if sg.zorn < 0.6 or ziel != null else 0.0
	if d.length() < 0.6 and ziel == null:
		sg.k = (sg.k + 1) % weg.size()
	elif d.length() > (sg.halt if ziel != null else 0.0):
		sg.pos += d.normalized() * minf(v * dt, d.length())
		sg.yaw = lerp_angle(sg.yaw, atan2(d.x, d.z), minf(1.0, dt * 2.5))
	else:
		v = 0.0
	for i in zug.size():
		var n: Npc = zug[i].n
		if zug[i].has("weg"):
			continue
		var p: Vector3 = sg.pos + Basis(Vector3.UP, sg.yaw) * _reih(i)
		var e := p - n.global_position
		e.y = 0
		n.global_position += e.limit_length(maxf(v * 1.6, 1.6) * dt)
		n.global_position.y = 0.0
		n.speed = minf(v, e.length() * 4.0 + v * 0.9)
		n.face(lerp_angle(n.yaw, sg.yaw, minf(1.0, dt * 6.0)))
	if ro != null and not ro.has_meta("frei"):
		ro.global_position = sg.pos + Vector3(0, 4.1 + 0.3 * sin(g.t * 1.1), 0)
		ro.model.rotation = Vector3(0.5 * sin(g.t * 0.7), g.t * 0.8, 1.2 + 0.4 * sin(g.t * 0.9))

func _sicht(p: Vector3, f: Vector3) -> bool:
	var sp: PhysicsDirectSpaceState3D = zp.root.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.5, f + Vector3.UP * (0.7 if g.filch.sneaking else 1.3), 1)
	q.exclude = [g.filch.get_rid(), g.cat.get_rid()]
	return sp.intersect_ray(q).is_empty()

func _sehen(zug: Array, sg: Dictionary, dt: float, f: Vector3, flueche: Array, kinder: Array) -> void:
	var d := Vector2(f.x - sg.pos.x, f.z - sg.pos.z)
	var weite := 13.0 if g.filch.lantern_mode != 0 else 18.0
	if g.filch.sneaking:
		weite *= 0.55
	var sieht := d.length() < weite and absf(wrapf(atan2(d.x, d.y) - sg.yaw, -PI, PI)) < 1.15 and _sicht(sg.pos, f)
	if g.dev_mode != "" and sieht and sg.zorn < 0.6 and sg.zorn + dt * 0.8 >= 0.6:
		print("DEV: entdeckt auf %.1f m von %s" % [d.length(), "Zug" if zug.size() > 1 else "Nachzügler"])
	sg.zorn = clampf(sg.zorn + dt * (0.8 * g.entdeckt_mul() if sieht else -0.35), 0.0, 1.5)
	if sg.zorn < 0.6:
		return
	for e in zug:
		var n: Npc = e.n
		n.face_point(f)
		e.cd -= dt
		if sieht and e.cd <= 0.0:
			e.cd = randf_range(2.6, 4.4)
			_fluch(n, f, flueche)
	if g.hp <= 24.0:                          # niemand stirbt hier: zurück in den Wald, die Kinder verstecken sich wieder
		g.control_lock = true
		await g.ui.fade(1.0, 0.4)
		for k in kinder:
			if k.st == "mit":
				k.st = "da"
				k.n.global_position = VERSTECKE[k.i]
				k.n.rig.crouch = 1.0
		g.hp = 100.0
		g.ui.set_hp(100.0)
		sg.zorn = 0.0
		_setz(Zeltplatz.SAMMEL + Vector3(0, 0, 2.0), 0.0)
		pk["Blessuren"] = int(pk.get("Blessuren", 0)) - 2
		await g.ui.fade(0.0, 0.4)
		g.control_lock = false
		g.ui.toast("Arthur Weasley hat dich aus dem Feuer gezogen. Die Kinder sind zurück in ihre Verstecke gelaufen.", 4.0)

func _fluch(n: Npc, f: Vector3, flueche: Array) -> void:
	var k := Node3D.new()
	_ding(k)
	k.global_position = n.global_position + Vector3(0, 1.4, 0)
	var ku := SphereMesh.new()
	ku.radius = 0.07
	ku.height = 0.14
	var mi := MeshInstance3D.new()
	mi.mesh = ku
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.albedo_color = Color(4.0, 0.7, 0.8)
	mi.material_override = mt
	k.add_child(mi)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.2, 0.25)
	l.light_energy = 3.0
	l.omni_range = 4.0
	k.add_child(l)
	g.audio.play("whoosh", -3.0, 1.5)
	var ab := f + Vector3(randf_range(-0.5, 0.5), 1.1, randf_range(-0.5, 0.5))
	flueche.append({ "n": k, "v": (ab - k.global_position).normalized() * 11.0, "t": 0.0 })
	if randf() < 0.4:
		g.bubble(n, ["Ein SQUIB! Mit einer KATZE!", "Tanz, Hausmeister!", "Wer hat DEN denn eingeladen?", "Hahaha!"].pick_random(), 1.6, 2.2)

func _flueche(flueche: Array, dt: float, f: Vector3) -> void:
	for i in range(flueche.size() - 1, -1, -1):
		var u: Dictionary = flueche[i]
		u.t += dt
		u.n.global_position += u.v * dt
		if u.n.global_position.distance_to(f + Vector3(0, 1.1, 0)) < 0.55:
			u.t = 9.0
			g.hurt(minf(13.0, maxf(0.0, g.hp - 12.0)), "Ein Fluch! Na WARTE!")
			g.cam_shake = 0.5
		if u.t > 1.8:
			u.n.queue_free()
			flueche.remove_at(i)

var bretter: Array = []
func _grube_bauen() -> void:
	bretter.clear()
	var dunkel := StandardMaterial3D.new()
	dunkel.albedo_color = Color(0.075, 0.06, 0.028)
	dunkel.roughness = 0.12
	dunkel.metallic_specular = 0.6
	var br := MeshInstance3D.new()
	br.mesh = HdMat.box(Vector3(4.6, 0.04, 4.6), 0.0)
	br.material_override = dunkel
	_ding(br)
	br.position = GRUBE + Vector3(0, 0.012, 0)
	var rand := HdProps.material("Holz_Dunkel")
	for s in [-1.0, 1.0]:
		for q in [[Vector3(s * 2.4, 0.06, 0), Vector3(0.22, 0.2, 5.0)], [Vector3(0, 0.06, s * 2.4), Vector3(5.0, 0.2, 0.22)]]:
			var b := MeshInstance3D.new()
			b.mesh = HdMat.box(q[1])
			b.material_override = rand
			_ding(b)
			b.position = GRUBE + q[0]
	for i in 9:
		var b := MeshInstance3D.new()
		b.mesh = HdMat.box(Vector3(0.48, 0.05, 4.7))
		b.material_override = HdProps.material("Holz_Hell")
		_ding(b)
		b.position = GRUBE + Vector3(-2.04 + i * 0.51, 0.13 + 0.006 * (i % 2), 0)
		b.rotation.y = 0.012 * sin(i * 3.0)
		bretter.append(b)
	var ri := MeshInstance3D.new()
	ri.mesh = HdMat.box(Vector3(0.10, 0.95, 0.10))
	ri.material_override = HdProps.material("Eisen")
	_ding(ri)
	ri.position = RIEGEL + Vector3(-0.7, 0.45, 0)
	ri.rotation.z = 0.35
	bretter.append(ri)
	var sch := zp.label("SICKERGRUBE\nNicht betreten!\nGilt auch für Zauberer.", RIEGEL + Vector3(1.2, 1.5, 0.0), 40, Color(0.9, 0.85, 0.7), -PI / 2, 8)
	dinge.append(sch)

# Die Sickergrube: Zug anlocken, über die Bretter laufen, Riegel ziehen
func _falle(zug: Array, ro: Npc, sg: Dictionary, flueche: Array, st: Dictionary) -> void:
	var ui: GameUI = g.ui
	g.hp = 100.0
	ui.set_hp(100.0)
	sg.zorn = 0.0
	var ph := { "p": "rufen", "zu": false }
	ui.tip("Mach den Zug [b]wütend[/b] (nah ran und rufen), lock ihn über die [b]Sickergrube[/b] hinter den Klos und zieh den [b]Riegel[/b].", 9.0)
	_marke("riegel", RIEGEL, 3.0)
	var ruf := _it({ "pos": func(): return sg.pos, "r": 15.0, "label": "„HE! IHR DA! KEINE ZAUBEREI AUF DEM PLATZ!“", "immer": true, "cond": func(): return ph.p == "rufen", "on_done": func():
		ph.p = "jagd"
		g.audio.play("alert")
		g.bubble(g.filch, "HE! IHR DA! KEINE ZAUBEREI AUF DEM PLATZ!", 2.6)
		g.bubble(zug[0].n, "Der HAUSMEISTER?! Holt ihn euch!", 2.6, 2.2) })
	var rie := _it({ "pos": RIEGEL + Vector3(-0.3, 0, 0), "r": 1.9, "label": "RIEGEL ZIEHEN!", "immer": true, "cond": func(): return ph.p == "jagd" and _auf_grube(zug) >= 3, "on_done": func(): ph.zu = true })
	while not ph.zu and not st.ab:
		var dt := await _bild()
		if dt <= 0.0:
			continue
		var f: Vector3 = g.filch.global_position
		if ph.p == "jagd":
			var d := Vector2(f.x - sg.pos.x, f.z - sg.pos.z).length()
			_marschieren(zug, ro, sg, dt, _jagdziel(sg, f, dt))
			for e in zug:
				e.cd -= dt
				if e.cd <= 0.0 and d < 12.0:
					e.cd = randf_range(3.6, 6.0)
					_fluch(e.n, f, flueche)
			if d > 30.0:
				ph.p = "rufen"
				sg.zorn = 0.0
				ui.toast("Sie haben die Lust verloren. Ruf sie noch mal.", 2.6)
			if g.hp <= 24.0:
				g.hp = 60.0
				ui.set_hp(60.0)
				pk["Blessuren"] = int(pk.get("Blessuren", 0)) - 2
				ui.toast("Autsch. AUTSCH. Weiter!", 2.0)
		else:
			_marschieren(zug, ro, sg, dt)
		_flueche(flueche, dt, f)
		_tafel("[b]Der Zug folgt dir![/b]\n[font_size=18]Über die Bretter, dahinter am Riegel warten (%d/3 auf der Grube)[/font_size]" % _auf_grube(zug) if ph.p == "jagd" else "Mach sie [b]wütend[/b]\n[font_size=18]Geh nah an den Zug und ruf sie zur Ordnung[/font_size]")
	_weg(ruf)
	_weg(rie)
	_marke_weg("riegel")
	pk["Grube"] = 0 if st.ab else 16
	if st.ab:
		return
	# Klappe auf
	g.control_lock = true
	g.audio.play("clank", 2.0, 0.6)
	g.cine_begin()
	g.cine_shot(GRUBE + Vector3(3.9, 2.3, -4.4), GRUBE + Vector3(-0.4, 0.8, 0.3), 56.0)
	ro.set_meta("frei", true)
	for i in bretter.size():
		var b: Node3D = bretter[i]
		var tw := b.create_tween()
		tw.set_parallel(true)
		tw.tween_property(b, "position:y", -0.9, 0.45).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(b, "rotation:z", 0.9 if i % 2 else -0.9, 0.45)
	for i in zug.size():
		var n: Npc = zug[i].n
		zug[i]["weg"] = true
		n.manual = true
		n.ground = Callable()
		n.path = []
		var p: Vector3 = GRUBE + [Vector3(0.9, 0, 0.6), Vector3(-0.2, 0, 1.3), Vector3(0.2, 0, -1.1), Vector3(-1.3, 0, 0.5), Vector3(-1.2, 0, -0.9)][i]
		n.global_position = Vector3(p.x, n.global_position.y, p.z)
		var tw := n.create_tween()
		tw.tween_interval(0.12 + i * 0.09)
		tw.tween_property(n, "global_position:y", -1.22, 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tw.tween_callback(func(): g.audio.play("splat", 2.0, 0.55 + i * 0.07))
	await g.cine_wait(1.5)
	await ui.say([["maske", "Was ist— IST DAS—"], ["maske", "MEINE MASKE IST OFFEN!"], ["filch", "Örtlichkeiten. BITTE."], ["filch", "Und wer da rauswill: zwanzig Minuten warten. Wie ALLE."]])
	g.erfolge.gib("sickergrube")

func _auf_grube(zug: Array) -> int:
	return zug.filter(func(e): return absf(e.n.global_position.x - GRUBE.x) < 2.3 and absf(e.n.global_position.z - GRUBE.z) < 2.3).size()

# Der Block jagt Filch: kürzester Weg um die Zelte; auf den Brettern bleibt er stehen und pöbelt, solange Filch dahinter steht
func _jagdziel(sg: Dictionary, f: Vector3, dt: float) -> Vector3:
	var p: Vector3 = sg.pos
	if f.x > GRUBE.x + 1.5 and absf(f.z - GRUBE.z) < 4.0 and p.distance_to(GRUBE) < 4.5:
		sg.halt = 0.25
		return GRUBE
	sg.halt = 2.0
	sg.neu -= dt
	if sg.neu <= 0.0:
		sg.neu = 0.7
		var sp: PhysicsDirectSpaceState3D = zp.root.get_world_3d().direct_space_state
		sg.weg = [f] if Wege.gerade(sp, p, f, 0.6) else Wege.weg(sp, p, f, 0.5)
		if sg.weg.is_empty():
			sg.weg = [f]
	while sg.weg.size() > 1 and p.distance_to(sg.weg[0]) < 0.9:
		sg.weg.pop_front()
	if sg.weg.size() > 1:
		sg.halt = 0.1
		return sg.weg[0]
	return f

# ---------------------------------------------------------------- 7: Das Mal
func _das_mal(zug: Array, ro: Npc) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.5)
	for k in npcs.keys():
		if k.begins_with("klein"):
			_npc_weg(k)
	for i in zug.size():
		_npc_weg("maske%d" % i)
	ro.model.rotation = Vector3.ZERO
	ro.manual = false
	ro.global_position = Vector3(2.2, 0, 1.6)
	ro.ground = zp.ground_at
	ro.face(PI)
	var ar := _npc("arthur", "z_arthur", Vector3(1.2, 0, 2.6), PI, "Arthur Weasley")
	ar.look_target = null
	_setz(Vector3(-0.8, 0, 2.2), PI)
	mal = MeshInstance3D.new()
	var sq := QuadMesh.new()
	sq.size = Vector2(46, 46)
	mal.mesh = sq
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/mal.gdshader")
	sm.set_shader_parameter("bild", load("res://textures/mal.png"))
	sm.set_shader_parameter("staerke", 0.0)
	mal.material_override = sm
	mal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ding(mal)
	mal.position = Vector3(8, 44, -90)
	var gl := OmniLight3D.new()
	gl.light_color = Color(0.3, 1.0, 0.4)
	gl.light_energy = 0.0
	gl.omni_range = 80.0
	gl.omni_attenuation = 0.5
	_ding(gl)
	gl.position = Vector3(4, 22, -30)
	g.cine_begin()
	g.cine_shot(Vector3(-2.6, 1.55, 6.8), Vector3(2.4, 9.4, -30.0), 66.0)
	await ui.fade(0.0, 0.7)
	mal.create_tween().tween_method(func(k: float): sm.set_shader_parameter("staerke", k), 0.0, 1.0, 2.4)
	gl.create_tween().tween_property(gl, "light_energy", 1.7, 2.4)
	g.audio.play("donner1", -4.0, 0.7)
	await g.cine_wait(2.8)
	await ui.say([
		["erzaehler", "Über dem Wald steigt etwas auf. Es ist grün, und es hat ein Gesicht."], ["arthur", "Das … das hat seit dreizehn Jahren niemand mehr gesehen."],
		["filch", "WER hat das an den HIMMEL geschmiert?!"], ["filch", "Und wie krieg ich das wieder AB?"], ["arthur", "Gar nicht, Mr. Filch."], ["erzaehler", "Aus der Grube hinter den Klos macht es fünfmal „Plopp“. Dann ist sie leer. Bis auf das, was drin war."],
		["filch", "… Dann wart ich eben, bis es weg ist."], ["erzaehler", "Er wartet. Bis zum Morgen. Mit dem Besen in der Hand."]] if gerettet > 0 else [["filch", "WER hat das an den HIMMEL geschmiert?!"], ["arthur", "Kommen Sie, Filch. Heute Nacht wischt das keiner mehr weg."]])
	await ui.fade(1.0, 0.8)
	g.cine_end()
	_leeren_nacht()

func _leeren_nacht() -> void:
	for d in dinge:
		if is_instance_valid(d):
			d.queue_free()
	dinge.clear()
	mal = null
	g.dark_level = false

# ---------------------------------------------------------------- 8: Der Morgen danach
func punkte() -> int:
	var p := 0
	for k in pk:
		p += int(pk[k])
	return clampi(p, 0, 100)

func _morgen() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	ui.set_objective("")
	ui.show_hud(false)
	for k in npcs.keys():
		_npc_weg(k)
	g.audio.set_track("titel")
	g._set_sky("moor")
	zp.nacht(0.3)
	pk["Rest"] = (4 if wette == 2 else 2 if wette == 0 else 0) + (4 if gold >= 60 else 2 if gold > 20 else 0) + (3 if brief >= 0 else 0)
	var ro := _npc("roberts", "z_roberts", Vector3(1.6, 0, 33.6), -2.2, "Mr. Roberts")
	var ar := _npc("arthur", "z_arthur", Vector3(1.0, 0, 35.6), PI + 0.6, "Arthur Weasley")
	_setz(Vector3(-0.4, 0, 34.2), PI / 2 + 0.2, Vector3(-0.8, 0, 0.5))
	g.cat_pinned = true
	ro.face_point(g.filch.global_position)
	ar.face_point(g.filch.global_position)
	g.cine_begin()
	g.cine_shot(Vector3(-2.3, 1.75, 37.3), Vector3(0.7, 1.25, 33.9), 48.0)
	await ui.fade(0.0, 0.9)
	await ui.say([
		["erzaehler", "Sieben Uhr früh. Von hunderttausend Zauberern sind noch neun da. Und ihr Müll."],
		["roberts", "Ah. Der neue Mann. Frohe Weihnachten."], ["filch", "… Frohe Weihnachten, Mr. Roberts."], ["roberts", "Ich hab geträumt, ich kann fliegen."], ["filch", "War's schön?"], ["roberts", "Nein."],
		["arthur", "Das wird wieder. Ein bisschen verwirrt, das ist normal bei so einem großen Vergissmich. … Mr. Filch. Fünf Kinder. Das vergisst Ihnen keiner." if gerettet == 5 else "Das wird wieder. … Sie haben getan, was Sie konnten, Mr. Filch."],
		["filch", "Doch. Das vergessen ALLE. Das ist bei mir so."]] if nur == "" else [["roberts", "Ah. Der neue Mann. Frohe Weihnachten."]])
	g.cine_shot(Vector3(-1.9, 1.5, 32.9), Vector3(-0.3, 1.25, 34.3), 42.0)
	if gold > 0:
		await ui.say([["filch", "Egal. Ich bin reich. %d Galleonen. Da, in der … in der Tasche …" % gold], ["erzaehler", "Koboldgold. Nach ein paar Stunden ist es weg. In der Tasche ist nur noch ein bisschen Glitzer und ein Knopf."], ["filch", "…"], ["filch", "Die KÜNDIGUNG! Die Eule! Mrs. Norris, wo ist der BRIEF?!"]])
	else:
		await ui.say([["filch", "Kein Gold. Kein Danke. Und der Brief … Mrs. Norris, wo ist der BRIEF?!"]])
	g.place_actor(g.cat, Vector3(-1.15, 0.05, 35.3), -0.9)
	var bf := HdProps.make("Brief", Vector3(-1.42, 0.02, 35.48), 0.5)
	_ding(bf)
	g.cine_shot(Vector3(-2.35, 0.62, 36.3), Vector3(-1.12, 0.24, 35.25), 40.0)
	g.audio.play("meow", -4.0, 0.9)
	await ui.say([["erzaehler", "Mrs. Norris hebt eine Pfote. Darunter liegt der Umschlag, sehr platt und sehr feucht. Sie hat die ganze Nacht darauf gesessen."], ["norris", "Mrr."], ["filch", "… Kluges Mädchen."], ["filch", "Komm. Wir gehen nach Hause. Da ist BESTIMMT keiner auf dem Klo gewesen."]])
	g.cine_end()
	g.cat_pinned = false
	g.control_lock = true
	var p := punkte()
	g.erfolge.gib("platzwart", true)
	var pd: Dictionary = g._progress()
	var best := maxi(p, int(pd.get("platzwart", 0)))
	pd["platzwart"] = best
	g._store_progress(pd)
	Tagesheft.melden(g, "platzwart", p)
	if g.dev_mode != "":
		print("DEV: Platzwart %d Punkte %s, Gold %d, %d s" % [p, pk, gold, int(uhr)])
	var info := ""
	for k in pk:
		info += "%s: [b]%d[/b]   " % [k, pk[k]]
	info += "\n\nZeugnis des Ministeriums: [i]„%s“[/i]\nBester Platzwart bisher: %d von 100" % [["Es gab einen Platzwart.", "Er war anwesend. Teilweise unfreundlich.", "Zuverlässig. Laut. Zuverlässig laut.", "Wir möchten ihn nie wieder missen. Oder sehen. gez. B. Crouch"][clampi(p / 27, 0, 3)], best]
	var c: int = await g.choose("Platzwart: %d von 100" % p, ["Noch ein Endspiel", "Hauptmenü"], info, false)
	g.control_lock = true
	if c == 1:
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
	pk["_"] = 0
	await ui.fade(1.0, 0.3)
