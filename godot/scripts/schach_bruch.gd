# Zauberschach, Hausmeister-Ausgabe: Filchs Figuren schlagen nicht selbst (sie gehorchen nur Zauberern), also schlägt ER, mit dem
# Vorschlaghammer. Alles, was kaputtgeht, liegt neben dem Brett und muss mit dem Hufeisenmagneten wieder zusammengesetzt werden.
class_name SchachBruch
extends Node3D

const TEILE := { 1: [0.0, 0.30, 0.74, 1.17], 2: [0.0, 0.30, 0.80, 1.62], 3: [0.0, 0.42, 0.98, 1.75], 4: [0.0, 0.44, 0.86, 1.20], 5: [0.0, 0.50, 1.10, 1.82], 6: [0.0, 0.56, 1.12, 2.12] }      # Schnitthöhen wie in tools/build_schach.py
const DICK := { 1: 0.20, 2: 0.24, 3: 0.19, 4: 0.27, 5: 0.22, 6: 0.24 }
const WAS := ["", "Bauern", "Pferd", "Läufer", "Turm", "Dame", "König"]
const PLATZ := Vector3(-4.2, 0, 8.3)
const AUA := ["Au! DANEBEN!", "Das war mein KNIE!", "Er übt noch, was?", "KLONK macht man nicht!", "Beim zweiten Mal bitte RICHTIG."]
const VOLL := ["VOLLTREFFER!", "SAUBER ZERLEGT!", "WIE EINE KACHEL!", "GANZ OHNE ZAUBERSTAB!"]

var s                              # Schach
var g
var haufen: Array = []             # { f, n } alles, was kaputt neben dem Brett liegt
var volltreffer := 0
var geflickt := 0                  # in dieser Partie schon wieder aufgestellt
var hammer: MeshInstance3D
var hieb := 0.0                    # 0 ausgeholt, 1 Treffer
var _taste := false                # E, Leertaste, Enter oder Klick
var wartet := false
var spielt := false                # Magnetspiel läuft
var abbruch := false
var auto := false                  # Test
var _maus := false

func _init(schach) -> void:
	s = schach
	g = s.g
	process_priority = 60
	name = "Bruch"

func seite(f: int) -> Dictionary:
	return { "Schach": HdProps.material("Schach" if f > 0 else "Schach_Schwarz"), "Schach_Bruch": HdProps.material("Schach_Bruch" if f > 0 else "Schach_Bruch_S") }

func mitte(f: int, i: int) -> float:
	var h: Array = TEILE[absi(f)]
	return (float(h[i]) + float(h[i + 1])) / 2.0

func teil(f: int, i: int) -> MeshInstance3D:
	return HdProps.make("%s_T%d" % [Schach.NAMEN[absi(f)], i], Vector3.ZERO, PI if f > 0 else 0.0, { "mat": seite(f) })

# geflickte Figur: die Stücke sitzen so schief, wie man sie abgesetzt hat
func ganz(f: int, versatz: Array) -> Node3D:
	var n := Node3D.new()
	for i in 3:
		var t := teil(f, i)
		n.add_child(t)
		var v: Vector3 = versatz[i]
		t.position = Vector3(v.x, mitte(f, i), v.z)
		t.rotation.y += v.x * 1.5
	return n

# ---------------- Zerbrechen ----------------
func zerbrich(f: int, p: Vector3, vom: Vector3, versatz: Array = []) -> void:
	var n := Node3D.new()
	s.brett.add_child(n)
	var nr := haufen.filter(func(e): return signi(e.f) == signi(f)).size()
	haufen.append({ "f": f, "n": n })
	var x := -signf(f) * (Schach.Q * 4 + 1.15)
	var ziel := Vector3(x, 0, 4.7 - nr * 0.67) if f > 0 else Vector3(x, 0, -4.7 + nr * 0.67)
	for i in 3:
		var t := teil(f, i)
		n.add_child(t)
		var v: Vector3 = versatz[i] if versatz.size() == 3 else Vector3.ZERO
		var a := p + Vector3(v.x, mitte(f, i), v.z)
		t.position = a
		var liegt: float = float(DICK[absi(f)]) * 0.92
		var w := vom.rotated(Vector3.UP, s.rng.randf_range(-0.8, 0.8)) * (0.25 + 0.45 * i)
		var zi := Vector3(p.x + w.x, Schach.TOP + (mitte(f, 0) if i == 0 else liegt), p.z + w.z)
		var hoch := 0.12 + 0.30 * i
		var r0 := t.rotation
		var r1 := Vector3(0.0 if i == 0 else PI / 2, r0.y + s.rng.randf_range(-1.6, 1.6), 0.0 if i == 0 else s.rng.randf_range(-0.4, 0.4))
		var tw := t.create_tween()
		tw.tween_method(func(k: float):
			t.position = a.lerp(zi, k) + Vector3.UP * 4.0 * hoch * k * (1.0 - k)
			t.rotation = r0.lerp(r1 + Vector3(TAU if i == 2 else 0.0, 0, 0), k), 0.0, 1.0, 0.38 + 0.12 * i)
		tw.tween_interval(0.9 + i * 0.12)
		var ab := ziel + (Vector3.ZERO if i == 0 else Vector3(0.16 * (1.5 - i) * 2.0, 0, 0.24 * (1.5 - i)))
		ab.y = mitte(f, 0) if i == 0 else liegt + (float(TEILE[absi(f)][1]) if i == 2 else 0.0)
		tw.tween_property(t, "position", ab, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)

func leeren() -> void:
	for e in haufen:
		if is_instance_valid(e.n):
			e.n.queue_free()
	haufen.clear()

func neue_partie() -> void:
	leeren()
	volltreffer = 0
	geflickt = 0

func vorrat() -> int:              # so oft darf er in dieser Partie noch flicken
	return 1 + volltreffer / 3 - geflickt

# ---------------- Der Hammer ----------------
func _process(_dt: float) -> void:
	if hammer == null or not hammer.visible:
		return
	var a: Actor = g.filch
	var w := deg_to_rad(lerpf(98.0, -24.0, hieb))
	var b := w + deg_to_rad(lerpf(58.0, 10.0, hieb))
	var d := Vector3(0, sin(w), cos(w))
	var h := Vector3(0, sin(b), cos(b))
	var p := Vector3(0, 1.27, 0.14)
	var li := p + d * 0.40 + Vector3(0.04, 0, 0)
	var re := li + h * 0.26 + Vector3(-0.08, 0, 0)
	a.rig.dirig_l = li
	a.rig.dirig_r = re
	a.rig.hieb_lean = lerpf(-0.10, 0.30, hieb)
	var bs := a.model.global_basis.orthonormalized()
	hammer.global_transform = Transform3D(Basis(bs * Vector3.RIGHT, bs * h, bs * Vector3(0, -h.z, h.y)), a.model.global_transform * (li - h * 0.10 + Vector3(-0.04, 0, 0)))

func taste() -> bool:
	var t := _taste
	_taste = false
	return t

func _input(e: InputEvent) -> void:
	if not (wartet or spielt) or g.state != "play":
		return
	if e is InputEventMouseMotion:
		_maus = true
		return
	if e.is_echo() or not e.is_pressed():
		return
	if e.is_action("interact") or e.is_action("jump") or e.is_action("ui_accept") or (e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
		_taste = true
		get_viewport().set_input_as_handled()

func _bild() -> float:
	await g.get_tree().process_frame
	return minf(g.get_process_delta_time(), 0.05) if g.state == "play" else 0.0

func _fahren(auf: float, sek: float) -> void:
	var a := hieb
	var k := 0.0
	while k < 1.0:
		k = minf(1.0, k + await _bild() / sek)
		hieb = lerpf(a, auf, k * k if auf > a else smoothstep(0.0, 1.0, k))

# Filch stellt sich neben das Opfer und haut zu. Volltreffer: ein Schlag. Sonst: KLONK, und noch einmal.
func schlag(q: int, n: Node3D) -> void:
	var a: Actor = g.filch
	var o: Node3D = s.fig[q]
	var p := o.position
	var best := Vector3.BACK
	var wert := 1e9
	for i in 8:
		var d := Vector3(sin(i * PI / 4), 0, cos(i * PI / 4))
		var w := -d.z * 0.3
		for k in s.fig.values() + [n]:
			if k != o and is_instance_valid(k):
				w += maxf(0.0, 0.85 - (k as Node3D).position.distance_to(p + d * 1.42)) * 4.0 + maxf(0.0, 0.5 - (k as Node3D).position.distance_to(p + d * 0.8)) * 4.0
		if w < wert:
			wert = w
			best = d
	g.place_actor(a, s.M0 + p + best * 1.42 + Vector3(0, 0.02, 0), atan2(-best.x, -best.z))
	if hammer == null:
		hammer = HdProps.make("Vorschlaghammer", Vector3.ZERO)
		add_child(hammer)
	hieb = 0.35
	a.rig.dirigent = true
	a.rig.zweihand = true
	hammer.visible = true
	# Kamera von der Seite, auf der weniger im Weg steht
	var quer := Vector3(best.z, 0, -best.x)
	var weg: Array = []
	var kam := Vector3.ZERO
	var best_w := 1e9
	for v in [1.0, -1.0]:
		var c: Vector3 = p + quer * 3.1 * v + best * 1.5
		var l := _im_weg(c, p + best * 0.7, [o, n])
		var w := l.size() + 6.0 * maxf(0.0, 0.6 - _abstand(n.position, c, p + Vector3.ZERO))      # die eigene Figur soll nicht davorstehen
		if w < best_w:
			best_w = w
			kam = c
			weg = l
	for k in weg + s.fig.values().filter(func(k): return k != o and is_instance_valid(k) and k.position.distance_to(p + best * 1.42) < 0.62):
		(k as Node3D).visible = false
	g.cine_shot(s.M0 + kam + Vector3(0, 1.75, 0), s.M0 + p + best * 0.62 + Vector3(0, 0.95, 0), 44.0)
	s.kam = 0.0
	await _fahren(0.0, 0.28)
	var voll: bool = await _balken()
	g.audio.play("whoosh", -6.0, 0.8)
	await _fahren(1.0, 0.13)
	if not voll:
		g.audio.play("clank", 0.0, 0.7)
		s._sagt(AUA.pick_random(), "koenig" if absi(o.get_meta("f")) == 6 else "stein")
		var tw := o.create_tween()
		for i in 5:
			tw.tween_property(o, "rotation:z", 0.09 * (1.0 if i % 2 == 0 else -1.0) * (1.0 - i * 0.2), 0.05)
		tw.tween_property(o, "rotation:z", 0.0, 0.05)
		await _fahren(0.0, 0.45)
		g.audio.play("whoosh", -6.0, 0.75)
		await _fahren(1.0, 0.14)
	else:
		volltreffer += 1
		var alt := vorrat()
		g.ui.toast(VOLL.pick_random() + ("  Der Schwung reicht für einmal Flicken extra." if volltreffer % 3 == 0 and alt > 0 else ""), 1.5)
	s._zerlegen(q, 1, -best)
	await _ruck(0.05 if voll else 0.03)
	await s._warte(0.45)
	for k in s.fig.values():
		if is_instance_valid(k):
			(k as Node3D).visible = true
	hammer.visible = false
	a.rig.dirigent = false
	a.rig.zweihand = false
	a.rig.hieb_lean = 0.0
	g.place_actor(a, s.M0 + Schach.STAND, PI)

func _im_weg(von: Vector3, nach: Vector3, ohne: Array) -> Array:
	var l: Array = []
	for k in s.fig.values():
		if is_instance_valid(k) and not k in ohne and (_abstand(k.position, von, nach) < 0.62 or (k.position * Vector3(1, 0, 1)).distance_to(von * Vector3(1, 0, 1)) < 1.5):
			l.append(k)
	return l

func _abstand(p: Vector3, von: Vector3, nach: Vector3) -> float:
	var c := Vector2(p.x, p.z)
	return Geometry2D.get_closest_point_to_segment(c, Vector2(von.x, von.z), Vector2(nach.x, nach.z)).distance_to(c)

func _ruck(st: float) -> void:
	var c: Camera3D = g.cine_cam
	var p := c.position
	var k := 0.0
	while k < 1.0:
		k += await _bild() / 0.28
		c.position = p + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * st * (1.0 - minf(1.0, k))
	c.position = p

# Pendelbalken: im grünen Feld drücken
func _balken() -> bool:
	if s.root == null:
		return false
	var breit := 420.0
	var gr: float = breit * 0.20 * float(g.schwer(1.4, 0.75))
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", g.ui.dark(0.84))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.ui.place(p, Control.PRESET_CENTER_BOTTOM, -breit / 2 - 16, -150, breit / 2 + 16, -62)
	s.root.add_child(p)
	var v := VBoxContainer.new()
	p.add_child(v)
	var l: Label = g.ui.lbl(18, Color(0.97, 0.91, 0.76), g.ui.font_b)
	l.text = "Zuschlagen: Klick, E oder Leertaste im grünen Feld"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	var c := Control.new()
	c.custom_minimum_size = Vector2(breit, 26)
	v.add_child(c)
	for e in [[0.0, breit, Color(0.30, 0.10, 0.06)], [breit / 2 - gr, gr * 2, Color(0.55, 0.45, 0.12)], [breit / 2 - gr / 2, gr, Color(0.25, 0.62, 0.22)]]:
		var r := ColorRect.new()
		r.position = Vector2(e[0], 5)
		r.size = Vector2(e[1], 16)
		r.color = e[2]
		c.add_child(r)
	var z := ColorRect.new()
	z.size = Vector2(6, 26)
	z.color = Color(1.0, 0.93, 0.70)
	c.add_child(z)
	wartet = true
	_taste = false
	var t := randf() * 0.6
	var bis := t + 3.2
	var x := 0.0
	while t < bis:
		t += await _bild()
		if s.root == null:
			break
		x = sin(t * 3.4 - PI / 2)
		z.position.x = breit / 2 + x * (breit / 2 - 3) - 3
		hieb = 0.03 * sin(t * 9.0) + 0.03
		if taste() or (auto and absf(x) < 0.08):
			break
		if t >= bis:
			x = 9.0
	wartet = false
	if is_instance_valid(p):
		p.queue_free()
	return absf(x) * (breit / 2 - 3) <= gr / 2 + 3

# ---------------- Die Figuren des Gegners schlagen selbst zu, jede auf ihre Art ----------------
func angriff(n: Node3D, ziel: Vector3, f: int) -> void:
	var a := n.position
	var d := (ziel - a) * Vector3(1, 0, 1)
	d = d.normalized() if d.length() > 0.01 else Vector3.BACK
	var achse := Vector3.UP.cross(d)
	var lauf := func(sek: float, fn: Callable) -> void:
		var k := 0.0
		while k < 1.0 and is_instance_valid(n):
			k = minf(1.0, k + await _bild() / sek)
			fn.call(k)
	match f:
		2:                          # Pferd: steigt und stampft
			await lauf.call(0.45, func(k: float): n.basis = Basis(achse, -0.62 * smoothstep(0.0, 1.0, k)); n.position = a + Vector3.UP * 0.55 * k)
			g.audio.play("whoosh", -6.0, 0.7)
			await lauf.call(0.13, func(k: float): n.basis = Basis(achse, lerpf(-0.62, 0.5, k)); n.position = a + d * 0.25 * k + Vector3.UP * 0.55 * (1.0 - k))
		3:                          # Läufer: dreht sich wie ein Kreisel hinein
			await lauf.call(0.7, func(k: float): n.basis = Basis(Vector3.UP, k * k * TAU * 3.0) * Basis(Vector3.RIGHT, 0.14 * k); n.position = a + d * 0.22 * k * k)
		4:                          # Turm: nimmt Anlauf und rammt
			await lauf.call(0.4, func(k: float): n.position = a - d * 0.45 * smoothstep(0.0, 1.0, k))
			g.audio.play("whoosh", -4.0, 0.55)
			await lauf.call(0.14, func(k: float): n.position = a + d * lerpf(-0.45, 0.35, k * k))
		5:                          # Dame: springt einfach oben drauf
			g.audio.play("whoosh", -4.0, 1.1)
			await lauf.call(0.42, func(k: float): n.position = a + d * 0.45 * k + Vector3.UP * 2.3 * sin(k * PI * 0.5); n.basis = Basis(Vector3.UP, k * TAU))
			await lauf.call(0.14, func(k: float): n.position = a + d * lerpf(0.45, 0.6, k) + Vector3.UP * lerpf(2.3, 1.1, k * k))
		_:                          # Bauer und König: Kopfnuss
			await lauf.call(0.32, func(k: float): n.basis = Basis(achse, -0.42 * smoothstep(0.0, 1.0, k)))
			g.audio.play("whoosh", -7.0, 1.0)
			await lauf.call(0.12, func(k: float): n.basis = Basis(achse, lerpf(-0.42, 0.55, k * k)); n.position = a + d * 0.12 * k)

# ---------------- Flicken mit dem Magneten ----------------
func holen(f: int) -> Dictionary:  # den Haufen einer Figur wegnehmen
	for e in haufen:
		if e.f == f:
			haufen.erase(e)
			if is_instance_valid(e.n):
				e.n.queue_free()
			return e
	return {}

# liefert die drei Versätze (leer = abgebrochen)
func flicken(f: int) -> Array:
	spielt = true
	abbruch = false
	_taste = false
	_maus = false
	var a: Actor = g.filch
	var o := Node3D.new()
	add_child(o)
	o.position = PLATZ
	var stapel: Array = [Vector3.ZERO]
	var st: Array = []             # liegende Stücke { n, f, i }
	var fuss := teil(f, 0)
	o.add_child(fuss)
	fuss.position.y = mitte(f, 0)
	var falsch := [1, 2, 3, 4, 5].filter(func(k): return k != absi(f))
	falsch.shuffle()
	var orte := [Vector3(-1.75, 0, -0.35), Vector3(1.7, 0, -0.5), Vector3(-1.25, 0, 0.75), Vector3(1.35, 0, 0.7)]
	orte.shuffle()
	var was := [[f, 1], [f, 2], [signi(f) * int(falsch[0]), 2], [signi(f) * int(falsch[1]), 1]]
	for k in 4:
		var t := teil(was[k][0], was[k][1])
		o.add_child(t)
		var ort: Vector3 = orte[k]
		t.position = ort + Vector3.UP * float(DICK[absi(was[k][0])]) * 0.9
		t.rotation = Vector3(PI / 2, randf_range(-0.9, 0.9), 0)
		st.append({ "n": t, "f": was[k][0], "i": was[k][1] })
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.50
	tm.outer_radius = 0.54
	ring.mesh = tm
	var rm := StandardMaterial3D.new()
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.albedo_color = Color(1.0, 0.82, 0.40)
	ring.material_override = rm
	ring.position.y = 0.01
	ring.scale.y = 0.2
	o.add_child(ring)
	var mag := HdProps.make("Hufeisenmagnet", Vector3.ZERO, 0.0, { "scale": 0.8 })
	o.add_child(mag)
	var seil := _stab(0.009, Color(0.42, 0.33, 0.20), o)
	var stange := _stab(0.017, Color(0.25, 0.15, 0.08), o)
	var licht := OmniLight3D.new()
	licht.position = Vector3(0.8, 2.8, 1.6)
	licht.light_color = Color(1.0, 0.86, 0.66)
	licht.light_energy = 1.6
	licht.omni_range = 5.5
	o.add_child(licht)
	g.place_actor(a, s.M0 + PLATZ + Vector3(0, 0.03, -1.95), 0.0)
	a.rig.dirigent = true
	a.rig.zweihand = true
	g.cine_shot(s.M0 + PLATZ + Vector3(0, 2.75, 3.05), s.M0 + PLATZ + Vector3(0, 0.80, -0.35), 52.0)
	var hud: Label = g.ui.lbl(20, Color(1.0, 0.94, 0.78), g.ui.font_b)
	g.ui.outline(hud, 6)
	hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	g.ui.place(hud, Control.PRESET_CENTER_BOTTOM, -620, -70, 620, -36)
	g.ui.full.add_child(hud)
	var tip := Vector3(0, 0, -0.6)
	var tv := Vector3.ZERO
	var off := Vector3.ZERO
	var ov := Vector3.ZERO
	var hoch := 1.0
	var traegt: Dictionary = {}
	var tauch := 0.0               # Magnet senkt sich
	var los := 0.35
	var weite: float = float(g.schwer(1.3, 0.8))
	var fx := 0.0
	while stapel.size() < 3 and not abbruch:
		var dt := await _bild()
		if dt <= 0.0:
			continue
		var nr := stapel.size()
		var ziel := tip
		var ax := Vector3(Input.get_axis("move_l", "move_r") + Input.get_axis("ui_left", "ui_right"), 0, Input.get_axis("move_f", "move_b") + Input.get_axis("ui_up", "ui_down"))
		if ax.length() > 0.2:
			_maus = false
			ziel = tip + ax.limit_length(1.0) * 1.2
		elif _maus and g.dev_mode == "":
			ziel = _maus_ort(tip)
		var druck := taste() and tauch <= 0.0 and los <= 0.0
		if auto:
			var z: Vector3 = Vector3.ZERO if traegt else st.filter(func(e): return e.f == f and e.i == nr)[0].n.position
			z.y = 0.0
			ziel = z
			druck = (tip + off - z).length() < 0.07 and ov.length() < 0.25 and tauch <= 0.0 and los <= 0.0
		var soll := ((ziel - tip) * 4.0).limit_length(2.3)
		var acc := (soll - tv) * minf(1.0, dt * 7.0)
		tv += acc
		tip += tv * dt
		tip = Vector3(clampf(tip.x, -2.2, 2.2), 0, clampf(tip.z, -1.1, 1.2))
		ov += (-off * 15.0 - ov * 0.9) * dt - acc * 0.42       # Pendel am Seil
		off = (off + ov * dt).limit_length(0.7)
		los -= dt
		var hs := 1.05
		if traegt:
			hs = float(TEILE[absi(f)][nr]) + 0.22 + _halb(traegt) * 2.0
		if tauch > 0.0:
			tauch -= dt
			hs = 0.30
			if tauch < 0.12 and not traegt:
				var wo := tip + off
				var nah: Dictionary = {}
				for e in st:
					var w: float = Vector2(e.n.position.x - wo.x, e.n.position.z - wo.z).length()
					if w < 0.42 and (nah.is_empty() or w < Vector2(nah.n.position.x - wo.x, nah.n.position.z - wo.z).length()):
						nah = e
				tauch = 0.0
				los = 0.3
				if nah.is_empty():
					g.audio.play("click", -8.0, 0.6)
				else:
					traegt = nah
					st.erase(nah)
					g.audio.play("clank", -4.0, 1.7)
					ov += Vector3(randf_range(-0.8, 0.8), 0, randf_range(-0.5, 0.5))
		elif druck:
			if not traegt:
				tauch = 0.30
				g.audio.play("seilzug", -14.0, 1.6)
			else:
				los = 0.35
				var p: Vector3 = tip + off
				var weg := Vector2(p.x, p.z).length()
				var t: MeshInstance3D = traegt.n
				if weg < 0.34 * weite and traegt.f == f and traegt.i == nr:
					var v := Vector3(p.x, 0, p.z) * 0.45
					stapel.append(v)
					var tw := t.create_tween()
					tw.tween_property(t, "position", Vector3(v.x, mitte(f, nr), v.z), 0.13).set_ease(Tween.EASE_IN)
					tw.parallel().tween_property(t, "rotation", Vector3(0, (PI if f > 0 else 0.0) + v.x * 1.5, 0), 0.13)
					g.audio.play("clank", -2.0, 1.2)
					g.audio.play("schlupp", -10.0, 1.4)
					g.ui.toast("KLACK! Sitzt wie angewachsen." if weg < 0.13 else "KLACK! Schief. Aber es hält.", 1.3)
				else:
					var lage := Vector3(p.x, 0, p.z)
					if weg < 0.6:
						lage = lage.normalized() * 0.95 if lage.length() > 0.05 else Vector3(0.95, 0, 0.2)
						g.ui.toast("Das gehört zum %s! Da stimmt was nicht." % ["", "Bauern", "Pferd", "Läufer", "Turm", "Kleid der Dame", "König"][absi(traegt.f)] if traegt.f != f else ("Erst das Mittelstück, dann der Kopf!" if traegt.i != nr else "Abgerutscht! Erst auspendeln lassen."), 1.8)
					lage.x = clampf(lage.x, -2.0, 2.0)
					lage.z = clampf(lage.z, -1.0, 1.1)
					lage.y = float(DICK[absi(traegt.f)]) * 0.9
					var tw := t.create_tween()
					tw.tween_property(t, "position", lage, 0.25).set_ease(Tween.EASE_IN)
					tw.parallel().tween_property(t, "rotation", Vector3(PI / 2, randf_range(-0.9, 0.9), 0), 0.25)
					g.audio.play("clank", -5.0, 0.8)
					st.append(traegt)
				traegt = {}
		hoch = lerpf(hoch, hs, minf(1.0, dt * (14.0 if tauch > 0.0 else 6.0)))
		mag.position = tip + off + Vector3.UP * hoch
		mag.rotation = Vector3(off.z * 0.5, 0.0, -off.x * 0.5)
		var oben := tip + Vector3.UP * (maxf(hoch, 1.05) + 1.05)
		_spannen(seil, mag.position + mag.basis * Vector3(0, 0.52, 0), oben)
		if traegt:
			var t: MeshInstance3D = traegt.n
			t.position = t.position.lerp(mag.position - Vector3.UP * _halb(traegt), minf(1.0, dt * 22.0))
			t.rotation = Vector3(lerp_angle(t.rotation.x, off.z * 0.5, minf(1.0, dt * 12.0)), lerp_angle(t.rotation.y, PI if traegt.f > 0 else 0.0, minf(1.0, dt * 8.0)), -off.x * 0.5)
		fx = lerpf(fx, clampf(tip.x * 0.55, -1.2, 1.2), minf(1.0, dt * 5.0))
		a.global_position = s.M0 + PLATZ + Vector3(fx, 0.03, -1.95)
		a.yaw = atan2(tip.x - fx, tip.z + 1.95) * 0.6
		a.model.rotation.y = a.yaw
		a.rig.dirig_l = Vector3(0.10, 1.06, 0.30)
		a.rig.dirig_r = Vector3(-0.08, 1.24, 0.42)
		var ha: Vector3 = a.model.global_transform * Vector3(0.12, 1.00, 0.20) - s.M0 - PLATZ
		_spannen(stange, ha, oben)
		ring.scale = Vector3.ONE * (1.0 + 0.04 * sin(Time.get_ticks_msec() * 0.006)) * Vector3(1, 0.2, 1)
		hud.text = ("%s ablegen, wenn das Stück über dem goldenen Ring hängt" if traegt else "%s: Magnet runter    ·    WASD oder Maus bewegt ihn    ·    Gesucht: " + ["", "das Mittelstück", "der Kopf"][mini(nr, 2)] + " vom " + WAS[absi(f)] + "    ·    Esc: lassen") % "Klick / E"
	hud.queue_free()
	var gut := stapel.size() == 3
	if gut:
		await s._warte(0.25)
		g.audio.play("success", -8.0)
		await s._warte(0.65)
	o.queue_free()
	a.rig.dirigent = false
	a.rig.zweihand = false
	spielt = false
	g.place_actor(a, s.M0 + Schach.STAND, PI)
	return stapel if gut else []

func _halb(e: Dictionary) -> float:
	var h: Array = TEILE[absi(e.f)]
	return (float(h[e.i + 1]) - float(h[e.i])) / 2.0

func _stab(r: float, c: Color, o: Node3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = r
	cy.bottom_radius = r
	cy.height = 1.0
	cy.radial_segments = 10
	mi.mesh = cy
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.8
	mi.material_override = m
	o.add_child(mi)
	return mi

func _spannen(mi: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var y := b - a
	var l := y.length()
	if l < 0.01:
		return
	y /= l
	var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
	mi.transform = Transform3D(Basis(x, y * l, x.cross(y)), (a + b) / 2.0)

func _maus_ort(sonst: Vector3) -> Vector3:
	var c: Camera3D = g.cine_cam
	var m := get_viewport().get_mouse_position()
	var o := c.project_ray_origin(m)
	var d := c.project_ray_normal(m)
	if d.y > -0.01:
		return sonst
	var p: Vector3 = o + d * ((s.M0.y + 0.4 - o.y) / d.y) - s.M0 - PLATZ
	return Vector3(clampf(p.x, -2.2, 2.2), 0, clampf(p.z, -1.1, 1.2))
