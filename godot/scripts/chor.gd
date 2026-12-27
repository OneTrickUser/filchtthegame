# Der Rüstungschor: Im Korridor singen vier verhexte Rüstungen, und nur einer hat sie je geölt. Also dirigiert Filch.
# Rhythmusspiel: Noten laufen über vier Linien (eine je Rüstung); im richtigen Moment einsetzen lassen. Stimmen: tools/make_chor.py.
class_name Chor
extends Node3D

const PULT := Vector3(2.55, 0, -57.6)                       # hier steht das Notenpult im Alltag
const PLATZ := [Vector3(-2.45, 0.02, -58.7), Vector3(-0.85, 0.02, -59.2), Vector3(0.85, 0.02, -59.2), Vector3(2.45, 0.02, -58.7)]
const FILCH := Vector3(0, 0.17, -55.4)
const NAMEN := ["Sir Dröhn (Bass)", "Sir Klapp (Tenor)", "Dame Scharnier (Alt)", "Sir Quietsch (Sopran)"]
const FARBE := [Color(0.20, 0.33, 0.58), Color(0.20, 0.48, 0.26), Color(0.78, 0.50, 0.10), Color(0.62, 0.13, 0.12)]
const GRUND := [62, 66, 70, 74]                             # Tonhöhe der vier Klangdateien
const VORLAUF := 2.5                                        # Sekunden, die eine Note sichtbar heranläuft
const AKTION := ["move_b", "move_r", "move_l", "move_f"]    # tief … hoch
# Lied: Takt = Schläge je Minute; Zeilen = [Text, [Ton, Länge, …], [Akkordgrundton(+ "m"), …] je Taktgruppe]
const LIEDER := [
	{ "name": "Stille Wacht", "bpm": 92.0, "gruppe": 3, "satz": "Langsam, feierlich, kaum Rost. Zum Warmwerden.", "zeilen": [
		["Stille Nacht, keiner lacht,", [67, 1.5, 69, .5, 67, 1, 64, 3, 67, 1.5, 69, .5, 67, 1, 64, 3], ["C", "C", "C", "C"]],
		["alles pennt, Filch hält Wacht.", [74, 2, 74, 1, 71, 3, 72, 2, 72, 1, 67, 3], ["G", "G", "C", "C"]],
		["Nur der Peeves schmeißt noch Krüge herum,", [69, 2, 69, 1, 72, 1.5, 71, .5, 69, 1, 67, 1.5, 69, .5, 67, 1, 64, 3], ["F", "F", "C", "C"]],
		["Mrs. Norris nimmt es ihm krumm.", [69, 2, 69, 1, 72, 1.5, 71, .5, 69, 1, 67, 1.5, 69, .5, 67, 1, 64, 3], ["F", "F", "C", "C"]],
		["Schlaft, sonst gibt's Eimer und Lappen!", [74, 2, 74, 1, 77, 1.5, 74, .5, 71, 1, 72, 3, 76, 3], ["G", "G", "C", "C"]],
		["Schlaft, sonst putzt ihr allein.", [72, 1.5, 67, .5, 64, 1, 67, 1.5, 65, .5, 62, 1, 60, 3, 0, 3], ["C", "G", "C", "C"]]] },
	{ "name": "O Besenstiel", "bpm": 104.0, "gruppe": 3, "satz": "Etwas flotter. Im Dreivierteltakt. Das Knie weiß Bescheid.", "auftakt": 1.0, "zeilen": [
		["O Besenstiel, o Besenstiel,", [60, 1, 65, 1.5, 65, .5, 65, 1, 67, 1, 69, 1.5, 69, .5, 69, 2], ["F", "F", "F"]],
		["wie staubig sind die Ecken!", [69, .5, 67, .5, 69, 1, 70, 1, 64, 1, 67, 1, 65, 2], ["C", "C", "F"]],
		["O Besenstiel, o Besenstiel,", [60, 1, 65, 1.5, 65, .5, 65, 1, 67, 1, 69, 1.5, 69, .5, 69, 2], ["F", "F", "F"]],
		["wie staubig sind die Ecken!", [69, .5, 67, .5, 69, 1, 70, 1, 64, 1, 67, 1, 65, 2], ["C", "C", "F"]],
		["Du fegst nicht nur zur Sommerzeit,", [72, .5, 72, .5, 69, 1, 74, 1.5, 72, .5, 72, 1, 70, 1, 70, 2], ["F", "Bb", "Gm"]],
		["nein, auch im Winter, wenn es schneit.", [70, .5, 70, .5, 67, 1, 72, 1.5, 70, .5, 70, 1, 69, 1, 69, 2], ["C", "C", "F"]],
		["O Besenstiel, o Besenstiel,", [60, 1, 65, 1.5, 65, .5, 65, 1, 67, 1, 69, 1.5, 69, .5, 69, 2], ["F", "F", "F"]],
		["ich hol dich aus Verstecken!", [69, .5, 67, .5, 69, 1, 70, 1, 64, 1, 67, 1, 65, 3], ["C", "C", "F"]]] },
	{ "name": "Ode an die Seife", "bpm": 126.0, "gruppe": 4, "satz": "Herr Beethoven war auch schwerhörig. Am Zeilenende singen ZWEI zugleich.", "zwei": true, "zeilen": [
		["Seife, schöner Seifenblasen,", [69, 1, 69, 1, 70, 1, 72, 1, 72, 1, 70, 1, 69, 1, 67, 1], ["F", "C"]],
		["glitschig liegst du auf dem Gang.", [65, 1, 65, 1, 67, 1, 69, 1, 69, 1.5, 67, .5, 67, 2], ["F", "C"]],
		["Einer rutscht auf seiner Nasen", [69, 1, 69, 1, 70, 1, 72, 1, 72, 1, 70, 1, 69, 1, 67, 1], ["F", "C"]],
		["acht, neun Meter weit entlang.", [65, 1, 65, 1, 67, 1, 69, 1, 67, 1.5, 65, .5, 65, 2], ["F", "F"]],
		["Deine Flecken wisch ich wieder,", [67, 1, 67, 1, 69, 1, 65, 1, 67, 1, 69, .5, 70, .5, 69, 1, 65, 1], ["C", "C"]],
		["was der Stiefel frech verschmiert.", [67, 1, 69, .5, 70, .5, 69, 1, 67, 1, 65, 1, 67, 1, 60, 2], ["C", "C"]],
		["Alle Schüler knien nieder,", [69, 1, 69, 1, 70, 1, 72, 1, 72, 1, 70, 1, 69, 1, 67, 1], ["F", "C"]],
		["wo mein strenger Mopp regiert!", [65, 1, 65, 1, 67, 1, 69, 1, 67, 1.5, 65, .5, 65, 2], ["F", "F"]]] },
	{ "name": "Das Mopplied", "bpm": 138.0, "gruppe": 4, "satz": "Worte und Weise: A. Filch. Achtung, Peeves schmuggelt GRÜNE Noten hinein. Finger weg davon!", "zwei": true, "peeves": true, "zeilen": [
		["Morgens früh um halber sechs", [62, 1, 65, 1, 69, 1, 69, 1, 70, 1, 67, 1, 69, 2], ["Dm", "Gm"]],
		["steht der Boden voller Klecks!", [67, 1, 69, 1, 70, 1, 67, 1, 69, 1, 65, 1, 64, 2], ["Gm", "A"]],
		["Eimer her und Mopp hinein,", [62, 1, 65, 1, 69, 1, 69, 1, 70, 1, 72, 1, 74, 2], ["Dm", "Bb"]],
		["so wird Hogwarts wieder rein!", [72, 1, 70, 1, 69, 1, 67, 1, 69, 1, 64, 1, 62, 2], ["C", "Dm"]],
		["Hei-ho, der Mopp, der Mopp!", [74, 2, 69, 1, 70, 1, 72, 1, 70, 1, 69, 2], ["Dm", "F"]],
		["Links und rechts und dann hopp-hopp!", [65, .5, 67, .5, 69, 1, 67, 1, 65, 1, 64, 1, 65, 1, 64, 2], ["Dm", "A"]],
		["Hei-ho! Wer nicht pariert,", [74, 2, 69, 1, 70, 1, 72, 1, 70, 1, 69, 2], ["Dm", "F"]],
		["der wird heute mitpoliert!", [67, 1, 65, 1, 64, 1, 65, 1, 67, 1, 64, 1, 62, 2], ["A", "Dm"]]] },
]
const AKKORD := { "C": [48, 0], "G": [43, 0], "F": [41, 0], "Bb": [46, 0], "Gm": [43, 1], "Dm": [50, 1], "A": [45, 0] }
const LOB := ["Sauber!", "Rein!", "Glänzt!", "Spiegelblank!"]
const FEHL := ["Schief!", "Au!", "Rostig!", "Verschluckt!"]

var g
var fr
var steht := false
var laeuft := false
var lied := 0
var zeit := 0.0
var noten: Array = []            # { t, d, m, bahn, art (0 Note, 1 Zweitstimme, 2 Peeves), st (0 offen, 1 gut, 2 perfekt, 3 daneben) }
var akkorde: Array = []          # [t, d, name]
var ak_i := 0
var zeilen: Array = []           # [t, Text]
var ende_t := 0.0
var schlag := 1.0
var kette := 0
var beste_kette := 0
var gut := 0
var perfekt := 0
var daneben := 0
var peeves_n := 0
var ritter: Array = []
var helme: Array = []
var lichter: Array = []
var mund := [0.0, 0.0, 0.0, 0.0]
var stock: Node3D
var deko: Array = []
var tafel: Control
var stimmen: Array = []
var orgel: Array = []
var oi := 0
var blitz := [0.0, 0.0, 0.0, 0.0]
var ruf_text := ""
var ruf_t := 0.0
var ruf_f := Color.WHITE
var abbruch_t := -9.0
var versteckt: Array = []
var auto := 0                    # Test: 1 = trifft alles, 2 = trifft die Hälfte
var _schluss := false
var _vor := [false, false, false, false]
var musik_alt := 0.0
var pult: Node3D
var lampe := 0

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Chor"
	if g.castle == null or int(g.chapter) < 3 or int(g.chapter) > 9:
		return
	pult = HdProps.make("Notenpult", PULT, -0.5)
	add_child(pult)
	pult.visible = da()
	g.add_interact({ "pos": PULT, "r": 1.7, "who": "filch", "label": "Rüstungschor dirigieren", "immer": true, "extra": true,
		"cond": func(): return not laeuft and da(), "on_done": func(): await _fragen() })

func da() -> bool:
	return int(g.chapter) >= 3 and int(g.chapter) <= 9 and g.story_done

func buch() -> Dictionary:
	if not g.ruf.wege.has("chor"):
		g.ruf.wege["chor"] = { "best": [0, 0, 0, 0], "n": 0 }
	return g.ruf.wege["chor"]

func offen() -> int:                 # so viele Lieder sind freigeschaltet
	var n := 1
	for b in buch().best:
		if int(b) >= 60:
			n += 1
	return mini(n, LIEDER.size())

func liste() -> Array:
	if g.castle == null or not da():
		return []
	var b: Array = buch().best
	return [{ "id": "chor", "title": "Rüstungschor", "area": "castle", "status": "done" if g.day_done.has("chor") else "open", "pay": "4–12 Sickel (täglich)", "spawn": Callable(),
		"desc": "Vor dem Büro steht ein Notenpult. Vier Rüstungen singen, seit Professor Flitwick sie „nur mal kurz“ verzaubert hat. Sie gehorchen nur dem, der sie ölt.\nBestes je Lied: %s." % ", ".join(range(LIEDER.size()).map(func(i): return "%s %d %%" % [LIEDER[i].name, int(b[i])])) }]

# ---------------- Vorher ----------------
func _fragen() -> void:
	var b := buch()
	if fr.vf and fr.vf.art != "" and not g.day_done.has("vorfall"):
		g.ui.toast("Erst das Chaos im Schloss, dann die Kunst.", 2.4)
		return
	if (fr.ko and fr.ko.laeuft) or (fr.ns and fr.ns.laeuft) or g.turnier_an:
		g.ui.toast("Jetzt nicht. Einer nach dem anderen.", 2.2)
		return
	if int(b.n) == 0 and not b.has("da"):
		b["da"] = 1
		await _bild()
		await g.say([["filch", "Ein Notenpult. Vor MEINEM Büro."], ["ruestung", "Mimimimiii …"], ["filch", "WER WAR DAS?"],
			["ruestung", "Wir. Professor Flitwick hat uns für das Fest verzaubert. Danach hat er uns vergessen."], ["filch", "Das Fest war im DEZEMBER."],
			["ruestung", "Rüstungen haben keinen Kalender. Und keinen Dirigenten. Der Professor kam mit dem Kopf nicht über das Pult."],
			["filch", "Und warum ich?"], ["ruestung", "Ihr ölt uns. Auf Euch hören wir. Außerdem seid Ihr der Einzige, der freiwillig Leute anschreit."],
			["filch", "… Das ist Dirigieren? Das kann ich."]])
	var op: Array = []
	for i in offen():
		op.append("%s%s" % [LIEDER[i].name, "   (%d %%)" % int(b.best[i]) if int(b.best[i]) > 0 else ""])
	op.append("Ruhe im Glied!")
	var info := "[b]%s %s %s %s[/b]: Jede Taste ist eine Rüstung. Drücken, wenn die Note im Ring ist.%s" % [taste("move_f"), taste("move_l"), taste("move_r"), taste("move_b"), "\n[i]Nächstes Lied ab 60 % in allen offenen.[/i]" if offen() < LIEDER.size() else ""]
	var c: int = await g.choose("Was singen wir?", op, info, true)
	if c < 0 or c >= offen():
		return
	await starten(c)

func _bild() -> void:
	if not g.ui.portraits.has("ruestung") and DisplayServer.get_name() != "headless":
		await g.make_portraits([["ruestung", "", 0.0, 0.30]])

func taste(aktion: String) -> String:
	return "[" + g.settings.name_von(aktion) + "]"

func _noten_bauen(i: int) -> void:
	lied = i
	var L: Dictionary = LIEDER[i]
	schlag = 60.0 / float(L.bpm) / g.schwer(0.85, 1.06)
	noten.clear(); akkorde.clear(); zeilen.clear()
	ak_i = 0
	var t: float = 3.4
	var hoehen: Array = []
	for z in L.zeilen:
		for k in range(0, z[1].size(), 2):
			if int(z[1][k]) > 0:
				hoehen.append(int(z[1][k]))
	# Bahnen: Tonhöhen in vier Gruppen teilen, die möglichst gleich viel singen
	var zahl := {}
	for h in hoehen:
		zahl[h] = int(zahl.get(h, 0)) + 1
	var arten: Array = zahl.keys()
	arten.sort()
	var gr := []
	var best := 1e9
	for a in range(1, arten.size() - 2):
		for b in range(a + 1, arten.size() - 1):
			for c in range(b + 1, arten.size()):
				var w := 0.0
				for q in [[0, a], [a, b], [b, c], [c, arten.size()]]:
					var su := 0.0
					for x in range(q[0], q[1]):
						su += zahl[arten[x]]
					w += su * su
				if w < best:
					best = w
					gr = [arten[a], arten[b], arten[c]]
	var rng := RandomNumberGenerator.new()
	rng.seed = 77 + i + int(buch().n)
	var auf := float(L.get("auftakt", 0.0)) * schlag
	for z in L.zeilen:
		zeilen.append([t, z[0]])
		var s := t
		var n := (z[1] as Array).size()
		for k in range(0, n, 2):
			var m := int(z[1][k])
			var d := float(z[1][k + 1]) * schlag
			if m > 0:
				var bahn := 0
				for q in gr:
					if m >= q: bahn += 1
				bahn = mini(bahn, 3)
				noten.append({ "t": s, "d": d, "m": m, "bahn": bahn, "art": 0, "st": 0 })
				if L.get("zwei", false) and (k == n - 2 or (k == 0 and i == 3)):
					var b2 := (bahn + 2) % 4
					noten.append({ "t": s, "d": d, "m": m - 12 if b2 < bahn else m, "bahn": b2, "art": 1, "st": 0 })
				elif L.get("peeves", false) and k > 0 and float(z[1][k + 1]) >= 1.0 and rng.randf() < 0.22:
					noten.append({ "t": s + d * 0.5, "d": 0.1, "m": 40, "bahn": (bahn + 1 + rng.randi() % 3) % 4, "art": 2, "st": 0 })
			s += d
		var takt := float(L.gruppe) * schlag
		for a in (z[2] as Array).size():
			akkorde.append([t + auf + a * takt, takt, z[2][a]])
		t = s
	ende_t = t + 1.6

func starten(i: int) -> void:
	laeuft = true
	_schluss = false
	g.control_lock = true
	await g.ui.fade(1.0, 0.4)
	if not is_inside_tree():
		return
	await _bild()
	_aufbauen()
	_noten_bauen(i)
	zeit = 0.0
	kette = 0; beste_kette = 0; gut = 0; perfekt = 0; daneben = 0; peeves_n = 0
	g.cine_begin()
	g.ui.letterbox(false, 0.0)
	g.place_actor(g.filch, FILCH, PI)
	g.cat_pinned = true
	g.place_actor(g.cat, Vector3(-1.6, 0.0, -55.0), PI - 0.5)
	var rg = g.filch.rig
	rg.dirigent = true
	lampe = g.filch.lantern_mode
	g.filch.set_lantern_mode(2)
	g.cine_shot(Vector3(0.0, 2.9, -51.2), Vector3(0.0, 0.05, -58.4), 47.0)
	_ui_bauen()
	musik_alt = g.audio.music.volume_db
	create_tween().tween_property(g.audio.music, "volume_db", -60.0, 0.5)
	g.ui.choice_panel = tafel
	g.ui.choice_made.connect(_esc)
	await g.ui.fade(0.0, 0.5)

func _aufbauen() -> void:
	if g.crowd and is_instance_valid(g.crowd):
		g.crowd.process_mode = Node.PROCESS_MODE_DISABLED
		for e in g.crowd.npcs:
			var n = e.npc
			if is_instance_valid(n) and n.visible and n.global_position.z < -24.0:
				n.visible = false
				n.set_solid(false)
				versteckt.append(n)
	if ritter.is_empty():
		for i in 4:
			var a := Armor.make()
			add_child(a)
			a.position = PLATZ[i]
			a.rotation.y = -PLATZ[i].x * 0.10
			ritter.append(a)
			var h: Node3D = a.find_child("helm", true, false)
			helme.append(h)
			var l := OmniLight3D.new()
			l.light_color = Color(0.45, 0.75, 1.0)
			l.omni_range = 1.1
			l.light_energy = 0.0
			l.position = Vector3(0, 0.10, 0.10)
			h.add_child(l)
			lichter.append(l)
		for i in 4:
			var p := AudioStreamPlayer.new()
			p.stream = load("res://audio/chor%d.wav" % i)
			p.bus = "Effekte"
			add_child(p)
			var p2 := AudioStreamPlayer.new()
			p2.stream = p.stream
			p2.bus = "Effekte"
			add_child(p2)
			stimmen.append([p, p2, 0, null])
		for i in 8:
			var p := AudioStreamPlayer.new()
			p.stream = load("res://audio/chor_orgel.wav")
			p.bus = "Effekte"
			p.volume_db = -19.0
			add_child(p)
			orgel.append(p)
		for e in [["Dirigentenpodest", FILCH - Vector3(0, 0.162, 0), 0.0], ["Reiseharmonium", Vector3(3.35, 0, -55.6), -PI / 2 - 0.35]]:
			var n := HdProps.make(e[0], e[1], e[2])
			add_child(n)
			deko.append(n)
		var sp := SpotLight3D.new()
		sp.position = Vector3(0, 5.2, -52.5)
		add_child(sp)
		sp.look_at(Vector3(0, 0.8, -58.8))
		sp.light_color = Color(1.0, 0.82, 0.58)
		sp.light_energy = 5.0
		sp.spot_range = 11.0
		sp.spot_angle = 34.0
		deko.append(sp)
	for n in ritter + deko:
		n.visible = true
	# Taktstock: ein Stück Mopp-Stiel
	stock = Node3D.new()
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.004; c.bottom_radius = 0.009; c.height = 0.42
	mi.mesh = c
	mi.material_override = HdProps.material("Holz_Dunkel")
	mi.position.y = 0.15
	stock.add_child(mi)
	add_child(stock)
	pult.position = Vector3(0, 0, -56.35)      # Notenpult vor den Dirigenten
	pult.rotation.y = 0.0

# ---------------- Notenband ----------------
func _ui_bauen() -> void:
	tafel = Control.new()
	tafel.set_anchors_preset(Control.PRESET_FULL_RECT)
	tafel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tafel.set_meta("pflicht", false)
	tafel.draw.connect(_malen)
	g.ui.full.add_child(tafel)

const X0 := 330.0                    # Ring
const Y0 := 640.0
const DY := 58.0

func _by(b: int) -> float:
	return Y0 + (3 - b) * DY

func _malen() -> void:
	var c := tafel
	var br := c.size.x
	var ts: Font = g.ui.font_b
	var ti: Font = g.ui.font_i
	var pap := Rect2(40, Y0 - 78, br - 80, DY * 3 + 134)
	c.draw_rect(Rect2(pap.position + Vector2(5, 8), pap.size), Color(0, 0, 0, 0.35))
	c.draw_rect(pap, Color(0.93, 0.87, 0.73, 0.96))
	c.draw_rect(pap, Color(0.45, 0.32, 0.18), false, 2.5)
	var v := (br - 80 - X0) / VORLAUF           # Pixel je Sekunde
	# Taktstriche
	var L: Dictionary = LIEDER[lied]
	var takt := float(L.gruppe) * schlag
	var t0 := 3.4 + float(L.get("auftakt", 0.0)) * schlag
	var k := int(floor((zeit - t0) / takt))
	for q in range(k, k + 6):
		var x := X0 + (t0 + q * takt - zeit) * v
		if q >= 0 and x > X0 + 40 and x < br - 50:
			c.draw_line(Vector2(x, Y0), Vector2(x, Y0 + DY * 3), Color(0.35, 0.25, 0.15, 0.45), 1.5)
	for b in 4:
		var y := _by(b)
		c.draw_line(Vector2(X0 - 6, y), Vector2(br - 52, y), Color(0.30, 0.21, 0.13, 0.85), 2.0)
		var f: Color = FARBE[b]
		c.draw_string(ts, Vector2(58, y + 6), NAMEN[b].get_slice(" (", 0), HORIZONTAL_ALIGNMENT_LEFT, 170, 18, f.darkened(0.25))
		var kn := taste(AKTION[b]).trim_prefix("[").trim_suffix("]")
		c.draw_circle(Vector2(X0, y), 25.0, Color(f, 0.16 + 0.6 * blitz[b]))
		c.draw_arc(Vector2(X0, y), 25.0, 0, TAU, 40, f, 3.5, true)
		var gr := 22 if kn.length() < 3 else 13
		c.draw_string(ts, Vector2(X0 - 74, y + 8), kn, HORIZONTAL_ALIGNMENT_CENTER, 44, gr, Color(0.2, 0.13, 0.08))
	c.draw_line(Vector2(X0 + 34, Y0), Vector2(X0 + 34, Y0 + DY * 3), Color(0.30, 0.21, 0.13), 3.0)
	# Noten
	for n in noten:
		var dt: float = n.t - zeit
		if dt > VORLAUF + 0.1 or dt < -0.7 or n.st in [1, 2]:
			continue
		var x := X0 + dt * v
		if x < 230.0:
			continue
		var y := _by(n.bahn)
		var al := 1.0 if n.st == 0 else 0.3
		if n.art == 2:
			var gf := Color(0.25, 0.75, 0.15, al)
			c.draw_circle(Vector2(x, y), 17.0, gf)
			c.draw_circle(Vector2(x - 6, y - 4), 3.2, Color(0.05, 0.1, 0.03, al))
			c.draw_circle(Vector2(x + 6, y - 4), 3.2, Color(0.05, 0.1, 0.03, al))
			c.draw_arc(Vector2(x, y + 1), 9.0, 0.25, PI - 0.25, 14, Color(0.05, 0.1, 0.03, al), 2.8)
			continue
		var f := Color(FARBE[n.bahn], al)
		var lang: float = maxf(0.0, n.d - schlag * 0.55) * v
		if lang > 8.0:
			c.draw_line(Vector2(x, y), Vector2(minf(x + lang, br - 56), y), Color(f, 0.38 * al), 13.0)
		c.draw_set_transform(Vector2(x, y), -0.35, Vector2(1.28, 0.92))
		c.draw_circle(Vector2.ZERO, 16.0, f)
		if n.d >= schlag * 1.9:
			c.draw_circle(Vector2.ZERO, 8.0, Color(0.93, 0.87, 0.73, al))
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		c.draw_line(Vector2(x + 17, y - 4), Vector2(x + 17, y - 50), f, 3.0)
		if n.d < schlag * 0.9:
			c.draw_polyline(PackedVector2Array([Vector2(x + 17, y - 50), Vector2(x + 24, y - 38), Vector2(x + 30, y - 32), Vector2(x + 27, y - 20)]), f, 3.0)
	# Text der Zeile, Wertung
	var tx := ""
	for z in zeilen:
		if zeit >= z[0] - 1.1:
			tx = z[1]
	if tx != "":
		c.draw_string(ti, Vector2(60, Y0 - 42), "„%s“" % tx, HORIZONTAL_ALIGNMENT_LEFT, br - 420, 27, Color(0.24, 0.15, 0.09))
	c.draw_string(ts, Vector2(br - 330, Y0 - 42), "%d %%" % prozent(), HORIZONTAL_ALIGNMENT_RIGHT, 110, 27, Color(0.45, 0.12, 0.08))
	if kette >= 5:
		c.draw_string(ts, Vector2(br - 210, Y0 - 42), "%d am Stück" % kette, HORIZONTAL_ALIGNMENT_RIGHT, 150, 20, Color(0.24, 0.15, 0.09))
	if zeit < 3.0:
		c.draw_string(ts, Vector2(0, 300), LIEDER[lied].name, HORIZONTAL_ALIGNMENT_CENTER, br, 54, Color(1, 0.93, 0.75, clampf(3.0 - zeit, 0, 1)))
	if ruf_t > 0.0:
		c.draw_string_outline(ts, Vector2(X0 - 110, Y0 - 100 - (0.6 - ruf_t) * 26), ruf_text, HORIZONTAL_ALIGNMENT_CENTER, 220, 30, 8, Color(0, 0, 0, 0.7 * minf(1.0, ruf_t * 3)))
		c.draw_string(ts, Vector2(X0 - 110, Y0 - 100 - (0.6 - ruf_t) * 26), ruf_text, HORIZONTAL_ALIGNMENT_CENTER, 220, 30, Color(ruf_f, minf(1.0, ruf_t * 3)))

func prozent() -> int:                # von allem, was bisher dran war
	var n := gut + perfekt + daneben
	return 100 if n == 0 else clampi(int(round(100.0 * (perfekt + gut * 0.75 - peeves_n * 0.5) / n)), 0, 100)

# ---------------- Ablauf ----------------
func _process(dt: float) -> void:
	if pult and not pult.visible and da():
		pult.visible = true
	if g == null or not laeuft or tafel == null or _schluss:
		return
	if get_tree().paused:
		return
	zeit += dt
	ruf_t -= dt
	for b in 4:
		blitz[b] = maxf(0.0, blitz[b] - dt * 4.0)
		mund[b] = maxf(0.0, mund[b] - dt)
		var o: float = clampf(mund[b] * 6.0, 0.0, 1.0)
		var h: Node3D = helme[b]
		h.rotation.x = lerpf(h.rotation.x, -0.26 * o - sin(zeit * 9.0 + b) * 0.03 * o, minf(1.0, dt * 14.0))
		h.position.y = lerpf(h.position.y, 1.66 + 0.035 * o, minf(1.0, dt * 14.0))
		lichter[b].light_energy = lerpf(lichter[b].light_energy, 2.6 * o, minf(1.0, dt * 12.0))
		(ritter[b] as Node3D).rotation.z = sin(zeit / schlag * PI + b * 0.0) * 0.018
	while ak_i < akkorde.size() and zeit >= akkorde[ak_i][0]:
		_akkord(akkorde[ak_i])
		ak_i += 1
	_dirigieren()
	for b in 4:
		var jetzt := Input.is_action_pressed(AKTION[b])
		if jetzt and not _vor[b]:
			schlagen(b)
		_vor[b] = jetzt
	var fenster := _fenster()
	for n in noten:
		if n.st == 0 and zeit - n.t > fenster:
			if n.art == 2:
				n.st = 1
			else:
				n.st = 3
				_daneben(n.bahn, true)
		elif n.st == 0 and auto > 0 and n.art != 2 and zeit >= n.t:
			if auto == 1 or (int(n.t * 10.0) % 2 == 0):
				schlagen(n.bahn)
	tafel.queue_redraw()
	if zeit > ende_t:
		_schluss = true
		_fertig()

func _input(e: InputEvent) -> void:      # Gamepad: die vier Knöpfe liegen wie die vier Linien
	if laeuft and tafel != null and not _schluss and e is InputEventJoypadButton and e.pressed:
		var b := [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X, JOY_BUTTON_Y].find(e.button_index)
		if b >= 0:
			schlagen(b)
			get_viewport().set_input_as_handled()

func _fenster() -> float:
	return 0.17 * g.schwer(1.35, 0.8)

func schlagen(b: int) -> void:
	blitz[b] = 1.0
	var best = null
	for n in noten:
		if n.st == 0 and n.bahn == b and absf(n.t - zeit) <= _fenster() and (best == null or absf(n.t - zeit) < absf(best.t - zeit)):
			best = n
	if best == null:
		if zeit > noten[0].t - 0.6:
			_daneben(b, false)
		return
	if best.art == 2:
		best.st = 3
		peeves_n += 1
		kette = 0
		_ruf("REINGELEGT!", Color(0.45, 0.95, 0.3))
		g.audio.play("cackle", -7.0, 1.15)
		_singen(b, 40, 0.4)
		return
	var p: bool = absf(best.t - zeit) < _fenster() * 0.45
	best.st = 2 if p else 1
	if p: perfekt += 1
	else: gut += 1
	kette += 1
	beste_kette = maxi(beste_kette, kette)
	if p and (kette % 8 == 0):
		_ruf(LOB.pick_random(), Color(1, 0.88, 0.45))
	_singen(b, best.m, best.d)
	_note_fliegt(b, best.d >= schlag * 1.4)

func _daneben(b: int, verpasst: bool) -> void:
	if verpasst:
		daneben += 1
	if kette >= 5 or ruf_t <= 0.0:
		_ruf(FEHL.pick_random(), Color(0.95, 0.45, 0.35))
	kette = 0
	g.audio.play("clank", -15.0, randf_range(0.8, 1.2) - b * 0.05)

func _ruf(t: String, f: Color) -> void:
	ruf_text = t
	ruf_t = 0.6
	ruf_f = f

func _singen(b: int, m: int, d: float) -> void:
	mund[b] = maxf(0.16, d * 0.92)
	var s: Array = stimmen[b]
	var alt: AudioStreamPlayer = s[int(s[2])]
	if alt.playing:
		create_tween().tween_property(alt, "volume_db", -50.0, 0.12)
	s[2] = 1 - int(s[2])
	var p: AudioStreamPlayer = s[int(s[2])]
	if s[3] != null and (s[3] as Tween).is_valid():
		(s[3] as Tween).kill()
	p.stop()
	p.pitch_scale = pow(2.0, (m - GRUND[b]) / 12.0)
	p.volume_db = -5.0
	p.play()
	var tw := create_tween()
	tw.tween_interval(maxf(0.12, d * 0.9))
	tw.tween_property(p, "volume_db", -46.0, 0.28)
	s[3] = tw

func _akkord(a: Array) -> void:
	var k: Array = AKKORD[a[2]]
	for m in [int(k[0]), int(k[0]) + 12, int(k[0]) + 12 + (3 if k[1] == 1 else 4), int(k[0]) + 19]:
		var p: AudioStreamPlayer = orgel[oi]
		oi = (oi + 1) % orgel.size()
		p.stop()
		p.pitch_scale = pow(2.0, (m - 60) / 12.0)
		p.volume_db = -20.0 if m >= 55 else -16.0
		p.play()
		var tw := create_tween()
		tw.tween_interval(a[1] * 0.92)
		tw.tween_property(p, "volume_db", -50.0, 0.18)

func _dirigieren() -> void:
	var rg = g.filch.rig
	var n := int(LIEDER[lied].gruppe)
	var ph := fposmod((zeit - 3.4 - float(LIEDER[lied].get("auftakt", 0.0)) * schlag) / schlag, float(n))
	# Schlagfigur: 1 runter, dazwischen seitlich, letzte hoch
	var pk: Array = [Vector3(-0.22, 1.02, 0.46), Vector3(-0.44, 1.12, 0.40), Vector3(-0.20, 1.42, 0.42)] if n == 3 else [Vector3(-0.22, 1.02, 0.46), Vector3(-0.08, 1.14, 0.44), Vector3(-0.46, 1.14, 0.40), Vector3(-0.22, 1.44, 0.42)]
	var i := int(ph) % n
	var u := ph - floorf(ph)
	var a: Vector3 = pk[i]
	var b: Vector3 = pk[(i + 1) % n]
	var r := a.lerp(b, u * u * (3.0 - 2.0 * u)) + Vector3(0, sin(u * PI) * 0.09, 0)
	if zeit > ende_t - 1.4:
		r = Vector3(-0.34, 1.62, 0.36)
	rg.dirig_r = r
	rg.dirig_l = Vector3(-r.x * 0.92, 1.12 + (r.y - 1.2) * 0.45, 0.40)
	var h: Node3D = g.filch.lantern.hand if g.filch.lantern else null
	if h and stock:
		var hp: Vector3 = h.global_position
		var vor: Vector3 = (g.filch.model.global_basis * Vector3(0.12, 0.75, 0.65 + cos(u * TAU) * 0.2)).normalized()
		var bx := vor.cross(Vector3.RIGHT).normalized()
		stock.global_transform = Transform3D(Basis(bx.cross(vor).normalized() * -1.0, vor, bx).orthonormalized(), hp)

func _note_fliegt(b: int, doppel: bool) -> void:
	var n := HdProps.make("Note_Doppel" if doppel else "Note_Achtel", PLATZ[b] + Vector3(randf_range(-0.12, 0.12), 1.95, 0.35), randf_range(-0.3, 0.3))
	add_child(n)
	n.scale = Vector3.ONE * 0.2
	var tw := create_tween().set_parallel()
	tw.tween_property(n, "scale", Vector3.ONE * 0.95, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(n, "position", n.position + Vector3(randf_range(-0.35, 0.35), 1.1, 0.3), 1.1).set_ease(Tween.EASE_OUT)
	tw.tween_property(n, "scale", Vector3.ONE * 0.01, 0.3).set_delay(0.8)
	tw.chain().tween_callback(n.queue_free)

func _esc(i: int) -> void:
	if i != -1 or not laeuft or _schluss:
		return
	if zeit - abbruch_t < 3.0 and abbruch_t >= 0.0:
		_schluss = true
		_aufraeumen()
	else:
		abbruch_t = zeit
		_ruf("Noch mal Esc: Ende", Color(1, 0.9, 0.7))
		ruf_t = 2.0

# ---------------- Danach ----------------
func _fertig() -> void:
	var p := prozent()
	var b := buch()
	b.n = int(b.n) + 1
	var alt := int(b.best[lied])
	var vorher := offen()
	b.best[lied] = maxi(alt, p)
	if p >= 60:
		g.audio.play("success", -6.0)
	g.ui.letterbox(true, 0.3)
	tafel.visible = false
	var stern := "Goldener Eimer" if p >= 95 else ("Silberner Eimer" if p >= 80 else ("Blecheimer" if p >= 60 else ""))
	await g.ui.show_card(LIEDER[lied].name, "%d %%" % p, "%s%d von %d Tönen · längste Kette %d%s" % [stern + " · " if stern != "" else "", gut + perfekt, gut + perfekt + daneben, beste_kette, " · Peeves-Noten %d" % peeves_n if peeves_n > 0 else ""], 3.0)
	if not is_inside_tree():
		return
	var z: Array = []
	if p >= 90:
		z = [["ruestung", "Bravo! BRAVO! Mir sind die Nieten gesprungen."], ["filch", "Das wird aufgekehrt."]]
	elif p >= 60:
		z = [["ruestung", "Das war fast schön."], ["filch", "Fast schön ist hier oben das Höchste."]]
	else:
		z = [["ruestung", "Meister … der Aktenschrank hat geweint."], ["filch", "Der quietscht nur."]]
	if offen() > vorher:
		z.append(["ruestung", "Wir trauen Euch jetzt etwas zu. Ein neues Lied liegt auf dem Pult: „%s“." % LIEDER[offen() - 1].name])
	await g.ui.say(z)
	if not is_inside_tree():
		return
	_aufraeumen()
	if p >= 60:
		if not g.day_done.has("chor"):
			g.day_done["chor"] = 1
			g.add_sickel(4 + lied * 2 + (2 if p >= 90 else 0), "Chorprobe")
			g.add_ansehen(1.5, "Die Rüstungen haben gesungen. Freiwillig")
		if lied == 3 and p >= 90:
			g.erfolge.gib("chor", true)
	g.autosave()

func _aufraeumen() -> void:
	if g.ui.choice_made.is_connected(_esc):
		g.ui.choice_made.disconnect(_esc)
	if tafel:
		if g.ui.choice_panel == tafel:
			g.ui.choice_panel = null
		tafel.queue_free()
		tafel = null
	for n in ritter + deko:
		n.visible = false
	for l in lichter:
		l.light_energy = 0.0
	for p in orgel:
		p.stop()
	if is_instance_valid(stock):
		stock.queue_free()
	g.filch.rig.dirigent = false
	g.filch.set_lantern_mode(lampe)
	pult.position = PULT
	pult.rotation.y = -0.5
	if g.crowd and is_instance_valid(g.crowd):
		g.crowd.process_mode = Node.PROCESS_MODE_INHERIT
	for n in versteckt:
		if is_instance_valid(n):
			n.visible = true
			n.set_solid(true)
	versteckt.clear()
	if g.audio.music_on:
		g.audio.create_tween().tween_property(g.audio.music, "volume_db", musik_alt, 1.5)
	else:
		g.audio.music.volume_db = musik_alt
	g.cat_pinned = false
	g.cine_end()
	g.place_actor(g.filch, PULT + Vector3(-1.0, 0.05, 0.9), PI)
	g.place_actor(g.cat, PULT + Vector3(-1.9, 0.05, 1.2), PI)
	g.set_camera_behind(g.filch)
	abbruch_t = -9.0
	laeuft = false

func _exit_tree() -> void:
	if laeuft and g:
		if g.ui.choice_made.is_connected(_esc):
			g.ui.choice_made.disconnect(_esc)
		if tafel and is_instance_valid(tafel):
			if g.ui.choice_panel == tafel:
				g.ui.choice_panel = null
			tafel.queue_free()
		if is_instance_valid(g.filch) and g.filch.rig:
			g.filch.rig.dirigent = false
		g.cat_pinned = false
