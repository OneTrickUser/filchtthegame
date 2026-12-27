# „Vertretungsstunde“ (Bonusgeschichte, Januar 1996): Alle Lehrer haben Hagrids Geburtstagskuchen gegessen. Nur Filch nicht, der kennt
# den Kuchen. Also gibt er einen Tag lang Unterricht, und Umbridge sitzt mit dem Klemmbrett hinten drin.
#   Ablauf: Tafel (schreiben, im richtigen Moment umdrehen) → Zaubertränke (sechs Kessel vor dem Überkochen bewahren) →
#   Fragestunde (Klemmbrett gegen Klasse) → Schulschluss. Klassenzimmer und Hilfen kommen von „Der Neue“.
class_name Vertretung
extends Neuer

const KLASSE := [["s3", "Theo Quirl", 106.4, -16.1], ["tilly", "Tilly Butterblum", 106.4, -13.9], ["oskar", "Oskar Kesselflick", 106.4, -18.2], ["bea", "Bea Mohnfeld", 106.4, -11.8], ["s6", "Ada Pfiff", 109.4, -18.2], ["s2", "Ben Krümel", 109.4, -11.8]]
const REGELN := "REGELN FÜR DEN UNTERRICHT\n1. Füße abtreten.\n2. Den anderen auch.\n3. Nichts anfassen.\n4. Wer es doch anfasst, putzt es.\n5. Zaubern ist KEIN Ersatz\n    für Wischen.\n6. Es gibt nur sechs Regeln.\n7. Ruhe!"
const UNFUG := [
	["papier", ["(raschel)", "Pssst! Genau auf die Glatze …", "Drei … zwei …"], "Au! Wer WAR das?!"],
	["steh", ["(schleich)", "Ich mach Filch nach. Guckt!", "‚Füße ABTRETEN!‘ Hihihi."], "(Die ganze Klasse kichert.)"],
	["schwatz", ["Du, hör mal …", "… und dann ist sein GEBISS …", "… ins KLO!"], "HAHAHAHA!"],
	["steh", ["(kletter)", "Der Boden ist LAVA!", "Ich bin auf dem Tisch!"], "(Jubel. Jemand pfeift.)"],
	["papier", ["(falt, falt)", "Fliegt der?", "Der FLIEGT!"], "(Ein Papierball. Mitten ins Ohr.)"],
	["schwatz", ["Hast du die Hausaufgaben?", "Welche Hausaufgaben?", "WELCHE HAUSAUFGABEN?!"], "(Panik in Reihe zwei.)"],
]
const ERWISCHT := ["ICH HAB AUGEN IM HINTERKOPF! Da sind keine Haare im Weg!", "HINSETZEN! Mit BEIDEN Hälften!", "Das kommt in die Kartei. Unter ‚F‘ wie FRECH.", "Glaubst du, ich HÖR das nicht? Ich höre STAUB fallen!", "Wer war das? DU warst das. Du hast DU gesagt, mit dem Gesicht!", "Meine Katze hat bessere Manieren. Und die frisst MÄUSE."]
const LEER := ["(Sechs Engel. Sechs sehr brave Engel.)", "(Nichts. Nur jemand, der pfeift.)", "(„Ist was, Mr. Filch?“)"]
# Fragestunde: wer fragt, Frage, [Antwort, Klemmbrett, Klasse, Erwiderung (wer, was)]
const STUNDE := [
	[["umbridge", "Hem, hem. Mr. Filch. Nach welchem ministeriellen Lehrplan unterrichten Sie?"], [
		["„Nach dem Putzplan.“", 1, 3, ["umbridge", "… Der ist immerhin GENEHMIGT."]],
		["„Nach IHREM, Frau Großinquisitorin. Auswendig.“", 4, -2, ["oskar", "Schleimer."]],
		["„Lehrplan? Ich hab hier einen LAPPEN.“", -2, 4, ["umbridge", "Hem. (Sie schreibt sehr lange.)"]]]],
	[["tilly", "Mr. Filch, warum dürfen wir in Verteidigung nicht zaubern?"], [
		["„Weil man dann hinterher WISCHEN muss.“", 2, 2, ["tilly", "… Das ist der erste Grund, den ich verstehe."]],
		["„Weil die Dame da hinten das sagt!“", 3, -1, ["umbridge", "Ganz recht."]],
		["„Weiß ich auch nicht. Ist Quatsch.“", -4, 4, ["umbridge", "WIE bitte?"]]]],
	[["umbridge", "Und wie BESTRAFEN Sie, Mr. Filch? Ich habe da eine ganz besondere Feder."], [
		["„Mit ESSIG. Und zwei Stunden Pokale.“", 2, 2, ["bea", "Die Pokale sind gar nicht so schlimm."]],
		["„Darf ich die Feder mal … halten?“", 4, -4, ["bea", "(Bea versteckt ihre Hand unter dem Tisch.)"]],
		["„Federn machen FLECKEN. Kommt mir nicht ins Haus.“", -1, 4, ["umbridge", "Es ist nicht IHR Haus, Mr. Filch."]]]],
	[["oskar", "Sind Sie eigentlich gern hier, Mr. Filch?"], [
		["„Gern?! Es ZIEHT! Und ihr seid überall!“", 2, 2, ["oskar", "Aber Sie sind immer noch da."]],
		["„… Nächste Frage.“", 1, 3, ["erzaehler", "Es blieb kurz still. Dann schob Oskar ihm eine halbe Lakritzschnecke hin."]],
		["„Das ist DIENST. Das macht man nicht GERN.“", 4, 0, ["umbridge", "Vorbildlich."]]]],
	[["umbridge", "Eine letzte Frage an die Klasse. Wer von euch hat DAS hier gezeichnet?"], [
		["„Das war ich. Selbstporträt.“", 1, 5, ["umbridge", "Auf diesem Bild tragen SIE eine Schleife, Mr. Filch. Und ein rosa Kostüm."]],
		["„Der da. Reihe eins. Dem trau ich alles zu.“", 4, -5, ["s3", "Aber ich hab doch gar nicht … ich kann nur Pferde."]],
		["„Hübsch! Besonders die Kröte.“", -4, 5, ["umbridge", "Das ist KEINE KRÖTE!"]]]],
]

var text_n := 0.0
var laerm := 0.0
var erw := 0
var ganz := 0
var umsonst := 0
var toben := 0
var ueber := 0
var brett := 0
var klasse := 0
var am_ende := false
var sitz := {}                     # Kind → { n, u, s (0…3), z }
var _b_a: ProgressBar
var _b_c: ProgressBar
var _z: Label
var _kreide: Label                 # die Zeile, die gerade an die Tafel kommt, groß zum Mitlesen
var fakt := 0

func run(_start := 0) -> void:
	castle = g.castle
	annex = Annex.new()
	g.lnode(annex)
	annex.build(g)
	annex.castle_door_meshes()
	_klasse()
	tafel3.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	tafel3.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	tafel3.pixel_size = 0.00135
	tafel3.position = Vector3(-1.62, 0.72, 0.052)
	g.ui.set_bonus("urlaub")
	await g.make_portraits([["tilly", "res://models/n_tilly.glb", 0.09, 0.23], ["oskar", "res://models/n_oskar.glb", 0.09, 0.23], ["bea", "res://models/n_bea.glb", 0.09, 0.23], ["s3", "res://models/s3.glb", 0.09, 0.23],
		["umbridge", "res://models/g_umbridge.glb", 0.08, 0.24], ["mcgonagall", "res://models/g_mcgonagall.glb", 0.08, 0.24], ["hagrid", "res://models/g_hagrid.glb", 0.1, 0.3]])
	while true:
		await _schultag()

func _schultag() -> void:
	pk = {}; uhr = 0.0; laerm = 0.0; erw = 0; ganz = 0; umsonst = 0; toben = 0; ueber = 0; brett = 0; klasse = 0; text_n = 0.0
	_raeumen()
	sitz.clear()
	_kessel.clear()
	g._set_sky("day")
	g.dark_level = false
	g.no_switch = true
	g.cat_pinned = true
	g.cat.frozen = true
	g.filch.no_jump = true
	g.filch.set_lantern_mode(2)
	g.control_lock = true
	await g.ui.fade(1.0, 0.3)
	g.ui.show_hud(false)
	tafel3.text = ""
	_hinsetzen()
	if nur == "" or "0" in nur:
		await _kuchen()
	if nur == "" or "1" in nur:
		await _tafelstunde()
	if nur == "" or "2" in nur:
		await _kesselstunde()
	if nur == "" or "3" in nur:
		await _fragestunde()
	if nur == "" or "4" in nur:
		await _schluss()
	await _ende()

func _hinsetzen() -> void:
	for e in KLASSE:
		var n: Npc = _wer(e[0], "n_" + e[0] if String(e[0]).length() > 2 else e[0], _w(Vector3(e[2] + 0.62, 0, e[3])), -PI / 2, e[1])
		n.manual = true
		n.set_solid(false)
		n.ground = Callable()
		n.rig.sit = 1.0
		n.rig.seat_h = 0.47
		n.rig.idle_type = "listen"
		sitz[e[0]] = { "n": n, "u": -1, "s": 0.0, "z": 0, "pos": n.global_position }

func _vorn() -> void:
	g.filch.visible = true
	g.filch.model.visible = true
	g.place_actor(g.filch, _w(Vector3(103.05, 0.17, -14.4)), -PI / 2)
	g.place_actor(g.cat, _w(Vector3(103.6, 0.17, -13.2)), PI / 2)
	g.cat.visible = true

func _von_hinten() -> void:
	g.cine_shot(_w(Vector3(113.75, 2.75, -15.0)), _w(Vector3(105.0, 0.95, -15.03)), 57.0)

# ---------------------------------------------------------------- Hagrids Kuchen
func _kuchen() -> void:
	var ui: GameUI = g.ui
	await ui.show_card("Vertretungsstunde", "Hogwarts, Januar 1996", "Hagrid hatte Geburtstag. Er hat selbst gebacken.", 3.2 if not schnell else 0.1)
	_vorn()
	g.filch.yaw = PI / 2
	var mg := _wer("mcgonagall", "g_mcgonagall", _w(Vector3(104.2, 0.16, -13.3)), -2.2, "Professor McGonagall")
	mg.manual = true
	mg.ground = Callable()
	mg.set_solid(false)
	mg.rig.idle_type = "talk"
	g.cine_begin()
	g.cine_shot(_w(Vector3(106.0, 1.7, -15.9)), _w(Vector3(103.65, 1.32, -13.85)), 44.0)
	await ui.fade(0.0, 0.6)
	await _sag([["mcgonagall", "Elf Kollegen liegen im Krankenflügel, Mr. Filch. Der Kuchen enthielt Rosinen."], ["filch", "Rosinen sind doch nicht giftig."], ["mcgonagall", "Es waren keine Rosinen."], ["filch", "… Ich ess seit 1973 nichts, was Hagrid backt."], ["mcgonagall", "Genau deshalb stehen Sie hier als Einziger."]])
	g.cine_shot(_w(Vector3(104.7, 1.65, -14.9)), _w(Vector3(103.0, 1.5, -14.3)), 36.0)
	await _sag([["mcgonagall", "Drei Stunden. Erste Klasse. Halten Sie sie einfach … am Leben."], ["filch", "ICH?! UNTERRICHTEN?! Ich kann doch gar nicht …"], ["mcgonagall", "Zaubern? Das kann in diesem Schuljahr auch der Lehrer für Verteidigung nicht. Fällt nicht auf."], ["mcgonagall", "Und jetzt entschuldigen Sie mich. Ich hatte ein sehr großes Stück."]])
	mg.queue_free()
	leute.erase("mcgonagall")
	g.audio.play("whoosh", -10.0, 1.3)
	g.cine_shot(_w(Vector3(102.6, 1.8, -12.8)), _w(Vector3(107.4, 0.95, -15.9)), 52.0)
	await _warte(0.7)
	await _sag([["erzaehler", "Zwölf Augen sahen ihn an. Filch hatte schon Trollen gegenübergestanden. Trolle waren ihm lieber."], ["tilly", "Sind Sie heute unser LEHRER?"], ["filch", "… FÜSSE ABTRETEN!"], ["oskar", "Wir sitzen doch schon."], ["filch", "DANN IM SITZEN!"]])
	await ui.fade(1.0, 0.4)
	g.cine_end()

# ---------------------------------------------------------------- Anzeige
func _anzeige(a: String, fa: Color, b: String, fb: Color) -> void:
	_hud_weg()
	var ui: GameUI = g.ui
	_hud = Control.new()
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.full.add_child(_hud)
	var kopf := PanelContainer.new()
	kopf.add_theme_stylebox_override("panel", ui.dark(0.80))
	kopf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(kopf, Control.PRESET_CENTER_TOP, -215, 16, 215, 122)
	_hud.add_child(kopf)
	var v := VBoxContainer.new()
	kopf.add_child(v)
	var reihe := func(t: String, f: Color) -> ProgressBar:
		var h := HBoxContainer.new()
		v.add_child(h)
		var l: Label = ui.lbl(20, f.lightened(0.35), ui.font_b)
		l.text = t
		l.custom_minimum_size.x = 110
		h.add_child(l)
		var p := ProgressBar.new()
		ui.balken(p, f)
		p.custom_minimum_size = Vector2(265, 15)
		p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(p)
		return p
	_b_a = reihe.call(a, fa)
	_b_c = reihe.call(b, fb)
	_z = ui.lbl(18, Color(0.94, 0.88, 0.72), ui.font_i)
	_z.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_z)

# ---------------------------------------------------------------- Erste Stunde: die Tafel
func _tafelstunde() -> void:
	var ui: GameUI = g.ui
	await ui.show_card("Erste Stunde", "Regelkunde", "Professor Filch schreibt an. Die Klasse schaut auf seinen Rücken.", 2.8 if not schnell else 0.1)
	_vorn()
	g.cine_begin()
	ui.letterbox(false, 0.1)
	_von_hinten()
	await ui.fade(0.0, 0.5)
	_anzeige("Tafel", Color(0.55, 0.78, 0.50), "Lärm", Color(0.92, 0.42, 0.20))
	_kreide = ui.lbl(44, Color(0.93, 0.92, 0.86), load("res://fonts/Caveat-Bold.woff"))
	_kreide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.outline(_kreide, 9)
	ui.place(_kreide, Control.PRESET_CENTER_TOP, -600, 128, 600, 190)
	_hud.add_child(_kreide)
	_hinweis("%s halten: schreiben   ·   %s: blitzschnell umdrehen, wenn hinten was läuft" % [taste("interact"), taste("jump")], 6.0)
	g.control_lock = false
	uhr = 0.0
	var dauer := 68.0
	var naechst := 3.5
	var um := 0.0               # so lange schaut er in die Klasse
	var sperre := 0.0
	var alt := true
	var auto_w := -1.0
	var bis := 0.0
	while uhr < dauer and text_n < REGELN.length():
		var dt := await _bild()
		if dt <= 0.0:
			continue
		um -= dt
		sperre -= dt
		naechst -= dt
		if naechst <= 0.0:
			naechst = lerpf(4.6, 2.5, uhr / dauer) * g.schwer(1.3, 0.8)
			_unfug_neu()
		var sp := Input.is_action_pressed("jump")
		if auto:
			var reif: float = sitz.values().map(func(e): return e.s if e.u >= 0 else 0.0).max()
			if reif > 1.0 and auto_w < 0.0:
				auto_w = 0.25 if randf() > fehler else 2.4
			auto_w -= dt
			sp = reif > 0.8 and auto_w < 0.05 and auto_w > -0.3
		if sp and not alt and sperre <= 0.0:
			um = 1.05
			sperre = 1.35
			auto_w = -1.0
			_umdrehen()
		alt = sp
		var schreibt: bool = um <= 0.0 and (Input.is_action_pressed("interact") or auto)
		g.filch.yaw = lerp_angle(g.filch.yaw, PI / 2 if um > 0.0 else -PI / 2, minf(1.0, dt * 16.0))
		g.filch.rig.idle_type = "wand" if schreibt else ("arms" if um > 0.0 else "")
		if schreibt:
			text_n = minf(REGELN.length(), text_n + dt * 4.1)
			bis -= dt
			if bis <= 0.0:
				bis = randf_range(0.18, 0.4)
				g.audio.play("ink", -20.0, randf_range(1.3, 1.7))
			var zeile := REGELN.substr(0, int(text_n))
			var sp_n := zeile.length() - zeile.rfind("\n")
			g.filch.global_position.z = lerpf(g.filch.global_position.z, _w(Vector3(0, 0, -13.75 - minf(28.0, sp_n) * 0.075)).z, minf(1.0, dt * 3.0))
			tafel3.text = zeile
			_kreide.text = zeile.get_slice("
", zeile.count("
"))
		for k in sitz:
			_unfug_zeit(k, dt, um > 0.0)
		laerm = maxf(0.0, laerm - dt * 1.2)
		if laerm >= 100.0:
			toben += 1
			laerm = 45.0
			g.audio.play("alert", -8.0)
			_hinweis("DIE KLASSE TOBT! Jemand wischt die Tafel ab. MIT DEM ÄRMEL!", 3.0)
			text_n = maxf(0.0, text_n - 26.0)
			tafel3.text = REGELN.substr(0, int(text_n))
		_b_a.value = 100.0 * text_n / REGELN.length()
		_b_c.value = laerm
		_z.text = "Noch %d s   ·   erwischt: %d von %d" % [int(dauer - uhr), erw, ganz]
	for k in sitz:
		_unfug_aus(k)
	var a := text_n / REGELN.length()
	var b := float(erw) / maxf(1.0, ganz)
	pk["Tafel"] = clampi(int(round(20.0 * a + 15.0 * b)) - toben * 5 - maxi(0, umsonst - 3), 0, 35)
	g.filch.rig.idle_type = ""
	g.filch.yaw = PI / 2
	_hud_weg()
	g.control_lock = true
	tafel3.text = REGELN if a > 0.98 else REGELN.substr(0, int(text_n)) + " …"
	g.cine_shot(_w(Vector3(105.6, 1.6, -15.6)), _w(Vector3(102.8, 1.6, -14.5)), 50.0)
	await _sag([["filch", "SO! Hat das jeder abgeschrieben?"], ["bea", "Regel sechs sagt, es gibt nur sechs Regeln. Aber da steht eine siebte."], ["filch", "Regel sieben: RUHE!"], ["oskar", "Das ergibt Sinn."], ["erzaehler", "Es war das erste Mal, dass Filch einen Satz sagte und sechs Federn ihn aufschrieben."]])
	await ui.fade(1.0, 0.4)
	g.cine_end()

func _unfug_neu() -> void:
	var frei := sitz.keys().filter(func(k): return sitz[k].u < 0)
	if frei.is_empty():
		return
	var e: Dictionary = sitz[frei[randi() % frei.size()]]
	e.u = randi() % UNFUG.size()
	e.s = 0.0
	e.z = -1
	ganz += 1

# s läuft von 0 bis 3 (Sekunden mal Tempo). Ab 0,8 ist es zu sehen, bei 3 ist es passiert
func _unfug_zeit(k: String, dt: float, guckt: bool) -> void:
	var e: Dictionary = sitz[k]
	var n: Npc = e.n
	if e.u < 0:
		n.rig.sit = move_toward(n.rig.sit, 1.0, dt * 5.0)
		n.global_position = n.global_position.lerp(e.pos, minf(1.0, dt * 7.0))
		n.yaw = lerp_angle(n.yaw, -PI / 2, minf(1.0, dt * 7.0))
		return
	var u: Array = UNFUG[e.u]
	if not guckt:
		e.s += dt * 0.95 * g.schwer(0.8, 1.2)
	var stufe := mini(2, int(e.s))
	if stufe != e.z:
		e.z = stufe
		n.say_bubble(u[1][stufe], 1.4)
		if stufe == 1:
			g.audio.play("lachen%d" % (randi() % 3), -22.0, 1.5)
	if e.s > 0.5:
		match String(u[0]):
			"steh":
				n.rig.sit = move_toward(n.rig.sit, 0.0, dt * 4.0)
				n.rig.idle_type = "talk"
				n.yaw += sin(e.s * 9.0) * dt * 3.0
				n.global_position.y = lerpf(n.global_position.y, e.pos.y + 0.10 + absf(sin(e.s * 8.0)) * 0.10, minf(1.0, dt * 8.0))
			"schwatz":
				n.rig.idle_type = "talk"
				n.yaw = lerp_angle(n.yaw, -PI / 2 + (0.9 if e.pos.z < Y0 - 15.0 else -0.9), minf(1.0, dt * 6.0))
			_:
				n.rig.idle_type = "wand"
	if e.s >= 3.0:
		laerm = minf(100.0, laerm + 17.0 * g.schwer(0.75, 1.2))
		g.audio.play("lachen%d" % (randi() % 3), -8.0, 1.2)
		if u[0] == "papier":
			_wurf(n.global_position + Vector3.UP * 1.1, g.filch.global_position + Vector3.UP * 1.55)
		_hinweis(u[2], 1.8)
		_unfug_aus(k)

func _unfug_aus(k: String) -> void:
	var e: Dictionary = sitz[k]
	e.u = -1
	e.s = 0.0
	(e.n as Npc).rig.idle_type = "listen"

func _umdrehen() -> void:
	g.audio.play("whoosh", -10.0, 1.4)
	var da := sitz.keys().filter(func(k): return sitz[k].u >= 0 and sitz[k].s > 0.8)
	if da.is_empty():
		umsonst += 1
		laerm = minf(100.0, laerm + 5.0)
		_hinweis(LEER[umsonst % LEER.size()], 1.4)
		return
	for k in da:
		erw += 1
		_unfug_aus(k)
	laerm = maxf(0.0, laerm - 9.0 * da.size())
	g.audio.play("stempel", -8.0)
	_hinweis("„%s“" % ERWISCHT[erw % ERWISCHT.size()], 2.2)

func _wurf(von: Vector3, nach: Vector3) -> void:
	var b := _ding(HdProps.make("Papierknaeuel", Vector3.ZERO), von)
	var tw := b.create_tween()
	tw.tween_method(func(t: float): b.global_position = von.lerp(nach, t) + Vector3.UP * sin(t * PI) * 0.8, 0.0, 1.0, 0.45)
	tw.tween_method(func(t: float): b.global_position = nach.lerp(Vector3(nach.x + 0.35, Y0 + 0.21, nach.z + 0.2), t) + Vector3.UP * (1.0 - t) * t, 0.0, 1.0, 0.5)

# ---------------------------------------------------------------- Zweite Stunde: sechs Kessel
func _kesselstunde() -> void:
	var ui: GameUI = g.ui
	await ui.show_card("Zweite Stunde", "Zaubertränke", "Professor Snape hatte zwei Stück Kuchen. Aus Misstrauen.", 2.8 if not schnell else 0.1)
	tafel3.text = "HEUTE: SEIFE\n(Man nehme alles,\nwas nicht explodiert.)"
	_kessel.clear()
	for e in KLASSE:
		var p := _w(Vector3(e[2], 0.815, e[3]))
		var ke := _ding(HdProps.make("Kessel", Vector3.ZERO, 0.0, { "scale": 0.40 }), p)
		var br := _ding(HdProps.make("Kessel_Gebraeu", Vector3.ZERO, 0.0, { "scale": 0.40 }), p)
		var m := StandardMaterial3D.new()
		m.roughness = 0.12
		m.emission_enabled = true
		br.material_override = m
		var dampf := CPUParticles3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(0.20, 0.20)
		var dm := StandardMaterial3D.new()
		dm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		dm.vertex_color_use_as_albedo = true
		var gr := GradientTexture2D.new()
		gr.fill = GradientTexture2D.FILL_RADIAL
		gr.fill_from = Vector2(0.5, 0.5)
		gr.fill_to = Vector2(0.5, 0.0)
		gr.gradient = Gradient.new()
		gr.gradient.set_color(0, Color(1, 1, 1, 0.55))
		gr.gradient.set_color(1, Color(1, 1, 1, 0.0))
		dm.albedo_texture = gr
		qm.material = dm
		dampf.mesh = qm
		dampf.amount = 16
		dampf.lifetime = 1.3
		dampf.direction = Vector3.UP
		dampf.spread = 14.0
		dampf.gravity = Vector3(0, 0.35, 0)
		dampf.initial_velocity_min = 0.25
		dampf.initial_velocity_max = 0.5
		dampf.scale_amount_min = 0.6
		dampf.scale_amount_max = 1.5
		dampf.emitting = false
		_ding(dampf, p + Vector3.UP * 0.30)
		_kessel.append({ "k": ke, "b": br, "m": m, "d": dampf, "t": randf_range(5.0, 40.0), "v": randf_range(3.8, 5.6), "aus": false, "e": e, "l": null, "lm": 0 })
	_vorn()
	g.place_actor(g.filch, _w(Vector3(105.2, 0.05, -15.0)), PI / 2)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	ui.show_hud(true)
	_tafel("[b]Nicht überkochen lassen![/b]\nRauch: umrühren. Rot: Deckel drauf, schnell! Übergelaufen: wischen.")
	_anzeige("Seife", Color(0.60, 0.80, 0.90), "Lärm", Color(0.92, 0.42, 0.20))
	_b_a.get_parent().visible = false
	laerm = 0.0
	await ui.fade(0.0, 0.5)
	g.control_lock = false
	for i in _kessel.size():
		var q: Dictionary = _kessel[i]
		var ort := (q.k as Node3D).global_position
		_it({ "pos": ort, "r": 1.45, "immer": true, "label": "Umrühren", "hold": 0.45, "cond": func(): return not q.aus and q.t >= 45.0 and q.t < 80.0, "on_done": func(): _ruehren(q, 0.0) })
		_it({ "pos": ort, "r": 1.45, "immer": true, "rang": -0.5, "label": "DECKEL DRAUF!", "hold": 0.8, "cond": func(): return not q.aus and q.t >= 80.0, "on_done": func(): _ruehren(q, 18.0) })
		_it({ "pos": ort, "r": 1.45, "immer": true, "rang": 0.3, "label": "Aufwischen", "hold": 1.5, "cond": func(): return q.aus, "on_done": func(): _aufwischen(q) })
	uhr = 0.0
	var dauer := 75.0
	var a_t := 0.8
	while uhr < dauer:
		var dt := await _bild()
		if dt <= 0.0:
			continue
		for q in _kessel:
			_kessel_zeit(q, dt)
		if auto:
			a_t -= dt
			if a_t <= 0.0:
				a_t = 1.5 if randf() > fehler else 3.4
				var o := _kessel.duplicate()
				o.sort_custom(func(x, y): return (x.t + (200.0 if x.aus else 0.0)) > (y.t + (200.0 if y.aus else 0.0)))
				if o[0].aus:
					_aufwischen(o[0])
				elif o[0].t >= 45.0:
					_ruehren(o[0], 0.0)
		laerm = maxf(0.0, laerm - dt * 1.5)
		_b_c.value = laerm
		_z.text = "Noch %d s   ·   übergekocht: %d" % [int(dauer - uhr), ueber]
	for x in its.duplicate():
		_weg(x)
	_hud_weg()
	_tafel("")
	ui.show_hud(false)
	g.control_lock = true
	pk["Kessel"] = clampi(35 - ueber * 5, 0, 35)
	await ui.fade(1.0, 0.3)
	for q in _kessel:
		(q.d as CPUParticles3D).emitting = false
	_vorn()
	g.filch.yaw = PI / 2
	g.cine_begin()
	g.cine_shot(_w(Vector3(105.1, 1.6, -13.0)), _w(Vector3(106.9, 0.95, -15.4)), 48.0)
	await ui.fade(0.0, 0.4)
	if ueber <= 2:
		await _sag([["bea", "Mr. Filch! Es ist SEIFE geworden! Echte Seife!"], ["filch", "Zeig her. … Kernseife. Mit einem Hauch Kröte."], ["filch", "Das ist … das ist GUTE Seife."], ["erzaehler", "Sechs Kinder hatten in fünf Monaten Zaubertränke noch nie etwas Brauchbares gebraut. Bea weinte ein bisschen. Vom Dampf."]])
	else:
		await _sag([["oskar", "Meine Augenbrauen sind wieder weg."], ["filch", "Aber guck mal, wie SAUBER der Tisch jetzt ist."], ["oskar", "… Stimmt."], ["erzaehler", "Unter dem Schaum war zum ersten Mal seit 1912 die Maserung zu sehen."]])
	await ui.fade(1.0, 0.4)
	g.cine_end()
	for d in dinge:
		if is_instance_valid(d):
			d.queue_free()
	dinge.clear()
	_kessel.clear()

func _kessel_zeit(q: Dictionary, dt: float) -> void:
	var n: Npc = sitz[q.e[0]].n
	if q.aus:
		n.rig.idle_type = "arms"
		return
	q.t += dt * q.v * lerpf(0.75, 1.25, minf(1.0, uhr / 60.0)) * g.schwer(0.8, 1.15)
	var h: float = clampf(q.t / 100.0, 0.0, 1.0)
	var f := Color(0.42, 0.62, 0.48).lerp(Color(0.85, 0.66, 0.16), smoothstep(0.35, 0.6, h)).lerp(Color(0.90, 0.14, 0.05), smoothstep(0.7, 0.9, h))
	(q.m as StandardMaterial3D).albedo_color = f
	(q.m as StandardMaterial3D).emission = f * (0.15 + h * 0.5)
	(q.b as Node3D).position.y = (q.k as Node3D).position.y + smoothstep(0.5, 1.0, h) * 0.035 + sin(q.t * 0.9) * 0.004 * h
	var d: CPUParticles3D = q.d
	d.emitting = q.t >= 45.0
	d.color = Color(0.85, 0.85, 0.85) if q.t < 80.0 else Color(1.0, 0.45, 0.30)
	d.speed_scale = 1.0 if q.t < 80.0 else 2.0
	var lm := 2 if q.t >= 80.0 else (1 if q.t >= 45.0 else 0)
	if lm != q.lm:
		q.lm = lm
		if lm == 1:
			n.say_bubble(["Mr. Filch, es blubbert!", "Soll das RAUCHEN?", "Meins guckt mich an."][randi() % 3], 1.8)
		elif lm == 2:
			n.say_bubble(["MR. FILCH!!!", "ES WIRD ROT! ES WIRD ROT!", "HILFEEE!"][randi() % 3], 2.0)
			g.audio.play("zischen", -10.0, 1.2)
	n.rig.idle_type = ["listen", "look", "talk"][lm]
	if q.t >= 100.0:
		q.aus = true
		ueber += 1
		laerm = minf(100.0, laerm + 25.0)
		g.audio.play("splat", -4.0, 0.7)
		n.say_bubble("(platsch)", 1.5)
		d.emitting = false
		var s := _lache(Color(0.62, 0.72, 0.70), Vector3((q.k as Node3D).global_position.x - 0.1, Y0 + 0.014, (q.k as Node3D).global_position.z + 0.15), 0.62)
		q.l = s

func _ruehren(q: Dictionary, rest: float) -> void:
	q.t = rest
	q.lm = 0
	g.audio.play("mop", -12.0, 1.5)

func _aufwischen(q: Dictionary) -> void:
	q.aus = false
	q.t = 0.0
	q.lm = 0
	if q.l != null and is_instance_valid(q.l):
		dinge.erase(q.l)
		q.l.queue_free()
	q.l = null
	g.audio.play("mop", -6.0)

# ---------------------------------------------------------------- Dritte Stunde: Umbridge fragt
func _fragestunde() -> void:
	var ui: GameUI = g.ui
	await ui.show_card("Dritte Stunde", "Unterrichtsbesuch", "Hem, hem.", 2.6 if not schnell else 0.1)
	tafel3.text = REGELN
	_vorn()
	g.filch.yaw = PI / 2
	var um := _wer("umbridge", "g_umbridge", _w(Vector3(111.6, 0, -14.6)), -PI / 2, "Dolores Umbridge")
	um.manual = true
	um.ground = Callable()
	um.set_solid(false)
	um.rig.idle_type = "schreiben"
	g.cine_begin()
	g.cine_shot(_w(Vector3(108.6, 1.65, -13.6)), _w(Vector3(111.6, 1.1, -14.7)), 40.0)
	await ui.fade(0.0, 0.5)
	await _sag([["umbridge", "Hem, hem. Lassen Sie sich nicht stören, … PROFESSOR Filch. Ich sitze nur hier und notiere."], ["filch", "Frau Großinquisitorin! Ich, äh … SETZEN! STEHEN! SETZEN!"], ["erzaehler", "Jede Antwort zählt doppelt: einmal auf ihrem Klemmbrett. Und einmal in sechs kleinen Gesichtern."]])
	brett = 5
	klasse = 5
	_anzeige("Klemmbrett", Color(0.95, 0.50, 0.70), "Klasse", Color(0.95, 0.80, 0.35))
	_z.text = "Beide brauchst du heute noch."
	for f in STUNDE:
		_b_a.value = clampf(brett * 4.0, 0.0, 100.0)
		_b_c.value = clampf(klasse * 4.0, 0.0, 100.0)
		var wer: String = f[0][0]
		if wer == "umbridge":
			g.cine_shot(_w(Vector3(109.6, 1.55, -13.9)), _w(Vector3(111.6, 1.22, -14.6)), 34.0)
		else:
			var p: Vector3 = sitz[wer].pos
			g.cine_shot(p + Vector3(-1.9, 1.35, 0.7), p + Vector3(0, 1.0, 0), 36.0)
		await _sag([f[0]])
		g.cine_shot(_w(Vector3(105.0, 1.65, -15.4)), _w(Vector3(103.0, 1.55, -14.4)), 40.0)
		var reih := [0, 1, 2]
		reih.shuffle()
		var c: int
		if auto:
			c = reih.find(_beste(f[1])) if randf() > fehler else randi() % 3
			await _warte(0.2)
		else:
			c = await g.choose("Was sagt Professor Filch?", reih.map(func(i): return f[1][i][0]), "", false)
			g.control_lock = false
			g.control_lock = true
		var w: Array = f[1][reih[clampi(c, 0, 2)]]
		brett = clampi(brett + int(w[1]), 0, 25)
		klasse = clampi(klasse + int(w[2]), 0, 25)
		_b_a.value = clampf(brett * 4.0, 0.0, 100.0)
		_b_c.value = clampf(klasse * 4.0, 0.0, 100.0)
		await _sag([["filch", String(w[0]).trim_prefix("„").trim_suffix("“")], w[3]])
	pk["Unterricht"] = clampi(int(round((mini(brett, 15) + mini(klasse, 20)) * 30.0 / 32.0)), 0, 30)
	_hud_weg()
	g.cine_shot(_w(Vector3(108.6, 1.65, -13.6)), _w(Vector3(111.6, 1.1, -14.7)), 40.0)
	await _sag([["umbridge", "Mein Urteil, Mr. Filch. Methode: keine. Fachwissen: Putzmittel. Zauberei: null."], ["umbridge", "Kurz: der ordentlichste Unterricht, den ich in diesem Schloss gesehen habe. Ich könnte Ihnen eine feste STELLE anbieten. Mit Titel. Und Peitsche."]])
	fakt = await g.choose("Professor Argus Filch. Mit Schild an der Tür.", ["„… Mit PEITSCHE?“ (Er denkt sehr lange nach.)", "„Wer macht dann die KLOS?“", "„Da müsst ich ja jeden Tag mit denen REDEN.“"], "Er hat fünfundzwanzig Jahre auf so einen Satz gewartet.", false)
	g.control_lock = true
	match fakt:
		0: await _sag([["erzaehler", "Er dachte so lange nach, dass es zur Pause klingelte. In der ersten Reihe schob jemand ganz langsam einen Apfel über den Tisch. Poliert."], ["filch", "… Nein. Ich glaub, nein. Den Apfel nehm ich."]])
		1: await _sag([["umbridge", "Dafür findet sich jemand."], ["filch", "JEMAND? Jemand?! Haben Sie die KLOS gesehen, wenn JEMAND die macht?!"], ["umbridge", "… Ich verstehe."]])
		_: await _sag([["umbridge", "Das ist das erste vernünftige Argument gegen den Lehrerberuf, das ich je gehört habe."], ["tilly", "Wir könnten auch weniger reden, Mr. Filch."], ["filch", "Das sagt ihr JETZT."]])
	await ui.fade(1.0, 0.4)
	um.queue_free()
	leute.erase("umbridge")
	g.cine_end()

func _beste(a: Array) -> int:
	var b := 0
	for i in a.size():
		if a[i][1] + a[i][2] > a[b][1] + a[b][2]:
			b = i
	return b

# ---------------------------------------------------------------- Schulschluss
func _schluss() -> void:
	var ui: GameUI = g.ui
	tafel3.text = REGELN
	_vorn()
	g.place_actor(g.filch, _w(Vector3(111.2, 0.05, -11.6)), PI / 2 + 0.3)
	g.place_actor(g.cat, _w(Vector3(110.6, 0.05, -11.2)), PI / 2)
	var i := 0
	for k in sitz:
		var n: Npc = sitz[k].n
		n.rig.sit = 0.0
		n.rig.idle_type = ""
		n.manual = false
		n.global_position = _w(Vector3(112.7, 0, -12.2 - i * 0.85))
		n.yaw = 0.0
		n.base_yaw = 0.0
		i += 1
	g.cine_begin()
	g.cine_shot(_w(Vector3(109.7, 1.7, -14.7)), _w(Vector3(112.4, 0.95, -11.4)), 50.0)
	await ui.fade(0.0, 0.6)
	await _sag([["filch", "So. Ende. RAUS mit euch."], ["erzaehler", "Und dann geschah etwas, das in Hogwarts seit der Gründung nicht vorgekommen war."]])
	for k in sitz:
		var n: Npc = sitz[k].n
		n.go([_w(Vector3(112.7, 0, -11.0))], 1.4)
		g.audio.play("mop", -14.0, 1.9)
		await _warte(0.5)
	await _sag([["erzaehler", "Tilly trat sich die Füße ab. Dann Oskar. Dann alle. Links UND rechts. Ohne dass jemand gebrüllt hatte."], ["filch", "…"], ["filch", "Da ist … STAUB. In diesem Zimmer. Mrs. Norris, siehst du das, hier ist überall STAUB."]])
	await ui.fade(1.0, 0.5)
	for k in sitz:
		(sitz[k].n as Npc).visible = false
	_vorn()
	g.filch.yaw = 1.1
	var mg := _wer("mcgonagall", "g_mcgonagall", _w(Vector3(104.4, 0.16, -13.5)), -2.2, "Professor McGonagall")
	mg.manual = true
	mg.ground = Callable()
	mg.set_solid(false)
	mg.rig.idle_type = "talk"
	g.cine_shot(_w(Vector3(106.0, 1.7, -16.1)), _w(Vector3(103.75, 1.32, -13.95)), 44.0)
	await ui.show_card("Am nächsten Morgen", "Hausaufgaben", "Thema: Was ich gestern gelernt habe.", 2.8 if not schnell else 0.1)
	await ui.fade(0.0, 0.4)
	await _sag([["mcgonagall", "Ich habe hier sechs Aufsätze, Mr. Filch. ‚Was ich gestern gelernt habe.‘ Darf ich?"], ["mcgonagall", "‚Essig löst Kalk. Freundlichkeit löst nichts, aber man kann es ja mal versuchen. Tilly B.‘"], ["mcgonagall", "‚Professor Filch hat uns angebrüllt, aber immer erst, NACHDEM er gewartet hat, bis wir fertig waren mit Weinen. Ben K.‘"],
		["mcgonagall", "‚Ich will später auch Hausmeister werden. Oder Drache. Oskar.‘"], ["filch", "…"], ["mcgonagall", "Ich gebe normalerweise keine Noten für Vertretungen."], ["erzaehler", "Sie legte einen Zettel auf das Pult. Darauf stand, in sehr gerader Schrift: ‚Erwartungen übertroffen.‘"],
		["filch", "Der hängt jetzt SCHIEF. Den … den muss ich einrahmen. Damit er gerade hängt."]])
	await ui.fade(1.0, 0.7)
	g.cine_end()

# ---------------------------------------------------------------- Zeugnis
func punkte() -> int:
	var s := 0
	for k in pk:
		s += int(pk[k])
	return clampi(s, 0, 100)

func _ende() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	ui.show_hud(false)
	ui.set_objective("")
	am_ende = true
	var p := punkte()
	g.erfolge.gib("vertretung", true)
	if p >= 85:
		g.erfolge.gib("vertretung_punkte", true)
	if ueber == 0 and pk.has("Kessel"):
		g.erfolge.gib("vertretung_seife", true)
	if umsonst == 0 and erw >= 10:
		g.erfolge.gib("vertretung_augen", true)
	var pd: Dictionary = g._progress()
	var best := maxi(p, int(pd.get("vertretung", 0)))
	pd["vertretung"] = best
	g._store_progress(pd)
	Tagesheft.melden(g, "vertretung", p)
	if g.dev_mode != "":
		print("DEV: Vertretung %d Punkte %s, Text %d/%d, erwischt %d/%d, umsonst %d, toben %d, über %d, Brett %d, Klasse %d" % [p, pk, int(text_n), REGELN.length(), erw, ganz, umsonst, toben, ueber, brett, klasse])
	var info := ""
	for k in pk:
		info += "%s: [b]%d[/b]   " % [k, pk[k]]
	info += "\n\nZeugnis für Professor Filch: [i]„%s“[/i]\nBeste Vertretung bisher: %d von 100" % [["Troll.", "Annehmbar. Alle leben noch.", "Erwartungen übertroffen.", "Ohnegleichen. Bitte nie wieder."][clampi(int(p / 25.0), 0, 3)], best]
	if g.dev_mode == "":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	ui.fade(0.0, 0.3)
	var c: int = await g.choose("Vertretungsstunde: %d von 100" % p, ["Noch ein Schultag", "Hauptmenü"], info, false)
	g.control_lock = true
	am_ende = false
	if c == 1:
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
	await ui.fade(1.0, 0.3)
