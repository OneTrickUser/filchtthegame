# Die vier Gemeinschaftsräume. Filch darf da nicht rein. Also bricht er ein.
#  - Gryffindor: die fette Dame (Südgalerie, 4. Absatz) will das Passwort – Neville hat es sich aufgeschrieben und verloren
#  - Ravenclaw: der Adlerknauf (Turmgalerie) stellt ein Rätsel
#  - Hufflepuff: Fässer neben der Küche, man muss an das richtige klopfen (sonst Essig)
#  - Slytherin: eine kahle Wand im Kerker, Passwort steht auf Crabbes Spickzettel
# Drinnen: drei Verstecke am Tag. Der Vertrauensschüler dreht seine Runden – wer gesehen wird, fliegt raus.
class_name Haeuser
extends Node3D

const Y0 := Annex.Y0
const HAUS := {
	"g": { "name": "Gryffindor", "titel": "Gemeinschaftsraum · Gryffindor", "farbe": Color(0.36, 0.03, 0.03), "bord": Color(0.55, 0.38, 0.08), "licht": Color(0.50, 0.32, 0.22), "vor": Vector3(23.0, Y0 + 20.0, -8.6), "blick": 0.0 },
	"r": { "name": "Ravenclaw", "titel": "Gemeinschaftsraum · Ravenclaw", "farbe": Color(0.04, 0.07, 0.24), "bord": Color(0.42, 0.28, 0.12), "licht": Color(0.30, 0.34, 0.46), "vor": Vector3(36.7, Y0 + 25.0, 16.0), "blick": -PI / 2 },
	"h": { "name": "Hufflepuff", "titel": "Gemeinschaftsraum · Hufflepuff", "farbe": Color(0.46, 0.30, 0.04), "bord": Color(0.05, 0.04, 0.03), "licht": Color(0.50, 0.38, 0.20), "vor": Vector3(9.95, Y0 - 2.6, -8.5), "blick": PI / 2 },
	"s": { "name": "Slytherin", "titel": "Gemeinschaftsraum · Slytherin", "farbe": Color(0.02, 0.15, 0.08), "bord": Color(0.35, 0.36, 0.36), "licht": Color(0.16, 0.34, 0.26), "vor": Vector3(-24.6, Y0, 12.75), "blick": PI / 2 },
}
const WORT := {
	"g": ["Caput Draconis", "Schweineschnauze", "Firlefanz", "Bananensplit", "Pflaumenmus", "Fortuna Major", "Krötenschleim"],
	"s": ["Reinblut", "Silberlöffel", "Schlangenzunge", "Mein Vater hört davon", "Kerkerduft", "Haaröl"],
}
# [Frage, richtige Antwort, falsch, falsch]
const RAETSEL := [
	["Je mehr du davon wegnimmst, desto größer wird es. Was ist das?", "Ein Loch.", "Mein Gehalt.", "Hunger."],
	["Was wird nasser, je mehr es trocknet?", "Ein Handtuch.", "Mrs. Norris.", "Der See."],
	["Was hat einen Hals, aber keinen Kopf?", "Eine Flasche.", "Der Fast Kopflose Nick.", "Ein Erstklässler."],
	["Ich gehe den ganzen Tag und komme doch nie vom Fleck. Wer bin ich?", "Eine Uhr.", "Ich. Hier. Im Treppenhaus.", "Ein Troll."],
	["Wohin verschwindet Verschwundenes?", "Ins Nichts. Also in alles.", "In die Schublade „Konfisziert“.", "Unter das Bett."],
	["Was gehört dir, wird aber meist von anderen benutzt?", "Mein Name.", "Mein Mopp.", "Meine Katze."],
	["Was kann man brechen, ohne es zu berühren?", "Ein Versprechen.", "Eine Vase. Leider.", "Ein Schülerherz."],
	["Welcher Stuhl hat keine Beine?", "Ein Fahrstuhl.", "Der im Pokalzimmer.", "Alle, nach Peeves."],
]
const FAECHER := [["Schultasche", "Schultasche durchsuchen"], ["Truhe", "Truhe durchsuchen"], ["Nachttisch", "Schublade durchsuchen"]]
const SCHATZ := { "g": ["das Skizzenbuch der Weasley-Zwillinge", "Vierzig Seiten Pläne. Neununddreißig davon gegen MICH."], "r": ["eine Mappe voller Spickzettel", "Alphabetisch sortiert. Mit Quellenangaben. Ekelhaft."],
	"h": ["das Geheimrezept für Kürbispasteten", "Zutat Nummer eins: Liebe. Pfui."], "s": ["Malfoys Schuldenliste", "Er schuldet MIR auch noch zwei Sickel. Von 1992."] }
const WER := { "g": "Percy", "r": "Der Vertrauensschüler", "h": "Die Vertrauensschülerin", "s": "Der Vertrauensschüler" }
const ERTAPPT := ["WAS machen SIE hier?!", "Mr. Filch?! Das ist UNSER Raum!", "HILFE! Der Hausmeister wühlt in unseren Sachen!", "Das melde ich Professor McGonagall!"]

var g
var fr
var an: Annex
var gebaut := {}
var bild: Node3D
var wand: Node3D
var drin := ""
var wachen: Array = []         # { npc, wege, i, warte, weit, winkel }
var dinge: Array = []          # Interaktionen im Raum
var verdacht := 0.0
var balken: ProgressBar
var balken_box: Control
var zettel := {}               # haus -> { node, it }
var tag := -1
var gerade := false

func setup(game, f) -> void:
	g = game
	fr = f
	an = f.annex
	name = "Haeuser"
	if an == null:
		return
	_eingaenge()
	balken_box = VBoxContainer.new()
	var l: Label = g.ui.lbl(16, Color(0.98, 0.92, 0.78), g.ui.font_b)
	l.text = "Verdacht"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	g.ui.outline(l)
	balken_box.add_child(l)
	balken = ProgressBar.new()
	balken.max_value = 1.0
	balken.custom_minimum_size = Vector2(230, 14)
	g.ui.balken(balken, Color(0.78, 0.25, 0.14))
	balken_box.add_child(balken)
	g.ui.full.add_child(balken_box)
	g.ui.place(balken_box, Control.PRESET_CENTER_TOP, -115, 74, 115, 112)
	balken_box.visible = false
	tree_exiting.connect(func():
		if is_instance_valid(balken_box):
			balken_box.queue_free())

func buch() -> Dictionary:
	if not g.ruf.wege.has("haus"):
		g.ruf.wege["haus"] = {}
	return g.ruf.wege["haus"]

func offen() -> bool:
	return int(g.chapter) >= 3 and not (int(g.chapter) == 6 and not g.story_done)

func liste() -> Array:
	if an == null or not offen():
		return []
	var b := buch()
	var n := 0
	for h in HAUS:
		if b.has(h):
			n += 1
	return [{ "id": "haeuser", "title": "Hausbesuche (%d von 4)" % n, "area": "annex", "status": "done" if n == 4 else "open", "pay": "was in den Taschen steckt", "spawn": Callable(),
		"desc": "Vier Gemeinschaftsräume. In KEINEN darf ich rein. Darum gehe ich ja auch heimlich.\nGryffindor: die fette Dame (Treppenhaus, 4. Absatz) will ein Passwort, Longbottom verliert ständig den Zettel. Ravenclaw: der Adler ganz oben stellt Rätsel. Hufflepuff: die Fässer neben der Küche, an eines muss man klopfen. Slytherin: eine kahle Wand im Kerker, das Passwort steht auf Crabbes Spickzettel.\nDrinnen: schleichen, nicht sehen lassen, wühlen." }]

# ---------------- Eingänge (immer sichtbar) ----------------
func _eingaenge() -> void:
	# fette Dame: großes Bild auf der Südgalerie, schwingt auf
	bild = Node3D.new()
	an.add_child(bild)
	bild.position = Vector3(23.0 - 0.93, Y0 + 21.33, -9.98)
	var b := HdProps.make("Portraet_0", Vector3(0.93, 0, 0), 0.0, { "scale": 1.9 })
	bild.add_child(b)
	_tex(b, "dame")
	an.deco(Vector3(23.0, 21.3, -9.99), Vector3(1.3, 2.3, 0.012), an.st.col_mat(Color(0.004, 0.003, 0.003), 1.0))
	an.sign_text("Gryffindor", Vector3(23.0, 23.0, -9.9), 0.0, 24)
	# Adler: Tür ohne Klinke
	an.door_mesh(Vector3(37.94, 25.0, 16.0), -PI / 2, 1.2, 2.4, "treppen")
	an.pr("Adlerknauf", Vector3(37.80, 26.45, 16.0), -PI / 2, { "scale": 1.15 })
	an.sign_text("Ravenclaw", Vector3(37.8, 28.0, 16.0), -PI / 2, 24)
	# Fässer: drei Reihen an der Westwand der Kerkersenke
	for r in 3:
		for k in (3 if r < 2 else 2):
			var fa: MeshInstance3D = an.pr("Fass", Vector3(8.95, -2.6 + 0.31 + r * 0.55, -9.15 + (k + (0.0 if r % 2 == 0 else 0.5)) * 0.64), 0.0, { "scale": 1.0 })
			fa.rotation = Vector3(0, 0, -PI / 2)
			fa.position.x = 8.05
	an.solid(8.0, 8.98, -9.5, -7.2, -2.6, -1.0, null)
	# Slytherin: ein Stück Wand, das ein bisschen zu ordentlich verfugt ist
	wand = an.deco(Vector3(-25.985, 1.25, 12.75), Vector3(0.09, 2.5, 1.7), an.M.stone_dark)
	for h in HAUS:
		_tuer(h)

func _tex(b: MeshInstance3D, tex: String) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/bilder/%s.jpg" % tex)
	m.roughness = 0.55
	m.uv1_scale = Vector3(1.0 / 0.8, 1.0 / 1.1, 1.0)
	m.uv1_offset = Vector3(0.5, 0.1 / 1.1, 0.0)
	m.texture_repeat = false
	for k in b.mesh.get_surface_count():
		if b.mesh.surface_get_material(k) == HdProps.material("Portraet0"):
			b.set_surface_override_material(k, m)

func _tuer(h: String) -> void:
	g.add_interact({ "pos": HAUS[h].vor, "r": 1.45, "who": "filch", "extra": true, "immer": true, "label": { "g": "Mit der fetten Dame reden", "r": "Den Adlerknauf ansprechen", "h": "An ein Fass klopfen", "s": "Die kahle Wand ansprechen" }[h],
		"cond": func(): return offen() and not gerade and not g.ui.dialog_active, "on_done": func(): await _klopf(h) })

func wort(h: String) -> String:
	return WORT[h][(g.day * 5 + (2 if h == "g" else 3)) % WORT[h].size()]

func _klopf(h: String) -> void:
	gerade = true
	var ok := await _frage(h)
	if ok:
		await _oeffnen(h)
		await hinein(h)
	gerade = false

func _frage(h: String) -> bool:
	if g.day_done.has("haus_raus_" + h):
		g.bubble(g.filch, "Da drin suchen sie mich noch. Morgen wieder.", 2.6, 2.25)
		return false
	if g.day_done.has("haus_auf_" + h):          # heute schon geknackt
		return true
	var ok := false
	if h in ["g", "s"]:
		var richtig := wort(h)
		var opts: Array = [richtig]
		var pool: Array = WORT[h].duplicate()
		pool.erase(richtig)
		pool.shuffle()
		opts.append_array(pool.slice(0, 3))
		opts.shuffle()
		var weiss: bool = g.day_done.has("haus_zettel_" + h)
		var zeig: Array = opts.map(func(o): return "„%s“%s" % [o, "  (steht auf dem Zettel)" if weiss and o == richtig else ""])
		var c: int = await g.choose("Die fette Dame" if h == "g" else "Eine kahle Wand", zeig + ["Wieder gehen"],
			"„Passwort?“ Sie hält ein Weinglas. Es ist zehn Uhr morgens." if h == "g" else "Feuchter Stein. Er wartet. Auf ein Wort, glaube ich.")
		if c < 0 or c >= opts.size():
			return false
		ok = opts[c] == richtig
		if not ok:
			if h == "g":
				g.audio.play("scream", -10.0, 1.2)
				g.bubble(bild, "FALSCH! Und Ihre Schuhe sind auch falsch!", 2.6, 1.4)
			else:
				g.bubble(g.filch, "Nichts. Ich rede mit einer Wand. So weit ist es.", 2.6, 2.25)
			if not weiss:
				g.ui.tip("Irgendwo liegt ein [b]Zettel mit dem Passwort[/b]: %s. Jeden Tag ein neuer." % ("Longbottom verliert ihn im Treppenhaus" if h == "g" else "Crabbe lässt ihn im Kerker fallen"), 7.0)
	elif h == "r":
		var nr := int(buch().get("raetsel", 0))
		var q: Array = RAETSEL[nr % RAETSEL.size()]
		var opts: Array = [q[1], q[2], q[3]]
		opts.shuffle()
		var c: int = await g.choose("Der Adler", opts + ["Ich hab zu tun"], "„%s“" % q[0])
		if c < 0 or c >= 3:
			return false
		buch()["raetsel"] = nr + 1
		ok = opts[c] == q[1]
		g.bubble(g.filch, "HA! Und ich war nie auf einer Schule!" if ok else "Blöder Vogel.", 2.2, 2.25)
	else:
		var opts := ["Unten links", "Zweites von unten, mittlere Reihe", "Ganz oben", "Das kleine rechts außen"]
		var c: int = await g.choose("Ein Haufen Fässer", opts + ["Lieber nicht"], "Eines davon klingt hohl. Der Rhythmus muss stimmen: Hel-ga Huff-le-puff." + ("\n[i]Letztes Mal war es das zweite von unten, mittlere Reihe.[/i]" if buch().has("fass") else ""))
		if c < 0 or c >= opts.size():
			return false
		ok = c == 1
		if ok:
			buch()["fass"] = true
		else:
			g.audio.play("splat", -4.0, 0.9)
			g.bubble(g.filch, "ESSIG! Von oben bis unten ESSIG! … Riecht eigentlich ganz gut.", 3.0, 2.25)
			g.hurt(3.0, "")
	if ok:
		g.day_done["haus_auf_" + h] = 1
	return ok

func _oeffnen(h: String) -> void:
	g.control_lock = true
	g.audio.play("door", -8.0, 0.85)
	var tw := create_tween()
	if h == "g":
		tw.tween_property(bild, "rotation:y", -1.75, 0.9).set_trans(Tween.TRANS_SINE)
	elif h == "s":
		tw.tween_property(wand, "position:y", Y0 + 1.25 - 2.45, 1.0).set_trans(Tween.TRANS_SINE)
	else:
		tw.tween_interval(0.5)
	await tw.finished

func _zu(h: String) -> void:
	if h == "g":
		bild.rotation.y = 0.0
	elif h == "s":
		wand.position.y = Y0 + 1.25

# ---------------- Räume (werden erst beim ersten Besuch gebaut) ----------------
func _p(h: String, x: float, z: float, y := 0.0) -> Vector3:         # örtlich: x von der Mitte, z ab der Kaminwand
	var r: Rect2 = Annex.ROOMS["haus_" + h].r
	return Vector3(r.get_center().x + x, y, r.position.y + z)

func samt(c: Color) -> StandardMaterial3D:
	var m := HdProps.material("Stoff_Sessel").duplicate() as StandardMaterial3D
	m.albedo_color = c
	return m

func _bauen(h: String) -> void:
	if gebaut.has(h):
		return
	gebaut[h] = true
	var room := "haus_" + h
	var R: Rect2 = Annex.ROOMS[room].r
	var hoch: float = Annex.ROOMS[room].h
	var d: Dictionary = HAUS[h]
	var M: Dictionary = an.M
	an.shell(room, M.wood if h in ["g", "h"] else M.slab, M.stone if h != "s" else M.stone_dark, M.wood_dark if h != "s" else M.stone_dark)
	an.raumlicht(room, d.licht, 0.95, [[_p(h, -2.5, 5.0, hoch * 0.7), 1.3, 9.0, Color(1.0, 0.72, 0.44) if h != "s" else Color(0.55, 1.0, 0.72)], [_p(h, 3.5, 6.0, hoch * 0.7), 1.1, 8.5, Color(1.0, 0.72, 0.44) if h != "s" else Color(0.55, 1.0, 0.72)]])
	an.leisten(room, M.trim if h != "s" else M.trim_dark, M.wood_dark if h != "r" else null)
	an.teppich(_p(h, 0.0, 3.5, 0.012), 4.6, 3.6, PI / 2, d.farbe * 0.8, d.bord * 0.7)
	an.teppich(_p(h, -3.9, 8.2, 0.012), 2.8, 2.4, 0.0, d.farbe * 0.65, d.bord * 0.6)
	# Kamin mit Feuer
	an.solid(R.get_center().x - 0.8, R.get_center().x + 0.8, R.position.y, R.position.y + 0.7, 0.0, 1.4, null)
	an.pr("Kamin", _p(h, 0, 0))
	HdProps.holzfeuer(an, _p(h, 0, 0.30, Y0 + 0.16), Vector2(0.30, 0.12), 0.55, 34)
	var fl := OmniLight3D.new()
	fl.position = _p(h, 0, 0.95, Y0 + 0.6)
	fl.light_color = Color(1.0, 0.56, 0.24) if h != "s" else Color(0.5, 1.0, 0.45)
	fl.light_energy = 1.5
	fl.omni_range = 6.0
	fl.shadow_enabled = true
	an.add_child(fl)
	# Sitzecke
	var stoff := samt(d.farbe * (1.15 if h != "s" else 1.4))
	var po := { "mat": { "Polster": stoff, "Stoff_Sessel": stoff } }
	_moebel("Sofa", _p(h, 0.0, 4.3), PI, po)
	_moebel("Ohrensessel", _p(h, -2.2, 2.7), PI / 2 + 0.35, po)
	_moebel("Ohrensessel", _p(h, 2.2, 2.7), -PI / 2 - 0.35, po)
	_moebel("Lesetisch", _p(h, -3.9, 8.2), 0.0, { "size": Vector3(1.8, 0.76, 0.95) })
	an.pr("Leselampe", _p(h, -4.4, 8.15, 0.76))
	an.pr("Buch_Offen", _p(h, -3.6, 8.3, 0.765), 0.4)
	an.pr("Tintenfass", _p(h, -3.1, 8.05, 0.765))
	an.pr("Pergamente", _p(h, -3.95, 8.45, 0.765), 1.2)
	for q in [[-4.35, 9.0, PI], [-3.45, 7.4, 0.0]]:
		an.pr("Stuhl_Polster", _p(h, q[0], q[1]), q[2], { "mat": { "Stoff_Rot": stoff } })
	# Regale, Brett, Banner
	for k in 2:
		_moebel("Buecherregal_Wand", _p(h, -6.25, 3.6 + k * 2.1), PI / 2, { "size": Vector3(2.06, minf(2.9, hoch - 0.5), 0.49) })
	an.pr("Pinnwand", _p(h, 6.47, 7.6, 1.65), -PI / 2)
	for k in 5:
		an.pr("Zettel_%d" % (k % 3), _p(h, 6.42, 7.25 + (k % 3) * 0.36, 1.95 - (k / 3) * 0.37), -PI / 2)
	for s in [-1.0, 1.0]:
		an.pr("Hallenbanner_" + h, _p(h, s * 2.5, 0.08, minf(hoch - 0.35, 3.9)), 0.0, { "scale": 0.62 if h != "h" else 0.55 })
		an.torch(_p(h, s * 4.6, 0.25, minf(2.4, hoch - 1.0)), false, 0.0)
	an.kerze(_p(h, 0.55, 0.35, 1.38))
	an.kerze(_p(h, -0.55, 0.35, 1.38))
	# Tür nach draußen
	an.door_mesh(_p(h, 0.0, R.size.y - 0.06), PI, 1.3, 2.3, "treppen")
	# Verstecke
	an.pr("Schultasche", _p(h, -5.2, 8.9), 0.6, { "scale": 1.25 })
	an.pr("Truhe", _p(h, 5.9, 4.2), -PI / 2, { "size": Vector3(0.95, 0.55, 0.55) })
	an.pr("Nachttisch", _p(h, 5.95, 1.0), -PI / 2, { "scale": 1.15 })
	# was nur dieses Haus hat
	match h:
		"g":
			an.pr("Loewenfell", _p(h, 0.0, 1.95, 0.02), 0.0, { "scale": 0.95 })
			var pr_: MeshInstance3D = an.pr("Portraet_0", _p(h, 0.0, 0.10, 2.35), 0.0, { "scale": 1.15 })
			pr_.set_meta("t", "")
			for k in 3:
				an.pr("Portraet_0", _p(h, 6.46, 2.0 + k * 1.5, 2.6 - (k % 2) * 0.4), -PI / 2, { "scale": 0.8 })
			_moebel("Fass", _p(h, 5.7, 9.7), 0.0, {})
			an.pr("Schulbesen", _p(h, 6.1, 9.0), 0.0).rotation = Vector3(0, 0, 0.12)
		"r":
			an.pr("Globus", _p(h, 4.6, 7.0), 0.4, { "scale": 1.2 })
			an.pr("Teleskop", _p(h, 4.4, 9.4), 2.4)
			_moebel("Buecherregal_Wand", _p(h, -6.25, 7.8), PI / 2, { "size": Vector3(2.06, 2.9, 0.49) })
			_sternendecke(h, hoch)
		"h":
			for q in [[5.6, 9.8, 1.0], [4.9, 10.1, 0.8], [-6.0, 10.2, 1.1], [3.2, 0.5, 0.9]]:
				an.pr("Topf_Alraune", _p(h, q[0], q[1]), q[0], { "scale": 1.5 * q[2] })
				an.add_child(HdPlants.make("Busch_B", _p(h, q[0], q[1], Y0 + 0.42 * q[2]), q[0] * 3.0, 0.42 * q[2]))
			_moebel("Saftfass", _p(h, -5.8, 1.0), PI / 2, { "scale": 0.8 })
		"s":
			for k in 3:
				_seefenster(_p(h, 6.49, 2.3 + k * 2.7, 2.35))
			an.pr("Kerkerpfeiler", _p(h, -5.6, 9.9), 0.0, { "size": Vector3(0.8, hoch, 0.8) })
			_moebel("Lesetisch", _p(h, 4.0, 8.6), PI / 2, { "size": Vector3(1.2, 0.74, 0.8) })
			an.pr("Schach_Koenig", _p(h, 4.1, 8.5, 0.74), 0.0, { "size": Vector3(0.12, 0.26, 0.12) })
			an.pr("Schach_Dame", _p(h, 3.8, 8.9, 0.74), 0.0, { "size": Vector3(0.12, 0.24, 0.12) })
	an.add_door(_p(h, 0.0, R.size.y - 0.7, Y0), "Hinausschleichen", HAUS[h].vor, HAUS[h].blick)

func _moebel(n: String, p: Vector3, yaw: float, o: Dictionary) -> void:
	Annex.fest(an.pr(n, p, yaw, o))

func _sternendecke(h: String, hoch: float) -> void:          # nachtblaue Decke mit goldenen Sternen
	var R: Rect2 = Annex.ROOMS["haus_" + h].r
	var c := R.get_center()
	an.deco(Vector3(c.x, hoch - 0.02, c.y), Vector3(R.size.x, 0.03, R.size.y), an.st.col_mat(Color(0.015, 0.025, 0.09), 0.9))
	var q := QuadMesh.new()
	q.size = Vector2(0.05, 0.05)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(1.0, 0.86, 0.5)
	q.material = m
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = q
	mm.instance_count = 170
	var rng := RandomNumberGenerator.new()
	rng.seed = 990
	for i in 170:
		var s := rng.randf_range(0.4, 1.5)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.RIGHT, PI / 2) * Basis(Vector3.BACK, rng.randf() * TAU) * Basis.from_scale(Vector3.ONE * s), Vector3(rng.randf_range(R.position.x + 0.2, R.end.x - 0.2), Y0 + hoch - 0.045, rng.randf_range(R.position.y + 0.2, R.end.y - 0.2))))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	an.add_child(mi)

func _seefenster(p: Vector3) -> void:                        # Blick in den Schwarzen See
	var n := Node3D.new()
	an.add_child(n)
	n.position = p + Vector3(0, Y0, 0)
	n.rotation.y = -PI / 2
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(1.5, 2.0)
	q.mesh = qm
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/seefenster.gdshader")
	m.set_shader_parameter("saat", p.z)
	q.material_override = m
	n.add_child(q)
	var eisen: Material = an.M.trim_dark
	for s in [-1.0, 1.0]:
		an.deco(Vector3(s * 0.80, 0, 0.05), Vector3(0.12, 2.24, 0.14), eisen, n)
		an.deco(Vector3(0, s * 1.06, 0.05), Vector3(1.72, 0.12, 0.14), eisen, n)
	for k in 2:
		an.deco(Vector3(-0.25 + k * 0.5, 0, 0.02), Vector3(0.035, 2.0, 0.03), an.M.iron, n)
	for k in 3:
		an.deco(Vector3(0, -0.5 + k * 0.5, 0.02), Vector3(1.5, 0.035, 0.03), an.M.iron, n)
	var l := OmniLight3D.new()
	l.light_color = Color(0.35, 0.95, 0.68)
	l.light_energy = 0.7
	l.omni_range = 4.0
	l.position = Vector3(0, 0, 0.7)
	n.add_child(l)

# ---------------- Drinnen ----------------
func hinein(h: String) -> void:
	g.control_lock = true
	await g.ui.fade(1.0, 0.3)
	_bauen(h)
	await g.get_tree().process_frame
	await g.get_tree().process_frame
	var R: Rect2 = Annex.ROOMS["haus_" + h].r
	await an.travel(_p(h, 0.0, R.size.y - 1.3, Y0), PI)
	_zu(h)
	drin = h
	verdacht = 0.0
	_belegen(h)
	if not buch().has("war_" + h):
		buch()["war_" + h] = true
		g.ui.show_card("Verboten für Hausmeister", HAUS[h].titel, "Drei Verstecke. Ein Vertrauensschüler. Null Erlaubnis.", 2.6)
	g.ui.tip("Schleichen und hinter Möbeln ducken. Sieht dich der Vertrauensschüler zu lange, fliegst du raus.", 6.0)

func _belegen(h: String) -> void:
	_raeumen()
	drin = h
	var orte := [_p(h, -4.8, 9.6, Y0), _p(h, 4.9, 4.2, Y0), _p(h, 5.0, 1.0, Y0)]
	for i in 3:
		var key := "haus_%s_%d" % [h, i]
		if g.day_done.has(key):
			continue
		var i_ := i
		dinge.append(g.add_interact({ "pos": orte[i], "r": 1.25, "who": "filch", "extra": true, "hold": 2.0, "label": FAECHER[i][1], "sound": "paper", "on_done": func():
			g.day_done[key] = 1
			_beute(h, i_) }))
	# Vertrauensschüler: läuft seine Runde, nachts mit schlechterer Sicht; tags sitzen zwei Schüler am Kamin
	var nacht: bool = g.dark_level
	var n: Npc = g.make_npc({ "g": "s0", "r": "s3", "h": "s5", "s": "s6" }[h], _p(h, 3.4, 5.6, Y0), 0.0, "student")
	n.look_range = 0.0
	wachen.append({ "npc": n, "wege": [_p(h, 3.6, 6.2, Y0), _p(h, 3.9, 2.0, Y0), _p(h, 3.6, 6.2, Y0), _p(h, 1.0, 8.6, Y0), _p(h, -2.0, 6.3, Y0), _p(h, -4.6, 6.0, Y0), _p(h, -2.0, 6.3, Y0), _p(h, 1.0, 8.6, Y0)],
		"i": 0, "warte": 3.5, "weit": 4.6 if nacht else 5.8, "winkel": 0.72, "laeuft": true })
	if not nacht:
		for k in 2:
			var s: Npc = g.make_npc("s%d" % ((hash(h) + k * 3 + 1) % 8), _p(h, -0.8 + k * 1.5, 1.75, Y0), 0.0, "student")
			s.face(PI / 2 if k == 0 else -PI / 2)
			s.look_range = 0.0
			s.rig.idle_type = "talk" if k == 0 else "listen"
			wachen.append({ "npc": s, "wege": [], "i": 0, "warte": 0.0, "weit": 3.0, "winkel": 0.5, "laeuft": false })

func _raeumen() -> void:
	for it in dinge:
		g.remove_interact(it)
	dinge.clear()
	for w in wachen:
		if is_instance_valid(w.npc):
			w.npc.queue_free()
	wachen.clear()
	drin = ""
	verdacht = 0.0
	if balken_box:
		balken_box.visible = false

func _beute(h: String, i: int) -> void:
	var b := buch()
	if i == 2 and not b.has(h):                              # die Trophäe des Hauses, einmal im Spiel
		b[h] = true
		g.add_sickel(8)
		g.audio.play("pickup", -5.0, 0.8)
		g.bubble(g.filch, SCHATZ[h][1], 3.4, 2.25)
		g.ui.toast("Eingesackt: [b]%s[/b]  (+8 Sickel vom Schwarzmarkt)" % SCHATZ[h][0], 3.4)
		if b.has("g") and b.has("r") and b.has("h") and b.has("s"):
			g.erfolge.gib("haeuser")
		return
	var out: Array = []
	var a: String = Funde.ZUFALL.pick_random()
	g.add_conf(1, a)
	out.append(Funde.ARTEN[a][0])
	if randf() < 0.45:
		var id: String = Ruf.STUDENT_LOOT.pick_random()
		g.add_item(id, 1)
		out.append(Ruf.thing_name(id))
	if randf() < 0.5:
		var s := randi_range(1, 4)
		g.add_sickel(s)
		out.append("%d Sickel" % s)
	g.audio.play("pickup", -8.0, 0.9)
	g.ui.toast("Konfisziert: " + ", ".join(out), 2.6)

func sieht(w: Dictionary) -> float:                           # 0 = nein, sonst wie deutlich
	var n: Npc = w.npc
	var F: Vector3 = g.filch.global_position
	var v := F - n.global_position
	v.y = 0.0
	var d := v.length()
	var weit: float = w.weit * (0.72 if g.filch.sneaking else 1.0) * g.schwer(0.8, 1.2)
	if d > weit:
		return 0.0
	if d > 0.9 and absf(wrapf(atan2(v.x, v.z) - n.yaw, -PI, PI)) > float(w.winkel):
		return 0.0
	var q := PhysicsRayQueryParameters3D.create(n.global_position + Vector3.UP * 1.5, F + Vector3.UP * (0.7 if g.filch.sneaking else 1.4), 1)
	if not get_world_3d().direct_space_state.intersect_ray(q).is_empty():
		return 0.0
	return 1.25 - d / weit

func _process(dt: float) -> void:
	if g == null or an == null:
		return
	if g.day != tag:
		tag = g.day
		_neue_zettel()
	if drin == "":
		return
	if an.zone != "haus_" + drin and not g.control_lock:       # hinaus durch die Tür oder sonst wie weg
		_raeumen()
		return
	if g.ui.dialog_active or g.in_cine or gerade or g.control_lock:
		return
	for w in wachen:
		if not w.laeuft or not is_instance_valid(w.npc) or not w.npc.arrived():
			continue
		w.warte -= dt
		if w.warte <= 0.0:
			w.i = (w.i + 1) % w.wege.size()
			w.warte = randf_range(0.6, 2.4)
			w.npc.go([w.wege[w.i]], 1.0)
	var s := 0.0
	if not g.ruf.cloaked():
		for w in wachen:
			if is_instance_valid(w.npc):
				s = maxf(s, sieht(w))
		if s <= 0.0 and g.filch.speed > 3.2 and wachen[0].npc.global_position.distance_to(g.filch.global_position) < 7.0:
			s = 0.35                                          # Rennen hört man
	var alt := verdacht
	verdacht = clampf(verdacht + (dt * 0.95 * s if s > 0.0 else -dt * 0.22), 0.0, 1.0)
	balken.value = verdacht
	balken_box.visible = verdacht > 0.02
	if alt < 0.35 and verdacht >= 0.35:
		g.bubble(wachen[0].npc, "Hm? Ist da wer?", 1.8, 2.2)
	if verdacht >= 1.0:
		_ertappt()

func _ertappt() -> void:
	var h := drin
	gerade = true
	g.control_lock = true
	g.day_done["haus_raus_" + h] = 1
	g.audio.play("alert", -6.0)
	var n: Npc = wachen[0].npc
	n.path.clear()
	n.face_point(g.filch.global_position)
	g.bubble(n, ERTAPPT.pick_random(), 2.4, 2.2)
	await g.wait(1.8)
	g.bubble(g.filch, ["Ich … suche den Lichtschalter.", "Kontrolle! Alles in Ordnung! Weitermachen!", "Das ist gar nicht das Klo?"].pick_random(), 2.0, 2.25)
	await g.wait(1.6)
	await an.travel(HAUS[h].vor, HAUS[h].blick)
	_raeumen()
	g.add_ansehen(-2, "Im Gemeinschaftsraum erwischt")
	g.ruf.nudge("schueler", -1.5)
	g.control_lock = false
	gerade = false

# ---------------- Passwortzettel ----------------
const ZETTEL := { "g": [Vector3(14.0, Y0, 6.0), Vector3(35.0, Y0 + 5.0, 3.0), Vector3(11.0, Y0 + 10.0, 17.0), Vector3(22.5, Y0 + 15.0, 21.5)],
	"s": [Vector3(-22.0, Y0, 16.0), Vector3(-19.0, Y0, 4.0), Vector3(-23.0, Y0, -4.0)] }
func _neue_zettel() -> void:
	for h in zettel:
		if zettel[h].it != null:
			g.remove_interact(zettel[h].it)
		if is_instance_valid(zettel[h].node):
			zettel[h].node.queue_free()
	zettel.clear()
	if not offen():
		return
	for h in ["g", "s"]:
		if g.day_done.has("haus_zettel_" + h):
			continue
		var l: Array = ZETTEL[h]
		var p: Vector3 = l[(g.day * 7 + 1) % l.size()]
		var n := HdProps.make("Zettel_1", p + Vector3(0, 0.015, 0), 0.0)
		n.rotation = Vector3(-PI / 2, g.day * 1.7, 0)
		add_child(n)
		var e := { "node": n, "it": null }
		e.it = g.add_interact({ "pos": p, "r": 1.0, "who": "any", "extra": true, "label": "Zettel aufheben", "sound": "paper", "on_done": func():
			e.it = null
			n.queue_free()
			g.day_done["haus_zettel_" + h] = 1
			g.ui.toast("%s\n[b]„%s“[/b]\n[font_size=18]%s[/font_size]" % ["Ein Zettel in Krakelschrift: „PASSWORT HEUTE (nicht verlieren, Neville!!)“" if h == "g" else "Ein fettiger Zettel: „Paswort, C.“", wort(h),
				"Für die fette Dame, Treppenhaus, 4. Absatz." if h == "g" else "Für die kahle Wand im Kerker."], 5.0) })
		zettel[h] = e
