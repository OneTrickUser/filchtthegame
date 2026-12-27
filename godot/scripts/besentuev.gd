# Besen-Hauptuntersuchung: Madam Hooch lässt die Schulbesen prüfen, und zwar vom Hausmeister. Ein Besen am Tag.
# Probeflug durch die Ringe über den Ländereien, dabei merken, was mit dem Besen nicht stimmt, danach der Mängelbericht.
# Gesteuert wird wie als Schiedsrichter. ruf.wege.bt = { besen: 1 geprüft }, bt_zeit = beste Zeit, bt_schnatz = gefangene Schnatze.
class_name BesenTuev
extends Node3D

const STAND := Vector3(77.5, 0.0, 4.6)
const LIMIT := 180.0
const NAH := 2.45            # so nah an der Ringmitte gilt als durchgeflogen
# [Macke, Nummer, Filch unterwegs, Mangel im Bericht, Filch zum Ergebnis]
const BESEN := [
	["links", 7, ["GERADEAUS! Ge-ra-de-AUS!", "Das ist die falsche Seite vom Himmel!"], "Zieht nach links", "Zieht nach links. Wie mein altes Knie."],
	["bockt", 13, ["Hooo! HOOO!", "Ich bin … HUPP … kein … HUPP … Rodeo!"], "Bockt wie ein Esel", "Ein Besen, der bockt. Der gehört in den Stall zu Hagrid."],
	["schluckauf", 4, ["Hat der gerade HICKS gemacht?", "Halt die Luft an! … Hast du überhaupt Luft?"], "Schluckauf", "Schluckauf. Man müsste ihn erschrecken. Ich schick ihn Snape."],
	["hoehe", 21, ["Höher! HÖHER! Was hast du denn?!", "Er zittert. Der Besen ZITTERT."], "Höhenangst", "Höhenangst. Ein BESEN. Mit HÖHENANGST. … Ich versteh ihn."],
	["verkehrt", 9, ["Rechts! Das ANDERE Rechts!", "Oben ist OBEN, du Zahnstocher!"], "Lenkt verkehrt herum", "Links ist rechts und oben ist unten. Den hat ein Zweitklässler repariert."],
	["bremse", 16, ["BREMSE! WO IST DIE BREMSE?!", "Langsamer! LANGSAMER! Ich hab KNOCHEN!"], "Bremst nicht", "Keine Bremse. Das erklärt den Abdruck in Gewächshaus drei."],
	["pirouette", 2, ["Nicht schon wieder dr… UUUAAAH!", "Mir ist schlecht. Mir ist RUND."], "Dreht Pirouetten", "Er TANZT. Einmal Durmstrang-Ball und schon Flausen im Reisig."],
	["heimweh", 11, ["Da lang! Nicht ZURÜCK!", "Du warst doch gerade erst zu Hause!"], "Hat Heimweh", "Heimweh. Will immer zurück in den Schrank. Der einzige Besen mit Verstand."],
	["muede", 18, ["Hey! HEY! Nicht einschlafen!", "Der SCHNARCHT! Über dem SEE!"], "Schläft im Flug ein", "Schläft bei der Arbeit. Wie Binns. Der ist aber wenigstens tot."],
	["nichts", 20, ["Hm. Der … der fliegt ja. Einfach so.", "Ich trau dem nicht. Der ist zu BRAV."], "Keine Mängel", "Nichts. Kein Mangel. Der Besen ist in Ordnung. … Ich hab dreimal nachgesehen."]]
# Rundkurs: Feldtor → Bootshaus → See → Quidditch-Feld → Schloss → Hagrids Schornstein → zurück (x, Höhe, z)
const KURS := [Vector3(77, 4.0, 28), Vector3(68, 7.0, 47), Vector3(64, 9.5, 65), Vector3(66, 3.0, 88), Vector3(88, 2.6, 104), Vector3(116, 5.0, 96), Vector3(138, 9.0, 74), Vector3(162, 17.5, 41),
	Vector3(158, 9.0, 14), Vector3(130, 9.0, 6), Vector3(99, 18.5, 1), Vector3(66, 10.0, -17), Vector3(34, 12.0, -27), Vector3(2, 6.5, -24), Vector3(-22, 7.5, 4), Vector3(-37.5, 12.5, 30), Vector3(-12, 5.0, 48), Vector3(18, 3.2, 34), Vector3(46, 4.0, 14), Vector3(72, 3.4, 9.5)]

var g
var fr
var it
var its: Array = []
var laeuft := false
var stand: Node3D
var tafel: Label3D
var ringe: Array = []
var hell: Node3D             # der nächste Ring leuchtet
var besen: Node3D
var p := Vector3.ZERO
var v := Vector3.ZERO
var kipp := 0.0
var macke := "nichts"
var m_t := 0.0               # Zeit bis zur nächsten Laune
var m_an := 0.0              # Laune läuft noch so lange
var stoss_cd := 0.0
var stoesse := 0
var ruf_t := 0.0
var schnatz: Node3D
var s_z := Vector3.ZERO
var t := 0.0
var rng := RandomNumberGenerator.new()

func setup(game, f) -> void:
	g = game
	fr = f
	name = "BesenTuev"
	rng.randomize()
	if g.grounds == null or int(g.chapter) < 4:
		return
	_stand_bauen()
	spawn()

func _da() -> bool:
	return g.grounds != null and g.frei() and int(g.chapter) >= 4 and not g.dark_level

func buch() -> Dictionary:
	if not g.ruf.wege.has("bt"):
		g.ruf.wege["bt"] = {}
	return g.ruf.wege["bt"]

func geprueft() -> int:
	return buch().size()

# Der Besen des Tages: feste Reihenfolge, falsch beurteilte kommen wieder
func heute() -> Array:
	var offen: Array = BESEN.filter(func(b): return not buch().has(b[0]))
	if offen.is_empty():
		return []
	return offen[(int(g.day) * 7 + 3) % offen.size()]

func liste() -> Array:
	if g == null or g.grounds == null or int(g.chapter) < 4 or not g.frei():
		return []
	var fertig := geprueft() >= BESEN.size()
	return [{ "id": "tuev", "title": "Besen-Hauptuntersuchung", "area": "grounds", "status": "done" if fertig or g.day_done.has("bt") else "open", "pay": "6 Sickel je Besen, mehr für flotte Zeiten", "spawn": Callable(),
		"desc": "Madam Hooch lässt die Schulbesen prüfen (Ständer beim Feldtor, tagsüber). Durch die Ringe fliegen, merken, was der Besen hat, Bericht schreiben. Geprüft: %d von %d.%s%s" % [geprueft(), BESEN.size(),
			" Beste Zeit: %s." % zeit_text(g.ruf.wege.bt_zeit) if g.ruf.wege.has("bt_zeit") else "", " Freiflug mit Nr. 20 jederzeit." if frei() else " Ab drei geprüften Besen gibt es Freiflüge."] }]

func frei() -> bool:
	return geprueft() >= 3

static func zeit_text(s: float) -> String:
	return "%d:%02d" % [int(s) / 60, int(s) % 60]

# ---------------- Ständer ----------------
func _stand_bauen() -> void:
	stand = Node3D.new()
	add_child(stand)
	stand.position = Vector3(STAND.x, Grounds.Y, STAND.z)
	var o := { "schnee": g.grounds.W } if g.grounds.W > 0.0 else {}
	stand.add_child(HdProps.make("Besenstaender", Vector3.ZERO, 0.0, o))
	for k in 6:
		var b := HdProps.make("Schulbesen", Vector3(-1.0 + k * 0.4, 0.17, 0.055), k * 1.3)
		b.rotation.z = sin(k * 2.1) * 0.03
		stand.add_child(b)
	tafel = Label3D.new()
	tafel.font = load("res://fonts/Caveat-Bold.woff")
	tafel.font_size = 88
	tafel.pixel_size = 0.0014
	tafel.modulate = Color(0.90, 0.89, 0.83)
	tafel.outline_size = 0
	tafel.shaded = true
	tafel.double_sided = false
	tafel.line_spacing = -14.0
	tafel.position = Vector3(0, 2.50, -0.024)
	stand.add_child(tafel)
	g.castle.add_box_collider({ "minX": STAND.x - 1.35, "maxX": STAND.x + 1.35, "minZ": STAND.z - 0.42, "maxZ": STAND.z + 0.42, "top": Grounds.Y + 2.9, "bottom": Grounds.Y }, true, 5)

func spawn() -> void:
	if g == null or stand == null:
		return
	var h := heute()
	tafel.text = "BESEN-HAUPTUNTERSUCHUNG\n" + ("Alle geprüft. Danke, Argus!  – R. Hooch" if h.is_empty() else ("Für heute erledigt." if g.day_done.has("bt") else "Heute: Schulbesen Nr. %d" % h[1])) + "\nGeprüft: %d von %d" % [geprueft(), BESEN.size()]
	if it != null:
		return
	it = g.add_interact({ "pos": Vector3(STAND.x, Grounds.Y, STAND.z + 1.1), "r": 1.8, "who": "filch", "immer": true,
		"label": func():
			var b := heute()
			return "Schulbesen Nr. %d prüfen" % b[1] if not b.is_empty() and not g.day_done.has("bt") else "Freiflug mit Nr. 20",
		"cond": func(): return _da() and not laeuft and ((not heute().is_empty() and not g.day_done.has("bt")) or frei()),
		"on_done": func(): await _wahl() })

func _wahl() -> void:
	var h := heute()
	var pruefen: bool = not h.is_empty() and not g.day_done.has("bt")
	if g.hp < 25.0:
		g.ui.toast("So nicht. Erst mal ausruhen.", 1.8)
		return
	if pruefen and frei():
		var c: int = await g.choose("Besen-Hauptuntersuchung", ["Schulbesen Nr. %d prüfen" % h[1], "Freiflug mit Nr. 20"], "")
		if c < 0:
			return
		pruefen = c == 0
	if pruefen:
		await pruefung(h)
	else:
		await freiflug()

# ---------------- Prüfung ----------------
func pruefung(b: Array) -> void:
	laeuft = true
	g.control_lock = true
	if not g.ruf.wege.has("bt_da"):
		g.ruf.wege["bt_da"] = 1
		await g.say([["filch", "„Lieber Argus, die Schulbesen müssen zur Hauptuntersuchung. Sie fliegen von allein, man muss nur draufsitzen. Hooch.“"], ["filch", "Von allein. Das hat sie über die Treppen auch gesagt."], ["norris", "Mrau."],
			["filch", "Nein, DU bleibst unten. Einer von uns muss es überleben."]])
	await _start(String(b[0]), "Schulbesen Nr. %d" % b[1], "Durch alle Ringe. Und merken, was mit ihm nicht stimmt.")
	g.ui.tip("Fliegen: [b]Laufen[/b] in Blickrichtung, [b]Springen[/b] höher, [b]Schleichen[/b] tiefer, [b]Rennen[/b] schneller. Der [b]nächste Ring[/b] leuchtet. Abbrechen mit [b]%s[/b]." % g.settings.name_von("skip"), 8.0)
	_ringe_bauen()
	var i := 0
	var zeit := 0.0
	var ab := false
	var gerufen := 0
	ruf_t = 9.0
	var mk: Dictionary = g.add_marker(_ring(0), 2.9)
	while i < KURS.size() and zeit < LIMIT and not ab and not g.downed and is_inside_tree():
		var dt: float = minf(g.get_process_delta_time(), 0.05)
		if g.state == "play":
			zeit += dt
			_fliegen(dt)
			ruf_t -= dt
			if ruf_t <= 0.0 and gerufen < 2:
				ruf_t = 16.0
				g.bubble(g.filch, b[2][gerufen], 2.8, 2.0)
				gerufen += 1
			if p.distance_to(_ring(i)) < NAH:
				g.audio.play("pickup", -4.0, 0.9 + 0.02 * i)
				(ringe[i] as Node3D).visible = false
				i += 1
				g.remove_marker(mk)
				if i < KURS.size():
					_leuchte(i)
					mk = g.add_marker(_ring(i), 2.9)
			if Input.is_action_just_pressed("skip"):
				ab = true
			g.ui.set_objective("Ring [b]%d[/b] von %d  ·  %s\n%d m" % [mini(i + 1, KURS.size()), KURS.size(), zeit_text(zeit), int(p.distance_to(_ring(mini(i, KURS.size() - 1))))])
		await g.get_tree().process_frame
	if not is_inside_tree():
		return
	g.remove_marker(mk)
	var geschafft := i >= KURS.size()
	if geschafft:
		g.audio.play("success", -4.0)
	await _landen()
	if g.downed or ab:
		laeuft = false
		return
	g.day_done["bt"] = 1
	if geschafft:
		var alt: float = float(g.ruf.wege.get("bt_zeit", 999.0))
		if zeit < alt:
			g.ruf.wege["bt_zeit"] = zeit
			if alt < 900.0:
				g.ui.toast("Neue Bestzeit: %s!" % zeit_text(zeit), 2.4)
	else:
		await g.say([["filch", "Schluss. Nach drei Minuten ist jeder Besen durchgefallen. Und ich gleich auch."]])
	await _bericht(b, zeit, geschafft)
	laeuft = false
	spawn()

func _bericht(b: Array, zeit: float, geschafft: bool) -> void:
	var wahl: Array = [b[3]]
	if b[0] != "nichts":
		wahl.append("Keine Mängel")
	var rest: Array = BESEN.map(func(x): return x[3]).filter(func(x): return not wahl.has(x))
	rest.shuffle()
	while wahl.size() < 4:
		wahl.append(rest.pop_back())
	wahl.shuffle()
	var info := "Schulbesen Nr. %d   ·   %s   ·   %d Rempler\n[i]Was hat er?[/i]" % [b[1], "Flugzeit " + zeit_text(zeit) if geschafft else "nicht angekommen", stoesse]
	var c: int = await g.choose("Mängelbericht", wahl, info, false)
	g.audio.play("stempel", -2.0)
	if c >= 0 and wahl[c] == b[3]:
		buch()[b[0]] = 1
		Bilanz.plus(g, "besen", 1)
		await g.say([["filch", b[4]], ["erzaehler", "Plakette drauf. Nr. %d hat %s." % [b[1], "bestanden. Als Einziger" if b[0] == "nichts" else "jetzt amtlich einen Schaden"]]])
		var flott := 4 if zeit < 65.0 else (2 if zeit < 90.0 else 0)
		if not geschafft:
			flott = 0
		g.add_sickel(6 + flott, "Mängelbericht" + (" und flotte %s" % zeit_text(zeit) if flott > 0 else ""))
		if geprueft() == 3:
			g.ui.toast("Madam Hooch lässt ausrichten: [b]Freiflüge[/b] mit Nr. 20, wann immer Sie wollen.", 3.4)
		if geprueft() >= BESEN.size():
			g.erfolge.gib("tuev")
			g.add_ansehen(5.0, "Alle Schulbesen geprüft")
			await g.say([["erzaehler", "Alle zehn Besen geprüft. Neun davon hätten nie fliegen dürfen. Neville Longbottom bekommt eine Entschuldigung."], ["filch", "Und wer entschuldigt sich bei MIR?"], ["norris", "Mrr."]])
	else:
		await g.say([["erzaehler", ["Neville bekommt den Besen als Erster. Man findet beide am Abend auf dem Astronomieturm.", "Madam Hooch liest den Bericht, steigt auf und kommt eine Stunde später zu Fuß zurück. Aus Hogsmeade.", "Am Nachmittag landet Nr. %d in der Großen Halle. Im Kartoffelbrei." % b[1]].pick_random()],
			["filch", "Dann war's wohl was ANDERES."], ["erzaehler", "Der Besen kommt noch mal auf die Liste."]])
		g.add_sickel(1, "Schmerzensgeld")

# ---------------- Freiflug mit Schnatz ----------------
func freiflug() -> void:
	laeuft = true
	g.control_lock = true
	await _start("nichts", "Schulbesen Nr. 20", "Kein Bericht. Keine Ringe. Nur Luft.")
	var jagd: bool = not g.day_done.has("bt_schnatz")
	if jagd:
		_schnatz_bauen()
	g.ui.tip("Freiflug! " + ("Irgendwo hier fliegt der [b]Übungsschnatz[/b] herum, den Madam Hooch seit 1987 sucht. " if jagd else "") + "Landen mit [b]%s[/b]." % g.settings.name_von("interact"), 7.0)
	var ab := false
	var warte := 1.0
	var vorher := true
	while not ab and not g.downed and is_inside_tree():
		var dt: float = minf(g.get_process_delta_time(), 0.05)
		if g.state == "play":
			warte -= dt
			_fliegen(dt)
			var txt := "Freiflug  ·  Landen: [b]%s[/b]" % g.settings.name_von("interact")
			if is_instance_valid(schnatz):
				_schnatz(dt)
				var d := schnatz.global_position.distance_to(p)
				txt += "\n" + ("Da! Da GLITZERT was!  %d m" % int(d) if d < 45.0 else "Kein Schnatz in Sicht.")
				if d < 1.9:
					_gefangen()
			g.ui.set_objective(txt)
			var taste := Input.is_action_pressed("interact") or Input.is_action_pressed("skip")
			if warte <= 0.0 and taste and not vorher:
				ab = true
			vorher = taste
		await g.get_tree().process_frame
	if not is_inside_tree():
		return
	await _landen()
	laeuft = false

func _gefangen() -> void:
	var n := int(g.ruf.wege.get("bt_schnatz", 0)) + 1
	g.ruf.wege["bt_schnatz"] = n
	g.day_done["bt_schnatz"] = 1
	schnatz.queue_free()
	schnatz = null
	g.audio.play("success", 0.0)
	g.bubble(g.filch, ["HAB DICH! Hundertfünfzig Punkte für den HAUSMEISTER!", "Potter braucht dafür eine BRILLE und ein ganzes Stadion!", "Gefangen. Einkassiert. Keine Fluggenehmigung."][(n - 1) % 3], 3.6, 2.0)
	g.add_sickel(5, "Schnatz gefangen")
	g.erfolge.gib("schnatz")

func _schnatz_bauen() -> void:
	schnatz = Node3D.new()
	add_child(schnatz)
	var k := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.07
	s.height = 0.14
	k.mesh = s
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.75, 0.2)
	m.metallic = 0.9
	m.roughness = 0.2
	m.emission_enabled = true
	m.emission = Color(1.0, 0.7, 0.15)
	m.emission_energy_multiplier = 1.8
	k.material_override = m
	schnatz.add_child(k)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(1.0, 0.94, 0.75, 0.75)
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fm.cull_mode = BaseMaterial3D.CULL_DISABLED
	for sd in [-1.0, 1.0]:
		var fl := MeshInstance3D.new()
		var pr := PrismMesh.new()
		pr.size = Vector3(0.09, 0.36, 0.004)
		fl.mesh = pr
		fl.material_override = fm
		fl.position = Vector3(sd * 0.2, 0.05, 0)
		fl.rotation.z = -sd * 1.35
		schnatz.add_child(fl)
	var a := rng.randf() * TAU
	schnatz.global_position = Vector3(70.0 + cos(a) * 55.0, Grounds.Y + 9.0, 20.0 + sin(a) * 45.0)
	s_z = schnatz.global_position

func _schnatz(dt: float) -> void:
	var q := schnatz.global_position
	var weg := q - p
	if q.distance_to(s_z) < 2.5 or (weg.length() < 9.0 and rng.randf() < dt * 0.9):
		# neues Ziel: von Filch weg, wenn er nah ist
		var a := rng.randf() * TAU
		var z := q + Vector3(cos(a), 0, sin(a)) * rng.randf_range(16.0, 34.0) + (weg.normalized() * 12.0 if weg.length() < 14.0 else Vector3.ZERO)
		s_z = Vector3(clampf(z.x, -40.0, 185.0), Grounds.Y + rng.randf_range(3.0, 17.0), clampf(z.z, -24.0, 108.0))
	var tempo := 11.5 if weg.length() < 12.0 else 7.0
	schnatz.global_position = q.move_toward(s_z, tempo * dt) + Vector3(sin(t * 7.0), cos(t * 9.0), sin(t * 8.0 + 1.0)) * 0.02
	schnatz.rotation.y = atan2(s_z.x - q.x, s_z.z - q.z)
	for i in 2:
		(schnatz.get_child(1 + i) as Node3D).rotation.x = sin(t * 60.0) * 0.7

# ---------------- Aufsteigen, Landen ----------------
var _dist := 0.0
var _lampe := 0

func _start(m: String, titel: String, unter: String) -> void:
	var f: Actor = g.filch
	macke = m
	m_t = 3.0
	m_an = 0.0
	stoesse = 0
	stoss_cd = 0.0
	v = Vector3.ZERO
	kipp = 0.0
	await g.ui.fade(1.0, 0.35)
	if g.active != f:
		g.switch_actor(f)
	g.no_switch = true
	g.cat_unten = true
	g.place_actor(g.cat, Vector3(STAND.x + 2.2, Grounds.Y + 0.05, STAND.z + 1.4), 0.3)
	_lampe = f.lantern_mode
	f.set_lantern_mode(3)
	f.set_physics_process(false)
	p = Vector3(STAND.x, Grounds.Y + 1.6, STAND.z + 5.5)
	f.rig.sit = 1.0
	f.rig.seat_h = 0.45
	f.rig.besen = 1.0
	f.velocity = Vector3.ZERO
	f.yaw = 0.0
	besen = HdProps.make("Schulbesen", Vector3(0, 0.80, -0.82), 0.0)
	besen.rotation.x = PI / 2
	f.model.add_child(besen)
	g.cam_yaw = PI
	g.cam_pitch = -0.18
	_dist = g.cam_dist
	g.cam_dist = 5.2
	_setzen(0.016)
	g.update_camera(1.0)
	g.ui.fade(0.0, 0.5)
	g.audio.play("whoosh", -5.0, 0.8)
	g.ui.show_card("Besen-Hauptuntersuchung", titel, unter, 1.8)
	# Drei Sekunden schweben, damit man sich zurechtfindet
	var w := 1.6
	while w > 0.0 and is_inside_tree():
		w -= minf(g.get_process_delta_time(), 0.05)
		p.y = Grounds.Y + 1.6 + 0.08 * sin(t * 2.0)
		_setzen(g.get_process_delta_time())
		await g.get_tree().process_frame

func _landen() -> void:
	var f: Actor = g.filch
	g.ui.set_objective("")
	await g.ui.fade(1.0, 0.45)
	_ringe_weg()
	if is_instance_valid(schnatz):
		schnatz.queue_free()
		schnatz = null
	if is_instance_valid(besen):
		besen.queue_free()
	f.rig.sit = 0.0
	f.rig.seat_h = -1.0
	f.rig.besen = 0.0
	f.model.position.y = 0.0
	f.model.rotation = Vector3(0, f.yaw, 0)
	f.set_physics_process(true)
	f.set_lantern_mode(_lampe)
	g.cam_dist = _dist
	g.cat_unten = false
	g.no_switch = false
	if not g.downed:
		g.place_actor(f, Vector3(STAND.x, Grounds.Y + 0.05, STAND.z + 1.6), PI)
		g.place_actor(g.cat, Vector3(STAND.x + 1.7, Grounds.Y + 0.05, STAND.z + 1.3), PI)
		g.set_camera_behind(f)
		g.update_camera(1.0)
	g.ui.fade(0.0, 0.5)
	g.control_lock = false

# ---------------- Ringe ----------------
func _ring(i: int) -> Vector3:
	return KURS[i] + Vector3(0, Grounds.Y, 0)

func _ringe_bauen() -> void:
	_ringe_weg()
	var matt := StandardMaterial3D.new()
	matt.albedo_color = Color(0.55, 0.42, 0.22)
	matt.roughness = 0.6
	for i in KURS.size():
		var a: Vector3 = _ring(maxi(0, i - 1)) if i > 0 else Vector3(STAND.x, Grounds.Y + 2.0, STAND.z + 5.0)
		var b: Vector3 = _ring(mini(KURS.size() - 1, i + 1))
		var d := (b - a).normalized()
		d.y *= 0.45
		var n := HdProps.make("Pruefring", _ring(i), 0.0, { "mat": { "Ring_Licht": matt } })
		add_child(n)
		n.global_basis = Basis.looking_at(-d.normalized(), Vector3.UP)
		ringe.append(n)
	hell = HdProps.make("Pruefring", Vector3.ZERO, 0.0)
	add_child(hell)
	_leuchte(0)

func _leuchte(i: int) -> void:
	for k in ringe.size():
		(ringe[k] as Node3D).visible = k > i and k <= i + 2      # die nächsten zwei sieht man schon kommen
	hell.global_transform = (ringe[i] as Node3D).global_transform

func _ringe_weg() -> void:
	for n in ringe:
		n.queue_free()
	ringe.clear()
	if is_instance_valid(hell):
		hell.queue_free()
	hell = null

# ---------------- Fliegen ----------------
func _fliegen(dt: float) -> void:
	t += dt
	var ein := Input.get_vector("move_l", "move_r", "move_b", "move_f")
	var hoch := Input.get_action_strength("jump") - Input.get_action_strength("sneak")
	var tempo := 15.0 if Input.is_action_pressed("run") else 10.0
	var extra := Vector3.ZERO
	var vorn := Vector3(sin(g.filch.yaw), 0, cos(g.filch.yaw))
	m_t -= dt
	m_an = maxf(0.0, m_an - dt)
	match macke:
		"links":
			extra = Vector3.UP.cross(vorn) * 3.6
		"bockt":
			if m_t <= 0.0:
				m_t = rng.randf_range(1.5, 2.6)
				v.y += 8.5
				g.audio.play("whoosh", -10.0, 1.3)
				g.cam_shake = 0.3
		"schluckauf":
			if m_t <= 0.0:
				m_t = rng.randf_range(1.6, 3.2)
				v += vorn * 13.0 + Vector3.UP * 1.5
				g.audio.play("click", 0.0, 1.9)
				g.cam_shake = 0.2
		"hoehe":
			extra.y = -minf(5.6, maxf(0.0, p.y - Grounds.Y - 3.0) * 0.45)
			if p.y > Grounds.Y + 6.0:           # zittert
				extra += Vector3(sin(t * 31.0), 0, cos(t * 27.0)) * 1.6
		"verkehrt":
			ein.x = -ein.x
			hoch = -hoch
		"bremse":
			ein.y = 1.0
			tempo = 14.0
		"pirouette":
			if m_t <= 0.0:
				m_t = rng.randf_range(4.5, 7.0)
				m_an = 1.1
				g.audio.play("whoosh", -6.0, 1.1)
			if m_an > 0.0:
				g.cam_yaw += dt * TAU / 1.1
		"heimweh":
			var h := Vector3(STAND.x, Grounds.Y + 3.0, STAND.z) - p
			extra = h.normalized() * minf(4.2, h.length() * 0.2)
		"muede":
			if m_t <= 0.0:
				m_t = rng.randf_range(5.0, 8.0)
				m_an = 2.0
				g.audio.play("schnarchen", -5.0, 1.15)
			if m_an > 0.0:
				tempo *= 0.15
				extra.y = -1.6
	var b := Basis.from_euler(Vector3(clampf(g.cam_pitch + 0.15, -0.9, 0.6), g.cam_yaw, 0))
	if macke == "pirouette" and m_an > 0.0:
		b = Basis(Vector3.UP, g.filch.yaw + PI)
	var soll := (b * Vector3(ein.x * 0.7, 0, -ein.y) + Vector3(0, hoch * 0.7, 0)) * tempo + extra
	soll.y += 0.4 * sin(t * 1.7)
	v = v.lerp(soll, 1.0 - exp(-2.2 * dt))
	var neu := p + v * dt
	stoss_cd = maxf(0.0, stoss_cd - dt)
	if _zu(neu):
		if stoss_cd <= 0.0:
			stoss_cd = 1.2
			stoesse += 1
			g.hurt(4.0, ["KLONK.", "Das war massiv.", "Aua. AUA.", "Wer hat das da HINGESTELLT?!"].pick_random())
			g.audio.play("clank", -4.0, 0.7)
		var rueck := Vector3(-v.x, absf(v.y) * 0.4 + 2.5, -v.z) * 0.6
		v = rueck
		neu = p + v * dt
		if _zu(neu):                    # schon drin: nach oben heraus
			neu = p + Vector3.UP * dt * 6.0
	p = neu
	p.x = clampf(p.x, -58.0, 205.0)
	p.z = clampf(p.z, -33.0, 116.0)
	p.y = clampf(p.y, Grounds.Y + maxf(0.9, 0.9 + maxf(0.0, g.grounds.gelaende(p.x, p.z))), Grounds.Y + 26.0)
	_setzen(dt)

# Wand, Turm, Dach oder Baum im Weg?
func _zu(q: Vector3) -> bool:
	if g.castle.blocked(q.x, q.z, q.y - 0.5, 0.45, false):
		return true
	var h := q.y - Grounds.Y
	if h < 8.5:
		var r := 0.6 if h < 2.0 else 1.5 * (1.0 - h / 9.5)
		for b in g.grounds.trees:
			if absf(b.x - q.x) < r and absf(b.y - q.z) < r:
				return true
	return false

func _setzen(dt: float) -> void:
	var f: Actor = g.filch
	var flach := Vector2(v.x, v.z)
	var alt := f.yaw
	if flach.length() > 0.8:
		f.yaw = lerp_angle(f.yaw, atan2(v.x, v.z), minf(1.0, dt * 4.0))
	kipp = lerpf(kipp, clampf(wrapf(f.yaw - alt, -PI, PI) / maxf(dt, 0.001) * -0.22, -0.6, 0.6), minf(1.0, dt * 4.0))
	f.t += dt
	f.global_position = p - Vector3(0, 0.45, 0)
	f.velocity = Vector3.ZERO
	f.rig.air = false
	f.rig.vy = 0.0
	f.rig.crouch = 0.0
	f.rig.mopping = false
	f.rig.animate(0.0, dt, f.t)
	f.model.rotation = Vector3(clampf(-v.y * 0.035, -0.35, 0.35), f.yaw, -kipp + (0.25 if macke == "links" else 0.0))
