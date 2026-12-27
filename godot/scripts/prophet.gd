# Der Tagesprophet, Hogwarts-Ausgabe: Am Morgen liegt die Zeitung vor der Bürotür. Schlagzeile und Meldungen kommen aus dem, was gestern
# wirklich passiert ist – nur eben so, wie Rita Kimmkorn es sieht. Das Foto ist echt (klein mitgeschnitten) und bewegt sich.
class_name Prophet
extends Node

const PLATZ := Vector3(0.62, Annex.Y0, -60.1)
const BILDER := 10                 # Einzelbilder je Foto
const TAKT := 0.13
const GR := Vector2i(400, 250)
# wie gern die Zeitung das druckt
const WERT := { "erm": 2, "conf": 3, "rep": 2, "wisch": 1, "maus": 2, "katze": 1, "ko": 5, "fisch": 4, "besen": 4, "stern": 4, "schach": 5, "rohr": 5, "zettel": 4, "platten": 4 }
const UNTER := {
	"erm": ["Hausmeister F. (laut) im Gespräch mit der Jugend.", "Zeigt gern mit dem Finger: Argus F."],
	"conf": ["Beschlagnahmt: alles, was Freude macht.", "F. mit fremdem Eigentum."],
	"rep": ["Repariert er, oder macht er kaputt? Unser Foto lässt es offen."],
	"wisch": ["F. und sein Mopp. Freunde sprechen von einer Beziehung."],
	"maus": ["Die Bestie von Hogwarts bei der Arbeit. (Gemeint ist die Katze.)"],
	"katze": ["Zärtlich nur zu einer: Argus F."],
	"ko": ["Kurz danach fiel er um."],
	"fisch": ["Petri Heil. Der Fisch möchte anonym bleiben."],
	"besen": ["Er fliegt. Die Redaktion hat dreimal nachgesehen."],
	"stern": ["Schaut in den Himmel: F. Der Himmel schaut weg."],
	"schach": ["Matt. Beide."],
	"rohr": ["Bis zum Bauch im Skandal."],
	"zettel": ["„Ihren Zettel!“ – F. am Tor."],
	"platten": ["Tischlein, deck dich: F. in der Küche."],
	"": ["Archivbild. Er sah schon immer so aus."],
}
# day_done-Schlüssel -> [Schlagzeile, Vorspann]
const TITEL := [
	["fall", "MOPP STATT MAGIE: HAUSMEISTER LÖST FALL", "Das Ministerium brauchte für vergleichbare Fälle zuletzt sechs Jahre und zwei Unschuldige. Er brauchte einen Nachmittag und eine Katze."],
	["ht", "TURNIER DER EIMER", "Drei Schulen, drei Hausmeister, ein Schnurrbart. „Es wurde sauber gekämpft“, so ein Augenzeuge. Dann lachte er lange."],
	["peeves_boss", "POLTERGEIST BESIEGT – VON EINEM SQUIB", "Jahrhundertelang scheiterten die größten Zauberer der Schule. Peeves selbst spricht von „einem schlechten Tag und zu viel Seife“."],
	["bt_schnatz", "SENSATION: FILCH FÄNGT SCHNATZ", "Drei Vereine haben sich gemeldet. Zwei davon wollten nur wissen, ob das stimmt."],
	["auto_f", "GEISTERFAHRER AM SEE", "Ein hellblaues Muggelauto, ein Mann mit Laterne am Steuer und eine Katze, die lenkte. Anwohner sind besorgt. Es gibt keine Anwohner."],
	["bt", "FLIEGENDER HAUSMEISTER GESICHTET", "Augenzeugen dachten zuerst an eine sehr große Fledermaus. Professor Snape bestreitet jede Verwandtschaft."],
	["tor", "WER KOMMT NOCH REIN?", "Er liest jeden Zettel zweimal und glaubt keinem. Gestern stand am Tor von Hogwarts der strengste Mann des Landes."],
	["stern", "NEUES STERNBILD ENTDECKT", "Es steht südlich des Drachen und sieht aus wie ein Mopp. Die Astronomische Gesellschaft bittet, das zurückzunehmen."],
	["fuehrung", "HOGWARTS ZUM ANFASSEN", "Führungen durch das Schloss, geleitet von einem Mann, der Kinder nicht mag. Die Kinder lieben ihn. Experten sind ratlos."],
	["chor", "BLECH SINGT, HAUSMEISTER WEDELT", "Vier Rüstungen und ein Mann mit Stock. Celestina Warbeck spricht von „ernster Konkurrenz“. Dann lachte sie. Dann nicht mehr."],
	["schach", "MARMORKÖNIG GIBT AUF", "Er habe „noch nie einen Gegner gehabt, der zwischen den Zügen staubwischt“. Der König nimmt eine Auszeit."],
	["rohr", "HOGWARTS UNTER WASSER", "Und mittendrin ein Mann mit Rohrzange. „Es tropft nicht“, sagt er. Es tropfte auf unseren Notizblock."],
	["ku_dienst", "HAUSMEISTER IN DER KÜCHE", "Zwölf Platten, drei Minuten, kein einziges Haar. Die Hauselfen sprechen von einem Wunder. Einer weint noch."],
	["an_freund", "DER MANN, DER DEN KRAKEN FÜTTERT", "Zwei Einzelgänger, ein See. Ist es Freundschaft? Der Krake wollte sich nicht äußern, winkte aber."],
	["an_n", "SKANDAL AM SEE: ER ANGELT!", "In der Dienstzeit? Auf wessen Kosten? Und warum sieht er dabei so zufrieden aus? Eine Untersuchung ist überfällig."],
	["sprechtag", "ELTERN PACKEN AUS", "„Er hat gesagt, mein Sohn sei eine Heimsuchung“, so eine Mutter. „Endlich sagt es mal jemand.“"],
	["nachsitzen", "VIER KINDER, EIN EIMER", "Schwarze Pädagogik oder endlich saubere Böden? Unsere Leser sind gespalten. Die Böden nicht."],
	["ho", "NOCH EINE REGEL!", "Sie hängt seit gestern an der Wand. Niemand hat sie verstanden. Alle haben Angst davor. Sie gilt."],
	["schiri", "SCHIEDSRICHTER OHNE BESEN", "Er pfiff das Spiel vom Boden aus. Beide Mannschaften fordern Wiederholung, Entschädigung und seinen Kopf."],
	["kwik", "RAUCH AUS DEM HAUSMEISTERBÜRO", "Fernkurs, Lektion eins: Funken. Die gute Nachricht: Es gab welche. Die schlechte: am Ärmel."],
	["kb_sieg", "KATZENKRIEG IM KORRIDOR", "Fell flog, Rüstungen fielen. Am Ende saß nur noch eine da und putzte sich. Das rote Tier verlangt eine Revanche."],
	["strafarbeit", "NACHTS IM WALD!", "Mit Kindern! Bei Dunkelheit! Unter Spinnen! „Es sind doch alle wieder da“, sagt der Verantwortliche. Er wirkte enttäuscht."],
	["schnee", "HAUSMEISTER LACHT", "Es dauerte zwei Sekunden und geschah beim Schneeballwerfen. Er selbst spricht von Husten. Wir haben Zeugen."],
	["halle", "KARTOFFELBREI AN DER DECKE", "Beim Festessen kam es zu Szenen. Und zu Soße. Der Mann mit der Leiter wollte sich nicht äußern. Laut."],
	["suess", "ERWISCHT IM HONIGTOPF", "„Eine Kontrolle“, sagt er. Mit vollem Mund. Mit Karamell."],
	["zonko", "ER KAUFTE BEI ZONKO", "Ausgerechnet er! Der Verkäufer hat die Quittung gerahmt."],
]
const VORFALL := {
	"niffler": ["NIFFLER-ALARM!", "Ein kleines Tier, ein großer Schlüsselbund und ein sehr lauter Mann. Der Schmuck unserer Reporterin bleibt verschwunden."],
	"kroeten": ["ZEHN KRÖTEN, EIN EIMER", "Neville L. (Name der Redaktion bekannt) weist jede Schuld von sich und eine Kröte aus der Tasche."],
	"wichtel": ["BLAUE GEFAHR", "Wichtel im Korridor! Ein früherer Lehrer schwört, er hätte es allein geschafft. Er weiß nur nicht mehr, was."],
	"flut": ["LAND UNTER IN HOGWARTS", "Das Wasser stand kniehoch. Die Katze stand auf dem Hausmeister. Der Hausmeister stand im Weg."],
	"buecher": ["BUCH BEISST LESER", "Endlich ein Grund, NICHT zu lesen, sagen Schüler. Der Hausmeister streichelte es am Rücken. Es schnurrte."],
}
const LEER := [["NICHTS PASSIERT", "Ein ganzer Tag in Hogwarts ohne Vorfall. Experten sind alarmiert. „Das ist die Ruhe davor“, sagt ein Mann mit Mopp."], ["IST ER ÜBERHAUPT NÖTIG?", "Unsere Reporterin beobachtete den Hausmeister einen Tag lang. Er beobachtete zurück. Es wurde sehr still."],
	["STAUB IN HOGWARTS?", "Ein Leser will auf einem Fensterbrett ein Korn gefunden haben. Der Hausmeister verlangt Name, Haus und Uhrzeit."]]
const KLEIN := ["[b]Suche[/b] linken Socken. Belohnung: der rechte. A. D., Turm.", "[b]Verkaufe[/b] Kessel, kaum explodiert.", "[b]Biete[/b] Nachhilfe in Wahrsagen. Sie wissen, wann und wo.", "[b]Katzenbrei[/b], 40 Dosen, Abgabe wegen Trennung (von der Katze).", "[b]Unsichtbarer Umhang[/b] zu verkaufen. Besichtigung schwierig.",
	"[b]Gebrauchter Zauberstab[/b], links gewickelt, spuckt.", "[b]Wer hat meinen Drachen gesehen?[/b] Rufname Norbert. Bitte nicht rufen. R. H.", "[b]Gebiss gefunden[/b], See, Nordufer. Es lächelt.", "[b]Tausche[/b] Poltergeist gegen fast alles.", "[b]Spiegel[/b], frech, umständehalber abzugeben. „Endlich!“ – der Spiegel",
	"[b]Chor der Rüstungen[/b] sucht Bass. Eigener Helm erwünscht.", "[b]Alraune[/b], stubenrein, laut. Nur an Schwerhörige.", "[b]Er[/b], 60, Geist, sucht Sie, Geist, für gemeinsames Durchdiewandgehen.", "[b]Achtung![/b] Der Artikel über meinen Mann war erfunden. Er ist SCHLIMMER. M. W.", "[b]Mopp[/b] gesucht. Gute Hände. Keine Schüler."]
const HOROSKOP := ["Der Mars steht im Eimer. Meiden Sie Treppen, vor allem die, die sich bewegen.", "Venus lächelt. Nicht Ihnen, aber sie lächelt.", "Ein Fremder bringt Schlamm. Und dann noch dreihundert Fremde.", "Heute gelingt alles. Anderen.", "Hüten Sie sich vor Männern mit halbmondförmigen Brillen, die Bonbons anbieten.", "Eine alte Bekannte denkt an Sie. Sie hat vier Beine und Hunger.",
	"Saturn rät zu festen Schuhen.", "Sie werden etwas finden. Es klebt.", "Der Mond ist voll. Der Lehrer für Verteidigung heute auch nicht da? Zufall.", "Reden Sie heute mit jemandem. Rüstungen zählen."]
const LESER := ["„Er hat meinen Enkel angeschrien. Seitdem räumt der auf. Was kostet das im Monat?“ Augusta L.", "„Früher war mehr Kette.“ Name unleserlich, Tinte grün", "„Ich finde die Berichte über diesen Mann einseitig. Die andere Seite kenne ich auch. Sie ist nicht besser.“ S. S., Kerker", "„Wann kommt wieder etwas über MICH?“ G. L., St.-Mungo-Hospital, Station 49", "„Miau.“ (Zuschrift mit Pfotenabdruck, ungekürzt)", "„Schreibt mal was über Peeves! Peeves ist TOLL! Unterschrift: nicht Peeves“", "„Wer Kuchen will: Donnerstag. Zähne mitbringen.“ R. H."]
const KRITZEL := ["LÜGE!", "Stimmt nicht!!", "Wer hat das FOTOGRAFIERT?", "Ich verlange eine GEGENDARSTELLUNG.", "Papier: brauchbar. Inhalt: Katzenklo.", "Die KIMMKORN schon wieder!", "Na ja. Der Mopp ist gut getroffen."]

static var fotos: Array = []        # aktuelle Aufnahme des Tages (ImageTexture)
static var foto_art := ""
static var foto_wert := 0
static var umgefallen := false
static var heute: Array = []        # Fotos der heutigen Zeitung (nicht im Spielstand, dann Archivbild)
static var da: Prophet

var g
var vp: SubViewport
var cam: Camera3D
var zeitung: Node3D
var it = null
var ruhe := 0.0
var laeuft := false

func setup(game) -> void:
	g = game
	da = self
	name = "Prophet"
	vp = SubViewport.new()
	vp.size = GR
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(vp)
	cam = Camera3D.new()
	cam.fov = 46.0
	cam.cull_mask = 0xFFFFF & ~(1 << 19)
	vp.add_child(cam)
	fotos = []
	foto_art = ""
	foto_wert = 0
	umgefallen = false
	if int(_ausgabe(g).get("tag", -1)) == int(g.day):
		_hinlegen()

static func _ausgabe(g) -> Dictionary:
	return g.ruf.wege.get("tp", {}) if g.ruf else {}

func _exit_tree() -> void:
	if da == self:
		da = null

func _process(dt: float) -> void:
	ruhe -= dt

# Bilanz meldet, dass gerade etwas passiert ist
static func melde(k: String) -> void:
	if k == "ko":
		umgefallen = true
	if da == null or not is_instance_valid(da) or not WERT.has(k):
		return
	da._knips(k)

func _knips(k: String) -> void:
	var w: int = WERT[k]
	if laeuft or ruhe > 0.0 or w < foto_wert or (w == foto_wert and randf() < 0.6) or g.in_cine or g.active != g.filch or not g.state == "play":
		return
	if DisplayServer.get_name() == "headless":
		foto_art = k
		foto_wert = w
		return
	laeuft = true
	ruhe = 25.0
	var f: Vector3 = g.filch.global_position
	var hv: Viewport = g.get_viewport()
	vp.world_3d = hv.world_3d
	vp.msaa_3d = hv.msaa_3d            # gleiche Einstellungen: keine neuen Shader, kein Ruckeln
	vp.screen_space_aa = hv.screen_space_aa
	vp.use_debanding = hv.use_debanding
	# schräg von vorn, dort wo Platz ist
	var best := Vector3.INF
	var bw := 0.0
	var sp: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	for a in [0.6, -0.6, 1.1, -1.1, 0.0, 1.7, -1.7]:
		var r := Vector3(sin(g.filch.yaw + a), 0, cos(g.filch.yaw + a))
		var von := f + Vector3(0, 1.35, 0)
		var q := PhysicsRayQueryParameters3D.create(von, von + r * 3.0, 1)
		var h := sp.intersect_ray(q)
		var l: float = 3.0 if h.is_empty() else von.distance_to(h.position)
		if l > bw + 0.3:
			bw = l
			best = von + r * (l - 0.25) + Vector3(0, 0.15, 0)
	if bw < 1.2:
		laeuft = false
		return
	if g.world_env and g.world_env.environment:      # gleiche Stimmung, aber ohne die teuren Effekte
		var e: Environment = g.world_env.environment.duplicate()
		if e.sdfgi_enabled:
			e.ambient_light_energy *= 0.35       # ohne Rückprall-Licht wären Innenräume sonst zu hell
		e.sdfgi_enabled = false
		e.volumetric_fog_enabled = false
		e.ssil_enabled = false
		e.ssao_enabled = false
		e.ssr_enabled = false
		e.glow_enabled = false
		cam.environment = e
	cam.look_at_from_position(best, f + Vector3(0, 1.15, 0))
	var neu: Array = []
	for i in BILDER:
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		if not is_inside_tree():
			return
		var im := vp.get_texture().get_image()
		if im == null or im.is_empty():
			break
		neu.append(ImageTexture.create_from_image(im))
		await get_tree().create_timer(TAKT).timeout
		if not is_inside_tree():
			return
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if neu.size() == BILDER:
		fotos = neu
		foto_art = k
		foto_wert = w
	laeuft = false

# wird aufgerufen, BEVOR der neue Tag beginnt (day_done ist noch voll)
static func drucken(g) -> void:
	if g.ruf == null or int(g.chapter) < 3 or int(g.chapter) > 10:
		return
	var titel: Array = []
	var va := String(g.day_done.get("vf_art", ""))
	var alt: String = _ausgabe(g).get("titel", "")
	if VORFALL.has(va) and g.day_done.has("vorfall"):
		titel.append(VORFALL[va])
	for t in TITEL:
		if g.day_done.has(t[0]):
			titel.append([t[1], t[2]])
	if umgefallen:
		titel.push_front(["HAUSMEISTER FÄLLT UM", "Er stand. Dann stand er nicht mehr. Madam Pomfrey spricht von Erschöpfung, wir sprechen von einem Muster."])
	if titel.is_empty():
		titel.append(LEER.pick_random())
	var neu := titel.filter(func(t): return t[0] != alt)
	if not neu.is_empty():
		titel = neu
	var kl := KLEIN.duplicate()
	kl.shuffle()
	g.ruf.wege["tp"] = { "tag": int(g.day) + 1, "titel": titel[0][0], "text": titel[0][1], "zweit": titel[1] if titel.size() > 1 else [], "klein": kl.slice(0, 4), "horoskop": HOROSKOP.pick_random(), "leser": LESER.pick_random(),
		"kritzel": KRITZEL.pick_random(), "unter": (UNTER.get(foto_art if not fotos.is_empty() else "", UNTER[""]) as Array).pick_random(), "jahr": 1991 + { 3: 0, 4: 0, 5: 1, 6: 2, 7: 3, 8: 4, 9: 5, 10: 6 }.get(int(g.chapter), 0), "gelesen": false }
	heute = fotos
	fotos = []
	foto_art = ""
	foto_wert = 0
	umgefallen = false
	if da != null and is_instance_valid(da):
		da._hinlegen()

func _hinlegen() -> void:
	if zeitung == null:
		zeitung = Node3D.new()
		add_child(zeitung)
		var mi := MeshInstance3D.new()
		mi.mesh = HdMat.box(Vector3(0.30, 0.018, 0.40), 0.006)
		mi.material_override = HdProps.material("Zeitungspapier")
		zeitung.add_child(mi)
		var q := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2(0.285, 0.385)
		q.mesh = pm
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://assets/bilder/tagesprophet.jpg")
		m.roughness = 0.95
		q.material_override = m
		q.position.y = 0.0195 * 0.5
		zeitung.add_child(q)
		zeitung.position = PLATZ + Vector3(0, 0.012, 0)
		zeitung.rotation.y = -0.5
	zeitung.visible = true
	if it == null:
		it = g.add_interact({ "pos": PLATZ, "r": 1.0, "who": "filch", "immer": true, "extra": true, "rang": 0.4, "label": "Tagesprophet lesen", "on_done": lesen })

func lesen() -> void:
	var a: Dictionary = _ausgabe(g)
	if a.is_empty() or g.ui.choice_panel != null:
		return
	var ui: GameUI = g.ui
	g.control_lock = true
	g.audio.play("paper")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var pa := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.86, 0.82, 0.72)
	st.border_color = Color(0.45, 0.40, 0.30)
	st.set_border_width_all(1)
	st.set_content_margin_all(26)
	st.shadow_color = Color(0, 0, 0, 0.55)
	st.shadow_size = 22
	pa.add_theme_stylebox_override("panel", st)
	ui.place(pa, Control.PRESET_CENTER, -600, -425, 600, 425)
	ui.full.add_child(pa)
	ui.choice_panel = pa
	pa.pivot_offset = Vector2(600, 425)
	pa.rotation = -0.012
	var alt_f: Font = load("res://fonts/IMFellEnglish.woff")
	var alt_i: Font = load("res://fonts/IMFellEnglish-Italic.woff")
	var tinte := Color(0.10, 0.085, 0.07)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	pa.add_child(v)
	var kopf: Label = ui.lbl(66, tinte, alt_f)
	kopf.text = "Der Tagesprophet"
	kopf.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(kopf)
	v.add_child(_linie(3))
	var zeile: Label = ui.lbl(18, tinte, alt_i)
	zeile.text = "Hogwarts-Ausgabe   ·   %d   ·   Nr. %d   ·   Preis: 1 Knut (für Hausmeister: 2)" % [a.jahr, 4000 + int(a.tag)]
	zeile.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(zeile)
	v.add_child(_linie(1))
	var gross: Label = ui.lbl(46 if String(a.titel).length() < 30 else 38, tinte, ui.font_b)
	gross.text = a.titel
	gross.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(gross)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 24)
	v.add_child(h)
	var li := VBoxContainer.new()
	li.custom_minimum_size.x = 640
	li.add_theme_constant_override("separation", 6)
	h.add_child(li)
	var rahmen := PanelContainer.new()
	var rs := StyleBoxFlat.new()
	rs.bg_color = Color(0.12, 0.11, 0.10)
	rs.set_content_margin_all(5)
	rahmen.add_theme_stylebox_override("panel", rs)
	li.add_child(rahmen)
	var bild := TextureRect.new()
	bild.custom_minimum_size = Vector2(630, 394)
	bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bild.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var sh := ShaderMaterial.new()
	sh.shader = Shader.new()
	sh.shader.code = "shader_type canvas_item;\nfloat h(vec2 p){return fract(sin(dot(p,vec2(12.9,78.2)))*43758.5);}\nvoid fragment(){ vec3 c=texture(TEXTURE,UV).rgb; float l=dot(c,vec3(.3,.59,.11)); l=pow(clamp(l*1.45,0.,1.),.8); l=smoothstep(.02,.98,l); l+=(h(floor(UV*vec2(400.,250.))+floor(TIME*8.))-.5)*.09; vec2 q=UV-.5; l*=1.-dot(q,q)*.9; COLOR=vec4(mix(vec3(.09,.075,.06),vec3(.90,.86,.76),clamp(l,0.,1.)),1.); }"
	bild.material = sh
	var fo: Array = heute
	bild.texture = fo[0] if not fo.is_empty() else ui.portraits.get("filch")
	rahmen.add_child(bild)
	var bu: Label = ui.lbl(17, tinte, ui.font_i)
	bu.text = a.unter
	li.add_child(bu)
	li.add_child(_text(20, "[b]Von Rita Kimmkorn.[/b] " + a.text))
	var re := VBoxContainer.new()
	re.custom_minimum_size.x = 470
	re.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	re.add_theme_constant_override("separation", 7)
	h.add_child(re)
	if not (a.zweit as Array).is_empty():
		re.add_child(_text(18, "[b][font_size=23]%s[/font_size][/b]\n%s" % [a.zweit[0], a.zweit[1]]))
		re.add_child(_linie(1))
	re.add_child(_text(18, "[b][font_size=22]Ihr Horoskop[/font_size][/b]\n%s" % a.horoskop))
	re.add_child(_linie(1))
	re.add_child(_text(17, "[b][font_size=22]Kleinanzeigen[/font_size][/b]\n%s" % "\n".join((a.klein as Array).slice(0, 4 if (a.zweit as Array).is_empty() else 3))))
	re.add_child(_linie(1))
	re.add_child(_text(18, "[b][font_size=22]Leserbriefe[/font_size][/b]\n[i]%s[/i]" % a.leser))
	var kr: Label = ui.lbl(34, Color(0.68, 0.08, 0.05), load("res://fonts/Caveat-Bold.woff"))
	kr.text = a.kritzel
	kr.rotation = -0.09
	kr.position = Vector2(680, 690)
	var frei := Control.new()
	frei.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pa.add_child(frei)
	frei.add_child(kr)
	var st2 := { "zu": false }
	var zu: Button = ui.button("Katzenklo auslegen", "")
	zu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	zu.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
	zu.pressed.connect(func(): st2.zu = true)
	v.add_child(zu)
	zu.call_deferred("grab_focus")
	pa.set_meta("pflicht", true)
	var t := 0.0
	while not st2.zu:
		await get_tree().process_frame
		t += get_process_delta_time()
		if fo.size() > 1:           # hin und her, wie Zauberfotos eben
			var n := fo.size() * 2 - 2
			var i := int(t / TAKT) % n
			bild.texture = fo[i if i < fo.size() else n - i]
	pa.queue_free()
	ui.choice_panel = null
	g.audio.play("paper", -4.0, 0.8)
	g.control_lock = false
	if not a.gelesen:
		a.gelesen = true
		g.erfolge.zaehl("prophet")

func _linie(d: int) -> ColorRect:
	var c := ColorRect.new()
	c.color = Color(0.12, 0.10, 0.08)
	c.custom_minimum_size = Vector2(0, d)
	return c

func _text(gr: int, t: String) -> RichTextLabel:
	var r: RichTextLabel = g.ui.rich(gr, Color(0.10, 0.085, 0.07))
	r.fit_content = true
	r.scroll_active = false
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.text = t
	return r
