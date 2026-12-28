# Geheimgang nach Hogsmeade: hinter der buckligen Hexe im Korridor (erst muss Mrs. Norris den Luftzug riechen).
# Das Dorf ist eine eigene kleine Kulisse hoch über dem Schloss (wie die Große Halle): eine verschneite Straße mit Läden.
#   Honigtopf       Süßes für die Erstklässler (Schüler-Ansehen) · Zuckerfederkiel (Puste voll)
#   Zonkos          Konfisziertes zurückverkaufen (Sickel, Unterwelt)
#   Drei Besen      Butterbier (Puste + 1 Minute halber Verbrauch) · Madam Rosmerta weiß, was im Schloss los ist
#   Eulenpost       Brief an den Schulrat per Eule (Rettungspunkte, einmal pro Woche)
#   Derwisch & Banges  Lampenöl · Zauberschloss für die Bürotür
class_name Dorf
extends Node

const AT := Vector3(0, 400, 0)
const STATUE := Vector3(2.85, 0, -51.5)          # Korridor, Ostwand
const LEN := 44.0
const SHOPS := [
	["Honigtopf", Color(0.45, 0.26, 0.3), -1.0, -8.0],
	["Zonkos Scherzartikelladen", Color(0.27, 0.36, 0.22), 1.0, -12.0],
	["Drei Besen", Color(0.36, 0.24, 0.15), -1.0, -20.0],
	["Eulenpost", Color(0.38, 0.36, 0.34), 1.0, -26.0],
	["Derwisch & Banges", Color(0.25, 0.24, 0.33), -1.0, -33.0],
]

var g
var fr
var st: Station
var root: Node3D
var _back_pos := Vector3.ZERO
var inside := false

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Dorf"
	_statue()

func W(p: Vector3) -> Vector3:
	return AT + p

func known() -> bool:
	return g.ruf.wege.get("gang", false)

# ---------- die bucklige Hexe im Korridor ----------
func _statue() -> void:
	var n := Node3D.new()
	g.lnode(n)
	n.global_position = STATUE
	n.rotation.y = -PI / 2           # Gesicht zum Korridor
	n.add_child(HdProps.make("Statue_Hexe", Vector3(0, 0, -0.3), 0.0, { "scale": 1.05 }))
	var col := StaticBody3D.new()
	col.collision_layer = 5          # auch die Kamera weicht ihr aus
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.0, 2.2, 0.8)
	cs.shape = bs
	cs.position.y = 1.0
	col.add_child(cs)
	n.add_child(col)

func spawn() -> void:
	if int(g.chapter) < 3:
		return
	var front := STATUE + Vector3(-0.9, 0, 0)
	if not known():
		fr._add({ "pos": front, "r": 1.3, "who": "cat", "hold": 1.2, "label": "An der buckligen Hexe schnuppern (Luftzug?)", "on_done": func():
			g.ruf.wege["gang"] = true
			g.audio.play("meow", -4.0)
			await g.say([
				["norris", "Mrrrau!"],
				["filch", "Was hast du, meine Süße? Ein Luftzug … aus dem BUCKEL einer Statue?"],
				["filch", "„Dissendium“, haben die Weasley-Zwillinge gestern geflüstert. Ich dachte, das wäre ein Schimpfwort."],
			])
			await g.ui.show_card("Geheimgang entdeckt!", "Hinter der buckligen Hexe",
				"Ein enger Tunnel – bis nach [b]Hogsmeade[/b]. Tagsüber haben dort die Läden offen.\nSchüler dürfen da nicht durch. Der Hausmeister … muss ja kontrollieren, wo er hinführt.", 5.0)
			spawn() })
		return
	fr._add({ "pos": front, "r": 1.3, "label": "„Dissendium!“ – Geheimgang nach Hogsmeade", "on_done": func(): await go(true) })

# ---------- das Dorf ----------
func _build() -> void:
	st = Station.new()
	root = Node3D.new()
	root.name = "Hogsmeade"
	g.level_root.add_child(root)
	root.global_position = AT
	st.root = root
	_boden()
	# Ränder
	st.add_collider(Vector3(-9.0, 2, -LEN / 2), Vector3(0.5, 4, LEN + 10))
	st.add_collider(Vector3(9.0, 2, -LEN / 2), Vector3(0.5, 4, LEN + 10))
	st.add_collider(Vector3(0, 2, 4.5), Vector3(20, 4, 0.5))
	st.add_collider(Vector3(0, 2, -LEN - 4.5), Vector3(20, 4, 0.5))
	var sw := 0.85
	# Tunnelende: Kellerverschlag am Straßenanfang
	st.prop("Kellerverschlag", Vector3(0, 0, 3.6), 0.0, { "schnee": sw })
	st.add_collider(Vector3(0, 1.0, 3.75), Vector3(2.4, 2.0, 0.7))
	st.label("Geheimgang → Hogwarts", Vector3(0, 2.28, 3.27), 40, Color(0.95, 0.88, 0.66), PI).pixel_size = 0.0031
	for sd in [-1.0, 1.0]:
		st.box(Vector3(sd * 5.1, 0.75, 4.1), Vector3(7.8, 1.5, 0.45), HdMat.surf("stone", Color(0.36, 0.34, 0.31), { "snow": 0.9 }), false)
		st.box(Vector3(sd * 5.1, 1.55, 4.1), Vector3(7.9, 0.12, 0.6), HdMat.surf("trim", Color(0.36, 0.34, 0.31), { "snow": 0.9 }), false)
	# Läden
	for i in SHOPS.size():
		var s: Array = SHOPS[i]
		var side: float = s[2]
		var z: float = s[3]
		var x := side * 6.5
		st.prop("Laden_%d" % i, Vector3(x, 0, z), 0.0 if side > 0.0 else PI, { "schnee": sw })
		st.add_collider(Vector3(x - side * 0.2, 2.5, z), Vector3(4.9, 5.0, 5.5))
		# Aushängeschild quer zur Straße
		var sx := x - side * 3.03
		for face in [0.0, PI]:
			var sl := st.label(s[0], Vector3(sx, 3.2, z - side * 2.0 + (0.034 if face == 0.0 else -0.034)), 40, Color(0.95, 0.82, 0.5), face, 6)
			sl.pixel_size = 0.0038
			sl.width = 290
			sl.autowrap_mode = TextServer.AUTOWRAP_WORD
			var lang := 0.0                # längstes Wort muss aufs Schild passen
			for wort in String(s[0]).split(" "):
				lang = maxf(lang, sl.font.get_string_size(wort, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x)
			if lang > 280.0:
				sl.font_size = int(40.0 * 280.0 / lang)
		var lb := st.label(s[0], Vector3(x - side * 2.42, 2.45, z), 56, Color(0.95, 0.84, 0.55), -side * PI / 2, 8)
		lb.pixel_size = 0.0058
		_licht(Vector3(x - side * 3.3, 1.9, z), Color(1.0, 0.7, 0.4), 1.7, 6.5)
	# Wohnhäuser in den Lücken und in der zweiten Reihe
	for h in [["Haus_C", 7.4, -5.0, 0.0, 0.8], ["Haus_C", -7.2, -14.1, PI, 0.72], ["Haus_A", 7.6, -19.0, 0.0, 0.86], ["Haus_C", -7.4, -26.5, PI, 0.95], ["Haus_A", 7.6, -33.0, 0.0, 0.95], ["Haus_A", -7.6, -40.6, PI, 0.95], ["Haus_B", 8.0, -41.5, 0.0, 0.92],
			["Haus_A", -7.6, -1.6, PI, 0.9], ["Haus_B", -16.0, -10.0, 2.9, 1.0], ["Haus_B", 17.0, -16.0, 0.3, 1.0], ["Haus_A", -17.0, -24.0, 3.4, 1.1], ["Haus_B", 17.0, -30.0, -0.2, 1.05], ["Haus_C", -16.0, -37.0, 2.7, 1.1],
			["Haus_B", 0.5, -55.0, -PI / 2, 1.1], ["Haus_A", -10.5, -53.0, -1.2, 1.0], ["Haus_A", 11.0, -54.0, -1.9, 1.05], ["Haus_C", 15.5, -3.0, 0.5, 1.0]]:
		st.prop(h[0], Vector3(h[1], 0, h[2]), h[3], { "schnee": sw, "scale": h[4] })
		if absf(h[1]) < 9.0 and h[2] > -45.0:
			st.add_collider(Vector3(h[1], 2, h[2]), Vector3(5.2, 4, 6.4) * float(h[4]))
	# Laternen, Lichterketten, Bänke, Fässer, Schneemann, Weihnachtsbaum
	for i in 5:
		var z := -4.0 - i * 9.0
		var lx := -3.2 if i % 2 == 0 else 3.2
		st.prop("Laternenpfahl", Vector3(lx, 0, z), 0.0, { "schnee": 0.6 })
		st.add_collider(Vector3(lx, 1.6, z), Vector3(0.25, 3.2, 0.25))
		_licht(Vector3(lx, 3.0, z), Color(1.0, 0.76, 0.45), 2.4, 9.0)
	for q in [Vector3(-4.0, 3.9, -4.6), Vector3(-3.9, 4.0, -16.0), Vector3(-3.9, 3.9, -29.6), Vector3(-4.0, 3.9, -37.4)]:
		_lichterkette(q, Vector3(3.9, q.y + 0.1, q.z - 1.2))
	st.prop("Parkbank_Schnee", Vector3(3.55, 0, -8.6), -PI / 2, {})
	st.prop("Parkbank_Schnee", Vector3(-3.55, 0, -37.2), PI / 2, {})
	for f in [Vector3(-3.95, 0, -16.6), Vector3(-3.75, 0, -23.4), Vector3(-3.4, 0, -17.1)]:
		st.prop("Fass", f, f.z, { "schnee": sw })
		st.add_collider(f + Vector3(0, 0.45, 0), Vector3(0.55, 0.9, 0.55))
	for f in [Vector3(3.8, 0, -29.4), Vector3(3.8, 0, -22.6)]:
		st.crate(f + Vector3(0, 0.35, 0), Vector3(0.7, 0.7, 0.7))
	st.prop("Schneemann", Vector3(-2.2, 0, -43.4), 0.5, { "scale": 0.66 })
	st.add_collider(Vector3(-2.2, 0.8, -43.4), Vector3(0.9, 1.6, 0.9))
	# Baum am Ende der Straße
	root.add_child(HdPlants.make("Tanne_B", Vector3(1.2, 0, -45.6), 0.3, 0.5, { "snow": 0.55 }))
	st.add_collider(Vector3(1.2, 1.5, -45.6), Vector3(0.9, 3.0, 0.9))
	var pk: Array = []
	for k in 60:
		var t := k / 60.0
		var r := 1.75 * (1.0 - t) + 0.12
		pk.append(Transform3D(Basis.from_scale(Vector3.ONE * 0.05), Vector3(1.2 + cos(k * 0.72) * r, 0.9 + t * 5.0, -45.6 + sin(k * 0.72) * r)))
	_punkte(pk)
	st.prop("Stern", Vector3(1.2, 6.2, -45.6), 0.0, { "scale": 0.8 })
	_licht(Vector3(1.2, 2.4, -43.4), Color(1.0, 0.72, 0.4), 1.4, 6.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var tn := { "Tanne_A": [], "Tanne_B": [], "Tanne_C": [] }
	for k in 150:
		var a := rng.randf() * TAU
		var r := rng.randf_range(27.0, 85.0)
		var p := Vector3(cos(a) * r * 0.85, 0, -LEN / 2 + sin(a) * r * 1.25)
		if absf(p.x) < 22.0 and p.z > -62.0 and p.z < 10.0:
			continue
		p.y = _hoehe(p.x, p.z) - 0.1
		tn[["Tanne_A", "Tanne_B", "Tanne_C"][k % 3]].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.45, 0.8)), p))
	for k in tn:
		root.add_child(HdPlants.many(k, tn[k], { "snow": 0.85 }, false))

func _licht(p: Vector3, c: Color, e: float, r: float) -> void:
	var ol := OmniLight3D.new()
	ol.position = p
	ol.light_color = c
	ol.light_energy = e
	ol.omni_range = r
	root.add_child(ol)

# Schneehügel rund ums Dorf (im Dorf selbst eben)
func _hoehe(x: float, z: float) -> float:
	var d := maxf(maxf(absf(x) - 21.0, 0.0), maxf(absf(z + LEN / 2) - 37.0, 0.0))
	return pow(d / 50.0, 1.4) * 17.0 * (0.75 + 0.35 * sin(x * 0.05 + 1.0) * cos(z * 0.043))

# Kopfsteinpflaster, das unter dem Schnee hervorschaut: Vertexfarbe R = Schneehöhe
func _boden() -> void:
	var nz := FastNoiseLite.new()
	nz.seed = 3
	nz.frequency = 0.22
	for teil in [[Rect2(-9, -LEN - 6, 18, LEN + 11), 0.3], [Rect2(-110, -LEN / 2 - 130, 220, 260), 4.0]]:
		var R: Rect2 = teil[0]
		var cs: float = teil[1]
		var nx := int(R.size.x / cs)
		var nzz := int(R.size.y / cs)
		var stl := SurfaceTool.new()
		stl.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in nzz + 1:
			for i in nx + 1:
				var x := R.position.x + i * cs
				var z := R.position.y + j * cs
				var s := 1.0
				var y := -0.02
				if cs < 1.0:
					var e := absf(x) + nz.get_noise_2d(x * 3.0, z * 3.0) * 1.1
					s = smoothstep(1.4, 3.1, e)
					for rut in [-0.75, 0.75]:          # Karrenspuren
						s = minf(s, smoothstep(0.1, 0.42, absf(x - rut - 0.25 * sin(z * 0.15)) + nz.get_noise_2d(x * 9.0, z * 2.0) * 0.12) * 0.5 + 0.06 + 0.45 * smoothstep(0.0, 0.5, nz.get_noise_2d(z * 1.3, x * 1.3)))
				else:
					y = _hoehe(x, z) - (0.12 if absf(x) < 10.0 and z > -LEN - 7.0 and z < 6.0 else 0.0)
				stl.set_color(Color(s, 0, 0))
				stl.set_uv(Vector2(x, z))
				stl.set_normal(Vector3.UP)
				stl.add_vertex(Vector3(x, y, z))
		for j in nzz:
			for i in nx:
				var a := j * (nx + 1) + i
				for q in [a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1]:
					stl.add_index(q)
		stl.generate_normals()
		stl.generate_tangents()
		var mi := MeshInstance3D.new()
		mi.mesh = stl.commit()
		mi.material_override = HdMat.surf("cobble", Color(0.27, 0.25, 0.23), { "vcol_snow": 1.0 })
		root.add_child(mi)
	st.add_collider(Vector3(0, -0.1, -LEN / 2), Vector3(30, 0.2, LEN + 10))

func _punkte(xf: Array) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var sm := SphereMesh.new()
	sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 8; sm.rings = 4
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	sm.material = m
	mm.mesh = sm
	mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
		mm.set_instance_color(i, [Color(2.4, 1.5, 0.6), Color(2.2, 0.35, 0.25), Color(0.4, 1.8, 0.5), Color(0.5, 0.9, 2.4)][i % 4])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)

func _lichterkette(a: Vector3, b: Vector3) -> void:
	var pts: Array = []
	var n := 22
	var prev := a
	for i in n + 1:
		var t := float(i) / n
		var p := a.lerp(b, t) - Vector3(0, 0.75 * 4.0 * t * (1.0 - t), 0)
		if i > 0:
			var seg := st.cyl((p + prev) / 2.0, 0.008, p.distance_to(prev), HdProps.material("Eisen"), "y", null, -1.0, 5)
			seg.basis = Basis(Quaternion(Vector3.UP, (p - prev).normalized()))
			seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pts.append(Transform3D(Basis.from_scale(Vector3(0.028, 0.042, 0.028)), p - Vector3(0, 0.05, 0)))
		prev = p
	_punkte(pts)

func _free() -> void:
	if root and is_instance_valid(root):
		root.queue_free()
	root = null

func go(enter: bool) -> void:
	g.control_lock = true
	await g.ui.fade(1.0, 0.5)
	if enter:
		_back_pos = g.filch.global_position
		_build()
		await g.ui.show_card("", "Der Geheimgang", "Eng. Feucht. Ein Spinnennetz im Gesicht. Zwanzig Minuten gebückt.\nFilchs Rücken wird sich bedanken.", 2.6)
		var p := W(Vector3(0, 0.05, 1.5))
		g.place_actor(g.filch, p, PI)
		g.place_actor(g.cat, p + Vector3(0.8, 0, 0.3), PI)
		inside = true
		_shop_interacts()
		g.filch.set_lantern_mode(1 if not g.dark_level else 0)
	else:
		inside = false
		for it in _its:
			g.remove_interact(it)
		_its.clear()
		_free()
		g.place_actor(g.filch, _back_pos, -PI / 2)
		g.place_actor(g.cat, _back_pos + Vector3(-0.6, 0, 0.6), -PI / 2)
		if fr.annex:
			fr.annex._update_zone()
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	await g.get_tree().process_frame
	await g.ui.fade(0.0, 0.5)
	g.control_lock = false
	if enter and g.dark_level:
		g.ui.toast("Nachts schläft Hogsmeade. Nur in den Drei Besen brennt noch Licht.", 3.0)

var _its: Array = []
func _shop_interacts() -> void:
	_its.clear()
	_its.append(g.add_interact({ "pos": W(Vector3(0, 0, 2.2)), "r": 1.6, "label": "Zurück durch den Geheimgang", "extra": true, "on_done": func(): await go(false) }))
	for s in SHOPS:
		var side: float = s[2]
		var z: float = s[3]
		var nm: String = s[0]
		_offer(nm, W(Vector3(side * 6.5 - side * 3.0, 0, z)))

func _offer(nm: String, p: Vector3) -> void:
	var it: Dictionary = g.add_interact({ "pos": p, "r": 1.6, "label": nm + " betreten", "extra": true })
	it["on_done"] = func():
		_its.erase(it)
		await _shop(nm)
		if inside:
			_offer(nm, p)
	_its.append(it)

func _shop(nm: String) -> void:
	if g.dark_level and nm != "Drei Besen":
		g.ui.toast("Geschlossen. Auf dem Schild: „Bin im Bett. Sie sollten es auch sein.“", 2.4)
		return
	match nm:
		"Honigtopf":
			var c: int = await g.choose("Honigtopf", ["Tüte Süßes für die Erstklässler (5 Sickel)", "Zuckerfederkiel für mich (2 Sickel)"],
				"Es riecht nach Karamell. Filch hält den Atem an. Aus Prinzip.")
			if c == 0 and _pay(5):
				if g.day_done.has("suess"):
					g.ui.toast("Die Erstklässler haben heute schon. Sonst platzen sie.", 2.0)
					g.add_sickel(5)
				else:
					g.day_done["suess"] = 1
					g.ruf.add("schueler", 4.0, "„Filch hat uns SÜSSES geschenkt?! Ist er krank?“")
			elif c == 1 and _pay(2):
				g.stamina = 1.0
				g.ui.toast("Zuckerfederkiel. Filch lutscht. Filch fühlt sich … jung. Fast.", 2.2)
		"Zonkos Scherzartikelladen":
			var n := mini(g.stored_conf(), 5)
			var c: int = await g.choose("Zonkos Scherzartikelladen", ["Konfisziertes aus dem Büro zurückverkaufen (%d Stück, je 2 Sickel)" % n if not g.day_done.has("zonko") else "(heute schon verkauft)", "Den Laden inspizieren"],
				"Zonko persönlich: „SIE schon wieder. Sie konfiszieren meine Ware und verkaufen sie mir zurück. Das ist … eigentlich genial.“")
			if c == 0 and not g.day_done.has("zonko"):
				if n <= 0:
					g.ui.toast("Im Büroregal liegt nichts Konfisziertes.", 2.0)
				else:
					g.day_done["zonko"] = 1
					g.spend_conf(n)
					g.add_sickel(n * 2, "Zonko kauft zurück")
					g.ruf.nudge("unterwelt", 2.0)
			elif c == 1:
				await g.say([["filch", "Kauknallbonbons. Nasenbeißende Teetassen. Stinkbomben im Zwölferpack. Das ist kein Laden. Das ist ein WAFFENLAGER."]])
		"Drei Besen":
			var c: int = await g.choose("Drei Besen", ["Butterbier (2 Sickel)", "Mit Madam Rosmerta plaudern"] + (["Vier Krüge fürs Kollegium abholen (Nebenjob)"] if fr.ki and fr.ki.zu_haben() else []), "Warm. Laut. Ein Zwerg singt. Schlecht.")
			if c == 0 and _pay(2):
				g.stamina = 1.0
				if fr.kk:
					fr.kk.juice_t = maxf(fr.kk.juice_t, 60.0)
				g.ui.toast("Butterbier! Puste voll, eine Minute lang hält sie doppelt so lange.", 2.4)
			elif c == 1:
				await g.say([["rosmerta", _gossip()]])
			elif c == 2:
				await fr.ki.abholen()
		"Eulenpost":
			if int(g.chapter) >= 5:
				g.ui.toast("Die Eulen haben von der Dienstpost gehört. Sie haben sich krankgemeldet. Alle hundert.", 2.8)
				return
			var wk: int = int(g.day) / 7
			if int(g.ruf.wege.get("eule_woche", -1)) == wk:
				g.ui.toast("Diese Woche ist schon eine Eule zum Schulrat geflogen. Sie streikt.", 2.4)
				return
			var c: int = await g.choose("Eulenpost", ["Brief an den Schulrat per Eilpost-Eule (3 Sickel)"], "Hundert Eulen. Alle schauen Mrs. Norris an. Mrs. Norris schaut zurück.")
			if c == 0 and _pay(3):
				g.ruf.wege["eule_woche"] = wk
				g.ruf.add_rescue(4, "Eilbrief an den Schulrat: „Die Katze ist unschuldig.“")
		"Derwisch & Banges":
			var opts := ["Lampenöl auffüllen (2 Sickel)"]
			if g.ruf.schloss < 2:
				opts.append("Zauberschloss für die Bürotür (15 Sickel)")
			var c: int = await g.choose("Derwisch & Banges", opts, "Instrumente, die pfeifen, ticken und einmal kurz explodieren.")
			if c == 0 and _pay(2):
				if fr.kk:
					fr.kk.add_oil(100.0, "Laterne voll")
				else:
					g.ruf.oil = 100.0
			elif c == 1 and _pay(15):
				g.ruf.schloss_setzen(2)
				g.ui.toast("Zauberschloss! Einbrecher beißen sich daran die Zähne aus. Wörtlich.", 2.6)

func _pay(n: int) -> bool:
	if g.sickel < n:
		g.ui.toast("Zu wenig Sickel. (%d von %d)" % [g.sickel, n], 2.0)
		return false
	g.add_sickel(-n)
	return true

func _gossip() -> String:
	var r: Ruf = g.ruf
	var opts: Array = ["Argus! Lange nicht gesehen. Die Weasley-Zwillinge waren hier. Mit einem Sack. Der hat sich bewegt.", "Ein Butterbier aufs Haus? Nein? Sie lächeln nie, Argus. Das ist fast schon beeindruckend."]
	if r.next_check - g.day <= 2 and r.next_check >= g.day:
		opts = ["(leise) Ein Herr vom Schulrat hat hier übernachtet. Morgen oder übermorgen schaut er bei Ihnen vorbei, Argus."]
	elif not r.verdict_done() and r.hearing_day() - g.day <= 5:
		opts = ["Man sagt, Lucius Malfoy hat für die Anhörung schon einen Katzenkorb gekauft. Mit Schleife."]
	elif int(r.wege.get("vs", 0)) in [1, 2]:
		opts = ["Mr. Malfoy war hier. Hat nach einer guten Säge gefragt. Komischer Mann."]
	elif r.schueler < 25.0:
		opts = ["Die Schüler nennen Sie hier nur den ‚Schreckschrauber‘. Ein bisschen Süßes aus dem Honigtopf wirkt Wunder."]
	return opts.pick_random()
