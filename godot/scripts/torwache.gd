# Torwache: Hogsmeade-Tag. Filch steht mit Klemmbrett am Schlosstor, die Schüler stehen Schlange, und jeder hat einen Zettel.
# Zettel mit der Liste und den Regeln vergleichen, Fehler anklicken, stempeln. Drei Beschwerden, und Professor McGonagall übernimmt.
# ruf.wege.tor = { n: Schichten, best: meiste richtige Zettel, stufe: 1–5, summe: richtige insgesamt }
class_name Torwache
extends Node3D

const T := Vector3(1.7, Grounds.Y, -25.0)
const STELLE := Vector3(0.1, Grounds.Y, -25.0)
const MENGE := 12
const ZEIT := 200.0
const HAUS := ["Gryffindor", "Slytherin", "Ravenclaw", "Hufflepuff"]
const FARBE := [Color(0.55, 0.08, 0.07), Color(0.08, 0.34, 0.16), Color(0.12, 0.20, 0.46), Color(0.58, 0.40, 0.04)]
const MONAT := ["Januar", "Februar", "März", "April", "Mai", "Juni", "September", "Oktober", "November", "Dezember"]
# Modell: [Haus, Mädchen]
const LEUTE := { "s0": [0, false], "s1": [1, false], "s2": [2, true], "s3": [3, true], "s4": [0, false], "s5": [2, true], "s6": [3, false], "s7": [1, true] }
const JUNGEN := ["Edwin", "Rufus", "Silas", "Konrad", "Otto", "Bertram", "Jasper", "Alfie", "Humphrey", "Milo", "Cuthbert", "Barnaby"]
const MAEDEL := ["Lotte", "Greta", "Ida", "Hanna", "Tilda", "Nell", "Wilma", "Philippa", "Mabel", "Dorothea", "Agnes", "Winnie"]
const NACH := ["Haverbrook", "Pfefferkorn", "Ashdown", "Moosbach", "Thornwick", "Fennimore", "Wexley", "Brimsby", "Quellwasser", "Rookwell", "Hollow", "Ainsworth", "Kettleby", "Sturmhut", "Bagpickle", "Mumbleford", "Crumpet", "Nesselrod", "Winterbottom", "Tuckleberry", "Dampfnagel", "Oddpickle"]
const ELTERN := ["Edith", "Harold", "Mildred", "Cornelius", "Beatrix", "Archibald", "Gudrun", "Ferdinand", "Prudence", "Waldemar", "Hester", "Leopold", "Irmgard", "Percival", "Ottilie", "Ambrose"]
const QUATSCH := ["Meine Mama", "Merlin", "Der Papa (echt!)", "Albus Dumbledohr", "X", "Die Eltern", "Onkel Zauberer", "Minister für Magie"]
const REGELN := ["Erst ab [b]Klasse 3[/b].", "Zettel ist von [b]HEUTE[/b].", "Unterschrift: der [b]Vormund[/b], der auf der Liste steht.", "Wer nicht auf der [b]Liste[/b] steht, bleibt da."]
const NEUE := { 2: "[b]Haus[/b]: Zettel, Liste und KRAWATTE müssen zusammenpassen.", 3: "Nur mit rotem [b]Siegel[/b].", 4: "Rot durchgestrichen auf der Liste = [b]NACHSITZEN[/b]. Bleibt da." }
const BESUCH := {
	"gut": ["Guten Morgen, Mr. Filch. Hier, bitte.", "Alles da. Glaub ich.", "Ich hab ihn sogar GEBÜGELT.", "Meine Mutter lässt grüßen. Leider.", "Ich will nur Butterbier. Ein kleines.", "Mir ist kalt. Können Sie schneller lesen?", "Der Fleck ist Marmelade. Vermutlich."],
	"klasse": ["Ich bin nur … klein. Für dreizehn.", "Dritte Klasse. Definitiv. Was ist drei minus eins?", "Ich bin früh dran mit dem Älterwerden!"],
	"datum": ["Der gilt noch! Papier wird ja nicht schlecht!", "Heute ist doch … ähm. Welcher Tag ist heute?", "Der hat letztes Mal auch funktioniert."],
	"vormund": ["Doch, die schreibt immer so. Mit der Zunge draußen.", "Das IST meine Mutter! Also, so ungefähr!", "Nicht so genau hinschauen. Das macht die Tinte nervös."],
	"liste": ["Ich steh auf der Liste! Auf der anderen! Der unsichtbaren!", "Dann schreiben Sie mich halt drauf.", "Ich bin … neu. Seit heute früh."],
	"haus": ["Die Krawatte? Die ist … geliehen.", "Ich bin heute mal wer anders. Äh. ICH bin ich!", "Der Hut hat sich umentschieden. Kommt vor."],
	"siegel": ["Siegel? Das hat die Eule gegessen.", "Der Wachs war alle!", "Ich hab stattdessen eine Kartoffel draufgedrückt. Sieht man fast."],
	"nachsitzen": ["Nachsitzen? Heute? Ich? Ha. Ha ha.", "Das durchgestrichen heißt doch ERLEDIGT!", "Ich sitze gern nach. Aber in Hogsmeade."],
	"sperre": ["Unser Haus? Gesperrt? Seit WANN?", "Das war nur EIN Kronleuchter!", "Ich bin gar nicht so typisch für uns."],
	"bombe": ["In meiner Tasche ist NICHTS. Fragen Sie nicht danach.", "Das Zischen? Das ist … mein Bauch.", "Bitte nicht anrempeln. Aus Gründen. Aus GROSSEN Gründen."] }
const RAUS := { "klasse": "Komm wieder, wenn du DREIZEHN bist!", "datum": "Kannst du einen KALENDER lesen?!", "vormund": "Diese Unterschrift ist noch FEUCHT!", "liste": "Kein Name, kein Ausflug!", "haus": "Und wem gehört die KRAWATTE?!",
	"siegel": "Kein Siegel. Kein Butterbier.", "nachsitzen": "Nachsitzen heißt NACHsitzen! Nicht AUSsitzen!", "sperre": "Euer Haus bleibt im HAUS!", "gut": "ZURÜCK! … Aus Prinzip.", "bombe": "ZURÜCK mit dir! Du ZISCHST!" }
const KLAGE := { "klasse": "Der ist in der ZWEITEN, Argus. Er hat im Honigtopf nach seiner Mama gerufen.", "datum": "Das Datum, Argus. Das DATUM.", "vormund": "Die Unterschrift war mit Zuckerguss geschrieben, Argus.", "liste": "Diese Person gibt es nicht, Argus. Und sie hat vierzig Schokofrösche gekauft.",
	"haus": "Falsches Haus! Das war ein Slytherin in drei Pullovern. Oder umgekehrt.", "siegel": "Ohne Siegel, Argus. Das Siegel IST die Regel.", "nachsitzen": "Der sollte NACHSITZEN, Argus. Bei IHNEN.", "sperre": "Das Haus hatte Ausgangssperre. Das GANZE Haus.",
	"bombe": "Stinkbombe in Madam Puddifoots Café. Die Pärchen weinen. Diesmal wegen des Geruchs.", "gut": "Der Zettel war einwandfrei, Argus. Die Großmutter ist hier. Mit HANDTASCHE." }

var g
var fr
var laeuft := false
var its: Array = []
var stand: Array = []
var rng := RandomNumberGenerator.new()
# Schicht
var stufe := 1
var datum := ""
var sperre := -1
var liste_e: Array = []          # { name, klasse, haus, vormund, strich }
var kommt: Array = []            # Besucher: { e, file, name, klasse, haus, datum, vormund, siegel, fehler, bombe, gast }
var reihe: Array = []            # wartende Npcs
var jetzt: Dictionary = {}
var npc: Npc
var bereit := false              # Zettel liegt auf dem Tisch
var marke := ""
var zeit := 0.0
var richtig := 0
var gruende := 0
var klagen := 0
var erledigt := 0
var funde := 0
var esc_t := -9.0
var fertig := false
# Oberfläche
var root: Control
var zettel: PanelContainer
var felder := {}
var spruch: Label
var spruch_box: PanelContainer
var klage_box: PanelContainer
var klage_l: RichTextLabel
var stand_l: RichTextLabel
var zeit_b: ProgressBar
var knopf: Array = []
var stempel: Label
var siegel_n: Control

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Torwache"
	rng.randomize()

func buch() -> Dictionary:
	if not g.ruf.wege.has("tor"):
		g.ruf.wege["tor"] = { "n": 0, "best": 0, "stufe": 1, "summe": 0 }
	return g.ruf.wege["tor"]

func offen() -> bool:
	return g.grounds != null and int(g.chapter) >= 4 and g.frei() and not g.dark_level and not g.day_done.has("tor") and (fr.vf == null or fr.vf.art == "")

func liste() -> Array:
	if g == null or g.grounds == null or int(g.chapter) < 4 or not g.frei():
		return []
	var b := buch()
	return [{ "id": "tor", "title": "Torwache", "area": "grounds", "status": "open" if offen() else ("done" if g.day_done.has("tor") else "zu"), "pay": "1 Sickel je Zettel, mehr für begründete Absagen", "spawn": Callable(),
		"desc": "Hogsmeade-Tag. Am Tisch vor dem Schlosstor (tagsüber) Erlaubniszettel mit Liste und Regeln vergleichen, den Fehler anklicken und stempeln. Mit jeder Schicht kommen neue Regeln dazu.%s" % (" Bisher am besten: %d von %d." % [int(b.best), MENGE] if int(b.n) > 0 else "") }]

func _weg() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	for n in stand:
		if is_instance_valid(n):
			n.queue_free()
	stand.clear()

func spawn() -> void:
	if laeuft:
		return
	_weg()
	if not offen():
		return
	var o := { "schnee": g.grounds.W } if g.grounds.W > 0.0 else {}
	var tisch := HdProps.make("Haustisch", T + Vector3(-0.35, 0, 1.25), 0.0, { "size": Vector3(1.7, 0.80, 0.75) }.merged(o))
	var brett := HdProps.make("Klemmbrett", T + Vector3(-0.35, 0.82, 1.2), 0.2)
	brett.rotation.x = -PI / 2 + 0.12
	for n in [tisch, brett]:
		add_child(n)
		stand.append(n)
	var s := Node3D.new()
	add_child(s)
	s.position = T + Vector3(-0.35, 0, 1.68)
	stand.append(s)
	var platte := MeshInstance3D.new()
	platte.mesh = HdMat.box(Vector3(1.30, 0.42, 0.03), 0.008)
	platte.material_override = HdMat.surf("wood_dark", Color(0.42, 0.29, 0.17), {})
	platte.position.y = 0.47
	s.add_child(platte)
	var t := Label3D.new()
	t.text = "HOGSMEADE\nZettel BEREITHALTEN. Mund ZU."
	t.font = load("res://fonts/Caveat-Bold.woff")
	t.font_size = 72
	t.pixel_size = 0.00115
	t.outline_size = 0
	t.shaded = true
	t.line_spacing = -12
	t.modulate = Color(0.93, 0.91, 0.84)
	t.position = Vector3(0, 0.47, 0.018)
	s.add_child(t)
	its.append(g.add_interact({ "pos": T + Vector3(0.2, 0, 0.1), "r": 2.2, "who": "filch", "label": "Torwache beginnen", "rang": 0.3,
		"cond": func(): return not laeuft and offen() and not g.turnier_an and not (g.schiri_an if "schiri_an" in g else false), "on_done": func(): await beginn() }))

# ---------------- Schicht vorbereiten ----------------
func _zieh(a: Array) -> Variant:
	return a[rng.randi() % a.size()]

func _mischen(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var x = a[i]
		a[i] = a[j]
		a[j] = x

func _jahr() -> int:
	return 1987 + int(g.chapter)

func _datum() -> String:
	var m: String = _zieh(MONAT)
	return "%d. %s %d" % [rng.randi_range(1, 28), m, _jahr() + (1 if MONAT.find(m) < 6 else 0)]

func _falsches_datum() -> String:
	match rng.randi() % 4:
		0:
			return datum.replace(datum.right(4), str(int(datum.right(4)) - rng.randi_range(1, 3)))
		1:
			return "30. Februar %s" % datum.right(4)
		2:
			return "gestern"
	var d := _datum()
	while d == datum:
		d = _datum()
	return d

# ein Buchstabe daneben – oder gleich ganz jemand anders
func _falscher_vormund(v: String) -> String:
	var teile := v.split(" ")
	match rng.randi() % 3:
		0:
			return _zieh(QUATSCH)
		1:
			var vor: String = _zieh(ELTERN)
			while vor == teile[0]:
				vor = _zieh(ELTERN)
			return "%s %s" % [vor, teile[-1]]
	var n: String = teile[-1]
	var k := rng.randi_range(2, n.length() - 3)
	if n[k] == n[k + 1]:
		k -= 1
	return "%s %s" % [teile[0], n.substr(0, k) + n[k + 1] + n[k] + n.substr(k + 2)]

func _gaeste() -> Array:
	var ch := int(g.chapter)
	var a: Array = [
		{ "file": "g_luna", "name": "Luna Lovegood", "klasse": ch - 4, "haus": 2, "vormund": "Xenophilius Lovegood", "kopf": true, "sagt": "Ich hab ihn auf dem Kopf geschrieben. Dann lesen die Schlickschlupfe nicht mit.", "ja": "Danke. Sie haben übrigens einen im Ohr." },
		{ "file": "g_neville", "name": "Neville Longbottom", "klasse": ch - 3, "haus": 0, "vormund": "Augusta Longbottom", "datum": "(angefressen)", "fehler": "datum", "sagt": "Das Datum hat Trevor gefressen. Er ist eine Kröte. Er … er mag Tinte.", "nein": "Das versteh ich. Ich würd mich auch nicht rauslassen." },
		{ "file": "fred", "name": "Fred Weasley", "klasse": ch - 1, "haus": 0, "vormund": "Molly Weasley", "u": "Molly Weasley (die Echte)", "fehler": "vormund", "sagt": "Mum hat extra dazugeschrieben, dass sie echt ist. Weil wir so ehrlich sind.", "nein": "Nehmen wir halt die Hexe. Äh. Den Weg. Welchen Weg? Keinen Weg." },
		{ "file": "", "name": "", "klasse": 0, "haus": -1, "vormund": "", "u": "Niemand", "datum": "", "fehler": "liste", "sagt": "(Da steht niemand. Aber jemand atmet.)", "nein": "„… Mist.“ (Schritte. Sie entfernen sich. Rückwärts.)", "ja": "„Danke! Äh. Ich meine: Huuuh. Wind.“" }]
	if ch < 7:                                               # Luna ist in Jahr 3 erst in der zweiten Klasse
		a.remove_at(0)
	if ch < 10:
		a.append({ "file": "g_draco", "name": "Draco Malfoy", "klasse": ch - 3, "haus": 1, "vormund": "Lucius Malfoy", "sagt": "Da klebt ein Sickel dran. Rein ZUFÄLLIG.", "ja": "Mein Vater wird davon … angetan sein.", "sickel": 1 })
		a.append({ "file": "g_hermine", "name": "Hermine Granger", "klasse": ch - 3, "haus": 0, "vormund": "Dr. Granger", "sagt": "Mit Durchschlag, Beglaubigung und Inhaltsverzeichnis. Anlage C ist Zahnseide.", "ja": "Sie halten das Klemmbrett übrigens verkehrt herum." })
		if ch >= 7:
			a.append({ "file": "g_harry", "name": "Harry Potter", "klasse": ch - 3, "haus": 0, "vormund": "S. Black (Pate, gesucht)", "sagt": "Der ist wirklich mein Pate. Dass er gesucht wird, steht ja dabei.", "ja": "Echt? Einfach so? Sie lesen das GAR nicht, oder?" })
	if ch >= 8:
		a = a.filter(func(x): return x.file != "fred")
	return a.filter(func(x): return int(x.klasse) == 0 or int(x.klasse) >= 3)      # nach Hogsmeade darf man erst ab der dritten Klasse

func vorbereiten() -> void:
	stufe = clampi(int(buch().stufe), 1, 5)
	datum = _datum()
	sperre = rng.randi() % 4 if stufe >= 5 else -1
	liste_e.clear()
	kommt.clear()
	var nach := NACH.duplicate()
	_mischen(nach)
	var jungen := JUNGEN.duplicate()
	var maedel := MAEDEL.duplicate()
	_mischen(jungen)
	_mischen(maedel)
	var modelle := LEUTE.keys()
	_mischen(modelle)
	var gaeste := _gaeste()
	_mischen(gaeste)
	gaeste = gaeste.slice(0, 1 if stufe == 1 else 2)
	# welche Fehler es heute gibt: jeder neue kommt sicher dran
	var arten: Array = ["klasse", "datum", "vormund", "liste"]
	if stufe >= 2: arten.append("haus")
	if stufe >= 3: arten.append("siegel")
	if stufe >= 4: arten.append("nachsitzen")
	if stufe >= 5: arten.append("sperre")
	var plan: Array = []
	var n_norm := MENGE - gaeste.size()
	if stufe >= 2:
		plan.append(arten[-1])
	while plan.size() < int(round(n_norm * 0.5)):
		plan.append(_zieh(arten))
	if stufe >= 3:
		plan.append("bombe")
	while plan.size() < n_norm:
		plan.append("")
	_mischen(plan)
	for i in n_norm:
		var f: String = plan[i]
		var file: String = modelle[i % modelle.size()]
		if f == "sperre" or (f != "" and sperre >= 0 and LEUTE[file][0] == sperre) or (f == "" and sperre >= 0 and LEUTE[file][0] == sperre):
			var passt := modelle.filter(func(x): return (LEUTE[x][0] == sperre) == (f == "sperre"))
			file = _zieh(passt)
		var haus: int = LEUTE[file][0]
		var nn: String = nach.pop_back()
		var vor: String = maedel.pop_back() if LEUTE[file][1] else jungen.pop_back()
		var e := { "name": "%s %s" % [vor, nn], "klasse": rng.randi_range(3, 7), "haus": haus, "vormund": "%s %s" % [_zieh(ELTERN), nn], "strich": false }
		var z := { "file": file, "name": e.name, "klasse": e.klasse, "haus": haus, "datum": datum, "vormund": e.vormund, "siegel": stufe >= 3, "fehler": "", "bombe": f == "bombe", "sagt": _zieh(BESUCH["gut"]) }
		match f:
			"klasse":
				e.klasse = rng.randi_range(1, 2)
				z.klasse = e.klasse if rng.randf() < 0.3 else rng.randi_range(3, 4)
			"datum":
				z.datum = _falsches_datum()
			"vormund":
				z.vormund = _falscher_vormund(e.vormund)
			"haus":                                            # fremder Zettel: die Krawatte verrät ihn
				var anders := range(4).filter(func(h): return h != haus and h != sperre)
				e.haus = _zieh(anders)
				z.haus = e.haus
			"siegel":
				z.siegel = false
			"nachsitzen":
				e.strich = true
		if f != "" and f != "bombe":
			z.fehler = f
		if f != "":
			z.sagt = _zieh(BESUCH[f])
		if f != "liste":
			liste_e.append(e)
		kommt.append(z)
	for q in gaeste:
		var z2 := { "file": q.file, "name": q.name, "klasse": q.klasse, "haus": q.haus, "datum": q.get("datum", datum), "vormund": q.get("u", q.vormund), "siegel": stufe >= 3, "fehler": q.get("fehler", ""), "bombe": false, "sagt": q.sagt, "gast": q }
		if sperre >= 0 and z2.haus == sperre:
			z2.auch = z2.fehler                              # beide Gründe zählen
			z2.fehler = "sperre"
		if q.file != "":
			liste_e.append({ "name": q.name, "klasse": q.klasse, "haus": q.haus, "vormund": q.vormund, "strich": false })
		kommt.insert(rng.randi_range(2, kommt.size() - 1), z2)
	for i in 2:                                               # zwei, die gar nicht auftauchen
		var hh := rng.randi() % 4
		var n2: String = nach.pop_back()
		liste_e.append({ "name": "%s %s" % [_zieh(JUNGEN + MAEDEL), n2], "klasse": rng.randi_range(2, 7), "haus": hh, "vormund": "%s %s" % [_zieh(ELTERN), n2], "strich": stufe >= 4 and i == 0 })
	liste_e.sort_custom(func(a, b): return String(a.name).get_slice(" ", 1) < String(b.name).get_slice(" ", 1))

func regeln() -> Array:
	var r: Array = REGELN.duplicate()
	for k in NEUE:
		if stufe >= k:
			r.append(NEUE[k])
	if sperre >= 0:
		r.append("[b]%s[/b] hat Ausgangssperre. (Kronleuchter.)" % HAUS[sperre])
	return r

# ---------------- Oberfläche ----------------
func _papier(col: Color, rand: Color, m := 16) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.border_color = rand
	s.set_border_width_all(2)
	s.set_corner_radius_all(3)
	s.set_content_margin_all(m)
	s.shadow_color = Color(0, 0, 0, 0.45)
	s.shadow_size = 10
	s.shadow_offset = Vector2(2, 4)
	return s

func _text(gr: int, col := Color(0.2, 0.14, 0.09)) -> RichTextLabel:
	var r: RichTextLabel = g.ui.rich(gr, col)
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return r

func _ui_bauen() -> void:
	var ui: GameUI = g.ui
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.full.add_child(root)
	# Regeln links oben
	var rp := PanelContainer.new()
	rp.add_theme_stylebox_override("panel", _papier(Color(0.93, 0.87, 0.73), Color(0.5, 0.36, 0.2)))
	ui.place(rp, Control.PRESET_TOP_LEFT, 26, 26, 396, 60)
	rp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rp.rotation = -0.012
	root.add_child(rp)
	var rt := _text(19)
	rt.custom_minimum_size = Vector2(338, 0)
	var s := "[center][font_size=26][b]HEUTE[/b][/font_size]\n[font_size=24][color=#8a1a10][b]%s[/b][/color][/font_size][/center]\n" % datum
	var rr := regeln()
	for i in rr.size():
		var neu: bool = stufe >= 2 and int(buch().n) > 0 and i == rr.size() - 1 and not buch().get("alt%d" % stufe, false)
		s += "%d. %s%s[/color]\n" % [i + 1, "[color=#9a1a10]NEU! " if neu else "[color=#33241a]", rr[i]]
	rt.text = s
	rp.add_child(rt)
	# Klemmbrett rechts: die Liste
	var lp := PanelContainer.new()
	lp.add_theme_stylebox_override("panel", _papier(Color(0.95, 0.91, 0.80), Color(0.30, 0.19, 0.10), 14))
	(lp.get_theme_stylebox("panel") as StyleBoxFlat).set_border_width_all(9)
	(lp.get_theme_stylebox("panel") as StyleBoxFlat).content_margin_top = 30
	ui.place(lp, Control.PRESET_TOP_RIGHT, -566, 40, -26, 60)
	lp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(lp)
	var klammer := Panel.new()
	var ks := _papier(Color(0.55, 0.52, 0.47), Color(0.25, 0.23, 0.2))
	ks.shadow_size = 3
	ks.set_corner_radius_all(7)
	klammer.add_theme_stylebox_override("panel", ks)
	ui.place(klammer, Control.PRESET_TOP_RIGHT, -366, 26, -226, 62)
	klammer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(klammer)
	var gr := GridContainer.new()
	gr.columns = 4
	gr.add_theme_constant_override("h_separation", 12)
	gr.add_theme_constant_override("v_separation", 7)
	lp.add_child(gr)
	for k in ["Name", "Kl.", "Haus", "Vormund"]:
		var h: Label = ui.lbl(17, Color(0.45, 0.15, 0.08), ui.font_b)
		h.text = k
		gr.add_child(h)
	for e in liste_e:
		var spalten := [[e.name, 19, Color(0.16, 0.11, 0.08)], [str(e.klasse), 19, Color(0.16, 0.11, 0.08)], [HAUS[e.haus], 17, FARBE[e.haus]], [e.vormund, 18, Color(0.16, 0.11, 0.08)]]
		for c in spalten:
			var r := _text(c[1], c[2])
			r.autowrap_mode = TextServer.AUTOWRAP_OFF
			r.text = "[color=#a01810][s]%s[/s][/color]" % c[0] if e.strich else c[0]
			gr.add_child(r)
	# oben Mitte: Zeit, Zähler, was der Schüler sagt
	zeit_b = ui.bar(Color(0.80, 0.56, 0.20), 520, 16)
	ui.place(zeit_b, Control.PRESET_TOP_LEFT, 440, 30, 980, 46)
	root.add_child(zeit_b)
	stand_l = _text(21, Color(0.96, 0.9, 0.76))
	ui.outline(stand_l, 6)
	ui.place(stand_l, Control.PRESET_TOP_LEFT, 440, 50, 980, 80)
	root.add_child(stand_l)
	spruch_box = PanelContainer.new()
	spruch_box.add_theme_stylebox_override("panel", ui.dark(0.86))
	spruch_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(spruch_box, Control.PRESET_BOTTOM_LEFT, 440, -440, 980, -400)
	spruch_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	root.add_child(spruch_box)
	spruch = ui.lbl(22, Color(0.97, 0.92, 0.8), ui.font_i)
	spruch.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	spruch.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	spruch.custom_minimum_size = Vector2(490, 0)
	spruch_box.add_child(spruch)
	spruch_box.visible = false
	# Beschwerde (rosa Zettel) links unten
	klage_box = PanelContainer.new()
	klage_box.add_theme_stylebox_override("panel", _papier(Color(0.95, 0.72, 0.70), Color(0.6, 0.2, 0.2)))
	klage_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(klage_box, Control.PRESET_BOTTOM_LEFT, 26, -190, 396, -40)
	klage_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	klage_box.rotation = 0.02
	root.add_child(klage_box)
	klage_l = _text(20, Color(0.32, 0.06, 0.06))
	klage_l.custom_minimum_size = Vector2(336, 0)
	klage_box.add_child(klage_l)
	klage_box.visible = false
	# der Zettel
	zettel = PanelContainer.new()
	zettel.add_theme_stylebox_override("panel", _papier(Color(0.97, 0.94, 0.86), Color(0.55, 0.44, 0.3), 18))
	ui.place(zettel, Control.PRESET_BOTTOM_LEFT, 440, -388, 980, -106)
	zettel.pivot_offset = Vector2(270, 141)
	zettel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(zettel)
	zettel.visible = false
	# Stempel und Abtasten
	knopf.clear()
	var x := 440
	for q in [["1  DARF", 0, Color(0.13, 0.36, 0.14), 160], ["2  DARF NICHT", 1, Color(0.62, 0.08, 0.06), 214], ["3  Abtasten", 2, Color(0.3, 0.18, 0.08), 146]]:
		var b: Button = ui.button(q[0], "")
		b.custom_minimum_size = Vector2(q[3], 56)
		b.add_theme_font_size_override("font_size", 24 if q[1] < 2 else 20)
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(k, q[2])
		ui.place(b, Control.PRESET_BOTTOM_LEFT, x, -86, x + q[3], -30)
		x += int(q[3]) + 10
		b.pressed.connect(_druck.bind(q[1]))
		b.disabled = true
		root.add_child(b)
		knopf.append(b)
	var hl: Label = ui.lbl(15, Color(0.9, 0.84, 0.7))
	ui.outline(hl, 5)
	hl.text = "Erst den Fehler auf dem Zettel anklicken, dann ablehnen: gibt extra Lohn.     Esc: Feierabend"
	ui.place(hl, Control.PRESET_BOTTOM_LEFT, 440, -26, 980, -6)
	root.add_child(hl)

func _feld(vb: Control, id: String, titel: String, wert: String, schrift: Font, gr: int, col: Color) -> void:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l: Label = g.ui.lbl(18, Color(0.42, 0.33, 0.24), g.ui.font_i)
	l.text = titel
	l.custom_minimum_size = Vector2(124, 0)
	h.add_child(l)
	var b := Button.new()
	b.text = wert if wert != "" else "            "
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font", schrift)
	b.add_theme_font_size_override("font_size", gr)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, col)
	var leer := StyleBoxFlat.new()
	leer.bg_color = Color(0, 0, 0, 0)
	leer.content_margin_left = 10
	leer.content_margin_right = 10
	var hell := leer.duplicate()
	hell.bg_color = Color(0.75, 0.5, 0.15, 0.20)
	hell.set_corner_radius_all(6)
	for k in ["normal", "pressed"]:
		b.add_theme_stylebox_override(k, leer)
	for k in ["hover", "focus"]:
		b.add_theme_stylebox_override(k, hell)
	b.custom_minimum_size = Vector2(0, 40)
	b.pressed.connect(func(): markieren(id))
	h.add_child(b)
	vb.add_child(h)
	felder[id] = b

func _zettel_zeigen(z: Dictionary) -> void:
	for c in zettel.get_children():
		c.queue_free()
	felder.clear()
	marke = ""
	stempel = null
	siegel_n = null
	var tinte := Color(0.10, 0.12, 0.30)
	var hand: Font = load("res://fonts/Caveat-Bold.woff")
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 1)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zettel.add_child(vb)
	var kopf: Label = g.ui.lbl(22, Color(0.3, 0.2, 0.1), g.ui.font_b)
	kopf.text = "Erlaubnis für Hogsmeade"
	kopf.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(kopf)
	_feld(vb, "liste", "Name", z.name, hand, 30, tinte)
	_feld(vb, "klasse", "Klasse", str(z.klasse) if z.klasse > 0 else "", hand, 30, tinte)
	_feld(vb, "haus", "Haus", HAUS[z.haus] if z.haus >= 0 else "", hand, 30, tinte)
	_feld(vb, "datum", "gültig am", z.datum, hand, 30, tinte)
	var kind: bool = z.vormund in QUATSCH
	_feld(vb, "vormund", "Unterschrift", z.vormund, hand if kind else load("res://fonts/HomemadeApple.woff"), 30 if kind else 21, Color(0.35, 0.08, 0.30) if kind else Color(0.08, 0.07, 0.10))
	if stufe >= 3:                                           # Wachssiegel unten rechts
		var b := Button.new()
		b.custom_minimum_size = Vector2(76, 76)
		b.size = Vector2(76, 76)
		var st := StyleBoxFlat.new()
		if z.siegel:
			st.bg_color = Color(0.62, 0.07, 0.06)
			st.border_color = Color(0.42, 0.03, 0.03)
			st.set_border_width_all(7)
			b.text = "H"
		else:
			st.bg_color = Color(0, 0, 0, 0)
			st.border_color = Color(0.5, 0.4, 0.3, 0.45)
			st.set_border_width_all(2)
			b.text = "Siegel"
		st.set_corner_radius_all(38)
		for k in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(k, st)
		b.add_theme_font_override("font", load("res://fonts/IMFellEnglish.woff"))
		b.add_theme_font_size_override("font_size", 34 if z.siegel else 17)
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(k, Color(0.42, 0.02, 0.02) if z.siegel else Color(0.5, 0.4, 0.3, 0.7))
		b.pressed.connect(func(): markieren("siegel"))
		var halter := Control.new()
		halter.mouse_filter = Control.MOUSE_FILTER_IGNORE
		zettel.add_child(halter)
		halter.add_child(b)
		b.position = Vector2(412, 128)
		b.rotation = 0.14
		felder["siegel"] = b
	zettel.rotation = PI + 0.02 if z.has("gast") and z.gast.get("kopf", false) else rng.randf_range(-0.025, 0.02)
	zettel.visible = true
	zettel.modulate.a = 0.0
	var ziel := -388.0
	zettel.offset_top = ziel + 120
	zettel.offset_bottom = -106 + 120
	var tw := zettel.create_tween().set_parallel(true)
	tw.tween_property(zettel, "modulate:a", 1.0, 0.2)
	tw.tween_property(zettel, "offset_top", ziel, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(zettel, "offset_bottom", -106.0, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	g.audio.play("paper", -6.0, rng.randf_range(0.9, 1.15))

func markieren(id: String) -> void:
	if not bereit:
		return
	marke = "" if marke == id else id
	for k in felder:
		var b: Button = felder[k]
		for c in b.get_children():
			c.queue_free()
		if k == marke:                                       # roter Kringel
			var r := Panel.new()
			var s := StyleBoxFlat.new()
			s.bg_color = Color(0, 0, 0, 0)
			s.border_color = Color(0.80, 0.08, 0.05, 0.9)
			s.set_border_width_all(4)
			s.set_corner_radius_all(24)
			r.add_theme_stylebox_override("panel", s)
			r.set_anchors_preset(Control.PRESET_FULL_RECT)
			r.offset_left = -4; r.offset_right = 6; r.offset_top = 1; r.offset_bottom = 1
			r.rotation = -0.015
			r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(r)
	g.audio.play("ink", -10.0, 1.3)

func _sagt(t: String, wer := "") -> void:
	spruch.text = t if wer == "" else "%s: %s" % [wer, t]
	spruch_box.visible = t != ""

func _zaehler() -> void:
	stand_l.text = "[center]Zettel [b]%d[/b] von %d   ·   richtig [b]%d[/b]   ·   Beschwerden [b][color=#ff8a70]%s[/color][/b][/center]" % [mini(erledigt + 1, MENGE), MENGE, richtig, "●".repeat(klagen) + "○".repeat(3 - klagen)]

# ---------------- Ablauf ----------------
func beginn() -> void:
	if laeuft:
		return
	laeuft = true
	vorbereiten()
	richtig = 0; gruende = 0; klagen = 0; erledigt = 0; funde = 0; zeit = ZEIT; fertig = false; bereit = false
	var b := buch()
	g.control_lock = true
	if int(b.n) == 0:
		await g.say([
			["mcgonagall", "Der Hogsmeade-Tag gehört wieder Ihnen, Argus. Zettel, Liste, Regeln. Vergleichen, dann stempeln."],
			["filch", "Vergleichen kann ich. Ich vergleiche seit fünfundzwanzig Jahren. Früher war alles besser."],
			["mcgonagall", "Und wenn Sie jemanden ablehnen, KREISEN Sie bitte ein, warum. Letztes Mal stand bei allen „GESICHT“."],
			["filch", "War ja auch so."]])
	elif stufe >= 2 and not b.get("alt%d" % stufe, false):
		var neu := { 2: ["Neue Regel, Argus: Schauen Sie auf die KRAWATTE. Letztes Mal ging ein Ravenclaw als drei Hufflepuffs hinaus.", "Auf einem Zettel?"], 3: ["Ab heute nur mit Siegel. Und wenn etwas ZISCHT, tasten Sie die Taschen ab.", "Das mach ich sowieso. Beruflich. Und gern."],
			4: ["Wer Nachsitzen hat, ist auf der Liste durchgestrichen. Von Ihnen, übrigens.", "Ich weiß. Ich hab das LINEAL benutzt. Es war ein schöner Abend."], 5: ["Ein Haus hat Ausgangssperre. Jede Woche ein anderes. Es ging um einen Kronleuchter.", "Welcher?", ] }
		var x: Array = neu[stufe]
		await g.say([["mcgonagall", x[0]], ["filch", x[1]]] + ([["mcgonagall", "ALLE, Argus."]] if stufe == 5 else []))
	g.control_lock = true
	await g.ui.fade(1.0, 0.35)
	g.cine_begin()
	g.ui.letterbox(false, 0.01)
	g.place_actor(g.filch, T + Vector3(0.75, 0.05, 0.25), -PI / 2)
	g.place_actor(g.cat, T + Vector3(-0.75, 0.05, 1.9), PI)
	g.cine_shot(T + Vector3(1.05, 1.72, 1.45), T + Vector3(-1.75, 0.80, -0.32), 44.0)
	_ui_bauen()
	b["alt%d" % stufe] = true
	g.ui.choice_panel = root                                  # Maus frei, Gamepad wählt Knöpfe, Esc kommt als -1 an
	g.ui.choice_made.connect(_esc)
	if g.dev_mode == "":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for i in mini(5, kommt.size()):
		reihe.append(_npc(kommt[i], Vector3(0.0, Grounds.Y, -27.6 - i * 1.15)))
	_zaehler()
	await g.ui.fade(0.0, 0.4)
	_naechster()

func _npc(z: Dictionary, p: Vector3) -> Npc:
	if z.file == "":
		return null
	var n: Npc = g.make_npc(z.file, p, 0.0, "student")
	n.look_target = null
	n.set_map(z.name, z.has("gast"))
	return n

func _naechster() -> void:
	if fertig:
		return
	if erledigt >= MENGE:
		_schluss()
		return
	jetzt = kommt[erledigt]
	npc = reihe.pop_front()
	var hinten := erledigt + reihe.size() + 1
	if hinten < kommt.size():
		reihe.append(_npc(kommt[hinten], Vector3(-0.3, Grounds.Y, -34.0)))
	for i in reihe.size():
		if reihe[i]:
			(reihe[i] as Npc).go([Vector3(0.0, Grounds.Y, -27.6 - i * 1.15)], 1.4)
	_zaehler()
	if npc:
		npc.go([STELLE], 2.3)
		var bis := 0.0
		while is_instance_valid(npc) and npc.global_position.distance_to(STELLE) > 0.35 and bis < 2.2 and not fertig:
			await g.get_tree().process_frame
			bis += g.get_process_delta_time()
		if fertig or not is_instance_valid(npc):
			return
		npc.face_point(T + Vector3(1.0, 0, 1.1))                # zu Filch, aber so, dass man die Krawatte sieht
	else:
		for i in 4:
			g.audio.play("step%d" % i, -8.0)
			await g.get_tree().create_timer(0.24, false).timeout
		if fertig:
			return
	_sagt(jetzt.sagt)
	if jetzt.bombe:
		g.audio.play("zischen", -16.0, 1.6)
	_zettel_zeigen(jetzt)
	bereit = true
	for k in knopf:
		k.disabled = false

# Was wäre richtig? Für die Beschwerde – und fürs automatische Testen
func soll_durch() -> bool:
	return jetzt.fehler == "" and not jetzt.bombe

func _druck(i: int) -> void:
	if not bereit or fertig:
		return
	if i == 2:
		_abtasten()
		return
	_stempeln(i == 0)

func _abtasten() -> void:
	bereit = false
	for k in knopf:
		k.disabled = true
	zeit = maxf(0.5, zeit - 4.0)
	g.audio.play("paper", -8.0, 0.7)
	await g.get_tree().create_timer(0.7, false).timeout
	if fertig:
		return
	if jetzt.bombe:
		jetzt.bombe = false
		funde += 1
		g.audio.play("pickup")
		_sagt(_zieh(["STINKBOMBE! Größe L! … So. JETZT darfst du vielleicht.", "Drei Sekunden Restlaufzeit! Die riecht nach MEHR ARBEIT!", "Aha! Und was ist DAS? Kein Frühstück jedenfalls!"]), "Filch")
	elif npc == null:
		_sagt("Hier ist … ein Knie. In der Luft. Ein KNIE!", "Filch")
	else:
		_sagt(_zieh(["Ein Butterbrot. Von LETZTEM Jahr. Behalt's.", "Nichts. Verdächtig viel Nichts.", "Taschentuch. Gebraucht. Ich brauch jetzt selber eins."]), "Filch")
	bereit = true
	for k in knopf:
		k.disabled = false

func _stempeln(durch: bool) -> void:
	bereit = false
	for k in knopf:
		k.disabled = true
	var ok: bool = durch == soll_durch() if not (jetzt.bombe and jetzt.fehler == "") else not durch
	var feld := { "nachsitzen": "liste", "sperre": "haus" }
	var begr: bool = not durch and ok and jetzt.fehler != "" and marke != "" and marke in [feld.get(jetzt.fehler, jetzt.fehler), jetzt.get("auch", "")]
	g.audio.play("stempel", 0.0, 1.0 if durch else 0.8)
	stempel = Label.new()
	stempel.text = "DARF" if durch else "DARF NICHT"
	stempel.add_theme_font_override("font", load("res://fonts/Caladea-Bold.ttf"))
	stempel.add_theme_font_size_override("font_size", 64)
	stempel.add_theme_color_override("font_color", Color(0.10, 0.42, 0.14, 0.82) if durch else Color(0.72, 0.06, 0.05, 0.82))
	stempel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stempel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stempel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	zettel.add_child(stempel)
	stempel.pivot_offset = Vector2(250, 120)
	stempel.rotation = -0.2
	stempel.scale = Vector2.ONE * 1.5
	stempel.create_tween().tween_property(stempel, "scale", Vector2.ONE, 0.09)
	var gast: Dictionary = jetzt.get("gast", {})
	if durch:
		_sagt(gast.get("ja", _zieh(["Danke, Mr. Filch!", "Juhu! Butterbier!", "Sie sind ja gar nicht so … doch. Aber danke!", "Ich bring Ihnen was mit! Vielleicht!"])))
	else:
		var art: String = jetzt.fehler if jetzt.fehler != "" else ("bombe" if jetzt.bombe else "gut")
		_sagt(gast.nein if gast.has("nein") and ok else RAUS[art], "" if gast.has("nein") and ok else "Filch")
	if ok:
		richtig += 1
		if begr:
			gruende += 1
			g.audio.play("success", -12.0, 1.3)
		if durch and int(gast.get("sickel", 0)) > 0:
			g.add_sickel(int(gast.sickel), "Beweismittel")
		klage_box.visible = false
	else:
		klagen += 1
		g.audio.play("fail", -6.0)
		klage_l.text = "[b]BESCHWERDE Nr. %d[/b]\n%s\n[right][i]M. McGonagall[/i][/right]" % [klagen, KLAGE[jetzt.fehler if jetzt.fehler != "" else ("bombe" if jetzt.bombe else "gut")]]
		klage_box.visible = true
	erledigt += 1
	_zaehler()
	var weg := npc
	if weg:
		weg.go([Vector3(0.2, Grounds.Y, 0.0), Vector3(9.0, Grounds.Y, 10.0)] if durch else [Vector3(-1.6, Grounds.Y, T.z - 1.0), Vector3(-2.2, Grounds.Y, -36.5)], 2.4)
		g.get_tree().create_timer(9.0, false).timeout.connect(func():
			if is_instance_valid(weg): weg.queue_free())
	npc = null
	await g.get_tree().create_timer(0.75, false).timeout
	if fertig:
		return
	var tw := zettel.create_tween()
	tw.tween_property(zettel, "modulate:a", 0.0, 0.15)
	await g.get_tree().create_timer(0.35, false).timeout
	if fertig:
		return
	if klagen >= 3:
		_schluss()
	else:
		_naechster()

func _esc(i: int) -> void:
	if i != -1 or not laeuft or fertig:
		return
	if g.t - esc_t < 3.0:
		_schluss()
	else:
		esc_t = g.t
		_sagt("Feierabend? Dann noch einmal Esc.")

func _input(e: InputEvent) -> void:
	if not laeuft or not bereit or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	var k := [KEY_1, KEY_2, KEY_3].find((e as InputEventKey).physical_keycode)
	if k >= 0:
		get_viewport().set_input_as_handled()
		_druck(k)

var _sieh := 0.0
func _process(dt: float) -> void:
	if not laeuft:                                           # Tisch aufbauen, sobald die Geschichte des Jahres durch ist
		_sieh -= dt
		if _sieh <= 0.0:
			_sieh = 1.0
			if offen() == stand.is_empty():
				spawn()
		return
	if not laeuft or fertig or root == null:
		return
	if bereit:
		zeit -= dt
	zeit_b.value = zeit / ZEIT * 100.0
	if zeit <= 0.0:
		_schluss()

func _schluss() -> void:
	if fertig:
		return
	fertig = true
	bereit = false
	g.ui.choice_made.disconnect(_esc)
	g.audio.play("clank", -6.0, 1.4)
	await g.ui.fade(1.0, 0.4)
	g.ui.choice_panel = null
	root.queue_free()
	root = null
	for n in reihe + [npc]:
		if n and is_instance_valid(n):
			n.queue_free()
	reihe.clear()
	npc = null
	if g.dev_mode == "" and g.state == "play":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	g.cine_end()
	g.place_actor(g.filch, T + Vector3(0.75, 0.05, 0.25), PI)
	g.set_camera_behind(g.filch)
	laeuft = false
	_abrechnung()
	await g.ui.fade(0.0, 0.4)

func _abrechnung() -> void:
	var b := buch()
	if erledigt == 0:                                        # gleich wieder gegangen: zählt nicht
		return
	g.day_done["tor"] = richtig
	var gut := klagen == 0 and erledigt >= MENGE
	b.n = int(b.n) + 1
	b.summe = int(b.summe) + richtig
	var neu: bool = richtig > int(b.best)
	b.best = maxi(int(b.best), richtig)
	if klagen < 3 and richtig >= 8:
		b.stufe = mini(5, int(b.stufe) + 1)
	Bilanz.plus(g, "zettel", richtig)
	if funde > 0:
		Bilanz.plus(g, "conf", funde)
	var lohn := richtig + gruende
	g.ui.show_card("Torwache", "Fehlerfrei!" if gut else ("Abgelöst" if klagen >= 3 else "Tor zu"), "%d von %d richtig · %d gut begründet%s%s" % [richtig, MENGE, gruende, " · %d Stinkbomben" % funde if funde > 1 else (" · 1 Stinkbombe" if funde == 1 else ""), " · Rekord" if neu and int(b.n) > 1 else ""], 3.4)
	if lohn > 0:
		g.add_sickel(lohn, "Torwache")
	g.add_ansehen(4.0 if gut else (-3.0 if klagen >= 3 else 1.5), "Torwache")
	if gut:
		g.erfolge.gib("torwache")
	if int(b.summe) >= 60:
		g.erfolge.gib("zettel60")
	if klagen >= 3:
		g.bubble(g.filch, "Drei Beschwerden! DREI! Früher hieß das BEFÖRDERUNG!", 3.4, 2.3)
	elif gut:
		g.bubble(g.filch, "Zwölf Zettel. Null Fehler. Das rahm ich mir ein.", 3.4, 2.3)
	_weg()
