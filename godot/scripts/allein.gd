# „Filch allein zu Haus“ (Bonusgeschichte, Heiligabend 1993): Alle feiern in den Drei Besen und haben Filch vergessen. Mundungus und Willy
# wollen das Festsilber. Filch zeichnet einen Schlachtplan (neun Stellen, zwölf Fallen), zieht an den Leinen und verteidigt das Silber.
#   Reihenfolge zählt: Sirup zieht die Schuhe aus, danach tun Kugeln und Mausefallen dreimal so weh; Federn kleben nur auf Sirup.
class_name AlleinZuHaus
extends Silvester

const START := Vector3(-1.5, 0, 17.6)
const SILBER := Vector3(0, 0, -57.4)
# [Schlüssel, Name, Anzahl, braucht Leine, Schmerz, Beschreibung]
const FALLEN := [
	["seife", "Schmierseife", 2, false, 8, "Rutscht. Beide fallen, wenn sie dicht hintereinander gehen."],
	["sirup", "Sirup", 1, false, 4, "Hält die Schuhe fest. Danach laufen sie auf Socken."],
	["federn", "Federkissen", 1, false, 3, "Allein nur zum Niesen. Auf frischem Sirup: ein Huhn."],
	["kugeln", "Christbaumkugeln", 1, false, 5, "Mit Schuhen knirscht es. Ohne Schuhe schreit es."],
	["maus", "Mausefallen", 2, false, 5, "Schnapp. Ohne Schuhe: SCHNAPP."],
	["stink", "Stinkbombe", 1, false, 7, "Nimmt den Atem. Und die Freude."],
	["heuler", "Heuler", 1, false, 6, "Erschreckt sie so, dass sie blind in die nächste Falle rennen."],
	["eimer", "Eimer am Seil", 2, true, 11, "Leine ziehen, wenn sie darunter sind. Auf den Kopf."],
	["ruestung", "Rüstung", 1, true, 15, "Leine ziehen. Vier Zentner Blech."],
]
const REAKTION := {
	"seife": [["dung", "Is’ das … WOAAAH!"], ["willy", "Mein STEISS! Der war MASSGESCHNEIDERT!"], ["dung", "Riecht nach Zitrone."]],
	"sirup": [["willy", "Meine Schuhe. Sie … bleiben hier."], ["dung", "Meine auch. War’n eh nich’ meine."]],
	"federn": [["dung", "Ha… ha… HATSCHI!"], ["willy", "Hör auf zu gackern, Dung."]],
	"huhn": [["willy", "Dung. Du bist ein HUHN."], ["dung", "Du aber auch, Willy. Ein GROSSES."]],
	"kugeln": [["willy", "Christbaumkugeln. Wie kindisch."], ["dung", "Schade um die schönen Kugeln. Fünf Knuts das Stück."]],
	"kugeln_barfuss": [["dung", "AU! AU! AUA! FROHE – AU! – WEIHNACHTEN!"], ["willy", "Sie sind ÜBERALL! ZWISCHEN DEN ZEHEN!"]],
	"maus": [["dung", "Was hat da geschn… AUTSCH!"], ["willy", "Das Schloss BEISST!"]],
	"maus_barfuss": [["willy", "MEIN ZEH! MEIN LIEBLINGSZEH!"], ["dung", "An mir hängen DREI! Ich klapper!"]],
	"stink": [["dung", "Willy. Warst du das?"], ["willy", "Ich bin ein GENTLEMAN! … Bäääh."]],
	"heuler": [["willy", "WER HAT DAS GESAGT?!"], ["dung", "MAMA?!"]],
	"eimer": [["dung", "Es is’ so dunkel geword’n."], ["willy", "Du hast einen EIMER auf dem Kopf."]],
	"ruestung": [["willy", "Der Ritter … hat mich GESCHUBST."], ["dung", "Is’ das Silber? … Nee. Blech. Schade."]],
	"nochmal": [["willy", "HA! Nicht noch mal! Wir LERNEN!"], ["dung", "Bisschen."]],
}
const PLAUDERN := [
	[["dung", "Bist du sicher, dass keiner da is’?"], ["willy", "Alle in den Drei Besen. Ich hab GEZÄHLT."]],
	[["dung", "Und der Hausmeister?"], ["willy", "Welcher Hausmeister?"]],
	[["willy", "Hier ist frisch gewischt."], ["dung", "An HEILIGABEND? Wer macht denn SOWAS?"]],
	[["dung", "Du, Willy? Verfluchst du immer noch Klos?"], ["willy", "Es sind KUNSTWERKE, Dung."]],
	[["willy", "Fass nichts an."], ["dung", "Ich hab schon alles angefasst."]],
	[["dung", "Mir is’ kalt."], ["willy", "Dir ist immer kalt. Du trägst ja auch fremde Mäntel."]],
]

var weg: PackedVector3Array = []
var laenge: PackedFloat32Array = []
var stellen: Array = []            # { u, p, dir, falle, n, it, leine, weg }
var plan := {}                     # Stelle -> Falle
var d2: Array = []                 # zwei Diebe: { n, wer, u, yaw, kipp, tief, hoch, barfuss, tempo, sicht_cd }
var vorn := 0
var nerven := 100.0
var fallenweh := 0.0               # nur durch Fallen (der Mopp zählt nicht für die Wertung)
var kombi := 0
var zuege := 0                      # Treffer mit der Leine
var gesehen := 0
var wachsam := false
var blind := false                 # vom Heuler: rennen blind weiter
var letzte := ""
var silber: Array = []
var geklaut := 0
var gezogen := -1
var an := false                    # Diebe unterwegs
var auto := false                  # Test
var laterne: OmniLight3D

func run(_start := 0) -> void:
	castle = g.castle
	castle.winter()
	annex = Annex.new()
	g.lnode(annex)
	annex.build(g)
	annex.castle_door_meshes()
	var snow := Chapter3.SnowFall.new()
	snow.g = g
	snow.an = annex
	g.lnode(snow)
	g.ui.set_bonus("urlaub")
	await g.make_portraits([["dung", "res://models/a_dung.glb", 0.08, 0.24], ["willy", "res://models/a_willy.glb", 0.08, 0.24]])
	_wege()
	while true:
		await _heiligabend()

func _wege() -> void:
	var pfad: Array = castle.find_path(START, Vector3(0, 0, -21.0), 0.45)
	if pfad.size() < 2:
		pfad = [START, Vector3(0, 0, -21.0)]
	var pt: Array = [START]
	for p in pfad:
		if (pt[-1] as Vector3).distance_to(Vector3(p.x, 0, p.z)) > 0.4:
			pt.append(Vector3(p.x, 0, p.z))
	pt.append(Vector3(0, 0, SILBER.z + 1.6))
	weg = PackedVector3Array(pt)
	laenge = PackedFloat32Array([0.0])
	for i in range(1, weg.size()):
		laenge.append(laenge[i - 1] + weg[i].distance_to(weg[i - 1]))
	stellen.clear()
	var ges := laenge[-1]
	for i in 9:
		var u := lerpf(7.0, ges - 6.0, i / 8.0)
		stellen.append({ "u": u, "p": _ort(u), "dir": _richt(u), "falle": "", "n": null, "it": null, "leine": Vector3.ZERO, "weg": false })

func _ort(u: float) -> Vector3:
	u = clampf(u, 0.0, laenge[-1])
	for i in range(1, weg.size()):
		if u <= laenge[i]:
			var p := weg[i - 1].lerp(weg[i], (u - laenge[i - 1]) / maxf(0.001, laenge[i] - laenge[i - 1]))
			p.y = castle.ground_at(p.x, p.z, 0.4)
			return p
	return weg[-1]

func _richt(u: float) -> Vector3:
	var v := _ort(u + 0.5) - _ort(u - 0.5)
	v.y = 0
	return v.normalized() if v.length() > 0.01 else Vector3(0, 0, -1)

func _info(k: String) -> Array:
	for f in FALLEN:
		if f[0] == k:
			return f
	return []

# ---------------------------------------------------------------- Ablauf
func _heiligabend() -> void:
	pk = {}; uhr = 0.0; nerven = 100.0; fallenweh = 0.0; kombi = 0; zuege = 0; gesehen = 0; wachsam = false; blind = false; letzte = ""; geklaut = 0; vorn = 0; an = false
	g.control_lock = true
	await _vergessen()
	await _schlachtplan()
	await _aufbauen()
	await _einbruch()
	await _heimkehr()
	await _ende()

func _vergessen() -> void:
	var ui: GameUI = g.ui
	await ui.fade(1.0, 0.3)
	ui.show_hud(false)
	g._set_sky("night")
	g.dark_level = true
	g.cat_pinned = true
	g.no_switch = true
	g.filch.set_lantern_mode(2)
	g.place_actor(g.filch, Vector3(0, 0.05, -50.0), 0.0)
	g.place_actor(g.cat, Vector3(1.0, 0.05, -49.4), 0.0)
	_silber()
	await ui.show_card("Bonusgeschichte", "Filch allein zu Haus", "24. Dezember 1993. Das ganze Schloss feiert in den Drei Besen. Fast das ganze.", 4.2 if not schnell else 0.1)
	ui.fade(0.0, 0.8)
	g.cine_begin()
	g.cine_shot(Vector3(0.7, 1.55, -46.6), Vector3(0, 1.45, -50.0), 44.0)
	await _sag([["filch", "Hallo?"], ["filch", "HALLO?!"], ["erzaehler", "Niemand antwortet. Nur ein Schüler-Echo, und das hat Ferien."], ["filch", "Sie sind alle weg. Sie haben mich VERGESSEN."],
		["filch", "…"], ["filch", "ICH HAB DAS SCHLOSS VERSCHWINDEN LASSEN! Also die LEUTE! Es ist ein WUNDER!"], ["norris", "Miau."]])
	# Drüben an der Mauer
	d2.clear()
	for e in [["dung", "a_dung", "Mundungus Fletcher"], ["willy", "a_willy", "Willy Widdershins"]]:
		var n := _wer(e[0], e[1], START, PI, e[2])
		n.set_solid(false)
		n.geist = true
		n.set_process(false)
		d2.append({ "n": n, "wer": e[0], "u": 0.0, "yaw": PI, "kipp": 0.0, "tief": 0.0, "hoch": 0.0, "barfuss": false, "tempo": 0.0, "cd": 0.0, "eimer": null, "huhn": null, "seit": 0.0 })
	var la := HdProps.make("Sturmlaterne", Vector3.ZERO)
	d2[1].n.in_hand(la)
	laterne = OmniLight3D.new()
	laterne.light_color = Color(1.0, 0.72, 0.4)
	laterne.light_energy = 2.4
	laterne.omni_range = 7.0
	d2[1].n.add_child(laterne)
	laterne.position = Vector3(-0.35, 1.55, 0.9)
	for i in 2:
		var p := START + Vector3(-1.0 + i * 1.9, 0, 0.4)
		d2[i].n.global_position = p
		d2[i].yaw = PI
		_stelle_hin(d2[i], p, 0.0, 0.0)
	_leben(true)
	g.cine_shot(Vector3(1.6, 1.5, 12.6), Vector3(-0.8, 1.35, 18.0), 46.0)
	await _sag([["willy", "Hogwarts. Leer. An Heiligabend. Und das FESTSILBER steht auf dem Tisch."], ["dung", "Und wenn doch einer da is’?"], ["willy", "Dung. Wer verbringt denn Weihnachten freiwillig HIER?"],
		["dung", "Wir sind die KLOBANDITEN!"], ["willy", "Nenn uns NICHT so. Um neun gehen wir rein."]])
	g.cine_shot(Vector3(0.55, 1.6, -47.9), Vector3(0, 1.62, -50.0), 32.0)
	await _sag([["filch", "Ich hab alles gehört. Durch das offene Fenster. Ich HASSE offene Fenster."], ["filch", "Um neun also. Das hier ist MEIN Schloss. Ich muss es verteidigen."], ["filch", "Ich brauche: Seife. Sirup. Mausefallen. Und eine FEDER und ein PERGAMENT."]])
	g.cine_end()

func _sag(zeilen: Array) -> void:
	await g.ui.say(zeilen if not schnell else [zeilen[0]])

func _silber() -> void:
	silber.clear()
	_ding(HdProps.make("Lesetisch", Vector3.ZERO, 0.0), SILBER)
	var h: float = HdProps.size("Lesetisch").y
	var i := 0
	for nm in ["Armleuchter", "Kanne_Gold", "Flummi_Pokal", "Karaffe", "Armleuchter"]:
		var n := _ding(HdProps.make(nm, Vector3.ZERO, i * 0.7), SILBER + Vector3(-0.72 + i * 0.36, h, 0.05 * (1 if i % 2 else -1)))
		silber.append(n)
		i += 1

# ---------------------------------------------------------------- Der Schlachtplan
func _schlachtplan() -> void:
	var ui: GameUI = g.ui
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var pa := PanelContainer.new()
	pa.add_theme_stylebox_override("panel", ui.parchment(1.0))
	ui.place(pa, Control.PRESET_CENTER, -755, -362, 755, 362)
	ui.full.add_child(pa)
	pa.set_meta("pflicht", true)
	ui.choice_panel = pa
	var alles := VBoxContainer.new()
	alles.add_theme_constant_override("separation", 8)
	pa.add_child(alles)
	var ti: Label = ui.lbl(44, Color(0.55, 0.10, 0.06), load("res://fonts/CaveatBrush-Regular.ttf") if ResourceLoader.exists("res://fonts/CaveatBrush-Regular.ttf") else ui.font_b)
	ti.text = "SCHLACHTPLAN"
	ti.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	alles.add_child(ti)
	var un: Label = ui.lbl(19, Color(0.3, 0.22, 0.14), ui.font_i)
	un.text = "Links eine Falle wählen, rechts eine Stelle auf ihrem Weg. Noch mal klicken nimmt sie wieder weg. Die Reihenfolge zählt!"
	un.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	alles.add_child(un)
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 20)
	alles.add_child(reihe)
	var li := VBoxContainer.new()
	li.add_theme_constant_override("separation", 5)
	reihe.add_child(li)
	var st := { "wahl": 0, "fertig": false }
	var karten: Array = []
	var felder: Array = []
	var gruppe := ButtonGroup.new()
	for i in FALLEN.size():
		var b: Button = ui.button("", "")
		b.custom_minimum_size = Vector2(500, 61)
		b.toggle_mode = true
		b.button_group = gruppe
		b.button_pressed = i == 0
		var gew: StyleBoxFlat = ui.parchment(1.0)
		gew.bg_color = Color(1.0, 0.88, 0.55)
		gew.border_color = Color(0.6, 0.2, 0.08)
		gew.set_border_width_all(3)
		b.add_theme_stylebox_override("pressed", gew)
		var r: RichTextLabel = ui.rich(17, Color(0.2, 0.14, 0.08))
		r.set_anchors_preset(Control.PRESET_FULL_RECT)
		r.offset_left = 14; r.offset_right = -10; r.offset_top = 6
		b.add_child(r)
		karten.append([b, r])
		b.pressed.connect(func(): st.wahl = i)
		li.add_child(b)
	var re := VBoxContainer.new()
	re.add_theme_constant_override("separation", 10)
	reihe.add_child(re)
	var karte := Control.new()
	karte.custom_minimum_size = Vector2(930, 500)
	karte.clip_contents = true
	re.add_child(karte)
	var auf := func(p: Vector3) -> Vector2: return Vector2(34 + (20.5 - p.z) * 10.6, 245 + p.x * 10.6)
	karte.draw.connect(func(): _karte(karte, auf))
	for i in stellen.size():
		var b: Button = ui.button("", "")
		b.custom_minimum_size = Vector2(98, 46)
		b.size = Vector2(98, 46)
		var m: Vector2 = auf.call(stellen[i].p)
		b.position = m + Vector2(-49, -74 if i % 2 == 0 else 28)
		b.add_theme_font_size_override("font_size", 15)
		felder.append(b)
		karte.add_child(b)
	var fuss := HBoxContainer.new()
	fuss.add_theme_constant_override("separation", 14)
	re.add_child(fuss)
	var tipp: RichTextLabel = ui.rich(18, Color(0.35, 0.16, 0.08))
	tipp.custom_minimum_size = Vector2(590, 74)
	fuss.add_child(tipp)
	var los: Button = ui.button("Um neun kann es losgehen", "")
	los.custom_minimum_size = Vector2(310, 62)
	los.add_theme_font_size_override("font_size", 21)
	fuss.add_child(los)
	pa.set_meta("los", los)
	var neu := func() -> void:
		var n := {}
		for x in plan.values():
			n[x] = int(n.get(x, 0)) + 1
		for i in FALLEN.size():
			var f: Array = FALLEN[i]
			var rest: int = f[2] - int(n.get(f[0], 0))
			karten[i][1].text = "[b]%s[/b]  ×%d%s\n[i]%s[/i]" % [f[1], rest, "   (Leine)" if f[3] else "", f[5]]
			karten[i][0].modulate.a = 1.0 if rest > 0 else 0.5
		for i in felder.size():
			felder[i].text = (_info(plan[i])[1] as String).split(" ")[0] if plan.has(i) else "%d" % (i + 1)
			felder[i].modulate = Color(1, 1, 1) if plan.has(i) else Color(1, 1, 1, 0.8)
		var ti_ := "Noch %d von 9 Stellen frei." % (9 - plan.size())
		for i in range(1, 9):
			if plan.get(i, "") != "" and plan.get(i, "") == plan.get(i - 1, "?"):
				ti_ = "Zweimal dasselbe hintereinander? So dumm sind sie nicht. Knapp."
			if plan.get(i, "") == "federn" and plan.get(i - 1, "") == "sirup":
				ti_ = "Sirup und DANN Federn. Mrs. Norris leckt sich das Maul."
		tipp.text = ti_
	neu.call()
	for i in felder.size():
		felder[i].pressed.connect(func():
			var w: Array = FALLEN[st.wahl]
			var da: String = plan.get(i, "")
			if da != "":
				plan.erase(i)
				g.audio.play("paper", -8.0, 0.9)
			if da != w[0]:
				var n := 0
				for x in plan.values():
					n += 1 if x == w[0] else 0
				if n < w[2]:
					plan[i] = w[0]
					g.audio.play("ink", -6.0, 1.1)
				else:
					g.audio.play("fail", -14.0)
			neu.call())
	los.pressed.connect(func():
		if plan.size() >= 5:
			st.fertig = true
		else:
			tipp.text = "[b]Mindestens fünf Fallen![/b] Sonst kommen sie einfach so rein."
			g.audio.play("fail", -10.0))
	(felder[0] as Button).grab_focus()
	if auto:
		_testplan()
		neu.call()
		await g.wait(0.4)
		if schnell:
			st.fertig = true
	while not st.fertig:
		await g.get_tree().process_frame
	ui.choice_panel = null
	pa.queue_free()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if g.dev_mode == "" else Input.MOUSE_MODE_VISIBLE

var testplan: Array = ["seife", "eimer", "sirup", "federn", "heuler", "kugeln", "ruestung", "maus", "eimer"]
func _testplan() -> void:
	plan.clear()
	for i in testplan.size():
		if testplan[i] != "":
			plan[i] = testplan[i]

# Mit Wachsmalkreide auf die Rückseite eines Beschwerdebriefs
func _karte(c: Control, auf: Callable) -> void:
	c.draw_rect(Rect2(0, 0, 930, 500), Color(0.93, 0.86, 0.68))
	for i in 15:
		c.draw_line(Vector2(0, 22 + i * 33), Vector2(930, 20 + i * 33), Color(0.55, 0.62, 0.75, 0.22), 1.0)
	var braun := Color(0.32, 0.20, 0.10)
	var strich := func(a: Vector3, b: Vector3, f: Color, w: float) -> void:
		var p: Vector2 = auf.call(a)
		var q: Vector2 = auf.call(b)
		var n := maxi(2, int(p.distance_to(q) / 14.0))
		var alt := p
		for j in range(1, n + 1):
			var v := p.lerp(q, j / float(n)) + Vector2(sin(j * 2.7 + p.x) * 1.3, cos(j * 1.9 + p.y) * 1.3)
			c.draw_line(alt, v, f, w)
			alt = v
	for e in [[-20, 20, 20, 20], [-20, 20, -20, -20], [20, 20, 20, -20], [-20, -20, -4, -20], [4, -20, 20, -20], [-4, -20, -4, -62], [4, -20, 4, -62], [-4, -62, 4, -62]]:
		strich.call(Vector3(e[0], 0, e[1]), Vector3(e[2], 0, e[3]), braun, 4.0)
	var br: Vector2 = auf.call(castle.spots.fountain)
	c.draw_arc(br, 22, 0, TAU, 26, Color(0.25, 0.42, 0.66), 4.0)
	var ba: Vector2 = auf.call(castle.spots.tree)
	for j in 9:
		c.draw_arc(ba + Vector2(cos(j * 0.7), sin(j * 0.7)) * 13.0, 11, 0, TAU, 12, Color(0.25, 0.46, 0.22), 3.0)
	var rot := Color(0.75, 0.12, 0.08)
	var s := 0.0
	while s < laenge[-1] - 1.0:
		c.draw_line(auf.call(_ort(s)), auf.call(_ort(s + 1.1)), rot, 4.0)
		s += 2.0
	for i in stellen.size():
		var m: Vector2 = auf.call(stellen[i].p)
		c.draw_line(m + Vector2(-9, -9), m + Vector2(9, 9), rot, 5.0)
		c.draw_line(m + Vector2(-9, 9), m + Vector2(9, -9), rot, 5.0)
	# Strichmännchen am Anfang, Silber am Ende
	for j in 2:
		var m: Vector2 = auf.call(START) + Vector2(-20, -26 + j * 46)
		c.draw_arc(m, 8, 0, TAU, 14, braun, 3.0)
		c.draw_line(m + Vector2(0, 8), m + Vector2(0, 26), braun, 3.0)
		c.draw_line(m + Vector2(-9, 15), m + Vector2(9, 13), braun, 3.0)
		c.draw_line(m + Vector2(0, 26), m + Vector2(-7, 38), braun, 3.0)
		c.draw_line(m + Vector2(0, 26), m + Vector2(7, 38), braun, 3.0)
	var si: Vector2 = auf.call(SILBER)
	for j in 8:
		c.draw_line(si, si + Vector2.from_angle(j * TAU / 8.0) * 20.0, Color(0.85, 0.62, 0.12), 4.0)
	var f: Font = g.ui.font_i
	c.draw_string(f, Vector2(50, 470), "HOF (mein Hof!)", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, braun)
	c.draw_string(f, Vector2(560, 372), "KORRIDOR (frisch gewischt!)", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, braun)
	c.draw_string(f, Vector2(790, 150), "DAS SILBER", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.6, 0.42, 0.06))

# ---------------------------------------------------------------- Fallen aufstellen
func _aufbauen() -> void:
	var ui: GameUI = g.ui
	await ui.fade(1.0, 0.2)
	for i in stellen.size():
		stellen[i].falle = plan.get(i, "")
		stellen[i].weg = false
		if stellen[i].falle != "":
			_falle_hin(stellen[i])
	g.cine_begin()
	for e in d2:
		e.n.visible = false
	g.filch.set_lantern_mode(0)
	ui.fade(0.0, 0.3)
	var bilder := 0
	for q in stellen:                     # Montage: Filch bei der Arbeit
		if q.falle == "" or bilder >= 4 or (bilder > 0 and q.falle in ["maus", "seife"]):
			continue
		bilder += 1
		var seit := Vector3(q.dir.z, 0, -q.dir.x)
		g.place_actor(g.filch, q.p - q.dir * 0.85 + Vector3(0, 0.05, 0), atan2(q.dir.x, q.dir.z))
		g.filch.rig.tinker = true
		g.audio.play(["clank", "splat", "quietsch", "mop"][bilder % 4], -10.0, 1.1)
		g.cine_shot(q.p + seit * 1.9 + q.dir * 1.7 + Vector3.UP * 1.25, q.p - q.dir * 0.5 + Vector3.UP * 0.75, 48.0)
		if schnell:
			break
		await g.get_tree().create_timer(1.15).timeout
	g.filch.rig.tinker = false
	g.filch.set_lantern_mode(2)
	g.cine_shot(Vector3(0.6, 1.6, -52.6), Vector3(0, 1.6, -54.9), 32.0)
	g.place_actor(g.filch, Vector3(0, 0.05, -55.0), 0.0)
	await _sag([["filch", "Mein Schloss. Meine Regeln. Meine MAUSEFALLEN."], ["norris", "Miau!"], ["filch", "Du bleibst beim Silber, meine Süße. Das hier wird schmutzig."]])
	g.cine_end()

func _falle_hin(q: Dictionary) -> void:
	var p: Vector3 = q.p
	var yaw := atan2(q.dir.x, q.dir.z)
	var n := Node3D.new()
	_ding(n, p)
	n.rotation.y = yaw
	q.n = n
	match q.falle:
		"seife":
			for i in 3:
				n.add_child(HdProps.make("Seifenpfuetze", Vector3([0.0, 0.5, -0.45][i], 0.02 + i * 0.004, [0.0, 0.6, 0.9][i]), i * 1.9, { "scale": [1.1, 0.7, 0.6][i] }))
			n.add_child(HdProps.make("Seifenstueck", Vector3(0.7, 0.0, -0.2), 0.6))
		"sirup":
			var m := StandardMaterial3D.new()
			m.albedo_color = Color(0.32, 0.12, 0.02)
			m.roughness = 0.08
			m.metallic_specular = 0.8
			for i in 3:
				var s := HdProps.make("Seifenpfuetze", Vector3([0.0, 0.45, -0.4][i], 0.012 + i * 0.004, [0.0, 0.5, 0.6][i]), i * 2.1, { "scale": [1.3, 0.8, 0.8][i] })
				for mi: MeshInstance3D in ([s] if s is MeshInstance3D else []) + s.find_children("*", "MeshInstance3D", true, false):
					mi.material_override = m
				n.add_child(s)
		"federn":
			var ki := MeshInstance3D.new()
			var bm := SphereMesh.new()
			bm.radius = 0.34
			bm.height = 0.26
			ki.mesh = bm
			ki.material_override = HdMat.surf("sack", Color(0.86, 0.84, 0.78))
			ki.position = Vector3(0, 2.75, 0)
			ki.scale = Vector3(1.2, 1.0, 0.85)
			ki.name = "Kissen"
			n.add_child(ki)
			_seil(n, Vector3(0, 2.85, 0), Vector3(0, 4.6, 0))
		"kugeln":
			for f in 4:
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				var sp := SphereMesh.new()
				sp.radius = 0.05
				sp.height = 0.1
				sp.radial_segments = 14
				sp.rings = 8
				var m := StandardMaterial3D.new()
				m.albedo_color = [Color(0.75, 0.05, 0.06), Color(0.85, 0.62, 0.15), Color(0.10, 0.42, 0.16), Color(0.72, 0.76, 0.82)][f]
				m.metallic = 0.75
				m.roughness = 0.16
				sp.material = m
				mm.mesh = sp
				mm.instance_count = 16
				for i in 16:
					var w := randf() * TAU
					var r := 1.15 * sqrt(randf())
					mm.set_instance_transform(i, Transform3D(Basis(), Vector3(cos(w) * r, 0.05, sin(w) * r)))
				var mi := MultiMeshInstance3D.new()
				mi.multimesh = mm
				n.add_child(mi)
		"maus":
			for i in 11:
				var w := i * 2.4
				var r := 0.22 + 0.075 * i
				n.add_child(HdProps.make("Mausefalle", Vector3(cos(w) * r, 0.0, sin(w) * r), i * 1.3))
		"stink":
			for i in 3:
				n.add_child(HdProps.make("Stinkbombe", Vector3(-0.2 + i * 0.2, 0.165, 0.1 * (i % 2)), i * 1.0))
		"heuler":
			var h := HdProps.make("Umschlag", Vector3(0, 0.03, 0), 0.4, { "scale": 1.6 })
			n.add_child(h)
		"eimer":
			n.add_child(HdProps.make("Eimer_Wasser", Vector3(0, 2.75, 0), 0.0))
			(n.get_child(0) as Node3D).name = "Eimer"
			_seil(n, Vector3(0, 3.05, 0), Vector3(0, 4.7, 0))
		"ruestung":
			var a := Armor.make()
			a.name = "Ruestung"
			n.add_child(a)
			a.position = Vector3(1.35, 0.0, 0)
			a.rotation.y = -PI / 2.0
	if _info(q.falle)[3]:
		_leine(q)

func _seil(n: Node3D, a: Vector3, b: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.012
	c.bottom_radius = 0.012
	c.height = a.distance_to(b)
	c.radial_segments = 6
	mi.mesh = c
	mi.material_override = HdMat.surf("sack", Color(0.46, 0.36, 0.22))
	n.add_child(mi)
	mi.position = (a + b) * 0.5
	var v := (b - a).normalized()
	if absf(v.dot(Vector3.UP)) < 0.999:
		mi.basis = Basis(Quaternion(Vector3.UP, v))

# Wo die Leine endet: seitlich vom Weg, wo man stehen kann
func _leine(q: Dictionary) -> void:
	var seit := Vector3(q.dir.z, 0, -q.dir.x)
	var ort: Vector3 = q.p + seit * 2.6
	for w in [-1.0, 1.0]:
		for r in [3.1, 3.6, 2.6, 2.2]:
			var x: Vector3 = q.p + seit * r * w - q.dir * 0.4
			if not castle.blocked(x.x, x.z, 0.3, 0.42):
				ort = x
				break
		if not castle.blocked(ort.x, ort.z, 0.3, 0.42):
			break
	ort.y = castle.ground_at(ort.x, ort.z, 0.4)
	q.leine = ort
	var i := stellen.find(q)
	var pf := _ding(HdProps.make("Zaunpfosten", Vector3.ZERO, 0.0, { "size": Vector3(0.09, 0.95, 0.09) }), ort + seit * 0.0)
	_ding(Node3D.new(), Vector3.ZERO)
	var sn := Node3D.new()
	_ding(sn, Vector3.ZERO)
	_seil(sn, ort + Vector3.UP * 0.85, q.p + Vector3.UP * (4.4 if q.falle == "eimer" else 1.3) + seit * (0.0 if q.falle == "eimer" else 1.35))
	q.it = _it({ "pos": ort, "r": 1.5, "immer": true, "label": "An der Leine ziehen: %s" % _info(q.falle)[1], "cond": func(): return an and not q.weg, "on_done": func(): gezogen = i })
	q.pf = pf

# ---------------------------------------------------------------- Der Einbruch
func _takt() -> float:
	var dt := await _bild()
	if dt > 0.0:
		for e in d2:
			e.cd = maxf(0.0, e.cd - dt)
			var n: Npc = e.n
			n.t += dt
			n.rig.animate(e.tempo, dt, n.t)
		_schau()
		if auto:
			_computer()
		_anzeige()
	return dt

func _anzeige() -> void:
	var naechste := ""
	for q in stellen:
		if not q.weg and q.falle != "" and q.u > d2[vorn].u - 0.5:
			naechste = _info(q.falle)[1] + (" (Leine!)" if _info(q.falle)[3] else "")
			break
	_tafel("[b]Nerven der Einbrecher:[/b] %d von 100\nNächste Falle: %s\nSilber: %d von 5" % [maxi(0, int(nerven)), naechste if naechste != "" else "keine mehr", 5 - geklaut])

# In Zwischenszenen atmen und schauen die beiden von selbst, im Spiel führt sie _takt
func _leben(ja: bool) -> void:
	for e in d2:
		e.n.ground = Callable()
		e.n.base_yaw = e.yaw
		e.n.set_process(ja)

func _stelle_hin(e: Dictionary, p: Vector3, kipp: float, hoch: float) -> void:
	var n: Npc = e.n
	n.global_position = p + Vector3.UP * hoch
	n.yaw = e.yaw
	n.model.basis = Basis(Vector3.UP, e.yaw) * Basis(Vector3.RIGHT, kipp) * Basis.from_scale(n.model.scale)

# Beide gehen, bis der Vordere bei u ist; dazwischen reden sie. Gibt false zurück, wenn unterwegs an der Leine gezogen wurde
func _gehen_bis(u: float, tempo: float, leine := -1) -> bool:
	while d2[vorn].u < u:
		var dt := await _takt()
		if dt <= 0.0:
			continue
		var a: Dictionary = d2[vorn]
		var b: Dictionary = d2[1 - vorn]
		a.u = minf(u, a.u + tempo * dt)
		a.tempo = tempo
		var soll: float = a.u - 1.7
		var vb := clampf((soll - b.u) * 2.0, 0.0, tempo * 1.7)
		b.u += vb * dt
		b.tempo = vb
		for e in d2:
			var di := _richt(e.u)
			e.yaw = lerp_angle(e.yaw, atan2(di.x, di.z), minf(1.0, dt * 6.0))
			var hum := 0.05 * absf(sin(e.n.t * 9.0)) if e.barfuss else 0.0
			_stelle_hin(e, _ort(e.u), 0.0, hum)
		plauder -= dt
		if plauder <= 0.0 and not blind:
			plauder = 13.0
			var l: Array = PLAUDERN[plauder_i % PLAUDERN.size()]
			plauder_i += 1
			_rufen(l)
		if gezogen >= 0:
			if gezogen == leine:
				return false
			_daneben(gezogen)
			gezogen = -1
	return true

var plauder := 3.0
var plauder_i := 0
func _rufen(l: Array) -> void:
	for x in l:
		if not is_instance_valid(g.level_root) or d2.is_empty():
			return
		g.ui.subtitle({ "dung": "Mundungus", "willy": "Willy" }[x[0]], x[1], 2.3)
		await g.get_tree().create_timer(2.4 if not schnell else 0.1).timeout

func _daneben(i: int) -> void:
	var q: Dictionary = stellen[i]
	if q.weg:
		return
	q.weg = true
	if q.falle == "eimer":
		_eimer_faellt(q, null)
	else:
		_blech(q)
	g.audio.play("clank", -2.0, 0.8)
	g.ui.toast(["Zu früh! Da stand noch keiner!", "Daneben. Der Boden hat’s gespürt."][randi() % 2], 1.8)
	wachsam = true

func _einbruch() -> void:
	var ui: GameUI = g.ui
	await ui.fade(1.0, 0.2)
	var wo := Vector3(-3.0, 0.05, -23.6)
	for q in stellen:                          # gleich bei der ersten Leine, aber mit Abstand
		if q.leine != Vector3.ZERO and q.it != null:
			wo = q.leine + q.dir * 2.2 + Vector3.UP * 0.05
			break
	g.place_actor(g.filch, wo, 0.0)
	g.place_actor(g.cat, SILBER + Vector3(1.4, 0.05, 0.6), PI)
	g.set_camera_behind(g.filch)
	_leben(false)
	for i in 2:
		d2[i].n.visible = true
		d2[i].yaw = PI
		d2[i].u = 0.0 if i == 0 else -1.2
		_stelle_hin(d2[i], START + Vector3(-0.9 + i * 1.8, 0, 0.3), 0.0, 3.6)
	ui.fade(0.0, 0.3)
	g.cine_begin()
	g.cine_shot(Vector3(3.0, 1.3, 11.8), START + Vector3(0, 1.4, 0), 52.0)
	ui.show_card("", "Neun Uhr", "", 1.2)
	for i in 2:                              # über die Mauer, PLUMPS
		var t := 0.0
		while t < 0.6:
			await g.get_tree().process_frame
			t += minf(0.05, g.get_process_delta_time())
			_stelle_hin(d2[i], START + Vector3(-0.9 + i * 1.8, 0, 0.3), -1.2 * minf(1.0, t / 0.6), maxf(0.0, 3.6 - 13.0 * t * t))
		g.audio.play("splat", -6.0, 0.7)
	await g.get_tree().create_timer(0.7 if not schnell else 0.05).timeout
	for i in 2:
		_stelle_hin(d2[i], START + Vector3(-0.9 + i * 1.8, 0, 0.3), 0.0, 0.0)
	_leben(true)
	await _sag([["willy", "Lautlos wie ein Schatten."], ["dung", "Ich bin auf ’n Kuchen gefall’n. Den hatt ich in der Tasche."]])
	_leben(false)
	g.cine_end()
	g.set_camera_behind(g.filch)
	ui.show_hud(true)
	g.control_lock = false
	ui.tip("Lass dich nicht sehen: [b]%s[/b] schleicht, ihre Laterne leuchtet nach vorn. An den Pfosten hängen [b]Leinen[/b]: [b]%s[/b], wenn sie genau darunter stehen!" % [taste("sneak"), taste("interact")], 9.0)
	an = true
	gezogen = -1
	plauder = 3.0
	for i in stellen.size():
		var q: Dictionary = stellen[i]
		if q.falle == "":
			continue
		if q.it != null:
			_marke("leine", q.leine, 1.7)
		var tempo := 1.25 if not blind else 2.9
		if q.it == null:
			if q.weg:
				continue
			await _gehen_bis(q.u - 0.15, tempo)
			q.weg = true
			await _schnapp(q, 1.0)
		else:
			await _gehen_bis(q.u - 1.3, tempo, i)
			if gezogen == i:                                  # viel zu früh
				gezogen = -1
				_daneben(i)
			elif not q.weg:
				var ok := await _gehen_bis(q.u + 1.3, tempo, i)
				if not ok:
					gezogen = -1
					q.weg = true
					var ab: float = minf(absf(d2[0].u - q.u), absf(d2[1].u - q.u))
					vorn = 0 if absf(d2[0].u - q.u) < absf(d2[1].u - q.u) else 1
					zuege += 1
					await _schnapp(q, 1.25 if ab < 0.45 else 1.0)
				else:
					g.ui.toast("Zu spät. Sie sind schon durch.", 1.6)
			_marke_weg("leine")
			if q.it != null:
				_weg(q.it)
				q.it = null
		if nerven <= 0.0:
			break
	if nerven > 0.0:
		await _gehen_bis(laenge[-1], 1.25)
		await _am_silber()
	an = false
	await _flucht()

# Eine Falle geht los: genau = Volltreffer mit der Leine
func _schnapp(q: Dictionary, genau: float) -> void:
	var f := _info(q.falle)
	var art: String = q.falle
	var opfer: Dictionary = d2[vorn]
	var zweiter: Dictionary = d2[1 - vorn]
	var weh := float(f[4]) * genau
	var spruch := art
	var bar: bool = opfer.barfuss
	if art in ["kugeln", "maus"] and bar:
		weh *= 3.0
		spruch = art + "_barfuss"
		kombi += 1
	if art == "federn" and letzte == "sirup":
		weh *= 5.0
		spruch = "huhn"
		kombi += 1
	if art == letzte:
		weh *= 0.4
		spruch = "nochmal"
	if wachsam and not blind:
		weh *= 0.6
	if blind:
		weh *= 1.5
		if art != "heuler":
			kombi += 1
	wachsam = false
	blind = false
	letzte = art
	nerven -= weh * g.schwer(1.25, 0.85)
	fallenweh += weh
	opfer.tempo = 0.0
	zweiter.tempo = 0.0
	match art:
		"seife":
			g.audio.play("quietsch", -4.0, 0.8)
			await _umfallen([opfer, zweiter], -1.0, 2.2, 1.1)
		"sirup":
			g.audio.play("splat", -4.0, 0.6)
			await _zappeln([opfer, zweiter], 1.6)
			for e in d2:
				_barfuss(e)
				var sch := _ding(HdProps.make("Stiefel_Alt", Vector3.ZERO, randf() * TAU), _ort(e.u) + Vector3(randf_range(-0.3, 0.3), 0.03, 0))
				sch.rotation.y = randf() * TAU
		"federn":
			_federn(q.p + Vector3.UP * 2.5)
			var ki := q.n.find_child("Kissen", true, false) as Node3D
			if ki:
				ki.visible = false
			g.audio.play("whoosh", -4.0, 0.8)
			if spruch == "huhn":
				for e in d2:
					_huhn(e)
			await _zappeln([opfer, zweiter], 1.8)
		"kugeln":
			g.audio.play("clank", -8.0, 1.9)
			if bar:
				await _huepfen([opfer, zweiter], 2.4)
			else:
				await _zappeln([opfer], 0.9)
		"maus":
			for j in 5:
				g.audio.play("clank", -9.0, 1.7 + j * 0.1)
				await g.get_tree().create_timer(0.07).timeout
			await _huepfen([opfer, zweiter] if bar else [opfer], 2.2 if bar else 1.4)
		"stink":
			g.audio.play("zischen", -4.0, 0.8)
			_wolke(q.p + Vector3.UP * 0.5)
			await _zappeln([opfer, zweiter], 2.2)
		"heuler":
			g.audio.play("cackle", -2.0, 0.55)
			g.cam_shake = maxf(g.cam_shake, 0.4)
			g.ui.subtitle("Heuler", "[b]WER HAT EUCH ERLAUBT, MIT STRASSENSCHUHEN REINZUKOMMEN?!?![/b]", 2.6)
			await _huepfen([opfer, zweiter], 1.5)
			blind = true
		"eimer":
			await _eimer_faellt(q, opfer)
			await _umfallen([opfer], 1.0, 1.7, 0.2)
		"ruestung":
			_blech(q)
			await _umfallen([opfer] if genau < 1.2 else [opfer, zweiter], 1.0, 2.6, 0.3)
	if REAKTION.has(spruch):
		_rufen(REAKTION[spruch])
	plauder = 8.0
	if genau > 1.2:
		g.ui.toast("VOLLTREFFER!", 1.4)
	elif spruch in ["huhn", "kugeln_barfuss", "maus_barfuss"]:
		g.ui.toast("KOMBINATION!", 1.4)
	vorn = 1 - vorn                       # „Geh DU vor!“
	var uv := maxf(d2[0].u, d2[1].u)
	d2[vorn].u = maxf(d2[vorn].u, uv - 0.4)
	await _pause(0.7)

func _pause(sec: float) -> void:
	var t := 0.0
	while t < sec:
		t += await _takt()

# richtung −1: Füße nach vorn weg, auf den Rücken; +1: vornüber
func _umfallen(wen: Array, richtung: float, sec: float, rutsch: float) -> void:
	var t := 0.0
	var u0: Array = wen.map(func(e): return e.u)
	while t < sec:
		var dt := await _takt()
		t += dt
		for i in wen.size():
			var e: Dictionary = wen[i]
			var tt := maxf(0.0, t - i * 0.18)
			var fall := clampf(tt / 0.32, 0.0, 1.0)
			var auf := smoothstep(sec - 0.5, sec, t)
			e.u = u0[i] + rutsch * (1.0 - pow(1.0 - clampf(tt / 1.0, 0.0, 1.0), 2.0)) * (1.0 - i * 0.3)
			var hoch := 0.55 * sin(PI * fall) * (1.0 - auf) + 0.14 * fall * (1.0 - auf)
			if fall >= 1.0 and not e.get("bums", false):
				e.bums = true
				g.audio.play("splat", -7.0, 0.55)
				g.cam_shake = maxf(g.cam_shake, 0.1)
			_stelle_hin(e, _ort(e.u), richtung * PI * 0.5 * fall * fall * (1.0 - auf), hoch)
	for e in wen:
		e.bums = false

func _zappeln(wen: Array, sec: float) -> void:
	var t := 0.0
	while t < sec:
		t += await _takt()
		for e in wen:
			var k: float = 1.0 - t / sec
			e.tempo = 2.6 * k
			_stelle_hin(e, _ort(e.u), 0.22 * sin(t * 17.0 + e.u) * k, 0.0)
	for e in wen:
		e.tempo = 0.0

func _huepfen(wen: Array, sec: float) -> void:
	var t := 0.0
	while t < sec:
		t += await _takt()
		for i in wen.size():
			var e: Dictionary = wen[i]
			var h := absf(sin(t * 7.5 + i * 1.2)) * 0.32 * (1.0 - 0.5 * t / sec)
			e.yaw += sin(t * 9.0 + i) * 0.06
			e.tempo = 2.0
			_stelle_hin(e, _ort(e.u), 0.10 * sin(t * 15.0), h)
	for e in wen:
		e.tempo = 0.0

func _barfuss(e: Dictionary) -> void:
	e.barfuss = true
	for mi: MeshInstance3D in e.n.model.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i)
			if m and m.resource_name == "Schuh":              # rosa Socken
				mi.set_surface_override_material(i, HdMat.surf("sack", Color(0.80, 0.30, 0.42) if e.wer == "dung" else Color(0.30, 0.50, 0.72)))

func _huhn(e: Dictionary) -> void:
	if e.huhn:
		return
	var n := Node3D.new()
	var h: float = 1.0 if e.wer == "dung" else 1.14
	for i in 64:
		var w := i * 2.39996
		var y := lerpf(0.35, 1.36, i / 63.0) * h
		var r := lerpf(0.33, 0.20, i / 63.0)
		var f := HdProps.make("Feder_Weiss", Vector3(cos(w) * r, y, sin(w) * r), 0.0, { "scale": randf_range(0.55, 0.9) })
		f.rotation = Vector3(randf_range(-0.7, 0.7), -w, randf_range(-0.7, 0.7))
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(f)
	e.n.model.add_child(n)
	e.huhn = n

func _federn(p: Vector3) -> void:
	var ps := CPUParticles3D.new()
	ps.amount = 130
	ps.lifetime = 4.5
	ps.one_shot = true
	ps.explosiveness = 0.85
	ps.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	ps.emission_sphere_radius = 0.5
	ps.direction = Vector3.DOWN
	ps.spread = 70.0
	ps.initial_velocity_min = 0.6
	ps.initial_velocity_max = 2.2
	ps.damping_min = 0.6
	ps.damping_max = 1.2
	ps.gravity = Vector3(0, -0.9, 0)
	ps.angular_velocity_min = -160.0
	ps.angular_velocity_max = 160.0
	var q := QuadMesh.new()
	q.size = Vector2(0.05, 0.13)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.96, 0.95, 0.92)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	q.material = m
	ps.mesh = q
	_ding(ps, p)
	ps.emitting = true

func _wolke(p: Vector3) -> void:
	var ps := CPUParticles3D.new()
	ps.amount = 40
	ps.lifetime = 3.2
	ps.one_shot = true
	ps.explosiveness = 0.7
	ps.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	ps.emission_sphere_radius = 0.4
	ps.direction = Vector3.UP
	ps.spread = 90.0
	ps.initial_velocity_min = 0.3
	ps.initial_velocity_max = 1.1
	ps.gravity = Vector3(0, 0.12, 0)
	ps.scale_amount_min = 0.6
	ps.scale_amount_max = 1.5
	var q := QuadMesh.new()
	q.size = Vector2(1.0, 1.0)
	var m := StandardMaterial3D.new()
	var gr := Gradient.new()
	gr.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var gt := GradientTexture2D.new()
	gt.gradient = gr
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	m.albedo_texture = gt
	m.albedo_color = Color(0.42, 0.52, 0.14, 0.30)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	q.material = m
	ps.mesh = q
	_ding(ps, p)
	ps.emitting = true

func _eimer_faellt(q: Dictionary, e) -> void:
	var ei := q.n.find_child("Eimer", true, false) as Node3D
	if ei == null:
		return
	var ziel := 0.02
	if e != null:
		ziel = 1.52 if e.wer == "dung" else 1.74
	var y0 := ei.position.y
	var t := 0.0
	g.audio.play("whoosh", -8.0, 1.3)
	while t < 0.24:
		t += minf(0.05, g.get_process_delta_time())
		await g.get_tree().process_frame
		if not is_instance_valid(ei):
			return
		ei.position.y = lerpf(y0, ziel + 0.25, pow(minf(1.0, t / 0.24), 2.0))
	g.audio.play("clank", 0.0, 0.6)
	g.audio.play("splat", -5.0)
	ei.visible = false
	if e != null:                               # sitzt jetzt auf dem Kopf
		var h := HdProps.make("Eimer", Vector3.ZERO, 0.0)
		e.n.am_kopf(h, Vector3(0, 0.30, 0.0))
		h.rotate_object_local(Vector3.RIGHT, PI)
		e.eimer = h
		var tw: Tween = g.create_tween()
		tw.tween_interval(7.0)
		tw.tween_callback(func():
			if is_instance_valid(h):
				h.queue_free())

# Die Rüstung kippt quer über den Weg und zerlegt sich
func _blech(q: Dictionary) -> void:
	var a := q.n.find_child("Ruestung", true, false) as Node3D
	if a == null:
		return
	var tw: Tween = g.create_tween()
	tw.tween_property(a, "rotation:x", PI * 0.47, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		g.audio.play("clank", 0.0, 0.55)
		g.cam_shake = maxf(g.cam_shake, 0.3))
	tw.tween_interval(0.14)
	tw.tween_callback(func(): g.audio.play("clank", -4.0, 0.8))
	tw.tween_interval(0.12)
	tw.tween_callback(func(): g.audio.play("clank", -8.0, 1.2))

# ---------------------------------------------------------------- Gesehen werden
func _schau() -> void:
	if not an:
		return
	var f: Actor = g.filch
	var fp: Vector3 = f.global_position
	for e in d2:
		if e.cd > 0.0 or e.eimer != null and is_instance_valid(e.eimer) or absf(e.n.model.basis.y.y) < 0.8:
			continue
		var v: Vector3 = fp - e.n.global_position
		v.y = 0
		var weit := 2.4 if f.sneaking else 7.5
		if v.length() > weit or v.length() < 0.05:
			continue
		if v.normalized().dot(Vector3(sin(e.yaw), 0, cos(e.yaw))) < 0.70:
			continue
		if not castle.sight_clear(e.n.global_position + Vector3.UP * 1.5, fp + Vector3.UP * 1.3):
			continue
		for x in d2:
			x.cd = 7.0
		gesehen += 1
		wachsam = true
		_ertappt(e)
		return

func _ertappt(e: Dictionary) -> void:
	g.audio.play("alert", -4.0)
	g.ui.subtitle({ "dung": "Mundungus", "willy": "Willy" }[e.wer], ["DA IST DOCH EINER! Nimm DAS!", "Der Hausmeister! WIRF WAS!", "He! Du bist gar nicht IN DEN DREI BESEN!"][gesehen % 3], 2.2)
	var b := MeshInstance3D.new()
	var sp := SphereMesh.new()
	sp.radius = 0.09
	sp.height = 0.18
	b.mesh = sp
	b.material_override = HdMat.surf("snow", Color(0.9, 0.92, 0.96))
	_ding(b, e.n.global_position + Vector3.UP * 1.5)
	var tw: Tween = g.create_tween()
	tw.tween_property(b, "global_position", g.filch.global_position + Vector3.UP * 1.45, 0.35)
	await tw.finished
	if not is_instance_valid(b):
		return
	b.queue_free()
	g.audio.play("splat", -3.0, 1.2)
	g.cam_shake = maxf(g.cam_shake, 0.35)
	if an:
		g.ui.toast("Schneeball. Mitten ins Gesicht. Jetzt passen sie besser auf.", 2.0)

# ---------------------------------------------------------------- Am Silber
func _am_silber() -> void:
	var ui: GameUI = g.ui
	_marke_weg("leine")
	d2[0].u = laenge[-1]
	d2[1].u = laenge[-1]
	_rufen([["willy", "Da ist es! Das FESTSILBER! Sack auf!"], ["dung", "Sack is’ auf! Aua. Alles tut weh."]])
	ui.tip("Sie packen ein! Schnapp dir die beiden mit dem [b]Mopp[/b]: hinlaufen und [b]%s[/b]!" % taste("interact"), 6.0)
	var st := { "hieb": -1, "cd": 0.0 }
	var dran: Array = []
	for i in 2:
		d2[i].seit = -0.75 + i * 1.5
		dran.append(_it({ "pos": func(): return d2[i].n.global_position, "r": 1.9, "immer": true, "label": "Mit dem Mopp draufhauen!", "cond": func(): return st.cd <= 0.0, "on_done": func(): st.hieb = i }))
	_marke("dieb", func(): return d2[0].n.global_position, 2.3)
	var pack := 0.0
	while nerven > 0.0 and geklaut < 5:
		var dt := await _takt()
		if dt <= 0.0:
			continue
		st.cd = maxf(0.0, st.cd - dt)
		pack += dt
		for e in d2:
			var ziel := weg[-1] + Vector3(e.seit, 0, 0.1 * sin(e.n.t * 2.0))
			e.yaw = lerp_angle(e.yaw, PI, minf(1.0, dt * 5.0))
			e.tempo = 0.0
			e.n.rig.tinker = true
			_stelle_hin(e, ziel, 0.0, 0.0)
		if pack > 6.5:
			pack = 0.0
			geklaut += 1
			if silber.size() >= geklaut and is_instance_valid(silber[geklaut - 1]):
				silber[geklaut - 1].visible = false
			g.audio.play("pickup", -6.0, 0.8)
			_rufen([["dung", ["Eins im Sack!", "Glänzt schön!", "Das kriegt meine Tante!", "Schwer!", "Alles drin!"][geklaut - 1]]])
		if st.hieb >= 0:
			var e: Dictionary = d2[st.hieb]
			st.hieb = -1
			st.cd = 1.4
			nerven -= 11.0
			g.filch.rig.mopping = true
			g.audio.play("whoosh", -5.0, 0.9)
			g.audio.play("clank", -5.0, 1.0)
			g.cam_shake = maxf(g.cam_shake, 0.2)
			g.ui.subtitle("Argus Filch", ["RAUS! AUS! MEINEM! SCHLOSS!", "Der Mopp ist NASS! Und er ist SAUER!", "Frohe WEIHNACHTEN! *klatsch*"][randi() % 3], 1.6)
			e.n.rig.tinker = false
			await _zappeln([e], 0.7)
			g.filch.rig.mopping = false
			pack = maxf(0.0, pack - 1.5)
	for i in dran:
		_weg(i)
	_marke_weg("dieb")
	for e in d2:
		e.n.rig.tinker = false

func _flucht() -> void:
	var ui: GameUI = g.ui
	var satt := nerven <= 0.0
	_marke_weg("leine")
	g.control_lock = true
	_tafel("")
	await ui.fade(1.0, 0.2)
	ui.show_hud(false)
	g.cine_begin()
	g.cine_shot(Vector3(2.2, 1.6, 7.4), Vector3(0, 1.1, -4.0), 56.0)
	ui.fade(0.0, 0.3)
	g.audio.play("cackle", -8.0, 1.2)
	g.ui.subtitle("Mundungus" if satt else "Willy", "ICH WILL NACH HAUSE! MAMAAA!" if satt else "Lauf, Dung! Wir HABEN’S! Aua! LAUF!", 3.0)
	var t := 0.0
	while t < (3.0 if not schnell else 0.2):
		await g.get_tree().process_frame
		var dt := minf(0.05, g.get_process_delta_time())
		t += dt
		for i in 2:
			var e: Dictionary = d2[i]
			var u := 30.0 - t * 7.0 - i * 1.7
			var di := -_richt(u)
			e.yaw = atan2(di.x, di.z)
			e.tempo = 4.6
			e.n.t += dt
			e.n.rig.animate(4.6, dt, e.n.t)
			_stelle_hin(e, _ort(u), 0.0, 0.0)
	g.cine_end()

# ---------------------------------------------------------------- Die anderen kommen heim
func _heimkehr() -> void:
	var ui: GameUI = g.ui
	await ui.fade(1.0, 0.3)
	var mg := _wer("mcg", "g_mcgonagall", Vector3(-0.8, 0, 9.2), 0.0, "Minerva McGonagall")
	var hg := _wer("hagrid", "g_hagrid", Vector3(-3.4, 0, 12.4), PI, "Rubeus Hagrid")
	var du := _wer("dumb", "g_dumbledore", Vector3(1.2, 0, 10.0), PI, "Albus Dumbledore")
	for n in [mg, hg, du]:
		n.set_solid(false)
	for i in 2:
		var e: Dictionary = d2[i]
		e.tempo = 0.0
		e.yaw = PI
		e.n.rig.animate(0.0, 0.1, e.n.t)
		_stelle_hin(e, Vector3(-3.75 + i * 0.85, 0, 11.7), 0.0, 0.42)          # Hagrid hält sie am Kragen
	_leben(true)
	g.place_actor(g.filch, Vector3(0.0, 0.05, 6.2), 0.0)
	g.place_actor(g.cat, Vector3(1.0, 0.05, 6.4), 0.0)
	mg.global_position = Vector3(-0.4, 0, 8.6)
	mg.yaw = PI; mg.base_yaw = PI
	g.cine_begin()
	g.cine_shot(Vector3(3.2, 1.7, 5.0), Vector3(-1.4, 1.3, 10.4), 52.0)
	ui.fade(0.0, 0.5)
	await _sag([["mcgonagall", "Ich saß beim Nachtisch und dachte: Irgendwas fehlt. Gans, da. Punsch, da. Hagrid, leider da …"], ["mcgonagall", "Und dann … „ARGUS!!!“"],
		["hagrid", "Schaut ma’, wer mir am Tor in die Arme gelauf’n is’! Zwei HÜHNER!" if d2[0].huhn else "Schaut ma’, wer mir am Tor in die Arme gelauf’n is’!"], ["dung", "Bitte nich’ zurück ins Schloss. Lieber ASKABAN."]])
	g.cine_shot(Vector3(0.75, 1.6, 8.0), Vector3(0, 1.58, 6.2), 34.0)
	await _sag([["filch", "Ihr habt mich VERGESSEN."], ["dumbledore", "Argus. Wie können wir das je wiedergutmachen?"], ["filch", "Geht noch mal weg."], ["filch", "Es war der schönste Abend seit JAHREN."],
		["mcgonagall", "… Argus? Warum steht im Korridor eine LEINE?"], ["filch", "Nicht anfassen. NICHT ANFA–"]])
	g.audio.play("clank", 0.0, 0.6)
	g.cam_shake = 0.3
	await g.get_tree().create_timer(1.0 if not schnell else 0.05).timeout
	g.cine_end()
	for e in d2:
		e.n.set_process(false)

func punkte() -> int:
	var s := 0
	for k in pk:
		s += int(pk[k])
	return clampi(s, 0, 100)

func _ende() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	ui.set_objective("")
	pk["Fallen"] = clampi(int(round(fallenweh * 0.35)), 0, 35)
	pk["Silber"] = (5 - geklaut) * 5
	pk["Leinen"] = mini(zuege, 3) * 5
	pk["Kombinationen"] = mini(kombi, 3) * 5
	pk["Unentdeckt"] = clampi(10 - gesehen * 3, 0, 10)
	var p := punkte()
	g.erfolge.gib("allein", true)
	if geklaut == 0:
		g.erfolge.gib("allein_silber", true)
	if not d2.is_empty() and d2[0].huhn:
		g.erfolge.gib("allein_huhn", true)
	var pd: Dictionary = g._progress()
	var best := maxi(p, int(pd.get("allein", 0)))
	pd["allein"] = best
	g._store_progress(pd)
	Tagesheft.melden(g, "allein", p)
	if g.dev_mode != "":
		print("DEV: Allein %d Punkte %s, Nerven %.0f, gesehen %d, %d s" % [p, pk, nerven, gesehen, int(uhr)])
	var info := ""
	for k in pk:
		info += "%s: [b]%d[/b]   " % [k, pk[k]]
	info += "\n\nWillys Urteil: [i]„%s“[/i]\nBester Heiligabend bisher: %d von 100" % [["Ein sehr gastfreundliches Haus.", "Ich hinke jetzt. Beidseitig.", "Dieses Schloss ist ein TIER.", "Ich werde EHRLICH. Ich werde KLEMPNER."][clampi(p / 25, 0, 3)], best]
	var c: int = await g.choose("Filch allein zu Haus: %d von 100" % p, ["Noch mal planen", "Hauptmenü"], info, false)
	g.control_lock = true
	if c == 1:
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
	await ui.fade(1.0, 0.3)
	_raeumen()
	d2.clear()
	for q in stellen:
		q.n = null
		q.it = null

# ---------------------------------------------------------------- Test: der Computer zieht an den Leinen
func _computer() -> void:
	for i in stellen.size():
		var q: Dictionary = stellen[i]
		if q.it != null and not q.weg and absf(d2[vorn].u - q.u) < 0.3:
			gezogen = i
