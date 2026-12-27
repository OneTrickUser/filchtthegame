# „Der Nachfolger“ (Bonusgeschichte, Juni 2006): Filch soll in Rente. Sechs Bewerber, ein Schlüsselbund, eine Nachtwache mit
#   vertauschten Rollen und eine Abschiedsrede. Danach ist er in Rente. Etwa sieben Stunden lang.
class_name Nachfolger
extends Neuer

const STUHL := Vector3(-0.7, Y0, -62.85)
const BEWERBER := Vector3(-0.75, Y0, -65.35)
const GRUND := ["Lange Finger. RAUS!", "Zaubert, statt zu putzen. RAUS!", "Redet nur, putzt nie. RAUS!", "Weiß nicht mal, wer er ist. RAUS!", "Ist gar nicht der, der er sagt. RAUS!", "Zur Probe einstellen."]
const PROBEN := ["Schuhe ansehen", "Hände zeigen lassen", "Taschen leeren", "Fachfrage stellen", "Mrs. Norris fragen"]
# kennung, Figur, Name, Bewerbung, Begrüßung, [Schuhe, Hände, Taschen, Frage, Katze], Sachen aus der Tasche, richtiger Grund, Abgang
const BEWERBUNG := [
	{ "id": "dung", "f": "a_dung", "nm": "Mundungus Fletcher", "brief": "„Pünktlich, leise, kenne jeden Winkel im Schloss. Bräuchte nur die Schlüssel. Alle.“",
		"hallo": [["dung", "Schönes Büro. Was is'n so 'ne Uhr wert? Nur so. Aus Interesse."]],
		"p": [[["erzaehler", "Weiche Sohlen, dick mit Filz beklebt. Man hört ihn nicht kommen."], ["filch", "Und nicht GEHEN."]],
			[["erzaehler", "Saubere Fingernägel. Für jemanden, der so riecht, sind sie ZU sauber."]],
			[["erzaehler", "Eine Goldkanne mit Schulwappen. Ein Löffel. Eine Kerze, die noch warm ist."], ["filch", "Das ist MEINE Kerze!"], ["dung", "Die lag da so rum. Auf Ihrem Tisch."]],
			[["filch", "Kalk im Becken. Was tust du?"], ["dung", "Becken abschrauben. Gibt in der Nokturngasse gutes Geld. MIT Kalk sogar mehr."]],
			[["erzaehler", "Mrs. Norris setzt sich auf seinen Fuß. Sie will offenbar nicht, dass der Fuß weggeht. Nicht mit allem, was daran hängt."]]],
		"sachen": ["Kanne_Gold", "Bleiloeffel", "Kerzenhalter"], "g": 0, "raus": [["dung", "Schade. Die Uhr lass ich dann wohl hier, was?"], ["filch", "WELCHE UHR?!"]],
		"fehl": "Nach vier Minuten fehlte die Uhr. Nach sechs die Wand, an der sie hing." },
	{ "id": "winky", "f": "g_winky", "nm": "Winky", "brief": "„Winky macht ALLES, Sir. Winky braucht kein Geld, kein Bett und keinen Montag.“",
		"hallo": [["winky", "Winky ist schon FERTIG, Sir! Hicks! Womit soll Winky anfangen, Sir?"]],
		"p": [[["erzaehler", "Keine Schuhe. Nackte Füße. Blitzsauber, obwohl es draußen seit Tagen regnet."], ["filch", "Hm. Die BERÜHREN den Dreck ja gar nicht."]],
			[["erzaehler", "Zarte Hände, kein Kratzer. Die Finger zucken. SCHNIPP."], ["erzaehler", "Das Büro ist sauber. Alles. Auf einmal. Filch wird ein bisschen übel."]],
			[["erzaehler", "Ein Korken. Noch ein Korken. Eine Schleife. Kein Lappen."], ["winky", "Ein LAPPEN, Sir? Was macht man mit einem Lappen, Sir?"]],
			[["filch", "Kalk im Becken. Was tust du?"], ["winky", "SCHNIPP, Sir! Dann ist der Kalk weg, Sir! Und das Becken auch, hicks!"]],
			[["erzaehler", "SCHNIPP. Mrs. Norris ist gebürstet, gescheitelt und duftet nach Veilchen."], ["norris", "…"], ["erzaehler", "Diesen Blick wird Filch nie vergessen."]]],
		"sachen": ["Muell_Flasche", "Socke"], "g": 1, "raus": [["filch", "Du bist gut, Kleine. ZU gut. Wo bleibt denn da die ARBEIT?"], ["winky", "Winky geht wieder in die Küche, Sir. Winky macht dort Unordnung, Sir. Zum Üben."]],
		"fehl": "Nach vier Minuten war das ganze Schloss sauber. Filch stand mit dem Mopp in der Hand da und hatte keinen Sinn mehr." },
	{ "id": "percy", "f": "h_percy", "nm": "Percy Weasley", "brief": "„Anbei mein Konzept zur Neuordnung des Wischwesens, 412 Seiten, mit Register und Fußnoten.“",
		"hallo": [["percy", "Das Ministerium schlägt vor, den Beruf zunächst einmal zu DEFINIEREN."]],
		"p": [[["erzaehler", "Auf Hochglanz poliert. Von jemand anderem. Der Zettel vom Schuhputzer klebt noch dran."]],
			[["erzaehler", "Tinte am Daumen. Sonst nichts. Keine Blase, keine Schwiele, kein Kratzer."], ["percy", "Ich leite Abteilungen, Mr. Filch. Keine EIMER."]],
			[["erzaehler", "Elf Federn, nach Größe sortiert, und Pergament. Sehr viel Pergament."]],
			[["filch", "Kalk im Becken. Was tust du?"], ["percy", "Man bildet einen Ausschuss. Der prüft, ob es sich im Sinne von Paragraf 9 überhaupt um KALK handelt."]],
			[["erzaehler", "Er liest Mrs. Norris das Inhaltsverzeichnis vor. Bei Kapitel zwei schläft sie ein. Im Stehen."]]],
		"sachen": ["Feder_Weiss", "Pergamente", "Feder_Hermes"], "g": 2, "raus": [["percy", "Sie erhalten eine Eule. In dreifacher Ausfertigung!"]],
		"fehl": "Nach vier Minuten gab es elf Formulare für einen Eimer. Der Eimer war leer. Der Antrag auf Wasser läuft noch." },
	{ "id": "lockhart", "f": "g_lockhart", "nm": "Gilderoy Lockhart", "brief": "„Preisgekrönt. Fünfmal. Wofür, steht auf der Rückseite.“ (Die Rückseite ist leer.)",
		"hallo": [["lockhart", "Guten Tag! Ich komme wegen … Moment. Sind SIE wegen MIR hier?"]],
		"p": [[["erzaehler", "Zwei verschiedene Schuhe. Beide links."], ["lockhart", "Sehen Sie? Die passen perfekt zu … dem anderen Bein."]],
			[["erzaehler", "Gepflegt. Auf dem Handrücken steht mit Tinte: ‚Du heißt G‘. Weiter ist er nicht gekommen."]],
			[["erzaehler", "Ein Handspiegel und vierzig Fotos von ihm selbst."], ["lockhart", "Ein bezaubernder Mann! Kennen Sie den?"]],
			[["filch", "Kalk im Becken. Was tust du?"], ["lockhart", "Kalk! Natürlich! Ein guter Freund! Wie geht es seiner Frau?"]],
			[["lockhart", "MUTTER!"], ["norris", "Mrau?"], ["erzaehler", "Er meint es ernst. Mrs. Norris auch, sie leckt ihm kurz die Hand. Aus Mitleid."]]],
		"sachen": ["Fund_Spiegel", "Pergamente"], "g": 3, "raus": [["filch", "Raus da, links, dann … Ach was. Komm. Ich bring dich zum Kamin."], ["lockhart", "Wie reizend! Möchten Sie ein Autogramm? Von … wem auch immer?"]],
		"fehl": "Nach vier Minuten stand er im Besenschrank und signierte die Besen. Er fand das Publikum reizend, nur etwas still." },
	{ "id": "peeves", "f": "", "nm": "Herr Viesepeh", "brief": "„Ich bin ein ganz normaler Mann mit einem ganz normalen Bart und putze GERN. Hihi.“",
		"hallo": [["peeves", "Guten Tag, Filchi— äh, Herr Hausmeister! Ich bin Herr Viesepeh! Vom … Boden!"]],
		"p": [[["erzaehler", "Spitze Schuhe. Zehn Zentimeter ÜBER dem Fußboden."], ["filch", "Du schwebst."], ["peeves", "Das sind hohe Absätze!"]],
			[["erzaehler", "Eine Hand hat er hinter dem Rücken. Dort kichert etwas. Vermutlich er."]],
			[["erzaehler", "Stinkbomben, Juckpulver und ein Zettel: ‚LIES MICH NICHT, FILCHI‘."], ["filch", "Komisch. Wer nennt mich denn … hm."]],
			[["filch", "Kalk im Becken. Was tust du?"], ["peeves", "ESSEN! Nein! WERFEN! Nein! Äh. Putzen? Ist es Putzen?"]],
			[["erzaehler", "Mrs. Norris faucht. So faucht sie nur bei EINEM. Und dem rutscht gerade der Bart."]]],
		"sachen": ["Fund_Stinkbomben", "Brief"], "g": 4, "raus": [["filch", "PEEVES!"], ["peeves", "Der Bart war ECHT, Filchi! Den hab ich einem Zwerg geklaut! HIHIHIHI!"]],
		"fehl": "Nach vier Minuten schwamm das Büro. Woher das Klavier kam, weiß bis heute niemand." },
	{ "id": "tillyg", "f": "h_tilly", "nm": "Tilly Butterblum", "brief": "„Ich bin zu spät, weil ich unterwegs noch die Treppe gewischt habe. Tut mir leid. T. Butterblum.“ (Das Papier ist nass.)",
		"hallo": [["tillyg", "Guten Tag, Mr. Filch. Sie erinnern sich nicht an mich, oder?"], ["filch", "Butterblum. Dritte Bank. Wettrennen auf MEINEM Flur. Februar fünfundneunzig."], ["tillyg", "… Oh."]],
		"p": [[["erzaehler", "Alte Stiefel. Abgetreten. Links. Rechts. Und dann noch MAL links."], ["filch", "…"]],
			[["erzaehler", "Rau und rissig. Sie riechen nach Kernseife."], ["tillyg", "Ich helf in den Drei Besen aus. Da kleben die Böden. ALLE."]],
			[["erzaehler", "Ein Lappen, sauber gefaltet. Ein Apfel. Ein Zauberstab."], ["filch", "Aha! ZAUBERSTAB!"], ["tillyg", "Nur für Licht, Mr. Filch. Mit Zauberei wird es immer nur AUSSEN sauber."]],
			[["filch", "Kalk im Becken. Was tust du?"], ["tillyg", "Essig. Warm. Zehn Minuten warten und NICHT dran herumkratzen."], ["filch", "KALTER Essig! … Aber der Rest. Der Rest."]],
			[["erzaehler", "Mrs. Norris geht einmal um sie herum. Dann noch einmal. Dann legt sie sich auf ihre Stiefel."], ["norris", "Prrrrrrr."], ["filch", "Süße?!"]]],
		"sachen": ["Lappen", "Zauberstab", "Apfel_Tilly"], "g": 5, "raus": [["filch", "Zur PROBE. Heißt: Ich finde schon noch was."], ["tillyg", "Danke, Mr. Filch!"], ["filch", "Nicht freuen. Das gibt Flecken."]], "fehl": "" },
]
# Schlüssel: Requisite, Ort, Filchs Merkspruch, zwei Notfälle [wer ruft, was]
const BUND := [
	["Schl_Kerker", "Kerker", "Rost. Und ein Kettenglied dran. Ganz unten rostet nämlich ALLES.", [["Professor Slughorn", "Es tropft, es ist kalt, und meine Kessel sind eingeschlossen!"], ["Zwei Erstklässler", "Wir wollten ganz unten das Echo hören! Jetzt ist es dunkel! … unkel! … unkel!"]]],
	["Schl_Gewaechshaus", "Gewächshaus", "Ein Blatt. Und er wächst. Nicht gießen. Hab ich mal versucht.", [["Professor Sprout", "Die Alraunen schreien, und keiner kommt an sie ran!"], ["Eine Stimme", "Da drückt was von INNEN gegen die Scheiben! Es hat Dornen!"]]],
	["Schl_Kueche", "Küche", "Kurz, dick, eine Birne obendrauf. Die Birne am Bild kitzeln, NICHT die am Schlüssel.", [["Ein Hauself", "Tausend Klöße, Sir! Und die Tür ist ZU, Sir!"], ["Hagrid", "Argus? Ich steh hier vor so 'nem Obstbild. Und ich hab HUNGER."]]],
	["Schl_Turm", "Astronomieturm", "Lang, dünn und eiskalt. Da oben zieht's. Der Stern leuchtet nachts.", [["Professor Sinistra", "Ich stehe seit gestern hier oben. Es regnet. WAAGERECHT."], ["Ein Viertklässler", "Da winkt jemand von ganz oben! Mit einem Fernrohr!"]]],
	["Schl_Klo", "Mädchenklo im zweiten Stock", "Nass. IMMER nass. Frag nicht.", [["Ein Mädchen", "Es läuft schon die Treppe runter! Und jemand HEULT dazu!"], ["Ein Geist", "Keiner kommt mich besuchen! KEINER! HUUUUUH-HU-HU!"]]],
	["Schl_Verboten", "Verbotene Abteilung", "Der beißt. Von HINTEN greifen. Von HINTEN hab ich gesagt!", [["Madam Pince", "Ein Buch hat einen Schüler ausgeliehen! NICHT UMGEKEHRT!"], ["Ein Siebtklässler", "Hinter der Kordel schreit etwas. Alphabetisch."]]],
	["Schl_Halle", "Große Halle", "Gold. Roter Stein. Angeber. Dahinter gibt's Frühstück.", [["Professor McGonagall", "Vierhundert Kinder warten auf ihr Frühstück, Mr. Filch. Es wird LAUT."], ["Der Chor", "Wir singen in einer Minute! Vor vier langen Tischen! Und wir stehen DRAUSSEN!"]]],
	["Schl_Besen", "Besenkammer", "Holz, mit Borsten. Selbst geschnitzt. Der wichtigste von allen.", [["Tilly", "Hier ist was ausgelaufen. VIEL. Und unsere Mopps sind weggeschlossen!"], ["Ein Vertrauensschüler", "Zwischen den Eimern küssen sich zwei! Schon seit dem MITTAGESSEN!"]]],
]
const NICHT_DER := ["Das ist %s. Und jetzt?", "%s. Schön. Da brennt aber nichts.", "FALSCH. Das ist %s!", "%s? Da war ich gestern."]
const ZIMPER := ["Hm? War da was?", "Da huscht doch einer …", "Ich hör dich atmen!", "Stehen geblieben! … Bitte?"]
const FLUR := Rect2(-3.1, -60.0, 6.2, 37.0)
const NISCHE := [Vector3(-2.7, 0, -45.0), Vector3(2.7, 0, -48.5), Vector3(-2.7, 0, -52.5), Vector3(2.7, 0, -56.5)]
const TOR := Vector3(0.0, 0, 15.5)

var am_ende := false
var _b_a: ProgressBar
var _z: Label
var richtig := 0
var fehlgriffe := 0
var bund_ok := 0
var frueh := 0
var spannung := 0.0
var gefasst := 0                   # Lektionen, in denen Tilly ihn (oder die Kinder) erwischt hat
var rede: Array = []
var gewischt := 0
var entscheidung := 0
var _kopf: PanelContainer
var t_yaw := 0.0
var t_soll := 0.0                  # Schwenk der Lampe
var _licht: SpotLight3D
var _flaeche: MeshInstance3D
var _flaeche2: MeshInstance3D
var _runde := { "z": "geht", "t": 0.0, "ri": -1.0, "ver": 1.4 }

func run(_start := 0) -> void:
	castle = g.castle
	annex = Annex.new()
	g.lnode(annex)
	annex.build(g)
	annex.castle_door_meshes()
	g.ui.set_bonus("urlaub")
	await g.make_portraits([["dung", "res://models/a_dung.glb", 0.08, 0.24], ["winky", "res://models/g_winky.glb", 0.08, 0.24], ["percy", "res://models/h_percy.glb", 0.08, 0.24], ["lockhart", "res://models/g_lockhart.glb", 0.08, 0.24],
		["tillyg", "res://models/h_tilly.glb", 0.08, 0.24], ["mcgonagall", "res://models/g_mcgonagall.glb", 0.08, 0.24], ["flitwick", "res://models/g_flitwick.glb", 0.09, 0.24], ["hagrid", "res://models/g_hagrid.glb", 0.1, 0.3]])
	while true:
		await _tag()

func _tag() -> void:
	_raeumen()
	pk = {}; uhr = 0.0; richtig = 0; fehlgriffe = 0; bund_ok = 0; frueh = 0; spannung = 0.0; gefasst = 0; rede = []; gewischt = 0; entscheidung = 0
	g._set_sky("day")
	g.dark_level = false
	g.no_switch = true
	g.cat_pinned = true
	g.cat.frozen = true
	g.filch.no_jump = true
	g.filch.set_lantern_mode(3)
	g.control_lock = true
	await g.ui.fade(1.0, 0.3)
	g.ui.show_hud(false)
	if nur == "" or "0" in nur:
		await _bewerbungen()
	if nur == "" or "1" in nur:
		await _schluessel()
	if nur == "" or "2" in nur:
		await _nachtwache()
	if nur == "" or "3" in nur:
		await _abschied()
	if nur == "" or "4" in nur:
		await _rente()
	await _ende()

func _mann(key: String, datei: String, p: Vector3, yaw: float, nm: String) -> Npc:
	var n := _wer(key, datei, p, yaw, nm)
	n.geist = true
	n.set_solid(false)
	return n

func _fort(k: String) -> void:
	if leute.has(k) and is_instance_valid(leute[k]):
		leute[k].queue_free()
	leute.erase(k)

# Auswahl am rechten Rand, damit man die Leute sieht
func _wahl(titel: String, opt: Array, info := "") -> int:
	(func():
		var cp = g.ui.choice_panel
		if cp:
			g.ui.place(cp, Control.PRESET_CENTER_RIGHT, -560, 0, -40, 0)
			cp.grow_horizontal = Control.GROW_DIRECTION_BEGIN).call_deferred()
	var c: int = await g.choose(titel, opt, info, false)
	g.control_lock = true
	return clampi(c, 0, opt.size() - 1)

# ---------------------------------------------------------------- 1. Bewerbungsgespräche
func _bewerbungen() -> void:
	var ui: GameUI = g.ui
	await ui.show_card("Der Nachfolger", "Hogwarts, Juni 2006", "Dreiunddreißig Dienstjahre. Die neue Schulleiterin findet: Es reicht.", 3.4 if not schnell else 0.1)
	var a: Actor = g.filch
	a.setzen(STUHL, PI, 0.47)
	g.place_actor(g.cat, BEWERBER + Vector3(2.2, 0, 1.2), -1.8)
	g.cat.visible = true
	var mg := _mann("mcgonagall", "g_mcgonagall", BEWERBER, 0.0, "Professor McGonagall")
	mg.rig.idle_type = "talk"
	var fuell := OmniLight3D.new()            # etwas Licht ins Gesicht der Bewerber
	fuell.light_color = Color(1.0, 0.84, 0.62)
	fuell.light_energy = 0.55
	fuell.omni_range = 2.6
	_ding(fuell, Vector3(-0.1, Y0 + 1.85, -64.2))
	g.cine_begin()
	_blick_tisch()
	await ui.fade(0.0, 0.6)
	await _sag([["mcgonagall", "Dreiunddreißig Jahre, Argus. Sie haben sich den Ruhestand verdient."], ["filch", "Den was?"], ["mcgonagall", "Ruhe. Und Stand."], ["filch", "Stehen kann ich hier auch."],
		["mcgonagall", "Ich habe die Stelle ausgeschrieben. Sechs Bewerbungen. Sie suchen aus. Niemand kennt den Posten besser."], ["filch", "SECHS? Wer will denn so was FREIWILLIG?"], ["norris", "Mrau."],
		["erzaehler", "Je Bewerber drei Prüfungen, dann ein Urteil. Und zwar das RICHTIGE: Filch will wissen, WARUM er jemanden rauswirft. Sonst macht es keinen Spaß."]])
	_fort("mcgonagall")
	var reihe := [0, 1, 2, 3, 4]
	reihe.shuffle()
	reihe.append(5)
	var nr := 0
	for i in reihe:
		nr += 1
		await _gespraech(BEWERBUNG[i], nr)
	pk["Menschenkenntnis"] = clampi(richtig * 5, 0, 30)
	await ui.fade(1.0, 0.5)
	_fort("tillyg")
	dinge.erase(fuell)
	fuell.queue_free()
	a.aufstehen()
	g.cine_end()

func _blick_tisch() -> void:
	g.cine_shot(Vector3(0.55, Y0 + 1.72, -61.55), Vector3(-0.15, Y0 + 1.12, -65.3), 48.0)

func _bart(p: Peeves) -> Node3D:
	var b := HdProps.make("Falscher_Bart", Vector3.ZERO, 0.0, { "scale": 0.6 })
	var sk: Skeleton3D = p.hd.sk if p.hd else null
	if sk == null or sk.find_bone("head") < 0:
		p.model.add_child(b)
		b.position = Vector3(0, 1.1, 0.15)
		return b
	var zu := Transform3D.IDENTITY
	var k: Node = sk
	while k != p.model and k is Node3D:
		zu = (k as Node3D).transform * zu
		k = k.get_parent()
	var c := Vector3.ZERO
	for e in ["eye.L", "eye.R"]:
		c += zu * sk.get_bone_global_rest(sk.find_bone(e)).origin * 0.5
	var ba := BoneAttachment3D.new()
	ba.bone_name = "head"
	sk.add_child(ba)
	ba.add_child(b)
	b.transform = (zu * sk.get_bone_global_rest(sk.find_bone("head"))).affine_inverse() * Transform3D(b.transform.basis, c + Vector3(0, -0.075, 0.012))
	return b

func _gespraech(b: Dictionary, nr: int) -> void:
	var ui: GameUI = g.ui
	var n: Node3D
	var kopf := 1.55
	var hoch := 0.0
	var hocker: Node3D = null
	if b.f == "":
		var p := Peeves.new()
		_ding(p, BEWERBER + Vector3(0, 0.22, 0))
		p.look_at_target = g.filch
		_bart(p)
		n = p
		kopf = 1.35
	else:
		var m := _mann(b.id, b.f, BEWERBER, 0.0, b.nm)
		if b.id == "winky":                      # sonst sieht man hinter dem Tisch nur die Ohren
			hoch = 0.46
			hocker = _ding(HdProps.make("Hocker", Vector3.ZERO, 0.2, { "scale": hoch / HdProps.size("Hocker").y }), BEWERBER)
			m.ground = func(_x, _z, _y, _n = false): return Y0 + hoch
			m.global_position.y = Y0 + hoch
		m.rig.idle_type = "listen"
		n = m
		kopf = m.head_h * 0.90 + hoch
	g.place_actor(g.cat, BEWERBER + Vector3(2.2, 0, 1.2), -1.8)
	_blick_tisch()
	if ui.fade_rect.color.a > 0.5:
		await ui.fade(0.0, 0.3)
	g.audio.play("paper", -6.0)
	await _sag([["filch", "%s! %s" % [["ERSTER", "NÄCHSTER", "NÄCHSTER", "NÄCHSTER", "NÄCHSTER", "LETZTER"][nr - 1], b.nm]]] + b.hallo)
	var offen := [0, 1, 2, 3, 4]
	var notiz := ""
	var sachen: Array = []
	for k in 3:
		var c: int = await _wahl("%s" % b.nm, offen.map(func(x): return PROBEN[x]), "[i]%s[/i]\n%sPrüfung %d von 3:" % [b.brief, notiz, k + 1])
		var w: int = offen[c]
		offen.remove_at(c)
		_nah(w, kopf)
		match w:
			1:
				if n is Npc:
					(n as Npc).rig.idle_type = "talk"
			2:
				var x := -1.02
				for s in b.sachen:
					if HdProps.has(s):
						sachen.append(_ding(HdProps.make(s, Vector3.ZERO, 0.5 + x), Vector3(x, Y0 + 0.823, -64.12)))
						x += 0.27
				g.audio.play("clank", -10.0, 1.2)
			4:
				g.place_actor(g.cat, BEWERBER + Vector3(0.62, 0, 0.42), -2.2)
				g.audio.play("meow", -10.0, 0.9 if b.id == "peeves" else 1.1)
		await _sag(b.p[w])
		notiz += "✓ %s\n" % PROBEN[w]
		if n is Npc:
			(n as Npc).rig.idle_type = "listen"
		_blick_tisch()
	var u: int
	if auto:
		u = int(b.g) if randf() >= fehler else randi() % 6
		await _warte(0.1)
	else:
		u = await _wahl("Dein Urteil", GRUND, "[i]%s[/i]" % b.nm)
	g.audio.play("stempel", -4.0)
	await _warte(0.3)
	var gut: bool = u == int(b.g)
	if gut:
		richtig += 1
		g.audio.play("success", -10.0)
		if u != 5:
			await _sag([["filch", GRUND[u]]] + b.raus)
		else:
			await _sag(b.raus)
	elif int(b.g) == 5:
		await _sag([["filch", GRUND[u]], ["tillyg", "… Na gut. Auf Wiedersehen, Mr. Filch."], ["erzaehler", "Mrs. Norris setzte sich vor die Tür und ließ niemanden mehr hinaus. Eine Stunde lang."], ["filch", "Süße. SÜSSE. Weg da. … Wirklich? DIE? … Na schön. Zur PROBE!"]])
	elif u == 5:
		g.audio.play("fail", -8.0)
		await _sag([["filch", "Du fängst sofort an."], ["erzaehler", b.fehl], ["filch", "RAUS!"]])
	else:
		await _sag([["filch", GRUND[u]], ["erzaehler", "%s ging, blieb aber an der Tür noch einmal stehen und sah beleidigt aus. Das war es nämlich gar nicht. Raus musste er trotzdem." % b.nm if b.id != "winky" else "Winky ging, sah aber beleidigt aus. Das war es nämlich gar nicht. Raus musste sie trotzdem."]])
	if n is Peeves:
		g.audio.play("lachen1", -4.0, 1.3)
	await ui.fade(1.0, 0.25)
	if hocker:
		sachen.append(hocker)
	for s in sachen:
		dinge.erase(s)
		s.queue_free()
	if b.id != "tillyg":
		if n is Npc:
			_fort(b.id)
		else:
			dinge.erase(n)
			n.queue_free()
		await _warte(0.2)
		_blick_tisch()
		await ui.fade(0.0, 0.25)

func _nah(w: int, kopf: float) -> void:
	var B := BEWERBER
	match w:
		0: g.cine_shot(Vector3(0.85, Y0 + 0.62, -64.55), B + Vector3(0.02, 0.12, 0.05), 34.0)
		1: g.cine_shot(Vector3(0.25, Y0 + kopf * 0.95, -63.85), B + Vector3(0, kopf * 0.66, 0.15), 40.0)
		2: g.cine_shot(Vector3(-0.45, Y0 + 1.42, -63.30), Vector3(-0.74, Y0 + 0.84, -64.14), 50.0)
		3: g.cine_shot(Vector3(-0.35, Y0 + kopf + 0.04, -63.9), B + Vector3(0, kopf * 0.97, 0.05), 32.0)
		4: g.cine_shot(Vector3(1.75, Y0 + 0.80, -64.55), B + Vector3(0.42, 0.40, 0.25), 44.0)

# ---------------------------------------------------------------- 2. Der Schlüsselbund
func _schluessel() -> void:
	var ui: GameUI = g.ui
	await ui.show_card("Der Schlüsselbund", "Lektion eins", "Acht Schlüssel, die man kennen muss. Die anderen hundertfünfunddreißig ergeben sich.", 2.8 if not schnell else 0.1)
	var T := Vector3(0.9, Y0, -61.6)
	g.place_actor(g.filch, T + Vector3(-0.42, 0, 0), PI)
	g.place_actor(g.cat, T + Vector3(-1.2, 0, -0.5), PI)
	var ti := _mann("tillyg", "h_tilly", T + Vector3(0.42, 0, -0.05), PI + 0.15, "Tilly Butterblum")
	ti.rig.idle_type = "listen"
	var kam := T + Vector3(0, 1.62, -2.35)
	var mitte := T + Vector3(0, 1.36, -1.05)
	g.cine_begin()
	g.cine_shot(kam, T + Vector3(0, 1.40, 0), 46.0)
	var stange := _ding(HdProps.make("Schl_Stange", Vector3.ZERO), mitte)
	var lampe := OmniLight3D.new()
	lampe.light_color = Color(1.0, 0.86, 0.66)
	lampe.light_energy = 2.3
	lampe.omni_range = 3.2
	_ding(lampe, kam + Vector3(-0.5, 0.35, 0.1))
	var teile: Array = []
	for i in 8:
		var o := HdProps.make(BUND[i][0], Vector3.ZERO, PI, { "scale": 1.55 })
		_ding(o, mitte)
		teile.append(o)
	var platz: Array = range(8)            # welcher Schlüssel hängt an Platz i
	var haeng := func(i: int) -> Vector3: return mitte + Vector3(0.525 - i * 0.15, -0.012, 0)     # die Kamera schaut nach +z: links ist +x
	for i in 8:
		teile[platz[i]].global_position = haeng.call(i)
	await ui.fade(0.0, 0.6)
	await _sag([["filch", "Pass auf. Ich sag's EINMAL."], ["tillyg", "Darf ich mitschreiben?"], ["filch", "Wer mitschreibt, hat den Schlüssel in der falschen Hand."]])
	g.cine_shot(kam, T + Vector3(0, 1.20, 0), 46.0)          # die Schlüssel über das Textfeld heben
	for i in 8:
		teile[i].global_position = haeng.call(i) + Vector3(0, 0.03, -0.16)
		g.audio.play("clank", -14.0, 1.3 + i * 0.05)
		await _sag([["filch", "%s: %s" % [String(BUND[i][1]).to_upper(), BUND[i][2]]]])
		teile[i].global_position = haeng.call(i)
	await _sag([["tillyg", "Und wenn ich einen verwechsle?"], ["filch", "Dann ertrinkt einer. Oder verhungert. Oder WÄCHST."], ["filch", "So. Und jetzt bin ich die Leute."]])
	g.cine_shot(kam, T + Vector3(0, 1.40, 0), 46.0)
	ui.cine_hint.visible = false                               # hier gibt es nichts zu überspringen
	_kopfzeile()
	_anzeige_kopf("Zeit", Color(0.95, 0.72, 0.28))
	_hinweis_fest("%s / %s: Schlüssel wählen   ·   %s: nehmen" % [taste("move_l"), taste("move_r"), taste("interact")])
	var rufe: Array = range(8)
	rufe.shuffle()
	var extra: Array = range(8)
	extra.shuffle()
	rufe.append_array(extra.slice(0, 2))
	var var_alt := {}
	var wahl8 := 3
	var a_t := 0.0
	for r in rufe.size():
		var soll: int = rufe[r]
		var ruf: Array = BUND[soll][3][0 if not var_alt.has(soll) else 1]
		if not var_alt.has(soll):
			var v := randi() % 2
			ruf = BUND[soll][3][v]
			var_alt[soll] = v
		else:
			ruf = BUND[soll][3][1 - int(var_alt[soll])]
		if r % 2 == 0:                          # der Bund klimpert: alles neu gemischt
			platz.shuffle()
			g.audio.play("clank", -8.0, 1.5)
		var frist: float = lerpf(13.0, 8.0, r / 9.0) * g.schwer(1.4, 0.8)
		var t := 0.0
		var versuch := 0
		var fertig := false
		_ruf_text("%s: „%s“" % [ruf[0], ruf[1]])
		a_t = randf_range(0.6, 1.4)
		g.control_lock = false
		var alt := { "l": true, "r": true, "e": true }
		while not fertig:
			var dt := await _bild_cine()
			if dt <= 0.0:
				continue
			t += dt
			uhr += dt
			var l := Input.is_action_pressed("move_l")
			var re := Input.is_action_pressed("move_r")
			var e := Input.is_action_pressed("interact")
			if auto:
				a_t -= dt
				l = false; re = false; e = false
				if a_t <= 0.0:
					a_t = 0.22
					alt = { "l": false, "r": false, "e": false }
					var ziel := platz.find(soll)
					if wahl8 != ziel and randf() > fehler * 0.4:
						l = wahl8 > ziel
						re = wahl8 < ziel
					else:
						e = true
			if l and not alt.l:
				wahl8 = posmod(wahl8 - 1, 8)
				g.audio.play("click", -14.0, 1.2)
			if re and not alt.r:
				wahl8 = posmod(wahl8 + 1, 8)
				g.audio.play("click", -14.0, 1.2)
			if e and not alt.e:
				versuch += 1
				if int(platz[wahl8]) == soll:
					bund_ok += 1
					g.audio.play("schalter", -4.0)
					g.audio.play("success", -14.0, 1.2)
					_ruf_text("„%s! Richtig!“" % String(BUND[soll][1]))
					fertig = true
				else:
					fehlgriffe += 1
					g.audio.play("fail", -10.0)
					t += frist * 0.25
					_ruf_text("%s: „%s“\nFilch: „%s“" % [ruf[0], ruf[1], NICHT_DER[randi() % 4] % ("der Schlüssel für: " + String(BUND[int(platz[wahl8])][1]))])
			alt = { "l": l, "r": re, "e": e }
			if t >= frist and not fertig:
				g.audio.play("splat", -6.0)
				_ruf_text("Zu spät! „%s wär's gewesen! %s“" % [BUND[soll][1], ["Jetzt ist er nass.", "Hörst du das? Nein? EBEN.", "Tja. Der wird vermisst."][randi() % 3]])
				fehlgriffe += 1
				fertig = true
			for i in 8:
				var o: Node3D = teile[platz[i]]
				var z: Vector3 = haeng.call(i)
				if i == wahl8:
					z += Vector3(0, 0.045, -0.13)
				o.global_position = o.global_position.lerp(z, minf(1.0, dt * 14.0))
				o.rotation = Vector3(0, PI + (sin(uhr * 3.0) * 0.28 if i == wahl8 else 0.0), sin(uhr * 2.0 + i) * 0.02)
				var gr := 1.55 * (1.18 if i == wahl8 else 1.0)
				o.scale = o.scale.lerp(Vector3.ONE * gr, minf(1.0, dt * 12.0))
			_b_a.value = 100.0 * (1.0 - t / frist)
			_z.text = "Notfall %d von %d   ·   gerettet: %d" % [r + 1, rufe.size(), bund_ok]
		g.control_lock = true
		await _warte(1.2)
	ui.cine_hint.visible = true
	pk["Schlüssel"] = clampi(int(round(bund_ok * 2.5)), 0, 25)
	_hud_weg()
	await _sag([["filch", "Gut. Du hast %s." % ("keinen einzigen verwechselt. Verdächtig" if fehlgriffe == 0 else ("fast nichts verwechselt" if fehlgriffe <= 3 else "SEHR viel verwechselt"))], ["tillyg", "Und wofür sind die anderen hundertfünfunddreißig?"], ["filch", "…"], ["filch", "Hab ich mich nie getraut zu fragen."]])
	await ui.fade(1.0, 0.5)
	for o in teile + [stange, lampe]:
		dinge.erase(o)
		o.queue_free()
	_fort("tillyg")
	g.cine_end()

# Zeit läuft, auch während der Nahaufnahme
func _bild_cine() -> float:
	await g.get_tree().process_frame
	if g.state != "play" or g.ui.dialog_active:
		return 0.0
	return minf(g.get_process_delta_time(), 0.05)

func _kopfzeile() -> void:
	_hud_weg()
	_hud = Control.new()
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.ui.full.add_child(_hud)

func _anzeige_kopf(a: String, fa: Color) -> void:
	var ui: GameUI = g.ui
	_kopf = PanelContainer.new()
	_kopf.add_theme_stylebox_override("panel", ui.dark(0.80))
	_kopf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(_kopf, Control.PRESET_CENTER_TOP, -235, 16, 235, 96)
	_hud.add_child(_kopf)
	var v := VBoxContainer.new()
	_kopf.add_child(v)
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

var _ruf_l: Label
func _ruf_text(t: String) -> void:
	if _ruf_l == null or not is_instance_valid(_ruf_l) or _ruf_l.get_parent() != _hud:
		_ruf_l = g.ui.lbl(28, Color(1.0, 0.95, 0.82), g.ui.font_b)
		_ruf_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_ruf_l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		_ruf_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		g.ui.outline(_ruf_l, 9)
		g.ui.place(_ruf_l, Control.PRESET_CENTER_BOTTOM, -620, -210, 620, -100)
		_hud.add_child(_ruf_l)
	_ruf_l.text = t

func _hinweis_fest(t: String) -> void:
	var l: Label = g.ui.lbl(20, Color(0.94, 0.88, 0.72), g.ui.font_i)
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	g.ui.outline(l, 7)
	g.ui.place(l, Control.PRESET_CENTER_BOTTOM, -500, -84, 500, -52)
	_hud.add_child(l)

# ---------------------------------------------------------------- 3. Nachtwache: Filch spielt den Schüler
const NAH := 4.0
const FERN := 7.4
const W_NAH := 0.40
const W_FERN := 0.66

func _faecher(r0: float, r1: float, w0: float, w1: float, farbe: Color) -> MeshInstance3D:
	# Lichtkegel auf dem Boden: innen r0, außen r1; w0/w1 = halber Winkel (für den Rand: ausgesparter innerer Kegel)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pt := func(r: float, w: float) -> Vector3: return Vector3(sin(w) * r, 0, cos(w) * r)
	var feld := func(ra: float, rb: float, wa: float, wb: float) -> void:
		for i in 14:
			var a := lerpf(wa, wb, i / 14.0)
			var b := lerpf(wa, wb, (i + 1) / 14.0)
			for p in [pt.call(ra, a), pt.call(rb, a), pt.call(rb, b), pt.call(ra, a), pt.call(rb, b), pt.call(ra, b)]:
				st.add_vertex(p)
	if w0 <= 0.0:
		feld.call(r0, r1, -w1, w1)
	else:
		feld.call(r0, r1, -w1, w1)
		feld.call(0.6, r0, -w1, -w0)
		feld.call(0.6, r0, w0, w1)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = farbe
	m.disable_receive_shadows = true
	st.set_material(m)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

func _tilly_nacht(p: Vector3) -> Npc:
	var ti := _mann("tillyg", "h_tilly", p, PI, "Tilly Butterblum")
	ti.look_target = null
	ti.in_hand(HdProps.make("Sturmlaterne", Vector3.ZERO, 0.0, { "scale": 0.8 }), Vector3(0, -0.20, 0.02))
	_licht = SpotLight3D.new()
	_licht.light_color = Color(1.0, 0.80, 0.50)
	_licht.light_energy = 7.0
	_licht.spot_range = 10.5
	_licht.spot_angle = 36.0
	_licht.spot_attenuation = 0.8
	_licht.shadow_enabled = true
	_ding(_licht, p + Vector3.UP * 1.25)
	_flaeche = _faecher(0.6, NAH, 0.0, W_NAH, Color(1.0, 0.55, 0.25, 0.20))
	_flaeche2 = _faecher(NAH, FERN, W_NAH, W_FERN, Color(1.0, 0.86, 0.35, 0.13))
	_ding(_flaeche, p + Vector3.UP * 0.03)
	_ding(_flaeche2, p + Vector3.UP * 0.025)
	t_yaw = PI
	t_soll = 0.0
	_runde = { "z": "geht", "t": 0.0, "ri": -1.0, "ver": 1.35, "sw": 0.0, "von": -58.0, "bis": -24.5 }
	return ti

func _tilly_zeit(ti: Npc, dt: float) -> void:
	_runde.t += dt
	_runde.sw += dt
	var p := ti.global_position
	match String(_runde.z):
		"geht":
			if ti.arrived():
				ti.go([Vector3(clampf(p.x + randf_range(-1.2, 1.2), -1.4, 1.4), 0, clampf(p.z + _runde.ri * 5.0, _runde.von, _runde.bis))], _runde.ver)
			if (p.z <= _runde.von + 0.6 and _runde.ri < 0.0) or (p.z >= _runde.bis - 0.6 and _runde.ri > 0.0):
				_runde.ri = -_runde.ri
				_runde.z = "schaut"
				_runde.t = 0.0
				ti.go([], 0.0)
			elif _runde.t > 7.0:
				_runde.z = "schaut"
				_runde.t = 0.0
				ti.go([], 0.0)
				if randf() < 0.35 * _runde.ver:
					_runde.ri = -_runde.ri
		"schaut":
			if _runde.t > 1.7:
				_runde.z = "geht"
				_runde.t = 0.0
		"horcht":
			if ti.arrived():
				_runde.z = "schaut"
				_runde.t = 0.0
	var soll := t_yaw
	if String(_runde.z) == "schaut":
		soll = PI if _runde.ri < 0.0 else 0.0
	elif ti.speed > 0.1:
		soll = ti.yaw
	t_yaw = lerp_angle(t_yaw, soll, minf(1.0, dt * 3.2))
	if String(_runde.z) == "schaut":
		ti.face(t_yaw)
	t_soll = sin(_runde.sw * (1.5 if String(_runde.z) == "schaut" else 0.8)) * (0.42 if String(_runde.z) == "schaut" else 0.22)
	var y := t_yaw + t_soll
	_licht.global_position = p + Vector3(sin(y) * 0.35, 1.25, cos(y) * 0.35)
	_licht.rotation = Vector3(-0.17, y + PI, 0)
	for f in [_flaeche, _flaeche2]:
		f.global_position = Vector3(p.x, f.global_position.y, p.z)
		f.rotation.y = y

# 0 = dunkel, 1 = Lichtkante, 2 = mitten im Licht
func _im_licht(ti: Npc, wo: Vector3) -> int:
	var d := wo - ti.global_position
	d.y = 0.0
	var l := d.length()
	if l > FERN:
		return 0
	var w := absf(wrapf(atan2(d.x, d.z) - t_yaw - t_soll, -PI, PI))
	if l < 0.8 or (l < NAH and w < W_NAH):
		return 2
	return 1 if w < W_FERN else 0

func _husten(ti: Npc) -> void:
	g.audio.play("roecheln", -8.0, 1.5)
	g.bubble(g.filch, ["Öchö!", "Ähem!", "*hüstel*"][randi() % 3], 1.2, 2.1)
	var p: Vector3 = g.filch.global_position
	if ti.global_position.distance_to(p) < 17.0:
		_runde.z = "horcht"
		_runde.t = 0.0
		_runde.ri = -1.0 if p.z < ti.global_position.z else 1.0
		ti.go([Vector3(clampf(p.x, -2.2, 2.2), 0, p.z)], 2.1)
		ti.say_bubble(["Wer ist da?!", "HA! Ich hab dich gehört!", "Hallo? Aufsicht!"][randi() % 3], 1.8)

func _nachtwache() -> void:
	var ui: GameUI = g.ui
	g._set_sky("night")
	g.dark_level = true
	await ui.show_card("Nachtwache", "Lektion zwei", "Es sind Ferien. Kein Schüler im Schloss. Also muss jemand anderes der Schüler sein.", 3.0 if not schnell else 0.1)
	var ti := _tilly_nacht(Vector3(0.6, 0, -31.5))
	ti.yaw = 0.0
	ti.rig.idle_type = "listen"
	_flaeche.visible = false
	_flaeche2.visible = false
	g.place_actor(g.filch, Vector3(-0.3, 0, -30.2), PI)
	g.place_actor(g.cat, Vector3(0.7, 0, -29.6), PI)
	_licht.global_position = Vector3(1.6, 1.9, -29.0)
	_licht.look_at(Vector3(0.1, 1.2, -31.2))
	_licht.light_energy = 1.6                 # nur fürs Gespräch, danach kommt die Laterne neu
	g.cine_begin()
	g.cine_shot(Vector3(2.3, 1.55, -29.6), Vector3(0.1, 1.25, -31.0), 44.0)
	await ui.fade(0.0, 0.6)
	await _sag([["filch", "Nachts laufen die Bälger herum. Und du musst sie KRIEGEN."], ["tillyg", "Aber es ist keiner da."], ["filch", "Doch. ICH. Ich bin jetzt der Schüler."], ["tillyg", "… Sie, Mr. Filch?"], ["filch", "Ich hab denen dreiunddreißig Jahre zugesehen. Ich weiß, wie das GEHT."],
		["erzaehler", "Wer sofort erwischt wird, lehrt nichts. Wer nie erwischt wird, auch nicht. Die Kunst ist: am RAND des Lichts bleiben. Huschen, rascheln, wegducken, bis sie ganz aufgeregt ist. Und sich dann fangen lassen."], ["filch", "Verrat das NIE jemandem."]])
	await ui.fade(1.0, 0.4)
	g.cine_end()
	_fort("tillyg")
	for lekt in 2:
		await _lektion(lekt)
	await _lektion_kinder()
	pk["Nachtwache"] = clampi(int(pk.get("Nachtwache", 0)), 0, 30)

func _aufraeumen_nacht() -> void:
	for o in [_licht, _flaeche, _flaeche2]:
		if o and is_instance_valid(o):
			dinge.erase(o)
			o.queue_free()
	_fort("tillyg")

func _lektion(nr: int) -> void:
	var ui: GameUI = g.ui
	var ti := _tilly_nacht(Vector3(0, 0, -30.0))
	_runde.ver = [1.25, 1.75][nr]
	g.place_actor(g.filch, Vector3(1.6, 0, -40.5), 0.0)
	g.place_actor(g.cat, Vector3(-3.0, 0, -23.2), PI)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	ui.show_hud(true)
	_kopfzeile()
	_anzeige_kopf("Jagdfieber", Color(0.95, 0.60, 0.22))
	_tafel("[b]%s[/b]\nBleib im gelben Rand ihres Lichts, bis Tilly Jagdfieber hat. Im orangen Licht sieht sie dich sofort.\n%s: hüsteln, dann kommt sie." % [["Der Schüler Filch", "Noch mal, schneller!"][nr], taste("interact")])
	await ui.fade(0.0, 0.5)
	_hinweis(["Erst aufregen. DANN erwischen lassen.", "Jetzt rennt sie fast. Gut so."][nr], 3.0)
	g.control_lock = false
	spannung = 0.0
	var t := 0.0
	var licht := 0.0
	var fern := 0.0
	var fr := 0
	var alt_e := true
	var hust := 0.0
	var spr := 0.0
	var gefangen := false
	var gemeldet := false
	while not gefangen and fr < 3 and t < 110.0:
		var dt := await _bild()
		if dt <= 0.0:
			continue
		t += dt
		hust -= dt
		spr -= dt
		_tilly_zeit(ti, dt)
		var fp: Vector3 = g.filch.global_position
		if auto:
			_auto_rand(ti, dt)
			fp = g.filch.global_position
		var s := _im_licht(ti, fp)
		var e := Input.is_action_pressed("interact")
		if auto:
			e = fern > 2.0
			alt_e = false
		if e and not alt_e and hust <= 0.0:
			hust = 2.5
			_husten(ti)
		alt_e = e
		if s == 1:
			fern = 0.0
			spannung += dt * (15.0 + (5.0 if g.filch.speed > 0.5 or auto else 0.0)) * g.schwer(1.35, 0.85)
			if spr <= 0.0:
				spr = 3.2
				ti.say_bubble(ZIMPER[randi() % 4], 2.0)
		else:
			fern += dt
			spannung -= dt * 2.2 * g.schwer(0.5, 1.3)
		licht = licht + dt if s == 2 else maxf(0.0, licht - dt * 2.0)
		spannung = clampf(spannung, 0.0, 100.0)
		if spannung >= 100.0 and not gemeldet:
			gemeldet = true
			g.audio.play("success", -10.0)
			_tafel("[b]Jetzt!![/b]\nTilly hat Jagdfieber. Lauf ihr ins orange Licht!")
			_hinweis("JETZT erwischen lassen!", 2.5)
		if gemeldet:
			spannung = 100.0
		if licht > (0.12 if gemeldet else 0.35 * g.schwer(1.6, 0.8)):
			if gemeldet:
				gefangen = true
			else:
				fr += 1
				licht = 0.0
				await _zu_frueh(ti, fr)
		_b_a.value = spannung
		_z.text = ("Lass dich fangen!" if gemeldet else "Lichtkante!" if s == 1 else "zu nah!" if s == 2 else "zu weit weg")
	g.control_lock = true
	_hud_weg()
	frueh += fr
	ti.go([], 0.0)
	ti.face_point(g.filch.global_position)
	if gefangen:
		gefasst += 1
		g.audio.play("alert", -4.0)
		pk["Nachtwache"] = int(pk.get("Nachtwache", 0)) + maxi(3, 8 - fr * 2 - (1 if t > 75.0 else 0))
		await _sag([[["tillyg", "HAB ICH SIE! Schüler NICHT im Bett!"], ["filch", "Ich … äh … hab mich VERLAUFEN, Miss!"], ["tillyg", "Das sagen sie alle!"], ["filch", "HA! Genau! GENAU so!"]], [["tillyg", "STEHEN BLEIBEN! ALLE BEIDE!"], ["filch", "Ich bin EINER."], ["tillyg", "Das wusste ich im Dunkeln nicht!"], ["filch", "… Das ist SEHR gut. Das schreib ich mir auf."]]][nr])
	else:
		pk["Nachtwache"] = int(pk.get("Nachtwache", 0)) + 2
		await _sag([["tillyg", "Mr. Filch? Ich glaub, ich hab's noch nicht verstanden."], ["filch", "Macht nichts. Ich hab dafür auch elf Jahre gebraucht."]])
	await ui.fade(1.0, 0.4)
	ui.show_hud(false)
	_aufraeumen_nacht()

func _auto_rand(ti: Npc, dt: float) -> void:
	var a: Actor = g.filch
	var y := t_yaw
	var r := 5.6 if spannung < 100.0 else 2.6
	if randf() < fehler * 0.01:
		r = 2.0
	var ziel := ti.global_position + Vector3(sin(y) * r, 0, cos(y) * r)
	ziel.x = clampf(ziel.x, FLUR.position.x, FLUR.end.x)
	ziel.z = clampf(ziel.z, FLUR.position.y, FLUR.end.y)
	var d := ziel - a.global_position
	d.y = 0.0
	if d.length() > 0.15:
		a.global_position += d.normalized() * minf(d.length(), dt * 4.6)
		a.yaw = atan2(d.x, d.z)

func _zu_frueh(ti: Npc, fr: int) -> void:
	g.control_lock = true
	g.audio.play("alert", -8.0)
	ti.go([], 0.0)
	ti.face_point(g.filch.global_position)
	ti.say_bubble(["Hab Sie! … Das war aber leicht.", "Sie standen mitten im Licht, Mr. Filch.", "Soll ich so tun, als hätt ich nichts gesehen?"][mini(fr - 1, 2)], 2.4)
	_hinweis("Zu früh! So lernt sie nichts. Noch mal.", 2.2)
	await _warte(1.9)
	await g.ui.fade(1.0, 0.25)
	spannung = maxf(0.0, spannung - 35.0)
	var hz := ti.global_position.z
	var neu := hz - 11.0 if hz > -41.0 else hz + 11.0
	g.place_actor(g.filch, Vector3(1.6, 0, clampf(neu, -58.5, -24.5)), 0.0 if neu < hz else PI)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	_runde.z = "schaut"
	_runde.t = 0.0
	await g.ui.fade(0.0, 0.25)
	g.control_lock = false

# Dritte Runde: zwei ECHTE Kinder. Filch sieht sie, Tilly nicht. Er darf nichts sagen.
func _lektion_kinder() -> void:
	var ui: GameUI = g.ui
	var ti := _tilly_nacht(Vector3(0, 0, -30.0))
	_runde.von = -37.0
	_runde.ver = 1.2
	var kinder: Array = []
	var ort := 0
	for i in 2:
		var k := _mann("kind%d" % i, ["kid1", "kid4"][i], NISCHE[0] + Vector3(0.1, 0, i * 0.75 - 0.4), PI / 2, "Zwei Kinder")
		k.look_target = null
		kinder.append(k)
	g.place_actor(g.filch, Vector3(1.4, 0, -40.0), PI)
	g.place_actor(g.cat, Vector3(-3.0, 0, -23.2), PI)
	g.cine_begin()
	g.cine_shot(Vector3(1.2, 1.7, -40.6), NISCHE[0] + Vector3(0, 0.8, 0), 40.0)
	await ui.fade(0.0, 0.5)
	await _sag([["filch", "…"], ["filch", "Moment. Das bin nicht ich."], ["erzaehler", "Zwei Kinder. Nachts. In den FERIEN. Vermutlich die Enkel von irgendwem. Dreiunddreißig Jahre Instinkt brüllen: SCHNAPP SIE DIR."], ["filch", "Nein. NEIN. Das muss SIE machen."]])
	g.cine_end()
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	ui.show_hud(true)
	_kopfzeile()
	_anzeige_kopf("Nacht", Color(0.50, 0.62, 0.95))
	_tafel("[b]Tillys erster Fang[/b]\nLock Tilly zu den Kindern: %s hüsteln, wo sie vorbeikommen soll. Nicht zu nah an die Kinder, sonst laufen sie weg! Und selbst aus dem Licht." % taste("interact"))
	g.control_lock = false
	var dauer: float = 85.0 * g.schwer(1.3, 0.85)
	var t := 0.0
	var alt_e := true
	var hust := 0.0
	var seh := 0.0
	var ruhe := 0.0
	var tadel := 0
	var tad_t := 0.0
	var da := false
	var mk = null
	while t < dauer and not da:
		var dt := await _bild()
		if dt <= 0.0:
			continue
		t += dt
		hust -= dt
		tad_t -= dt
		ruhe += dt
		_tilly_zeit(ti, dt)
		var fp: Vector3 = g.filch.global_position
		var mitte: Vector3 = (kinder[0].global_position + kinder[1].global_position) * 0.5
		if mk == null:
			_marke("kinder", mitte, 1.9)
			mk = ort
		elif mk != ort and kinder[0].arrived():
			_marke("kinder", NISCHE[ort], 1.9)
			mk = ort
		var e := Input.is_action_pressed("interact")
		if auto:
			var ziel: Vector3 = NISCHE[ort] + Vector3(0, 0, -5.4 if ort < 2 else 5.4)
			ziel.x = 0.0
			if randf() < fehler * 0.02:
				ziel = NISCHE[ort]
			var d: Vector3 = ziel - fp
			d.y = 0.0
			if d.length() > 0.2:
				g.filch.global_position += d.normalized() * minf(d.length(), dt * 3.4)
				g.filch.yaw = atan2(d.x, d.z)
			e = d.length() < 0.8 and hust < -2.0
			alt_e = false
		if e and not alt_e and hust <= 0.0:
			hust = 2.5
			_husten(ti)
			if fp.distance_to(mitte) < 4.4:
				ruhe = 99.0
		alt_e = e
		if (fp.distance_to(mitte) < 2.8 and ruhe > 1.5) or ruhe > 20.0:
			ruhe = 0.0
			var best := ort
			var bd := -1.0
			for i in 4:
				var q: float = (NISCHE[i] as Vector3).distance_to(fp)
				if i != ort and q > bd:
					bd = q
					best = i
			ort = best
			for i in 2:
				(kinder[i] as Npc).go([NISCHE[ort] + Vector3(0, 0, i * 0.75 - 0.4)], 3.0)
			if fp.distance_to(mitte) < 5.0:
				kinder[0].say_bubble(["Filch! WEG!", "Der ist doch in RENTE!", "Leise! LEISE!"][randi() % 3], 1.8)
		var gesehen_k := 0
		for k: Npc in kinder:
			if _im_licht(ti, k.global_position) > 0:
				gesehen_k += 1
		seh = seh + dt if gesehen_k > 0 else maxf(0.0, seh - dt)
		if seh > 0.55:
			da = true
		if _im_licht(ti, fp) == 2 and tad_t <= 0.0 and not da:
			tad_t = 5.0
			tadel += 1
			ti.say_bubble("Mr. Filch, Sie stehen im Licht.", 2.0)
			_hinweis("Raus aus ihrem Licht!", 1.4)
		_b_a.value = 100.0 * (1.0 - t / dauer)
		_z.text = "Die Kinder stehen %s" % ("vor dir" if fp.distance_to(mitte) < 7.0 else "hinten im Gang" if mitte.z < fp.z else "weiter vorn")
	g.control_lock = true
	_hud_weg()
	_marke_weg("kinder")
	g.cine_begin()
	var km: Vector3 = (kinder[0].global_position + kinder[1].global_position) * 0.5
	for k: Npc in kinder:
		k.go([], 0.0)
	if da:
		gefasst += 1
		pk["Nachtwache"] = int(pk.get("Nachtwache", 0)) + maxi(6, 14 - tadel * 2)
	else:
		pk["Nachtwache"] = int(pk.get("Nachtwache", 0)) + 3
		await _sag([["erzaehler", "Am Ende setzte sich Mrs. Norris einfach vor die Kinder und schrie."]])
	var seite := 1.0 if km.x < 0.0 else -1.0
	ti.go([], 0.0)
	ti.global_position = km + Vector3(seite * 2.3, 0, 0.2)
	ti.face_point(km)
	t_yaw = atan2(km.x - ti.global_position.x, km.z - ti.global_position.z)
	t_soll = 0.0
	_licht.global_position = ti.global_position + Vector3(0, 1.45, 0)
	_licht.rotation = Vector3(-0.25, t_yaw + PI, 0)
	_flaeche.visible = false
	_flaeche2.visible = false
	for k: Npc in kinder:
		k.face_point(ti.global_position)
	g.place_actor(g.filch, km + Vector3(seite * 3.0, 0, 3.4), PI)
	g.filch.yaw = atan2(km.x - g.filch.global_position.x, km.z - g.filch.global_position.z)
	g.cine_shot(km + Vector3(seite * 2.6, 1.7, -3.0), km + Vector3(seite * 1.1, 0.95, 0.3), 50.0)
	g.audio.play("alert", -3.0)
	await _sag([["tillyg", "SCHÜLER! NICHT! IM BETT!"], ["kind", "AAAAAH!"], ["tillyg", "Namen! Beide! Und tretet euch die FÜSSE ab!"], ["kind", "J-ja, Miss!"]])
	g.cine_shot(g.filch.global_position + Vector3(-seite * 0.9, 1.72, -1.5), g.filch.global_position + Vector3(0, 1.58, 0), 34.0)
	await _sag([["filch", "…"], ["filch", "Das Echo. Hast du das ECHO gehört, Süße?"], ["erzaehler", "Er stand im Dunkeln, wo ihn niemand sah, und wischte sich das Auge. Mit dem Ärmel. Dem sauberen."]])
	await ui.fade(1.0, 0.6)
	g.cine_end()
	ui.show_hud(false)
	_aufraeumen_nacht()
	for i in 2:
		_fort("kind%d" % i)

# ---------------------------------------------------------------- 4. Das Abschiedsfest
const REDE := [
	["Alle sehen ihn an. Womit fängt er an?", [["„Wer hat hier GEKRÜMELT?“", 5, [["erzaehler", "Einen Moment war es still. Dann lachte McGonagall. Laut. Das hatte seit 1981 niemand mehr gehört."]]],
		["„Liebes Kollegium, hochverehrte …“", 1, [["flitwick", "Argus? Geht es Ihnen GUT?"]]],
		["Gar nichts sagen. Nur gucken.", 3, [["erzaehler", "Er guckte vier Minuten lang. Hagrid gestand in dieser Zeit drei Dinge."]]]]],
	["Und was sagt er zu dreiunddreißig Jahren?", [["„Vier Schulleiter, ein Basilisk, ein Krieg. Und KEINER hat sich die Füße abgetreten.“", 5, [["hagrid", "Da hat er recht."], ["erzaehler", "Alle sahen auf ihre Schuhe. Dann traten sie sich nacheinander ab. Auf dem Rasen."]]],
		["„Es war mir eine Ehre.“", 3, [["filch", "… Das hab ich nicht gesagt. Das war der WIND."]]],
		["„Früher hatten wir KETTEN.“", 1, [["mcgonagall", "Und deshalb machen wir jetzt eine kleine Pause."]]]]],
	["Und zum Schluss?", [["„Der Eimer mit dem Riss tropft links. Man muss ihn rechts tragen.“ (Er sieht dabei nur Tilly an.)", 5, [["tillyg", "Rechts tragen. Verstanden, Mr. Filch."], ["erzaehler", "Es war das Netteste, was er je zu jemandem gesagt hatte, der keine Katze war."]]],
		["„Ihr werdet mich noch VERMISSEN!“", 3, [["flitwick", "Tun wir schon. Es ist so UNHEIMLICH freundlich hier."]]],
		["„Wer den Kuchen fallen lässt, wischt.“", 3, [["hagrid", "Zu spät."]]]]],
]

func _abschied() -> void:
	var ui: GameUI = g.ui
	g._set_sky("dusk")
	g.dark_level = false
	await ui.show_card("Der Abschied", "Im Innenhof", "Es gibt Kuchen. Es gibt einen Korb. Es gibt kein Entkommen.", 2.8 if not schnell else 0.1)
	var M := Vector3(0.0, 0, -13.6)
	_ding(HdProps.make("Haustisch", Vector3.ZERO, 0.0, { "size": Vector3(2.4, 0.80, 0.85) }), M)
	_ding(HdProps.make("Speise_Torte", Vector3.ZERO, 0.0, { "scale": 1.5 }), M + Vector3(-0.55, 0.80, 0))
	_ding(HdProps.make("Abschiedskorb", Vector3.ZERO, 0.3), M + Vector3(0.45, 0.80, 0.02))
	for e in [["mcgonagall", "g_mcgonagall", Vector3(-1.75, 0, -0.6), 0.9, "Professor McGonagall"], ["flitwick", "g_flitwick", Vector3(-1.6, 0, 0.75), 1.6, "Professor Flitwick"],
			["hagrid", "g_hagrid", Vector3(1.9, 0, -0.9), -0.9, "Hagrid"], ["winky", "g_winky", Vector3(1.35, 0, 0.75), -1.9, "Winky"], ["tillyg", "h_tilly", Vector3(2.0, 0, 0.35), -1.6, "Tilly Butterblum"]]:
		var n := _mann(e[0], e[1], M + e[2], e[3], e[4])
		n.rig.idle_type = "listen"
	g.place_actor(g.filch, M + Vector3(0.0, 0, -1.15), 0.0)
	g.place_actor(g.cat, M + Vector3(-0.75, 0, 0.95), 0.5)
	g.cat.visible = true
	g.cine_begin()
	g.cine_shot(M + Vector3(-0.6, 1.95, 4.3), M + Vector3(0.05, 1.15, -0.4), 46.0)
	await ui.fade(0.0, 0.7)
	await _sag([["mcgonagall", "Lieber Argus. Das Kollegium hat zusammengelegt. Wollsocken, Zitronendrops und eine Flasche Essig, Jahrgang 1973."], ["filch", "Neunzehnhundertdrei… Das ist mein ERSTER."], ["hagrid", "Rede! REDE!"], ["filch", "Nein."], ["flitwick", "Rede!"], ["filch", "NEIN! … Na gut."]])
	g.cine_shot(M + Vector3(0.75, 1.62, 1.15), M + Vector3(-0.28, 1.45, -1.15), 40.0)
	rede = []
	for r in REDE:
		var opt: Array = r[1].duplicate()
		opt.shuffle()
		var c := 0
		if auto:
			for i in 3:
				if int(opt[i][1]) == 5 and randf() >= fehler:
					c = i
			await _warte(0.1)
		else:
			c = await _wahl(r[0], opt.map(func(x): return x[0]))
		rede.append(int(opt[c][1]))
		g.audio.play("applaus" if int(opt[c][1]) == 5 else "applaus_wenig", -10.0)
		await _sag(opt[c][2])
	var s := 0
	for x in rede:
		s += int(x)
	pk["Rede"] = clampi(s, 0, 15)
	g.cine_shot(M + Vector3(-0.6, 1.95, 4.3), M + Vector3(0.05, 1.15, -0.4), 46.0)
	await _sag([["tillyg", "Mr. Filch? Ich hab auch was für Sie."], ["erzaehler", "Es war ein Aufsatz. Drei Sätze, Kinderschrift, ein Klecks. ‚Was ich gestern gelernt habe. Von Tilly B., erste Klasse. Mr. Filch ist gar nicht böse. Er ist nur allein mit dem ganzen Boden.‘"], ["filch", "…"], ["filch", "Da ist ein FLECK drauf."], ["tillyg", "Ja, Mr. Filch."]])
	await ui.fade(1.0, 0.7)
	g.cine_end()
	for k in ["mcgonagall", "flitwick", "hagrid", "winky", "tillyg"]:
		_fort(k)
	for d in dinge.duplicate():
		if is_instance_valid(d) and d.global_position.distance_to(M) < 3.0:
			dinge.erase(d)
			d.queue_free()

# ---------------------------------------------------------------- 5. In Rente (etwa sieben Stunden lang)
func _rente() -> void:
	var ui: GameUI = g.ui
	g._set_sky("dusk")
	await ui.show_card("Der erste Tag in Rente", "Fünf Uhr früh", "Ein Koffer, eine Katze, ein Hof. Er muss nur noch durchgehen.", 3.0 if not schnell else 0.1)
	var flecken: Array = []
	for q in [Vector3(1.1, 0, -10.5), Vector3(-1.6, 0, -7.0), Vector3(0.6, 0, -3.4), Vector3(-2.4, 0, 0.6), Vector3(0.7, 0, 4.2), Vector3(-1.7, 0, 8.2), Vector3(0.9, 0, 11.6)]:
		var o := _ding(HdProps.make("Dreckhaufen", Vector3.ZERO, randf() * TAU, { "scale": randf_range(0.8, 1.1) }), q + Vector3(0, 0.005, 0))
		var e := { "o": o, "it": null }
		e.it = _it({ "pos": q + Vector3.UP * 0.4, "r": 1.7, "immer": true, "label": "Nur EINEN Wisch", "hold": 0.9, "on_done": func(): _wisch_weg(e, flecken) })
		flecken.append(e)
	g.place_actor(g.filch, Vector3(0.3, 0, -17.2), 0.0)
	g.place_actor(g.cat, Vector3(-0.8, 0, -17.8), 0.0)
	var koffer := HdProps.make("Koffer", Vector3.ZERO)
	_ding(koffer, Vector3(0.95, 0, -17.4))
	g.cine_begin()
	g.cine_shot(Vector3(2.4, 1.6, -13.4), Vector3(0.2, 1.15, -17.4), 44.0)
	await ui.fade(0.0, 0.8)
	await _sag([["filch", "So. Dann gehen wir mal. Bournemouth. Zu Pringles Schwester. Die hat TEPPICHBODEN, Süße."], ["norris", "…"], ["erzaehler", "Mrs. Norris setzte sich. Mitten ins Portal. Sie sah nicht aus wie eine Katze, die verreist."], ["filch", "Komm. … Komm schon. Ich geh jetzt. Siehst du? Ich GEHE."]])
	g.cine_end()
	dinge.erase(koffer)
	koffer.queue_free()
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	ui.show_hud(true)
	_tafel("[b]In Rente gehen[/b]\nQuer durch den Hof zum Tor. Du musst hier NICHTS mehr putzen.")
	_marke("tor", TOR)
	_kopfzeile()
	_hinweis("Er ist im Ruhestand. Der Dreck geht ihn nichts mehr an.", 3.5)
	g.control_lock = false
	var a_i := 0
	while g.filch.global_position.distance_to(TOR) > 2.2:
		var dt := await _bild()
		if dt <= 0.0:
			continue
		if auto:
			var ziel: Vector3 = TOR
			while a_i < flecken.size() and flecken[a_i].it == null:
				a_i += 1
			if a_i < flecken.size() and randf() >= 0.0:
				ziel = flecken[a_i].o.global_position
			var d: Vector3 = ziel - g.filch.global_position
			d.y = 0.0
			if ziel != TOR and d.length() < 1.0:
				_wisch_weg(flecken[a_i], flecken)
				await _warte(0.4)
			elif d.length() > 0.1:
				g.filch.global_position += d.normalized() * minf(d.length(), dt * 5.0)
				g.filch.yaw = atan2(d.x, d.z)
	g.control_lock = true
	_hud_weg()
	_marke_weg("tor")
	for e in flecken:
		if e.it != null:
			_weg(e.it)
			e.it = null
	if gewischt >= flecken.size():
		g.erfolge.gib("nachfolger_wisch", true)
	g.cine_begin()
	g.cine_shot(TOR + Vector3(-1.8, 1.6, 2.2), g.filch.global_position + Vector3(0, 1.2, -1.0), 48.0)
	await _sag([["filch", ["Kein einziges Mal gewischt. Ich bin ein freier Mann.", "Einmal. EINMAL. Das zählt nicht.", "Zweimal. Das war im Vorbeigehen."][gewischt] if gewischt < 3 else "%d Haufen. In Rente. Mit den HÄNDEN. Mutter hätte gelacht." % gewischt], ["erzaehler", "Am Tor drehte er sich um. Mrs. Norris saß immer noch im Portal, sehr klein und sehr gerade."]])
	entscheidung = await g.choose("Das Tor steht offen.", ["Umdrehen.", "Weitergehen. Jetzt erst recht."], "", false)
	g.control_lock = true
	if entscheidung == 1:
		await ui.fade(1.0, 0.5)
		await _sag([["erzaehler", "Er kam bis Hogsmeade. Dort saß er zwei Stunden auf einer Bank und sah einem Mann beim Fegen zu."], ["erzaehler", "Der Mann fegte GEGEN den Wind."], ["erzaehler", "Um acht Uhr war Filch wieder da. Den Besen des Mannes hatte er dabei."]])
	else:
		await ui.fade(1.0, 0.5)
	g.cine_end()
	# zurück am Portal
	g._set_sky("day")
	var ti := _mann("tillyg", "h_tilly", Vector3(1.0, 0, -17.6), 0.0, "Tilly Butterblum")
	ti.face(-0.25)
	ti.rig.idle_type = "talk"
	g.place_actor(g.filch, Vector3(0.2, 0, -15.6), PI)
	g.filch.yaw = PI - 0.4
	g.place_actor(g.cat, Vector3(-0.55, 0, -17.2), 0.2)
	g.cine_begin()
	g.cine_shot(Vector3(-2.7, 1.65, -14.6), Vector3(0.45, 1.2, -16.9), 44.0)
	await ui.fade(0.0, 0.7)
	await _sag([["tillyg", "Sie haben was vergessen, Mr. Filch."], ["filch", "Ich? Was denn?"], ["tillyg", "Ihre Schicht."], ["filch", "Ich bin in RENTE."], ["tillyg", "Von acht bis fünf ist meine. Steht im Vertrag. Aber da steht nichts von NACHTS. Und einer muss doch …"], ["filch", "Nachts."], ["tillyg", "Allein trau ich mich nicht, Mr. Filch."],
		["erzaehler", "Das war gelogen. Er wusste es. Sie wusste, dass er es wusste. Die Katze wusste es schon seit gestern."], ["filch", "Na ja. Bis du's KANNST. Ein paar Wochen."], ["norris", "Prrrrr."]])
	await ui.fade(1.0, 0.6)
	g._set_sky("night")
	_fort("tillyg")
	g.place_actor(g.filch, Vector3(0.4, 0, -33.0), 0.0)
	g.place_actor(g.cat, Vector3(-0.6, 0, -32.6), 0.0)
	g.filch.set_lantern_mode(0)
	g.cine_shot(Vector3(-1.4, 1.35, -28.6), Vector3(0.2, 1.1, -33.0), 46.0)
	await ui.fade(0.0, 0.8)
	await _sag([["erzaehler", "Tilly bekam den Tag. Er behielt die Nacht. Als Titel schlug man ihr ‚Stellvertretende Hausmeisterin‘ vor, aber die Stelle war schon besetzt. Von einer Katze."], ["erzaehler", "Aus den paar Wochen wurden elf Jahre. Gezählt hat sie niemand. Außer McGonagall."], ["filch", "So, Süße. Mal sehen, wer heute nicht im Bett ist."], ["norris", "Mrau."]])
	await ui.fade(1.0, 0.9)
	g.filch.set_lantern_mode(3)
	g.cine_end()
	g._set_sky("day")

func _wisch_weg(e: Dictionary, _alle: Array) -> void:
	if e.it == null:
		return
	_weg(e.it)
	e.it = null
	gewischt += 1
	g.audio.play("mop", -5.0)
	if is_instance_valid(e.o):
		dinge.erase(e.o)
		e.o.queue_free()
	g.bubble(g.filch, ["Nur der EINE.", "Der lag im WEG.", "Das war kein Putzen. Das war Gewohnheit.", "Wer macht denn so was?!", "Letzter. Ganz bestimmt.", "Und der da. Der SCHAUT mich an.", "So. JETZT ist gut."][mini(gewischt - 1, 6)], 2.2, 2.1)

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
	g.erfolge.gib("nachfolger", true)
	if p >= 85:
		g.erfolge.gib("nachfolger_punkte", true)
	if richtig == 6:
		g.erfolge.gib("nachfolger_nase", true)
	if bund_ok >= 10 and fehlgriffe == 0:
		g.erfolge.gib("nachfolger_bund", true)
	var pd: Dictionary = g._progress()
	var best := maxi(p, int(pd.get("nachfolger", 0)))
	pd["nachfolger"] = best
	g._store_progress(pd)
	Tagesheft.melden(g, "nachfolger", p)
	if g.dev_mode != "":
		print("DEV: Nachfolger %d Punkte %s, richtig %d, Schlüssel %d (%d Fehlgriffe), zu früh %d, gefasst %d, Rede %s, gewischt %d, Wahl %d" % [p, pk, richtig, bund_ok, fehlgriffe, frueh, gefasst, rede, gewischt, entscheidung])
	var info := ""
	for k in pk:
		info += "%s: [b]%d[/b]   " % [k, pk[k]]
	info += "\n\nBester Abschluss bisher: %d von 100" % best
	if g.dev_mode == "":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	ui.fade(0.0, 0.3)
	var c: int = await g.choose("Der Nachfolger: %d von 100" % p, ["Noch mal in Rente", "Hauptmenü"], info, false)
	g.control_lock = true
	am_ende = false
	if c == 1:
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
	await ui.fade(1.0, 0.3)
