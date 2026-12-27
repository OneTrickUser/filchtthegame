# „Die Fahrkarten, bitte!“ (Bonusgeschichte, 1. September 1992): Der Schaffner hat eine Kröte verschluckt, Filch springt ein. Fahrkarten prüfen,
# ein fliegendes Auto sehen, drei Schwarzfahrer finden, Peeves übers Wagendach jagen – und dann will jemand SEINE Karte sehen.
# Schreibt NIE den Spielstand der Geschichte.
class_name Schaffner
extends Chapter2

const E := preload("res://scripts/expresszug.gd")
const REGELN := ["[b]Gleis:[/b] 9 ¾. Sonst keins.", "[b]Datum:[/b] 1. September 1992.", "[b]Strecke:[/b] London – Hogsmeade.", "[b]Siegel:[/b] eine Eule. Wach.", "[b]Preis:[/b] 9 Sickel 3 Knuts. Geister halb: 4 Sickel 16 Knuts.", "[b]Fahrgast:[/b] der, der da sitzt. Ausgefüllt vom Bahnhof, nicht vom Fahrgast."]
const GUT := { "gleis": "9 ¾", "datum": "1. September 1992", "strecke": "London King’s Cross – Hogsmeade", "preis": "9 Sickel 3 Knuts", "siegel": "eule" }
# wagen, abteil, seite, platz, modell, wer (Sprecher), Name; karte: Abweichungen von GUT; falsch: Feld oder ""; hallo/gut/ertappt: Texte; nein: Filch irrt sich
const GAESTE := [
	{ "w": 1, "a": 0, "s": -1, "p": 1, "m": "g_neville", "wer": "neville", "n": "Neville Longbottom", "falsch": "", "karte": { "vermerk": "1 Kröte (Trevor), fährt kostenlos", "rand": "biss" },
		"hallo": [["neville", "M-meine Karte ist ein bisschen angeknabbert. Das war Trevor. Haben Sie Trevor gesehen?"], ["filch", "Ist das ein blinder Passagier?"], ["neville", "Eine Kröte!"], ["filch", "Also ja."]],
		"gut": [["neville", "Danke! Und wenn Sie Trevor sehen …"], ["filch", "Dann knipse ich ihn."]] },
	{ "w": 1, "a": 1, "s": 1, "p": 1, "m": "kid1", "wer": "colin", "n": "Colin Creevey", "falsch": "", "karte": { "vermerk": "Fährt zum ERSTEN MAL!!!" },
		"hallo": [["colin", "Sind Sie der ECHTE Schaffner? Darf ich ein Foto machen? Eins mit Zange? Eins OHNE Zange?"], ["filch", "Karte."], ["colin", "Mein Papa ist Milchmann! Hat Ihr Papa auch einen Zug?"], ["filch", "KARTE!"]],
		"gut": [["colin", "GEKNIPST! Vom ECHTEN Schaffner! Das kleb ich mir über’s Bett!"], ["filch", "… Einer wenigstens."]] },
	{ "w": 1, "a": 2, "s": -1, "p": 0, "m": "g_draco", "wer": "draco", "n": "Draco Malfoy", "falsch": "preis", "karte": { "preis": "Mein Vater.", "vermerk": "Fensterplatz. Immer." },
		"hallo": [["draco", "Wissen Sie, wer mein Vater ist?"], ["filch", "Steht nicht drauf. Hier steht nur, wer DU bist."], ["draco", "Doch. Steht drauf. Gucken Sie mal unter „Preis“."]],
		"ertappt": [["filch", "„Preis: Mein Vater.“ Das ist keine WÄHRUNG!"], ["draco", "In unseren Kreisen schon."], ["filch", "Neun Sickel, drei Knuts. Oder dein Vater kommt her und schiebt den Zug."], ["draco", "… Hier. Wehe, das hört jemand."]] },
	{ "w": 1, "a": 2, "s": 1, "p": 1, "m": "g_goyle", "wer": "goyle", "n": "Gregory Goyle", "falsch": "siegel", "karte": { "siegel": "huhn", "vermerk": "ist echt" },
		"hallo": [["goyle", "Hab Karte."], ["filch", "Selbst gekauft?"], ["goyle", "Selbst GEMALT."], ["draco", "GOYLE!"], ["goyle", "Gekauft. Gekauft gemalt."]],
		"ertappt": [["filch", "Das ist ein HUHN."], ["goyle", "Eule ist schwer."], ["filch", "… Das Huhn ist gut. Hat was. Vier Sickel Strafe."], ["goyle", "Echt? Ist gut?"], ["filch", "Klappe, Künstler."]] },
	{ "w": 2, "a": 0, "s": -1, "p": 1, "m": "percy", "wer": "percy", "n": "Percy Weasley", "falsch": "", "karte": { "rand": "folie", "vermerk": "Vertrauensschüler. Bitte nicht knicken." },
		"hallo": [["percy", "Endlich! Ich habe meine Karte laminiert. Und Ihre Dienstvorschrift gleich mit."], ["filch", "Du hast MEINE …"], ["percy", "Paragraph vier: Gelocht wird oben RECHTS."]],
		"gut": [["percy", "Unten rechts. Das ist … das ist UNTEN rechts."], ["filch", "Atme, Junge."]] },
	{ "w": 2, "a": 1, "s": 1, "p": 0, "m": "g_luna", "wer": "luna", "n": "Luna Lovegood", "falsch": "", "karte": { "vermerk": "Der Schlickschlupf fährt auf meinem Schoß mit.", "rand": "herz" },
		"hallo": [["luna", "Oh, hallo. Sie haben ganz viele Schlickschlupfe um die Mütze."], ["filch", "Das sind Fliegen."], ["luna", "Das sagen die immer."]],
		"gut": [["luna", "Mein Schlickschlupf sagt danke. Er mochte das Geräusch."], ["filch", "… Gern."]] },
	{ "w": 2, "a": 1, "s": -1, "p": 1, "m": "g_ginny", "wer": "ginny", "n": "Ginny Weasley", "falsch": "datum", "karte": { "datum": "31. September 1992", "vermerk": "Fred hat sie mir besorgt" },
		"hallo": [["ginny", "Die Karte ist von Fred. Er hat gesagt, die ist BESONDERS gut."], ["filch", "Von Fred. So, so."]],
		"ertappt": [["filch", "Es gibt keinen 31. September!"], ["ginny", "FRED!!! … Tut mir leid, Sir. Ich hab hier noch die richtige von Mum."], ["filch", "Merk dir das fürs Leben, Kleine: Nimm nichts von Fred."], ["ginny", "Oder George?"], ["filch", "Das ist DERSELBE."]] },
	{ "w": 2, "a": 3, "s": 1, "p": 1, "m": "g_hermine", "wer": "hermine", "n": "Hermine Granger", "falsch": "", "karte": { "vermerk": "siehe Anlage A bis F" },
		"hallo": [["hermine", "Hier meine Karte, die Quittung, die Kopie der Quittung und ein Aufsatz über die Geschichte der Fahrkarte."], ["filch", "Und die zwei leeren Plätze?"], ["hermine", "Harry und Ron. Sie sind … sie kommen bestimmt noch."], ["filch", "In einen FAHRENDEN Zug?"]],
		"gut": [["hermine", "Glauben Sie, sie haben den Zug verpasst?"], ["filch", "Dann laufen sie eben. Hoffentlich regnet’s."]] },
	{ "w": 3, "a": 0, "s": -1, "p": 1, "m": "g_lockhart", "wer": "lockhart", "n": "Gilderoy Lockhart", "falsch": "siegel", "karte": { "siegel": "zahn", "vermerk": "Orden der Merlin dritter Klasse", "rand": "herz" },
		"hallo": [["lockhart", "Ah! Ein Verehrer! Mit eigener Zange, wie originell. Ich habe schon unterschrieben!"], ["filch", "Ich will Ihre FAHRKARTE."], ["lockhart", "Natürlich wollen Sie die. Alle wollen die!"]],
		"ertappt": [["filch", "Da ist IHR GESICHT im Siegel. Und es zwinkert!"], ["lockhart", "Fünffacher Gewinner des Charmantestes-Lächeln-Preises! Das ist mehr wert als jede Eule."], ["filch", "Neun Sickel, drei Knuts."], ["lockhart", "Nehmen Sie auch signierte Bücher?"], ["filch", "Nur, wenn der Ofen ausgeht."]] },
	{ "w": 3, "a": 1, "s": 1, "p": 1, "m": "geist_nick", "wer": "nick", "n": "Sir Nicholas de Mimsy-Porpington", "falsch": "", "karte": { "preis": "4 Sickel 16 Knuts", "vermerk": "Halbe Karte. Gründe: siehe Hals." },
		"hallo": [["nick", "Guten Tag. Einmal Hogsmeade. Halber Preis, ich bin tot."], ["filch", "Und warum fliegen Sie nicht?"], ["nick", "In meinem Alter? Mit DEM Hals?"]],
		"gut": [["nick", "Ergebensten Dank. Die meisten knipsen durch mich hindurch."]] },
	{ "w": 3, "a": 2, "s": -1, "p": 1, "m": "g_cedric", "wer": "cedric", "n": "Cedric Diggory", "falsch": "strecke", "karte": { "strecke": "London King’s Cross – Brighton", "vermerk": "Mit Seeblick" },
		"hallo": [["cedric", "Guten Tag, Sir. Bitte sehr. Schöne Mütze, Sir."], ["filch", "Du bist verdächtig HÖFLICH."]],
		"ertappt": [["filch", "Brighton. BRIGHTON! Du sitzt im falschen Zug!"], ["cedric", "Oh! Dad hat mir die Karte vom Sommer eingepackt. Das tut mir furchtbar leid, Sir. Hier ist die richtige."], ["filch", "… Hör auf, dich zu entschuldigen. Das macht mich fertig."]] },
]
const NEIN := [["Was soll denn DA falsch sein?", "Alles. Nichts. Weiß ich noch nicht."], ["Das stimmt doch!", "Ich hab nur geguckt, ob DU aufpasst."], ["Äh, das ist richtig so.", "Das entscheidet die MÜTZE!"]]
const DURCHSAGEN := ["Sehr geehrte Fahrgäste, unsere Fahrt verzögert sich um wenige Minuten. Grund: ein Drache im Gleis.", "Der Wagen mit den Sitzplätzen verkehrt heute ohne Sitzplätze. Wir bitten um Verständnis.",
	"Die Wagenreihung ist heute umgekehrt. Bitte steigen Sie aus und andersherum wieder ein.", "Wegen einer Störung im Betriebsablauf ist der Betriebsablauf heute ungestört. Wir suchen den Fehler.",
	"Der Anschluss nach Durmstrang konnte leider nicht warten. Er hat auch nicht gefragt.", "Ihr nächster Halt ist auch Ihr letzter. Das ist nicht so gemeint."]
const KOFFER := ["Dreizehn linke Socken. Dobby wäre begeistert.", "Ein Käsebrot. Vom letzten September. Es hat „Mama“ gesagt.", "Lauter Bücher. „Zauberisches Ich“. Siebenmal.", "Ein Kissen. Mit Filchs Gesicht. Und Nadeln drin.", "Unterhosen mit Schnatzen. Einer davon fliegt.", "Ein Handtuch aus dem Tropfenden Kessel. DIEBSTAHL! … Schönes Handtuch.", "Steine. Nur Steine. Goyles Koffer.", "Ein Brief: „Liebe Mum, der Hausmeister sieht aus wie Onkel Bert.“"]

var z: Expresszug
var its: Array = []
var koffer: Array = []           # { n, p, echt, auf, i, wagen }
var leute: Array = []            # { g (Eintrag aus GAESTE), n: Npc, fertig }
var figuren := {}
var pk := {}
var fehler := 0
var schnell := false
var nur := ""
var uhr := 0.0
var _meld := ""
var _mk := {}
var muetze: Node3D
var zange: Node3D
var ton: AudioStreamPlayer
var trevor := 0                  # 0 weg, 1 gefunden, 2 zurückgegeben
var ansage := 40.0
var ansage_i := 0
var treffer := 0
var art := {}                    # wovon
var phase := ""
var kr: Node3D
var takt_node: Node              # Prozess pro Bild (Landschaft)

func run(_start := 0) -> void:
	z = g.zug
	g.ui.set_bonus("urlaub")
	ton = AudioStreamPlayer.new()
	ton.stream = load("res://audio/gleis.wav")
	ton.bus = "Effekte"
	ton.volume_db = -13.0
	ton.finished.connect(ton.play)
	g.lnode(ton)
	ton.play()
	_kleidung()
	g.get_tree().process_frame.connect(_bild_takt)
	g.level_root.tree_exiting.connect(func():
		if g.get_tree().process_frame.is_connected(_bild_takt):
			g.get_tree().process_frame.disconnect(_bild_takt))
	var bilder: Array = [["imbiss", "res://models/x_imbiss.glb", 0.08, 0.24]]
	for e in GAESTE:                          # wer eine Fahrkarte zeigt, bekommt auch ein Bild im Gespräch
		if not g.ui.portraits.has(e.wer):
			bilder.append([e.wer, "res://models/%s.glb" % e.m, 0.09, 0.23])
	await g.make_portraits(bilder)
	while true:
		await _fahrt()

func _fahrt() -> void:
	pk = {}; fehler = 0; trevor = 0; treffer = 0; art = {}; uhr = 0.0; ansage = 40.0; ansage_i = 0
	g.control_lock = true
	_gepaeck()
	if nur == "" or nur == "a":
		await _kontrolle()
	if nur == "" or nur == "b":
		await _schwarzfahrer()
	if nur == "" or nur == "c":
		await _dach()
	await _ende()

# ---------------------------------------------------------------- Helfer
func _bild_takt() -> void:
	if not is_instance_valid(z) or not is_instance_valid(z.land) or g.get_tree().paused:
		return
	z.schieben(minf(g.get_process_delta_time(), 0.05))

func _bild() -> float:
	await g.get_tree().process_frame
	if g.state == "play" and not g.control_lock and not g.ui.dialog_active:
		var dt := minf(g.get_process_delta_time(), 0.05)
		uhr += dt
		return dt
	return 0.0

func _it(o: Dictionary) -> Dictionary:
	var i: Dictionary = g.add_interact(o)
	its.append(i)
	return i

func _weg_it(i) -> void:
	if i != null:
		g.remove_interact(i)
		its.erase(i)

func _marke(key: String, p, h := 2.3) -> void:
	_marke_weg(key)
	_mk[key] = g.add_marker(p, h)

func _marke_weg(key: String) -> void:
	if _mk.has(key):
		g.remove_marker(_mk[key])
		_mk.erase(key)

func _tafel(t: String) -> void:
	if t != _meld:
		_meld = t
		g.ui.set_objective(t)

func _sag(zeilen: Array) -> void:
	await g.ui.say(zeilen if not schnell else [zeilen[0]])

func _figur(key: String, datei: String, p: Vector3, yaw: float, kind := "adult") -> Npc:
	var n: Npc = npc(datei, p, yaw, kind)
	n.base_yaw = yaw
	n.set_solid(false)
	n.geist = true
	figuren[key] = n
	return n

func _raeumen() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	for k in _mk.keys():
		_marke_weg(k)
	for k in figuren:
		if is_instance_valid(figuren[k]):
			figuren[k].queue_free()
	figuren.clear()
	leute.clear()
	if is_instance_valid(kr):
		kr.queue_free()
	kr = null
	_meld = ""
	g.ui.set_objective("")
	g.ui.set_bonus("urlaub")

func _kleidung() -> void:          # Schaffnermütze auf den Kopf, Zange an die Hand
	var sk := g.filch.model.find_child("Skeleton3D", true, false) as Skeleton3D
	if sk == null or HdProps.mesh("Schaffnermuetze") == null:
		return
	var ba := BoneAttachment3D.new()
	ba.name = "Schaffner"
	sk.add_child(ba)
	ba.bone_name = "head"
	muetze = HdProps.make("Schaffnermuetze", Vector3.ZERO)
	(muetze as MeshInstance3D).layers = 3
	ba.add_child(muetze)
	var ruhe := sk.get_bone_global_rest(sk.find_bone("head"))
	var auge := sk.get_bone_global_rest(sk.find_bone("eye.L")).origin
	muetze.transform = ruhe.affine_inverse() * Transform3D(Basis(Vector3.RIGHT, -0.12).scaled(Vector3(1.02, 1.0, 1.12)), Vector3(0.0, auge.y + 0.062, auge.z - 0.092))
	zange = HdProps.make("Knipszange", Vector3.ZERO, 0.0)
	zange.visible = false
	g.filch.lantern.hand.add_child(zange)
	zange.position = Vector3(0, 0.03, 0.03)

func _stimme(x: Array) -> void:
	g.audio.speak(x[0], x[1])

func _pfiff(p := 1.0) -> void:
	g.audio.play("pfiff", -8.0, p)

func _durchsage(t: String) -> void:
	g.audio.play("clank", -14.0, 1.7)
	g.ui.toast("[i]Durchsage:[/i] „%s“" % t, 5.5)

# ---------------------------------------------------------------- 1: Fahrkarten
func _kontrolle() -> void:
	var ui: GameUI = g.ui
	phase = "a"
	await ui.fade(1.0, 0.3)
	ui.show_hud(false)
	z.zeige_dach(false)
	z.fahrt = 22.0
	g._set_sky("express")
	g.dark_level = false
	g.filch.set_lantern_mode(2)
	g.cat_pinned = false
	g.no_switch = false
	g.place_actor(g.filch, Vector3(-0.2, 0.05, 1.55), PI)
	g.place_actor(g.cat, Vector3(-1.5, 0.05, 1.3), PI)
	g.set_camera_behind(g.filch)
	for e in GAESTE:
		var pl := Expresszug.platz(e.w, e.a, e.s, e.p)
		var n := _figur(e.wer, e.m, pl[0], pl[1], "student" if String(e.m).begins_with("kid") or String(e.m).begins_with("s") else "adult")
		n.rig.sit = 1.0
		n.turn_body = false
		n.look_target = g.filch
		n.look_range = 3.2
		n.set_map("", false)
		leute.append({ "g": e, "n": n, "fertig": false })
	await ui.show_card("Bonusgeschichte", "Die Fahrkarten, bitte!", "1. September 1992. Der Schaffner des Hogwarts-Express hat eine Kröte verschluckt. Die Kröte hustet noch.", 4.2 if not schnell else 0.1)
	if is_instance_valid(muetze):
		muetze.visible = true
	ui.fade(0.0, 0.8)
	g.cine_begin()
	g.cine_shot(Vector3(-1.9, 1.75, -1.3), Vector3(0.0, 1.35, 1.7), 52.0)
	_pfiff()
	await _sag([["erzaehler", "Dienstwagen, irgendwo hinter London. Auf dem Tisch liegt ein Brief."], ["dumbledore", "Lieber Argus, da Sie ohnehin mitfahren: Würden Sie heute die Fahrkarten kontrollieren? Die Mütze liegt bereit."],
		["filch", "Eine Mütze."], ["filch", "Eine DIENSTmütze. Mit GOLDRAND."]])
	g.cine_shot(Vector3(-0.35, 1.62, 0.55), Vector3(-0.2, 1.62, 1.55), 34.0)
	await _sag([["filch", "Mrs. Norris. Sieh mich an. Ich bin jetzt ein BETRIEB."], ["erzaehler", "Dazu eine Zange. Und eine Vorschrift mit sechs Punkten."], ["filch", "Löcher. Ich darf in Sachen LÖCHER machen."]])
	g.cine_end()
	ui.show_hud(true)
	g.control_lock = false
	_stimme(["filch", "Die Fahrkarten, bitte!"])
	ui.toast("Geh nach vorn in den ersten Wagen. An jedem besetzten Abteil: „Die Fahrkarten, bitte!“", 5.0)
	kr = HdProps.make("Kroete", Vector3(-2.35, 0.0, E.wagen_z(3) + 6.9), 0.7, { "scale": 1.6 })
	g.lnode(kr)
	_it({ "pos": kr.position, "r": 1.3, "who": "any", "label": "Kröte aufheben", "extra": true, "immer": true, "cond": func(): return trevor == 0 and is_instance_valid(kr), "on_done": func(): await _kroete() })
	_it({ "pos": E.abteil(1, 0) + Vector3(-1.4, 0, 0), "r": 1.6, "who": "filch", "label": "Neville die Kröte geben", "immer": true, "cond": func(): return trevor == 1, "on_done": func(): await _kroete_heim() })
	for w in [1, 2, 3]:
		await _wagen(w)
		if w == 2:
			await _auto()
	pk["Fahrkarten"] = maxi(0, 44 - fehler * 3)
	_tafel("")

func _wagen(w: int) -> void:
	var da_: Array = leute.filter(func(l): return l.g.w == w)
	var abteile := {}
	for l in da_:
		abteile[l.g.a] = true
	for a in abteile:
		var m := E.abteil(w, a)
		_marke("%d_%d" % [w, a], Vector3(E.WAND_X - 0.45, 0, m.z), 2.2)
		_it({ "pos": Vector3(E.WAND_X - 0.35, 0, m.z), "r": 1.5, "who": "filch", "label": "„Die Fahrkarten, bitte!“", "immer": true, "rang": 1.5,
			"cond": func(): return phase == "a" and da_.any(func(l): return l.g.a == a and not l.fertig), "on_done": func(): await _abteil(w, a) })
	while da_.any(func(l): return not l.fertig) or g.control_lock:      # letzte Rede erst ausreden lassen
		var dt: float = await _bild()
		var offen := da_.filter(func(l): return not l.fertig).size()
		_tafel("[b]Wagen %d:[/b] Fahrkarten kontrollieren (noch %d)" % [w, offen])
		ansage -= dt
		if ansage <= 0.0 and ansage_i < DURCHSAGEN.size():
			ansage = 55.0
			_durchsage(DURCHSAGEN[ansage_i])
			ansage_i += 1
	if w < 3:
		g.ui.toast("Wagen %d fertig. Weiter nach vorn!" % w, 2.6)

func _abteil(w: int, a: int) -> void:
	g.control_lock = true
	_stimme(["filch", "Die Fahrkarten, bitte!"])
	var m := E.abteil(w, a)
	g.place_actor(g.filch, Vector3(E.WAND_X + 0.05, 0.05, m.z), PI / 2)
	g.cine_begin()
	g.ui.letterbox(false, 0.1)
	if is_instance_valid(zange):
		zange.visible = true
	for l in leute:
		if l.g.w == w and l.g.a == a and not l.fertig:
			await _gast(l)
	if is_instance_valid(zange):
		zange.visible = false
	g.cine_end()
	g.ui.show_hud(true)
	_marke_weg("%d_%d" % [w, a])
	g.control_lock = false
	g.set_camera_behind(g.filch)

func _blick(l: Dictionary, karte := false) -> void:      # Kamera auf den Fahrgast; mit Karte rückt er nach links
	var p: Vector3 = l.n.global_position
	var kopf := p + Vector3(0, 0.98 if l.n.head_h > 1.45 else 0.82, 0)
	var m := E.abteil(l.g.w, l.g.a)
	var von := Vector3(E.WAND_X + 0.35, 1.45, m.z - l.g.s * 0.55)
	if karte:
		var r := (kopf - von).cross(Vector3.UP).normalized()
		g.cine_shot(von, kopf + r * 0.55, 44.0)
	else:
		g.cine_shot(von, kopf, 36.0)

func _rede(l: Dictionary, zeilen: Array) -> void:
	for x in (zeilen if not schnell else zeilen.slice(0, 1)):
		if x[0] == "filch":
			var m := E.abteil(l.g.w, l.g.a)
			g.cine_shot(Vector3(1.35, 1.55, m.z + l.g.s * 0.25), Vector3(E.WAND_X, 1.55, m.z), 36.0)
		else:
			_blick(l)
		await g.ui.say([x])

func _gast(l: Dictionary) -> void:
	var e: Dictionary = l.g
	await _rede(l, e.hallo)
	var irr := 0
	while true:
		_blick(l, true)
		var feld: String = await _karte_zeigen(e)
		if feld == "knips" and e.falsch != "":
			fehler += 1
			g.audio.play("fail", -5.0)
			await _rede(l, [["filch", "Knips! … Moment. Mrs. Norris guckt so komisch auf die Karte."], ["filch", "Da stimmt was NICHT. Noch mal her damit!"]])
		elif feld == e.falsch or (feld == "knips" and e.falsch == ""):
			break
		else:
			fehler += 1
			irr += 1
			g.audio.play("fail", -5.0)
			var q: Array = NEIN[(fehler + irr) % NEIN.size()]
			await _rede(l, [[e.wer, q[0]], ["filch", q[1]]])
	l.fertig = true
	g.audio.play("success", -6.0)
	await _rede(l, e.ertappt if e.falsch != "" else e.gut)

# Karte groß im Bild. Ergebnis: angeklicktes Feld oder „knips“
func _karte_zeigen(e: Dictionary) -> String:
	var ui: GameUI = g.ui
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var ganz := Control.new()
	ganz.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.full.add_child(ganz)
	ui.choice_panel = ganz
	ganz.set_meta("pflicht", true)
	var d: Dictionary = GUT.duplicate()
	d["name"] = e.n
	for k in e.karte:
		d[k] = e.karte[k]
	var ka := Fahrkarte.new()
	ka.setup(ui, d)
	ganz.add_child(ka)
	ka.position = Vector2(800, 150)
	ka.pivot_offset = Vector2(380, 220)
	ka.rotation = -0.012
	var re := PanelContainer.new()
	re.add_theme_stylebox_override("panel", ui.parchment(0.95))
	ganz.add_child(re)
	re.position = Vector2(40, 560)
	re.custom_minimum_size = Vector2(700, 0)
	var rt: RichTextLabel = ui.rich(21, Color(0.18, 0.12, 0.08))
	rt.fit_content = true
	rt.custom_minimum_size = Vector2(660, 0)
	rt.text = "[b]VORSCHRIFT[/b] (von Percy laminiert)\n" + "\n".join(REGELN)
	re.add_child(rt)
	var st := { "tat": "" }
	ka.gewaehlt.connect(func(f): st.tat = f)
	var kn: Button = ui.button("Alles in Ordnung: KNIPSEN", "")
	kn.custom_minimum_size = Vector2(420, 66)
	kn.add_theme_font_size_override("font_size", 26)
	ganz.add_child(kn)
	kn.position = Vector2(970, 640)
	kn.pressed.connect(func(): st.tat = "knips")
	kn.call_deferred("grab_focus")
	var hi: Label = ui.lbl(22, Color(0.95, 0.88, 0.7), ui.font_i)
	hi.text = "Etwas falsch? Dann das falsche Feld auf der Karte anklicken."
	ganz.add_child(hi)
	hi.position = Vector2(850, 604)
	ganz.set_meta("karte", [e, st])
	g.audio.play("paper", -6.0)
	while st.tat == "":
		await g.get_tree().process_frame
	if st.tat == "knips":
		g.audio.play("clank", -8.0, 1.9)
		g.audio.play("click", 0.0, 0.8)
		var t := 0.0
		while t < 0.45:
			t += g.get_process_delta_time()
			ka.loch = t * 5.0
			ka.queue_redraw()
			await g.get_tree().process_frame
	ganz.queue_free()
	ui.choice_panel = null
	return st.tat

func _kroete() -> void:
	trevor = 1
	g.audio.play("quietsch", -8.0, 0.6)
	if is_instance_valid(kr):
		kr.queue_free()
		kr = null
	g.ui.toast("Trevor gefunden. Er hat keine Fahrkarte. Er weiß das.", 3.0)
	_marke("neville", Vector3(E.WAND_X - 0.45, 0, E.abteil(1, 0).z), 2.2)

func _kroete_heim() -> void:
	trevor = 2
	_marke_weg("neville")
	g.control_lock = true
	await _sag([["neville", "TREVOR! Oh, danke, Sir! Danke, danke!"], ["filch", "Er saß im Gang. OHNE Karte."], ["neville", "Er ist eine KRÖTE."], ["filch", "Das sagen sie alle."]])
	g.control_lock = false
	g.audio.play("success", -6.0)

# ---------------------------------------------------------------- Das Auto
func _auto() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.25)
	var zz := E.abteil(3, 0).z + 0.3
	g.place_actor(g.filch, Vector3(-2.15, 0.05, zz), -PI / 2)
	g.place_actor(g.cat, Vector3(-1.9, 0.05, zz + 0.9), -PI / 2)
	var auto := Node3D.new()
	g.lnode(auto)
	auto.add_child(HdProps.make("Auto", Vector3.ZERO))
	auto.rotation.y = PI
	var ha := _figur("harry", "g_harry", Vector3.ZERO, PI)
	var ro := _figur("ron", "g_ron", Vector3.ZERO, PI)
	var sitze := [[ha, Vector3(0.36, -0.22, -0.10)], [ro, Vector3(-0.36, -0.22, -0.10)]]
	for s in sitze:
		s[0].rig.sit = 1.0
		s[0].manual = true
		s[0].ground = Callable()
	g.cine_begin()
	var fl := { "x": -46.0, "y": 3.5, "z": zz + 26.0, "los": true }
	var flug := func():
		while fl.los and is_instance_valid(auto):
			var t: float = g.t
			auto.global_position = Vector3(fl.x, fl.y + 0.35 * sin(t * 1.7), fl.z + 0.8 * sin(t * 0.6))
			auto.rotation = Vector3(0.05 * sin(t * 1.3), PI + 0.05 * sin(t * 0.8), 0.10 * sin(t * 1.1))
			for s in sitze:
				if is_instance_valid(s[0]):
					s[0].global_position = auto.global_transform * (s[1] as Vector3)
					s[0].yaw = auto.rotation.y
			await g.get_tree().process_frame
	flug.call()
	g.cine_shot(Vector3(-0.95, 1.55, zz + 0.35), Vector3(-3.0, 1.55, zz - 0.35), 58.0)
	ui.fade(0.0, 0.3)
	var tw: Tween = g.create_tween()
	tw.tween_method(func(k: float): fl.x = lerpf(-46.0, -9.5, k); fl.y = lerpf(3.5, 1.0, k); fl.z = lerpf(zz + 26.0, zz - 2.2, k), 0.0, 1.0, 5.0 if not schnell else 0.1).set_trans(Tween.TRANS_SINE)
	g.audio.play("hupe", -10.0, 1.2)
	await _sag([["filch", "Wiesen. Kühe. Wald. Ein Auto. Noch mehr Wald."], ["filch", "…"], ["filch", "EIN AUTO?!"]])
	if tw.is_valid() and tw.is_running():
		await tw.finished
	g.cine_shot(Vector3(-6.3, 2.1, zz - 4.2), Vector3(-9.4, 1.75, zz - 2.1), 48.0)
	await _sag([["ron", "Harry! Der Schaffner guckt!"], ["harry", "Wink einfach. Wink ganz normal."]])
	g.cine_shot(Vector3(-0.95, 1.55, zz + 0.35), Vector3(-3.0, 1.55, zz - 0.45), 52.0)
	await _sag([["filch", "DIE FAHRKARTEN, BITTE!"], ["ron", "WIR FAHREN GAR NICHT! WIR FLIEGEN!"], ["filch", "DANN DIE FLUGKARTEN!!!"]])
	var tw2: Tween = g.create_tween()
	tw2.tween_method(func(k: float): fl.x = lerpf(-9.5, -30.0, k); fl.y = lerpf(1.0, 34.0, k * k); fl.z = lerpf(zz - 2.2, zz - 60.0, k), 0.0, 1.0, 3.2 if not schnell else 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	g.audio.play("motor", -10.0, 1.4)
	await tw2.finished
	fl.los = false
	auto.queue_free()
	for s in sitze:
		s[0].queue_free()
	figuren.erase("harry")
	figuren.erase("ron")
	g.cine_shot(Vector3(-2.2, 1.5, zz - 1.3), Vector3(-2.0, 1.5, zz + 0.2), 44.0)
	await _sag([["filch", "Potter. Weasley. Ohne Karte. Am Zug VORBEI."], ["filch", "Das glaubt mir keiner. Mrs. Norris, du hast das auch gesehen?"], ["norris", "Miau."], ["filch", "Zeugin. Gut."]])
	g.cine_end()
	ui.show_hud(true)
	g.control_lock = false
	g.set_camera_behind(g.filch)

# ---------------------------------------------------------------- 2: Drei Schwarzfahrer
func _schwarzfahrer() -> void:
	var ui: GameUI = g.ui
	phase = "b"
	if nur == "b":
		z.zeige_dach(false)
		g._set_sky("express")
		g.filch.set_lantern_mode(2)
		g.place_actor(g.filch, Vector3(E.GANG_X, 0.05, E.abteil(3, 3).z), 0.0)
		g.place_actor(g.cat, Vector3(E.GANG_X + 0.4, 0.05, E.abteil(3, 3).z + 0.8), 0.0)
		g.set_camera_behind(g.filch)
		ui.show_hud(true)
		ui.fade(0.0, 0.2)
	g.control_lock = true
	await _sag([["filch", "So. Alle geknipst. Elf Karten."], ["erzaehler", "Mrs. Norris legt den Kopf schief. Sie zählt anders. Nach Herzschlägen."], ["filch", "VIERZEHN? Drei zu viel?!"], ["filch", "SCHWARZFAHRER! In MEINEM Zug!"]])
	_stimme(["filch", "SCHWARZFAHRER!"])
	g.control_lock = false
	var gef := { "koffer": false, "klo": false, "drilling": false }
	_koffer(gef)
	_klo(gef)
	_drillinge(gef)
	while not (gef.koffer and gef.klo and gef.drilling) or g.control_lock:
		await _bild()
		var t := "[b]Finde drei Schwarzfahrer[/b]"
		t += "\n%s Etwas NIEST im Gepäcknetz (Wagen 1)" % ("✓" if gef.koffer else "–")
		t += "\n%s Das WC in Wagen 2 ist besetzt. Seit London." % ("✓" if gef.klo else "–")
		t += "\n%s Zwillinge in Wagen 3. Es sind drei." % ("✓" if gef.drilling else "–")
		_tafel(t)
	pk["Schwarzfahrer"] = maxi(0, 30 - int(gef.get("fehl", 0)) * 2)

func _gepaeck() -> void:           # Koffer in den Netzen aller Wagen
	for k in koffer:
		if is_instance_valid(k.n):
			k.n.queue_free()
	koffer.clear()
	for i in z.netze.size():
		if i % 5 in [1, 4]:
			continue
		var e: Dictionary = z.netze[i]
		var k: Node3D = HdProps.make(["Koffer", "Koffer_B"][i % 2], e.p, e.yaw, { "size": Vector3(0.62, 0.24, 0.38) })
		g.lnode(k)
		koffer.append({ "n": k, "p": e.p, "echt": false, "auf": false, "i": i, "wagen": e.wagen })

func _koffer(gef: Dictionary) -> void:
	var ko: Array = koffer.filter(func(k): return k.wagen == 1)
	ko[randi() % ko.size()].echt = true
	gef["ko"] = ko
	var oeffnen := func(k: Dictionary) -> void:
		k.auf = true
		if not k.echt:
			g.audio.play("clank", -10.0)          # kostet nichts: in den Koffern steckt ja was zum Lachen
			g.ui.toast(KOFFER[k.i % KOFFER.size()], 3.2)
			return
		gef.koffer = true
		_marke_weg("koffer")
		await _koffer_fund(k)
	for k in ko:
		_it({ "pos": Vector3(k.p.x, 0, k.p.z), "r": 1.15, "who": "filch", "label": "Koffer öffnen", "rang": 0.8, "immer": true, "cond": func(): return phase == "b" and not k.auf and not gef.koffer, "on_done": func(): await oeffnen.call(k) })
	# Niesen: Koffer hüpft, Blase darüber
	var niesen := func() -> void:
		var bis: float = g.t + 3.0
		while not gef.koffer and phase == "b" and is_instance_valid(z.root):
			await g.get_tree().process_frame
			if g.t < bis or g.control_lock:
				continue
			bis = g.t + 5.5
			for k in ko:
				if k.echt and g.filch.global_position.distance_to(k.p) < 16.0:
					g.audio.play("zischen", -8.0 - g.filch.global_position.distance_to(k.p), 1.7)
					g.bubble(k.n, "H-HATSCHI!", 1.6, 0.5)
					var tw: Tween = g.create_tween()
					tw.tween_property(k.n, "position:y", k.p.y + 0.09, 0.08)
					tw.tween_property(k.n, "position:y", k.p.y, 0.16).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	niesen.call()

func _koffer_fund(k: Dictionary) -> void:
	g.control_lock = true
	g.cine_begin()
	var hin := Vector3(E.WAND_X + 0.35, 0, k.p.z - signf(sin(k.n.rotation.y + PI / 2.0)) * 0.0)
	var n := _figur("koffer", "kid3", Vector3(hin.x + 0.75, 0, E.abteil(1, 0).z + round((k.p.z - E.abteil(1, 0).z) / -E.TEIL) * -E.TEIL), -PI / 2, "student")
	g.place_actor(g.filch, n.global_position + Vector3(-1.35, 0.05, 0), PI / 2)
	k.n.visible = false
	n.look_target = g.filch
	g.cine_shot(n.global_position + Vector3(-1.5, 1.6, 0.55), n.global_position + Vector3(0, 1.0, 0), 44.0)
	g.audio.play("clank", -6.0)
	await _sag([["kind", "HATSCHI! … Ist da Staub drin!"], ["filch", "Aus einem KOFFER. Da oben. Wie alt bist du?!"], ["kind", "Neun. Mein Bruder darf nach Hogwarts und ich nicht! Das ist GEMEIN!"],
		["filch", "Name?"], ["kind", "Dennis. Dennis Creevey. Mein Papa ist Milchmann."], ["filch", "Ihr seid ZWEI?!"], ["erzaehler", "Der Zug hält kurz. Dennis bekommt ein Käsebrot, eine Eule und eine Fahrkarte nach Hause. Bezahlt hat sie niemand. Filch schweigt dazu."],
		["kind", "Danke, Herr Schaffner! In zwei Jahren komm ich WIEDER!"], ["filch", "Das war eine DROHUNG."]])
	await g.ui.fade(1.0, 0.25)
	n.queue_free()
	figuren.erase("koffer")
	g.cine_end()
	g.ui.show_hud(true)
	g.set_camera_behind(g.filch)
	await g.ui.fade(0.0, 0.3)
	g.audio.play("success", -6.0)
	g.control_lock = false

func _klo(gef: Dictionary) -> void:
	var p: Vector3 = z.wc_tuer.position + Vector3(-0.6, 0, 0)
	_marke("klo", p, 2.2)
	_it({ "pos": p, "r": 1.4, "who": "filch", "label": "An die WC-Tür klopfen", "immer": true, "rang": 1.2, "cond": func(): return phase == "b" and not gef.klo, "on_done": func(): await _klopfen(gef) })

func _klopfen(gef: Dictionary) -> void:
	g.control_lock = true
	g.cine_begin()
	var t: Node3D = z.wc_tuer
	var p: Vector3 = t.position
	g.place_actor(g.filch, p + Vector3(-0.85, 0.05, 0.1), PI / 2)
	g.cine_shot(p + Vector3(-1.75, 1.7, 1.15), p + Vector3(-0.2, 1.25, -0.1), 56.0)
	g.audio.play("clank", -8.0, 0.8)
	await _sag([["filch", "FAHRKARTENKONTROLLE! Aufmachen!"], ["klo", "… Hier ist niemand, Sir."], ["filch", "Niemand hat eine sehr hohe Stimme."]])
	var runde := 0
	while runde < 3:
		var f: Array = [["Wer nicht da ist, braucht eine Fahrkarte. Vorschrift!", ["klo", "Dann … ist der Niemand ein GAST, Sir! Aus dem Klo, Sir!"], true, "Klopfen. LAUTER klopfen.", ["klo", "Aua! Dobby hatte das Ohr an der Tür! … Dobby meint: Niemand hatte das Ohr an der Tür."], false],
			["„Ich schiebe jetzt Seife unter der Tür durch.“", ["klo", "Nein, danke, Sir. Der Niemand ist sehr sauber."], false, "„Schade. Dann schenke ich meine alte SOCKE wohl jemand anderem.“", ["klo", "… Eine Socke, Sir? Eine ECHTE? Mit LOCH?!"], true],
			["„Zwei Löcher. Und sie riecht nach mir.“", ["klo", "OOOH! *Riegel klackt*"], true, "„Frisch gewaschen.“", ["klo", "Gewaschen, Sir? Dobby mag sie lieber mit GESCHICHTE."], false]][runde]
		var c: int = await g.choose("Besetzt!", [f[0], f[3]], "Hinter der Tür atmet jemand. Durch sehr große Ohren.", false)
		g.cine_begin()
		g.cine_shot(p + Vector3(-1.75, 1.7, 1.15), p + Vector3(-0.2, 1.25, -0.1), 56.0)
		var a: Array = f[1] if c != 1 else f[4]
		var ok: bool = f[2] if c != 1 else f[5]
		await _sag([a])
		if ok:
			runde += 1
		else:
			gef["fehl"] = int(gef.get("fehl", 0)) + 1
	var do := _figur("dobby", "g_dobby", p + Vector3(0.45, 0, 0), -PI / 2)
	do.look_target = g.filch
	g.audio.play("quietsch", -8.0, 0.8)
	var tw: Tween = g.create_tween()
	var x0 := t.position
	tw.tween_property(t, "position", x0 + Vector3(0.04, 0, -0.72), 0.7).set_trans(Tween.TRANS_SINE)
	await tw.finished
	g.cine_shot(p + Vector3(-1.45, 1.35, 0.55), p + Vector3(0.3, 0.75, 0), 46.0)
	await _sag([["dobby", "Dobby ist gar nicht hier, Sir! Dobby hat nur aufgepasst, dass Harry Potter NICHT mitfährt!"], ["filch", "Der fliegt draußen. Im Auto."], ["dobby", "… Im AUTO?! Oh, böser Dobby! BÖSER Dobby!"],
		["filch", "Nicht den Kopf ans Waschbecken! Das ist BAHNEIGENTUM!"], ["dobby", "Und die Socke, Sir?"], ["filch", "Die kriegst du, wenn du eine Fahrkarte hast."], ["dobby", "Dobby wird SPAREN, Sir!"]])
	g.audio.play("whoosh", -4.0, 1.3)
	do.visible = false
	await g.cine_wait(0.5)
	do.queue_free()
	figuren.erase("dobby")
	g.create_tween().tween_property(t, "position", x0, 0.5)
	gef.klo = true
	_marke_weg("klo")
	g.cine_end()
	g.ui.show_hud(true)
	g.audio.play("success", -6.0)
	g.control_lock = false

# Drei Weasleys: Einer reimt. Und seine Schuhe berühren den Boden nicht.
func _drillinge(gef: Dictionary) -> void:
	var a := 3
	var m := E.abteil(3, a)
	var nr := randi() % 3
	var drei: Array = []
	var namen := ["Fred", "George", "Gred"]
	for i in 3:
		var echt := i != nr
		var n := _figur("drei%d" % i, "fred" if i % 2 == 0 else "george", m + Vector3(0.05 + i * 0.72, 0.0, [0.12, -0.10, 0.12][i]), -PI / 2, "student")
		n.look_target = g.filch
		n.look_range = 4.0
		n.set_map("", false)
		if not echt:
			n.ground = func(_x, _z, _y): return 0.055 + 0.022 * sin(g.t * 2.2)
		drei.append({ "n": n, "echt": echt, "nm": namen[i] })
	gef["drei"] = drei
	gef["nr"] = nr
	var p := Vector3(E.WAND_X - 0.35, 0, m.z)
	_marke("drei", p, 2.2)
	_it({ "pos": p, "r": 1.5, "who": "filch", "label": "Die Drillinge verhören", "immer": true, "rang": 1.2, "cond": func(): return phase == "b" and not gef.drilling, "on_done": func(): await _verhoer(gef) })

func _verhoer(gef: Dictionary) -> void:
	g.control_lock = true
	g.cine_begin()
	var m := E.abteil(3, 3)
	var drei: Array = gef.drei
	g.place_actor(g.filch, Vector3(E.WAND_X - 0.15, 0.05, m.z), PI / 2)
	for d in drei:
		d.n.turn_body = true
	var alle := func(): g.cine_shot(Vector3(E.WAND_X - 0.55, 1.72, m.z + 0.35), m + Vector3(0.6, 0.72, 0.0), 58.0)
	alle.call()
	if not gef.get("hallo", false):
		gef["hallo"] = true
		await _sag([["filch", "Weasley. Und Weasley. Und …"], ["fred", "Fred!"], ["george", "George!"], ["gred", "Gred!"], ["filch", "Ihr seid ZWEI."], ["fred", "Heute nicht."], ["filch", "Einer von euch ist falsch. Und ich finde ihn. Und dann KNIPSE ich ihn."]])
	const FRAGEN := [
		["Wie heißt eure Mutter?", [["Molly. Und wenn sie das hier hört, heißt sie „Lauf“.", "Mum. Manchmal auch: „FRED, NEIN!“", "Molly. Sie kann durch Wände schreien."], "Molly heißt sie, rund und rot, kocht uns Suppe, schmiert uns Brot."]],
		["Was habt ihr letztes Jahr im Krankenflügel angestellt?", [["Wir wollten Harry eine Klobrille schicken.", "Klobrille. Madam Pomfrey hat sie konfisziert.", "Die Klobrille! Unser schönstes Geschenk."], "Betten warn’s, wir ließen fliegen, bis die Kranken unten liegen!"]],
		["Was ist sieben mal acht?", [["Hausaufgaben.", "Frag Percy.", "Sechsundfünfzig. Sag’s keinem, sonst müssen wir mehr machen."], "Sieben, acht, die Decke kracht, wer hat das wohl kaputt gemacht?"]],
		["Wo sind eure Fahrkarten?", [["Percy hat sie. In Folie.", "Wir haben eine für beide. Wir teilen alles.", "Ginny hat unsere. Hihi."], "Karten, Karten, wozu Karten? Filchi kann noch lange warten!"]],
	]
	var gefragt: Dictionary = gef.get("gefragt", {})
	gef["gefragt"] = gefragt
	while not gef.drilling:
		var op: Array = []
		for i in FRAGEN.size():
			op.append(("✓ " if gefragt.has(i) else "") + "Fragen: „%s“" % FRAGEN[i][0])
		op.append("Sich bücken: „Schuhkontrolle!“")
		op.append("[Einen festnehmen]")
		var c: int = await g.choose("Drei Weasleys", op, "Zwei sind echt. Einer nicht. Hör genau hin, WIE sie antworten.", false)
		g.cine_begin()
		if c >= 0 and c < FRAGEN.size():
			gefragt[c] = true
			for i in 3:
				var d: Dictionary = drei[i]
				var k: Vector3 = d.n.global_position + Vector3(0, 1.42, 0)
				g.cine_shot(k + Vector3(-1.15, 0.06, 0.12), k, 40.0)
				await _sag([[["fred", "george", "gred"][i], FRAGEN[c][1][0][i] if d.echt else FRAGEN[c][1][1]]])
			alle.call()
		elif c == FRAGEN.size():
			g.cine_shot(Vector3(E.WAND_X + 0.1, 0.16, m.z), m + Vector3(0.75, 0.10, 0.0), 52.0)
			await _sag([["filch", "Sechs Schuhe. Zwei davon mit … hm."], ["fred", "Nicht kitzeln!"]])
			await g.cine_wait(1.2)
			alle.call()
		else:
			var w: int = await g.choose("Wer ist falsch?", ["Der linke: „Fred“", "Der mittlere: „George“", "Der rechte: „Gred“", "Noch mal fragen"], "Einer. Nur einer. Der andere Rotschopf schreibt sonst nach Hause.", false)
			g.cine_begin()
			if w < 0 or w > 2:
				continue
			if drei[w].echt:
				gef["fehl"] = int(gef.get("fehl", 0)) + 2
				g.audio.play("fail", -4.0)
				alle.call()
				await _sag([["filch", "DU! Mitkommen!"], [["fred", "george", "gred"][w], "Aber ich bin ECHT! Zieh mal an der Nase!"], ["filch", "… Echt. Mist."], ["fred", "Das kostet dich eine Entschuldigung."], ["filch", "Die ist mir ausgegangen."]])
				continue
			gef.drilling = true
			await _enttarnt(drei[w], w)

func _enttarnt(d: Dictionary, w: int) -> void:
	var m := E.abteil(3, 3)
	var p: Vector3 = d.n.global_position
	_marke_weg("drei")
	g.cine_shot(p + Vector3(-1.5, 1.5, 0.25), p + Vector3(0, 1.35, 0), 46.0)
	await _sag([["filch", "DU reimst. Und du SCHWEBST."], [["fred", "george", "gred"][w], "Och Mensch, och Mann, er hat’s geschafft … dabei hab ich mir so Mühe gemacht!"]])
	g.audio.play("whoosh", 0.0)
	g.audio.play("cackle", -4.0)
	d.n.visible = false
	var pe := _figur("peeves", "peeves", p + Vector3(0, 0.25, 0), -PI / 2)
	pe.ground = func(_x, _z, _y): return 0.35 + 0.06 * sin(g.t * 2.6)
	pe.look_target = g.filch
	await _sag([["peeves", "PEEVES fährt SCHWARZ! Und Peeves fährt GERN!"], ["filch", "PEEVES!"], ["peeves", "Was hast du da Feines? Eine ZANGE? Her damit!"]])
	g.audio.play("clank", -4.0, 1.5)
	if is_instance_valid(zange):
		zange.visible = false
	await _sag([["filch", "MEINE ZANGE! Meine DIENSTZANGE!"], ["peeves", "Fang mich, Schaffner! Ich steig dir aufs DACH!"]])
	var tw: Tween = g.create_tween()
	pe.ground = Callable()
	tw.tween_property(pe, "position:y", 4.5, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	g.audio.play("cackle", -2.0, 1.1)
	await tw.finished
	g.cine_shot(Vector3(E.WAND_X - 0.4, 1.7, m.z + 0.3), m + Vector3(0.8, 1.1, 0.0), 56.0)
	await _sag([["fred", "Er hat uns fünf Sickel gegeben."], ["george", "Und eine Stinkbombe."], ["filch", "… Behaltet die Sickel. Wo geht’s hier aufs DACH?"]])
	g.cine_end()
	g.ui.show_hud(true)
	g.control_lock = false

# ---------------------------------------------------------------- 3: Auf dem Dach
func _dach() -> void:
	var ui: GameUI = g.ui
	phase = "c"
	g.control_lock = true
	await ui.fade(1.0, 0.35)
	_raeumen()
	phase = "c"
	z.zeige_dach(true)
	for k in koffer:
		if is_instance_valid(k.n):
			k.n.visible = false
	z.fahrt = 24.0
	g._set_sky("dusk")
	ton.volume_db = -9.0
	g.no_switch = true
	g.cat_pinned = true
	g.cat.visible = false
	var hinten := E.dach_z(0) + 6.5
	g.place_actor(g.filch, Vector3(0, E.DACH_Y + 0.06, hinten), PI)
	g.set_camera_behind(g.filch)
	var pe := _figur("peeves", "peeves", Vector3(0, E.DACH_Y + 0.6, E.dach_z(1)), 0.0)
	pe.look_target = g.filch
	pe.look_range = 60.0
	var hoehe := func(_x, _z, _y): return E.DACH_Y + 0.55 + 0.12 * sin(g.t * 2.6)
	pe.ground = hoehe
	if zange:
		zange.visible = false
	var wind := AudioStreamPlayer.new()
	wind.stream = load("res://audio/wind.wav")
	wind.bus = "Effekte"
	wind.volume_db = -8.0
	wind.finished.connect(wind.play)
	g.lnode(wind)
	wind.play()
	ui.fade(0.0, 0.5)
	g.cine_begin()
	g.cine_shot(Vector3(5.4, 6.6, hinten - 3.5), Vector3(0, 4.4, hinten - 0.5), 60.0)
	await _sag([["filch", "Ich bin auf einem Zug. AUF einem Zug! Mit MEINER Hüfte!"]])
	g.cine_shot(Vector3(0.9, 5.4, hinten + 3.6), Vector3(0, 4.6, E.dach_z(1)), 50.0)
	await _sag([["peeves", "Filchi, Filchi, Fahrkartenmann, zeig doch mal, was die Hüfte kann!"], ["filch", "Bleib STEHEN! Das ist eine Amtshandlung!"]])
	g.cine_end()
	ui.show_hud(true)
	ui.toast("Lauf nach vorn zur Lok! Vor Brücken und Tunneln [b]ducken (%s)[/b], über die Lücken [b]springen (%s)[/b]." % [g.settings.name_von("sneak"), g.settings.name_von("jump")], 6.0)
	g.control_lock = false
	g.ducken_vorrang = true
	await _jagd(pe)
	g.ducken_vorrang = false
	g.sneak_on = false
	wind.queue_free()

func _taste(a: String) -> String:
	return g.settings.name_von(a)

func _jagd(pe: Npc) -> void:
	var ziel := E.dach_z(E.D_ZAHL - 1) - 6.0
	var hind: Array = []              # { n, art, z, gewarnt, vorbei }
	var naechst := 3.2
	var kuchen: Array = []            # fliegende Pasteten
	var wurf := 7.0
	var hexe: Npc = null
	var karren: Node3D = null
	var sicher := g.filch.global_position as Vector3
	var stoss := 0.0
	var ende := false
	var dauer := 0.0
	while not ende:
		var dt: float = await _bild()
		if dt == 0.0:
			continue
		dauer += dt
		var f: Vector3 = g.filch.global_position
		_tafel("[b]Hol die Zange zurück![/b]  Wagen %d von %d" % [clampi(int((E.dach_z(0) + 9.0 - f.z) / E.D_TAKT) + 1, 1, E.D_ZAHL), E.D_ZAHL])
		g.cam_roll = 0.012 * sin(g.t * 1.9)
		# heruntergefallen: am Trittbrett wieder hoch
		if f.y < E.DACH_Y - 1.3:
			treffer += 1
			art["Sturz"] = int(art.get("Sturz", 0)) + 1
			g.control_lock = true
			g.audio.play("whoosh")
			await g.ui.fade(1.0, 0.2)
			g.place_actor(g.filch, sicher + Vector3(0, 0.06, 0), PI)
			g.set_camera_behind(g.filch)
			g.ui.toast(["Der Bahndamm war weich. Der zweite Bahndamm nicht.", "Festgehalten. An einem Lüfter. Er lüftet jetzt nicht mehr.", "Wieder oben. Die Hüfte hat gekündigt."][treffer % 3], 2.6)
			await g.ui.fade(0.0, 0.2)
			g.control_lock = false
			continue
		if g.filch.is_on_floor() and absf(f.x) < 0.8 and absf(fposmod(f.z - 9.05, E.D_TAKT)) > 1.6 and absf(fposmod(f.z - 9.05, E.D_TAKT)) < E.D_TAKT - 1.6:
			sicher = f
		# Peeves bleibt immer ein Stück voraus
		var pz: float = maxf(minf(pe.global_position.z, f.z - 7.5), ziel - 3.0)
		pe.global_position.z = lerpf(pe.global_position.z, pz, minf(1.0, dt * 2.5))
		pe.global_position.x = 0.5 * sin(g.t * 1.4)
		# Hindernisse kommen mit Fahrtgeschwindigkeit entgegen
		naechst -= dt
		if naechst <= 0.0 and f.z > ziel + 8.0:
			naechst = randf_range(4.8, 7.0) * g.schwer(1.3, 0.85)
			var tunnel := randf() < 0.4
			var n: Node3D
			if tunnel:
				n = HdProps.make("Tunnelportal", Vector3.ZERO)
				n.scale = Vector3(1.0, 0.94, 1.0)
			else:
				n = HdProps.make("Signalbruecke", Vector3.ZERO)
			g.lnode(n)
			# Unterkante knapp über einem geduckten Kopf: Dach + 1,25
			n.position = Vector3(0, E.DACH_Y + 1.28 - (6.0 * 0.94 if tunnel else 4.955), f.z - z.fahrt * 3.4)
			hind.append({ "n": n, "gewarnt": false, "vorbei": false, "tunnel": tunnel })
			_pfiff(1.1)
			g.ui.toast("[b]%s![/b]" % ("TUNNEL" if tunnel else "SIGNALBRÜCKE"), 1.4)
		for h in hind.duplicate():
			var hz: float = h.n.position.z + z.fahrt * dt
			h.n.position.z = hz
			if not h.gewarnt and hz > f.z - z.fahrt * 1.25:
				h.gewarnt = true
				g.bubble(g.filch, "DUCKEN! [%s]" % _taste("sneak"), 1.1, 2.1)
			if not h.vorbei and hz > f.z - 0.35:
				h.vorbei = true
				g.audio.play("whoosh", -2.0, 0.7)
				if not g.filch.sneaking or f.y > E.DACH_Y + 0.35:
					art["Kopf"] = int(art.get("Kopf", 0)) + 1
					treffer += 1
					stoss = 0.55
					g.audio.play("clank", 0.0, 0.7)
					g.bubble(g.filch, ["AUA! Das war ein SIGNAL!", "Meine MÜTZE! … Noch da.", "Wer baut denn sowas NIEDRIG?!"][treffer % 3], 2.2, 2.1)
			if h.vorbei and not h.get("auf", false) and hz > f.z + 3.0:      # vorbei: von selbst wieder aufstehen
				h["auf"] = true
				g.sneak_on = false
			if hz > f.z + 60.0:
				h.n.queue_free()
				hind.erase(h)
		if stoss > 0.0:                   # nach hinten geworfen, aber nie vom Dach
			stoss -= dt
			var nz := minf(f.z + 7.0 * dt, E.dach_z(0) + 8.0)
			if fposmod(nz - 9.05, E.D_TAKT) > 1.2:
				g.filch.global_position.z = nz
		# Die Dame mit dem Imbisswagen: ab dem vierten Wagen von hinten, wirft Kürbispasteten
		if hexe == null and f.z < E.dach_z(3) + 5.0:
			hexe = _figur("imbiss", "x_imbiss", Vector3(0, E.DACH_Y, f.z + 11.0), PI)
			hexe.ground = func(_x, _z, _y): return E.DACH_Y
			karren = HdProps.make("Imbisswagen", Vector3.ZERO, PI / 2)
			g.lnode(karren)
			figuren["karren"] = karren
			g.audio.play("clank", -2.0, 0.6)
			g.control_lock = true
			g.cine_begin()
			g.cine_shot(Vector3(1.3, 5.3, f.z + 6.6), Vector3(0, 4.7, f.z + 11.0), 44.0)
			karren.position = Vector3(0, E.DACH_Y, f.z + 9.9)
			await _sag([["imbiss", "Was Süßes gefällig, mein Lieber?"], ["filch", "Gute Frau! Hier OBEN?!"], ["imbiss", "Ich hab den Wagen seit 1830. In all den Jahren ist noch keiner vor der Endstation AUSGESTIEGEN."], ["filch", "Ich steige nicht AUS! Ich bin im DIENST!"], ["imbiss", "Das sagen sie alle. Kürbispastete?"]])
			g.cine_end()
			g.ui.show_hud(true)
			g.set_camera_behind(g.filch)
			g.control_lock = false
			g.ui.toast("Die Pasteten explodieren. Weg vom [b]orangen Kreis[/b]!", 3.6)
			wurf = 1.6
		if hexe != null and is_instance_valid(hexe):
			var hz2: float = maxf(f.z + 10.0, ziel + 9.0)
			hexe.global_position.z = lerpf(hexe.global_position.z, hz2, minf(1.0, dt * 1.2))
			hexe.yaw = PI
			karren.position = Vector3(0, E.DACH_Y + 0.02 * absf(sin(g.t * 9.0)), hexe.global_position.z - 1.05)
			wurf -= dt
			if wurf <= 0.0:
				wurf = randf_range(2.1, 3.2) * g.schwer(1.35, 0.8)
				var vor: float = g.filch.velocity.z * 1.1
				var zp := Vector3(clampf(f.x + randf_range(-0.5, 0.5), -0.9, 0.9), E.DACH_Y + 0.02, clampf(f.z + vor, ziel, f.z + 2.0))
				kuchen.append(_pastete(hexe.global_position + Vector3(0.25, 1.5, -0.4), zp))
				g.audio.play("whoosh", -10.0, 1.5)
		for k in kuchen.duplicate():
			k.t += dt / 1.15
			var q: float = minf(1.0, k.t)
			k.n.position = (k.von as Vector3).lerp(k.nach, q) + Vector3(0, 2.6 * sin(PI * q), 0)
			k.n.rotation += Vector3(6, 3, 0) * dt
			k.ring.scale = Vector3.ONE * (0.4 + 0.6 * q)
			if q >= 1.0:
				_knall(k.nach)
				if (Vector2(f.x - k.nach.x, f.z - k.nach.z)).length() < 1.05 and f.y < E.DACH_Y + 0.8:
					treffer += 1
					art["Kuchen"] = int(art.get("Kuchen", 0)) + 1
					stoss = 0.45
					g.bubble(g.filch, ["KÜRBIS! Überall KÜRBIS!", "Heiß! HEISS! … Lecker. HEISS!", "Das ziehe ich vom Trinkgeld ab!"][treffer % 3], 2.0, 2.1)
				k.n.queue_free()
				k.ring.queue_free()
				kuchen.erase(k)
		if f.z < ziel + 1.6:
			ende = true
	g.cam_roll = 0.0
	for h in hind:
		h.n.queue_free()
	for k in kuchen:
		k.n.queue_free()
		k.ring.queue_free()
	pk["Dach"] = maxi(0, 26 - treffer * 2)
	await _endstation(pe, hexe, karren)

func _pastete(von: Vector3, nach: Vector3) -> Dictionary:
	var n: Node3D = HdProps.make("Kuerbispastete", von, 0.0, { "scale": 1.7 })
	g.lnode(n)
	var r := MeshInstance3D.new()
	var to := TorusMesh.new()
	to.inner_radius = 0.92
	to.outer_radius = 1.02
	r.mesh = to
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(1.0, 0.45, 0.05)
	r.material_override = m
	r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.lnode(r)
	r.global_position = nach + Vector3(0, 0.03, 0)
	return { "n": n, "ring": r, "von": von, "nach": nach, "t": 0.0 }

func _knall(p: Vector3) -> void:
	g.audio.play("splat", -2.0, 0.8)
	g.audio.play("donner1", -20.0, 2.2)
	var ps := CPUParticles3D.new()
	ps.one_shot = true
	ps.explosiveness = 1.0
	ps.amount = 36
	ps.lifetime = 0.8
	ps.direction = Vector3.UP
	ps.spread = 75.0
	ps.initial_velocity_min = 2.5
	ps.initial_velocity_max = 6.0
	ps.gravity = Vector3(0, -9.8, 14.0)
	var sm := SphereMesh.new()
	sm.radius = 0.05
	sm.height = 0.09
	sm.radial_segments = 8
	sm.rings = 4
	sm.material = HdProps.material("Kuerbis")
	ps.mesh = sm
	g.lnode(ps)
	ps.global_position = p + Vector3(0, 0.1, 0)
	ps.emitting = true
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.55, 0.15)
	l.light_energy = 5.0
	l.omni_range = 5.0
	g.lnode(l)
	l.global_position = p + Vector3(0, 0.6, 0)
	var tw: Tween = g.create_tween()
	tw.tween_property(l, "light_energy", 0.0, 0.35)
	tw.tween_callback(l.queue_free)
	tw.tween_interval(0.8)
	tw.tween_callback(ps.queue_free)

func _endstation(pe: Npc, hexe: Npc, karren) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.25)
	var zz := E.dach_z(E.D_ZAHL - 1) - 5.0
	g.place_actor(g.filch, Vector3(0, E.DACH_Y + 0.06, zz), PI)
	pe.ground = func(_x, _z, _y): return E.DACH_Y + 0.45 + 0.08 * sin(g.t * 2.6)
	pe.global_position = Vector3(0, E.DACH_Y + 0.5, zz - 2.4)
	if hexe == null or not is_instance_valid(hexe):
		hexe = _figur("imbiss", "x_imbiss", Vector3(0, E.DACH_Y, zz + 3.4), PI)
		hexe.ground = func(_x, _z, _y): return E.DACH_Y
		karren = HdProps.make("Imbisswagen", Vector3.ZERO, PI / 2)
		g.lnode(karren)
		figuren["karren"] = karren
	hexe.global_position = Vector3(0, E.DACH_Y, zz + 3.6)
	karren.position = Vector3(0, E.DACH_Y, zz + 2.5)
	z.fahrt = 12.0
	g.cine_begin()
	g.cine_shot(Vector3(2.2, 5.3, zz + 0.4), Vector3(0, 4.7, zz - 1.8), 54.0)
	ui.fade(0.0, 0.3)
	await _sag([["peeves", "Endstation! Ende Gelände! Kein Dach mehr da … nur Filchis Hände!"], ["filch", "Die ZANGE, Peeves."], ["peeves", "Und wenn nicht?"], ["filch", "Dann knipse ich DICH. Mitten durch. Und dann bist du ZWEI Peeves und zahlst DOPPELT."],
		["peeves", "… Hier. Doppelt ist Peeves zu teuer."]])
	if is_instance_valid(zange):
		zange.visible = true
	g.audio.play("pickup", -4.0)
	pe.ground = Callable()
	g.create_tween().tween_property(pe, "position", pe.position + Vector3(6, 9, 8), 1.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	g.audio.play("cackle", -6.0)
	await g.cine_wait(1.0)
	g.filch.yaw = 0.0
	g.filch.model.rotation.y = 0.0
	g.cine_shot(Vector3(-1.9, 5.2, zz + 0.2), Vector3(0, 4.75, zz + 3.4), 48.0)
	await _sag([["imbiss", "So, mein Lieber. Zange hast du. Mütze hast du."], ["imbiss", "Und wo ist DEINE Fahrkarte?"]])
	g.cine_shot(Vector3(0.75, 5.15, zz + 1.7), Vector3(0, 5.02, zz), 34.0)
	await _sag([["filch", "…"], ["filch", "Meine WAS?"], ["erzaehler", "Er prüft die linke Tasche. Er prüft die rechte Tasche. In beiden ist Katzenfutter."], ["filch", "Ich bin … ich bin der SCHWARZFAHRER."]])
	var c: int = await g.choose("„Ihre Fahrkarte, bitte.“", ["Goyles Karte vorzeigen. Die mit dem Huhn.", "Ehrlich sein: „Ich habe keine.“", "„Ich bin der BETRIEB!“"], "Vierzehn Schwarzfahrer hat sie in hundertzweiundsechzig Jahren erwischt. Keiner ist je wieder Bahn gefahren.", false)
	g.cine_begin()
	g.cine_shot(Vector3(-1.9, 5.2, zz + 0.2), Vector3(0, 4.75, zz + 3.4), 48.0)
	match c:
		0: await _sag([["imbiss", "Das ist ein Huhn."], ["filch", "Das ist KUNST."], ["imbiss", "… Das Huhn ist gut."], ["filch", "NICHT WAHR?!"]])
		1: await _sag([["imbiss", "Hundertzweiundsechzig Jahre. Und noch NIE hat das einer zugegeben."], ["filch", "Ich bin auch zum ersten Mal ehrlich. Es brennt ein bisschen."]])
		_: await _sag([["imbiss", "Der Betrieb bin ICH, mein Lieber."], ["filch", "… Jawohl."], ["imbiss", "So ist’s brav."]])
	await _sag([["imbiss", "Neun Sickel, drei Knuts. Und eine Kürbispastete. Die explodiert nicht. Die ist für nette Leute."], ["filch", "Ich bin nicht nett."], ["imbiss", "Ich weiß. Iss trotzdem."]])
	g.cine_shot(Vector3(0.75, 5.15, zz + 1.7), Vector3(0, 5.02, zz), 34.0)
	g.audio.play("clank", -8.0, 1.9)
	await _sag([["erzaehler", "Klick. Filch knipst seine eigene Karte. Oben rechts. Percy wäre stolz."], ["filch", "Ein schönes Loch. Rund. MEIN Loch."]])
	# Ankunft
	g._set_sky("night")
	_pfiff(0.95)
	g.cine_shot(Vector3(7.5, 8.2, zz + 12.0), Vector3(0, 3.6, zz - 10.0), 58.0)
	z.fahrt = 7.0
	await _sag([["erzaehler", "Hogsmeade. Sieben Minuten zu spät. Der pünktlichste Zug seit 1956."], ["filch", "ALLE AUSSTEIGEN! Und die KARTEN gut aufheben! Für die Rückfahrt! Im JUNI!"]])
	g.cine_end()
	g.no_switch = false
	g.cat_pinned = false
	g.cat.visible = true
	ton.volume_db = -13.0

# ---------------------------------------------------------------- Ende
func punkte() -> int:
	var p := 0
	for k in pk:
		p += int(pk[k])
	return clampi(p, 0, 100)

func _ende() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	if trevor == 2:
		pk["Trevor"] = 5
	var p := punkte()
	g.erfolge.gib("schaffner", true)
	if fehler == 0 and pk.has("Fahrkarten"):
		g.erfolge.gib("knipser", true)
	if trevor == 2:
		g.erfolge.gib("trevor", true)
	var pd: Dictionary = g._progress()
	var best := maxi(p, int(pd.get("schaffner", 0)))
	pd["schaffner"] = best
	g._store_progress(pd)
	Tagesheft.melden(g, "schaffner", p)
	if g.dev_mode != "":
		print("DEV: Schaffner %d Punkte %s, Fehler %d, Treffer %s, %d s" % [p, pk, fehler, art, int(uhr)])
	var info := ""
	for k in pk:
		info += "%s: [b]%d[/b]   " % [k, pk[k]]
	if not art.is_empty():
		info += "\n[i]Auf dem Dach: %d-mal den Kopf gestoßen, %d Pasteten abbekommen, %d-mal runtergefallen.[/i]" % [art.get("Kopf", 0), art.get("Kuchen", 0), art.get("Sturz", 0)]
	info += "\n\nDienstzeugnis: [i]„%s“[/i]\nBeste Fahrt bisher: %d von 100" % [["Hat Löcher gemacht. Meist in Karten.", "Freundlich im Rahmen seiner Möglichkeiten. Der Rahmen ist klein.", "Streng, pünktlich, laut. Wir bieten eine Festanstellung an. Bitte lehnen Sie ab.", "Der beste Schaffner seit 1830. Gezeichnet: die Dame mit dem Imbisswagen."][0 if p < 45 else (1 if p < 70 else (2 if p < 90 else 3))], best]
	var c: int = await g.choose("Die Fahrkarten, bitte!: %d von 100" % p, ["Zurückbleiben, bitte! (noch mal)", "Hauptmenü"], info, false)
	g.control_lock = true
	if c == 1:
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
	await ui.fade(1.0, 0.3)
	_raeumen()
	g.cat_pinned = false
	g.no_switch = false
	g.cat.visible = true
