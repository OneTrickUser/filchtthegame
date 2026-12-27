# Schüler (und ein paar Erwachsene) in Schloss und Bahnhof: Gruppen unterhalten sich, Einzelne stehen herum,
# Läufer gehen Routen ab (Wegsuche), Filch kann ermahnen, Sprüche im Vorbeigehen, ein kleines Easter Egg.
class_name Crowd
extends Node

const SCOLD := ["Nicht rennen in den Gängen!", "Hände weg von den Rüstungen!", "Schuhe abtreten! Hier wurde gewischt!", "Ich hab dich im Auge, Bürschchen.", "Das ist dein Problem, mein Freund.",
	"Nach der Sperrstunde gehört ihr in die Betten!", "Wer hat hier Kaugummi hingeklebt?!"]
const REPLY := ["Ja, Mr. Filch.", "Wir gehen ja schon!", "'Tschuldigung …", "Ich hab gar nichts gemacht!", "*murmelt* Alter Griesgram …", "Kommt nicht wieder vor."]
const PASS_FILCH := ["Psst – Filch!", "Guten Abend, Mr. Filch …", "Schnell, weg hier.", "Bloß nicht auffallen.", "Der hat schon wieder schlechte Laune."]
# ganz selten: Schüler zitieren (die einzigen Schülersätze mit Sprachausgabe)
const QUOTE_KID := ["Schinken.", "Ey HALLO, ein Schwein!", "Alter, ich kann kein Englisch!", "Ich hab glaub ich grade meine Zunge verschluckt … das ist nicht gut.",
	"Ich kack Fische.", "Ich hab nen Freischwimmer.", "Ich hab seit drei Jahren nicht gekackt und mir geht's PRIMA.",
	"Harry, Giiirl! Deine Augenbrauen!", "Ich mag die Wand. Die ist so schön kalt und steinig.", "Rosinen?!", "Aber NUR NUSS!", "Herzlichen Kuchen!", "Hehehe … Popobums."]
const QUOTE_PAIRS := [["Ron, du kannst doch gar nix! Das ist so n einfacher Satz!", "Deine Mom ist n einfacher Satz!"], ["Guten Tag Amanda!", "Wer zum Teufel ist Amanda?"],
	["Existenztheorie: Ist etwas da, nur weil wir es sehen?", "Ich darf über sowas nicht nachdenken, sonst platzt mein Gehirn."],
	["In den Pestbeulen sind Maden!", "Den Maden geht's doch gut."], ["Erstmal ne Pepsi.", "Reg dich ab und bestell dir ne Cola."],
	["Los Drache, verbrenn Harry, ICH WILL FLEISCH!", "Ich komm da gleich hoch und GEB DIR FLEISCH!"],
	["Guten Morgen Kinder, ich bin der Udo!", "Da steht gar nicht Udo!", "Da steht gar nicht Eier!", "Ich hab gesagt, du sollst die Schnauze halten!"]]
# freche Schüler (etwa jeder fünfte): Sprüche oder Müll – die zu ermahnen bringt Ansehen
const RUDE := ["Na, Filch, wieder die Katze geknutscht?", "Riecht hier nach nassem Hausmeister.", "Wisch du mal schön, Opa.",
	"Deine Katze hat mehr Freunde als du.", "Mrs. Norris ist bestimmt deine Freundin, was?", "Schöner Mopp. Nimmst du den auch mit ins Bett?",
	"Ey Filch, da hinten ist noch ein Fleck. Und da. Und da.", "Fang doch, du alter Sack!", "Hausmeister Griesgram, höhöhö."]
const REGEN := ["Ich bin nass bis auf die Unterhose.", "Impervius! … Impervius! … Ach, egal.", "Bei dem Wetter Kräuterkunde. Danke, Sprout.", "Schnell rein! Und bloß nicht die Schuhe abtreten.", "Meine Eule weigert sich. Zu Recht.", "Meine Haare. MEINE HAARE."]
const NEBEL := ["Ron? … Du bist nicht Ron.", "Ich sehe nix. Bist du das, Filch?", "Irgendwas hat mich angefasst. Hoffentlich ein Busch.", "Perfektes Wetter zum Schwänzen."]
const LITTER_SAY := ["Ups.", "Hoppla, da ist mir was runtergefallen.", "Mach's weg, Filch!", "Für dich, Hausmeister!", "*lässt was fallen* … Was denn?"]
# Lehrer haben keine Angst vor Filch
const PASS_TEACHER := ["Guten Abend, Argus.", "Alles ruhig in den Gängen, Argus?", "Die Böden glänzen ja heute, Argus.", "Ah, Mr. Filch. Gründlich wie immer.",
	"Argus, Ihre Katze war wieder im Lehrerzimmer.", "Machen Sie nicht zu lange, Argus.", "Haben Sie Peeves heute schon gesehen?"]
const PASS_PARENT := ["Oh – guten Tag.", "Ist das der Hausmeister?", "Kinder, lasst den Mann durch.", "Verzeihung!"]
const PASS_TEACHER_CAT := ["Guten Abend, Mrs. Norris.", "Na, auf Streife, Mrs. Norris?", "Wo ist denn Argus?"]
const PASS_CAT := ["Ist das seine Katze?", "Die Katze petzt alles!", "Mrs. Norris … dann ist er nicht weit.", "Miez, miez … lieber nicht."]

var g
var npcs: Array = []     # { npc, group, route, leg, wait, say_t, cool, it, spooked, base_yaw }
var groups: Array = []   # { center, members, talker, next_swap, it, cool, lines, lines_at, no_scold }
var paths := {}
var t := 0.0
var sidx := 0
var wrong_streak := 0    # Ermahnungen hintereinander, die Unschuldige trafen
var litter: Array = []
var regel := ""           # Filchs eigene Hausordnung (hausordnung.gd)
var quote_t := -60.0      # letzter Zitat-Spruch (selten halten)
var jahr_t := -20.0       # letztes Schülergespräch über das laufende Schuljahr
var jahr_nr := -1
var talk_until := 0.0     # solange ein festes Gespräch / ein Spruch läuft: keine weiteren Sprüche

# Solange eine Figur mit eigenem Auftritt da ist, bleibt ihr Doppelgänger in der Menge unsichtbar
func doppelt(n: Npc) -> void:
	for e in npcs:
		if is_instance_valid(e.npc) and e.npc.scene_file == n.scene_file and e.npc != n:
			var p: Npc = e.npc
			p.visible = false
			n.tree_exited.connect(func():
				if is_instance_valid(p):
					p.visible = true)

static func castle_defs(kap := 0) -> Array:
	var liste := _castle_defs()
	if kap == 10:                    # neunzehn Jahre später: neue Schulleiterin
		var gr: Dictionary = liste[3]
		gr.files = ["g_hagrid", "g_mcgonagall"]
		gr.einmal = "epilog"
		gr.r = 0.9
		gr.lines = Zeit.LEHRER[10][0]
		gr.spaeter = Zeit.LEHRER[10]
	elif Zeit.trauer(kap):
		liste[3].files = ["g_hagrid", "g_mcgonagall"]
		liste[3].einmal = "trauer"
		liste[3].r = 0.9
		liste[3].lines = Zeit.TRAUER[0]
		liste[3].spaeter = Zeit.TRAUER
	elif Zeit.LEHRER.has(kap):       # jedes Schuljahr eigene Gespräche
		liste[3].einmal = "jahr%d" % kap
		liste[3].lines = Zeit.LEHRER[kap][0]
		liste[3].spaeter = Zeit.LEHRER[kap] + liste[3].spaeter.slice(3)
	return liste

static func _castle_defs() -> Array:
	return [
		{ "type": "group", "at": Vector3(-5, 0, 13), "n": 3, "r": 0.8 },
		{ "type": "group", "at": Vector3(11.5, 0, -16), "n": 2, "r": 0.6, "rot": 1.2 },
		{ "type": "single", "at": Vector3(-3.2, 0, -48.5), "yaw": PI / 2 },
		{ "type": "group", "at": Vector3(2.3, 0, -57.2), "files": ["g_dumbledore", "g_mcgonagall"], "adult": true, "r": 0.7, "rot": PI / 2, "no_scold": true,
			"einmal": "hagrid", "lines": [[1, "Hagrid? Ist das nicht dieser hässliche, haarige Kerl?"], [0, "Sie haben „fett“ vergessen."]],
			"spaeter": [
				[[1, "Albus, der Junge ist seit einer Stunde da und hat schon einen Besen kaputt."], [0, "Ein vielversprechender Anfang."]],
				[[0, "Minerva, haben Sie meine Socken gesehen?"], [1, "Sie tragen sie, Albus. An den Händen."]],
				[[1, "Der dritte Stock. Müssen Sie es den Kindern wirklich beim Essen SAGEN?"], [0, "Natürlich. Sonst weiß ja niemand, wo er nicht hinsoll."]],
				[[0, "Zitronenbrausebonbon?"], [1, "Nein, danke. Immer noch nicht. Seit elf Jahren nicht."]],
				[[1, "Fünfzig Punkte Abzug. War das zu hart?"], [0, "Ich gebe am Ende einfach wieder welche dazu. Das merkt keiner."]],
				[[0, "Riechen Sie das? Frisch gewischt."], [1, "Das ist Essig, Albus."], [0, "Herrlich."]],
			] },
		{ "type": "walker", "route": [Vector3(-8, 0, 3), Vector3(0, 0, -28), Vector3(-1.5, 0, -51)] },
		{ "type": "walker", "route": [Vector3(6, 0, -11), Vector3(-6, 0, -3), Vector3(-2, 0, 16), Vector3(12, 0, 17)] },
	]

static func station_defs() -> Array:
	return [
		{ "type": "group", "at": Vector3(7.6, 0, -1.6), "files": ["mum", "kid1", "kid2"], "adult0": true, "r": 0.8 },
		{ "type": "group", "at": Vector3(5.2, 0, -9.0), "n": 2, "r": 0.6, "rot": 0.6, "lines": [[0, "Wir haben Koffer, wir haben Koffer!"]] },
		{ "type": "single", "at": Vector3(-5.0, 0, 18.0), "yaw": 1.2, "file": "kid3" },
		{ "type": "walker", "route": [Vector3(1.5, 0, -6), Vector3(1.5, 0, -25), Vector3(6.0, 0, -21)], "file": "kid4" },
	]

static func village_defs() -> Array:
	return [
		{ "type": "group", "at": Vector3(7.0, 0, -31.0), "n": 3, "r": 0.8 },
		{ "type": "group", "at": Vector3(2.0, 0, -4.0), "n": 2, "r": 0.6, "rot": 0.8 },
		{ "type": "single", "at": Vector3(4.0, 0, -41.0), "yaw": -PI / 2 },
		{ "type": "walker", "route": [Vector3(2.4, 0, -12), Vector3(2.4, 0, -46), Vector3(7.5, 0, -44)] },
		{ "type": "group", "at": Vector3(14.9, 0, -77.5), "n": 2, "r": 0.55, "rot": 0.4 },
		{ "type": "single", "at": Vector3(21.4, 0, -107.0), "yaw": 0.3 },
	]

func next_student() -> String:
	var f := "s%d" % (sidx % 8)
	sidx += 1
	return f

func setup(game, defs: Array) -> void:
	g = game
	for d in defs:
		if d.type == "group" and "g_dumbledore" in d.get("files", []) and g.ruf.wege.get("dialog_" + d.einmal, false):
			d = d.duplicate()           # Dumbledore sitzt sonst in seinem Büro: McGonagall plaudert mit Flitwick
			d.files = ["g_flitwick", "g_mcgonagall"]
			d.einmal = "kollegen"
			d.lines = Zeit.KOLLEGEN[0]
			d.spaeter = Zeit.KOLLEGEN
		if d.type == "group":
			var files: Array = d.get("files", [])
			if files.is_empty():
				for i in d.n:
					files.append(next_student())
			var grp := { "center": d.at, "members": [], "talker": 0, "next_swap": 3.0 + randf() * 3.0, "it": null, "cool": 0.0,
				"lines": d.get("lines", []), "einmal": d.get("einmal", ""), "spaeter": d.get("spaeter", []), "lines_at": -99.0, "no_scold": d.get("no_scold", false) }
			groups.append(grp)
			for i in files.size():
				var a: float = TAU * i / files.size() + d.get("rot", 0.0)
				var r: float = d.get("r", 0.75)
				var p: Vector3 = d.at + Vector3(sin(a) * r, 0, cos(a) * r)
				var adult: bool = d.get("adult", false) or (i == 0 and d.get("adult0", false))
				var n := _make(files[i], p, adult)
				n.gid = groups.size() - 1
				n.mi = i
				n.base_yaw = atan2(d.at.x - p.x, d.at.z - p.z)
				n.npc.face(n.base_yaw)
				grp.members.append(n)
		elif d.type == "walker":
			var n := _make(d.get("file", next_student()), d.route[0], d.get("adult", false))
			n.route = d.route
			n.leg = 0
			n.wait = 1.0 + randf() * 3.0
			n.speed = d.get("speed", 1.35)
			for k in d.route.size():
				_plan(n, k)
		else:
			var n := _make(d.get("file", next_student()), d.at, false)
			n.base_yaw = d.get("yaw", 0.0)
			n.npc.face(n.base_yaw)
	_schmuggel()
	for gr in groups:
		if not gr.no_scold:
			_offer(gr)
			if g.freeroam != null:
				_offer_bags(gr)
	for n in npcs:
		if n.gid < 0:
			_offer(n)

# Ein, zwei von zehn Schülern spazieren mit Verbotenem in der Hand herum. Filch darf es einkassieren.
const VERBOTEN := ["frisbee", "jojo", "rakete", "quietsch", "schachtel", "stinkbombe"]
const HER := ["Her damit! Das steht auf der LISTE.", "Was haben wir denn DA?! Konfisziert!", "Verboten seit 1973. Von MIR. Gib her.", "Das kommt in die Schublade. Und du gleich hinterher."]
const WEG := ["Hey! Das war TEUER!", "Das ist gar nicht meins!", "Mein Onkel arbeitet im Ministerium!", "Och nö …", "Das hab ich GEFUNDEN!", "Kriege ich das am Schuljahresende wieder?"]

func _schmuggel() -> void:
	if g.castle == null:
		return
	var kinder: Array = npcs.filter(func(n): return not n.adult and not n.teacher and n.npc.model.find_child("Skeleton3D", true, false) != null)
	kinder.shuffle()
	for n in kinder.slice(0, maxi(1, roundi(kinder.size() * randf_range(0.1, 0.2)))):
		var art: String = VERBOTEN.pick_random()
		var o := HdProps.make(Funde.ARTEN[art][2], Vector3.ZERO, 0.0, { "scale": float(Funde.ARTEN[art][3]) * 0.8 })
		n.npc.in_hand(o)
		n["art"] = art
		n["ding"] = o

func _traeger(target: Dictionary):
	for m in (target.members if target.has("center") else [target]):
		if m.get("art", "") != "":
			return m
	return null

func _abnehmen(m: Dictionary) -> void:
	var art: String = m.art
	m.art = ""
	if is_instance_valid(m.ding):
		m.ding.queue_free()
	g.add_conf(1, art)
	g.audio.play("pickup", -8.0, 0.8)
	g.ui.toast("Abgenommen: [b]%s[/b]" % Funde.ARTEN[art][0], 1.8)

# Offene Welt: Mrs. Norris kann in den Schultaschen einer Gruppe wühlen (einmal am Tag je Gruppe)
func _offer_bags(gr: Dictionary) -> void:
	var key := "taschen_%d_%d" % [int(gr.center.x), int(gr.center.z)]
	if g.day_done.has(key):
		return
	var bag := HdProps.make("Schultasche", Vector3.ZERO)
	g.lnode(bag)
	bag.global_position = gr.center
	bag.rotation.y = randf() * TAU
	gr["bag"] = bag
	gr["bag_it"] = g.add_interact({ "pos": gr.center, "r": 1.3, "who": "cat", "label": "In den Schultaschen wühlen", "extra": true, "hold": 1.2,
		"on_done": func():
			g.day_done[key] = 1
			gr.bag_it = null
			g.ruf.steal_from_bag() })

func _make(file: String, p: Vector3, adult: bool) -> Dictionary:
	var npc: Npc = g.make_npc(file, p, 0.0, "adult" if adult else "student")
	npc.rig.idle_type = "look"
	npc.rig.idle_rate = 0.8 + randf() * 0.4
	npc.look_range = 4.5
	# Wesen: nur ~40 % reagieren überhaupt auf Filch, davon etwa die Hälfte frech
	var r := randf()
	var mood := "quiet" if r < 0.6 else ("polite" if r < 0.8 else "rude")
	var n := { "npc": npc, "file": file, "adult": adult, "teacher": file.begins_with("g_"), "gid": -1, "mi": 0, "route": [], "leg": 0, "wait": 0.0, "speed": 1.35, "say_t": -99.0, "cool": 0.0, "it": null,
		"spooked": 0.0, "base_yaw": 0.0, "members": [], "mood": mood, "guilty": -99.0 }
	npcs.append(n)
	return n

# Wegsuche beim Laden (hinter der Blende). Früher in Hintergrund-Threads – das hat auf PCs mit
# vielen Kernen das Kollisionsraster gleichzeitig umgebaut und das Spiel abstürzen lassen.
func _plan(n: Dictionary, k: int) -> void:
	var from: Vector3 = n.route[k]
	var to: Vector3 = n.route[(k + 1) % n.route.size()]
	var key := "%d_%d" % [n.npc.get_instance_id(), k]
	if g.castle == null:
		paths[key] = [from, to]
		return
	var p: Array = g.castle.find_path(from, to, 0.3)
	if p.is_empty():
		p = [from, to]
	paths[key] = p

func _say(npc: Node3D, text: String, sec := 2.4) -> void:
	if npc is Node3D and not (npc as Node3D).visible:        # gerade durch seinen eigenen Auftritt ersetzt
		return
	g.bubble(npc, text, sec, 2.25)

func _offer(target: Dictionary) -> void:
	var is_group: bool = target.has("center")
	var posf := func(): return target.center if is_group else target.npc.global_position
	var done := func():
		target.it = null
		target.cool = t + 35.0
		var traeger = _traeger(target)
		_say(g.filch, HER.pick_random() if traeger != null else SCOLD.pick_random(), 2.2)
		Zeugnis.plus(g, "erm")
		var list: Array = target.members if is_group else [target]
		# Wer gerade frech war oder Müll fallen ließ, ist „schuldig“
		var culprit = null
		for m in list:
			if m.guilty > t:
				culprit = m
		if traeger != null:
			culprit = traeger
			_abnehmen(traeger)
		var who: Dictionary = culprit if culprit != null else list.pick_random()
		var reply := func():
			await g.wait(0.9)
			if is_instance_valid(who.npc):
				var pool: Array = ["Wie bitte?!", "Ich bin hier nur zu Besuch!", "Na hören Sie mal!"] if who.get("adult", false) else REPLY
				if culprit == null and not who.get("adult", false):
					pool = ["Was?! Ich hab doch gar nichts gemacht!", "Ich steh hier nur!", "Hä? Wieso ich?", "Der spinnt doch …"]
				if traeger != null:
					pool = WEG
				_say(who.npc, pool.pick_random())
		reply.call()
		for m in list:
			m.spooked = t + 4.0
			m.say_t = t + 20.0
			m.wait = maxf(m.wait, 2.5)
			m.guilty = -99.0
		if culprit != null and regel in ["huepfen", "lachen"] and not culprit.get("adult", false) and not culprit.get("teacher", false) and g.freeroam != null and g.freeroam.ho:
			g.freeroam.ho.bussgeld()
		if culprit != null:
			wrong_streak = 0
			g.add_ansehen(1, "Frechdachs erwischt")
			if not culprit.get("adult", false) and not culprit.get("teacher", false):
				g.kartei.neu(0.7)
			if g.freeroam != null:
				g.ruf.nudge("schueler", -0.5)
				if not culprit.get("adult", false) and traeger == null:
					g.ruf.confiscate_from()
		else:
			wrong_streak += 1
			if g.freeroam != null:
				g.ruf.nudge("schueler", -1.0)
			if wrong_streak >= 5:
				wrong_streak = 0
				g.add_ansehen(-3, "Die Schüler beschweren sich über den Hausmeister, der grundlos herumschreit.")
	target.it = g.add_interact({ "pos": posf, "r": 2.3 if is_group else 1.7, "who": "filch", "extra": true,
		"label": func():
			var m = _traeger(target)
			return "Ermahnen" if m == null else "%s abnehmen" % Funde.ARTEN[m.art][0],
		"cond": func(): return t > target.cool, "on_done": done })

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	t += dt
	var A: Vector3 = g.active.global_position
	var F: Vector3 = g.filch.global_position
	var is_cat: bool = g.active == g.cat
	# Kapitelwechsel räumt alle Interaktionen ab – liegt der Müll noch da, muss man ihn auch weiter aufheben können
	for e in litter:
		if is_instance_valid(e.node) and not g.interactables.has(e.it):
			_muell_angebot(e)
	for gr in groups:
		if not gr.no_scold and gr.it == null and t > gr.cool:
			_offer(gr)
		# festes Gespräch, wenn man vorbeikommt
		if not gr.lines.is_empty() and t - gr.lines_at > (45.0 if gr.spaeter.is_empty() else 100.0) and t > talk_until and not g.ui.dialog_active and Vector2(A.x - gr.center.x, A.z - gr.center.z).length() < 7.0 \
				and absf(A.y - gr.center.y) < 3.0:
			gr.lines_at = t
			# der erste Dialog kommt nur ein einziges Mal im Spiel, danach wechseln die anderen durch
			if gr.einmal != "":
				if g.ruf.wege.get("dialog_" + gr.einmal, false):
					gr["dnr"] = (int(gr.get("dnr", randi() % gr.spaeter.size())) + 1) % gr.spaeter.size()
					gr.lines = gr.spaeter[gr.dnr]
				g.ruf.wege["dialog_" + gr.einmal] = true
			_play_lines(gr)
		# Schüler tuscheln über das laufende Schuljahr (reihum, damit sich nichts wiederholt)
		elif regel != "ruhe" and gr.lines.is_empty() and not gr.no_scold and _tuschelt(gr, A) and t - jahr_t > 55.0 and randf() < dt * 0.35:
			var alle := Zeit.tuscheln(int(g.chapter))
			jahr_t = t
			jahr_nr = (jahr_nr + 1) % alle.size() if jahr_nr >= 0 else randi() % alle.size()
			var zeilen: Array = []
			for i in alle[jahr_nr].size():
				zeilen.append([i % 2, alle[jahr_nr][i]])
			_play_lines({ "lines": zeilen, "members": gr.members, "talker": 0, "next_swap": 0.0 })
		# ganz selten: zwei Schüler zitieren sich gegenseitig
		elif regel != "ruhe" and gr.lines.is_empty() and not gr.no_scold and gr.members.size() >= 2 and not gr.members[0].adult and not gr.members[0].teacher and t > talk_until and t - quote_t > 150.0 \
				and not g.ui.dialog_active and Vector2(A.x - gr.center.x, A.z - gr.center.z).length() < 6.0 and absf(A.y - gr.center.y) < 3.0 and randf() < dt * 0.04:
			quote_t = t
			var qp: Array = QUOTE_PAIRS[randi() % QUOTE_PAIRS.size()]
			var ql: Array = []
			for qi in qp.size():
				ql.append([[0, 1, 2, 0][qi] % gr.members.size(), qp[qi]])
			_play_lines({ "lines": ql, "members": gr.members, "talker": 0, "next_swap": 0.0 })
		gr.next_swap -= dt
		if gr.next_swap < 0.0:
			gr.talker = (gr.talker + 1) % maxi(1, gr.members.size())
			gr.next_swap = 3.0 + randf() * 4.0
	for n in npcs:
		var npc: Npc = n.npc
		if n.gid < 0 and n.it == null and t > n.cool:
			_offer(n)
		var p := npc.global_position
		npc.look_target = g.active
		var kind: bool = not n.adult and not n.teacher
		var vorfahrt := regel == "katze" and kind and Vector2(g.cat.global_position.x - p.x, g.cat.global_position.z - p.z).length() < 2.8 and absf(g.cat.global_position.y - p.y) < 2.0
		if vorfahrt:
			npc.look_target = g.cat
		if npc.rig:       # § 112: Hüpfen verboten. Also hüpfen sie.
			if regel == "huepfen" and kind and n.spooked < t and Vector2(F.x - p.x, F.z - p.z).length() < 8.0 and absf(F.y - p.y) < 2.0 and (n.gid * 3 + n.mi + npcs.find(n)) % 5 < 3:
				if not n.has("huepf"):
					n.huepf = npc.rig.base_y
				n.guilty = t + 2.0
				npc.rig.base_y = n.huepf + absf(sin(t * 6.5 + float(n.mi))) * 0.17
			elif n.has("huepf"):
				npc.rig.base_y = move_toward(npc.rig.base_y, n.huepf, dt * 1.2)
				if is_equal_approx(npc.rig.base_y, n.huepf):
					n.erase("huepf")
		if not n.route.is_empty():
			var blocked_ahead := Vector2(F.x - p.x, F.z - p.z).length() < 1.6 and cos(atan2(F.x - p.x, F.z - p.z) - npc.yaw) > 0.3
			if n.wait > 0.0:
				n.wait -= dt
			elif npc.arrived():
				var key := "%d_%d" % [npc.get_instance_id(), n.leg]
				if n.get("walking", false):
					n.walking = false
					n.leg = (n.leg + 1) % n.route.size()
					n.wait = 2.0 + randf() * 5.0
				elif paths.has(key):
					npc.go(paths[key], n.speed)
					n.walking = true
			npc.move_speed = 0.0 if (blocked_ahead or vorfahrt or n.spooked > t) else n.speed
		if n.gid >= 0:
			npc.rig.idle_type = "talk" if groups[n.gid].talker == n.mi else "listen"
		# Spruch im Vorbeigehen – nur wer überhaupt reagiert (Lehrer und Eltern immer, Schüler etwa 40 %)
		var reacts: bool = (n.adult or n.teacher or n.mood != "quiet" or regel != "") and not (g.freeroam != null and g.ruf.cloaked())
		if reacts and t > talk_until and Vector2(A.x - p.x, A.z - p.z).length() < 3.2 and t - n.say_t > 25.0 and randf() < dt * 0.6 and not g.ui.dialog_active:
			n.say_t = t
			talk_until = t + 3.0
			var pool: Array = PASS_CAT if is_cat else PASS_FILCH
			if n.teacher:
				pool = PASS_TEACHER_CAT if is_cat else PASS_TEACHER
			elif n.adult:
				pool = PASS_PARENT
			elif regel != "" and (is_cat if regel == "katze" else not is_cat):
				pool = Hausordnung.SPRUECHE[regel]
				if regel == "lachen":
					n.guilty = t + 30.0
				elif regel == "gruss":
					g.ruf.nudge("schueler", -0.2)
			elif n.mood == "rude" and not is_cat:
				n.guilty = t + 30.0
				if randf() < 0.5 and litter.size() < 12:
					pool = LITTER_SAY
					_drop_litter(p)
				else:
					pool = RUDE
			if pool == PASS_FILCH and t - quote_t > 90.0 and randf() < 0.1:
				pool = QUOTE_KID
				quote_t = t
			if g.wetter and g.wetter.art != "klar" and not n.teacher and not n.adult and pool != LITTER_SAY and regel == "" and g.wetter.draussen(p) and randf() < 0.5:
				pool = REGEN if g.wetter.art == "regen" else NEBEL
			_say(npc, pool.pick_random())
			if is_cat and regel != "katze" and g.freeroam != null and (n.teacher or n.adult or randf() < 0.3):
				g.ruf.complaint("Jemand hat sich über Mrs. Norris beschwert.")

func _tuschelt(gr: Dictionary, A: Vector3) -> bool:
	return gr.members.size() >= 2 and not gr.members[0].adult and not gr.members[0].teacher and t > talk_until and not g.ui.dialog_active \
		and Vector2(A.x - gr.center.x, A.z - gr.center.z).length() < 6.5 and absf(A.y - gr.center.y) < 3.0 and g.chapter_ref is not Prologue and not Zeit.tuscheln(int(g.chapter)).is_empty()

# Müll fallen lassen: zerknülltes Pergament oder Bonbonpapier – Filch kann es aufheben
func _drop_litter(p: Vector3, no_throw := false) -> void:
	# Goldener Flummi (Duellierclub): Filch kann Geworfenes mit E aus der Luft fangen
	if not no_throw and g.perks.has("flummi") and g.active == g.filch and not g.control_lock:
		if await _throw_at_filch(p):
			return
	var n := Node3D.new()
	g.lnode(n)
	# neben den Schüler, nicht unter ihn, und nicht auf anderen Müll – sonst greift E daneben
	var ort := p
	for i in 12:
		var a := randf() * TAU
		ort = p + Vector3(cos(a), 0, sin(a)) * randf_range(0.7, 1.3)
		var frei := true
		for l in litter:
			if is_instance_valid(l.node) and l.node.global_position.distance_to(ort) < 1.3:
				frei = false
		if frei and Wege.gerade(g.get_viewport().world_3d.direct_space_state, p, ort, 0.2):
			break
	ort.y = (g.ground_at(ort.x, ort.z, p.y + 0.6) if g.castle else p.y) + 0.03
	n.global_position = ort
	if randf() < 0.5:
		n.add_child(HdProps.make("Papierknaeuel", Vector3(0, 0.02, 0), randf() * TAU))
	else:
		n.add_child(HdProps.make("Bonbonpapier", Vector3(0, -0.025, 0), randf() * TAU, { "mat": { "Bonbonpapier": HdProps.material(["Ware_Rot", "Ware_Gruen", "Ware_Gelb", "Ware_Violett", "Ware_Blau"].pick_random()) } }))
	var e := { "node": n, "it": null }
	litter.append(e)
	_muell_angebot(e)

func _muell_angebot(e: Dictionary) -> void:
	var n: Node3D = e.node
	e.it = g.add_interact({ "pos": n.global_position, "r": 1.2, "who": "filch", "label": "Müll aufheben", "extra": true,
		"on_done": func():
			g.audio.play("pickup", -8.0, 0.8)
			if g.freeroam != null:
				g.day_done["muell"] = int(g.day_done.get("muell", 0)) + 1
				g.add_sickel(1, "Müll aufgesammelt")
				if g.freeroam.kk:
					g.freeroam.kk.bean_drop("lag im Müll (noch gut!)", 0.18)
			litter.erase(e)
			if is_instance_valid(n):      # wandert sichtbar in Filchs Hand
				var tw := n.create_tween()
				var von := n.global_position
				tw.tween_method(func(k: float):
					n.global_position = von.lerp(g.filch.global_position + Vector3.UP * 0.95 + g.filch.forward() * 0.25, k)
					n.scale = Vector3.ONE * (1.0 - 0.6 * k), 0.0, 1.0, 0.28)
				tw.tween_callback(n.queue_free) })

func _throw_at_filch(p: Vector3) -> bool:
	var stink := randf() < 0.35
	var mi := HdProps.make("Stinkbombe" if stink else "Papierknaeuel", Vector3.ZERO, randf() * TAU, { "scale": 0.5 if stink else 1.15 })
	g.lnode(mi)
	var a := p + Vector3.UP * 1.3
	g.ui.tip("[b]E[/b] – fangen!" + (" (Stinkbombe!)" if stink else ""), 1.0)
	var t0 := 0.0
	var caught := false
	while t0 < 0.9:
		var b: Vector3 = g.filch.global_position + Vector3.UP * 1.1
		var k := t0 / 0.9
		mi.global_position = a.lerp(b, k) + Vector3.UP * sin(k * PI) * 0.6
		if Input.is_action_just_pressed("interact"):
			caught = true
			break
		await g.get_tree().process_frame
		t0 += g.get_process_delta_time()
	mi.queue_free()
	if caught:
		g.audio.play("pickup", -6.0, 1.5)
		g.add_sickel(1, "Gefangen! Goldener-Flummi-Reflexe")
		if stink:
			g.add_ansehen(1, "Stinkbombe abgefangen")
		return true
	if stink:
		g.ui.toast("Pfui! Stinkbombe. Das riecht bis zum Astronomieturm.", 2.0)
	return false

func _play_lines(gr: Dictionary) -> void:
	talk_until = t + gr.lines.size() * 2.9 + 2.5
	for i in gr.lines.size():
		var ln: Array = gr.lines[i]
		var m = gr.members[ln[0]] if ln[0] < gr.members.size() else null
		if m and is_instance_valid(m.npc):
			_say(m.npc, ln[1], 2.6)
			m.npc.talking_until = m.npc.t + 2.6
			gr.talker = ln[0]
			gr.next_swap = 3.0
		await g.wait(2.9)
