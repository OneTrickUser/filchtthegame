# Angeln am Schwarzen See: vom Steg hinterm Bootshaus. Fische gibt es wenige; dafür kommt alles hoch, was Schüler seit Jahrzehnten versenkt haben.
# Auswerfen (E halten) → warten → zubeißen lassen (E) → drillen (E halten = kurbeln, loslassen = nachgeben). Fangbuch in ruf.wege.an.
# Und irgendwo da unten wohnt der Riesenkrake.
class_name Angeln
extends Node3D

const WUERMER := 6                      # Würmer je Tag
const LETZTE := "an_n"
# id: [Name, Requisite, Größe, Häufigkeit, Kraft 0…1, Wert (Sickel), Filchs Zeile, nur ab Kapitel]
const FANG := {
	"rotauge": ["Rotauge", "Fisch_Rotauge", 1.0, 16, 0.35, 2, "Rote Augen, kaltes Blut, guckt vorwurfsvoll. Könnte Verwandtschaft sein.", 0],
	"hecht": ["Hecht", "Fisch_Hecht", 1.1, 8, 0.85, 5, "HA! Siebzig Zentimeter Zähne und schlechte Laune! … Fast schade drum.", 0],
	"aal": ["Aal", "Fisch_Aal", 1.0, 10, 0.55, 3, "Halt still, du glitschiges … wie Malfoy. Genau wie Malfoy.", 0],
	"raeucher": ["Räucherfisch", "Fisch_Rotauge", 0.9, 4, 0.1, 3, "Der ist schon GERÄUCHERT. Wer … wer WOHNT da unten?!", 0],
	"stiefel_l": ["Stiefel (links)", "Stiefel_Alt", 1.0, 9, 0.2, 0, "Ein Stiefel. Natürlich ein Stiefel. Es ist IMMER ein Stiefel.", 0],
	"stiefel_r": ["Stiefel (rechts)", "Stiefel_Alt", 1.0, 6, 0.2, 0, "Noch ein Stiefel. Moment. Das ist der ANDERE.", 0],
	"post": ["Flaschenpost", "Flaschenpost", 1.0, 9, 0.15, 0, "", 0],
	"erinnermich": ["Erinnermich", "Erinnermich", 1.2, 5, 0.1, 3, "Es ist rot. Es hat was vergessen. Oder ich. Was war das denn … nein. Weg.", 0],
	"grindeloh": ["Grindeloh", "Grindeloh", 1.0, 7, 0.95, 0, "", 0],
	"tasse": ["Teetasse, heil", "Teetasse", 1.3, 5, 0.1, 1, "Nicht mal ein Sprung drin. Trelawney hat wohl was gesehen, das ihr nicht gepasst hat.", 0],
	"topf": ["Nachttopf", "Nachttopf", 1.0, 5, 0.3, 1, "Ein NACHTTOPF. Voll. … Mit Seewasser. Ich HOFFE, mit Seewasser.", 0],
	"zahn": ["Fremdes Gebissteil", "Muell_Zahn", 1.6, 4, 0.05, 1, "Ein Zahn. Meiner ist es nicht. Ich hab nachgezählt. Ging schnell.", 0],
	"schal": ["Hausschal, klatschnass", "Fund_Schal", 1.2, 7, 0.2, 0, "Gute Wolle. Drei Kilo Wasser. Den hat keiner VERLOREN, den hat einer VERLOREN GEHABT.", 0],
	"heft": ["Hausaufgaben (versenkt)", "Heft", 1.2, 7, 0.1, 2, "„Mein Aufsatz ist leider in den See gefallen.“ Dreißig Zentimeter Zaubertränke. ICH HAB IHN. Snape wird WEINEN vor Glück.", 0],
	"besen": ["Schulbesen, abgesoffen", "Besen", 0.8, 5, 0.5, 4, "Ein Besen. Und kein Schüler dran. Hab extra noch mal nachgeguckt.", 0],
	"bart": ["Falscher Bart", "Falscher_Bart", 1.2, 5, 0.1, 2, "Ein BART. Zwei Fuß lang, weiß, riecht nach Weasley. Beweisstück!", 7],
	"ei": ["Goldenes Ei", "Goldenes_Ei", 0.9, 4, 0.5, 8, "Pures Gold! Mal aufmachen … AAAH! ZU! ZU! MACH ES ZU!", 7],
	"globus": ["Globus", "Globus", 0.7, 3, 0.4, 3, "Die ganze Welt. Nass. Voller Schlamm. Ja. Kommt hin.", 0],
}
const POST := [
	"„Wer das findet, ist doof.“ … Gezeichnet: F. und G. Weasley, zweites Schuljahr. Ich BIN nicht … GRRR!",
	"„Liebe Wasserleute, bitte schickt mir einen Freund. Er muss nicht schwimmen können.“ Keine Unterschrift. … Kleine Schrift. … Hm.",
	"„HILFE! Bin auf einer einsamen Insel! Hier gibt es nur Fisch! Kommt schnell! PS: Der Fisch ist gut. Kommt langsam.“",
	"„Beschwerde. Jemand wirft STIEFEL in unser Wohnzimmer. Mit wässrigen Grüßen, das Wasservolk.“ … Endlich jemand, der mich versteht.",
	"„An den Hausmeister: Der See ist undicht. Oben kommt Licht rein.“ Das ist von Lovegood. Das MUSS von Lovegood sein.",
]
const SITZ := Vector3(64.0, 0.12, 75.35)
const KATZE := Vector3(64.62, 0.12, 75.55)
const TESTFANG := "FANG"               # Umgebungsvariable für Tests

var g
var fr
var it = null
var laeuft := false
var phase := ""
var kam: Camera3D
var rute: Node3D
var rm: Array = []                      # biegsame Materialien der Rute
var pose: Node3D                        # Schwimmer
var schnur: MeshInstance3D
var haken: Node3D                       # Fang am Haken
var haken_h := 0.0                      # 0 = am Schwimmer, 1 = hochgezogen
var biegung := 0.0
var biegung_ziel := 0.0
var ziel := Vector3.ZERO                # Wasserstelle
var tauch := 0.0
var t := 0.0
var ausgeworfen := false
var kasten: PanelContainer
var titel: Label
var balken: ProgressBar
var balken2: ProgressBar
var balken_text: Label
var gruen: ColorRect
var krake: Node3D
var deko: Node3D
var alt_katze := Vector3.ZERO
var rng := RandomNumberGenerator.new()

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Angeln"
	rng.randomize()
	if g.grounds == null:
		return
	deko = Node3D.new()
	add_child(deko)
	var y := Grounds.Y
	deko.add_child(HdProps.make("Kiste", Vector3(SITZ.x, y + SITZ.y - 0.01, SITZ.z), 0.1, { "size": Vector3(0.62, 0.42, 0.44) }))
	deko.add_child(HdProps.make("Eimer", Vector3(63.35, y + 0.13, 75.5), 0.6))
	deko.add_child(HdProps.make("Wurmdose", Vector3(63.42, y + 0.13, 75.05), 0.2, { "scale": 1.15 }))
	if not _eis():                          # der See plätschert leise ans Ufer
		var pl := AudioStreamPlayer3D.new()
		pl.stream = load("res://audio/meer.wav")
		pl.bus = "Effekte"
		pl.pitch_scale = 1.35
		pl.volume_db = -14.0
		pl.unit_size = 9.0
		pl.max_distance = 42.0
		pl.autoplay = true
		deko.add_child(pl)
		pl.position = Vector3(64.0, y, 79.0)
	else:
		deko.add_child(HdProps.make("Eisloch", Vector3(64.0, y - 0.085, 78.6), 0.4))
	spawn()

func _eis() -> bool:
	return g.grounds != null and g.grounds.winter

func buch() -> Dictionary:
	if not g.ruf.wege.has("an"):
		g.ruf.wege["an"] = {}
	return g.ruf.wege["an"]

func arten() -> int:
	return buch().keys().filter(func(k): return FANG.has(k)).size()

func rest() -> int:
	return maxi(0, WUERMER - int(g.day_done.get(LETZTE, 0)))

func _da() -> bool:
	return g.grounds != null and g.story_done

func liste() -> Array:
	if not _da():
		return []
	return [{ "id": "angeln", "title": "Angeln am Schwarzen See", "area": "grounds", "status": "open" if rest() > 0 else "done", "pay": "was man herauszieht", "spawn": Callable(),
		"desc": "Hinterm Bootshaus steht eine Kiste auf dem Steg und eine Rute dabei. Würmer für heute: %d. Fangbuch: %d von %d%s." % [rest(), arten(), FANG.size(), " · Der Krake grüßt" if int(g.ruf.wege.get("an_krake", 0)) >= 3 else ""] }]

func spawn() -> void:
	if it != null or g.grounds == null:
		return
	it = g.add_interact({ "pos": Vector3(64.0, Grounds.Y + 0.12, 74.6), "r": 1.6, "who": "filch", "label": func(): return "Angeln (noch %d %s)" % [rest(), "Wurm" if rest() == 1 else "Würmer"],
		"immer": true, "cond": func(): return _da() and not laeuft and rest() > 0, "on_done": func(): await spielen() })

# ---------------- Ablauf ----------------
func spielen() -> void:
	if laeuft:
		return
	laeuft = true
	g.control_lock = true
	await g.ui.fade(1.0, 0.3)
	_aufbau()
	g.ui.fade(0.0, 0.5)
	if not g.ruf.wege.has("an_da"):
		g.ruf.wege["an_da"] = 1
		await g.say([["filch", "Vierhundert Schüler. Und KEINER kommt freiwillig ans Wasser, wenn ich hier sitze. Herrlich."], ["norris", "Mrrau?"],
			["filch", "Ja, meine Süße. Für dich auch einen. Der Wurm ist von Hagrid. Frag nicht, wie groß der VORHER war."]])
		g.control_lock = true
		g.ui.tip("[b]%s halten[/b]: ausholen, loslassen: werfen. Geht der Schwimmer [b]ganz[/b] unter: %s drücken. Dann kurbeln, aber die Schnur nicht überspannen." % [_e(), _e()], 9.0)
	while rest() > 0 and is_inside_tree():
		if not await _ausholen():
			break
		g.day_done[LETZTE] = int(g.day_done.get(LETZTE, 0)) + 1
		if await _warten():
			var id := _was()
			if id == "krake":
				await _krake()
			elif await _drill(float(FANG[id][4])):
				await _fang(id)
			else:
				await _weg()
		_einholen()
	if not is_inside_tree():
		return
	if rest() == 0:
		await g.say([["filch", ["Keine Würmer mehr. Morgen wieder. Die laufen ja nicht weg. Na ja. Doch. Langsam.", "Dose leer. Schluss. Da oben schreit eh schon wieder einer.", "Das war der letzte Wurm. Er hat tapfer gekämpft."][rng.randi() % 3]]])
	g.control_lock = true
	await g.ui.fade(1.0, 0.3)
	_abbau()
	g.ui.fade(0.0, 0.4)
	g.control_lock = false
	laeuft = false

func _aufbau() -> void:
	var y := Grounds.Y
	var f = g.filch
	alt_katze = g.cat.global_position
	f.setzen(Vector3(SITZ.x, y + SITZ.y, SITZ.z + 0.05), 0.0, 0.43)
	f.rig.angel = 1.0
	if f.lantern:
		f.lantern.at_hip = true
	g.cat_pinned = true
	g.place_actor(g.cat, Vector3(KATZE.x, y + KATZE.y + 0.02, KATZE.z), 0.25)
	kam = Camera3D.new()
	kam.fov = 50.0
	kam.near = 0.05
	kam.far = 1500.0
	add_child(kam)
	_kam_soll(true)
	kam.current = true
	rute = HdProps.make("Angelrute", Vector3.ZERO)
	rute.lod_bias = 128.0
	rute.extra_cull_margin = 4.0
	rm.clear()
	for s in rute.mesh.get_surface_count():
		var m: Material = rute.get_active_material(s).duplicate()
		rute.set_surface_override_material(s, m)
		rm.append(m)
	add_child(rute)
	pose = HdProps.make("Schwimmer", Vector3.ZERO, 0.0, { "scale": 1.7 })
	add_child(pose)
	schnur = MeshInstance3D.new()
	schnur.mesh = ImmediateMesh.new()
	schnur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.82, 0.82, 0.76)
	sm.roughness = 0.4
	sm.cull_mode = BaseMaterial3D.CULL_DISABLED
	schnur.material_override = sm
	add_child(schnur)
	_kasten_bauen()
	ausgeworfen = false
	phase = "bereit"

func _abbau() -> void:
	for n in [kam, rute, pose, schnur, haken, kasten, krake]:
		if is_instance_valid(n):
			n.queue_free()
	kam = null; rute = null; pose = null; schnur = null; haken = null; kasten = null; krake = null
	phase = ""
	g.camera.current = true
	var f = g.filch
	f.rig.angel = 0.0
	f.aufstehen()
	g.place_actor(f, Vector3(64.0, Grounds.Y + 0.2, 74.2), PI)
	g.cat_pinned = false
	g.place_actor(g.cat, Vector3(64.4, Grounds.Y + 0.2, 73.6), PI)
	g.set_camera_behind(f)

func _kasten_bauen() -> void:
	var ui = g.ui
	kasten = PanelContainer.new()
	kasten.add_theme_stylebox_override("panel", ui.parchment(0.93))
	ui.place(kasten, Control.PRESET_CENTER_BOTTOM, -240, -60, 240, -60)
	kasten.grow_vertical = Control.GROW_DIRECTION_BEGIN
	kasten.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	titel = ui.lbl(24, Color(0.3, 0.16, 0.07), ui.font_b)
	titel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	titel.custom_minimum_size = Vector2(560, 0)
	v.add_child(titel)
	balken = ui.bar(Color(0.80, 0.30, 0.16), 440, 20)
	balken.max_value = 1.0
	balken.step = 0.0
	gruen = ColorRect.new()                 # guter Bereich
	gruen.color = Color(0.25, 0.55, 0.2, 0.45)
	gruen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gruen.anchor_left = 0.30
	gruen.anchor_right = 0.78
	gruen.anchor_bottom = 1.0
	balken.add_child(gruen)
	v.add_child(balken)
	balken_text = ui.lbl(17, Color(0.35, 0.24, 0.14), ui.font_r)
	balken_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(balken_text)
	balken2 = ui.bar(Color(0.25, 0.45, 0.62), 440, 12)
	balken2.max_value = 1.0
	balken2.step = 0.0
	v.add_child(balken2)
	kasten.add_child(v)
	ui.hud.add_child(kasten)

func _zeige(text: String, wert := -1.0, unter := "", weit := -1.0, zone := false) -> void:
	if not is_instance_valid(kasten):
		return
	kasten.visible = text != ""
	titel.text = text
	balken.visible = wert >= 0.0
	balken.value = maxf(wert, 0.0)
	gruen.visible = zone
	balken_text.visible = unter != ""
	balken_text.text = unter
	balken2.visible = weit >= 0.0
	balken2.value = maxf(weit, 0.0)
	kasten.size.y = 0.0

func _e() -> String:
	return g.settings.name_von("interact")

func _haelt() -> bool:
	return Input.is_action_pressed("interact") or Input.is_action_pressed("jump")

func _tick() -> float:
	await g.get_tree().process_frame
	return minf(g.get_process_delta_time(), 0.05)

# ---------------- Auswerfen ----------------
func _ausholen() -> bool:
	phase = "bereit"
	while _haelt():
		await _tick()
	while is_inside_tree():
		await _tick()
		_zeige("[%s] halten: auswerfen     [%s] Schluss für heute" % [_e(), g.settings.name_von("switch")], -1.0, "%d %s in der Dose  ·  Fangbuch %d von %d" % [rest(), "Wurm" if rest() == 1 else "Würmer", arten(), FANG.size()])
		if Input.is_action_pressed("switch"):
			return false
		if _haelt():
			break
	phase = "ausholen"
	var k := 0.0
	var rt := 0.0
	while _haelt() and is_inside_tree():
		rt += await _tick()
		k = 0.5 - 0.5 * cos(rt * 2.6)
		_zeige("Loslassen!", k, "schwach                                             weit")
		g.filch.rig.angel_heb = 0.35 + 0.65 * k
	g.audio.play("whoosh", -2.0, 1.3)
	var weit := 0.0 if _eis() else k
	ziel = Vector3(64.0 + (0.0 if _eis() else rng.randf_range(-1.6, 1.6)), Grounds.Y - 0.085, 78.6 if _eis() else 79.6 + weit * 6.0)
	var von := _spitze()
	phase = "flug"
	g.filch.rig.angel_heb = 0.0
	ausgeworfen = true
	_zeige("")
	var f := 0.0
	while f < 1.0 and is_inside_tree():
		f = minf(1.0, f + await _tick() / 0.75)
		pose.global_position = von.lerp(ziel, f) + Vector3.UP * sin(f * PI) * (0.5 + weit * 1.8)
		pose.rotation.x = f * 9.0
	pose.rotation = Vector3.ZERO
	_platsch(ziel, 0.5)
	return is_inside_tree()

# Schwimmer schaukelt; zuppeln (täuschen) und beißen (ganz weg)
func _warten() -> bool:
	phase = "warten"
	tauch = 0.0
	var bis := rng.randf_range(2.2, 6.5)
	var zupf := rng.randf_range(0.9, 2.0)
	while is_inside_tree():
		var d: float = await _tick()
		bis -= d
		zupf -= d
		tauch = move_toward(tauch, 0.0, d * 0.5)
		_zeige("Warten …", -1.0, "Erst wenn der Schwimmer GANZ weg ist.")
		if zupf <= 0.0 and bis > 0.7:
			zupf = rng.randf_range(0.8, 2.2)
			tauch = 0.055
			g.audio.play("click", -14.0, 0.7)
			_ring(pose.global_position, 0.35)
		if _neu():
			_zeige("Zu früh!", -1.0, "Da hat nur einer dran geschnuppert.")
			g.audio.play("fail", -8.0)
			tauch = -0.05
			await g.wait(1.1)
			while _haelt():
				await _tick()
			bis = maxf(bis, rng.randf_range(2.0, 4.5))
			zupf = 1.2
		if bis <= 0.0:
			break
	if not is_inside_tree():
		return false
	# Biss
	phase = "biss"
	g.audio.play("splat", -4.0, 0.7)
	g.audio.play("alert", -10.0, 1.3)
	_platsch(ziel, 0.8)
	biegung_ziel = 0.45
	var f := 0.0
	while f < 1.25 and is_inside_tree():
		f += await _tick()
		tauch = minf(0.42, tauch + 0.06)
		_zeige("JETZT!  [%s]" % _e(), 1.0 - f / 1.25)
		if _neu():
			return true
	biegung_ziel = 0.0
	_zeige("Weg.")
	await g.say([["filch", ["Gefressen und abgehauen. Wie beim Festessen.", "Der Wurm ist weg, der Fisch ist weg, und ich sitz hier. Wie IMMER.", "Zu langsam. Früher war ich … nein. War ich nie."][rng.randi() % 3]]])
	g.control_lock = true
	return false

var _war := false
func _neu() -> bool:                      # Taste frisch gedrückt (auch vom Testläufer)
	var h := _haelt()
	var n := h and not _war
	_war = h
	return n

# ---------------- Drill ----------------
func _drill(kraft: float) -> bool:
	phase = "drill"
	var spann := 0.45
	var fern := 1.0
	var zug := 0.0
	var zug_t := 0.0
	var schlaff := 0.0
	var ueber := 0.0
	var klick := 0.0
	var start := ziel
	while is_inside_tree():
		var d: float = await _tick()
		zug_t -= d
		if zug_t <= 0.0:
			zug_t = rng.randf_range(0.5, 1.5)
			zug = rng.randf_range(0.0, 1.0) * kraft if rng.randf() < 0.65 else 0.0
			if zug > 0.35:
				_platsch(pose.global_position, 0.4 + zug * 0.5)
				g.audio.play("splat", -14.0 + zug * 6.0, 1.2)
		var h := _haelt()
		spann += ((0.62 + zug * 0.75) if h else (-0.72 + zug * 0.85)) * d
		spann = clampf(spann, 0.0, 1.06)
		if h:
			fern -= d * (0.24 - 0.10 * kraft) * (1.0 if spann > 0.28 else 0.35)
			klick -= d
			if klick <= 0.0:
				klick = 0.11
				g.audio.play("click", -13.0, 1.5 + spann * 0.4)
		else:
			fern = minf(1.0, fern + d * zug * 0.10)
		ueber = ueber + d if spann > 0.97 else maxf(0.0, ueber - d)
		schlaff = schlaff + d if spann < 0.06 else 0.0
		_zeige("Kurbeln!" if spann < 0.78 else "NACHLASSEN!", spann, "Schnur: im grünen Bereich halten", 1.0 - fern, true)
		balken.modulate = Color(1.5, 0.7, 0.6) if spann > 0.85 else Color.WHITE
		biegung_ziel = 0.18 + spann * 0.62
		g.filch.rig.angel_heb = 0.25 + (0.45 if h else 0.0) + zug * 0.2
		var nah := Vector3(64.0, start.y, 78.6 if _eis() else 77.4)
		pose.global_position = start.lerp(nah, 1.0 - fern) + Vector3(sin(t * 2.3) * zug * 0.8 * (0.2 if _eis() else 1.0), 0, 0)
		tauch = 0.30
		if ueber > 0.35:
			g.audio.play("clank", -4.0, 1.7)
			_zeige("Schnur gerissen!")
			return false
		if schlaff > 1.6:
			_zeige("Abgehauen!")
			return false
		if fern <= 0.0:
			return true
	return false

func _weg() -> void:
	biegung_ziel = 0.0
	g.audio.play("fail", -4.0)
	pose.visible = false
	await g.say([["filch", ["SO GROSS war der! SO! … Hat keiner gesehen. Hat wieder KEINER gesehen!", "Verdammtes Mistvieh! … Entschuldige, meine Süße.", "Und weg. Schwamm zuletzt Richtung Slytherin. Passt."][rng.randi() % 3]], ["norris", "Mrr."]])
	g.control_lock = true

func _was() -> String:
	var test := OS.get_environment(TESTFANG)
	if test != "":
		return test
	var ges := 0
	for k in buch().values():
		ges += int(k)
	if not g.day_done.has("an_krake") and ges >= 3 and (rng.randf() < 0.16 or (ges >= 6 and not g.ruf.wege.has("an_krake"))):
		return "krake"
	var topf: Array = []
	for id in FANG:
		var e: Array = FANG[id]
		if int(g.chapter) < int(e[7]) or (id == "stiefel_r" and not buch().has("stiefel_l")):
			continue
		var n := int(e[3]) * (3 if not buch().has(id) else 1)       # Neues beißt lieber
		for i in n:
			topf.append(id)
	return topf[rng.randi() % topf.size()]

# ---------------- Fang ----------------
func _fang(id: String) -> void:
	phase = "fang"
	var e: Array = FANG[id]
	var b := buch()
	var neu := not b.has(id)
	b[id] = int(b.get(id, 0)) + 1
	Bilanz.plus(g, "fisch", 1)
	_haengen(id)
	biegung_ziel = 0.30
	g.filch.rig.angel_heb = 0.9
	_zeige("")
	_platsch(pose.global_position, 1.0)
	g.audio.play("splat", 0.0, 0.8)
	var f := 0.0
	while f < 1.0 and is_inside_tree():
		f = minf(1.0, f + await _tick() / 1.1)
		haken_h = smoothstep(0.0, 1.0, f)
	if not is_inside_tree():
		return
	g.audio.play("success" if neu else "pickup", -4.0)
	g.ui.show_card("Neu im Fangbuch  ·  %d von %d" % [arten(), FANG.size()] if neu else "Schon wieder", e[0], "", 2.2)
	await g.wait(1.0)
	match id:
		"post":
			var n := int(g.ruf.wege.get("an_post", 0))
			g.ruf.wege["an_post"] = n + 1
			await g.say([["filch", "Eine Flasche. Mit was drin. … Papier. Schade."], ["filch", POST[n % POST.size()]]])
		"grindeloh":
			await _grindeloh()
		"stiefel_l", "stiefel_r":
			await g.say([["filch", e[6]]])
			if b.has("stiefel_l") and b.has("stiefel_r") and not g.ruf.wege.has("an_paar"):
				g.ruf.wege["an_paar"] = 1
				await g.say([["filch", "Links … und rechts. Ein PAAR! Und … Größe passt! Seit 1974 hab ich keine neuen Stiefel mehr gehabt!"], ["norris", "Mrau!"], ["filch", "Die riechen nicht nach Fisch. Die riechen nach ERFOLG."]])
				g.add_sickel(10, "Neue Stiefel gespart")
				g.add_ansehen(3.0, "Filch trägt neue Stiefel. Es quietscht noch.")
			else:
				g.add_conf(1, "riemen")
		"schal":
			await g.say([["filch", e[6]]])
			g.add_conf(1, "schal")
		"ei":
			g.audio.play("heulen", 0.0, 1.5)
			g.cam_shake = 0.6
			await g.say([["filch", e[6]], ["norris", "MRAAAU!"]])
			g.add_sickel(int(e[5]), "Goldenes Ei (Mr. Bagman zahlt Finderlohn, damit es ZU bleibt)")
		"rotauge", "hecht", "aal", "raeucher":
			await g.say([["filch", e[6]]])
			await _fisch(e)
		_:
			await g.say([["filch", e[6]]])
			if int(e[5]) > 0:
				g.add_sickel(int(e[5]), e[0])
	g.control_lock = true
	if neu and arten() == FANG.size():
		await g.say([["filch", "Alles. Ich hab ALLES herausgeholt, was die in hundert Jahren reingeworfen haben. … Morgen werfen sie wieder was rein."]])
		g.control_lock = true
		g.erfolge.gib("fangbuch")
		g.add_sickel(25, "Der See ist sauber. Fast.")

func _fisch(e: Array) -> void:
	var c: int = await g.choose(e[0], ["Für Mrs. Norris", "An die Küche verkaufen (%d Sickel)" % int(e[5]), "In den Eimer (aufheben)"], "Mrs. Norris hat sich noch nie so für deine Arbeit interessiert.", false)
	g.control_lock = true
	match c:
		0:
			g.audio.play("schnurren", -4.0)
			g.stamina = 1.0
			Zeugnis.plus(g, "katze", 1)
			if is_instance_valid(haken):
				haken.queue_free()
				haken = null
			await g.say([["norris", "Mrrrr. *schmatz* Mrrrrrr."], ["filch", ["Mit Kopf. Sie isst ihn mit KOPF. Meine Königin.", "Langsam, meine Süße. Den nimmt dir keiner weg. Den NIMMT dir keiner weg!", "Da. Der Dank einer ehrlichen Kreatur. Sie hat mich nur ganz leicht gebissen."][rng.randi() % 3]]])
		1:
			g.add_sickel(int(e[5]), "%s für die Küche" % e[0])
		2:
			g.items["fisch"] = int(g.items.get("fisch", 0)) + 1
			g.ui.toast("Im Eimer: %d Fisch%s. Wer weiß, wer noch Hunger hat …" % [int(g.items.fisch), "" if int(g.items.fisch) == 1 else "e"], 3.0)
	g.control_lock = true

func _grindeloh() -> void:
	await g.say([["filch", "Was bist DU denn für ein … LASS LOS! Das ist MEINE Schnur!"]])
	var c: int = await g.choose("Ein Grindeloh", ["Zurückbeißen", "Ermahnen", "Abschütteln"], "Er hält die Schnur fest. Er hält sie SEHR fest. Er guckt dabei Mrs. Norris an.", false)
	g.control_lock = true
	match c:
		0:
			g.audio.play("splat", 0.0, 0.9)
			g.hurt(4.0, "Grindelohs schmecken nach Batterie")
			await g.say([["erzaehler", "Es folgen neun Sekunden, über die beide Seiten nie wieder sprechen."], ["filch", "Pfui TEUFEL! … Er hat ANGEFANGEN."]])
			g.add_sickel(3, "Ein Grindelohzahn (Snape zahlt)")
		1:
			await g.say([["filch", "Baden im Schulsee ist VERBOTEN! Paragraph neun! Name? NAME?!"], ["erzaehler", "Der Grindeloh lässt vor Verblüffung los. Er wurde noch nie gesiezt."]])
			g.add_ansehen(1.0, "Einen Grindeloh ordnungsgemäß verwarnt")
		2:
			await g.say([["filch", "Runter! RUNTER! Kusch! Husch! … SCHÜLER!"], ["erzaehler", "Bei dem Wort „Schüler“ lässt er sofort los und flieht in die Tiefe."], ["filch", "Tja. Selbst DER."]])
	g.control_lock = true
	if is_instance_valid(haken):
		var h := haken
		haken = null
		var tw := h.create_tween()
		tw.tween_property(h, "global_position", h.global_position + Vector3(0.8, -2.6, 2.4), 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tw.parallel().tween_property(h, "rotation", Vector3(2.0, 1.0, 1.0), 0.7)
		tw.tween_callback(h.queue_free)
		await g.wait(0.6)
		_platsch(Vector3(64.6, Grounds.Y - 0.08, 79.0), 1.0)
		g.audio.play("splat", 0.0, 0.8)

func _haengen(id: String) -> void:
	if is_instance_valid(haken):
		haken.queue_free()
	var e: Array = FANG[id]
	haken = Node3D.new()
	var o := {}
	if id == "raeucher":
		var braun := HdProps.fischhaut(Color(0.10, 0.045, 0.015), Color(0.40, 0.20, 0.06), Color(0.55, 0.32, 0.10), 0.0)
		o["mat"] = { "Fisch_Silber": braun, "Flosse_Rot": HdProps.material("Holz_Dunkel") }
	o["scale"] = e[2]
	var n := HdProps.make(e[1], Vector3.ZERO, 0.0, o)
	if id == "besen":
		n.rotation.x = 0.5
	elif id == "stiefel_r":
		n.scale.x = -n.scale.x
	haken.add_child(n)
	add_child(haken)
	var b: AABB = n.transform * n.get_aabb()       # oberster Punkt an den Haken
	if not e[1] in ["Fisch_Rotauge", "Fisch_Hecht", "Fisch_Aal", "Stiefel_Alt", "Flaschenpost", "Erinnermich", "Grindeloh"]:
		n.position -= Vector3(b.get_center().x, b.end.y, b.get_center().z)
	haken_h = 0.0
	# es tropft
	var p := CPUParticles3D.new()
	p.amount = 26
	p.lifetime = 0.8
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.05, 0.15, 0.05)
	p.position.y = -0.3
	p.direction = Vector3.DOWN
	p.initial_velocity_min = 0.1
	p.initial_velocity_max = 0.4
	p.gravity = Vector3(0, -9.0, 0)
	p.mesh = _tropfen()
	haken.add_child(p)

func _einholen() -> void:
	if is_instance_valid(haken):
		haken.queue_free()
	haken = null
	haken_h = 0.0
	tauch = 0.0
	biegung_ziel = 0.0
	ausgeworfen = false
	if is_instance_valid(pose):
		pose.visible = true
	if g.filch.rig:
		g.filch.rig.angel_heb = 0.0
	if is_instance_valid(balken):
		balken.modulate = Color.WHITE

# ---------------- Der Riesenkrake ----------------
func _krake() -> void:
	phase = "krake"
	g.day_done["an_krake"] = 1
	var freund := int(g.ruf.wege.get("an_krake", 0))
	biegung_ziel = 0.95
	_zeige("Das ist KEIN Fisch.")
	g.audio.play("roecheln", -6.0, 0.5)
	g.cam_shake = 0.5
	await g.wait(1.3)
	_zeige("")
	krake = HdProps.make("Krakenarm", Vector3.ZERO)
	krake.lod_bias = 128.0
	krake.extra_cull_margin = 9.0
	var mats: Array = []
	for s in krake.mesh.get_surface_count():
		var m: Material = krake.get_active_material(s).duplicate()
		krake.set_surface_override_material(s, m)
		mats.append(m)
		m.set_shader_parameter("welle", 0.55)
		m.set_shader_parameter("k0", 0.02)
		m.set_shader_parameter("k1", 0.35)
	add_child(krake)
	var ort := Vector3(66.4, Grounds.Y - 7.4, 81.4)
	krake.global_position = ort
	krake.rotation.y = PI + 0.42
	if _eis():
		g.audio.play("clank", 0.0, 0.5)
	for i in 5:
		_platsch(Vector3(ort.x + rng.randf_range(-0.8, 0.8), Grounds.Y - 0.08, ort.z + rng.randf_range(-0.8, 0.8)), 1.5)
	g.audio.play("splat", 2.0, 0.45)
	var tw := krake.create_tween()
	tw.tween_property(krake, "global_position:y", Grounds.Y - 1.9, 2.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await g.wait(2.6)
	if freund == 0:
		await g.say([["norris", "…"], ["filch", "Das ist … das ist ein ARM. Das ist nur EIN Arm. Süße, nicht bewegen. Vielleicht denkt er, wir sind Lehrer."], ["erzaehler", "Der Riesenkrake hält das andere Ende der Schnur. Er wirkt … neugierig."]])
	elif freund < 3:
		await g.say([["filch", ["Du schon wieder.", "Ach. Der Herr Nachbar."][freund - 1]], ["erzaehler", "Der Arm winkt. Ein bisschen."]])
	else:
		await g.say([["filch", "Na, alter Junge. Setz dich. Also … bleib, wie du bist."]])
	g.control_lock = true
	var fische := int(g.items.get("fisch", 0))
	var opts := ["„MEINE Angel!“ (festhalten)", "Loslassen"]
	if fische > 0:
		opts.append("Einen Fisch anbieten (im Eimer: %d)" % fische)
	var c: int = await g.choose("Der Riesenkrake", opts, "Acht Arme, zehn Herzen, null Verweise." + ("" if fische > 0 else "\n[i]Er schielt in deinen Eimer. Der ist leer.[/i]"), false)
	g.control_lock = true
	match c:
		0:
			g.audio.play("whoosh", 0.0, 0.7)
			g.cam_shake = 0.8
			await g.ui.fade(1.0, 0.25)
			g.audio.play("splat", 3.0, 0.5)
			await g.wait(0.7)
			g.ui.fade(0.0, 0.5)
			_platsch(Vector3(64.0, Grounds.Y - 0.08, 77.6), 1.6)
			await g.say([["erzaehler", "Man nennt es später „ein kurzes Bad“. Der Krake setzt Filch danach wieder ordentlich auf die Kiste. Falsch herum. Dann richtig."], ["filch", "*spuckt einen Fisch aus* … Das … das bleibt unter UNS."]])
			g.hurt(6.0, "Nass bis auf die Unterhose. Beide.")
			g.items["fisch"] = fische + 1
		1:
			await _winken(mats)
			await g.say([["filch", "Da. Nimm. Nimm sie. Ich … ich hol mir eine neue."], ["erzaehler", "Der Krake betrachtet die Angel. Er wickelt die Schnur ordentlich auf. Er gibt sie zurück."], ["filch", "… Der hat bessere Manieren als ganz Gryffindor."]])
			g.add_conf(2)
		2:
			g.items["fisch"] = fische - 1
			g.audio.play("schnurren", -2.0, 0.5)
			await _winken(mats)
			freund += 1
			g.ruf.wege["an_krake"] = freund
			g.day_done["an_freund"] = 1
			if freund < 3:
				await g.say([["filch", ["Da. Hier. Ein Fisch. Ein FISCH, kein Filch. Der Unterschied ist WICHTIG.", "Der ist frisch. Von vorhin. Kennst ihn vielleicht."][freund - 1]], ["erzaehler", ["Der Arm nimmt den Fisch mit zwei Saugnäpfen, ganz vorsichtig. Dann legt er etwas auf den Steg.", "Diesmal lässt er sich Zeit. Er bleibt noch ein bisschen. Mrs. Norris auch."][freund - 1]]])
				g.add_sickel(6 + freund * 2, "Etwas vom Seegrund")
				g.add_conf(1)
			elif freund == 3:
				await g.say([["filch", "Letzter Fisch. Den wollte eigentlich ICH …. Ach, nimm schon."], ["erzaehler", "Der Arm nimmt den Fisch. Dann hält er still und streckt sich Filch hin. Ganz ruhig. Wie eine Hand."],
					["filch", "Willst du … willst du mir die HAND geben?"], ["norris", "Mrr."], ["filch", "Fünfundzwanzig Jahre Schüler. Und der Erste, der hier DANKE sagt, hat acht Arme."]])
				g.erfolge.gib("krake")
				g.add_sickel(20, "Eine Handvoll Münzen vom Seegrund")
			else:
				await g.say([["erzaehler", "Sie sitzen eine Weile zu dritt da. Keiner sagt etwas. Es ist sehr schön."]])
				g.add_sickel(8, "Etwas vom Seegrund")
	g.control_lock = true
	if is_instance_valid(krake):
		var weg := krake
		krake = null
		var tw2 := weg.create_tween()
		tw2.tween_property(weg, "global_position:y", Grounds.Y - 8.2, 1.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tw2.tween_callback(weg.queue_free)
		_platsch(Vector3(ort.x, Grounds.Y - 0.08, ort.z), 1.8)
		g.audio.play("splat", 0.0, 0.5)
		biegung_ziel = 0.0
		await g.wait(1.6)

# Der Arm neigt sich zu Filch und wieder zurück
func _winken(mats: Array) -> void:
	var tw := create_tween()
	tw.tween_method(func(v: float): for m in mats: m.set_shader_parameter("k1", v), 0.35, 0.95, 1.1).set_trans(Tween.TRANS_SINE)
	tw.tween_interval(0.5)
	tw.tween_method(func(v: float): for m in mats: m.set_shader_parameter("k1", v), 0.95, 0.45, 0.9).set_trans(Tween.TRANS_SINE)
	await g.wait(1.6)

# ---------------- Bild ----------------
func _tropfen() -> Mesh:
	var s := SphereMesh.new()
	s.radius = 0.011
	s.height = 0.03
	s.radial_segments = 6
	s.rings = 3
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.75, 0.85, 0.92, 0.75)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.05
	s.material = m
	return s

func _platsch(p: Vector3, staerke: float) -> void:
	var c := CPUParticles3D.new()
	c.one_shot = true
	c.explosiveness = 0.95
	c.amount = int(14 + 30 * staerke)
	c.lifetime = 0.9
	c.direction = Vector3.UP
	c.spread = 34.0
	c.initial_velocity_min = 1.0 * staerke + 0.4
	c.initial_velocity_max = 3.4 * staerke + 0.8
	c.gravity = Vector3(0, -9.0, 0)
	c.scale_amount_min = 0.7
	c.scale_amount_max = 1.8 + staerke
	c.mesh = _tropfen()
	add_child(c)
	c.global_position = p
	c.emitting = true
	g.get_tree().create_timer(1.6).timeout.connect(func(): if is_instance_valid(c): c.queue_free())
	for i in 2:
		_ring(p, 0.6 + staerke * 0.9, i * 0.22)

func _ring(p: Vector3, gross: float, spaeter := 0.0) -> void:
	var r := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.93
	tm.outer_radius = 1.0
	tm.rings = 40
	tm.ring_segments = 4
	r.mesh = tm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.8, 0.88, 0.95, 0.0)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.1
	r.material_override = m
	r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(r)
	r.global_position = Vector3(p.x, Grounds.Y - 0.075, p.z)
	r.scale = Vector3(0.05, 0.02, 0.05)
	var tw := r.create_tween()
	tw.tween_interval(spaeter)
	tw.tween_property(m, "albedo_color:a", 0.32, 0.08)
	tw.tween_property(r, "scale", Vector3(gross, 0.02, gross), 1.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(m, "albedo_color:a", 0.0, 1.3)
	tw.tween_callback(r.queue_free)

# Rutenspitze: gleiche Biegung wie im Shader (k1·(y/L)²)
func _spitze() -> Vector3:
	if not is_instance_valid(rute):
		return Vector3.ZERO
	var a := 0.0
	var p := Vector2.ZERO
	var dy := 3.18 / 20.0
	for i in 20:
		var tt := (i + 0.5) * dy / 3.2
		a += biegung * tt * tt * dy
		p += Vector2(cos(a), sin(a)) * dy
	return rute.global_transform * Vector3(0, p.x, p.y)

func _kam_soll(sofort := false) -> void:
	if kam == null:
		return
	var y := Grounds.Y
	var pos := Vector3(61.6, y + 2.15, 72.7)
	var blick := Vector3(64.6, y + 0.85, 78.4)
	var fov := 52.0
	match phase:
		"fang":
			pos = Vector3(61.5, y + 1.7, 79.0)
			blick = Vector3(64.0, y + 1.42, 76.5)
			fov = 50.0
		"krake":
			pos = Vector3(60.9, y + 1.7, 72.2)
			blick = Vector3(65.2, y + 2.3, 79.6)
			fov = 62.0
	var e: float = 1.0 if sofort else 1.0 - exp(-g.get_process_delta_time() * 3.0)
	_kp = pos if sofort else _kp.lerp(pos, e)
	_kb = blick if sofort else _kb.lerp(blick, e)
	kam.fov = lerpf(kam.fov, fov, e)
	kam.global_position = _kp + (Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), 0) * 0.03 * minf(g.cam_shake, 0.5) if g.cam_shake > 0.0 else Vector3.ZERO)
	kam.look_at(_kb)

var _kp := Vector3.ZERO
var _kb := Vector3.ZERO

func _process(dt: float) -> void:
	if it == null and Engine.get_process_frames() % 40 == 17 and _da():
		spawn()
	if not laeuft or not is_instance_valid(rute):
		return
	t += dt
	_kam_soll()
	rute.global_transform = g.filch.model.global_transform * (g.filch.rig as RigHD).angel_xf
	biegung = lerpf(biegung, biegung_ziel + sin(t * 9.0) * 0.03 * biegung_ziel, minf(1.0, dt * 7.0))
	for m in rm:
		m.set_shader_parameter("k1", biegung)
		m.set_shader_parameter("hoch", 2.0)
	var sp := _spitze()
	var ende := sp + Vector3(0.0, -0.75, 0.0)
	if not ausgeworfen:
		ende += Vector3(sin(t * 1.7) * 0.05, 0, cos(t * 1.3) * 0.04)
		pose.global_position = pose.global_position.lerp(ende, minf(1.0, dt * 9.0)) if pose.global_position.distance_to(ende) < 30.0 else ende
	elif phase in ["warten", "biss"]:
		pose.global_position = ziel + Vector3(sin(t * 0.9) * 0.04, sin(t * 2.1) * 0.012 - tauch, cos(t * 0.7) * 0.04)
		pose.rotation = Vector3(sin(t * 1.9) * 0.10, 0, cos(t * 1.5) * 0.10)
	elif phase == "drill":
		pose.global_position.y = ziel.y - tauch
	var bis := pose.global_position + Vector3(0, 0.16 * 1.7, 0)
	if is_instance_valid(haken):
		var oben := sp + Vector3(0, -0.55, 0)
		oben.y = minf(oben.y, Grounds.Y + 2.05)          # auf Augenhöhe, nicht über dem Bildrand
		var unten := Vector3(64.0, Grounds.Y - 0.5, 77.8)
		haken.global_position = unten.lerp(oben, haken_h) + Vector3(sin(t * 2.2) * 0.05, 0, cos(t * 1.7) * 0.03) * haken_h
		haken.rotation = Vector3(0, -0.75 + sin(t * 0.8) * 0.5, sin(t * 2.2) * 0.07)
		pose.global_position = haken.global_position + Vector3(0, 0.22, 0)
		pose.rotation = Vector3(0.2, 0, 0.3)
		bis = haken.global_position
	elif phase == "krake" and is_instance_valid(krake):
		bis = Vector3(65.7, Grounds.Y + 0.2, 80.2)
		pose.visible = false
	_schnur_zeichnen(sp, bis, 0.0 if biegung > 0.12 or not ausgeworfen else 0.55)

func _schnur_zeichnen(a: Vector3, b: Vector3, durch: float) -> void:
	var im: ImmediateMesh = schnur.mesh
	im.clear_surfaces()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var n := 16
	for i in n + 1:
		var k := float(i) / n
		var p := a.lerp(b, k) - Vector3.UP * 4.0 * k * (1.0 - k) * durch
		var zur := (kam.global_position - p)
		var quer := (b - a).cross(zur).normalized() * maxf(0.0022, zur.length() * 0.00055)
		im.surface_set_normal(zur.normalized())
		im.surface_add_vertex(p + quer)
		im.surface_set_normal(zur.normalized())
		im.surface_add_vertex(p - quer)
	im.surface_end()

# Notizbuch: Fangbuch
static func seite(g) -> String:
	var b: Dictionary = g.ruf.wege.get("an", {})
	if b.is_empty():
		return ""
	var l: Array = []
	for id in FANG:
		l.append("%s%s" % [FANG[id][0], " ×%d" % int(b[id]) if int(b[id]) > 1 else ""] if b.has(id) else "???")
	var k := int(g.ruf.wege.get("an_krake", 0))
	return "\n[b]Fangbuch (Schwarzer See):[/b] %d von %d\n[font_size=17]%s[/font_size]\n%s" % [l.filter(func(x): return x != "???").size(), FANG.size(), ", ".join(l), "[b]Riesenkrake:[/b] %s\n" % ["", "hat einen Fisch angenommen", "winkt von Weitem", "ein Freund. Der sagt wenigstens Danke."][mini(k, 3)] if k > 0 else ""]
