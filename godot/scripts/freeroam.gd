# Offene Welt neben der Hauptquest: Geld (Sickel), Nebenjobs, Tag/Nacht durch Schlafen im Büro.
# Die Hauptquest läuft immer weiter (Kapitel-Skript), aber zwischen ihren Schritten darf man frei
# herumlaufen und Nebenjobs machen – nicht müssen, aber man verdient damit Sickel.
#
# Neue Nebenbeschäftigung einbauen = einen Eintrag in jobs() ergänzen:
#   id, title, desc, area ("castle" | "annex" | "grounds"), pay (Text), status ("open" | "soon"),
#   spawn: Callable(fr) – legt die Interaktionen an (wird nach jedem Laden des Gebiets aufgerufen)
# Bei status "soon" gibt es nur ein Schild/Platzhalter-Interaktion.
class_name FreeRoam
extends Node

var g
var annex: Annex
var grounds: Grounds
var spawned: Array = []        # Interaktionen dieses Tages (werden beim Schlafen erneuert)
var kk: Kleinkram
var buero: Buero
var boss: PeevesBoss
var halle: Halle
var vs: Verschwoerung
var feld: Feld
var dorf: Dorf
var ex: Extras
var wald: Wald
var nodes: Array = []          # Deko dieses Tages (Ölkännchen-Glanz usw.)
var sleep_hook := Callable()   # Hauptquest: "schlafen" startet den nächsten Schritt (gibt true zurück, wenn übernommen)
var uw: Unterwelt              # Peeves-Draht + Schwarzmarkt
var rt: Rettung                # Wege, die Katze zu retten
var dorm: Dorm                 # Schlafsaal (nur Mrs. Norris)

func setup(game, an: Annex, gr: Grounds) -> void:
	g = game
	annex = an
	grounds = gr
	name = "FreeRoam"
	uw = Unterwelt.new()
	add_child(uw)
	uw.setup(g, an, gr)
	rt = Rettung.new()
	add_child(rt)
	rt.setup(g, self)
	kk = Kleinkram.new()
	add_child(kk)
	kk.setup(g, self)
	boss = PeevesBoss.new()
	add_child(boss)
	boss.setup(g, self)
	halle = Halle.new()
	add_child(halle)
	halle.setup(g, self)
	vs = Verschwoerung.new()
	add_child(vs)
	vs.setup(g, self)
	dorf = Dorf.new()
	add_child(dorf)
	dorf.setup(g, self)
	ex = Extras.new()
	add_child(ex)
	ex.setup(g, self)
	if gr:
		wald = Wald.new()
		g.lnode(wald)
		wald.setup(g, gr, self)
		feld = Feld.new()
		g.lnode(feld)
		feld.setup(g, gr, self)
	if an:
		buero = Buero.new()
		add_child(buero)
		buero.setup(g, self, an)
	if annex:
		dorm = Dorm.new()
		g.lnode(dorm)
		dorm.setup(g, annex)
	_office_props()
	refresh_day()
	place_trophy()

# ---------------- Jobs ----------------
func jobs() -> Array:
	return [
		{ "id": "ruestung", "title": "Rüstungen ölen", "area": "castle", "status": "open", "pay": "2 Sickel je Rüstung (täglich)",
			"desc": "Quietschende Rüstungen im Korridor ölen. Dann petzen sie nachts nicht mehr, wo du langgehst.", "spawn": _spawn_armor },
		{ "id": "muell", "title": "Müll aufsammeln", "area": "castle", "status": "open", "pay": "1 Sickel je Stück",
			"desc": "Tagsüber werfen freche Schüler Papier und Bonbonpapier weg. Aufheben, einstecken, kassieren.", "spawn": Callable() },
		{ "id": "pokale", "title": "Pokale polieren", "area": "annex", "status": "open", "pay": "5 Sickel (täglich)",
			"desc": "Im Pokalzimmer (Treppenhaus, 2. Absatz) wartet eine Vitrine voller angelaufener Pokale.", "spawn": _spawn_trophies },
		{ "id": "duell", "title": "Duellierclub für Squibs", "area": "annex", "status": "open", "pay": "4 Sickel je überholtem Platz, Goldener Flummi",
			"desc": "Besenkammer am Ostabsatz: Flummi gegen die Wand. Blocken, fangen, zurückwerfen – an der Rangliste der Squibs vorbei. Ab einer guten Combo wird's ein echtes Duell. In Filchs Kopf.", "spawn": _spawn_duel },
		{ "id": "fund", "title": "Fundsachen (nur Mrs. Norris)", "area": "castle", "status": "open", "pay": "Ansehen bei Schülern oder Lehrern",
			"desc": "Täglich verliert jemand etwas im Schloss. Nur Mrs. Norris riecht es. Ab in die Fundkiste im Büro – mal freut sich ein Schüler, mal ein Lehrer.", "spawn": _spawn_lost },
		{ "id": "tribuene", "title": "Quidditch-Tribünen fegen", "area": "grounds", "status": "open", "pay": "8 Sickel (an Spieltagen)",
			"desc": "Jeden dritten Tag ist Quidditch. Danach: Popcorn, Wimpel, verlorene Zähne unter den Tribünen. Feldtor im Osten der Ländereien.", "spawn": Callable() },
		{ "id": "wald", "title": "Zutaten im Verbotenen Wald", "area": "grounds", "status": "open", "pay": "Trankzutaten",
			"desc": "Kräuter, Spinnengift und Einhornhaar für die verbotenen Tränke. Die Spinne mit der Laterne weglocken, dann holt Mrs. Norris das Gift. Nur mit Mut.", "spawn": Callable() },
		{ "id": "hogsmeade", "title": "Geheimgang nach Hogsmeade", "area": "castle", "status": "open", "pay": "Einkaufen im Dorf",
			"desc": "Irgendwo im Korridor soll ein Gang ins Dorf führen – Mrs. Norris riecht so was. Im Dorf: Honigtopf, Zonkos (kauft Konfisziertes zurück!), Drei Besen, Eulenpost, Derwisch & Banges.", "spawn": Callable() },
	]

func job_done_today(id: String) -> int:
	return int(g.day_done.get(id, 0))

func _mark(id: String) -> void:
	g.day_done[id] = job_done_today(id) + 1

# Tagesbeginn: alle Job-Interaktionen neu anlegen
func refresh_day() -> void:
	for it in spawned:
		g.remove_interact(it)
	spawned.clear()
	for n in nodes:
		if is_instance_valid(n):
			n.queue_free()
	nodes.clear()
	for j in jobs():
		if j.spawn.is_valid():
			j.spawn.call()
	_spawn_forbidden()
	_spawn_troll()
	if uw:
		uw.spawn_dealer(self)
	if rt:
		rt.spawn()
	if dorm:
		dorm.spawn(self)
	if kk:
		kk.spawn()
	if boss:
		boss.spawn()
	if wald:
		wald.spawn()
	if vs:
		vs.spawn()
	if feld:
		feld.spawn()
	if dorf:
		dorf.spawn()
	if ex:
		ex.spawn()

func _add(o: Dictionary) -> Dictionary:
	o["extra"] = true
	var it: Dictionary = g.add_interact(o)
	spawned.append(it)
	return it

# Rüstungen im Korridor (Positionen aus castle.json)
func _spawn_armor() -> void:
	var i := 0
	for a in g.castle.data.armor:
		var key := "ruestung_%d" % i
		i += 1
		if g.day_done.has(key):
			continue
		var p := Vector3(a.p[0], 0.0, a.p[2])
		var face := Vector3(-signf(p.x), 0, 0) * 0.9
		_add({ "pos": p + face, "r": 1.3, "label": "Rüstung ölen", "hold": 1.6, "sound": "clank", "anim": "tinker",
			"on_done": func():
				g.day_done[key] = 1
				_mark("ruestung")
				if job_done_today("ruestung") == 1:
					g.ui.tip("[i]O'Connell's Odorless Oil – for squeaky armour, shiny lamps and slicked-back hair.[/i] Filch benutzt es für alles drei.", 3.5)
				g.audio.play("pickup", -8.0, 1.3)
				if kk:
					kk.add_oil(8.0, "Ein Schluck fürs Laternchen abgezweigt.")
				g.add_sickel(2, "Rüstung geölt – quietscht nicht mehr") })

# Pokalzimmer: einmal täglich die Vitrine polieren
func _spawn_trophies() -> void:
	if annex == null or g.day_done.has("pokale"):
		return
	_add({ "pos": Vector3(37.3, Annex.Y0 + 10.0, 16.5), "r": 1.4, "label": "Pokale polieren", "hold": 3.0, "anim": "tinker", "sound": "clank",
		"on_done": func():
			_mark("pokale")
			g.bubble(g.filch, "ICH! Als POKALPOLIERER!", 2.0, 2.25)
			g.add_sickel(5, "Pokale glänzen wieder (bis morgen)") })

var duel: Duel
var trophy: Node3D

func _spawn_duel() -> void:
	if annex == null:
		return
	if duel == null:
		duel = Duel.new()
		add_child(duel)
		duel.setup(g, annex)
	_add({ "pos": Vector3(37.3, Annex.Y0 + 5.0, 12.5), "r": 1.3, "label": "Aushang lesen (Duellierclub)",
		"on_done": func():
			g.ui.toast("„Duellierclub für Squibs – Training täglich, Besenkammer. Zauberstab nicht nötig.“\nHandschriftlich: A. Filch, Vorsitzender.", 3.5)
			_spawn_duel_sign_again() })
	_spawn_duel_start()

func _spawn_duel_sign_again() -> void:
	_add({ "pos": Vector3(37.3, Annex.Y0 + 5.0, 12.5), "r": 1.3, "label": "Aushang lesen (Duellierclub)",
		"on_done": func():
			g.ui.toast("„Duellierclub für Squibs – Training täglich, Besenkammer. Zauberstab nicht nötig.“\nHandschriftlich: A. Filch, Vorsitzender.", 3.5)
			_spawn_duel_sign_again() })

func _spawn_duel_start() -> void:
	_add({ "pos": duel.W(47.0, 0, 20.6), "r": 1.4, "label": "Flummi-Duell starten",
		"on_done": func():
			duel.start()
			await duel.finished
			_spawn_duel_start() })

# Goldener Flummi im Büro (Wandbrett an der Westwand)
func place_trophy() -> void:
	if annex == null or is_instance_valid(trophy) or not g.perks.has("flummi"):
		return
	trophy = Node3D.new()
	add_child(trophy)
	var gold := annex.st.col_mat(Color(0.95, 0.75, 0.25), 0.25, 0.9, Color(0.6, 0.45, 0.1), 0.6)
	annex.deco(Vector3(-3.82, 1.55, -63.6), Vector3(0.3, 0.05, 0.6), annex.M.wood_dark, trophy)
	annex.deco(Vector3(-3.78, 1.62, -63.6), Vector3(0.16, 0.1, 0.16), annex.M.wood_dark, trophy)
	var b := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.09; sm.height = 0.18
	b.mesh = sm
	b.material_override = gold
	trophy.add_child(b)
	b.position = Vector3(-3.78, Annex.Y0 + 1.76, -63.6)
	annex.sign_text("Goldener Flummi", Vector3(-3.8, 2.0, -63.6), PI / 2, 16)
	for c in trophy.get_children():
		if c is MeshInstance3D and c != b:
			c.position.y += Annex.Y0

# ---------------- Büro: Schwarzes Brett + Pritsche ----------------
func _office_props() -> void:
	if annex == null:
		return
	var Y := Annex.Y0
	# Schwarzes Brett neben der Tür
	annex.deco(Vector3(2.3, 1.6, -59.12), Vector3(1.3, 0.9, 0.05), annex.st.col_mat(Color(0.45, 0.32, 0.2), 0.9))
	for k in 5:
		annex.deco(Vector3(1.9 + (k % 3) * 0.32, 1.78 - (k / 3) * 0.36, -59.16), Vector3(0.24, 0.3, 0.01), annex.M.paper)
	annex.sign_text("Nebenjobs", Vector3(2.3, 2.2, -59.15), PI, 22)
	# Brett mit den Katzenberichten (Rückwand, links neben der Fackel)
	annex.deco(Vector3(-2.2, 1.6, -66.95), Vector3(1.1, 0.9, 0.05), annex.st.col_mat(Color(0.4, 0.28, 0.18), 0.9))
	for k in 4:
		annex.deco(Vector3(-2.45 + (k % 2) * 0.5, 1.78 - (k / 2) * 0.36, -66.91), Vector3(0.24, 0.3, 0.01), annex.M.paper)
	annex.sign_text("Katzenberichte", Vector3(-2.2, 2.2, -66.9), 0.0, 20)
	g.add_interact({ "pos": Vector3(-2.4, Y, -65.9), "r": 1.1, "label": "Katzenberichte ansehen", "extra": true, "who": "any", "on_done": _cat_board })
	g.add_interact({ "pos": Vector3(2.3, Y, -59.9), "r": 1.2, "label": "Schwarzes Brett lesen", "extra": true, "on_done": _board })
	# Aktenschrank „Konfisziert & höchst gefährlich“ (gibt's schon an der Westwand) + Fundkiste davor
	annex.solid(-3.95, -3.35, -60.9, -60.3, 0.0, 0.45, annex.st.col_mat(Color(0.55, 0.42, 0.25), 0.9))
	annex.deco(Vector3(-3.65, 0.46, -60.6), Vector3(0.62, 0.03, 0.62), annex.M.wood_dark)
	annex.sign_text("Fundkiste", Vector3(-3.3, 0.62, -60.6), PI / 2, 14)
	g.add_interact({ "pos": Vector3(-2.6, Y, -63.2), "r": 1.2, "label": "Aktenschrank & Fundkiste", "extra": true, "who": "any", "on_done": _drawer })
	# Pritsche
	annex.solid(2.55, 3.35, -64.4, -62.2, 0.0, 0.42, annex.M.wood_dark)
	annex.deco(Vector3(2.95, 0.46, -63.3), Vector3(0.78, 0.08, 2.1), annex.st.col_mat(Color(0.35, 0.3, 0.42), 0.95))
	annex.deco(Vector3(2.95, 0.53, -64.05), Vector3(0.6, 0.08, 0.4), annex.M.paper)
	g.add_interact({ "pos": Vector3(2.2, Y, -63.3), "r": 1.1, "label": func(): return "Schlafen (bis zum Abend)" if not g.dark_level else "Schlafen (bis zum Morgen)",
		"extra": true, "on_done": _sleep })

# ---------------- Fundsachen ----------------
const LOST := [
	["eine Kröte namens Trevor", "schueler", "Ein Erstklässler weint vor Glück. Und die Kröte auch, irgendwie."],
	["ein Erinnermich (leuchtet rot)", "schueler", "Der Besitzer hatte vergessen, dass er es verloren hat."],
	["einen Quidditch-Handschuh", "schueler", "Die Hüterin von Hufflepuff ist gerettet."],
	["einen Liebesbrief (fast ungeöffnet)", "schueler", "Der Schreiber ist dankbar. Und sehr rot."],
	["einen Zaubertränke-Aufsatz", "schueler", "Abgabe heute. Knapp."],
	["Professor Flitwicks Notenblatt", "lehrer", "Flitwick quiekt vor Freude."],
	["McGonagalls Lesebrille", "lehrer", "„Danke, Argus.“ Ein Lächeln. Fast."],
	["Professor Sprouts Gartenhandschuh", "lehrer", "Riecht nach Alraune. Sprout ist begeistert."],
	["eine Tüte Zitronenbrausebonbons", "lehrer", "Dumbledore zwinkert. Das zählt."],
	["Quirrells Turbanklammer", "lehrer", "Quirrell wird blass und bedankt sich hastig. Seltsam."],
]
const LOST_SPOTS := [Vector3(-8, 0, 3), Vector3(0, 0, -28), Vector3(-1.5, 0, -49), Vector3(6, 0, -11), Vector3(-6, 0, -3),
	Vector3(-2, 0, 16), Vector3(12, 0, 17), Vector3(11.5, 0, -14), Vector3(-5, 0, 11), Vector3(3, 0, -20)]

func _spawn_lost() -> void:
	var spots: Array = LOST_SPOTS.duplicate()
	var rng := RandomNumberGenerator.new()
	rng.seed = g.day * 7919
	for i in 2:
		var key := "fund_%d" % i
		if g.day_done.has(key):
			continue
		var p: Vector3 = spots.pop_at(rng.randi() % spots.size())
		# abwechselnd: ein Schüler-, ein Lehrerding
		var pool: Array = LOST.filter(func(l): return l[1] == ("schueler" if (i + g.day) % 2 == 0 else "lehrer"))
		var l: Array = pool[rng.randi() % pool.size()]
		var n := Node3D.new()
		g.lnode(n)
		n.global_position = Vector3(p.x, g.ground_at(p.x, p.z, 1.0) + 0.06, p.z)
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.14, 0.08, 0.1)
		mi.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.75, 0.6, 0.3)
		mat.emission_enabled = true
		mat.emission = Color(0.5, 0.4, 0.15)
		mat.emission_energy_multiplier = 0.3
		mi.material_override = mat
		n.add_child(mi)
		nodes.append(n)
		_add({ "pos": n.global_position, "r": 1.0, "who": "cat", "label": "Schnüffeln … Fundsache!", "on_done": func():
			g.day_done[key] = 1
			if is_instance_valid(n):
				n.queue_free()
			g.audio.play("pickup", -8.0, 1.6)
			if not g.ruf.fund.is_empty():
				g.ui.toast("Mrs. Norris hat schon was im Maul. Das andere bleibt liegen … nein, sie nimmt beides. Katze.", 2.0)
			g.ruf.fund = { "name": l[0], "kind": l[1], "thanks": l[2], "n": int(g.ruf.fund.get("n", 0)) + 1 }
			g.ui.toast("Gefunden: [b]%s[/b]\n[font_size=18]Ab damit in die Fundkiste im Büro.[/font_size]" % l[0], 2.4) })

func _deliver_lost() -> void:
	var f: Dictionary = g.ruf.fund
	g.ruf.fund = {}
	_mark("fund")
	g.audio.play("pickup", -6.0, 1.0)
	g.ruf.good_deed(f.name)
	var k := int(f.get("n", 1))
	if f.kind == "lehrer":
		g.add_ansehen(3.0 * k, f.thanks)
	else:
		g.ruf.add("schueler", 4.0 * k, f.thanks)

# ---------------- Verbotene Fundstücke (nur die Katze kommt ran – Risiko Katzenbericht) ----------------
func _spawn_forbidden() -> void:
	if annex == null:
		return
	var Y := Annex.Y0
	var spots := [
		["verbotenes_buch", Vector3(-6.4, Y + 10.0, -3.2), "Knurrendes Buch schnappen"],
		["drachenblut", Vector3(-17.0, Y, 13.4), "Phiole stibitzen"],
		["socke", Vector3(52.0, Y + 5.0, -8.5), "Socke klauen"],
		["akte", Vector3(49.0, Y + 5.0, -2.0), "Akte „Schulrat – privat“ schnappen"],
	]
	for s in spots:
		var id: String = s[0]
		var key := "verb_" + id
		if g.day_done.has(key):
			continue
		if id == "akte" and (g.ruf.wege.get("akte", false) or g.ruf.has_thing("akte")):
			continue        # die Akte gibt es nur einmal
		if (id == "verbotenes_buch" and g.day % 2 == 0) or (id == "socke" and g.day % 2 == 1):
			continue        # Buch und Socke im Wechsel, die Phiole jeden Tag
		var p: Vector3 = s[1]
		p.y = g.ground_at(p.x, p.z, p.y + 1.2) + 0.05
		var n := Node3D.new()
		g.lnode(n)
		n.global_position = p
		var mi := MeshInstance3D.new()
		var mat := StandardMaterial3D.new()
		if id == "drachenblut":
			var cm := CylinderMesh.new()
			cm.top_radius = 0.035; cm.bottom_radius = 0.045; cm.height = 0.16
			mi.mesh = cm
			mi.position.y = 0.08
			mat.albedo_color = Color(0.6, 0.05, 0.05)
			mat.emission_enabled = true
			mat.emission = Color(0.5, 0.0, 0.0)
		else:
			var bm := BoxMesh.new()
			bm.size = Vector3(0.3, 0.08, 0.22) if id == "verbotenes_buch" else Vector3(0.1, 0.04, 0.28)
			mi.mesh = bm
			mi.position.y = 0.04
			mat.albedo_color = Color(0.22, 0.12, 0.08) if id == "verbotenes_buch" else Color(0.5, 0.2, 0.6)
		mi.material_override = mat
		n.add_child(mi)
		nodes.append(n)
		_add({ "pos": p, "r": 0.9, "who": "cat", "label": s[2], "on_done": func():
			g.day_done[key] = 1
			if is_instance_valid(n):
				n.queue_free()
			g.add_item(id, 1)
			if id == "akte":
				g.ruf.wege["akte"] = true
			g.audio.play("pickup", -8.0, 0.9)
			g.ui.toast("Mrs. Norris hat: [b]%s[/b]\n[font_size=18]Illegal! Lehrer dürfen das bei Filch nicht finden – ab in die Schublade im Büro.[/font_size]" % Ruf.thing_name(id), 3.0) })

# ---------------- Troll-Fund (Mädchenklo): Überbleibsel vom Halloween-Troll, nur einmal ----------------
func _spawn_troll() -> void:
	if annex == null:
		return
	var Y := Annex.Y0
	for s in [["trollzahn", Vector3(28.7, Y, -20.6), "Was ist das da unter dem Waschbecken …?"], ["trollkeule", Vector3(24.6, Y, -21.6), "Holzsplitter aufheben"]]:
		var id: String = s[0]
		if g.ruf.wege.get("fund_" + id, false):
			continue
		var p: Vector3 = s[1]
		var n := Node3D.new()
		g.lnode(n)
		n.global_position = p
		var mi := MeshInstance3D.new()
		var mat := StandardMaterial3D.new()
		if id == "trollzahn":
			var cm := CylinderMesh.new()
			cm.top_radius = 0.01; cm.bottom_radius = 0.07; cm.height = 0.22
			mi.mesh = cm
			mi.rotation.z = 1.3
			mi.position.y = 0.07
			mat.albedo_color = Color(0.82, 0.78, 0.6)
		else:
			var bm := BoxMesh.new()
			bm.size = Vector3(0.5, 0.08, 0.12)
			mi.mesh = bm
			mi.position.y = 0.04
			mi.rotation.y = 0.7
			mat.albedo_color = Color(0.4, 0.3, 0.18)
		mi.material_override = mat
		n.add_child(mi)
		nodes.append(n)
		_add({ "pos": p, "r": 1.0, "who": "any", "label": s[2], "on_done": func():
			g.ruf.wege["fund_" + id] = true
			if is_instance_valid(n):
				n.queue_free()
			g.add_item(id, 1)
			g.audio.play("pickup", -6.0, 0.7)
			g.ui.toast("[b]%s[/b]\n[font_size=18]Beweisstück aus der Halloweennacht. Eigentlich Schuleigentum – wenn ein Lehrer das sieht, ist es weg. Der Mann am Bootshaus zahlt gut.[/font_size]" % Ruf.thing_name(id), 3.5) })

# ---------------- Schublade & Türschloss ----------------
func _drawer() -> void:
	g.add_interact({ "pos": Vector3(-2.6, Annex.Y0, -63.2), "r": 1.2, "label": "Aktenschrank & Fundkiste", "extra": true, "who": "any", "on_done": _drawer })
	var r: Ruf = g.ruf
	while true:
		var n := r.pocket_things().size()
		var opts: Array = []
		var acts: Array = []
		if not r.fund.is_empty():
			opts.append("Fundsache in die Fundkiste: %s" % r.fund.name); acts.append("fund")
		if n > 0:
			opts.append("Alles aus der Tasche einlagern (%d Sorten)" % n); acts.append("store")
		if buero and not buero.fancy():
			opts.append("Büro verschönern … (%d von %d Stück)" % [buero.owned(), Buero.STUFF.size()]); acts.append("buero")
		if kk and kk.erb_stage() == 0 and g.day >= 2:
			opts.append("Was ist das ganz hinten? Ein alter Brief …"); acts.append("erb")
		if int(g.items.get("waldkraut", 0)) >= 3:
			opts.append("Muntermacher brauen (3 Waldkräuter)"); acts.append("munter")
		if int(g.items.get("kuerbis", 0)) > 0:
			opts.append("Kürbis im Kessel auspressen (2 Flaschen Kürbissaft)"); acts.append("juice")
		if r.schloss == 0:
			opts.append("Vorhängeschloss an die Tür (12 Sickel) – hält meistens"); acts.append("lock1")
		if r.schloss <= 1:
			opts.append("Zauberschloss von Flitwick (30 Sickel) – hält immer"); acts.append("lock2")
		opts.append("Fertig"); acts.append("close")
		var info := "[b]In der Schublade:[/b]\n" + r.lager_text()
		info += "\n\n[b]Türschloss:[/b] " + ["keins", "Vorhängeschloss", "Zauberschloss"][r.schloss]
		if int(g.items.get("tarnumhang", 0)) > 0:
			info += "\n[b]Tarnumhang:[/b] noch %d Mal (Taste T)" % int(g.items.tarnumhang)
		var c: int = await g.choose("Aktenschrank „Konfisziert & höchst gefährlich“", opts, info)
		if c < 0 or acts[c] == "close":
			return
		match acts[c]:
			"fund":
				_deliver_lost()
			"juice":
				kk.press_juice()
			"munter":
				g.add_item("waldkraut", -3)
				g.add_item("muntermacher", 1)
				g.audio.play("whoosh", -8.0, 0.5)
				g.ui.toast("Ein [b]Muntermacher[/b]. Riecht nach Wald und Verzweiflung. Filch trinkt ihn, wenn die Puste leer ist: 2 Minuten ohne Ermüdung.", 3.2)
			"erb":
				await kk.read_letter()
			"buero":
				await buero.menu()
			"store":
				var k := r.store_all()
				g.audio.play("clank", -10.0, 1.2)
				g.ui.toast("%d Sachen weggeschlossen. Hier sucht kein Lehrer." % k, 1.8)
			"lock1", "lock2":
				var cost := 12 if acts[c] == "lock1" else 30
				if g.sickel < cost:
					g.ui.toast("Zu wenig Sickel.", 1.5)
				else:
					g.add_sickel(-cost, "Türschloss")
					r.schloss = 1 if acts[c] == "lock1" else 2
					g.audio.play("clank", -6.0, 0.8)

func _cat_board() -> void:
	g.add_interact({ "pos": Vector3(-2.4, Annex.Y0, -65.9), "r": 1.1, "label": "Katzenberichte ansehen", "extra": true, "who": "any", "on_done": _cat_board })
	g.journal.open("katze")

func _board() -> void:
	g.add_interact({ "pos": Vector3(2.3, Annex.Y0, -59.9), "r": 1.2, "label": "Schwarzes Brett lesen", "extra": true, "on_done": _board })
	g.journal.open("jobs")

func _sleep() -> void:
	g.add_interact({ "pos": Vector3(2.2, Annex.Y0, -63.3), "r": 1.1, "label": func(): return "Schlafen (bis zum Abend)" if not g.dark_level else "Schlafen (bis zum Morgen)",
		"extra": true, "on_done": _sleep })
	if sleep_hook.is_valid() and await sleep_hook.call():
		return
	await sleep_through()

# Einfach weiterschlafen: Tag <-> Nacht, Jobs erneuern
func sleep_through() -> void:
	g.control_lock = true
	await g.ui.fade(1.0, 0.8)
	g.audio.play("whoosh", -14.0, 0.4)
	await g.ui.show_card("", "Zzz …", "", 1.2)
	if g.dark_level and kk and await kk.maybe_dream():
		await g.ui.show_card("", "Zzz …", "", 1.0)
	set_daytime(g.dark_level)
	g.place_actor(g.filch, Vector3(2.0, Annex.Y0, -62.6), PI / 2)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	await g.ui.fade(0.0, 0.8)
	g.control_lock = false
	g.ruf.heal()
	g.ui.toast("Ein neuer Tag. Neue Flecken, neue Jobs." if not g.dark_level else "Es ist Nacht. Zeit für die Runde.", 2.2)
	if buero:
		buero.on_wake()
	if not g.dark_level:
		await g.ruf.on_new_day()
		if boss:
			await boss.on_new_day()
	elif halle and halle.due():
		await halle.evening()
	g.autosave()

# true = Tag, false = Nacht. Ein neuer Tag erneuert die Nebenjobs.
func set_daytime(day: bool) -> void:
	if day:
		g.day += 1
		g.day_done = {}
		g.chapter_ref._day()
	else:
		g.chapter_ref._night()
	refresh_day()
