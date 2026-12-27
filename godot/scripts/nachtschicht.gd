# Nachtschicht: Endlosmodus aus dem Hauptmenü. Von 22 bis 6 Uhr Schüler erwischen, wischen, Stinkbomben entschärfen und Peeves
# verscheuchen. Die „Ordnung" darf nicht auf null fallen. Nach jeder Nacht eine Verbesserung zur Auswahl; Bestenliste im Fortschritt.
# Schreibt NIE den Spielstand der Geschichte.
class_name Nachtschicht
extends Chapter2

const STUNDE := 22.0           # Sekunden je Stunde (22 bis 6 Uhr = 8 Stunden)
const KOMBO_ZEIT := 11.0
const RAENGE := [["Peeves (gelogen)", 99999, 99], ["Apollyon Pringle, Vorgänger", 40000, 7], ["Argus Filch, Bestform", 20000, 4], ["Ein Mopp ohne Filch", 9000, 2],
	["Mrs. Norris allein", 4000, 1], ["Rubeus Hagrid (hat Schlamm GEBRACHT)", 900, 1], ["Prof. Lockhart (hat gewunken)", 20, 1]]
const DRECK_ORTE := [Vector3(-6, 0, -15), Vector3(11, 0, -12), Vector3(-4, 0, 9), Vector3(16, 0, 3), Vector3(8, 0, 9), Vector3(-9, 0, 5), Vector3(3, 0, 16), Vector3(5, 0, -13),
	Vector3(1.4, 0, -27), Vector3(-1.6, 0, -33), Vector3(1.0, 0, -39), Vector3(-1.2, 0, -45), Vector3(1.5, 0, -52), Vector3(-15, 0, 12)]
# Kennung, Name, Erklärung
const VORTEILE := [["schleim", "Schmierseife extrastark", "Wischen geht deutlich schneller"], ["sohlen", "Filzsohlen", "Leise wie die Katze: Schüler hören dich später"],
	["blende", "Blendlaterne", "Schüler sehen dich erst aus der Nähe"], ["kombo", "Gute Laune", "Die Serie hält sechs Sekunden länger"],
	["ruhe", "Dicke Mauern", "Dreck und Schüler nagen langsamer an der Ordnung"], ["nase", "Trockenfisch für Mrs. Norris", "Sie verpetzt alle zehn Sekunden einen Schüler"],
	["kaffee", "Starker Kaffee", "Du gerätst kaum noch aus der Puste"], ["hut", "Knoblauch am Hut", "Peeves kommt nur noch halb so oft"]]

var punkte := 0
var serie := 1                 # Mehrfach-Faktor 1…5
var serie_t := 0.0
var ordnung := 100.0
var nacht := 0
var uhr := 0.0                 # Sekunden seit 22 Uhr
var dreck: Array = []          # { n, it, art, t }
var dreck_cd := 4.0
var hat := {}                  # gewählte Vorteile
var best_serie := 1
var gefangen := 0
var gewischt := 0
var pv: Peeves
var pv_cd := 0.0               # bis Peeves (wieder) kommt
var pv_ziel := Vector3.ZERO
var pv_wurf := 0.0
var pv_it = null
var nase_cd := 10.0
var ende := false

func run(_start := 0) -> void:
	castle = g.castle
	annex = Annex.new()
	g.lnode(annex)
	annex.build(g)
	annex.castle_door_meshes()
	# Türen bleiben zu: gespielt wird in Hof und Korridor
	g.tunnels_found = ["korridor", "hof"]      # Abkürzung zwischen Hof und Korridor ist bekannt
	var tun := Tunnels.new()
	g.lnode(tun)
	tun.setup(g, false)
	patrol = Patrol.new()
	g.lnode(patrol)
	patrol.setup(g)
	patrol.neben = true
	_night()
	while true:
		await _schicht()

func _schicht() -> void:
	var ui: GameUI = g.ui
	punkte = 0; serie = 1; serie_t = 0.0; ordnung = 100.0; nacht = 0; hat = {}; best_serie = 1; gefangen = 0; gewischt = 0; ende = false
	g.perks = {}
	g.stamina_mul = 1.0
	patrol.sicht = 1.0
	g.ko_ort = Vector3(0, 0, -20)
	while not ende:
		nacht += 1
		await _nacht()
		if not ende:
			await _pause_wahl()
	await _abrechnung()

func _nacht() -> void:
	var ui: GameUI = g.ui
	uhr = 0.0
	dreck_cd = 5.0
	pv_cd = 30.0 if nacht == 1 else 16.0
	g.control_lock = true
	ui.show_hud(false)
	await ui.fade(1.0, 0.3)
	fresh_place(Vector3(0.0, 0, -18.0), 0.0)
	ui.fade(1.0, 0.0)
	g.control_lock = true
	ui.show_hud(false)
	await ui.show_card("Nachtschicht", "Nacht %d" % nacht, ["Sperrstunde ist um zehn. Offiziell.", "Sie sind mehr geworden. Oder schneller. Oder beides.", "Peeves hat Freunde eingeladen. Er hat keine Freunde. Es sind trotzdem welche gekommen.",
		"Schlaf ist etwas für Leute ohne Mopp.", "Selbst die Ritterrüstungen haben Mitleid."][mini(nacht - 1, 4)], 2.4)
	ui.show_hud(true)
	ui.fade(0.0, 0.5)
	g.control_lock = false
	if nacht == 1:
		ui.tip("[b]Nachtschicht:[/b] Schüler erwischen, Dreck wischen, Stinkbomben entschärfen, Peeves verscheuchen. Schnell hintereinander gibt eine [b]Serie[/b] (bis ×5). Fällt die [b]Ordnung[/b] auf null, ist Schluss.", 9.0)
	patrol.max_active = mini(2 + (nacht + 1) / 2, 6)
	patrol.cloak_chance = minf(0.05 + 0.1 * (nacht - 1), 0.45)
	patrol.spawn_cd = 1.0
	patrol.tempo = 1.0 + 0.25 * (nacht - 1)
	patrol.active = true
	var war_gef: int = patrol.caught
	var war_weg: int = patrol.escaped
	while uhr < 8.0 * STUNDE and not ende:
		var dt: float = minf(g.get_process_delta_time(), 0.05)
		if g.state == "play" and not g.control_lock and not g.downed:
			uhr += dt
			_serie(dt)
			if patrol.caught > war_gef:
				war_gef = patrol.caught
				gefangen += 1
				_punkt(60, 7.0, g.filch.global_position)
			if patrol.escaped > war_weg:
				war_weg = patrol.escaped
				ordnung -= 6.0
				serie = 1
				g.audio.play("alert", -4.0)
				ui.toast("Einer ist entwischt! [b]−6 Ordnung[/b]", 1.8)
			_dreck_zeit(dt)
			_peeves_zeit(dt)
			_katze(dt)
			var frei: int = patrol.list.filter(func(s): return s.state == "sneak" or s.state == "flee").size()
			var zug := 0.10 * frei
			for d in dreck:
				zug += 0.6 if d.art == "bombe" else 0.21
			ordnung = clampf(ordnung - zug * dt * (0.7 if hat.has("ruhe") else 1.0) * (1.0 + 0.06 * (nacht - 1)), 0.0, 100.0)
			_tafel(frei)
			if ordnung <= 0.0:
				ende = true
		await g.get_tree().process_frame
	patrol.active = false
	ui.set_objective("")

func _uhrzeit() -> String:
	var m := int(uhr / STUNDE * 60.0)
	return "%02d:%02d" % [(22 + m / 60) % 24, m % 60 / 10 * 10]

func _tafel(frei: int) -> void:
	var farbe := "4f7d3a" if ordnung > 55.0 else ("c98a1b" if ordnung > 25.0 else "c0392b")
	g.ui.set_objective("[b]Nacht %d[/b] · %s Uhr\nOrdnung  [color=#%s]%s[/color]\n[b]%d[/b] Punkte%s\n[font_size=16]Schüler unterwegs: %d · Dreck: %d[/font_size]" % [nacht, _uhrzeit(), farbe, balken_(ordnung / 100.0), punkte,
		"   [color=#a5561b][b]Serie ×%d[/b][/color]" % serie if serie > 1 else "", frei, dreck.size()])

static func balken_(v: float, n := 14) -> String:
	var k := clampi(ceili(v * n), 0, n)
	return "█".repeat(k) + "░".repeat(n - k)

# ---- Punkte und Serie
func _serie(dt: float) -> void:
	if serie_t > 0.0:
		serie_t -= dt
		if serie_t <= 0.0:
			serie = 1

func _punkt(n: int, ord_: float, wo: Vector3) -> void:
	if serie_t > 0.0:
		serie = mini(5, serie + 1)
	best_serie = maxi(best_serie, serie)
	serie_t = KOMBO_ZEIT + (6.0 if hat.has("kombo") else 0.0)
	punkte += n * serie
	ordnung = minf(100.0, ordnung + ord_)
	if serie == 5:
		g.erfolge.gib("serie", true)
	var l := Label3D.new()
	l.text = "+%d" % (n * serie) + ("  ×%d" % serie if serie > 1 else "")
	l.font = load("res://fonts/Caladea-Bold.ttf")
	l.font_size = 64 + serie * 6
	l.pixel_size = 0.005
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.outline_size = 14
	l.modulate = Color(1.0, 0.85 - serie * 0.07, 0.35)
	l.outline_modulate = Color(0.12, 0.06, 0.03)
	g.lnode(l)
	l.global_position = wo + Vector3(0, 1.4, 0)
	var tw := l.create_tween()
	tw.tween_property(l, "global_position:y", wo.y + 2.7, 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.5).set_delay(0.6)
	tw.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.5).set_delay(0.6)
	tw.tween_callback(l.queue_free)

# ---- Dreck: Schlamm zum Wischen, Stinkbomben zum Entschärfen
func _dreck_zeit(dt: float) -> void:
	dreck_cd -= dt
	if dreck_cd <= 0.0 and dreck.size() < 4 + nacht:
		dreck_cd = randf_range(7.0, 12.0) / (1.0 + 0.16 * (nacht - 1))
		var frei: Array = DRECK_ORTE.filter(func(p): return p.distance_to(g.filch.global_position) > 6.0 and dreck.all(func(d): return d.n.global_position.distance_to(p) > 2.5))
		if not frei.is_empty():
			var p: Vector3 = (frei.pick_random() as Vector3) + Vector3(randf_range(-0.6, 0.6), 0, randf_range(-0.6, 0.6))
			if _platz(p):
				_neuer_dreck(p, "bombe" if randf() < 0.16 + 0.05 * nacht else "schlamm")
			else:
				dreck_cd = 0.5

# Liegt hier nichts im Weg (Beet, Brunnen, Bank), sodass Filch auch herankommt?
func _platz(p: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var c := CylinderShape3D.new()
	c.radius = 0.7
	c.height = 1.2
	q.shape = c
	q.collision_mask = 1
	q.transform.origin = p + Vector3(0, 0.9, 0)
	return g.get_viewport().world_3d.direct_space_state.intersect_shape(q, 1).is_empty()

func _neuer_dreck(p: Vector3, art: String) -> void:
	var n := Node3D.new()
	g.lnode(n)
	n.global_position = p
	var d := { "n": n, "art": art, "it": null, "mk": null }
	if art == "bombe":
		n.add_child(HdProps.make("Stinkbombe", Vector3(0, 0.25, 0), randf() * TAU, { "scale": 1.5 }))
		var f := FogVolume.new()
		f.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
		f.size = Vector3(5.0, 3.0, 5.0)
		var fm := FogMaterial.new()
		fm.density = 0.6
		fm.albedo = Color(0.45, 0.62, 0.15)
		fm.emission = Color(0.03, 0.05, 0.0)
		fm.edge_fade = 0.6
		f.material = fm
		f.position.y = 0.9
		n.add_child(f)
		g.audio.play("splat", -6.0, 0.7)
	else:
		var m := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2(2.5, 2.1)
		m.mesh = pm
		var mt := Prints.material(Prints.puddle(), [Color(0.20, 0.13, 0.06, 0.97), Color(0.24, 0.36, 0.08, 0.95), Color(0.36, 0.10, 0.28, 0.95)].pick_random())
		mt.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
		mt.roughness = 0.12
		m.material_override = mt
		m.position.y = 0.03
		m.rotation.y = randf() * TAU
		n.add_child(m)
	d.mk = g.add_marker(p, 1.7 if art == "bombe" else 1.4)
	d.it = g.add_interact({ "pos": p, "r": 1.7, "who": "filch", "hold": 1.0 if art == "bombe" else 1.5, "label": "Stinkbombe entschärfen" if art == "bombe" else "Aufwischen", "anim": "tinker" if art == "bombe" else "",
		"on_progress": func(k: float): if art != "bombe" and is_instance_valid(n): n.scale = Vector3.ONE * (1.0 - 0.7 * k), "on_done": func():
			dreck.erase(d)
			g.remove_marker(d.mk)
			gewischt += 1
			g.audio.play("pickup" if art == "bombe" else "mop", -2.0)
			_punkt(45 if art == "bombe" else 25, 8.0 if art == "bombe" else 5.0, p)
			n.queue_free() })
	dreck.append(d)

func _alles_weg() -> void:
	for d in dreck:
		g.remove_interact(d.it)
		g.remove_marker(d.mk)
		d.n.queue_free()
	dreck.clear()
	patrol.clear()
	_peeves_weg()

# ---- Peeves wirft mit Schlamm, bis man ihn beleidigt
func _peeves_weg() -> void:
	if pv_it != null:
		g.remove_interact(pv_it)
		pv_it = null
	if is_instance_valid(pv):
		pv.queue_free()
	pv = null

func _peeves_zeit(dt: float) -> void:
	if pv == null:
		pv_cd -= dt
		if pv_cd > 0.0:
			return
		pv = Peeves.new()
		g.lnode(pv)
		pv.global_position = Vector3(randf_range(-10, 10), 7.0, randf_range(-10, 12))
		pv_ziel = Vector3(0, 2.4, 0)
		pv_wurf = 5.0
		g.audio.play("cackle", 0.0)
		g.ui.toast("[b]Peeves![/b] Stell dich unter ihn und beleidige ihn, dann haut er ab.", 2.6)
		pv_it = g.add_interact({ "pos": func(): return Vector3(pv.global_position.x, 0, pv.global_position.z) if is_instance_valid(pv) else Vector3(0, -999, 0), "r": 2.6, "who": "filch", "label": "Peeves beleidigen",
			"on_done": func():
				pv_it = null
				g.bubble(g.filch, ["Du durchsichtiger PFUSCHER!", "Dich hat nicht mal ein GRAB gewollt!", "Du SPUKST wie eine Gardine!", "Geh doch heim! Ach nee – DU HAST KEINS!", "Selbst der Kopflose hat mehr HIRN!"].pick_random(), 2.0, 2.1)
				g.audio.play("cackle", -4.0, 1.4)
				_punkt(80, 6.0, g.filch.global_position)
				var alt := pv
				pv = null
				pv_cd = randf_range(24.0, 36.0) * (2.0 if hat.has("hut") else 1.0) / (1.0 + 0.1 * (nacht - 1))
				g.bubble(alt, ["Gemein! GEMEIN! Ich sag’s dem Baron!", "Das merk ich mir, Filchi!", "Pff! Hier riecht’s eh!"].pick_random(), 1.8, 1.7)
				var tw := alt.create_tween()
				tw.tween_interval(0.9)
				tw.tween_property(alt, "global_position:y", 14.0, 1.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
				tw.tween_callback(alt.queue_free) })
		return
	pv.look_at_target = g.filch
	pv.global_position = pv.global_position.move_toward(pv_ziel, dt * 3.0)
	if pv.global_position.distance_to(pv_ziel) < 0.3:
		var q: Vector3 = DRECK_ORTE.pick_random()
		pv_ziel = q + Vector3(0, 2.5, 0)
		if (q.z < -21.0) != (pv.global_position.z < -21.0):       # zwischen Hof und Korridor nur durchs Tor
			pv_ziel = Vector3(0, 2.4, -24.0 if q.z < -21.0 else -17.0)
	pv_wurf -= dt
	if pv_wurf <= 0.0 and dreck.size() < 6 + nacht and _platz(Vector3(pv.global_position.x, 0, pv.global_position.z)):
		pv_wurf = randf_range(7.0, 10.0)
		g.bubble(pv, ["Platsch!", "Upsi!", "Für dich, Filchi!", "Schlamm-Schlamm-SCHLAMM!"].pick_random(), 1.4, 1.7)
		g.audio.play("splat", -2.0)
		_neuer_dreck(Vector3(pv.global_position.x, 0, pv.global_position.z), "schlamm")

func _katze(dt: float) -> void:
	if not hat.has("nase"):
		return
	nase_cd -= dt
	if nase_cd > 0.0:
		return
	nase_cd = 10.0
	for s in patrol.list:
		if s.state == "sneak" and is_instance_valid(s.npc):
			g.audio.play("meow", -2.0, 1.1)
			var mk: Dictionary = g.add_marker(s.npc.global_position, 2.4)
			g.get_tree().create_timer(4.0).timeout.connect(func(): g.remove_marker(mk))
			return

# ---- Zwischen den Nächten
func _pause_wahl() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	g.audio.play("success")
	var plus := 100 * nacht + int(ordnung) * 2
	punkte += plus
	if nacht >= 3:
		g.erfolge.gib("schicht", true)
	await ui.fade(1.0, 0.8)
	_alles_weg()
	ui.show_hud(false)
	await ui.show_card("Sechs Uhr. Hahn kräht. Filch auch.", "Nacht %d geschafft" % nacht, "Ordnung am Morgen: %d %%   ·   Zulage: +%d\n[b]%d Punkte[/b]" % [int(ordnung), plus, punkte], 2.6)
	g.control_lock = true
	ordnung = minf(100.0, ordnung + 35.0)
	var offen: Array = VORTEILE.filter(func(v): return not hat.has(v[0]))
	offen.shuffle()
	offen = offen.slice(0, 3)
	if offen.is_empty():
		return
	var info := ""
	for v in offen:
		info += "[b]%s:[/b] %s\n" % [v[1], v[2]]
	var c: int = await g.choose("Was nimmst du mit?", offen.map(func(v): return v[1]), info.strip_edges(), false)
	g.control_lock = true
	var id: String = offen[clampi(c, 0, offen.size() - 1)][0]
	hat[id] = true
	if id in ["schleim", "sohlen"]:
		g.perks[id] = true
	if id == "kaffee":
		g.stamina_mul = 0.25
	if id == "blende":
		patrol.sicht = 0.6

# ---- Schluss: Rangliste
func _liste() -> Array:
	var p: Dictionary = g._progress()
	return p.get("schicht", [])

func _abrechnung() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	g.audio.play("fail")
	await g.wait(0.6)
	await ui.fade(1.0, 0.9)
	_alles_weg()
	ui.show_hud(false)
	var eigene := _liste()
	eigene.append({ "p": punkte, "n": nacht, "jetzt": true })
	eigene.sort_custom(func(a, b): return int(a.p) > int(b.p))
	eigene = eigene.slice(0, 8)
	var alle: Array = eigene.map(func(e): return ["Filch (du)", int(e.p), int(e.n), e.get("jetzt", false)]) + RAENGE.map(func(r): return [r[0], r[1], r[2], false])
	alle.sort_custom(func(a, b): return a[1] > b[1])
	for e in eigene:
		e.erase("jetzt")
	var pd: Dictionary = g._progress()
	pd["schicht"] = eigene
	g._store_progress(pd)
	var info := "Erwischt: %d   ·   Gewischt: %d   ·   Beste Serie: ×%d\n\n" % [gefangen, gewischt, best_serie]
	for i in mini(9, alle.size()):
		var z := "%d.  %s – [b]%d[/b] · Nacht %d" % [i + 1, alle[i][0], alle[i][1], alle[i][2]]
		info += ("[b][color=#8a2b12]%s[/color][/b]\n" % z) if alle[i][3] else z + "\n"
	if g.dev_mode != "":
		print("DEV: Schicht vorbei: %d Punkte, Nacht %d, %s" % [punkte, nacht, _uhrzeit()])
	var c: int = await g.choose("Schicht vorbei: %d Punkte" % punkte, ["Noch eine Schicht", "Hauptmenü"], info.strip_edges(), false)
	g.control_lock = true
	if c == 1:
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
