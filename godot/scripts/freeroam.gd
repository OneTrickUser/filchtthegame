# Offene Welt neben der Hauptquest: Geld (Sickel), Nebenjobs, Tag/Nacht durch Schlafen im Büro.
# Die Hauptquest läuft immer weiter (Kapitel-Skript), aber zwischen ihren Schritten darf man frei
# herumlaufen und Nebenjobs machen – nicht müssen, aber man verdient damit Sickel.
#
# Neue Nebenbeschäftigung einbauen = einen Eintrag in jobs() ergänzen:
#   id, title, desc, area ("castle" | "annex" | "grounds"), pay (Text), status ("open" | "soon"),
#   spawn: Callable(fr) – legt die Interaktionen an (wird nach jedem Laden des Gebiets aufgerufen)
# Bei status "soon" gibt es nur ein Schild/Platzhalter-Interaktion.
class_name FreeRoam
extends Node

var g
var annex: Annex
var grounds: Grounds
var spawned: Array = []        # Interaktionen dieses Tages (werden beim Schlafen erneuert)
var kk: Kleinkram
var buero: Buero
var boss: PeevesBoss
var halle: Halle
var vs: Verschwoerung
var feld: Feld
var dorf: Dorf
var ex: Extras
var wald: Wald
var nodes: Array = []          # Deko dieses Tages (Ölkännchen-Glanz usw.)
var sleep_hook := Callable()   # Hauptquest: "schlafen" startet den nächsten Schritt (gibt true zurück, wenn übernommen)
var uw: Unterwelt              # Peeves-Draht + Schwarzmarkt
var funde: Funde
var rt: Rettung                # Wege, die Katze zu retten
var dorm: Dorm                 # Schlafsaal (nur Mrs. Norris)

func setup(game, an: Annex, gr: Grounds) -> void:
	g = game
	annex = an
	grounds = gr
	name = "FreeRoam"
	uw = Unterwelt.new()
	add_child(uw)
	uw.setup(g, an, gr)
	rt = Rettung.new()
	add_child(rt)
	rt.setup(g, self)
	funde = Funde.new()
	add_child(funde)
	funde.setup(g, self)
	kk = Kleinkram.new()
	add_child(kk)
	kk.setup(g, self)
	boss = PeevesBoss.new()
	add_child(boss)
	boss.setup(g, self)
	g.post = Dienstpost.new(g)
	var tp := Prophet.new()
	add_child(tp)
	tp.setup(g)
	wt = Wetter.new()
	add_child(wt)
	wt.setup(g, self)
	vf = Vorfall.new()
	add_child(vf)
	vf.setup(g, self)
	jagd = Jagd.new()
	add_child(jagd)
	jagd.setup(g, self)
	kb = Krummbein.new()
	add_child(kb)
	kb.setup(g, self)
	kw = Kwikkurs.new()
	add_child(kw)
	kw.setup(g, self)
	sc = Schmuck.new()
	g.lnode(sc)
	sc.setup(g, self)
	st = Sprechtag.new()
	add_child(st)
	st.setup(g, self)
	ho = Hausordnung.new()
	add_child(ho)
	ho.setup(g, self)
	an_see = Angeln.new()
	g.lnode(an_see)
	an_see.setup(g, self)
	to = Torwache.new()
	g.lnode(to)
	to.setup(g, self)
	wg = Wagen.new()
	g.lnode(wg)
	wg.setup(g, self)
	sw = Sternwarte.new()
	g.lnode(sw)
	sw.setup(g, self)
	var ot := Orte.new()
	add_child(ot)
	ot.setup(g, self)
	nh = Nerhegeb.new()
	g.lnode(nh)
	nh.setup(g, self)
	kr = Kranken.new()
	g.lnode(kr)
	kr.setup(g, self)
	eu = Eulerei.new()
	g.lnode(eu)
	eu.setup(g, self)
	gh = Gewaechshaus.new()
	g.lnode(gh)
	gh.setup(g, self)
	ub = Ueberfaellig.new()
	g.lnode(ub)
	ub.setup(g, self)
	ki = Kurier.new()
	g.lnode(ki)
	ki.setup(g, self)
	uh = Uhrturm.new()
	g.lnode(uh)
	uh.setup(g, self)
	tu = Turban.new()
	g.lnode(tu)
	tu.setup(g, self)
	gp = Grossputz.new()
	g.lnode(gp)
	gp.setup(g, self)
	ak = Akte.new()
	g.lnode(ak)
	ak.setup(g, self)
	lm = Leumund.new()
	g.lnode(lm)
	lm.setup(g, self)
	dk = Doppelkatze.new()
	g.lnode(dk)
	dk.setup(g, self)
	ww = WerWars.new()
	g.lnode(ww)
	ww.setup(g, self)
	nb = Norbert.new()
	g.lnode(nb)
	nb.setup(g, self)
	bp = Baumpflege.new()
	g.lnode(bp)
	bp.setup(g, self)
	fg = Fuehrung.new()
	g.lnode(fg)
	fg.setup(g, self)
	ch = Chor.new()
	g.lnode(ch)
	ch.setup(g, self)
	sa = Schach.new()
	g.lnode(sa)
	sa.setup(g, self)
	gs = Geister.new()
	g.lnode(gs)
	gs.setup(g, self)
	hs = Haeuser.new()
	g.lnode(hs)
	hs.setup(g, self)
	g.lnode(Lastenaufzug.neu(g, self))
	var tr := Truhen.new()
	g.lnode(tr)
	tr.setup(g, self)
	var gf := GeisterFlug.new()
	g.lnode(gf)
	gf.setup(g, self)
	ro = Rohrbruch.new()
	g.lnode(ro)
	ro.setup(g, self)
	ro.ente()
	bt = BesenTuev.new()
	g.lnode(bt)
	bt.setup(g, self)
	ns = Nachsitzen.new()
	add_child(ns)
	ns.setup(g, self)
	ko = Kommissar.new()
	add_child(ko)
	ko.setup(g, self)
	ht = HmTurnier.new()
	add_child(ht)
	ht.setup(g, self)
	if annex:
		wr = Wunschraum.new()
		add_child(wr)
		wr.setup(g, self)
		wr.rahmen()
		ku = Kueche.new()
		g.lnode(ku)
		ku.setup(g, self)
	kl = Kollegin.new()
	g.lnode(kl)
	kl.setup(g, self)
	jj = Jahresjob.new()
	add_child(jj)
	jj.setup(g, self)
	halle = Halle.new()
	add_child(halle)
	halle.setup(g, self)
	vs = Verschwoerung.new()
	add_child(vs)
	vs.setup(g, self)
	dorf = Dorf.new()
	add_child(dorf)
	dorf.setup(g, self)
	ex = Extras.new()
	add_child(ex)
	ex.setup(g, self)
	if gr:
		wald = Wald.new()
		g.lnode(wald)
		wald.setup(g, gr, self)
		feld = Feld.new()
		g.lnode(feld)
		feld.setup(g, gr, self)
	if an:
		buero = Buero.new()
		add_child(buero)
		buero.setup(g, self, an)
	if annex:
		dorm = Dorm.new()
		g.lnode(dorm)
		dorm.setup(g, annex)
	_office_props()
	refresh_day()
	place_trophy()

# ---------------- Jobs ----------------
var jj: Jahresjob
var kl: Kollegin
var wt: Wetter
var vf: Vorfall
var jagd: Jagd
var wr: Wunschraum
var ku: Kueche
var hs: Haeuser
var kb: Krummbein
var ht: HmTurnier
var sc: Schmuck
var ko: Kommissar
var ns: Nachsitzen
var ho: Hausordnung
var an_see: Angeln
var bt: BesenTuev
var to: Torwache
var ro: Rohrbruch
var sa: Schach
var ch: Chor
var fg: Fuehrung
var bp: Baumpflege
var nb: Norbert
var kr: Kranken
var eu: Eulerei
var gh: Gewaechshaus
var uh: Uhrturm
var ub: Ueberfaellig
var ki: Kurier
var tu: Turban
var gp: Grossputz
var ak: Akte
var lm: Leumund
var dk: Doppelkatze
var ww: WerWars
var nh: Nerhegeb
var sw: Sternwarte
var wg: Wagen
var gs: Geister
var st: Sprechtag
var kw: Kwikkurs
func jobs() -> Array:
	return (vf.liste() if vf else []) + (nb.liste() if nb else []) + (kr.liste() if kr else []) + (eu.liste() if eu else []) + (gh.liste() if gh else []) + (uh.liste() if uh else []) + (ub.liste() if ub else []) + (ki.liste() if ki else []) + (tu.liste() if tu else []) + (gp.liste() if gp else []) + (ak.liste() if ak else []) + (lm.liste() if lm else []) + (dk.liste() if dk else []) + (ww.liste() if ww else []) + (nh.liste() if nh else []) + (jagd.liste() if jagd else []) + (wr.liste() if wr else []) + (bp.liste() if bp else []) + (ku.liste() if ku else []) + (kb.liste() if kb else []) + (ko.liste() if ko else []) + (ns.liste() if ns else []) + (ho.liste() if ho else []) + (st.liste() if st else []) + (an_see.liste() if an_see else []) + (bt.liste() if bt else []) + (wg.liste() if wg else []) + (to.liste() if to else []) + (ro.liste() if ro else []) + (sa.liste() if sa else []) + (ch.liste() if ch else []) + (fg.liste() if fg else []) + (sw.liste() if sw else []) + (ht.liste() if ht else []) + (sc.liste() if sc else []) + (kw.liste() if kw else []) + (jj.liste() if jj else []) + (wt.liste() if wt else []) + (hs.liste() if hs else []) + [
		{ "id": "ruestung", "title": "Rüstungen ölen", "area": "castle", "status": "open", "pay": "2 Sickel je Rüstung (täglich)",
			"desc": "Quietschende Rüstungen im Korridor ölen. Dann petzen sie nachts nicht mehr, wo du langgehst.", "spawn": _spawn_armor },
		{ "id": "muell", "title": "Müll aufsammeln", "area": "castle", "status": "open", "pay": "1 Sickel je Stück",
			"desc": "Tagsüber werfen freche Schüler Papier und Bonbonpapier weg. Aufheben, einstecken, kassieren.", "spawn": Callable() },
		{ "id": "pokale", "title": "Pokale polieren", "area": "annex", "status": "open", "pay": "5 Sickel (täglich)",
			"desc": "Im Pokalzimmer (Treppenhaus, 2. Absatz, Osttür) warten vier Vitrinen voller angelaufener Pokale.", "spawn": _spawn_trophies },
		{ "id": "duell", "title": "Duellierclub für Squibs", "area": "annex", "status": "open", "pay": "4 Sickel je überholtem Platz, Goldener Flummi",
			"desc": "Besenkammer am Ostabsatz: Flummi gegen die Wand. Blocken, fangen, zurückwerfen – an der Rangliste der Squibs vorbei. Ab einer guten Combo wird's ein echtes Duell. In Filchs Kopf.", "spawn": _spawn_duel },
		{ "id": "fund", "title": "Fundsachen (nur Mrs. Norris)", "area": "castle", "status": "open", "pay": "Ansehen bei Schülern oder Lehrern",
			"desc": "Täglich verliert jemand etwas im Schloss. Nur Mrs. Norris riecht es. Ab in die Fundkiste im Büro – mal freut sich ein Schüler, mal ein Lehrer.", "spawn": _spawn_lost },
		{ "id": "tribuene", "title": "Quidditch-Tribünen fegen", "area": "grounds", "status": "open", "pay": "8 Sickel (an Spieltagen)",
			"desc": "Jeden dritten Tag ist Quidditch. Danach: Popcorn, Wimpel, verlorene Zähne unter den Tribünen. Feldtor im Osten der Ländereien.", "spawn": Callable() },
		{ "id": "wald", "title": "Zutaten im Verbotenen Wald", "area": "grounds", "status": "open", "pay": "Trankzutaten",
			"desc": "Kräuter, Spinnengift und Einhornhaar für die verbotenen Tränke. Die Spinne mit der Laterne weglocken, dann holt Mrs. Norris das Gift. Nur mit Mut.", "spawn": Callable() },
		{ "id": "hogsmeade", "title": "Geheimgang nach Hogsmeade", "area": "castle", "status": "open", "pay": "Einkaufen im Dorf",
			"desc": "Irgendwo im Korridor soll ein Gang ins Dorf führen – Mrs. Norris riecht so was. Im Dorf: Honigtopf, Zonkos (kauft Konfisziertes zurück!), Drei Besen, Eulenpost, Derwisch & Banges.", "spawn": Callable() },
	]

func job_done_today(id: String) -> int:
	return int(g.day_done.get(id, 0))

func _mark(id: String) -> void:
	g.day_done[id] = job_done_today(id) + 1

# Tagesbeginn: alle Job-Interaktionen neu anlegen
func refresh_day() -> void:
	_neu_t = 4.0
	_dunkel = g.dark_level
	for it in spawned:
		g.remove_interact(it)
	spawned.clear()
	for n in nodes:
		if is_instance_valid(n):
			n.queue_free()
	nodes.clear()
	for j in jobs():
		if j.spawn.is_valid():
			j.spawn.call()
	_spawn_forbidden()
	_spawn_troll()
	if uw:
		uw.spawn_dealer(self)
	if rt:
		rt.spawn()
	if dorm:
		dorm.spawn(self)
	if funde:
		funde.spawn()
	if kk:
		kk.spawn()
	if annex:
		annex._chef_setzen()
	if wt:
		wt.spawn()
	if bp:
		bp.spawn()
	if nh:
		nh.spawn()
	if nb:
		nb.spawn()
	if kr:
		kr.spawn()
	if eu:
		eu.spawn()
	if gh:
		gh.spawn()
	if uh:
		uh.spawn()
	if ub:
		ub.spawn()
	if ki:
		ki.spawn()
	if tu:
		tu.spawn()
	if gp:
		gp.spawn()
	if ak:
		ak.spawn()
	if lm:
		lm.spawn()
	if dk:
		dk.spawn()
	if ww:
		ww.spawn()
	if vf:
		vf.spawn()
	if jagd:
		jagd.spawn()
	if kw:
		kw.spawn()
	if kb:
		kb.spawn()
	if ko:
		ko.spawn()
	if ns:
		ns.spawn()
	if ho:
		ho.spawn()
	if st:
		st.spawn()
	if ht:
		ht.spawn()
	if sc:
		sc.spawn()
	if bt:
		bt.spawn()
	if wg:
		wg.spawn()
	if to:
		to.spawn()
	if ro:
		ro.spawn()
	if gs:
		gs.spawn()
	if kl:
		kl.spawn()
	if wr:
		wr.spawn()
	if ku:
		ku.spawn()
	if jj:
		jj.spawn()
	if boss:
		boss.spawn()
	if wald:
		wald.spawn()
	if vs:
		vs.spawn()
	if feld:
		feld.spawn()
	if dorf:
		dorf.spawn()
	if ex:
		ex.spawn()
	Festtag.spawn(g, self)

func _add(o: Dictionary) -> Dictionary:
	o["extra"] = true
	var it: Dictionary = g.add_interact(o)
	spawned.append(it)
	return it

# Rüstungen im Korridor (Positionen aus castle.json)
func _spawn_armor() -> void:
	var i := 0
	for a in g.castle.data.armor:
		var key := "ruestung_%d" % i
		i += 1
		if g.day_done.has(key):
			continue
		var p := Vector3(a.p[0], 0.0, a.p[2])
		var face := Vector3(-signf(p.x), 0, 0) * 0.9
		_add({ "pos": p + face, "r": 1.3, "label": "Rüstung ölen", "hold": 1.6, "sound": "clank", "anim": "tinker",
			"on_done": func():
				g.day_done[key] = 1
				_mark("ruestung")
				if job_done_today("ruestung") == 1:
					g.ui.tip("[i]O'Connell's Odorless Oil – for squeaky armour, shiny lamps and slicked-back hair.[/i] Filch benutzt es für alles drei.", 3.5)
				g.audio.play("pickup", -8.0, 1.3)
				if kk:
					kk.add_oil(8.0, "Ein Schluck fürs Laternchen abgezweigt.")
				g.add_sickel(2, "Rüstung geölt – quietscht nicht mehr") })

# Pokalzimmer: einmal täglich die Vitrine polieren
func _spawn_trophies() -> void:
	if annex == null or g.day_done.has("pokale"):
		return
	Klassen.stumpf(annex, true)
	var st_ := { "n": 0 }
	for i in Klassen.VITRINEN.size():               # vier Vitrinen im Pokalzimmer
		var i_ := i
		_add({ "pos": Klassen.VITRINEN[i] + Vector3(0, Annex.Y0, 0.95), "r": 1.0, "who": "filch", "label": func(): return "Pokale polieren (%d/4)" % st_.n, "hold": 1.6, "anim": "tinker", "sound": "clank",
			"on_done": func():
				st_.n += 1
				Klassen.stumpf(annex, false, i_)
				if st_.n < 4:
					g.bubble(g.filch, ["Jugend von heute. Alles angegrabscht.", "Den hier hab ich 1974 schon mal geputzt.", "Man kann sich drin sehen. Leider."][st_.n - 1], 2.0, 2.25)
					return
				_mark("pokale")
				Klassen.politur(annex)
				g.bubble(g.filch, "ICH! Als POKALPOLIERER!", 2.0, 2.25)
				g.add_sickel(5, "Pokale glänzen wieder (bis morgen)") })

var duel: Duel
var trophy: Node3D

func _spawn_duel() -> void:
	if annex == null:
		return
	if duel == null:
		duel = Duel.new()
		add_child(duel)
		duel.setup(g, annex)
	_add({ "pos": Vector3(37.3, Annex.Y0 + 5.0, 12.5), "r": 1.3, "label": "Aushang lesen (Duellierclub)",
		"on_done": func():
			g.ui.toast("„Duellierclub für Squibs – Training täglich, Besenkammer. Zauberstab nicht nötig.“\nHandschriftlich: A. Filch, Vorsitzender.", 3.5)
			_spawn_duel_sign_again() })
	_spawn_duel_start()

func _spawn_duel_sign_again() -> void:
	_add({ "pos": Vector3(37.3, Annex.Y0 + 5.0, 12.5), "r": 1.3, "label": "Aushang lesen (Duellierclub)",
		"on_done": func():
			g.ui.toast("„Duellierclub für Squibs – Training täglich, Besenkammer. Zauberstab nicht nötig.“\nHandschriftlich: A. Filch, Vorsitzender.", 3.5)
			_spawn_duel_sign_again() })

func _spawn_duel_start() -> void:
	_add({ "pos": duel.W(47.0, 0, 20.6), "r": 1.4, "label": "Flummi-Duell starten",
		"on_done": func():
			duel.start()
			await duel.finished
			_spawn_duel_start() })

# Goldener Flummi im Büro (Wandbrett an der Westwand)
func place_trophy() -> void:
	if annex == null or is_instance_valid(trophy) or not g.perks.has("flummi"):
		return
	trophy = Node3D.new()
	add_child(trophy)
	# steht oben auf dem Aktenschrank
	trophy.add_child(HdProps.make("Flummi_Pokal", Vector3(-3.6, Annex.Y0 + 2.11, -62.0), PI / 2))
	annex.sign_text("Goldener Flummi", Vector3(-3.28, 2.2, -62.0), PI / 2, 16)

# ---------------- Büro: Schwarzes Brett + Pritsche ----------------
func _office_props() -> void:
	if annex == null:
		return
	var Y := Annex.Y0
	# Schwarzes Brett neben der Tür
	annex.pr("Pinnwand", Vector3(2.3, 1.6, -59.0), PI)
	for k in 5:
		annex.pr("Zettel_%d" % (k % 3), Vector3(1.92 + (k % 3) * 0.36, 1.95 - (k / 3) * 0.37, -59.045), PI).rotation.z = 0.09 * sin(k * 5.0)
	annex.sign_text("Nebenjobs", Vector3(2.3, 2.2, -59.15), PI, 22)
	# Brett mit den Katzenberichten (Rückwand, links neben der Fackel)
	annex.pr("Pinnwand", Vector3(-2.2, 1.6, -67.0))
	for k in 4:
		annex.pr("Zettel_%d" % ((k + 1) % 3), Vector3(-2.5 + (k % 2) * 0.58, 1.95 - (k / 2) * 0.37, -66.955)).rotation.z = 0.1 * sin(k * 4.0 + 1.0)
	annex.sign_text("Katzenberichte", Vector3(-2.2, 2.2, -66.9), 0.0, 20)
	g.add_interact({ "pos": Vector3(-2.4, Y, -65.9), "r": 1.1, "label": "Katzenberichte ansehen", "extra": true, "who": "any", "on_done": _cat_board })
	g.add_interact({ "pos": Vector3(2.3, Y, -59.9), "r": 1.2, "label": "Schwarzes Brett lesen", "extra": true, "on_done": _board })
	# Aktenschrank „Konfisziert & höchst gefährlich“ (gibt's schon an der Westwand) + Fundkiste davor
	annex.solid(-3.95, -3.35, -60.9, -60.3, 0.0, 0.45, null)
	annex.pr("Kiste", Vector3(-3.65, 0, -60.6), 0.0, { "size": Vector3(0.6, 0.48, 0.6) })
	annex.sign_text("Fundkiste", Vector3(-3.3, 0.62, -60.6), PI / 2, 14)
	g.add_interact({ "pos": Vector3(-2.6, Y, -63.2), "r": 1.2, "label": "Aktenschrank & Fundkiste", "extra": true, "who": "any", "on_done": _drawer })
	annex.schrank_verriegeln(g.ruf.schloss)
	_bett_punkt()
	var ke := KleinEinbruch.new()
	add_child(ke)
	ke.setup(g, self)

# Klappbett: erst herunterklappen, dann schlafen. Geht Filch weg, klappt er es wieder hoch.
const BETT_VOR := Vector3(-0.35, Annex.Y0, -65.25)
func _bett_punkt() -> void:
	g.add_interact({ "pos": BETT_VOR, "r": 1.2, "extra": true, "label": func():
		if not annex.bett_offen:
			return "Bett herunterklappen"
		return "Schlafen (bis zum Abend)" if not g.dark_level else "Schlafen (bis zum Morgen)", "on_done": _bett })

func _bett() -> void:
	if annex.bett_offen:
		await _sleep()
		return
	g.control_lock = true
	if g.filch.global_position.z < -65.3:       # Platz machen, sonst klappt es auf die Füße
		g.place_actor(g.filch, Vector3(g.filch.global_position.x, Annex.Y0, -65.3), PI)
	g.filch.yaw = PI
	annex.bett_klappen(true)
	await g.wait(1.2)
	g.control_lock = false
	_bett_punkt()

var _dunkel := false
var _neu_t := -1.0                # gleich im Notizbuch melden, was heute neu ist
func _process(dt: float) -> void:
	if _dunkel != g.dark_level and int(g.chapter) == 3 and not g.control_lock:      # Kapitel 3 macht erst nach dem Aufbau Tag oder Nacht
		refresh_day()
	if _neu_t > 0.0 and g.state == "play" and not g.control_lock and not g.ui.dialog_active and g.active == g.filch:
		_neu_t -= dt
		if _neu_t <= 0.0 and g.journal:
			g.journal.neues_melden()
	if annex and annex.bett_offen and not g.control_lock and g.filch.global_position.distance_to(BETT_VOR) > 2.6:
		annex.bett_klappen(false)

# ---------------- Fundsachen ----------------
const LOST := [
	["eine Kröte namens Trevor", "schueler", "Ein Erstklässler weint vor Glück. Und die Kröte auch, irgendwie."],
	["ein Erinnermich (leuchtet rot)", "schueler", "Der Besitzer hatte vergessen, dass er es verloren hat."],
	["einen Quidditch-Handschuh", "schueler", "Die Hüterin von Hufflepuff ist gerettet."],
	["einen Liebesbrief (fast ungeöffnet)", "schueler", "Der Schreiber ist dankbar. Und sehr rot."],
	["einen Zaubertränke-Aufsatz", "schueler", "Abgabe heute. Knapp."],
	["Professor Flitwicks Notenblatt", "lehrer", "Flitwick quiekt vor Freude."],
	["McGonagalls Lesebrille", "lehrer", "„Danke, Argus.“ Ein Lächeln. Fast."],
	["Professor Sprouts Gartenhandschuh", "lehrer", "Riecht nach Alraune. Sprout ist begeistert."],
	["eine Tüte Zitronenbrausebonbons", "lehrer", "Dumbledore zwinkert. Das zählt."],
	["Quirrells Turbanklammer", "lehrer", "Quirrell wird blass und bedankt sich hastig. Seltsam."],
]
const LOST_SPOTS := [Vector3(-8, 0, 3), Vector3(0, 0, -28), Vector3(-1.5, 0, -49), Vector3(6, 0, -11), Vector3(-6, 0, -3),
	Vector3(-2, 0, 16), Vector3(12, 0, 17), Vector3(11.5, 0, -14), Vector3(-5, 0, 11), Vector3(3, 0, -20)]

func _spawn_lost() -> void:
	var spots: Array = LOST_SPOTS.duplicate()
	var rng := RandomNumberGenerator.new()
	rng.seed = g.day * 7919
	for i in 2:
		var key := "fund_%d" % i
		if g.day_done.has(key):
			continue
		var p: Vector3 = spots.pop_at(rng.randi() % spots.size())
		# abwechselnd: ein Schüler-, ein Lehrerding
		var pool: Array = LOST.filter(func(l): return l[1] == ("schueler" if (i + g.day) % 2 == 0 else "lehrer"))
		var l: Array = pool[rng.randi() % pool.size()]
		var n := Node3D.new()
		g.lnode(n)
		n.global_position = Vector3(p.x, g.ground_at(p.x, p.z, 1.0) + 0.06, p.z)
		n.add_child(HdProps.make({ "schueler": "Fund_Schachtel", "lehrer": "Brief" }[l[1]] if not "Tüte" in l[0] else "Bohnentuete", Vector3(0, -0.05, 0), rng.randf() * TAU))
		nodes.append(n)
		_add({ "pos": n.global_position, "r": 1.0, "who": "cat", "label": "Schnüffeln … Fundsache!", "on_done": func():
			g.day_done[key] = 1
			if is_instance_valid(n):
				n.queue_free()
			g.audio.play("pickup", -8.0, 1.6)
			if not g.ruf.fund.is_empty():
				g.ui.toast("Mrs. Norris hat schon was im Maul. Das andere bleibt liegen … nein, sie nimmt beides. Katze.", 2.0)
			g.ruf.fund = { "name": l[0], "kind": l[1], "thanks": l[2], "n": int(g.ruf.fund.get("n", 0)) + 1 }
			g.ui.toast("Gefunden: [b]%s[/b]\n[font_size=18]Ab damit in die Fundkiste im Büro.[/font_size]" % l[0], 2.4) })

func _deliver_lost() -> void:
	var f: Dictionary = g.ruf.fund
	g.ruf.fund = {}
	_mark("fund")
	g.audio.play("pickup", -6.0, 1.0)
	g.ruf.good_deed(f.name)
	var k := int(f.get("n", 1))
	if f.kind == "lehrer":
		g.add_ansehen(3.0 * k, f.thanks)
	else:
		g.ruf.add("schueler", 4.0 * k, f.thanks)

# ---------------- Verbotene Fundstücke (nur die Katze kommt ran – Risiko Katzenbericht) ----------------
func _spawn_forbidden() -> void:
	if annex == null:
		return
	var Y := Annex.Y0
	var spots := [
		["verbotenes_buch", Vector3(-6.4, Y + 10.0, -3.2), "Knurrendes Buch schnappen"],
		["drachenblut", Vector3(-17.0, Y, 13.4), "Phiole stibitzen"],
		["socke", Vector3(52.0, Y, -8.5), "Socke klauen"],
		["akte", Vector3(49.0, Y, -2.0), "Akte „Schulrat – privat“ schnappen"],
	]
	for s in spots:
		var id: String = s[0]
		var key := "verb_" + id
		if g.day_done.has(key):
			continue
		if id == "akte" and (int(g.chapter) >= 5 or g.ruf.wege.get("akte", false) or g.ruf.has_thing("akte")):
			continue        # die Akte gibt es nur einmal
		if (id == "verbotenes_buch" and g.day % 2 == 0) or (id == "socke" and g.day % 2 == 1):
			continue        # Buch und Socke im Wechsel, die Phiole jeden Tag
		var p: Vector3 = s[1]
		p.y = g.ground_at(p.x, p.z, p.y + 1.2) + 0.05
		var n := Node3D.new()
		g.lnode(n)
		n.global_position = p
		var teil: String = { "drachenblut": "Phiole_Blut", "verbotenes_buch": "Buch", "akte": "Heft" }.get(id, "Socke")
		var mi := HdProps.make(teil, Vector3(0, -0.04, 0), 0.6)
		if teil == "Buch":      # Regalbuch ist ein Einheitsmaß (1 m) – hier als echtes Buch, das knurrend zuckt
			mi.free()
			mi = HdProps.make(teil, Vector3(0.15, 0.0, 0), 0.0, { "size": Vector3(0.065, 0.3, 0.22) })
			mi.rotation = Vector3(0, 0, PI / 2)
			var tw := n.create_tween().set_loops()
			for w in [0.10, -0.08, 0.05, 0.0]:
				tw.tween_property(n, "rotation:y", 0.6 + w, 0.07)
			tw.tween_interval(1.3)
			n.rotation.y = 0.6
		n.add_child(mi)
		nodes.append(n)
		_add({ "pos": p, "r": 0.9, "who": "cat", "label": s[2], "on_done": func():
			g.day_done[key] = 1
			if is_instance_valid(n):
				n.queue_free()
			g.add_item(id, 1)
			if id == "akte":
				g.ruf.wege["akte"] = true
			g.audio.play("pickup", -8.0, 0.9)
			g.ui.toast("Mrs. Norris hat: [b]%s[/b]\n[font_size=18]Illegal! Lehrer dürfen das bei Filch nicht finden – ab in die Schublade im Büro.[/font_size]" % Ruf.thing_name(id), 3.0) })

# ---------------- Troll-Fund (Mädchenklo): Überbleibsel vom Halloween-Troll, nur einmal ----------------
func _spawn_troll() -> void:
	if annex == null:
		return
	var Y := Annex.Y0
	for s in [["trollzahn", Vector3(28.7, Y, -20.6), "Was ist das da unter dem Waschbecken …?"], ["trollkeule", Vector3(24.6, Y, -21.6), "Holzsplitter aufheben"]]:
		var id: String = s[0]
		if g.ruf.wege.get("fund_" + id, false):
			continue
		var p: Vector3 = s[1]
		var n := Node3D.new()
		g.lnode(n)
		n.global_position = p
		n.add_child(HdProps.make("Trollzahn" if id == "trollzahn" else "Keulenstueck", Vector3.ZERO, 0.7))
		nodes.append(n)
		_add({ "pos": p, "r": 1.0, "who": "any", "label": s[2], "on_done": func():
			g.ruf.wege["fund_" + id] = true
			if is_instance_valid(n):
				n.queue_free()
			g.add_item(id, 1)
			g.audio.play("pickup", -6.0, 0.7)
			g.ui.toast("[b]%s[/b]\n[font_size=18]Beweisstück aus der Halloweennacht. Eigentlich Schuleigentum – wenn ein Lehrer das sieht, ist es weg. Der Mann am Bootshaus zahlt gut.[/font_size]" % Ruf.thing_name(id), 3.5) })

# ---------------- Schublade & Türschloss ----------------
func _drawer() -> void:
	g.add_interact({ "pos": Vector3(-2.6, Annex.Y0, -63.2), "r": 1.2, "label": "Aktenschrank & Fundkiste", "extra": true, "who": "any", "on_done": _drawer })
	var r: Ruf = g.ruf
	while true:
		var n := r.pocket_things().size()
		var opts: Array = []
		var acts: Array = []
		if not r.fund.is_empty():
			opts.append("Fundsache in die Fundkiste: %s" % r.fund.name); acts.append("fund")
		if n > 0:
			opts.append("Alles aus der Tasche einlagern (%d Sorten)" % n); acts.append("store")
		if buero and not buero.fancy():
			opts.append("Büro verschönern … (%d von %d Stück)" % [buero.owned(), Buero.STUFF.size()]); acts.append("buero")
		if sc and not sc.fertig():
			opts.append("Schloss verschönern … (%d von %d)" % [Schmuck.DINGE.filter(func(d): return sc.hat(d.id)).size(), Schmuck.DINGE.size()]); acts.append("schmuck")
		if kk and kk.erb_stage() == 0 and g.day >= 2:
			opts.append("Was ist das ganz hinten? Ein alter Brief …"); acts.append("erb")
		if int(g.items.get("waldkraut", 0)) >= 3:
			opts.append("Muntermacher brauen (3 Waldkräuter)"); acts.append("munter")
		if int(g.items.get("kuerbis", 0)) > 0:
			opts.append("Kürbis im Kessel auspressen (2 Flaschen Kürbissaft)"); acts.append("juice")
		if r.schloss == 0:
			opts.append("Riegel und Vorhängeschloss an den Schrank basteln (12 Sickel) – hält meistens"); acts.append("lock1")
		if r.schloss <= 1:
			opts.append("Zauberschloss von Flitwick (30 Sickel) – hält JEDEN ab, aber nur %d Tage" % KleinEinbruch.ZAUBER_TAGE); acts.append("lock2")
		opts.append("Fertig"); acts.append("close")
		var info := "[b]In der Schublade:[/b]\n" + r.lager_text()
		info += "\n\n[b]Schloss am Schrank:[/b] " + ["keins", "Vorhängeschloss", "Zauberschloss (noch %d Tage)" % maxi(0, r.schloss_bis - g.day)][r.schloss]
		if int(g.items.get("tarnumhang", 0)) > 0:
			info += "\n[b]Tarnumhang:[/b] noch %d Mal (Taste T)" % int(g.items.tarnumhang)
		var c: int = await g.choose("Aktenschrank „Konfisziert & höchst gefährlich“", opts, info)
		if c < 0 or acts[c] == "close":
			return
		match acts[c]:
			"fund":
				_deliver_lost()
			"juice":
				kk.press_juice()
			"munter":
				g.add_item("waldkraut", -3)
				g.add_item("muntermacher", 1)
				g.audio.play("whoosh", -8.0, 0.5)
				g.ui.toast("Ein [b]Muntermacher[/b]. Riecht nach Wald und Verzweiflung. Filch trinkt ihn, wenn die Puste leer ist: 2 Minuten ohne Ermüdung.", 3.2)
			"erb":
				await kk.read_letter()
			"buero":
				await buero.menu()
			"schmuck":
				await sc.menu()
			"store":
				var k := r.store_all()
				g.audio.play("clank", -10.0, 1.2)
				g.ui.toast("%d Sachen weggeschlossen. Hier sucht kein Lehrer." % k, 1.8)
			"lock1", "lock2":
				var cost := 12 if acts[c] == "lock1" else 30
				if g.sickel < cost:
					g.ui.toast("Zu wenig Sickel.", 1.5)
				else:
					g.add_sickel(-cost, "Schrankschloss")
					r.schloss_setzen(1 if acts[c] == "lock1" else 2)
					await _schloss_basteln(r.schloss)
					return

# Filch steht vor dem Schrank, hämmert den Riegel an und hängt das Schloss ein
func _schloss_basteln(stufe: int) -> void:
	g.control_lock = true
	g.place_actor(g.filch, Vector3(-2.62, Annex.Y0, -63.33), -PI / 2)
	annex.schrank_verriegeln(stufe, true)
	var t0: float = g.t
	while g.t - t0 < 2.4:
		if g.filch.rig:
			g.filch.rig.tinker = true
		await g.get_tree().process_frame
	if g.filch.rig:
		g.filch.rig.tinker = false
	g.bubble(g.filch, "HÄLT." if stufe == 1 else "Flitwick sagt, es beißt. Gut.", 1.8, 2.25)
	await g.wait(0.6)
	g.control_lock = false

func _cat_board() -> void:
	g.add_interact({ "pos": Vector3(-2.4, Annex.Y0, -65.9), "r": 1.1, "label": "Katzenberichte ansehen", "extra": true, "who": "any", "on_done": _cat_board })
	g.journal.open("katze")

func _board() -> void:
	g.add_interact({ "pos": Vector3(2.3, Annex.Y0, -59.9), "r": 1.2, "label": "Schwarzes Brett lesen", "extra": true, "on_done": _board })
	g.journal.open("quest")

func _sleep() -> void:
	_bett_punkt()
	if sleep_hook.is_valid() and await sleep_hook.call():
		return
	await sleep_through()

# Einfach weiterschlafen: Tag <-> Nacht, Jobs erneuern
func sleep_through() -> void:
	g.control_lock = true
	await g.ui.fade(1.0, 0.8)
	g.audio.play("whoosh", -14.0, 0.4)
	await g.ui.show_card("", "Zzz …", "", 1.2)
	if g.dark_level and kk and await kk.maybe_dream():
		await g.ui.show_card("", "Zzz …", "", 1.0)
	set_daytime(g.dark_level)
	g.place_actor(g.filch, BETT_VOR, 0.0)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	await g.ui.fade(0.0, 0.8)
	g.control_lock = false
	g.ruf.heal()
	g.ui.toast("Ein neuer Tag. Neue Flecken, neue Jobs." if not g.dark_level else "Es ist Nacht. Zeit für die Runde.", 2.2)
	if buero:
		buero.on_wake()
	if not g.dark_level:
		await g.ruf.on_new_day()
		if boss:
			await boss.on_new_day()
	elif halle and halle.due():
		await halle.evening()
	g.autosave()

# true = Tag, false = Nacht. Ein neuer Tag erneuert die Nebenjobs.
func set_daytime(day: bool) -> void:
	if day:
		Tagebuch.schreiben(g)
		Prophet.drucken(g)
		g.day += 1
		g.day_done = {}
		g.chapter_ref._day()
	else:
		g.chapter_ref._night()
	refresh_day()
