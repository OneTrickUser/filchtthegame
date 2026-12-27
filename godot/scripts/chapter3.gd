# Kapitel 3 – Weihnachten: Das Schloss ist halb leer, Filch hat Zeit für seinen Plan.
# Rezept aus der Verbotenen Abteilung (nachts), Hornpulver aus Snapes Vorratskammer (kaufen oder klauen),
# Strafarbeit: vier Schüler zu Hagrid bringen, Zwielichtpilze am Waldrand, erster Trank im Büro.
# Zwischen den Schritten ist die Welt offen: Ländereien, Nebenjobs (FreeRoam), Schlafen = Tag/Nacht.
class_name Chapter3
extends RefCounted

const Y0 := Annex.Y0
const B := Y0 + 10.0     # Bibliotheksboden
const STEPS := ["Weihnachten", "Die Verbotene Abteilung", "Snapes Vorräte", "Strafarbeit", "Der erste Trank"]
const ITEM_NAMES := {
	"rezept": "Rezeptseite (Besänftigungstrank)",
	"hornpulver": "Hornpulver (aus Snapes Vorrat)",
	"zwielichtpilz": "Zwielichtpilze",
}
const SNAPE_PRICE := 15
const HOF_DOOR := Vector3(-4.0, 0.0, 19.0)
const CELL := Vector3(-17.4, Y0, 12.75)      # Snapes Vorratskammer (Kerkerzelle rechts)
const SNAPE_FAR := Vector3(-21.0, Y0, 19.6)

var g
var castle: Castle
var annex: Annex
var snow: SnowFall

func _init(game) -> void:
	g = game

func run(start := 0) -> void:
	castle = g.castle
	castle.winter()
	annex = Annex.new()
	g.lnode(annex)
	annex.build(g)
	annex.build_library()
	annex.fill_shelf(g.conf)
	annex.castle_door_meshes()
	annex.make_doors(func(): return true, func(): return true)
	var tun := Tunnels.new()
	g.lnode(tun)
	tun.setup(g, true)
	g.castle.geflickte_ruestung(g)
	Jahreszeit.schmuecken(g, annex)
	# Ländereien (offene Welt) + Tür im Hof
	g.grounds = Grounds.new()
	g.lnode(g.grounds)
	g.grounds.build(g, true)
	annex.add_door(HOF_DOOR, "Hinaus auf die Ländereien", Grounds.ENTRY, 0.0)
	annex.add_door(Vector3(0.0, Grounds.Y, -40.5), "Ins Schloss (Hof)", HOF_DOOR + Vector3(0, 0, -1.2), PI)
	annex.sign_text("Zu den Ländereien", HOF_DOOR + Vector3(0, 3.1 - Y0, 0.3), PI, 44)
	g.freeroam = FreeRoam.new()
	g.lnode(g.freeroam)
	g.freeroam.setup(g, annex, g.grounds)
	snow = SnowFall.new()
	snow.g = g
	snow.an = annex
	g.lnode(snow)
	for f in [[g.filch, false], [g.cat, true]]:
		g.lnode(Schneespur.new(g, f[0], f[1], im_schnee))
	if start == 0 and g.sickel < 10:
		g.sickel = 10
	g.ui.set_money(g.sickel, true)
	var steps := [step_christmas, step_library, step_snape, step_detention, step_brew]
	for i in range(start, steps.size()):
		g.write_save(3, i)
		await steps[i].call(i == start)
		g.ui.set_objective("")    # zwischen Aufgaben: nichts anzeigen

# ---------------- Helfer ----------------
func fresh_place(p: Vector3, yaw: float) -> void:
	g.place_actor(g.filch, p, yaw)
	g.place_actor(g.cat, p + Vector3(0.8, 0, -0.8), yaw)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	annex._update_zone()
	g.ui.fade(0.0, 0.8)
	g.ui.show_hud(true)

func _day() -> void:
	g._set_sky("dusk")
	g.dark_level = false
	g.audio.birds = false
	if g.crowd == null:
		g.crowd = Crowd.new()
		g.level_root.add_child(g.crowd)
		var defs := Crowd.castle_defs(int(g.chapter))
		# ein Lehrer auf Runde (kontrolliert Filchs Taschen, wenn er Verbotenes dabeihat)
		defs.append({ "type": "walker", "file": Zeit.runde(int(g.chapter)), "adult": true, "speed": 1.1,
			"route": [Vector3(-2, 0, 16), Vector3(-6, 0, -3), Vector3(0, 0, -28), Vector3(6, 0, -11)] })
		g.crowd.setup(g, defs)

func _night() -> void:
	g._set_sky("night")
	g.dark_level = true
	g.audio.birds = false
	if g.crowd:
		for n in g.crowd.npcs:
			if is_instance_valid(n.npc):
				n.npc.queue_free()
		for gr in g.crowd.groups:
			if gr.it != null:
				g.remove_interact(gr.it)
		for n in g.crowd.npcs:
			if n.it != null:
				g.remove_interact(n.it)
		for gr in g.crowd.groups:
			if gr.get("bag_it") != null:
				g.remove_interact(gr.bag_it)
			if gr.has("bag") and is_instance_valid(gr.bag):
				gr.bag.queue_free()
		g.crowd.queue_free()
		g.crowd = null

func npc(file: String, p: Vector3, yaw: float, kind := "adult") -> Npc:
	var n: Npc = g.make_npc(file, p, yaw, kind)
	n.look_target = g.filch
	if g.crowd:                      # dieselbe Person darf nicht gleichzeitig als Passant herumlaufen
		g.crowd.doppelt(n)
	return n

func zone() -> String:
	return annex.zone_of(g.filch.global_position)

# Wartet, bis Filch schlafen geht (Klappbett im Büro, Rückwand). Danach ist es Nacht.
func _sleep_to_night(text: String) -> void:
	var ui: GameUI = g.ui
	var slept := { "v": false }
	g.freeroam.sleep_hook = func() -> bool:
		if g.dark_level:
			return false
		slept.v = true
		return true
	ui.set_objective(text)
	var mk = g.add_marker(Vector3(-0.35, Y0 + 0.9, -66.2), 1.0)
	g.skip_fn = func(): slept.v = true
	await g.wait_until(func(): return slept.v)
	g.skip_fn = Callable()
	g.remove_marker(mk)
	g.freeroam.sleep_hook = Callable()
	g.control_lock = true
	await ui.fade(1.0, 0.8)
	await ui.show_card("", "Zzz …", "", 1.0)
	g.freeroam.set_daytime(false)
	g.ruf.heal()
	g.place_actor(g.filch, Vector3(2.0, Y0, -62.6), PI / 2)
	g.place_actor(g.cat, Vector3(1.2, Y0, -61.6), PI)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	annex._update_zone()
	ui.fade(0.0, 0.8)
	g.control_lock = false

# ---------------------------------------------------------------- 0: Weihnachten
func step_christmas(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	_day()
	g.control_lock = true
	ui.show_hud(false)
	await ui.fade(1.0, 0.01)
	g.place_actor(g.filch, Vector3(0.6, Y0, -62.2), PI)
	g.place_actor(g.cat, Vector3(1.4, Y0, -61.0), PI * 0.8)
	g.set_camera_behind(g.filch)
	g.cam_pitch = -0.25
	g.update_camera(1.0)
	annex._update_zone()
	ui.set_objective("")
	await ui.show_card("Jahr 1", "Weihnachten", "Schnee auf den Ländereien. Die meisten Bälger sind nach Hause gefahren.\nEndlich Ruhe. Endlich Zeit für einen Plan.", 3.8)
	ui.fade(0.0, 1.2)
	ui.show_hud(true)
	await g.say([
		["filch", "Weihnachten. Zwei Wochen ohne Stinkbomben. Na ja. Ohne die meisten Stinkbomben."],
		["norris", "Mrrr."],
		["filch", "Und der Schulleiter hat mir zehn Sickel Weihnachtsgeld gegeben. Zehn. Für ein ganzes Jahr Kotze aufwischen."],
		["filch", "Aber genug gejammert. Malfoy will dich loswerden, meine Süße. Also brauen wir dem Schulrat etwas … Überzeugendes."],
		["filch", "Einen Besänftigungstrank. Ein Schluck, und selbst ein Malfoy wird weich wie Butter. Drei Flaschen – eine für jeden, der abstimmt."],
		["filch", "Das Rezept steht in einem Buch in der Verbotenen Abteilung. Tagsüber lässt Madam Pince mich da nicht ran. Nachts … bin ich der Einzige, der aufpasst."],
	])
	ui.tip("Neu: [b]Notizbuch (J)[/b] – Hauptsache, Nebenjobs, Geld. Mit [b]Sickel[/b] kann man bezahlen, verdienen kann man sie mit [b]Nebenjobs[/b].", 9.0)
	await g.wait(1.0)
	ui.set_objective("Lies das [b]Schwarze Brett[/b] neben der Tür.")
	var mk = g.add_marker(Vector3(2.3, Y0 + 1.6, -59.3), 0.8)
	g.skip_fn = func(): g.journal.open("jobs")
	await g.wait_until(func(): return g.journal.is_open)
	g.skip_fn = Callable()
	g.remove_marker(mk)
	if g.dev_mode != "":
		await g.wait(0.6)
		g.journal.close()
	await g.wait_until(func(): return not g.journal.is_open)
	await g.say([
		["filch", "Rüstungen ölen, Pokale polieren, Papierchen aufheben. Das Übliche. Nur dass es diesmal Geld gibt."],
		["filch", "Und draußen liegen die Ländereien. Hagrids Hütte, der See, der Wald. Kann man sich mal ansehen. Muss man aber nicht."],
	])
	ui.tip("Ab jetzt ist die Welt [b]offen[/b]: Durch die Tür im [b]Hof[/b] geht es auf die [b]Ländereien[/b]. Nebenjobs sind freiwillig.", 9.0)

# ---------------------------------------------------------------- 1: Bibliothek bei Nacht
func step_library(fresh: bool) -> void:
	var ui: GameUI = g.ui
	if fresh:
		_day()
		g.control_lock = true
		await ui.fade(1.0, 0.01)
		fresh_place(Vector3(0.6, Y0, -62.2), PI)
		g.control_lock = false
	await _sleep_to_night("Wenn du so weit bist: [b]schlafen[/b] (Klappbett im Büro, Rückwand). In der Nacht geht's in die [b]Bibliothek[/b].\n[font_size=16]Vorher Zeit für Nebenjobs (J).[/font_size]")
	await g.say([
		["filch", "Mitternacht. Zeit für die Bibliothek. Erster Stock, Westgalerie."],
	])
	ui.set_objective("Schleich dich in die [b]Bibliothek[/b] (Treppenhaus → 1. Stock → Westgalerie).")
	var mk = g.add_marker(Vector3(8.7, B, -4.0), 2.4)
	g.skip_fn = func(): annex.travel(Vector3(6.4, B, -4.0), -PI / 2)
	await g.wait_until(func(): return zone() == "bibliothek")
	g.skip_fn = Callable()
	g.remove_marker(mk)
	# Lampe in der Verbotenen Abteilung, ein Buch auf dem Boden – und ein unsichtbarer Besucher
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.75, 0.4)
	lamp.light_energy = 1.6
	lamp.omni_range = 6.0
	g.lnode(lamp)
	lamp.global_position = Vector3(-6.6, B + 1.0, -8.8)
	var lamp_mesh := _lantern(Vector3(-6.6, B, -8.8))
	var book := annex.pr("Buch_Offen", Vector3(-6.2, 10.0, -8.2))
	book.rotation.y = 0.6
	var ghost := npc("s3", Vector3(-6.6, B, -9.2), 0.0, "student")
	ghost.model.visible = false
	ghost.set_map("", false)
	ghost.look_target = null
	await g.wait(0.6)
	g.audio.play("alert", -4.0, 0.6)
	await g.say([
		["erzaehler", "Ein gellender SCHREI aus der Verbotenen Abteilung. Ein Buch schreit – und hört nicht mehr auf."],
		["filch", "Wer ist da?! Ich weiß, dass da jemand ist! Licht in der Verbotenen Abteilung …"],
	])
	ui.tip("Pirsch dich an: [b]Schleichen (C)[/b], [b]Laterne aus (L)[/b]. Wer rennt, wird gehört.", 7.0)
	ui.set_objective("Sieh in der [b]Verbotenen Abteilung[/b] nach.")
	mk = g.add_marker(Vector3(-6.6, B, -8.8), 1.6)
	var heard := { "v": false, "close": false }
	g.skip_fn = func(): heard.close = true
	while not heard.close and not heard.v:
		var d: float = Vector2(g.filch.global_position.x - ghost.global_position.x, g.filch.global_position.z - ghost.global_position.z).length()
		if d < 3.2:
			heard.close = true
		elif d < 9.0 and g.filch.speed > 3.2 and not g.filch.sneaking:
			heard.v = true
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	g.remove_marker(mk)
	# Er flieht: Fußspuren durch die Lücke im Gitter, am Gang entlang zur Tür
	var prints := Node3D.new()
	g.lnode(prints)
	ghost.go([Vector3(-6.6, B, -4.0), Vector3(-3.0, B, -4.0), Vector3(4.6, B, -4.0), Vector3(6.4, B, -4.0)], 4.2)
	var side := { "v": 1.0, "t": 0.0, "last": ghost.global_position }
	var fmat := Prints.material(Prints.shoe(), Color(0.12, 0.1, 0.08, 0.7))
	g.audio.play("step0", -2.0, 1.3)
	await g.say([["filch", "Schritte! Da rennt einer – und ich sehe niemanden. Ein Tarnumhang. SCHON WIEDER!"]])
	var t0 := Time.get_ticks_msec()
	while not ghost.arrived() and Time.get_ticks_msec() - t0 < 8000:
		if ghost.global_position.distance_to(side.last) > 0.55:
			side.last = ghost.global_position
			side.v = -side.v
			var m := MeshInstance3D.new()
			var pm := PlaneMesh.new()
			pm.size = Vector2(0.11, 0.26)
			m.mesh = pm
			m.material_override = fmat
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			prints.add_child(m)
			m.global_position = ghost.global_position + Vector3(cos(ghost.yaw), 0, -sin(ghost.yaw)) * 0.1 * side.v + Vector3.UP * 0.025
			m.rotation.y = ghost.yaw
			m.scale.x = -1.0 if side.v < 0.0 else 1.0
		await g.get_tree().process_frame
	g.audio.play("clank", -6.0, 0.6)
	ghost.queue_free()
	await g.say([
		["filch", "Weg. Zur Tür raus und weg. Na warte. Irgendwann stolperst du über deinen eigenen Umhang."],
		["norris", "Mrrrau."],
		["filch", "Aber sieh mal, was der kleine Dieb liegen gelassen hat. Die Lampe ist noch warm. Und das Buch …"],
	])
	ui.set_objective("Heb das [b]Buch[/b] in der Verbotenen Abteilung auf.")
	mk = g.add_marker(Vector3(-6.2, B, -8.2), 1.0)
	var got := { "v": false }
	g.add_interact({ "pos": Vector3(-6.2, B, -8.0), "r": 1.4, "label": "Buch aufheben", "on_done": func(): got.v = true })
	await g.wait_until(func(): return got.v)
	g.remove_marker(mk)
	book.queue_free()
	g.audio.play("paper")
	g.add_item("rezept", 1)
	await g.say([
		["filch", "„Tränke für Zögernde und Widerspenstige“. Seite 394 … BESÄNFTIGUNGSTRANK."],
		["filch", "Zutaten: eine Prise gemahlenes Horn – Snape hat welches. Drei Zwielichtpilze vom Rand des Verbotenen Waldes. Und ein Kessel. Hab ich."],
		["filch", "Die Seite nehm ich mit. Fürs Protokoll: Der Dieb mit dem Umhang hat sie herausgerissen. Nicht ich."],
	])
	ui.set_objective("")
	if heard.close and not heard.v:
		g.add_ansehen(3, "Leise angepirscht")
	lamp.queue_free()
	lamp_mesh.queue_free()
	prints.queue_free()

# Liegengebliebene Sturmlaterne: Fuß, Messingrahmen, Glas mit Flamme, Dach, Bügel
func _lantern(p: Vector3) -> Node3D:
	var n := Node3D.new()
	g.lnode(n)
	n.global_position = p
	n.rotation.y = 0.4
	n.add_child(HdProps.make("Sturmlaterne", Vector3.ZERO, 0.0, { "scale": 1.15 }))
	return n

# ---------------------------------------------------------------- 2: Snapes Vorräte
func step_snape(fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.8)
	g.freeroam.set_daytime(true)
	fresh_place(Vector3(2.0, Y0, -62.6), PI / 2)
	if not fresh:
		await ui.show_card("", "Am nächsten Morgen", "", 1.6)
	g.control_lock = false
	await g.say([
		["filch", "Erst das Horn. Snape hat eine Vorratskammer im Kerker. Und Snape verschenkt nichts. Nicht mal ein Lächeln."],
	])
	ui.tip("Snape will [b]%d Sickel[/b]. Zu wenig? Nebenjobs – oder warten, bis er dir den Rücken zudreht …" % SNAPE_PRICE, 9.0)
	# Vorratskammer: Regal mit Gläsern in der Zelle
	_vorratsregal()
	annex.sign_text("Vorräte – Prof. S. Snape", Vector3(-19.2, 3.1, 12.75), -PI / 2, 24)
	var sn := npc("g_snape", CELL + Vector3(-0.6, 0, -1.4), PI / 2)
	sn.set_solid(true)
	var st := { "done": false, "phase": 0, "t": 0.0, "caught": 0, "paid": false, "stolen": false, "price": SNAPE_PRICE, "busy": false }
	ui.set_objective("Besorg [b]Hornpulver[/b] aus Snapes Vorratskammer (Kerker).\n[font_size=16]Kaufen (%d Sickel) oder … ausleihen.[/font_size]" % st.price)
	var mk = g.add_marker(CELL, 2.6)
	# Mit Snape reden (kaufen)
	var talk := {}
	talk.neu = func():      # im Wörterbuch, weil Lambdas Variablen schon beim Erzeugen festhalten
		talk.it = g.add_interact({ "pos": func(): return sn.global_position, "r": 2.0, "label": "Mit Snape reden", "extra": true,
			"on_done": func():
				st.busy = true
				sn.manual = false
				sn.path = []
				sn.face_point(g.filch.global_position)
				var i: int = await g.choose("Snape: „Was wollen Sie, Argus?“", ["Hornpulver kaufen (%d Sickel – du hast %d)" % [st.price, g.sickel], "Nichts. Nur … gucken."])
				if i == 0:
					if g.sickel >= st.price:
						g.sickel -= st.price
						g.ui.set_money(g.sickel)
						st.paid = true
						await g.say([["snape", "Hornpulver. Wofür der Hausmeister so etwas braucht, will ich gar nicht wissen. Und jetzt raus aus meinem Kerker."]])
					else:
						await g.say([["snape", "%d Sickel, Argus. Kommen Sie wieder, wenn Sie zählen können. Oder wenn Sie etwas zum Zählen haben." % st.price]])
				else:
					await g.say([["snape", "Gucken kostet nichts. Noch nicht."]])
				st.busy = false
				if not st.paid and not st.stolen:
					talk.neu.call() })
	talk.neu.call()
	# Aus dem Regal nehmen – nur, wenn er nicht hinsieht
	var steal := {}
	steal.neu = func():
		steal.it = g.add_interact({ "pos": CELL + Vector3(0.5, 0, 0), "r": 1.4, "label": "Hornpulver nehmen (heimlich)", "hold": 2.2, "anim": "tinker", "extra": true,
			"on_progress": func(_p):
				if _snape_sees(sn) and not st.busy:
					st.busy = true
					g.remove_interact(steal.it)
					_caught(sn, st, steal.neu),
			"on_done": func():
				if not st.busy:
					st.stolen = true })
	steal.neu.call()
	g.skip_fn = func(): st.paid = true
	# Snape pendelt zwischen Kammer und Nordende des Gangs
	while not st.paid and not st.stolen:
		var dt: float = g.get_process_delta_time()
		if not st.busy:
			st.t += dt
			match st.phase:
				0:   # sortiert Gläser, Rücken zum Gang
					sn.face(PI / 2)
					if st.t > 6.0:
						st.phase = 1
						st.t = 0.0
						sn.go([Vector3(-18.2, Y0, 12.75), Vector3(-21.0, Y0, 12.75), SNAPE_FAR], 1.5)
				1:
					if sn.arrived():
						st.phase = 2
						st.t = 0.0
						sn.face(0.0)
						if randf() < 0.5:
							sn.say_bubble("Wer hat hier schon wieder …", 2.5)
				2:   # schaut nach Norden (weg von der Kammer)
					if st.t > 7.0:
						st.phase = 3
						st.t = 0.0
						sn.go([Vector3(-21.0, Y0, 12.75), Vector3(-18.2, Y0, 12.75), CELL + Vector3(-0.6, 0, -1.4)], 1.5)
				3:
					if sn.arrived():
						st.phase = 0
						st.t = 0.0
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	if talk.has("it"):
		g.remove_interact(talk.it)
	if steal.has("it"):
		g.remove_interact(steal.it)
	g.remove_marker(mk)
	g.add_item("hornpulver", 1)
	g.audio.play("pickup")
	if st.stolen:
		await g.say([["filch", "Hab's. Und keiner hat's gesehen. Wenn Snape fragt: Ratten. Große Ratten."]])
		g.add_ansehen(2, "Unbemerkt geklaut")
	else:
		await g.say([["filch", "%d Sickel für ein bisschen Staub. Halsabschneider. Aber ich hab's." % st.price]])
	sn.go([Vector3(-18.2, Y0, 12.75), Vector3(-21.0, Y0, 12.75), Vector3(-21.0, Y0, 22.0)], 1.4)
	ui.toast("[b]Hornpulver[/b] eingesteckt. Fehlen noch: Zwielichtpilze.", 3.0)

func _snape_sees(sn: Npc) -> bool:
	var f: Vector3 = g.filch.global_position
	var p := sn.global_position
	var d := Vector2(f.x - p.x, f.z - p.z)
	# Hohes Ansehen bei Lehrern: Snape schaut nicht so genau hin, wenn der Hausmeister herumschleicht
	var trust: bool = g.ansehen >= 60.0
	if absf(f.y - p.y) > 2.0 or d.length() > (8.0 if trust else 11.0):
		return false
	if d.length() < 1.6:
		return true
	if absf(wrapf(atan2(d.x, d.y) - sn.yaw, -PI, PI)) > (0.8 if trust else 1.1):
		return false
	return castle.sight_clear(p + Vector3.UP * 1.6, f + Vector3.UP * 1.2)

func _caught(sn: Npc, st: Dictionary, offer_steal: Callable) -> void:
	st.caught += 1
	sn.path = []
	sn.face_point(g.filch.global_position)
	g.audio.play("alert", -4.0)
	st.price += 5
	await g.say([
		["snape", "Argus. Ihre Finger. In MEINEM Regal."],
		["filch", "Ich … hab nur Staub gewischt, Professor."],
		["snape", "Natürlich. Der Preis ist gerade gestiegen. %d Sickel. Und ich behalte Sie im Auge." % st.price],
	])
	g.add_ansehen(-3, "Von Snape erwischt")
	g.ui.set_objective("Besorg [b]Hornpulver[/b] aus Snapes Vorratskammer (Kerker).\n[font_size=16]Kaufen (%d Sickel) oder … ausleihen. Erwischt: %d×[/font_size]" % [st.price, st.caught])
	# zurück an die Arbeit: wieder in die Kammer
	st.phase = 0
	st.t = -4.0
	if sn.global_position.x < -19.0:
		sn.go([Vector3(-21.0, Y0, 12.75), Vector3(-18.2, Y0, 12.75), CELL + Vector3(-0.6, 0, -1.4)], 1.5)
	else:
		sn.go([CELL + Vector3(-0.6, 0, -1.4)], 1.5)
	st.busy = false
	offer_steal.call()

# ---------------------------------------------------------------- 3: Strafarbeit
func step_detention(fresh: bool) -> void:
	var ui: GameUI = g.ui
	if fresh:
		g.control_lock = true
		await ui.fade(1.0, 0.01)
		_day()
		fresh_place(Vector3(0.6, Y0, -62.2), PI)
		g.control_lock = false
	await _sleep_to_night("Pilze wachsen nur nachts. [b]Schlafen[/b] (Klappbett im Büro, Rückwand), dann zum Hof.\n[font_size=16]Vorher Zeit für Nebenjobs (J).[/font_size]")
	await g.say([
		["filch", "Und ausgerechnet heute Nacht hab ich Strafarbeit zu beaufsichtigen. Vier Bälger. Hagrid nimmt sie mit in den Wald."],
		["filch", "Wunderbar. Da komme ich ja ganz zufällig an den Waldrand. Zu den Pilzen."],
	])
	ui.set_objective("Hol die Schüler im [b]Hof[/b] ab.")
	var meet := HOF_DOOR + Vector3(0, 0, -4.0)
	var kids: Array = []
	var defs := [["g_harry", -1.2], ["g_hermine", -0.4], ["g_neville", 0.4], ["g_draco", 1.2]]
	for d in defs:
		var n := npc(d[0], meet + Vector3(d[1], 0, 0), PI, "student")
		kids.append({ "npc": n, "wander": false, "it": null, "mk": null, "re": 0.0 })
	var mk = g.add_marker(meet, 2.4)
	g.skip_fn = func(): annex.travel(meet + Vector3(0, 0, -2.5), 0.0)
	await g.wait_until(func(): return zone() == "" and g.filch.global_position.distance_to(meet) < 4.5)
	g.skip_fn = Callable()
	g.remove_marker(mk)
	await g.say([
		["filch", "Na, wen haben wir denn da. Strafarbeit. Im Wald. Bei Nacht."],
		["filch", "Früher hätte man euch an den Daumen im Kerker aufgehängt. Die Ketten hab ich noch. Gut geölt."],
		["draco", "In den Wald?! Das ist Dienerarbeit! Wenn mein Vater davon hört …"],
		["filch", "Dann soll er mir einen Brief schreiben. Den lege ich zu dem anderen. Abmarsch, zu Hagrid. Und keiner bleibt zurück."],
	])
	ui.tip("Bring alle vier zu [b]Hagrids Hütte[/b]. Wer abhaut, wird mit [b]E[/b] zurückgepfiffen.", 8.0)
	ui.set_objective("Bring die vier zu [b]Hagrids Hütte[/b] (Tür im Hof → Ländereien).")
	mk = g.add_marker(Grounds.HUT_DOOR, 3.0)
	var wanderers := [[2, Vector3(-4.0, Grounds.Y, 16.0), "Oh! Ein Mondkalb-Abdruck …"], [3, Vector3(6.0, Grounds.Y, -34.0), "Ich geh zurück. Das hier ist unter meiner Würde."]]
	var wt := { "t": 0.0, "next": 0 }
	g.skip_fn = func():
		annex.travel(Grounds.HUT_DOOR + Vector3(2.5, 0, -2.0), -2.2)
		for k in kids:
			_call_back(k)
	while true:
		var f: Vector3 = g.filch.global_position
		var on_grounds := f.y < -200.0
		# Mitlaufen (Türen: wer zu weit weg ist, kommt mit durch)
		var idx := 0
		for k in kids:
			var n: Npc = k.npc
			if k.wander:
				idx += 1
				continue
			var back := Vector3(-sin(g.filch.yaw), 0, -cos(g.filch.yaw))
			var sidev := Vector3(cos(g.filch.yaw), 0, -sin(g.filch.yaw))
			var target: Vector3 = f + back * (1.8 + (idx / 2) * 1.1) + sidev * (0.7 if idx % 2 == 0 else -0.7)
			if absf(n.global_position.y - f.y) > 6.0:
				n.global_position = target
				n.path = []
			k.re -= g.get_process_delta_time()
			var dist := Vector2(n.global_position.x - target.x, n.global_position.z - target.z).length()
			if dist > 1.2 and k.re <= 0.0:
				k.re = 0.35
				n.go([target], 3.6 if dist > 4.0 else 1.8)
			idx += 1
		# Ausreißer (nur draußen)
		if on_grounds and wt.next < wanderers.size():
			wt.t += g.get_process_delta_time()
			if wt.t > 14.0:
				wt.t = 0.0
				var w: Array = wanderers[wt.next]
				wt.next += 1
				var k: Dictionary = kids[w[0]]
				k.wander = true
				var n: Npc = k.npc
				n.go([w[1]], 1.3)
				n.say_bubble(w[2], 3.0)
				g.audio.play("alert", -10.0, 1.3)
				k.mk = g.add_marker(func(): return n.global_position, 2.3)
				k.it = g.add_interact({ "pos": func(): return n.global_position, "r": 2.2, "label": "Zurückpfeifen!", "on_done": func(): _call_back(k) })
				ui.toast("Einer haut ab! Hinterher und [b]E[/b] drücken.", 2.5)
		# Ziel: alle beisammen an der Hütte
		if on_grounds and f.distance_to(Grounds.HUT_DOOR) < 7.0:
			var all_ok := true
			for k in kids:
				if k.wander or k.npc.global_position.distance_to(f) > 9.0:
					all_ok = false
			if all_ok:
				break
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	g.remove_marker(mk)
	var hag := npc("g_hagrid", Grounds.HUT_DOOR + Vector3(-0.4, -30, -1.4), 0.0)
	var dorthin := Grounds.HUT_DOOR + Vector3(-0.4, 0, -1.4)
	g.control_lock = true
	await g.grounds.aus_der_huette(hag, dorthin)
	hag.face_point(g.filch.global_position)
	await g.say([
		["hagrid", "N'Abend, Argus. Da sind sie ja. Alle vier, sehr gut."],
		["filch", "Alle vier. Einer wollte einem Mondkalb hinterher, einer zu Papi. Ich wünsche viel Vergnügen im Wald."],
		["hagrid", "Der Malfoy-Junge? Der ist böse und der bleibt auch böse!"],
		["hagrid", "Keine Sorge, ich pass auf sie auf. Fang, mein Hund, ist ja auch dabei."],
		["filch", "Ich bleib am Waldrand. Falls einer schreiend rausgerannt kommt. Ich hör's gern."],
	])
	await g.say([
		["filch", "Und wo wachsen diese Zwielichtpilze? Ich brauch drei Stück."],
		["hagrid", "Die verstecken sich, Argus. Unter umgestürzten Stämmen, zwischen Felsen – und einer wächst immer oben auf dem alten Felsturm, wo kein Reh hinkommt."],
		["filch", "Klettern. In meinem Alter. Großartig."],
	])
	# um die Hütte herum, nicht durch sie hindurch
	var Yg := Grounds.Y
	var route := [Vector3(-31.5, Yg, 29.0), Vector3(-32.7, Yg, 34.5), Vector3(-40.0, Yg, 40.0), Vector3(-50.0, Yg, 46.0),
		Grounds.FOREST_GATE + Vector3(4, 0, -3), Grounds.FOREST_GATE + Vector3(-6, 0, 2)]
	for k in kids:
		k.npc.go(route, 1.6)
	hag.go(route, 1.6)
	# Zwielichtpilze am Waldrand: versteckt (Stamm, Felsnische, Felsturm), keine Marker
	var spots := _mushroom_spots()
	var picked := { "n": 0 }
	for p in spots:
		var shroom := _mushroom()
		g.lnode(shroom)
		shroom.global_position = p
		g.add_interact({ "pos": p, "r": 1.2, "label": "Zwielichtpilz pflücken", "hold": 1.0, "anim": "tinker",
			"on_done": func():
				picked.n += 1
				shroom.queue_free()
				g.add_item("zwielichtpilz", 1)
				g.audio.play("pickup", -6.0, 1.2) })
	var obj := "Such [b]Zwielichtpilze[/b] am Waldrand (%d/3).\n[font_size=16]Unter Stämmen, zwischen Felsen, oben auf dem Felsturm. Sie leuchten schwach.[/font_size]"
	ui.set_objective(obj % 0)
	var last := 0
	while picked.n < 3:
		if picked.n != last:
			last = picked.n
			ui.set_objective(obj % picked.n)
		for k in kids:
			if is_instance_valid(k.npc) and k.npc.arrived():
				k.npc.queue_free()
		if is_instance_valid(hag) and hag.arrived():
			hag.queue_free()
		await g.get_tree().process_frame
	for k in kids:
		if is_instance_valid(k.npc):
			k.npc.queue_free()
	if is_instance_valid(hag):
		hag.queue_free()
	await g.say([
		["filch", "Drei Stück. Leuchten wie kleine Laternen. Ab in den Kessel damit."],
		["erzaehler", "Aus dem Wald dringt ein Schrei. Ein ziemlich hoher. Klingt nach einem Malfoy."],
		["filch", "Ahh. Weihnachten."],
	])

func _call_back(k: Dictionary) -> void:
	if not k.wander:
		return
	k.wander = false
	if k.it != null:
		g.remove_interact(k.it)
		k.it = null
	if k.mk != null:
		g.remove_marker(k.mk)
		k.mk = null
	var n: Npc = k.npc
	if is_instance_valid(n):
		n.say_bubble("Ja, ja, schon gut …", 2.0)
		n.global_position = g.filch.global_position + Vector3(-sin(g.filch.yaw), 0, -cos(g.filch.yaw)) * 2.0 if n.global_position.distance_to(g.filch.global_position) > 30.0 else n.global_position
	g.audio.play("whistle" if ResourceLoader.exists("res://audio/whistle.wav") else "alert", -8.0, 1.6)

# Baut die drei Fundorte und gibt die Pilzpositionen zurück
func _mushroom_spots() -> Array:
	var gr: Grounds = g.grounds
	var Yg := Grounds.Y
	# 1) umgestürzter Stamm, Pilz auf der wegabgewandten Seite
	var stamm: MeshInstance3D = gr.pr("Baumstamm_Liegend", Vector3(-56.0, Yg, 43.0), 0.12)
	for k in [-1.0, 1.0]:          # Schnittflächen mit Jahresringen
		var ho := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2.ONE * (0.885 if k < 0.0 else 0.805)
		var hm := StandardMaterial3D.new()
		hm.albedo_texture = load("res://textures/hirnholz.png")
		hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		hm.roughness = 0.9
		qm.material = hm
		ho.mesh = qm
		ho.position = Vector3(k * 2.722, 0.45, 0)
		ho.rotation.y = k * PI / 2
		stamm.add_child(ho)
	# Trefferfläche: runder Stamm (ohne Aststummel, daran bliebe man nur hängen)
	var sb := StaticBody3D.new()
	sb.collision_layer = 5
	var sc := CollisionShape3D.new()
	var zy := CylinderShape3D.new()
	zy.radius = 0.44
	zy.height = 5.4
	sc.shape = zy
	sc.rotation.z = PI / 2
	sc.position.y = 0.45
	sb.add_child(sc)
	stamm.add_child(sb)
	var a := Vector3(-56.6, Yg, 42.15)
	# 2) Felsnische: drei Brocken, Öffnung zum Wald hin
	for r in [[-59.6, 75.4, 1.4, 1.6], [-57.4, 73.4, 1.2, 1.3], [-59.9, 71.2, 1.1, 1.5]]:
		gr.form_koerper(gr.pr(["Felsblock_A", "Felsblock_B", "Felsblock_C"][int(r[1]) % 3], Vector3(r[0], Yg - 0.05, r[1]), r[0], { "size": Vector3(r[2] * 1.75, r[3] + 0.05, r[2] * 1.75) }))
	var b := Vector3(-59.5, Yg, 73.2)
	# 3) Felsturm: Blöcke wie eine Treppe, jeder 0,8 m höher, mit Lücken zum Springen
	var steps := [[-49.0, 56.0, 0.8, 1.8], [-50.6, 58.4, 1.6, 1.5], [-52.9, 59.6, 2.4, 1.5], [-55.2, 61.0, 3.2, 1.4], [-57.4, 63.0, 4.0, 2.0]]
	var letzter: MeshInstance3D
	for e in steps:
		letzter = gr.pr(["Felsblock_A", "Felsblock_B", "Felsblock_C"][int(e[2] * 1.25) % 3], Vector3(e[0], Yg - 0.1, e[1]), 0.0, { "size": Vector3(e[3] * 1.06, e[2] + 0.1, e[3] * 1.06) })
		gr.form_koerper(letzter)
	var c3 := Vector3(-57.6, Yg + 4.06, 63.2)
	var oben := Grounds.oben_auf(letzter, c3.x, c3.z)      # genau auf dem Stein, nicht darüber
	if not is_nan(oben):
		c3.y = oben - 0.02
	return [a, b, c3]

func _mushroom() -> Node3D:
	var n := Node3D.new()
	n.add_child(HdProps.make("Leuchtpilze", Vector3.ZERO))
	var l := OmniLight3D.new()
	l.light_color = Color(0.55, 0.45, 1.0)
	l.light_energy = 0.5
	l.omni_range = 2.2
	l.position = Vector3(0, 0.4, 0)
	n.add_child(l)
	return n

# ---------------------------------------------------------------- 4: Brauen
func step_brew(fresh: bool) -> void:
	var ui: GameUI = g.ui
	if fresh:
		g.control_lock = true
		await ui.fade(1.0, 0.01)
		_night()
		fresh_place(Vector3(-4.0, 0, 15.0), PI)
		g.control_lock = false
	ui.set_objective("Zurück ins [b]Büro[/b] – an den [b]Kessel[/b].")
	var mk = g.add_marker(Vector3(2.0, Y0 + 0.6, -65.9), 1.2)
	var done := { "v": false }
	ui.tip("Am Kessel [b]E[/b] → [b]Besänftigungstrank[/b] auswählen.", 6.0)
	annex.special_brew = { "name": "Besänftigungstrank", "needs": { "rezept": 1, "hornpulver": 1, "zwielichtpilz": 3 },
		"names": { "rezept": "Rezeptseite", "hornpulver": "Hornpulver", "zwielichtpilz": "Zwielichtpilze", "trank_schulrat": "Besänftigungstrank" },
		"brew": func():
			g.control_lock = true
			if g.filch.rig:
				g.filch.rig.tinker = true
			for k in 4:
				g.audio.play("clank" if k % 2 == 0 else "whoosh", -8.0, 0.7 + k * 0.1)
				await g.wait(0.8)
			if g.filch.rig:
				g.filch.rig.tinker = false
			g.control_lock = false
			done.v = true }
	g.skip_fn = func():
		annex.special_brew = {}
		done.v = true
	await g.wait_until(func(): return done.v)
	g.skip_fn = Callable()
	g.remove_marker(mk)
	for k in ["hornpulver", "zwielichtpilz"]:
		g.items.erase(k)
	g.add_item("trank_schulrat", 1)
	g.ruf.add_rescue(12, "Besänftigungstrank für den Schulrat gebraut")
	g.audio.play("whoosh", -4.0, 0.6)
	g.audio.play("success")
	await g.say([
		["erzaehler", "Der Kessel blubbert. Erst grün, dann rosa, dann ein sanftes, beruhigendes Hellblau. Es riecht nach Kamille und nasser Katze."],
		["norris", "Mrrrau?"],
		["filch", "Nein, meine Süße. Die nasse Katze bist nicht du. Das ist die Kamille."],
		["filch", "Eine Flasche. Zwei fehlen noch. Aber das Schuljahr ist lang, und ich kenne jeden Winkel dieses Schlosses."],
	])
	g.add_ansehen(4, "Erster Trank gebraut")
	g.control_lock = true
	await ui.fade(1.0, 1.5)
	ui.show_hud(false)
	g.write_save(3, STEPS.size() - 1)
	await ui.show_card("Ende von Kapitel 3", "Ein halbes Jahr später …",
		"Tränke für den Schulrat: 1 von 3\n\n[b]Ansehen:[/b] %d / 100   ·   [b]Sickel:[/b] %d" % [int(g.ansehen), g.sickel], 5.0)

# Snapes Regal: Rückwand, Seiten, vier Böden, dicht gefüllt mit Gläsern, Phiolen, Büchern
func _vorratsregal() -> void:
	annex.solid(-16.62, -16.05, 11.3, 14.2, 0.0, 2.2, null)
	var h: Material = annex.M.wood_dark
	annex.deco(Vector3(-16.08, 1.1, 12.75), Vector3(0.05, 2.2, 2.9), h)
	for z in [11.33, 12.75, 14.17]:
		annex.deco(Vector3(-16.34, 1.1, z), Vector3(0.52, 2.2, 0.06), h)
	annex.deco(Vector3(-16.35, 2.23, 12.75), Vector3(0.6, 0.07, 3.02), h)
	var cols := [Color(0.3, 0.48, 0.2), Color(0.5, 0.3, 0.14), Color(0.32, 0.34, 0.52), Color(0.55, 0.5, 0.36), Color(0.45, 0.1, 0.08), Color(0.12, 0.3, 0.3)]
	var glas := []
	for c in cols:
		glas.append(annex.st.col_mat(c, 0.3))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for b in 4:
		var y: float = [0.1, 0.62, 1.14, 1.66][b]
		annex.deco(Vector3(-16.34, y - 0.02, 12.75), Vector3(0.5, 0.04, 2.84), h)
		for fach in 2:
			var z := 11.5 + fach * 1.42
			while z < 12.62 + fach * 1.42:
				var w := rng.randf()
				if b == 0 and w < 0.4:
					annex.pr("Kessel", Vector3(-16.36, y, z + 0.1), rng.randf() * TAU, { "size": Vector3(0.36, 0.3, 0.36) })
					z += 0.44
				elif w < 0.12:
					annex.pr("Buecherstapel", Vector3(-16.34, y, z + 0.06), PI / 2 + rng.randf_range(-0.2, 0.2))
					z += 0.42
				else:
					var s := rng.randf_range(0.8, 1.15)
					annex.pr("Einmachglas", Vector3(-16.44 + rng.randf_range(-0.03, 0.03), y, z), PI + rng.randf_range(-0.4, 0.4), { "scale": s, "mat": { "Glasinhalt": glas[rng.randi() % 6] } })
					if rng.randf() < 0.6:
						annex.pr("Einmachglas", Vector3(-16.22, y, z + 0.05), PI, { "scale": s * 0.95, "mat": { "Glasinhalt": glas[rng.randi() % 6] } })
					z += 0.2 * s + 0.03

# Schnee, der der Kamera folgt (nur draußen: Hof + Ländereien)
# Liegt an dieser Stelle Schnee? (Hof, Ländereien, Dorfstraße – nicht in Räumen)
func im_schnee(p: Vector3) -> bool:
	var z: String = annex.zone_of(p)
	return z == "gelaende" or (z == "" and p.z > -19.5 and p.y > -1.0 and p.y < 3.0)

class SnowFall extends GPUParticles3D:
	var g
	var an
	func _ready() -> void:
		amount = 900
		lifetime = 5.0
		visibility_aabb = AABB(Vector3(-20, -12, -20), Vector3(40, 24, 40))
		var pm := ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pm.emission_box_extents = Vector3(16, 0.5, 16)
		pm.direction = Vector3(0.15, -1, 0)
		pm.spread = 12.0
		pm.gravity = Vector3(0, -1.0, 0)
		pm.initial_velocity_min = 0.8
		pm.initial_velocity_max = 1.6
		pm.turbulence_enabled = true
		pm.turbulence_noise_strength = 0.6
		process_material = pm
		var qm := QuadMesh.new()
		qm.size = Vector2(0.06, 0.06)
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.albedo_color = Color(1, 1, 1, 0.85)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		qm.material = mat
		draw_pass_1 = qm
	func _process(_dt: float) -> void:
		if g == null or g.filch == null:
			return
		var f: Vector3 = g.filch.global_position
		var z: String = an.zone_of(f)
		var out: bool = z == "gelaende" or (z == "" and f.z > -21.5)
		emitting = out
		visible = out or emitting
		global_position = f + Vector3(0, 9, 0)
