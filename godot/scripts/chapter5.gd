# Kapitel 5 – Jahr 2: das Auto in der Weide, Filchs heimlicher Zauberkurs, die Schrift an der Wand, die Nächte ohne Mrs. Norris
# (mit dem Basilisken, den Filch nie bemerkt) und die Alraunen. Erbt alle Helfer von Kapitel 4.
class_name Chapter5
extends Chapter4

const TEILE := ["Auto im Baum", "Kwikzauber", "Die Schrift an der Wand", "Allein", "Alraunen", "Freies Spiel"]
const WAND := Vector3(298.3, Annex.Y0 + 2.15, -29.92)      # Schrift im Klassenflur, vor dem Mädchenklo
const PFUETZE := Vector3(298.3, Annex.Y0, -27.5)

# Die Szene an der Wand: Ort relativ zur Schrift (x = von der Wand weg, z = quer), auf den Klassenflur gedreht
static func K(p: Vector3) -> Vector3:
	return Vector3(298.3 - (p.z + 33.0), Annex.Y0 + p.y, -29.92 + p.x + 3.66)

# Die Nächte allein: Ort im langen Flur (x quer, z längs)
static func F(p: Vector3) -> Vector3:
	return Vector3(279.0 + p.x, Annex.Y0 + p.y, p.z * 0.945 + 33.9)

var stein := false
var _stein_alt: Array = []
var _schrift: MeshInstance3D
var zu := false                                      # R: Augen (oder Ohren) zu
var _dunkel: ColorRect

func run(start := 0) -> void:
	_welt()
	tuer3.locked_msg = "Der dritte Stock ist wieder zu. Der Hund wohnt jetzt woanders. Der Sabber ist geblieben."
	g.ui.set_money(g.sickel, true)
	_dunkel = ColorRect.new()
	_dunkel.color = Color(0.01, 0.006, 0.004, 0.0)
	_dunkel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dunkel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.ui.full.add_child(_dunkel)
	g.ui.full.move_child(_dunkel, 0)
	g.level_root.tree_exiting.connect(func(): if is_instance_valid(_dunkel): _dunkel.queue_free())
	var steps := [step_auto, step_kwik, step_schrift, step_allein, step_alraunen, step_frei]
	for i in range(start, steps.size()):
		g.write_save(5, i)
		await steps[i].call(i == start)
		g.ui.set_objective("")

func taste(aktion: String) -> String:
	return g.settings.name_von(aktion)

# ---------------- Mrs. Norris aus Stein ----------------
func norris_stein(p: Vector3, yaw: float) -> void:
	if not stein:
		stein = true
		var m := HdMat.paint(Color(0.42, 0.41, 0.38), "castle_wall_slates", 2.2, 1.0, 0.7)
		for mi: MeshInstance3D in g.cat.model.find_children("*", "MeshInstance3D", true, false):
			_stein_alt.append([mi, mi.material_override])
			mi.material_override = m
	_cat_starr(true)
	g.switch_actor(g.filch)
	g.no_switch = true
	g.cat_pinned = true
	g.cat.set_physics_process(false)
	g.cat.global_position = p
	g.cat.yaw = yaw
	g.cat.model.rotation = Vector3(0, yaw, 0)

func _cat_starr(v: bool) -> void:
	if g.cat.cat_anim:
		g.cat.cat_anim.starr = v
	g.cat.model.process_mode = Node.PROCESS_MODE_DISABLED if v else Node.PROCESS_MODE_INHERIT

func norris_lebt() -> void:
	if not stein:
		return
	stein = false
	_cat_starr(false)
	for e in _stein_alt:
		if is_instance_valid(e[0]):
			(e[0] as MeshInstance3D).material_override = e[1]
	_stein_alt.clear()
	g.cat.model.rotation = Vector3(0, g.cat.yaw, 0)
	g.cat.set_physics_process(true)
	g.cat_pinned = false
	g.no_switch = false

const KORB := Vector3(1.4, Annex.Y0 + 0.12, -61.0)

func _neuer_abend(p: Vector3, yaw: float) -> void:
	g.control_lock = true
	await g.ui.fade(1.0, 0.01)
	_night()
	fresh_place(p, yaw)
	g.control_lock = false

func _warte_auf(p: Vector3, r: float, ziel: String, hoch := 2.4) -> void:
	g.ui.set_objective(ziel)
	var mk = g.add_marker(func(): return Klassen.TOR if annex.zone_of(p) == "klassen" and annex.zone_of(g.active.global_position) == "" else p, hoch)
	var da := { "v": false }
	g.skip_fn = func(): da.v = true
	await g.wait_until(func(): return da.v or (g.active.global_position.distance_to(p) < r))
	g.skip_fn = Callable()
	g.remove_marker(mk)
	g.ui.set_objective("")

# ================================================================ 0: Auto im Baum
func step_auto(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	ui.show_hud(false)
	await ui.fade(1.0, 0.01)
	_night()
	var O := Weide.ORT
	var W_: Weide = g.grounds.weide
	fresh_place(Vector3(10.0, Grounds.Y, 14.0), PI / 3)
	await ui.show_card("Jahr 2 · Kapitel 5", "Ein ganz ruhiges Jahr", "Erster September. Die Schüler sitzen beim Festessen. Alle bis auf zwei.", 3.8)
	ui.fade(0.0, 1.0)
	ui.show_hud(true)
	await g.say([
		["filch", "Hörst du das, meine Süße? Ruhe. Zwei Monate Ruhe, und jetzt fängt ein ganz, ganz ruhiges Jahr an."],
		["norris", "Mrrr … mrau?"], ["filch", "Was guckst du denn so in den Himmel?"]])
	# das Auto kommt
	W_.zahm = true
	g.cine_begin()
	var auto := HdProps.make("Auto", Vector3.ZERO)
	g.lnode(auto)
	for sd in [-0.52, 0.52]:
		var sl := SpotLight3D.new()
		auto.add_child(sl)
		sl.position = Vector3(sd, 0.66, 1.95)
		sl.rotation = Vector3(-0.1, PI, 0)
		sl.light_color = Color(1.0, 0.9, 0.65)
		sl.light_energy = 5.0
		sl.spot_range = 26.0
		sl.spot_angle = 24.0
	var von := O + Vector3(-30.0, 26.0, -58.0)
	var mitte := O + Vector3(-9.0, 16.0, -22.0)
	var krone := O + Vector3(-1.2, 5.6, -1.9)
	var flug := func(k: float):
		var p := von.lerp(mitte, k).lerp(mitte.lerp(krone, k), k)
		var q: Vector3 = (mitte - von).lerp(krone - mitte, k).normalized()
		auto.global_position = p + Vector3(0.5 * sin(k * 21.0), 0.45 * sin(k * 17.0), 0)
		auto.rotation = Vector3(-asin(q.y) * 0.8 + 0.09 * sin(k * 26.0), atan2(q.x, q.z), 0.22 * sin(k * 13.0))
	flug.call(0.0)
	g.audio.play("motor", 0.0)
	g.cine_shot(g.filch.global_position + Vector3(-1.6, 1.0, -2.6), von.lerp(mitte, 0.4), 52.0)
	var tw: Tween = g.create_tween()
	tw.tween_method(flug, 0.0, 1.0, 4.2)
	var t0: float = g.t
	while tw.is_running() and not g.cine_skip:
		var k: float = (g.t - t0) / 4.2
		if k < 0.62:
			g.cine_shot(g.filch.global_position + Vector3(-1.6, 1.0, -2.6), auto.global_position, 44.0)
		else:
			g.cine_shot(O + Vector3(-10.0, 2.2, 7.0), auto.global_position.lerp(krone, 0.4), 56.0)
		if fmod(k, 0.31) < 0.02:
			g.audio.play("hupe", -6.0)
		await g.get_tree().process_frame
	if tw.is_running():
		tw.kill()
	auto.global_position = krone
	auto.rotation = Vector3(0.75, 0.4, 0.5)
	g.audio.play("clank", 3.0, 0.45)
	g.audio.play("clank", 0.0, 0.8)
	g.cam_shake = 0.9
	W_._staub(O + Vector3(-1.0, 4.5, -1.5))
	await g.cine_wait(0.5)
	# Die Weide schüttelt das Auto heraus
	var ab: Tween = auto.create_tween()
	ab.tween_property(auto, "rotation", Vector3(0.5, 0.9, 0.9), 0.35)
	ab.tween_property(auto, "rotation", Vector3(0.8, 0.2, 0.3), 0.3)
	var unten := O + Vector3(-10.6, 0.0, 5.4)
	ab.tween_method(func(k: float):
		auto.global_position = krone.lerp(unten, k) + Vector3(0, 1.6 * sin(k * PI) , 0)
		auto.rotation = Vector3(lerpf(0.8, 0.0, k), lerpf(0.2, -2.0, k), lerpf(0.3, 0.0, k)), 0.0, 1.0, 0.9)
	await g.cine_wait(1.6)
	if ab.is_running():
		ab.kill()
	auto.global_position = unten
	auto.rotation = Vector3(0.0, -2.0, 0.0)
	g.audio.play("clank", 2.0, 0.55)
	W_._staub(unten)
	var harry := npc("g_harry", unten + Vector3(-0.75, 0, 1.55), -PI / 3, "student")      # neben dem Auto, nicht davor
	var ron := npc("g_ron", unten + Vector3(-1.85, 0, 1.25), -PI / 2, "student")
	g.cine_shot(unten + Vector3(-5.4, 1.7, 1.8), unten + Vector3(-1.0, 1.0, 0.0), 44.0)
	await g.cine_wait(0.8)
	await ui.say([["ron", "Mein Zauberstab! Guck dir meinen ZAUBERSTAB an!"], ["harry", "Vielleicht hat uns keiner gesehen."], ["filch", "ICH. HAB. ALLES. GESEHEN."]])
	g.control_lock = true
	g.audio.play("motor", -2.0, 1.2)
	g.audio.play("hupe", -3.0)
	var haut: Tween = auto.create_tween()       # beleidigt fährt es allein in den Wald
	haut.tween_property(auto, "global_position", unten + Vector3(-26.0, 0, -11.9), 3.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await g.cine_wait(2.2)
	auto.visible = false
	g.place_actor(g.filch, unten + Vector3(-4.0, 0, 1.3), PI / 2)
	g.place_actor(g.cat, unten + Vector3(-3.8, 0, 2.1), PI / 2)
	var sn := npc("g_snape", unten + Vector3(-3.6, 0, -1.8), PI / 3)
	harry.face_point(g.filch.global_position)
	ron.face_point(sn.global_position)
	g.cine_shot(unten + Vector3(1.2, 1.8, 3.2), unten + Vector3(-2.8, 1.25, 0), 46.0)
	await ui.say([
		["snape", "Ein fliegendes Muggelauto. Sieben Muggel haben es gesehen. Und eine sehr alte Weide wurde … verletzt."],
		["filch", "Der BAUM? Und der RASEN? Und wer sammelt den SCHROTT auf?!"],
		["snape", "Sie beide kommen mit mir. Und der Schrott, Argus … nun. Das ist Hausmeistersache."],
		["ron", "(flüstert) Können wir nicht lieber beim Baum bleiben?"]])
	g.control_lock = true
	await ui.fade(1.0, 0.6)
	for n in [harry, ron, sn, auto]:
		n.queue_free()
	g.cine_end()
	await _schrott()

const SCHROTT := [["Auto_Stossstange", Vector3(-4.6, 0.06, 2.6), "Stoßstange"], ["Auto_Spiegel", Vector3(3.0, 0.08, 4.4), "Außenspiegel"], ["Auto_Radkappe", Vector3(4.8, 0.02, -2.6), "Radkappe"],
	["Auto_Auspuff", Vector3(-1.6, 0.05, -5.0), "Auspuff"], ["Stab_Geknickt", Vector3(0.6, 0.03, 2.3), "ein halber Zauberstab"]]

func _schrott() -> void:
	var ui: GameUI = g.ui
	var O := Weide.ORT
	var W_: Weide = g.grounds.weide
	var liste: Array = SCHROTT.duplicate()
	var st := { "n": 0 }
	var weg: Array = []
	fresh_place(O + Vector3(-13.0, 0, 1.0), PI / 2)
	g.control_lock = false
	W_.zahm = false
	await g.say([["filch", "Fünf Teile. Alle genau da, wo der Baum hinhaut. Natürlich."], ["filch", "Siehst du den dicken Knubbel unten am Stamm, meine Süße? Pomona sagt, wenn man da draufdrückt, hält der Baum still. Du bist klein. Und du hast noch … einige Leben."], ["norris", "MRAU."]])
	ui.tip("Roter Kreis = da schlägt der Baum hin. Der [b]Knoten[/b] glimmt unten am Stamm: Mrs. Norris ([b]Q[/b]) drückt ihn mit der Pfote, dann ist 16 Sekunden Ruhe.", 9.0)
	for e in liste:
		var p: Vector3 = O + e[1]
		var o := HdProps.make(e[0], p, randf() * TAU, { "scale": 1.0 if e[0] != "Stab_Geknickt" else 1.4 })
		g.lnode(o)
		var mk = g.add_marker(p, 1.0)
		var it: Dictionary = g.add_interact({ "pos": Vector3(p.x, O.y, p.z), "r": 1.3, "who": "filch", "hold": 0.5, "sound": "pickup", "label": "%s aufheben" % e[2], "on_done": func():
			st.n += 1
			g.audio.play("pickup")
			g.remove_marker(mk)
			o.queue_free() })
		weg.append([o, mk, it])
	g.skip_fn = func(): st.n = 5
	var km = null             # Pfeil über dem Knoten, solange man als Mrs. Norris unterwegs ist
	while st.n < 5:
		var will: bool = g.active == g.cat and W_.ruhe_t <= 0.0
		if will and km == null:
			km = g.add_marker(O + Weide.KNOTEN + Vector3(-0.45, 0, 0), 0.9)
		elif not will and km != null:
			g.remove_marker(km)
			km = null
		ui.set_objective("Sammle den [b]Schrott[/b] unter der Peitschenden Weide ein: [b]%d/5[/b]%s" % [st.n, "\n[color=#3f7d3a]Der Baum hält still: noch %d s[/color]" % int(ceil(W_.ruhe_t)) if W_.ruhe_t > 0.0 else ""])
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	if km != null:
		g.remove_marker(km)
	for e in weg:
		if is_instance_valid(e[0]) and not (e[0] as Node).is_queued_for_deletion():
			(e[0] as Node).queue_free()
			g.remove_marker(e[1])
			g.remove_interact(e[2])
	ui.set_objective("")
	W_.zahm = true
	if g.active != g.filch:
		g.switch_actor(g.filch)
	g.audio.play("success")
	await g.say([
		["filch", "Stoßstange, Spiegel, Radkappe, Auspuff. Und ein halber Zauberstab. Den … behalt ich mal. Zur Sicherheit."],
		["norris", "Mrr?"], ["filch", "Nur so. Einfach nur so. Guck nicht so!"]])
	W_.zahm = false
	g.add_ansehen(4.0, "Schrott beseitigt")
	g.add_sickel(10, "Schrottprämie")

# ================================================================ 1: Kwikzauber
const LEKTIONEN := [
	["Lektion 1: Licht machen", 4, "Die Kerze … geht AUS."],
	["Lektion 2: Eine Feder schweben lassen", 6, "Die Feder schwebt! … Mrs. Norris hat geniest."],
	["Lektion 3: Sauberzaubern", 8, "Der Fleck wandert. Vom Boden. An die Decke."]]

func step_kwik(fresh: bool) -> void:
	var ui: GameUI = g.ui
	if fresh:
		_day()
	g.control_lock = true
	await ui.fade(1.0, 0.4)
	_day()
	g.place_actor(g.filch, Vector3(0.3, Y0, -62.4), PI)
	g.place_actor(g.cat, Vector3(1.5, Y0, -62.6), PI)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	annex._update_zone()
	var heft := annex.pr("Kwikzauber", Vector3(0.45, 0.83, -63.7), 0.3)
	ui.show_hud(false)
	await ui.show_card("", "Eine Woche später", "Die Bürotür ist abgeschlossen. Zweimal.", 2.4)
	ui.fade(0.0, 0.8)
	await g.say([
		["filch", "Tür zu? Tür zu. Vorhang? … Wir haben kein Fenster. Gut."],
		["filch", "„KWIKZAUBER. Der Fernkurs für alle, bei denen es bisher nicht geklappt hat.“ Diskret, steht da. In großen goldenen Buchstaben."],
		["norris", "Mrau."], ["filch", "Ich bin KEIN Squib. Ich bin … ein Spätzünder."]])
	g.control_lock = true
	var stab := Duel.stab_an(g.filch)
	g.filch.rig.idle_type = "wand"
	g.cine_begin()
	g.cine_shot(Vector3(-1.5, Y0 + 1.7, -65.4), Vector3(0.3, Y0 + 1.25, -62.6), 46.0)
	var patzer := 0
	for i in LEKTIONEN.size():
		var L: Array = LEKTIONEN[i]
		patzer += await _schwingen(L[0], L[1], i)
		await _wirkung(i, L[2])
	g.cine_end()
	ui.set_objective("")
	g.audio.play("clank", -6.0, 1.4)
	# Harry steht in der Tür
	var bt: Node3D = annex.tuer_bei(Vector3(0, Y0, -59.06), 2.0)
	var hp := npc("g_harry", Vector3(0.3, Y0, -60.3), PI, "student")
	if bt:
		annex.tuer_raus(bt, hp, [Vector3(0.3, Y0, -60.4)], 1.5)
	g.filch.rig.tinker = false
	g.filch.rig.idle_type = ""
	g.filch.yaw = 0.0
	await g.say([
		["harry", "Äh. Mr. Filch? Die Tür war offen."], ["filch", "Sie war ZWEIMAL abgeschlossen!"], ["harry", "Zweimal ist … wieder offen."],
		["filch", "Du tropfst. Du tropfst SCHLAMM auf meinen … was guckst du da? Das ist nicht meins! Das ist … für einen Freund!"],
		["harry", "„Kwikzauber“?"]])
	var c := 0
	if g.dev_mode == "":
		c = await g.choose("Was sagt Filch?", ["„RAUS! Und kein Wort! Zu NIEMANDEM!“", "„… Bitte sag’s keinem.“", "„Das ist BEWEISMATERIAL. Konfisziert. Von mir. Bei mir.“"], "Harry Potter hat das Heft gesehen.")
	g.control_lock = true
	match c:
		1:
			await g.say([["harry", "Ich sag nichts. Versprochen."], ["filch", "…"], ["filch", "Der Schlamm. Den … den mach ich schon weg. Geh."], ["erzaehler", "Es ist das Netteste, was Argus Filch in diesem Jahrzehnt gesagt hat."]])
			g.ruf.nudge("schueler", 8.0)
			w["kwik"] = "bitte"
		2:
			await g.say([["harry", "Sie haben sich selbst konfisziert?"], ["filch", "Der Hausmeister ist unbestechlich. Auch bei sich."], ["harry", "… Respekt."]])
			g.ruf.nudge("schueler", 3.0)
			w["kwik"] = "beweis"
		_:
			await g.say([["harry", "Ich geh ja schon!"], ["filch", "RENN! NEIN! NICHT RENNEN!"], ["erzaehler", "Bis zum Abendessen weiß es die ganze Schule. Aber nicht von Harry. Von den Porträts."]])
			g.ruf.nudge("schueler", -4.0)
			w["kwik"] = "raus"
	annex.geh_raus(hp, 2.6 if c == 0 else 1.7, bt)
	await g.wait(1.6)
	if is_instance_valid(stab):
		stab.queue_free()
	heft.queue_free()
	if patzer <= 3:
		g.add_ansehen(2.0, "Sauber geschwungen")
		await g.say([["filch", "Und trotzdem. Die Handbewegung war gut. Hast du die Handbewegung gesehen?"], ["norris", "Mrrr."]])
	g.control_lock = false

# Zauberstab-Schwung: Richtungen im Takt nachmachen. Gibt die Zahl der Patzer zurück.
func _schwingen(titel: String, n: int, stufe: int) -> int:
	var akt := ["move_f", "move_b", "move_l", "move_r"]
	var pfeil := { "move_f": "↑", "move_b": "↓", "move_l": "←", "move_r": "→" }
	var folge: Array = []
	for i in n:
		folge.append(akt.filter(func(a): return folge.is_empty() or a != folge.back()).pick_random())
	var tafel := RichTextLabel.new()
	tafel.bbcode_enabled = true
	tafel.scroll_active = false
	tafel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tafel.add_theme_font_size_override("normal_font_size", 54)
	tafel.add_theme_font_size_override("bold_font_size", 66)
	tafel.add_theme_constant_override("outline_size", 12)
	tafel.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	tafel.anchor_left = 0.0; tafel.anchor_right = 1.0; tafel.anchor_top = 0.62; tafel.anchor_bottom = 0.9
	g.ui.full.add_child(tafel)
	var i := 0
	var fehl := 0
	var frist := 2.6 - stufe * 0.45
	var rest := frist + 1.2
	g.audio.play("paper", -4.0)
	while i < n:
		var dt: float = g.get_process_delta_time()
		if g.state == "play":
			rest -= dt
			var druck := ""
			for a in akt:
				if Input.is_action_just_pressed(a):
					druck = a
			if g.dev_mode != "" and OS.get_environment("SELBST") == "" and rest < frist - 0.25:
				druck = folge[i]
			if g.cine_skip:
				break
			if druck == folge[i]:
				i += 1
				rest = frist
				g.audio.play("whoosh", -9.0, 1.1 + i * 0.07)
				if g.filch.rig:
					g.filch.rig.tinker = i % 2 == 1
			elif druck != "" or rest <= 0.0:
				fehl += 1
				rest = frist
				g.audio.play("clank", -10.0, 1.6)
				g.bubble(g.filch, ["Aua! Mein Auge!", "Nein. Andersrum.", "Das war der falsche Arm.", "Wer hat das GEDRUCKT?!"].pick_random(), 1.3, 2.1)
		var z := "[center][font_size=26]%s[/font_size]\n" % titel
		for k in n:
			var s := "%s" % pfeil[folge[k]]
			z += ("[color=#6fbf62]%s[/color]  " % s) if k < i else (("[b][color=#ffd982]%s[/color][/b]  " % s) if k == i else ("[color=#8a8072]%s[/color]  " % s))
		if i < n:
			z += "\n[font_size=22]Taste [b]%s[/b]   [color=#c98a1b]%s[/color][/font_size]" % [taste(folge[i]), Chapter4.balken(clampf(rest / frist, 0.0, 1.0), 12)]
		tafel.text = z + "[/center]"
		await g.get_tree().process_frame
	tafel.queue_free()
	if g.filch.rig:
		g.filch.rig.tinker = false
	return fehl

func _wirkung(i: int, text: String) -> void:
	g.audio.play("whoosh", 0.0, 0.8)
	var f: Vector3 = g.filch.global_position
	match i:
		0:
			g.audio.play("fail", -8.0)
			g.bubble(g.filch, "LICHT!", 1.4, 2.1)
		1:
			var fd := HdProps.make("Feder_Weiss", f + Vector3(-0.5, 0.95, -0.9))
			g.lnode(fd)
			var tw := fd.create_tween()
			tw.tween_property(fd, "global_position", f + Vector3(-0.2, 2.1, -0.7), 0.8).set_trans(Tween.TRANS_SINE)
			tw.parallel().tween_property(fd, "rotation", Vector3(1.0, 4.0, 0.6), 0.8)
			tw.tween_property(fd, "global_position", f + Vector3(0.6, 0.05, -0.5), 1.5).set_trans(Tween.TRANS_SINE)
			tw.tween_callback(fd.queue_free)
			g.audio.play("meow", -2.0, 1.7)
			g.bubble(g.cat, "Hatschi!", 1.4, 0.8)
		2:
			g.audio.play("splat", 0.0, 0.8)
			g.cam_shake = 0.25
	await g.ui.say([["erzaehler", text], ["filch", ["Das zählt. Dunkelheit ist auch eine Art Licht.", "ICH war das! Hast du gesehen? ICH!", "… Das ist jetzt Magie. Das wischt man nicht."][i]]])
	g.control_lock = true

# ================================================================ 2: Die Schrift an der Wand
func _schrift_an(sichtbar := true) -> void:
	if _schrift == null:
		_schrift = MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(5.2, 2.6)
		_schrift.mesh = q
		var m := StandardMaterial3D.new()
		m.albedo_texture = load("res://assets/bilder/schrift.png")
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 0.25
		m.metallic_specular = 0.6
		_schrift.material_override = m
		_schrift.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.lnode(_schrift)
		_schrift.global_position = WAND
		_schrift.rotation.y = 0.0
		var pf := HdProps.make("Pfuetze_Wasser", PFUETZE + Vector3(0, 0.01, 0), 0.4, { "scale": 1.35 })
		g.lnode(pf)
		pf = HdProps.make("Pfuetze_Wasser", PFUETZE + Vector3(3.4, 0.012, 1.2), 2.4, { "scale": 0.8 })
		g.lnode(pf)
	_schrift.visible = sichtbar

const FLUESTER := [[Vector3(281.9, Annex.Y0, 5.4), "… komm …"], [Vector3(281.9, Annex.Y0, -5.6), "… so hungrig … so lange …"], [Vector3(284.6, Annex.Y0, -23.0), "… zerreißen … (oder war es zerkratzen?)"], [Vector3(301.0, Annex.Y0, -23.0), "… ins Wasser … ins Wassssser …"]]

func step_schrift(fresh: bool) -> void:
	var ui: GameUI = g.ui
	_schrift_an(false)
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_night()
	ui.show_hud(false)
	await ui.show_card("31. Oktober", "Halloween, schon wieder", "Letztes Jahr war es ein Troll. Schlimmer kann es ja nicht werden.", 3.2)
	g.place_actor(g.filch, Vector3(0.6, Y0, -62.4), PI)
	g.place_actor(g.cat, Vector3(279.6, Y0, 12.6), PI)
	g.cat_pinned = true
	g.switch_actor(g.cat)
	g.no_switch = true
	g.set_camera_behind(g.cat)
	g.update_camera(1.0)
	annex._update_zone()
	ui.fade(0.0, 1.0)
	ui.show_hud(true)
	g.control_lock = false
	await g.say([["erzaehler", "Filch bügelt seinen Mantel. Mrs. Norris macht die Runde allein. Sie macht sie sowieso immer allein. Er läuft nur mit."],
		["norris", "Mrr?"], ["erzaehler", "Da ist etwas. In der Wand. Genau da, wo das Kupferrohr läuft."]])
	annex.sperre = "Mrr. (Erst das Ding in der Wand.)"
	for f in FLUESTER:
		var p: Vector3 = f[0]
		var st := { "v": false }
		ui.set_objective("[b]Mrs. Norris:[/b] Folge dem [b]Rohr[/b] an der Wand und lausche dem [b]Flüstern[/b].")
		var mk = g.add_marker(p, 1.2)
		var it: Dictionary = g.add_interact({ "pos": p, "r": 1.5, "who": "cat", "label": "An der Wand lauschen", "hold": 0.8, "sound": "zischen", "on_done": func(): st.v = true })
		g.skip_fn = func(): st.v = true
		await g.wait_until(func(): return st.v)
		g.skip_fn = Callable()
		g.remove_interact(it)
		g.remove_marker(mk)
		var o := Node3D.new()
		g.lnode(o)
		o.global_position = Vector3(282.7, p.y + 1.2, p.z) if p.z > -20.0 else Vector3(p.x, p.y + 1.2, -22.3)
		g.bubble(o, f[1], 2.8, 0.0)
		g.audio.play("zischen", -2.0, 0.6)
		g.cam_shake = 0.12
		g.get_tree().create_timer(4.0).timeout.connect(func(): if is_instance_valid(o): o.queue_free())
	await _warte_auf(Vector3(305.4, Y0, -26.0), 1.7, "Es kommt aus dem [b]Mädchenklo[/b]. Die Tür steht offen.", 1.6)
	await _becken()
	annex.sperre = ""
	# Zwischensequenz: Spiegelbild in der Pfütze
	g.cine_begin()
	var B_ := Basilisk.new()
	g.lnode(B_)
	B_.setup(g)
	g.place_actor(g.cat, PFUETZE + Vector3(-0.9, 0, 0.2), PI / 2)
	ui.fade(0.0, 0.5)
	g.cine_shot(PFUETZE + Vector3(-2.2, 0.32, 1.4), PFUETZE + Vector3(-0.4, 0.25, 0.0), 40.0)
	await g.cine_wait(1.4)
	await ui.say([["norris", "Mrau?"]])
	g.control_lock = true
	B_.los([PFUETZE + Vector3(17.0, 0, 1.5), PFUETZE + Vector3(9.0, 0, 1.5), PFUETZE + Vector3(4.4, 0, 0.0), PFUETZE + Vector3(2.2, 0, 0.1)], 5.2)
	g.cine_shot(PFUETZE + Vector3(-2.6, 0.42, 1.1), PFUETZE + Vector3(3.0, 0.75, -0.05), 44.0)
	g.audio.play("zischen", 2.0, 0.6)
	await g.cine_wait(2.6)
	B_.unterwegs = false
	g.audio.play("alert", -4.0, 0.5)
	await g.cine_wait(0.5)
	ui.fade_rect.color = Color(0.95, 0.85, 0.3, 0.0)
	await ui.fade(1.0, 0.12)
	ui.fade_rect.color = Color(0, 0, 0, 1)
	B_.queue_free()
	annex.swing_door(annex.klassentueren["klo"], 0.0)
	g.cine_end()
	g.control_lock = true
	await g.wait(1.0)
	# Filch sucht sie
	_schrift_an(true)
	_haengt()
	g.place_actor(g.filch, Vector3(0.3, Y0, -61.6), 0.0)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	annex._update_zone()
	ui.fade(0.0, 1.0)
	g.control_lock = false
	await g.say([["filch", "Mrs. Norris? Abendessen! Es gibt Hering! … Mrs. Norris?"]])
	var leute := {}
	for e in [["harry", "g_harry", Vector3(0.4, 0, -31.8), -PI / 2], ["ron", "g_ron", Vector3(0.9, 0, -32.8), -PI / 2], ["hermine", "g_hermine", Vector3(0.7, 0, -33.9), -PI / 2],
			["draco", "g_draco", Vector3(1.6, 0, -30.0), -2.0], ["x0", "s1", Vector3(2.3, 0, -29.0), -2.2], ["x1", "s3", Vector3(2.6, 0, -31.0), -1.8], ["x2", "s5", Vector3(2.4, 0, -34.6), -1.3], ["x3", "s6", Vector3(1.7, 0, -28.2), -2.4]]:
		var n := npc(e[1], K(e[2]), e[3] - PI / 2, "student")
		n.look_target = null
		leute[e[0]] = n
	ui.tip("Mrs. Norris ist nicht da. [b]Q[/b] geht ins Leere.", 5.0)
	await _warte_auf(Vector3(293.6, Y0, -26.4), 3.4, "Such [b]Mrs. Norris[/b]. Sie wollte zu den [b]Klassenzimmern[/b] (Tür im Korridor).")
	leute["filch"] = g.filch
	leute["norris"] = g.cat
	g.cine_begin()
	g.place_actor(g.filch, K(Vector3(-0.9, 0, -34.9)), -0.9 - PI / 2)
	g.cine_shot(K(Vector3(3.2, 1.7, -28.0)), WAND + Vector3(0.6, -0.4, 0), 62.0)
	await g.cine_wait(2.2)
	await _reden(leute, [["draco", "Feinde des Erben, zittert! Ihr seid die Nächsten!"], ["filch", "Was ist hier los? Wer schmiert hier — das geht doch NIE wieder raus, das ist —"]])
	g.cine_shot(WAND + Vector3(2.3, -0.5, 1.9), WAND + Vector3(1.75, -0.35, 0.1), 38.0)
	g.audio.play("alert", -6.0, 0.4)
	await g.cine_wait(1.8)
	await _reden(leute, [["filch", "… Mrs. Norris?"], ["filch", "Meine Katze. MEINE KATZE! Was habt ihr mit Mrs. Norris gemacht?!"], ["filch", "DU! Du hast sie umgebracht! Du hast mein Heft gesehen und dann — ICH BRING DICH —"]])
	var du := npc("g_dumbledore", K(Vector3(0.9, 0, -39.6)), -PI / 2)
	var mc := npc("g_mcgonagall", K(Vector3(1.9, 0, -39.2)), -PI / 2)
	var lo := npc("g_lockhart", K(Vector3(-0.2, 0, -39.8)), -PI / 2)
	leute["dumbledore"] = du
	leute["mcgonagall"] = mc
	leute["lockhart"] = lo
	du.go([K(Vector3(0.2, 0, -36.2))], 1.6)
	mc.go([K(Vector3(1.4, 0, -36.4))], 1.6)
	lo.go([K(Vector3(-1.9, 0, -36.6))], 1.6)
	await g.cine_wait(2.2)
	await _reden(leute, [["dumbledore", "ARGUS."], ["dumbledore", "Sie ist nicht tot, Argus."], ["filch", "Nicht … tot?"], ["dumbledore", "Versteinert. Wodurch, kann ich nicht sagen."],
		["lockhart", "Ich wusste es sofort! Genau diesen Fluch habe ich in Ouagadougou besiegt. Kapitel elf. Signiert drei Sickel."], ["filch", "Fragen Sie IHN! Er war's! Er weiß, dass ich ein … dass ich ein …"],
		["filch", "… ein Squib bin."], ["hermine", "…"], ["dumbledore", "Kein Zweitklässler kann das, Argus. Aber Professor Sprout hat junge Alraunen. Sobald sie groß sind, machen wir Mrs. Norris wieder gesund."],
		["lockhart", "ICH braue den Trank! Ich könnte es im Schlaf!"], ["snape", "Ich glaube, der Zaubertranklehrer hier bin ich."], ["filch", "Wie lange?"], ["dumbledore", "Bis zum Frühling."]])
	g.cine_shot(K(Vector3(-0.2, 1.5, -36.2)), g.filch.global_position + Vector3(0, 1.5, 0), 30.0)
	await ui.say([["filch", "Bis zum Frühling."]])
	g.control_lock = true
	await ui.fade(1.0, 1.4)
	g.cine_end()
	for k in leute:
		if leute[k] is Npc and is_instance_valid(leute[k]):
			(leute[k] as Npc).queue_free()

# hängt am Schwanz vom Fackelhalter
# Im Mädchenklo: die mittleren Waschbecken versinken im Boden, dahinter klafft ein Rohr
func _becken() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	annex.swing_door(annex.klassentueren["klo"], 1.0)
	await ui.fade(1.0, 0.4)
	annex.set_bath_door(false)
	g.place_actor(g.cat, Vector3(22.5, Y0, -17.6), 0.0)
	annex._update_zone()
	g.cine_begin()
	g.cine_shot(Vector3(24.2, Y0 + 1.0, -19.2), Vector3(22.3, Y0 + 0.7, -12.4), 52.0)
	ui.fade(0.0, 0.5)
	await g.cine_wait(0.8)
	await ui.say([["norris", "Mrr?"], ["erzaehler", "Es tropft. Es zischt. Und die Waschbecken … bewegen sich."]])
	g.control_lock = true
	var n := Node3D.new()
	g.lnode(n)
	n.global_position = Vector3(22.5, Y0, -12.1)
	n.rotation.y = PI
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2.3, 1.26)
	mi.mesh = q
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/secret_hole.gdshader")
	for e in [["size", q.size], ["bogen", 1.0], ["zacken", 0.05], ["tiefe", 6.0], ["open_k", 1.0], ["stein", HdMat.tex(HdMat.TEX_STEIN, "diff")]]:
		m.set_shader_parameter(e[0], e[1])
	mi.material_override = m
	mi.position = Vector3(0, 0.64, 0.05)
	n.add_child(mi)
	var paar: Array = [annex.sinks[1], annex.sinks[2]]
	var hoehe: Array = paar.map(func(x): return x.position.y)
	g.audio.play("donner0", -8.0, 0.8)
	for i in 2:
		var tw: Tween = paar[i].create_tween()
		tw.tween_property(paar[i], "position:y", hoehe[i] - 1.3, 2.2).set_trans(Tween.TRANS_SINE)
	g.cam_shake = 0.35
	await g.cine_wait(2.3)
	g.cine_shot(Vector3(22.9, Y0 + 0.55, -18.6), Vector3(22.5, Y0 + 0.6, -12.2), 40.0)
	var B_ := Basilisk.new()
	g.lnode(B_)
	B_.setup(g)
	B_.los([Vector3(22.5, Y0, 2.0), Vector3(22.5, Y0, -9.0), Vector3(22.4, Y0, -13.2), Vector3(22.2, Y0, -15.0)], 4.4)
	g.audio.play("zischen", 2.0, 0.6)
	await g.cine_wait(2.7)
	g.audio.play("meow", 2.0, 1.3)
	g.place_actor(g.cat, g.cat.global_position, PI)
	await ui.fade(1.0, 0.18)
	B_.queue_free()
	n.queue_free()
	for i in 2:
		paar[i].position.y = hoehe[i]
	g.cine_end()
	g.control_lock = true
	await g.wait(0.5)

func _haengt() -> void:
	norris_stein(WAND + Vector3(1.75, 0.35, 0.25), 0.0)
	g.cat.model.rotation = Vector3(PI / 2.0 - 0.12, 0, 0)

func _reden(leute: Dictionary, zeilen: Array) -> void:
	for z in zeilen:
		var n = leute.get(z[0])
		if n != null and is_instance_valid(n):
			var p: Vector3 = (n as Node3D).global_position
			var hh := 1.55 if z[0] == "filch" or (n is Npc and (n as Npc).head_h > 1.95) else 1.32
			var y: float = n.yaw
			var r := Vector3(sin(y + 0.35), 0, cos(y + 0.35))
			g.cine_shot(p + r * 1.9 + Vector3(0, hh + 0.05, 0), p + Vector3(0, hh, 0), 36.0)
			if n is Npc:
				(n as Npc).talking_until = (n as Npc).t + 60.0
		await g.ui.say([z])
		g.control_lock = true
		if n is Npc and is_instance_valid(n):
			(n as Npc).talking_until = 0.0

# ================================================================ 3: Allein
const SPUREN := [
	[Vector3(281.4, Annex.Y0, -14.6), "Versengten Fleck untersuchen", "Brandflecken. Feuerwerk? Nein. Das hier ist … glatt. Wie von einem heißen Blick. Ha. Blödsinn. Weasleys."],
	[Vector3(276.6, Annex.Y0, -8.0), "Spinnen am Fenster ansehen", "Alle Spinnen hauen ab. In einer Reihe. Ordentlicher als jede Klasse, die ich kenne."],
	[Vector3(281.3, Annex.Y0, 5.0), "Abgestreifte Haut aufheben", "Eine … Socke? Sechs Meter lang. Wer hat denn SOLCHE Füße? Hagrid."],
	[PFUETZE + Vector3(0.6, 0, 0.6), "Wasser aufwischen", "Wasser aus dem Mädchenklo. Myrte. Immer Myrte. Und warum riecht das nach … Reptil?"]]
const ROHR_A := Vector3(282.74, Annex.Y0, -19.6)
const ROHR_B := Vector3(282.74, Annex.Y0, 11.0)

func step_allein(fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.2)
	_night()
	_schrift_an(true)
	norris_stein(KORB, PI * 0.8)
	fresh_place(Vector3(0.4, Y0, -62.0), PI / 2 + 0.5)
	norris_stein(KORB, PI * 0.8)
	g.control_lock = true
	ui.show_hud(false)
	await ui.show_card("November", "Allein", "Der Korb ist voll. Aber er schnurrt nicht.", 3.2)
	ui.show_hud(true)
	await g.say([["filch", "So. Schön warm zugedeckt. Der Hering steht … der Hering steht daneben. Falls du aufwachst."],
		["filch", "…"], ["filch", "Ich finde den, der das war. Ich finde ihn, und dann bügle ich ihn. Mit dem heißen Eisen."],
		["filch", "Ich heul nicht. Das ist Staub. Mir … mir kommt nur dauernd dieser Staub in die Augen."]])
	g.control_lock = false
	var fertig := { "n": 0, "erwischt": false }
	await _warte_auf(Vector3(279.0, Y0, 11.0), 5.0, "Geh in den [b]Flur mit den Klassenzimmern[/b] und such [b]Spuren[/b].")
	await g.say([["erzaehler", "Wer einem Basilisken in die Augen sieht, ist tot. Wer ihn nur im Spiegel oder in einer Pfütze sieht, wird zu Stein."],
		["erzaehler", "Argus Filch weiß nichts von einem Basilisken. Aber jedes Mal, wenn es zischt, muss er an seine Katze denken. Und dann sieht er vor lauter Tränen gar nichts mehr."]])
	ui.tip("Wenn es [b]zischt[/b], kommen Filch die Tränen: Halt [b]%s[/b] gedrückt ([b]Augen zu[/b]), bis es vorbei ist. Und geh aus dem Weg." % taste("zuhalten"), 11.0)
	var loecher: Array = [_rohr(ROHR_A), _rohr(ROHR_B)]
	var B_ := Basilisk.new()
	g.lnode(B_)
	B_.setup(g)
	var its: Array = []
	for i in SPUREN.size():
		var s: Array = SPUREN[i]
		var mk = g.add_marker(s[0], 1.4)
		var e := { "mk": mk, "it": null, "ok": false }
		e.it = g.add_interact({ "pos": s[0], "r": 1.4, "who": "filch", "hold": 2.4, "label": s[1], "sound": "paper" if i < 3 else "", "cond": func(): return not zu,
			"on_done": func():
				e.ok = true
				fertig.n += 1
				g.remove_marker(mk)
				g.audio.play("success", -6.0)
				g.bubble(g.filch, "Hm!", 1.2, 2.1)
				g.ui.toast(s[2], 5.5) })
		its.append(e)
	var haut := HdProps.make("Basilisk_Glied", SPUREN[2][0] + Vector3(0.6, 0.12, 0), 1.3, { "scale": 0.9, "mat": { "Schuppen": HdProps.material("Papier"), "Schuppen_Bauch": HdProps.material("Papier"), "Horn_Dunkel": HdProps.material("Papier") } })
	haut.scale.y = 0.3
	g.lnode(haut)
	var warte := 6.0
	var warn := 0.0
	var blick := 0.0
	var hin := true
	var vorbei := 0
	var schluchz := 0.0
	g.skip_fn = func(): fertig.n = 4
	while fertig.n < 4 or B_.unterwegs:
		var dt: float = g.get_process_delta_time()
		if fertig.n >= 4 and its.any(func(x): return not x.ok):       # übersprungen
			break
		if g.state == "play" and not g.control_lock and annex.zone_of(g.filch.global_position) == "klassen":
			zu = Input.is_action_pressed("zuhalten")
			_dunkel.color.a = move_toward(_dunkel.color.a, 0.965 if zu else 0.0, dt * 6.0)
			g.filch.speed_mul = 0.45 if zu else 1.0
			schluchz -= dt
			if zu and schluchz <= 0.0:
				schluchz = randf_range(1.6, 2.6)
				g.bubble(g.filch, ["*schnief*", "Blöder Staub …", "Meine Süße …", "*schneuz*", "Hering … sie mochte Hering …"].pick_random(), 1.6, 2.15)
			if not B_.unterwegs:
				if warn > 0.0:
					warn -= dt
					if warn <= 0.0:
						var x := -1.0 if randf() < 0.5 else 1.0
						var pts: Array = [ROHR_A + Vector3(1.4, 0, 0), ROHR_A + Vector3(-1.0, 0, 0.4), F(Vector3(x * 1.6, 0, -50.0)), F(Vector3(-x * 1.8, 0, -43.0)), F(Vector3(x * 1.5, 0, -36.0)), F(Vector3(-x * 1.2, 0, -29.5)), ROHR_B + Vector3(-1.1, 0, -0.8), ROHR_B + Vector3(1.4, 0, 0)]
						if not hin:
							pts.reverse()
						hin = not hin
						B_.los(pts, 3.7)
				else:
					warte -= dt
					if warte <= 0.0:
						warte = randf_range(8.0, 12.0)
						warn = 3.4
						vorbei += 1
						g.audio.play("zischen", 0.0, 0.7)
						var loch: Vector3 = ROHR_A if hin else ROHR_B
						var o := Node3D.new()
						g.lnode(o)
						o.global_position = loch + Vector3(-0.4, 1.3, 0)
						g.bubble(o, ["… sssso hungrig …", "… töten … ssss …", "… riecht nach … Hering …"][vorbei % 3], 2.6, 0.0)
						g.get_tree().create_timer(3.5).timeout.connect(func(): if is_instance_valid(o): o.queue_free())
						g.bubble(g.filch, "Oh nein … jetzt kommen sie schon wieder. Die … der Staub.", 2.6, 2.15)
			else:
				g.cam_shake = maxf(g.cam_shake, 0.05)
				var auge: Vector3 = g.filch.global_position + Vector3.UP * 1.5
				var hin_: Vector3 = B_.kopf.global_position - auge
				var schaut: bool = absf(wrapf(atan2(hin_.x, hin_.z) - g.filch.yaw, -PI, PI)) < 1.8      # wer ihm den Rücken zudreht, sieht nichts
				if not zu and _dunkel.color.a < 0.5 and schaut and B_.sieht(auge, 19.0):
					blick += dt * g.entdeckt_mul()
					g.eye_strain = 1.0
				else:
					blick = maxf(0.0, blick - dt * 0.6)
				if B_.naehe(g.filch.global_position) < 0.28 and g.t - g.hp_hurt_t > 1.4:
					g.hurt(9.0, "Da liegt was! Etwas Großes! Etwas … Warmes?")
				if blick > 0.35:
					await _versteinert(B_)
					blick = 0.0
					warn = 0.0
					warte = 9.0
		elif annex.zone_of(g.filch.global_position) != "klassen":
			zu = false
			_dunkel.color.a = move_toward(_dunkel.color.a, 0.0, dt * 6.0)
			g.filch.speed_mul = 1.0
		ui.set_objective("Spuren im Flur: [b]%d/4[/b]%s" % [fertig.n, "\n[color=#c0392b][b]%s halten – Augen zu![/b][/color]" % taste("zuhalten") if (warn > 0.0 or B_.unterwegs) and not zu else ("\n[font_size=16](Es zischt. Bestimmt die Rohre.)[/font_size]" if zu else "")])
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	zu = false
	_dunkel.color.a = 0.0
	g.filch.speed_mul = 1.0
	B_.queue_free()
	for e in its:
		if not e.ok:
			g.remove_marker(e.mk)
			g.remove_interact(e.it)
	ui.set_objective("")
	await g.say([
		["filch", "Brandflecken. Fliehende Spinnen. Eine Riesensocke. Und ein nasser Boden."],
		["filch", "Das passt alles zusammen. Das kann nur eins bedeuten."],
		["filch", "PEEVES."],
		["erzaehler", "Achtmal ist es in dieser Nacht an ihm vorbeigekrochen. Achtmal hat Argus Filch geweint. Er ist der einzige Mensch in Hogwarts, dem Liebeskummer dreimal das Leben gerettet hat. Er wird es nie erfahren."]])
	g.add_ansehen(4.0, "Nachtwache")
	g.add_sickel(8, "Nachtzuschlag")
	for l in loecher + [haut]:
		if is_instance_valid(l):
			l.queue_free()

func _rohr(p: Vector3) -> Node3D:
	var n := Node3D.new()
	g.lnode(n)
	n.global_position = p + Vector3(0.12, 0, 0)
	n.rotation.y = -PI / 2
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(1.7, 1.9)
	mi.mesh = q
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/secret_hole.gdshader")
	m.set_shader_parameter("size", q.size)
	m.set_shader_parameter("bogen", 1.0)
	m.set_shader_parameter("zacken", 0.09)
	m.set_shader_parameter("tiefe", 5.0)
	m.set_shader_parameter("open_k", 1.0)
	m.set_shader_parameter("stein", HdMat.tex(HdMat.TEX_STEIN, "diff"))
	mi.material_override = m
	mi.position = Vector3(0, 0.95, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
	for i in 9:            # Schutt davor
		var b := HdProps.make("Fels_" + "ABCD"[i % 4], Vector3(-0.8 + (i * 0.37), 0.02, 0.18 + 0.14 * (i % 3)) if i < 3 or i > 5 else Vector3(-0.95 + 0.95 * (i - 3), 0.0, 0.1), i * 1.9, { "scale": 0.16 + 0.05 * (i % 3) })
		n.add_child(b)
	return n

func _versteinert(B_: Basilisk) -> void:
	g.control_lock = true
	g.audio.play("alert", 0.0, 0.5)
	var alt: Array = []
	var m := HdMat.paint(Color(0.42, 0.41, 0.38), "castle_wall_slates", 1.4, 1.0, 0.7)
	for mi: MeshInstance3D in g.filch.model.find_children("*", "MeshInstance3D", true, false):
		alt.append([mi, mi.material_override])
		mi.material_override = m
	g.filch.set_physics_process(false)
	await g.wait(1.5)
	await g.ui.fade(1.0, 0.6)
	B_.weg()
	await g.ui.show_card("Versteinert!", "… im Ernst jetzt?", "Er hat ihn nur durch einen Tränenschleier gesehen. Darum Stein und nicht tot.\nDumbledore dreht an einer sehr kleinen Uhr. „Das zählen wir nicht, Argus.“", 4.0)
	for e in alt:
		if is_instance_valid(e[0]):
			(e[0] as MeshInstance3D).material_override = e[1]
	g.filch.set_physics_process(true)
	zu = false
	_dunkel.color.a = 0.0
	g.place_actor(g.filch, Vector3(279.0, Y0, 13.4), PI)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	g.ui.fade(0.0, 0.6)
	g.control_lock = false

# ================================================================ 4: Alraunen
func step_alraunen(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	_day()
	_schrift_an(true)
	norris_stein(KORB, PI * 0.8)
	var T := Vector3(36.0, Grounds.Y, -13.2)
	fresh_place(T + Vector3(-4.0, 0, 6.0), PI * 0.8)
	norris_stein(KORB, PI * 0.8)
	ui.show_hud(false)
	g.control_lock = true
	await ui.show_card("Frühling", "Alraunen", "Sie haben Pickel. Sie feiern Partys. Sie sind reif.", 3.0)
	ui.fade(0.0, 0.8)
	ui.show_hud(true)
	g.control_lock = false
	var mc := npc("g_mcgonagall", T + Vector3(-1.6, 0, 1.5), 0.0)
	var nev := npc("g_neville", T + Vector3(3.2, 0, 1.0), -0.5, "student")
	var her := npc("g_hermine", T + Vector3(4.4, 0, 0.8), -0.7, "student")
	var lo := npc("g_lockhart", T + Vector3(-3.4, 0, 0.6), 0.4)
	var tische: Array = []
	for i in 3:
		tische.append(HdProps.make("Parkbank", T + Vector3(-2.2 + i * 2.2, 0, -1.6), 0.0))
		g.lnode(tische.back())
	var da := { "v": false }
	ui.set_objective("Professor Sprout braucht Hände. Melde dich bei [b]McGonagall[/b] am [b]Gewächshaus[/b].")
	var mk = g.add_marker(T + Vector3(-1.6, 0, 1.5), 2.4)
	var it0: Dictionary = g.add_interact({ "pos": T + Vector3(-1.6, 0, 1.5), "r": 2.0, "label": "Zu McGonagall gehen", "on_done": func(): da.v = true })
	g.skip_fn = func(): da.v = true
	await g.wait_until(func(): return da.v)
	g.skip_fn = Callable()
	g.remove_interact(it0)
	g.remove_marker(mk)
	ui.set_objective("")
	await g.say([
		["mcgonagall", "Argus. Professor Sprout liegt im Krankenflügel. Sie hat den Kopfhörer vergessen. Es sind noch sechs Alraunen umzutopfen."],
		["filch", "Und damit wird Mrs. Norris wieder gesund?"], ["mcgonagall", "Damit wird Mrs. Norris wieder gesund."], ["filch", "Geben Sie mir die Schaufel."],
		["lockhart", "Ich zeige Ihnen gern, wie es geht! Ich habe das Kapitel dazu GESCHRIEBEN!"],
		["neville", "Professor? Sie müssen die Ohren …"], ["lockhart", "Ach was, Ohren!"]])
	await _toepfe(T, lo, nev)
	await g.say([
		["filch", "Sechs Stück. Alle in der Erde. Alle beleidigt. Kann mich mal einer … was? WAS? ICH HÖR NICHTS!"],
		["hermine", "ICH HAB GESAGT, DAS WAR SEHR GUT, MR. FILCH!"], ["filch", "WAS?"]])
	g.control_lock = true
	await ui.fade(1.0, 0.8)
	for n in [mc, nev, her, lo] + tische:
		if is_instance_valid(n):
			n.queue_free()
	await _aufgewacht()

func _toepfe(T: Vector3, lo: Npc, nev: Npc) -> void:
	var ui: GameUI = g.ui
	var liste: Array = []
	var ohr := { "v": 0.0, "n": 0 }
	for i in 6:
		var p := T + Vector3(-2.7 + i * 1.08, 0.0, -1.55)
		var topf := HdProps.make("Topf_Alraune", p + Vector3(0, 0.46, 0), i * 1.0)
		var neu := HdProps.make("Topf_Alraune", p + Vector3(0.0, 0.0, 0.95), i * 2.0, { "scale": 1.25 })
		var pf := Node3D.new()
		g.lnode(topf)
		g.lnode(neu)
		g.lnode(pf)
		pf.global_position = p + Vector3(0, 0.40, 0)
		pf.add_child(HdProps.make("Alraune", Vector3.ZERO, 0.0))
		pf.add_child(HdProps.make("Alraune_Blaetter", Vector3.ZERO, i * 1.3))
		liste.append({ "p": p, "topf": topf, "neu": neu, "pf": pf, "stufe": 0, "schrei": false, "t": 0.0, "it": null, "mk": g.add_marker(p + Vector3(0, 0, 0.4), 1.6), "i": i })
	var muff := HdProps.make("Ohrenschuetzer", Vector3.ZERO)
	g.filch.model.add_child(muff)
	muff.position = Vector3(0, 1.62, 0.03)
	muff.visible = false
	ui.tip("[b]E[/b]: Alraune herausziehen. Wenn sie [b]schreit[/b]: [b]%s[/b] halten ([b]Ohren zu[/b]). Holt sie [b]Luft[/b]: loslassen und mit [b]E[/b] in den neuen Topf stopfen!" % taste("zuhalten"), 12.0)
	var zeig := func(e: Dictionary):
		if e.it != null:
			g.remove_interact(e.it)
		e.it = null
		if e.stufe == 0:
			e.it = g.add_interact({ "pos": e.p + Vector3(0, 0, 0.55), "r": 1.5, "who": "filch", "hold": 0.6, "sound": "pickup", "label": "Alraune herausziehen",
				"cond": func(): return not zu and liste.all(func(x): return x.stufe != 1),
				"on_done": func():
					e.stufe = 1
					e.schrei = true
					e.t = 2.2 + randf() * 0.8
					g.audio.play("alraune", 2.0, randf_range(0.9, 1.15)) })
		elif e.stufe == 1:
			e.it = g.add_interact({ "pos": e.p + Vector3(0, 0, 0.55), "r": 1.7, "who": "filch", "hold": 0.75 + 0.05 * int(e.i), "sound": "mop", "label": "In den Topf stopfen!",
				"cond": func(): return not zu and not e.schrei,
				"on_done": func():
					e.stufe = 2
					ohr.n += 1
					g.audio.play("splat", -4.0, 0.7)
					g.remove_marker(e.mk) })
	for e in liste:
		zeig.call(e)
	g.skip_fn = func(): ohr.n = 6
	var umgefallen := false
	var lo_weg := false
	while ohr.n < 6:
		var dt: float = g.get_process_delta_time()
		if g.state == "play" and not g.control_lock:
			zu = Input.is_action_pressed("zuhalten")
			muff.visible = zu
			var laut := false
			for e in liste:
				var pf: Node3D = e.pf
				if e.stufe == 1:
					if e.it == null or not e.has("zog"):
						e.zog = true
						zeig.call(e)
					e.t -= dt
					pf.global_position = pf.global_position.lerp(e.p + Vector3(0, 0.98, 0.55), 1.0 - exp(-8.0 * dt))
					pf.rotation = Vector3(0.12 * sin(g.t * 19.0), 0.25 * sin(g.t * 7.0), 0.16 * sin(g.t * 23.0)) * (1.0 if e.schrei else 0.35)
					pf.scale = Vector3.ONE * (1.0 + (0.05 * sin(g.t * 40.0) if e.schrei else 0.06 * (1.0 - clampf(e.t, 0.0, 1.0))))
					if e.schrei:
						laut = true
						if e.t <= 0.0:
							e.schrei = false
							e.t = maxf(1.35, 2.1 - 0.13 * int(e.i))
							g.bubble(pf, "*Luft hol*", 1.1, 0.75)
					elif e.t <= 0.0:
						e.schrei = true
						e.t = randf_range(1.8, 2.6)
						g.audio.play("alraune", 2.0, randf_range(0.9, 1.15))
				elif e.stufe == 2:
					pf.global_position = pf.global_position.lerp(e.p + Vector3(0, -0.06, 0.95), 1.0 - exp(-10.0 * dt))
					pf.rotation = pf.rotation.lerp(Vector3.ZERO, 0.2)
			if laut:
				g.cam_shake = maxf(g.cam_shake, 0.05 if zu else 0.22)
				if not zu:
					ohr.v += dt * 0.32
				if not umgefallen and lo != null and is_instance_valid(lo):       # Lockhart hatte keine Ohrenschützer
					umgefallen = true
					var tw := lo.create_tween()
					g.bubble(lo, "Sehen Sie, ganz harml—", 1.2, 2.3)
					tw.tween_interval(1.0)
					tw.tween_property(lo.model, "rotation:x", -PI / 2.0, 0.6).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
					lo.set_process(false)
			else:
				ohr.v = maxf(0.0, ohr.v - dt * 0.2)
			if ohr.v >= 1.0:
				ohr.v = 0.0
				await _ohnmacht(T)
		var lage := ""
		for e in liste:
			if e.stufe == 1:
				lage = "\n[color=#c0392b][b]Sie SCHREIT! %s halten![/b][/color]" % taste("zuhalten") if e.schrei else "\n[color=#3f7d3a][b]Sie holt Luft – JETZT %s![/b][/color]" % taste("interact")
		ui.set_objective("Umgetopft: [b]%d/6[/b]%s\nOhren  [color=#%s]%s[/color]" % [ohr.n, lage, "c0392b" if ohr.v > 0.6 else "c98a1b", Chapter4.balken(ohr.v)])
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	zu = false
	ui.set_objective("")
	g.audio.play("success")
	for e in liste:
		if e.it != null:
			g.remove_interact(e.it)
		if e.stufe < 2:
			g.remove_marker(e.mk)
	muff.queue_free()
	var weg := func():
		await g.wait(25.0)
		for e in liste:
			for k in ["topf", "neu", "pf"]:
				if is_instance_valid(e[k]):
					(e[k] as Node).queue_free()
	weg.call()
	w["alraunen"] = 6

func _ohnmacht(T: Vector3) -> void:
	g.control_lock = true
	var tw: Tween = g.filch.model.create_tween()
	tw.tween_property(g.filch.model, "rotation:x", -PI / 2.0, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await g.wait(1.1)
	await g.ui.fade(1.0, 0.4)
	await g.ui.show_card("", "Zwei Stunden später", "Eine JUNGE Alraune macht nur ohnmächtig. Glück gehabt.", 2.0)
	g.filch.model.rotation.x = 0.0
	g.place_actor(g.filch, T + Vector3(0, 0, 1.2), PI)
	g.set_camera_behind(g.filch)
	g.ui.fade(0.0, 0.5)
	g.control_lock = false

func _aufgewacht() -> void:
	var ui: GameUI = g.ui
	_day()
	g.place_actor(g.filch, Vector3(0.35, Y0, -61.2), PI / 2)
	norris_stein(KORB, -PI / 2 - 0.3)
	annex._update_zone()
	var sn := npc("g_snape", Vector3(-0.4, Y0, -62.6), 0.9)
	g.cine_begin()
	g.cine_shot(Vector3(0.2, Y0 + 1.0, -59.9), KORB + Vector3(-0.2, 0.25, 0), 46.0)
	await ui.fade(0.0, 0.9)
	await ui.say([["snape", "Drei Tropfen. Nicht vier. Bei vier spricht sie."], ["filch", "Und bei fünf?"], ["snape", "Hört sie nicht mehr auf."]])
	g.control_lock = true
	g.audio.play("splat", -14.0, 2.0)
	await g.cine_wait(0.9)
	g.cine_shot(KORB + Vector3(-1.0, 0.45, 0.55), KORB + Vector3(0, 0.2, 0), 36.0)
	await g.cine_wait(1.2)
	norris_lebt()
	g.cat_pinned = true
	g.place_actor(g.cat, KORB + Vector3(0, 0.05, 0), -PI / 2)
	g.audio.play("meow", 2.0, 0.9)
	await g.cine_wait(0.8)
	await ui.say([["norris", "… Mrau?"], ["filch", "Meine Süße. Meine SÜSSE! Du bist … du bist warm! Du hast mich GEBISSEN! Snape, sie hat mich gebissen!!"], ["snape", "Rührend."],
		["norris", "Mrrrrrrrrrrrr."], ["filch", "Das ist kein Staub diesmal. Diesmal … ist es kein Staub."]])
	g.control_lock = true
	await ui.fade(1.0, 1.0)
	sn.queue_free()
	# Nachspiel im Korridor: Lucius ohne Socke, Lockhart mit Mopp
	if _schrift:
		_schrift.visible = false
	g.cat_pinned = false
	g.place_actor(g.filch, Vector3(-1.4, 0, -39.0), PI * 0.6)
	g.place_actor(g.cat, Vector3(-0.8, 0, -38.4), PI * 0.6)
	var lu := npc("g_lucius_malfoy", Vector3(1.6, 0, -50.0), 0.0)
	lu.look_target = null
	var dob := npc("g_dobby", Vector3(0.7, 0, -42.0), -0.5)
	var lo := npc("g_lockhart", Vector3(2.4, 0, -35.2), -2.4)
	lo.rig.idle_type = "look"
	g.cine_shot(Vector3(-2.6, 1.8, -35.4), Vector3(1.0, 0.9, -42.0), 50.0)
	await ui.fade(0.0, 0.8)
	lu.go([Vector3(1.8, 0, -26.0)], 2.6)
	await g.cine_wait(1.5)
	await ui.say([["lucius", "Das ist UNERHÖRT. Mein Hauself! Wegen einer SOCKE!"], ["dobby", "Master hat Dobby eine Socke gegeben! Dobby ist FREI!"], ["filch", "Eine Socke. Auf MEINEM Boden. Konfisziert."], ["dobby", "NEIN!"], ["filch", "… Na schön. Verwarnt."]])
	g.control_lock = true
	g.cine_shot(Vector3(-0.6, 1.6, -37.4), Vector3(2.4, 1.35, -35.2), 40.0)
	await g.cine_wait(0.6)
	await ui.say([["lockhart", "Guten Tag! Arbeite ich hier? Ich glaube, ich bin der Hausmeister."], ["filch", "ICH bin der Hausmeister."], ["lockhart", "Wunderbar! Wie gefällt es mir hier so?"],
		["filch", "…"], ["filch", "Schlecht bezahlt. Aber die Katze ist nett."], ["norris", "Mrrr."]])
	g.control_lock = true
	await ui.fade(1.0, 1.4)
	for n in [lu, dob, lo]:
		n.queue_free()
	g.cine_end()
	ui.show_hud(false)
	g.control_lock = true
	w["jahr2"] = true
	g.add_ansehen(6.0, "Jahr 2 überstanden")
	g.add_sickel(20, "Gefahrenzulage (rückwirkend)")
	g.story_done = true
	await Zeugnis.zeigen(g, 2)
	await ui.show_card("Ende von Jahr 2", "Filch – Sieben Jahre Hogwarts", "[b]Ansehen:[/b] %d / 100   ·   [b]Konfisziert:[/b] %d   ·   [b]Sickel:[/b] %d\n\n[font_size=20]Aus Askaban ist jemand ausgebrochen. Aber das betrifft uns ja nicht.\nDas Schloss gehört dir.[/font_size]" % [int(g.ansehen), g.conf, g.sickel], 7.0)
	fresh_place(Vector3(0.4, Y0, -62.0), PI)
	g.control_lock = false

func step_frei(fresh: bool) -> void:       # nach dem letzten Kapitel: das Schloss gehört Filch
	g.story_done = true
	if fresh:
		await _frisch(Vector3(0.4, Y0, -62.0), PI)
		g.ui.show_hud(true)
	if self is Chapter10:
		return
	if self is Chapter9:
		if g.JAHR7:
			await _pause("Jahr 7")
		return
	if self is Chapter8:
		if g.JAHR6:
			await _pause("Jahr 6")
		return
	if self is Chapter7:
		if g.JAHR5:
			await _pause("Jahr 5")
		return
	if self is Chapter6:
		if g.JAHR4:
			await _pause("Jahr 4")
	elif g.JAHR3:
		await _pause("Jahr 3")

func _pause(was: String) -> void:
	if g.dev_mode != "":
		if OS.get_environment("KALENDER") != "":      # Test: im freien Spiel bleiben
			await g.wait_until(func(): return false)
		return
	var frei: String = "Winterferien" if Jahreszeit.winter(g) else "Sommerferien"
	var c: int = await g.choose("Und jetzt?", ["%s beginnen" % was, "Erst noch %s (freies Spiel)" % frei], "Der Kalender auf dem Schreibtisch wartet. Er hat Zeit.")
	if c == 0:
		return
	var los := { "v": false }
	g.ui.toast("[b]%s![/b] Wenn du so weit bist: [b]Kalender[/b] auf dem Schreibtisch im Büro." % frei, 5.0)
	g.add_interact({ "pos": Vector3(-1.0, Y0, -62.8), "r": 1.3, "who": "filch", "label": "Kalender umblättern (%s beginnen)" % was, "extra": true, "on_done": func(): los.v = true })
	await g.wait_until(func(): return los.v)
