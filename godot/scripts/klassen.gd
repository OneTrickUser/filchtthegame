# Klassenflur (Tür im Korridor gegenüber der Kerkertreppe): ein langer Gang mit sechs Klassenzimmern, um die Ecke geht es zum Mädchenklo.
# Hier läuft die Prüfungsruhe (Jahr 1) und hier steht in Jahr 2 die Schrift an der Wand.
# Dazu das Pokalzimmer (Ostbalkon im Treppenhaus) mit Vitrinen zum Polieren.
class_name Klassen
extends RefCounted

const Y0 := Annex.Y0
const VOR := Vector3(279.0, Y0, 14.3)            # hinter der Eingangstür
const TOR := Vector3(3.3, 0.0, -50.0)            # Tür im Korridor
const PRUEF := Vector3(281.0, Y0, 8.0)           # vor dem Prüfungsraum
# [Name, Ort an der Wand, Drehung, Spruch durchs Schlüsselloch]
const RAEUME := [
	["Zaubertränke", Vector3(282.94, 0, 8.0), -PI / 2, "Zwölf Kessel. Elf davon grün. Einer schreit."],
	["Verwandlung", Vector3(282.94, 0, -2.0), -PI / 2, "Eine Teekanne mit Schwanz. Oder eine Katze mit Deckel."],
	["Zauberkunst", Vector3(282.94, 0, -12.0), -PI / 2, "Flitwick steht auf seinen Büchern. Die Bücher haben aufgegeben."],
	["Geschichte der Zauberei", Vector3(289.0, 0, -22.06), PI, "Alle schlafen. Auch der Lehrer. Und der ist tot."],
	["Muggelkunde", Vector3(298.0, 0, -22.06), PI, "Sie bestaunen einen Stecker. Dreißig Minuten lang."],
	["Verteidigung gegen die dunklen Künste", Vector3(275.06, 0, -26.0), PI / 2, "Jedes Jahr ein neuer Name am Schild. Ich schreib ihn nur noch mit Kreide."],
]
const RUESTUNGEN := [Vector3(275.75, 0, 5.0), Vector3(275.75, 0, -13.0), Vector3(293.4, 0, -22.75)]
const FENSTER_W := [10.0, 0.0, -8.0, -18.0]
const FENSTER_S := [285.0, 291.0]

static func bauen(a: Annex) -> void:
	var M := a.M
	var H := 5.2
	var wand: Material = M.stone
	# Boden und Decke als L
	a.solid(274.6, 283.4, -30.4, 16.4, -0.5, 0.0, M.slab)
	a.solid(283.4, 307.4, -30.4, -21.6, -0.5, 0.0, M.slab)
	a.solid(274.6, 283.4, -30.4, 16.4, H, H + 0.4, M.wood_dark)
	a.solid(283.4, 307.4, -30.4, -21.6, H, H + 0.4, M.wood_dark)
	for w in [[274.6, 275.0, -30.0, 16.0], [274.6, 307.4, -30.4, -30.0], [307.0, 307.4, -30.0, -22.0], [283.0, 307.4, -22.0, -21.6], [283.0, 283.4, -21.6, 16.0], [274.6, 283.4, 16.0, 16.4]]:
		a.solid(w[0], w[1], w[2], w[3], 0.0, H, wand)
	# Holzvertäfelung mit Leiste, oben ein Sims
	for w in [[275.03, -30.0, 16.0, true], [282.97, -22.0, 16.0, true], [306.97, -30.0, -22.0, true], [-29.97, 275.0, 307.0, false], [-22.03, 283.0, 307.0, false], [15.97, 275.0, 283.0, false]]:
		var mitte: float = (w[1] + w[2]) / 2.0
		var l: float = w[2] - w[1]
		for t in [[0.55, 1.1, 0.06, M.wood_dark], [1.13, 0.09, 0.11, M.trim], [0.09, 0.18, 0.1, M.trim], [H - 0.14, 0.2, 0.16, M.trim]]:
			if w[3]:
				a.deco(Vector3(w[0], t[0], mitte), Vector3(t[2], t[1], l), t[3])
			else:
				a.deco(Vector3(mitte, t[0], w[0]), Vector3(l, t[1], t[2]), t[3])
	# Gurtbögen gliedern den Gang, Balken dazwischen
	for z in [13.0, 3.0, -7.0, -17.0]:
		a.pr("Gurtbogen", Vector3(279.0, 0.35, z), 0.0, { "scale": 1.0 }).scale = Vector3(2.0, 1.0, 1.2)
		for s in [-1.0, 1.0]:
			a.deco(Vector3(279.0 + s * 3.84, 1.6, z), Vector3(0.32, 3.2, 0.62), M.trim)
	for x in [286.6, 294.2, 302.4]:
		a.pr("Gurtbogen", Vector3(x, 0.35, -26.0), PI / 2, { "scale": 1.0 }).scale = Vector3(2.0, 1.0, 1.2)
		for s in [-1.0, 1.0]:
			a.deco(Vector3(x, 1.6, -26.0 + s * 3.84), Vector3(0.62, 3.2, 0.32), M.trim)
	for z in range(-28, 16, 2):
		a.deco(Vector3(279.0, H - 0.12, z), Vector3(8.0, 0.24, 0.2), M.wood_dark)
	for x in range(285, 307, 2):
		a.deco(Vector3(x, H - 0.12, -26.0), Vector3(0.2, 0.24, 8.0), M.wood_dark)
	# Läufer
	a.teppich(Vector3(279.0, 0.012, -5.2), 38.0, 2.4, 0.0, Color(0.30, 0.05, 0.05), Color(0.06, 0.07, 0.14))
	a.teppich(Vector3(294.6, 0.013, -26.0), 22.6, 2.4, PI / 2, Color(0.30, 0.05, 0.05), Color(0.06, 0.07, 0.14))
	# Fenster mit Tageslicht (nachts Mondlicht)
	var nacht: bool = a.g.dark_level
	for z in FENSTER_W:
		a.pr("Bogenfenster", Vector3(275.02, 1.45, z), PI / 2, { "scale": 0.62 })
	for x in FENSTER_S:
		a.pr("Bogenfenster", Vector3(x, 1.45, -29.98), 0.0, { "scale": 0.62 })
	var licht: Array = []
	for q in [Vector3(276.4, 3.0, 5.0), Vector3(276.4, 3.0, -12.0), Vector3(288.0, 3.0, -28.4)]:
		licht.append([q, 1.0, 10.0, Color(0.95, 0.93, 0.85)])
	for q in [Vector3(280.4, 3.6, 12.0), Vector3(280.4, 3.6, -5.0), Vector3(278.0, 3.6, -15.5), Vector3(278.4, 3.6, -23.0), Vector3(292.0, 3.6, -25.0), Vector3(302.5, 3.6, -26.0)]:
		licht.append([q, 1.25, 9.0, Color(1.0, 0.72, 0.44)])
	a.raumlicht("klassen", Color(0.40, 0.34, 0.27), 0.9, licht)
	for q in [[Vector3(282.75, 2.5, 3.0), 1.0], [Vector3(282.75, 2.5, -7.0), 1.0], [Vector3(275.25, 2.5, -4.0), -1.0], [Vector3(275.25, 2.5, -22.0), -1.0], [Vector3(282.75, 2.5, -17.0), 1.0], [Vector3(282.75, 2.5, 13.0), 1.0], [Vector3(306.75, 2.5, -23.4), 1.0], [Vector3(306.75, 2.5, -28.6), 1.0]]:
		a.torch(q[0], false, q[1])
	for x in [286.6, 294.2]:
		a.torch(Vector3(x, 2.5, -22.6), false, 0.0)
	# Kupferrohr an der Wand entlang bis ins Mädchenklo (in Jahr 2 flüstert es)
	for e in [[Vector3(282.86, 3.72, -3.0), Vector3(PI / 2, 0, 0), 38.0], [Vector3(294.9, 3.72, -22.14), Vector3(0, 0, PI / 2), 24.2]]:
		var ro := MeshInstance3D.new()
		var cy := CylinderMesh.new()
		cy.top_radius = 0.075
		cy.bottom_radius = 0.075
		cy.height = e[2]
		cy.radial_segments = 14
		cy.rings = 1
		ro.mesh = cy
		ro.material_override = HdProps.material("Bronze")
		ro.position = e[0] + Vector3(0, Y0, 0)
		ro.rotation = e[1]
		a.add_child(ro)
	for k in 13:           # Schellen
		a.deco(Vector3(282.88, 3.72, 14.0 - k * 2.9), Vector3(0.2, 0.2, 0.07), M.trim)
	for k in 8:
		a.deco(Vector3(284.6 + k * 2.9, 3.72, -22.12), Vector3(0.07, 0.2, 0.2), M.trim)
	a.torch(Vector3(300.3, 3.4, -29.75), false, 0.0)
	# Klassentüren
	a.klassentueren = {}
	for r in RAEUME:
		a.klassentueren[r[0]] = a.door_mesh(r[1], r[2], 1.3, 2.3, "treppen")
		var n: Vector3 = Vector3(sin(r[2]), 0, cos(r[2]))
		a.sign_text(r[0], (r[1] as Vector3) + n * 0.16 + Vector3(0, 2.95, 0), r[2], 22 if String(r[0]).length() < 26 else 16)
		var spruch: String = r[3]
		a.g.add_interact({ "pos": (r[1] as Vector3) + n * 0.75 + Vector3(0, Y0, 0), "r": 1.1, "who": "filch", "extra": true, "immer": true, "label": "Durchs Schlüsselloch gucken",
			"cond": func(): return a.g.freeroam != null and a.g.frei() and not (r[0] == "Verwandlung" and int(a.g.chapter) == 4), "on_done": func(): a.g.bubble(a.g.filch, spruch, 3.4, 2.25) })
	a.sign_text("RUHE! PRÜFUNG", Vector3(282.8, 2.45, 9.6), -PI / 2, 24) if int(a.g.chapter) == 4 else null
	a.door_mesh(Vector3(279.0, 0, 15.94), PI, 1.6, 2.6, "korridor")
	a.sign_text("Korridor", Vector3(279.0, 3.4, 15.86), PI, 26)
	a.klassentueren["klo"] = a.door_mesh(Vector3(306.94, 0, -26.0), -PI / 2, 1.3, 2.3, "klo")
	a.sign_text("Mädchentoilette\n(außer Betrieb. Seit 1943.)", Vector3(306.84, 3.1, -26.0), -PI / 2, 20)
	# Möbel: Bänke unter den Fenstern, Rüstungen, Aushang, Porträts
	for z in [10.0, 0.0, -8.0, -18.0]:
		Annex.fest(a.pr("Bank_Gleis", Vector3(275.55, 0, z), PI / 2, { "scale": 0.9 }))
	Annex.fest(a.pr("Bank_Gleis", Vector3(288.0, 0, -29.45), 0.0, { "scale": 0.9 }))
	a.klassenruestung = []
	for p: Vector3 in RUESTUNGEN:
		var ru := Armor.make()
		a.add_child(ru)
		ru.position = p + Vector3(0, Y0, 0)
		ru.rotation.y = PI / 2 if p.x < 280.0 else PI
		a.solid(p.x - 0.42, p.x + 0.42, p.z - 0.42, p.z + 0.42, 0.0, 2.0, null)
		a.klassenruestung.append(ru)
	for i in 8:
		var q: Array = [[Vector3(282.95, 2.2, 5.0), -PI / 2], [Vector3(282.95, 2.35, 0.8), -PI / 2], [Vector3(282.95, 2.2, -5.2), -PI / 2], [Vector3(282.95, 2.3, -9.6), -PI / 2], [Vector3(282.95, 2.2, -15.2), -PI / 2],
			[Vector3(275.05, 2.3, -22.4), PI / 2], [Vector3(301.0, 2.2, -22.05), PI], [Vector3(304.8, 2.3, -22.05), PI]][i]
		a.pr("Portraet_%d" % i, q[0], q[1], { "scale": 0.9 + 0.1 * (i % 3) })
	a.pr("Pinnwand", Vector3(275.06, 1.85, 13.6), PI / 2, { "scale": 1.2 })
	for k in 4:
		a.pr("Zettel_%d" % (k % 3), Vector3(275.13, 1.72 + 0.26 * (k % 2), 13.15 + k * 0.3), PI / 2)
	a.pr("Schultasche", Vector3(276.1, 0, -6.6), 0.8)
	a.pr("Buecherstapel", Vector3(275.6, 0.42, -7.6), 0.3) if HdProps.has("Buecherstapel") else null
	a.labels.append(["Klassenzimmer", Vector2(279.0, -6.0), 16, -PI / 2, "klassen"])
	a.labels.append(["Mädchenklo", Vector2(303.0, -26.0), 11, 0.0, "klassen"])
	_pokale(a)
	Nerhegeb.raum(a)
	Kranken.raum(a)
	Eulerei.raum(a)
	Gewaechshaus.raum(a)
	Uhrturm.raum(a)

# ---------------- Pokalzimmer ----------------
const POKAL_REIN := Vector3(325.0, Y0, -11.7)
const VITRINEN := [Vector3(321.2, 0, -19.55), Vector3(323.7, 0, -19.55), Vector3(326.3, 0, -19.55), Vector3(328.8, 0, -19.55)]
static func _pokale(a: Annex) -> void:
	var M := a.M
	a.shell("pokale", M.wood, M.stone, M.wood_dark)
	a.leisten("pokale", M.trim, M.wood_dark)
	a.raumlicht("pokale", Color(0.46, 0.36, 0.24), 1.0, [[Vector3(322.5, 3.2, -16.5), 1.5, 8.0], [Vector3(327.5, 3.2, -16.5), 1.5, 8.0]])
	a.teppich(Vector3(325.0, 0.012, -15.2), 6.0, 3.0, PI / 2, Color(0.05, 0.09, 0.22), Color(0.40, 0.28, 0.08))
	a.door_mesh(Vector3(325.0, 0, -11.06), PI, 1.3, 2.3, "pokal")
	a.pokale = []
	const SORTEN := ["Pokal_Schnatz", "Pokal_B", "Pokal_C", "Pokal_A"]
	for i in VITRINEN.size():
		var p: Vector3 = VITRINEN[i]
		a.pr("Vitrine", p, 0.0, { "scale": 1.15 })
		a.pr("Vitrine_Glas", p, 0.0, { "scale": 1.15 })
		a.solid(p.x - 0.55, p.x + 0.55, p.z - 0.35, p.z + 0.35, 0.0, 1.7, null)
		var teile: Array = []
		for k in 3:
			var n: String = SORTEN[(i + k) % 4]
			var h: float = HdProps.size(n).y
			teile.append(a.pr(n, p + Vector3(-0.32 + k * 0.32, 1.03, 0.03 - 0.06 * (k % 2)), 0.25 * (k - 1), { "scale": minf(0.40 / h, 0.74) }))
		a.pokale.append(teile)
	# Stufenregale an den Seitenwänden, voll mit Pokalen; darüber Ehrenschilde
	for s in [-1.0, 1.0]:
		var rx: float = 325.0 + s * 5.66
		var yaw: float = -s * PI / 2
		a.pr("Pokalregal", Vector3(rx, 0, -16.1), yaw)
		a.solid(rx - 0.32, rx + 0.32, -17.7, -14.5, 0.0, 2.7, null)
		var n_ := 0
		for stufe in [[0.895, 0.21, 6, ["Pokal_B", "Pokal_Schnatz", "Pokal_C"], 0.62], [1.17, 0.05, 6, ["Pokal_C", "Pokal_A", "Pokal_Schnatz"], 0.78], [1.46, -0.16, 5, ["Pokal_A", "Pokal_C", "Pokal_A"], 1.0]]:
			for k in int(stufe[2]):
				var z: float = -16.1 + (k - (stufe[2] - 1) / 2.0) * (2.62 / (stufe[2] - 1))
				var o: MeshInstance3D = a.pr(stufe[3][(k + n_) % 3], Vector3(rx - s * float(stufe[1]), stufe[0], z), yaw + 0.12 * sin(k * 2.3 + s), { "scale": float(stufe[4]) * (0.93 + 0.07 * sin(k * 1.7)) })
				if (k * 2 + n_) % 5 == 3:
					o.material_override = HdMat.paint(Color(0.17, 0.14, 0.09), "castle_wall_slates", 3.0, 1.0, 0.4)      # ein paar sind immer angelaufen
			n_ += 1
		for k in 3:
			a.pr("Ehrenschild", Vector3(325.0 + s * 5.95, 2.88, -17.2 + k * 1.1), yaw, { "scale": 1.05 })
		for z in [-19.1, -12.9]:
			for y in [1.35, 1.95]:
				a.pr("Medaille", Vector3(325.0 + s * 5.96, y, z), yaw, { "scale": 1.15 })
		for z in [-18.45, -13.75]:
			a.torch(Vector3(325.0 + s * 5.75, 2.3, z), false, s)
	# Ehrentafeln links und rechts der Tür
	for s in [-1.0, 1.0]:
		a.pr("Ehrentafel", Vector3(325.0 + s * 2.95, 0.95, -11.04), PI)
		a.sign_text(["Vertrauensschüler", "Schulsprecher"][int(s > 0.0)], Vector3(325.0 + s * 2.95, 2.35, -11.115), PI, 13)
	var namen := [["T. V. Riddle", "1944"], ["L. Evans", "1977"], ["J. Potter", "1977"], ["W. Weasley", "1988"], ["P. Weasley", "1991"]]
	for i in namen.size():
		var li: float = 325.0 + 2.95 + (0.49 if i % 2 == 0 else -0.49)
		a.sign_text("%s · %s" % namen[i], Vector3(li, 0.95 + 1.235 - (1 + i) * 0.125, -11.107), PI, 6)
	# Sockel in den Ecken
	for q in [[Vector3(319.95, 0, -11.75), "Schach_Koenig", 0.34], [Vector3(330.05, 0, -11.75), "Pokal_A", 1.25]]:
		a.solid(q[0].x - 0.32, q[0].x + 0.32, q[0].z - 0.32, q[0].z + 0.32, 0.0, 0.95, M.trim)
		a.pr(q[1], q[0] + Vector3(0, 0.95, 0), PI, { "scale": q[2] })
	a.sign_text("Dienst an der Schule:\nTom V. Riddle · 1943", Vector3(330.05, 0.62, -12.09), PI, 9)
	# der Hauspokal in der Mitte
	a.pr("Hauspokal", Vector3(325.0, 0, -15.2), 0.0)
	a.solid(324.6, 325.4, -15.6, -14.8, 0.0, 1.8, null)
	var sp := SpotLight3D.new()
	sp.position = Vector3(325.0, Y0 + 4.3, -13.9)
	sp.rotation = Vector3(-1.18, 0, 0)
	sp.light_color = Color(1.0, 0.86, 0.62)
	sp.light_energy = 3.2
	sp.spot_range = 6.0
	sp.spot_angle = 24.0
	sp.spot_angle_attenuation = 0.8
	a.add_child(sp)
	for k in 4:
		a.pr("Hallenbanner_" + "grhs"[k], Vector3(321.2 + k * 2.533, 4.2, -19.92), 0.0, { "scale": 0.5 })
	_filchs_schild(a)
	a.g.add_interact({ "pos": Vector3(327.95, Y0, -11.9), "r": 1.1, "who": "filch", "label": "Ehrentafel lesen", "immer": true, "on_done": func(): _tafel_lesen(a) })
	a.g.add_interact({ "pos": Vector3(325.0, Y0, -14.1), "r": 1.0, "who": "filch", "label": "Hauspokal ansehen", "immer": true, "on_done": func():
		a.g.bubble(a.g.filch, ["Vier Steine, vier Häuser. Für das Hausmeisterhaus war kein Platz mehr.", "Hundertzwanzig Fingerabdrücke. Ich kenne sie alle beim Namen.", "Einmal im Jahr hebt den einer hoch. Dreihundertvierundsechzig Mal heb ICH ihn hoch. Zum Abstauben."].pick_random(), 3.4, 2.25) })
	stumpf(a, true)

# Nach fünf Tagen Politur schraubt sich Filch sein eigenes Schildchen an die Ehrentafel
const SCHILD_TAGE := 5
static func _filchs_schild(a: Annex) -> void:
	if a.g.ruf and int(a.g.ruf.wege.get("politur", 0)) >= SCHILD_TAGE:
		a.sign_text("A. Filch · Politur", Vector3(327.46, 0.95 + 1.235 - 8 * 0.125, -11.107), PI, 6)

static func politur(a: Annex) -> void:
	var w: Dictionary = a.g.ruf.wege
	w["politur"] = int(w.get("politur", 0)) + 1
	if int(w.politur) == SCHILD_TAGE:
		_filchs_schild(a)
		a.g.ui.toast("[b]Fünfmal poliert![/b] Filch schraubt sein eigenes Schildchen an die Ehrentafel: „A. Filch · Politur“.", 4.0)
		a.g.add_ansehen(3.0, "Sein Name steht jetzt auf der Ehrentafel. Selbst angeschraubt.")

static func _tafel_lesen(a: Annex) -> void:
	var n := int(a.g.ruf.wege.get("politur", 0))
	if n >= SCHILD_TAGE:
		await a.g.say([["filch", "Riddle. Evans. Potter. Weasley. Weasley. … Und da, ganz unten: „A. Filch · Politur“."], ["filch", "Das Schönste von allen. Und das EINZIGE ohne Fingerabdrücke."]])
	else:
		await a.g.say([["filch", "Riddle. Evans. Potter. Weasley. Und NOCH ein Weasley. Und wer hat die alle poliert? Steht nirgends."],
			["filch", "Ganz unten ist noch ein Schildchen frei. Wenn ich hier noch %s poliere, schraub ich mich selber dran." % ("%d-mal" % (SCHILD_TAGE - n) if SCHILD_TAGE - n > 1 else "einmal")]])

# angelaufen (matt, dunkel) bzw. poliert
static func stumpf(a: Annex, an: bool, i := -1) -> void:
	for v in a.pokale.size():
		if i >= 0 and v != i:
			continue
		for o: MeshInstance3D in a.pokale[v]:
			o.material_override = HdMat.paint(Color(0.17, 0.14, 0.09), "castle_wall_slates", 3.0, 1.0, 0.4) if an else null

static func tueren(a: Annex) -> void:
	Nerhegeb.tueren(a)
	Kranken.tueren(a)
	Eulerei.tueren(a)
	Gewaechshaus.tueren(a)
	Uhrturm.tueren(a)
	a.add_door(TOR, "Zu den Klassenzimmern", VOR, PI)
	a.add_door(Vector3(279.0, Y0, 15.2), "Zum Korridor", Vector3(3.0, 0, -50.0) + Vector3(-0.4, 0, 0), -PI / 2)
	a.add_door(Vector3(306.2, Y0, -26.0), "Ins Mädchenklo", Vector3(28.9, Y0, -18.2), -PI / 2)
	a.add_door(Vector3(29.3, Y0, -18.2), "Zu den Klassenzimmern", Vector3(305.6, Y0, -26.0), -PI / 2)
	a.add_door(Vector3(325.0, Y0, -11.75), "Zum Treppenhaus", Vector3(36.6, Y0 + 10.0, 16.5), -PI / 2)

static func flur_tuer(a: Annex) -> void:          # Türen außerhalb des Flurs
	a.door_mesh(Vector3(3.72, -Y0, -50.0), -PI / 2, 1.3, 2.3, "treppen", 0.4)
	a.sign_text("Klassenzimmer", Vector3(3.45, -Y0 + 2.95, -50.0), -PI / 2, 26)
