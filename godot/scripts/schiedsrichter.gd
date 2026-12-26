# Nebenjob an Spieltagen: Madam Hooch ist krank, Filch pfeift das Quidditch-Spiel. Auf einem Schulbesen, der von selbst fliegt.
# Steuerung wie zu Fuß: Laufen = fliegen in Blickrichtung, Springen = höher, Schleichen = tiefer, Rennen = schneller, E = pfeifen.
class_name Schiedsrichter
extends RefCounted

const DAUER := 90.0
const NAH := 6.5             # so nah muss man für einen gültigen Pfiff sein
const FOULS := ["zieht am Umhang", "beißt in den Besen", "wirft mit Popcorn", "hat den Ellbogen im Ohr des Gegners", "sitzt auf dem falschen Besen", "beleidigt eine Mutter", "fliegt mit offenen Schnürsenkeln"]
const RUFE := ["FOUL! Und NACHSITZEN!", "Das hab ich GESEHEN!", "Fünf Minuten Kerker!", "FOUL! Einfach so, aus Prinzip!", "Runter vom Besen! Schuhe putzen!"]

var g
var spiel: Quidditch
var p := Vector3.ZERO
var v := Vector3.ZERO
var kipp := 0.0
var foul := {}              # { i, t, was, zeichen }
var gepfiffen := 0
var falsch := 0
var treffer := 0
var zeit := DAUER
var klatscher: Array = []   # { n, v, cd }
var ab := false
var naechst := 2.5

func _init(game, q: Quidditch) -> void:
	g = game
	spiel = q

func laufen() -> void:
	var ui: GameUI = g.ui
	var f: Actor = g.filch
	var zurueck := f.global_position
	g.control_lock = true
	g.no_switch = true
	g.cat_unten = true
	await ui.fade(1.0, 0.4)
	if g.active != f:
		g.switch_actor(f)
	await ui.show_card("Quidditch", "Der Unparteiische", "Madam Hooch hat Halsweh. Der Besen fliegt von allein. Das ist das Schlimmste daran.", 3.2)
	var lampe: int = f.lantern_mode
	f.set_lantern_mode(2)
	f.set_physics_process(false)
	p = Quidditch.M + Vector3(-22, -4, 0)
	f.rig.sit = 1.0
	f.rig.seat_h = 0.45
	f.velocity = Vector3.ZERO
	var besen := HdProps.make("Besen", Vector3(0, 0.80, -0.75), 0.0)
	besen.rotation.x = PI / 2
	f.model.add_child(besen)
	g.cam_yaw = -PI / 2
	g.cam_pitch = -0.2
	var dist: float = g.cam_dist
	g.cam_dist = 5.4
	for i in 2:
		_klatscher_bauen(i)
	_setzen(0.016)
	g.update_camera(1.0)
	ui.fade(0.0, 0.6)
	ui.tip("Fliegen: [b]Laufen[/b] in Blickrichtung, [b]Springen[/b] höher, [b]Schleichen[/b] tiefer, [b]Rennen[/b] schneller. Zum [b]Foul[/b] hinfliegen und mit [b]%s[/b] pfeifen. Klatschern ausweichen!" % g.settings.key_label(g.settings.key_of("interact")), 9.0)
	while zeit > 0.0 and not ab and is_instance_valid(spiel) and not g.downed:
		var dt: float = minf(g.get_process_delta_time(), 0.05)
		if g.state == "play":
			zeit -= dt
			_fliegen(dt)
			_klatscher(dt)
			if foul.is_empty():
				naechst -= dt
				if naechst <= 0.0:
					_foul_start()
			else:
				_foul(dt)
			if Input.is_action_just_pressed("interact"):
				_pfiff()
			if Input.is_action_just_pressed("skip"):
				ab = true
			var wo := ""
			if not foul.is_empty():
				var n: Node3D = spiel.reiter[foul.i].n
				wo = "\n[b]FOUL![/b] Jemand %s (%d m, noch %d s)" % [foul.was, int(n.global_position.distance_to(p)), ceili(foul.t)]
			ui.set_objective("Schiedsrichter: noch [b]%d s[/b]\nGepfiffen: [b]%d[/b]%s" % [ceili(zeit), gepfiffen, wo])
		await g.get_tree().process_frame
	# ---- Abpfiff
	ui.set_objective("")
	_foul_ende()
	await ui.fade(1.0, 0.5)
	for k in klatscher:
		k.n.queue_free()
	besen.queue_free()
	f.rig.sit = 0.0
	f.rig.seat_h = -1.0
	f.model.position.y = 0.0
	f.model.rotation = Vector3(0, f.yaw, 0)
	f.set_physics_process(true)
	f.set_lantern_mode(lampe)
	g.cam_dist = dist
	g.place_actor(f, zurueck, PI / 2)
	g.cat_unten = false
	g.place_actor(g.cat, zurueck + Vector3(0, 0, 1.2), PI / 2)
	g.set_camera_behind(f)
	g.update_camera(1.0)
	g.no_switch = false
	ui.fade(0.0, 0.5)
	g.control_lock = false
	if g.downed or ab:
		return
	var lohn := mini(gepfiffen, 15)
	var alt: int = int(g.ruf.wege.get("schiri_best", 0))
	if gepfiffen > alt:
		g.ruf.wege["schiri_best"] = gepfiffen
	await g.say([["erzaehler", "Endstand %d : %d. %d Fouls, %d Pfiffe ohne Grund, %d Klatscher im Gesicht." % [spiel.stand[0] if is_instance_valid(spiel) else 0, spiel.stand[1] if is_instance_valid(spiel) else 0, gepfiffen, falsch, treffer]],
		["filch", "Nie wieder. … Wann ist das nächste Spiel?" if gepfiffen >= 5 else "Nie wieder."], ["norris", "Mrau."]])
	if lohn > 0:
		g.add_sickel(lohn, "Schiedsrichter-Lohn")
	if gepfiffen >= 5:
		g.add_ansehen(3.0, "Das strengste Spiel seit 1473")
	if gepfiffen >= 8:
		g.erfolge.gib("schiri", true)
	if gepfiffen > alt and alt > 0:
		ui.toast("Neuer Rekord: %d Fouls!" % gepfiffen, 2.4)

func _fliegen(dt: float) -> void:
	var ein := Input.get_vector("move_l", "move_r", "move_b", "move_f")
	var hoch := Input.get_action_strength("jump") - Input.get_action_strength("sneak")
	if g.dev_mode != "" and OS.get_environment("SELBST") == "" and not foul.is_empty():
		# Testflug: zum Foul fliegen und pfeifen
		var d: Vector3 = spiel.reiter[foul.i].n.global_position - p
		g.cam_yaw = atan2(-d.x, -d.z)
		g.cam_pitch = clampf(asin(clampf(d.normalized().y, -1.0, 1.0)), -1.1, 0.4)
		ein = Vector2(0, 1)
		hoch = signf(d.y) * 0.5
		if d.length() < NAH - 1.0:
			_pfiff()
	var b := Basis.from_euler(Vector3(clampf(g.cam_pitch + 0.15, -0.9, 0.6), g.cam_yaw, 0))
	var soll := (b * Vector3(ein.x * 0.7, 0, -ein.y) + Vector3(0, hoch * 0.7, 0)) * (14.0 if Input.is_action_pressed("run") or g.dev_mode != "" else 9.5)
	soll.y += 0.5 * sin(Time.get_ticks_msec() * 0.0017)          # der Besen hat eigene Ideen
	v = v.lerp(soll, 1.0 - exp(-2.2 * dt))
	p += v * dt
	var m := Quidditch.M
	p.x = clampf(p.x, m.x - 44.0, m.x + 44.0)
	p.z = clampf(p.z, m.z - 26.0, m.z + 26.0)
	p.y = clampf(p.y, Grounds.Y + 1.2, Grounds.Y + 22.0)
	_setzen(dt)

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
	f.model.rotation = Vector3(clampf(-v.y * 0.035, -0.35, 0.35), f.yaw, -kipp)

func _foul_start() -> void:
	var i: int = randi() % spiel.reiter.size()
	var z := Label3D.new()
	z.text = "FOUL"
	z.font = load("res://fonts/Caladea-Bold.ttf")
	z.font_size = 96
	z.pixel_size = 0.011
	z.fixed_size = false
	z.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	z.no_depth_test = true
	z.modulate = Color(1.0, 0.32, 0.2)
	z.outline_size = 24
	z.position = Vector3(0, 1.7, 0)
	(spiel.reiter[i].n as Node3D).add_child(z)
	foul = { "i": i, "t": 9.0, "was": FOULS.pick_random(), "zeichen": z }
	g.audio.play("alert", -8.0, 1.5)

func _foul(dt: float) -> void:
	foul.t -= dt
	(foul.zeichen as Label3D).pixel_size = 0.011 * (1.0 + 0.12 * sin(foul.t * 9.0)) * clampf((spiel.reiter[foul.i].n as Node3D).global_position.distance_to(p) / 14.0, 0.7, 3.0)
	if foul.t <= 0.0:
		g.bubble(g.filch, ["Zu spät!", "Ich hab geblinzelt!", "Weiterspielen! Leider!"].pick_random(), 1.6, 2.0)
		_foul_ende()

func _foul_ende() -> void:
	if not foul.is_empty() and is_instance_valid(foul.zeichen):
		foul.zeichen.queue_free()
	foul = {}
	naechst = randf_range(1.5, 3.5)

func _pfiff() -> void:
	g.audio.play("alert", -3.0, 2.1)
	if not foul.is_empty() and (spiel.reiter[foul.i].n as Node3D).global_position.distance_to(p) < NAH:
		gepfiffen += 1
		g.audio.play("success", -8.0, 1.2)
		g.bubble(g.filch, RUFE.pick_random(), 1.8, 2.0)
		spiel.reiter[foul.i].z = Quidditch.M + Vector3(randf_range(-8, 8), -7.0, randf_range(-6, 6))
		_foul_ende()
	elif g.dev_mode == "":
		falsch += 1
		g.bubble(g.filch, ["Verpfiffen.", "Nur zur Übung!", "Prophylaktisch!"].pick_random(), 1.4, 2.0)

func _klatscher_bauen(i: int) -> void:
	var n := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.22
	s.height = 0.44
	n.mesh = s
	n.material_override = HdProps.material("Eisen")
	g.lnode(n)
	n.global_position = Quidditch.M + Vector3(20 - i * 12, 3, (i * 2 - 1) * 12)
	klatscher.append({ "n": n, "v": Vector3.ZERO, "cd": 4.0 + i * 3.0 })

func _klatscher(dt: float) -> void:
	for i in klatscher.size():
		var k: Dictionary = klatscher[i]
		var n: Node3D = k.n
		k.cd -= dt
		var ziel := p + Vector3(0, 0.4, 0)
		if k.cd > 0.0:               # kreist herum und holt Schwung
			ziel = Quidditch.M + Vector3(sin(zeit * 0.7 + i * 3.0) * 24.0, 3.0 + 3.0 * sin(zeit + i), cos(zeit * 0.6 + i * 2.0) * 14.0)
		var d := ziel - n.global_position
		k.v = (k.v as Vector3).lerp(d.normalized() * (10.5 if k.cd <= 0.0 else 8.0), 1.0 - exp(-1.5 * dt))
		n.global_position += k.v * dt
		if k.cd <= -7.0:             # verliert die Lust
			k.cd = randf_range(4.0, 7.0)
		elif k.cd <= 0.0 and d.length() < 0.85:
			k.cd = randf_range(5.0, 8.0)
			treffer += 1
			v += (k.v as Vector3).normalized() * 9.0
			k.v = -k.v * 0.6
			g.audio.play("clank", -2.0, 0.6)
			g.hurt(6.0, "Klatscher")
			g.cam_shake = 0.4
			g.bubble(g.filch, ["AUA! Mein ZAHN!", "Wer war das?! WER WAR DAS?!", "Der hatte MEIN Gesicht im Auge!"].pick_random(), 1.6, 2.0)
