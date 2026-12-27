# „Rohrbruch“ (freies Spiel ab Jahr 2): Die Maulende Myrte hat das Mädchenklo geflutet. Hinter der Wandklappe die Rohre drehen,
# bis das Wasser ohne Leck vom Zulauf zu jedem Becken kommt. Mit jeder Schicht wird es verzwickter.
class_name Rohrbruch
extends Node3D

const G := 0.36
const ORT := Vector3(29.83, 1.38, -18.45)            # Mitte der Wandnische (Ostwand)
const STAND := Vector3(27.2, 0.0, -17.15)
const MY := Vector3(28.75, 0.0, -20.55)
# Öffnungen gegen den Uhrzeigersinn: 0 rechts, 1 oben, 2 links, 3 unten
const TEIL := { 0: ["Rohr_Gerade", [0, 2]], 1: ["Rohr_Bogen", [2, 3]], 2: ["Rohr_T", [0, 2, 3]], 3: ["Rohr_Kreuz", [0, 1, 2, 3]] }
const RI := [Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 1)]
const STUFEN := { 1: [5, 3, 80.0], 2: [6, 4, 110.0], 3: [6, 4, 110.0], 4: [7, 4, 130.0], 5: [7, 4, 140.0] }
const FARBE := [Color(0.30, 0.62, 1.0), Color(1.0, 0.34, 0.14)]
const NEU := {
	1: "Alle Rohre so drehen, dass das Wasser vom [b]Zulauf[/b] links zum [b]Becken[/b] rechts kommt. Nirgends darf ein Ende offen bleiben.",
	2: "Heute sind es [b]zwei Becken[/b]. Irgendwo muss sich das Wasser teilen.",
	3: "Manche Rohre sind [b]festgerostet[/b]. Die bleiben, wie sie sind. Wie manche Leute.",
	4: "[color=#6ab0ff]Kalt[/color] zu kalt, [color=#ff8a5a]warm[/color] zu warm. Nichts vermischen. Der Rest der Schule duscht gerade.",
	5: "Myrte ist langweilig. Wenn es [b]kichert[/b], hat sie ein Rohr verdreht." }
const GEDICHT := ["Ich bin GESTORBEN, wissen Sie. Genau da hinten. In der Kabine.", "Sie sind der Einzige, der freiwillig herkommt.", "Drehen Sie ruhig. Ich hab ja nur EWIG Zeit.",
	"Olive Hornby hätte das Rohr fallen lassen. Auf MICH.", "Das andere. … Nein, das ANDERE andere.", "Es tropft auf meinen Schuh. Durch meinen Schuh. Buhuuu!", "Früher hab ich da drin geweint. Im Rohr. Die Akustik ist toll.",
	"Sie haben schöne Hände. Für jemanden mit solchen Händen.", "Wenn Sie ertrinken, dürfen Sie sich meine Kabine mit mir teilen."]
const REDEN := [
	[["myrte", "Kommen Sie, um mich anzuschreien?"], ["filch", "Ich komme, um den BODEN anzuschreien. Du schwebst drüber."], ["myrte", "Das ist das Netteste, was diese Woche jemand gesagt hat."]],
	[["myrte", "Ein Junge hat gesagt, ich hätte Pickel. Ich bin TOT!"], ["filch", "Name?"], ["myrte", "… Warum?"], ["filch", "Ich hab noch Platz im Nachsitzen."], ["myrte", "Oh."]],
	[["filch", "Wie spült man als Geist eigentlich eine Toilette?"], ["myrte", "Mit GEFÜHL."]],
	[["myrte", "Setzen Sie sich doch. Die dritte Kabine ist frei."], ["filch", "Die dritte Kabine ist KAPUTT."], ["myrte", "Ja. Wie ich."]],
	[["myrte", "Wollen Sie wissen, was die Mädchen hier drin über Sie sagen?"], ["filch", "Nein."], ["myrte", "Sie sagen, die Katze ist süß."], ["filch", "… Das dürfen sie."]],
	[["filch", "Dreißigtausend Liter, Myrte. In EINER Nacht."], ["myrte", "Ich hatte viel auf dem Herzen."], ["filch", "Du hast kein … Ach, vergiss es."]],
	[["myrte", "Die anderen Geister laden mich nie ein."], ["filch", "Mich die Lehrer auch nicht."], ["myrte", "Was machen Sie dann abends?"], ["filch", "Wischen."], ["myrte", "Kann ich zusehen?"], ["filch", "… Wenn du nicht tropfst."]]]

var g
var fr
var an
var its: Array = []
var myrte: Npc
var geist: Gespenst
var kasten: Node3D
var klappen: Array = []
var pfuetzen: Array = []
var laeuft := false
var fertig := false
var stufe := 1
var W := 5
var H := 3
var zelle := {}                 # Vector2i → { typ, k, fest, node, soll, rz }
var zu: Array = []              # [Zeile, Farbe] je Zulauf
var ab: Array = []              # [Zeile, Farbe] je Becken
var gitter: Node3D
var strahlen: Array = []
var lecks: Array = []
var zeit := 0.0
var zeit0 := 1.0
var wahl := Vector2i(0, 0)
var rahmen: MeshInstance3D
var wasser: MeshInstance3D
var stich := 0.0
var spruch_t := 6.0
var zuletzt := Vector2i(-9, -9)
var gedreht := 0
var nadel: MeshInstance3D
var rng := RandomNumberGenerator.new()
var esc_t := -9.0
var t := 0.0
var plapper := 0
# Oberfläche
var root: Control
var zeit_b: ProgressBar
var stand_l: RichTextLabel
var spruch: Label
var spruch_box: PanelContainer
static var _nass: Array = []

func setup(game, f) -> void:
	g = game
	fr = f
	an = f.annex
	name = "Rohrbruch"
	rng.randomize()
	if an:
		_kasten()

func buch() -> Dictionary:
	if not g.ruf.wege.has("rohr"):
		g.ruf.wege["rohr"] = { "n": 0, "stufe": 1, "ente": false, "red": 0 }
	return g.ruf.wege["rohr"]

func offen() -> bool:
	return an != null and int(g.chapter) >= 4 and g.frei() and not g.dark_level and not g.day_done.has("rohr") and (fr.vf == null or fr.vf.art == "")

func liste() -> Array:
	if an == null or int(g.chapter) < 4 or not g.frei():
		return []
	var b := buch()
	return [{ "id": "rohr", "title": "Rohrbruch im Mädchenklo", "area": "annex", "status": "open" if offen() else ("done" if g.day_done.has("rohr") else "zu"), "pay": "10–18 Sickel, Rest nach Zeit", "spawn": Callable(),
		"desc": "Myrte hat wieder geweint. Hinter der Klappe im ersten Stock die Rohre drehen, bis nichts mehr leckt. Stufe %d von 5.%s" % [mini(5, int(b.stufe)), " Schon %d-mal abgedichtet." % int(b.n) if int(b.n) > 0 else ""] }]

# ---------------- Wandnische ----------------
func _kasten() -> void:
	kasten = Node3D.new()
	add_child(kasten)
	kasten.position = ORT + Vector3(0, Annex.Y0, 0)
	kasten.rotation.y = -PI / 2
	var holz := HdMat.surf("wood_dark", Color(0.30, 0.19, 0.11), { "scale": 1.2 })
	var innen := HdMat.surf("stone", Color(0.13, 0.13, 0.13), {})
	var b := 3.16
	var h := 1.80
	_quader(Vector3(0, 0, -0.10), Vector3(b, h, 0.05), innen)
	for s in [-1.0, 1.0]:
		_quader(Vector3(0, s * (h / 2 + 0.05), -0.01), Vector3(b + 0.22, 0.11, 0.26), holz)
		_quader(Vector3(s * (b / 2 + 0.05), 0, -0.01), Vector3(0.11, h, 0.26), holz)
	for s in [-1.0, 1.0]:                                   # zwei Klappen, Angeln außen
		var a := Node3D.new()
		kasten.add_child(a)
		a.position = Vector3(s * (b / 2 + 0.02), 0, 0.13)
		var bl := MeshInstance3D.new()
		bl.mesh = HdMat.box(Vector3(b / 2, h + 0.06, 0.035), 0.008)
		bl.material_override = holz
		bl.position = Vector3(-s * b / 4, 0, 0)
		a.add_child(bl)
		var eisen := HdMat.surf("iron", Color(0.15, 0.145, 0.15), {})
		for y in [-0.55, 0.55]:
			var ba := MeshInstance3D.new()
			ba.mesh = HdMat.box(Vector3(b / 2 * 0.72, 0.055, 0.012), 0.004)
			ba.material_override = eisen
			ba.position = Vector3(-s * b / 4 * 0.74, y, 0.023)
			a.add_child(ba)
		a.set_meta("s", s)
		klappen.append(a)
	var l := Label3D.new()
	l.text = "ROHRE\nNur der Hausmeister. Du nicht."
	l.font = load("res://fonts/Caveat-Bold.woff")
	l.font_size = 72
	l.pixel_size = 0.0016
	l.outline_size = 0
	l.shaded = true
	l.line_spacing = -10
	l.modulate = Color(0.86, 0.82, 0.70)
	l.position = Vector3(0.79, 0.12, 0.022)
	klappen[0].add_child(l)

func _quader(p: Vector3, s: Vector3, m: Material, p_: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = HdMat.box(s, 0.01)
	mi.material_override = m
	mi.position = p
	(p_ if p_ else kasten).add_child(mi)
	return mi

func _klappe(k: float) -> void:
	for a: Node3D in klappen:
		a.rotation.y = float(a.get_meta("s")) * k * 2.05

# ---------------- Tag ----------------
func spawn() -> void:
	if laeuft or an == null:
		return
	for i in its:
		g.remove_interact(i)
	its.clear()
	for n in pfuetzen:
		if is_instance_valid(n):
			n.queue_free()
	pfuetzen.clear()
	if int(g.chapter) < 4 or not g.frei():
		return
	if not is_instance_valid(myrte):
		myrte = g.make_npc("geist_myrte", MY + Vector3(0, Annex.Y0, 0), PI / 2, "student")
		myrte.look_range = 7.0
		geist = Gespenst.an(myrte, 0.38)
		myrte.set_map("Maulende Myrte", false)
	its.append(g.add_interact({ "pos": func(): return myrte.global_position if is_instance_valid(myrte) else Vector3(0, -999, 0), "r": 1.7, "who": "filch", "label": "Mit Myrte reden", "extra": true, "rang": -0.2,
		"cond": func(): return not laeuft and not g.day_done.has("rohr_red"), "on_done": func(): await _reden() }))
	if not offen():
		return
	for q in [[Vector3(27.6, 0.01, -18.6), 1.9], [Vector3(25.2, 0.012, -16.6), 1.3], [Vector3(22.4, 0.01, -20.2), 1.5], [Vector3(18.2, 0.012, -17.9), 1.0]]:
		var p := HdProps.make("Pfuetze_Wasser", (q[0] as Vector3) + Vector3(0, Annex.Y0, 0), rng.randf() * TAU, { "scale": q[1] })
		add_child(p)
		pfuetzen.append(p)
	its.append(g.add_interact({ "pos": Vector3(ORT.x - 0.9, Annex.Y0, ORT.z), "r": 1.7, "who": "filch", "label": "Rohrklappe öffnen", "sound": "clank",
		"cond": func(): return not laeuft and offen(), "on_done": func(): await beginn() }))

func _bild() -> void:
	if not g.ui.portraits.has("myrte"):
		await g.make_portraits([["myrte", "res://models/geist_myrte.glb", 0.05, 0.24]])

func _reden() -> void:
	await _bild()
	g.day_done["rohr_red"] = 1
	var b := buch()
	var i := int(b.get("red", 0))
	b["red"] = i + 1
	await g.say(REDEN[i % REDEN.size()])
	if i + 1 >= REDEN.size():
		g.erfolge.gib("myrte")

# ---------------- Rätsel bauen ----------------
func _maske(typ: int, k: int) -> Array:
	return (TEIL[typ][1] as Array).map(func(d): return (int(d) + k) % 4)

func _teil_fuer(offn: Array) -> Array:                     # Öffnungen → [Teil, Drehung]
	for typ in TEIL:
		if (TEIL[typ][1] as Array).size() != offn.size():
			continue
		for k in 4:
			var m := _maske(typ, k)
			if offn.all(func(d): return d in m):
				return [typ, k]
	return [0, 0]

func _pfad(von: Vector2i, nach: Vector2i, belegt: Dictionary, laenge: int) -> Array:
	for versuch in 60:
		var w: Array = [von]
		var drin := { von: true }
		while w.size() < laenge and w[-1] != nach:
			var c: Vector2i = w[-1]
			var naechste := RI.map(func(d): return c + d).filter(func(q): return q.x >= 0 and q.y >= 0 and q.x < W and q.y < H and not belegt.has(q) and not drin.has(q))
			if naechste.is_empty():
				break
			# meist Richtung Ziel, manchmal Umweg
			naechste.sort_custom(func(a, b): return (absi(a.x - nach.x) + absi(a.y - nach.y)) < (absi(b.x - nach.x) + absi(b.y - nach.y)))
			var q: Vector2i = naechste[0] if rng.randf() < 0.52 else naechste[rng.randi() % naechste.size()]
			w.append(q)
			drin[q] = true
		if w[-1] == nach:
			return w
	return []

func _rl(d: Vector2i) -> int:
	return RI.find(d)

func erzeugen() -> void:
	W = STUFEN[stufe][0]
	H = STUFEN[stufe][1]
	for versuch in 400:
		var offn := {}
		var oeffne := func(c: Vector2i, d: int):
			if not offn.has(c):
				offn[c] = []
			if d not in offn[c]:
				offn[c].append(d)
		var lege := func(w: Array):
			for i in w.size() - 1:
				var d := _rl(w[i + 1] - w[i])
				oeffne.call(w[i], d)
				oeffne.call(w[i + 1], (d + 2) % 4)
		zu = []
		ab = []
		var zwei := stufe >= 4
		var r0 := rng.randi_range(0, H - 1) if not zwei else rng.randi_range(0, 1)
		var e0 := rng.randi_range(0, H - 1) if not zwei else rng.randi_range(0, 1)
		var w0 := _pfad(Vector2i(0, r0), Vector2i(W - 1, e0), {}, W * 2 + (0 if zwei else 2))
		if w0.is_empty() or w0.size() < W + (1 if zwei else 2):
			continue
		zu.append([r0, 0])
		ab.append([e0, 0])
		lege.call(w0)
		oeffne.call(Vector2i(0, r0), 2)
		oeffne.call(Vector2i(W - 1, e0), 0)
		if stufe >= 2:
			var bel := {}
			for c in w0:
				bel[c] = true
			if zwei:
				var r1 := rng.randi_range(r0 + 1, H - 1)
				var e1 := rng.randi_range(e0 + 1, H - 1)
				if bel.has(Vector2i(0, r1)) or bel.has(Vector2i(W - 1, e1)):
					continue
				var w1 := _pfad(Vector2i(0, r1), Vector2i(W - 1, e1), bel, W * 2)
				if w1.is_empty():
					continue
				zu.append([r1, 1])
				ab.append([e1, 1])
				lege.call(w1)
				oeffne.call(Vector2i(0, r1), 2)
				oeffne.call(Vector2i(W - 1, e1), 0)
			else:                                               # Abzweig zum zweiten Becken
				var e1 := rng.randi_range(0, H - 1)
				if bel.has(Vector2i(W - 1, e1)):
					continue
				var start: Vector2i = w0[rng.randi_range(1, w0.size() - 3)]
				bel.erase(start)
				var w1 := _pfad(start, Vector2i(W - 1, e1), bel, W * 2)
				if w1.size() < 2:
					continue
				ab.append([e1, 0])
				lege.call(w1)
				oeffne.call(Vector2i(W - 1, e1), 0)
		zelle.clear()
		for y in H:
			for x in W:
				var c := Vector2i(x, y)
				var z := { "typ": 0, "k": 0, "fest": false, "soll": -1, "rz": 0.0 }
				if offn.has(c):
					var q := _teil_fuer(offn[c])
					z.typ = q[0]
					z.soll = q[1]
				else:
					z.typ = [0, 1, 1, 0, 1, 2][rng.randi() % 6]
				z.k = rng.randi() % 4
				if z.soll >= 0 and z.typ != 3:                  # verdreht heißt verdreht
					while _maske(z.typ, z.k).all(func(d): return d in _maske(z.typ, z.soll)):
						z.k = rng.randi() % 4
				zelle[c] = z
		var weg := offn.keys()
		if stufe in [3, 5]:                                     # festgerostet: sitzen schon richtig
			weg.shuffle()
			for i in (4 if stufe == 3 else 3):
				zelle[weg[i]].fest = true
				zelle[weg[i]].k = zelle[weg[i]].soll
			for c in zelle:
				if zelle[c].soll < 0 and rng.randf() < 0.3:
					zelle[c].fest = true
		if not pruefen().ok:
			return

func _nachbar(c: Vector2i, d: int) -> Vector2i:
	return c + RI[d]

# Wasser laufen lassen: { ok, nass: {Zelle: Farbe}, lecks: [[Zelle, Richtung, Farbe]], misch }
func pruefen() -> Dictionary:
	var nass := {}
	var le: Array = []
	var misch := false
	var erreicht := {}
	for q in zu:
		var c0 := Vector2i(0, q[0])
		if 2 not in _maske(zelle[c0].typ, zelle[c0].k):
			le.append([Vector2i(-1, q[0]), 0, q[1]])
			continue
		var todo: Array = [c0]
		var da := { c0: true }
		while not todo.is_empty():
			var c: Vector2i = todo.pop_back()
			if nass.has(c) and nass[c] != q[1]:
				misch = true
			nass[c] = q[1]
			for d in _maske(zelle[c].typ, zelle[c].k):
				if d == 2 and c == c0:
					continue
				var n := _nachbar(c, d)
				if zelle.has(n):
					if (d + 2) % 4 in _maske(zelle[n].typ, zelle[n].k):
						if not da.has(n):
							da[n] = true
							todo.append(n)
					else:
						le.append([c, d, q[1]])
				elif d == 0 and ab.any(func(a): return a[0] == c.y and a[1] == q[1]):
					erreicht[c.y] = true
				elif d == 2 and zu.any(func(a): return a[0] == c.y):
					misch = true                                # läuft in den anderen Zulauf
				else:
					le.append([c, d, q[1]])
	return { "ok": le.is_empty() and not misch and erreicht.size() == ab.size(), "nass": nass, "lecks": le, "misch": misch }

func _ort(c: Vector2i) -> Vector3:
	return Vector3((c.x - (W - 1) / 2.0) * G, ((H - 1) / 2.0 - c.y) * G, 0.0)

static func _nassmat(i: int) -> ShaderMaterial:
	if _nass.is_empty():
		for f in FARBE:
			var m := ShaderMaterial.new()
			m.shader = load("res://shaders/rohr_nass.gdshader")
			m.set_shader_parameter("farbe", f)
			_nass.append(m)
	return _nass[i]

func _gitter_bauen() -> void:
	gitter = Node3D.new()
	kasten.add_child(gitter)
	gitter.position.z = 0.01
	for c in zelle:
		var z: Dictionary = zelle[c]
		z.rz = z.k * PI / 2
		var n := HdProps.make(TEIL[z.typ][0], _ort(c))
		n.rotation.z = z.rz
		gitter.add_child(n)
		z.node = n
		if z.fest:
			gitter.add_child(HdProps.make("Rohr_Spange", _ort(c)))
	for q in zu:
		var p := _ort(Vector2i(0, q[0])) + Vector3(-G / 2, 0, 0)
		gitter.add_child(HdProps.make("Rohr_Stutzen", p))
		var hr := HdProps.make("Rohr_Handrad", p + Vector3(-0.10, 0, 0.045))
		gitter.add_child(hr)
		_schild(p + Vector3(-0.10, 0.115, 0.06), ("WARM" if q[1] == 1 else "KALT") if zu.size() > 1 else "ZULAUF", FARBE[q[1]])
	for q in ab:
		var p := _ort(Vector2i(W - 1, q[0])) + Vector3(G / 2, 0, 0)
		var s := HdProps.make("Rohr_Stutzen", p)
		s.rotation.z = PI
		gitter.add_child(s)
		_schild(p + Vector3(0.10, 0.115, 0.06), ("WARM" if q[1] == 1 else "KALT") if zu.size() > 1 else "BECKEN", FARBE[q[1]])
	var mp := Vector3(0, H * G / 2.0 + 0.11, 0.0) if H < 4 else Vector3(-1.44, 0.79, 0.0)
	gitter.add_child(HdProps.make("Manometer", mp))
	nadel = HdProps.make("Manometer_Zeiger", mp)
	gitter.add_child(nadel)
	rahmen = MeshInstance3D.new()                              # Auswahl: vier Winkel aus Licht
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var a := G / 2 - 0.004
	var d := 0.012
	for i in 4:
		var u := Vector3(cos(i * PI / 2), sin(i * PI / 2), 0)
		var v := Vector3(-u.y, u.x, 0)
		for s in [-1.0, 1.0]:
			var e: Vector3 = u * a + v * a * s
			var f: Vector3 = e - v * s * 0.075
			var qd := [e, f, f - u * d, e - u * d]
			for k in [0, 1, 2, 0, 2, 3]:
				im.surface_add_vertex(qd[k])
	im.surface_end()
	rahmen.mesh = im
	var rm := StandardMaterial3D.new()
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.cull_mode = BaseMaterial3D.CULL_DISABLED
	rm.no_depth_test = true
	rm.albedo_color = Color(1.0, 0.86, 0.45)
	rahmen.material_override = rm
	gitter.add_child(rahmen)

func _schild(p: Vector3, s: String, f: Color) -> void:
	var l := Label3D.new()
	l.text = s
	l.font = load("res://fonts/Caladea-Bold.ttf")
	l.font_size = 40
	l.pixel_size = 0.0010
	l.outline_size = 8
	l.outline_modulate = Color(0.05, 0.04, 0.03)
	l.modulate = f.lerp(Color.WHITE, 0.45)
	l.position = p
	gitter.add_child(l)

func zeigen() -> void:                                         # nasse Rohre, Lecks und Strahlen neu zeichnen
	var e := pruefen()
	for c in zelle:
		(zelle[c].node as MeshInstance3D).material_overlay = _nassmat(e.nass[c]) if e.nass.has(c) else null
	for s in strahlen:
		s.queue_free()
	strahlen.clear()
	lecks = e.lecks
	for i in mini(5, lecks.size()):
		var q: Array = lecks[i]
		var c: Vector2i = q[0]
		var d: Vector2i = RI[q[1]]
		var r := Vector3(d.x, -d.y, 0)
		var p := _ort(c) + r * (G / 2 - 0.01) + Vector3(0, 0, 0.0)
		var s: MeshInstance3D = Castle.water_jet(p, p + r * (0.10 + 0.05 * (i % 3)) + Vector3(0, -0.55 if d.y >= 0 else -0.42, 0.20), 0.014, 0.034)
		s.position.z = 0.055
		gitter.add_child(s)
		strahlen.append(s)
	if e.ok and laeuft and not fertig:
		_geschafft()

func drehen(c: Vector2i, um := -1, wer := "filch") -> void:
	if not zelle.has(c) or fertig:
		return
	var z: Dictionary = zelle[c]
	if z.fest:
		if wer == "filch":
			g.audio.play("clank", -8.0, 0.6)
			_sagt(["Festgerostet. Wie mein Rücken.", "Das hält. Seit 1743.", "Rührt sich nicht. Sympathisch."].pick_random(), "Filch")
			var n: MeshInstance3D = z.node
			var tw := n.create_tween()
			tw.tween_property(n, "rotation:z", z.rz + 0.05, 0.05)
			tw.tween_property(n, "rotation:z", z.rz, 0.08)
		return
	z.k = posmod(z.k + um, 4)
	z.rz += um * PI / 2
	var tw2 := (z.node as MeshInstance3D).create_tween()
	tw2.tween_property(z.node, "rotation:z", z.rz, 0.14).set_trans(Tween.TRANS_BACK)
	if wer == "filch":
		gedreht += 1
		zuletzt = c
	g.audio.play("clank", -13.0, rng.randf_range(1.25, 1.5))
	zeigen()

# ---------------- Oberfläche ----------------
func _ui_bauen() -> void:
	var ui: GameUI = g.ui
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.full.add_child(root)
	zeit_b = ui.bar(Color(0.30, 0.55, 0.80), 560, 16)
	ui.place(zeit_b, Control.PRESET_CENTER_TOP, -280, 26, 280, 42)
	root.add_child(zeit_b)
	stand_l = RichTextLabel.new()
	stand_l.bbcode_enabled = true
	stand_l.fit_content = true
	stand_l.scroll_active = false
	stand_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in [["normal_font", ui.font_r], ["bold_font", ui.font_b]]:
		stand_l.add_theme_font_override(k[0], k[1])
	stand_l.add_theme_font_size_override("normal_font_size", 21)
	stand_l.add_theme_font_size_override("bold_font_size", 21)
	stand_l.add_theme_color_override("default_color", Color(0.96, 0.9, 0.76))
	ui.outline(stand_l, 6)
	ui.place(stand_l, Control.PRESET_CENTER_TOP, -430, 50, 430, 112)
	stand_l.text = "[center][b]Stufe %d.[/b] %s[/center]" % [stufe, NEU[stufe]]
	root.add_child(stand_l)
	spruch_box = PanelContainer.new()
	spruch_box.add_theme_stylebox_override("panel", ui.dark(0.86))
	spruch_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(spruch_box, Control.PRESET_BOTTOM_LEFT, 40, -190, 480, -110)
	spruch_box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	root.add_child(spruch_box)
	spruch = ui.lbl(21, Color(0.86, 0.93, 1.0), ui.font_i)
	spruch.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	spruch.custom_minimum_size = Vector2(400, 0)
	spruch_box.add_child(spruch)
	spruch_box.visible = false
	var hl: Label = ui.lbl(16, Color(0.9, 0.84, 0.7))
	ui.outline(hl, 5)
	hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hl.text = "Linksklick: rechtsherum   ·   Rechtsklick: linksherum   ·   oder Pfeiltasten + Enter   ·   Esc: aufgeben"
	ui.place(hl, Control.PRESET_CENTER_BOTTOM, -430, -34, 430, -10)
	root.add_child(hl)

func _sagt(s: String, wer := "Myrte") -> void:
	if spruch == null:
		return
	spruch.text = "%s: „%s“" % [wer, s]
	spruch.add_theme_color_override("font_color", Color(0.86, 0.93, 1.0) if wer == "Myrte" else Color(0.97, 0.92, 0.8))
	spruch_box.visible = true
	spruch_t = 7.0

# ---------------- Ablauf ----------------
func beginn() -> void:
	if laeuft:
		return
	laeuft = true
	fertig = false
	gedreht = 0
	var b := buch()
	stufe = clampi(int(b.stufe), 1, 5)
	g.control_lock = true
	await _bild()
	if int(b.n) == 0 and not b.get("intro", false):
		b["intro"] = true
		await g.say([
			["filch", "Das Wasser steht im TREPPENHAUS, Myrte!"],
			["myrte", "Ich habe GEWEINT! Darf man nicht mal mehr weinen? In seinem EIGENEN Klo?"],
			["filch", "Man weint in ein TASCHENTUCH. Nicht in die LEITUNG."],
			["myrte", "Taschentücher fallen durch mich DURCH! Buhuuu!"],
			["filch", "Was hast du mit den Rohren gemacht?"],
			["myrte", "Ich bin durchgeflogen. Mit Schwung. Sie haben sich so schön gedreht …"]])
	else:
		await g.say([
			[["myrte", "Sie sind ZURÜCK! Ich hab extra was kaputt gemacht."], ["filch", "Das ist kein Kompliment, Myrte."], ["myrte", "Doch."]],
			[["filch", "Schon wieder?"], ["myrte", "Ein Mädchen hat mich „durchsichtig“ genannt."], ["filch", "… Du BIST durchsichtig."], ["myrte", "Aber wie sie es GESAGT hat!"]],
			[["myrte", "Heute hab ich mir Mühe gegeben. Schauen Sie mal hinter die Klappe."], ["filch", "Ich will nicht."], ["myrte", "Tun aber alle, was sie nicht wollen. Willkommen in meinem LEBEN. Meinem ehemaligen."]]][int(b.n) % 3])
	g.control_lock = true
	erzeugen()
	await g.ui.fade(1.0, 0.35)
	g.cine_begin()
	g.ui.letterbox(false, 0.01)
	g.place_actor(g.filch, STAND + Vector3(0, Annex.Y0 + 0.02, 0), PI / 2)
	if is_instance_valid(myrte):
		myrte.global_position = Vector3(29.15, Annex.Y0, -20.95)
		myrte.look_target = null
		myrte.turn_body = false
		myrte.yaw = -PI / 2 + 0.75
		myrte.base_yaw = myrte.yaw
	_gitter_bauen()
	_klappe(0.0)
	wahl = Vector2i(0, zu[0][0])
	g.cine_shot(Vector3(26.55, Annex.Y0 + 1.50, ORT.z - 0.28), Vector3(ORT.x, Annex.Y0 + 1.37, ORT.z - 0.28), 42.0)
	_wasser_bauen()
	await g.ui.fade(0.0, 0.4)
	var k := 0.0
	g.audio.play("clank", -6.0, 0.7)
	while k < 1.0:
		k = minf(1.0, k + g.get_process_delta_time() * 1.9)
		_klappe(smoothstep(0.0, 1.0, k))
		await g.get_tree().process_frame
	_ui_bauen()
	zeit0 = STUFEN[stufe][2]
	zeit = zeit0
	stich = 10.0
	spruch_t = 0.0
	g.ui.choice_panel = root                                  # Maus frei, Esc kommt als -1 an
	g.ui.choice_made.connect(_esc)
	if g.dev_mode == "":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	spiel = true
	zeigen()

var spiel := false
var _sieh := 0.0

func _wasser_bauen() -> void:
	wasser = MeshInstance3D.new()
	var pl := PlaneMesh.new()
	pl.size = Vector2(13.7, 12.9)
	pl.subdivide_width = 12
	pl.subdivide_depth = 12
	wasser.mesh = pl
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/wasser.gdshader")
	m.set_shader_parameter("tief", Color(0.09, 0.11, 0.11))
	m.set_shader_parameter("flach", Color(0.20, 0.24, 0.23))
	m.set_shader_parameter("alpha", 0.55)
	m.set_shader_parameter("wellen", 0.7)
	m.set_shader_parameter("flow", Vector2(0.12, 0.05))
	wasser.material_override = m
	wasser.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(wasser)
	wasser.position = Vector3(23.1, Annex.Y0 + 0.03, -18.5)

func _esc(i: int) -> void:
	if i != -1 or not spiel or fertig:
		return
	if t - esc_t < 3.0:
		_ende(false, true)
	else:
		esc_t = t
		_sagt("Aufgeben? Dann noch einmal Esc.", "Filch")

func _zelle_unter(p: Vector2) -> Vector2i:
	var cam: Camera3D = g.cine_cam
	var o := cam.project_ray_origin(p)
	var r := cam.project_ray_normal(p)
	var inv := gitter.global_transform.affine_inverse()
	o = inv * o
	r = inv.basis * r
	if absf(r.z) < 0.001:
		return Vector2i(-1, -1)
	var q := o + r * ((0.05 - o.z) / r.z)
	return Vector2i(int(floor(q.x / G + W / 2.0)), int(floor(H / 2.0 - q.y / G)))

func _input(e: InputEvent) -> void:
	if not spiel or fertig or g.state != "play":
		return
	if e is InputEventMouseMotion:
		var c := _zelle_unter((e as InputEventMouseMotion).position)
		if zelle.has(c):
			wahl = c
	elif e is InputEventMouseButton and e.pressed and (e as InputEventMouseButton).button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		var c := _zelle_unter((e as InputEventMouseButton).position)
		if zelle.has(c):
			wahl = c
			drehen(c, -1 if (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT else 1)
			get_viewport().set_input_as_handled()
	else:
		var d := Vector2i.ZERO
		for q in [["ui_left", Vector2i(-1, 0)], ["ui_right", Vector2i(1, 0)], ["ui_up", Vector2i(0, -1)], ["ui_down", Vector2i(0, 1)]]:
			if e.is_action_pressed(q[0]):
				d = q[1]
		if e is InputEventKey and e.pressed and not e.echo:
			match (e as InputEventKey).physical_keycode:
				KEY_A: d = Vector2i(-1, 0)
				KEY_D: d = Vector2i(1, 0)
				KEY_W: d = Vector2i(0, -1)
				KEY_S: d = Vector2i(0, 1)
		if d != Vector2i.ZERO:
			wahl = Vector2i(posmod(wahl.x + d.x, W), posmod(wahl.y + d.y, H))
			g.audio.play("click", -20.0, 1.6)
			get_viewport().set_input_as_handled()
		elif e.is_action_pressed("ui_accept") or (e is InputEventKey and e.pressed and not e.echo and (e as InputEventKey).physical_keycode == KEY_E):
			drehen(wahl)
			get_viewport().set_input_as_handled()

func _process(dt: float) -> void:
	t += dt
	if not laeuft:                                           # aufbauen, sobald die Geschichte des Jahres durch ist
		_sieh -= dt
		if _sieh <= 0.0 and an != null and g.frei():
			_sieh = 1.0
			if (int(g.chapter) >= 4 and its.is_empty()) or offen() == pfuetzen.is_empty():
				spawn()
		return
	if not spiel or g.state != "play":
		return
	if rahmen and is_instance_valid(rahmen):
		rahmen.position = rahmen.position.lerp(_ort(wahl) + Vector3(0, 0, 0.085), minf(1.0, dt * 22.0))
		rahmen.scale = Vector3.ONE * (1.0 + 0.02 * sin(t * 5.0))
	if fertig:
		return
	zeit -= dt * (0.75 + 0.25 * mini(2, lecks.size()))
	zeit_b.value = zeit / zeit0 * 100.0
	var voll := 1.0 - clampf(zeit / zeit0, 0.0, 1.0)
	wasser.position.y = Annex.Y0 + 0.03 + 0.24 * voll
	nadel.rotation.z = deg_to_rad(225.0 - 270.0 * clampf(voll + 0.02 * sin(t * 13.0) * minf(1.0, lecks.size()), 0.0, 1.0))
	spruch_t -= dt
	if spruch_t < 2.0 and spruch_box.visible:
		spruch_box.visible = false
	if spruch_t < -4.0:
		_sagt(GEDICHT[plapper % GEDICHT.size()])
		plapper += 1
	if stufe >= 5:
		stich -= dt
		if stich <= 0.0:
			stich = rng.randf_range(11.0, 15.0)
			var frei := zelle.keys().filter(func(c): return not zelle[c].fest and zelle[c].soll >= 0 and c != zuletzt and c != wahl)
			if not frei.is_empty():
				g.audio.play("cackle", -12.0, 1.7)
				_sagt(["Hihi. Hoppla.", "Ich bin AUSGERUTSCHT. Durch das Rohr.", "Das war schief. Jetzt ist es anders schief."].pick_random())
				drehen(frei[rng.randi() % frei.size()], 1, "myrte")
	if zeit <= 0.0:
		_ende(false)

func _geschafft() -> void:
	fertig = true
	g.audio.play("success", -4.0)
	rahmen.visible = false
	for k in 40:                                               # Wasser läuft ab, Zeiger fällt
		await g.get_tree().process_frame
		wasser.position.y = maxf(Annex.Y0 + 0.012, wasser.position.y - 0.007)
		nadel.rotation.z = lerpf(nadel.rotation.z, deg_to_rad(225.0), 0.1)
	_sagt("Dicht. DICHT! Hört ihr das? Nein! Weil es NICHT TROPFT!", "Filch")
	await g.get_tree().create_timer(1.6, false).timeout
	_ende(true)

func _ende(gut: bool, auf := false) -> void:
	if not spiel:
		return
	fertig = true
	spiel = false
	if g.ui.choice_made.is_connected(_esc):
		g.ui.choice_made.disconnect(_esc)
	if not gut:
		g.audio.play("fail", -4.0)
	await g.ui.fade(1.0, 0.4)
	g.ui.choice_panel = null
	root.queue_free()
	root = null
	spruch = null
	gitter.queue_free()
	gitter = null
	strahlen.clear()
	wasser.queue_free()
	_klappe(0.0)
	if is_instance_valid(myrte):
		myrte.global_position = MY + Vector3(0, Annex.Y0, 0)
		myrte.turn_body = true
		myrte.look_target = g.filch
	if g.dev_mode == "" and g.state == "play":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	g.cine_end()
	g.place_actor(g.filch, Vector3(ORT.x - 1.7, Annex.Y0 + 0.02, ORT.z), PI / 2)
	g.set_camera_behind(g.filch)
	laeuft = false
	var b := buch()
	if gut:
		var rest := int(zeit / zeit0 * 6.0)
		g.day_done["rohr"] = stufe
		b.n = int(b.n) + 1
		Bilanz.plus(g, "rohr", 1)
		var alt := stufe
		b.stufe = mini(5, stufe + 1)
		g.ui.show_card("Rohrbruch", "Alles dicht", "Stufe %d · %d-mal gedreht · noch %d Sekunden Luft" % [alt, gedreht, int(zeit)])
		g.add_sickel(8 + alt * 2 + rest, "Rohrbruch")
		g.add_ansehen(3.0, "Das Treppenhaus ist wieder trocken")
		spawn()
		await g.ui.fade(0.0, 0.4)
		if alt >= 5 and not b.get("ente", false):
			b["ente"] = true
			await _ente_geben()
	else:
		spawn()
		if not auf:
			g.add_ansehen(-2.0, "Es tropft in die Große Halle. Auf Snape.")
		await g.ui.fade(0.0, 0.4)
		g.bubble(g.filch, "Dann eben nochmal. Rohre haben noch nie gewonnen." if not auf else "Ich hole nur … Werkzeug.", 3.0, 2.25)

func _ente_geben() -> void:
	await g.say([
		["myrte", "Sie waren jetzt fünfmal da. Freiwillig!"],
		["filch", "Es stand auf der LISTE."],
		["myrte", "Ich hab was für Sie. Das hat mal ein Junge ins Klo fallen lassen. Vor vielen Jahren. Er hat geweint. Es war schön."],
		["erzaehler", "Eine Quietscheente. Sie ist gelb. Sie hat alles gesehen."],
		["filch", "Was soll ich denn mit einer ENTE?"],
		["myrte", "Dann denken Sie an mich, wenn Sie baden."],
		["filch", "… Ich bade nicht."], ["myrte", "Das merkt man. Buhuuu!"]])
	g.erfolge.gib("ente")
	g.audio.play("quietsch", -2.0)
	g.ui.toast("Die Ente sitzt jetzt auf dem Schreibtisch im Büro.", 3.0)
	ente()

# ---------------- Die Ente im Büro ----------------
var ente_n: MeshInstance3D
const ENTE_P := Vector3(-0.05, 0.823, -64.1)

func ente() -> void:
	if ente_n or g.castle == null or not buch().get("ente", false):
		return
	ente_n = HdProps.make("Quietscheente", ENTE_P + Vector3(0, Annex.Y0, 0), 0.5, { "scale": 1.25 })
	add_child(ente_n)
	g.add_interact({ "pos": ENTE_P + Vector3(0, Annex.Y0 - 0.8, 0), "r": 1.25, "who": "filch", "extra": true, "immer": true, "rang": -0.3, "label": "Ente drücken", "on_done": func():
		g.audio.play("quietsch", -3.0, rng.randf_range(0.92, 1.1))
		var tw := ente_n.create_tween()
		tw.tween_property(ente_n, "scale", Vector3(1.4, 0.8, 1.4), 0.06)
		tw.tween_property(ente_n, "scale", Vector3.ONE * 1.25, 0.25).set_trans(Tween.TRANS_ELASTIC)
		if rng.randf() < 0.3:
			g.bubble(g.filch, ["Wenigstens EINER antwortet hier.", "Nicht vor den Schülern.", "Mrs. Norris darf davon nichts wissen."].pick_random(), 2.4, 2.25) })
