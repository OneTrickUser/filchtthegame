# Die Schlossküche (freies Spiel ab Jahr 2): unten bei der Kerkertür hängt ein Obstbild, und die Birne ist kitzlig.
#  - Hauselfen, Proviant, gebratener Fisch aus dem See
#  - Küchendienst: das Festessen zusammentragen. Vier Anrichten stehen genau unter den Haustischen der Großen Halle.
# ruf.wege.ku = { da, best, sterne, norris }; day_done.ku_dienst / ku_proviant / ku_fisch
class_name Kueche
extends Node3D

const Y0 := Annex.Y0
const M0 := Vector3(-40.5, Y0, -12.0)              # Mitte der Nordwand (Herd), der Raum geht nach +z
const BR := 8.5                                    # halbe Breite
const L := 22.0
const REIN := Vector3(-40.5, Y0, 8.4)
const BILD := Vector3(14.93, Y0 - 2.6 + 1.33, -8.40)      # Mitte des Gemäldes, blickt nach -x
const VORM_BILD := Vector3(13.7, Y0 - 2.6, -8.45)
const ZEIT := 180.0
const MENGE := 12
const BACKZEIT := 13.0
const GUT := 14.0                                   # so lange bleibt es im Ofen genießbar

# id: [Name, Modell, Dauer am Platz, Größe]
const GERICHTE := {
	"saft": ["Kürbissaft", "Kanne_Gold", 1.1, 1.0],
	"eintopf": ["Eintopf", "Speise_Eintopf", 1.1, 1.0],
	"brot": ["Brot", "Speise_Brot", 0.0, 1.15],
	"obst": ["Obstschale", "Speise_Obst", 0.7, 1.15],
	"pastete": ["Fleischpastete", "Speise_Pastete", 0.0, 1.15],
	"torte": ["Siruptorte", "Speise_Torte", 0.0, 1.25],
}
# Haustische: [Name, Ort, Tuch, Kante, Wen beschwert es]
const TISCHE := [
	["Gryffindor", Vector3(-3.3, 0, 10.4), Color(0.36, 0.03, 0.04), Color(0.72, 0.50, 0.16)],
	["Hufflepuff", Vector3(3.3, 0, 10.4), Color(0.62, 0.42, 0.06), Color(0.05, 0.045, 0.04)],
	["Ravenclaw", Vector3(-3.3, 0, 14.8), Color(0.05, 0.09, 0.30), Color(0.42, 0.26, 0.13)],
	["Slytherin", Vector3(3.3, 0, 14.8), Color(0.03, 0.17, 0.08), Color(0.56, 0.57, 0.58)],
]
const OFEN := [Vector3(-7.72, 0, 5.2), Vector3(-7.72, 0, 8.7)]
const FALSCH := [
	["Das ist FALSCH, Sir. Das ist wunderschön getragen. Aber falsch.", "Nicht dieser Tisch, Sir! Bitte nicht traurig sein, Sir!"],
	["Den haben die nicht bestellt, Sir. Die weinen sonst.", "Oh nein. Oh nein nein nein. Anderer Tisch, Sir!"]]

var g
var fr
var an: Annex
var steht := false
var klappen: Array = []
var ofen: Array = [{}, {}]               # { was, t, teil }
var glut: Array = []
var leute: Array = []
var wege: Array = []                     # [Npc, Wegpunkte, Pause]
var herdlicht: OmniLight3D
var blatt: Node3D                        # Gemälde samt Rahmen (Angel rechts)
var birne: MeshInstance3D
var knauf: MeshInstance3D
var kitzel := 0.0
var offen_bis := 0.0
var t := 0.0
var drin := false
# Küchendienst
var an_dienst := false
var zeit := 0.0
var bestellt: Array = [null, null, null, null]     # je Tisch { was, t, teil, text }
var vorrat: Array = []
var fertig := 0
var daneben := 0
var naechste := 0.0
var traegt := ""
var ansage := 0.0
var blasen: Array = []

func setup(game, f) -> void:
	g = game
	fr = f
	an = f.annex
	name = "Kueche"
	if an == null:
		return
	blatt = an.obstbild
	if blatt:
		birne = blatt.get_meta("birne")
		knauf = blatt.get_meta("knauf")
	g.add_interact({ "pos": VORM_BILD, "r": 1.7, "who": "filch", "hold": 1.4, "extra": true, "immer": true, "label": func(): return "Die Birne kitzeln" if da() else "Obstbild abstauben",
		"on_progress": func(_k): kitzel = 0.25, "on_done": _gekitzelt })

func da() -> bool:
	return int(g.chapter) >= 5 and g.story_done

func dobby_da() -> bool:                             # Dobby und Winky arbeiten seit Jahr 4 hier
	return int(g.chapter) in [7, 8, 9]

func buch() -> Dictionary:
	if not g.ruf.wege.has("ku"):
		g.ruf.wege["ku"] = {}
	return g.ruf.wege["ku"]

func spawn() -> void:
	pass

func liste() -> Array:
	if an == null or not da():
		return []
	var b := buch()
	if not b.has("da"):
		return [{ "id": "kueche", "title": "Das Bild mit dem Obst", "area": "annex", "status": "open", "pay": "riecht nach Braten", "spawn": Callable(),
			"desc": "Unten im Treppenhaus, neben der Kerkertür. Eine Schale mit Obst. Ich staube sie seit Jahren ab. Gestern hat die Birne GEKICHERT." }]
	return [{ "id": "kueche", "title": "Küchendienst", "area": "annex", "status": "done" if g.day_done.has("ku_dienst") else "open", "pay": "1 Sickel je Gericht, 6 obendrauf für ein ganzes Festessen", "spawn": Callable(),
		"desc": "Die Küche liegt hinter dem Obstbild neben der Kerkertür (Birne kitzeln). Dem Küchenchef beim Festessen helfen: das richtige Gericht auf die richtige Anrichte. Alles auf den Anrichten erscheint oben in der Großen Halle." + (" Bestes Festessen: %d von %d." % [int(b.best), MENGE] if b.has("best") else "")
			+ "\nFisch aus dem See wird hier gebraten." }]

# ---------------- Das Gemälde (hängt immer da, auch in der Geschichte) ----------------
static func gemaelde(a: Annex) -> Node3D:
	var n := Node3D.new()
	a.add_child(n)
	n.position = BILD + Vector3(0, 0, -0.71)               # Angel an der (vom Betrachter) linken Kante
	n.rotation.y = -PI / 2
	var v := Node3D.new()                                  # Bildmitte
	v.position = Vector3(0.71, 0, 0)
	n.add_child(v)
	v.add_child(HdProps.make("Obstbild_Rahmen", Vector3.ZERO))
	var lw := func(tex: String, gr: Vector2, ort: Vector3, alpha: bool) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = gr
		mi.mesh = q
		var m := StandardMaterial3D.new()
		m.albedo_texture = load(tex)
		m.roughness = 0.42
		m.metallic_specular = 0.4
		if alpha:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.render_priority = 1
		mi.material_override = m
		mi.position = ort
		v.add_child(mi)
		return mi
	lw.call("res://assets/tex/obstbild/bild.jpg", Vector2(1.22, 1.595), Vector3(0, 0, 0.014), false)
	# Ausschnitt der Birne im Bild: x 0.469–0.780, y 0.224–0.564 (von links oben)
	var b: MeshInstance3D = lw.call("res://assets/tex/obstbild/birne.png", Vector2(0.3113 * 1.22, 0.3401 * 1.595), Vector3((0.6244 - 0.5) * 1.22, (0.5 - 0.3943) * 1.595, 0.018), true)
	var k := MeshInstance3D.new()                          # aus der Birne wird ein grüner Türknauf
	var s := SphereMesh.new()
	s.radius = 0.055
	s.height = 0.11
	k.mesh = s
	var km := StandardMaterial3D.new()
	km.albedo_color = Color(0.16, 0.36, 0.10)
	km.roughness = 0.12
	km.clearcoat_enabled = true
	k.material_override = km
	k.position = Vector3(0.42, 0.10, 0.06)
	k.visible = false
	v.add_child(k)
	n.set_meta("birne", b)
	n.set_meta("knauf", k)
	var loch := MeshInstance3D.new()                       # Durchgang dahinter: dunkel, unten warmes Küchenlicht
	var lq := QuadMesh.new()
	lq.size = Vector2(1.30, 1.68)
	loch.mesh = lq
	var gt := GradientTexture2D.new()
	gt.gradient = Gradient.new()
	gt.gradient.set_color(0, Color(0.012, 0.008, 0.006))
	gt.gradient.set_color(1, Color(0.85, 0.40, 0.12))
	gt.fill_from = Vector2(0.5, 0.15)
	gt.fill_to = Vector2(0.5, 1.15)
	var lm := StandardMaterial3D.new()
	lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lm.albedo_texture = gt
	loch.material_override = lm
	loch.position = BILD + Vector3(0.045, 0, 0)
	loch.rotation.y = -PI / 2
	loch.visible = false
	a.add_child(loch)
	n.set_meta("loch", loch)
	var ol := OmniLight3D.new()                            # Bilderlicht
	ol.light_color = Color(1.0, 0.82, 0.58)
	ol.light_energy = 0.9
	ol.omni_range = 2.6
	ol.position = BILD + Vector3(-0.9, 0.85, 0)
	a.add_child(ol)
	return n

func _gekitzelt() -> void:
	if not da():
		g.audio.play("cackle", -14.0, 2.1)
		await g.say([["filch", "So. Staubfrei."], ["norris", "Mrr?"], ["filch", "Nein. Birnen kichern nicht. Das war die Leitung."]])
		return
	g.control_lock = true
	kitzel = 1.6
	g.audio.play("cackle", -9.0, 2.2)
	if not buch().has("da"):
		g.bubble(g.filch, "Sie … sie LACHT. Und jetzt wird sie GRÜN!", 2.6, 2.25)
	await g.get_tree().create_timer(1.2).timeout
	birne.visible = false
	knauf.visible = true
	g.audio.play("click", -4.0, 0.8)
	_bauen()
	await g.get_tree().create_timer(0.5).timeout
	g.audio.play("clank", -14.0, 0.6)
	(blatt.get_meta("loch") as Node3D).visible = true
	var tw := blatt.create_tween()
	tw.tween_property(blatt, "rotation:y", -PI / 2 - 1.75, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await g.get_tree().create_timer(0.75).timeout
	await _hinein()
	_zu()

func _zu() -> void:
	blatt.rotation.y = -PI / 2
	birne.visible = true
	knauf.visible = false
	(blatt.get_meta("loch") as Node3D).visible = false

func _hinein() -> void:
	_elfen()
	await an.travel(REIN, PI)
	drin = true
	if not buch().has("da"):
		await _erster_besuch()

func _hinaus() -> void:
	if traegt != "":
		_ablegen()
	await an.travel(VORM_BILD + Vector3(-0.5, 0, 0), -PI / 2)
	_elfen_weg()
	drin = false

# ---------------- Raum ----------------
func w(x: float, z: float, y := 0.0) -> Vector3:            # örtlich → Welt
	return M0 + Vector3(x, y, z)

func _pr(n: String, p: Vector3, yaw := 0.0, o := {}, wo: Node3D = null) -> MeshInstance3D:
	var mi := HdProps.make(n, p, yaw, o)
	(wo if wo else self).add_child(mi)
	return mi

func _block(x0: float, x1: float, z0: float, z1: float, h: float) -> void:
	g.castle.add_box_collider({ "minX": M0.x + x0, "maxX": M0.x + x1, "minZ": M0.z + z0, "maxZ": M0.z + z1, "top": Y0 + h, "bottom": Y0 }, true, 5)

func _licht(p: Vector3, c: Color, e: float, r: float, schatten := false) -> OmniLight3D:
	var ol := OmniLight3D.new()
	ol.position = p
	ol.light_color = c
	ol.light_energy = e
	ol.omni_range = r
	ol.light_specular = 0.3
	ol.shadow_enabled = schatten
	ol.shadow_blur = 1.5
	add_child(ol)
	return ol

func _bauen() -> void:
	if steht:
		return
	steht = true
	position = M0
	var h: float = Annex.ROOMS.kueche.h
	an.shell("kueche", an.M.slab, HdProps.material("Putz_Rauch"), an.M.wood_dark)
	an.raumlicht("kueche", Color(0.46, 0.35, 0.25), 0.75)
	var balken := HdProps.material("Holz_Balken")
	var sockel: Material = an.M.stone
	for i in 6:                                            # Deckenbalken auf Wandstützen
		var z := 1.8 + i * 3.7
		_kasten(Vector3(0, h - 0.17, z), Vector3(BR * 2, 0.34, 0.30), balken)
		for s in [-1.0, 1.0]:
			if absf(z - 5.2) < 1.6 and s < 0 or absf(z - 8.7) < 1.4 and s < 0:
				continue
			_kasten(Vector3(s * (BR - 0.11), h / 2, z), Vector3(0.22, h, 0.26), balken)
	for s in [-1.0, 1.0]:                                  # Bruchsteinsockel
		_kasten(Vector3(s * (BR - 0.03), 0.42, L / 2), Vector3(0.06, 0.84, L), sockel)
	_kasten(Vector3(0, 0.42, L - 0.03), Vector3(BR * 2, 0.84, 0.06), sockel)
	_kasten(Vector3(0, 0.42, 0.03), Vector3(BR * 2, 0.84, 0.06), sockel)
	# Herd mit großem Kessel
	_pr("Kuechenherd", Vector3(0, 0, 0.2))
	_pr("Feuerstelle", Vector3(0, 0.18, 0.66), 0.4, { "scale": 1.15 })
	_pr("Kessel", Vector3(0, 0.24, 0.66), 0.3)
	_pr("Kessel_Gebraeu", Vector3(0, 0.24, 0.66), 0.3, { "mat": { "Gebraeu": HdProps.material("Eintopf"), "Brauwasser": HdProps.material("Eintopf") } })
	var ff: Array = []
	for k in 16:
		ff.append(Vector3(sin(k * 2.4) * (0.22 + 0.03 * k), 0.26 + 0.06 * (k % 3), 0.68 + cos(k * 2.4) * 0.26))
	HdProps.flammen(self, ff, 1.05, 0.0, [], 0.22)
	herdlicht = _licht(Vector3(0, 1.0, 2.05), Color(1.0, 0.52, 0.20), 2.6, 7.5, true)
	_block(-2.3, 2.3, 0, 1.25, 2.3)
	# Backöfen an der Westwand
	for i in 2:
		var o: Vector3 = OFEN[i]
		_pr("Backofen", o, PI / 2)
		_block(-BR, o.x + 0.9, o.z - 1.12, o.z + 1.12, 2.0)
		var kl := Node3D.new()
		add_child(kl)
		kl.position = o + Vector3(0.70, 1.035, 0.33)       # Angel links von der Öffnung
		kl.rotation.y = PI / 2
		kl.add_child(HdProps.make("Backofen_Klappe", Vector3.ZERO))
		klappen.append(kl)
		glut.append(_licht(o + Vector3(1.15, 1.25, 0), Color(1.0, 0.42, 0.12), 0.7, 2.8))
	# Spülstein, Fässer, Regale
	_pr("Spuelstein", Vector3(-BR + 0.38, 0, 13.6), PI / 2)
	_block(-BR, -BR + 0.75, 12.5, 14.7, 1.0)
	_pr("Trittschemel", Vector3(-BR + 1.05, 0, 13.9), PI / 2 + 0.1)
	for z in [5.6, 8.0]:
		_pr("Saftfass", Vector3(BR - 0.62, 0, z), -PI / 2)
		_block(BR - 1.3, BR, z - 0.7, z + 0.7, 1.5)
	for q in [[Vector3(-4.9, 0, 0.36), 0.0], [Vector3(4.9, 0, 0.36), 0.0], [Vector3(BR - 0.38, 0, 12.4), -PI / 2]]:
		_pr("Vorratsregal", q[0], q[1])
	_block(-6.4, -3.45, 0, 0.72, 2.4)
	_block(3.45, 6.4, 0, 0.72, 2.4)
	_block(BR - 0.75, BR, 11.0, 13.8, 2.4)
	# Arbeitstische mit Topfkranz
	_pr("Arbeitstisch", Vector3(0, 0, 5.4))
	_block(-1.4, 1.4, 4.9, 5.9, 0.9)
	_pr("Topfkranz", Vector3(0, h - 0.34, 5.5))
	# vier Anrichten unter den Haustischen
	for q in TISCHE:
		_pr("Anrichte", q[1], 0.0, { "mat": { "Tuch_Haus": _tuch(q[2]), "Tuch_Kante": _tuch(q[3]) } })
		var p: Vector3 = q[1]
		_block(p.x - 1.2, p.x + 1.2, p.z - 0.47, p.z + 0.47, 0.88)
	# Ecken: Fässer, Kisten, Kürbisse
	for q in [["Fass", Vector3(7.75, 0, 0.8), 0.3, {}], ["Fass", Vector3(7.7, 0, 1.75), 1.3, {}], ["Kiste", Vector3(-7.7, 0, 0.8), 0.1, {}], ["Kiste", Vector3(-7.65, 0.62, 0.8), 0.5, { "scale": 0.8 }], ["Kiste", Vector3(-7.75, 0, 1.9), -0.2, {}],
			["Kuerbis_A", Vector3(7.95, -0.02, 10.0), 0.4, { "scale": 0.44 }], ["Kuerbis_B", Vector3(7.25, -0.02, 10.35), 1.4, { "scale": 0.3 }], ["Kuerbis_A", Vector3(7.2, -0.02, 9.65), 2.4, { "scale": 0.24 }], ["Fass", Vector3(-7.75, 0, 16.6), 0.6, {}], ["Kiste", Vector3(-7.7, 0, 17.9), 0.2, {}]]:
		_pr(q[0], q[1], q[2], q[3])
	_block(7.2, BR, 0.3, 2.3, 1.0)
	_block(-BR, -7.1, 0.3, 2.5, 1.0)
	_block(-BR, -7.2, 16.1, 18.5, 1.0)
	# Winkys Ecke
	_pr("Hocker", Vector3(6.6, 0, 18.3), 0.4)
	_pr("Fass", Vector3(7.6, 0, 18.6), 0.9)
	for k in 5:
		_pr("Muell_Flasche", Vector3(7.6 + sin(k * 2.0) * 0.2, 0.0 if k > 2 else 0.95, 18.6 + cos(k * 2.0) * 0.2) + (Vector3(-0.75, 0, 0.35 * (k - 3.5)) if k > 2 else Vector3.ZERO), k * 1.1)
	_block(7.1, BR, 18.1, 19.1, 1.0)
	_muetzen()
	# Tür (Rückseite des Gemäldes) und Kerzen
	_pr("Rahmen_120_220", Vector3(0, 0, L - 0.04), PI)
	_pr("Tuer_120_220", Vector3(0, 0, L - 0.10), PI)
	var kerzen: Array = []
	for p in [Vector3(-4.3, 0.846, 10.4), Vector3(4.3, 0.846, 10.4), Vector3(-4.3, 0.846, 14.8), Vector3(4.3, 0.846, 14.8), Vector3(-1.05, 0.89, 5.1)]:
		_pr("Kerzenhalter", p, p.x)
		kerzen.append(p + Vector3(0, 0.215, 0))
	HdProps.flammen(self, kerzen, 0.3)
	for p in [Vector3(-3.3, 2.7, 12.6), Vector3(3.3, 2.7, 12.6), Vector3(0, 2.9, 6.6), Vector3(0, 2.7, 18.6)]:
		_licht(p, Color(1.0, 0.72, 0.44), 1.5, 7.5, p.z > 18.0)
	for z in [3.4, 11.0, 19.6]:                            # Fackeln
		for s in [-1.0, 1.0]:
			g.castle.add_torch(w(s * (BR - 0.22), 2.9 if s < 0 and z < 5.0 else z, 2.4), false, s)      # links vorne neben dem Ofen
	an.labels.append_array([["Herd", Vector2(M0.x, M0.z + 1.6), 12, 0.0, "kueche"], ["Gryffindor", Vector2(M0.x - 3.3, M0.z + 11.4), 10, 0.0, "kueche"], ["Hufflepuff", Vector2(M0.x + 3.3, M0.z + 11.4), 10, 0.0, "kueche"],
		["Ravenclaw", Vector2(M0.x - 3.3, M0.z + 15.8), 10, 0.0, "kueche"], ["Slytherin", Vector2(M0.x + 3.3, M0.z + 15.8), 10, 0.0, "kueche"], ["Backöfen", Vector2(M0.x - 6.0, M0.z + 7.0), 10, -PI / 2, "kueche"], ["Saft", Vector2(M0.x + 6.4, M0.z + 6.8), 10, PI / 2, "kueche"]])
	_angebote()

func _kasten(p: Vector3, s: Vector3, m: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = HdMat.box(s)
	mi.material_override = m
	mi.position = p
	add_child(mi)

func _tuch(c: Color) -> Material:
	var m: StandardMaterial3D = (HdProps.material("Tuch_Haus") as StandardMaterial3D).duplicate()
	m.albedo_color = c
	return m

# Dobbys Mützen: Hermine strickt, die anderen Elfen fassen sie nicht an. Nach der Schlacht liegt eine einzelne Socke dabei.
func _muetzen() -> void:
	if int(g.chapter) < 7:
		return
	var brett := Vector3(BR - 0.20, 1.35, 16.4)
	_kasten(brett, Vector3(0.34, 0.04, 1.5), HdProps.material("Holz_Dunkel"))
	for k in 7:
		_pr("Elfenmuetze", brett + Vector3(0.0, 0.02 + (0.16 if k > 4 else 0.0), -0.56 + 0.28 * (k % 5) + (0.14 if k > 4 else 0.0)), k * 0.9, { "scale": 0.9 + 0.05 * (k % 3) })
	if int(g.chapter) >= 10:
		_pr("Socke", brett + Vector3(-0.02, 0.03, 0.66), 0.5, { "scale": 1.1 })
		var fl := brett + Vector3(-0.02, 0.02, 0.45)
		_pr("Kerzenhalter", fl, 0.0)
		HdProps.flammen(self, [fl + Vector3(0, 0.215, 0)], 0.3)

# ---------------- Elfen ----------------
func _elf(datei: String, p: Vector3, yaw: float, nm: String) -> Npc:
	var n: Npc = g.make_npc(datei, w(p.x, p.z), yaw, "adult")
	n.set_map(nm, nm in ["Dobby", "Winky"])
	n.set_solid(false)
	n.head_h = 1.1
	leute.append(n)
	return n

func _elfen() -> void:
	if not leute.is_empty():
		return
	var koch := _elf("g_koch", Vector3(-1.75, 0, 2.0), 0.4, "Tilly, Küchenchef")
	koch.set_meta("koch", true)
	var sp := _elf("g_koch", Vector3(-BR + 1.3, 0, 13.3), -PI / 2, "Spülelf")
	sp.wischt(true)
	var a := _elf("g_winky", Vector3(1.9, 0, 7.4), 0.0, "Backelfe")
	wege.append([a, [w(2.2, 7.6), w(-4.7, 7.2), w(-5.6, 11.8), w(0, 12.6), w(5.6, 8.9)], 2.0])
	if dobby_da():
		var dob := _elf("g_dobby", Vector3(0.0, 0, 17.6), 0.0, "Dobby")
		var mu := HdProps.make("Elfenmuetze", Vector3.ZERO, 0.0, { "scale": 1.25 })
		dob.am_kopf(mu, Vector3(0, 0.02, 0))
		wege.append([dob, [w(0.3, 17.2), w(5.6, 16.6), w(0.0, 12.6), w(-5.7, 16.6)], 3.0])
		_elf("g_winky", Vector3(6.4, 0, 17.7), PI + 0.5, "Winky")
	else:
		var b := _elf("g_koch", Vector3(5.7, 0, 16.8), 0.0, "Tellerelf")
		wege.append([b, [w(5.6, 16.6), w(0.0, 12.6), w(-5.7, 16.6), w(0.3, 17.2)], 2.6])

func _elfen_weg() -> void:
	for n in leute:
		if is_instance_valid(n):
			n.queue_free()
	leute.clear()
	wege.clear()

func _wer(nm: String) -> Npc:
	for n in leute:
		if is_instance_valid(n) and n.map_name.begins_with(nm):
			return n
	return null

# ---------------- Angebote ----------------
func _angebote() -> void:
	var frei := func(): return drin and not an_dienst
	g.add_interact({ "pos": w(0, L - 1.1), "r": 1.5, "who": "filch", "label": "Zurück ins Treppenhaus", "immer": true, "extra": true, "cond": frei, "on_done": _hinaus })
	g.add_interact({ "pos": w(-1.75, 2.0), "r": 1.9, "who": "filch", "label": "Mit dem Küchenchef reden", "immer": true, "cond": frei, "on_done": _chef })
	g.add_interact({ "pos": w(5.9, 17.5), "r": 1.4, "who": "filch", "label": "Mit Winky reden", "immer": true, "cond": func(): return frei.call() and dobby_da(), "on_done": _winky })
	g.add_interact({ "pos": func(): return _wer("Dobby").global_position if _wer("Dobby") else Vector3(0, 999, 0), "r": 1.6, "who": "filch", "label": "Mit Dobby reden", "immer": true, "extra": true, "cond": func(): return frei.call() and _wer("Dobby") != null, "on_done": _dobby })
	g.add_interact({ "pos": w(BR - 1.2, 15.9), "r": 1.4, "who": "filch", "label": "Mützenregal ansehen", "immer": true, "extra": true, "cond": func(): return frei.call() and int(g.chapter) >= 7, "on_done": _regal })
	g.add_interact({ "pos": w(-BR + 1.7, 13.6), "r": 1.5, "who": "filch", "label": "Beim Abwasch zusehen", "immer": true, "extra": true, "cond": frei, "on_done": _abwasch })
	g.add_interact({ "pos": w(2.0, 2.1), "r": 1.4, "who": "cat", "label": "Um Fisch betteln", "immer": true, "cond": frei, "on_done": _norris })
	# Stationen
	_station("eintopf", w(0.6, 1.75), 1.5, "Eintopf schöpfen")
	_station("brot", w(4.9, 1.2), 1.4, "Brot nehmen")
	_station("obst", w(-4.9, 1.2), 1.4, "Obstschale füllen")
	_station("saft", w(BR - 1.75, 5.6), 1.4, "Kürbissaft zapfen")
	_station("saft", w(BR - 1.75, 8.0), 1.2, "Kürbissaft zapfen")
	for i in 2:
		var o: Vector3 = OFEN[i]
		g.add_interact({ "pos": w(o.x + 1.5, o.z), "r": 1.4, "who": "filch", "immer": true, "label": func(): return _ofen_label(i), "cond": func(): return an_dienst and traegt == "" and _ofen_label(i) != "", "on_done": func(): _ofen(i) })
	for i in 4:
		var p: Vector3 = TISCHE[i][1]
		g.add_interact({ "pos": func(): return _kante(p), "r": 1.15, "who": "filch", "immer": true, "label": func(): return "%s auf den Tisch von %s" % [GERICHTE[traegt][0], TISCHE[i][0]] if traegt != "" else "", "cond": func(): return an_dienst and traegt != "" and traegt != "kohle", "on_done": func(): _servieren(i) })
	g.add_interact({ "pos": w(1.3, 1.75), "r": 1.6, "who": "filch", "immer": true, "label": "Verbranntes ins Feuer", "cond": func(): return an_dienst and traegt == "kohle", "on_done": func():
		_ablegen()
		g.audio.play("zischen", -8.0) })
	g.add_interact({ "pos": func(): return _kante(Vector3(0, 0, 5.4)), "r": 1.15, "who": "filch", "immer": true, "extra": true, "rang": 0.6, "label": "Zurück auf den Arbeitstisch", "cond": func(): return an_dienst and traegt != "" and traegt != "kohle", "on_done": _ablegen })

# nächste Stelle an einem Tisch (2.4 m breit), so passt es von jeder Seite
func _kante(p: Vector3) -> Vector3:
	var f: Vector3 = g.filch.global_position - M0
	return w(clampf(f.x, p.x - 1.0, p.x + 1.0), clampf(f.z, p.z - 0.3, p.z + 0.3))

func _station(id: String, p: Vector3, r: float, label: String) -> void:
	g.add_interact({ "pos": p, "r": r, "who": "filch", "immer": true, "label": label, "hold": GERICHTE[id][2], "sound": "paper" if id == "obst" else "", "cond": func(): return an_dienst and traegt == "", "on_done": func(): _nehmen(id) })

# ---------------- Tragen ----------------
func _teil(id: String) -> Node3D:
	var o := { "scale": GERICHTE[id][3] } if GERICHTE.has(id) else {}
	if id == "kohle":
		o = { "scale": 1.1, "mat": { "Kruste": HdProps.material("Russ"), "Sirup": HdProps.material("Russ"), "Soße": HdProps.material("Russ") } }
	return HdProps.make(GERICHTE[id][1] if GERICHTE.has(id) else "Speise_Pastete", Vector3.ZERO, 0.0, o)

func _nehmen(id: String) -> void:
	traegt = id
	g.filch.carry(_teil(id), Vector3(0, 0.98, 0.42))
	g.audio.play("pickup", -8.0)

func _ablegen() -> void:
	var n: Node3D = g.filch.drop_carried()
	if n:
		n.queue_free()
	traegt = ""

func _servieren(i: int) -> void:
	var id := traegt
	var n: Node3D = g.filch.drop_carried()
	traegt = ""
	add_child(n)
	var p: Vector3 = TISCHE[i][1]
	n.position = p + Vector3(clampf(g.filch.global_position.x - M0.x - p.x, -0.6, 0.6), 0.845, 0.0)
	var b = bestellt[i]
	if b != null and b.was == id:
		_weg_damit(b)
		bestellt[i] = null
		fertig += 1
		naechste = minf(naechste, 1.2)
		g.audio.play("success" if fertig == MENGE else "pickup", -3.0, 1.0 + fertig * 0.03)
		# hinauf in die Große Halle
		var tw := n.create_tween()
		tw.tween_interval(0.35)
		tw.tween_property(n, "position:y", 5.2, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(n, "scale", Vector3.ONE * 0.2, 0.8)
		tw.tween_callback(n.queue_free)
		_blitz(w(p.x, p.z, 1.1))
	else:
		daneben += 1
		g.audio.play("fail", -8.0)
		var e := _naechster_elf()
		if e:
			g.bubble(e, (FALSCH[daneben % 2] as Array).pick_random(), 2.6, 1.45)
		n.queue_free()

func _blitz(p: Vector3) -> void:
	var ol := OmniLight3D.new()
	ol.light_color = Color(1.0, 0.85, 0.5)
	ol.light_energy = 0.0
	ol.omni_range = 3.5
	add_child(ol)
	ol.global_position = p
	var tw := ol.create_tween()
	tw.tween_property(ol, "light_energy", 5.0, 0.25)
	tw.tween_property(ol, "light_energy", 0.0, 0.8)
	tw.tween_callback(ol.queue_free)

func _naechster_elf() -> Npc:
	var best: Npc = null
	for n in leute:
		if is_instance_valid(n) and (best == null or n.global_position.distance_squared_to(g.filch.global_position) < best.global_position.distance_squared_to(g.filch.global_position)):
			best = n
	return best

# ---------------- Backöfen: links Pastete, rechts Torte ----------------
func _ofen_was(i: int) -> String:
	return ["pastete", "torte"][i]

func _ofen_label(i: int) -> String:
	var o: Dictionary = ofen[i]
	if o.is_empty():
		return "%s in den Ofen schieben" % GERICHTE[_ofen_was(i)][0]
	if o.t < BACKZEIT:
		return ""
	return ("%s herausholen" % GERICHTE[_ofen_was(i)][0]) if o.t < BACKZEIT + GUT else "Verbranntes herausholen"

func _klappe(i: int, auf: bool) -> void:
	var kl: Node3D = klappen[i]
	kl.create_tween().tween_property(kl, "rotation:y", PI / 2 - (1.9 if auf else 0.0), 0.3).set_trans(Tween.TRANS_SINE)
	g.audio.play("clank", -14.0, 0.8 if auf else 1.0)

func _ofen(i: int) -> void:
	var o: Dictionary = ofen[i]
	if o.is_empty():
		var teil := HdProps.make("Pastete_Roh", OFEN[i] + Vector3(0.25, 1.05, 0), 0.0)
		add_child(teil)
		ofen[i] = { "was": _ofen_was(i), "t": 0.0, "teil": teil, "ruf": false }
		_klappe(i, true)
		await g.get_tree().create_timer(0.45).timeout
		_klappe(i, false)
		return
	var gut: bool = o.t < BACKZEIT + GUT
	_klappe(i, true)
	_ofen_leer(i)
	_nehmen(_ofen_was(i) if gut else "kohle")
	if not gut:
		g.bubble(g.filch, ["Kohle. Ich hab KOHLE gebacken.", "Das ist gut durch. Bis ins nächste Jahr."].pick_random(), 2.4, 2.25)
	await g.get_tree().create_timer(0.5).timeout
	_klappe(i, false)

func _ofen_leer(i: int) -> void:
	if not (ofen[i] as Dictionary).is_empty() and is_instance_valid(ofen[i].teil):
		ofen[i].teil.queue_free()
	ofen[i] = {}

# ---------------- Küchendienst ----------------
func dienst() -> void:
	if an_dienst:
		return
	var erst: bool = not buch().has("best")
	await g.say([["koch", "Heute ist Festessen, Sir! Zwölf Platten, drei Minuten!"], ["filch", "Und warum zaubert ihr das nicht einfach hoch?"], ["koch", "Hoch ist Zauberei, Sir. Vom Herd zum Tisch ist EHRE."]] if erst else
		[["koch", ["Die Schürze passt noch, Sir! Zwölf Platten, drei Minuten!", "Wieder Festessen, Sir! Die Kinder oben sind schon LAUT!", "Der Herd ist heiß, die Tische sind leer, Sir!"].pick_random()]])
	g.ui.tip("Über jeder Anrichte steht, was oben fehlt. [b]Holen, hintragen, abstellen.[/b] Pasteten und Torten müssen erst in den Ofen und dürfen nicht verbrennen. Abbrechen mit [b]%s[/b]." % g.settings.name_von("skip"), 9.0)
	an_dienst = true
	zeit = ZEIT
	fertig = 0
	daneben = 0
	naechste = 0.4
	ansage = 14.0
	vorrat = []
	while vorrat.size() < MENGE:
		var s: Array = GERICHTE.keys()
		s.shuffle()
		if not vorrat.is_empty() and s[0] == vorrat[-1]:
			s.reverse()
		vorrat.append_array(s)
	g.audio.play("stempel", -4.0, 0.7)

func _bestellen() -> void:
	var frei: Array = []
	for i in 4:
		if bestellt[i] == null:
			frei.append(i)
	if frei.is_empty() or vorrat.is_empty():
		return
	var i: int = frei.pick_random()
	var id: String = vorrat.pop_front()
	var p: Vector3 = TISCHE[i][1]
	var teil := _teil(id)
	teil.scale *= 1.15
	add_child(teil)
	teil.position = p + Vector3(0, 1.62, 0)
	for mi in [teil] + teil.find_children("*", "MeshInstance3D", true, false):
		if mi is MeshInstance3D:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l := Label3D.new()
	l.font = load("res://fonts/Caladea-Bold.ttf")
	l.text = GERICHTE[id][0]
	l.font_size = 60
	l.pixel_size = 0.0028
	l.outline_size = 16
	l.outline_modulate = Color(0.08, 0.05, 0.03, 0.9)
	l.modulate = Color(1.0, 0.92, 0.72)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position = p + Vector3(0, 2.12, 0)
	add_child(l)
	bestellt[i] = { "was": id, "t": 0.0, "teil": teil, "text": l }
	g.audio.play("click", -10.0, 1.4)

func _weg_damit(b) -> void:
	if b == null:
		return
	for k in ["teil", "text"]:
		if is_instance_valid(b[k]):
			b[k].queue_free()

func _process(dt: float) -> void:
	t += dt
	if g == null or an == null:
		return
	if kitzel > 0.0 and birne:                              # die Birne windet sich
		kitzel = maxf(0.0, kitzel - dt)
		birne.rotation.z = sin(t * 34.0) * 0.07
		birne.scale = Vector3(1.0 + sin(t * 27.0) * 0.05, 1.0 - sin(t * 27.0) * 0.045, 1.0)
	elif birne and birne.rotation.z != 0.0:
		birne.rotation.z = 0.0
		birne.scale = Vector3.ONE
	if not steht or not drin:
		return
	if an.zone_of(g.filch.global_position) != "kueche":      # z. B. ohnmächtig geworden
		drin = false
		_dienst_aus()
		_elfen_weg()
		return
	herdlicht.light_energy = 2.5 + sin(t * 9.0) * 0.25 + sin(t * 23.0) * 0.18
	for q in wege:
		var n: Npc = q[0]
		if not is_instance_valid(n) or not n.arrived():
			continue
		q[2] -= dt
		if q[2] <= 0.0 and not g.ui.dialog_active:
			q[2] = randf_range(1.5, 4.0) if not an_dienst else randf_range(0.4, 1.4)
			n.go([(q[1] as Array).pick_random()], 1.9 if an_dienst else 1.1)
	if an_dienst and g.state == "play" and not g.ui.dialog_active:
		_dienst(dt)

func _dienst(dt: float) -> void:
	zeit -= dt
	naechste -= dt
	if naechste <= 0.0:
		naechste = 9.0
		_bestellen()
	for i in 4:
		var b = bestellt[i]
		if b != null:
			b.t += dt
			b.teil.rotation.y += dt * 1.2
			b.teil.position.y = 1.62 + sin(t * 2.0 + i) * 0.03
	for i in 2:
		var o: Dictionary = ofen[i]
		var hell := 0.7
		if not o.is_empty():
			var vor: float = o.t
			o.t += dt
			hell = 1.3 + sin(t * 8.0) * 0.2
			if vor < BACKZEIT and o.t >= BACKZEIT:
				g.audio.play("click", -2.0, 1.7)
				o.teil.queue_free()
				o.teil = HdProps.make(GERICHTE[o.was][1], OFEN[i] + Vector3(0.25, 1.05, 0), 0.0)
				add_child(o.teil)
				_ofen_ruf("%s ist FERTIG, Sir!" % GERICHTE[o.was][0])
			elif vor < BACKZEIT + GUT - 5.0 and o.t >= BACKZEIT + GUT - 5.0:
				_ofen_ruf("Es RAUCHT, Sir! Der Ofen, Sir!")
			elif vor < BACKZEIT + GUT and o.t >= BACKZEIT + GUT:
				g.audio.play("zischen", -6.0, 0.8)
				o.teil.queue_free()
				o.teil = _teil("kohle")
				add_child(o.teil)
				o.teil.position = OFEN[i] + Vector3(0.25, 1.05, 0)
			if o.t >= BACKZEIT:
				hell = 2.6 + sin(t * 14.0) * 0.8
		(glut[i] as OmniLight3D).light_energy = hell
	ansage -= dt
	if ansage <= 0.0:
		ansage = randf_range(16.0, 24.0)
		var e := _naechster_elf()
		if e:
			g.bubble(e, ["Schneller, Sir! Aber mit WÜRDE!", "Oben klopfen sie schon mit den Löffeln, Sir!", "Sir trägt das GROSSARTIG, Sir!", "Vorsicht, HEISS! Vorsicht, NASS! Vorsicht, KATZE!", "Der Weasley-Junge isst schneller, als wir kochen, Sir!", "Nicht am Daumen lecken, Sir. Wir haben es gesehen, Sir."].pick_random(), 2.6, 1.45)
	var zeilen: Array = []
	for i in 4:
		if bestellt[i] != null:
			zeilen.append("%s: [b]%s[/b]" % [TISCHE[i][0], GERICHTE[bestellt[i].was][0]])
	var s := int(ceilf(maxf(zeit, 0.0)))
	g.ui.set_objective("Festessen  ·  [b]%d[/b] von %d  ·  %d:%02d\n%s" % [fertig, MENGE, s / 60, s % 60, "\n".join(zeilen)])
	if fertig >= MENGE or zeit <= 0.0:
		_dienst_ende()
	elif Input.is_action_just_pressed("skip"):
		_dienst_aus()
		g.bubble(g.filch, "Ich bin Hausmeister. Kein Kellner.", 2.6, 2.25)

func _ofen_ruf(s: String) -> void:
	var e := _wer("Backelfe")
	if e:
		g.bubble(e, s, 2.6, 1.45)
	g.ui.toast(s.replace(", Sir!", "!"), 1.8)

func _dienst_aus() -> void:
	if not an_dienst:
		return
	an_dienst = false
	for i in 4:
		_weg_damit(bestellt[i])
		bestellt[i] = null
	for i in 2:
		_ofen_leer(i)
		(glut[i] as OmniLight3D).light_energy = 0.7
	_ablegen()
	g.ui.set_objective("")

func _dienst_ende() -> void:
	var rest := maxf(0.0, zeit)
	_dienst_aus()
	var b := buch()
	var neu: bool = fertig > int(b.get("best", 0))
	b["best"] = maxi(fertig, int(b.get("best", 0)))
	var bezahlt: bool = not g.day_done.has("ku_dienst")
	g.day_done["ku_dienst"] = fertig
	Bilanz.plus(g, "platten", fertig)
	var voll := fertig >= MENGE
	await g.get_tree().create_timer(0.9).timeout
	if voll:
		g.ui.show_card("Küchendienst", "Festessen!", "Zwölf Platten, %d Sekunden übrig" % int(rest) + (", keine einzige falsch" if daneben == 0 else ""), 3.4)
		await g.get_tree().create_timer(2.2).timeout
		await g.say([["erzaehler", "Oben in der Großen Halle erscheinen zwölf goldene Platten. Dreihundert Schüler klatschen. Niemand fragt, wer sie getragen hat."],
			["koch", "WIR wissen es, Sir. Tilly hat mitgezählt, Sir."], ["filch", "… Hm. Na gut. Ein Stück Torte. EIN Stück."]] if not b.has("voll") else
			[["koch", ["Zwölf von zwölf, Sir! Sir sollte ein Geschirrtuch tragen, Sir!", "Alle satt, Sir! Bis auf Ronald Weasley, Sir. Der zählt nicht."].pick_random()]])
		b["voll"] = true
		g.erfolge.gib("festessen")
	elif fertig >= 7:
		await g.say([["koch", "%d Platten, Sir! Der Rest der Tische hat … Brot. Viel Brot, Sir." % fertig], ["filch", "Brot ist gesund. Ich bin mit Brot groß geworden. Mit NUR Brot."]])
	else:
		await g.say([["koch", "%d Platten, Sir. Tilly wird sich dafür die Ohren bügeln, Sir." % fertig], ["filch", "Lass die Ohren in Ruhe. … Wer bügelt sich denn OHREN?"], ["koch", "Dann eben nur eins, Sir."]])
	if bezahlt:
		g.add_sickel(fertig + (6 if voll else 0), "Küchendienst")
	else:
		g.ui.toast("Zweite Schicht am selben Tag: nur Ehre, kein Sickel." + (" Neue Bestleistung!" if neu else ""), 2.6)

# ---------------- Gespräche ----------------
func _erster_besuch() -> void:
	buch()["da"] = true
	g.erfolge.gib("kueche")
	var koch := _wer("Tilly")
	if koch:
		koch.face_point(g.filch.global_position)
	await g.say([["koch", "BESUCH! Ein BESUCH, ihr Elfen! Stühle! Tee! Kuchen! NOCH ein Kuchen!"],
		["filch", "Fünfundzwanzig Jahre stehe ich vor dieser Birne. Mit dem Staubwedel. Und dahinter gibt es BRATEN?!"],
		["koch", "Sir ist der Mann mit dem Eimer! Wir kennen Sir! Wir putzen immer nach, Sir!"],
		["filch", "Ihr putzt … NACH?"],
		["koch", "Jede Nacht, Sir! Die Treppen, die Kamine, die Flure, Sir! Damit Sir morgens denkt, Sir hätte gut geputzt, Sir!"],
		["erzaehler", "Argus Filch schweigt. Es ist das längste Schweigen seit 1973."],
		["norris", "Mrau."],
		["filch", "Du hast es GEWUSST?"]])
	await g.say([["filch", "Mir ist heiß. Halt mal meinen Schal."],
		["erzaehler", "In der Küche fällt ein Löffel. Alle Elfen starren auf den Schal."],
		["koch", "Ist … ist das KLEIDUNG, Sir? Schenkt Sir Tilly … KLEIDUNG?"],
		["filch", "Das ist mein SCHAL! Gib her! Du bist nicht frei! Niemand ist hier frei! Ich auch nicht!"],
		["koch", "DANKE, Sir! Oh, DANKE, Sir!"]])
	g.ui.tip("Beim [b]Küchenchef[/b] gibt es Proviant, gebratenen Fisch und den [b]Küchendienst[/b].", 6.0)

func _chef() -> void:
	var fische := int(g.items.get("fisch", 0))
	var opt: Array = ["Küchendienst: das Festessen auftragen"]
	var was: Array = ["dienst"]
	if not g.day_done.has("ku_proviant"):
		opt.append("Etwas zu essen mitnehmen")
		was.append("proviant")
	if fische > 0:
		opt.append("Einen Fisch braten lassen (%d dabei)" % fische)
		was.append("fisch")
	opt.append("Nur reden")
	was.append("reden")
	var c: int = await g.choose("Tilly, der Küchenchef", opt, "Zwei Topflappen, null Zweifel.")
	if c < 0:
		return
	match was[c]:
		"dienst": await dienst()
		"proviant": await _proviant()
		"fisch": await _fisch()
		"reden": await g.say(_schwatz())

func _staerken(v: float) -> void:
	g.hp = minf(100.0, g.hp + v)
	g.audio.play("success", -10.0, 1.1)

func _proviant() -> void:
	g.day_done["ku_proviant"] = 1
	await g.say([["filch", "Ein Stück Brot vielleicht. Wenn was übrig ist."], ["erzaehler", ["Neun Elfen bringen drei Pasteten, einen halben Schinken und eine Torte mit Kerzen. Es hat niemand Geburtstag.", "Sie packen ihm die Taschen voll. Dann den Hut. Dann einen zweiten Hut.", "Als er Nein sagt, weinen zwei. Als er Ja sagt, weinen alle."].pick_random()],
		["filch", ["Ich habe BROT gesagt.", "Das ist mehr, als ich zur Hochzeit meiner Schwester … egal. Danke.", "Nicht weinen! Ich ess es ja! Ich ESS es ja!"].pick_random()]])
	_staerken(60.0)
	g.ui.toast("Satt. Das Leben ist wieder aufgefüllt.", 2.0)

func _fisch() -> void:
	g.items["fisch"] = int(g.items.get("fisch", 0)) - 1
	g.day_done["ku_fisch"] = int(g.day_done.get("ku_fisch", 0)) + 1
	await g.say([["koch", "Ein FISCH! Selbst gefangen, Sir? Mit den eigenen Händen, Sir?"], ["filch", "Mit einer Rute. Und zwei Stunden Nieselregen."],
		["erzaehler", ["Es zischt, es duftet, und plötzlich sitzt Mrs. Norris auf dem Tisch. Niemand hat sie springen sehen.", "Butter, Zitrone, ein Zweig Dill. Mrs. Norris hat noch nie so gerade gesessen."].pick_random()],
		["norris", "MRAU."], ["filch", "Halbe-halbe. … Ja, gut. DU die größere."]])
	_staerken(100.0)
	g.add_ansehen(1.0, "Es duftet durchs ganze Schloss")

func _schwatz() -> Array:
	var r: Array = [
		[["koch", "Wissen Sir, wie viele Kartoffeln das sind, Sir? An EINEM Tag?"], ["filch", "Nein."], ["koch", "Tilly auch nicht, Sir. Tilly hört bei neunhundert auf und weint ein bisschen."]],
		[["filch", "Und ihr kriegt gar kein Geld?"], ["koch", "GELD? Sir! Es sind KINDER anwesend!"], ["filch", "Ich krieg auch fast keins."], ["koch", "Sir ist fast ein Elf, Sir!"], ["filch", "Das nimmst du zurück. … Das nimmst du zurück."]],
		[["filch", "Wer von euch hat meinen Mopp gerade gerückt? Letzten Dienstag?"], ["koch", "Er stand schief, Sir."], ["filch", "Er stand RICHTIG schief."]],
		[["koch", "Peeves war hier, Sir. Peeves hat den Pudding geworfen, Sir."], ["filch", "Und?"], ["koch", "Wir haben ihn zurückgeworfen, Sir. Mit der Schüssel, Sir."], ["filch", "Tilly. Du bist mir von allen der Liebste."]],
		[["filch", "Warum hängen eigentlich vier Kochtöpfe schief?"], ["koch", "Tilly dachte, Sir merkt das nie, Sir."], ["filch", "Ich merke ALLES."], ["koch", "Dann hat Sir auch die Socke am Rücken bemerkt, Sir."]],
	]
	if int(g.chapter) >= 10:
		r.append([["koch", "In der Schlacht sind wir alle hinaufgegangen, Sir. Mit den großen Messern, Sir."], ["filch", "Hab ich gesehen. Einer hat einem Todesser in die Wade gestochen."], ["koch", "Das war Tilly, Sir. Es war das Filetiermesser, Sir. Tilly hat es danach abgewaschen."]])
	var i := int(buch().get("schwatz", 0))
	buch()["schwatz"] = i + 1
	return r[i % r.size()] if int(g.chapter) < 10 or i > 0 else r[-1]

func _dobby() -> void:
	var d := _wer("Dobby")
	if d:
		d.face_point(g.filch.global_position)
	var i := int(buch().get("dobby", 0))
	buch()["dobby"] = i + 1
	var r: Array = [
		[["dobby", "Argus Filch, Sir! Dobby ist ein FREIER Elf und bekommt GEHALT, Sir! Eine Galleone die Woche!"], ["filch", "Eine GALLEONE?! Ich kriege … Moment. Eine ganze?"], ["dobby", "Dumbledore hat zehn geboten, Sir. Dobby hat ihn heruntergehandelt, Sir!"], ["filch", "Heruntergeh… Setz dich hin. Du redest nie wieder mit dem Chef, bevor ICH mit ihm geredet habe."]],
		[["dobby", "Dobby trägt alle Mützen, Sir! Die junge Miss strickt sie für die Elfen, aber die anderen wollen sie nicht, Sir."], ["filch", "Wie viele hast du auf?"], ["dobby", "Eine, Sir. Die anderen siebenundzwanzig sind darunter, Sir."]],
		[["dobby", "Hat Argus Filch, Sir, eine einzelne Socke übrig, Sir?"], ["filch", "Ich habe NUR einzelne Socken."], ["dobby", "Dann ist Argus Filch, Sir, der reichste Mann, den Dobby kennt, Sir."]],
		[["filch", "Du putzt nachts den Gemeinschaftsraum. Oben. Bei den Gryffindors."], ["dobby", "Ja, Sir! Ganz allein, Sir!"], ["filch", "Und? Wie sieht es da aus?"], ["dobby", "Schlimm, Sir."], ["filch", "… Erzähl mir alles. Langsam."]],
	]
	await g.say(r[i % r.size()])

func _winky() -> void:
	var i := int(buch().get("winky", 0))
	buch()["winky"] = i + 1
	var r: Array = [
		[["winky", "Winky trinkt nicht, Sir. Winky … HICKS … gießt nur um, Sir. Von der Flasche in Winky."], ["filch", "Butterbier. Davon wird doch kein Mensch betrunken."], ["winky", "Winky ist kein … HICKS … Mensch, Sir."], ["filch", "… Punkt für dich."]],
		[["winky", "Sie haben Winky ENTLASSEN, Sir! Nach all den Jahren!"], ["filch", "Mich wollten sie auch schon rauswerfen. Viermal."], ["winky", "Und was hat Sir gemacht?"], ["filch", "Bin geblieben. Hat keiner gemerkt."]],
		[["winky", "Dobby ist ein schlechter Elf, Sir. Dobby hat … URLAUB."], ["filch", "Ich war auch mal im Urlaub."], ["winky", "War es schlimm, Sir?"], ["filch", "Es war Sand im Bett."]],
	]
	await g.say(r[i % r.size()])

func _regal() -> void:
	if int(g.chapter) >= 10:
		await g.say([["erzaehler", "Sieben gestrickte Mützen, keine sitzt gerade. Daneben eine Kerze und eine einzelne Socke. Die Kerze brennt jeden Abend, sagt Tilly. Niemand gibt zu, dass er sie anzündet."],
			["filch", "Der hat mich mal gefragt, ob ich eine Socke übrig hab."], ["filch", "Hätte ihm ein PAAR geben sollen."], ["norris", "Mrr."]] if not g.day_done.has("ku_regal") else [["filch", "… Ja. Brennt noch. Gut."]])
		g.day_done["ku_regal"] = 1
		if not buch().has("socke"):
			buch()["socke"] = true
			_pr("Socke", Vector3(BR - 0.24, 1.38, 16.4 + 0.80), 1.2, { "scale": 1.1 })
			g.ui.toast("Eine zweite Socke liegt jetzt daneben.", 2.6)
			g.erfolge.gib("socke")
	else:
		await g.say([["filch", "Selbst gestrickt. Von der Granger. Damit wollte sie die Elfen befreien. HEIMLICH."], ["filch", "Eine sieht aus wie eine Blase mit Bommel."], ["koch", "Bitte nicht in Tillys Richtung halten, Sir."]])

func _abwasch() -> void:
	await g.say([["filch", ["Kreisende Bewegung. Von innen nach außen. … Gut. SEHR gut. Weitermachen.", "Vierhundert Teller. Und er SUMMT dabei.", "Ich könnte hier stundenlang … was? Nein, ich habe Staub im Auge."].pick_random()]])

func _norris() -> void:
	if g.day_done.has("ku_norris"):
		g.audio.play("meow", -4.0)
		g.ui.toast("Es gibt nichts mehr. Sie hatte schon vier.", 2.0)
		return
	g.day_done["ku_norris"] = 1
	g.audio.play("schnurren", -2.0)
	await g.say([["koch", "Oh! Die gnädige Frau! Lachs, gnädige Frau? Oder lieber Lachs?"], ["norris", "Mrau."], ["erzaehler", "Mrs. Norris wird mit „gnädige Frau“ angesprochen. Sie findet das angemessen."]])
