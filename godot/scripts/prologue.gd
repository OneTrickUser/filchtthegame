# Prolog: Gleis 9¾ – Wand-Gag, Bahnsteig (Springen/Hochziehen/Tragen), Schlüssel mit Mrs. Norris, Anschleichen, Einsteigen
class_name Prologue
extends RefCounted

const STEPS := ["Bahnhof", "Gepäck", "Schlüssel", "Stinkbombe", "Einsteigen"]
var g
var S: Dictionary
var percy: Npc

func _init(game) -> void:
	g = game

func run(start := 0) -> void:
	S = g.station.spots
	percy = g.make_npc("percy", Vector3(4.5, -30, 11), 0.0)
	percy.look_target = g.filch
	percy.rig.idle_type = "hips"
	var steps := [step_muggle, step_platform, step_keys, step_sneak, step_board]
	for i in range(start, steps.size()):
		g.write_save(0, i)
		await steps[i].call(i == start)

func place_percy(p: Vector3, yaw := 0.0) -> void:
	percy.global_position = p
	percy.path = []
	percy.face(yaw)

func percy_to(pts: Array, spd := 2.4) -> void:
	percy.go(pts, spd)
	await g.wait_until(func(): return percy.arrived())

func fresh_start(fp: Vector3, yaw: float) -> void:
	g.place_actor(g.filch, fp, yaw)
	g.place_actor(g.cat, fp + Vector3(0.8, 0, 0.6), yaw)
	g.set_camera_behind(g.filch)
	await g.ui.fade(0.0, 0.6)
	g.ui.show_hud(true)

# ---------------------------------------------------- 0: Muggel-Seite
func step_muggle(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	ui.show_hud(false)
	var st: Vector3 = S.muggle_start
	g.place_actor(g.filch, st, PI)
	g.place_actor(g.cat, st + Vector3(-0.9, 0, 0.4), PI)
	g.set_camera_behind(g.filch)
	g.cam_pitch = -0.2
	ui.set_objective("")
	await ui.show_card("Prolog", "Gleis 9¾", "London, am ersten September.\nAuch ein Hausmeister muss irgendwie nach Hogwarts kommen.", 3.5)
	ui.fade(0.0, 1.5)
	ui.show_hud(true)
	await g.say([
		["filch", "Jedes Jahr dasselbe. Muggel-Bahnhof, Muggel-Gedränge, Muggel-Tauben."],
		["norris", "Miau."],
		["filch", "Ganz recht, meine Liebe. Zwischen Gleis 9 und 10. Wir gehen einfach durch die Wand. Diesmal klappt es."],
	])
	ui.tip("Klick ins Bild für die Maus-Kamera · [b]WASD[/b] laufen · [b]Shift[/b] rennen", 9.0)
	ui.set_objective("Geh zur [b]Absperrung[/b] zwischen Gleis 9 und 10.")
	var mk = g.add_marker(S.barrier)
	g.skip_fn = func(): g.place_actor(g.filch, Vector3(4.5, 0, 12.3), PI)
	await g.wait_until(func(): var p: Vector3 = g.filch.global_position; return p.z < 12.5 and absf(p.x - 4.5) < 2.5)
	g.skip_fn = Callable()
	g.remove_marker(mk)
	# Bumm.
	g.control_lock = true
	g.filch.input_dir = Vector3.ZERO
	g.audio.play("clank")
	ui.toast("[b]*BONK*[/b]", 1.0)
	g.cam_shake = 0.4
	g.tween_pos(g.filch, Vector3(g.filch.global_position.x, 0, 13.1), 0.25)
	await g.wait(0.6)
	await g.say([
		["filch", "Aua! … Natürlich. Für einen Squib bleibt eine Wand eben eine Wand."],
		["filch", "Dreißig Jahre im Dienst, und jedes Jahr wieder diese Wand."],
	])
	# Percy kommt aus der Wand
	place_percy(Vector3(5.2, 0, 11.6), 0.0)
	g.control_lock = true
	await percy_to([Vector3(5.5, 0, 13.4)], 1.6)
	await g.say([
		["percy", "Mr. Filch? Percy Weasley, Vertrauensschüler. Professor McGonagall schickt mich."],
		["percy", "Hier entlang, bitte. Und nicht bummeln, der Zug fährt pünktlich!"],
		["filch", "Ein Weasley. Natürlich ist es ein Weasley."],
		["percy", "Halten Sie sich an meinem Ärmel fest. Augen zu, einfach geradeaus."],
	])
	g.control_lock = true
	await ui.fade(1.0, 0.7)
	g.ui.flash()
	g.control_lock = false

# ---------------------------------------------------- 1: Bahnsteig
func step_platform(fresh: bool) -> void:
	var ui: GameUI = g.ui
	if fresh:
		await ui.fade(1.0, 0.01)
	var ms: Vector3 = S.barrier_through
	g.place_actor(g.filch, ms, PI)
	g.place_actor(g.cat, ms + Vector3(-1, 0, 0.3), PI)
	g.set_camera_behind(g.filch)
	g.cam_pitch = -0.18
	place_percy(Vector3(5.5, 0, -0.8), PI)
	ui.fade(0.0, 0.9)
	ui.show_hud(true)
	await g.say([
		["erzaehler", "Dampf, Eulen, Gedränge. Gleis 9¾."],
		["percy", "Willkommen auf dem Gleis! Oh – da ist wohl ein Gepäckwagen umgekippt."],
		["percy", "Kommen Sie einfach über die Koffer rüber, Mr. Filch."],
	])
	ui.tip("Mit der [b]Leertaste[/b] springst du über die Koffer.", 9.0)
	ui.set_objective("Spring über die umgefallenen [b]Koffer[/b] zu Percy.")
	g.skip_fn = func(): g.place_actor(g.filch, Vector3(5.0, 0, 0.8), PI)
	await g.wait_until(func(): return g.filch.global_position.z < 2.2 and g.filch.is_on_floor())
	g.skip_fn = Callable()
	# Truhe oben auf dem Kistenstapel
	var trunk := make_trunk()
	g.lnode(trunk)
	trunk.global_position = S.trunk
	await g.say([
		["percy", "Sehr gut! Ihre Truhe … ist leider ganz oben auf dem Kistenstapel gelandet."],
		["filch", "Selbstverständlich ist sie das."],
	])
	ui.tip("Lauf an eine hohe Kante und drück die [b]Leertaste[/b], um dich [b]hochzuziehen[/b]. Im Sprung hältst du dich an Kanten fest.", 11.0)
	ui.set_objective("Hol deine [b]Truhe[/b] vom Kistenstapel [font_size=16](hochziehen mit Leertaste)[/font_size].")
	var mk = g.add_marker(S.trunk, 1.0)
	var got := { "v": false }
	g.add_interact({ "pos": S.trunk, "r": 1.6, "label": "Truhe nehmen", "cond": func(): return g.filch.carried == null and g.filch.global_position.y > S.trunk.y - 0.3,
		"on_done": func(): got.v = true })
	g.skip_fn = func(): g.place_actor(g.filch, S.trunk + Vector3(-0.3, 0.05, 0.3), PI); got.v = true
	await g.wait_until(func(): return got.v)
	g.skip_fn = Callable()
	g.interactables.clear()
	g.remove_marker(mk)
	g.filch.carry(trunk)
	g.audio.play("pickup", -4.0)
	ui.tip("Du trägst die Truhe. Spring einfach vom Stapel runter.", 6.0)
	ui.set_objective("Bring die Truhe zum [b]Gepäckwagen[/b] des Zuges.")
	mk = g.add_marker(S.van_door)
	var loaded := { "v": false }
	g.add_interact({ "pos": S.van_door, "r": 1.8, "label": "Truhe einladen", "cond": func(): return g.filch.carried == trunk, "on_done": func(): loaded.v = true })
	g.skip_fn = func(): g.place_actor(g.filch, S.van_door + Vector3(0.6, 0, 0), -PI / 2); loaded.v = true
	await g.wait_until(func(): return loaded.v)
	g.skip_fn = Callable()
	g.interactables.clear()
	g.remove_marker(mk)
	var tr: Node3D = g.filch.drop_carried()
	if tr: tr.queue_free()
	g.audio.play("clank", -3.0)
	g.add_ansehen(2)

# ---------------------------------------------------- 2: Schlüssel
func step_keys(fresh: bool) -> void:
	var ui: GameUI = g.ui
	if fresh:
		await fresh_start(S.van_door + Vector3(1.2, 0, 0.5), PI)
	place_percy(Vector3(6.5, 0, -12.0), PI)
	var keys := make_keys()
	g.lnode(keys)
	keys.global_position = S.keys
	await g.say([
		["filch", "Wo … wo sind meine Schlüssel? Eben hatte ich sie noch!"],
		["percy", "Da drüben, hinter den Kisten. Sie müssen durch die Lücke gerollt sein."],
		["filch", "Da passe ich nie durch. Aber jemand anderes …"],
		["norris", "Miau!"],
	])
	ui.tip("Drück [b]Q[/b], um [b]Mrs. Norris[/b] zu steuern. Sie passt durch enge Lücken.", 10.0)
	ui.set_objective("Hol mit [b]Mrs. Norris[/b] den Schlüsselbund hinter den Kisten. [font_size=16](Q)[/font_size]")
	var mk = g.add_marker(S.keys, 1.0)
	var have := { "v": false }
	g.add_interact({ "pos": S.keys, "r": 1.0, "who": "cat", "label": "Schlüssel schnappen", "on_done": func(): have.v = true })
	g.skip_fn = func(): have.v = true
	await g.wait_until(func(): return have.v)
	g.skip_fn = Callable()
	g.interactables.clear()
	g.remove_marker(mk)
	g.cat.carry(keys, Vector3(0, 0.3, 0.3))
	g.audio.play("pickup", -4.0)
	ui.set_objective("Bring die Schlüssel zu [b]Filch[/b].")
	var fpos := func(): return g.filch.global_position
	mk = g.add_marker(fpos)
	var brought := { "v": false }
	g.add_interact({ "pos": fpos, "r": 1.6, "who": "cat", "label": "Schlüssel bringen", "on_done": func(): brought.v = true })
	g.skip_fn = func(): brought.v = true
	await g.wait_until(func(): return brought.v)
	g.skip_fn = Callable()
	g.interactables.clear()
	g.remove_marker(mk)
	var kk: Node3D = g.cat.drop_carried()
	if kk: kk.queue_free()
	g.switch_actor(g.filch)
	await g.say([
		["filch", "Braves Mädchen. Was täte ich nur ohne dich."],
		["norris", "Prrr."],
	])
	g.add_ansehen(1)

# ---------------------------------------------------- 3: Anschleichen
func step_sneak(fresh: bool) -> void:
	var ui: GameUI = g.ui
	var ss: Vector3 = S.sneak_start
	var bp: Vector3 = S.bomber
	if fresh:
		await fresh_start(ss + Vector3(0, 0, 2), PI)
	g.switch_actor(g.filch)
	place_percy(Vector3(6.2, 0, -16.0), PI)
	var kid: Npc = g.make_npc("bomber", bp, PI)
	kid.manual = true
	var bomb := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.07
	sm.height = 0.14
	bomb.mesh = sm
	bomb.material_override = bomb_mat()
	kid.add_child(bomb)
	bomb.position = Vector3(0.18, 1.0, 0.3)
	var K := { "state": "busy", "t": 0.0, "next": 4.0, "meter": 0.0, "armed": false, "caught": false }
	var upd := func(dt: float):
		if not is_instance_valid(kid):
			return
		K.t += dt
		if K.state == "busy":
			var look_back: bool = K.t > K.next and K.t < K.next + 2.2
			if K.t > K.next + 2.2:
				K.t = 0.0
				K.next = 3.0 + randf() * 2.5
			kid.yaw = lerp_angle(kid.yaw, 0.0 if look_back else PI, minf(1.0, dt * 5.0))
			kid.rig.tinker = not look_back
			kid.rig.crouch = 0.2
			bomb.position = kid.model.transform * Vector3(0.0, 1.05, 0.32)
			if K.armed and g.state == "play" and not ui.dialog_active:
				var f: Vector3 = g.filch.global_position
				var dx := f.x - bp.x
				var dz := f.z - bp.z
				var dist := Vector2(dx, dz).length()
				var diff := wrapf(atan2(dx, dz) - kid.yaw, -PI, PI)
				var seen := false
				if dist < 9.0 and absf(diff) < 0.8:
					var eye := bp + Vector3.UP * 1.5
					for hh in [0.3, 0.9, 1.5 - 0.5 * g.filch.rig.crouch]:
						var q := PhysicsRayQueryParameters3D.create(eye, f + Vector3.UP * hh, 1)
						q.exclude = [g.filch.get_rid(), kid.body.get_rid()]
						if g.get_world_3d().direct_space_state.intersect_ray(q).is_empty():
							seen = true
							break
				var heard: bool = not g.filch.sneaking and g.filch.speed > 0.5 and dist < 5.0
				if seen or heard:
					K.meter += dt * (1.6 if heard else 1.1)
				else:
					K.meter = maxf(0.0, K.meter - dt * 0.5)
				ui.detect(g.screen_pos(bp + Vector3.UP * 2.3) if K.meter > 0.02 else null, minf(1.0, K.meter))
				if K.meter >= 1.0:
					K.meter = 0.0
					K.caught = true
		else:
			kid.rig.tinker = false
			kid.rig.crouch = 0.0
	var ticker := Ticker.new(upd)
	g.lnode(ticker)
	await g.say([
		["percy", "Mr. Filch! Sehen Sie den Jungen da vorne? Ich glaube, der hat eine Stinkbombe!"],
		["filch", "Im Zug. Am ersten Tag. Oh, das wird ein Vergnügen."],
		["percy", "Wenn er Sie kommen sieht, versteckt er sie. Sie müssen sich anschleichen."],
	])
	ui.tip("Drück [b]C[/b] zum [b]Schleichen[/b] (nochmal C oder Shift beendet es). Bleib hinter den Koffern, wenn er sich umdreht. Dann [b]E[/b]!", 11.0)
	ui.set_objective("Schleich dich an den Schüler heran und nimm ihm die [b]Stinkbombe[/b] ab.")
	K.armed = true
	var mk = g.add_marker(func(): return kid.global_position)
	var done := { "v": false }
	g.add_interact({ "pos": func(): return kid.global_position, "r": 1.7, "label": "Erwischen!", "on_done": func(): done.v = true })
	g.skip_fn = func(): done.v = true
	while not done.v:
		if K.caught:
			K.caught = false
			ui.detect(null)
			await g.say([["schueler", "Huch – Filch! … Ich hab nichts, ehrlich!"], ["filch", "Grrr. Er hat mich gesehen. Nochmal – diesmal leiser."]])
			g.place_actor(g.filch, ss, PI)
			g.set_camera_behind(g.filch)
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	g.interactables.clear()
	K.armed = false
	K.state = "caught"
	ui.detect(null)
	g.remove_marker(mk)
	kid.face_point(g.filch.global_position)
	bomb.queue_free()
	g.audio.play("success")
	await g.say([
		["filch", "Na, was haben wir denn da? Eine Stinkbombe. Konfisziert!"],
		["schueler", "Aber … die war für meinen Bruder!"],
		["filch", "Dann kann dein Bruder sich bei mir bedanken. Abmarsch!"],
	])
	g.add_conf(1)
	g.add_ansehen(3, "Stinkbombe konfisziert")
	K.state = "leave"
	kid.manual = false
	kid.set_solid(false)
	kid.go([Vector3(9.0, 0, -30), Vector3(9.0, 0, -20)], 2.2)
	await g.wait(0.1)
	ticker.queue_free()
	var cleanup := func():
		await g.wait_until(func(): return not is_instance_valid(kid) or kid.arrived())
		if is_instance_valid(kid): kid.queue_free()
	cleanup.call()

# ---------------------------------------------------- 4: Einsteigen
func step_board(fresh: bool) -> void:
	var ui: GameUI = g.ui
	if fresh:
		await fresh_start(Vector3(4.0, 0, -21.0), PI)
	g.switch_actor(g.filch)
	await percy_to([S.board_door + Vector3(1.0, 0, 1.2)], 2.6)
	g.audio.play("whoosh")
	ui.toast("Der Zug pfeift!", 1.5)
	for e in g.station.steam_emitters:
		e.amount_ratio = 1.0
	ui.set_objective("Steig in den [b]Zug[/b] ein.")
	var mk = g.add_marker(S.board_door)
	var b := { "v": false }
	g.add_interact({ "pos": S.board_door, "r": 1.9, "label": "Einsteigen", "on_done": func(): b.v = true })
	await g.wait_until(func(): return b.v)
	g.interactables.clear()
	g.remove_marker(mk)
	await g.say([
		["percy", "Das Abteil ganz hinten ist für Sie reserviert, Mr. Filch. Mit Katzenkorb."],
		["filch", "Hmpf. Sag deinen Brüdern, ich hab ein Auge auf sie. Auf ALLE."],
		["percy", "Das … sage ich ihnen jedes Jahr, Mr. Filch."],
	])
	await ui.fade(1.0, 1.2)
	ui.set_objective("")

# ---------------------------------------------------- Gegenstände
func bomb_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("6fa83a")
	m.emission_enabled = true
	m.emission = Color("1a3a08")
	m.roughness = 0.5
	return m

func make_trunk() -> Node3D:
	var st: Station = g.station
	var n := Node3D.new()
	st.box(Vector3(0, 0.3, 0), Vector3(0.9, 0.55, 0.5), st.M.leather, false, n)
	st.box(Vector3(0, 0.3, 0), Vector3(0.92, 0.06, 0.52), st.M.gold, false, n)
	for x in [-0.42, 0.42]:
		st.box(Vector3(x, 0.3, 0), Vector3(0.06, 0.57, 0.52), st.M.black, false, n)
	return n

func make_keys() -> Node3D:
	var st: Station = g.station
	var n := Node3D.new()
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.035
	tm.outer_radius = 0.05
	ring.mesh = tm
	ring.material_override = st.M.gold
	ring.rotation.x = PI / 2
	n.add_child(ring)
	for i in 3:
		st.box(Vector3(0.04 + i * 0.02, -0.06, 0), Vector3(0.015, 0.1, 0.005), st.M.gold, false, n).rotation.z = 0.3 - i * 0.3
	return n
