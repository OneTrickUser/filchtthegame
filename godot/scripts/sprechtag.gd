# Elternsprechtag bei Filch: Dumbledore hielt das für eine „reizende Idee“. Alle paar Tage sitzen drei Eltern vor dem Büro.
# Filch hört zu, antwortet (schleimen, ehrlich oder Filch pur) – und muss mit den Folgen leben.
class_name Sprechtag
extends Node3D

const TAFEL := Vector3(-2.5, 0, -57.4)
const STUHL := Vector3(-0.7, 0, -62.85)
const GAST := Vector3(-0.7, 0, -65.15)

# wer, Modell, Name, Themen: [ was sie sagen, [ Knopf, Filch, Antwort, Folgen ] × 3 ]
# Folgen: e = Eltern zufrieden, l = Lehrer, s = Schüler, k = Sickel
const ELTERN := [
	{ "id": "molly", "file": "e_molly", "name": "Mrs. Weasley", "themen": [
		{ "sagt": [["molly", "Mr. Filch! Ich habe siebzehn Eulen von Ihnen bekommen. In EINER Woche. Zwölf davon waren nur das Wort „ZWILLINGE“."], ["filch", "Bei der dreizehnten ist mir die Tinte ausgegangen."]],
			"info": "Mrs. Weasley will wissen, was Fred und George angestellt haben.", "wahl": [
			["Alles vorlesen (Akte, vier Kilo)", "Hier. Fred und George. Band eins von SECHS.", "Das … das waren BEIDE? Mit der Kloschüssel?! Na WARTET. Haben Sie Pergament? ROTES?", { "e": 2, "l": 2, "s": -3 }],
			["„Es sind gute Jungs. Irgendwo. Tief.“", "Es … sind … gute …. Ich krieg's nicht raus. Es sind JUNGS.", "Ach, Mr. Filch! Das hat noch nie jemand über sie gesagt. Hier, selbst gestrickt.", { "e": 3, "s": 2, "k": 2 }],
			["Ketten vorschlagen", "Früher hätte man sie an den Knöcheln aufgehängt. Ich hab die Ketten noch. FRISCH GEÖLT.", "An den KNÖCHELN?! … Wie lange denn? Nur interessehalber.", { "e": 0, "l": -1, "s": -1 }]] },
		{ "sagt": [["molly", "Ich habe sieben Kinder, Mr. Filch. SIEBEN. Und keins davon kann einen Teller zur Spüle tragen."], ["filch", "Das deckt sich mit meinen Beobachtungen."], ["molly", "Wie kriegen SIE das hier sauber?!"]],
			"info": "Mrs. Weasley fragt nach dem Geheimnis sauberer Böden.", "wahl": [
			["Putzgeheimnis verraten", "Essig. Heißes Wasser. Und Hass.", "HASS! Natürlich! Ich hab immer Zitrone genommen!", { "e": 3, "l": 1 }],
			["Angeben", "Angeborenes Talent. Und dreißig Jahre ohne Urlaub.", "Dreißig Jahre? Sie armer Mann. Sie sind ja ganz DÜNN! Essen Sie das. SOFORT.", { "e": 2, "k": 3 }],
			["„Weniger Kinder.“", "Fangen Sie mit weniger Kindern an.", "… Arthur sagt das auch. Aber leiser.", { "e": -2, "s": 1 }]] }] },
	{ "id": "augusta", "file": "e_augusta", "name": "Mrs. Longbottom", "themen": [
		{ "sagt": [["augusta", "Longbottom. Augusta. Ich komme wegen meines Enkels. Und nein, der Geier auf dem Hut ist nicht lebendig. Er schaut nur so."], ["filch", "Der schaut wie ich."], ["augusta", "Das hatte ich höflich übergehen wollen."]],
			"info": "Neville hat schon wieder das Passwort verloren – und die Kröte.", "wahl": [
			["Neville loben", "Der Junge hat neulich seine Fußspuren selber weggewischt. Mit dem ÄRMEL. Aber gewischt.", "Weggewischt? Freiwillig? … Sein Vater hat auch immer aufgeräumt. Setzen Sie das in die Zeitung.", { "e": 3, "s": 3 }],
			["Sich über die Kröte beschweren", "Die Kröte war in meinem Eimer. In meinem Tee. In meinem BETT.", "In Ihrem Bett? Dann hat das Tier noch weniger Geschmack, als ich dachte.", { "e": 0, "s": -1 }],
			["Fundgebühr verlangen", "Elfmal Kröte gefunden. Macht elf Mal Finderlohn. Mit Zinsen.", "Drei Sickel. Und Sie sagen dem Jungen, es sei umsonst gewesen.", { "e": -1, "k": 3 }]] },
		{ "sagt": [["augusta", "Zu meiner Zeit hatte der Hausmeister eine PEITSCHE."], ["filch", "Zu MEINER Zeit auch. Man hat sie mir weggenommen. Zusammen mit der Freude."], ["augusta", "Und? Wie halten Sie dann Ordnung?"]],
			"info": "Mrs. Longbottom prüft, ob Filch streng genug ist.", "wahl": [
			["Den Blick zeigen", "Mit dem Blick. … Sehen Sie?", "Hm. Nicht schlecht. Üben Sie ihn von unten, dann sieht man die Nasenhaare.", { "e": 3, "l": 1 }],
			["„Mit Verständnis und Geduld.“", "Mit Verständnis. Und … Ge… Geduld.", "Lügen Sie eine alte Frau nicht an, junger Mann.", { "e": -2, "s": 2 }],
			["Die Katze zeigen", "Mrs. Norris hält hier Ordnung. Ich mach nur den Boden.", "ENDLICH jemand mit Rückgrat. Die Katze, meine ich.", { "e": 2, "l": 1 }]] }] },
	{ "id": "xeno", "file": "e_xeno", "name": "Mr. Lovegood", "themen": [
		{ "sagt": [["xeno", "Mr. Filch! Vom Klitterer. Ich habe nur eine Frage: Seit wann verheimlichen Sie die Schlickschlupfe in Ihrem Putzwasser?"], ["filch", "Seit WAS?"], ["xeno", "Aha! „Seit wann“ hat er gesagt! Notiert!"]],
			"info": "Der Klitterer möchte eine Titelgeschichte.", "wahl": [
			["Interview geben", "Schreiben Sie: SCHUHE. ABTRETEN. In Großbuchstaben. Auf SEITE EINS.", "„Geheimcode des Hausmeisters: SCHUHE ABTRETEN.“ Das wird mein größter Erfolg seit dem Schrumpfhörnigen Schnarchkackler!", { "e": 3, "s": 2, "k": 2 }],
			["Schlickschlupfe verkaufen", "Klar hab ich die. Eimer voll. Fünf Sickel. Rühren nicht vergessen.", "FÜNF?! Der Letzte wollte zwanzig! Und der hatte nur Kaulquappen!", { "e": 2, "k": 5, "l": -2 }],
			["Rauswerfen", "RAUS! Und die Tür zu! Von AUSSEN!", "Er schreit. Klassischer Nargel-Befall. Ich lasse Ihnen eine Zwiebel da.", { "e": -2, "k": 1 }]] },
		{ "sagt": [["xeno", "Meine Luna schreibt, ihre Schuhe verschwinden. Und dass Sie der Einzige sind, der sie je zurückgebracht hat."], ["filch", "Die lagen im Weg. Schuhe gehören an Füße."], ["xeno", "Das ist der schönste Satz, den ich je gehört habe."]],
			"info": "Mitschüler verstecken Lunas Sachen.", "wahl": [
			["„Ich hab ein Auge drauf.“", "Wer Schuhe versteckt, schrubbt bei mir. Barfuß. Im FEBRUAR.", "Sie sind ein guter Mensch, Mr. Filch. Ich drucke das nicht. Das glaubt ja keiner.", { "e": 3, "s": 3, "l": 2 }],
			["Finderlohn verlangen", "Pro Schuh ein Sickel. Pro Paar zwei. Ich bin ja kein Unmensch.", "Nehmen Sie vier. Einer davon ist aus Butter, passen Sie auf.", { "e": 1, "k": 4 }],
			["Schulter zucken", "Kinder. Gemeines Pack. War ich ja auch mal.", "Sie waren gemein?", { "e": 0 }]] }] },
	{ "id": "granger", "file": "e_granger", "name": "Dr. Granger (Zahnarzt)", "themen": [
		{ "sagt": [["granger", "Granger, guten Tag. Wir sind ja keine … also, wir sind Zahnärzte. Unsere Tochter sagt, Sie seien … oh. OH. Darf ich mal? Weit aufmachen, bitte."], ["filch", "WAGEN SIE ES NICHT."], ["granger", "Das ist ja faszinierend. Der da hinten hat noch ANDERE Zähne."]],
			"info": "Dr. Granger kann nicht wegsehen.", "wahl": [
			["Aaaaaaah.", "Aaaaaaaaah.", "Schatz, komm mal rein! Und bring die KAMERA! … Hier, eine Zahnbürste. Nehmen Sie zwei. Nehmen Sie ALLE.", { "e": 4, "k": 1 }],
			["„Die sind alle echt!“", "Alle echt! Und alle MEINE! Bis auf den grünen.", "Ich … schreibe Ihnen da mal was auf. Einen Kollegen. Einen MUTIGEN.", { "e": 1 }],
			["Zubeißen", "GRRRAH!", "Aua! … Interessanter Abdruck. Den behalte ich.", { "e": -3, "s": 3 }]] },
		{ "sagt": [["granger", "Unsere Hermine schreibt, sie sei in einem Kampf mit einem … TROLL gewesen. Das ist doch sicher ein Spitzname. Für einen Mitschüler?"], ["filch", "Ein … Spitzname."], ["granger", "Er ist also nicht vier Meter groß?"]],
			"info": "Die Grangers haben offenbar nur die Hälfte der Briefe bekommen.", "wahl": [
			["Lügen", "Der dicke Goyle. Vierte Klasse. Großer Bursche. Riecht streng.", "Ach, Gott sei Dank! Wir dachten schon, das sei hier GEFÄHRLICH!", { "e": 3, "l": 3 }],
			["Die Wahrheit", "Vier Meter. Mit Keule. Ich hab die Kloschüsseln einzeln eingesammelt.", "… Schatz? Wo steht das Auto?", { "e": -3, "l": -3, "s": 1 }],
			["Den Trollzahn schenken", "Hier. Backenzahn. Selber gefunden. Für die Praxis.", "Das ist … das ist KARIES! In der GRÖSSE! Das wird ein Vortrag!", { "e": 4, "k": 3 }]] }] },
	{ "id": "lucius", "file": "g_lucius_malfoy", "name": "Lucius Malfoy", "themen": [
		{ "sagt": [["lucius", "Filch. Mein Sohn wurde gestern von Ihnen angeschrien. Er hat sich beinahe die Frisur ruiniert."], ["filch", "Er hat in mein Putzwasser GESPUCKT."], ["lucius", "Ein Malfoy spuckt nicht. Er veredelt."]],
			"info": "Lucius Malfoy erwartet eine Entschuldigung. Schriftlich. Auf teurem Papier.", "wahl": [
			["Sich entschuldigen", "Ent… schul… di… *hust* … gung.", "Na also. Hier, kaufen Sie sich etwas Hübsches. Einen zweiten Mantel. Zum Verbrennen des ersten.", { "e": 3, "k": 4, "s": -2 }],
			["Rechnung schreiben", "Einmal Wasser wechseln: zwei Sickel. Gespuckt von einem Malfoy: ZEHN.", "Zehn? … Geben Sie her. Die hänge ich gerahmt auf. Als Beweis, wie teuer wir sind.", { "e": 0, "k": 6 }],
			["Ihm den Eimer hinhalten", "Dann veredeln Sie mal. Der Flur ist lang.", "Das … wird mein Vater … ICH bin der Vater. Das wird ein NACHSPIEL haben!", { "e": -4, "s": 6, "l": 1 }]] },
		{ "sagt": [["lucius", "Ich nehme an, diese … Katze … ist noch da."], ["norris", "Fauch."], ["lucius", "Sie ist mir auf den Umhang getreten. Samt, Filch. Handgewebt. Von Leuten, die ich nicht grüße."]],
			"info": "Pfotenabdrücke auf Malfoys Samt.", "wahl": [
			["Umhang bürsten", "Halten Sie still. … So. Jetzt sehen Sie aus wie die Katze.", "Hm. Glänzt sogar. Sagen Sie niemandem, dass Sie mich berührt haben.", { "e": 2, "k": 3 }],
			["Mrs. Norris verteidigen", "Sie hat sich die Pfoten vorher GEPUTZT. Können Sie das von sich auch sagen?", "Ich … wie bitte? Meine Pfoten?!", { "e": -2, "s": 2, "l": 2 }],
			["„Der Abdruck kostet extra.“", "Echtes Norris-Original. Andere zahlen dafür.", "Tatsächlich? … Wie viel hat Fudge geboten?", { "e": 1, "k": 5 }]] }] },
]

var g
var fr
var its: Array = []
var da: Array = []
var warten: Array = []
var laeuft := false
var cd := 6.0

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Sprechtag"

# alle vier Tage; wer drankommt, wechselt durch, jedes Mal mit einem anderen Anliegen
func nummer() -> int:
	return (int(g.day) + 1) / 4

func offen() -> bool:
	return int(g.chapter) >= 5 and int(g.day) % 4 == 3 and g.story_done and not g.dark_level and g.castle != null and fr.annex != null \
		and not g.day_done.has("sprechtag") and (fr.vf == null or fr.vf.art == "")

func gaeste() -> Array:
	var n := nummer()
	var r: Array = []
	for i in 3:
		var k := ((n - 1) * 3 + i)
		r.append([ELTERN[k % 5], (k / 5) % 2])
	return r

func liste() -> Array:
	if not offen():
		return []
	return [{ "id": "sprechtag", "title": "Elternsprechtag", "area": "castle", "status": "open", "pay": "je nach Laune der Eltern", "spawn": Callable(),
		"desc": "Dumbledore hielt es für eine reizende Idee: Drei Eltern warten im Korridor vor dem Büro und wollen mit Filch reden. Schleimen, ehrlich sein oder ganz Filch bleiben – alles hat Folgen." }]

func _weg() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	for n in da + warten:
		if is_instance_valid(n):
			n.queue_free()
	da.clear()
	warten.clear()
	laeuft = false

func spawn() -> void:
	_weg()
	if not offen():
		return
	var i := 0
	for e in gaeste():
		var n: Npc = g.make_npc(e[0].file, Vector3(-2.55, 0, -54.4 + i * 1.15), PI / 2, "adult")
		n.set_map(e[0].name, true)
		n.set_solid(true)
		if g.crowd:
			g.crowd.doppelt(n)
		_hut(n, e[0].id)
		warten.append(n)
		i += 1
	its.append(g.add_interact({ "pos": Vector3(-1.7, 0, -53.3), "r": 2.3, "who": "filch", "label": "Sprechstunde beginnen", "rang": 0.4,
		"cond": func(): return not laeuft and offen() and not g.turnier_an and not (fr.ns and fr.ns.laeuft), "on_done": func(): await _beginn() }))

# der ausgestopfte Geier auf Mrs. Longbottoms Hut
func _hut(n: Npc, id: String) -> void:
	if id != "augusta":
		return
	var v := Node3D.new()
	var dunkel := HdMat.surf("velvet", Color(0.16, 0.13, 0.11), {})
	var haut := StandardMaterial3D.new()
	haut.albedo_color = Color(0.62, 0.36, 0.3)
	haut.roughness = 0.7
	var teil := func(r: float, p: Vector3, s: Vector3, m: Material, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = r
		sm.height = r * 2.0
		sm.radial_segments = 20
		sm.rings = 12
		mi.mesh = sm
		mi.material_override = m
		mi.position = p
		mi.scale = s
		mi.rotation = rot
		v.add_child(mi)
	teil.call(0.075, Vector3(0, 0.07, -0.01), Vector3(0.85, 1.0, 1.25), dunkel, Vector3(-0.35, 0, 0))
	for s in [-1.0, 1.0]:
		teil.call(0.07, Vector3(0.058 * s, 0.07, -0.03), Vector3(0.32, 0.95, 1.5), dunkel, Vector3(-0.5, 0.15 * s, 0.12 * s))
	teil.call(0.07, Vector3(0, 0.02, -0.12), Vector3(0.55, 0.2, 1.0), dunkel, Vector3(-0.5, 0, 0))
	teil.call(0.036, Vector3(0, 0.125, 0.055), Vector3(1.5, 0.55, 1.2), HdMat.surf("velvet", Color(0.72, 0.68, 0.6), {}))
	teil.call(0.018, Vector3(0, 0.155, 0.078), Vector3(0.9, 2.0, 0.9), haut, Vector3(0.5, 0, 0))
	teil.call(0.026, Vector3(0, 0.187, 0.1), Vector3(0.85, 0.9, 1.15), haut)
	var schnabel := StandardMaterial3D.new()
	schnabel.albedo_color = Color(0.2, 0.17, 0.12)
	schnabel.roughness = 0.35
	teil.call(0.012, Vector3(0, 0.181, 0.135), Vector3(0.7, 0.8, 1.8), schnabel, Vector3(0.5, 0, 0))
	for s in [-1.0, 1.0]:
		teil.call(0.0045, Vector3(0.019 * s, 0.194, 0.112), Vector3.ONE, schnabel)
	n.am_kopf(v, HUT_SITZ)

const HUT_SITZ := Vector3(0, 0.12, 0.10)

func _process(dt: float) -> void:
	if laeuft or g.state != "play" or g.in_cine or g.ui.dialog_active:
		return
	if its.is_empty() and Engine.get_process_frames() % 40 == 10 and offen():
		spawn()
	if warten.is_empty() or not is_instance_valid(warten[0]) or g.filch == null:
		return
	cd -= dt
	if cd <= 0.0 and g.filch.global_position.distance_to(warten[0].global_position) < 9.0:
		cd = randf_range(6.0, 10.0)
		var n: Npc = warten.pick_random()
		n.look_target = g.filch
		n.say_bubble(["Ist das hier die Schlange?", "Ich warte seit einer STUNDE.", "Riecht das hier immer so?", "Nach Ihnen. Nein, wirklich. NACH Ihnen.", "Tropft es hier von der Decke?", "Der Boden glänzt ja! Darf man da drauf?"].pick_random(), 2.8)

func _beginn() -> void:
	if laeuft:
		return
	laeuft = true
	g.day_done["sprechtag"] = 1
	var zufrieden := 0
	var geld := 0
	var lehrer := 0.0
	var schueler := 0.0
	var alt: Vector3 = g.filch.global_position
	var alt_kat: Vector3 = g.cat.global_position
	g.control_lock = true
	await g.ui.say([["filch", "Elternsprechtag. „Reizende Idee“, hat er gesagt. „Sie können doch so gut mit Menschen“, hat er gesagt."], ["norris", "Mrrr."], ["filch", "Eben. Der ERSTE bitte!"]])
	await g.ui.fade(1.0, 0.4)
	g.cine_begin()
	g.filch.set_physics_process(false)
	g.filch.global_position = STUHL + Vector3(0, Annex.Y0, -0.02)
	g.filch.yaw = PI
	g.filch.rig.sit = 1.0
	g.filch.rig.seat_h = 0.46
	g.place_actor(g.cat, Vector3(0.75, Annex.Y0, -63.3), PI)
	var liste_ := gaeste()
	for i in liste_.size():
		var E: Dictionary = liste_[i][0]
		var T: Dictionary = E.themen[liste_[i][1]]
		var n: Npc = warten[i]
		n.set_solid(false)
		n.global_position = GAST + Vector3(0, Annex.Y0, 0)
		n.face(0.0)
		n.look_target = g.filch
		_kamera(0)
		await g.ui.fade(0.0, 0.35)
		for z in T.sagt:
			_kamera(1 if z[0] == "filch" else 0, float(n.head_h))
			await g.ui.say([z])
		_kamera(2)
		var c: int = await g.choose(E.name, (T.wahl as Array).map(func(w): return w[0]), T.info, false)
		g.control_lock = true
		var w: Array = T.wahl[clampi(c, 0, 2)]
		_kamera(1)
		await g.ui.say([["filch", w[1]]])
		_kamera(0, float(n.head_h))
		var F: Dictionary = w[3]
		g.audio.play("success" if int(F.get("e", 0)) > 0 else "alert", -12.0)
		await g.ui.say([[E.id, w[2]]])
		zufrieden += int(F.get("e", 0))
		geld += int(F.get("k", 0))
		lehrer += float(F.get("l", 0))
		schueler += float(F.get("s", 0))
		g.ruf.wege["st_" + E.id] = 1
		await g.ui.fade(1.0, 0.3)
		n.queue_free()
	g.filch.rig.sit = 0.0
	g.filch.rig.seat_h = -1.0
	g.filch.set_physics_process(true)
	g.cine_end()
	g.place_actor(g.cat, alt_kat, 0.0)
	g.place_actor(g.filch, alt, 0.0)
	g.set_camera_behind(g.filch)
	await g.ui.fade(0.0, 0.4)
	var satz := "Drei Eltern. Null Verletzte. Dumbledore wird enttäuscht sein." if zufrieden >= 5 else ("Drei Eltern, drei Köpfe zu viel. Aber sie sind WEG." if zufrieden >= 0 else "Die kommen nicht wieder. Genau so war das GEDACHT.")
	await g.say([["filch", satz]])
	if geld > 0:
		g.add_sickel(geld, "Elternsprechtag")
	if schueler != 0.0:
		g.ruf.add("schueler", schueler, "Elternsprechtag")
	g.add_ansehen(lehrer + zufrieden * 0.5 if absf(lehrer + zufrieden * 0.5) >= 1.0 else 1.0, "Elternsprechtag: " + ("lauter zufriedene Eltern" if zufrieden >= 5 else ("ging so" if zufrieden >= 0 else "Beschwerden bis Weihnachten")))
	if g.dev_mode != "":
		print("DEV: Sprechtag zufrieden ", zufrieden, " Sickel ", geld, " Lehrer ", lehrer, " Schüler ", schueler)
	if ELTERN.all(func(x): return g.ruf.wege.has("st_" + x.id)):
		g.erfolge.gib("sprechtag")
	_weg()

func _kamera(art: int, kopf := 1.7) -> void:
	var y := Annex.Y0
	match art:
		0: g.cine_shot(Vector3(0.15, y + 1.5, -62.55), Vector3(-0.72, y + clampf(kopf - 0.12, 1.35, 1.75), -65.15), 36.0)      # über Filchs Schulter auf den Gast
		1: g.cine_shot(Vector3(-0.05, y + 1.45, -64.75), Vector3(-0.72, y + 1.13, -62.85), 36.0)     # auf Filch hinter dem Schreibtisch
		2: g.cine_shot(Vector3(2.0, y + 1.75, -63.6), Vector3(-1.1, y + 1.05, -64.0), 58.0)          # beide von der Seite
