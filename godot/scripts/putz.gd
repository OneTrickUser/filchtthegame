# „Frühjahrsputz“ (Bonusgeschichte, März 1996): Umbridge will nur noch Hexen und Zauberer im Schloss beschäftigen. Filch soll bis zum Abend
# beweisen, dass es je einen Hausmeister ohne Zauberkraft gab. Hinter einem Wandteppich liegt der Kreuzgang der Gründer: acht Wandbilder
# unter tausend Jahren Dreck. Freigeschrubbt erwachen sie und erzählen von Hankerton Humble, dem ersten Hausmeister.
#   Werkzeug: 1 Mopp (Ruß, muss ausgespült werden), 2 Lauge (weicht Krusten ein), 3 Zahnbürste (Krusten und Kleckse). Jedes Bild hat seine Tücke.
class_name Putz
extends Silvester

const GX := 192
const GY := 128
const RAUM := Rect2(62, -60, 7, 41)
# [Bildmitte, Wandrichtung (Gier), Breite, Tücke, Klecksfarbe]
const ORTE := [
	[Vector3(62.06, 2.05, -25.0), PI / 2, 3.6, "", Color(0.2, 0.2, 0.2)],
	[Vector3(68.94, 2.05, -29.5), -PI / 2, 3.6, "schlamm", Color(0.2, 0.2, 0.2)],
	[Vector3(62.06, 2.05, -34.0), PI / 2, 3.6, "kaugummi", Color(0.82, 0.36, 0.50)],
	[Vector3(68.94, 2.05, -38.5), -PI / 2, 3.6, "schleim", Color(0.22, 0.46, 0.08)],
	[Vector3(62.06, 2.05, -43.0), PI / 2, 3.6, "peeves", Color(0.05, 0.06, 0.20)],
	[Vector3(68.94, 2.05, -47.5), -PI / 2, 3.6, "streit", Color(0.30, 0.20, 0.10)],
	[Vector3(62.06, 2.05, -52.0), PI / 2, 3.6, "flut", Color(0.16, 0.18, 0.12)],
	[Vector3(65.5, 2.25, -59.94), 0.0, 4.5, "kalk", Color(0.82, 0.80, 0.74)],
]
const PAR := [55.0, 75.0, 80.0, 80.0, 85.0, 95.0, 90.0, 110.0]
const WZ := [["Mopp", "Wischt Ruß in breiten Bahnen. Wird schmutzig!"], ["Lauge", "Weicht Krusten ein, dann schafft sie auch der Mopp."], ["Zahnbürste", "Klein, aber kratzt alles weg."]]
# Wer spricht aus welcher Stelle des Bildes: [Mitte u, v, Halbmesser]
const KOPF := {
	0: { "gryf": [0.205, 0.265], "huff": [0.40, 0.40], "rav": [0.607, 0.315], "sly": [0.81, 0.34] },
	1: { "gryf": [0.165, 0.265], "rav": [0.37, 0.32], "huff": [0.61, 0.40], "sly": [0.845, 0.34] },
	2: { "gryf": [0.165, 0.265], "huff": [0.325, 0.39], "humble": [0.53, 0.29], "rav": [0.725, 0.32], "sly": [0.865, 0.34] },
	3: { "sly": [0.28, 0.31], "humble": [0.77, 0.30] },
	4: { "gryf": [0.19, 0.30], "peevesb": [0.52, 0.17], "humble": [0.725, 0.31], "huff": [0.895, 0.42] },
	5: { "gryf": [0.22, 0.235], "humble": [0.50, 0.345], "sly": [0.78, 0.30] },
	6: { "humble": [0.505, 0.20] },
	7: { "gryf": [0.155, 0.40], "huff": [0.32, 0.47], "humble": [0.50, 0.34], "rav": [0.68, 0.45], "sly": [0.845, 0.46] },
}
const SZENE := [
	[["gryf", "Freunde! Dieser Hügel ist PERFEKT!"], ["huff", "Er ist nass."], ["rav", "Wir bauen ein Schloss. Mit hundertzweiundvierzig Treppen."], ["sly", "Und wer FEGT hundertzweiundvierzig Treppen?"], ["gryf", "…"], ["gryf", "Darüber reden wir SPÄTER!"], ["filch", "Tausend Jahre später. Ich fege sie. DANKE."]],
	[["rav", "Eine Woche. Das Schloss steht eine WOCHE. Seht euch das AN."], ["gryf", "Ich hab die Schuhe abgeputzt! Am Vorhang!"], ["huff", "Da ist eine Ratte in meiner Suppe."], ["sly", "Das IST deine Suppe, Helga."], ["rav", "Einer von uns muss putzen."], ["erzaehler", "Alle vier sehen sehr interessiert in vier verschiedene Richtungen."], ["filch", "Zauberer. Können Berge versetzen. Aber keinen EIMER."]],
	[["huff", "Und dann stand er in der Tür."], ["humble", "’n Tach. Hankerton Humble. Ich komm wegen dem Dreck."], ["gryf", "Wo ist dein Zauberstab, Mann?"], ["humble", "Hab keinen. Ich hab ’nen MOPP."], ["rav", "Der Mann braucht keinen Zauberstab. Er braucht einen SCHLÜSSEL. Zu allem."], ["filch", "Keinen … Zauberstab? Gar keinen?"], ["norris", "Mrrr."]],
	[["humble", "Herr Slytherin. Da ist was im Rohr."], ["sly", "Da ist NICHTS im Rohr."], ["humble", "Es hat mich angezischt."], ["sly", "Das sind … die Dichtungen."], ["humble", "Es hat AUGEN."], ["sly", "Teure Dichtungen."], ["filch", "Tausend Jahre! TAUSEND JAHRE wusste jemand, dass da ’ne Schlange im Klo ist! Und keiner schreibt’s in die ÜBERGABE!"]],
	[["peevesb", "Hihihi! Ich wohn jetzt hier! Miete zahl ich in STINKBOMBEN!"], ["gryf", "Kann man den wegzaubern?"], ["huff", "Haben wir versucht. Er hat meinen Hut gegessen."], ["humble", "Den krieg ich. Vielleicht nicht heute. Vielleicht nicht dieses Jahrhundert. Aber irgendein Hausmeister KRIEGT dich."], ["filch", "… Ich bin dran, Chef. Ich bin DRAN."]],
	[["gryf", "Raus aus MEINEM Schloss, Salazar!"], ["sly", "Es ist zu einem VIERTEL meins, du Bart mit Beinen!"], ["humble", "Füße hoch."], ["gryf", "Wir DUELLIEREN uns gerade!"], ["humble", "Seh ich. FÜSSE HOCH. Da war noch nass."], ["erzaehler", "Slytherin ging an jenem Abend für immer. Er trat dabei auf die frisch gewischte Stelle."], ["filch", "Typisch."]],
	[["humble", "Ach, die Nacht. Der See kam durch den Keller hoch. Die Herrschaften waren auf ’ner Hochzeit."], ["filch", "Und Sie? Ganz allein?"], ["humble", "Ich und der Eimer. Und die Ratte, die hat geschöpft. Um sechs war’s trocken."], ["filch", "Und was haben sie gesagt? Als sie zurückkamen?"], ["humble", "„Warum ist hier so nass gewischt?“"], ["filch", "… Ja. JA! GENAU DAS SAGEN SIE!"]],
	[],
]
const VORHER := [
	"Ruß. Jahrhundertelang Kerzenruß. Mit dem [b]Mopp[/b] in Bahnen drüber. Wenn er schwarz ist: ausspülen!",
	"Schlamm! Von GRYFFINDOR persönlich! Der ist hart wie Stein. Erst [b]Lauge[/b] drauf, dann wischen. Oder die [b]Zahnbürste[/b].",
	"Kaugummi. Es gab noch gar kein Kaugummi! Das waren Schüler von 1950. Da hilft nur die [b]Zahnbürste[/b].",
	"Schleim. Er kommt aus dem gemalten Rohr und er kommt NACH. Erst den Ausguss mit der [b]Zahnbürste[/b] zuschrubben!",
	"Warum riecht es hier nach frischer Tinte? … PEEVES! Wenn er auftaucht: MOPP INS GESICHT!",
	"Die zwei streiten sogar unter dem Dreck. Putz beide Seiten [b]gleich schnell[/b], sonst wirft einer!",
	"Hier tropft es. Der Dreck läuft nach UNTEN. Also: von [b]oben nach unten[/b]. Wie immer. Wie sage ich das seit JAHREN.",
	"Das letzte. Und da hat einer drübergemalt! Mit KALK! Mit Absicht! Das kriegt nur die [b]Zahnbürste[/b].",
]

var tafeln: Array = []             # { mi, mat, img, tex, r, g, b, a (PackedFloat32Array), fertig }
var akt := -1                      # gerade geschrubbtes Bild
var wz := 0
var mopp_dreck := 0.0
var lauge := 1.0
var spuel := 0.0
var schmierer := 0.0
var zeig := Vector2(0.5, 0.5)      # Zeiger auf dem Bild (0 … 1)
var alt := Vector2(-1, -1)
var druck := false
var kam := Transform3D()
var zeit := 0.0
var sauber := 0.0
var teil_l := 0.0
var teil_r := 0.0
var quelle := Vector3.ZERO         # Schleimrohr: x, y, Rest
var moppn: Node3D
var buerste: Node3D
var pv: Peeves
var pv_uv := Vector2.ZERO
var pv_da := false
var pv_n := 0
var pv_t := 0.0
var auto := false                  # Test: der Computer putzt
var auto_t := 0.0
var hud: Control
var hud_k: Array = []
var hud_b: Array = []
var _zeile := 0
var _mess := 0.0
var _klang := 0.0
var _such := 0.0
var _wurf := 0.0
var fertig_n := 0

func run(_start := 0) -> void:
	castle = g.castle
	annex = Annex.new()
	g.lnode(annex)
	annex.build(g)
	annex.castle_door_meshes()
	_kreuzgang()
	g.ui.set_bonus("urlaub")
	_koepfe()
	while true:
		await _tag()

# ---------------------------------------------------------------- Der Kreuzgang
func _kreuzgang() -> void:
	var a := annex
	a.shell("gang", a.M.stone, HdMat.surf("block", Color(0.42, 0.38, 0.32), { "scale": 0.9 }), a.M.stone_dark)
	a.leisten("gang", a.M.trim, a.M.wood_dark)
	var fu: Array = []
	for i in 5:
		fu.append([Vector3(65.5, 3.7, -23.0 - i * 8.0), 1.5, 8.0, Color(1.0, 0.86, 0.66)])
	fu.append([Vector3(66.4, 2.9, -21.6), 2.2, 6.0, Color(1.0, 0.88, 0.70)])
	fu.append([Vector3(65.5, 3.4, -56.0), 2.4, 7.0, Color(1.0, 0.90, 0.74)])
	a.raumlicht("gang", Color(0.42, 0.37, 0.31), 1.25, fu)
	a.door_mesh(Vector3(65.5, 0, RAUM.end.y - 0.06), PI, 1.3, 2.3, "bibliothek")
	a.teppich(Vector3(65.5, 0.012, -39.0), 34.0, 1.7, 0.0, Color(0.16, 0.05, 0.04), Color(0.13, 0.09, 0.05))
	for z in [-22.4, -27.2, -31.7, -36.2, -40.8, -45.2, -49.7, -54.6]:
		for x in [62.16, 68.84]:
			a.deco(Vector3(x, 2.3, z), Vector3(0.42, 4.6, 0.42), a.M.trim)
			a.deco(Vector3(x, 3.95, z), Vector3(0.62, 0.22, 0.62), a.M.trim)
		a.deco(Vector3(65.5, 4.42, z), Vector3(6.6, 0.34, 0.36), a.M.trim)
	for i in 7:                         # gegenüber von jedem Bild: Fackel und etwas Gerümpel
		var o: Array = ORTE[i]
		var links: bool = o[0].x < 65
		var gx := 68.80 if links else 62.20
		a.torch(Vector3(gx, 2.5, o[0].z), i % 3 == 1, -1.0 if links else 1.0)
		var bx := 68.45 if links else 62.55
		var st: Array = [["Fass", 0.0], ["Truhe", 0.0], ["Kiste", 0.4], ["Armor", 0.0], ["Werkbank", 0.0], ["Fass", 1.0], ["Putzkiste", 0.3]][i]
		if st[0] == "Armor":
			var r := Armor.make()
			_wand(r, Vector3(bx, 0, o[0].z - 1.3), -PI / 2 if links else PI / 2)
		elif HdProps.has(st[0]):
			a.pr(st[0], Vector3(bx, 0, o[0].z - 1.4), st[1] + (-PI / 2 if links else PI / 2))
			var gr := HdProps.size(st[0])
			a.solid(bx - 0.35, bx + 0.35, o[0].z - 1.4 - gr.x / 2, o[0].z - 1.4 + gr.x / 2, 0.0, gr.y, null)
	for i in 8:
		_tafel_bauen(i)
	moppn = HD.mop()
	g.lnode(moppn)
	moppn.visible = false
	buerste = Node3D.new()              # die Zahnbürste: Stiel und Borsten
	var st1 := MeshInstance3D.new()
	st1.mesh = HdMat.box(Vector3(0.022, 0.30, 0.014), 0.006)
	st1.material_override = _farbe(Color(0.80, 0.74, 0.60), 0.4)
	st1.position = Vector3(0, -0.17, 0.045)
	buerste.add_child(st1)
	var bo := MeshInstance3D.new()
	bo.mesh = HdMat.box(Vector3(0.024, 0.075, 0.035), 0.004)
	bo.material_override = _farbe(Color(0.62, 0.52, 0.36), 0.9)
	bo.position = Vector3(0, 0.0, 0.022)
	buerste.add_child(bo)
	g.lnode(buerste)
	buerste.scale = Vector3.ONE * 1.5
	buerste.visible = false

func _farbe(c: Color, r: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = r
	return m

func _wand(n: Node3D, p: Vector3, yaw: float) -> void:
	g.lnode(n)
	n.global_position = p + Vector3.UP * Y0
	n.rotation.y = yaw

static var _korn: NoiseTexture2D
func _tafel_bauen(i: int) -> void:
	var o: Array = ORTE[i]
	var br: float = o[2]
	var ho := br / 1.5
	if _korn == null:
		_korn = NoiseTexture2D.new()
		_korn.width = 512
		_korn.height = 512
		_korn.seamless = true
		_korn.generate_mipmaps = true
		var fn := FastNoiseLite.new()
		fn.frequency = 0.012
		fn.fractal_octaves = 5
		_korn.noise = fn
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(br, ho)
	mi.mesh = q
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fresko.gdshader")
	m.set_shader_parameter("bild", load("res://assets/bilder/fresko%d.jpg" % i))
	m.set_shader_parameter("korn", _korn)
	m.set_shader_parameter("putz_n", HdMat.tex(HdMat.TEX_STEIN, "nor_gl"))
	m.set_shader_parameter("klecks", o[4])
	m.set_shader_parameter("groesse", Vector2(br, ho))
	mi.material_override = m
	_wand(mi, o[0], o[1])
	var rahmen: Material = annex.M.trim
	for s in [[Vector3(0, ho / 2 + 0.09, 0), Vector3(br + 0.36, 0.18, 0.14)], [Vector3(0, -ho / 2 - 0.09, 0), Vector3(br + 0.36, 0.18, 0.20)], [Vector3(-br / 2 - 0.09, 0, 0), Vector3(0.18, ho, 0.14)], [Vector3(br / 2 + 0.09, 0, 0), Vector3(0.18, ho, 0.14)]]:
		var l := MeshInstance3D.new()
		l.mesh = HdMat.box(s[1])
		l.material_override = rahmen
		mi.add_child(l)
		l.position = s[0]
	var li := SpotLight3D.new()              # Streiflicht aufs Bild
	li.light_color = Color(1.0, 0.92, 0.78)
	li.light_energy = 2.0
	li.spot_range = 7.0
	li.spot_angle = 52.0
	li.spot_attenuation = 0.7
	mi.add_child(li)
	li.position = Vector3(0, 1.75, 2.7)
	li.rotation.x = -0.52
	var img := Image.create(GX, GY * 4, false, Image.FORMAT_R8)
	var tx := ImageTexture.create_from_image(img)
	m.set_shader_parameter("maske", tx)
	tafeln.append({ "mi": mi, "mat": m, "tex": tx, "r": PackedFloat32Array(), "g": PackedFloat32Array(), "b": PackedFloat32Array(), "a": PackedFloat32Array(), "neu": true, "fertig": false, "licht": li })
	_verdrecken(i)

func _verdrecken(i: int) -> void:
	var T: Dictionary = tafeln[i]
	var n := GX * GY
	for k in ["r", "g", "b", "a"]:
		var f: PackedFloat32Array = T[k]
		f.resize(n)
		f.fill(0.0)
		T[k] = f
	var rn := RandomNumberGenerator.new()
	rn.seed = 40 + i
	var fn := FastNoiseLite.new()
	fn.seed = i
	fn.frequency = 0.03
	var R: PackedFloat32Array = T.r
	for y in GY:
		for x in GX:
			R[y * GX + x] = clampf(0.93 + 0.18 * fn.get_noise_2d(x, y), 0.6, 1.0)
	T.r = R
	T.fertig = false
	T.neu = true
	_hochladen.call_deferred(T)
	T.mat.set_shader_parameter("wach", 0.0)
	match ORTE[i][3]:
		"schlamm":
			for j in 26:
				_blob(T, "g", Vector2(rn.randf_range(0.04, 0.96), rn.randf_range(0.25, 0.97)), rn.randf_range(3.0, 10.0), 1.0)
		"kaugummi":
			for j in 22:
				_blob(T, "a", Vector2(rn.randf_range(0.06, 0.94), rn.randf_range(0.10, 0.92)), rn.randf_range(3.0, 4.6), 1.0)
		"schleim":
			quelle = Vector3(0.507, 0.80, 1.0)
			for j in 9:
				_blob(T, "a", Vector2(0.507 + rn.randf_range(-0.10, 0.10), 0.80 + rn.randf_range(-0.04, 0.10)), rn.randf_range(5.0, 9.0), 1.0)
		"streit":
			for j in 16:
				_blob(T, "g", Vector2(rn.randf_range(0.04, 0.96), rn.randf_range(0.1, 0.95)), rn.randf_range(3.0, 7.0), 1.0)
		"flut":
			for j in 10:
				_blob(T, "g", Vector2(rn.randf_range(0.04, 0.96), rn.randf_range(0.7, 0.97)), rn.randf_range(4.0, 8.0), 1.0)
		"kalk":
			for y in range(int(GY * 0.05), int(GY * 0.135)):
				for x in range(int(GX * 0.24), int(GX * 0.76)):
					T.a[y * GX + x] = 1.0
			for j in 7:
				_blob(T, "a", Vector2(0.50 + rn.randf_range(-0.05, 0.05), 0.42 + rn.randf_range(-0.12, 0.20)), rn.randf_range(9.0, 13.0), 1.0)
			for j in 12:
				_blob(T, "g", Vector2(rn.randf_range(0.04, 0.96), rn.randf_range(0.6, 0.96)), rn.randf_range(3.0, 7.0), 1.0)

func _blob(T: Dictionary, kanal: String, uv: Vector2, rad: float, st: float) -> void:
	var F: PackedFloat32Array = T[kanal]
	var c := Vector2(uv.x * GX, uv.y * GY)
	for y in range(maxi(0, int(c.y - rad)), mini(GY, int(c.y + rad) + 1)):
		for x in range(maxi(0, int(c.x - rad)), mini(GX, int(c.x + rad) + 1)):
			var d := Vector2(x + 0.5, y + 0.5).distance_to(c) / rad
			if d < 1.0:
				var j := y * GX + x
				F[j] = maxf(F[j], st * minf(1.0, (1.0 - d) * 2.4))
	T[kanal] = F
	T.neu = true

# Sprecherbilder aus den Fresken ausschneiden
func _koepfe() -> void:
	for e in [["gryf", 0, 0.205, 0.265], ["huff", 0, 0.40, 0.40], ["rav", 0, 0.607, 0.315], ["sly", 0, 0.81, 0.34], ["humble", 2, 0.53, 0.29], ["peevesb", 4, 0.52, 0.17]]:
		var img: Image = (load("res://assets/bilder/fresko%d.jpg" % e[1]) as Texture2D).get_image()
		if img.is_compressed():
			img.decompress()
		var s := 150
		var r := Rect2i(int(e[2] * img.get_width()) - s / 2, clampi(int(e[3] * img.get_height()) - s / 2 + 8, 0, img.get_height() - s), s, s)
		var t := img.get_region(r)
		t.convert(Image.FORMAT_RGBA8)
		t.resize(256, 256, Image.INTERPOLATE_CUBIC)
		for y in 256:
			for x in 256:
				var d := Vector2(x - 127.5, y - 127.5).length()
				if d > 124.0:
					var c := t.get_pixel(x, y)
					c.a = clampf(127.0 - d, 0.0, 1.0)
					t.set_pixel(x, y, c)
		g.ui.portraits[e[0]] = ImageTexture.create_from_image(t)

# ---------------------------------------------------------------- Ablauf
func _tag() -> void:
	pk = {}; uhr = 0.0; schmierer = 0.0; fertig_n = 0; wz = 0
	for i in 8:
		if tafeln[i].fertig:
			_verdrecken(i)
	await _erlass()
	for i in 8:
		if nur != "" and str(i) != nur:
			continue
		await _hin(i)
		await _putzen(i)
		await _erwacht(i)
	await _beweis()
	await _ende()

func _sag(zeilen: Array) -> void:
	var z := zeilen if not schnell else [zeilen[0]]
	await g.ui.say(z)

func _erlass() -> void:
	var ui: GameUI = g.ui
	await ui.fade(1.0, 0.3)
	g._set_sky("night")
	g.dark_level = true
	g.cat_pinned = true
	g.no_switch = true
	g.filch.set_lantern_mode(2)
	ui.show_hud(false)
	g.control_lock = true
	g.place_actor(g.filch, Vector3(65.2, Y0 + 0.05, -21.6), 0.0)
	g.place_actor(g.cat, Vector3(64.3, Y0 + 0.05, -21.9), 0.0)
	var um := _wer("umb", "g_umbridge", Vector3(65.9, Y0, -20.2), PI, "Dolores Umbridge")
	um.set_solid(false)
	await ui.show_card("Bonusgeschichte", "Frühjahrsputz", "März 1996. Hinter dem Wandteppich im dritten Stock.", 3.6 if not schnell else 0.1)
	g.cine_begin()
	g.cine_shot(Vector3(68.5, Y0 + 1.62, -21.5), Vector3(65.5, Y0 + 1.28, -20.95), 44.0)
	ui.fade(0.0, 0.6)
	await _sag([["umbridge", "Chrm, chrm. Erlass Nummer siebenundsiebzig, Argus: An dieser Schule arbeiten ab morgen nur noch Hexen und Zauberer."], ["filch", "Aber … ich bin seit dreiundzwanzig Jahren …"], ["umbridge", "Ein SQUIB. Ich weiß. So etwas hat es hier nie gegeben und wird es nie wieder geben."],
		["filch", "Es gab IMMER Hausmeister!"], ["umbridge", "Mit Zauberstab, mein Lieber. Beweisen Sie mir bis heute Abend das Gegenteil. Sonst packen Sie Ihren kleinen Koffer. Hihi."]])
	um.go([Vector3(65.5, Y0, -19.4)], 1.4)
	g.filch.yaw = -2.5
	g.place_actor(g.cat, Vector3(62.75, Y0 + 0.05, -23.6), -2.3)
	g.cine_shot(Vector3(63.7, Y0 + 1.62, -24.2), Vector3(65.1, Y0 + 1.42, -21.7), 42.0)
	await _sag([["filch", "Beweisen. Womit denn? Hier ist seit tausend Jahren keiner …"], ["norris", "Miau!"], ["filch", "Was kratzt du da an der Wand, meine Süße? Das ist nur Dreck. Alles hier ist nur …"]])
	g.cine_shot(Vector3(65.6, Y0 + 1.9, -23.4), Vector3(62.1, Y0 + 2.0, -25.2), 50.0)
	await _sag([["filch", "… Da ist was DRUNTER."], ["filch", "Mrs. Norris. Hol den Mopp. Nein, bleib. ICH hol den Mopp."]])
	um.visible = false
	g.cine_end()
	ui.show_hud(true)
	g.set_camera_behind(g.filch)
	g.control_lock = false

func _vorn(i: int, d: float) -> Vector3:
	var o: Array = ORTE[i]
	return Vector3(o[0].x, 0, o[0].z) + Vector3(sin(o[1]), 0, cos(o[1])) * d

func _hin(i: int) -> void:
	var z := { "da": false }
	var ziel := _vorn(i, 1.3)
	_tafel("[b]Der Kreuzgang der Gründer[/b]\nBild %d von 8" % (i + 1))
	_marke("bild", ziel + Vector3.UP * Y0, 2.4)
	var it := _it({ "pos": ziel + Vector3.UP * Y0, "r": 1.9, "immer": true, "label": "Bild %d putzen" % (i + 1), "on_done": func(): z.da = true })
	if schnell or auto:
		z.da = true
	while not z.da:
		await _bild()
	_weg(it)
	_marke_weg("bild")

# ---------------------------------------------------------------- Schrubben
func _putzen(i: int) -> void:
	var ui: GameUI = g.ui
	var o: Array = ORTE[i]
	var T: Dictionary = tafeln[i]
	akt = i; zeit = 0.0; mopp_dreck = 0.0; lauge = 1.0; spuel = 0.0; sauber = 0.0; alt = Vector2(-1, -1); wz = 0; _such = 0.0; _wurf = 4.0
	pv_n = 0; pv_da = false; pv_t = 5.0
	g.control_lock = true
	ui.tip("")
	var quer := Vector3(cos(o[1]), 0, -sin(o[1]))
	g.place_actor(g.filch, _vorn(i, 0.55) - quer * (o[2] / 2 + 0.42) + Vector3.UP * (Y0 + 0.05), o[1] + 0.9)
	g.place_actor(g.cat, _vorn(i, 0.6) + quer * (o[2] / 2 + 0.38) + Vector3.UP * (Y0 + 0.05), o[1] - 0.7)
	ui.letterbox(false, 0.1)
	var mi: MeshInstance3D = T.mi
	var ho: float = o[2] / 1.5
	var fov := 42.0
	var dist: float = (ho / 2 + 0.36) / tan(deg_to_rad(fov / 2))
	g.cine_begin()
	ui.letterbox(false, 0.0)
	g.cine_shot(mi.global_position + mi.global_basis.z * dist - Vector3.UP * 0.10, mi.global_position - Vector3.UP * 0.10, fov)
	_hud_bauen()
	ui.toast(VORHER[i], 6.0)
	if g.dev_mode == "":
		Input.mouse_mode = Input.MOUSE_MODE_CONFINED_HIDDEN
	moppn.visible = true
	while sauber < 0.965:
		await g.get_tree().process_frame
		var dt := minf(g.get_process_delta_time(), 0.05)
		if g.state != "play":
			continue
		zeit += dt
		_eingabe(i, dt)
		_schrubb(i, dt)
		_tuecke(i, dt)
		_trocknen(T, dt)
		_hochladen(T)
		_mess -= dt
		if _mess <= 0.0:
			_mess = 0.35
			_messen(T)
			T.mat.set_shader_parameter("zeige", clampf((sauber - 0.86) * 20.0, 0.0, 1.0))
		_hud_neu()
	# der Rest geht von allein
	moppn.visible = false
	buerste.visible = false
	if pv:
		pv.visible = false
	if hud:
		hud.queue_free()
		hud = null
	for k in ["r", "g", "a", "b"]:
		var F: PackedFloat32Array = T[k]
		F.fill(0.0)
		T[k] = F
	T.neu = true
	_hochladen(T)
	T.fertig = true
	fertig_n += 1
	var pkt := int(round(clampf(lerpf(9.0, 4.0, (zeit * g.schwer(0.8, 1.15) - PAR[i]) / PAR[i] / 1.5), 4.0, 9.0)))
	if i == 7:
		pkt = int(round(pkt * 2.0))
	pk["Bild %d" % (i + 1)] = pkt
	if g.dev_mode != "":
		print("DEV: Bild %d sauber in %.0f s, %d Punkte, Schmierer %.1f" % [i + 1, zeit, pkt, schmierer])

# Zeiger: Maus aufs Bild, dazu Laufen-Tasten. Werkzeug 1/2/3 oder Mausrad, Ausspülen rechte Maustaste oder Sprung
func _eingabe(i: int, dt: float) -> void:
	var o: Array = ORTE[i]
	if auto:
		_computer_putzt(i, dt)
	else:
		var v: Vector2 = Input.get_vector("move_l", "move_r", "move_f", "move_b")
		if v.length() > 0.1:
			zeig += v * dt * Vector2(0.55, 0.82)
			_maus_aus = true
		var mp: Vector2 = g.get_viewport().get_mouse_position()
		if mp.distance_to(_mp) > 1.5:
			_mp = mp
			_maus_aus = false
		if not _maus_aus:
			var mi: MeshInstance3D = tafeln[i].mi
			var c: Camera3D = g.cine_cam
			var a := c.project_ray_origin(mp)
			var r := c.project_ray_normal(mp)
			var n := mi.global_basis.z
			var tt := (mi.global_position - a).dot(n) / minf(-0.001, r.dot(n))
			var lp := mi.to_local(a + r * tt)
			zeig = Vector2(lp.x / o[2] + 0.5, 0.5 - lp.y / (o[2] / 1.5))
		druck = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_action_pressed("interact")
		for k in 3:
			if Input.is_physical_key_pressed(KEY_1 + k):
				_werkzeug(k)
		if Input.is_action_just_pressed("switch") or Input.is_action_just_pressed("sneak"):
			_werkzeug((wz + 1) % 3)
		if (Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_action_pressed("jump")) and spuel <= 0.0 and (mopp_dreck > 0.05 or lauge < 0.95):
			_spuelen()
	zeig = zeig.clamp(Vector2(-0.02, -0.02), Vector2(1.02, 1.02))
	if spuel > 0.0:
		spuel -= dt
		if spuel <= 0.0:
			mopp_dreck = 0.0
			lauge = 1.0

var _mp := Vector2(-1, -1)
var _maus_aus := false

func _werkzeug(k: int) -> void:
	if k != wz:
		wz = k
		alt = Vector2(-1, -1)
		g.audio.play("click", -14.0, 1.0 + 0.1 * k)

func _spuelen() -> void:
	spuel = 0.75
	g.audio.play("splat", -8.0, 1.4)

func _schrubb(i: int, dt: float) -> void:
	var o: Array = ORTE[i]
	var T: Dictionary = tafeln[i]
	var mi: MeshInstance3D = T.mi
	var p := mi.to_global(Vector3((zeig.x - 0.5) * o[2], (0.5 - zeig.y) * o[2] / 1.5, 0.03))
	var reib := druck and spuel <= 0.0
	# das Werkzeug an die Wand halten
	var bb := mi.global_basis
	moppn.visible = wz != 2
	buerste.visible = wz == 2
	var zit := Vector3(sin(zeit * 31.0), cos(zeit * 27.0), 0) * (0.006 if reib else 0.0)
	if spuel > 0.0:
		var k := sin(PI * clampf(spuel / 0.75, 0.0, 1.0))
		p = p.lerp(mi.to_global(Vector3((zeig.x - 0.5) * o[2], -o[2] / 3.0 - 0.45, 0.45)), k)
	if wz == 2:
		buerste.global_transform = Transform3D(bb * Basis(Vector3.BACK, -0.5) * Basis(Vector3.RIGHT, 0.25), p + bb * zit * 2.0)
		buerste.scale = Vector3.ONE * 1.5
	else:
		var hoch := (bb.z * 0.62 - Vector3.UP * 0.72 + bb.x * 0.30).normalized()      # Stiel kommt von rechts unten
		var qx := hoch.cross(bb.z).normalized()
		moppn.global_transform = Transform3D(Basis(qx, hoch, qx.cross(hoch)).scaled(Vector3.ONE * 0.92), p + bb * zit)
	_klang -= dt
	if not reib:
		alt = zeig
		return
	if alt.x < -0.5:
		alt = zeig
	var weg := (zeig - alt) * Vector2(GX, GY)
	var rad: float = [12.0, 15.0, 4.6][wz]
	var n := clampi(int(ceil(weg.length() / (rad * 0.45))), 1, 7)
	for s in n:
		_pinsel(T, alt.lerp(zeig, (s + 1.0) / n), rad, dt / n, clampf(weg.length() / maxf(dt, 0.001) / 90.0, 0.35, 1.7))
	alt = zeig
	if wz == 1:
		lauge = maxf(0.0, lauge - dt * 0.24)
	if _klang <= 0.0 and (weg.length() > 0.6 or wz == 1):
		_klang = [0.34, 0.5, 0.16][wz]
		g.audio.play(["mop", "zischen", "quietsch"][wz], [-9.0, -16.0, -17.0][wz], randf_range(0.9, 1.15) * [1.0, 1.3, 2.0][wz])

func _pinsel(T: Dictionary, uv: Vector2, rad: float, dt: float, tempo: float) -> void:
	var R: PackedFloat32Array = T.r
	var G: PackedFloat32Array = T.g
	var B: PackedFloat32Array = T.b
	var A: PackedFloat32Array = T.a
	var c := Vector2(uv.x * GX, uv.y * GY)
	var geholt := 0.0
	var voll := mopp_dreck >= 1.0
	var kr := (9.0 if wz == 0 else 13.0) * tempo * dt
	if wz == 1 and lauge <= 0.0:
		return
	for y in range(maxi(0, int(c.y - rad)), mini(GY, int(c.y + rad) + 1)):
		for x in range(maxi(0, int(c.x - rad)), mini(GX, int(c.x + rad) + 1)):
			var dx := x + 0.5 - c.x
			var dy := y + 0.5 - c.y
			var d := (dx * dx + dy * dy) / (rad * rad)
			if d >= 1.0:
				continue
			var k := minf(1.0, (1.0 - d) * 2.2)
			var j := y * GX + x
			if wz == 1:
				B[j] = minf(1.0, B[j] + k * dt * 5.0)
				R[j] = maxf(0.0, R[j] - k * dt * 0.35)
			elif wz == 0:
				if voll:                                    # der schwarze Mopp schmiert nur noch
					var neu_ := minf(0.55, R[j] + k * dt * 0.9 * tempo)
					if neu_ > R[j]:
						schmierer += (neu_ - R[j]) * 0.0012
						R[j] = neu_
				else:
					var v := minf(R[j], k * kr)
					R[j] -= v
					geholt += v
				if G[j] > 0.0 and B[j] > 0.15:              # eingeweicht löst sich die Kruste
					var w := minf(G[j], k * kr * 0.75 * B[j])
					G[j] -= w
					geholt += w * 0.6
				if A[j] > 0.0 and B[j] > 0.4:
					A[j] = maxf(0.0, A[j] - k * kr * 0.10)
				B[j] = maxf(B[j] * (1.0 - k * dt * 1.5), 0.22 * k)
			else:
				R[j] = maxf(0.0, R[j] - k * kr)
				G[j] = maxf(0.0, G[j] - k * kr * (0.55 + 0.8 * B[j]))
				A[j] = maxf(0.0, A[j] - k * kr * (0.50 + 0.6 * B[j]))
	T.r = R; T.g = G; T.b = B; T.a = A
	T.neu = true
	if geholt > 0.0:
		mopp_dreck = minf(1.0, mopp_dreck + geholt / 5200.0)

# Nässe trocknet, der Reihe nach je ein Achtel der Zeilen
func _trocknen(T: Dictionary, dt: float) -> void:
	var B: PackedFloat32Array = T.b
	_zeile = (_zeile + 1) % 8
	var k := dt * 8.0 * 0.055
	var y := _zeile
	while y < GY:
		var j := y * GX
		for x in GX:
			if B[j + x] > 0.0:
				B[j + x] = maxf(0.0, B[j + x] - k)
		y += 8
	T.b = B
	T.neu = true

func _hochladen(T: Dictionary) -> void:
	if not T.neu:
		return
	T.neu = false
	var f := PackedFloat32Array()          # vier Kanäle übereinander in einem Graubild (viel schneller als Pixel für Pixel)
	for k in ["r", "g", "b", "a"]:
		f.append_array(T[k])
	var im := Image.create_from_data(GX, GY * 4, false, Image.FORMAT_RF, f.to_byte_array())
	im.convert(Image.FORMAT_R8)
	(T.tex as ImageTexture).update(im)

func _messen(T: Dictionary) -> void:
	var R: PackedFloat32Array = T.r
	var G: PackedFloat32Array = T.g
	var A: PackedFloat32Array = T.a
	var l := 0
	var r := 0
	var j := 0
	for y in range(0, GY, 2):
		for x in range(0, GX, 2):
			j = y * GX + x
			if R[j] < 0.16 and G[j] < 0.22 and A[j] < 0.22:
				if x * 2 < GX:
					l += 1
				else:
					r += 1
	var h := GX * GY / 8.0
	teil_l = l / h
	teil_r = r / h
	sauber = (teil_l + teil_r) * 0.5

# ---------------------------------------------------------------- Tücken
func _tuecke(i: int, dt: float) -> void:
	var T: Dictionary = tafeln[i]
	match ORTE[i][3]:
		"schleim":
			if quelle.z > 0.0:
				var da := Vector2((zeig.x - quelle.x) * 1.5, zeig.y - quelle.y).length()
				if wz == 2 and druck and da < 0.045:
					quelle.z -= dt * 0.55
					if quelle.z <= 0.0:
						g.ui.toast("Zu! Der Ausguss ist ZU!", 1.8)
						g.audio.play("click", -8.0)
				_wurf -= dt
				if _wurf <= 0.0:
					_wurf = 1.1
					_blob(T, "a", Vector2(quelle.x + randf_range(-0.09, 0.09), quelle.y + randf_range(0.0, 0.15)), randf_range(4.0, 7.5), 1.0)
					g.audio.play("splat", -20.0, 1.5)
		"peeves":
			_peeves_malt(T, i, dt)
		"streit":
			_wurf -= dt
			if _wurf <= 0.0 and absf(teil_l - teil_r) > 0.22:
				_wurf = 6.0
				var links := teil_l < teil_r         # wessen Seite schmutziger ist, der wirft auf die andere
				g.ui.subtitle("Gryffindor" if links else "Slytherin", (["Wieso ist SEINE Seite sauberer?!", "Ich will auch GLÄNZEN!"] if links else ["Bevorzugt! WIE IMMER!", "Meine Seite zuletzt. Natürlich."])[randi() % 2], 2.2)
				g.audio.play("splat", -5.0, 0.8)
				for k in 4:
					_blob(T, "r", Vector2(randf_range(0.55, 0.95) if links else randf_range(0.05, 0.45), randf_range(0.15, 0.9)), randf_range(8.0, 13.0), 0.9)
		"flut":
			_wurf -= dt
			if _wurf <= 0.0:                            # der Dreck läuft herunter: aus schmutzigen Stellen oben werden Streifen unten
				_wurf = 0.55
				var x := randi_range(3, GX - 4)
				var R: PackedFloat32Array = T.r
				for v in range(6):
					var y := randi_range(4, GY * 2 / 3)
					if R[y * GX + x] > 0.45:
						for yy in range(y, mini(GY, y + 46)):
							for xx in range(x - 2, x + 3):
								R[yy * GX + xx] = maxf(R[yy * GX + xx], 0.62)
						break
				T.r = R
				T.neu = true

func _peeves_malt(T: Dictionary, i: int, dt: float) -> void:
	if pv_n >= 4:
		return
	if pv == null:
		pv = Peeves.new()
		g.lnode(pv)
		pv.visible = false
	var mi: MeshInstance3D = T.mi
	pv_t -= dt
	if not pv_da:
		if pv_t <= 0.0:
			pv_da = true
			pv_t = 5.5
			pv_uv = [Vector2(0.12, 0.25), Vector2(0.88, 0.3), Vector2(0.5, 0.2), Vector2(0.75, 0.6), Vector2(0.25, 0.6)][randi() % 5]
			pv.visible = true
			g.audio.play("cackle", -7.0, 1.1)
		return
	var p := mi.to_global(Vector3((pv_uv.x - 0.5) * 3.6, (0.5 - pv_uv.y) * 2.4 - 0.55, 0.42)) + Vector3.UP * 0.05 * sin(zeit * 4.0)
	pv.global_position = p
	pv.rotation.y = ORTE[i][1]
	pv.scale = Vector3.ONE * 0.62
	if druck and Vector2((zeig.x - pv_uv.x) * 1.5, zeig.y - pv_uv.y).length() < 0.20:
		pv_da = false
		pv.visible = false
		pv_n += 1
		pv_t = randf_range(4.0, 6.0)
		g.audio.play("splat", -2.0, 0.8)
		g.cam_shake = 0.2
		g.ui.subtitle("Peeves", ["PFUI! Das schmeckt nach KLO!", "Filchi haut!", "Mein schönes GESICHT!", "Schon gut, schon GUT! Ich geh Lampen lockern!"][pv_n - 1], 2.0)
	elif pv_t <= 0.0:
		pv_da = false
		pv.visible = false
		pv_t = randf_range(4.0, 6.0)
		g.audio.play("splat", -4.0, 1.2)
		g.ui.subtitle("Peeves", ["Tintenklecks fürs Kunstwerk!", "KUNST!", "Jetzt ist es MODERN!"][randi() % 3], 2.0)
		for k in 5:
			_blob(T, "a", pv_uv + Vector2(randf_range(-0.11, 0.11), randf_range(-0.12, 0.16)), randf_range(4.0, 8.0), 1.0)

# ---------------------------------------------------------------- Anzeige
func _hud_bauen() -> void:
	var ui: GameUI = g.ui
	hud = Control.new()
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.full.add_child(hud)
	hud_k.clear()
	hud_b.clear()
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 12)
	ui.place(h, Control.PRESET_CENTER_BOTTOM, -500, -104, 500, -14)
	hud.add_child(h)
	for k in 3:
		var p := PanelContainer.new()
		p.custom_minimum_size = Vector2(325, 84)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var r: RichTextLabel = ui.rich(17, Color(0.2, 0.14, 0.08))
		r.text = "[b][%d]  %s[/b]\n%s" % [k + 1, WZ[k][0], WZ[k][1]]
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var v := VBoxContainer.new()
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(v)
		v.add_child(r)
		var b := ProgressBar.new()
		b.max_value = 1.0
		ui.balken(b, Color(0.4, 0.7, 1.0))
		b.custom_minimum_size = Vector2(0, 9)
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.visible = k < 2
		v.add_child(b)
		h.add_child(p)
		hud_k.append(p)
		hud_b.append(b)
	var hi: Label = ui.lbl(18, Color(0.96, 0.90, 0.74), ui.font_i)
	hi.text = ("L-Stick: zielen   ·   X halten: schrubben   ·   A: ausspülen   ·   Y: Werkzeug") if Pad.an else "Maus halten: schrubben   ·   Rechte Maustaste oder %s: ausspülen   ·   1, 2, 3: Werkzeug" % taste("jump")
	hi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.place(hi, Control.PRESET_CENTER_BOTTOM, -500, -134, 500, -108)
	hud.add_child(hi)
	var top := PanelContainer.new()
	top.add_theme_stylebox_override("panel", ui.dark(0.82))
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(top, Control.PRESET_TOP_RIGHT, -270, 22, -24, 78)
	hud.add_child(top)
	var l: Label = ui.lbl(26, Color(0.97, 0.91, 0.76), ui.font_b)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(l)
	hud_b.append(l)

func _hud_neu() -> void:
	if hud == null:
		return
	for k in 3:
		var sb: StyleBoxFlat = g.ui.parchment(0.96)
		if k == wz:
			sb.bg_color = Color(1.0, 0.88, 0.55)
			sb.border_color = Color(0.6, 0.2, 0.08)
			sb.set_border_width_all(3)
		hud_k[k].add_theme_stylebox_override("panel", sb)
	hud_b[0].value = mopp_dreck
	g.ui.balken_farbe(hud_b[0], Color(0.85, 0.2, 0.1) if mopp_dreck > 0.85 else Color(0.62, 0.42, 0.22))
	hud_b[1].value = lauge
	var z := "%d %% sauber" % mini(99, int(sauber / 0.965 * 100.0))
	if ORTE[akt][3] == "streit":
		z = "%d %%  |  %d %%" % [int(teil_l * 100), int(teil_r * 100)]
	hud_b[3].text = z
	if mopp_dreck >= 1.0 and wz == 0 and druck and zeit - _such > 5.0:
		_such = zeit
		g.ui.toast("Der Mopp ist SCHWARZ! Ausspülen, sonst schmierst du nur!", 2.0)

# ---------------------------------------------------------------- Das Bild erwacht
func _erwacht(i: int) -> void:
	var ui: GameUI = g.ui
	var T: Dictionary = tafeln[i]
	var mi: MeshInstance3D = T.mi
	var o: Array = ORTE[i]
	g.audio.play("success", -6.0, 0.9)
	var t := 0.0
	while t < (1.5 if not schnell else 0.05):
		await g.get_tree().process_frame
		t += minf(0.05, g.get_process_delta_time())
		T.mat.set_shader_parameter("glanz", clampf(t / 1.5, 0.001, 0.999))
		T.mat.set_shader_parameter("wach", clampf(t / 1.5, 0.0, 1.0))
	T.mat.set_shader_parameter("glanz", 0.0)
	T.mat.set_shader_parameter("wach", 1.0)
	if i == 7:
		return
	await _bildrede(i, SZENE[i])
	g.cine_end()
	g.place_actor(g.filch, _vorn(i, 1.5) + Vector3.UP * (Y0 + 0.05), o[1] + PI)
	g.set_camera_behind(g.filch)
	g.place_actor(g.cat, _vorn(i, 1.7) + Vector3(0, Y0 + 0.05, -0.9), PI)
	if g.dev_mode == "":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	g.control_lock = false
	ui.show_hud(true)

# Zeile für Zeile, damit der Sprecher im Bild wippt und die Kamera ein Stück heranrückt
func _bildrede(i: int, zeilen: Array) -> void:
	var T: Dictionary = tafeln[i]
	var mi: MeshInstance3D = T.mi
	var o: Array = ORTE[i]
	for z in (zeilen if not schnell else [zeilen[0]]):
		var k: Array = KOPF[i].get(z[0], [])
		if not k.is_empty():
			T.mat.set_shader_parameter("redner", Vector4(k[0], k[1], 0.30, 1.0))
			var p := mi.to_global(Vector3((k[0] - 0.5) * o[2], (0.5 - k[1]) * o[2] / 1.5 - 0.15, 0))
			g.cine_shot(p + mi.global_basis.z * 2.1, p, 40.0)
		else:
			T.mat.set_shader_parameter("redner", Vector4(0, 0, 0, 0))
			if z[0] == "filch":
				var f: Vector3 = g.filch.global_position
				g.cine_shot(f + mi.global_basis.z * 1.5 + mi.global_basis.x * 0.9 + Vector3.UP * 1.6, f + Vector3.UP * 1.52, 42.0)
				g.filch.yaw = o[1] + 0.35
			else:
				g.cine_shot(mi.global_position + mi.global_basis.z * 3.4, mi.global_position, 46.0)
		await g.ui.say([z])
	T.mat.set_shader_parameter("redner", Vector4(0, 0, 0, 0))

# ---------------------------------------------------------------- Finale vor dem achten Bild
func _beweis() -> void:
	var ui: GameUI = g.ui
	if nur != "" and nur != "7":
		return
	await _bildrede(7, [["erzaehler", "Unter dem Kalk kommt ein Wort hervor. Es heißt nicht „vier“."], ["filch", "Die … FÜNF Gründer von Hogwarts."], ["humble", "’n Abend, Junge. Setz dich. Ach so. Du stehst ja draußen."], ["filch", "Sie sitzen in der MITTE."],
		["huff", "Natürlich in der Mitte. Ohne ihn hätten wir nach zwei Wochen im DRECK gewohnt."], ["rav", "Drei. Ich hab es ausgerechnet."], ["humble", "Irgendein Schulleiter hat mich dann übergemalt. Passte ihm nicht ins Bild. Einer ohne Zauberstab."],
		["filch", "Ich … hab auch keinen."], ["humble", "Weiß ich doch. Ich seh’s an den HÄNDEN. Du bist der Siebenundvierzigste. Und der Erste, der HIER geputzt hat."]])
	g.cine_shot(Vector3(65.5, Y0 + 1.7, -54.4), Vector3(65.5, Y0 + 2.0, -59.9), 56.0)
	g.place_actor(g.filch, Vector3(64.6, Y0 + 0.05, -57.6), PI)
	g.place_actor(g.cat, Vector3(63.9, Y0 + 0.05, -57.4), PI)
	var um: Npc = leute.get("umb")
	if um == null or not is_instance_valid(um):
		um = _wer("umb", "g_umbridge", Vector3(67.0, Y0, -54.6), PI, "Dolores Umbridge")
	um.path.clear()
	um.visible = true
	um.global_position = Vector3(66.9, Y0, -56.4)
	um.yaw = PI; um.base_yaw = PI
	var du := _wer("dumb", "g_dumbledore", Vector3(65.9, Y0, -55.3), PI, "Albus Dumbledore")
	du.set_solid(false)
	await _sag([["umbridge", "Chrm, chrm. Die Zeit ist um, Argus. Haben Sie Ihren kleinen … Was ist DAS?"], ["filch", "Der BEWEIS."], ["umbridge", "Das ist eine Schmiererei! Ein … ein PUTZMANN am Tisch der Gründer?!"]])
	await _bildrede(7, [["gryf", "WER SCHREIT DA MEINEN FREUND AN?!"], ["sly", "Die Dame in Rosa. Ich erkenne schlechten Geschmack durch tausend Jahre KALK."], ["huff", "Raus aus unserem Schloss, Schätzchen. Und Füße abtreten!"], ["humble", "Vorsicht, gnä’ Frau. Da steht mein Nachfolger sein Eimer."]])
	g.cine_shot(Vector3(64.4, Y0 + 1.6, -53.4), Vector3(66.7, Y0 + 0.9, -56.6), 48.0)
	_ding(HdProps.make("Eimer_Wasser", Vector3.ZERO), Vector3(67.0, Y0, -55.9))
	var t := 0.0
	while t < (0.7 if not schnell else 0.05):                 # rückwärts in den Eimer
		await g.get_tree().process_frame
		t += minf(0.05, g.get_process_delta_time())
		um.global_position = Vector3(66.95, Y0 + 0.12 * sin(PI * t / 0.7), lerpf(-56.4, -55.9, t / 0.7))
		um.model.rotation.x = -0.5 * sin(PI * t / 0.7)
	um.model.rotation.x = 0.0
	g.audio.play("clank", 0.0, 0.7)
	g.audio.play("splat", -3.0, 0.7)
	g.cam_shake = 0.3
	await _sag([["umbridge", "MEIN SCHUH! Das hat ein NACHSPIEL! Das … *platsch* … HAT EIN NACHSPIEL!"], ["dumbledore", "Erlass siebenundsiebzig wäre damit wohl … eingeweicht."], ["dumbledore", "Argus. Ich glaube, wir müssen ein paar Schulbücher ändern. Aus vier mach fünf."]])
	um.go([Vector3(65.5, Y0, -30.0)], 2.6)
	g.filch.yaw = 0.0
	g.cine_shot(Vector3(65.3, Y0 + 1.6, -55.3), Vector3(64.6, Y0 + 1.5, -57.6), 40.0)
	await _sag([["filch", "Schulleiter? Hatte der Humble … hatte er auch ’ne Katze?"], ["dumbledore", "Schauen Sie unter den Tisch."]])
	g.cine_shot(Vector3(65.5, Y0 + 1.7, -56.0), Vector3(65.5, Y0 + 1.9, -59.9), 44.0)
	await _bildrede(7, [["humble", "Unter dem Tisch? Da schläft sie. Seit tausend Jahren. Weck sie NICHT."], ["norris", "Mrrrrau."], ["humble", "Mach’s gut, Kollege. Und, Junge?"], ["humble", "Schön sauber hier."]])
	g.filch.yaw = 0.35
	g.cine_shot(Vector3(65.1, Y0 + 1.62, -56.1), Vector3(64.6, Y0 + 1.6, -57.6), 34.0)
	await _sag([["filch", "… Mir ist nur Lauge ins Auge gekommen."]])
	await g.ui.fade(1.0, 0.6)
	g.cine_end()

func _ende() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	ui.set_objective("")
	pk["Nicht geschmiert"] = clampi(int(round(19.0 - schmierer * 0.5)), 0, 19)
	var p := punkte()
	g.erfolge.gib("putz", true)
	if schmierer < 1.0 and nur == "":
		g.erfolge.gib("putz_rein", true)
	if p >= 90:
		g.erfolge.gib("putz_glanz", true)
	var pd: Dictionary = g._progress()
	var best := maxi(p, int(pd.get("putz", 0)))
	pd["putz"] = best
	g._store_progress(pd)
	Tagesheft.melden(g, "putz", p)
	if g.dev_mode != "":
		print("DEV: Putz %d Punkte %s" % [p, pk])
	var info := ""
	for k in pk:
		info += "%s: [b]%d[/b]   " % [k, pk[k]]
	info += "\n\nHumbles Urteil: [i]„%s“[/i]\nBester Frühjahrsputz bisher: %d von 100" % [["Da ist noch was. Da auch. Und da.", "Kann man lassen. Muss man nicht.", "Ordentlich, Junge. Ordentlich.", "Den Mopp kannst du behalten. Du hast ihn dir verdient."][clampi(p / 25, 0, 3)], best]
	if g.dev_mode == "":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	ui.fade(0.0, 0.3)
	var c: int = await g.choose("Frühjahrsputz: %d von 100" % p, ["Alles wieder dreckig machen (noch mal)", "Hauptmenü"], info, false)
	g.control_lock = true
	if c == 1:
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
	await ui.fade(1.0, 0.3)
	_raeumen()

func punkte() -> int:
	var s := 0
	for k in pk:
		s += int(pk[k])
	return clampi(s, 0, 100)

# ---------------------------------------------------------------- Test: der Computer putzt in Bahnen, spült und greift zur Bürste, wo etwas klebt
func _computer_putzt(i: int, dt: float) -> void:
	var T: Dictionary = tafeln[i]
	auto_t += dt
	druck = true
	if spuel > 0.0:
		return
	if mopp_dreck > 0.9:
		_spuelen()
		return
	if pv_da:
		_werkzeug(0)
		zeig = pv_uv
		return
	if quelle.z > 0.0 and ORTE[i][3] == "schleim":
		_werkzeug(2)
		zeig = Vector2(quelle.x, quelle.y) + Vector2(sin(auto_t * 20.0), cos(auto_t * 20.0)) * 0.008
		return
	# die schmutzigste Zelle in der Nähe suchen
	var R: PackedFloat32Array = T.r
	var G: PackedFloat32Array = T.g
	var A: PackedFloat32Array = T.a
	var best := -1.0
	var ziel := zeig
	var hart := false
	for y in range(3, GY, 8):
		for x in range(3, GX, 8):
			var j := y * GX + x
			var s := maxf(R[j], maxf(G[j], A[j]) * 0.8)
			if s < 0.16:
				continue
			var p := Vector2((x + 0.5) / GX, (y + 0.5) / GY)
			var w := s - 0.6 * p.distance_to(zeig) - 0.9 * p.y
			if w > best:
				best = w
				ziel = p
				hart = R[j] < 0.16
	if best < 0.0 and ziel == zeig:                 # Reste zwischen den Rasterpunkten
		for j in range(randi() % 7, GX * GY, 7):
			if R[j] >= 0.16 or G[j] >= 0.22 or A[j] >= 0.22:
				ziel = Vector2((j % GX + 0.5) / GX, (j / GX + 0.5) / GY)
				hart = R[j] < 0.16
				break
	_werkzeug(2 if hart else 0)
	zeig = zeig.move_toward(ziel, dt * (0.9 if not hart else 0.6))
