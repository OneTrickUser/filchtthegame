# Rennen gegen Hagrid: das wilde Auto gegen Sirius Blacks Motorrad, zwei Runden durch zwölf Kürbistore über die Ländereien.
class_name Rennen
extends Node3D

const TORE := [Vector2(14, 44), Vector2(2, 78), Vector2(-6, 107), Vector2(-36, 92), Vector2(-52, 60), Vector2(-46, 12), Vector2(-20, -14), Vector2(28, -9), Vector2(70, 2), Vector2(74, 44), Vector2(40, 28), Vector2(-8, 12)]
const RUNDEN := 2
const BREIT := 4.2
const MASS := 1.25                 # Hagrid braucht ein größeres Motorrad als andere Leute
const VORNE := ["Hab dich! HA! Das is' Sirius' Maschine, die kann FLIEGEN!", "Schau in'n Rückspiegel! Ach ne, du hast ja nur einen!", "Riecht's bei dir auch nach Kürbis?"]
const HINTEN := ["He! HE! Das is' doch ein FORD!", "Hast du das Ding FRISIERT, Argus?!", "Warte! Fang is' mir ins Gras gesprungen!"]

var g
var w: Wagen
var maschine: Node3D
var leib: Node3D
var raeder: Array = []
var hagrid: Npc
var motor: AudioStreamPlayer3D
var tore: Array = []               # [Vector3 Mitte, Winkel, Node3D, Lichter]
var linie := PackedVector2Array()  # Hagrids Fahrlinie, alle 0,5 m ein Punkt
var bei := PackedInt32Array()      # welcher Punkt der Linie gehört zu welchem Tor
var hs := 0.0                      # Hagrids Strecke in Metern
var hv := 0.0
var hyaw := 0.0
var hlean := 0.0
var hrad := 0.0
var nr := 0                        # nächstes Tor des Spielers (fortlaufend)
var zeit := 0.0
var start := 3.2
var spruch := 6.0
var vorn := true
var fertig := false
var gewonnen := false
var zahl: Label
var _nr_h := 0

func setup(game, wagen: Wagen) -> void:
	g = game
	w = wagen
	name = "Rennen"
	w.add_child(self)
	_tore()
	_linie()
	_maschine()
	zahl = g.ui.lbl(120, Color(1.0, 0.86, 0.5), g.ui.font_b)
	g.ui.outline(zahl, 12)
	g.ui.place(zahl, Control.PRESET_CENTER_TOP, -400, 190, 400, 340)
	zahl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	g.ui.add_child(zahl)
	# Aufstellung nebeneinander vor dem ersten Tor
	var a := linie[0]
	var d := (linie[8] - linie[0]).normalized()
	hyaw = atan2(d.x, d.y)
	w._stelle(Vector3(a.x + d.y * 1.6, 0, a.y - d.x * 1.6), hyaw)
	_hagrid(0.0)
	_leuchten()

func _tore() -> void:
	for i in TORE.size():
		var q := w._halt(Vector3(TORE[i].x, 0, TORE[i].y))
		var vor: Vector2 = TORE[posmod(i - 1, TORE.size())]
		var nach: Vector2 = TORE[(i + 1) % TORE.size()]
		var d: Vector2 = ((TORE[i] - vor).normalized() + (nach - TORE[i]).normalized()).normalized()
		var n := Node3D.new()
		add_child(n)
		var yaw := atan2(d.x, d.y)
		n.global_position = Vector3(q.x, w._boden(q.x, q.z), q.z)
		var lichter := []
		for s in [-1.0, 1.0]:
			var o: Vector3 = Vector3(cos(yaw), 0, -sin(yaw)) * s * BREIT
			o.y = w._boden(q.x + o.x, q.z + o.z) - n.global_position.y
			n.add_child(HdProps.make("Kuerbislaterne", o, yaw + PI, { "scale": 2.0 }))
			var sl := w._saeule()
			sl.position += o
			n.add_child(sl)
			lichter.append(sl)
		tore.append([Vector3(q.x, 0, q.z), yaw, n, lichter])

func _leuchten() -> void:
	for i in tore.size():
		for l in tore[i][3]:
			l.visible = i == nr % tore.size() and nr < tore.size() * RUNDEN
			l.scale = Vector3(1.3, 1.6, 1.3)
	if nr < tore.size() * RUNDEN:
		var q: Vector3 = tore[nr % tore.size()][0]
		w._marke(Vector3(q.x, w._boden(q.x, q.z), q.z), 4.2)

# Weg von Tor zu Tor auf dem Erreichbarkeitsraster, danach geglättet
func _linie() -> void:
	var as_ := AStarGrid2D.new()
	as_.region = Rect2i(-32, -18, 136, 80)
	as_.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	as_.update()
	as_.fill_solid_region(as_.region, true)
	for c: Vector2i in w.erreichbar:
		if as_.region.has_point(c):
			as_.set_point_solid(c, false)
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if not w.erreichbar.has(c + d):
					as_.set_point_weight_scale(c, 6.0)         # Abstand zu Hindernissen
	var roh: Array[Vector2] = []
	var anker: Array[int] = []
	for i in tore.size() + 1:
		var a: Vector3 = tore[posmod(i - 1, tore.size())][0]
		var b: Vector3 = tore[i % tore.size()][0]
		if i == tore.size():
			break
		var pf := as_.get_id_path(_feld(a), _feld(b))
		for k in range(0, pf.size() - 1, 2):
			roh.append(Vector2(pf[k]) * Wagen.FELD)
		anker.append(roh.size())
		roh.append(Vector2(b.x, b.z))
	# glätten (geschlossene Runde), Tore bleiben fest
	for lauf in 14:
		var neu := roh.duplicate()
		for k in roh.size():
			if k in anker:
				continue
			var m: Vector2 = (roh[posmod(k - 1, roh.size())] + roh[(k + 1) % roh.size()]) * 0.5
			var q := roh[k].lerp(m, 0.6)
			if not w._zu(q.x, q.y, 1.0):
				neu[k] = q
		roh = neu
	var dicht := PackedVector2Array()
	var beginn := anker[tore.size() - 1]                    # Start am letzten Tor
	bei.resize(tore.size())
	for j in roh.size():
		var k := (beginn + j) % roh.size()
		var p0 := roh[posmod(k - 1, roh.size())]
		var p1 := roh[k]
		var p2 := roh[(k + 1) % roh.size()]
		var p3 := roh[(k + 2) % roh.size()]
		var t := anker.find(k)
		if t >= 0:
			bei[t] = dicht.size()
		for s in 8:
			dicht.append(p1.cubic_interpolate(p2, p0, p3, s / 8.0))
	# auf gleiche Abstände bringen
	linie = PackedVector2Array([dicht[0]])
	var idx := PackedInt32Array()
	idx.resize(tore.size())
	var rest := 0.0
	for k in dicht.size():
		for t in tore.size():
			if bei[t] == k:
				idx[t] = linie.size() - 1
		var a := dicht[k]
		var b := dicht[(k + 1) % dicht.size()]
		var l := a.distance_to(b)
		var s := 0.5 - rest
		while s <= l:
			linie.append(a.lerp(b, s / l))
			s += 0.5
		rest = l - (s - 0.5)
	bei = idx
	bei[tore.size() - 1] = linie.size() - 1

func _feld(q: Vector3) -> Vector2i:
	var c := Vector2i(roundi(q.x / Wagen.FELD), roundi(q.z / Wagen.FELD))
	for r in 4:
		for x in range(-r, r + 1):
			for y in range(-r, r + 1):
				if w.erreichbar.has(c + Vector2i(x, y)):
					return c + Vector2i(x, y)
	return c

func _maschine() -> void:
	maschine = Node3D.new()
	add_child(maschine)
	leib = Node3D.new()
	maschine.add_child(leib)
	leib.scale = Vector3.ONE * MASS
	leib.add_child(HdProps.make("Motorrad", Vector3.ZERO, 0.0))
	for e in [["Motorrad_Vorn", 0.86], ["Motorrad_Hinten", -0.80]]:
		var r := HdProps.make(e[0], Vector3(0, 0.37, e[1]), 0.0)
		leib.add_child(r)
		raeder.append(r)
	var l := HdProps.make("Auto_Lampe", Vector3(0, 0.92, 0.69), 0.0)
	leib.add_child(l)
	motor = AudioStreamPlayer3D.new()
	motor.stream = load("res://audio/motor.wav")
	motor.bus = "Effekte"
	motor.unit_size = 7.0
	motor.max_distance = 60.0
	motor.volume_db = -7.0
	motor.finished.connect(motor.play)
	maschine.add_child(motor)
	motor.play()
	hagrid = g.make_npc("g_hagrid", Vector3.ZERO, 0.0, "teacher")
	hagrid.set_solid(false)
	hagrid.set_process(false)
	hagrid.set_map("Hagrid", true)
	var rig = hagrid.rig
	rig.sit = 1.0
	rig.seat_h = 1.06
	rig.carrying = true

func _exit_tree() -> void:
	if is_instance_valid(hagrid):
		hagrid.queue_free()
	if is_instance_valid(zahl):
		zahl.queue_free()

# ---------------- Ablauf ----------------
func laenge() -> float:
	return linie.size() * 0.5

# Strecke des Spielers: letztes Tor plus Anteil bis zum nächsten
func strecke() -> float:
	var n := tore.size()
	var ziel: Vector3 = tore[nr % n][0]
	var s0 := float(bei[posmod(nr - 1, n)]) * 0.5 if nr % n != 0 else 0.0
	var s1 := float(bei[nr % n]) * 0.5
	var von: Vector3 = tore[posmod(nr - 1, n)][0]
	var d := Vector2(ziel.x - w.p.x, ziel.z - w.p.z).length() / maxf(1.0, Vector2(ziel.x - von.x, ziel.z - von.z).length())
	return float(nr / n) * laenge() + lerpf(s1, s0, clampf(d, 0.0, 1.0))

func gang(dt: float) -> bool:              # true = Auto darf fahren
	if start > 0.0:
		var alt := ceili(start)
		start -= dt
		zahl.text = str(ceili(start)) if start > 0.0 else "LOS!"
		if ceili(start) != alt:
			g.audio.play("click" if start > 0.0 else "hupe", -4.0, 1.0)
		_hagrid(dt)
		return false
	zeit += dt
	if zeit > 1.0:
		zahl.text = ""
	# Tor des Spielers
	var t: Array = tore[nr % tore.size()]
	var l := Vector2(w.p.x - t[0].x, w.p.z - t[0].z)
	if l.length() < BREIT + 1.6:
		nr += 1
		g.audio.play("pickup", -4.0, 0.9 + 0.02 * nr)
		if nr >= tore.size() * RUNDEN:
			_ziel(hs < laenge() * RUNDEN)
			return false
		if nr % tore.size() == 0:
			g.ui.toast("Letzte Runde!", 2.0)
		_leuchten()
	# Hagrid: sein Tempo hängt an Kurven, an früheren Niederlagen und ein wenig am Abstand
	var siege := int(w.buch().get("siege", 0))
	var ab := hs - strecke()
	var i := int(hs * 2.0) % linie.size()
	var r1 := linie[(i + 6) % linie.size()] - linie[i]
	var r2 := linie[(i + 26) % linie.size()] - linie[(i + 20) % linie.size()]
	var kurve := absf(wrapf(atan2(r1.x, r1.y) - atan2(r2.x, r2.y), -PI, PI))
	var soll := (12.1 + 0.5 * mini(siege, 6)) * clampf(1.12 - 0.34 * kurve, 0.55, 1.08) * clampf(1.0 - ab * 0.006, 0.80, 1.16)
	hv = move_toward(hv, soll, dt * 6.0)
	hs += hv * dt
	if hs >= laenge() * RUNDEN and not fertig:
		_ziel(false)
		return false
	_hagrid(dt)
	_stossen()
	spruch -= dt
	if spruch <= 0.0 and Vector2(maschine.global_position.x - w.p.x, maschine.global_position.z - w.p.z).length() < 26.0:
		spruch = 11.0
		var li: Array = VORNE if ab > 0.0 else HINTEN
		_nr_h += 1
		g.ui.subtitle("Hagrid", li[_nr_h % li.size()], 3.4)
	var platz := "ERSTER" if ab < 0.0 else "Zweiter"
	g.ui.set_objective("[b]Rennen[/b]   Runde %d von %d · Tor %d von %d\nPlatz: [b]%s[/b] (%s%d m)\nZeit: [b]%d:%04.1f[/b]" % [mini(nr / tore.size() + 1, RUNDEN), RUNDEN, nr % tore.size() + 1, tore.size(), platz, "+" if ab < 0.0 else "−", int(absf(ab)), int(zeit) / 60, fmod(zeit, 60.0)])
	return true

func _ziel(sieg: bool) -> void:
	fertig = true
	gewonnen = sieg
	zahl.text = "GEWONNEN!" if sieg else "Zweiter."
	g.audio.play("success" if sieg else "fail", -3.0)
	g.audio.play("hupe", -4.0, 1.1)

func _hagrid(dt: float) -> void:
	var n := linie.size()
	var f := hs * 2.0
	var i := int(f) % n
	var q := linie[i].lerp(linie[(i + 1) % n], f - floorf(f))
	var d := linie[(i + 5) % n] - linie[i]
	var soll := atan2(d.x, d.y)
	var alt := hyaw
	hyaw = lerp_angle(hyaw, soll, 1.0 - exp(-9.0 * maxf(dt, 0.001))) if dt > 0.0 else soll
	var dreh := wrapf(hyaw - alt, -PI, PI) / maxf(dt, 0.001)
	hlean = lerpf(hlean, clampf(-dreh * hv * 0.045, -0.55, 0.55), 1.0 - exp(-5.0 * dt))
	hrad += hv * dt / (0.37 * MASS)
	var s := Vector2(d.y, -d.x).normalized() * -1.6            # Hagrid hält sich links von der Linie
	if dt > 0.0 and w._zu(q.x + s.x, q.y + s.y, 0.6):
		s = Vector2.ZERO
	seit = seit.lerp(s, 1.0 - exp(-3.0 * dt)) if dt > 0.0 else s
	q += seit
	var v := Vector2(sin(hyaw), cos(hyaw))
	var ha := w._boden(q.x + v.x * 1.05, q.y + v.y * 1.05)
	var hb := w._boden(q.x - v.x * 1.0, q.y - v.y * 1.0)
	maschine.global_position = Vector3(q.x, (ha + hb) * 0.5, q.y)
	maschine.rotation = Vector3(-atan2(ha - hb, 2.05), hyaw, 0.0)
	leib.rotation = Vector3(0, 0, hlean)
	for r in raeder:
		r.rotation.x = wrapf(hrad, -PI, PI)
	motor.pitch_scale = 0.5 + hv * 0.045
	var b := leib.global_transform.orthonormalized()
	hagrid.global_position = b * Vector3(0, 0, -0.50 * MASS)
	hagrid.t += dt
	hagrid.rig.sit = 1.0
	hagrid.rig.animate(0.0, dt, hagrid.t)
	hagrid.model.global_basis = b.basis

var seit := Vector2.ZERO

func _stossen() -> void:                    # Blech gegen Chrom: beide weichen aus
	var d := Vector2(w.p.x - maschine.global_position.x, w.p.z - maschine.global_position.z)
	var l := d.length()
	if l < 2.1 and l > 0.01:
		var n := d / l
		var q := w.p + Vector3(n.x, 0, n.y) * (2.1 - l)
		if w._stoert(q, w.yaw) < 0:
			w.p = q
		w.v *= 0.985
		hv *= 0.97
		if w.stoss_cd <= 0.0:
			w.stoss_cd = 1.2
			g.audio.play("clank", -8.0, 0.8)
			g.cam_shake = maxf(g.cam_shake, 0.15)
