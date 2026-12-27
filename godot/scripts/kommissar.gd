# Kommissar Filch: kleine Kriminalfälle im freien Spiel (ab Jahr 2). Tatort untersuchen (Schuhabdruck, Faden, Geruch), fünf Verdächtige
# befragen, Schuhe messen, von Mrs. Norris beschnuppern lassen – und dann anklagen. Täter, Spuren und Standorte sind jedes Mal neu.
# Wer genau liest, merkt es auch ohne Maßband: Der Täter weiß etwas, das Filch gar nicht gesagt hat.
class_name Kommissar
extends Node3D

const HAUS := { "g": ["Gryffindor", Color(0.55, 0.06, 0.05)], "s": ["Slytherin", Color(0.05, 0.32, 0.14)], "r": ["Ravenclaw", Color(0.08, 0.16, 0.45)], "h": ["Hufflepuff", Color(0.75, 0.55, 0.08)] }
const LEUTE := [["s0", "Bertram Hollow", "g"], ["s1", "Silas Thornwick", "s"], ["s2", "Ida Fennimore", "r"], ["s3", "Greta Moosbach", "h"], ["s4", "Rufus Ashdown", "g"],
	["s5", "Nell Ainsworth", "r"], ["s6", "Otto Quellwasser", "h"], ["s7", "Tilda Rookwell", "s"]]
const SCHUH := [36, 40, 46]
const DUFT := ["Pfefferminz", "Rauch", "nasser Hund"]
# frage = was Filch verrät · sprech = womit sich der Täter verplappert
const FAELLE := [
	{ "id": "ruestung", "titel": "Der Fall der Rüstung", "wo": Vector3(9.0, 0, -8.5), "satz": ["ROSA. Jemand hat Sir Bertram ROSA angemalt!", "Sie glänzt mehr als sonst. Das gebe ich NICHT zu."],
		"frage": "Wer war an meiner RÜSTUNG?!", "sprech": "An Ihrer Rüstung? Keine Ahnung. Obwohl … Rosa macht sie echt schlank.", "gest": "Sie hat gesagt, sie will mal was anderes! … Die Rüstung. Nachts. Ich schwör's." },
	{ "id": "eimer", "titel": "Der Fall des Eimers", "wo": Vector3(-1.2, 0, -29.0), "satz": ["Mein Eimer. Voller … er WACKELT.", "Wackelpudding. Waldmeister. Bis zum RAND."],
		"frage": "Wer war an meinem EIMER?!", "sprech": "Eimer? Welcher Eimer? Ich mag gar keinen Wackelpudding. Grünen schon gar nicht.", "gest": "Siebzehn Packungen Waldmeister! Er hat gewackelt wie Sie, wenn Sie sich freuen!" },
	{ "id": "wand", "titel": "Der Fall der Wand", "wo": Vector3(-1.9, 0, -38.2), "satz": ["An MEINER Wand! In KREIDE!", "Und das Schlimmste: Er hat „Fisch“ mit V geschrieben."],
		"frage": "Wer war an meiner WAND?!", "sprech": "Ich doch nicht! Außerdem schreibt man „Fisch“ mit … äh. Mit F. Oder?", "gest": "Ich dachte, das merkt eh keiner! Also … das mit dem V." },
	{ "id": "socken", "titel": "Der Fall des Hofs", "wo": Vector3(1.0, 0, -12.5), "satz": ["Socken. In einer REIHE. Quer über den Hof.", "Siebzehn. Und alles LINKE."],
		"frage": "Wer war in meinem HOF?!", "sprech": "Im Hof? Ich? Nö. Wer besitzt denn überhaupt siebzehn Socken?", "gest": "Das ist KUNST! Sie heißt „Siebzehn Linke“. Sie sind drübergelaufen. Das gehört dazu." },
	{ "id": "mopp", "titel": "Der Fall des Mopps", "wo": Vector3(9.5, 0, 16.0), "satz": ["Mein Zweitmopp. Mit einem BART.", "Er sieht aus wie Onkel Edgar. Das ist das Unheimliche."],
		"frage": "Wer war an meinem MOPP?!", "sprech": "Keine Ahnung. Aber der Bart steht ihm. Ehrlich.", "gest": "Er sah so einsam aus! Er heißt jetzt Moppel!" },
]
const ALIBI := ["Ich war im Bett. Fragen Sie das Bett.", "Bibliothek. Madam Pince hat mich um acht eingeschlossen. Und um neun rausgeworfen.", "Nachsitzen. Bei IHNEN. Wissen Sie das nicht mehr?!",
	"Ich hab gelernt. … Warum lachen Sie?", "Quidditch-Training. Ich bin der Ball gewesen.", "Im Krankenflügel. Mir ist ein Ohr zugewachsen. Schon besser.",
	"Ich war verliebt. Den ganzen Abend. Das ist anstrengend!", "Eulenpost. Meine Mutter schreibt LANG.", "Ich sag nichts ohne meine Hausgeister."]
const FALSCH := ["ICH?! Das sag ich meiner Mutter! Und die ist lauter als Sie!", "Unschuldig! UNSCHULDIG! Ich wollte das schon immer mal rufen!"]
const PLAETZE := [Vector3(4, 0, -15), Vector3(16, 0, -10), Vector3(16, 0, 10), Vector3(-5.5, 0, 6), Vector3(-13, 0, 13), Vector3(-1, 0, 16.5), Vector3(12.5, 0, -10.5),
	Vector3(-5.5, 0, -14.5), Vector3(1.6, 0, -23.5), Vector3(-1.7, 0, -46.0), Vector3(1.7, 0, -50.0)]

var g
var fr
var fall := {}
var its: Array = []
var da: Array = []
var leute: Array = []          # { npc, name, haus, schuh, duft, weiss_s, weiss_d, taeter, text }
var spur := {}                 # schuh / duft / haus → gefunden
var taeter := -1
var fehl := 0
var laeuft := false
var dunst: FogVolume
var tafel := ""

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Kommissar"

func heute() -> int:
	if g.dev_mode != "" and OS.has_environment("FALL"):
		return int(OS.get_environment("FALL"))
	if int(g.chapter) < 5 or not g.story_done or g.dark_level or g.crowd == null or g.day_done.has("fall"):
		return -1
	if fr.vf != null and fr.vf.art != "":
		return -1
	if g.day % 3 != 0 and Wetter.wurf("fall%d-%d" % [int(g.chapter), g.day]) >= 35:
		return -1
	return int(g.ruf.wege.get("fall_n", int(g.chapter))) % FAELLE.size()

func geloest() -> int:
	return int(g.ruf.wege.get("fall_ok", 0))

func liste() -> Array:
	if fall.is_empty():
		return []
	var wo: String = "Tatort: %s." % ("im Hof" if fall.wo.z > -21.0 else "im Korridor")
	return [{ "id": "fall", "title": "Kommissar Filch: " + fall.titel, "area": "castle", "status": "open", "pay": "8 Sickel, Ansehen (bei falscher Anklage: Ärger)", "spawn": Callable(),
		"desc": "%s Drei Spuren sichern (für den Geruch brauchst du Mrs. Norris), dann fünf Verdächtige befragen, Schuhe messen und beschnuppern. Der Täter passt auf ALLE Spuren. Und hör zu: Wer zu viel weiß, war dabei. Gelöst bisher: %d." % [wo, geloest()] }]

func _it(o: Dictionary) -> Dictionary:
	var it: Dictionary = g.add_interact(o)
	its.append(it)
	return it

func _weg() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	for n in da:
		if is_instance_valid(n):
			n.queue_free()
	da.clear()
	for l in leute:
		if is_instance_valid(l.npc):
			l.npc.queue_free()
	leute.clear()
	spur = {}
	dunst = null
	if tafel != "":
		tafel = ""
		g.ui.set_objective("")
	laeuft = false
	fall = {}

func spawn() -> void:
	_weg()
	if g.castle == null:
		return
	var n := heute()
	if n < 0:
		return
	fall = FAELLE[n]
	fehl = 0
	_szene()
	_it({ "pos": fall.wo, "r": 2.2, "who": "filch", "label": "Tatort untersuchen", "rang": 0.4, "cond": func(): return not (fr.ns and fr.ns.laeuft), "on_done": func(): await _beginn() })
	g.ui.toast("[b]Ein Fall für Filch![/b]\n[font_size=18]%s – %s hat jemand Unfug getrieben.[/font_size]" % [fall.titel, "im Hof" if fall.wo.z > -21.0 else "im Korridor"], 4.0)

func _dazu(n: Node3D, p: Vector3, yaw := 0.0) -> Node3D:
	add_child(n)
	n.global_position = p
	n.rotation.y = yaw
	da.append(n)
	return n

func _farbe(n: Node3D, m: Material) -> void:
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false) + ([n] if n is MeshInstance3D else []):
		mi.material_override = m

func _matt(c: Color, rauh := 0.6, metall := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rauh
	m.metallic = metall
	return m

func _szene() -> void:
	var p: Vector3 = fall.wo
	match fall.id:
		"ruestung":
			var a := Armor.make()
			_farbe(a, _matt(Color(0.85, 0.28, 0.5), 0.28, 0.35))
			_dazu(a, p, -2.4)
			var t := Label3D.new()
			t.text = "♥"
			t.font_size = 90
			t.pixel_size = 0.0022
			t.modulate = Color(0.95, 0.9, 0.85)
			a.add_child(t)
			t.position = Vector3(0, 1.38, 0.24)
		"eimer":
			_dazu(HdProps.make("Eimer", Vector3.ZERO, 0.0, { "scale": 1.35 }), p, 0.6)
			var k := MeshInstance3D.new()
			var s := SphereMesh.new()
			s.radius = 0.17
			s.height = 0.26
			k.mesh = s
			var m := _matt(Color(0.12, 0.62, 0.12, 0.86), 0.05)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.emission_enabled = true
			m.emission = Color(0.02, 0.14, 0.02)
			k.material_override = m
			_dazu(k, p + Vector3(0, 0.36, 0))
			var tw := k.create_tween().set_loops()
			tw.tween_property(k, "scale", Vector3(1.05, 0.9, 1.0), 0.32).set_trans(Tween.TRANS_SINE)
			tw.tween_property(k, "scale", Vector3(0.96, 1.08, 1.03), 0.32).set_trans(Tween.TRANS_SINE)
		"wand":
			var t := Label3D.new()
			t.text = "FILCH RIECHT\nNACH VISCH"
			t.font = load("res://fonts/Caveat-Bold.woff")
			t.font_size = 120
			t.pixel_size = 0.0042
			t.modulate = Color(0.95, 0.95, 0.9, 0.92)
			t.outline_size = 0
			t.shaded = true
			var q := PhysicsRayQueryParameters3D.create(Vector3(0, 1.7, p.z), Vector3(-6, 1.7, p.z), 1)
			var h: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
			_dazu(t, Vector3((h.position.x if h else -3.4) + 0.05, 1.75, p.z), PI / 2)
			t.rotation.z = 0.05
		"socken":
			for i in 17:
				_dazu(HdProps.make("Socke", Vector3.ZERO, 0.0, { "scale": 1.15 }), p + Vector3((i - 8) * 0.42, 0.02, 0.12 * sin(i * 1.7)), 0.5 + 0.25 * sin(i * 2.3))
		"mopp":
			var m := HD.mop()
			_dazu(m, p + Vector3(0, 0.0, 0), 0.4)
			var b := HdProps.make("Falscher_Bart", Vector3.ZERO, 0.0, { "scale": 1.6 })
			_dazu(b, p + Vector3(0.0, 1.0, 0.06), 0.4)

func _spuren() -> void:
	var p: Vector3 = fall.wo
	var t: Dictionary = leute[taeter]
	var quer := 1.0 if p.x < 0.0 else -1.0
	# Schuhabdrücke, vom Tatort weg
	var gr: float = SCHUH[t.schuh] / 40.0
	var sp := p + Vector3(quer * 0.5, 0, 0.9)
	for i in 5:
		var m := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2(0.115, 0.29) * gr * (1.0 if gr < 1.1 else 1.08)
		m.mesh = pm
		m.material_override = Prints.material(Prints.shoe(), Color(0.10, 0.07, 0.04, 0.85))
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_dazu(m, sp + Vector3(0.1 if i % 2 else -0.1, 0.022, i * 0.42), 0.0)
	_it({ "pos": sp + Vector3(0, 0, 0.5), "r": 1.15, "who": "filch", "hold": 1.3, "anim": "tinker", "sound": "paper", "label": "Schuhabdruck vermessen", "on_done": func():
		_fund("schuh", "Schuhgröße [b]%d[/b]." % SCHUH[t.schuh], ["Winzig. Ein Zwerg. Oder ein Erstklässler. Dasselbe.", "Vierzig. Wie die halbe SCHULE.", "Sechsundvierzig! Das ist kein Schuh, das ist ein BOOT!"][t.schuh]) })
	# Wollfaden in Hausfarbe
	var wp := p + Vector3(quer * 1.05, 0, -0.55)
	for i in 3:
		var r := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.outer_radius = 0.075 - i * 0.014
		tm.inner_radius = tm.outer_radius - 0.012
		r.mesh = tm
		r.material_override = _matt(HAUS[t.haus][1], 0.95)
		_dazu(r, wp + Vector3(0.02 * i, 0.02 + i * 0.012, 0.015 * i), i * 1.1)
		r.rotation.x = 0.12 * i
	_it({ "pos": wp, "r": 1.0, "who": "filch", "hold": 0.8, "anim": "tinker", "sound": "paper", "label": "Wollfaden aufheben", "on_done": func():
		_fund("haus", "Ein Faden vom Schal: [b]%s[/b]." % HAUS[t.haus][0], "Von einem Schal. Ich hab schon Schals gewaschen, da warst du noch gar nicht gestrickt.") })
	# Geruch: sieht und riecht nur Mrs. Norris
	var gp := p + Vector3(quer * 0.35, 0, -1.25)
	dunst = FogVolume.new()
	dunst.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
	dunst.size = Vector3(1.5, 0.9, 1.5)
	var fm := FogMaterial.new()
	fm.density = 1.2
	fm.albedo = [Color(0.4, 0.9, 0.75), Color(0.6, 0.5, 0.5), Color(0.75, 0.65, 0.3)][t.duft]
	fm.emission = fm.albedo * 0.06
	fm.edge_fade = 0.7
	dunst.material = fm
	dunst.visible = false
	_dazu(dunst, gp + Vector3(0, 0.3, 0))
	_it({ "pos": gp, "r": 1.3, "who": "cat", "hold": 1.0, "sound": "step_cat", "label": "Schnuppern", "on_done": func():
		_fund("duft", "Mrs. Norris riecht: [b]%s[/b]." % DUFT[t.duft], "") })

func _fund(was: String, text: String, spruch: String) -> void:
	spur[was] = true
	g.audio.play("success" if spur.size() == 3 else "pickup", -4.0)
	g.ui.toast("%s  (Spur %d/3)" % [text, spur.size()], 2.6)
	if spruch != "":
		g.bubble(g.filch, spruch, 3.0, 2.2)
	if was == "duft" and is_instance_valid(dunst):
		dunst.queue_free()
		dunst = null
	if spur.size() == 3:
		g.ui.tip("Alle Spuren gesichert. Jetzt die Verdächtigen: [b]befragen[/b], [b]Schuhe messen[/b], mit [b]Mrs. Norris (Q)[/b] beschnuppern. Anklagen darfst du [b]zweimal[/b].", 7.0)

# Täter und Verdächtige würfeln: genau einer passt auf alle drei Spuren, aber keine einzelne Spur verrät ihn
static func wuerfeln(rng: RandomNumberGenerator) -> Array:
	while true:
		var wahl: Array = range(LEUTE.size())
		for i in range(wahl.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var h = wahl[i]
			wahl[i] = wahl[j]
			wahl[j] = h
		var e: Array = []
		for i in 5:
			e.append({ "wer": wahl[i], "haus": LEUTE[wahl[i]][2], "schuh": rng.randi() % 3, "duft": rng.randi() % 3 })
		var c := rng.randi() % 5
		var gut := true
		for k in ["haus", "schuh", "duft"]:
			if e.filter(func(x): return x[k] == e[c][k]).size() < 2:
				gut = false
		if gut and e.filter(func(x): return x.haus == e[c].haus and x.schuh == e[c].schuh and x.duft == e[c].duft).size() == 1:
			return [e, c]
	return []

func _beginn() -> void:
	laeuft = true
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var w := wuerfeln(rng)
	taeter = w[1]
	var orte: Array = PLAETZE.filter(func(o): return o.distance_to(fall.wo) > 4.5)
	orte.shuffle()
	var ali: Array = ALIBI.duplicate()
	ali.shuffle()
	for i in 5:
		var e: Dictionary = w[0][i]
		var L: Array = LEUTE[e.wer]
		var n: Npc = g.make_npc(L[0], orte[i], randf() * TAU)
		n.look_target = g.filch
		n.set_solid(true)
		n.set_map(L[1] + " (verdächtig)", true)
		if g.crowd:
			g.crowd.doppelt(n)
		e.merge({ "npc": n, "name": L[1], "weiss_s": false, "weiss_d": false, "frei": false, "text": fall.sprech if i == taeter else ali[i] })
		leute.append(e)
		_verdacht(e, i)
	_spuren()
	await g.say([["filch", fall.satz[0]], ["filch", fall.satz[1]], ["filch", "Niemand verlässt das Schloss! … Gut, das tut hier eh keiner. Es ist ein Internat."]])
	g.ui.tip("Such den Boden ab: [b]Schuhabdruck[/b] und [b]Wollfaden[/b] findet Filch, den [b]Geruch[/b] nur Mrs. Norris (Q).", 7.0)

func _verdacht(e: Dictionary, i: int) -> void:
	_it({ "pos": func(): return e.npc.global_position if is_instance_valid(e.npc) else Vector3(0, -999, 0), "r": 1.9, "who": "filch", "immer": true, "label": e.name + " verhören",
		"cond": func(): return not e.frei, "on_done": func(): await _verhoer(e, i) })
	_it({ "pos": func(): return e.npc.global_position if is_instance_valid(e.npc) else Vector3(0, -999, 0), "r": 1.5, "who": "cat", "hold": 0.9, "sound": "step_cat", "label": e.name + " beschnuppern",
		"on_done": func():
			e.weiss_d = true
			g.audio.play("meow", -6.0, 1.1)
			g.ui.toast("%s riecht nach [b]%s[/b]." % [e.name, DUFT[e.duft]], 2.4)
			g.bubble(e.npc, ["Hihi! Das kitzelt!", "Äh … brave Katze?", "Die guckt mich an, als wüsste sie ALLES.", "Nicht an den Schuhen! Da war was."].pick_random(), 2.2, 2.1) })

func _verhoer(e: Dictionary, i: int) -> void:
	e.npc.face_point(g.filch.global_position)
	var opts := ["„%s“" % fall.frage, "„Schuhe vorzeigen!“", "„DU WARST ES!“ (anklagen)"]
	var info := "%s, %s.%s%s" % [e.name, HAUS[e.haus][0], "\nSchuhgröße: %d" % SCHUH[e.schuh] if e.weiss_s else "", "\nRiecht nach: " + DUFT[e.duft] if e.weiss_d else ""]
	var c: int = await g.choose("Verhör: " + e.name, opts, info)
	match c:
		0:
			await g.ui.say([["filch", fall.frage], [e.name, e.text]])
		1:
			e.weiss_s = true
			g.audio.play("paper", -4.0)
			await g.ui.say([["filch", "Schuhe vorzeigen! Beide!"], [e.name, ["Die sind frisch geputzt! Also … letztes Jahr.", "Da ist ein Loch drin. Das ist Absicht.", "Bitte nicht dran riechen."][e.schuh]], ["filch", "Größe %d. Notiert." % SCHUH[e.schuh]]])
		2:
			await _anklage(e, i)

func _anklage(e: Dictionary, i: int) -> void:
	if spur.size() < 3:
		await g.ui.say([["filch", "DU! Du warst es! … Moment. Mir fehlen noch Beweise. Erst die Spuren, dann das Brüllen."]])
		return
	g.control_lock = true
	g.audio.play("alert", -4.0)
	if i == taeter:
		var n := geloest() + 1
		g.ruf.wege["fall_ok"] = n
		g.ruf.wege["fall_n"] = int(g.ruf.wege.get("fall_n", int(g.chapter))) + 1
		g.day_done["fall"] = 1
		await g.ui.say([
			["filch", "Schuhgröße %d! Ein Faden aus %s! Und du riechst nach %s! DU WARST ES, %s!" % [SCHUH[e.schuh], HAUS[e.haus][0], DUFT[e.duft], (e.name as String).to_upper()]],
			[e.name, fall.gest],
			["filch", ["Abführen! … Ach so. Das mach ja ich.", "Vier Wochen Nachsitzen. Mit Zahnbürste.", "Elementar, meine Süße. ELEMENTAR."].pick_random()],
			["norris", "Mrrr."]])
		g.control_lock = false
		g.audio.play("success")
		g.add_sickel(8 if fehl == 0 else 4, "Fall gelöst" + ("" if fehl == 0 else " (im zweiten Anlauf)"))
		g.add_ansehen(4.0 if fehl == 0 else 2.0, "Kommissar Filch")
		g.kartei.neu(0.6)
		if n >= 5:
			g.erfolge.gib("kommissar")
		_ende()
		return
	fehl += 1
	e.frei = true
	await g.ui.say([[e.name, FALSCH[mini(fehl - 1, 1)]], ["erzaehler", "Die Beweise passen nicht. Filch schaut noch einmal auf seinen Zettel. Dann auf den Zettel unter dem Zettel." if fehl < 2
		else "Während Filch noch brüllt, schlendert der wahre Täter pfeifend in die Große Halle."]])
	g.control_lock = false
	g.ruf.add("schueler", -3.0, "Falsche Anklage")
	if fehl >= 2:
		var t: Dictionary = leute[taeter]
		g.ruf.wege["fall_n"] = int(g.ruf.wege.get("fall_n", int(g.chapter))) + 1
		g.day_done["fall"] = 1
		g.audio.play("fail")
		g.ui.toast("Fall ungelöst. Es war: [b]%s[/b]." % t.name, 4.0)
		_ende()

func _ende() -> void:
	# Verdächtige gehen heim, der Tatort wird aufgeräumt
	for i in its:
		g.remove_interact(i)
	its.clear()
	tafel = ""
	laeuft = false
	g.ui.set_objective("")
	for l in leute:
		var n: Npc = l.npc
		if not is_instance_valid(n):
			continue
		n.set_solid(false)
		n.look_target = null
		var weg: Array = g.castle.find_path(n.global_position, Vector3(0, 0, -50), 0.28)
		if not weg.is_empty():
			n.go(weg, 1.8)
	await g.wait(9.0)
	if not laeuft and g.day_done.has("fall"):
		_weg()

func _process(_dt: float) -> void:
	if fall.is_empty() and Engine.get_process_frames() % 40 == 20 and g.state == "play" and heute() >= 0:
		spawn()                       # z. B. gerade erst ins freie Spiel gekommen
	if not laeuft or g.state != "play" or taeter >= leute.size():
		return
	if is_instance_valid(dunst):
		dunst.visible = g.active == g.cat
	if g.ui.dialog_active or g.control_lock or Engine.get_process_frames() % 8 != 0:
		return
	if tafel != "" and g.ui.obj_text.text != g.ui._fix(tafel):      # jemand anders hat gerade die Tafel
		if g.ui.obj_panel.visible:
			return
	var t: Dictionary = leute[taeter]
	var z := "[b]%s[/b]\nHaus: %s · Schuh: %s · Geruch: %s\n[font_size=16]" % [fall.titel, "[b]%s[/b]" % HAUS[t.haus][0] if spur.has("haus") else "?", "[b]%d[/b]" % SCHUH[t.schuh] if spur.has("schuh") else "?",
		"[b]%s[/b]" % DUFT[t.duft] if spur.has("duft") else "?"]
	for e in leute:
		var s := "%s – %s, %s, %s" % [e.name, HAUS[e.haus][0], str(SCHUH[e.schuh]) if e.weiss_s else "?", DUFT[e.duft] if e.weiss_d else "?"]
		z += ("[s]%s[/s]" % s if e.frei else s) + "\n"
	z = z.strip_edges() + "[/font_size]"
	if z != tafel or not g.ui.obj_panel.visible:
		tafel = z
		g.ui.set_objective(z)
