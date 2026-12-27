# Seifenkistenrennen (Bonusspiel, Mai 1995): Das Dach des Nordturms leckt, Dumbledore sammelt Geld. Sechs Kisten, 1366 m bergab nach Hogsmeade.
#   Lenken A/D, W macht sich klein (schneller), S bremst, Umschalt driftet (danach gibt es Schub), Leertaste hüpft, E benutzt das Fundstück.
#   Vorher in der Werkstatt Räder und Beiwerk wählen. Großes Rennen oder Zeitfahren.
class_name Seifenkisten
extends Chapter2

const G := 9.81
const DINGE := {
	"lauge": ["Seifenlauge", "auskippen"], "rakete": ["Filibuster-Rakete", "zünden"], "buerste": ["Klobürste", "werfen"], "deckel": ["Mülltonnendeckel", "hochhalten"],
	"heuler": ["Heuler", "aufmachen"], "katze": ["Mrs. Norris", "bitten"] }
# [Schlüssel, Name, Figur, Kiste, Rad, Radgröße, Sitz (y, z), Tempo, Farbe]
const FAHRER := [
	["filch", "Argus Filch", "", "Kiste_Filch", "Rad_Holz", 0.27, Vector2(0.47, -0.42), 1.0, Color(0.85, 0.70, 0.35)],
	["fred", "Fred und George", "fred", "Kiste_Wanne", "Rad_Klein", 0.19, Vector2(0.50, -0.28), 1.0, Color(0.95, 0.42, 0.16)],
	["draco", "Draco Malfoy", "g_draco", "Kiste_Silber", "Rad_Scheibe", 0.27, Vector2(0.57, -0.42), 1.018, Color(0.80, 0.84, 0.88)],
	["mcgonagall", "Minerva McGonagall", "g_mcgonagall", "Kiste_Sessel", "Rad_Draht", 0.27, Vector2(0.66, -0.28), 1.012, Color(0.20, 0.62, 0.32)],
	["hagrid", "Rubeus Hagrid", "g_hagrid", "Kiste_Fass", "Rad_Holz", 0.27, Vector2(0.77, -0.30), 0.99, Color(0.60, 0.40, 0.24)],
	["luna", "Luna Lovegood", "g_luna", "Kiste_Stiefel", "Rad_Holz", 0.27, Vector2(0.62, -0.42), 0.982, Color(0.62, 0.72, 1.0)],
]
const SPRUCH := {
	"fred": ["Quietscheentchen klar zum Entern!", "Wir haben Seife IM TANK!", "Nicht drängeln, Filch, wir baden gerade!"],
	"draco": ["Mein Vater hat die Kiste BEZAHLT!", "Weg da, Squib!", "Das ist echtes SILBER! Nicht anfassen!"],
	"mcgonagall": ["Ich bin die STELLVERTRETENDE Schulleiterin, und ich habe VORFAHRT!", "Fünf Punkte für mich!", "Der Tee! VORSICHT, DER TEE!"],
	"hagrid": ["Ich glaub, ich hab was überfahr’n! … Ach, war nur ’n Fels.", "WO IS’ DIE BREMSE?!", "Ich hab gar keine Bremse!"],
	"luna": ["Oh. Ein Baum. Hallo, Baum.", "Der Stiefel möchte nach links.", "Fahren wir gerade ein Rennen?"] }
const GETROFFEN := ["AU! Wer war das?! WER WAR DAS?!", "MEINE HÜFTE! Die war fast neu!", "Das gibt NACHSITZEN! Für die BÜRSTE!"]

class Kiste:
	extends RefCounted
	var i := 0
	var wer := ""
	var name := ""
	var n: Node3D                  # Kiste auf der Straße
	var leib: Node3D               # neigt sich
	var raeder: Array = []
	var leute: Array = []          # [Figur oder Actor, Sitz]
	var rad := 0.27
	var gr := 1.0
	var p := Vector3.ZERO
	var s := 0.0
	var d := 0.0
	var v := 0.0
	var yaw := 0.0
	var quer := 0.0
	var vy := 0.0
	var luft := false
	var lenk := 0.0
	var rolle := 0.0
	var kipp := 0.0
	var spin := 0.0                # trudelt noch so lange
	var spin_w := 0.0
	var schub := 0.0
	var schild := 0.0
	var lahm := 0.0
	var ding := ""
	var ding_t := 0.0
	var drift := 0.0
	var tempo := 1.0
	var griff := 1.0
	var linie := 0.0               # Computer: Vorliebe für eine Seite
	var plan := 0.0                # Computer: angesteuerter Seitenabstand
	var stoss := 0.0
	var fertig := -1.0
	var platz := 1
	var schild_n: Node3D
	var funken: GPUParticles3D
	var spruch := 0.0
	var verirrt := 0.0             # so lange schon neben der Straße oder verkehrt herum

var a: Abfahrt
var k: Array = []                  # alle Kisten, 0 = Filch
var ich: Kiste
var zeit := 0.0
var rennt := false
var pfuetzen: Array = []           # { n, s, d, von, t }
var geschosse: Array = []          # { n, s, d, v, von, ziel }
var art := "rennen"                # oder "zeit"
var raeder := 0
var beiwerk := 0
var treffer := 0
var kratzer := 0
var sprueenge := 0
var leiste: Control
var ding_lbl: RichTextLabel
var ding_p: PanelContainer
var schnell := false
var nur := ""
var auto := false                  # Test: der Computer lenkt auch Filch
var roll_ton: AudioStreamPlayer
var wind_ton: AudioStreamPlayer
var _fass := 0.0
var figuren: Array = []
var _cy := 0.0
var _maus := 0.0

func run(_start := 0) -> void:
	a = g.abfahrt
	g.ui.set_bonus("urlaub")
	roll_ton = _schleife("res://audio/gleis.wav", -30.0)
	wind_ton = _schleife("res://audio/wind.wav", -30.0)
	g.level_root.tree_exiting.connect(func():
		if is_instance_valid(leiste):
			leiste.queue_free()
		if is_instance_valid(ding_p):
			ding_p.queue_free())
	await g.make_portraits([["luna", "res://models/g_luna.glb", 0.09, 0.23]])
	g.no_switch = true
	g.cat_pinned = true
	g.filch.set_lantern_mode(2)
	_aufstellen()
	_publikum()
	await _vorspann()
	while true:
		await _runde()

func _schleife(datei: String, db: float) -> AudioStreamPlayer:
	var t := AudioStreamPlayer.new()
	t.stream = load(datei)
	t.bus = "Effekte"
	t.volume_db = db
	t.finished.connect(t.play)
	g.lnode(t)
	t.play()
	return t

func _sag(zeilen: Array) -> void:
	await g.ui.say(zeilen if not schnell else [zeilen[0]])

# ---------------------------------------------------------------- Aufbau
func _aufstellen() -> void:
	for i in FAHRER.size():
		var f: Array = FAHRER[i]
		var q := Kiste.new()
		q.i = i
		q.wer = f[0]
		q.name = f[1]
		q.rad = f[5]
		q.tempo = f[7]
		q.gr = 1.32 if q.wer == "hagrid" else 1.0
		q.n = Node3D.new()
		g.lnode(q.n)
		q.leib = Node3D.new()
		q.leib.scale = Vector3.ONE * q.gr
		q.n.add_child(q.leib)
		q.leib.add_child(HdProps.make(f[3], Vector3(0, q.rad - 0.27, 0), 0.0))
		_raeder(q, f[4])
		q.schild_n = HdProps.make("Tonnendeckel", Vector3(0, 0.9, -1.25), 0.0)
		q.schild_n.rotation.x = -PI / 2.0
		q.schild_n.visible = false
		q.leib.add_child(q.schild_n)
		q.funken = _funken()
		q.funken.position = Vector3(0, 0.2, -1.0)
		q.n.add_child(q.funken)
		if i == 0:
			ich = q
			q.leute.append([g.filch, Vector3(0, 0, f[6].y), f[6].x])
		else:
			for w in ([["fred", 0.36], ["george", -0.40]] if q.wer == "fred" else [[f[2], f[6].y]]):
				var np: Npc = npc(w[0], a.ort(a.start, 0.0), 0.0, "teacher" if q.wer in ["hagrid", "mcgonagall"] else "student")
				np.set_solid(false)
				np.geist = true
				np.set_process(false)
				np.set_map(q.name, true)
				q.leute.append([np, Vector3(0, 0, w[1]), f[6].x])
		for l in q.leute:
			var rig = l[0].rig
			rig.sit = 1.0
			rig.seat_h = l[2] * q.gr
			if rig.body:
				rig.body.sitz_vor = 0.74 if q.wer != "mcgonagall" else 0.52
				rig.body.sitz_hoch = 0.36 * q.gr if q.wer != "mcgonagall" else 0.38
		k.append(q)
	g.filch.set_physics_process(false)
	g.cat.set_physics_process(false)

func _raeder(q: Kiste, sorte: String) -> void:
	for r in q.raeder:
		r[0].queue_free()
	q.raeder.clear()
	for e in [[0.60, 0.74], [-0.60, 0.74], [0.60, -0.66], [-0.60, -0.66]]:
		var dreh := Node3D.new()                 # lenkt, darin rollt das Rad
		dreh.position = Vector3(e[0] * (1.0 if q.wer != "hagrid" else 1.12), q.rad, e[1])
		var r := HdProps.make(sorte, Vector3.ZERO, 0.0)
		if e[0] < 0.0:
			r.rotation.y = PI
		var ro := Node3D.new()
		dreh.add_child(ro)
		ro.add_child(r)
		q.leib.get_parent().add_child(dreh)
		dreh.scale = Vector3.ONE * q.gr
		dreh.position *= q.gr
		q.raeder.append([dreh, ro, e[1] > 0.0])

func _funken() -> GPUParticles3D:
	var pa := GPUParticles3D.new()
	pa.amount = 46
	pa.lifetime = 0.5
	pa.local_coords = false
	pa.emitting = false
	var m := ParticleProcessMaterial.new()
	m.direction = Vector3(0, 0.5, -1)
	m.spread = 26.0
	m.initial_velocity_min = 3.0
	m.initial_velocity_max = 7.0
	m.gravity = Vector3(0, -7, 0)
	m.scale_min = 0.4
	m.scale_max = 1.2
	var gr_ := Gradient.new()
	gr_.colors = PackedColorArray([Color(1.0, 0.85, 0.4), Color(1.0, 0.35, 0.08), Color(0.4, 0.1, 0.05, 0.0)])
	gr_.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	var gt := GradientTexture1D.new()
	gt.gradient = gr_
	m.color_ramp = gt
	pa.process_material = m
	var q := QuadMesh.new()
	q.size = Vector2(0.10, 0.10)
	var sm := StandardMaterial3D.new()
	var rg := Gradient.new()
	rg.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.35), Color(1, 1, 1, 0)])
	rg.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	var rt := GradientTexture2D.new()
	rt.gradient = rg
	rt.width = 32
	rt.height = 32
	rt.fill = GradientTexture2D.FILL_RADIAL
	rt.fill_from = Vector2(0.5, 0.5)
	rt.fill_to = Vector2(0.5, 0.0)
	sm.albedo_texture = rt
	sm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.vertex_color_use_as_albedo = true
	sm.albedo_color = Color(2.2, 2.0, 1.6)
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	q.material = sm
	pa.draw_pass_1 = q
	return pa

func _publikum() -> void:
	var wer := ["g_dumbledore", "kid1", "kid2", "s1", "s3", "g_hermine", "g_ron", "g_harry", "s5", "g_neville", "g_ginny", "s6"]
	for i in wer.size():
		var oben := i < 6
		var s: float = (a.start + 4.0 + (i % 6) * 1.6) if oben else (a.ziel - 4.0 + (i % 6) * 2.0)
		var d: float = (6.3 if i % 2 == 0 else -6.3)
		var p := a.ort(s, d)
		var n: Npc = npc(wer[i], p, a.richtung(s) + (PI / 2.0 if d < 0.0 else -PI / 2.0), "teacher" if i == 0 else "student")
		n.base_yaw = n.yaw
		n.set_solid(false)
		figuren.append(n)
	figuren[0].global_position = a.ort(a.start + 8.0, 4.4)

# Startaufstellung: zwei nebeneinander, Filch hinten rechts
func _start_ordnung() -> void:
	var pl := [5, 3, 0, 1, 4, 2]
	for q in k:
		q.leib.visible = true
		for w in q.raeder:
			w[0].visible = true
		var j: int = pl[q.i]
		if art == "zeit":
			j = 0
		q.s = a.start - 2.6 - j * 2.7
		q.d = (1.7 if j % 2 == 0 else -1.7) if art == "rennen" else 0.0
		q.v = 0.0; q.quer = 0.0; q.vy = 0.0; q.luft = false; q.spin = 0.0; q.spin_w = 0.0; q.schub = 0.0; q.schild = 0.0; q.lahm = 0.0; q.ding = ""; q.fertig = -1.0; q.kipp = 0.0; q.lenk = 0.0; q.drift = 0.0; q.stoss = 0.0; q.verirrt = 0.0
		q.p = a.ort(q.s, q.d)
		q.yaw = a.richtung(q.s)
		q.linie = [0.0, 1.1, -0.9, 0.3, -1.4, 1.7][q.i]
		q.plan = q.d
		q.spruch = 6.0 + q.i * 5.0
		q.n.visible = art == "rennen" or q == ich
		for l in q.leute:
			if l[0] is Npc:
				l[0].visible = q.n.visible
		q.platz = q.i + 1
		_zeigen(q, 0.0)

# ---------------------------------------------------------------- Ablauf
func _vorspann() -> void:
	var ui: GameUI = g.ui
	art = "rennen"
	_start_ordnung()
	g.control_lock = true
	ui.show_hud(false)
	var S0 := float(a.start)
	g.cine_begin()
	g.cine_shot(a.ort(S0 + 16.0, 2.6) + Vector3.UP * 1.7, a.ort(S0 - 3.0, 0.0) + Vector3.UP * 1.3, 58.0)
	ui.fade(0.0, 0.6)
	ui.show_card("Mai 1995", "Seifenkistenrennen", "Vom Schlosstor nach Hogsmeade. Bergab. Hauptsächlich.", 4.0)
	if not schnell:
		await g.get_tree().create_timer(3.2).timeout
	var du: Npc = figuren[0]
	g.cine_shot(a.ort(S0 + 4.6, 1.4) + Vector3.UP * 1.75, du.global_position + Vector3.UP * 1.72, 40.0)
	await _sag([["dumbledore", "Liebe Freunde! Das Dach des Nordturms leckt. Früher hätten wir Kuchen verkauft."], ["dumbledore", "Aber beim letzten Kuchenbasar gab es Verletzte. Darum: ein Rennen!"]])
	g.cine_shot(ich.p + _v(ich.yaw) * 2.6 + Vector3(0.9, 1.5, 0), ich.p + Vector3.UP * 1.15, 44.0)
	await _sag([["filch", "Hundertmal hab ich gesagt: Das Dach leckt. Keiner hört zu. Aber kaum hat’s RÄDER …"], ["filch", "Meine Kiste ist aus Seifenkisten. Aus ECHTEN. Zitrone."]])
	var fr: Kiste = k[1]
	g.cine_shot(fr.p + _v(fr.yaw) * 3.0 + Vector3(-1.1, 1.7, 0), fr.p + Vector3.UP * 1.0, 46.0)
	await _sag([["fred", "Zauberei ist verboten, hat er gesagt."], ["george", "Von Sprengstoff hat er nichts gesagt."]])
	var dr: Kiste = k[2]
	g.cine_shot(dr.p + _v(dr.yaw) * 2.8 + Vector3(1.2, 1.4, 0), dr.p + Vector3.UP * 0.95, 44.0)
	await _sag([["draco", "Mein Vater hat ein ganzes Entwicklungsteam bezahlt. Und die Straße hätte er auch fast gekauft."]])
	var mc: Kiste = k[3]
	g.cine_shot(mc.p + _v(mc.yaw) * 2.7 + Vector3(-1.0, 1.6, 0), mc.p + Vector3.UP * 1.25, 42.0)
	await _sag([["mcgonagall", "Ich fahre nur mit, um die Sicherheit zu überwachen."], ["mcgonagall", "Aus NÄCHSTER Nähe. Von GANZ VORN."]])
	var lu: Kiste = k[5]
	g.cine_shot(lu.p + _v(lu.yaw) * 3.1 + Vector3(1.0, 1.7, 0), lu.p + Vector3.UP * 1.1, 44.0)
	await _sag([["luna", "Der Stiefel gehörte einem Riesen. Er hat ihn mir geliehen. Er hüpft jetzt."]])
	g.cine_end()

func _v(y: float) -> Vector3:
	return Vector3(sin(y), 0, cos(y))

func _runde() -> void:
	var ui: GameUI = g.ui
	var pd: Dictionary = g._progress()
	g.control_lock = true
	_start_ordnung()
	g.cam_dist = 5.4
	_kamera_hinter()
	ui.fade(0.0, 0.3)
	var bz := float(pd.get("seifenkiste_zeit", 0.0))
	var c: int = await g.choose("Seifenkistenrennen", ["Großes Rennen", "Nachtrennen: nur Fackeln, und Fred hat eine ausgepustet", "Zeitfahren (allein gegen die Uhr)", "Hauptmenü"], ("Bestzeit: [b]%s[/b]\n" % _uhr(bz) if bz > 0.0 else "") + "[b]A/D[/b] lenken · [b]W[/b] kleinmachen (schneller) · [b]S[/b] bremsen\n[b]%s halten[/b] driften, danach gibt es Schub · [b]%s[/b] hüpfen · [b]%s[/b] Fundstück benutzen" % [_taste("run"), _taste("jump"), _taste("interact")], false)
	if c == 3:
		g.control_lock = true
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
		return
	art = "zeit" if c == 2 else "rennen"
	_nacht(c == 1)
	raeder = maxi(0, await g.choose("Werkstatt: Räder", ["Karrenräder: von allem etwas", "Drahträder: schneller, aber sie rutschen", "Silberscheiben (von Draco „gefunden“): kleben am Boden, etwas langsamer"], "Filch hat drei Sätze Räder. Einer davon gehört sogar ihm.", false))
	beiwerk = maxi(0, await g.choose("Werkstatt: Beiwerk", ["Mrs. Norris fährt mit: Fundstücke sind besser", "Ein Fass Seifenlauge: füllt sich von selbst nach", "Nachttopf als Helm: Filch trudelt nur halb so lange"], "Für mehr ist kein Platz. Filch hat gemessen.", false))
	_start_ordnung()
	_raeder(ich, ["Rad_Holz", "Rad_Draht", "Rad_Scheibe"][raeder])
	ich.tempo = [1.0, 1.035, 0.975][raeder]
	ich.griff = [1.0, 0.84, 1.22][raeder]
	g.cat.visible = beiwerk == 0
	_topf(beiwerk == 2)
	zeit = 0.0; treffer = 0; kratzer = 0; sprueenge = 0; _fass = 6.0
	for q in a.kisten:
		q.weg = 0.0
	_abraeumen()
	_zeigen(ich, 0.0)
	_anzeige()
	ui.show_hud(true)
	await _countdown()
	await _fahren()
	await _ende()

var _dunkel := false
var _licht: SpotLight3D
func _nacht(an: bool) -> void:
	if an == _dunkel:
		return
	_dunkel = an
	a.nacht(an)
	g._set_sky("night" if an else "rennen")
	if _licht == null:                       # Kutschlampen an Filchs Kiste
		_licht = SpotLight3D.new()
		_licht.light_color = Color(1.0, 0.80, 0.50)
		_licht.light_energy = 9.0
		_licht.spot_range = 34.0
		_licht.spot_angle = 34.0
		ich.leib.add_child(_licht)
		_licht.position = Vector3(0, 0.75, 1.15)
		_licht.rotation = Vector3(-0.10, PI, 0)
	_licht.visible = an

func _taste(x: String) -> String:
	return g.settings.name_von(x)

func _uhr(t: float) -> String:
	return "%d:%04.1f" % [int(t) / 60, fmod(t, 60.0)]

var _hut: Node3D
func _topf(an: bool) -> void:
	if _hut == null:
		_hut = HdProps.make("Nachttopf", Vector3.ZERO, 0.0, { "size": Vector3(0.30, 0.19, 0.30) })
		var ba := BoneAttachment3D.new()
		var sk := g.filch.model.find_child("Skeleton3D", true, false) as Skeleton3D
		if sk == null:
			return
		ba.bone_name = "head"
		sk.add_child(ba)
		ba.add_child(_hut)
		_hut.global_basis = Basis(Vector3.RIGHT, PI) * Basis.from_scale(_hut.scale)
		_hut.position = _hut.position + Vector3(0, 0.30, 0.0)
	_hut.visible = an

func _abraeumen() -> void:
	for q in pfuetzen + geschosse:
		q.n.queue_free()
	pfuetzen.clear()
	geschosse.clear()

func _countdown() -> void:
	rennt = false
	var du: Npc = figuren[0]
	for z in ["Drei", "Zwei", "Eins"]:
		g.ui.show_card("", z, "", 0.8)
		g.audio.play("click", -2.0, 0.9)
		for i in (24 if not schnell else 2):
			await _bild()
			_kamera(0.03)
	du.say_bubble("LOS!", 2.0)
	g.ui.show_card("", "LOS!", "", 0.7)
	g.audio.play("pfiff", -3.0, 1.3)
	rennt = true
	for q in k:
		q.v = 2.5
	if Input.is_action_pressed("move_f") or auto:             # wer schon anschiebt, kommt besser weg
		ich.schub = 0.8

func _bild() -> float:
	await g.get_tree().process_frame
	if g.state != "play" or g.get_tree().paused or not is_instance_valid(a.root):
		return 0.0
	return minf(g.get_process_delta_time(), 0.05)

func _fahren() -> void:
	var warte := 0.0
	while true:
		var dt := await _bild()
		if dt <= 0.0:
			continue
		zeit += dt
		_schritt(dt)
		if ich.fertig >= 0.0:
			warte += dt
			if warte > 3.4 or schnell:
				break
		if zeit > 300.0:
			ich.fertig = zeit
			break

func _schritt(dt: float) -> void:
	a._dreh(dt, g.t)
	_dinge(dt)
	for q in k:
		if q.n.visible:
			if q == ich and not auto and q.fertig < 0.0:
				_steuern(q, dt)
			else:
				_computer(q, dt)
			_bewegen(q, dt)
	_rempeln()
	_rang()
	for q in k:
		if q.n.visible:
			_zeigen(q, dt)
	_kamera(dt)
	_hud(dt)
	_ton()

# ---------------------------------------------------------------- Fahren
var _gas := 0.0
var _bremse := 0.0
func _steuern(q: Kiste, dt: float) -> void:
	var l := Input.get_action_strength("move_l") - Input.get_action_strength("move_r")
	_gas = Input.get_action_strength("move_f")
	_bremse = Input.get_action_strength("move_b")
	var dr := Input.is_action_pressed("run") and absf(l) > 0.2 and q.v > 7.0 and not q.luft
	q.lenk = lerpf(q.lenk, l, 1.0 - exp(-7.5 * dt))
	if dr:
		q.drift = minf(q.drift + dt, 2.0)
	elif q.drift > 0.0:
		if q.drift > 0.55 and q.spin <= 0.0:
			q.schub = maxf(q.schub, 0.35 + 0.45 * q.drift)
			g.audio.play("zischen", -8.0, 1.2)
		q.drift = 0.0
	if Input.is_action_just_pressed("jump") and not q.luft and q.spin <= 0.0:
		q.vy = 4.2
		q.luft = true
		g.audio.play("quietsch", -12.0, 1.4)
	if Input.is_action_just_pressed("interact") and q.ding != "":
		_benutzen(q)

func _computer(q: Kiste, dt: float) -> void:
	var i := clampi(int(q.s), 0, a.N - 1)
	var vor := clampi(int(q.s + 10.0 + q.v * 0.8), 0, a.N - 1)
	var w: float = a.W[i]
	# Ideallinie: innen durch die Kurve, sonst die Lieblingsseite; Pfützen und langsamere Kisten umfahren, Fundkisten ansteuern
	var soll: float = clampf(a.K[vor] * 130.0, -1.0, 1.0) * (w - 2.2) + q.linie * (1.0 - minf(1.0, absf(a.K[vor]) * 70.0))
	if q.ding == "":
		for x in a.kisten:
			if x.weg <= 0.0 and x.s > q.s and x.s < q.s + 30.0 and absf(x.d - soll) < 2.0:
				soll = x.d
				break
	for x in pfuetzen:
		if x.s > q.s and x.s < q.s + 16.0 + q.i and absf(x.d - soll) < 1.7 and (q.i + int(x.t * 0.0)) % 3 != 0:
			soll = x.d + (2.4 if x.d < 0.0 else -2.4)
	for x in k:
		if x != q and x.n.visible and x.s > q.s and x.s < q.s + 5.0 and absf(x.d - soll) < 1.5 and q.v > x.v:
			soll = x.d + (2.0 if x.d < 0.0 else -2.0)
	soll = clampf(soll, -w + 1.2, w - 1.2)
	q.plan = move_toward(q.plan, soll, dt * 3.2)
	var ziel := a.ort(q.s + 6.0 + q.v * 0.42, q.plan)
	var wy := wrapf(atan2(ziel.x - q.p.x, ziel.z - q.p.z) - q.yaw, -PI, PI)
	q.lenk = lerpf(q.lenk, clampf(wy * 2.6, -1.0, 1.0), 1.0 - exp(-10.0 * dt))
	q.drift = 0.3 if absf(wy) > 0.32 and q.v > 9.0 else 0.0
	if q == ich:
		_gas = 1.0
		_bremse = 0.0
	if q.fertig < 0.0 and q.ding != "":
		q.ding_t -= dt
		if q.ding_t <= 0.0:
			_benutzen(q)
	# Sprüche in Filchs Nähe
	q.spruch -= dt
	if q != ich and q.spruch <= 0.0 and rennt and absf(q.s - ich.s) < 11.0 and SPRUCH.has(q.wer):
		q.spruch = 17.0
		var li: Array = SPRUCH[q.wer]
		g.ui.subtitle(q.name, li[randi() % li.size()], 2.8)

func _bewegen(q: Kiste, dt: float) -> void:
	var i := clampi(int(q.s), 0, a.N - 2)
	var ab := absf(q.d)
	var neben := ab > a.W[i] + 0.5 and not q.luft
	var vorn := _v(q.yaw)
	var y1 := a.boden(q.p.x + vorn.x * 0.8, q.p.z + vorn.z * 0.8, q.s)
	var y0 := a.boden(q.p.x - vorn.x * 0.8, q.p.z - vorn.z * 0.8, q.s)
	var steig := (y1 - y0) / 1.6
	q.schub = maxf(0.0, q.schub - dt)
	q.schild = maxf(0.0, q.schild - dt)
	q.lahm = maxf(0.0, q.lahm - dt)
	q.stoss = maxf(0.0, q.stoss - dt)
	# Tempo: Hangabtrieb gegen Luftwiderstand
	var gas := _gas if q == ich else 1.0
	var br := _bremse if q == ich else 0.0
	if q.fertig >= 0.0:
		gas = 0.0
		br = 0.55
	var cw := 0.00205 * (0.86 if gas > 0.3 else 1.0) / (q.tempo * q.tempo)
	if not q.luft:
		var b := -G * clampf(steig, -0.4, 0.4) * 1.25 - 0.16
		if q.v < 7.0 and gas > 0.1 and q.fertig < 0.0:
			b += 4.2                                          # mit den Füßen anschieben
		b -= cw * q.v * absf(q.v)
		b -= br * 9.0 if q.v > 0.2 else (-br * 3.0 if q.v > -2.0 and q.fertig < 0.0 else 0.0) * -1.0
		if neben and q.v > 6.0:
			b -= 5.5
		if q.schub > 0.0:
			b += 10.0
		if q.lahm > 0.0 and q.v > 9.0:
			b -= 7.0
		if q.spin > 0.0:
			b -= 6.0 if q.v > 4.0 else 0.0
		if q != ich and art == "rennen" and q.fertig < 0.0:                   # Gummiband: das Feld bleibt beisammen
			b += clampf((ich.s - q.s) * 0.018, -0.75, 1.1) + (g.schwer(0.58, 1.22) - 1.0)
		q.v = maxf(q.v + b * dt, -2.0)
		if q.fertig >= 0.0:
			q.v = maxf(q.v, 0.0)
	# Lenken
	if q.spin > 0.0:
		q.spin -= dt
		q.spin_w += dt * 11.0
		if q.spin <= 0.0:
			q.spin_w = 0.0
	var dr := q.drift > 0.0
	var wend := q.lenk * (1.55 if not dr else 2.15) * clampf(q.v / 5.0, -0.5, 1.0) * (1.0 - 0.34 * clampf((q.v - 9.0) / 16.0, 0.0, 1.0))
	if q.spin > 0.0 or q.luft:
		wend *= 0.25
	var halt := (15.0 if not dr else 21.0) * q.griff * (0.72 if neben else 1.0)
	var flieh := q.v * wend
	if absf(flieh) > halt and not q.luft:                   # Räder verlieren den Halt: die Kiste schiebt nach außen
		wend = halt / maxf(q.v, 1.0) * signf(wend)
		q.v = maxf(0.0, q.v - dt * 2.2)
	q.yaw = wrapf(q.yaw + wend * dt, -PI, PI)
	q.quer = lerpf(q.quer, -wend * q.v * (0.055 if not dr else 0.15), 1.0 - exp(-5.0 * dt))
	if dr:
		q.v = maxf(q.v - dt * 0.9, 0.0)
	var links := Vector3(vorn.z, 0, -vorn.x)
	var neu := q.p + (vorn * q.v + links * q.quer) * dt
	var sd := a.nahe(neu.x, neu.z, q.s)
	neu = _hindernisse(q, neu, sd)
	sd = a.nahe(neu.x, neu.z, q.s)
	# Rand der Welt: Brückengeländer hart, sonst ein Hang, der zurückschiebt
	var rand := a.W[clampi(int(sd.x), 0, a.N - 1)] + (-0.35 if absf(sd.x - a.bruecke) < 17.0 else 15.0)
	if sd.x > a.ziel - 66.0:
		rand = a.W[clampi(int(sd.x), 0, a.N - 1)] + 2.4
	if absf(sd.y) > rand:
		var zu := a.ort(sd.x, signf(sd.y) * rand)
		neu = Vector3(zu.x, neu.y, zu.z)
		var ty := a.richtung(sd.x)
		if absf(wrapf(q.yaw - ty, -PI, PI)) < 1.6:
			q.yaw = lerp_angle(q.yaw, ty - signf(sd.y) * 0.10 * 0.0, minf(1.0, dt * 8.0))
		if q.stoss <= 0.0:
			_krach(q, 0.35)
		sd.y = signf(sd.y) * rand
	# Strohwand hinter dem Ziel
	if sd.x > a.ziel + 90.2:
		sd.x = a.ziel + 90.2
		var zu := a.ort(sd.x, sd.y)
		neu = Vector3(zu.x, neu.y, zu.z)
		if q.v > 2.0:
			g.audio.play("splat", -6.0, 0.7)
		q.v = 0.0
	if sd.x < a.start - 26.0 and q.v < 0.0:
		q.v = 0.0
	q.s = sd.x
	q.d = sd.y
	var quer_ab := absf(wrapf(q.yaw - a.richtung(sd.x), -PI, PI))
	if rennt and q.fertig < 0.0 and (neben or quer_ab > 1.7 or absf(q.v) < 1.2) and zeit > 3.0:
		q.verirrt += dt * (1.6 if absf(sd.y) > a.W[clampi(int(sd.x), 0, a.N - 1)] + 9.0 else 1.0)
		if q.verirrt > 3.6:
			_zurueck(q)
			return
	else:
		q.verirrt = maxf(0.0, q.verirrt - dt * 2.0)
	# Höhe: fliegen, wenn der Boden wegbricht
	var b2 := a.boden_sd(neu.x, neu.z, sd)
	var folge := (b2 - q.p.y) / dt
	if q.luft:
		q.vy -= 13.0 * dt
		neu.y = q.p.y + q.vy * dt
		if neu.y <= b2:
			neu.y = b2
			q.luft = false
			if q == ich and q.vy < -4.5:
				g.audio.play("clank", -9.0, 0.7)
				g.cam_shake = maxf(g.cam_shake, 0.22)
			q.vy = 0.0
	else:
		if folge < q.vy - 2.4 and q.v > 8.0:                  # Kuppe: abheben
			q.luft = true
			if q == ich:
				sprueenge += 1
			neu.y = q.p.y + q.vy * dt
			q.vy -= 13.0 * dt
		else:
			neu.y = b2
			q.vy = clampf(folge, -12.0, 6.0)
	q.p = neu
	q.kipp = lerpf(q.kipp, clampf(-wend * q.v * 0.010, -0.16, 0.16), 1.0 - exp(-7.0 * dt))
	q.rolle += q.v * dt / (q.rad * q.gr)
	if q.fertig < 0.0 and q.s >= a.ziel:
		q.fertig = zeit
		if q == ich:
			_im_ziel()

func _zurueck(q: Kiste) -> void:            # Flitwick hebt verirrte Kisten auf die Straße zurück
	q.verirrt = 0.0
	q.d = 0.0
	q.p = a.ort(q.s, 0.0)
	q.yaw = a.richtung(q.s)
	q.v = 7.0
	q.quer = 0.0
	q.vy = 0.0
	q.luft = false
	q.spin = 0.0
	q.spin_w = 0.0
	q.plan = 0.0
	q.lenk = 0.0
	if q == ich:
		_kamera_hinter()
		g.audio.play("whoosh", -6.0, 1.3)
		g.ui.toast(["Professor Flitwick hebt die Kiste zurück auf die Straße. Er seufzt dabei.", "Wingardium Leviosa. Filch tut so, als hätte er das selbst gemacht.", "Zurück auf der Straße. Das Gebüsch hat gewonnen."][randi() % 3], 2.2)

func _hindernisse(q: Kiste, neu: Vector3, sd: Vector2) -> Vector3:
	if absf(sd.y) < 3.4:
		return neu
	var z := int(sd.x / 10.0)
	for j in [z - 1, z, z + 1]:
		for b: Vector3 in a.baeume.get(j, []):
			var v := Vector2(neu.x - b.x, neu.z - b.y)
			var r := b.z + 0.62 * q.gr
			if v.length_squared() < r * r:
				var n := v.normalized()
				if q.p.y > a.gitter(b.x, b.y) + 1.6:
					continue
				var vo := _v(q.yaw)
				var hart := -Vector2(vo.x, vo.z).dot(n)
				if q.stoss <= 0.0 and q.v > 3.0:
					_krach(q, clampf(hart, 0.1, 0.75))
				var kreuz := vo.x * n.y - vo.z * n.x
				q.yaw += (-1.0 if kreuz > 0.0 else 1.0) * clampf(hart, 0.0, 1.0) * 0.16
				var e := Vector2(b.x, b.y) + n * (r + 0.02)
				neu = Vector3(e.x, neu.y, e.y)
	return neu

func _krach(q: Kiste, hart: float) -> void:
	q.stoss = 0.6
	q.v *= 1.0 - hart * 0.75
	if q == ich:
		kratzer += 1
		g.audio.play("clank", -6.0, randf_range(0.6, 0.85))
		g.cam_shake = maxf(g.cam_shake, 0.15 + hart * 0.3)
		if g.pad:
			g.pad.ruettel(clampf(hart, 0.2, 0.9), 0.2)

func _rempeln() -> void:
	for i in k.size():
		for j in range(i + 1, k.size()):
			var x: Kiste = k[i]
			var y: Kiste = k[j]
			if not x.n.visible or not y.n.visible or absf(x.s - y.s) > 4.0 or absf(x.p.y - y.p.y) > 1.2:
				continue
			var v := Vector2(x.p.x - y.p.x, x.p.z - y.p.z)
			var r := 0.86 * (x.gr + y.gr)
			var l := v.length()
			if l < r and l > 0.01:
				var n := v / l
				var gew := y.gr / (x.gr + y.gr)
				x.p += Vector3(n.x, 0, n.y) * (r - l) * gew
				y.p -= Vector3(n.x, 0, n.y) * (r - l) * (1.0 - gew)
				var dv := (x.v - y.v) * 0.18
				x.v -= dv
				y.v += dv
				if (x == ich or y == ich) and ich.stoss <= 0.0:
					ich.stoss = 0.5
					g.audio.play("clank", -10.0, randf_range(0.9, 1.2))
					g.cam_shake = maxf(g.cam_shake, 0.14)

func _rang() -> void:
	var o := k.filter(func(q): return q.n.visible)
	o.sort_custom(func(x, y):
		if x.fertig >= 0.0 or y.fertig >= 0.0:
			return x.fertig >= 0.0 and (y.fertig < 0.0 or x.fertig < y.fertig)
		return x.s > y.s)
	for i in o.size():
		o[i].platz = i + 1

# ---------------------------------------------------------------- Fundstücke
func _dinge(dt: float) -> void:
	if beiwerk == 1 and ich.fertig < 0.0:
		_fass -= dt
		if _fass <= 0.0 and ich.ding == "":
			ich.ding = "lauge"
			_fass = 16.0
			g.audio.play("pickup", -8.0, 0.8)
	for q in k:
		if not q.n.visible or q.fertig >= 0.0:
			continue
		for x in a.kisten:
			if x.weg <= 0.0 and absf(x.s - q.s) < 1.7 and absf(x.d - q.d) < 1.35:
				x.weg = 3.5
				if q == ich:
					g.audio.play("clank", -12.0, 1.5)
				if q.ding == "":
					q.ding = _losen(q)
					q.ding_t = randf_range(1.2, 5.0)
					if q == ich:
						g.audio.play("pickup", -5.0)
	for x in pfuetzen.duplicate():
		x.t += dt
		if x.t > 40.0:
			x.n.queue_free()
			pfuetzen.erase(x)
			continue
		for q in k:
			if q.n.visible and not q.luft and absf(x.s - q.s) < 1.4 and absf(x.d - q.d) < 1.3 and (q != x.von or x.t > 1.5):
				g.audio.play("splat", -8.0 if q == ich else -18.0)
				_trudeln(q, 1.15, x.von)
				x.n.queue_free()
				pfuetzen.erase(x)
				break
	for x in geschosse.duplicate():
		x.t += dt
		x.s += x.v * dt
		var zi: Kiste = x.ziel
		if zi:
			x.d = move_toward(x.d, zi.d, dt * 7.0)
		if x.t > 6.0 or x.s > a.ziel + 80.0:
			x.n.queue_free()
			geschosse.erase(x)
			continue
		x.n.global_position = a.ort(x.s, x.d) + Vector3.UP * 0.75
		x.n.rotation = Vector3(0, a.richtung(x.s), x.t * 14.0)
		for q in k:
			if q.n.visible and q != x.von and absf(q.s - x.s) < 1.5 and absf(q.d - x.d) < 1.2:
				_trudeln(q, 1.0, x.von)
				g.audio.play("clank", -6.0, 1.3)
				x.n.queue_free()
				geschosse.erase(x)
				break

func _losen(q: Kiste) -> String:
	var l: Array = ["lauge", "lauge", "buerste", "deckel", "rakete"]
	if art == "zeit":
		return "rakete"
	if q.platz >= 3:
		l = ["rakete", "rakete", "buerste", "buerste", "deckel", "heuler"]
	if q.platz >= 5:
		l = ["rakete", "rakete", "heuler", "buerste", "heuler"]
	if q.platz == 1:
		l = ["lauge", "lauge", "deckel", "deckel", "rakete"]
	if q == ich and beiwerk == 0:
		l += ["katze", "katze", "rakete"] if q.platz > 1 else ["rakete"]
	elif q != ich:
		l = l.filter(func(x): return x != "heuler")
	return l[randi() % l.size()]

func _benutzen(q: Kiste) -> void:
	var was := q.ding
	q.ding = ""
	match was:
		"lauge":
			var n := HdProps.make("Seifenpfuetze", Vector3.ZERO, randf() * TAU, { "scale": 1.15 })
			g.lnode(n)
			var s := q.s - 1.9 * q.gr
			n.global_position = a.ort(s, q.d) + Vector3.UP * 0.04
			n.rotation.x = 0.0
			pfuetzen.append({ "n": n, "s": s, "d": q.d, "von": q, "t": 0.0 })
			if q == ich:
				g.audio.play("splat", -5.0, 0.8)
				_filch(["Frisch gewischt!", "VORSICHT! Rutschgefahr! HAHA!", "Zitrone. Die gute."])
		"rakete":
			q.schub = 1.9
			if q == ich:
				g.audio.play("zischen", -2.0)
				_filch(["WAAAAAAH!", "NICHT SO SCHNELL! DOCH! NEIN! DOCH!", "Beschlagnahmt! Und BENUTZT!"])
		"buerste":
			var n := HdProps.make("Klobuerste_Flug", Vector3.ZERO, 0.0, { "scale": 1.5 })
			g.lnode(n)
			var zi: Kiste = null
			for x in k:
				if x != q and x.n.visible and x.s > q.s and x.fertig < 0.0 and (zi == null or x.s < zi.s):
					zi = x
			geschosse.append({ "n": n, "s": q.s + 2.2, "d": q.d, "v": q.v + 15.0, "von": q, "ziel": zi, "t": 0.0 })
			n.global_position = q.p + Vector3.UP
			if q == ich:
				g.audio.play("whoosh", -4.0)
				_filch(["Die ist BENUTZT!", "FANG!", "Mit Grüßen aus dem dritten Stock!"])
			elif zi == ich:
				g.ui.toast("Achtung, von hinten: eine KLOBÜRSTE!", 1.6)
		"deckel":
			q.schild = 11.0
			if q == ich:
				g.audio.play("clank", -8.0, 1.1)
				g.ui.toast("Der Deckel fängt einen Treffer ab.", 1.8)
		"heuler":
			g.audio.play("cackle", -4.0, 0.6)
			g.cam_shake = maxf(g.cam_shake, 0.5)
			g.ui.subtitle("Filchs Heuler", "[b]AUF DEN FLUREN WIRD NICHT GERANNT!!! UND AUF DEN STRASSEN AUCH NICHT!!![/b]", 3.0)
			for x in k:
				if x != q and x.n.visible and x.s > q.s:
					x.lahm = 2.8
		"katze":
			var zi: Kiste = null
			for x in k:
				if x != q and x.n.visible and x.s > q.s and x.fertig < 0.0 and (zi == null or x.s < zi.s):
					zi = x
			g.audio.play("meow", -2.0)
			if zi:
				_trudeln(zi, 1.7, q)
				g.ui.toast("Mrs. Norris landet bei %s. Im Gesicht. Dann springt sie zurück." % zi.name, 2.6)
			else:
				q.schub = 1.5
				g.ui.toast("Mrs. Norris sieht keinen vor euch. Sie schnurrt euch schneller.", 2.4)

func _filch(l: Array) -> void:
	g.ui.subtitle("Argus Filch", l[randi() % l.size()], 1.8)

func _trudeln(q: Kiste, sec: float, von) -> void:
	if q.schild > 0.0:
		q.schild = 0.0
		if q == ich:
			g.audio.play("clank", -3.0, 0.9)
			g.ui.toast("BONK. Der Deckel hat gehalten.", 1.6)
		return
	if q.spin > 0.0:
		return
	q.spin = sec * (0.5 if q == ich and beiwerk == 2 else 1.0)
	q.v *= 0.55
	q.schub = 0.0
	if q == ich:
		treffer += 1
		g.cam_shake = maxf(g.cam_shake, 0.35)
		_filch(GETROFFEN)
	elif von == ich:
		g.audio.play("success", -10.0, 1.2)

# ---------------------------------------------------------------- Bild und Ton
func _zeigen(q: Kiste, dt: float) -> void:
	var vorn := _v(q.yaw)
	var links := Vector3(vorn.z, 0, -vorn.x)
	var r := 0.72 * q.gr
	var nick := 0.0
	var roll := 0.0
	if not q.luft:
		var ya := a.boden(q.p.x + vorn.x * r, q.p.z + vorn.z * r, q.s)
		var yb := a.boden(q.p.x - vorn.x * r, q.p.z - vorn.z * r, q.s)
		var yl := a.boden(q.p.x + links.x * 0.5, q.p.z + links.z * 0.5, q.s)
		var yr := a.boden(q.p.x - links.x * 0.5, q.p.z - links.z * 0.5, q.s)
		nick = -atan2(ya - yb, 2.0 * r)
		roll = clampf(atan2(yl - yr, 1.0), -0.4, 0.4)
		q.n.global_position = Vector3(q.p.x, maxf(q.p.y, (ya + yb) * 0.5), q.p.z)
	else:
		nick = clampf(-q.vy * 0.03, -0.12, 0.30)
		q.n.global_position = q.p
	var alt := q.n.quaternion
	var neu := Quaternion(Basis.from_euler(Vector3(nick, q.yaw + q.spin_w + q.quer * 0.03 * -1.0, roll)))
	q.n.quaternion = alt.slerp(neu, 1.0 - exp(-16.0 * dt)) if dt > 0.0 and q.spin <= 0.0 else neu
	var bebt := 0.012 * sin(g.t * 37.0 + q.i) * clampf(q.v / 14.0, 0.0, 1.0) * (0.0 if q.luft else 1.0)
	q.leib.rotation = Vector3(bebt * 0.5, 0, q.kipp)
	q.leib.position.y = absf(bebt)
	for w in q.raeder:
		w[0].rotation.y = q.lenk * 0.42 if w[2] else 0.0
		w[1].rotation.x = wrapf(q.rolle, -PI, PI)
	# Wer hinter Filch direkt vor der Kamera fährt, wird kurz ausgeblendet
	var weg := q != ich and rennt and dt > 0.0 and q.n.global_position.distance_to(g.camera.global_position) < 2.9 * q.gr
	if q.n.visible and q.leib.visible == weg:
		q.leib.visible = not weg
		for w in q.raeder:
			w[0].visible = not weg
		for l in q.leute:
			if l[0] is Npc:
				l[0].visible = not weg
	q.schild_n.visible = q.schild > 0.0 and (q.schild > 2.0 or fmod(q.schild, 0.3) > 0.15)
	q.funken.emitting = q.schub > 0.0 or q.drift > 0.55
	# Leute sitzen drin
	var b := q.leib.global_transform.orthonormalized()
	for l in q.leute:
		var f = l[0]
		f.t += dt
		f.global_position = b * ((l[1] as Vector3) * q.gr + Vector3(0, (q.rad - 0.27) * q.gr, 0))
		var rig = f.rig
		if f == g.filch:
			f.yaw = q.yaw
			f.velocity = Vector3.ZERO
			rig.air = false
			rig.vy = 0.0
			rig.crouch = 0.0
			rig.mopping = false
		rig.head_yaw = clampf(-q.lenk * 0.0 + q.lenk * 0.35, -0.5, 0.5)
		rig.animate(0.0, dt, f.t)
		f.model.global_basis = b.basis * Basis.from_scale(f.model.scale) if f != g.filch else b.basis
	if q == ich and g.cat.visible:
		var c: Actor = g.cat
		c.t += dt
		c.global_position = b * Vector3(0.0, 0.60, 0.58)
		c.yaw = q.yaw
		c.velocity = Vector3.ZERO
		c.cat_anim.air = false
		c.cat_anim.crouch = 0.8
		c.cat_anim.animate(0.0, dt, c.t)
		c.model.global_basis = b.basis

func _kamera_hinter() -> void:
	g.cam_yaw = ich.yaw + PI
	_cy = g.cam_yaw
	_maus = 0.0
	g.cam_pitch = -0.20
	g.update_camera(1.0)

func _kamera(dt: float) -> void:
	if absf(wrapf(g.cam_yaw - _cy, -PI, PI)) > 0.0015:
		_maus = 1.2
	_maus = maxf(0.0, _maus - dt)
	if _maus <= 0.0:
		g.cam_yaw = lerp_angle(g.cam_yaw, ich.yaw + PI + ich.lenk * 0.10, 1.0 - exp(-4.2 * dt))
		var st: float = (a.Y[clampi(int(ich.s) + 10, 0, a.N - 1)] - a.Y[clampi(int(ich.s), 0, a.N - 1)]) / 10.0
		g.cam_pitch = lerpf(g.cam_pitch, -0.20 + clampf(st, -0.2, 0.05) * 0.8, 1.0 - exp(-2.0 * dt))
	_cy = g.cam_yaw
	g.cam_dist = lerpf(g.cam_dist, 5.0 + clampf(ich.v / 26.0, 0.0, 1.0) * 1.2 + (0.9 if ich.schub > 0.0 else 0.0), 1.0 - exp(-3.0 * dt))
	g.camera.fov = lerpf(g.camera.fov, 62.0 + clampf(ich.v - 10.0, 0.0, 18.0) * 0.75 + (8.0 if ich.schub > 0.0 else 0.0), 1.0 - exp(-4.0 * dt))
	g.cam_roll = lerpf(g.cam_roll, ich.lenk * 0.025 * clampf(ich.v / 16.0, 0.0, 1.0), 1.0 - exp(-4.0 * dt))

func _ton() -> void:
	var v := clampf(ich.v / 24.0, 0.0, 1.0)
	roll_ton.volume_db = lerpf(-34.0, -9.0, sqrt(v)) if not ich.luft else -40.0
	roll_ton.pitch_scale = 0.8 + v * 0.7
	wind_ton.volume_db = lerpf(-36.0, -7.0, v)
	wind_ton.pitch_scale = 0.9 + v * 0.5

func _anzeige() -> void:
	if not is_instance_valid(leiste):
		leiste = Control.new()
		leiste.mouse_filter = Control.MOUSE_FILTER_IGNORE
		g.ui.full.add_child(leiste)
		g.ui.place(leiste, Control.PRESET_CENTER_LEFT, 26, -190, 76, 190)
		leiste.draw.connect(_zeichnen)
		ding_p = PanelContainer.new()
		ding_p.add_theme_stylebox_override("panel", g.ui.parchment())
		ding_p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		g.ui.full.add_child(ding_p)
		g.ui.place(ding_p, Control.PRESET_CENTER_BOTTOM, -190, -118, 190, -60)
		ding_lbl = g.ui.rich(22, Color(0.24, 0.15, 0.08))
		ding_lbl.fit_content = true
		ding_p.add_child(ding_lbl)
	leiste.visible = true
	ding_p.visible = false
	g.ui.help.text = "[A/D] Lenken · [W] Kleinmachen · [S] Bremsen · [%s] Driften · [%s] Hüpfen · [%s] Fundstück · [%s] Pause" % [_taste("run"), _taste("jump"), _taste("interact"), "Esc"]

func _zeichnen() -> void:
	var h := 380.0
	leiste.draw_line(Vector2(14, 0), Vector2(14, h), Color(0.08, 0.05, 0.03, 0.75), 9.0)
	leiste.draw_line(Vector2(14, 1), Vector2(14, h - 1), Color(0.80, 0.70, 0.50, 0.9), 4.0)
	leiste.draw_line(Vector2(3, h), Vector2(25, h), Color(0.65, 0.12, 0.10), 5.0)
	var br := float(a.bruecke - a.start) / float(a.ziel - a.start)
	leiste.draw_line(Vector2(5, br * h), Vector2(23, br * h), Color(0.35, 0.55, 0.80), 3.0)
	for i in range(k.size() - 1, -1, -1):
		var q: Kiste = k[i]
		if not q.n.visible:
			continue
		var y := clampf((q.s - a.start) / float(a.ziel - a.start), 0.0, 1.0) * h
		var r := 9.0 if q == ich else 6.5
		leiste.draw_circle(Vector2(14, y), r + 2.0, Color(0.08, 0.05, 0.03))
		leiste.draw_circle(Vector2(14, y), r, FAHRER[i][8])
		if q == ich:
			leiste.draw_string(g.ui.font_b, Vector2(32, y + 6), "Filch", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.96, 0.88, 0.66))

var _alt_ding := "?"
func _hud(_dt: float) -> void:
	leiste.queue_redraw()
	if ich.ding != _alt_ding:
		_alt_ding = ich.ding
		ding_p.visible = ich.ding != ""
		if ich.ding != "":
			ding_lbl.text = "[center][b]%s[/b]   [%s] %s[/center]" % [DINGE[ich.ding][0], _taste("interact"), DINGE[ich.ding][1]]
	var kmh := int(ich.v * 3.6)
	var t := "[b]Platz %d von 6[/b]\n" % ich.platz if art == "rennen" else "[b]Zeitfahren[/b]\n"
	g.ui.set_objective("%sZeit: [b]%s[/b]   %d km/h\nNoch %d m" % [t, _uhr(zeit), kmh, maxi(0, a.ziel - int(ich.s))])

# ---------------------------------------------------------------- Ziel
func _im_ziel() -> void:
	g.audio.play("success", -2.0)
	g.ui.show_card("", ["ERSTER!", "Zweiter!", "Dritter!", "Vierter", "Fünfter", "Letzter"][ich.platz - 1] if art == "rennen" else "Im Ziel!", _uhr(ich.fertig), 2.6)
	ding_p.visible = false
	_alt_ding = "?"
	ich.ding = ""

func punkte(pl: int, t: float) -> Dictionary:
	var p := {}
	p["Platz"] = [60, 46, 36, 26, 18, 10][pl - 1]
	p["Zeit"] = clampi(int(round((96.0 - t) * 1.35)), 0, 30)
	p["Heile Kiste"] = clampi(10 - kratzer - treffer * 2, 0, 10)
	return p

func _ende() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	leiste.visible = false
	g.camera.fov = 62.0
	g.cam_roll = 0.0
	var pl := ich.platz
	var t := ich.fertig
	# Der Rest rollt noch ins Ziel: Zeiten hochrechnen
	for q in k:
		if q.n.visible and q.fertig < 0.0:
			q.fertig = t + maxf(0.4, (a.ziel - q.s) / maxf(q.v, 12.0))
	var o := k.filter(func(q): return q.n.visible)
	o.sort_custom(func(x, y): return x.fertig < y.fertig)
	var pd: Dictionary = g._progress()
	var rekord := float(pd.get("seifenkiste_zeit", 0.0)) <= 0.0 or t < float(pd.get("seifenkiste_zeit", 0.0))
	if rekord:
		pd["seifenkiste_zeit"] = t
	var info := ""
	if art == "rennen":
		var p := punkte(pl, t)
		var su := 0
		for x in p:
			su += int(p[x])
		var best := maxi(su, int(pd.get("seifenkiste", 0)))
		pd["seifenkiste"] = best
		await _siegerehrung(o, pl)
		if g.dev_mode != "":
			print("DEV: Rennen Platz %d, %s, Punkte %d %s, Kratzer %d, Treffer %d, Sprünge %d" % [pl, _uhr(t), su, p, kratzer, treffer, sprueenge])
		for i in o.size():
			info += "%d. %s  [i]%s[/i]\n" % [i + 1, ("[b]%s[/b]" % o[i].name) if o[i] == ich else o[i].name, _uhr(o[i].fertig)]
		info += "\n"
		for x in p:
			info += "%s: [b]%d[/b]   " % [x, p[x]]
		info += "\nBestes Rennen: %d von 100 · Bestzeit: %s%s" % [best, _uhr(pd["seifenkiste_zeit"]), "  [b]NEU![/b]" if rekord else ""]
		g.erfolge.gib("seifenkiste", true)
		if pl == 1:
			g.erfolge.gib("seifensieg", true)
			if _dunkel:
				g.erfolge.gib("seifennacht", true)
		if kratzer == 0 and treffer == 0:
			g.erfolge.gib("seifenglatt", true)
		g._store_progress(pd)
		Tagesheft.melden(g, "seifenkiste", su)
		await g.choose("Seifenkistenrennen: %d von 100" % su, ["Weiter"], info, false)
	else:
		if g.dev_mode != "":
			print("DEV: Zeitfahren %s Kratzer %d Sprünge %d" % [_uhr(t), kratzer, sprueenge])
		g._store_progress(pd)
		await g.choose("Zeitfahren: %s" % _uhr(t), ["Weiter"], ("[b]Neue Bestzeit![/b]" if rekord else "Bestzeit: %s" % _uhr(pd["seifenkiste_zeit"])) + "\nKratzer: %d" % kratzer, false)
	await ui.fade(1.0, 0.3)

func _siegerehrung(o: Array, pl: int) -> void:
	var ui: GameUI = g.ui
	await ui.fade(1.0, 0.3)
	ui.show_hud(false)
	var Z := float(a.ziel)
	for i in o.size():                              # vor dem Zielbogen aufreihen
		var q: Kiste = o[i]
		q.s = Z + 11.0 + (i / 3) * 3.6
		q.d = [0.0, 2.6, -2.6][i % 3]
		q.p = a.ort(q.s, q.d)
		q.yaw = a.richtung(q.s)
		q.v = 0.0; q.lenk = 0.0; q.kipp = 0.0; q.schub = 0.0; q.drift = 0.0; q.spin = 0.0; q.spin_w = 0.0; q.schild = 0.0; q.luft = false
		_zeigen(q, 0.0)
	_abraeumen()
	var du: Npc = figuren[0]
	var alt := du.global_position
	du.global_position = a.ort(Z + 15.2, 0.0)
	du.yaw = a.richtung(Z + 14.0) + PI
	du.base_yaw = du.yaw
	g.cine_begin()
	g.cine_shot(a.ort(Z + 21.0, 3.6) + Vector3.UP * 2.3, a.ort(Z + 11.0, 0.0) + Vector3.UP * 1.0, 52.0)
	ui.fade(0.0, 0.4)
	var sieger: Kiste = o[0]
	await _sag([["dumbledore", "Der Sieger des Großen Seifenkistenpreises: %s!" % sieger.name]])
	g.cine_shot(ich.p + _v(ich.yaw) * 2.5 + Vector3(0.8, 1.55, 0), ich.p + Vector3.UP * 1.15, 42.0)
	match pl:
		1:
			await _sag([["filch", "Ich? ICH?! Ich hab … ich hab noch nie was GEWONNEN!"], ["dumbledore", "Der Preis, Argus, ist die Ehre, das Dach zu reparieren."], ["filch", "… Das hätte ich mir denken können."], ["mcgonagall", "Ich verlange eine Untersuchung seiner Seife."]])
		2, 3:
			await _sag([["filch", "Auf dem Treppchen! Ich WISCHE Treppchen! Gestanden hab ich da noch nie!"], ["hagrid", "Haste gut gemacht, Argus!"], ["filch", "Fass mich nicht an. … Danke."]])
		4, 5:
			await _sag([["filch", "Die anderen haben geschummelt. ALLE. Der Stiefel auch."], ["luna", "Der Stiefel sagt, es war knapp."]])
		_:
			await _sag([["filch", "Letzter."], ["draco", "Mein Vater wird hiervon ERFAHREN. Er wird LACHEN."], ["filch", "Ich bin mit Absicht langsam gefahren. Wegen der VORSCHRIFTEN."]])
	g.cine_end()
	du.global_position = alt
	du.yaw = a.richtung(a.start + 8.0) - PI / 2.0
	du.base_yaw = du.yaw
