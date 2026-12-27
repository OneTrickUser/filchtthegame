# Vorfälle im freien Spiel (ab Jahr 2, nach dem Kapitel): an manchen Tagen geht im Schloss etwas schief.
#   niffler   Ein Niffler hat Filchs Schlüsselbund. Anschleichen, mit einem Sickel ködern oder Mrs. Norris vorschicken. Dreimal packen.
#   kroeten   Trevors Verwandtschaft hüpft durch Hof und Korridor. Zehn Kröten in den Kübel, bevor McGonagall kommt.
#   flut      Peeves hat die Ventile aufgedreht. Vier Räder zudrehen, ehe das Wasser im Korridor kniehoch steht.
#   wichtel   Acht Cornwall-Wichtel im Hof. Laternenlicht und Stillstehen lockt sie an; Käfig zuschlagen, bevor sie zwicken.
#   buecher   (ab Jahr 3) Fünf Monsterbücher schnappen nach Schuhen. Von hinten den Buchrücken streicheln; Mrs. Norris lenkt ab.
class_name Vorfall
extends Node3D

const ARTEN := ["niffler", "kroeten", "wichtel", "flut", "buecher"]
const NAMEN := { "niffler": "Ein Niffler ist los!", "kroeten": "Krötenalarm!", "flut": "Land unter!", "wichtel": "Wichtel los!", "buecher": "Bissige Bücher!" }
const HOF := [Vector3(-6, 0, -13), Vector3(4, 0, -15), Vector3(16, 0, -8), Vector3(16.5, 0, 9), Vector3(-5, 0, 6), Vector3(-13, 0, 14), Vector3(8, 0, 16.6), Vector3(-15, 0, -4)]
const GANG := [Vector3(-1.6, 0, -27.0), Vector3(1.5, 0, -33.0), Vector3(-1.4, 0, -39.0), Vector3(1.6, 0, -45.0), Vector3(-1.5, 0, -51.0)]
const VENTILE := [Vector3(-3.42, 0, -29.4), Vector3(3.42, 0, -36.0), Vector3(-3.42, 0, -44.4), Vector3(3.42, 0, -50.6)]

var g
var fr
var art := ""                      # läuft gerade
var da: Array = []                 # Knoten dieses Vorfalls
var its: Array = []                # Interaktionen
var zeit := 0.0
var tempo_t := 0.0
# Niffler
var nf: Node3D
var nf_leib: Node3D
var nf_pf: Array = []
var nf_weg: Array = []
var nf_v := 0.0
var nf_gang := 0.0
var nf_ruhe := 0.0                 # wartet/gräbt so lange
var nf_starr := 0.0                # Mrs. Norris hat ihn gestellt
var nf_koeder: Node3D
var nf_frisst := 0.0
var gepackt := 0
# Kröten
var kr: Array = []
var kr_n := 0
# Flut
var wasser: MeshInstance3D
var stand := 0.0
var rad: Array = []
var peeves_t := 0.0
var abfluss := false
var schulter := false              # Mrs. Norris reitet auf Filchs Schultern durchs Wasser

# Wichtel
var wi: Array = []
var wi_n := 0
var wi_zwick := 0.0
var wi_zu := 0.0
var kaefig: Node3D
var kaefig_hand: BoneAttachment3D
# Monsterbücher
var bu: Array = []
var bu_n := 0

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Vorfall"

func _exit_tree() -> void:
	if g and is_instance_valid(g.filch):
		if g.filch.carried == nf and nf != null:
			g.filch.carried = null
		g.filch.wasser_mul = 1.0
	if schulter and g and is_instance_valid(g.cat):
		g.cat_pinned = false
		g.cat.set_physics_process(true)
		g.cat.set_collision_layer_value(2, true)

# Welcher Vorfall gehört zu heute? Der erste freie Tag eines Schuljahrs hat immer einen.
func heute() -> String:
	var zwang := OS.get_environment("VORFALL") if g.dev_mode != "" else ""
	if zwang != "":
		return zwang
	if int(g.chapter) < 4 or not g.frei() or g.dark_level or g.day % 3 == 0:
		return ""
	var h: int = Wetter.wurf("vf%d-%d" % [int(g.chapter), g.day])
	if int(g.ruf.wege.get("vf_kap", 0)) == int(g.chapter) and h >= 45:
		return ""
	# reihum, damit sich nichts wiederholt; die Monsterbücher führt Hagrid erst in Jahr 3 ein
	var alle: Array = ARTEN.filter(func(x): return x != "buecher" or int(g.chapter) >= 6)
	return alle[(int(g.ruf.wege.get("vf_ges", 0)) + int(g.chapter)) % alle.size()]

func spawn() -> void:
	_schluss()
	if g.day_done.has("vorfall"):
		return
	var a: String = g.day_done.get("vf_art", "") if g.day_done.get("vf_art", "") != "" else heute()
	if a == "" or g.crowd == null:
		return
	art = a
	g.ruf.wege["vf_kap"] = int(g.chapter)
	if not g.day_done.has("vf_da"):
		g.day_done["vf_da"] = 1
		g.day_done["vf_art"] = a
		g.ruf.wege["vf_ges"] = int(g.ruf.wege.get("vf_ges", 0)) + 1
	zeit = 0.0
	match art:
		"niffler":
			_niffler()
		"kroeten":
			_kroeten()
		"flut":
			_flut()
		"wichtel":
			_wichtel()
		"buecher":
			_buecher()
	g.audio.play("alert", -10.0, 1.1)
	g.ui.toast("[b]%s[/b]\n[font_size=18]%s[/font_size]" % [NAMEN[art], { "niffler": "Er hat den SCHLÜSSELBUND. Draußen im Hof hat jemand ihn graben sehen.",
		"kroeten": "Zehn Kröten in Hof und Korridor. Trevor hat Familie.", "flut": "Aus dem Korridor läuft Wasser. Und jemand lacht.",
		"wichtel": "Frisch gefangen, hat der Professor gesagt. Frisch entkommen, sagt Filch.", "buecher": "Fünf „Monsterbücher der Monster“ sind aus der Bibliothek ausgebüxt."}[art]], 4.5)

func liste() -> Array:
	if art == "":
		return []
	return [{ "id": "vorfall", "title": NAMEN[art], "area": "castle", "status": "open", "pay": { "niffler": "alles, was er im Beutel hat", "kroeten": "1 Sickel je Kröte, 4 extra für alle zehn", "wichtel": "2 Sickel je Wichtel, mehrere auf einmal bringen extra", "buecher": "2 Sickel je Buch, 4 extra von Madam Pince", "flut": "14 Sickel, Ansehen bei den Lehrern" }[art],
		"desc": { "niffler": "Er rennt weg, sobald er Schritte hört. Also schleichen. Oder einen Sickel als Köder hinlegen. Vor Mrs. Norris erstarrt er. Dreimal packen, er windet sich heraus.",
			"kroeten": "Einsammeln, bevor sie bei McGonagall im Teewasser sitzen. Mrs. Norris darf auch.",
			"wichtel": "Wichtel lieben Licht. Laterne an, in ihrer Nähe still stehen, und sie kommen. Käfig zuschlagen, wenn möglichst viele um Filch kreisen. Aber nicht zu lange warten: Sie zwicken. Mrs. Norris fängt sie im Sprung.",
			"buecher": "Sie jagen alles, was Schuhe hat. Von HINTEN an den Buchrücken und streicheln (halten). Mrs. Norris kann sie ablenken: Einfach mit [Q] wechseln und sie herumlocken.",
			"flut": "Peeves hat im Korridor vier Ventile aufgedreht. Zudrehen, bevor das Wasser im Büro steht. Achtung: Er dreht sie wieder auf." }[art], "spawn": Callable() }]

func _it(o: Dictionary) -> Dictionary:
	var i: Dictionary = g.add_interact(o)
	its.append(i)
	return i

func _dazu(n: Node3D, p: Vector3) -> Node3D:
	add_child(n)
	n.global_position = p
	da.append(n)
	return n

func _schluss() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	for n in da:
		if is_instance_valid(n):
			n.queue_free()
	da.clear()
	kr.clear()
	rad.clear()
	wi.clear()
	bu.clear()
	if is_instance_valid(kaefig_hand):
		kaefig_hand.queue_free()
	kaefig = null
	kaefig_hand = null
	nf = null
	nf_koeder = null
	wasser = null
	if art == "flut":
		g.filch.wasser_mul = 1.0
		_absteigen()
	art = ""

func _fertig() -> void:
	g.day_done["vorfall"] = 1
	g.ruf.wege["vf_n"] = int(g.ruf.wege.get("vf_n", 0)) + 1
	g.ruf.wege["vf_" + art] = true
	if ARTEN.all(func(a): return g.ruf.wege.get("vf_" + a, false)):
		g.erfolge.gib("vorfall")

func _boden(p: Vector3) -> float:
	return g.ground_at(p.x, p.z, p.y + 1.0)

func _process(dt: float) -> void:
	if art == "" or g == null or g.state != "play" or g.in_cine:
		return
	dt = minf(dt, 0.05)
	zeit += dt
	match art:
		"niffler":
			_niffler_tick(dt)
		"kroeten":
			_kroeten_tick(dt)
		"flut":
			_flut_tick(dt)
		"wichtel":
			_wichtel_tick(dt)
		"buecher":
			_buecher_tick(dt)

# ================================================================ Der Niffler
func _niffler() -> void:
	gepackt = 0
	nf = _dazu(Node3D.new(), HOF[randi() % HOF.size()])
	nf_leib = HdProps.make("Niffler_Leib", Vector3.ZERO)
	nf.add_child(nf_leib)
	nf_pf = []
	for i in 4:
		var h := i > 1
		var p := HdProps.make("Niffler_Hinten" if h else "Niffler_Vorn", Vector3((-0.052 if i % 2 == 0 else 0.052), 0.07, -0.10 if h else 0.06))
		nf.add_child(p)
		nf_pf.append(p)
	nf.scale = Vector3.ONE * 1.25
	nf_weg = []
	nf_ruhe = 6.0
	nf_starr = 0.0
	_it({ "pos": func(): return nf.global_position if is_instance_valid(nf) else Vector3(0, -100, 0), "r": 1.35, "who": "filch", "extra": true, "label": "Niffler packen!", "immer": true,
		"cond": func(): return art == "niffler", "on_done": _packen })
	_it({ "pos": func(): return g.filch.global_position, "r": 1.0, "who": "filch", "extra": true, "rang": 20.0, "label": "Einen Sickel als Köder hinlegen", "immer": true,
		"cond": func(): return art == "niffler" and g.sickel > 0 and not is_instance_valid(nf_koeder) and nf_frisst <= 0.0 and is_instance_valid(nf) \
			and _weit(g.filch) > 1.6 and _weit(g.filch) < 11.0, "on_done": _koeder })

func _weit(a: Node3D) -> float:
	var d: Vector3 = a.global_position - nf.global_position
	return Vector2(d.x, d.z).length() + absf(d.y) * 0.5

func _koeder() -> void:
	g.add_sickel(-1, "Köder")
	var v: Vector3 = nf.global_position - g.filch.global_position
	v.y = 0.0
	var p: Vector3 = g.filch.global_position + v.normalized() * 0.75
	p.y = _boden(p)
	nf_koeder = _dazu(HdProps.make("Niffler_Beute", Vector3.ZERO, randf() * TAU, { "scale": 0.7 }), p)
	g.audio.play("clank", -4.0 - 8.0, 1.4 * 1.5)
	nf_ruhe = 0.0
	_lauf_zu(p)

func _lauf_zu(z: Vector3) -> void:
	nf_weg = Wege.weg(nf.get_world_3d().direct_space_state, nf.global_position, z, 0.2)
	if nf_weg.is_empty():
		nf_weg = [z]

func _flucht() -> void:
	# der Platz, der von Filch weit weg ist und nicht an ihm vorbeiführt
	var best := Vector3.ZERO
	var wert := -999.0
	for p: Vector3 in HOF:
		var a: float = Vector2(p.x - g.filch.global_position.x, p.z - g.filch.global_position.z).length()
		var b: float = Vector2(p.x - nf.global_position.x, p.z - nf.global_position.z).length()
		var w := minf(a, 22.0) - b * 0.35 + randf() * 5.0
		if b > 4.0 and w > wert:
			wert = w
			best = p
	_lauf_zu(best)
	g.audio.play("hupe", -14.0, 2.6)

func _niffler_tick(dt: float) -> void:
	if not is_instance_valid(nf):
		return
	var F: Actor = g.filch
	var df := _weit(F)
	var leise: bool = F.sneaking or F.speed < 0.2
	nf_starr = maxf(0.0, nf_starr - dt)
	# Mrs. Norris stellt ihn: er erstarrt (danach eine Weile immun, sonst wäre es geschenkt)
	if nf_starr <= 0.0 and tempo_t <= 0.0 and _weit(g.cat) < 2.4 and not g.cat_pinned:
		nf_starr = 3.2
		tempo_t = 14.0
		g.bubble(g.cat, "MRRROAU.", 1.6, 0.9)
		g.audio.play("meow", -3.0, 0.8)
		nf_weg = []
	tempo_t = maxf(0.0, tempo_t - dt)
	var ziel_v := 0.0
	if nf_starr > 0.0:
		pass
	elif is_instance_valid(nf_koeder) and nf_weg.is_empty() and _hd(nf_koeder.global_position) < 0.5:
		nf_frisst = 3.5
		nf_koeder.queue_free()
		nf_koeder = null
	elif nf_frisst > 0.0:
		nf_frisst -= dt
		if df < 1.0 and not leise and F.speed > 3.6:          # reinrennen verscheucht ihn trotzdem
			nf_frisst = 0.0
			_flucht()
	elif is_instance_valid(nf_koeder) and nf_weg.is_empty():      # abgelenkt worden: der Köder glitzert immer noch
		_lauf_zu(nf_koeder.global_position)
		nf_weg.append(nf_koeder.global_position)
	elif not nf_weg.is_empty():
		ziel_v = 2.4 if is_instance_valid(nf_koeder) else 5.4
	else:
		nf_ruhe -= dt
		var schreck := 1.0 if leise else (6.5 if F.speed > 3.6 else 4.2)
		if df < schreck or nf_ruhe <= 0.0:
			_flucht()
			nf_ruhe = randf_range(7.0, 12.0)
	if not nf_weg.is_empty():
		var z: Vector3 = nf_weg[0]
		var d := Vector3(z.x - nf.global_position.x, 0, z.z - nf.global_position.z)
		if d.length() < 0.3:
			nf_weg.pop_front()
		else:
			nf.rotation.y = lerp_angle(nf.rotation.y, atan2(d.x, d.z), 1.0 - exp(-12.0 * dt))
			nf.global_position += d.normalized() * minf(nf_v * dt, d.length())
	nf_v = lerpf(nf_v, ziel_v, 1.0 - exp(-7.0 * dt))
	nf.global_position.y = lerpf(nf.global_position.y, _boden(nf.global_position), 1.0 - exp(-16.0 * dt))
	nf_gang += dt * (4.0 + nf_v * 5.0)
	var k := clampf(nf_v / 3.0, 0.0, 1.0)
	var graebt: bool = k < 0.1 and nf_starr <= 0.0
	for i in 4:
		var vorn := i < 2
		var x := sin(nf_gang + [0.0, PI, PI, 0.0][i]) * 0.8 * k
		if graebt and vorn:
			x = sin(nf_gang * 2.6 + i * PI) * 0.7 - 0.3
		(nf_pf[i] as Node3D).rotation.x = x
	nf_leib.position.y = absf(sin(nf_gang)) * 0.02 * k
	nf_leib.rotation = Vector3((0.16 + 0.04 * sin(nf_gang * 2.6)) if graebt else 0.05 * sin(nf_gang * 2.0) * k, 0, sin(nf_gang) * 0.13 * k)

func _hd(p: Vector3) -> float:
	return Vector2(p.x - nf.global_position.x, p.z - nf.global_position.z).length()

func _packen() -> void:
	gepackt += 1
	nf_frisst = 0.0
	nf_starr = 0.0
	tempo_t = maxf(tempo_t, 5.0)
	g.audio.play("pickup", -2.0, 1.4)
	if gepackt < 3:
		var beute: Array = [["Er windet sich heraus und verliert: [b]Filchs Taschenuhr[/b].", 3], ["Wieder entwischt! Er spuckt [b]acht Silberlöffel[/b] der Großen Halle aus.", 4]][gepackt - 1]
		g.ui.toast(beute[0], 3.0)
		g.add_sickel(beute[1], "Fund aus dem Niffler (%d/3)" % gepackt)
		g.bubble(g.filch, ["HAB ich dich! … Nein. NEIN!", "Der ist glitschig wie Snapes Haare!"][gepackt - 1], 2.4, 2.25)
		_flucht()
		nf_ruhe = randf_range(7.0, 12.0)
		return
	_fertig()
	g.control_lock = true
	var F: Vector3 = g.filch.global_position
	nf.rotation = Vector3(PI * 0.5, g.filch.yaw + PI, 0)           # kopfüber, am Bauch gekitzelt
	nf.global_position = F + Vector3(sin(g.filch.yaw), 0, cos(g.filch.yaw)) * 0.42 + Vector3(0, 1.22, 0)
	var stelle := nf.global_position
	art = "fertig"
	g.filch.carried = nf                # beide Hände am Tier
	for i in 6:
		g.audio.play("clank", -5.0 - 8.0, 1.4 * randf_range(1.2, 1.9))
		var m := _dazu(HdProps.make("Niffler_Beute", Vector3.ZERO, randf() * TAU, { "scale": randf_range(0.6, 1.1) }), stelle + Vector3(0, -0.2, 0))
		var tw := create_tween()
		tw.tween_property(m, "global_position", Vector3(stelle.x + randf_range(-0.35, 0.35), F.y + 0.005, stelle.z + randf_range(-0.35, 0.35)), 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		if is_instance_valid(nf):
			nf.position.y = stelle.y + (0.06 if i % 2 == 0 else -0.03)
		await get_tree().create_timer(0.42).timeout
	g.filch.carried = null
	g.control_lock = false
	g.add_sickel(14, "Aus dem Niffler geschüttelt. Und der SCHLÜSSELBUND!")
	g.add_ansehen(2.0, "Professor McGonagalls Brosche war auch dabei")
	g.bubble(g.filch, "Da ist er ja. Mein Bund. MEIN Bund. … Du bekommst Hagrid.", 3.4, 2.25)
	await get_tree().create_timer(6.0).timeout
	_schluss()

# ================================================================ Kröten
func _kroeten() -> void:
	kr_n = 0
	var plaetze: Array = HOF.slice(0, 5) + GANG
	for i in 10:
		var p: Vector3 = plaetze[i] + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1))
		p.y = _boden(p)
		var n := _dazu(HdProps.make("Kroete", Vector3.ZERO, randf() * TAU, { "scale": randf_range(1.15, 1.7) }), p)
		var e := { "n": n, "warte": randf_range(0.5, 2.5), "h": -1.0, "von": p, "nach": p, "heim": p, "trevor": i == 7, "it": null }
		kr.append(e)
		e.it = _it({ "pos": func(): return n.global_position if is_instance_valid(n) else Vector3(0, -100, 0), "r": 1.15, "who": "any", "extra": true, "immer": true,
			"label": func(): return "Kröte fangen (%d/10)" % (kr_n + 1), "on_done": func(): _kroete(e) })
	var kue := _dazu(HdProps.make("Kroetenkuebel", Vector3.ZERO, 0.4), Vector3(1.9, 0, -20.4))
	kue.global_position.y = _boden(kue.global_position)

func _kroete(e: Dictionary) -> void:
	if not kr.has(e):
		return
	# mitten im Sprung greift man daneben
	if e.h > 0.15 and e.h < 0.85 and randf() < 0.5:
		g.bubble(g.active, "Daneben!" if g.active == g.filch else "Mrau?!", 1.0, 2.2 if g.active == g.filch else 0.9)
		return
	kr.erase(e)
	g.remove_interact(e.it)
	if is_instance_valid(e.n):
		e.n.queue_free()
	kr_n += 1
	g.audio.play("roecheln", -12.0, 2.2)
	if e.trevor and int(g.chapter) < 10:
		g.ruf.add("schueler", 4.0, "TREVOR! Neville hat fast geweint")
	else:
		g.ui.toast("Kröte %d von 10" % kr_n, 1.0)
	if g.active == g.filch and kr_n in [2, 5, 8]:
		g.bubble(g.filch, ["Glibber. Alles Glibber.", "Du. In den Kübel. Und keine Diskussion.", "Die hier guckt wie meine Tante. IST das meine Tante?", "Nicht in den ÄRMEL!"].pick_random(), 2.2, 2.25)
	if kr.is_empty():
		_kroeten_ende()

func _kroeten_ende() -> void:
	_fertig()
	g.add_sickel(kr_n + (4 if kr_n >= 10 else 0), "%d Kröten im Kübel" % kr_n)
	if kr_n >= 10:
		g.add_ansehen(2.0, "Alle zehn. Hagrid baut ihnen einen Teich")
	else:
		g.add_ansehen(-1.0, "McGonagall hatte eine Kröte im Tee")
	_schluss()

func _kroeten_tick(dt: float) -> void:
	for e in kr:
		var n: Node3D = e.n
		if e.h < 0.0:
			e.warte -= dt
			var weg: Vector3 = n.global_position - g.active.global_position
			weg.y = 0.0
			var nah: bool = weg.length() < 2.6 and g.active.speed > 1.2
			if e.warte <= 0.0 or (nah and e.warte < 1.6):
				var a := atan2(weg.x, weg.z) + randf_range(-0.7, 0.7) if nah else randf() * TAU
				if (n.global_position - (e.heim as Vector3)).length() > 6.0:
					a = atan2(e.heim.x - n.global_position.x, e.heim.z - n.global_position.z)
				var z: Vector3 = n.global_position + Vector3(sin(a), 0, cos(a)) * randf_range(0.5, 1.1)
				z.y = _boden(z)
				if absf(z.y - n.global_position.y) < 0.3 and Wege.gerade(n.get_world_3d().direct_space_state, n.global_position, z, 0.12):
					e.von = n.global_position
					e.nach = z
					e.h = 0.0
					n.rotation.y = a
				e.warte = randf_range(0.9, 3.0)
		else:
			e.h += dt / 0.42
			var h: float = minf(e.h, 1.0)
			n.global_position = (e.von as Vector3).lerp(e.nach, h) + Vector3(0, sin(h * PI) * 0.32, 0)
			n.rotation.x = cos(h * PI) * -0.5
			if e.h >= 1.0:
				e.h = -1.0
				n.rotation.x = 0.0
	if zeit > 240.0:
		g.ui.toast("Zu spät. Der Rest sitzt jetzt im Lehrerzimmer. In den Tassen.", 3.0)
		_kroeten_ende()

# ================================================================ Die Überschwemmung
func _flut() -> void:
	stand = 0.10
	abfluss = false
	peeves_t = 16.0
	rad = []
	for i in VENTILE.size():
		var p: Vector3 = VENTILE[i]
		var yaw := PI / 2 if p.x < 0.0 else -PI / 2
		var v := _dazu(HdProps.make("Ventil", Vector3.ZERO, yaw), p)
		var r := HdProps.make("Ventilrad", Vector3(0, 1.05, 0.235))
		v.add_child(r)
		var strahl: MeshInstance3D = Castle.water_jet(Vector3(0, 0.71, 0.205), Vector3(0, 0.02, 0.34)) as MeshInstance3D
		v.add_child(strahl)
		var e := { "rad": r, "strahl": strahl, "zu": false, "p": p, "it": null }
		rad.append(e)
		_ventil_it(e)
	wasser = MeshInstance3D.new()
	var pl := PlaneMesh.new()
	pl.size = Vector2(6.9, 34.6)
	pl.subdivide_width = 4
	pl.subdivide_depth = 16
	wasser.mesh = pl
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/wasser.gdshader")
	m.set_shader_parameter("tief", Color(0.07, 0.085, 0.075))
	m.set_shader_parameter("flach", Color(0.16, 0.18, 0.15))
	m.set_shader_parameter("alpha", 0.66)
	m.set_shader_parameter("wellen", 0.8)
	m.set_shader_parameter("flow", Vector2(0.05, 0.25))
	wasser.material_override = m
	wasser.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_dazu(wasser, Vector3(0, stand, -39.5))
	for i in 11:                   # Sandsäcke quer durchs Tor, damit wenigstens der Hof trocken bleibt
		_dazu(HdProps.make("Sandsack", Vector3.ZERO, randf_range(-0.12, 0.12)), Vector3(-3.2 + i * 0.64, 0.0, -21.9 + randf_range(-0.04, 0.04)))
		if i < 10:
			_dazu(HdProps.make("Sandsack", Vector3.ZERO, randf_range(-0.12, 0.12)), Vector3(-2.88 + i * 0.64, 0.155, -21.9 + randf_range(-0.04, 0.04)))

func _ventil_it(e: Dictionary) -> void:
	e.it = _it({ "pos": e.p + Vector3(-0.75 * signf(e.p.x), 0, 0), "r": 1.35, "who": "filch", "hold": 1.5, "label": "Ventil zudrehen", "anim": "tinker", "sound": "clank", "immer": true,
		"cond": func(): return art == "flut" and not e.zu and not abfluss,
		"on_progress": func(f): e.rad.rotation.z = -f * TAU * 1.5,
		"on_done": func(): _zu(e) })

func _zu(e: Dictionary) -> void:
	e.zu = true
	e.strahl.visible = false
	g.audio.play("clank", -6.0, 0.8)
	var offen := rad.filter(func(x): return not x.zu).size()
	if offen > 0:
		g.ui.toast("Ventil zu. Noch %d offen." % offen, 1.4)
		return
	abfluss = true
	g.audio.play("success", -4.0)
	g.bubble(g.filch, "ZU! Alle zu! Und jetzt ablaufen. ABLAUFEN hab ich gesagt!", 3.0, 2.25)

func _flut_tick(dt: float) -> void:
	var offen := rad.filter(func(x): return not x.zu)
	if abfluss:
		stand -= dt * 0.085
		if stand <= 0.0:
			_fertig()
			g.add_sickel(14, "Korridor gerettet")
			g.add_ansehen(3.0, "Professor Flitwick musste nicht schwimmen")
			_schluss()
			return
	else:
		stand += dt * 0.0024 * offen.size()
		peeves_t -= dt
		if peeves_t <= 0.0:
			peeves_t = randf_range(15.0, 22.0)
			var zu := rad.filter(func(x): return x.zu)
			if not zu.is_empty() and zu.size() < rad.size():
				var e: Dictionary = zu.pick_random()
				if (g.filch.global_position - (e.p as Vector3)).length() > 5.0:        # nur, wenn Filch nicht danebensteht
					e.zu = false
					e.strahl.visible = true
					g.audio.play("cackle", -4.0)
					g.ui.toast("Peeves: „WASSERSPÜLUNG!“ Ein Ventil ist wieder offen.", 2.4)
		if stand >= 0.55:
			g.ui.toast("Das Wasser steht im Büro. Der Aktenschrank SCHWIMMT.", 3.4)
			g.add_ansehen(-3.0, "Dumbledore ist mit dem Paddelboot zum Frühstück gekommen")
			_fertig()
			_schluss()
			return
	wasser.position.y = stand
	var im: bool = absf(g.filch.global_position.x) < 3.5 and g.filch.global_position.z < -22.2 and g.filch.global_position.z > -56.8 and g.filch.global_position.y < stand and g.filch.global_position.y > -1.0
	g.filch.wasser_mul = lerpf(1.0, 0.5, clampf(stand / 0.5, 0.0, 1.0)) if im else 1.0
	if im and g.filch.speed > 0.5:
		tempo_t -= dt
		if tempo_t <= 0.0:
			tempo_t = 0.42
			g.castle.spritzer(g.filch.global_position + Vector3(0, stand, 0), 0.3)
			g.audio.play("splat", -17.0, 1.9)
	_schulter(im)
	# Mrs. Norris geht da nicht rein
	var c: Vector3 = g.cat.global_position
	if g.active == g.cat and stand > 0.05 and absf(c.x) < 3.5 and c.z < -22.6 and c.z > -56.8 and c.y < 0.3 and c.y > -1.0:
		g.bubble(g.cat, "FAUCH! (Wasser!)", 1.6, 0.9)
		g.audio.play("meow", -4.0, 1.25)
		g.cat.velocity = Vector3.UP * 3.0
		g.place_actor(g.cat, Vector3(c.x * 0.3, 0.05, -20.8) if c.z > -40.0 else g.filch.global_position + Vector3(0, 1.2, 0))

func _schulter(im: bool) -> void:
	if not im or g.active != g.filch or stand < 0.05 or g.in_cine:
		_absteigen()
		return
	var F: Actor = g.filch
	if not schulter:
		if (g.cat.global_position - F.global_position).length() > 9.0 or g.cat_pinned:
			return
		schulter = true
		g.cat_pinned = true
		g.cat.set_physics_process(false)
		g.cat.set_collision_layer_value(2, false)
		g.audio.play("meow", -5.0, 1.2)
		g.bubble(F, ["Krallen, meine Süße. KRALLEN!", "Hoch mit dir. Wasser ist nichts für uns.", "Du bist schwerer geworden. Sag ich ja nur."].pick_random(), 2.4, 2.6)
	var y: float = F.model.rotation.y
	g.cat.global_position = F.global_position + Vector3(-sin(y) * 0.13, 1.44 + sin(g.t * 6.0) * 0.012 * minf(F.speed, 1.0), -cos(y) * 0.13)
	g.cat.velocity = Vector3.ZERO
	g.cat.speed = 0.0
	g.cat.yaw = y + PI / 2
	g.cat.model.rotation.y = g.cat.yaw
	g.cat._animate(get_process_delta_time())

func _absteigen() -> void:
	if not schulter:
		return
	schulter = false
	g.cat_pinned = false
	g.cat.set_physics_process(true)
	g.cat.set_collision_layer_value(2, true)
	var y: float = g.filch.model.rotation.y
	g.place_actor(g.cat, g.filch.global_position + Vector3(-sin(y) * 0.6, 0.1, -cos(y) * 0.6), y)

# ================================================================ Wichtel
const WICHTEL := 8

func _wichtel() -> void:
	wi_n = 0
	wi_zwick = 0.0
	wi_zu = 0.0
	for i in WICHTEL:
		var h: Vector3 = HOF[i % HOF.size()] * 0.85
		h.y = _boden(h)
		var n := _dazu(Node3D.new(), h + Vector3(0, 2.4, 0))
		var k := Node3D.new()
		n.add_child(k)
		k.add_child(HdProps.make("Wichtel", Vector3(0, -0.02, 0)))
		var fl: Array = []
		for s in [1.0, -1.0]:
			var f := Node3D.new()
			f.position = Vector3(0.006 * s, 0.022, -0.012)
			f.scale = Vector3(s, 1, 1)
			f.add_child(HdProps.make("Wichtel_Fluegel", Vector3.ZERO))
			k.add_child(f)
			fl.append(f)
		n.scale = Vector3.ONE * randf_range(1.25, 1.5)
		wi.append({ "n": n, "k": k, "fl": fl, "heim": h, "ph": randf() * TAU, "lock": 0.0, "mut": randf_range(0.8, 1.25), "scheu": 0.0, "v": Vector3.ZERO, "dreh": 1.0 if i % 2 == 0 else -1.0 })
	# der Käfig hängt in der linken Hand
	var sk: Skeleton3D = g.filch.model.find_child("Skeleton3D", true, false)
	if sk:
		kaefig_hand = BoneAttachment3D.new()
		kaefig_hand.bone_name = "finger3-2.L"
		sk.add_child(kaefig_hand)
	kaefig = _dazu(HdProps.make("Wichtelkaefig", Vector3.ZERO), g.filch.global_position)
	var kl := HdProps.make("Wichtelkaefig_Klappe", Vector3(0, 0.038, 0.163))
	kl.name = "Klappe"
	kaefig.add_child(kl)
	_kaefig_halten()
	_it({ "pos": func(): return g.filch.global_position, "r": 1.0, "who": "filch", "extra": true, "rang": -2.0, "immer": true,
		"label": func(): return "Käfig zuschlagen  (%d %s)" % [_nahe().size(), "Wichtel"],
		"cond": func(): return art == "wichtel" and wi_zu <= 0.0 and not _nahe().is_empty(), "on_done": _zuschlagen })

func _nahe() -> Array:
	var m: Vector3 = g.filch.global_position + Vector3(0, 1.35, 0)
	return wi.filter(func(w): return w.lock > 0.75 and (w.n.global_position - m).length() < 1.5)

func _kaefig_halten() -> void:
	if not is_instance_valid(kaefig):
		return
	if kaefig_hand and g.filch.is_visible_in_tree():
		var p: Vector3 = kaefig_hand.global_position - Vector3(0, 0.49, 0)
		if p.is_finite():
			kaefig.global_position = p
	var y: float = g.filch.model.global_rotation.y
	kaefig.rotation = Vector3(sin(g.t * 3.0) * 0.03 + minf(g.filch.speed, 4.0) * 0.03 * sin(g.t * 9.0), y + PI * 0.15, 0)
	(kaefig.get_node("Klappe") as Node3D).rotation.y = lerpf((kaefig.get_node("Klappe") as Node3D).rotation.y, 0.0 if wi_zu > 0.55 else 0.75, 0.3)

func _zuschlagen() -> void:
	var l := _nahe()
	wi_zu = 1.3
	wi_zwick = 0.0
	g.audio.play("clank", -3.0, 1.5)
	for w in l:
		wi.erase(w)
		wi_n += 1
		var n: Node3D = w.n
		da.erase(n)
		n.reparent(kaefig)
		var tw := n.create_tween().set_parallel()
		tw.tween_property(n, "position", Vector3(randf_range(-0.075, 0.075), randf_range(0.08, 0.24), randf_range(-0.075, 0.075)), 0.28)
		tw.tween_property(n, "scale", Vector3.ONE * 0.6, 0.28)
	for w in wi:                      # der Rest erschrickt
		w.lock *= 0.4
		w.scheu = randf_range(1.5, 3.0)
	var bonus: int = [0, 0, 1, 3, 5, 8, 10, 13, 16][mini(l.size(), 8)]
	g.add_sickel(l.size() * 2 + bonus, "%d Wichtel%s" % [l.size(), " auf einen Schlag" if l.size() > 1 else ""])
	if l.size() >= 3:
		g.bubble(g.filch, ["DREI auf einen Streich! Und ganz ohne Zauberstab!", "So macht man das, Herr Professor. SO."].pick_random(), 2.6, 2.25)
	if wi.is_empty():
		_wichtel_ende()

func _wichtel_ende() -> void:
	_fertig()
	if wi_n >= WICHTEL:
		g.add_ansehen(2.0, "Alle Wichtel im Käfig. Flitwick klatscht")
	else:
		g.add_ansehen(-1.0, "Ein paar Wichtel wohnen jetzt im Kronleuchter")
	art = "fertig"
	for i in 90:                      # noch kurz mit dem vollen Käfig herumstehen
		await get_tree().process_frame
		if art != "fertig":
			return
		wi_zu = 1.0
		_kaefig_halten()
	if art == "fertig":
		_schluss()

func _wichtel_tick(dt: float) -> void:
	wi_zu = maxf(0.0, wi_zu - dt)
	var F: Actor = g.filch
	var licht: bool = F.lantern_mode == 0 and F.is_visible_in_tree()
	var ruhig: bool = F.speed < 0.25 or F.sneaking
	for w in wi.duplicate():
		var n: Node3D = w.n
		var ziel_d: float = Vector2(F.global_position.x - w.heim.x, F.global_position.z - w.heim.z).length()
		w.scheu = maxf(0.0, w.scheu - dt)
		if licht and ruhig and w.scheu <= 0.0 and ziel_d < 9.5 and F.global_position.y > -1.0 and F.global_position.y < 6.0:
			w.lock = minf(1.0, w.lock + dt * 0.115 * w.mut)
		else:
			w.lock = maxf(0.0, w.lock - dt * (0.10 if ruhig else 0.32))
		w.ph += dt * (1.0 + w.lock * 1.5) * w.dreh
		var l: float = smoothstep(0.0, 0.85, w.lock)
		var r := lerpf(2.4, 0.85, l)
		var mitte: Vector3 = (w.heim + Vector3(0, 2.3, 0)).lerp(F.global_position + Vector3(0, 1.45, 0), l)
		var z := mitte + Vector3(sin(w.ph) * r, sin(w.ph * 1.7 + w.mut * 9.0) * lerpf(0.7, 0.3, l), cos(w.ph) * r)
		var v: Vector3 = (z - n.global_position) * 3.2 + Vector3(sin(g.t * 11.0 + w.mut * 30.0), cos(g.t * 13.0 + w.mut * 50.0), sin(g.t * 9.0 + w.mut * 70.0)) * 0.6
		w.v = (w.v as Vector3).lerp(v.limit_length(7.0), 1.0 - exp(-7.0 * dt))
		n.global_position += w.v * dt
		n.global_position.y = maxf(n.global_position.y, _boden(n.global_position) + 0.35)
		if Vector2(w.v.x, w.v.z).length() > 0.3:
			var blick := atan2(w.v.x, w.v.z) if l < 0.7 else atan2(F.global_position.x - n.global_position.x, F.global_position.z - n.global_position.z)
			n.rotation.y = lerp_angle(n.rotation.y, blick, 1.0 - exp(-9.0 * dt))
		(w.k as Node3D).rotation.x = clampf((w.v as Vector3).length() * 0.09, 0.0, 0.6)
		for i in 2:
			(w.fl[i] as Node3D).rotation.y = (0.35 + 0.75 * sin(g.t * 62.0 + w.mut * 20.0)) * (1.0 if i == 0 else -1.0)
		# Mrs. Norris schnappt im Sprung zu
		if g.active == g.cat and not g.cat.is_on_floor() and (n.global_position - (g.cat.global_position + Vector3(0, 0.3, 0))).length() < 0.75:
			wi.erase(w)
			da.erase(n)
			n.queue_free()
			wi_n += 1
			g.audio.play("meow", -4.0, 1.3)
			g.add_sickel(3, "Mrs. Norris hat einen Wichtel erlegt")
			if wi.is_empty():
				_wichtel_ende()
				return
	# zu viele zu lange: Es wird gezwickt
	var nah := _nahe()
	wi_zwick = wi_zwick + dt * (nah.size() - 0.4) if not nah.is_empty() else maxf(0.0, wi_zwick - dt)
	if wi_zwick > 7.0:
		wi_zwick = 2.0
		g.hurt(4.0, ["Gezwickt! Am Ohr!", "Wichtel! In den HAAREN!", "Er hat die Laterne geklaut! … Und wieder verloren.", "AU! Nicht die Nase!"].pick_random())
		nah[0].lock = 0.0
		nah[0].scheu = 3.0
	_kaefig_halten()
	if zeit > 300.0:
		g.ui.toast("Den Rest holt sich Flitwick. Mit einem Wink. Angeber.", 3.0)
		_wichtel_ende()

# ================================================================ Monsterbücher
func _buecher() -> void:
	bu_n = 0
	var orte: Array = [HOF[0], HOF[4], HOF[1], GANG[1], GANG[3]]
	for p: Vector3 in orte:
		p.y = _boden(p)
		var n := _dazu(Node3D.new(), p)
		n.rotation.y = randf() * TAU
		n.add_child(HdProps.make("Monsterbuch_Unten", Vector3.ZERO))
		var o := HdProps.make("Monsterbuch_Oben", Vector3.ZERO)
		var gelenk := Node3D.new()
		gelenk.position = Vector3(0, 0.092, -0.18)
		o.position = Vector3(0, 0, 0.18)
		gelenk.add_child(o)
		n.add_child(gelenk)
		n.scale = Vector3.ONE * 1.25
		var e := { "n": n, "o": gelenk, "heim": p, "v": 0.0, "auf": 0.2, "kaut": 0.0, "zahm": 0.0, "ph": randf() * TAU, "it": null, "laut": 0.0 }
		bu.append(e)
		e.it = _it({ "pos": func(): return n.global_position if is_instance_valid(n) else Vector3(0, -100, 0), "r": 1.3, "who": "filch", "hold": 1.0, "immer": true, "extra": true, "rang": -1.0, "anim": "tinker", "sound": "schnurren",
			"label": "Buchrücken streicheln", "cond": func(): return art == "buecher" and _hinten(e), "on_progress": func(_f): e.zahm = 0.35, "on_done": func(): _buch_zu(e) })

# Steht Filch hinter dem Buch (oder kaut es gerade)?
func _hinten(e: Dictionary) -> bool:
	if not is_instance_valid(e.n):
		return false
	var d: Vector3 = g.filch.global_position - e.n.global_position
	return e.kaut > 0.0 or e.zahm > 0.0 or absf(wrapf(atan2(d.x, d.z) - e.n.rotation.y, -PI, PI)) > 1.75

func _buch_zu(e: Dictionary) -> void:
	if not bu.has(e):
		return
	bu.erase(e)
	g.remove_interact(e.it)
	bu_n += 1
	var n: Node3D = e.n
	(e.o as Node3D).rotation.x = 0.0
	var tw := n.create_tween()
	tw.tween_property(n, "position:y", n.position.y + 0.9, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(n, "scale", Vector3.ONE * 0.3, 0.35)
	tw.tween_callback(n.queue_free)
	g.audio.play("schnurren", -4.0, 0.7)
	g.add_sickel(2, "Monsterbuch %d von 5: schnurrt" % bu_n)
	if bu_n in [1, 3]:
		g.bubble(g.filch, "Man muss es STREICHELN. Wer denkt sich so was aus? … Hagrid." if bu_n == 1 else "Ja, fein. Feines Buch. … Hat das jemand gesehen?", 3.0, 2.25)
	if bu.is_empty():
		_buecher_ende()

func _buecher_ende() -> void:
	_fertig()
	if bu_n >= 5:
		g.add_sickel(4, "Dank von Madam Pince")
		g.add_ansehen(2.0, "Madam Pince hat gelächelt. Zum ersten Mal seit 1974")
	else:
		g.add_ansehen(-1.0, "Ein Buch hat Percys Umhang gefressen. Mit Percy darin")
	_schluss()

func _buecher_tick(dt: float) -> void:
	var F: Actor = g.filch
	for e in bu:
		var n: Node3D = e.n
		e.kaut = maxf(0.0, e.kaut - dt)
		e.zahm = maxf(0.0, e.zahm - dt)
		e.laut = maxf(0.0, e.laut - dt)
		e.ph += dt
		# Beute: wer näher ist – und Schleichende fallen erst spät auf
		var df: float = Vector2(F.global_position.x - n.global_position.x, F.global_position.z - n.global_position.z).length() + absf(F.global_position.y - n.global_position.y)
		var dc: float = Vector2(g.cat.global_position.x - n.global_position.x, g.cat.global_position.z - n.global_position.z).length() + absf(g.cat.global_position.y - n.global_position.y)
		var beute: Actor = null
		if dc < 6.0 and (g.active == g.cat or dc < df - 0.8):
			beute = g.cat
		elif df < (1.5 if F.sneaking else 6.0):
			beute = F
		var ziel_v := 0.0
		var maul := 0.16 + 0.05 * sin(e.ph * 2.2)
		var z: Vector3 = e.heim
		if e.zahm > 0.0:
			maul = 0.03
		elif e.kaut > 0.0:
			maul = 0.14 + 0.12 * absf(sin(e.ph * 9.0))
		elif beute != null:
			z = beute.global_position
			ziel_v = 2.9
			maul = 0.5 + 0.38 * sin(e.ph * 13.0)
			if e.laut <= 0.0:
				e.laut = randf_range(2.2, 4.0)
				g.audio.play("roecheln", -13.0, 1.7)
		elif _hd2(n, e.heim) > 0.6:
			ziel_v = 1.4
		var d := Vector3(z.x - n.global_position.x, 0, z.z - n.global_position.z)
		if ziel_v > 0.0 and d.length() > 0.05:
			var soll := atan2(d.x, d.z)
			var ab := wrapf(soll - n.rotation.y, -PI, PI)
			n.rotation.y += clampf(ab, -1.7 * dt, 1.7 * dt)          # dreht nur langsam: man kommt herum
			if absf(ab) > 1.0:
				ziel_v *= 0.15
			if beute != null and d.length() < 0.62 and absf(ab) < 0.9:
				if beute == F:
					e.kaut = 2.8
					ziel_v = 0.0
					g.audio.play("clank", -5.0, 0.6)
					g.hurt(5.0, ["Es hat den SCHUH!", "Gebissen! Von einem SCHULBUCH!", "Kapitel eins: Aua."].pick_random())
				else:
					ziel_v = 0.0
		e.v = lerpf(e.v, ziel_v, 1.0 - exp(-6.0 * dt))
		if e.v > 0.05:
			var neu: Vector3 = n.global_position + Vector3(sin(n.rotation.y), 0, cos(n.rotation.y)) * e.v * dt
			neu.y = _boden(neu)
			if absf(neu.y - _boden(n.global_position)) < 0.25 and Wege.gerade(n.get_world_3d().direct_space_state, n.global_position, neu + Vector3(sin(n.rotation.y), 0, cos(n.rotation.y)) * 0.2, 0.12):
				n.global_position.x = neu.x
				n.global_position.z = neu.z
		var hopp: float = absf(sin(e.ph * 8.0)) * 0.10 * clampf(e.v / 2.0, 0.0, 1.0)
		n.global_position.y = lerpf(n.global_position.y, _boden(n.global_position) + hopp, 1.0 - exp(-20.0 * dt))
		n.rotation.z = sin(e.ph * 8.0) * 0.10 * clampf(e.v / 2.0, 0.0, 1.0)
		e.auf = lerpf(e.auf, maul, 1.0 - exp(-18.0 * dt))
		(e.o as Node3D).rotation.x = -e.auf
	if zeit > 300.0:
		g.ui.toast("Die übrigen Bücher sind im Wald. Hagrid freut sich.", 3.0)
		_buecher_ende()

func _hd2(n: Node3D, p: Vector3) -> float:
	return Vector2(p.x - n.global_position.x, p.z - n.global_position.z).length()
