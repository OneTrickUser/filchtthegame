# Kapitel 10 – Jahr 7: Filch bekommt endlich seine Ketten und schließt heimlich auf. Schüler nicht im Bett. Die Schlacht wird im
# Korridor mit Schmierseife geschlagen. Danach: fegen. Und ein Stück später fängt alles wieder von vorn an.
class_name Chapter10
extends Chapter9

const TEILE10 := ["Der Schlüssel", "Schüler nicht im Bett!", "Vorsicht, frisch gewischt", "Fegen", "Neunzehn Jahre später", "Freies Spiel"]

func run(start := 0) -> void:
	_welt()
	tuer3.locked_msg = "Der dritte Stock bleibt zu. Aus Gewohnheit."
	g.ui.set_money(g.sickel, true)
	var steps := [step_schluessel, step_bett, step_schlacht, step_fegen, step_epilog, step_frei]
	for i in range(start, steps.size()):
		g.write_save(10, i)
		g.ko_ort = null
		await steps[i].call(i == start)
		g.ui.set_objective("")

# ================================================================ 0: Der Schlüssel (Zellen heimlich öffnen)
const GANG_X := -21.0
const ZELLEN := [[-24.3, 1.75, "g_luna"], [-17.7, -3.75, "s3"], [-24.3, 12.75, "kid1"], [-17.7, 18.25, "g_neville"]]

func step_schluessel(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	ui.show_hud(false)
	await ui.fade(1.0, 0.01)
	_night()
	fresh_place(Vector3(GANG_X, Y0, -11.8), 0.0)
	g.control_lock = true
	await ui.show_card("Jahr 7 · Kapitel 10", "Was man sich wünscht", "Snape ist Schulleiter. Die Carrows machen den Unterricht. Und Filch darf zum ersten Mal wirklich Schüler anketten. Er hat vierundzwanzig Jahre darauf gewartet.", 5.4)
	var kinder: Array = []
	for z in ZELLEN:
		var n := npc(z[2], Vector3(z[0], Y0, z[1]), PI / 2 if z[0] < GANG_X else -PI / 2, "student")
		n.look_target = g.filch
		n.look_range = 7.0
		kinder.append(n)
	var gitter: Array = []
	for z in ZELLEN:            # Gitter vor der Tür: solange zu
		var gx := -23.0 if z[0] < GANG_X else -19.0
		var t := Node3D.new()
		g.lnode(t)
		t.global_position = Vector3(gx, Y0, z[1] + 0.7)
		t.rotation.y = PI
		t.add_child(HdProps.make("Gittertuer", Vector3.ZERO, 0.0))
		gitter.append(t)
	var carrow := npc("g_pettigrew", Vector3(GANG_X, Y0, 20.0), PI)
	carrow.look_target = null
	carrow.maskieren()
	ui.show_hud(true)
	ui.fade(0.0, 1.0)
	await g.say([["filch", "Da sind sie. Die Ketten. Geölt. Poliert. Und in jeder Zelle ein Schüler."], ["filch", "Genau so hab ich’s mir immer vorgestellt."], ["norris", "…"],
		["filch", "In meiner Vorstellung haben sie nicht geweint."], ["norris", "Mrau."], ["filch", "Ich weiß, meine Süße. Ich weiß. … Wo ist der Schlüssel?"]])
	g.control_lock = false
	ui.tip("Schließ die [b]Zellen[/b] auf, während [b]Carrow[/b] dir den Rücken zeigt. Aufschließen dauert – [b]loslassen[/b], wenn das Quietschen zu laut wird oder Carrow kommt. Steh ganz normal da, dann bist du nur der Hausmeister.", 11.0)
	var st := { "frei": 0, "laut": 0.0, "ab": false, "dran": -9.0 }
	var its: Array = []
	for i in ZELLEN.size():
		var z: Array = ZELLEN[i]
		var gx := -22.2 if z[0] < GANG_X else -19.8
		its.append(g.add_interact({ "pos": Vector3(gx, Y0, z[1]), "r": 1.35, "who": "filch", "hold": 3.0, "label": "Leise aufschließen", "on_progress": func(_k): st.dran = g.t, "on_done": func():
			st.frei += 1
			st.laut = 0.0
			g.remove_interact(its[i])
			g.audio.play("clank", -8.0, 1.5)
			var t: Node3D = gitter[i]
			t.create_tween().tween_property(t, "rotation:y", PI + (1.45 if gx < GANG_X else -1.45), 1.2).set_trans(Tween.TRANS_SINE)
			var n: Npc = kinder[i]
			n.look_target = null
			n.geist = true
			g.bubble(n, ["Mr. Filch …? Warum …?", "Danke. Ich sag’s keinem.", "Ich hab die Kette ganz gelassen, ehrlich!", "Sie sind gar nicht … Sie sind NETT?!"][i], 2.6, 1.95)
			g.bubble(g.filch, ["Welche Zelle? Ich seh keine Zelle.", "Füße abtreten beim Fliehen.", "Sag das noch mal und ich schließ wieder ZU.", "Südtür. Leise. Und SCHLURF nicht!"][i], 2.8, 2.1)
			g.get_tree().create_timer(1.6).timeout.connect(func(): if is_instance_valid(n): n.go([Vector3(GANG_X, Y0, z[1]), Vector3(GANG_X, Y0, -13.2)], 3.4))
			g.get_tree().create_timer(12.0).timeout.connect(func(): if is_instance_valid(n): n.visible = false) }))
	g.skip_fn = func(): st.ab = true
	var hin := 1
	var warte := 2.0
	g.ko_ort = Vector3(GANG_X, Y0, -11.8)
	var verdacht := 0.0
	var ZP := [Vector3(GANG_X, Y0, 20.5), Vector3(GANG_X, Y0, -8.5)]
	while st.frei < 4 and not st.ab:
		var dt: float = g.get_process_delta_time()
		if g.state == "play" and not g.control_lock:
			var f: Vector3 = g.filch.global_position
			var c := carrow.global_position
			var tut_was: bool = g.t - st.dran < 0.12
			if tut_was:
				st.laut = minf(1.0, st.laut + dt * 0.34)
				if randf() < dt * 5.0:
					g.audio.play("clank", -20.0 + 12.0 * st.laut, 2.2 + randf() * 0.4)
			else:
				st.laut = maxf(0.0, st.laut - dt * 0.6)
			var d := Vector2(f.x - c.x, f.z - c.z)
			var sieht := d.length() < 15.0 and absf(wrapf(atan2(d.x, d.y) - carrow.yaw, -PI, PI)) < 0.85
			if (tut_was and (sieht or d.length() < 3.0)) or st.laut > 0.96:
				verdacht += dt * (1.2 if sieht else 0.8) * g.entdeckt_mul()
			else:
				verdacht = maxf(0.0, verdacht - dt * 0.10)
			if carrow.arrived():
				warte -= dt
				if warte <= 0.0:
					hin = 1 - hin
					warte = randf_range(2.0, 3.6)
					carrow.go([ZP[hin]], 1.35)
			if verdacht >= 1.0:
				verdacht = 0.35
				st.laut = 0.0
				g.audio.play("alert")
				g.hurt(12.0)
				carrow.path = []
				carrow.face_point(f)
				warte = 2.5
				await g.say([["erzaehler", "„WAS machst du da, Squib?“"], ["filch", ["Ich … ÖLE. Die Schlösser. Ganz trocken, die Schlösser.", "Rostprüfung. Vorschrift 212.", "Ich guck, ob sie noch weinen. Sie weinen noch. Alles bestens."].pick_random()], ["erzaehler", "Es setzt einen Fluch. Einen kleinen. Zur Erinnerung."]])
				g.control_lock = false
			ui.set_objective("Schließ die Zellen auf: [b]%d/4[/b]\nQuietschen  [color=#%s]%s[/color]\nVerdacht  [color=#%s]%s[/color]" % [st.frei, "c0392b" if st.laut > 0.7 else "c98a1b", Chapter4.balken(st.laut), "c0392b" if verdacht > 0.6 else "c98a1b", Chapter4.balken(verdacht)])
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	for x in its:
		g.remove_interact(x)
	ui.set_objective("")
	await g.wait(1.5)
	await g.say([["erzaehler", "Am nächsten Morgen fehlen vier Gefangene und ein Schlüssel. Filch meldet beides ordnungsgemäß. Auf Formular 12-C. Das hat er selbst erfunden."], ["filch", "Fluchtweg: unbekannt. Täter: unbekannt. Zustand der Ketten: AUSGEZEICHNET."]])
	g.control_lock = true
	await ui.fade(1.0, 0.8)
	for x in kinder + gitter + [carrow]:
		x.queue_free()
	g.add_ansehen(5.0, "Schlüssel „verloren“")

# ================================================================ 1: Schüler nicht im Bett!
func step_bett(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_night()
	fresh_place(Vector3(0.0, 0, -22.6), PI)
	g.control_lock = true
	ui.show_hud(false)
	await ui.show_card("2. Mai, kurz vor Mitternacht", "Schüler nicht im Bett!", "ALLE. Alle Schüler. Gleichzeitig. Filchs größter Fall.", 3.6)
	var menge: Array = []
	for i in 10:
		var n := npc("s%d" % (i % 8), Vector3(-2.2 + (i % 4) * 1.4, 0, -44.0 - (i / 4) * 1.6), 0.0, "student")
		n.look_target = null
		menge.append(n)
	var mc := npc("g_mcgonagall", Vector3(-0.6, 0, -39.6), 0.0)
	ui.show_hud(true)
	ui.fade(0.0, 0.4)
	g.control_lock = false
	g.skip_fn = func(): g.place_actor(g.filch, Vector3(0, 0, -37.4), PI)
	ui.tip("[b]RENN[/b] zu Professor McGonagall! Das muss gemeldet werden!", 5.0)
	var mk = g.add_marker(Vector3(-0.4, 0, -38.0), 2.6)
	var ruf := 0.0
	while g.filch.global_position.distance_to(Vector3(-0.4, 0, -38.0)) > 2.0:
		ruf -= g.get_process_delta_time()
		if ruf <= 0.0 and g.state == "play":
			ruf = 1.6
			g.bubble(g.filch, ["SCHÜLER NICHT IM BETT!", "SCHÜLER AUF DEM KORRIDOR!", "ALLE! ES SIND ALLE!", "ICH BRAUCHE MEHR FORMULARE!"].pick_random(), 1.4, 2.1)
		ui.set_objective("[b]MELDUNG MACHEN![/b]")
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	g.remove_marker(mk)
	ui.set_objective("")
	g.cine_begin()
	g.place_actor(g.filch, Vector3(-0.3, 0, -37.6), PI)
	g.cine_shot(Vector3(2.4, 1.6, -36.4), Vector3(-0.6, 1.45, -39.4), 46.0)
	await ui.say([["filch", "SCHÜLER NICHT IM BETT! SCHÜLER AUF DEM KORRIDOR!"], ["mcgonagall", "Das SOLLEN sie, Sie Hornochse!"], ["filch", "… Oh."], ["filch", "Verzeihung, Professor."],
		["mcgonagall", "Wenn Sie etwas Nützliches tun wollen: Holen Sie PEEVES."], ["filch", "Fünfundzwanzig Jahre sag ich, Peeves muss WEG. Und jetzt soll ich ihn HOLEN?!"], ["mcgonagall", "Und Argus? … Rücken Sie von der Wand weg."]])
	g.control_lock = true
	# Piertotum Locomotor: die Rüstungen steigen herab
	var ruest: Array = []
	for i in 8:
		var a := Armor.make()
		g.lnode(a)
		a.global_position = Vector3(-3.0 if i % 2 == 0 else 3.0, 0, -52.0 + (i / 2) * 3.2)
		a.rotation.y = PI / 2 if i % 2 == 0 else -PI / 2
		ruest.append(a)
	mc.face(0.0)
	g.cine_shot(Vector3(-0.3, 1.2, -30.6), Vector3(0, 1.5, -44.0), 60.0)
	await g.cine_wait(0.8)
	await ui.say([["mcgonagall", "PIERTOTUM LOCOMOTOR!"]])
	g.control_lock = true
	g.audio.play("clank", 4.0, 0.4)
	g.cam_shake = 0.8
	for a: Node3D in ruest:
		var tw := a.create_tween()
		tw.tween_property(a, "rotation:y", 0.0, 0.5)
	await g.cine_wait(0.7)
	var t := 0.0
	var schritt := 0
	while t < 5.2 and not g.cine_skip:         # im Gleichschritt hinaus
		var dt: float = g.get_process_delta_time()
		t += dt
		for i in ruest.size():
			var a: Node3D = ruest[i]
			a.global_position.z += dt * 2.1
			a.global_position.y = 0.07 * absf(sin(t * TAU * 0.9))
			a.rotation.z = 0.05 * sin(t * TAU * 0.9)
			a.rotation.x = 0.03 * cos(t * TAU * 1.8)
		if int(t * 1.8) != schritt:
			schritt = int(t * 1.8)
			g.audio.play("clank", 0.0, 0.5 + 0.1 * (schritt % 2))
			g.cam_shake = maxf(g.cam_shake, 0.18)
		await g.get_tree().process_frame
	await ui.say([["mcgonagall", "Den Spruch wollte ich schon IMMER mal sagen."], ["filch", "Ich hab die POLIERT. Letzten Dienstag. ALLE."]])
	g.control_lock = true
	await ui.fade(1.0, 0.5)
	for x in ruest + menge + [mc]:
		x.queue_free()
	g.cine_end()
	# Peeves holen
	fresh_place(Vector3(0.6, 0, -15.5), 0.0)
	var pv := Peeves.new()
	g.lnode(pv)
	pv.global_position = Vector3(8.0, 2.6, 6.0)
	ui.fade(0.0, 0.5)
	g.control_lock = false
	ui.tip("Peeves hört nicht auf dich. Hat er noch nie. Er verfolgt dich nur, wenn du ihn [b]ärgerst[/b]: Stell dich unter ihn und [b]beleidige[/b] ihn. Drei Mal.", 9.0)
	var spr := [["Du KLOGEIST! Du … du KLEINER!", "KLEINER?! Uuuuh, das sagt der MANN MIT DER KATZE!"], ["Die Weasleys waren BESSER als du!", "… Nimm das ZURÜCK, Filchi!"], ["Die da draußen haben gesagt, du bist HARMLOS.", "WER hat das gesagt?! WO?!"]]
	var st := { "n": 0 }
	g.skip_fn = func(): st.n = 3
	var orte := [Vector3(8.0, 2.6, 6.0), Vector3(-6.0, 2.8, 12.0), Vector3(14.0, 2.5, -10.0), Vector3(2.0, 2.4, -14.0)]
	var it: Dictionary = g.add_interact({ "pos": func(): return Vector3(pv.global_position.x, 0, pv.global_position.z), "r": 2.4, "who": "filch", "immer": true, "label": "Peeves beleidigen", "cond": func(): return pv.global_position.distance_to(orte[st.n]) < 1.2, "on_done": func():
		g.bubble(g.filch, spr[st.n][0], 2.2, 2.1)
		var k: int = st.n
		st.n += 1
		g.get_tree().create_timer(1.1).timeout.connect(func(): if is_instance_valid(pv): g.bubble(pv, spr[k][1], 2.6, 1.7)) })
	while st.n < 3:
		var dt: float = g.get_process_delta_time()
		if g.state == "play":
			pv.global_position = pv.global_position.move_toward(orte[st.n], dt * 5.0)
			ui.set_objective("Ärgere [b]Peeves[/b]: [b]%d/3[/b]" % st.n)
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	g.remove_interact(it)
	ui.set_objective("")
	await g.wait(2.4)
	await g.say([["peeves", "Niemand nennt Peeves HARMLOS! Alraunen! Ich nehm ALRAUNEN!"], ["filch", "Peeves."], ["peeves", "WAS?"], ["filch", "… Ziel auf die Köpfe."], ["erzaehler", "Es ist das Netteste, was er je zu ihm gesagt hat."]])
	g.control_lock = true
	await ui.fade(1.0, 0.6)
	pv.queue_free()
	g.add_ansehen(4.0, "Peeves geholt (freiwillig!)")

# ================================================================ 2: Die Schlacht – Schmierseife
const SEIFE_MAX := 4

func step_schlacht(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_night()
	fresh_place(Vector3(0.0, 0, -47.0), 0.0)
	g.control_lock = true
	ui.show_hud(false)
	await ui.show_card("Die Schlacht um Hogwarts", "Vorsicht, frisch gewischt", "Hinter Filch: die Tür zum Krankenflügel. Vor Filch: der lange Korridor. In Filchs Hand: der Mopp.", 4.4)
	var trueb := OmniLight3D.new()
	trueb.light_color = Color(0.4, 1.0, 0.5)
	trueb.light_energy = 1.2
	trueb.omni_range = 14.0
	g.lnode(trueb)
	trueb.global_position = Vector3(0, 3.5, -22.0)
	ui.show_hud(true)
	ui.fade(0.0, 0.6)
	await g.say([["filch", "Die haben Zauberstäbe. Riesen. Spinnen."], ["filch", "Und ich hab … SCHMIERSEIFE."], ["norris", "MRAU!"], ["filch", "Fünfundzwanzig Jahre lang hab ich „Vorsicht, frisch gewischt“ aufgestellt. HEUTE NICHT."]])
	g.control_lock = false
	ui.tip("Wisch [b]Seifenpfützen[/b] ([b]%s[/b], höchstens %d). Wer hineinläuft, liegt. Wer durchkommt, kriegt den [b]Mopp[/b]: nah heran und zuschlagen. Drei dürfen durch, dann ist Schluss." % [taste("interact"), SEIFE_MAX], 10.0)
	var st := { "weg": 0, "durch": 0, "ab": false }
	const ZIEL := 16
	g.ko_ort = Vector3(0.0, 0, -52.0)
	var pf: Array = []
	var feinde: Array = []
	g.skip_fn = func(): st.ab = true
	var pm := Prints.material(Prints.puddle(), Color(0.75, 0.86, 0.95, 0.75))
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	pm.roughness = 0.04
	pm.metallic_specular = 1.0
	var nah := func():
		for e in feinde:
			if e.st == "lauf" and is_instance_valid(e.n) and e.n.global_position.distance_to(g.filch.global_position) < 2.1:
				return e
		return null
	var it: Dictionary = g.add_interact({ "pos": func(): return g.filch.global_position, "r": 3.0, "who": "filch", "immer": true, "extra": true, "label": func(): return "ZACK! Mit dem Mopp!" if nah.call() != null else "Seife wischen (%d übrig)" % (SEIFE_MAX - pf.size()),
		"cond": func(): return nah.call() != null or (pf.size() < SEIFE_MAX and g.filch.global_position.z < -22.5), "on_done": func():
		var e = nah.call()
		if e != null:
			_umfallen(e, st, 1.5)
			g.audio.play("clank", 0.0, 0.8)
			g.bubble(g.filch, ["NICHT! IN MEINEM! KORRIDOR!", "Das ist für die TREPPE!", "Schuhe AUSZIEHEN!", "SCHLÄFER statt SCHLÄGER! … Egal! ZACK!"].pick_random(), 1.5, 2.1)
			return
		var v := Vector3(sin(g.filch.yaw), 0, cos(g.filch.yaw)) * 0.9
		var p: Vector3 = g.filch.global_position + v
		p.x = clampf(p.x, -2.6, 2.6)
		var m := MeshInstance3D.new()
		var pl := PlaneMesh.new()
		pl.size = Vector2(2.6, 2.0)
		m.mesh = pl
		m.material_override = pm
		g.lnode(m)
		m.global_position = Vector3(p.x, 0.035, p.z)
		m.rotation.y = randf() * TAU
		m.scale = Vector3.ONE * 0.2
		m.create_tween().tween_property(m, "scale", Vector3.ONE, 0.35)
		pf.append({ "n": m, "k": 2 })
		g.audio.play("splat", -8.0, 1.4)
		if g.filch.rig:
			g.filch.rig.mopping = true
			g.get_tree().create_timer(0.6).timeout.connect(func(): if g.filch.rig: g.filch.rig.mopping = false) })
	var naechst := 5.0
	var kommen := 0
	while st.weg < ZIEL and not st.ab:
		var dt: float = g.get_process_delta_time()
		if g.state == "play" and not g.control_lock:
			naechst -= dt
			if naechst <= 0.0 and feinde.filter(func(e): return e.st != "tot").size() < 5:
				kommen += 1
				naechst = maxf(1.7, 4.6 - kommen * 0.2)
				var n := npc(["g_lucius_malfoy", "g_snape", "g_bellatrix", "g_pettigrew"][kommen % 4], Vector3(randf_range(-2.2, 2.2), 0, -20.2), PI)
				n.geist = true
				n.look_target = null
				if kommen % 4 != 2:
					n.maskieren()
				n.go([Vector3(randf_range(-2.0, 2.0), 0, -34.0), Vector3(randf_range(-1.5, 1.5), 0, -46.0), Vector3(0, 0, -56.0)], 2.1 + minf(1.4, kommen * 0.08))
				feinde.append({ "n": n, "st": "lauf", "t": 0.0, "spd": 2.1 + minf(1.4, kommen * 0.08) })
			for i in range(feinde.size() - 1, -1, -1):
				if not is_instance_valid(feinde[i].n):
					feinde.remove_at(i)
					continue
				var e: Dictionary = feinde[i]
				var n: Npc = e.n
				if e.st == "lauf":
					for q in pf:
						if Vector2(n.global_position.x - q.n.global_position.x, n.global_position.z - q.n.global_position.z).length() < 1.05:
							q.k -= 1
							_umfallen(e, st, 2.6)
							g.audio.play("whoosh", -4.0, 1.6)
							g.audio.play("splat", 0.0, 0.7)
							break
					e.t += dt
					if n.global_position.distance_to(g.filch.global_position) < 1.0 and e.t > 1.2:
						e.t = 0.0
						g.hurt(7.0, "Aua! Das war mein MOPPARM!")
					if n.global_position.z < -55.0:
						e.st = "tot"
						st.durch += 1
						n.queue_free()
						feinde.remove_at(i)
						g.audio.play("alert")
						ui.toast("[b]Einer ist durch![/b] (%d/3)" % st.durch, 1.8)
			for i in range(pf.size() - 1, -1, -1):
				if pf[i].k <= 0:
					pf[i].n.queue_free()
					pf.remove_at(i)
			if st.durch >= 3:
				g.control_lock = true
				await g.say([["mcgonagall", "Zurück, Argus! Neu aufstellen!"], ["filch", "Mehr SEIFE! Ich brauch mehr SEIFE!"]])
				g.control_lock = true
				await ui.fade(1.0, 0.4)
				for e in feinde:
					if is_instance_valid(e.n):
						e.n.queue_free()
				feinde.clear()
				st.durch = 0
				st.weg = maxi(0, st.weg - 3)
				naechst = 6.0
				g.hp = maxf(g.hp, 60.0)
				g.place_actor(g.filch, Vector3(0.0, 0, -47.0), 0.0)
				ui.fade(0.0, 0.5)
				g.control_lock = false
			ui.set_objective("Halt den [b]Korridor[/b]: [b]%d/%d[/b]\n[font_size=16]Durchgekommen: %d/3 · Pfützen: %d/%d[/font_size]" % [st.weg, ZIEL, st.durch, pf.size(), SEIFE_MAX])
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	g.remove_interact(it)
	ui.set_objective("")
	await g.wait(1.0)
	await g.say([["erzaehler", "Sechzehn Todesser liegen in einem Korridor, der nach Zitrone riecht."], ["filch", "Und WEHE, es steht einer auf, bevor’s TROCKEN ist."], ["erzaehler", "Dann ist es plötzlich still. Draußen wird es hell."]])
	g.control_lock = true
	await ui.fade(1.0, 1.6)
	for e in feinde:
		if is_instance_valid(e.n):
			e.n.queue_free()
	for q in pf:
		q.n.queue_free()
	trueb.queue_free()
	g.add_ansehen(10.0, "Den Korridor gehalten")

func _umfallen(e: Dictionary, st: Dictionary, weit: float) -> void:
	e.st = "tot"
	st.weg += 1
	var n: Npc = e.n
	n.path = []
	n.manual = true
	n.set_solid(false)
	var v := Vector3(sin(n.yaw), 0, cos(n.yaw)) * weit
	var ziel := n.global_position + v
	ziel.x = clampf(ziel.x, -3.0, 3.0)
	var tw := n.create_tween()
	tw.tween_property(n, "global_position", ziel, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(n, "rotation:x", -PI / 2, 0.45).set_trans(Tween.TRANS_BACK)
	tw.parallel().tween_property(n, "global_position:y", 0.24, 0.45)
	tw.tween_interval(5.0)
	tw.tween_callback(n.queue_free)
	g.bubble(n, ["Wer hat hier GEWISCHT?!", "AAAH! Mein STEISS!", "Seife?! SEIFE?!", "Ich hab noch … AUTSCH!"].pick_random(), 1.8, 1.2)

# ================================================================ 3: Fegen
func step_fegen(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_day()
	fresh_place(Vector3(0.0, 0, -16.0), 0.0)
	g.control_lock = true
	ui.show_hud(false)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var haufen: Array = []
	var plaetze := [Vector3(-2.5, 0, -10.0), Vector3(4.0, 0, -8.5), Vector3(11.5, 0, -9.5), Vector3(16.0, 0, -2.0), Vector3(-5.0, 0, 3.0), Vector3(0.0, 0, 9.0), Vector3(8.0, 0, 16.0), Vector3(-4.0, 0, 15.0)]
	for p in plaetze:
		var h := Node3D.new()
		g.lnode(h)
		h.global_position = p
		h.add_child(HdProps.make("Schutthaufen", Vector3.ZERO, rng.randf() * TAU, { "scale": rng.randf_range(0.7, 0.95) }))
		for k in 3:
			var s := HdProps.make(["Felsblock_A", "Felsblock_B", "Felsblock_C"][k], Vector3(rng.randf_range(-1.2, 1.2), 0, rng.randf_range(-1.2, 1.2)), rng.randf() * TAU, { "scale": rng.randf_range(0.16, 0.34) })
			h.add_child(s)
		haufen.append(h)
	var leute: Array = []
	for e in [["g_neville", Vector3(5.2, 0, -3.2), 2.6], ["g_luna", Vector3(6.4, 0, -3.4), -2.8], ["g_ginny", Vector3(12.0, 0, 15.6), 0.4], ["g_mcgonagall", Vector3(-6.5, 0, -8.0), 1.2], ["g_hagrid", Vector3(15.0, 0, 9.4), -1.2], ["g_draco", Vector3(-7.6, 0, 10.6), 1.7], ["g_lucius_malfoy", Vector3(-8.4, 0, 11.6), 1.5]]:
		var n := npc(e[0], e[1], e[2], "adult" if e[0] in ["g_mcgonagall", "g_hagrid", "g_lucius_malfoy"] else "student")
		n.look_target = null
		leute.append(n)
	await ui.show_card("3. Mai, frühmorgens", "Fegen", "", 2.8)
	ui.show_hud(true)
	ui.fade(0.0, 1.8)
	await g.say([["filch", "Schau dir das an, meine Süße. Schau dir das AN."], ["norris", "Mrr."], ["filch", "Einer muss ja anfangen."]])
	g.control_lock = false
	var st := { "ab": false }
	g.skip_fn = func(): st.ab = true
	var worte := { 1: ["g_neville", "Soll ich helfen, Mr. Filch?"], 2: ["g_luna", "Der Staub glitzert. Das ist gut."], 4: ["g_draco", "… Haben Sie noch einen Besen?"], 6: ["g_mcgonagall", "Das kann ich mit einem Schwenk erledigen, Argus. … Nein. Machen Sie nur."] }
	for i in haufen.size():
		if st.ab:
			break
		var h: Node3D = haufen[i]
		var p: Vector3 = plaetze[i]
		var da := { "v": false }
		var mk = g.add_marker(p, 2.2)
		var it: Dictionary = g.add_interact({ "pos": p, "r": 2.1, "who": "filch", "hold": 1.6, "label": "Fegen", "on_progress": func(k: float): h.scale = Vector3.ONE * maxf(0.05, 1.0 - 0.8 * k), "on_done": func(): da.v = true })
		while not da.v and not st.ab:
			ui.set_objective("Fegen. [b]%d/%d[/b]" % [i, haufen.size()])
			await g.get_tree().process_frame
		g.remove_interact(it)
		g.remove_marker(mk)
		h.visible = false
		if worte.has(i):
			for n: Npc in leute:
				if n.scene_file.contains(worte[i][0]):
					n.face_point(g.filch.global_position)
					g.bubble(n, worte[i][1], 3.6, 1.95)
			if i == 4:
				g.bubble(g.filch, "In der Kammer. Den linken. Und NICHT schlurfen.", 3.6, 2.1)
	g.skip_fn = Callable()
	ui.set_objective("")
	g.control_lock = true
	await ui.fade(1.0, 0.8)
	g.cine_begin()
	g.cat_pinned = true
	(haufen[5] as Node3D).visible = false      # hier stehen gleich Filch und Harry
	g.place_actor(g.filch, Vector3(-0.6, 0, 9.0), 0.25)
	g.place_actor(g.cat, Vector3(0.5, 0, 8.8), 0.1)
	var ha := npc("g_harry", Vector3(0.2, 0, 17.5), PI, "student")
	ha.look_target = null
	ha.go([Vector3(0.0, 0, 11.0)], 1.7)
	g.cine_shot(Vector3(-3.3, 1.55, 8.4), Vector3(-0.1, 1.2, 10.4), 48.0)
	ui.fade(0.0, 1.0)
	await g.cine_wait(3.8)
	await ui.say([["harry", "Mr. Filch?"], ["filch", "Schuhe."], ["harry", "Was?"], ["filch", "Deine SCHUHE, Potter. Seit sieben Jahren."], ["erzaehler", "Harry Potter sieht nach unten. Dann tritt er sich auf der Matte, die da noch liegt, zwischen all den Steinen, ganz langsam die Füße ab. Beide."],
		["harry", "Besser?"], ["filch", "… Ja."], ["filch", "Ja. Besser."]])
	g.control_lock = true
	await ui.fade(1.0, 2.2)
	for x in leute + haufen + [ha]:
		x.queue_free()
	g.cat_pinned = false
	g.cine_end()

# ================================================================ 4: Neunzehn Jahre später
func step_epilog(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	ui.show_hud(false)
	await ui.fade(1.0, 0.3)
	_day()
	fresh_place(Vector3(0.6, 0, -26.4), 0.0)
	g.control_lock = true
	await ui.show_card("Neunzehn Jahre später", "", "Die Treppen sind wieder da, wo sie hingehören. Also überall. Mrs. Norris ist die Enkelin von Mrs. Norris. Sie heißt Mrs. Norris.", 5.4)
	var n := npc("kid1", Vector3(0.4, 0, -13.0), PI, "student")
	n.look_target = null
	g.cine_begin()
	g.cat_pinned = true
	g.place_actor(g.cat, Vector3(1.4, 0, -26.0), 0.0)
	n.go([Vector3(0.2, 0, -23.6)], 2.0)
	g.cine_shot(Vector3(2.7, 1.7, -29.2), Vector3(1.0, 1.15, -22.0), 50.0)
	ui.fade(0.0, 1.0)
	await g.cine_wait(4.6)
	await ui.say([["erzaehler", "Ein Erstklässler. Neu. Eine Tasche voller Dinge aus einem Laden in der Winkelgasse 93."], ["filch", "Name."], ["erzaehler", "„J-James. James Sirius Potter.“"], ["filch", "…"], ["norris", "Mrau!"], ["filch", "Ich weiß, meine Süße."], ["filch", "ENDLICH."]])
	g.control_lock = true
	g.audio.play("splat", 2.0, 0.8)
	g.bubble(n, "Ups.", 1.6, 1.8)
	n.geist = true
	n.go([Vector3(0.4, 0, -8.0)], 4.8)
	await g.cine_wait(1.2)
	g.bubble(g.filch, "STINKBOMBE! IN MEINEM KORRIDOR! STEHEN BLEIBEN!", 3.4, 2.1)
	await g.cine_wait(0.8)
	g.filch.yaw = 0.0
	await g.cine_walk(g.filch, Vector3(0.4, 0, -14.0), 3.0, true)
	await ui.fade(1.0, 1.4)
	n.queue_free()
	g.cat_pinned = false
	g.cine_end()
	ui.show_hud(false)
	g.control_lock = true
	w["jahr7"] = true
	g.add_ansehen(100.0, "Sieben Jahre")
	g.story_done = true
	await Zeugnis.zeigen(g, 7)
	await ui.show_card("ENDE", "Filch – Sieben Jahre Hogwarts", "[b]Ansehen:[/b] %d / 100   ·   [b]Konfisziert:[/b] %d   ·   [b]Sickel:[/b] %d\n\n[font_size=22]Er hatte nie einen Zauberstab.\nEr hatte einen Mopp, eine Laterne und eine Katze.\n\nBitte Füße abtreten.[/font_size]" % [int(g.ansehen), g.conf, g.sickel], 12.0)
	await Abspann.new(g, self).laufen()
	_day()
	g.freeroam.refresh_day()        # jetzt steht der Gedenkstein im Hof
	fresh_place(Vector3(0.4, Y0, -62.0), PI)
	g.control_lock = false
