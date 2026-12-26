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
		"weihnachten": _weihnachten(n)
		"halloween": _halloween(n)

static func hinweis(g) -> void:
	if winter(g):
		g.ui.toast("Dein Kalender sagt Winter. Das Schloss hat sich angepasst – es ist ja magisch.", 4.0)
	elif frei(g) and schmuck(g) == "halloween":
		g.ui.toast("Dein Kalender sagt Halloween. Im Korridor leuchten Kürbisse. Diesmal ohne Troll.", 4.0)

static func _weihnachten(n: Node3D) -> void:
	var xf: Array = []
	for k in 10:
		xf.append(Transform3D(Basis(Vector3.UP, PI if k % 2 else 0.0), Vector3(0, 0, -24.0 - 4.0 * k)))
	HdProps.viele(n, "Girlande_Quer", xf, false)
	n.add_child(HdProps.make("Festkranz", Vector3(0, 5.05, -61.93), 0.0))
	# Filchs Büro: eine einzige Girlande. Mehr gibt er nicht zu.
	n.add_child(HdProps.make("Girlande_Bogen", Vector3(0, Annex.Y0 + 3.05, -59.42), PI, { "scale": 0.72 }))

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
