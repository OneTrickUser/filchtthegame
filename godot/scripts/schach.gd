# Zauberschach auf McGonagalls Riesenbrett (freies Spiel ab Jahr 2): dritter Stock, durch die Falltür. Echte Regeln, sechs Gegner,
# geschlagene Figuren gehen wirklich zu Bruch (Hammer, Bruchstücke, Magnet: schach_bruch.gd). Einmal je Partie läuft Mrs. Norris übers Brett.
class_name Schach
extends Node3D

const TUER := Verboten.FALLTUER + Vector3(-1.1, 0.02, 0)
const PROBE := Vector3(282.0, Annex.Y0, -2.0)            # Jahr 1: vor der Tür „Verwandlung“ im Klassenflur
const Q := 1.3                                        # Feldbreite
const TOP := 0.10
const STAND := Vector3(-3.2, 0.12, Q * 4 + 1.15)      # da steht Filch während der Partie
const NAMEN := ["", "Schach_Bauer", "Schach_Springer", "Schach_Laeufer", "Schach_Turm", "Schach_Dame", "Schach_Koenig"]
const KURZ := ["", "", "S", "L", "T", "D", "K"]
const GEGNER := [
	{ "id": "norris", "name": "Mrs. Norris", "datei": "", "tiefe": 1, "ms": 300, "wackel": 260,
		"hallo": [["filch", "Du und ich, meine Süße. Schwarz steht dir."], ["norris", "Mrr."], ["koenig", "Der Gegner ist eine KATZE?"], ["filch", "Vorsicht. Sie denkt drei Züge voraus. An Fisch."]],
		"schlag": ["Mrau!", "(Sie hat ihn einfach umgeschubst.)", "Mrr."], "autsch": ["Fffft!", "(Sie tut, als wäre das Absicht.)"], "schach": ["(Sie starrt den König an. Der König schwitzt.)"],
		"sieg": [["norris", "Mrrau!"], ["filch", "Verloren. Gegen dich. Das bleibt UNTER UNS."]], "nieder": [["norris", "…"], ["filch", "Nicht traurig sein. Es gibt Fisch."], ["norris", "Mrr."]] },
	{ "id": "neville", "name": "Neville Longbottom", "datei": "g_neville", "tiefe": 1, "ms": 400, "wackel": 110,
		"hallo": [["neville", "Ich … ich hab mich nur verlaufen, Mr. Filch!"], ["filch", "Durch eine FALLTÜR?"], ["neville", "Ich falle öfter mal irgendwo durch."], ["filch", "Dann setz dich. Schwarz. Und nichts anfassen, was dir nicht gehört."]],
		"schlag": ["Oh! Entschuldigung!", "Darf ich das wirklich nehmen?", "Tut mir leid, tut mir leid!"], "autsch": ["Den mochte ich gern.", "Oma sagt immer, ich passe nicht auf."], "schach": ["Ist das … Schach? Ich glaub, das ist Schach!"],
		"sieg": [["neville", "Ich hab … GEWONNEN? Wirklich?"], ["filch", "Erzähl das NIEMANDEM."], ["neville", "Darf ich es Trevor erzählen?"], ["filch", "Der Kröte. Und sonst keinem."]], "nieder": [["neville", "Das war schön, Mr. Filch. Sie haben fast gar nicht geschrien."], ["filch", "… Raus."]] },
	{ "id": "hagrid", "name": "Rubeus Hagrid", "datei": "g_hagrid", "tiefe": 2, "ms": 900, "wackel": 90,
		"hallo": [["hagrid", "Riesenschach! Endlich mal Figuren in meiner Größe!"], ["filch", "Nichts AUFESSEN, Hagrid."], ["hagrid", "Das war EINMAL. Und es sah aus wie ein Felsenkeks."]],
		"schlag": ["Hoppla. Zu fest.", "Den hab ich nur angestupst!", "Das kann man kleben."], "autsch": ["Armer Kerl. War noch so jung.", "He! Den hatte ich Fritz getauft!"], "schach": ["Schach! Glaub ich. Is' doch Schach, oder?"],
		"sieg": [["hagrid", "Hätt ich nich sagen sollen, aber: Ich hab heimlich geübt. Mit Fang."], ["filch", "Der HUND spielt Schach?"], ["hagrid", "Er gewinnt meistens."]], "nieder": [["hagrid", "Gut gespielt, Argus. Tasse Tee?"], ["filch", "Ist da Fell drin?"], ["hagrid", "Bisschen."]] },
	{ "id": "hermine", "name": "Hermine Granger", "datei": "g_hermine", "tiefe": 2, "ms": 1500, "wackel": 28,
		"hallo": [["hermine", "Ich habe alle vier Bände von „Schach für Hexen“ gelesen."], ["filch", "Und?"], ["hermine", "Ron schlägt mich trotzdem. Es ist zum Verrücktwerden."], ["filch", "Bücher haben eben keine Bauern."]],
		"schlag": ["Seite 212.", "Das nennt man eine Gabel. Glaube ich.", "Logisch."], "autsch": ["Das stand NICHT im Buch!", "Moment. MOMENT. Noch mal zurück?"], "schach": ["Schach. Man muss es ansagen. Steht in der Schulordnung."],
		"sieg": [["hermine", "Oh! Das muss ich sofort Ron erzählen!"], ["filch", "Ich schreib dich auf. Wegen … LÄCHELNS."]], "nieder": [["hermine", "Könnten wir die Partie noch einmal durchgehen? Zug für Zug? Ich habe mitgeschrieben."], ["filch", "NEIN."]] },
	{ "id": "mcgonagall", "name": "Professor McGonagall", "datei": "g_mcgonagall", "tiefe": 3, "ms": 2600, "wackel": 10,
		"hallo": [["mcgonagall", "Sie wissen, dass diese Figuren MIR gehören, Argus?"], ["filch", "Ich staube sie ab, Professor. Eine nach der anderen. Mit dem Läufer."], ["mcgonagall", "Dann wollen wir sehen, ob Sie auch wissen, wie er zieht."]],
		"schlag": ["Unaufmerksam, Argus.", "Zehn Punkte Abzug.", "Das habe ich vor vier Zügen kommen sehen."], "autsch": ["Hm. Nicht schlecht.", "Den stellen Sie nachher wieder zusammen."], "schach": ["Schach, Argus."],
		"sieg": [["mcgonagall", "Matt. Sie haben sich wacker geschlagen, Argus."], ["filch", "Wacker? WACKER sagt man zu HUNDEN."]], "nieder": [["mcgonagall", "Ich verliere nicht oft, Argus."], ["filch", "Ich gewinne nicht oft, Professor."], ["mcgonagall", "Dann sollten wir das beide genießen. Keks?"]] },
	{ "id": "ron", "name": "Ron Weasley", "datei": "g_ron", "tiefe": 5, "ms": 4500, "wackel": 3,
		"hallo": [["ron", "Hier hab ich mal ein Pferd geritten. Aus Stein. Und dann hat mich die Dame k. o. geschlagen."], ["filch", "Und wer hat hinterher AUFGEKEHRT?"], ["ron", "… Sie?"], ["filch", "ICH. Setz dich, Weasley. Jetzt kehre ich DICH auf."]],
		"schlag": ["So spielt man das.", "Das tut weh, oder?", "Ich kenn die Figuren. Die mögen mich."], "autsch": ["Das war ein Opfer. Absicht. Ehrlich.", "Nicht schlecht für einen Hausmeister."], "schach": ["Schach. Und zwar so richtig."],
		"sieg": [["ron", "Schachmatt! Weasley ist unser KÖNIG!"], ["filch", "Fünfzig Punkte Abzug für SINGEN."]], "nieder": [["ron", "Das … das kann gar nicht sein. Nochmal! Sofort!"], ["filch", "Tja, Weasley. Fünfundzwanzig Jahre Staubwischen. Man lernt die Figuren KENNEN."], ["koenig", "Hoch lebe der Hausmeister!"]] }]
const KOENIG_AUTSCH := { 1: ["Einer für alle!", "Er war NUR ein Bauer. Aber er war MEIN Bauer!"], 2: ["Mein PFERD! Mein Königreich ohne Pferd!"], 3: ["Der Bischof! Wer hält jetzt die Predigt?"], 4: ["Der Turm! Da waren meine SOCKEN drin!"], 5: ["Meine FRAU!! … Also. Weitermachen."] }
const KOENIG_JA := ["Hab ich ihm GESAGT, dass er das tun soll.", "Prächtig! Er fege weiter!", "Auf sie! Aber mit Würde!"]

var g
var fr
var an
var M0 := Vector3.ZERO
var steht := false
var spiel := false
var r := SchachRegeln.new()
var fig := {}                    # Feld → Node3D
var brett: Node3D
var zeiger := 20
var gewaehlt := -1
var ziele: Array = []
var marken: Array = []
var licht_letzt: Array = []
var rahmen: MeshInstance3D
var laeuft_zug := false
var faden: Thread
var ergebnis := -1
var denkt := false
var gegner: Dictionary = {}
var stufe := 0
var npc: Node3D
var katze_da := true
var mit_katze := false
var protokoll: Array = []
var esc_t := -9.0
var t := 0.0
var root: Control
var log_l: RichTextLabel
var info_l: Label
var spruch: Label
var spruch_box: PanelContainer
var bild_r: TextureRect
var spruch_t := 0.0
var knopf_katze: Button
var rng := RandomNumberGenerator.new()
var bruch: SchachBruch
var knopf_flick: Button

func setup(game, f) -> void:
	g = game
	fr = f
	an = f.annex
	name = "Schach"
	rng.randomize()
	if an == null:
		return
	var R: Rect2 = Annex.ROOMS.schach.r
	M0 = Vector3(R.get_center().x, Annex.Y0, R.get_center().y)
	if int(g.chapter) == 4:       # Jahr 1: unter der Falltür hat Filch nichts verloren, aber im Klassenzimmer für Verwandlung steht das Probestück
		g.add_interact({ "pos": PROBE, "r": 1.5, "who": "filch", "label": "Klassenzimmer Verwandlung (Riesenschach)", "sound": "door", "immer": true, "extra": true,
			"cond": func(): return da(), "on_done": func(): await _hinein() })
		return
	g.add_interact({ "pos": Verboten.FALLTUER, "r": 1.9, "who": "filch", "label": "Durch die Falltür (Riesenschach)", "sound": "clank", "immer": true, "extra": true,
		"cond": func(): return da(), "on_done": func(): await _hinein() })

func da() -> bool:
	return int(g.chapter) >= 4 and g.frei()

func buch() -> Dictionary:
	if not g.ruf.wege.has("schach"):
		g.ruf.wege["schach"] = { "stufe": 0, "n": 0, "siege": 0 }
	return g.ruf.wege["schach"]

func liste() -> Array:
	if an == null or not da():
		return []
	var b := buch()
	var s := int(b.stufe)
	return [{ "id": "schach", "title": "Zauberschach", "area": "annex", "status": "done" if s >= GEGNER.size() and g.day_done.has("schach") else "open", "pay": "8–28 Sickel je neuem Gegner", "spawn": Callable(),
		"desc": ("Im Klassenflur hinter der Tür „Verwandlung“ steht das Probestück von Professor McGonagalls Riesenschach. Abstauben. Und gewinnen.\n" if int(g.chapter) == 4 else "Dritter Stock, hinter „Betreten verboten“, unter der Falltür: Professor McGonagalls Riesenschach. Abstauben. Und gewinnen.\n") + ("Alle sechs geschlagen. Revanche jederzeit." if s >= GEGNER.size() else "Nächster Gegner: %s (%d von %d)." % [GEGNER[s].name, s + 1, GEGNER.size()]) }]

# ---------------- Saal ----------------
func _quader(p: Vector3, s: Vector3, m: Material, o: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = HdMat.box(s, 0.02)
	mi.material_override = m
	mi.position = p
	(o if o else self).add_child(mi)
	return mi

func _bauen() -> void:
	if steht:
		return
	steht = true
	position = M0
	var h: float = Annex.ROOMS.schach.h
	an.shell("schach", an.M.slab_dark, an.M.stone_dark, an.M.stone_dark)
	an.leisten("schach", an.M.trim_dark, an.M.wood_dark)
	an.raumlicht("schach", Color(0.30, 0.30, 0.36), 0.62)
	brett = Node3D.new()
	add_child(brett)
	bruch = SchachBruch.new(self)
	add_child(bruch)
	var hell := HdProps.material("Schach")
	var dunkel := HdProps.material("Schach_Schwarz")
	for l in 8:
		for z in 8:
			_quader(_feld_ort(z * 16 + l) - Vector3(0, 0.05, 0), Vector3(Q - 0.012, 0.10, Q - 0.012), dunkel if (l + z) % 2 == 0 else hell, brett)
	var rand := Q * 4 + 0.28
	for s in [-1.0, 1.0]:
		_quader(Vector3(0, 0.045, s * rand), Vector3(rand * 2 + 0.56, 0.13, 0.54), an.M.trim_dark, brett)
		_quader(Vector3(s * rand, 0.045, 0), Vector3(0.54, 0.13, rand * 2 - 0.56), an.M.trim_dark, brett)
	for i in 8:
		for q in [["abcdefgh"[i], Vector3((i - 3.5) * Q, 0.114, rand)], [str(i + 1), Vector3(-rand, 0.114, (3.5 - i) * Q)]]:
			var l3 := Label3D.new()
			l3.text = q[0]
			l3.font = load("res://fonts/IMFellEnglish.woff")
			l3.font_size = 96
			l3.pixel_size = 0.0036
			l3.outline_size = 0
			l3.shaded = true
			l3.modulate = Color(0.85, 0.68, 0.36)
			l3.position = q[1]
			l3.rotation.x = -PI / 2
			brett.add_child(l3)
	g.castle.add_box_collider({ "minX": M0.x - rand - 0.27, "maxX": M0.x + rand + 0.27, "minZ": M0.z - rand - 0.27, "maxZ": M0.z + rand + 0.27, "top": Annex.Y0 + 0.11, "bottom": Annex.Y0 }, true, 5)
	for x in [-8.9, 8.9]:                                    # Säulen, dahinter Fackeln an der Wand
		for z in [-8.4, -2.8, 2.8, 8.4]:
			add_child(HdProps.make("Saeule", Vector3(x, 0, z), 0.0, { "size": Vector3(1.15, h, 1.15) }))
			g.castle.add_box_collider({ "minX": M0.x + x - 0.45, "maxX": M0.x + x + 0.45, "minZ": M0.z + z - 0.45, "maxZ": M0.z + z + 0.45, "top": Annex.Y0 + h, "bottom": Annex.Y0 }, true, 5)
	for z in [-5.6, 0.0, 5.6]:
		for s in [-1.0, 1.0]:
			g.castle.add_torch(M0 + Vector3(s * 10.78, 2.7, z), false, s)
	for q in [[Vector3(0, 6.4, 0.5), Color(1.0, 0.80, 0.56), 2.6, 12.0, false], [Vector3(-5.5, 4.2, -5.5), Color(0.62, 0.74, 1.0), 1.1, 9.0, false], [Vector3(5.5, 4.2, 5.5), Color(1.0, 0.62, 0.34), 1.3, 9.0, false], [Vector3(0, 3.0, 9.6), Color(1.0, 0.72, 0.44), 1.2, 6.0, false]]:
		var ol := OmniLight3D.new()
		ol.position = q[0]
		ol.light_color = q[1]
		ol.light_energy = q[2]
		ol.omni_range = q[3]
		ol.light_specular = 0.4
		add_child(ol)
	var sp := SpotLight3D.new()                              # Schatten der Figuren
	sp.position = Vector3(-6.0, h - 0.7, 4.0)
	sp.light_color = Color(1.0, 0.84, 0.62)
	sp.light_energy = 7.0
	sp.spot_range = 17.0
	sp.spot_angle = 42.0
	sp.shadow_enabled = true
	sp.shadow_blur = 1.4
	add_child(sp)
	sp.look_at(M0 + Vector3(0.4, 0, -0.4))
	# Reste der Partie von 1992: gefallene Figuren und Schutt in den Ecken
	var alt := HdProps.material("Schach")
	var alt2 := HdProps.material("Schach_Schwarz")
	for q in [["Schach_Turm", Vector3(-7.5, 0.30, -9.9), Vector3(1.5, 0.3, 0.2), 1], ["Schach_Bauer", Vector3(-9.6, 0, -10.4), Vector3(0, 0.6, 0), 0], ["Schach_Laeufer", Vector3(7.4, 0.28, -10.3), Vector3(1.55, 1.2, 0), 0], ["Schach_Bauer", Vector3(9.5, 0.27, -9.6), Vector3(1.5, -0.7, 0), 1],
			["Schach_Springer", Vector3(-9.7, 0, 10.2), Vector3(0, 2.4, 0), 1]]:
		var o := HdProps.make(q[0], q[1], 0.0, { "mat": { "Schach": alt2 if q[3] else alt } })
		o.rotation = q[2]
		add_child(o)
	for q in [[Vector3(-8.6, 0, -10.2), 0.9], [Vector3(8.4, 0, -10.2), 1.0], [Vector3(9.7, 0, 10.2), 0.8]]:
		add_child(HdProps.make("Schutthaufen", q[0], (q[0] as Vector3).x, { "scale": q[1] }))
	for q in [["Eimer", Vector3(-6.9, 0, 9.9), 0.4], ["Kiste", Vector3(6.6, 0, 10.6), 0.2]]:
		add_child(HdProps.make(q[0], q[1], q[2]))
	# Leiter zur Falltür
	var holz: Material = an.M.wood
	for s in [-0.27, 0.27]:
		_quader(Vector3(s, h / 2, 11.45), Vector3(0.07, h, 0.09), holz)
	for i in 22:
		_quader(Vector3(0, 0.38 + i * 0.4, 11.45), Vector3(0.52, 0.045, 0.06), holz)
	add_child(HdProps.make("Falltuer", Vector3(0, h - 0.06, 10.9), 0.0))
	_stellen()
	g.add_interact({ "pos": M0 + Vector3(0, 0, 10.9), "r": 1.5, "who": "filch", "immer": true, "extra": true, "label": "Die Leiter hinauf", "cond": func(): return not spiel,
		"on_done": func(): await an.travel(PROBE if int(g.chapter) == 4 else TUER, -PI / 2) })
	g.add_interact({ "pos": M0 + Vector3(0, 0, Q * 4 + 1.3), "r": 1.9, "who": "filch", "immer": true, "label": func(): return "Eine Partie Zauberschach", "cond": func(): return not spiel,
		"on_done": func(): await _auswahl() })
	g.add_interact({ "pos": M0 + Vector3(-6.4, 0, 2.0), "r": 1.6, "who": "filch", "hold": 2.0, "extra": true, "label": "Figuren abstauben", "cond": func(): return not spiel and not g.day_done.has("schach_staub"), "on_done": func():
		g.day_done["schach_staub"] = 1
		g.add_sickel(3, "Abgestaubt")
		g.bubble(g.filch, ["Hinterm Ohr auch? HINTERM OHR AUCH.", "Zweiunddreißig Figuren. Und jede hat eine Meinung.", "Halt still. Das Pferd hält auch still."].pick_random(), 3.0, 2.25) })
	an.labels.append_array([["Brett", Vector2(M0.x, M0.z), 16, 0.0, "schach"], ["Leiter", Vector2(M0.x, M0.z + 10.8), 11, 0.0, "schach"]])

func _hinein() -> void:
	_bauen()
	await an.travel(M0 + Vector3(0, 0.05, 9.3), PI)
	var b := buch()
	if not b.has("da"):
		b["da"] = true
		await _bild_holen("koenig")
		await g.say([
			["filch", "Professor McGonagalls Probestück. Abstauben, hat sie gesagt. Das echte steht irgendwo, wo ich nicht hindarf." if int(g.chapter) == 4 else "So. Hier unten hab ich seit der Sache mit dem Stein nicht mehr gewischt."],
			["koenig", "ENDLICH! Der HAUSMEISTER! Bringt Er die Politur?"],
			["filch", "Das Schachbrett SPRICHT."],
			["koenig", "Das Schachbrett schweigt. ICH spreche. Seit Jahren steht mein Heer herum und setzt Staub an!"],
			["filch", "Dann halt still, ich hab einen Lappen."],
			["koenig", "Einen LAPPEN? Er führe uns in die SCHLACHT! Danach darf Er wischen."],
			["filch", "… Danach wird es RICHTIG was zu wischen geben, oder?"],
			["koenig", "Oh ja."]])

func _bild_holen(id: String) -> void:
	if g.ui.portraits.has(id):
		return
	if id == "koenig":
		await g.make_portraits([["koenig", "", 0.12, 0.46]])

func _feld_ort(q: int) -> Vector3:
	return Vector3(((q & 7) - 3.5) * Q, TOP, (3.5 - (q >> 4)) * Q)

func _figur(f: int, q: int, versatz: Array = []) -> Node3D:
	var n := Node3D.new()
	brett.add_child(n)
	n.position = _feld_ort(q)
	n.set_meta("f", f)
	if versatz.size() == 3:                                    # geflickt: Bruchstücke, die der Magnetismus zusammenhält
		n.set_meta("v", versatz)
		n.add_child(bruch.ganz(f, versatz))
		return n
	var mi := HdProps.make(NAMEN[absi(f)], Vector3.ZERO, PI if f > 0 else 0.0, { "mat": { "Schach": HdProps.material("Schach" if f > 0 else "Schach_Schwarz") } })
	n.add_child(mi)
	return n

func _stellen() -> void:                                      # Figuren zur aktuellen Stellung aufbauen
	for q in fig:
		if is_instance_valid(fig[q]):
			fig[q].queue_free()
	fig.clear()
	for z in 8:
		for l in 8:
			var q := z * 16 + l
			if r.b[q] != 0:
				fig[q] = _figur(r.b[q], q)

# ---------------- Partie ----------------
func _auswahl() -> void:
	if not bruch.haufen.is_empty() and not await _aufraeumen():
		return
	var b := buch()
	var s := int(b.stufe)
	var opts: Array = []
	for i in mini(s + 1, GEGNER.size()):
		opts.append("%s%s" % [GEGNER[i].name, "  (geschlagen)" if i < s else "  – neu"])
	opts.reverse()
	var c: int = await g.choose("Gegen wen?", opts, "[i]Weiß beginnt. Weiß ist Filch. Wer den schwarzen König matt setzt, bekommt den nächsten Gegner.[/i]\nAlle Regeln gelten, auch Rochade und en passant. Ein Bauer am Ende wird zur Dame.")
	if c < 0:
		return
	await partie(opts.size() - 1 - c)

func partie(i: int) -> void:
	stufe = i
	gegner = GEGNER[i]
	spiel = true
	g.control_lock = true
	await _bild_holen("koenig")
	await g.ui.fade(1.0, 0.35)
	bruch.neue_partie()
	r.aufstellen()
	_stellen()
	_npc_da()
	g.cine_begin()
	g.place_actor(g.filch, M0 + STAND, PI)
	_lampe(false)
	g.cine_shot(M0 + Vector3(-2.2, 2.3, 9.6), M0 + Vector3(0.6, 1.1, -5.5), 48.0)
	await g.ui.fade(0.0, 0.4)
	await g.ui.say(gegner.hallo)
	if not buch().has("hammer"):
		buch()["hammer"] = true
		await g.ui.say([["filch", "Und wenn wir einen erwischen, dann hauen die den um, ja? Wie bei den Zauberern?"], ["koenig", "Mein Heer SCHLÄGT nur auf Befehl eines ZAUBERERS. Er ist ein … nun. Er hat andere Qualitäten."],
			["filch", "Einen VORSCHLAGHAMMER hab ich."], ["koenig", "… Das wäre so eine."], ["filch", "Und wer setzt die hinterher wieder zusammen?"], ["koenig", "Zauberer sagen ‚Reparo‘."], ["filch", "Ich hab in jede Figur Eisenplatten geschraubt. Und einen MAGNETEN."], ["koenig", "In JEDE? Auch in … Darum klappere ich beim Rochieren."]])
	g.ui.letterbox(false, 0.2)
	_ui_bauen()
	_kamera(true)
	katze_da = i > 0
	mit_katze = false
	knopf_katze.visible = i > 0
	protokoll.clear()
	gewaehlt = -1
	zeiger = 20
	denkt = false
	laeuft_zug = false
	g.ui.choice_panel = root
	g.ui.choice_made.connect(_esc)
	if g.dev_mode == "":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_zeigen()
	am_brett = true

var am_brett := false
var _lampe_alt := 0

func _lampe(zurueck: bool) -> void:                              # beide Hände frei für Hammer und Magnet
	if not zurueck:
		_lampe_alt = g.filch.lantern_mode
	g.filch.set_lantern_mode(_lampe_alt if zurueck else 2)


func _npc_da() -> void:
	if gegner.datei == "":
		g.cat_pinned = true
		g.place_actor(g.cat, M0 + Vector3(0, 0.12, -Q * 4 - 0.35), 0.0)
		npc = null
	else:
		var n: Npc = g.make_npc(gegner.datei, M0 + Vector3(0, 0, -Q * 4 - 1.35), 0.0, "teacher" if gegner.id in ["mcgonagall", "hagrid"] else "student")
		n.look_target = g.filch
		n.look_range = 30.0
		n.turn_body = false
		npc = n
		g.cat_pinned = true
		g.place_actor(g.cat, M0 + Vector3(2.6, 0.12, Q * 4 + 0.35), PI)

func _kamera(sofort := false) -> void:
	var a := M0 + Vector3(0, 8.3, 8.9)
	var b := M0 + Vector3(0, 0.1, 0.55)
	if sofort:
		g.cine_shot(a, b, 47.0)
	else:
		kam = 1.0

var kam := 0.0

func _esc(i: int) -> void:
	if i != -1 or not am_brett:
		return
	if bruch.spielt:
		bruch.abbruch = true
		return
	if gewaehlt >= 0:
		_abwaehlen()
	elif t - esc_t < 3.0:
		_schluss("auf")
	else:
		esc_t = t
		_sagt("Aufgeben? Dann noch einmal Esc.", "filch")

func _ui_bauen() -> void:
	var ui: GameUI = g.ui
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.full.add_child(root)
	var p := PanelContainer.new()                              # links oben: wer ist dran
	p.add_theme_stylebox_override("panel", ui.dark(0.82))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(p, Control.PRESET_TOP_LEFT, 26, 26, 356, 96)
	root.add_child(p)
	info_l = ui.lbl(22, Color(0.97, 0.91, 0.76), ui.font_b)
	info_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_l.custom_minimum_size = Vector2(300, 0)
	p.add_child(info_l)
	var lp := PanelContainer.new()                             # rechts: Mitschrift
	lp.add_theme_stylebox_override("panel", ui.parchment(0.94))
	lp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(lp, Control.PRESET_TOP_RIGHT, -276, 26, -26, 420)
	root.add_child(lp)
	log_l = RichTextLabel.new()
	log_l.bbcode_enabled = true
	log_l.scroll_active = false
	log_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	log_l.custom_minimum_size = Vector2(200, 360)
	log_l.add_theme_font_override("normal_font", ui.font_r)
	log_l.add_theme_font_override("bold_font", ui.font_b)
	log_l.add_theme_font_size_override("normal_font_size", 19)
	log_l.add_theme_font_size_override("bold_font_size", 21)
	log_l.add_theme_color_override("default_color", Color(0.2, 0.13, 0.08))
	lp.add_child(log_l)
	spruch_box = PanelContainer.new()                          # unten links: Spruch mit Bild
	spruch_box.add_theme_stylebox_override("panel", ui.dark(0.86))
	spruch_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(spruch_box, Control.PRESET_BOTTOM_LEFT, 26, -190, 486, -70)
	spruch_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	root.add_child(spruch_box)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	spruch_box.add_child(hb)
	bild_r = TextureRect.new()
	bild_r.custom_minimum_size = Vector2(78, 78)
	bild_r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bild_r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	hb.add_child(bild_r)
	spruch = ui.lbl(20, Color(0.97, 0.92, 0.8), ui.font_i)
	spruch.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	spruch.custom_minimum_size = Vector2(330, 0)
	spruch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(spruch)
	spruch_box.visible = false
	knopf_katze = ui.button("Mrs. Norris läuft übers Brett", "")
	knopf_katze.add_theme_font_size_override("font_size", 19)
	knopf_katze.custom_minimum_size = Vector2(320, 44)
	knopf_katze.focus_mode = Control.FOCUS_NONE
	ui.place(knopf_katze, Control.PRESET_BOTTOM_RIGHT, -346, -86, -26, -38)
	knopf_katze.pressed.connect(func(): katzenzug())
	root.add_child(knopf_katze)
	knopf_flick = ui.button("", "")
	knopf_flick.add_theme_font_size_override("font_size", 19)
	knopf_flick.custom_minimum_size = Vector2(320, 44)
	knopf_flick.focus_mode = Control.FOCUS_NONE
	ui.place(knopf_flick, Control.PRESET_BOTTOM_RIGHT, -346, -142, -26, -94)
	knopf_flick.pressed.connect(func(): flickzug())
	root.add_child(knopf_flick)
	var hp := PanelContainer.new()
	hp.add_theme_stylebox_override("panel", ui.dark(0.72))
	hp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(hp, Control.PRESET_CENTER_BOTTOM, -400, -46, 400, -8)
	root.add_child(hp)
	var hl: Label = ui.lbl(17, Color(0.95, 0.89, 0.75))
	ui.outline(hl, 5)
	hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hl.text = "Figur anklicken, Feld anklicken   ·   oder Pfeiltasten + Enter   ·   K: Katze   ·   F: Figur flicken   ·   Esc: aufgeben"
	hp.add_child(hl)

func _sagt(s: String, wer: String) -> void:
	if spruch == null:
		return
	spruch.text = s if s.begins_with("(") else "„%s“" % s
	var tx: Texture2D = g.ui.portraits.get(wer)
	bild_r.texture = tx
	bild_r.visible = tx != null
	spruch_box.visible = true
	spruch_t = 4.5

func _zeigen() -> void:
	if root == null:
		return
	var s := r.im_schach(r.am_zug)
	info_l.text = "%s\n%s" % ["Weiß: Filch" if r.am_zug == 1 else "Schwarz: " + String(gegner.name), ("SCHACH! " if s else "") + ("Du bist dran." if r.am_zug == 1 else "denkt nach …")]
	var tx := "[b]Mitschrift[/b]\n"
	var start := maxi(0, (protokoll.size() - 1) / 2 - 11) * 2
	for i in range(start, protokoll.size(), 2):
		tx += "%d.  %s   %s\n" % [i / 2 + 1, protokoll[i], protokoll[i + 1] if i + 1 < protokoll.size() else ""]
	log_l.text = tx
	knopf_katze.disabled = not katze_da or r.am_zug != 1 or laeuft_zug
	knopf_flick.text = "Figur flicken: noch %d×" % bruch.vorrat()
	knopf_flick.disabled = r.am_zug != 1 or laeuft_zug or s or _flick_wahl().is_empty()
	_marken()

func _marken() -> void:
	for m in marken:
		m.queue_free()
	marken.clear()
	for q in licht_letzt:
		_marke(q, Color(1.0, 0.78, 0.30, 0.22), 0.0)
	if gewaehlt >= 0:
		_marke(gewaehlt, Color(1.0, 0.85, 0.35, 0.55), 0.0)
		for z in ziele:
			var q: int = (z >> 7) & 127
			_marke(q, Color(1.0, 0.25, 0.15, 0.60) if r.b[q] != 0 or z >> 14 == 2 else Color(0.35, 1.0, 0.45, 0.50), 0.0 if r.b[q] != 0 else 0.55)
	if r.im_schach(r.am_zug):
		_marke(r.kw if r.am_zug == 1 else r.ks, Color(1.0, 0.1, 0.05, 0.55), 0.0)

func _marke(q: int, c: Color, rund: float) -> void:
	var mi := MeshInstance3D.new()
	if rund > 0.0:
		var cy := CylinderMesh.new()
		cy.top_radius = Q * 0.24
		cy.bottom_radius = Q * 0.24
		cy.height = 0.012
		mi.mesh = cy
	else:
		var bm := BoxMesh.new()
		bm.size = Vector3(Q - 0.06, 0.012, Q - 0.06)
		mi.mesh = bm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = c
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = _feld_ort(q) + Vector3(0, 0.008 + marken.size() * 0.0006, 0)
	brett.add_child(mi)
	marken.append(mi)

func _abwaehlen() -> void:
	gewaehlt = -1
	ziele.clear()
	_marken()

func feld_klick(q: int) -> void:
	if not am_brett or laeuft_zug or denkt or r.am_zug != 1:
		return
	zeiger = q
	if gewaehlt >= 0:
		for z in ziele:
			if ((z >> 7) & 127) == q:
				_abwaehlen()
				await _zug(z)
				return
	if r.b[q] > 0:
		gewaehlt = q
		ziele = r.erlaubt().filter(func(z): return (z & 127) == q)
		g.audio.play("click", -8.0, 1.0)
		if ziele.is_empty():
			_sagt(["Ich stehe hier SEHR gut.", "Geht nicht. Da steht wer.", "Ohne mich."].pick_random(), "koenig")
	else:
		if gewaehlt >= 0:
			g.audio.play("click", -12.0, 0.7)
		gewaehlt = -1
		ziele.clear()
	_marken()

func _schrift(z: int) -> String:
	var art := z >> 14
	var von := z & 127
	var nach := (z >> 7) & 127
	if art == 3:
		return "0-0" if nach > von else "0-0-0"
	var f := absi(r.b[von])
	var schlag := r.b[nach] != 0 or art == 2
	return KURZ[f] + (SchachRegeln.name_von(von)[0] if f == 1 and schlag else "") + ("x" if schlag else "") + SchachRegeln.name_von(nach) + ("D" if art == 7 else "")

# führt einen Zug mit allem Drum und Dran aus
func _zug(z: int) -> void:
	laeuft_zug = true
	var s := r.am_zug
	var von := z & 127
	var nach := (z >> 7) & 127
	var art := z >> 14
	var f := absi(r.b[von])
	var opfer_q := nach if art != 2 else nach - 16 * s
	var opfer: int = absi(r.b[opfer_q])
	var text := _schrift(z)
	var n: Node3D = fig[von]
	fig.erase(von)
	r.spiele(z)
	licht_letzt = [von, nach]
	knopf_katze.disabled = true
	knopf_flick.disabled = true
	_marken()
	if s == -1 and opfer and rng.randf() < (0.85 if opfer >= 2 else 0.4):                       # Großaufnahme, wenn eine Offiziersfigur fällt
		var o := _feld_ort(nach)
		var seite := -1.0 if o.x > 0 else 1.0
		g.cine_shot(M0 + o + Vector3(seite * 3.4, 1.9, 2.6), M0 + o + Vector3(0, 0.75, 0), 46.0)
		kam = 0.0
		await _warte(0.25)
	await _laufen(n, _feld_ort(von), _feld_ort(nach) if opfer == 0 else _feld_ort(nach) + (_feld_ort(von) - _feld_ort(nach)).normalized() * 0.55, f)
	if opfer:
		if s == 1:                                               # Filchs Figuren schlagen nicht. Filch schon.
			await bruch.schlag(opfer_q, n)
		else:
			await bruch.angriff(n, _feld_ort(opfer_q), f)
			_zerlegen(opfer_q, s, (_feld_ort(nach) - _feld_ort(von)).normalized())
			await _warte(0.2)
			if is_instance_valid(n):
				n.basis = Basis.IDENTITY
		if not is_instance_valid(n):
			return
		await _laufen(n, n.position, _feld_ort(nach), 1)
	if not is_instance_valid(n):
		return
	fig[nach] = n
	if art == 3:
		var tv := von + 3 if nach > von else von - 4
		var tn := von + 1 if nach > von else von - 1
		var tu: Node3D = fig[tv]
		fig.erase(tv)
		await _laufen(tu, _feld_ort(tv), _feld_ort(tn), 2)
		fig[tn] = tu
	elif art >= 4:                                              # der Bauer wird Dame
		_staub(_feld_ort(nach), 1.0)
		g.audio.play("harfe", -6.0)
		n.queue_free()
		fig[nach] = _figur(5 * s, nach)
		(fig[nach] as Node3D).scale = Vector3(1, 0.05, 1)
		(fig[nach] as Node3D).create_tween().tween_property(fig[nach], "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await _warte(0.5)
	if opfer >= 2:
		await _warte(0.5)
	_kamera()
	var lage := r.lage()
	if r.im_schach(r.am_zug):
		text += "#" if lage == "matt" else "+"
		g.audio.play("alert", -8.0)
	protokoll.append(text)
	if not am_brett:
		return
	if s == 1:
		if opfer and rng.randf() < 0.55:
			if rng.randf() < 0.6:
				_sagt((gegner.autsch as Array).pick_random(), gegner.id)
			else:
				_sagt(KOENIG_JA.pick_random(), "koenig")
	else:
		if r.im_schach(1) and lage == "":
			_sagt((gegner.schach as Array).pick_random(), gegner.id)
		elif opfer:
			if rng.randf() < 0.5:
				_sagt((KOENIG_AUTSCH[opfer] as Array).pick_random(), "koenig")
			else:
				_sagt((gegner.schlag as Array).pick_random(), gegner.id)
	laeuft_zug = false
	_zeigen()
	if lage != "":
		await _warte(1.0)
		_schluss(("gewonnen" if r.am_zug == -1 else "verloren") if lage == "matt" else lage)
	elif r.am_zug == -1:
		_denken()

func _warte(s: float) -> void:
	await g.get_tree().create_timer(s, false).timeout

func _laufen(n: Node3D, a: Vector3, b: Vector3, f: int) -> void:
	var weit := a.distance_to(b)
	if weit < 0.05:
		return
	var sek := clampf(0.22 + weit * 0.13, 0.25, 1.0)
	g.audio.play("clank", -12.0, 0.45)
	var k := 0.0
	while k < 1.0 and is_instance_valid(n):
		k = minf(1.0, k + g.get_process_delta_time() / sek)
		var e := smoothstep(0.0, 1.0, k)
		n.position = a.lerp(b, e)
		n.position.y += (sin(k * PI) * 1.55) if f == 2 else absf(sin(k * PI * maxf(1.0, roundf(weit / Q)))) * 0.09      # der Springer springt, der Rest hüpft schwerfällig
		n.rotation.x = -0.10 * sin(k * PI) * signf(b.z - a.z) * -1.0
		await g.get_tree().process_frame
	if is_instance_valid(n):
		n.position = b
		n.rotation.x = 0.0
		g.audio.play("clank", -9.0, 0.35)
		if f == 2:
			_staub(b, 0.5)

func _zerlegen(q: int, s: int, vom := Vector3.ZERO) -> void:                         # Figur auf Feld q geht zu Bruch
	var n: Node3D = fig.get(q)
	if n == null:
		return
	fig.erase(q)
	var f: int = n.get_meta("f")
	var p := n.position
	bruch.zerbrich(f, p, vom if vom != Vector3.ZERO else Vector3(0, 0, -s), n.get_meta("v") if n.has_meta("v") else [])
	n.queue_free()
	g.audio.play("splat", -5.0, 0.55)
	g.audio.play("clank", -1.0, 0.42)
	_staub(p, 1.3)
	var mat := HdProps.material("Schach" if f > 0 else "Schach_Schwarz")
	var hoch: float = [0, 1.1, 1.4, 1.6, 1.4, 1.8, 2.0][absi(f)]
	for i in 8 + absi(f):
		var o := HdProps.make("Schach_Brocken%d" % (i % 6), p + Vector3(rng.randf_range(-0.2, 0.2), rng.randf_range(0.15, hoch), rng.randf_range(-0.2, 0.2)), rng.randf() * TAU, { "scale": rng.randf_range(0.4, 1.1), "mat": { "Schach": mat } })
		brett.add_child(o)
		var weg := Vector3(rng.randf_range(-1.3, 1.3), 0, rng.randf_range(-1.0, 1.0) - s * 0.7)
		var zi := Vector3(p.x + weg.x, TOP + 0.05, p.z + weg.z)
		var hoehe := o.position.y + rng.randf_range(0.2, 0.7)
		var a := o.position
		var dauer := rng.randf_range(0.45, 0.75)
		var dreh := Vector3(rng.randf_range(-7, 7), rng.randf_range(-7, 7), rng.randf_range(-7, 7))
		var tw := o.create_tween()
		tw.tween_method(func(k: float):
			var y := a.y * (1 - k) * (1 - k) + 2.0 * hoehe * k * (1 - k) + zi.y * k * k
			o.position = Vector3(lerpf(a.x, zi.x, k), y, lerpf(a.z, zi.z, k))
			o.rotation = dreh * k, 0.0, 1.0, dauer)
		tw.tween_interval(rng.randf_range(1.6, 2.6))
		tw.tween_property(o, "scale", Vector3.ONE * 0.01, 0.4)
		tw.tween_callback(o.queue_free)

func _staub(p: Vector3, menge: float) -> void:
	var ps := CPUParticles3D.new()
	ps.one_shot = true
	ps.explosiveness = 0.92
	ps.amount = int(26 * menge)
	ps.lifetime = 1.3
	ps.direction = Vector3.UP
	ps.spread = 75.0
	ps.initial_velocity_min = 0.5
	ps.initial_velocity_max = 1.9
	ps.gravity = Vector3(0, -0.5, 0)
	ps.damping_min = 1.2
	ps.damping_max = 2.0
	ps.scale_amount_min = 0.35
	ps.scale_amount_max = 0.95
	var kurve := Curve.new()
	kurve.add_point(Vector2(0, 0.35))
	kurve.add_point(Vector2(0.4, 1.0))
	kurve.add_point(Vector2(1, 1.25))
	ps.scale_amount_curve = kurve
	var gr := Gradient.new()
	gr.set_color(0, Color(0.72, 0.68, 0.60, 0.30))
	gr.set_color(1, Color(0.72, 0.68, 0.60, 0.0))
	ps.color_ramp = gr
	var qm := QuadMesh.new()
	qm.size = Vector2(0.8, 0.8)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	var gt := GradientTexture2D.new()
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	var g2 := Gradient.new()
	g2.set_color(0, Color(1, 1, 1, 1))
	g2.set_color(1, Color(1, 1, 1, 0))
	gt.gradient = g2
	m.albedo_texture = gt
	qm.material = m
	ps.mesh = qm
	ps.position = p + Vector3(0, 0.3, 0)
	brett.add_child(ps)
	ps.emitting = true
	g.get_tree().create_timer(2.5, false).timeout.connect(func():
		if is_instance_valid(ps): ps.queue_free())

# ---------------- Gegner denkt (eigener Faden, das Bild läuft weiter) ----------------
func _denken() -> void:
	denkt = true
	denk_t = 0.0
	ergebnis = -2
	var k := r.kopie()
	var d: int = gegner.tiefe
	var ms: int = gegner.ms
	var w: int = gegner.wackel
	faden = Thread.new()
	faden.start(func(): ergebnis = k.denke(d, ms, w))

var denk_t := 0.0

func _exit_tree() -> void:
	if faden and faden.is_started():
		faden.wait_to_finish()

# Mrs. Norris schlendert übers Brett: eine schwarze Figur (kein König, keine Dame) fällt „aus Versehen“ um
func katzenzug() -> void:
	if not am_brett or not katze_da or laeuft_zug or denkt or r.am_zug != 1:
		return
	var wahl: Array = []
	for q in fig:
		var f: int = -r.b[q]
		if f >= 1 and f <= 4:
			var x := r.b[q]
			r.b[q] = 0
			if not r.bedroht(r.ks, 1) and not r.bedroht(r.kw, -1):
				wahl.append([SchachRegeln.WERT[f] + rng.randi_range(0, 260), q])
			r.b[q] = x
	if wahl.is_empty():
		_sagt("(Mrs. Norris gähnt. Keine Lust.)", "norris")
		return
	wahl.sort()
	var q: int = wahl[-1][1]
	katze_da = false
	mit_katze = true
	laeuft_zug = true
	_abwaehlen()
	knopf_katze.disabled = true
	var c: Actor = g.cat
	var von: Vector3 = c.global_position
	var bis := M0 + _feld_ort(q) + Vector3(0.75, 0, 0.35)
	var k := 0.0
	while k < 1.0:
		k = minf(1.0, k + g.get_process_delta_time() / 1.7)
		g.place_actor(c, von.lerp(bis, k) + Vector3(0, 0.06 * absf(sin(k * 26.0)), 0), atan2(bis.x - von.x, bis.z - von.z))
		await g.get_tree().process_frame
	g.audio.play("meow", -2.0)
	await _warte(0.4)
	_zerlegen(q, 1)
	r._nimm(q)
	for e in [[112, 8], [119, 4]]:
		if q == e[0]:
			r.roch &= ~int(e[1])
	r.gesehen[-1] = r.schluessel()
	await _warte(0.9)
	_sagt({ "ron": "Die KATZE darf nicht mitspielen!", "hermine": "Das ist in KEINEM der vier Bände erlaubt!", "mcgonagall": "Argus. Ich habe das GESEHEN.", "hagrid": "Och. Die wollt nur spielen.", "neville": "Oh! Hallo, Mrs. Norris!" }.get(gegner.id, "Mrr."), gegner.id)
	k = 0.0
	while k < 1.0:
		k = minf(1.0, k + g.get_process_delta_time() / 1.7)
		g.place_actor(c, bis.lerp(von, k), atan2(von.x - bis.x, von.z - bis.z) if k < 0.98 else PI)
		await g.get_tree().process_frame
	laeuft_zug = false
	if am_brett:
		_zeigen()

# Eine verlorene Figur mit dem Magneten zusammensetzen und wieder aufs Startfeld stellen. Kostet einen Zug. Die Dame nicht, die ist beleidigt.
func _flick_wahl() -> Array:                                    # [Figur, Feld], die wertvollste zuerst
	if bruch.vorrat() <= 0:
		return []
	for f in [4, 3, 2, 1]:
		if not bruch.haufen.any(func(e): return e.f == f):
			continue
		var felder: Array = [16, 17, 18, 19, 20, 21, 22, 23] if f == 1 else { 4: [7, 0], 3: [5, 2], 2: [6, 1] }[f]
		felder = felder.filter(func(q): return r.b[q] == 0)
		if f == 1:
			felder.sort_custom(func(a, b): return absf((a & 7) - 3.4) < absf((b & 7) - 3.4))
		if not felder.is_empty():
			return [f, felder[0]]
	return []

func flickzug() -> void:
	if not am_brett or laeuft_zug or denkt or r.am_zug != 1 or bruch.spielt:
		return
	var w := _flick_wahl()
	if r.im_schach(1) or w.is_empty():
		_sagt("Jetzt? JETZT? Rette Er zuerst MICH!" if r.im_schach(1) else ("Es ist nichts zu flicken da." if bruch.vorrat() > 0 else "Erst wieder nach drei Volltreffern mit dem Hammer."), "koenig")
		return
	laeuft_zug = true
	_abwaehlen()
	root.visible = false
	var v: Array = await bruch.flicken(w[0])
	root.visible = true
	kam = 0.0
	_kamera(true)
	laeuft_zug = false
	if v.is_empty():
		_zeigen()
		return
	bruch.holen(w[0])
	bruch.geflickt += 1
	fig[w[1]] = _figur(w[0], w[1], v)
	_staub(_feld_ort(w[1]), 0.6)
	g.audio.play("clank", -4.0, 0.5)
	g.erfolge.gib("schach_magnet")
	r._setz(w[1], w[0])
	r.ep = -1
	r.halb = 0
	r.am_zug = -1
	r.stapel.clear()
	r.gesehen.append(r.schluessel())
	licht_letzt = [w[1]]
	var lage := r.lage()
	protokoll.append(KURZ[w[0]] + "@" + SchachRegeln.name_von(w[1]) + ("#" if lage == "matt" else "+" if r.im_schach(-1) else ""))
	_sagt({ "ron": "Der war doch TOT! Der war eben noch TOT!", "hermine": "Ist das … MAGNETISMUS? Das ist ja genial! Und verboten!", "mcgonagall": "Eisenplatten, Argus? In MEINEN Figuren?", "hagrid": "Och, da isser ja wieder!", "neville": "Oh, gut. Der tat mir so leid.", "norris": "Mrr?" }.get(gegner.id, "Mrr?"), gegner.id)
	_zeigen()
	if lage != "":
		await _warte(1.0)
		_schluss("gewonnen" if lage == "matt" else lage)
	else:
		_denken()

# Nach der Partie: Was in Stücken liegt, fehlt auf dem Brett
func _luecken() -> void:
	for e in bruch.haufen:
		for q in fig:
			var n: Node3D = fig[q]
			if n.visible and int(n.get_meta("f")) == int(e.f):
				n.visible = false
				break

func _aufraeumen() -> bool:
	var n := bruch.haufen.size()
	var c: int = await g.choose("Das Heer liegt in Stücken", ["Selbst zusammensetzen (%s)" % ("eine Figur" if n == 1 else "%d Figuren, den Rest macht McGonagall" % 3 if n > 3 else "%d Figuren" % n), "Professor McGonagall um ein „Reparo“ bitten"],
		"[i]%d Figuren sind kaputt.[/i]\nMit dem Magneten zusammengesetzt gibt es je Figur 2 Sickel, einmal am Tag." % n)
	if c < 0:
		return false
	spiel = true
	g.control_lock = true
	_lampe(false)
	var fertig := 0
	if c == 0:
		var sperre := Control.new()
		g.ui.full.add_child(sperre)
		var ab := func(i): if i == -1: bruch.abbruch = true
		g.ui.choice_panel = sperre
		g.ui.choice_made.connect(ab)
		if g.dev_mode == "":
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		g.cine_begin()
		g.ui.letterbox(false, 0.1)
		var l := bruch.haufen.duplicate()
		l.shuffle()
		for e in l.slice(0, 3):
			var v: Array = await bruch.flicken(e.f)
			if v.is_empty():
				break
			fertig += 1
			bruch.holen(e.f)
			g.erfolge.gib("schach_magnet")
			for q in fig:
				if not (fig[q] as Node3D).visible and int(fig[q].get_meta("f")) == int(e.f):
					fig[q].queue_free()
					fig[q] = _figur(e.f, q, v)
					break
		g.ui.choice_made.disconnect(ab)
		g.ui.choice_panel = null
		sperre.queue_free()
		if g.dev_mode == "":
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		await g.ui.fade(1.0, 0.3)
		g.cine_end()
		if fertig and not g.day_done.has("schach_flick"):
			g.day_done["schach_flick"] = 1
			g.add_sickel(fertig * 2, "Figuren geflickt")
	else:
		await g.ui.fade(1.0, 0.3)
	var rest := bruch.haufen.size()
	bruch.leeren()
	for q in fig:
		(fig[q] as Node3D).visible = true
	_lampe(true)
	g.place_actor(g.filch, M0 + Vector3(0, 0.05, Q * 4 + 2.2), PI)
	g.set_camera_behind(g.filch)
	g.control_lock = true
	await g.ui.fade(0.0, 0.3)
	if rest:
		g.audio.play("harfe", -8.0)
		await g.ui.say([["mcgonagall", "Reparo."], ["filch", "%s. In EINER Sekunde." % ("Eine Figur" if rest == 1 else "%d Figuren" % rest)], ["mcgonagall", "Ihre sind schöner geworden, Argus." if fertig else "Beim nächsten Mal dürfen Sie, Argus."]])
	g.control_lock = false
	spiel = false
	return true

func _input(e: InputEvent) -> void:
	if not am_brett or g.state != "play" or bruch.spielt:
		return
	if e is InputEventMouseMotion or (e is InputEventMouseButton and e.pressed and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
		var q := _feld_unter((e as InputEventMouse).position)
		if q >= 0:
			zeiger = q
			if e is InputEventMouseButton and not knopf_katze.get_global_rect().has_point((e as InputEventMouse).position) and not knopf_flick.get_global_rect().has_point((e as InputEventMouse).position):
				feld_klick(q)
				get_viewport().set_input_as_handled()
		return
	var d := Vector2i.ZERO
	for x in [["ui_left", Vector2i(-1, 0)], ["ui_right", Vector2i(1, 0)], ["ui_up", Vector2i(0, 1)], ["ui_down", Vector2i(0, -1)]]:
		if e.is_action_pressed(x[0]):
			d = x[1]
	if d != Vector2i.ZERO:
		zeiger = posmod((zeiger >> 4) + d.y, 8) * 16 + posmod((zeiger & 7) + d.x, 8)
		g.audio.play("click", -20.0, 1.6)
		get_viewport().set_input_as_handled()
	elif e.is_action_pressed("ui_accept"):
		feld_klick(zeiger)
		get_viewport().set_input_as_handled()
	elif (e is InputEventKey and e.pressed and not e.echo and (e as InputEventKey).physical_keycode == KEY_K) or (e is InputEventJoypadButton and e.pressed and (e as InputEventJoypadButton).button_index == JOY_BUTTON_Y):
		katzenzug()
		get_viewport().set_input_as_handled()
	elif (e is InputEventKey and e.pressed and not e.echo and (e as InputEventKey).physical_keycode == KEY_F) or (e is InputEventJoypadButton and e.pressed and (e as InputEventJoypadButton).button_index == JOY_BUTTON_X):
		flickzug()
		get_viewport().set_input_as_handled()

func _feld_unter(p: Vector2) -> int:
	var cam: Camera3D = g.cine_cam
	var o := cam.project_ray_origin(p)
	var d := cam.project_ray_normal(p)
	# erst die Figuren (Zylinder), dann das Brett
	var best := -1
	var weit := 1e9
	for q in fig:
		var n: Node3D = fig[q]
		if not is_instance_valid(n):
			continue
		var c := n.global_position
		var h: float = [0, 1.1, 1.45, 1.65, 1.35, 1.85, 2.05][absi(int(n.get_meta("f")))]
		var v := Vector2(o.x - c.x, o.z - c.z)
		var w := Vector2(d.x, d.z)
		var a := w.length_squared()
		var bb := v.dot(w)
		var cc := v.length_squared() - 0.30 * 0.30
		var disk := bb * bb - a * cc
		if disk <= 0.0 or a < 1e-6:
			continue
		var s := (-bb - sqrt(disk)) / a
		var y := o.y + d.y * s - c.y
		if y >= 0.0 and y <= h and s < weit:
			weit = s
			best = q
	if best >= 0 and not (gewaehlt >= 0 and r.b[best] < 0 and not ziele.any(func(z): return ((z >> 7) & 127) == best)):
		return best
	if absf(d.y) < 0.001:
		return -1
	var pp := o + d * ((M0.y + TOP - o.y) / d.y) - M0
	var l := int(floor(pp.x / Q + 4.0))
	var z := int(floor(4.0 - pp.z / Q))
	return z * 16 + l if l >= 0 and l < 8 and z >= 0 and z < 8 else -1

func _process(dt: float) -> void:
	t += dt
	if not am_brett:
		return
	if kam > 0.0:                                                # Kamera zurück in die Übersicht
		kam = maxf(0.0, kam - dt * 2.2)
		var e := 1.0 - pow(minf(1.0, dt * 9.0), 1.0)
		var ziel := M0 + Vector3(0, 8.3, 8.9)
		var cam: Camera3D = g.cine_cam
		var jetzt := cam.global_position.lerp(ziel, 1.0 - e)
		g.cine_shot(jetzt if kam > 0.0 else ziel, M0 + Vector3(0, 0.1, 0.55), 47.0)
	if rahmen == null:
		rahmen = MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = Q * 0.60
		tm.outer_radius = Q * 0.66
		tm.rings = 4
		tm.ring_segments = 6
		rahmen.mesh = tm
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(1.0, 0.86, 0.45)
		rahmen.material_override = m
		rahmen.rotation.y = PI / 4
		brett.add_child(rahmen)
	rahmen.visible = r.am_zug == 1 and not laeuft_zug
	rahmen.position = rahmen.position.lerp(_feld_ort(zeiger) + Vector3(0, 0.03, 0), minf(1.0, dt * 20.0))
	spruch_t -= dt
	if spruch_t <= 0.0 and spruch_box.visible:
		spruch_box.visible = false
	if denkt:
		denk_t += dt
		if ergebnis != -2 and denk_t > 0.7:
			faden.wait_to_finish()
			faden = null
			denkt = false
			if ergebnis >= 0:
				_zug(ergebnis)

func _schluss(wie: String) -> void:
	if not am_brett:
		return
	am_brett = false
	if g.ui.choice_made.is_connected(_esc):
		g.ui.choice_made.disconnect(_esc)
	if faden and faden.is_started():
		faden.wait_to_finish()
		faden = null
	denkt = false
	if wie == "gewonnen":
		g.audio.play("success", -2.0)
	elif wie in ["verloren", "auf"]:
		g.audio.play("fail", -4.0)
	g.ui.choice_panel = null
	root.queue_free()
	root = null
	spruch = null
	if wie in ["gewonnen", "verloren"]:                          # der geschlagene König legt die Krone ab
		var kq := r.ks if wie == "gewonnen" else r.kw
		var kn: Node3D = fig.get(kq)
		if kn:
			var o := _feld_ort(kq)
			g.cine_shot(M0 + o + Vector3(-2.6 if o.x > 0 else 2.6, 1.7, 3.0), M0 + o + Vector3(0, 0.9, 0), 46.0)
			var tw := kn.create_tween()
			tw.tween_property(kn, "rotation:z", 1.52, 0.8).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			await _warte(0.45)
			g.audio.play("clank", -1.0, 0.4)
			_staub(o, 1.0)
			await _warte(1.1)
	g.cine_shot(M0 + Vector3(-2.2, 2.3, 9.6), M0 + Vector3(0.6, 1.1, -5.5), 48.0)
	if g.dev_mode == "" and g.state == "play":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	match wie:
		"gewonnen": await g.ui.say(gegner.nieder)
		"verloren": await g.ui.say(gegner.sieg)
		"auf": await g.ui.say([["koenig", "Er gibt AUF? Er gibt einfach AUF?"], ["filch", "Ich hab noch einen Korridor zu wischen."]])
		_: await g.ui.say([["koenig", "Unentschieden."], ["filch", "Zwei Stunden. Und keiner hat gewonnen. Wie beim Putzen."]])
	await g.ui.fade(1.0, 0.35)
	g.cine_end()
	_lampe(true)
	g.cat_pinned = false
	if is_instance_valid(npc):
		npc.queue_free()
	npc = null
	r.aufstellen()
	_stellen()
	_luecken()
	for m in marken:
		m.queue_free()
	marken.clear()
	licht_letzt.clear()
	if rahmen:
		rahmen.visible = false
	g.place_actor(g.filch, M0 + Vector3(0, 0.05, Q * 4 + 2.2), PI)
	g.place_actor(g.cat, M0 + Vector3(1.0, 0.05, Q * 4 + 2.6), PI)
	g.set_camera_behind(g.filch)
	g.control_lock = false
	spiel = false
	var b := buch()
	b.n = int(b.n) + 1
	if wie == "gewonnen":
		b.siege = int(b.siege) + 1
		Bilanz.plus(g, "schach", 1)
		var neu := stufe >= int(b.stufe)
		if neu:
			b.stufe = stufe + 1
		g.ui.show_card("Schachmatt", String(gegner.name), "%d Züge%s%s" % [ceili(protokoll.size() / 2.0), " · mit Katze" if mit_katze else "", " · Nächster Gegner: " + String(GEGNER[stufe + 1].name) if neu and stufe + 1 < GEGNER.size() else ""])
		if neu:
			g.add_sickel((8 + stufe * 4) / (2 if mit_katze else 1), "Schachmatt")
			g.add_ansehen(2.0, "%s hat gegen den Hausmeister verloren" % gegner.name)
		elif not g.day_done.has("schach"):
			g.add_sickel(4, "Schachmatt")
		g.day_done["schach"] = 1
		g.erfolge.gib("matt")
		if bruch.volltreffer >= 6:
			g.erfolge.gib("schach_hammer")
		if bruch.geflickt > 0:
			g.erfolge.gib("schach_flick")
		if gegner.id == "ron":
			g.erfolge.gib("schach")
	await g.ui.fade(0.0, 0.4)
