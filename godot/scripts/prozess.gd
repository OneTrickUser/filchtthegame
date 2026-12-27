# Einspruch! – Der Prozess gegen Mrs. Norris (Bonusgeschichte, April 1996): Percys Eule Hermes ist weg, die Katze soll es gewesen sein.
# Spurensuche im Schloss, Schleichen in Umbridges Büro, Kreuzverhör vor dem Zaubergamot, Jagd durch den Saal. Schreibt NIE den Spielstand der Geschichte.
class_name Prozess
extends Chapter2

const SAAL := Vector3(-72, 0, -41)
const ROSA := Vector3(-92, 0, -46.5)
const PULT := Vector3(-72, 0, -49.6)
const STAND := Vector3(-72, 0, -45.7)
const STUHL := Vector3(-72, 0, -40.8)
const VERT := Vector3(-77.2, 0, -42)
const ANKL := Vector3(-66.8, 0, -42)
const RUNDE := [Vector3(-79.8, 0, -38.4), Vector3(-72, 0, -38.3), Vector3(-64.2, 0, -38.4), Vector3(-64.0, 0, -45.4), Vector3(-69.4, 0, -44.0), Vector3(-74.6, 0, -44.0), Vector3(-80.0, 0, -45.4)]
const BEWEISE := {
	"feder": ["Drei Eulenfedern", "Vom Tatort. Unten schnurgerade abgeschnitten.", "Feder_Hermes"],
	"absatz": ["Gipsabdruck", "Kleiner Damenabsatz, vorn eine Schleife. Im Abdruck: rosa Puder.", "Absatzabdruck"],
	"dienst": ["Dienstbuch", "14. April, 22.14 Uhr: Mrs. Norris meldet zwei Schüler im Kerker. Gegengezeichnet: S. Snape.", "Dienstbuch"],
	"zahn": ["Zahnkarte", "Von Hagrid, mit Sorgfalt. Mrs. Norris hat noch vier Zähne. Einer wackelt.", "Zahnkarte"],
	"quittung": ["Quittung", "Eulerei-Bedarf Eeylops: zwei Kilo Eulenkekse. 16. April. Zwei Tage NACH der Tat.", "Quittung"],
	"teller": ["Teller Nr. 7", "Zierteller mit Kätzchen aus Umbridges Büro. Hat alles gesehen. Redet nur Katze.", "Zierteller"],
}
var its: Array = []
var dinge: Array = []
var leute := {}
var uhr := 0.0
var pk := {}
var schnell := false             # Test: Szenen abkürzen
var nur := ""                    # Test: nur diesen Teil spielen
var _meld := ""
var _mk := {}
var habe: Array = []             # gefundene Beweise
var bilder := {}                 # Beweis -> Texture2D
var teller: Array = []           # [Knoten, Material, Nummer]
var fehler := 0
var gefragt := {}
var tipps := 0
var geduld := 5
var hammer: Node3D
var schachtel: Node3D
var deckel: Node3D

func run(_start := 0) -> void:
	castle = g.castle
	annex = Annex.new()
	g.lnode(annex)
	annex.build(g)
	annex.castle_door_meshes()
	_saal()
	_rosa()
	g.ui.set_bonus("urlaub")
	await g.make_portraits([["bones", "res://models/g_bones.glb", 0.08, 0.24], ["snape", "res://models/g_snape.glb", 0.08, 0.24]])
	_tellerbild()
	await _beweisbilder()
	while true:
		await _fall()

# ---------------------------------------------------------------- Helfer
func taste(aktion: String) -> String:
	return g.settings.name_von(aktion)

func _it(o: Dictionary) -> Dictionary:
	var i: Dictionary = g.add_interact(o)
	its.append(i)
	return i

func _marke(key: String, p, h := 2.6) -> void:
	_marke_weg(key)
	_mk[key] = g.add_marker(p, h)

func _marke_weg(key: String) -> void:
	if _mk.has(key):
		g.remove_marker(_mk[key])
		_mk.erase(key)

func _ding(n: Node3D, p: Vector3) -> Node3D:
	g.lnode(n)
	n.global_position = p
	dinge.append(n)
	return n

func _wer(key: String, datei: String, p: Vector3, yaw: float, nm: String) -> Npc:
	var n: Npc = npc(datei, p, yaw, "adult")
	n.base_yaw = yaw
	n.set_map(nm, true)
	leute[key] = n
	return n

func _bild() -> float:
	await g.get_tree().process_frame
	if g.state == "play" and not g.control_lock and not g.ui.dialog_active:
		var dt := minf(g.get_process_delta_time(), 0.05)
		uhr += dt
		return dt
	return 0.0

func _tafel(t: String) -> void:
	if t != _meld:
		_meld = t
		g.ui.set_objective(t)

func _raeumen() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	for k in _mk.keys():
		_marke_weg(k)
	for k in leute:
		if is_instance_valid(leute[k]):
			leute[k].queue_free()
	leute.clear()
	for d in dinge:
		if is_instance_valid(d):
			d.queue_free()
	dinge.clear()
	_meld = ""
	g.ui.set_objective("")

func _sag(zeilen: Array) -> void:      # im Test nur die erste Zeile
	await g.ui.say(zeilen if not schnell else [zeilen[0]])

# ---------------------------------------------------------------- Räume
func _saal() -> void:
	var a := annex
	var stein: Material = HdMat.surf("block", Color(0.24, 0.25, 0.26), { "scale": 0.9 })
	a.shell("gericht", a.M.wood_dark, stein, a.M.wood_dark)
	a.leisten("gericht", a.M.trim, a.M.wood_dark)
	a.raumlicht("gericht", Color(0.46, 0.45, 0.46), 1.7, [[Vector3(-72, 6.0, -44.6), 5.2, 14.0, Color(1.0, 0.88, 0.70)], [Vector3(-72, 5.0, -37.0), 2.6, 12.0], [Vector3(-78, 3.4, -42), 1.6, 7.0], [Vector3(-66, 3.4, -42), 1.6, 7.0], [Vector3(-72, 2.6, -43.2), 1.5, 5.0, Color(1.0, 0.90, 0.76)], [Vector3(-74.6, 4.4, -47.6), 1.8, 7.0], [Vector3(-69.4, 4.4, -47.6), 1.8, 7.0]])
	a.door_mesh(Vector3(-72, 0, -32.06), PI, 1.8, 2.8, "buero")
	a.teppich(Vector3(-72, 0.012, -41.2), 7.4, 3.2, 0.0, Color(0.10, 0.03, 0.10), Color(0.16, 0.12, 0.05))
	for x in [-81.7, -62.3]:
		for z in [-48.5, -44.0, -39.5, -35.0]:
			a.deco(Vector3(x, 4.5, z), Vector3(0.62, 9.0, 0.8), a.M.trim)
		for z in [-46.2, -41.7, -37.2]:
			a.torch(Vector3(-81.78 if x < -72 else -62.22, 3.1, z), z == -41.7, 1.0 if x < -72 else -1.0)
	a.pr("Richterbank", PULT)
	a.solid(-75.3, -68.7, -51.7, -49.2, 0.0, 1.55, null)
	a.pr("Waage_Wappen", Vector3(-72, 4.5, -51.9))
	a.pr("Hammerklotz", PULT + Vector3(0.55, 2.375, 0.05))
	hammer = a.pr("Richterhammer", PULT + Vector3(0.55, 2.46, 0.05), 0.7)
	for q in [-0.75, 0.0]:
		a.kerze(PULT + Vector3(q - 0.05, 2.375, 0.12))
	a.pr("Zeugenstand", STAND)
	a.solid(-73.0, -71.0, -46.1, -44.9, 0.0, 0.95, null)
	a.pr("Kettenstuhl", STUHL, PI)
	a.solid(-72.42, -71.58, -41.2, -40.4, 0.0, 0.5, null)
	a.pr("Anwaltstisch", VERT, PI / 2)
	a.solid(VERT.x - 0.4, VERT.x + 0.4, VERT.z - 0.88, VERT.z + 0.88, 0.0, 0.78, null)
	a.pr("Anwaltstisch", ANKL, -PI / 2)
	a.solid(ANKL.x - 0.4, ANKL.x + 0.4, ANKL.z - 0.88, ANKL.z + 0.88, 0.0, 0.78, null)
	for r in 3:
		var y := r * 0.32
		var z := -36.4 + r * 1.55
		for s in [[-80.6, -73.4], [-70.6, -63.4]]:
			a.solid(s[0], s[1], z - 0.78, z + 0.77, 0.0, y + 0.02, a.M.wood_dark)
			a.solid(s[0], s[1], z - 0.25, z + 0.30, 0.0, y + 0.95, null)
			for q in 2:
				a.pr("Zuschauerbank", Vector3(s[0] + 1.9 + q * 3.4, y + 0.02, z), PI)
	a.pr("Kronleuchter", Vector3(-72, 9.0, -41.5), 0.0, { "scale": 2.6 })

func _rosa() -> void:
	var a := annex
	var tapete: Material = HdMat.paint(Color(0.72, 0.38, 0.47), "velour_velvet", 0.8, 0.9, 0.3)
	var boden: Material = HdMat.paint(Color(0.55, 0.22, 0.30), "velour_velvet", 1.4, 1.0, 0.8)
	a.shell("rosa", boden, tapete, HdMat.paint(Color(0.78, 0.66, 0.62), "velour_velvet", 0.5, 0.95, 0.1))
	a.leisten("rosa", HdProps.material("Lack_Creme"), HdProps.material("Lack_Creme"))
	a.raumlicht("rosa", Color(0.62, 0.48, 0.48), 0.9, [[Vector3(-92, 2.7, -46.5), 1.6, 8.0, Color(1.0, 0.82, 0.76)], [Vector3(-92, 1.6, -48.0), 0.7, 3.0, Color(1.0, 0.78, 0.6)]])
	a.door_mesh(Vector3(-92, 0, -43.06), PI, 1.3, 2.3, "schulleiter")
	a.pr("Schreibtisch_Rosa", Vector3(-92, 0, -48.0))
	a.solid(-92.75, -91.25, -48.38, -47.62, 0.0, 0.77, null)
	a.pr("Teekanne_Rosa", Vector3(-91.45, 0.77, -47.9), 0.6)
	a.pr("Teetasse_Rosa", Vector3(-91.75, 0.77, -47.75), -0.4)
	a.pr("Vase_Trocken", Vector3(-92.55, 0.77, -48.05))
	a.kerze(Vector3(-91.4, 0.77, -48.2))
	for q in [[Vector3(-94.2, 0, -45.7), 2.2], [Vector3(-89.8, 0, -45.7), -2.2]]:
		a.pr("Ohrensessel", q[0], q[1], { "mat": { "Samt_Gruen": HdProps.material("Karton_Rosa"), "Samt_Rot": HdProps.material("Seide_Rosa") } })
		a.solid(q[0].x - 0.45, q[0].x + 0.45, q[0].z - 0.42, q[0].z + 0.42, 0.0, 1.1, null)
	for i in 3:
		a.pr("Spitzendecke", [Vector3(-94.2, 1.13, -45.95), Vector3(-89.8, 1.13, -45.95), Vector3(-95.3, 0.555, -48.9)][i], i)
	a.deco(Vector3(-95.3, 0.27, -48.9), Vector3(0.6, 0.55, 0.6), HdProps.material("Lack_Creme"))
	a.solid(-95.6, -95.0, -49.2, -48.6, 0.0, 0.55, null)
	var tex: Texture2D = load("res://assets/env/teller.png")
	for i in 14:
		var links := i % 2 == 0
		var z := -49.2 + (i / 2) * 0.86
		var p := Vector3(-95.98 if links else -88.02, 1.55 + 0.42 * ((i / 2) % 2), z)
		if i == 6:
			p.y = 1.0          # Nummer 7 hängt tief genug für eine Katze
		var t := a.pr("Zierteller", p, PI / 2 if links else -PI / 2, { "scale": 1.15 })
		teller.append([t, _tellerdeckel(t, tex, i % 8), i % 8])

func _tellerdeckel(t: Node3D, tex: Texture2D, nr: int) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.roughness = 0.2
	m.uv1_scale = Vector3(0.25, 0.25, 1)
	var q := QuadMesh.new()
	q.size = Vector2(0.262, 0.262)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t.add_child(mi)
	mi.position.z = 0.0175
	_miau(m, nr, false)
	return m

func _miau(m: StandardMaterial3D, nr: int, an: bool) -> void:
	m.uv1_offset = Vector3((nr % 4) * 0.25, (nr / 4) * 0.25 + (0.5 if an else 0.0), 0)

func _tellerbild() -> void:
	var im: Image = (load("res://assets/env/teller.png") as Texture2D).get_image()
	if im == null:
		return
	if im.is_compressed():
		im.decompress()
	g.ui.portraits["teller"] = ImageTexture.create_from_image(im.get_region(Rect2i(512, 768, 256, 256)))

# Kleine Bilder der Beweisstücke für die Mappe
func _beweisbilder() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(160, 160)
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	g.add_child(vp)
	var we := WorldEnvironment.new()
	we.environment = Environment.new()
	we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	we.environment.ambient_light_color = Color(0.8, 0.76, 0.72)
	we.environment.ambient_light_energy = 0.5
	vp.add_child(we)
	var li := DirectionalLight3D.new()
	li.light_energy = 1.3
	vp.add_child(li)
	li.look_at_from_position(Vector3(-1, 2, 1.4), Vector3.ZERO)
	var c := Camera3D.new()
	c.projection = Camera3D.PROJECTION_ORTHOGONAL
	vp.add_child(c)
	for k in BEWEISE:
		var n := HdProps.make(BEWEISE[k][2], Vector3.ZERO, 0.35)
		vp.add_child(n)
		if k == "teller":
			n.rotation.y = 0.2
			_tellerdeckel(n, load("res://assets/env/teller.png"), 6)
		var ab := n.get_aabb()
		var m := n.transform * ab.get_center()
		c.size = maxf(ab.size.x, maxf(ab.size.y, ab.size.z)) * 1.25
		c.look_at_from_position(m + (Vector3(0, 0.1, 1) if k == "teller" else Vector3(0, 1.0, 0.8)), m)
		for i in 3:
			await g.get_tree().process_frame
		var im := vp.get_texture().get_image()
		if im != null and not im.is_empty():
			bilder[k] = ImageTexture.create_from_image(im)
		n.queue_free()
		await g.get_tree().process_frame
	vp.queue_free()

# ---------------------------------------------------------------- Ablauf
func _fall() -> void:
	pk = {}; uhr = 0.0; habe = []; fehler = 0; gefragt = {}; tipps = 0; geduld = 5
	g.control_lock = true
	if nur == "" or nur == "a":
		await _spuren()
	if nur == "" or nur == "b":
		await _buero()
	if nur == "" or nur == "c":
		habe = BEWEISE.keys()
		await _verhandlung()
	if nur == "" or nur == "d":
		await _jagd()
	await _ende()

func _finde(id: String) -> void:
	habe.append(id)
	g.audio.play("paper")
	g.ui.toast("Beweis: %s  (%d/6)" % [BEWEISE[id][0], habe.size()], 2.6)

# ---------------------------------------------------------------- 1: Spuren im Schloss
func _spuren() -> void:
	var ui: GameUI = g.ui
	await ui.fade(1.0, 0.3)
	ui.show_hud(false)
	g.dark_level = false
	g.filch.set_lantern_mode(1)
	g.cat_pinned = false
	g.no_switch = false
	g.place_actor(g.filch, Vector3(0, 0.05, -57.0), 0.0)
	g.place_actor(g.cat, Vector3(-0.9, 0.05, -56.2), 0.4)
	g.set_camera_behind(g.filch)
	await ui.show_card("Bonusgeschichte", "Einspruch!", "April 1996. Percy Weasleys Eule ist verschwunden. Drei Federn sind übrig. Und das Ministerium hat schon eine Schuldige.", 4.2 if not schnell else 0.1)
	var um := _wer("um", "g_umbridge", Vector3(0.7, 0, -53.6), PI, "Dolores Umbridge")
	um.face_point(g.filch.global_position)
	ui.fade(0.0, 0.8)
	g.cine_begin()
	g.cine_shot(Vector3(-2.2, 1.6, -54.0), Vector3(0.3, 1.25, -55.6), 50.0)
	await _sag([["umbridge", "Chrm, chrm. Argus. Ich habe leider SCHLECHTE Neuigkeiten."], ["filch", "Frau Großinquisitorin! Geht es um die Peitschengenehmigung?"], ["umbridge", "Es geht um Ihre KATZE."],
		["umbridge", "Hermes. Die Dienst-Eule des Ministeriums. Gefressen. Am 14. April, um 22.14 Uhr. Von Mrs. Norris."], ["filch", "Meine Mrs. Norris?! Die frisst nur Brei!"],
		["umbridge", "Das Zaubergamot tagt übermorgen. Bei gefährlichen Tieren geht das ganz schnell. Hihihi."], ["filch", "… Und wer verteidigt sie?"], ["umbridge", "Sie ist eine KATZE, Argus. Niemand verteidigt eine Katze."]])
	g.cine_shot(Vector3(0.9, 1.35, -55.2), Vector3(-0.2, 1.45, -57.0), 38.0)
	await _sag([["filch", "…"], ["filch", "Dann bin ich eben NIEMAND."]])
	g.cine_end()
	um.go([Vector3(0.7, 0, -48), Vector3(1.4, 0, -24)], 1.9)
	g.set_camera_behind(g.filch)
	ui.show_hud(true)
	g.control_lock = false
	ui.tip("Such im Korridor und im Hof nach [b]Beweisen[/b]. Mit [b]Mrs. Norris[/b] (%s) riecht man mehr als mit Filch." % taste("switch"), 9.0)
	# Tatort: Federn
	for i in 3:
		var f := _ding(HdProps.make("Feder_Hermes", Vector3.ZERO, i * 1.9), Vector3(1.6 + 0.25 * i, 0.03, -42.0 + 0.3 * (i % 2)))
		f.set_meta("feder", true)
	_marke("feder", Vector3(1.8, 0, -42), 1.6)
	_it({ "pos": Vector3(1.8, 0, -42), "r": 1.6, "who": "any", "label": "Federn untersuchen", "anim": "tinker", "hold": 0.8, "on_done": func():
		_marke_weg("feder")
		for d in dinge:
			if d.has_meta("feder"):
				d.visible = false
		_finde("feder")
		await g.say([["filch", "Drei Federn. Unten ganz GERADE. Wie mit der Schere."], ["filch", "Mrs. Norris. Besitzt du eine Schere?"], ["norris", "Mrau."], ["filch", "Eben."]]) })
	# Puderabdruck: nur die Katze riecht ihn
	var ab := _ding(HdProps.make("Absatzabdruck", Vector3.ZERO, 2.6, { "mat": { "Gips": HdProps.material("Seide_Rosa") } }), Vector3(-1.9, 0.0, -36.5))
	ab.scale = Vector3(1, 0.12, 1)
	_it({ "pos": Vector3(-1.9, 0, -36.5), "r": 1.5, "who": "cat", "label": "Schnuppern: rosa Puder", "hold": 1.0, "on_done": func():
		_finde("absatz")
		g.audio.play("meow", -2.0, 1.1)
		ab.visible = false
		await g.say([["norris", "Hatschi."], ["filch", "Ein ABSATZ. Klein. Mit Schleife vorne. Und das Zeug riecht nach … Veilchen und Verordnung."], ["filch", "Das gieß ich in Gips."]]) })
	_it({ "pos": Vector3(-1.9, 0, -36.5), "r": 1.5, "who": "filch", "immer": true, "rang": 0.5, "label": "Am Boden glitzert etwas", "cond": func(): return not "absatz" in habe, "on_done": func():
		g.bubble(g.filch, "Staub? Puder? Das müsste jemand mit NASE …", 2.6, 2.2) })
	# Snape unterschreibt
	var sn := _wer("snape", "g_snape", Vector3(-2.3, 0, -26.5), PI / 2, "Severus Snape")
	_marke("snape", Vector3(-2.3, 0, -26.5), 2.7)
	_it({ "pos": func(): return sn.global_position, "r": 2.1, "label": "Snape nach dem 14. April fragen", "on_done": func():
		_marke_weg("snape")
		sn.face_point(g.active.global_position)
		var c: int = 0
		await g.say([["snape", "Filch. Sie stehen in meinem Licht."], ["filch", "Der vierzehnte April. 22.14 Uhr. Wo war meine Katze?"], ["snape", "Im Kerker. Sie hat mir zwei Gryffindors gemeldet. Es war … ein schöner Abend."]])
		c = await g.choose("Snape zieht eine Augenbraue hoch.", ["„Würden Sie das unterschreiben, Professor?“", "„Zwei GRYFFINDORS, Professor. Schriftlich. Für immer.“", "„Sonst kommt meine Katze weg.“"], "", false)
		await g.say([[["snape", "Ich unterschreibe ungern Dinge, die ich nicht selbst gebraut habe."], ["filch", "Bitte."], ["snape", "… Geben Sie her."]],
			[["snape", "Schriftlich."], ["snape", "Mit Datum?"], ["filch", "Und NAMEN."], ["snape", "Geben Sie mir die Feder. Schnell."]],
			[["snape", "…"], ["snape", "Sie ist die Einzige in diesem Schloss, die leise ist."], ["snape", "Wo soll ich unterschreiben?"]]][c])
		_finde("dienst") })
	# Hagrid und die Zähne
	var ha := _wer("hagrid", "g_hagrid", Vector3(4.6, 0, -8.6), PI, "Hagrid")
	_marke("hagrid", Vector3(4.6, 0, -8.6), 3.2)
	_it({ "pos": func(): return ha.global_position, "r": 2.3, "label": "Hagrid um ein Gutachten bitten", "on_done": func():
		_marke_weg("hagrid")
		ha.face_point(g.active.global_position)
		await g.say([["hagrid", "Vor Gericht? Mit ’nem Tier? Das hab ich schon mal gemacht!"], ["filch", "Und?"], ["hagrid", "Haushoch verloren."], ["hagrid", "Aber jetz’ weiß ich, was man NICH’ sagen darf. Ich helf dir, Argus."],
			["hagrid", "Mach mal ’Aaa’, Kleine. Eins, zwei … vier. Vier Zähne. Und der hier wackelt wie’n Kuhschwanz."], ["norris", "Mrrrr."], ["hagrid", "Damit kriegt die kein’ Pudding klein. Ich schreib’s dir auf."]])
		_finde("zahn") })
	while habe.size() < 4 or ui.dialog_active:
		var t := "Such Beweise für [b]Mrs. Norris’[/b] Unschuld  [b]%d/4[/b]" % habe.size()
		for e in [["feder", "Der Tatort: drei Federn im Korridor"], ["absatz", "Etwas Rosafarbenes am Boden (für die Katze)"], ["dienst", "Wo war sie um 22.14 Uhr? Snape weiß es"], ["zahn", "Hagrid im Hof versteht was von Zähnen"]]:
			if not e[0] in habe:
				t += "\n• " + e[1]
		_tafel(t)
		await _bild()
	await g.wait(1.4 if not schnell else 0.1)
	pk["Spuren"] = 10
	g.control_lock = true
	_raeumen()

# ---------------------------------------------------------------- 2: Bei Umbridge
func _buero() -> void:
	var ui: GameUI = g.ui
	await ui.fade(1.0, 0.3)
	ui.show_hud(false)
	g.set_camera_behind(g.filch)
	if g.active != g.cat:
		g.switch_actor(g.cat)
	g.no_switch = true
	g.dark_level = false
	var um := _wer("um", "g_umbridge", Vector3(-92, Y0, -48.72), 0.0, "Dolores Umbridge")
	um.manual = true
	um.set_solid(false)
	um.rig.sit = 1.0
	um.rig.seat_h = 0.5
	um.rig.idle_type = "look"
	schachtel = _ding(HdProps.make("Hutschachtel", Vector3.ZERO), Vector3(-95.3, Y0 + 0.555, -48.9))
	deckel = _ding(HdProps.make("Hutschachtel_Deckel", Vector3.ZERO), Vector3(-95.3, Y0 + 0.80, -48.9))
	var korb := _ding(HdProps.make("Eimer", Vector3.ZERO), Vector3(-89.0, Y0, -48.6))
	var zettel := _ding(HdProps.make("Quittung", Vector3.ZERO, 0.6), korb.global_position + Vector3(0, 0.27, 0))
	zettel.rotation = Vector3(0.7, 0.6, 0.2)
	g.place_actor(g.filch, Vector3(0, 0.05, -50.0), 0.0)
	g.place_actor(g.cat, Vector3(-92, Y0 + 0.02, -43.75), PI)
	g.set_camera_behind(g.cat)
	await ui.show_card("Umbridges Büro", "", "Die Tür steht einen Spalt offen. Für einen Hausmeister zu schmal.", 3.2 if not schnell else 0.1)
	ui.fade(0.0, 0.6)
	g.cine_begin()
	g.cine_shot(Vector3(-90.6, Y0 + 1.9, -44.0), Vector3(-92.4, Y0 + 0.95, -48.6), 58.0)
	await _sag([["umbridge", "„Erlass Nummer 104: Das Miauen auf den Fluren …“ Hihihi."], ["erzaehler", "Alles ist rosa. Sogar die Luft. An den Wänden hängen vierzehn Teller, und die Kätzchen darauf schauen dich an."]])
	g.cine_end()
	g.set_camera_behind(g.cat)
	ui.show_hud(true)
	g.control_lock = false
	ui.tip("Solange sie [b]schreibt[/b], kannst du laufen. Bei „Chrm, chrm“ schaut sie gleich hoch: [b]stillhalten[/b] oder hinter einem Sessel verschwinden. Wer [b]rennt[/b], weckt die Teller.", 10.0)
	var st := { "p": "schreibt", "t": 3.5, "z": 0.0, "weck": 0.0, "horch": false, "raus": false, "erwischt": 0 }
	_it({ "pos": Vector3(-89.2, Y0, -48.2), "r": 1.15, "who": "cat", "hold": 1.4, "label": "Papierkorb durchwühlen", "on_done": func():
		zettel.visible = false
		_finde("quittung")
		g.bubble(g.cat, "Eulenkekse?!", 2.0, 0.9) })
	_it({ "pos": Vector3(-95.0, Y0, -48.2), "r": 1.15, "who": "cat", "hold": 1.4, "label": "An der Hutschachtel horchen", "on_done": func():
		st.horch = true
		g.audio.play("heulen", -14.0, 1.8)
		g.bubble(schachtel, "… schuhu?", 2.2, 0.7) })
	_it({ "pos": Vector3(-95.6, Y0, -46.6), "r": 1.1, "who": "cat", "hold": 1.4, "label": "Teller Nr. 7 abhängen", "on_done": func():
		(teller[6][0] as Node3D).visible = false
		_finde("teller")
		g.bubble(g.cat, "Miau. (Du kommst mit.)", 2.2, 0.9) })
	_it({ "pos": Vector3(-92, Y0, -43.7), "r": 1.2, "who": "cat", "label": "Hinausschlüpfen", "cond": func(): return "quittung" in habe and "teller" in habe and st.horch, "on_done": func(): st.raus = true })
	var kopf := Vector3(-92, Y0 + 1.25, -48.6)
	while not st.raus:
		var dt := await _bild()
		if dt <= 0.0:
			continue
		var cp: Vector3 = g.cat.global_position
		st.t -= dt
		var laut: bool = g.cat.speed > 2.6
		if laut and cp.distance_to(ROSA + Vector3(0, Y0, 0)) < 9.0:
			st.weck += dt
		else:
			st.weck = maxf(0.0, st.weck - dt)
		for i in teller.size():
			_miau(teller[i][1], teller[i][2], st.weck > 0.25 and sin(uhr * 11.0 + i * 1.7) > 0.0)
		if st.weck > 0.7 and st.p == "schreibt":
			st.p = "gleich"
			st.t = 0.35
			g.audio.play("meow", 0.0, 1.7)
			ui.toast("Die Teller miauen!", 1.6)
		match st.p:
			"schreibt":
				um.rig.idle_type = "look"
				um.look_target = null
				if st.t <= 0.0:
					st.p = "gleich"
					st.t = 0.9
					g.bubble(um, "Chrm, chrm.", 1.2, 1.7)
					g.audio.play("fail", -14.0, 1.9)
			"gleich":
				if st.t <= 0.0:
					st.p = "schaut"
					st.t = randf_range(1.5, 2.6)
			"schaut":
				um.look_target = g.cat
				var frei := _frei(kopf, cp + Vector3(0, 0.2, 0))
				if frei:
					st.z += dt * (1.7 if g.cat.speed > 0.35 else 0.10) * g.entdeckt_mul()
				if st.t <= 0.0:
					st.p = "schreibt"
					st.t = randf_range(2.6, 4.4)
		if st.p != "schaut":
			st.z = maxf(0.0, st.z - dt * 0.35)
		ui.detect(g.screen_pos(kopf + Vector3.UP * 0.35) if st.p != "schreibt" or st.z > 0.02 else null, minf(1.0, st.z))
		var lage: String = { "schreibt": "Sie schreibt.", "gleich": "[color=#c8741c]Chrm, chrm …[/color]", "schaut": "[color=#b02a1a]SIE SCHAUT![/color]" }[st.p]
		_tafel("Umbridges Büro   [b]%s[/b]%s%s%s%s" % [lage, "" if "quittung" in habe else "\n• Der Papierkorb riecht nach Eule", "" if st.horch else "\n• In der Hutschachtel raschelt es", "" if "teller" in habe else "\n• Teller Nr. 7 zwinkert (links, tief)", "\n• Zurück zur Tür" if "quittung" in habe and st.horch and "teller" in habe else ""])
		if st.z >= 1.0:
			st.z = 0.0
			st.erwischt += 1
			st.p = "schreibt"
			st.t = 5.0
			g.control_lock = true
			g.audio.play("alert")
			await ui.say([[["umbridge", "Eine KATZE! In MEINEM Büro! Und nicht einmal auf einem Teller!"], ["umbridge", "Husch! HUSCH! Das ist HAUSFRIEDENSBRUCH!"], ["umbridge", "Schon WIEDER?! Ich schreibe einen Erlass! Gegen KATZEN! Gegen … nein. Gegen DICH!"]][mini(st.erwischt - 1, 2)]])
			g.place_actor(g.cat, Vector3(-92, Y0 + 0.02, -43.75), PI)
			g.set_camera_behind(g.cat)
			g.control_lock = false
	ui.detect(null)
	pk["Schleichen"] = maxi(2, 10 - 3 * st.erwischt)
	g.control_lock = true
	(teller[6][0] as Node3D).visible = true
	_raeumen()

func _frei(a: Vector3, b: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(a, b)
	q.exclude = [g.cat.get_rid(), g.filch.get_rid()]
	var r: Dictionary = g.get_world_3d().direct_space_state.intersect_ray(q)
	return r.is_empty() or (r.position as Vector3).distance_to(b) < 0.45

# ---------------------------------------------------------------- 3: Vor Gericht
func _gericht_aufbau() -> void:
	g.dark_level = false
	if g.active != g.filch:
		g.no_switch = false
		g.switch_actor(g.filch)
	g.no_switch = true
	g.filch.set_lantern_mode(3)
	g.place_actor(g.filch, Vector3(-78.15, Y0 + 0.02, -42.0), PI / 2)
	_angeklagte()
	var ri := _wer("bones", "g_bones", Vector3(-72, Y0 + 1.56, -50.35), 0.0, "Amelia Bones")
	var hg := _wer("hagrid", "g_hagrid", Vector3(-78.5, Y0, -40.2), PI / 2, "Hagrid (Beistand)")
	var um := _wer("um", "g_umbridge", Vector3(-65.85, Y0, -42.0), -PI / 2, "Dolores Umbridge (Anklage)")
	for e in [["bei1", "w_magie", -74.1], ["bei2", "z_bagman", -69.9]]:
		var b := _wer(e[0], e[1], Vector3(e[2], Y0 + 0.62, -50.3), 0.0, "Beisitzer")
		b.manual = true
		b.set_solid(false)
	for n in [ri, hg, um]:
		n.manual = true
		n.rig.idle_type = "look"
	ri.set_solid(false)
	schachtel = _ding(HdProps.make("Hutschachtel", Vector3.ZERO, 0.4), Vector3(ANKL.x, Y0 + 0.785, ANKL.z + 0.55))
	deckel = _ding(HdProps.make("Hutschachtel_Deckel", Vector3.ZERO, 0.4), schachtel.global_position + Vector3(0, 0.245, 0))
	_ding(HdProps.make("Dienstbuch", Vector3.ZERO, 1.2), Vector3(VERT.x, Y0 + 0.785, VERT.z - 0.4))
	_ding(HdProps.make("Feder_Hermes", Vector3.ZERO, 0.5), Vector3(VERT.x + 0.1, Y0 + 0.785, VERT.z + 0.1))
	_ding(HdProps.make("Teetasse_Rosa", Vector3.ZERO, 0.5), Vector3(ANKL.x, Y0 + 0.785, ANKL.z - 0.45))
	var i := 0
	for e in ["w_eulop", "e_augusta", "w_blotts", "e_xeno", "w_ollivander", "g_balai", "e_molly", "w_fortescue", "w_skower", "z_archie"]:
		var r := i % 3
		var x: float = [-79.4, -77.3, -75.0, -69.2, -67.0, -64.8][(i * 5) % 6]
		var n := _wer("pub%d" % i, e, Vector3(x, Y0 + 0.02 + r * 0.32, -36.4 + r * 1.55 - 0.02), PI, "Zuschauer")
		n.manual = true
		n.set_solid(false)
		n.rig.sit = 1.0
		n.rig.seat_h = 0.46
		i += 1

func _angeklagte() -> void:
	g.place_actor(g.cat, STUHL + Vector3(0, Y0 + 0.545, 0.02), PI)
	g.cat_pinned = true
	g.cat.frozen = true

func _klopf(n := 2) -> void:
	for i in n:
		var tw := hammer.create_tween()
		tw.tween_property(hammer, "rotation:x", -0.6, 0.09)
		tw.tween_property(hammer, "rotation:x", 0.0, 0.07)
		await g.get_tree().create_timer(0.16).timeout
		g.audio.play("clank", -1.0, 0.75)
		await g.get_tree().create_timer(0.12).timeout

func _cam(wer: String) -> void:
	match wer:
		"zeuge": g.cine_shot(Vector3(-71.2, Y0 + 1.75, -42.9), Vector3(-72.05, Y0 + 1.42, -45.8), 40.0)
		"filch": g.cine_shot(Vector3(-75.4, Y0 + 1.55, -43.2), Vector3(-78.1, Y0 + 1.42, -41.8), 40.0)
		"umbridge": g.cine_shot(Vector3(-68.6, Y0 + 1.6, -43.0), Vector3(-65.9, Y0 + 1.12, -41.8), 40.0)
		"richterin": g.cine_shot(Vector3(-72.6, Y0 + 2.5, -46.4), Vector3(-72.0, Y0 + 3.0, -50.3), 40.0)
		"norris": g.cine_shot(Vector3(-71.6, Y0 + 1.0, -42.6), Vector3(-72.0, Y0 + 0.78, -40.8), 40.0)
		"saal": g.cine_shot(Vector3(-79.6, Y0 + 4.2, -35.0), Vector3(-71.0, Y0 + 1.3, -45.5), 62.0)

# Rede mit Schnitt auf den, der spricht
func _rede(zeilen: Array) -> void:
	var zeuge := ["percy", "lockhart", "teller"]
	for z in (zeilen if not schnell else zeilen.slice(0, 1)):
		var w: String = z[0]
		if w in zeuge or (w == "umbridge" and leute.has("um") and leute.um.has_meta("zeuge")):
			_cam("zeuge")
		elif w in ["filch", "hagrid"]:
			_cam("filch")
		elif w == "umbridge":
			_cam("umbridge")
		elif w == "bones":
			_cam("richterin")
		elif w == "norris":
			_cam("norris")
		await g.ui.say([z])

func _verhandlung() -> void:
	var ui: GameUI = g.ui
	await ui.fade(1.0, 0.3)
	ui.show_hud(false)
	_gericht_aufbau()
	await ui.show_card("Das Zaubereiministerium", "Gerichtssaal Zehn", "17. April 1996. Das Zaubergamot gegen Mrs. Norris, Katze, ohne festen Vornamen.", 3.8 if not schnell else 0.1)
	g.cine_begin()
	ui.fade(0.0, 0.8)
	await g.cine_move(Vector3(-72, Y0 + 5.6, -33.2), Vector3(-72, Y0 + 2.4, -48), Vector3(-72.0, Y0 + 1.9, -38.4), Vector3(-72, Y0 + 2.0, -48), 4.0 if not schnell else 0.1, 60.0, 50.0)
	_klopf(3)
	await _rede([["bones", "Ruhe im Saal. Verhandelt wird die Sache HERMES. Den Vorsitz führe ich, Amelia Bones."], ["bones", "Angeklagt ist … steht das hier richtig? Eine KATZE."], ["norris", "Mrau."], ["bones", "Zu Protokoll: Die Angeklagte sagt ’Mrau’."],
		["umbridge", "Chrm, chrm. Die Anklage fordert Hausverbot. Auf Lebenszeit. Auf ALLE NEUN."], ["bones", "Und die Verteidigung?"], ["filch", "Argus Filch. Hausmeister. Ich hab noch nie jemanden verteidigt. Sonst bin ich immer die ANKLAGE."],
		["hagrid", "Und ich bin der Beistand! Ich hab schon mal ’n Prozess mitgemacht!"], ["bones", "Mit welchem Ergebnis?"], ["hagrid", "Ähm. Er is’ … weggeflogen."]])
	g.cine_end()
	g.control_lock = true
	if not schnell:
		await g.choose("So läuft das Kreuzverhör", ["Verstanden, Euer Ehren"], "Geh die Aussagen der Zeugen durch.\n\n[b]Nachhaken[/b] kostet nichts und bringt oft etwas ans Licht.\n[b]Einspruch![/b] ist für Lügen: Such den Beweis aus, der [i]genau dieser Aussage[/i] widerspricht.\n[b]Hagrid fragen[/b] hilft, macht aber keinen guten Eindruck.\n\nLiegst du daneben, verliert die Richterin [b]Geduld[/b].", false)
	await _zeuge_percy()
	await _zeuge_lockhart()
	await _zeugin_umbridge()
	pk["Kreuzverhör"] = maxi(15, 45 - 5 * fehler - 3 * tipps)
	pk["Nachgehakt"] = int(round(12.0 * minf(1.0, gefragt.size() / 10.0)))
	if fehler == 0:
		g.erfolge.gib("einspruch")
	if gefragt.size() >= 12:
		g.erfolge.gib("nachhaken")
	await _kronzeuge()

func _in_den_stand(key: String, datei: String, nm: String) -> Npc:
	var n := _wer(key, datei, Vector3(-72, Y0 + 0.10, -45.85), 0.0, nm)
	n.manual = true
	n.set_solid(false)
	n.rig.idle_type = "look"
	return n

func _zeuge_percy() -> void:
	var n := _in_den_stand("percy", "percy", "Percy Weasley")
	g.cine_begin()
	await _rede([["bones", "Der erste Zeuge."], ["percy", "Percy Ignatius Weasley. Juniorassistent des Ministers. Ich habe eine eigene Tür."], ["percy", "Hermes war mehr als eine Eule. Er war … PÜNKTLICH."]])
	g.cine_end()
	await _verhoer({ "wer": "percy", "titel": "Percy Weasley", "noetig": ["dienst"], "aussagen": [
		{ "t": "Am Abend des 14. April schickte ich Hermes mit einem wichtigen Brief nach Hogwarts.", "n": [["filch", "Wie wichtig?"], ["percy", "Er riet meinem Bruder Ronald, sich bessere Freunde zu suchen."], ["filch", "Netter Bruder."], ["percy", "DANKE."]] },
		{ "t": "Hermes war in seinem ganzen Leben nie zu spät. Nicht ein einziges Mal.", "n": [["filch", "Und wenn doch?"], ["percy", "Dann ging meine UHR falsch."]] },
		{ "t": "Um 22.14 Uhr wurde er im Korridor von dieser Katze gefressen. So steht es im Protokoll.", "b": "dienst", "n": [["filch", "Waren Sie DABEI?"], ["percy", "Ich war beim Protokoll dabei. Das ist besser."], ["filch", "Wer hat’s geschrieben?"], ["percy", "Das … Es ist rosa."]],
			"ok": [["filch", "22.14 Uhr! Da war sie im KERKER! Steht im Dienstbuch! Mit Unterschrift!"], ["percy", "Das ist … das ist Professor Snapes Handschrift. Man kann die Verachtung lesen."], ["percy", "Aber wenn das DIENSTBUCH stimmt, dann ist das PROTOKOLL falsch."], ["percy", "Und wenn ein PROTOKOLL falsch sein kann …"], ["erzaehler", "Percy Weasley nimmt die Brille ab, putzt sie, setzt sie wieder auf. Die Welt ist immer noch dieselbe. Das macht es schlimmer."]] },
		{ "t": "Von Hermes blieben nur drei Federn. Mehr nicht. Drei!", "n": [["filch", "Drei Federn. Von einer GANZEN Eule. Kein Schnabel? Keine Füße?"], ["percy", "Ich … habe nicht nachgezählt. Ich konnte nicht."]] }],
		"tipp": "Schau ma’, WANN das gewesen sein soll. Und wo die Kleine da war. Haste nich’ so’n Buch?" })
	n.queue_free()
	leute.erase("percy")

func _zeuge_lockhart() -> void:
	var n := _in_den_stand("lockhart", "g_lockhart", "Gilderoy Lockhart")
	g.cine_begin()
	await _rede([["umbridge", "Die Anklage ruft einen SACHVERSTÄNDIGEN für Raubtiere. Freundlich ausgeliehen vom St.-Mungo-Hospital."], ["lockhart", "Guten Tag! Was für ein schöner Saal! Und so viele Leute! Sind die alle wegen MIR hier?"], ["lockhart", "Eine Frage vorweg: Wer bin ich?"], ["bones", "Das soll eigentlich ICH fragen."]])
	g.cine_end()
	await _verhoer({ "wer": "lockhart", "titel": "Gilderoy Lockhart", "noetig": ["zahn", "feder"], "egal": true, "aussagen": [
		{ "t": "Ich bin Experte für gefährliche Tiere! Ich habe ein Buch darüber geschrieben. Oder darin gewohnt.", "n": [["filch", "Welches Buch?"], ["lockhart", "Das mit dem hübschen Mann vorne drauf! … Bin das ICH?!"]] },
		{ "t": "Die Eule wurde mit einem einzigen, gewaltigen BISS erledigt! Zack! Alle Zähne!", "b": "zahn", "n": [["filch", "Mit wie vielen Zähnen?"], ["lockhart", "Mindestens … wie viele hat man denn so? Ich habe SEHR viele. Sehen Sie? Pling!"]],
			"ok": [["filch", "Alle Zähne? Sie hat VIER! Und einer WACKELT!"], ["hagrid", "Hab ich selbst gezählt! Ich kann bis sieben!"], ["bones", "Die Angeklagte öffne bitte den Mund."], ["norris", "Mraaaaa."], ["bones", "… Wir haben genug gesehen. Zu Protokoll: Es ist traurig."]] },
		{ "t": "An den Federn erkennt man ganz genau, wo die Bestie sie herausgerissen hat.", "b": "feder", "n": [["filch", "Haben Sie die Federn ANGESEHEN?"], ["lockhart", "Ich habe sie UNTERSCHRIEBEN! Mit herzlichem Gruß!"]],
			"ok": [["filch", "Herausgerissen?! Die sind ABGESCHNITTEN! Gerade! Mit einer Schere!"], ["lockhart", "Oh! Sie haben recht! Ich habe auch mal etwas abgeschnitten bekommen. Mein Gedächtnis, glaube ich."], ["bones", "Eine Katze mit Schere, Miss Umbridge?"], ["umbridge", "Sehr … GERISSEN, diese Tiere."]] },
		{ "t": "Und zum Schluss gebe ich allen ein Autogramm! Auch der Katze!", "n": [["filch", "Sie will keins."], ["norris", "Mrau."], ["filch", "… Sie will DOCH eins."], ["lockhart", "Mit wem habe ich das Vergnügen? Ach, was frage ich. Mit wem hat die KATZE das Vergnügen?"]] }],
		"tipp": "Der redet von Zähnen, als hätt’ er selber welche im Kopf statt … na ja. Un’ schau dir die Federn unten ma’ GENAU an." })
	n.queue_free()
	leute.erase("lockhart")

func _zeugin_umbridge() -> void:
	g.cine_begin()
	await _rede([["filch", "Die Verteidigung ruft … Frau Umbridge."], ["umbridge", "MICH?! Hihihi. Argus! Nach allem, was ich für Sie getan habe! Die Peitschengenehmigung lag schon auf meinem Schreibtisch!"], ["filch", "…"], ["hagrid", "Argus? Alles klar?"], ["filch", "Sie … war so schön gestempelt."], ["norris", "Mrau."], ["filch", "In den Zeugenstand. BITTE."]])
	var um: Npc = leute.um
	um.global_position = Vector3(-72, Y0 + 0.10, -45.85)
	um.face(0.0)
	um.set_solid(false)
	um.set_meta("zeuge", true)
	g.cine_end()
	await _verhoer({ "wer": "umbridge", "titel": "Dolores Umbridge", "noetig": ["absatz", "quittung"], "aussagen": [
		{ "t": "Am Abend des 14. April saß ich in meinem Büro und trank Tee. Mit vier Stück Zucker.", "n": [["filch", "Zeugen?"], ["umbridge", "Meine Kätzchen. Vierzehn Stück. Sie lügen NIE."], ["filch", "Das merk ich mir."]] },
		{ "t": "In diesem zugigen Korridor bin ich seit Wochen nicht gewesen. Meine Schuhe vertragen das nicht.", "b": "absatz", "n": [["filch", "Was sind das für Schuhe?"], ["umbridge", "Samt. Mit Schleife. Handgenäht von jemandem, der es nicht durfte."]],
			"ok": [["filch", "Seit WOCHEN nicht?! Und wer hat dann DAS in meinen Boden getreten? Klein! Mit Schleife! Und PUDER!"], ["bones", "Miss Umbridge. Heben Sie bitte den Fuß."], ["umbridge", "Chrm. Chrm. Ich … habe vielleicht einmal kurz … GELÜFTET."], ["filch", "Auf meinem Boden! Den hatte ich GERADE GEWISCHT!"]] },
		{ "t": "Eulen sind mir zuwider. In meinem Büro gibt es nichts für Eulen. Keinen Krümel.", "b": "quittung", "n": [["filch", "Gar nichts?"], ["umbridge", "Nur Tee, Teller und Disziplin."]],
			"ok": [["filch", "Zwei Kilo EULENKEKSE! Am sechzehnten! Auf IHREN Namen!"], ["umbridge", "Die esse ich SELBST! Zum Tee!"], ["bones", "Eulenkekse."], ["umbridge", "Sie sind sehr … MAUSIG."], ["hagrid", "Moment ma’. Wer kauft denn Kekse für ’ne TOTE Eule?"], ["erzaehler", "Es wird still. Hagrid hat etwas Kluges gesagt. Am meisten erschrickt Hagrid."]] },
		{ "t": "Ich bin die größte Katzenfreundin im ganzen Ministerium. Fragen Sie, wen Sie wollen!", "n": [["filch", "Mögen Sie auch welche, die nicht auf PORZELLAN sind?"], ["umbridge", "Die haaren."]] }],
		"tipp": "Die will nie im Korridor gewesen sein? Mit DEN Schuhen? Un’ was da im Papierkorb war, das is’ doch kein Tee." })

func _kronzeuge() -> void:
	var ui: GameUI = g.ui
	g.cine_begin()
	await _rede([["umbridge", "Das beweist GAR nichts! Niemand hat etwas GESEHEN!"], ["filch", "Doch."], ["filch", "Die Verteidigung ruft … TELLER NUMMER SIEBEN."], ["bones", "Einen TELLER?"], ["filch", "Sie hat selbst gesagt: Die Kätzchen lügen nie."]])
	var um: Npc = leute.um
	um.remove_meta("zeuge")
	um.global_position = Vector3(-65.85, Y0, -42.0)
	um.face(-PI / 2)
	var t := HdProps.make("Zierteller", Vector3.ZERO, 0.0, { "scale": 1.6 })
	var m := _tellerdeckel(t, load("res://assets/env/teller.png"), 6)
	_ding(t, STAND + Vector3(0, Y0 + 1.32, 0.62))
	t.rotation.x = -0.12
	g.cine_shot(Vector3(-71.6, Y0 + 1.6, -43.4), Vector3(-72.0, Y0 + 1.38, -45.2), 34.0)
	_miau(m, 6, true)
	g.audio.play("meow", 0.0, 1.8)
	await ui.say([["teller", "Miii."]])
	_miau(m, 6, false)
	await _rede([["bones", "Was sagt der Zeuge?"], ["norris", "Mrau? Mrrr. Mrau."]])
	_miau(m, 6, true)
	g.cine_shot(Vector3(-71.6, Y0 + 1.6, -43.4), Vector3(-72.0, Y0 + 1.38, -45.2), 34.0)
	await ui.say([["teller", "Mi! Mimimi. MI."]])
	_miau(m, 6, false)
	await _rede([["filch", "Sie sagt: Er sagt: Die Eule LEBT. Und sie ist HIER. In diesem SAAL."], ["bones", "WO?"]])
	var falsch := 0
	var versucht := []
	while true:
		var c: int = await g.choose("Wo steckt Hermes?", ["In Lockharts Haar", "In der Hutschachtel", "Unter Hagrids Mantel"], "", false)
		if c == 1:
			break
		if not c in versucht:
			versucht.append(c)
			falsch += 1
		await _rede([[["filch", "In LOCKHARTS HAAR!"], ["erzaehler", "Man sieht nach. Man findet einen Kamm, zwei Verlobungsringe und eine kleinere Bürste. Keine Eule."]], [], [["hagrid", "Unter MEI’M Mantel? Da is’ nur … ähm. Schaut da lieber nich’ nach."], ["bones", "Wir schauen da lieber nicht nach."]]][c])
	pk["Hermes"] = 8 - 3 * falsch
	_cam("umbridge")
	g.audio.play("heulen", -8.0, 1.8)
	g.bubble(schachtel, "SCHUHU!", 2.4, 0.8)
	await _rede([["filch", "Die HUTSCHACHTEL!"], ["umbridge", "Das war … mein MAGEN."], ["bones", "Ihr Magen sagt ’Schuhu’?"], ["umbridge", "Ich … muss … WEG!"]])
	g.cine_end()
	g.control_lock = true

# ---- Das Kreuzverhör selbst: Aussagen blättern, nachhaken, Beweis vorlegen
func _verhoer(z: Dictionary) -> void:
	var ui: GameUI = g.ui
	var offen: Array = z.noetig.duplicate()
	var i := 0
	g.cine_begin()
	ui.letterbox(false, 0.2)
	while not offen.is_empty():
		_cam("zeuge")
		var tat := await _tafel_verhoer(z, i, offen)
		var a: Dictionary = z.aussagen[i]
		match tat:
			"vor": i = (i + 1) % z.aussagen.size()
			"zurueck": i = (i - 1 + z.aussagen.size()) % z.aussagen.size()
			"nach":
				gefragt["%s%d" % [z.wer, i]] = true
				await _rede(a.n)
			"tipp":
				tipps += 1
				_cam("filch")
				await ui.say([["hagrid", z.tipp]])
			"beweis":
				var b := await _mappe()
				if b == "":
					continue
				if a.get("b", "") == b and b in offen:
					offen.erase(b)
					await _einspruch()
					g.audio.play("success", -4.0)
					await _rede(a.ok)
				else:
					fehler += 1
					geduld -= 1
					g.audio.play("fail", -4.0)
					await _einspruch()
					_klopf(1)
					await _rede([[["bones", "Mr. Filch. Was hat das mit der Aussage zu tun?"], ["filch", "Es … liegt gut in der Hand."]], [["bones", "Abgelehnt."], ["filch", "ICH LEHNE DIE ABLEHNUNG AB!"], ["bones", "Abgelehnt."]], [["bones", "Das ist ein Beweis. Nur leider für nichts."]], [["bones", "Wollen Sie das wirklich dem Zaubergamot zeigen?"], ["filch", "Jetzt nicht mehr."]]].pick_random())
					if geduld <= 0:
						geduld = 5
						_klopf(3)
						await _rede([["bones", "Zehn Minuten Pause! Mr. Filch, trinken Sie einen Tee. Und SORTIEREN Sie Ihre Unterlagen."], ["hagrid", "Bei Seidenschnabel hat’s auch so angefang’n."]])
	g.cine_end()
	g.control_lock = true

func _tafel_verhoer(z: Dictionary, i: int, offen: Array) -> String:
	var ui: GameUI = g.ui
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var pa := PanelContainer.new()
	pa.add_theme_stylebox_override("panel", ui.parchment(0.96))
	ui.place(pa, Control.PRESET_CENTER_BOTTOM, -640, -262, 640, -24)
	ui.full.add_child(pa)
	ui.choice_panel = pa
	pa.set_meta("pflicht", true)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	pa.add_child(v)
	var kopf := HBoxContainer.new()
	v.add_child(kopf)
	var nm: Label = ui.lbl(24, Color(0.55, 0.12, 0.08), ui.font_b)
	nm.text = "%s   ·   Aussage %d von %d" % [z.titel, i + 1, z.aussagen.size()]
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kopf.add_child(nm)
	var ge: Label = ui.lbl(20, Color(0.35, 0.24, 0.14), ui.font_b)
	ge.text = "Geduld der Richterin  " + "■".repeat(geduld) + "□".repeat(5 - geduld)
	kopf.add_child(ge)
	var tx: Label = ui.lbl(28, Color(0.16, 0.11, 0.07), ui.font_i)
	tx.text = "„%s“" % z.aussagen[i].t
	tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tx.custom_minimum_size = Vector2(1220, 78)
	v.add_child(tx)
	var re := HBoxContainer.new()
	re.add_theme_constant_override("separation", 12)
	re.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(re)
	var st := { "tat": "" }
	for e in [["◄ Zurück", "zurueck", 170], ["Nachhaken" + (" ✓" if gefragt.has("%s%d" % [z.wer, i]) else ""), "nach", 210], ["EINSPRUCH!", "beweis", 250], ["Hagrid fragen", "tipp", 210], ["Weiter ►", "vor", 170]]:
		var b: Button = ui.button(e[0], "")
		b.custom_minimum_size = Vector2(e[2], 54)
		b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(func(): st.tat = e[1])
		b.set_meta("tat", e[1])
		re.add_child(b)
		if e[1] == "vor":
			b.call_deferred("grab_focus")
	pa.set_meta("verhoer", [z, i, offen, st])
	while st.tat == "":
		await g.get_tree().process_frame
	pa.queue_free()
	ui.choice_panel = null
	g.audio.play("click", -6.0)
	return st.tat

func _mappe() -> String:
	var ui: GameUI = g.ui
	var pa := PanelContainer.new()
	pa.add_theme_stylebox_override("panel", ui.parchment(0.98))
	ui.place(pa, Control.PRESET_CENTER, -600, -310, 600, 310)
	ui.full.add_child(pa)
	ui.choice_panel = pa
	pa.set_meta("pflicht", true)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	pa.add_child(v)
	var ti: Label = ui.lbl(32, Color(0.45, 0.15, 0.08), ui.font_b)
	ti.text = "Welcher Beweis widerlegt diese Aussage?"
	ti.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(ti)
	var gr := GridContainer.new()
	gr.columns = 2
	gr.add_theme_constant_override("h_separation", 12)
	gr.add_theme_constant_override("v_separation", 10)
	v.add_child(gr)
	var st := { "b": "?" }
	for id in habe:
		var b: Button = ui.button("", "")
		b.custom_minimum_size = Vector2(572, 136)
		b.pressed.connect(func(): st.b = id)
		b.set_meta("beweis", id)
		gr.add_child(b)
		if bilder.has(id):
			var tr := TextureRect.new()
			tr.texture = bilder[id]
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(tr)
			tr.position = Vector2(8, 10)
			tr.set_deferred("size", Vector2(116, 116))
		var r: RichTextLabel = ui.rich(18, Color(0.2, 0.14, 0.08))
		r.set_anchors_preset(Control.PRESET_FULL_RECT)
		r.offset_left = 134; r.offset_right = -12; r.offset_top = 12
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.text = "[b]%s[/b]\n%s" % [BEWEISE[id][0], BEWEISE[id][1]]
		b.add_child(r)
		if id == habe[0]:
			b.call_deferred("grab_focus")
	var zu: Button = ui.button("Doch keinen", "")
	zu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	zu.pressed.connect(func(): st.b = "")
	zu.set_meta("beweis", "")
	v.add_child(zu)
	while st.b == "?":
		await g.get_tree().process_frame
	pa.queue_free()
	ui.choice_panel = null
	return st.b

# Der große Moment: gezackte Sprechblase, Wackeln, Tischklopfen
func _einspruch() -> void:
	_cam("filch")
	g.audio.play("clank", 0.0, 0.6)
	_stimme(["filch", "EINSPRUCH!"])
	g.cam_shake = 0.6
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.ui.full.add_child(c)
	var gr: Vector2 = g.ui.full.size
	var m := gr * Vector2(0.5, 0.42)
	var zack := PackedVector2Array()
	for i in 36:
		var r := 1.0 if i % 2 == 0 else 0.74 + 0.05 * sin(i * 2.7)
		zack.append(Vector2(cos(i * TAU / 36.0) * 470.0 * r, sin(i * TAU / 36.0) * 180.0 * r))
	var bl := Control.new()
	bl.position = m
	c.add_child(bl)
	bl.draw.connect(func():
		var aussen := PackedVector2Array()
		for p in zack:
			aussen.append(p * 1.05 + p.normalized() * 6.0)
		bl.draw_colored_polygon(aussen, Color(0.55, 0.05, 0.03))
		bl.draw_colored_polygon(zack, Color(0.98, 0.95, 0.86)))
	var l: Label = g.ui.lbl(104, Color(0.75, 0.06, 0.03), g.ui.font_b)
	l.text = "EINSPRUCH!"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.position = Vector2(-420, -80)
	l.size = Vector2(840, 160)
	bl.add_child(l)
	bl.scale = Vector2.ONE * 0.2
	bl.rotation = -0.12
	var tw := bl.create_tween()
	tw.tween_property(bl, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(bl, "rotation", -0.05, 0.16)
	await g.get_tree().create_timer(1.0 if not schnell else 0.1).timeout
	c.queue_free()

# ---------------------------------------------------------------- 4: Haltet die Hutschachtel!
func _jagd() -> void:
	var ui: GameUI = g.ui
	if not leute.has("um"):
		await ui.fade(1.0, 0.2)
		_gericht_aufbau()
	var um: Npc = leute.um
	um.manual = false
	um.set_solid(false)
	um.global_position = Vector3(-64.2, Y0, -43.6)
	for d in [schachtel, deckel]:
		if is_instance_valid(d):
			dinge.erase(d)
			d.queue_free()
	schachtel = HdProps.make("Hutschachtel", Vector3.ZERO)
	deckel = HdProps.make("Hutschachtel_Deckel", Vector3(0, 0.245, 0))
	schachtel.add_child(deckel)
	um.add_child(schachtel)
	schachtel.position = Vector3(0, 0.86, 0.36)
	g.cat.frozen = false
	g.cat_pinned = false
	g.no_switch = false
	if g.active != g.cat:
		g.switch_actor(g.cat)
	g.no_switch = true
	g.place_actor(g.cat, STUHL + Vector3(0, Y0 + 0.03, 1.1), PI / 2)
	g.set_camera_behind(g.cat)
	var wa: Array = []
	for e in [["w1", "w_tom", Vector3(-76.0, Y0, -38.6)], ["w2", "w_prod", Vector3(-68.6, Y0, -47.6)]]:
		var w := _wer(e[0], e[1], e[2], 0.0, "Gerichtsdiener")
		w.set_solid(false)
		wa.append([w, 0.0])
	ui.fade(0.0, 0.3)
	ui.show_hud(true)
	g.control_lock = false
	g.audio.play("alert")
	ui.tip("Sie will mit der [b]Hutschachtel[/b] abhauen! Spring sie dreimal an (%s). Lass dich nicht von den Gerichtsdienern einfangen." % taste("interact"), 8.0)
	var st := { "n": 0, "sperre": 0.0, "weg": 0.0, "t": 0.0, "gefangen": 0 }
	_marke("um", func(): return um.global_position, 2.2)
	_it({ "pos": func(): return um.global_position, "r": 1.7, "who": "cat", "immer": true, "label": "ANSPRINGEN!", "cond": func(): return uhr > st.sperre, "on_done": func():
		st.sperre = uhr + 2.8
		st.n += 1
		st.weg = 0.0
		g.cat.velocity.y = 3.4
		g.audio.play("meow", 0.0, 1.3)
		g.audio.play("heulen", -8.0, 1.8 + 0.1 * st.n)
		deckel.rotation = Vector3(0.12 * st.n, 0, -0.1 * st.n)
		deckel.position.y = 0.245 + 0.03 * st.n
		g.bubble(um, ["LASSEN SIE DAS! Ich bin GROSSINQUISITORIN!", "MEIN SAMT!", "NEIN! NICHT DEN DECKEL!"][mini(st.n - 1, 2)], 2.2, 1.9) })
	while st.n < 3:
		var dt := await _bild()
		if dt <= 0.0:
			continue
		st.t += dt
		st.weg -= dt
		var cp: Vector3 = g.cat.global_position
		if st.weg <= 0.0 or um.arrived():
			st.weg = 2.6
			var best := 0
			var bw := -1e9
			for i in RUNDE.size():
				var p: Vector3 = RUNDE[i] + Vector3(0, Y0, 0)
				var wert := p.distance_to(cp) - 0.55 * p.distance_to(um.global_position) + randf() * 3.0
				if p.distance_to(um.global_position) > 3.0 and wert > bw:
					bw = wert
					best = i
			var ziel: Vector3 = RUNDE[best] + Vector3(0, Y0, 0)
			var pf: Array = Wege.weg(g.get_world_3d().direct_space_state, um.global_position, ziel, 0.34)
			um.go(pf if not pf.is_empty() else [ziel], (4.3 + 0.4 * st.n) * g.schwer(0.8, 1.12))
		for w in wa:
			w[1] -= dt
			var n: Npc = w[0]
			if w[1] <= 0.0:
				w[1] = 0.8
				var pw: Array = Wege.weg(g.get_world_3d().direct_space_state, n.global_position, Vector3(cp.x, Y0, cp.z), 0.34)
				if not pw.is_empty():
					n.go(pw, 2.9 * g.schwer(0.75, 1.2))
			if st.t > 3.0 and Vector2(n.global_position.x - cp.x, n.global_position.z - cp.z).length() < 0.62:
				st.gefangen += 1
				st.t = 0.0
				g.audio.play("meow", 0.0, 0.8)
				g.bubble(n, ["Hab ich dich! … AU!", "Die KRATZT!", "Zurück auf den Stuhl!"].pick_random(), 2.0, 2.2)
				g.place_actor(g.cat, STUHL + Vector3(0, Y0 + 0.56, 0), PI)
				g.set_camera_behind(g.cat)
				break
		_tafel("Spring [b]Umbridge[/b] an!   [b]%d/3[/b]" % st.n)
	pk["Jagd"] = clampi(15 - st.gefangen * 2, 7, 15)
	_marke_weg("um")
	g.control_lock = true
	await _freispruch(um)

func _freispruch(um: Npc) -> void:
	var ui: GameUI = g.ui
	await ui.fade(1.0, 0.25)
	ui.show_hud(false)
	for k in ["w1", "w2"]:
		leute[k].queue_free()
		leute.erase(k)
	um.manual = true
	um.global_position = Vector3(-70.6, Y0, -43.4)
	um.face(-0.3)
	schachtel.reparent(g.level_root)
	dinge.append(schachtel)
	schachtel.global_position = Vector3(-71.6, Y0, -42.6)
	schachtel.rotation = Vector3.ZERO
	deckel.position = Vector3(0.42, 0.14, 0.1)
	deckel.rotation = Vector3(0.2, 0.3, -1.2)
	g.place_actor(g.cat, Vector3(-72.4, Y0 + 0.02, -42.1), 2.4)
	g.cat.frozen = true
	var pe := _in_den_stand("percy", "percy", "Percy Weasley")
	pe.global_position = Vector3(-73.4, Y0, -43.6)
	pe.face(1.2)
	g.no_switch = false
	g.switch_actor(g.filch)
	g.place_actor(g.filch, Vector3(-73.9, Y0 + 0.02, -42.0), 1.5)
	var eule := _ding(HdProps.make("Eule", Vector3.ZERO, 0.0), schachtel.global_position + Vector3(0, 0.12, 0))
	g.cine_begin()
	g.cine_shot(Vector3(-71.2, Y0 + 1.25, -39.6), Vector3(-71.8, Y0 + 0.75, -43.0), 48.0)
	ui.fade(0.0, 0.4)
	var tw := eule.create_tween()
	tw.tween_property(eule, "global_position", Vector3(-72.4, Y0 + 2.3, -42.9), 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(eule, "global_position", Vector3(-73.42, Y0 + 1.80, -43.62), 0.6)
	g.audio.play("heulen", -4.0, 1.7)
	await g.cine_wait(1.6)
	await _sag([["percy", "HERMES!"], ["erzaehler", "Hermes landet auf Percys Kopf. Er hat zugenommen. Eulenkekse."], ["percy", "Du bist DREI TAGE zu spät."], ["percy", "… Das macht nichts. Das macht überhaupt nichts."]])
	g.cine_shot(Vector3(-72.6, Y0 + 2.5, -46.4), Vector3(-72.0, Y0 + 3.0, -50.3), 40.0)
	await _sag([["bones", "Miss Umbridge. Warum steckt man eine Eule in eine HUTSCHACHTEL?"], ["umbridge", "Sie hatte einen Brief! Ich lese ALLE Briefe! Und dann hat sie mich GEBISSEN! Da brauchte ich … eine Erklärung für die Federn."], ["bones", "Und da kam zufällig eine Katze vorbei."]])
	_klopf(3)
	await _sag([["bones", "FREISPRUCH! In allen neun Leben!"], ["bones", "Und Miss Umbridge schreibt hundertmal: ’Ich soll keine Eulen einsperren.’"], ["umbridge", "Hihi. Womit denn?"], ["bones", "Mit Ihrer EIGENEN Feder."], ["erzaehler", "Zum ersten Mal an diesem Tag hört man kein „Hihihi“."]])
	g.cine_shot(Vector3(-72.2, Y0 + 1.5, -39.6), Vector3(-72.2, Y0 + 1.15, -43.2), 46.0)
	um.face_point(g.filch.global_position)
	await _sag([["umbridge", "Argus! Die Peitschengenehmigung! Ich könnte sie noch heute UNTERSCHREIBEN! Sie müssen nur sagen, dass es die Katze war!"]])
	var c: int = await g.choose("Zwanzig Jahre hat Filch auf diese Genehmigung gewartet.", ["„Behalten Sie sie.“", "„… Kann ich sie TROTZDEM haben?“", "„Fragen Sie meine Anwältin.“"], "", false)
	await _sag([[["filch", "Behalten Sie sie."], ["filch", "Peitschen haaren nicht. Aber sie schnurren auch nicht."]],
		[["filch", "… Kann ich sie TROTZDEM haben? So als … Andenken?"], ["bones", "NEIN."], ["filch", "War nur ’ne Frage."]],
		[["filch", "Fragen Sie meine Anwältin."], ["norris", "Mrau."], ["filch", "Sie sagt: Nein. Und noch was, aber das übersetz ich nicht."]]][c])
	pk["Schlusswort"] = 10 - 5 * int(c == 1)
	await ui.fade(1.0, 0.6)
	g.cine_end()
	_raeumen()
	# Daheim
	g.cat.frozen = false
	g.cat_pinned = false
	g.place_actor(g.filch, Vector3(-0.7, 0.05, -55.4), 0.9)
	g.place_actor(g.cat, Vector3(0.5, 0.05, -54.5), -2.3)
	g.cine_begin()
	g.cine_shot(Vector3(0.9, 0.75, -57.2), Vector3(0.0, 0.70, -54.9), 46.0)
	ui.fade(0.0, 0.6)
	await _sag([["erzaehler", "Am selben Abend, im Korridor."], ["filch", "Freigesprochen. In allen Punkten. Meine kleine, unschuldige …"], ["filch", "Mrs. Norris? Was hast du da im Mund?"], ["norris", "…"]])
	var fe := _ding(HdProps.make("Feder_Hermes", Vector3.ZERO, 0.8), g.cat.global_position + Vector3(-0.12, 0.22, -0.16))
	fe.create_tween().tween_property(fe, "global_position:y", 0.02, 1.4)
	await g.cine_wait(1.6)
	await _sag([["filch", "…"], ["filch", "Das hab ich nicht gesehen."], ["norris", "Mrau."], ["filch", "Er hatte ja noch genug."]])
	g.cine_end()
	g.control_lock = true

# ---------------------------------------------------------------- Abrechnung
func punkte() -> int:
	var s := 0
	for k in pk:
		s += int(pk[k])
	return clampi(s, 0, 100)

func _ende() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	ui.set_objective("")
	var p := punkte()
	g.erfolge.gib("anwalt", true)
	var pd: Dictionary = g._progress()
	var best := maxi(p, int(pd.get("prozess", 0)))
	pd["prozess"] = best
	g._store_progress(pd)
	Tagesheft.melden(g, "prozess", p)
	if g.dev_mode != "":
		print("DEV: Prozess %d Punkte %s, Fehler %d, gefragt %d, Tipps %d, %d s" % [p, pk, fehler, gefragt.size(), tipps, int(uhr)])
	var info := ""
	for k in pk:
		info += "%s: [b]%d[/b]   " % [k, pk[k]]
	info += "\n\nUrteil über den Anwalt: [i]„%s“[/i]\nBester Prozess bisher: %d von 100" % [["Die Katze hat sich praktisch selbst verteidigt.", "Laut. Aber wirksam.", "Solide. Bitte beim nächsten Mal ohne Mopp.", "Das Zaubergamot verneigt sich. Vor der Katze."][clampi(p / 26, 0, 3)], best]
	var c: int = await g.choose("Einspruch!: %d von 100" % p, ["In Berufung gehen (noch mal)", "Hauptmenü"], info, false)
	g.control_lock = true
	if c == 1:
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
	await ui.fade(1.0, 0.3)
	_raeumen()
	g.cat.frozen = false
	g.cat_pinned = false
	g.no_switch = false

func _stimme(z: Array) -> void:
	g.audio.speak(z[0], z[1])
