# „Radio Besenkammer“ (Bonusgeschichte, Winter 1997/98): Die Carrows regieren das Schloss. Filch baut sich ein Radio, um Celestina
# Warbeck zu hören, und merkt nicht, dass es SENDET. Seine Putzdurchsagen retten Kinder: Wo frisch gewischt ist, geht kein Carrow hin.
#   Ablauf: Bastelabend → drei Sendenächte (Putzplan: Kinder zum Raum der Wünsche lotsen, kurbeln, bei Peilung alles aus) →
#   Durchsuchung (tarnen, ausreden) → die letzte Sendung. Schreibt NIE den Spielstand der Geschichte.
class_name Rundfunk
extends Silvester

const BKAMMER := Rect2(150, -20, 5.2, 4.2)
const TISCH := Vector3(152.6, 0, -19.42)
const TH := 0.875                                    # Tischhöhe
# Putzplan: Knoten [Name, x, y (0 … 1)], Wege, wer darf wohin
const ORT := [["Hufflepuff-Keller", 0.13, 0.91], ["Kerker", 0.47, 0.93], ["Eingangshalle", 0.41, 0.74], ["Große Halle", 0.13, 0.71], ["Hof", 0.80, 0.80], ["Bibliothek", 0.13, 0.49],
	["Treppenhaus", 0.46, 0.54], ["Krankenflügel", 0.84, 0.56], ["Besenkammer", 0.67, 0.36], ["Klassenzimmer", 0.33, 0.32], ["Ravenclaw-Turm", 0.13, 0.17], ["Gryffindor-Turm", 0.88, 0.21], ["???", 0.50, 0.11]]
const WEGE := [[0, 2], [0, 3], [1, 2], [2, 3], [2, 4], [2, 6], [3, 5], [4, 7], [5, 6], [5, 9], [6, 7], [6, 8], [6, 9], [7, 8], [7, 11], [8, 9], [8, 11], [8, 12], [9, 10], [5, 10], [9, 12]]
const TABU := [0, 10, 11, 12]                         # da kommen die Carrows nicht hinein (oder nicht drauf)
const ICH := 8
const ZIEL := 12
const FARBE := { "h": Color(0.80, 0.58, 0.05), "g": Color(0.72, 0.10, 0.08), "r": Color(0.12, 0.25, 0.66), "s": Color(0.08, 0.42, 0.20) }
const START := { "h": 0, "g": 11, "r": 10, "s": 1 }
# Nacht: [Titel, Kinder, zweiter Carrow, Abstand der Kinder]
const NAECHTE := [["Erste Sendung", "hghrg", false, 8.5], ["Dritte Woche", "rghrghr", true, 7.0], ["Sturmnacht", "ghrsghrgh", true, 5.8]]
const GEWISCHT := ["Achtung! %s: FRISCH GEWISCHT! Wer da jetzt durchläuft, den kriege ich!", "%s ist NASS. Klatschnass. Ich sag’s nur EINMAL.", "%s: Bohnerwachs. Zwei Schichten. Eine reicht für den Hals.", "Hier spricht der Hausmeister: %s wird gerade TROCKEN. Finger weg!"]
const SCHMUTZ := ["SKANDAL! %s: Fußabdrücke! Kleine, freche KINDERFÜSSE!", "Meldung: %s, Kaugummi! UNTERM Geländer!", "%s: Jemand hat an die Wand gemalt! Es soll wohl Snape sein!", "%s: STINKBOMBE! Wer nachsehen will: bitte sehr!"]
const FUND := [
	["sender", "Den Sender verstecken", "Käsereibe obendrauf: Es ist eine Küchenmaschine.", 3.2],
	["mikro", "Das Mikrofon tarnen", "Umgedreht in den Eimer: eine Klobürste. Eine sehr gute.", 2.2],
	["antenne", "Socken an die Antenne hängen", "Vierzehn Socken. Ab heute eine Wäscheleine.", 3.0],
	["rotlicht", "Brot zum Rotlicht legen", "Marmelade. Leuchtet ein bisschen. Himbeere.", 1.8],
	["plan", "Den Putzplan umdrehen", "Auf der Rückseite: Celestina Warbeck, 1971, im Glitzerkleid.", 2.0],
	["post", "Die Hörerpost aufessen", "Vier Briefe. Der von Hagrid war der zäheste.", 2.6],
]
# Frage bei der Durchsuchung: wer, Frage, passendes Versteck, Ausreden (erste ist die beste)
const FRAGEN := [
	["amycus", "Und was ist DAS da? Mit den Lampen drauf?", "sender", ["„Ein Käsehobel. Extra stark.“", "„Das ist nichts. Das war schon da.“", "„Das gehört Ihnen, Sir. Alles Gute zum Geburtstag.“"], ["Käse. … Hast du welchen da?", "Soso. Von ALLEIN hier reingekommen, was?", "Ich hab im AUGUST! … Woher weißt du, dass ich so was MAG?"], [3, 0, 2]],
	["alecto", "Warum hängt da ein DRAHT quer durchs Zimmer? Bis aus dem FENSTER?", "antenne", ["„Wäscheleine. Riechen Sie mal an der dritten Socke.“", "„Für die Vögel.“", "„Ohne den fällt der Turm um.“"], ["… Uäh. Weiter. WEITER, Amycus!", "Welche Vögel sitzen DRINNEN, Filch?", "… Fass ihn NICHT an, Amycus."], [3, 1, 3]],
	["amycus", "Und das rote Licht?", "rotlicht", ["„Himbeere. Von neunzehnhundertsechzig.“", "„Das ist die Schamesröte, Sir.“", "„Das heißt, dass wir auf Send… äh. Auf SEIFE sind.“"], ["Leuchtet Marmelade?“ – „Ab dreißig Jahren schon.", "Frech, der Kerl.", "Auf Seife. Klingt … amtlich."], [3, 0, 2]],
]

var plan: Putzplan
var akku := 60.0
var peil := 0.0
var an := true
var wahl := 6
var nass := {}                    # Knoten → Restzeit
var dreck := {}
var kinder: Array = []            # { haus, at, to, f, zt, da, weg }
var carr: Array = []              # { nm, at, to, f, liegt, prev }
var heim := 0
var weg := 0
var enttarnt := 0
var sendungen := 0
var gepeilt := false
var norris_t := 0.0
var auto := false
var fehler := 0.0
var am_ende := false
var tarn := {}
var _hud: Control
var _akku_b: ProgressBar
var _peil_b: ProgressBar
var _zeile: Label
var _k1: Label
var _k2: Label
var _spruch: Label
var _spruch_t := 0.0
var _rot: OmniLight3D
var _rotglas: Node3D
var _lampe: OmniLight3D
var _zeiger: Node3D
var _kurbel: Node3D
var _antenne: MeshInstance3D
var _alt := {}
var _rauschen: AudioStreamPlayer
var sag_t := 0.0

func run(_start := 0) -> void:
	castle = g.castle
	castle.winter()
	annex = Annex.new()
	g.lnode(annex)
	annex.build(g)
	annex.castle_door_meshes()
	_speisezimmer()
	_besenkammer()
	g.ui.set_bonus("urlaub")
	await g.make_portraits([["amycus", "res://models/c_amycus.glb", 0.08, 0.24], ["alecto", "res://models/c_alecto.glb", 0.08, 0.24], ["mcgonagall", "res://models/g_mcgonagall.glb", 0.08, 0.24], ["snape", "res://models/g_snape.glb", 0.08, 0.24], ["neville", "res://models/g_neville.glb", 0.09, 0.23], ["flitwick", "res://models/g_flitwick.glb", 0.08, 0.24]])
	while true:
		await _winter()

func _w(p: Vector3) -> Vector3:
	return p + Vector3.UP * Y0

func _sag(z: Array) -> void:
	await g.ui.say(z if not schnell else [z[0]])

func _warte(sec: float) -> void:
	var t := 0.0
	while t < (sec if not schnell else 0.05):
		await g.get_tree().process_frame
		if g.state == "play":
			t += g.get_process_delta_time()

func _mensch(key: String, datei: String, p: Vector3, yaw: float, nm: String) -> Npc:
	var n := _wer(key, datei, _w(p), yaw, nm)
	n.ground = Callable()
	n.geist = true
	n.set_solid(false)
	return n

# ---------------------------------------------------------------- Die Besenkammer
func _besenkammer() -> void:
	var a := annex
	a.shell("kammer", a.M.wood, a.M.stone, a.M.wood_dark)
	a.leisten("kammer", a.M.trim, a.M.wood_dark)
	a.raumlicht("kammer", Color(0.36, 0.27, 0.19), 0.7, [[Vector3(154.2, 2.3, -17.0), 0.55, 4.5]])
	a.door_mesh(Vector3(153.9, 0, BKAMMER.end.y - 0.06), PI, 0.9, 1.9, "besen")
	a.pr("Basteltisch", TISCH)
	a.solid(TISCH.x - 1.39, TISCH.x + 1.39, -20.0, -18.93, 0.0, 0.9, null)
	a.pr("Besenstaender", Vector3(150.42, 0, -17.7), PI / 2, { "scale": 0.86 })
	a.solid(150.0, 150.8, -18.9, -16.5, 0.0, 2.0, null)
	a.pr("Putzregal", Vector3(154.95, 0, -18.55), -PI / 2)
	a.solid(154.55, 155.2, -19.9, -17.2, 0.0, 2.0, null)
	a.pr("Eimer", Vector3(151.0, 0, -16.35), 0.3)
	a.pr("Katzenkorb", Vector3(152.1, 0, -16.3), PI)
	a.pr("Trittschemel", Vector3(154.3, 0, -19.6), 0.4)
	a.pr("Zeichen_Besen", Vector3(152.6, 2.45, -19.99), 0.0, { "scale": 1.3 })
	_lampe = OmniLight3D.new()
	_lampe.position = _w(Vector3(152.6, 2.15, -18.1))
	_lampe.light_color = Color(1.0, 0.74, 0.44)
	_lampe.light_energy = 1.7
	_lampe.omni_range = 5.5
	_lampe.shadow_enabled = true
	a.add_child(_lampe)
	a.pr("Sturmlaterne", Vector3(152.6, 2.32, -18.1), 0.0)

# Schreibtischaufbau; dinge sind über den Namen erreichbar
func _aufbau() -> void:
	tarn = {}
	tarn.sender = _ding(HdProps.make("Sender", Vector3.ZERO), _w(TISCH + Vector3(-0.35, TH, -0.08)))
	_zeiger = HdProps.make("Sender_Zeiger", Vector3(0.0, 0.135, 0.206))
	tarn.sender.add_child(_zeiger)
	_kurbel = HdProps.make("Sender_Kurbel", Vector3(0.505, 0.385, 0.0))
	tarn.sender.add_child(_kurbel)
	tarn.mikro = _ding(HdProps.make("Mikro", Vector3.ZERO, 0.5), _w(TISCH + Vector3(0.34, TH, 0.20)))
	_rotglas = _ding(HdProps.make("Rotlicht", Vector3.ZERO, -0.2), _w(TISCH + Vector3(0.78, TH, 0.05)))
	tarn.rotlicht = _rotglas
	_rot = OmniLight3D.new()
	_rot.light_color = Color(1.0, 0.16, 0.08)
	_rot.light_energy = 0.0
	_rot.omni_range = 2.4
	_rotglas.add_child(_rot)
	_rot.position = Vector3(0, 0.11, 0.12)
	tarn.plan = _ding(HdProps.make("Sendeplan", Vector3.ZERO, 0.0, { "scale": 1.5 }), _w(Vector3(151.35, 1.65, -19.975)))
	tarn.post = _ding(HdProps.make("Umschlag", Vector3.ZERO, 0.4), _w(TISCH + Vector3(-1.05, TH, 0.18)))
	for i in 3:
		var u := HdProps.make("Umschlag", Vector3(0.02 * i, 0.012 * (i + 1), 0.015 * i), 0.5 * i - 0.4)
		tarn.post.add_child(u)
	for x in [150.6, 154.6]:
		_ding(HdProps.make("Isolator", Vector3.ZERO), _w(Vector3(x, 2.05, -19.98)))
	_antenne = MeshInstance3D.new()
	var pts: Array = []
	for i in 17:
		var k := i / 16.0
		pts.append(Vector3(lerpf(150.6, 154.6, k), 2.13 - sin(k * PI) * 0.16, -19.875))
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 16:
		var p: Vector3 = pts[i]
		var q: Vector3 = pts[i + 1]
		for e in [[Vector3.UP, Vector3.BACK], [Vector3.BACK, Vector3.DOWN], [Vector3.DOWN, Vector3.FORWARD], [Vector3.FORWARD, Vector3.UP]]:
			var u0: Vector3 = e[0] * 0.004
			var u1: Vector3 = e[1] * 0.004
			im.surface_set_normal((e[0] + e[1]).normalized())
			for v in [p + u0, q + u0, q + u1, p + u0, q + u1, p + u1]:
				im.surface_add_vertex(v)
	im.surface_end()
	_antenne.mesh = im
	_antenne.material_override = HdProps.material("Kupfer")
	_ding(_antenne, _w(Vector3.ZERO))
	tarn.antenne = _antenne

func _licht_an(v: bool) -> void:
	an = v
	_rot.light_energy = 1.5 if v else 0.0
	_lampe.light_energy = 1.7 if v else 0.10

# ---------------------------------------------------------------- Der Winter
func _winter() -> void:
	pk = {}
	heim = 0
	weg = 0
	enttarnt = 0
	sendungen = 0
	uhr = 0.0
	_raeumen()
	g._set_sky("night")
	g.dark_level = false
	g.control_lock = true
	g.filch.no_jump = true
	g.filch.set_lantern_mode(2)
	g.cat.frozen = true
	_aufbau()
	_licht_an(false)
	_lampe.light_energy = 1.7
	_aufstellen()
	if nur == "" or "0" in nur:
		await _basteln()
	for i in 3:
		if nur == "" or str(i + 1) in nur:
			await _nacht(i)
			await _danach(i)
	if nur == "" or "4" in nur:
		await _durchsuchung()
	if nur == "" or "5" in nur:
		await _letzte()
	await _ende()

func _aufstellen() -> void:
	g.place_actor(g.filch, _w(Vector3(152.85, 0.03, -18.55)), PI + 0.12)
	g.place_actor(g.cat, _w(Vector3(151.75, 0.02, -18.25)), PI - 0.4)

func _tischblick() -> void:
	g.cine_shot(_w(Vector3(150.75, 1.72, -17.15)), _w(Vector3(152.95, 1.12, -19.35)), 46.0)

func _basteln() -> void:
	var ui: GameUI = g.ui
	await ui.show_card("Radio Besenkammer", "Hogwarts, November 1997", "Direktor Snape regiert. Die Carrows strafen. Filch wischt.", 3.4 if not schnell else 0.1)
	g.cine_begin()
	g.filch.rig.tinker = true
	g.cine_shot(_w(Vector3(154.1, 1.75, -16.6)), _w(Vector3(152.3, 1.05, -19.3)), 50.0)
	await ui.fade(0.0, 0.7)
	await _sag([["erzaehler", "Seit September gab es in Hogwarts keine Musik mehr. Die Carrows fanden, Musik mache ‚weich‘."], ["erzaehler", "Also baute sich Filch aus einer Kiste, drei Weckglasdeckeln und dem Dynamo von Hagrids altem Fahrrad ein Radio."]])
	g.cine_shot(_w(Vector3(151.35, 1.5, -18.35)), _w(Vector3(152.45, 1.15, -19.45)), 36.0)
	await _sag([["filch", "So. Gleich singt Celestina Warbeck, Mrs. Norris. ‚Ein Kessel voll heißer, starker Liebe‘. NEUNZEHNHUNDERTEINUNDSIEBZIG!"], ["norris", "Miau."]])
	g.filch.rig.tinker = false
	g.audio.play("schalter", -4.0)
	_licht_an(true)
	g.audio.play("zischen", -14.0, 1.5)
	await _warte(0.9)
	await _sag([["filch", "… Nichts. Es rauscht. Und wieso leuchtet die Marmelade ROT?"], ["filch", "Na wunderbar. Drei Abende gebastelt! Und oben im Klassenzimmergang ist auch noch FRISCH GEWISCHT, und wehe, da latscht mir einer durch!"]])
	await ui.fade(1.0, 0.3)
	# Oben: Die Carrows hören es
	g.cine_shot(Vector3(1.7, 1.7, -36.4), Vector3(-0.2, 1.35, -40.0), 42.0)
	var am := _wer("amycus", "c_amycus", Vector3(-0.55, 0, -40.0), 0.25, "Amycus Carrow")
	var al := _wer("alecto", "c_alecto", Vector3(0.5, 0, -40.2), -0.2, "Alecto Carrow")
	var ki := _wer("kind1", "kid2", Vector3(1.9, 0, -46.0), 0.0, "Zweitklässler")
	for n in [am, al, ki]:
		(n as Npc).ground = Callable()
		(n as Npc).set_solid(false)
	am.rig.idle_type = "look"
	al.rig.idle_type = "arms"
	await ui.fade(0.0, 0.4)
	await _sag([["erzaehler", "In diesem Augenblick, einen Stock höher, sagte das beschlagnahmte Radio in Amycus Carrows Manteltasche:"], ["funk", "‚… FRISCH GEWISCHT, und wehe, da latscht mir einer durch!‘"], ["amycus", "Gewischt? Da LANG geh ich nicht. Letztes Mal hab ich mir das Steißbein geprellt."], ["alecto", "Aber da hinten LÄUFT einer!"], ["amycus", "Dann lauf DU doch."], ["alecto", "… Der ist morgen auch noch da."]])
	al.go([Vector3(0.5, 0, -32.0)], 1.5)
	am.go([Vector3(-0.55, 0, -32.0)], 1.5)
	ki.go([Vector3(1.9, 0, -58.0)], 2.4)
	g.cine_shot(Vector3(-1.9, 1.5, -49.5), Vector3(1.2, 1.0, -41.0), 44.0)
	await _warte(2.4)
	await _sag([["erzaehler", "Ein Zweitklässler namens Euan kam an diesem Abend nicht in die Kerker. Er wusste nicht, bei wem er sich bedanken sollte. Bei einem Boden, vermutlich."]])
	await ui.fade(1.0, 0.4)
	for k in ["amycus", "alecto", "kind1"]:
		leute[k].queue_free()
		leute.erase(k)
	var mg := _mensch("mcgonagall", "g_mcgonagall", Vector3(153.75, 0, -17.35), -2.7, "Professor McGonagall")
	mg.rig.idle_type = "talk"
	g.filch.yaw = 0.5
	g.cine_shot(_w(Vector3(151.4, 1.7, -16.4)), _w(Vector3(153.4, 1.35, -18.2)), 48.0)
	await ui.fade(0.0, 0.4)
	await _sag([["mcgonagall", "Mr. Filch. Dieses Gerät dort. Wissen Sie, was es tut?"], ["filch", "NICHTS tut es! Kein Ton! Drei Abende!"], ["mcgonagall", "Man hört Sie im ganzen Schloss. Seit einer Stunde. Auch die Sache mit Ihrem Fußpilz."], ["filch", "… Es SENDET?"],
		["mcgonagall", "Ich verbiete Ihnen hiermit STRENGSTENS, morgen um neun noch einmal zu senden. Ich verbiete Ihnen ganz besonders, dabei zu erwähnen, WO gerade gewischt ist."], ["filch", "Aber dann wüssten ja alle, wo …"], ["mcgonagall", "Ja."], ["filch", "…"], ["mcgonagall", "Kekse?"]])
	await ui.fade(1.0, 0.4)
	mg.queue_free()
	leute.erase("mcgonagall")
	g.cine_end()

# ---------------------------------------------------------------- Der Putzplan (Karte)
class Putzplan extends Control:
	var r
	var schrift: Font
	var fett: Font
	var hand: Font
	var t := 0.0

	func pt(i: int) -> Vector2:
		return Vector2(Rundfunk.ORT[i][1], Rundfunk.ORT[i][2]) * size

	func lage(e: Dictionary) -> Vector2:
		return pt(e.at).lerp(pt(e.to), e.f)

	func _fuss(p: Vector2, d: Vector2, c: Color, gr: float, ph: float) -> void:
		if d.length() < 0.01:
			d = Vector2.UP
		d = d.normalized()
		var q := Vector2(-d.y, d.x)
		for s: float in [-1.0, 1.0]:
			var vor: float = sin(ph + (0.0 if s < 0.0 else PI)) * gr * 0.45
			var m: Vector2 = p + q * s * gr * 0.42 + d * vor
			draw_set_transform(m, d.angle(), Vector2(1.0, 0.5))
			draw_circle(Vector2.ZERO, gr * 0.55, c)
			draw_circle(Vector2(-gr * 0.72, 0), gr * 0.32, c)
		draw_set_transform(Vector2.ZERO)

	func _process(dt: float) -> void:
		t += dt
		queue_redraw()

	func _draw() -> void:
		var tinte := Color(0.30, 0.18, 0.09)
		# Schlossumriss mit Türmen, wie von Hand
		var um := [Vector2(0.02, 0.985), Vector2(0.02, 0.60), Vector2(0.05, 0.58), Vector2(0.05, 0.10), Vector2(0.13, 0.015), Vector2(0.21, 0.10), Vector2(0.21, 0.22), Vector2(0.40, 0.22), Vector2(0.40, 0.055), Vector2(0.60, 0.055), Vector2(0.60, 0.22),
			Vector2(0.79, 0.22), Vector2(0.79, 0.13), Vector2(0.88, 0.04), Vector2(0.97, 0.13), Vector2(0.97, 0.66), Vector2(0.97, 0.88), Vector2(0.64, 0.88), Vector2(0.64, 0.985), Vector2(0.02, 0.985)]
		var pl := PackedVector2Array()
		for i in um.size() - 1:
			for k in 5:
				pl.append(((um[i] as Vector2).lerp(um[i + 1], k / 5.0) + Vector2(sin(i * 7.0 + k * 3.1), cos(i * 5.0 + k * 2.3)) * 0.0022) * size)
		pl.append(pl[0])
		draw_colored_polygon(pl.slice(0, pl.size() - 1), Color(0.80, 0.70, 0.50, 0.32))
		draw_polyline(pl, Color(tinte, 0.75), 2.2, true)
		for w in Rundfunk.WEGE:
			var a := pt(w[0])
			var b := pt(w[1])
			var q := (b - a).normalized().orthogonal() * 6.0
			draw_line(a, b, Color(0.93, 0.86, 0.70), 11.0, true)
			for s: float in [-1.0, 1.0]:
				draw_line(a + q * s, b + q * s, Color(tinte, 0.55), 1.4, true)
		for i in Rundfunk.ORT.size():
			var p := pt(i)
			var rad := 25.0 if i != Rundfunk.ZIEL else 28.0
			var c := Color(0.93, 0.86, 0.70)
			if r.nass.has(i):
				c = Color(0.62, 0.82, 0.95)
			elif r.dreck.has(i):
				c = Color(0.55, 0.40, 0.20)
			elif i == Rundfunk.ZIEL:
				c = Color(0.98, 0.90, 0.55)
			elif i == Rundfunk.ICH:
				c = Color(0.90, 0.55, 0.42) if r.an else Color(0.55, 0.50, 0.45)
			draw_circle(p, rad, c)
			draw_arc(p, rad, 0.0, TAU, 40, Color(tinte, 0.85), 2.0, true)
			if r.nass.has(i):
				var n: float = r.nass[i]
				for k in 4:
					draw_arc(p + Vector2(cos(k * 1.7 + 0.4), sin(k * 1.7 + 0.4)) * 13.0, 3.0 + k % 2 * 1.5, 0.0, TAU, 12, Color(1, 1, 1, 0.9), 1.6, true)
				draw_arc(p, rad + 4.0, -PI / 2, -PI / 2 + TAU * n / 11.0, 32, Color(0.10, 0.42, 0.75), 4.0, true)
			if r.dreck.has(i):
				var n2: float = r.dreck[i]
				for k in 5:
					draw_circle(p + Vector2(cos(k * 2.4), sin(k * 2.4)) * (5.0 + k * 2.6), 3.6 - k * 0.3, Color(0.25, 0.15, 0.05))
				draw_arc(p, rad + 4.0, -PI / 2, -PI / 2 + TAU * n2 / 12.0, 32, Color(0.45, 0.25, 0.05), 4.0, true)
			var nm: String = Rundfunk.ORT[i][0] if i != Rundfunk.ZIEL else "(da ist KEIN Zimmer)"
			var br := schrift.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
			draw_string_outline(fett if i == r.wahl else schrift, p + Vector2(-br / 2.0, rad + 19.0), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, 9, Color(0.90, 0.84, 0.70))
			draw_string(fett if i == r.wahl else schrift, p + Vector2(-br / 2.0, rad + 19.0), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, tinte)
		var s := pt(r.wahl)
		draw_arc(s, 33.0 + sin(t * 5.0) * 2.0, 0.0, TAU, 40, Color(0.62, 0.10, 0.05), 3.5, true)
		for k in r.kinder:
			if k.da or k.weg or k.at < 0:
				continue
			var p := lage(k)
			_fuss(p, pt(k.to) - pt(k.at), Rundfunk.FARBE[k.haus], 9.0, t * 9.0 if k.zt <= 0.0 else 0.0)
			if k.zt > 0.0:
				draw_string(hand, p + Vector2(10, -8), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Rundfunk.FARBE[k.haus])
		for c in r.carr:
			var p := lage(c)
			var f := Color(0.10, 0.02, 0.03)
			draw_circle(p, 19.0, Color(0.75, 0.05, 0.05, 0.20 + 0.10 * sin(t * 6.0)))
			if c.liegt > 0.0:
				draw_string(hand, p + Vector2(-12, 6), "AUA!", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(0.70, 0.05, 0.05))
			else:
				_fuss(p, pt(c.to) - pt(c.at), f, 13.0, t * 7.0)
			draw_string(fett, p + Vector2(16, -13), c.nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.62, 0.04, 0.04))

# ---------------------------------------------------------------- Senden
func _hud_an(titel: String) -> void:
	_hud_weg()
	var ui: GameUI = g.ui
	_hud = Control.new()
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.full.add_child(_hud)
	var pa := PanelContainer.new()
	pa.add_theme_stylebox_override("panel", ui.parchment(0.98))
	pa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(pa, Control.PRESET_CENTER_RIGHT, -806, -432, -24, 432)
	_hud.add_child(pa)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	pa.add_child(v)
	var ti: Label = ui.lbl(27, Color(0.45, 0.15, 0.08), ui.font_b)
	ti.text = "Putzplan   ·   %s" % titel
	ti.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(ti)
	plan = Putzplan.new()
	plan.r = self
	plan.schrift = ui.font_r
	plan.fett = ui.font_b
	plan.hand = load("res://fonts/Caveat-Bold.woff")
	plan.custom_minimum_size = Vector2(740, 600)
	plan.size_flags_vertical = Control.SIZE_EXPAND_FILL
	plan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(plan)
	var kn := HBoxContainer.new()
	kn.add_theme_constant_override("separation", 10)
	v.add_child(kn)
	var kart := func(t: String, farbe: Color) -> Label:
		var c := PanelContainer.new()
		var st := StyleBoxFlat.new()
		st.bg_color = farbe
		st.set_corner_radius_all(6)
		st.set_content_margin_all(7)
		c.add_theme_stylebox_override("panel", st)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kn.add_child(c)
		var l: Label = ui.lbl(19, Color(0.12, 0.08, 0.04), ui.font_b)
		l.text = t
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(l)
		return l
	_k1 = kart.call("[1]  Frisch gewischt!", Color(0.66, 0.84, 0.95))
	_k2 = kart.call("[2]  Schmutz gemeldet!", Color(0.80, 0.66, 0.42))
	var li := PanelContainer.new()
	li.add_theme_stylebox_override("panel", ui.dark(0.80))
	li.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(li, Control.PRESET_TOP_LEFT, 24, 20, 420, 150)
	_hud.add_child(li)
	var gv := VBoxContainer.new()
	li.add_child(gv)
	var reihe := func(t: String, farbe: Color) -> ProgressBar:
		var h := HBoxContainer.new()
		gv.add_child(h)
		var l: Label = ui.lbl(19, farbe.lightened(0.4), ui.font_b)
		l.text = t
		l.custom_minimum_size.x = 96
		h.add_child(l)
		var b := ProgressBar.new()
		ui.balken(b, farbe)
		b.custom_minimum_size = Vector2(240, 16)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(b)
		return b
	_akku_b = reihe.call("Strom", Color(0.95, 0.75, 0.20))
	_peil_b = reihe.call("Peilung", Color(0.90, 0.30, 0.18))
	_zeile = ui.lbl(18, Color(0.94, 0.88, 0.72), ui.font_i)
	gv.add_child(_zeile)
	_spruch = ui.lbl(23, Color(1.0, 0.95, 0.82), ui.font_b)
	_spruch.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_spruch.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_spruch.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_spruch.add_theme_constant_override("outline_size", 9)
	_spruch.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	ui.place(_spruch, Control.PRESET_BOTTOM_LEFT, 24, -230, 750, -92)
	_hud.add_child(_spruch)
	var tl: Label = ui.lbl(17, Color(0.94, 0.88, 0.74), ui.font_i)
	tl.add_theme_constant_override("outline_size", 7)
	tl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	tl.text = "%s/%s/%s/%s: Ort wählen   ·   1, 2: durchsagen\n%s halten: kurbeln   ·   %s: alles AUS / an" % [taste("move_f"), taste("move_l"), taste("move_b"), taste("move_r"), taste("interact"), taste("jump")]
	ui.place(tl, Control.PRESET_BOTTOM_LEFT, 24, -76, 750, -20)
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud.add_child(tl)

func _hud_weg() -> void:
	if _hud and is_instance_valid(_hud):
		_hud.queue_free()
	_hud = null
	plan = null

func _melden(t: String, sec := 3.6) -> void:
	_spruch.text = t
	_spruch_t = sec

func _nachbarn(i: int, carrow := false) -> Array:
	var o: Array = []
	for w in WEGE:
		var j: int = w[1] if w[0] == i else (w[0] if w[1] == i else -1)
		if j >= 0 and not (carrow and j in TABU):
			o.append(j)
	return o

func _v(i: int) -> Vector2:
	return Vector2(ORT[i][1], ORT[i][2])

func _p(e: Dictionary) -> Vector2:
	return _v(e.at).lerp(_v(e.to), e.f)

# Dijkstra: nächster Schritt von a nach b
func _schritt(a: int, b: int, carrow: bool) -> int:
	if a == b:
		return a
	var d := { b: 0.0 }
	var offen := [b]
	while not offen.is_empty():
		var u: int = offen[0]
		for x in offen:
			if d[x] < d[u]:
				u = x
		offen.erase(u)
		for n in _nachbarn(u, false):
			if carrow and (n in TABU or nass.has(n)) and n != a:
				continue
			var k := 1.0
			if not carrow:
				k = 0.4 if nass.has(u) else (7.0 if dreck.has(u) else 1.0)
			var neu: float = d[u] + _v(u).distance_to(_v(n)) * k
			if not d.has(n) or neu < d[n] - 0.0001:
				d[n] = neu
				if not (n in offen):
					offen.append(n)
	var best := a
	var bw := INF
	for n in _nachbarn(a, carrow):
		if not d.has(n) or (carrow and nass.has(n)):
			continue
		var k2 := 1.0
		if not carrow:
			k2 = 0.4 if nass.has(n) else (7.0 if dreck.has(n) else 1.0)
		var w: float = d[n] + _v(a).distance_to(_v(n)) * k2
		if w < bw:
			bw = w
			best = n
	return best

func _durchsage(art: int, ort: int) -> bool:
	if not an or sag_t > 0.0:
		return false
	var kost := 30.0 if art == 1 else 24.0
	if akku < kost:
		_melden("(Zu wenig Strom. KURBELN!)", 1.6)
		g.audio.play("fail", -14.0)
		return false
	if ort == ZIEL:
		_melden("Filch: „Da ist gar kein Zimmer. Da WAR nie eins.“", 2.2)
		return false
	akku -= kost
	sendungen += 1
	sag_t = 1.3
	peil = minf(100.0, peil + (16.0 if art == 1 else 20.0))
	g.audio.play("schalter", -8.0, 1.2)
	g.filch.rig.talk = 1.6 if "talk" in g.filch.rig else 0.0
	var liste: Array = GEWISCHT if art == 1 else SCHMUTZ
	_melden("„%s“" % (String(liste[randi() % liste.size()]) % String(ORT[ort][0])), 4.2)
	if art == 1:
		dreck.erase(ort)
		nass[ort] = 11.0 * g.schwer(1.25, 0.85)
		for c in carr:
			if c.liegt <= 0.0 and _p(c).distance_to(_v(ort)) < 0.045:
				_rutsch(c)
	else:
		nass.erase(ort)
		dreck[ort] = 12.0
		if ort == ICH and not gepeilt:
			g.erfolge.gib("radio_eigentor", true)
	return true

func _rutsch(c: Dictionary) -> void:
	c.liegt = 5.5
	c.at = c.to if c.f > 0.5 else c.at
	c.to = c.at
	c.f = 0.0
	g.audio.play("quietsch", -6.0, 1.1)
	g.audio.play("clank", -8.0, 0.8)
	_melden("Irgendwo im Schloss: „AAAAH! Mein STEISSBEIN!“", 2.6)

func _nacht(nr: int) -> void:
	var ui: GameUI = g.ui
	var N: Array = NAECHTE[nr]
	await ui.show_card("Radio Besenkammer", N[0], ["Neun Uhr abends. Fünf Kinder wollen dorthin, wo kein Carrow hinkommt.", "Alecto Carrow hat jetzt ein Peilgerät.", "Heute sind es neun. Eins davon ist aus Slytherin."][nr], 3.2 if not schnell else 0.1)
	akku = 60.0
	peil = 0.0
	wahl = 6
	nass = {}
	dreck = {}
	kinder = []
	gepeilt = false
	sag_t = 0.0
	_aufstellen()
	_licht_an(true)
	for i in String(N[1]).length():
		kinder.append({ "haus": N[1][i], "at": -1, "to": -1, "f": 0.0, "zt": 0.0, "da": false, "weg": false, "t0": 3.0 + i * float(N[3]), "geguckt": false })
	carr = [{ "nm": "Amycus", "at": 6, "to": 6, "f": 0.0, "liegt": 0.0, "prev": -1, "pause": 1.0 }]
	if N[2]:
		carr.append({ "nm": "Alecto", "at": 3, "to": 3, "f": 0.0, "liegt": 0.0, "prev": -1, "pause": 1.0 })
	g.cine_begin()
	_tischblick()
	ui.letterbox(false, 0.1)
	await ui.fade(0.0, 0.5)
	if nr == 0:
		await _sag([["filch", "Äh. Hallo. Hier ist … hier spricht … der HAUSMEISTER."], ["erzaehler", "Sein Putzplan hängt an der Wand. Mrs. Norris hört Schritte durch drei Stockwerke und legt die Pfote drauf."],
			["erzaehler", "Wo FRISCH GEWISCHT ist, geht kein Carrow hin, und die Kinder wissen: Da ist frei. Wo SCHMUTZ ist, rennt ein Carrow sofort hin."], ["erzaehler", "Und wenn schon einer mitten im frisch Gewischten STEHT … nun ja. Bohnerwachs."]])
	elif nr == 1:
		await _sag([["mcgonagall", "Sie peilen, Mr. Filch. Jede Durchsage bringt Alecto näher. Wenn sie vor der Tür steht: ALLES AUS. Licht, Strom, Atem."], ["filch", "Und wenn sie reinkommt?"], ["mcgonagall", "Dann sind Sie ein Hausmeister in einer Besenkammer. Das ist die beste Tarnung, die ich je gesehen habe."]])
	else:
		await _sag([["neville", "(leise, durch die Tür) Mr. Filch? Heute kommen neun. Eins ist aus Slytherin."], ["filch", "Aus SLYTHERIN?"], ["neville", "Sie hat Alecto widersprochen."], ["filch", "… Tropft sie?"], ["neville", "Wie bitte?"], ["filch", "Ob sie auf meinen Boden TROPFT! Nein? Dann soll sie kommen."]])
	_hud_an(N[0])
	g.control_lock = false
	uhr = 0.0
	_alt = { "f": true, "b": true, "l": true, "r": true, "sp": true }
	_rausch_an()
	var schluss := 0.0
	while schluss < 1.4:
		var dt := await _bild()
		if dt <= 0.0:
			continue
		_eingabe(dt)
		if auto:
			_auto(dt)
		_ablauf(dt, nr)
		if peil >= 100.0 and carr.size() > 1 and not gepeilt:
			gepeilt = true
			g.audio.play("alert", -8.0)
			_melden("Alecto hat das Signal! Sie kommt HIERHER! Gleich ALLES AUS!  [%s]" % taste("jump"), 4.0)
		_spruch_t -= dt
		if _spruch_t <= 0.0:
			_spruch.text = ""
		var offen := 0
		for k in kinder:
			if not k.da and not k.weg:
				offen += 1
		if offen == 0:
			schluss += dt
		_akku_b.value = akku
		_peil_b.value = peil
		g.ui.balken_farbe(_peil_b, Color(0.90, 0.30, 0.18) if not gepeilt or fmod(uhr, 0.4) > 0.2 else Color(1.0, 0.9, 0.3))
		_zeile.text = "Noch unterwegs: %d   ·   in Sicherheit: %d%s" % [offen, kinder.filter(func(k): return k.da).size(), "" if an else "   ·   AUS"]
		_k1.modulate.a = 1.0 if an and akku >= 30.0 else 0.4
		_k2.modulate.a = 1.0 if an and akku >= 24.0 else 0.4
	_rausch_aus()
	g.filch.rig.tinker = false
	var da: int = kinder.filter(func(k): return k.da).size()
	heim += da
	weg += kinder.size() - da
	if da == kinder.size():
		g.audio.play("success", -6.0)
	await _warte(0.4)
	g.control_lock = true
	await ui.fade(1.0, 0.4)
	_hud_weg()
	_licht_an(true)
	g.cine_end()

func _rausch_an() -> void:
	_rauschen = AudioStreamPlayer.new()
	var st: AudioStreamWAV = load("res://audio/regen.wav").duplicate()
	st.loop_mode = AudioStreamWAV.LOOP_FORWARD
	st.loop_end = int(st.get_length() * st.mix_rate)
	_rauschen.stream = st
	_rauschen.bus = "Effekte"
	_rauschen.volume_db = -34.0
	_rauschen.pitch_scale = 1.7
	g.lnode(_rauschen)
	_rauschen.play()

func _rausch_aus() -> void:
	if _rauschen and is_instance_valid(_rauschen):
		_rauschen.queue_free()
	_rauschen = null

func _flanke(k: String, v: bool) -> bool:
	var neu: bool = v and not _alt.get(k, false)
	_alt[k] = v
	return neu

func _eingabe(dt: float) -> void:
	sag_t = maxf(0.0, sag_t - dt)
	for e in [["f", "move_f", Vector2(0, -1)], ["b", "move_b", Vector2(0, 1)], ["l", "move_l", Vector2(-1, 0)], ["r", "move_r", Vector2(1, 0)]]:
		if _flanke(e[0], Input.is_action_pressed(e[1])):
			_waehle(e[2])
	if _flanke("1", Input.is_physical_key_pressed(KEY_1) or Input.is_physical_key_pressed(KEY_KP_1)):
		_durchsage(1, wahl)
	if _flanke("2", Input.is_physical_key_pressed(KEY_2) or Input.is_physical_key_pressed(KEY_KP_2)):
		_durchsage(2, wahl)
	if _flanke("sp", Input.is_action_pressed("jump")):
		_schalten()
	var kurbeln: bool = an and (Input.is_action_pressed("interact") or (auto and akku < 75.0))
	g.filch.rig.tinker = kurbeln
	if kurbeln:
		akku = minf(100.0, akku + 17.0 * dt)
		peil = minf(100.0, peil + 2.0 * dt)
		_kurbel.rotation.x += dt * 9.0
		if fmod(uhr, 0.55) < dt:
			g.audio.play("seilzug", -24.0, 1.7)
	if an:
		_zeiger.position.x = sin(uhr * 0.7) * 0.05 + (sin(uhr * 21.0) * 0.012 if sag_t > 0.0 else 0.0)
		_rot.light_energy = 1.5 + (sin(uhr * 17.0) * 0.5 if sag_t > 0.0 else 0.0)

func _schalten() -> void:
	_licht_an(not an)
	g.audio.play("schalter", -4.0, 1.0 if an else 0.8)
	if _rauschen:
		_rauschen.volume_db = -34.0 if an else -80.0
	if not an:
		_melden("(Dunkel. Nicht atmen.)", 1.8)

# nächster Ort in dieser Richtung
func _waehle(d: Vector2) -> void:
	var best := -1
	var bw := INF
	for i in ORT.size():
		if i == wahl:
			continue
		var x := _v(i) - _v(wahl)
		var vor := x.dot(d)
		if vor <= 0.04:
			continue
		var w := vor + absf(x.dot(d.orthogonal())) * 1.9
		if w < bw:
			bw = w
			best = i
	if best >= 0:
		wahl = best
		g.audio.play("click", -18.0, 1.3)

func _ablauf(dt: float, nr: int) -> void:
	for d in [nass, dreck]:
		for k in d.keys():
			d[k] -= dt
			if d[k] <= 0.0:
				d.erase(k)
	peil = maxf(0.0, peil - dt * (4.5 if an else 15.0)) if not gepeilt else peil
	# Carrows
	for c in carr:
		if c.liegt > 0.0:
			c.liegt -= dt
			continue
		var tempo: float = (0.070 + nr * 0.005) * g.schwer(0.85, 1.12)
		if gepeilt and c.nm == "Alecto":
			tempo *= 1.25
		if c.at != c.to:
			c.f += tempo * dt / maxf(0.02, _v(c.at).distance_to(_v(c.to)))
			if c.f >= 1.0:
				c.prev = c.at
				c.at = c.to
				c.f = 0.0
				c.pause = randf_range(0.2, 0.9)
				if nass.has(c.at):
					_rutsch(c)
				elif c.at == ICH:
					c.pause = 3.4
			continue
		if c.at == ICH and c.pause > 0.0:
			_vor_der_tuer(c, dt)
		c.pause -= dt
		if c.pause > 0.0:
			continue
		if c.at == ICH and c.nm == "Alecto" and gepeilt:
			gepeilt = false
			peil = 25.0
			_melden("(Schritte. Sie geht weiter.)", 2.4)
		var z := _carrow_ziel(c)
		if z != c.at:
			c.to = z
	# Kinder
	for k in kinder:
		if k.da or k.weg:
			continue
		if k.at < 0:
			if uhr >= k.t0 and not (k.haus == "s" and carr.any(func(c): return _p(c).distance_to(_v(1)) < 0.2)):
				k.at = START[k.haus]
				k.to = k.at
			else:
				continue
		if k.zt > 0.0:
			k.zt -= dt
		elif k.at != k.to:
			k.f += 0.072 * dt / maxf(0.02, _v(k.at).distance_to(_v(k.to)))
			if k.f >= 1.0:
				k.at = k.to
				k.f = 0.0
				k.geguckt = false
				if k.at == ZIEL:
					k.da = true
					g.audio.play("pickup", -10.0, 1.2)
					continue
		if k.at == k.to and k.zt <= 0.0:
			var z2 := _schritt(k.at, ZIEL, false)
			var gefahr: bool = carr.any(func(c): return c.liegt <= 0.0 and (_p(c).distance_to(_v(z2)) < 0.12 or _v(c.to).distance_to(_v(z2)) < 0.01))
			if gefahr and not k.geguckt and not nass.has(z2) and randf() < 0.55:
				k.geguckt = true
				k.zt = randf_range(1.6, 2.8)
			else:
				k.geguckt = true
				k.to = z2
		for c in carr:
			if c.liegt <= 0.0 and _p(c).distance_to(_p(k)) < 0.042:
				k.weg = true
				g.audio.play("fail", -5.0)
				_melden("%s: „ERWISCHT! Ab in den Kerker!“" % c.nm, 2.6)
				c.pause = 2.0
				break

func _carrow_ziel(c: Dictionary) -> int:
	if gepeilt and c.nm == "Alecto":
		return _schritt(c.at, ICH, true)
	var ziel := -1
	var bw := INF
	for d in dreck:
		var w := _p(c).distance_to(_v(d))
		if w < bw and not (d in TABU):
			bw = w
			ziel = d
	if ziel >= 0:
		return _schritt(c.at, ziel, true)
	var frei := _nachbarn(c.at, true).filter(func(n): return not nass.has(n))
	if frei.is_empty():
		return c.at
	# manchmal riecht er eins
	if randf() < 0.9 * g.schwer(0.6, 1.1):
		var nah := {}
		bw = 0.8
		for k in kinder:
			if k.at >= 0 and not k.da and not k.weg and _p(k).distance_to(_p(c)) < bw:
				bw = _p(k).distance_to(_p(c))
				nah = k
		if not nah.is_empty():          # er schneidet ihm den Weg ab
			var z: int = nah.to
			var v := _schritt(z, ZIEL, false)
			if not (v in TABU):
				z = v
			if z == c.at:
				c.pause = 0.5
				return c.at
			if not (z in TABU):
				return _schritt(c.at, z, true)
	if frei.size() > 1:
		frei.erase(c.prev)
	return frei[randi() % frei.size()]

func _vor_der_tuer(c: Dictionary, dt: float) -> void:
	if fmod(c.pause, 0.8) < dt:
		g.audio.play("step%d" % (randi() % 4), -8.0, 0.8)
	if an and c.pause < 2.2 and (sag_t > 0.0 or g.filch.rig.tinker or gepeilt):
		c.pause = 0.0
		enttarnt += 1
		gepeilt = false
		peil = 0.0
		akku = 0.0
		g.audio.play("alert", -4.0)
		_licht_an(false)
		_melden("%s reißt die Tür auf! „WER SPRICHT DA?“ – „Ich! Mit der KATZE!“ Vor Schreck ist der Strom weg." % c.nm, 5.0)

func _auto(dt: float) -> void:
	if randf() < fehler * 0.5:
		return
	var tuer: bool = carr.any(func(c): return _p(c).distance_to(_v(ICH)) < 0.10 and c.liegt <= 0.0 and (c.at == ICH or c.to == ICH))
	if tuer == an:
		_schalten()
	if not an or sag_t > 0.0 or akku < 34.0:
		return
	for c in carr:
		if c.liegt > 0.0:
			continue
		for k in kinder:
			if k.at < 0 or k.da or k.weg or _p(c).distance_to(_p(k)) > 0.24:
				continue
			if c.at == c.to and not nass.has(c.at):
				_durchsage(1, c.at)
			elif c.at != c.to and c.f > 0.80 and not nass.has(c.to):
				_durchsage(1, c.to)
			elif dreck.is_empty() and randf() < dt * 3.0 and peil < 70.0:
				var best := 4
				for i in [1, 3, 4, 5, 7]:
					if _v(i).distance_to(_p(k)) > _v(best).distance_to(_p(k)):
						best = i
				_durchsage(2, best)
			return

# ---------------------------------------------------------------- Zwischen den Sendungen
func _danach(nr: int) -> void:
	var ui: GameUI = g.ui
	var alle: bool = kinder.all(func(k): return k.da)
	g.cine_begin()
	_aufstellen()
	g.filch.yaw = 0.4
	if nr == 0:
		g.cine_shot(_w(Vector3(151.2, 1.55, -17.0)), _w(Vector3(152.8, 1.3, -18.9)), 40.0)
		await ui.fade(0.0, 0.4)
		await _sag([["erzaehler", "Am nächsten Morgen lag ein Zettel unter der Tür."], ["erzaehler", "‚Sehr geehrtes Radio! Bitte sagen Sie öfter, wo es nass ist. Außerdem hat mir der Teil mit der Rohrreinigung gefallen. Hufflepuff, 2. Klasse.‘"], ["filch", "Fanpost, Mrs. Norris. Wir haben FANPOST."]])
		var c: int = await g.choose("Das Programm braucht einen Inhalt, falls gerade niemand flieht.", ["„Der Putztipp der Woche: ESSIG.“", "„Hausmeister Filch liest aus der Hausordnung.“", "„Wunschkonzert: Mrs. Norris singt.“"], "Was sendet Radio Besenkammer?", false)
		g.control_lock = true
		match c:
			0: await _sag([["erzaehler", "‚Der Putztipp der Woche‘ war nach vierzehn Tagen die beliebteste Sendung im Schloss. In den Kerkern roch es überall nach Essig. Die Carrows bekamen davon Kopfschmerzen."]])
			1: await _sag([["erzaehler", "Er kam bis Regel 212 (‚Das Mitführen eines Fisches‘). Neun Kinder schliefen dabei zum ersten Mal seit September ein und durch."]])
			_: await _sag([["erzaehler", "Es war kein schönes Lied. Aber am Ende sangen drei Türme mit."]])
	elif nr == 1:
		var fl := _mensch("flitwick", "g_flitwick", Vector3(153.6, 0, -17.4), -2.6, "Professor Flitwick")
		fl.rig.idle_type = "talk"
		g.cine_shot(_w(Vector3(151.3, 1.5, -16.5)), _w(Vector3(153.2, 1.0, -18.1)), 46.0)
		await ui.fade(0.0, 0.4)
		await _sag([["flitwick", "Ich wollte nur sagen: Der Empfang im Ravenclaw-Turm ist HERVORRAGEND."], ["filch", "Sie hören das AUCH?"], ["flitwick", "Alle hören das, Argus. Die Hauselfen haben den Abwasch auf neun Uhr verlegt."],
			["flitwick", "Seltsam nur: Alectos Peilgerät. Es zeigt seit gestern immer ins Lehrerklo. Irgendjemand muss daran gedreht haben."], ["filch", "Waren SIE das?"], ["flitwick", "Nein. Ich dachte, SIE."]])
		fl.queue_free()
		leute.erase("flitwick")
	else:
		g.cine_shot(_w(Vector3(151.35, 1.5, -18.35)), _w(Vector3(152.9, 1.3, -18.7)), 36.0)
		await ui.fade(0.0, 0.4)
		await _sag([["erzaehler", ("Neun Kinder. Neun Paar Schuhe vor einer Wand, die gar keine Tür hat. Alle abgetreten." if alle else "Nicht alle kamen an. Filch strich ihre Namen nicht aus. Er schrieb ‚später‘ daneben.")], ["filch", "Und jetzt der Wetterbericht: Draußen Regen. Drinnen TROCKEN. So soll das sein. Gute Nacht."],
			["erzaehler", "Er wartete, wie jeden Abend, einen Moment. Als ob jemand antworten könnte."]])
	await ui.fade(1.0, 0.4)
	g.cine_end()

# ---------------------------------------------------------------- Durchsuchung
func _durchsuchung() -> void:
	var ui: GameUI = g.ui
	await ui.show_card("April 1998", "Durchsuchung", "Die Carrows kontrollieren jede Kammer. Diese hier ist die nächste.", 3.0 if not schnell else 0.1)
	_licht_an(true)
	g.place_actor(g.filch, _w(Vector3(152.6, 0.03, -17.6)), PI)
	g.place_actor(g.cat, _w(Vector3(153.9, 0.02, -16.6)), PI)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	ui.show_hud(true)
	_tafel("[b]Tarnen![/b]\nSie sind schon im Gang. Mach aus einem Radiosender eine Besenkammer. Schnell!")
	await ui.fade(0.0, 0.4)
	g.control_lock = false
	var fertig := {}
	var orte := { "sender": Vector3(152.25, 1.0, -19.3), "mikro": Vector3(153.0, 1.0, -19.2), "antenne": Vector3(151.0, 1.6, -19.6), "rotlicht": Vector3(153.55, 1.0, -19.3), "plan": Vector3(151.35, 1.5, -19.8), "post": Vector3(151.7, 1.0, -19.25) }
	for e in FUND:
		var k: String = e[0]
		_it({ "pos": _w(orte[k]), "r": 1.25, "immer": true, "label": e[1], "hold": e[3], "cond": func(): return not fertig.has(k), "on_done": func(): _tarnen(k, e[2], fertig) })
	var rest: float = 30.0 * g.schwer(1.35, 0.8)
	var ganz := rest
	uhr = 0.0
	var schritt := 0.0
	while rest > 0.0 and fertig.size() < FUND.size():
		var dt := await _bild()
		if dt <= 0.0:
			continue
		rest -= dt
		schritt -= dt
		if schritt <= 0.0:
			schritt = lerpf(0.45, 1.1, rest / ganz)
			g.audio.play("step%d" % (randi() % 4), lerpf(-6.0, -24.0, rest / ganz), 0.7)
		ui.set_bonus("urlaub")
		_tafel("[b]Tarnen![/b]   %d von %d\nDie Schritte sind %s." % [fertig.size(), FUND.size(), "noch im Treppenhaus" if rest > 20.0 else ("im Gang" if rest > 8.0 else "VOR DER TÜR")])
		if auto and fmod(uhr, 3.0) < dt and randf() > fehler:
			for e in FUND:
				if not fertig.has(e[0]):
					_tarnen(e[0], e[2], fertig)
					break
	for x in its.duplicate():
		_weg(x)
	g.control_lock = true
	ui.show_hud(false)
	_tafel("")
	pk["Tarnung"] = int(round(fertig.size() * 15.0 / FUND.size()))
	# Kontrolle
	g.audio.play("clank", -2.0, 0.7)
	g.cine_begin()
	var am := _mensch("amycus", "c_amycus", Vector3(153.55, 0, -17.0), -2.5, "Amycus Carrow")
	var al := _mensch("alecto", "c_alecto", Vector3(154.15, 0, -16.75), -2.4, "Alecto Carrow")
	am.rig.idle_type = "look"
	al.rig.idle_type = "arms"
	g.place_actor(g.filch, _w(Vector3(151.85, 0.03, -17.35)), 1.33)
	g.place_actor(g.cat, _w(Vector3(152.45, 0.02, -17.75)), 1.0)
	g.cine_shot(_w(Vector3(152.7, 1.62, -19.65)), _w(Vector3(153.0, 1.28, -17.0)), 60.0)
	await _sag([["amycus", "KONTROLLE! Keiner bewegt sich! Auch die Katze!"], ["norris", "Fffff."], ["alecto", "Irgendwer in diesem Schloss redet jeden Abend dummes Zeug über Bodenpflege, Filch."], ["filch", "Das ist kein … ich meine: SCHLIMM. Ganz schlimm. Wer macht so was."]])
	var gut := 0
	for f in FRAGEN:
		var getarnt: bool = fertig.has(f[2])
		g.cine_shot(_w(Vector3(152.5, 1.58, -18.7) if f[0] == "amycus" else Vector3(153.85, 1.5, -18.7)), _w(Vector3(153.55, 1.45, -17.0) if f[0] == "amycus" else Vector3(154.15, 1.38, -16.75)), 36.0)
		await _sag([[f[0], f[1]]])
		var reih := [0, 1, 2]
		reih.shuffle()
		var c: int
		if auto:
			c = reih.find(0) if randf() > fehler else randi() % 3
			await _warte(0.2)
		else:
			c = await g.choose("%s zeigt mit dem Finger." % ("Amycus" if f[0] == "amycus" else "Alecto"), reih.map(func(i): return f[3][i]), "Gut getarnt. Das macht es leichter." if getarnt else "Es steht ganz offen da. Es LEUCHTET.", false)
			g.control_lock = true
		var w: int = reih[clampi(c, 0, 2)]
		var p: int = f[5][w]
		gut += p + (2 if getarnt and p > 0 else 0)
		await _sag([["filch", f[3][w].trim_prefix("„").trim_suffix("“")], [f[0], f[4][w]]])
	pk["Ausreden"] = gut
	g.cine_shot(_w(Vector3(152.7, 1.62, -19.65)), _w(Vector3(153.0, 1.28, -17.0)), 60.0)
	if gut >= 9:
		await _sag([["alecto", "Hier ist nichts. Nur ein alter Mann, eine Katze und Socken."], ["filch", "Und Essig."], ["amycus", "Und Käse. Leider ohne Käse."]])
	else:
		await _sag([["alecto", "Das ist ein RADIOSENDER, Amycus. Das ist ganz eindeutig ein …"], ["snape", "Was geht hier vor."]])
		var sn := _mensch("snape", "g_snape", Vector3(153.0, 0, -16.35), PI, "Direktor Snape")
		sn.rig.idle_type = "arms"
		await _sag([["alecto", "Direktor! Er FUNKT! Er hat DRAHT!"], ["snape", "Mr. Filch ist ein Squib. Er könnte nicht einmal mit einer Glocke läuten. Wollen Sie im Protokoll stehen haben, dass Sie sieben Monate lang von einem BESEN zum Narren gehalten wurden?"], ["amycus", "… Nö."], ["snape", "Dann wischen Sie sich die Füße ab und gehen Sie."]])
	await ui.fade(1.0, 0.5)
	for k in ["amycus", "alecto", "snape"]:
		if leute.has(k):
			leute[k].queue_free()
			leute.erase(k)
	g.cine_end()

func _tarnen(k: String, text: String, fertig: Dictionary) -> void:
	if fertig.has(k):
		return
	fertig[k] = true
	g.audio.play("paper", -6.0)
	g.ui.toast(text, 2.4)
	var n: Node3D = tarn[k]
	match k:
		"mikro":
			n.rotation = Vector3(PI, 0.5, 0)
			n.global_position = _w(Vector3(151.0, 0.44, -16.35))
		"plan", "post":
			n.visible = false
		"rotlicht":
			_rot.light_energy = 0.4
			n.add_child(HdProps.make("Speise_Brot", Vector3(0.24, 0.0, 0.05), 0.4, { "scale": 0.5 }))
		"antenne":
			for i in 7:
				var kk := (i + 1) / 8.0
				var s := HdProps.make("Socke", Vector3(lerpf(150.6, 154.6, kk), 2.08 - sin(kk * PI) * 0.16, -19.86), 0.0)
				s.rotation = Vector3(PI / 2, 0, 0.2 * sin(i * 3.0))
				_antenne.add_child(s)
				_antenne.add_child(HdProps.make("Klammer", Vector3(lerpf(150.6, 154.6, kk), 2.135 - sin(kk * PI) * 0.16, -19.86), 0.0))
		"sender":
			_rausch_aus()
			var tuch := MeshInstance3D.new()
			tuch.mesh = HdMat.box(Vector3(0.96, 0.60, 0.46), 0.09)
			tuch.material_override = HdProps.material("Tuch_Blau")
			n.add_child(tuch)
			tuch.position = Vector3(0.04, 0.32, 0.03)
			n.add_child(HdProps.make("Speise_Brot", Vector3(-0.1, 0.62, 0.0), 0.3, { "scale": 0.6 }))

# ---------------------------------------------------------------- Die letzte Sendung
func _letzte() -> void:
	var ui: GameUI = g.ui
	await ui.show_card("1. Mai 1998", "Die letzte Sendung", "Kurz vor Mitternacht.", 3.0 if not schnell else 0.1)
	for d in dinge:
		if is_instance_valid(d):
			d.queue_free()
	dinge.clear()
	_aufbau()
	_licht_an(true)
	_aufstellen()
	g.cine_begin()
	g.cine_shot(_w(Vector3(151.0, 1.6, -17.3)), _w(Vector3(152.8, 1.25, -19.1)), 42.0)
	await ui.fade(0.0, 0.8)
	await _sag([["filch", "Hier spricht der Hausmeister."], ["filch", "Man sagt, heute Nacht wird’s … dreckig. Richtig dreckig. Ich hab schon Schlachten gesehen. Danach liegt immer was rum."]])
	var c: int = await g.choose("Es ist sehr still im Gerät. Alle hören zu.", ["„Geht nach Hause, Kinder. Den Boden mach ich.“", "„Wer bleibt, tritt sich die Füße ab. Das gilt auch für Todesser.“", "„Ich hab euch gehasst. Jeden. Kommt gefälligst HEIL zurück.“"], "Der letzte Satz von Radio Besenkammer.", false)
	g.control_lock = true
	await _sag([["filch", ["Geht nach Hause, Kinder. Den Boden mach ich.", "Wer bleibt, tritt sich die Füße ab. Das gilt AUCH für Todesser.", "Ich hab euch gehasst. Jeden Einzelnen. Kommt gefälligst HEIL zurück. Sonst hab ich ja keinen."][clampi(c, 0, 2)]]])
	await ui.fade(1.0, 0.5)
	# Lehrerzimmer
	var rd := _ding(HdProps.make("Dampfradio", Vector3.ZERO, -PI / 2 + 0.3), _w(Vector3(67.4, 0.775, -5.7)))
	var mg := _mensch("mcgonagall", "g_mcgonagall", Vector3(66.35, 0, -4.1), 2.2, "Professor McGonagall")
	var fl := _mensch("flitwick", "g_flitwick", Vector3(68.45, 0, -4.3), -2.3, "Professor Flitwick")
	mg.rig.idle_type = "listen"
	fl.rig.idle_type = "listen"
	g.cine_shot(_w(Vector3(64.7, 1.75, -7.6)), _w(Vector3(67.6, 1.05, -4.8)), 46.0)
	await ui.fade(0.0, 0.6)
	await _sag([["flitwick", "Er hat gar nicht gesagt, wo gewischt ist."], ["mcgonagall", "Nein, Filius. Heute ist überall gewischt."]])
	await ui.fade(1.0, 0.4)
	rd.queue_free()
	dinge.erase(rd)
	# Büro des Direktors
	var R: Rect2 = Annex.ROOMS.schulleiter.r
	var m := Vector3(R.get_center().x, 0, R.get_center().y)
	var hm: Npc = annex.headmaster
	var hp := Vector3(m.x, 0, m.z - 2.0)
	if hm and is_instance_valid(hm):
		hp = hm.global_position - Vector3.UP * Y0
		hm.visible = false
	var sn := _mensch("snape", "g_snape", hp, hm.yaw if hm else 0.0, "Direktor Snape")
	if hm:
		sn.global_position = hm.global_position
		sn.rig.sit = hm.rig.sit
		if "seat_h" in hm.rig:
			sn.rig.seat_h = hm.rig.seat_h
	sn.rig.idle_type = "listen"
	var vor := Vector3(sin(sn.yaw), 0, cos(sn.yaw))
	var seit := Vector3(vor.z, 0, -vor.x)
	var rd2 := _ding(HdProps.make("Dampfradio", Vector3.ZERO, sn.yaw + PI - 0.5), _w(hp + vor * 0.95 - seit * 0.80 + Vector3.UP * _tischhoehe(hp + vor * 0.95 - seit * 0.80)))
	g.cine_shot(_w(hp + vor * 3.1 + seit * 1.5 + Vector3.UP * 1.75), _w(hp + Vector3.UP * 1.05), 38.0)
	await ui.fade(0.0, 0.8)
	await _warte(1.6)
	await _sag([["erzaehler", "Ganz oben im Schloss saß einer allein und hatte alle Sendungen gehört. Jede einzelne."], ["erzaehler", "In seiner Schublade lag die kleine Nadel, die seit November in Alecto Carrows Peilgerät fehlte."], ["snape", "… Bohnerwachs."], ["erzaehler", "Dann drehte er den Knopf auf AUS, stand auf und ging nach unten."]])
	g.audio.play("schalter", -4.0, 0.8)
	await ui.fade(1.0, 0.9)
	rd2.queue_free()
	dinge.erase(rd2)
	if hm and is_instance_valid(hm):
		hm.visible = true
	_licht_an(false)
	_lampe.light_energy = 1.2
	g.filch.yaw = 0.4
	g.cine_shot(_w(Vector3(151.35, 1.35, -17.2)), _w(Vector3(152.7, 1.2, -18.8)), 38.0)
	await ui.show_card("Vier Tage später", "Besenkammer", "Das Schloss ist zur Hälfte Schutt. Sein Boden auch.", 3.0 if not schnell else 0.1)
	await ui.fade(0.0, 0.8)
	await _sag([["filch", "Hier … spricht der Hausmeister. Es ist jetzt neun. Falls noch einer zuhört."], ["erzaehler", "Es rauschte. Dann knackte es. Und dann merkte Filch, dass das Radio die ganze Zeit einen zweiten Schalter gehabt hatte."], ["funk", "‚Hier ist der Gryffindor-Turm! Bei uns ist es NASS!‘"], ["funk", "‚Hufflepuff-Keller! Wir haben schon GEFEGT!‘"], ["funk", "‚Slytherin. … Ich tropfe übrigens nicht.‘"],
		["norris", "Prrrrr."], ["filch", "… Funkdisziplin! EINER nach dem anderen! IHR SAUBANDE!"]])
	await _warte(1.0)
	await ui.fade(1.0, 0.9)
	g.cine_end()

func _tischhoehe(p: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(_w(p + Vector3.UP * 1.6), _w(p))
	var t: Dictionary = g.get_world_3d().direct_space_state.intersect_ray(q) if g is Node3D else {}
	return clampf(t.position.y - Y0, 0.0, 1.3) if t.has("position") else 0.8

# ---------------------------------------------------------------- Zeugnis
func punkte() -> int:
	var ges := heim + weg
	pk["Nächte"] = maxi(0, int(round(70.0 * heim / maxf(1.0, ges))) - enttarnt * 4)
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
	g.erfolge.gib("radio", true)
	if p >= 85:
		g.erfolge.gib("radio_punkte", true)
	if weg == 0 and heim >= 21:
		g.erfolge.gib("radio_alle", true)
	if enttarnt == 0 and heim + weg >= 21 and sendungen >= 12:
		g.erfolge.gib("radio_still", true)
	var pd: Dictionary = g._progress()
	var best := maxi(p, int(pd.get("radio", 0)))
	pd["radio"] = best
	g._store_progress(pd)
	Tagesheft.melden(g, "radio", p)
	if g.dev_mode != "":
		print("DEV: Radio %d Punkte %s, heim %d, erwischt %d, enttarnt %d, Durchsagen %d" % [p, pk, heim, weg, enttarnt, sendungen])
	var info := ""
	for k in pk:
		info += "%s: [b]%d[/b]   " % [k, pk[k]]
	info += "\n\n%d von %d Kindern kamen an.\nHörerpost: [i]„%s“[/i]\nBeste Sendezeit bisher: %d von 100" % [heim, heim + weg, ["Bitte weniger Fußpilz. Anonym.", "Ich höre es nur wegen der Katze. F. F.", "Der Essig-Tipp hat mein Leben verändert. H. S.", "Unerträglich. Bitte senden Sie weiter. M. M."][clampi(int(p / 25.0), 0, 3)], best]
	if g.dev_mode == "":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	ui.fade(0.0, 0.3)
	var c: int = await g.choose("Radio Besenkammer: %d von 100" % p, ["Noch ein Winter", "Hauptmenü"], info, false)
	g.control_lock = true
	am_ende = false
	if c == 1:
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
	await ui.fade(1.0, 0.3)
	_raeumen()
