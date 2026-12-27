# Etappe C: Draht zu Peeves und Schwarzmarkt (Ruf in der Unterwelt).
#  - Peeves schwebt am Pokalzimmer-Absatz: Stinkbomben & Co. schenken → Draht steigt (Lehrer-Ansehen sinkt etwas).
#    Ab 25: Schmiere stehen (2 Min. keine Katzenberichte – meistens). Ab 50: warnt vor der Inspektion.
#  - Der Mann am Bootshaus (nur nachts): kauft Konfisziertes und Gestohlenes, verkauft Nützliches je nach Ruf.
class_name Unterwelt
extends Node

const PEEVES_POS := Vector3(35.6, 11.7, 14.2)     # lokal (Annex), Pokalzimmer-Absatz
const PEEVES_TALK := Vector3(36.6, 10.0, 15.6)
const DEALER_POS := Vector2(66.6, 61.6)            # Ländereien, neben der Bootshaustür
const SHOP := [
	# id, Name, Preis, nötiger Unterwelt-Ruf
	["zwielichtpilz", "Zwielichtpilz (frisch, angeblich)", 6, 5],
	["hornpulver", "Hornpulver (fragt nicht, wovon)", 10, 10],
	["tarnumhang", "Tarnumhang-Ladung (geflickt)", 14, 15],
	["ratten", "Käfig mit zwölf Ratten", 15, 25],
	["briefpapier", "Briefpapier des Schulrats (echt gefälscht)", 20, 30],
]
const PEEVES_HI := ["Filchiii! Hast du was für Peevesy?", "Der Hausmeister! Hihi! Bringst du Geschenke?", "Na, Filchi-Pupsi? Was Stinkiges dabei?"]
const PEEVES_THX := ["OH JAAA! Das gibt ein Fest im Zaubertränkeklassenzimmer!", "Hihihi! Filchi ist doch nicht so übel!", "Die stell ich Snape unters Pult. Psst!"]
const PEEVES_BETRAY := ["MRS. NORRIS IST IN DER VERBOTENEN ECKE! HIHIHI!", "Schmiere stehen? Peevesy? Hahaha – PROFESSOOOR!"]

var g
var annex: Annex
var grounds: Grounds
var pv: Peeves
var dealer: Npc

func setup(game, an: Annex, gr: Grounds) -> void:
	g = game
	annex = an
	grounds = gr
	name = "Unterwelt"
	if annex:
		pv = Peeves.new()
		g.lnode(pv)
		pv.global_position = PEEVES_POS + Vector3(0, Annex.Y0, 0)
		pv.look_at_target = g.filch
		_peeves_it()

func _peeves_it() -> void:
	g.add_interact({ "pos": PEEVES_TALK + Vector3(0, Annex.Y0, 0), "r": 2.2, "label": "Mit Peeves reden", "extra": true, "on_done": _peeves,
		"cond": func(): return is_instance_valid(pv) and pv.visible and not g.ruf.wege.get("boss_active", false) })

# ---------------- Peeves ----------------
func _count(ids: Array) -> int:
	var n := 0
	for id in ids:
		n += int(g.items.get(id, 0)) + int(g.ruf.lager.get(id, 0))
	return n

func _take(ids: Array) -> String:
	for id in ids:
		if int(g.items.get(id, 0)) > 0:
			g.add_item(id, -1)
			return id
		if int(g.ruf.lager.get(id, 0)) > 0:
			g.ruf.lager[id] = int(g.ruf.lager[id]) - 1
			if int(g.ruf.lager[id]) <= 0:
				g.ruf.lager.erase(id)
			return id
	return ""

func _peeves() -> void:
	_peeves_it()
	var r: Ruf = g.ruf
	g.bubble(pv, PEEVES_HI.pick_random(), 2.2, 1.6)
	while true:
		var opts: Array = []
		var acts: Array = []
		var sb := _count(["stinkbombe"])
		var other := _count(["kracher", "kotzpastille"])
		if sb > 0:
			opts.append("Stinkbombe schenken (%d da)" % sb); acts.append("stink")
		if other > 0:
			opts.append("Kracher / Kotzpastillen schenken (%d da)" % other); acts.append("other")
		if r.peeves >= 25.0:
			opts.append("„Steh Schmiere, Peeves.“ – 2 Min. keine Katzenberichte (meistens)"); acts.append("guard")
		if r.peeves >= 70.0 and g.crowd != null and not g.dark_level and not g.day_done.has("peeves_chaos"):
			opts.append("„Peeves … mach mal Chaos im Erdgeschoss.“ (Müll = Sickel)"); acts.append("chaos")
		opts.append("Tschüss, Nervensäge"); acts.append("close")
		var info := "[b]Draht zu Peeves:[/b] %d\n" % int(r.peeves)
		info += "Ab 25: Peeves steht Schmiere, wenn Mrs. Norris irgendwo ist, wo sie nicht sein darf.\n"
		info += "Ab 50: Peeves verrät dir, wann der Inspektor kommt.%s\n" % (" [color=#2a7a2a](aktiv)[/color]" if r.peeves >= 50.0 else "")
		info += "Ab 70: Peeves zettelt tagsüber Chaos an – hinterher gibt's viel Müll (und Sickel) zum Aufsammeln.\n"
		info += "[i]Jedes Geschenk landet irgendwo im Schloss. Die Lehrer ahnen, wer dahintersteckt.[/i]"
		if sb + other == 0 and r.peeves < 25.0:
			info += "\n\n[i]Peeves will Stinkbomben. Ermahne freche Schüler – manche haben welche dabei.[/i]"
		var c: int = await g.choose("Peeves", opts, info)
		if c < 0 or acts[c] == "close":
			return
		match acts[c]:
			"stink", "other":
				var id := _take(["stinkbombe"] if acts[c] == "stink" else ["kracher", "kotzpastille"])
				if id != "":
					r.add("peeves", 8.0 if id == "stinkbombe" else 6.0, "%s an Peeves verschenkt" % Ruf.thing_name(id))
					g.bubble(pv, PEEVES_THX.pick_random(), 2.4, 1.6)
					g.audio.play("pickup", -8.0, 1.6)
					g.add_ansehen(-1.0, "silent")
			"chaos":
				g.day_done["peeves_chaos"] = 1
				r.add("peeves", -15.0, "Peeves tobt sich aus")
				g.bubble(pv, "CHAOOOS! Hihihihi! Wasserbomben für alle!", 2.4, 1.6)
				await chaos()
				return
			"guard":
				r.add("peeves", -6.0, "Peeves steht Schmiere")
				r.peeves_guard = 120.0
				r.peeves_traitor = randf() < 0.15
				g.bubble(pv, "Peevesy passt auf! Ehrenwort! Hihi …", 2.2, 1.6)
				return

# Peeves-Chaos: Müll überall im Erdgeschoss, Schüler begeistert, Lehrer nicht
func chaos() -> void:
	if g.crowd == null:
		return
	var spots := [Vector3(-5, 0, 13), Vector3(-6, 0, -3), Vector3(0, 0, -28), Vector3(6, 0, -11), Vector3(-2, 0, 16), Vector3(11.5, 0, -16), Vector3(-1.5, 0, -49)]
	for k in 14:
		var p: Vector3 = spots[k % spots.size()] + Vector3(randf_range(-1.5, 1.5), 0, randf_range(-1.5, 1.5))
		g.crowd._drop_litter(Vector3(p.x, g.ground_at(p.x, p.z, 1.0), p.z), true)
	g.ui.toast("Aus dem Erdgeschoss: Kreischen, Klirren, Peeves' Lachen. Danach: [b]14 Haufen Müll[/b].", 3.0)
	await g.wait(3.2)
	g.ui.toast("Dumbledore (mit magischem Megafon): „RUHE BITTE, ICH KANN NICHT VERSTEHEN, WAS LUPIN SAGT!“\n[font_size=18]%s[/font_size]" % ("Es ist niemand namens Lupin im Schloss." if int(g.chapter) != 6 else "Professor Lupin steht daneben. Er hat nichts gesagt."), 3.5)
	g.ruf.add("schueler", 3.0, "„Bester Tag des Jahres!“")
	g.add_ansehen(-3.0, "Chaos im Schloss – und der Hausmeister grinst.")

# ---------------- Der Mann am Bootshaus (nachts) ----------------
func spawn_dealer(fr: FreeRoam) -> void:
	if grounds == null or not g.dark_level:
		return
	var p := Vector3(DEALER_POS.x, Grounds.Y, DEALER_POS.y)
	dealer = g.make_npc("g_pettigrew", p, PI, "adult")
	dealer.look_target = g.filch
	dealer.set_meta("map_name", "Der Mann am Bootshaus")
	fr.nodes.append(dealer)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.7, 0.35)
	lamp.light_energy = 1.2
	lamp.omni_range = 5.0
	lamp.position = Vector3(0.6, 1.4, -0.4)
	dealer.add_child(lamp)
	fr._add({ "pos": p + Vector3(0, 0, -1.2), "r": 1.8, "label": "Mit dem Mann am Bootshaus reden", "on_done": func(): _dealer(fr) })

func _sellable() -> Array:
	var out: Array = []
	for id in Ruf.THINGS:
		var n := int(g.items.get(id, 0)) + int(g.ruf.lager.get(id, 0))
		if n > 0 and not id in ["ratten", "briefpapier", "akte"]:
			out.append([id, n])
	return out

func _ware(id: String, name_: String, preis: int) -> Dictionary:
	return { "gibt": [["sickel", "Sickel", preis, g.sickel]], "kriegt": [[id, name_, 1]], "text": "Kaufen" if g.sickel >= preis else "Zu teuer", "geht": g.sickel >= preis }

func _dealer(fr: FreeRoam) -> void:
	fr._add({ "pos": dealer.global_position + Vector3(0, 0, -1.2), "r": 1.8, "label": "Mit dem Mann am Bootshaus reden", "on_done": func(): _dealer(fr) })
	var r: Ruf = g.ruf
	if not g.ruf.wege.get("dealer_met", false):
		g.ruf.wege["dealer_met"] = true
		await g.say([
			["erzaehler", "Am Bootshaus lehnt ein kleiner Mann mit spitzer Nase und sehr nervösen Fingern."],
			["filch", "Hi Madame."],
			["erzaehler", "„Madame“ zuckt mit der Nase. „Was möchtest du?“"],
			["filch", "Einen Flummi. – Nein. Geschäfte. Ich hab Sachen. Konfiszierte Sachen."],
			["erzaehler", "„Neue Laterne gefällig? Frisch vom Laster gefallen.“"],
			["filch", "Wenn die alten nicht kaputt sind, werden die gefälligst weiterbenutzt! Geld wächst nicht auf Bäumen!"],
			["erzaehler", "„Ist das an deinem Gürtel ein Kelch aus purem Gold?“"],
			["filch", "Halt die Fresse."],
		])
	g.bubble(dealer, ["Psst. Hausmeister. Was haste?", "Nicht so laut. Die Fische hören mit.", "Ah, der Mann mit der Katze. Geschäfte?"].pick_random(), 2.4, 2.3)
	while true:
		var opts: Array = []
		var acts: Array = []
		var sell := _sellable()
		var total := 0
		for s in sell:
			total += int(Ruf.THINGS[s[0]].wert) * int(s[1])
		if total > 0:
			opts.append({ "gibt": sell.slice(0, 5).map(func(x): return [x[0], Ruf.thing_name(x[0]), x[1]]), "kriegt": [["sickel", "Sickel", total]], "text": "Alles verkaufen", "satz": "Alles verkaufen: %d Sachen für %d Sickel" % [sell.reduce(func(m, x): return m + int(x[1]), 0), total] }); acts.append(["sellall"])
		if not g.perks.has("spuckrohr") and r.unterwelt >= 10.0:
			opts.append(_ware("spuckrohr", "Spuckrohr (Zauberstab für Arme)", 8)); acts.append(["spuck"])
		if g.ruf.oil < 95.0:
			opts.append(_ware("oel", "Lampenöl (O'Connell's)", 3)); acts.append(["oil"])
		for it in SHOP:
			if int(g.chapter) >= 5 and it[0] in ["ratten", "briefpapier"]:       # die Katze ist längst gerettet
				continue
			if r.unterwelt >= float(it[3]):
				opts.append(_ware(it[0], it[1], int(it[2]))); acts.append(["buy", it])
		if fr.rt and fr.rt.can_blackmail():
			opts.append({ "gibt": [["akte", "Akte „Schulrat – privat“", 1]], "text": "Einem Schulrat zeigen lassen (riskant!)" }); acts.append(["blackmail"])
		var info := "Ruf in der Unterwelt: %d  ·  Sickel: %d\n" % [int(r.unterwelt), g.sickel]
		var locked: Array = []
		for it in SHOP:
			if r.unterwelt < float(it[3]) and not (int(g.chapter) >= 5 and it[0] in ["ratten", "briefpapier"]):
				locked.append("%s (ab %d)" % [it[1], it[3]])
		if not locked.is_empty():
			info += "Noch nicht im Angebot: %s\n" % ", ".join(locked)
		info += "Er kauft Konfisziertes und Gestohlenes – aus der Tasche und aus dem Aktenschrank."
		var c: int = await g.choose_karten("Der Mann am Bootshaus", info, opts, "Lieber nicht")
		if c < 0:
			return
		match acts[c][0]:
			"spuck":
				if g.sickel < 8:
					g.ui.toast("Zu wenig Sickel.", 1.5)
				else:
					g.add_sickel(-8, "Spuckrohr")
					g.perks["spuckrohr"] = true
					g.bubble(g.filch, "Endlich. Ein Zauberstab. Fast.", 2.2, 2.25)
					g.ui.tip("[b]Spuckrohr:[/b] Taste [b]G[/b] schießt eine Allerlei-Bohne. Schüler erschrecken, Lehrer gucken böse.", 4.0)
			"oil":
				if g.sickel < 3:
					g.ui.toast("Zu wenig Sickel.", 1.5)
				else:
					g.add_sickel(-3, "Lampenöl")
					fr.kk.add_oil(100.0, "„Frisch vom Laster gefallen.“")
			"blackmail":
				await fr.rt.blackmail()
				return
			"sellall":
				var k := 0
				for s in sell:
					g.items.erase(s[0])
					r.lager.erase(s[0])
					k += int(s[1])
				g.add_sickel(total, "%d Sachen verscherbelt" % k)
				r.add("unterwelt", minf(20.0, 2.0 * k), "Geschäfte am Bootshaus")
				if randf() < 0.12:
					g.add_ansehen(-3.0, "Jemand hat Filch nachts am Bootshaus gesehen …")
			"buy":
				var it: Array = acts[c][1]
				if g.sickel < int(it[2]):
					g.bubble(dealer, "Kein Geld, kein Geschäft.", 1.8, 2.3)
				else:
					g.add_sickel(-int(it[2]), it[1])
					g.add_item(it[0], 1)
					r.nudge("unterwelt", 1.0)
					g.audio.play("pickup", -8.0, 0.9)
