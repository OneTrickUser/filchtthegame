# Kapitel 6 – Jahr 3: Erlaubniszettel am Tor, die fette Dame auf der Flucht, der „Streuner“, Dementoren und eine Vollmondnacht
# mit der Peitschenden Weide. Filch hat bis zum Schluss nicht mitbekommen, worum es ging.
class_name Chapter6
extends Chapter5

const TEILE6 := ["Erlaubniszettel", "Die fette Dame", "Der Streuner", "Kalte Füße", "Vollmond", "Freies Spiel"]

func run(start := 0) -> void:
	_welt()
	tuer3.locked_msg = "Der dritte Stock bleibt zu. Aus Gewohnheit."
	g.ui.set_money(g.sickel, true)
	_dunkel = ColorRect.new()
	_dunkel.color = Color(0.01, 0.006, 0.004, 0.0)
	_dunkel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dunkel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.ui.full.add_child(_dunkel)
	g.ui.full.move_child(_dunkel, 0)
	g.level_root.tree_exiting.connect(func(): if is_instance_valid(_dunkel): _dunkel.queue_free())
	var steps := [step_zettel, step_dame, step_streuner, step_kalt, step_vollmond, step_frei]
	for i in range(start, steps.size()):
		g.write_save(6, i)
		await steps[i].call(i == start)
		g.ui.set_objective("")

# ================================================================ 0: Erlaubniszettel
# [Modell, Name, Klasse, Unterschrift, Besonderheit, darf, Antwort beim Durchlassen, Antwort beim Zurückschicken]
const ZETTEL := [
	["g_neville", "Neville Longbottom", 3, "Augusta Longbottom (Großmutter)", "„Er vergisst sowieso, wieder nach Hause zu kommen.“", true, "Danke, Mr. Filch! Äh. Wo geht’s nach Hogsmeade?", "Aber … Oma hat sogar mit Blut … nein, das ist Marmelade."],
	["g_ginny", "Ginny Weasley", 2, "Molly Weasley", "Bei „Klasse“ wurde aus der 2 eine 3 gemalt. Mit Glitzerstift.", false, "(Zu ihrer Freundin) Hat geklappt!", "Bei Fred und George hat das JEDES JAHR funktioniert!"],
	["g_draco", "Draco Malfoy", 3, "Lucius Malfoy", "An den Zettel sind 2 Sickel geheftet. „Für Ihre Umstände.“", true, "Mein Vater sagt, Trinkgeld hebt die Moral.", "Mein Vater wird DAVON erfahren!"],
	["s3", "Justin Fletscher", 3, "Meine Mutter", "Die Unterschrift ist mit Buntstift. Das i hat ein Herzchen.", false, "Hihi. Also: Danke, der Herr.", "Meine Mutter schreibt IMMER so!"],
	["g_hermine", "Hermine Granger", 3, "Dr. med. dent. Granger & Dr. med. dent. Granger", "Mit Durchschlag, Beglaubigung und Inhaltsverzeichnis.", true, "Anlage B können Sie behalten, Sir.", "Haben Sie Anlage B überhaupt GELESEN?!"],
	["fred", "George Weasley", 5, "Molly Weesly", "„Meine Söhne Fred und George dürfen ALLES.“", false, "Schönen Tag noch, Mr. Filch! Und viel Glück mit Ihrem Aktenschrank!", "Wir kommen auch so nach Hogsmeade. Schönen Gruß von der Hexe."],
	["g_ron", "Ron Weasley", 3, "Molly Weasley", "Fettfleck. Bissspuren. Der Zettel bewegt sich. Ach so. Eine Ratte.", true, "Krätze, lass den Zettel los! … Danke!", "Aber da steht’s doch! Unter der Ratte!"],
	["g_harry", "Harry Potter", 3, "—", "Keine Unterschrift. Er lächelt sehr höflich.", false, "Echt? … ECHT? Danke!", "Ist okay. War einen Versuch wert."]]

func step_zettel(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	ui.show_hud(false)
	await ui.fade(1.0, 0.01)
	_day()
	var T := Vector3(1.7, Grounds.Y, -25.0)
	fresh_place(T + Vector3(0.6, 0, 0), -PI / 2)
	g.control_lock = true
	await ui.show_card("Jahr 3 · Kapitel 6", "Der Hund, der gar keiner war", "Ein Massenmörder ist aus Askaban ausgebrochen. Und heute ist Hogsmeade-Ausflug.", 3.8)
	ui.fade(0.0, 1.0)
	ui.show_hud(true)
	var tisch := HdProps.make("Haustisch", T + Vector3(-0.35, 0, 1.25), 0.0)
	g.lnode(tisch)
	var brett := HdProps.make("Klemmbrett", T + Vector3(-0.35, 0.80, 1.2), 0.2)
	brett.rotation.x = -PI / 2 + 0.12
	g.lnode(brett)
	var mg := npc("g_mcgonagall", T + Vector3(1.6, 0, -1.6), -1.0)
	await g.say([
		["mcgonagall", "Dritte Klasse aufwärts. Mit Unterschrift eines Elternteils oder Vormunds. Keine Ausnahmen, Argus."],
		["filch", "Ausnahmen? ICH? Ich hab seit 1973 keine Ausnahme gemacht."],
		["mcgonagall", "Und niemand Verdächtiges. Sirius Black ist auf freiem Fuß."],
		["filch", "Kommt er mit Zettel oder ohne?"]])
	var falsch := 0
	var reihe: Array = []
	for i in ZETTEL.size():
		var n := npc(ZETTEL[i][0], Vector3(0.0, Grounds.Y, -27.5 - i * 1.15), 0.0, "student")
		n.look_target = null
		reihe.append(n)
	g.cine_begin()
	g.cine_shot(T + Vector3(1.7, 1.75, 1.3), T + Vector3(-1.9, 1.05, -0.9), 50.0)
	for i in ZETTEL.size():
		var z: Array = ZETTEL[i]
		var n: Npc = reihe[i]
		n.go([Vector3(0.1, Grounds.Y, T.z)], 1.7)
		for k in range(i + 1, reihe.size()):
			(reihe[k] as Npc).go([Vector3(0.0, Grounds.Y, -27.5 - (k - i - 1) * 1.15)], 1.0)
		await g.cine_wait(1.3)
		n.face_point(g.filch.global_position)
		var c := 0 if z[5] else 1
		if g.dev_mode == "":
			c = await g.choose("Zettel %d von %d" % [i + 1, ZETTEL.size()], ["Durchlassen", "Zurückschicken"], "[b]Name:[/b] %s\n[b]Klasse:[/b] %d\n[b]Unterschrift:[/b] %s\n[i]%s[/i]" % [z[1], z[2], z[3], z[4]])
		g.control_lock = true
		var durch: bool = c == 0
		g.audio.play("stempel", 0.0, 1.0 if durch else 0.8)
		if durch != bool(z[5]):
			falsch += 1
		g.bubble(n, z[6] if durch else z[7], 2.8, 1.95)
		if i == 2 and durch:
			g.add_sickel(2, "Beweismittel")
		n.go([Vector3(0.2, Grounds.Y, 0.0), Vector3(9.0, Grounds.Y, 10.0)] if durch else [Vector3(-1.6, Grounds.Y, T.z - 1.0), Vector3(-2.2, Grounds.Y, -37.0)], 1.9)
		await g.cine_wait(1.5)
	# Harry geht – und kommt wieder. Unsichtbar.
	g.cine_shot(T + Vector3(-3.4, 1.0, 2.6), T + Vector3(-0.4, 0.2, -1.4), 52.0)
	await g.cine_wait(0.6)
	var spuren: Array = []
	for i in 13:
		var m := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2(0.13, 0.30)
		m.mesh = pm
		m.material_override = Prints.material(Prints.shoe(), Color(0.05, 0.04, 0.03, 0.85))
		g.lnode(m)
		m.global_position = Vector3(-1.1 + (0.12 if i % 2 else -0.12), Grounds.Y + 0.04, -30.0 + i * 0.72)
		m.scale.x = 1.0 if i % 2 else -1.0
		spuren.append(m)
		g.audio.play("step%d" % (i % 4), -8.0)
		await g.cine_wait(0.2)
	await ui.say([["norris", "MRRAU! Mrrrr!"], ["filch", "Was denn, meine Süße? Da ist doch keiner."], ["norris", "MRAU."], ["filch", "Es zieht. Das ist alles. Es zieht … nach Hogsmeade."]])
	g.control_lock = true
	# Und da sitzt ein Hund
	var hund := Streuner.new()
	g.lnode(hund)
	hund.setup(g, Vector3(-9.5, Grounds.Y, -13.0), 2.4)
	hund.sitzt = true
	hund.schau = g.filch
	g.cine_shot(Vector3(-5.6, Grounds.Y + 1.0, -16.0), Vector3(-9.5, Grounds.Y + 0.7, -13.0), 38.0)
	g.audio.play("bellen", -4.0, 1.25)
	await g.cine_wait(1.8)
	await ui.say([["filch", "He! DU da! Hast DU einen Zettel?"], ["erzaehler", "Der Hund hat keinen Zettel."], ["filch", "Keine Marke, kein Halsband, kein Zettel. Ein STREUNER. Auf MEINEM Rasen."]])
	g.control_lock = true
	hund.punkte([Vector3(-20.0, Grounds.Y, -2.0), Vector3(-40.0, Grounds.Y, 10.0)], 6.5)
	await g.cine_wait(1.3)
	await ui.fade(1.0, 0.6)
	g.cine_end()
	for x in reihe + spuren + [hund, mg, tisch, brett]:
		if is_instance_valid(x):
			x.queue_free()
	if falsch == 0:
		g.add_ansehen(6.0, "Acht Zettel, null Fehler")
	else:
		g.add_ansehen(3.0 - falsch, "%d Zettel falsch beurteilt" % falsch)
	g.add_sickel(8, "Torwache")

# ================================================================ 1: Die fette Dame
const RAHMEN := Vector3(23.0, Y0 + 21.33, -9.98)      # Südgalerie, vor dem Gryffindor-Turm
const VERSTECKE := [
	[Vector3(-3.70, 1.95, -46.0), PI / 2, "im langen [b]Korridor[/b], zwischen lauter Ritterrüstungen", "Huuuh! Er war es! Mit dem MESSER! … Ist der Korridor sicher? NEIN! Hier zieht’s!"],
	[Vector3(-16.06, Y0 + 1.95, 3.1), -PI / 2, "im [b]Kerker[/b]. Da sucht sie keiner. Und da ist der Wein", "Nicht näher! Ich bin noch nicht frisiert! … Der Mann riecht ja nach HERING!"],
	[Vector3(0.9, Y0 + 1.95, -66.95), 0.0, "in [b]Filchs Büro[/b]. … Moment mal. In FILCHS BÜRO?!", ""]]

func _bild(p: Vector3, yaw: float, tex: String, gross := 1.0) -> MeshInstance3D:
	var b := HdProps.make("Portraet_0", p, yaw, { "scale": gross })
	g.lnode(b)
	b.set_meta("t", "")
	_bild_tex(b, tex)
	return b

func _bild_tex(b: MeshInstance3D, tex: String) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/bilder/%s.jpg" % tex)
	m.roughness = 0.55
	m.uv1_scale = Vector3(1.0 / 0.8, 1.0 / 1.1, 1.0)      # Bildfläche 0,8 × 1,1 m, UV in Metern um die Mitte
	m.uv1_offset = Vector3(0.5, 0.1 / 1.1, 0.0)
	m.texture_repeat = false
	for k in b.mesh.get_surface_count():
		if b.mesh.surface_get_material(k) == HdProps.material("Portraet0"):
			b.set_surface_override_material(k, m)

func step_dame(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_night()
	var bild := _bild(RAHMEN, 0.0, "dame_riss", 1.9)
	var heil: Node3D = g.freeroam.hs.bild if g.freeroam and g.freeroam.hs else null      # das heile Bild hängt sonst hier
	if heil:
		heil.visible = false
	fresh_place(Vector3(23.0, Y0 + 20.0, -6.9), PI)
	g.control_lock = true
	ui.show_hud(false)
	await ui.show_card("31. Oktober", "Immer an Halloween", "Jemand hat ein Gemälde zerfetzt. Und niemand hat vorher den Boden abgedeckt.", 3.2)
	ui.show_hud(true)
	var du := npc("g_dumbledore", Vector3(20.8, Y0 + 20.0, -7.9), PI - 0.6)
	var mc := npc("g_mcgonagall", Vector3(25.4, Y0 + 20.0, -7.9), PI + 0.6)
	var fetzen: Array = []
	await g.say([
		["filch", "Mein BODEN! Überall Leinwand! Wer macht denn so was?!"],
		["dumbledore", "Sirius Black, Argus. Er wollte in den Gryffindor-Turm. Die fette Dame hat ihn nicht hineingelassen."],
		["filch", "Und wo ist sie jetzt?"],
		["dumbledore", "Geflohen. Von Bild zu Bild. Finden Sie sie. Seien Sie … behutsam."],
		["filch", "Behutsam. Ich."], ["mcgonagall", "Vielleicht lassen Sie die Katze reden."]])
	var st := { "n": 0 }
	var P := [Vector3(22.0, Y0 + 20.03, -8.3), Vector3(24.1, Y0 + 20.03, -7.9), Vector3(24.8, Y0 + 20.03, -8.9)]
	for p: Vector3 in P:
		var n := HdProps.make("Papierknaeuel", p, p.x * 7.0, { "scale": 1.6 })
		g.lnode(n)
		var mk = g.add_marker(p, 0.9)
		var it: Dictionary = g.add_interact({ "pos": p, "r": 1.2, "who": "any", "label": "Leinwandfetzen aufheben", "sound": "paper", "on_done": func():
			st.n += 1
			n.queue_free()
			g.remove_marker(mk) })
		fetzen.append([n, mk, it])
	g.skip_fn = func(): st.n = 3
	while st.n < 3:
		ui.set_objective("Sammle die [b]Fetzen[/b] vor dem Rahmen auf: [b]%d/3[/b]" % st.n)
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	for e in fetzen:
		if is_instance_valid(e[0]) and not (e[0] as Node).is_queued_for_deletion():
			(e[0] as Node).queue_free()
			g.remove_marker(e[1])
			g.remove_interact(e[2])
	await g.say([["norris", "Mrrr? Mrau."], ["filch", "Du riechst Wein? Billigen? … Das ist sie."]])
	for i in VERSTECKE.size():
		var V: Array = VERSTECKE[i]
		var b := _bild(V[0], V[1], "dame", 1.0)
		var vorn: Vector3 = V[0] + Vector3(sin(V[1]), 0, cos(V[1])) * 1.4
		var kerze := OmniLight3D.new()          # ein Rest Kerzenlicht, damit man sie im Dunkeln findet
		kerze.light_color = Color(1.0, 0.72, 0.42)
		kerze.light_energy = 0.7
		kerze.omni_range = 3.2
		b.add_child(kerze)
		kerze.position = Vector3(0, 0.75, 0.7)
		var boden: float = Y0 if V[0].y < -10.0 else 0.0
		vorn.y = boden
		ui.set_objective("Such die [b]fette Dame[/b]. Die Porträts flüstern: Sie ist %s%s" % [V[2], "" if i == 2 else "."])
		var mk = g.add_marker(vorn, 2.4)
		var da := { "v": false, "t": 0.0 }
		var it: Dictionary = g.add_interact({ "pos": vorn, "r": 1.9, "who": "any", "label": "Die fette Dame ansprechen", "on_done": func(): da.v = true })
		g.skip_fn = func(): da.v = true
		while not da.v:
			da.t -= g.get_process_delta_time()
			if da.t <= 0.0 and g.active.global_position.distance_to(vorn) < 12.0 and g.state == "play":
				da.t = 3.2
				g.bubble(b, ["Huuuuh …", "*schluchz*", "Mein schönes Kleid …", "*schneuz*"].pick_random(), 2.0, -0.75)
			await g.get_tree().process_frame
		g.skip_fn = Callable()
		g.remove_interact(it)
		g.remove_marker(mk)
		ui.set_objective("")
		if i < 2:
			await g.say([["dame", V[3]], ["filch", "Gute Frau, jetzt warten Sie doch —"]])
			_bild_tex(b, "dame_leer")
			g.audio.play("whoosh", -4.0, 1.3)
			g.bubble(g.filch, ["Und weg ist sie.", "Schon wieder! Für die Figur ist die verdammt schnell."][i], 2.2, 2.1)
		else:
			await g.say([
				["filch", "Das ist MEIN Büro! Und das ist MEIN Bild!"],
				["dame", "Es ist das einzige Zimmer, in das freiwillig niemand kommt. Hier bin ich sicher."],
				["filch", "… Da ist was dran."],
				["dame", "Er heißt Sirius Black. Er hat GESCHRIEN. Und sehen Sie sich mein Kleid an!"],
				["filch", "Ich näh’s. Ich hab auch den Vorhang in der Bibliothek genäht."],
				["dame", "Den kenne ich. Der ist scheußlich."], ["filch", "Dann bleiben Sie halt hier und heulen."], ["dame", "…"], ["dame", "Haben Sie Wein?"], ["filch", "Essig."], ["dame", "Reicht."]])
		g.get_tree().create_timer(60.0).timeout.connect(func(): if is_instance_valid(b): b.queue_free())
	du.queue_free()
	mc.queue_free()
	g.add_ansehen(4.0, "Dame gefunden")
	g.add_sickel(8, "Finderlohn")
	w["dame"] = true
	if heil:
		bild.queue_free()
		heil.visible = true

# ================================================================ 2: Der Streuner
const KOEDER := [Vector3(1.4, 0.0, -50.0), Vector3(-1.6, 0.0, -41.0), Vector3(1.2, 0.0, -30.0)]

func step_streuner(fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_night()
	fresh_place(Vector3(0.4, 0.0, -57.0), 0.0)
	g.control_lock = true
	ui.show_hud(false)
	await ui.show_card("November", "Der Streuner", "Jede Nacht Pfotenabdrücke. Jede Nacht ein Napf leer. Und Mrs. Norris war es nicht.", 3.0)
	ui.show_hud(true)
	var loecher: Array = [_rohr(ROHR_A), _rohr(ROHR_B)]
	await g.say([
		["filch", "Der schwarze Köter ist IM SCHLOSS. Ohne Marke. Hunde kosten hier zwei Sickel Steuer."],
		["norris", "FAUCH."], ["filch", "Drei Würste von Hagrid. Ein Netz. Und ein Plan. Der Plan ist: Wurst, dann Netz."]])
	g.control_lock = false
	ui.tip("Wurst hinlegen, [b]weggehen[/b], warten. Wenn der Hund frisst: [b]anschleichen[/b] ([b]%s[/b]) und mit [b]%s[/b] das Netz werfen. Wer rennt, verscheucht ihn." % [taste("sneak"), taste("interact")], 11.0)
	for i in KOEDER.size():
		await _koeder(i, KOEDER[i])
	# Löcher zunageln
	await g.say([["filch", "Durch die LÖCHER kommt er rein! Das Schloss ist ja löchriger als mein Mantel!"], ["filch", "Bretter. Nägel. Fertig ist die Sicherheit."]])
	var n := { "v": 0 }
	var dran: Array = []
	for i in 2:
		var R_: Vector3 = [ROHR_A, ROHR_B][i]
		var vorn := R_ + Vector3(-1.0, 0, 0)
		var mk = g.add_marker(vorn, 2.0)
		var it: Dictionary = g.add_interact({ "pos": vorn, "r": 1.5, "who": "filch", "hold": 2.2, "sound": "clank", "anim": "tinker", "label": "Loch zunageln", "on_done": func():
			n.v += 1
			g.remove_marker(mk)
			g.audio.play("clank", 0.0, 1.2)
			var b := HdProps.make("Bretterverschlag", R_ + Vector3(0.05, 0, 0), -PI / 2)
			g.lnode(b)
			b.scale = Vector3(1.1, 1.05, 1.0)
			dran.append(b) })
		dran.append([mk, it])
	g.skip_fn = func(): n.v = 2
	while n.v < 2:
		ui.set_objective("Nagle die [b]Löcher[/b] im Korridor zu: [b]%d/2[/b]" % n.v)
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	for e in dran:
		if e is Array:
			g.remove_marker(e[0])
			g.remove_interact(e[1])
	ui.set_objective("")
	var h := Streuner.new()
	g.lnode(h)
	g.cine_begin()
	g.place_actor(g.filch, Vector3(1.6, 0, -34.0), PI / 2)
	g.place_actor(g.cat, Vector3(0.9, 0, -33.2), -PI / 2)
	h.setup(g, Vector3(-1.4, 0, -44.0), 0.0)
	h.punkte([Vector3(-1.6, 0, -34.0), Vector3(-1.4, 0, -22.0)], 2.2)
	g.cine_shot(Vector3(2.9, 1.7, -29.2), Vector3(-0.4, 0.8, -35.0), 52.0)
	await ui.say([["filch", "So. Alles dicht. Hier kommt kein Hund mehr rein."], ["norris", "Mrau."], ["filch", "Nein. KEIN Hund."], ["norris", "MRAU!"], ["filch", "Was stierst du denn so? Da ist doch —"]])
	g.control_lock = true
	await g.cine_wait(1.0)
	await ui.say([["erzaehler", "Als er sich umdreht, ist der Korridor leer. Bis auf eine halbe Wurst. Mit Dank zurück."]])
	g.control_lock = true
	await ui.fade(1.0, 0.7)
	g.cine_end()
	h.queue_free()
	for e in loecher:
		(e as Node).queue_free()
	g.add_ansehen(3.0, "Löcher zugenagelt")
	g.add_sickel(8, "Handwerkerlohn")

func _koeder(i: int, p: Vector3) -> void:
	var ui: GameUI = g.ui
	var lag := { "v": false }
	var mk = g.add_marker(p, 1.2)
	var it: Dictionary = g.add_interact({ "pos": p, "r": 1.3, "who": "filch", "hold": 0.6, "sound": "splat", "label": "Wurst hinlegen (%d/3)" % (i + 1), "on_done": func(): lag.v = true })
	ui.set_objective("Leg eine [b]Wurst[/b] in den Korridor: [b]%d/3[/b]" % (i + 1))
	g.skip_fn = func(): lag.v = true
	await g.wait_until(func(): return lag.v)
	g.remove_interact(it)
	g.remove_marker(mk)
	var wurst := HdProps.make("Wurst", p + Vector3(0, 0.02, 0), 0.7, { "scale": 1.5 })
	g.lnode(wurst)
	var h := Streuner.new()
	g.lnode(h)
	var her: Vector3 = ROHR_A if p.z < -42.0 else ROHR_B
	h.setup(g, her, -PI / 2)
	h.visible = false
	var fertig := { "v": false, "wurf": false }
	g.skip_fn = func(): fertig.wurf = true
	var phase := "wartet"
	var pt := 0.0
	var scheu := 0.0
	var wurf_it = null
	var fluchten := 0
	while not fertig.wurf:
		var dt: float = g.get_process_delta_time()
		if g.state == "play" and not g.control_lock:
			pt += dt
			var a: Actor = g.filch
			var dist: float = Vector2(a.global_position.x - p.x, a.global_position.z - p.z).length()
			var kd: float = Vector2(g.cat.global_position.x - p.x, g.cat.global_position.z - p.z).length()
			match phase:
				"wartet":
					ui.set_objective("Geh mindestens [b]6 Schritte[/b] weg und warte.\n[font_size=16]Abstand: %d m[/font_size]" % int(dist))
					if dist < 6.0:
						pt = 0.0
					elif pt > 1.6:
						phase = "kommt"
						h.visible = true
						h.lauf(p + (her - p).normalized() * 0.75, 2.4)
						g.audio.play("bellen", -14.0, 1.3)
				"kommt":
					ui.set_objective("Er kommt! [b]Still halten …[/b]")
					if h.pfad.is_empty():
						phase = "frisst"
						pt = 0.0
						scheu = 0.0
						h.frisst = true
						var q := p - h.global_position
						h.yaw = atan2(q.x, q.z)
						wurf_it = g.add_interact({ "pos": p, "r": 2.1, "who": "filch", "label": "NETZ!", "on_done": func(): fertig.wurf = true })
				"frisst":
					ui.set_objective("Er frisst! [b]Anschleichen[/b] und Netz werfen.\nMisstrauen  [color=#%s]%s[/color]" % ["c0392b" if scheu > 0.6 else "c98a1b", Chapter4.balken(scheu)])
			if phase == "kommt" or phase == "frisst":
				var laut := 0.0
				if a.speed > 0.3 and dist < 9.0:
					laut = 0.10 if a.sneaking else (0.75 if a.speed < 3.2 else 2.0)
					laut *= 1.4 - dist / 9.0
				if kd < 3.5 and g.cat.speed > 0.3 and g.active == g.cat:
					laut += 0.5
				scheu = clampf(scheu + (laut * g.sneak_mul() if laut > 0.0 else -0.12) * dt, 0.0, 1.0)
				if scheu >= 1.0 or (phase == "frisst" and pt > 26.0):
					fluchten += 1
					phase = "flieht"
					pt = 0.0
					if wurf_it != null:
						g.remove_interact(wurf_it)
						wurf_it = null
					h.bell()
					h.lauf(her, 7.0)
					ui.toast("Weg ist er. [b]Leiser![/b] Und nicht rennen." if fluchten < 3 else "Tipp: erst schleichen (%s), DANN losgehen. Oder von hinten." % taste("sneak"), 3.0)
			if phase == "flieht" and (h.pfad.is_empty() or pt > 6.0):
				h.visible = false
				phase = "wartet"
				pt = -1.0
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	if wurf_it != null:
		g.remove_interact(wurf_it)
	ui.set_objective("")
	# Das Netz trifft immer – nur nie den Hund
	var ziel: Vector3 = [p + Vector3(-1.2, 0, 0.4), g.cat.global_position, g.filch.global_position][i]
	var netz := HdProps.make("Fangnetz", g.filch.global_position + Vector3(0, 1.4, 0), 0.0)
	g.lnode(netz)
	netz.scale = Vector3.ONE * 0.3
	g.audio.play("whoosh", 0.0, 0.8)
	var tw := netz.create_tween()
	tw.tween_property(netz, "global_position", ziel + Vector3(0, 1.5 if i == 2 else 0.8, 0), 0.35)
	tw.parallel().tween_property(netz, "scale", Vector3.ONE * (0.75 if i > 0 else 1.0), 0.35)
	tw.tween_property(netz, "global_position", ziel + Vector3(0, [0.0, 0.25, 1.25][i], 0), 0.25)
	h.visible = true
	h.lauf(her, 6.5)
	h.bell()
	wurst.queue_free()
	await g.wait(0.8)
	await g.say([
		[["filch", "HAB ICH DICH! … Das ist der Boden. Ich hab den Boden gefangen."], ["norris", "Mrrr."]],
		[["norris", "FAAAUCH!"], ["filch", "Entschuldigung! ENTSCHULDIGUNG! Halt still, meine Süße, das ist nur ein Netz!"]],
		[["filch", "Wer hat das Licht ausge— ach so."], ["erzaehler", "Der Hund setzt sich. Der Hund legt den Kopf schief. Man könnte schwören: Der Hund lacht."]]][i])
	h.queue_free()
	g.get_tree().create_timer(1.0).timeout.connect(func(): if is_instance_valid(netz): netz.queue_free())

# ================================================================ 3: Kalte Füße (Dementoren)
const LAMPEN := [Vector2(1.2, -14.0), Vector2(12.6, 12.0), Vector2(15.8, 39.0), Vector2(9.6, 70.0), Vector2(2.2, 108.0)]

func step_kalt(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_night()
	if stein:
		norris_lebt()
	var Y := Grounds.Y
	fresh_place(Vector3(0.6, Y, -33.0), 0.0)
	g.control_lock = true
	ui.show_hud(false)
	await ui.show_card("Dezember", "Kalte Füße", "Das Ministerium hat Wachen geschickt. Seitdem gehen die Laternen aus. Und die gute Laune. Falls vorhanden.", 3.6)
	ui.show_hud(true)
	var lu := npc("g_lupin", Vector3(-0.9, Y, -31.0), PI)
	await g.say([
		["lupin", "Mr. Filch! Sie wollen da raus? Allein? Da draußen sind Dementoren."],
		["filch", "Da draußen sind AUSGEGANGENE LATERNEN."],
		["lupin", "Dementoren saugen jedes Glück aus Ihnen heraus. Denken Sie an etwas Schönes."],
		["filch", "…"], ["filch", "…"], ["filch", "Wie lang hab ich Zeit?"],
		["lupin", "Nehmen Sie Schokolade. Und bleiben Sie bei Ihrer Katze. Die schnurrt. Das hilft."]])
	lu.go([Vector3(-0.4, Y, -37.6)], 1.6)
	g.get_tree().create_timer(5.0).timeout.connect(func(): if is_instance_valid(lu): lu.queue_free())
	ui.tip("Es wird [b]kalt[/b], wenn sie nah sind. Wärme: [b]brennende Laternen[/b], [b]Mrs. Norris[/b] dicht bei dir (stehen bleiben – sie schnurrt) und [b]Schokolade[/b].", 11.0)
	var st := { "n": 0, "kalt": 0.0 }
	var an: Array = []
	var weg: Array = []
	var its: Array = []
	for i in LAMPEN.size():
		var p := Vector3(LAMPEN[i].x, Y, LAMPEN[i].y)
		var pf := HdProps.make("Laternenpfahl", p, i * 1.3)
		g.lnode(pf)
		weg.append(pf)
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.72, 0.4)
		l.omni_range = 11.0
		l.light_energy = 0.0
		g.lnode(l)
		l.global_position = p + Vector3(0, 2.7, 0)
		weg.append(l)
		var mk = g.add_marker(p, 3.6)
		var e := { "mk": mk, "it": null, "an": false }
		e.it = g.add_interact({ "pos": p, "r": 1.9, "who": "filch", "hold": 1.7, "sound": "clank", "label": "Laterne wieder anzünden", "on_done": func():
			st.n += 1
			e.an = true
			an.append(p)
			g.remove_marker(mk)
			g.audio.play("success", -6.0)
			l.create_tween().tween_property(l, "light_energy", 4.2, 0.6)
			g.bubble(g.filch, ["Na also. Geht doch.", "Wer hat hier eigentlich vorher angezündet? Ach ja. ICH.", "Zwei Sickel Lampenöl. Zahlt das Ministerium.", "Und weg mit euch, ihr Vorhänge!", "Fertig. Und keiner sagt danke."][st.n - 1], 2.4, 2.1) })
		its.append(e)
	for p2: Vector2 in [Vector2(6.0, 2.0), Vector2(16.4, 26.0), Vector2(12.0, 55.0), Vector2(4.4, 90.0)]:
		var p := Vector3(p2.x, Y, p2.y)
		var s := HdProps.make("Schokolade", p + Vector3(0, 0.03, 0), p2.x, { "scale": 1.7 })
		g.lnode(s)
		var ev := { "da": true }
		weg.append(s)
		its.append({ "mk": null, "an": false, "it": g.add_interact({ "pos": p, "r": 1.3, "who": "any", "label": "Schokolade essen", "extra": true, "sound": "pickup", "on_done": func():
			st.kalt = 0.0
			s.visible = false
			ev.da = false
			g.hp = minf(100.0, g.hp + 15.0)
			ui.set_hp(g.hp)
			g.bubble(g.filch, ["Zartbitter. Wie ich.", "Mhm. Vollmilch. Für Kinder. … Mhm.", "Ist da NUSS drin?!"].pick_random(), 2.2, 2.1) }) })
	var ds: Array = []
	for r in [[Vector3(20, Y, 6), Vector3(4, Y, 20), Vector3(24, Y, 30)], [Vector3(6, Y, 44), Vector3(24, Y, 50), Vector3(8, Y, 62)], [Vector3(14, Y, 78), Vector3(-6, Y, 84), Vector3(4, Y, 100)], [Vector3(-8, Y, 104), Vector3(8, Y, 116), Vector3(12, Y, 96)]]:
		var d := Dementor.new()
		g.lnode(d)
		d.setup(g, r, ds.size())
		d.lichter = func(): return an
		ds.append(d)
	g.skip_fn = func(): st.n = 5
	var ton := 0.0
	var schnurr := 0.0
	while st.n < 5:
		var dt: float = g.get_process_delta_time()
		if g.state == "play" and not g.control_lock:
			var f: Vector3 = g.filch.global_position
			var nah := 99.0
			for d: Dementor in ds:
				nah = minf(nah, d.abstand())
			var licht := an.any(func(p): return (p as Vector3).distance_to(f) < 6.0)
			var k := clampf(1.0 - (nah - 1.2) / 9.0, 0.0, 1.0)
			var rate := 0.015 + 0.17 * k * k
			var katze: bool = g.cat.global_position.distance_to(f) < 2.6
			if licht:
				rate = -0.22
			elif katze and g.filch.speed < 0.3 and g.active == g.filch:
				rate -= 0.17
				schnurr -= dt
				if schnurr <= 0.0:
					schnurr = 1.9
					g.audio.play("schnurren", -4.0)
					if randf() < 0.5:
						g.bubble(g.cat, "Prrrrrr", 1.5, 0.75)
			st.kalt = clampf(st.kalt + rate * dt, 0.0, 1.0)
			ton -= dt
			if k > 0.25 and ton <= 0.0:
				ton = randf_range(3.5, 5.5)
				g.audio.play("roecheln", -10.0 + 10.0 * k)
				if randf() < 0.6:
					g.bubble(g.filch, ["Plötzlich fällt mir meine Schulzeit ein.", "Brr. Wie im Sommer 1964.", "Ich werd nie wieder fröhlich. … Moment. War ich das mal?", "Kalt. Wie Mutters Kuss.", "Der Vorhang da guckt mich an."].pick_random(), 2.6, 2.1)
			_dunkel.color = Color(0.05, 0.08, 0.14, 0.55 * st.kalt * st.kalt)
			g.filch.speed_mul = lerpf(1.0, 0.72, st.kalt)
			if st.kalt >= 1.0:
				await _erfroren(ds)
				st.kalt = 0.0
		ui.set_objective("Zünde die [b]Laternen[/b] am Weg wieder an: [b]%d/5[/b]\nKälte  [color=#%s]%s[/color]" % [st.n, "2e6da4" if st.kalt < 0.65 else "c0392b", Chapter4.balken(st.kalt)])
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	ui.set_objective("")
	_dunkel.color = Color(0.01, 0.006, 0.004, 0.0)
	g.filch.speed_mul = 1.0
	for e in its:
		if not e.an:
			if e.mk != null:
				g.remove_marker(e.mk)
			g.remove_interact(e.it)
	# Der letzte versucht es trotzdem
	g.cine_begin()
	var F := Vector3(1.0, Y, 104.0)
	g.place_actor(g.filch, F, PI)
	g.place_actor(g.cat, F + Vector3(0.8, 0, 0.5), PI)
	var D: Dementor = ds[0]
	D.lichter = Callable()
	D.bahn = []
	D.global_position = F + Vector3(0, 0, -2.0)
	D.yaw = 0.0
	D.rotation.y = 0.0
	g.cine_shot(F + Vector3(3.0, 1.7, -0.6), F + Vector3(0, 1.75, -1.1), 48.0)
	g.audio.play("roecheln", 2.0)
	await ui.say([["erzaehler", "Der Dementor beugt sich vor. Er sucht nach der schönsten Erinnerung in Argus Filch."], ["erzaehler", "Er sucht."], ["erzaehler", "Er sucht immer noch."],
		["filch", "1959. Da gab’s mal Pudding."], ["erzaehler", "Der Dementor richtet sich auf. Er wirkt … niedergeschlagen."], ["filch", "Ja, ja. So geht’s mir jeden Tag. Hopp, ab mit dir. Und Füße abtreten!"]])
	g.control_lock = true
	var tw := D.create_tween()
	tw.tween_property(D, "global_position", F + Vector3(-7.0, 3.0, -16.0), 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await g.cine_wait(1.8)
	await ui.fade(1.0, 0.8)
	g.cine_end()
	for x in ds + weg:
		if is_instance_valid(x):
			(x as Node).queue_free()
	g.add_ansehen(4.0, "Es werde Licht")
	g.add_sickel(10, "Kältezulage")

func _erfroren(ds: Array) -> void:
	g.control_lock = true
	g.audio.play("roecheln", 2.0, 0.8)
	await g.ui.fade(1.0, 0.9)
	await g.ui.show_card("", "Umgekippt", "Mrs. Norris hat ihn am Mantel zurückgezogen. Den ganzen Weg. Rückwärts.", 2.4)
	var p := Vector3(0.6, Grounds.Y, -30.0)
	for l in range(LAMPEN.size() - 1, -1, -1):      # zurück zur letzten brennenden Laterne
		for d: Dementor in ds:
			for q: Vector3 in d.lichter.call():
				if absf(q.x - LAMPEN[l].x) < 0.1 and absf(q.z - LAMPEN[l].y) < 0.1:
					p = q + Vector3(-1.2, 0, -1.0)
			break
		if p.z > -29.0:
			break
	for d: Dementor in ds:
		d.satt = 9.0
	g.place_actor(g.filch, p, 0.0)
	g.place_actor(g.cat, p + Vector3(0.8, 0, -0.6), 0.0)
	g.set_camera_behind(g.filch)
	_dunkel.color.a = 0.0
	g.filch.speed_mul = 1.0
	g.ui.fade(0.0, 0.6)
	g.control_lock = false

# ================================================================ 4: Vollmond
func step_vollmond(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	var W_: Weide = g.grounds.weide
	var O := Weide.ORT
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_night()
	fresh_place(O + Vector3(-15.0, 0, -4.0), PI / 2)
	W_.zahm = true
	g.control_lock = true
	ui.show_hud(false)
	await ui.show_card("Juni", "Vollmond", "Professor Lupin hat sich krankgemeldet. Wie jeden Monat. Komisch.", 3.2)
	ui.show_hud(true)
	var h := Streuner.new()
	g.lnode(h)
	h.setup(g, O + Vector3(-6.0, 0, -9.0), -1.4)
	h.schau = g.filch
	await g.say([["filch", "DA! Der Streuner! Und diesmal hab ich KEINE Wurst!"], ["norris", "MRRRRR …"], ["filch", "Was heißt „nicht der“? Ist da noch einer?"]])
	g.cine_begin()
	var wolf := Werwolf.new()
	g.lnode(wolf)
	wolf.setup(g, O + Vector3(9.0, 0, -9.0), -PI / 2)
	g.audio.play("heulen", 2.0)
	g.cine_shot(O + Vector3(4.2, 1.2, -7.4), wolf.global_position + Vector3(0, 1.5, 0), 44.0)
	await g.cine_wait(2.6)
	h.punkte([O + Vector3(-20.0, 0, -20.0), O + Vector3(-40.0, 0, -30.0)], 6.5)
	await ui.say([["filch", "NOCH EINER! Und der ist ja noch HÄSSLICHER!"], ["filch", "Aus! SITZ! PLATZ! … Der hört nicht. Schlecht erzogen."]])
	g.cine_end()
	g.set_camera_behind(g.filch)
	ui.tip("Er ist zu stark. Aber der [b]Baum[/b] ist stärker: Lock ihn unter die [b]Peitschende Weide[/b]. Duckt er sich, springt er gleich – [b]zur Seite[/b]!", 11.0)
	W_.zahm = false
	W_.wut = 1.25
	W_.beute = wolf
	wolf.setze("jagt")
	g.control_lock = false
	g.skip_fn = func(): wolf.treffer = 3
	wolf.getroffen.connect(func(): if wolf.treffer < 3: g.bubble(g.filch, ["JA! Guter Baum!", "Noch einen! Der steht ja noch!"][clampi(wolf.treffer - 1, 0, 1)], 2.0, 2.1))
	while wolf.treffer < 3:
		ui.set_objective("Lock den [b]Köter[/b] unter die [b]Peitschende Weide[/b]: [b]%d/3[/b] Treffer" % wolf.treffer)
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	ui.set_objective("")
	W_.beute = null
	W_.zahm = true
	W_.wut = 1.0
	wolf.setze("weg")
	g.audio.play("success")
	g.cine_begin()
	g.cine_shot(wolf.global_position + Vector3(-4.0, 1.6, -3.0), wolf.global_position + Vector3(0, 1.0, 0), 48.0)
	g.audio.play("heulen", 0.0, 1.15)
	var fort: Vector3 = wolf.global_position + Vector3(-2.0, 0, 30.0)
	wolf.yaw = atan2(fort.x - wolf.global_position.x, fort.z - wolf.global_position.z)
	wolf.speed = 4.0
	var tw := wolf.create_tween()
	tw.tween_method(func(v: float): wolf.speed = v, 4.5, 4.5, 3.2)
	tw.parallel().tween_property(wolf, "global_position", fort, 3.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await g.cine_wait(2.6)
	# Etwas Großes fliegt über den Mond
	var vogel := HdProps.make("Thestral", O + Vector3(-34.0, 24.0, -46.0), PI / 2, { "scale": 1.3 })
	g.lnode(vogel)
	g.cine_shot(g.filch.global_position + Vector3(1.0, 1.0, 3.2), O + Vector3(-10.0, 21.0, -44.0), 40.0)
	var tv := vogel.create_tween()
	tv.tween_property(vogel, "global_position", O + Vector3(20.0, 28.0, -44.0), 5.0)
	await ui.say([["filch", "Ein Vogel. Ein sehr großer Vogel. Mit drei Leuten drauf."], ["norris", "Mrau?"], ["filch", "Ich hab nichts gesehen. DU hast nichts gesehen. Feierabend."]])
	g.control_lock = true
	await ui.fade(1.0, 0.9)
	g.cine_end()
	wolf.queue_free()
	h.queue_free()
	vogel.queue_free()
	W_.zahm = false
	await _karte_zurueck()

func _karte_zurueck() -> void:
	var ui: GameUI = g.ui
	_day()
	g.place_actor(g.filch, Vector3(0.35, Y0, -62.3), 0.0)
	g.place_actor(g.cat, Vector3(1.3, Y0, -61.8), 0.0)
	annex._update_zone()
	var lu := npc("g_lupin", Vector3(-0.3, Y0, -60.5), PI)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	g.cine_begin()
	g.cine_shot(Vector3(-2.6, Y0 + 1.7, -63.2), Vector3(0.1, Y0 + 1.35, -61.4), 52.0)
	ui.fade(0.0, 0.9)
	await ui.say([
		["lupin", "Ich reise ab, Mr. Filch. Ich wollte Ihnen nur etwas zurückgeben. Es stammt, glaube ich, aus Ihrer Schublade."],
		["filch", "Das ist ein leeres Pergament."], ["lupin", "Tippen Sie es ruhig mal an."], ["filch", "Womit denn. Mit dem FINGER?"]])
	g.control_lock = true
	g.audio.play("ink", 0.0)
	await ui.show_card("Auf dem Pergament erscheint:", "Die Herren Moony, Wurmschwanz, Tatze und Krone",
		"… möchten Mr. Filch mitteilen, dass sein Mopp mehr Freunde hat als er.\nMr. Tatze dankt außerdem für die Wurst. Sie war ausgezeichnet.", 6.0)
	await ui.say([["filch", "WELCHE WURST?! Woher weiß ein PAPIER von der —"], ["lupin", "Auf Wiedersehen, Mr. Filch."], ["filch", "Der hat übrigens Kratzer im Gesicht. Hat bestimmt auch der Streuner erwischt. Armer Kerl."], ["norris", "… Mrau."]])
	g.control_lock = true
	await ui.fade(1.0, 1.2)
	lu.queue_free()
	g.cine_end()
	ui.show_hud(false)
	g.control_lock = true
	w["jahr3"] = true
	g.add_ansehen(6.0, "Jahr 3 überstanden")
	g.add_sickel(20, "Gefahrenzulage (wieder rückwirkend)")
	g.story_done = true
	await Zeugnis.zeigen(g, 3)
	await ui.show_card("Ende von Jahr 3", "Filch – Sieben Jahre Hogwarts", "[b]Ansehen:[/b] %d / 100   ·   [b]Konfisziert:[/b] %d   ·   [b]Sickel:[/b] %d\n\n[font_size=20]Nächstes Jahr kommen Gäste. Zwei ganze Schulen. Und ein Drache oder vier.\nWer das wohl alles aufwischt?[/font_size]" % [int(g.ansehen), g.conf, g.sickel], 7.0)
	fresh_place(Vector3(0.4, Y0, -62.0), PI)
	g.control_lock = false
