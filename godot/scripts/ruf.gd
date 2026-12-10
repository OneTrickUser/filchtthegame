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
const WITNESSES := ["ein Porträt", "der Fast Kopflose Nick", "die Graue Dame", "ein Vertrauensschüler", "der Fette Mönch", "eine Ritterrüstung (angeblich)"]
const INSPECTORS := ["Inspektor Kniesel", "Inspektorin Pfennigfuchs", "Inspektor Grummelbart"]

var g
var schueler := 40.0
var peeves := 0.0
var unterwelt := 0.0
var rettung := 0
var berichte: Array = []        # { day, text, pts }
var beschwerden := 0            # seit der letzten Prüfung
var cat_time := 0.0             # Sekunden mit Mrs. Norris seit der letzten Prüfung
var geruechte := 0.0            # unbemerkte Ausflüge in Verbotenes seit der letzten Prüfung
var gute_taten := 0             # seit der letzten Prüfung (Fundsachen u. a.)
var next_check := 6             # Spieltag der nächsten (unangekündigten) Prüfung
var checks := 0
var rescue_log: Array = []      # { day, text, pts } – woher die Rettungspunkte kamen
var hobble := 0.0               # Humpeln: >0 = aktiv (bis Schlafen)
var _forbid_t := 0.0
var _seen_cool := {}

func _init(game) -> void:
	g = game
	name = "Ruf"

func reset() -> void:
	schueler = 40.0; peeves = 0.0; unterwelt = 0.0; rettung = 0
	berichte = []; beschwerden = 0; cat_time = 0.0; geruechte = 0.0; gute_taten = 0
	next_check = 6; checks = 0; rescue_log = []; hobble = 0.0

func to_dict() -> Dictionary:
	return { "schueler": schueler, "peeves": peeves, "unterwelt": unterwelt, "rettung": rettung, "berichte": berichte,
		"beschwerden": beschwerden, "cat_time": cat_time, "geruechte": geruechte, "gute_taten": gute_taten,
		"next_check": next_check, "checks": checks, "rescue_log": rescue_log }

func from_dict(d: Dictionary) -> void:
	reset()
	schueler = float(d.get("schueler", 40.0)); peeves = float(d.get("peeves", 0.0)); unterwelt = float(d.get("unterwelt", 0.0))
	rettung = int(d.get("rettung", 0)); berichte = d.get("berichte", []); beschwerden = int(d.get("beschwerden", 0))
	cat_time = float(d.get("cat_time", 0.0)); geruechte = float(d.get("geruechte", 0.0)); gute_taten = int(d.get("gute_taten", 0))
	next_check = int(d.get("next_check", 6)); checks = int(d.get("checks", 0)); rescue_log = d.get("rescue_log", [])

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

func good_deed(text: String) -> void:
	gute_taten += 1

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
	return ""

func _process(dt: float) -> void:
	if g == null or g.state != "play" or g.freeroam == null:
		return
	if hobble > 0.0:
		g.filch.speed_mul = 0.55
		g.filch.no_jump = true
	if g.active != g.cat:
		_forbid_t = 0.0
		return
	cat_time += dt
	var where := forbidden_here(g.cat.global_position)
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
	g.filch.speed_mul = 0.55
	g.filch.no_jump = true
	g.ui.toast("Filch humpelt. Kein Springen, kein Rennen – bis er sich hinlegt." + (" (Knochentee hilft schon ein bisschen.)" if g.perks.has("tee") else ""), 3.0)

func heal() -> void:
	hobble = 0.0
	g.filch.speed_mul = 1.0
	g.filch.no_jump = false

# ---------------- Tageswechsel / Überprüfung ----------------
func on_new_day() -> void:
	heal()
	if g.day >= next_check:
		await inspection()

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
	g.control_lock = true
	await g.ui.show_card("Unangekündigte Überprüfung", "%s vom Schulrat" % who,
		"\n".join(lines) + "\n\n[b]Ergebnis: %s%d Rettungspunkte[/b]" % ["+" if pts >= 0 else "", pts], 5.0)
	g.control_lock = false
	add_rescue(pts, "Überprüfung durch %s" % who)

func rescue_rank() -> String:
	var r := float(rettung) / RESCUE_GOAL
	if r >= 1.0:
		return "Das Urteil wackelt gewaltig. Die Katze bleibt – wenn nichts schiefgeht."
	if r >= 0.6:
		return "Gute Chancen. Aber noch nicht genug."
	if r >= 0.3:
		return "Mittelmaß. Mittelmaß reicht nicht."
	return "Schlecht. Der Schulrat packt schon den Katzenkorb."
