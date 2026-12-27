# Nachsitzen: im freien Spiel (ab Jahr 2) lässt Filch einmal am Tag vier Schüler den Korridor schrubben – OHNE Zauberei.
# Sobald man wegsieht, wird gezaubert, geschwatzt, geschlafen oder abgehauen. Hingehen, anbrüllen, weiterschrubben lassen.
# Wo Mrs. Norris sitzt, traut sich keiner etwas.
class_name Nachsitzen
extends Node3D

const DAUER := 110.0
const ARBEIT := 52.0            # Sekunden Schrubben, bis ein Fleck weg ist
const PLAETZE := [Vector3(-1.75, 0, -28.5), Vector3(1.75, 0, -35.0), Vector3(-1.6, 0, -40.5), Vector3(1.75, 0, -48.0)]
const TAFEL := Vector3(2.5, 0, -54.35)
const TUN := {
	"zaubert": { "ruf": "ZAUBERSTAB HER!", "sagt": ["Ratzeputz!", "Psst … Ratzeputz …", "Sieht ja keiner … Ratzeputz!"], "ertappt": ["Das … das ist ein Bleistift!", "Der ist von allein losgegangen!", "Mist."] },
	"schwatzt": { "ruf": "RUHE! SCHRUBBEN!", "sagt": ["… und dann hat er GEWEINT!", "Hast du gehört, wer mit wem …?", "Filch hat früher Haare gehabt. ECHT!"], "ertappt": ["Wir haben … über Putzmittel geredet!", "Ich hab nur geatmet! Laut!", "Entschuldigung, Mr. Filch."] },
	"schlaeft": { "ruf": "AUFWACHEN!", "sagt": ["Zzz …", "Zzz … noch fünf Minuten, Mama …", "Zzz … Kürbispastete …"], "ertappt": ["WAS?! Vierzehn! Die Antwort ist vierzehn!", "Ich hab nur den Boden von innen betrachtet!", "Bin wach! Bin wach!"] },
	"haut ab": { "ruf": "HIERGEBLIEBEN!", "sagt": ["Tschüüüss …", "Ich muss … aufs Klo. Für immer.", "Nicht rennen … nicht rennen …"], "ertappt": ["Ich wollte nur … Wasser holen! Mit den Händen!", "Fast! FAST!", "Man wird ja wohl noch träumen dürfen."] },
}
const NOTEN := ["T", "S", "M", "A", "E", "O"]

var g
var fr
var laeuft := false
var leute: Array = []          # { npc, name, ort, fleck, st, bis, arbeit, pfusch, stab, licht }
var its: Array = []
var da: Array = []
var rest := 0.0
var naechst := 0.0
var tafel := ""
var ansagen := 0

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Nachsitzen"

func offen() -> bool:
	return int(g.chapter) >= 5 and g.story_done and not g.dark_level and g.castle != null and g.crowd != null and not g.day_done.has("nachsitzen") \
		and (fr.vf == null or fr.vf.art == "")

func liste() -> Array:
	if not offen():
		return []
	var best := String(g.ruf.wege.get("nach_best", ""))
	return [{ "id": "nachsitzen", "title": "Nachsitzen beaufsichtigen", "area": "castle", "status": "open", "pay": "bis 8 Sickel, Ansehen bei den Lehrern", "spawn": Callable(),
		"desc": "An der Schiefertafel im Korridor (vor dem Büro) ruft Filch vier Übeltäter zum Schrubben zusammen – ohne Zauberei. Sie tricksen, sobald keiner hinsieht. Tipp: Wo Mrs. Norris sitzt, traut sich keiner etwas.%s" % ("" if best == "" else " Beste Note bisher: %s." % best) }]

func _it(o: Dictionary) -> Dictionary:
	var it: Dictionary = g.add_interact(o)
	its.append(it)
	return it

func _weg() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	for n in da:
		if is_instance_valid(n):
			n.queue_free()
	da.clear()
	for l in leute:
		if is_instance_valid(l.npc):
			l.npc.queue_free()
	leute.clear()
	if tafel != "":
		tafel = ""
		g.ui.set_objective("")
	laeuft = false

func spawn() -> void:
	_weg()
	if not offen():
		return
	_schiefertafel()
	_it({ "pos": TAFEL, "r": 1.5, "who": "filch", "label": "Nachsitzen ansetzen", "rang": 0.3, "cond": func(): return not laeuft and offen() and not (fr.ko and fr.ko.laeuft) and not g.turnier_an,
		"on_done": func(): await _beginn() })

func _schiefertafel() -> void:
	var n := Node3D.new()
	add_child(n)
	n.global_position = Vector3(3.68, 2.05, TAFEL.z)      # über der Vertäfelung, zwischen den Pfeilern
	n.rotation.y = -PI / 2
	da.append(n)
	var rahmen := MeshInstance3D.new()
	rahmen.mesh = HdMat.box(Vector3(1.02, 0.72, 0.05), 0.012)
	rahmen.material_override = HdMat.surf("wood_dark", Color(0.5, 0.36, 0.22), {})
	n.add_child(rahmen)
	var platte := MeshInstance3D.new()
	platte.mesh = HdMat.box(Vector3(0.9, 0.6, 0.02), 0.004)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.045, 0.055, 0.05)
	m.roughness = 0.75
	platte.material_override = m
	platte.position.z = 0.022
	n.add_child(platte)
	var t := Label3D.new()
	t.text = "NACHSITZEN\nheute: ALLE\n(ohne Stab!)"
	t.font = load("res://fonts/Caveat-Bold.woff")
	t.font_size = 76
	t.pixel_size = 0.0021
	t.outline_size = 0
	t.shaded = true
	t.line_spacing = -14
	t.modulate = Color(0.93, 0.93, 0.88)
	t.position.z = 0.036
	t.rotation.z = 0.025
	n.add_child(t)

func _beginn() -> void:
	if laeuft:
		return
	laeuft = true
	ansagen = 0
	if g.dev_mode != "":
		print("DEV: Nachsitzen beginnt, Filch bei ", g.filch.global_position)
	rest = DAUER
	naechst = 7.0
	g.control_lock = true
	await g.ui.fade(1.0, 0.4)
	var dreck := StandardMaterial3D.new()      # matt und dunkel – kein roter Farbklecks
	dreck.albedo_color = Color(0.085, 0.06, 0.035)
	dreck.roughness = 0.62
	var wahl: Array = Kommissar.LEUTE.duplicate()
	wahl.shuffle()
	for i in 4:
		var L: Array = wahl[i]
		var ort: Vector3 = PLAETZE[i]
		var n: Npc = g.make_npc(L[0], ort, PI / 2 if ort.x < 0 else -PI / 2)
		n.set_map(L[1] + " (Nachsitzen)", true)
		n.set_solid(true)
		n.wischt(true)
		if g.crowd:
			g.crowd.doppelt(n)
		var fleck := HdProps.make("Klecks", Vector3.ZERO, randf() * TAU, { "scale": 1.7, "mat": { "Klecks": dreck } })
		add_child(fleck)
		fleck.global_position = ort + Vector3(0.75 if ort.x < 0 else -0.75, 0.012, 0)
		da.append(fleck)
		var e := { "npc": n, "name": L[1], "ort": ort, "fleck": fleck, "st": "putzt", "bis": 0.0, "arbeit": 0.0, "pfusch": 0.0, "stab": null, "licht": null }
		leute.append(e)
		_ansprechbar(e)
	g.place_actor(g.filch, Vector3(0, 0, -44.0), 0.0)
	g.set_camera_behind(g.filch)
	await g.ui.fade(0.0, 0.4)
	g.control_lock = false
	await g.ui.say([
		["filch", "Einen Lappen. Einen Eimer. Und KEINE Zauberstäbe! So wie früher, als Strafen noch Spaß gemacht haben. MIR."],
		[leute[0].name, "Wie lange denn?"],
		["filch", "Bis ich mich im Boden spiegele. Und ich bin sehr, SEHR schwer zu spiegeln."]])
	g.ui.tip("Lauf auf und ab! Wer trickst, wird mit [b]E[/b] angebrüllt. Setz [b]Mrs. Norris (Q)[/b] neben jemanden – dort traut sich keiner etwas.", 8.0)

func _ansprechbar(e: Dictionary) -> void:
	_it({ "pos": func(): return e.npc.global_position if is_instance_valid(e.npc) else Vector3(0, -999, 0), "r": 2.5, "who": "filch", "immer": true, "rang": -0.5,
		"label": func(): return "„%s“" % TUN[e.st].ruf if TUN.has(e.st) else "",
		"cond": func(): return laeuft and TUN.has(e.st), "on_done": func(): _ertappt(e) })

func _ertappt(e: Dictionary) -> void:
	if not TUN.has(e.st):
		return
	var art: String = e.st
	ansagen += 1
	g.audio.play("alert", -9.0, 1.2)
	g.bubble(g.filch, TUN[art].ruf, 1.6, 2.2)
	(e.npc as Npc).say_bubble((TUN[art].ertappt as Array).pick_random(), 2.2)
	if art == "zaubert":
		e.pfusch = maxf(0.0, e.pfusch - 0.08)
	_putzt(e)

func _putzt(e: Dictionary) -> void:
	var n: Npc = e.npc
	for k in ["stab", "licht"]:
		if is_instance_valid(e[k]):
			e[k].queue_free()
		e[k] = null
	e.st = "putzt"
	n.look_target = null
	if Vector2(n.global_position.x - e.ort.x, n.global_position.z - e.ort.z).length() > 0.35:
		n.wischt(false)
		n.set_solid(false)
		n.go([e.ort], 2.6)
		e.st = "zurueck"
	else:
		_hinstellen(e)

func _hinstellen(e: Dictionary) -> void:
	var n: Npc = e.npc
	n.set_solid(true)
	n.face(PI / 2 if e.ort.x < 0 else -PI / 2)
	if n.mopp:
		n.mopp.visible = true
	n.wischt(true)
	e.st = "putzt"

func _stoeren(e: Dictionary, art: String) -> void:
	var n: Npc = e.npc
	e.st = art
	e.bis = { "zaubert": 8.0, "schwatzt": 14.0, "schlaeft": 16.0, "haut ab": 60.0 }[art]
	n.say_bubble((TUN[art].sagt as Array).pick_random(), 2.8)
	n.wischt(false)
	if n.mopp:
		n.mopp.visible = false
	match art:
		"zaubert":
			var s := HdProps.make("Zauberstab", Vector3.ZERO)
			n.in_hand(s)
			e.stab = s
			var l := OmniLight3D.new()
			l.light_color = Color(0.55, 0.8, 1.0)
			l.light_energy = 1.6
			l.omni_range = 3.2
			add_child(l)
			l.global_position = e.fleck.global_position + Vector3(0, 0.7, 0)
			var tw := l.create_tween().set_loops()
			tw.tween_property(l, "light_energy", 0.7, 0.25)
			tw.tween_property(l, "light_energy", 1.8, 0.25)
			e.licht = l
			g.audio.play("zischen", -20.0, 1.7)
		"schwatzt":
			var nb: Dictionary = {}
			for o in leute:
				if o != e and o.st == "putzt" and (nb.is_empty() or o.ort.distance_to(e.ort) < nb.ort.distance_to(e.ort)):
					nb = o
			n.face_point(nb.ort if not nb.is_empty() else Vector3(0, 0, -20))
		"haut ab":
			n.set_solid(false)
			n.go([Vector3(e.ort.x * 0.5, 0, e.ort.z + 1.5), Vector3(0.6 * signf(e.ort.x), 0, -20.0)], 1.55)

func _process(dt: float) -> void:
	if not laeuft and its.is_empty() and leute.is_empty() and Engine.get_process_frames() % 40 == 0 and g.state == "play" and offen():
		spawn()                       # z. B. gerade erst ins freie Spiel gekommen
	if not laeuft or leute.size() < 4 or g.state != "play" or g.in_cine or g.ui.dialog_active or g.control_lock or g.get_tree().paused:
		return
	dt = minf(dt, 0.1)
	rest -= dt
	naechst -= dt
	var f: Vector3 = g.filch.global_position
	var weg_da := absf(f.y) > 3.0 or f.z > -17.0          # niemand da: Party
	var fertig := 0
	for e in leute:
		var n: Npc = e.npc
		match e.st:
			"putzt":
				e.arbeit += dt / ARBEIT
			"zaubert":
				e.arbeit += dt / ARBEIT * 2.4
				e.pfusch += dt / ARBEIT * 2.4
			"zurueck":
				if n.arrived():
					_hinstellen(e)
			"haut ab":
				if n.global_position.z > -21.5:
					e.st = "weg"
					n.visible = false
					n.set_map("", false)
					g.audio.play("fail", -8.0)
					g.ui.toast("[b]%s[/b] ist abgehauen!" % e.name, 2.4)
		if TUN.has(e.st) and e.st != "haut ab":
			e.bis -= dt
			if e.bis <= 0.0:
				_putzt(e)
		if e.arbeit >= 1.0 and e.st in ["putzt", "zaubert"]:
			e.arbeit = 1.0
			_putzt(e)
			e.st = "fertig"
			n.wischt(false)
			if n.mopp:
				n.mopp.visible = false
			n.look_target = g.filch
			e.fleck.visible = false
			g.audio.play("success", -10.0, 1.2)
			n.say_bubble(["Fertig! Darf ich jetzt …?", "Blitzblank! Mein Rücken nicht.", "So sauber war's hier noch NIE."].pick_random(), 2.4)
		if is_instance_valid(e.fleck):
			var k: float = 1.0 - 0.9 * e.arbeit
			e.fleck.scale = Vector3(1.7 * k, 1.7, 1.7 * k)
		if e.st in ["fertig", "weg"]:
			fertig += 1
	if naechst <= 0.0:
		naechst = randf_range(1.0, 1.6) if weg_da else randf_range(3.2, 5.6) * (0.75 + 0.35 * rest / DAUER)
		var k: Array = leute.filter(func(e): return e.st == "putzt" and Vector2(f.x - e.ort.x, f.z - e.ort.z).length() > 3.2 and Vector2(g.cat.global_position.x - e.ort.x, g.cat.global_position.z - e.ort.z).length() > 3.0)
		if not k.is_empty():
			_stoeren(k.pick_random(), (["haut ab", "haut ab", "zaubert", "schlaeft"] if weg_da else ["zaubert", "zaubert", "schwatzt", "schlaeft", "haut ab"]).pick_random())
	_tafel()
	if rest <= 0.0 or fertig >= 4:
		laeuft = false
		_ende()

func _tafel() -> void:
	if Engine.get_process_frames() % 6 != 0:
		return
	var z := "[b]Nachsitzen[/b]  %d:%02d\n[font_size=16]" % [int(rest) / 60, int(rest) % 60]
	for e in leute:
		z += "%s  %s\n" % [Nachtschicht.balken_(e.arbeit, 8), "[s]%s[/s] weg" % e.name if e.st == "weg" else e.name + ("  ✓" if e.st == "fertig" else ("  [b]![/b]" if e.st == "haut ab" else ""))]
	z = z.strip_edges() + "[/font_size]"
	if z != tafel or not g.ui.obj_panel.visible:
		tafel = z
		g.ui.set_objective(z)

static func punkte(leute_: Array) -> int:
	var p := 0.0
	for e in leute_:
		if e.st != "weg":
			p += 2.0 * clampf(e.arbeit, 0.0, 1.0) - (0.0 if e.pfusch <= 0.12 else (0.75 if e.pfusch < 0.45 else 1.5))
	return clampi(roundi(p), 0, 8)

func _ende() -> void:
	var p := punkte(leute)
	var weg: int = leute.filter(func(e): return e.st == "weg").size()
	var pf: int = leute.filter(func(e): return e.st != "weg" and e.pfusch > 0.12).size()
	var fe: int = leute.filter(func(e): return e.arbeit >= 1.0 and e.st != "weg").size()
	var note: String = NOTEN[clampi(floori(p / 8.0 * 5.0 + 0.01), 0, 5)]
	g.day_done["nachsitzen"] = 1
	var alt := String(g.ruf.wege.get("nach_best", "T"))
	if NOTEN.find(note) >= NOTEN.find(alt):
		g.ruf.wege["nach_best"] = note
	for e in leute:
		for k in ["stab", "licht"]:
			if is_instance_valid(e[k]):
				e[k].queue_free()
		if TUN.has(e.st) or e.st == "zurueck":
			e.st = "putzt"
		e.npc.wischt(false)
		if e.npc.mopp:
			e.npc.mopp.visible = false
	for i in its:
		g.remove_interact(i)
	its.clear()
	tafel = ""
	g.ui.set_objective("")
	g.audio.play("success" if p >= 5 else "fail")
	if g.dev_mode != "":
		print("DEV: Nachsitzen Punkte ", p, " Note ", note, " fertig ", fe, " weg ", weg, " gepfuscht ", pf, " Ansagen ", ansagen)
	var satz := "Man kann sich drin SPIEGELN! … Wer ist der hässliche alte Mann?" if p >= 7 else ("Geht so. Der Boden glänzt. Stellenweise. An einer Stelle." if p >= 4 else "Der Boden ist jetzt DRECKIGER als vorher! Wie geht das überhaupt?!")
	await g.ui.say([["filch", "SCHLUSS! Lappen hinlegen! Umdrehen! Zeigen!"], ["filch", satz]] + ([["norris", "Mrrr."]] if p >= 7 else []))
	if p > 0:
		g.add_sickel(p, "Nachsitzen beaufsichtigt")
	g.add_ansehen(p * 0.5, "Nachsitzen: Note %s" % note)
	g.ui.toast("Nachsitzen: Note [b]%s[/b]\n[font_size=18]Fertig geschrubbt: %d von 4%s%s[/font_size]" % [note, fe, "  ·  heimlich gezaubert: %d" % pf if pf > 0 else "", "  ·  abgehauen: %d" % weg if weg > 0 else ""], 4.5)
	if fe == 4 and pf == 0:
		g.erfolge.gib("nachsitzen")
	for e in leute:
		var n: Npc = e.npc
		if not is_instance_valid(n) or e.st == "weg":
			continue
		n.set_solid(false)
		n.look_target = null
		n.go([Vector3(e.ort.x * 0.5, 0, e.ort.z + 1.0), Vector3(0.6 * signf(e.ort.x), 0, -20.0), Vector3(1.5, 0, -12.0)], 2.2)
	await g.wait(12.0)
	if not laeuft and g.day_done.has("nachsitzen"):
		_weg()
