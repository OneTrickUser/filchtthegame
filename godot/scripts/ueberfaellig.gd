# „Überfällig“ (ab dem freien Frühjahr in Jahr 1): Madam Pince an der Ausleihtheke. Fünf verschollene Bücher zurückholen: Hagrid hat eins unterm Tisch,
# Myrte kann nicht umblättern, Goyle schläft auf einem, Dumbledore strickt seit 1944, und eins flattert durchs Treppenhaus. Das sechste gehört … Filch.
# Danach darf er sich täglich ein Buch leihen, das bis zum Schlafengehen hilft (g.day_done["leih"]).
# Spielstand: g.ruf.wege["buecher"] = { an: 0 unbekannt · 1 sucht · 2 das eigene fehlt · 3 fertig, hat: [], weg: [] }
class_name Ueberfaellig
extends Node3D

const Y0 := Annex.Y0
const B := Annex.LIB_B
const THEKE := Vector3(2.0, Y0 + B, -5.55)
const PINCE := Vector3(2.0, Y0 + B, -6.42)
const VORN := Vector3(2.0, Y0 + B, -4.45)
const BANK := Vector3(275.62, Y0, -8.0)
const EIGEN := Vector3(-1.12, Y0 + 0.823, -63.62)
const IDS := ["drache", "geister", "rezepte", "strick", "flug"]
const BUCH := {
	"drache": ["Leihbuch_Drache", "„Eier, die man lieber nicht ausbrütet“", "Hagrid. Klopf an seiner Hütte."],
	"geister": ["Leihbuch_Geister", "„Umgang mit Geistern. Ratgeber für Lebende“", "Mädchentoilette, erster Stock. Es wird dort gelesen. Von einer Toten."],
	"rezepte": ["Leihbuch_Rezepte", "„Fünfzig Gerichte ohne Gemüse“", "Gregory Goyle. Er schläft auf einer Bank im Klassenflur."],
	"strick": ["Leihbuch_Strick", "„Zwei rechts, zwei links. Stricken für Fortgeschrittene“", "Ausgeliehen 1944. Im Büro des Schulleiters."],
	"flug": ["Leihbuch_Strick", "„Fliegen lernen in zwölf Lektionen“", "Hat alle zwölf Lektionen gelesen. Flattert unten im Treppenhaus. [b]Schleichen[/b], sonst fliegt es weg."],
}
const LEIHEN := [["leise", "„Auf Socken. Die Kunst, nicht da zu sein“", "Heute schleichst du schneller."], ["lauf", "„Eilen, ohne zu rennen“", "Heute bist du zu Fuß schneller."], ["puste", "„Atmen. Ein Grundkurs“", "Heute hält die Puste viel länger."]]

var g
var fr
var an: Annex
var t := 0.0
var its: Array = []
var pince: Npc
var goyle: Npc
var hagrid: Npc
var kram: Array = []
var kissen: Node3D
# Goyle
var schnarcht := true
var sch_t := 2.0
var sch_seit := 0.0
var zug_it = null
# Flatterbuch
var fb: Node3D
var fb_l: Node3D
var fb_r: Node3D
var plaetze: Array = []
var fb_i := 0
var fb_flug := -1.0
var fb_von := Vector3.ZERO
var fb_nach := Vector3.ZERO
var liest := false

# ---------------- fester Teil: die Theke ----------------
static func theke(a: Annex) -> void:
	var p := THEKE - Vector3(0, Y0, 0)
	a.pr("Bibliothekstheke", p)
	a.solid(p.x - 1.18, p.x + 1.18, p.z - 0.40, p.z + 0.40, B, B + 1.18, null)
	a.pr("Karteikasten", p + Vector3(-0.72, 0.96, -0.06), 0.12)
	a.pr("Tischklingel", p + Vector3(0.10, 0.96, 0.02))
	a.pr("Leihstempel", p + Vector3(0.42, 0.96, -0.12), -0.2)
	a.pr("Buch_Offen", p + Vector3(-0.22, 0.965, -0.10), 0.05, { "scale": 0.9 })
	a.pr("Leselampe", p + Vector3(0.88, 0.96, 0.0))
	a.pr("Buecherwagen", p + Vector3(-1.95, 0, -0.1), 0.18)
	a.solid(p.x - 2.40, p.x - 1.50, p.z - 0.35, p.z + 0.15, B, B + 1.0, null)
	a.sign_text("Rückgabe", p + Vector3(0, 0.70, 0.425), 0.0, 20)
	var l := OmniLight3D.new()
	l.position = THEKE + Vector3(0.6, 1.5, 0.2)
	l.light_color = Color(1.0, 0.80, 0.52)
	l.light_energy = 1.1
	l.omni_range = 3.6
	a.add_child(l)
	a.labels.append(["Ausleihe", Vector2(p.x, p.z), 12, 0.0, "bibliothek"])

func setup(game, f) -> void:
	g = game
	fr = f
	an = f.annex
	name = "Ueberfaellig"

# ---------------- Notizbuch ----------------
func buch() -> Dictionary:
	if not g.ruf.wege.has("buecher"):
		g.ruf.wege["buecher"] = { "an": 0, "hat": [], "weg": [] }
	return g.ruf.wege["buecher"]

func stand() -> int:
	return int(buch().an) if g.ruf.wege.has("buecher") else 0

func da() -> bool:
	return an != null and an.has_library and int(g.chapter) >= 4 and int(g.chapter) <= 10

func fertig() -> bool:
	return stand() >= 3

func _fehlt(id: String) -> bool:                       # gesucht und noch nicht in der Tasche
	if id == "strick" and Zeit.leiter(int(g.chapter)) != "g_dumbledore":
		return false
	return stand() == 1 and not id in buch().hat and not id in buch().weg

func liste() -> Array:
	if not da():
		return []
	var b := buch()
	if stand() == 0:
		return [{ "id": "buecher", "title": "Überfällig", "area": "castle", "status": "zu" if g.dark_level else "open", "pay": "Leihausweis und 20 Sickel", "desc": "Madam Pince sitzt in der Bibliothek hinter ihrer Theke und starrt auf ihre Kartei. Es fehlen Bücher. Tagsüber hingehen.", "spawn": Callable() }]
	if stand() < 3:
		var d := "Fünf Bücher sind überfällig, manche länger als Filch im Dienst ist.\n"
		for k in IDS:
			d += "\n• [b]%s[/b]\n   %s" % [BUCH[k][1], "[color=#3f7d3a]zurückgegeben[/color]" if k in b.weg else ("[color=#8a5a1a]in der Tasche, ab zur Theke[/color]" if k in b.hat else BUCH[k][2])]
		if stand() == 2:
			d += "\n\n• [b]„Zaubern für Späteinsteiger“[/b]\n   Ausgeliehen 1974. Du weißt genau, wo es liegt. Auf deinem [b]Schreibtisch[/b]." if not "spaet" in b.hat else "\n\n• [b]„Zaubern für Späteinsteiger“[/b]\n   Bring es ihr. Es ist nur ein Buch."
		return [{ "id": "buecher", "title": "Überfällig (%d von 6)" % b.weg.size(), "area": "castle", "status": "zu" if g.dark_level else "open", "pay": "Leihausweis und 20 Sickel", "desc": d, "spawn": Callable() }]
	return [{ "id": "buecher", "title": "Ein Buch ausleihen", "area": "castle", "status": "zu" if g.dark_level else ("done" if g.day_done.has("leih") else "open"), "pay": "hilft bis zum Schlafengehen", "desc": "Du hast einen Leihausweis. Madam Pince gibt dir jeden Tag ein Buch mit. Leise umblättern!", "spawn": Callable() }]

func ziel() -> Vector3:
	var b := buch()
	if stand() == 2 and not "spaet" in b.hat:
		return EIGEN - Vector3(0, 0.823, 0)
	if stand() == 1 and b.hat.is_empty():
		for k in IDS:
			if _fehlt(k):
				match k:
					"drache": return Grounds.HUT_DOOR
					"geister": return Rohrbruch.MY + Vector3(0, Y0, 0)
					"rezepte": return BANK
					"strick": return Vector3(51.0, Y0 + 0.3, -5.5)
					"flug": return fb.global_position if is_instance_valid(fb) else Vector3(18, Y0, 2)
	return VORN

# ---------------- Tag ----------------
func spawn() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	for n in kram + [pince, goyle, hagrid, fb, kissen]:
		if is_instance_valid(n):
			n.queue_free()
	kram.clear()
	pince = null; goyle = null; hagrid = null; fb = null; kissen = null; zug_it = null
	if an == null or not an.has_library or g.dark_level or int(g.chapter) < 3 or int(g.chapter) > 10:
		return
	pince = g.make_npc("g_pince", PINCE, 0.0, "teacher")
	pince.set_map("Madam Pince", true)
	pince.look_range = 5.5
	if not da():
		return
	its.append(g.add_interact({ "pos": VORN, "r": 1.6, "who": "filch", "extra": true, "immer": true, "rang": -0.4, "sound": "", "label": func(): return "Bücher zurückgeben" if stand() in [1, 2] and not buch().hat.is_empty() else ("Buch ausleihen" if fertig() and not g.day_done.has("leih") else "Mit Madam Pince reden"), "on_done": _theke_reden }))
	if stand() == 2 and not "spaet" in buch().hat:
		_eigenes()
	if stand() == 1:
		_auslegen()

func _auslegen() -> void:
	if _fehlt("drache"):
		its.append(g.add_interact({ "pos": Grounds.HUT_DOOR + Vector3(-0.4, 0, -1.8), "r": 1.6, "who": "filch", "extra": true, "rang": -0.8, "sound": "clank", "label": "Hagrid nach dem Buch fragen", "on_done": _bei_hagrid }))
	if _fehlt("geister"):
		its.append(g.add_interact({ "pos": func(): return fr.ro.myrte.global_position if fr.ro and is_instance_valid(fr.ro.myrte) else Vector3(0, -999, 0), "r": 1.9, "who": "filch", "extra": true, "immer": true, "rang": -0.8, "sound": "", "label": "Myrte nach dem Buch fragen", "cond": func(): return _fehlt("geister") and not liest, "on_done": _bei_myrte }))
	if _fehlt("rezepte"):
		_goyle_hin()
	if _fehlt("strick"):
		its.append(g.add_interact({ "pos": Vector3(51.0, Y0 + 0.3, -5.5), "r": 1.6, "who": "filch", "extra": true, "rang": -0.8, "sound": "", "label": "Nach dem Strickbuch fragen", "on_done": _bei_dumbledore }))
	if _fehlt("flug"):
		_flatter_hin()

func _bekommen(id: String) -> void:
	buch().hat.append(id)
	g.audio.play("clank", -14.0, 1.6)
	var n: int = buch().hat.size() + buch().weg.size()
	g.ui.toast("[b]%s[/b]\nEingesteckt. %d von 5 Büchern." % [BUCH[id][1], n], 3.2)
	if n >= 5:
		g.ui.tip("Alle fünf Bücher beisammen. Ab in die [b]Bibliothek[/b] zu Madam Pince.", 6.0)
	g.autosave()

# ---------------- An der Theke ----------------
func _bilder(wer: Array) -> void:
	var l: Array = wer.filter(func(q): return not g.ui.portraits.has(q[0]))
	if not l.is_empty():
		await g.make_portraits(l)

const PLAUDERN := [
	[["pince", "Psst."], ["filch", "Ich hab doch gar nichts gesagt."], ["pince", "Sie haben geatmet."]],
	[["filch", "Schöne Ruhe hier."], ["pince", "Ja."], ["filch", "…"], ["pince", "…"], ["erzaehler", "Es ist das beste Gespräch, das die beiden je hatten."]],
	[["pince", "Ein Erstklässler hat mich gefragt, ob die Bücher auch als Film zu haben sind."], ["filch", "Und?"], ["pince", "Er putzt jetzt die Leiter. Von oben nach unten. Mit der Zahnbürste."], ["filch", "Irma. Sie sind eine KÜNSTLERIN."]],
	[["pince", "Jemand hat eine Seite umgeknickt, Argus."], ["filch", "NEIN."], ["pince", "Seite 112. Unten rechts."], ["filch", "Ich hole die Ketten."]],
	[["filch", "Haben Sie auch was mit Happy End?"], ["pince", "Das Bestandsverzeichnis. Am Ende ist alles da."]],
	[["pince", "Ihre Katze sitzt auf „Vögel der britischen Inseln“."], ["filch", "Sie liest."], ["pince", "Sie SABBERT."]],
]
func _theke_reden() -> void:
	await _bilder([["pince", "res://models/g_pince.glb", 0.08, 0.24]])
	var b := buch()
	match stand():
		0:
			await g.say([["pince", "Psst."], ["filch", "Ich wollte nur …"], ["pince", "PSST."], ["erzaehler", "Sie schreibt etwas auf eine Karte und schiebt sie über die Theke."],
				["filch", "„Sie sprechen zu laut. Was wollen Sie.“ … Nachsehen, ob hier jemand kippelt."], ["pince", "Niemand kippelt in meiner Bibliothek, Argus. Aber jemand STIEHLT."],
				["filch", "WAS? WER?"], ["pince", "Ausgeliehen und nicht zurückgebracht. Das ist Diebstahl mit Stempel. Fünf Bücher. Hier ist die Liste."],
				["filch", "„Goyle, Kochbuch.“ „Myrte.“ … „DUMBLEDORE?“"], ["pince", "Neunzehnhundertvierundvierzig. Ich habe ihm Eulen geschickt. Er schickt Zitronendrops zurück."],
				["filch", "Madam Pince. In diesem Schloss gibt es noch ZWEI Menschen mit Prinzipien."], ["pince", "Ja. Und einer davon steht mir im Licht."]])
			b.an = 1
			g.ui.toast("[b]Neue Aufgabe:[/b] Überfällig. Die Liste steht im Notizbuch [J].", 3.6)
			g.autosave()
			spawn()
		1:
			if b.hat.is_empty():
				await g.say([["pince", ["Noch %d Bücher, Argus. Die Liste ist nicht als Lesezeichen gedacht." % (5 - b.weg.size()), "Ich höre keine Bücher. Ich höre nur Schritte."].pick_random()]])
				return
			await _zurueck()
			var soll := IDS.size() - (0 if Zeit.leiter(int(g.chapter)) == "g_dumbledore" else (0 if "strick" in b.weg else 1))
			if b.weg.size() >= soll:
				await _sechstes()
		2:
			if "spaet" in b.hat:
				await _finale()
			else:
				await g.say([["pince", "Es ist nur ein Buch, Argus."], ["filch", "… Ja. Nur ein Buch."]])
		_:
			if g.day_done.has("leih"):
				await g.say(PLAUDERN[(int(g.day) + int(g.ruf.wege.get("pince_n", 0))) % PLAUDERN.size()])
				g.ruf.wege["pince_n"] = int(g.ruf.wege.get("pince_n", 0)) + 1
			else:
				await _leihen()

const SPRUCH := {
	"drache": ["Der Einband ist angekohlt. Und hier hat jemand hineingebissen. Von INNEN.", "Der Tisch steht jetzt auf was anderem."],
	"geister": ["Es ist NASS.", "Das sind Tränen. Größtenteils."],
	"rezepte": ["Da liegt ein Schinkenbrot drin.", "Das ist das Lesezeichen."],
	"strick": ["Siebenundvierzig Jahre. Und auf jeder Seite klebt ein Zitronendrops.", "Er sagt, das sind die Zinsen."],
	"flug": ["Es zappelt.", "Zwei Gürtel drum und unten ins Regal. Neben die Pinguine."],
}
func _zurueck() -> void:
	var b := buch()
	for id in (b.hat as Array).duplicate():
		if id == "spaet":
			continue
		var n := HdProps.make(BUCH[id][0], THEKE + Vector3(0.55 - 0.25 * (b.weg.size() % 3), 1.0, 0.0), 0.2)
		add_child(n)
		kram.append(n)
		g.audio.play("stempel", -4.0)
		await g.say([["pince", SPRUCH[id][0]], ["filch", SPRUCH[id][1]]])
		b.hat.erase(id)
		b.weg.append(id)
		g.add_sickel(2, "Finderlohn")
	g.ui.toast("Zurückgegeben: %d von 5" % b.weg.size(), 2.2)
	g.autosave()

func _sechstes() -> void:
	buch().an = 2
	await g.say([["pince", "Das waren die fünf."], ["filch", "Ordnung. Endlich. Dann streichen Sie die Liste durch."], ["pince", "…"], ["filch", "Was?"],
		["pince", "Es gibt noch eine Karte. Ganz hinten. Ausgeliehen im Herbst 1974."], ["filch", "Der Kerl kriegt FÜNFZIG Peitschenhiebe! Wie heißt er?"],
		["pince", "„Zaubern für Späteinsteiger.“"], ["filch", "…"], ["norris", "Mrau?"], ["filch", "… Ich … muss noch was wischen."],
		["pince", "Es eilt nicht, Argus. Das hat es nie."]])
	g.ui.toast("Das sechste Buch liegt auf [b]deinem eigenen Schreibtisch[/b].", 4.0)
	g.autosave()
	spawn()

func _eigenes() -> void:
	var n := HdProps.make("Leihbuch_Spaet", EIGEN, 0.35)
	add_child(n)
	kram.append(n)
	its.append(g.add_interact({ "pos": Vector3(EIGEN.x, Y0, EIGEN.z + 0.9), "r": 1.3, "who": "filch", "extra": true, "rang": -0.9, "sound": "", "label": "„Zaubern für Späteinsteiger“ nehmen", "on_done": func():
		n.queue_free()
		buch().hat.append("spaet")
		await g.say([["erzaehler", "Zwischen Seite 3 und 4 liegt eine getrocknete Blume. Weiter ist nie jemand gekommen."], ["filch", "Lektion eins: „Spüren Sie die Magie in sich.“"], ["filch", "Ich hab siebzehn Jahre gespürt. Es war immer der Rücken."], ["norris", "Mrr."], ["filch", "Komm. Wir bringen das hinter uns."]])
		g.autosave() }))

func _finale() -> void:
	var b := buch()
	await g.say([["filch", "Hier. Machen Sie schon. Siebzehn Jahre zu spät. Was kostet das?"], ["pince", "Geben Sie mir erst die Karte."], ["erzaehler", "Die Karte ist voller Stempel. Vorn, hinten und auf einem angeklebten Streifen."],
		["pince", "Verlängert im Dezember 1974. Im Januar. Im Februar. Zweihundertelf Mal."], ["filch", "Ich hab nie was verlängert."], ["pince", "Nein."], ["pince", "Ich."], ["filch", "…"],
		["pince", "Es war nie überfällig, Argus. Keinen einzigen Tag. Ich dachte, Sie wollen es vielleicht noch zu Ende lesen."]])
	var c: int = await g.choose("„Zaubern für Späteinsteiger“", ["Zurückgeben. Ein Jüngerer soll es haben.", "Noch einmal verlängern. Nur einen Monat."], "Sie hat den Stempel schon in der Hand. Sie wartet.", false)
	g.audio.play("stempel", -2.0)
	if c == 1:
		await g.say([["filch", "Einen Monat noch. Vielleicht komm ich bis Seite fünf."], ["pince", "Zweihundertzwölf."]])
		g.ruf.add("lehrer", 1.0, "Seite vier war gar nicht so schwer")
	else:
		await g.say([["filch", "Geben Sie's einem, der's braucht. Longbottom vielleicht."], ["pince", "Ich lege es zurück. Mit der Blume."]])
		g.ruf.nudge("schueler", 2.0)
	b.weg.append("spaet")
	b.hat.erase("spaet")
	b.an = 3
	# Tee
	var teile: Array = [HdProps.make("Teekanne", THEKE + Vector3(0.10, 1.226, 0.34), 0.5, { "scale": 0.8 }), HdProps.make("Teetasse", THEKE + Vector3(-0.28, 1.226, 0.34), 0.4), HdProps.make("Teetasse", THEKE + Vector3(0.46, 1.226, 0.34), 2.4)]
	for n in teile:
		add_child(n)
	g.cine_begin()
	g.place_actor(g.filch, THEKE + Vector3(-0.35, 0.02, 1.0), PI)
	g.place_actor(g.cat, THEKE + Vector3(0.95, 1.24, 0.34), PI - 0.6)
	g.cat_pinned = true
	pince.global_position = THEKE + Vector3(-0.15, 0, -0.80)
	await g.cine_move(THEKE + Vector3(2.5, 1.9, 1.9), THEKE + Vector3(0, 1.35, 0), THEKE + Vector3(1.9, 1.7, 1.6), THEKE + Vector3(-0.1, 1.4, 0), 4.0, 50.0, 44.0)
	await g.ui.say([["pince", "Speisen und Getränke sind in der Bibliothek streng verboten."], ["erzaehler", "Sie schenkt ein. Zwei Tassen."], ["filch", "Und Tiere?"], ["pince", "Tiere auch."], ["norris", "Mrau."],
		["pince", "Sie ist kein Tier. Sie ist eine Kollegin."], ["filch", "…"], ["filch", "Zwei Stück Zucker, bitte."], ["erzaehler", "Danach sagte eine halbe Stunde lang niemand etwas. Es war wunderbar."]])
	g.cine_end()
	g.cat_pinned = false
	g.place_actor(g.cat, VORN + Vector3(0.8, 0.05, 0.4), PI)
	for n in teile:
		n.queue_free()
	g.add_sickel(20, "Sechs Bücher, null Mahngebühren")
	g.add_ansehen(4.0, "Madam Pince grüßt jetzt. Mit dem ganzen Kopf")
	g.ruf.add_rescue(4, "Madam Pince schreibt: „Die Katze ist leiser als jeder Schüler“")
	g.erfolge.gib("buecher")
	g.autosave()
	spawn()
	g.ui.tip("[b]Leihausweis![/b] Bei Madam Pince gibt es jetzt jeden Tag ein Buch, das bis zum Schlafengehen hilft.", 7.0)

func _leihen() -> void:
	var o: Array = LEIHEN.map(func(l): return "%s  (%s)" % [l[1], l[2]])
	var c: int = await g.choose("Leihausweis Nr. 2: A. Filch", o + ["Heute nichts"], "„Bis morgen früh. Trocken, sauber und OHNE Pfotenabdrücke.“")
	if c < 0 or c >= LEIHEN.size():
		return
	g.day_done["leih"] = LEIHEN[c][0]
	g.audio.play("stempel", -4.0)
	await g.say([["pince", "Bis morgen früh."], ["filch", ["Ich lese es im Gehen.", "Mit Bildern?", "Ich pass drauf auf wie auf meine Mopps."].pick_random()]])
	g.ui.toast(LEIHEN[c][2], 2.6)
	g.autosave()

# ---------------- Hagrid ----------------
func _bei_hagrid() -> void:
	await _bilder([["hagrid", "res://models/g_hagrid.glb", 0.1, 0.3]])
	g.control_lock = true
	var hin := Grounds.HUT_DOOR + Vector3(-0.4, 0, -1.4)
	hagrid = g.make_npc("g_hagrid", hin + Vector3(0, -30, 0), 0.0, "adult")
	hagrid.set_map("Hagrid", true)
	if g.filch.global_position.distance_to(hin) < 1.5:
		g.place_actor(g.filch, hin + (hin - Grounds.HUT).normalized() * Vector3(1, 0, 1) * 1.7, 0.0)
	await g.grounds.aus_der_huette(hagrid, hin)
	hagrid.face_point(g.filch.global_position)
	g.control_lock = false
	await g.say([["hagrid", "'n Buch? Was für'n Buch? Ich hab kein Buch."], ["filch", "„Eier, die man lieber nicht ausbrütet.“"], ["hagrid", "Ach, DAS. Das les ich nich'. Da steht der Tisch drauf."],
		["filch", "Der TISCH?"], ["hagrid", "Der wackelt sonst. Is' genau die richtige Dicke. Tolles Buch. Wenn ich's rauszieh, brauch ich was anderes zum Drunterlegen."]])
	var c: int = await g.choose("Was kommt unter Hagrids Tisch?", ["Einer von seinen Felsenkeksen", "Filchs Hausordnung, Band 3", "Gar nichts. Dann wackelt er eben."], "Sechs Zentimeter dick. Stabil. Und niemand darf es vermissen.", false)
	match c:
		0:
			await g.say([["hagrid", "Mein KEKS? … Der passt! Der hält sogar besser!"], ["filch", "Der hält besser als der Tisch."], ["hagrid", "Siehste. Und da sagen alle, die wären zu hart."]])
			g.add_ansehen(1.0, "Hagrids Tisch steht wieder gerade")
		1:
			await g.say([["filch", "„Band 3: Verbotene Gangarten.“ Vierhundert Seiten. Die ersten zwei Bände sind besser."], ["hagrid", "Danke, Argus! Da les ich abends drin. Wenn der Tisch grad nich' gebraucht wird."], ["filch", "… Wirklich?"], ["erzaehler", "Es ist der erste Leser, den er je hatte."]])
			g.add_ansehen(2.0, "Jemand liest die Hausordnung. Freiwillig")
		_:
			g.audio.play("clank", 0.0, 0.5)
			await g.say([["erzaehler", "In der Hütte kracht es. Dann rollt etwas. Dann bellt Fang."], ["hagrid", "Das war die Suppe."], ["filch", "Ich hab das Buch. Schönen Tag noch."]])
			g.add_ansehen(-1.0, "Hagrids Suppe")
	_bekommen("drache")

# ---------------- Myrte: umblättern ----------------
const SEITEN := [
	"„Kapitel eins. Geister sind oft einsam.“ (schnief) Woher WISSEN die das?",
	"„Reden Sie nicht über das Wetter. Geister spüren es nicht.“ … Stimmt. Ich vermisse Schnupfen.",
	"„Erschrecken Sie nicht, wenn einer durch Sie hindurchgeht.“ Pfff. ICH erschrecke mich doch auch!",
	"„Fragen Sie NIEMALS, wie jemand gestorben ist.“ … Doch! Bitte! Fragen Sie!",
	"„Ende.“ … So hört es auf? Sie heiraten nicht mal?",
]
func _bei_myrte() -> void:
	liest = true
	await _bilder([["myrte", "res://models/geist_myrte.glb", 0.05, 0.24]])
	var my: Npc = fr.ro.myrte
	await g.say([["filch", "Das Buch. Her damit. Es ist seit 1957 überfällig."], ["myrte", "Ich bin aber noch nicht FERTIG!"], ["filch", "Seit fünfunddreißig Jahren?!"],
		["myrte", "Ich bin seit 1957 auf derselben SEITE! Ich kann nicht UMBLÄTTERN! Meine Finger gehen DURCH!"], ["filch", "…"], ["myrte", "Wenn mir jemand umblättern würde … nur die letzten fünf Seiten …"], ["filch", "Ich hab schon Schlimmeres umgedreht."]])
	if not is_instance_valid(my):
		liest = false
		return
	var hin: Vector3 = (g.filch.global_position - my.global_position) * Vector3(1, 0, 1)
	hin = hin.normalized() if hin.length() > 0.2 else Vector3(-1, 0, 0)
	var quer := Vector3(hin.z, 0, -hin.x)
	var bp: Vector3 = my.global_position + hin * 0.62 + Vector3(0, 1.12, 0)
	var bk := HdProps.make("Buch_Offen", bp, atan2(-hin.x, -hin.z))
	bk.rotate_object_local(Vector3.RIGHT, 0.5)
	add_child(bk)
	kram.append(bk)
	g.control_lock = true
	g.filch.input_dir = Vector3.ZERO
	my.look_target = bk
	var kam := Camera3D.new()
	kam.fov = 46.0
	kam.near = 0.05
	add_child(kam)
	kam.look_at_from_position(my.global_position + hin * 2.1 + quer * 0.9 + Vector3(0, 1.75, 0), my.global_position + hin * 0.3 + Vector3(0, 1.22, 0))
	kam.current = true
	var taste: String = g.settings.name_von("interact")
	var s := 0
	var zu_frueh := 0
	await g.get_tree().process_frame
	while s < SEITEN.size():
		g.ui.set_objective("Myrte liest vor. Umblättern [b][%s][/b] erst, wenn sie „[b]Weiter[/b]“ sagt.\n[font_size=17]Seite %d von %d[/font_size]" % [taste, s + 1, SEITEN.size()])
		g.bubble(my, SEITEN[s], 6.0, 2.0)
		var lang: float = 2.4 + String(SEITEN[s]).length() * 0.028 + randf_range(0.0, 1.6)
		var frueh := await _druck(lang, true)
		if g.state != "play":
			break
		if frueh:
			zu_frueh += 1
			g.audio.play("splat", -4.0)
			g.bubble(my, ["ICH WAR NOCH NICHT FERTIG!", "DA STAND NOCH EIN HALBER SATZ!", "NIE lässt man mich AUSREDEN!"][mini(zu_frueh - 1, 2)], 2.4, 2.0)
			await _druck(2.2, false)
			continue
		g.bubble(my, "… Weiter.", 2.2, 2.0)
		if not await _druck(2.4 * g.schwer(1.6, 0.6) if g.dev_mode == "" else 0.1, true) and g.dev_mode == "":
			g.bubble(my, "WEITER! … Hallo? Mich hört ja nie einer.", 2.4, 2.0)
			await _druck(2.0, false)
			continue
		g.audio.play("mop", -8.0, 1.8)
		var tw := create_tween()
		tw.tween_property(bk, "position:y", bp.y + 0.05, 0.12)
		tw.tween_property(bk, "position:y", bp.y, 0.18)
		s += 1
		await _druck(0.5, false)
	g.ui.set_objective("")
	g.camera.current = true
	kam.queue_free()
	g.control_lock = false
	if is_instance_valid(bk):
		bk.queue_free()
	if is_instance_valid(my):
		my.look_target = null
	liest = false
	if s < SEITEN.size():
		return
	await g.say([["myrte", "Fünfunddreißig Jahre. Und dann so ein blödes Ende."], ["filch", "So ist das mit Enden."], ["myrte", "… Haben Sie noch eins? Eins mit einem Prinzen?"], ["filch", "Ich hab die Hausordnung."], ["myrte", "Kommt da ein Prinz vor?"], ["filch", "Unter „Verbotenes“."]] if zu_frueh < 3 else [["myrte", "Sie blättern wie ein ELEFANT."], ["filch", "Und du liest wie eine TOTE."], ["myrte", "…"], ["myrte", "Der war gut."]])
	g.ruf.nudge("schueler", 1.0)
	_bekommen("geister")

# wartet sek Sekunden (Spielzeit); true, wenn dabei „E“ gedrückt wurde (nur mit hoeren)
func _druck(sek: float, hoeren: bool) -> bool:
	var u := 0.0
	while u < sek:
		await g.get_tree().process_frame
		if g.state == "pause":
			continue
		if g.state != "play":
			return false
		u += get_process_delta_time()
		if hoeren and Input.is_action_just_pressed("interact"):
			return true
	return false

# ---------------- Goyle: das Buch unterm Hintern wegziehen, solange er schnarcht ----------------
func _goyle_hin() -> void:
	goyle = g.make_npc("g_goyle", BANK + Vector3(0.0, 0.05, 0), PI / 2, "student")
	goyle.manual = true
	goyle.set_map("Gregory Goyle", false)
	goyle.rig.sit = 1.0
	goyle.rig.seat_h = 0.49
	goyle.rig.idle_type = ""
	goyle.look_range = 0.0
	goyle.set_solid(false)
	kissen = HdProps.make("Leihbuch_Rezepte", BANK + Vector3(0.10, 0.455, 0.06), PI / 2 + 0.15)
	add_child(kissen)
	zug_it = g.add_interact({ "pos": BANK + Vector3(0.7, 0, 0), "r": 1.35, "who": "filch", "extra": true, "rang": -0.6, "hold": 4.6, "sound": "schlupp", "anim": "tinker", "label": func(): return "Buch herausziehen (nur wenn er schnarcht)", "cond": func(): return is_instance_valid(goyle) and is_instance_valid(kissen) and _fehlt("rezepte") and sch_t > -90.0, "on_progress": _zieht, "on_done": _goyle_fertig })
	its.append(zug_it)

func _schnarchen(dt: float) -> void:
	if not is_instance_valid(goyle) or not is_instance_valid(kissen) or sch_t < -90.0:
		return
	var nah: bool = g.active.global_position.distance_to(BANK) < 9.0
	sch_t -= dt
	sch_seit += dt
	if sch_t > 0.0:
		return
	schnarcht = not schnarcht
	sch_seit = 0.0
	sch_t = randf_range(1.8, 3.4) if schnarcht else randf_range(1.0, 2.0) * g.schwer(1.3, 0.8)
	if nah:
		if schnarcht:
			g.audio.play("schnarchen", -6.0, 0.8)
			g.bubble(goyle, "CHRRRRR …", sch_t, 1.5)
		else:
			g.bubble(goyle, ["… hm?", "… Mama?", "… Pudding …", "… nicht die Zwei …"].pick_random(), sch_t, 1.5)

func _zieht(k: float) -> void:
	if is_instance_valid(kissen):
		kissen.position.x = BANK.x + 0.10 + 0.22 * k
	if schnarcht or sch_seit < 0.55 * g.schwer(1.4, 0.7):
		return
	# erwischt
	sch_t = -100.0
	zug_it.progress = 0.0
	g.bubble(goyle, "HÄ?! … Das ist MEIN Kissen!", 2.6, 1.5)
	g.bubble(g.filch, "Schlaf weiter. Du träumst. Ich bin ein … Schinken.", 2.8, 2.25)
	await g.wait(3.0)
	if is_instance_valid(kissen):
		kissen.position.x = BANK.x + 0.10
		if is_instance_valid(goyle):
			g.bubble(goyle, "… Schinken … CHRRR …", 2.0, 1.5)
	schnarcht = true
	sch_seit = 0.0
	sch_t = 2.4

func _goyle_fertig() -> void:
	sch_t = -100.0
	if is_instance_valid(kissen):
		kissen.queue_free()
	await _bilder([["goyle", "res://models/g_goyle.glb", 0.09, 0.23]])
	g.audio.play("clank", -10.0, 0.6)
	await g.say([["erzaehler", "Goyle sackt sechs Zentimeter tiefer. Er schnarcht weiter."], ["filch", "„Fünfzig Gerichte ohne Gemüse.“ Da steckt ja noch ein Schinkenbrot drin."], ["goyle", "… Chrr … Nachtisch …"], ["filch", "Und ich dachte, der liest nicht. Er liest nicht. Er KLECKERT."]])
	_bekommen("rezepte")

# ---------------- Dumbledore ----------------
func _bei_dumbledore() -> void:
	await _bilder([["dumbledore", "res://models/g_dumbledore.glb", 0.08, 0.26]])
	await g.say([["filch", "Schulleiter. Es geht um „Zwei rechts, zwei links“."], ["dumbledore", "Ah. Ein Tanzkurs?"], ["filch", "Ein STRICKBUCH. Überfällig seit 1944."], ["dumbledore", "Ach du liebe Güte. War das nicht erst letzten Dienstag?"],
		["dumbledore", "Ich hänge seit damals in der Ferse fest, Argus. Man unterschätzt Fersen. 1945 kam mir dann etwas dazwischen."], ["filch", "Was denn?"], ["dumbledore", "Ein Duell. Es stand in der Zeitung."]])
	var c: int = await g.choose("Siebenundvierzig Jahre Mahngebühren", ["„Das macht einundsiebzig Galleonen.“", "„Geben Sie's her. Ich hab nichts gesehen.“", "„Soll ich Ihnen die Ferse zeigen?“"], "Er hat die Nadeln noch in der Hand.", false)
	match c:
		0:
			await g.say([["dumbledore", "Ich hätte hier elf Sickel, einen Knopf und eine sehr alte Socke."], ["filch", "Ich nehme die Sickel."], ["dumbledore", "Eine kluge Wahl. Die Socke beißt."]])
			g.add_sickel(11, "Mahngebühr (Anzahlung)")
		1:
			await g.say([["dumbledore", "Sie sind ein guter Mensch, Argus."], ["filch", "Sagen Sie das nicht so laut."]])
			g.add_ansehen(2.0, "Dumbledore zwinkert")
		_:
			await g.say([["filch", "Maschen halbieren. Hin, zurück, und jedes Mal eine abheben. So."], ["dumbledore", "Argus! Woher …?"], ["filch", "Wer, glauben Sie, stopft mir die Socken? Die KATZE?"], ["dumbledore", "Siebenundvierzig Jahre. Und Sie brauchen elf Sekunden. Das ist die beste Magie, die ich diese Woche gesehen habe."], ["filch", "…"]])
			g.add_ansehen(4.0, "Filch hat Dumbledore etwas beigebracht")
	_bekommen("strick")

# ---------------- Das Flatterbuch ----------------
func _flatter_hin() -> void:
	if plaetze.is_empty():
		_plaetze_suchen()
	if plaetze.is_empty():
		return
	fb = Node3D.new()
	fb_r = HdProps.make("Flatterbuch_R", Vector3.ZERO)
	fb_l = HdProps.make("Flatterbuch_L", Vector3.ZERO)
	fb.add_child(fb_r)
	fb.add_child(fb_l)
	add_child(fb)
	fb_i = 0
	fb_flug = -1.0
	fb.position = plaetze[0] + Vector3(0, 0.05, 0)
	its.append(g.add_interact({ "pos": func(): return fb.global_position if is_instance_valid(fb) and fb_flug < 0.0 else Vector3(0, -999, 0), "r": 1.35, "who": "any", "extra": true, "immer": true, "rang": -0.8, "sound": "clank", "label": func(): return "Buch schnappen!" if g.active == g.filch else "Anspringen!", "cond": func(): return _fehlt("flug"), "on_done": _geschnappt }))

func _plaetze_suchen() -> void:                         # freie Stellen unten im Treppenhaus
	var raum := get_world_3d().direct_space_state
	var r := RandomNumberGenerator.new()
	r.seed = 12
	var form := PhysicsShapeQueryParameters3D.new()
	var kap := CylinderShape3D.new()
	kap.radius = 1.0
	kap.height = 1.6
	form.shape = kap
	form.collision_mask = 1
	for k in 400:
		if plaetze.size() >= 7:
			break
		var p := Vector3(r.randf_range(10.0, 36.0), Y0, r.randf_range(-7.5, 21.5))
		if plaetze.any(func(q): return q.distance_to(p) < 5.5):
			continue
		form.transform = Transform3D(Basis(), p + Vector3(0, 1.0, 0))
		if not raum.intersect_shape(form, 1).is_empty():
			continue
		var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 1.0, 0), p - Vector3(0, 0.6, 0), 1)
		var hit := raum.intersect_ray(q)
		if hit.is_empty() or absf(hit.position.y - Y0) > 0.12:
			continue
		plaetze.append(Vector3(p.x, hit.position.y, p.z))

func _flattern(dt: float) -> void:
	if not is_instance_valid(fb):
		return
	var a: Actor = g.active
	var klapp := 0.0
	if fb_flug >= 0.0:
		fb_flug += dt / 2.3
		var k := smoothstep(0.0, 1.0, minf(1.0, fb_flug))
		var alt := fb.position
		fb.position = fb_von.lerp(fb_nach, k) + Vector3(0.6 * sin(t * 3.1), 3.0 * sin(PI * k) + 0.18 * sin(t * 13.0), 0.6 * cos(t * 2.7)) * sin(PI * k)
		var v := fb.position - alt
		if Vector2(v.x, v.z).length() > 0.002:
			fb.rotation.y = lerp_angle(fb.rotation.y, atan2(v.x, v.z), 1.0 - exp(-6.0 * dt))
		klapp = 0.35 + 0.85 * sin(t * 17.0)
		if fb_flug >= 1.0:
			fb_flug = -1.0
			fb.position = fb_nach
	else:
		klapp = 0.10 + 0.10 * absf(sin(t * 1.6)) + (0.5 * absf(sin(t * 21.0)) if fmod(t, 4.3) < 0.35 else 0.0)
		var d := a.global_position.distance_to(fb.position)
		var laut: bool = not a.sneaking and Vector2(a.velocity.x, a.velocity.z).length() > 0.6
		if a.global_position.y - fb.position.y < 2.5 and d < (3.6 if laut else 0.0):
			_auf()
	fb_r.rotation.z = klapp
	fb_l.rotation.z = -klapp

func _auf() -> void:
	fb_von = fb.position
	var beste := -1
	for v in 6:                                         # irgendwohin, wo gerade keiner steht
		var i := randi() % plaetze.size()
		if i != fb_i and (plaetze[i] as Vector3).distance_to(g.active.global_position) > 6.0:
			beste = i
			break
	fb_i = beste if beste >= 0 else (fb_i + 1) % plaetze.size()
	fb_nach = plaetze[fb_i] + Vector3(0, 0.05, 0)
	fb_flug = 0.0
	g.audio.play("mop", -8.0, 2.0)
	if randf() < 0.5 and g.active == g.filch:
		g.bubble(g.filch, ["Hiergeblieben! Du bist ein BUCH!", "Bücher LIEGEN! Das ist ihre AUFGABE!", "Lektion dreizehn: LANDEN!"].pick_random(), 2.2, 2.25)

func _geschnappt() -> void:
	if fb_flug >= 0.0 or not is_instance_valid(fb):
		return
	var kat: bool = g.active == g.cat
	fb.queue_free()
	fb = null
	if kat:
		g.audio.play("meow", -4.0, 1.1)
		await g.say([["norris", "Mrrrau!"], ["erzaehler", "Das Buch zappelt noch zweimal. Dann stellt es sich tot. Es hat in Lektion neun gelernt, wie das geht."]])
	else:
		await g.say([["filch", "HAB dich! Zuklappen! ZU! Gürtel drum!"], ["erzaehler", "Das Buch zappelt noch zweimal. Dann stellt es sich tot. Es hat in Lektion neun gelernt, wie das geht."]])
	_bekommen("flug")

func _process(dt: float) -> void:
	if g == null or g.state != "play":
		return
	t += dt
	_schnarchen(dt)
	_flattern(dt)
