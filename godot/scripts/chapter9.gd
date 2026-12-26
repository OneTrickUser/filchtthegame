# Kapitel 9 – Jahr 6: Der Geheimnisdetektor, ein Ohr namens Malfoy, die Nacht, in der sie ins Schloss kamen – und ein Morgen danach.
class_name Chapter9
extends Chapter8

const TEILE9 := ["Der Geheimnisdetektor", "Am Ohr zur Party", "Die Nacht des Dunklen Mals", "Der weiße Morgen", "Freies Spiel"]

func run(start := 0) -> void:
	_welt()
	tuer3.locked_msg = "Der dritte Stock bleibt zu. Aus Gewohnheit."
	g.ui.set_money(g.sickel, true)
	var steps := [step_detektor, step_ohr, step_mal, step_morgen, step_frei]
	for i in range(start, steps.size()):
		g.write_save(9, i)
		g.ko_ort = null
		await steps[i].call(i == start)
		g.ui.set_objective("")

func _tafel(gross := 34) -> RichTextLabel:
	var tafel := RichTextLabel.new()
	tafel.bbcode_enabled = true
	tafel.scroll_active = false
	tafel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tafel.add_theme_font_size_override("normal_font_size", gross)
	tafel.add_theme_font_size_override("bold_font_size", gross)
	tafel.add_theme_constant_override("outline_size", 12)
	tafel.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	tafel.anchor_left = 0.0; tafel.anchor_right = 1.0; tafel.anchor_top = 0.50; tafel.anchor_bottom = 0.92
	g.ui.full.add_child(tafel)
	return tafel

# ================================================================ 0: Der Geheimnisdetektor (Topfschlagen mit Piepsen)
const KOFFER := [
	["g_luna", "Rettich-Ohrringe", false, "Die sind gegen Schlickschlupfe, Mr. Filch.", "Ein RETTICH. Als OHRRING. Das ist nicht verboten. Das ist nur … traurig."],
	["g_neville", "Mimbulus mimbeltonia", false, "Bitte nicht dr– …", "Es hat mich ANGESPUCKT. Der KOFFER hat mich ANGESPUCKT!"],
	["g_ron", "Liebestrank, als Hustensaft getarnt", true, "Der gehört nicht mir! Der gehört … meiner Mutter!", "HUSTENSAFT! Rosa! Mit HERZCHEN drauf!"],
	["g_draco", "Eine sehr hässliche Halskette", true, "Das ist ein GESCHENK. Für … jemanden.", "Verflucht, verboten, UND geschmacklos. Drei Verstöße!"],
	["g_hermine", "Elf Bücher. Und ein zwölftes", false, "Das zwölfte ist über die ersten elf.", "Der Detektor hat GEWEINT. Ich hab ihn weinen gehört."]]

func step_detektor(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	ui.show_hud(false)
	await ui.fade(1.0, 0.01)
	_day()
	fresh_place(Vector3(0.0, 0, -28.4), 0.0)
	g.control_lock = true
	await ui.show_card("Jahr 6 · Kapitel 9", "Vertrauen ist gut", "Draußen verschwinden Leute. Drinnen bekommt Filch vom Ministerium einen Geheimnisdetektor. Er hat ihn schon Rainer genannt.", 4.4)
	var tisch := HdProps.make("Kontrolltisch", Vector3(1.6, 0, -26.6), 0.0, {})
	g.lnode(tisch)
	var koffer := HdProps.make("Koffer", Vector3(1.6, 0.80, -26.6), 0.1, {})
	g.lnode(koffer)
	ui.show_hud(true)
	ui.fade(0.0, 0.7)
	await g.say([["tonks", "Wotcher, Filch! Einfach drüberhalten. Piept es, ist was faul."], ["filch", "Und wenn es NICHT piept?"], ["tonks", "Dann … ist nichts faul?"], ["filch", "Das glauben Sie ja wohl selbst nicht."]])
	var rainer: Node3D = Duel.stab_an(g.filch)
	for c in rainer.get_children():
		c.queue_free()
	rainer.add_child(HdProps.make("Geheimnisdetektor", Vector3.ZERO, 0.0))
	ui.tip("Fahr mit den [b]Lauftasten[/b] über den Koffer. Je schneller [b]Rainer[/b] piept, desto näher. Mit [b]%s[/b] hineingreifen – du hast [b]drei Griffe[/b] pro Koffer." % taste("interact"), 9.0)
	var fund := 0
	var st := { "ab": false }
	g.cine_begin()
	ui.letterbox(false)
	g.skip_fn = func(): st.ab = true
	g.place_actor(g.filch, Vector3(1.6, 0, -27.7), 0.0)
	g.place_actor(g.cat, Vector3(0.6, 0, -27.3), 0.3)
	for i in KOFFER.size():
		if st.ab:
			break
		var k: Array = KOFFER[i]
		var n := npc(k[0], Vector3(1.6, 0, -22.4), PI, "student")
		n.look_target = null
		n.go([Vector3(1.6, 0, -25.5)], 2.2)
		g.cine_shot(Vector3(0.1, 2.05, -29.3), Vector3(1.7, 1.05, -26.0), 50.0)
		g.audio.play("clank", -8.0, 0.8)
		await g.wait(1.3)
		n.face(PI)
		if await _topfschlagen(k[0], i, st):
			fund += 1
			g.audio.play("success", -4.0)
			ui.toast("Gefunden: [b]%s[/b]" % k[1], 2.4)
			g.control_lock = true
			await ui.say([["filch", k[4]]])
			g.bubble(n, k[3], 2.6, 1.95)
			if k[2]:
				g.conf += 1
		else:
			g.bubble(n, ["Kann ich jetzt gehen?", "War’s das?", "Sie haben meine SOCKEN gelesen."].pick_random(), 2.2, 1.95)
		g.control_lock = true
		await g.wait(1.0)
		n.geist = true
		n.go([Vector3(3.0, 0, -28.0), Vector3(2.6, 0, -44.0)], 2.6)
		g.get_tree().create_timer(9.0).timeout.connect(func(): if is_instance_valid(n): n.queue_free())
	g.skip_fn = Callable()
	ui.set_objective("")
	ui.letterbox(true)
	await ui.say([["filch", "Und jetzt SIE, Professor Snape. Vorschrift."], ["snape", "…"], ["erzaehler", "Rainer piept nicht. Rainer schmilzt."], ["filch", "Der muss kaputt sein."], ["norris", "Mrrrrau."]])
	g.control_lock = true
	await ui.fade(1.0, 0.6)
	g.cine_end()
	tisch.queue_free()
	rainer.queue_free()
	koffer.queue_free()
	g.add_ansehen(2.0 + fund * 0.6, "Koffer kontrolliert: %d/%d" % [fund, KOFFER.size()])
	g.add_sickel(4 + fund * 2, "Kontrollzulage")

func _topfschlagen(_wer: String, nr: int, st: Dictionary) -> bool:
	const B := 9
	const HO := 4
	var ziel := Vector2i(randi_range(0, B - 1), randi_range(0, HO - 1))
	var p := Vector2(4, 1.5)
	while Vector2i(p.round()) == ziel or Vector2(ziel).distance_to(p) < 2.5:
		ziel = Vector2i(randi_range(0, B - 1), randi_range(0, HO - 1))
	var griffe := 3
	var weg := {}
	var piep := 0.0
	var tafel := _tafel(36)
	var da := false
	var t0: float = g.t
	while griffe > 0 and not da and not st.ab:
		var dt: float = g.get_process_delta_time()
		if g.state == "play":
			var ein := Input.get_vector("move_l", "move_r", "move_f", "move_b")
			var druck := Input.is_action_just_pressed("interact")
			if g.dev_mode != "" and OS.get_environment("SELBST") == "":
				ein = (Vector2(ziel) - p).limit_length(1.0)
				druck = Vector2(ziel).distance_to(p) < 0.3 and g.t - t0 > 1.0
			p += ein * dt * 5.0
			p = p.clamp(Vector2.ZERO, Vector2(B - 1, HO - 1))
			var hier := Vector2i(p.round())
			var d := Vector2(ziel).distance_to(p)
			piep -= dt
			if piep <= 0.0:
				piep = clampf(0.08 + d * 0.13, 0.09, 1.1)
				g.audio.play("clank", -12.0 - d * 0.8, 2.6 if d < 1.0 else 2.0)
			if druck:
				if hier == ziel:
					da = true
				elif not weg.has(hier):
					weg[hier] = true
					griffe -= 1
					g.audio.play("splat", -6.0, 1.3)
			var z := "[center][font_size=24]Koffer %d/%d   ·   Griffe: %s[/font_size]\n" % [nr + 1, KOFFER.size(), str(griffe)]
			for y in HO:
				for x in B:
					var q := Vector2i(x, y)
					var heiss := clampf(1.0 - d / 5.0, 0.0, 1.0)
					z += "[color=#%s]%s[/color] " % [Color(0.4 + 0.6 * heiss, 0.75 - 0.4 * heiss, 0.9 - 0.8 * heiss).to_html(false) if q == hier else ("5a2e28" if weg.has(q) else "8a7a62"), "◉" if q == hier else ("✕" if weg.has(q) else "▢")]
				z += "\n"
			var naehe := clampf(1.0 - d / 6.0, 0.0, 1.0)
			tafel.text = z + "[font_size=26]Rainer: [color=#%s]%s[/color][/font_size][/center]" % ["c0392b" if naehe > 0.75 else "c98a1b", Chapter4.balken(naehe)]
		await g.get_tree().process_frame
	tafel.queue_free()
	return da

# ================================================================ 1: Am Ohr zur Party
func step_ohr(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_night()
	fresh_place(Vector3(-2.0, 0, 9.0), PI)
	g.control_lock = true
	ui.show_hud(false)
	await ui.show_card("20. Dezember", "Am Ohr zur Party", "Professor Slughorn feiert. Alle sind eingeladen. Bis auf einen, und der schleicht im Hof herum.", 3.6)
	ui.show_hud(true)
	var dr := npc("g_draco", Vector3(16.0, 0, -9.0), 2.0, "student")
	dr.look_target = null
	ui.fade(0.0, 0.6)
	await g.say([["filch", "Da schleicht was. Ich HÖR es schleichen. Teure Schuhe."], ["norris", "Mrau."], ["filch", "Nachts! Ohne Erlaubnis! Mit GEL im Haar!"]])
	g.control_lock = false
	var st := { "fest": false, "weg": 0, "ziehen": 0.0, "da": false }
	g.skip_fn = func(): st.da = true
	var flucht := [Vector3(16, 0, -9), Vector3(-6, 0, -12), Vector3(-7, 0, 13), Vector3(10, 0, 16.5), Vector3(16.5, 0, 0)]
	var fi := 0
	var it: Dictionary = g.add_interact({ "pos": func(): return dr.global_position, "r": 1.7, "who": "filch", "immer": true, "label": "Am Ohr packen", "sound": "alert", "cond": func(): return not st.fest, "on_done": func():
		st.fest = true
		st.ziehen = 0.0
		dr.path = []
		g.bubble(dr, ["AU! Mein OHR!", "Das wird mein Vater erfahren! Sobald er wieder Post kriegt!", "Lassen Sie LOS, Sie Squib!"].pick_random(), 2.2, 1.95) })
	var ZIEL := Vector3(0.0, 0, -52.0)
	var mk = null
	ui.tip("Fang den Eindringling und zieh ihn am [b]Ohr[/b] zum Ende des Korridors. Reißt er sich los: [b]%s hämmern[/b]. Rennen macht ihn wütender." % taste("interact"), 9.0)
	var riss := 0.0
	var naechst := 5.0
	while not st.da:
		var dt: float = g.get_process_delta_time()
		if g.state == "play" and not g.control_lock:
			var f: Vector3 = g.filch.global_position
			if st.fest:
				if mk == null:
					mk = g.add_marker(ZIEL, 2.6)
				var hinten := f - Vector3(sin(g.filch.yaw), 0, cos(g.filch.yaw)) * 0.75 + Vector3(cos(g.filch.yaw), 0, -sin(g.filch.yaw)) * -0.35
				dr.manual = false
				dr.global_position = dr.global_position.lerp(hinten, 1.0 - exp(-dt * 9.0))
				dr.global_position.y = f.y
				dr.face(g.filch.yaw)
				g.filch.speed_mul = 0.9
				naechst -= dt * (1.7 if g.filch.speed > 3.4 else 1.0)
				if naechst <= 0.0:                 # er zappelt: hämmern!
					riss += dt / 2.6
					if g.dev_mode != "" and OS.get_environment("SELBST") == "":
						st.ziehen += dt * 0.7
					if Input.is_action_just_pressed("interact"):
						st.ziehen += 0.13
					if st.ziehen >= 1.0:
						naechst = randf_range(4.0, 6.5)
						riss = 0.0
						st.ziehen = 0.0
						g.bubble(g.filch, ["HIERGEBLIEBEN!", "Zappel nicht! Das ist ein GUTES Ohr!", "Je mehr du ziehst, desto LÄNGER wird’s!"].pick_random(), 1.8, 2.1)
					elif riss >= 1.0:
						st.fest = false
						st.weg += 1
						riss = 0.0
						st.ziehen = 0.0
						naechst = 6.0
						g.filch.speed_mul = 1.0
						g.audio.play("whoosh", 0.0, 1.3)
						ui.toast("Losgerissen! Hinterher!", 2.0)
						var best := 0
						for i in flucht.size():
							if (flucht[i] as Vector3).distance_to(f) > (flucht[best] as Vector3).distance_to(f):
								best = i
						fi = best
						dr.go([flucht[fi]], 3.0)
				if f.distance_to(ZIEL) < 1.8:
					st.da = true
			else:
				if mk != null:
					g.remove_marker(mk)
					mk = null
				if f.distance_to(dr.global_position) < 7.5 and dr.arrived():
					var best := (fi + 1) % flucht.size()
					for i in flucht.size():
						if (flucht[i] as Vector3).distance_to(f) > (flucht[best] as Vector3).distance_to(f) and i != fi:
							best = i
					fi = best
					dr.go([flucht[fi]], 2.8)
			ui.set_objective(("Zieh Malfoy zum [b]Korridor-Ende[/b] (%d m)%s" % [int(f.distance_to(ZIEL)), "\n[color=#c0392b][b]ER ZAPPELT! %s HÄMMERN![/b][/color] %s" % [taste("interact"), Chapter4.balken(st.ziehen)] if naechst <= 0.0 else ""]) if st.fest else "Fang den [b]Eindringling[/b] im Hof (%d m)" % int(f.distance_to(dr.global_position)))
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	g.filch.speed_mul = 1.0
	if mk != null:
		g.remove_marker(mk)
	g.remove_interact(it)
	ui.set_objective("")
	g.control_lock = true
	await ui.fade(1.0, 0.4)
	dr.queue_free()
	# Slughorns Büro: Ecke des Korridors mit Girlanden
	g.cine_begin()
	g.cat_pinned = true
	g.place_actor(g.filch, Vector3(-0.9, 0, -53.0), PI - 0.5)
	g.place_actor(g.cat, Vector3(-1.8, 0, -52.4), PI)
	var sl := npc("g_slughorn", Vector3(0.6, 0, -55.4), -0.4)
	var d2 := npc("g_draco", Vector3(-0.1, 0, -53.0), PI, "student")
	var sn := npc("g_snape", Vector3(2.0, 0, -55.0), -0.7)
	var ha := npc("g_harry", Vector3(-1.4, 0, -56.0), 0.2, "student")
	var li: Array = []
	for i in 7:
		var l := OmniLight3D.new()
		l.light_color = FARBEN[i % 5]
		l.light_energy = 0.9
		l.omni_range = 3.6
		g.lnode(l)
		l.global_position = Vector3(-3.0 + i, 2.7 + 0.3 * sin(i * 2.0), -56.6)
		li.append(l)
	g.cine_shot(Vector3(-2.6, 1.75, -49.6), Vector3(0.2, 1.25, -55.0), 50.0)
	ui.fade(0.0, 0.6)
	await ui.say([["filch", "Professor Slughorn! Den hier hab ich im Hof erwischt. Er sagt, er sei EINGELADEN."], ["slughorn", "Malfoy? Nun, äh … ach, es ist Weihnachten! Lassen Sie den Jungen los, Argus!"], ["filch", "Loslassen. Immer LOSLASSEN. Wissen Sie, wie weit ich den gezogen hab?!"],
		["snape", "Ich begleite Mr. Malfoy hinaus."], ["erzaehler", "Filch bekommt ein Pastetchen. Es ist das erste Mal, dass ihn jemand auf ein Fest einlädt. Er wickelt die Hälfte in eine Serviette, für Mrs. Norris."]])
	g.control_lock = true
	await ui.fade(1.0, 0.7)
	for x in [sl, d2, sn, ha] + li:
		x.queue_free()
	g.cat_pinned = false
	g.cine_end()
	g.add_ansehen(4.0 - minf(2.0, st.weg * 0.5), "Malfoy abgeliefert")
	g.add_sickel(9, "Finderlohn (ein Pastetchen)")

# ================================================================ 2: Die Nacht des Dunklen Mals
const ERSTIS := [Vector3(16.2, 0, 14.0), Vector3(-8.6, 0, 16.8), Vector3(11.4, 0, 6.0), Vector3(-8.6, 0, -9.0), Vector3(4.6, 0, -17.6), Vector3(17.6, 0, -15.6)]
const RUNDE := [[Vector3(-3, 0, 16), Vector3(16, 0, 16), Vector3(16, 0, 8.6), Vector3(-3, 0, 9)], [Vector3(16, 0, -5), Vector3(16, 0, -13.6), Vector3(-2, 0, -9), Vector3(-2, 0, -4)], [Vector3(-6, 0, -16), Vector3(-6, 0, 14), Vector3(-1, 0, 14), Vector3(-1, 0, -16)]]
const SICHER := Vector3(0, 0, -50.0)

func step_mal(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_night()
	fresh_place(Vector3(1.0, 0, -26.0), 0.0)
	g.control_lock = true
	ui.show_hud(false)
	await ui.show_card("Juni", "Die Nacht des Dunklen Mals", "Sie sind im Schloss.", 3.0)
	# Das Mal über dem Turm
	var mal := Node3D.new()
	g.lnode(mal)
	mal.global_position = Vector3(19.0, 49.0, 62.0)
	var schaedel := MeshInstance3D.new()
	var sq := QuadMesh.new()
	sq.size = Vector2(38.0, 38.0)
	schaedel.mesh = sq
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/mal.gdshader")
	sm.set_shader_parameter("bild", load("res://textures/mal.png"))
	schaedel.material_override = sm
	schaedel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	schaedel.rotation.y = PI               # Blick zum Schlosshof
	mal.add_child(schaedel)
	var gl := OmniLight3D.new()
	gl.light_color = Color(0.3, 1.0, 0.4)
	gl.light_energy = 1.6
	gl.omni_range = 60.0
	gl.omni_attenuation = 0.5
	g.lnode(gl)
	gl.global_position = Vector3(6.0, 22.0, 24.0)
	var kinder: Array = []
	for i in ERSTIS.size():
		var n := npc("kid1" if i % 2 == 0 else "s%d" % (i % 8), ERSTIS[i], randf() * TAU, "student")
		n.scale = Vector3.ONE * 0.86
		n.look_target = null
		kinder.append({ "n": n, "st": "versteckt" })
	var boese: Array = []
	for i in 3:
		var n := npc(["g_bellatrix", "g_lucius_malfoy", "g_snape"][i], RUNDE[i][0], 0.0)
		n.look_target = null
		if i > 0:
			n.maskieren()
		boese.append({ "n": n, "k": 0, "warte": 0.0, "zorn": 0.0, "ziel": Vector3.ZERO, "zauber": 0.0 })
	ui.show_hud(true)
	ui.fade(0.0, 1.0)
	await g.say([["norris", "MRAU!"], ["filch", "Ich seh’s. Das ist kein Feuerwerk."], ["mcgonagall", "Argus! Erstklässler sind noch im Hof! Ich halte den Turm!"], ["filch", "Ich hab keinen Zauberstab, Professor. Ich hab einen MOPP."], ["mcgonagall", "Dann nehmen Sie den Mopp."]])
	g.control_lock = false
	ui.tip("Hol die [b]Erstklässler[/b] aus dem Hof und führ sie zum [b]Büro am Korridor-Ende[/b]. Höchstens drei auf einmal. [b]Schleichen[/b], Laterne aus, nicht in den Blick der [b]Todesser[/b].", 10.0)
	var st := { "da": 0, "ab": false }
	g.ko_ort = Vector3(0.5, 0, -25.0)
	g.skip_fn = func(): st.ab = true
	var its: Array = []
	for k in kinder:
		k["it"] = g.add_interact({ "pos": func(): return k.n.global_position, "r": 1.7, "who": "filch", "label": "„Psst. Mitkommen.“", "cond": func(): return k.st == "versteckt" and kinder.filter(func(x): return x.st == "mit").size() < 3, "on_done": func():
			k.st = "mit"
			g.bubble(k.n, ["Mr. … Mr. Filch?", "Sind Sie sauer?", "Ich hab Angst.", "Ich hab Schlamm an den Schuhen …"].pick_random(), 2.2, 1.8)
			g.bubble(g.filch, ["Leise. Hinter mir bleiben.", "Heute kein Nachsitzen. LAUF.", "Schuhe sind mir egal. Komm."].pick_random(), 2.2, 2.1) })
		its.append(k.it)
	var spur: Array = []
	var mk = g.add_marker(SICHER, 2.6)
	var flueche: Array = []
	while st.da < kinder.size() and not st.ab:
		var dt: float = g.get_process_delta_time()
		if g.state == "play" and not g.control_lock:
			var f: Vector3 = g.filch.global_position
			if spur.is_empty() or (spur[0] as Vector3).distance_to(f) > 0.35:
				spur.push_front(f)
				if spur.size() > 30:
					spur.pop_back()
			var m := 0
			for k in kinder:
				if k.st != "mit":
					continue
				m += 1
				var n: Npc = k.n
				var z: Vector3 = spur[mini(spur.size() - 1, 2 + m * 3)]
				var d := z - n.global_position
				d.y = 0
				if d.length() > 0.25:
					n.global_position += d.limit_length(minf(5.0, d.length() * 3.0) * dt)
					n.global_position.y = castle_y(n.global_position)
					n.face(atan2(d.x, d.z))
					n.speed = minf(4.0, d.length() * 3.0)
				if n.global_position.distance_to(SICHER) < 6.0:
					k.st = "da"
					st.da += 1
					g.audio.play("success", -6.0, 1.0 + st.da * 0.05)
					n.go([Vector3(0, 0, -57.5)], 2.4)
			for b in boese:
				_todesser(b, dt, f, m, flueche)
			for i in range(flueche.size() - 1, -1, -1):
				var u: Dictionary = flueche[i]
				u.t += dt
				u.n.global_position += u.v * dt
				if u.n.global_position.distance_to(f + Vector3(0, 1.1, 0)) < 0.55:
					u.t = 9.0
					g.hurt(16.0, "Ein Fluch! Na WARTE!")
					g.cam_shake = 0.5
				if u.t > 1.8:
					u.n.queue_free()
					flueche.remove_at(i)
			ui.set_objective("Erstklässler in Sicherheit: [b]%d/%d[/b]%s" % [st.da, kinder.size(), "\n[font_size=18]Bei dir: %d – bring sie zum Korridor-Ende[/font_size]" % m if m > 0 else ""])
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	for x in its:
		g.remove_interact(x)
	g.remove_marker(mk)
	ui.set_objective("")
	for u in flueche:
		u.n.queue_free()
	g.control_lock = true
	await ui.fade(1.0, 0.7)
	for b in boese:
		b.n.queue_free()
	# Danach: der Hof, das grüne Licht geht aus
	g.cine_begin()
	g.cat_pinned = true
	g.place_actor(g.filch, Vector3(-1.0, 0, -16.5), 0.1)
	g.place_actor(g.cat, Vector3(-0.2, 0, -16.0), 0.1)
	for i in kinder.size():
		var n: Npc = kinder[i].n
		n.path = []
		n.global_position = Vector3(-2.6 + i * 0.85, 0, -18.4 - (i % 2) * 0.5)
		n.face(0.1)
	# Die Menge im Hof, alle mit dem Blick zum Turm
	var menge: Array = []
	for i in 14:
		var pu := Puppe.new(["s0", "g_ginny", "s3", "g_mcgonagall", "s5", "g_neville", "s1", "g_luna", "s4", "g_slughorn", "s2", "g_ron", "s6", "s7"][i], true)
		var h := Node3D.new()
		g.lnode(h)
		h.add_child(pu.model)
		h.global_position = Vector3(-6.4 + (i % 7) * 2.1 + (i / 7) * 0.9, 0, -8.6 + (i / 7) * 3.4 + 0.5 * sin(i * 2.3))
		h.rotation.y = 0.22 + 0.12 * sin(i * 1.7)
		h.scale = Vector3.ONE * (0.92 + 0.05 * sin(i * 5.1))
		var stab := OmniLight3D.new()
		stab.light_color = Color(1.0, 0.95, 0.8)
		stab.light_energy = 0.0
		stab.omni_range = 4.2
		h.add_child(stab)
		var spitze := MeshInstance3D.new()
		var ku := SphereMesh.new()
		ku.radius = 0.055
		ku.height = 0.11
		spitze.mesh = ku
		var km := StandardMaterial3D.new()
		km.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		km.albedo_color = Color(6.0, 5.4, 4.2)
		spitze.material_override = km
		spitze.visible = false
		h.add_child(spitze)
		var holz := HdProps.make("Zauberstab", Vector3.ZERO)
		h.add_child(holz)
		var heben := func(k: float):
			pu.pose(Vector3.ZERO, Vector3(-0.35, 0, 0), [Vector3.ZERO, Vector3(-2.75 * k, 0, 0.1 * k)], [Vector3.ZERO, Vector3.ZERO], [0.0, -0.25 * (1.0 - k)], [0.0, 0.0])
			var hand: Transform3D = h.global_transform.affine_inverse() * pu.sk.global_transform * pu.sk.get_bone_global_pose(pu.sk.find_bone("wrist.R"))
			var arm: Transform3D = h.global_transform.affine_inverse() * pu.sk.global_transform * pu.sk.get_bone_global_pose(pu.sk.find_bone("lowerarm01.R"))
			var ri: Vector3 = (hand.origin - arm.origin).normalized()
			holz.position = hand.origin + ri * 0.09
			holz.basis = Basis(Quaternion(Vector3.UP, ri))
			spitze.position = hand.origin + ri * 0.40
			stab.position = spitze.position
		heben.call(0.0)
		menge.append({ "n": h, "heben": heben, "l": stab, "s": spitze })
	g.cine_shot(Vector3(0.3, 1.75, -21.9), Vector3(2.8, 7.0, 0.0), 64.0)
	ui.fade(0.0, 1.0)
	await g.cine_wait(2.2)
	await ui.say([["erzaehler", "Am Fuß des Turms steht eine Menge. Niemand sagt etwas. Dann hebt einer den Zauberstab. Dann alle."]])
	g.control_lock = true
	for i in menge.size():
		var e: Dictionary = menge[i]
		var tw: Tween = (e.n as Node3D).create_tween()
		tw.tween_interval(0.0 if i == 3 else 0.7 + 0.13 * ((i * 5) % 14))
		tw.tween_method(e.heben, 0.0, 1.0, 0.8).set_trans(Tween.TRANS_SINE)
		tw.tween_callback(func(): e.s.visible = true)
		tw.tween_property(e.l, "light_energy", 1.9, 0.5)
	gl.create_tween().tween_property(gl, "light_energy", 0.0, 3.0)
	mal.create_tween().tween_method(func(k: float): sm.set_shader_parameter("staerke", k), 1.0, 0.0, 2.5)
	await g.cine_wait(4.6)
	await ui.say([["filch", "Ich hab keinen."], ["norris", "Mrr."], ["erzaehler", "Er hebt die Laterne."]])
	g.control_lock = true
	g.filch.set_lantern_mode(0)
	await g.cine_wait(2.0)
	await ui.fade(1.0, 2.0)
	for x in menge.map(func(e): return e.n) + [gl, mal]:
		x.queue_free()
	for k in kinder:
		k.n.queue_free()
	g.cat_pinned = false
	g.cine_end()
	g.add_ansehen(8.0, "Sechs Erstklässler gerettet")

func castle_y(p: Vector3) -> float:
	return (g.castle as Castle).ground_at(p.x, p.z, p.y)

func _todesser(b: Dictionary, dt: float, f: Vector3, _m: int, flueche: Array) -> void:
	var n: Npc = b.n
	var p := n.global_position
	var d := Vector2(f.x - p.x, f.z - p.z)
	var weite := 12.0 if g.filch.lantern_mode != 0 else 16.0
	if g.filch.sneaking:
		weite *= 0.6
	var sieht := d.length() < weite and absf(wrapf(atan2(d.x, d.y) - n.yaw, -PI, PI)) < 0.95 and (g.castle as Castle).sight_clear(p + Vector3.UP * 1.5, f + Vector3.UP * (0.8 if g.filch.sneaking else 1.3))
	if f.z < -21.0:                                  # im Korridor hält McGonagall die Tür
		sieht = false
	b.zorn = clampf(b.zorn + dt * (0.9 if sieht else -0.35), 0.0, 1.6)
	b.zauber -= dt
	if b.zorn > 0.65:
		n.path = []
		n.face_point(f)
		if sieht and b.zauber <= 0.0:
			b.zauber = 1.7
			var k := Node3D.new()
			g.lnode(k)
			k.global_position = p + Vector3(0, 1.4, 0)
			var fu := _funken(Color(0.9, 0.15, 0.2), 30)
			fu.lifetime = 0.35
			k.add_child(fu)
			var l := OmniLight3D.new()
			l.light_color = Color(1.0, 0.2, 0.25)
			l.light_energy = 3.0
			l.omni_range = 4.0
			k.add_child(l)
			g.audio.play("whoosh", 0.0, 1.5)
			var v := (f + Vector3(0, 1.1, 0) - k.global_position).normalized() * 11.0
			flueche.append({ "n": k, "v": v, "t": 0.0 })
			if g.dev_mode != "":
				print("  Fluch von ", n.scene_file.get_file(), " auf %.1f m" % d.length())
			g.bubble(n, ["Der HAUSMEISTER?!", "Lauf, Squib!", "Crucio!", "Hahaha!"].pick_random(), 1.4, 2.1)
		return
	if n.arrived():
		b.warte -= dt
		n.face(n.yaw + sin(g.t * 1.3 + b.k) * 0.8 * dt)
		if b.warte <= 0.0:
			b.k = (b.k + 1) % RUNDE[boese_nr(n)].size()
			b.warte = randf_range(1.0, 2.4)
			n.go([RUNDE[boese_nr(n)][b.k]], 1.5)

func boese_nr(n: Npc) -> int:
	return 0 if n.scene_file.contains("bellatrix") else (1 if n.scene_file.contains("lucius") else 2)

# ================================================================ 3: Der weiße Morgen
func step_morgen(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	var Y := Grounds.Y
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_day()
	var A := Vector3(6.0, Y, 60.0)
	fresh_place(A + Vector3(-3.0, 0, -9.0), 0.2)
	g.control_lock = true
	var deko: Array = []
	var grab := HdProps.make("Grabmal", A + Vector3(0, 0, 8.0), PI, {})
	g.lnode(grab)
	deko.append(grab)
	ui.show_hud(false)
	await ui.show_card("Ein Morgen im Juni", "", "Er hat sich den schwarzen Anzug angezogen. Er riecht nach Mottenkugeln. Heute sagt niemand etwas dazu.", 4.6)
	ui.show_hud(true)
	ui.fade(0.0, 1.4)
	await g.say([["mcgonagall", "Argus. Sie müssen das nicht machen. Ein Schwenk mit dem Stab, und die Stühle stehen."], ["filch", "Nein."], ["filch", "Die stell ICH hin."]])
	g.control_lock = false
	var st := { "n": 0 }
	g.skip_fn = func(): st.n = 99
	var plaetze: Array = []
	for r in 3:
		for s in 4:
			plaetze.append(A + Vector3(-2.7 + s * 1.2 + (0.6 if s > 1 else 0.0), 0, 3.6 - r * 1.7))
	for i in 6:             # sechs Paare: Stuhl für Stuhl, ohne Uhr, ohne Punkte
		if st.n > 50:
			break
		var p: Vector3 = (plaetze[i * 2] + plaetze[i * 2 + 1]) * 0.5
		var da := { "v": false }
		var mk = g.add_marker(p, 2.0)
		var it: Dictionary = g.add_interact({ "pos": p, "r": 1.5, "who": "filch", "hold": 0.8, "label": "Stühle hinstellen", "on_done": func(): da.v = true })
		ui.set_objective("Stell die [b]Stühle[/b] hin.")
		while not da.v and st.n < 50:
			await g.get_tree().process_frame
		g.remove_interact(it)
		g.remove_marker(mk)
		for q in [plaetze[i * 2], plaetze[i * 2 + 1]]:
			var s := HdProps.make("Stuhl_Einfach", q, 0.0, {})
			g.lnode(s)
			s.global_position.y = (g.castle as Castle).ground_at(q.x, q.z, q.y + 1.0)
			deko.append(s)
		g.audio.play("clank", -16.0, 0.6)
		if i == 1:
			g.bubble(g.filch, "Der eine wackelt. Den nehm ich.", 3.0, 2.1)
		elif i == 3:
			g.bubble(g.filch, "Zweimal hat er mir das Gehalt erhöht. Einmal sogar mit Absicht.", 3.6, 2.1)
		elif i == 5:
			g.bubble(g.filch, "So. Gerade. Er mochte es, wenn’s nicht ganz gerade war.", 3.6, 2.1)
	g.skip_fn = Callable()
	ui.set_objective("")
	g.control_lock = true
	await g.wait(1.2)
	await ui.fade(1.0, 1.2)
	g.cine_begin()
	g.cat_pinned = true
	var leute: Array = []
	var wer := ["g_mcgonagall", "g_hagrid", "g_harry", "g_ginny", "g_ron", "g_hermine", "g_luna", "g_neville"]
	for i in wer.size():
		var q: Vector3 = plaetze[i] + Vector3(0, 0, 0.55)
		var n := npc(wer[i], q, 0.0, "adult" if i < 2 else "student")
		n.look_target = null
		leute.append(n)
	g.place_actor(g.filch, A + Vector3(-1.6, 0, -4.2), 0.0)
	g.place_actor(g.cat, A + Vector3(-0.7, 0, -4.0), 0.0)
	ui.fade(0.0, 1.6)
	await g.cine_move(A + Vector3(3.6, 1.5, -8.0), A + Vector3(-0.4, 1.0, 3.0), A + Vector3(2.4, 1.3, -6.6), A + Vector3(-0.6, 1.1, 4.0), 5.0, 46.0, 42.0)
	await ui.say([["erzaehler", "In der letzten Reihe steht ein Mann im Mottenkugelanzug und hält einen Mopp wie eine Fahne."], ["filch", "„Argus“, hat er immer gesagt. Nicht „Filch“. „Argus“."], ["norris", "Mrr."],
		["filch", "Er hat mich nie gefragt, warum ich nicht zaubern kann. Er hat nur gefragt, ob ich einen Schlüssel brauche."]])
	g.control_lock = true
	await ui.fade(1.0, 2.0)
	for x in leute + deko:
		x.queue_free()
	g.cat_pinned = false
	g.cine_end()
	ui.show_hud(false)
	g.control_lock = true
	w["jahr6"] = true
	g.add_ansehen(6.0, "Jahr 6 überstanden")
	g.story_done = true
	await Zeugnis.zeigen(g, 6)
	await ui.show_card("Ende von Jahr 6", "Filch – Sieben Jahre Hogwarts", "[b]Ansehen:[/b] %d / 100   ·   [b]Konfisziert:[/b] %d   ·   [b]Sickel:[/b] %d\n\n[font_size=20]Nächstes Jahr heißt der Schulleiter Snape.\nUnd jemand muss den Schlüssel behalten.[/font_size]" % [int(g.ansehen), g.conf, g.sickel], 7.0)
	fresh_place(Vector3(0.4, Y0, -62.0), PI)
	g.control_lock = false
