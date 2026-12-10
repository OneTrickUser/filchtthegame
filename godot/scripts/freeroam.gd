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
var nodes: Array = []          # Deko dieses Tages (Ölkännchen-Glanz usw.)
var sleep_hook := Callable()   # Hauptquest: "schlafen" startet den nächsten Schritt (gibt true zurück, wenn übernommen)

func setup(game, an: Annex, gr: Grounds) -> void:
	g = game
	annex = an
	grounds = gr
	name = "FreeRoam"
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
		{ "id": "tribuene", "title": "Quidditch-Tribünen fegen", "area": "grounds", "status": "soon", "pay": "8 Sickel",
			"desc": "Nach jedem Spiel: Popcorn, Wimpel, verlorene Zähne. Das Feld liegt hinter dem Hügel.", "spawn": Callable() },
		{ "id": "wald", "title": "Zutaten im Verbotenen Wald", "area": "grounds", "status": "soon", "pay": "Trankzutaten",
			"desc": "Kräuter, Pilze und Schlimmeres für die verbotenen Tränke. Nur mit Laterne. Und Mut.", "spawn": Callable() },
		{ "id": "hogsmeade", "title": "Geheimgang nach Hogsmeade", "area": "annex", "status": "soon", "pay": "Einkaufen im Dorf",
			"desc": "Irgendwo im Schloss soll ein Gang ins Dorf führen. Schüler dürfen da nicht hin. Der Hausmeister … mal sehen.", "spawn": Callable() },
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
				g.audio.play("pickup", -8.0, 1.3)
				g.add_sickel(2, "Rüstung geölt – quietscht nicht mehr") })

# Pokalzimmer: einmal täglich die Vitrine polieren
func _spawn_trophies() -> void:
	if annex == null or g.day_done.has("pokale"):
		return
	_add({ "pos": Vector3(37.3, Annex.Y0 + 10.0, 16.5), "r": 1.4, "label": "Pokale polieren", "hold": 3.0, "anim": "tinker", "sound": "clank",
		"on_done": func():
			_mark("pokale")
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
	# Brett mit den Katzenberichten (Westwand)
	annex.deco(Vector3(-3.93, 1.6, -61.9), Vector3(0.05, 0.9, 1.1), annex.st.col_mat(Color(0.4, 0.28, 0.18), 0.9))
	for k in 4:
		annex.deco(Vector3(-3.89, 1.78 - (k / 2) * 0.36, -62.15 + (k % 2) * 0.5), Vector3(0.01, 0.3, 0.24), annex.M.paper)
	annex.sign_text("Katzenberichte", Vector3(-3.88, 2.2, -61.9), PI / 2, 20)
	g.add_interact({ "pos": Vector3(-3.1, Y, -61.9), "r": 1.2, "label": "Katzenberichte ansehen", "extra": true, "on_done": _cat_board })
	g.add_interact({ "pos": Vector3(2.3, Y, -59.9), "r": 1.2, "label": "Schwarzes Brett lesen", "extra": true, "on_done": _board })
	# Pritsche
	annex.solid(2.55, 3.35, -64.4, -62.2, 0.0, 0.42, annex.M.wood_dark)
	annex.deco(Vector3(2.95, 0.46, -63.3), Vector3(0.78, 0.08, 2.1), annex.st.col_mat(Color(0.35, 0.3, 0.42), 0.95))
	annex.deco(Vector3(2.95, 0.53, -64.05), Vector3(0.6, 0.08, 0.4), annex.M.paper)
	g.add_interact({ "pos": Vector3(2.2, Y, -63.3), "r": 1.1, "label": func(): return "Schlafen (bis zum Abend)" if not g.dark_level else "Schlafen (bis zum Morgen)",
		"extra": true, "on_done": _sleep })

func _cat_board() -> void:
	g.add_interact({ "pos": Vector3(-3.1, Annex.Y0, -61.9), "r": 1.2, "label": "Katzenberichte ansehen", "extra": true, "on_done": _cat_board })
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
	set_daytime(g.dark_level)
	g.place_actor(g.filch, Vector3(2.0, Annex.Y0, -62.6), PI / 2)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	await g.ui.fade(0.0, 0.8)
	g.control_lock = false
	g.ruf.heal()
	g.ui.toast("Ein neuer Tag. Neue Flecken, neue Jobs." if not g.dark_level else "Es ist Nacht. Zeit für die Runde.", 2.2)
	if not g.dark_level:
		await g.ruf.on_new_day()

# true = Tag, false = Nacht. Ein neuer Tag erneuert die Nebenjobs.
func set_daytime(day: bool) -> void:
	if day:
		g.day += 1
		g.day_done = {}
		g.chapter_ref._day()
	else:
		g.chapter_ref._night()
	refresh_day()
