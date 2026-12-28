# „Der Doppelgänger“ (freies Frühjahr im ersten Jahr, tagsüber): Fred und George haben ein Sofakissen in Mrs. Norris verwandelt. Die soll vor Gericht, die echte bleibt zu Hause.
# Mitmachen: Das Kissen lernt Miauen (Mrs. Norris macht es vor), Dreckigsein (Staub aus Filchs Notreserve) und Bösegucken (an Percy), dann Generalprobe vor McGonagall.
# Verpfeifen: Strafarbeit für die beiden, Punkte für Filch. In der Verhandlung hat beides Folgen. ruf.wege.doppel = { s: 0 neu / 1 Übung / 2 fertig / 3 verpfiffen, l: [] }
class_name Doppelkatze
extends Node3D

const FRED := Vector3(297.6, Annex.Y0, -27.4)
const GEORGE := Vector3(299.0, Annex.Y0, -26.2)
const KISSEN := Vector3(298.0, Annex.Y0, -25.6)
const PERCY := Vector3(301.6, Annex.Y0, -27.6)
const STAUB := [Vector3(276.45, Annex.Y0, 5.0), Vector3(276.45, Annex.Y0, -13.0), Vector3(293.4, Annex.Y0, -23.5)]
const LEHREN := { "miau": "Miauen", "staub": "Dreckig sein", "blick": "Böse gucken" }

var g
var fr
var an
var its: Array = []
var leute := {}
var kat: Node3D
var kat_an: CatHD
var kat_yaw := 0.0
var haeufchen: Array = []
var staub := 0
var laute := 0
var redet := false
var zt := 0.0
var blick := 0.0

func setup(game, f) -> void:
	g = game
	fr = f
	an = f.annex
	name = "Doppelkatze"

func buch() -> Dictionary:
	if not g.ruf.wege.has("doppel"):
		g.ruf.wege["doppel"] = { "s": 0, "l": [] }
	return g.ruf.wege["doppel"]

func stand() -> int:
	return int(g.ruf.wege.get("doppel", {}).get("s", 0))

func zeit() -> bool:
	return int(g.chapter) == 4 and g.frei_phase and an != null

func liste() -> Array:
	if not zeit():
		return []
	var d := "Fred und George Weasley winken im Klassenflur, ganz hinten um die Ecke. Sie haben „eine Idee wegen der Verhandlung“. Das kann nur schiefgehen. Aber für WEN?"
	match stand():
		1:
			d = "Ein Sofakissen soll für Mrs. Norris vor Gericht. Vorher muss es noch lernen, eine Katze zu sein. Eine BÖSE.\n"
			for k in LEHREN:
				d += "\n• [b]%s:[/b] %s" % [LEHREN[k], "[color=#3f7d3a]kann sie[/color]" if k in buch().l else { "miau": "Mrs. Norris [Q] muss es ihr vormachen", "staub": "drei Handvoll Staub aus Filchs Notreserve unter den Rüstungen", "blick": "Filch macht es ihr an Percy Weasley vor" }[k]]
		2:
			d = "Das Kissen ist bereit. Den Rest sieht man in der Verhandlung."
		3:
			d = "Verpfiffen. Die Zwillinge putzen jetzt eine Woche lang Pokale. Das Kissen liegt wieder auf McGonagalls Sessel."
	return [{ "id": "doppel", "title": "Der Doppelgänger" + (" (%d von 3)" % buch().l.size() if stand() == 1 else ""), "area": "rettung", "status": "done" if stand() >= 2 else ("zu" if g.dark_level else "open"), "pay": "Eine zweite Katze vor Gericht. Oder ein gutes Gewissen.", "desc": d, "spawn": Callable() }]

func ziel() -> Vector3:
	return KISSEN

# ---------------- Aufstellen ----------------
func spawn() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	for n in leute.values() + haeufchen + [kat]:
		if is_instance_valid(n):
			n.queue_free()
	leute.clear()
	haeufchen.clear()
	kat = null
	kat_an = null
	staub = 0
	laute = 0
	redet = false
	if not zeit() or stand() >= 2 or g.dark_level:
		return
	leute["fred"] = g.make_npc("fred", FRED, 0.0, "student")
	leute["george"] = g.make_npc("george", GEORGE, -1.2, "student")
	for k in leute:
		(leute[k] as Npc).set_map("Fred Weasley" if k == "fred" else "George Weasley", true)
		(leute[k] as Npc).look_range = 5.0
	kat = bauen(not "staub" in buch().l)
	add_child(kat)
	kat.global_position = KISSEN
	kat_yaw = PI
	kat_an = CatHD.new(kat)
	kat_an.animate(0.0, 0.1, 0.0)
	_it({ "pos": (FRED + GEORGE) / 2.0, "r": 1.7, "who": "filch", "rang": -0.3, "label": "Mit den Zwillingen reden", "on_done": _reden })
	_it({ "pos": KISSEN, "r": 1.5, "who": "filch", "rang": -0.5, "hold": 1.2, "anim": "mop", "label": "Kissen mit Staub einreiben", "cond": func(): return stand() == 1 and staub >= 3 and not "staub" in buch().l, "on_done": _einreiben })
	_it({ "pos": KISSEN, "r": 1.5, "who": "cat", "rang": -0.5, "label": "Vormachen: Miau", "cond": func(): return stand() == 1 and not "miau" in buch().l and not redet, "on_done": _miau })
	if stand() == 1:
		_uebung()

func _it(o: Dictionary) -> void:
	var it := { "extra": true, "immer": true, "sound": "" }
	it.merge(o, true)
	its.append(g.add_interact(it))

# Mrs. Norris aus Sofakissen: gewaschen, zu bunt, viel zu freundlich
static func bauen(sauber := true) -> Node3D:
	var m := HD.norris()
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		mi.layers = 1
		for i in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(i)
			while mat is ShaderMaterial and mat.shader.resource_path.ends_with("fur.gdshader"):
				mat.set_shader_parameter("col_a", Color(0.50, 0.20, 0.17) if sauber else Color(0.30, 0.22, 0.19))
				mat.set_shader_parameter("col_b", Color(0.16, 0.26, 0.17) if sauber else Color(0.17, 0.16, 0.14))
				mat.set_shader_parameter("col_light", Color(0.78, 0.66, 0.48) if sauber else Color(0.46, 0.41, 0.36))
				mat.set_shader_parameter("streifen", 1.0 if sauber else 0.7)
				mat.set_shader_parameter("fur_len", 0.030)
				mat = mat.next_pass
	m.scale = Vector3(1.2, 0.98, 1.0)
	for s in [-1.0, 1.0]:                          # die Troddeln sind drangeblieben
		var t := HdProps.make("Troddel", Vector3(0.075 * s, 0.17, -0.17), 0.0, { "scale": 0.8 })
		m.add_child(t)
	return m

# ---------------- Zwillinge ----------------
func _bilder() -> void:
	var f := []
	for q in [["fred", "fred"], ["george", "george"], ["mcgonagall", "g_mcgonagall"], ["percy", "h_percy"]]:
		if not g.ui.portraits.has(q[0]):
			f.append([q[0], "res://models/%s.glb" % q[1], 0.08, 0.24])
	if not f.is_empty():
		await g.make_portraits(f)

func _reden() -> void:
	await _bilder()
	match stand():
		0:
			if not buch().has("kennt"):
				buch()["kennt"] = true
				await g.say([["fred", "Herr Filch! Wir haben von der Verhandlung gehört."], ["george", "Und wir müssen Ihnen etwas sagen: Wir HASSEN Ihre Katze."], ["filch", "Danke. Und jetzt weg vom Teppich."],
					["fred", "Aber WIR hassen sie. Seit drei Jahren. Da steckt ARBEIT drin."], ["george", "Da kommt nicht einfach irgendein Malfoy und schickt sie weg."], ["fred", "Also haben wir eine zweite gemacht. George, zeig ihm das Kissen."],
					["erzaehler", "Hinter George sitzt eine Katze. Sie ist kariert. Sie hat Troddeln. Sie freut sich."], ["filch", "… Das ist ein SOFAKISSEN."], ["george", "Das ist Mrs. Norris. Für Leute, die nicht genau hinsehen."], ["fred", "Die geht vor Gericht. Die echte bleibt im Warmen. Na?"]])
			else:
				await g.say([["fred", "Na? Haben Sie es sich überlegt?"], ["george", "Das Kissen wird langsam wieder flach."]])
			var c: int = await g.choose("Eine falsche Mrs. Norris vor Gericht?", ["Na gut. Aber sie muss BÖSER gucken.", "Das melde ich Professor McGonagall!", "Ich denke darüber nach."], "Zusammen mit den ZWILLINGEN. Seit drei Jahren putzt du hinter ihnen her.", false)
			if c == 0:
				buch()["s"] = 1
				await g.say([["filch", "Na gut. Aber SO geht die nirgendwo hin. Die ist SAUBER. Und sie lächelt!"], ["erzaehler", "Die falsche Mrs. Norris wedelt mit dem Schwanz und bellt."], ["filch", "Und sie BELLT."], ["fred", "Drei kleine Macken."], ["george", "Das Miauen, der Dreck und der Blick. Sie sind der Fachmann."], ["filch", "Mit Dreck kenne ich mich aus. Ich habe Reserven."]])
				g.audio.play("bellen", -6.0, 1.5)
				g.ui.toast("[b]Der Doppelgänger:[/b] drei Lektionen, eine davon für Mrs. Norris [Q]", 3.4)
				_uebung()
				g.autosave()
			elif c == 1:
				await _verpfeifen()
		1:
			if buch().l.size() >= 3:
				await _probe()
			else:
				var fehlt: Array = LEHREN.keys().filter(func(k): return not k in buch().l)
				await g.say([["fred", { "miau": "Sie bellt immer noch. Das muss ihr eine echte Katze zeigen.", "staub": "Sie ist zu sauber. Man riecht noch das Waschpulver.", "blick": "Sie guckt so lieb. Zeigen Sie ihr mal, wie man Percy anguckt." }[fehlt[0]]], ["filch", "Ich weiß, was ich tue."], ["george", "Das sagen wir auch immer."]])

func _verpfeifen() -> void:
	buch()["s"] = 3
	await g.say([["filch", "Verwandlung auf dem FLUR! Mit einem KISSEN! Das melde ich!"], ["fred", "Wir wollten HELFEN!"], ["filch", "Das macht es ja so verdächtig. PROFESSOR McGONAGALL!"]])
	var mc: Npc = await _mcg_kommt()
	await g.say([["mcgonagall", "Ein Sofakissen, Mr. Weasley? Mit Schnurrhaaren, Schwanz und … ist das ein HERZSCHLAG?"], ["george", "… Ja?"], ["mcgonagall", "Das ist Stoff aus dem sechsten Jahr. Zwanzig Punkte für Gryffindor. Und eine Woche Pokale putzen."], ["filch", "Zwanzig PUNKTE?!"], ["mcgonagall", "Und mein Kissen, bitte. Ich habe drei Tage lang unbequem gesessen."]])
	_mcg_geht(mc)
	g.add_ansehen(6.0, "Die Zwillinge gemeldet")
	g.ruf.add_rescue(2, "Der Hausmeister hält sich an die Regeln")
	g.erfolge.gib("doppel")
	g.autosave()
	_ab()

func _ab() -> void:                                    # alle gehen, das Kissen wird mitgenommen
	for i in its:
		g.remove_interact(i)
	its.clear()
	if is_instance_valid(kat):
		kat.queue_free()
	kat = null
	kat_an = null
	for n in leute.values():
		g.geht(n)
	leute.clear()
	for h in haeufchen:
		if is_instance_valid(h):
			h.queue_free()
	haeufchen.clear()

# ---------------- Die drei Lektionen ----------------
func _uebung() -> void:
	if not "staub" in buch().l and haeufchen.is_empty():
		for i in STAUB.size():
			var h := HdProps.make("Aschehaufen_Klein", STAUB[i], i * 2.1, { "scale": 0.8 })
			add_child(h)
			haeufchen.append(h)
			var o := { "weg": false }
			_it({ "pos": STAUB[i], "r": 1.3, "who": "filch", "rang": -0.6, "hold": 0.7, "anim": "mop", "label": "Notreserve: Staub einstecken", "cond": func(): return not o.weg, "on_done": func():
				if o.weg:
					return
				o.weg = true
				h.visible = false
				staub += 1
				g.audio.play("pickup", -6.0)
				g.ui.toast("Staub: %d von 3%s" % [staub, "\n[font_size=18]Jetzt ab damit auf das Kissen.[/font_size]" if staub >= 3 else ""], 2.0)
				g.bubble(g.filch, ["Den hebe ich seit 1981 auf. Für schlechte Zeiten.", "Guter Staub. Trocken. Der hat noch Dippet gekannt.", "Unter jeder Rüstung ein bisschen. Man muss vorsorgen."][staub - 1], 2.8) })
	if not "blick" in buch().l and not leute.has("percy"):
		var p: Npc = g.make_npc("h_percy", PERCY, -PI / 2, "student")
		p.set_map("Percy Weasley", true)
		p.look_range = 6.0
		leute["percy"] = p
		_it({ "pos": PERCY + Vector3(-0.9, 0, 0), "r": 1.5, "who": "filch", "rang": -0.5, "hold": 3.2, "label": "Percy böse angucken", "cond": func(): return not "blick" in buch().l and not redet, "on_progress": _guckt, "on_done": _geguckt })

func _miau() -> void:
	redet = true
	laute += 1
	g.audio.play("meow", -5.0, 0.9)
	g.bubble(g.cat, "Mrau.", 1.2)
	await g.get_tree().create_timer(1.3).timeout
	if not is_instance_valid(kat):
		redet = false
		return
	if laute < 3:
		g.audio.play("bellen", -9.0, 1.5 + 0.2 * laute)
		g.bubble(kat, "WUFF!" if laute == 1 else "Mi… wuff?", 1.8)
	else:
		g.audio.play("meow", -6.0, 1.35)
		g.bubble(kat, "Mrau!", 1.8)
	await g.get_tree().create_timer(1.0).timeout
	redet = false
	if laute >= 3:
		_kann("miau", "Miauen sitzt. Mrs. Norris sieht das Kissen an wie einen Fleck.")

func _einreiben() -> void:
	if "staub" in buch().l:
		return
	var p := kat.global_position
	kat.queue_free()
	kat = bauen(false)
	add_child(kat)
	kat.global_position = p
	kat_an = CatHD.new(kat)
	kat_an.animate(0.0, 0.1, 0.0)
	g.audio.play("mop", -8.0)
	g.bubble(g.filch, "So. JETZT sieht sie aus, als würde sie hier arbeiten.", 2.8)
	_kann("staub", "Dreckig ist sie. Vorschriftsmäßig.")

func _guckt(k: float) -> void:
	var alt := blick
	blick = k
	var p = leute.get("percy")
	if p == null:
		return
	for q in [[0.12, "Ist etwas, Mr. Filch?"], [0.42, "Ich habe NICHTS gemacht. Ich bin VERTRAUENSSCHÜLER!"], [0.74, "Hören Sie auf damit. Meine Ohren werden rot."]]:
		if alt < q[0] and k >= q[0]:
			g.bubble(p, q[1], 1.6)

func _geguckt() -> void:
	blick = 0.0
	if "blick" in buch().l:
		return
	await _bilder()
	await g.say([["percy", "SCHON GUT! Ich habe im Bett gelesen! Nach ZEHN! Mit LICHT!"], ["filch", "Was denn gelesen?"], ["percy", "… Die Hausordnung."], ["filch", "…"], ["filch", "Weitermachen."],
		["erzaehler", "Die falsche Mrs. Norris hat genau zugesehen. Ihre Augen werden schmal. George bekommt eine Gänsehaut."]])
	_kann("blick", "Der Blick sitzt.")
	var p = leute.get("percy")
	leute.erase("percy")
	if p:
		g.geht(p)

func _kann(k: String, satz: String) -> void:
	if k in buch().l:
		return
	buch().l.append(k)
	g.audio.play("success", -10.0)
	g.ui.toast("%s\n[font_size=18]%s[/font_size]" % [satz, "Lektionen: %d von 3" % buch().l.size() if buch().l.size() < 3 else "Alle drei Lektionen geschafft. Zurück zu den Zwillingen."], 3.0)
	g.autosave()

# McGonagall kommt um die Ecke (steht sie wegen des Leumunds vorn im Flur, ist sie so lange dort weg)
func _mcg_kommt() -> Npc:
	g.control_lock = true
	var vorn = fr.lm.leute.get("mcgonagall") if fr.lm else null
	if vorn:
		vorn.visible = false
	var n: Npc = g.make_npc("g_mcgonagall", Vector3(288.5, Annex.Y0, -26.6), PI / 2, "adult")
	n.set_map("Professor McGonagall", true)
	n.go([Vector3(295.6, Annex.Y0, -26.4)], 2.3)
	var t := 0.0
	while is_instance_valid(n) and not n.arrived() and t < 6.0:
		await g.get_tree().process_frame
		t += get_process_delta_time()
	if is_instance_valid(n):
		n.look_target = g.filch
	return n

func _mcg_geht(n: Npc) -> void:
	if is_instance_valid(n):
		g.geht(n)
	var vorn = fr.lm.leute.get("mcgonagall") if fr.lm else null
	if vorn:
		vorn.visible = true

# ---------------- Generalprobe ----------------
func _probe() -> void:
	await g.say([["fred", "Perfekt. Wer guckt sie sich zur Probe an?"], ["george", "Jemand, der sich mit Katzen nicht auskennt."]])
	var mc: Npc = await _mcg_kommt()
	await g.say([["mcgonagall", "Was tun Sie hier zu dritt, meine Herren?"], ["erzaehler", "Hinter ihnen steht Professor McGonagall. Sie verwandelt sich gelegentlich in eine Katze. Beruflich."], ["filch", "… Oh nein."]])
	var c: int = await g.choose("Was sagt Filch?", ["Das ist Mrs. Norris. Sie ist heute … gepolstert.", "Es ist ein Sofakissen, Professor."], "McGonagall sieht das Kissen an. Das Kissen sieht McGonagall an. Böse.", false)
	if c == 0:
		await g.say([["filch", "Das ist Mrs. Norris. Sie ist heute … gepolstert."], ["mcgonagall", "Argus. Sie hat TRODDELN."], ["filch", "Winterfell."]])
	else:
		await g.say([["filch", "Es ist ein Sofakissen, Professor."], ["mcgonagall", "Ich weiß. Es ist MEIN Sofakissen."], ["fred", "Geliehen!"], ["george", "Im Dunkeln!"]])
	await g.say([["mcgonagall", "Ich sollte jetzt sehr streng werden. Und wissen Sie, wofür ich keine Zeit habe? Für Lucius Malfoy."], ["mcgonagall", "Ich habe hier also nichts gesehen. Nur ein … ausgesprochen unfreundliches Kissen."], ["norris", "Mrau."], ["erzaehler", "Die falsche Mrs. Norris sagt auch „Mrau.“ Einen Augenblick lang ist niemand sicher, welche es war."],
		["fred", "Sie kommt von allein in die Halle, wenn es so weit ist."], ["george", "Der Zauber hält bestimmt. Meistens. Ungefähr."]])
	buch()["s"] = 2
	_mcg_geht(mc)
	g.ruf.add_rescue(5, "Eine zweite Mrs. Norris, nur für den Notfall")
	g.erfolge.gib("doppel")
	g.autosave()
	_ab()

func _process(dt: float) -> void:
	if kat_an == null or not is_instance_valid(kat):
		return
	zt += dt
	var a: Vector3 = g.active.global_position - kat.global_position if g.active else Vector3.INF
	if a.length() > 30.0:
		return
	a.y = 0.0
	if a.length() < 7.0:                           # sie freut sich über JEDEN
		kat_yaw = lerp_angle(kat_yaw, atan2(a.x, a.z), 1.0 - exp(-3.0 * dt))
	kat.rotation.y = kat_yaw
	kat.position.y = KISSEN.y + (absf(sin(zt * 6.0)) * 0.035 if a.length() < 3.5 and stand() == 1 and buch().l.size() < 3 else 0.0)
	kat_an.animate(0.0, dt, zt)

# ---------------- Verhandlung ----------------
static func dabei(g_) -> bool:
	return int(g_.ruf.wege.get("doppel", {}).get("s", 0)) == 2

# Auftritt vor Gericht: zweite Katze auf dem Richtertisch, dann ist der Zauber zu Ende. szene = Chapter4._szene
static func gericht(g_, hall: GreatHall, leute: Dictionary, szene: Callable) -> void:
	var tisch := Vector3(0.55, 1.305, -GreatHall.L + 2.45)
	await szene.call(leute, [["erzaehler", "Die Tür geht auf. Herein kommt Mrs. Norris. Mrs. Norris sieht ihr dabei zu."], ["lucius", "ZWEI?!"], ["filch", "Ich … sehe nur eine, Herr Schulbeiratsvorsitzender. Sie sollten vielleicht mehr schlafen."]])
	var k := bauen(false)
	hall.root.add_child(k)
	k.position = tisch
	k.rotation.y = PI * 0.95
	var ca := CatHD.new(k)
	ca.animate(0.0, 0.1, 0.0)
	leute["doppel"] = k
	g_.audio.play("schnurren", -4.0)
	await szene.call(leute, [["erzaehler", "Die zweite springt auf den Richtertisch, rollt sich vor Lucius Malfoy zusammen und schnurrt."], ["lucius", "Welche … welche davon ist die ANGEKLAGTE?"],
		["dumbledore", "Nun, Lucius. Eine von beiden mag Sie. Das ist dann wohl die falsche."], ["umbridge", "Hem, hem. Diese hier ist ganz reizend. Freispruch!"]])
	g_.audio.play("whoosh", -6.0)
	k.queue_free()
	leute.erase("doppel")
	var s := HdProps.make("Sofakissen", tisch, 0.3)
	hall.root.add_child(s)
	await szene.call(leute, [["erzaehler", "Es macht leise PUFF."], ["lucius", "Ich streichle … ein KISSEN."], ["mcgonagall", "Ach. DA ist es."], ["filch", "Der Vorsitzende hat gerade ein Sofakissen freigesprochen. Fürs Protokoll!"]])
