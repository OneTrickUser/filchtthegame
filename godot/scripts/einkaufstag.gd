# Einkaufstag: Bonusgeschichte aus dem Hauptmenü. 31. August 1993, ein Tag vor Schulbeginn: McGonagall schickt Filch mit Liste
# und Verliesschlüssel in die Winkelgasse. Fahrender Ritter, Gringotts, feilschen, bissige Bücher, die Zwillinge beschatten,
# und eine Tür, hinter der jemand sitzt, der auch nicht zaubern kann. Schreibt NIE den Spielstand der Geschichte.
class_name Einkaufstag
extends RefCounted

const BUDGET := 40
# Händler: Preis, Untergrenze, Wirkung der Mittel [Nachlass, Laune] und was sie dazu sagen
const HANDEL := {
	"kessel": { "npc": "w_kessel", "wer": "potage", "laden": "kessel", "ware": "Putzkessel, Zinn, Größe 6", "preis": 16, "min": 9, "laune": 4,
		"gruss": "Kessel! Kupfer, Messing, Zinn, Silber! Selbstumrührend! Faltbar! Was darf's sein, der Herr?", "wunsch": "Einen Eimer.", "nein": "Das ist ein KESSELLADEN.", "dann": "Dann einen Kessel, der so tut, als wär er ein Eimer.",
		"schnauben": [1, 1, "Ist der Herr erkältet?"], "makel": [3, 1, "Eine Delle? Das ist ein … GRIFF. Für den Daumen. Na schön."], "katze": [2, 1, "Raus aus dem Messing! Die SCHLÄFT da ja drin! … Gut, GUT, ich geh runter!"], "gehen": [3, 1, "Halt, halt, halt! Wer wird denn gleich?"],
		"kauf": "Mit Schmackes verkauft! Und nicht drin kochen, wenn vorher der Mopp drin war." },
	"eule": { "npc": "w_eulop", "wer": "eulop", "laden": "eule", "ware": "Eulenfutter, 3 Säcke", "preis": 10, "min": 5, "laune": 3,
		"gruss": "Psst. Die Schleiereulen schlafen. Was brauchen Sie?", "wunsch": "Futter. Für vierhundert Eulen, die auf MEINE Treppen machen.", "nein": "Dann füttern Sie sie weniger.", "dann": "Das hab ich auch vorgeschlagen. Schriftlich.",
		"schnauben": [1, 1, "Pssst! Sie wecken Archibald!"], "makel": [2, 1, "Da ist eine Maus drin? Das ist die ZUTAT."], "katze": [1, 3, "EINE KATZE! IN EINEM EULENLADEN! SIND SIE NOCH GANZ—"], "gehen": [3, 1, "Warten Sie. Der Sack ist hinten aufgerissen. Den kriegen Sie billiger."],
		"kauf": "Danke. Leise die Tür. LEISE." },
	"putz": { "npc": "w_skower", "wer": "skower", "laden": "putz", "ware": "Mrs. Skowers Allzweck-Magische-Sauerei-Entferner, Kanister", "preis": 12, "min": 6, "laune": 5,
		"gruss": "Nur herein, nur herein! Aber ABTRETEN!", "wunsch": "… Sie haben „Abtreten“ gesagt.", "nein": "Selbstverständlich. Dreimal links, dreimal rechts.", "dann": "Gnädige Frau. Ich glaube, ich bin zu Hause.",
		"schnauben": [1, 1, "Staub? Hier? Wo?! WO?!"], "makel": [1, 2, "Ein FLECK? Auf MEINEM Kanister? Mein Herr, das ist das ETIKETT."], "katze": [3, 0, "Oh! Die putzt sich ja VON SELBST. Vorbildlich. Für das Tier geh ich runter."], "gehen": [2, 1, "Sie haben an der Tür noch mal abgetreten. Beim RAUSgehen. Kommen Sie zurück, Sie Goldstück."],
		"kauf": "Einmal wischen, und selbst Doxys sehen sich darin. Beehren Sie uns wieder. Sauber." },
	"apotheke": { "npc": "g_schrubb", "wer": "jigger", "laden": "apotheke", "ware": "Flubberwurmschleim, ein Fass (Prof. Snape)", "preis": 9, "min": 5, "laune": 3,
		"gruss": "Der Schleim für Professor Snape. Er hat geschrieben, dass jemand kommt, der sich beschwert.", "wunsch": "Es riecht hier nach Fuß.", "nein": "Das ist der Fuß.", "dann": "…",
		"schnauben": [2, 1, "Nicht durch die Nase! Das Drachenleberpulver! Hören Sie auf, es ist ja gut!"], "makel": [1, 1, "Abgelaufen? Schleim läuft nicht AB. Er läuft nur."], "katze": [2, 1, "Nehmen Sie das Tier von den Aalaugen. Bitte. BITTE. Ein Galleon runter. Zwei."], "gehen": [1, 1, "Dann gehen Sie. Snape wird sich freuen. … Tun Sie mir das nicht an."],
		"kauf": "Aufrecht tragen. Und nicht anlächeln. Er mag das nicht." } }
const EIS := [["Zitrone und Bohnerwachs", "Ein Klassiker. Den hat noch nie jemand bestellt."], ["Salzhering (für die Katze)", "Mrs. Norris schleckt. Mrs. Norris schweigt. Mrs. Norris nickt."], ["Nichts. Nur sitzen", "„Sitzen kostet nichts“, sagt Fortescue. Filch sucht den Haken. Es gibt keinen."]]
const LEUTE := ["s1", "e_molly", "s4", "kid2", "e_xeno", "s6", "mum", "s2", "e_augusta", "s5", "e_granger", "kid3"]
const HALT_Z := [-54.0, -45.0, -37.6, -31.0, -26.5]          # hier bleiben die Zwillinge stehen und drehen sich um

var g
var gs: Gasse
var its: Array = []
var npcs := {}
var leute: Array = []
var gold := 0
var gekauft := {}                # Schlüssel → bezahlter Preis
var kakao := 100
var magen := 100
var buecher := 0
var zwillinge := 0               # 0 offen, 1 läuft, 2 gestellt, 3 entwischt
var prod := -1                   # Entscheidung bei Kwikzauber
var stab := false
var eis := false
var duell := 0
var blick := false
var uhr := 0.0
var buch_an := false
var _buecher: Array = []
var _meld := ""
var _mk := {}
var _takt: Timer
var schnell := false             # Test: Fahrten abkürzen

func _init(game) -> void:
	g = game

func run(_start := 0) -> void:
	gs = g.gasse
	g.ui.set_bonus("urlaub")
	g.make_portraits([["ollivander", "res://models/w_ollivander.glb", 0.08, 0.24], ["grip", "res://models/w_griphook.glb", 0.06, 0.24], ["kobold", "res://models/w_kobold.glb", 0.06, 0.24], ["stan", "res://models/w_stan.glb", 0.08, 0.24],
		["fortescue", "res://models/w_fortescue.glb", 0.08, 0.24], ["potage", "res://models/w_kessel.glb", 0.08, 0.25], ["eulop", "res://models/w_eulop.glb", 0.08, 0.24], ["skower", "res://models/w_skower.glb", 0.08, 0.24],
		["blotts", "res://models/w_blotts.glb", 0.08, 0.24], ["prod", "res://models/w_prod.glb", 0.08, 0.24], ["menagerie", "res://models/w_magie.glb", 0.08, 0.25], ["wirt", "res://models/w_tom.glb", 0.08, 0.24], ["jigger", "res://models/g_schrubb.glb", 0.08, 0.24]])
	while true:
		await _tag()

func _it(o: Dictionary) -> Dictionary:
	var i: Dictionary = g.add_interact(o)
	its.append(i)
	return i

func _weg(i: Dictionary) -> void:
	g.remove_interact(i)
	its.erase(i)

func _npc(key: String, datei: String, p: Vector3, yaw: float, nm := "") -> Npc:
	var n: Npc = g.make_npc(datei, p, yaw, "student" if datei.begins_with("kid") else "adult")
	n.base_yaw = yaw
	n.set_map(nm if nm != "" else "Leute", nm != "")
	npcs[key] = n
	return n

func _marke(key: String, p: Vector3, h := 3.0) -> void:
	_mk[key] = g.add_marker(p, h)

func _marke_weg(key: String) -> void:
	if _mk.has(key):
		g.remove_marker(_mk[key])
		_mk.erase(key)

func _bild() -> void:
	await g.get_tree().process_frame
	if g.state == "play" and not g.control_lock and not g.ui.dialog_active:
		uhr += minf(g.get_process_delta_time(), 0.05)

func _tafel(t: String) -> void:
	if t != _meld:
		_meld = t
		g.ui.set_objective(t)

func _leeren() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	for k in _mk.keys():
		_marke_weg(k)
	for n in npcs.values() + leute:
		if is_instance_valid(n):
			n.queue_free()
	npcs.clear()
	leute.clear()
	for b in _buecher:
		if is_instance_valid(b.n):
			b.n.queue_free()
	_buecher.clear()
	if is_instance_valid(_takt):
		_takt.queue_free()
	gold = 0; gekauft = {}; kakao = 100; magen = 100; buecher = 0; zwillinge = 0; prod = -1; stab = false; eis = false; duell = 0; blick = false; uhr = 0.0; buch_an = false; _meld = ""

func _setz(p: Vector3, yaw: float, katze := Vector3(0.9, 0, -0.5)) -> void:
	g.place_actor(g.filch, p + Vector3.UP * 0.05, yaw)
	g.place_actor(g.cat, p + Vector3.UP * 0.05 + Basis(Vector3.UP, yaw) * katze, yaw)
	g.set_camera_behind(g.filch)

# ---------------------------------------------------------------- Ablauf
func _tag() -> void:
	_leeren()
	g.control_lock = true
	g.ui.set_objective("")
	g.switch_actor(g.filch) if g.active != g.filch else null
	await _bus()
	_strasse_auf()
	await _hof()
	await _offen()
	await _ergebnis()

# ---------------------------------------------------------------- 1: Der Fahrende Ritter
func _bus() -> void:
	var ui: GameUI = g.ui
	var o := Gasse.LAND
	g._set_sky("night")
	g.audio.set_outdoors(true)
	var stan := _npc("stan", "w_stan", o + Vector3(-1.9, 0, 2.6), -PI / 2, "Stan Shunpike")
	stan.visible = false
	var wagen := HdProps.make("Ritterbus", o + Vector3(0.6, 0, 70.0), PI)
	gs.root.add_child(wagen)
	for i in wagen.mesh.get_surface_count():
		wagen.set_surface_override_material(i, HdMat.local(wagen.get_active_material(i)))
	var wl := OmniLight3D.new()
	wl.position = Vector3(0, 2.4, 0)
	wl.light_color = Color(1.0, 0.76, 0.46)
	wl.light_energy = 3.0
	wl.omni_range = 9.0
	wagen.add_child(wl)
	var sw := SpotLight3D.new()
	sw.position = Vector3(0, 1.0, 5.3)
	sw.rotation = Vector3(-0.06, PI, 0)
	sw.light_color = Color(1.0, 0.92, 0.75)
	sw.light_energy = 14.0
	sw.spot_range = 40.0
	sw.spot_angle = 34.0
	wagen.add_child(sw)
	var mond := OmniLight3D.new()
	mond.position = o + Vector3(-5.0, 4.5, 4.0)
	mond.light_color = Color(0.62, 0.72, 1.0)
	mond.light_energy = 1.6
	mond.omni_range = 14.0
	gs.root.add_child(mond)
	_setz(o + Vector3(-3.6, 0, 1.0), PI / 2, Vector3(0.8, 0, 0.2))
	g.cine_begin()
	g.cine_shot(o + Vector3(1.8, 1.7, 5.4), o + Vector3(-3.4, 1.3, 0.8), 46.0)
	await ui.fade(0.0, 0.8)
	ui.show_card("Bonusgeschichte", "Einkaufstag", "31. August 1993. Morgen kommen die Schüler. Heute kommt Filch. In die Winkelgasse.", 4.0)
	await g.cine_wait(4.4)
	await ui.say([
		["filch", "„Mr. Filch. Ein Kessel, Eulenfutter, Putzmittel, Schleim. Anbei der Verliesschlüssel. M. McGonagall.“"],
		["filch", "„P.S.: Es gibt VIERZIG Galleonen. Nicht einundvierzig.“"],
		["filch", "Und wie kommt man hin? Apparieren? Kann ich nicht. Flohpulver? Darf ich nicht mehr. Besen? HAB ich."],
		["erzaehler", "Filch streckt den Besen über den Straßenrand. Zum ersten Mal seit langem zittert der Arm nicht."]])
	g.audio.play("donner0", -2.0, 1.3)
	g.cine_shot(o + Vector3(-7.0, 2.1, -7.5), o + Vector3(-1.0, 1.9, 8.0), 58.0)
	var t := 0.0
	while t < 1.7 and not g.cine_skip:
		await g.get_tree().process_frame
		t += minf(g.get_process_delta_time(), 0.05)
		var f := clampf(t / 1.45, 0, 1)
		wagen.position.z = o.z + lerpf(70.0, 0.4, 1.0 - pow(1.0 - f, 3.0)) - sin(f * PI) * 0.0
		wagen.rotation.x = 0.05 * sin(clampf((t - 1.1) / 0.5, 0, 1) * PI)
	wagen.position.z = o.z + 0.4
	wagen.rotation.x = 0.0
	g.audio.play("quietsch", -2.0, 0.6)
	g.audio.play("clank", -6.0, 0.7)
	stan.visible = true
	g.cine_shot(o + Vector3(-5.6, 1.7, 5.0), o + Vector3(-2.4, 1.45, 1.6), 46.0)
	stan.face_point(g.filch.global_position)
	await ui.say([
		["stan", "Willkommen im Fahrenden Ritter, Nottransport für gestrandete Hexen und Zauberer. Einfach Zauberstab raus und einsteigen. Stan Shunpike mein Name, und ich bin—"],
		["stan", "Das is'n Besen."], ["filch", "Gut beobachtet."], ["stan", "Der Bus kommt aber nur bei'm Zauberstab."], ["filch", "Und trotzdem stehen Sie hier."],
		["stan", "… Elf Sickel. Für vierzehn gibt's Kakao."], ["filch", "Ich nehm den Kakao. Und die Katze fährt umsonst."], ["stan", "Die Katze guckt mich an."], ["filch", "Ja."]])
	await ui.fade(1.0, 0.4)
	g.cine_end()
	g.control_lock = true
	wagen.queue_free()
	mond.queue_free()
	npcs.stan.queue_free()
	npcs.erase("stan")
	if schnell:
		kakao = 60
	else:
		ui.show_hud(false)
		ui.fade(0.0, 0.5)
		var r := Ritt.new(g)
		var e: Dictionary = await r.bus()
		kakao = e.kakao
	await ui.fade(1.0, 0.2)
	g._set_sky("gasse")

# ---------------------------------------------------------------- 2: Die Mauer
func _hof() -> void:
	var ui: GameUI = g.ui
	gs.mauer(0.0)
	gs.ziegel.visible = true
	if not is_instance_valid(gs.riegel):
		gs.riegel = gs.add_collider(Vector3(0, 1.9, Gasse.MAUER), Vector3(2.9, 3.8, 0.42))
	_npc("tom", "w_tom", Vector3(-1.7, 0, 9.7), PI * 0.8, "Tom, der Wirt")
	var kind := _npc("kind", "kid2", Vector3(2.0, 0, 7.0), -2.2, "Ein Mädchen mit Brief")
	var papa := _npc("papa", "e_granger", Vector3(2.9, 0, 7.6), -2.2, "Ihr Vater")
	_setz(Gasse.STAB * 0.0 + Vector3(0, 0, 8.4), PI)
	g.cine_begin()
	g.cine_shot(Vector3(-2.6, 1.8, 6.0), Vector3(0.4, 1.3, 8.6), 52.0)
	await ui.fade(0.0, 0.5)
	await ui.say([
		["wirt", "Kakao: %d %% in der Tasse, %d %% auf dem Mantel. Guter Schnitt für den Ritter." % [kakao, 100 - kakao] if kakao < 100 else "Sie haben den Kakao NOCH? Das hat zuletzt Dumbledore geschafft."],
		["filch", "Wie komm ich in die Gasse?"], ["wirt", "Durch die Mauer. Drei hoch, zwei zur Seite. Mit dem Zauberstab antippen."],
		["filch", "… Mit dem Zauberstab."], ["wirt", "Womit denn sonst?"]])
	g.cine_end()
	g.set_camera_behind(g.filch)
	var st := { "n": 0, "auf": false }
	_tafel("Komm durch die [b]Mauer[/b].")
	_marke("mauer", Vector3(0, 0, 5.3), 2.2)
	var a := _it({ "pos": Vector3(0, 0, 5.2), "r": 1.6, "who": "filch", "immer": true, "label": func(): return ["Mit dem Finger tippen", "Mit dem Besenstiel tippen", "Die Mauer anschreien"][mini(st.n, 2)], "cond": func(): return st.n < 3, "on_done": func():
		g.audio.play("clank", -12.0, 1.6)
		g.bubble(g.filch, ["Drei hoch, zwei zur Seite. … Nichts. Natürlich nichts.", "Holz ist Holz! … Der Mauer nicht.", "AUFMACHEN! IM NAMEN DER HAUSORDNUNG!"][mini(st.n, 2)], 2.8)
		st.n += 1 })
	var b := _it({ "pos": Vector3(2.0, 0, 7.0), "r": 1.8, "who": "filch", "label": "Das Kind ansehen", "cond": func(): return st.n >= 2, "on_done": func(): st.auf = true })
	while not st.auf:
		await _bild()
		if st.n >= 2 and not _mk.has("kind"):
			_marke_weg("mauer")
			_marke("kind", Vector3(2.0, 0, 7.0), 2.0)
			g.bubble(kind, "Entschuldigung? Geht die nicht?", 3.0, 1.8)
			_tafel("Das [b]Mädchen[/b] mit dem Brief guckt so.")
	_weg(a); _weg(b)
	_marke_weg("kind"); _marke_weg("mauer")
	g.cine_begin()
	kind.face_point(g.filch.global_position)
	g.cine_shot(Vector3(-0.9, 1.5, 9.4), Vector3(1.4, 1.1, 6.4), 46.0)
	await ui.say([
		["kind", "Ich hab gestern einen Zauberstab gekriegt. Soll ich mal? Haben Sie Ihren vergessen?"], ["filch", "… Ja."], ["filch", "Vergessen."],
		["kind", "Meine Eltern haben auch keinen. Die sind Zahnärzte."], ["filch", "Und? Lassen die dich trotzdem hin?"], ["kind", "Papa sagt, wer als Einziger was nicht kann, muss halt besonders gut putzen."], ["filch", "Die ZÄHNE meint er."], ["kind", "Ja."],
		["filch", "Dein Vater ist ein kluger Mann. Drei hoch, zwei zur Seite."]])
	kind.go([Vector3(0.7, 0, 5.5)], 1.6)
	g.filch.yaw = PI
	g.place_actor(g.filch, Vector3(-0.9, 0.05, 7.4), PI)
	g.cine_shot(Vector3(-0.2, 1.75, 10.2), Vector3(0.1, 1.6, 4.0), 58.0)
	await g.cine_wait(1.0)
	kind.face(PI)
	g.audio.play("click", -4.0, 0.8)
	var f := 0.0
	var kl := 0.0
	while f < 1.0:
		await g.get_tree().process_frame
		var dt: float = minf(g.get_process_delta_time(), 0.05)
		f += dt / 3.4
		kl -= dt
		if kl < 0.0:
			kl = 0.11
			g.audio.play("clank", -20.0, randf_range(0.5, 0.8))
		gs.mauer(minf(f, 1.0))
	g.cine_shot(Vector3(0.0, 1.7, 7.0), Vector3(0.2, 2.6, -14.0), 62.0)
	g.audio.play("harfe", -6.0)
	await g.cine_wait(2.2)
	await ui.say([["filch", "…"], ["erzaehler", "Elf Jahre alt war er, als er das letzte Mal hier stand. Mit einem Brief, der nie kam."], ["filch", "Seht euch DAS an. … Da hat seit Wochen keiner gefegt."]])
	kind.go([Vector3(0.6, 0, 2.0), Vector3(1.6, 0, -9.0), Vector3(1.0, 0, -18.0)], 1.7)
	papa.go([Vector3(0.6, 0, 5.4), Vector3(-0.2, 0, 1.0), Vector3(0.6, 0, -8.0), Vector3(0.2, 0, -17.0)], 1.6)
	g.cine_end()
	g.set_camera_behind(g.filch)

# ---------------------------------------------------------------- Leben auf der Gasse
func _pos_frei(z: float, s := 0.0) -> Vector3:
	return Vector3(Gasse.mitte(z) + (s if s != 0.0 else randf_range(-1.7, 1.7)), 0, z)

func _strasse_auf() -> void:
	for i in LEUTE.size():
		var z := -4.0 - i * 4.6
		var n: Npc = g.make_npc(LEUTE[i], _pos_frei(z), randf() * TAU, "student" if LEUTE[i][0] in ["s", "k"] else "adult")
		n.set_map("Leute", false)
		leute.append(n)
	for k in HANDEL:
		var h: Dictionary = HANDEL[k]
		var l: Dictionary = gs.laden[h.laden]
		var n := _npc(k, h.npc, gs.vor(h.laden, 0.55 if k != "putz" else 0.7, 0.85), l.h, ["Mr. Potage (Kessel)", "Eeylops Eulenkaufhaus", "Mrs. Skower (Putzmittel)", "Mr. Jigger (Apotheke)"][HANDEL.keys().find(k)])
		n.turn_body = true
	_npc("blotts", "w_blotts", gs.vor("buch", 0.6, 0.9), gs.laden.buch.h, "Flourish & Blotts")
	_npc("fortescue", "w_fortescue", gs.vor("eis", 0.5, 0.9), gs.laden.eis.h, "Florean Fortescue")
	_npc("menagerie", "w_magie", gs.vor("tier", 0.4, 0.9), gs.laden.tier.h, "Magische Menagerie")
	var hp := gs.vor("eis", 2.05 + 0.72, 1.05)
	var harry := _npc("harry", "g_harry", hp, gs.laden.eis.h - PI / 2, "Harry Potter")
	harry.rig.sit = 1.0
	harry.rig.seat_h = 0.46
	harry.turn_body = false
	var kr := Krummbein.bauen()
	kr.set_script(null)
	gs.root.add_child(kr)
	kr.global_position = gs.vor("tier", 1.6, 0.62) + Vector3.UP * 1.18
	kr.rotation.y = gs.laden.tier.h
	npcs["kater"] = kr
	_takt = Timer.new()
	_takt.wait_time = 0.7
	_takt.autostart = true
	_takt.timeout.connect(_treiben)
	gs.root.add_child(_takt)

func _treiben() -> void:
	for n: Npc in leute:
		if not is_instance_valid(n) or not n.arrived() or randf() > 0.28:
			continue
		if randf() < 0.35:                       # Schaufenster gucken
			var k: String = gs.laden.keys().pick_random()
			n.go([_pos_frei(gs.laden[k].z, 0.6 * gs.laden[k].s), gs.vor(k, randf_range(-1.0, 1.0), 1.0)], randf_range(0.9, 1.3))
			n.base_yaw = gs.laden[k].h + PI
		else:
			var z := clampf(n.position.z + randf_range(-16.0, 16.0), -58.0, 1.0)
			n.go([_pos_frei((z + n.position.z) / 2.0), _pos_frei(z)], randf_range(0.9, 1.5))

# ---------------------------------------------------------------- 3: Freies Einkaufen
func _liste() -> String:
	var t := "[b]Einkaufsliste[/b]   Beutel: [b]%d Galleonen[/b]" % gold
	for k in HANDEL:
		t += "\n%s %s" % ["✓" if gekauft.has(k) else "·", ["Putzkessel (Kesselladen)", "Eulenfutter (Eeylops)", "Sauerei-Entferner (Mrs. Skower)", "Flubberwurmschleim (Apotheke)"][HANDEL.keys().find(k)]]
	return t

func _offen() -> void:
	var st := { "ende": false, "bank": false }
	var ui: GameUI = g.ui
	_tafel("Ohne Gold kein Kessel. Geh zu [b]Gringotts[/b], ganz am Ende der Gasse.")
	_marke("bank", Vector3(0, 1.0, -65.4), 3.4)
	_it({ "pos": Vector3(0, 1.0, -65.2), "r": 2.2, "who": "filch", "label": "Gringotts betreten", "cond": func(): return not st.bank, "on_done": func(): st.bank = true })
	_nebenbei()
	while not st.bank:
		await _bild()
	_marke_weg("bank")
	await _bank()
	for k in HANDEL:
		var h: Dictionary = HANDEL[k]
		_marke(k, npcs[k].global_position, 2.6)
		_it({ "pos": func(): return npcs[k].global_position, "r": 1.9, "who": "filch", "label": "Verhandeln: " + ["Kessel", "Eulenfutter", "Putzmittel", "Schleim"][HANDEL.keys().find(k)], "cond": func(): return not gekauft.has(k), "on_done": func(): await _feilschen(k) })
	ui.tip("[b]Feilschen:[/b] Jeder Händler hat eine andere Schwäche. Ist die Laune weg, gibt es keinen Nachlass mehr. Was am Ende im Beutel bleibt, zählt.", 9.0)
	while gekauft.size() < HANDEL.size():
		await _bild()
		_tafel(_liste())
		if gekauft.size() == 2 and not buch_an:
			await _buecher_los()
		if gekauft.size() >= 3 and zwillinge == 0 and not npcs.has("fred"):
			_zwillinge_da()
	if not npcs.has("fred") and zwillinge == 0:
		_zwillinge_da()

	_marke("heim", Vector3(0, 0, 6.8), 2.4)
	_it({ "pos": Vector3(0, 0, 7.4), "r": 1.9, "who": "filch", "label": "Zurück nach Hogwarts (Einkaufstag beenden)", "on_done": func(): st.ende = true })
	while not st.ende:
		await _bild()
		_tafel("Alles im Kessel. Zurück durch die [b]Mauer[/b], wenn du fertig bist.\n[i]Noch offen: %s[/i]" % _rest())
	_marke_weg("heim")

func _rest() -> String:
	var a: Array = []
	if zwillinge in [0, 1]:
		a.append("die Zwillinge")
	if not stab:
		a.append("Ollivander")
	if prod < 0:
		a.append("die Nokturngasse")
	if not eis:
		a.append("ein Eis")
	if not blick:
		a.append("ein orangefarbener Kater (für Mrs. Norris)")
	return "nichts. Unglaublich." if a.is_empty() else ", ".join(a)

# ---------------------------------------------------------------- Gringotts
func _bank() -> void:
	var ui: GameUI = g.ui
	var o := Gasse.BANK
	g.control_lock = true
	await ui.fade(1.0, 0.35)
	g.audio.set_outdoors(false)
	var ko: Array = []
	for i in 6:
		var s := -1.0 if i % 2 else 1.0
		var n: Npc = g.make_npc("w_kobold", o + Vector3(s * 5.3, 0, -9.8 + (i / 2) * 4.84 + 2.42 * (i % 2)), -s * PI / 2, "adult")
		n.ground = func(_x, _z, _y): return Gasse.BANK.y + 0.98
		gs.box(o + Vector3(s * 5.42, 0.49, n.global_position.z - o.z), Vector3(0.62, 0.98, 0.7), HdProps.material("Holz_Balken"), false)
		n.set_map("Kobold", false)
		ko.append(n)
	var chef: Npc = g.make_npc("w_kobold", o + Vector3(0, 0, -12.1), 0.0, "adult")
	chef.ground = func(_x, _z, _y): return Gasse.BANK.y + 1.26
	gs.box(o + Vector3(0, 0.63, -12.15), Vector3(0.9, 1.26, 0.7), HdProps.material("Holz_Balken"), false)
	var grip: Npc = g.make_npc("w_griphook", o + Vector3(-2.2, 0, -10.6), 0.6, "adult")
	ko.append_array([chef, grip])
	_setz(o + Vector3(0, 0, 11.2), PI)
	g.control_lock = false
	await ui.fade(0.0, 0.4)
	var st := { "da": false }
	_marke("schalter", o + Vector3(0, 0, -9.0), 2.8)
	_tafel("Heb das Haushaltsgeld ab. Der [b]Hauptschalter[/b] ist hinten.")
	var i1 := _it({ "pos": o + Vector3(0, 0, -8.7), "r": 1.9, "who": "filch", "label": "Räuspern", "on_done": func(): st.da = true })
	while not st.da:
		await _bild()
	_marke_weg("schalter")
	_weg(i1)
	g.cine_begin()
	g.place_actor(g.filch, o + Vector3(0, 0.05, -8.8), PI)
	g.cine_shot(o + Vector3(1.7, 1.65, -6.7), o + Vector3(-0.15, 1.95, -11.6), 40.0)
	await ui.say([
		["filch", "Ähem."], ["kobold", "Formular neun."], ["filch", "Ich hab doch noch gar nichts GESAGT."], ["kobold", "Deshalb Formular neun. „Unaufgefordertes Räuspern“."],
		["filch", "Ich will Geld abheben. Hogwarts, Hausmeisterei."], ["kobold", "Name?"], ["filch", "Filch. Argus."], ["kobold", "Beruf?"], ["filch", "HAUSMEISTER. Steht doch auf dem Schlüssel!"], ["kobold", "Und Ihr Zauberstab zur Bestätigung?"]])
	g.cine_shot(o + Vector3(-0.85, 2.75, -12.8), o + Vector3(1.45, 1.45, -8.8), 42.0)
	await ui.say([["filch", "…"], ["filch", "In der Reinigung."]])
	var c: int = await g.choose("Der Kobold hebt eine Augenbraue.", ["Den Schlüsselbund auf den Tresen legen", "Mrs. Norris auf den Tresen setzen", "Zurückstarren"], "Vierhundertzwölf Schlüssel. Eine Katze. Zwei rote Augen. Was überzeugt einen Kobold?", false)
	g.control_lock = true
	if c == 0:
		await ui.say([["erzaehler", "Klirr."], ["kobold", "… Vierhundertzwölf? Alle poliert? SORTIERT?"], ["filch", "Nach Zahnung."], ["kobold", "Mr. Filch. Falls Sie je eine andere Stelle suchen."]])
	elif c == 1:
		await ui.say([["erzaehler", "Mrs. Norris setzt sich auf Formular neun. Dann auf zehn bis vierzehn."], ["kobold", "Das Tier hat soeben den gesamten Vorgang bearbeitet."], ["filch", "Sie ist schnell."]])
	else:
		await ui.say([["erzaehler", "Zwei Minuten lang sagt keiner etwas. Ein Kronleuchter tropft."], ["kobold", "Ich blinzle nie."], ["filch", "Ich seit 1973 nicht."], ["kobold", "… Verlies öffnen. Sofort."]])
	await ui.say([["kobold", "Griphook! Hausmeisterei. Ganz unten. GANZ unten."], ["grip", "Hier entlang, der Herr. Haben Sie gefrühstückt?"], ["filch", "Ja. Wieso?"], ["grip", "Nur so."]])
	await ui.fade(1.0, 0.4)
	g.cine_end()
	g.control_lock = true
	if schnell:
		magen = 60
	else:
		ui.show_hud(false)
		ui.fade(0.0, 0.5)
		var r := Ritt.new(g)
		var e: Dictionary = await r.karren()
		magen = e.magen
	await ui.fade(1.0, 0.25)
	# Das Verlies
	var v := Gasse.VERLIES
	grip.position = v + Vector3(1.3, 0, 0.6)
	grip.face(-2.0)
	_setz(v + Vector3(0, 0, 1.2), PI, Vector3(-0.9, 0, 0.2))
	g.cine_begin()
	g.cine_shot(v + Vector3(-1.6, 1.8, 2.3), v + Vector3(0.3, 0.85, -0.8), 58.0)
	await ui.fade(0.0, 0.4)
	await ui.say([
		["filch", "%s" % ("Mir geht es GUT. Ich steh nur kurz an der Wand." if magen > 60 else "Einen … Moment. Ich … bewundere nur … den Boden. Von ganz nah.")],
		["grip", "Verlies siebenhundertzwölf b. Hausmeisterei Hogwarts. Bitte sehr."], ["filch", "… Das ist ein Eimer."], ["grip", "Ein Eimer mit vierzig Galleonen. Sowie eine Mausefalle."], ["filch", "Wozu die Mausefalle?"], ["grip", "Das ist die Sicherheitsanlage."],
		["filch", "Und nebenan? Verlies siebenhundertdreizehn?"], ["grip", "Seit zwei Jahren leer. Da lag mal was Kleines drin."], ["filch", "Und da habt ihr GEFEGT?"], ["grip", "Nein."], ["filch", "Dachte ich mir."]])
	gold = BUDGET
	g.audio.play("pickup")
	await ui.say([["erzaehler", "Vierzig Galleonen. Filch zählt zweimal. Dann zählt Mrs. Norris."]])
	await ui.fade(1.0, 0.4)
	for n in ko:
		n.queue_free()
	g.cine_end()
	g.audio.set_outdoors(true)
	_setz(Vector3(0, 0.0, -60.6), 0.0)
	await ui.fade(0.0, 0.4)

# ---------------------------------------------------------------- Feilschen
func _feilschen(k: String) -> void:
	var ui: GameUI = g.ui
	var h: Dictionary = HANDEL[k]
	var n: Npc = npcs[k]
	var l: Dictionary = gs.laden[h.laden]
	_marke_weg(k)
	var bz := Basis(Vector3.UP, l.h)
	g.place_actor(g.filch, n.global_position + bz * Vector3(-0.25, 0.05, 1.35), l.h + PI)
	g.place_actor(g.cat, n.global_position + bz * Vector3(-1.1, 0.05, 1.2), l.h + PI)
	n.face_point(g.filch.global_position)
	g.cine_begin()
	g.cine_shot(n.global_position + bz * Vector3(1.75, 1.62, 1.75), n.global_position + bz * Vector3(-0.35, 1.32, 0.4), 50.0)
	await ui.say([[h.wer, h.gruss], ["filch", h.wunsch], [h.wer, h.nein], ["filch", h.dann]])
	var preis: int = h.preis
	var laune: int = h.laune
	var oft := { "schnauben": 0, "makel": 0, "katze": 0, "gehen": 0 }
	var fest := false
	while true:
		var opt: Array = []
		var tun: Array = []
		if preis <= gold:
			opt.append("Kaufen für %d Galleonen" % preis); tun.append("kauf")
		else:
			opt.append("Anschreiben lassen (Hogwarts zahlt, McGonagall schreit)"); tun.append("rechnung")
		if not fest:
			opt.append("Verächtlich schnauben"); tun.append("schnauben")
			opt.append("Einen Makel finden"); tun.append("makel")
			opt.append("Mrs. Norris auf den Tresen setzen"); tun.append("katze")
			if oft.gehen == 0:
				opt.append("Zum Gehen wenden"); tun.append("gehen")
		var info := "%s\n\nForderung: [b]%d Galleonen[/b]   ·   Im Beutel: %d\nLaune: [b]%s[/b]" % [h.ware, preis, gold, "●".repeat(maxi(laune, 0)) + "○".repeat(maxi(h.laune - maxi(laune, 0), 0))]
		var c: int = await g.choose("Feilschen", opt, info, false)
		g.control_lock = true
		var tu: String = tun[clampi(c, 0, tun.size() - 1)]
		if tu == "kauf" or tu == "rechnung":
			break
		var w: Array = h[tu]
		var ab: int = maxi(0, int(w[0]) - int(oft[tu]))
		oft[tu] += 1
		laune -= int(w[1]) + (1 if oft[tu] > 2 else 0)
		if tu == "schnauben":
			await ui.say([["filch", ["Pfff.", "PFFFF.", "Pffffffffff."][mini(oft[tu] - 1, 2)]]])
		elif tu == "makel":
			await ui.say([["filch", ["Da. Sehen Sie das? DA.", "Und hier. Noch einer.", "Und überhaupt. Der ganze LADEN hängt schief."][mini(oft[tu] - 1, 2)]]])
		elif tu == "katze":
			g.place_actor(g.cat, n.global_position + bz * Vector3(-0.75, 0.05, 0.55), l.h + 0.8)
			g.audio.play("meow", -4.0)
			await ui.say([["norris", ["Miau.", "…", "Mrau."][mini(oft[tu] - 1, 2)]]])
		else:
			g.place_actor(g.filch, n.global_position + bz * Vector3(-0.3, 0.05, 2.0), l.h)
			await ui.say([["filch", "Komm, meine Süße. Drüben ist es billiger."]])
			g.place_actor(g.filch, n.global_position + bz * Vector3(-0.25, 0.05, 1.35), l.h + PI)
		if laune < 0 or (laune == 0 and tu == "katze" and int(w[1]) >= 3):
			preis = mini(preis + 1, int(h.preis))
			fest = true
			await ui.say([[h.wer, w[2]], [h.wer, "Schluss jetzt! %d Galleonen. Letztes Wort. Und ich hab eine TÜR." % preis]])
		else:
			var neu: int = maxi(int(h.min), preis - ab)
			await ui.say([[h.wer, w[2] if oft[tu] == 1 else ["Das hatten wir schon.", "Schon wieder?", "Ich seh's. Ich seh's ja."].pick_random()]])
			if neu == preis:
				await ui.say([[h.wer, "Weiter runter geht's nicht. Ich hab Kinder. Glaub ich."]])
			else:
				g.audio.play("click", -4.0, 1.3)
			preis = neu
			if laune == 0:
				fest = true
	if preis <= gold:
		gold -= preis
		gekauft[k] = preis
		g.audio.play("success", -6.0)
	else:
		gekauft[k] = -preis
		g.audio.play("ink", -4.0)
	await ui.say([[h.wer, h.kauf]])
	g.cine_end()
	g.set_camera_behind(g.filch)
	if preis <= int(h.min):
		ui.toast("Tiefer ging's nicht: %d statt %d Galleonen." % [preis, h.preis], 2.6)
	elif preis < int(h.preis):
		ui.toast("%d Galleonen gespart." % (int(h.preis) - preis), 2.2)
	if _handel_top():
		g.erfolge.gib("feilscher")

func _handel_top() -> bool:
	for k in HANDEL:
		if int(gekauft.get(k, 99)) != int(HANDEL[k].min):
			return false
	return true

# ---------------------------------------------------------------- Die Monsterbücher
func _buecher_los() -> void:
	buch_an = true
	var ui: GameUI = g.ui
	var bl: Npc = npcs.blotts
	var o: Vector3 = gs.vor("buch", 0.0, 1.8)
	g.control_lock = true
	g.cine_begin()
	g.cine_shot(o + Vector3(3.2, 2.0, 3.0), o + Vector3(-1.2, 0.8, 0), 54.0)
	g.audio.play("clank", -2.0, 0.6)
	for i in 5:
		var n := Node3D.new()
		var u := Ritt.lok(HdProps.make("Monsterbuch_Unten", Vector3.ZERO))
		var d := Ritt.lok(HdProps.make("Monsterbuch_Oben", Vector3.ZERO))
		n.add_child(u)
		n.add_child(d)
		g.lnode(n)
		n.global_position = o + Vector3(randf_range(-0.8, 0.8), 0, randf_range(-1.6, 1.6))
		_buecher.append({ "n": n, "d": d, "v": Vector3.ZERO, "t": randf() * 5.0, "still": 0.0, "ziel": n.global_position, "it": {} })
	var t := 0.0
	while t < 1.6 and not g.cine_skip:
		await g.get_tree().process_frame
		var dt: float = minf(g.get_process_delta_time(), 0.05)
		t += dt
		_huepfen(dt)
	await ui.say([
		["blotts", "HILFE! Die Monsterbücher! Sie haben den Käfig DURCHGEBISSEN! Sie fressen die Kundschaft! Sie fressen SICH!"], ["filch", "Bücher? Die BEISSEN?"], ["blotts", "„Das Monsterbuch der Monster“! Hat ein gewisser Hagrid bestellt! Zweihundert Stück!"],
		["filch", "Hagrid. Natürlich."], ["blotts", "Wer mir die fünf einfängt, kriegt fünf Galleonen!"], ["filch", "Mrs. Norris. Die Ablage macht Ärger."]])
	g.cine_end()
	g.set_camera_behind(g.filch)
	ui.tip("Fang die [b]Monsterbücher[/b]: von hinten heran und den [b]Buchrücken streicheln[/b]. Mrs. Norris kann eins [b]festnageln[/b].", 8.0)
	for b in _buecher:
		b.it = _it({ "pos": func(): return b.n.global_position, "r": 1.35, "who": "any", "immer": true, "hold": 0.55, "sound": "paper", "rang": -1.0, "label": func(): return "Rücken streicheln" if g.active == g.filch else "Festnageln", "on_done": func(): _buch_fassen(b) })
	var bt := 0.0
	while _buecher.size() > 0 and bt < 150.0:
		await g.get_tree().process_frame
		var dt: float = minf(g.get_process_delta_time(), 0.05)
		if g.state != "play" or g.control_lock or g.get_tree().paused:
			continue
		uhr += dt
		bt += dt
		_tafel("Bissige Bücher: [b]%d von 5[/b] eingefangen." % buecher)
		_huepfen(dt)
	for b in _buecher:                    # wer sie nicht kriegt, wird erlöst
		_weg(b.it)
		b.n.queue_free()
	_buecher.clear()
	gold += buecher
	g.audio.play("success", -4.0)
	if buecher >= 5:
		await g.say([["blotts", "Fünf! Und alle zehn Finger noch dran! Wie haben Sie das GEMACHT?"], ["filch", "Man streichelt den Rücken. Steht das nicht DRIN?"], ["blotts", "Es hat noch nie jemand reingeschaut."], ["erzaehler", "Fünf Galleonen wandern in den Beutel."]])
	else:
		await g.say([["blotts", "Lassen Sie! Lassen Sie! Den Rest hab ich mit einem Kochbuch angelockt!"], ["filch", "Ich hätte sie GEHABT."], ["erzaehler", "Je Buch eine Galleone. Macht %d." % buecher]])

func _buch_fassen(b: Dictionary) -> void:
	if g.active == g.cat:
		b.still = 9.0
		g.audio.play("meow", -8.0, 1.3)
		g.ui.toast("Mrs. Norris sitzt drauf. Hol Filch dazu!", 2.4)
		return
	_weg(b.it)
	_buecher.erase(b)
	buecher += 1
	g.audio.play("schnurren", -6.0, 0.8)
	g.bubble(g.filch, ["Ruhig. RUHIG. Seite umblättern und Klappe halten.", "Das mag es. Wer hätte das gedacht. Wie bei der Katze.", "Aus! Sitz! Inhaltsverzeichnis!", "Du kommst ins REGAL.", "Und das Letzte. Zuklappen."][mini(buecher - 1, 4)], 2.6)
	var tw: Tween = g.create_tween()
	tw.tween_property(b.n, "scale", Vector3.ONE * 0.05, 0.25)
	tw.tween_callback(b.n.queue_free)

func _huepfen(dt: float) -> void:
	for b in _buecher:
		var n: Node3D = b.n
		b.t += dt
		b.still = maxf(0.0, b.still - dt)
		var p := n.global_position
		var weg := Vector3.ZERO
		for a: Actor in [g.filch, g.cat]:
			var d: Vector3 = p - a.global_position
			d.y = 0
			var reich := 3.6 if a == g.filch else 2.4
			if a.sneaking:
				reich *= 0.45
			if d.length() < reich:
				weg += d.normalized() * (reich - d.length())
		if b.still > 0.0:
			n.position.y = absf(sin(b.t * 24.0)) * 0.015
			b.d.rotation.x = -0.1 - 0.1 * absf(sin(b.t * 18.0))
			continue
		var hetz := weg.length() > 0.05
		if hetz:
			b.ziel = p + weg.normalized() * 3.0
		elif Vector2(p.x - b.ziel.x, p.z - b.ziel.z).length() < 0.4 or fmod(b.t, 4.0) < dt:
			var z := clampf(p.z + randf_range(-7.0, 7.0), -46.0, 0.0)
			b.ziel = _pos_frei(z)
		b.ziel.z = clampf(b.ziel.z, -47.0, 1.0)
		var r: Vector3 = b.ziel - p
		r.y = 0
		var takt := sin(b.t * (13.0 if hetz else 8.0))
		if r.length() > 0.1:
			var tempo := (3.8 if hetz else 1.1) * maxf(0.0, takt) * 1.6
			p += r.normalized() * tempo * dt
			n.rotation.y = lerp_angle(n.rotation.y, atan2(r.x, r.z), minf(1.0, dt * 9.0))
		var m := Gasse.mitte(p.z)
		p.x = clampf(p.x, m - 2.5, m + 2.5)
		p.y = maxf(0.0, takt) * (0.24 if hetz else 0.12)
		n.global_position = p
		b.d.rotation.x = -0.12 - 0.55 * maxf(0.0, -takt)
		if takt > 0.98 and randf() < 0.12:
			g.audio.play("clank", -22.0, 1.8)

# ---------------------------------------------------------------- Die Zwillinge
func _zw(i: int) -> Vector3:
	return _pos_frei(HALT_Z[i], 0.9) if i < HALT_Z.size() else gs.vor("scherz", 0.0, 1.2)

func _zwillinge_da() -> void:
	var p := _zw(0)
	_npc("fred", "fred", p, PI, "Fred Weasley")
	_npc("george", "george", p + Vector3(-0.9, 0, 0.2), PI, "George Weasley")
	g.ui.toast("Mrs. Norris hat zwei rote Schöpfe gewittert. Vor Gringotts.", 3.0)
	_marke("zw", p, 2.6)
	_it({ "pos": func(): return npcs.fred.global_position, "r": 7.0, "who": "filch", "extra": true, "immer": true, "label": "Den Zwillingen folgen", "cond": func(): return zwillinge == 0, "on_done": func(): _beschatten() })

func _am_fenster(a: Actor) -> bool:
	var p := a.global_position
	return absf(p.x - Gasse.mitte(p.z)) > 1.75 and a.speed < 0.4

func _beschatten() -> void:
	zwillinge = 1
	_marke_weg("zw")
	var fr: Npc = npcs.fred
	var ge: Npc = npcs.george
	fr.turn_body = false; ge.turn_body = false
	g.ui.tip("[b]Beschatten:[/b] Nicht zu nah, nicht zu weit. Drehen sie sich um: an ein [b]Schaufenster[/b] stellen und stillhalten. Du guckst nur Auslagen.", 8.0)
	g.bubble(fr, "Psst. George. Hast du die Liste?", 3.0)
	var arg := 0.0                      # Argwohn 0 bis 1
	var i := 0
	var phase := "geh"
	var pt := 0.0
	var weit := 0.0
	var grund := ""
	while zwillinge == 1:
		await g.get_tree().process_frame
		var dt: float = minf(g.get_process_delta_time(), 0.05)
		if g.state != "play" or g.control_lock or g.get_tree().paused:
			continue
		pt += dt
		var a: Actor = g.filch
		var ab := Vector2(a.global_position.x - fr.global_position.x, a.global_position.z - fr.global_position.z).length()
		if phase == "geh":
			if fr.arrived() and pt > 0.4:
				if i >= HALT_Z.size():
					zwillinge = 2
					break
				phase = "stopp"
				pt = 0.0
				g.bubble([fr, ge][i % 2], ["Hast du das gehört?", "Riecht es hier nach Bohnerwachs?", "Dreh dich mal unauffällig um.", "Eine Sekunde. Mein Nacken juckt.", "Letzter Blick zurück."][i % 5], 2.4)
			if ab < 3.0:
				arg += dt * 0.45 * g.entdeckt_mul()
				grund = "Zu nah!"
			else:
				arg -= dt * 0.05
		elif phase == "stopp":
			if pt > 1.15:
				phase = "guck"
				pt = 0.0
				var hin := atan2(a.global_position.x - fr.global_position.x, a.global_position.z - fr.global_position.z)
				fr.base_yaw = hin; ge.base_yaw = hin
				fr.face(hin); ge.face(hin)
				g.audio.play("alert", -12.0, 1.2)
		elif phase == "guck":
			if not _am_fenster(a) and ab < 17.0:
				arg += dt * (0.62 if ab > 6.0 else 1.0) * g.entdeckt_mul()
				grund = "Sie sehen dich! Schaufenster!"
			else:
				grund = "Schöne Auslage. Sehr schön."
			if pt > 2.4:
				phase = "geh"
				pt = 0.0
				i += 1
				var q := _zw(i)
				var z0 := fr.position.z
				var wp: Array = []
				for f in [0.33, 0.66]:
					wp.append(_pos_frei(lerpf(z0, q.z, f), 0.6))
				fr.go(wp + [q], 1.55)
				ge.go(wp.map(func(v): return v + Vector3(-0.85, 0, 0.3)) + [q + Vector3(-0.8, 0, 0.25)], 1.55)
				grund = ""
		weit = weit + dt if ab > 20.0 else maxf(0.0, weit - dt)
		arg = clampf(arg, 0.0, 1.0)
		if grund != "" and Engine.get_process_frames() % 20 == 0:
			g.ui.toast(grund, 0.8)
		_tafel("Folge den [b]Zwillingen[/b].\nArgwohn: [b]%s[/b]%s" % ["█".repeat(int(arg * 10.0)) + "░".repeat(10 - int(arg * 10.0)), "\n[i]Zu weit weg![/i]" if ab > 15.0 else ""])
		if arg >= 1.0 or weit > 4.0:
			zwillinge = 3
	if zwillinge == 3:
		g.audio.play("fail", -4.0)
		g.bubble(fr, "FILCH! LAUF!", 3.0)
		fr.go([_pos_frei(-50.0, 1.0), Vector3(4.0, 0, -58.0)], 4.6)
		ge.go([_pos_frei(-50.0, 0.2), Vector3(3.0, 0, -58.5)], 4.4)
		var bis := uhr + 7.0
		while uhr < bis:
			await _bild()
		var p := _zw(0)
		fr.path = []; ge.path = []
		fr.position = p; ge.position = p + Vector3(-0.9, 0, 0.2)
		fr.turn_body = true; ge.turn_body = true
		zwillinge = 0
		_marke("zw", p, 2.6)
		g.ui.toast("Sie sind wieder vor Gringotts. Noch ein Versuch.", 3.0)
		return
	await _stellen()

func _stellen() -> void:
	var ui: GameUI = g.ui
	var fr: Npc = npcs.fred
	var ge: Npc = npcs.george
	var l: Dictionary = gs.laden.scherz
	var bz := Basis(Vector3.UP, l.h)
	var o: Vector3 = l.o
	await ui.fade(1.0, 0.25)
	fr.path = []; ge.path = []
	fr.position = o + bz * Vector3(0.5, 0, 1.1); ge.position = o + bz * Vector3(-0.4, 0, 1.15)
	g.place_actor(g.filch, o + bz * Vector3(0.1, 0.05, 2.7), l.h + PI)
	g.place_actor(g.cat, o + bz * Vector3(1.4, 0.05, 2.0), l.h + PI)
	fr.face(l.h); ge.face(l.h)
	fr.base_yaw = l.h; ge.base_yaw = l.h
	g.cine_begin()
	g.cine_shot(o + bz * Vector3(2.4, 1.7, 3.2), o + bz * Vector3(-0.1, 1.3, 1.3), 50.0)
	await ui.fade(0.0, 0.25)
	await ui.say([
		["fred", "Zwanzig Dr. Filibusters fabelhafte, nass zündende Feuerwerkskörper."], ["george", "Einen Sack Stinkkügelchen."], ["fred", "Und eine Karte für unseren Lieblingshausmeister."], ["filch", "Zu freundlich."],
		["george", "… Fred."], ["fred", "Ich weiß, George."], ["george", "Er steht hinter uns."], ["fred", "Ich WEISS, George."]])
	var c: int = await g.choose("Es sind noch Ferien. Eigentlich.", ["Alles beschlagnahmen!", "Den Kassenzettel verlangen", "Die Karte lesen"], "Filch hat hier nichts zu sagen. Das weiß er. Wissen sie es?", false)
	g.control_lock = true
	if c == 0:
		await ui.say([["filch", "Her damit! ALLES! Regel sieben!"], ["fred", "Die Schule fängt erst MORGEN an!"], ["filch", "Dann beschlagnahme ich es eben im VORAUS!"], ["george", "Geht das?"], ["filch", "Die Katze sagt ja."]])
	elif c == 1:
		await ui.say([["filch", "Kassenzettel."], ["fred", "Was?"], ["filch", "Bei Reklamation innerhalb von vierzehn Tagen. Der Händler nimmt alles zurück. Hab ich gerade geregelt."], ["george", "Er hat uns … mit VERBRAUCHERRECHT geschlagen."]])
	else:
		await ui.say([["erzaehler", "„Lieber Mr. Filch, danke für zwei Jahre Training. Ohne Sie wären wir halb so schnell. F. & G.“"], ["filch", "…"], ["filch", "Das Feuerwerk bleibt hier. Die Karte nehm ich mit. Als BEWEISMITTEL."], ["fred", "Er hat gelächelt."], ["george", "Das war ein Krampf, Fred."]])
	g.erfolge.gib("schatten")
	g.cine_end()
	g.set_camera_behind(g.filch)
	g.audio.play("success", -4.0)
	fr.turn_body = true; ge.turn_body = true
	fr.go([_pos_frei(-34.0, 1.0), _pos_frei(-46.0, 1.0), Vector3(5.0, 0, -55.0)], 1.5)
	ge.go([_pos_frei(-34.0, 0.2), _pos_frei(-46.0, 0.2), Vector3(4.0, 0, -55.5)], 1.5)

# ---------------------------------------------------------------- Nebenbei
func _nebenbei() -> void:
	_it({ "pos": gs.vor("stab", 0.0, 0.8), "r": 1.6, "who": "filch", "extra": true, "label": "Ollivander betreten", "cond": func(): return not stab, "on_done": func(): await _ollivander() })
	var tor: Dictionary = gs.laden.tor
	_it({ "pos": (tor.o as Vector3) + Basis(Vector3.UP, tor.h) * Vector3(0, 0, -2.6), "r": 1.7, "who": "filch", "extra": true, "label": "„Kwikzauber – Hauptsitz“ (Hinterhof)", "cond": func(): return prod < 0, "on_done": func(): await _kwikzauber() })
	_it({ "pos": func(): return npcs.fortescue.global_position, "r": 1.9, "who": "filch", "extra": true, "label": "Ein Eis bestellen", "cond": func(): return not eis, "on_done": func(): await _eis() })
	_it({ "pos": func(): return npcs.harry.global_position, "r": 1.6, "who": "filch", "extra": true, "immer": true, "label": "Potter anstarren", "cond": func(): return eis or uhr > 60.0, "on_done": func(): _harry() })
	_it({ "pos": gs.vor("tier", 1.6, 1.3), "r": 1.7, "who": "cat", "extra": true, "label": "Den orangefarbenen Kater anstarren", "cond": func(): return not blick, "on_done": func(): await _blickduell() })
	_it({ "pos": func(): return npcs.menagerie.global_position, "r": 1.8, "who": "filch", "extra": true, "immer": true, "label": "Nach dem Kater fragen", "on_done": func():
		await g.say([["menagerie", "Der? Den will keiner. Sitzt schon ewig hier. Frisst nur Ratten, die keine sind."], ["filch", "Was soll das denn heißen?"], ["menagerie", "Weiß ich auch nicht. Das hat ER gesagt. Mehr oder weniger."]]) })
	_it({ "pos": gs.vor("besen", 0.0, 1.0), "r": 1.7, "who": "filch", "extra": true, "immer": true, "label": "Den Feuerblitz ansehen", "on_done": func():
		await g.say([["filch", "Null auf zweihundertvierzig in zehn Sekunden. Und wo ist die Borste zum FEGEN? Preis auf Anfrage. Ich frage nicht."]]) })
	_it({ "pos": gs.vor("robe", 0.0, 1.0), "r": 1.6, "who": "filch", "extra": true, "immer": true, "label": "Ins Schaufenster sehen", "on_done": func():
		g.bubble(g.filch, "Anzüge für alle Gelegenheiten. Ich habe EINE Gelegenheit. Und einen Mantel.", 3.4) })
	_it({ "pos": gs.vor("w4", 0.0, 0.8), "r": 1.5, "who": "filch", "extra": true, "immer": true, "sound": "paper", "label": "Steckbrief lesen", "on_done": func():
		await g.say([["erzaehler", "„HABEN SIE DIESEN ZAUBERER GESEHEN? Sirius Black. Mit äußerster Vorsicht nähern.“"], ["filch", "Gesehen? Der hat mir '75 den Mopp an die Decke geklebt. Der hängt da HEUTE noch."]]) })
	var w4: Dictionary = gs.laden.w4
	var bz := Basis(Vector3.UP, w4.h)
	var pp: Vector3 = (w4.o as Vector3) + bz * Vector3(0.0, 1.55, 0.12)
	var pl := HdProps.make("Plakatrahmen", pp - Vector3.UP * 0.41, w4.h, {"scale": 0.68})
	gs.root.add_child(pl)
	var bl := gs.box(pp + bz * Vector3(0, 0, 0.012), Vector3(0.56, 0.80, 0.008), HdMat.paint(Color(0.80, 0.72, 0.54), "painted_plaster_wall", 1.0, 0.9, 0.3), false)
	bl.rotation.y = w4.h
	for z in [["HABEN SIE DIESEN ZAUBERER GESEHEN?", 0.30, 0.00055], ["SIRIUS", 0.10, 0.0016], ["BLACK", -0.06, 0.0016], ["Belohnung: 10 000 Galleonen", -0.27, 0.0006]]:
		var t := gs.label(z[0], pp + bz * Vector3(0, z[1], 0.024), 90, Color(0.12, 0.09, 0.07), w4.h)
		t.pixel_size = z[2]
		t.outline_size = 0
		t.shaded = true

func _harry() -> void:
	var h: Npc = npcs.harry
	duell += 1
	h.look_target = g.filch
	if duell == 1:
		await g.say([["filch", "Potter."], ["harry", "Mr. Filch. Es sind Ferien."], ["filch", "Ich weiß."], ["harry", "Ich esse nur ein Eis."], ["filch", "Ich WEISS."], ["erzaehler", "Er tropft auf seinen Aufsatz über Hexenverbrennung. Filch sieht den Fleck. Es ist nicht sein Fleck. Es tut trotzdem weh."]])
	else:
		await g.say([["harry", "Sind Sie … mir gefolgt?"], ["filch", ["Die Gasse ist für ALLE da, Potter.", "Morgen, Potter. MORGEN.", "Da ist noch ein Klecks. DA."].pick_random()]])

func _eis() -> void:
	var o: Vector3 = npcs.fortescue.global_position
	var a: Array = EIS.map(func(e): return e[0])
	await g.say([["fortescue", "Willkommen! Sie sehen aus, als hätten Sie noch nie eins gegessen."], ["filch", "Doch. 1954. Es ist runtergefallen."], ["fortescue", "… Suchen Sie sich eins aus. Geht aufs Haus."]])
	var c: int = await g.choose("Was darf es sein?", a, "Fortescue meint es ernst. Es ist wirklich umsonst.", false)
	g.control_lock = true
	eis = true
	await g.ui.fade(1.0, 0.3)
	var p := gs.vor("eis", -2.05 - 0.72, 1.05)
	g.filch.setzen(p, gs.laden.eis.h + PI / 2, 0.46)
	g.place_actor(g.cat, gs.vor("eis", -2.6, 1.9), gs.laden.eis.h + PI)
	g.cine_begin()
	var bz := Basis(Vector3.UP, gs.laden.eis.h)
	g.cine_shot(gs.vor("eis", -0.4, 3.3) + Vector3.UP * 1.5, p + Vector3.UP * 0.85 + bz * Vector3(0.4, 0, 0), 44.0)
	await g.ui.fade(0.0, 0.4)
	await g.ui.say([["erzaehler", EIS[clampi(c, 0, 2)][1]], ["filch", "Hm."], ["erzaehler", "Fünf Minuten lang rennt niemand. Fünf Minuten lang tropft nichts auf einen Boden, der ihm gehört."], ["fortescue", "Noch eins?"], ["filch", "Man soll es nicht übertreiben."]])
	await g.ui.fade(1.0, 0.3)
	g.filch.aufstehen()
	_setz(gs.vor("eis", -0.6, 2.4), gs.laden.eis.h)
	g.cine_end()
	await g.ui.fade(0.0, 0.3)
	if o == Vector3.INF:
		return

func _blickduell() -> void:
	blick = true
	var ui: GameUI = g.ui
	var kr: Node3D = npcs.kater
	g.cine_begin()
	g.place_actor(g.cat, gs.vor("tier", 1.6, 1.75), gs.laden.tier.h + PI)
	var bz := Basis(Vector3.UP, gs.laden.tier.h)
	g.cine_shot(kr.global_position + bz * Vector3(0.9, 0.35, 1.3), kr.global_position + bz * Vector3(-0.05, 0.12, 0.0), 40.0)
	await ui.say([["krummbein", "…"], ["katze", "…"], ["krummbein", "Mrrrp."], ["katze", "Ein Kater. Breit. Orange. Riecht nach Bibliothek, obwohl er noch nie in einer war."], ["krummbein", "Mrau. (Ich werde heute abgeholt.)"], ["katze", "Von wem?"], ["krummbein", "(Von der mit den Haaren.)"]])
	g.cine_shot(g.cat.global_position + bz * Vector3(0.7, 0.55, -1.2), g.cat.global_position + Vector3.UP * 0.25, 42.0)
	await ui.say([["katze", "Dann sehen wir uns. In MEINEM Korridor."], ["erzaehler", "Keiner von beiden hat geblinzelt. In Katzenkreisen gilt das als Verlobung. Oder als Krieg."]])
	g.cine_end()
	g.set_camera_behind(g.cat)

# Bei Ollivander: kein Stab wählt ihn. Aber etwas anderes schon.
func _ollivander() -> void:
	var ui: GameUI = g.ui
	var o := Gasse.STAB
	stab = true
	g.control_lock = true
	await ui.fade(1.0, 0.35)
	g.audio.set_outdoors(false)
	var ol: Npc = g.make_npc("w_ollivander", o + Vector3(0.1, 0, -2.3), 0.0, "adult")
	_setz(o + Vector3(0, 0, 1.0), PI, Vector3(-1.1, 0, 0.3))
	g.cine_begin()
	g.cine_shot(o + Vector3(1.9, 1.75, 2.9), o + Vector3(-0.2, 1.3, -1.2), 58.0)
	await ui.fade(0.0, 0.5)
	await ui.say([["filch", "Ich will nur Politur. Für Professor Flitwick. Eine Dose."], ["ollivander", "Mr. Filch."], ["filch", "… Wir kennen uns?"], ["ollivander", "Ich erinnere mich an jeden Zauberstab, den ich je verkauft habe. Und an jeden, den ich NICHT verkauft habe."]])
	g.cine_shot(o + Vector3(-1.5, 1.6, -0.9), o + Vector3(0.1, 1.5, 1.0), 36.0)
	await ui.say([["ollivander", "Sommer 1954. Ein Junge, elf Jahre, saubere Fingernägel. Er stand draußen vor der Scheibe. Zwei Stunden. Er kam nicht herein."], ["filch", "Der Junge hatte es eilig."], ["ollivander", "Es hat geregnet."]])
	var c: int = await g.choose("Ollivander legt drei Schachteln auf den Tisch.", ["Weißdorn, Einhornhaar, elf Zoll", "Eiche, Drachenherzfaser, dreizehn Zoll", "Die Politur. Nur die Politur"], "„Es kostet nichts, es zu versuchen.“ Das stimmt nicht. Aber er meint es gut.", false)
	g.control_lock = true
	if c < 2:
		g.audio.play("wind", -14.0)
		await ui.say([["erzaehler", "Er nimmt den Stab. Ganz vorsichtig, mit dem Ärmel. Der Laden hält die Luft an."], ["erzaehler", "Nichts."], ["erzaehler", "Dann fällt hinten im Regal eine Schachtel herunter. Mrs. Norris war's."], ["filch", "Hab ich doch gesagt."], ["ollivander", "Sie haben nichts gesagt, Mr. Filch."]])
	else:
		await ui.say([["filch", "Die POLITUR."], ["ollivander", "Wie Sie wünschen."], ["erzaehler", "Er sieht die Schachteln trotzdem an. Einmal. Die mittlere etwas länger."]])
	g.cine_shot(o + Vector3(1.2, 1.55, 0.2), o + Vector3(-0.1, 1.35, -2.2), 40.0)
	await ui.say([
		["ollivander", "Darf ich fragen, was Sie da über der Schulter tragen?"], ["filch", "Meinen Besen."], ["ollivander", "Esche. Vier Fuß sechs. Der Stiel ist an zwei Stellen dünner. Zwanzig Jahre in derselben Hand."],
		["ollivander", "Seltsam … sehr seltsam."], ["filch", "WAS ist seltsam?"], ["ollivander", "Der Stab sucht sich den Zauberer, Mr. Filch. Das ist bekannt. Von Besen habe ich das noch nie gesehen."], ["filch", "…"],
		["ollivander", "Die Politur geht aufs Haus. Sie ist nicht für Stäbe. Sie ist für Esche."]])
	await ui.fade(1.0, 0.5)
	ol.queue_free()
	g.cine_end()
	g.audio.set_outdoors(true)
	_setz(gs.vor("stab", 0.0, 1.7), gs.laden.stab.h)
	await ui.fade(0.0, 0.4)
	g.bubble(g.filch, "Seltsam. Pff. … Komm, Gertrud. Nicht hinhören.", 3.4)
	g.erfolge.gib("esche")

# Der Hauptsitz von Kwikzauber: ein Kabuff, und dahinter noch einer, der es nicht kann
func _kwikzauber() -> void:
	var ui: GameUI = g.ui
	var o := Gasse.KWIK
	g.control_lock = true
	await ui.fade(1.0, 0.35)
	g.audio.set_outdoors(false)
	var pr: Npc = g.make_npc("w_prod", o + Vector3(0.1, 0, -1.28), 0.0, "adult")
	_setz(o + Vector3(0.1, 0, 0.65), PI, Vector3(-0.6, 0, 0.4))
	g.cine_begin()
	g.cine_shot(o + Vector3(-0.75, 1.65, 1.35), o + Vector3(0.25, 1.25, -1.1), 62.0)
	await ui.fade(0.0, 0.5)
	await ui.say([
		["prod", "Herzlich willkommen beim Hauptsitz von Kwikzauber! Fühlen Sie sich fehl am Platze in der Welt der modernen Magie? Finden Sie Ausreden, um nicht einfache Zauber—"], ["filch", "Ich bin KUNDE. Seit zwei Jahren. Lektion eins bis vierzehn. Es ist NICHTS passiert."],
		["prod", "Haben Sie auch fest daran geglaubt?"], ["filch", "Jede NACHT."], ["prod", "… Oh."], ["filch", "Ihre Gebrauchsanweisung sagt: „Meine Frau pflegte über meine kläglichen Zaubersprüche zu spotten. Nach einem Monat konnte ich sie in ein Yak verwandeln. D. J. Prod, Didsbury.“"], ["prod", "Ja. Das bin ich."],
		["filch", "Zeigen Sie es."], ["prod", "Das Yak?"], ["filch", "Irgendwas. EINEN Zauber. Die Feder da."]])
	g.cine_shot(o + Vector3(0.85, 1.55, 0.1), o + Vector3(0.05, 1.45, -1.3), 34.0)
	await ui.say([["erzaehler", "Mr. Prod hebt den Zauberstab. Mr. Prod senkt den Zauberstab. Hinter der Tür muht etwas, das kein Yak ist. Es ist ein Mann mit einem Eimer."], ["prod", "… Ich kann es auch nicht."], ["prod", "Konnte ich nie. Meine Frau ist kein Yak. Sie ist weg. Dann habe ich einen Kurs geschrieben. Für mich. Und dann haben ihn Leute BESTELLT."]])
	var c: int = await g.choose("Er sieht aus wie jemand, der seit Jahren darauf wartet, erwischt zu werden.", ["Anzeigen! Das Ministerium holt dich ab", "Das Geld zurückverlangen", "„Schreiben Sie wenigstens eine Lektion fünfzehn“"], "Vierzehn Lektionen. Zwei Jahre. Jede Nacht.", false)
	g.control_lock = true
	prod = clampi(c, 0, 2)
	if prod == 0:
		await ui.say([["filch", "Betrug! BETRUG ist das! Ich kenne Paragrafen, die kennen SIE nicht!"], ["prod", "Tun Sie's. Dann ist es wenigstens vorbei."], ["filch", "…"], ["filch", "Ich schreib es auf. Und dann verlier ich den Zettel. Einmal. EINMAL."]])
	elif prod == 1:
		gold += 4
		g.audio.play("pickup")
		await ui.say([["prod", "Vier Galleonen. Mehr ist nicht in der Kasse. Das meiste ging für Briefmarken drauf."], ["filch", "… Behalten Sie die Marken."], ["erzaehler", "Vier Galleonen. Der Beutel wird schwerer. Sonst wird nichts leichter."]])
	else:
		await ui.say([["prod", "Was soll denn da drinstehen?"], ["filch", "Dass man es lassen kann. Und trotzdem jeden Morgen aufsteht. Und dass der Boden sauber wird. Von HAND."], ["prod", "Das kauft doch keiner."], ["filch", "Ich nehm eins."]])
	await ui.fade(1.0, 0.5)
	pr.queue_free()
	g.cine_end()
	g.audio.set_outdoors(true)
	var tor: Dictionary = gs.laden.tor
	_setz((tor.o as Vector3) + Basis(Vector3.UP, tor.h) * Vector3(0, 0, 1.2), tor.h)
	await ui.fade(0.0, 0.4)

# ---------------------------------------------------------------- Abrechnung
func punkte() -> Dictionary:
	var kauf := 0
	for k in gekauft:
		kauf += 8 if int(gekauft[k]) > 0 else 3
	var p := { "Einkäufe": kauf, "Restgeld": mini(24, gold), "Kakao": kakao / 10, "Karrenfahrt": magen / 10, "Bücher": buecher, "Zwillinge": 10 if zwillinge == 2 else 0, "Begegnungen": (3 if stab else 0) + (3 if prod >= 0 else 0) + (2 if eis else 0) + (1 if blick else 0) }
	return p

func _ergebnis() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.4)
	ui.set_objective("")
	ui.show_hud(false)
	var pk := punkte()
	var p := 0
	for k in pk:
		p += int(pk[k])
	p = clampi(p, 0, 100)
	g.erfolge.gib("einkaufstag", true)
	var pd: Dictionary = g._progress()
	var best := maxi(p, int(pd.get("einkaufstag", 0)))
	pd["einkaufstag"] = best
	g._store_progress(pd)
	Tagesheft.melden(g, "einkaufstag", p)
	if g.dev_mode != "":
		print("DEV: Einkaufstag %d Punkte %s, Gold %d, Käufe %s, %d s" % [p, pk, gold, gekauft, int(uhr)])
	_setz(Vector3(0, 0, 9.0), PI)
	g.cine_begin()
	g.cine_shot(Vector3(1.4, 1.6, 6.4), Vector3(-0.2, 1.3, 9.0), 46.0)
	await ui.fade(0.0, 0.4)
	await ui.say([
		["filch", "Kessel. Futter. Sauerei-Entferner. Schleim. Und %d Galleonen übrig." % gold if gold > 0 else "Kessel. Futter. Sauerei-Entferner. Schleim. Und ein leerer Beutel."],
		["filch", ["McGonagall wird „nun“ sagen. „Nun, Mr. Filch.“ Das ist bei ihr ein Lob.", "Morgen kommen vierhundert Kinder. Mit SCHUHEN."].pick_random()],
		["filch", "Und zurück geht's zu Fuß." if kakao < 40 else "Und zurück nehmen wir den Zug. Der hat wenigstens Schienen."]])
	g.cine_end()
	g.control_lock = true
	ui.show_hud(false)
	var info := ""
	for k in pk:
		info += "%s: [b]%d[/b]   " % [k, pk[k]]
	info += "\n\nQuittung für McGonagall: [i]„%s“[/i]\nBester Einkaufstag bisher: %d von 100" % [["Es wurde eingekauft. Mehr ist nicht zu sagen.", "Alles da. Der Rest ist Fahrgeld.", "Sparsam. Sauber. Schleimig.", "So billig war Hogwarts seit 1743 nicht."][clampi(p / 26, 0, 3)], best]
	var c: int = await g.choose("Einkaufstag: %d von 100" % p, ["Noch ein Einkaufstag", "Hauptmenü"], info, false)
	g.control_lock = true
	if c == 1:
		g._restart(false)
		await g.get_tree().create_timer(30.0).timeout
	await ui.fade(1.0, 0.3)
