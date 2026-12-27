# Ruf, Katzen-Waage und Rettung der Katze.
#  - Ruf-Achsen: Lehrer (= g.ansehen, bisheriges Ansehen), Schüler, Peeves-Draht, Unterwelt (0..100)
#  - Rettungspunkte: viele Wege, gezählt wird nur die Summe; überall „mittel“ reicht nicht
#  - Katzen-Waage: Mrs. Norris einsetzen hilft, aber jede Sichtung in verbotenen Bereichen gibt einen Katzenbericht,
#    viel Katzeneinsatz bringt Beschwerden; unbemerkt sinkt das Ansehen nur leise (Gerüchte)
#  - Unangekündigte Überprüfung (alle 4–9 Tage): Inspektor bewertet Berichte/Beschwerden → Plus/Minus-Rettungspunkte
#  - Humpeln nach tiefem Sturz (langsam, kein Springen) bis zum Schlafen
class_name Ruf
extends Node

const RESCUE_GOAL := 100            # so viele Rettungspunkte braucht es am Ende
const HEARING_DAY := 30             # Anhörung des Schulrats (kann vorgezogen werden, wenn genug Punkte da sind)
const WITNESSES := ["ein Porträt", "der Fast Kopflose Nick", "die Graue Dame", "ein Vertrauensschüler", "der Fette Mönch", "eine Ritterrüstung (angeblich)"]
const INSPECTORS := ["Inspektor Kniesel", "Inspektorin Pfennigfuchs", "Inspektor Grummelbart"]
# Kram, den Filch einsteckt. kind: konfisziert (darf er), gestohlen / verboten (illegal – Lehrer nehmen es ihm ab)
const THINGS := {
	"stinkbombe": { "name": "Stinkbombe", "kind": "konfisziert", "wert": 2 },
	"kotzpastille": { "name": "Kotzpastillen", "kind": "konfisziert", "wert": 3 },
	"kracher": { "name": "Dr. Filibusters Kracher", "kind": "konfisziert", "wert": 3 },
	"zinkkarten": { "name": "Gezinkte Snape-Explodiert-Karten", "kind": "konfisziert", "wert": 2 },
	"liebestrank": { "name": "Fläschchen Liebestrank (pink, verdächtig)", "kind": "konfisziert", "wert": 5 },
	"tarnumhang": { "name": "Tarnumhang-Ladung", "kind": "konfisziert", "wert": 6 },
	"schokofrosch": { "name": "Schokofrosch (aus einer Schultasche)", "kind": "gestohlen", "wert": 1 },
	"ring": { "name": "Siegelring (aus einer Schultasche)", "kind": "gestohlen", "wert": 6 },
	"verbotenes_buch": { "name": "Buch aus der Verbotenen Abteilung (knurrt)", "kind": "verboten", "wert": 8 },
	"drachenblut": { "name": "Drachenblut-Phiole aus Snapes Vorrat", "kind": "verboten", "wert": 8 },
	"socke": { "name": "Eine von Dumbledores Socken (Wolle, lila)", "kind": "verboten", "wert": 6 },
	"ratten": { "name": "Käfig mit zwölf Ratten", "kind": "verboten", "wert": 0 },
	"briefpapier": { "name": "Gefälschtes Briefpapier des Schulrats", "kind": "verboten", "wert": 0 },
	"bausparvertrag": { "name": "Bausparvertrag (Gringotts, 0,5 % Zinsen)", "kind": "gestohlen", "wert": 4 },
	"einhornhaar": { "name": "Einhornhaar (aus dem Verbotenen Wald)", "kind": "verboten", "wert": 25 },
	"trollzahn": { "name": "Trollzahn (vom Halloween-Troll, faustgroß)", "kind": "verboten", "wert": 15 },
	"trollkeule": { "name": "Splitter der Trollkeule", "kind": "verboten", "wert": 8 },
	"spinnengift": { "name": "Spinnengift (aus dem Nest im Wald, tropft)", "kind": "verboten", "wert": 12 },
	"poltergeist_schleim": { "name": "Poltergeist-Schleim (riecht nach Erdbeere)", "kind": "konfisziert", "wert": 3 },
	"thestralhaar": { "name": "Thestral-Schweifhaar (unsichtbares Pferd, sagt die Katze)", "kind": "verboten", "wert": 18 },
	"akte": { "name": "Akte „Schulrat – privat“ aus Dumbledores Büro", "kind": "verboten", "wert": 0 },
}
const STUDENT_LOOT := ["stinkbombe", "stinkbombe", "kotzpastille", "kracher", "zinkkarten", "liebestrank"]
const CHECK_LINES := {
	"g_quirrell": ["W-w-was haben Sie da in der T-Tasche, Argus?", "D-das gehört Ihnen doch n-nicht, oder?"],
	"g_mcgonagall": ["Argus. Taschen leeren. Sofort.", "Das gehört nicht Ihnen. Her damit."],
	"g_dumbledore": ["Argus, mein Lieber … ist das meine Socke?", "Interessant, was Sie so mit sich herumtragen, Argus."],
	"g_snape": ["Filch. Was. Ist. Das.", "Das kommt mir bekannt vor. Sehr bekannt."],
	"g_lockhart": ["Ist das für MICH? Nein? Wie seltsam.", "So etwas habe ich in Band vier besiegt. Her damit!"],
	"g_lupin": ["Mr. Filch … ich habe nichts gesehen. Aber ich behalte es.", "Oh. Das kenne ich aus meiner Schulzeit. Leider."],
	"g_moody": ["Ich seh durch deine TASCHE, Filch!", "IMMER WACHSAM! Und jetzt ausleeren!"],
	"g_trelawney": ["Ich habe diese Tasche GESEHEN. In einem Traum. Sie war voll.", "Mein inneres Auge sagt: Verbotenes. Links."],
	"g_slughorn": ["Oho! Argus! Ist das etwa … kandierte Ananas? Nein?", "Na, na, na. Das nehme ich mal an mich. Für die Sammlung."],
	"g_hagrid": ["Äh. Argus? Das darfste nich' haben. Glaub ich."],
}

var g
var schueler := 40.0
var peeves := 0.0
var unterwelt := 0.0
var rettung := 0
var berichte: Array = []        # { day, text, pts }
var beschwerden := 0            # seit der letzten Prüfung
var cat_time := 0.0             # Sekunden mit Mrs. Norris seit der letzten Prüfung
var _zg_t := 0.0
var geruechte := 0.0            # unbemerkte Ausflüge in Verbotenes seit der letzten Prüfung
var gute_taten := 0             # seit der letzten Prüfung (Fundsachen u. a.)
var next_check := 6             # Spieltag der nächsten (unangekündigten) Prüfung
var checks := 0
var rescue_log: Array = []      # { day, text, pts } – woher die Rettungspunkte kamen
var hobble := 0.0               # Humpeln: >0 = aktiv (bis Schlafen)
var lager := {}                 # Schublade „Konfisziert & höchst gefährlich“ im Büro: id -> Anzahl
var schloss := 0                # Bürotür: 0 nichts, 1 Vorhängeschloss, 2 Zauberschloss
var schloss_bis := 0            # letzter Tag, an dem Flitwicks Zauber noch wirkt
var einbrueche: Array = []      # { day, text }
var cloak_t := 0.0              # Tarnumhang aktiv (Sekunden)
var fund: Dictionary = {}       # Fundsache, die Mrs. Norris gerade im Maul trägt
var _check_cool := {}
var _checking := false
var oil := 100.0                # Lampenöl der Laterne (Kleinkram.gd)
var wege := {}                  # Stand der Rettungswege (Rettung.gd): Briefe, Ratten, Petition, Hagrid …
var peeves_guard := 0.0         # Peeves steht Schmiere (Sekunden)
var peeves_traitor := false     # … oder verpetzt sie doch
var _forbid_t := 0.0
var _seen_cool := {}

func _init(game) -> void:
	g = game
	name = "Ruf"

func reset() -> void:
	schueler = 40.0; peeves = 0.0; unterwelt = 0.0; rettung = 0
	berichte = []; beschwerden = 0; cat_time = 0.0; geruechte = 0.0; gute_taten = 0
	next_check = 6; checks = 0; rescue_log = []; hobble = 0.0
	lager = {}; schloss = 0; schloss_bis = 0; einbrueche = []; cloak_t = 0.0; fund = {}; wege = {}

func to_dict() -> Dictionary:
	return { "schueler": schueler, "peeves": peeves, "unterwelt": unterwelt, "rettung": rettung, "berichte": berichte,
		"beschwerden": beschwerden, "cat_time": cat_time, "geruechte": geruechte, "gute_taten": gute_taten,
		"next_check": next_check, "checks": checks, "rescue_log": rescue_log, "lager": lager, "schloss": schloss, "schloss_bis": schloss_bis, "einbrueche": einbrueche, "wege": wege, "oil": oil }

func from_dict(d: Dictionary) -> void:
	reset()
	schueler = float(d.get("schueler", 40.0)); peeves = float(d.get("peeves", 0.0)); unterwelt = float(d.get("unterwelt", 0.0))
	rettung = int(d.get("rettung", 0)); berichte = d.get("berichte", []); beschwerden = int(d.get("beschwerden", 0))
	cat_time = float(d.get("cat_time", 0.0)); geruechte = float(d.get("geruechte", 0.0)); gute_taten = int(d.get("gute_taten", 0))
	next_check = int(d.get("next_check", 6)); checks = int(d.get("checks", 0)); rescue_log = d.get("rescue_log", [])
	lager = d.get("lager", {}); schloss = int(d.get("schloss", 0)); schloss_bis = int(d.get("schloss_bis", 0)); einbrueche = d.get("einbrueche", []); wege = d.get("wege", {}); oil = float(d.get("oil", 100.0))

# ---------------- Werte ändern ----------------
func add(axis: String, v: float, why := "") -> void:
	if axis == "lehrer":
		g.add_ansehen(v, why)
		return
	if v < 0.0 and axis == "schueler":
		v *= 1.5                      # Ansehen fällt schneller, als es steigt
	var names := { "schueler": "Ansehen bei Schülern", "peeves": "Draht zu Peeves", "unterwelt": "Ruf in der Unterwelt" }
	match axis:
		"schueler":
			schueler = clampf(schueler + v, 0.0, 100.0)
			g.ui.set_schueler(schueler)
		"peeves":
			peeves = clampf(peeves + v, 0.0, 100.0)
		"unterwelt":
			unterwelt = clampf(unterwelt + v, 0.0, 100.0)
	g.ui.toast("%s%d %s%s" % ["+" if v > 0 else "", int(round(v)), names.get(axis, axis), ("\n[font_size=18]" + why + "[/font_size]") if why != "" else ""], 1.8)

# leise Änderung ohne Meldung (kleine Dinge, die sich summieren)
func nudge(axis: String, v: float) -> void:
	match axis:
		"schueler":
			schueler = clampf(schueler + (v * 1.5 if v < 0.0 else v), 0.0, 100.0)
			g.ui.set_schueler(schueler)
		"peeves":
			peeves = clampf(peeves + v, 0.0, 100.0)
		"unterwelt":
			unterwelt = clampf(unterwelt + v, 0.0, 100.0)

func add_rescue(pts: int, why: String) -> void:
	if int(g.chapter) >= 5:              # gerettet ist sie schon: was sie gut dastehen lässt, zählt jetzt fürs Ansehen
		g.add_ansehen(clampf(pts * 0.3, -6.0, 6.0), why)
		return
	rettung = maxi(0, rettung + pts)
	rescue_log.append({ "day": g.day, "text": why, "pts": pts })
	g.ui.toast("%s%d Rettungspunkte\n[font_size=18]%s[/font_size]" % ["+" if pts > 0 else "", pts, why], 2.6)

# Katzenbericht: Mrs. Norris wurde bei etwas Verbotenem gesehen
func report(text: String, pts := -2) -> void:
	berichte.append({ "day": g.day, "text": text, "pts": pts })
	g.audio.play("alert", -10.0, 0.8)
	g.ui.toast("[b]Katzenbericht![/b]\n[font_size=18]%s[/font_size]" % text, 3.0)
	g.add_ansehen(-2.0, "silent")

func complaint(text := "") -> void:
	beschwerden += 1
	if text != "" and beschwerden % 3 == 0:
		g.ui.toast("Schon wieder eine Beschwerde über die Katze.\n[font_size=18]%s[/font_size]" % text, 2.2)

func good_deed(_text: String) -> void:
	gute_taten += 1

# ---------------- Kram: Konfisziertes, Gestohlenes, Verbotenes ----------------
static func thing_name(id: String) -> String:
	return THINGS[id].name if THINGS.has(id) else id

static func is_illegal(id: String) -> bool:
	return THINGS.has(id) and THINGS[id].kind != "konfisziert"

func illegal_in_pocket() -> Array:
	var out: Array = []
	for id in g.items:
		if is_illegal(id):
			out.append(id)
	return out

# Tasche oder Aktenschrank
func has_thing(id: String) -> bool:
	return int(g.items.get(id, 0)) > 0 or int(lager.get(id, 0)) > 0

func has_count(id: String) -> int:
	return int(g.items.get(id, 0)) + int(lager.get(id, 0))

func take_thing(id: String) -> void:
	if int(g.items.get(id, 0)) > 0:
		g.add_item(id, -1)
	elif int(lager.get(id, 0)) > 0:
		lager[id] = int(lager[id]) - 1
		if int(lager[id]) <= 0:
			lager.erase(id)

func pocket_things() -> Array:
	var out: Array = []
	for id in g.items:
		if THINGS.has(id) and id != "tarnumhang":
			out.append(id)
	return out

# Ermahnter Übeltäter: manchmal hat er was dabei
func confiscate_from() -> void:
	if g.freeroam and g.freeroam.kk:
		g.freeroam.kk.bean_drop("aus der Hosentasche des Übeltäters", 0.3)
	if randf() > 0.35:
		return
	var id: String = "tarnumhang" if randf() < 0.06 else STUDENT_LOOT.pick_random()
	g.add_item(id, 2 if id == "tarnumhang" else 1)
	g.bubble(g.filch, "Konfisziert!", 1.6, 2.25)
	g.audio.play("pickup", -8.0, 1.1)
	g.ui.toast("Konfisziert: [b]%s[/b]%s" % [thing_name(id), "\n[font_size=18]Zwei Mal benutzbar (Taste T). Danach ist er hin.[/font_size]" if id == "tarnumhang" else ""], 2.4)

# Mrs. Norris wühlt in Schultaschen
func steal_from_bag() -> void:
	if g.freeroam and g.freeroam.kk:
		g.freeroam.kk.bean_drop("Mrs. Norris bringt eine aus der Tasche mit", 0.4)
	var r := randf()
	var id := ""
	if r < 0.3:
		g.add_sickel(randi_range(1, 3), "Mrs. Norris hat Taschengeld „gefunden“")
	elif r < 0.62:
		id = "schokofrosch"
	elif r < 0.72:
		id = "ring"
	elif r < 0.95:
		id = STUDENT_LOOT.pick_random()
	else:
		id = "tarnumhang"
	if id != "":
		g.add_item(id, 2 if id == "tarnumhang" else 1)
		g.ui.toast("Mrs. Norris schleppt an: [b]%s[/b]" % thing_name(id), 2.2)
	g.audio.play("pickup", -10.0, 1.4)
	if randf() < 0.4:
		report("Mrs. Norris hat in einer Schultasche gewühlt.", -2)
		add("schueler", -4, "„Die Katze klaut!“")
	else:
		nudge("schueler", -2.0)          # verschwundene Sachen: alle tuscheln, keiner kann's beweisen
		geruechte += 1.0

# Mrs. Norris im Schlafsaal: Koffer durchwühlen (mehr Beute als Schultaschen, mehr Ärger)
func steal_dorm(who: String, night: bool) -> void:
	var r := randf()
	var id := ""
	if r < 0.06:
		id = "bausparvertrag"
		g.bubble(g.cat if is_instance_valid(g.cat) else g.filch, "Sweet, ein Bausparvertrag!", 2.0, 0.9)
	elif r < 0.28:
		g.add_sickel(randi_range(2, 6), "Aus %s' Koffer. Taschengeld von Oma." % who)
	elif r < 0.48:
		id = "schokofrosch"
	elif r < 0.6:
		id = "ring"
	elif r < 0.9:
		id = STUDENT_LOOT.pick_random()
	else:
		id = "tarnumhang"
	if id != "":
		g.add_item(id, 2 if id == "tarnumhang" else 1)
		g.ui.toast("Aus %s' Koffer: [b]%s[/b]" % [who, thing_name(id)], 2.2)
	g.audio.play("pickup", -12.0, 1.3)
	if night and randf() < 0.35 and cloak_t <= 0.0:
		g.ui.toast("%s (verschlafen): „… Mrs. Norris? MRS. NORRIS IST IM SCHLAFSAAL!“" % who, 2.6)
		report("Mrs. Norris hat nachts im Schlafsaal Koffer durchwühlt.", -3)
		add("schueler", -5, "Die Katze war im Schlafsaal!")
	else:
		nudge("schueler", -2.5)          # morgen fehlt was – alle verdächtigen den Hausmeister
		geruechte += 1.0

# Schublade im Büro: alles Konfiszierte und Gestohlene einlagern (dort sucht kein Lehrer)
func store_all() -> int:
	var k := 0
	for id in pocket_things():
		lager[id] = int(lager.get(id, 0)) + int(g.items[id])
		k += int(g.items[id])
		g.items.erase(id)
	return k

func lager_text() -> String:
	if lager.is_empty():
		return "Die Schublade ist leer. Fast traurig."
	var parts: Array = []
	for id in lager:
		parts.append("%d× %s" % [int(lager[id]), thing_name(id)])
	return "\n".join(parts)

# Tarnumhang (Taste T): 45 s keine Kontrollen, keine Katzenberichte, Schüler sehen nichts
func use_cloak() -> void:
	if cloak_t > 0.0:
		return
	if int(g.items.get("tarnumhang", 0)) <= 0:
		g.ui.toast("Kein Tarnumhang. Erst einem Schüler einen abnehmen.", 1.8)
		return
	g.add_item("tarnumhang", -1)
	g.bubble(g.filch, "ICH! Als UNSICHTBARER HAUSMEISTER!", 2.0, 2.25)
	cloak_t = 45.0
	_ghost(true)
	g.audio.play("whoosh", -10.0, 1.3)
	var left := int(g.items.get("tarnumhang", 0))
	g.ui.toast("Tarnumhang übergeworfen – 45 Sekunden.%s" % ("\n[font_size=18]Der Stoff reißt. Das war's mit dem.[/font_size]" if left == 0 else "\n[font_size=18]Noch %d Mal.[/font_size]" % left), 2.2)

func cloaked() -> bool:
	return cloak_t > 0.0

var _ghost_saved: Array = []
func _ghost(on: bool) -> void:
	if not on:
		Geist.aus(_ghost_saved)
	elif _ghost_saved.is_empty():
		for a in [g.filch, g.cat]:
			if a:
				_ghost_saved.append_array(Geist.an(a))

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("cloak") and g.state == "play" and g.freeroam != null and not g.ui.dialog_active and not g.control_lock:
		use_cloak()
		get_viewport().set_input_as_handled()

# Lehrer kontrolliert Filch, wenn er Illegales in der Tasche hat
func _teacher_check(n: Dictionary) -> void:
	_checking = true
	var ids := illegal_in_pocket()
	ids.sort_custom(func(a, b): return int(THINGS[a].wert) > int(THINGS[b].wert))
	var id: String = ids[0]
	var lines: Array = CHECK_LINES.get(n.get("file", ""), ["Argus, was haben Sie da?"])
	g.control_lock = true
	g.bubble(n.npc, lines.pick_random(), 2.6, 2.25)
	await g.wait(1.6)
	g.bubble(g.filch, ["Das … das hab ich gefunden!", "Beweisstück, Professor! Beweisstück!", "Konfisziert. Von … mir. Bei mir."].pick_random(), 2.0, 2.25)
	await g.wait(1.6)
	var cnt := int(g.items.get(id, 0))
	g.items.erase(id)
	g.control_lock = false
	g.add_ansehen(-5.0, "%s abgenommen%s" % [thing_name(id), " (%d Stück)" % cnt if cnt > 1 else ""])
	_checking = false

# ---------------- Laufend ----------------
# Verbotene Bereiche für Mrs. Norris (nur, wo es Sinn ergibt)
func forbidden_here(p: Vector3) -> String:
	var an = g.level_root.get_node_or_null("Annex") if g.level_root else null
	if an == null:
		return ""
	var z: String = an.zone_of(p)
	match z:
		"schulleiter":
			return "im Büro des Schulleiters"
		"bibliothek":
			if p.x < -3.0:
				return "in der Verbotenen Abteilung"
		"kerker":
			if p.x > -19.0 and p.z > 10.0 and p.z < 15.5:
				return "in Snapes Vorratskammer"
		"schlafsaal":
			return "im Schlafsaal der Erstklässler"
	return ""

func _process(dt: float) -> void:
	if g == null or g.state != "play" or g.freeroam == null:
		return
	if hobble > 0.0:          # vergeht nach einer Minute von selbst (hobble zählt 1 → 0)
		hobble -= dt / 60.0
		g.filch.speed_mul = 0.7
		g.filch.jump_mul = 0.78
		if hobble <= 0.0:
			heal()
			g.bubble(g.filch, "Geht wieder. Halbwegs.", 1.8, 2.25)
	if cloak_t > 0.0:
		var before := cloak_t
		cloak_t -= dt
		if cloak_t < 6.0 and cloak_t > 0.0 and int(before) != int(cloak_t):
			g.ui.tip("Tarnumhang: noch %d s" % int(ceil(cloak_t)), 0.9)
		if cloak_t <= 0.0:
			cloak_t = 0.0
			_ghost(false)
			g.ui.toast("Der Tarnumhang ist runtergerutscht.", 1.6)
	# Lehrerkontrolle: Illegales in der Tasche, Lehrer in der Nähe
	if g.active == g.filch and g.crowd and not _checking and cloak_t <= 0.0 and not g.control_lock and not g.ui.dialog_active:
		if not illegal_in_pocket().is_empty():
			for n in g.crowd.npcs:
				if n.teacher and is_instance_valid(n.npc) and n.npc.global_position.distance_to(g.filch.global_position) < 2.8:
					var key: int = n.npc.get_instance_id()
					if float(_check_cool.get(key, -999.0)) < g.t - 90.0:
						_check_cool[key] = g.t
						if randf() < 0.4:
							_teacher_check(n)
							break
	if g.active != g.cat:
		_forbid_t = 0.0
		return
	cat_time += dt
	_zg_t += dt
	if _zg_t > 5.0:
		Zeugnis.plus(g, "katze", _zg_t)
		_zg_t = 0.0
	if cloak_t > 0.0:
		_forbid_t = 0.0
		return
	var where := forbidden_here(g.cat.global_position)
	if peeves_guard > 0.0:
		peeves_guard -= dt
		if where != "" and peeves_traitor:
			peeves_guard = 0.0
			peeves_traitor = false
			g.ui.toast("Peeves (von irgendwo oben): „MRS. NORRIS IST %s! HIHIHI!“" % where.to_upper(), 3.0)
			report("Mrs. Norris wurde %s gesehen – Peeves hat gepetzt." % where)
			add("peeves", -10.0, "Peeves, die Ratte")
			return
		_forbid_t = 0.0
		return
	if where == "":
		_forbid_t = 0.0
		return
	_forbid_t += dt
	# wer sieht sie? Lehrer/Schüler in der Nähe sofort, sonst ab und zu Porträts & Geister
	var seen_by := ""
	if g.crowd:
		for n in g.crowd.npcs:
			if is_instance_valid(n.npc) and n.npc.global_position.distance_to(g.cat.global_position) < 7.0 \
					and g.castle.sight_clear(n.npc.global_position + Vector3.UP * 1.5, g.cat.global_position + Vector3.UP * 0.3):
				seen_by = "Professor" if n.teacher else "ein Schüler"
				break
	if seen_by == "" and _forbid_t > 6.0:
		_forbid_t = 0.0
		if randf() < 0.3:
			seen_by = WITNESSES.pick_random()
			if seen_by == "der Fette Mönch":
				g.ui.toast("Der Fette Mönch schwebt durch die Wand: „Keine Sorge, ich bin nicht tot – ich rieche nur so!“", 2.6)
		else:
			geruechte += 1.0
			g.ansehen = maxf(0.0, g.ansehen - 0.4)        # leise, unbewiesen
			g.ui.set_ansehen(g.ansehen)
	if seen_by != "" and float(_seen_cool.get(where, -999.0)) < g.t - 60.0:
		_seen_cool[where] = g.t
		report("Mrs. Norris wurde %s gesehen – von %s." % [where, seen_by])

# ---------------- Leben: Humpeln ----------------
func start_hobble() -> void:
	if hobble > 0.0:
		return
	hobble = 1.0
	g.bubble(g.filch, ["Mein Bein hab ich beim Kartoffelschälen verloren …", "Aua. Mein Kartoffelschälbein.", "Das war die Treppe. Die hat das extra gemacht."].pick_random(), 2.4, 2.25)
	g.filch.speed_mul = 0.7
	g.filch.jump_mul = 0.78
	g.ui.toast("Filch humpelt: langsamer, kleinere Sprünge. Vergeht nach einer Minute – oder im Bett." + (" (Knochentee hilft schon ein bisschen.)" if g.perks.has("tee") else ""), 3.0)

func heal() -> void:
	hobble = 0.0
	g.filch.speed_mul = 1.0
	g.filch.jump_mul = 1.0
	g.filch.no_jump = false

# ---------------- Tageswechsel / Überprüfung ----------------
func on_new_day() -> void:
	heal()
	peeves = maxf(0.0, peeves - 2.0)      # Peeves vergisst schnell
	_schloss_alt()
	await _break_in()
	await g.post.zustellen()
	# Wochenbudget (Satire): zweckgebunden für Kerzen, die es nicht gibt – Filch gibt's für was anderes aus
	if g.day % 7 == 0:
		g.add_sickel(12, "Wochenbudget von Dumbledore: „Ausschließlich für Kerzen.“ Kerzen sind abgeschafft.")
		await g.wait(2.0)
	if peeves >= 50.0 and g.day == next_check - 1:
		g.ui.toast("Peeves (kichernd im Kamin): „Morgen kommt der Mann vom Schulrat! Psst! Hihi!“", 3.5)
	if g.day >= next_check:
		await inspection()
	if int(g.chapter) >= 4:      # in Kapitel 4 kommt das Urteil in der Großen Halle
		return
	if not verdict_done() and g.day == hearing_day() - 1:
		g.ui.toast("Morgen ist die Anhörung des Schulrats. Rettungspunkte: %d von %d." % [rettung, RESCUE_GOAL], 3.0)
	if not verdict_done() and g.day >= hearing_day():
		await hearing()

# Neues Schloss am Aktenschrank. Der Zauber von Flitwick hält eine Woche, dann ist es nur noch ein gutes Vorhängeschloss.
func schloss_setzen(stufe: int) -> void:
	schloss = stufe
	if stufe >= 2:
		schloss_bis = g.day + KleinEinbruch.ZAUBER_TAGE

func _schloss_alt() -> void:
	if schloss < 2:
		return
	if schloss_bis <= 0:                # alter Spielstand
		schloss_bis = g.day + KleinEinbruch.ZAUBER_TAGE
	if g.day > schloss_bis:
		schloss = 1
		if g.freeroam and g.freeroam.annex:
			g.freeroam.annex.schrank_verriegeln(1)
		g.ui.toast("Flitwicks Zauber am Aktenschrank ist verflogen. Jetzt ist es nur noch ein Schloss.", 3.0)
	elif g.day == schloss_bis:
		g.ui.toast("Flitwicks Zauberschloss knistert nur noch leise. Morgen ist der Zauber weg.", 2.6)

# Niedriges Ansehen bei Schülern: nachts bricht jemand ins Büro ein
func _break_in() -> void:
	if schueler >= 30.0:
		return
	var chance := 0.25 + (30.0 - schueler) / 60.0      # 25 % … 75 %
	if randf() > chance:
		return
	var who: String = ["Ein paar Gryffindors", "Zwei Slytherins", "Drei Hufflepuffs mit Wut im Bauch", "Ein paar Ravenclaws (mit Plan)"].pick_random()
	if schloss >= 2 or (schloss == 1 and randf() < 0.7):
		einbrueche.append({ "day": g.day, "text": "%s – am Schloss gescheitert." % who })
		g.ui.toast("Kratzer am Aktenschrank. Jemand war im Büro – und am Schloss ist Schluss gewesen.", 2.6)
		return
	var lines: Array = []
	if not lager.is_empty():
		var ids: Array = lager.keys()
		ids.shuffle()
		for id in ids.slice(0, 2):
			var k := int(lager[id])
			var took := maxi(1, k / 2)
			lager[id] = k - took
			if int(lager[id]) <= 0:
				lager.erase(id)
			lines.append("Aus der Schublade fehlt: %d× %s" % [took, thing_name(id)])
	var lost := mini(g.sickel, randi_range(3, 8))
	if lost > 0:
		g.sickel -= lost
		g.ui.set_money(g.sickel)
		lines.append("Aus der Kaffeedose fehlen %d Sickel." % lost)
	lines.append(["Ein Zettel an der Tür: „WIR SIND UNZUFRIEDEN!“", "Die Katzenberichte hängen verkehrt herum.", "Jemand hat „FILCH STINKT“ auf den Spiegel geschrieben. Mit Seife. Das ist fast Putzen.",
		"Das Klappbett ist voller Krümel.", "Die Ketten an der Wand sind verknotet."].pick_random())
	einbrueche.append({ "day": g.day, "text": "%s waren drin. %s" % [who, lines[0]] })
	g.control_lock = true
	g.audio.play("alert", -8.0, 0.7)
	await g.ui.show_card("Einbruch!", "Jemand war in Filchs Büro", "\n".join(lines) + "\n\n[i]Ein Schloss am Aktenschrank würde helfen.[/i]", 4.5)
	g.control_lock = false

func inspection() -> void:
	checks += 1
	next_check = g.day + randi_range(4, 9)
	var since: Array = berichte.filter(func(b): return int(b.day) > g.day - 10 and not b.get("checked", false))
	var pts := 3
	var lines: Array = ["Grundwert (die Katze lebt noch und kratzt niemanden): +3"]
	if not since.is_empty():
		pts -= 3 * since.size()
		lines.append("%d Katzenbericht%s: %d" % [since.size(), "" if since.size() == 1 else "e", -3 * since.size()])
	var b := int(beschwerden / 3)
	if b > 0:
		pts -= b
		lines.append("%d Beschwerden: -%d" % [beschwerden, b])
	var ct := int(cat_time / 300.0)
	if ct > 0:
		pts -= ct
		lines.append("Katze ständig unterwegs (%d Min.): -%d" % [int(cat_time / 60.0), ct])
	if geruechte >= 3.0:
		pts -= 1
		lines.append("Gerüchte, nichts Beweisbares: -1")
	if gute_taten > 0:
		pts += gute_taten
		lines.append("Gute Taten: +%d" % gute_taten)
	if g.ansehen >= 60.0:
		pts += 2
		lines.append("Lehrer stehen hinter Filch: +2")
	elif g.ansehen < 20.0:
		pts -= 2
		lines.append("Lehrer haben genug von Filch: -2")
	for e in since:
		e["checked"] = true
	beschwerden = 0; cat_time = 0.0; geruechte = 0.0; gute_taten = 0
	var who: String = INSPECTORS[checks % INSPECTORS.size()]
	if randf() < 0.35:
		lines.append(["[i]Laut Akte ist dies Mrs. Norris Nr. 7. „Seltsam“, murmelt der Inspektor. Dumbledore pfeift unschuldig.[/i]",
			"[i]Der Inspektor vergleicht ein altes Foto mit der Katze. „Die war doch grau-getigert?“ – „Das ist das Licht.“[/i]"].pick_random())
	g.control_lock = true
	await g.ui.show_card("Unangekündigte Überprüfung", "%s vom Schulrat" % who,
		"\n".join(lines) + ("\n\n[b]Ergebnis: %s%d Rettungspunkte[/b]" % ["+" if pts >= 0 else "", pts] if int(g.chapter) < 5 else "\n\n[b]Ergebnis: %s[/b]" % ("tadellose Katze" if pts >= 5 else ("vertretbare Katze" if pts >= 0 else "Verwarnung für die Katze. Sie hat sie gefressen."))), 5.0)
	g.control_lock = false
	add_rescue(pts, "Überprüfung durch %s" % who)

# ---------------- Anhörung des Schulrats: das Urteil ----------------
func hearing_day() -> int:
	return int(wege.get("hearing_day", HEARING_DAY))

func verdict_done() -> bool:
	return wege.get("urteil", "") == "bleibt" or int(g.chapter) >= 5

func hearing() -> void:
	if verdict_done():
		return
	g.control_lock = true
	var n: int = rettung
	await g.ui.show_card("Anhörung", "Der Schulrat tagt in Filchs Büro. Wegen der Katze.",
		"Rettungspunkte: [b]%d von %d[/b]\n%s" % [n, RESCUE_GOAL, rescue_rank()], 4.0)
	g.control_lock = false
	match str(wege.get("vs_res", "")):
		"dumbledore":
			await g.say([["dumbledore", "Bevor wir beginnen: Mr. Malfoy nimmt heute nur als Zuhörer teil. Wegen gewisser … Säulen."]])
		"erpressung":
			await g.say([["lucius", "(gepresst) Ich habe meine Meinung über Katzen … überdacht. Teilweise."]])
		"prophet":
			await g.say([["lucius", "Und legen Sie den Tagespropheten weg, Albus. Das war eine STATIKPRÜFUNG."]])
	if int(g.items.get("trank_schulrat", 0)) >= 3:
		await g.say([["erzaehler", "Der Schulrat riecht leicht nach Kamille. Einer summt. Ein anderer streichelt geistesabwesend seinen Hut."]])
	if n >= RESCUE_GOAL:
		wege["urteil"] = "bleibt"
		await g.say([
			["lucius", "Briefe. Eine Petition. Ein Gutachten von einem … Wildhüter. Und die Ratten sind tatsächlich weg."],
			["lucius", "Der Schulrat hat beraten. Widerwillig. Die Katze … bleibt."],
			["dumbledore", "Ich gratuliere, Argus. Und Ihnen auch, Mrs. Norris."],
			["filch", "Hast du gehört, meine Süße? Wir bleiben. WIR BLEIBEN!"],
			["norris", "Mrrrau."],
			["lucius", "Kutscher, fahre weiter!"],
		])
		g.perks["norris_bleibt"] = true
		g.audio.play("success")
		await g.ui.show_card("Mrs. Norris bleibt!", "Der Schulrat zieht ab. Lucius Malfoy schaut, als hätte er in eine Zitrone gebissen.",
			"Belohnung: 25 Sickel – und eine Katze, die man behalten darf.", 4.0)
		g.add_sickel(25, "Dumbledore spendiert. Ausnahmsweise.")
	elif n >= 70 and not wege.get("bewaehrung", false):
		wege["bewaehrung"] = true
		wege["hearing_day"] = g.day + 10
		await g.say([
			["lucius", "Nicht überzeugend. Aber auch nicht ganz … wertlos."],
			["dumbledore", "Ich schlage zehn Tage Bewährung vor, Lucius."],
			["lucius", "Zehn Tage. Dann ist Schluss, Argus."],
		])
		g.ui.toast("Bewährung! Neue Anhörung an Tag %d." % hearing_day(), 3.0)
	else:
		wege["fehlurteile"] = int(wege.get("fehlurteile", 0)) + 1
		wege["hearing_day"] = g.day + 14
		await g.say([
			["lucius", "Das ist … erbärmlich. Die Katze geht. Packen Sie den Korb, Filch."],
			["filch", "NEIN! Nicht Mrs. Norris! Nehmen Sie lieber … Peeves!"],
			["dumbledore", "Lucius, ich habe Einspruch eingelegt. Beim gesamten Schulrat. Das dauert zwei Wochen."],
			["lucius", "Zwei Wochen. Genießen Sie sie. Kutscher, fahre weiter!"],
		])
		g.ui.toast("Einspruch läuft! Neue Anhörung an Tag %d – bis dahin mehr Rettungspunkte sammeln." % hearing_day(), 3.5)

func rescue_rank() -> String:
	var r := float(rettung) / RESCUE_GOAL
	if r >= 1.0:
		return "Das Urteil wackelt gewaltig. Die Katze bleibt – wenn nichts schiefgeht."
	if r >= 0.6:
		return "Gute Chancen. Aber noch nicht genug."
	if r >= 0.3:
		return "Mittelmaß. Mittelmaß reicht nicht."
	return "Schlecht. Der Schulrat packt schon den Katzenkorb."
