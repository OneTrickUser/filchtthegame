# Das wilde Auto (freies Spiel ab Jahr 3): Arthur Weasleys hellblauer Wagen lebt seit dem Unfall mit der Weide im Verbotenen Wald.
# Dreimal anschleichen und polieren (Lampen an = stillstehen), dann gehört es niemandem. Aber Filch darf fahren:
# Müllrunde (einmal am Tag), Taxi über die Ländereien und einfach so. Wird es zu oft angestoßen, wirft es den Fahrer hinaus.
# ruf.wege.auto = { zahm 0..3, runden, best, fahrgast }
class_name Wagen
extends Node3D

const ORTE := [Vector3(-50.0, 0, 62.0), Vector3(-12.0, 0, 62.0), Vector3(58.0, 0, 34.0)]     # hier taucht es auf (wird beim Start auf freien Platz geprüft)
const PLATZ := Vector3(-20.0, 0, 26.0)                    # Stellplatz neben Hagrids Weg
const SITZ := Vector3(-0.34, 0.17, -0.17)
const BEIF := Vector3(0.34, 0.60, -0.12)
const RADSTAND := 2.36
const RADR := 0.30
const MUELL := ["Muell_Flasche", "Papierknaeuel", "Muell_Plakat", "Muell_Popcorn", "Bohnentuete", "Muell_Wimpel", "Socke", "Stiefel_Alt"]
const ZEIT := 100.0
const STUPS := ["WEG da! … Oh. Ein Baum.", "Der stand GESTERN noch nicht da!", "Das war der KIES!", "Bremse links oder rechts?!", "Das poliert sich raus. Das poliert sich ALLES raus."]
# Taxi: [Figur, Name, von, nach, Zielname, Sprüche unterwegs, Dank]
const GAESTE := [
	["g_neville", "Neville", Vector3(8, 0, -14), Vector3(46, 0, 16), "zu den Gewächshäusern", ["Haben Sie eigentlich einen Führerschein, Mr. Filch?", "Ist es normal, dass das Lenkrad SEUFZT?"], "Ich lebe! Ich meine: danke!"],
	["g_luna", "Luna", Vector3(12, 0, 30), Vector3(-30, 0, 18), "zu Hagrids Hütte", ["Es hat Heimweh nach dem Himmel. Hören Sie?", "Ich fahre sonst nur mit Tieren, die keiner sieht."], "Es mag Sie. Es hat nur einmal geseufzt."],
	["g_ron", "Ron", Vector3(-8, 0, -14), Vector3(78, 0, 14), "zum Quidditch-Feld", ["Das ist UNSER Auto! Das ist … das ist DADS Auto!", "Sagen Sie bitte nichts meiner Mum. Zu NICHTS davon."], "Dad fragt jede Woche, ob es gut isst."],
	["g_hermine", "Hermine", Vector3(34, 0, 14), Vector3(4, 0, 92), "zum großen Tor", ["Fahrzeuge auf dem Gelände verbietet Paragraph … oh. Den haben SIE geschrieben.", "Blinken! Man BLINKT, wenn man abbiegt!"], "Neun Verstöße. Ich habe mitgezählt. Aber es war trocken."],
	["g_trelawney", "Professor Trelawney", Vector3(2, 0, 70), Vector3(-2, 0, -24), "zum Portal", ["Ich sehe … einen BAUM. Einen großen, nahen BAUM!", "Der Grimm! Dort! … Ach. Das war der Rückspiegel."], "Ich wusste, dass Sie ankommen. Ungefähr."],
	["g_mcgonagall", "Professor McGonagall", Vector3(80, 0, 16), Vector3(0, 0, -26), "zum Portal", ["Mr. Filch. Woher haben Sie dieses Fahrzeug? Nein. Sagen Sie es nicht.", "Schneller. Gryffindor hat in vier Minuten Unterricht."], "Kein Wort darüber. Morgen um dieselbe Zeit?"],
	["g_slughorn", "Professor Slughorn", Vector3(-30, 0, 16), Vector3(4, 0, 100), "zum großen Tor", ["Köstlich! Fahren Sie über einen Hubbel, dann knirscht die Ananas so schön.", "Ich kannte den Erfinder des Winkers! Ein reizender Mensch. Blind."], "Hier, mein Lieber. Und ein Stück Ananas."]]

var g
var fr
var auto: Node3D
var karosse: MeshInstance3D
var raeder: Array = []
var lampen: Array = []
var strahl: Array = []
var motor: AudioStreamPlayer3D
var rng := RandomNumberGenerator.new()
var t := 0.0
var zustand := "weg"               # weg | wild | flieht | steht | faehrt | szene
var it
# wild
var phase := "doest"               # doest | ruckt | guckt
var ph_t := 3.0
var schreck := 0
var ruhe := 0.0
var fluchtweg: Array = []
var ort := 0
# fahren
var p := Vector3.ZERO
var yaw := 0.0
var v := 0.0
var quer := 0.0
var hoch := 0.0
var vy := 0.0
var lenk := 0.0
var nick := 0.0
var roll := 0.0
var rolle := 0.0
var laune := 100.0
var beulen := 0
var stoss_cd := 0.0
var auftrag := ""                  # muell | taxi | frei
var rest := 0.0
var teile: Array = []
var gast := []
var gast_n: Npc
var gast_da := false
var fahrten := 0
var trinkgeld := 0
var spruch_t := 0.0
var spruch_i := 0
var marke = null
var raus := false                  # aussteigen verlangt
var _dist := 0.0
var _lampe := 0
var _maus := 0.0
var _cy := 0.0
var orte: Array = []
var platz := PLATZ

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Wagen"
	rng.randomize()
	if g.grounds == null or int(g.chapter) < 6:
		return
	_bauen()
	for o in ORTE:
		orte.append(_frei(o))
	platz = _frei(PLATZ)
	spawn()

func da() -> bool:
	return g.grounds != null and g.story_done and int(g.chapter) >= 6 and not g.dark_level

func buch() -> Dictionary:
	if not g.ruf.wege.has("auto"):
		g.ruf.wege["auto"] = { "zahm": 0, "runden": 0, "best": 0, "gaeste": 0 }
	return g.ruf.wege["auto"]

func liste() -> Array:
	if g == null or auto == null or not g.story_done:
		return []
	var b := buch()
	if int(b.zahm) < 3:
		return [{ "id": "auto", "title": "Etwas Hellblaues im Wald", "area": "grounds", "status": "done" if g.day_done.has("auto_weg") else "open", "pay": "Man wird sehen", "spawn": Callable(),
			"desc": "Am Waldrand brummt es, und es ist kein Zentaur. Tagsüber anschleichen, bei Licht stillstehen, und dann: polieren. Es fasst Vertrauen (%d von 3)." % int(b.zahm) }]
	return [{ "id": "auto", "title": "Das wilde Auto", "area": "grounds", "status": "done" if g.day_done.has("auto_weg") or g.day_done.has("auto") else "open", "pay": "1 Sickel je Teil, Trinkgeld im Taxi", "spawn": Callable(),
		"desc": "Es steht tagsüber am Weg zu Hagrid. Müllrunde einmal am Tag, Taxi, Spazierfahrt und Rennen gegen Hagrid immer. Nicht zu oft anstoßen, sonst wirft es einen hinaus. Bester Fang: %d Teile. Fahrgäste: %d. Siege gegen Hagrid: %d%s." % [int(b.best), int(b.gaeste), int(b.get("siege", 0)), (" (Bestzeit %d:%04.1f)" % [int(b.zeit) / 60, fmod(float(b.zeit), 60.0)]) if b.has("zeit") else ""] }]

# ---------------- Bauen ----------------
func _bauen() -> void:
	auto = Node3D.new()
	add_child(auto)
	karosse = HdProps.make("Auto_Wild", Vector3.ZERO, 0.0)
	auto.add_child(karosse)
	for i in 4:
		var s := 1.0 if i % 2 == 0 else -1.0
		var halt := Node3D.new()
		halt.position = Vector3(s * 0.72, RADR, 1.18 if i < 2 else -1.18)
		auto.add_child(halt)
		var r := HdProps.make("Auto_Rad", Vector3.ZERO, 0.0 if s > 0 else PI)
		halt.add_child(r)
		raeder.append([halt, r, s])
	for s in [-1.0, 1.0]:
		var l := HdProps.make("Auto_Lampe", Vector3(s * 0.52, 0.66, 1.885), 0.0)
		var m := (HdProps.material("Autolampe") as StandardMaterial3D).duplicate()
		l.material_override = m
		karosse.add_child(l)
		lampen.append(m)
		var sp := SpotLight3D.new()
		sp.position = Vector3(s * 0.52, 0.66, 1.98)
		sp.rotation = Vector3(-0.10, PI, 0)
		sp.light_color = Color(1.0, 0.9, 0.68)
		sp.spot_range = 22.0
		sp.spot_angle = 30.0
		sp.light_energy = 0.0
		karosse.add_child(sp)
		strahl.append(sp)
	var schild := Label3D.new()
	schild.text = "7990 TD"
	schild.font = load("res://fonts/Caladea-Bold.ttf")
	schild.font_size = 64
	schild.pixel_size = 0.0013
	schild.modulate = Color(0.05, 0.05, 0.05)
	schild.outline_size = 0
	schild.shaded = true
	schild.position = Vector3(0, 0.5, -1.953)
	schild.rotation.y = PI
	karosse.add_child(schild)
	motor = AudioStreamPlayer3D.new()
	motor.stream = load("res://audio/motor.wav")
	motor.bus = "Effekte"
	motor.unit_size = 6.0
	motor.max_distance = 45.0
	motor.volume_db = -10.0
	motor.finished.connect(func(): if zustand != "weg" and auto.visible: motor.play())
	auto.add_child(motor)
	auto.visible = false

func _licht(k: float) -> void:
	for m in lampen:
		m.emission_energy_multiplier = 0.05 + 2.4 * k
	for s in strahl:
		s.light_energy = 5.0 * k
		s.visible = k > 0.03

func _boden(x: float, z: float) -> float:
	return Grounds.Y + maxf(-0.05, g.grounds.gelaende(x, z))

# steht hier etwas im Weg? (Mauern, Zäune, Bäume, See)
func _zu(x: float, z: float, r := 0.55) -> bool:
	if x < -62.0 or x > 205.0 or z < -34.0 or z > 119.0:
		return true
	if g.grounds.see(x, z) > -0.8:
		return true
	if g.castle.blocked(x, z, Grounds.Y + 0.45, r, false):
		return true
	for b in g.grounds.trees:
		if absf(b.x - x) < r + 0.42 and absf(b.y - z) < r + 0.42:
			return true
	return false

func _ecken(q: Vector3, y: float) -> Array:
	var d := Vector3(sin(y), 0, cos(y))
	var s := Vector3(cos(y), 0, -sin(y))
	return [q + d * 1.45 + s * 0.35, q + d * 1.45 - s * 0.35, q - d * 1.45 + s * 0.35, q - d * 1.45 - s * 0.35, q]

func _stoert(q: Vector3, y: float) -> int:             # -1 frei, sonst Nummer der Ecke
	var e := _ecken(q, y)
	for i in e.size():
		if _zu(e[i].x, e[i].z):
			return i
	return -1

# Welche Felder (2 m) erreicht der Wagen vom Stellplatz aus? Müll und Haltestellen kommen nur dorthin.
const FELD := 2.0
var erreichbar := {}
func _flut() -> void:
	if not erreichbar.is_empty():
		return
	var offen := [Vector2i(roundi(platz.x / FELD), roundi(platz.z / FELD))]
	erreichbar[offen[0]] = true
	while not offen.is_empty():
		var c: Vector2i = offen.pop_back()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if not erreichbar.has(n) and not _zu(n.x * FELD, n.y * FELD, 1.15):
				erreichbar[n] = true
				offen.append(n)

func _erreicht(x: float, z: float) -> bool:
	return erreichbar.has(Vector2i(roundi(x / FELD), roundi(z / FELD)))

func _halt(o: Vector3) -> Vector3:                      # nächster erreichbarer Halteplatz
	for i in 500:
		var a := i * 2.399963
		var r := 0.8 * sqrt(float(i))
		var q := Vector3(o.x + cos(a) * r, 0, o.z + sin(a) * r)
		if _erreicht(q.x, q.z) and not _zu(q.x, q.z, 1.3):
			return q
	return platz

func _frei(o: Vector3) -> Vector3:                      # nächster Punkt mit Platz rundherum
	for i in 260:
		var a := i * 2.399963
		var r := 0.75 * sqrt(float(i))
		var q := Vector3(o.x + cos(a) * r, 0, o.z + sin(a) * r)
		var ok := not _zu(q.x, q.z, 1.2)
		for k in 8:
			if ok and _zu(q.x + cos(k * TAU / 8) * 2.6, q.z + sin(k * TAU / 8) * 2.6, 0.6):
				ok = false
		if ok:
			return q
	return o

# ---------------- Tagesablauf ----------------
func spawn() -> void:
	if g == null or auto == null or zustand == "faehrt" or zustand == "szene":
		return
	if it != null:
		g.remove_interact(it)
		it = null
	if not da() or g.day_done.has("auto_weg"):
		_weg()
		return
	var b := buch()
	schreck = 0
	if int(b.zahm) >= 3:
		_stelle(platz, 0.9)
		zustand = "steht"
		_licht(0.0)
		it = g.add_interact({ "pos": Vector3(platz.x, Grounds.Y, platz.z), "r": 2.9, "who": "filch", "immer": true, "label": "Einsteigen", "cond": func(): return zustand == "steht" and da(), "on_done": _wahl })
	else:
		ort = int(b.zahm)
		_stelle(orte[ort], rng.randf() * TAU)
		zustand = "wild"
		phase = "doest"
		ph_t = 3.0
		_putzpunkt()

func _weg() -> void:
	zustand = "weg"
	auto.visible = false
	motor.stop()
	if it != null:
		g.remove_interact(it)
		it = null

func _stelle(q: Vector3, y: float) -> void:
	p = Vector3(q.x, _boden(q.x, q.z), q.z)
	yaw = y
	v = 0.0
	quer = 0.0
	hoch = 0.0
	vy = 0.0
	nick = 0.0
	roll = 0.0
	lenk = 0.0
	auto.visible = true
	_zeigen(0.0)
	if not motor.playing:
		motor.play()

func _putzpunkt() -> void:
	it = g.add_interact({ "pos": func(): return p, "r": 2.7, "who": "filch", "immer": true, "hold": 2.6, "anim": "tinker",
		"label": ["Vorsichtig den Kotflügel polieren", "Moos vom Dach kratzen", "Die Haube polieren. Langsam."][ort], "cond": func(): return zustand == "wild" and da(), "on_done": _poliert })

func _process(dt: float) -> void:
	if g == null or auto == null or not is_instance_valid(g.filch):
		return
	dt = minf(dt, 0.05)
	t += dt
	match zustand:
		"wild":
			_wild(dt)
		"flieht":
			_flucht(dt)
		"steht":
			motor.volume_db = -22.0
			motor.pitch_scale = 0.62
			karosse.position.y = 0.004 * sin(t * 17.0)
			if not da():                  # abends fährt es zurück in den Wald
				_weg()
				return
			_draussen()
		"faehrt":
			_fahren(dt)

func _draussen() -> void:             # niemand läuft durchs Blech
	for a in [g.filch, g.cat]:
		if absf(a.global_position.y - p.y) > 1.2 or a.sitzt:
			continue
		var l: Vector3 = (a.global_position - p).rotated(Vector3.UP, -yaw)
		var tx := 1.12 - absf(l.x)
		var tz := 2.28 - absf(l.z)
		if tx <= 0.0 or tz <= 0.0:
			continue
		if tx < tz:
			l.x += tx * (1.0 if l.x >= 0.0 else -1.0)
		else:
			l.z += tz * (1.0 if l.z >= 0.0 else -1.0)
		var w := p + l.rotated(Vector3.UP, yaw)
		a.global_position = Vector3(w.x, a.global_position.y, w.z)

# ---------------- Anschleichen ----------------
func _wild(dt: float) -> void:
	if not da():
		_weg()
		return
	var f: Actor = g.filch
	var d := Vector2(f.global_position.x - p.x, f.global_position.z - p.z)
	var nah: bool = absf(f.global_position.y - p.y) < 4.0 and d.length() < 16.0
	ph_t -= dt
	karosse.position.y = 0.004 * sin(t * 15.0)
	match phase:
		"doest":
			_licht(0.0)
			motor.volume_db = -16.0
			motor.pitch_scale = 0.55
			if ph_t <= 0.0:
				phase = "ruckt"
				ph_t = 0.75
				if nah:
					g.audio.play("motor", -14.0, 1.2)
		"ruckt":                    # Vorwarnung: es schüttelt sich
			karosse.position.y = 0.02 * absf(sin(t * 40.0))
			motor.pitch_scale = 0.9
			_licht(0.25 if int(t * 12.0) % 2 else 0.0)
			if ph_t <= 0.0:
				phase = "guckt"
				ph_t = rng.randf_range(1.8, 3.0)
				ruhe = 0.0
		"guckt":
			_licht(1.0)
			motor.pitch_scale = 0.75
			if nah:                   # es sieht nach Filch
				yaw = rotate_toward(yaw, atan2(d.x, d.y), dt * 1.5)
				ruhe += dt
				if ruhe > 0.35 and (f.speed > 0.35 or g.active == f and f.velocity.length() > 0.6):
					_erschrecken()
			if ph_t <= 0.0:
				phase = "doest"
				ph_t = rng.randf_range(2.6, 4.4)
	if nah and d.length() < 11.0 and f.speed > 3.4:         # rennen hört es immer
		_erschrecken()
	_draussen()
	if nah and not g.day_done.has("auto_tipp"):
		g.day_done["auto_tipp"] = 1
		g.ui.tip("[b]Etwas Hellblaues:[/b] Lampen [b]aus[/b]: heranschleichen. Lampen [b]an[/b]: stillstehen. Nicht rennen!", 6.0)
	_zeigen(dt)

func _erschrecken() -> void:
	if zustand != "wild":
		return
	schreck += 1
	ruhe = -0.8
	g.audio.play("hupe", -4.0, 1.25)
	if schreck < 2:
		g.bubble(g.filch, ["Ganz ruhig. Ich bin ein BAUM.", "Nicht hupen! NICHT HUPEN!", "Ich hab nichts in der Hand. Nur Politur."].pick_random(), 2.2)
		phase = "guckt"
		ph_t = 2.2
		return
	schreck = 0
	zustand = "flieht"
	g.audio.play("motor", -3.0, 1.35)
	g.bubble(g.filch, ["Ja, FAHR doch! Ich hab ZEIT!", "Feigling! Auf vier Rädern!", "Und das nennt sich WILD."].pick_random(), 2.6)
	_plane_flucht()

func _plane_flucht() -> void:          # Richtung mit dem längsten freien Weg, weg von Filch
	var f: Vector3 = g.filch.global_position
	var best := 0.0
	var ziel := 0.0
	for k in 24:
		var a := k * TAU / 24.0
		var w := 0.0
		while w < 30.0 and not _zu(p.x + sin(a) * (w + 2.0), p.z + cos(a) * (w + 2.0), 1.0):
			w += 1.5
		var weg := Vector2(p.x - f.x, p.z - f.z).normalized().dot(Vector2(sin(a), cos(a)))
		var wert := w * (1.0 + 0.6 * weg)
		if wert > best:
			best = wert
			ziel = a
			rest = w
	fluchtweg = [ziel, rest]
	v = 2.0

func _flucht(dt: float) -> void:
	_licht(1.0)
	motor.volume_db = -6.0
	motor.pitch_scale = 1.0 + v * 0.03
	yaw = rotate_toward(yaw, fluchtweg[0], dt * 3.2)
	var ab := absf(wrapf(yaw - float(fluchtweg[0]), -PI, PI))
	v = minf(13.0, v + dt * 9.0) if ab < 0.6 else 2.0
	var schritt := v * dt
	var neu := p + Vector3(sin(yaw), 0, cos(yaw)) * schritt
	if not _zu(neu.x, neu.z, 0.8):
		p = neu
	fluchtweg[1] -= schritt if ab < 0.6 else dt * 2.0
	p.y = _boden(p.x, p.z)
	rolle += schritt / RADR
	_zeigen(dt)
	if fluchtweg[1] <= 0.0:
		auto.visible = false
		var alt := ort
		zustand = "weg"
		_licht(0.0)
		motor.stop()
		# nach einer Weile steht es wieder da, als wäre nichts gewesen
		await g.get_tree().create_timer(9.0).timeout
		if not is_inside_tree() or zustand != "weg" or int(buch().zahm) != alt or not da():
			return
		_stelle(_frei(orte[ort] + Vector3(rng.randf_range(-9, 9), 0, rng.randf_range(-9, 9))), rng.randf() * TAU)
		zustand = "wild"
		phase = "doest"
		ph_t = 3.0

func _poliert() -> void:
	var b := buch()
	zustand = "szene"
	g.remove_interact(it)
	it = null
	_licht(0.5)
	g.audio.play("schnurren", -6.0, 0.55)
	b.zahm = int(b.zahm) + 1
	g.control_lock = true
	g.cine_begin()
	var dv := Vector3(sin(yaw), 0, cos(yaw))
	var sv := Vector3(cos(yaw), 0, -sin(yaw))
	g.place_actor(g.filch, p + dv * 1.2 + sv * 1.55 + Vector3.UP * 0.05, atan2(-sv.x, -sv.z))
	g.cine_shot(p + dv * 5.0 - sv * 2.6 + Vector3.UP * 1.6, p + dv * 0.5 + sv * 0.5 + Vector3.UP * 0.85, 44.0)
	match int(b.zahm):
		1:
			await g.say([["filch", "So. Siehst du. Tut gar nicht weh."], ["erzaehler", "Das Auto brummt. Es ist kein böses Brummen."], ["filch", "Moos im Radkasten. Ein Nest auf dem Dach. Wer hat dich denn so VERKOMMEN lassen?"], ["erzaehler", "Die Lampen gehen aus und wieder an. Langsam. Bei Katzen heißt das etwas."], ["filch", "Morgen wieder? … Ich hab Politur."]])
		2:
			await g.say([["filch", "Ich weiß, wer du bist. Hellblau. Sieben-neun-neun-null. Du hast meiner Weide drei Äste gekostet."], ["erzaehler", "Das Auto senkt die Stoßstange."], ["filch", "… Und die Weide dir den Spiegel. Da seid ihr quitt."], ["filch", "Mich lassen sie auch immer draußen stehen."]])
		_:
			await g.say([["filch", "Hiermit BESCHLAGNAHME ich ein Muggelfahrzeug nach Paragraph …"], ["erzaehler", "Klick. Die Fahrertür geht auf."], ["filch", "…"], ["filch", "Ich hab keinen Führerschein."], ["erzaehler", "Das Auto hat auch keinen. Es wirkt nicht, als wäre das ein Problem."], ["filch", "Nur zu DIENSTLICHEN Zwecken. Nur Müll. Und nur, wenn keiner guckt."]])
			g.erfolge.gib("auto")
	g.cine_end()
	g.control_lock = false
	g.set_camera_behind(g.filch)
	if int(b.zahm) >= 3:
		g.ui.toast("Das Auto wartet ab jetzt tagsüber am Weg zu Hagrid.", 3.2)
		zustand = "steht"
		platz_hier()
	else:
		g.day_done["auto_weg"] = 1
		zustand = "flieht"
		_plane_flucht()
		g.ui.toast("Vertrauen: %d von 3. Es kommt morgen wieder." % int(b.zahm), 3.0)

func platz_hier() -> void:              # nach dem Zähmen gleich hier einsteigen können
	it = g.add_interact({ "pos": func(): return p, "r": 2.9, "who": "filch", "immer": true, "label": "Einsteigen", "cond": func(): return zustand == "steht" and da(), "on_done": _wahl })

# ---------------- Einsteigen, Aussteigen ----------------
func _wahl() -> void:
	var opts := []
	var acts := []
	if not g.day_done.has("auto"):
		opts.append("Müllrunde (%d Sekunden)" % int(ZEIT))
		acts.append("muell")
	opts.append("Taxi fahren")
	acts.append("taxi")
	opts.append("Einfach fahren")
	acts.append("frei")
	opts.append("Rennen gegen Hagrid")
	acts.append("rennen")
	var c: int = await g.choose("Das wilde Auto", opts, "Es schnurrt. Auf dem Beifahrersitz liegt schon ein Katzenhaar.")
	if c < 0:
		return
	if acts[c] == "rennen" and not buch().has("siege"):
		buch()["siege"] = 0
		await g.say([["erzaehler", "Am Zaun lehnt Hagrid. Neben ihm lehnt ein Motorrad. Beide sind zu groß."], ["hagrid", "Na, Argus? Schickes Auto. Hat Arthur auch immer gesagt, bevor's in' Baum geflogen is'."], ["filch", "Das ist ein DIENSTWAGEN."], ["hagrid", "Zwei Runden. Durch die Kürbisse. Wer verliert, mistet bei Seidenschnabel aus."], ["filch", "… Motorräder sind auf dem Gelände VERBOTEN."], ["hagrid", "Autos auch."], ["filch", "Zwei Runden."]])
	await fahrt(acts[c])

func fahrt(was: String) -> void:
	var f: Actor = g.filch
	var k: Actor = g.cat
	g.control_lock = true
	auftrag = was
	raus = false
	laune = 100.0
	beulen = 0
	fahrten = 0
	trinkgeld = 0
	stoss_cd = 0.0
	await g.ui.fade(1.0, 0.3)
	_flut()
	if g.active != f:
		g.switch_actor(f)
	g.no_switch = true
	g.cat_unten = true
	_lampe = f.lantern_mode
	f.set_lantern_mode(2)
	for a in [f, k]:
		a.set_physics_process(false)
		a.velocity = Vector3.ZERO
		a.speed = 0.0
	f.rig.sit = 1.0
	f.rig.seat_h = 0.25
	f.rig.besen = 1.0
	zustand = "faehrt"
	_dist = g.cam_dist
	g.cam_dist = 6.6
	g.cam_yaw = yaw + PI
	_cy = g.cam_yaw
	_maus = 0.0
	g.cam_pitch = -0.24
	_licht(0.35)
	_zeigen(0.0)
	g.update_camera(1.0)
	if auftrag == "muell":
		_streuen()
		rest = ZEIT
	elif auftrag == "taxi":
		_naechster_gast()
	elif auftrag == "rennen":
		rennen = Rennen.new()
		rennen.setup(g, self)
		g.cam_yaw = yaw + PI
		_cy = g.cam_yaw
		_zeigen(0.0)
		g.update_camera(1.0)
	g.audio.play("motor", -4.0, 1.1)
	g.ui.fade(0.0, 0.4)
	g.ui.show_card("Das wilde Auto", { "muell": "Müllrunde", "taxi": "Taxi Filch", "frei": "Spazierfahrt", "rennen": "Rennen gegen Hagrid" }[auftrag], { "muell": "Drüberfahren genügt. Der Kofferraum schnappt selbst.", "taxi": "Drei Fahrgäste. Anhalten, einladen, abliefern.", "frei": "Dienstlich. Rein dienstlich.", "rennen": "Zwei Runden. Zwölf Kürbistore. Ein Misthaufen." }[auftrag], 2.0)
	g.ui.tip("[b]W/S[/b] Gas und Bremse · [b]A/D[/b] lenken · [b]Umschalt[/b] Vollgas · [b]Leertaste[/b] hüpfen · [b]E[/b] aussteigen", 7.0)
	while not raus and is_inside_tree() and zustand == "faehrt":
		await g.get_tree().process_frame
		if auftrag == "muell" and (rest <= 0.0 or teile.is_empty()):
			break
		if auftrag == "taxi" and fahrten >= 3:
			break
		if rennen != null and rennen.fertig:
			await g.get_tree().create_timer(1.8).timeout
			break
		if not da() or g.downed:
			break
	if not is_inside_tree():
		return
	await _raus(laune <= 0.0)

func _raus(geworfen: bool) -> void:
	var f: Actor = g.filch
	var k: Actor = g.cat
	zustand = "szene"
	if marke != null:
		g.remove_marker(marke)
		marke = null
	if geworfen:                         # die Tür geht auf, und zwar in voller Fahrt
		g.audio.play("hupe", -2.0, 0.8)
		g.audio.play("whoosh", -4.0)
	await g.ui.fade(1.0, 0.25 if geworfen else 0.35)
	f.rig.sit = 0.0
	f.rig.seat_h = -1.0
	f.rig.besen = 0.0
	f.model.position = Vector3.ZERO
	f.model.rotation = Vector3(0, yaw, 0)
	k.model.position = Vector3.ZERO
	k.model.rotation = Vector3(0, yaw, 0)
	for a in [f, k]:
		a.set_physics_process(true)
	f.set_lantern_mode(_lampe)
	g.cam_dist = _dist
	g.cat_unten = false
	g.no_switch = false
	v = 0.0
	hoch = 0.0
	p.y = _boden(p.x, p.z)
	_zeigen(0.0)
	var aus := _aussteigeplatz()
	if not g.downed:
		g.place_actor(f, aus + Vector3.UP * 0.05, atan2(p.x - aus.x, p.z - aus.z))
		g.place_actor(k, aus + (aus - p).normalized() * 0.9 + Vector3.UP * 0.05, yaw)
		g.set_camera_behind(f)
		g.update_camera(1.0)
	g.ui.set_objective("")
	for q in teile:
		q[0].queue_free()
	teile.clear()
	if is_instance_valid(gast_n):
		gast_n.queue_free()
	gast_n = null
	gast_da = false
	var rn := {}
	if rennen != null:
		rn = { "fertig": rennen.fertig, "sieg": rennen.gewonnen, "zeit": rennen.zeit }
		rennen.queue_free()
		rennen = null
	g.ui.fade(0.0, 0.4)
	g.control_lock = false
	if rn.get("fertig", false):
		_rennen_ende(rn)
	await _abrechnen(geworfen)

func _aussteigeplatz() -> Vector3:
	for r in [1.7, 2.3, 3.0, 4.0, 5.5]:
		for a in [-PI / 2, PI / 2, PI, 0.0, -PI * 0.75, PI * 0.75, -PI / 4, PI / 4]:
			var q: Vector3 = p + Vector3(sin(yaw + a), 0, cos(yaw + a)) * (r + (0.9 if absf(cos(a)) > 0.8 else 0.0))
			if not _zu(q.x, q.z, 0.45):
				return Vector3(q.x, _boden(q.x, q.z), q.z)
	return Vector3(platz.x + 2.5, _boden(platz.x, platz.z), platz.z)

var gesammelt := 0
var rennen: Rennen = null

func _rennen_ende(rn: Dictionary) -> void:
	var b := buch()
	if rn.sieg:
		b["siege"] = int(b.get("siege", 0)) + 1
		var rekord: bool = not b.has("zeit") or float(rn.zeit) < float(b.zeit)
		if rekord:
			b["zeit"] = snappedf(rn.zeit, 0.1)
		if not g.day_done.has("rennen"):
			g.day_done["rennen"] = 1
			g.add_sickel(8, "Rennen gewonnen")
		g.ui.toast("Zeit: %d:%04.1f%s" % [int(rn.zeit) / 60, fmod(rn.zeit, 60.0), " · Bestzeit!" if rekord else ""], 3.4)
		g.erfolge.gib("rennen")
		g.bubble(g.filch, ["ERSTER! Ich! Seit 1973 zum ersten Mal ERSTER!", "Schaufel ist im Schuppen, Hagrid!", "Dienstwagen, Hagrid. DIENSTWAGEN."][mini(int(b.siege) - 1, 2)], 3.6)
	else:
		g.bubble(g.filch, ["Der hat ABGEKÜRZT! Durch die LUFT!", "Der Wagen zog nach links. Und nach rechts.", "Das war ein Aufwärmrennen. Für die Reifen."].pick_random(), 3.6)

func _abrechnen(geworfen: bool) -> void:
	var b := buch()
	if auftrag == "muell":
		g.day_done["auto"] = 1
		b.runden = int(b.runden) + 1
		b.best = maxi(int(b.best), gesammelt)
		if gesammelt > 0:
			g.add_sickel(gesammelt, "Müllrunde (%d Teile)" % gesammelt)
		if gesammelt >= MENGE:
			g.add_ansehen(3.0, "Die Ländereien sind sauber. Von Reifenspuren abgesehen.")
			g.erfolge.gib("muellabfuhr")
			g.bubble(g.filch, "ALLES. Alles weg. Ich könnte weinen. Mach ich nicht.", 3.2)
	elif auftrag == "taxi" and trinkgeld > 0:
		b.gaeste = int(b.gaeste) + fahrten
		g.add_sickel(trinkgeld, "Trinkgeld (%d Fahrgäste)" % fahrten)
		if int(b.gaeste) >= 7:
			g.erfolge.gib("taxi")
	g.day_done["auto_f"] = 1
	if geworfen:
		g.day_done["auto_weg"] = 1
		g.hurt(3.0)
		zustand = "flieht"
		_plane_flucht()
		await g.wait(0.5)
		g.bubble(g.filch, "Der hat mich RAUSGEWORFEN! Aus MEINEM … aus dem Wagen!", 3.4)
		g.ui.toast("Das Auto ist beleidigt. Morgen redet es wieder mit dir.", 3.4)
		return
	zustand = "steht"
	_licht(0.0)
	if it == null:
		platz_hier()
	it.pos = func(): return p

# ---------------- Müllrunde ----------------
const MENGE := 16

func _streuen() -> void:
	gesammelt = 0
	var n := 0
	var vers := 0
	while n < MENGE and vers < 600:
		vers += 1
		var w: Array = Grounds.PATHS[rng.randi() % Grounds.PATHS.size()]
		var i := rng.randi() % (w.size() - 1)
		var q: Vector2 = (w[i] as Vector2).lerp(w[i + 1], rng.randf()) + Vector2(rng.randf_range(-9, 9), rng.randf_range(-9, 9))
		if not _erreicht(q.x, q.y) or _zu(q.x, q.y, 1.5) or teile.any(func(e): return Vector2(e[1].x, e[1].z).distance_to(q) < 9.0):
			continue
		var o := Vector3(q.x, _boden(q.x, q.y), q.y)
		var k := Node3D.new()
		add_child(k)
		k.global_position = o
		k.add_child(HdProps.make(MUELL[n % MUELL.size()], Vector3(0, 0.02, 0), rng.randf() * TAU, { "scale": 1.7 }))
		k.add_child(_saeule())
		teile.append([k, o])
		n += 1

func _saeule() -> MeshInstance3D:               # sanfter Lichtschein, damit man das Teil vom Fahrersitz aus sieht
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.55
	c.bottom_radius = 0.55
	c.height = 5.0
	c.cap_top = false
	c.cap_bottom = false
	c.radial_segments = 20
	m.mesh = c
	m.position.y = 2.5
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	var gr := Gradient.new()
	gr.set_color(0, Color(1.0, 0.8, 0.35, 0.0))
	gr.set_color(1, Color(1.0, 0.8, 0.35, 0.34))
	var tx := GradientTexture2D.new()
	tx.gradient = gr
	tx.fill_from = Vector2(0, 0)
	tx.fill_to = Vector2(0, 0.5)
	mt.albedo_texture = tx
	m.material_override = mt
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

# ---------------- Taxi ----------------
func _naechster_gast() -> void:
	if is_instance_valid(gast_n):
		gast_n.queue_free()
	gast_da = false
	var wahl: Array = GAESTE.filter(func(e): return gast.is_empty() or e[1] != gast[1])
	wahl.sort_custom(func(a, b): return Vector2(a[2].x - p.x, a[2].z - p.z).length() < Vector2(b[2].x - p.x, b[2].z - p.z).length())
	gast = wahl[rng.randi() % mini(3, wahl.size())]
	var q: Vector3 = _halt(gast[2])
	gast_n = g.make_npc(gast[0], Vector3(q.x, _boden(q.x, q.z), q.z), rng.randf() * TAU, "adult" if String(gast[1]).begins_with("Prof") else "student")
	gast_n.look_target = g.filch
	gast_n.look_range = 30.0
	gast_n.set_map(gast[1], true)
	_marke(Vector3(q.x, _boden(q.x, q.z), q.z), 2.9)

func _marke(q: Vector3, h: float) -> void:
	if marke != null:
		g.remove_marker(marke)
	marke = g.add_marker(q, h)
	ziel = q

var ziel := Vector3.ZERO

func _taxi(dt: float) -> void:
	var d := Vector2(ziel.x - p.x, ziel.z - p.z).length()
	spruch_t -= dt
	if not gast_da:
		if d < 5.0 and absf(v) < 1.2:
			gast_da = true
			gast_n.visible = false
			gast_n.set_solid(false)
			gast_n.set_map("", false)
			g.audio.play("click", -4.0, 0.7)
			g.audio.play("clank", -10.0, 1.2)
			g.ui.subtitle(gast[1], "Einmal %s, bitte." % gast[4], 3.0)
			var q: Vector3 = _halt(gast[3])
			_marke(Vector3(q.x, _boden(q.x, q.z), q.z), 3.4)
			spruch_t = 5.0
			spruch_i = 0
	else:
		if spruch_t <= 0.0 and spruch_i < (gast[5] as Array).size():
			g.ui.subtitle(gast[1], gast[5][spruch_i], 4.0)
			spruch_i += 1
			spruch_t = 7.5
		if d < 6.0 and absf(v) < 1.2:
			gast_da = false
			fahrten += 1
			var gut := clampi(roundi(laune / 25.0), 1, 4)
			trinkgeld += gut
			g.audio.play("success", -8.0)
			g.ui.subtitle(gast[1], gast[6], 3.6)
			g.ui.toast("Trinkgeld: %d Sickel" % gut, 2.0)
			if fahrten < 3:
				_naechster_gast()

# ---------------- Fahren ----------------
func _fahren(dt: float) -> void:
	var gas := Input.get_action_strength("move_f") - Input.get_action_strength("move_b")
	var kurve := Input.get_action_strength("move_l") - Input.get_action_strength("move_r")
	if g.ui.choice_panel != null or g.ui.dialog_active:
		gas = 0.0
		kurve = 0.0
	if rennen != null and not rennen.gang(dt):
		gas = 0.0
		kurve = 0.0
		if not rennen.fertig:
			v = 0.0
	var voll := 17.5 if Input.is_action_pressed("run") else 12.0
	var luft := hoch > 0.02
	# Antrieb
	if not luft:
		if gas > 0.05:
			v += gas * (8.5 if v < 0.0 else 7.0 * (1.0 - clampf(v / voll, 0.0, 1.2))) * dt
			if v < 0.0:
				v += 6.0 * dt
		elif gas < -0.05:
			v = v - 15.0 * dt if v > 0.3 else maxf(-5.0, v - 5.0 * dt)
		else:
			v = move_toward(v, 0.0, 2.4 * dt)
	lenk = lerpf(lenk, kurve, 1.0 - exp(-7.0 * dt))
	var griff := clampf(absf(v) / 5.0, 0.0, 1.0) * (1.0 - 0.38 * clampf((absf(v) - 7.0) / 11.0, 0.0, 1.0)) * signf(v)
	var dreh := lenk * 1.75 * griff * (0.35 if luft else 1.0)
	yaw = wrapf(yaw + dreh * dt, -PI, PI)
	quer = lerpf(quer, -dreh * v * 0.16, 1.0 - exp(-5.0 * dt))        # das Heck schiebt nach außen
	# Hüpfen: vom Fliegen ist noch ein Rest übrig
	if Input.is_action_just_pressed("jump") and not luft and g.ui.choice_panel == null:
		vy = 5.4 + absf(v) * 0.10
		g.audio.play("quietsch", -8.0, 1.5)
	if vy != 0.0 or hoch > 0.0:
		vy -= 11.0 * dt
		hoch += vy * dt
		if hoch <= 0.0:
			hoch = 0.0
			if vy < -3.0:
				g.audio.play("clank", -10.0, 0.8)
				g.cam_shake = maxf(g.cam_shake, 0.18)
				nick = 0.06
			vy = 0.0
	# Weg
	var vorn := Vector3(sin(yaw), 0, cos(yaw))
	var seite := Vector3(cos(yaw), 0, -sin(yaw))
	var neu := p + (vorn * v + seite * quer) * dt
	stoss_cd = maxf(0.0, stoss_cd - dt)
	var e := _stoert(neu, yaw)
	var ab := 0.0
	if e >= 0 and e < 4:                       # nur gestreift? Dann gleitet er ab
		for a in [0.09, 0.18, 0.30, 0.44]:
			for s in ([-1.0, 1.0] if e % 2 == 0 else [1.0, -1.0]):
				var y2: float = yaw + a * s * (1.0 if e < 2 else -1.0)
				var n2 := p + Vector3(sin(y2), 0, cos(y2)) * v * dt
				if ab == 0.0 and _stoert(n2, y2) < 0:
					ab = a
					yaw = wrapf(y2, -PI, PI)
					neu = n2
	if ab > 0.0:
		v *= 1.0 - ab * 0.7
		quer = 0.0
		if absf(v) > 3.0 and stoss_cd <= 0.0:
			stoss_cd = 0.7
			laune -= 2.0 + ab * 8.0
			g.audio.play("quietsch", -10.0, 0.6)
			g.cam_shake = maxf(g.cam_shake, 0.12)
	elif e >= 0:
		_anstoss(e, vorn)
		neu = p + vorn * v * dt
		if _stoert(neu, yaw) >= 0:
			neu = p
			yaw = wrapf(yaw - dreh * dt, -PI, PI)
			if _stoert(p, yaw) >= 0:                    # eingeklemmt: sanft zum nächsten freien Fleck schieben
				var fr_ := _frei(p)
				neu = p.move_toward(Vector3(fr_.x, p.y, fr_.z), dt * 4.0)
	else:
		laune = minf(100.0, laune + dt * 1.1)
	var weg := v * dt
	rolle += weg / RADR
	p = Vector3(neu.x, 0, neu.z)
	var b := _boden(p.x, p.z)
	p.y = b
	# Karosserie neigt sich
	nick = lerpf(nick, clampf(-gas * 0.022 * (1.0 if absf(v) < voll * 0.9 else 0.3), -0.05, 0.05), 1.0 - exp(-5.0 * dt))
	roll = lerpf(roll, dreh * absf(v) * 0.0055, 1.0 - exp(-6.0 * dt))
	motor.volume_db = -9.0
	motor.pitch_scale = 0.62 + absf(v) * 0.052 + maxf(0.0, gas) * 0.10 + 0.02 * sin(t * 9.0)
	_zeigen(dt)
	_kamera(dt)
	_aufgabe(dt)
	if Input.is_action_just_pressed("interact") and g.ui.choice_panel == null and not g.ui.dialog_active:
		if absf(v) < 7.0:
			raus = true
		else:
			g.ui.toast("Erst bremsen. Dann aussteigen. In DIESER Reihenfolge.", 1.8)
	if laune <= 0.0:
		raus = true

func _anstoss(e: int, _vorn: Vector3) -> void:
	var w := absf(v)
	v = -v * 0.42
	if absf(v) < 0.8:
		v = 0.8 * (-1.0 if e < 2 else 1.0)
	quer = 0.0
	if rennen != null:
		laune = maxf(laune, 45.0)              # im Rennen ist es Feuer und Flamme
	if stoss_cd > 0.0 or w < 2.0:
		return
	stoss_cd = 0.9
	beulen += 1
	laune -= 5.0 + w * 0.9
	g.cam_shake = maxf(g.cam_shake, 0.12 + w * 0.03)
	g.audio.play("clank", -5.0, 0.6 + rng.randf() * 0.2)
	if g.pad:
		g.pad.ruettel(clampf(w / 12.0, 0.2, 1.0), 0.25)
	if laune > 0.0:
		if beulen % 2 == 1:
			g.ui.subtitle("Argus Filch", STUPS[(beulen / 2) % STUPS.size()], 2.4)
		if laune < 35.0:
			g.audio.play("hupe", -8.0, 0.7)
			g.ui.toast("Das Auto grollt. Noch so ein Stoß …", 1.8)

func _aufgabe(dt: float) -> void:
	var lz := "Laune des Autos: %s" % ["miserabel", "beleidigt", "brummig", "gut", "prächtig"][clampi(int(laune / 20.5), 0, 4)]
	match auftrag:
		"muell":
			rest -= dt
			for q in teile.duplicate():
				if Vector2(q[1].x - p.x, q[1].z - p.z).length() < 2.1 and hoch < 1.0:
					teile.erase(q)
					q[0].queue_free()
					gesammelt += 1
					g.audio.play("pickup", -4.0, 0.9 + 0.02 * gesammelt)
			if rest < 10.0 and int(rest + dt) != int(rest):
				g.audio.play("click", -4.0, 1.4)
			if not teile.is_empty():
				teile.sort_custom(func(a, b): return a[1].distance_squared_to(p) < b[1].distance_squared_to(p))
			g.ui.set_objective("[b]Müllrunde[/b]   %d von %d\nZeit: [b]%d:%02d[/b]\n%s" % [gesammelt, MENGE, int(maxf(rest, 0.0)) / 60, int(maxf(rest, 0.0)) % 60, lz])
		"taxi":
			_taxi(dt)
			g.ui.set_objective("[b]Taxi Filch[/b]   Fahrgast %d von 3\n%s\n%s" % [mini(fahrten + 1, 3), ("%s will %s." % [gast[1], gast[4]]) if gast_da else "Hol %s ab. Anhalten genügt." % gast[1], lz])
		"rennen":
			pass
		_:
			g.ui.set_objective("[b]Spazierfahrt[/b]\n%s\n[b]E[/b]: aussteigen" % lz)

# Kamera hängt hinter dem Wagen; wer die Maus bewegt, darf kurz selbst schauen
func _kamera(dt: float) -> void:
	if absf(wrapf(g.cam_yaw - _cy, -PI, PI)) > 0.0015:
		_maus = 1.6
	_maus = maxf(0.0, _maus - dt)
	if _maus <= 0.0 and absf(v) > 0.6:
		var z := yaw + (PI if v > -1.5 else 0.0) - lenk * 0.12
		g.cam_yaw = lerp_angle(g.cam_yaw, z, 1.0 - exp(-2.6 * dt))
		g.cam_pitch = lerpf(g.cam_pitch, -0.22, 1.0 - exp(-1.5 * dt))
	_cy = g.cam_yaw

func _zeigen(dt: float) -> void:
	var vorn := Vector3(sin(yaw), 0, cos(yaw))
	var ha := _boden(p.x + vorn.x * RADSTAND / 2.0, p.z + vorn.z * RADSTAND / 2.0)
	var hb := _boden(p.x - vorn.x * RADSTAND / 2.0, p.z - vorn.z * RADSTAND / 2.0)
	auto.global_position = p + Vector3.UP * hoch
	auto.rotation = Vector3(-atan2(ha - hb, RADSTAND), yaw, 0.0)
	karosse.rotation = Vector3(nick + (clampf(-vy * 0.02, -0.12, 0.12) if hoch > 0.02 else 0.0), 0.0, roll)
	for i in 4:
		var r: Array = raeder[i]
		(r[0] as Node3D).rotation.y = lenk * 0.5 if i < 2 else 0.0
		(r[0] as Node3D).position.y = RADR - minf(hoch, 0.10)
		(r[1] as Node3D).rotation.x = wrapf(rolle * r[2], -PI, PI)
	if zustand != "faehrt":
		return
	var b := karosse.global_transform
	for a in [[g.filch, SITZ], [g.cat, BEIF]]:
		var f: Actor = a[0]
		f.t += dt
		f.global_position = b * (a[1] as Vector3)
		f.yaw = yaw
		f.velocity = Vector3.ZERO
		if f == g.filch:
			f.rig.air = false
			f.rig.vy = 0.0
			f.rig.crouch = 0.0
			f.rig.mopping = false
			f.rig.animate(0.0, dt, f.t)
		else:
			f.cat_anim.air = false
			f.cat_anim.crouch = 0.75
			f.cat_anim.animate(0.0, dt, f.t)
		f.model.rotation = Vector3(auto.rotation.x, yaw, karosse.rotation.z)
