# Der Uhrenturm (ab Jahr 1): Tür auf der Südgalerie im Treppenhaus. Ein hoher Schacht mit Treppen, einem zwölf Meter langen Pendel und dem Uhrwerk
# unter dem Dach. Aufgabe „Die Uhr steht“: drei Zahnräder zurückholen (eins liegt unterm Pendel, eins im Dohlennest, auf einem fährt Peeves Karussell),
# einsetzen, ölen, anwerfen und stellen. Das Zifferblatt sieht man von hier nur von HINTEN. Danach täglich aufziehen.
# Spielstand in g.ruf.wege: "uhr" (1 = läuft), "uhr_art" (-11, 0 oder 5 Minuten daneben, mit Absicht).
class_name Uhrturm
extends Node3D

const Y0 := Annex.Y0
const M0 := Vector3(552.0, Y0, 0.0)
const F := 15.0                                        # Boden des Uhrwerks
const VOR := Vector3(12.6, Y0 + 20.0, -9.3)            # Tür im Treppenhaus
const REIN := Vector3(552.0, Y0, 5.7)
const GESTELL := Vector3(0, F, 3.4)
const ACHSEN := [Vector2(-2.10, 1.45), Vector2(-0.634, 1.983), Vector2(0.152, 1.432), Vector2(1.511, 2.066)]
const ZAEHNE := [80, 24, 40, 60]
const RAEDER := ["Zahnrad_Antrieb", "Zahnrad_Klein", "Zahnrad_Mittel", "Zahnrad_Gross"]
const ART := ["", "kleine", "mittlere", "große"]
const BLATT := Vector3(0, F + 4.01, 6.62)
const DREH := Vector3(0, F - 0.4, 0)                   # Drehpunkt des Pendels
const PENDEL_K := 1.065
const PERIODE := 6.9
const AUSSCHLAG := 0.27
const NEST := Vector3(-6.25, F + 2.4, -0.4)
const TROMMEL := Vector3(-4.7, F, 3.2)
const STELLRAD := Vector3(3.3, F, 5.2)
const OEL := [Vector3(-2.1, F, 2.45), Vector3(0.75, F, 2.45), Vector3(1.6, F, 4.35)]
const KANNE := Vector3(4.6, F + 0.8, 0.2)
const ZIEL_MIN := 4 * 60                               # auf Filchs Taschenuhr: vier Uhr

var g
var fr
var an: Annex
var t := 0.0
var pend: Node3D
var pend_w := 0.0
var _links := false
var raeder: Array = [null, null, null, null]           # Drehknoten der Räder im Gestell
var w1: Node3D
var w2: Node3D
var phase: Array = [0.0, 0.0, 0.0, 0.0]
var gang := 0.0                                        # wie weit das Antriebsrad gelaufen ist
var tempo := 0.0
var z_min: Node3D
var z_std: Node3D
var minuten := 8.0 * 60 + 49
var laeuft := false
var glas: StandardMaterial3D
var licht: OmniLight3D
var glocken: Array = []
var hammer: Array = []
var schwung: Array = [0.0, 0.0, 0.0]
var kurbel: Node3D
var gewicht: Node3D
var hat := {}                                          # 1 klein, 2 mittel, 3 groß: in der Tasche oder in der Hand
var drin := {}
var geoelt := {}
var kanne := false
var gestartet := false
var stellt := false
var its: Array = []
var kram: Array = []
var pv: Peeves
var rollrad: Node3D
var roll_w := 0.0
var roll_v := 0.0
var griffe := 0
var bums := 0.0
var fleder: Array = []
var _fm: ShaderMaterial
var schlag_t := 300.0
var begruesst := false

# ---------------- fester Teil ----------------
static func raum(a: Annex) -> void:
	var c := Vector3(M0.x, 0, M0.z)
	a.shell("uhr", a.M.slab, a.M.stone, a.M.wood_dark)
	a.raumlicht("uhr", Color(0.38, 0.33, 0.27), 0.95, [[c + Vector3(0, 3.6, 1.0), 2.4, 12.0], [c + Vector3(-2.0, 12.0, 1.5), 2.0, 12.0], [c + Vector3(0, F + 4.6, -1.0), 2.6, 13.0, Color(1.0, 0.82, 0.58)]])
	a.door_mesh(c + Vector3(0, 0, 6.94), PI, 1.3, 2.3, "treppen")
	a.sign_text("Treppenhaus", c + Vector3(0, 2.95, 6.86), PI, 24)
	# Treppen an den Wänden: Ost 0→5, Süd 5→10, dann über die Brücke, Süd (darüber) 10→15
	var holz: Material = a.M.wood_dark
	for k in 14:
		var h := 5.0 * (k + 1) / 14.0
		var z1 := 5.0 - k * 10.0 / 14.0
		var z0 := z1 - 10.0 / 14.0
		a.solid(c.x + 5.1, c.x + 7.0, c.z + z0, c.z + z1, h - 0.62, h, a.M.slab)
		a._stufe(c.x + 5.06, c.x + 7.0, c.z + z0, c.z + z1 + 0.04, h)
		_sperr(a, c.x + 5.1, c.z + z0, c.z + z1, h, true)
		for lage in 2:
			var x1 := 5.1 - k * 10.2 / 14.0
			var x0 := x1 - 10.2 / 14.0
			var hh := h + 5.0 + 5.0 * lage
			a.solid(c.x + x0, c.x + x1, c.z - 7.0, c.z - 5.1, hh - 0.62, hh, a.M.slab if lage == 0 else holz)
			a._stufe(c.x + x0, c.x + x1 + 0.04, c.z - 7.0, c.z - 5.06, hh)
			_sperr(a, c.z - 5.1, c.x + x0, c.x + x1, hh, false)
	a._rail_schraeg(c + Vector3(5.1, 0, 5.0), c + Vector3(5.1, 5, -5.0))
	a._rail_schraeg(c + Vector3(5.1, 5, -5.1), c + Vector3(-5.1, 10, -5.1))
	a._rail_schraeg(c + Vector3(5.1, 10, -5.1), c + Vector3(-5.1, 15, -5.1))
	var platte := func(x0: float, x1: float, z0: float, z1: float, y: float, m: Material):
		a.solid(c.x + x0, c.x + x1, c.z + z0, c.z + z1, y - 0.4, y, m)
		a._kante(c.x + x0, c.x + x1, c.z + z0, c.z + z1, y)
	platte.call(5.1, 7.0, -7.0, -5.0, 5.0, a.M.slab)
	platte.call(-7.0, -5.1, -7.0, 0.9, 10.0, a.M.slab)
	platte.call(5.1, 7.0, -7.0, 0.9, 10.0, a.M.slab)
	a._rail_x(c.x - 5.1, c.z - 5.0, c.z - 0.7, 10.0); a._rail_x(c.x + 5.1, c.z - 5.0, c.z - 0.7, 10.0)
	a._rail_z(c.z + 0.9, c.x - 7.0, c.x - 5.1, 10.0); a._rail_z(c.z + 0.9, c.x + 5.1, c.x + 7.0, 10.0)
	for s in [-1.0, 1.0]:                                # die Bohlenbrücke mit dem Schlitz fürs Pendel
		for k in 13:
			a.deco(c + Vector3(s * (0.42 + k * 0.375), 9.94, 0), Vector3(0.35, 0.10, 1.44 + 0.05 * ((k * 7) % 3)), HdProps.material("Holz_Balken"))
		for z in [-0.5, 0.5]:
			a.deco(c + Vector3(s * 2.66, 9.78, z), Vector3(4.9, 0.22, 0.16), holz)
		for z in [-0.7, 0.7]:
			a._rail(c + Vector3(s * 0.32, 10.0, z), c + Vector3(s * 5.1, 10.0, z))
	a.solid(c.x - 5.1, c.x + 5.1, c.z - 0.72, c.z + 0.72, 9.6, 10.0, null)
	for z in [-0.72, 0.72]:
		a.solid(c.x - 5.1, c.x + 5.1, c.z + z - 0.05, c.z + z + 0.05, 10.0, 11.1, null)
	a.sign_text("SCHWINGT!\nErst gucken, dann gehen. – A. P. 1931", c + Vector3(-6.9, 12.1, 0), PI / 2, 22)
	# Boden des Uhrwerks auf starken Balken
	a.solid(c.x - 7.0, c.x + 7.0, c.z - 5.1, c.z + 7.0, F - 0.3, F, a.M.wood)
	a.solid(c.x - 7.0, c.x - 5.1, c.z - 7.0, c.z - 5.1, F - 0.3, F, a.M.wood)
	for x in [-5.6, -2.8, 2.8, 5.6]:
		a.deco(c + Vector3(x, F - 0.52, 0.9), Vector3(0.34, 0.44, 12.1), HdProps.material("Holz_Balken"))
	a.deco(c + Vector3(0, F - 0.62, -5.0), Vector3(14.0, 0.5, 0.3), HdProps.material("Holz_Balken"))
	a.deco(c + Vector3(0, F - 0.42, 0), Vector3(1.6, 0.24, 0.5), HdProps.material("Eisen"))
	a._rail_z(c.z - 5.1, c.x - 5.1, c.x + 7.0, F)
	# Gestell, Zifferblatt, Balken mit den Glocken
	a.pr("Uhrwerk_Gestell", c + GESTELL)
	a.solid(c.x - 3.6, c.x + 2.9, c.z + 2.95, c.z + 3.9, F, F + 3.0, null)
	a.pr("Zifferblatt", c + BLATT + Vector3(0, 0, 0.12))
	a.pr("Uhr_Welle", c + Vector3(ACHSEN[3].x, F + ACHSEN[3].y, 4.9))
	a.solid(c.x + 1.35, c.x + 1.7, c.z + 3.9, c.z + 6.6, F + 1.9, F + 2.2, null)
	for x in [-1.0, 1.0]:                                # Bock unter dem vorderen Lager
		a.deco(c + Vector3(ACHSEN[3].x, F + 1.0, 6.05 + 0.01 * x), Vector3(0.12, 2.0, 0.12), HdProps.material("Holz_Balken"))
	for z in [-2.2, -0.8]:
		a.deco(c + Vector3(0, F + 8.3, z), Vector3(14.0, 0.34, 0.3), HdProps.material("Holz_Balken"))
	for x in [-5.0, 5.0]:
		a.deco(c + Vector3(x, F + 9.2, -1.5), Vector3(0.28, 1.5, 0.28), HdProps.material("Holz_Balken"))
	a.pr("Seiltrommel", c + TROMMEL, PI / 2)
	a.solid(c.x + TROMMEL.x - 0.4, c.x + TROMMEL.x + 0.4, c.z + TROMMEL.z - 0.7, c.z + TROMMEL.z + 0.7, F, F + 1.3, null)
	a.deco(c + TROMMEL + Vector3(-0.24, 4.9, 0), Vector3(0.03, 7.6, 0.03), HdProps.material("Stoff_Sack"))
	# Kisten als Leiter zum Nest (für Pfoten), Brett an der Wand
	for e in [[Vector3(-6.2, F, -3.9), 0.85], [Vector3(-6.25, F, -2.75), 1.65]]:
		var h: float = e[1]
		var p: Vector3 = c + (e[0] as Vector3)
		for k in 2 if h > 1.0 else 1:
			var q := h / (2 if h > 1.0 else 1)
			a.pr("Kiste", p + Vector3(0.03 * k, k * q, 0), 0.12 - 0.3 * k, { "size": Vector3(1.0, q, 1.0) })
		a.solid(p.x - 0.5, p.x + 0.5, p.z - 0.5, p.z + 0.5, F, F + h, null)
	a.solid(c.x - 7.0, c.x - 5.75, c.z - 1.6, c.z + 0.5, F + 2.3, F + 2.4, HdProps.material("Holz_Balken"))
	for z in [-1.3, 0.2]:
		a.pr("Konsole", Vector3(c.x - 7.0, F + 1.35, c.z + z), PI / 2)
	a.pr("Dohlennest", c + NEST)
	a.pr("Fass", c + KANNE - Vector3(0, 0.8, 0), 0.4, { "size": Vector3(0.62, 0.8, 0.62) })
	a.solid(c.x + KANNE.x - 0.3, c.x + KANNE.x + 0.3, c.z + KANNE.z - 0.3, c.z + KANNE.z + 0.3, F, F + 0.8, null)
	# Fackeln
	for p in [Vector3(-2.6, 2.3, 6.75), Vector3(2.6, 2.3, 6.75)]:
		a.torch(c + p, p.x > 0)
	for e in [[Vector3(6.75, 7.4, -2.0), 1.0], [Vector3(-6.75, 12.4, -3.2), -1.0], [Vector3(6.75, 12.4, -3.2), 1.0], [Vector3(6.75, F + 2.4, 0.4), 1.0]]:
		a.torch(c + e[0], false, e[1])
	a._rail_flush()
	a.labels.append(["Uhrenturm", Vector2(c.x, c.z), 13, 0.0, "uhr"])

static func _sperr(a: Annex, fest: float, von: float, bis: float, h: float, laengs: bool) -> void:   # unsichtbares Geländer Stufe für Stufe
	var k := { "minX": fest - 0.06, "maxX": fest + 0.06, "minZ": von, "maxZ": bis, "top": Y0 + h + 1.1, "bottom": Y0 + h - 0.6 } if laengs else { "minX": von, "maxX": bis, "minZ": fest - 0.06, "maxZ": fest + 0.06, "top": Y0 + h + 1.1, "bottom": Y0 + h - 0.6 }
	a.castle.add_box_collider(k, true, 5)

static func tueren(a: Annex) -> void:
	var d := a.add_door(VOR, "Uhrenturm", REIN, PI, func(): return int(a.g.chapter) >= 3)
	d.locked_msg = "Der Uhrenturm. Seit 1971 war da keiner oben. Außer der Zeit. Und die geht nach."
	a.add_door(M0 + Vector3(0, 0, 6.3), "Zum Treppenhaus", VOR + Vector3(0, 0, 0.6), 0.0)

func setup(game, f) -> void:
	g = game
	fr = f
	an = f.annex
	name = "Uhrturm"
	if an == null:
		return
	laeuft = int(g.ruf.wege.get("uhr", 0)) > 0
	pend = HdProps.make("Pendel", M0 + DREH, 0.0, { "scale": PENDEL_K })
	add_child(pend)
	phase[0] = 0.0
	for i in 4:
		if i == 0 or laeuft:
			_rad_rein(i)
	w1 = _drehteil("Zahnrad_Antrieb", M0 + Vector3(ACHSEN[3].x, F + ACHSEN[3].y, 6.28))
	w2 = _drehteil("Zahnrad_Blatt", M0 + Vector3(0, BLATT.y, 6.28))
	glas = StandardMaterial3D.new()
	glas.albedo_color = Color(0.55, 0.50, 0.40)
	glas.roughness = 0.6
	glas.emission_enabled = true
	var gl := HdProps.make("Zifferglas", M0 + BLATT + Vector3(0, 0, 0.2))
	gl.material_override = glas
	gl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(gl)
	z_std = _drehteil("Zeiger_Stunde", M0 + BLATT - Vector3(0, 0, 0.04))
	z_min = _drehteil("Zeiger_Minute", M0 + BLATT - Vector3(0, 0, 0.12))
	licht = OmniLight3D.new()
	licht.position = M0 + BLATT + Vector3(0, 0, -1.4)
	licht.omni_range = 11.0
	add_child(licht)
	for e in [[Vector3(0, F + 8.12, -1.5), 0.95], [Vector3(-2.7, F + 8.12, -1.5), 0.62], [Vector3(2.5, F + 8.12, -1.5), 0.48]]:
		var gk := HdProps.make("Turmglocke", M0 + (e[0] as Vector3), 0.0, { "scale": e[1] })
		add_child(gk)
		glocken.append(gk)
	var hm := HdProps.make("Glockenhammer", M0 + Vector3(1.55, F + 5.05, -1.5))
	add_child(hm)
	hammer.append(hm)
	kurbel = HdProps.make("Uhrkurbel", M0 + TROMMEL + Vector3(0, 0.95, -0.6), PI / 2)
	add_child(kurbel)
	gewicht = HdProps.make("Uhrgewicht", M0 + TROMMEL + Vector3(-0.24, 1.6, 0))
	add_child(gewicht)
	if laeuft:
		minuten = (23.0 * 60.0 if g.dark_level else 10.0 * 60.0) + float(g.ruf.wege.get("uhr_art", 0))
	_licht()
	_zeigen()

func _drehteil(n: String, p: Vector3) -> Node3D:
	var k := HdProps.make(n, p)
	add_child(k)
	return k

func _licht() -> void:
	if glas == null:
		return
	var nacht: bool = g.dark_level
	glas.emission = Color(0.36, 0.50, 0.85) if nacht else Color(1.0, 0.86, 0.60)
	glas.emission_energy_multiplier = 0.42 if nacht else 1.15
	licht.light_color = Color(0.55, 0.68, 1.0) if nacht else Color(1.0, 0.86, 0.62)
	licht.light_energy = 1.1 if nacht else 3.2

# ---------------- Räderwerk ----------------
func _rad_rein(i: int) -> void:
	if raeder[i] != null:
		return
	raeder[i] = _drehteil(RAEDER[i], M0 + GESTELL + Vector3(ACHSEN[i].x, ACHSEN[i].y, 0))
	var ax := HdProps.make("Uhr_Achse", M0 + GESTELL + Vector3(ACHSEN[i].x, ACHSEN[i].y, 0))
	add_child(ax)

# Eingriff zweier Räder: der Zahn des einen trifft immer die Lücke des anderen
static func eingriff(w_a: float, n_a: int, n_b: int, richtung: float) -> float:
	var u := (richtung - w_a) * n_a / TAU
	return richtung + PI - (0.5 - u) * TAU / n_b

func _raeder_drehen() -> void:
	var w: float = -gang
	for i in 4:
		if raeder[i] == null:
			break
		if i > 0:
			w = eingriff(w, ZAEHNE[i - 1], ZAEHNE[i], (ACHSEN[i] - ACHSEN[i - 1]).angle())
		raeder[i].rotation.z = w
	if raeder[3] != null:
		w1.rotation.z = w
		w2.rotation.z = eingriff(w, 80, 84, Vector2(-ACHSEN[3].x, 4.01 - ACHSEN[3].y).angle())

func _zeigen() -> void:                               # von außen gesehen im Uhrzeigersinn, von innen also linksherum
	z_min.rotation.z = -TAU * minuten / 60.0
	z_std.rotation.z = -TAU * minuten / 720.0

# ---------------- Notizbuch ----------------
func da() -> bool:
	return an != null and int(g.chapter) >= 3 and int(g.chapter) <= 10

func fertig() -> bool:
	return int(g.ruf.wege.get("uhr", 0)) > 0

func _stand() -> String:
	if gestartet:
		return "Stell die Zeiger. Auf der Taschenuhr ist es vier Uhr."
	if drin.size() == 3 and geoelt.size() == 3:
		return "Wirf das Uhrwerk an der Seiltrommel an."
	var n := hat.size() + drin.size()
	return "Zahnräder: %d von 3 gefunden, %d eingesetzt · Geölt: %d von 3" % [n, drin.size(), geoelt.size()]

func liste() -> Array:
	if not da():
		return []
	if not fertig():
		return [{ "id": "uhr", "title": "Die Uhr steht", "area": "castle", "status": "open", "pay": "18 Sickel und die Uhrzeit",
			"desc": "Der Uhrenturm, Tür auf der Südgalerie im Treppenhaus (oben, neben der fetten Dame). Drei Zahnräder fehlen: eins liegt [b]unter dem Pendel[/b] (ducken!), eins hat eine Dohle ins Nest geschleppt (Sache für [b]Mrs. Norris[/b]), auf einem fährt jemand Karussell.\n" + _stand(), "spawn": Callable() }]
	return [{ "id": "uhr", "title": "Turmuhr aufziehen", "area": "castle", "status": "done" if g.day_done.has("uhr") else "open", "pay": "4 Sickel (täglich)",
		"desc": "Jeden Tag eine Umdrehung Verantwortung: die Kurbel an der Seiltrommel, ganz oben im Uhrenturm.", "spawn": Callable() }]

func ziel() -> Vector3:
	if an.zone_of(g.active.global_position) != "uhr":
		return VOR
	if fertig() or (drin.size() == 3 and geoelt.size() == 3 and not gestartet):
		return M0 + TROMMEL
	if gestartet:
		return M0 + STELLRAD
	if not hat.has(2) and not drin.has(2):
		return M0
	if not hat.has(1) and not drin.has(1):
		return M0 + NEST
	return M0 + GESTELL

# ---------------- Tag ----------------
func spawn() -> void:
	_weg()
	if glas == null:
		return
	_licht()
	if not da():
		return
	if fertig():
		laeuft = true
		for i in 4:
			_rad_rein(i)
		if not g.day_done.has("uhr"):
			its.append(g.add_interact({ "pos": M0 + TROMMEL + Vector3(0.6, 0, -0.5), "r": 1.35, "who": "filch", "extra": true, "immer": true, "hold": 2.4, "anim": "tinker", "sound": "", "label": "Turmuhr aufziehen", "on_progress": _kurbeln, "on_done": _aufgezogen }))
		return
	for i in [1, 2, 3]:
		if drin.has(i):
			_rad_rein(i)
	if not hat.has(2) and not drin.has(2):
		var m := HdProps.make("Zahnrad_Mittel", M0 + Vector3(0.12, 0.08, 0.25))
		m.rotation = Vector3(PI / 2 - 0.05, 0.3, 0)
		add_child(m)
		kram.append(m)
		its.append(g.add_interact({ "pos": M0 + Vector3(0.1, 0, 0.25), "r": 1.2, "who": "filch", "extra": true, "immer": true, "hold": 0.9, "sound": "clank", "label": "Mittleres Zahnrad aufheben", "cond": func(): return not hat.has(2) and not drin.has(2),
			"on_done": func():
				m.queue_free()
				_gefunden(2, "Vierzig Zähne. Mehr als ich.") }))
	if not hat.has(1) and not drin.has(1):
		var k := HdProps.make("Zahnrad_Klein", M0 + NEST + Vector3(0.05, 0.20, 0.02))
		k.rotation = Vector3(PI / 2 - 0.35, 0.0, 0.25)
		add_child(k)
		kram.append(k)
		its.append(g.add_interact({ "pos": M0 + NEST, "r": 1.25, "who": "cat", "extra": true, "immer": true, "hold": 0.5, "sound": "clank", "label": "Zahnrad aus dem Nest stupsen", "cond": func(): return not hat.has(1) and not drin.has(1),
			"on_done": func(): _nest(k) }))
	if not hat.has(3) and not drin.has(3):
		_karussell()
	if not kanne:
		var o := HdProps.make("Oelkanne", M0 + KANNE, 0.7)
		add_child(o)
		kram.append(o)
		its.append(g.add_interact({ "pos": M0 + KANNE - Vector3(0, 0.8, 0), "r": 1.3, "who": "filch", "extra": true, "immer": true, "sound": "blech0", "label": "Ölkanne mitnehmen", "cond": func(): return not kanne,
			"on_done": func():
				kanne = true
				o.queue_free()
				g.bubble(g.filch, "„Pringles Feinstes, 1931“. Riecht auch so.", 2.6, 2.25) }))
	for i in [1, 2, 3]:
		var p: Vector3 = M0 + GESTELL + Vector3(ACHSEN[i].x, 0, -0.95)
		its.append(g.add_interact({ "pos": p, "r": 0.85, "who": "filch", "extra": true, "immer": true, "label": "Leere Achse", "sound": "", "cond": func(): return not drin.has(i) and not hat.is_empty(), "on_done": func(): _einsetzen(i) }))
	for i in OEL.size():
		its.append(g.add_interact({ "pos": M0 + (OEL[i] as Vector3), "r": 1.0, "who": "filch", "extra": true, "immer": true, "rang": -0.6, "hold": 1.0, "anim": "tinker", "sound": "schlupp", "label": "Lager ölen", "cond": func(): return kanne and drin.size() == 3 and not geoelt.has(i),
			"on_done": func():
				geoelt[i] = 1
				g.bubble(g.filch, ["Trink, alte Dame. Ist gut für die Gelenke.", "Meine Knie nehmen auch noch einen Schluck.", "So. Jetzt quietscht hier nur noch einer. Ich."][mini(geoelt.size() - 1, 2)], 2.6, 2.25)
				g.ui.toast(_stand(), 2.4) }))
	its.append(g.add_interact({ "pos": M0 + TROMMEL + Vector3(0.6, 0, -0.5), "r": 1.35, "who": "filch", "extra": true, "immer": true, "hold": 1.8, "anim": "tinker", "sound": "", "label": "Uhrwerk anwerfen", "cond": func(): return drin.size() == 3 and geoelt.size() == 3 and not gestartet,
		"on_progress": _kurbeln, "on_done": _anwerfen }))
	its.append(g.add_interact({ "pos": M0 + STELLRAD, "r": 1.7, "who": "filch", "extra": true, "immer": true, "label": "Zeiger stellen", "sound": "", "cond": func(): return gestartet and not stellt and not fertig(), "on_done": _stellen }))

func _weg() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	for k in kram:
		if is_instance_valid(k):
			k.queue_free()
	kram.clear()
	if is_instance_valid(pv):
		pv.queue_free()
	pv = null
	if is_instance_valid(rollrad) and g.filch.carried != rollrad:
		rollrad.queue_free()
		rollrad = null

func _begruessung() -> void:
	begruesst = true
	g.cine_begin()
	await g.cine_move(M0 + Vector3(-4.6, 1.7, 4.8), M0 + Vector3(0, 4.0, 0), M0 + Vector3(-4.2, 3.2, 4.4), M0 + Vector3(1.0, 13.0, -2.0), 4.2, 62.0, 66.0)
	g.cine_end()
	await g.say([["filch", "Zwanzig Jahre geht die Turmuhr elf Minuten nach. Und seit heute früh steht sie."],
		["filch", "Jetzt kommen vierhundert Kinder zu spät und sagen: „Die UHR, Mr. Filch!“"], ["norris", "Mrau."],
		["filch", "Das Pendel schwingt noch. Aus Trotz. Das gefällt mir."], ["filch", "Aber da fehlen Zahnräder. DREI. Und wer kichert da?"]])
	g.ui.tip("Das Pendel hängt tief: darunter [b]schleichen[/b] (ducken). Oben auf der Brücke [b]warten[/b], bis die Stange weg ist.", 9.0)

func _gefunden(i: int, spruch: String) -> void:
	hat[i] = 1
	g.bubble(g.filch, spruch, 2.8, 2.25)
	g.ui.toast(_stand(), 2.6)

func _nest(k: Node3D) -> void:
	g.audio.play("meow", -4.0, 1.1)
	var von: Vector3 = k.position
	var nach: Vector3 = M0 + Vector3(-5.0, F + 0.06, -0.5)
	var tw := create_tween()
	tw.tween_method(func(f: float):
		if is_instance_valid(k):
			k.position = von.lerp(nach, f) + Vector3(0, 0.7 * sin(PI * minf(1.0, f * 1.02)) * (1.0 - f), 0)
			k.rotation.z = f * 14.0, 0.0, 1.0, 0.7)
	await tw.finished
	g.audio.play("clank", -6.0, 1.4)
	if is_instance_valid(k):
		k.queue_free()
	hat[1] = 1
	g.ui.toast("Mrs. Norris hat das [b]kleine Zahnrad[/b] heruntergestupst. " + _stand(), 3.2)
	await g.say([["norris", "Mrau."], ["filch", "Die Dohle ist ausgeflogen. Einkaufen, vermutlich. Bei UNS."], ["filch", "Und zwei Eier lässt sie einfach so … Nein. Die bleiben liegen. Wir sind ja keine Unmenschen."]])

# ---- Peeves fährt auf dem großen Zahnrad im Kreis
func _karussell() -> void:
	rollrad = HdProps.make("Zahnrad_Gross", M0 + Vector3(4.2, 0.93, 0))
	add_child(rollrad)
	pv = Peeves.new()
	add_child(pv)
	pv.look_at_target = g.filch
	griffe = 0
	roll_v = 1.0
	its.append(g.add_interact({ "pos": func(): return rollrad.global_position - Vector3(0, 0.93, 0) if is_instance_valid(rollrad) and not hat.has(3) else Vector3(0, -999, 0), "r": 1.45, "who": "any", "extra": true, "immer": true, "sound": "clank", "rang": -0.5,
		"label": func(): return "Zahnrad festhalten" if g.active == g.filch else "Peeves anfauchen", "cond": func(): return not hat.has(3) and not drin.has(3) and roll_v > 0.5, "on_done": _festhalten }))

func _festhalten() -> void:
	if g.active == g.cat:                               # Fauchen bremst ihn
		roll_v = 0.35
		g.audio.play("meow", 0.0, 0.6)
		g.bubble(pv, "Iiih, Krallen! Nicht in die SPEICHEN!", 2.4, 1.6)
		await g.wait(3.0)
		roll_v = 1.0
		return
	griffe += 1
	if griffe < 2:
		roll_v = -1.5
		g.audio.play("cackle", -4.0, 1.1)
		g.bubble(pv, "Falsche Richtung! Andersrum! JUHUUU!", 2.6, 1.6)
		g.bubble(g.filch, "Das ist kein KARUSSELL! Das ist die ZEIT!", 2.6, 2.25)
		await g.wait(1.2)
		roll_v = -1.35 if griffe < 2 else roll_v
		await g.wait(1.6)
		roll_v = 1.15 if griffe < 2 else roll_v
		return
	hat[3] = 1
	roll_v = 0.0
	g.filch.carry(rollrad, Vector3(0, 1.02, 0.44))
	g.audio.play("clank", -4.0, 0.8)
	var p := pv
	pv = null
	await g.say([["filch", "HAB ICH DICH! Absteigen! Und zwar SOFORT!"], ["peeves", "Zu spät, zu spät! Filchi hat KEINE ZEIT mehr! Hihihi!"], ["filch", "Raus aus meinem Turm! Sonst … sonst stell ich dich fünf Minuten VOR!"]])
	if is_instance_valid(p):
		var tw := create_tween()
		tw.tween_property(p, "position", p.position + Vector3(0, 13.0, 0), 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(p.queue_free)
		g.audio.play("cackle", -8.0, 1.2)
	g.ui.toast("Das [b]große Zahnrad[/b] trägst du vor dem Bauch. Ab nach oben! " + _stand(), 4.0)

func _rollen(dt: float) -> void:
	if not is_instance_valid(rollrad) or g.filch.carried == rollrad:
		return
	roll_w += roll_v * dt * 0.62
	var p := Vector3(cos(roll_w), 0, sin(roll_w)) * 4.15
	rollrad.position = M0 + p + Vector3(0, 0.93, 0)
	rollrad.rotation = Vector3(0, PI / 2 - roll_w, 0)
	rollrad.rotate_object_local(Vector3(0, 0, 1), roll_w * 4.15 / 0.93)
	if is_instance_valid(pv):
		pv.position = rollrad.position + Vector3(0, 0.95 + 0.05 * sin(t * 9.0), 0)

# ---------------- Einsetzen, ölen, anwerfen ----------------
func _einsetzen(i: int) -> void:
	var w: Array = hat.keys()
	w.sort()
	var namen: Array = w.map(func(k): return "Das %s Zahnrad  (%d Zähne)" % [ART[k], ZAEHNE[k]])
	var wo: String = ["", "Zwischen dem Antrieb und dem nächsten Lager ist nur wenig Platz.", "Die mittlere Achse. Links eng, rechts weit.", "Die letzte Achse, mit der langen Welle nach vorn. Hier passt etwas Großes hin."][i]
	var c: int = await g.choose("Welches Rad kommt hierhin?", namen + ["Noch mal nachdenken"], wo)
	if c < 0 or c >= w.size():
		return
	var k: int = w[c]
	if k != i:
		g.audio.play("clank", -2.0, 0.6)
		g.cam_shake = maxf(g.cam_shake, 0.3)
		g.bubble(g.filch, "Zu groß. Das klemmt." if k > i else "Zu klein. Das greift nirgends.", 2.6, 2.25)
		return
	hat.erase(k)
	drin[k] = 1
	if k == 3 and g.filch.carried != null:
		var n: Node3D = g.filch.drop_carried()
		if is_instance_valid(n):
			n.queue_free()
		rollrad = null
	_rad_rein(k)
	g.audio.play("clank", -3.0, 0.9)
	g.bubble(g.filch, ["Klick. Als wär's nie weg gewesen.", "Sitzt. Passt. Wackelt. Hat aber Luft.", "Das war das letzte. Und jetzt ÖL."][mini(drin.size() - 1, 2)], 2.6, 2.25)
	g.ui.toast(_stand(), 2.6)

func _kurbeln(k: float) -> void:
	kurbel.rotation.z = 0.0
	kurbel.rotation = Vector3(0, PI / 2, 0)
	kurbel.rotate_object_local(Vector3.RIGHT, -k * TAU * 3.0)
	gewicht.position.y = M0.y + TROMMEL.y + 1.6 + 2.6 * k
	if randf() < 0.2:
		g.audio.play("tack", -14.0, randf_range(1.3, 1.6))

func _anwerfen() -> void:
	gestartet = true
	laeuft = true
	g.audio.play("clank", 0.0, 0.6)
	g.cam_shake = 0.5
	g.cine_begin()
	await g.cine_move(M0 + Vector3(-3.4, F + 1.9, -1.8), M0 + Vector3(-1.6, F + 1.7, 3.4), M0 + Vector3(2.8, F + 2.5, -1.4), M0 + Vector3(0.6, F + 2.4, 3.6), 5.0, 58.0, 52.0)
	g.cine_end()
	await g.say([["filch", "Sie läuft. SIE LÄUFT! Hörst du das, meine Süße? Tick. Tack. Tick."], ["norris", "Mrr. Mrr. Mrr."], ["filch", "Jetzt noch die Zeiger. Auf meiner Taschenuhr ist es genau vier."]])

const T_STELL := "[b]%s / %s[/b]: Zeiger drehen  ·  [b]%s[/b]: einrasten\n[font_size=17]Taschenuhr: 4 Uhr. Du siehst das Zifferblatt von HINTEN.[/font_size]"
func _stellen() -> void:
	stellt = true
	g.control_lock = true                              # eigene Kamera statt Filmszene: dort hieße E „überspringen“
	g.filch.input_dir = Vector3.ZERO
	var kam := Camera3D.new()
	kam.fov = 58.0
	kam.near = 0.05
	kam.far = 200.0
	add_child(kam)
	kam.look_at_from_position(M0 + Vector3(-0.6, F + 3.5, -0.4), M0 + BLATT + Vector3(-0.25, 0, 0))
	kam.current = true
	var s = g.settings
	var ok := false
	while not ok:
		g.ui.set_objective(T_STELL % [s.name_von("move_l"), s.name_von("move_r"), s.name_von("interact")])
		await g.get_tree().process_frame
		await g.get_tree().process_frame
		var auto := 0.0
		while true:
			await g.get_tree().process_frame
			if g.state == "pause":
				continue
			if g.state != "play":
				stellt = false
				return
			var dt := get_process_delta_time()
			var x := clampf(Input.get_axis("move_l", "move_r") + Input.get_axis("ui_left", "ui_right"), -1.0, 1.0)
			if g.dev_mode != "":
				x = signf(wrapf(ZIEL_MIN - minuten, -360.0, 360.0)) * 3.0
			auto = minf(1.0, auto + dt * 0.5) if absf(x) > 0.1 else 0.0        # je länger gedrückt, desto schneller
			minuten = fposmod(minuten + x * dt * lerpf(14.0, 150.0, auto * auto), 720.0)
			_zeigen()
			if absf(x) > 0.1 and int(minuten) % 5 == 0 and randf() < 0.3:
				g.audio.play("tack", -20.0, 1.7)
			if Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("jump") or (g.dev_mode != "" and absf(wrapf(ZIEL_MIN - minuten, -360.0, 360.0)) < 9.0):
				break
		var ab := absf(wrapf(ZIEL_MIN - minuten, -360.0, 360.0))
		if ab <= 7.0 or g.dev_mode != "":
			ok = true
			minuten = ZIEL_MIN
			_zeigen()
		elif absf(wrapf(720.0 - ZIEL_MIN - minuten, -360.0, 360.0)) <= 12.0:
			g.audio.play("fail", -8.0)
			await g.ui.say([["filch", "Vier Uhr. Fertig."], ["norris", "Mrau?"], ["filch", "Was heißt „von hinten“? … Oh. OH. Jetzt ist es draußen ACHT. Und ZWEI Klassen rennen zum Frühstück."]])
		else:
			g.audio.play("fail", -8.0)
			await g.ui.say([["filch", "Nein. Das sieht nur aus wie eine Uhrzeit."]])
	g.ui.set_objective("")
	g.audio.play("clank", -4.0, 0.9)
	g.camera.current = true
	kam.queue_free()
	g.control_lock = false
	await _schluss()

func _schluss() -> void:
	var c: int = await g.choose("Die Uhr läuft. Wie genau soll sie gehen?", ["Auf die Sekunde genau. Ordnung ist Ordnung.", "Fünf Minuten vor. Dann sind sie ALLE zu spät.", "Elf Minuten nach. Wie immer. Sie haben sich dran gewöhnt."],
		"Vierhundert Kinder und ein ganzes Kollegium richten sich ab jetzt nach dir.", false)
	var a: int = [0, 5, -11][clampi(c, 0, 2)]
	minuten = ZIEL_MIN + a
	_zeigen()
	g.ruf.wege["uhr"] = 1
	g.ruf.wege["uhr_art"] = a
	g.control_lock = true
	g.cine_begin()
	g.cine_shot(M0 + Vector3(-2.2, F + 1.2, 1.6), M0 + Vector3(0.6, F + 6.4, -1.5), 66.0)
	g.place_actor(g.filch, M0 + Vector3(0.2, F + 0.05, -1.3), 0.4)
	g.place_actor(g.cat, M0 + Vector3(-0.9, F + 0.05, -1.0), 0.4)
	await g.cine_wait(0.8)
	_fleder_auf()
	for i in 4:
		_laeuten(0)
		await g.cine_wait(1.35)
	await g.cine_wait(0.8)
	g.cine_end()
	match a:
		0: await g.say([["filch", "VIER UHR! AUF DIE MINUTE!"], ["norris", "Mrau."], ["filch", "WAS?"], ["norris", "Mrau!"], ["filch", "WAS SAGST DU? ICH HÖR NUR GLOCKEN!"], ["erzaehler", "Zum ersten Mal seit zwanzig Jahren war in Hogwarts jemand pünktlich. Es war Snape. Er war es schon immer."]])
		5: await g.say([["filch", "FÜNF MINUTEN VOR! AB HEUTE SIND SIE ALLE ZU SPÄT! ALLE!"], ["norris", "Mrau."], ["filch", "WAS? ICH HÖR NUR GLOCKEN!"], ["erzaehler", "Am nächsten Morgen gab es vierundsechzig Strafarbeiten. Eine davon bekam Professor Trelawney."]])
		_: await g.say([["filch", "ELF MINUTEN NACH! WIE FRÜHER!"], ["norris", "Mrau."], ["filch", "WAS? ICH HÖR NUR GLOCKEN!"], ["erzaehler", "Und die Kinder riefen: „Die UHR, Mr. Filch!“ Zum ersten Mal klang es fast wie ein Dankeschön."]])
	match a:
		0: g.add_ansehen(4.0, "Die Turmuhr geht auf die Sekunde")
		5:
			g.add_ansehen(2.0, "Die Turmuhr geht. Ein bisschen zu gut")
			g.ruf.nudge("schueler", -3.0)
		_:
			g.add_ansehen(2.0, "Die Turmuhr läuft wieder")
			g.ruf.nudge("schueler", 4.0)
	g.add_sickel(18 if a != 5 else 22, "Turmuhr repariert")
	g.ruf.add_rescue(4, "Mrs. Norris hat die Turmuhr gerettet")
	g.erfolge.gib("uhr")
	g.day_done["uhr"] = 1
	stellt = false
	spawn()
	g.autosave()

func _aufgezogen() -> void:
	g.day_done["uhr"] = 1
	g.audio.play("clank", -6.0, 0.8)
	g.bubble(g.filch, ["Aufgezogen. Die Zeit läuft. Meine auch.", "Noch ein Tag. Bitte sehr.", "Dreimal rum, wie jeden Morgen. Wenn ich das vergesse, ist IMMER vier Uhr."].pick_random(), 3.0, 2.25)
	g.add_sickel(4, "Turmuhr aufgezogen")
	var tw := create_tween()
	tw.tween_property(gewicht, "position:y", M0.y + TROMMEL.y + 1.6, 60.0)
	g.autosave()

# ---------------- Glocken und Fledermäuse ----------------
func _laeuten(i: int) -> void:
	schwung[i] = 1.0
	var hier: bool = an.zone_of(g.active.global_position) == "uhr"
	g.audio.play("glocke", -3.0 if hier else -21.0, [1.0, 1.5, 1.9][i])
	if hier and g.active.global_position.y > Y0 + F - 1.0:
		g.cam_shake = maxf(g.cam_shake, 0.35)

func _fleder_auf() -> void:
	if _fm == null:
		_fm = ShaderMaterial.new()
		_fm.shader = load("res://shaders/falter.gdshader")
		_fm.set_shader_parameter("knick", 1.0)
	for i in 14:
		var n := HdProps.make("Fledermaus", M0 + Vector3(randf_range(-4, 4), F + 8.0, randf_range(-3, 0)), randf() * TAU, { "scale": randf_range(1.2, 1.7) })
		n.material_override = _fm
		add_child(n)
		fleder.append({ "n": n, "ph": randf() * TAU, "w": randf_range(1.4, 2.4) * (1 if i % 2 else -1), "r": randf_range(2.0, 5.2), "h": randf_range(3.0, 8.2), "bis": t + randf_range(7.0, 12.0) })

func _flattern(dt: float) -> void:
	for f in fleder.duplicate():
		var n: Node3D = f.n
		var a: float = t * f.w + f.ph
		var z := M0 + Vector3(cos(a) * f.r, F + f.h + 0.9 * sin(t * 2.1 + f.ph), sin(a * 1.2) * f.r * 0.8 - 0.6)
		if t > f.bis:
			z = M0 + Vector3(0, F + 10.6, -1.5)
		var alt := n.position
		n.position = n.position.lerp(z, 1.0 - exp(-2.6 * dt))
		var v := n.position - alt
		if v.length() > 0.001:
			n.rotation.y = lerp_angle(n.rotation.y, atan2(v.x, v.z), 1.0 - exp(-7.0 * dt))
		(n as GeometryInstance3D).set_instance_shader_parameter("schlag", 0.15 + 0.85 * sin(t * 24.0 + f.ph * 7.0))
		if t > f.bis + 2.5:
			n.queue_free()
			fleder.erase(f)

# ---------------- Alles zusammen ----------------
func _process(dt: float) -> void:
	if g == null or glas == null or g.state != "play":
		return
	t += dt
	var hier: bool = an.zone_of(g.active.global_position) == "uhr"
	if laeuft and not stellt:
		minuten = fposmod(minuten + dt / 6.0, 720.0)     # zehnmal so schnell wie draußen, sonst sieht man nichts
		schlag_t -= dt
		if schlag_t <= 0.0:                              # ab und zu schlägt es, im ganzen Schloss leise zu hören
			schlag_t = randf_range(260.0, 420.0)
			if g.frei() and g.active.global_position.y > -200.0:
				_schlagen()
	if not hier:
		return
	if not begruesst and da() and not fertig() and g.active == g.filch and g.frei() and not g.ui.dialog_active and not g.control_lock and g.filch.global_position.y < Y0 + 1.0:
		_begruessung()
	# Pendel: schwingt entlang z, in der Ebene x = 0
	var p := TAU * t / PERIODE
	pend_w = AUSSCHLAG * sin(p)
	pend.rotation.x = -pend_w
	var links := cos(p) > 0.0
	if links != _links:                                # Umkehrpunkt: die Hemmung lässt einen Zahn weiter
		_links = links
		g.audio.play("tack", -9.0 if g.active.global_position.y > Y0 + F - 2.0 else -17.0, 1.0 if links else 0.86)
		if laeuft:
			tempo = 1.0
	if laeuft:
		tempo = maxf(0.0, tempo - dt * 1.1)
		gang += dt * (0.05 + 0.62 * tempo)
		_raeder_drehen()
	_zeigen()
	_rollen(dt)
	_flattern(dt)
	for i in 3:
		schwung[i] = maxf(0.0, schwung[i] - dt * 0.35)
		(glocken[i] as Node3D).rotation.x = 0.16 * schwung[i] * sin(t * (4.2 + i * 1.3))
	hammer[0].rotation.z = 0.42 - 0.36 * clampf((schwung[0] - 0.9) * 10.0, 0.0, 1.0)
	bums = maxf(0.0, bums - dt)
	if bums <= 0.0 and not g.control_lock and not g.ui.dialog_active:
		_pendel_trifft()

func _schlagen() -> void:
	var n := clampi(int(minuten / 60.0) % 12, 1, 4)
	for i in n:
		_laeuten(0)
		await g.wait(1.5)

# Unten trifft die Linse jeden, der aufrecht steht; oben auf der Brücke die Stange
func _pendel_trifft() -> void:
	var a: Actor = g.active
	var q: Vector3 = a.global_position - M0
	if absf(q.x) > 0.9 or q.y > F - 1.0:
		return
	var kopf: float = q.y + (0.45 if a == g.cat else (1.15 if a.sneaking else 1.82))
	if q.y < 1.0:
		var linse := DREH + Vector3(0, -cos(pend_w), sin(pend_w)) * 11.6 * PENDEL_K
		if absf(q.x) < 0.45 and absf(q.z - linse.z) < 0.66 and kopf > linse.y - 0.55:
			_bong(a, "BONG. … Vier Uhr? Schon?")
	elif q.y > 9.5 and q.y < 11.5:
		var z := DREH.z + tan(pend_w) * (DREH.y - q.y - 1.0)
		if absf(q.x) < 0.42 and absf(q.z - z) < 0.36:
			_bong(a, "AU! Es stand doch DRAN! „Erst gucken!“")

func _bong(a: Actor, s: String) -> void:
	bums = 1.6
	g.audio.play("glocke", -12.0, 2.2)
	g.audio.play("clank", -4.0, 0.7)
	if a == g.filch:
		g.hurt(7.0, "Pendel")
		g.bubble(g.filch, s, 2.6, 2.25)
	else:
		g.bubble(g.cat, "MRAU!", 1.6, 0.9)
	var weg := Vector3(signf(a.global_position.x - M0.x) if absf(a.global_position.x - M0.x) > 0.02 else -1.0, 0, 0)
	for i in 14:
		if not is_instance_valid(a):
			return
		a.move_and_collide(weg * 5.5 * (1.0 - i / 14.0) * g.get_process_delta_time())
		await g.get_tree().process_frame
