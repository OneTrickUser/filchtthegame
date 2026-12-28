# Kapitel 4 – Sommer: Prüfungswoche (Ruhe im Schloss), Spickzettel-Jagd in der Großen Halle, der verbotene Korridor
# mit Fluffy, die Verhandlung um Mrs. Norris und der letzte Zug. Erbt die Helfer (Tag/Nacht, Figuren, Schlafen) von Kapitel 3.
class_name Chapter4
extends Chapter3

const SCHRITTE := ["Ruhe bitte!", "Spickzettel", "Der verbotene Korridor", "Das Urteil", "Der letzte Zug", "Sommerferien", "Freies Frühjahr"]
const PRUEFLINGE := ["s0", "g_ron", "s1", "g_hermine", "s2", "g_neville", "g_harry", "s3", "g_draco", "s4", "fred", "s5", "george", "g_cho", "s6", "g_cedric", "s7", "g_luna", "percy", "g_ginny"]

var hall: GreatHall
var kammer: Verboten
var kammer_offen := false
var tuer3: Dictionary              # Tür im dritten Stock
var w: Dictionary                 # = g.ruf.wege (wird gespeichert)

func run(start := 0) -> void:
	_welt()
	g.ui.set_money(g.sickel, true)
	var steps := [step_ruhe, step_spicken, step_fluffy, step_urteil, step_zug, step_ferien]
	if start >= FRUEHLING:           # zwischen Weihnachten und den Prüfungen: das freie Herzstück von Jahr 1
		g.write_save(4, FRUEHLING)
		await step_fruehling()
		g.ui.set_objective("")
		start = 0
	for i in range(start, steps.size()):
		g.write_save(4, i)
		await steps[i].call(i == start)
		g.ui.set_objective("")

const FRUEHLING := 6
# ================================================================ Freies Frühjahr: Schloss erkunden, Nebenjobs, Rettung vorbereiten
func step_fruehling() -> void:
	var ui: GameUI = g.ui
	if g.dev_mode != "" and not OS.has_environment("FRUEHLING"):
		return
	_day()
	g.control_lock = true
	ui.show_hud(false)
	await ui.fade(1.0, 0.01)
	fresh_place(Vector3(0.6, Y0, -62.2), PI)
	g.frei_phase = true
	g.freeroam.refresh_day()
	if not w.get("fruehling", false):
		ui.show_hud(false)
		await ui.fade(1.0, 0.01)
		await ui.show_card("Kapitel 4", "Ein langes Frühjahr", "März. Der Schnee ist weg, die Prüfungen sind weit, und das Schloss hat tausend Winkel.\nFilch hat zu allen den Schlüssel. Fast.", 4.2)
		ui.hide_card()
		ui.fade(0.0, 1.0)
		ui.show_hud(true)
		await g.say([
			["filch", "Im Juni ist die Verhandlung, meine Süße. Bis dahin brauchen wir Tränke, Beweise und Leute, die uns mögen."],
			["norris", "Mrau."],
			["filch", "Ja. Das mit den Leuten wird schwer."],
			["filch", "Und das Schloss wird auch nicht von allein sauber. Ich hab mir alles aufgeschrieben."]])
		w["fruehling"] = true
		g.autosave()
		ui.tip("Du hast jetzt [b]freie Zeit[/b]. Alle Aufgaben stehen im Notizbuch ([b]%s[/b]): eine anklicken und [b]Verfolgen[/b] wählen, dann zeigt dir ein Pfeil den Weg." % g.settings.name_von("journal"), 10.0)
	ui.show_hud(true)
	g.control_lock = false
	var los := { "v": false }
	var it: Dictionary = g.add_interact({ "pos": Vector3(-1.0, Y0, -62.8), "r": 1.3, "who": "filch", "label": "Kalender umblättern (weiter zu den Prüfungen)", "extra": true, "immer": true, "on_done": func():
		var c: int = await g.choose("Bis Juni vorblättern?", ["Ja, die Prüfungen können kommen", "Nein, ich habe noch zu tun"], "Danach geht die Geschichte weiter.\n[b]Rettungspunkte:[/b] %d von %d   ·   [b]Tränke für den Schulrat:[/b] %d von 3" % [int(g.ruf.rettung), Ruf.RESCUE_GOAL, int(g.items.get("trank_schulrat", 0))], true)
		if c == 0:
			los.v = true })
	await g.wait_until(func(): return los.v)
	g.remove_interact(it)
	g.frei_phase = false
	g.freeroam.refresh_day()

# Schloss, Annex, Ländereien (ohne Schnee), offene Welt
var winter := false           # freies Spiel im echten Winter: Schnee

func _welt() -> void:
	castle = g.castle
	winter = Jahreszeit.winter(g)
	if winter:
		castle.winter()
	w = g.ruf.wege
	annex = Annex.new()
	g.lnode(annex)
	annex.build(g)
	annex.build_library()
	annex.fill_shelf(g.conf)
	annex.castle_door_meshes()
	annex.make_doors(func(): return true, func(): return true)
	kammer = Verboten.new()
	g.lnode(kammer)
	kammer.setup(g, annex)
	tuer3 = annex.add_door(Vector3(28.0, Y0 + 15.0, 23.0), "Dritter Stock (verboten)", Verboten.TUER + Vector3(0, 0, 0.6), 0.0, func(): return kammer_offen or (int(g.chapter) >= 5 and g.story_done))
	tuer3.locked_msg = "„Betreten verboten – auf Anordnung des Schulleiters.“ Dahinter schnarcht etwas. Etwas Großes." if int(g.chapter) < 5 else "Fluffy ist ausgezogen, aber die Falltür steht noch offen. Darum kümmere ich mich später."
	annex.add_door(Verboten.TUER, "Raus hier", Verboten.AUSSEN, PI)
	var tun := Tunnels.new()
	g.lnode(tun)
	tun.setup(g, true)
	g.castle.geflickte_ruestung(g)
	Jahreszeit.schmuecken(g, annex)
	g.grounds = Grounds.new()
	g.lnode(g.grounds)
	g.grounds.build(g, winter)
	annex.add_door(HOF_DOOR, "Hinaus auf die Ländereien", Grounds.ENTRY, 0.0)
	annex.add_door(Vector3(0.0, Grounds.Y, -40.5), "Ins Schloss (Hof)", HOF_DOOR + Vector3(0, 0, -1.2), PI)
	annex.sign_text("Zu den Ländereien", HOF_DOOR + Vector3(0, 3.1 - Y0, 0.3), PI, 44)
	g.freeroam = FreeRoam.new()
	g.lnode(g.freeroam)
	g.freeroam.setup(g, annex, g.grounds)
	if winter:
		snow = SnowFall.new()
		snow.g = g
		snow.an = annex
		g.lnode(snow)
		for f in [[g.filch, false], [g.cat, true]]:
			g.lnode(Schneespur.new(g, f[0], f[1], im_schnee))
	Jahreszeit.hinweis(g)

func _day() -> void:
	super._day()
	g._set_sky("tag")
	g.audio.birds = not winter

func _night() -> void:
	super._night()

static func balken(v: float, n := 14) -> String:
	var k := clampi(roundi(v * n), 0, n)
	return "█".repeat(k) + "░".repeat(n - k)

func _frisch(p: Vector3, yaw: float) -> void:      # Einstieg direkt in diesen Schritt (Levelauswahl, Laden)
	g.control_lock = true
	await g.ui.fade(1.0, 0.01)
	_day()
	fresh_place(p, yaw)
	g.control_lock = false

func _zu_mcgonagall(text: String, frage := "Zu McGonagall gehen", p := Vector3(-1.5, 0, -41.0), yaw := 0.0) -> void:
	var mg := npc("g_mcgonagall", p, yaw)
	var da := { "v": false }
	g.ui.set_objective(text)
	var mk = g.add_marker(func(): return p if annex.zone_of(p) == zone() else Klassen.TOR, 2.5)
	var it: Dictionary = g.add_interact({ "pos": p, "r": 2.0, "label": frage, "on_done": func(): da.v = true })
	g.skip_fn = func(): da.v = true
	await g.wait_until(func(): return da.v)
	g.skip_fn = Callable()
	g.remove_interact(it)
	g.remove_marker(mk)
	g.ui.set_objective("")
	mg.face_point(g.filch.global_position)
	mg.set_meta("mg", true)
	_mg = mg

var _mg: Npc

func _mg_weg() -> void:
	if is_instance_valid(_mg):
		g.geht(_mg)
	_mg = null

# ================================================================ 0: Ruhe bitte!
var laerm := 0.0
var quellen: Array = []
var nachsicht := 1.0            # nach jedem Fehlversuch wird es etwas leichter

func step_ruhe(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	_day()
	g.control_lock = true
	ui.show_hud(false)
	await ui.fade(1.0, 0.01)
	g.place_actor(g.filch, Vector3(0.6, Y0, -62.2), PI)
	g.place_actor(g.cat, Vector3(1.4, Y0, -61.0), PI * 0.8)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	annex._update_zone()
	await ui.show_card("" if w.get("fruehling", false) else "Kapitel 4", "Prüfungen", "Juni. Die Sonne scheint, der See glitzert, und niemand darf raus.\nDer schönste Monat des Jahres.", 3.8)
	ui.fade(0.0, 1.2)
	ui.show_hud(true)
	await g.say([
		["filch", "Hörst du das, meine Süße? Nichts. Kein Knallen, kein Kichern. Sie haben ANGST. Alle. Vor Papier."],
		["norris", "Mrrr."],
		["filch", "Prüfungswoche. Einmal im Jahr leiden die genauso wie ich. Das sollte man genießen."],
	])
	await _zu_mcgonagall("Professor McGonagall wartet bei den [b]Klassenzimmern[/b] (Tür im Korridor, gegenüber der Kerkertreppe).", "Zu McGonagall gehen", Klassen.PRUEF, PI / 2)
	await g.say([
		["mcgonagall", "Argus. Hinter dieser Tür schreiben die Fünftklässler gerade Zaubertränke. Man hört dort jedes Wort aus dem Flur."],
		["mcgonagall", "Ich brauche anderthalb Stunden Ruhe. RUHE, Argus. Kein Kichern, kein Quietschen, kein Peeves."],
		["filch", "Ich soll dafür sorgen, dass keiner Spaß hat?"],
		["mcgonagall", "So könnte man es sagen."],
		["filch", "Professor. Darauf bereite ich mich seit fünfundzwanzig Jahren vor."],
	])
	annex.tuer_rein(annex.klassentueren["Zaubertränke"], _mg)
	_mg = null
	annex.sperre = "Erst wenn die Prüfung vorbei ist."
	ui.tip("Jede Lärmquelle macht den Balken um ein festes Stück voller. Stell sie ab ([b]E[/b]), dann ist ihr Stück [b]sofort weg[/b]. Erst wenn der Balken ein paar Sekunden [b]ganz voll[/b] bleibt, kommt McGonagall raus. Beim dritten Mal ist Schluss. Auch [b]Mrs. Norris[/b] kann fauchen.", 12.0)
	var fertig := false
	while not fertig:
		fertig = await _ruhe_runde()
	annex.sperre = ""
	await g.say([
		["mcgonagall", "Neunzig Minuten. Man konnte die Federn kratzen hören. Und einen Schüler weinen. Vorbildlich, Argus."],
		["filch", "Das Weinen war das Schönste."],
	])
	g.add_ansehen(5.0, "Prüfungsruhe")
	g.add_sickel(8, "Ruhezulage")

# Lärm = Summe fester Werte je Quelle (nichts steigt oder sinkt von allein)
const LAUT := { "kichern": 0.30, "ruestung": 0.35, "heuler": 0.40, "renner": 0.30, "peeves": 0.45 }
const LAUT_RENNEN := 0.15
const GEDULD := 5.0             # so lange darf der Balken voll sein

func _ruhe_runde() -> bool:
	quellen.clear()
	var rest := 90.0 if g.dev_mode == "" else 40.0
	var dauer := rest
	var naechste := 1.5
	var nr := 0
	var voll := 0.0
	var mahnung := 0
	var ok := { "v": 0 }
	g.skip_fn = func(): ok.v = 1
	while rest > 0.0 and ok.v == 0:
		var dt: float = g.get_process_delta_time()
		if g.state == "play" and not g.control_lock:
			rest -= dt
			naechste -= dt
			if quellen.is_empty():
				naechste = minf(naechste, 2.5)
			if naechste <= 0.0 and quellen.size() < 4:
				naechste = lerpf(11.0, 7.5, clampf(1.0 - rest / dauer, 0.0, 1.0)) / nachsicht
				_quelle(nr)
				nr += 1
			var ziel := 0.0
			for q in quellen.duplicate():
				ziel += float(q.laut)
				_quelle_tick(q, dt)
			if g.filch.speed > 3.2:
				ziel += LAUT_RENNEN
			laerm = ziel
			voll = voll + dt if laerm >= 1.0 else 0.0
			if voll >= GEDULD:
				voll = 0.0
				mahnung += 1
				g.audio.play("fail", -4.0)
				if mahnung >= 3:
					ok.v = -1
				else:
					await _mahnung(mahnung)
		g.ui.messer("Lärm", laerm, GameUI.ampel(laerm))
		var z := "[b]RUHE![/b]  Noch %d Minuten Prüfung  ·  Ermahnungen: %d/3" % [int(ceil(rest)), mahnung]
		if laerm >= 1.0:
			z += "\n[color=#c0392b][b]ZU LAUT! McGonagall kommt in %d …[/b][/color]" % int(ceil(GEDULD - voll))
		elif not quellen.is_empty():
			z += "\n[font_size=16]%s[/font_size]" % ", ".join(quellen.map(func(q): return "%s +%d" % [{ "kichern": "Kichern", "ruestung": "Rüstung", "heuler": "Heuler", "renner": "Renner", "peeves": "Peeves" }[q.art], roundi(float(q.laut) * 100.0)]))
		g.ui.set_objective(z)
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	g.ui.messer_weg()
	for q in quellen.duplicate():
		_quelle_weg(q)
	g.ui.set_objective("")
	if ok.v == -1:
		nachsicht *= 0.75
		g.add_ansehen(-3.0, "Lärm während der Prüfung")
		await g.say([
			["mcgonagall", "ARGUS! Ein Schüler hat vor Schreck seinen Kessel gegessen! Das Ganze von vorn!"],
			["filch", "Den Kessel?"], ["mcgonagall", "Den INHALT, Argus."],
		])
		return false
	g.audio.play("success")
	return true

# McGonagall streckt den Kopf aus der Prüfung: danach ist kurz Ruhe
func _mahnung(n: int) -> void:
	var weg: Array = quellen.duplicate()
	weg.sort_custom(func(a, b): return a.laut > b.laut)
	var mg := npc("g_mcgonagall", Klassen.PRUEF, 0.0)
	var tuer: Node3D = annex.klassentueren["Zaubertränke"]
	annex.tuer_raus(tuer, mg, [], 1.6)
	await g.wait(1.0)
	g.bubble(mg, ["ARGUS! RUHE!", "Das war die ZWEITE Ermahnung!"][n - 1], 2.6, 2.3)
	for q in weg.slice(0, 2):           # vor ihr haben sie Respekt
		_quelle_weg(q)
	g.get_tree().create_timer(2.6).timeout.connect(func(): if is_instance_valid(mg): annex.tuer_rein(tuer, mg))

# Aus diesen Klassenzimmern kommen die Störer; sie bleiben im Flur stehen
const RUHE_ORTE := [Vector3(280.6, Y0, 3.4), Vector3(277.4, Y0, 11.2), Vector3(277.0, Y0, -4.4), Vector3(280.8, Y0, -8.6), Vector3(277.2, Y0, -15.6), Vector3(280.6, Y0, -19.2), Vector3(278.4, Y0, -26.4), Vector3(290.0, Y0, -24.4)]
const RUHE_TUER := ["Verwandlung", "Zauberkunst", "Geschichte der Zauberei", "Verteidigung gegen die dunklen Künste"]

func _naechste_tuer(p: Vector3) -> Node3D:
	var best: Node3D = null
	for k in RUHE_TUER:
		var tu: Node3D = annex.klassentueren[k]
		if best == null or tu.global_position.distance_to(p) < best.global_position.distance_to(p):
			best = tu
	return best

const KICHERN := ["Hihihihi!", "Hahaha! Nein! HAHAHA!", "Und dann ist er in den Kessel GEFALLEN!", "Pruuuust!", "Du hast da Tinte an der Nase! HIHI!"]
const STILL := ["Tschuldigung …", "Wir sind schon still!", "Ups.", "*schluck*", "… (leise) Hihi."]

func _quelle(nr: int) -> void:
	var art: String = ["kichern", "ruestung", "heuler", "renner", "kichern", "peeves", "heuler", "ruestung"][nr % 8]
	var frei: Array = RUHE_ORTE.filter(func(o): return quellen.all(func(q): return (q.ort as Vector3).distance_to(o) > 4.0) and g.active.global_position.distance_to(o) > 5.0)
	if frei.is_empty():
		return
	# nicht zu weit weg: das nächste Geräusch muss zu schaffen sein, ohne quer durchs ganze Schloss zu müssen
	frei.sort_custom(func(a, b): return g.active.global_position.distance_to(a) < g.active.global_position.distance_to(b))
	var p: Vector3 = frei.slice(0, 4).pick_random()
	var q := { "art": art, "ort": p, "knoten": [], "laut": LAUT[art], "t": randf() * 2.0, "treffer": 0, "it": null, "mk": null }
	var pos: Variant = p
	var h := 2.4
	var o := { "r": 2.0, "who": "any", "extra": true }
	match art:
		"kichern":
			for i in 2:
				var n := npc("s%d" % ((nr * 3 + i * 5) % 8), p, PI / 2 - i * PI, "student")
				n.look_target = null
				n.rig.idle_type = "talk"
				q.knoten.append(n)
			_kommen(q, _naechste_tuer(p), p)
			pos = func(): return q.knoten[0].global_position if is_instance_valid(q.knoten[0]) else p
			o.label = func(): return "Fauchen" if g.active == g.cat else "„PSSSST!“"
		"ruestung":
			var freie: Array = annex.klassenruestung.filter(func(x): return quellen.all(func(z): return z.get("ruestung") != x))
			if freie.is_empty():
				return
			freie.sort_custom(func(x, y): return g.active.global_position.distance_to(x.global_position) < g.active.global_position.distance_to(y.global_position))
			var ru: Node3D = freie[0]
			q["ruestung"] = ru
			q["ru_yaw"] = ru.rotation.y
			q.ort = ru.global_position + Vector3(sin(ru.rotation.y), 0, cos(ru.rotation.y)) * 0.95
			pos = q.ort
			o.merge({ "label": "Klappernde Rüstung ölen", "hold": 1.1, "sound": "clank", "anim": "tinker", "who": "filch" }, true)
		"heuler":
			var b := Node3D.new()
			g.lnode(b)
			b.global_position = p + Vector3(0, 1.25, 0)
			var br := HdProps.make("Brief", Vector3.ZERO, 0.0, { "scale": 1.6 })
			br.material_override = HdProps.material("Siegel") if HdProps.MAT.has("Siegel") else null
			b.add_child(br)
			var l := OmniLight3D.new()
			l.light_color = Color(1.0, 0.25, 0.1)
			l.light_energy = 1.6
			l.omni_range = 3.0
			b.add_child(l)
			q.knoten.append(b)
			o.label = "Heuler zerreißen"
			h = 2.0
		"renner":
			var ziel := Vector3(278.0, Y0, p.z + (9.0 if p.z < -8.0 else -9.0))
			var n := npc("s%d" % ((nr * 5 + 2) % 8), p, 0.0, "student")
			n.look_target = null
			q.knoten.append(n)
			q.weg = [p, ziel]
			_kommen(q, _naechste_tuer(p), ziel, 3.4)
			pos = func(): return n.global_position if is_instance_valid(n) else p
			o.label = "„NICHT RENNEN!“"
		"peeves":
			var pv := Peeves.new()
			g.lnode(pv)
			pv.scale = Vector3.ONE * 1.2
			pv.global_position = p + Vector3(0, 0.7, 0)
			pv.look_at_target = g.filch
			q.knoten.append(pv)
			q.treffer = 1
			pos = func(): return Vector3(pv.global_position.x, Y0, pv.global_position.z) if is_instance_valid(pv) else p
			o.label = "Peeves verscheuchen"
			o.r = 2.4
	o.pos = pos
	o.on_done = func(): _quelle_aus(q)
	q.o = o
	q.it = g.add_interact(o)
	q.mk = g.add_marker(pos, h)
	quellen.append(q)
	g.audio.play({ "kichern": "cackle", "ruestung": "clank", "heuler": "alert", "renner": "step0", "peeves": "cackle" }[art], -8.0)

# durch die Klassentür auf den Flur (statt aus dem Nichts)
func _kommen(q: Dictionary, tuer: Node3D, ziel: Vector3, v := 1.9) -> void:
	for i in q.knoten.size():
		var n: Npc = q.knoten[i]
		n.visible = false
		if i > 0:
			await g.wait(0.45)
		if not is_instance_valid(n) or not is_instance_valid(tuer):
			return
		annex.tuer_raus(tuer, n, [ziel + Vector3(-0.45 + i * 0.9, 0, 0) if q.knoten.size() > 1 else ziel], v)

func _quelle_tick(q: Dictionary, dt: float) -> void:
	q.t -= dt
	if q.art == "ruestung" and is_instance_valid(q.ruestung):       # zittert und scheppert
		(q.ruestung as Node3D).rotation = Vector3(0.02 * sin(g.t * 29.0), q.ru_yaw + 0.03 * sin(g.t * 23.0), 0.025 * sin(g.t * 34.0))
	if q.art == "kichern" and is_instance_valid(q.knoten[0]) and is_instance_valid(q.knoten[1]):
		for i in 2:
			if (q.knoten[i] as Npc).visible and (q.knoten[i] as Npc).arrived():
				(q.knoten[i] as Npc).face_point((q.knoten[1 - i] as Npc).global_position)
	if q.art == "heuler" and is_instance_valid(q.knoten[0]):
		var b: Node3D = q.knoten[0]
		b.rotation = Vector3(0.3 * sin(g.t * 31.0), g.t * 1.5, 0.25 * sin(g.t * 37.0))
	if q.t > 0.0:
		return
	q.t = randf_range(2.2, 3.4)
	match q.art:
		"kichern":
			var n: Npc = q.knoten.pick_random()
			if is_instance_valid(n):
				n.say_bubble(KICHERN.pick_random(), 1.8)
			g.audio.play("cackle", -16.0, 1.5)
		"ruestung":
			g.audio.play("clank", -9.0, randf_range(0.8, 1.2))
			g.cam_shake = maxf(g.cam_shake, 0.05)
		"heuler":
			g.bubble(q.knoten[0], ["WIE KANNST DU ES WAGEN!", "DEINE MUTTER UND ICH SIND ENTTÄUSCHT!", "NOCH EINE FÜNF UND DU KOMMST NACH HAUSE!", "UND PUTZ DIR DIE ZÄHNE!"].pick_random(), 1.8, 0.5)
			g.audio.play("alert", -8.0, 0.55)
		"renner":
			var n: Npc = q.knoten[0]
			if is_instance_valid(n) and n.arrived():
				q.weg.reverse()
				n.go([q.weg[1]], 3.4)
			g.audio.play("step1", -4.0, 1.2)
		"peeves":
			g.bubble(q.knoten[0], ["TRÖÖÖT!", "PRÜFUNG! PRÜFUNG! ALLE FALLEN DURCH!", "Bumm! Tschak! Bumm-tschak!", "FILCHI! FILCHI! FILCHI!"].pick_random(), 1.8, 2.3)
			g.audio.play("clank", -8.0, 1.5)

func _quelle_aus(q: Dictionary) -> void:
	if not quellen.has(q):
		return
	if g.active == g.cat:
		g.audio.play("meow", 0.0, 0.55)
	match q.art:
		"kichern", "renner":
			var n: Npc = q.knoten[0]
			if is_instance_valid(n):
				g.bubble(n, STILL.pick_random(), 1.6, 2.1)
			g.ruf.nudge("schueler", -0.3)
		"heuler":
			g.audio.play("paper", 0.0, 0.8)
		"peeves":
			if int(q.treffer) > 0:       # einmal ausweichen
				q.treffer = 0
				var pv: Node3D = q.knoten[0]
				var ziel: Vector3 = RUHE_ORTE.filter(func(o): return o.distance_to(pv.global_position) > 7.0).pick_random()
				g.audio.play("cackle", -4.0)
				g.bubble(pv, "Daneben, Filchi!", 1.6, 2.3)
				var tw := pv.create_tween()
				tw.tween_property(pv, "global_position", ziel + Vector3(0, 0.7, 0), 1.3).set_trans(Tween.TRANS_SINE)
				q.it = g.add_interact(q.o)
				return
			g.bubble(g.filch, "RAUS! Oder ich hole den Blutigen Baron!", 1.8, 2.25)
	_quelle_weg(q)

func _quelle_weg(q: Dictionary) -> void:
	quellen.erase(q)
	if q.it != null:
		g.remove_interact(q.it)
	if q.mk != null:
		g.remove_marker(q.mk)
	if q.has("ruestung") and is_instance_valid(q.ruestung):
		(q.ruestung as Node3D).rotation = Vector3(0, q.ru_yaw, 0)
	for n in q.knoten:
		if not is_instance_valid(n):
			continue
		if n is Npc:                       # schleichen zurück ins Klassenzimmer
			if n.visible:
				annex.tuer_rein(_naechste_tuer(n.global_position), n)
			else:
				g.geht(n)
		else:
			g.geht(n)

# ================================================================ 1: Spickzettel
const SPICK := [
	["riecht nach Zitronensaft. Unsichtbare Tinte?", "Unsichtbare Tinte! Mit ZITRONE! Der älteste Trick der Welt!", "„Zaubertränke, Seite 1 bis 340“ – auf dem Unterarm. Respekt vor der Handschrift."],
	["hat Tinte hinter dem Ohr. Eine ganze Seite davon", "Hinter den Ohren gewaschen? Nein. BESCHRIFTET!", "Die zwölf Anwendungen von Drachenblut, hinters Ohr tätowiert."],
	["hat Pergament im Schuh. Es knistert", "Schuh ausziehen. … Beim Barte des Merlin, Schuh wieder ANZIEHEN!", "Im Schuh: ein ganzes Kapitel Verwandlung. Und ein Käsebrot."],
	["hat eine Feder, die von allein schreibt. Sie summt", "Eine Antwort-Feder! Die schreibt ja von ALLEINE!", "Die Feder schreibt weiter: „Erwischt, erwischt, erwischt.“"],
	["kaut Kaugummi. Mit Papier drin", "Mund auf. Das ist … ein Kaugummi mit Fußnoten.", "Geschichte der Zauberei, Geschmack: Pfefferminz."],
]
const EHRLICH := ["riecht nach Angst. Sehr viel Angst", "riecht nach Schokofrosch", "riecht nach Kürbissaft und Verzweiflung", "riecht nach Eule", "riecht nach Bibliothek. Und drei Nächten ohne Schlaf",
	"riecht frisch gewaschen. Verdächtig? Nein, nur selten", "hat gepupst", "riecht nach Katze. Er hat selber eine. Verräter", "riecht nach Kröte", "riecht nach Haargel", "riecht nach Lavendel", "riecht nach Regen und Quidditch",
	"riecht nach nassem Umhang", "riecht nach Federkiel und Schweiß. Ehrlich verdient", "riecht nach Zahnpasta"]
const UNSCHULD := ["Ich hab GAR NICHTS gemacht!", "Das ist mein Taschentuch!", "Ich weine nur leise!", "Mein Vater wird davon erfahren!", "Ich kann doch gar nichts! Sehen Sie auf mein Blatt!"]

func step_spicken(fresh: bool) -> void:
	var ui: GameUI = g.ui
	if fresh:
		await _frisch(Vector3(0, 0, -56.0), 0.0)
	await _zu_mcgonagall("Die nächste Prüfung wartet. Sprich mit [b]McGonagall[/b] im Korridor.")
	await g.say([
		["mcgonagall", "Heute schreibt die ganze Schule in der Großen Halle. Und jemand hat im Klo einen Handel mit Spickzetteln aufgemacht."],
		["filch", "Wer?"], ["mcgonagall", "Zwei Rothaarige. Mehr wollte der Zeuge nicht sagen. Er hatte Federn im Gesicht."],
		["mcgonagall", "Fünf Schüler spicken: Zettel, Tinte, verhexte Federn. Finden Sie sie. Aber blamieren Sie sich nicht, Argus: Wer Unschuldige beschuldigt, stört die Prüfung."],
		["filch", "Mrs. Norris riecht Betrug durch drei Lagen Umhang. Nicht wahr, meine Süße?"], ["norris", "Mrau."],
	])
	_mg_weg()
	var ok := false
	while not ok:
		ok = await _pruefung()
	g.control_lock = true
	await ui.fade(1.0, 0.6)
	_halle_weg()
	fresh_place(Vector3(0, 0, -50.0), PI)
	g.control_lock = false

func _halle(art: String) -> void:
	hall = GreatHall.new()
	hall.build_feast(g.level_root, art)
	var L := GreatHall.L
	var B_ := GreatHall.W
	hall.add_collider(Vector3(0, -0.1, -L / 2), Vector3(B_, 0.2, L + 2))
	hall.add_collider(Vector3(-B_ / 2 - 0.4, 3, -L / 2), Vector3(0.8, 6, L + 2))
	hall.add_collider(Vector3(B_ / 2 + 0.4, 3, -L / 2), Vector3(0.8, 6, L + 2))
	hall.add_collider(Vector3(0, 3, 1.2), Vector3(B_ + 1.6, 6, 0.8))
	hall.add_collider(Vector3(0, 3, -L - 1.2), Vector3(B_ + 1.6, 6, 0.8))
	hall.add_collider(Vector3(0, 0.6, -L + 2.5), Vector3(B_ - 1.0, 1.2, 5.0))
	for sx in [-1.0, 1.0]:
		hall.add_collider(Vector3(sx * 8.25, 1.2, -37.35), Vector3(1.0, 2.4, 2.6))

func _halle_weg() -> void:
	if hall:
		hall.free_hall()
	hall = null
	g.filch.set_lantern_mode(0)

func H(p: Vector3) -> Vector3:
	return GreatHall.AT + p

func _pruefung() -> bool:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.6)
	_halle("pruefung")
	var plaetze: Array = hall.pulte
	var namen := PRUEFLINGE.duplicate()
	var schummler: Array = []
	var ehr := EHRLICH.duplicate()
	ehr.shuffle()
	var spick := SPICK.duplicate()
	spick.shuffle()
	var idx := range(plaetze.size())
	idx.shuffle()
	for i in idx:
		if schummler.size() < 5 and not namen[i] in ["g_hermine", "g_harry", "percy", "fred", "george", "g_neville"]:
			schummler.append(i)
	var st := { "gut": 0, "schlecht": 0, "ende": false, "nasen": 0, "mk": [] }
	var its: Array = []
	for i in plaetze.size():
		var pl: Vector3 = plaetze[i]
		var n: Npc = hall._npc(namen[i], pl, PI, "student")
		n.rig.sit = 1.0
		n.rig.seat_h = 0.46
		n.rig.idle_type = "schreiben"
		var e := { "npc": n, "spick": spick[schummler.find(i)] if i in schummler else [], "geruch": "", "fertig": false }
		if e.spick.is_empty():
			e.geruch = { "g_hermine": "riecht nach vier Metern Pergament. Alles richtig", "fred": "riecht nach Knallpulver. Aber das Blatt ist ehrlich. Leider", "george": "riecht genau wie der andere", "g_neville": "riecht nach Kröte. Und Angst. Vor allem Angst",
				"percy": "riecht nach Schuhcreme und Ehrgeiz", "g_harry": "riecht nach Ärger. Aber nicht heute" }.get(namen[i], ehr[i % ehr.size()])
		else:
			e.geruch = e.spick[0]
		e.gerochen = false
		its.append(g.add_interact({ "pos": H(pl), "r": 1.35, "who": "any", "hold": 0.45, "extra": true, "sound": "paper",
			"cond": func(): return not e.fertig and (g.active == g.cat or not st.ende),
			"label": func(): return ("Schnuppern" if g.active == g.cat else ("Zur Rede stellen  (%s)" % e.geruch if e.gerochen else "Zur Rede stellen")),
			"on_done": func(): _platz(e, st, its) }))
		e.i = i
	var sn: Npc = hall._npc("g_snape", Vector3(5.6, 0.5, -GreatHall.L + 4.4), 0.0, "adult")
	sn.rig.idle_type = "arms"
	var q: Npc = hall._npc("g_quirrell", Vector3(-7.6, 0, -20.0), PI / 2, "adult")
	q.rig.idle_type = "look"
	its.append(g.add_interact({ "pos": H(Vector3(-7.6, 0, -20.0)), "r": 1.4, "who": "cat", "hold": 0.45, "extra": true, "label": "An Quirrell schnuppern",
		"on_done": func():
			g.audio.play("meow", 0.0, 0.5)
			g.bubble(g.cat, "(Knoblauch. Und unter dem Turban … NOCH EINER?!)", 3.6, 0.9)
			g.bubble(q, "H-h-husch! B-böses K-Kätzchen!", 3.0, 2.3) }))
	g.place_actor(g.filch, H(Vector3(0, 0.05, -2.2)), PI)
	g.place_actor(g.cat, H(Vector3(0.9, 0.05, -2.0)), PI)
	g.filch.set_lantern_mode(2)
	g.cine_begin()
	ui.fade(0.0, 0.7)
	await g.cine_move(H(Vector3(-5.0, 4.2, -2.0)), H(Vector3(0, 0.8, -22.0)), H(Vector3(3.6, 2.6, -12.0)), H(Vector3(-1.0, 0.8, -26.0)), 4.6, 58.0, 48.0)
	g.cine_end()
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	await g.say([["snape", "Zwei Stunden. Wer den Kopf hebt, hat ihn abzugeben."], ["filch", "(flüstert) Los, meine Süße. Such."]])
	ui.tip("Mit [b]Mrs. Norris[/b] an den Schülern [b]schnuppern[/b]. Findet sie einen Spicker, [b]knurrt[/b] sie, und er bekommt einen [b]Pfeil[/b]. Den stellt dann Filch zur Rede.", 10.0)
	var rest := 260.0
	g.skip_fn = func(): st.gut = 5
	while st.gut < 5 and st.schlecht < 3 and rest > 0.0:
		if g.state == "play" and not g.control_lock:
			rest -= g.get_process_delta_time()
		ui.set_objective("Spicker erwischt: [b]%d/5[/b]  ·  Fehlgriffe: %d/3\n[font_size=16]Beschnuppert: %d/%d  ·  noch %d Minuten Prüfung[/font_size]" % [st.gut, st.schlecht, st.nasen, plaetze.size(), int(rest / 2.0)])
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	st.ende = true
	for mk in st.mk:
		g.remove_marker(mk)
	for it in its:
		g.remove_interact(it)
	ui.set_objective("")
	w["spicker"] = maxi(int(w.get("spicker", 0)), int(st.gut))
	if st.schlecht >= 3:
		g.audio.play("fail")
		g.add_ansehen(-4.0, "Prüfung gestört")
		await g.say([["snape", "Drei weinende Unschuldige, Argus. Selbst ich brauche dafür eine ganze Stunde. RAUS."], ["filch", "Die Nase … sie hatte Schnupfen!"]])
		g.control_lock = true
		await ui.fade(1.0, 0.5)
		_halle_weg()
		await ui.show_card("", "Am nächsten Tag: Nachprüfung", "", 1.8)
		return false
	g.audio.play("success")
	if st.gut >= 5:
		await g.say([["snape", "Alle fünf. Ich hatte nur vier. … Erwähnen Sie das niemandem gegenüber."], ["filch", "Das war die Katze, Professor."], ["snape", "Dann erwähnt es eben die Katze niemandem gegenüber."]])
		g.add_ansehen(6.0, "Fünf Spicker erwischt")
		g.ruf.add_rescue(6, "Mrs. Norris hat die Prüfungen gerettet")
	else:
		await g.say([["snape", "Die Zeit ist um. %d von fünf. Der Rest wird vermutlich Minister." % st.gut]])
		g.add_ansehen(2.0, "Ein paar Spicker erwischt")
	return true

func _platz(e: Dictionary, st: Dictionary, its: Array) -> void:
	var n: Npc = e.npc
	if g.active == g.cat:
		if not e.gerochen:
			st.nasen += 1
		var neu_: bool = not e.gerochen
		e.gerochen = true
		if e.spick.is_empty():
			g.audio.play("step_cat", 0.0, 0.6)
			g.bubble(g.cat, "(%s. Ehrlich.)" % String(e.geruch).trim_suffix("."), 3.0, 0.9)
		else:
			g.audio.play("meow", 0.0, 0.5)
			g.bubble(g.cat, "MRRRR! (%s)" % e.geruch, 3.6, 0.9)
			if neu_:
				e["mk"] = g.add_marker(H(hall.pulte[e.i]), 1.75)
				st.mk.append(e.mk)
				g.ui.toast("Mrs. Norris hat einen [b]Spicker[/b] gefunden: „… %s“" % String(e.geruch).trim_suffix("."), 3.2)
	elif not e.spick.is_empty():
		e.fertig = true
		st.gut += 1
		if e.has("mk"):
			st.mk.erase(e.mk)
			g.remove_marker(e.mk)
		n.rig.idle_type = "listen"
		g.bubble(g.filch, e.spick[1], 3.0, 2.25)
		g.audio.play("paper")
		g.add_conf(1)
		g.ui.toast(e.spick[2], 3.4)
		g.bubble(n, ["Mist.", "Das ist nicht meins!", "Woher WUSSTEN Sie das?!", "Die Katze. Es war die Katze."].pick_random(), 2.4, 1.7)
		g.ruf.nudge("schueler", -0.5)
		return
	else:
		st.schlecht += 1
		e.gerochen = true
		n.rig.idle_type = "talk"
		g.bubble(n, UNSCHULD.pick_random(), 2.6, 1.7)
		g.audio.play("alert", -8.0, 0.8)
		g.add_ansehen(-1.0, "Falsch verdächtigt")
	if st.ende:
		return
	its.append(g.add_interact({ "pos": H(hall.pulte[e.i]), "r": 1.35, "who": "any", "hold": 0.45, "extra": true, "sound": "paper",
		"cond": func(): return not e.fertig,
		"label": func(): return ("Schnuppern" if g.active == g.cat else "Zur Rede stellen  (%s)" % e.geruch),
		"on_done": func(): _platz(e, st, its) }))

# ================================================================ 2: Der verbotene Korridor
func step_fluffy(fresh: bool) -> void:
	var ui: GameUI = g.ui
	if fresh:
		await _frisch(Vector3(0.6, Y0, -62.2), PI)
	g.control_lock = true
	await ui.fade(1.0, 0.8)
	g.freeroam.set_daytime(false)
	await ui.show_card("", "In derselben Nacht", "", 1.6)
	fresh_place(Vector3(10.0, Y0, 15.0), PI / 2)
	g.control_lock = false
	await g.say([
		["filch", "Prüfungen vorbei, alle im Bett. Und was hör ich? Plitsch. Platsch."],
		["norris", "Mrrr?"],
		["filch", "Es tropft. Von OBEN. Aus dem dritten Stock. Es ist warm. Es ist zäh. Und es riecht nach … nassem Hund?"],
		["filch", "Dumbledore ist heute Abend plötzlich nach London. Keiner da, der mir den dritten Stock verbieten kann. Und keiner tropft in MEIN Treppenhaus."],
	])
	kammer_offen = true
	var tropf := HdProps.make("Pfuetze_Sabber", Vector3(12.6, Y0 + 0.01, 15.0), 0.4)
	g.lnode(tropf)
	ui.set_objective("Sieh im [b]dritten Stock[/b] nach (Treppenhaus, ganz oben, Südwand).")
	var mk = g.add_marker(Verboten.AUSSEN, 2.4)
	g.skip_fn = func(): annex.travel(Verboten.TUER + Vector3(0, 0, 0.6), 0.0)
	await g.wait_until(func(): return zone() == "verboten")
	g.skip_fn = Callable()
	g.remove_marker(mk)
	await g.wait(0.7)
	g.cine_begin()
	var o := Verboten.HUND
	await g.cine_move(Verboten.TUER + Vector3(1.0, 1.7, 0.4), o + Vector3(0, 0.6, -2.0), Verboten.TUER + Vector3(2.6, 1.5, 5.0), o + Vector3(0, 0.7, -1.0), 4.4, 50.0, 44.0)
	await ui.say([["filch", "Ein Hund."], ["norris", "…"], ["filch", "Zwei Hunde. … Drei Hunde."], ["filch", "… EIN Hund."]])
	g.control_lock = true
	g.cine_shot(Verboten.HARFE + Vector3(1.6, 1.5, -2.4), Verboten.HARFE + Vector3(0, 0.9, 0), 42.0)
	await ui.say([["filch", "Und eine Harfe, die von selbst spielt. Davon schläft er also. Hübsch."], ["filch", "Und was macht das Vieh? SABBERT. Fünf Pfützen. Auf meinen Boden."]])
	g.cine_end()
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	ui.tip("[b]Schleichen[/b]! Gehen und Rennen wecken Fluffy. Hebt er [b]schnüffelnd[/b] den Kopf, [b]bleib stehen[/b]. Die Harfe spielt nach dem Aufziehen nur kurz: Ohne Musik schläft er unruhig.", 11.0)
	var wisch: Array = []
	for i in Verboten.PFUETZEN.size():
		var mi := HdProps.make("Pfuetze_Sabber", Verboten.PFUETZEN[i] + Vector3(0, 0.005, 0), i * 1.3, { "scale": 0.8 + 0.12 * (i % 3) })
		g.lnode(mi)
		wisch.append({ "n": mi, "weg": false, "p": Verboten.PFUETZEN[i] })
	var st := { "luke": false, "raus": false, "wach": false, "erwischt": 0 }
	var harfe_it := {}
	harfe_it.neu = func():
		harfe_it.it = g.add_interact({ "pos": Verboten.HARFE + Vector3(0.2, 0, -0.9), "r": 1.3, "label": func(): return "Harfe aufziehen%s" % ("" if kammer.spielt > 0.0 else " (ist verstummt!)"), "hold": 0.8, "anim": "tinker", "extra": true,
			"on_done": func():
				kammer.zupfen()
				harfe_it.neu.call() })
	harfe_it.neu.call()
	for e in wisch:
		g.add_interact({ "pos": e.p, "r": 1.2, "label": "Hundesabber aufwischen", "hold": 1.8,
			"on_progress": func(_p): kammer.laerm(g.get_process_delta_time() * 0.10),
			"on_done": func():
				e.weg = true
				g.geht(e.n)
				g.audio.play("pickup", -14.0, 0.8) })
	kammer.start(func(): st.wach = true)
	var luke_da := false
	var letzter := false
	while true:
		var offen: int = wisch.filter(func(e): return not e.weg).size()
		if offen == 0 and not luke_da:
			luke_da = true
			g.add_interact({ "pos": Verboten.FALLTUER + Vector3(0, 0, -0.75), "r": 1.0, "label": "Die offene Falltür zuklappen (es zieht!)", "hold": 1.4, "anim": "tinker", "on_done": func(): st.luke = true })
		if st.luke and not letzter:
			letzter = true
			kammer.klappe_zu()
			await _luke()
		if letzter and (zone() != "verboten"):
			break
		var txt := "Wisch den [b]Hundesabber[/b] auf (%d/5)" % (5 - offen) if offen > 0 else ("Die [b]Falltür[/b] vor Fluffys Pfoten steht offen. Klapp sie zu, es zieht." if not st.luke else "[b]Raus hier.[/b] Leise.")
		ui.messer("Fluffys Schlaf", kammer.schlaf, GameUI.ampel(1.0 - kammer.schlaf))
		if kammer.spielt <= 0.0:
			txt += "\n[color=#c0392b]Die Harfe ist verstummt. Zieh sie wieder auf![/color]"
		else:
			txt += "\n[font_size=16]Die Harfe spielt noch %d Sekunden.[/font_size]" % int(ceil(kammer.spielt))
		if kammer.schnuppert > 0.0:
			txt = "[color=#c0392b][b]ER SCHNÜFFELT! STEHEN BLEIBEN![/b][/color]"
		ui.set_objective(txt)
		if letzter and g.dev_mode != "":
			await annex.travel(Verboten.AUSSEN, PI)
		if st.wach:
			st.wach = false
			st.erwischt += 1
			ui.messer_weg()
			await _rausgeflogen(st.erwischt)
			kammer.beruhigen()
			await g.wait_until(func(): return zone() == "verboten")
			kammer.start(func(): st.wach = true)
		await g.get_tree().process_frame
	kammer.aktiv = false
	kammer_offen = false
	ui.messer_weg()
	if harfe_it.has("it"):
		g.remove_interact(harfe_it.it)
	tropf.queue_free()
	ui.set_objective("")
	await g.say([
		["filch", "Sauber. Trocken. Falltür zu. Wenn Dumbledore wiederkommt, wird er nicht mal merken, dass ich da war."],
		["norris", "Mrau."],
		["filch", "Klopfen? Nein, da hat nichts geklopft. Das sind die Rohre. In diesem Schloss sind es IMMER die Rohre."],
	])
	g.add_ansehen(3.0, "Der dritte Stock tropft nicht mehr")
	if st.erwischt == 0:
		g.add_sickel(10, "Drei Köpfe, null Bisse")
	if g.dev_mode == "" or OS.has_environment("PUTZ"):       # der große Aufräum-Akt; überspringbar, im freien Spiel nachholbar
		await g.freeroam.gp.geschichte()

func _luke() -> void:
	g.audio.play("clank", -10.0, 0.6)
	await g.say([
		["filch", "Welcher Trottel lässt hier die Luke offen? Da holt man sich ja den Tod. Zu. Und den Riegel vor."],
		["harry", "(dumpf, von ganz unten) Ron? Hermine? Hat da oben gerade jemand die KLAPPE zugemacht?"],
		["hermine", "(dumpf) Egal, Harry. Komm schon. Das hier ist eine Teufelsschlinge, die mag kein— AAAH!"],
		["filch", "Rohre. Uralte Rohre."],
	])

func _rausgeflogen(n: int) -> void:
	g.control_lock = true
	await g.wait(0.5)
	await g.ui.fade(1.0, 0.25)
	g.hurt(12.0)
	g.place_actor(g.filch, Verboten.AUSSEN, PI)
	g.place_actor(g.cat, Verboten.AUSSEN + Vector3(0.9, 0, -0.4), PI)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	annex._update_zone()
	g.audio.play("clank", 0.0, 0.5)
	await g.ui.fade(0.0, 0.4)
	await g.say([[["filch", "RAUS RAUS RAUS! … Hosenbein weg. Bein noch dran. Guter Tausch."], ["norris", "MRRRAAAU!"]], [["filch", "Drei Köpfe. SECHS Augen. Und keines davon freundlich."], ["filch", "Leiser. Viel leiser."]], [["filch", "Langsam erkennt er mich. Am Geschmack."]]][mini(n - 1, 2)])
	g.ui.set_objective("Noch mal rein. [b]Schleichen![/b]")

# ================================================================ 3: Das Urteil
const ZEUGEN := {
	"hagrid": "Hagrid", "zwillinge": "Fred & George", "snape": "Professor Snape", "neville": "Neville", "peeves": "Peeves",
}

const WO := { "hagrid": "an seiner Hütte", "zwillinge": "im Schlosshof", "snape": "im Kerker", "neville": "im Korridor (vermisst seine Kröte)", "peeves": "im Treppenhaus, unten" }

func step_urteil(fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.8 if not fresh else 0.01)
	if not fresh:
		g.freeroam.set_daytime(true)
	else:
		_day()
	await ui.show_card("", "Der letzte Schultag", "", 1.6)
	fresh_place(Vector3(0.6, Y0, -62.2), PI)
	g.control_lock = false
	g.audio.play("paper")
	await g.say([
		["brief", "„Heute Nachmittag, Große Halle: Verhandlung in Sachen KATZE (Norris, Mrs.). Zeugen sind mitzubringen. Ein Korb auch. – L. Malfoy“"],
		["filch", "Heute. Es ist HEUTE."],
		["norris", "Mrrau?"],
		["filch", "Keine Angst, meine Süße. Ich hole Zeugen. Irgendwer in diesem Schloss MUSS dich doch mögen. … Oder mir was schulden."],
	])
	w["zeugen"] = [] if not w.has("zeugen") else w.zeugen
	ui.tip("Je mehr [b]Zeugen[/b], desto besser. Fünf kommen infrage: [b]Hagrid[/b] (Hütte), [b]Fred & George[/b] (Hof), [b]Snape[/b] (Kerker), [b]Neville[/b] (Korridor), [b]Peeves[/b] (Treppenhaus). Keine Pflicht.", 11.0)
	var st := { "los": false }
	var raeumen: Array = _zeugen_aufstellen()
	var p := Vector3(-1.5, 0, -41.0)
	var mg := npc("g_mcgonagall", p, 0.0)
	var mk = g.add_marker(p, 2.5)
	var frage := {}
	frage.neu = func():
		g.add_interact({ "pos": p, "r": 1.9, "label": "Zur Verhandlung (McGonagall)", "on_done": func():
			var c := 0
			if g.dev_mode == "":
				c = await g.choose("McGonagall: „Sind Sie bereit, Argus?“", ["Ja. Bringen wir es hinter uns.", "Noch nicht. Ich brauche noch Zeugen."], "[b]Zeugen:[/b] %s\n[b]Beweise:[/b] %s" % [_zeugen_text(), _beweise_text()])
			if c == 0:
				st.los = true
			else:
				frage.neu.call() })
	frage.neu.call()
	while not st.los:
		ui.set_objective("Finde [b]Zeugen[/b] für Mrs. Norris (%d/5), dann zu [b]McGonagall[/b] in den Korridor.\n[font_size=16]%s[/font_size]" % [w.zeugen.size(), "\n".join(ZEUGEN.keys().map(func(k): return ("[color=#3f7d3a]✓ %s[/color]" if k in w.zeugen else "○ %s") % (ZEUGEN[k] + ("" if k in w.zeugen else " – " + WO[k]))))])
		await g.wait(0.25)
	ui.set_objective("")
	g.remove_marker(mk)
	await _verhandlung()
	g.geht(mg)
	for n in raeumen:
		if n is Dictionary:
			g.remove_interact(n)
		elif is_instance_valid(n):
			g.geht(n)

func _zeugen_text() -> String:
	var l: Array = w.zeugen.map(func(k): return ZEUGEN.get(k, k))
	return "noch keine" if l.is_empty() else ", ".join(l)

func _beweise_text() -> String:
	var l: Array = []
	for a in _anklage():
		for x in a.o:
			if x[0] and int(x[1]) >= 14 and not String(x[2]).begins_with("Zeuge:") and not String(x[2]).begins_with("Zeugen:"):
				l.append(String(x[2]).trim_prefix("Beweis: ").trim_prefix("Zeugin: ") if not "Tee" in x[2] else "Beruhigungstee")
	return "noch keine" if l.is_empty() else ", ".join(l)

func _zeuge(k: String) -> void:
	if not k in w.zeugen:
		w.zeugen.append(k)
	g.audio.play("success", -6.0)
	g.ui.toast("[b]%s[/b] sagt für Mrs. Norris aus!" % ZEUGEN[k], 2.6)

func _zeugen_aufstellen() -> Array:
	var weg: Array = []
	var rede := func(k: String, pos, r: float, label: String, f: Callable):
		if k in w.zeugen:
			return
		var neu := { "f": Callable() }
		neu.f = func():
			var it: Dictionary = g.add_interact({ "pos": pos, "r": r, "label": label, "extra": true, "on_done": func():
				if await f.call():
					_zeuge(k)
				else:
					neu.f.call() })
			weg.append(it)
		neu.f.call()
	# Hagrid an seiner Hütte
	var hp := Grounds.HUT_DOOR + Vector3(2.6, 0, -2.6)
	weg.append(npc("g_hagrid", hp, 2.4))
	rede.call("hagrid", hp, 2.2, "Hagrid um eine Aussage bitten", func():
		await g.say([["filch", "Hagrid. Du musst aussagen. Für die Katze."],
			["hagrid", "Für Mrs. Norris? Klar, Argus! Is' doch 'n prima Tier! Hat … öh … noch keinen gefressen. Das is' doch schon mal was."],
			["hagrid", "Sag mal, warst du letzte Nacht im dritten Stock? Fluffy hat heut so 'n sauberen Boden. Er war ganz verwirrt."],
			["filch", "Wer ist Fluffy?"], ["hagrid", "Das hätt ich jetz' nich' sagen sollen."]])
		return true)
	# Fred & George im Hof
	var zp := Vector3(-7.0, 0, 6.0)
	var fr := npc("fred", zp + Vector3(-0.45, 0, 0), 0.6, "student")
	var ge := npc("george", zp + Vector3(0.45, 0, 0), -0.4, "student")
	weg.append_array([fr, ge])
	rede.call("zwillinge", zp, 2.2, "Fred & George fragen", func():
		await g.say([["filch", "Ihr zwei. Ihr schuldet mir was. Ungefähr vierhundert Stinkbomben."], ["fred", "Für die Katze aussagen? WIR?"],
			["george", "Dafür wollen wir die Schublade zurück. „Konfisziert & höchst gefährlich“."], ["fred", "Nur eine Nacht."]])
		var c: int = await g.choose("Was tut Filch?", ["Einmal reinschauen. EINMAL. (3 Sachen gehen verloren)", "„Wer soll euch denn sonst JAGEN?“", "Vergesst es."], "Fred und George grinsen.")
		if c == 0:
			g.conf = maxi(0, g.conf - 3)
			g.ui.set_conf(g.conf_carried, g.conf)
			await g.say([["george", "Eine Freude, mit Ihnen Geschäfte zu machen, Mr. Filch."]])
			return true
		if c == 1:
			await g.say([["fred", "… Das ist das Netteste, was Sie je zu uns gesagt haben."], ["george", "Ohne Mrs. Norris wäre es ja gar kein Schleichen. Nur … Gehen."], ["fred", "Furchtbar. Wir sind dabei."]])
			return true
		return false)
	# Snape im Kerker
	var sp := Vector3(-21.0, Y0, 8.0)
	weg.append(npc("g_snape", sp, 0.0))
	rede.call("snape", sp, 2.0, "Snape um eine Aussage bitten", func():
		await g.say([["snape", "Eine Aussage. Für ein Haustier. Und warum sollte ich?"]])
		var fuenf: bool = int(w.get("spicker", 0)) >= 4
		var opt := ["„Weil sie die Spicker gefunden hat. Nicht Sie.“" if fuenf else "„Weil sie Potter hasst.“", "10 Sickel auf den Tisch legen (du hast %d)" % g.sickel, "Rückwärts wieder rausgehen."]
		var c: int = await g.choose("Snape wartet.", opt)
		if c == 0:
			await g.say([["snape", "…"], ["snape", "Sie haben einen Punkt. Einen. Ich komme." if fuenf else "Tut sie das? … Interessant. Ein Tier mit Urteilsvermögen. Ich komme."]])
			return true
		if c == 1 and g.sickel >= 10:
			g.add_sickel(-10, "Snapes Zeugengeld")
			await g.say([["snape", "Bestechung. Wie … offiziell. Ich komme."]])
			return true
		if c == 1:
			await g.say([["snape", "Das sind keine zehn, Argus. Das ist ein Knopf."]])
		return false)
	# Neville sucht seine Kröte: nur Mrs. Norris findet sie
	var np := Vector3(1.6, 0, -33.0)
	weg.append(npc("g_neville", np, -PI / 2, "student"))
	var troete := [Vector3(-13.0, 0.0, 9.0), Vector3(8.0, 0, -13.0), Vector3(-2.6, 0, -23.0)].pick_random() as Vector3
	var kr := { "n": HdProps.make("Kroete", troete, randf() * TAU), "da": false, "it": null, "mk": null, "los": false }
	g.lnode(kr.n)
	weg.append(kr.n)
	rede.call("neville", np, 2.0, "Mit Neville reden", func():
		if kr.da:
			kr["ab"] = true
			var kn: Node3D = kr.n
			kn.global_position = np + Vector3(-0.55, 0.02, 0)
			kn.rotation = Vector3(0, PI / 2, 0)
			await g.say([["neville", "TREVOR! Mrs. Norris hat ihn gefunden? Und nicht … gegessen?"], ["norris", "Mrr."],
				["neville", "Ich sag aus. Ich hab zwar furchtbare Angst vor allen da drin. Aber ich sag aus."]])
			return true
		await g.say([["neville", "M-Mr. Filch? Haben Sie eine Kröte gesehen? Trevor ist weg. Schon wieder."], ["filch", "Eine Kröte. In MEINEN Gängen."],
			["neville", "Ihre Katze hat ihn schon mal gefunden. Im Prinzip."]] if not kr.los else [["neville", "Haben Sie Trevor schon? Er quakt, wenn er Angst hat. Also immer."]])
		if not kr.los:
			kr.los = true
			g.ui.tip("Nur [b]Mrs. Norris[/b] kann Trevor aufspüren. Er sitzt irgendwo im [b]Korridor[/b] oder im [b]Hof[/b] und quakt.", 7.0)
			kr.it = g.add_interact({ "pos": troete, "r": 1.4, "who": "cat", "label": "Kröte ins Maul nehmen (ganz vorsichtig)", "extra": true, "on_done": func():
				kr.da = true
				_kroete_im_maul(kr)
				g.audio.play("meow", -4.0, 0.8)
				g.bubble(g.cat, "(Schmeckt nach Teich. Igitt.)", 2.4, 0.9)
				g.ui.toast("Trevor eingesammelt. Zurück zu [b]Neville[/b].", 2.6) })
			weg.append(kr.it)
			_quaken(kr)
		return false)
	# Peeves im Treppenhaus (der Alltags-Peeves macht so lange Pause, sonst gäbe es ihn zweimal)
	var uw: Unterwelt = g.freeroam.uw if g.freeroam else null
	if uw and is_instance_valid(uw.pv):
		uw.pv.visible = false
	var pv := Peeves.new()
	pv.tree_exited.connect(func(): if uw and is_instance_valid(uw) and is_instance_valid(uw.pv): uw.pv.visible = true)
	g.lnode(pv)
	pv.scale = Vector3.ONE * 1.2
	var pp := Vector3(13.0, Y0, 19.0)
	pv.global_position = pp + Vector3(0, 0.8, 0)
	pv.look_at_target = g.filch
	weg.append(pv)
	rede.call("peeves", pp, 2.4, "Peeves … bitten", func():
		await g.say([["peeves", "Filchi will was! Filchi will was! Sag BITTE, Filchi!"], ["filch", "…"], ["filch", "…"], ["filch", "(sehr leise) Bitte."],
			["peeves", "LAUTER! Und mit einem Knicks!"]])
		var c: int = await g.choose("Peeves hält sich vor Lachen den Bauch.", ["Knicksen.", "„Sonst kommt ein HUND. Der jagt auch Geister.“", "Niemals."])
		if c == 0:
			await g.say([["erzaehler", "Argus Filch knickst. Zweiunddreißig Porträts sehen zu. Keines wird es je vergessen."], ["peeves", "HAAAHAHAHA! Für DAS sag ich alles aus!"]])
			g.ruf.add("schueler", 2.0, "Hat Filch gerade GEKNICKST?")
			return true
		if c == 1:
			await g.say([["peeves", "Ein … Hund?"], ["peeves", "Peevsie sagt aus. Peevsie sagt SOFORT aus."]])
			return true
		return false)
	return weg

# Trevor hängt gut sichtbar quer im Maul, bis Neville ihn hat
func _kroete_im_maul(kr: Dictionary) -> void:
	var sk: Skeleton3D = g.cat.model.find_child("Skeleton3D", true, false)
	var kopf := BoneAttachment3D.new()
	if sk:
		kopf.bone_name = "head"
		sk.add_child(kopf)
	while is_instance_valid(kr.n) and kr.n.is_inside_tree() and not kr.get("ab", false):
		var y: float = g.cat.model.global_rotation.y
		var vor := Vector3(sin(y), 0, cos(y))
		var p: Vector3 = kopf.global_position if sk else g.cat.global_position + vor * 0.17 + Vector3(0, 0.33, 0)
		kr.n.visible = g.cat.is_visible_in_tree()
		kr.n.global_position = p + vor * 0.085 + Vector3(0, -0.075, 0)
		kr.n.rotation = Vector3(0, y + PI / 2, 0.1 + 0.08 * sin(g.t * 5.0))
		await g.get_tree().process_frame
	if is_instance_valid(kopf):
		kopf.queue_free()

func _quaken(kr: Dictionary) -> void:
	while is_instance_valid(kr.n) and not kr.da:
		if g.active == g.cat and g.cat.global_position.distance_to(kr.n.global_position) < 16.0:
			g.bubble(kr.n, "Quaaak.", 1.4, 0.5)
			g.audio.play("step_cat", -4.0, 0.35)
		await g.wait(2.6)

# ---------------- Die Verhandlung ----------------
# Fünf Vorwürfe. Jede Antwort bringt Punkte; Zeugen und Beweise aus dem ganzen Schuljahr zählen am meisten.
func _anklage() -> Array:
	var z: Array = w.zeugen
	return [
		{ "v": [["lucius", "Punkt eins. Dieses Tier ist nutzlos. Es frisst, es haart, es starrt."]], "o": [
			[true, 6, "Sie starrt nicht. Sie ÜBERWACHT.", [["filch", "Sie starrt nicht! Sie überwacht! Das ist ein Unterschied!"], ["lucius", "Welcher?"], ["filch", "Das Gehalt!"]]],
			[int(w.get("spicker", 0)) >= 4, 17, "Beweis: fünf Spickzettel, eine Nase", [["filch", "FÜNF Spicker. In einer einzigen Prüfung. Alle von ihr erschnüffelt!"], ["mcgonagall", "Das kann ich bestätigen. Der Kaugummi hatte Fußnoten."]]],
			[int(w.get("rats", 0)) > 0, 17, "Beweis: die Rattenplage", [["filch", "Zwölf Ratten! In einer Stunde! Vor Zeugen!"], ["slughorn", "Ratten? HIER? Ich hatte gerade ein Käsebrötchen …"]]],
			[true, 3, "Sie frisst nur Rechnungen.", [["filch", "Sie frisst nur Rechnungen. Und Mäuse. Aber lieber Rechnungen."], ["umbridge", "Hem, hem. Das erklärt die Buchhaltung."]]],
		] },
		{ "v": [["umbridge", "Hem, hem. Die Kinder fürchten sich vor ihr. Ein Schüler hat sie als „Teufel auf Pfoten“ beschrieben."]], "o": [
			[true, 6, "Fürchten? Das nennt man ERZIEHUNG.", [["filch", "Fürchten! Natürlich fürchten sie sich! Das nennt man Erziehung!"], ["umbridge", "… Da ist etwas dran."]]],
			["neville" in z, 18, "Zeuge: Neville Longbottom", [["neville", "S-sie hat Trevor gefunden. Meine Kröte. Sie hat ihn getragen wie … wie ein Ei."], ["neville", "Ich hab vor allem Angst. Vor ihr ein bisschen weniger als vor Ihnen, Mr. Malfoy."]]],
			[int(w.get("petition", 0)) >= 12, 20, "Beweis: die Petition der Schüler", [["filch", "Zwölf Unterschriften! Eine davon sogar mit richtigem Namen!"], ["dumbledore", "Ich habe noch vier darunter gesetzt. Man hat ja mehrere Vornamen."]]],
			[true, 2, "Der Schüler war Percy.", [["filch", "Das war Percy. Percy fürchtet sich auch vor Pudding."]]],
		] },
		{ "v": [["lucius", "Punkt drei. Es gibt keinerlei Nachweis, dass dieses Geschöpf irgendeinen Wert besitzt."]], "o": [
			[true, 9, "Sie ist MEINE. Das reicht.", [["filch", "Sie ist MEINE. Mehr Wert hat hier überhaupt nichts. Nicht mal Dumbledores Vogel."], ["dumbledore", "Hört, hört."]]],
			[int(w.get("hagrid", 0)) == 2, 20, "Beweis: Hagrids schriftliches Gutachten", [["filch", "„Geschöpf von großem Wert für die Schule.“ Mit Daumenabdruck!"], ["slughorn", "Das ist ein sehr großer Daumen."]]],
			["hagrid" in z, 16, "Zeuge: Rubeus Hagrid", [["hagrid", "Die Katze is' in Ordnung. Ich kenn mich aus mit Tieren. Ich hab eins mit drei— öh. Mit drei Beinen."], ["lucius", "Drei Beinen?"], ["hagrid", "Köpfen. BEINEN."]]],
			[int(w.get("denkarium", 0)) >= 2, 18, "Beweis: eine Erinnerung aus dem Denkarium", [["erzaehler", "Dumbledore kippt ein Fläschchen in die Schale. Man sieht Regen. Ein Bündel. Und einen Mann, der seinen einzigen Mantel auszieht."], ["slughorn", "Ich … habe da was im Auge. Beiden Augen."]]],
		] },
		{ "v": [["lucius", "Punkt vier. Der Hausmeister selbst. Mürrisch. Ungewaschen. Wenn die Katze geht, geht er am besten gleich mit."]], "o": [
			[true, 9, "Dann putzen SIE doch.", [["filch", "Bitte. Hier ist der Mopp. Zweiter Stock, Jungenklo. Viel Vergnügen."], ["erzaehler", "Lucius Malfoy sieht den Mopp an. Der Mopp gewinnt."]]],
			["snape" in z, 18, "Zeuge: Professor Snape", [["snape", "Argus Filch ist der einzige Mensch in diesem Gebäude, der mich noch nie mit einer Frage belästigt hat."], ["snape", "Ich wünsche, dass das so bleibt. Setzen Sie sich, Lucius."]]],
			[float(g.ansehen) >= 50.0, 15, "Zeugin: Professor McGonagall (Ansehen 50+)", [["mcgonagall", "Mr. Filch hat dieses Jahr mehr für die Ordnung getan als der gesamte Schulrat. Das war keine hohe Hürde."]]],
			[int(g.items.get("trank_schulrat", 0)) >= 1, 14, "Erst mal eine Tasse „Tee“ für alle", [["filch", "Tee? Kamille. Ganz frisch gebr— aufgegossen."], ["umbridge", "Oh. Oh, wie … nett. Haben Katzen eigentlich schon immer so weiche Ohren?"]]],
		] },
		{ "v": [["lucius", "Zum Schluss. Ohne diese Katze wäre Hogwarts endlich ein RUHIGER Ort."]], "o": [
			[true, 8, "Mrs. Norris selbst antworten lassen", [["norris", "Miau."], ["erzaehler", "Es ist ein sehr gutes Miau. Man kann ihm eigentlich nichts hinzufügen."]]],
			["peeves" in z, 20, "Zeuge: Peeves", [["peeves", "Wenn das Kätzchen geht, spielt Peevsie TROMPETE! Jede Nacht! In MALFOYS Schlafzimmer!"], ["lucius", "Das Wesen kennt meine Adresse?"], ["peeves", "Peevsie kennt ALLE Adressen!"]]],
			["zwillinge" in z, 17, "Zeugen: Fred & George Weasley", [["fred", "Ruhig? Mr. Malfoy, die Katze ist der einzige Grund, warum das Ostklo noch STEHT."], ["george", "Wir hatten Pläne. Sie hatte Augen."]]],
			[true, 4, "Ruhig? Mit Quirrell?", [["filch", "Ruhig? Der Quirrell führt nachts Selbstgespräche. In ZWEI Stimmen!"], ["dumbledore", "Damit hat sich etwas ergeben. Er kommt nicht wieder. Größtenteils."]]],
		] },
	]

const FEHLT := { "Beweis: fünf Spickzettel, eine Nase": "Spickzettel (mindestens 4 Spicker)", "Erst mal eine Tasse „Tee“ für alle": "Beruhigungstee (Kessel im Büro)", "Zeugin: Professor McGonagall (Ansehen 50+)": "McGonagall (Ansehen 50)" }

const ZWISCHENRUF := {
	"neville": [["neville", "S-sie hat meine Kröte gefunden! … Das wollte ich nur sagen."]],
	"hagrid": [["hagrid", "Ich sag nur: gute Katze. Hat mich noch nie gebissen. Also, nich' doll."]],
	"snape": [["snape", "Man hat mich gebeten, etwas Nettes zu sagen. … Das war es."]],
	"fred": [["fred", "Lassen Sie uns die Katze. Ohne sie wär’s zu einfach."], ["george", "Wir haben auch unseren Stolz."]],
	"peeves": [["peeves", "KÄTZCHEN bleibt! MALFOY geht! Peevsie hat ABGESTIMMT! Dreimal!"]],
}

func _verhandlung() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.7)
	_halle("gericht")
	var L := GreatHall.L
	var tz := -L + 1.72
	var leute := {}
	for e in [["lucius", "g_lucius_malfoy", 0.0], ["umbridge", "g_umbridge", -1.6], ["slughorn", "g_slughorn", 1.8], ["dumbledore", "g_dumbledore", 3.7], ["mcgonagall", "g_mcgonagall", -3.5]]:
		hall.prop("Lehrerstuhl", Vector3(e[2], 0.5, tz - 0.04), 0.0)
		var n: Npc = hall._npc(e[1], Vector3(e[2], 0.5, tz), 0.0, "adult")
		n.rig.sit = 1.0
		n.rig.seat_h = 0.45
		n.rig.idle_type = "look"
		leute[e[0]] = n
	var zp := { "hagrid": ["g_hagrid", Vector3(6.6, 0, -33.4)], "fred": ["fred", Vector3(-6.6, 0, -33.6)], "george": ["george", Vector3(-5.9, 0, -33.0)], "snape": ["g_snape", Vector3(-7.2, 0, -31.8)], "neville": ["g_neville", Vector3(5.6, 0, -32.6)] }
	for k in zp:
		if k in w.zeugen or (k in ["fred", "george"] and "zwillinge" in w.zeugen):
			leute[k] = hall._npc(zp[k][0], zp[k][1], atan2(-zp[k][1].x, -38.0 - zp[k][1].z), "student" if k in ["fred", "george", "neville"] else "adult")
	if "peeves" in w.zeugen:
		var pv := Peeves.new()
		hall.root.add_child(pv)
		pv.position = Vector3(3.4, 2.4, -35.0)
		pv.look_at_target = leute.lucius
		leute["peeves"] = pv
	var k_ := 0
	for b in hall.pulte:                        # Zuschauer auf den Bänken
		for dx in [-0.75, 0.0, 0.75]:
			if (k_ * 7) % 5 == 0:
				k_ += 1
				continue
			var n: Npc = hall._npc(GreatHall.STUDENTS[k_ % 8], b + Vector3(dx, 0, 0), PI, "student", true)
			n.rig.sit = 1.0
			n.rig.seat_h = 0.44
			n.rig.idle_type = "listen" if k_ % 3 else "talk"
			k_ += 1
	var fp := Vector3(-0.5, 0.05, -36.6)
	g.place_actor(g.filch, H(fp), PI)
	g.place_actor(g.cat, H(fp + Vector3(1.1, 0, -0.1)), PI)
	g.cat_pinned = true          # sonst läuft sie hinter Filch und die Kamera steckt im Mantel
	g.filch.set_lantern_mode(2)
	leute["filch"] = g.filch
	leute["norris"] = g.cat
	g.cine_begin()
	ui.fade(0.0, 0.8)
	await g.cine_move(H(Vector3(0, 3.6, -14.0)), H(Vector3(0, 1.6, -L)), H(Vector3(0.6, 2.3, -31.0)), H(Vector3(0, 1.7, -L + 1.0)), 5.0, 55.0, 46.0)
	await ui.show_card("Der Schulrat", "gegen Mrs. Norris (Katze)", "", 2.4)
	await _szene(leute, [
		["lucius", "Ich eröffne die Verhandlung. Der Korb steht bereit. Wir können das kurz machen."],
		["dumbledore", "Oh, bitte nicht, Lucius. Ich habe extra Popcorn mitgebracht."],
		["filch", "Der Korb steht BEREIT? Vor dem Urteil? Da ist ja schon ihr Name draufgestickt!"],
		["lucius", "Reine Höflichkeit."],
		["filch", "Die Angeklagte plädiert auf … Mau."], ["norris", "Mau."]])
	var ak := Akte.gericht(g)                   # die Akte Norris: was gestrichen ist, fehlt der Anklage
	if not ak.is_empty():
		await _szene(leute, ak)
	var lm := Leumund.gericht(g)                # der Leumund: Zeugnisse der Lehrer
	if not lm.is_empty():
		await _szene(leute, lm)
	var punkte: float = float(g.ruf.wege.get("norrisakte", {}).get("weg", []).size()) * 2.0 + float(g.ruf.wege.get("leumund", {}).get("unter", []).size()) * 2.5 + minf(45.0, float(g.ruf.rettung) * 0.45) + (25.0 if g.ruf.verdict_done() else 0.0)
	var dran := {}                              # wer schon ausgesagt hat
	for a in _anklage():
		await _szene(leute, a.v)
		var opt: Array = a.o.filter(func(x): return x[0])
		var c := 0
		if g.dev_mode == "":
			# Zeugen und Beweise tragen einen Stern und zählen am meisten; was man nicht hat, steht grau darüber
			var fehlt: Array = a.o.filter(func(x): return not x[0]).map(func(x): return FEHLT.get(x[2], x[2]))
			var info := "Stimmung im Schulrat:  [color=#%s]%s[/color]\n★ = Zeuge oder Beweis, überzeugt am meisten" % ["3f7d3a" if punkte >= 85.0 else ("c98a1b" if punkte >= 55.0 else "c0392b"), balken(clampf(punkte / 85.0, 0.0, 1.0))]
			if not fehlt.is_empty():
				info += "\n[color=#7a6a55]Hast du nicht dabei: %s[/color]" % " · ".join(fehlt)
			c = await g.choose("Was sagt Filch?", opt.map(func(x): return ("★ " if int(x[1]) >= 14 else "") + String(x[2])), info, false)
		else:
			for i in opt.size():
				if opt[i][1] > opt[c][1]:
					c = i
		g.control_lock = true
		var wahl: Array = opt[clampi(c, 0, opt.size() - 1)]
		punkte += float(wahl[1])
		for l in wahl[3]:
			dran[l[0]] = true
		await _szene(leute, wahl[3])
		g.audio.play("success" if wahl[1] >= 12 else ("pickup" if wahl[1] >= 6 else "fail"), -8.0)
	punkte += await WerWars.gericht(g, hall, leute, _szene)
	if Doppelkatze.dabei(g):                     # die falsche Mrs. Norris hat ihren Auftritt
		await Doppelkatze.gericht(g, hall, leute, _szene)
		punkte += 9.0
	for k in ZWISCHENRUF:                        # wer noch nicht dran war, ruft dazwischen
		if (k if k != "fred" else "zwillinge") in w.zeugen and not dran.has(k):
			punkte += 3.0
			await _szene(leute, ZWISCHENRUF[k])
	await _szene(leute, [
		["lucius", "GENUG! Das hier ist eine Verhandlung! Und die ganze Halle lacht!"],
		["filch", "Ich nicht, Herr Schulbeiratsvorsitzender. Ich lache nie."],
		["lucius", "Finden SIE das etwa komisch, Dumbledore?"],
		["dumbledore", "Das ist mächtig komisch, Herr Schulbeiratsvorsitzender."],
		["lucius", "Der Schulrat zieht sich zurück. Für etwa vier Sekunden."]])
	await g.cine_wait(1.2)
	var ende := "bleibt" if punkte >= 85.0 or w.has("solo") else ("glocke" if punkte >= 55.0 else "nummer8")
	print("Urteil: %.0f Punkte -> %s" % [punkte, ende])
	w["ende"] = ende
	w["urteil"] = "bleibt"
	g.perks["norris_bleibt"] = true
	match ende:
		"bleibt":
			await _szene(leute, [["lucius", "Drei zu null. Ich habe versehentlich selbst dafür gestimmt. Die Katze … bleibt."], ["filch", "Hast du gehört, meine Süße?! WIR BLEIBEN! BEIDE!"],
				["norris", "Mrrrrrrrr."], ["dumbledore", "Und zehn Punkte für … hm. In welchem Haus sind Sie eigentlich, Argus?"], ["filch", "Im Hausmeisterhaus."], ["dumbledore", "Zehn Punkte für das Hausmeisterhaus!"]])
			g.audio.play("success")
			g.erfolge.gib("frei")
			await ui.show_card("Freispruch!", "Mrs. Norris bleibt", "Lucius Malfoy verlässt die Halle. Über einen frisch gewischten Boden. Man hört es bis in den Kerker.", 4.4)
			g.add_sickel(25, "Das Hausmeisterhaus gewinnt")
		"glocke":
			await _szene(leute, [["umbridge", "Hem, hem. Bewährung. Die Katze trägt ab sofort eine GLOCKE. Damit die Kinder sie kommen hören."], ["filch", "Eine Glocke? Dann kann sie ja nie wieder schl—"],
				["norris", "Mrrr."], ["erzaehler", "Man legt ihr das Glöckchen um. Mrs. Norris sieht es an. Mrs. Norris frisst es."], ["umbridge", "…"], ["filch", "Klingt gut. Von innen."]])
			g.erfolge.gib("glocke")
			await ui.show_card("Bewährung", "Mrs. Norris bleibt. Vorerst.", "Bei jedem Schritt bimmelt es leise. Aus der Magengegend.", 4.2)
			g.add_sickel(10, "Bimmelgeld")
		_:
			await _szene(leute, [["lucius", "Die Katze namens Mrs. Norris verlässt das Schloss. Heute noch."], ["filch", "NEIN! … Moment. Die Katze NAMENS Mrs. Norris?"], ["lucius", "So steht es hier."],
				["erzaehler", "Zehn Minuten später betritt Argus Filch die Halle. Mit einer völlig anderen Katze. Sie trägt einen kleinen Schnurrbart aus Mopp."],
				["filch", "Das ist … Mister Norris. Ihr Bruder. Nummer acht."], ["lucius", "Das ist DIESELBE—"], ["dumbledore", "Willkommen in Hogwarts, Mister Norris! Zitronendrops?"], ["norris", "Miau. (tief)"]])
			g.erfolge.gib("mister")
			await ui.show_card("Verbannt!", "… und zehn Minuten später wieder da", "Mrs. Norris hat Hogwarts verlassen. Mister Norris hat ihren Korb, ihren Napf und ihre Laune übernommen.", 4.8)
	await ui.fade(1.0, 0.7)
	g.cat_pinned = false
	g.cine_end()
	g.control_lock = true
	_halle_weg()

# Gespräch mit Schnitten: Kamera zeigt, wer spricht
func _szene(leute: Dictionary, zeilen: Array) -> void:
	for z in zeilen:
		var n = leute.get(z[0])
		if n != null and is_instance_valid(n):
			var p: Vector3 = (n as Node3D).global_position
			if z[0] in ["filch", "norris"]:
				var hoch := 1.55 if z[0] == "filch" else 0.32
				g.cine_shot(p + Vector3(0.55, hoch + 0.05, -1.9 if hoch > 1.0 else -1.25), p + Vector3(0, hoch, 0), 34.0)
			elif p.y - GreatHall.AT.y > 0.3 and z[0] != "peeves":      # am Richtertisch
				g.cine_shot(p + Vector3(0.75, 1.55, 3.4), p + Vector3(0, 1.12, 0), 27.0)
			else:
				var r := (H(Vector3(0, 0, -38.0)) - p)
				r.y = 0
				r = r.normalized()
				var hh := 2.1 if z[0] == "hagrid" else 1.5
				g.cine_shot(p + r * 2.3 + Vector3(r.z, 0, -r.x) * 0.5 + Vector3(0, hh, 0), p + Vector3(0, hh - 0.05, 0), 34.0)
			if n is Npc:
				(n as Npc).talking_until = (n as Npc).t + 60.0
		elif z[0] == "erzaehler":
			g.cine_shot(H(Vector3(4.6, 2.7, -31.4)), H(Vector3(-0.4, 1.1, -39.5)), 46.0)
		await g.ui.say([z])
		g.control_lock = true
		if n is Npc and is_instance_valid(n):
			(n as Npc).talking_until = 0.0

# ================================================================ 4: Der letzte Zug
func step_zug(fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.01)
	_day()
	g._set_sky("dusk")
	var tor := Grounds.ROAD_GATE
	fresh_place(tor + Vector3(-3.6, 0, -16.0), 0.0)
	ui.show_hud(false)
	await ui.show_card("", "Der letzte Zug", "Die Koffer sind gepackt. Die Kutschen warten. Hogwarts wird leer.", 3.0)
	var schueler: Array = []
	var liste := ["s0", "g_ron", "g_harry", "g_hermine", "s2", "s5", "g_neville", "s6", "g_draco", "s1"]
	for i in liste.size():
		var p := tor + Vector3(-0.9 + (i % 2) * 1.8, 0, -20.0 - i * 2.1)
		var n := npc(liste[i], p, 0.0, "student")
		n.look_target = null
		schueler.append(n)
	# durchs offene Tor zu den Kutschen; wer dort ist, steigt ein
	g.grounds.tor_auf(true, 0.0)
	for i in schueler.size():
		schueler[i].go(_zur_kutsche(tor, schueler[i].global_position.x - tor.x, i), 1.25)
	_einsteigen(schueler)
	ui.fade(0.0, 1.0)
	ui.show_hud(true)
	g.control_lock = false
	ui.set_objective("Stell dich ans [b]Tor[/b] und sieh zu, dass sie auch wirklich gehen.")
	var platz := tor + Vector3(-3.4, 0, -4.0)
	var mk = g.add_marker(platz, 2.2)
	var da := { "v": false }
	g.skip_fn = func(): da.v = true
	await g.wait_until(func(): return da.v or g.filch.global_position.distance_to(platz) < 1.8)
	g.skip_fn = Callable()
	g.remove_marker(mk)
	ui.set_objective("")
	g.cine_begin()
	g.place_actor(g.filch, platz, PI / 2)
	g.place_actor(g.cat, platz + Vector3(0.7, 0, 0.7), PI / 2)
	var lage := ["Schöne Ferien, Mr. Filch!", "Tschüss, Mrs. Norris!"]
	if w.get("ende", "") == "nummer8":
		lage[1] = "Tschüss, MISTER Norris! *zwinker*"
	var fr := npc("fred", tor + Vector3(-0.6, 0, -9.0), 0.0, "student")
	var ge := npc("george", tor + Vector3(0.4, 0, -9.4), 0.0, "student")
	g.cine_shot(platz + Vector3(3.6, 1.9, -4.2), platz + Vector3(0.6, 1.0, 0.6), 44.0)
	await g.cine_wait(1.2)
	g.bubble(schueler[2], lage[0], 2.6, 2.0)
	await g.cine_wait(1.5)
	g.bubble(schueler[3], lage[1], 2.6, 2.0)
	await g.cine_wait(1.6)
	fr.go([platz + Vector3(1.7, 0, -0.5)], 1.5)
	ge.go([platz + Vector3(1.9, 0, 0.5)], 1.5)
	await g.cine_wait(5.0)
	fr.global_position = platz + Vector3(1.7, 0, -0.5)
	ge.global_position = platz + Vector3(1.9, 0, 0.5)
	fr.path = []
	ge.path = []
	fr.face(-PI / 2)
	ge.face(-PI / 2)
	g.cine_shot(platz + Vector3(0.2, 1.7, -3.4), platz + Vector3(1.0, 1.3, 0.1), 40.0)
	await ui.say([["fred", "Mr. Filch. Wir haben Ihnen was dagelassen."], ["george", "Im Büro. Mit Schleife."], ["filch", "Explodiert es?"], ["fred", "Nur, wenn man lacht."], ["george", "Also sind Sie sicher."]])
	g.control_lock = true
	fr.go(_zur_kutsche(tor, -0.6, 0), 1.5)
	ge.go(_zur_kutsche(tor, 0.6, 0), 1.5)
	await g.cine_move(platz + Vector3(2.6, 1.5, -3.2), platz + Vector3(0.1, 1.3, 0), platz + Vector3(-2.2, 2.2, -5.2), tor + Vector3(0, 1.2, 4.0), 5.0, 40.0, 46.0)
	await ui.say([["filch", "Weg. Alle weg. Zwei Monate keine Kinder."], ["norris", "Mrrr."], ["filch", "Kein Dreck. Kein Krach. Kein … gar nichts."], ["filch", "…"], ["filch", "Der eine hat Tschüss gesagt. Zu MIR. Muss ein Versehen gewesen sein."]])
	g.audio.play("clank", -8.0, 0.6)
	g.grounds.tor_auf(false, 2.2)
	await g.cine_wait(2.0)
	await ui.fade(1.0, 1.2)
	for n in schueler + [fr, ge]:
		if is_instance_valid(n):
			g.geht(n)
	# Abend im Büro
	_night()
	g.place_actor(g.filch, Vector3(-0.7, Y0, -62.6), PI)
	g.place_actor(g.cat, Vector3(0.6, Y0, -62.3), PI * 0.9)
	annex._update_zone()
	var paket := annex.pr("Bombenkiste", Vector3(0.7, 0.0, -61.2), 0.4)
	g.cine_shot(Vector3(2.7, Y0 + 1.9, -60.2), Vector3(-0.5, Y0 + 1.0, -63.0), 48.0)
	await ui.fade(0.0, 1.2)
	await ui.say([["filch", "Eine Kiste Stinkbomben. „Damit Ihnen nicht langweilig wird. F & G.“"], ["filch", "Unverschämtheit. Konfisziert."], ["filch", "(ganz leise) … Danke."]])
	g.control_lock = true
	await g.cine_wait(1.0)
	g.audio.play("whoosh", -4.0, 0.7)
	await ui.say([["erzaehler", "Weit im Süden steigt in dieser Nacht ein hellblaues Auto über die Wolken. Es fliegt noch etwas unsicher. Aber es übt."],
		["norris", "Mrau?"], ["filch", "Nein, meine Süße. Ein ruhiges Jahr. Das nächste wird ein ganz, ganz ruhiges Jahr."]])
	await ui.fade(1.0, 1.5)
	g.cine_end()
	ui.show_hud(false)
	g.control_lock = true
	w["jahr1"] = true
	g.story_done = true
	var enden := { "bleibt": "Freispruch – die Katze bleibt", "glocke": "Bewährung – die Katze bimmelt", "nummer8": "Verbannt – es lebe Mister Norris" }
	await Zeugnis.zeigen(g, 1)
	await ui.show_card("Ende von Jahr 1", "Filch – Sieben Jahre Hogwarts", "[b]Dein Ende:[/b] %s  (1 von 3)\n\n[b]Ansehen:[/b] %d / 100   ·   [b]Konfisziert:[/b] %d   ·   [b]Sickel:[/b] %d\n\n[font_size=20]Der Sommer gehört dir: Das Schloss bleibt offen.   Esc → Pause / Hauptmenü[/font_size]" % [enden.get(w.get("ende", "bleibt"), ""), int(g.ansehen), g.conf, g.sickel], 7.0, true)
	if is_instance_valid(paket):
		paket.queue_free()
	_day()
	ui.hide_card()
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	ui.show_hud(true)
	g.control_lock = false
	ui.fade(0.0, 0.8)

func _zur_kutsche(tor: Vector3, x: float, i: int) -> Array:
	var k: Vector3 = g.grounds.kutsche_ort(i % 3)
	return [tor + Vector3(x, 0, -1.6), tor + Vector3(x, 0, 1.8), Vector3(0.6 + 0.3 * (i % 2), tor.y, k.z - 1.0), Vector3(1.75, k.y, k.z)]

func _einsteigen(leute: Array) -> void:
	for n in leute:
		(func():
			while is_instance_valid(n) and not n.arrived():
				await g.get_tree().process_frame
			if is_instance_valid(n):
				g.audio.play("door", -20.0, 1.4)
				n.queue_free()).call()

# Sommer: frei weiterspielen oder gleich ins zweite Jahr
func step_ferien(fresh: bool) -> void:
	g.story_done = true
	if g.dev_mode != "":
		return
	if fresh:
		await _frisch(Vector3(0.4, Y0, -62.0), PI)
	var c: int = await g.choose("Und jetzt?", ["Jahr 2 beginnen", "Erst noch Sommerferien (freies Spiel)"], "Der Kalender auf dem Schreibtisch wartet. Er hat Zeit.")
	if c == 0:
		return
	var los := { "v": false }
	g.ui.toast("[b]Sommerferien![/b] Wenn du so weit bist: [b]Kalender[/b] auf dem Schreibtisch im Büro.", 5.0)
	g.add_interact({ "pos": Vector3(-1.0, Y0, -62.8), "r": 1.3, "who": "filch", "label": "Kalender umblättern (Jahr 2 beginnen)", "extra": true, "on_done": func(): los.v = true })
	await g.wait_until(func(): return los.v)
