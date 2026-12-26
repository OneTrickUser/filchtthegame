# Duellierclub für Squibs: Filch wirft in der Besenkammer einen Flummi gegen die Wand.
# Bahnen links/Mitte/rechts (A/W/D) und hoch (S = ducken). Bahn-Taste halten = blocken (sicher, wenig Punkte),
# im richtigen Moment drücken = fangen, danach mit A/W/D zurückwerfen. Der Mülltonnendeckel an der Wand deckt eine
# Bahn – dort prallt der Wurf ab und kommt schneller zurück, in eine freie Bahn = Treffer.
# Ab einer Combo von 8 wird es in Filchs Kopf ein echtes Duell (doppelte Punkte), der erste Fehler holt ihn zurück.
class_name Duel
extends Node3D

signal finished

const RANKING := [
	["Gustav Wackelzahn", 30], ["Mafalda Rübsam", 60], ["Mr. Pringle (Hausmeister a. D.)", 100],
	["Ignatius Krumm", 150], ["Mrs. Figg", 220], ["Agatha Flummfeld, Meisterin 1963", 320],
]
const LANE_X := [45.4, 47.0, 48.6]
const FOES := [["g_snape", "Professor Snape", "adult"], ["g_lockhart", "Gilderoy Lockhart", "adult"], ["g_draco", "Draco Malfoy", "student"]]
const FOE_SPELLS := ["Stupor!", "Rictusempra!", "Tarantallegra!", "Impedimenta!", "Furunculus!"]
const FILCH_SPELLS := ["Expelliarmus!", "EXPELLIARMUS!", "Petrificus Totalus!", "Mopsus Maximus!"]
const COMBO_FANTASY := 8
const CATCH_WIN := 0.22

var g
var an: Annex
var st: Station
var built := false
var playing := false
var root_real: Node3D
var root_fant: Node3D
var ball: MeshInstance3D
var ball_light: OmniLight3D
var mat_ball: StandardMaterial3D
var mat_bolt_in: StandardMaterial3D
var mat_bolt_out: StandardMaterial3D
var lid: Node3D
var lid_mesh: MeshInstance3D
var lid_shield: MeshInstance3D
var lid_lane := 1
var ring: MeshInstance3D
var lane_glow: Array = []
var board: Label3D
var hud: PanelContainer
var hud_lbl: RichTextLabel
var foe: Npc
var foe_i := 0
var wand: Node3D

# Rundenzustand
var phase := ""            # out, in, hold, throw, pause
var pt := 0.0
var dur := 1.0
var lane := 1
var from := Vector3.ZERO
var to := Vector3.ZERO
var score := 0
var combo := 0
var best_combo := 0
var errors := 0
var fantasy := false
var speed := 1.0
var fast_next := false
var throw_lane := 1
var hold_left := 0.0
var pressed_lane := -1
var round_done := false

func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, Annex.Y0 + 5.0 + y, z)

func setup(game, annex: Annex) -> void:
	g = game
	an = annex
	st = annex.st
	name = "Duel"
	_build_room()

# ---------------- Raum ----------------
func _build_room() -> void:
	if built:
		return
	built = true
	an.shell("duell", an.M.slab, an.M.stone, an.M.stone_dark)
	an.door_mesh(Vector3(44.06, 5.0, 21.0), PI / 2, 1.2, 2.2, "treppen")
	an.sign_text("Zum Treppenhaus", Vector3(44.2, 7.6, 21.0), PI / 2, 24)
	an.add_door(Vector3(37.3, Annex.Y0 + 5.0, 16.0), "Duellierclub (Besenkammer)", W(45.0, 0, 21.0), PI / 2)
	an.add_door(Vector3(44.7, Annex.Y0 + 5.0, 21.0), "Zum Treppenhaus", Vector3(36.6, Annex.Y0 + 5.0, 16.0), -PI / 2)
	an.torch(Vector3(49.8, 7.4, 17.0), true, -1.0)
	an.leisten("duell", an.M.trim, an.M.wood_dark)
	an.raumlicht("duell", Color(0.46, 0.36, 0.27), 0.9, [[Vector3(47.0, 7.6, 12.0), 1.5, 8.0], [Vector3(47.0, 7.6, 18.5), 1.2, 7.0]])
	# Aushang neben der Tür im Treppenhaus
	an.deco(Vector3(37.93, 6.5, 12.5), Vector3(0.03, 0.7, 0.5), an.M.paper, null)
	an.sign_text("Duellierclub\nfür Squibs\nTraining täglich!", Vector3(37.9, 6.55, 12.5), -PI / 2, 16, false).modulate = Color(0.2, 0.12, 0.08)
	root_real = Node3D.new()
	add_child(root_real)
	root_fant = Node3D.new()
	add_child(root_fant)
	root_fant.visible = false
	var chalk := st.col_mat(Color(0.92, 0.92, 0.88), 0.9)
	# Kreidelinie + Bahnmarken am Boden
	an.deco(Vector3(47.0, 5.012, 20.3), Vector3(4.6, 0.01, 0.06), chalk, null).reparent(root_real)
	for k in 3:
		var gl := an.deco(Vector3(LANE_X[k] * 0.45 + 47.0 * 0.55, 5.013, 19.4), Vector3(0.5, 0.01, 1.2), st.col_mat(Color(1, 1, 1, 0.0), 0.9, 0.0, Color(1.0, 0.95, 0.7), 1.5), null)
		gl.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		lane_glow.append(gl)
	# Kreidegegner an der Wand (Strichmännchen mit Zauberstab)
	var fig := Node3D.new()
	root_real.add_child(fig)
	fig.position = W(47.0, 0, 9.06)
	var parts := [[0, 1.0, 0.07, 0.8, 0.0], [0, 1.62, 0.36, 0.36, 0.0], [-0.22, 1.15, 0.06, 0.6, 0.6], [0.24, 1.2, 0.06, 0.6, -0.9],
		[-0.15, 0.35, 0.06, 0.7, 0.25], [0.15, 0.35, 0.06, 0.7, -0.25], [0.52, 1.45, 0.03, 0.4, -0.5]]
	for p in parts:
		var b := an.deco(Vector3(p[0], p[1], 0.0), Vector3(p[2], p[3], 0.01), chalk, fig)
		b.rotation.z = p[4]
	# Besen, Eimer, Wischmopp – es bleibt eine Besenkammer
	for k in 4:
		var bs := HdProps.make("Besen", W(44.62, 0, 11.0 + k * 0.4), k * 1.3, { "scale": 1.0 + 0.04 * (k % 3) })
		bs.rotation.z = 0.28
		root_real.add_child(bs)
	for k in 2:
		root_real.add_child(HdProps.make("Eimer" if k == 0 else "Eimer_Wasser", W(49.5, 0, 12.0 + k * 0.7), k * 2.0))
	an.solid(44.0, 44.8, 10.6, 12.8, 5.0, 6.6, null)
	an.solid(49.2, 50.0, 11.7, 13.0, 5.0, 5.4, null)
	# Rangliste (handgeschrieben) an der Ostwand
	an.deco(Vector3(49.95, 6.6, 18.0), Vector3(0.04, 1.3, 1.0), an.M.paper, null)
	board = Label3D.new()
	board.font = load("res://fonts/Caladea-Bold.ttf")
	board.font_size = 22
	board.pixel_size = 0.0028
	board.modulate = Color(0.15, 0.1, 0.08)
	board.outline_size = 0
	board.shaded = false
	board.double_sided = false
	board.width = 330
	board.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	board.position = W(49.92, 1.6, 18.0)
	board.rotation.y = -PI / 2
	add_child(board)
	_update_board()
	# Mülltonnendeckel an einer Stange quer über die Wand (deckt eine Bahn)
	an.deco(Vector3(47.0, 7.45, 9.2), Vector3(4.6, 0.05, 0.05), an.M.iron, null)
	lid = Node3D.new()
	add_child(lid)
	lid.position = W(LANE_X[1], 1.25, 9.35)
	var rope := an.deco(Vector3(0, 0.62, 0), Vector3(0.02, 1.2, 0.02), st.col_mat(Color(0.5, 0.42, 0.3), 1.0), lid)
	rope.name = "rope"
	lid_mesh = HdProps.make("Muelldeckel", Vector3.ZERO)
	lid_mesh.rotation.x = PI / 2
	lid.add_child(lid_mesh)
	var shm := st.col_mat(Color(0.5, 0.75, 1.0, 0.35), 0.1, 0.0, Color(0.4, 0.7, 1.0), 2.0)
	shm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lid_shield = st.cyl(Vector3(0, 0, 0.1), 0.75, 0.02, shm, "z", lid, -1.0, 28)
	lid_shield.visible = false
	# Fantasie: Duellsaal (liegt über den Wänden, nur sichtbar im Rausch)
	var velvet := HdMat.surf("velvet", Color(0.16, 0.09, 0.32), { "scale": 1.2 })
	an.deco(W(47.0, 1.9, 9.1), Vector3(5.9, 3.8, 0.04), velvet, root_fant)
	for sx in [44.08, 49.92]:
		an.deco(W(sx, 1.9, 16.0), Vector3(0.04, 3.8, 13.9), velvet, root_fant)
	an.deco(W(47.0, 0.012, 15.0), Vector3(1.6, 0.01, 11.0), HdMat.surf("velvet", Color(0.42, 0.04, 0.06), { "scale": 1.4 }), root_fant)
	for i in 4:
		var bx := 44.15 if i % 2 == 0 else 49.85
		var col: Color = [Color(0.6, 0.1, 0.08), Color(0.1, 0.38, 0.18), Color(0.12, 0.2, 0.55), Color(0.8, 0.62, 0.1)][i]
		var bn := an.deco(W(bx, 2.4, 11.5 + (i / 2) * 5.0), Vector3(0.03, 1.8, 0.9), HdMat.surf("velvet", col.darkened(0.25), { "scale": 1.6 }), root_fant)
		bn.name = "banner"
	for k in 7:
		var cp := W(44.8 + (k % 4) * 1.5, 2.6 + (k % 3) * 0.25, 11.0 + k * 1.4)
		var c := HdProps.make("Schwebekerze", cp - Vector3(0, 0.11, 0))
		root_fant.add_child(c)
		c.name = "candle"
		HdProps.flammen(root_fant, [cp + Vector3(0, HdProps.size("Schwebekerze").y - 0.09, 0)], 0.26)
	var fl := OmniLight3D.new()
	fl.light_color = Color(0.6, 0.55, 1.0)
	fl.light_energy = 1.6
	fl.omni_range = 12.0
	fl.position = W(47.0, 3.2, 15.0)
	root_fant.add_child(fl)
	# Ball
	mat_ball = st.col_mat(Color(0.85, 0.15, 0.12), 0.25)
	mat_bolt_in = st.col_mat(Color(1.0, 0.35, 0.3), 0.2, 0.0, Color(1.0, 0.25, 0.2), 6.0)
	mat_bolt_out = st.col_mat(Color(1.0, 0.85, 0.4), 0.2, 0.0, Color(1.0, 0.8, 0.3), 6.0)
	ball = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.07
	sm.height = 0.14
	ball.mesh = sm
	ball.material_override = mat_ball
	add_child(ball)
	ball.visible = false
	ball_light = OmniLight3D.new()
	ball_light.light_energy = 0.0
	ball_light.omni_range = 3.0
	ball.add_child(ball_light)
	# Timing-Ring um den Fangpunkt
	ring = MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.2
	tm.outer_radius = 0.23
	ring.mesh = tm
	ring.material_override = st.col_mat(Color(1, 1, 1, 0.7), 0.5, 0.0, Color(1.0, 0.95, 0.7), 1.5)
	ring.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	add_child(ring)
	ring.visible = false

func best() -> int:
	return int(g.perks.get("duel_best", 0))

func _update_board() -> void:
	var rows: Array = RANKING.duplicate()
	if best() > 0:
		rows.append(["A. Filch", best()])
	rows.sort_custom(func(a, b): return int(a[1]) > int(b[1]))
	var s := "DUELLIERCLUB FÜR SQUIBS\nRangliste\n\n"
	for i in rows.size():
		s += "%d. %s – %d\n" % [i + 1, rows[i][0], rows[i][1]]
	board.text = s

func rank_of(points: int) -> int:
	var r := 1
	for e in RANKING:
		if int(e[1]) > points:
			r += 1
	return r

# ---------------- Spiel ----------------
func start() -> void:
	if playing:
		return
	playing = true
	g.control_lock = true
	if not g.perks.has("duel_intro"):
		g.perks["duel_intro"] = true
		await g.say([
			["filch", "Duellierclub für Squibs. Vorsitzender, Kassenwart, Schriftführer und einziges aktives Mitglied: ich."],
			["filch", "Ein Flummi, eine Wand, ein Mülltonnendeckel als Gegner. Mehr braucht ein echter Duellant nicht."],
		])
		g.control_lock = true
	var K := func(a: String) -> String: return Settings.key_label(g.settings.key_of(a))
	g.ui.tip("[b]%s / %s / %s[/b] = Bahn links/Mitte/rechts · [b]halten[/b] = blocken · [b]im letzten Moment drücken[/b] = fangen, dann mit %s/%s/%s zurückwerfen (nicht auf den Deckel!) · [b]%s[/b] = ducken bei hohen Bällen · Maus halten = blocken · [b]E[/b] = aufhören" % [K.call("move_l"), K.call("move_f"), K.call("move_r"), K.call("move_l"), K.call("move_f"), K.call("move_r"), K.call("move_b")], 9.0)
	g.place_actor(g.filch, W(47.0, 0, 21.2), PI)
	score = 0; combo = 0; best_combo = 0; errors = 0; speed = 1.0; fast_next = false; round_done = false
	_set_fantasy(false)
	_make_hud()
	_update_hud()
	_move_lid(1)
	await g.wait(1.2)
	_serve()

func _make_hud() -> void:
	if hud and is_instance_valid(hud):
		hud.queue_free()
	hud = PanelContainer.new()
	hud.add_theme_stylebox_override("panel", g.ui.parchment(0.92))
	g.ui.full.add_child(hud)
	g.ui.place(hud, Control.PRESET_CENTER_TOP, -230, 14, 230, 70)
	hud.grow_horizontal = Control.GROW_DIRECTION_BOTH
	hud_lbl = RichTextLabel.new()
	hud_lbl.bbcode_enabled = true
	hud_lbl.fit_content = true
	hud_lbl.scroll_active = false
	hud_lbl.add_theme_font_size_override("normal_font_size", 20)
	hud_lbl.add_theme_font_size_override("bold_font_size", 20)
	hud_lbl.add_theme_color_override("default_color", Color(0.22, 0.15, 0.1))
	hud.add_child(hud_lbl)

func _update_hud() -> void:
	if hud_lbl == null:
		return
	var e := ""
	for k in 3:
		e += "●" if k < errors else "○"
	hud_lbl.text = "[center][b]Punkte %d[/b]%s   ·   Combo %d   ·   Fehler %s[/center]" % [score, "  (×2!)" if fantasy else "", combo, e]

func _serve() -> void:
	# Filch wirft an die Wand, die Wand gibt zurück
	phase = "out"
	pt = 0.0
	dur = 0.55 / speed
	from = _hand()
	to = W(47.0 + randf_range(-0.3, 0.3), 1.3, 9.2)
	ball.visible = true
	_ball_look(false)

func _incoming() -> void:
	phase = "in"
	pt = 0.0
	lane = randi() % 4 if combo > 3 else randi() % 3
	var base := maxf(0.62, 1.35 - combo * 0.035)
	if fast_next:
		base *= 0.72
		fast_next = false
	dur = base / speed
	from = ball.global_position
	to = _catch_point(lane)
	pressed_lane = -1
	_ball_look(true)
	if fantasy and is_instance_valid(foe):
		foe.say_bubble(FOE_SPELLS[randi() % FOE_SPELLS.size()], 1.2)
	for k in 3:
		lane_glow[k].material_override.albedo_color.a = 0.0
	if lane < 3:
		lane_glow[lane].material_override.albedo_color.a = 0.55
	g.audio.play("clank", -14.0, 1.8)

func _catch_point(l: int) -> Vector3:
	if l == 3:
		return W(47.0, 1.8, 20.85)
	return W(47.0 + (l - 1) * 0.55, 1.1, 20.75)

func _hand() -> Vector3:
	return W(47.25, 1.15, 20.85)

func _ball_look(incoming: bool) -> void:
	if fantasy:
		ball.material_override = mat_bolt_in if incoming else mat_bolt_out
		ball.scale = Vector3.ONE * 1.6
		ball_light.light_energy = 2.0
		ball_light.light_color = Color(1.0, 0.35, 0.3) if incoming else Color(1.0, 0.85, 0.4)
	else:
		ball.material_override = mat_ball
		ball.scale = Vector3.ONE
		ball_light.light_energy = 0.0

func _process(dt: float) -> void:
	if not playing:
		return
	# Kamera fest hinter Filch, Blick zur Wand
	g.cam_yaw = 0.0
	g.cam_pitch = -0.34
	g.cam_dist = 3.4
	if phase == "" or phase == "pause":
		return
	if Input.is_action_just_pressed("interact") and phase != "pause":
		errors = 3
		_finish()
		return
	pt += dt
	var k := clampf(pt / dur, 0.0, 1.0)
	match phase:
		"out", "throw":
			ball.global_position = from.lerp(to, k) + Vector3.UP * sin(k * PI) * 0.25
			if k >= 1.0:
				if phase == "out":
					g.audio.play("clank", -12.0, 1.6)
					_incoming()
				else:
					_throw_lands()
		"in":
			ball.global_position = from.lerp(to, k) + Vector3.UP * sin(k * PI) * (0.15 if lane < 3 else 0.05)
			ring.visible = true
			ring.global_position = to
			ring.rotation = Vector3(PI / 2, 0, 0)
			var rs := 1.0 + (1.0 - k) * 2.5
			ring.scale = Vector3(rs, rs, rs)
			var rem := dur - pt
			var key := _lane_just()
			if lane < 3 and key == lane and rem <= CATCH_WIN:
				_caught()
				return
			if key >= 0 and key != lane:
				pressed_lane = key
			if k >= 1.0:
				ring.visible = false
				for gl in lane_glow:
					gl.material_override.albedo_color.a = 0.0
				if lane == 3:
					if Input.is_action_pressed("move_b"):
						_good(1, "Geduckt!")
						_bounce_back()
					else:
						_error("Voll an den Kopf!")
				elif Input.is_action_pressed(["move_l", "move_f", "move_r"][lane]) or (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and pressed_lane < 0):
					_good(1, "Geblockt")
					_bounce_back()
				else:
					_error("Daneben!")
		"hold":
			hold_left -= dt
			ball.global_position = _hand()
			var key2 := _lane_just()
			if key2 >= 0 and key2 < 3:
				_throw(key2)
			elif hold_left <= 0.0:
				_throw(1)

func _lane_just() -> int:
	if Input.is_action_just_pressed("move_l"):
		return 0
	if Input.is_action_just_pressed("move_f"):
		return 1
	if Input.is_action_just_pressed("move_r"):
		return 2
	if Input.is_action_just_pressed("move_b"):
		return 3
	return -1

func _bounce_back() -> void:
	phase = "out"
	pt = 0.0
	dur = 0.5 / speed
	from = ball.global_position
	to = W(47.0 + randf_range(-0.4, 0.4), 1.3, 9.2)
	_ball_look(false)

func _caught() -> void:
	ring.visible = false
	for gl in lane_glow:
		gl.material_override.albedo_color.a = 0.0
	g.audio.play("pickup", -6.0, 1.4)
	_good(2, "Gefangen!")
	phase = "hold"
	hold_left = 1.6
	# Der Deckel (bzw. der Gegner) geht in Deckung – gut sichtbar, bevor Filch wirft
	var nl := randi() % 3
	_move_lid(nl)

func _move_lid(l: int) -> void:
	lid_lane = l
	var tw := create_tween()
	tw.tween_property(lid, "position:x", LANE_X[l], 0.22).set_trans(Tween.TRANS_SINE)
	if fantasy and is_instance_valid(foe):
		foe.go([W(LANE_X[l], 0, 10.4)], 6.0)

func _throw(l: int) -> void:
	throw_lane = l
	phase = "throw"
	pt = 0.0
	dur = 0.42 / speed
	from = _hand()
	to = W(LANE_X[l], 1.25, 9.4)
	_ball_look(false)
	if fantasy:
		_pop(FILCH_SPELLS[randi() % FILCH_SPELLS.size()], g.filch.global_position + Vector3.UP * 2.3, Color(1.0, 0.85, 0.4))
	g.audio.play("whoosh", -10.0, 1.4)

func _throw_lands() -> void:
	if throw_lane == lid_lane:
		g.audio.play("clank", -6.0, 1.0)
		_pop("Abgewehrt!" if not fantasy else "Protego!", W(LANE_X[throw_lane], 2.0, 9.6), Color(0.6, 0.8, 1.0))
		fast_next = true
		_incoming()
	else:
		g.audio.play("success" if fantasy else "pickup", -8.0, 1.2)
		_good(5, "TREFFER!")
		if fantasy and is_instance_valid(foe):
			foe.say_bubble(["Argh!", "Unmöglich!", "Mein Haar!", "Das sag ich meinem Vater!"][randi() % 4], 1.4)
		_incoming()

func _good(pts: int, txt: String) -> void:
	var mult := 2 if fantasy else 1
	score += pts * mult
	combo += 1
	best_combo = maxi(best_combo, combo)
	speed = minf(1.4, speed + 0.012)
	_pop("%s +%d" % [txt, pts * mult], ball.global_position + Vector3.UP * 0.4, Color(1, 1, 1))
	_update_hud()
	if combo >= COMBO_FANTASY and not fantasy:
		_enter_fantasy()

func _error(txt: String) -> void:
	errors += 1
	combo = 0
	speed = maxf(1.0, speed - 0.1)
	ring.visible = false
	for gl in lane_glow:
		gl.material_override.albedo_color.a = 0.0
	if fantasy:
		# harter Schnitt zurück in die Besenkammer – und der Flummi ins Gesicht
		_set_fantasy(false)
		g.cam_shake = 0.6
		g.audio.play("clank", -2.0, 0.7)
		_pop("BONK!", g.filch.global_position + Vector3.UP * 2.0, Color(1.0, 0.4, 0.3))
		g.ui.toast(["Autsch. … Hat keiner gesehen.", "Der Flummi. Ins Gesicht. Wie jedes Mal.", "Ich hatte ihn. Ich hatte ihn fast."][randi() % 3], 2.2)
	else:
		g.audio.play("alert", -10.0, 1.3)
		_pop(txt, g.filch.global_position + Vector3.UP * 2.0, Color(1.0, 0.5, 0.4))
	_update_hud()
	ball.visible = false
	phase = "pause"
	if errors >= 3:
		_finish()
		return
	await g.wait(1.0)
	if playing and phase == "pause":
		ball.visible = true
		_serve()

func _enter_fantasy() -> void:
	phase = "pause"
	g.ui.flash()
	g.audio.play("whoosh", -4.0, 0.5)
	var sp := CPUParticles3D.new()
	sp.amount = 50
	sp.one_shot = true
	sp.explosiveness = 0.8
	sp.lifetime = 1.2
	sp.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	sp.emission_sphere_radius = 1.6
	sp.gravity = Vector3(0, -0.5, 0)
	sp.initial_velocity_min = 0.5
	sp.initial_velocity_max = 1.5
	var q := QuadMesh.new()
	q.size = Vector2(0.022, 0.022)
	var qm := StandardMaterial3D.new()
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	qm.albedo_color = Color(1.0, 0.9, 0.5)
	q.material = qm
	sp.mesh = q
	add_child(sp)
	sp.global_position = g.filch.global_position + Vector3.UP * 1.3
	sp.emitting = true
	get_tree().create_timer(2.0).timeout.connect(sp.queue_free)
	await g.wait(0.15)
	_set_fantasy(true)
	var f: Array = FOES[foe_i % FOES.size()]
	foe_i += 1
	_pop("%s fordert dich heraus!" % f[1], W(47.0, 2.6, 11.0), Color(0.8, 0.7, 1.0))
	await g.wait(0.9)
	if playing:
		_serve()

func _set_fantasy(on: bool) -> void:
	fantasy = on
	root_fant.visible = on
	lid_mesh.visible = not on
	lid.get_node("rope").visible = not on
	lid_shield.visible = on
	if is_instance_valid(foe):
		foe.queue_free()
		foe = null
	if on:
		var f: Array = FOES[(foe_i) % FOES.size()]
		foe = g.make_npc(f[0], W(LANE_X[lid_lane], 0, 10.4), 0.0, f[2])
		foe.set_map("", false)
		foe.manual = false
		foe.look_target = g.filch
		if foe.rig:
			foe.rig.idle_type = "wand"
		_attach_wand(true)
		if g.filch.rig:
			g.filch.rig.idle_type = "wand"
	else:
		_attach_wand(false)
		if g.filch.rig:
			g.filch.rig.idle_type = ""
	_ball_look(phase == "in")
	_update_hud()

func _attach_wand(on: bool) -> void:
	if is_instance_valid(wand):
		wand.queue_free()
		wand = null
	if not on:
		return
	var sk: Skeleton3D = g.filch.model.find_child("Skeleton3D", true, false) as Skeleton3D if g.filch.model else null
	var stick := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.006
	cm.bottom_radius = 0.012
	cm.height = 0.34
	stick.mesh = cm
	stick.material_override = st.col_mat(Color(0.25, 0.15, 0.08), 0.6)
	var bi := -1
	if sk:
		for nm in ["wrist.R", "hand.R", "handR", "hand_R", "Hand.R"]:
			bi = sk.find_bone(nm)
			if bi >= 0:
				break
	if bi >= 0:
		var ba := BoneAttachment3D.new()
		sk.add_child(ba)
		ba.bone_idx = bi
		ba.add_child(stick)
		stick.position = Vector3(0, 0.12, 0.03)
		var fi := sk.find_bone("finger3-1.R")
		if fi >= 0:        # HD-Filch: Stab entlang der Finger
			var dv := (sk.get_bone_global_rest(fi).origin - sk.get_bone_global_rest(bi).origin).normalized()
			stick.basis = Basis(Quaternion(Vector3.UP, dv))
			stick.position = dv * 0.22 + Vector3(0, -0.02, 0)
		wand = ba
	else:
		g.filch.add_child(stick)
		stick.position = Vector3(0.3, 1.2, -0.3)
		stick.rotation.x = -1.0
		wand = stick

func _pop(text: String, p: Vector3, col: Color) -> void:
	var l := Label3D.new()
	l.text = text
	l.font = load("res://fonts/Caladea-Bold.ttf")
	l.font_size = 40
	l.pixel_size = 0.004
	l.modulate = col
	l.outline_size = 10
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	add_child(l)
	l.global_position = p
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "global_position", p + Vector3.UP * 0.6, 1.0)
	tw.tween_property(l, "modulate:a", 0.0, 1.0).set_delay(0.3)
	tw.chain().tween_callback(l.queue_free)

func _finish() -> void:
	playing = false
	phase = ""
	ball.visible = false
	ring.visible = false
	_set_fantasy(false)
	if is_instance_valid(hud):
		hud.queue_free()
	var old := best()
	var new_best := maxi(old, score)
	var passed := 0
	for e in RANKING:
		if int(e[1]) >= old and int(e[1]) < new_best:
			passed += 1
	if score > old:
		g.perks["duel_best"] = score
	_update_board()
	var lines := "Punkte: [b]%d[/b]   ·   beste Combo: %d   ·   Bestwert: %d\nPlatz [b]%d[/b] von %d" % [score, best_combo, new_best, rank_of(new_best), RANKING.size() + 1]
	await g.ui.show_card("Duellierclub für Squibs", "Runde vorbei", lines, 3.5)
	if passed > 0:
		g.add_sickel(4 * passed, "%d %s in der Rangliste überholt" % [passed, "Platz" if passed == 1 else "Plätze"])
	if new_best > int(RANKING[-1][1]) and not g.perks.has("flummi"):
		g.perks["flummi"] = true
		g.audio.play("success")
		await g.say([
			["filch", "Platz eins. Vor Agatha Flummfeld. Vor Mrs. Figg. Vor ALLEN."],
			["filch", "Der Goldene Flummi gehört mir. Er kommt ins Büro. Neben die Pritsche. Wo ich ihn sehen kann."],
		])
		g.ui.toast("[b]Goldener Flummi[/b]: Wirft ein frecher Schüler mit Müll oder Stinkbomben, kannst du mit [b]E[/b] fangen.", 5.0)
		if g.freeroam:
			g.freeroam.place_trophy()
	g.control_lock = false
	finished.emit()
