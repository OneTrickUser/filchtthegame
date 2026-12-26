# Kapitel 7 – Jahr 4: Zwei Schulen zu Gast (mit Schuhen), Nachtwache am Feuerkelch, Feuerwehr beim Drachen, der Weihnachtsball
# und das Labyrinth. Zum ersten Mal hört Filch am Ende auf zu schimpfen.
class_name Chapter7
extends Chapter6

const TEILE7 := ["Füße abtreten!", "Die Alterslinie", "Feuerwehr", "Der Weihnachtsball", "Das Labyrinth", "Freies Spiel"]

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
	var steps := [step_gaeste, step_kelch, step_drache, step_ball, step_labyrinth, step_frei]
	for i in range(start, steps.size()):
		g.write_save(7, i)
		g.ko_ort = null
		await steps[i].call(i == start)
		g.ui.set_objective("")

# ================================================================ 0: Gäste mit Schuhen
const MATTE := Vector3(0.0, 0.0, -27.0)
const GAESTE := ["g_fleur", "s1", "g_krum", "s4", "s6", "g_cho", "s2", "s5", "s0", "s7", "s3", "g_luna"]

func step_gaeste(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	var Y := Grounds.Y
	g.control_lock = true
	ui.show_hud(false)
	await ui.fade(1.0, 0.01)
	_day()
	fresh_place(Vector3(3.0, Y, -20.0), 0.4)
	g.control_lock = true
	await ui.show_card("Jahr 4 · Kapitel 7", "Besuch", "Zwei fremde Schulen kommen für ein ganzes Jahr. Mit vierundzwanzig Paar Schuhen.", 3.8)
	g.cine_begin()
	# Die fliegende Kutsche
	var K := Vector3(24.0, Y, -4.0)
	var kutsche := HdProps.make("Kutsche_Beauxbatons", K, -2.2, { "scale": 1.5 })
	g.lnode(kutsche)
	var pferde: Array = []
	for i in 4:
		var p := HdProps.make("Einhorn", Vector3(-0.75 if i % 2 == 0 else 0.75, 0, 3.7 + (i / 2) * 1.7), 0.0, { "scale": 0.85 })
		kutsche.add_child(p)
		pferde.append(p)
	kutsche.global_position = K + Vector3(60, 46, 74)
	g.place_actor(g.filch, Vector3(3.0, Y, -18.0), 1.0)
	g.place_actor(g.cat, Vector3(4.2, Y, -17.4), 1.0)
	ui.fade(0.0, 0.8)
	var tw := kutsche.create_tween()
	tw.tween_property(kutsche, "global_position", K, 4.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	g.audio.play("whoosh", -2.0, 0.5)
	await g.cine_move(Vector3(1.4, Y + 1.5, -20.6), K + Vector3(40, 30, 50), Vector3(1.4, Y + 1.7, -21.2), K + Vector3(0, 1.8, 0), 4.5, 60.0, 50.0)
	kutsche.global_position = K
	g.cam_shake = 0.5
	g.audio.play("splat", 2.0, 0.5)
	await ui.say([["filch", "Eine fliegende KUTSCHE! Mitten auf meinen RASEN!"], ["filch", "Und wisst ihr, was PFERDE machen? Ich weiß, was Pferde machen. Und wer es wegmacht."]])
	g.control_lock = true
	# Das Schiff taucht aus dem See auf
	var S := Vector3(62.0, Y - 0.1, 112.0)
	var schiff := HdProps.make("Schiff_Durmstrang", S + Vector3(0, -13.0, 0), -2.3, { "scale": 1.25 })
	g.lnode(schiff)
	schiff.rotation.x = -0.28
	var ts := schiff.create_tween()
	ts.tween_property(schiff, "global_position", S, 4.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	ts.parallel().tween_property(schiff, "rotation:x", 0.0, 4.4).set_trans(Tween.TRANS_SINE)
	g.audio.play("roecheln", 2.0, 0.5)
	g.cine_shot(Vector3(47.0, Y + 2.4, 72.0), S + Vector3(0, 3.0, 0), 58.0)
	await g.cine_wait(4.6)
	await ui.say([["filch", "Und das da kommt aus dem SEE. Das ist NASS. Das ist von UNTEN nass."], ["norris", "Mrau."], ["filch", "Genau, meine Süße. SCHLAMM."]])
	g.control_lock = true
	await ui.fade(1.0, 0.5)
	for p in pferde:
		p.queue_free()
	g.cine_end()
	# Im Korridor: Fußmatte und Trillerpfeife
	fresh_place(Vector3(2.0, 0.0, -28.4), -0.9)
	g.control_lock = true
	var matte := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2.4, 0.03, 1.3)
	matte.mesh = bm
	matte.material_override = HdProps.material("Seil")
	g.lnode(matte)
	matte.global_position = MATTE + Vector3(0, 0.015, 0)
	ui.fade(0.0, 0.6)
	await g.say([["mcgonagall", "Unsere Gäste treten gleich ein, Argus. Seien Sie HÖFLICH."],
		["filch", "Ich bin höflich. Ich hab eine MATTE hingelegt."], ["filch", "Und wer nicht abtritt, der wird höflich ANGEBRÜLLT."]])
	g.control_lock = false
	ui.tip("Steht ein Gast auf der [b]Matte[/b]: sofort [b]%s[/b] – „FÜSSE ABTRETEN!“ Wer durchrutscht, hinterlässt [b]Schlamm[/b], und den darfst du wischen." % taste("interact"), 9.0)
	var st := { "gut": 0, "durch": 0, "da": null, "wisch": 0 }
	var schlamm: Array = []
	var it: Dictionary = g.add_interact({ "pos": MATTE, "r": 4.6, "who": "filch", "immer": true, "label": "„FÜSSE ABTRETEN!“", "sound": "whoosh", "cond": func(): return st.da != null, "on_done": func():
		var n: Npc = st.da
		if n == null or not is_instance_valid(n):
			return
		st.da = null
		st.gut += 1
		n.set_meta("sauber", true)
		var rest: Array = n.path.duplicate()
		n.path = []
		g.bubble(g.filch, ["FÜSSE! ABTRETEN!", "SCHUHE! MATTE! JETZT!", "HALT! Sohle zeigen!", "Links! Rechts! UND NOCH MAL!"].pick_random(), 1.4, 2.1)
		g.bubble(n, ["Oh! Pardon!", "Quelle horreur!", "Da. Ist sauber.", "Bei uns macht das ein Hauself.", "Mon dieu, dieser Mann!", "Wir haben ein SCHIFF. Wir haben keine Füße."].pick_random(), 2.0, 1.95)
		g.audio.play("mop", -4.0, 1.3)
		g.get_tree().create_timer(0.9).timeout.connect(func(): if is_instance_valid(n): n.go(rest, 1.7)) })
	g.skip_fn = func(): st.gut = GAESTE.size()
	var alle: Array = []
	var raus := 0
	var tk := 0.8
	while st.gut + st.durch < GAESTE.size():
		var dt: float = g.get_process_delta_time()
		if g.state == "play" and not g.control_lock:
			tk -= dt
			if tk <= 0.0 and raus < GAESTE.size():
				var x := randf_range(-0.7, 0.7)
				var n := npc(GAESTE[raus], Vector3(x, 0, -21.6), PI, "student")
				n.look_target = null
				n.go([Vector3(x, 0, -27.0), Vector3(x * 1.6, 0, -40.0), Vector3(randf_range(-1.5, 1.5), 0, -55.0)], lerpf(1.6, 2.7, float(raus) / GAESTE.size()))
				alle.append(n)
				raus += 1
				tk = lerpf(3.0, 1.55, float(raus) / GAESTE.size())
			st.da = null
			alle = alle.filter(func(x): return is_instance_valid(x))
			for n: Npc in alle:
				if n.has_meta("sauber"):
					continue
				var dz: float = n.global_position.z - MATTE.z
				if absf(dz) < 0.85:
					st.da = n
				elif dz <= -0.85:
					n.set_meta("sauber", true)
					st.durch += 1
					g.audio.play("splat", -4.0, 1.2)
					g.bubble(g.filch, ["Zu SPÄT! Alles voll!", "MEIN BODEN!", "Der hat reingetreten! In WAS?!"].pick_random(), 1.6, 2.1)
					for k in 2:
						schlamm.append(n.global_position + Vector3(randf_range(-0.5, 0.5), 0.02, -1.2 - k * 2.0))
			for n in alle:
				if is_instance_valid(n) and n.global_position.z < -53.0:
					n.queue_free()
		ui.set_objective("Lass keinen ohne [b]Füßeabtreten[/b] durch: [b]%d/%d[/b]\n[font_size=16]Durchgerutscht: %d[/font_size]" % [st.gut + st.durch, GAESTE.size(), st.durch])
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	g.remove_interact(it)
	for p: Vector3 in schlamm:
		var kl := HdProps.make("Klecks", p, randf() * TAU, { "scale": 1.3 })
		g.lnode(kl)
		var mk = g.add_marker(p, 1.2)
		g.add_interact({ "pos": p, "r": 1.4, "hold": 1.0, "label": "Schlamm wegwischen", "who": "filch", "sound": "mop", "on_progress": func(v: float): kl.scale = Vector3.ONE * 1.3 * (1.0 - 0.7 * v), "on_done": func():
			st.wisch += 1
			kl.queue_free()
			g.remove_marker(mk) })
	if schlamm.size() > 0:
		g.skip_fn = func(): st.wisch = schlamm.size()
		while st.wisch < schlamm.size():
			ui.set_objective("Wisch den [b]Schlamm[/b] weg: [b]%d/%d[/b]" % [st.wisch, schlamm.size()])
			await g.get_tree().process_frame
		g.skip_fn = Callable()
	ui.set_objective("")
	await g.say([["filch", "Vierundzwanzig Schuhe. Ein ganzes Jahr. Das sind … VIELE."]] if st.durch > 0 else [["filch", "Zwölf Gäste, null Flecken. Das ist internationale Zusammenarbeit."]])
	for n in alle:
		if is_instance_valid(n):
			n.queue_free()
	matte.queue_free()
	g.add_ansehen(5.0 - minf(4.0, st.durch * 0.7), "Empfang der Gäste")
	g.add_sickel(10, "Empfangsdienst")

# ================================================================ 1: Nachtwache am Feuerkelch
const KELCH := Vector3(0.0, 0.0, -31.0)      # Halle, örtlich
const LINIE := 3.0

func step_kelch(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_night()
	_halle("gericht")
	var sockel := HdProps.make("Hocker", H(KELCH), 0.0, { "scale": 1.5 })
	g.lnode(sockel)
	var hoehe: float = sockel.mesh.get_aabb().end.y * 1.5
	var kelch := HdProps.make("Feuerkelch", H(KELCH + Vector3(0, hoehe, 0)), 0.0)
	g.lnode(kelch)
	var feuer := Drache._feuer(46, 0.9, false)
	var pg: ParticleProcessMaterial = feuer.process_material
	(pg.color_ramp as GradientTexture1D).gradient.colors = PackedColorArray([Color(0.8, 0.95, 1.0, 0.9), Color(0.3, 0.6, 1.0, 0.8), Color(0.1, 0.25, 0.9, 0.5), Color(0.05, 0.05, 0.2, 0.0)])
	pg.emission_sphere_radius = 0.16
	g.lnode(feuer)
	feuer.global_position = kelch.global_position + Vector3(0, 0.98, 0)
	var fl := OmniLight3D.new()
	fl.light_color = Color(0.4, 0.65, 1.0)
	fl.light_energy = 4.5
	fl.omni_range = 12.0
	g.lnode(fl)
	fl.global_position = feuer.global_position + Vector3(0, 0.7, 0)
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = LINIE - 0.05
	tm.outer_radius = LINIE + 0.05
	tm.rings = 96
	ring.mesh = tm
	var rm := StandardMaterial3D.new()
	rm.albedo_color = Color(1.0, 0.8, 0.3)
	rm.emission_enabled = true
	rm.emission = Color(1.0, 0.7, 0.2)
	rm.emission_energy_multiplier = 2.2
	ring.material_override = rm
	g.lnode(ring)
	ring.global_position = H(KELCH + Vector3(0, 0.0, 0))
	ring.scale.y = 0.35
	hall.add_collider(KELCH + Vector3(0, 0.8, 0), Vector3(0.8, 1.6, 0.8))
	g.place_actor(g.filch, H(KELCH + Vector3(0.6, 0.05, 4.6)), PI)
	g.place_actor(g.cat, H(KELCH + Vector3(-1.4, 0.05, 4.4)), PI)
	g.set_camera_behind(g.filch)
	ui.show_hud(false)
	await ui.show_card("30. Oktober", "Die Alterslinie", "Wer unter siebzehn ist, kommt nicht an den Kelch. Sagt Dumbledore. Filch sagt: Das wollen wir mal sehen.", 3.6)
	ui.show_hud(true)
	ui.fade(0.0, 0.6)
	var du := npc("g_dumbledore", H(KELCH + Vector3(2.4, 0, 4.0)), -2.4)
	await g.say([["dumbledore", "Nur eine Linie, Argus. Kein Minderjähriger wird sie überschreiten."], ["filch", "Eine LINIE. Auf dem BODEN. Und wer wischt die wieder weg?"],
		["dumbledore", "Halten Sie einfach die Stellung. Es könnte … lustig werden."]])
	du.queue_free()
	ui.tip("Fang jeden ab, der zum Kelch schleicht ([b]%s[/b], nah dran). Wer die [b]Linie[/b] berührt, wird zurückgeschleudert – und hat einen Bart. Den darfst du dann rasieren." % taste("interact"), 9.0)
	g.control_lock = false
	var Q := [["s2", Vector3(-6.0, 0, -8.0), "schleicht", "Ich … suche das Klo!"], ["s5", Vector3(7.0, 0, -20.0), "schleicht", "Ich bin siebzehn! Fast! In vier Jahren!"],
		["fred", Vector3(6.0, 0, -6.0), "rennt", "Alterungstrank! Einen Tropfen! Hat FAST geklappt!"], ["george", Vector3(-6.4, 0, -7.0), "rennt", "Er war’s! Ich bin nur der Schöne!"],
		["s7", Vector3(-7.2, 0, -24.0), "schleicht", "Das ist für einen Freund!"], ["g_neville", Vector3(0.5, 0, -3.0), "schleicht", "Ich wollte nur … Trevor … ist da reingehüpft?"],
		["g_draco", Vector3(7.0, 0, -9.0), "rennt", "Mein Vater ist im Schulrat!"], ["s4", Vector3(-3.0, 0, -4.0), "rennt", "Ich wollte ihn nur ANFASSEN!"]]
	var st := { "weg": 0, "fang": 0, "bart": 0 }
	g.skip_fn = func(): st.weg = Q.size()
	var leute: Array = []
	var kommt := 0
	var tk := 1.5
	while st.weg < Q.size():
		var dt: float = g.get_process_delta_time()
		if g.state == "play" and not g.control_lock:
			tk -= dt
			if kommt < Q.size() and (tk <= 0.0 or kommt == st.weg):
				var q: Array = Q[kommt]
				kommt += 1
				tk = 7.0 - kommt * 0.35
				var n: Npc = hall._npc(q[0], q[1], 0.0, "student")
				n.look_target = null
				var v: float = 1.25 if q[2] == "schleicht" else 2.35
				n.go([H(KELCH)], v)
				g.bubble(n, "Psst!" if v < 2.0 else "JETZT!", 1.3, 1.95)
				var e := { "n": n, "an": true, "it": null }
				e.it = g.add_interact({ "pos": func(): return n.global_position if is_instance_valid(n) else Vector3(0, -900, 0), "r": 2.0, "who": "any", "label": "Erwischt!", "sound": "alert", "on_done": func():
					if not e.an:
						return
					e.an = false
					st.weg += 1
					st.fang += 1
					g.bubble(g.active, ["HAB ICH DICH!", "Ausweis! Bart! Falte! NICHTS!", "Und WIE alt sind wir denn?!"].pick_random() if g.active == g.filch else "FAUCH!", 1.8, 2.1 if g.active == g.filch else 0.8)
					g.bubble(n, q[3], 2.6, 1.95)
					_heim(n, q[1]) })
				leute.append(e)
			for e in leute:
				if not e.an:
					continue
				var n: Npc = e.n
				var d := n.global_position - H(KELCH)
				d.y = 0
				if d.length() < LINIE + 0.25:      # Die Linie macht, was sie soll
					e.an = false
					st.weg += 1
					st.bart += 1
					g.audio.play("whoosh", 2.0, 0.8)
					g.audio.play("splat", -2.0, 0.7)
					n.path = []
					var bart := HdProps.make("Falscher_Bart", Vector3(0, 1.50 * n.head_h / 1.95, 0.10), 0.0)
					n.add_child(bart)
					var hin := n.global_position + d.normalized() * 4.2
					var tw := n.create_tween()
					tw.tween_method(func(k: float): n.global_position = n.global_position.lerp(hin, 0.18) if k < 1.0 else hin, 0.0, 1.0, 0.7)
					g.bubble(n, "Ich hab einen BART?! … Steht mir.", 2.6, 1.95)
					g.get_tree().create_timer(2.4).timeout.connect(func(): if is_instance_valid(n): _heim(n, Vector3(0, 0, -2.5)))
		ui.set_objective("Halt die [b]Schüler[/b] vom Kelch fern: [b]%d/%d[/b]\n[font_size=16]Erwischt: %d · Bärte: %d[/font_size]" % [st.weg, Q.size(), st.fang, st.bart])
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	for e in leute:
		g.remove_interact(e.it)
	ui.set_objective("")
	# Der Letzte ist kein Schüler
	await g.wait(1.0)
	g.cine_begin()
	g.place_actor(g.filch, H(KELCH + Vector3(-3.6, 0.05, 2.2)), 1.2)
	g.place_actor(g.cat, H(KELCH + Vector3(-4.5, 0.05, 1.6)), 1.2)
	for e in leute:
		if is_instance_valid(e.n):
			e.n.queue_free()
	var mo: Npc = hall._npc("g_moody", Vector3(3.4, 0, -25.0), PI, "adult")
	mo.look_target = null
	mo.go([H(KELCH + Vector3(0.9, 0, 0.5))], 1.5)
	g.cine_shot(H(KELCH + Vector3(-5.4, 1.8, 4.6)), H(KELCH + Vector3(0.4, 1.3, 0.4)), 48.0)
	await g.cine_wait(3.6)
	g.audio.play("paper", 0.0)
	fl.create_tween().tween_property(fl, "light_energy", 9.0, 0.3)
	mo.face_point(g.filch.global_position)
	await ui.say([["moody", "Nur eine Kontrolle, Filch. IMMER WACHSAM!"], ["filch", "Abend, Professor. Endlich mal einer mit DISZIPLIN."],
		["moody", "Sie haben nichts gesehen."], ["filch", "Ich sehe NIE was, Professor. Das sagt jeder."], ["erzaehler", "Mrs. Norris hat alles gesehen. Aber Mrs. Norris wird ja nie gefragt."]])
	g.control_lock = true
	mo.go([H(Vector3(2.0, 0, -4.0))], 1.6)
	await ui.fade(1.0, 0.8)
	await ui.show_card("Am nächsten Abend", "Der Kelch spuckt vier Namen aus", "Krum. Delacour. Diggory.\nUnd: Harry Potter.\n\n[i]Filch, aus der letzten Reihe: „DER HAT KEINEN ZETTEL!“[/i]", 5.0)
	mo.queue_free()
	g.cine_end()
	for x in [sockel, kelch, feuer, fl, ring]:
		x.queue_free()
	_halle_weg()
	g.add_ansehen(2.0 + st.fang * 0.6, "%d Schummler erwischt" % st.fang)
	g.add_sickel(10, "Nachtzuschlag")

func _heim(n: Npc, p: Vector3) -> void:
	n.go([H(p)], 2.6)
	g.get_tree().create_timer(5.5).timeout.connect(func(): if is_instance_valid(n): n.queue_free())

# ================================================================ 2: Feuerwehr
const NEST := Vector3(113.0, Grounds.Y, 38.0)      # freie Fläche südlich der Tribünentürme
const ZUBER := Vector3(94.8, Grounds.Y, 40.5)
const BRAND := [Vector3(103.0, 0, 30.6), Vector3(106.5, 0, 45.5), Vector3(97.5, 0, 34.5), Vector3(109.0, 0, 31.0), Vector3(104.0, 0, 38.5), Vector3(98.0, 0, 45.6)]

func step_drache(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	var Y := Grounds.Y
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_day()
	fresh_place(Vector3(95.5, Y, 33.0), 1.35)
	g.control_lock = true
	var dr := Drache.new()
	g.lnode(dr)
	dr.setup(g, NEST, -PI / 2)
	dr.ziel = func(): return g.filch.global_position
	dr.wach = false
	var koll := g.castle as Castle
	koll.add_box_collider({ "minX": NEST.x - 1.7, "maxX": NEST.x + 4.2, "minZ": NEST.z - 1.7, "maxZ": NEST.z + 4.4, "top": Y + 3.0, "bottom": Y }, true, 5)
	var deko: Array = [dr]
	for i in 5:
		var ei := HdProps.make("Goldenes_Ei", NEST + Vector3(-2.3 + 0.35 * cos(i * 1.3), 0.02, 0.5 * sin(i * 1.3)), i * 1.0, { "scale": 1.0 if i == 0 else 0.85 })
		g.lnode(ei)
		if i > 0:
			for k in ei.mesh.get_surface_count():
				ei.set_surface_override_material(k, HdProps.material("Drache_Horn"))
		deko.append(ei)
	var nest := HdProps.make("Strohhaufen", NEST + Vector3(-2.3, -0.12, 0), 0.4, { "scale": 1.0 })
	g.lnode(nest)
	deko.append(nest)
	var zu := HdProps.make("Wasserzuber", ZUBER, 0.0, { "scale": 1.25 })
	g.lnode(zu)
	deko.append(zu)
	ui.show_hud(false)
	await ui.show_card("24. November", "Die erste Aufgabe", "Vier Champions. Vier Drachen. Ein Eimer.", 3.2)
	ui.show_hud(true)
	g.cine_begin()
	ui.fade(0.0, 0.6)
	await g.cine_move(NEST + Vector3(-9.0, 1.2, -5.0), NEST + Vector3(0, 2.6, 0), NEST + Vector3(-7.5, 2.0, 4.0), NEST + Vector3(-1.5, 3.2, 0), 3.8, 58.0, 48.0)
	await ui.say([["filch", "Das ist ein DRACHE."], ["filch", "Warum ist da ein DRACHE auf dem SPORTPLATZ?"], ["erzaehler", "Ludo Bagman, Ministerium: „Keine Sorge! Wir haben jemanden für die Sicherheit!“"], ["filch", "Gut. Wen?"], ["erzaehler", "Man drückt Filch einen Eimer in die Hand."]])
	g.cine_end()
	g.set_camera_behind(g.filch)
	ui.tip("Eimer am [b]Zuber[/b] füllen, zum [b]Feuer[/b], löschen. Der Drache dreht den Kopf zu dir, [b]holt Luft[/b] – dann [b]seitlich weg[/b]!", 10.0)
	var st := { "voll": false, "aus": 0, "n": 0 }
	var eimer := _eimer_an()
	var feuer := {}
	var losch := func(i: int):
		if not feuer.has(i):
			return
		var f: Dictionary = feuer[i]
		feuer.erase(i)
		g.remove_interact(f.it)
		g.remove_marker(f.mk)
		(f.p as GPUParticles3D).emitting = false
		f.l.queue_free()
		g.get_tree().create_timer(1.4).timeout.connect(func(): if is_instance_valid(f.p): f.p.queue_free())
	var zuend := func(i: int):
		if feuer.has(i):
			return
		var p: Vector3 = BRAND[i]
		p.y = Y
		var f := Drache._feuer(60, 1.1, false)
		g.lnode(f)
		f.global_position = p + Vector3(0, 0.35, 0)
		(f.process_material as ParticleProcessMaterial).emission_sphere_radius = 0.75
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.5, 0.15)
		l.light_energy = 3.5
		l.omni_range = 7.0
		g.lnode(l)
		l.global_position = p + Vector3(0, 1.2, 0)
		var mk = g.add_marker(p, 2.6)
		var it: Dictionary = g.add_interact({ "pos": p, "r": 2.2, "who": "filch", "label": "Löschen!", "sound": "splat", "cond": func(): return st.voll, "on_done": func():
			st.voll = false
			st.aus += 1
			_eimer_voll(eimer, false)
			g.audio.play("roecheln", -8.0, 2.2)
			g.bubble(g.filch, ["AUS! Und BLEIB aus!", "Tausend Jahre Holzbühne. Und dann DRACHEN.", "Wer hat das GENEHMIGT?!", "Ich bin HAUSMEISTER, kein Seemann!", "Noch eins! Wo kommt das alles her?! … Ach ja."].pick_random(), 2.0, 2.1)
			losch.call(i) })
		feuer[i] = { "p": f, "l": l, "mk": mk, "it": it }
	for i in [0, 1, 4]:
		zuend.call(i)
	var zi: Dictionary = g.add_interact({ "pos": ZUBER, "r": 1.9, "who": "filch", "hold": 0.7, "immer": true, "label": "Eimer füllen", "sound": "splat", "cond": func(): return not st.voll, "on_done": func():
		st.voll = true
		_eimer_voll(eimer, true) })
	dr.gespien.connect(func(_von, _r):
		for i in BRAND.size():
			if feuer.size() < 4 and dr.im_strahl(Vector3(BRAND[i].x, Y, BRAND[i].z)):
				zuend.call(i))
	dr.wach = true
	g.control_lock = false
	g.skip_fn = func(): st.aus = 6
	g.ko_ort = Vector3(94.5, Y, 36.0)
	var getroffen := -9.0
	var nach := 6.0
	while st.aus < 6:
		var dt: float = g.get_process_delta_time()
		if g.state == "play" and not g.control_lock:
			dr.wut = 0.9 + st.aus * 0.05
			nach -= dt
			if nach <= 0.0 and feuer.size() < 3 and st.aus + feuer.size() < 7:      # Funkenflug
				nach = 6.0
				zuend.call(range(BRAND.size()).filter(func(i): return not feuer.has(i)).pick_random())
			if dr.phase == "speit" and dr.pt > 0.2 and dr.im_strahl(g.filch.global_position) and g.t - getroffen > 1.6:
				getroffen = g.t
				g.hurt(11.0, "HEISS! HEISS! HEISS!")
				if st.voll:
					st.voll = false
					_eimer_voll(eimer, false)
					g.bubble(g.filch, "Das Wasser ist VERDAMPFT!", 1.8, 2.1)
		ui.set_objective("[b]%s[/b]\nGelöscht: [b]%d/6[/b]%s" % ["Zum Feuer!" if st.voll else "Eimer am Zuber füllen", st.aus, "   [color=#c0392b][b]Er holt Luft![/b][/color]" if dr.phase == "holt" else ""])
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	ui.set_objective("")
	dr.wach = false
	g.remove_interact(zi)
	for i in feuer.keys():
		losch.call(i)
	g.audio.play("success")
	await g.say([["erzaehler", "Zehntausend Zuschauer jubeln. Harry Potter hat ein goldenes Ei gestohlen. Auf einem Besen."], ["filch", "Und wer hat SECHS FEUER gelöscht?! Hm?! Mit EINEM EIMER?!"],
		["erzaehler", "Das Protokoll vermerkt: „Hausmeister war anwesend.“"], ["filch", "… Und was ist DAS da hinter dem Drachen?"], ["norris", "Mrau."], ["filch", "Ich brauche einen größeren Eimer."]])
	g.control_lock = true
	await ui.fade(1.0, 0.7)
	(eimer as Node).queue_free()
	for x in deko:
		if is_instance_valid(x):
			x.queue_free()
	for b in koll.find_children("*", "StaticBody3D", true, false):      # Drachen-Kasten wieder weg
		if (b as Node3D).global_position.distance_to(NEST + Vector3(1.25, 1.5, 1.35)) < 0.4:
			b.queue_free()
	g.add_ansehen(6.0, "Sechs Feuer gelöscht")
	g.add_sickel(15, "Feuerwehr (Aushilfe)")

func _eimer_an() -> Node3D:
	var h: Node3D = Duel.stab_an(g.filch)
	for c in h.get_children():
		c.queue_free()
	var e := HdProps.make("Eimer", Vector3(0, -0.36, 0.05), 0.0)
	h.add_child(e)
	h.set_meta("leer", e)
	var v := HdProps.make("Eimer_Wasser", Vector3(0, -0.36, 0.05), 0.0)
	h.add_child(v)
	v.visible = false
	h.set_meta("voll", v)
	return h

func _eimer_voll(h: Node3D, an: bool) -> void:
	(h.get_meta("voll") as Node3D).visible = an

# ================================================================ 3: Weihnachtsball
func step_ball(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_night()
	_halle("gericht")
	var deko: Array = []
	var gm := HdProps.make("Grammophon", H(Vector3(-6.2, 0.86, -35.5)), 0.7, { "scale": 1.5 })
	g.lnode(gm)
	var gt := HdProps.make("Haustisch", H(Vector3(-6.2, 0, -35.5)), PI / 2, { "size": Vector3(1.4, 0.86, 0.8) })
	g.lnode(gt)
	var bt := HdProps.make("Haustisch", H(Vector3(6.2, 0, -35.0)), PI / 2, { "size": Vector3(2.2, 0.86, 0.9) })
	g.lnode(bt)
	var bo := HdProps.make("Bowle", H(Vector3(6.2, 0.86, -35.0)), 0.3, { "scale": 1.4 })
	g.lnode(bo)
	deko += [gm, gt, bt, bo]
	ui.show_hud(false)
	await ui.show_card("25. Dezember", "Der Weihnachtsball", "Dienstanweisung: Aufsicht. Kein Tanzen. Kein Trinken. Kein Lächeln. (Filch hat sie selbst geschrieben.)", 3.8)
	ui.show_hud(true)
	# Paare drehen sich
	var P := [["g_harry", "g_cho"], ["g_krum", "g_hermine"], ["g_cedric", "g_ginny"], ["fred", "s1"], ["g_neville", "g_luna"], ["g_dumbledore", "g_mcgonagall"]]
	var paare: Array = []
	for i in P.size():
		var k := Node3D.new()
		g.lnode(k)
		var a := TAU * i / P.size()
		k.global_position = H(Vector3(cos(a) * 3.3, 0, -26.0 + sin(a) * 4.2))
		var zwei: Array = []
		for j in 2:
			var n: Npc = hall._npc(P[i][j], hall.root.to_local(k.global_position) + Vector3(0, 0, -0.36 + j * 0.72), 0.0 if j == 0 else PI, "adult" if i == 5 else "student")
			n.manual = true
			n.look_target = null
			zwei.append(n)
		paare.append({ "a": a, "n": zwei })
	var tanz := { "an": true, "t": 0.0 }
	var tick := func():
		var dt: float = g.get_process_delta_time()
		tanz.t += dt
		for q in paare:
			var a: float = q.a + tanz.t * 0.28
			var m := H(Vector3(cos(a) * 3.6, 0, -26.0 + sin(a) * 4.6))
			var dreh: float = tanz.t * 1.5 + q.a * 3.0
			for j in 2:
				var n: Npc = q.n[j]
				if is_instance_valid(n):
					var s := 1.0 if j == 0 else -1.0
					n.global_position = m + Vector3(sin(dreh), 0, cos(dreh)) * 0.36 * s + Vector3(0, 0.035 * absf(sin(tanz.t * 3.4)), 0)
					n.yaw = dreh + (PI if j == 0 else 0.0)
					n.rotation.y = n.yaw
	g.get_tree().process_frame.connect(tick)
	g.level_root.tree_exiting.connect(func(): if g.get_tree() and g.get_tree().process_frame.is_connected(tick): g.get_tree().process_frame.disconnect(tick))
	g.place_actor(g.filch, H(Vector3(4.4, 0.05, -33.4)), PI)
	g.place_actor(g.cat, H(Vector3(5.2, 0.05, -32.6)), PI)
	g.cine_begin()
	g.cat_pinned = true
	ui.fade(0.0, 0.8)
	await g.cine_move(H(Vector3(0, 5.2, -10.0)), H(Vector3(0, 1.0, -28.0)), H(Vector3(-1.0, 2.0, -17.0)), H(Vector3(0, 1.2, -27.0)), 5.0, 60.0, 50.0)
	g.cine_end()
	g.cat_pinned = false
	g.set_camera_behind(g.filch)
	g.control_lock = false
	await g.say([["filch", "Sechs Paare. Null Abstand. Aber die BOWLE, die ist MEINE Verantwortung."], ["filch", "Irgendwer kippt da was rein. Irgendwer IMMER."]])
	ui.tip("Bewach die [b]Bowle[/b]. Die meisten wollen nur trinken. Wer eine [b]Flasche[/b] zieht, wird erwischt ([b]%s[/b]) – [b]bevor[/b] er kippt." % taste("interact"), 9.0)
	var BO := Vector3(5.0, 0, -35.0)
	var GA := [["s0", false], ["george", true], ["g_draco", false], ["s6", true], ["percy", false], ["fred", true], ["g_fleur", false], ["g_slughorn", true]]
	var st := { "n": 0, "gut": 0, "gift": 0, "falsch": 0 }
	g.skip_fn = func(): st.n = GA.size()
	for i in GA.size():
		if st.n >= GA.size():
			break
		var boese: bool = GA[i][1]
		var n: Npc = hall._npc(GA[i][0], Vector3(2.0, 0, -30.0), PI, "adult" if GA[i][0] in ["percy", "g_slughorn"] else "student")
		n.look_target = null
		n.go([H(BO + Vector3(0, 0, randf_range(-0.6, 0.6)))], 1.5)
		var e := { "fertig": false, "zieht": false }
		var fl := HdProps.make("Phiole_Blut", Vector3(0.28, 1.15, 0.22), 0.0, { "scale": 2.0 })
		n.add_child(fl)
		fl.name = "Flasche"
		fl.visible = false
		var it: Dictionary = g.add_interact({ "pos": func(): return n.global_position if is_instance_valid(n) else Vector3(0, -900, 0), "r": 2.2, "who": "filch", "label": "„FINGER WEG!“", "sound": "alert", "on_done": func():
			if e.fertig:
				return
			e.fertig = true
			if e.zieht:
				st.gut += 1
				g.bubble(n, ["Das ist … Vitaminsaft!", "Hey! Der war TEUER!", "Nur ein Schlückchen Reife, Argus!"].pick_random(), 2.2, 1.95)
				g.add_sickel(1, "Flasche beschlagnahmt")
			else:
				st.falsch += 1
				g.bubble(n, ["Ich wollte nur TRINKEN!", "Bitte?!", "Ich beschwere mich!"].pick_random(), 2.2, 1.95) })
		var tt := 0.0
		var zug := randf_range(0.6, 1.4)
		while not e.fertig and st.n < GA.size():
			var dt: float = g.get_process_delta_time()
			if g.state == "play" and not g.control_lock:
				if n.arrived():
					tt += dt
					n.face_point(bo.global_position)
				if boese and tt > zug and not e.zieht:
					e.zieht = true
					fl.visible = true
					g.audio.play("clank", -14.0, 1.8)
				if tt > zug + (1.7 if boese else 1.2):
					e.fertig = true
					if boese:
						st.gift += 1
						g.audio.play("splat", -4.0, 1.4)
						g.bubble(n, "Prost, Hogwarts!", 2.0, 1.95)
			ui.set_objective("Bewach die [b]Bowle[/b]: [b]%d/%d[/b]\n[font_size=16]Flaschen erwischt: %d · Umdrehungen: %d · Unschuldige angebrüllt: %d[/font_size]" % [i + 1, GA.size(), st.gut, st.gift, st.falsch])
			await g.get_tree().process_frame
		g.remove_interact(it)
		fl.visible = false
		if st.n < GA.size():
			st.n = i + 1
		n.go([H(Vector3(2.0, 0, -14.0))], 1.8)
		g.get_tree().create_timer(7.0).timeout.connect(func(): if is_instance_valid(n): n.queue_free())
	g.skip_fn = Callable()
	ui.set_objective("")
	if st.gift >= 2:
		await g.say([["filch", "Professor Trelawney tanzt mit einem Ritter. Der Ritter ist LEER."], ["filch", "Na gut. Ich hab nichts gesehen."]])
	# Alle weg. Das Grammophon spielt noch.
	g.control_lock = true
	await ui.fade(1.0, 1.0)
	tanz.an = false
	g.get_tree().process_frame.disconnect(tick)
	for q in paare:
		for n in q.n:
			n.queue_free()
	await ui.show_card("Zwei Uhr nachts", "", "Alle sind weg. Das Grammophon spielt noch.", 2.8)
	var M := H(Vector3(0, 0.02, -26.0))
	g.place_actor(g.filch, M, PI)
	g.place_actor(g.cat, M + Vector3(0, 0, -1.0), 0.0)
	g.cine_begin()
	g.cat_pinned = true
	g.cine_shot(M + Vector3(-3.6, 1.5, 3.4), M + Vector3(0, 0.95, -0.4), 46.0)
	ui.fade(0.0, 1.0)
	await ui.say([["filch", "Tja, meine Süße. Boden fegen. Tische rücken."], ["norris", "Mrau?"], ["filch", "… Was? Nein. Ich tanze nicht. Ich hab seit 1961 nicht mehr getanzt."], ["norris", "Mrau."], ["filch", "… Nur ein Lied."]])
	g.control_lock = true
	var kreis := { "t": 0.0, "an": true }
	var walzer := func():
		if not kreis.an or not is_instance_valid(g.filch):
			return
		kreis.t += g.get_process_delta_time()
		var a: float = kreis.t * 0.9
		var m := M + Vector3(cos(a) * 1.3, 0, sin(a) * 1.3)
		var dreh: float = -kreis.t * 1.7
		g.filch.global_position = m + Vector3(0, 0.03 * absf(sin(kreis.t * 3.4)), 0)
		g.filch.yaw = dreh
		g.cat.global_position = m + Vector3(sin(dreh), 0, cos(dreh)) * 0.75 + Vector3(0, 0.10 * absf(sin(kreis.t * 3.4)), 0)
		g.cat.yaw = dreh + PI
		if g.in_cine:
			g.cine_shot(M + Vector3(sin(kreis.t * 0.12 - 0.8) * 5.0, 1.55, cos(kreis.t * 0.12 - 0.8) * 5.0), m + Vector3(0, 0.95, 0), 44.0)
	g.get_tree().process_frame.connect(walzer)
	var fehl := 0
	for runde in 2:
		fehl += await _schwingen(["Eins, zwei, drei …", "… und drehen!"][runde], 6 + runde * 3, 0)
	kreis.an = false
	g.get_tree().process_frame.disconnect(walzer)
	await ui.say([["filch", "Du führst.", ], ["norris", "Prrrr."]] if fehl > 3 else [["filch", "Wir haben’s noch drauf, was?"], ["norris", "Prrrr."]])
	await ui.say([["erzaehler", "In der Tür steht Professor McGonagall. Sie sagt nichts. Sie macht die Tür ganz leise wieder zu."]])
	g.control_lock = true
	await ui.fade(1.0, 1.4)
	g.cat_pinned = false
	g.cine_end()
	for x in deko:
		x.queue_free()
	_halle_weg()
	if st.gift == 0:
		g.erfolge.gib("bowle", true)
	g.add_ansehen(4.0 + st.gut * 0.6 - st.falsch * 0.5, "Ballaufsicht")
	g.add_sickel(12, "Weihnachtsgeld (diesmal echt)")
	w["walzer"] = true

# ================================================================ 4: Das Labyrinth
const LAB := Vector3(-300.0, Grounds.Y, 200.0)
const NZ := 9                  # Zellen je Seite (ungerade)
const ZW := 3.4                # Zellenbreite

var lab_offen := {}

func _lab(p: Vector2i) -> Vector3:
	return LAB + Vector3((p.x - NZ / 2) * ZW, 0, -p.y * ZW)

func _bau_labyrinth(rng: RandomNumberGenerator) -> Dictionary:
	var wurzel := Node3D.new()
	wurzel.name = "Labyrinth"
	g.lnode(wurzel)
	var offen := {}
	var da := { Vector2i(NZ / 2, 0): true }
	var stapel := [Vector2i(NZ / 2, 0)]
	while not stapel.is_empty():
		var c: Vector2i = stapel.back()
		var frei := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].filter(func(d): return not da.has(c + d) and (c + d).x >= 0 and (c + d).y >= 0 and (c + d).x < NZ and (c + d).y < NZ)
		if frei.is_empty():
			stapel.pop_back()
			continue
		var n: Vector2i = c + frei[rng.randi() % frei.size()]
		da[n] = true
		offen["%s%s" % [c, n]] = true
		offen["%s%s" % [n, c]] = true
		stapel.append(n)
	for k in 9:                # ein paar Rundwege, damit man nicht nur Sackgassen läuft
		var c := Vector2i(rng.randi_range(1, NZ - 2), rng.randi_range(1, NZ - 2))
		var n: Vector2i = c + [Vector2i(1, 0), Vector2i(0, 1)][k % 2]
		offen["%s%s" % [c, n]] = true
		offen["%s%s" % [n, c]] = true
	var xf: Array = []
	var wand := func(m: Vector3, quer: bool):
		var laenge := ZW + 0.7
		for e in 2:
			for s in 4:
				var u := (s + 0.5) / 4.0 - 0.5
				var q := m + (Vector3(u * laenge, 0, 0) if quer else Vector3(0, 0, u * laenge)) + Vector3(0, e * 1.35, 0)
				xf.append(Transform3D(Basis(Vector3.UP, (0.0 if quer else PI / 2) + (PI if (s + e) % 2 else 0.0)) * Basis.from_scale(Vector3(laenge / 4.0 * 1.15, 2.6, 1.15)), q))
		var h := Vector3(laenge / 2, 0, 0.36) if quer else Vector3(0.36, 0, laenge / 2)
		g.castle.add_box_collider({ "minX": m.x - h.x, "maxX": m.x + h.x, "minZ": m.z - h.z, "maxZ": m.z + h.z, "top": LAB.y + 3.0, "bottom": LAB.y }, true, 5)
	for x in NZ:
		for y in NZ:
			var c := Vector2i(x, y)
			if x < NZ - 1 and not offen.has("%s%s" % [c, c + Vector2i(1, 0)]):
				wand.call(_lab(c) + Vector3(ZW / 2, 0, 0), false)
			if y < NZ - 1 and not offen.has("%s%s" % [c, c + Vector2i(0, 1)]):
				wand.call(_lab(c) + Vector3(0, 0, -ZW / 2), true)
			if x == 0:
				wand.call(_lab(c) + Vector3(-ZW / 2, 0, 0), false)
			if x == NZ - 1:
				wand.call(_lab(c) + Vector3(ZW / 2, 0, 0), false)
			if y == 0 and x != NZ / 2:
				wand.call(_lab(c) + Vector3(0, 0, ZW / 2), true)
			if y == NZ - 1:
				wand.call(_lab(c) + Vector3(0, 0, -ZW / 2), true)
	wurzel.add_child(HdPlants.many("Hecke", xf.map(func(q: Transform3D): return Transform3D(q.basis, q.origin)), { "bright": 0.7 }))
	var boden := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(120, 120)
	boden.mesh = pm
	boden.material_override = HdMat.surf("grass", Color(0.16, 0.22, 0.09))
	wurzel.add_child(boden)
	boden.global_position = LAB + Vector3(0, 0, -10)
	g.castle.add_box_collider({ "minX": LAB.x - 60, "maxX": LAB.x + 60, "minZ": LAB.z - 70, "maxZ": LAB.z + 50, "top": LAB.y, "bottom": LAB.y - 1.0 }, true, 5)
	return { "node": wurzel, "offen": offen }

func _lab_weg(offen: Dictionary, a: Vector2i, b: Vector2i) -> Array:
	var von := { a: a }
	var q := [a]
	while not q.is_empty():
		var c: Vector2i = q.pop_front()
		if c == b:
			break
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if not von.has(n) and offen.has("%s%s" % [c, n]):
				von[n] = c
				q.append(n)
	var r: Array = []
	var c := b
	while c != a and von.has(c):
		r.push_front(c)
		c = von[c]
	return r

func step_labyrinth(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_night()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1995
	var L := _bau_labyrinth(rng)
	lab_offen = L.offen
	var S := _lab(Vector2i(NZ / 2, 0)) + Vector3(0, 0, 5.0)
	var kan := HdProps.make("Kanone", S + Vector3(3.4, 0, 0.6), PI - 0.5, { "scale": 1.1 })
	g.lnode(kan)
	for i in 2:
		var lp := HdProps.make("Laternenpfahl", S + Vector3(-2.6 + 5.2 * i, 0, -3.0), 0.0)
		(L.node as Node3D).add_child(lp)
		lp.global_position = S + Vector3(-2.6 + 5.2 * i, 0, -3.0)
		var ol := OmniLight3D.new()
		ol.light_color = Color(1.0, 0.75, 0.45)
		ol.light_energy = 4.0
		ol.omni_range = 12.0
		(L.node as Node3D).add_child(ol)
		ol.global_position = lp.global_position + Vector3(0, 2.9, 0)
	g.place_actor(g.filch, S + Vector3(2.4, 0.05, 1.4), PI)
	g.place_actor(g.cat, S + Vector3(1.4, 0.05, 1.8), PI)
	g.set_camera_behind(g.filch)
	var champ: Array = []
	for e in [["g_harry", -1.6], ["g_cedric", -0.5], ["g_krum", 0.6], ["g_fleur", 1.7]]:
		var n := npc(e[0], S + Vector3(e[1] - 1.2, 0, -0.6), PI, "student")
		n.look_target = null
		champ.append(n)
	var du := npc("g_dumbledore", S + Vector3(-3.4, 0, 1.2), 1.6)
	ui.show_hud(false)
	await ui.show_card("24. Juni", "Die dritte Aufgabe", "Ein Labyrinth. Sechs Meter hoch. Keiner hat Filch gefragt, wer die Hecken schneidet.", 3.6)
	g.cine_begin()
	g.cat_pinned = true
	g.cine_shot(S + Vector3(6.4, 1.8, 3.6), S + Vector3(0.6, 1.1, -0.4), 52.0)
	ui.fade(0.0, 0.7)
	await ui.say([["dumbledore", "Die Champions beginnen beim Signal der Kanone. Ich zähle bis drei. Mr. Filch, wenn ich „drei“ sage, dann –"]])
	g.control_lock = true
	await g.cine_wait(0.4)
	g.audio.play("splat", 6.0, 0.3)
	g.audio.play("clank", 4.0, 0.4)
	g.cam_shake = 0.8
	var rauch := Drache._feuer(40, 1.4, true)
	g.lnode(rauch)
	rauch.global_position = kan.global_position + Vector3(0, 1.3, 0) + Vector3(sin(PI - 0.5), 0.25, cos(PI - 0.5)) * 1.3
	rauch.rotation = Vector3(-0.22, PI - 0.5, 0)
	rauch.one_shot = true
	rauch.explosiveness = 0.9
	await g.cine_wait(1.3)
	await ui.say([["dumbledore", "– dann zünden Sie."], ["filch", "Sie haben „drei“ gesagt."], ["dumbledore", "… Nun denn."]])
	g.control_lock = true
	for n in champ:
		n.go([S + Vector3(0, 0, -4.0), S + Vector3(0, 0, -9.0)], 3.2)
	await g.cine_wait(2.4)
	await ui.fade(1.0, 0.7)
	for n in champ:
		n.queue_free()
	du.queue_free()
	g.cine_end()
	g.cat_pinned = false
	await ui.show_card("Eine Stunde später", "", "Rote Funken über den Hecken. Jemand muss die Leute wieder herausholen. Rate, wer.", 3.0)
	g.place_actor(g.filch, S + Vector3(0, 0.05, -0.5), PI)
	g.place_actor(g.cat, S + Vector3(0.8, 0.05, 0), PI)
	g.set_camera_behind(g.filch)
	ui.fade(0.0, 0.7)
	await g.say([["filch", "Ich hasse Hecken. Hecken sind Wälder, die sich für Wände halten."], ["norris", "Mrau!"], ["filch", "DU riechst sie? Brave Süße. Dann geh voraus."]])
	g.control_lock = false
	ui.tip("Mrs. Norris wittert die Verlorenen: [b]Pfotenabdrücke[/b] glimmen auf dem Weg zum Nächsten. Achtung vor den [b]Irrlichtern[/b] – sie saugen Puste und Leben.", 9.0)
	var ZIEL := [Vector2i(1, 4), Vector2i(NZ - 2, 6), Vector2i(NZ / 2, NZ - 1)]
	var st := { "i": 0, "v": false }
	var irr: Array = []
	for k in 4:
		var li := OmniLight3D.new()
		li.light_color = Color(0.45, 0.8, 1.0)
		li.light_energy = 2.2
		li.omni_range = 4.5
		(L.node as Node3D).add_child(li)
		var ku := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.09
		sm.height = 0.18
		ku.mesh = sm
		ku.material_override = HdProps.material("Glut_Blau")
		li.add_child(ku)
		var c := Vector2i(rng.randi_range(0, NZ - 1), rng.randi_range(2, NZ - 1))
		li.global_position = _lab(c) + Vector3(0, 1.2, 0)
		irr.append({ "l": li, "c": c, "w": [], "cd": 0.0 })
	var pfoten: Array = []
	for i in ZIEL.size():
		st.v = false
		var zp := _lab(ZIEL[i])
		var n: Npc = null
		var pok: Node3D = null
		if i < 2:
			n = npc(["g_fleur", "g_krum"][i], zp + Vector3(0.5, 0, -0.4), 0.0, "student")
			n.rig.idle_type = "look"
		else:
			pok = HdProps.make("Haustisch", zp, 0.0, { "size": Vector3(0.6, 0.9, 0.6) })
			g.lnode(pok)
		var it: Dictionary = g.add_interact({ "pos": zp, "r": 1.9, "who": "any", "label": ["Fleur Delacour finden", "Viktor Krum wecken", "Den leeren Sockel ansehen"][i], "on_done": func(): st.v = true })
		g.skip_fn = func(): st.v = true
		var tk := 0.0
		while not st.v:
			var dt: float = g.get_process_delta_time()
			if g.state == "play" and not g.control_lock:
				tk -= dt
				if tk <= 0.0:
					tk = 1.0
					for q in pfoten:
						if is_instance_valid(q):
							q.queue_free()
					pfoten.clear()
					var hier: Vector3 = g.active.global_position - LAB
					var c0 := Vector2i(clampi(roundi(hier.x / ZW) + NZ / 2, 0, NZ - 1), clampi(roundi(-hier.z / ZW), 0, NZ - 1))
					var vor := _lab(c0)
					for c: Vector2i in _lab_weg(L.offen, c0, ZIEL[i]).slice(0, 3):
						var p := _lab(c)
						for s in 4:
							var m := MeshInstance3D.new()
							var pl := PlaneMesh.new()
							pl.size = Vector2(0.24, 0.24)
							m.mesh = pl
							m.material_override = Prints.material(Prints.pfote(), Color(1.0, 0.8, 0.35, 1.0))
							(L.node as Node3D).add_child(m)
							m.global_position = vor.lerp(p, (s + 0.5) / 4.0) + Vector3(0, 0.04, 0) + (p - vor).normalized().cross(Vector3.UP) * (0.13 if s % 2 else -0.13)
							m.rotation.y = atan2(p.x - vor.x, p.z - vor.z) + PI
							pfoten.append(m)
						vor = p
				for e in irr:            # Irrlichter wandern durch die Gänge und biegen gern zu Filch ab
					e.cd -= dt
					if e.w.is_empty():
						var nb := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].filter(func(d): return L.offen.has("%s%s" % [e.c, e.c + d]))
						if nb.is_empty():
							continue
						nb.sort_custom(func(a, b): return _lab(e.c + a).distance_to(g.filch.global_position) < _lab(e.c + b).distance_to(g.filch.global_position))
						e.c = e.c + (nb[0] if randf() < 0.55 else nb.pick_random())
						e.w = [_lab(e.c) + Vector3(0, 1.2, 0)]
					var li: OmniLight3D = e.l
					li.global_position = li.global_position.move_toward(e.w[0], 1.35 * dt)
					if li.global_position.distance_to(e.w[0]) < 0.05:
						e.w = []
					if e.cd <= 0.0 and li.global_position.distance_to(g.filch.global_position + Vector3(0, 1.2, 0)) < 1.15:
						e.cd = 3.0
						g.audio.play("zischen", -2.0, 1.5)
						g.hurt(9.0, "Ein Irrlicht! Es KITZELT! Böse!")
			ui.set_objective(["Folge den [b]Pfoten[/b]: Finde [b]Fleur[/b] im Labyrinth.", "Einer noch. Finde [b]Krum[/b].", "Und wo ist der [b]Pokal[/b]? Ganz hinten, in der Mitte."][i])
			await g.get_tree().process_frame
		g.skip_fn = Callable()
		g.remove_interact(it)
		ui.set_objective("")
		if i == 0:
			await g.say([["fleur", "Isch bin NISCHT verloren! Isch ’abe misch nur … ausgeru’t. Im Gebüsch."], ["filch", "Raus hier. Und SCHUHE ABTRETEN."]])
		elif i == 1:
			await g.say([["filch", "He. HE! Krum! Aufwachen!"], ["krum", "… Vo ist … Moody? Er hat …"], ["filch", "Professor Moody ist ein ANSTÄNDIGER Mann. Der tritt sich die Füße ab."], ["norris", "FAUCH."]])
		else:
			await g.say([["filch", "Leer. Kein Pokal. Kein Potter. Kein Diggory."], ["norris", "…"], ["filch", "Was hast du? Du zitterst ja."]])
		if n:
			n.go([zp + Vector3(0, 0, 0.6)], 1.0)
			g.get_tree().create_timer(3.0).timeout.connect(func(): if is_instance_valid(n): n.queue_free())
	# Ende: kein Witz
	g.control_lock = true
	await ui.fade(1.0, 1.2)
	for q in pfoten:
		if is_instance_valid(q):
			q.queue_free()
	g.place_actor(g.filch, S + Vector3(1.6, 0.05, 1.0), PI + 0.4)
	g.place_actor(g.cat, S + Vector3(2.2, 0.05, 0.6), PI + 0.4)
	g.cine_begin()
	g.cat_pinned = true
	ui.fade(0.0, 1.4)
	await g.cine_move(S + Vector3(0.2, 1.65, -1.6), S + Vector3(1.6, 1.6, 1.0), S + Vector3(0.7, 1.6, -0.5), S + Vector3(1.6, 1.62, 1.0), 6.0, 46.0, 34.0)
	await ui.say([["erzaehler", "Harry Potter kommt zurück. Er hält Cedric Diggory fest. Er lässt ihn nicht los."], ["erzaehler", "Die Musik spielt noch einen Moment weiter. Dann nicht mehr."], ["erzaehler", "Filch nimmt die Mütze ab, die er gar nicht aufhat."]])
	g.control_lock = true
	await ui.fade(1.0, 1.6)
	g.cat_pinned = false
	g.cine_end()
	await _abschied()
	(L.node as Node).queue_free()
	kan.queue_free()

func _abschied() -> void:
	var ui: GameUI = g.ui
	_night()
	g.place_actor(g.filch, Vector3(0.6, 0, -30.0), PI)
	g.place_actor(g.cat, Vector3(1.3, 0, -29.4), PI)
	annex._update_zone()
	var spuren: Array = []
	for i in 16:
		var m := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2(0.13, 0.30)
		m.mesh = pm
		m.material_override = Prints.material(Prints.shoe(), Color(0.16, 0.11, 0.07, 0.9))
		g.lnode(m)
		m.global_position = Vector3((0.13 if i % 2 else -0.13) - 0.4, 0.03, -31.0 - i * 0.7)
		m.rotation.y = PI
		spuren.append(m)
	g.cine_begin()
	g.cat_pinned = true
	g.cine_shot(Vector3(-1.8, 0.7, -27.6), Vector3(0.1, 0.8, -33.0), 50.0)
	ui.fade(0.0, 1.2)
	await g.cine_wait(1.5)
	await ui.say([["filch", "Schlamm. Den ganzen Korridor lang. Von einem, der aus dem Gras kam."], ["norris", "…"], ["filch", "Nein."], ["filch", "Heute nicht. Heute bleibt das liegen."], ["erzaehler", "Er macht das Licht aus. Es ist die einzige Nacht in dreißig Jahren, in der der Boden schmutzig bleibt."]])
	g.control_lock = true
	await ui.fade(1.0, 1.8)
	for m in spuren:
		m.queue_free()
	g.cat_pinned = false
	g.cine_end()
	ui.show_hud(false)
	g.control_lock = true
	w["jahr4"] = true
	g.add_ansehen(6.0, "Jahr 4 überstanden")
	g.add_sickel(20, "Gefahrenzulage")
	g.story_done = true
	await ui.show_card("Ende von Jahr 4", "Filch – Sieben Jahre Hogwarts", "[b]Ansehen:[/b] %d / 100   ·   [b]Konfisziert:[/b] %d   ·   [b]Sickel:[/b] %d\n\n[font_size=20]Nächstes Jahr schickt das Ministerium jemanden, der Regeln noch mehr liebt als Filch.\nSie trägt Rosa.[/font_size]" % [int(g.ansehen), g.conf, g.sickel], 7.0)
	fresh_place(Vector3(0.4, Y0, -62.0), PI)
	g.control_lock = false
