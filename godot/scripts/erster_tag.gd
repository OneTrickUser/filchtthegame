# Der erste Tag: Bonusgeschichte aus dem Hauptmenü. 1. September 1973 – Argus Filch tritt seinen Dienst an, der alte Hausmeister
# Apollyon Pringle zeigt ihm eine einzige Schicht lang, wie es geht: wischen, Fackeln, Peeves. Im Koffer sitzt Mrs. Norris (verboten),
# und nachts sitzen vier Drittklässler am Brunnen. Schreibt NIE den Spielstand der Geschichte, nur das beste Zeugnis im Fortschritt.
class_name ErsterTag
extends Chapter2

const DUNKEL := 6                      # so viele Fackeln sind im Korridor aus
const VERSTECK := [Vector3(-5.0, 0, 9.0), Vector3(15.6, 0, -8.0), Vector3(-6.5, 0, -9.5), Vector3(4.2, 0, 1.6)]
const KARTON := Vector3(11.3, 0, 5.6)
const BANDE := [Vector3(-5.0, 0, 8.0), Vector3(9.5, 0, -10.5), Vector3(-1.5, 0, 14.5)]
const JUNGS := ["james", "sirius", "remus", "peter"]
const PLATZ := [Vector3(0.0, 0, -0.75), Vector3(0.75, 0, 0.1), Vector3(-0.7, 0, 0.35), Vector3(0.5, 0, 1.9)]
const TROPF := ["Und der nächste Fleck. Hier wohnen ELEFANTEN.", "Reiben, nicht streicheln. Sagt er.", "Einmal um Hogwarts und zurück, alles an EINEM Schuh.", "Gertrud und ich, wir kriegen das hin.", "Glänzt. Und keiner guckt hin. Komisch, macht trotzdem Spaß."]

var pr: Npc                            # Pringle
var pv: Peeves
var jungs := {}
var zustand := "ankunft"
var uhr := 0.0
var its: Array = []
var koffer: Node3D
var schild: Array = []                 # Tafel „Konfisziert“ und Katzenkorb: gibt es erst ab heute Nacht
var verscheucht := 0
var ausgepustet := 0
var entwischt := 0
var ehrlich := false
var laeuft := false
var weg_zu := []
var meld := ""

func run(_start := 0) -> void:
	castle = g.castle
	c1 = Chapter1.new(g)
	c1.castle = castle
	annex = Annex.new()
	g.lnode(annex)
	annex.build(g)
	annex.castle_door_meshes()
	_buero_1973()
	HD.jung(g.filch.model)
	HD.kaetzchen(g.cat.model, 1.2)
	g.cat.model.scale = Vector3.ONE * 0.62
	await g.make_portraits([["filch_jung", "", 0.0, 0.22], ["pringle", "res://models/p_pringle.glb", 0.08, 0.24], ["james", "res://models/p_james.glb", 0.09, 0.23], ["sirius", "res://models/p_sirius.glb", 0.09, 0.23],
		["remus", "res://models/p_remus.glb", 0.09, 0.23], ["peter", "res://models/p_peter.glb", 0.09, 0.23]])
	g.ui.portraits["filch"] = g.ui.portraits.get("filch_jung")
	g.ui.set_char(false)
	_wetter()
	while true:
		await _tag()

# Was es 1973 noch nicht gibt: die Tafel über den Akten und den Katzenkorb
func _buero_1973() -> void:
	for n in annex.find_children("*", "Node3D", true, false):
		var p: Vector3 = (n as Node3D).global_position
		if p.distance_to(Vector3(1.4, Y0, -61.0)) < 0.15 or p.distance_to(Vector3(-3.25, Y0 + 2.35, -63.8)) < 0.35:
			schild.append(n)

func _wetter() -> void:
	var w := Wetter.new()
	g.lnode(w)
	w.setup(g, null)
	w.art = "regen"
	w.gewitter = true
	w.gesagt = true
	w._bauen()
	RenderingServer.global_shader_parameter_set("nass", 1.0)

func _it(o: Dictionary) -> Dictionary:
	var i: Dictionary = g.add_interact(o)
	its.append(i)
	return i

func _ab(i) -> void:
	if i != null:
		g.remove_interact(i)
		its.erase(i)

func _tafel(s: String) -> void:
	if s != meld:
		meld = s
		g.ui.set_objective(s)

func _bild() -> float:                 # ein Bild warten; 0, solange gerade nichts passieren soll
	await g.get_tree().process_frame
	var dt: float = minf(g.get_process_delta_time(), 0.05)
	if g.state != "play" or g.control_lock or g.ui.dialog_active:
		return 0.0
	uhr += dt
	return dt

func _fackel(i: int, an: bool) -> void:
	castle.fackel(i, an)

func _an(i: int) -> bool:
	return not castle.torches[i].get("aus", false)

func _brennen() -> int:
	var n := 0
	for i in DUNKEL:
		if _an(i):
			n += 1
	return n

func _katze_weg(v: bool) -> void:      # Mrs. Norris im Koffer
	g.cat.visible = not v
	g.cat.frozen = v
	g.cat_pinned = v
	g.no_switch = v
	if v:
		g.place_actor(g.cat, Vector3(-12.0, 1.25, -14.0), 0.0)

# ================================================================ eine Schicht
func _tag() -> void:
	uhr = 0.0; verscheucht = 0; ausgepustet = 0; entwischt = 0; ehrlich = false; laeuft = false; meld = ""
	for s in schild:
		s.visible = false
	_night()                           # räumt die Schüler von heute aus dem Hof
	g._set_sky("dusk")
	g.dark_level = false
	for i in DUNKEL:
		_fackel(i, false)
	_katze_weg(true)
	g.active = g.filch
	await _ankunft()
	await _wischen()
	await _fackeln()
	await _frage()
	await _ausgebuext()
	await _kollegin()
	await _nachtrunde()
	await _schublade()
	await _vertrag()
	await _zeugnis()

func _ankunft() -> void:
	var ui: GameUI = g.ui
	zustand = "ankunft"
	g.control_lock = true
	ui.show_hud(false)
	await ui.fade(1.0, 0.2)
	g.place_actor(g.filch, Vector3(0, 0, 16.5), PI)
	g.filch.set_lantern_mode(2)
	koffer = HdProps.make("Koffer", Vector3.ZERO)
	g.lnode(koffer)
	g.filch.carry(koffer, Vector3(0, 0.92, 0.40))
	pr = npc("p_pringle", Vector3(0.9, 0, -17.6), 0.0)
	pr.set_map("Apollyon Pringle", true)
	pr.in_hand(HdProps.make("Gehstock", Vector3.ZERO), Vector3(0, -0.84, 0.0))
	await ui.show_card("Eine Bonusgeschichte", "Der erste Tag", "1. September 1973. Es regnet.\nEin Mann mit Koffer steht vor einem Schloss.", 3.6)
	ui.fade(0.0, 1.0)
	g.cine_begin()
	g.cine_walk(g.filch, Vector3(0, 0, 8.0), 9.0)
	await g.cine_move(Vector3(2.6, 0.6, 9.5), Vector3(0, 1.4, 15.0), Vector3(3.2, 1.5, 5.0), Vector3(0, 1.45, 10.0), 5.0, 46.0, 42.0)
	await ui.say([
		["filch", "Hogwarts. Schule für Hexerei und Zauberei. Und ich bin hier. ICH."],
		["filch", "Mit einem Koffer, einer Mütze und einem Vertrag auf Probe. EINE Schicht."],
		["erzaehler", "Der Koffer sagt: „miu“."],
		["filch", "Pssst! Haustiere stehen NICHT im Vertrag. Du bist ein Pullover. Ein PULLOVER."]])
	g.cine_shot(Vector3(-2.6, 1.9, 11.4), Vector3(1.2, 2.6, -18.0), 48.0)
	await ui.say([["pringle", "HE! Sie da! Der mit der MÜTZE! Füße ABTRETEN!"], ["filch", "Ich steh doch noch DRAUSSEN!"], ["pringle", "Dann treten Sie sie VORHER ab!"]])
	g.cine_end()
	g.set_camera_behind(g.filch)
	g.control_lock = false
	_tafel("Melde dich beim alten Hausmeister [b]Pringle[/b] am Tor.")
	var st := { "da": false }
	var mk = g.add_marker(pr.global_position, 2.4)
	_it({ "pos": pr.global_position, "r": 2.6, "label": "Zum Dienst melden", "on_done": func(): st.da = true })
	while not st.da:
		await _bild()
	g.remove_marker(mk)
	its.clear()
	g.control_lock = true
	var k: Node3D = g.filch.drop_carried()
	if k:
		k.reparent(g.level_root)
		k.global_position = Vector3(-2.9, 0.0, -22.4)
		k.rotation = Vector3(0, 0.5, 0)
		koffer = k
	g.place_actor(g.filch, Vector3(-0.5, 0, -16.2), PI)
	pr.face_point(g.filch.global_position)
	g.cine_begin()
	g.cine_shot(Vector3(-2.7, 1.75, -15.2), Vector3(0.5, 1.5, -17.4), 44.0)
	await ui.say([
		["pringle", "Apollyon Pringle. Hausmeister. Einunddreißig Jahre. Davor war ich groß, blond und gut gelaunt."],
		["filch", "Argus Filch. Ich kann putzen."],
		["pringle", "Das sagen sie alle. Der Letzte hat „Ratzeputz“ gerufen und stand in der Unterhose da. Der Boden war immer noch dreckig."]])
	g.cine_shot(Vector3(2.6, 1.7, -18.6), Vector3(-0.5, 1.5, -16.3), 40.0)
	await ui.say([
		["pringle", "Heute Nacht läufst du mit. Morgen früh bin ich in Rente. Bei meiner Schwester in Bournemouth. Sie hat TEPPICHBODEN."],
		["pringle", "Hier. Schlüsselbund. Vierhundertzwölf Schlüssel, vierhundertelf Schlösser. Frag nicht."],
		["filch", "Und was mach ich mit dem—"], ["pringle", "FRAG NICHT."],
		["pringle", "Und das hier ist Gertrud."]])
	g.audio.play("pickup")
	await ui.say([["erzaehler", "Gertrud ist ein Mopp."], ["filch", "Guten Abend, Gertrud."], ["pringle", "Hm. Vielleicht wird das doch was mit dir."]])
	g.cine_end()
	g.set_camera_behind(g.filch)
	g.control_lock = false

# ---------------------------------------------------------------- 1: Wischen
func _matsch(p: Vector3, yaw: float, st: Dictionary) -> void:
	var r := RandomNumberGenerator.new()
	r.randomize()
	var n: Node3D = (g.wetter as Wetter)._spur(r)
	g.lnode(n)
	n.global_position = p
	n.rotation.y = yaw
	var mk = g.add_marker(p, 1.5)
	st.alle += 1
	_it({ "pos": p, "r": 1.4, "hold": 1.3, "label": "Mit Gertrud wischen", "on_progress": func(k: float):
			if is_instance_valid(n):
				n.scale = Vector3.ONE * (1.0 - k * 0.6),
		"on_done": func():
			if is_instance_valid(n):
				n.queue_free()
			g.remove_marker(mk)
			st.weg += 1
			if st.weg % 2 == 1:
				g.bubble(g.filch, TROPF[(st.weg / 2) % TROPF.size()], 2.6) })

func _wischen() -> void:
	zustand = "wischen"
	pr.go([Vector3(0.9, 0, -21.5), Vector3(2.6, 0, -25.0)], 1.3)
	var st := { "weg": 0, "alle": 0 }
	for e in [[-1.2, -25.5, 0.2], [1.3, -30.0, -0.3], [-0.6, -34.5, 0.1], [1.6, -39.0, 0.4], [-1.5, -43.0, -0.2]]:
		_matsch(Vector3(e[0], 0.0, e[1]), e[2], st)
	g.ui.tip("Der Korridor ist voller Matsch. Stell dich auf eine Spur und [b]halte E[/b]. Pringle schaut zu.", 7.0)
	var kam := false
	st.kommt = true                    # erst fertig, wenn auch die nassen Schuhe durch sind
	while st.weg < st.alle or st.kommt:
		var dt := await _bild()
		if dt == 0.0:
			continue
		_tafel("Wisch den Korridor [b](%d/%d)[/b]" % [st.weg, st.alle])
		if pr.arrived():
			pr.face_point(g.filch.global_position)
		if st.weg >= 3 and not kam:
			kam = true
			_horde(st)
	g.audio.play("success")
	await g.say([
		["pringle", "Hm. Da ist noch ein Fleck."], ["filch", "Das ist mein SCHATTEN."], ["pringle", "Dann steh woanders."],
		["pringle", "Merk dir: Es wird nie sauber. Es wird nur KURZ nicht dreckig. In diesem „kurz“ lebt der Hausmeister."],
		["filch", "Das ist … eigentlich schön."], ["pringle", "Das ist der RÜCKEN, Junge. Der macht einen weich."]])

# Der Zug ist da: vier Schüler rennen mit nassen Schuhen durch das frisch Gewischte
func _horde(st: Dictionary) -> void:
	g.audio.play("alert", -6.0)
	var ns: Array = []
	for i in 4:
		var n: Npc = g.make_npc("s%d" % [1, 3, 5, 6][i], Vector3(-1.5 + i, 0, -15.0 + i * 1.3), PI)
		n.set_map("Schüler, nass", false)
		n.set_solid(false)
		n.go([Vector3(-1.4 + i * 0.95, 0, -21.5), Vector3(-1.9 + i * 1.25, 0, -56.5)], 4.6 + i * 0.25)
		ns.append(n)
	ns[0].say_bubble("Beeilung! Es gibt NACHTISCH!", 2.4)
	await g.wait(1.6)
	if is_instance_valid(ns[2]):
		ns[2].say_bubble("Huch, frisch gewischt! … Jetzt nicht mehr.", 2.8)
	await g.wait(1.6)
	for e in [[-0.9, -27.5, 0.0], [0.8, -32.4, 0.2], [-0.2, -37.0, -0.2]]:
		_matsch(Vector3(e[0], 0.0, e[1]), e[2] + PI, st)
		g.audio.play("splat", -8.0, 1.3)
		await g.wait(0.35)
	st.kommt = false
	g.bubble(g.filch, "DAS HAB ICH GERADE GEWISCHT!", 2.6)
	await g.wait(1.4)
	if is_instance_valid(pr):
		pr.say_bubble("Gewöhn dich an den Satz.", 2.6)
	await g.wait(6.0)
	for n in ns:
		if is_instance_valid(n):
			n.queue_free()

# ---------------------------------------------------------------- 2: Fackeln – und Peeves
func _fackel_it(i: int) -> void:
	var t: Vector3 = castle.torches[i].pos
	var p := Vector3(signf(t.x) * 2.75, 0, t.z)
	_it({ "pos": p, "r": 1.5, "hold": 0.8, "immer": true, "sound": "zischen", "anim": "tinker", "label": "Fackel anzünden", "cond": func(): return not _an(i),
		"on_done": func():
			_fackel(i, true)
			g.audio.play("whoosh", -10.0, 0.7) })

func _fackeln() -> void:
	zustand = "fackeln"
	await g.say([["pringle", "Fackeln. Sechs Stück sind aus, der Wind. Ein Wink mit dem Stab, und fertig. Na los."],
		["filch", "Ich nehm lieber … Streichhölzer."], ["pringle", "Streich-WAS?"], ["filch", "Die sind gründlicher."]])
	var mks: Array = []
	for i in DUNKEL:
		_fackel_it(i)
		mks.append(g.add_marker(func(): return castle.torches[i].pos + Vector3(-signf(castle.torches[i].pos.x) * 0.5, -3.4, 0) if not _an(i) else Vector3(0, -999, 0), 2.7))
	while _brennen() < 4:
		if await _bild() > 0.0:
			_tafel("Zünde die Fackeln an [b](%d/%d)[/b]" % [_brennen(), DUNKEL])
	await _peeves()
	zustand = "fackeln"
	while _brennen() < DUNKEL:
		if await _bild() > 0.0:
			_tafel("Und noch mal: Fackeln anzünden [b](%d/%d)[/b]" % [_brennen(), DUNKEL])
	for mk in mks:
		g.remove_marker(mk)
	for i in its.duplicate():
		_ab(i)
	g.audio.play("success")

func _peeves() -> void:
	var ui: GameUI = g.ui
	zustand = "peeves"
	g.control_lock = true
	pv = Peeves.new()
	g.lnode(pv)
	pv.scale = Vector3.ONE * 1.3
	var f: Vector3 = g.filch.global_position
	pv.global_position = Vector3(0, 3.2, f.z - 12.0)
	pv.look_at_target = g.filch
	g.audio.play("cackle")
	g.cine_begin()
	g.cine_shot(f + Vector3(1.3 if f.x < 0 else -1.3, 1.9, 2.4), Vector3(0, 2.0, f.z - 5.0), 50.0)
	await g.tween_pos(pv, Vector3(0, 1.9, f.z - 3.6), 1.6)
	await ui.say([
		["peeves", "Huuuuch! Ein NEUER! Mit MÜTZE! Wie heißt es denn, das Mützchen?"],
		["filch", "Filch. Argus Filch. Und wer sind … was sind SIE?"],
		["peeves", "Filch? FILCH! Reimt sich auf Knilch! Reimt sich auf Milch! Oh, das wird WUNDERBAR!"],
		["pringle", "Das ist Peeves. Den kriegst du nicht raus. Ich hab's mit Weihwasser, Knoblauch und einem Anwalt versucht."],
		["peeves", "Und weißt du, was Peevesy am liebsten macht, Milchi-Filchi? Peevesy hat heute GEBURTSTAG! Und da pustet man …"],
		["filch", "NEIN."], ["peeves", "… KERZEN aus!"]])
	g.cine_end()
	g.set_camera_behind(g.filch)
	g.control_lock = false
	ui.tip("Peeves pustet die Fackeln wieder aus! Wenn er vor einer schwebt und [b]Luft holt[/b], lauf hin und drück [b]E[/b]: Mopp schwingen. Dreimal reicht.", 9.0)
	var st := { "treffer": 0, "ph": "flug", "t": 0.0, "ziel": -1 }
	var schlag := _it({ "pos": func(): return Vector3(pv.global_position.x, g.filch.global_position.y, pv.global_position.z) if is_instance_valid(pv) else Vector3(0, -999, 0), "r": 2.5, "immer": true, "rang": -3.0, "label": "Gertrud schwingen!",
		"cond": func(): return st.ph in ["luft", "lacht"], "on_done": func(): _treffer(st) })
	while st.treffer < 3:
		var dt := await _bild()
		if dt == 0.0:
			continue
		_tafel("Verjag [b]Peeves[/b] mit dem Mopp [b](%d/3)[/b]\nFackeln an: %d/%d" % [st.treffer, _brennen(), DUNKEL])
		st.t += dt
		match st.ph:
			"flug":
				if st.ziel < 0 or not _an(st.ziel):
					st.ziel = _naechste_fackel()
				if st.ziel < 0:
					var m := Vector3(0, 1.75, clampf(g.filch.global_position.z - 4.0, -46.0, -26.0))
					pv.global_position = pv.global_position.move_toward(m, dt * 6.0)
					if pv.global_position.distance_to(m) < 0.1:
						st.ph = "lacht"; st.t = 0.0
						g.audio.play("cackle", -4.0)
						g.bubble(pv, "ALLE aus! Happy Birthday to MIIII!", 3.0, 1.7)
				else:
					var tp: Vector3 = castle.torches[st.ziel].pos
					var z := Vector3(signf(tp.x) * 2.3, 1.8, tp.z)
					pv.global_position = pv.global_position.move_toward(z, dt * (4.4 + st.treffer * 0.8))
					if pv.global_position.distance_to(z) < 0.1:
						st.ph = "luft"; st.t = 0.0
						g.bubble(pv, ["Hhhhhhhhh …", "Tief … eeeiiin …", "Hhhhfff …"].pick_random(), 1.8, 1.7)
			"luft":
				pv.scale = Vector3.ONE * (1.3 + 0.22 * minf(1.0, st.t / 2.4))
				if st.t > 2.7 - st.treffer * 0.25:
					_fackel(st.ziel, false)
					ausgepustet += 1
					pv.scale = Vector3.ONE * 1.3
					g.audio.play("whoosh", -2.0, 0.8)
					g.bubble(pv, ["PFFFFFT!", "Und AUS!", "Ups! Dunkel!"].pick_random(), 1.4, 1.7)
					st.ph = "flug"; st.ziel = -1
			"lacht":
				if st.t > 4.0:           # aus Mitleid zündet er selbst wieder eine an
					st.t = 0.0
					_fackel(randi() % DUNKEL, true)
					st.ph = "flug"; st.ziel = -1
			"weg":
				if st.t > 0.9:
					st.ph = "flug"; st.ziel = -1
	_ab(schlag)
	var alt := pv
	pv = null
	alt.scale = Vector3.ONE * 1.3
	await g.say([
		["peeves", "Aua! AUA! Mit NASSEM Mopp! Der Alte hat nie getroffen!"],
		["filch", "Raus. AUS. MEINEM. KORRIDOR."],
		["peeves", "SEINEM Korridor, sagt er! Eine Stunde da, und schon SEINER! Bis morgen, Filchi! Und übermorgen! Und die nächsten FÜNFUNDZWANZIG JAHRE!"],
		["filch", "Das war ein Witz. Das mit den Jahren. … Oder?"]])
	g.audio.play("cackle")
	var tw := alt.create_tween()
	tw.tween_property(alt, "global_position", Vector3(0, 3.4, -14.0), 2.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(alt.queue_free)

func _naechste_fackel() -> int:
	var best := -1
	var bd := 1e9
	for i in DUNKEL:
		if _an(i):
			var d: float = castle.torches[i].pos.distance_to(pv.global_position) - 0.6 * castle.torches[i].pos.distance_to(g.filch.global_position) + randf() * 3.0
			if d < bd:
				bd = d
				best = i
	return best

func _treffer(st: Dictionary) -> void:
	st.treffer += 1
	st.ph = "weg"
	st.t = 0.0
	g.dauerwischen = true
	g.get_tree().create_timer(0.45).timeout.connect(func(): g.dauerwischen = false)
	g.audio.play("splat", 0.0, 0.9)
	g.cam_shake = 0.25
	pv.scale = Vector3.ONE * 1.3
	g.bubble(pv, ["BÄH! Nass!", "Nicht in den MUND!", "Ich sag's dem BARON!"][st.treffer - 1], 1.8, 1.7)
	var p := pv.global_position
	var tw := pv.create_tween()
	tw.tween_property(pv, "global_position", Vector3(-p.x * 0.3, 3.3, clampf(p.z + (7.0 if p.z < -36.0 else -7.0), -48.0, -25.0)), 0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

# ---------------------------------------------------------------- Die Frage nach dem Zauberstab
func _frage() -> void:
	zustand = "frage"
	_tafel("")
	g.control_lock = true
	pr.path = []
	var f: Vector3 = g.filch.global_position
	f.z = clampf(f.z, -50.0, -26.0)
	g.place_actor(g.filch, Vector3(-0.8, 0, f.z), PI / 2)
	pr.global_position = Vector3(0.9, 0, f.z)
	pr.face_point(g.filch.global_position)
	g.cine_begin()
	g.cine_shot(Vector3(0.1, 1.75, f.z + 3.0), Vector3(0.05, 1.45, f.z), 44.0)
	await g.ui.say([
		["pringle", "Streichhölzer. Mopp. Kein einziger Zauberspruch. Den ganzen Abend."],
		["pringle", "Wo ist dein Zauberstab, Junge?"]])
	g.cine_shot(Vector3(0.75, 1.72, f.z + 0.45), Vector3(-0.8, 1.58, f.z), 34.0)
	var c: int = await g.choose("Wo ist dein Zauberstab?", ["„Zu Hause vergessen.“", "„Ich brauche keinen.“", "„Ich hatte nie einen.“"], "Pringle fragt nicht böse. Er fragt nur sehr leise.", false)
	g.control_lock = true
	ehrlich = c == 2
	if c == 0:
		await g.ui.say([["filch", "Den hab ich … zu Hause. Vergessen. Auf dem Klavier."], ["pringle", "Du hast ein Klavier?"], ["filch", "… Nein."], ["pringle", "Hm."]])
	elif c == 1:
		await g.ui.say([["filch", "Ich brauche keinen. Ich hab Gertrud."], ["pringle", "Das ist die beste schlechte Ausrede seit einunddreißig Jahren."]])
	else:
		await g.ui.say([["filch", "Ich hatte nie einen. Es kam kein Brief. Ich hab gewartet. Es kam keiner."], ["erzaehler", "Es ist still im Korridor. Nur die Fackeln knistern. Alle sechs."]])
	g.cine_shot(Vector3(-0.7, 1.72, f.z + 0.5), Vector3(0.9, 1.62, f.z), 34.0)
	await g.ui.say([
		["pringle", "Weißt du, was ich mit meinem Stab die letzten einunddreißig Jahre gemacht hab? Abkürzungen."],
		["pringle", "Ein Wink, sauber. Und am nächsten Tag weißt du nicht mehr, wo die Ecken sind. DU weißt jetzt, wo die Ecken sind."],
		["filch", "Es sind sehr viele Ecken."], ["pringle", "Hundertzweiundvierzig Treppen. Von den Ecken fang ich gar nicht an."]])
	g.audio.play("donner0", -2.0)
	g.cam_shake = 0.2
	await g.ui.say([["erzaehler", "Es donnert. Vorn am Tor fällt ein Koffer um."], ["filch", "… Mein PULLOVER!"]])
	g.cine_end()
	g.control_lock = false

# ---------------------------------------------------------------- 3: Mrs. Norris ist ausgebüxt
func _ausgebuext() -> void:
	var ui: GameUI = g.ui
	zustand = "koffer"
	if is_instance_valid(koffer):
		koffer.rotation = Vector3(0, 0.9, PI / 2)
		koffer.global_position = Vector3(-2.5, 0.12, -22.2)
	var st := { "da": false, "satt": 0, "ort": 0 }
	var kp := Vector3(-2.5, 0, -22.2)
	_tafel("Sieh nach dem [b]Koffer[/b] am Tor!")
	var mk = g.add_marker(kp, 1.6)
	_it({ "pos": kp, "r": 1.8, "label": "Koffer untersuchen", "on_done": func(): st.da = true })
	while not st.da:
		await _bild()
	g.remove_marker(mk)
	its.clear()
	pr.global_position = Vector3(1.4, 0, -27.0)
	pr.set_map("Apollyon Pringle", true)
	g._set_sky("night")
	g.dark_level = true
	g.filch.set_lantern_mode(0)
	await g.say([["filch", "Leer. Nur noch Haare. Und ein halbes Heringsbrot."], ["filch", "Sie ist raus. In DEN Regen. Sie hat Angst vor Donner. Sie hat Angst vor BUTTER."],
		["filch", "Mrs. Norris? … MRS. NORRIS!"], ["norris", "*sehr weit weg* miu."]])
	_katze_weg(false)
	g.cat_pinned = true
	g.cat_frei = true
	g.no_switch = true
	var karton := HdProps.make("Karton_Decke", KARTON, -0.5)
	g.lnode(karton)
	var tx := Label3D.new()
	tx.text = "ZU VERSCHENKEN"
	tx.font = load("res://fonts/Caveat-Bold.woff")
	tx.font_size = 40
	tx.pixel_size = 0.0011
	tx.modulate = Color(0.12, 0.08, 0.05)
	tx.outline_size = 0
	karton.add_child(tx)
	tx.position = Vector3(0, 0.12, 0.176)
	g.place_actor(g.cat, VERSTECK[0], 0.4)
	_atmen_licht()
	ui.tip("Mrs. Norris hat Angst. [b]Schleich[/b] dich mit [b]C[/b] an und halt ihr das [b]Heringsbrot[/b] hin. Wer rennt, verscheucht sie.", 9.0)
	var fut := _it({ "pos": func(): return g.cat.global_position, "r": 1.9, "hold": 1.4, "sound": "schnurren", "immer": true, "label": "Heringsbrot hinhalten", "cond": func(): return not laeuft and g.filch.sneaking,
		"on_done": func():
			st.satt += 1 })
	var gesehen := 0
	while st.satt < 3:
		var dt := await _bild()
		if dt == 0.0:
			continue
		_tafel("Fang [b]Mrs. Norris[/b] wieder ein  %s\n[font_size=16]Sie hat jetzt %s.[/font_size]" % ["●".repeat(st.satt) + "○".repeat(3 - st.satt), ["große Angst", "Angst und Hunger", "vor allem Hunger"][mini(st.satt, 2)]])
		if laeuft:
			continue
		var d := Vector2(g.cat.global_position.x - g.filch.global_position.x, g.cat.global_position.z - g.filch.global_position.z).length()
		if d < 9.0:
			_dreh(g.cat, g.filch.global_position, dt)
		if st.satt > gesehen:
			gesehen = st.satt
			if gesehen < 3:
				g.audio.play("meow", -4.0, 1.5)
				g.bubble(g.cat, ["*schnupper* … *HAPS*", "*HAPS* … Mrr?"][gesehen - 1], 2.2, 0.6)
				g.bubble(g.filch, ["Na also. Hering. Dein … nein, bleib DA!", "Einen noch. Ganz langsam. Ich bin's nur."][gesehen - 1], 2.8)
				await g.wait(0.9)
				g.audio.play("donner1", -4.0)
				_katze_rennt(VERSTECK[1] if gesehen == 1 else KARTON + Vector3(-0.75, 0, 0.45))
		elif d < (5.2 if not g.filch.sneaking else (1.2 if g.filch.speed > 0.4 else 0.0)) and g.filch.speed > 0.2:
			verscheucht += 1
			g.audio.play("meow", -4.0, 1.8)
			g.bubble(g.cat, ["*FAUCH*", "MIAU?!", "*weg*"].pick_random(), 1.4, 0.6)
			if verscheucht in [1, 3]:
				g.bubble(g.filch, ["Zu schnell! Schleichen, Argus. SCHLEICHEN.", "Ich trampel wie Pringles Schwester."][0 if verscheucht == 1 else 1], 2.6)
			st.ort = (st.ort + 1) % VERSTECK.size()
			while VERSTECK[st.ort].distance_to(g.filch.global_position) < 8.0:
				st.ort = (st.ort + 1) % VERSTECK.size()
			_katze_rennt(VERSTECK[st.ort])
	_ab(fut)
	g.cat_frei = false

# schwacher Schein an der Katze, damit man sie im nächtlichen Regen findet
func _atmen_licht() -> void:
	if g.cat.has_node("Schein"):
		return
	var l := OmniLight3D.new()
	l.name = "Schein"
	l.light_color = Color(1.0, 0.82, 0.5)
	l.light_energy = 0.7
	l.omni_range = 2.4
	g.cat.add_child(l)
	l.position = Vector3(0, 0.9, 0)

func _dreh(a: Actor, zu: Vector3, dt: float) -> void:
	var v := zu - a.global_position
	a.yaw = lerp_angle(a.yaw, atan2(v.x, v.z), minf(1.0, dt * 6.0))

func _katze_rennt(ziel: Vector3) -> void:
	laeuft = true
	var a: Actor = g.cat
	var weg: Array = castle.find_path(a.global_position, ziel, 0.2)
	if weg.is_empty():
		weg = [ziel]
	var zeit := 0.0
	while not weg.is_empty() and zeit < 9.0:
		var dt := await _bild()
		if dt == 0.0:
			a.input_dir = Vector3.ZERO
			continue
		zeit += dt
		var d := Vector3(weg[0].x - a.global_position.x, 0, weg[0].z - a.global_position.z)
		if d.length() < 0.3:
			weg.pop_front()
			continue
		a.want_run = true
		a.input_dir = d.normalized()
	a.input_dir = Vector3.ZERO
	a.want_run = false
	if Vector2(a.global_position.x - ziel.x, a.global_position.z - ziel.z).length() > 1.2:
		g.place_actor(a, ziel + Vector3.UP * 0.05, a.yaw)
	laeuft = false

func _kollegin() -> void:
	var ui: GameUI = g.ui
	zustand = "kollegin"
	_tafel("")
	g.control_lock = true
	var c := KARTON
	g.place_actor(g.cat, c + Vector3(-0.75, 0.05, 0.45), -0.9)
	g.place_actor(g.filch, c + Vector3(-1.95, 0, 0.95), 1.9)
	g.filch.rig.crouch = 1.0
	g.cine_begin()
	g.cine_shot(c + Vector3(0.6, 0.55, 2.1), c + Vector3(-1.1, 0.6, 0.6), 44.0)
	g.audio.play("schnurren", 0.0)
	await ui.say([
		["filch", "So. Das war der Hering. Mehr hab ich nicht."],
		["norris", "Mrrrrr."],
		["filch", "Der Donner tut nichts. Der macht nur Krach. Wie Peeves. Wie … alle hier."],
		["filch", "Du kannst weglaufen, wenn du willst. Alle laufen weg. Ich mein ja nur. Ich lauf nicht."],
		["erzaehler", "Mrs. Norris denkt darüber nach. Dann setzt sie sich auf seinen Fuß. Dort sitzt sie, streng genommen, bis heute."]])
	pr.global_position = c + Vector3(-3.6, 0, 3.4)
	pr.face_point(g.filch.global_position)
	g.cine_shot(c + Vector3(0.4, 1.7, -0.9), c + Vector3(-2.7, 1.3, 2.2), 46.0)
	await ui.say([
		["pringle", "FILCH! Ist das eine KATZE?!"], ["filch", "Das ist … eine Kollegin."],
		["pringle", "Haustiere sind dem Personal VERBOTEN. Paragraph neun."], ["filch", "Sie ist kein Haustier. Sie ist Mrs. Norris."],
		["pringle", "MRS.? Und wo ist MR. Norris?"], ["filch", "Das war ein Hamster. Sie redet nicht gern darüber."],
		["pringle", "…"], ["norris", "Miau."],
		["pringle", "Kann sie Nachtschicht?"], ["filch", "Sie kann NUR Nachtschicht."], ["pringle", "Hm. Dann hab ich nichts gesehen. Meine Augen sind auch schon in Rente."]])
	await ui.fade(1.0, 0.5)
	g.filch.rig.crouch = 0.0
	g.cine_end()

# ---------------------------------------------------------------- 4: Vier Jungs im Regen
func _nachtrunde() -> void:
	var ui: GameUI = g.ui
	zustand = "nacht"
	g.control_lock = true
	g.place_actor(g.filch, Vector3(-1.0, 0, -23.5), 0.0)
	g.place_actor(g.cat, Vector3(-1.8, 0, -23.9), 0.0)
	g.set_camera_behind(g.filch)
	pr.path = []
	pr.global_position = Vector3(1.0, 0, -24.2)
	pr.face_point(g.filch.global_position)
	await ui.show_card("Halb zwölf", "Die Nachtrunde", "Pringle geht ins Bett. Filch geht raus.", 2.4)
	ui.fade(0.0, 0.6)
	await ui.say([["pringle", "Nachtrunde machst du allein. Wer nach zehn draußen ist, kommt ins Heft. Ausreden kommen auch ins Heft."],
		["filch", "Und wenn sie weglaufen?"], ["pringle", "Dann läufst DU. Ich hab dafür einen Stock. Den hab ich NACHGEWORFEN."],
		["pringle", "Und pass auf die vier auf. Gryffindor, drittes Jahr. Potter, Black, Lupin, Pettigrew. Einzeln sind sie Kinder. Zu viert sind sie WETTER."]])
	pr.go([Vector3(0.5, 0, -40.0), Vector3(0, 0, -58.5)], 1.3)
	_katze_weg(false)
	g.control_lock = false
	_bande_hin(0)
	var st := { "ort": 0, "f": 0.0, "ablenk": 0.0, "flucht": false, "t": 0.0, "hat": false, "spruch": 0 }
	ui.tip("Einer der vier steht immer Schmiere. Wechsle mit [b]Q[/b] zu [b]Mrs. Norris[/b]: Vor einem Kätzchen hat keiner Angst. [b]Miauen[/b] lenkt sie ab – dann mit Filch zugreifen!", 12.0)
	var miau := _it({ "pos": func(): return _mitte(), "r": 3.2, "who": "cat", "immer": true, "label": "Niedlich miauen", "cond": func(): return not st.flucht and st.ablenk <= 0.0, "on_done": func():
			st.ablenk = 15.0
			g.cat_pinned = true
			g.audio.play("meow", 0.0, 1.35)
			jungs.sirius.say_bubble(["Och, guck mal! Ein Kätzchen!", "Schon WIEDER das Kätzchen!"][mini(entwischt, 1)], 2.6)
			g.get_tree().create_timer(2.0).timeout.connect(func():
				if is_instance_valid(jungs.get("remus")):
					jungs.remus.say_bubble("Es guckt mich so komisch an.", 2.6))
			ui.toast("Alle vier gucken auf die Katze. [b]Jetzt Filch! (Q)[/b]", 2.6) })
	var hab := _it({ "pos": func(): return _mitte(), "r": 2.7, "immer": true, "label": "ERWISCHT!", "cond": func(): return not st.flucht, "on_done": func(): st.hat = true })
	while not st.hat:
		var dt := await _bild()
		if dt == 0.0:
			continue
		st.t += dt
		_tafel("Erwische die [b]vier Jungs[/b] im Hof%s" % ("\n[color=#4f7d3a]Abgelenkt: %d s[/color]" % int(ceil(st.ablenk)) if st.ablenk > 0.0 else ""))
		if st.ablenk > 0.0:
			st.ablenk -= dt
			for j in jungs.values():
				j.face_point(g.cat.global_position)
			if st.ablenk <= 0.0:
				g.cat_pinned = false
				jungs.peter.say_bubble("Los, weiter. Ich halt wieder Ausschau.", 2.2)
		if st.flucht:
			if JUNGS.all(func(n): return jungs[n].arrived()):
				st.flucht = false
				_bande_stellen(st.ort)
			continue
		if st.ablenk <= 0.0:              # Peter dreht sich hin und her
			var m: Vector3 = BANDE[st.ort]
			jungs.peter.face(atan2(-m.x, -14.0 - m.z) + sin(st.t * 0.62) * 1.5)
			st.spruch += dt
			if st.spruch > 7.0:
				st.spruch = 0.0
				var w: Array = [["james", "Der Neue? Der hat eine MÜTZE. Wie schlimm kann der sein."], ["sirius", "Pringle hört nichts mehr. Das wird unser Jahr."], ["peter", "Ich seh nichts. Es ist dunkel. Zählt das?"], ["remus", "Wir könnten auch einfach schlafen."]].pick_random()
				jungs[w[0]].say_bubble(w[1], 3.0)
		var sicht: bool = _gesehen() and st.ablenk <= 0.0
		st.f = clampf(st.f + (dt / 0.9 if sicht else -dt * 0.8), 0.0, 1.0)
		ui.detect(g.screen_pos(jungs.peter.global_position + Vector3.UP * 1.9) if st.f > 0.02 else null, st.f)
		if st.f >= 1.0:
			st.f = 0.0
			ui.detect(null)
			entwischt += 1
			st.flucht = true
			st.ort = (st.ort + 1) % BANDE.size()
			g.audio.play("alert", -4.0)
			jungs.peter.say_bubble(["Die MÜTZE! Die Mütze KOMMT!", "Er schon wieder! LAUFT!", "Der gibt ja NIE auf!"][mini(entwischt - 1, 2)], 2.2)
			_bande_rennt(st.ort)
	_ab(miau)
	_ab(hab)
	ui.detect(null)
	await _erwischt()

func _mitte() -> Vector3:
	var s := Vector3.ZERO
	for j in ["james", "sirius", "remus"]:
		if not is_instance_valid(jungs.get(j)):
			return Vector3(0, -999, 0)
		s += jungs[j].global_position
	return s / 3.0

func _bande_hin(o: int) -> void:
	for i in 4:
		if is_instance_valid(jungs.get(JUNGS[i])):
			jungs[JUNGS[i]].queue_free()
		var n: Npc = g.make_npc("p_" + JUNGS[i], BANDE[o] + PLATZ[i], 0.0)
		n.look_target = null
		n.set_map(["James Potter", "Sirius Black", "Remus Lupin", "Peter Pettigrew"][i], true)
		jungs[JUNGS[i]] = n
	_bande_stellen(o)

func _bande_stellen(o: int) -> void:
	for i in 3:
		jungs[JUNGS[i]].face_point(BANDE[o])
		jungs[JUNGS[i]].rig.crouch = 0.75
	jungs.peter.rig.crouch = 0.0

func _bande_rennt(o: int) -> void:
	for i in 4:
		var n: Npc = jungs[JUNGS[i]]
		n.rig.crouch = 0.0
		var ziel: Vector3 = BANDE[o] + PLATZ[i]
		var w: Array = castle.find_path(n.global_position, ziel, 0.28)
		n.go(w if not w.is_empty() else [ziel], 4.4 + 0.2 * (3 - i))

func _gesehen() -> bool:
	var f: Vector3 = g.filch.global_position
	var p: Vector3 = jungs.peter.global_position
	var v := Vector2(f.x - p.x, f.z - p.z)
	var weit := (10.0 if g.filch.lantern_mode == 0 else 7.0) * (0.6 if g.filch.sneaking else 1.0)
	if v.length() < 4.0 and not g.filch.sneaking and g.filch.speed > 3.0:
		return true                     # gehört
	if v.length() > weit or absf(wrapf(atan2(v.x, v.y) - jungs.peter.yaw, -PI, PI)) > 0.85:
		return false
	return castle.sight_clear(p + Vector3.UP * 1.35, f + Vector3.UP * 1.3)

func _erwischt() -> void:
	var ui: GameUI = g.ui
	zustand = "erwischt"
	_tafel("")
	g.control_lock = true
	g.active = g.filch
	g.ui.set_char(false)
	g.audio.play("success")
	await ui.fade(1.0, 0.3)
	var o := Vector3(0, 0, -13.5)
	g.place_actor(g.filch, o + Vector3(-1.5, 0, 0), PI / 2)
	g.place_actor(g.cat, o + Vector3(-1.2, 0, 0.9), PI / 2)
	g.cat_pinned = true
	for i in 4:
		var n: Npc = jungs[JUNGS[i]]
		n.path = []
		n.rig.crouch = 0.0
		n.global_position = o + [Vector3(0.7, 0, 0.55), Vector3(0.75, 0, -0.2), Vector3(1.35, 0, -0.75), Vector3(1.5, 0, 0.75)][i]
		n.look_target = g.filch
		n.face_point(g.filch.global_position)
	g.cine_begin()
	g.cine_shot(o + Vector3(-2.7, 1.9, 1.7), o + Vector3(0.7, 1.15, 0), 44.0)
	ui.fade(0.0, 0.3)
	await ui.say([
		["filch", "ERWISCHT! Alle vier! NAMEN!"], ["james", "Severus Snape."], ["sirius", "Auch Severus Snape."], ["peter", "Peter Petti— äh. Severus Snape."],
		["filch", "Drei Snapes. Und DU?"], ["remus", "Lupin, Sir. Remus. Tut mir leid, Sir."], ["sirius", "REMUS!"]])
	g.cine_shot(o + Vector3(1.9, 1.7, 1.5), o + Vector3(-1.4, 1.5, 0), 40.0)
	await ui.say([
		["filch", "Taschen LEER! Stinkbomben, neun Stück. Ein Frisbee, das BEISST. Und was ist das?"],
		["james", "Ein Socken, Sir. Für Notfälle."], ["filch", "Beschlagnahmt! ALLES beschlagnahmt! Auch der Notfall!"]])
	var c: int = await g.choose("Deine erste Strafe", ["Pokale putzen. Ohne Zauberei.", "„Ab ins Bett. Und Füße ABTRETEN!“", "Gertrud halten und darüber nachdenken"], "Die vier warten. Pringle würde den Stock nehmen. Du bist nicht Pringle.", false)
	g.control_lock = true
	g.cine_shot(o + Vector3(-2.4, 1.7, 1.4), o + Vector3(0.9, 1.2, 0), 40.0)
	await ui.say([
		[["sirius", "OHNE Zauberei? Wie soll das denn GEHEN?"], ["filch", "Mit den Händen. Da sind so FINGER dran."], ["james", "Das ist barbarisch."], ["filch", "Das ist SAMSTAG."]],
		[["remus", "Danke, Sir."], ["sirius", "War das alles? Der alte hätte den STOCK genommen."], ["filch", "Ich hab keinen Stock. … Noch nicht."]],
		[["peter", "Sie ist nass."], ["filch", "Sie heißt GERTRUD."], ["james", "Sir, der Mopp macht mir Angst."], ["filch", "Gut."]]][c])
	for i in 4:
		jungs[JUNGS[i]].look_target = null
		jungs[JUNGS[i]].go([Vector3(0.6 - i * 0.4, 0, -20.5), Vector3(0.9 - i * 0.6, 0, -34.0)], 1.35)
	var ka: Callable = func(): await g.cine_move(Vector3(0.4, 1.5, -26.5), Vector3(0.2, 1.25, -18.0), Vector3(1.9, 1.6, -29.5), Vector3(0.0, 1.2, -23.0), 7.0, 44.0, 42.0)
	ka.call()
	await g.cine_wait(2.4)
	await ui.say([
		["james", "Der ist SCHNELL. Wo kam der her?"], ["sirius", "Und das Katzenvieh war auch noch EINGEWEIHT."],
		["remus", "Man müsste immer wissen, wo er gerade ist."], ["peter", "Wie auf einer … Karte?"],
		["james", "…"], ["sirius", "…"], ["james", "Wurmschwanz. Das ist die beste Idee, die du JEMALS hattest."],
		["erzaehler", "Und so wurde Argus Filch an seinem ersten Arbeitstag, ohne es zu ahnen, der Grund für die Karte des Rumtreibers."]])
	await ui.fade(1.0, 0.5)
	for n in jungs.values():
		if is_instance_valid(n):
			n.queue_free()
	jungs.clear()
	g.cine_end()

# ---------------------------------------------------------------- 5: Die Schublade
func _schublade() -> void:
	var ui: GameUI = g.ui
	zustand = "schublade"
	g.control_lock = true
	if is_instance_valid(pr):
		pr.queue_free()
	g.filch.set_lantern_mode(1)
	g.place_actor(g.filch, Vector3(0, Y0, -60.6), PI)
	g.place_actor(g.cat, Vector3(0.8, Y0, -60.5), PI)
	g.cat_pinned = false
	annex._update_zone()
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	ui.show_hud(true)
	await g.wait(0.3)
	ui.fade(0.0, 0.6)
	g.control_lock = false
	g.bubble(g.filch, "Ein Büro. Mit einer TÜR. Und sie geht ZU.", 3.0)
	_tafel("Räum das beschlagnahmte [b]Zeug[/b] in den Aktenschrank.")
	var p := Vector3(-2.75, Y0, -63.8)
	var st := { "da": false }
	var mk = g.add_marker(p, 2.0)
	_it({ "pos": p, "r": 1.7, "hold": 1.6, "anim": "tinker", "sound": "paper", "label": "Schublade beschriften", "on_done": func(): st.da = true })
	while not st.da:
		await _bild()
	g.remove_marker(mk)
	its.clear()
	for s in schild:
		if s.global_position.x < -2.0:
			s.visible = true
	g.audio.play("stempel")
	await g.say([["filch", "„Konfisziert. Hochgefährlich.“ … Sieht gut aus. Sieht nach was aus."], ["filch", "Neun Stinkbomben, ein Frisbee, ein Socken. Tag eins. Die Schublade ist VOLL."], ["filch", "Ich brauch mehr Schubladen."]])

# ---------------------------------------------------------------- 6: Der Vertrag
func _vertrag() -> void:
	var ui: GameUI = g.ui
	zustand = "vertrag"
	_tafel("")
	g.control_lock = true
	await ui.fade(1.0, 0.4)
	g.place_actor(g.filch, Vector3(-0.7, Y0, -62.4), PI)
	g.place_actor(g.cat, Vector3(0.75, Y0, -62.6), PI)
	g.cat_pinned = true
	var dd: Npc = npc("g_dumbledore", Vector3(0.2, Y0, -65.3), 0.0)
	dd.face_point(g.filch.global_position)
	if is_instance_valid(annex.letter):
		annex.letter.visible = false
	var vt := HdProps.make("Vertrag", Vector3(-0.5, Y0 + 0.824, -63.75), 0.1)
	g.lnode(vt)
	g.cine_begin()
	g.cine_shot(Vector3(-2.5, Y0 + 1.7, -61.6), Vector3(-0.1, Y0 + 1.45, -64.6), 46.0)
	ui.fade(0.0, 0.6)
	await ui.say([
		["dumbledore", "Guten Morgen, Argus. Es ist fünf Uhr. Ich komme wegen des Vertrags."],
		["filch", "Ich hab Dreck übersehen. Hinter der dritten Rüstung. Ich geh sofort—"],
		["dumbledore", "Apollyon ist schon abgereist. Er hat mir einen Zettel hingelegt. Er hat noch nie einen Zettel geschrieben."],
		["brief", "„Der Neue hat keine Magie im Leib." + (" Er hat es mir selbst gesagt. Das traut sich sonst keiner." if ehrlich else " Er glaubt, ich hab's nicht gemerkt.") + " Behalten. – A. P.  PS: Die Katze auch.“"]])
	g.cine_shot(Vector3(0.5, Y0 + 1.68, -64.5), Vector3(-0.7, Y0 + 1.56, -62.4), 34.0)
	await ui.say([["filch", "… Dann wissen Sie es also."], ["dumbledore", "Ich wusste es schon, als Sie „Ich kann putzen“ geschrieben haben."], ["filch", "Und das stört Sie nicht? In einer ZAUBERSCHULE?"]])
	g.cine_shot(Vector3(-0.95, Y0 + 1.6, -63.0), Vector3(0.2, Y0 + 1.66, -65.3), 34.0)
	await ui.say([
		["dumbledore", "Zaubern kann hier jeder, Argus. Tausend Leute, die mit einem Wink verschwinden können."],
		["dumbledore", "Was uns fehlt, ist jemand, der BLEIBT."]])
	g.cine_shot(Vector3(0.2, Y0 + 1.35, -62.9), Vector3(-0.55, Y0 + 0.8, -63.8), 40.0)
	await g.choose("Der Vertrag", ["Unterschreiben", "Erst das Kleingedruckte lesen"], "[b]Hausmeister von Hogwarts.[/b]\nLohn: wenig. Urlaub: nein. Ende: offen.\n[font_size=16]Kleingedrucktes: „Zitronendrops werden vom Lohn abgezogen.“[/font_size]", false)
	g.control_lock = true
	g.audio.play("ink")
	await ui.say([["filch", "Argus … Filch. So. Mit Tinte."], ["dumbledore", "Willkommen in Hogwarts."], ["norris", "Miau!"], ["dumbledore", "Verzeihung. Willkommen in Hogwarts, Sie BEIDE."]])
	for s in schild:
		s.visible = true
	await ui.fade(1.0, 0.8)
	dd.queue_free()
	vt.queue_free()
	if is_instance_valid(annex.letter):
		annex.letter.visible = true
	# ein Vierteljahrhundert später: derselbe Schreibtisch
	g.filch.visible = false
	g.cat.visible = false
	var alt: Npc = g.make_npc("filch", Vector3(-0.7, Y0, -62.4), PI, "adult")
	alt.set_solid(false)
	var kz := HD.norris()
	g.lnode(kz)
	kz.global_position = Vector3(0.25, Y0, -62.3)
	kz.rotation.y = PI + 0.5
	await ui.show_card("Fünfundzwanzig Jahre später", "Fünf Uhr früh", "Derselbe Mopp.", 3.0)
	g.cine_shot(Vector3(1.6, Y0 + 1.5, -65.2), Vector3(-0.5, Y0 + 1.1, -62.4), 42.0)
	ui.fade(0.0, 1.0)
	g.audio.play("schnurren", -4.0)
	await ui.say([["filch_alt", "Weißt du noch, meine Süße? Die erste Nacht? EINE Schicht, haben sie gesagt."], ["norris", "Mrrrr."],
		["filch_alt", "Der Schlüssel, der nirgends passt, den hab ich immer noch."], ["filch_alt", "Komm. Da draußen ist es schon wieder dreckig."]])
	await ui.fade(1.0, 1.0)
	alt.queue_free()
	kz.queue_free()
	g.filch.visible = true
	g.cat.visible = true
	g.cine_end()
	g.control_lock = true

static func note(p: int) -> String:
	return "Unbefristet. Mit Katze." if p >= 90 else ("Brauchbar. Und das sag ich NIE." if p >= 75 else ("Wird schon. Einunddreißig Jahre, dann sitzt es." if p >= 55 else "Gertrud hat einen guten Eindruck gemacht."))

func _zeugnis() -> void:
	var ui: GameUI = g.ui
	zustand = "zeugnis"
	ui.show_hud(false)
	var p := clampi(100 - verscheucht * 4 - entwischt * 7 - maxi(0, ausgepustet - 2) * 3 - maxi(0, int((uhr - 780.0) / 20.0)), 0, 100)
	g.erfolge.gib("ersttag", true)
	var pd: Dictionary = g._progress()
	var best := maxi(p, int(pd.get("erstertag", 0)))
	pd["erstertag"] = best
	g._store_progress(pd)
	Tagesheft.melden(g, "erstertag", p)
	if g.dev_mode != "":
		print("DEV: Erster Tag %d Punkte, verscheucht %d, ausgepustet %d, entwischt %d, %d s" % [p, verscheucht, ausgepustet, entwischt, int(uhr)])
	var info := "Dauer der Schicht: %d:%02d Minuten\nMrs. Norris verscheucht: %d×   ·   Fackeln ausgepustet: %d×\nDie vier entwischt: %d×\n\nPringles Urteil: [b]„%s“[/b]\nBeste Schicht bisher: %d von 100" % [int(uhr) / 60, int(uhr) % 60, verscheucht, ausgepustet, entwischt, note(p), best]
	var c: int = await g.choose("Probeschicht bestanden: %d von 100" % p, ["Noch einmal von vorn", "Hauptmenü"], info, false)
	g.control_lock = true
	if is_instance_valid(koffer):
		koffer.queue_free()
	for n in g.level_root.find_children("Karton_Decke*", "", true, false):
		n.queue_free()
	if c == 1:
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
