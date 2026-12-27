# „Streik!“ (Bonusgeschichte, Februar 1995): Für das Trimagische Turnier sind tausend Galleonen da, für Essig keine. Filch legt den Mopp nieder.
#   Ablauf: Schild malen → Streikposten vor dem Portal (Pfeife, Suppe, Flugblatt) → durch den dreckigen Korridor, OHNE zu putzen
#   (Augen zu hilft) → Tarifverhandlung mit Dumbledore (im richtigen Moment Ja sagen) → der erste Arbeitstag danach.
class_name Streik
extends Neuer

const TONNE := Vector3(3.9, 0, -15.2)
const TOPF := Vector3(4.9, 0, -12.9)
const PORTAL := -19.4
const SPUR := [-2.3, 0.0, 2.3]
const ZEILE := ["KEIN ESSIG,\nKEIN FILCH!", "HEUTE KEIN MOPP,\nMORGEN KEIN MOPP,\nIHR WERDET SEHEN", "ALLE RÄDER STEHEN STILL,\nWENN MEIN STARKER\nMOPP ES WILL"]
const PFEIFE := 0
const SUPPE := 1
const BLATT := 2
const MITTEL := ["Trillerpfeife", "Heiße Suppe", "Flugblatt"]
# Wer kommt: [Figur, Name, Mittel, Sprüche beim Kommen, Antwort bei Erfolg, Größe des Kopfes für die Blase]
const KOMMT := [
	["n_tilly", "Tilly Butterblum", PFEIFE, ["Rutschbahn in der Halle! WETTRENNEN!", "Er putzt nicht! Wir dürfen ALLES!"], "AAH! Meine Ohren!"],
	["n_oskar", "Oskar Kesselflick", PFEIFE, ["Schneeballschlacht! Aber DRINNEN!", "Ich hab Matsch an BEIDEN Schuhen!"], "Er hat eine PFEIFE! Lauft!"],
	["s3", "Theo Quirl", PFEIFE, ["Ich roll einen Schneemann in die Halle!", "Letzter an der Treppe ist ein Knallrümpfiger!"], "Schon gut! Schon GUT!"],
	["s6", "Ada Pfiff", PFEIFE, ["Drinnen kleben wir Kaugummi an die Decke!", "Platz da! Schlittenfahrt durch den Korridor!"], "Ist ja gut! Der pfeift lauter als ich!"],
	["g_flitwick", "Professor Flitwick", SUPPE, ["Brrr. Ich wollte nur … ganz kurz … Ratzeputz sagen.", "Ist das KALT. Ein kleiner Putzzauber, dann bin ich weg."], "Oh! Mit Graupen! Ich habe nichts gesehen."],
	["g_mcgonagall", "Professor McGonagall", SUPPE, ["Ich friere, Mr. Filch. Und jemand muss diese Halle wischen.", "Meine Finger sind Eis. Lassen Sie mich an den Eimer."], "… Solidarität hat einen angenehmen Geruch."],
	["g_trelawney", "Professor Trelawney", SUPPE, ["Ich sehe … einen Teller … ich ZITTERE …", "Das Universum friert. Und will Staub wischen."], "Ich habe es VORHERGESEHEN! Mit Möhren!"],
	["g_hagrid", "Hagrid", SUPPE, ["Saukalt, was? Ich feg nur eben mal durch.", "Hab Hunger, Argus. Und 'n Besen dabei."], "Is' da Fleisch drin? Bin dabei!"],
	["g_dobby", "Dobby", BLATT, ["Dobby putzt GERN, Sir! Dobby putzt SOFORT!", "Dobby hat acht Eimer mitgebracht, Sir!"], "TARIF, Sir? Was für ein SCHÖNES Wort, Sir!"],
	["g_koch", "Küchenelf", BLATT, ["Hauselfen putzen UMSONST, Sir!", "Hauselfen brauchen keinen Lohn, Sir!"], "BEZAHLT werden? Hiiilfe! Zurück in die Küche!"],
	["g_winky", "Winky", BLATT, ["Winky wischt! Winky ist eine GUTE Elfe!", "Winky macht das heimlich, hicks!"], "Da steht PAUSE drauf! Winky wird ganz schwindlig!"],
	["percy", "Percy Weasley", BLATT, ["Laut Paragraf 4 darf JEDER einen Mopp führen.", "Das Ministerium sieht keinen Streik vor. Steht nirgends."], "Mit FUSSNOTEN? Das muss ich sofort lesen!"],
]
const FALSCH := {
	PFEIFE: ["Was? Ich hör nichts, ich hab Ohrenschützer.", "Schöner Ton. Darf ich jetzt durch?"],
	SUPPE: ["Danke, hab schon gegessen!", "Suppe? Igitt! Weg da!"],
	BLATT: ["Lesen? ICH? In der Freizeit?", "Bei der Kälte les ich gar nichts."],
}
# Verhandlung: Titel, Filchs Eröffnung, sechs Angebote (0 … 5), Schlusswort bei gutem und bei schlechtem Ergebnis
const PUNKTE := [
	["Essig", "Punkt eins. ESSIG. Der Turnierdrache kriegt ein eigenes Zelt, und ich krieg keinen ESSIG!",
		["keinen Tropfen", "ein Fläschchen", "einen Eimer im Monat", "ein Fass im Monat", "drei Fässer im Monat", "einen eigenen ESSIGBRUNNEN"], "Ein Brunnen … ein ganzer BRUNNEN …", "Das reicht nicht mal fürs Mädchenklo!"],
	["Lohn", "Punkt zwei. LOHN. Der Elf in der Küche verdient mehr als ich. Der ELF!",
		["einen warmen Händedruck", "zwei Knuts mehr", "einen Sickel mehr", "fünf Sickel mehr", "eine Galleone mehr", "genauso viel wie Dobby"], "So viel wie der Elf. Mutter wäre STOLZ.", "Davon kauf ich mir einen halben Knopf."],
	["Füße", "Punkt drei. FÜSSE. Alle. ABTRETEN. Schriftlich!",
		["einen freundlichen Aushang", "eine Fußmatte", "zwei Fußmatten", "Fußmatten, die schimpfen", "Hauspunkte fürs Abtreten", "Abtreten als PRÜFUNGSFACH"], "Prüfungsfach. Mit NOTEN. Ich muss mich setzen.", "Aushänge liest hier KEINER!"],
	["Mrs. Norris", "Punkt vier. Die Kollegin. Die arbeitet seit Jahren schwarz!",
		["dass sie bleiben darf", "ein Schälchen Milch", "Sahne am Sonntag", "Thunfisch am Freitag", "Thunfisch JEDEN Tag", "Thunfisch und den Titel „Stellvertretende Hausmeisterin“"], "Stellvertretende … Süße, hast du das GEHÖRT?", "Sie sagt, da kratzt sie lieber."],
	["Urlaub", "Punkt fünf. Urlaub. Ich weiß nicht, was das ist. Aber ich will es haben.",
		["sonntags, drei bis vier Uhr nachts", "einen halben Tag", "einen ganzen Tag", "drei Tage", "eine Woche am Meer", "eine Woche am Meer, und Peeves erfährt NICHT, wo"], "Er erfährt nicht, wo … Direktor, das ist zu viel.", "Nachts um drei. Da arbeite ich doch eh."],
]
const HARMLOS := ["Hm.", "Argus, Argus …", "Das ist viel verlangt.", "Die Kobolde werden weinen.", "Nun gut.", "Sie sind ein harter Mann.", "Das muss ich Minerva erklären.", "Fawkes, was meinst du?", "Ich notiere das.", "Bescheiden sind Sie nicht."]
const ABSCHWEIF := ["Das erinnert mich an meinen Bruder und eine ZIEGE …", "Habe ich Ihnen je von meinen Wollsocken erzählt?", "Als ich 1899 in Wien Walzer tanzte …", "Wussten Sie, dass Bienen tanzen?", "Zitronendrop?", "Ach, da fällt mir ein LIED ein …"]

var schild: Node3D
var schildtext := 0
var liste: Array = []              # Leute vor dem Portal
var kalt := 0.0
var kellen := 3
var gestoppt := 0
var durch := 0
var gesamt := 0
var gaeste := 0                    # sitzen schon an der Tonne
var reflex := 0.0
var geputzt := 0
var stufen: Array = []
var am_ende := false
var spaet := 0
var _b_a: ProgressBar
var _z: Label
var _alt := {}
var _ruf: Label                    # was der Nächste will, groß zum Mitlesen
var _dunkel: ColorRect
var _haufen: Array = []
var _vp: PanelContainer
var _vl := {}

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
	await g.make_portraits([["mcgonagall", "res://models/g_mcgonagall.glb", 0.08, 0.24], ["dumbledore", "res://models/g_dumbledore.glb", 0.08, 0.26], ["hermine", "res://models/g_hermine.glb", 0.08, 0.24]])
	while true:
		await _streik()

func _streik() -> void:
	_raeumen()
	pk = {}; uhr = 0.0; liste.clear(); kalt = 0.0; kellen = 3; gestoppt = 0; durch = 0; gesamt = 0; gaeste = 0; reflex = 0.0; geputzt = 0; stufen = []; _haufen.clear(); spaet = 0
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
	_lager()
	if nur == "" or "0" in nur:
		await _anlass()
	if nur == "" or "1" in nur:
		await _posten()
	if nur == "" or "2" in nur:
		await _dreck()
	if nur == "" or "3" in nur:
		await _verhandlung()
	if nur == "" or "4" in nur:
		await _danach()
	await _ende()

# ---------------------------------------------------------------- Das Streiklager vor dem Portal
func _lager() -> void:
	_ding(HdProps.make("Feuertonne", Vector3.ZERO, 0.4), TONNE)
	var f := Node3D.new()
	_ding(f, TONNE)
	HdProps.holzfeuer(f, Vector3(0, 0.80, 0), Vector2(0.17, 0.17), 0.55, 34)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.55, 0.22)
	l.light_energy = 2.4
	l.omni_range = 7.0
	l.position.y = 1.35
	f.add_child(l)
	_ding(HdProps.make("Suppentopf", Vector3.ZERO, 0.9), TOPF)
	_ding(HdProps.make("Hocker", Vector3.ZERO, 0.3), TONNE + Vector3(-1.05, 0, 0.55))
	_ding(HdProps.make("Flugblaetter", Vector3.ZERO, 0.4, { "scale": 1.25 }), TONNE + Vector3(-1.05, _hoehe("Hocker"), 0.55))
	var b := _ding(HdProps.make("Spruchband", Vector3.ZERO), Vector3(0, 4.35, -19.86))
	_auf_stoff(b, "HIER WIRD GESTREIKT", Vector3(0, -0.60, 0.13), 0.0052, 100)
	if schild == null or not is_instance_valid(schild):
		schild = _schild_neu()
	schild.visible = false

func _hoehe(nm: String) -> float:
	var b: AABB = HdProps.mesh(nm).get_aabb()
	return b.position.y + b.size.y

func _auf_stoff(o: Node3D, t: String, p: Vector3, px: float, gr: int, breit := 0.0) -> Label3D:
	var l := Label3D.new()
	l.text = t
	l.font = load("res://fonts/Caveat-Bold.woff")
	l.font_size = gr
	l.pixel_size = px
	l.modulate = Color(0.28, 0.03, 0.03)
	l.outline_size = 0
	l.shaded = true
	l.line_spacing = -16.0
	l.position = p
	if breit > 0.0:
		l.width = breit
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	o.add_child(l)
	return l

func _schild_neu() -> Node3D:
	var s := HdProps.make("Streikschild", Vector3.ZERO)
	g.lnode(s)
	var l := _auf_stoff(s, "", Vector3(0, 1.635, 0.052), 0.0011, 100)
	l.modulate = Color(0.06, 0.03, 0.02)
	l.name = "Text"
	return s

func _schild_hand(an: bool) -> void:
	var a: Actor = g.filch
	a.rig.zweihand = an
	a.rig.dirigent = an
	if an:
		a.rig.dirig_l = Vector3(0.05, 1.02, 0.34)
		a.rig.dirig_r = Vector3(0.03, 1.26, 0.34)
		if schild.get_parent() != a.model:
			schild.reparent(a.model, false)
		schild.position = Vector3(0.04, 0.50, 0.35)
		schild.rotation = Vector3(-0.06, 0, 0)
	else:
		if schild.get_parent() == a.model:
			schild.reparent(g.level_root if "level_root" in g else annex, false)
		schild.position = Vector3(-3.35, 0.0, -17.6)
		schild.rotation = Vector3(-0.08, 0.35, 0.05)
	schild.visible = true

func _mann(key: String, datei: String, p: Vector3, yaw: float, nm: String) -> Npc:
	var n := _wer(key, datei, p, yaw, nm)
	n.geist = true
	n.set_solid(false)
	return n

# ---------------------------------------------------------------- Der Anlass und das Schild
func _anlass() -> void:
	var ui: GameUI = g.ui
	await ui.show_card("Streik!", "Hogwarts, Februar 1995", "Preisgeld für das Trimagische Turnier: tausend Galleonen. Essig für den Hausmeister: gestrichen.", 3.4 if not schnell else 0.1)
	g.place_actor(g.filch, Vector3(0.5, 0, -15.6), 0.25)
	g.place_actor(g.cat, Vector3(1.7, 0, -15.2), 0.2)
	g.cat.visible = true
	var mg := _mann("mcgonagall", "g_mcgonagall", Vector3(1.0, 0, -13.7), PI + 0.3, "Professor McGonagall")
	mg.rig.idle_type = "talk"
	g.cine_begin()
	g.cine_shot(Vector3(-2.6, 1.75, -13.2), Vector3(1.1, 1.35, -14.9), 44.0)
	await ui.fade(0.0, 0.6)
	await _sag([["mcgonagall", "Es ist nur für dieses Jahr, Mr. Filch. Das Turnier ist teuer. Allein der Drachenmist …"], ["filch", "Den ICH wegmache."], ["mcgonagall", "… den Sie wegmachen. Ohne Essig. Vorübergehend."],
		["filch", "Zweiundzwanzig Jahre wisch ich hier. Zweiundzwanzig JAHRE! Und jetzt soll ich mit WASSER wischen?! Wie ein TIER?!"], ["mcgonagall", "Mr. Filch, was machen Sie da mit dem Mopp?"], ["filch", "Den leg ich hin."]])
	g.audio.play("clank", -3.0, 0.8)
	await _warte(0.7)
	await _sag([["erzaehler", "In tausend Jahren hatte in Hogwarts noch nie jemand gestreikt. Es gab nicht einmal ein Wort dafür. Die Hauselfen hielten es für eine Krankheit."], ["norris", "Mrau."], ["filch", "Genau, Süße. Du auch."]])
	schildtext = await g.choose("Ein Streik braucht ein Schild.", ["„Kein Essig, kein Filch!“", "„Heute kein Mopp, morgen kein Mopp, ihr werdet sehen.“", "„Alle Räder stehen still, wenn mein starker Mopp es will.“"], "Filch hat ein Brett, einen Pinsel und sehr schlechte Laune.", false)
	schildtext = clampi(schildtext, 0, 2)
	g.control_lock = true
	(schild.get_node("Text") as Label3D).text = ZEILE[schildtext]
	(schild.get_node("Text") as Label3D).pixel_size = [0.00128, 0.00092, 0.00074][schildtext]
	_schild_hand(true)
	g.filch.yaw = -0.35
	mg.queue_free()
	leute.erase("mcgonagall")
	g.audio.play("ink", -6.0)
	g.cine_shot(Vector3(-1.1, 1.45, -10.9), Vector3(0.55, 2.45, -17.0), 54.0)
	await _warte(1.4)
	await _sag([["filch", ["Kurz. Und STIMMT.", "Reimt sich nicht. SOLL sich nicht reimen.", "Hab ich von einem Muggel. Der hatte Räder statt Mopp."][schildtext]], ["filch", "Keiner kommt rein, der Dreck macht. Und keiner kommt rein, der ihn WEGMACHT. Sonst merkt ja keiner, dass ich fehle!"]])
	await ui.fade(1.0, 0.4)
	_schild_hand(false)
	g.cine_end()

# ---------------------------------------------------------------- Streikposten: Pfeife, Suppe, Flugblatt
func _posten() -> void:
	var ui: GameUI = g.ui
	await ui.show_card("Streikposten", "Vor dem Portal", "Hör zu, was die Leute sagen. Dann weißt du, was hilft.", 2.8 if not schnell else 0.1)
	_schild_hand(false)
	g.place_actor(g.filch, Vector3(0.6, 0, -15.0), 0.0)
	g.place_actor(g.cat, TONNE + Vector3(0.9, 0, 0.7), -0.8)
	g.cat.visible = true
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	ui.show_hud(true)
	_tafel("[b]Keiner kommt durch![/b]\nToben: Pfeife. Frieren: Suppe. Lesen oder Diskutieren: Flugblatt.\nBei Kälte zurück an die Feuertonne.")
	_anzeige2("Kälte", Color(0.45, 0.70, 0.95))
	_tasten()
	await ui.fade(0.0, 0.5)
	g.control_lock = false
	uhr = 0.0
	var dauer := 84.0
	var naechst := 0.8
	var a_t := 0.0
	var sorten: Array = []
	_alt = {}
	while uhr < dauer or not liste.is_empty():
		var dt := await _bild()
		if dt <= 0.0:
			continue
		naechst -= dt
		if naechst <= 0.0 and uhr < dauer - 9.0:
			naechst = lerpf(5.6, 3.3, uhr / dauer) * g.schwer(1.25, 0.85)
			if sorten.is_empty():
				sorten = range(KOMMT.size())
				sorten.shuffle()
			_kommt(sorten.pop_back())
		# Kälte und Kellen
		var fp: Vector3 = g.filch.global_position
		if fp.distance_to(TONNE) < 2.7:
			kalt = maxf(0.0, kalt - dt * 26.0)
		else:
			kalt = minf(100.0, kalt + dt * 4.4 * g.schwer(0.75, 1.25))
		if fp.distance_to(TOPF) < 2.4 and kellen < 3:
			kellen = 3
			g.audio.play("pickup", -10.0)
			_hinweis("Suppenkelle voll: drei Portionen.", 1.4)
		for e in liste.duplicate():
			_kommt_zeit(e, dt)
		for i in 3:
			var d := Input.is_physical_key_pressed(KEY_1 + i) or Input.is_physical_key_pressed(KEY_KP_1 + i)
			if d and not _alt.get(i, false):
				_mittel(i)
			_alt[i] = d
		if auto:
			a_t -= dt
			_auto_posten(dt, a_t <= 0.0)
			if a_t <= 0.0:
				a_t = 0.5
		_b_a.value = kalt
		var na = _ziel(11.0)
		_ruf.text = "" if na == null else "%s: „%s“" % [na.k[1], na.satz]
		_z.text = "Suppe: %d   ·   abgewehrt: %d   ·   durchgekommen: %d" % [kellen, gestoppt, durch]
	pk["Streikposten"] = clampi(int(round(40.0 * gestoppt / maxf(1.0, gesamt))), 0, 40)
	g.control_lock = true
	_hud_weg()
	ui.set_objective("")
	_meld = ""
	await ui.fade(1.0, 0.4)
	for k in leute.keys():
		if String(k).begins_with("k_") and is_instance_valid(leute[k]):
			(leute[k] as Npc).queue_free()
			leute.erase(k)
	# Abend an der Tonne
	_mann("a1", "g_flitwick", TONNE + Vector3(1.25, 0, -0.35), -1.2, "Professor Flitwick").rig.idle_type = "talk"
	_mann("a2", "g_mcgonagall", TONNE + Vector3(0.75, 0, -1.15), -0.6, "Professor McGonagall").rig.idle_type = "listen"
	var h := _mann("hermine", "g_hermine", TONNE + Vector3(-1.15, 0, -0.85), 0.9, "Hermine Granger")
	h.rig.idle_type = "talk"
	g.place_actor(g.filch, TONNE + Vector3(-0.35, 0, -1.35), 0.25)
	g.place_actor(g.cat, TONNE + Vector3(-0.55, 0, 1.0), 2.4)
	g._set_sky("night")
	g.cine_begin()
	g.cine_shot(TONNE + Vector3(-1.9, 1.65, 3.4), TONNE + Vector3(0.0, 1.15, -0.5), 46.0)
	await ui.fade(0.0, 0.6)
	await _sag([["erzaehler", "Am Abend standen sechs Leute um die Tonne. Keiner wusste genau, warum. Es war warm, und es gab Suppe."], ["hermine", "Mr. Filch! Das ist GROSSARTIG! Ein echter Arbeitskampf! Möchten Sie einen B.ELFE.R-Anstecker?"], ["filch", "Einen WAS?"], ["hermine", "Bund für Elfenrechte! Zwei Sickel!"],
		["filch", "Ich streike, Mädchen. Ich hab keine zwei Sickel. DARUM GEHT ES DOCH."], ["mcgonagall", "Der Direktor lässt Sie bitten, Mr. Filch. Zu Verhandlungen."], ["filch", "Ha! HA! … Wie komm ich da hin?"], ["mcgonagall", "Durch den Korridor. Ich muss Sie warnen. Seit neun Tagen hat dort niemand …"], ["filch", "Sagen Sie's nicht."]])
	await ui.fade(1.0, 0.5)
	g._set_sky("day")
	for k in ["a1", "a2", "hermine"]:
		if leute.has(k):
			leute[k].queue_free()
			leute.erase(k)
	g.cine_end()

func _anzeige2(a: String, fa: Color) -> void:
	_hud_weg()
	var ui: GameUI = g.ui
	_hud = Control.new()
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.full.add_child(_hud)
	var kopf := PanelContainer.new()
	kopf.add_theme_stylebox_override("panel", ui.dark(0.80))
	kopf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(kopf, Control.PRESET_CENTER_TOP, -235, 16, 235, 96)
	_hud.add_child(kopf)
	var v := VBoxContainer.new()
	kopf.add_child(v)
	var h := HBoxContainer.new()
	v.add_child(h)
	var l: Label = ui.lbl(20, fa.lightened(0.35), ui.font_b)
	l.text = a
	l.custom_minimum_size.x = 130
	h.add_child(l)
	_b_a = ProgressBar.new()
	ui.balken(_b_a, fa)
	_b_a.custom_minimum_size = Vector2(285, 15)
	_b_a.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(_b_a)
	_z = ui.lbl(18, Color(0.94, 0.88, 0.72), ui.font_i)
	_z.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_z)

func _tasten() -> void:
	var ui: GameUI = g.ui
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 14)
	ui.place(h, Control.PRESET_CENTER_BOTTOM, -400, -104, 400, -56)
	_hud.add_child(h)
	_ruf = ui.lbl(25, Color(1.0, 0.95, 0.82), ui.font_b)
	_ruf.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.outline(_ruf, 8)
	ui.place(_ruf, Control.PRESET_CENTER_BOTTOM, -640, -140, 640, -106)
	_hud.add_child(_ruf)
	for i in 3:
		var k := PanelContainer.new()
		k.add_theme_stylebox_override("panel", ui.dark(0.78))
		var l: Label = ui.lbl(22, [Color(0.75, 0.88, 1.0), Color(1.0, 0.80, 0.50), Color(0.94, 0.90, 0.78)][i], ui.font_b)
		l.text = "[%d] %s" % [i + 1, MITTEL[i]]
		k.add_child(l)
		h.add_child(k)

func _kommt(i: int) -> void:
	var k: Array = KOMMT[i]
	var x: float = SPUR[randi() % 3] + randf_range(-0.4, 0.4)
	var n := _mann("k_%d" % gesamt, k[0], Vector3(x * 1.5, 0, 7.5), PI, k[1])
	n.look_target = g.filch
	gesamt += 1
	var e := { "n": n, "k": k, "z": "kommt", "x": x, "t": 0.0, "sperre": 0.0, "v": randf_range(1.45, 1.75), "gesagt": 0, "satz": "" }
	n.go([Vector3(x, 0, -8.0), Vector3(x * 0.6, 0, PORTAL)], e.v)
	n.bubble.pixel_size = 0.0095
	n.bubble.width = 460
	_ruft(e)
	liste.append(e)

func _ruft(e: Dictionary) -> void:
	e.satz = e.k[3][randi() % e.k[3].size()]
	(e.n as Npc).say_bubble(e.satz, 6.5)

func _kommt_zeit(e: Dictionary, dt: float) -> void:
	var n: Npc = e.n
	e.t += dt
	e.sperre -= dt
	match String(e.z):
		"kommt":
			if e.gesagt == 0 and n.global_position.z < -5.0:
				e.gesagt = 1
				n.bubble.pixel_size = 0.0065
				_ruft(e)
			if n.global_position.z < PORTAL + 0.7 or (n.arrived() and n.global_position.z < PORTAL + 2.0):
				durch += 1
				g.audio.play("mop" if e.k[2] != PFEIFE else "lachen%d" % (randi() % 3), -6.0)
				_hinweis("%s ist DURCH! %s" % [e.k[1], "Und tobt." if e.k[2] == PFEIFE else "Und PUTZT!"], 2.2)
				_fort(e)
			elif n.arrived():
				n.go([Vector3(e.x * 0.6, 0, PORTAL)], e.v)
		"geht":
			if n.arrived() or e.t > 9.0:
				_fort(e)
		"suppe":
			if e.t > 7.0:
				_fort(e)

func _fort(e: Dictionary) -> void:
	liste.erase(e)
	for k in leute.keys():
		if leute[k] == e.n:
			leute.erase(k)
	e.n.queue_free()

# der Nächste, der noch durch will
func _ziel(weite := 3.6):
	var b = null
	var bd := weite
	for e in liste:
		if e.z == "kommt":
			var d: float = (e.n as Npc).global_position.distance_to(g.filch.global_position)
			if d < bd:
				bd = d
				b = e
	return b

func _mittel(i: int) -> void:
	if kalt >= 100.0:
		g.audio.play("fail", -12.0)
		_hinweis("Z-z-z-zähneklappern. ERST an die Tonne!", 1.4)
		return
	if i == SUPPE and kellen <= 0:
		g.audio.play("fail", -12.0)
		_hinweis("Kelle leer! Zum Topf!", 1.4)
		return
	var e = _ziel()
	if i == PFEIFE:
		g.audio.play("pfiff", -3.0)
	elif i == BLATT:
		g.audio.play("paper", -4.0)
	if e == null:
		if i == PFEIFE:
			_hinweis("TRRRIIIIT! (Keiner da.)", 1.0)
		return
	if e.sperre > 0.0:
		return
	var n: Npc = e.n
	if i == SUPPE:
		kellen -= 1
		g.audio.play("schlupp", -4.0)
	g.filch.yaw = atan2(n.global_position.x - g.filch.global_position.x, n.global_position.z - g.filch.global_position.z)
	if e.k[2] == i:
		gestoppt += 1
		n.say_bubble(e.k[4], 3.0)
		g.audio.play("success", -14.0, 1.2)
		e.t = 0.0
		if i == SUPPE and gaeste < 4:
			gaeste += 1
			e.z = "suppe"
			var a := 0.4 + gaeste * 1.05
			n.go([TONNE + Vector3(sin(a) * 1.35, 0, cos(a) * 1.35)], 1.8)
			e.t = -6.0
		else:
			e.z = "geht"
			n.go([Vector3(e.x * 1.5, 0, 9.0)], 2.6 if i == PFEIFE else 1.9)
	else:
		e.sperre = 1.3
		n.say_bubble(FALSCH[i][randi() % 2], 2.0)
		g.audio.play("fail", -14.0)

func _auto_posten(dt: float, jetzt: bool) -> void:
	var a: Actor = g.filch
	var best = null
	for e in liste:
		if e.z == "kommt" and (best == null or e.n.global_position.z < best.n.global_position.z):
			best = e
	var ziel := TONNE + Vector3(-1.6, 0, 0.4)
	if best != null and kalt < 90.0 and (kellen > 0 or best.k[2] != SUPPE):
		ziel = best.n.global_position + Vector3(0, 0, -1.6)
		ziel.z = clampf(ziel.z, -17.5, -6.0)
	elif kellen <= 0:
		ziel = TOPF + Vector3(-1.4, 0, 0)
	var d := ziel - a.global_position
	d.y = 0.0
	if d.length() > 0.3:
		a.global_position += d.normalized() * minf(d.length(), dt * 3.4)
		a.yaw = atan2(d.x, d.z)
	if jetzt and best != null and _ziel(3.2) == best and best.sperre <= 0.0 and kalt < 100.0:
		_mittel(int(best.k[2]) if randf() > fehler else randi() % 3)

# ---------------------------------------------------------------- Der Korridor: nicht putzen!
func _dreck() -> void:
	var ui: GameUI = g.ui
	await ui.show_card("Neun Tage Streik", "Der Korridor", "Er darf nicht putzen. Er darf NICHT putzen. Er darf nicht.", 2.8 if not schnell else 0.1)
	seed(int(Time.get_ticks_usec()) if g.dev_mode == "" else 1995)
	_haufen.clear()
	var frei := 1
	var wege: Array = []
	for r in 12:
		frei = clampi(frei + [-1, 0, 1, 1, -1][randi() % 5], 0, 3)
		wege.append(Vector3(-2.7 + frei * 1.8, 0, -25.5 - r * 2.55))
		for s in 4:
			if s == frei or (absi(s - frei) > 1 and randf() < 0.25):
				continue
			var p := Vector3(-2.7 + s * 1.8 + randf_range(-0.25, 0.25), 0.005, -25.5 - r * 2.55 + randf_range(-0.4, 0.4))
			_dreck_hin(p)
	randomize()
	var kinder := [["tilly", "n_tilly", Vector3(-3.35, 0, -30.4), -PI / 2, "wand", "Guck, hier darf man jetzt MALEN!"], ["oskar", "n_oskar", Vector3(3.3, 0, -37.5), PI / 2 + PI, "talk", "Ich hab seit Montag nichts mehr aufgehoben!"], ["s6", "s6", Vector3(-3.3, 0, -46.0), PI / 2, "arms", "Es klebt! ALLES klebt! Toll!"]]
	for k in kinder:
		var n := _mann(k[0], k[1], k[2], k[3], k[5])
		n.rig.idle_type = k[4]
	g.place_actor(g.filch, Vector3(0, 0, -22.9), PI)
	g.place_actor(g.cat, Vector3(0.9, 0, -22.4), PI)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	_dunkel = ColorRect.new()
	_dunkel.color = Color(0.02, 0.0, 0.0, 0.0)
	_dunkel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dunkel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.show_hud(true)
	_tafel("[b]Ans andere Ende des Korridors![/b]\nAbstand halten vom Dreck. %s halten: Augen zu." % taste("interact"))
	_anzeige2("Putzreflex", Color(0.92, 0.42, 0.20))
	_hud.add_child(_dunkel)
	_hud.move_child(_dunkel, 0)
	_marke("ziel", Vector3(0, 0, -57.6))
	await ui.fade(0.0, 0.5)
	_hinweis("Dreck. ÜBERALL Dreck. Seine Hände zucken schon.", 3.0)
	g.control_lock = false
	uhr = 0.0
	reflex = 20.0
	var wi := 0
	var gesagt := {}
	var zuck := 0.0
	while true:
		var dt := await _bild()
		if dt <= 0.0:
			continue
		var fp: Vector3 = g.filch.global_position
		if fp.z < -56.4:
			break
		var zu: bool = Input.is_action_pressed("interact")
		var d := 99.0
		var na = null
		for h in _haufen:
			var x: float = Vector2(h.p.x - fp.x, h.p.z - fp.z).length()
			if x < d:
				d = x
				na = h
		if auto:
			zu = d < 1.35 and reflex > 35.0
			if wi < wege.size():
				var z: Vector3 = wege[wi] - fp
				z.y = 0.0
				if z.length() < 0.35:
					wi += 1
				else:
					if randf() < fehler * 0.02:
						z = Vector3(randf_range(-1, 1), 0, -0.4)
					g.filch.global_position += z.normalized() * dt * 2.3
					g.filch.yaw = atan2(z.x, z.z)
			else:
				g.filch.global_position.z -= dt * 2.3
		_dunkel.color.a = move_toward(_dunkel.color.a, 0.96 if zu else 0.0, dt * 6.0)
		var zug := clampf(1.0 - (d - 0.55) / 1.25, 0.0, 1.0)
		reflex += dt * (62.0 * zug * (0.22 if zu else 1.0) * g.schwer(0.75, 1.2) - (9.0 if zug <= 0.0 else 0.0) + (3.0 if zug <= 0.0 and not zu else 0.0))
		reflex = clampf(reflex, 0.0, 100.0)
		zuck -= dt
		if reflex > 65.0 and zuck <= 0.0:
			zuck = 2.4
			g.bubble(g.filch, ["Nur EIN Wisch …", "Nicht hinsehen. NICHT HINSEHEN.", "Da klebt was. DA KLEBT WAS!", "Mutter, gib mir Kraft!"][randi() % 4], 2.0, 2.1)
		for k in kinder:
			if not gesagt.has(k[0]) and absf(k[2].z - fp.z) < 4.0:
				gesagt[k[0]] = true
				(leute[k[0]] as Npc).say_bubble(k[5], 3.4)
		if reflex >= 100.0 and na != null:
			await _rueckfall(na)
		_b_a.value = reflex
		_z.text = "Noch %d m   ·   geputzt: %d mal" % [maxi(0, int(fp.z + 57.0)), geputzt]
	pk["Willenskraft"] = clampi(20 - geputzt * 5, 0, 20)
	g.control_lock = true
	_hud_weg()
	_marke_weg("ziel")
	await _sag([["filch", "Geschafft. … " + ("Kein. Einziger. Wisch. Ich brauch einen Stuhl." if geputzt == 0 else "%s Das war kein Putzen. Das war … Notwehr." % ["Einmal.", "Zweimal.", "Dreimal.", "Ein paarmal."][mini(geputzt - 1, 3)])]])
	await ui.fade(1.0, 0.5)
	for k in kinder:
		if leute.has(k[0]):
			leute[k[0]].queue_free()
			leute.erase(k[0])

func _dreck_hin(p: Vector3) -> void:
	var art := randi() % 5
	var o: Node3D
	if art == 4:
		o = _lache([Color(0.14, 0.09, 0.04), Color(0.10, 0.22, 0.07), Color(0.22, 0.05, 0.16)][randi() % 3], p, randf_range(0.32, 0.46))
	else:
		o = _ding(HdProps.make("Dreckhaufen", Vector3.ZERO, randf() * TAU, { "scale": randf_range(0.75, 1.15) }), p)
	var teile: Array = [o]
	for i in randi_range(1, 3):
		var nm: String = ["Papierknaeuel", "Muell_Flasche", "Bonbonpapier", "Socke", "Klorolle", "Eistuete"][randi() % 6]
		if HdProps.has(nm):
			var a := randf() * TAU
			teile.append(_ding(HdProps.make(nm, Vector3.ZERO, randf() * TAU), p + Vector3(sin(a) * 0.5, 0.01, cos(a) * 0.5)))
	_haufen.append({ "p": p, "t": teile })

func _rueckfall(h: Dictionary) -> void:
	geputzt += 1
	_dunkel.color.a = 0.0
	g.control_lock = true
	var a: Actor = g.filch
	a.yaw = atan2(h.p.x - a.global_position.x, h.p.z - a.global_position.z)
	a.mopping = true
	g.audio.play("mop", -3.0)
	_hinweis("Er PUTZT! Streikbrecher! Der eigene Mann!", 2.2)
	await _warte(2.0)
	a.mopping = false
	for t in h.t:
		if is_instance_valid(t):
			t.queue_free()
			dinge.erase(t)
	_haufen.erase(h)
	reflex = 15.0
	g.control_lock = false

# ---------------------------------------------------------------- Tarifverhandlung
func _verhandlung() -> void:
	var ui: GameUI = g.ui
	await ui.show_card("Tarifverhandlung", "Im Büro des Direktors", "Fünf Punkte. Ein Zitronendrop. Kein Protokoll.", 2.8 if not schnell else 0.1)
	var dd: Npc = annex.headmaster
	g.place_actor(g.filch, Vector3(50.05, Y0, -5.5), PI / 2)
	g.place_actor(g.cat, Vector3(49.7, Y0, -4.6), PI / 2 - 0.3)
	g.filch.rig.idle_type = "arms"
	g.cine_begin()
	g.cine_shot(_w(Vector3(47.9, 1.85, -7.4)), _w(Vector3(52.0, 1.35, -5.2)), 44.0)
	await ui.fade(0.0, 0.6)
	await _sag([["dumbledore", "Argus. Setzen Sie sich."], ["filch", "Ich STREIKE. Ich steh."], ["dumbledore", "Selbstverständlich. Zitronendrop?"], ["filch", "… Das ist ein Trick."], ["dumbledore", "Das ist Zitrone."],
		["erzaehler", "Dumbledore bietet von allein immer mehr, solange man ihn nur böse genug ansieht. Aber wehe, er kommt ins ERZÄHLEN. Dann ist das Angebot weg."]])
	_vh_bauen()
	stufen = []
	for i in PUNKTE.size():
		await _punkt(i, dd)
	_vp.queue_free()
	_vp = null
	var s := 0
	for x in stufen:
		s += int(x)
	pk["Verhandlung"] = clampi(int(round(s * 40.0 / 20.0)), 0, 40)
	_hud_weg()
	g.cine_shot(_w(Vector3(50.6, 1.75, -7.9)), _w(Vector3(51.3, 1.45, -5.3)), 50.0)
	await _sag([["dumbledore", "Dann sind wir uns einig. Hier unterschreiben. Und hier. Und die Pfote bitte hier."], ["norris", "Mrau."], ["dumbledore", "Noch etwas, Argus."], ["filch", "Ich WUSSTE, dass da noch was kommt."],
		["dumbledore", "Danke."], ["filch", "… Wofür?"], ["dumbledore", "Für zweiundzwanzig Jahre. Mir ist in diesen neun Tagen aufgefallen, dass ich es nie gesagt habe. Es stand auch nicht auf Ihrer Liste."]])
	await _warte(1.2)
	var c: int = await g.choose("Darauf war er nicht vorbereitet.", ["„… Muss ich dafür was zurückgeben?“", "„Da ist Staub. Auf Ihrem Dings. Ich hab was im AUGE.“", "Gar nichts sagen. Einen Zitronendrop nehmen."], "", false)
	g.control_lock = true
	match c:
		0: await _sag([["dumbledore", "Nein, Argus. Das behalten Sie."], ["filch", "Hm. … Schriftlich hätt ich's trotzdem gern."]])
		1: await _sag([["dumbledore", "Das ist ein Erinnermich. Und dort ist kein Staub."], ["filch", "Dann ist das AUGE kaputt! Guten TAG, Direktor!"]])
		_: await _sag([["erzaehler", "Er nahm einen. Dann noch einen, für später. Der zweite liegt bis heute in seiner Schreibtischschublade."], ["dumbledore", "Zitrone, sehen Sie?"]])
	await ui.fade(1.0, 0.5)
	g.filch.rig.idle_type = ""
	g.cine_end()

func _vh_bauen() -> void:
	var ui: GameUI = g.ui
	_vp = PanelContainer.new()
	_vp.add_theme_stylebox_override("panel", ui.parchment(0.96))
	_vp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(_vp, Control.PRESET_CENTER_BOTTOM, -430, -300, 430, -46)
	ui.full.add_child(_vp)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	_vp.add_child(v)
	for e in [["titel", 26, Color(0.48, 0.10, 0.06), ui.font_b], ["sagt", 24, Color(0.24, 0.16, 0.08), ui.font_i], ["angebot", 32, Color(0.12, 0.08, 0.04), ui.font_b], ["balken", 0, Color.WHITE, null], ["hilfe", 18, Color(0.36, 0.26, 0.14), ui.font_i]]:
		if e[0] == "balken":
			var b := ProgressBar.new()
			ui.balken(b, Color(0.75, 0.55, 0.15))
			b.custom_minimum_size = Vector2(420, 16)
			b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			b.max_value = 5.0
			b.step = 0.01
			v.add_child(b)
			_vl.balken = b
			continue
		var l: Label = ui.lbl(e[1], e[2], e[3])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 800
		v.add_child(l)
		_vl[e[0]] = l

# Angebote steigen Schritt für Schritt. Kommt er ins Erzählen, bleibt eine kurze Frist zum Ja sagen.
func _punkt(i: int, dd: Npc) -> void:
	var p: Array = PUNKTE[i]
	_vp.visible = false
	await _sag([["filch", p[1]]])
	_vp.visible = true
	var stufe := 0
	var naechst := 1.5
	var frist := -1.0
	var gehauen := false
	var fertig := false
	var weg := false
	var alt_e := true
	var alt_s := true
	var t := 0.0
	var a_soll := 5 if randf() > fehler else randi_range(1, 4)
	var a_re := randf_range(0.25, 0.6) if randf() > fehler else 3.0
	_vl.titel.text = "Punkt %d von 5: %s" % [i + 1, p[0]]
	_vl.hilfe.text = "%s: „Einverstanden!“   ·   %s: auf den Tisch hauen (einmal je Punkt)" % [taste("interact"), taste("jump")]
	_vl.sagt.text = "„Nun, Argus. Ich biete Ihnen …“"
	while not fertig:
		await g.get_tree().process_frame
		if g.state != "play":
			continue
		var dt := minf(g.get_process_delta_time(), 0.05)
		t += dt
		_vl.angebot.text = "„… %s.“" % p[2][stufe]
		_vl.balken.value = lerpf(_vl.balken.value, stufe, minf(1.0, dt * 8.0))
		var e: bool = Input.is_action_pressed("interact")
		var s: bool = Input.is_action_pressed("jump")
		if auto:
			e = (stufe >= a_soll) or (frist >= 0.0 and frist < 1.35 * g.schwer(1.3, 0.8) - a_re)
			s = false
			alt_e = false
		if e and not alt_e and t > 0.5:
			break
		if s and not alt_s and not gehauen and frist < 0.0 and stufe < 5:
			gehauen = true
			g.audio.play("clank", 0.0, 0.7)
			stufe = mini(5, stufe + 2)
			_vl.sagt.text = "(Der Tintenfasspegel zittert.) „Argus! … Also gut.“"
			naechst = 1.3
			if randf() < 0.45:
				naechst = 0.35
				t = -100.0 + t     # jetzt schweift er bestimmt ab
		alt_e = e
		alt_s = s
		if frist >= 0.0:
			frist -= dt
			if frist < 0.0:
				weg = true
				break
			continue
		naechst -= dt
		if naechst <= 0.0:
			naechst = randf_range(1.25, 1.95)
			var gefahr: float = [0.0, 0.04, 0.10, 0.17, 0.25, 0.40][stufe]
			if t < 0.0 or randf() < gefahr:
				frist = 1.35 * g.schwer(1.3, 0.8)
				_vl.sagt.text = "„%s“" % ABSCHWEIF[(i * 2 + randi() % 2) % ABSCHWEIF.size()]
				g.audio.play("harfe", -12.0, 1.3)
				if dd and is_instance_valid(dd):
					dd.rig.idle_type = "look"
			elif stufe < 5:
				stufe += 1
				_vl.sagt.text = "„%s Ich biete …“" % HARMLOS[(i * 3 + stufe + randi() % 2) % HARMLOS.size()]
				g.audio.play("click", -10.0, 0.9 + stufe * 0.08)
	if dd and is_instance_valid(dd):
		dd.rig.idle_type = "listen"
	if weg:
		stufe = 0
		spaet += 1
	stufen.append(stufe)
	_vp.visible = false
	g.audio.play("stempel" if not weg else "fail", -5.0)
	if weg:
		await _sag([["dumbledore", ["… und seitdem trägt die Ziege Hut. Wo waren wir? Ach ja: Sie bekommen %s.", "… und dann war der Walzer aus. Einigen wir uns auf %s?"][i % 2] % p[2][0]], ["filch", p[4]]])
	else:
		await _sag([["filch", "EINVERSTANDEN!"], ["dumbledore", "Notiert: %s." % p[2][stufe]], ["filch", p[3] if stufe >= 5 else (p[4] if stufe <= 1 else ["Hm. Damit kann man leben.", "Besser als nichts. NICHTS hatte ich ja schon.", "Na also. Geht doch.", "Das schreib ich mir auf. In TINTE."][(i + stufe) % 4])]])

# ---------------------------------------------------------------- Der erste Arbeitstag
func _danach() -> void:
	var ui: GameUI = g.ui
	await ui.show_card("Zehnter Tag", "Der Streik ist vorbei", "", 2.2 if not schnell else 0.1)
	for d in dinge.duplicate():
		if is_instance_valid(d) and d.global_position.z < -21.0:
			d.queue_free()
			dinge.erase(d)
	_haufen.clear()
	for q in [Vector3(-1.6, 0.005, -31.0), Vector3(1.5, 0.005, -32.4), Vector3(-0.6, 0.005, -33.8), Vector3(2.4, 0.005, -30.2), Vector3(-2.7, 0.005, -34.6)]:
		_dreck_hin(q)
	schild.visible = false
	g.place_actor(g.filch, Vector3(0.1, 0, -30.6), PI + 0.4)
	g.place_actor(g.cat, Vector3(1.2, 0, -29.9), PI + 0.5)
	g.cine_begin()
	g.cine_shot(Vector3(-1.9, 1.5, -34.6), Vector3(0.3, 1.0, -30.6), 46.0)
	await ui.fade(0.0, 0.7)
	await _sag([["filch", "Kaugummi. Kürbissaft. Drei Sorten Schlamm. Und jemand hat an die Wand gemalt."], ["filch", "…"], ["filch", "Das wird WOCHEN dauern."]])
	g.filch.mopping = true
	g.audio.play("mop", -4.0)
	await _warte(1.8)
	await _sag([["erzaehler", "Der Streik dauerte neun Tage. Das Putzen danach dauerte elf."], ["erzaehler", "Es waren die schönsten elf Tage seines Lebens. Und wer genau hinhörte, konnte ihn summen hören."], ["norris", "Mrrrau."], ["filch", "Pause? Haben wir jetzt PAUSE im Vertrag?! … Na gut. Fünf Minuten."]])
	g.filch.mopping = false
	await ui.fade(1.0, 0.7)
	g.cine_end()

# ---------------------------------------------------------------- Ergebnis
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
	g.erfolge.gib("streik", true)
	if p >= 85:
		g.erfolge.gib("streik_punkte", true)
	if durch == 0 and gestoppt >= 8:
		g.erfolge.gib("streik_dicht", true)
	if geputzt == 0 and pk.has("Willenskraft"):
		g.erfolge.gib("streik_reflex", true)
	var pd: Dictionary = g._progress()
	var best := maxi(p, int(pd.get("streik", 0)))
	pd["streik"] = best
	g._store_progress(pd)
	Tagesheft.melden(g, "streik", p)
	if g.dev_mode != "":
		print("DEV: Streik %d Punkte %s, gestoppt %d, durch %d von %d, geputzt %d, Stufen %s, verpasst %d" % [p, pk, gestoppt, durch, gesamt, geputzt, stufen, spaet])
	var info := ""
	for k in pk:
		info += "%s: [b]%d[/b]   " % [k, pk[k]]
	info += "\n"
	for i in stufen.size():
		info += "\n%s: [i]%s[/i]" % [PUNKTE[i][0], PUNKTE[i][2][stufen[i]]]
	info += "\n\nBester Abschluss bisher: %d von 100" % best
	if g.dev_mode == "":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	ui.fade(0.0, 0.3)
	var c: int = await g.choose("Streik! %d von 100" % p, ["Noch mal streiken", "Hauptmenü"], info, false)
	g.control_lock = true
	am_ende = false
	if c == 1:
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
	await ui.fade(1.0, 0.3)
