# „Schneebälle mit Turban-Allergie“ (nur Weihnachten im ersten Jahr, tagsüber, einmalig): Professor Quirrell dreht im Hof seine Runde,
# und verhexte Schneebälle hüpfen ihm hinterher. Filch fängt sie ab (hineinlaufen genügt, Mrs. Norris darf auch). Der Turban hat dazu eine eigene Meinung.
# Danach: Fred und George hinter der Säule erwischen und entscheiden.
class_name Turban
extends Node3D

const ZAHL := 24
const MITTE := Vector3(-5.5, 0, -2.0)
const DUMPF := ["(dumpf) AU!", "(dumpf) WER WAR DAS?!", "(dumpf) Schon WIEDER ins GESICHT!", "(dumpf) Ich habe SCHNEE in der NASE! Ich habe nicht mal eine NASE!", "(dumpf) Zehn Jahre! ZEHN JAHRE warte ich! Auf DAS!", "(dumpf) Dreh dich UM, du Trottel! NEIN! Nicht SO herum!"]
const AUSREDE := ["M-m-mein B-Bauch! Ich habe H-Hunger!", "D-das war d-der W-Wind!", "Ich s-spreche oft mit m-mir selbst. In z-zwei St-Stimmen.", "B-B-Bauchreden! Ein H-Hobby!", "D-der T-Turban ist … f-frisch gewaschen. D-das ist die N-Naht.", "Es g-gibt hier n-niemanden! W-wirklich n-n-niemanden!"]
const WEG := ["Zack. Pulver.", "Nicht auf MEINEM Pflaster!", "Der hatte Augen. Ich schwör's, der hatte AUGEN.", "Früher hat man Schnee geschippt. Nicht GEJAGT.", "Mrs. Norris, links von dir!", "Zur Seite, Professor!"]

var g
var fr
var quir: Npc
var baelle: Array = []            # { n, p, t }
var weg: Array = []
var ecke := 0
var laeuft := false
var rest := 0
var naechster := 0.0
var abgefangen := 0
var treffer := 0
var gesagt := 0.0
var it = null
var its: Array = []
var zwillinge: Array = []
var _anz: Label
var schnee: Material

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Turban"

func da() -> bool:
	return int(g.chapter) == 3 and g.castle != null and not g.dark_level and not g.ruf.wege.has("turban")

func liste() -> Array:
	if int(g.chapter) != 3 or g.castle == null:
		return []
	return [{ "id": "turban", "title": "Quirrells Turban", "area": "castle", "status": "done" if g.ruf.wege.has("turban") else ("zu" if g.dark_level else "open"), "pay": "6 Sickel (oder was die Zwillinge bieten)",
		"desc": "Professor Quirrell traut sich nicht mehr durch den Hof: Verhexte Schneebälle verfolgen seinen Turban. Tagsüber hingehen, die Bälle abfangen (einfach hineinlaufen, Mrs. Norris kann das auch) und herausfinden, wer dahintersteckt.", "spawn": Callable() }]

func _frei(p: Vector3) -> bool:
	for c in g.castle.cands(p.x, p.z, 1.0):
		if c.top > 0.12 and c.bottom < 1.5 and p.x > c.minX - 0.7 and p.x < c.maxX + 0.7 and p.z > c.minZ - 0.7 and p.z < c.maxZ + 0.7:
			return false
	return absf(g.castle.ground_at(p.x, p.z, 0.6)) < 0.15

func _abraeumen() -> void:
	laeuft = false
	for i in its:
		g.remove_interact(i)
	its.clear()
	for b in baelle:
		if is_instance_valid(b.n):
			b.n.queue_free()
	baelle.clear()
	for n in zwillinge + [quir]:
		if n != null and is_instance_valid(n):
			n.queue_free()
	zwillinge.clear()
	quir = null
	if is_instance_valid(_anz):
		_anz.queue_free()

func spawn() -> void:
	_abraeumen()
	if not da():
		return
	schnee = HdMat.surf("snow", Color(0.8, 0.83, 0.9), { "local_space": true, "scale": 4.0 })
	weg.clear()
	for i in 24:                                    # Runde durch den Hof, nur über freies Pflaster
		var a := TAU * i / 24.0
		for r: float in [6.6, 5.4, 4.2, 3.0]:
			var p := MITTE + Vector3(cos(a) * r * 0.85, 0, sin(a) * r)
			if _frei(p) and (weg.is_empty() or _bahn(weg[-1], p)):
				weg.append(p)
				break
	if weg.size() < 5:
		weg = [MITTE]
	for i in range(weg.size() - 2, 0, -1):          # denselben Weg zurück: der Kreis ist durch Beete nicht überall frei
		weg.append(weg[i])
	quir = g.make_npc("g_quirrell", weg[0], 0.0, "teacher")
	quir.set_map("Professor Quirrell", false)
	quir.look_range = 5.0
	its.append(g.add_interact({ "pos": func(): return quir.global_position if is_instance_valid(quir) else Vector3(0, -999, 0), "r": 2.0, "who": "filch", "extra": true, "rang": -0.3, "label": "Professor Quirrell helfen", "cond": func(): return not laeuft and not g.ui.dialog_active, "on_done": _start }))

func _bahn(a: Vector3, b: Vector3) -> bool:
	for k in 5:
		if not _frei(a.lerp(b, (k + 1) / 5.0)):
			return false
	return true

func _start() -> void:
	if laeuft or not is_instance_valid(quir):
		return
	quir.face_point(g.filch.global_position)
	await g.say([["quirrell", "M-M-Mr. Filch! Ich m-möchte nur in die B-Bibliothek. Aber die B-Bälle … sie w-warten auf mich."], ["filch", "Schneebälle warten nicht, Professor."],
		["erzaehler", "Hinter Filch macht es: *plopp, plopp, plopp*."], ["filch", "… DIE schon."], ["turban", "(dumpf) Beweg dich endlich, du Narr!"], ["filch", "Haben Sie was gesagt?"], ["quirrell", "N-n-nein! M-mein B-Bauch!"]])
	if not is_instance_valid(quir):
		return
	laeuft = true
	rest = ZAHL
	abgefangen = 0
	treffer = 0
	naechster = 1.2
	ecke = 0
	gesagt = 0.0
	_anz = g.ui.lbl(28, Color(0.93, 0.96, 1.0), g.ui.font_b)
	_anz.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	g.ui.outline(_anz, 8)
	g.ui.place(_anz, Control.PRESET_CENTER_TOP, -400, 22, 400, 66)
	g.ui.full.add_child(_anz)
	_zeigen()
	g.ui.set_objective("Schneebälle abfangen: einfach [b]hineinlaufen[/b], bevor sie den Turban treffen.")
	quir.go(weg.slice(1) + [weg[0]], 1.5)

func _zeigen() -> void:
	if is_instance_valid(_anz):
		_anz.text = "Abgefangen: %d     Turban getroffen: %d     (noch %d)" % [abgefangen, treffer, rest + baelle.size()]

func _neuer_ball() -> void:
	var q: Vector3 = quir.global_position
	var p := q
	for i in 30:
		var a := randf() * TAU
		p = q + Vector3(cos(a), 0, sin(a)) * randf_range(7.0, 10.5)
		if _frei(p) and p.distance_to(g.active.global_position) > 2.5:
			break
	var b := HdProps.make("Papierknaeuel", Vector3.ZERO, randf() * TAU, { "scale": 2.0 })
	b.material_override = schnee
	add_child(b)
	b.global_position = Vector3(p.x, 0.15, p.z)
	baelle.append({ "n": b, "p": Vector3(p.x, 0, p.z), "t": randf() })
	rest -= 1

func _puff(p: Vector3) -> void:
	var pa := CPUParticles3D.new()
	pa.one_shot = true
	pa.explosiveness = 1.0
	pa.amount = 22
	pa.lifetime = 0.7
	pa.direction = Vector3.UP
	pa.spread = 80.0
	pa.initial_velocity_min = 1.0
	pa.initial_velocity_max = 2.6
	pa.gravity = Vector3(0, -7, 0)
	pa.scale_amount_min = 0.5
	pa.scale_amount_max = 1.3
	var m := SphereMesh.new()
	m.radius = 0.022
	m.height = 0.044
	m.radial_segments = 6
	m.rings = 3
	m.material = schnee
	pa.mesh = m
	add_child(pa)
	pa.global_position = p
	pa.emitting = true
	get_tree().create_timer(1.2).timeout.connect(func(): if is_instance_valid(pa): pa.queue_free())

func _process(dt: float) -> void:
	if not laeuft or g.state != "play" or not is_instance_valid(quir) or g.ui.dialog_active:
		return
	gesagt = maxf(0.0, gesagt - dt)
	if quir.arrived():
		quir.go(weg.slice(1) + [weg[0]], 1.5)
	naechster -= dt
	if naechster <= 0.0 and rest > 0:
		var dichte := 1.0 - 0.45 * float(ZAHL - rest) / ZAHL
		naechster = randf_range(1.9, 2.8) * dichte * g.schwer(1.35, 0.8)
		_neuer_ball()
		_zeigen()
	var ziel: Vector3 = quir.global_position
	for b in baelle.duplicate():
		b.t = float(b.t) + dt * 1.7
		var p: Vector3 = b.p
		var d := Vector3(ziel.x - p.x, 0, ziel.z - p.z)
		var weit := d.length()
		p += d.normalized() * minf(weit, 2.75 * g.schwer(0.8, 1.15) * dt)
		b.p = p
		var hoch := lerpf(1.72, 0.16, smoothstep(0.3, 2.4, weit)) + absf(sin(float(b.t) * PI)) * 0.42 * smoothstep(0.2, 1.4, weit)
		var n: Node3D = b.n
		n.global_position = Vector3(p.x, hoch, p.z)
		n.rotation.x += dt * 7.0
		var wer = null
		for a in [g.filch, g.cat]:
			if is_instance_valid(a) and Vector2(a.global_position.x - p.x, a.global_position.z - p.z).length() < 0.85 and absf(a.global_position.y) < 1.2:
				wer = a
		if wer != null:
			abgefangen += 1
			_ende_ball(b)
			g.audio.play("schlupp", -8.0, randf_range(1.4, 1.8))
			if gesagt <= 0.0 and randf() < 0.4:
				gesagt = 3.4
				g.bubble(g.filch, WEG[abgefangen % WEG.size()], 2.2, 2.25)
		elif weit < 0.34:
			_ende_ball(b)
			g.audio.play("splat", -7.0, 1.3)
			quir.say_bubble(DUMPF[treffer % DUMPF.size()], 2.2)
			var i := treffer % AUSREDE.size()
			treffer += 1
			get_tree().create_timer(2.3).timeout.connect(func(): if laeuft and is_instance_valid(quir): quir.say_bubble(AUSREDE[i], 2.4))
	if rest <= 0 and baelle.is_empty():
		laeuft = false
		_fertig()

func _ende_ball(b: Dictionary) -> void:
	_puff((b.n as Node3D).global_position)
	(b.n as Node3D).queue_free()
	baelle.erase(b)
	_zeigen()

func _fertig() -> void:
	g.ui.set_objective("")
	if is_instance_valid(_anz):
		_anz.queue_free()
	quir.go([], 0.0)
	await g.wait(0.9)
	if not is_instance_valid(quir):
		return
	quir.face_point(g.filch.global_position)
	if treffer <= 5:
		await g.say([["quirrell", "D-danke, Mr. Filch. So t-trocken war mein H-Hinterkopf seit September nicht mehr."], ["turban", "(dumpf) Der Hausmeister. Interessant. Wir könnten so einen brauchen."], ["filch", "WAS haben Sie gesagt?"], ["quirrell", "Sch-schöne W-Weihnachten! B-Bauch! Alles B-Bauch!"]])
	else:
		await g.say([["quirrell", "%d T-Treffer. Das ist w-weniger als g-gestern." % treffer], ["turban", "(dumpf) Töte ihn."], ["filch", "Bitte?"], ["quirrell", "„T-Tröste ihn“! Hat mein B-Bauch gesagt. S-sie haben sich b-bemüht!"], ["filch", "Der Bauch sitzt aber HOCH, Professor."]])
	g.add_sickel(6 if treffer <= 5 else 3, "Quirrells Dank. Riecht nach Knoblauch")
	# die Zwillinge kichern hinter der Säule
	var ort := MITTE
	for i in 60:
		var a := randf() * TAU
		var p: Vector3 = quir.global_position + Vector3(cos(a), 0, sin(a)) * randf_range(4.0, 7.0)
		if _frei(p) and _frei(p + Vector3(0.7, 0, 0)):
			ort = p
			break
	for i in 2:
		var n: Npc = g.make_npc(["fred", "george"][i], ort + Vector3(0.7 * i, 0, 0), 0.0, "student")
		n.face_point(quir.global_position)
		n.look_range = 9.0
		zwillinge.append(n)
	quir.go([MITTE + Vector3(4.0, 0, -9.0)] if _frei(MITTE + Vector3(4.0, 0, -9.0)) else [], 1.8)
	(zwillinge[0] as Npc).say_bubble("Hihihi. „Bauch“!", 3.0)
	g.audio.play("lachen0", -6.0)
	g.ui.set_objective("Da kichert doch wer! Stell die [b]Weasley-Zwillinge[/b] zur Rede.")
	its.append(g.add_interact({ "pos": func(): return ort + Vector3(0.35, 0, 0), "r": 2.1, "who": "filch", "extra": true, "rang": -0.6, "label": "Die Zwillinge zur Rede stellen", "cond": func(): return not zwillinge.is_empty() and not g.ui.dialog_active, "on_done": _zwillinge }))

func _zwillinge() -> void:
	g.ui.set_objective("")
	if zwillinge.is_empty():
		return
	g.ruf.wege["turban"] = treffer
	for n in zwillinge:
		n.face_point(g.filch.global_position)
	await g.say([["filch", "WEASLEY! Und WEASLEY!"], ["fred", "Mr. Filch! Frohe Weihnachten! Wir beobachten nur das Wetter."], ["george", "Es schneit. Von der Seite. Mit Absicht."], ["fred", "Haben Sie gehört, dass der Turban SPRICHT?"], ["filch", "Das ist sein Bauch."], ["george", "Hinten? OBEN?"]])
	var w: int = await g.choose("Die Schneeball-Hexer", ["Strafarbeit: Hof schippen. Ohne Zauberstab.", "Vier Sickel. Dann hab ich nur Wetter gesehen.", "„Zeigt mir, wie das geht.“"], "Professor McGonagall würde die beiden gern haben. Die Zwillinge haben Taschengeld bekommen.", false)
	match w:
		1:
			await g.say([["george", "Vier? Das ist Erpressung!"], ["fred", "Das ist WEIHNACHTEN, George. Zahl."]])
			g.add_sickel(4, "Wettergeld")
			g.ruf.add("schueler", 2.0, "Filch hat ein Auge zugedrückt. Gegen Gebühr")
		2:
			await g.say([["fred", "… Ernsthaft?"], ["george", "Man sagt dem Ball, wen er nicht mag. Mit Gefühl."], ["filch", "Und dann?"], ["erzaehler", "Filch flüstert einem Schneeball etwas zu. Sehr lange. Mit sehr viel Gefühl. Der Ball bleibt liegen."],
				["filch", "… War nur ein Test. Schnee ist Schnee."], ["erzaehler", "Als er weg ist, hüpft der Ball einmal. Ganz klein."]])
			g.ruf.add("schueler", 3.0, "Filch wollte wissen, wie es GEHT")
		_:
			await g.say([["filch", "Schippen. Den ganzen Hof. Und wenn ich EINEN Ball hüpfen sehe …"], ["fred", "Dann war's der Turban."]])
			g.add_ansehen(4.0, "Die Schneeball-Hexer überführt")
	for n in zwillinge:
		if is_instance_valid(n):
			g.geht(n)
	zwillinge.clear()
	if treffer == 0:
		g.erfolge.gib("turban")
	g.audio.play("success")
	g.autosave()
