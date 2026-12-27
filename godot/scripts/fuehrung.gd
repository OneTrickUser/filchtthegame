# Schlossführung: Filch zeigt einer Kindergruppe das Schloss (freies Spiel, tagsüber). Die Kinder laufen im Gänsemarsch hinterher, bleiben
# dauernd irgendwo stehen und wollen je nach Gruppe Fakten, Grusel oder Quatsch hören. Am Ende gibt es Bewertungen. In Eulen.
class_name Fuehrung
extends Node3D

const TREFF := Vector3(-7.0, 0, -9.5)
const ZAHL := 6
const MODELLE := ["kid1", "kid2", "kid3", "kid4", "kid2", "kid3"]
const NAMEN := ["Pippa", "Oskar", "Mathilda", "Benno", "Wilma", "Theo"]
enum { FAKTEN, GRUSEL, QUATSCH }
const ART := ["Fakten", "Grusel", "Quatsch"]
const GRUPPEN := [
	{ "name": "Die Bücherwürmer", "mag": FAKTEN, "hasst": QUATSCH, "hallo": [["kind", "Guten Tag. Wir haben „Eine Geschichte von Hogwarts“ gelesen. Alle. Zweimal."], ["filch", "Na prima. Sechs kleine Grangers."], ["kind", "Wir haben Fragen MITGEBRACHT. Nach Themen sortiert."]] },
	{ "name": "Die Mutprobe", "mag": GRUSEL, "hasst": FAKTEN, "hallo": [["kind", "Gibt's hier LEICHEN?"], ["filch", "… Endlich mal vernünftige Kinder."], ["kind", "Mein Bruder sagt, hier hat's Ketten. Und eine Schlange. Und dich!"]] },
	{ "name": "Die Weasley-Cousins", "mag": QUATSCH, "hasst": FAKTEN, "hallo": [["kind", "Ist das dein ECHTES Gesicht?"], ["filch", "Haare rot. Hosen geflickt. Ich ahne etwas."], ["kind", "Fred und George haben gesagt, du bist der Lustigste hier!"]] },
	{ "name": "Der Kindergeburtstag", "mag": -1, "hasst": -1, "hallo": [["kind", "Pippa hat GEBURTSTAG!"], ["filch", "Mein Beileid."], ["kind", "Jeder darf sich bei einer Station was wünschen. Hat Mama gesagt."], ["filch", "Eure Mama ist nicht hier."], ["kind", "Mama ist IMMER hier."]] },
]
const STATIONEN := [
	{ "titel": "Der Brunnen", "wo": Vector3(13.9, 0, 5.2), "text": [
		"„Erbaut 1487. Fasst neunhundert Liter. Enthält zurzeit vierhundert Liter Wasser und fünfhundert Liter Schülerkram.“",
		"„Hier ist einer reingefallen. 1712. Man hört ihn noch gurgeln. Kommt näher. NÄHER.“",
		"„Das ist Dumbledores Badewanne. Donnerstags. Nicht hingucken, falls eine Mütze schwimmt.“"],
		"echo": ["Neunhundert Liter! Ich schreib das auf!", "ICH HÖR IHN! ICH HÖR IHN GURGELN!", "Iiiih! Hat er da eine ENTE drin?"] },
	{ "titel": "Die Rüstungen", "wo": Vector3(1.6, 0, -34.0), "text": [
		"„Mailänder Plattenrüstung. Achtundzwanzig Kilo. Wird jeden Dienstag geölt. Von MIR. Von Hand.“",
		"„Die Ritter hat man nie rausbekommen. Klopft mal. … Seht ihr. Keiner macht auf.“",
		"„Das sind keine Rüstungen. Das sind Mülleimer für sehr große Leute.“"],
		"echo": ["Achtundzwanzig Kilo sind sechsundfünfzig Kaninchen!", "Es hat ZURÜCKGEKLOPFT!", "Ich hab meinen Apfel reingetan!"] },
	{ "titel": "Das Hausmeisterbüro", "wo": Vector3(1.3, Annex.Y0, -61.9), "text": [
		"„Zweihundertelf Schubladen. Davon zwei nur für Fred und George Weasley. Die klemmen.“",
		"„Die Ketten an der Decke sind frisch geölt. Für ALLE FÄLLE. Fragt nicht, für welche.“",
		"„Hier wohnt der Osterhase. Er ist in Schublade vier. Er hat die Vorschriften missachtet.“"],
		"echo": ["Sind die alphabetisch? … Sie sind ALPHABETISCH! *seufz*", "Darf ich da mal hängen? Nur kurz?", "Lass den Hasen FREI!"] },
	{ "titel": "Der Kerker", "wo": Vector3(-21.0, Annex.Y0, 15.5), "text": [
		"„Vier Grad im Sommer, drei im Winter. Gebaut gegen Belagerung, genutzt für Zaubertränke. Schlechter Tausch.“",
		"„Hier unten wohnt Professor Snape. Freiwillig. Merkt euch das Gesicht, falls ihr ihn seht. Er merkt sich EURES.“",
		"„Riecht ihr das? Das ist Zaubertrank. Oder Goyle. Man gewöhnt sich an beides nicht.“"],
		"echo": ["Das sind 277 Kelvin!", "Da hat was GEATMET!", "Goyle! Goyle! Goyle! Goyle!"] },
	{ "titel": "Das Treppenhaus", "wo": Vector3(13.0, Annex.Y0, 15.0), "text": [
		"„Hundertzweiundvierzig Treppen. Ich habe sie alle gewischt. Freitags führen einige woandershin. Dann wische ich DORT.“",
		"„Manche Stufen fehlen. Manche SCHÜLER auch. Ich habe da eine Theorie.“",
		"„Die Treppen bewegen sich, weil sie kitzlig sind. Deswegen darf hier keiner rennen. Sonst LACHEN sie.“"],
		"echo": ["Hundertzweiundvierzig mal wie viele Stufen?!", "Wie viele Schüler? Kann man die zählen?", "Hihi! Kutschikutschi, Treppe!"] },
]
const ABLENKUNG := ["Boah, guck mal, eine FLIEGE!", "Mein Schuh ist offen.", "Ich muss mal.", "Ist das GOLD?", "Ich wohn jetzt hier.", "Wer ist der Mann auf dem Bild?", "Ich hab einen Stein gefunden!", "Mir ist langweilig.", "Ich zähl die Fugen!", "Psst. Ich bin unsichtbar."]
const ZURUECK := ["Na GUT.", "Ich komm ja schon!", "Der Stein kommt mit!", "Aber ich muss IMMER noch.", "Fünfhundertzwölf Fugen!"]
const KATZE := ["KATZE! KATZE! KATZE!", "Sie hat mich ANGESCHAUT!", "Darf ich die behalten?"]

var g
var fr
var laeuft := false
var gruppe := {}
var kinder: Array = []          # { n: Npc, name, weg: bool, it, mk, s (Abstand hinter Filch) }
var spur: Array = []            # Brotkrumen: Filchs Weg
var station := 0
var punkte := {}
var stile: Array = []
var wunsch := -1
var naechste := 0.0
var uhr := 0.0
var takt := 0.0
var its: Array = []
var mk = null
var schild: Node3D
var tag := 0
var tuer_yaw := 0.0
var eingesammelt := 0
var rng := RandomNumberGenerator.new()

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Fuehrung"
	rng.randomize()
	if g.castle == null or fr.annex == null or int(g.chapter) < 3 or int(g.chapter) > 9:
		return
	schild = HdProps.make("Schild", TREFF, 0.5)
	add_child(schild)
	var l: Label3D = fr.annex.st.label("Schlossführung\nHeute", TREFF + Vector3(0, 1.95, 0), 34, Color(0.95, 0.9, 0.75), 0.5, 8)
	if l and l.get_parent() != null:
		l.visible = da()
		schild.set_meta("text", l)
	schild.visible = da()
	g.add_interact({ "pos": TREFF, "r": 1.9, "who": "filch", "label": "Schlossführung beginnen", "immer": true, "extra": true,
		"cond": func(): return not laeuft and da() and not g.dark_level and not g.day_done.has("fuehrung"), "on_done": func(): await _fragen() })

func da() -> bool:
	return g.story_done and int(g.chapter) >= 3 and int(g.chapter) <= 9

func buch() -> Dictionary:
	if not g.ruf.wege.has("fuehr"):
		g.ruf.wege["fuehr"] = { "n": 0, "best": 0 }
	return g.ruf.wege["fuehr"]

func liste() -> Array:
	if g.castle == null or fr.annex == null or not da():
		return []
	return [{ "id": "fuehrung", "title": "Schlossführung", "area": "castle", "status": "done" if g.day_done.has("fuehrung") else "open", "pay": "bis 12 Sickel Trinkgeld", "spawn": Callable(),
		"desc": "Tagsüber am Schild im Hof: sechs Besucherkinder, fünf Stationen, ein Hausmeister. Jede Gruppe will etwas anderes hören, Fakten, Grusel oder Quatsch. Wer stehen bleibt, muss eingesammelt werden; Mrs. Norris kann das auch.\nFührungen: %d · Bestes: %d von 100." % [int(buch().n), int(buch().best)] }]

func _fragen() -> void:
	if (fr.vf and fr.vf.art != "" and not g.day_done.has("vorfall")) or (fr.ko and fr.ko.laeuft) or (fr.ns and fr.ns.laeuft) or g.turnier_an:
		g.ui.toast("Erst das andere. Kinder riechen Chaos.", 2.4)
		return
	if int(buch().n) == 0:
		await g.say([["filch", "Ein Schild. „Schlossführung. Eintritt: ein Lächeln.“ WER hat das aufgehängt?"], ["dumbledore", "Ich, Argus. Die Geschwister unserer Schüler sind zu Besuch. Sie wollen das Schloss sehen."],
			["filch", "Und wer macht die Führung?"], ["dumbledore", "Jemand, der jeden Winkel kennt."], ["filch", "Oh nein."], ["dumbledore", "Es gibt Trinkgeld."], ["filch", "… Wie VIEL Trinkgeld?"]])
	var c: int = await g.choose("Schlossführung", ["Kinder einsammeln!", "Heute nicht"], "Sechs Kinder, fünf Stationen, zurück zum Schild. Achte darauf, was die Gruppe hören will.\n[b]Bleibt eins stehen:[/b] hingehen und anschnauzen. Oder Mrs. Norris schicken (%s)." % g.settings.name_von("switch"), true)
	if c == 0:
		await starten()

# ---------------- Ablauf ----------------
func starten() -> void:
	laeuft = true
	tag = int(g.day)
	station = 0
	punkte = { "Stationen": 0, "Vollzählig": 0, "Pünktlich": 0 }
	stile.clear()
	uhr = 0.0
	eingesammelt = 0
	wunsch = -1
	gruppe = GRUPPEN[rng.randi() % GRUPPEN.size()]
	g.control_lock = true
	await g.ui.fade(1.0, 0.3)
	if not is_inside_tree():
		return
	g.place_actor(g.filch, TREFF + Vector3(1.4, 0.05, 1.6), PI)
	spur.clear()
	var reihe := MODELLE.duplicate()
	reihe.shuffle()
	for i in ZAHL:
		var p := TREFF + Vector3(-1.4 + (i % 3) * 1.05, 0, -1.9 - (i / 3) * 0.95)
		var n: Npc = g.make_npc(reihe[i % reihe.size()], p, 0.35, "student")
		n.set_solid(false)
		n.geist = true
		n.look_target = g.filch
		n.set_map(NAMEN[i], false)
		var k := { "n": n, "name": NAMEN[i], "weg": false, "it": null, "mk": null, "gy": 0.0, "q": 0.32 * (1.0 if i % 2 == 0 else -1.0) }
		n.ground = func(_x, _z, _y): return float(k.gy)       # Höhe kommt aus Filchs Weg (Treppen!)
		kinder.append(k)
	g.set_camera_behind(g.filch)
	await g.ui.fade(0.0, 0.35)
	g.ui.show_card("Schlossführung", gruppe.name, "Sechs Kinder. Zwölf Schnürsenkel. Alle offen.", 2.4)
	await g.say(gruppe.hallo)
	if not laeuft:
		return
	g.control_lock = false
	naechste = 11.0
	_station()

func _station() -> void:
	if mk != null:
		g.remove_marker(mk)
		mk = null
	for i in its:
		g.remove_interact(i)
	its.clear()
	if station < STATIONEN.size():
		var s: Dictionary = STATIONEN[station]
		mk = g.add_marker(s.wo, 2.4)
		if int(gruppe.mag) < 0:
			wunsch = rng.randi() % 3
		its.append(g.add_interact({ "pos": s.wo, "r": 2.3, "who": "filch", "label": "Erklären: %s" % s.titel, "immer": true, "rang": 2.0,
			"cond": func(): return laeuft and not g.control_lock, "on_done": func(): await _erklaeren() }))
	else:
		mk = g.add_marker(TREFF, 2.6)
		its.append(g.add_interact({ "pos": TREFF, "r": 2.6, "who": "filch", "label": "Führung beenden", "immer": true, "rang": 2.0,
			"cond": func(): return laeuft and not g.control_lock, "on_done": func(): await _ende() }))
	_ziel()

func dabei() -> int:
	return kinder.filter(func(k): return not k.weg).size()

func _ziel() -> void:
	var t: String = ("Führe die Gruppe: [b]%s[/b] (%d/%d)" % [STATIONEN[station].titel, station + 1, STATIONEN.size()]) if station < STATIONEN.size() else "Zurück zum [b]Schild im Hof[/b]"
	g.ui.set_objective(t)
	var weg := kinder.filter(func(k): return k.weg).map(func(k): return k.name)
	g.ui.set_bonus("Dabei: %d von %d%s" % [dabei(), ZAHL, "" if weg.is_empty() else " · es fehlt: " + ", ".join(weg)])

func _erklaeren() -> void:
	if dabei() < ZAHL - 2:
		g.ui.toast("Zu wenig Publikum. Erst einsammeln!", 2.0)
		return
	var s: Dictionary = STATIONEN[station]
	g.control_lock = true
	for k in kinder:
		if not k.weg:
			k.n.look_target = g.filch
	var op: Array = []
	var info := "Die Gruppe: [b]%s[/b]." % gruppe.name
	if wunsch >= 0:
		var wer: String = kinder[station % kinder.size()].name
		info += "\n%s: „%s“" % [wer, ["Ich wünsch mir was RICHTIGES. Mit Zahlen!", "Ich wünsch mir was GRUSELIGES!", "Ich wünsch mir was LUSTIGES!"][wunsch]]
	for t in s.text:
		op.append(t)
	var reihe := [0, 1, 2]
	for i in range(2, 0, -1):
		var j := rng.randi() % (i + 1)
		var x = reihe[i]; reihe[i] = reihe[j]; reihe[j] = x
	var c: int = await g.choose(s.titel, reihe.map(func(i): return op[i]), info, false)
	if not laeuft or c < 0:
		g.control_lock = false
		return
	var art: int = reihe[c]
	var mag: int = wunsch if wunsch >= 0 else int(gruppe.mag)
	var p := 14 if art == mag else (3 if art == int(gruppe.hasst) else 8)
	var satt: bool = stile.size() >= 2 and stile[-1] == art and stile[-2] == art and wunsch < 0
	if satt:
		p = mini(p, 11)
	stile.append(art)
	punkte.Stationen += p
	g.ui.toast(["„%s“ Die Gruppe tobt." % ART[art], "„%s“ geht so." % ART[art], "„%s“? Gähnen in Reihe zwei." % ART[art]][0 if p >= 11 else (1 if p >= 8 else 2)], 2.2)
	g.audio.play("success" if p >= 11 else ("click" if p >= 8 else "fail"), -8.0)
	var da_: Array = kinder.filter(func(k): return not k.weg)
	if not da_.is_empty():
		g.bubble(da_[rng.randi() % da_.size()].n, s.echo[art] if p >= 8 else ["Wann gibt's Essen?", "Das stimmt doch gar nicht.", "Kann ich deinen Mopp haben?", "Mama erzählt das besser."][rng.randi() % 4], 3.0, 1.75)
	if satt:
		g.bubble(da_[0].n, "Das ist ja IMMER das Gleiche.", 2.4, 1.95)
	station += 1
	g.control_lock = false
	naechste = minf(naechste, 9.0)
	_station()

# ---------------- Gänsemarsch ----------------
func _process(dt: float) -> void:
	if schild and not schild.visible and g and da():
		schild.visible = true
		if schild.has_meta("text") and is_instance_valid(schild.get_meta("text")):
			schild.get_meta("text").visible = true
	if not laeuft or g.state != "play" or kinder.is_empty():      # leer: Blende am Anfang läuft noch
		return
	if int(g.day) != tag or g.dark_level:
		_abbruch()
		return
	uhr += dt
	takt -= dt
	var f: Vector3 = g.filch.global_position
	if spur.is_empty() or spur[0].distance_to(f) > 0.28:
		if not spur.is_empty() and spur[0].distance_to(f) > 5.0:      # durch eine Tür: alle hinterher
			spur.clear()
			tuer_yaw = g.filch.yaw
			var i := 0
			for k in kinder:
				if not k.weg:
					k.n.path.clear()
					k.n.global_position = f
					k.gy = f.y
					k["warte"] = 0.5 + 0.35 * i
					k.n.visible = false
					i += 1
		spur.push_front(f)
		if spur.size() > 60:
			spur.pop_back()
	if takt <= 0.0:
		takt = 0.2
		var reihe := 0
		for k in kinder:
			if k.weg:
				continue
			var ab: float = 1.5 + reihe * 0.85
			reihe += 1
			if k.get("warte", 0.0) > 0.0:
				k["warte"] = float(k.warte) - 0.2
				if k.warte > 0.0:
					continue
			if not k.n.visible and (spur.size() > 3 or uhr > 0.0):
				k.n.visible = true
				k.n.global_position = spur[-1]
				k.gy = spur[-1].y
			var z := _punkt(ab, k.q, reihe - 1)
			k.gy = z.y
			var d := Vector2(z.x - k.n.global_position.x, z.z - k.n.global_position.z).length()
			if d > 12.0:
				k.n.global_position = z
			elif d > 0.45:
				k.n.look_target = null
				k.n.go([z], clampf(d * 1.9, 1.3, 5.6))
			elif k.n.arrived():
				k.n.look_target = g.filch
	naechste -= dt
	if naechste <= 0.0 and not g.control_lock and not g.ui.dialog_active:
		naechste = rng.randf_range(11.0, 17.0) * g.schwer(1.35, 0.75)
		_ablenken()

func _punkt(ab: float, q: float, nr: int) -> Vector3:      # Stelle auf Filchs Weg, ab Meter hinter ihm, leicht versetzt
	var rest := ab
	for i in spur.size() - 1:
		var a: Vector3 = spur[i]
		var b: Vector3 = spur[i + 1]
		var l := a.distance_to(b)
		if l >= rest:
			var r := (b - a) / maxf(l, 0.001)
			return a + r * rest + Vector3(-r.z, 0, r.x) * q
		rest -= l
	# Weg noch zu kurz (gerade durch eine Tür): links und rechts neben dem Eingang aufstellen, bis Filch weitergeht
	var seit := Vector3(cos(tuer_yaw), 0, -sin(tuer_yaw))
	return spur[-1] + seit * (0.65 + 0.6 * (nr / 2)) * (1.0 if nr % 2 == 0 else -1.0)

func _ablenken() -> void:
	var frei: Array = kinder.filter(func(k): return not k.weg and k.n.visible)
	if frei.size() <= 3:
		return
	var k: Dictionary = frei[rng.randi() % frei.size()]
	k.weg = true
	k.n.path.clear()
	k.n.look_target = null
	k.n.rig.idle_type = ["look", "sway", "scratch"][rng.randi() % 3]
	g.bubble(k.n, ABLENKUNG[rng.randi() % ABLENKUNG.size()], 4.0, 1.75)
	k.mk = g.add_marker(func(): return k.n.global_position if is_instance_valid(k.n) else Vector3(0, -999, 0), 1.9)
	k.it = g.add_interact({ "pos": func(): return k.n.global_position if is_instance_valid(k.n) else Vector3(0, -999, 0), "r": 1.8, "who": "any", "immer": true, "rang": 1.5,
		"label": func(): return "„%s! WEITER!“" % k.name if g.active == g.filch else "%s anstarren" % k.name,
		"on_done": func(): _einsammeln(k) })
	g.audio.play("quietsch", -16.0, 1.5)
	_ziel()

func _einsammeln(k: Dictionary) -> void:
	if not k.weg:
		return
	k.weg = false
	eingesammelt += 1
	_los(k)
	k.n.rig.idle_type = ""
	var katze: bool = g.active == g.cat
	g.audio.play("meow" if katze else "v_filch%d" % (rng.randi() % 4), -6.0)
	g.bubble(k.n, (KATZE if katze else ZURUECK)[rng.randi() % (3 if katze else 5)], 2.4, 1.75)
	_ziel()

func _los(k: Dictionary) -> void:
	if k.mk != null:
		g.remove_marker(k.mk)
		k.mk = null
	if k.it != null:
		g.remove_interact(k.it)
		k.it = null

# ---------------- Ende ----------------
func _ende() -> void:
	g.control_lock = true
	var fehlt: Array = kinder.filter(func(k): return k.weg)
	punkte["Vollzählig"] = 15 - 5 * fehlt.size() if fehlt.size() < 3 else 0
	var soll: float = 300.0 * g.schwer(1.3, 0.85)
	punkte["Pünktlich"] = clampi(int(15.0 - maxf(0.0, uhr - soll) / 10.0), 0, 15)
	if not fehlt.is_empty():
		await g.say([["kind", "Du, Herr Filch? Da fehlt %s." % ", ".join(fehlt.map(func(k): return k.name))], ["filch", "Unsinn. Eins, zwei, drei … viele. Reicht."]])
	var sp: int = await g.choose("Souvenirs!", ["Kieselstein „vom Original-Boden“ (1 Sickel)", "Haar von Mrs. Norris, einzeln verpackt (2 Sickel)", "Konfisziertes Jo-Jo, beißt (5 Sickel)", "Nichts verkaufen. Es sind KINDER."],
		"Sechs Kinder mit Taschengeld stehen vor dir. Dumbledore ist nicht in Sicht.", false)
	if not is_inside_tree():
		return
	var p := mini(100, int(punkte.Stationen) + int(punkte["Vollzählig"]) + int(punkte["Pünktlich"]))
	var laden: int = [3, 6, 8, 0][maxi(sp, 0)]
	var b := buch()
	b.n = int(b.n) + 1
	b.best = maxi(int(b.best), p)
	await _bewertungen(p, sp, fehlt.size())
	if not is_inside_tree():
		return
	g.day_done["fuehrung"] = 1
	_raeumen()
	g.control_lock = false
	if p + laden > 20:
		g.add_sickel(int(p / 9.0) + laden / 2, "Trinkgeld und Souvenirs")
	g.ruf.add("schueler", 2.0 if p >= 60 else 0.5, "Führung mit Kindern überlebt")
	if p >= 60:
		g.add_ansehen(1.5, "Dumbledore bekam Dankesbriefe. Mit Wachsmalstift")
	if p >= 90:
		g.erfolge.gib("fuehrung", true)
	g.autosave()

func _bewertungen(p: int, sp: int, weg: int) -> void:
	var z: Array = []
	var eu := func(n: int) -> String: return "[b]%d von 5 Eulen[/b]" % clampi(n, 0, 5)
	var gu := clampi(int(round(p / 20.0)), 0, 5)
	z.append([eu.call(gu), "„" + ["Der Mann hat geatmet. Laut.", "Er hat uns gezählt. Er kann nicht zählen.", "Ging so. Der Boden war sauber.", "Lustig, aber er riecht nach Öl.", "Will nächstes Jahr wieder hin!", "BESTER TAG MEINES LEBENS. Papa ist sauer auf Papa."][gu] + "“", NAMEN[rng.randi() % 3]])
	if weg > 0:
		z.append([eu.call(1), "„Ich stehe noch hier. Hallo?“", kinder.filter(func(k): return k.weg)[0].name])
	elif eingesammelt >= 6:
		z.append([eu.call(3), "„Man darf NIRGENDS stehen bleiben. Ich wollte nur eine Fliege kennenlernen.“", "Oskar"])
	else:
		z.append([eu.call(4), "„Alle Kinder zurückbekommen. Auch die, die wir nicht zurückwollten.“", "eine Mutter"])
	z.append([eu.call([3, 5, 1, 4][maxi(sp, 0)]), ["„Der Stein ist aus unserer Einfahrt.“", "„DAS HAAR SCHNURRT.“", "„Das Jo-Jo hat Opa gebissen. Opa beißt jetzt zurück.“", "„Er wollte uns nichts verkaufen. Verdächtig.“"][maxi(sp, 0)], "ein Vater"])
	z.append([eu.call(5), "„Miau.“", "Verifizierter Besuch"] if rng.randf() < 0.5 else [eu.call(2), "„Früher war mehr Peeves.“", "P. Eeves"])
	var info := ""
	for e in z:
		info += "%s   %s  [i]– %s[/i]\n" % [e[0], e[1], e[2]]
	info += "\nStationen %d · Vollzählig %d · Pünktlich %d · eingesammelt %d" % [punkte.Stationen, punkte["Vollzählig"], punkte["Pünktlich"], eingesammelt]
	await g.choose("Bewertungen: %d von 100" % p, ["Alle verklagen", "Rahmen und aufhängen"], info, false)

func _abbruch() -> void:
	_raeumen()
	g.control_lock = false
	g.ui.toast("Führung abgebrochen. Die Kinder wurden abgeholt. Schweigend.", 2.8)

func _raeumen() -> void:
	laeuft = false
	if mk != null:
		g.remove_marker(mk)
		mk = null
	for i in its:
		g.remove_interact(i)
	its.clear()
	for k in kinder:
		_los(k)
		if is_instance_valid(k.n):
			k.n.queue_free()
	kinder.clear()
	spur.clear()
	g.ui.set_objective("")
	g.ui.set_bonus("")
