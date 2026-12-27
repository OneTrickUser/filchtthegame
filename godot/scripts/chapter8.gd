# Kapitel 8 – Jahr 5: Dolores Umbridge regiert, und Filch liebt es. Erst. Erlasse aufhängen, eine Wand beschatten,
# Fährmann im Sumpf der Zwillinge, Feuerwerk erschlagen – und am Ende alles wieder abreißen.
class_name Chapter8
extends Chapter7

const TEILE8 := ["Bildungserlasse", "Die Wand, an der nichts ist", "Fährmann im Sumpf", "Das Feuerwerk", "Alles wieder ab", "Freies Spiel"]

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
	var steps := [step_erlasse, step_wand, step_sumpf, step_feuerwerk, step_ab, step_frei]
	for i in range(start, steps.size()):
		g.write_save(8, i)
		g.ko_ort = null
		await steps[i].call(i == start)
		g.ui.set_objective("")

# ================================================================ 0: Bildungserlasse
const ERLASSE := [
	["Nr. 23", "Dolores Umbridge\nist ab sofort\nALLES."],
	["Nr. 24", "Gruppen von mehr als\nzwei Personen sind\nverboten. Das gilt auch\nfür Rüstungen."],
	["Nr. 26", "Lehrer sagen nur noch,\nwofür sie bezahlt werden.\nProfessor Binns darf\nschweigen."],
	["Nr. 27", "Wer den „Klitterer“\nliest, fliegt.\nWer damit den Ofen\nanzündet, auch."],
	["Nr. 29", "Auspeitschen ist wieder\nerlaubt. Formular 29-B,\ndreifach, mit\nPassbild der Peitsche."],
	["Nr. 31", "Jungen und Mädchen:\nzwanzig Zentimeter\nAbstand. Lineal liegt\nbeim Hausmeister."],
	["Nr. 45", "Lachen nur noch\nzwischen 14:00 und\n14:05 Uhr."],
	["Nr. 68", "Wer Erlass Nr. 24\nvorliest, ist eine\nGruppe."]]
const PLATZ := [Vector3(-3.70, 2.05, -27.4), Vector3(-3.70, 2.05, -33.4), Vector3(-3.70, 2.05, -42.4), Vector3(3.70, 2.05, -45.2), Vector3(3.70, 2.05, -53.0),
	Vector3(3.70, 2.05, -26.6), Vector3(-3.70, 2.05, -55.6), Vector3(3.70, 2.05, -34.2)]

func _erlass(i: int) -> Node3D:
	var p: Vector3 = PLATZ[i]
	var yaw := PI / 2 if p.x < 0.0 else -PI / 2
	var n := HdProps.make("Erlass", p, yaw)
	g.lnode(n)
	n.name = "Erlass_%d" % i
	for e in [["Bildungserlass " + ERLASSE[i][0], 0.36, 33, Color(0.45, 0.06, 0.18)], [ERLASSE[i][1], 0.04, 34, Color(0.10, 0.07, 0.05)], ["D. J. Umbridge", -0.36, 30, Color(0.55, 0.1, 0.28)]]:
		var l := Label3D.new()
		l.text = e[0]
		l.font = load("res://fonts/IMFellEnglish.woff")
		l.font_size = e[2] * 2
		l.pixel_size = 0.00115
		l.modulate = e[3]
		l.outline_size = 0
		l.shaded = true
		l.double_sided = false
		l.position = Vector3(0 if e[1] > -0.3 else -0.12, e[1], 0.036)
		n.add_child(l)
	return n

# Nagel einschlagen: Zeiger pendelt, im grünen Feld drücken. Rückgabe: Daumentreffer
func _hammern(titel: String, naegel: int, tempo: float) -> int:
	var tafel := RichTextLabel.new()
	tafel.bbcode_enabled = true
	tafel.scroll_active = false
	tafel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tafel.add_theme_font_size_override("normal_font_size", 40)
	tafel.add_theme_font_size_override("bold_font_size", 40)
	tafel.add_theme_constant_override("outline_size", 12)
	tafel.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	tafel.anchor_left = 0.0; tafel.anchor_right = 1.0; tafel.anchor_top = 0.64; tafel.anchor_bottom = 0.9
	g.ui.full.add_child(tafel)
	const N := 25
	var drin := 0
	var au := 0
	var u := 0.0
	var mitte := randi_range(7, 17)
	while drin < naegel and not g.cine_skip:
		var dt: float = g.get_process_delta_time()
		if g.state == "play":
			u += dt * tempo * (1.0 + drin * 0.16)
			var pos := roundi((0.5 - 0.5 * cos(u)) * (N - 1))
			var druck := Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("jump")
			if g.dev_mode != "" and OS.get_environment("SELBST") == "" and absi(pos - mitte) <= 1:
				druck = true
			if druck:
				if absi(pos - mitte) <= 2:
					drin += 1
					g.audio.play("clank", 0.0, 0.9 + drin * 0.15)
					mitte = randi_range(4, 20)
				else:
					au += 1
					g.audio.play("splat", -4.0, 1.5)
					g.hurt(2.0)
					g.bubble(g.filch, ["AUA! Der Daumen!", "AU! Der ANDERE Daumen!", "Wer hat den Daumen DAHIN getan?!", "Himmel, Arm und ZWIRN!"].pick_random(), 1.4, 2.1)
			var z := "[center][font_size=26]%s   ·   Nagel %d/%d[/font_size]\n" % [titel, mini(drin + 1, naegel), naegel]
			for k in N:
				z += "[color=#%s]%s[/color]" % ["ffe9b0" if k == pos else ("6fbf62" if absi(k - mitte) <= 2 else "6b6258"), "▮" if k == pos else "▬"]
			tafel.text = z + "\n[font_size=22][b]%s[/b] drücken, wenn der Hammer im [color=#6fbf62]Grünen[/color] ist[/font_size][/center]" % taste("interact")
		await g.get_tree().process_frame
	tafel.queue_free()
	return au

func step_erlasse(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	ui.show_hud(false)
	await ui.fade(1.0, 0.01)
	_day()
	fresh_place(Vector3(-0.4, 0, -29.6), PI)
	g.control_lock = true
	await ui.show_card("Jahr 5 · Kapitel 8", "Rosa ist das neue Schwarz", "Das Ministerium schickt eine Großinquisitorin. Filch hat zum ersten Mal in seinem Leben das Gefühl, verstanden zu werden.", 4.2)
	ui.fade(0.0, 0.8)
	ui.show_hud(true)
	var um := npc("g_umbridge", Vector3(-1.4, 0, -31.8), 0.4)
	await g.say([
		["umbridge", "Chrm, chrm. Mr. Filch! Ich höre, Sie … mögen Regeln?"],
		["filch", "Mögen? Ich hab 437 selbst geschrieben. Die meisten über SCHUHE."],
		["umbridge", "Reizend. Dann hängen Sie doch bitte diese hier auf. Es werden … ein paar mehr."],
		["norris", "Mrrrr …"], ["filch", "Still, meine Süße. Die Dame hat FORMULARE."]])
	g.control_lock = false
	ui.tip("Geh zu den [b]Markierungen[/b] und häng die Erlasse auf. Der Hammer pendelt: Drück [b]%s[/b] im [b]grünen Feld[/b]. Sonst: Daumen." % taste("interact"), 9.0)
	var rahmen: Array = []
	var aua := 0
	for i in 5:
		var p: Vector3 = PLATZ[i]
		var vorn := Vector3(signf(p.x) * 2.75, 0, p.z)
		var da := { "v": false }
		var mk = g.add_marker(vorn, 2.4)
		var it: Dictionary = g.add_interact({ "pos": vorn, "r": 1.3, "who": "filch", "label": "Erlass %s aufhängen" % ERLASSE[i][0], "on_done": func(): da.v = true })
		g.skip_fn = func(): da.v = true
		while not da.v:
			ui.set_objective("Häng die [b]Bildungserlasse[/b] auf: [b]%d/5[/b]" % i)
			await g.get_tree().process_frame
		g.skip_fn = Callable()
		g.remove_interact(it)
		g.remove_marker(mk)
		ui.set_objective("")
		g.cine_begin()
		g.place_actor(g.filch, Vector3(signf(p.x) * 2.95, 0, p.z), PI / 2 * signf(p.x))
		var n := _erlass(i)
		rahmen.append(n)
		n.rotation.z = 0.22
		g.cine_shot(Vector3(p.x - signf(p.x) * 2.9, 1.9, p.z + 1.7), p + Vector3(0, -0.25, 0), 48.0)
		if g.filch.rig:
			g.filch.rig.tinker = true
		aua += await _hammern("Erlass %s" % ERLASSE[i][0], 3, 2.6 + i * 0.35)
		if g.filch.rig:
			g.filch.rig.tinker = false
		n.create_tween().tween_property(n, "rotation:z", 0.0, 0.25).set_trans(Tween.TRANS_BACK)
		g.cine_shot(p + Vector3(-signf(p.x) * 1.75, 0.0, 0.25), p, 44.0)
		await ui.say([[["filch", "„Ist ab sofort ALLES.“ Klar formuliert. Gefällt mir."]], [["filch", "Mehr als zwei Personen … Mrs. Norris, du zählst als halbe."]], [["filch", "Wofür sie BEZAHLT werden? Dann sag ich ab jetzt gar nichts mehr."]],
			[["filch", "Ich les den „Klitterer“ nur wegen der Kreuzworträtsel. AB JETZT NICHT MEHR."]], [["filch", "Aus… peitschen … ist wieder … ERLAUBT."], ["filch", "Entschuldigung. Ich hab was im Auge."]]][i])
		g.cine_end()
		g.filch.yaw = PI
		g.set_camera_behind(g.filch)
		g.cam_yaw -= 0.4 * signf(p.x)      # Kamera zur Gangmitte, sonst steht eine Statue davor
		g.control_lock = false
	g.geht(um)
	var um2 := npc("g_umbridge", g.filch.global_position + Vector3(-1.6, 0, 1.4), 0.0)
	um2.face_point(g.filch.global_position)
	await g.say([["umbridge", "Vorzüglich, Argus. Ich darf doch Argus sagen?"], ["filch", "Sie dürfen ALLES sagen. Steht in Nummer 23."],
		["umbridge", "Hihihi. Es gibt da Schüler, die sich … heimlich treffen. Finden Sie heraus, wo."]])
	g.geht(um2)
	g.add_ansehen(4.0 - minf(3.0, aua * 0.4), "Fünf Erlasse, %d Daumen" % aua)
	g.add_sickel(10, "Hammerzulage")

# ================================================================ 1: Die Wand, an der nichts ist
const LEERWAND := Vector3(-3.72, 0.0, -38.1)       # mittig zwischen zwei Pfeilern (-36 / -40)

func step_wand(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_night()
	for i in 5:
		if g.level_root.find_child("Erlass_%d" % i, false, false) == null:
			_erlass(i)
	fresh_place(Vector3(3.0, 0, -14.6), 0.0)
	g.place_actor(g.cat, Vector3(1.6, 0, -13.4), 0.0)
	g.control_lock = true
	ui.show_hud(false)
	await ui.show_card("Oktober", "Die Wand, an der nichts ist", "Jeden Mittwoch verschwinden achtundzwanzig Schüler. Alle an derselben Stelle.", 3.4)
	ui.show_hud(true)
	ui.fade(0.0, 0.6)
	await g.say([["filch", "Wenn ICH hinterherschleiche, riechen die mich. Hering und Pflichtgefühl."], ["filch", "Aber eine KATZE, die riecht keiner. Du bist dran, meine Süße."], ["norris", "Mrau."]])
	g.switch_actor(g.cat)
	g.no_switch = true
	g.control_lock = false
	ui.tip("Beschatte die Schüler als [b]Mrs. Norris[/b]: nah genug, um sie nicht zu verlieren, aber [b]nicht zu nah[/b]. Drehen sie sich um: [b]stehen bleiben[/b]. Katzen, die stehen, sind nur Katzen.", 10.0)
	var ok := false
	while not ok:
		ok = await _beschatten()
	g.no_switch = false
	# Die Tür
	g.cine_begin()
	g.place_actor(g.cat, LEERWAND + Vector3(3.4, 0, 2.2), -2.2)
	var tuer := Node3D.new()              # Rahmen und Tür schieben sich als Ganzes aus der Mauer
	tuer.add_child(HdProps.make("Rahmen_120_220", Vector3.ZERO))
	tuer.add_child(HdProps.make("Tuer_120_220", Vector3(0, 0, 0.12)))
	g.lnode(tuer)
	tuer.global_position = LEERWAND + Vector3(-0.62, 0, 0)
	tuer.rotation.y = PI / 2
	tuer.scale.y = 0.92
	var hell := OmniLight3D.new()
	hell.light_color = Color(1.0, 0.8, 0.5)
	hell.omni_range = 6.0
	g.lnode(hell)
	hell.global_position = LEERWAND + Vector3(0.8, 1.4, 0)
	hell.light_energy = 0.0
	g.cine_shot(LEERWAND + Vector3(5.4, 1.4, 2.4), LEERWAND + Vector3(0.2, 1.25, 0), 50.0)
	g.audio.play("roecheln", -6.0, 0.6)
	var tw := tuer.create_tween()
	tw.tween_property(tuer, "global_position:x", LEERWAND.x - 0.08, 1.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(hell, "light_energy", 3.5, 1.5)
	await g.cine_wait(2.4)
	await ui.say([["norris", "MRAU?!"], ["erzaehler", "Wo eben noch Wand war, ist eine Tür. Drei Schüler schlüpfen hinein. Dann ist da wieder Wand."]])
	g.control_lock = true
	var tz := tuer.create_tween()
	tz.tween_property(tuer, "global_position:x", LEERWAND.x - 0.62, 0.9)
	tz.parallel().tween_property(hell, "light_energy", 0.0, 0.9)
	await g.cine_wait(1.2)
	tuer.queue_free()
	hell.queue_free()
	g.cine_end()
	g.switch_actor(g.filch)
	g.place_actor(g.filch, LEERWAND + Vector3(4.6, 0, 6.5), 3.6)
	g.set_camera_behind(g.filch)
	await _warte_auf(LEERWAND + Vector3(1.6, 0, 0), 2.2, "Mrs. Norris hat was gefunden: Sieh dir die [b]Wand[/b] an.")
	await g.say([["filch", "Hier? Das ist eine LEERWAND."], ["norris", "Mrau!"], ["filch", "Eine sehr gute Wand. Solide. Hab ich 1981 selbst verputzt." if not g.ruf.wege.has("wr_da") else "Manchmal ist da eine Besenkammer. MEINE Besenkammer. Und wehe, da feiert einer drin."]])
	var kasten := HdProps.make("Naschschachtel", LEERWAND + Vector3(1.0, 0.0, 0.5), PI / 2, { "scale": 1.4 })
	g.lnode(kasten)
	var st := { "v": false }
	for texte in [["An der Wand lauschen", [["filch", "Nichts. Oder … Gelächter? Nein. Wände lachen nicht. Das ist verboten, außer zwischen 14:00 und 14:05."]]],
			["Der Wand drohen", [["filch", "AUFMACHEN! IM NAMEN DES … der … der Frau in ROSA!"], ["erzaehler", "Die Wand bleibt eine Wand."]]],
			["Pralinenschachtel aufheben", [["filch", "Pralinen? Wer lässt denn PRALINEN liegen? „Für unseren lieben Hausmeister.“"], ["filch", "Na endlich. ENDLICH bemerkt das mal einer."], ["norris", "MRAU! MRAAAU!"], ["filch", "Nein, das ist MEINE."]]]]:
		st.v = false
		var it: Dictionary = g.add_interact({ "pos": LEERWAND + Vector3(1.1, 0, 0), "r": 2.0, "who": "filch", "hold": 0.5, "label": texte[0], "on_done": func(): st.v = true })
		ui.set_objective("Untersuch die [b]Wand[/b]: %s" % texte[0])
		g.skip_fn = func(): st.v = true
		await g.wait_until(func(): return st.v)
		g.skip_fn = Callable()
		g.remove_interact(it)
		ui.set_objective("")
		await g.say(texte[1])
	kasten.queue_free()
	g.audio.play("splat", 0.0, 0.8)
	g.control_lock = true
	await ui.fade(1.0, 0.8)
	await ui.show_card("Drei Tage später", "Nasch-und-Schwänz-Leckereien", "Weasleys Zauberhafte Zauberscherze (in Gründung).\nNebenwirkungen: Pusteln. Überall. Wirklich ÜBERALL.", 4.2)
	g.add_ansehen(2.0, "Wand gefunden")
	g.add_sickel(6, "Schmerzensgeld")

func _beschatten() -> bool:
	var ui: GameUI = g.ui
	var W_ := [Vector3(0.0, 0, -8.0), Vector3(-8.0, 0, -14.0), Vector3(-6.5, 0, 4.0), Vector3(-1.0, 0, 4.0), Vector3(0.0, 0, -14.0), Vector3(0.6, 0, -26.0), Vector3(-1.4, 0, -44.0), Vector3(-1.4, 0, -33.0), Vector3(-1.4, 0, -42.0), Vector3(-1.4, 0, -32.0), Vector3(-1.4, 0, -38.1)]
	var leute: Array = []
	for i in 3:
		var n := npc(["g_hermine", "g_neville", "g_luna"][i], W_[0] + Vector3(-0.7 + i * 0.7, 0, 0.8 * (i % 2)), 0.0, "student")
		n.look_target = null
		leute.append(n)
	g.place_actor(g.cat, Vector3(2.6, 0, -11.5), 0.0)
	g.place_actor(g.filch, Vector3(3.0, 0, -16.0), PI)
	g.set_camera_behind(g.cat)
	g.cat_pinned = true
	var ende := { "v": 0 }
	g.skip_fn = func(): ende.v = 1
	var kopf: Npc = leute[0]
	var k := 1
	var halt := 0.0
	var bis_dreh := 4.0
	var verdacht := 0.0
	var fern := 0.0
	var vor := g.cat.global_position as Vector3
	for j in 3:
		(leute[j] as Npc).go([W_[1] + Vector3(-0.6 + j * 0.6, 0, 0.7 * (j % 2))], 2.0)
	while ende.v == 0:
		var dt: float = g.get_process_delta_time()
		if g.state == "play" and not g.control_lock:
			var c: Vector3 = g.cat.global_position
			var d := c.distance_to(kopf.global_position)
			var bewegt := vor.distance_to(c) > 0.004
			vor = c
			bis_dreh -= dt
			if halt > 0.0:                 # stehen, umschauen
				halt -= dt
				for n: Npc in leute:
					n.face_point(c if d < 12.0 else kopf.global_position + Vector3(sin(kopf.yaw + dt * 3.0), 0, cos(kopf.yaw + dt * 3.0)))
				if bewegt and d < 11.0:
					verdacht += dt * 0.75 * g.entdeckt_mul()
				if halt <= 0.0:
					bis_dreh = randf_range(4.0, 7.5)
					for j in 3:
						(leute[j] as Npc).go([W_[k] + Vector3(-0.6 + j * 0.6, 0, 0.7 * (j % 2))], 2.0)
			else:
				# vor der Wand laufen sie dreimal hin und her, der Katze also entgegen: dort zählt nur echtes Vor-die-Füße-Laufen
				if d < (2.4 if k < 7 else 1.3):
					verdacht += dt * (0.6 if bewegt else 0.05) * g.entdeckt_mul()
				if kopf.arrived():
					k += 1
					if k >= W_.size():
						ende.v = 1
						break
					for j in 3:
						(leute[j] as Npc).go([W_[k] + Vector3(-0.6 + j * 0.6, 0, 0.7 * (j % 2))], 2.0)
				elif bis_dreh <= 0.0:
					halt = 1.9
					for n: Npc in leute:
						n.path = []
					g.bubble(leute[randi() % 3], ["Psst! Habt ihr das gehört?", "Ist da wer?", "Ich glaub, uns folgt was.", "Wenn das Filch ist, sterb ich."].pick_random(), 1.8, 1.95)
			verdacht = clampf(verdacht - dt * 0.05, 0.0, 1.0)
			fern = fern + dt if d > 14.0 else maxf(0.0, fern - dt * 2.0)
			if verdacht >= 1.0 or fern > 4.5:
				ende.v = -1
			ui.set_objective("Beschatte die [b]Schüler[/b] (Abstand %d m)%s\nVerdacht  [color=#%s]%s[/color]" % [int(d), "   [color=#c0392b][b]STEHEN BLEIBEN![/b][/color]" if halt > 0.0 else ("   [b]Du verlierst sie![/b]" if fern > 0.5 else ""), "c0392b" if verdacht > 0.6 else "c98a1b", Chapter4.balken(verdacht)])
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	ui.set_objective("")
	g.cat_pinned = false
	if ende.v < 0:
		g.audio.play("alert")
		ui.toast("„Das ist MRS. NORRIS! Weg hier!“" if verdacht >= 1.0 else "Weg sind sie. Eine Woche später …", 3.0)
		g.control_lock = true
		await g.wait(0.8)
		await ui.fade(1.0, 0.5)
	for n in leute:
		g.geht(n)
	if ende.v < 0:
		ui.fade(0.0, 0.5)
		g.control_lock = false
	return ende.v > 0

# ================================================================ 2: Fährmann im Sumpf
func step_sumpf(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_day()
	var sumpf := Node3D.new()
	sumpf.name = "Sumpf"
	g.lnode(sumpf)
	var w_ := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(7.6, 33.0)
	w_.mesh = pm
	var wm := ShaderMaterial.new()
	wm.shader = load("res://shaders/wasser.gdshader")
	wm.set_shader_parameter("tief", Color(0.13, 0.16, 0.05))
	wm.set_shader_parameter("flach", Color(0.24, 0.27, 0.10))
	wm.set_shader_parameter("wellen", 0.5)
	wm.set_shader_parameter("gruetze", 0.56)
	wm.set_shader_parameter("alpha", 1.0)
	w_.material_override = wm
	sumpf.add_child(w_)
	w_.global_position = Vector3(0, 0.16, -39.5)
	var rp := ReflectionProbe.new()         # das Wasser spiegelt den Korridor, nicht den blauen Himmel
	rp.size = Vector3(10.5, 9.0, 38.0)
	rp.blend_distance = 0.1
	rp.origin_offset = Vector3(0, -1.6, 0)
	rp.interior = true
	rp.box_projection = true
	rp.max_distance = 60.0
	rp.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	rp.ambient_color = Color(0.30, 0.30, 0.18)
	rp.ambient_color_energy = 1.0
	rp.update_mode = ReflectionProbe.UPDATE_ONCE
	sumpf.add_child(rp)
	rp.global_position = Vector3(0, 3.6, -39.5)
	var rng := RandomNumberGenerator.new()
	rng.seed = 24
	for i in 90:          # Pflanzen an den Rändern und dazwischen
		var rand := i < 58
		var x := (3.1 + rng.randf() * 0.5) * (1.0 if i % 2 else -1.0) if rand else rng.randf_range(-2.9, 2.9)
		var p := Vector3(x, 0.16, rng.randf_range(-55.5, -23.5))
		var nm: String = "Rohrkolben" if rand and i % 3 else ("Seerose" if not rand else "Moosklumpen")
		sumpf.add_child(HdProps.make(nm, p, rng.randf() * TAU, { "scale": rng.randf_range(0.75, 1.15) }))
	var dunst := FogVolume.new()
	dunst.size = Vector3(7.6, 1.6, 33.0)
	var fm := FogMaterial.new()
	fm.density = 0.09
	fm.albedo = Color(0.35, 0.42, 0.25)
	fm.edge_fade = 0.4
	dunst.material = fm
	sumpf.add_child(dunst)
	dunst.global_position = Vector3(0, 0.7, -39.5)
	var floss := HdProps.make("Floss", Vector3(0, 0.12, -25.0), PI)
	sumpf.add_child(floss)
	g.place_actor(g.filch, Vector3(0, 0.3, -24.2), PI)
	g.place_actor(g.cat, Vector3(0.6, 0.3, -24.6), PI)
	ui.show_hud(false)
	await ui.show_card("April", "Fährmann im Sumpf", "Die Weasley-Zwillinge haben einen Korridor in ein Moor verwandelt. Umbridge kann ihn nicht wegzaubern. Der Unterricht findet trotzdem statt. Drüben.", 4.6)
	ui.show_hud(true)
	g.cine_begin()
	g.cat_pinned = true
	ui.fade(0.0, 0.7)
	await g.cine_move(Vector3(1.8, 2.6, -21.8), Vector3(0, 0.6, -34.0), Vector3(1.2, 1.9, -22.4), Vector3(0, 0.8, -30.0), 3.4, 58.0, 54.0)
	await ui.say([["filch", "Ein SUMPF. In meinem KORRIDOR."], ["filch", "Ich hab die Rohrkolben gezählt. Das sind neununddreißig Rohrkolben."], ["umbridge", "Dann bringen Sie die Schüler eben hinüber, Argus!"], ["filch", "Ich bin HAUSMEISTER, nicht … Na schön. Zwei Sickel pro Nase. Die Katze fährt umsonst."]])
	ui.show_hud(true)
	ui.letterbox(false)
	g.control_lock = true
	ui.tip("Lenk das [b]Floß[/b] mit den [b]Lauftasten[/b] durch den Sumpf. Rammst du [b]Moosklumpen[/b], wird jemand nass – und zahlt nicht.", 9.0)
	var stab: Node3D = Duel.stab_an(g.filch)
	for c in stab.get_children():
		c.queue_free()
	var stange := HdProps.make("Stakstange", Vector3(0, 0.1, 0), 0.0)
	stab.add_child(stange)
	var geld := 0
	var ab := { "v": false }
	g.skip_fn = func(): ab.v = true
	for fahrt in 3:
		if ab.v:
			break
		geld += await _ueberfahrt(sumpf, floss, fahrt, rng, ab)
	g.skip_fn = Callable()
	ui.set_objective("")
	stab.queue_free()
	g.control_lock = true
	ui.letterbox(true)
	await ui.say([["erzaehler", "Professor Flitwick entfernt den Sumpf später in drei Sekunden. Ein kleines Stück lässt er da. Mit Absperrkordel. Weil es, wie er sagt, „wirklich gute Magie“ war."], ["filch", "Und ich PADDEL hier zwei WOCHEN?!"]])
	g.control_lock = true
	await ui.fade(1.0, 0.8)
	g.cat_pinned = false
	g.cine_end()
	sumpf.queue_free()
	if geld > 0:
		g.add_sickel(geld, "Fährgeld")
	g.add_ansehen(5.0, "Fährmann")

func _ueberfahrt(sumpf: Node3D, floss: Node3D, fahrt: int, rng: RandomNumberGenerator, ab: Dictionary) -> int:
	var ui: GameUI = g.ui
	var hin := fahrt % 2 == 0                 # abwechselnd nach Norden und zurück
	var z0 := -25.4 if hin else -53.6
	var z1 := -53.6 if hin else -25.4
	var ri := signf(z1 - z0)
	var p := Vector3(0, 0.12, z0)
	var v := Vector3.ZERO
	var gast: Npc = npc([["g_draco", "Beeilen Sie sich! Mein Vater hat ein BOOT!"], ["g_luna", "Hier wohnen bestimmt Schlickschlupfe."], ["percy", "Haben Sie eine Fährlizenz, Mr. Filch?"]][fahrt][0], p, 0.0, "student")
	gast.manual = false
	gast.look_target = null
	g.bubble(gast, ["Beeilen Sie sich! Mein Vater hat ein BOOT!", "Hier wohnen bestimmt Schlickschlupfe.", "Haben Sie eine Fährlizenz, Mr. Filch?"][fahrt], 3.2, 1.95)
	var hind: Array = []
	var anz := 4 + fahrt / 2
	for i in anz:             # abwechselnd links und rechts: immer eine Lücke, aber man muss lenken
		var q := Vector3((1.0 if (i + fahrt) % 2 == 0 else -1.0) * rng.randf_range(0.8, 1.9), 0.13, lerpf(-29.5, -49.5, (i + 0.5) / anz))
		var n := HdProps.make("Moosklumpen", q, rng.randf() * TAU, { "scale": 1.25 })
		sumpf.add_child(n)
		hind.append({ "n": n, "x": q.x, "ph": rng.randf() * TAU, "a": 0.1 + 0.10 * fahrt, "cd": 0.0 })
	var nass := 0
	var t := 0.0
	while not ab.v and (z1 - p.z) * ri > 0.0:
		var dt: float = minf(g.get_process_delta_time(), 0.05)
		if g.state == "play":
			t += dt
			var ein := Input.get_vector("move_l", "move_r", "move_b", "move_f")
			if g.dev_mode != "" and OS.get_environment("SELBST") == "":
				ein = Vector2(0, 1)
				var folge := hind.duplicate()
				if not hin:
					folge.reverse()
				for h in folge:
					var dz: float = (h.n.global_position.z - p.z) * ri
					if dz > -1.45 and dz < 5.0:
						if absf(h.n.global_position.x - p.x) < 1.35 and absf(p.x) < 2.2:
							ein.x = signf(h.n.global_position.x - p.x) * ri
						break
			v += (Vector3(-ein.x * ri, 0, ein.y * ri) * Vector3(5.6, 0, 2.3) - v * 1.2) * dt
			v.x += sin(t * 0.7 + fahrt) * 0.35 * dt * (1 + fahrt)       # Strömung
			p += v * dt
			if absf(p.x) > 2.45:
				p.x = signf(p.x) * 2.45
				v.x *= -0.4
			for h in hind:
				var n: Node3D = h.n
				h.cd -= dt
				n.global_position.x = clampf(h.x + sin(t * 0.8 + h.ph) * h.a, -2.7, 2.7)
				var d := n.global_position - p
				if h.cd <= 0.0 and absf(d.x) < 1.1 and absf(d.z) < 1.35:
					h.cd = 1.6
					nass += 1
					v = Vector3(-signf(d.x) * 0.9, 0, -ri * 0.9)
					g.cam_shake = 0.3
					g.audio.play("splat", 0.0, 0.8)
					g.bubble(gast, ["IIIH! Mein Schuh!", "Das war kein Moos!", "Ich will mein Geld zurück!", "Da hat was GEBLUBBERT!"].pick_random(), 1.8, 1.95)
			var kipp := Vector3(v.z * 0.02 + 0.012 * sin(t * 1.6), 0, -v.x * 0.03 + 0.015 * sin(t * 1.2))
			floss.global_position = p + Vector3(0, 0.02 * sin(t * 1.4), 0)
			floss.rotation = Vector3(kipp.x, PI if hin else 0.0, kipp.z)
			var o := floss.global_position + Vector3(0, 0.23, 0)
			for e in [[g.filch, Vector3(-0.55, 0, -ri * 1.0)], [g.cat, Vector3(0.45, 0, ri * 1.1)]]:
				var a: Actor = e[0]
				a.global_position = o + e[1]
				a.velocity = Vector3.ZERO
				a.yaw = PI if hin else 0.0
			gast.global_position = o + Vector3(0.35, 0, -ri * 0.1)
			gast.yaw = PI if hin else 0.0
			gast.rotation.y = gast.yaw
			if g.filch.rig:
				g.filch.rig.mopping = ein.length() > 0.1
			g.cine_shot(Vector3(p.x * 0.5, 2.75, p.z - ri * 4.6), Vector3(p.x * 0.8, 0.7, p.z + ri * 2.4), 58.0)
		ui.set_objective("Fahrt [b]%d/3[/b]: noch %d m\n[font_size=16]Nass geworden: %d×[/font_size]" % [fahrt + 1, int(absf(z1 - p.z)), nass])
		await g.get_tree().process_frame
	if g.filch.rig:
		g.filch.rig.mopping = false
	for h in hind:
		h.n.queue_free()
	var lohn := maxi(0, 4 - nass)
	g.ui.toast("Fährgeld: [b]%d Sickel[/b]%s" % [lohn, "" if nass == 0 else " (Abzug für nasse Socken)"], 2.0)
	g.audio.play("pickup")
	if g.dev_mode != "":
		print("Fahrt %d: %.0f s, %d× nass" % [fahrt + 1, t, nass])
	g.geht(gast)
	return lohn

# ================================================================ 3: Das Feuerwerk
static func _funken(farbe: Color, n := 40) -> GPUParticles3D:
	var s := GPUParticles3D.new()
	s.amount = n
	s.lifetime = 0.8
	s.local_coords = false
	s.visibility_aabb = AABB(Vector3(-6, -6, -6), Vector3(12, 12, 12))
	var pm := ParticleProcessMaterial.new()
	pm.spread = 180.0
	pm.initial_velocity_min = 0.6
	pm.initial_velocity_max = 2.4
	pm.gravity = Vector3(0, -3.0, 0)
	pm.scale_min = 0.5
	pm.scale_max = 1.2
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
	gr.colors = PackedColorArray([farbe.lerp(Color(1, 0.95, 0.8), 0.6), farbe, Color(farbe.r, farbe.g, farbe.b, 0.0)])
	var gt := GradientTexture1D.new()
	gt.gradient = gr
	pm.color_ramp = gt
	s.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.026, 0.14)            # kurze Leuchtstriche in Flugrichtung
	s.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD_Y_TO_VELOCITY
	var gx := GradientTexture2D.new()
	gx.width = 32
	gx.height = 64
	gx.fill = GradientTexture2D.FILL_RADIAL
	gx.fill_from = Vector2(0.5, 0.5)
	gx.fill_to = Vector2(1.0, 0.5)
	var gg := Gradient.new()
	gg.set_color(0, Color(1, 1, 1, 1))
	gg.set_color(1, Color(1, 1, 1, 0))
	gx.gradient = gg
	var m := StandardMaterial3D.new()
	m.albedo_texture = gx
	m.vertex_color_use_as_albedo = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(1.7, 1.7, 1.7)
	q.material = m
	s.draw_pass_1 = q
	return s

const FARBEN := [Color(1.0, 0.3, 0.2), Color(0.3, 1.0, 0.4), Color(0.4, 0.6, 1.0), Color(1.0, 0.75, 0.2), Color(1.0, 0.35, 0.9)]

func step_feuerwerk(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_night()
	fresh_place(Vector3(0.0, 0.0, -12.0), 0.0)
	g.control_lock = true
	ui.show_hud(false)
	await ui.show_card("Die ZAG-Prüfungen", "Das Feuerwerk", "Zwei Weasleys haben beschlossen, die Schule zu verlassen. Mit Abgangszeugnis. Selbst gemacht. Aus Schwarzpulver.", 4.0)
	ui.show_hud(true)
	ui.fade(0.0, 0.5)
	var liste: Array = []
	var neu := func(p: Vector3):
		var f: Color = FARBEN[liste.size() % FARBEN.size()]
		var n := Node3D.new()
		g.lnode(n)
		n.global_position = p
		var rad := liste.size() % 3 == 0
		var m := HdProps.make("Feuerrad" if rad else "Rakete", Vector3.ZERO, 0.0, { "scale": 1.5 if rad else 1.1 })
		n.add_child(m)
		var s := _funken(f)
		n.add_child(s)
		var l := OmniLight3D.new()
		l.light_color = f
		l.light_energy = 2.6
		l.omni_range = 6.0
		n.add_child(l)
		liste.append({ "n": n, "m": m, "rad": rad, "z": p, "v": 2.4 + randf() * 1.6, "l": l, "s": s, "an": true })
	for i in 6:
		neu.call(Vector3(randf_range(-10, 12), 1.4, randf_range(-14, 14)))
	g.audio.play("whoosh", 2.0, 1.4)
	await g.say([["filch", "Feuerwerk. FEUERWERK! IM HOF! OHNE GENEHMIGUNG!"], ["umbridge", "Nicht sprengen, Filch! Nicht SPRENGEN! Dann werden es MEHR!"], ["filch", "… Sagen Sie das doch FRÜHER."]])
	g.control_lock = false
	ui.tip("Hau die Knaller mit dem [b]Mopp[/b] aus der Luft ([b]%s[/b], nah dran). Manche teilen sich. Mrs. Norris darf auch." % taste("interact"), 8.0)
	const ZIEL := 18
	var st := { "n": 0, "pause": 0.0 }
	g.skip_fn = func(): st.n = ZIEL
	g.ko_ort = Vector3(0.0, 0, -15.0)
	var schlag := func():
		if g.t < st.pause:
			return
		st.pause = g.t + 0.4
		if g.filch.rig and g.active == g.filch:
			g.filch.rig.mopping = true
			g.get_tree().create_timer(0.3).timeout.connect(func(): if g.filch.rig: g.filch.rig.mopping = false)
		var best = null
		var bd := 2.5
		for e in liste:
			if e.an:
				var d: float = Vector2(e.n.global_position.x - g.active.global_position.x, e.n.global_position.z - g.active.global_position.z).length()
				if d < bd:
					bd = d
					best = e
		if best == null:
			return
		best.an = false
		st.n += 1
		g.audio.play("splat", -2.0, 1.6)
		g.audio.play("clank", -6.0, 1.7)
		var p: Vector3 = best.n.global_position
		(best.s as GPUParticles3D).explosiveness = 0.9
		(best.s as GPUParticles3D).one_shot = true
		best.m.visible = false
		var l: OmniLight3D = best.l
		l.light_energy = 9.0
		l.create_tween().tween_property(l, "light_energy", 0.0, 0.7)
		var n: Node3D = best.n
		g.get_tree().create_timer(1.5).timeout.connect(func(): if is_instance_valid(n): g.geht(n))
		if randf() < 0.45 and st.n < ZIEL - 2:
			neu.call(p + Vector3(0.8, 0.2, 0))
			neu.call(p + Vector3(-0.8, 0.2, 0))
			g.bubble(g.filch, ["ZWEI?! Das war doch EINER!", "Die VERMEHREN sich!", "Hört AUF damit!"].pick_random(), 1.8, 2.1)
	var it: Dictionary = g.add_interact({ "pos": func(): return g.active.global_position if liste.any(func(e): return e.an and Vector2(e.n.global_position.x - g.active.global_position.x, e.n.global_position.z - g.active.global_position.z).length() < 2.5) else Vector3(0, -900, 0), "r": 3.0, "who": "any", "label": "ZACK!", "extra": true, "immer": true, "on_done": schlag })
	var brenn := -9.0
	while st.n < ZIEL:
		var dt: float = g.get_process_delta_time()
		if g.state == "play" and not g.control_lock:
			var offen := 0
			for e in liste:
				if not e.an:
					continue
				offen += 1
				var n: Node3D = e.n
				var d: Vector3 = e.z - n.global_position
				if d.length() < 0.6:
					var a: Vector3 = g.filch.global_position
					e.z = Vector3(randf_range(-12, 14), randf_range(0.9, 2.2), randf_range(-16, 14)) if randf() < 0.55 else a + Vector3(randf_range(-2, 2), randf_range(0.9, 1.7), randf_range(-2, 2))
					e.v = randf_range(2.6, 5.2)
				else:
					n.global_position += d.normalized() * e.v * dt
				n.global_position.y += sin(g.t * 5.0 + e.v * 7.0) * 0.6 * dt
				if e.rad:
					e.m.rotation.z += dt * 11.0
				elif d.length() > 0.1:
					e.m.basis = Basis(Quaternion(Vector3.UP, d.normalized())).scaled(Vector3.ONE * 1.1) if d.normalized().dot(Vector3.DOWN) < 0.99 else e.m.basis
				if g.t - brenn > 2.0 and n.global_position.distance_to(g.filch.global_position + Vector3(0, 1.2, 0)) < 0.75:
					brenn = g.t
					g.hurt(6.0, "Mein MANTEL brennt! Schon WIEDER!")
			if offen < 4:
				neu.call(Vector3(randf_range(-10, 12), 1.6, randf_range(-14, 12)))
		ui.set_objective("Erschlag die [b]Knaller[/b]: [b]%d/%d[/b]\n[font_size=16]In der Luft: %d[/font_size]" % [st.n, ZIEL, liste.filter(func(e): return e.an).size()])
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	g.remove_interact(it)
	ui.set_objective("")
	# Der große Abgang
	g.cine_begin()
	g.place_actor(g.filch, Vector3(1.0, 0, -8.0), 0.0)
	g.place_actor(g.cat, Vector3(2.0, 0, -7.6), 0.0)
	var fl: Array = []
	for i in 2:
		var tr := Puppe.besenreiter(["fred", "george"][i])
		g.lnode(tr)
		tr.global_position = Vector3(-3.0 + i * 5.0, 3.2, 10.0 + i * 1.5)
		tr.rotation.y = PI
		var fu := _funken(FARBEN[i * 2], 70)
		fu.position = Vector3(0, 0, -0.95)
		tr.add_child(fu)
		fl.append(tr)
	g.cine_shot(Vector3(4.4, 1.3, -11.8), Vector3(0.4, 3.0, 6.0), 58.0)
	for i in 2:
		var tr: Node3D = fl[i]
		var tw := tr.create_tween()
		tw.tween_property(tr, "global_position", Vector3(-2.2 + i * 2.4, 3.3, 0.5 + i * 0.6), 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await g.cine_wait(2.4)
	await ui.say([["fred", "Wir gehen nicht mehr zur Schule, Mr. Filch!"], ["george", "Wir haben unser Talent woanders entdeckt! Winkelgasse 93!"], ["filch", "Ihr kriegt NACHSITZEN! Für IMMER!"], ["fred", "Und Peeves! Mach ihr das Leben schwer. Von uns."],
		["erzaehler", "Peeves, der noch nie von einem Schüler einen Befehl angenommen hat, zieht den Hut."]])
	g.control_lock = true
	for i in 2:
		var tr: Node3D = fl[i]
		tr.create_tween().tween_property(tr, "global_position", Vector3(-10.0 + i * 5.0, 38.0, -52.0), 4.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tr.rotation.x = -0.35
	await g.cine_move(Vector3(4.4, 1.3, -11.8), Vector3(0.4, 3.0, 2.0), Vector3(3.4, 1.4, -4.8), Vector3(-6.0, 22.0, -40.0), 3.4, 58.0, 52.0)
	await ui.say([["filch", "Fünf Jahre jag ich die. FÜNF JAHRE."], ["norris", "Mrau."], ["filch", "Ich wein NICHT. Das ist der RAUCH."]])
	g.control_lock = true
	await ui.fade(1.0, 0.9)
	g.cine_end()
	for x in fl:
		x.queue_free()
	for e in liste:
		if is_instance_valid(e.n):
			g.geht(e.n)
	g.add_ansehen(4.0, "Achtzehn Knaller erlegt")
	g.add_sickel(12, "Gefahrenzulage")

# ================================================================ 4: Alles wieder ab
func step_ab(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_day()
	for i in 5:
		var alt := g.level_root.find_child("Erlass_%d" % i, false, false) as Node
		if alt:
			alt.free()
	var rahmen: Array = []
	for i in PLATZ.size():
		rahmen.append(_erlass(i))
	fresh_place(Vector3(0.0, 0, -24.0), PI)
	g.control_lock = true
	ui.show_hud(false)
	await ui.show_card("Juni", "Alles wieder ab", "Der Minister hat ihn mit eigenen Augen gesehen. Dumbledore ist zurück. Und Dolores Umbridge hatte im Wald eine … Meinungsverschiedenheit. Mit Zentauren.", 5.0)
	ui.show_hud(true)
	ui.fade(0.0, 0.6)
	var du := npc("g_dumbledore", Vector3(-1.4, 0, -26.4), 0.4)
	await g.say([["dumbledore", "Argus. Mir ist aufgefallen, dass die Wände … rosa Meinungen haben."], ["filch", "Ich kann sie abnehmen, Sir. Aber Nummer 29 …"], ["dumbledore", "Auch Nummer 29, Argus."],
		["filch", "Darf ich sie wenigstens BEHALTEN? Fürs Büro? Überm Bett?"], ["dumbledore", "Wenn Sie alle acht in einer Minute abhaben: ja."], ["filch", "HALTEN SIE MEINE LATERNE."]])
	g.geht(du)
	g.control_lock = false
	var st := { "n": 0 }
	var its: Array = []
	for i in rahmen.size():
		var p: Vector3 = PLATZ[i]
		var vorn := Vector3(signf(p.x) * 2.7, 0, p.z)
		var mk = g.add_marker(vorn, 2.4)
		var n: Node3D = rahmen[i]
		its.append([mk, g.add_interact({ "pos": vorn, "r": 1.6, "who": "filch", "label": "ABREISSEN!", "sound": "clank", "on_done": func():
			st.n += 1
			g.remove_marker(mk)
			var tw := n.create_tween()
			tw.tween_property(n, "global_position", Vector3(signf(p.x) * 3.2, 0.35, p.z), 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(n, "rotation:z", randf_range(-1.4, 1.4), 0.45)
			g.audio.play("clank", -2.0, 0.7)
			g.bubble(g.filch, ["RUNTER!", "Weg mit dir!", "Nummer 45! HA! HAHA! Es ist 16 Uhr und ich LACHE!", "Und TSCHÜSS!", "Zack!"].pick_random(), 1.2, 2.1) })])
	g.skip_fn = func(): st.n = rahmen.size()
	var zeit := 0.0
	while st.n < rahmen.size():
		if g.state == "play" and not g.control_lock:
			zeit += g.get_process_delta_time()
		ui.set_objective("Reiß alle [b]Erlasse[/b] ab: [b]%d/%d[/b]\n[font_size=22]Zeit: [color=#%s][b]%d s[/b][/color] / 60 s[/font_size]" % [st.n, rahmen.size(), "3f7d3a" if zeit < 60.0 else "c0392b", int(zeit)])
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	for e in its:
		g.remove_marker(e[0])
		g.remove_interact(e[1])
	ui.set_objective("")
	g.audio.play("success")
	var behalten := zeit <= 60.0
	await g.say([["filch", "Neunundfünfzig! NEUNUNDFÜNFZIG! Sie gehört MIR!"], ["filch", "Auspeitschen ist verboten. Aber LESEN darf ich’s."]] if behalten else [["filch", "Zu langsam. Früher hätt ich das in dreißig geschafft. Früher hatte ich auch zwei gute Knie."]])
	# Umbridge und die Kokosnüsse
	g.cine_begin()
	g.place_actor(g.filch, Vector3(1.5, 0, -46.0), PI + 0.5)
	g.place_actor(g.cat, Vector3(2.1, 0, -45.2), PI + 0.5)
	var um := npc("g_umbridge", Vector3(-1.2, 0, -57.0), 0.0)
	um.look_target = null
	um.go([Vector3(-1.0, 0, -49.0)], 1.2)
	g.cine_shot(Vector3(-2.9, 1.7, -43.4), Vector3(0.2, 1.1, -49.6), 52.0)
	await g.cine_wait(4.4)
	for k in 6:
		g.audio.play("clank", -6.0, 0.55 if k % 2 else 0.7)
		await g.cine_wait(0.24)
	g.audio.play("alert", 2.0)
	g.bubble(um, "ZENTAUREN?! WO?!", 2.0, 1.75)
	um.go([Vector3(0.0, 0, -36.0), Vector3(0.0, 0, -22.0)], 5.2)
	await g.cine_wait(2.0)
	await ui.say([["erzaehler", "Hinter der Rüstung hervor kommt Professor McGonagall. Sie hat zwei halbe Kokosnüsse in der Hand."], ["mcgonagall", "Das bleibt unter uns, Argus."], ["filch", "Professor … DAS war die schönste Regelwidrigkeit, die ich je gesehen habe."]])
	g.control_lock = true
	await ui.fade(1.0, 1.1)
	g.geht(um)
	for n in rahmen:
		g.geht(n)
	g.cine_end()
	ui.show_hud(false)
	g.control_lock = true
	w["jahr5"] = true
	w["nr29"] = behalten
	g.add_ansehen(6.0, "Jahr 5 überstanden")
	g.add_sickel(20, "Entrosungs-Zulage")
	g.story_done = true
	await Zeugnis.zeigen(g, 5)
	await ui.show_card("Ende von Jahr 5", "Filch – Sieben Jahre Hogwarts", "[b]Ansehen:[/b] %d / 100   ·   [b]Konfisziert:[/b] %d   ·   [b]Sickel:[/b] %d\n\n[font_size=20]%sNächstes Jahr stehen Auroren am Tor, und Filch bekommt ein Gerät,\ndas „Geheimnisdetektor“ heißt. Er wird es an ALLEM benutzen.[/font_size]" % [int(g.ansehen), g.conf, g.sickel, "Erlass Nr. 29 hängt jetzt über Filchs Bett. Gerahmt.\n" if behalten else ""], 7.0)
	fresh_place(Vector3(0.4, Y0, -62.0), PI)
	if behalten:
		var n := _erlass(4)
		n.global_position = Vector3(2.2, Y0 + 1.9, -66.93)
		n.rotation.y = 0.0
	g.control_lock = false
