# Die Winkelgasse (Bonusgeschichte „Einkaufstag“): Hinterhof mit Backsteinmauer, krumme Ladenstraße, Vorplatz mit Gringotts.
# Dazu getrennt gelegene Räume: Ollivanders Laden, Schalterhalle, Kwikzauber-Büro, der Fahrende Ritter innen, die Landstraße.
# Die Straße läuft von z = +4,5 (Mauer) nach −z; Gringotts steht bei z = −67.
class_name Gasse
extends Station

const ENDE := -49.0
const MAUER := 4.6
const STAB := Vector3(-30, -40, 0)          # Ollivander innen (Tür im Süden)
const BANK := Vector3(0, -40, -90)          # Schalterhalle (Tür im Süden bei z = −77)
const KWIK := Vector3(30, -40, 0)           # Kwikzauber-Büro
const BUS := Vector3(60, -40, 0)            # Fahrgastraum
const VERLIES := Vector3(-60, -40, 0)       # Verlies der Hausmeisterei
const LAND := Vector3(220, -40, 0)          # nächtliche Landstraße
# [Modell, Breite, Farbe der Front, Schild, Aushänger, Schlüssel]
const WEST := [
	["Haus_Breit", 6.0, Color(0.20, 0.13, 0.08), "", "", "w0"],
	["Laden_Kessel", 5.6, Color(0.07, 0.09, 0.10), "Kesselladen", "Zeichen_Kessel", "kessel"],
	["Laden_Eule", 5.0, Color(0.24, 0.13, 0.05), "Eeylops Eulenkaufhaus", "Zeichen_Eule", "eule"],
	["Laden_Buch", 6.2, Color(0.05, 0.13, 0.09), "Flourish & Blotts", "Zeichen_Buchladen", "buch"],
	["Haus_Schmal", 4.6, Color(0.22, 0.17, 0.10), "", "", "w4"],
	["Laden_Eis", 6.2, Color(0.55, 0.26, 0.30), "Florean Fortescues Eissalon", "Zeichen_Eis", "eis"],
	["Laden_Robe", 5.8, Color(0.16, 0.08, 0.22), "Madam Malkins Anzüge für alle Gelegenheiten", "Zeichen_Schere", "robe"],
	["Laden_Besen", 5.6, Color(0.28, 0.05, 0.05), "Qualität für Quidditch", "", "besen"],
	["Haus_Breit", 6.0, Color(0.10, 0.12, 0.17), "", "", "w8"]]
const OST := [
	["Haus_Schmal", 4.6, Color(0.12, 0.16, 0.10), "", "", "o0"],
	["Laden_Apotheke", 5.0, Color(0.05, 0.12, 0.11), "Slug & Jiggers Apotheke", "Zeichen_Moerser", "apotheke"],
	["Laden_Putz", 5.4, Color(0.06, 0.22, 0.26), "Mrs. Skowers Haus der Reinlichkeit", "Zeichen_Eimer", "putz"],
	["Laden_Stab", 4.4, Color(0.045, 0.04, 0.035), "Ollivander – Gute Zauberstäbe seit 382 v. Chr.", "Zeichen_Stab", "stab"],
	["Haus_Tor", 5.2, Color(0.10, 0.09, 0.08), "", "", "tor"],
	["Laden_Scherz", 5.6, Color(0.45, 0.17, 0.03), "Freud und Leid – Laden für Zauberscherze", "Zeichen_Narr", "scherz"],
	["Laden_Tier", 5.2, Color(0.09, 0.15, 0.06), "Magische Menagerie", "", "tier"],
	["Haus_Breit", 6.0, Color(0.17, 0.09, 0.07), "", "", "o7"],
	["Laden_Apotheke", 5.0, Color(0.16, 0.13, 0.04), "Wahrsage-Bedarf Madame Zuckerguss", "", "o8"],
	["Haus_Schmal", 4.6, Color(0.14, 0.10, 0.16), "", "", "o9"]]
const PUTZ := [Color(0.62, 0.55, 0.42), Color(0.60, 0.46, 0.34), Color(0.52, 0.52, 0.46), Color(0.64, 0.58, 0.36), Color(0.50, 0.44, 0.46), Color(0.58, 0.50, 0.44)]

var laden := {}                # Schlüssel → { "p": Punkt vor der Tür, "yaw": Blick auf den Laden, "z": Mitte }
var ziegel: MultiMeshInstance3D
var ziegel_xf: Array = []
var riegel: StaticBody3D       # sperrt den Torbogen, bis die Mauer aufgeht
var lampen: Array = []
var wimpel: Array = []

static func mitte(z: float) -> float:
	return 1.7 * sin((z - 3.0) * 0.105) * smoothstep(5.0, -4.0, z) * smoothstep(-54.0, -44.0, z)

static func steig(z: float) -> float:
	return (mitte(z + 0.1) - mitte(z - 0.1)) / 0.2

func build(parent: Node3D) -> void:
	root = Node3D.new()
	root.name = "Winkelgasse"
	parent.add_child(root)
	_boden()
	_reihe(WEST, -1.0)
	_reihe(OST, 1.0)
	_platz()
	_hof()
	_auslagen()
	_wimpel()
	_ollivander()
	_bank()
	_kwik()
	_verlies()
	_bus()
	_landstrasse()
	spots.start = Vector3(0.0, 0, 8.4)

func _boden() -> void:
	box(Vector3(0, -0.5, -30), Vector3(60, 1.0, 90), hd("cobble", Color(0.30, 0.285, 0.265), {"scale": 0.55, "normal_strength": 1.3}))
	# Rinne in der Straßenmitte
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 60
	for i in n + 1:
		var z := lerpf(MAUER - 0.4, ENDE - 2.0, float(i) / n)
		for s in [-0.17, 0.17]:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(s, z))
			st.add_vertex(Vector3(mitte(z) + s, 0.006, z))
	for i in n:
		for k in [0, 1, 2, 1, 3, 2]:
			st.add_index(i * 2 + k)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = hd("flag", Color(0.17, 0.165, 0.155), {"scale": 1.6})
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)

func _haus(e: Array, p: Vector3, yaw: float, i: int) -> void:
	var wand := hd("plaster_old", PUTZ[i % PUTZ.size()], {"scale": 0.5})
	var front := HdMat.surf("wood_dark", e[2], {"scale": 1.5, "local_space": true, "rough_mul": 0.55})
	var h := prop(e[0], p, yaw, {"mat": {"Gasse_Wand": wand, "Gasse_Front": front}})
	h.extra_cull_margin = 1.0
	if e[0] == "Haus_Tor":
		for s in [-1.0, 1.0]:
			var q := p + Basis(Vector3.UP, yaw) * Vector3(s * 1.85, 1.6, -0.6)
			add_collider(q, Vector3(1.6, 3.4, 1.4), yaw)
			add_collider(p + Basis(Vector3.UP, yaw) * Vector3(s * 1.25, 1.6, -3.0), Vector3(0.3, 3.4, 4.0), yaw)
			box(Vector3(s * 1.2, 1.55, -3.1), Vector3(0.24, 3.1, 4.0), hd("brick", Color(0.13, 0.10, 0.09)), false, h)
		add_collider(p + Basis(Vector3.UP, yaw) * Vector3(0, 1.6, -4.6), Vector3(3.0, 3.4, 0.3), yaw)
		var ew := box(Vector3(0, 1.55, -4.55), Vector3(2.5, 3.1, 0.2), hd("brick", Color(0.11, 0.085, 0.08)), false, h)
		ew.name = "Ende"
		box(Vector3(0, 3.05, -3.1), Vector3(2.5, 0.1, 4.0), HdProps.material("Holz_Dunkel"), false, h)
	else:
		add_collider(p + Basis(Vector3.UP, yaw) * Vector3(0, 2.0, -2.2), Vector3(e[1], 4.0, 4.6), yaw)
	if e[3] != "":
		sign_schrift(e[3], p, yaw, e[1] - 0.7, e[2])
	if e[4] != "":
		var a: float = (e[1] * 0.5 - 0.35) * (1.0 if i % 2 else -1.0)
		prop(e[4], p + Basis(Vector3.UP, yaw) * Vector3(a, 3.35, 0.22), yaw)

# Goldene Schrift auf dem Gebälk
func sign_schrift(t: String, p: Vector3, yaw: float, w: float, c: Color) -> void:
	var l := Label3D.new()
	l.text = t
	l.font = load("res://fonts/IMFellEnglish.woff")
	l.font_size = 120
	l.pixel_size = 0.0030
	var br := l.font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 120).x * l.pixel_size
	if br > w:
		l.pixel_size *= w / br
	l.modulate = Color(0.92, 0.74, 0.36) if c.get_luminance() < 0.3 else Color(0.30, 0.06, 0.06)
	l.outline_size = 0
	l.shaded = true
	l.double_sided = false
	l.position = p + Basis(Vector3.UP, yaw) * Vector3(0, 3.03, 0.235)
	l.rotation.y = yaw
	root.add_child(l)

func _reihe(liste: Array, s: float) -> void:
	var z := 3.6
	for i in liste.size():
		var e: Array = liste[i]
		var w: float = e[1]
		var zm: float = z - w / 2.0
		z -= w + 0.12
		var yaw := s * -PI / 2.0 + atan(steig(zm))
		var p := Vector3(mitte(zm) + s * 3.95, 0, zm)
		_haus(e, p, yaw, i + (3 if s > 0 else 0))
		laden[e[5]] = { "p": p - Vector3(s * 1.15, 0, 0), "yaw": yaw + PI, "z": zm, "s": s, "o": p, "h": yaw }
	# dahinter: dunkle Wand, falls zwischen den Häusern ein Spalt bleibt
	box(Vector3(s * 7.4, 4.0, -22.0), Vector3(0.4, 8.0, 54.0), HdProps.material("Gasse_Dunkel"), true)

func _platz() -> void:
	prop("Gringotts", Vector3(0, 0, -66.0), 0.0)
	add_collider(Vector3(0, 4.0, -70.0), Vector3(15.2, 8.0, 8.2))
	for s in [-1.0, 1.0]:
		add_collider(Vector3(s * 4.8, 4.0, -65.4), Vector3(4.6, 8.0, 1.6))
	# Stufen als Rampe
	var r := add_collider(Vector3(0, 0.33, -63.0), Vector3(13.4, 0.2, 2.9))
	r.rotation.x = atan2(1.0, 2.1)
	add_collider(Vector3(0, 0.5, -65.1), Vector3(13.0, 1.0, 2.2))
	var t := Label3D.new()
	t.text = "GRINGOTTS"
	t.font = load("res://fonts/Caladea-Bold.ttf") if ResourceLoader.exists("res://fonts/Caladea-Bold.ttf") else load("res://fonts/IMFellEnglish.woff")
	t.font_size = 200
	t.pixel_size = 0.0036
	t.modulate = Color(0.62, 0.44, 0.15)
	t.outline_size = 0
	t.shaded = true
	t.position = Vector3(1.22, 8.62, -64.4)
	t.rotation.z = -0.02
	root.add_child(t)
	var i := 0
	for q in [[-9.6, -53.2, 1.35, "Haus_Breit"], [-11.4, -59.4, 1.75, "Haus_Schmal"], [9.6, -53.0, -1.35, "Laden_Robe"], [11.4, -59.0, -1.75, "Haus_Breit"], [-12.2, -65.0, 1.57, "Haus_Breit"], [12.2, -65.0, -1.57, "Haus_Schmal"]]:
		_haus([q[3], 5.8, [Color(0.09, 0.12, 0.15), Color(0.2, 0.1, 0.06), Color(0.12, 0.07, 0.17)][i % 3], "Brauerei & Söhne (geschlossen wegen Riecht)" if i == 2 else "", ""], Vector3(q[0], 0, q[1]), q[2], i + 1)
		i += 1
	for s in [-1.0, 1.0]:
		box(Vector3(s * 8.4, 3.0, -50.0), Vector3(3.4, 6.0, 0.4), hd("brick", Color(0.26, 0.17, 0.13)))
		box(Vector3(s * 10.0, 3.0, -68.5), Vector3(6.0, 6.0, 0.4), hd("brick", Color(0.26, 0.17, 0.13)))
		_laterne(Vector3(s * 5.6, 0, -60.8))
		_laterne(Vector3(s * 6.4, 0, -51.6))
	_reklame(Vector3(6.55, 5.35, 0), 1.0, ["MRS. SKOWERS", "Allzweck-Magischer-", "Sauerei-Entferner", "Weg mit dem Schmerz,", "weg mit dem Fleck!"], Color(0.12, 0.30, 0.34))
	_reklame(Vector3(-6.55, 5.35, 0), -1.0, ["KWIKZAUBER", "Magie für Anfänger", "Schämen Sie sich nicht!", "Schreiben Sie uns", "(diskreter Umschlag)"], Color(0.34, 0.12, 0.36))
	for s in [-1.0, 1.0]:
		prop("Parkbank", Vector3(s * 7.4, 0, -56.4), s * -PI / 2)
		add_collider(Vector3(s * 7.4, 0.4, -56.4), Vector3(0.7, 0.8, 1.8))

# Verblasste Werbung auf der Giebelwand des letzten Hauses (schaut nach Gringotts)
func _reklame(p: Vector3, s: float, zeilen: Array, c: Color) -> void:
	var l: Dictionary = laden["o9" if s > 0 else "w8"]
	var zi: float = l.z - (2.3 if s > 0 else 3.0)
	var n := Node3D.new()
	n.position = Vector3(mitte(l.z) + s * 6.45, p.y, zi - 0.16)
	n.rotation.y = PI + (l.h + s * PI / 2.0)
	root.add_child(n)
	box(Vector3.ZERO, Vector3(3.7, 3.5, 0.03), hd("plaster_old", c, {"scale": 0.7}), false, n)
	for q in [[0.0, 1.78, 3.84, 0.09], [0.0, -1.78, 3.84, 0.09], [-1.88, 0.0, 0.09, 3.5], [1.88, 0.0, 0.09, 3.5]]:
		box(Vector3(q[0], q[1], 0.02), Vector3(q[2], q[3], 0.06), hd("wood_dark", Color(0.42, 0.34, 0.2)), false, n)
	for i in zeilen.size():
		var t := Label3D.new()
		t.text = zeilen[i]
		t.font = load("res://fonts/IMFellEnglish.woff")
		t.font_size = 110
		t.pixel_size = [0.0043, 0.0034, 0.0038, 0.0027, 0.0027][i]
		var br := t.font.get_string_size(t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 110).x * t.pixel_size
		if br > 3.4:
			t.pixel_size *= 3.4 / br
		t.modulate = Color(0.86, 0.80, 0.64) if i != 2 else Color(0.90, 0.72, 0.34)
		t.outline_size = 0
		t.shaded = true
		t.double_sided = false
		t.position = Vector3(0, [1.25, 0.62, 0.10, -0.75, -1.22][i], 0.03)
		n.add_child(t)

func _laterne(p: Vector3) -> void:
	prop("Laternenpfahl", p)
	add_collider(p + Vector3.UP * 1.3, Vector3(0.24, 2.6, 0.24))
	var ol := OmniLight3D.new()
	ol.position = p + Vector3.UP * 3.0
	ol.light_color = Color(1.0, 0.75, 0.45)
	ol.light_energy = 0.0
	ol.omni_range = 10.0
	root.add_child(ol)
	lampen.append(ol)

# ---------------- Hinterhof des Tropfenden Kessels: die Mauer, die sich öffnet ----------------
const BOGEN_R := 1.32
const BOGEN_H := 1.65          # Kämpfer; Scheitel bei H + R
func _im_bogen(x: float, y: float) -> bool:
	return absf(x) < BOGEN_R and y < BOGEN_H or Vector2(x, y - BOGEN_H).length() < BOGEN_R

func _hof() -> void:
	var zm := hd("brick", Color(0.32, 0.165, 0.12), {"scale": 1.15})
	box(Vector3(0, 0.01, 7.6), Vector3(8.0, 0.02, 6.4), hd("flag", Color(0.24, 0.225, 0.205)), false)
	for s in [-1.0, 1.0]:
		box(Vector3(s * 4.0, 1.9, 7.7), Vector3(0.4, 3.8, 6.4), zm)
	box(Vector3(0, 3.0, 10.9), Vector3(8.4, 6.0, 0.4), hd("plaster_old", Color(0.42, 0.36, 0.27)))
	# Hintertür des Gasthauses
	box(Vector3(0, 1.1, 10.66), Vector3(1.05, 2.2, 0.08), HdProps.material("Holz_Tuer"), false)
	for q in [[0.0, 2.26, 1.35, 0.14], [-0.6, 1.1, 0.14, 2.2], [0.6, 1.1, 0.14, 2.2]]:
		box(Vector3(q[0], q[1], 10.62), Vector3(q[2], q[3], 0.16), HdProps.material("Holz_Balken"), false)
	sign_board(Vector3(0, 2.75, 10.6), 2.6, 0.42, "Zum Tropfenden Kessel", PI, Color(0.08, 0.05, 0.03), 80)
	prop("Zeichen_Kessel", Vector3(-2.2, 3.4, 10.68), PI)
	# Mauer: volle Ziegel links, rechts und über dem Bogen; im Bogen lauter einzelne
	for s in [-1.0, 1.0]:
		box(Vector3(s * (BOGEN_R + 0.14 + 1.27), 1.9, MAUER), Vector3(2.54, 3.8, 0.42), zm)
	var fest: Array = []
	var bw := 0.235
	var bh := 0.078
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for j in int(3.8 / bh):
		var y := (j + 0.5) * bh
		for i in range(-7, 8):
			var x := (i + (0.5 if j % 2 else 0.0)) * bw
			if absf(x) > BOGEN_R + 0.2:
				continue
			var t := Transform3D(Basis(Vector3.UP, rng.randf_range(-0.03, 0.03)), Vector3(x, y, MAUER + rng.randf_range(-0.012, 0.012)))
			if _im_bogen(x, y):
				ziegel_xf.append(t)
			else:
				fest.append(t)
	ziegel = _ziegel(ziegel_xf)
	_ziegel(fest)
	box(Vector3(0, 3.86, MAUER), Vector3(8.4, 0.12, 0.56), hd("trim", Color(0.40, 0.37, 0.32)), false)
	riegel = add_collider(Vector3(0, 1.9, MAUER), Vector3(2.9, 3.8, 0.42))
	add_collider(Vector3(0, 3.4, MAUER), Vector3(2.9, 0.8, 0.42))
	prop("Muelldeckel", Vector3(2.9, 0.72, 5.7), 0.4)
	prop("Fass", Vector3(2.9, 0, 5.7), 0.4)
	add_collider(Vector3(2.9, 0.45, 5.7), Vector3(0.7, 0.9, 0.7))
	prop("Fass", Vector3(-3.1, 0, 9.6), 1.0)
	prop("Fass", Vector3(-2.4, 0, 9.9), 2.0)
	add_collider(Vector3(-2.8, 0.45, 9.8), Vector3(1.4, 0.9, 0.9))
	prop("Kiste", Vector3(3.1, 0, 9.7), 0.2)
	add_collider(Vector3(3.1, 0.4, 9.7), Vector3(0.9, 0.8, 0.9))
	add_collider(Vector3(0, 3.0, 11.0), Vector3(9, 8, 0.6))

func _ziegel(xf: Array) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = HdMat.box(Vector3(0.228, 0.071, 0.40), 0.006)
	mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	var m := HdMat.surf("plaster_old", Color(0.36, 0.17, 0.115), {"scale": 1.7, "normal_strength": 1.4})
	mi.material_override = m
	mi.custom_aabb = AABB(Vector3(-4, -1, MAUER - 2), Vector3(8, 6, 4))
	root.add_child(mi)
	return mi

# f 0..1: die Ziegel drehen sich vom dritten Stein aus weg und fahren in den Bogenrand
func mauer(f: float) -> void:
	var kern := Vector2(0.35, 1.35)
	for i in ziegel_xf.size():
		var t: Transform3D = ziegel_xf[i]
		var p := Vector2(t.origin.x, t.origin.y)
		var r := p.distance_to(kern) / 2.6
		var k := clampf((f * 1.7 - r) / 0.55, 0.0, 1.0)
		k = k * k * (3.0 - 2.0 * k)
		var zu := Vector2(signf(p.x if absf(p.x) > 0.01 else 0.1) * (BOGEN_R + 0.12), p.y)
		if p.y > BOGEN_H:
			zu = Vector2(0, BOGEN_H) + (p - Vector2(0, BOGEN_H)).normalized() * (BOGEN_R + 0.12) if p.distance_to(Vector2(0, BOGEN_H)) > 0.01 else Vector2(0, BOGEN_H + BOGEN_R)
		var q := p.lerp(zu, k)
		var b := Basis(Vector3(signf(p.x) * 0.3, 1, 0).normalized(), k * PI * 1.5) * t.basis
		b = b.scaled(Vector3.ONE * lerpf(1.0, 0.04, smoothstep(0.72, 1.0, k)))
		ziegel.multimesh.set_instance_transform(i, Transform3D(b, Vector3(q.x, q.y, t.origin.z + sin(k * PI) * 0.42)))
	if f >= 1.0:
		ziegel.visible = false
		if is_instance_valid(riegel):
			riegel.queue_free()

# ---------------- Auslagen ----------------
func vor(k: String, seit: float, ab := 0.75) -> Vector3:
	var l: Dictionary = laden[k]
	return (l.o as Vector3) + Basis(Vector3.UP, l.h) * Vector3(seit, 0, ab)

func _stell(name: String, k: String, seit: float, ab: float, dreh: float, gr: Vector3) -> void:
	var p := vor(k, seit, ab)
	var y: float = laden[k].h + dreh
	prop(name, p, y)
	add_collider(p + Vector3.UP * gr.y / 2.0, gr, y)

func _auslagen() -> void:
	_stell("Kesselstapel", "kessel", 1.5, 0.75, 0.0, Vector3(1.5, 0.9, 1.1))
	_stell("Kaefige", "eule", -1.55, 0.62, 0.0, Vector3(1.3, 1.2, 0.6))
	_stell("Buechertisch", "buch", 1.9, 0.72, 0.0, Vector3(1.5, 0.8, 0.7))
	_stell("Buechertisch", "buch", -1.9, 0.72, PI, Vector3(1.5, 0.8, 0.7))
	_stell("Putzkiste", "putz", -1.2, 0.62, 0.0, Vector3(1.4, 0.9, 0.7))
	_stell("Kaefige", "tier", 1.6, 0.62, 0.0, Vector3(1.3, 1.2, 0.6))
	_stell("Fass", "apotheke", -1.5, 0.62, 0.0, Vector3(0.7, 0.9, 0.7))
	_stell("Fass", "w8", 1.9, 0.6, 0.4, Vector3(0.7, 0.9, 0.7))
	_stell("Kiste", "scherz", -1.95, 0.62, 0.15, Vector3(0.8, 0.8, 0.8))
	_stell("Kiste", "o7", 1.6, 0.6, 0.3, Vector3(0.8, 0.8, 0.8))
	_stell("Truhe", "besen", -1.8, 0.62, 0.0, Vector3(0.9, 0.6, 0.6))
	# Eissalon: Tische unter Schirmen, links und rechts der Tür
	for s in [-1.0, 1.0]:
		var p := vor("eis", s * 2.05, 1.05)
		prop("Eistisch", p, s)
		add_collider(p + Vector3.UP * 0.4, Vector3(0.6, 0.8, 0.6))
		for a in [0.0, PI]:
			var q := vor("eis", s * 2.05 + cos(a) * 0.72, 1.05)
			prop("Eisstuhl", q, laden.eis.h + (-PI / 2 if a == 0.0 else PI / 2))
		var c := HdProps.material("Schirm_A").duplicate() as StandardMaterial3D
		c.albedo_color = Color(0.72, 0.30, 0.36)
		c.backlight = Color(0.4, 0.14, 0.16)
		prop("Sonnenschirm", vor("eis", s * 2.05, 0.62) + Vector3.UP * 0.35, 0.3, {"mat": {"Schirm_A": c}, "scale": 0.9})
	for k in ["w4", "o0", "o7", "robe"]:
		var l := laden[k] as Dictionary
		var h := prop("Laterne_Arm", (l.o as Vector3) + Basis(Vector3.UP, l.h) * Vector3(0.0 if k != "robe" else 2.75, 3.0, 0.30), l.h)
		h.name = "Lampe_" + k

func _wimpel() -> void:
	var fa := [Color(0.50, 0.07, 0.07), Color(0.60, 0.42, 0.08), Color(0.08, 0.22, 0.12), Color(0.10, 0.14, 0.36)]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in [Vector3(-0.13, 0, 0), Vector3(0.13, 0, 0), Vector3(0, -0.34, 0)]:
		st.set_normal(Vector3.BACK)
		st.add_vertex(v)
	var me := st.commit()
	var xf: Array = []
	var co: Array = []
	var seil := HdProps.material("Holz_Dunkel")
	var i := 0
	for z in [-3.0, -13.5, -24.0, -34.5, -44.0]:
		var a := Vector3(mitte(z) - 3.7, 6.4 + 0.5 * sin(z), z - 1.2)
		var b := Vector3(mitte(z) + 3.7, 6.2 + 0.5 * cos(z), z + 1.2)
		var q := Vector3.ZERO
		for k in 25:
			var f := k / 24.0
			var p := a.lerp(b, f) - Vector3.UP * 0.75 * sin(f * PI)
			if k > 0:
				var c := cyl((p + q) / 2.0, 0.008, p.distance_to(q) + 0.01, seil, "y", null, -1.0, 6)
				c.basis = Basis(Quaternion(Vector3.UP, (p - q).normalized()))
				c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				xf.append(Transform3D(Basis(Vector3.UP, atan2(-(b - a).z, (b - a).x)), (p + q) / 2.0))
				co.append(fa[i % 4])
				i += 1
			q = p
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = me
	mm.instance_count = xf.size()
	for k in xf.size():
		mm.set_instance_transform(k, xf[k])
		mm.set_instance_color(k, co[k])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.9
	m.backlight_enabled = true
	m.backlight = Color(0.25, 0.2, 0.15)
	mi.material_override = m
	root.add_child(mi)

# ---------------- Räume ----------------
func _raum(o: Vector3, gr: Vector3, boden: Material, wand: Material, decke: Material) -> void:
	box(o + Vector3(0, -0.1, 0), Vector3(gr.x + 0.6, 0.2, gr.z + 0.6), boden)
	box(o + Vector3(0, gr.y + 0.1, 0), Vector3(gr.x + 0.6, 0.2, gr.z + 0.6), decke)
	for s in [-1.0, 1.0]:
		box(o + Vector3(s * (gr.x / 2 + 0.15), gr.y / 2, 0), Vector3(0.3, gr.y, gr.z + 0.6), wand)
		box(o + Vector3(0, gr.y / 2, s * (gr.z / 2 + 0.15)), Vector3(gr.x, gr.y, 0.3), wand)

func licht(p: Vector3, c: Color, e: float, r: float, schatten := false) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = p
	l.light_color = c
	l.light_energy = e
	l.omni_range = r
	l.shadow_enabled = schatten
	root.add_child(l)
	return l

func _tuer_innen(p: Vector3, yaw: float, glas := true) -> void:
	var t := Node3D.new()
	t.position = p
	t.rotation.y = yaw
	root.add_child(t)
	box(Vector3(0, 1.1, 0), Vector3(1.0, 2.2, 0.07), HdProps.material("Holz_Tuer"), false, t)
	if glas:
		var gl := HdProps.material("Glas_Tag").duplicate() as StandardMaterial3D
		gl.emission_energy_multiplier = 0.32
		box(Vector3(0, 1.5, 0.04), Vector3(0.66, 1.0, 0.02), gl, false, t)
	else:
		for y in [0.62, 1.55]:
			box(Vector3(0, y, 0.04), Vector3(0.62, 0.72, 0.03), HdProps.material("Holz_Balken"), false, t)
		box(Vector3(0.38, 1.05, 0.07), Vector3(0.05, 0.05, 0.08), HdProps.material("Messing"), false, t)
	for q in [[0.0, 2.27, 1.3, 0.14], [-0.57, 1.12, 0.14, 2.24], [0.57, 1.12, 0.14, 2.24]]:
		box(Vector3(q[0], q[1], 0.03), Vector3(q[2], q[3], 0.14), HdProps.material("Holz_Balken"), false, t)

func _ollivander() -> void:
	var o := STAB
	_raum(o, Vector3(5.6, 3.6, 8.0), hd("wood", Color(0.22, 0.15, 0.09)), hd("panel", Color(0.16, 0.11, 0.075)), hd("plaster_old", Color(0.34, 0.29, 0.22)))
	for s in [-1.0, 1.0]:
		for k in 4:
			prop("Stabregal", o + Vector3(s * 2.55, 0, -3.1 + k * 1.64), -s * PI / 2)
		add_collider(o + Vector3(s * 2.55, 1.5, -0.6), Vector3(0.5, 3.0, 6.8))
	for k in 3:
		prop("Stabregal", o + Vector3(-1.64 + k * 1.64, 0, -3.76), 0.0)
	add_collider(o + Vector3(0, 1.5, -3.76), Vector3(5.0, 3.0, 0.5))
	prop("Schreibtisch", o + Vector3(0.1, 0, -1.35), PI)
	add_collider(o + Vector3(0.1, 0.4, -1.35), Vector3(1.7, 0.85, 0.8))
	prop("Leselampe", o + Vector3(0.75, 0.79, -1.4), 0.4)
	prop("Stuhl_Einfach", o + Vector3(1.55, 0, 1.9), -2.2)
	prop("Bibliotheksleiter", o + Vector3(-1.9, 0, -0.7), PI / 2)
	add_collider(o + Vector3(-1.95, 1.0, -0.7), Vector3(0.6, 2.0, 0.7))
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var xf: Array = []
	for i in 34:
		var h := i / 5
		xf.append(Transform3D(Basis(Vector3.UP, PI / 2 + rng.randf_range(-0.2, 0.2)), o + Vector3(-1.5 + (i % 5) * 0.1 + rng.randf_range(-0.02, 0.02), 0.0 + h * 0.055, 2.6 + rng.randf_range(-0.04, 0.04))))
	HdProps.viele(root, "Stabschachtel", xf)
	_tuer_innen(o + Vector3(0, 0, 3.96), PI)
	prop("Kronleuchter", o + Vector3(0, 3.55, 0.3))
	licht(o + Vector3(0, 2.5, 0.8), Color(1.0, 0.74, 0.44), 1.5, 7.0, true)
	licht(o + Vector3(0.6, 1.5, -1.2), Color(1.0, 0.78, 0.5), 0.8, 3.5)
	licht(o + Vector3(0, 1.7, 3.4), Color(0.75, 0.85, 1.0), 0.7, 4.0)

func _bank() -> void:
	var o := BANK
	var marmor := HdProps.material("Marmor_Weiss")
	_raum(o, Vector3(15.0, 9.0, 26.0), hd("tile", Color(0.42, 0.40, 0.36), {"scale": 0.35, "rough_mul": 0.45}), hd("trim", Color(0.55, 0.52, 0.45), {"scale": 0.5}), hd("plaster", Color(0.50, 0.46, 0.38)))
	box(o + Vector3(0, 0.005, 0), Vector3(3.2, 0.012, 24.0), HdProps.material("Marmor_Dunkel"), false)
	for s in [-1.0, 1.0]:
		for k in 6:
			var z := -10.5 + k * 4.2
			cyl(o + Vector3(s * 6.6, 4.3, z), 0.42, 8.6, marmor, "y", null, 0.38, 32)
			for q in [[0.25, 0.5, 0.62], [8.5, 0.5, 0.64]]:
				box(o + Vector3(s * 6.6, q[0], z), Vector3(q[2] * 2, q[1], q[2] * 2), marmor, false)
			add_collider(o + Vector3(s * 6.6, 2.0, z), Vector3(0.9, 4.0, 0.9))
		for k in 8:
			var p := o + Vector3(s * 4.3, 0, -9.8 + k * 2.42)
			prop("Bankpult", p, -s * PI / 2)
			prop("Leselampe", p + Vector3(-s * 0.1, 1.55, 0.75), -s * PI / 2, {"scale": 0.8})
			prop(["Muenzwaage", "Muenzstapel", "Muenzhaufen", "Buecherstapel"][(k + (1 if s > 0 else 0)) % 4], p + Vector3(0, 1.555, -0.55), k * 1.0, {"scale": 0.7})
		add_collider(o + Vector3(s * 4.5, 0.8, -1.3), Vector3(1.6, 1.6, 19.6))
	prop("Bankpult", o + Vector3(0, 0, -10.6), 0.0, {"scale": 1.18})
	add_collider(o + Vector3(0, 0.9, -10.8), Vector3(2.7, 1.8, 1.6))
	# Tür zu den Verliesen hinter dem Hauptschalter
	prop("Verliestuer", o + Vector3(-3.4, 0.05, -12.85), 0.0)
	sign_board(o + Vector3(-3.4, 3.1, -12.9), 2.4, 0.4, "Zu den Verliesen", 0.0, Color(0.05, 0.04, 0.03), 80)
	for k in 3:
		prop("Kronleuchter", o + Vector3(0, 7.4, -8.0 + k * 8.0), 0.0, {"scale": 2.3})
		licht(o + Vector3(0, 6.0, -8.0 + k * 8.0), Color(1.0, 0.78, 0.5), 3.0, 13.0, k == 1)
	_tuer_innen(o + Vector3(0, 0, 12.96), PI)
	licht(o + Vector3(0, 2.4, 11.8), Color(0.8, 0.88, 1.0), 1.2, 6.0)
	for i in [[0, 5.4, "Fremder, komm du nur herein, doch lass dir dies ’ne Warnung sein."]]:
		var l := label(i[2], o + Vector3(0, i[1], -12.94), 150, Color(0.85, 0.66, 0.3), 0.0)
		l.outline_size = 0

func _kwik() -> void:
	var o := KWIK
	_raum(o, Vector3(2.7, 2.5, 3.4), hd("wood", Color(0.20, 0.14, 0.09)), hd("plaster_old", Color(0.40, 0.30, 0.38)), hd("plaster_old", Color(0.36, 0.33, 0.28)))
	prop("Schreibtisch", o + Vector3(0.1, 0, -0.75), PI, {"scale": 0.8})
	add_collider(o + Vector3(0.1, 0.4, -0.75), Vector3(1.5, 0.8, 0.7))
	prop("Stuhl_Einfach", o + Vector3(0.75, 0, 0.75), -2.5)
	prop("Regal", o + Vector3(-1.2, 0, 0.3), PI / 2, {"scale": 0.8}) if HdProps.mesh("Regal") else null
	add_collider(o + Vector3(-1.2, 1.0, 0.3), Vector3(0.4, 2.0, 1.2))
	for i in 5:
		prop("Kwikzauber", o + Vector3(0.45, 0.66 + i * 0.012, -0.72), 0.2 + i * 0.13, {"scale": 0.8})
	prop("Teetasse", o + Vector3(-0.35, 0.66, -0.62), 0.3)
	var rk := RandomNumberGenerator.new()          # Regal voller Kursheftchen (unverkauft) und Ordner
	rk.seed = 21
	var hefte: Array = []
	for f in 4:
		var y: float = [0.12, 0.72, 1.31, 1.91][f] * 0.8 + 0.004
		var z := -0.36
		while z < 0.98:
			if rk.randf() < 0.3:
				prop("Buecherstapel", o + Vector3(-1.22, y, z), rk.randf_range(-0.3, 0.3), {"scale": 0.85})
				z += 0.36
			else:
				var hoch := rk.randi_range(5, 17)
				for k in hoch:
					hefte.append(Transform3D(Basis(Vector3.UP, PI / 2 + rk.randf_range(-0.13, 0.13)), o + Vector3(-1.2 + rk.randf_range(-0.012, 0.012), y + k * 0.0205, z)))
				z += 0.23
	HdProps.viele(root, "Kwikzauber", hefte)
	_tuer_innen(o + Vector3(0, 0, 1.68), PI)
	# Tür nach hinten. Dahinter steht jemand.
	_tuer_innen(o + Vector3(1.32, 0, -0.2), -PI / 2, false)
	sign_board(o + Vector3(0, 2.05, -1.66), 2.2, 0.42, "KWIKZAUBER – Hauptsitz (Welt)", 0.0, Color(0.20, 0.06, 0.26), 80)
	prop("Leselampe", o + Vector3(0.62, 0.64, -0.85), -0.5, {"scale": 0.9})
	licht(o + Vector3(0, 1.9, 0.2), Color(1.0, 0.75, 0.48), 1.2, 4.5, true)

func _verlies() -> void:
	var o := VERLIES
	var fels := hd("rock", Color(0.24, 0.215, 0.19), {"scale": 0.45, "normal_strength": 1.5})
	_raum(o, Vector3(4.4, 2.9, 5.0), fels, fels, fels)
	prop("Verliestuer", o + Vector3(0, 0.0, 2.42), PI)
	prop("Eimer", o + Vector3(0.3, 0, -1.1), 0.4)
	prop("Muenzhaufen", o + Vector3(0.3, 0.25, -1.1), 0.0, {"scale": 0.38})
	prop("Muenzstapel", o + Vector3(0.72, 0, -0.9), 0.8, {"scale": 0.8})
	prop("Mausefalle", o + Vector3(-0.35, 0, -0.75), 0.5)
	for q in [[-1.7, -1.9, "Tropfstein_C", 0.7], [1.75, -2.0, "Tropfstein_A", 0.6], [1.9, 0.9, "Tropfstein_C", 0.5]]:
		prop(q[2], o + Vector3(q[0], 0, q[1]), q[0], {"scale": q[3]})
	prop("Laterne_Arm", o + Vector3(-2.18, 1.9, -0.4), PI / 2)
	licht(o + Vector3(-1.6, 1.9, -0.4), Color(1.0, 0.72, 0.4), 2.6, 7.0, true)
	licht(o + Vector3(0.6, 2.2, 1.4), Color(1.0, 0.8, 0.55), 0.7, 5.0)

func _bus() -> void:
	var o := BUS
	prop("Bus_Innen", o)
	box(o + Vector3(0, -0.13, 0), Vector3(2.8, 0.12, 9.4), HdProps.material("Lack_Schwarz"), false)
	add_collider(o + Vector3(0, -0.2, 0), Vector3(3.4, 0.4, 10.0))
	for z in [-2.6, 0.4, 3.2]:
		var k := prop("Buskronleuchter", o + Vector3(0, 2.24, z))
		k.set_meta("kron", true)
		k.name = "Kron%d" % int(z * 10)
		licht(o + Vector3(0, 1.75, z), Color(1.0, 0.76, 0.46), 1.0, 3.6, z == 0.4)

func _landstrasse() -> void:
	var o := LAND
	box(o + Vector3(0, -0.5, 0), Vector3(120, 1.0, 120), hd("grass", Color(0.12, 0.16, 0.07)))
	box(o + Vector3(0, 0.0, 0), Vector3(5.4, 0.04, 120), hd("gravel", Color(0.20, 0.19, 0.18)), false)
	for s in [-1.0, 1.0]:
		var h: Array = []
		for k in 74:
			var z := -44.0 + k * 1.22
			if s < 0 and absf(z) < 4.0:
				continue
			h.append(Transform3D(Basis(Vector3.UP, PI / 2 + (PI if k % 2 else 0.0)).scaled(Vector3(1.0, 1.35 + 0.12 * sin(k * 1.7), 1.0)), o + Vector3(s * 5.4, 0, z)))
		root.add_child(HdPlants.many("Hecke", h))
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	for t in ["Baum_A", "Baum_B", "Tanne_A"]:
		var a: Array = []
		for k in 14:
			var s := -1.0 if k % 2 else 1.0
			a.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.2)), o + Vector3(s * rng.randf_range(9, 28), 0, rng.randf_range(-45, 45))))
		root.add_child(HdPlants.many(t, a))
	prop("Schild", o + Vector3(-3.4, 0, -1.6), 0.6) if HdProps.mesh("Schild") else null

func ground_at(x: float, z: float, y: float) -> float:
	if y < -20.0:
		return -40.0
	if absf(x) < 6.7 and z < -61.9 and z > -67.0:
		return clampf((-61.9 - z) / 2.1, 0.0, 1.0)
	return 0.0

func map_info() -> Dictionary:
	var s: Array = []
	for k in laden:
		var l: Dictionary = laden[k]
		var o: Vector3 = l.o
		s.append({ "t": "rect", "r": Rect2(o.x if l.s > 0 else o.x - 4.6, o.z - 2.4, 4.6, 4.8), "fill": 1.0, "w": 1.5 })
	s.append({ "t": "rect", "r": Rect2(-7.5, -74.5, 15, 9), "fill": 1.0, "w": 2.5 })
	s.append({ "t": "wall", "pts": [Vector2(-4.2, MAUER), Vector2(-1.4, MAUER)] })
	s.append({ "t": "wall", "pts": [Vector2(1.4, MAUER), Vector2(4.2, MAUER)] })
	s.append({ "t": "wall", "pts": [Vector2(-4.2, MAUER), Vector2(-4.2, 10.9), Vector2(4.2, 10.9), Vector2(4.2, MAUER)] })
	for e in [["kessel", "Kessel"], ["eule", "Eeylops"], ["buch", "Flourish & Blotts"], ["eis", "Fortescue"], ["besen", "Quidditch"], ["putz", "Mrs. Skower"], ["stab", "Ollivander"], ["scherz", "Freud und Leid"], ["tier", "Menagerie"], ["tor", "Nokturngasse"], ["apotheke", "Apotheke"], ["robe", "Madam Malkin"]]:
		var l: Dictionary = laden[e[0]]
		s.append({ "t": "label", "text": e[1], "p": Vector2(l.o.x + l.s * 2.4, l.z), "size": 17, "rot": 0.0 })
	s.append({ "t": "label", "text": "Gringotts", "p": Vector2(0, -70), "size": 28, "rot": 0.0 })
	s.append({ "t": "label", "text": "Zum Tropfenden Kessel", "p": Vector2(0, 9.4), "size": 17, "rot": 0.0 })
	return { "title": "Die Winkelgasse – Einkaufstag (Wer etwas umwirft, zahlt es)", "bounds": Rect2(-14, -76, 28, 90), "shapes": s }
