# Der Raum der Wünsche (freies Spiel ab Jahr 5): an der Wand, an der nichts ist, dreimal vorbeigehen und dabei fest an etwas denken.
#  - „alles Verlorene“: Halle voller Gerümpel, jeden Tag drei Dinge von der Suchliste, ganz hinten ein alter Brief
#  - „ein richtig dreckiger Boden“: Wischparadies auf Zeit, mit Bestleistung – und Peeves
#  - „es ist DRINGEND“: Nachttöpfe
class_name Wunschraum
extends Node3D

const Y0 := Annex.Y0
const WAND := Vector3(-3.72, 0.0, -38.1)          # dieselbe Stelle wie in Kapitel 8
const MITTE := Vector3(-40.0, Y0, 44.0)
const B := 18.0                                   # Breite (x)
const L := 28.0                                   # Länge (z), Tür bei z = 30
const REIN := Vector3(-40.0, Y0, 32.0)
const BRIEF := Vector3(-40.0, Y0, 55.6)
const ZEIT := 70.0

# Suchliste: [Modell, Name, Werte, Filch dazu]
const SACHEN := [
	["Ohrenschuetzer", "Flauschige Ohrenschützer", {}, "Rosa. ROSA. Und trotzdem hat sie einer vermisst."],
	["Socke", "Ein einzelner Socken", { "scale": 1.3 }, "Der andere ist in der Wäsche. Seit 1979."],
	["Falscher_Bart", "Ein falscher Bart", {}, "Bei wem ist der abgefallen? Und warum ist er noch WARM?"],
	["Hammer", "Mein alter Hammer", {}, "MEIN HAMMER! 1987 verlegt. Ich hab dem Flitwick zwölf Jahre lang misstraut."],
	["Schluesselbund", "Ein Bund Ersatzschlüssel", { "scale": 1.2 }, "Neunzehn Schlüssel. Und keiner weiß, wofür. Herrlich."],
	["Goldenes_Ei", "Ein goldenes Ei", { "scale": 0.8 }, "Wenn man's aufmacht, kreischt es. Wie die Zweitklässler."],
	["Stab_Geknickt", "Ein geknickter Zauberstab", { "scale": 1.3 }, "Mit Klebeband. Hab ich auch versucht. Also … bei einem Freund."],
	["Teetasse", "Eine Tasse mit Nasenabdruck", { "scale": 1.2 }, "Die beißt. Das ist keine Tasse, das ist eine Drittklässlerin."],
	["Globus", "Ein Globus ohne Australien", { "scale": 0.8 }, "Da hat einer Australien rausradiert. Erdkunde ist abgewählt, was?"],
	["Fund_Frisbee", "Ein bissiger Frisbee", {}, "Verboten seit 1989. Hat 1989 gebissen."],
	["Trollzahn", "Ein Trollzahn", { "scale": 1.2 }, "Mit Loch. Der hätte öfter putzen sollen. Der ganze Kerl."],
	["Monsterbuch_Unten", "Ein sehr stilles Monsterbuch", {}, "Schläft. … Leise, meine Süße. Gaaanz leise."],
]
# Verstecke (örtlich, Höhe = Ablage)
const VERSTECKE := [Vector3(-6.9, 0, 4.4), Vector3(-1.15, 0, 9.4), Vector3(6.9, 0, 6.3), Vector3(-7.9, 0, 13.6), Vector3(1.2, 0, 14.6), Vector3(7.9, 0, 12.2),
	Vector3(-3.6, 0, 17.35), Vector3(3.6, 0, 11.95), Vector3(-7.6, 0, 21.0), Vector3(7.7, 0, 20.2), Vector3(3.4, 0, 22.7), Vector3(-3.5, 0, 6.75)]

var g
var fr
var an: Annex
var huelle: Node3D                # Raumhülle, bleibt nach dem ersten Besuch stehen
var inhalt: Node3D
var koll: Array = []
var its: Array = []
var tuer: Node3D
var licht: OmniLight3D
var seite := 0
var runden := 0
var t_letzte := -99.0
var t := 0.0
var drin := ""                    # welcher Wunsch gerade offen ist
var liste_heute: Array = []
var gefunden := 0
# Wischparadies
var w_an := false
var w_zeit := 0.0
var w_bild: Image
var w_tex: ImageTexture
var w_rest := 1.0
var w_peeves: Peeves
var w_cd := 9.0
var w_neu := false

func setup(game, f) -> void:
	g = game
	fr = f
	an = f.annex
	name = "Wunschraum"

func offen() -> bool:
	return int(g.chapter) >= 4 and g.frei() and g.castle != null and an != null

func spawn() -> void:                   # neuer Tag: Tür weg, neue Liste
	if drin != "" and an.zone_of(g.filch.global_position) == "wuensche":
		return
	_abbau()
	runden = 0

func _exit_tree() -> void:
	_wisch_ende_still()

# Eintrag im Notizbuch
func liste() -> Array:
	if not offen():
		return []
	var w: Dictionary = g.ruf.wege
	var d := "Im Korridor, links, wo NICHTS ist. Dreimal dran vorbeigehen und fest an etwas denken. %s Ich geh nur zufällig dreimal vorbei." % ("Umbridge hat davon gefaselt. Ich glaub ihr kein Wort." if int(g.chapter) >= 8 else "Der Schulleiter hat mal beim Frühstück erzählt, da sei nachts ein Zimmer voller Nachttöpfe gewesen. Am nächsten Tag war es weg. Ich glaub ihm kein Wort.")
	if int(w.get("wr_wisch", 0)) > 0:
		d += "\nBester Boden: %d %% in %d Sekunden." % [int(w.wr_wisch), int(ZEIT)]
	if bool(w.get("wr_brief", false)):
		d += "\nDer Brief hängt jetzt im Büro."
	return [{ "id": "wunsch", "title": "Die Wand, an der nichts ist", "area": "castle", "status": "open", "pay": "was man gerade braucht", "desc": d, "spawn": Callable() }]

func _process(dt: float) -> void:
	t += dt
	if g == null or not offen():
		return
	if drin == "":
		_wand_pruefen()
	elif w_an:
		_wischen(dt)

# ---------------- Dreimal vorbei ----------------
func _wand_pruefen() -> void:
	var p: Vector3 = g.filch.global_position
	if g.active != g.filch or g.control_lock or g.in_cine or g.dark_level or absf(p.x) > 4.0 or p.y < -1.0 or p.y > 3.0 or absf(p.z - WAND.z) > 9.0:
		seite = 0
		if t - t_letzte > 30.0:
			runden = 0
		return
	var dz: float = p.z - WAND.z
	if absf(dz) < 1.6:
		return
	var s := 1 if dz > 0.0 else -1
	if seite != 0 and s != seite:
		runden = runden + 1 if t - t_letzte < 22.0 else 1
		t_letzte = t
		match runden:
			2: g.bubble(g.filch, ["Ich geh hier nur … auf und ab. Darf man ja wohl.", "Nochmal. Sieht ja keiner."].pick_random(), 2.4, 2.25)
			3: _wunsch()
	seite = s

func _wunsch() -> void:
	runden = 0
	g.audio.play("roecheln", -10.0, 0.55)
	var c: int = await g.choose("Die Wand räuspert sich. Woran denkst du?", [
		"„Wo landet eigentlich alles, was hier je verschwunden ist?“",
		"„Ein Boden. Ein großer, DRECKIGER Boden. Nur für mich.“",
		"„Ich muss mal. Es ist DRINGEND.“"], "Drei Schritte hin, drei Schritte her. Jetzt fest dran denken.")
	if c < 0 or not offen():
		return
	g.control_lock = true
	_tuer_auf()
	await g.get_tree().create_timer(1.9).timeout
	g.control_lock = false
	if not bool(g.ruf.wege.get("wr_da", false)):
		g.ruf.wege["wr_da"] = true
		await g.say([["filch", "Da … da war eben noch WAND. Die hab ich selbst verputzt!"], ["norris", "Mrau."], ["filch", "Ja, ja. Du hast es gewusst. Du weißt immer alles."]])
	drin = ["verloren", "wisch", "topf"][c]
	_huelle()
	_abbau_inhalt()
	inhalt = Node3D.new()
	g.lnode(inhalt)
	inhalt.global_position = MITTE - Vector3(0, 0, L / 2)
	match drin:
		"verloren": _verloren()
		"wisch": _paradies()
		"topf": _toepfe()
	its.append(g.add_interact({ "pos": WAND + Vector3(0.9, 0, 0), "r": 1.7, "who": "filch", "label": "Hineingehen", "immer": true, "on_done": _hinein }))
	its.append(g.add_interact({ "pos": REIN + Vector3(0, 0, -1.1), "r": 1.6, "who": "filch", "label": "Zurück in den Korridor", "immer": true, "extra": true, "cond": func(): return not w_an, "on_done": _hinaus }))

func _tuer_auf() -> void:
	tuer = Node3D.new()
	tuer.add_child(HdProps.make("Rahmen_120_220", Vector3.ZERO))
	tuer.add_child(HdProps.make("Tuer_120_220", Vector3(0, 0, 0.12)))
	g.lnode(tuer)
	tuer.global_position = WAND + Vector3(-0.62, 0, 0)
	tuer.rotation.y = PI / 2
	tuer.scale.y = 0.92
	licht = OmniLight3D.new()
	licht.light_color = Color(1.0, 0.8, 0.5)
	licht.omni_range = 5.0
	licht.light_energy = 0.0
	g.lnode(licht)
	licht.global_position = WAND + Vector3(0.8, 1.4, 0)
	g.audio.play("roecheln", -6.0, 0.6)
	var tw := tuer.create_tween()
	tw.tween_property(tuer, "global_position:x", WAND.x - 0.08, 1.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(licht, "light_energy", 2.2, 1.5)

func _hinein() -> void:
	await an.travel(REIN, 0.0)
	match drin:
		"verloren": _verloren_start()
		"wisch": _wisch_start()
		"topf": _topf_start()

func _hinaus() -> void:
	_wisch_ende_still()
	await an.travel(WAND + Vector3(1.7, 0, 0), PI / 2)
	_abbau()
	g.audio.play("roecheln", -12.0, 0.7)
	g.bubble(g.filch, ["Wand. Wie immer. Hab ich doch gesagt.", "Nichts zu sehen. Weitergehen. Auch ich."].pick_random(), 2.6, 2.25)

func _abbau_inhalt() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	for c in koll:
		g.castle.remove_collider(c)
	koll.clear()
	if is_instance_valid(inhalt):
		inhalt.queue_free()
	inhalt = null

func _abbau() -> void:
	_wisch_ende_still()
	_abbau_inhalt()
	if is_instance_valid(tuer):
		var tw := tuer.create_tween()
		tw.tween_property(tuer, "global_position:x", WAND.x - 0.62, 0.9)
		tw.tween_callback(tuer.queue_free)
	if is_instance_valid(licht):
		licht.queue_free()
	tuer = null
	licht = null
	if drin != "":
		g.ui.set_objective("")
	drin = ""

# ---------------- Raumhülle: gotische Halle mit Nachtfenstern ----------------
func _huelle() -> void:
	if is_instance_valid(huelle):
		return
	huelle = Node3D.new()
	g.lnode(huelle)
	huelle.global_position = MITTE - Vector3(0, 0, L / 2)
	an.shell("wuensche", null, null, null)
	var boden := MeshInstance3D.new()
	boden.mesh = HdMat.box(Vector3(B + 0.8, 0.2, L + 0.8))
	boden.material_override = HdMat.surf("flag", Color(0.30, 0.27, 0.235), { "rough_mul": 0.5 })
	boden.position = Vector3(0, -0.1, L / 2)
	huelle.add_child(boden)
	var decke := MeshInstance3D.new()
	decke.mesh = HdMat.box(Vector3(B + 0.8, 0.2, L + 0.8))
	decke.material_override = HdMat.surf("wood_dark", Color(0.12, 0.08, 0.055))
	decke.position = Vector3(0, 13.0, L / 2)
	huelle.add_child(decke)
	for i in 4:
		var z := 3.5 + i * 7.0
		huelle.add_child(HdProps.make("Halle_Joch_A" if i % 2 else "Halle_Joch_B", Vector3(-B / 2, 0, z), PI / 2))
		huelle.add_child(HdProps.make("Halle_Joch_B" if i % 2 else "Halle_Joch_A", Vector3(B / 2, 0, z), -PI / 2))
	huelle.add_child(HdProps.make("Halle_Pfeiler", Vector3(-B / 2, 0, 0.1), PI / 2))
	huelle.add_child(HdProps.make("Halle_Pfeiler", Vector3(B / 2, 0, L - 0.1), -PI / 2))
	huelle.add_child(HdProps.make("Halle_Stirn_Tuer", Vector3(0, 0, 0.0), 0.0))
	huelle.add_child(HdProps.make("Halle_Stirn_Fenster", Vector3(0, 0, L), PI))
	var bx: Array = []
	for i in 5:
		bx.append(Transform3D(Basis(), Vector3(0, 9.02, i * 7.0)))
	HdProps.viele(huelle, "Halle_Binder", bx)
	an.raumlicht("wuensche", Color(0.44, 0.41, 0.48), 1.15)
	for i in 6:                         # warme Laterneninseln abwechselnd links und rechts, dazu kaltes Fensterlicht
		var ol := OmniLight3D.new()
		ol.position = Vector3(-4.4 if i % 2 else 4.4, 4.6, 3.0 + i * 4.4)
		ol.light_color = Color(1.0, 0.7, 0.4)
		ol.light_energy = 3.4
		ol.omni_range = 12.0
		ol.light_specular = 0.3
		ol.shadow_enabled = i in [1, 4]
		ol.shadow_blur = 1.6
		huelle.add_child(ol)
	var mond := SpotLight3D.new()
	mond.light_color = Color(0.55, 0.68, 1.0)
	mond.light_energy = 12.0
	mond.spot_range = 30.0
	mond.spot_angle = 24.0
	mond.shadow_enabled = true
	huelle.add_child(mond)
	mond.position = Vector3(0, 11.0, L - 0.8)
	mond.look_at(huelle.global_position + Vector3(0, 0.0, L - 12.0))

func _ding(n: String, p: Vector3, yaw := 0.0, o := {}) -> MeshInstance3D:
	var mi := HdProps.make(n, p, yaw, o)
	inhalt.add_child(mi)
	return mi

func _block(x0: float, x1: float, z0: float, z1: float, h: float) -> void:      # örtliche Maße
	var c := { "minX": MITTE.x + x0, "maxX": MITTE.x + x1, "minZ": MITTE.z - L / 2 + z0, "maxZ": MITTE.z - L / 2 + z1, "top": Y0 + h, "bottom": Y0 }
	g.castle.add_box_collider(c, true, 5)
	koll.append(c)

func _leuchter(orte: Array) -> void:                   # [Ort, Drehung, Größe]
	var fl: Array = []
	for o in orte:
		_ding("Armleuchter", o[0], o[1], { "scale": o[2] })
		var b := Transform3D(Basis(Vector3.UP, o[1]).scaled(Vector3.ONE * o[2]), o[0])
		for d in [Vector3(0, 0.565, 0), Vector3(0.15, 0.475, 0), Vector3(-0.15, 0.475, 0), Vector3(0, 0.475, 0.15), Vector3(0, 0.475, -0.15)]:
			fl.append(b * d)
	HdProps.flammen(inhalt, fl, 0.62, 0.0, [], 0.25)

func _kerzen(orte: Array) -> void:
	var fl: Array = []
	for p in orte:
		_ding("Kerzenhalter", p, p.x)
		fl.append(p + Vector3(0, 0.215, 0))
	HdProps.flammen(inhalt, fl, 0.3)

# ================================================================ Alles Verlorene
func _verloren() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 71
	var xf := {}
	var zellen: Array = []
	# acht Berge, links und rechts vom Mittelgang; außen kommt man an der Wand entlang
	for z in [5.6, 10.7, 15.8, 20.9]:
		for x in [-5.0, 5.0]:
			zellen.append([Vector3(x + rng.randf_range(-0.35, 0.35), 0, z), Vector2(3.9, 2.9), rng.randf_range(2.9, 4.4)])
	for q in zellen:
		_berg(q[0], q[1], q[2], rng, xf)
		_block(q[0].x - q[1].x / 2, q[0].x + q[1].x / 2, q[0].z - q[1].y / 2, q[0].z + q[1].y / 2, q[2] + 0.8)
	for n in xf:
		HdProps.viele(inhalt, n, xf[n])
	# Besonderheiten
	_ding("Kabinett", Vector3(-7.9, 0, 24.6), 2.2)
	_block(-8.6, -7.2, 23.9, 25.3, 2.5)
	_merken(Vector3(-7.0, 0, 23.9), "Schwarzer Schrank", func():
		g.audio.play("clank", -12.0, 0.6)
		await g.say([["filch", "Ein Schrank. Schwarz, riesig, kaputt. Davor ein angebissener Apfel."], ["filch", "GRÜNER Apfel. Slytherin. … Na, der wird den schon nicht reparieren. Repariert ja nie einer was hier. Außer mir."]] if int(g.chapter) <= 9
			else [["filch", "DER Schrank. Durch den sind sie reingekommen. In jener Nacht."], ["filch", "Und ich stand hier drin und hab mich über einen APFEL aufgeregt."], ["norris", "Mrr."]]))
	_ding("Lesetisch", Vector3(7.6, 0, 24.8), -0.9)
	_block(6.7, 8.5, 24.1, 25.5, 0.8)
	_ding("Bueste_Diadem", Vector3(7.5, 0.77, 24.8), PI + 0.75)
	_merken(Vector3(6.6, 0, 23.8), "Büste mit Krönchen abstauben" if int(g.chapter) < 10 else "Büste ohne Krönchen", _diadem)
	if int(g.chapter) >= 10:              # nach der Schlacht ist das Diadem fort
		for c in inhalt.get_children():
			if c.name.begins_with("Bueste"):
				c.visible = false
	_kerzen([Vector3(7.95, 0.77, 25.1), Vector3(6.95, 0.77, 24.45)])
	for lp in [Vector3(7.0, 1.45, 24.1), Vector3(-6.7, 1.9, 23.2)]:      # Büste und Schrank bekommen eigenes Licht
		var ol := OmniLight3D.new()
		ol.light_color = Color(1.0, 0.76, 0.46)
		ol.light_energy = 1.7
		ol.omni_range = 4.5
		ol.position = lp
		inhalt.add_child(ol)
	# Pult mit dem Brief vor dem großen Fenster
	_ding("Pruefungspult", Vector3(0, 0, BRIEF.z - 30.0 + 0.55), PI)
	_block(-0.5, 0.5, BRIEF.z - 30.0 + 0.15, BRIEF.z - 30.0 + 0.95, 0.8)
	# Suchliste
	liste_heute.clear()
	gefunden = 0
	var orte := VERSTECKE.duplicate()
	var wahl := range(SACHEN.size())
	var r2 := RandomNumberGenerator.new()
	r2.seed = Wetter.wurf("wr%d-%d" % [int(g.chapter), g.day]) * 977 + g.day
	for i in 3:
		var k: int = wahl[r2.randi() % wahl.size()]
		wahl.erase(k)
		var o: Vector3 = orte[r2.randi() % orte.size()]
		orte.erase(o)
		_versteck(k, o, r2)

func _merken(p: Vector3, was: String, tun: Callable) -> void:
	its.append(g.add_interact({ "pos": inhalt.global_position + p, "r": 1.5, "who": "filch", "label": was, "immer": true, "extra": true, "rang": 0.5, "on_done": tun }))

# Ein Berg Gerümpel: dichter Kern aus Möbeln, Truhen und Koffern in Lagen, obendrauf Kleinkram.
# Ein Höhenraster merkt sich, wie hoch jede Stelle schon ist; Kleinkram bleibt nur liegen, wo genug darunter ist.
const KERN := ["Truhe", "Truhe_B", "Kiste", "Aktenschrank", "Schreibtisch", "Nachttisch", "Fass", "Kiste", "Truhe", "Bombenkiste", "Regal_Hoch"]
const LAGE2 := ["Koffer", "Kiste", "Truhe", "Koffer_B", "Truhe_B", "Nachttisch", "Koffer", "Bombenkiste", "Fass", "Ohrensessel"]
const OBEN := ["Stuhl_Einfach", "Stuhl_Polster", "Ohrensessel", "Koffer", "Koffer_B", "Globus", "Grammophon", "Kessel", "Katzenkorb", "Wichtelkaefig", "Hocker", "Eimer", "Buecherstapel", "Statue_Sockel"]
const LEICHT := ["Buecherstapel", "Buch", "Koffer_B", "Schultasche", "Kessel", "Teetasse", "Sturmlaterne", "Besen", "Nachttopf", "Teleskop", "Fund_Schal", "Muell_Omnioculus", "Hocker", "Buecherstapel", "Schultasche", "Buch"]
const RN := 17

func _berg(c: Vector3, f: Vector2, hoch: float, rng: RandomNumberGenerator, xf: Dictionary) -> void:
	var h := PackedFloat32Array()
	h.resize(RN * RN)
	# zwei bis drei Lagen auf festen Plätzen, dicht an dicht und nur leicht verdreht
	for lage in 3:
		var nx := 4 - lage
		var nz := 3 if lage == 0 else 2
		for a in nx:
			for b in nz:
				var wahl: Array = KERN if lage == 0 else LAGE2
				var n: String = wahl[rng.randi() % wahl.size()]
				var ms := HdProps.mesh(n)
				var ab: AABB = ms.get_aabb()
				var bs := Basis(Vector3.UP, (rng.randi() % 4) * PI / 2 + rng.randf_range(-0.16, 0.16))
				if ab.size.y > 1.25:                 # Schränke liegen, Regale lehnen nicht
					bs = bs * Basis(Vector3.RIGHT, PI / 2)
				var raum := Vector2(f.x * (1.0 - lage * 0.2), f.y * (1.0 - lage * 0.22))
				var px := ((a + 0.5) / nx - 0.5) * raum.x + rng.randf_range(-0.1, 0.1)
				var pz := ((b + 0.5) / nz - 0.5) * raum.y + rng.randf_range(-0.1, 0.1)
				_legen(n, bs, Vector2(px, pz), c, f, hoch, h, xf, 0.0 if lage == 0 else 0.5)
	for i in 34:
		var n: String = OBEN[rng.randi() % OBEN.size()] if i < 14 else LEICHT[rng.randi() % LEICHT.size()]
		var kipp := 0.12 if n in ["Globus", "Grammophon", "Ohrensessel", "Teleskop"] else 0.4
		for v in 16:
			var q := Vector2(rng.randf_range(-0.5, 0.5) * f.x * 1.12, rng.randf_range(-0.5, 0.5) * f.y * 1.12)
			var bs := Basis.from_euler(Vector3(rng.randf_range(-kipp, kipp), rng.randf() * TAU, rng.randf_range(-kipp, kipp)))
			if _legen(n, bs, q, c, f, hoch, h, xf, 0.74):
				break

# legt ein Ding an (x, z) ab; halt = Anteil der Grundfläche, der wirklich aufliegen muss
func _legen(n: String, bs: Basis, q: Vector2, c: Vector3, f: Vector2, hoch: float, h: PackedFloat32Array, xf: Dictionary, halt: float) -> bool:
	var w: AABB = Transform3D(bs, Vector3.ZERO) * HdProps.mesh(n).get_aabb()
	var rx := maxf(w.size.x * 0.40, 0.13)
	var rz := maxf(w.size.z * 0.40, 0.10)
	var felder: Array = []
	var m := 0.0
	for a in RN:
		var x := (float(a) / (RN - 1) - 0.5) * f.x
		if absf(x - q.x) > rx:
			continue
		for b in RN:
			if absf((float(b) / (RN - 1) - 0.5) * f.y - q.y) <= rz:
				felder.append(a * RN + b)
				m = maxf(m, h[a * RN + b])
	if felder.is_empty() or m + w.size.y * 0.5 > hoch:
		return false
	if halt > 0.0:
		var auf := 0
		for k in felder:
			if h[k] > m - 0.16:
				auf += 1
		if float(auf) / felder.size() < halt:
			return false
	for k in felder:
		h[k] = m + w.size.y * 0.93
	if not xf.has(n):
		xf[n] = []
	(xf[n] as Array).append(Transform3D(bs, c + Vector3(q.x - w.position.x - w.size.x / 2, m - w.position.y - (0.04 if m > 0.05 else 0.0), q.y - w.position.z - w.size.z / 2)))
	return true

func _versteck(k: int, o: Vector3, r: RandomNumberGenerator) -> void:
	var s: Array = SACHEN[k]
	_ding("Kiste", o, r.randf() * TAU, { "scale": 0.62 })
	var kiste := HdProps.mesh("Kiste").get_aabb().end.y * 0.62
	var mi := _ding(s[0], Vector3.ZERO, r.randf() * TAU, s[2])
	var ab := mi.get_aabb()
	mi.position = o + Vector3(0, kiste - ab.position.y * mi.scale.y, 0)
	var fl := OmniLight3D.new()
	fl.light_color = Color(1.0, 0.86, 0.55)
	fl.light_energy = 0.5
	fl.omni_range = 1.5
	fl.position = o + Vector3(0, kiste + 0.5, 0)
	inhalt.add_child(fl)
	var e := { "k": k, "da": true }
	liste_heute.append(e)
	var it: Dictionary = g.add_interact({ "pos": inhalt.global_position + o, "r": 1.45, "who": "any", "label": "%s einstecken" % s[1], "on_done": func():
		e.da = false
		gefunden += 1
		mi.queue_free()
		fl.queue_free()
		g.audio.play("pickup")
		g.bubble(g.filch, s[3], 3.6, 2.25)
		_suchziel()
		if gefunden >= 3:
			_liste_fertig() })
	its.append(it)

func _suchziel() -> void:
	var z: Array = []
	for e in liste_heute:
		z.append(("[s]%s[/s]" if not e.da else "%s") % SACHEN[e.k][1])
	g.ui.set_objective("[b]Verlorene Dinge[/b]\n" + "\n".join(z))

func _verloren_start() -> void:
	g.erfolge.gib("wunsch")
	if g.day_done.has("wr_liste"):
		for e in liste_heute:
			e.da = false
	if not bool(g.ruf.wege.get("wr_halle", false)):
		g.ruf.wege["wr_halle"] = true
		await g.say([["filch", "Bei Merlins Mopp."], ["filch", "Tausend Jahre Gerümpel. Und ALLES davon hat mal jemand gesucht."], ["norris", "Mrrrau?"], ["filch", "Nein. Nicht aufräumen. Nur … gucken. Heute wird nur geguckt. Und drei Sachen nehm ich mit."]])
	if int(g.chapter) >= 10:
		g.bubble(g.filch, "Riecht angebrannt hier. Wer hat hier mit FEUER gespielt?!", 3.4, 2.25)
	if g.day_done.has("wr_liste"):
		g.ui.toast("Die Liste von heute ist erledigt. Morgen ist wieder was verschwunden.", 3.0)
	else:
		_suchziel()

func _liste_fertig() -> void:
	g.day_done["wr_liste"] = 1
	var n := int(g.ruf.wege.get("wr_listen", 0)) + 1
	g.ruf.wege["wr_listen"] = n
	g.audio.play("success")
	g.add_sickel(9, "Finderlohn für drei verlorene Dinge")
	g.ruf.add("schueler", 3.0, "„Filch hat meine Ohrenschützer WIEDERGEFUNDEN?!“")
	g.add_ansehen(2.0, "Verlorenes wiedergebracht")
	g.ui.set_objective("")
	if not bool(g.ruf.wege.get("wr_brief", false)):
		await g.get_tree().create_timer(3.8).timeout
		if drin == "verloren" and is_instance_valid(inhalt):
			_brief_zeigen()

func _diadem() -> void:
	if int(g.chapter) >= 10:
		await g.say([["filch", "Hier stand mal so 'ne hässliche Büste. Mit Krönchen."], ["filch", "Der Potter hat gesagt, das war WICHTIG. Ich hab das Ding ABGESTAUBT!"]])
		return
	var n := int(g.ruf.wege.get("wr_diadem", 0))
	g.ruf.wege["wr_diadem"] = n + 1
	if n == 0:
		await g.say([["filch", "Ein hässlicher alter Zauberer mit Perücke. Und mit KRÖNCHEN. Angelaufen, völlig verstaubt."],
			["erzaehler", "Das Krönchen flüstert. Es verspricht Macht, Weisheit und Unsterblichkeit."],
			["filch", "Ja, ja. Erst mal wird hier STAUB gewischt."], ["erzaehler", "Das Krönchen schweigt. So hat noch nie jemand mit ihm geredet."],
			["filch", "So. Und jetzt zurück auf den Kopf. Kitsch. Braucht kein Mensch."]])
		g.erfolge.gib("diadem")
	else:
		g.bubble(g.filch, ["Schon wieder Staub. Und es flüstert schon wieder.", "Halt still. Und halt die KLAPPE.", "Macht und Weisheit. Kann das auch Fenster putzen?"].pick_random(), 3.0, 2.25)

# Der Brief, der nie ankam (Denkarium: der Junge am Küchenfenster, die Eule fliegt vorbei)
func _brief_zeigen() -> void:
	var u := _ding("Umschlag", Vector3(0, 0.80, BRIEF.z - 30.0 + 0.5), PI + 0.15)
	u.position.y = HdProps.mesh("Pruefungspult").get_aabb().end.y + 0.004
	var sch := SpotLight3D.new()
	sch.light_color = Color(1.0, 0.93, 0.8)
	sch.light_energy = 0.0
	sch.spot_range = 6.0
	sch.spot_angle = 14.0
	inhalt.add_child(sch)
	sch.position = Vector3(0, 5.2, BRIEF.z - 30.0 + 0.4)
	sch.rotation.x = -PI / 2
	sch.create_tween().tween_property(sch, "light_energy", 9.0, 1.6)
	g.audio.play("harfe", -8.0)
	g.bubble(g.filch, "Da hinten … da lag vorhin noch nichts.", 3.0, 2.25)
	g.ui.set_objective("Ganz hinten liegt etwas auf dem [b]Pult[/b].")
	its.append(g.add_interact({ "pos": BRIEF, "r": 1.7, "who": "filch", "label": "Umschlag ansehen", "on_done": func(): _brief_szene(u) }))

func _brief_szene(u: Node3D) -> void:
	g.ui.set_objective("")
	g.cine_begin()
	g.place_actor(g.filch, BRIEF + Vector3(0, 0, -0.45), 0.0)
	g.place_actor(g.cat, BRIEF + Vector3(1.2, 0, 0.1), -1.2)
	g.cine_shot(BRIEF + Vector3(1.5, 1.7, 1.9), BRIEF + Vector3(0, 1.25, 0), 42.0)
	await g.cine_wait(1.0)
	await g.say([["erzaehler", "Ein Umschlag. Gelbes Pergament, smaragdgrüne Tinte, das Siegel nie gebrochen."],
		["filch", "„Mr. A. Filch. Das Küchenfenster zur Straße …“"], ["filch", "…"], ["filch", "Das ist MEIN Küchenfenster."]])
	g.audio.play("paper")
	await _brief_blatt()
	g.cine_shot(BRIEF + Vector3(-0.9, 1.75, 1.3), BRIEF + Vector3(0, 1.55, -0.45), 34.0)
	await g.cine_wait(0.8)
	await g.say([["filch", "Die Eule. Die BLÖDE Eule. Sie hat ihn einfach … fallen lassen."], ["filch", "Ich hab einen Keks rausgestellt. Bis OKTOBER."],
		["norris", "Mrrr."], ["filch", "„Katzen sind erlaubt.“ Er hat es gewusst. Der alte Zausel hat es die ganze Zeit gewusst."],
		["filch", "… Es zieht hier. Mir ist was ins Auge geflogen. Staub. Hier müsste mal einer WISCHEN."]])
	if is_instance_valid(u):
		u.queue_free()
	g.cine_end()
	g.set_camera_behind(g.filch)
	g.ruf.wege["wr_brief"] = true
	rahmen()
	g.erfolge.gib("brief")
	g.ui.toast("Der Brief hängt jetzt eingerahmt im Büro.", 3.4)

# Der Brief als Pergament, die Tinte erscheint Absatz für Absatz
func _brief_blatt() -> void:
	var ui = g.ui
	var ebene := CanvasLayer.new()
	ebene.name = "BriefBlatt"
	ebene.layer = 60
	g.add_child(ebene)
	var grund := ColorRect.new()
	grund.color = Color(0.02, 0.015, 0.01, 0.6)
	grund.set_anchors_preset(Control.PRESET_FULL_RECT)
	ebene.add_child(grund)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", ui.parchment(0.99))
	ebene.add_child(pc)
	ui.place(pc, Control.PRESET_CENTER, -390, -300, 390, 300)
	pc.grow_vertical = Control.GROW_DIRECTION_BOTH
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 15)
	pc.add_child(v)
	var gruen := Color(0.03, 0.27, 0.12)
	var absatz: Array = []
	for e in [["Hogwarts-Schule für Hexerei und Zauberei", 26, "IMFellEnglish", 1], ["Sehr geehrter Mr. Filch!", 34, "IMFellEnglish-Italic", 0],
			["Wir müssen Ihnen leider mitteilen, dass Ihr Name nicht auf unserer Liste steht.\nIch schreibe Ihnen trotzdem.", 25, "IMFellEnglish", 0],
			["Nicht jeder, der nach Hogwarts gehört, kann zaubern.", 28, "IMFellEnglish-Italic", 0],
			["Sollten Sie eines Tages Arbeit suchen: Unser Schloss ist sehr groß und sehr schmutzig.", 25, "IMFellEnglish", 0],
			["Hochachtungsvoll", 25, "IMFellEnglish", 2], ["Albus Dumbledore", 30, "HomemadeApple", 2], ["PS: Katzen sind erlaubt.", 24, "IMFellEnglish-Italic", 0]]:
		var l := Label.new()
		l.text = e[0]
		l.add_theme_font_override("font", load("res://fonts/%s.woff" % e[2]))
		l.add_theme_font_size_override("font_size", e[1])
		l.add_theme_color_override("font_color", gruen)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(700, 0)
		l.horizontal_alignment = [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_RIGHT][e[3]]
		l.modulate.a = 0.0
		v.add_child(l)
		absatz.append(l)
	var weiter := Label.new()
	weiter.text = "[%s]  weiter" % g.settings.name_von("interact")
	weiter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	weiter.add_theme_font_size_override("font_size", 17)
	weiter.add_theme_color_override("font_color", Color(0.35, 0.25, 0.15))
	weiter.modulate.a = 0.0
	v.add_child(weiter)
	pc.modulate.a = 0.0
	var tw := ebene.create_tween()
	tw.tween_property(pc, "modulate:a", 1.0, 0.7)
	for l in absatz:
		tw.tween_property(l, "modulate:a", 1.0, 0.8)
		tw.tween_interval(clampf(l.text.length() * 0.022, 0.25, 1.9))
	tw.tween_property(weiter, "modulate:a", 1.0, 0.4)
	await g.get_tree().create_timer(0.35).timeout
	# der erste Druck zeigt alles, der zweite schließt
	while tw.is_running() and not Zeugnis._taste():
		await g.get_tree().process_frame
	if tw.is_running():
		tw.custom_step(60.0)
	var warte := 0.35
	var auto := 1.5 if g.dev_mode != "" else INF
	while warte > 0.0 or (not Zeugnis._taste() and auto > 0.0):
		await g.get_tree().process_frame
		warte -= g.get_process_delta_time()
		auto -= g.get_process_delta_time()
	g.audio.play("paper")
	var zu := ebene.create_tween()
	zu.tween_property(pc, "modulate:a", 0.0, 0.4)
	zu.parallel().tween_property(grund, "modulate:a", 0.0, 0.4)
	await zu.finished
	ebene.queue_free()

# gerahmter Brief über dem Schreibtisch
func rahmen() -> void:
	if an == null or not bool(g.ruf.wege.get("wr_brief", false)) or g.level_root.find_child("BriefRahmen", false, false):
		return
	var n := Node3D.new()
	n.name = "BriefRahmen"
	g.lnode(n)
	n.global_position = RAHMEN
	n.rotation.y = RAHMEN_YAW
	n.add_child(HdProps.make("Plakatrahmen", Vector3.ZERO, 0.0, { "size": Vector3(0.46, 0.58, 0.04) }))
	var q := MeshInstance3D.new()
	var pm := QuadMesh.new()
	pm.size = Vector2(0.38, 0.5)
	q.mesh = pm
	q.material_override = HdProps.material("Pergament")
	q.position.z = 0.03
	n.add_child(q)
	var l := Label3D.new()
	l.text = "Mr. A. Filch\n\nNicht jeder, der nach\nHogwarts gehört,\nkann zaubern.\n\nA. Dumbledore"
	l.font = load("res://fonts/IMFellEnglish-Italic.woff") if ResourceLoader.exists("res://fonts/IMFellEnglish-Italic.woff") else load("res://fonts/IMFellEnglish.woff")
	l.font_size = 54
	l.pixel_size = 0.00072
	l.modulate = Color(0.03, 0.22, 0.09)
	l.outline_size = 0
	l.position.z = 0.034
	l.shaded = true
	n.add_child(l)
const RAHMEN := Vector3(-0.9, Y0 + 1.95, -66.9)
const RAHMEN_YAW := 0.0

# ================================================================ Wischparadies
const PX := 8.0        # Bildpunkte je Meter
var w_schicht: MeshInstance3D

func _paradies() -> void:
	w_bild = Image.create(int(17.4 * PX), int(27.4 * PX), false, Image.FORMAT_L8)
	w_bild.fill(Color.WHITE)
	w_tex = ImageTexture.create_from_image(w_bild)
	w_schicht = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(17.4, 27.4)
	w_schicht.mesh = pm
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/schmutzboden.gdshader")
	m.set_shader_parameter("maske", w_tex)
	m.set_shader_parameter("dreck", HdMat.tex("forrest_ground_01", "diff"))
	m.set_shader_parameter("dreck_n", HdMat.tex("forrest_ground_01", "nor_gl"))
	m.set_shader_parameter("mass", Vector2(17.4, 27.4))
	w_schicht.material_override = m
	w_schicht.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w_schicht.position = Vector3(0, 0.006, L / 2)
	inhalt.add_child(w_schicht)
	for q in [Vector3(-8.2, 0, 1.4), Vector3(8.2, 0, 1.4)]:
		_ding("Eimer_Wasser", q, 0.5, { "scale": 1.2 })
	var leu: Array = []
	for z in [7.0, 14.0, 21.0]:
		for sx in [-1.0, 1.0]:
			leu.append([Vector3(sx * 8.3, 0, z), z, 3.4])
	_leuchter(leu)

func _wisch_start() -> void:
	g.erfolge.gib("wunsch")
	var best := int(g.ruf.wege.get("wr_wisch", 0))
	if best == 0:
		await g.say([["filch", "Oh. OH."], ["filch", "Vierhundert Quadratmeter Dreck. Und keiner, der drüberläuft."], ["norris", "Miau?"], ["filch", "Weihnachten, meine Süße. Weihnachten und Geburtstag."]])
	g.ui.tip("Einfach [b]laufen[/b]: Der Mopp wischt von selbst. In %d Sekunden so viel Boden wie möglich. Rennen kostet hier keine Puste." % int(ZEIT), 7.0)
	await _countdown()
	if drin != "wisch" or not is_instance_valid(inhalt):
		return
	w_zeit = ZEIT
	w_rest = 1.0
	w_cd = 12.0
	w_neu = true
	w_an = true
	g.dauerwischen = true
	g.no_switch = true
	g.filch.speed_mul = 1.32

func _countdown() -> void:
	for s in ["3", "2", "1"]:
		g.ui.toast("[font_size=44][b]%s[/b][/font_size]" % s, 0.8)
		g.audio.play("click")
		await g.get_tree().create_timer(0.8).timeout
	g.ui.toast("[font_size=44][b]WISCH![/b][/font_size]", 0.9)
	g.audio.play("hupe", -8.0)

func _punkt(p: Vector3) -> Vector2:          # Welt → Bild
	var q: Vector3 = p - w_schicht.global_position
	return Vector2((q.x / 17.4 + 0.5) * w_bild.get_width(), (q.z / 27.4 + 0.5) * w_bild.get_height())

func _klecks(p: Vector3, r: float, wert: float) -> void:
	var c := _punkt(p)
	var k := r * PX
	for y in range(maxi(0, int(c.y - k)), mini(w_bild.get_height(), int(c.y + k) + 1)):
		for x in range(maxi(0, int(c.x - k)), mini(w_bild.get_width(), int(c.x + k) + 1)):
			var d := Vector2(x + 0.5, y + 0.5).distance_to(c) / k
			if d > 1.0:
				continue
			var a := w_bild.get_pixel(x, y).r
			var z := smoothstep(1.0, 0.72, d)
			var n := lerpf(a, wert, z)
			if (wert < 0.5 and n < a) or (wert > 0.5 and n > a):
				w_bild.set_pixel(x, y, Color(n, n, n))
	w_neu = true

func _wischen(dt: float) -> void:
	if not is_instance_valid(w_schicht):
		w_an = false
		return
	w_zeit -= dt
	g.stamina = 1.0
	var f: Actor = g.filch
	if Vector2(f.velocity.x, f.velocity.z).length() > 0.4 or w_neu:
		_klecks(f.global_position + Vector3(sin(f.yaw), 0, cos(f.yaw)) * 0.55, 1.15, 0.0)
	if w_neu:
		w_neu = false
		w_tex.update(w_bild)
		var klein := w_bild.duplicate() as Image
		klein.resize(24, 36, Image.INTERPOLATE_BILINEAR)
		var s := 0.0
		for y in 36:
			for x in 24:
				s += klein.get_pixel(x, y).r
		w_rest = s / (24.0 * 36.0)
	# Peeves findet jeden sauberen Boden
	w_cd -= dt
	if w_cd <= 0.0 and w_zeit > 6.0:
		w_cd = randf_range(9.0, 13.0)
		_peeves_wurf()
	var proz := int(round((1.0 - w_rest) * 100.0))
	g.ui.set_objective("[b]Sauber: %d %%[/b]\nNoch %d Sekunden" % [proz, ceili(maxf(0.0, w_zeit))])
	if w_zeit <= 0.0 or proz >= 100:
		_wisch_ende(proz)

func _peeves_wurf() -> void:
	if not is_instance_valid(w_peeves):
		w_peeves = Peeves.new()
		inhalt.add_child(w_peeves)
		w_peeves.look_at_target = g.filch
	var ziel := Vector3(randf_range(-6.0, 6.0), 0, randf_range(4.0, 24.0))
	w_peeves.position = Vector3(ziel.x * 0.4, 3.2, clampf(ziel.z + (4.0 if ziel.z < 14.0 else -4.0), 3.0, 25.0))
	w_peeves.visible = true
	g.audio.play("cackle", -4.0)
	g.bubble(w_peeves, ["MATSCH für Filchi!", "Upsi! War das SAUBER?", "Peevesy hilft! Beim DRECK!", "PLATSCH! Noch mal von vorn!"].pick_random(), 2.0, 1.2)
	var ball := HdProps.make("Moosklumpen", w_peeves.position, 0.0, { "scale": 1.4 })
	inhalt.add_child(ball)
	var a := w_peeves.position
	var tw := ball.create_tween()
	tw.tween_method(func(k: float): ball.position = a.lerp(ziel, k) + Vector3(0, sin(k * PI) * 1.4, 0), 0.0, 1.0, 0.9)
	await tw.finished
	if not is_instance_valid(ball) or not is_instance_valid(w_schicht):
		return
	ball.queue_free()
	if w_an:
		g.audio.play("splat")
		_klecks(inhalt.global_position + ziel, 2.3, 1.0)
	await g.get_tree().create_timer(1.6).timeout
	if is_instance_valid(w_peeves):
		w_peeves.visible = false

func _wisch_ende_still() -> void:
	if g and g.dauerwischen:
		g.dauerwischen = false
		g.no_switch = false
		if is_instance_valid(g.filch):
			g.filch.speed_mul = 1.0
	w_an = false

func _wisch_ende(proz: int) -> void:
	_wisch_ende_still()
	g.ui.set_objective("")
	var best := int(g.ruf.wege.get("wr_wisch", 0))
	var stufe := 3 if proz >= 88 else (2 if proz >= 72 else (1 if proz >= 50 else 0))
	g.audio.play("success" if stufe > 0 else "fail")
	if proz > best:
		g.ruf.wege["wr_wisch"] = proz
	var lohn := 0
	if not g.day_done.has("wr_wisch"):
		g.day_done["wr_wisch"] = 1
		lohn = [2, 5, 8, 12][stufe]
	if stufe == 3:
		g.erfolge.gib("wischen")
	Zeugnis.plus(g, "wisch", 2 + stufe * 2)
	await g.ui.show_card("%d %% sauber" % proz, ["Da geht noch was", "Ordentlich gewischt", "Blitzblank", "Man kann sich drin sehen"][stufe],
		("[b]Neue Bestleistung![/b] (vorher %d %%)\n" % best if proz > best and best > 0 else ("Bestleistung: %d %%\n" % maxi(best, proz))) + ["„Der Dreck hat gewonnen. HEUTE.“", "„So sieht ein Boden aus, der Angst vor mir hat.“", "„Ich könnte weinen. Aber dann wär er wieder nass.“", "„Guck, meine Süße. Da unten sind noch zwei von uns.“"][stufe], 4.0)
	if lohn > 0:
		g.add_sickel(lohn, "Lag unter dem Dreck")
	g.ui.toast("Nochmal? Raus und wieder dreimal an der Wand vorbei.", 3.0)

# ================================================================ Es ist DRINGEND
func _toepfe() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var xf: Array = []
	for i in 150:
		var a := i * 2.39996
		var r := 3.4 + sqrt(float(i)) * 0.62
		var p := Vector3(cos(a) * r, 0, 14.0 + sin(a) * r * 1.15)
		if absf(p.x) > 8.4 or p.z < 2.6 or absf(p.x) < 1.2 and p.z < 12.0:
			continue
		xf.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.9, 1.5)), p))
	HdProps.viele(inhalt, "Nachttopf", xf)
	for c in [[0, 0, 2.6, 0.18], [1, 0, 1.9, 0.36]]:
		var st := MeshInstance3D.new()
		var cy := CylinderMesh.new()
		cy.top_radius = c[2]
		cy.bottom_radius = c[2] + 0.04
		cy.height = 0.18
		cy.radial_segments = 48
		st.mesh = cy
		st.material_override = HdMat.surf("trim", Color(0.5, 0.47, 0.42), { "rough_mul": 0.6 })
		st.position = Vector3(0, c[3] - 0.09, 14.0)
		inhalt.add_child(st)
		_block(-c[2] * 0.8, c[2] * 0.8, 14.0 - c[2] * 0.8, 14.0 + c[2] * 0.8, c[3])
	_ding("Toilette", Vector3(0, 0.36, 14.55), PI, { "scale": 1.5 })
	_leuchter([[Vector3(-1.35, 0.36, 14.3), 0.0, 3.0], [Vector3(1.35, 0.36, 14.3), 0.0, 3.0]])
	# roter Teppich bis vor den Thron
	var tp := MeshInstance3D.new()
	tp.mesh = HdMat.box(Vector3(1.7, 0.014, 10.4), 0.004)
	tp.material_override = HdMat.surf("velvet", Color(0.42, 0.03, 0.05))
	tp.position = Vector3(0, 0.007, 6.2)
	inhalt.add_child(tp)
	var sp := SpotLight3D.new()
	sp.light_color = Color(1.0, 0.9, 0.7)
	sp.light_energy = 14.0
	sp.spot_range = 13.0
	sp.spot_angle = 16.0
	sp.shadow_enabled = true
	inhalt.add_child(sp)
	sp.position = Vector3(0, 11.0, 14.2)
	sp.rotation.x = -PI / 2
	its.append(g.add_interact({ "pos": inhalt.global_position + Vector3(0, 0, 13.4), "r": 2.4, "who": "filch", "label": "Endlich.", "on_done": _geschaeft }))

func _topf_start() -> void:
	g.erfolge.gib("wunsch")
	g.audio.play("harfe", -6.0)
	g.bubble(g.filch, "Hundert Nachttöpfe. Und ein THRON. Hogwarts, ich hab dich immer geliebt.", 3.6, 2.25)

func _geschaeft() -> void:
	g.control_lock = true
	await g.ui.fade(1.0, 0.4)
	g.audio.play("donner1", -4.0, 0.8)
	await g.get_tree().create_timer(1.3).timeout
	g.audio.play("splat", -2.0, 0.7)
	await g.get_tree().create_timer(0.9).timeout
	g.audio.play("clank", -8.0, 0.7)
	await g.get_tree().create_timer(0.8).timeout
	g.hp = 100.0
	g.ui.set_hp(100.0)
	g.stamina = 1.0
	await g.ui.fade(0.0, 0.5)
	g.control_lock = false
	g.bubble(g.filch, ["Dumbledore hat von diesem Raum erzählt. Beim Frühstück. ICH dachte, der alte Mann wird wunderlich.", "Leichter. Jünger. Fast freundlich. Geht gleich wieder weg."].pick_random(), 4.0, 2.25)
	g.ui.toast("Leben und Puste voll. Über den Rest reden wir nicht.", 3.0)
