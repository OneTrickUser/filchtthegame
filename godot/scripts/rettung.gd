# Etappe D: Wege, Mrs. Norris zu retten. Jeder Weg bringt Rettungspunkte (Ruf.RESCUE_GOAL = 100).
# Man muss nicht alles machen – nur insgesamt genug. Leichte Wege bringen wenig und sind gedeckelt,
# riskante Wege bringen viel, können aber auch Punkte kosten. Überall nur „mittel“ reicht nicht.
#   Briefe fälschen (Schreibtisch)       leicht, 2–4 Punkte, max. 6 Briefe, Risiko: aufgeflogen
#   Rattenplage-Nachweis (Korridor)       Ratten vom Bootshaus freilassen, Mrs. Norris fängt sie vor Publikum
#   Schüler-Petition (ab Schüler 50)      12 Unterschriften sammeln, Dumbledore übergeben
#   Gutachten von Hagrid                  will dafür eine Phiole Drachenblut (aus Snapes Vorrat …)
#   Schulrat erpressen (Unterwelt 40)     Akte aus dem Schulleiterbüro + der Mann am Bootshaus; hohes Risiko
#   Gutes Wort bei Lehrern (Lehrer 50)    alle drei Tage, gelingt nicht immer
#   Tränke für den Schulrat               Hauptquest, je Trank viele Punkte
#   Kampagne (ab Schüler 75)              „Mrs. Norris – Schutzpatronin von Hogwarts“
class_name Rettung
extends Node

const RAT_SPOT := Vector3(-5.0, 0.0, 6.0)          # Korridor bei der Schülergruppe
const PETITION_GOAL := 12
const DESK := Vector3(-0.7, 0.0, -62.75)           # lokal (Annex), vor dem Schreibtisch
const SIGN_NO := ["Für die Katze? Niemals!", "Die hat mich letzte Woche verpetzt.", "Frag mich, wenn du nett bist. Also nie.", "Nee. Die starrt immer so."]
const SIGN_YES := ["Na gut. Sie ist ja irgendwie … flauschig.", "Klar! Ohne Mrs. Norris wär's langweilig.", "Aber nur, wenn sie mich nie wieder verpetzt.", "Okay. Aber sag's keinem."]

var g
var fr: FreeRoam
var w: Dictionary          # = g.ruf.wege (wird gespeichert)
var rats: Array = []
var rat_t := 0.0
var rat_root: Node3D

func setup(game, f: FreeRoam) -> void:
	g = game
	fr = f
	name = "Rettung"
	w = g.ruf.wege
	if fr.annex:
		g.add_interact({ "pos": DESK + Vector3(0, Annex.Y0, 0), "r": 1.0, "label": tisch_name(), "extra": true, "on_done": _desk })

# Ab Jahr 2 ist Mrs. Norris gerettet: am Schreibtisch wartet dann die Dienstpost
func vorbei() -> bool:
	return int(g.chapter) >= 5

func tisch_name() -> String:
	return "Schreibtisch: Dienstpost" if vorbei() else "Schreibtisch: Rettungspläne"

func _desk_it() -> void:
	g.add_interact({ "pos": DESK + Vector3(0, Annex.Y0, 0), "r": 1.0, "label": tisch_name(), "extra": true, "on_done": _desk })

# Jeden Tag (Fundsachen-Rhythmus): Interaktionen neu anlegen
func spawn() -> void:
	w = g.ruf.wege
	# Ratten freilassen (tagsüber, wenn Publikum da ist)
	if g.crowd and not g.dark_level and not vorbei():
		fr._add({ "pos": RAT_SPOT, "r": 1.6, "label": "Ratten freilassen (Rattenplage beweisen)",
			"cond": func(): return g.ruf.has_thing("ratten") and rats.is_empty(), "on_done": _release_rats })
		_spawn_petition()
		# McGonagall steht im Korridor (dort um ein gutes Wort bitten); die Petition bekommt Dumbledore in seinem Büro
		fr._add({ "pos": Vector3(2.3, 0, -56.0), "r": 1.8, "label": "McGonagall um ein gutes Wort für Mrs. Norris bitten",
			"cond": func(): return g.ansehen >= 50.0 and g.day - int(w.get("goodword_day", -9)) >= 3, "on_done": _teachers })
		fr._add({ "pos": Vector3(51.0, Annex.Y0 + 0.3, -5.5), "r": 1.7, "label": "Petition an Dumbledore übergeben", "rang": -1.0,
			"cond": petition_voll, "on_done": petition_ab })
	# Hagrid
	if fr.grounds:
		fr._add({ "pos": Grounds.HUT_DOOR + Vector3(-0.4, 0, -1.8), "r": 1.6, "label": "An Hagrids Tür klopfen", "on_done": _hagrid })

# Petition: Schüler unterschreiben lassen
func _spawn_petition() -> void:
	if g.crowd == null or g.dark_level or int(w.get("petition", -1)) < 0 or int(w.petition) >= PETITION_GOAL:
		return
	for n in g.crowd.npcs:
		if n.adult or n.teacher:
			continue
		var nd: Dictionary = n
		var key := "sig_%d" % nd.npc.get_instance_id()
		fr._add({ "pos": func(): return nd.npc.global_position if is_instance_valid(nd.npc) else Vector3(0, -100, 0), "r": 1.6,
			"label": "Petition unterschreiben lassen", "cond": func(): return not g.day_done.has(key) and int(w.petition) < PETITION_GOAL,
			"on_done": func(): _sign(nd, key) })

# ---------------- Schreibtisch: Briefe, Petition, Kampagne ----------------
func _desk() -> void:
	_desk_it()
	if vorbei():
		if fr.vs and fr.vs.desk_option():
			var c0: int = await g.choose("Schreibtisch", ["★ Die Verschwörung: Beweise gegen Lucius Malfoy …", "Dienstpost schreiben", "Fertig"])
			if c0 == 0:
				await fr.vs.decide()
			elif c0 == 1:
				await g.post.schreiben()
			return
		await g.post.schreiben()
		return
	var r: Ruf = g.ruf
	while true:
		var opts: Array = []
		var acts: Array = []
		var letters := int(w.get("letters", 0))
		if not g.day_done.has("brief"):
			if r.has_thing("briefpapier"):
				opts.append("Brief an den Schulrat – auf gefälschtem Schulrats-Papier"); acts.append("paper")
			opts.append("Brief als „besorgte Mutter eines Erstklässlers“"); acts.append("plain")
		if int(w.get("petition", -1)) < 0 and r.schueler >= 50.0:
			opts.append("Petition aufsetzen: „Mrs. Norris bleibt!“"); acts.append("petition")
		if not r.verdict_done() and r.rettung >= Ruf.RESCUE_GOAL:
			opts.append("Anhörung beim Schulrat jetzt beantragen (genug Punkte!)"); acts.append("hearing")
		if not w.get("kampagne", false) and r.schueler >= 75.0:
			opts.append("Kampagne starten: „Mrs. Norris – Schutzpatronin von Hogwarts“"); acts.append("kampagne")
		if fr.vs and fr.vs.desk_option():
			opts.append("★ Die Verschwörung: Beweise gegen Lucius Malfoy …"); acts.append("vs")
		opts.append("Fertig"); acts.append("close")
		var info := "[b]Rettungspunkte:[/b] %d von %d – %s\n" % [r.rettung, Ruf.RESCUE_GOAL, r.rescue_rank()]
		info += ("[b]Urteil:[/b] Mrs. Norris bleibt!\n" if r.verdict_done() else "[b]Anhörung des Schulrats:[/b] Tag %d (heute ist Tag %d)\n" % [r.hearing_day(), g.day])
		info += "Briefe geschrieben: %d von 6 (danach liest sie keiner mehr)%s\n" % [letters, " · heute schon einer" if g.day_done.has("brief") else ""]
		if int(w.get("petition", -1)) >= 0:
			info += "Petition: %d von %d Unterschriften\n" % [mini(int(w.petition), PETITION_GOAL), PETITION_GOAL]
		elif r.schueler < 50.0:
			info += "[i]Petition erst ab Schüler-Ansehen 50 (jetzt %d).[/i]\n" % int(r.schueler)
		if r.schueler < 75.0 and not w.get("kampagne", false):
			info += "[i]Kampagne erst ab Schüler-Ansehen 75.[/i]"
		var c: int = await g.choose("Rettungspläne", opts, info)
		if c < 0 or acts[c] == "close":
			return
		match acts[c]:
			"paper", "plain":
				await _letter(acts[c] == "paper")
			"petition":
				w["petition"] = 0
				g.ui.toast("Petition aufgesetzt. Jetzt tagsüber Schüler unterschreiben lassen (E bei Schülern).", 3.0)
				_spawn_petition()
			"hearing":
				await r.hearing()
				return
			"vs":
				await fr.vs.decide()
			"kampagne":
				w["kampagne"] = true
				g.audio.play("success")
				await g.ui.show_card("Kampagne!", "„Mrs. Norris – Schutzpatronin von Hogwarts“",
					"Plakate in jedem Gang. Ein Hufflepuff hat ein Lied geschrieben. Die Ravenclaws haben ausgerechnet, wie viele Mäuse sie im Jahr fängt.\nSogar ein paar Slytherins tragen den Anstecker. Ironisch. Aber sie tragen ihn.", 5.0)
				g.ruf.add_rescue(20, "Schüler-Kampagne für Mrs. Norris")

func _letter(paper: bool) -> void:
	g.day_done["brief"] = 1
	var n := int(w.get("letters", 0))
	w["letters"] = n + 1
	if paper:
		g.ruf.take_thing("briefpapier")
	g.audio.play("paper", -6.0)
	if n == 0 or randf() < 0.35:
		g.bubble(g.filch, "STEMPELN, STEMPELN! DU SCHEISS FORMULAR, ICH STEMPEL DICH TOT!", 2.6, 2.25)
		g.audio.play("clank", -8.0, 1.6)
	var caught := randf() < (0.15 if paper else 0.3)
	if caught:
		g.ruf.add_rescue(-5, "Gefälschter Brief aufgeflogen („Die Handschrift riecht nach Katzenfutter“)")
		g.add_ansehen(-4.0, "Ein gefälschter Brief an den Schulrat – und alle wissen, von wem.")
		return
	if n >= 6:
		g.ui.toast("Der Schulrat legt den Brief ungelesen zu den anderen. Es sind zu viele „besorgte Mütter“.", 2.6)
		return
	g.ruf.add_rescue(4 if paper else 2, "Brief an den Schulrat" + (" (auf echt gefälschtem Papier)" if paper else ""))

# ---------------- Petition ----------------
func _sign(n: Dictionary, key: String) -> void:
	g.day_done[key] = 1
	var p := clampf((g.ruf.schueler - 30.0) / 50.0, 0.1, 0.9)
	if not is_instance_valid(n.npc):
		return
	if randf() < p:
		w["petition"] = int(w.petition) + 1
		g.bubble(n.npc, SIGN_YES.pick_random(), 2.2, 2.25)
		g.audio.play("paper", -8.0)
		g.ui.toast("Unterschrift %d von %d" % [int(w.petition), PETITION_GOAL], 1.4)
		if int(w.petition) >= PETITION_GOAL:
			g.ui.toast("Genug Unterschriften! Ab zu Dumbledore (Schulleiterbüro, Wasserspeier im Treppenhaus).", 3.0)
	else:
		g.bubble(n.npc, SIGN_NO.pick_random(), 2.2, 2.25)

func petition_voll() -> bool:
	return int(w.get("petition", -1)) >= PETITION_GOAL and int(w.petition) < 999

func petition_ab() -> void:
	w["petition"] = 999
	await g.say([
		["filch", "Professor. Die Schüler … also, einige Schüler … haben da was unterschrieben."],
		["dumbledore", "Zwölf Unterschriften für Mrs. Norris. Argus, ich gestehe, damit habe ich nicht gerechnet."],
		["dumbledore", "Ich lege sie dem Schulrat vor. Ganz oben auf den Stapel."],
	])
	g.ruf.add_rescue(15, "Schüler-Petition bei Dumbledore abgegeben")

func _teachers() -> void:
	w["goodword_day"] = g.day
	var p := clampf((g.ansehen - 30.0) / 60.0, 0.1, 0.85)
	if randf() < p:
		await g.say([
			["filch", "Professor McGonagall … wenn der Schulrat fragt … Mrs. Norris ist doch eine gute Katze."],
			["mcgonagall", "Sie ist eine anstrengende Katze, Argus. Aber eine nützliche. Das werde ich auch so sagen."],
		])
		g.ruf.add_rescue(6, "Gutes Wort von McGonagall")
	else:
		await g.say([
			["filch", "Professor … ein gutes Wort für Mrs. Norris, beim Schulrat?"],
			["mcgonagall", "Argus. Ihre Katze war heute Morgen in meinem Teewasser. Fragen Sie mich ein andermal."],
		])
		g.add_ansehen(-2.0, "Peinlich.")

# ---------------- Hagrid ----------------
func _hagrid() -> void:
	var st := 2 if vorbei() else int(w.get("hagrid", 0))
	if st == 0:
		w["hagrid"] = 1
		await g.say([
			["hagrid", "Argus! Komm rein, komm rein – nee, warte, Fang sabbert gerade. Was gibt's?"],
			["filch", "Ein Gutachten. Von einem Wildhüter. Dass Mrs. Norris ein … wertvolles Tier ist."],
			["hagrid", "'n Gutachten? Hmm. Ich schreib dir eins, wenn du mir 'nen Gefallen tust."],
			["hagrid", "Ich bräucht' 'ne Phiole Drachenblut. Für … Forschung. Rein theoretisch. Snape hat welches, aber der gibt mir nix."],
			["filch", "Aus Snapes Vorratskammer. Natürlich. Warum auch nicht."],
		])
		g.ui.toast("Hagrid will eine Phiole Drachenblut (Snapes Vorratskammer – nur Mrs. Norris kommt ran, und es ist illegal).", 3.5)
	elif not vorbei() and g.ruf.has_thing("drachenblut"):
		g.ruf.take_thing("drachenblut")
		w["hagrid"] = 2
		await g.say([
			["hagrid", "Ist das …? Oh, Argus. Oh, du bist 'n Guter. Psst, kein Wort zu Dumbledore."],
			["hagrid", "Hier. „Mrs. Norris ist ein Geschöpf von großem Wert für die Schule.“ Unterschrieben, R. Hagrid, Wildhüter. Mit Stempel. Also, mit Daumen."],
		])
		g.ruf.add_rescue(14, "Gutachten von Hagrid")
	elif st == 2:
		var gags := [
			[["filch", "Hey, die Wolke da sieht aus wie ich! Na los Hagrid, salutier!"], ["hagrid", "Jawohl, Sir!"], ["filch", "Gut gemacht, Soldat."]],
			[["hagrid", "Felsenkekse, Argus? Frisch gebacken. Letzte Woche."], ["filch", "Ich hab noch Zähne. Will ich behalten."]],
			[["hagrid", "Wie geht's Mrs. Norris? Fang lässt grüßen."], ["filch", "Sag Fang, wenn er sie noch einmal ansabbert, wird er zu einem Bettvorleger."]],
		]
		var jahr: Array = { 5: [["hagrid", "Hast du Spinnen gesehen, Argus? Die laufen alle weg. In einer Reihe. Is' nich' normal."], ["filch", "Endlich mal jemand, der sich an die Laufrichtung hält."]],
			6: [["hagrid", "Seidenschnabel is' unschuldig! Er hat nur gebissen, weil Malfoy unhöflich war."], ["filch", "Die Katze macht das genauso. Guter Vogel."]],
			7: [["hagrid", "Madame Maxime mag meine Kröter, glaub ich. Hat laut geschrien vor Freude."], ["filch", "Du riechst nach Wagenschmiere, Hagrid."], ["hagrid", "Das is' für die HAARE."]],
			8: [["hagrid", "Die blauen Flecken? Hingefallen. Auf 'nen … Bruder. Baum! Auf 'nen Baum."], ["filch", "Der Baum hat nach dir gefragt. Laut. Der ganze Wald hat gewackelt."]],
			9: [["hagrid", "Aragog geht's nich' gut. Kommst du zur Beerdigung?"], ["filch", "Von der Riesenspinne? … Ich bring einen Besen mit. Wegen der Weben."]],
			10: [["hagrid", "Neunzehn Jahre, Argus. Und wir sind beide immer noch da."], ["filch", "Wer sonst soll das hier zusammenhalten. Du? Ich? … Ja. Wahrscheinlich wir."]] }.get(int(g.chapter), [])
		if not jahr.is_empty():
			gags.append(jahr)
			if int(w.get("hagrid_jahr", 0)) != int(g.chapter):          # der Spruch zum Schuljahr kommt zuerst
				w["hagrid_jahr"] = int(g.chapter)
				gags = [jahr]
		await g.say(gags.pick_random())
	else:
		await g.say([["hagrid", "Noch kein Drachenblut, Argus? Snapes Vorratskammer, unten im Kerker. Aber ich hab nix gesagt."]])
	fr._add({ "pos": Grounds.HUT_DOOR + Vector3(-0.4, 0, -1.8), "r": 1.6, "label": "An Hagrids Tür klopfen", "on_done": _hagrid })

# ---------------- Schulrat erpressen (beim Mann am Bootshaus) ----------------
func can_blackmail() -> bool:
	return not vorbei() and not w.get("erpressung", false) and g.ruf.has_thing("akte") and g.ruf.unterwelt >= 40.0

func blackmail() -> void:
	g.ruf.take_thing("akte")
	w["erpressung"] = true
	g.control_lock = true
	await g.ui.show_card("Ein kleiner Gefallen", "Der Mann am Bootshaus zeigt einem Schulrat die Akte",
		"Ein Brief. Ein Treffen in den Drei Besen. Ein Schulrat, der plötzlich sehr blass wird …", 3.5)
	g.control_lock = false
	if randf() < 0.6:
		g.ruf.add_rescue(25, "Ein Schulrat hat es sich „anders überlegt“")
		g.ruf.add("unterwelt", 5.0, "Respekt am Bootshaus")
	else:
		g.ruf.add_rescue(-15, "Erpressung ging schief – der Schulrat hat sich beschwert")
		g.add_ansehen(-10.0, "Erpressung eines Schulrats. Sogar Snape ist beeindruckt. Negativ.")

# ---------------- Rattenplage ----------------
func _release_rats() -> void:
	g.ruf.take_thing("ratten")
	var times := int(w.get("rats", 0))
	w["rats"] = times + 1
	# Hat ein Lehrer zugesehen?
	if g.crowd:
		for n in g.crowd.npcs:
			if n.teacher and is_instance_valid(n.npc) and n.npc.global_position.distance_to(g.filch.global_position) < 9.0:
				g.bubble(n.npc, "Argus! Haben Sie da gerade RATTEN ausgesetzt?!", 2.8, 2.25)
				g.ruf.add_rescue(-8, "Beim Aussetzen der Ratten erwischt")
				g.add_ansehen(-6.0, "Filch züchtet seine Rattenplage selbst.")
				return
	rat_root = Node3D.new()
	g.lnode(rat_root)
	for i in 12:
		var r := Node3D.new()
		rat_root.add_child(r)
		r.add_child(HdProps.make("Ratte", Vector3.ZERO, 0.0, { "scale": randf_range(0.95, 1.3) }))
		var a := randf() * TAU
		r.global_position = RAT_SPOT + Vector3(cos(a), 0, sin(a)) * randf_range(0.3, 1.0)
		var e := { "n": r, "dir": a, "turn": 0.0, "it": null }
		rats.append(e)
		e.it = g.add_interact({ "pos": func(): return r.global_position if is_instance_valid(r) else Vector3(0, -100, 0), "r": 0.8, "who": "cat",
			"label": "Ratte fangen!", "extra": true, "on_done": func(): _catch(e) })
	w["caught"] = 0
	rat_t = 90.0
	g.audio.play("alert", -8.0, 1.4)
	g.ui.toast("[b]RATTEN![/b] Schnell, Mrs. Norris (Q) – vor Publikum fangen! 90 Sekunden.", 3.0)

func _catch(e: Dictionary) -> void:
	if is_instance_valid(e.n):
		e.n.queue_free()
	rats.erase(e)
	w["caught"] = int(w.get("caught", 0)) + 1
	g.audio.play("pickup", -6.0, 1.8)
	g.ui.toast("Ratte %d von 12!" % int(w.caught), 0.9)
	if rats.is_empty():
		_rats_over()

func _process(dt: float) -> void:
	if rats.is_empty():
		return
	rat_t -= dt
	for e in rats:
		var r: Node3D = e.n
		if not is_instance_valid(r):
			continue
		e.turn -= dt
		if e.turn <= 0.0:
			e.turn = randf_range(0.4, 1.4)
			e.dir += randf_range(-1.6, 1.6)
		var to_c := RAT_SPOT - r.global_position
		to_c.y = 0
		if to_c.length() > 7.0:
			e.dir = atan2(to_c.x, to_c.z)
		# vor der Katze weglaufen
		var dc: Vector3 = r.global_position - g.cat.global_position
		dc.y = 0
		var sp := 1.4
		if dc.length() < 2.0:
			e.dir = lerp_angle(e.dir, atan2(dc.x, dc.z), 0.2)
			sp = 2.6
		var d := Vector3(sin(e.dir), 0, cos(e.dir))
		var np: Vector3 = r.global_position + d * sp * dt
		np.y = g.ground_at(np.x, np.z, 1.0)
		r.global_position = np
		r.rotation.y = e.dir
	if rat_t <= 0.0:
		_rats_over()

func _rats_over() -> void:
	for e in rats:
		if e.it != null:
			g.remove_interact(e.it)
		if is_instance_valid(e.n):
			e.n.queue_free()
	rats.clear()
	if is_instance_valid(rat_root):
		rat_root.queue_free()
	var c := int(w.get("caught", 0))
	var again := int(w.get("rats", 1)) > 1
	if c >= 10:
		g.ruf.add_rescue(6 if again else 12, "Rattenplage – und Mrs. Norris hat sie vor allen erledigt" + (" (schon wieder Ratten?)" if again else ""))
		g.ruf.add("schueler", 3.0, "„Die Katze ist ja doch nützlich!“")
		g.add_ansehen(2.0, "Die Ratten sind weg.")
	elif c >= 5:
		g.ruf.add_rescue(3 if again else 6, "Halbe Rattenplage erledigt")
	else:
		g.ruf.add_rescue(-2, "Die Ratten sind entwischt")
		g.add_ansehen(-4.0, "Ratten in den Gängen. Und die Katze guckt nur.")
