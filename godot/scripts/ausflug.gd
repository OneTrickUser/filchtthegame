# „Betriebsausflug“ (Bonusgeschichte, Mai 1992): Das Kollegium wollte ans Meer. Filch hat die Stimmzettel ausgezählt. Es geht ins
# Museum für Reinigung und Hygiene. Acht Lehrer, ein Muggel, KEINE Zauberei.
#   Ablauf: Kasse → Aufsicht (Lehrer beim Unfug erwischen, Norman ablenken) → Wollmäuse (saugen, Kabellänge!) → Staubmutter →
#   Abzählen → Normans Angebot → nachts im Korridor. Schreibt NIE den Spielstand der Geschichte.
class_name Ausflug
extends Silvester

const HALLE := Rect2(120, -30, 26, 18)
const RING := Rect2(125.0, -24.6, 16.0, 8.4)            # hier geht man um das Mittelstück herum
# Station: wo der Lehrer steht, Blickrichtung
const ORTE := {
	"billy": [Vector3(133.0, 0, -19.2), PI], "wasch": [Vector3(121.9, 0, -18.75), -PI / 2], "klo": [Vector3(123.4, 0, -26.9), PI],
	"schalter": [Vector3(128.4, 0, -28.0), PI], "mangel": [Vector3(132.7, 0, -27.7), PI], "staub": [Vector3(139.0, 0, -28.2), PI],
	"trockner": [Vector3(145.0, 0, -25.0), PI / 2], "sauger": [Vector3(143.0, 0, -19.5), PI / 2], "bohner": [Vector3(127.5, 0, -14.6), 0.0],
}
const DECKEN := [Rect2(131.2, -22.2, 3.6, 2.4), Rect2(120.0, -19.95, 0.9, 2.4), Rect2(122.4, -29.7, 2.0, 1.95), Rect2(127.9, -29.6, 1.0, 0.6), Rect2(131.9, -29.5, 3.3, 1.1),
	Rect2(138.5, -29.6, 3.0, 0.75), Rect2(144.0, -20.4, 1.15, 1.8), Rect2(137.5, -14.3, 2.0, 0.8), Rect2(142.5, -13.3, 0.6, 0.6)]
const DOSEN := [[Vector3(120.02, 0.35, -15.0), PI / 2], [Vector3(120.02, 0.35, -24.6), PI / 2], [Vector3(130.4, 0.35, -29.98), 0.0], [Vector3(143.4, 0.35, -29.98), 0.0], [Vector3(145.98, 0.35, -16.6), -PI / 2], [Vector3(131.2, 0.35, -12.02), PI]]
const TONNE := Vector3(142.8, 0, -13.0)
const LEUTE := { "dumbledore": "Professor Dumbledore", "mcgonagall": "Professor McGonagall", "snape": "Professor Snape", "flitwick": "Professor Flitwick", "quirrell": "Professor Quirrell",
	"trelawney": "Professor Trelawney", "hagrid": "Hagrid", "sinistra": "Professor Sinistra" }
# Unfug: wer, wo, was man sieht, Sprüche, Filch, Antwort
const UNFUG := [
	["dumbledore", "schalter", "licht", ["An.", "Aus!", "An. KÖSTLICH.", "Aus. Und wo geht es HIN?"], "Finger weg vom Licht, Herr Direktor!", "Noch EINMAL, Argus. Nur einmal."],
	["dumbledore", "klo", "sitz", ["Ein Thron! Mit SPÜLUNG!", "Man sitzt hier ganz ausgezeichnet.", "Hätte jemand Lektüre?"], "RUNTER da! Das ist ein AUSSTELLUNGSSTÜCK!", "Ich war gerade so weit."],
	["mcgonagall", "wasch", "katze", ["Miau.", "Prrrr. (Es vibriert.)", "Miau. (Schleudergang.)"], "Professor! Runter von der Waschmaschine! Und ZURÜCKVERWANDELN!", "Sie war WARM, Argus."],
	["mcgonagall", "mangel", "glueh", ["Das Laken ist SCHIEF.", "Nur ein ganz kleiner Zauber.", "Fünf Punkte Abzug für diese Mangel."], "Es DARF schief sein! Es ist von 1890!", "Das entschuldigt gar nichts."],
	["snape", "wasch", "dampf", ["Weichspüler. ‚Aprilfrische‘.", "Wer hat das GEBRAUT?", "Stümper. Der Lavendel ist verkocht."], "NICHT TRINKEN, Professor!", "Ich habe nur daran … gerochen. Zweimal."],
	["snape", "staub", "glueh", ["Staub. London. 1348.", "Ein hervorragender Jahrgang.", "Niemand vermisst ein Gramm."], "Taschen LEEREN!", "… Fünf Punkte Abzug für das Museum."],
	["flitwick", "billy", "wedel", ["Wingardium … oh, wie sie TANZEN!", "Huiii!", "Und jetzt im Dreivierteltakt!"], "KEINE fliegenden Staubwedel! Hier ist ein MUGGEL!", "Es sah so traurig aus, wie sie da lagen."],
	["flitwick", "bohner", "kreis", ["HUIIIIII!", "Wo ist die BREMSE?!", "Schneller als jeder Besen!"], "ABSTEIGEN! Sofort ABSTEIGEN!", "Einmal noch! Bitte! Ich bin nur eins zehn!"],
	["quirrell", "trockner", "wind", ["D-d-der T-T-Turban ist n-nass …", "(HEISS. HEISSER. JA. DA HINTEN.)", "W-w-wer hat das g-gesagt?!"], "Turban AB oder Hände trocknen! Eins von beiden!", "B-b-bloß nicht AB!"],
	["quirrell", "sauger", "huepf", ["Es s-s-saugt …", "(TÖTE DEN STAUB!)", "J-ja, M-Meister. Ich m-mein: ja, M-Museum."], "Mit WEM reden Sie da?!", "M-mit dem S-Staubsauger! Nur m-mit dem S-Staubsauger!"],
	["trelawney", "staub", "glueh", ["Ich sehe … ich SEHE …", "FUSSELN! Überall FUSSELN!", "Das Glas ist umwölkt!"], "Das ist nicht umwölkt, das ist STAUB!", "Ich habe es VORAUSGESAGT!"],
	["trelawney", "klo", "dampf", ["Im Wasser … die ANDERE Seite!", "Eine Stimme aus der TIEFE!", "Sie sagt: ‚Gluck.‘"], "Kopf aus dem KLO!", "Es wollte mir gerade etwas sagen."],
	["hagrid", "sauger", "huepf", ["Och, der is ja HUNGRIG!", "Der hat’n Rüssel! Schau, der Rüssel!", "Ich nenn ihn Norbert den Zweiten."], "NICHT füttern! Das ist ein GERÄT!", "Der hat mich aber angeguckt."],
	["hagrid", "billy", "dampf", ["Komm, mein Großer. Felsenkeks?", "Er SCHLUCKT ihn! Guter Junge!", "Der hat Räder, der Arme."], "Hagrid! Der Keks muss da RAUS!", "Is schon weg. Der hat geschmatzt."],
	["sinistra", "schalter", "licht", ["Die Sterne gehen AUS!", "Und wieder AN! Eine Sensation!", "Ich muss das KARTIEREN!"], "Das sind LAMPEN, Professor!", "Das sagen Sie bei jedem neuen Stern."],
	["sinistra", "bohner", "kreis", ["Eine Umlaufbahn! Eine ECHTE Umlaufbahn!", "Ich bin JUPITER!", "Mir ist ein wenig schlecht!"], "Runter von der BOHNERMASCHINE!", "Nur noch ein Jahr, Argus! Ein Jupiterjahr!"],
]
const WO := { "dumbledore": "Er sitzt auf dem Klothron und liest den Rettungsplan.", "mcgonagall": "Sie schläft zusammengerollt auf der Waschmaschine. Als Katze.", "snape": "Er steht im Lager und füllt Weichspüler ab.", "flitwick": "Er sitzt IN der Waschmaschine und winkt.",
	"quirrell": "Er steht im Klo und streitet sich mit seinem Hinterkopf.", "trelawney": "Sie hält eine Séance mit dem Heizkörper.", "hagrid": "Er sitzt hinter Puffing Billy und singt ihm vor.", "sinistra": "Sie liegt unter der Neonröhre und zählt." }
# Norman fragt, die ERSTE Antwort stimmt (gemischt angezeigt)
const FACH := [
	["Kaugummi auf Steinboden. Was tun Sie?", ["Kalt machen. Eis drauf, dann der Spachtel.", "Anzünden.", "Einen Teppich drüber."]],
	["Wie trocknet man einen Mopp?", ["Kopfüber. IMMER kopfüber.", "Im Eimer stehen lassen.", "Gar nicht. Der trocknet mich."]],
	["Erst wischen oder erst fegen?", ["Erst fegen. Wer erst wischt, macht Brei.", "Erst wischen, dann beten.", "Weder noch. Erst ermahnen."]],
	["Rotwein auf dem Teppich!", ["Salz drauf. Sofort. Und nie reiben.", "Noch mehr Rotwein. Dann ist er wenigstens gleichmäßig.", "Teppich umdrehen."]],
	["Wann wechselt man das Wischwasser?", ["Wenn man den Eimerboden nicht mehr sieht.", "Weihnachten.", "Das WECHSELT man?"]],
	["Fenster putzen. Bei welchem Wetter?", ["Bedeckt. Sonne macht Streifen.", "Sturm. Dann putzen sie sich selbst.", "Mittags, in der prallen Sonne."]],
	["Angelaufenes Silber?", ["Natron, heißes Wasser, weicher Lappen.", "Schwarz lackieren.", "Dem Grafen zurückgeben."]],
	["Und der schlimmste Feind von allen?", ["Glitzer.", "Staub.", "Der Tod."]],
]

var norman: Npc
var lichter: Array = []
var verdacht := 0.0
var patzer := 0                   # Norman hat etwas gemerkt
var richtig := 0
var gefragt := 0
var erwischt := 0
var gesamt := 0
var blind := 0.0                  # so lange schreibt Norman mit
var frage := -1
var auto := false
var fehler := 0.0                 # Test: so oft daneben
var L := {}                       # Lehrer: { n, u (Unfug-Index), aktiv, t, ort, fx }
var _hud: Control
var _b1: ProgressBar
var _l1: Label
var _l2: Label
var _panel: PanelContainer
var _n_warten := 0.0
var _n_ort := "billy"
var _n_warn := 0.0
var _taste_alt := false
var kater: Node3D
var _kater_an: CatHD
var kater_da := false
var am_ende := false
var wohin := 0                    # Entscheidung am Ende

func run(_start := 0) -> void:
	castle = g.castle
	annex = Annex.new()
	g.lnode(annex)
	annex.build(g)
	annex.castle_door_meshes()
	_halle_bauen()
	g.ui.set_bonus("urlaub")
	var po := [["norman", "res://models/m_norman.glb", 0.09, 0.24]]
	for k in LEUTE:
		po.append([k, "res://models/g_%s.glb" % k, 0.09, 0.26 if k != "hagrid" else 0.36])
	await g.make_portraits(po)
	while true:
		await _tag()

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

# ---------------------------------------------------------------- Das Museum
func _schrift(t: String, p: Vector3, yaw: float, gr: float, col: Color, breit := 0.0, font := "Caladea-Bold.ttf") -> Label3D:
	var l := Label3D.new()
	l.text = t
	l.font = load("res://fonts/" + font)
	l.font_size = 96
	l.pixel_size = gr / 96.0
	l.outline_size = 0
	l.shaded = true
	l.modulate = col
	if breit > 0.0:
		l.width = breit / l.pixel_size
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	annex.add_child(l)
	l.position = _w(p)
	l.rotation.y = yaw
	return l

func _platte(p: Vector3, yaw: float, w: float, h: float, farbe: Color) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = HdMat.box(Vector3(w, h, 0.03), 0.008)
	mi.material_override = HdMat.surf("plaster", farbe, { "grime": 0.0, "rough_mul": 0.6 })
	annex.add_child(mi)
	mi.position = _w(p)
	mi.rotation.y = yaw

# Glasflügeltür von 1974: weißer Rahmen, Drahtglas, Stoßgriffe, grünes Schild
func _eingang(p: Vector3) -> void:
	var teil := func(m: Vector3, gr: Vector3, mat: Material) -> void:
		var mi := MeshInstance3D.new()
		mi.mesh = HdMat.box(gr, minf(0.008, minf(gr.x, gr.z) * 0.3))
		mi.material_override = mat
		annex.add_child(mi)
		mi.position = _w(p + m)
	var weiss := HdProps.material("Lack_Creme")
	var glas := HdMat.surf("plaster", Color(0.50, 0.62, 0.66), { "grime": 0.0, "rough_mul": 0.18 })
	for x in [-1.0, 1.0]:
		teil.call(Vector3(x * 0.99, 1.17, -0.05), Vector3(0.12, 2.34, 0.12), weiss)
		teil.call(Vector3(x * 0.47, 1.12, -0.03), Vector3(0.90, 2.20, 0.03), glas)
		for y in [0.13, 1.02, 2.18]:
			teil.call(Vector3(x * 0.47, y, -0.06), Vector3(0.90, 0.22 if y < 0.5 else 0.10, 0.05), weiss)
		for xx in [0.055, 0.885]:
			teil.call(Vector3(x * xx, 1.12, -0.06), Vector3(0.09, 2.20, 0.05), weiss)
		teil.call(Vector3(x * 0.055, 1.12, -0.13), Vector3(0.03, 0.42, 0.03), HdProps.material("Chrom_Matt"))
	teil.call(Vector3(0, 2.38, -0.05), Vector3(2.10, 0.12, 0.12), weiss)
	teil.call(Vector3(0, 2.62, -0.05), Vector3(0.80, 0.24, 0.06), HdProps.material("Lack_Mint"))
	_schrift("AUSGANG", p + Vector3(0, 2.62, -0.085), PI, 0.15, Color(0.95, 0.97, 0.92))

func _halle_bauen() -> void:
	var a := annex
	a.shell("museum", HdMat.surf("tile", Color(0.56, 0.58, 0.52), { "scale": 0.8, "rough_mul": 0.5 }), HdMat.surf("plaster", Color(0.62, 0.66, 0.58), { "grime": 0.15 }), HdMat.surf("plaster", Color(0.74, 0.74, 0.70), { "grime": 0.1 }))
	a.leisten("museum", HdProps.material("Lack_Creme"), HdProps.material("Lack_Creme"))
	a.raumlicht("museum", Color(0.66, 0.70, 0.68), 1.15, [])
	for x in [124.4, 133.0, 141.6]:
		for z in [-26.0, -16.5]:
			a.pr("Neonlampe", Vector3(x, 4.2, z), 0.0)
			var ol := OmniLight3D.new()
			ol.position = _w(Vector3(x, 3.5, z))
			ol.light_color = Color(0.90, 0.97, 1.0)
			ol.light_energy = 3.0
			ol.omni_range = 9.5
			ol.light_specular = 0.3
			ol.shadow_enabled = x == 133.0
			a.add_child(ol)
			lichter.append(ol)
	for r: Rect2 in DECKEN:
		a.solid(r.position.x, r.end.x, r.position.y, r.end.y, 0.0, 1.1, null)
	_eingang(Vector3(133.0, 0, HALLE.end.y))
	a.pr("Kassentresen", Vector3(138.5, 0, -13.9), PI)
	a.pr("Prospektstaender", Vector3(136.2, 0, -12.7), PI)
	a.pr("Aschentonne", TONNE)
	for x in [122.6, 127.0, 141.5]:
		a.pr("Heizkoerper", Vector3(x, 0, -12.12), PI)
	for d in DOSEN:
		a.pr("Steckdose", d[0], d[1])
	# Mitte: Puffing Billy auf seinem Sockel, Kordel davor
	a.solid(131.2, 134.8, -22.2, -19.8, 0.0, 0.16, HdProps.material("Lack_Creme"))
	a.pr("Puffing_Billy", Vector3(132.8, 0.16, -21.1), 0.0)
	for x in [131.4, 133.0, 134.6]:
		a.pr("Kordelstaender", Vector3(x, 0.16, -19.95), 0.0)
	for z in [-19.5, -18.75, -18.0]:
		a.pr("Waschmaschine", Vector3(120.42, 0, z), PI / 2)
	a.pr("Klothron", Vector3(123.4, 0, -28.75), 0.0)
	a.pr("Lichtschalter", Vector3(128.4, 0, -29.3), 0.0)
	a.pr("Mangel", Vector3(132.6, 0, -29.0), 0.0)
	a.pr("Waschzuber", Vector3(134.6, 0, -28.9), 0.4)
	for x in [139.0, 141.0]:
		a.pr("Vitrine", Vector3(x, 0, -29.25), 0.0)
		a.pr("Vitrine_Glas", Vector3(x, 0, -29.25), 0.0)
	var jahre := ["1066", "1348", "1666", "1789", "1914"]
	for i in 5:
		a.pr("Staubglas", Vector3(138.66 + i * 0.17, 0.89, -29.25 + 0.06 * (i % 2)), 0.3 * i)
	for i in 3:
		a.pr("Seifenstueck", Vector3(140.7 + i * 0.3, 0.90, -29.2), 0.5 * i)
	a.pr("Haendetrockner", Vector3(145.98, 1.25, -25.0), -PI / 2)
	a.pr("Podest_Breit", Vector3(144.6, 0, -19.5), -PI / 2)
	a.pr("Kugelsauger", Vector3(144.5, 0.19, -18.95), -1.2)
	a.pr("Schildstaender", Vector3(143.7, 0, -21.0), -PI / 2)
	a.pr("Schildstaender", Vector3(122.3, 0, -20.4), PI / 2)
	a.pr("Schildstaender", Vector3(125.0, 0, -27.7), 0.0)
	a.pr("Schildstaender", Vector3(130.6, 0, -19.5), 0.0)
	a.pr("Kabelrolle", Vector3(120.6, 0, -16.4), 0.7)
	# Schriften
	_platte(Vector3(133.0, 3.25, HALLE.position.y + 0.03), 0.0, 9.6, 0.86, Color(0.09, 0.20, 0.24))
	_schrift("MUSEUM FÜR REINIGUNG UND HYGIENE", Vector3(133.0, 3.34, HALLE.position.y + 0.06), 0.0, 0.42, Color(0.92, 0.88, 0.74))
	_schrift("„Sauber seit 1887“", Vector3(133.0, 2.99, HALLE.position.y + 0.06), 0.0, 0.22, Color(0.92, 0.88, 0.74), 0.0, "Caveat-Bold.woff")
	for e in [["Das Porzellan-Zeitalter", Vector3(123.4, 2.95, -29.94), 0.0], ["BITTE BERÜHREN!", Vector3(128.4, 2.05, -29.94), 0.0], ["Staub aus elf Jahrhunderten", Vector3(140.0, 2.0, -29.94), 0.0],
			["Ein Traum in Weiß: 1978", Vector3(120.06, 2.0, -18.75), PI / 2], ["Die Sauger", Vector3(145.94, 2.1, -19.5), -PI / 2], ["Heiße Luft", Vector3(145.94, 2.0, -25.0), -PI / 2], ["Mangel an Mangel", Vector3(133.4, 2.2, -29.94), 0.0]]:
		_platte(e[1] - Vector3(sin(e[2]), 0, cos(e[2])) * 0.02, e[2], 0.15 * String(e[0]).length() * 0.62 + 0.4, 0.34, Color(0.84, 0.80, 0.68))
		_schrift(e[0], e[1] + Vector3(sin(e[2]), 0, cos(e[2])) * 0.01, e[2], 0.19, Color(0.16, 0.12, 0.08))
	_platte(Vector3(HALLE.position.x + 0.03, 1.85, -25.6), PI / 2, 1.5, 1.0, Color(0.86, 0.82, 0.70))
	_schrift("HAUSORDNUNG\n1. Schuhe abtreten.\n2. Schuhe WIRKLICH abtreten.\n3. Danke.", Vector3(HALLE.position.x + 0.055, 1.85, -25.6), PI / 2, 0.15, Color(0.45, 0.08, 0.05))

# ---------------------------------------------------------------- Hilfen: Wege, Leute, Licht
func _rand(p: Vector3) -> float:                # Lage auf dem Rundgang (im Uhrzeigersinn)
	var x := clampf(p.x, RING.position.x, RING.end.x) - RING.position.x
	var z := clampf(p.z, RING.position.y, RING.end.y) - RING.position.y
	var b := RING.size.x
	var h := RING.size.y
	var d := [z, h - z, x, b - x]
	var m: float = d.min()
	if m == d[0]:
		return x
	if m == d[3]:
		return b + z
	if m == d[1]:
		return b + h + (b - x)
	return 2.0 * b + h + (h - z)

func _punkt(s: float, y: float) -> Vector3:
	var b := RING.size.x
	var h := RING.size.y
	s = fposmod(s, 2.0 * (b + h))
	var o := Vector3(RING.position.x, y, RING.position.y)
	if s < b:
		return o + Vector3(s, 0, 0)
	if s < b + h:
		return o + Vector3(b, 0, s - b)
	if s < 2.0 * b + h:
		return o + Vector3(b - (s - b - h), 0, h)
	return o + Vector3(0, 0, h - (s - 2.0 * b - h))

func _route(von: Vector3, nach: Vector3) -> Array:
	if von.distance_to(nach) < 3.2:
		return [nach]
	var um := 2.0 * (RING.size.x + RING.size.y)
	var a := _rand(von)
	var b := _rand(nach)
	var d := fposmod(b - a, um)
	var vor := d <= um / 2.0
	if not vor:
		d = um - d
	var pts := [_punkt(a, von.y)]
	var ecken := [0.0, RING.size.x, RING.size.x + RING.size.y, 2.0 * RING.size.x + RING.size.y]
	var l: Array = []
	for e in ecken:
		var q := fposmod((e - a) if vor else (a - e), um)
		if q > 0.05 and q < d - 0.05:
			l.append([q, e])
	l.sort_custom(func(m, n): return m[0] < n[0])
	for e in l:
		pts.append(_punkt(e[1], von.y))
	pts.append(_punkt(b, von.y))
	pts.append(nach)
	return pts

func _mensch(key: String, datei: String, p: Vector3, yaw: float, nm: String) -> Npc:
	var n := _wer(key, datei, _w(p), yaw, nm)
	n.ground = Callable()
	n.geist = true
	n.set_solid(false)
	return n

func _licht(v: bool) -> void:
	for l in lichter:
		(l as OmniLight3D).light_energy = 3.0 if v else 0.12

func _lehrer_da() -> void:
	var i := 0
	for k in LEUTE:
		var n := _mensch(k, "g_" + k, Vector3(130.2 + (i % 4) * 1.55, 0, -15.2 + (i / 4) * -1.15), 0.0, LEUTE[k])
		n.rig.idle_type = ["look", "listen", "talk", "arms"][i % 4]
		L[k] = { "n": n, "u": -1, "aktiv": false, "t": 0.0, "ort": "", "fx": null, "spr": 0 }
		i += 1

# ---------------------------------------------------------------- Der Tag
func _tag() -> void:
	verdacht = 0.0
	patzer = 0
	richtig = 0
	gefragt = 0
	erwischt = 0
	gesamt = 0
	blind = 0.0
	kater_da = false
	wohin = 0
	pk = {}
	L = {}
	_raeumen()
	_licht(true)
	g._set_sky("day")
	g.dark_level = false
	g.control_lock = true
	g.filch.no_jump = true
	g.filch.set_lantern_mode(2)
	g.cat.frozen = true
	g.place_actor(g.filch, _w(Vector3(133.0, 0.05, -13.6)), PI)
	g.place_actor(g.cat, _w(Vector3(132.1, 0.02, -13.4)), PI)
	_ding(HdProps.make("Sturmvogel", Vector3.ZERO, -1.9), _w(Vector3(144.6, 0.19, -19.95)))
	_ding(HdProps.make("Bohnermaschine", Vector3.ZERO, 0.7), _w(ORTE.bohner[0]))
	kater = _katzenbau(Color(0.10, 0.10, 0.11), Color(0.05, 0.05, 0.055), Color(0.55, 0.55, 0.56), 0.1)
	_ding(kater, _w(Vector3(137.75, 1.135, -13.85)))
	kater.rotation.y = PI + 0.5
	_kater_an = CatHD.new(kater)
	_kater_an.animate(0.0, 0.1, 0.0)
	_lehrer_da()
	norman = _mensch("norman", "m_norman", Vector3(138.4, 0, -13.1), PI, "Norman Feudel")
	norman.rig.idle_type = "listen"
	if nur == "" or "0" in nur:
		await _ankunft()
	if nur == "" or "1" in nur:
		await _aufsicht()
	if nur == "" or "2" in nur:
		await _wollmaeuse()
	if nur == "" or "3" in nur:
		await _abzaehlen()
	if nur == "" or "4" in nur:
		await _angebot()
		await _heim()
	await _ende()

func _katzenbau(a: Color, b: Color, hell: Color, streif: float) -> Node3D:
	var m := Krummbein.bauen()
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(i)
			while mat is ShaderMaterial and mat.shader.resource_path.ends_with("fur.gdshader"):
				mat.set_shader_parameter("col_a", a)
				mat.set_shader_parameter("col_b", b)
				mat.set_shader_parameter("col_light", hell)
				mat.set_shader_parameter("streifen", streif)
				mat = mat.next_pass
	return m

# ---------------------------------------------------------------- Kasse
func _ankunft() -> void:
	var ui: GameUI = g.ui
	await ui.show_card("Betriebsausflug", "Luton, Mai 1992", "Das Kollegium wollte ans Meer.", 3.0 if not schnell else 0.1)
	await ui.show_card("Abstimmung", "47 Stimmen für das Museum", "Das Kollegium hat 14 Mitglieder. Filch hat ausgezählt.", 3.2 if not schnell else 0.1)
	g.cine_begin()
	for k in L:
		(L[k].n as Npc).yaw = 0.0
	g.cine_shot(_w(Vector3(127.6, 1.9, -12.9)), _w(Vector3(133.0, 1.1, -15.6)), 58.0)
	await ui.fade(0.0, 0.6)
	var fl := _ding(HdProps.make("Faehnchen", Vector3.ZERO), _w(Vector3(133.32, 1.28, -13.75)))
	fl.rotation.z = -0.15
	await _sag([["filch", "So! Alle Mann stehen bleiben! Wer das FÄHNCHEN nicht mehr sieht, ist VERLOREN GEGANGEN! Verstanden?"], ["dumbledore", "Ein ganz entzückendes Fähnchen, Argus."], ["snape", "Man sagte uns: ‚Brighton‘."],
		["filch", "Man sagte: SAUBER und an der LUFT! Hier gibt es einen Händetrockner!"]])
	g.cine_shot(_w(Vector3(134.6, 1.7, -13.2)), _w(Vector3(132.4, 1.2, -15.8)), 44.0)
	await _sag([["mcgonagall", "Und die Regeln, Mr. Filch?"], ["filch", "Drinnen ist ein MUGGEL. Also: Keine Zauberstäbe. Keine Verwandlungen. Keine Tränke. Und NICHTS ANFASSEN!"], ["hagrid", "Und wenn’s einen anguckt?"], ["filch", "DANN GUCKT MAN WEG!"], ["quirrell", "D-d-der Turban bleibt a-aber …"], ["filch", "Mützen dürfen."]])
	g.cine_shot(_w(Vector3(139.75, 1.68, -15.5)), _w(Vector3(138.3, 1.32, -13.1)), 40.0)
	norman.rig.idle_type = "talk"
	await _sag([["norman", "Besucher! Echte BESUCHER! Und gleich neun! Norman Feudel mein Name, ich bin hier Direktor, Kassierer und Putzkraft."], ["norman", "Schöne Kostüme! Theatergruppe?"], ["filch", "… Ja. Schlimmes Stück. Zehn Akte."], ["norman", "Ein Pfund pro Erwachsener. Kinder die Hälfte."]])
	g.cine_shot(_w(Vector3(135.4, 1.45, -12.9)), _w(Vector3(137.9, 1.2, -13.4)), 40.0)
	var c: int = await g.choose("Professor Flitwick ist eins zehn groß.", ["„Acht Erwachsene und ein … Kind.“", "„Neun Erwachsene.“ (Er guckt schon so.)", "„Der da? Der ist HANDGEPÄCK.“"], "Filch hat genau 8,50 Pfund dabei.", false)
	g.control_lock = true
	match c:
		0: await _sag([["norman", "Na, Kleiner? Willst du einen Lutscher?"], ["flitwick", "Ich bin Duellmeister und dreiundsechzig Jahre alt!"], ["norman", "Fantasie haben die in dem Alter! Hier, Himbeere."], ["flitwick", "… Himbeere?"]])
		1: await _sag([["norman", "Neun Pfund, bitte. Ach was, acht fünfzig. Sie haben ehrliche Hände. PUTZHÄNDE."], ["filch", "… Das hat noch nie jemand gesagt."], ["flitwick", "Danke, Argus."]])
		_: await _sag([["flitwick", "WIE bitte?!"], ["norman", "Garderobe ist umsonst."], ["erzaehler", "Professor Flitwick hing eine Viertelstunde lang an einem Haken. Er hat es allen erzählt. Jahrelang."]])
	g.cine_shot(_w(Vector3(136.3, 1.7, -14.7)), _w(Vector3(137.75, 1.25, -13.9)), 30.0)
	await _sag([["norman", "Und das da ist Mr. Morris. Der macht die Mäuse."], ["norris", "…!"], ["filch", "(Mrs. Norris? Du bist ja ganz ROT unterm Fell.)"]])
	fl.queue_free()
	await ui.fade(1.0, 0.4)
	g.cine_end()

# ---------------------------------------------------------------- Aufsicht: acht Lehrer, ein Muggel
func _hud_an(balken: String, farbe: Color) -> void:
	_hud_weg()
	var ui: GameUI = g.ui
	_hud = Control.new()
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.full.add_child(_hud)
	var kopf := PanelContainer.new()
	kopf.add_theme_stylebox_override("panel", ui.dark(0.78))
	kopf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(kopf, Control.PRESET_CENTER_TOP, -240, 18, 240, 100)
	_hud.add_child(kopf)
	var v := VBoxContainer.new()
	kopf.add_child(v)
	var h := HBoxContainer.new()
	v.add_child(h)
	_l1 = ui.lbl(20, farbe.lightened(0.35), ui.font_b)
	_l1.text = balken
	_l1.custom_minimum_size.x = 160
	h.add_child(_l1)
	_b1 = ProgressBar.new()
	ui.balken(_b1, farbe)
	_b1.custom_minimum_size = Vector2(290, 16)
	_b1.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(_b1)
	_l2 = ui.lbl(19, Color(0.94, 0.88, 0.72), ui.font_i)
	_l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_l2)

func _hud_weg() -> void:
	if _hud and is_instance_valid(_hud):
		_hud.queue_free()
	_hud = null
	_panel = null

func _aufsicht() -> void:
	var ui: GameUI = g.ui
	g.place_actor(g.filch, _w(Vector3(133.0, 0.05, -14.4)), PI)
	g.place_actor(g.cat, _w(Vector3(134.0, 0.02, -13.4)), PI)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	var frei := ["billy", "wasch", "klo", "schalter", "mangel", "staub", "trockner", "sauger"]
	var i := 0
	for k in L:
		_stell(L[k], frei[i])
		i += 1
	norman.global_position = _w(ORTE.billy[0] + Vector3(-1.3, 0, 1.6))
	_n_warten = 2.0
	ui.show_hud(true)
	_hud_an("Muggel-Verdacht", Color(0.90, 0.35, 0.20))
	_tafel("[b]Aufsicht[/b]\nErwische jeden Lehrer beim Unfug, bevor Norman es sieht. Sprich mit Norman, dann guckt er weg.")
	ui.toast("%s: ermahnen oder mit Norman reden   ·   %s: Trillerpfeife (hört leider auch Norman)" % [taste("interact"), taste("jump")], 7.0)
	await ui.fade(0.0, 0.5)
	g.control_lock = false
	for k in L:
		var e: Dictionary = L[k]
		_it({ "pos": func(): return (e.n as Npc).global_position + Vector3.UP * 0.4, "r": 1.9, "immer": true, "rang": -0.6, "label": "%s ermahnen" % LEUTE[k], "cond": func(): return e.aktiv, "on_done": func(): _ermahnt(k, true) })
	_it({ "pos": func(): return norman.global_position + Vector3.UP * 0.4, "r": 2.0, "immer": true, "label": "Mit Norman fachsimpeln", "cond": func(): return frage < 0 and blind <= 0.0 and gefragt < FACH.size(), "on_done": func(): _fachfrage() })
	_it({ "pos": _w(Vector3(137.75, 0.6, -14.6)), "r": 1.3, "immer": true, "extra": true, "label": "Mrs. Norris vorstellen", "cond": func(): return not kater_da, "on_done": _verkuppeln })
	_it({ "pos": _w(Vector3(128.4, 0.6, -28.2)), "r": 1.2, "immer": true, "extra": true, "rang": 0.6, "label": "Selber mal drücken", "cond": func(): return L.dumbledore.ort != "schalter" and L.sinistra.ort != "schalter", "on_done": _selber })
	var dauer := 125.0
	var naechst := 1.5
	var pfiff := 0.0
	uhr = 0.0
	while uhr < dauer:
		var dt := await _bild()
		if dt <= 0.0:
			continue
		naechst -= dt
		pfiff -= dt
		if naechst <= 0.0 and uhr < dauer - 14.0:
			naechst = lerpf(8.5, 5.0, uhr / dauer) * g.schwer(1.3, 0.85)
			_neuer_unfug()
		for k in L:
			_lehrer_zeit(k, dt)
		_norman_zeit(dt)
		_frage_zeit(dt)
		if kater and is_instance_valid(kater):
			_kater_an.animate(0.0, dt, 0.0)
		var sp: bool = Input.is_action_pressed("jump")
		if (sp and not _taste_alt and pfiff <= 0.0) or (auto and pfiff <= 0.0 and _aktive() >= 3):
			pfiff = 14.0
			_pfeifen()
		_taste_alt = sp
		if auto:
			_auto_aufsicht(dt)
		verdacht = maxf(0.0, verdacht - dt * 0.5)
		if verdacht >= 100.0:
			await _aufgeflogen()
		_b1.value = verdacht
		_l2.text = "Noch %d s   ·   Fachwissen %d/5   ·   %s" % [int(dauer - uhr), mini(richtig, 5), "Pfeife bereit" if pfiff <= 0.0 else "Pfeife %d s" % int(pfiff + 1)]
	for k in L:
		if L[k].aktiv:
			_ermahnt(k, false)
		_weg_mk(k)
	_frage_weg()
	for x in its.duplicate():
		_weg(x)
	_licht(true)
	_hud_weg()
	pk["Aufsicht"] = clampi(int(round(40.0 * erwischt / maxf(1.0, gesamt))) - patzer * 6, 0, 40)
	pk["Fachwissen"] = mini(richtig, 5) * 4
	if richtig >= 6:
		g.erfolge.gib("ausflug_fach", true)
	g.control_lock = true
	await ui.fade(1.0, 0.4)

func _aktive() -> int:
	var n := 0
	for k in L:
		if L[k].aktiv:
			n += 1
	return n

func _stell(e: Dictionary, ort: String) -> void:
	var n: Npc = e.n
	e.ort = ort
	n.path = []
	n.global_position = _w(ORTE[ort][0])
	n.yaw = ORTE[ort][1]
	n.base_yaw = n.yaw

func _neuer_unfug() -> void:
	var l: Array = []
	for j in UNFUG.size():
		var u: Array = UNFUG[j]
		var e: Dictionary = L[u[0]]
		if e.u >= 0:
			continue
		var belegt := false
		for k in L:
			if k != u[0] and L[k].ort == u[1] and L[k].u >= 0:
				belegt = true
		if not belegt and not e.get("letzter", -1) == j:
			l.append(j)
	if l.is_empty():
		return
	var j: int = l[randi() % l.size()]
	var e: Dictionary = L[UNFUG[j][0]]
	e.u = j
	e.letzter = j
	e.aktiv = false
	e.t = 0.0
	e.ort = UNFUG[j][1]
	var ziel := _w(ORTE[e.ort][0])
	(e.n as Npc).base_yaw = ORTE[e.ort][1]
	(e.n as Npc).go(_route(e.n.global_position, ziel), 2.0)

func _lehrer_zeit(k: String, dt: float) -> void:
	var e: Dictionary = L[k]
	if e.u < 0:
		return
	var n: Npc = e.n
	var u: Array = UNFUG[e.u]
	var ort: Array = ORTE[u[1]]
	if not e.aktiv:
		e.t += dt
		if (n.arrived() and n.global_position.distance_to(_w(ort[0])) < 0.5) or e.t > 22.0:
			n.path = []
			n.global_position = _w(ort[0])
			n.yaw = ort[1]
			e.aktiv = true
			e.t = 0.0
			e.spr = 0
			gesamt += 1
			_fx_an(k)
			_marke("u_" + k, func(): return n.global_position, n.head_h + 0.75)
		return
	e.t += dt
	if e.t > e.spr * 3.4:
		n.say_bubble(u[3][e.spr % u[3].size()], 2.8)
		e.spr += 1
	_fx(k, dt)
	if norman and blind <= 0.0 and frage < 0:
		var d: Vector3 = n.global_position - norman.global_position
		d.y = 0
		if d.length() < 7.5 and (d.length() < 1.2 or Vector3(sin(norman.yaw), 0, cos(norman.yaw)).dot(d.normalized()) > 0.45):
			verdacht += dt * 11.0 * g.schwer(0.75, 1.3)
			if uhr - _n_warn > 4.0:
				_n_warn = uhr
				norman.say_bubble(["Nanu?", "Hm. Das war 1978 noch nicht so.", "Ist das … normal?", "Hab ich heute schon was getrunken?", "Gehört das zum Stück?"][randi() % 5], 2.2)
	if e.t > 21.0:                      # keiner kam: es wird langweilig, aber Norman hat etwas gehört
		verdacht += 9.0
		_ermahnt(k, false)

func _ermahnt(k: String, durch: bool) -> void:
	var e: Dictionary = L[k]
	if e.u < 0:
		return
	var n: Npc = e.n
	var u: Array = UNFUG[e.u]
	_fx_aus(k)
	_weg_mk(k)
	if durch and e.aktiv:
		erwischt += 1
		var zu: Vector3 = n.global_position - g.filch.global_position
		g.filch.yaw = atan2(zu.x, zu.z)
		g.audio.play("alert", -12.0, 0.8)
		g.ui.subtitle("Filch", u[4], 2.6)
		n.say_bubble(u[5], 3.2)
	e.aktiv = false
	e.u = -1
	e.t = 0.0

func _weg_mk(k: String) -> void:
	_marke_weg("u_" + k)

# ---- was man vom Unfug sieht
func _fx_an(k: String) -> void:
	var e: Dictionary = L[k]
	var n: Npc = e.n
	var u: Array = UNFUG[e.u]
	var ort: Vector3 = _w(ORTE[u[1]][0])
	var o := Node3D.new()
	g.lnode(o)
	o.global_position = ort
	e.fx = o
	n.rig.idle_type = "talk"
	match String(u[2]):
		"sitz":
			n.manual = true
			n.global_position = _w(Vector3(123.4, 0.16, -28.72))
			n.yaw = 0.0
			n.rig.seat_h = 0.52
			n.rig.sit = 1.0
		"katze":
			n.model.visible = false
			var m := _katzenbau(Color(0.36, 0.34, 0.31), Color(0.14, 0.13, 0.12), Color(0.70, 0.68, 0.63), 1.0)
			o.add_child(m)
			m.global_position = _w(Vector3(120.42, 0.86, -18.75))
			m.rotation.y = PI / 2
			CatHD.new(m).animate(0.0, 0.1, 0.0)
			g.audio.play("meow", -4.0, 0.9)
		"dampf", "wind":
			var pt := CPUParticles3D.new()
			pt.amount = 26
			pt.lifetime = 1.7
			var qm := SphereMesh.new()
			qm.radius = 0.07
			qm.height = 0.14
			qm.radial_segments = 8
			qm.rings = 5
			var ma := StandardMaterial3D.new()
			ma.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			ma.vertex_color_use_as_albedo = true
			ma.albedo_color = Color(0.55, 0.85, 0.55, 0.30) if u[2] == "dampf" else Color(0.9, 0.93, 1.0, 0.18)
			ma.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			qm.material = ma
			pt.mesh = qm
			pt.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
			pt.emission_sphere_radius = 0.22
			pt.direction = Vector3.UP
			pt.spread = 25.0
			pt.gravity = Vector3(0, 0.25, 0)
			pt.initial_velocity_min = 0.3
			pt.initial_velocity_max = 0.8
			pt.scale_amount_min = 0.7
			pt.scale_amount_max = 2.0
			o.add_child(pt)
			pt.position = Vector3(sin(ORTE[u[1]][1]) * 0.8, 1.0, cos(ORTE[u[1]][1]) * 0.8)
			g.audio.play("zischen" if u[2] == "dampf" else "wind", -8.0)
		"glueh":
			var ol := OmniLight3D.new()
			ol.light_color = Color(0.55, 0.45, 1.0)
			ol.light_energy = 3.0
			ol.omni_range = 3.5
			o.add_child(ol)
			ol.position = Vector3(0, 1.5, -0.7)
			g.audio.play("ink", -8.0, 1.3)
		"wedel":
			for i in 4:
				var s := HdProps.make("Staubwedel", Vector3.ZERO)
				o.add_child(s)
			g.audio.play("whoosh", -8.0, 1.2)
		"huepf":
			g.audio.play("schlupp", -4.0, 0.8)
		"kreis":
			n.manual = true
			g.audio.play("sauger", -14.0, 0.7)

func _fx(k: String, dt: float) -> void:
	var e: Dictionary = L[k]
	var u: Array = UNFUG[e.u]
	var o: Node3D = e.fx
	var n: Npc = e.n
	match String(u[2]):
		"licht":
			var an := fmod(e.t, 1.5) > 0.75
			if an != bool(e.get("an", true)):
				e.an = an
				_licht(an)
				g.audio.play("schalter", -4.0)
		"wedel":
			for i in o.get_child_count():
				var a: float = e.t * 1.6 + TAU * i / 4.0
				var c: Node3D = o.get_child(i)
				c.position = Vector3(cos(a) * 1.3, 1.9 + 0.35 * sin(e.t * 3.2 + i * 1.6), sin(a) * 1.1)
				c.rotation = Vector3(sin(e.t * 4.0 + i) * 0.5, a, cos(e.t * 3.0 + i) * 0.5)
		"huepf":
			var s: Node3D = dinge[0]
			s.position.y = Y0 + 0.19 + absf(sin(e.t * 7.0)) * 0.22
			s.rotation.z = sin(e.t * 14.0) * 0.12
		"kreis":
			var a: float = e.t * 2.6
			var m: Node3D = dinge[1]
			var p: Vector3 = _w(ORTE.bohner[0]) + Vector3(cos(a), 0, sin(a)) * 1.05
			m.global_position = p
			m.rotation.y = -a
			n.global_position = p + Vector3(0, 0.36, 0)
			n.yaw = -a
			if n.rig:
				n.rig.animate(0.0, dt, e.t)
			if fmod(e.t, 1.9) < dt:
				g.audio.play("sauger", -14.0, 0.7)
		"glueh":
			(o.get_child(0) as OmniLight3D).light_energy = 2.4 + sin(e.t * 9.0) * 1.4
		"sitz":
			n.rig.animate(0.0, dt, e.t)

func _fx_aus(k: String) -> void:
	var e: Dictionary = L[k]
	var u: Array = UNFUG[e.u]
	var n: Npc = e.n
	if e.fx and is_instance_valid(e.fx):
		e.fx.queue_free()
	e.fx = null
	n.rig.idle_type = "look"
	if not e.aktiv:
		return
	match String(u[2]):
		"licht":
			_licht(true)
			e.an = true
		"katze":
			n.model.visible = true
			g.audio.play("whoosh", -8.0, 1.4)
		"sitz", "kreis":
			n.manual = false
			n.rig.sit = 0.0
			n.global_position = _w(ORTE[u[1]][0] + (Vector3(1.6, 0, 0) if u[2] == "kreis" else Vector3.ZERO))
			if u[2] == "kreis":
				(dinge[1] as Node3D).global_position = _w(ORTE.bohner[0])
		"huepf":
			(dinge[0] as Node3D).position.y = Y0 + 0.19
			(dinge[0] as Node3D).rotation.z = 0.0

func _pfeifen() -> void:
	g.audio.play("pfiff", 0.0)
	var n := 0
	for k in L:
		if L[k].aktiv and (L[k].n as Npc).global_position.distance_to(g.filch.global_position) < 9.0:
			_ermahnt(k, false)
			erwischt += 1
			n += 1
			(L[k].n as Npc).say_bubble(["Huch!", "ICH war das nicht!", "Welcher Unfug?", "Man wird ja wohl noch gucken dürfen."][randi() % 4], 2.2)
	verdacht += 8.0
	norman.say_bubble("PFEIFEN! Wie früher beim Militär! … Moment.", 2.4)
	g.ui.toast("TRRRRRILLER! %s" % ("%d ertappt." % n if n > 0 else "Keiner in der Nähe."), 2.0)

func _aufgeflogen() -> void:
	patzer += 1
	verdacht = 45.0
	for k in L:
		if L[k].aktiv:
			_ermahnt(k, false)
	g.control_lock = true
	norman.path = []
	norman.face_point(g.filch.global_position)
	await _sag([["norman", ["Jetzt mal ehrlich. Hier FLIEGT was. Hier LEUCHTET was. Was sind Sie für Leute?!", "Also DAS stand aber nicht im Prospekt!"][patzer % 2]], ["filch", ["… ZIRKUS. Wir sind vom Zirkus. Ich bin der Clown.", "Gasleck. Ganz normales … Gasleck. Atmen Sie mal flach."][patzer % 2]], ["norman", ["Ach SO! Und ich dachte schon, ich werd verrückt!", "Ah. Das erklärt auch meine Tante."][patzer % 2]]])
	g.control_lock = false
	blind = 6.0

# ---- Norman
func _norman_zeit(dt: float) -> void:
	if blind > 0.0:
		blind -= dt
		norman.rig.idle_type = "tap"
		if blind <= 0.0:
			norman.rig.idle_type = "look"
			_n_warten = 0.5
		return
	if frage >= 0:
		norman.path = []
		norman.face_point(g.filch.global_position)
		return
	if not norman.arrived():
		return
	_n_warten -= dt
	if _n_warten <= 0.0:
		_n_warten = 3.2
		var l := ORTE.keys()
		l.erase(_n_ort)
		_n_ort = l[randi() % l.size()]
		var p: Vector3 = ORTE[_n_ort][0]
		var y: float = ORTE[_n_ort][1]
		p -= Vector3(sin(y), 0, cos(y)) * 1.5
		norman.base_yaw = y
		norman.go(_route(norman.global_position, _w(p)), 1.35)

var _reihe: Array = []
var _f_zeit := 0.0

func _fachfrage() -> void:
	if frage >= 0:
		return
	frage = gefragt % FACH.size()
	gefragt += 1
	_f_zeit = 9.0
	_reihe = [0, 1, 2]
	_reihe.shuffle()
	norman.path = []
	norman.face_point(g.filch.global_position)
	norman.say_bubble("Unter Kollegen …", 2.0)
	var ui: GameUI = g.ui
	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", ui.parchment(0.96))
	ui.place(_panel, Control.PRESET_CENTER_BOTTOM, -330, -268, 330, -92)
	_hud.add_child(_panel)
	var v := VBoxContainer.new()
	_panel.add_child(v)
	var t: Label = ui.lbl(23, Color(0.42, 0.10, 0.05), ui.font_b)
	t.text = "Norman: „%s“" % FACH[frage][0]
	v.add_child(t)
	for i in 3:
		var a: Label = ui.lbl(21, Color(0.20, 0.13, 0.07), ui.font_r)
		a.text = "[%d]  %s" % [i + 1, FACH[frage][1][_reihe[i]]]
		v.add_child(a)

func _frage_weg() -> void:
	frage = -1
	if _panel and is_instance_valid(_panel):
		_panel.queue_free()
	_panel = null

func _frage_zeit(dt: float) -> void:
	if frage < 0:
		return
	_f_zeit -= dt
	var w := -1
	for i in 3:
		if Input.is_physical_key_pressed(KEY_1 + i) or Input.is_physical_key_pressed(KEY_KP_1 + i):
			w = i
	if auto and _f_zeit < 6.5:
		w = _reihe.find(0) if randf() > fehler else randi() % 3
	if w >= 0:
		var gut: bool = _reihe[w] == 0
		g.ui.subtitle("Filch", FACH[frage][1][_reihe[w]], 2.4)
		_frage_weg()
		if gut:
			richtig += 1
			blind = 13.0 * g.schwer(1.25, 0.85)
			verdacht = maxf(0.0, verdacht - 14.0)
			g.audio.play("success", -10.0)
			norman.say_bubble(["JA! Moment, das muss ich NOTIEREN!", "Ein PROFI! Wo ist mein Stift?", "Genau SO! Das sag ich meiner Schwester!", "Endlich einer, der es VERSTEHT!"][richtig % 4], 4.0)
			norman.yaw += PI
			norman.base_yaw = norman.yaw
		else:
			verdacht += 10.0
			g.audio.play("fail", -10.0)
			norman.say_bubble("… Ich glaube, ich muss mich kurz setzen.", 2.6)
			_n_warten = 0.2
	elif _f_zeit <= 0.0 or g.filch.global_position.distance_to(norman.global_position) > 4.0:
		_frage_weg()
		verdacht += 4.0
		norman.say_bubble("Hallo? … Na, dann eben nicht.", 2.2)

func _verkuppeln() -> void:
	kater_da = true
	g.place_actor(g.cat, _w(Vector3(138.35, 1.135, -13.85)), -PI / 2 + PI)
	g.cat.yaw = -PI / 2
	g.cat.frozen = true
	kater.rotation.y = PI / 2
	g.audio.play("schnurren", 0.0)
	g.erfolge.gib("ausflug_kater", true)
	g.ui.toast("Mrs. Norris und Mr. Morris sehen sich an. Sehr, sehr lange. Dann putzen sie sich. Gegenseitig.", 4.0)

func _selber() -> void:
	_licht(false)
	g.audio.play("schalter", 0.0)
	await _warte(0.7)
	_licht(true)
	g.audio.play("schalter", 0.0)
	g.ui.subtitle("Filch", ["… Einmal. Nur zum PRÜFEN.", "… Hihi.", "Funktioniert. FUNKTIONIERT, sag ich. Muss man zweimal testen."][randi() % 3], 2.4)

func _auto_aufsicht(dt: float) -> void:
	_a_uhr -= dt
	if _a_uhr > 0.0 or frage >= 0:
		return
	_a_uhr = 1.4 + fehler * 5.0
	var bk := ""
	for k in L:
		if L[k].aktiv and (bk == "" or L[k].t > L[bk].t):
			bk = k
	if bk != "" and randf() > fehler * 0.5:
		g.filch.global_position = (L[bk].n as Npc).global_position + Vector3(0.7, 0.05, 0.7)
		_ermahnt(bk, true)
	elif blind <= 0.0 and gefragt < FACH.size():
		g.filch.global_position = norman.global_position + Vector3(0.9, 0.05, 0.9)
		_fachfrage()
var _a_uhr := 0.0

# ---------------------------------------------------------------- Wollmäuse: ein Staubsauger, 8,5 Meter Kabel
const KABEL := 8.5
const BEUTEL := 12
const MAEUSE := 34
var maeuse: Array = []
var sauger: Node3D
var rohr: Node3D
var kabel: MeshInstance3D
var schlauch: MeshInstance3D
var dose := -1
var beutel := 0
var gefangen := 0
var geleert := 0
var _ton: AudioStreamPlayer
var saugt := false

func _wollmaeuse() -> void:
	var ui: GameUI = g.ui
	maeuse = []
	beutel = 0
	gefangen = 0
	geleert = 0
	dose = -1
	var i := 0
	for k in L:
		var n: Npc = L[k].n
		n.manual = false
		n.model.visible = true
		n.path = []
		n.global_position = _w(Vector3(129.6 + i * 0.95, 0, -13.2 - 0.5 * (i % 2)))
		n.yaw = PI
		n.base_yaw = PI
		L[k].ort = ""
		i += 1
	var hg: Npc = L.hagrid.n
	hg.global_position = _w(Vector3(137.3, 0, -28.4))
	hg.yaw = PI / 2 + 0.4
	norman.path = []
	norman.global_position = _w(Vector3(136.6, 0, -26.6))
	norman.yaw = 1.0
	g.place_actor(g.filch, _w(Vector3(140.6, 0.05, -26.8)), PI + 0.6)
	g.cine_begin()
	g.cine_shot(_w(Vector3(139.3, 1.75, -24.4)), _w(Vector3(138.9, 1.2, -28.6)), 52.0)
	await ui.fade(0.0, 0.5)
	await _sag([["norman", "Und das ist mein ganzer Stolz: Staub aus elf Jahrhunderten. 1066! 1348! Den hat noch nie jemand aufgemacht."], ["hagrid", "Och. Die sin ja EINGESPERRT."], ["filch", "Hagrid. NEIN."], ["hagrid", "Nur kurz lüften!"]])
	g.audio.play("clank", 0.0)
	var bg: Array = []
	for j in 12:
		var m := HdProps.make("Wollmaus", Vector3.ZERO, randf() * TAU)
		_ding(m, _w(Vector3(139.0 + randf_range(-0.4, 0.4), 0.95, -29.0)))
		bg.append(m)
		var tw := m.create_tween()
		var z := _w(Vector3(139.0 + randf_range(-3.0, 3.0), 0.0, randf_range(-27.5, -24.5)))
		tw.tween_interval(j * 0.06)
		tw.tween_property(m, "global_position", m.global_position.lerp(z, 0.5) + Vector3.UP * 1.2, 0.35).set_ease(Tween.EASE_OUT)
		tw.tween_property(m, "global_position", z, 0.35).set_ease(Tween.EASE_IN)
	g.cine_shot(_w(Vector3(139.4, 0.5, -23.4)), _w(Vector3(139.0, 0.7, -28.0)), 58.0)
	await _warte(1.4)
	await _sag([["erzaehler", "Elf Jahrhunderte Staub, und in der Luft hing noch ein Rest von Professor Flitwicks Schwebezauber. Es war eine Frage der Zeit."], ["hagrid", "Schaut mal! Die ham OHREN!"], ["norman", "Mein … mein STAUB. Er … HÜPFT."]])
	g.cine_shot(_w(Vector3(133.2, 1.7, -16.6)), _w(Vector3(133.0, 1.25, -13.4)), 52.0)
	await _sag([["mcgonagall", "Zauberstäbe, Kollegen! Auf drei!"], ["dumbledore", "Nein, Minerva. Hier ist ein Muggel, und es gilt das Geheimhaltungsabkommen. KEINE Zauberei."], ["snape", "Und wer, wenn ich fragen darf, soll das dann WEGMACHEN?"], ["erzaehler", "Acht Köpfe drehten sich langsam zu Filch."]])
	g.place_actor(g.filch, _w(Vector3(143.1, 0.05, -21.3)), 0.75)
	g.cine_shot(_w(Vector3(141.4, 1.5, -18.4)), _w(Vector3(144.2, 0.75, -19.9)), 44.0)
	await _sag([["filch", "… Norman. Funktioniert der hier noch?"], ["norman", "Der Sturmvogel? 1956! Der hat noch nie jemanden im Stich gelassen."], ["filch", "Was braucht der? Einen Zauberspruch?"], ["norman", "Eine Steckdose."]])
	for m in bg:
		m.queue_free()
		dinge.erase(m)
	# aufbauen
	sauger = dinge[0]
	sauger.global_position = _w(Vector3(141.6, 0, -18.6))
	sauger.rotation = Vector3.ZERO
	rohr = _ding(HdProps.make("Saugrohr", Vector3.ZERO), g.filch.global_position)
	kabel = _linie("Gummi")
	schlauch = _linie("Schlauch")
	for j in MAEUSE:
		var m := HdProps.make("Wollmaus", Vector3.ZERO, randf() * TAU, { "scale": randf_range(0.85, 1.5) })
		var p := Vector3(randf_range(121.5, 144.5), 0, randf_range(-27.2, -14.6))
		_ding(m, _w(_frei(p)))
		maeuse.append({ "n": m, "v": Vector3.ZERO, "t": randf() * 0.8, "h": 0.0, "weg": 0.0 })
	_ton = AudioStreamPlayer.new()
	var st: AudioStreamWAV = load("res://audio/sauger.wav").duplicate()
	st.loop_mode = AudioStreamWAV.LOOP_FORWARD
	st.loop_end = int(st.get_length() * st.mix_rate)
	_ton.stream = st
	_ton.bus = "Effekte"
	_ton.volume_db = -14.0
	g.lnode(_ton)
	dinge.append(_ton)
	i = 0
	for d in DOSEN:
		var nr := i
		var y: float = d[1]
		_it({ "pos": _w(d[0] + Vector3(sin(y), 0, cos(y)) * 0.7), "r": 1.5, "immer": true, "rang": -0.5, "label": "Stecker rein", "cond": func(): return dose != nr and sauger.global_position.distance_to(_w(DOSEN[nr][0])) < KABEL, "on_done": func(): _stecken(nr) })
		i += 1
	_it({ "pos": _w(TONNE + Vector3(0, 0.4, 0)), "r": 1.8, "immer": true, "rang": -0.5, "label": "Beutel ausleeren", "cond": func(): return beutel >= 4, "on_done": func(): _leeren() })
	g.filch.no_jump = true
	g.cine_end()
	ui.show_hud(true)
	g.place_actor(g.filch, _w(Vector3(142.2, 0.05, -17.6)), 0.9)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	_hud_an("Beutel", Color(0.45, 0.75, 0.60))
	_tafel("[b]Wollmäuse![/b]\nStecker in eine Steckdose, dann %s HALTEN und saugen. Das Kabel ist kurz: umstecken! Voller Beutel: in die Tonne an der Kasse." % taste("interact"))
	g.control_lock = false
	var dauer: float = 125.0 * g.schwer(1.25, 0.9)
	uhr = 0.0
	while uhr < dauer and gefangen < MAEUSE:
		var dt := await _bild()
		if dt <= 0.0:
			if _ton.playing:
				_ton.stop()
			continue
		if dose < 0:
			_naechste_dose()
		else:
			_marke_weg("dose")
		if beutel >= BEUTEL and not _mk.has("tonne"):
			_marke("tonne", _w(TONNE), 1.6)
		elif beutel < BEUTEL:
			_marke_weg("tonne")
		_saugen(dt)
		_maeuse_zeit(dt)
		_b1.value = 100.0 * beutel / BEUTEL
		_l2.text = "Wollmäuse %d/%d   ·   noch %d s   ·   %s" % [gefangen, MAEUSE, int(dauer - uhr), "KEIN STROM" if dose < 0 else ("Beutel VOLL!" if beutel >= BEUTEL else "läuft")]
	var rest := maxf(0.0, dauer - uhr)
	_marke_weg("dose")
	_marke_weg("tonne")
	for x in its.duplicate():
		_weg(x)
	if gefangen >= MAEUSE:
		g.erfolge.gib("ausflug_staub", true)
	if g.dev_mode != "":
		print("DEV: Ausflug Maeuse %d, geleert %d, Rest %.0f s" % [gefangen, geleert, rest])
	await _staubmutter()
	_ton.stop()
	_hud_weg()
	g.control_lock = true
	await ui.fade(1.0, 0.4)
	for m in maeuse:
		if is_instance_valid(m.n):
			m.n.queue_free()
	maeuse = []
	for q in [rohr, kabel, schlauch, _mutter]:
		if q and is_instance_valid(q):
			q.queue_free()
			dinge.erase(q)

func _linie(mat: String) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = ImmediateMesh.new()
	m.material_override = HdProps.material(mat)
	m.custom_aabb = AABB(Vector3(100, Y0 - 1, -40), Vector3(60, 6, 40))
	_ding(m, Vector3.ZERO)
	return m

func _ziehen(m: MeshInstance3D, pts: Array, r: float) -> void:
	var im: ImmediateMesh = m.mesh
	im.clear_surfaces()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var vor: Array = []
	for i in pts.size():
		var t: Vector3 = ((pts[mini(i + 1, pts.size() - 1)] as Vector3) - (pts[maxi(i - 1, 0)] as Vector3)).normalized()
		var s := t.cross(Vector3.UP)
		s = s.normalized() if s.length() > 0.05 else Vector3.RIGHT
		var u := s.cross(t).normalized()
		var ring: Array = []
		for j in 7:
			var a := TAU * j / 6.0
			ring.append(s * cos(a) + u * sin(a))
		if i > 0:
			for j in 6:
				for q in [[0, j], [1, j], [1, j + 1], [0, j], [1, j + 1], [0, j + 1]]:
					var nn: Vector3 = (ring if q[0] == 1 else vor)[q[1]]
					im.surface_set_normal(nn)
					im.surface_set_uv(Vector2(q[1] / 6.0, i * 0.3 + q[0] * 0.3))
					im.surface_add_vertex((pts[i] if q[0] == 1 else pts[i - 1]) + nn * r)
		vor = ring
	im.surface_end()

func _frei(p: Vector3) -> Vector3:              # aus Ausstellungsstücken herausschieben
	p.x = clampf(p.x, HALLE.position.x + 0.35, HALLE.end.x - 0.35)
	p.z = clampf(p.z, HALLE.position.y + 0.35, HALLE.end.y - 0.35)
	for r0: Rect2 in DECKEN:
		var r := r0.grow(0.22)
		if r.has_point(Vector2(p.x, p.z)):
			var d := [p.x - r.position.x, r.end.x - p.x, p.z - r.position.y, r.end.y - p.z]
			for q in 4:                             # nicht in die Wand schieben
				if (q == 0 and r.position.x < HALLE.position.x + 0.3) or (q == 1 and r.end.x > HALLE.end.x - 0.3) or (q == 2 and r.position.y < HALLE.position.y + 0.3) or (q == 3 and r.end.y > HALLE.end.y - 0.3):
					d[q] = 99.0
			var m: float = d.min()
			match d.find(m):
				0: p.x = r.position.x
				1: p.x = r.end.x
				2: p.z = r.position.y
				3: p.z = r.end.y
	return p

func _naechste_dose() -> void:
	if _mk.has("dose"):
		return
	var b := 0
	for i in DOSEN.size():
		if g.filch.global_position.distance_to(_w(DOSEN[i][0])) < g.filch.global_position.distance_to(_w(DOSEN[b][0])):
			b = i
	_marke("dose", _w(DOSEN[b][0] + Vector3(sin(DOSEN[b][1]), 0, cos(DOSEN[b][1])) * 0.3), 1.3)

func _stecken(nr: int) -> void:
	dose = nr
	_marke_weg("dose")
	g.audio.play("schalter", 0.0, 0.8)
	if _erster_strom:
		_erster_strom = false
		g.ui.subtitle("Filch", "Er BRUMMT! Ganz ohne Zauberstab! Er brummt für MICH!", 3.0)
var _erster_strom := true

func _leeren() -> void:
	beutel = 0
	geleert += 1
	g.audio.play("splat", -6.0, 0.8)
	g.ui.toast(["PLUMPS. Guten Flug.", "Raus mit euch. Alle.", "Tausend Jahre Staub. Dienstag ist Abfuhr."][geleert % 3], 1.8)

func _saugen(dt: float) -> void:
	var f: Actor = g.filch
	var vor := Vector3(sin(f.yaw), 0, cos(f.yaw))
	var rechts := Vector3(vor.z, 0, -vor.x) * -1.0
	var boden := Vector3(f.global_position.x, Y0, f.global_position.z)
	rohr.global_position = boden + vor * 0.34 + rechts * 0.22 + Vector3.UP * 0.785
	rohr.rotation = Vector3(0, f.yaw, 0)
	saugt = dose >= 0 and (Input.is_action_pressed("interact") or auto) and g.current_interact() == null
	if saugt:
		rohr.rotation.y += sin(uhr * 9.0) * 0.10
	# Schlitten kommt hinterher
	var d := boden - sauger.global_position
	d.y = 0
	if d.length() > 1.5:
		var neu := sauger.global_position + d.normalized() * (d.length() - 1.5)
		var q := _frei(neu - Vector3.UP * Y0)
		sauger.global_position = Vector3(q.x, Y0, q.z)
		sauger.rotation.y = lerp_angle(sauger.rotation.y, atan2(d.x, d.z), minf(1.0, dt * 7.0))
	sauger.position.y = Y0 + (absf(sin(uhr * 40.0)) * 0.006 if saugt else 0.0)
	# Schlauch
	var a := sauger.global_transform * Vector3(0, 0.205, 0.40)
	var b := rohr.global_transform * Vector3(0, 0.16, -0.22)
	var m1 := a + sauger.global_basis.z * 0.45 + Vector3.UP * 0.05
	var m2 := b - vor * 0.35 - Vector3.UP * 0.25
	var ps: Array = []
	for i in 15:
		ps.append(a.bezier_interpolate(m1, m2, b, i / 14.0))
	_ziehen(schlauch, ps, 0.026)
	# Kabel
	if dose >= 0:
		var s: Vector3 = _w(DOSEN[dose][0])
		var y: float = DOSEN[dose][1]
		s += Vector3(sin(y), 0, cos(y)) * 0.05
		var e := sauger.global_transform * Vector3(0, 0.18, -0.36)
		var l := s.distance_to(e)
		if l > KABEL:
			dose = -1
			g.audio.play("schlupp", 0.0, 0.6)
			g.ui.toast("PLOPP! Das Kabel war zu kurz. 8,5 Meter. Such dir eine nähere Steckdose.", 2.8)
			kabel.visible = false
		else:
			kabel.visible = true
			var lose := clampf((KABEL - l) / KABEL, 0.0, 1.0)
			var quer := (e - s).cross(Vector3.UP).normalized()
			var kp: Array = [s, s + Vector3(sin(y), -0.4, cos(y)) * 0.14]
			for i in range(1, 22):
				var k := i / 22.0
				var p := s.lerp(e, k)
				p += quer * sin(k * TAU * 1.5) * lose * 1.3 * sin(k * PI)
				p.y = Y0 + maxf(0.012, 0.3 * (1.0 - k * 9.0)) + (0.16 * maxf(0.0, k * 8.0 - 7.0))
				kp.append(p)
			kp.append(e)
			_ziehen(kabel, kp, 0.008)
	else:
		kabel.visible = false
	if saugt and not _ton.playing:
		_ton.play()
	elif not saugt and _ton.playing:
		_ton.stop()
	_ton.pitch_scale = lerpf(_ton.pitch_scale, 1.0 if beutel < BEUTEL else 1.35, minf(1.0, dt * 5.0))
	if auto:
		_auto_saugen(dt)

func _maeuse_zeit(dt: float) -> void:
	var f: Vector3 = g.filch.global_position
	var vor := Vector3(sin(g.filch.yaw), 0, cos(g.filch.yaw))
	var duese: Vector3 = Vector3(f.x, Y0, f.z) + vor * 0.92
	for m in maeuse.duplicate():
		var n: Node3D = m.n
		var zu := duese - n.global_position
		zu.y = 0
		var ab := zu.length()
		var sog := 0.0
		if saugt and beutel < BEUTEL:
			var w := (n.global_position - Vector3(f.x, Y0, f.z))
			w.y = 0
			if w.length() < 3.6 and (ab < 0.8 or vor.dot(w.normalized()) > 0.62):
				sog = 1.0
		if sog > 0.0:
			m.v = (m.v as Vector3).lerp(zu.normalized() * lerpf(6.0, 2.2, clampf(ab / 3.0, 0, 1)), minf(1.0, dt * 6.0))
			n.rotation.y += dt * 12.0
			m.h = move_toward(m.h, 0.05, dt)
			if ab < 0.40:
				maeuse.erase(m)
				dinge.erase(n)
				gefangen += 1
				beutel += 1
				var tw := n.create_tween()
				tw.tween_property(n, "scale", Vector3.ONE * 0.05, 0.12)
				tw.tween_callback(n.queue_free)
				g.audio.play("schlupp", -6.0, randf_range(0.9, 1.3))
				if beutel == BEUTEL:
					g.ui.toast("Beutel VOLL! Zur Tonne an der Kasse!", 2.6)
				continue
		else:
			m.t -= dt
			if m.t <= 0.0:
				m.t = randf_range(0.5, 1.5)
				var r := randf() * TAU
				var flucht := n.global_position - Vector3(f.x, Y0, f.z)
				flucht.y = 0
				m.v = Vector3(sin(r), 0, cos(r)) * randf_range(0.7, 1.6)
				if flucht.length() < 2.6:
					m.v = (flucht.normalized() + (m.v as Vector3) * 0.4) * 2.0
				m.w = 0.42
			m.w = float(m.get("w", 0.0)) - dt
			m.h = maxf(0.0, sin(clampf(1.0 - m.w / 0.42, 0.0, 1.0) * PI)) * 0.22
			if m.w <= 0.0:
				m.v = Vector3.ZERO
			if (m.v as Vector3).length() > 0.1:
				n.rotation.y = lerp_angle(n.rotation.y, atan2(m.v.x, m.v.z), minf(1.0, dt * 14.0))
		var p := _frei(n.global_position + (m.v as Vector3) * dt - Vector3.UP * Y0)
		n.global_position = Vector3(p.x, Y0 + m.h, p.z)

func _auto_saugen(dt: float) -> void:
	_a_uhr -= dt
	if dose < 0:
		if _a_uhr <= 0.0:
			_a_uhr = 0.6 + fehler * 3.0
			var b := 0
			for i in DOSEN.size():
				if g.filch.global_position.distance_to(_w(DOSEN[i][0])) < g.filch.global_position.distance_to(_w(DOSEN[b][0])):
					b = i
			_stecken(b)
			sauger.global_position = _w(_frei(DOSEN[b][0] + Vector3(sin(DOSEN[b][1]), -0.35, cos(DOSEN[b][1])) * 1.5))
		return
	if beutel >= BEUTEL:
		if _a_uhr <= 0.0:
			_a_uhr = 1.0
			_leeren()
		return
	if maeuse.is_empty():
		return
	var ziel: Node3D = maeuse[0].n
	for m in maeuse:
		if (m.n as Node3D).global_position.distance_to(g.filch.global_position) < ziel.global_position.distance_to(g.filch.global_position):
			ziel = m.n
	var d: Vector3 = ziel.global_position - g.filch.global_position
	d.y = 0
	g.filch.yaw = atan2(d.x, d.z) + randf_range(-1, 1) * fehler
	if d.length() > 1.6:
		g.filch.global_position += d.normalized() * dt * 3.0

var _mutter: Node3D
func _staubmutter() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	saugt = false
	_ton.stop()
	g.cine_begin()
	var o := Vector3(133.0, 0, -17.2)
	g.place_actor(g.filch, _w(o + Vector3(0, 0.05, 1.9)), PI)
	sauger.global_position = _w(o + Vector3(1.0, 0, 2.6))
	sauger.rotation.y = PI
	if dose < 0:
		dose = 5
	dose = 5
	_saugen(0.02)
	saugt = false
	_mutter = _ding(HdProps.make("Staubmutter", Vector3.ZERO, 0.0), _w(o + Vector3(0, -1.6, -0.9)))
	g.cine_shot(_w(o + Vector3(2.9, 1.6, 2.6)), _w(o + Vector3(0, 0.75, 0.0)), 50.0)
	g.audio.play("roecheln", 0.0, 0.6)
	var tw: Tween = g.create_tween()
	tw.tween_property(_mutter, "position:y", Y0, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await _warte(1.0)
	await _sag([["erzaehler", "Unter dem Sockel von Puffing Billy kam etwas hervor. Es war sehr alt, sehr weich und trug drei einzelne Socken."], ["hagrid", "Das is die MAMA!"], ["filch", "Die SOCKEN! Da sind die also ALLE!"]])
	ui.letterbox(false, 0.1)
	_hud_an("Zug", Color(0.95, 0.70, 0.25))
	_l2.text = "%s halten: saugen. Wenn sie ausbricht: DAGEGENHALTEN mit %s / %s!" % [taste("interact"), taste("move_l"), taste("move_r")]
	var runden := 0
	var zug := 20.0
	var richt := 0
	var wechsel := 1.2
	var t := 0.0
	while t < 26.0 and zug < 100.0:
		await g.get_tree().process_frame
		if g.state != "play":
			continue
		var dt := minf(g.get_process_delta_time(), 0.05)
		t += dt
		uhr += dt
		wechsel -= dt
		if wechsel <= 0.0:
			richt = [0, -1, 1][randi() % 3] if richt == 0 else 0
			wechsel = randf_range(0.9, 1.7) if richt != 0 else randf_range(0.7, 1.2)
			if richt != 0:
				g.audio.play("seilzug", -8.0, 1.3)
		var halten := Input.is_action_pressed("interact") or auto
		var gegen := 0
		if Input.is_action_pressed("move_l"):
			gegen -= 1
		if Input.is_action_pressed("move_r"):
			gegen += 1
		if auto:
			gegen = -richt if randf() > fehler * 0.6 else richt
		var v := -7.0
		if halten:
			v = 13.0 if richt == 0 and gegen == 0 else (17.0 if richt != 0 and gegen == -richt else (-15.0 if richt != 0 else 5.0))
		zug = clampf(zug + v * dt * g.schwer(1.25, 0.85), 0.0, 100.0)
		saugt = halten
		if halten and not _ton.playing:
			_ton.play()
		elif not halten:
			_ton.stop()
		var k := zug / 100.0
		_mutter.position = _w(o + Vector3(richt * 0.45 * (1.0 - absf(wechsel - 0.5)) + sin(uhr * 31.0) * 0.03, absf(sin(uhr * 6.0)) * 0.05, -0.9 + k * 1.15))
		_mutter.scale = Vector3(lerpf(1.0, 0.55, k), lerpf(1.0, 0.62, k), lerpf(1.0, 1.25, k))
		_mutter.rotation.z = richt * -0.25
		_saugen_nur_bild()
		_b1.value = zug
		_l1.text = "Zug" if richt == 0 else ("◀  sie zieht LINKS" if richt < 0 else "sie zieht RECHTS  ▶")
	runden = 3 if zug >= 100.0 else int(zug / 34.0)
	_ton.stop()
	saugt = false
	if zug >= 100.0:
		g.audio.play("schlupp", 4.0, 0.45)
		var t2: Tween = g.create_tween()
		t2.tween_property(_mutter, "position", _w(o + Vector3(0, 0.05, 0.95)), 0.25)
		t2.parallel().tween_property(_mutter, "scale", Vector3(0.05, 0.05, 0.4), 0.25)
		await _warte(0.5)
		_mutter.visible = false
		g.audio.play("applaus_wenig", 0.0)
	else:
		g.audio.play("splat", 0.0, 0.7)
	_hud_weg()
	pk["Wollmäuse"] = clampi(int(round(20.0 * gefangen / MAEUSE + 10.0 * runden / 3.0)), 0, 30)
	g.cine_shot(_w(o + Vector3(-2.3, 1.7, 0.2)), _w(o + Vector3(0.4, 1.3, 2.3)), 46.0)
	if zug >= 100.0:
		await _sag([["norman", "Neunzehnsechsundfünfzig. Und saugt wie am ERSTEN Tag."], ["norman", "Sie haben ihn GEFÜHRT, Mann. Aus dem Handgelenk. Ich hab dreißig Jahre gebraucht, bis ich das konnte."], ["dumbledore", "Ganz und gar ohne Zauberei, Severus."], ["snape", "… Ich habe Augen im Kopf."], ["filch", "(Er hat … Er hat für MICH gesaugt.)"]])
	else:
		await _sag([["erzaehler", "Die Staubmutter riss sich los, verbeugte sich und zog in die Lüftung ein. Dort wohnt sie heute noch."], ["norman", "Ach, lassen Sie sie. Ein Museum braucht ein Gespenst."], ["filch", "Aber die SOCKEN hab ich!"]])
	g.cine_end()

func _saugen_nur_bild() -> void:
	var f: Actor = g.filch
	var s := saugt
	var a := auto
	auto = false
	_saugen(0.0)
	auto = a
	saugt = s
	if s and not _ton.playing:
		_ton.play()
	f.speed = 0.0

# ---------------------------------------------------------------- Abzählen
func _abzaehlen() -> void:
	var ui: GameUI = g.ui
	var alle := LEUTE.keys()
	var fehlt: String = alle[randi() % alle.size()]
	var i := 0
	for k in alle:
		var n: Npc = L[k].n
		n.path = []
		n.manual = false
		n.rig.sit = 0.0
		n.model.visible = k != fehlt
		n.visible = k != fehlt
		n.bubble.visible = false
	var da := alle.duplicate()
	da.erase(fehlt)
	da.shuffle()
	for k in da:
		var n: Npc = L[k].n
		n.global_position = _w(Vector3(129.9 + i * 1.02, 0, -15.0 - (0.9 if i % 2 else 0.0)))
		n.yaw = 0.0
		n.base_yaw = 0.0
		n.rig.idle_type = ["look", "listen", "arms"][i % 3]
		i += 1
	g.place_actor(g.filch, _w(Vector3(133.0, 0.05, -12.9)), PI)
	g.cine_begin()
	g.cine_shot(_w(Vector3(133.0, 2.15, -12.4)), _w(Vector3(133.0, 0.95, -16.0)), 74.0)
	await ui.fade(0.0, 0.5)
	await _sag([["filch", "ABZÄHLEN! Es geht heim! Wer nicht da ist, sagt BESCHEID!"], ["erzaehler", "Sieben Lehrer sahen sich um. Acht waren es heute Morgen gewesen."]])
	await _warte(2.0)
	var wahl := [fehlt]
	var rest := da.duplicate()
	while wahl.size() < 4:
		wahl.append(rest.pop_back())
	wahl.shuffle()
	var punkte_ := 10
	while true:
		var c: int
		if auto:
			c = wahl.find(fehlt) if randf() > fehler * 0.5 else randi() % wahl.size()
			await _warte(0.3)
		else:
			c = await g.choose("Wer fehlt?", wahl.map(func(k): return LEUTE[k]), "Sieh genau hin. Man verwechselt sie leicht, wenn sie alle gleichzeitig reden.", false)
			g.control_lock = true
		if wahl[clampi(c, 0, wahl.size() - 1)] == fehlt:
			break
		var falsch: String = wahl[c]
		punkte_ = maxi(0, punkte_ - 4)
		await _sag([[falsch, "Ich stehe direkt VOR Ihnen, Argus."]])
		wahl.erase(falsch)
	pk["Abzählen"] = punkte_
	g.audio.play("success", -6.0)
	var n: Npc = L[fehlt].n
	await _sag([["filch", "%s! Wo IST …" % LEUTE[fehlt].to_upper()], ["erzaehler", WO[fehlt]]])
	n.visible = true
	n.model.visible = true
	n.global_position = _w(Vector3(136.9, 0, -14.2))
	n.yaw = -0.7
	n.base_yaw = -0.7
	await _sag([[fehlt, { "dumbledore": "Man hat sehr weiches Papier hier, Argus. Dreilagig.", "mcgonagall": "… Prrr. Ich meine: Selbstverständlich bin ich pünktlich.", "snape": "Kein Wort. Zu niemandem.", "flitwick": "Man wird herrlich WARM da drin!", "quirrell": "W-w-wir sind schon da. ICH. Ich b-bin schon da.",
		"trelawney": "Er heißt Klaus. Er war einmal ein Ofen.", "hagrid": "Er is beim zweiten Vers eingeschlafen.", "sinistra": "Zwei. Es sind genau zwei. Aber was für welche!" }[fehlt]]])
	g.audio.play("hupe", -4.0)
	await _sag([["filch", "In den BUS! Und Füße ABTRETEN!"]])
	await ui.fade(1.0, 0.4)
	g.cine_end()

# ---------------------------------------------------------------- Normans Angebot
func _angebot() -> void:
	var ui: GameUI = g.ui
	for k in L:
		(L[k].n as Npc).visible = false
	if dinge.size() > 0 and is_instance_valid(dinge[0]):
		(dinge[0] as Node3D).global_position = _w(Vector3(134.0, 0, -15.6))
		(dinge[0] as Node3D).rotation = Vector3(0, -0.8, 0)
	norman.path = []
	norman.manual = false
	norman.global_position = _w(Vector3(133.9, 0, -14.6))
	norman.yaw = -PI / 2 - 0.1
	norman.base_yaw = norman.yaw
	norman.rig.idle_type = "talk"
	g.place_actor(g.filch, _w(Vector3(132.4, 0.05, -14.6)), PI / 2)
	g.cine_begin()
	g.cine_shot(_w(Vector3(131.4, 1.65, -17.6)), _w(Vector3(133.3, 1.2, -14.4)), 42.0)
	await ui.fade(0.0, 0.6)
	await _sag([["norman", "Sagen Sie mal … Theatergruppe ist das keine, oder?"], ["filch", "…"], ["norman", "Ich frag nicht. Meine Oma konnte Suppe umrühren, ohne hinzugehen. Ich frag nie."], ["norman", "Ich geh im Herbst in Rente. Und ich such einen, der das hier versteht. Der weiß, dass man Mopps KOPFÜBER trocknet."],
		["norman", "Zimmer überm Laden. Heizung. Steckdosen in JEDER Wand. Schulklassen nur dienstags."]])
	g.cine_shot(_w(Vector3(133.7, 1.62, -13.4)), _w(Vector3(132.4, 1.5, -14.6)), 34.0)
	await _sag([["norman", "Hier wären Sie nicht der, der’s NICHT kann. Hier wären Sie der Einzige, der’s kann."], ["erzaehler", "Draußen hupte der Bus. Jemand hatte die Scheibenwischer entdeckt."]])
	var c: int = await g.choose("Norman Feudel hält Filch die Museumsschlüssel hin.", ["„Ich kann nicht. Wer wischt denn dann da oben?“", "Die Schlüssel nehmen. Nur mal kurz halten.", "„Nur wenn die Katze ein Kissen kriegt.“"], "Neun Schlüssel. Alle geölt.", false)
	g.control_lock = true
	wohin = c
	match c:
		0: await _sag([["norman", "Dacht ich mir. Man lässt seinen Boden nicht im Stich."], ["filch", "Es sind sehr schlimme Böden."], ["norman", "Das sind die besten."]])
		1: await _sag([["erzaehler", "Filch hielt sie genau zwei Minuten. Sie waren schwer und warm und passten in seine Hand."], ["erzaehler", "Dann schrie draußen Professor Flitwick ‚HUIIII‘, und etwas klirrte."], ["filch", "… Ich muss los."], ["norman", "Ich weiß."]])
		_: await _sag([["norman", "Zwei Kissen. Eins für Mr. Morris."], ["norris", "Miau."], ["erzaehler", "Mrs. Norris sah lange zum Tresen. Dann zur Tür. Dann ging sie zur Tür."], ["filch", "… Sie sagt, wir haben noch Schulkinder zu verpetzen."]])
	await _sag([["norman", "Dann nehmen Sie wenigstens DEN mit. Der Sturmvogel. Der saugt nur für einen, der ihn versteht."], ["filch", "Aber … der ist aus dem MUSEUM."], ["norman", "Und Sie sind ein Kollege."], ["filch", "Da oben gibt’s aber gar keine … Steckd… Danke. Danke, Norman."]])
	await ui.fade(1.0, 0.6)
	g.cine_end()

# ---------------------------------------------------------------- Nachts im Korridor
func _heim() -> void:
	var ui: GameUI = g.ui
	await ui.show_card("Hogwarts", "Dieselbe Nacht", "Es gibt hier keine Steckdosen. Er hat überall nachgesehen.", 3.0 if not schnell else 0.1)
	g._set_sky("night")
	g.dark_level = true
	g.cine_begin()
	var o := Vector3(0.3, 0, -40.0)
	g.place_actor(g.filch, o + Vector3(0, 0.05, 0), 0.0)
	g.place_actor(g.cat, o + Vector3(-1.1, 0.02, -0.4), 0.0)
	var s: Node3D
	if dinge.size() > 0 and is_instance_valid(dinge[0]):
		s = dinge[0]
	else:
		s = _ding(HdProps.make("Sturmvogel", Vector3.ZERO), Vector3.ZERO)
	s.global_position = o + Vector3(0.75, 0, -1.3)
	s.rotation = Vector3(0, 0.15, 0)
	var r := _ding(HdProps.make("Saugrohr", Vector3.ZERO), o + Vector3(-0.22, 0.785, 0.34))
	var sl := _linie("Schlauch")
	var dd: Npc = L.dumbledore.n
	dd.visible = true
	dd.model.visible = true
	dd.global_position = o + Vector3(-1.6, 0, -9.0)
	dd.yaw = 0.2
	dd.base_yaw = 0.2
	dd.rig.idle_type = "look"
	g.cine_shot(o + Vector3(1.9, 1.35, 3.6), o + Vector3(0.05, 0.95, -0.6), 44.0)
	var lauf := { "an": true }
	_heim_lauf(lauf, s, r, sl)
	await ui.fade(0.0, 0.8)
	await _sag([["filch", "Wrrrrrrrrrrrm. Wrrrrrrm."], ["norris", "…"], ["filch", "Was denn? Einer muss es ja machen. Wrrrrrrrm."]])
	g.cine_shot(o + Vector3(-1.0, 1.75, -11.2), o + Vector3(0.1, 0.9, 0.0), 40.0)
	await _warte(1.6)
	await _sag([["erzaehler", "Am Ende des Ganges stand jemand im Dunkeln und sah eine Weile zu. Dann bewegte er zwei Finger. Kaum zu sehen."]])
	var ton := AudioStreamPlayer.new()
	var st: AudioStreamWAV = load("res://audio/sauger.wav").duplicate()
	st.loop_mode = AudioStreamWAV.LOOP_FORWARD
	st.loop_end = int(st.get_length() * st.mix_rate)
	ton.stream = st
	ton.bus = "Effekte"
	ton.volume_db = -30.0
	g.lnode(ton)
	ton.play()
	var tw: Tween = g.create_tween()
	tw.tween_property(ton, "volume_db", -15.0, 1.6)
	dd.visible = false
	g.cine_shot(o + Vector3(1.5, 1.05, 2.2), o + Vector3(0.2, 0.9, -0.5), 40.0)
	await _warte(2.0)
	await _sag([["filch", "… Wrrr … Er … er BRUMMT?"], ["filch", "Er hat gar keinen Stecker drin. Mrs. Norris. ER HAT GAR KEINEN STECKER DRIN."], ["norris", "Prrrrr."], ["erzaehler", "Er hat nie herausgefunden, warum. Er hat auch niemanden gefragt."]])
	await ui.fade(1.0, 0.8)
	lauf.an = false
	ton.queue_free()
	g.cine_end()

func _heim_lauf(lauf: Dictionary, s: Node3D, r: Node3D, sl: MeshInstance3D) -> void:
	var t := 0.0
	while lauf.an and is_instance_valid(r) and is_instance_valid(s):
		await g.get_tree().process_frame
		if not is_instance_valid(r) or not is_instance_valid(sl):
			return
		t += g.get_process_delta_time()
		var hub := sin(t * 2.4) * 0.22
		r.position.z = -40.0 + 0.40 + hub
		var a := s.global_transform * Vector3(0, 0.205, 0.40)
		var b := r.global_transform * Vector3(0, 0.16, -0.22)
		var ps: Array = []
		for i in 15:
			ps.append(a.bezier_interpolate(a + Vector3(0, 0.05, 0.5), b + Vector3(0.1, -0.3, -0.35), b, i / 14.0))
		_ziehen(sl, ps, 0.026)

# ---------------------------------------------------------------- Schluss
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
	am_ende = true
	var p := punkte()
	g.erfolge.gib("ausflug", true)
	if p >= 85:
		g.erfolge.gib("ausflug_punkte", true)
	var pd: Dictionary = g._progress()
	var best := maxi(p, int(pd.get("ausflug", 0)))
	pd["ausflug"] = best
	g._store_progress(pd)
	Tagesheft.melden(g, "ausflug", p)
	if g.dev_mode != "":
		print("DEV: Ausflug %d Punkte %s, erwischt %d/%d, patzer %d, richtig %d/%d, Verdacht %.0f" % [p, pk, erwischt, gesamt, patzer, richtig, gefragt, verdacht])
	var info := ""
	for k in pk:
		info += "%s: [b]%d[/b]   " % [k, pk[k]]
	info += "\n\nEintrag im Gästebuch: [i]„%s“[/i]\nBester Ausflug bisher: %d von 100" % [["Nächstes Jahr Brighton. S. S.", "Lehrreich. Der Lichtschalter war der Höhepunkt. A. D.", "Der Rüssel hat mir zugezwinkert! R. H.", "Kommen Sie wieder. Jederzeit. Der Kollege besonders. N. F."][clampi(int(p / 25.0), 0, 3)], best]
	if g.dev_mode == "":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	ui.fade(0.0, 0.3)
	var c: int = await g.choose("Betriebsausflug: %d von 100" % p, ["Noch ein Ausflug", "Hauptmenü"], info, false)
	g.control_lock = true
	if c == 1:
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
	await ui.fade(1.0, 0.3)
	_raeumen()
