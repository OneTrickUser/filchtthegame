# Das freie Spiel richtet sich nach dem Kalender des Rechners: Dezember bis Februar liegt Schnee, zur Weihnachtszeit hängt Festschmuck,
# um Halloween leuchten Kürbisse. Die Geschichte selbst hat ihr eigenes Wetter und bleibt unberührt. Abschaltbar in den Einstellungen.
class_name Jahreszeit
extends RefCounted

const FREI := { 5: 5, 6: 5, 7: 5, 8: 5, 9: 4, 10: 5 }     # Kapitel → Nummer des Abschnitts „freies Spiel“

# „MM-TT“ des Rechners (im Testbetrieb über KALENDER gesetzt, sonst dort aus)
static func datum(g) -> int:
	if g.dev_mode != "":
		var z := OS.get_environment("KALENDER")
		return int(z.replace("-", "")) if z != "" else 0
	if not bool(g.settings.v.get("kalender", true)):
		return 0
	var d := Time.get_datetime_dict_from_system()
	return int(d.month) * 100 + int(d.day)

static func frei(g) -> bool:      # wird gleich im freien Spiel gestartet (Laden, Kapitelauswahl)?
	return FREI.has(int(g.chapter)) and int(g.start_step) >= int(FREI[int(g.chapter)])

static func winter(g) -> bool:
	var t := datum(g)
	return frei(g) and (t >= 1201 or (t > 0 and t <= 229))

static func schmuck(g) -> String:
	if int(g.chapter) == 3:       # Kapitel 3 spielt an Weihnachten
		return "weihnachten"
	if not frei(g):
		return ""
	var t := datum(g)
	if t >= 1201 or (t > 0 and t <= 106):
		return "weihnachten"
	return "halloween" if t >= 1018 and t <= 1102 else ""

# Beim Aufbau der Welt gerufen, sobald Schloss und Anbau stehen
static func schmuecken(g, annex) -> void:
	var n := Node3D.new()
	n.name = "Festschmuck"
	g.lnode(n)
	match schmuck(g):
		"weihnachten": _weihnachten(g, n)
		"halloween": _halloween(n)

static func hinweis(g) -> void:
	if winter(g):
		g.ui.toast("Dein Kalender sagt Winter. Das Schloss hat sich angepasst – es ist ja magisch.", 4.0)
	elif frei(g) and schmuck(g) == "halloween":
		g.ui.toast("Dein Kalender sagt Halloween. Im Korridor leuchten Kürbisse. Diesmal ohne Troll.", 4.0)

static func _weihnachten(g, n: Node3D) -> void:
	var xf: Array = []
	for k in 10:
		xf.append(Transform3D(Basis(Vector3.UP, PI if k % 2 else 0.0), Vector3(0, 0, -24.0 - 4.0 * k)))
	HdProps.viele(n, "Girlande_Quer", xf, false)
	var fl: Array = []             # Kerzenlichter in den Girlanden
	for x: Transform3D in xf:
		for s in [-1.0, 1.0]:
			for i in 7:
				var u := (i + 0.7) / 7.4
				fl.append(x * Vector3(s * 3.56 * (1.0 - u), lerpf(5.34, 6.46, u) - 0.62 * (1.0 - pow(2.0 * u - 1.0, 2.0)) + 0.20, 0.09 if i % 2 else -0.09))
	n.add_child(HdProps.make("Festkranz", Vector3(0, 5.05, -61.93), 0.0))
	for i in 9:
		var a := TAU * (i + 0.5) / 9.0
		fl.append(Vector3(0.45 * cos(a), 5.05 + 0.45 * sin(a) + 0.10, -61.68))
	HdProps.flammen(n, fl, 0.26, 0.0, [], 0.10)
	var kl := OmniLight3D.new()
	kl.light_color = Color(1.0, 0.72, 0.4)
	kl.light_energy = 1.4
	kl.omni_range = 5.0
	kl.position = Vector3(0, 4.9, -60.4)
	n.add_child(kl)
	baum(g, n, Vector3(11.2, 0.04, 10.3), 6.2)
	# Filchs Büro: eine einzige Girlande. Mehr gibt er nicht zu.
	n.add_child(HdProps.make("Girlande_Bogen", Vector3(0, Annex.Y0 + 3.13, -59.42), PI, { "scale": 0.72 }))

# Geschmückter Baum im Freien: Kugeln, Kerzen, Stern
static func baum(g, n: Node3D, p: Vector3, hoch: float) -> void:
	var ab := HdPlants.mesh("Tanne_B", { "snow": 0.5 }).get_aabb()
	var k := hoch / ab.end.y
	var breit := maxf(ab.size.x, ab.size.z) * 0.5 * k * 0.9
	n.add_child(HdPlants.make("Tanne_B", p, 0.6, k, { "snow": 0.5 }))
	n.add_child(HdProps.make("Stern", p + Vector3(0, hoch * 0.985, 0), 0.0, { "scale": 1.0 }))
	var fl: Array = []
	var ku := [[], []]
	for i in 90:
		var f := (i + 0.5) / 90.0
		var y := lerpf(0.9, hoch * 0.94, 1.0 - pow(1.0 - f, 1.5))
		var a := i * 2.39996
		var r := breit * (1.0 - y / hoch) * (0.98 + 0.09 * sin(i * 5.1)) + 0.04
		var q := p + Vector3(cos(a) * r, y, sin(a) * r)
		if i % 2:
			fl.append(q + Vector3(0, 0.08, 0))
		else:
			(ku[(i / 2) % 2] as Array).append(Transform3D(Basis(), q))
	for j in 2:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var sp := SphereMesh.new()
		sp.radius = 0.085
		sp.height = 0.17
		sp.radial_segments = 20
		sp.rings = 10
		sp.material = HdProps.material(["Kugel_Rot", "Kugel_Gold"][j])
		mm.mesh = sp
		mm.instance_count = ku[j].size()
		for i in ku[j].size():
			mm.set_instance_transform(i, ku[j][i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		n.add_child(mi)
	HdProps.flammen(n, fl, 0.7, 0.0, [], 0.2)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.74, 0.42)
	l.light_energy = 2.2
	l.omni_range = 7.5
	l.position = p + Vector3(-1.6, 2.2, -1.8)
	n.add_child(l)
	g.castle.add_box_collider({ "minX": p.x - 0.8, "maxX": p.x + 0.8, "minZ": p.z - 0.8, "maxZ": p.z + 0.8, "top": 3.0, "bottom": 0.0 })

static func _halloween(n: Node3D) -> void:
	var fl: Array = []
	var i := 0
	for z in [-26.0, -32.0, -36.0, -44.0, -48.0, -52.0, -56.0, -60.0]:
		for sx in [-1.0, 1.0]:
			if (i % 3 == 2) or (sx > 0.0 and z == -44.0) or (sx < 0.0 and z == -52.0 and false):
				i += 1
				continue
			var gr: float = [1.0, 0.72, 0.86][i % 3]
			var p := Vector3(sx * 3.42, 0.0, z + 0.55)
			n.add_child(HdProps.make("Kuerbislaterne", p, -sx * PI / 2 + (0.35 if i % 2 else -0.25), { "scale": gr }))
			if i % 4 == 0:
				var l := OmniLight3D.new()
				l.light_color = Color(1.0, 0.55, 0.18)
				l.light_energy = 1.1
				l.omni_range = 4.0
				l.position = p + Vector3(-sx * 0.35, 0.4, 0)
				n.add_child(l)
			i += 1
	# über dem Läufer schweben ein paar, wie in der Großen Halle
	for k in 7:
		var q := Vector3([-1.1, 0.9, -0.3, 1.3, -1.4, 0.5, -0.6][k], 4.3 + (k % 3) * 0.42, -27.0 - k * 4.8)
		var m := HdProps.make("Kuerbislaterne", q, k * 1.3, { "scale": 0.62 })
		n.add_child(m)
		var tw := m.create_tween().set_loops()
		tw.tween_property(m, "position:y", q.y + 0.13, 1.9 + k * 0.17).set_trans(Tween.TRANS_SINE)
		tw.tween_property(m, "position:y", q.y, 1.9 + k * 0.17).set_trans(Tween.TRANS_SINE)
