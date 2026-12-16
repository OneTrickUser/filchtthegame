# Kleine Systeme der offenen Welt:
#  - Kürbissaft: Kürbis am Beet ernten, im Kessel pressen; ist die Puste leer, trinkt Filch automatisch (60 s halber Verbrauch).
#  - Lampenöl: Dumbledore spart (Feuerkelch …), die Laterne verbraucht Öl. Nachfüllen: Händler am Bootshaus, Restöl vom Rüstungen-Ölen.
#  - Stolperdrähte: täglich ein paar im Erdgeschoss. Reinlaufen = Filch liegt flach; Schleichen oder Mrs. Norris (Draht leuchtet) entdecken sie.
#  - Sammelkarten „Berühmte Squibs“: acht Karten, überall versteckt.
class_name Kleinkram
extends Node

const CARDS := [
	["Arabella Figg", "Katzenflüsterin aus Little Whinging. Kniesel-Züchterin. Riecht nach Kohl. Ehrensquib.", Vector3(-1.5, 0, -45.0), "castle", "im Erdgeschoss-Korridor kurz vor der Großen Halle"],
	["Argus Filch", "Hausmeister von Hogwarts. Diese Karte ist besonders selten – weil sie keiner sammelt.", Vector3(-3.0, 0, -60.5), "annex", "im eigenen Büro – peinlich"],
	["Cornelius Mopp", "Erfand den selbstauswringenden Wischmopp. Ohne Magie. Mit Kurbel. Und viel Schweiß.", Vector3(48.6, 5, 22.0), "annex", "in der Besenkammer im Ostflügel"],
	["Gwendolin Grummel", "Erste Squib im Quidditch-Schiedsgericht. Pfeift lauter als jede Pfeife.", Vector3(12.0, 0, 17.0), "castle", "im Hof, wo die Leute spazieren"],
	["Bartholomäus Besenstiel", "Baute Besen, die nicht fliegen. Verkaufte drei Stück. An Muggel. Zum Fegen.", Vector3(-20.0, 0, 18.0), "annex", "unten im Kerker"],
	["Hilde Haarnetz", "Kantinenchefin im Zaubereiministerium. Ihre Suppe hat drei Minister überlebt. Knapp.", Vector3(20.5, 15, 32.5), "annex", "im Schlafsaal der Erstklässler (nur für Katzen)"],
	["Ernst Eimer", "Weltrekord im Treppenputzen: Hogwarts 1904, 142 Treppen, drei davon sind dabei weggelaufen.", Vector3(36.6, 10, 16.6), "annex", "im Treppenhaus, oben beim Pokalzimmer"],
	["Mrs. Norris", "Keine Squib. Eine Katze. Wie ist die Karte hier reingekommen?", Vector3(-31.0, 0, 30.0), "grounds", "draußen, hinter Hagrids Hütte"],
]
const TRAP_SPOTS := [Vector3(-8, 0, 3), Vector3(0, 0, -28), Vector3(6, 0, -11), Vector3(-6, 0, -3), Vector3(-2, 0, 16), Vector3(12, 0, 17),
	Vector3(11.5, 0, -14), Vector3(-5, 0, 11), Vector3(3, 0, -20), Vector3(-1.5, 0, -40)]
const BENNY_POS := Vector3(9.0, 0, 15.5)
const FLAVORS := [
	["Ohrenschmalz", -0.1, "Schmeckt wie … Montagmorgen."], ["Popel", -0.1, "Kenn ich. Leider."], ["frisch gemähter Rasen", 0.15, "Erfrischend!"],
	["Sardine", 0.0, "Mrs. Norris guckt neidisch."], ["Seife", -0.15, "Jetzt bin ich innen sauber."], ["Socke (getragen)", -0.2, "… von wem?!"],
	["Zitronenbrausebonbon", 0.2, "Ahh. Dumbledores Lieblingsgeschmack. Ich hasse Dumbledore."], ["Kürbissaft", 0.35, "Mit Schuss!"],
	["Chili", 0.5, "HUAAAAH! – Ich bin WACH!"], ["Erbrochenes", -0.3, "*würg*"], ["Toffee", 0.1, "Normal. Verdächtig normal."],
]
const OIL_PER_SEC := 100.0 / 720.0      # volle Laterne hält 12 Minuten

var g
var fr: FreeRoam
var traps: Array = []        # { a, b, node, mat, it, key }
var juice_t := 0.0
var munter_t := 0.0

func drain_mul() -> float:
	return 0.0 if munter_t > 0.0 else (0.5 if juice_t > 0.0 else 1.0)
var _oil_warned := false
var benny: Npc
var _benny_day := -1
var _oil_toast_t := 0.0

func setup(game, f: FreeRoam) -> void:
	g = game
	fr = f
	name = "Kleinkram"

func spawn() -> void:
	traps.clear()
	_spawn_erb()
	_benny_day = -1     # Benny kommt (wieder), sobald tagsüber Schüler da sind – siehe _process
	_spawn_cards()
	_spawn_patch()
	_spawn_traps()     # tags von Schülern gespannt, nachts erst recht
	setup_brew()

# ---------------- Kürbissaft ----------------
func _spawn_patch() -> void:
	if fr.grounds == null or g.day_done.has("kuerbis"):
		return
	fr._add({ "pos": Grounds.PATCH + Vector3(0, 0, -4.2), "r": 2.0, "label": "Kürbis ernten (Hagrid merkt das nicht)", "hold": 1.5, "anim": "tinker",
		"on_done": func():
			g.day_done["kuerbis"] = 1
			g.add_item("kuerbis", 1)
			g.audio.play("pickup", -6.0, 0.6)
			g.ui.toast("Ein Kürbis. Im Kessel im Büro wird Saft draus.", 2.2) })

func press_juice() -> void:
	g.add_item("kuerbis", -1)
	g.add_item("kuerbissaft", 2)
	g.audio.play("whoosh", -8.0, 0.7)
	g.ui.toast("Zwei Flaschen [b]Kürbissaft[/b]. Mit Schuss. Filch trinkt automatisch, wenn die Puste leer ist.", 3.0)

func _process(dt: float) -> void:
	if g == null or g.state != "play" or g.freeroam == null:
		return
	_spit_cd -= dt
	if _benny_day != g.day and g.crowd != null and not g.dark_level and not is_instance_valid(benny):
		_benny_day = g.day
		_spawn_benny()
	# Kürbissaft
	if juice_t > 0.0:
		juice_t -= dt
	if munter_t > 0.0:
		munter_t -= dt
	if g.active == g.filch and g.stamina <= 0.03 and int(g.items.get("muntermacher", 0)) > 0:
		g.add_item("muntermacher", -1)
		g.stamina = 1.0
		g.exhausted = false
		munter_t = 120.0
		g.audio.play("pickup", -8.0, 0.4)
		g.bubble(g.filch, "*gluck* … BLÄÄRGH. – Oh. OH! Ich fühl mich wie vierzig!", 2.4, 2.25)
	elif g.active == g.filch and g.stamina <= 0.03 and int(g.items.get("kuerbissaft", 0)) > 0:
		g.add_item("kuerbissaft", -1)
		g.stamina = 1.0
		g.exhausted = false
		juice_t = 60.0
		g.audio.play("pickup", -8.0, 0.5)
		g.bubble(g.filch, ["*gluck gluck* … Ahh. Kürbissaft. Mit nur einem ganz kleinen Schuss.", "*hicks* Das ist … Saft. Nur Saft.", "Medizin. Für die Knie."].pick_random(), 2.4, 2.25)
	# Lampenöl
	var r: Ruf = g.ruf
	_oil_toast_t -= dt
	# nur im freien Spiel (keine laufende Story-Aufgabe), damit die Laterne bei Aufgaben nie ausgeht
	if g.filch.lantern_mode == 0 and not g.ui.obj_panel.visible:
		r.oil = maxf(0.0, r.oil - dt * OIL_PER_SEC * (0.3 if g.perks.has("erbstueck") else 1.0))
		if r.oil < 15.0 and not _oil_warned:
			_oil_warned = true
			g.ui.toast("Die Laterne flackert. Kaum noch Öl. Danke, Dumbledore.", 2.4)
		if r.oil <= 0.0:
			g.filch.set_lantern_mode(1)
			if _oil_toast_t <= 0.0:
				_oil_toast_t = 4.0
				g.ui.toast("Kein Öl mehr! Nachschub: der Mann am Bootshaus – oder beim Rüstungen-Ölen was abzweigen.", 3.0)
	elif r.oil >= 15.0:
		_oil_warned = false
	# Stolperdrähte
	for tr in traps.duplicate():
		_check_trap(tr)

func add_oil(v: float, why: String) -> void:
	g.ruf.oil = minf(100.0, g.ruf.oil + v)
	if why != "":
		g.ui.toast("Lampenöl: %d %%\n[font_size=18]%s[/font_size]" % [int(g.ruf.oil), why], 1.8)

# ---------------- Stolperdrähte ----------------
func _spawn_traps() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = g.day * 104729 + 7
	var spots: Array = TRAP_SPOTS.duplicate()
	for i in 3:
		var key := "draht_%d" % i
		if g.day_done.has(key):
			continue
		var c: Vector3 = spots.pop_at(rng.randi() % spots.size())
		c.y = g.ground_at(c.x, c.z, 1.0)
		var ang := rng.randf() * PI
		var half := Vector3(cos(ang), 0, sin(ang)) * 0.9
		var node := Node3D.new()
		g.lnode(node)
		node.global_position = c
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.25, 0.22, 0.2)
		mat.emission_enabled = true
		mat.emission = Color(0.9, 0.7, 0.2)
		mat.emission_energy_multiplier = 0.0
		var wire := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.008; cm.bottom_radius = 0.008; cm.height = 1.8; cm.radial_segments = 4
		wire.mesh = cm
		wire.material_override = mat
		wire.rotation = Vector3(0, -ang, PI / 2)
		wire.position.y = 0.12
		node.add_child(wire)
		for s in [-1, 1]:
			var peg := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.04, 0.16, 0.04)
			peg.mesh = bm
			peg.material_override = mat
			peg.position = half * s + Vector3(0, 0.08, 0)
			node.add_child(peg)
		fr.nodes.append(node)
		var tr := { "a": c - half, "b": c + half, "node": node, "mat": mat, "it": null, "key": key, "seen": false }
		traps.append(tr)
		tr.it = fr._add({ "pos": c, "r": 1.3, "label": "Stolperdraht entschärfen", "hold": 1.2, "anim": "tinker", "cond": func(): return tr.seen,
			"on_done": func(): _disarm(tr) })

func _seg_dist(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab := Vector2(b.x - a.x, b.z - a.z)
	var ap := Vector2(p.x - a.x, p.z - a.z)
	var t := clampf(ap.dot(ab) / ab.length_squared(), 0.0, 1.0)
	return (ap - ab * t).length()

func _check_trap(tr: Dictionary) -> void:
	if not is_instance_valid(tr.node):
		traps.erase(tr)
		return
	var c: Vector3 = (tr.a + tr.b) * 0.5
	# Mrs. Norris spürt Drähte (leuchten auf), schleichender Filch sieht sie
	var cat_near: bool = g.cat.global_position.distance_to(c) < 3.5
	var filch_d := _seg_dist(g.filch.global_position, tr.a, tr.b)
	if cat_near or (g.filch.sneaking and filch_d < 2.5):
		if not tr.seen:
			tr.seen = true
			g.ui.tip("Ein [b]Stolperdraht[/b]! Mit [b]E[/b] entschärfen.", 2.5)
	(tr.mat as StandardMaterial3D).emission_energy_multiplier = 1.6 if (tr.seen and (cat_near or filch_d < 3.0)) else 0.0
	if absf(g.filch.global_position.y - c.y) > 1.0:
		return
	if filch_d < 0.3 and not g.filch.sneaking and not g.control_lock and g.active == g.filch:
		_trip(tr)

func _trip(tr: Dictionary) -> void:
	traps.erase(tr)
	g.day_done[tr.key] = 1
	if tr.it != null:
		g.remove_interact(tr.it)
	if is_instance_valid(tr.node):
		tr.node.queue_free()
	g.control_lock = true
	g.filch.frozen = true
	g.audio.play("splat", -2.0, 0.7)
	var tw: Tween = g.filch.create_tween()
	tw.tween_property(g.filch.model, "rotation:x", -PI / 2.0, 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	g.bubble(g.filch, ["UAAAH! – *KLATSCH*", "Wer war das?! WER WAR DAS?!", "Ein Draht! In MEINEM Korridor!"].pick_random(), 2.2, 1.2)
	g.stamina = minf(g.stamina, 0.1)   # nicht 0, sonst säuft er gleich den Kürbissaft
	if g.crowd:
		for n in g.crowd.npcs:
			if not n.adult and is_instance_valid(n.npc) and n.npc.global_position.distance_to(g.filch.global_position) < 10.0:
				g.bubble(n.npc, ["HAHAHA!", "Der liegt ja!", "Hat jemand ein Foto gemacht?!"].pick_random(), 2.0, 2.25)
				break
	await g.wait(1.6)
	var tw2: Tween = g.filch.create_tween()
	tw2.tween_property(g.filch.model, "rotation:x", 0.0, 0.5)
	await tw2.finished
	g.filch.frozen = false
	g.control_lock = false
	g.add_ansehen(-1.0, "Der Hausmeister liegt auf der Nase.")
	g.ruf.nudge("schueler", 1.0)

func _disarm(tr: Dictionary) -> void:
	traps.erase(tr)
	g.day_done[tr.key] = 1
	if is_instance_valid(tr.node):
		tr.node.queue_free()
	g.add_item("stolperdraht", 1)
	g.audio.play("pickup", -8.0, 1.2)
	g.add_sickel(1, "Stolperdraht entschärft – und konfisziert")

# ---------------- Sammelkarten ----------------
func _spawn_cards() -> void:
	for i in CARDS.size():
		var key := "karte_%d" % i
		if g.perks.has(key):
			continue
		var c: Array = CARDS[i]
		var p: Vector3 = c[2]
		match c[3]:
			"annex":
				if fr.annex == null:
					continue
				p.y += Annex.Y0
			"grounds":
				if fr.grounds == null:
					continue
				p.y += Grounds.Y
		p.y = g.ground_at(p.x, p.z, p.y + 1.0) + 0.04 if c[3] == "castle" else p.y + 0.04
		var node := Node3D.new()
		g.lnode(node)
		node.global_position = p
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.16, 0.01, 0.24)
		mi.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.85, 0.7, 0.35)
		mat.emission_enabled = true
		mat.emission = Color(0.9, 0.7, 0.25)
		mat.emission_energy_multiplier = 0.5
		mi.material_override = mat
		mi.rotation.y = i * 0.7
		node.add_child(mi)
		fr.nodes.append(node)
		fr._add({ "pos": p, "r": 1.0, "who": "any", "label": "Sammelkarte aufheben", "on_done": func():
			g.perks[key] = true
			if is_instance_valid(node):
				node.queue_free()
			g.audio.play("pickup", -6.0, 1.5)
			var n := cards_found()
			g.ui.show_card("Berühmte Squibs · Karte %d von %d" % [n, CARDS.size()], c[0], c[1], 3.5)
			if n == CARDS.size():
				await g.wait(3.8)
				g.ui.toast("[b]Alle Squib-Karten![/b] Die Erstklässler wollen tauschen. Filch tauscht nicht.", 3.0)
				g.add_sickel(20, "Komplettes Sammelalbum")
				g.ruf.add("schueler", 5.0, "„Der Hausmeister hat ALLE Karten?!“") })

func cards_found() -> int:
	var n := 0
	for i in CARDS.size():
		if g.perks.has("karte_%d" % i):
			n += 1
	return n


# ---------------- Bohnen (Allerlei-Bohnen) ----------------
func bean_drop(why: String, chance: float) -> void:
	if g.freeroam == null or randf() > chance:
		return
	g.add_item("bohne", 1)
	g.ui.toast("+1 [b]Allerlei-Bohne[/b] – %s\n[font_size=18]Bohnen-Benny im Hof tauscht sie.[/font_size]" % why, 1.8)

func _spawn_benny() -> void:
	var file := "kid2"
	if g.crowd.has_method("next_student"):
		file = g.crowd.next_student()
	benny = g.make_npc(file, BENNY_POS, PI * 0.25, "student")
	benny.look_target = g.filch
	benny.set_meta("map_name", "Bohnen-Benny")
	fr.nodes.append(benny)
	var bag := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.3, 0.18, 0.2)
	bag.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.8, 0.25, 0.3)
	bag.material_override = mat
	bag.position = Vector3(0.45, 0.09, 0.3)
	benny.add_child(bag)
	var talk := func(): _benny(benny)
	fr._add({ "pos": BENNY_POS + Vector3(0, 0, 1.0), "r": 1.6, "label": "Mit Bohnen-Benny handeln", "on_done": talk })

func _benny(benny: Npc) -> void:
	fr._add({ "pos": BENNY_POS + Vector3(0, 0, 1.0), "r": 1.6, "label": "Mit Bohnen-Benny handeln", "on_done": func(): _benny(benny) })
	var r: Ruf = g.ruf
	if not r.wege.get("benny_met", false):
		r.wege["benny_met"] = true
		await g.say([
			["erzaehler", "Ein Hufflepuff mit einer prallen roten Tüte. „Bohnen-Benny. Bohnen sind hier die Währung, Mister Filch. Sickel sind was für Erwachsene.“"],
			["filch", "Bohnen sind keine Währung. Bohnen sind Müll mit Geschmack."],
			["erzaehler", "„Müll, den Sie aufheben. Also bringen Sie mir welche. Ich hab Sachen, die Sie wollen.“"],
		])
	g.bubble(benny, ["Bohnen? Bohnen!", "Nur Bares. Also Bohnen.", "Ich tausche alles. Außer Popel. Die hab ich selber."].pick_random(), 2.2, 2.25)
	while true:
		var b := int(g.items.get("bohne", 0))
		var opts: Array = []
		var acts: Array = []
		if b >= 3:
			opts.append("3 Bohnen → Kürbissaft (aus der Großen Halle abgezweigt)"); acts.append("frosch")
		if b >= 5 and cards_found() < CARDS.size():
			opts.append("5 Bohnen → Tipp, wo eine Squib-Karte liegt"); acts.append("tipp")
		if b >= 6 and r.next_check > 0:
			opts.append("6 Bohnen → Gerücht: Wann kommt der Inspektor?"); acts.append("geruecht")
		if b >= 8:
			opts.append("8 Bohnen → Benny erzählt überall Gutes über dich (Schüler +5)"); acts.append("ruf")
		if b >= 1:
			opts.append("Selbst eine Bohne essen (Geschmack: Überraschung)"); acts.append("essen")
		if opts.is_empty():
			opts.append("Ich hab keine Bohnen. Tschüss."); acts.append("close")
		var c: int = await g.choose("Bohnen-Benny", opts, "[b]Deine Allerlei-Bohnen:[/b] %d\n[i]Bohnen gibt's beim Müllsammeln, beim Konfiszieren und in Schultaschen.[/i]" % b)
		if c < 0 or acts[c] == "close":
			return
		match acts[c]:
			"frosch":
				g.add_item("bohne", -3); g.add_item("kuerbissaft", 1)
				g.ui.toast("Eine Flasche Kürbissaft. „Nicht verraten, woher.“", 1.6)
			"tipp":
				g.add_item("bohne", -5)
				for i in CARDS.size():
					if not g.perks.has("karte_%d" % i):
						g.ui.toast("„Eine Karte liegt %s.“" % CARDS[i][4], 3.0)
						break
			"geruecht":
				g.add_item("bohne", -6)
				g.ui.toast("„Mein Cousin putzt beim Schulrat. Der Inspektor kommt an Tag %d.“" % r.next_check, 3.0)
			"ruf":
				g.add_item("bohne", -8)
				r.add("schueler", 5.0, "Bohnen-Benny: „Filch ist eigentlich voll okay.“")
			"essen":
				g.add_item("bohne", -1)
				var f: Array = FLAVORS.pick_random()
				g.stamina = clampf(g.stamina + float(f[1]), 0.0, 1.0)
				g.bubble(g.filch, "%s! %s" % [f[0], f[2]], 2.6, 2.25)
				await g.wait(1.0)

# ---------------- Spuckrohr (Zauberstab-Ersatz) ----------------
var _spit_cd := 0.0

func _unhandled_input(e: InputEvent) -> void:
	if not e.is_action_pressed("spit") or g == null or g.state != "play" or g.ui.dialog_active or g.control_lock or g.active != g.filch:
		return
	get_viewport().set_input_as_handled()
	if not g.perks.has("spuckrohr"):
		g.bubble(g.filch, ["*fuchtel* … Expelliarmus! – Nichts. Wie immer.", "Wingardium … ach, vergiss es.", "*zeigt mit dem Finger* PENG. – …"].pick_random(), 2.0, 2.25)
		return
	if _spit_cd > 0.0:
		return
	if int(g.items.get("bohne", 0)) <= 0:
		g.ui.toast("Keine Bohnen als Munition.", 1.4)
		return
	_spit_cd = 1.2
	g.add_item("bohne", -1)
	spit()

func spit() -> void:
	var from: Vector3 = g.filch.global_position + Vector3(0, 1.55, 0)
	var fwd: Vector3 = g.filch.forward()
	# Ziel: nächste Figur im Kegel vor Filch
	var best = null
	var bd := 12.0
	if g.crowd:
		for n in g.crowd.npcs:
			if not is_instance_valid(n.npc):
				continue
			var d: Vector3 = n.npc.global_position - g.filch.global_position
			d.y = 0.0
			var l := d.length()
			if l < bd and l > 0.3 and fwd.dot(d / l) > 0.82:
				best = n; bd = l
	# Peeves im Endkampf: Bohne betäubt ihn
	var boss: PeevesBoss = fr.boss
	if boss and boss.active and boss.pv():
		var pd: Vector3 = boss.pv().global_position - from
		var pl := pd.length()
		if pl < 16.0 and pl < bd + 2.0 and fwd.dot(Vector3(pd.x, 0, pd.z).normalized()) > 0.8:
			var pea_p := MeshInstance3D.new()
			var smp := SphereMesh.new()
			smp.radius = 0.035; smp.height = 0.07
			pea_p.mesh = smp
			g.lnode(pea_p)
			pea_p.global_position = from
			g.audio.play("whoosh", -6.0, 2.2)
			var twp := pea_p.create_tween()
			twp.tween_property(pea_p, "global_position", boss.pv().global_position + Vector3(0, 0.8, 0), maxf(0.12, pl / 22.0))
			await twp.finished
			pea_p.queue_free()
			boss.stun_hit()
			return
	var to: Vector3 = from + fwd * 10.0 + Vector3(0, -1.0, 0)
	if best != null:
		to = best.npc.global_position + Vector3(0, 1.4, 0)
	var pea := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.035; sm.height = 0.07
	pea.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.from_hsv(randf(), 0.6, 0.9)
	pea.material_override = mat
	g.lnode(pea)
	pea.global_position = from
	g.audio.play("whoosh", -6.0, 2.2)
	var tw := pea.create_tween()
	tw.tween_property(pea, "global_position", to, maxf(0.12, from.distance_to(to) / 22.0))
	await tw.finished
	pea.queue_free()
	g.bubble(g.filch, ["PFFT!", "Treffer!", "Ha! Zauberei!"].pick_random() if best != null else "Pfft. Daneben.", 1.2, 2.25)
	if best == null:
		return
	g.audio.play("pickup", -6.0, 1.8)
	var r: Ruf = g.ruf
	if best.adult:
		g.bubble(best.npc, ["Wer war das?!", "Argus?! Waren SIE das?", "Was war DAS denn?"].pick_random(), 2.0, 2.4)
		if not r.cloaked():
			g.add_ansehen(-2.0, "Lehrer mit Bohnen beschossen")
	else:
		g.bubble(best.npc, ["AUA!", "Hey! Mein Ohr!", "Iiih, Ohrenschmalz-Geschmack!", "Der Hausmeister ZAUBERT!", "Mamaaa!"].pick_random(), 2.0, 2.25)
		if randf() < 0.35 and g.crowd:
			g.crowd._drop_litter(best.npc.global_position, true)   # vor Schreck fällt was runter – Arbeit für Filch
		r.nudge("schueler", -1.0)
		r.nudge("peeves", 1.5)   # Peeves findet das großartig

# ---------------- Albtraum (spielbare Traumsequenz beim Schlafen) ----------------
const DREAM_LINES := [
	"Argus? Hier spricht Dumbledore. Kerzen sind ab sofort abgeschafft. Und Müll ist jetzt … unendlich.",
	"Argus, der Schulrat hat entschieden: Mrs. Norris wird durch einen Hund ersetzt. Einen sehr lauten.",
	"Argus, ab heute gibt es keinen Hausmeister mehr. Es gibt jetzt einen Hauselfen. Er ist billiger.",
	"Argus, Peeves ist jetzt Vertrauensschüler.",
]

func maybe_dream() -> bool:
	if g.day < 3 or randf() > 0.2 or g.day - int(g.ruf.wege.get("dream_day", -99)) < 5 or g.castle == null:
		return false
	g.ruf.wege["dream_day"] = g.day
	await dream()
	return true

var dream_len := 40.0

func dream() -> void:
	var tint := ColorRect.new()
	tint.color = Color(0.35, 0.0, 0.45, 0.22)
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	g.ui.full.add_child(tint)
	g.ui.full.move_child(tint, 0)
	var center := Vector3(0.0, 0.0, 6.0)
	center.y = g.ground_at(center.x, center.z, 1.0)
	g.place_actor(g.filch, center, PI)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	var bits: Array = []      # { node, it }
	var picked := [0]
	var spawn_bit := func(spawn_self: Callable) -> void:
		if bits.size() >= 40:
			return
		var p: Vector3 = center + Vector3(randf_range(-7, 7), 0, randf_range(-7, 7))
		p.y = g.ground_at(p.x, p.z, 1.0) + 0.03
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.18, 0.04, 0.14)
		mi.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color.from_hsv(randf(), 0.5, 0.95)
		mat.emission_enabled = true
		mat.emission = mat.albedo_color
		mat.emission_energy_multiplier = 0.4
		mi.material_override = mat
		g.lnode(mi)
		mi.global_position = p
		var e := { "node": mi, "it": null }
		bits.append(e)
		e.it = g.add_interact({ "pos": p, "r": 1.1, "label": "Müll aufheben", "extra": true, "on_done": func():
			bits.erase(e)
			if is_instance_valid(mi):
				mi.queue_free()
			picked[0] += 1
			g.audio.play("pickup", -8.0, 0.6 + randf() * 0.4)
			spawn_self.call(spawn_self)
			spawn_self.call(spawn_self) })
	for i in 5:
		spawn_bit.call(spawn_bit)
	g.control_lock = false
	await g.ui.fade(0.0, 1.0)
	g.ui.show_card("Ein Albtraum", "Der Müll, der nie aufhört", "Heb alles auf. Alles. ALLES.", 3.0)
	var t := 0.0
	var line_i := 0
	var lines: Array = DREAM_LINES.duplicate()
	lines.shuffle()
	while t < dream_len:
		await g.wait(0.5)
		t += 0.5
		if int(t * 2) % 20 == 0 and line_i < 2:
			g.ui.toast("[i]„%s“[/i]" % lines[line_i], 4.0)
			line_i += 1
	g.control_lock = true
	g.bubble(g.filch, "NEEEIN! … " + ["Mama?", "Ich hasse Dumbledore.", "Nicht der Hund!"].pick_random(), 1.8, 2.25)
	await g.wait(1.4)
	await g.ui.fade(1.0, 0.8)
	for e in bits:
		g.remove_interact(e.it)
		if is_instance_valid(e.node):
			e.node.queue_free()
	tint.queue_free()
	g.control_lock = false
	g.ui.toast("Filch wacht schweißgebadet auf. %d Stück Traum-Müll. Echte Sickel: null." % picked[0], 3.0)

# ---------------- Familienerbstück (kleine Schnitzeljagd) ----------------
# Stufe 0: Brief im Aktenschrank (ab Tag 2) · 1: Mrs. Norris kratzt im Kerker einen Schlüssel frei · 2: unterste Schublade im eigenen Büro
const ERB_STONE := Vector3(-24.5, 0, -11.0)
const ERB_DRAWER := Vector3(1.4, 0, -66.3)

func erb_stage() -> int:
	return int(g.ruf.wege.get("erb", 0))

func read_letter() -> void:
	g.ruf.wege["erb"] = 1
	await g.say([
		["erzaehler", "Ganz hinten im Aktenschrank: ein vergilbter Brief. „Für meinen kleinen Argus. Von Mama.“"],
		["erzaehler", "„Unser Familienerbstück ist gut versteckt. Den Schlüssel findet nur, wer kalt und feucht nicht scheut – und eine Nase wie eine Katze hat.“"],
		["filch", "Kalt und feucht … der Kerker. Und eine Nase wie eine Katze …"],
		["filch", "Meine Süße. Du weißt, was zu tun ist."],
	])
	_spawn_erb()

func _spawn_erb() -> void:
	if fr.annex == null:
		return
	match erb_stage():
		1:
			fr._add({ "pos": ERB_STONE + Vector3(0, Annex.Y0, 0), "r": 1.2, "who": "cat", "hold": 1.5, "label": "Unter dem losen Stein kratzen",
				"on_done": func():
					g.ruf.wege["erb"] = 2
					g.audio.play("pickup", -6.0, 0.9)
					g.ui.show_card("Gefunden", "Ein rostiger Schlüssel", "eingraviert: „A. F.“ – passt bestimmt zu irgendwas im Büro", 3.0)
					_spawn_erb() })
		2:
			var d := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.5, 0.3, 0.4)
			d.mesh = bm
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.33, 0.22, 0.12)
			d.material_override = mat
			g.lnode(d)
			d.global_position = ERB_DRAWER + Vector3(0, Annex.Y0 + 0.15, 0)
			fr.nodes.append(d)
			fr._add({ "pos": ERB_DRAWER + Vector3(0, Annex.Y0, 0.6), "r": 1.2, "hold": 1.2, "anim": "tinker", "label": "Die unterste Schublade aufschließen (die ging nie auf)",
				"on_done": func():
					g.ruf.wege["erb"] = 3
					g.perks["erbstueck"] = true
					g.audio.play("pickup", -4.0, 0.7)
					await g.ui.show_card("Familienerbstück", "Mamas Ölkännchen", "„Wird nie ganz leer.“ – Die Laterne braucht ab jetzt viel weniger Öl.", 4.0)
					g.bubble(g.filch, "Die ganze Zeit … in meinem eigenen Büro. *schnief*", 3.0, 2.25) })

# ---------------- Schulrat-Tränke 2 und 3: Zutaten von „Bossen“ ----------------
# Trank 1 kommt aus Kapitel 3. Die beiden weiteren brauchen je eine Zutat von einem „Boss“ bzw. aus einer schweren Mission:
#  - Starker Besänftigungstrank: Spinnengift (Nest im Wald – Spinne weglocken, Katze holt's) + Trollzahn (Troll-Fund) + 2 Waldkraut
#  - Vergiss-den-Kater-Trank: Poltergeist-Schleim (Peeves-Endkampf) + Einhornhaar (Wald, nachts) + 2 Waldkraut
const BREWS := [
	{ "key": "trank2", "name": "Starker Besänftigungstrank", "needs": { "spinnengift": 1, "trollzahn": 1, "waldkraut": 2 } },
	{ "key": "trank3", "name": "Vergiss-den-Kater-Trank", "needs": { "poltergeist_schleim": 1, "einhornhaar": 1, "waldkraut": 2 } },
]
const BREW_NAMES := { "spinnengift": "Spinnengift", "trollzahn": "Trollzahn", "waldkraut": "Waldkraut",
	"poltergeist_schleim": "Poltergeist-Schleim", "einhornhaar": "Einhornhaar", "trank_schulrat": "Schulrat-Trank" }

func _brew_score(b: Dictionary) -> float:
	var s := 0.0
	for id in b.needs:
		s += minf(float(g.ruf.has_count(id)), float(b.needs[id])) / float(b.needs[id])
	return s

func setup_brew() -> void:
	var an: Annex = fr.annex
	if an == null or int(g.items.get("trank_schulrat", 0)) < 1:
		return
	if not an.special_brew.is_empty() and not an.special_brew.has("kk"):
		return                     # Story-Rezept hat Vorrang
	var w: Dictionary = g.ruf.wege
	var open: Array = BREWS.filter(func(b): return not w.get(b.key, false))
	if open.is_empty():
		an.special_brew = {}
		return
	open.sort_custom(func(a, b): return _brew_score(a) > _brew_score(b))
	var b: Dictionary = open[0]
	an.special_brew = { "kk": true, "name": b.name, "needs": b.needs, "names": BREW_NAMES, "brew": func(): await _brew(b) }

func _brew(b: Dictionary) -> void:
	g.control_lock = true
	for id in b.needs:
		for k in int(b.needs[id]):
			g.ruf.take_thing(id)
		if int(g.items.get(id, 0)) <= 0:
			g.items.erase(id)
	if g.filch.rig:
		g.filch.rig.tinker = true
	for k in 5:
		g.audio.play("clank" if k % 2 == 0 else "whoosh", -8.0, 0.6 + k * 0.1)
		await g.wait(0.8)
	if g.filch.rig:
		g.filch.rig.tinker = false
	g.control_lock = false
	g.ruf.wege[b.key] = true
	g.add_item("trank_schulrat", 1)
	g.audio.play("success")
	var lines: Array = [["erzaehler", "Der Kessel spuckt, zischt und wird dann ganz still. Eine Flasche. Sie leuchtet ein bisschen."]]
	if b.key == "trank2":
		lines += [["filch", "Spinnengift und Trollzahn. Wer davon trinkt, nickt zu allem. Sogar zu Katzen."], ["norris", "Mrrrau."]]
	else:
		lines += [["filch", "Ein Schluck, und der Schulrat vergisst, dass er Katzen je nicht leiden konnte."],
			["filch", "Peeves' Schleim riecht übrigens nach Erdbeere. Das macht mir Angst."]]
	var n := int(g.items.get("trank_schulrat", 0))
	lines.append(["filch", "%d von drei Flaschen. %s" % [n, "Das reicht für den ganzen Schulrat!" if n >= 3 else "Eine fehlt noch."]])
	await g.say(lines)
	g.ruf.add_rescue(14, "%s für den Schulrat gebraut" % b.name)
	setup_brew()
