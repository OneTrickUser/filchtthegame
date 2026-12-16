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
	n.scale = Vector3.ONE * 1.2
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.55, 0.53, 0.5)
	stone.roughness = 0.9
	var parts := [
		[CylinderMesh, Vector3(0, 0.25, 0), Vector3(0.55, 0.5, 0.55)],     # Sockel
		[CylinderMesh, Vector3(0, 0.95, 0), Vector3(0.38, 0.9, 0.38)],     # Körper
		[SphereMesh, Vector3(0.08, 1.5, -0.05), Vector3(0.36, 0.34, 0.34)], # Buckel
		[SphereMesh, Vector3(-0.12, 1.62, 0.05), Vector3(0.24, 0.26, 0.24)], # Kopf
		[CylinderMesh, Vector3(-0.12, 1.9, 0.05), Vector3(0.12, 0.35, 0.12)], # Hut
	]
	for p in parts:
		var mi := MeshInstance3D.new()
		var m = p[0].new()
		if m is CylinderMesh:
			m.top_radius = 0.5; m.bottom_radius = 0.5; m.height = 1.0
			if p[1].y > 1.8:
				m.top_radius = 0.0
		else:
			m.radius = 0.5; m.height = 1.0
		mi.mesh = m
		mi.material_override = stone
		mi.position = p[1]
		mi.scale = p[2]
		n.add_child(mi)
	var eye := MeshInstance3D.new()
	var em := SphereMesh.new()
	em.radius = 0.03; em.height = 0.06
	eye.mesh = em
	var em2 := StandardMaterial3D.new()
	em2.albedo_color = Color(0.2, 0.2, 0.25)
	eye.material_override = em2
	eye.position = Vector3(-0.24, 1.66, 0.08)
	n.add_child(eye)
	var col := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.6, 2.0, 0.6)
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
	var snow := st.col_mat(Color(0.6, 0.63, 0.7), 0.95)
	var road := st.col_mat(Color(0.55, 0.52, 0.5), 0.95)
	var wood := st.col_mat(Color(0.4, 0.28, 0.18), 0.85)
	var roof := st.col_mat(Color(0.3, 0.22, 0.2), 0.9)
	st.box(Vector3(0, -0.1, -LEN / 2), Vector3(30, 0.2, LEN + 10), snow)
	st.box(Vector3(0, -0.04, -LEN / 2), Vector3(5, 0.1, LEN + 6), road, false)
	# Ränder
	st.add_collider(Vector3(-9.0, 2, -LEN / 2), Vector3(0.5, 4, LEN + 10))
	st.add_collider(Vector3(9.0, 2, -LEN / 2), Vector3(0.5, 4, LEN + 10))
	st.add_collider(Vector3(0, 2, 4.5), Vector3(20, 4, 0.5))
	st.add_collider(Vector3(0, 2, -LEN - 4.5), Vector3(20, 4, 0.5))
	# Tunnelende (Kellerluke im Honigtopf-Keller … hier: ein Holzverschlag am Straßenanfang)
	st.box(Vector3(0, 1.0, 3.6), Vector3(2.4, 2.0, 0.6), wood)
	st.label("Geheimgang → Hogwarts", Vector3(0, 2.3, 3.25), 40, Color(0.95, 0.9, 0.7), PI)
	# Läden
	for s in SHOPS:
		var side: float = s[2]
		var z: float = s[3]
		var x := side * 6.5
		st.box(Vector3(x, 2.5, z), Vector3(4.5, 5.0, 5.5), st.col_mat(s[1], 0.85))
		# Fachwerk-Balken an der Straßenseite
		var fx := x - side * 2.27
		for bz in [-2.6, 2.6]:
			st.box(Vector3(fx, 2.5, z + bz), Vector3(0.08, 5.0, 0.22), wood, false)
		st.box(Vector3(fx, 2.6, z), Vector3(0.08, 0.2, 5.5), wood, false)
		st.box(Vector3(fx, 4.9, z), Vector3(0.08, 0.2, 5.5), wood, false)
		# Satteldach (First quer zur Straße) mit Schnee
		for rs in [-1.0, 1.0]:
			var r1 := st.box(Vector3(x + rs * 1.25, 5.75, z), Vector3(2.9, 0.22, 6.2), roof, false)
			r1.rotation.z = -rs * 0.62
			var sn := st.box(Vector3(x + rs * 1.2, 5.9, z), Vector3(2.7, 0.08, 6.1), snow, false)
			sn.rotation.z = -rs * 0.62
		st.box(Vector3(x + side * 0.9, 6.6, z + 1.6), Vector3(0.5, 1.4, 0.5), st.col_mat(Color(0.35, 0.3, 0.28), 0.9), false)  # Schornstein
		# Aushängeschild quer zur Straße
		var sx := x - side * 3.0
		st.box(Vector3(x - side * 2.7, 3.55, z - 2.0), Vector3(0.9, 0.06, 0.06), wood, false)
		st.box(Vector3(sx, 3.15, z - 2.0), Vector3(1.3, 0.7, 0.06), st.col_mat(Color(0.25, 0.17, 0.1), 0.8), false)
		for face in [0.0, PI]:
			var off := 0.045 if face == 0.0 else -0.045
			var sl := st.label(s[0], Vector3(sx, 3.15, z - 2.0 + off), 40, Color(0.98, 0.88, 0.55), face, 6)
			sl.pixel_size = 0.0042
			sl.width = 290
			sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		st.box(Vector3(x - side * 2.26, 1.1, z), Vector3(0.06, 2.2, 1.2), wood, false)          # Tür
		var win := st.box(Vector3(x - side * 2.26, 1.8, z + 1.7), Vector3(0.06, 1.0, 1.3), st.col_mat(Color(1.0, 0.85, 0.5), 0.3, 0.0, Color(1.0, 0.75, 0.4), 1.5), false)
		win.position.y = 1.8
		var lb := st.label(s[0], Vector3(x - side * 2.32, 3.3, z), 56, Color(0.98, 0.95, 0.85), -side * PI / 2, 8)
		lb.pixel_size = 0.006
		var ol := OmniLight3D.new()
		ol.position = Vector3(x - side * 3.2, 2.5, z)
		ol.light_color = Color(1.0, 0.8, 0.5)
		ol.light_energy = 1.6
		ol.omni_range = 7.0
		root.add_child(ol)
	# Laternen + ein paar Tannen
	var lamp := st.col_mat(Color(1.0, 0.85, 0.55), 0.3, 0.0, Color(1.0, 0.75, 0.4), 2.0)
	var iron := st.col_mat(Color(0.12, 0.12, 0.13), 0.6, 0.5)
	for i in 5:
		var z := -4.0 - i * 9.0
		st.cyl(Vector3(-3.2 if i % 2 == 0 else 3.2, 1.6, z), 0.06, 3.2, iron)
		st.box(Vector3(-3.2 if i % 2 == 0 else 3.2, 3.35, z), Vector3(0.28, 0.36, 0.28), lamp, false)
		st.box(Vector3(-3.2 if i % 2 == 0 else 3.2, 3.58, z), Vector3(0.36, 0.08, 0.36), iron, false)
		var l := OmniLight3D.new()
		l.position = Vector3(-3.2 if i % 2 == 0 else 3.2, 3.3, z)
		l.light_color = Color(1.0, 0.85, 0.6)
		l.light_energy = 1.2
		l.omni_range = 9.0
		root.add_child(l)
	var pine := st.col_mat(Color(0.07, 0.16, 0.1), 0.9)
	for k in 8:
		var px := -8.0 if k % 2 == 0 else 8.0
		st.cyl(Vector3(px, 2.0, -2.0 - k * 5.5), 0.0, 4.0, pine, "y", null, 1.2, 8)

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
			var c: int = await g.choose("Drei Besen", ["Butterbier (2 Sickel)", "Mit Madam Rosmerta plaudern"], "Warm. Laut. Ein Zwerg singt. Schlecht.")
			if c == 0 and _pay(2):
				g.stamina = 1.0
				if fr.kk:
					fr.kk.juice_t = maxf(fr.kk.juice_t, 60.0)
				g.ui.toast("Butterbier! Puste voll, eine Minute lang hält sie doppelt so lange.", 2.4)
			elif c == 1:
				await g.say([["rosmerta", _gossip()]])
		"Eulenpost":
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
				g.ruf.schloss = 2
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
