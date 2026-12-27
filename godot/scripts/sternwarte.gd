# Astronomieturm (freies Spiel ab Jahr 2, Tür im dritten Stock): Plattform hoch über den Dächern mit Fernrohr und echter Aussicht.
# Nachts Sternbilder für Professor Sinistra suchen, verbinden und auf Filchs Art benennen; tags die Fernaufsicht: Schüler auf den
# Ländereien durchs Fernrohr beobachten und die Übeltäter aufschreiben.
class_name Sternwarte
extends Node3D

const ORT := Vector3(40.0, Grounds.Y + 66.0, -86.0)          # Mitte der Plattform (Welt); Turm selbst baut grounds.gd
const TUER := Vector3(34.0, Annex.Y0 + 15.0, 23.0)
const ROHR := Vector3(0.0, 0.0, 1.6)
const R0 := 6.2
const FOLGE := ["wagen", "kassiopeia", "orion", "schwan", "leier", "hund", "loewe", "pegasus", "zwillinge", "kbaer", "skorpion", "drache"]
# Name, Sinistras Hinweis, drei Vorschläge von Filch, ihre Antwort
const BILDER := {
	"wagen": ["Der Große Wagen", "Fangen wir leicht an. Vier Sterne ein Kasten, drei die Deichsel.", ["Der Große Eimer", "Suppenkelle, 1987 gestohlen", "Der Mopp im Schrank"], "Es ist ein BÄR, Argus. Eigentlich. Aber ich gebe zu … Eimer trifft es besser."],
	"kassiopeia": ["Kassiopeia", "Eine eitle Königin. Sieht aus wie ein W.", ["W wie Weasley", "Der kaputte Kleiderbügel", "Fünf Reißnägel"], "Kassiopeia war so eitel, dass man sie an den Himmel gekettet hat."],
	"orion": ["Orion", "Der Jäger. Achten Sie auf die drei Sterne im Gürtel.", ["Hagrid ohne Bart", "Der Mann, der den Gürtel zu hoch trägt", "Der Türsteher"], "Am Himmel jagt er seit dreitausend Jahren. Gefangen hat er nichts. Das kennen Sie ja."],
	"schwan": ["Schwan", "Ein großes Kreuz. Er fliegt die Milchstraße hinunter.", ["Der Wischmopp im Sturzflug", "Eule mit Übergewicht", "Fensterkreuz, ungeputzt"], "Früher nannte man ihn einfach „das Huhn“. Da sind Sie in guter Gesellschaft."],
	"leier": ["Leier", "Klein, aber mit einem sehr hellen Stern: der Wega.", ["Die Maulende Myrte", "Das Dauergedudel", "Dose mit Bindfaden"], "Mit so einer Harfe hat Orpheus den dreiköpfigen Hund eingeschläfert. Kommt Ihnen das bekannt vor?"],
	"hund": ["Großer Hund", "Er trägt Sirius. Den hellsten Stern von allen.", ["Fang mit Halsweh", "Der Köter, der in die Halle gemacht hat", "Schwarzer Hund, Aufenthaltsort unbekannt"], "Sirius. Ein komischer Name für einen Hund. Finden Sie nicht?"],
	"loewe": ["Löwe", "Vorn ein Haken wie ein Fragezeichen, hinten ein Dreieck.", ["Bügeleisen", "Krummbein", "Gryffindor. Natürlich an der DECKE."], "Professor McGonagall schickt jedes Jahr eine Karte, wenn er aufgeht."],
	"pegasus": ["Pegasus", "Ein großes Quadrat. Und ein Hals, der unten dranhängt.", ["Fliegender Tisch", "Pferd ohne Fahrerlaubnis", "Teekanne, abgestellt"], "Er steht auf dem Kopf. Wie nach der Weihnachtsfeier des Kollegiums."],
	"zwillinge": ["Zwillinge", "Zwei Köpfe, zwei Körper, Hand in Hand.", ["Fred und George. Aufhängen!", "Doppelter Ärger", "Zwei Besen im Flur"], "Man kann die beiden nicht trennen. Ich habe es im Unterricht versucht."],
	"kbaer": ["Kleiner Bär", "Am Ende der Deichsel sitzt der Polarstern.", ["Der Kleine Eimer", "Probelöffel", "Mrs. Norris von hinten"], "Der Polarstern bleibt immer an seinem Platz. Er ist der Einzige hier, der tut, was man ihm sagt."],
	"skorpion": ["Skorpion", "Drei Sterne als Kopf, dann ein langer Schwanz mit Stachel.", ["Fleischerhaken", "Snape, von der Seite", "Abflussspirale"], "Orion geht unter, sobald er aufgeht. Die zwei sind seit einem Streit nie wieder im selben Raum gesehen worden."],
	"drache": ["Drache", "Der längste von allen. Der Kopf ist ein kleines Viereck.", ["Gartenschlauch", "Norbert", "Weg vom Büro zum Klo"], "Das war der letzte, Argus. Zwölf von zwölf. Das schafft bei mir sonst nur die halbe Ravenclaw-Klasse."]}
const SUENDER := {
	"stink": ["Stinkbombe am Weg!", "Grün. GRÜN! Man riecht es fast bis hier."],
	"feuer": ["Feuerwerk ohne Genehmigung!", "Filibusters. Artikel 12. Und 13. Und 14."],
	"kuerbis": ["Kürbisdieb!", "Der ist größer als der Junge selbst!"],
	"wald": ["Verbotener Wald!", "Es heißt VERBOTEN. Nicht „Wald mit Fragezeichen“."],
	"see": ["Badet im See!", "Mit SCHUHEN! Und dann durch MEINEN Flur!"]}

var g
var fr
var an
var da_ := false                       # schon aufgebaut
var rohr: Node3D                       # Gabel + Rohr, dreht sich
var tubus: Node3D
var ring2: Node3D
var ring1: Node3D
var sinistra: Npc
var paar: Array = []
var paar_it := {}
var decke: Node3D
var kerze_da: Node3D
var laeuft := false
var art := ""                          # "stern" | "aufsicht"
var root: Control
var sicht: Control
var himmel: ColorRect
var karte: Control
var text_l: Label
var info_l: RichTextLabel
var blick := Vector2.ZERO
var maus := Vector2.ZERO
var maus_an := false
var sterne: Array = []                 # [Ort, Radius, Farbe, Phase, Bild-Id, Nr]
var ziel := ""
var drehung := 0.0
var fest := {}                         # verbundene Linien (Schlüssel a*100+b)
var wahl := -1                         # Index in sterne
var such_t := 0.0
var wackel := 0.0
var glanz := 0.0
var schnuppe := []                     # [Ort, Richtung, t]
var schnuppe_t := 9.0
var wuensche := 0
var t := 0.0
var kam: Camera3D
var kw := Vector2.ZERO                 # Fernaufsicht: Gier, Nick
var kfov := 9.0
var leute: Array = []                  # { n, art, erwischt, orte }
var rest := 0.0
var erwischt := 0
var falsch := 0
var fertig := false
var rng := RandomNumberGenerator.new()
var takt := 0.0

func setup(game, f) -> void:
	g = game
	fr = f
	an = f.annex
	name = "Sternwarte"
	rng.randomize()
	if an == null or g.grounds == null or int(g.chapter) < 5:
		return
	position = ORT
	var d = an.add_door(TUER, "Astronomieturm", ORT + Vector3(0, 0.05, -2.9), 0.0, func(): return da())
	d.locked_msg = "Abgeschlossen. Nachts nur für den Unterricht. Und für Pärchen, die ich gleich erwische."
	an.add_door(ORT + Vector3(0, 0, -3.5), "Die Wendeltreppe hinunter", TUER + Vector3(0, 0, -0.7), PI)
	_bauen()
	_plakat()

func da() -> bool:
	return int(g.chapter) >= 5 and g.story_done

func buch() -> Dictionary:
	if not g.ruf.wege.has("sterne"):
		g.ruf.wege["sterne"] = { "namen": {}, "aufsicht": 0, "wuensche": 0 }
	return g.ruf.wege["sterne"]

func heute() -> int:                                          # wie viele Bilder heute Nacht noch
	return 2 - int(g.day_done.get("sterne", 0))

func liste() -> Array:
	if an == null or g.grounds == null or not da():
		return []
	var n: int = (buch().namen as Dictionary).size()
	var out := [{ "id": "sterne", "title": "Sterne gucken", "area": "grounds", "status": "done" if n >= FOLGE.size() or heute() <= 0 else "open", "pay": "5 Sickel je Sternbild", "spawn": Callable(),
		"desc": "Nachts auf dem Astronomieturm (dritter Stock): Professor Sinistra sucht jemanden mit guten Augen, der Sternbilder nachzeichnet. Benennen darf man sie selbst. Das war ein Fehler. (%d von %d)" % [n, FOLGE.size()] }]
	out.append({ "id": "aufsicht", "title": "Fernaufsicht", "area": "grounds", "status": "done" if g.day_done.has("aufsicht") else "open", "pay": "3 Sickel je Übeltäter", "spawn": Callable(),
		"desc": "Tagsüber auf dem Astronomieturm durchs Fernrohr: das ganze Gelände im Blick, und drei Leute, die sich unbeobachtet fühlen." })
	return out

# ---------------- Plattform ----------------
func _pr(n: String, p: Vector3, yaw := 0.0, o := {}, wo: Node3D = null) -> MeshInstance3D:
	var mi := HdProps.make(n, p, yaw, o)
	(wo if wo else self).add_child(mi)
	return mi

func _bauen() -> void:
	da_ = true
	_pr("Fernrohr_Fuss", ROHR)
	rohr = Node3D.new()
	rohr.position = ROHR + Vector3(0, 1.64, 0)
	add_child(rohr)
	_pr("Fernrohr_Gabel", Vector3.ZERO, 0.0, {}, rohr)
	tubus = Node3D.new()
	tubus.position = Vector3(0, 0.60, 0)
	tubus.rotation.x = -0.62
	rohr.add_child(tubus)
	_pr("Fernrohr_Rohr", Vector3.ZERO, 0.0, {}, tubus)
	_block(ROHR.x - 0.35, ROHR.x + 0.35, ROHR.z - 0.35, ROHR.z + 0.35, 1.7)
	var ar := Vector3(-3.6, 0, -1.4)
	_pr("Armillar_Fuss", ar)
	ring1 = Node3D.new()
	ring1.position = ar + Vector3(0, 1.50, 0)
	add_child(ring1)
	_pr("Armillar_Ring1", Vector3.ZERO, 0.0, {}, ring1)
	ring2 = Node3D.new()
	ring2.rotation.x = 0.55
	ring1.add_child(ring2)
	_pr("Armillar_Ring2", Vector3.ZERO, 0.0, {}, ring2)
	_pr("Armillar_Mitte", Vector3.ZERO, 0.0, {}, ring1)
	_block(ar.x - 0.35, ar.x + 0.35, ar.z - 0.35, ar.z + 0.35, 2.0)
	var ti := Node3D.new()
	ti.position = Vector3(3.6, 0, -1.6)
	ti.rotation.y = -0.45
	add_child(ti)
	_pr("Kartentisch", Vector3.ZERO, 0.0, {}, ti)
	_pr("Zirkel", Vector3(0.30, 0.832, 0.12), 0.8, {}, ti)
	_pr("Kerzenhalter", Vector3(-0.74, 0.828, -0.42), 0.3, {}, ti)
	_block(ti.position.x - 0.85, ti.position.x + 0.85, ti.position.z - 0.75, ti.position.z + 0.75, 0.9)
	HdProps.flammen(ti, [Vector3(-0.74, 1.043, -0.42)], 0.3)
	_pr("Hocker", Vector3(4.6, 0, -0.5), 0.5)
	for s in [-1.0, 1.0]:                                     # Laternen neben der Tür
		_pr("Laterne_Arm", Vector3(s * 0.92, 2.55, -3.86), 0.0, { "scale": 0.9 })
	for q in [[Vector3(0, 2.6, -3.0), Color(1.0, 0.72, 0.42), 1.5, 7.0], [Vector3(3.4, 1.7, -1.6), Color(1.0, 0.70, 0.40), 0.9, 4.0]]:
		var ol := OmniLight3D.new()
		ol.position = q[0]
		ol.light_color = q[1]
		ol.light_energy = q[2]
		ol.omni_range = q[3]
		ol.light_specular = 0.3
		add_child(ol)
	decke = Node3D.new()                                      # Picknickdecke der Pärchen
	add_child(decke)
	_pr("Handtuch_Boden", Vector3(-3.4, 0.014, 3.15), 0.35, { "scale": 1.5 }, decke)
	for q in [Vector3(-4.4, 0.0, 3.6), Vector3(-2.5, 0.0, 2.6)]:
		_pr("Kerzenhalter", q, q.x, {}, decke)
	HdProps.flammen(decke, [Vector3(-4.4, 0.215, 3.6), Vector3(-2.5, 0.215, 2.6)], 0.3)
	g.add_interact({ "pos": ORT + ROHR + Vector3(0, 0, -1.3), "r": 1.35, "who": "filch", "immer": true, "rang": 0.3, "label": _rohr_label, "cond": func(): return da() and not laeuft, "on_done": _rohr_an })
	g.add_interact({ "pos": ORT + Vector3(3.4, 0, -0.6), "r": 1.4, "who": "filch", "immer": true, "extra": true, "sound": "paper", "label": "Sternkarte ansehen", "cond": func(): return not laeuft, "on_done": func(): await _tafel() })
	g.add_interact({ "pos": ORT + Vector3(0, 0, 5.4), "r": 1.6, "who": "filch", "immer": true, "extra": true, "label": "Über die Brüstung schauen", "cond": func(): return not laeuft, "on_done": func(): await _aussicht() })
	g.add_interact({ "pos": func(): return sinistra.global_position if is_instance_valid(sinistra) else Vector3(0, 999, 0), "r": 1.7, "who": "filch", "immer": true, "extra": true, "label": "Mit Professor Sinistra reden",
		"cond": func(): return is_instance_valid(sinistra) and not laeuft, "on_done": func(): await _reden() })
	if int(g.chapter) >= 10 or (int(g.chapter) == 9):
		g.add_interact({ "pos": ORT + Vector3(-5.2, 0, 1.2), "r": 1.3, "who": "filch", "immer": true, "extra": true, "label": "Eine Kerze anzünden", "cond": func(): return da() and not laeuft and not g.day_done.has("turmkerze"), "on_done": func(): await _kerze() })

func _block(x0: float, x1: float, z0: float, z1: float, h: float) -> void:
	g.castle.add_box_collider({ "minX": ORT.x + x0, "maxX": ORT.x + x1, "minZ": ORT.z + z0, "maxZ": ORT.z + z1, "top": ORT.y + h, "bottom": ORT.y }, true, 5)

func hier() -> bool:
	return g.filch != null and g.filch.global_position.distance_to(ORT) < 14.0

# Nachts steht Sinistra am Tisch, manchmal sitzt ein Pärchen auf der Decke
func _leben() -> void:
	var oben: bool = hier() and da()
	var nacht: bool = g.dark_level
	if oben and nacht and not is_instance_valid(sinistra):
		sinistra = g.make_npc("g_sinistra", ORT + Vector3(1.75, 0.02, -0.7), 0.2, "teacher")
		sinistra.look_target = g.filch
		sinistra.look_range = 6.0
		if paar.is_empty() and not g.day_done.has("turmpaar") and rng.randf() < 0.4:
			_paar_da()
	elif is_instance_valid(sinistra) and (not nacht or (not oben and not laeuft)):
		sinistra.queue_free()
		sinistra = null
	if not oben and not laeuft and not paar.is_empty():
		_paar_weg()
	if decke:
		decke.visible = not paar.is_empty()

func _paar_da() -> void:
	var wer: Array = [["s0", "s2"], ["s1", "s5"], ["s4", "s7"], ["g_cedric", "g_cho"]].pick_random() if int(g.chapter) == 7 else [["s0", "s2"], ["s1", "s5"], ["s4", "s7"]].pick_random()
	for i in 2:
		var n: Npc = g.make_npc(wer[i], ORT + Vector3(-3.75 + i * 0.75, 0.02, 3.35 + i * 0.35), 0.35, "student")
		n.look_target = g.filch if i == 0 else null
		paar.append(n)
	paar_it = g.add_interact({ "pos": ORT + Vector3(-3.4, 0, 3.4), "r": 2.0, "who": "filch", "immer": true, "label": "Räuspern", "cond": func(): return not laeuft, "on_done": func(): await _raeuspern() })

func _paar_weg() -> void:
	for n in paar:
		if is_instance_valid(n):
			n.queue_free()
	paar.clear()
	g.remove_interact(paar_it)

func _raeuspern() -> void:
	g.day_done["turmpaar"] = 1
	var a: Array = [
		[["filch", "ÄHEM."], ["schueler", "Wir lernen! Für … Astronomie!"], ["filch", "Mit GESCHLOSSENEN AUGEN?"], ["schueler", "Wir … hören den Sternen zu?"], ["filch", "Ins BETT. Jeder in SEINS!"]],
		[["filch", "Na? Schön hier oben?"], ["schueler", "Mr. Filch! Wir haben nur die Sterne gezählt!"], ["filch", "Und? Wie viele?"], ["schueler", "… Zwei?"], ["filch", "Zwei STRAFARBEITEN. Raus!"]],
		[["filch", "Eine Decke. Zwei Kerzen. Null VERSTAND."], ["schueler", "Es ist unser Jahrestag!"], ["filch", "Wie lange?"], ["schueler", "Eine Woche."], ["filch", "Das ist kein Jahrestag. Das ist eine ERKÄLTUNG. Runter vom Turm!"]]].pick_random()
	await g.say(a)
	g.add_ansehen(1.0, "Den Astronomieturm geräumt")
	g.add_sickel(4, "Turm geräumt")
	Bilanz.plus(g, "paar", 1)
	for n in paar:
		if is_instance_valid(n):
			(n as Npc).go([ORT + Vector3(-1.0, 0, -1.8), ORT + Vector3(0, 0, -3.4)], 3.4)
	g.audio.play("step1", -8.0)
	await g.get_tree().create_timer(2.6, false).timeout
	_paar_weg()

func _aussicht() -> void:
	g.control_lock = true
	g.cine_begin()
	var nacht: bool = g.dark_level
	var a := ORT + Vector3(0, 2.3, 5.6)
	var i := 0.0
	while i < 1.0:
		i = minf(1.0, i + g.get_process_delta_time() / 9.0)
		var e := smoothstep(0.0, 1.0, i)
		var w := lerpf(-0.75, 0.62, e)
		g.cine_shot(a, a + Vector3(sin(w) * 60.0, lerpf(-24.0, -13.0, sin(e * PI)), cos(w) * 60.0), 52.0)
		await g.get_tree().process_frame
		if g.ui.dialog_active:
			break
	g.cine_end()
	g.control_lock = false
	g.set_camera_behind(g.filch)
	g.bubble(g.filch, (["So viele Fenster. Und hinter jedem ist einer WACH.", "Von hier oben sieht es fast sauber aus.", "Da unten brennt noch Licht bei Hagrid. Wie immer."] if nacht else ["Ich hab das alles schon mal gewischt. ALLES.", "Von oben sind sie klein. Und trotzdem laut.", "Schöner Ausblick. Schade um die Schüler darin."]).pick_random(), 3.6, 2.25)

func _kerze() -> void:
	g.day_done["turmkerze"] = 1
	if not is_instance_valid(kerze_da):
		kerze_da = Node3D.new()
		kerze_da.position = Vector3(-6.05, 0.91, 1.35)
		add_child(kerze_da)
		_pr("Kerzenhalter", Vector3.ZERO, 0.5, {}, kerze_da)
		HdProps.flammen(kerze_da, [Vector3(0, 0.215, 0)], 0.3)
	g.audio.play("whoosh", -20.0, 1.6)
	await g.say([
		[["filch", "Hier oben war es."], ["norris", "Mrr."], ["filch", "Fünfundzwanzig Jahre hat er mich gegrüßt. Jeden Morgen. „Guten Morgen, Argus.“ Jeden. Einzelnen. Morgen."], ["norris", "…"], ["filch", "Guten Abend, Professor."]],
		[["filch", "Zitronenbonbon hab ich auch dabei. Eins für mich. Eins … ach, was weiß ich."]],
		[["filch", "Der Wind bläst sie sowieso aus. Dann zünd ich sie eben morgen wieder an."]]][mini(2, int(buch().get("kerzen", 0)))])
	buch()["kerzen"] = int(buch().get("kerzen", 0)) + 1

func _reden() -> void:
	var b := buch()
	var n: int = (b.namen as Dictionary).size()
	if not b.has("da"):
		b["da"] = true
		await g.say([["sinistra", "Mr. Filch. Sie sind aber spät dran."], ["filch", "Ich bin DIENSTLICH hier. Wer hat das FENSTER offen gelassen?"], ["sinistra", "Das ist kein Fenster, Mr. Filch. Das ist der Himmel."], ["filch", "… Dann wird das nie was mit dem Heizen."],
			["sinistra", "Meine Sternkarte muss neu gezeichnet werden. Zwölf Bilder. Die Schüler schlafen dabei ein. Sie sehen aus, als ob Sie nie schlafen."], ["filch", "Und was hab ich davon?"], ["sinistra", "Fünf Sickel je Bild. Und Sie dürfen sie benennen."], ["filch", "Benennen. ICH. Den HIMMEL."], ["sinistra", "Bitte bereiten Sie mir das nicht zu sehr."]])
		return
	if n >= FOLGE.size():
		await g.say([["sinistra", "Die Karte hängt jetzt im Klassenzimmer. Heute hat ein Erstklässler den „%s“ auf Anhieb gefunden." % b.namen.get("wagen", "Großen Eimer")], ["filch", "Fünf Punkte für den. Aber sagen Sie ihm nicht, von wem."]])
	elif heute() <= 0:
		await g.say([["sinistra", ["Für heute genug. Ihre Augen tränen schon.", "Zwei Bilder pro Nacht. Sonst sieht man überall Eimer.", "Morgen weiter. Die Sterne laufen nicht weg. Na ja. Doch. Aber langsam."].pick_random()], ["filch", ["Das ist der WIND.", "Ich wische noch eben drüber. Über den Turm. Nicht den Himmel.", "Hm."].pick_random()]])
	else:
		await g.say([["sinistra", "Das nächste ist: %s. %s" % [BILDER[_naechstes()][0], BILDER[_naechstes()][1]]], ["filch", ["Und wo ist oben?", "Ich seh nur Punkte.", "Wo IST der Lappen für die Linse?"].pick_random()], ["sinistra", "Einfach durchs Fernrohr schauen, Mr. Filch. Nicht reinsprechen."]])

func _naechstes() -> String:
	for id in FOLGE:
		if not (buch().namen as Dictionary).has(id):
			return id
	return FOLGE[rng.randi() % FOLGE.size()]

func _rohr_label() -> String:
	if g.dark_level:
		return "Sternbild suchen" if heute() > 0 and (buch().namen as Dictionary).size() < FOLGE.size() else "In die Sterne schauen"
	return "Fernaufsicht (Gelände beobachten)" if not g.day_done.has("aufsicht") else "Durchs Fernrohr schauen"

func _rohr_an() -> void:
	var w: String = g.wetter.art if g.wetter else "klar"
	if w != "klar":
		await g.say([["filch", "Nichts. Alles grau. Als hätte jemand mit einem dreckigen Lappen über den Himmel gewischt." if w == "nebel" else "Tropfen auf der Linse. Und unten auf dem Boden. Und auf MIR."], ["norris", "Mrr."]])
		return
	if g.dark_level:
		if is_instance_valid(sinistra) and not buch().has("da"):
			await _reden()
		await sternbild(_naechstes(), heute() > 0 and (buch().namen as Dictionary).size() < FOLGE.size())
	else:
		await aufsicht()

# ---------------- Blick durchs Okular (beide Spiele) ----------------
func _okular(mit_himmel: bool) -> void:
	g.ui.letterbox(false, 0.05)          # keine Kinobalken im runden Bild
	var ui: GameUI = g.ui
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.full.add_child(root)
	if mit_himmel:
		himmel = ColorRect.new()
		himmel.set_anchors_preset(Control.PRESET_FULL_RECT)
		himmel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var hm := ShaderMaterial.new()
		hm.shader = load("res://shaders/nachthimmel.gdshader")
		himmel.material = hm
		root.add_child(himmel)
	sicht = Control.new()
	sicht.set_anchors_preset(Control.PRESET_FULL_RECT)
	sicht.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sicht.draw.connect(_malen if mit_himmel else _malen_a)
	root.add_child(sicht)
	var maske := ColorRect.new()
	maske.set_anchors_preset(Control.PRESET_FULL_RECT)
	maske.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mm := ShaderMaterial.new()
	mm.shader = load("res://shaders/okular.gdshader")
	maske.material = mm
	maske.resized.connect(func(): mm.set_shader_parameter("seite", maske.size.x / maxf(1.0, maske.size.y)))
	root.add_child(maske)
	var p := PanelContainer.new()                              # links: Auftrag
	p.add_theme_stylebox_override("panel", ui.parchment(0.96))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.place(p, Control.PRESET_CENTER_LEFT, 26, -250, 316, 250)
	root.add_child(p)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	p.add_child(vb)
	karte = Control.new()
	karte.custom_minimum_size = Vector2(240, 230)
	karte.visible = mit_himmel
	karte.draw.connect(_karte_malen)
	vb.add_child(karte)
	info_l = RichTextLabel.new()
	info_l.bbcode_enabled = true
	info_l.fit_content = true
	info_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_l.custom_minimum_size = Vector2(240, 200)
	info_l.add_theme_font_override("normal_font", ui.font_r)
	info_l.add_theme_font_override("bold_font", ui.font_b)
	info_l.add_theme_font_override("italics_font", ui.font_i)
	for s in ["normal_font_size", "italics_font_size"]:
		info_l.add_theme_font_size_override(s, 19)
	info_l.add_theme_font_size_override("bold_font_size", 23)
	info_l.add_theme_color_override("default_color", Color(0.2, 0.13, 0.08))
	vb.add_child(info_l)
	text_l = ui.lbl(16, Color(0.9, 0.84, 0.7))
	ui.outline(text_l, 5)
	text_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.place(text_l, Control.PRESET_CENTER_BOTTOM, -430, -30, 430, -6)
	root.add_child(text_l)
	ui.choice_panel = root
	ui.choice_made.connect(_esc)
	if g.dev_mode == "":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _esc(i: int) -> void:
	if i == -1 and laeuft:
		fertig = true

func _okular_zu() -> void:
	if g.in_cine:
		g.ui.letterbox(true, 0.1)
	if g.ui.choice_made.is_connected(_esc):
		g.ui.choice_made.disconnect(_esc)
	g.ui.choice_panel = null
	if is_instance_valid(root):
		root.queue_free()
	root = null
	himmel = null
	if g.dev_mode == "" and g.state == "play":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _mitte() -> Vector2:
	return sicht.size / 2.0

func _radius() -> float:
	return sicht.size.y * 0.44

# Filch beugt sich ans Okular
func _hin(yaw: float, nick: float) -> void:
	g.control_lock = true
	rohr.rotation.y = yaw
	tubus.rotation.x = nick
	var okular := ORT + ROHR + Vector3(0, 2.24, 0) + Basis(Vector3.UP, yaw) * (Basis(Vector3.RIGHT, nick) * Vector3(0, 0, -1.42))
	var stand := Vector3(okular.x, ORT.y + 0.03, okular.z) + Vector3(sin(yaw), 0, cos(yaw)) * -0.34
	g.place_actor(g.filch, stand, yaw)
	g.cine_begin()
	g.cine_shot(ORT + Vector3(-2.7, 1.9, -1.9), ORT + ROHR + Vector3(0, 1.75, -0.4), 46.0)
	g.audio.play("click", -10.0, 0.7)
	await g.get_tree().create_timer(1.1, false).timeout
	await g.ui.fade(1.0, 0.3)

# ---------------- Sternbild suchen ----------------
func _himmel_bauen() -> void:                                  # zwölf Bilder fest verteilt, dazwischen Allerweltssterne
	if not sterne.is_empty():
		return
	var r2 := RandomNumberGenerator.new()
	r2.seed = 1893
	var i := 0
	for id in FOLGE:
		var mitte := Vector2(-1275 + (i % 4) * 850, -760 + (i / 4) * 760) + Vector2(r2.randf_range(-90, 90), r2.randf_range(-70, 70))
		var w := r2.randf_range(-0.75, 0.75)
		var gr := 430.0 if id in ["drache", "skorpion", "loewe"] else 340.0
		var q: Dictionary = SterneDaten.BILDER[id]
		for k in (q.p as Array).size():
			sterne.append([mitte + (q.p[k] as Vector2).rotated(w) * gr, clampf(6.4 - 1.0 * float(q.h[k]), 2.5, 6.8), [Color(0.85, 0.91, 1.0), Color(1.0, 0.94, 0.82), Color(1.0, 0.84, 0.70)][r2.randi() % 3] if float(q.h[k]) > 0.6 else Color(0.80, 0.88, 1.0), r2.randf() * TAU, id, k])
		i += 1
	var fest_n := sterne.size()
	var n := 0
	while n < 760:
		var p := Vector2(r2.randf_range(-1950, 1950), r2.randf_range(-1300, 1300))
		var ok := true
		for k in fest_n:
			if (sterne[k][0] as Vector2).distance_squared_to(p) < 900.0:
				ok = false
				break
		if ok:
			sterne.append([p, 0.7 + pow(r2.randf(), 5.0) * 3.0, Color(0.78 + r2.randf() * 0.22, 0.85, 0.80 + r2.randf() * 0.2), r2.randf() * TAU, "", -1])
		n += 1

func _bild_mitte(id: String) -> Vector2:
	var s := Vector2.ZERO
	var n := 0
	for q in sterne:
		if q[4] == id:
			s += q[0]
			n += 1
	return s / maxf(1.0, n)

func sternbild(id: String, zaehlt: bool) -> void:
	laeuft = true
	art = "stern"
	ziel = id if zaehlt else ""
	_himmel_bauen()
	await _hin(0.0, -0.75)
	_okular(true)
	fest.clear()
	wahl = -1
	fertig = false
	such_t = 0.0
	glanz = 0.0
	wuensche = 0
	schnuppe = []
	schnuppe_t = rng.randf_range(6.0, 12.0)
	var zm := _bild_mitte(id)
	blick = Vector2(rng.randf_range(-900, 900), rng.randf_range(-600, 600))
	while blick.distance_to(zm) < 900.0:                       # nie gleich vor der Nase
		blick = Vector2(rng.randf_range(-1300, 1300), rng.randf_range(-800, 800))
	maus_an = false
	info_l.text = ("[b]%s[/b]\n%s\n\n[i]Such das Bild am Himmel und verbinde die Sterne wie auf der Karte. Es kann gedreht sein.[/i]" % [BILDER[id][0], BILDER[id][1]]) if zaehlt else "[b]Nur gucken[/b]\nKeine Aufgabe. Nur Himmel. Sternschnuppen darf man anklicken."
	karte.visible = zaehlt
	text_l.text = "Schwenken: WASD, Pfeiltasten oder Maus an den Rand   ·   Stern anklicken (oder Enter: der in der Mitte)   ·   Esc: aufhören"
	await g.ui.fade(0.0, 0.35)
	am_himmel = true
	while not fertig:
		await g.get_tree().process_frame
	am_himmel = false
	var geschafft: bool = ziel != "" and glanz > 0.0
	await g.ui.fade(1.0, 0.3)
	_okular_zu()
	g.cine_shot(ORT + Vector3(-2.4, 1.8, -0.6), ORT + Vector3(0.6, 1.55, 0.2), 44.0)
	await g.ui.fade(0.0, 0.3)
	if geschafft:
		await _taufen(id)
	elif wuensche == 0 and zaehlt:
		g.bubble(g.filch, "Punkte. Lauter PUNKTE. Wie Fliegendreck auf Glas.", 3.0, 2.25)
	g.cine_end()
	g.control_lock = false
	laeuft = false
	g.set_camera_behind(g.filch)

var am_himmel := false

func _taufen(id: String) -> void:
	var b := buch()
	var q: Array = BILDER[id]
	var c: int = await g.choose("Und wie soll es heißen?", q[2], "[i]Offiziell: %s. Auf der Karte steht künftig, was der Hausmeister sagt.[/i]" % q[0], false)
	var nm: String = q[2][clampi(c, 0, 2)]
	b.namen[id] = nm
	_plakat()
	g.day_done["sterne"] = int(g.day_done.get("sterne", 0)) + 1
	Bilanz.plus(g, "stern", 1)
	g.audio.play("stempel", -6.0)
	await g.say([["filch", "„%s“." % nm.trim_suffix(".")], ["sinistra", q[3]]])
	g.add_sickel(5, "Sternbild gezeichnet")
	g.erfolge.gib("stern")
	if (b.namen as Dictionary).size() >= FOLGE.size():
		await g.say([["sinistra", "Eines noch. Ich habe vorgestern einen neuen Stern entdeckt. Klein, scharf, und er lässt einen nicht aus den Augen."], ["filch", "Und?"], ["sinistra", "Er heißt jetzt „Norris“."], ["filch", "…"], ["sinistra", "Weinen Sie, Mr. Filch?"], ["filch", "Das ist der WIND."], ["norris", "Mrrau."]])
		g.erfolge.gib("himmel")
		g.add_ansehen(6.0, "Den Himmel neu benannt")
	else:
		g.ui.toast("Sternkarte: %d von %d" % [(b.namen as Dictionary).size(), FOLGE.size()], 2.4)

func _zu_schirm(p: Vector2) -> Vector2:
	return _mitte() + p - blick

func _naechster(schirm: Vector2, weit: float) -> int:
	var best := -1
	var d0 := weit
	for i in sterne.size():
		var s = sterne[i]
		if s[4] == "" and s[1] < 1.6:
			continue
		var d := _zu_schirm(s[0]).distance_to(schirm) - float(s[1]) * 0.6
		if d < d0:
			d0 = d
			best = i
	return best

func klick(schirm: Vector2) -> void:
	if not am_himmel or glanz > 0.0:
		return
	if not schnuppe.is_empty() and schirm.distance_to(_schnuppe_ort()) < 90.0:
		schnuppe = []
		wuensche += 1
		g.audio.play("harfe", -6.0, 1.4)
		if wuensche <= 2:
			g.add_sickel(1, "Sternschnuppe")
		buch()["wuensche"] = int(buch().get("wuensche", 0)) + 1
		info_l.append_text("\n\n[i]Ein Wunsch: „%s“[/i]" % ["Weniger Schüler.", "Mehr Ketten.", "Ein Tag ohne Kaugummi.", "Dass sie ewig lebt. Die Katze.", "Neue Knie.", "Ruhe."].pick_random())
		return
	var i := _naechster(schirm, 26.0)
	if i < 0 or ziel == "":
		wahl = -1
		return
	var s = sterne[i]
	if s[4] != ziel:
		g.audio.play("click", -12.0, 0.6)
		wahl = -1
		wackel = 1.0
		return
	if wahl >= 0 and wahl != i:
		var a: int = sterne[wahl][5]
		var b: int = s[5]
		for l in SterneDaten.BILDER[ziel].k:
			if (l[0] == a and l[1] == b) or (l[0] == b and l[1] == a):
				var k: int = mini(a, b) * 100 + maxi(a, b)
				if not fest.has(k):
					fest[k] = true
					g.audio.play("pickup", -8.0, 0.9 + 0.06 * fest.size())
					if fest.size() == (SterneDaten.BILDER[ziel].k as Array).size():
						glanz = 0.001
						g.audio.play("success", -4.0)
				wahl = i
				return
		g.audio.play("click", -12.0, 0.6)
		wackel = 1.0
	else:
		g.audio.play("click", -14.0, 1.5)
	wahl = i

func _schnuppe_ort() -> Vector2:
	return _mitte() + (schnuppe[0] as Vector2) + (schnuppe[1] as Vector2) * float(schnuppe[2])

func _malen() -> void:
	var m := _mitte()
	var r := _radius() + 12.0
	if ziel != "":
		var orte := {}
		for i in sterne.size():
			if sterne[i][4] == ziel:
				orte[sterne[i][5]] = _zu_schirm(sterne[i][0])
		for k in fest:
			var a: Vector2 = orte[k / 100]
			var b: Vector2 = orte[k % 100]
			sicht.draw_line(a, b, Color(1.0, 0.82, 0.42, 0.16 + glanz * 0.12), 9.0 + glanz * 8.0, true)
			sicht.draw_line(a, b, Color(1.0, 0.88, 0.55, 0.9), 2.2 + glanz, true)
		if wahl >= 0:
			var p := _zu_schirm(sterne[wahl][0])
			var bis := maus if maus_an else m
			sicht.draw_line(p, bis, Color(1.0, 0.88, 0.55, 0.30), 1.5, true)
			sicht.draw_arc(p, 15.0 + sin(t * 5.0) * 2.0, 0, TAU, 32, Color(1.0, 0.86, 0.45), 2.0, true)
	for s in sterne:
		var p := _zu_schirm(s[0])
		if p.distance_to(m) > r:
			continue
		var f: float = 0.78 + 0.22 * sin(t * (1.4 + s[3] * 0.5) + s[3] * 9.0)
		var c: Color = s[2]
		var ra: float = s[1]
		if ra > 1.8:
			sicht.draw_circle(p, ra * 2.6, Color(c.r, c.g, c.b, 0.055 * f))
			sicht.draw_circle(p, ra * 1.6, Color(c.r, c.g, c.b, 0.13 * f))
		if ra > 4.4:
			for q in [Vector2(1, 0), Vector2(0, 1)]:
				sicht.draw_line(p - q * ra * 3.4 * f, p + q * ra * 3.4 * f, Color(c.r, c.g, c.b, 0.28 * f), 1.0, true)
		sicht.draw_circle(p, ra * (0.9 + 0.1 * f), Color(c.r * f, c.g * f, c.b * f, 1.0), true, -1.0, true)
	if not schnuppe.is_empty():
		var o := _schnuppe_ort()
		var ri: Vector2 = (schnuppe[1] as Vector2).normalized()
		for q in 14:
			sicht.draw_line(o - ri * q * 13.0, o - ri * (q + 1) * 13.0, Color(0.9, 0.95, 1.0, 0.75 * (1.0 - q / 14.0)), 3.2 * (1.0 - q / 15.0), true)
		sicht.draw_circle(o, 4.0, Color(1, 1, 1))
	if ziel != "" and such_t > 40.0 and glanz <= 0.0:             # nach einer Weile: Sinistra zeigt die Richtung
		var zi := _zu_schirm(_bild_mitte(ziel)) - m
		if zi.length() > _radius() * 0.75:
			var ri2 := zi.normalized()
			var p2 := m + ri2 * (_radius() - 34.0 + sin(t * 4.0) * 5.0)
			var n2 := ri2.orthogonal() * 11.0
			sicht.draw_colored_polygon(PackedVector2Array([p2 + ri2 * 18.0, p2 + n2, p2 - n2]), Color(1.0, 0.82, 0.42, 0.85))
	if not maus_an:                                               # Fadenkreuz für Tasten und Gamepad
		for q in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			sicht.draw_line(m + q * 9.0, m + q * 24.0, Color(1.0, 0.86, 0.5, 0.8), 1.6, true)

func _karte_malen() -> void:                                   # Vorlage auf Papier
	if ziel == "":
		return
	var q: Dictionary = SterneDaten.BILDER[ziel]
	var o := karte.size / 2.0
	var gr := 178.0
	for l in q.k:
		var k: int = mini(l[0], l[1]) * 100 + maxi(l[0], l[1])
		karte.draw_line(o + q.p[l[0]] * gr, o + q.p[l[1]] * gr, Color(0.72, 0.42, 0.10) if fest.has(k) else Color(0.25, 0.16, 0.10, 0.75), 3.6 if fest.has(k) else 1.8, true)
	for i in (q.p as Array).size():
		var ra := clampf(7.0 - 1.1 * float(q.h[i]), 3.0, 7.5)
		karte.draw_circle(o + q.p[i] * gr, ra, Color(0.18, 0.11, 0.07), true, -1.0, true)
	if wahl >= 0 and sterne[wahl][4] == ziel:
		karte.draw_arc(o + q.p[sterne[wahl][5]] * gr, 11.0, 0, TAU, 28, Color(0.72, 0.30, 0.08), 2.4, true)

func _input(e: InputEvent) -> void:
	if root == null or g.state != "play" or not (am_himmel or am_gelaende):
		return
	if e is InputEventMouseMotion:
		maus = (e as InputEventMouseMotion).position
		maus_an = am_himmel
	elif e is InputEventMouseButton and e.pressed:
		var mb := e as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			maus = mb.position
			if am_himmel:
				maus_an = true
				klick(maus)
			else:
				melden()
			get_viewport().set_input_as_handled()
		elif am_gelaende and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			kfov = clampf(kfov * (0.86 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.16), 3.5, 16.0)
			get_viewport().set_input_as_handled()
	elif e.is_action_pressed("ui_accept") or e.is_action_pressed("interact"):
		if am_himmel:
			maus_an = false
			klick(_mitte())
		else:
			melden()
		get_viewport().set_input_as_handled()

func _schwenk() -> Vector2:
	var v := Input.get_vector("move_l", "move_r", "move_f", "move_b")
	var v2 := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if v2.length() > v.length():
		v = v2
	if v.length() > 0.1:
		maus_an = false
	return v

func _process(dt: float) -> void:
	t += dt
	if not da_:
		return
	takt -= dt
	if takt <= 0.0:
		takt = 0.5
		_leben()
	if ring2 and hier():
		ring2.rotate_object_local(Vector3.UP, dt * 0.12)
		ring1.rotation.y += dt * 0.03
	if am_himmel and root:
		var v := _schwenk()
		if maus_an:
			var d := maus - _mitte()
			var k := clampf((d.length() - _radius() * 0.62) / (_radius() * 0.38), 0.0, 1.0)
			v = d.normalized() * k
		if glanz > 0.0:
			glanz = minf(1.0, glanz + dt * 0.55)
			blick = blick.lerp(_bild_mitte(ziel), minf(1.0, dt * 3.0))
			if glanz >= 1.0:
				fertig = true
		else:
			blick = (blick + v * 620.0 * dt).clamp(Vector2(-1500, -930), Vector2(1500, 930))
			such_t += dt
		wackel = maxf(0.0, wackel - dt * 4.0)
		sicht.position = Vector2(sin(t * 60.0) * 6.0 * wackel, 0)
		schnuppe_t -= dt
		if schnuppe.is_empty() and schnuppe_t <= 0.0:
			var w := rng.randf_range(0.2, 0.9) * (1.0 if rng.randf() < 0.5 else -1.0) + (0.0 if rng.randf() < 0.5 else PI)
			var ri := Vector2.from_angle(w)
			schnuppe = [-ri * 360.0 + ri.orthogonal() * rng.randf_range(-140, 140), ri * 420.0, 0.0]
			g.audio.play("whoosh", -22.0, 2.2)
		elif not schnuppe.is_empty():
			schnuppe[2] = float(schnuppe[2]) + dt
			if float(schnuppe[2]) > 1.9:
				schnuppe = []
				schnuppe_t = rng.randf_range(9.0, 18.0)
		(himmel.material as ShaderMaterial).set_shader_parameter("blick", blick)
		(himmel.material as ShaderMaterial).set_shader_parameter("groesse", sicht.size)
		sicht.queue_redraw()
		karte.queue_redraw()
	if am_gelaende and root:
		_gelaende(dt)

# ---------------- Fernaufsicht: das Gelände von oben ----------------
var am_gelaende := false
const ORTE := [Vector2(0, 14), Vector2(-9, 34), Vector2(12, 48), Vector2(30, 34), Vector2(4, 74), Vector2(-24, 62), Vector2(-6, 98), Vector2(20, 60), Vector2(34, 54), Vector2(-14, 8)]

func _boden(p: Vector2) -> Vector3:
	return Vector3(p.x, Grounds.Y + maxf(0.0, g.grounds.gelaende(p.x, p.y)) + 0.02, p.y)

func _figuren() -> void:
	var arten: Array = SUENDER.keys()
	arten.shuffle()
	if g.grounds.winter:
		arten.erase("see")
		arten.erase("kuerbis")
	var frei := ORTE.duplicate()
	frei.shuffle()
	var kinder := ["s0", "s1", "s2", "s3", "s4", "s5", "s6", "s7", "g_neville", "g_luna"]
	kinder.shuffle()
	for i in 9:
		var a: String = arten[i] if i < 3 else ""
		var p: Vector2 = frei[i]
		match a:
			"kuerbis": p = Vector2(-24.5, 43.0)
			"wald": p = Vector2(-57.0, 51.0)
			"see": p = Vector2(52.0, 74.0)
		var n: Npc = g.make_npc(kinder[i], _boden(p), rng.randf() * TAU, "student")
		n.look_target = null
		var d := { "n": n, "art": a, "erwischt": false, "p": p, "t": rng.randf_range(0.5, 4.0), "ps": null }
		if a == "kuerbis":
			var kb := HdProps.make("Kuerbis_A", Vector3(0, 0.62, 0.34), 0.0, { "scale": 0.5 })
			n.add_child(kb)
		if a in ["stink", "feuer", "see"]:
			d.ps = _zeichen(a, n)
		leute.append(d)

func _zeichen(a: String, n: Node3D) -> CPUParticles3D:
	var ps := CPUParticles3D.new()
	ps.amount = 40 if a != "feuer" else 90
	ps.lifetime = 2.2 if a == "stink" else 0.9
	ps.direction = Vector3.UP
	ps.spread = 28.0 if a == "stink" else 60.0
	ps.initial_velocity_min = 0.5 if a == "stink" else 2.0
	ps.initial_velocity_max = 1.1 if a == "stink" else 4.6
	ps.gravity = Vector3(0.2, 0.1, 0) if a == "stink" else Vector3(0, -6.0, 0)
	ps.scale_amount_min = 0.5
	ps.scale_amount_max = 1.2
	var gr := Gradient.new()
	var c: Color = { "stink": Color(0.36, 0.62, 0.12, 0.42), "feuer": Color(1.0, 0.55, 0.15, 1.0), "see": Color(0.85, 0.92, 1.0, 0.75) }[a]
	gr.set_color(0, c)
	gr.set_color(1, Color(c.r, c.g, c.b, 0.0))
	ps.color_ramp = gr
	if a == "feuer":
		var g2 := Gradient.new()
		g2.colors = PackedColorArray([Color(1, 0.3, 0.2), Color(0.3, 0.8, 1.0), Color(0.5, 1.0, 0.3), Color(1.0, 0.4, 0.9)])
		g2.offsets = PackedFloat32Array([0.0, 0.33, 0.66, 1.0])
		ps.color_initial_ramp = g2
	var q := QuadMesh.new()
	q.size = Vector2.ONE * (0.75 if a == "stink" else 0.12)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	if a == "feuer":
		m.albedo_color = Color(2.2, 2.2, 2.2)
	var gt := GradientTexture2D.new()
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	var g3 := Gradient.new()
	g3.set_color(0, Color(1, 1, 1, 1))
	g3.set_color(1, Color(1, 1, 1, 0))
	gt.gradient = g3
	m.albedo_texture = gt
	q.material = m
	ps.mesh = q
	ps.position = Vector3(0, 0.5 if a != "see" else 0.15, 0.5)
	n.add_child(ps)
	return ps

func aufsicht() -> void:
	laeuft = true
	art = "aufsicht"
	var zaehlt: bool = not g.day_done.has("aufsicht")
	await _hin(-0.35, 0.40)
	_figuren()
	_okular(false)
	kam = Camera3D.new()
	kam.fov = 9.0
	kam.near = 0.3
	kam.far = 1500.0
	add_child(kam)
	kam.global_position = ORT + Vector3(0, 2.6, 7.3)
	kam.current = true
	kw = Vector2(0.35, -0.50)
	kfov = 9.0
	rest = 100.0
	erwischt = 0
	falsch = 0
	fertig = false
	text_l.text = "Schwenken: Maus oder WASD   ·   Mausrad: Zoom   ·   Klick / Enter: aufschreiben   ·   Esc: aufhören"
	_stand("")
	if g.dev_mode == "":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	await g.ui.fade(0.0, 0.35)
	am_gelaende = true
	while not fertig:
		await g.get_tree().process_frame
	am_gelaende = false
	await g.get_tree().create_timer(0.8, false).timeout
	await g.ui.fade(1.0, 0.3)
	_okular_zu()
	kam.queue_free()
	kam = null
	for d in leute:
		if is_instance_valid(d.n):
			d.n.queue_free()
	leute.clear()
	g.cine_end()
	g.camera.current = true
	g.set_camera_behind(g.filch)
	if erwischt > 0 and zaehlt:
		g.add_sickel(erwischt * 3, "Fernaufsicht")
		Bilanz.plus(g, "fern", erwischt)
		if erwischt == 3:
			g.add_ansehen(2.0, "Drei Übeltäter auf einen Blick")
			g.erfolge.gib("adlerauge")
			buch()["aufsicht"] = int(buch().get("aufsicht", 0)) + 1
	if zaehlt and (erwischt > 0 or rest <= 0.0):
		g.day_done["aufsicht"] = 1
	g.ui.show_card("Fernaufsicht", "%d von 3 erwischt" % erwischt, "" if falsch == 0 else "%d× den Falschen aufgeschrieben" % falsch)
	await g.ui.fade(0.0, 0.3)
	g.control_lock = false
	laeuft = false

func _stand(z: String) -> void:
	info_l.text = "[b]Fernaufsicht[/b]\nDrei von neun da unten führen etwas im Schilde.\n\nErwischt: [b]%d von 3[/b]\nZeit: %d s\n\n[i]%s[/i]" % [erwischt, maxi(0, int(rest)), z]

var spruch := ""
var spruch_t := 0.0

func _gelaende(dt: float) -> void:
	var v := _schwenk()
	var tempo := deg_to_rad(kfov) * 0.9
	kw += Vector2(-v.x, -v.y) * tempo * dt
	if g.dev_mode == "":
		var mv := Input.get_last_mouse_velocity()
		kw += Vector2(-mv.x, -mv.y) * dt * deg_to_rad(kfov) / 900.0 * float(g.settings.v.get("sens", 1.0) if g.settings else 1.0)
	kw.x = clampf(kw.x, -0.82, 0.72)
	kw.y = clampf(kw.y, -0.92, -0.10)
	kam.fov = lerpf(kam.fov, kfov, minf(1.0, dt * 8.0))
	kam.rotation = Vector3(kw.y, PI + kw.x, 0)
	rest -= dt
	spruch_t -= dt
	if spruch_t <= 0.0:
		spruch = ""
	_stand(spruch)
	for d in leute:                                             # herumlaufen
		d.t -= dt
		var n: Npc = d.n
		if d.t <= 0.0 and is_instance_valid(n):
			d.t = rng.randf_range(5.0, 11.0)
			var w := rng.randf() * TAU
			var q: Vector2 = d.p + Vector2(cos(w), sin(w)) * rng.randf_range(1.0, 4.0)
			if d.art == "see":
				q = d.p + Vector2(rng.randf_range(-1.5, 1.5), rng.randf_range(-0.6, 0.6))
			n.go([_boden(q)], 2.6 if d.art in ["kuerbis", "wald"] else 1.3)
	sicht.queue_redraw()
	if rest <= 0.0 or erwischt >= 3:
		fertig = true

func _im_kreuz() -> int:
	var best := -1
	var d0 := 90.0
	for i in leute.size():
		var n: Npc = leute[i].n
		if not is_instance_valid(n) or leute[i].erwischt:
			continue
		var p := n.global_position + Vector3(0, 0.8, 0)
		if kam.is_position_behind(p):
			continue
		var d := kam.unproject_position(p).distance_to(_mitte())
		if d < d0:
			d0 = d
			best = i
	return best

func melden() -> void:
	if not am_gelaende or fertig:
		return
	var i := _im_kreuz()
	if i < 0:
		spruch = "Das ist ein Busch." if rng.randf() < 0.5 else "Da ist niemand. NOCH nicht."
		spruch_t = 2.5
		g.audio.play("click", -12.0, 0.6)
		return
	var d: Dictionary = leute[i]
	if d.art == "":
		falsch += 1
		rest -= 8.0
		spruch = ["Der steht da nur. Verdächtig. Aber nicht verboten.", "Die liest. Ein BUCH. Muss man wohl durchgehen lassen.", "Falscher Alarm. Acht Sekunden verloren."].pick_random()
		g.audio.play("fail", -14.0, 1.3)
	else:
		d.erwischt = true
		erwischt += 1
		spruch = "%s %s" % SUENDER[d.art]
		g.audio.play("stempel", -5.0)
		if d.ps:
			d.ps.emitting = false
		(d.n as Npc).go([_boden(Vector2(0, -30))], 5.0)
	spruch_t = 4.0

func _malen_a() -> void:
	var m := _mitte()
	var c := Color(0.06, 0.05, 0.04, 0.75)
	for q in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		sicht.draw_line(m + q * 26.0, m + q * _radius(), c, 1.4, true)
	sicht.draw_arc(m, 60.0, 0, TAU, 64, c, 1.4, true)
	for i in range(1, 9):
		sicht.draw_line(m + Vector2(i * 40.0, -5), m + Vector2(i * 40.0, 5), c, 1.2, true)
		sicht.draw_line(m + Vector2(-i * 40.0, -5), m + Vector2(-i * 40.0, 5), c, 1.2, true)

# ---------------- Sternkarte ----------------
func _tafel() -> void:
	var b := buch()
	var s := "[center][b]Tabula Stellarum Hogwartensis[/b][/center]\n"
	for id in FOLGE:
		s += "%s  →  %s\n" % [BILDER[id][0], "[b]„%s“[/b]" % String(b.namen[id]).trim_suffix(".") if (b.namen as Dictionary).has(id) else "[i]noch leer[/i]"]
	s += "\n[i]%s[/i]" % ("Vollständig. Und kein einziger davon ist im Lehrbuch." if (b.namen as Dictionary).size() >= FOLGE.size() else "Eingetragen wird nachts, mit Professor Sinistra.")
	await g.choose("Die Sternkarte", ["Zusammenrollen"], s)

# Filchs eigene Sternkarte hängt ab dem ersten Bild im Büro (Wand hinter der Werkbank) und wächst mit jedem Namen
const WAND := Vector3(-2.45, Annex.Y0 + 1.82, -59.03)
var plakat: Node3D
var plakat_v: SubViewport

func _plakat() -> void:
	var b := buch()
	if an == null or (b.namen as Dictionary).is_empty():
		return
	if plakat == null:
		plakat = Node3D.new()
		an.add_child(plakat)
		plakat.global_position = WAND
		plakat.rotation.y = PI
		plakat_v = SubViewport.new()
		plakat_v.size = Vector2i(1024, 768)
		plakat.add_child(plakat_v)
		var c := Control.new()
		c.size = Vector2(1024, 768)
		c.draw.connect(_plakat_malen.bind(c))
		plakat_v.add_child(c)
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(1.52, 1.14)
		q.mesh = qm
		var m := StandardMaterial3D.new()
		m.albedo_texture = plakat_v.get_texture()
		m.roughness = 0.85
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
		q.material_override = m
		q.position.z = 0.02
		plakat.add_child(q)
		for l in [[Vector3(0, 0.59, 0.02), Vector3(1.64, 0.06, 0.05)], [Vector3(0, -0.59, 0.02), Vector3(1.64, 0.06, 0.05)], [Vector3(-0.79, 0, 0.02), Vector3(0.06, 1.24, 0.05)], [Vector3(0.79, 0, 0.02), Vector3(0.06, 1.24, 0.05)]]:
			var k := MeshInstance3D.new()
			k.mesh = HdMat.box(l[1], 0.008)
			k.position = l[0]
			k.material_override = HdProps.material("Holz_Balken")
			plakat.add_child(k)
	(plakat_v.get_child(0) as Control).queue_redraw()
	plakat_v.render_target_update_mode = SubViewport.UPDATE_ONCE

func _plakat_malen(c: Control) -> void:
	c.draw_rect(Rect2(0, 0, 1024, 768), Color(0.035, 0.05, 0.12))
	var r2 := RandomNumberGenerator.new()
	r2.seed = 12
	for i in 420:
		var h := r2.randf()
		c.draw_circle(Vector2(r2.randf_range(18, 1006), r2.randf_range(70, 750)), 0.6 + h * h * 1.3, Color(0.7, 0.76, 0.9, 0.25 + 0.45 * h), true, -1.0, true)
	var gold := Color(0.86, 0.70, 0.36)
	c.draw_rect(Rect2(12, 12, 1000, 744), gold, false, 2.5)
	var f: Font = g.ui.font_i
	c.draw_string(f, Vector2(0, 54), "Der Himmel über Hogwarts, berichtigt von A. Filch", HORIZONTAL_ALIGNMENT_CENTER, 1024, 32, gold)
	var namen: Dictionary = buch().namen
	for i in FOLGE.size():
		var id: String = FOLGE[i]
		var o := Vector2(132 + (i % 4) * 253, 158 + (i / 4) * 225)
		if not namen.has(id):
			c.draw_string(f, o + Vector2(-115, 12), "?", HORIZONTAL_ALIGNMENT_CENTER, 230, 40, Color(gold, 0.28))
			continue
		var q: Dictionary = SterneDaten.BILDER[id]
		var gr := 68.0
		for l in q.k:
			c.draw_line(o + q.p[l[0]] * gr, o + q.p[l[1]] * gr, Color(gold, 0.75), 1.8, true)
		for k in (q.p as Array).size():
			c.draw_circle(o + q.p[k] * gr, clampf(5.4 - 0.9 * float(q.h[k]), 2.2, 5.6), Color(1.0, 0.96, 0.84), true, -1.0, true)
		c.draw_multiline_string(f, o + Vector2(-118, 98), String(namen[id]).trim_suffix("."), HORIZONTAL_ALIGNMENT_CENTER, 236, 19, 2, Color(0.95, 0.91, 0.80))
