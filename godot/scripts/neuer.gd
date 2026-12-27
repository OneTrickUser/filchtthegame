# „Der Neue“ (Bonusgeschichte, November 1995): Jemand verfüttert Kotzpastillen an Erstklässler, und keiner redet mit dem Hausmeister.
# Also trinkt Filch konfiszierten Vielsafttrank mit seiner eigenen Babylocke und geht einen Tag lang zur Schule: als Gus Besen, elf Jahre, Squib.
#   Ablauf: Verwandlung → Sprechender Hut → Zauberkunst (Feder am Faden) → Zaubertränke (Rezept merken) → Pause im Hof (Mrs. Norris,
#   drei neue Freunde, die Zwillinge) → Schlafsaal (der Trank geht aus) → der Morgen danach.
#   Immer dabei: der Vielsafttrank lässt nach (Leertaste: Schluck, wenn keiner guckt), und wer auffällt, macht sich verdächtig.
class_name Neuer
extends Silvester

const RAUM := Rect2(102, -20, 12, 10)
const PULT := Vector3(106.4, 0, -16.1)            # Filchs Pult, die Tafel hängt im Westen
const WANDTAFEL := Vector3(102.10, 2.05, -15.0)
const BANK := [["tilly", 106.4, -13.9], ["oskar", 106.4, -18.2], ["bea", 106.4, -11.8], ["s6", 109.4, -18.2], ["s2", 109.4, -11.8]]
const ZUTAT := [["Baldrian", Color(0.45, 0.62, 0.30)], ["Florfliegen", Color(0.80, 0.70, 0.35)], ["Krötenschleim", Color(0.35, 0.72, 0.55)], ["Essig", Color(0.85, 0.80, 0.70)], ["Seifenkraut", Color(0.78, 0.58, 0.85)]]
const NORRIS := Vector3(0, 0, -13.0)
const FREUNDE := Vector3(-4.0, 0, 9.5)
const TWINS := Vector3(11.0, 0, -4.0)
const DY := 15.0

# Freunde: Frage, drei Antworten [Text, Vertrauen, Erwiderung (Sprecher, Text)]
const FRAGEN := [
	[["tilly", "Sag mal, Gus. Hast du auch solche Angst vor dem Hausmeister?"], [
		["„Der tut nur so. Der will nur, dass ihr euch die FÜSSE abtretet!“", 2, ["oskar", "… Du redest wie meine Oma."]],
		["„Angst? Der Mann ist ein HELD!“", 0, ["bea", "Der Mann hat mich angebrüllt, weil ich geniest habe."]],
		["„Total. Der riecht nach Katze.“", 1, ["tilly", "GENAU! Und nach Zwiebel!"]]]],
	[["oskar", "Mir ist im September meine Kröte abgehauen. Filch hat sie gefunden. Klatschnass. Er hat sie mit seinem eigenen SCHAL abgetrocknet."], [
		["„… Und dann?“", 2, ["oskar", "Dann hat er mich eine Viertelstunde angeschrien. Aber der Schal war danach hin."]],
		["„Hat er bestimmt gegessen.“", 0, ["oskar", "Trevor der Zweite LEBT! Er sitzt in meiner Tasche!"]],
		["„Das war ein guter Schal.“", 1, ["bea", "Woher weißt DU das?"]]]],
	[["bea", "Meine Mama sagt, er ist ein Squib. Er kann gar nicht zaubern. Und wohnt trotzdem hier, wo es alle können. Den ganzen Tag. Das ist doch …"], [
		["„… manchmal ganz schön schwer. Glaub ich.“", 2, ["bea", "Ja. Glaub ich auch."]],
		["„… sein Pech.“", 0, ["bea", "Du bist ja gemein."]],
		["„Hier, nimm mein Butterbrot.“", 2, ["bea", "Danke. … Da ist ja ein KATZENHAAR drauf. Egal."]]]],
]

var ich: Npc                       # der Junge
var halb: Npc                      # was aus ihm wird, wenn der Trank nachlässt
var gestalt := 0                   # 0 Junge, 1 halb, 2 Filch selbst
var trank := 100.0
var verdacht := 0.0
var verd_max := 0.0
var schlucke := 7
var schluckt := 0.0
var gesehen := 0                   # so viele Schlucke hat jemand bemerkt
var geplatzt := 0
var vertrauen := 0
var laeuft := false                # Trank und Verdacht zählen
var frei := false                  # Filch läuft selbst herum
var schaut: Callable               # wer sieht mich gerade? "" = keiner
var auto := false
var fehler := 0.0                  # Test: so oft daneben
var tafel3: Label3D
var _federn: Array = []
var _kessel: Array = []
var _takt_n: Node
var _hud: Control
var _b_trank: ProgressBar
var _b_verd: ProgressBar
var _l_schluck: Label
var _flacker := 0.0
var _hut: Node3D
var dorm: Dorm
var _sprung_alt := false
var _wisch: Node3D

class Mitlauf extends Node:
	var f: Callable
	func _process(dt: float) -> void:
		if f.is_valid():
			f.call(dt)

func run(_start := 0) -> void:
	castle = g.castle
	annex = Annex.new()
	g.lnode(annex)
	annex.build(g)
	annex.castle_door_meshes()
	_klasse()
	dorm = Dorm.new()
	annex.add_child(dorm)
	dorm.setup(g, annex)
	_takt_n = Mitlauf.new()
	_takt_n.f = _mit
	_takt_n.process_priority = 50
	g.lnode(_takt_n)
	g.ui.set_bonus("urlaub")
	await g.make_portraits([["gus", "res://models/n_argus.glb", 0.09, 0.23], ["gusalt", "res://models/n_halb.glb", 0.09, 0.23], ["tilly", "res://models/n_tilly.glb", 0.09, 0.23],
		["oskar", "res://models/n_oskar.glb", 0.09, 0.23], ["bea", "res://models/n_bea.glb", 0.09, 0.23], ["flitwick", "res://models/g_flitwick.glb", 0.09, 0.24]])
	while true:
		await _schultag()

func _w(p: Vector3) -> Vector3:
	return p + Vector3.UP * Y0

func _sag(z: Array) -> void:
	await g.ui.say(z if not schnell else [z[0]])

func _warte(sec: float) -> void:
	var t := 0.0
	while t < (sec if not schnell else 0.05):
		await g.get_tree().process_frame
		if g.state == "play":
			t += g.get_process_delta_time()

# ---------------------------------------------------------------- Das Klassenzimmer
func _klasse() -> void:
	var a := annex
	a.shell("klasse", HdMat.surf("wood", Color(0.40, 0.27, 0.16), { "scale": 0.9 }), HdMat.surf("block", Color(0.46, 0.41, 0.34), { "scale": 0.9 }), a.M.wood_dark)
	a.leisten("klasse", a.M.trim, a.M.wood_dark)
	a.raumlicht("klasse", Color(0.46, 0.42, 0.36), 0.85, [
		[Vector3(105.0, 3.4, -15.0), 1.7, 8.0, Color(1.0, 0.90, 0.74)], [Vector3(110.5, 3.4, -15.0), 1.5, 8.0, Color(1.0, 0.88, 0.70)],
		[Vector3(105.0, 2.6, -18.6), 1.3, 5.0, Color(0.86, 0.92, 1.0)], [Vector3(110.0, 2.6, -18.6), 1.3, 5.0, Color(0.86, 0.92, 1.0)]])
	for x in [104.6, 108.0, 111.4]:
		a.pr("Bogenfenster", Vector3(x, 0.95, -19.98), 0.0, { "scale": 0.72 })
	a.door_mesh(Vector3(112.7, 0, RAUM.end.y - 0.06), PI, 1.3, 2.3, "buero")
	for x in [104.4, 107.6, 110.6]:
		a.torch(Vector3(x, 2.5, RAUM.end.y - 0.12), false, 0.0)
	a.pr("Buecherregal_Wand", Vector3(113.75, 0, -14.5), -PI / 2)
	a.pr("Globus", Vector3(113.3, 0, -18.9), 0.6)
	# Tafel
	var ra := MeshInstance3D.new()
	ra.mesh = HdMat.box(Vector3(3.7, 1.75, 0.08), 0.014)
	ra.material_override = HdProps.material("Holz_Dunkel")
	a.add_child(ra)
	ra.position = _w(WANDTAFEL)
	ra.rotation.y = PI / 2
	var pl := MeshInstance3D.new()
	pl.mesh = HdMat.box(Vector3(3.5, 1.55, 0.02), 0.004)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.045, 0.058, 0.05)
	m.roughness = 0.8
	pl.material_override = m
	ra.add_child(pl)
	pl.position.z = 0.036
	tafel3 = Label3D.new()
	tafel3.font = load("res://fonts/Caveat-Bold.woff")
	tafel3.font_size = 110
	tafel3.pixel_size = 0.0020
	tafel3.outline_size = 0
	tafel3.line_spacing = -20
	tafel3.shaded = true
	tafel3.modulate = Color(0.93, 0.93, 0.88)
	ra.add_child(tafel3)
	tafel3.position = Vector3(-0.78, 0.0, 0.052)      # links, rechts steht der Lehrer davor
	# Podest, Lehrerpult, Bänke
	a.solid(102.0, 104.9, -17.4, -12.6, 0.0, 0.16, HdProps.material("Holz_Dunkel"))
	for b in [[PULT.x, PULT.z]] + BANK.map(func(e): return [e[1], e[2]]):
		a.pr("Pruefungspult", Vector3(b[0], 0, b[1]), PI / 2)
		a.pr("Hocker", Vector3(b[0] + 0.62, 0, b[1]), 0.0)
		a.solid(b[0] - 0.3, b[0] + 0.3, b[1] - 0.46, b[1] + 0.46, 0.0, 0.8, null)

# ---------------------------------------------------------------- Gus läuft da, wo Filch läuft
func _mit(dt: float) -> void:
	if ich == null or not is_instance_valid(ich):
		return
	var f: Actor = g.filch
	if frei and gestalt < 2:
		f.model.visible = false
		for n: Npc in [ich, halb]:
			n.global_position = f.global_position
			n.yaw = f.yaw
			n.rig.crouch = lerpf(n.rig.crouch, 1.0 if f.sneaking else 0.0, minf(1.0, dt * 8.0))
			n.rig.animate(f.speed, dt, f.t)
	elif gestalt == 2:
		f.model.visible = true
	var zeige := gestalt
	if gestalt == 0 and _flacker > 0.0:
		_flacker -= dt
		zeige = 1 if fmod(_flacker, 0.22) > 0.10 else 0
	ich.visible = zeige == 0
	halb.visible = zeige == 1
	if not laeuft or g.state != "play" or g.ui.dialog_active or g.ui.choice_panel != null or (g.control_lock and not g.in_cine):
		return
	dt = minf(dt, 0.05)
	trank = maxf(0.0, trank - dt * 1.6 * g.schwer(0.75, 1.2))
	var wer: String = schaut.call() if schaut.is_valid() else ""
	if trank < 24.0 and trank > 0.0 and _flacker <= -2.0:
		_flacker = 0.6
		g.audio.play("splat", -16.0, 1.6)
	elif _flacker <= 0.0:
		_flacker -= dt
	if trank <= 0.0 and gestalt == 0:
		gestalt = 1
		g.audio.play("splat", -8.0, 0.8)
		g.ui.toast("Der Trank ist RAUS! Man sieht deine Glatze! Schluck!", 3.0)
	if gestalt == 1:
		_auffallen(dt * (7.0 if wer != "" else 2.5))
	elif wer == "":
		verdacht = maxf(0.0, verdacht - dt * 0.6)
	# Schluck
	var sp: bool = Input.is_action_pressed("jump") or (auto and trank < 40.0 and (wer == "" or randf() < fehler * 0.02))
	if sp and not _sprung_alt and schluckt <= 0.0:
		_schluck(wer)
	_sprung_alt = sp and not auto
	if schluckt > 0.0:
		schluckt -= dt
		if wer != "" and not _ertappt:
			_ertappt = true
			gesehen += 1
			_auffallen(18.0)
			g.ui.toast("%s hat den Schluck gesehen!" % wer, 2.0)
	_hud_neu()

var _ertappt := false
func _schluck(_wer_da: String) -> void:
	if trank > 85.0:
		g.ui.toast("Noch nicht. Das Zeug schmeckt nach Socke.", 1.6)
		return
	if schlucke <= 0:
		g.ui.toast("Die Flasche ist LEER.", 1.6)
		return
	schlucke -= 1
	schluckt = 0.9
	_ertappt = false
	trank = minf(100.0, trank + 72.0)
	if gestalt == 1:
		gestalt = 0
	g.audio.play("roecheln", -14.0, 1.7)

func _auffallen(v: float) -> void:
	verdacht = minf(100.0, verdacht + v * g.schwer(0.7, 1.3))
	verd_max = maxf(verd_max, verdacht)

# Zu auffällig: Dumbledore hilft aus, einmal unauffällig, dann weniger
func _geplatzt() -> void:
	geplatzt += 1
	laeuft = false
	verdacht = 45.0
	trank = 100.0
	gestalt = 0
	g.audio.play("alert", -6.0)
	await _sag([["erzaehler", "Alle starren den Neuen an. Dann geht die Tür auf."], ["dumbledore", "Ah, da ist ja der junge Mr. Besen! Er hat Haarausfall. Das ist in der Familie. Weitermachen!"], ["gus", "(Woher WEISS der …?)"]])
	laeuft = true

# ---------------------------------------------------------------- Anzeige
func _hud_an() -> void:
	_hud_weg()
	var ui: GameUI = g.ui
	_hud = Control.new()
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.full.add_child(_hud)
	var kopf := PanelContainer.new()
	kopf.add_theme_stylebox_override("panel", ui.dark(0.78))
	kopf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(kopf, Control.PRESET_TOP_LEFT, 24, 128, 374, 236)      # rechts oben steht die Aufgabe
	_hud.add_child(kopf)
	var v := VBoxContainer.new()
	kopf.add_child(v)
	for e in [["Vielsaft", Color(0.55, 0.75, 0.25)], ["Verdacht", Color(0.90, 0.35, 0.20)]]:
		var h := HBoxContainer.new()
		var l: Label = ui.lbl(20, (e[1] as Color).lightened(0.35), ui.font_b)
		l.text = e[0]
		l.custom_minimum_size.x = 100
		h.add_child(l)
		var b := ProgressBar.new()
		ui.balken(b, e[1])
		b.custom_minimum_size = Vector2(210, 15)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(b)
		v.add_child(h)
		if _b_trank == null or not is_instance_valid(_b_trank) or e[0] == "Vielsaft":
			_b_trank = b
		else:
			_b_verd = b
	_l_schluck = ui.lbl(18, Color(0.94, 0.88, 0.72), ui.font_i)
	v.add_child(_l_schluck)
	_hud_neu()

func _hinweis(t: String, sec: float) -> void:      # unten, damit die Tafel lesbar bleibt
	var l: Label = g.ui.lbl(23, Color(1.0, 0.94, 0.78), g.ui.font_b)
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	g.ui.place(l, Control.PRESET_CENTER_BOTTOM, -640, -172, 640, -138)
	_hud.add_child(l)
	var tw := l.create_tween()
	tw.tween_interval(sec)
	tw.tween_property(l, "modulate:a", 0.0, 0.4)
	tw.tween_callback(l.queue_free)

func _hud_neu() -> void:
	if _hud == null or not is_instance_valid(_hud):
		return
	_b_trank.value = trank
	g.ui.balken_farbe(_b_trank, Color(0.55, 0.75, 0.25) if trank > 24.0 else (Color(0.95, 0.75, 0.2) if fmod(uhr_echt(), 0.5) > 0.25 else Color(0.9, 0.3, 0.1)))
	_b_verd.value = verdacht
	_l_schluck.text = "%s: heimlicher Schluck (noch %d)" % [taste("jump"), schlucke]

func uhr_echt() -> float:
	return Time.get_ticks_msec() / 1000.0

func _hud_weg() -> void:
	if _hud and is_instance_valid(_hud):
		_hud.queue_free()
	_hud = null

# ---------------------------------------------------------------- Der Tag
func _schultag() -> void:
	pk = {}; uhr = 0.0; trank = 100.0; verdacht = 0.0; verd_max = 0.0; schlucke = 5; schluckt = 0.0; gesehen = 0; geplatzt = 0; vertrauen = 0; gestalt = 2; laeuft = false; frei = false; _flacker = 0.0
	g._set_sky("day")
	g.dark_level = false
	g.no_switch = true
	g.cat_pinned = true
	g.filch.no_jump = true
	g.filch.set_lantern_mode(3)
	g.control_lock = true
	await g.ui.fade(1.0, 0.3)
	g.ui.show_hud(false)
	ich = _wer("ich", "n_argus", _w(Vector3(0, 0, -62)), 0.0, "")
	halb = _wer("halb", "n_halb", _w(Vector3(0, 0, -62)), 0.0, "")
	for n: Npc in [ich, halb]:
		n.manual = true
		n.auto_anim = false
		n.ground = Callable()
		n.set_solid(false)
		n.set_map("", false)
		n.visible = false
	if nur == "" or "0" in nur:
		await _verwandlung()
		await _hutprobe()
	else:
		gestalt = 0
	if nur == "" or "1" in nur:
		await _zauberkunst()
	if nur == "" or "2" in nur:
		await _zaubertraenke()
	if nur == "" or "3" in nur:
		await _pause()
	if nur == "" or "4" in nur:
		await _nacht()
	await _morgen()
	await _ende()

func _verwandlung() -> void:
	var ui: GameUI = g.ui
	g.place_actor(g.filch, _w(Vector3(-0.7, 0, -62.4)), PI)
	g.place_actor(g.cat, _w(Vector3(0.75, 0, -62.6)), PI)
	g.cat.visible = true
	g.cat.frozen = true
	var fl := _ding(HdProps.make("Phiole_Blut", Vector3.ZERO, 0.0, { "scale": 1.5 }), _w(Vector3(-0.35, 0.825, -63.72)))
	var mb: BaseMaterial3D = HdProps.material("Drachenblut").duplicate()      # Vielsafttrank ist nicht rot, sondern Schlamm
	mb.albedo_color = Color(0.17, 0.15, 0.05)
	for q in ([fl] if fl is MeshInstance3D else []) + fl.find_children("*", "MeshInstance3D", true, false):
		(q as MeshInstance3D).set_surface_override_material(0, mb)
	fl.rotation.y = 0.4
	await ui.show_card("Bonusgeschichte", "Der Neue", "November 1995. Montag, kurz vor acht.", 3.6 if not schnell else 0.1)
	g.cine_begin()
	g.cine_shot(_w(Vector3(-2.5, 1.7, -61.6)), _w(Vector3(-0.1, 1.45, -64.6)), 46.0)
	ui.fade(0.0, 0.6)
	await _sag([["filch", "Elf Erstklässler. ELF. Alle haben sich in den Flur übergeben. Pünktlich zum Unterrichtsbeginn. Und alle sind danach kerngesund wieder rausgehüpft."],
		["filch", "Irgendwer verfüttert denen Kotzpastillen. Aber redet einer mit mir? Mit dem HAUSMEISTER redet keiner."], ["norris", "Miau."], ["filch", "Du natürlich schon, meine Süße."]])
	g.cine_shot(_w(Vector3(0.2, 1.35, -62.9)), _w(Vector3(-0.4, 0.85, -63.75)), 38.0)
	await _sag([["filch", "Vielsafttrank. Konfisziert 1992, Mädchenklo, erster Stock. Drei Jahre im Schrank gereift. Fehlt nur ein Haar von einem Kind."],
		["filch", "Und da hab ich nur EINS. Mutters Medaillon. Babylocke, Argus. Hat sie aufgehoben. Für den Tag, an dem der Brief aus Hogwarts kommt."], ["erzaehler", "Der Brief kam nicht."], ["filch", "… Prost."]])
	g.cine_shot(_w(Vector3(0.5, 1.68, -64.5)), _w(Vector3(-0.7, 1.56, -62.4)), 34.0)
	g.audio.play("roecheln", -4.0, 0.9)
	await _warte(1.2)
	await _sag([["filch", "Schmeckt nach Socke. Nach MEINER Socke. Warum krib… kribbelt … HÖRGL"]])
	await ui.fade(1.0, 0.15)
	for i in 5:
		g.audio.play(["splat", "quietsch", "roecheln", "splat", "whoosh"][i], -6.0, 0.7 + i * 0.22)
		await _warte(0.28)
	gestalt = 0
	g.filch.model.visible = false
	ich.global_position = _w(Vector3(-0.7, 0, -62.4))
	ich.yaw = PI
	ich.auto_anim = true
	ich.rig.idle_type = "look"
	fl.queue_free()
	dinge.erase(fl)
	g.cine_shot(_w(Vector3(0.1, 1.30, -64.0)), _w(Vector3(-0.7, 1.12, -62.4)), 36.0)
	await ui.fade(0.0, 0.5)
	await _sag([["gus", "Meine Hände. Da sind ja gar keine FLECKEN drauf. Mein Rücken … tut nicht WEH."], ["norris", "…"], ["norris", "MIAU?!"], ["gus", "Ich bin’s, mein Schatz! Nur … kürzer."],
		["erzaehler", "Argus Filch, elf Jahre alt. So hat er ausgesehen, in dem Sommer, als er jeden Morgen am Fenster stand und auf eine Eule wartete."], ["gus", "Genug geglotzt. Ich hab einen Fall zu lösen."]])
	ich.auto_anim = false
	await ui.fade(1.0, 0.3)
	g.cine_end()
	ui.show_hud(false)
	g.control_lock = true

func _hutprobe() -> void:
	var ui: GameUI = g.ui
	g.cat.visible = false
	var h: Npc = annex.headmaster
	g.place_actor(g.filch, _w(Vector3(50.4, 0.05, -5.5)), PI / 2)
	ich.global_position = _w(Vector3(50.7, 0, -5.5))
	ich.yaw = PI / 2
	ich.auto_anim = true
	ich.rig.idle_type = ""
	for n in annex.find_children("*", "MeshInstance3D", true, false):     # der Hut liegt sonst auf dem Regal
		if (n as MeshInstance3D).global_position.distance_to(_w(Vector3(54.68, 2.325, -1.4))) < 0.1:
			n.visible = false
			_hut = n
	g.cine_begin()
	g.cine_shot(_w(Vector3(49.0, 1.9, -7.4)), _w(Vector3(52.6, 1.3, -5.2)), 48.0)
	await _warte(0.2)
	await ui.fade(0.0, 0.5)
	await _sag([["dumbledore", "Ein neuer Schüler! Im November! Wie erfrischend. Und du heißt?"], ["gus", "Ar… Au… GUS. Gus …"], ["erzaehler", "In der Ecke steht ein Besen."], ["gus", "… Besen. Gus Besen."],
		["dumbledore", "Wie der Besen."], ["gus", "Wie der Besen."], ["dumbledore", "Ein alter, ehrlicher Name. Setz doch mal den Hut auf, Gus."]])
	var hu := HdProps.make("Sprechender_Hut", Vector3.ZERO, 0.0, { "scale": 0.92 })
	ich.am_kopf(hu, Vector3(0, 0.055, -0.045))
	g.cine_shot(_w(Vector3(52.3, 1.45, -4.6)), _w(Vector3(50.7, 1.28, -5.5)), 40.0)
	g.audio.play("whoosh", -12.0, 0.8)
	await _sag([["hut", "Hmmm. Schwierig. SEHR schwierig. Elf Jahre alt … und zugleich … dreiundsechzig? Und hier drin: kein Funke Magie. Nicht EINER. Nicht mal Staub von einem Funken."], ["gus", "(Sag’s nicht. Sag’s nicht. Sag’s nicht.)"],
		["hut", "Aber Fleiß! Meine Güte. Und Treue. Zu einer Schule, die dich nie eingeladen hat. Und zu einer … Katze?"], ["gus", "(Zu der VOR ALLEM.)"], ["hut", "Weißt du, Junge, ich warte seit fünfzig Jahren auf dich."], ["hut", "HUFFLEPUFF!"]])
	g.audio.play("applaus_wenig", -14.0)
	g.cine_shot(_w(Vector3(50.0, 1.75, -4.1)), _w(Vector3(52.9, 1.35, -5.5)), 38.0)
	await _sag([["dumbledore", "Willkommen in Hogwarts, Gus. Du hast jetzt Zauberkunst."], ["dumbledore", "Ach, und Gus? Der Hausmeister heute Morgen ist leider krank. Falls dir also irgendwo Schmutz auffällt: Lass ihn einfach LIEGEN."], ["gus", "…"], ["gus", "Das schaff ich nie."]])
	await ui.fade(1.0, 0.4)
	hu.queue_free()
	if _hut and is_instance_valid(_hut):
		_hut.visible = true
	h.talking_until = 0.0
	g.cine_end()
	ui.show_hud(false)
	g.control_lock = true

# ---------------------------------------------------------------- Eine Schulstunde: alle setzen sich
func _setzen(lehrer: String, datei: String, nm: String, p: Vector3) -> Npc:
	for e in BANK:
		var n: Npc = _wer(e[0], "n_" + e[0] if e[0].length() > 2 else e[0], _w(Vector3(e[1] + 0.62, 0, e[2])), -PI / 2, e[0])
		n.manual = true
		n.set_solid(false)
		n.ground = Callable()
		n.rig.sit = 1.0
		n.rig.seat_h = 0.47
	for n: Npc in [ich, halb]:
		n.global_position = _w(PULT + Vector3(0.62, 0, 0))
		n.yaw = -PI / 2
		n.rig.sit = 1.0
		n.rig.seat_h = 0.47
		n.rig.crouch = 0.0
		n.auto_anim = true
	g.place_actor(g.filch, _w(Vector3(113.0, 0.05, -11.0)), PI)
	g.place_actor(g.cat, _w(Vector3(113.2, 0.05, -12.0)), PI)
	g.cat.visible = false
	g.filch.model.visible = false
	var l := _wer(lehrer, datei, _w(p), PI / 2, nm)
	l.manual = true
	l.ground = Callable()
	l.set_solid(false)
	return l

func _stundenende() -> void:
	laeuft = false
	schaut = Callable()
	_hud_weg()
	for k in ["tilly", "oskar", "bea", "s6", "s2", "flitwick", "snape"]:
		if leute.has(k):
			leute[k].queue_free()
			leute.erase(k)
	for d in dinge:
		if is_instance_valid(d):
			d.queue_free()
	dinge.clear()
	_federn.clear()
	_kessel.clear()
	tafel3.text = ""
	for n: Npc in [ich, halb]:
		n.rig.sit = 0.0
		n.rig.idle_type = ""
		n.auto_anim = false

func _pult_blick() -> void:
	g.cine_shot(_w(Vector3(109.15, 2.12, -14.55)), _w(Vector3(104.4, 1.28, -15.95)), 50.0)

func _auf(e: Array, dy := 0.82) -> Vector3:
	return _w(Vector3(e[1], dy, e[2]))

# ---------------------------------------------------------------- Zauberkunst: die Feder am Faden
func _zauberkunst() -> void:
	var ui: GameUI = g.ui
	var fw := _setzen("flitwick", "g_flitwick", "Professor Flitwick", Vector3(104.0, 0.80, -15.0))
	for i in 4:
		_ding(HdProps.make("Buecherstapel", Vector3.ZERO, i * 0.7, { "scale": 1.7 - i * 0.12 }), _w(Vector3(104.0, 0.16 + 0.0 + i * 0.16, -15.0)))
	tafel3.position.x = -0.78
	tafel3.text = "WINGARDIUM LEVIOSA\n\nHandgelenk locker!\nNicht: „LeviosAAA“"
	for e in [["ich", PULT.x, PULT.z]] + BANK:
		var fe := _ding(HdProps.make("Feder_Weiss", Vector3.ZERO, 0.6, { "scale": 1.7 }), _auf(e))
		_federn.append(fe)
	var gold := _ding(HdProps.make("Feder_Weiss", Vector3.ZERO, 0.6, { "scale": 1.9 }), _w(Vector3(104.9, 1.2, -16.2)))
	var faden := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 0.0018
	cy.bottom_radius = 0.0018
	cy.height = 1.0
	faden.mesh = cy
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(1, 1, 1, 0.45)
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	faden.material_override = fm
	_ding(faden, _auf(["", PULT.x, PULT.z]))
	await ui.show_card("Erste Stunde", "Zauberkunst", "Professor Flitwick. Heute: Schweben lassen.", 2.6 if not schnell else 0.1)
	g.cine_begin()
	g.cine_shot(_w(Vector3(107.4, 2.0, -13.0)), _w(Vector3(103.9, 1.4, -15.2)), 46.0)
	ui.fade(0.0, 0.5)
	await _sag([["flitwick", "Ein Neuer! Herein, herein! Setz dich, Junge, wir lassen gerade Federn schweben! Einfach wutschen und WEDELN!"], ["oskar", "Psst. Neuer. Ich hab letzte Woche meine Augenbrauen angezündet."], ["gus", "(Wutschen kann ich. Jeden Tag. Mit dem Mopp.)"],
		["erzaehler", "Zaubern kann Filch nicht. Aber er hat Angelschnur in der Tasche, über ihm ist ein Balken, und Fäden ziehen kann er."]])
	_pult_blick()
	ui.letterbox(false, 0.1)
	_hud_an()
	var bar := _hoehe_bauen()
	_hinweis("%s oder linke Maustaste: am Faden ziehen. Bleib auf Flitwicks Höhe. Wenn er HERSCHAUT: loslassen!" % taste("interact"), 6.0)
	schaut = func(): return "Flitwick" if _blick == 2 else ""
	laeuft = true
	var h := 0.0
	var hv := 0.0
	var t := 0.0
	var gut := 0.0
	var dauer := 42.0
	_blick = 0
	var bt := 7.0
	var gewarnt := false
	var glanz := StandardMaterial3D.new()
	glanz.albedo_color = Color(1.0, 0.80, 0.35)
	glanz.emission_enabled = true
	glanz.emission = Color(1.0, 0.6, 0.15)
	glanz.emission_energy_multiplier = 0.5
	glanz.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in gold.mesh.get_surface_count() if gold is MeshInstance3D else 0:
		gold.set_surface_override_material(i, glanz)
	while t < dauer:
		await g.get_tree().process_frame
		var dt := minf(g.get_process_delta_time(), 0.05)
		if g.state != "play":
			continue
		if verdacht >= 100.0:
			await _geplatzt()
		t += dt
		var ziel := clampf(0.48 + 0.30 * sin(t * 0.62 - 1.2) + 0.12 * sin(t * 1.55), 0.10, 0.92) * minf(1.0, t / 3.0)
		bt -= dt
		if bt <= 0.0:
			match _blick:
				0:
					_blick = 1
					bt = 1.25 * g.schwer(1.35, 0.8)
					fw.say_bubble("Und wie läuft es …", 1.6)
				1:
					_blick = 2
					bt = 1.5
					fw.say_bubble("… beim NEUEN?", 1.6)
				2:
					_blick = 0
					bt = randf_range(5.0, 8.0)
		fw.yaw = lerp_angle(fw.yaw, [2.2, 1.75, 1.95][_blick] if _blick != 1 else 1.75, minf(1.0, dt * 5.0))
		var zug: bool = Input.is_action_pressed("interact") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		if auto:
			zug = h + hv * 0.35 < ziel + (0.0 if _blick == 0 else 0.10) and _blick != 2
			if randf() < fehler * 0.3:
				zug = not zug
		if zug and _blick == 2:
			_auffallen(26.0 * dt)
			if not gewarnt:
				gewarnt = true
				ui.toast("Er sieht den FADEN! Loslassen!", 1.6)
		hv += ((2.1 if zug else -0.85) - hv * 2.2) * dt
		h += hv * dt
		if h < 0.0 or h > 1.0:
			h = clampf(h, 0.0, 1.0)
			hv = 0.0
		var drin: bool = absf(h - ziel) < 0.15 * g.schwer(1.35, 0.8)
		if drin and t > 2.0:
			gut += dt
		_hoehe_neu(bar, h, ziel, drin)
		var p0 := _auf(["", PULT.x, PULT.z])
		_federn[0].global_position = p0 + Vector3(sin(t * 1.3) * 0.02, 0.03 + h * 1.15, cos(t) * 0.02)
		_federn[0].rotation = Vector3(sin(t * 1.1) * 0.15, 0.6 + sin(t * 0.7) * 0.3, sin(t * 1.7) * 0.12)
		var oben := _w(Vector3(PULT.x, 4.35, PULT.z))
		var l: float = oben.y - _federn[0].global_position.y
		faden.global_position = Vector3(oben.x, oben.y - l / 2.0, oben.z)
		faden.scale.y = l
		faden.visible = true
		ich.rig.idle_type = "talk" if zug else "listen"
		halb.rig.idle_type = ich.rig.idle_type
		gold.global_position = _w(Vector3(104.9, 0.85 + ziel * 1.15, -16.4))
		for i in range(1, _federn.size()):
			var q: float = [0.0, 0.75, 0.05, 0.9, 0.4, 0.3][i]
			_federn[i].global_position = _auf(BANK[i - 1], 0.83) + Vector3(0, maxf(0.0, q * (0.7 + 0.3 * sin(t * (0.8 + i * 0.13) + i))), 0)
			_federn[i].rotation.z = sin(t + i) * 0.2 * q
	laeuft = false
	bar.get_parent().queue_free()
	var a := clampf((gut / (dauer - 2.0) - 0.12) / 0.60, 0.0, 1.0)
	pk["Zauberkunst"] = int(round(20.0 * a))
	_hud_weg()
	ich.rig.idle_type = ""
	g.cine_shot(_w(Vector3(105.0, 1.65, -14.4)), _w(Vector3(107.0, 1.12, -16.0)), 40.0)
	if a >= 0.5:
		g.audio.play("applaus_wenig", -10.0)
		await _sag([["flitwick", "Seht ihr das?! SEHT ihr das?! Wie von einer unsichtbaren Schnur gezogen! ZEHN PUNKTE FÜR HUFFLEPUFF!"], ["gus", "…"], ["gus", "Zehn … für mich?"], ["erzaehler", "In fünfundzwanzig Jahren hat Filch ungefähr neunhundert Mal dafür gesorgt, dass jemand Punkte VERLIERT. Bekommen hat er noch nie welche."],
			["tilly", "Alles gut? Du hast da was im Auge."], ["gus", "Das ist STAUB. Hier wischt ja keiner!"]])
	else:
		await _sag([["flitwick", "Nun ja! Sie hat sich BEWEGT! Das ist mehr, als Mr. Kesselflick von seinen Augenbrauen sagen kann!"], ["oskar", "Die wachsen schon wieder!"], ["flitwick", "Zwei Punkte für Hufflepuff. Fürs Mitmachen."], ["gus", "Zwei. … ZWEI!"], ["erzaehler", "So glücklich war noch nie jemand über zwei Punkte."]])
	await ui.fade(1.0, 0.4)
	g.cine_end()
	ui.show_hud(false)
	g.control_lock = true
	_stundenende()

var _blick := 0
# Höhenanzeige neben dem Pult: grünes Feld = Flitwicks Feder, Strich = die eigene
func _hoehe_bauen() -> Control:
	var ui: GameUI = g.ui
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", ui.dark(0.7))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(p, Control.PRESET_CENTER_LEFT, 60, -220, 116, 220)
	_hud.add_child(p)
	var c := Control.new()
	c.custom_minimum_size = Vector2(30, 410)
	p.add_child(c)
	for f in [Color(0.45, 0.75, 0.30, 0.75), Color(1, 1, 1)]:
		var r := ColorRect.new()
		r.color = f
		c.add_child(r)
	return c

func _hoehe_neu(c: Control, h: float, ziel: float, drin: bool) -> void:
	var H := c.size.y
	var halbe := 0.15 * float(g.schwer(1.35, 0.8)) * H
	var f: ColorRect = c.get_child(0)
	var s: ColorRect = c.get_child(1)
	var y0 := maxf(0.0, H * (1.0 - ziel) - halbe)
	f.position = Vector2(0, y0)
	f.size = Vector2(c.size.x, minf(H, H * (1.0 - ziel) + halbe) - y0)
	f.color = Color(0.50, 0.85, 0.32, 0.9) if drin else Color(0.55, 0.60, 0.35, 0.6)
	s.position = Vector2(-4, H * (1.0 - h) - 4)
	s.size = Vector2(c.size.x + 8, 8)

# ---------------------------------------------------------------- Zaubertränke: Rezept merken, bevor Snape es wegwischt
func _zaubertraenke() -> void:
	var ui: GameUI = g.ui
	var sn := _setzen("snape", "g_snape", "Professor Snape", Vector3(103.3, 0.16, -13.3))
	for e in [["ich", PULT.x, PULT.z]] + BANK:
		var k := _ding(HdProps.make("Kessel", Vector3.ZERO, 0.0, { "scale": 0.40 }), _auf(e, 0.815))
		var b := _ding(HdProps.make("Kessel_Gebraeu", Vector3.ZERO, 0.0, { "scale": 0.40 }), _auf(e, 0.815))
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.30, 0.34, 0.20)
		m.roughness = 0.12
		m.emission_enabled = true
		m.emission = Color(0.10, 0.14, 0.05)
		b.material_override = m
		_kessel.append([k, b, m])
	for i in 5:
		var gl := _ding(HdProps.make("Einmachglas", Vector3.ZERO, i, { "scale": 0.62 }), _auf(["", PULT.x + 0.17, PULT.z + (i - 2) * 0.17 + (0.0)], 0.815) + Vector3(0, 0, 0.0))
		gl.visible = i != 2
	await ui.show_card("Zweite Stunde", "Zaubertränke", "Professor Snape. Im Ausweichraum, der Kerker steht unter Wasser.", 2.6 if not schnell else 0.1)
	g.cine_begin()
	g.cine_shot(_w(Vector3(106.2, 1.55, -14.9)), _w(Vector3(103.3, 1.65, -13.4)), 40.0)
	ui.fade(0.0, 0.5)
	await _sag([["snape", "Ein … Neuer. Mr. … Besen. Wie überaus passend. Dann kehren Sie doch gleich vor Ihrer eigenen Tür und holen einen Kessel."], ["snape", "Heute: der Fleckenlöser-Trunk. Das Rezept steht genau so lange an der Tafel, wie ich Geduld habe."], ["gus", "(Das ist PUTZMITTEL! Das ist einfach nur PUTZMITTEL!)"]])
	_pult_blick()
	ui.letterbox(false, 0.1)
	_hud_an()
	laeuft = true
	var tafelt := { "wach": false }
	schaut = func(): return "Snape" if tafelt.wach else ""
	var richtig := 0
	var alle := 0
	var karten := _zutaten_bauen()
	for runde in 3:
		var n: int = 3 + runde
		var rez: Array = []
		for i in n:
			var z := randi() % 5
			while i > 0 and rez[i - 1] == z:
				z = randi() % 5
			rez.append(z)
		tafelt.wach = false
		sn.yaw = -PI / 2
		sn.rig.idle_type = "wand"
		var s := "FLECKENLÖSER  %d/3\n" % (runde + 1)
		for i in n:
			s += "%d. %s\n" % [i + 1, ZUTAT[rez[i]][0]]
		tafel3.text = s
		tafel3.position.x = 0.15      # Snape steht links
		g.audio.play("ink", -10.0, 1.2)
		_hinweis("Merken! Snape schreibt, also schaut er nicht her.", 2.6)
		karten.modulate.a = 0.35
		var t: float = (2.6 + n * 0.85) * g.schwer(1.45, 0.75)
		while t > 0.0:
			await g.get_tree().process_frame
			if g.state == "play":
				t -= minf(g.get_process_delta_time(), 0.05)
		tafel3.text = "…"
		g.audio.play("whoosh", -12.0, 1.4)
		sn.rig.idle_type = "arms"
		karten.modulate.a = 1.0
		_hinweis("Jetzt brauen, in der richtigen Reihenfolge: Zutaten mit %s." % ("L-Stick wählen, X nimmt" if Pad.an else "1 bis 5 in den Kessel"), 3.0)
		var wt := 2.0
		var i := 0
		var ok := true
		while i < n:
			var z := await _zutat(karten, rez[i], func(dt: float):
				wt -= dt
				if wt <= 0.0:
					tafelt.wach = not tafelt.wach
					wt = randf_range(2.2, 3.6)
				sn.yaw = lerp_angle(sn.yaw, 1.95 if tafelt.wach else 0.9, minf(1.0, dt * 4.0)))
			alle += 1
			if z == rez[i]:
				richtig += 1
				_blubb(ZUTAT[z][1])
				g.audio.play("splat", -14.0, 1.3 + i * 0.08)
			else:
				ok = false
				_blubb(Color(0.12, 0.10, 0.10))
				g.audio.play("fail", -8.0)
				_auffallen(8.0)
				sn.say_bubble(["Das war FALSCH, Besen.", "Zehn Punkte Abz… ach, Sie haben ja keine.", "Riecht nach Versagen."][runde], 2.4)
				alle += n - i - 1
				break
			i += 1
		if ok:
			g.audio.play("success", -10.0)
			sn.say_bubble(["… Zufall.", "Hm.", "Wer hat Ihnen das BEIGEBRACHT?"][runde], 2.4)
		await _warte(1.6)
		if verdacht >= 100.0:
			await _geplatzt()
	laeuft = false
	karten.queue_free()
	_hud_weg()
	var a := float(richtig) / maxf(1.0, alle)
	pk["Zaubertränke"] = int(round(16.0 * a))
	# Oskars Kessel kocht über
	tafelt.wach = false
	var ok2: Array = _kessel[2]
	(ok2[2] as StandardMaterial3D).albedo_color = Color(0.3, 0.75, 0.2)
	(ok2[2] as StandardMaterial3D).emission = Color(0.15, 0.5, 0.05)
	g.cine_shot(_w(Vector3(108.6, 1.75, -16.7)), _w(Vector3(106.2, 0.95, -18.2)), 44.0)
	g.audio.play("zischen", -6.0)
	var lache := _lache(Color(0.07, 0.17, 0.035), _w(Vector3(106.9, 0.012, -17.5)), 0.7)
	await _sag([["oskar", "Äh. Meins … meins WÄCHST."], ["erzaehler", "Giftgrüner Schaum läuft über das Pult. Über die Kante. Auf den BODEN."], ["snape", "Kesselflick. Wie immer. Niemand bewegt sich. Das macht der Hausmeister."], ["gus", "(Der Hausmeister ist KRANK.)"]])
	var c: int = await g.choose("Auf dem Boden breitet sich eine Pfütze aus.", ["Aufspringen und wischen", "Sitzen bleiben. Ganz ruhig. Sitzen bleiben."], "Ein normaler Junge würde sitzen bleiben.", false)
	g.control_lock = true
	if c == 0:
		_auffallen(14.0)
		vertrauen += 2
		pk["Zaubertränke"] += 4
		ich.rig.sit = 0.0
		ich.global_position = _w(Vector3(107.3, 0, -17.0))
		ich.yaw = PI + 0.5
		ich.wischt(true)
		for i in 3:
			g.audio.play("mop", -4.0, 0.95 + i * 0.05)
			await _warte(0.5)
			lache.scale = Vector3.ONE * (0.66 - i * 0.3)
		lache.visible = false
		ich.wischt(false)
		await _sag([["gus", "NICHT AUF DEN BODEN! Erst Essig, dann kaltes Wasser, und immer von AUSSEN nach INNEN, wie oft muss ich das noch …"], ["gus", "… sagt meine Oma. Immer."], ["snape", "Mr. Besen. Sie haben gerade freiwillig einen Boden gewischt."], ["snape", "Fünf Punkte für Hufflepuff. Und wenn Sie jemandem davon erzählen, zehn Abzug."], ["oskar", "Du hast mich GERETTET. Willst du in der Pause bei uns sitzen?"]])
	else:
		pk["Zaubertränke"] += 1
		await _sag([["erzaehler", "Filch bleibt sitzen. Sein linkes Auge zuckt. Seine Finger krallen sich in die Tischkante. Eine einzelne Träne läuft."], ["bea", "Ist dir schlecht?"], ["gus", "Es zieht in die FUGEN. Es zieht in die FUGEN!"], ["tilly", "Du bist komisch. Komm in der Pause zu uns."]])
	await ui.fade(1.0, 0.4)
	g.cine_end()
	ui.show_hud(false)
	g.control_lock = true
	_stundenende()

func _lache(c: Color, p: Vector3, r: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = r
	cy.bottom_radius = r * 1.05
	cy.height = 0.012
	mi.mesh = cy
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.08
	mi.material_override = m
	_ding(mi, p)
	return mi

func _blubb(c: Color) -> void:
	var m: StandardMaterial3D = _kessel[0][2]
	var tw: Tween = g.create_tween()
	tw.tween_property(m, "albedo_color", c, 0.4)
	tw.parallel().tween_property(m, "emission", c * 0.35, 0.4)

func _zutaten_bauen() -> HBoxContainer:
	var ui: GameUI = g.ui
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 14)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(h, Control.PRESET_CENTER_BOTTOM, -520, -104, 520, -26)
	_hud.add_child(h)
	for i in 5:
		var p := PanelContainer.new()
		p.custom_minimum_size = Vector2(190, 70)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(p)
		var v := VBoxContainer.new()
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(v)
		var l: Label = ui.lbl(21, Color(0.20, 0.10, 0.05), ui.font_b)
		l.text = "[%d]  %s" % [i + 1, ZUTAT[i][0]]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
		var r := ColorRect.new()
		r.color = ZUTAT[i][1]
		r.custom_minimum_size = Vector2(0, 14)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(r)
	return h

# Eine Zutat wählen: 1 bis 5, oder mit Links/Rechts und Benutzen
func _zutat(karten: HBoxContainer, soll: int, je: Callable) -> int:
	var alt := {}
	for i in 5:
		alt[i] = Input.is_physical_key_pressed(KEY_1 + i)
	var e_alt := Input.is_action_pressed("interact")
	var x_alt := true
	var warte := randf_range(0.3, 0.8)
	while true:
		await g.get_tree().process_frame
		var dt := minf(g.get_process_delta_time(), 0.05)
		if g.state != "play":
			continue
		je.call(dt)
		for i in 5:
			var sb: StyleBoxFlat = g.ui.parchment(0.96)
			if i == wahl:
				sb.bg_color = Color(1.0, 0.88, 0.55)
				sb.border_color = Color(0.6, 0.2, 0.08)
				sb.set_border_width_all(3)
			karten.get_child(i).add_theme_stylebox_override("panel", sb)
		if auto:
			warte -= dt
			if warte < 0.0:
				return soll if randf() > fehler * 0.25 else randi() % 5
		for i in 5:
			var d := Input.is_physical_key_pressed(KEY_1 + i)
			if d and not alt[i]:
				wahl = i
				return i
			alt[i] = d
		var x := Input.get_axis("move_l", "move_r")
		if absf(x) > 0.5 and not x_alt:
			wahl = posmod(wahl + int(signf(x)), 5)
		x_alt = absf(x) > 0.5
		var e := Input.is_action_pressed("interact")
		if e and not e_alt:
			return wahl
		e_alt = e
	return 0

var wahl := 2

# ---------------------------------------------------------------- Pause im Hof
func _pause() -> void:
	var ui: GameUI = g.ui
	gestalt = 0
	frei = true
	trank = maxf(trank, 60.0)
	g.place_actor(g.filch, Vector3(0, 0.05, -24.0), 0.0)
	g.filch.no_jump = true
	g.cat.visible = true
	g.cat.frozen = true
	g.place_actor(g.cat, NORRIS, PI)
	for e in [["tilly", Vector3(1.9, 0, -11.2), -2.6], ["oskar", Vector3(2.7, 0, -12.2), -2.0], ["bea", Vector3(2.2, 0, -10.2), -2.6], ["s6", Vector3(5.0, 0, 12.0), 1.0], ["s2", Vector3(6.1, 0, 12.6), -2.0], ["s5", Vector3(-9.5, 0, -8.0), 0.6]]:
		var n := _wer(e[0], "n_" + e[0] if e[0].length() > 2 else e[0], e[1], e[2], { "tilly": "Tilly Butterblum", "oskar": "Oskar Kesselflick", "bea": "Bea Mohnfeld" }.get(e[0], "Schüler"))
		n.rig.idle_type = ["talk", "listen", "look"][leute.size() % 3]
	var fr := _wer("fred", "fred", TWINS, 0.6, "Fred Weasley")
	var ge := _wer("george", "george", TWINS + Vector3(0.95, 0, 0.35), -0.4, "George Weasley")
	fr.rig.idle_type = "arms"
	ge.rig.idle_type = "look"
	_ding(HdProps.make("Naschschachtel", Vector3.ZERO, 0.5), TWINS + Vector3(0.5, 0.45, 0.75))
	_ding(HdProps.make("Hocker", Vector3.ZERO), TWINS + Vector3(0.5, -0.01, 0.75))
	await ui.show_card("Große Pause", "Der Schulhof", "Zwanzig Minuten Freiheit.", 2.4 if not schnell else 0.1)
	ui.show_hud(true)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	_hud_an()
	schaut = _wer_guckt
	await ui.fade(0.0, 0.5)
	g.control_lock = false
	laeuft = true
	await _norris()
	await _butterbrot()
	await _zwillinge()
	laeuft = false
	_hud_weg()
	await ui.fade(1.0, 0.4)
	for k in leute.keys():
		if not k in ["ich", "halb"]:
			leute[k].queue_free()
			leute.erase(k)
	for d in dinge:
		if is_instance_valid(d):
			d.queue_free()
	dinge.clear()
	g.control_lock = true
	ui.show_hud(false)

# Im Freien: Wer steht nah genug und schaut her?
func _wer_guckt() -> String:
	var p: Vector3 = g.filch.global_position
	for k in leute:
		if k in ["ich", "halb"]:
			continue
		var n: Npc = leute[k]
		var d := p - n.global_position
		d.y = 0
		if d.length() < 5.5 and Vector3(sin(n.yaw), 0, cos(n.yaw)).dot(d.normalized()) > 0.25:
			return n.map_name if n.map_name != "" else "Jemand"
	return ""

# Hinlaufen lassen (im Test: hinstellen)
func _geh_hin(p: Vector3, label: String, text: String) -> void:
	var z := { "da": false }
	_tafel(text)
	_marke("ziel", p, 2.4)
	var it := _it({ "pos": p + Vector3.UP * 0.5, "r": 2.0, "immer": true, "label": label, "on_done": func(): z.da = true })
	var w := 0.0
	while not z.da:
		var dt: float = await _bild()
		w += dt
		if auto and w > 1.5:
			g.filch.global_position = p + Vector3(0.9, 0.05, -0.9)
			z.da = true
		if verdacht >= 100.0:
			await _geplatzt()
		if g.filch.speed > 3.4 and g.cat.visible and g.filch.global_position.distance_to(g.cat.global_position) < 9.0 and uhr - _fauch > 3.0:
			_fauch = uhr
			_auffallen(9.0)
			g.audio.play("meow", -2.0, 0.7)
			g.ui.toast("NICHT RENNEN! Mrs. Norris hat dich im Visier. Von DIR hat sie das gelernt.", 2.6)
	_weg(it)
	_marke_weg("ziel")

var _fauch := -9.0

func _norris() -> void:
	var ui: GameUI = g.ui
	await _geh_hin(NORRIS, "Mrs. Norris", "[b]Große Pause[/b]\nMitten im Weg sitzt … oh nein. Langsam vorbei, nicht rennen!")
	laeuft = false
	g.cine_begin()
	g.place_actor(g.filch, NORRIS + Vector3(-0.2, 0.05, -1.25), 0.0)
	g.cat.yaw = PI
	g.cine_shot(NORRIS + Vector3(-2.0, 1.15, -1.9), NORRIS + Vector3(0.5, 0.55, 0.0), 46.0)
	await _sag([["tilly", "Nicht bewegen, Neuer! Das ist die KATZE! Die petzt ALLES!"], ["bea", "Wenn sie dich ansieht, bist du schon im Nachsitzen."], ["norris", "…"], ["erzaehler", "Mrs. Norris schnuppert. Kind. Kreide. Angstschweiß. Und darunter, ganz leise: Mopp, Zwiebel, Zuhause."]])
	var c: int = await g.choose("Mrs. Norris sieht dich an.", ["Kraulen. Da, hinterm linken Ohr. Wie immer.", "Zurückweichen wie alle anderen"], "Drei Kinder schauen zu.", false)
	g.control_lock = true
	if c == 0:
		vertrauen += 2
		_auffallen(10.0)
		ich.rig.crouch = 1.0
		g.audio.play("schnurren", 2.0)
		g.cine_shot(NORRIS + Vector3(-1.1, 0.7, -1.3), NORRIS + Vector3(0.05, 0.42, -0.35), 40.0)
		await _warte(1.5)
		await _sag([["norris", "Prrrrrrrrrrrr."], ["oskar", "Sie SCHNURRT."], ["tilly", "Sie KANN schnurren?!"], ["bea", "Das ist das Tier, das meinen Schuh zerfetzt hat. Und es liegt auf dem RÜCKEN."], ["gus", "Die ist gar nicht so. Man muss nur wissen, wo."], ["gus", "(Bis heute Abend, meine Süße.)"]])
		g.erfolge.gib("neuer_katze", true)
	else:
		await _sag([["gus", "Hilfe. Die Katze. Wie … gefährlich."], ["norris", "…"], ["erzaehler", "Mrs. Norris dreht sich um und geht. Ganz langsam. Mit hängendem Schwanz."], ["gus", "(Es tut mir leid es tut mir leid es tut mir LEID)"], ["bea", "Wieso weinst du?"]])
	g.cine_end()
	if c == 1:
		g.cat.visible = false
	ui.show_hud(true)
	for e in [["tilly", Vector3(-0.8, 0, 0.6), 2.6], ["oskar", Vector3(1.0, 0, 0.3), -2.7], ["bea", Vector3(0.2, 0, 1.4), PI]]:
		var n: Npc = leute[e[0]]
		n.base_yaw = e[2]
		n.go([FREUNDE + e[1]], 2.3)
	laeuft = true

func _butterbrot() -> void:
	var ui: GameUI = g.ui
	_tafel("[b]Große Pause[/b]\nTilly, Oskar und Bea winken dich in den Garten.")
	await _geh_hin(FREUNDE + Vector3(0.1, 0, -1.0), "Dazusetzen", "[b]Große Pause[/b]\nTilly, Oskar und Bea winken dich in den Garten.")
	laeuft = false
	g.cine_begin()
	g.place_actor(g.filch, FREUNDE + Vector3(0.1, 0.05, -1.0), 0.0)
	for e in [["tilly", Vector3(-0.9, 0, 0.1), 2.3], ["oskar", Vector3(1.1, 0, 0.1), -2.3], ["bea", Vector3(0.1, 0, 0.9), PI]]:
		var n: Npc = leute[e[0]]
		n.path = []
		n.global_position = FREUNDE + e[1]
		n.yaw = e[2]
		n.base_yaw = e[2]
		n.manual = true
	var blick := [[Vector3(1.9, 1.55, -1.9), Vector3(-0.3, 1.05, 0.1)], [Vector3(-1.5, 1.5, -1.5), Vector3(0.9, 1.05, 0.1)], [Vector3(-1.2, 1.5, -2.0), Vector3(0.2, 1.05, 0.7)]]
	for i in FRAGEN.size():
		var q: Array = FRAGEN[i]
		g.cine_shot(FREUNDE + blick[i][0], FREUNDE + blick[i][1], 44.0)
		var sp: Npc = leute[q[0][0]]
		sp.rig.idle_type = "talk"
		await _sag([q[0]])
		var c: int = await g.choose(q[0][1], q[1].map(func(a): return a[0]), "Gus Besen, elf Jahre, überlegt.", false)
		g.control_lock = true
		var a: Array = q[1][clampi(c, 0, 2)]
		vertrauen += int(a[1])
		sp.rig.idle_type = "listen"
		await _sag([a[2]])
	g.cine_shot(FREUNDE + Vector3(2.4, 1.7, -2.2), FREUNDE + Vector3(0, 0.95, 0.0), 46.0)
	if vertrauen >= 5:
		await _sag([["tilly", "Du bist in Ordnung, Gus. Komm heute Abend in den Schlafsaal. Mitternachtsdings. Bring Kekse mit."], ["bea", "Und wenn du mal Pause von Umbridge brauchst: Frag die Rotschöpfe da vorn. Die haben was."], ["gus", "(HAB ICH EUCH.)"], ["gus", "Äh. Danke. Ihr … Freunde?"], ["oskar", "Klar. Freunde."], ["erzaehler", "Das Wort hat Filch zuletzt 1943 gehört. Es ging um einen Hund."]])
	else:
		await _sag([["tilly", "Du bist ein bisschen seltsam, Gus. Aber das sind wir hier alle. Komm heute Abend in den Schlafsaal, Mitternachtsdings."], ["bea", "Und wenn dir Umbridge zu viel wird: Frag die Rotschöpfe da vorn. Die haben was."], ["gus", "(HAB ICH EUCH.)"]])
	for k in ["tilly", "oskar", "bea"]:
		leute[k].manual = false
	g.cine_end()
	ui.show_hud(true)
	laeuft = true

# Kotzpastille: Filchs Magen hält alles aus. Also muss er schauspielern: Tasten im Takt
const SPIEL := [["move_l", "Taumel nach LINKS!"], ["move_r", "Taumel nach RECHTS!"], ["move_b", "WÜRG!"], ["move_f", "Beine ZITTERN!"], ["move_l", "Backen AUFBLASEN!"], ["move_b", "UMFALLEN!"]]

func _zwillinge() -> void:
	var ui: GameUI = g.ui
	await _geh_hin(TWINS + Vector3(0.4, 0, 1.7), "Die Zwillinge ansprechen", "[b]Große Pause[/b]\nFred und George haben eine Schachtel. DIE Schachtel.")
	laeuft = false
	g.cine_begin()
	g.place_actor(g.filch, TWINS + Vector3(0.5, 0.05, 1.7), PI)
	var fr: Npc = leute.fred
	var ge: Npc = leute.george
	for n: Npc in [fr, ge]:
		n.manual = true
	fr.yaw = 0.2
	ge.yaw = -0.25
	g.cine_shot(TWINS + Vector3(-1.2, 1.55, 3.0), TWINS + Vector3(0.55, 1.15, 0.3), 46.0)
	await _sag([["fred", "Frischfleisch! Name? Alter? Allergien?"], ["gus", "Gus. Elf. Schüler."], ["george", "Hehe. Der ist gut."], ["fred", "Ein Sickel pro Test. Orange Hälfte: Du kotzt. Lila Hälfte: Du hörst auf. Dazwischen: eine Stunde schulfrei."], ["george", "Kotzpastille Nummer vier. Die ist STARK. Halt dich fest."], ["erzaehler", "Filch schluckt. Nichts passiert. Dieser Magen hat vierzig Jahre Hauselfen-Eintopf und einen Felsenkeks von Hagrid überlebt."],
		["gus", "(Nichts. Ich merk NICHTS. Ich muss … schauspielern.)"]])
	ui.letterbox(false, 0.1)
	_hud_an()
	var gut := 0
	var pl := PanelContainer.new()
	pl.add_theme_stylebox_override("panel", ui.parchment(0.96))
	ui.place(pl, Control.PRESET_CENTER_BOTTOM, -260, -200, 260, -96)
	_hud.add_child(pl)
	var pv2 := VBoxContainer.new()
	pl.add_child(pv2)
	var la: Label = ui.lbl(30, Color(0.35, 0.10, 0.05), ui.font_b)
	la.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pv2.add_child(la)
	var ba := ProgressBar.new()
	ui.balken(ba, Color(0.93, 0.62, 0.15))
	ba.custom_minimum_size = Vector2(0, 14)
	ba.max_value = 1.0
	pv2.add_child(ba)
	var folge := SPIEL.duplicate()
	for i in folge.size():
		var s: Array = folge[i]
		la.text = "[%s]   %s" % [taste(s[0]), s[1]]
		var frist: float = (1.7 - i * 0.12) * g.schwer(1.5, 0.75)
		var t := frist
		var erg := -1
		var los := false
		while t > 0.0 and erg < 0:
			await g.get_tree().process_frame
			if g.state != "play":
				continue
			t -= minf(g.get_process_delta_time(), 0.05)
			ba.value = t / frist
			var druck := ""
			for k in ["move_l", "move_r", "move_f", "move_b"]:
				if Input.is_action_pressed(k):
					druck = k
			if druck == "":
				los = true                       # vorher loslassen
			elif los:
				erg = 1 if druck == s[0] else 0
			if auto and t < frist * 0.5:
				erg = 1 if randf() > fehler * 0.4 else 0
		if erg == 1:
			gut += 1
			g.audio.play("roecheln", -4.0, 1.2 + randf() * 0.3)
			ich.say_bubble(["WÄÄÄH", "Uuuärgh", "HÖRGL", "Mir ist soooo …", "BLÜÄRG", "*plumps*"][i], 1.0)
		else:
			g.audio.play("fail", -12.0)
			ich.say_bubble(["Äh. Aua?", "Hust.", "Räusper.", "Öh.", "Bäh?", "… uff."][i], 1.0)
			_auffallen(5.0)
		var tw: Tween = g.create_tween()
		var rx: float = [-0.28, 0.28, 0.35, 0.08, -0.35, 0.0][i]
		for n: Npc in [ich, halb]:
			tw.parallel().tween_property(n.model, "rotation:z" if i in [0, 1, 4] else "rotation:x", rx, 0.18)
		await _warte(0.45)
		var tw2: Tween = g.create_tween()
		for n: Npc in [ich, halb]:
			tw2.parallel().tween_property(n.model, "rotation:z", 0.0, 0.2)
			tw2.parallel().tween_property(n.model, "rotation:x", 0.0 if i < 5 else -PI / 2 * 0.98, 0.25)
		await _warte(0.3)
	pk["Schauspiel"] = int(round(12.0 * gut / folge.size()))
	_hud_weg()
	g.cine_shot(TWINS + Vector3(1.9, 1.5, 2.9), TWINS + Vector3(0.45, 1.1, 0.3), 46.0)
	if gut >= 4:
		await _sag([["fred", "Bei Merlins Unterhose. Das war WUNDERSCHÖN."], ["george", "Hast du das Röcheln gehört? Wie ein ALTER MANN!"], ["fred", "Du bist unser neuer Haupttester. Hier, die ganze Schachtel. Verteil sie heute Abend im Schlafsaal."]])
	else:
		await _sag([["fred", "Hm. Ich hab schon Schnecken mit mehr Leidenschaft kotzen sehen."], ["george", "Er ist neu. Gib ihm die Schachtel, der braucht Übung."]])
	await _sag([["gus", "(Beweisstück A. Und Täter A und B. Und jetzt nur noch rauskriegen, WARUM die Kleinen das freiwillig essen.)"]])
	for n: Npc in [ich, halb]:
		n.model.rotation = Vector3(0, n.yaw, 0)
	g.cine_end()

# ---------------------------------------------------------------- Mitternacht im Schlafsaal
const BETT := Vector3(21.0, DY, 31.7)
const TUER := Vector3(16.0, DY, 25.75)
const LESER := Vector3(18.0, DY, 32.4)
var _kegel: SpotLight3D

func _nacht() -> void:
	var ui: GameUI = g.ui
	g._set_sky("night")
	g.dark_level = true
	dorm.set_night(false)
	frei = false
	gestalt = 0
	trank = 30.0
	for e in [["tilly", Vector3(16.9, DY, 31.4), 0.9], ["oskar", Vector3(19.2, DY, 31.5), -1.0], ["bea", Vector3(18.1, DY, 32.1), PI]]:
		var n := _wer(e[0], "n_" + e[0], _w(e[1]), e[2], e[0].capitalize())
		n.manual = true
		n.ground = Callable()
		n.set_solid(false)
		n.rig.sit = 1.0
		n.rig.seat_h = 0.10
	for n: Npc in [ich, halb]:
		n.global_position = _w(Vector3(18.0, DY, 30.3))
		n.yaw = 0.0
		n.rig.sit = 1.0
		n.rig.seat_h = 0.10
		n.auto_anim = true
		n.model.rotation = Vector3.ZERO
	g.filch.model.visible = false
	g.place_actor(g.filch, _w(BETT + Vector3(0, 0.05, 0)), 0.0)
	g.cat.visible = false
	var kz := _ding(HdProps.make("Naschschachtel", Vector3.ZERO, 0.3), _w(Vector3(18.4, DY + 0.02, 31.1)))
	kz.visible = true
	var li := OmniLight3D.new()
	li.light_color = Color(1.0, 0.82, 0.55)
	li.light_energy = 1.6
	li.omni_range = 4.5
	_ding(li, _w(Vector3(18.0, DY + 0.7, 31.2)))
	await ui.show_card("Mitternacht", "Der Schlafsaal", "Drei Freunde, eine Kerze, eine Schachtel.", 2.6 if not schnell else 0.1)
	g.cine_begin()
	g.cine_shot(_w(Vector3(16.0, DY + 1.35, 29.6)), _w(Vector3(18.3, DY + 0.55, 31.5)), 50.0)
	ui.fade(0.0, 0.6)
	await _sag([["gus", "Also. Warum fresst ihr das Zeug? Freiwillig?"], ["tilly", "Na, wegen Umbridge."], ["oskar", "Nachsitzen bei der ist nicht wie bei Filch. Bei Filch putzt man Pokale und er erzählt von früher und ob man will oder nicht, man kriegt einen Keks."], ["gus", "(Das war EIN Mal!)"]])
	g.cine_shot(_w(Vector3(19.0, DY + 0.95, 30.7)), _w(Vector3(18.1, DY + 0.55, 32.1)), 38.0)
	await _sag([["bea", "Bei Umbridge muss man schreiben. Mit ihrer Feder. Ohne Tinte."], ["bea", "Hier. „Ich soll nicht dazwischenreden.“"], ["erzaehler", "Bea hält ihre Hand in den Kerzenschein. Der Satz steht auf der Hand. Nicht mit Tinte."], ["gus", "…"], ["gus", "Das … das hat DIE gemacht?"], ["tilly", "Deshalb kotzen wir. Dann muss man in den Krankenflügel statt zu ihr."]])
	g.cine_shot(_w(Vector3(17.2, DY + 0.95, 31.6)), _w(Vector3(18.0, DY + 0.62, 30.3)), 36.0)
	await _sag([["erzaehler", "Dreiundzwanzig Jahre lang hat Filch darum gebettelt, Schüler wieder an den Handgelenken aufhängen zu dürfen. Er hat die Ketten geölt. Für den Fall."], ["erzaehler", "Er sieht sich diese kleine Hand an. Und denkt zum ersten Mal, dass er die Ketten vielleicht nur geölt hat, weil sie sonst quietschen."]])
	_flacker = 1.4
	g.audio.play("splat", -8.0, 0.8)
	await _warte(1.0)
	await _sag([["oskar", "Gus? Warum hast du plötzlich einen BART?"], ["gus", "Das ist … Pubertät! Licht aus! Schlafenszeit! ZACK ZACK!"], ["tilly", "Jetzt klingst du echt wie Filch."]])
	await ui.fade(1.0, 0.4)
	for i in 4:
		g.audio.play(["splat", "quietsch", "roecheln", "splat"][i], -8.0, 1.5 - i * 0.25)
		await _warte(0.25)
	g.cine_end()
	# jetzt ist er wieder er selbst, mitten im Schlafsaal
	gestalt = 2
	for n: Npc in [ich, halb]:
		n.rig.sit = 0.0
		n.visible = false
	for k in ["tilly", "oskar"]:
		leute[k].queue_free()
		leute.erase(k)
	li.queue_free()
	dinge.erase(li)
	dorm.set_night(true)
	dorm.lumps[4].visible = false
	var b: Npc = leute.bea
	b.global_position = _w(LESER)
	b.yaw = PI
	b.rig.seat_h = 0.62
	_kegel = SpotLight3D.new()
	_kegel.light_color = Color(0.80, 0.90, 1.0)
	_kegel.light_energy = 9.0
	_kegel.spot_range = 10.0
	_kegel.spot_angle = 15.0
	_kegel.spot_attenuation = 0.6
	_kegel.shadow_enabled = true
	_ding(_kegel, _w(LESER + Vector3(0, 1.15, -0.25)))
	g.filch.model.visible = true
	g.place_actor(g.filch, _w(BETT + Vector3(0, 0.05, 0)), PI)
	ui.show_hud(true)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	_tafel("[b]Der Trank ist leer![/b]\nDu bist wieder du. Sechzig Jahre zu alt für diesen Raum.\nSchleich zur Tür. Bea liest noch unter ihrem Lichtstab.")
	ui.tip("[b]%s[/b] schleichen. Bleib aus dem Licht, der Ofen in der Mitte gibt Deckung. Rennen weckt alle!" % taste("sneak"))
	await ui.fade(0.0, 0.5)
	g.control_lock = false
	var z := { "da": false }
	_marke("tuer", _w(TUER), 2.3)
	var it := _it({ "pos": _w(TUER) + Vector3.UP * 0.9, "r": 1.5, "immer": true, "label": "Leise raus", "on_done": func(): z.da = true })
	var t := 0.0
	var ent := 0.0
	while not z.da and ent < 1.0:
		var dt: float = await _bild()
		t += dt
		var sch := sin(t * 0.55 * g.schwer(0.8, 1.2)) * 1.05
		_kegel.rotation = Vector3(-0.10, sch, 0)
		b.yaw = PI + sch
		var f: Vector3 = g.filch.global_position
		var d := f - _w(LESER)
		d.y = 0
		var wi := absf(wrapf(atan2(-d.x, -d.z) - sch, -PI, PI))
		var deckung := _verdeckt(_w(LESER), f)
		var hell := wi < 0.24 and d.length() < 9.0 and not deckung
		if hell and dt > 0.0:
			ent += dt * (1.5 if d.length() < 4.0 else 1.0) * g.schwer(0.7, 1.4)
			if fmod(t, 0.4) < dt:
				g.audio.play("alert", -20.0, 1.4)
		elif g.filch.speed > 3.2:
			ent += dt * 0.8
			if fmod(t, 1.0) < dt:
				ui.toast("NICHT RENNEN! Die Dielen knarren!", 1.4)
		else:
			ent = maxf(0.0, ent - dt * 0.25)
		if auto:
			g.filch.global_position = _w(BETT).lerp(_w(TUER), clampf(t / 7.0, 0.0, 1.0)) + Vector3(clampf(3.0 - absf(t - 3.5), 0.0, 3.0) * 0.9, 0.05, 0)
			if t > 7.0:
				z.da = true
	_weg(it)
	_marke_weg("tuer")
	_tafel("")
	pk["Abgang"] = 12 if ent < 1.0 else (7 if vertrauen >= 5 else 3)
	if ent >= 1.0:
		g.cine_begin()
		var f: Vector3 = g.filch.global_position
		_kegel.look_at(f + Vector3.UP * 1.0)
		g.filch.face_point(b.global_position) if g.filch.has_method("face_point") else null
		g.cine_shot(_w(LESER + Vector3(0.35, 1.35, 0.3)), f + Vector3.UP * 1.35, 46.0)
		await _sag([["bea", "…"], ["bea", "Mr. FILCH?"], ["filch", "Ich … äh … KONTROLLE. Bettenkontrolle. Alles in Ordnung mit den Betten."]])
		if vertrauen >= 5:
			await _sag([["bea", "Sie haben Gus’ Umhang an."], ["filch", "…"], ["bea", "Gute Nacht, Gus."], ["filch", "… Gute Nacht."]])
			g.erfolge.gib("neuer_freund", true)
		else:
			g.audio.play("alert", -4.0)
			await _sag([["bea", "IIIIIIIH! EIN FILCH IM SCHLAFSAAL!"], ["erzaehler", "So schnell war Filch zuletzt 1974."]])
	await ui.fade(1.0, 0.4)
	if g.in_cine:
		g.cine_end()
	entdeckt = ent >= 1.0
	g.control_lock = true
	ui.show_hud(false)

var entdeckt := false

# Ofen in der Mitte und die Himmelbetten schlucken das Licht
func _verdeckt(a: Vector3, b: Vector3) -> bool:
	for h in [[Vector3(18.0, 0, 29.4), 0.42], [Vector3(13.6, 0, 27.6), 0.55], [Vector3(13.6, 0, 31.6), 0.55], [Vector3(22.4, 0, 27.6), 0.55], [Vector3(22.4, 0, 31.6), 0.55]]:
		var p: Vector2 = Geometry2D.get_closest_point_to_segment(Vector2(h[0].x, h[0].z), Vector2(a.x, a.z), Vector2(b.x, b.z))
		if p.distance_to(Vector2(h[0].x, h[0].z)) < h[1] and p.distance_to(Vector2(b.x, b.z)) > 0.35:
			return true
	return false

# ---------------------------------------------------------------- Der Morgen danach
func _morgen() -> void:
	var ui: GameUI = g.ui
	g._set_sky("day")
	g.dark_level = false
	gestalt = 2
	frei = false
	g.filch.model.visible = true
	ich.visible = false
	halb.visible = false
	for k in leute.keys():
		if not k in ["ich", "halb"]:
			leute[k].queue_free()
			leute.erase(k)
	for d in dinge:
		if is_instance_valid(d):
			d.queue_free()
	dinge.clear()
	g.place_actor(g.filch, _w(Vector3(-0.7, 0, -62.4)), 0.35)
	g.place_actor(g.cat, _w(Vector3(-1.9, 0, -62.9)), 0.5)
	g.cat.visible = true
	_ding(HdProps.make("Naschschachtel", Vector3.ZERO, 0.4), _w(Vector3(-0.3, 0.825, -63.75)))
	for e in [["tilly", Vector3(-0.35, 0, -60.5), PI - 0.1], ["oskar", Vector3(0.45, 0, -60.35), PI + 0.2], ["bea", Vector3(1.25, 0, -60.6), PI + 0.5]]:
		var n := _wer(e[0], "n_" + e[0], _w(e[1]), e[2], e[0].capitalize())
		n.manual = true
		n.ground = Callable()
		n.rig.idle_type = "tap"
	var um := _wer("umbridge", "g_umbridge", _w(Vector3(1.9, 0, -62.4)), -1.6, "Dolores Umbridge")
	um.manual = true
	um.ground = Callable()
	g.cine_begin()
	g.cine_shot(_w(Vector3(-2.7, 1.75, -64.0)), _w(Vector3(0.5, 1.1, -61.0)), 56.0)
	await _warte(0.2)
	await ui.fade(0.0, 0.5)
	await _sag([["umbridge", "Chrm, chrm. Drei Schüler, Argus, und eine Schachtel voller … Ware. In IHREM Büro. Ich höre, Sie haben den Fall gelöst?"], ["umbridge", "Dann schicken Sie die Kinder doch gleich mit mir mit. Meine Feder ist schon gespitzt."], ["erzaehler", "Tilly sieht auf ihre Schuhe. Oskar auf Tilly. Und Bea sieht Filch an."]])
	g.cine_shot(_w(Vector3(0.9, 1.7, -60.9)), _w(Vector3(-0.7, 1.55, -62.4)), 36.0)
	var c: int = await g.choose("Was sagt der Hausmeister?", ["„Die gehören MIR. Nachsitzen. Pokale putzen. Den ganzen Samstag.“ (mit Keksen)", "„Schachtel? Das ist MEINE Schachtel. Ich hab’s mit dem Magen.“", "„Nehmen Sie sie mit.“"], "Es ist sein Fall. Sein Büro. Und seit gestern ein bisschen auch sein Schlafsaal.", false)
	g.control_lock = true
	ausgang = c
	match c:
		0:
			await _sag([["filch", "Nix da. Die gehören MIR. Die haben auf MEINEN Boden gekotzt! Pokalzimmer. Samstag. Acht Uhr. Bis alles GLÄNZT!"], ["umbridge", "Aber meine Fed…"], ["filch", "Und danach die Gitter! Und danach die Pokale NOCH MAL!"], ["umbridge", "… Wie streng Sie sind, Argus. Vorbildlich."], ["bea", "Mr. Filch? Gibt es … Kekse?"], ["filch", "RAUS! … Haferkekse. Nicht krümeln."]])
		1:
			g.audio.play("splat", -8.0)
			await _sag([["filch", "Das? Das ist MEINE Schachtel. Sind für die Verdauung."], ["umbridge", "Für die … Verdauung."], ["filch", "Wollen Sie eine? Die orange Hälfte ist die gute."], ["umbridge", "Nun, ein Bonbon schadet ja n… HÖRGL"], ["erzaehler", "Dolores Umbridge verließ das Büro sehr schnell und ziemlich schräg."], ["filch", "Das wisch ICH jetzt weg. Und zwar GERNE."], ["oskar", "Das war das Schönste, was ich je gesehen habe."]])
			g.erfolge.gib("neuer_pastille", true)
		_:
			vertrauen = 0
			await _sag([["umbridge", "Na also. Mitkommen, Kinderchen. Chrm, chrm."], ["bea", "…"], ["erzaehler", "Bea dreht sich in der Tür noch einmal um. Sie sagt nichts. Das ist schlimmer."], ["norris", "…"], ["filch", "Guck nicht so. Vorschrift ist Vorschrift."], ["erzaehler", "In dieser Nacht nahm Filch im Büro der Großinquisitorin eine gewisse Feder an sich und kehrte sie weg. Sie wurde nie gefunden."]])
	await ui.fade(1.0, 0.4)
	for k in ["tilly", "oskar", "bea", "umbridge"]:
		leute[k].queue_free()
		leute.erase(k)
	var dd := _wer("dumbledore", "g_dumbledore", _w(Vector3(0.9, 0, -61.0)), PI + 0.75, "Dumbledore")
	dd.manual = true
	dd.ground = Callable()
	g.place_actor(g.filch, _w(Vector3(-0.7, 0, -62.4)), 0.8)
	g.cine_shot(_w(Vector3(-2.3, 1.75, -60.6)), _w(Vector3(0.2, 1.45, -61.8)), 46.0)
	await ui.fade(0.0, 0.5)
	await _sag([["dumbledore", "Argus! Wieder gesund? Schade, der junge Mr. Besen ist heute Morgen abgereist. Ein Jammer. Er hat zwölf Punkte geholt."], ["filch", "Kenn ich nicht."], ["dumbledore", "Er hat seinen Schal vergessen. Hufflepuff. Ich dachte, Sie … verwahren ihn vielleicht."], ["filch", "… Fundsachen. Ja. Das ist mein Beruf."]])
	var sc := _ding(HdProps.make("Fund_Schal", Vector3.ZERO, 0.4, { "scale": 1.6 }), _w(Vector3(-0.35, 0.83, -63.7)))
	sc.visible = true
	g.cine_shot(_w(Vector3(0.35, 1.45, -62.9)), _w(Vector3(-0.35, 0.9, -63.72)), 36.0)
	var zettel := "Ein Zettel steckt darin: „Für Gus. Falls du mal wiederkommst. T., O. und B.“" if ausgang < 2 else "Ein Zettel steckt darin: „Schade, Gus.“"
	if ausgang < 2 and vertrauen >= 5 and not entdeckt:
		zettel += " Und darunter, sehr klein: „PS: Ihr Bart hat gestern unter der Decke rausgeguckt, Mr. Filch.“"
		g.erfolge.gib("neuer_freund", true)
	await _sag([["erzaehler", zettel], ["norris", "Miau."], ["filch", "Ich wein nicht. Das ist die Seife."]])
	await ui.fade(1.0, 0.5)
	g.cine_end()

var ausgang := 0

func punkte() -> int:
	var s := 0
	for k in pk:
		s += int(pk[k])
	return clampi(s, 0, 100)

func _ende() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	ui.show_hud(false)
	ui.set_objective("")
	pk["Freunde"] = clampi(vertrauen * 2, 0, 20)
	pk["Tarnung"] = clampi(int(round(16.0 - verd_max * 0.12 - gesehen * 1.5 - geplatzt * 5.0)), 0, 16)
	var p := punkte()
	g.erfolge.gib("neuer", true)
	if p >= 85:
		g.erfolge.gib("neuer_punkte", true)
	var pd: Dictionary = g._progress()
	var best := maxi(p, int(pd.get("neuer", 0)))
	pd["neuer"] = best
	g._store_progress(pd)
	Tagesheft.melden(g, "neuer", p)
	if g.dev_mode != "":
		print("DEV: Neuer %d Punkte %s, Vertrauen %d, Verdacht %.0f, Schlucke übrig %d, gesehen %d, geplatzt %d, entdeckt %s" % [p, pk, vertrauen, verd_max, schlucke, gesehen, geplatzt, entdeckt])
	var info := ""
	for k in pk:
		info += "%s: [b]%d[/b]   " % [k, pk[k]]
	info += "\n\nZeugnis für Gus Besen: [i]„%s“[/i]\nBestes Zeugnis bisher: %d von 100" % [["Anwesend. Meistens.", "Bemüht sich. Riecht nach Zwiebel.", "Ein stiller, fleißiger Junge. Wischt ungefragt.", "Der beste Schüler, den wir nie hatten."][clampi(int(p / 25.0), 0, 3)], best]
	if g.dev_mode == "":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	ui.fade(0.0, 0.3)
	var c: int = await g.choose("Der Neue: %d von 100" % p, ["Noch einmal zur Schule", "Hauptmenü"], info, false)
	g.control_lock = true
	if c == 1:
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
	await ui.fade(1.0, 0.3)
	_raeumen()
