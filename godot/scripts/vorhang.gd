# „Vorhang auf!“ (Bonusgeschichte, Valentinstag 1993): Lockhart führt sein eigenes Leben auf, „Ich, Gilderoy“, fünf Akte. Die ganze Bühnentechnik
# macht Filch, allein. Dafür hat Lockhart ihm ein Mittel für die versteinerte Mrs. Norris versprochen.
#   Hinter der Bühne stehen die Stationen. Fällt im Text ein STICHWORT, muss Filch hin. Was klappt, gibt Applaus. Was schiefgeht, gibt Lacher.
#   Am Ende zählt das Bessere von beidem: die perfekte Vorstellung oder die perfekte Katastrophe.
class_name Vorhang
extends Silvester

const D := 1.0                       # Höhe des Bühnenbodens
const KLAPPE := Vector3(91.9, 1.0, -11.4)
const MITTE := Vector3(89.6, 1.0, -10.6)
# Station: [Standort, Aufschrift, Halten in s, Schildhöhe]
const ST := {
	"vorhang": [Vector3(81.4, 1, -9.3), "VORHANG", 0.5, 2.0],
	"flug": [Vector3(81.4, 1, -11.7), "FLUGSEIL", 0.5, 2.0],
	"donner": [Vector3(81.5, 1, -14.3), "DONNER", 0.0, 2.75],
	"eimer": [Vector3(82.6, 1, -18.9), "NUR IM NOTFALL", 0.0, 1.5],
	"wind": [Vector3(86.0, 1, -18.5), "WIND", 0.5, 2.0],
	"kulisse": [Vector3(90.4, 1, -18.8), "KULISSE", 0.35, 2.0],
	"klappe": [Vector3(94.8, 1, -18.3), "FALLTÜR", 0.0, 1.8],
	"nebel": [Vector3(98.7, 1, -15.0), "NEBEL", 0.0, 1.9],
	"licht": [Vector3(98.5, 1, -10.2), "LICHT", 0.0, 2.35],
}
const PROSPEKT := ["Moor", "Wüste", "Himalaya", "Himmel"]
const DARSTELLER := [
	["lock", "g_lockhart", Vector3(89.6, 1, -10.6), 0.0, "Gilderoy Lockhart"],
	["percy", "percy", Vector3(94.4, 1, -9.1), -0.4, "Percy Weasley"],
	["neville", "g_neville", Vector3(86.1, 1, -13.3), 0.2, "Neville Longbottom"],
	["hermine", "g_hermine", Vector3(87.0, 1, -10.2), 0.5, "Hermine Granger"],
	["ron", "g_ron", Vector3(85.9, 1, -11.2), 0.6, "Ron Weasley"],
	["harry", "g_harry", Vector3(94.1, 1, -12.9), -0.5, "Harry Potter"],
	["goyle", "g_goyle", Vector3(90.6, 1, -13.0), 0.0, "Gregory Goyle"],
]
const SAAL := [["g_dumbledore", 0, 3], ["g_mcgonagall", 0, 4], ["g_snape", 0, 5], ["s0", 0, 1], ["s1", 0, 6], ["g_draco", 1, 2], ["s2", 1, 0], ["s3", 1, 4], ["kid1", 1, 5], ["s4", 1, 7], ["s5", 2, 1], ["kid2", 2, 3], ["s6", 2, 6], ["g_ginny", 2, 4], ["s7", 3, 2], ["kid3", 3, 5]]

# Schritt: [wer, Text, Stichwort ("" = keins), Zeit fürs Stichwort, wenn es klappt [wer, Text], wenn nicht [wer, Text]] oder ["!", "befehl"] oder ["?", nr]
const AKTE := [
	[
		["percy", "Verehrtes Publikum! „Ich, Gilderoy“. Ein Heldenleben in fünf Akten. Von Gilderoy Lockhart. Nach einer Idee von Gilderoy Lockhart. VORHANG!", "vorhang:1", 14.0, ["", ""], ["percy", "Vorhang? … VOR-HANG! … Stellen Sie sich einen offenen Vorhang vor."]],
		["lockhart", "Es war eine finstere Nacht in Bandon. Doch dann ging der Welt ein LICHT auf. ICH!", "licht:1", 12.0, ["lockhart", "Ah. Meine Schokoladenseite. Beide."], ["lockhart", "Man sieht mich auch im Dunkeln! Ich LEUCHTE!"]],
		["neville", "Ich bin ein Baum."],
		["lockhart", "Und da! Das furchtbare GEWITTER von Bandon!", "donner", 11.0, ["ron", "Uaaah! Der war GUT!"], ["ron", "Rums. … Rums, hab ich gesagt."]],
		["lockhart", "Aus dem kalten NEBEL trat sie hervor …", "nebel", 11.0, ["!", "goyle_fee"], ["goyle", "Ich komm trotzdem mal raus, ja?"]],
		["!", "goyle_fee"],
		["goyle", "Buh. Ich bin die Fee."],
		["harry", "Todes."],
		["goyle", "Todes. Die Todesfee. Buh."],
		["?", 0],
		["lockhart", "Und so versank sie … im BODEN!", "klappe", 11.0, ["goyle", "Aua."], ["goyle", "Soll ich gehen? Ich geh dann mal. Tschüss."]],
		["!", "goyle_weg"],
		["percy", "Ende des ersten Aktes. VORHANG!", "vorhang:0", 11.0, ["", ""], ["lockhart", "Ich verbeuge mich so lange, bis er zugeht. Ich kann das STUNDEN."]],
	],
	[
		["percy", "Umbau! Wir brauchen die WÜSTE. Wagga Wagga!", "kulisse:1", 16.0, ["", ""], ["percy", "Wir … spielen die Wüste diesmal … woanders."]],
		["percy", "Zweiter Akt. Der Werwolf von Wagga Wagga. VORHANG!", "vorhang:1", 11.0, ["", ""], ["neville", "Ist er auf? Ich seh nichts. Ich bin ein Baum."]],
		["neville", "Ich bin … immer noch ein Baum."],
		["ron", "In der WÜSTE?"],
		["neville", "Ein tapferer Baum."],
		["lockhart", "Ein glühender WÜSTENWIND peitschte mein Haar!", "wind", 11.0, ["lockhart", "Nicht SO doll! Die Frisur dauert drei Stunden!"], ["lockhart", "Man beachte: Selbst der Wind traute sich nicht."]],
		["lockhart", "Da heulte im Dunkeln … der WERWOLF! … Der Werwolf! … GOYLE!", "goyle", 15.0, ["goyle", "Hä? Was? Wau."], ["lockhart", "Ich mach ihn selbst. Wuhuuu. Huch, wie gruselig ich bin."]],
		["!", "goyle_wolf"],
		["hermine", "Oh, Professor, wie tapfer! Das ist Seite 142!"],
		["ron", "Sie hat’s AUSWENDIG gelernt."],
		["lockhart", "Der Himmel GROLLTE …", "donner", 10.0, ["", ""], ["ron", "Der Himmel grummelt innerlich."]],
		["lockhart", "… und das LICHT der Wahrheit traf uns!", "licht:1", 11.0, ["goyle", "Aua. Hell."], ["goyle", "Ich seh nix. Wo ist der Mann mit den Haaren?"]],
		["?", 1],
		["percy", "Ende des zweiten Aktes! VORHANG!", "vorhang:0", 11.0, ["", ""], ["percy", "Dann gehen WIR eben. Alle ab. Der Baum auch."]],
	],
	[
		["percy", "Umbau! Der HIMALAYA! Schnell!", "kulisse:2", 16.0, ["", ""], ["percy", "Für das Protokoll: DAS ist nicht der Himalaya."]],
		["percy", "Dritter Akt. Ein Jahr mit dem Yeti. VORHANG!", "vorhang:1", 10.0, ["", ""], ["percy", "Ich ERZÄHLE Ihnen den dritten Akt einfach."]],
		["neville", "Ich bin jetzt eine Tanne."],
		["harry", "„Ich bin Harry Potter. Ich wünschte, ich wäre Gilderoy Lockhart.“ … Das steht da so."],
		["lockhart", "Ein SCHNEESTURM! Er heulte und blies!", "wind", 10.0, ["ron", "Mir fliegt gleich der Hut … ich hab gar keinen Hut."], ["ron", "Hui. Hui. Ich puste selber, ja?"]],
		["lockhart", "Dichter NEBEL auf achttausend Metern!", "nebel", 10.0, ["", ""], ["harry", "Schöne klare Sicht hier oben."]],
		["lockhart", "Und plötzlich, aus der TIEFE: der YETI!", "klappe", 10.0, ["!", "goyle_yeti"], ["goyle", "Ich steck fest. Ich komm über die Treppe."]],
		["!", "goyle_yeti"],
		["goyle", "Muh."],
		["hermine", "Yetis sagen nicht Muh!"],
		["goyle", "DIESER schon."],
		["lockhart", "Ich schrie so laut, dass es DONNERTE!", "donner", 9.0, ["", ""], ["lockhart", "Es donnerte eher … nach innen."]],
		["?", 2],
		["percy", "Ende des dritten Aktes. VORHANG!", "vorhang:0", 10.0, ["", ""], ["goyle", "Muh?"]],
	],
	[
		["!", "schilder"],
		["percy", "Umbau! Wir brauchen den HIMMEL!", "kulisse:3", 16.0, ["", ""], ["percy", "Ein sehr … bodenständiger Himmel."]],
		["percy", "Vierter Akt. Wie ich fliegen lernte. Ohne Besen. VORHANG!", "vorhang:1", 10.0, ["", ""], ["lockhart", "Hinter mir! Hinter mir bin ICH, in GROSS! Zeigt das doch!"]],
		["hermine", "Das ist … Ihr Gesicht. In der Sonne."],
		["lockhart", "Die Kinder von Hogwarts wollten es so. Und dann … SCHWEBTE ICH!", "flug:1", 11.0, ["lockhart", "Huch! Ich meine: HA!"], ["lockhart", "Ich schwebe … innerlich. Auf Zehenspitzen. Seht ihr?"]],
		["lockhart", "Die Winde der FERNE trugen mich!", "wind", 10.0, ["lockhart", "Mir ist SCHLECHT!"], ["ron", "Er hängt da einfach nur so."]],
		["lockhart", "Ein LICHTSTRAHL! Auf mich! Mehr! MEHR!", "licht:1", 10.0, ["", ""], ["lockhart", "Wo ist mein Licht?! Ich hänge hier im DUNKELN wie ein Schinken!"]],
		["lockhart", "Und dann kam ich wieder … hinunter. HINUNTER! Filch! RUNTER!", "flug:0", 9.0, ["lockhart", "Sanft wie eine Feder. Eine teure."], ["!", "absturz"]],
		["?", 3],
		["percy", "Ende des vierten Aktes. VORHANG!", "vorhang:0", 10.0, ["", ""], ["neville", "Ich bin müde. Und ein Baum."]],
	],
	[
		["percy", "Fünfter und letzter Akt! Noch einmal der HIMMEL, bitte. Dann VORHANG!", "vorhang:1", 12.0, ["", ""], ["percy", "Ich mach ihn gleich mit den ZÄHNEN auf."]],
		["lockhart", "Und so stand ich da. Im DONNER …", "donner", 11.0, ["", ""], ["ron", "Rums."], 1.6],
		["lockhart", "… im NEBEL …", "nebel", 13.0, ["", ""], ["harry", "Welcher Nebel?"], 1.6],
		["lockhart", "… im LICHT MEINES RUHMS!", "licht:1", 15.0, ["", ""], ["neville", "Ich halt eine Kerze hoch, ja?"]],
		["ron", "Riecht das hier … verbrannt?"],
		["hermine", "Da liegt ein ASCHWINDER-Ei! Die Kulisse BRENNT! WASSER!", "eimer", 15.0, ["lockhart", "Das gehörte … äh … ZUM STÜCK! Applaus für das Wasser!"], ["snape", "*Aguamenti.* … Wie jedes Jahr."]],
		["lockhart", "Und zum Schluss, meine Freunde … erscheint … MEIN BILDNIS!"],
		["!", "bildnis"],
		["?", 4],
		["percy", "ENDE! VORHANG! Und zwar SCHNELL!", "vorhang:0", 11.0, ["", ""], ["percy", "Der Vorhang bleibt offen. Wie dieser Mund. … Meiner."]],
	],
]
# Soufflieren: Frage, drei Vorschläge [Text, Antwort-Sprecher, Antwort, "gut" | "witz"]
const FLUESTER := [
	[["lockhart", "Und ich rief ihr die berühmten Worte zu! Sie lauteten … lauteten … *Text, Filch! TEXT!*"], [
		["Weiche, Todesfee! Mein Lächeln ist stärker als dein Schrei!", "goyle", "Oh nein. Ein Lächeln. Ich sterbe.", "gut"],
		["Entschuldigung, wo ist hier das Klo?", "goyle", "Zweiter Stock. Ist aber gesperrt.", "witz"],
		["Das hat eigentlich alles eine alte Hexe aus Bandon gemacht.", "lockhart", "Das hat alles eine alte … NEIN! Streich das! STREICH DAS!", "witz"]]],
	[["lockhart", "Und dann sprach ich den ungeheuer schwierigen Homorphus … Homorphus … *psst! Homorphus WAS?*"], [
		["… Kartoffelauflauf!", "goyle", "Mit Käse?", "witz"],
		["… Zauber! Und der Wolf ward wieder Mensch!", "goyle", "Ich bin wieder Mensch. Toll. Kann ich gehen?", "gut"],
		["… Dings. Das Dings halt.", "hermine", "Das steht aber NICHT auf Seite 143!", "witz"]]],
	[["lockhart", "Ich sah dem Yeti tief in die Augen und sagte … und sagte … *Filch! Zeile!*"], [
		["Ich hab mich im Berg geirrt.", "goyle", "Passiert.", "witz"],
		["Heirate mich.", "goyle", "Da muss ich erst Mama fragen.", "witz"],
		["Bruder Yeti! Auch du verdienst gutes Haarwasser!", "goyle", "Danke. Das hat noch nie einer gesagt.", "gut"]]],
	[["lockhart", "Die Menge rief: Wie MACHEN Sie das? Und ich antwortete … antwortete … *Filch?*"], [
		["Mit einem Seil. Der Hausmeister zieht.", "lockhart", "Mit einem Seil, der Haus… Moment.", "witz"],
		["Mit reiner Willenskraft! Und Lavendelseife!", "hermine", "*seufz*", "gut"],
		["Ich weiß es nicht. Holt mich runter. Ich will zu Mama.", "ron", "HAHAHA! Der war ECHT!", "witz"]]],
	[["lockhart", "Und wer, frage ich euch, ist der größte Held von allen? Es ist … es ist … *na los, sag’s schon!*"], [
		["Gilderoy Lockhart!", "lockhart", "ICH! Ich habe es GEAHNT!", "gut"],
		["Argus Filch.", "lockhart", "Argus Filch! … Moment. WER?!", "filch"],
		["Die Katze in der ersten Reihe.", "lockhart", "Die Katze in der … Da SITZT ja wirklich eine!", "katze"]]],
]

var spiel := false                   # Vorstellung läuft (Stationen wirken)
var offen: Array = []                # offene Stichwörter { k, rest, max, schritt }
var applaus := 0.0
var lacher := 0.0
var n_stich := 0
var treffer := 0
var akt := 0
var witze := {}                      # schon verbrauchte Gags dieses Akts
var kul := 0
var vor_auf := false
var licht_an := false
var fliegt := false                  # hängt oben und schaukelt
var oben := false                    # soll oben sein
var brennt := false
var goyle_zu := ""                   # als was Goyle gerade geht
var auto: Callable                   # Test: spielt mit
var antwort := -1                    # Test: Souffleurwahl
var wahl_laeuft := false
var _tuch: Array = []                # Vorhanghälften
var _prosp: Array = []
var _teile := {}                     # bewegliche Teile der Stationen
var _schild := {}
var _spot: SpotLight3D
var _kopf: Node3D
var _hell: Array = []                # Bühnenlichter
var _blitz: OmniLight3D
var _bild_gross: Node3D
var _feuer: Node3D
var _deckel: Node3D
var _seil: MeshInstance3D
var _hud: Control
var _bal: Array = []
var _karten: VBoxContainer
var _fluester: PanelContainer
var _sprech := ""
var _rolle := {}                     # Kostüme

func run(_start := 0) -> void:
	castle = g.castle
	annex = Annex.new()
	g.lnode(annex)
	annex.build(g)
	annex.castle_door_meshes()
	_theater()
	g.ui.set_bonus("urlaub")
	while true:
		await _abend()

func _w(p: Vector3) -> Vector3:
	return p + Vector3.UP * Y0

# ---------------------------------------------------------------- Bühne, Hinterbühne, Saal
func _theater() -> void:
	var a := annex
	a.shell("theater", a.M.stone, HdMat.surf("block", Color(0.40, 0.36, 0.31), { "scale": 0.9 }), a.M.stone_dark)
	a.raumlicht("theater", Color(0.40, 0.35, 0.30), 0.75, [
		[Vector3(81.8, 4.2, -12.0), 1.7, 7.0, Color(1.0, 0.80, 0.55)], [Vector3(98.2, 4.2, -12.0), 1.7, 7.0, Color(1.0, 0.80, 0.55)],
		[Vector3(86.0, 4.0, -17.6), 1.6, 7.0, Color(1.0, 0.80, 0.55)], [Vector3(94.0, 4.0, -17.6), 1.6, 7.0, Color(1.0, 0.80, 0.55)], [Vector3(90.0, 6.0, 0.0), 0.7, 13.0, Color(1.0, 0.72, 0.50)]])
	var diele := HdMat.surf("wood", Color(0.36, 0.24, 0.14), { "scale": 0.8 })
	a.solid(80.0, 100.0, -20.0, -7.0, 0.0, D, diele)
	a.solid(84.0, 96.0, -8.05, -7.9, D, 6.0, null)                        # vorn endet die Welt
	a.solid(80.0, 84.0, -7.95, -7.6, D, 9.0, HdMat.surf("panel", Color(0.30, 0.10, 0.08), { "scale": 0.9 }))
	a.solid(96.0, 100.0, -7.95, -7.6, D, 9.0, HdMat.surf("panel", Color(0.30, 0.10, 0.08), { "scale": 0.9 }))
	a.deco(Vector3(90, 7.85, -7.78), Vector3(12.0, 2.3, 0.34), HdMat.surf("panel", Color(0.30, 0.10, 0.08), { "scale": 0.9 }))
	var gold := HdProps.material("Gold")
	for x in [83.94, 96.06]:
		a.deco(Vector3(x, 3.85, -7.55), Vector3(0.20, 5.7, 0.14), gold)
	a.deco(Vector3(90, 6.72, -7.55), Vector3(12.3, 0.20, 0.14), gold)
	var t3 := Label3D.new()
	t3.text = "ICH, GILDEROY"
	t3.font = load("res://fonts/Caladea-Bold.ttf")
	t3.font_size = 170
	t3.pixel_size = 0.006
	t3.modulate = Color(1.0, 0.80, 0.36)
	a.add_child(t3)
	t3.position = Vector3(90, Y0 + 7.8, -7.5)
	for i in 11:
		a.pr("Rampenlicht", Vector3(85.0 + i, D, -7.25), PI, {})
	# Prospekte
	for i in 4:
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(12.4, 6.2)
		q.mesh = qm
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://assets/bilder/prospekt%d.jpg" % i)
		m.roughness = 0.95
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		q.material_override = m
		a.add_child(q)
		q.position = Vector3(90, Y0 + D + 3.1 + (0.0 if i == 0 else 7.0), -15.0 - i * 0.04)
		q.visible = i == 0
		var hin := MeshInstance3D.new()                # Rückseite: Rohleinen mit Latten
		hin.mesh = HdMat.box(Vector3(12.4, 6.2, 0.01))
		hin.material_override = HdProps.material("Sackleinen")
		q.add_child(hin)
		hin.position.z = -0.012
		_prosp.append(q)
	a.solid(83.8, 96.2, -15.35, -14.95, D, 5.0, null)
	for x in [84.6, 88.2, 91.8, 95.4]:
		a.deco(Vector3(x, 4.0, -15.32), Vector3(0.12, 6.2, 0.10), HdProps.material("Holz_Hell"))
	# Seitenkulissen: Rahmen mit Leinwand
	for s in [[84.3, -13.4], [84.3, -10.3], [95.7, -13.4], [95.7, -10.3]]:
		a.solid(s[0] - 0.06, s[0] + 0.06, s[1] - 0.85, s[1] + 0.85, D, 5.2, HdProps.material("Sackleinen"))
		for z in [-0.85, 0.85]:
			a.deco(Vector3(s[0], 3.1, s[1] + z), Vector3(0.16, 4.3, 0.08), HdProps.material("Holz_Hell"))
		a.deco(Vector3(s[0], 5.2, s[1]), Vector3(0.16, 0.08, 1.8), HdProps.material("Holz_Hell"))
	# Schnürboden
	for z in [-9.0, -11.0, -13.0]:
		a.deco(Vector3(90, 8.0, z), Vector3(19.6, 0.16, 0.16), HdProps.material("Holz_Dunkel"))
	for p in [Vector3(80.12, 3.4, -13.0), Vector3(99.88, 3.4, -12.6), Vector3(86.0, 3.4, -19.88), Vector3(94.0, 3.4, -19.88)]:
		a.torch(p, false, 1.0 if p.x < 81 else (-1.0 if p.x > 99 else 0.0))
	_vorhang_naehen()
	_stationen()
	# Saal: Bänke
	for r in 4:
		for q in 4:
			a.pr("Hallenbank", Vector3(83.6 + q * 4.2, 0, -4.2 + r * 1.75), 0.0)
	for z in [-3.0, 2.0]:
		a.torch(Vector3(80.12, 3.2, z), false, 1.0)
		a.torch(Vector3(99.88, 3.2, z), false, -1.0)
	# Falltür
	a.deco(KLAPPE + Vector3(0, 0.003, 0), Vector3(1.3, 0.012, 1.3), HdProps.material("Kohle"))
	_deckel = Node3D.new()
	a.add_child(_deckel)
	_deckel.position = _w(KLAPPE) + Vector3(-0.65, 0.012, 0)
	var br := MeshInstance3D.new()
	br.mesh = HdMat.box(Vector3(1.3, 0.03, 1.3))
	br.material_override = HdProps.material("Holz_Kiste")
	br.position.x = 0.65
	_deckel.add_child(br)
	# Licht auf der Bühne
	for x in [86.6, 90.0, 93.4]:
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.90, 0.72)
		l.light_energy = 1.5
		l.omni_range = 7.5
		l.omni_attenuation = 0.8
		a.add_child(l)
		l.position = Vector3(x, Y0 + 4.6, -9.6)
		_hell.append(l)
	_blitz = OmniLight3D.new()
	_blitz.light_color = Color(0.75, 0.85, 1.0)
	_blitz.light_energy = 0.0
	_blitz.omni_range = 16.0
	a.add_child(_blitz)
	_blitz.position = Vector3(90, Y0 + 6.0, -11.0)
	# Das Bildnis hängt oben im Dunkeln
	_bild_gross = HdProps.make("Riesenrahmen", Vector3.ZERO)
	a.add_child(_bild_gross)
	_bild_gross.position = Vector3(90, Y0 + 11.5, -13.9)
	_bild_gross.visible = false
	var ge := MeshInstance3D.new()
	var gm := QuadMesh.new()
	gm.size = Vector2(3.0, 3.8)
	ge.mesh = gm
	var mm := StandardMaterial3D.new()
	mm.albedo_texture = load("res://assets/bilder/prospekt3.jpg")
	mm.uv1_scale = Vector3(0.150, 0.38, 1)
	mm.uv1_offset = Vector3(0.425, 0.18, 0)
	mm.roughness = 0.5
	ge.material_override = mm
	_bild_gross.add_child(ge)
	_bild_gross.scale = Vector3.ONE * 0.86

# Vorhang: zwei Hälften, Falten als Welle, Goldfransen; auf und zu durch Raffen zur Seite
func _vorhang_naehen() -> void:
	var samt := StandardMaterial3D.new()
	samt.albedo_color = Color(0.46, 0.02, 0.03)
	samt.albedo_texture = HdMat.tex("velour_velvet", "diff")
	samt.normal_enabled = true
	samt.normal_texture = HdMat.tex("velour_velvet", "nor_gl")
	samt.roughness = 0.88
	samt.rim_enabled = true
	samt.rim = 0.5
	samt.cull_mode = BaseMaterial3D.CULL_DISABLED
	var fr := HdProps.material("Gold")
	for s in 2:
		var w := Node3D.new()
		annex.add_child(w)
		w.position = Vector3(84.0 if s == 0 else 96.0, Y0 + D, -8.25)
		for teil in 2:
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var N := 132
			var y0 := 0.02 if teil == 0 else 0.04
			var y1 := 5.9 if teil == 0 else 0.20
			var R := 12 if teil == 0 else 1
			for j in R + 1:
				var v := float(j) / R
				for i in N + 1:
					var u := float(i) / N
					var am := 0.10 * (1.0 - 0.35 * v) + (0.012 if teil == 1 else 0.0)
					var ph := u * TAU * 14.0 + 0.5 * sin(u * 9.0) + 0.25 * sin(v * 3.0 + u * 4.0)
					st.set_uv(Vector2(u * 5.0, v * 5.0))
					st.add_vertex(Vector3(u * 6.15 * (1 if s == 0 else -1), lerpf(y0, y1, v), sin(ph) * am))
			for j in R:
				for i in N:
					var q := j * (N + 1) + i
					for k in ([q, q + 1, q + N + 1, q + 1, q + N + 2, q + N + 1] if s == 0 else [q, q + N + 1, q + 1, q + 1, q + N + 1, q + N + 2]):
						st.add_index(k)
			st.generate_normals()
			st.generate_tangents()
			var mi := MeshInstance3D.new()
			mi.mesh = st.commit()
			mi.material_override = samt if teil == 0 else fr
			w.add_child(mi)
		_tuch.append(w)

func _stationen() -> void:
	var a := annex
	for k in ST:
		var p: Vector3 = ST[k][0]
		var links := p.x < 84.0
		var hinten := p.z < -17.0
		var yaw := PI / 2 if links and k != "eimer" else (0.0 if hinten else -PI / 2)
		var ort := p + (Vector3(-0.75, 0, 0) if links and k != "eimer" else (Vector3(0, 0, -0.75) if hinten else Vector3(0.65, 0, 0)))
		match k:
			"vorhang", "flug", "kulisse":
				a.pr("Winde", ort, yaw)
				_teil(k, "Winde_Rolle", ort + Vector3(0, 0.80, 0), yaw)
				var se := MeshInstance3D.new()          # Seil nach oben
				var cy := CylinderMesh.new()
				cy.top_radius = 0.016
				cy.bottom_radius = 0.016
				cy.height = 7.0
				se.mesh = cy
				se.material_override = HdProps.material("Kordel")
				a.add_child(se)
				se.position = _w(ort) + Vector3(0, 4.4, 0)
			"donner":
				a.pr("Donnergalgen", ort, yaw)
				_teil(k, "Donnerblech", ort + Vector3(0, 2.33, 0), yaw)
			"wind":
				a.pr("Windmaschine", ort, yaw)
				_teil(k, "Windtrommel", ort + Vector3(0, 0.92, 0), yaw)
			"klappe":
				a.pr("Hebel", ort, yaw)
				_teil(k, "Hebel_Griff", ort + Vector3(0, 0.16, 0), yaw)
				_teile[k].rotation.x = -0.5
			"nebel":
				a.pr("Nebelkessel", ort, yaw + PI)
			"licht":
				a.pr("Scheinwerfer_Fuss", ort, yaw)
				_kopf = _teil(k, "Scheinwerfer_Kopf", ort + Vector3(0, 1.62, 0), yaw)
				_spot = SpotLight3D.new()
				_spot.light_color = Color(1.0, 0.94, 0.80)
				_spot.light_energy = 14.0
				_spot.spot_range = 16.0
				_spot.spot_angle = 11.0
				_spot.spot_angle_attenuation = 0.4
				_spot.shadow_enabled = true
				_spot.visible = false
				a.add_child(_spot)
				_spot.position = _w(ort) + Vector3(-0.5, 1.7, 0)
			"eimer":
				a.pr("Eimer_Wasser", ort + Vector3(-0.3, 0, 0), 0.0)
				a.pr("Eimer_Wasser", ort + Vector3(0.25, 0, 0.1), 1.0)
		if k in ["vorhang", "flug", "kulisse", "wind", "nebel", "donner"]:
			var r := 0.55
			a.solid(ort.x - r, ort.x + r, ort.z - r, ort.z + r, D, 2.2, null)
		var b := MeshInstance3D.new()                       # Schild
		b.mesh = HdMat.box(Vector3(1.0, 0.24, 0.03))
		b.material_override = HdProps.material("Holz_Hell")
		a.add_child(b)
		b.position = _w(ort) + Vector3(0, ST[k][3] + 0.1, 0)
		b.rotation.y = yaw
		var l := Label3D.new()
		l.text = ST[k][1]
		l.font = load("res://fonts/Caveat-Bold.woff")
		l.font_size = 96
		l.pixel_size = 0.0021
		l.modulate = Color(0.16, 0.05, 0.03)
		l.outline_size = 0
		b.add_child(l)
		l.position.z = 0.018
		_schild[k] = l

func _teil(k: String, prop: String, p: Vector3, yaw: float) -> Node3D:
	var n := HdProps.make(prop, Vector3.ZERO)
	annex.add_child(n)
	n.position = _w(p)
	n.rotation.y = yaw
	_teile[k] = n
	return n

# ---------------------------------------------------------------- Der Abend
func _abend() -> void:
	pk = {}; uhr = 0.0; applaus = 0.0; lacher = 0.0; n_stich = 0; treffer = 0; offen.clear()
	for A in AKTE:
		for s in A:
			if s.size() > 3:
				n_stich += 1
	await _vorspiel()
	_hud_bauen()
	spiel = true
	for i in 5:
		if nur != "" and not str(i) in nur:
			continue
		akt = i
		witze.clear()
		await _akt(AKTE[i])
	spiel = false
	offen.clear()
	_karten_neu()
	if _hud:
		_hud.queue_free()
		_hud = null
	await _nachspiel()
	await _ende()

func _sag(z: Array) -> void:
	await g.ui.say(z if not schnell else [z[0]])

func _besetzen() -> void:
	for e in DARSTELLER:
		var n := _wer(e[0], e[1], _w(e[2]), e[3], e[4])
		n.ground = func(_x, _z, _y): return Y0 + D
		n.set_solid(false)
	var ba := HdProps.make("Baum_Pappe", Vector3.ZERO)
	leute.neville.add_child(ba)
	ba.position = Vector3(0, leute.neville.head_h - 1.72, 0.20)
	for e in SAAL:
		var i := leute.size()
		var x: float = 82.3 + e[2] * 2.15
		var n := _wer("saal%d" % i, e[0], Vector3(x, Y0, -4.2 + e[1] * 1.75), PI, "Publikum")
		n.manual = true
		n.set_solid(false)
		n.rig.sit = 1.0
		n.rig.seat_h = 0.46

func _vorspiel() -> void:
	var ui: GameUI = g.ui
	await ui.fade(1.0, 0.3)
	g._set_sky("night")
	g.dark_level = true
	g.cat_pinned = true
	g.no_switch = true
	g.filch.set_lantern_mode(2)
	ui.show_hud(false)
	g.control_lock = true
	_vorhang(false, 0.0)
	_prospekt(0, true)
	_besetzen()
	g.place_actor(g.filch, _w(Vector3(83.0, D + 0.05, -16.4)), 0.6)
	g.place_actor(g.cat, _w(Vector3(80.8, 0.05, -5.6)), 0.0)
	g.cat.visible = false
	g.cat.frozen = true
	var lo: Npc = leute.lock
	lo.global_position = _w(Vector3(84.4, D, -16.0))
	lo.yaw = -1.9; lo.base_yaw = -1.9
	await ui.show_card("Bonusgeschichte", "Vorhang auf!", "14. Februar 1993. Hinter der Bühne.", 3.6 if not schnell else 0.1)
	g.cine_begin()
	g.cine_shot(_w(Vector3(85.0, 2.75, -18.3)), _w(Vector3(83.6, 2.35, -16.3)), 44.0)
	ui.fade(0.0, 0.6)
	await _sag([["lockhart", "Mein lieber Filch! Heute Abend spielt ganz Hogwarts MICH. Fünf Akte. Ich spiele mich selbst. Wer sonst wäre hübsch genug?"], ["filch", "Und wer macht Licht, Vorhang, Donner, Wind, Nebel …"], ["lockhart", "Sie!"], ["filch", "ALLEIN?!"],
		["lockhart", "Und dafür bekommen Sie, wie versprochen, mein Mittel. Für Ihre … Miezekatze."], ["erzaehler", "Mrs. Norris ist seit Halloween versteinert. Filch hat seitdem keine Nacht durchgeschlafen."], ["filch", "… Wo ist der Donner?"]])
	g.cine_shot(_w(Vector3(83.2, 3.1, -18.9)), _w(Vector3(81.0, 2.2, -13.6)), 58.0)
	await _sag([["lockhart", "Hören Sie auf die STICHWÖRTER. Sage ich „Gewitter“, dann wackeln Sie am Blech. Sage ich „Nebel“, dann nebeln Sie. Ganz einfach!"]])
	g.cine_shot(_w(Vector3(85.4, 3.0, -16.5)), _w(Vector3(90.6, 2.0, -18.8)), 58.0)
	await _sag([["lockhart", "Und falls ich meinen Text vergesse: FLÜSTERN Sie ihn mir zu. Ich habe so viele Heldentaten, da verwechselt man schon mal, wer sie … äh … WELCHE es waren."], ["filch", "Was, wenn was schiefgeht?"], ["lockhart", "Dann lächle ich."]])
	lo.global_position = _w(MITTE)
	lo.yaw = 0.0; lo.base_yaw = 0.0
	g.cine_end()
	g.place_actor(g.filch, _w(Vector3(83.0, D + 0.05, -11.0)), PI)
	ui.show_hud(true)
	g.set_camera_behind(g.filch)
	g.control_lock = false
	for k in ST:
		var kk: String = k
		_it({ "pos": _w(ST[k][0]) + Vector3.UP * 0.6, "r": 1.45, "immer": true, "label": func(): return _aufschrift(kk), "hold": ST[k][2], "on_done": func(): _station(kk), "cond": func(): return spiel })

func _aufschrift(k: String) -> String:
	match k:
		"vorhang": return "Vorhang zuziehen" if vor_auf else "Vorhang aufziehen"
		"flug": return "Lockhart herunterlassen" if oben else "Lockhart hochziehen"
		"donner": return "Am Donnerblech rütteln"
		"wind": return "Windmaschine kurbeln"
		"kulisse": return "Kulisse wechseln: jetzt %s, dann %s" % [PROSPEKT[kul], PROSPEKT[(kul + 1) % 4]]
		"klappe": return "Falltür auslösen"
		"nebel": return "Nebel pumpen"
		"licht": return "Scheinwerfer ausmachen" if licht_an else "Scheinwerfer anmachen"
	return "Wassereimer werfen"

# ---------------------------------------------------------------- Ein Akt
func _akt(A: Array) -> void:
	for s in A:
		if s[0] == "!":
			await _befehl(s[1])
			continue
		if s[0] == "?":
			await _fluestern(FLUESTER[s[1]])
			continue
		_sprich(s[0], s[1])
		if s.size() > 3:
			_stichwort(s)
		var t := clampf(1.0 + s[1].length() * 0.052, 1.8, 6.5) if s.size() < 7 else float(s[6])
		if schnell:
			t = 0.3
		await _warte(t)
		if s.size() > 3 and s.size() < 7:
			while not offen.is_empty():
				await _warte(0.05)
			await _warte(0.4 if not schnell else 0.0)
	while not offen.is_empty():
		await _warte(0.05)

func _sprich(wer: String, text: String, sek := -1.0) -> void:
	if wer == "":
		return
	var nm: String = { "lockhart": "Lockhart", "percy": "Percy", "neville": "Neville", "hermine": "Hermine", "ron": "Ron", "harry": "Harry", "goyle": "Goyle", "snape": "Snape", "filch": "Filch", "fred": "Fred", "george": "George" }.get(wer, wer)
	g.ui.subtitle(nm, text.replace("*", ""), sek if sek > 0 else clampf(1.6 + text.length() * 0.055, 2.4, 8.0))
	g.audio.voice(wer)
	for k in leute:
		if is_instance_valid(leute[k]) and leute[k].rig:
			leute[k].rig.talk = (k == wer or (k == "lock" and wer == "lockhart"))
	_sprech = wer

func _warte(sek: float) -> void:
	var t := 0.0
	while true:
		var dt := await _bild()
		t += dt
		_takt(dt)
		if t >= sek:
			break

func _stichwort(s: Array) -> void:
	var k: String = s[2]
	var ziel := -1
	if ":" in k:
		ziel = int(k.split(":")[1])
		k = k.split(":")[0]
	var mx: float = s[3] / g.schwer(0.7, 1.25)
	var c := { "k": k, "ziel": ziel, "rest": mx, "max": mx, "s": s, "m": "" }
	offen.append(c)
	if akt == 0 or g.schwer(0.5, 1.0) < 1.0 or k in ["goyle", "eimer"]:
		c.m = "st%d" % randi()
		_marke(c.m, _w(ST[k][0]) if ST.has(k) else (func(): return leute.goyle.global_position), 2.4 if k != "goyle" else 2.2)
	if k == "goyle":
		_goyle_schlaeft()
	if k == "eimer":
		_brand(true)
	if ziel >= 0 and _stand(k) == ziel:            # steht schon richtig
		_geschafft(c)
	_karten_neu()

func _stand(k: String) -> int:
	return { "vorhang": int(vor_auf), "licht": int(licht_an), "flug": int(oben), "kulisse": kul }.get(k, -1)

func _takt(dt: float) -> void:
	for c in offen.duplicate():
		c.rest -= dt
		if c.rest <= 0.0:
			_verpasst(c)
	_karten_takt()
	_guck(dt)
	if auto.is_valid():
		auto.call(dt)
	# Filch steht im Rampenlicht
	var f: Vector3 = g.filch.global_position
	if f.x > 84.7 and f.x < 95.3 and f.z > -14.8 and f.z < -8.2 and vor_auf and not witze.has("buehne"):
		_witz("buehne", 5.0)
		_sprich("lockhart", ["Und da … äh … ein wilder HAUSMEISTER! Auch ihn besiegte ich!", "Da ist er wieder! Der Wüsten-Filch! Husch!", "Ein Schneemensch! Nein. Nur Filch.", "Mein größter Bewunderer stürmt die Bühne! Verständlich!", "FILCH! Runter von meinem ENDE!"][akt])
	if _spot.visible and leute.has("lock"):
		var z: Vector3 = leute.lock.global_position + Vector3.UP * 1.3
		_spot.look_at(z)
		_kopf.look_at(z, Vector3.UP, true)
	if fliegt:
		leute.lock.global_position = _w(MITTE) + Vector3(sin(uhr * 0.9) * 0.35, 2.3 + 0.12 * sin(uhr * 1.7), 0)
		leute.lock.model.rotation.z = 0.14 * sin(uhr * 0.9 + 0.7)

func _geschafft(c: Dictionary) -> void:
	offen.erase(c)
	if c.m != "":
		_marke_weg(c.m)
	treffer += 1
	applaus += (0.65 + 0.35 * clampf(c.rest / c.max * 1.6, 0.0, 1.0)) * 85.0 / n_stich
	g.audio.play("applaus" if c.k == "vorhang" and not vor_auf else "applaus_wenig", -9.0 if c.k == "vorhang" else -13.0)
	_antwort(c.s[4])
	_karten_neu()

func _verpasst(c: Dictionary) -> void:
	offen.erase(c)
	if c.m != "":
		_marke_weg(c.m)
	_lachen(1.2)
	_antwort(c.s[5])
	match c.k:                      # das Stück geht trotzdem weiter
		"vorhang": _vorhang(c.ziel == 1, 1.4)
		"kulisse": pass
		"eimer": _brand(false)
	_karten_neu()

func _antwort(a: Array) -> void:
	if a[0] == "!":
		_befehl(a[1])
	elif a[0] != "":
		_sprich(a[0], a[1])

func _lachen(p: float) -> void:
	lacher += p * 100.0 / 185.0
	g.audio.play("lachen%d" % (2 if p >= 5.0 else randi() % 2), -7.0, randf_range(0.95, 1.06))
	for k in leute:
		if k.begins_with("saal") and is_instance_valid(leute[k]) and randf() < 0.5:
			leute[k].rig.talk = true

func _witz(id: String, p: float) -> bool:           # jeder Gag zieht nur einmal je Akt
	if witze.has(id):
		return false
	witze[id] = 1
	_lachen(p)
	return true

# ---------------------------------------------------------------- Stationen
const FALSCH := {
	"donner": ["ron", "Hat da wer den Schrank umgeworfen?"], "nebel": ["harry", "Wo sind denn alle hin?"], "wind": ["lockhart", "MEINE HAARE!"], "licht": ["lockhart", "Hier! Hierher! Ich bin HIER!"],
	"klappe": ["percy", "Wer hat die Klappe aufgemacht? KLAPPE!"], "eimer": ["snape", "Erfrischend."], "kulisse": ["neville", "Huch. Wir sind umgezogen."], "flug": ["lockhart", "WAAAH! Das kommt erst im VIERTEN Akt!"], "vorhang": ["percy", "NOCH NICHT!"],
}
func _station(k: String) -> void:
	if k != "kulisse":
		_effekt(k)
	else:
		_prospekt((kul + 1) % 4)
	for c in offen:
		if c.k == k:
			if c.ziel >= 0 and _stand(k) != c.ziel:
				if vor_auf or k != "kulisse":
					_witz(k, 3.0)
				return
			_geschafft(c)
			return
	if k == "vorhang" and not vor_auf:                # aus Versehen zu
		_witz(k, 4.0)
		_antwort(FALSCH[k])
		var tw: Tween = g.create_tween()
		tw.tween_interval(2.5)
		tw.tween_callback(func():
			if spiel and not vor_auf and not offen.any(func(c): return c.k == "vorhang"): _vorhang(true, 1.2))
		return
	if vor_auf or k == "flug":
		if _witz(k, 3.0):
			_antwort(FALSCH[k])
		if k == "flug" and oben:                      # nach dem Schreck wieder herunter
			var tw: Tween = g.create_tween()
			tw.tween_interval(3.0)
			tw.tween_callback(func():
				if spiel and oben and akt != 3: _fliegen(false))

func _effekt(k: String) -> void:
	var tw: Tween = g.create_tween()
	match k:
		"vorhang":
			_vorhang(not vor_auf, 1.5)
		"flug":
			_fliegen(not oben)
		"donner":
			g.audio.play("donnerblech", 0.0, randf_range(0.92, 1.05))
			g.cam_shake = 0.15
			var b: Node3D = _teile.donner
			for i in 14:
				tw.tween_property(b, "rotation:x", (0.16 if i % 2 else -0.16) * (1.0 - i / 14.0), 0.07)
			var t2: Tween = g.create_tween()
			for e in [7.0, 0.5, 5.0, 0.0]:
				t2.tween_property(_blitz, "light_energy", e, 0.07)
		"wind":
			g.audio.play("whoosh", 0.0, 0.45)
			g.audio.play("wind", -8.0, 1.4)
			tw.tween_property(_teile.wind, "rotation:x", _teile.wind.rotation.x + TAU * 5.0, 3.2).set_trans(Tween.TRANS_SINE)
			_treiben()
		"klappe":
			g.audio.play("clank", -2.0, 0.7)
			tw.tween_property(_teile.klappe, "rotation:x", 0.5, 0.15)
			tw.parallel().tween_property(_deckel, "rotation:z", 1.7, 0.2)
			tw.tween_interval(1.4)
			tw.tween_property(_teile.klappe, "rotation:x", -0.5, 0.3)
			tw.parallel().tween_property(_deckel, "rotation:z", 0.0, 0.3)
			if goyle_zu == "fee" and offen.any(func(c): return c.k == "klappe"):
				goyle_zu = "weg"
				_goyle_y(D, -1.6, 0.35)
		"nebel":
			g.audio.play("zischen", -6.0, 0.7)
			for i in 4:
				_nebel(Vector3(86.6 + i * 2.3, D + 0.25, -12.6 + (i % 2) * 1.6))
		"licht":
			licht_an = not licht_an
			_spot.visible = licht_an
			g.audio.play("click", -4.0, 0.6)
			for l in _hell:
				l.light_energy = 0.8 if licht_an else 1.5
		"eimer":
			g.audio.play("splat", 0.0, 0.6)
			_spritzer()
			if brennt:
				_brand(false)

func _vorhang(auf: bool, sek: float) -> void:
	vor_auf = auf
	if sek > 0.0:
		g.audio.play("seilzug", -4.0)
	if not auf and licht_an:
		licht_an = false
		_spot.visible = false
		for l in _hell:
			l.light_energy = 1.5
	for w in _tuch:
		var z := 0.14 if auf else 1.0
		if sek <= 0.0:
			w.scale.x = z
		else:
			g.create_tween().tween_property(w, "scale:x", z, sek).set_trans(Tween.TRANS_SINE)
	if sek > 0.0:
		var r: Node3D = _teile.vorhang
		g.create_tween().tween_property(r, "rotation:x", r.rotation.x + TAU * (3 if auf else -3), sek)

func _prospekt(i: int, sofort := false) -> void:
	var alt: Node3D = _prosp[kul]
	kul = i
	var neu_: Node3D = _prosp[i]
	for q in _prosp:
		if q != alt and q != neu_:
			q.visible = false
	neu_.visible = true
	var unten := Y0 + D + 3.1
	if sofort:
		for q in _prosp:
			q.visible = q == neu_
		neu_.position.y = unten
		return
	g.audio.play("seilzug", -8.0, 1.3)
	var r: Node3D = _teile.kulisse
	g.create_tween().tween_property(r, "rotation:x", r.rotation.x + TAU * 2.0, 0.8)
	if alt == neu_:
		return
	neu_.position.y = unten + 6.6
	g.create_tween().tween_property(neu_, "position:y", unten, 0.8).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	var tw: Tween = g.create_tween()
	tw.tween_property(alt, "position:y", unten + 6.6, 0.7)
	tw.tween_callback(func(): if _prosp[kul] != alt: alt.visible = false)

func _fliegen(auf: bool) -> void:
	var lo: Npc = leute.lock
	fliegt = false
	oben = auf
	g.audio.play("seilzug", -4.0, 0.9)
	var r: Node3D = _teile.flug
	g.create_tween().tween_property(r, "rotation:x", r.rotation.x + TAU * (3 if auf else -3), 0.9)
	lo.manual = auf
	if _seil == null:
		_seil = MeshInstance3D.new()
		var cy := CylinderMesh.new()
		cy.top_radius = 0.012
		cy.bottom_radius = 0.012
		cy.height = 6.0
		_seil.mesh = cy
		_seil.material_override = HdProps.material("Kordel")
		lo.model.add_child(_seil)
		_seil.position = Vector3(0, 4.4, -0.12)
	_seil.visible = auf
	lo.model.rotation.z = 0.0
	var tw: Tween = g.create_tween()
	tw.tween_property(lo, "global_position", _w(MITTE) + Vector3(0, 2.3 if auf else 0.0, 0), 0.9 if auf else 0.7).set_trans(Tween.TRANS_SINE)
	if auf:
		tw.tween_callback(func(): fliegt = oben)

func _treiben() -> void:                 # Blätter und Papier fegen über die Bühne
	var ps := _teilchen(60, 2.6, Vector2(0.10, 0.07), Color(0.85, 0.78, 0.6), false)
	ps.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	ps.emission_box_extents = Vector3(0.3, 1.6, 2.4)
	ps.direction = Vector3(1, 0.05, 0)
	ps.spread = 12.0
	ps.initial_velocity_min = 4.0
	ps.initial_velocity_max = 7.0
	ps.gravity = Vector3(0.5, -0.4, 0)
	ps.angular_velocity_min = -400.0
	ps.angular_velocity_max = 400.0
	ps.explosiveness = 0.1
	_ding(ps, _w(Vector3(84.9, D + 1.8, -11.6)))
	ps.emitting = true

func _teilchen(n: int, leben: float, gr: Vector2, f: Color, rauch: bool) -> CPUParticles3D:
	var ps := CPUParticles3D.new()
	ps.amount = n
	ps.lifetime = leben
	ps.one_shot = true
	var q := QuadMesh.new()
	q.size = gr
	var m := StandardMaterial3D.new()
	m.albedo_color = f
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	if rauch:
		var gd := Gradient.new()
		gd.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
		var gt := GradientTexture2D.new()
		gt.gradient = gd
		gt.fill = GradientTexture2D.FILL_RADIAL
		gt.fill_from = Vector2(0.5, 0.5)
		gt.fill_to = Vector2(0.5, 0.0)
		m.albedo_texture = gt
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var cr := Gradient.new()
		cr.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
		cr.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
		ps.color_ramp = cr
	q.material = m
	ps.mesh = q
	return ps

func _nebel(p: Vector3) -> void:
	var ps := _teilchen(22, 5.0, Vector2(1.9, 1.2), Color(0.80, 0.86, 0.92, 0.16), true)
	ps.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	ps.emission_box_extents = Vector3(1.2, 0.1, 0.8)
	ps.direction = Vector3(1, 0.2, 0)
	ps.spread = 80.0
	ps.initial_velocity_min = 0.15
	ps.initial_velocity_max = 0.6
	ps.gravity = Vector3(0, 0.03, 0)
	ps.explosiveness = 0.4
	_ding(ps, _w(p))
	ps.emitting = true

func _spritzer() -> void:
	var ps := _teilchen(50, 0.9, Vector2(0.05, 0.05), Color(0.6, 0.78, 0.95), false)
	ps.direction = Vector3(0, 1, 0.4)
	ps.spread = 60.0
	ps.initial_velocity_min = 2.0
	ps.initial_velocity_max = 5.0
	ps.explosiveness = 0.95
	_ding(ps, _w(Vector3(92.6, D + 0.8, -14.2)))
	ps.emitting = true

func _brand(an: bool) -> void:
	brennt = an
	if an:
		if _feuer == null:
			_feuer = Node3D.new()
			annex.add_child(_feuer)
			_feuer.position = _w(Vector3(92.6, D, -14.75))
			HdProps.flammen(_feuer, [Vector3(-0.6, 0.25, 0), Vector3(-0.15, 0.4, 0.05), Vector3(0.3, 0.3, 0), Vector3(0.7, 0.2, 0.05)], 0.75)
			var l := OmniLight3D.new()
			l.light_color = Color(1.0, 0.45, 0.12)
			l.light_energy = 3.0
			l.omni_range = 5.0
			l.position = Vector3(0, 0.7, 0.4)
			_feuer.add_child(l)
		_feuer.visible = true
		g.audio.play("zischen", -4.0, 0.5)
	elif _feuer:
		_feuer.visible = false

# ---------------------------------------------------------------- Goyle und andere Pannen
func _goyle_y(von: float, nach: float, sek: float) -> void:
	var n: Npc = leute.goyle
	n.manual = true
	n.visible = true
	n.global_position = _w(Vector3(KLAPPE.x, von, KLAPPE.z))
	n.yaw = 0.0; n.base_yaw = 0.0
	var tw: Tween = g.create_tween()
	tw.tween_property(n, "global_position:y", Y0 + nach, sek).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN if nach < von else Tween.EASE_OUT)
	tw.tween_callback(func():
		n.manual = false
		n.visible = nach >= D)

func _kostuem(teil: String) -> void:
	for k in _rolle:
		_rolle[k].visible = false
	if not _rolle.has(teil):
		var h := HdProps.make(teil, Vector3.ZERO, 0.0, { "scale": 1.12 })
		leute.goyle.am_kopf(h, Vector3(0, 0.135, -0.085))
		_rolle[teil] = h
	_rolle[teil].visible = true

func _goyle_schlaeft() -> void:
	_kostuem("Kopf_Werwolf")
	var n: Npc = leute.goyle
	n.path.clear()
	n.manual = false
	n.visible = true
	n.global_position = _w(Vector3(83.3, D, -16.9))
	n.yaw = 1.2; n.base_yaw = 1.2
	var it := _it({ "pos": func(): return n.global_position + Vector3.UP * 0.8, "r": 1.7, "immer": true, "rang": 5, "label": "Goyle wecken", "on_done": func(): _goyle_wach() })
	_weck = it
	g.bubble(n, "Zzz … Mama … noch ein Keks …", 6.0, 0.4)

var _weck
func _goyle_wach() -> void:
	if _weck:
		_weg(_weck)
		_weck = null
	g.audio.play("clank", -8.0, 1.4)
	for c in offen:
		if c.k == "goyle":
			_geschafft(c)
			break

func _befehl(b: String) -> void:
	var n: Npc = leute.goyle
	match b:
		"goyle_fee":
			if goyle_zu == "fee":
				return
			goyle_zu = "fee"
			_kostuem("Kopf_Todesfee")
			n.visible = true
			n.manual = false
			n.global_position = _w(Vector3(94.9, D, -14.3))
			n.go([_w(Vector3(KLAPPE.x, D, KLAPPE.z))], 2.4)
		"goyle_weg":
			if n.visible and goyle_zu == "fee":
				n.go([_w(Vector3(95.2, D, -14.4)), _w(Vector3(97.0, D, -16.0))], 2.4)
			goyle_zu = "weg"
		"goyle_wolf":
			if _weck:
				_weg(_weck)
				_weck = null
			goyle_zu = "wolf"
			n.go([_w(Vector3(83.4, D, -11.9)), _w(Vector3(87.9, D, -12.0))], 3.0)
		"goyle_yeti":
			if goyle_zu == "yeti":
				return
			goyle_zu = "yeti"
			_kostuem("Kopf_Yeti")
			n.path.clear()
			_goyle_y(-1.6, D, 0.5)
		"schilder":
			g.audio.play("whoosh", -6.0, 1.3)
			for p in [["donner", "nebel"], ["wind", "kulisse"]]:
				_schild[p[0]].text = ST[p[1]][1]
				_schild[p[1]].text = ST[p[0]][1]
			_sprich("fred", "Wir haben hinten ein bisschen UMDEKORIERT, Filch!")
			await _warte(2.4 if not schnell else 0.1)
			_sprich("george", "Die Schilder stimmen jetzt … nicht mehr alle. Toi, toi, toi!")
			await _warte(2.6 if not schnell else 0.1)
		"absturz":
			if oben:
				_fliegen(false)
				g.cam_shake = 0.3
				g.audio.play("clank", 0.0, 0.5)
			_sprich("lockhart", "AAAAAH! … Und das, liebe Kinder, war … ABSICHT.")
		"bildnis":
			_bild_gross.visible = true
			_bild_gross.position.y = Y0 + 9.0
			_bild_gross.rotation = Vector3.ZERO
			g.audio.play("seilzug", -4.0, 0.7)
			g.create_tween().tween_property(_bild_gross, "position:y", Y0 + D + 3.0, 1.8).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			await _warte(2.4 if not schnell else 0.1)

# ---------------------------------------------------------------- Soufflieren: 1, 2, 3 (man darf dabei weiterlaufen)
func _fluestern(f: Array) -> void:
	_sprich(f[0][0], f[0][1], 11.0)
	var o: Array = f[1]
	_fluester_zeigen(o)
	wahl_laeuft = true
	var w := -1
	var t: float = 9.0 / g.schwer(0.6, 1.3)
	while w < 0 and t > 0.0:
		var dt := await _bild()
		t -= dt
		_takt(dt)
		for k in 3:
			if Input.is_physical_key_pressed(KEY_1 + k) or Input.is_physical_key_pressed(KEY_KP_1 + k):
				w = k
		if antwort >= 0:
			w = antwort
	wahl_laeuft = false
	_fluester.queue_free()
	_fluester = null
	if w < 0:
		_sprich("lockhart", "… und das ist eine SEHR lange Geschichte! Weiter!")
		_lachen(2.0)
	else:
		var a: Array = o[w]
		_sprich("filch", "(flüstert) " + a[0], 2.4)
		await _warte(1.9 if not schnell else 0.05)
		if a[3] in ["gut", "filch"]:
			applaus += 3.0
			g.audio.play("applaus_wenig" if a[3] == "gut" else "applaus", -8.0)
		if a[3] in ["witz", "filch", "katze"]:
			_lachen(6.0)
		if a[3] in ["filch", "katze"]:
			pk["_" + a[3]] = 1
		_sprich(a[1], a[2])
	await _warte(2.6 if not schnell else 0.05)

func _fluester_zeigen(o: Array) -> void:
	var ui: GameUI = g.ui
	_fluester = PanelContainer.new()
	_fluester.add_theme_stylebox_override("panel", ui.parchment(0.96))
	_fluester.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(_fluester, Control.PRESET_CENTER_BOTTOM, -430, -330, 430, -178)
	var r: RichTextLabel = ui.rich(22, Color(0.2, 0.14, 0.08))
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.text = "[color=#7a1c10][b]Flüstern:[/b][/color]\n" + "\n".join([0, 1, 2].map(func(i): return "[b][%d][/b]  „%s“" % [i + 1, o[i][0]]))
	_fluester.add_child(r)
	ui.full.add_child(_fluester)

# ---------------------------------------------------------------- Anzeige
func _hud_bauen() -> void:
	var ui: GameUI = g.ui
	_tafel("[b]„Ich, Gilderoy“[/b]\nHör auf die STICHWÖRTER und lauf zur richtigen Station.")
	_hud = Control.new()
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.full.add_child(_hud)
	_bal.clear()
	var kopf := PanelContainer.new()
	kopf.add_theme_stylebox_override("panel", ui.dark(0.78))
	ui.place(kopf, Control.PRESET_CENTER_TOP, -250, 16, 250, 92)
	_hud.add_child(kopf)
	var v := VBoxContainer.new()
	kopf.add_child(v)
	for e in [["Applaus", Color(1.0, 0.80, 0.35)], ["Lacher", Color(0.55, 0.85, 1.0)]]:
		var h := HBoxContainer.new()
		var l: Label = ui.lbl(20, e[1], ui.font_b)
		l.text = e[0]
		l.custom_minimum_size.x = 96
		h.add_child(l)
		var b := ProgressBar.new()
		ui.balken(b, e[1])
		b.custom_minimum_size = Vector2(370, 16)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(b)
		v.add_child(h)
		_bal.append(b)
	_karten = VBoxContainer.new()
	_karten.add_theme_constant_override("separation", 8)
	ui.place(_karten, Control.PRESET_TOP_LEFT, 24, 150, 330, 500)
	_hud.add_child(_karten)
	_guckloch()

# Livebild der Bühne, vom Saal aus gesehen: hinter der Bühne schaut man sonst nur auf Winden und Wände
var _loch: SubViewport
var _loch_t := 0.0
func _guckloch() -> void:
	var ui: GameUI = g.ui
	var ra := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.05, 0.03)
	sb.border_color = Color(0.62, 0.42, 0.14)
	sb.set_border_width_all(5)
	sb.set_corner_radius_all(6)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 8
	ra.add_theme_stylebox_override("panel", sb)
	ra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(ra, Control.PRESET_TOP_RIGHT, -474, 136, -22, 384)
	_hud.add_child(ra)
	var tr := TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ra.add_child(tr)
	_loch = SubViewport.new()
	_loch.size = Vector2i(512, 280)
	_loch.world_3d = g.get_viewport().world_3d
	_loch.render_target_update_mode = SubViewport.UPDATE_ONCE
	_loch.positional_shadow_atlas_size = 1024
	_hud.add_child(_loch)
	var c := Camera3D.new()
	c.fov = 40.0
	c.far = 60.0
	_loch.add_child(c)
	c.look_at_from_position(_w(Vector3(90.0, 3.0, 2.2)), _w(Vector3(90.0, 2.95, -11.0)))
	c.current = true
	tr.texture = _loch.get_texture()
	var l: Label = ui.lbl(17, Color(0.96, 0.88, 0.66), ui.font_i)
	l.text = "Durchs Guckloch"
	ui.place(l, Control.PRESET_TOP_RIGHT, -466, 386, -26, 410)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hud.add_child(l)

func _guck(dt: float) -> void:                # rund 20 Bilder je Sekunde reichen
	if _loch == null or not is_instance_valid(_loch) or g.get_viewport().disable_3d:
		return
	_loch_t -= dt
	if _loch_t <= 0.0:
		_loch_t = 0.045
		_loch.render_target_update_mode = SubViewport.UPDATE_ONCE

func _karten_neu() -> void:
	if _hud == null or not is_instance_valid(_karten):
		return
	for c in _karten.get_children():
		c.queue_free()
	var streng: bool = g.schwer(1.0, 2.0) > 1.5
	for c in offen:
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", g.ui.parchment(0.96))
		var v := VBoxContainer.new()
		p.add_child(v)
		var l: Label = g.ui.lbl(24, Color(0.48, 0.10, 0.06), g.ui.font_b)
		var nm: String = "GOYLE WECKEN" if c.k == "goyle" else ("WASSER!" if c.k == "eimer" else ST[c.k][1])
		if c.k == "kulisse":
			nm = "KULISSE: " + PROSPEKT[c.ziel]
		elif c.k == "vorhang":
			nm = "VORHANG " + ("AUF" if c.ziel == 1 else "ZU")
		elif c.k == "flug":
			nm = "FLUGSEIL " + ("HOCH" if c.ziel == 1 else "RUNTER")
		l.text = "Stichwort!" if streng else nm
		v.add_child(l)
		var b := ProgressBar.new()
		g.ui.balken(b, Color(0.93, 0.62, 0.15))
		b.max_value = c.max
		b.custom_minimum_size = Vector2(270, 12)
		v.add_child(b)
		c["b"] = b
		_karten.add_child(p)

func _karten_takt() -> void:
	for c in offen:
		if c.has("b") and is_instance_valid(c.b):
			c.b.value = c.rest
			g.ui.balken_farbe(c.b, Color(0.93, 0.62, 0.15) if c.rest > c.max * 0.35 else Color(0.88, 0.16, 0.08))
	if _hud and _bal.size() == 2:
		_bal[0].value = lerpf(_bal[0].value, minf(100.0, applaus), 0.1)
		_bal[1].value = lerpf(_bal[1].value, minf(100.0, lacher), 0.1)

# ---------------------------------------------------------------- Nach der Vorstellung
func _nachspiel() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	_tafel("")
	await ui.fade(1.0, 0.4)
	ui.show_hud(false)
	for i in ST.keys():
		_schild[i].text = ST[i][1]
	if oben:
		_fliegen(false)
	_brand(false)
	_vorhang(true, 0.0)
	if not licht_an:
		_effekt("licht")
	leute.lock.global_position = _w(MITTE)
	leute.lock.manual = false
	_spot.look_at(_w(MITTE) + Vector3.UP * 1.3)
	g.place_actor(g.filch, _w(Vector3(83.0, D + 0.05, -11.9)), PI / 2)
	g.cine_begin()
	g.cine_shot(_w(Vector3(90, 2.9, 1.5)), _w(Vector3(90, 3.2, -11.0)), 54.0)
	ui.fade(0.0, 0.6)
	g.audio.play("applaus", 0.0)
	var komisch := lacher > applaus
	if komisch:
		g.audio.play("lachen2", -3.0)
	await _sag([["erzaehler", "Der ganze Saal steht." if maxf(lacher, applaus) >= 60.0 else "Der halbe Saal steht. Die andere Hälfte sucht den Ausgang."], ["lockhart", "Danke! DANKE! Ich weiß! Ich WEISS!"],
		["snape", "Ich habe Tränen gelacht. Innerlich. Man sieht es mir nicht an."] if komisch else ["mcgonagall", "Albus … das war erstaunlich gut. Die TECHNIK, meine ich."]])
	g.cine_shot(_w(Vector3(84.7, 2.7, -13.9)), _w(Vector3(83.1, 2.45, -11.9)), 42.0)
	leute.lock.global_position = _w(Vector3(84.7, D, -11.9))
	leute.lock.yaw = -PI / 2; leute.lock.base_yaw = -PI / 2
	await _sag([["filch", "So. Das Mittel. Für meine Katze."], ["lockhart", "Das … Mittel? Ach! DAS Mittel! Ja, also … das Rezept steht in einem meiner Bücher. In einem … künftigen."], ["filch", "Sie haben gar keins."], ["lockhart", "Ich habe eine SIGNIERTE POSTKARTE!"]])
	leute.lock.go([_w(Vector3(84.7, D, -8.6))], 2.6)
	g.cine_shot(_w(Vector3(84.3, 2.65, -11.0)), _w(Vector3(83.0, 2.55, -11.9)), 36.0)
	await _sag([["filch", "…"], ["dumbledore", "Argus? Kommen Sie doch einmal nach vorn. Da ist noch jemand, der sitzen geblieben ist."]])
	await ui.fade(1.0, 0.4)
	# Erste Reihe: Mrs. Norris auf einem Kissen, mit Programmheft
	g.cat.visible = true
	g.place_actor(g.cat, _w(Vector3(90.4, 0.56, -5.9)), PI)
	_kissen()
	_steinkatze(true)
	g.place_actor(g.filch, _w(Vector3(89.4, 0.05, -6.2)), 1.25)
	var du := _wer("dumb2", "g_dumbledore", _w(Vector3(91.9, 0, -6.3)), -1.3, "Albus Dumbledore")
	du.set_solid(false)
	g.cine_shot(_w(Vector3(90.5, 1.35, -7.4)), _w(Vector3(90.5, 1.05, -5.5)), 58.0)
	ui.fade(0.0, 0.8)
	await _sag([["erzaehler", "In der ersten Reihe, auf einem Samtkissen, sitzt Mrs. Norris. Steif und grau. Jemand hat ihr ein Programmheft hingelegt."], ["dumbledore", "Madam Pomfrey fand, sie sollte das nicht verpassen."], ["filch", "Sie … sie hat alles gesehen?"], ["dumbledore", "Den ganzen Abend. Von hier hat man den besten Blick auf den Donner."]])
	g.cine_shot(_w(Vector3(90.85, 1.25, -7.0)), _w(Vector3(89.75, 1.35, -5.95)), 40.0)
	await _sag([["filch", "Hast du das gehört, meine Süße? Das Rumsen? Das war ICH."], ["filch", "Der Nebel auch. Alles."]] + ([["filch", "Und einmal hat er meinen Namen gesagt. Laut. Vor ALLEN."]] if pk.has("_filch") else []) + ([["filch", "Und dich haben sie zur Heldin gemacht. Zu Recht."]] if pk.has("_katze") else []))
	await _sag([["dumbledore", "Professor Sprouts Alraunen bekommen die ersten Pickel, Argus. Noch ein paar Wochen."], ["filch", "Pickel sind gut?"], ["dumbledore", "Pickel sind GROSSARTIG."], ["filch", "Dann … spiel ich dir morgen noch mal den Donner vor. Ganz leise."]])
	await ui.fade(1.0, 0.8)
	_steinkatze(false)
	g.cine_end()

func _kissen() -> void:
	var k := MeshInstance3D.new()
	k.mesh = HdMat.box(Vector3(0.62, 0.14, 0.55), 0.06)
	k.material_override = HdMat.surf("velvet", Color(0.42, 0.03, 0.05))
	_ding(k, _w(Vector3(90.4, 0.49, -5.9)))
	var h := HdProps.make("Holzkiste", Vector3.ZERO) if HdProps.has("Holzkiste") else null
	if h == null:
		h = MeshInstance3D.new()
		h.mesh = HdMat.box(Vector3(0.66, 0.42, 0.60), 0.02)
		h.material_override = HdProps.material("Holz_Dunkel")
	_ding(h, _w(Vector3(90.4, 0.21, -5.9)))
	var z := MeshInstance3D.new()
	z.mesh = HdMat.box(Vector3(0.15, 0.006, 0.21), 0.001)
	z.material_override = HdProps.material("Pappe_Weiss")
	_ding(z, _w(Vector3(90.14, 0.565, -6.08)))
	z.rotation.y = 0.4

var _alt_mat := {}
func _steinkatze(an: bool) -> void:
	for mi: MeshInstance3D in g.cat.find_children("*", "MeshInstance3D", true, false):
		if an:
			_alt_mat[mi] = mi.material_override
			mi.material_override = HdMat.surf("stone", Color(0.46, 0.46, 0.44), { "local_space": true, "scale": 3.0 })
		elif _alt_mat.has(mi):
			mi.material_override = _alt_mat[mi]
	if not an:
		_alt_mat.clear()

func punkte() -> int:
	return clampi(int(round(maxf(applaus, lacher))), 0, 100)

func _ende() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	ui.set_objective("")
	var p := punkte()
	var a := mini(100, int(round(applaus)))
	var l := mini(100, int(round(lacher)))
	g.erfolge.gib("vorhang", true)
	if a >= 85:
		g.erfolge.gib("vorhang_technik", true)
	if l >= 85:
		g.erfolge.gib("vorhang_witz", true)
	if pk.has("_filch"):
		g.erfolge.gib("vorhang_filch", true)
	var pd: Dictionary = g._progress()
	var best := maxi(p, int(pd.get("vorhang", 0)))
	pd["vorhang"] = best
	g._store_progress(pd)
	Tagesheft.melden(g, "vorhang", p)
	if g.dev_mode != "":
		print("DEV: Vorhang %d Punkte, Applaus %.0f, Lacher %.0f, Stichwörter %d von %d, %.0f s" % [p, applaus, lacher, treffer, n_stich, uhr])
	var kritik: String = ("„Eine Sternstunde der Bühnentechnik. Schade um das Stück.“" if a >= l else "„Die beste Komödie seit zweihundert Jahren. War es eine Komödie?“") if p >= 70 else ("„Es gab einen Vorhang. Meistens.“" if p >= 35 else "„Der Baum war gut.“")
	var info := "Applaus: [b]%d[/b]   Lacher: [b]%d[/b]   (es zählt das Bessere)\nStichwörter getroffen: [b]%d von %d[/b]\n\nTagesprophet: [i]%s[/i]\nBeste Vorstellung bisher: %d von 100" % [a, l, treffer, n_stich, kritik, best]
	ui.fade(0.0, 0.3)
	var c: int = await g.choose("Vorhang auf!: %d von 100" % p, ["Zugabe! (noch mal)", "Hauptmenü"], info, false)
	g.control_lock = true
	if c == 1:
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
	await ui.fade(1.0, 0.3)
	_rolle.clear()
	_seil = null
	_weck = null
	goyle_zu = ""
	_bild_gross.visible = false
	_raeumen()
