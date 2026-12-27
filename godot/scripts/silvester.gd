# Silvester 1999 – „Der Jahrtausendkäfer“ (Bonusgeschichte): Abendessen für fünf, von denen vier fehlen; ein Käfer frisst die
# Jahreszahl; drei Nullen und eine Zwei; Bleigießen; Mitternacht. Schreibt NIE den Spielstand der Geschichte.
class_name Silvester
extends Chapter2

const SPEISE := Rect2(62, -12, 9, 14)
const TAFEL := Vector3(67.4, 0, -5.0)
const BUEFFET := Vector3(62.62, 0, -5.0)
const LOEWE := Vector3(64.25, 0, -5.0)
const LKOPF := Vector3(65.1, 0, -5.0)
const UHR := Vector3(1.5, 1.75, 19.92)
# Gast: [Kennung, Name, Platz am Tisch, Blick, wo man zum Anstoßen steht]
const GAESTE := [
	["albus", "Albus", Vector3(68.45, 0, -6.0), -PI / 2, Vector3(69.45, 0, -5.6)],
	["severus", "Severus", Vector3(68.45, 0, -4.1), -PI / 2, Vector3(69.45, 0, -4.4)],
	["remus", "Remus", Vector3(67.4, 0, -2.5), PI, Vector3(67.4, 0, -1.45)],
	["alastor", "Alastor", Vector3(66.35, 0, -4.1), PI / 2, Vector3(65.5, 0, -3.5)],
]
const GAENGE := [["Speise_Eintopf", "den Eintopf", "Kürbisbrand"], ["Speise_Pastete", "die Pastete", "Elfenwein"], ["Speise_Braten", "den Braten", "Feuerwhisky"], ["Speise_Pudding", "den Pudding", "alles, was noch da ist"]]
const TOAST := {
	"albus": ["„Auf die Zitronendrops, liebe Minerva!“", "„Köstlich! Fast so gut wie Ohrenschmalz!“", "„Sssocken! Man kann nie genug SSSOCKEN haben!“", "„Für den gut vorbereiteten Geist … hicks … ist der Pudding nur das nächste große Abenteuer.“"],
	"severus": ["„… Meinetwegen.“", "„Zehn Punkte Abzug. Für die Soße.“", "„Ich kann Ruhm in Flaschen füllen. DIE hier is … leer.“", "„Nachschlag, Severus?“ – „… Immer.“"],
	"remus": ["„Haben Sie vielleicht auch Schokolade?“", "„Ist heute Vollmond? Nein? Dann noch eins.“", "„Mischief … managed. Prosssst.“", "„Auf Dora. Und auf den Kleinen.“"],
	"alastor": ["„IMMER WACHSAM! Prost.“", "„Ich trink nur aus der EIGENEN Flasche! … Gut, heute nicht.“", "„WACHSCHAM! IMMER WACHSCHAM!“", "„Mein Auge is im Glasch. WER HAT MEIN AUGE IM GLASCH?!“"],
}
const VERSTECKE := [[Vector3(-6, 0, 16.9), "Hinter dem Kübel nachsehen"], [Vector3(6, 0, 16.9), "Hinter dem Kübel nachsehen"], [Vector3(16.9, 0, -12), "Hinter dem Kübel nachsehen"], [Vector3(16.9, 0, 12), "Hinter dem Kübel nachsehen"],
	[Vector3(-6, 0, -16.9), "Hinter dem Kübel nachsehen"], [Vector3(6, 0, -16.9), "Hinter dem Kübel nachsehen"], [Vector3(18.1, 0, -4.0), "Unter der Bank nachsehen"], [Vector3(-8.0, 0, 18.1), "Unter der Bank nachsehen"],
	[Vector3(-2.3, 0, -30), "In der Rüstung nachsehen"], [Vector3(2.3, 0, -34), "In der Rüstung nachsehen"], [Vector3(2.3, 0, -46), "In der Rüstung nachsehen"], [Vector3(-2.3, 0, -54), "In der Rüstung nachsehen"]]
const NIX := ["Nur Staub. MEIN Staub.", "Hier tickt nichts. Außer mir.", "Ein Bonbonpapier. Von 1974.", "Leer. Wie mein Lohnbeutel.", "Eine Spinne. Guten Rutsch, Gisela."]
const BLEI := [
	["Ein Sarg! Ein dunkler, langer SARG!", "Das ist ein Putzschrank. Mit Fächern.", "Im neuen Jahr: endlich Stauraum."],
	["Der GRIMM! Ich sehe Zähne! Ich sehe FELL!", "Das ist Mrs. Norris. Von hinten.", "Im neuen Jahr: weiterhin Katze. Mehr braucht kein Mensch."],
	["Ein Schwert! Es hängt über Ihnen, Argus! An einem HAAR!", "Ein Mopp. Kopfüber. So trocknet er am besten.", "Im neuen Jahr: neue Fransen."],
	["Eine gewaltige FLUT! Alles wird ertrinken!", "Das ist das Mädchenklo. Jeden Dienstag.", "Im neuen Jahr: neue Dichtungen. Vielleicht."],
	["Ein gebrochenes HERZ! Oh, mein Lieber! Mein ARMER Lieber!", "Das ist ein Keks. Den hat einer angebissen.", "Im neuen Jahr: wieder Kekse. Diesmal für mich."],
	["Ein Kind! Mit einer NARBE! Es kehrt ZURÜCK!", "Oh nein.", "Im neuen Jahr … nein. NEIN. Das gießen wir noch mal."],
]

var its: Array = []
var dinge: Array = []
var leute := {}
var uhr := 0.0
var pk := {}
var schnell := false             # Test: Szenen abkürzen
var nur := ""                    # Test: nur diesen Teil spielen
var _meld := ""
var _mk := {}
var suff := 0.0                  # 0 … 1
var stolper := 0
var spruenge := 0
var minute := 1400.0             # Spielzeit in Minuten seit Mitternacht (23:20)
var zeiger: Array = []
var kasten: Array = []           # vier Knoten in der Jahreszahl
var loewenkopf := false          # gerade über dem Kopf
var katzensprung := 0
var st_ort := -1                 # Test: wo der Käfer steckt

func run(_start := 0) -> void:
	castle = g.castle
	castle.winter()
	annex = Annex.new()
	g.lnode(annex)
	annex.build(g)
	annex.castle_door_meshes()
	_speisezimmer()
	_jahresuhr()
	var snow := Chapter3.SnowFall.new()
	snow.g = g
	snow.an = annex
	g.lnode(snow)
	g.ui.set_bonus("urlaub")
	await g.make_portraits([["trelawney", "res://models/g_trelawney.glb", 0.08, 0.24]])
	while true:
		await _abend()

# ---------------------------------------------------------------- Helfer
func _it(o: Dictionary) -> Dictionary:
	var i: Dictionary = g.add_interact(o)
	its.append(i)
	return i

func _weg(i) -> void:
	if i != null:
		g.remove_interact(i)
		its.erase(i)

func _marke(key: String, p, h := 2.6) -> void:
	_marke_weg(key)
	_mk[key] = g.add_marker(p, h)

func _marke_weg(key: String) -> void:
	if _mk.has(key):
		g.remove_marker(_mk[key])
		_mk.erase(key)

func _ding(n: Node3D, p: Vector3) -> Node3D:
	g.lnode(n)
	n.global_position = p
	dinge.append(n)
	return n

func _wer(key: String, datei: String, p: Vector3, yaw: float, nm: String) -> Npc:
	var n: Npc = npc(datei, p, yaw, "student" if datei.begins_with("kid") else "adult")
	n.base_yaw = yaw
	n.set_map(nm, true)
	leute[key] = n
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

func _raeumen() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	for k in _mk.keys():
		_marke_weg(k)
	for k in leute:
		if is_instance_valid(leute[k]):
			leute[k].queue_free()
	leute.clear()
	for d in dinge:
		if is_instance_valid(d):
			d.queue_free()
	dinge.clear()
	_meld = ""
	g.ui.set_objective("")

func _rausch(v: float) -> void:
	suff = v
	if v <= 0.0:
		g.cam_roll = 0.0

func taste(aktion: String) -> String:
	return g.settings.name_von(aktion)

# ---------------------------------------------------------------- Räume
func _speisezimmer() -> void:
	var a := annex
	a.shell("speise", a.M.wood, a.M.stone, a.M.wood_dark)
	a.leisten("speise", a.M.trim, a.M.wood_dark)
	a.raumlicht("speise", Color(0.46, 0.35, 0.25), 0.85, [[Vector3(67.4, 2.7, -5.0), 1.5, 8.0], [Vector3(63.6, 2.4, -1.0), 0.7, 5.0], [Vector3(64.4, 2.2, -5.6), 1.1, 4.5]])
	a.door_mesh(Vector3(66.5, 0, SPEISE.end.y - 0.06), PI, 1.3, 2.3, "schulleiter")
	a.teppich(Vector3(67.4, 0.012, -5.0), 6.6, 3.9, 0.0, Color(0.26, 0.05, 0.05), Color(0.12, 0.09, 0.05))
	a.solid(TAFEL.x - 0.60, TAFEL.x + 0.60, TAFEL.z - 1.80, TAFEL.z + 1.80, 0.0, 0.78, null)
	a.pr("Tafel_Silvester", TAFEL)
	a.solid(62.0, 63.1, -6.2, -3.8, 0.0, 0.84, null)
	a.pr("Anrichte", BUEFFET, PI / 2)
	a.pr("Loewenfell", LOEWE, PI / 2)
	a.pr("Kamin", Vector3(66.8, 0, -11.98), 0.0, { "scale": 1.5 })
	a.solid(65.6, 68.0, -12.0, -11.0, 0.0, 2.0, null)
	HdProps.holzfeuer(a, Vector3(66.8, Y0 + 0.22, -11.62), Vector2(0.5, 0.26), 0.55, 40)
	var fl := OmniLight3D.new()
	fl.position = Vector3(66.8, Y0 + 0.9, -10.9)
	fl.light_color = Color(1.0, 0.56, 0.24)
	fl.light_energy = 2.0
	fl.omni_range = 6.0
	a.add_child(fl)
	for z in [-9.4, -5.0, -0.6]:
		a.torch(Vector3(70.78, 2.5, z), z == -5.0, -1.0)
	a.pr("Kronleuchter", Vector3(67.4, 4.2, -5.0), 0.0, { "scale": 1.7 })
	for q in [[Vector3(64.6, 0, -11.0), 0.4], [Vector3(69.4, 0, -11.0), -0.4]]:
		a.pr("Ohrensessel", q[0], q[1])
		a.solid(q[0].x - 0.45, q[0].x + 0.45, q[0].z - 0.4, q[0].z + 0.4, 0.0, 1.0, null)
	for i in 3:          # vier Schulleiter hören mit
		a.pr("Portraet_0", Vector3(62.0, 2.5, -9.6 + i * 4.6), PI / 2)
	a.pr("Karaffe", Vector3(62.7, 0.84, -5.9))
	a.pr("Karaffe", Vector3(62.5, 0.84, -5.72))
	a.kerze(Vector3(62.5, 0.84, -4.05))
	for z in [-6.35, -5.0, -3.65]:
		a.kerze(Vector3(67.4, 0.775, z))
	for e in [["", Vector3(67.4, 0, -7.5), 0.0]] + GAESTE:
		var p: Vector3 = e[2] if e.size() > 3 else e[1]
		var y: float = e[3] if e.size() > 3 else e[2]
		a.pr("Speisestuhl", p, y)
		a.solid(p.x - 0.24, p.x + 0.24, p.z - 0.24, p.z + 0.24, 0.0, 0.9, null)
	a.pr("Speisestuhl", Vector3(64.6, 0, 1.2), PI)         # der fünfte steht an der Wand

func _vor(p: Vector3, y: float, ab: float) -> Vector3:
	return p + Vector3(sin(y), 0, cos(y)) * ab

func _jahresuhr() -> void:
	var u := HdProps.make("Jahresuhr", UHR, PI)
	g.lnode(u)
	for n in ["Jahresuhr_Stunde", "Jahresuhr_Minute"]:
		var z := HdProps.make(n, Vector3(0, 2.02, 0.275 + 0.02 * zeiger.size()), 0.0)
		u.add_child(z)
		zeiger.append(z)
	for i in 4:
		var k := Node3D.new()
		u.add_child(k)
		k.position = Vector3((i - 1.5) * 0.74, 0.42, 0.275)
		kasten.append(k)
	var li := OmniLight3D.new()
	u.add_child(li)
	li.position = Vector3(0, 1.4, 1.5)
	li.light_color = Color(1.0, 0.80, 0.52)
	li.light_energy = 1.1
	li.omni_range = 5.0
	_zeit(1400.0)

func _zeit(m: float) -> void:
	minute = m
	zeiger[0].rotation.z = -TAU * fmod(m, 720.0) / 720.0
	zeiger[1].rotation.z = -TAU * fmod(m, 60.0) / 60.0

func _uhrzeit() -> String:
	return "%d:%02d" % [int(minute) / 60 % 24, int(minute) % 60]

func _ziffer(i: int, z) -> void:
	for c in kasten[i].get_children():
		c.queue_free()
	if z == null:
		return
	if z is String:
		var l := Label3D.new()
		l.text = z
		l.font = load("res://fonts/Caladea-Bold.ttf")
		l.font_size = 160
		l.pixel_size = 0.0042
		l.modulate = Color(0.10, 0.05, 0.02)
		l.shaded = true
		l.double_sided = false
		kasten[i].add_child(l)
		l.position.z = 0.012
	else:
		kasten[i].add_child(z)

# ---------------------------------------------------------------- Ablauf
func _abend() -> void:
	pk = {}; uhr = 0.0; stolper = 0; spruenge = 0; katzensprung = 0; loewenkopf = false
	_rausch(0.0)
	g.control_lock = true
	_night()
	for i in 4:
		_ziffer(i, "1999"[i])
	_zeit(1400.0)
	if nur == "" or nur == "a":
		await _dinner()
	if nur == "" or nur == "b":
		await _kaefer()
	if nur == "" or nur == "c":
		await _nullen()
	if nur == "" or nur == "d":
		await _blei()
	if nur == "" or nur == "e":
		await _mitternacht()
	await _ende()

# ---------------------------------------------------------------- 1: Abendessen für fünf
func _dinner() -> void:
	var ui: GameUI = g.ui
	var a := annex
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	ui.show_hud(false)
	g.dark_level = false
	g.filch.set_lantern_mode(2)
	var mg := _wer("mcg", "g_mcgonagall", Vector3(67.4, Y0, -7.47), 0.0, "Minerva McGonagall")
	mg.manual = true
	mg.set_solid(false)
	mg.rig.sit = 1.0
	mg.rig.seat_h = 0.5
	mg.rig.idle_type = "look"
	var glas := {}
	for e in [["", "Minerva", Vector3(67.4, 0, -7.5), 0.0]] + GAESTE:
		var t := _vor(e[2], e[3], 0.72)
		_ding(HdProps.make("Gedeck", Vector3.ZERO, e[3] + PI), t + Vector3(0, Y0 + 0.77, 0))
		var q: Vector3 = _vor(e[2], e[3], 0.82) + Vector3(cos(e[3]), 0, -sin(e[3])) * -0.27
		glas[e[0]] = _ding(HdProps.make("Weinglas", Vector3.ZERO), q + Vector3(0, Y0 + 0.77, 0))
		if e[0] != "":
			var s := HdMat.box(Vector3(0.20, 0.075, 0.006))
			var k := MeshInstance3D.new()
			k.mesh = s
			k.material_override = a.M.paper
			_ding(k, _vor(e[2], e[3], 1.03) + Vector3(0, Y0 + 0.81, 0))
			k.rotation = Vector3(-0.25, e[3] + PI, 0)
			var l := Label3D.new()
			l.text = e[1]
			l.font = load("res://fonts/Caladea-Bold.ttf")
			l.font_size = 48
			l.pixel_size = 0.0009
			l.modulate = Color(0.12, 0.07, 0.04)
			l.double_sided = false
			k.add_child(l)
			l.position.z = 0.0045
	g.place_actor(g.filch, Vector3(64.0, Y0 + 0.02, -1.4), PI - 0.5)
	g.place_actor(g.cat, Vector3(68.6, Y0 + 0.02, -10.2), 0.4)
	g.cat_pinned = true
	g.no_switch = true
	g.set_camera_behind(g.filch)
	await ui.show_card("Bonusgeschichte", "Silvester 1999", "Der Krieg ist anderthalb Jahre her. Die Frau Direktor lädt ein, wie jedes Jahr. Fünf Gedecke. Zwei Leute.", 4.2 if not schnell else 0.1)
	ui.fade(0.0, 1.0)
	g.cine_begin()
	await g.cine_move(Vector3(64.0, Y0 + 2.6, -1.0), Vector3(67.6, Y0 + 0.9, -6.0), Vector3(65.4, Y0 + 1.7, -3.4), Vector3(67.6, Y0 + 0.95, -6.6), 4.5 if not schnell else 0.2, 56.0, 46.0)
	await ui.say([["mcgonagall", "Sind alle da, Argus?"], ["filch", "Alle da, Frau Direktor. Professor Dumbledore. Professor Snape. Professor Moody. Professor Lupin."],
		["erzaehler", "Vier Stühle. Vier Kärtchen. Vier Gläser."], ["filch", "Ich kann ja ihren Teil übernehmen. Damit’s nicht schlecht wird."], ["mcgonagall", "Das ist sehr aufmerksam."]])
	g.cine_shot(Vector3(66.6, Y0 + 0.55, -6.3), Vector3(64.7, Y0 + 0.18, -4.95), 44.0)
	await ui.say([["filch", "Der LÖWE liegt immer noch da."], ["mcgonagall", "Ein Geschenk der Gryffindors. Er ist seit 1684 tot und beißt nur noch selten."]])
	g.cine_end()
	g.set_camera_behind(g.filch)
	ui.show_hud(true)
	g.control_lock = false
	ui.tip("Hol jeden Gang vom [b]Büfett[/b], bring ihn zu McGonagall und stoß dann [b]für alle vier[/b] an. Über den Löwenkopf kann man [b]springen[/b] (%s)." % taste("jump"), 9.0)
	var st := { "da": null, "nr": -1 }
	for nr in GAENGE.size():
		await _gang(nr, glas, mg, st)
	# Der fünfte Stuhl
	g.control_lock = true
	await ui.fade(1.0, 0.4)
	pk["Butler"] = maxi(6, 18 - 2 * stolper) + mini(6, spruenge * 2)
	if stolper == 0:
		g.erfolge.gib("loewe")
	_ding(HdProps.make("Speisestuhl", Vector3.ZERO, PI / 2), Vector3(66.35, Y0, -6.0))
	g.filch.setzen(Vector3(66.38, Y0, -6.0), PI / 2, 0.5)
	var kt: Vector3 = g.filch.global_position
	_rausch(0.0)
	g.cine_begin()
	g.cine_shot(Vector3(69.3, Y0 + 1.55, -4.6), Vector3(66.7, Y0 + 0.95, -6.6), 44.0)
	await ui.fade(0.0, 0.7)
	await ui.say([["mcgonagall", "Setzen Sie sich, Argus."], ["filch", "Ich … schitze scho— ich SITZE schon, Frau Direktor."],
		["mcgonagall", "Ich decke jedes Jahr für die, die fehlen. Ich habe nie für den gedeckt, der noch da ist."], ["filch", "…"], ["mcgonagall", "Nächstes Jahr sechs Gedecke."],
		["filch", "Aber dann muss ich ja für mich SELBER auch noch trinken."], ["mcgonagall", "Ja, Argus. Das ist die Idee."]] if not schnell else [["mcgonagall", "Setzen Sie sich, Argus."]])
	g.audio.play("clank", 0.0, 0.5)
	g.cam_shake = 0.5
	await ui.say([["erzaehler", "Draußen im Hof schlägt die Uhr. Dreizehn Mal."], ["mcgonagall", "… Das macht sie sonst nicht."], ["filch", "DREIZEHN?! Ich hab sie im SEPTEMBER geölt!"]])
	g.cine_end()
	g.control_lock = true
	g.filch.aufstehen()
	g.place_actor(g.filch, Vector3(kt.x - 1.2, Y0 + 0.02, -7.4), 0.0)
	_raeumen()

func _gang(nr: int, glas: Dictionary, mg: Npc, st: Dictionary) -> void:
	var ui: GameUI = g.ui
	var G: Array = GAENGE[nr]
	st.nr = nr
	for k in glas:
		_voll(glas[k], true)
	# Das Ritual
	g.control_lock = true
	var s: Array = [
		[["filch", "Der erste Gang, Frau Direktor. Dieselbe Prozedur wie letztes Jahr?"], ["mcgonagall", "Dieselbe Prozedur wie JEDES Jahr, Argus."], ["mcgonagall", "Zum Eintopf nehmen wir Kürbisbrand."]],
		[["filch", "Der zweite Gang. Dieselbe Prozedur wie letztes Jahr, Frau Direktor?"], ["mcgonagall", "Dieselbe Prozedur wie jedes Jahr, Argus. Zur Pastete den Elfenwein."]],
		[["filch", "Der dritte … Gang. Dieselbe Prossse… Prozessi… wie letztes Jahr?"], ["mcgonagall", "Wie jedes Jahr, Argus. Feuerwhisky zum Braten."], ["filch", "Muss das SEIN?"], ["mcgonagall", "Für Alastor. Er hat darauf bestanden."]],
		[["filch", "Frau … Direktorin. Direktorium. Dieschelbe Proschedur?"], ["mcgonagall", "Jedes Jahr, Argus."], ["filch", "Isch frag ja nur."]]][nr]
	await g.say(s)
	g.control_lock = false
	var ge := { "hat": false, "da": false, "t": {} }
	_marke("bf", Vector3(63.2, Y0, -5.0), 1.8)
	var w: Dictionary = _it({ "pos": Vector3(63.35, Y0, -5.0), "r": 1.35, "label": "%s nehmen" % (G[1] as String), "sound": "pickup", "on_done": func():
		ge.hat = true
		g.filch.carry(HdProps.make(G[0], Vector3.ZERO)) })
	w.label = "%s nehmen" % (str(G[1])[0].to_upper() + str(G[1]).substr(1))
	while not ge.hat:
		_tafel("Gang %d von 4: Hol [b]%s[/b] vom Büfett" % [nr + 1, G[1]])
		_torkeln(await _bild())
	_marke_weg("bf")
	_marke("mg", Vector3(66.5, Y0, -7.3), 2.0)
	_it({ "pos": Vector3(66.4, Y0, -7.4), "r": 1.45, "label": "Servieren", "on_done": func():
		ge.da = true
		var n: Node3D = g.filch.drop_carried()
		if is_instance_valid(st.da):
			st.da.queue_free()
		st.da = _ding(n, Vector3(67.4, Y0 + 0.775, -5.9))
		g.audio.play("click", -4.0, 0.7) })
	while not ge.da:
		_tafel("Gang %d von 4: Bring [b]%s[/b] zu McGonagall" % [nr + 1, G[1]])
		_torkeln(await _bild())
	_marke_weg("mg")
	g.bubble(mg, ["Auf uns, Argus.", "Vorzüglich.", "Es duftet herrlich.", "Oh, der Pudding."][nr], 2.2, 1.9)
	for e in GAESTE:
		var id: String = e[0]
		_marke("t_" + id, e[4] + Vector3(0, Y0, 0), 1.9)
		_it({ "pos": e[4] + Vector3(0, Y0, 0), "r": 1.05, "hold": 0.9, "anim": "tinker", "label": "Für %s anstoßen" % e[1], "on_done": func():
			ge.t[id] = true
			_marke_weg("t_" + id)
			_voll(glas[id], false)
			g.audio.play("click", 0.0, 1.9)
			suff = minf(1.0, (nr * 4 + ge.t.size()) / 16.0)
			g.bubble(g.filch, TOAST[id][nr], 3.0, 2.2) })
	while ge.t.size() < 4:
		_tafel("Gang %d von 4: Stoß für alle an  [b]%d/4[/b]\n[font_size=16]Im Glas: %s[/font_size]" % [nr + 1, ge.t.size(), G[2]])
		_torkeln(await _bild())
	await g.wait(1.6 if not schnell else 0.1)

func _voll(gl: MeshInstance3D, v: bool) -> void:
	for i in gl.mesh.get_surface_count():
		var m := gl.mesh.surface_get_material(i)
		if m == HdProps.material("Wein_Rot"):
			gl.set_surface_override_material(i, null if v else HdProps.material("Glas_Klar"))

# Angeheitert: die Kamera wiegt, die Beine ziehen zur Seite – und der Löwe zieht am meisten
func _torkeln(dt: float) -> void:
	if dt <= 0.0:
		return
	var f: Actor = g.filch
	g.cam_roll = sin(uhr * 1.1) * 0.075 * suff
	var p := f.global_position
	if f.speed > 0.4 and f.is_on_floor() and suff > 0.05:
		var zu := Vector3(LKOPF.x - p.x, 0, LKOPF.z - p.z)
		var ab := Vector3(cos(f.yaw), 0, -sin(f.yaw)) * sin(uhr * 1.7) * 0.75 * suff
		if zu.length() < 2.4 and zu.length() > 0.3:
			ab += zu.normalized() * 0.55 * suff
		f.move_and_collide(ab * dt)
	var d := Vector2(p.x - LKOPF.x, p.z - LKOPF.z).length()
	if d < 0.40:
		if not loewenkopf:
			loewenkopf = true
			if p.y - Y0 > 0.12 or not f.is_on_floor():
				spruenge += 1
				g.bubble(f, ["HA! Drüber!", "Nicht mit MIR, Mieze!", "Hopp.", "Und noch mal! HA!", "Der hat gezuckt. Ich hab’s GESEHEN."][mini(spruenge - 1, 4)], 1.8, 2.2)
			else:
				stolper += 1
				g.cam_shake = 0.45
				g.audio.play("clank", -4.0, 1.4)
				g.audio.play("splat", -8.0, 1.2)
				f.velocity = Vector3(sin(f.yaw) * 2.0, 2.6, cos(f.yaw) * 2.0)
				g.bubble(f, ["WUAH—! … Nichts passiert.", "Verdammter LÖWE!", "Jedes Jahr. JEDES JAHR!", "Wer legt denn da einen LÖWEN hin?!", "Der war doch eben noch DA drüben!", "Entschuldigen Sie, Herr Löwe."][mini(stolper - 1, 5)], 2.4, 2.2)
	elif d > 0.75:
		loewenkopf = false

# ---------------------------------------------------------------- 2: Der Jahrtausendkäfer
func _hof(titel: String, text: String) -> void:
	var ui: GameUI = g.ui
	await ui.fade(1.0, 0.3)
	ui.show_hud(false)
	g.dark_level = true
	g.cat_pinned = false
	g.no_switch = false
	g.place_actor(g.filch, Vector3(1.5, 0.05, 15.0), 0.0)
	g.place_actor(g.cat, Vector3(2.6, 0.05, 15.2), 0.0)
	g.set_camera_behind(g.filch)
	if titel != "":
		await ui.show_card(titel, "", text, 3.4 if not schnell else 0.1)

func _bug() -> Dictionary:
	var n := Node3D.new()
	var leib := HdProps.make("Kaefer_Leib", Vector3.ZERO)
	n.add_child(leib)
	var fl: Array = []
	for s in ["L", "R"]:
		var d := HdProps.make("Kaefer_Deckel_" + s, Vector3(0, 0.075, 0.075))
		n.add_child(d)
		var f := HdProps.make("Kaefer_Fluegel_" + s, Vector3(0, 0.155, 0.04))
		n.add_child(f)
		fl.append([d, f, -1.0 if s == "L" else 1.0])
	n.scale = Vector3.ONE * 1.45
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.6, 0.25)
	l.light_energy = 1.2
	l.omni_range = 3.2
	l.position.y = 0.3
	n.add_child(l)
	_ding(n, Vector3(0, -20, 0))
	return { "n": n, "fl": fl, "flieg": 0.0 }

func _flattern(b: Dictionary, auf: float) -> void:
	b.flieg = move_toward(b.flieg, auf, 0.12)
	for e in b.fl:
		e[0].rotation = Vector3(0.55 * b.flieg, 0, -e[2] * 1.15 * b.flieg)
		e[1].visible = b.flieg > 0.3
		e[1].rotation.z = e[2] * sin(g.t * 70.0) * 0.7

func _kaefer() -> void:
	var ui: GameUI = g.ui
	await _hof("Kurz vor Mitternacht", "Zwanzig nach elf. Im Hof tickt etwas, das nicht ticken soll.")
	var mg := _wer("mcg", "g_mcgonagall", Vector3(3.6, 0, 16.2), -2.6, "Minerva McGonagall")
	var b := _bug()
	var bn: Node3D = b.n
	bn.global_position = UHR + Vector3(0.6, 0.55, -0.42)
	bn.rotation = Vector3(-PI / 2, PI, 0)
	ui.fade(0.0, 0.6)
	g.cine_begin()
	g.cine_shot(Vector3(-1.2, 1.7, 13.4), Vector3(1.6, 2.7, 19.8), 50.0)
	await ui.say([["filch", "Die Uhr geht doch. Zeiger, Ziffern, Neunzehnhundertneunund…"]])
	for i in 4:
		_ziffer(i, null)
		g.audio.play("click", 2.0, 0.6 + 0.1 * i)
		bn.global_position = UHR + Vector3(1.1 - i * 0.74, 0.55, -0.42)
		await g.cine_wait(0.35)
	g.cine_shot(Vector3(0.2, 2.2, 17.2), Vector3(0.0, 2.3, 19.8), 40.0)
	await ui.say([["filch", "… Es FRISST das Jahr."], ["mcgonagall", "Ein Jahrtausendkäfer. Die Muggel haben auch welche. Bei denen sitzen sie in Maschinen."],
		["mcgonagall", "Wenn um zwölf keine Zahl dasteht, weiß das Schloss nicht, welches Jahr es ist. Dann rät es."], ["filch", "Und was rät es?"], ["mcgonagall", "Beim letzten Mal: 1348."], ["filch", "Das ist doch das mit der—"], ["mcgonagall", "Ja, Argus. Das mit der Pest."]] if not schnell else [["filch", "… Es FRISST das Jahr."]])
	var tw := bn.create_tween()
	tw.tween_property(bn, "global_position", Vector3(-3.0, 5.0, 8.0), 1.2)
	g.audio.play("whoosh", 0.0, 1.6)
	for i in 40:
		_flattern(b, 1.0)
		await g.get_tree().process_frame
	g.cine_end()
	g.set_camera_behind(g.filch)
	ui.show_hud(true)
	g.control_lock = false
	ui.tip("Der Käfer [b]tickt[/b]. Je näher du bist, desto schneller. Sieh nach, wo er steckt, und hau ihm dann mit dem [b]Mopp[/b] (%s) die Ziffern wieder heraus." % taste("interact"), 10.0)
	var st := { "p": "steckt", "ort": 9, "n": 0, "leben": 1, "t": 0.0, "tick": 0.0, "ziel": Vector3.ZERO, "biss": 0.0, "pause": 0.0, "sperre": 0.0 }
	st.ort = _naechstes_versteck(-1)
	bn.visible = false
	for i in VERSTECKE.size():
		var nr := i
		_it({ "pos": VERSTECKE[i][0], "r": 1.35, "who": "any", "immer": true, "label": VERSTECKE[i][1], "cond": func(): return st.p == "steckt" and uhr > st.sperre, "on_done": func():
			st.sperre = uhr + 0.8
			if nr != st.ort:
				g.bubble(g.active, NIX.pick_random() if g.active == g.filch else "Mrr.", 1.8, 2.1 if g.active == g.filch else 0.9)
				g.audio.play("click", -8.0, 0.8)
				return
			st.p = "fliegt"
			st.t = 0.0
			st.leben = 1 if st.n < 2 else 2
			bn.visible = true
			bn.global_position = VERSTECKE[nr][0] + Vector3(0, 0.6, 0)
			st.ziel = bn.global_position + Vector3(0, 1.0, 0)
			g.audio.play("alert", -4.0, 1.5)
			g.bubble(g.filch, ["DA! Da ist er!", "RAUS da!", "Gib das JAHR her!", "Letzte Ziffer, Freundchen!"][st.n], 1.8, 2.2) })
	_it({ "pos": func(): return Vector3(bn.global_position.x, g.active.global_position.y, bn.global_position.z), "r": 2.4, "who": "filch", "immer": true, "label": "DRAUFHAUEN!", "cond": func(): return st.p == "fliegt" and st.t > 0.6, "on_done": func():
		if g.t < st.pause:
			return
		st.pause = g.t + 0.45
		if g.filch.rig:
			g.filch.rig.mopping = true
			g.get_tree().create_timer(0.3).timeout.connect(func(): if g.filch.rig: g.filch.rig.mopping = false)
		g.audio.play("clank", -2.0, 1.8)
		st.leben -= 1
		if st.leben > 0:
			st.ziel = _um_filch(6.0)
			g.bubble(g.filch, "Der ist ja aus BLECH!", 1.6, 2.2)
			return
		_ziffer_raus(bn.global_position, "1999"[st.n])
		st.n += 1
		ui.toast("Eine %s! %d von 4 Ziffern." % ["1999"[st.n - 1], st.n], 2.4)
		g.audio.play("success", -6.0)
		st.p = "flieht"
		st.t = 0.0 })
	var t0 := uhr
	while st.n < 4 or st.p != "flieht":
		var dt := await _bild()
		if dt <= 0.0:
			continue
		_zeit(minf(1437.0, 1400.0 + (uhr - t0) / 240.0 * 30.0))
		st.t += dt
		var a: Vector3 = g.active.global_position
		if st.p == "steckt":
			st_ort = st.ort
			var v: Vector3 = VERSTECKE[st.ort][0]
			var d := Vector2(v.x - a.x, v.z - a.z).length()
			var k := clampf(1.0 - (d - 1.5) / 34.0, 0.0, 1.0)
			st.tick -= dt
			if st.tick <= 0.0:
				st.tick = lerpf(1.5, 0.13, k * k)
				g.audio.play("click", lerpf(-16.0, 2.0, k), lerpf(1.2, 1.9, k))
			var balken := int(round(k * k * 10.0))
			_tafel("Finde den [b]Jahrtausendkäfer[/b]   %d/4 Ziffern   ·   [b]%s Uhr[/b]\n[font_size=18]Ticken  [color=#c8741c]%s[/color][color=#9b8a6a]%s[/color][/font_size]" % [st.n, _uhrzeit(), "■".repeat(balken), "□".repeat(10 - balken)])
			continue
		_flattern(b, 1.0)
		var zu: Vector3 = st.ziel - bn.global_position
		if st.p == "flieht":
			if st.t > 1.6:
				st.ort = _naechstes_versteck(st.ort)
				st.p = "steckt"
				bn.visible = false
				g.bubble(g.filch, ["Zurück in die Dose mit dir!", "Weg ist er. Hör hin, Filch. HÖR hin.", "Wo tickt’s … wo tickt’s …"].pick_random(), 2.2, 2.2)
			else:
				bn.global_position += Vector3(sin(g.t * 6.0) * 2.0, 5.0, cos(g.t * 5.0) * 2.0) * dt
			continue
		_tafel("[b]Drauf![/b]   %d/4 Ziffern   ·   [b]%s Uhr[/b]\n[font_size=18]Mit dem Mopp, wenn er nah ist[/font_size]" % [st.n, _uhrzeit()])
		if zu.length() < 0.5:
			st.ziel = _um_filch(3.4) if randf() < 0.45 else g.filch.global_position + Vector3(0, 1.45, 0)
		var tempo: float = 3.0 + 0.5 * st.n
		bn.global_position += zu.limit_length(1.0) * tempo * dt + Vector3(0, sin(g.t * 9.0) * 0.5 * dt, 0)
		bn.global_position.y = clampf(bn.global_position.y, 0.5, 2.6)
		if zu.length() > 0.2:
			bn.rotation = Vector3(-0.35, lerp_angle(bn.rotation.y, atan2(zu.x, zu.z), minf(1.0, dt * 8.0)), 0)
		if g.t > st.biss and bn.global_position.distance_to(g.filch.global_position + Vector3(0, 1.4, 0)) < 0.55:
			st.biss = g.t + 2.4
			st.ziel = _um_filch(4.5)
			g.hurt(5.0, "Er hat einen KNOPF gefressen!")
		if st.t > 32.0:         # verliert die Geduld und verkriecht sich woanders
			st.ort = _naechstes_versteck(st.ort)
			st.p = "steckt"
			bn.visible = false
			ui.toast("Er hat sich wieder verkrochen.", 2.0)
	var spaet := maxf(0.0, (uhr - t0) - 150.0)
	pk["Käfer"] = clampi(26 - int(spaet / 12.0), 12, 26)
	if g.dev_mode != "":
		print("DEV: Käfer %d s, %s Uhr" % [int(uhr - t0), _uhrzeit()])
	bn.visible = false
	_raeumen()

func _naechstes_versteck(alt: int) -> int:
	var a: Vector3 = g.active.global_position
	var gut: Array = []
	for i in VERSTECKE.size():
		if i != alt and Vector2(VERSTECKE[i][0].x - a.x, VERSTECKE[i][0].z - a.z).length() > 9.0:
			gut.append(i)
	return gut.pick_random() if not gut.is_empty() else (alt + 1) % VERSTECKE.size()

func _um_filch(r: float) -> Vector3:
	var a: Vector3 = g.filch.global_position
	var w := randf() * TAU
	var p := a + Vector3(cos(w) * r, randf_range(1.0, 2.2), sin(w) * r)
	if a.z < -21.0:                      # im Korridor nicht durch die Wand
		p.x = clampf(p.x, -3.0, 3.0)
	else:
		p.x = clampf(p.x, -18.5, 18.5)
		p.z = clampf(p.z, -18.5, 18.5)
	return p

func _ziffer_raus(p: Vector3, z: String) -> void:
	var l := Label3D.new()
	l.text = z
	l.font = load("res://fonts/Caladea-Bold.ttf")
	l.font_size = 160
	l.pixel_size = 0.004
	l.modulate = Color(1.0, 0.8, 0.35)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.outline_size = 14
	_ding(l, p)
	var tw := l.create_tween()
	tw.tween_property(l, "global_position", p + Vector3(0, 1.1, 0), 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(l, "modulate:a", 0.0, 0.9)
	tw.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.9)

# ---------------------------------------------------------------- 3: Drei Nullen und eine Zwei
func _nullen() -> void:
	var ui: GameUI = g.ui
	await _hof("", "")
	_zeit(maxf(minute, 1420.0))
	for i in 4:
		_ziffer(i, null)
	var mg := _wer("mcg", "g_mcgonagall", Vector3(3.6, 0, 16.2), -2.6, "Minerva McGonagall")
	var ha := _wer("hagrid", "g_hagrid", Vector3(-11.5, 0, 12.5), 2.2, "Hagrid")
	ha.rig.idle_type = "hips"
	ui.fade(0.0, 0.6)
	g.cine_begin()
	g.cine_shot(Vector3(-0.9, 1.75, 13.2), Vector3(2.7, 1.6, 17.0), 46.0)
	await ui.say([["filch", "Da. Eins. Neun. Neun. Neun. Alle wieder da. Etwas angekaut."], ["mcgonagall", "Argus. In dreißig Minuten brauchen wir keine Neunen."], ["filch", "…"], ["filch", "Man kann sie UMDREHEN."],
		["mcgonagall", "1666 war auch kein gutes Jahr."], ["mcgonagall", "Wir brauchen eine Zwei. Und drei Nullen."], ["filch", "Runde Sachen. Mit Loch. Ich bin HAUSMEISTER. Ich finde runde Sachen mit Loch."]] if not schnell else [["filch", "Drei Nullen."]])
	g.cine_end()
	g.set_camera_behind(g.filch)
	ui.show_hud(true)
	g.control_lock = false
	var st := { "k": 0, "rein": false }
	var kranz := _ding(HdProps.make("Festkranz", Vector3.ZERO, 0.0, { "scale": 0.62 }), Vector3(-4.6, 2.15, -19.86))
	var brille := _ding(HdProps.make("Klobrille", Vector3.ZERO, 1.2), Vector3(18.55, 0.50, -4.7))
	brille.rotation = Vector3(0, 1.2, 0)
	var kr := HdProps.make("Kringel", Vector3.ZERO, 0.0, { "scale": 1.6 })
	ha.in_hand(kr, Vector3(0, -0.10, 0.12))
	var nimm := func(key: String, n: Node3D, satz: String):
		st.k += 1
		_marke_weg(key)
		if is_instance_valid(n):
			n.visible = false
		g.audio.play("pickup")
		g.bubble(g.filch, satz, 3.0, 2.2)
	_it({ "pos": Vector3(-4.6, 0, -18.7), "r": 1.7, "label": "Kranz abnehmen", "on_done": func(): nimm.call("a", kranz, "Rund. Loch. Tannengrün. Das ist eine festliche Null.") })
	_it({ "pos": Vector3(18.0, 0, -4.7), "r": 1.7, "label": "Klobrille nehmen", "on_done": func(): nimm.call("b", brille, "Wer lässt denn eine KLOBRILLE … Egal. Null ist Null.") })
	_it({ "pos": func(): return ha.global_position, "r": 2.2, "label": "Hagrid nach dem Kringel fragen", "on_done": func():
		var c: int = await g.choose("Hagrid hält einen Kringel in der Hand.", ["„Den brauch ich. Im Namen der ZEIT.“", "„Hagrid … bitte.“", "„Der ist beschlagnahmt.“"], "", false)
		await g.say([[["hagrid", "Im Namen der … was? Na gut. Hab eh noch neun."], ["hagrid", "Sag ’Zeit’, ich lass grüßen."]],
			[["hagrid", "Hast du grad BITTE gesagt? Argus! Hier! Nimm! Nimm zwei! … Nee, den andern hab ich gegessen."]],
			[["hagrid", "Kannst doch nich’ mein ABENDESSEN beschlagnahmen!"], ["filch", "Artikel neun. Runde Backwaren nach 23 Uhr."], ["hagrid", "… Den gibt’s nich’, den Artikel."], ["filch", "Beweis es."]]][c])
		if c == 1:
			pk["Bitte"] = 2
		nimm.call("c", kr, "Zuckerguss. Klebt wenigstens von allein.") })
	_it({ "pos": Vector3(16.6, 0, 5.0), "r": 1.6, "label": "Brunnenrand messen", "on_done": func(): g.bubble(g.filch, "Rund. Loch. Zwei Tonnen. NEIN.", 2.6, 2.2) })
	_marke("c", ha.global_position, 3.2)
	_marke("a", Vector3(-4.6, 0, -18.9), 2.9)
	_marke("b", Vector3(18.4, 0, -4.7), 2.0)
	while st.k < 3 or ui.dialog_active:
		_tafel("Besorg [b]drei Nullen[/b]: rund und mit Loch  [b]%d/3[/b]" % st.k)
		await _bild()
	_marke("u", Vector3(UHR.x, 0, 18.2), 3.2)
	_it({ "pos": Vector3(UHR.x, 0, 17.9), "r": 2.2, "hold": 2.0, "anim": "tinker", "label": "Nullen einsetzen", "sound": "clank", "on_done": func(): st.rein = true })
	while not st.rein:
		_tafel("Setz die Nullen in die [b]Uhr[/b] ein")
		await _bild()
	_marke_weg("u")
	g.control_lock = true
	_nullen_rein()
	g.place_actor(g.filch, Vector3(-0.6, 0.05, 16.3), 0.5)
	g.place_actor(g.cat, Vector3(-1.6, 0.05, 16.9), 0.6)
	mg.global_position = Vector3(3.4, 0, 16.6)
	mg.face_point(Vector3(1.0, 0, 18.0))
	g.cine_begin()
	g.cine_shot(Vector3(1.3, 1.9, 14.6), Vector3(1.5, 2.35, 19.8), 48.0)
	await ui.say([["filch", "Null. Null. Null. Sieht doch AUS wie was."], ["mcgonagall", "Und die Zwei?"]])
	var weg := []
	while true:
		var opt := ["Eine der Neunen verbiegen", "Einen Schwan besorgen", "Mrs. Norris ansehen"]
		var c: int = await g.choose("Woher kriegt man jetzt eine ZWEI?", opt, "", false)
		if c == 2:
			break
		if c in weg:
			await ui.say([["mcgonagall", "Das hatten wir schon, Argus."]])
			continue
		weg.append(c)
		await ui.say([[["filch", "Nur ein BISSCHEN biegen …"], ["erzaehler", "Es macht „ping“. Die Neun ist jetzt ein Komma."], ["mcgonagall", "Zweitausend Komma. Sehr präzise."]],
			[["filch", "Ein Schwan sieht aus wie eine Zwei."], ["mcgonagall", "Es ist Dezember. Der See ist zu. Und der letzte Schwan hat Sie gebissen."], ["filch", "Er hat ANGEFANGEN."]]][c])
	g.place_actor(g.cat, UHR + Vector3(1.11, 0.03, -0.20), PI / 2)
	g.cat_pinned = true
	g.cat.frozen = true
	g.audio.play("meow", -2.0, 1.0)
	g.cine_shot(Vector3(2.2, 2.2, 17.0), Vector3(2.3, 2.15, 19.7), 44.0)
	await ui.say([["erzaehler", "Hals gebogen. Rücken rund. Schwanz flach auf dem Sims. Von vorn, mit etwas Abstand und gutem Willen:"], ["filch", "Eine ZWEI."], ["norris", "Mrau."], ["mcgonagall", "Sie muss bis Mitternacht stillhalten."],
		["filch", "Mrs. Norris hat in dreißig Jahren noch NIE—"], ["erzaehler", "Mrs. Norris gähnt. Einen Moment lang ist es das Jahr 7000."]] if not schnell else [["filch", "Eine ZWEI."]])
	g.cine_end()
	pk["Nullen"] = 14 - 2 * weg.size()
	g.control_lock = true
	_raeumen()

func _nullen_rein() -> void:
	var k := HdProps.make("Festkranz", Vector3(0, 0.05, 0.03), 0.0, { "scale": 0.36 })
	_ziffer(1, k)
	var kb := HdProps.make("Klobrille", Vector3(0, 0, 0.02), 0.0, { "scale": 1.0 })
	kb.rotation.x = PI / 2
	_ziffer(2, kb)
	var kr := HdProps.make("Kringel", Vector3(0, 0, 0.02), 0.0, { "scale": 2.7 })
	kr.rotation.x = PI / 2
	_ziffer(3, kr)

# ---------------------------------------------------------------- 4: Bleigießen
func _katze_als_zwei() -> void:
	g.place_actor(g.cat, UHR + Vector3(1.11, 0.03, -0.20), PI / 2)
	g.cat_pinned = true
	g.cat.frozen = true
	g.no_switch = true

func _gaeste() -> void:
	var i := 0
	for e in [["g_hagrid", Vector3(-4.6, 0, 12.6), "Hagrid"], ["g_slughorn", Vector3(6.4, 0, 13.0), "Horace Slughorn"], ["s2", Vector3(-1.8, 0, 11.9), "Schülerin"], ["kid2", Vector3(4.6, 0, 11.7), "Schüler"], ["s5", Vector3(-3.1, 0, 14.4), "Schüler"],
		["kid4", Vector3(0.4, 0, 11.0), "Schülerin"], ["s4", Vector3(5.4, 0, 15.2), "Schüler"], ["s6", Vector3(2.5, 0, 10.6), "Schülerin"]]:
		var n := _wer("gast%d" % i, e[0], e[1], 0.0, e[2])
		n.look_target = null
		n.face_point(UHR)
		n.base_yaw = n.yaw
		i += 1

func _blei() -> void:
	var ui: GameUI = g.ui
	await _hof("", "")
	_zeit(1440.0 - 9.0)
	_nullen_rein()
	_ziffer(0, null)
	_katze_als_zwei()
	_gaeste()
	var tr := _wer("trel", "g_trelawney", Vector3(11.6, 0, 16.4), -2.0, "Sibyll Trelawney")
	var ti := _ding(HdProps.make("Kartentisch", Vector3.ZERO, 0.0), Vector3(10.6, 0, 15.9))
	var hoehe: float = (ti as MeshInstance3D).mesh.get_aabb().end.y
	_ding(HdProps.make("Eimer_Wasser", Vector3.ZERO), Vector3(9.8, 0, 16.6))
	var loeffel: Array = []
	for i in 3:
		loeffel.append(_ding(HdProps.make("Bleiloeffel", Vector3.ZERO, 0.4 - i * 0.4), Vector3(10.35 + i * 0.25, hoehe + 0.005, 15.9)))
	var kz := _ding(HdProps.make("Kerzenhalter", Vector3.ZERO), Vector3(10.6, hoehe, 16.12))
	HdProps.flammen(kz, [Vector3(0, 0.215, 0)], 0.3)
	var li := OmniLight3D.new()
	li.light_color = Color(1.0, 0.7, 0.4)
	li.light_energy = 1.6
	li.omni_range = 4.0
	_ding(li, Vector3(10.6, hoehe + 0.7, 15.9))
	ui.fade(0.0, 0.6)
	ui.show_hud(true)
	g.control_lock = false
	_marke("t", Vector3(10.6, 0, 15.6), 2.6)
	var st := { "da": false }
	_it({ "pos": Vector3(10.4, 0, 15.0), "r": 1.9, "label": "Blei gießen", "on_done": func(): st.da = true })
	g.bubble(tr, "Argus! Das Blei RUFT Sie!", 3.0)
	while not st.da:
		_tafel("Noch neun Minuten. [b]Trelawney[/b] winkt dich an ihren Tisch")
		await _bild()
	_marke_weg("t")
	g.control_lock = true
	g.place_actor(g.filch, Vector3(9.7, 0.05, 15.3), 0.9)
	g.cine_begin()
	g.cine_shot(Vector3(8.6, 1.75, 13.6), Vector3(10.9, 1.25, 16.2), 42.0)
	await ui.say([["trelawney", "Das Blei, Argus, lügt NIE."], ["filch", "Es ist ein Löffel."], ["trelawney", "Wählen Sie. Ihr ganzes nächstes Jahr liegt in Ihrer Hand!"]])
	var runden := 0
	var letzte := -1
	while true:
		var c: int = await g.choose("Welcher Löffel?", ["Der linke", "Der mittlere", "Der, der schon tropft"], "", false)
		loeffel[c].visible = false
		g.audio.play("zischen", 0.0, 1.3)
		var f := _ding(HdProps.make("Bleiform_%d" % c, Vector3.ZERO, randf() * TAU, { "scale": 1.5 }), Vector3(10.6, hoehe + 0.01, 15.72))
		g.cine_shot(Vector3(10.35, hoehe + 0.42, 15.0), Vector3(10.6, hoehe + 0.05, 15.74), 34.0)
		await g.cine_wait(1.0)
		var i := randi() % BLEI.size()
		if i == letzte or runden > 0 and i == 5:
			i = (i + 1) % 5
		letzte = i
		await ui.say([["trelawney", BLEI[i][0]], ["filch", BLEI[i][1]], ["erzaehler" if i != 5 else "filch", BLEI[i][2]]])
		f.queue_free()
		loeffel[c].visible = true
		g.cine_shot(Vector3(8.6, 1.75, 13.6), Vector3(10.9, 1.25, 16.2), 42.0)
		runden += 1
		if i == 5 and runden < 2:
			continue
		break
	await ui.say([["trelawney", "Und mir? Was gießen Sie MIR, Argus?"], ["filch", "Nichts. Sie haben’s auf den Tisch gekleckert."], ["trelawney", "Ich hab es KOMMEN sehen."]])
	pk["Blei"] = 6
	g.cine_end()
	g.control_lock = true
	_raeumen()

# ---------------------------------------------------------------- 5: Mitternacht
func _knall(p: Vector3, farbe: Color, leute_da := true) -> void:
	var n := Node3D.new()
	_ding(n, p)
	for k in 2:
		var s := Chapter8._funken(farbe if k == 0 else farbe.lerp(Color.WHITE, 0.5), 260)
		s.one_shot = true
		s.explosiveness = 0.97
		s.lifetime = 2.4
		s.visibility_aabb = AABB(Vector3(-30, -30, -30), Vector3(60, 60, 60))
		var pm: ParticleProcessMaterial = s.process_material
		pm.initial_velocity_min = 5.0 + k * 3.0
		pm.initial_velocity_max = 7.5 + k * 3.5
		pm.gravity = Vector3(0, -2.6, 0)
		pm.damping_min = 1.6
		pm.damping_max = 2.4
		var q: QuadMesh = s.draw_pass_1
		q.size = Vector2(0.11, 0.62)
		n.add_child(s)
		s.emitting = true
	var l := OmniLight3D.new()
	l.light_color = farbe
	l.light_energy = 14.0
	l.omni_range = 60.0
	l.omni_attenuation = 0.6
	n.add_child(l)
	l.create_tween().tween_property(l, "light_energy", 0.0, 1.5)
	g.audio.play("donner%d" % (randi() % 2), -10.0 if leute_da else -4.0, randf_range(1.5, 2.1))
	g.get_tree().create_timer(3.4).timeout.connect(func():
		if is_instance_valid(n):
			dinge.erase(n)
			n.queue_free())

func _mitternacht() -> void:
	var ui: GameUI = g.ui
	await _hof("", "")
	_nullen_rein()
	_ziffer(0, null)
	_katze_als_zwei()
	_gaeste()
	var mg := _wer("mcg", "g_mcgonagall", Vector3(4.2, 0, 16.6), -0.6, "Minerva McGonagall")
	mg.face_point(UHR)
	var b := _bug()
	var bn: Node3D = b.n
	_zeit(1439.0)
	g.place_actor(g.filch, Vector3(1.6, 0.05, 15.6), 0.0)
	g.set_camera_behind(g.filch)
	ui.fade(0.0, 0.6)
	g.cine_begin()
	g.cine_shot(Vector3(-2.6, 1.8, 9.4), Vector3(1.6, 2.7, 19.8), 50.0)
	await ui.say([["mcgonagall", "Noch eine Minute! Alle zählen mit!"], ["filch", "Mrs. Norris. NICHT. BEWEGEN."], ["erzaehler", "Irgendwo tickt es wieder."]])
	g.cine_end()
	g.set_camera_behind(g.filch)
	ui.show_hud(true)
	g.control_lock = false
	ui.tip("Mrs. Norris muss [b]stillhalten[/b]. Red ihr gut zu – und verscheuch den [b]Käfer[/b], bevor sie danach schlägt.", 8.0)
	var st := { "z": 0.25, "k": 11.0, "n": 11, "bug": Vector3(-6, 4, 10), "weg": 3.0, "pause": 0.0, "lob": 0.0 }
	bn.global_position = st.bug
	_it({ "pos": Vector3(UHR.x + 0.6, 0, 17.6), "r": 3.4, "immer": true, "rang": 0.6, "label": "„Gaaanz ruhig, meine Süße.“", "cond": func(): return g.t > st.lob, "on_done": func():
		st.lob = g.t + 1.3
		st.z = maxf(0.0, st.z - 0.30)
		g.bubble(g.filch, ["Gaaanz ruhig, meine Süße.", "Brav. Brave Zwei.", "Nicht zucken. NICHT ZUCKEN.", "Gleich gibt’s Hering. Zweitausend Heringe."].pick_random(), 1.4, 2.2) })
	_it({ "pos": func(): return Vector3(bn.global_position.x, 0, bn.global_position.z), "r": 3.0, "immer": true, "label": "KÄFER VERSCHEUCHEN!", "cond": func(): return st.weg <= 0.0 and bn.global_position.distance_to(g.cat.global_position) < 2.2, "on_done": func():
		if g.t < st.pause:
			return
		st.pause = g.t + 0.4
		st.weg = randf_range(3.0, 4.6)
		g.audio.play("clank", -2.0, 1.8)
		if g.filch.rig:
			g.filch.rig.mopping = true
			g.get_tree().create_timer(0.3).timeout.connect(func(): if g.filch.rig: g.filch.rig.mopping = false) })
	while st.k > 0.0:
		var dt := await _bild()
		if dt <= 0.0:
			continue
		_flattern(b, 1.0)
		st.weg -= dt
		var ziel: Vector3 = g.cat.global_position + Vector3(sin(g.t * 2.1) * 0.7, 0.35 + 0.25 * sin(g.t * 3.3), -0.75 + 0.2 * cos(g.t * 2.7)) if st.weg <= 0.0 else Vector3(sin(g.t * 0.9) * 7.0, 5.0, 10.0 + cos(g.t * 0.8) * 4.0)
		var zu: Vector3 = ziel - bn.global_position
		bn.global_position += zu.limit_length(1.0) * (7.0 if st.weg > 0.0 else 4.2) * dt
		if zu.length() > 0.2:
			bn.rotation.y = lerp_angle(bn.rotation.y, atan2(zu.x, zu.z), minf(1.0, dt * 6.0))
		var nah := bn.global_position.distance_to(g.cat.global_position) < 1.5
		st.z += dt * (0.20 if nah else 0.075) * g.schwer(0.7, 1.25)
		st.k -= dt / 2.6
		if int(ceil(st.k)) < st.n and st.n > 1:
			st.n = int(ceil(st.k))
			g.audio.play("click", 2.0, 0.7)
			g.bubble(leute.values()[st.n % leute.size()], ["", "EINS!", "ZWEI!", "DREI!", "VIER!", "FÜNF!", "SECHS!", "SIEBEN!", "ACHT!", "NEUN!", "ZEHN!"][st.n], 1.6, 2.3)
		_zeit(1440.0 - st.k / 11.0)
		g.ui.detect(g.screen_pos(g.cat.global_position + Vector3.UP * 0.8), minf(1.0, st.z))
		_tafel("Mrs. Norris muss [b]stillhalten[/b]!\n[font_size=26][b]%d[/b][/font_size]" % clampi(int(ceil(st.k)), 1, 10))
		if st.z >= 1.0:
			katzensprung += 1
			st.z = 0.2
			st.weg = 5.0
			g.audio.play("meow", 0.0, 1.2)
			var cp: Vector3 = g.cat.global_position
			g.cat.global_position = cp + Vector3(0, 0, -1.4)
			g.bubble(g.filch, "NEIN! ZURÜCK! Du bist eine ZWEI!", 2.4, 2.2)
			if katzensprung <= 2:
				st.k = 10.99
				st.n = 11
				ui.toast("0200? Noch mal von vorn! ZEHN …", 3.0)
			await g.wait(0.7)
			g.cat.global_position = cp
	g.ui.detect(null)
	pk["Stillgehalten"] = maxi(8, 24 - 8 * katzensprung)
	if katzensprung == 0:
		g.erfolge.gib("zwei")
	# Zwölf Uhr
	g.control_lock = true
	_zeit(1440.0)
	bn.visible = false
	for i in 3:
		g.audio.play("clank", 2.0, 0.42)
		await g.wait(0.45 if not schnell else 0.05)
	var an := { "an": true }
	_feuerwerk(an)
	g.cine_begin()
	await g.cine_move(Vector3(1.5, 1.4, 11.0), Vector3(1.5, 2.6, 19.8), Vector3(1.5, 1.2, 3.0), Vector3(1.5, 9.5, 19.8), 5.0 if not schnell else 0.3, 44.0, 62.0)
	await ui.say([["erzaehler", "Zweitausend. Das Schloss überlegt kurz. Dann glaubt es das."], ["hagrid", "PROSIT NEUJAHR!"], ["filch", "Keiner. Hat. Sich. BEWEGT."]] if katzensprung == 0 else [["erzaehler", "Zweitausend. Mit etwas Verspätung. Das Schloss drückt ein Auge zu."], ["hagrid", "PROSIT NEUJAHR!"], ["filch", "Das sagen wir KEINEM."]])
	g.cine_end()
	g.cat.frozen = false
	g.cat_pinned = false
	g.place_actor(g.cat, Vector3(0.4, 0.05, 16.4), PI)
	# Das Kind mit der Rakete
	var ki := _wer("raketenkind", "kid3", Vector3(-1.2, 0, 14.0), 1.2, "Erstklässler")
	var ra := HdProps.make("Rakete", Vector3.ZERO)
	ki.in_hand(ra, Vector3(0, -0.05, 0.1))
	g.place_actor(g.filch, Vector3(0.6, 0.05, 14.6), -1.9)
	ki.face_point(g.filch.global_position)
	g.cine_begin()
	g.cine_shot(Vector3(0.6, 1.5, 11.4), Vector3(-0.4, 1.15, 14.4), 42.0)
	await ui.say([["kind", "Mr. Filch? Ich hab noch eine. Aber … die sind ja verboten."], ["filch", "…"]])
	var c: int = await g.choose("Eine Rakete. In den Händen eines Erstklässlers.", ["Beschlagnahmen", "„Gib her. Das macht man SO.“", "„Zusammen. Auf drei.“"], "", false)
	if c == 0:
		await ui.say([["filch", "Beschlagnahmt."], ["kind", "… Ja, Sir."], ["erzaehler", "Er steckt sie in den Mantel. Dort liegt sie heute noch. Neben elf anderen, die er nie angezündet hat."]])
	else:
		await ui.say([["filch", "Gib her. Docht nach UNTEN. Wer hat euch das beigebracht?!"], ["kind", "Keiner, Sir."], ["filch", "Das SIEHT man."]] if c == 1 else [["filch", "Du die Rakete. Ich das Feuer. Eins."], ["kind", "Zwei!"], ["norris", "Mrau."]])
		ra.reparent(g.level_root)
		dinge.append(ra)
		ra.global_position = Vector3(-0.4, 1.3, 14.2)
		ra.rotation = Vector3.ZERO
		var fu := Chapter8._funken(Color(1.0, 0.75, 0.3), 90)
		ra.add_child(fu)
		g.audio.play("whoosh", 2.0, 1.5)
		var tw := ra.create_tween()
		tw.tween_property(ra, "global_position", Vector3(-1.0, 19.0, 21.0), 1.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		await g.cine_move(Vector3(0.6, 1.5, 9.4), Vector3(-0.4, 1.4, 14.4), Vector3(0.4, 1.1, 5.0), Vector3(-1.0, 15.0, 21.0), 1.7, 44.0, 60.0)
		ra.visible = false
		for i in 5:
			_knall(Vector3(-1.0, 19.0, 24.0) + Vector3(cos(i * TAU / 5.0), sin(i * TAU / 5.0), 0) * (0.0 if i == 0 else 3.4), Chapter8.FARBEN[i], false)
		await g.cine_wait(2.2)
		g.cine_shot(Vector3(0.6, 1.5, 11.4), Vector3(0.2, 1.3, 14.6), 38.0)
		await ui.say([["filch", "…"], ["filch", "Das war GEFÄHRLICH. Und LAUT. Und es macht DRECK."], ["kind", "Noch eine?"], ["filch", "… Eine."]])
		pk["Rakete"] = 6
	# Ausklang
	g.cine_shot(Vector3(2.0, 1.65, 13.0), Vector3(2.8, 1.45, 16.4), 40.0)
	g.place_actor(g.filch, Vector3(2.2, 0.05, 16.4), 1.2)
	mg.face_point(g.filch.global_position)
	await ui.say([["mcgonagall", "Ein frohes neues Jahrtausend, Argus."], ["filch", "Das wird auch nicht sauberer als das alte."], ["filch", "Frau Direktor? Nächstes Jahr … dieselbe Prozedur?"], ["mcgonagall", "Dieselbe Prozedur wie jedes Jahr, Argus."]])
	an.an = false
	g.cine_end()
	g.control_lock = true

func _feuerwerk(an: Dictionary) -> void:
	while an.an:
		_knall(Vector3(randf_range(-16, 18), randf_range(15, 24), randf_range(24, 38)), Chapter8.FARBEN.pick_random())
		await g.get_tree().create_timer(randf_range(0.35, 0.9)).timeout
		if g.chapter_ref != self:
			return

# ---------------------------------------------------------------- Abrechnung
func punkte() -> int:
	var s := 0
	for k in pk:
		s += int(pk[k])
	return clampi(s, 0, 100)

func _ende() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	ui.set_objective("")
	var p := punkte()
	g.erfolge.gib("silvester", true)
	var pd: Dictionary = g._progress()
	var best := maxi(p, int(pd.get("silvester", 0)))
	pd["silvester"] = best
	g._store_progress(pd)
	Tagesheft.melden(g, "silvester", p)
	if g.dev_mode != "":
		print("DEV: Silvester %d Punkte %s, gestolpert %d, gesprungen %d, %d s" % [p, pk, stolper, spruenge, int(uhr)])
	var info := ""
	for k in pk:
		info += "%s: [b]%d[/b]   " % [k, pk[k]]
	info += "\n\nZeugnis der Schulleitung: [i]„%s“[/i]\nBestes Silvester bisher: %d von 100" % [["Das Jahr hat angefangen. Das ist die Hauptsache.", "Es wurde Mitternacht. Ungefähr.", "Ordentlich serviert, ordentlich geschwankt.", "Ein Butler, ein Uhrmacher, ein Feuerwerker. Und eine Zwei."][clampi(p / 26, 0, 3)], best]
	var c: int = await g.choose("Silvester 1999: %d von 100" % p, ["Dieselbe Prozedur noch mal", "Hauptmenü"], info, false)
	g.control_lock = true
	if c == 1:
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
	await ui.fade(1.0, 0.3)
	_raeumen()
	g.cat.frozen = false
	g.cat_pinned = false
	g.no_switch = false
