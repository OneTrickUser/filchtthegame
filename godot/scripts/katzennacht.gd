# Katzennacht: Bonusgeschichte aus dem Hauptmenü. Filch liegt mit Drachenschnupfen im Bett, Mrs. Norris hütet das Schloss allein.
# Man spielt nur die Katze: Schüler anstarren, bis sie ins Bett gehen, einen Trank aus Snapes Vorrat stibitzen, Peeves anspringen –
# und Filch darf dabei nicht aufwachen. Schreibt NIE den Spielstand der Geschichte, nur das beste Zeugnis im Fortschritt.
class_name Katzennacht
extends Chapter2

const VORRAT := Vector3(-17.4, Y0, 12.75)          # Snapes Vorratskammer (Zelle im Kerker)
const REGAL := Vector3(-16.9, Y0, 12.75)
const BETT_MITTE := Vector3(-0.35, Y0 + 0.52, -66.3)
const NACHT := 600.0                               # Sekunden von 23 bis 6 Uhr (danach läuft die Uhr einfach langsamer)
const HOF_ORTE := [Vector3(-12, 0, -16), Vector3(12, 0, -14), Vector3(-2, 0, 10), Vector3(16, 0, 16), Vector3(6, 0, 4), Vector3(12, 0, 17), Vector3(-2, 0, 16), Vector3(6, 0, -11)]
const GANG := [Vector3(0, 0, -26), Vector3(1.4, 0, -32), Vector3(-1.4, 0, -38), Vector3(1.2, 0, -44), Vector3(-1.5, 0, -50)]
# Durchgänge: Ort, Beschriftung, Ziel, Blick
const TUEREN := [
	[Vector3(0, Y0, -59.6), "Durch die Katzenklappe in den Korridor", Vector3(0, 0, -60.2), 0.0],
	[Vector3(0, 0, -61.3), "Durch die Katzenklappe ins Büro", Vector3(0, Y0, -60.3), PI],
	[Vector3(-3.3, 0, -50.0), "Die Kerkertreppe hinunter", Vector3(-21.0, Y0, 22.4), PI],
	[Vector3(-21.0, Y0, 23.3), "Hinauf in den Korridor", Vector3(-2.7, 0, -50.0), PI / 2]]
const KINDER := [
	{ "art": "gang", "start": Vector3(-1.4, 0, -36), "ab": 0.0, "spruch": "Die Küche ist HIER lang. Glaub ich.", "raus": "Ich hab nichts gegessen! NOCH nichts!" },
	{ "art": "hof", "start": Vector3(-12, 0, -16), "ab": 0.0, "spruch": "Sternschnuppen gucken ist quasi Hausaufgabe.", "raus": "Schon gut! Ich geh ja! Hör auf zu GUCKEN!" },
	{ "art": "hof", "start": Vector3(6, 0, 4), "ab": 15.0, "umhang": true, "spruch": "Mich sieht KEINER. Haha.", "raus": "Woher WEISST du, wo ich stehe?!" },
	{ "art": "mutprobe", "start": Vector3(12, 0, 17), "ab": 45.0, "spruch": "Dreimal bei Filch klopfen und weg. Easy.", "raus": "Die Mutprobe war gar nicht meine Idee! Doch. War sie." },
	{ "art": "hof", "start": Vector3(16, 0, 16), "ab": 70.0, "wer": "fred", "halt": 2.4, "spruch": "Abend, Mrs. Norris. Neue Schnurrhaare?", "raus": "Na schön. Eins zu null für die Katze." },
	{ "art": "gang", "start": Vector3(1.4, 0, -32), "ab": 85.0, "wer": "george", "halt": 2.4, "spruch": "Fred? FRED? Die Katze ist allein. Das ist unheimlich.", "raus": "Ich geh freiwillig. Sag das bitte Filch. Ach so. Du kannst ja nicht." }]
const SCHRECK := ["Die KATZE! Wo die ist, ist Filch!", "Oh nein. Die Augen. DIE AUGEN!", "Mrs. Norris! Lauf!", "Husch! Kschhh! … Es hilft nicht!"]

var kinder: Array = []          # { npc, art, it, zu, … }
var geschickt := 0
var schlaf := 100.0             # so fest schläft Filch
var geweckt := 0
var erwischt := 0               # von Snape hinausgetragen
var uhr := 0.0
var trank: Node3D               # Phiole
var hat_trank := false
var gegeben := false
var kopf: BoneAttachment3D
var decke: Node3D
var spur_cd := 0.0
var its: Array = []
var peeves_an := false
var sn: Npc
var sst := {}
var meld := ""                  # verhindert, dass die Zieltafel jedes Bild neu gesetzt wird

func run(_start := 0) -> void:
	castle = g.castle
	annex = Annex.new()
	g.lnode(annex)
	annex.build(g)
	annex.castle_door_meshes()
	_aufbau()
	_night()
	while true:
		await _nacht()

func _aufbau() -> void:
	g.ui.portraits["katze"] = g.ui.portraits.get("norris")
	var c3 := Chapter3.new(g)
	c3.castle = castle
	c3.annex = annex
	c3._vorratsregal()
	annex.sign_text("Vorräte – Prof. S. Snape", Vector3(-19.2, 3.1, 12.75), -PI / 2, 24)
	for d in TUEREN:
		_tuer(d)
	annex.bett_klappen(true, true)
	decke = HdProps.make("Schlaefer", BETT_MITTE + Vector3(0.05, 0.0, 0.0), 0.0)
	decke.scale = Vector3(1.0, 1.75, 0.86)
	g.lnode(decke)

func _tuer(d: Array) -> void:
	g.add_interact({ "pos": d[0], "r": 1.3, "who": "cat", "label": d[1], "extra": true, "immer": true, "on_done": func(): await _husch(d[2], d[3]) })

func _husch(to: Vector3, yaw: float) -> void:
	g.control_lock = true
	g.audio.play("whoosh", -14.0, 1.5)
	await g.ui.fade(1.0, 0.25)
	_katze_hin(to, yaw)
	await g.get_tree().process_frame
	g.ui.fade(0.0, 0.3)
	g.control_lock = false

func _katze_hin(to: Vector3, yaw: float) -> void:
	g.place_actor(g.cat, to, yaw)
	g.set_camera_behind(g.cat)
	g.cam_pitch = -0.2
	g.update_camera(1.0)
	annex._update_zone()

# Filch liegt auf dem Klappbett: auf dem Rücken, Kopf zur Fensterseite, Decke bis zur Brust
func _filch_hinlegen() -> void:
	var f: Actor = g.filch
	f.frozen = true
	f.input_dir = Vector3.ZERO
	f.set_lantern_mode(3)
	f.set_physics_process(false)
	f.collision_layer = 0
	f.global_position = BETT_MITTE + Vector3(0.86, 0.02, 0.0)
	f.yaw = PI / 2
	f.model.rotation = Vector3(-PI / 2, PI / 2, 0)
	_zugedeckt(true)

# Unter der Decke braucht es keine Stiefel: alles unterhalb der Brust ausblenden, sonst schaut es durch den Stoff
func _zugedeckt(v: bool) -> void:
	var mi := g.filch.model.find_child("FilchMesh", true, false) as MeshInstance3D
	if mi == null:
		return
	var leer: StandardMaterial3D = null
	if v:
		leer = StandardMaterial3D.new()
		leer.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		leer.albedo_color = Color(0, 0, 0, 0)
	for i in mi.mesh.get_surface_count():
		var m := mi.mesh.surface_get_material(i)
		if m and m.resource_name in ["Leder", "Messing", "Eisen", "Naht", "Flicken", "Hose", "Stiefel", "Sohle"]:
			if v:
				mi.set_meta("alt_%d" % i, mi.get_surface_override_material(i))
				mi.set_surface_override_material(i, leer)
			elif mi.has_meta("alt_%d" % i):
				mi.set_surface_override_material(i, mi.get_meta("alt_%d" % i))
				mi.remove_meta("alt_%d" % i)

func _nacht() -> void:
	var ui: GameUI = g.ui
	geschickt = 0; schlaf = 100.0; geweckt = 0; erwischt = 0; uhr = 0.0; hat_trank = false; gegeben = false; peeves_an = false; meld = ""
	g.control_lock = true
	ui.show_hud(false)
	await ui.fade(1.0, 0.3)
	g.solo = true
	g.no_switch = true
	g.cat_pinned = true
	g.active = g.cat
	ui.set_bonus("katze")
	_filch_hinlegen()
	_katze_hin(Vector3(1.3, Y0, -64.2), PI)
	await ui.show_card("Eine Bonusgeschichte", "Katzennacht", "In dieser Nacht liegt Argus Filch mit Drachenschnupfen im Bett.\nDas Schloss gehört heute jemand anderem.", 3.6)
	ui.fade(0.0, 0.8)
	g.cine_begin()
	g.cine_shot(Vector3(1.5, Y0 + 1.5, -64.3), Vector3(-0.8, Y0 + 0.7, -66.3), 48.0)
	_hatschi()
	await ui.say([
		["filch", "Ha… ha… HATSCHI!"],
		["erzaehler", "Drachenschnupfen ist harmlos. Man darf nur nicht in Richtung der Gardinen niesen. Es gibt keine Gardinen mehr."],
		["filch", "Die Runde … wer macht denn jetzt die Runde … ich steh gleich auf … gleich …"],
	])
	g.cine_shot(Vector3(0.55, Y0 + 0.5, -65.2), Vector3(1.3, Y0 + 0.3, -64.2), 42.0)
	await ui.say([
		["katze", "Er steht nicht auf. Er versucht es seit Dienstag."],
		["katze", "Fünfundzwanzig Jahre lang bin ich diesem Mann hinterhergelaufen, damit er sich nicht verläuft. Er nennt das: „mein treuer Schatten“. Reizend."],
		["katze", "Heute Nacht also ich. Erstens: Schüler ins Bett. Zweitens: Medizin. Der Aufpäppeltrank steht in Professor Snapes Vorratskammer, zweites Brett von unten."],
		["katze", "Drittens, und das ist das Schwierigste: Argus muss SCHLAFEN. Und zwar durch."],
	])
	g.cine_end()
	g.control_lock = false
	ui.tip("Du bist heute [b]nur Mrs. Norris[/b]. Schleich dich an Schüler heran und [b]starr[/b] sie an, bis sie gehen. [b]L[/b]: Witterung aufnehmen – leuchtende Pfoten zeigen den Weg.", 11.0)
	_kinder_los()
	_snape_los()
	_trank_hin()
	_bett_it()
	while not (gegeben and geschickt >= KINDER.size()):
		await _bild()
	await _peeves()
	await _heim()
	await _zeugnis()

# ein Bild der laufenden Nacht
func _bild() -> void:
	await g.get_tree().process_frame
	var dt: float = minf(g.get_process_delta_time(), 0.05)
	if g.state != "play" or g.control_lock or g.ui.dialog_active:
		return
	uhr += dt
	spur_cd -= dt
	schlaf = minf(100.0, schlaf + dt * 0.5)
	_kinder_zeit(dt)
	_snape_zeit(dt)
	_trank_halten()
	_atmen()
	_tafel()
	if schlaf < 1.0:
		await _aufgewacht()

func _atmen() -> void:
	if is_instance_valid(decke):
		decke.scale.y = 1.75 + 0.05 * sin(uhr * 1.5)
	if annex.zone == "buero" and fmod(uhr, 4.2) < 0.03:
		g.audio.play("schnarchen", -12.0)

func _uhrzeit() -> String:
	var m := int(minf(uhr / NACHT, 0.98 + uhr / NACHT * 0.001) * 420.0)
	return "%02d:%02d" % [(23 + m / 60) % 24, m % 60 / 10 * 10]

func _tafel() -> void:
	var farbe := "4f7d3a" if schlaf > 55.0 else ("c98a1b" if schlaf > 25.0 else "c0392b")
	var z: Array = []
	if peeves_an:
		z.append("Spring [b]Peeves[/b] an!")
	else:
		z.append("%s Schüler ins Bett starren: [b]%d/%d[/b]" % ["✓" if geschickt >= KINDER.size() else "•", geschickt, KINDER.size()])
		z.append("✓ Medizin gebracht" if gegeben else ("• Bring Filch den [b]Trank[/b]" if hat_trank else "• [b]Aufpäppeltrank[/b] aus Snapes Kammer (Kerker)"))
	var s := "%s Uhr\n%s\nFilchs Schlaf  [color=#%s]%s[/color]" % [_uhrzeit(), "\n".join(z), farbe, Nachtschicht.balken_(schlaf / 100.0)]
	if s != meld:
		meld = s
		g.ui.set_objective(s)

func _hatschi() -> void:
	g.audio.play("zischen", -4.0, 0.8)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.5, 0.15)
	l.light_energy = 5.0
	l.omni_range = 5.0
	g.lnode(l)
	l.global_position = BETT_MITTE + Vector3(-0.8, 0.8, 0.1)
	HdProps.flammen(l, [Vector3(0, 0, 0), Vector3(0.08, 0.16, 0.05)], 0.3)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y + 0.8, 0.6)
	tw.parallel().tween_property(l, "scale", Vector3.ONE * 0.1, 0.6)
	tw.parallel().tween_property(l, "light_energy", 0.0, 0.6)
	tw.tween_callback(l.queue_free)

func laerm(n: float, wo: Vector3, text := "") -> void:
	schlaf = maxf(0.0, schlaf - n)
	if text != "":
		g.ui.toast(text, 1.8)

func _aufgewacht() -> void:
	var ui: GameUI = g.ui
	geweckt += 1
	g.control_lock = true
	var p: Vector3 = g.cat.global_position
	var y: float = g.cat.yaw
	g.audio.play("alert", -4.0)
	await ui.fade(1.0, 0.35)
	_katze_hin(BETT_MITTE + Vector3(-0.05, 0.35, 0.0), -PI / 2)
	g.cine_begin()
	g.cine_shot(Vector3(0.9, Y0 + 1.5, -64.9), Vector3(-0.8, Y0 + 0.75, -66.3), 45.0)
	ui.fade(0.0, 0.3)
	await ui.say([[
		["filch", "SCHÜLER?! WO?! Ich hab was GEHÖRT!"], ["filch", "Wer KLOPFT da?! Ich komm! Ich … wo sind meine Beine?"], ["filch", "PEEVES! Das war PEEVES! Den kenn ich am KLAPPERN!"]][mini(geweckt - 1, 2)],
		["erzaehler", "Mrs. Norris setzt sich auf seine Brust. Sie wiegt vier Kilo. Es fühlt sich an wie vierzig."],
		["filch", "… Ach so. Du bist das. Na dann …"],
		["katze", ["Geht doch.", "Man muss ihn nur richtig beschweren.", "Ich hätte Bibliothekarin werden sollen. Da ist es leise."][mini(geweckt - 1, 2)]]])
	await ui.fade(1.0, 0.3)
	g.cine_end()
	_katze_hin(p, y)
	schlaf = 75.0
	ui.fade(0.0, 0.3)
	g.control_lock = false

# ------------------------------------------------------------- Schüler
func _kinder_los() -> void:
	kinder.clear()
	for i in KINDER.size():
		var k: Dictionary = KINDER[i].duplicate()
		k.merge({ "npc": null, "it": null, "zustand": "warten", "t": 0.0, "nr": i, "sah": -99.0, "gesagt": false, "geistig": false, "letzt": Vector3.ZERO })
		kinder.append(k)

func _kind_da(k: Dictionary) -> void:
	k.start.y = castle.ground_at(k.start.x, k.start.z, 2.5)
	var n: Npc = g.make_npc(k.get("wer", "s%d" % [2, 5, 1, 7, 0, 0][k.nr]), k.start, PI)
	n.look_target = null
	n.set_map(n.map_name + (" (Tarnumhang)" if k.has("umhang") else ""), true)
	n.rig.crouch = 0.45
	k.npc = n
	k.zustand = "geht"
	k.letzt = k.start
	if k.has("umhang"):
		k.geist = Geist.an(n.model)
		n.model.visible = false
	k.it = g.add_interact({ "pos": func(): return n.global_position if is_instance_valid(n) else Vector3(0, -999, 0), "r": 1.6, "who": "cat", "hold": k.get("halt", 1.1), "sound": "schnurren",
		"label": "Anstarren", "immer": true, "cond": func(): return k.zustand in ["geht", "rennt", "starr", "klopft"], "on_progress": func(_p):
			k.zustand = "starr"
			k.t = 0.0
			n.path = []
			n.face_point(g.cat.global_position)
			g.cat.input_dir = Vector3.ZERO,
		"on_done": func(): _kind_weg(k) })
	_kind_ziel(k)

func _kind_ziel(k: Dictionary) -> void:
	var n: Npc = k.npc
	var ziel: Vector3 = Vector3(0, 0, -59.2) if k.art == "mutprobe" else ((GANG if k.art == "gang" else HOF_ORTE) as Array).pick_random()
	var weg: Array = castle.find_path(n.global_position, ziel, 0.28)
	n.rig.crouch = 0.45
	n.go(weg if not weg.is_empty() else [ziel], 1.7)
	k.ziel = ziel

func _kinder_zeit(dt: float) -> void:
	var c: Vector3 = g.cat.global_position
	for k in kinder:
		if k.zustand == "warten":
			if uhr >= k.ab:
				_kind_da(k)
			continue
		if k.zustand == "fertig" or not is_instance_valid(k.npc):
			continue
		var n: Npc = k.npc
		k.t += dt
		var d := n.global_position.distance_to(c)
		if k.has("umhang") and k.zustand != "heim":
			var nah := d < 9.0
			if nah != n.model.visible:
				n.model.visible = nah
			if n.global_position.distance_to(k.letzt) > 0.55:
				k.letzt = n.global_position
				_abdruck(n)
		match k.zustand:
			"geht":
				if not k.gesagt and d < 9.0:
					k.gesagt = true
					n.say_bubble(k.spruch, 2.8)
				if _kind_sieht(n, d) and uhr - k.sah > 5.0:
					k.sah = uhr
					k.zustand = "rennt"
					k.t = 0.0
					n.rig.crouch = 0.0
					n.say_bubble(SCHRECK.pick_random(), 1.8)
					g.audio.play("alert", -8.0)
					laerm(5.0, n.global_position)
					_kind_flucht(k)
				elif n.arrived():
					if k.art == "mutprobe" and n.global_position.distance_to(k.ziel) < 1.0:
						_klopfen(k)
					else:
						n.rig.idle_type = "look"
						if k.t > 7.0:
							k.t = 0.0
							_kind_ziel(k)
			"rennt":
				if k.t > 4.5 or n.arrived():
					k.zustand = "geht"
					k.t = 0.0
					_kind_ziel(k)
			"starr":
				if k.t > 0.5:           # losgelassen: sofort weiter
					k.zustand = "geht"
					k.t = 0.0
					_kind_ziel(k)
			"heim":
				if n.arrived() or k.t > 40.0:
					k.zustand = "fertig"
					n.queue_free()

func _kind_sieht(n: Npc, d: float) -> bool:
	if d > (2.4 if g.sneak_on else 5.0) or absf(g.cat.global_position.y - n.global_position.y) > 2.5:
		return false
	var v: Vector3 = g.cat.global_position - n.global_position
	if absf(wrapf(atan2(v.x, v.z) - n.yaw, -PI, PI)) > 1.0:
		return false
	return castle.sight_clear(n.global_position + Vector3.UP * 1.5, g.cat.global_position + Vector3.UP * 0.35)

func _kind_flucht(k: Dictionary) -> void:
	var orte: Array = (HOF_ORTE + GANG) if k.art == "mutprobe" else (GANG if k.art == "gang" else HOF_ORTE)
	var c: Vector3 = g.cat.global_position
	var best: Vector3 = orte[0]
	for o: Vector3 in orte:
		if o.distance_to(c) - 0.4 * o.distance_to(k.npc.global_position) > best.distance_to(c) - 0.4 * best.distance_to(k.npc.global_position):
			best = o
	var weg: Array = castle.find_path(k.npc.global_position, best, 0.28)
	k.npc.go(weg if not weg.is_empty() else [best], 4.2)

func _klopfen(k: Dictionary) -> void:
	k.zustand = "klopft"
	var n: Npc = k.npc
	n.face(PI)
	for i in 3:
		await g.wait(0.35)
		if k.zustand != "klopft":
			return
		g.audio.play("clank", -6.0, 0.5)
	laerm(30.0, n.global_position, "Es klopft an Filchs Tür! [b]Filchs Schlaf −30[/b]")
	if is_instance_valid(n) and k.zustand == "klopft":
		k.zustand = "rennt"
		n.rig.crouch = 0.0
		n.say_bubble("Hihihi! NOCHMAL!", 1.8)
		k.t = -6.0
		var weg: Array = castle.find_path(n.global_position, Vector3(0, 0, -26), 0.28)
		n.go(weg if not weg.is_empty() else [Vector3(0, 0, -26)], 4.2)

func _kind_weg(k: Dictionary) -> void:
	g.remove_interact(k.it)
	k.zustand = "heim"
	k.t = 0.0
	geschickt += 1
	var n: Npc = k.npc
	if k.has("umhang"):
		n.model.visible = true
		Geist.aus(k.geist)
	n.set_map(n.map_name.replace(" (Tarnumhang)", ""), false)
	n.rig.crouch = 0.0
	n.say_bubble(k.raus, 2.8)
	g.audio.play("meow", -2.0, 0.85)
	g.audio.play("success", -8.0)
	g.ui.toast(["Zwei gelbe Augen. Kein Blinzeln. Es wirkt immer.", "Der Blick sitzt. Fünfundzwanzig Jahre Übung.", "Tarnumhang. Süß. Er riecht nach Käsefüßen.", "Noch einer, der ab heute an Wiedergeburt glaubt.",
		"Ein Weasley. Sie blinzeln später als die anderen. Aber sie blinzeln.", "Der andere Weasley. Man verwechselt sie nur, wenn man keine Nase hat."][k.nr], 2.8)
	var weg: Array = castle.find_path(n.global_position, Vector3(0, 0, -50), 0.28)
	await g.wait(1.2)
	if is_instance_valid(n):
		n.go(weg if not weg.is_empty() else [Vector3(0, 0, -50)], 2.6)

func _abdruck(n: Npc) -> void:
	_pfote(n.global_position, n.yaw, Prints.shoe(), Color(0.12, 0.1, 0.08, 0.6), Vector2(0.12, 0.27), 5.0, false)

func _pfote(p: Vector3, y: float, tex: Texture2D, col: Color, size: Vector2, dauer: float, leuchtet: bool) -> void:
	var m := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = size
	m.mesh = pm
	var mt := Prints.material(tex, col)
	if leuchtet:
		mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mt.no_depth_test = false
	m.material_override = mt
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.lnode(m)
	m.global_position = p + Vector3.UP * 0.03
	m.rotation.y = y
	var tw := m.create_tween()
	tw.tween_interval(dauer)
	tw.tween_property(mt, "albedo_color:a", 0.0, 1.5)
	tw.tween_callback(m.queue_free)

# ------------------------------------------------------------- Witterung: leuchtende Pfoten zum nächsten Ziel
func witterung() -> void:
	if spur_cd > 0.0:
		return
	spur_cd = 3.0
	var ziel = _naechstes()
	if ziel == null:
		return
	g.audio.play("schnurren", -8.0, 1.5)
	var a: Vector3 = g.cat.global_position
	var von := _raum(a)
	var nach := _raum(ziel)
	var z: Vector3 = ziel
	if von != nach:                    # erst zur richtigen Tür
		z = TUEREN[0][0] if von == "buero" else (TUEREN[3][0] if von == "kerker" else (TUEREN[1][0] if nach == "buero" else TUEREN[2][0]))
	var weg: Array = castle.find_path(a, z, 0.2) if von == "" else Wege.weg(g.get_world_3d().direct_space_state, a, z, 0.16)
	if weg.is_empty():
		weg = [z]
	var p := a
	var rest := 0.7
	var seite := 1.0
	var n := 0
	for q: Vector3 in weg:
		var d := Vector3(q.x - p.x, 0, q.z - p.z)
		var len := d.length()
		var u := d / maxf(len, 0.001)
		var s := rest
		while s < len and n < 26:
			var o := p + u * s + Vector3(u.z, 0, -u.x) * 0.07 * seite
			o.y = (castle.ground_at(o.x, o.z, a.y + 0.5) if von == "" else Y0)
			_pfote(o, atan2(u.x, u.z), Prints.pfote(), Color(1.0, 0.78, 0.25, 0.95), Vector2(0.2, 0.2), 2.4 + n * 0.12, true)
			seite = -seite
			s += 0.5
			n += 1
		rest = s - len
		p = q

func _raum(p: Vector3) -> String:
	return "" if p.y > -20.0 else ("kerker" if p.x < -10.0 else "buero")

func _naechstes():
	if peeves_an:
		return Vector3(0, 0, -50)
	if hat_trank and not gegeben:
		return Vector3(-0.2, Y0, -65.4)
	var c: Vector3 = g.cat.global_position
	if _raum(c) == "kerker" and not gegeben:
		return VORRAT
	var best = null
	for k in kinder:
		if k.zustand in ["geht", "rennt", "starr", "klopft"] and is_instance_valid(k.npc):
			var w: float = k.npc.global_position.distance_to(c) - (25.0 if k.art == "mutprobe" else 0.0)
			if best == null or w < best[0]:
				best = [w, k.npc.global_position]
	if best != null:
		return best[1]
	return null if gegeben else VORRAT

# ------------------------------------------------------------- Snape und der Trank
func _trank_hin() -> void:
	hat_trank = false
	if is_instance_valid(trank):
		trank.queue_free()
	trank = HdProps.make("Phiole_Blut", Vector3(-16.75, Y0 + 0.62, 12.75), 0.0, { "scale": 1.3 })
	g.lnode(trank)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.75, 0.3)
	l.light_energy = 0.5
	l.omni_range = 1.2
	trank.add_child(l)
	l.position.y = 0.1
	var o := {}
	o.it = g.add_interact({ "pos": REGAL, "r": 1.3, "who": "cat", "label": "Trank ins Maul nehmen (vorsichtig)", "hold": 1.4, "sound": "step_cat", "on_done": func():
		hat_trank = true
		g.audio.play("pickup", -2.0, 1.3)
		g.ui.toast("[b]Aufpäppeltrank.[/b] Schmeckt außen schon furchtbar.", 2.4) })
	its.append(o.it)

func _trank_halten() -> void:
	if not hat_trank or not is_instance_valid(trank):
		return
	if not is_instance_valid(kopf):
		var sk: Skeleton3D = g.cat.model.find_child("Skeleton3D", true, false)
		if sk:
			kopf = BoneAttachment3D.new()
			kopf.bone_name = "head"
			sk.add_child(kopf)
	var y: float = g.cat.model.global_rotation.y
	var vor := Vector3(sin(y), 0, cos(y))
	var p: Vector3 = kopf.global_position if is_instance_valid(kopf) else g.cat.global_position + vor * 0.17 + Vector3(0, 0.33, 0)
	trank.rotation = Vector3(0, y, PI / 2)
	trank.global_position = p + vor * 0.075 + Vector3(0, -0.055, 0) + Vector3(cos(y), 0, -sin(y)) * 0.06

func _snape_los() -> void:
	if is_instance_valid(sn):
		sn.queue_free()
	sn = npc("g_snape", VORRAT + Vector3(-0.6, 0, -1.4), PI / 2)
	sn.look_target = null
	sn.set_solid(true)
	sn.set_map("Severus Snape", true)
	sst = { "phase": 0, "t": 2.0, "f": 0.0 }

func _snape_zeit(dt: float) -> void:
	if not is_instance_valid(sn):
		return
	sst.t += dt
	match int(sst.phase):
		0:           # sortiert Gläser
			sn.face(PI / 2)
			if sst.t > 7.0:
				sst.phase = 1
				sn.go([Vector3(-18.2, Y0, 12.75), Vector3(-21.0, Y0, 12.75), Vector3(-21.0, Y0, -3.0)], 1.6)
		1:
			if sn.arrived():
				sst.phase = 2
				sst.t = 0.0
				sn.face(PI)
		2:           # horcht nach Süden, Rücken zur Kammer
			if sst.t > 7.0:
				sst.phase = 3
				sn.go([Vector3(-21.0, Y0, 12.75), Vector3(-18.2, Y0, 12.75), VORRAT + Vector3(-0.6, 0, -1.4)], 1.6)
				if randf() < 0.6 and _raum(g.cat.global_position) == "kerker":
					sn.say_bubble(["Fünf Gläser Florfliegen. Gestern waren es sechs.", "Ich rieche … Hering.", "Wer nachts schleicht, sollte es KÖNNEN."].pick_random(), 2.6)
		3:
			if sn.arrived():
				sst.phase = 0
				sst.t = 0.0
	var sieht := _snape_sieht()
	sst.f = clampf(sst.f + (dt / (0.8 if not g.sneak_on else 1.5) if sieht else -dt * 0.7), 0.0, 1.0)
	g.ui.detect(g.screen_pos(sn.global_position + Vector3.UP * 2.15) if sst.f > 0.02 else null, sst.f)
	if sst.f >= 1.0:
		_rausgetragen()

func _snape_sieht() -> bool:
	var c: Vector3 = g.cat.global_position
	var p := sn.global_position
	if _raum(c) != "kerker":
		return false
	var d := Vector2(c.x - p.x, c.z - p.z)
	if d.length() > (4.5 if g.sneak_on else 8.0):
		return false
	if d.length() < 1.0:
		return true
	if absf(wrapf(atan2(d.x, d.y) - sn.yaw, -PI, PI)) > 1.0:
		return false
	return castle.sight_clear(p + Vector3.UP * 1.6, c + Vector3.UP * 0.3)

func _rausgetragen() -> void:
	erwischt += 1
	sst.f = 0.0
	g.ui.detect(null)
	sn.path = []
	sn.face_point(g.cat.global_position)
	g.audio.play("alert", -4.0)
	await g.say([
		["snape", ["Filchs Fellknäuel. In MEINEM Kerker.", "Schon wieder. Hat dieses Tier kein Zuhause?", "Ich könnte einen Schal gebrauchen. Einen grauen."][mini(erwischt - 1, 2)]],
		["snape", "Und das bleibt hier." if hat_trank else "Hinaus."],
		["katze", ["Er trägt mich am Nackenfell. Das hat seit 1973 niemand mehr gewagt.", "Er hat kalte Finger. Notiert.", "Ein Schal. Sehr witzig, Severus."][mini(erwischt - 1, 2)]]])
	g.control_lock = true
	if hat_trank:
		_trank_hin()
	await _husch(TUEREN[3][2], TUEREN[3][3])
	sst.phase = 0
	sst.t = 0.0
	sn.path = []
	sn.global_position = VORRAT + Vector3(-0.6, 0, -1.4)

func _bett_it() -> void:
	its.append(g.add_interact({ "pos": Vector3(-0.2, Y0, -65.4), "r": 1.5, "who": "cat", "label": "Filch den Trank geben", "cond": func(): return hat_trank and not gegeben, "on_done": _geben }))

func _geben() -> void:
	gegeben = true
	hat_trank = false
	g.audio.play("pickup", -4.0, 0.8)
	if is_instance_valid(trank):
		trank.global_position = Vector3(-1.05, Y0 + 0.60, -65.98)
		trank.rotation = Vector3.ZERO
	g.cine_begin()
	g.cine_shot(Vector3(0.7, Y0 + 1.25, -64.9), Vector3(-0.85, Y0 + 0.7, -66.3), 42.0)
	_hatschi()
	await g.ui.say([
		["filch", "Hm? … Hat mir wer … Medizin … bist du das, Mama?"],
		["katze", "Nah dran."],
		["erzaehler", "Er trinkt im Schlaf. Rauch kommt aus beiden Ohren. Das ist beim Aufpäppeltrank normal, bei Filch aber auch sonst."]])
	g.cine_end()
	if is_instance_valid(trank):
		trank.queue_free()
	if geschickt < KINDER.size():
		g.ui.toast("Medizin sitzt. Fehlen noch [b]%d[/b] Schüler." % (KINDER.size() - geschickt), 2.6)

# ------------------------------------------------------------- Peeves mit Topf und Kelle vor der Bürotür: anspringen!
func _peeves() -> void:
	var ui: GameUI = g.ui
	if is_instance_valid(sn):
		sn.queue_free()
	sn = null
	ui.detect(null)
	g.control_lock = true
	await ui.fade(1.0, 0.4)
	_katze_hin(Vector3(0.0, 0, -40.0), PI)
	pv_neu()
	g.cine_begin()
	g.cine_shot(Vector3(1.8, 1.2, -47.5), Vector3(0, 1.6, -52.0), 50.0)
	ui.fade(0.0, 0.4)
	g.audio.play("cackle", -2.0)
	await ui.say([
		["peeves", "Filchi ist KRANK! Filchi ist KRANK! Da braucht er doch … ein STÄNDCHEN!"],
		["erzaehler", "Peeves hat einen Kessel, eine Kelle und kein Rhythmusgefühl."],
		["katze", "Nein. Nicht vor DIESER Tür."]])
	g.cine_end()
	g.control_lock = false
	peeves_an = true
	schlaf = maxf(schlaf, 80.0)
	ui.tip("Peeves schwebt tief: Lauf hin und [b]spring[/b] ihn an ([b]Leertaste[/b])! Viermal, dann lässt er alles fallen.", 8.0)
	var st := { "n": 0, "ziel": 0, "steh": 0.0, "hoch": 0.0, "klopf": 1.5 }
	var orte := [Vector3(0, 1.42, -54), Vector3(1.7, 1.42, -48), Vector3(-1.6, 1.42, -56), Vector3(1.2, 1.42, -42), Vector3(-1.5, 1.42, -47), Vector3(0.4, 1.42, -57.5)]
	while st.n < 4:
		await _bild()
		if g.state != "play" or g.control_lock or g.ui.dialog_active:
			continue
		var dt: float = minf(g.get_process_delta_time(), 0.05)
		var z: Vector3 = orte[st.ziel]
		st.hoch = maxf(0.0, st.hoch - dt)
		z.y += minf(1.0, st.hoch) * 1.7
		pv.look_at_target = g.cat
		pv.global_position = pv.global_position.move_toward(z, dt * (3.0 + st.n * 0.7))
		if Vector2(pv.global_position.x - z.x, pv.global_position.z - z.z).length() < 0.2:
			st.steh += dt
			if st.steh > 3.4 - st.n * 0.4:
				st.steh = 0.0
				st.ziel = (st.ziel + 1 + randi() % 3) % orte.size()
		st.klopf -= dt
		if st.klopf <= 0.0:
			st.klopf = 1.5
			g.audio.play("clank", 0.0, randf_range(0.8, 1.3))
			g.bubble(pv, ["DENGEL!", "SCHEPPER!", "KLONK! KLONK!", "Guten MORGEN, Filchi!"].pick_random(), 1.0, 1.7)
			laerm(5.0, pv.global_position)
		var c: Vector3 = g.cat.global_position + Vector3(0, 0.3, 0)
		var q: Vector3 = pv.global_position
		if st.hoch <= 0.0 and not g.cat.is_on_floor() and Vector2(c.x - q.x, c.z - q.z).length() < 0.75 and q.y - c.y < 0.85:
			st.n += 1
			st.hoch = 2.2
			st.steh = 0.0
			st.klopf = 2.6
			st.ziel = (st.ziel + 1 + randi() % 4) % orte.size()
			g.audio.play("meow", 0.0, 0.7)
			g.audio.play("clank", 0.0, 0.6)
			g.cam_shake = 0.3
			schlaf = minf(100.0, schlaf + 8.0)
			g.bubble(pv, ["AUA! Mein Zipfel!", "Das Vieh hat KRALLEN!", "Nicht die HOSE! Nicht die HOSE!", "Ich geh ja! ICH GEH JA!"][st.n - 1], 1.8, 1.7)
			_faellt(q)
			ui.toast("Erwischt! [b]%d/4[/b]" % st.n, 1.4)
	peeves_an = false
	var alt := pv
	pv = null
	var tw := alt.create_tween()
	tw.tween_interval(1.0)
	tw.tween_property(alt, "global_position", Vector3(0, 3.0, -20.0), 2.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(alt.queue_free)

var pv: Peeves
func pv_neu() -> void:
	pv = Peeves.new()
	g.lnode(pv)
	pv.global_position = Vector3(0, 1.6, -52.0)
	pv.look_at_target = g.cat

func _faellt(p: Vector3) -> void:
	var n := HdProps.make(["Kessel", "Eimer", "Teetasse"].pick_random(), Vector3.ZERO, randf() * TAU, { "scale": 0.6 })
	g.lnode(n)
	n.global_position = p
	var tw := n.create_tween()
	tw.tween_property(n, "global_position:y", 0.02, 0.42).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(n, "rotation:x", TAU, 0.42)
	tw.tween_callback(func(): g.audio.play("clank", -8.0, 1.1))
	tw.tween_interval(14.0)
	tw.tween_callback(n.queue_free)

# ------------------------------------------------------------- Zurück ins Büro, auf die Decke, Morgen
func _heim() -> void:
	var ui: GameUI = g.ui
	var st := { "da": false }
	var it: Dictionary = g.add_interact({ "pos": Vector3(-0.2, Y0, -65.4), "r": 1.6, "who": "cat", "label": "Auf die Decke legen", "on_done": func(): st.da = true })
	var mk = g.add_marker(Vector3(0, 0, -60.6), 1.8)
	ui.set_objective("Alles still. Geh zurück zu [b]Filch[/b] ins Büro.")
	while not st.da:
		await g.get_tree().process_frame
		_atmen()
		uhr += minf(g.get_process_delta_time(), 0.05)
	g.remove_marker(mk)
	g.remove_interact(it)
	ui.set_objective("")
	g.control_lock = true
	await ui.fade(1.0, 0.6)
	_katze_hin(BETT_MITTE + Vector3(0.42, 0.3, 0.05), -PI / 2)
	g.cine_begin()
	g.cine_shot(Vector3(1.3, Y0 + 1.3, -64.7), Vector3(-0.45, Y0 + 0.65, -66.3), 46.0)
	await ui.show_card("Sechs Uhr", "Der Hahn kräht.", "Filch auch.", 2.0)
	ui.fade(0.0, 0.8)
	g.audio.play("schnurren", -2.0)
	await ui.say([
		["filch", "Uaaah. Geschlafen wie ein STEIN. Und die Nase ist frei!"],
		["filch", "Und du? Liegst hier rum. Die GANZE Nacht, was? Faules Stück."],
		["katze", "…"],
		["filch", "Na ja. War ja auch nichts los. Wenn ICH im Haus bin, trauen die sich nichts."],
		["katze", "Fünfundzwanzig Jahre. Und er hat immer noch keine Ahnung."],
		["erzaehler", "Er krault sie hinter dem linken Ohr. Genau an der richtigen Stelle. Das immerhin weiß er."],
		["norris", "Mrrrr."]])
	await ui.fade(1.0, 0.8)
	g.cine_end()
	g.control_lock = true

static func note(p: int) -> Array:
	return ["O", "Ohnegleichen"] if p >= 90 else (["E", "Erwartungen übertroffen"] if p >= 75 else (["A", "Annehmbar"] if p >= 55 else ["S", "Schoßkatze"]))

func _zeugnis() -> void:
	var ui: GameUI = g.ui
	ui.show_hud(false)
	g.control_lock = true
	for i in its:
		g.remove_interact(i)
	its.clear()
	for k in kinder:
		if is_instance_valid(k.npc):
			k.npc.queue_free()
	var minuten := int(uhr) / 60
	var p := clampi(100 - geweckt * 15 - erwischt * 8 - maxi(0, int((uhr - 480.0) / 15.0)), 0, 100)
	var nt := note(p)
	g.erfolge.gib("katze", true)
	var pd: Dictionary = g._progress()
	var best := maxi(p, int(pd.get("katzennacht", 0)))
	pd["katzennacht"] = best
	g._store_progress(pd)
	if g.dev_mode != "":
		print("DEV: Katzennacht %d Punkte, Note %s, geweckt %d, Snape %d, %d s" % [p, nt[0], geweckt, erwischt, int(uhr)])
	var info := "Schüler ins Bett gestarrt: %d   ·   Dauer: %d:%02d Minuten\nFilch geweckt: %d×   ·   Von Snape hinausgetragen: %d×\n\nNote: [b]%s – %s[/b]\nBeste Nacht bisher: %d von 100" % [geschickt, minuten, int(uhr) % 60, geweckt, erwischt, nt[0], nt[1], best]
	var c: int = await g.choose("Die Nacht der Mrs. Norris: %d von 100" % p, ["Noch eine Nacht", "Hauptmenü"], info, false)
	g.control_lock = true
	if c == 1:
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
