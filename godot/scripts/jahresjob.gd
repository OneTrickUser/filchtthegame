# Nebenjob des Schuljahrs: jedes Jahr hat seinen eigenen Ärger (Knoblauch, Lockharts Autogramme, Dementoren, Anstecker, Nasch-Schachteln, Liebestränke, Gedenkstein).
class_name Jahresjob
extends Node

# Kapitel: [id, Titel, Lohn, Beschreibung, Anzahl]
const JOBS := {
	4: ["knoblauch", "Quirrells Knoblauch abhängen", "5 Sickel (täglich)", "Professor Quirrell hat Angst vor Vampiren und hängt Knoblauchzöpfe in den Korridor. Sechs Stück, jeden Tag neue. Es stinkt bis ins Büro.", 6],
	5: ["autogramme", "Lockharts Autogramme abkratzen", "6 Sickel (täglich)", "Professor Lockhart hat den Korridor mit signierten Bildern von sich selbst tapeziert. Sie winken. Runter damit.", 6],
	6: ["schokolade", "Schokolade gegen Dementoren", "5 Sickel (täglich), Schüler mögen es", "Fünf Schüler zittern im Hof, weil vor dem Tor Dementoren stehen. Schokolade hilft. Filch verteilt sie. Unter Protest.", 5],
	7: ["anstecker", "„Potter stinkt“-Anstecker einziehen", "1 Sickel je Anstecker", "Halb Slytherin trägt blinkende Anstecker. Inhaltlich hat Filch nichts dagegen. Aber sie BLINKEN.", 6],
	8: ["naschen", "Nasch-und-Schwänz-Leckereien einsammeln", "2 Sickel je Schachtel", "Die Zwillinge verteilen Bonbons, von denen man Nasenbluten bekommt. Vorsicht beim Aufheben. Und auf keinen Fall probieren.", 5],
	9: ["liebestrank", "Liebestränke erschnüffeln (nur Mrs. Norris)", "3 Sickel je Liebestrank", "Sechs Fläschchen „Kürbissaft“ stehen im Schloss herum. Drei davon sind keiner. Mrs. Norris riecht den Unterschied.", 6],
	10: ["gedenkstein", "Den Gedenkstein putzen", "nichts. Filch will nichts dafür", "Im Hof steht ein Stein mit Namen. Er ist jeden Tag sauber. Niemand weiß, wer das macht.", 1],
}
const HOF := [Vector3(-6, 0, -13), Vector3(4, 0, -15), Vector3(16, 0, -8), Vector3(16.5, 0, 9), Vector3(-5, 0, 6), Vector3(-13, 0, 14), Vector3(8, 0, 16.6)]
const WAND := [Vector3(-3.70, 2.05, -27.4), Vector3(-3.70, 2.05, -33.4), Vector3(-3.70, 2.05, -42.4), Vector3(3.70, 2.05, -45.2), Vector3(3.70, 2.05, -53.0), Vector3(3.70, 2.05, -26.6)]
const FLASCHEN := [Vector3(-2.5, 0, -30.5), Vector3(2.6, 0, -39.0), Vector3(-2.6, 0, -49.0), Vector3(-7, 0, -6), Vector3(17, 0, 6), Vector3(-12, 0, 16)]
const STEIN := Vector3(-16.4, 0, 10.0)
const SPRUECHE := ["Für meinen\ngrößten Fan:\nMICH.", "Lächeln Sie!\nIch tue es\nauch.", "Fünfmal Sieger:\ncharmantestes\nLächeln.", "Lernen Sie von\nmir. Kapitel 1\nbis 400.", "Dieses Bild ist\nunverkäuflich.\n3 Sickel.", "Ich, von\nmeiner besten\nSeite (alle)."]

var g
var fr
var da := 0

func setup(game, f) -> void:
	g = game
	fr = f

func eintrag() -> Array:
	if int(g.chapter) == 10 and not g.ruf.wege.get("jahr7", false):
		return []            # der Stein steht erst nach dem Epilog
	if int(g.chapter) == 4 and (g.story_done or not g.frei()):
		return []            # Quirrell gibt es nur bis zum Sommer
	return JOBS.get(int(g.chapter), [])

# Zeile fürs Notizbuch
func liste() -> Array:
	var j := eintrag()
	if j.is_empty():
		return []
	return [{ "id": j[0], "title": j[1], "area": "castle", "status": "open", "pay": j[2], "desc": j[3], "spawn": Callable() }]

func spawn() -> void:
	var j := eintrag()
	if j.is_empty():
		return
	if j[0] == "gedenkstein":
		_stein()
		return
	if g.dark_level or g.day_done.has(j[0]):
		return
	da = 0
	match j[0]:
		"autogramme":
			for i in 6:
				_autogramm(i)
		"knoblauch":
			for i in 6:
				_knoblauch(i)
		"schokolade", "anstecker":
			var orte := HOF.duplicate()
			var r := RandomNumberGenerator.new()
			r.seed = g.day * 77 + int(g.chapter)
			for i in int(j[4]):
				_schueler(i, orte.pop_at(r.randi() % orte.size()), j[0])
		"naschen":
			for i in 5:
				_schachtel(i, HOF[(i + g.day) % HOF.size()])
		"liebestrank":
			var echt := [0, 1, 2, 3, 4, 5]
			echt.shuffle()
			for i in 6:
				_flasche(FLASCHEN[i], echt.find(i) < 3)

func _knoten(n: Node3D, p: Vector3) -> Node3D:
	g.lnode(n)
	n.global_position = p
	fr.nodes.append(n)
	return n

func _weg(n) -> void:
	if is_instance_valid(n):
		n.queue_free()

func _text(eltern: Node3D, t: String, p: Vector3, gr: int, col: Color, schrift := "res://fonts/IMFellEnglish.woff", px := 0.00115) -> void:
	var l := Label3D.new()
	l.text = t
	l.font = load(schrift)
	l.font_size = gr
	l.pixel_size = px
	l.modulate = col
	l.outline_size = 0
	l.shaded = true
	l.double_sided = false
	l.position = p
	eltern.add_child(l)

# ---------------- Jahr 1: Knoblauchzöpfe
func _knoblauch(i: int) -> void:
	var p: Vector3 = WAND[i]
	var n := Node3D.new()
	_knoten(n, p + Vector3(-signf(p.x) * 0.02, 0.25, 0))
	var schale := StandardMaterial3D.new()
	schale.albedo_color = Color(0.86, 0.81, 0.72)
	schale.roughness = 0.55
	var kraut := StandardMaterial3D.new()
	kraut.albedo_color = Color(0.52, 0.43, 0.24)
	kraut.roughness = 0.95
	var zopf := MeshInstance3D.new()
	var z := CylinderMesh.new()
	z.top_radius = 0.028
	z.bottom_radius = 0.018
	z.height = 0.86
	z.radial_segments = 10
	zopf.mesh = z
	zopf.material_override = kraut
	zopf.position = Vector3(-signf(p.x) * 0.05, -0.36, 0)
	n.add_child(zopf)
	var kn := SphereMesh.new()
	kn.radius = 0.062
	kn.height = 0.105
	kn.radial_segments = 14
	kn.rings = 8
	var sp := CylinderMesh.new()
	sp.top_radius = 0.006
	sp.bottom_radius = 0.026
	sp.height = 0.07
	sp.radial_segments = 8
	for k in 11:
		var a := k * 2.4
		var hin := Vector3(-signf(p.x) * (0.075 + 0.035 * absf(cos(a))), -0.06 - k * 0.066, 0.075 * sin(a))
		var kopf := MeshInstance3D.new()
		kopf.mesh = kn
		kopf.material_override = schale
		kopf.scale = Vector3.ONE * (0.92 + 0.16 * absf(sin(k * 3.7)))
		kopf.position = hin
		kopf.rotation = Vector3(0.5 * sin(a), 0, -signf(p.x) * -0.4)
		n.add_child(kopf)
		var st := MeshInstance3D.new()
		st.mesh = sp
		st.material_override = schale
		st.position = Vector3(0, 0.07, 0)
		kopf.add_child(st)
	fr._add({ "pos": Vector3(signf(p.x) * 2.75, 0, p.z), "r": 1.3, "who": "filch", "hold": 0.9, "anim": "tinker", "sound": "pickup", "label": "Knoblauch abhängen", "on_done": func():
		_weg(n)
		g.bubble(g.filch, ["Vampire. In MEINEM Korridor. Die sollen sich erst mal die Schuhe abtreten.", "Hering UND Knoblauch. Heute gibt es ein Festmahl.", "Mrs. Norris hat geniest. Das war's, Professor.", "Der Mann riecht unter dem Turban noch schlimmer."].pick_random(), 2.8, 2.2)
		_zaehlen(6, "knoblauch", 5, "Knoblauch abgehängt", "[i]P-p-professor Quirrell bestellt schon den nächsten Zopf.[/i]") })

# ---------------- Jahr 2: signierte Bilder
func _autogramm(i: int) -> void:
	var p: Vector3 = WAND[i]
	var n := HdProps.make("Erlass", Vector3.ZERO, PI / 2 if p.x < 0.0 else -PI / 2)
	_knoten(n, p)
	_text(n, "Gilderoy Lockhart", Vector3(0, 0.375, 0.036), 50, Color(0.12, 0.2, 0.5))
	if g.ui.portraits.has("lockhart"):          # sein Lieblingsmotiv
		var b := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.38, 0.38)
		b.mesh = q
		var m := StandardMaterial3D.new()
		m.albedo_texture = g.ui.portraits.lockhart
		m.roughness = 0.6
		b.material_override = m
		b.position = Vector3(0, 0.135, 0.037)
		b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(b)
	_text(n, SPRUECHE[i], Vector3(0, -0.175, 0.036), 46, Color(0.10, 0.07, 0.05))
	_text(n, "G. Lockhart  xoxo", Vector3(-0.04, -0.36, 0.036), 62, Color(0.55, 0.12, 0.5), "res://fonts/Caveat-Bold.woff")
	fr._add({ "pos": Vector3(signf(p.x) * 2.75, 0, p.z), "r": 1.3, "who": "filch", "hold": 1.1, "anim": "tinker", "sound": "paper", "label": "Autogramm abkratzen", "on_done": func():
		_weg(n)
		g.bubble(g.filch, ["Es ZWINKERT! Hör auf zu zwinkern!", "Kleister! Auf MEINER Wand!", "Der Mann besitzt mehr Zähne als Bücher.", "Den hebe ich auf. Fürs Klo."].pick_random(), 2.0, 2.2)
		_zaehlen(6, "autogramme", 6, "Alle Lockharts abgekratzt", "[i]Bis morgen hat er nachgeklebt.[/i]") })

# ---------------- Jahr 3 und 4: Schüler im Hof
func _schueler(i: int, p: Vector3, art: String) -> void:
	var n: Npc = g.make_npc("s%d" % ((i * 3 + g.day) % 8), p, randf() * TAU, "student")
	n.look_target = g.active
	n.rig.idle_type = "look"
	fr.nodes.append(n)
	if art == "anstecker":            # blinkt an der Brust
		var k := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.045
		c.bottom_radius = 0.045
		c.height = 0.014
		k.mesh = c
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.1, 0.5, 0.15)
		m.emission_enabled = true
		m.emission = Color(0.2, 1.0, 0.3)
		k.material_override = m
		n.model.add_child(k)
		k.position = Vector3(0.09, 1.28, 0.175)
		k.rotation.x = PI / 2
		var tw := k.create_tween().set_loops()
		tw.tween_property(m, "emission_energy_multiplier", 3.0, 0.4)
		tw.tween_property(m, "emission_energy_multiplier", 0.2, 0.4)
		n.set_meta("knopf", k)
	var schoko := art == "schokolade"
	if schoko:
		var tm := Timer.new()          # zittert und klagt ab und zu
		tm.wait_time = 9.0 + i * 1.7
		tm.autostart = true
		n.add_child(tm)
		tm.timeout.connect(func():
			if g.state == "play" and not g.ui.dialog_active and g.filch.global_position.distance_to(n.global_position) < 9.0:
				g.bubble(n, ["M-mir ist so k-kalt …", "Ich werde nie wieder froh.", "Da war was. Am Tor.", "Ich höre meine Oma schreien. Die lebt noch."].pick_random(), 2.2, 1.9))
	fr._add({ "pos": func(): return n.global_position if is_instance_valid(n) else p, "r": 1.6, "who": "filch", "hold": 0.6, "sound": "pickup", "label": "Schokolade geben (widerwillig)" if schoko else "Anstecker einziehen", "on_done": func():
		if is_instance_valid(n):
			for c in n.get_children():
				if c is Timer:
					c.queue_free()
			if n.has_meta("knopf"):
				_weg(n.get_meta("knopf"))
			g.bubble(n, (["D-danke, Mr. Filch?!", "Sie sind ja NETT!", "Mir ist wieder warm. Unheimlich.", "Ist die vergiftet?"] if schoko else ["He! Der hat zwei Sickel gekostet!", "Aber er STINKT doch!", "Das sag ich Professor Snape!", "Der blinkt doch nur!"]).pick_random(), 2.2, 1.9)
		g.bubble(g.filch, (["Erzähl das NIEMANDEM.", "Krümel nicht!", "Kauen. Schlucken. Verschwinden.", "Das Papier hebst du AUF."] if schoko else ["Stimmt ja. Aber nicht hier.", "Blinken ist verboten. Steht auf der Liste. Platz 212.", "Eingezogen!", "Der kommt in die Schublade. Zu den anderen."]).pick_random(), 2.2, 2.2)
		if schoko:
			g.ruf.nudge("schueler", 0.6)
			_zaehlen(5, "schokolade", 5, "Schokolade verteilt", "[i]Fünf Schüler halten Filch jetzt für einen guten Menschen. Er wird das richtigstellen.[/i]")
		else:
			g.add_sickel(1, "Anstecker eingezogen")
			_zaehlen(6, "anstecker", 0, "", "[i]Sechs Anstecker. Einen behält Filch. Er trägt ihn im Büro.[/i]") })

# ---------------- Jahr 5: Nasch-Schachteln
func _schachtel(i: int, p: Vector3) -> void:
	var n := _knoten(HdProps.make("Naschschachtel", Vector3.ZERO, randf() * TAU, { "scale": 1.5 }), p + Vector3(0.8, 0.02, 0.5))
	fr._add({ "pos": n.global_position, "r": 1.3, "who": "filch", "hold": 0.5, "sound": "pickup", "label": "Nasch-Schachtel einsammeln", "on_done": func():
		_weg(n)
		if i % 3 == 1:
			g.bubble(g.filch, "Nur eins. Zur Kontrolle. … Meine NASE!", 2.6, 2.2)
			g.hurt(4.0, "Nasenbluten")
		else:
			g.bubble(g.filch, ["Kotzpastillen. Orange Hälfte: schlecht. Lila Hälfte: auch schlecht.", "Weasley-Ware. Die riecht man.", "„Gratisprobe“! Nicht mal ich bin gratis!"].pick_random(), 2.4, 2.2)
		g.add_sickel(2, "Nasch-Schachtel eingezogen")
		_zaehlen(5, "naschen", 0, "", "[i]Die Zwillinge winken von der Galerie. Mit neuen Schachteln.[/i]") })

# ---------------- Jahr 6: Liebestränke
func _flasche(p: Vector3, echt: bool) -> void:
	var n := _knoten(HdProps.make("Muell_Flasche", Vector3.ZERO, randf() * TAU, { "scale": 1.0 }), p + Vector3(0, 0.02, 0))
	fr._add({ "pos": p, "r": 1.2, "who": "cat", "hold": 0.7, "label": "Fläschchen beschnuppern", "on_done": func():
		if echt:
			_weg(n)
			g.audio.play("schnurren", -4.0)
			g.bubble(g.cat, ["♥ Mrrrau ♥", "♥ Prrrrrr ♥", "♥ Riecht nach Filch ♥"].pick_random(), 2.4, 0.9)
			g.add_sickel(3, "Liebestrank sichergestellt")
			_zaehlen(3, "liebestrank", 0, "", "[i]Alle drei Liebestränke gefunden. Mrs. Norris hat einen Aktenschrank angehimmelt. Das geht vorbei.[/i]")
		else:
			g.bubble(g.cat, ["Pfft. Kürbissaft.", "Hatschi!", "Nur Saft."].pick_random(), 1.8, 0.9) })

# ---------------- Epilog: Gedenkstein im Hof
func _stein() -> void:
	var n := Node3D.new()
	_knoten(n, STEIN)
	n.rotation.y = PI / 2
	var ms := StandardMaterial3D.new()          # dunkler, polierter Stein
	ms.albedo_texture = HdMat.tex("marble_01", "diff")
	ms.albedo_color = Color(0.17, 0.175, 0.19)
	ms.uv1_triplanar = true
	ms.uv1_scale = Vector3.ONE * 0.7
	ms.roughness = 0.34
	ms.metallic_specular = 0.55
	for e in [[Vector3(0, 0.11, 0), Vector3(1.9, 0.22, 0.9)], [Vector3(0, 1.12, 0), Vector3(1.24, 1.8, 0.26)], [Vector3(0, 2.07, 0), Vector3(1.40, 0.14, 0.36)]]:
		var b := MeshInstance3D.new()
		b.mesh = HdMat.box(e[1], 0.02)
		b.material_override = ms
		b.position = e[0]
		n.add_child(b)
	_text(n, "2. MAI 1998", Vector3(0, 1.72, 0.134), 110, Color(0.72, 0.60, 0.32))
	_text(n, "Für alle, die hier standen\nund nicht wieder\naufgestanden sind.", Vector3(0, 1.24, 0.134), 78, Color(0.72, 0.60, 0.32))
	_text(n, "Bitte Schuhe abtreten.\nA. F.", Vector3(0, 0.58, 0.134), 60, Color(0.60, 0.50, 0.28), "res://fonts/IMFellEnglish-Italic.woff")
	var kerze := HdProps.make("Schwebekerze", Vector3(0.72, 0.22, 0.24), 0.0)
	n.add_child(kerze)
	HdProps.flammen(n, [Vector3(0.72, 0.22 + 0.345, 0.24)], 0.5, 0.05, [0.0], 0.12)
	var col := StaticBody3D.new()
	col.collision_layer = 5
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(1.9, 2.1, 0.9)
	cs.shape = bx
	cs.position.y = 1.05
	col.add_child(cs)
	n.add_child(col)
	if g.day_done.has("gedenkstein"):
		return
	fr._add({ "pos": STEIN + Vector3(1.2, 0, 0), "r": 1.5, "who": "filch", "hold": 3.0, "anim": "tinker", "label": "Den Stein putzen", "on_done": func():
		fr._mark("gedenkstein")
		var z: int = int(g.ruf.wege.get("stein", 0))
		g.ruf.wege["stein"] = z + 1
		await g.say([[["erzaehler", "Er putzt jeden Namen einzeln. Bei einem bleibt er länger."], ["filch", "Der hat mir mal den Schrank gesprengt. Zweimal."], ["filch", "… Guter Junge."]],
			[["filch", "So. Glänzt."], ["norris", "Mrr."], ["filch", "Ich wein nicht. Das ist das Putzmittel."]],
			[["erzaehler", "Jemand hat Zitronendrops hingelegt."], ["filch", "Klebt alles."], ["erzaehler", "Er lässt sie liegen."]]][z % 3])
		g.add_ansehen(1.0, "Der Stein ist sauber") })

func _zaehlen(ziel: int, id: String, lohn: int, grund: String, schluss: String) -> void:
	da += 1
	if da < ziel:
		g.ui.toast("%d von %d" % [da, ziel], 1.1)
		return
	fr._mark(id)
	if lohn > 0:
		g.add_sickel(lohn, grund)
	g.ui.toast(schluss, 3.6)
