# Prolog: Gleis 9¾ – Wand-Gag, Bahnsteig (Springen/Hochziehen/Tragen), Schlüssel mit Mrs. Norris, Anschleichen, Einsteigen
class_name Prologue
extends RefCounted

const STEPS := ["Bahnhof", "Gepäck", "Schlüssel", "Stinkbombe", "Einsteigen", "Ankunft"]
const ARRIVAL := 5
var g
var S: Dictionary
var percy: Npc

func _init(game) -> void:
	g = game

func run(start := 0) -> void:
	S = g.station.spots
	_make_percy()
	var steps := [step_muggle, step_platform, step_keys, step_sneak, step_board, step_arrival]
	for i in range(start, steps.size()):
		g.write_save(0, i)
		await steps[i].call(i == start)
		g.ui.set_objective("")    # zwischen Aufgaben: nichts anzeigen

func _make_percy() -> void:
	percy = g.make_npc("percy", Vector3(4.5, -30, 11), 0.0)
	percy.look_target = g.filch
	percy.rig.idle_type = "hips"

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
	percy.geist = true
	await percy_to([Vector3(5.5, 0, 13.4)], 1.6)
	percy.geist = false
	await g.say([
		["percy", "Mr. Filch? Percy Weasley, Vertrauensschüler. Professor McGonagall schickt mich."],
		["percy", "Hier entlang, bitte. Und nicht bummeln, der Zug fährt pünktlich!"],
		["filch", "Ein Weasley. Natürlich ist es ein Weasley."],
		["percy", "Halten Sie sich an meinem Ärmel fest. Augen zu, einfach geradeaus."],
	])
	await cine_barrier()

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
	await cine_cart()
	await g.say([
		["erzaehler", "Dampf, Eulen, Gedränge. Gleis 9¾."],
		["percy", "Willkommen auf dem Gleis! Oh – da ist wohl ein Gepäckwagen umgekippt."],
		["percy", "Kommen Sie einfach über die Koffer rüber, Mr. Filch. Ein kleiner Hüpfer!"],
		["filch", "Ein kleiner Hüpfer. In meinem Alter."],
	])
	ui.tip("Drück die [b]Leertaste[/b], um zu [b]springen[/b]. Mit etwas Anlauf kommst du über die Koffer.", 10.0)
	ui.set_objective("Spring über die umgefallenen [b]Koffer[/b] zu Percy. [font_size=16](Leertaste)[/font_size]")
	var mk0 = g.add_marker(Vector3(5.5, 0, -0.8))
	g.skip_fn = func(): g.place_actor(g.filch, Vector3(5.0, 0, 0.8), PI)
	await g.wait_until(func(): return g.filch.global_position.z < 2.2 and g.filch.is_on_floor())
	g.skip_fn = Callable()
	g.remove_marker(mk0)
	await g.say([["percy", "Na bitte! Sehen Sie, geht doch."], ["filch", "Mein Knie sieht das anders."]])
	# Truhe oben auf dem Gepäckberg ganz hinten am Bahnsteig -> Klettern lernen
	var trunk := make_trunk()
	g.lnode(trunk)
	trunk.global_position = S.trunk
	await g.say([
		["percy", "Sehr gut! Ihre Truhe … liegt leider ganz oben auf dem Gepäckberg da hinten. Die Karre ist umgekippt."],
		["filch", "Selbstverständlich tut sie das. Und wer klettert? Der Hausmeister."],
	])
	ui.set_objective("Kletter auf den [b]Gepäckberg[/b] hinten am Bahnsteig und hol deine [b]Truhe[/b].")
	var mk = g.add_marker(S.trunk, 1.0)
	var got := { "v": false }
	var climb_tip := { "v": false }
	g.add_interact({ "pos": S.trunk, "r": 1.5, "label": "Truhe nehmen", "cond": func(): return g.filch.carried == null and g.filch.global_position.y > S.trunk.y - 0.4,
		"on_done": func(): got.v = true })
	g.skip_fn = func(): g.place_actor(g.filch, S.trunk + Vector3(-0.6, 0.05, 0.3), PI); got.v = true
	while not got.v:
		if not climb_tip.v and g.filch.global_position.distance_to(S.pile_front) < 3.0:
			climb_tip.v = true
			ui.tip("Zu hoch zum Drüberspringen: Lauf an die Kante und drück die [b]Leertaste[/b] – Filch [b]zieht sich hoch[/b].", 9.0)
		await g.get_tree().process_frame
	g.skip_fn = Callable()
	g.interactables.clear()
	g.remove_marker(mk)
	g.filch.carry(trunk, Vector3(0, 0.6, 0.62))   # vor dem Bauch – der vorgebeugte Kopf ist sonst in der Truhe
	g.audio.play("pickup", -4.0)
	ui.tip("Du trägst die Truhe – schwer genug, rennen ist damit nicht drin.", 6.0)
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
	var bomb := HdProps.make("Stinkbombe", Vector3.ZERO, 0.0, { "scale": 0.45 })
	kid.add_child(bomb)
	bomb.position = Vector3(0.18, 1.0, 0.3)
	var K := { "state": "busy", "t": 0.0, "next": 4.0, "meter": 0.0, "armed": false, "caught": false, "ct": 0.0 }
	# Sichtkegel wie bei den Zwillingen: zeigt, wohin der Junge schaut (Koffer werfen Sichtschatten)
	var cone_mesh := ImmediateMesh.new()
	var cone := MeshInstance3D.new()
	cone.mesh = cone_mesh
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color(1.0, 0.88, 0.4, 0.2)
	cmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	cmat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	cone.material_override = cmat
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cone.visible = false
	g.lnode(cone)
	cone.global_position = bp + Vector3.UP * 0.05
	var build_cone := func():
		var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
		var eye := bp + Vector3.UP * 0.55
		cone_mesh.clear_surfaces()
		cone_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		var pa = null
		for i in 33:
			var a: float = kid.yaw - 0.8 + 1.6 * i / 32.0
			var dir := Vector3(sin(a), 0, cos(a))
			var q := PhysicsRayQueryParameters3D.create(eye, eye + dir * 9.0, 1)
			q.exclude = [kid.body.get_rid(), g.filch.get_rid(), g.cat.get_rid()]
			var hit: Dictionary = space.intersect_ray(q)
			var d := 9.0 if hit.is_empty() else Vector2(hit.position.x - eye.x, hit.position.z - eye.z).length()
			var p := dir * d
			if pa != null:
				cone_mesh.surface_add_vertex(Vector3.ZERO)
				cone_mesh.surface_add_vertex(pa)
				cone_mesh.surface_add_vertex(p)
			pa = p
		cone_mesh.surface_end()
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
			cone.visible = K.armed
			if K.armed:
				build_cone.call()
				cmat.albedo_color = Color(1.0, 0.88, 0.4, 0.2).lerp(Color(1.0, 0.3, 0.2, 0.3), minf(1.0, K.meter))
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
					K.meter += dt * (1.6 if heard else 1.1) * g.entdeckt_mul()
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
		["filch", "Ich bin so auffällig unauffällig."],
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
	cone.visible = false
	ui.detect(null)
	g.remove_marker(mk)
	kid.face_point(g.filch.global_position)
	bomb.visible = false
	g.audio.play("success")
	await g.say([
		["filch", "Na, was haben wir denn da? Eine Stinkbombe. Konfisziert!"],
		["schueler", "Aber … die war für meinen Bruder!"],
		["filch", "Dann kann dein Bruder sich bei mir bedanken. Abmarsch!"],
	])
	g.add_conf(1, "stinkbombe")
	g.add_ansehen(3, "Stinkbombe konfisziert")
	K.state = "leave"
	kid.manual = false
	kid.set_solid(false)
	kid.go([S.board_door + Vector3(0.5, 0, 0)], 2.2)      # steigt in den Zug – außen um die Koffer herum
	await g.wait(0.1)
	ticker.queue_free()
	bomb.queue_free()   # erst nach dem Ticker freigeben (der hält sie in seinem Lambda)
	cone.queue_free()
	var kref: WeakRef = weakref(kid)
	var cleanup := func():
		await g.wait_until(func(): var k: Object = kref.get_ref(); return k == null or k.arrived())
		var k2: Node = kref.get_ref()
		if k2 != null: k2.queue_free()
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

# ---------------------------------------------------- 5: Ankunft in Hogsmeade, Weg zum Schloss, die Karte
func step_arrival(_fresh: bool) -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.3)
	ui.show_hud(false)
	ui.set_objective("")
	g.filch.frozen = true          # im Zugabteil gibt es keinen Boden für die beiden: nicht fallen lassen
	g.cat.frozen = true
	# Zugfahrt (Zwischensequenz, überspringbar)
	if not OS.has_environment("SKIP_RIDE"):
		g.load_level("ride")
		var ride: TrainRide = g.level_root.get_node("TrainRide")
		await g.get_tree().process_frame
		ui.fade(0.0, 1.2)
		await ride.play()
		await ui.fade(1.0, 0.8)
		g.cine_end()
		ui.show_hud(false)
		g.control_lock = true
	await ui.show_card("Stunden später", "Hogsmeade", "Der Zug hält. Draußen ist es längst dunkel geworden.", 3.2)
	if g.village == null:
		g.load_level("village")
	S = g.station.spots
	_make_percy()
	var V: Village = g.village
	place_percy(Vector3(1.0, 0, -26.5), -PI / 2)
	g.filch.frozen = false
	g.cat.frozen = false
	g.place_actor(g.filch, S.exit_train + Vector3(0, 0.4, 0), PI / 2)
	g.place_actor(g.cat, S.exit_train + Vector3(0.6, 0.4, 1.0), PI / 2)
	g.set_camera_behind(g.filch)
	g.cam_pitch = -0.16
	g.filch.set_lantern_mode(0)
	g.audio.play("whoosh", -6.0)
	ui.fade(0.0, 1.4)
	await g.wait(0.8)
	ui.show_hud(true)
	await g.say([
		["erzaehler", "Hogsmeade. Die Erstklässler setzen mit Booten über den See, alle anderen fahren mit den Kutschen hinauf."],
		["percy", "Mr. Filch! Die Kutschen sind leider voll. Die Lehrer haben die letzte genommen."],
		["snape", "Kutscher, fahre weiter!"],
		["filch", "Natürlich haben sie das. Dann laufe ich eben. Wie jedes Jahr."],
		["percy", "Es ist gar nicht weit! Immer den Weg entlang bis zum Schlosstor."],
		["filch", "Gar nicht weit. Mit meinem Rücken ist alles weit."],
	])
	# Kutschen fahren los (ohne Pferde – jedenfalls ohne sichtbare); die letzte bringt die Brücke zum Einsturz
	await cine_bruecke()
	await g.say([
		["filch", "Was war DAS denn für ein Krach?"],
		["norris", "Miau …"],
		["filch", "Klang teuer. Und nach Arbeit."],
	])
	ui.set_objective("Folge dem Weg hinauf zum [b]Schlosstor[/b].")
	ui.tip("Raus aus dem Bahnhofshof und den Weg hinauf. Shift rennt – aber Filch geht schnell die Puste aus.", 9.0)
	var mk = g.add_marker(S.gate)
	# Wer im Bach landet, steht mit nassen Füßen wieder am Ufer
	var dry := { "filch": S.exit_train, "cat": S.exit_train }
	var wet_fn := func(_dt: float):
		for a: Actor in [g.filch, g.cat]:
			var key := "filch" if a == g.filch else "cat"
			var p := a.global_position
			if V.in_stream(p) and a.is_on_floor() and p.y < 0.2:
				g.place_actor(a, dry[key] + Vector3.UP * 0.05)
				if a == g.active:
					g.audio.play("splat", -2.0, 1.4)
					g.ui.toast("[b]Platsch![/b] Nasse Füße – zurück ans Ufer." if a == g.filch else "[b]Fauch![/b] Mrs. Norris hasst Wasser.", 1.8)
					g.set_camera_behind(a)
				else:
					g.audio.play("meow", -6.0)
			elif a.is_on_floor() and not Village.STREAM.grow(0.7).has_point(Vector2(p.x, p.z)):
				dry[key] = p
	var wet_tick := Ticker.new(wet_fn)
	g.lnode(wet_tick)
	# Ein toter Baum kracht über den Weg
	g.skip_fn = func(): g.place_actor(g.filch, Vector3(11.2, 0, -59.0), PI)
	await g.wait_until(func(): return g.filch.global_position.z < -57.5)
	g.skip_fn = Callable()
	g.audio.play("whoosh", -4.0, 0.6)
	await V.fall_tree()
	g.audio.play("clank", 0.0, 0.5)
	g.audio.play("splat", -2.0, 0.6)
	g.cam_shake = 0.5
	await g.wait(0.5)
	await g.say([
		["filch", "WAAH! … Natürlich. Ein Baum. Heute fällt mir wirklich ALLES vor die Füße."],
		["norris", "Miau."],
		["filch", "Drüber? Mit meinem Knie? … Na schön. Wie bei den Koffern."],
	])
	ui.tip("Spring mit der [b]Leertaste[/b] über den Baumstamm – mit Anlauf ([b]Shift[/b]) geht's leichter.", 10.0)
	ui.set_objective("Spring über den umgestürzten [b]Baum[/b]. [font_size=16](Leertaste)[/font_size]")
	g.skip_fn = func(): g.place_actor(g.filch, Vector3(14.6, 0, -69.5), PI * 0.9)
	await g.wait_until(func(): return V.past_log(g.filch.global_position) and g.filch.is_on_floor())
	g.skip_fn = Callable()
	g.add_ansehen(1, "Hürde genommen")
	ui.set_objective("Folge dem Weg hinauf zum [b]Schlosstor[/b].")
	g.skip_fn = func(): g.place_actor(g.filch, Vector3(15.0, 0, -75.0), PI)
	await g.wait_until(func(): return g.filch.global_position.z < -74.0)
	g.skip_fn = Callable()
	# Die Zwillinge rennen vorbei – und verlieren etwas
	var f: Vector3 = g.filch.global_position
	var fred: Npc = g.make_npc("fred", Vector3(10.0, 0, -54.0), PI)
	var george: Npc = g.make_npc("george", Vector3(10.8, 0, -52.5), PI)
	var run: Array = []
	for p in Village.PATH.slice(1) + [Vector2(20.0, -122.0)]:
		run.append(Vector3(p.x, 0, p.y))
	for n in [fred, george]:
		n.set_solid(false)
		n.look_target = null
		n.hop = true
		n.water = V.in_stream
	fred.go(run, 5.6)
	george.go(run.map(func(v): return v + Vector3(0.7, 0, 0.6)), 5.4)
	g.audio.play("cackle", -8.0, 0.8)
	await g.wait_until(func(): return fred.global_position.distance_to(g.filch.global_position) < 4.0 or fred.global_position.z < g.filch.global_position.z)
	g.bubble(fred, "Abend, Mr. Filch!", 2.0, 2.2)
	await g.wait(0.6)
	g.bubble(george, "Schöne Nacht für einen Spaziergang!", 2.2, 2.2)
	# fallen lassen erst auf trockenem, flachem Weg (nicht im Bach, nicht auf dem Stamm, nicht im Sprung)
	var dry_ok := func() -> bool:
		var fp: Vector3 = fred.global_position
		var p2 := Vector2(fp.x, fp.z)
		return fp.z < g.filch.global_position.z - 4.0 and not fred.air and not Village.STREAM.grow(1.2).has_point(p2) \
			and p2.distance_to(Village.LOG_C) > 2.5 and V.ground_at(fp.x, fp.z, 0.0) < 0.05
	await g.wait_until(dry_ok)
	var drop: Vector3 = fred.global_position
	drop.y = 0.07   # über allen Wegstücken
	if g.dev_mode != "":
		print("DEV: Pergament bei %s, Bach=%s" % [drop, V.in_stream(drop)])
	var parch := make_parchment()
	g.lnode(parch)
	parch.global_position = drop
	g.audio.play("paper", -6.0)
	var bye := func():
		await g.wait_until(func(): return not is_instance_valid(fred) or fred.arrived())
		if is_instance_valid(fred): fred.queue_free()
		if is_instance_valid(george): george.queue_free()
	bye.call()
	await g.wait(0.6)
	await g.say([
		["filch", "Die Weasley-Zwillinge. Natürlich. Kaum aus dem Zug, schon in vollem Galopp."],
		["norris", "Miau!"],
		["filch", "Was ist, meine Süße? … Die haben was verloren."],
	])
	ui.set_objective("Heb auf, was die Zwillinge verloren haben.")
	var mk2 = g.add_marker(drop, 1.0)
	var got := { "v": false }
	g.add_interact({ "pos": drop, "r": 1.6, "label": "Pergament aufheben", "on_done": func(): got.v = true })
	await g.wait_until(func(): return got.v)
	g.interactables.clear()
	g.remove_marker(mk2)
	parch.queue_free()
	g.audio.play("pickup", -4.0)
	await g.say([
		["filch", "Ein leeres Stück Pergament. Was wollen zwei Weasleys mit einem leeren …"],
		["filch", "Ich warne dich, Pergament. Ich bin der Hausmeister. Zeig mir, was du verbirgst!"],
	])
	g.control_lock = true
	await g.map_view.greet([
		"Die Herren Kartenmacher grüßen Mr. Argus Filch",
		"und bitten ihn höflichst, seine Hakennase aus fremden Pergamenten herauszuhalten.",
		"Ein Herr fügt hinzu: Haare waschen würde auch nicht schaden.",
		"Ein weiterer Herr findet die Katze hässlich.",
	])
	g.map_view.close()
	g.control_lock = false
	await g.say([
		["filch", "Die Katze?! WIE KANN ES – … Moment."],
		["filch", "Wege. Mauern. Der See. Das ist eine KARTE. Und da laufen Fußspuren drüber. Mit Namen!"],
		["norris", "Mrrrau."],
		["filch", "„Fred Weasley“, „George Weasley“ – direkt vor mir, auf dem Weg zum Tor. Hab ich euch."],
		["filch", "Die behalte ich. Konfisziert!"],
	])
	g.has_map = true
	g.add_ansehen(3, "Seltsames Pergament konfisziert")
	g.write_save(0, ARRIVAL)
	ui.tip("Drück [b]M[/b] für die [b]Karte[/b]: Sie zeigt wichtige Leute und dein Ziel – hinlaufen musst du selbst.", 12.0)
	ui.set_objective("Schau mit [b]M[/b] auf die Karte.")
	g.skip_fn = func(): pass
	await g.wait_until(func(): return g.map_view.is_open or not g.skip_fn.is_valid())
	g.skip_fn = Callable()
	# Der Bach: über die Trittsteine springen
	if g.filch.global_position.z > -88.5:
		ui.set_objective("Geh weiter den Weg hinauf zum [b]Schlosstor[/b].")
		g.skip_fn = func(): g.place_actor(g.filch, Vector3(13.0, 0, -86.5), PI)
		await g.wait_until(func(): return g.filch.global_position.z < -86.0)
		g.skip_fn = Callable()
		await g.say([
			["filch", "Wo … wo ist die BRÜCKE?! Dreißig Jahre hat die gehalten!"],
			["norris", "Mrrr."],
			["filch", "Nur noch die Pfeiler stehen. Und nasse Füße HASSE ich. Also: von Stein zu Stein."],
		])
		ui.tip("Spring über die [b]Brückenpfeiler[/b]. Wer danebentritt, landet im Wasser und muss zurück ans Ufer.", 10.0)
		ui.set_objective("Überquere den Bach über die Reste der [b]Brücke[/b]. [font_size=16](Leertaste)[/font_size]")
		g.skip_fn = func(): g.place_actor(g.filch, Vector3(13.0, 0, -95.5), PI)
		await g.wait_until(func(): return g.filch.global_position.z < -94.6 and g.filch.is_on_floor())
		g.skip_fn = Callable()
		g.add_ansehen(1, "Trockenen Fußes")
	ui.set_objective("Geh zum [b]Schlosstor[/b].")
	var at := { "v": false }
	g.add_interact({ "pos": S.gate, "r": 2.4, "label": "Tor öffnen", "on_done": func(): at.v = true })
	await g.wait_until(func(): return at.v)
	g.interactables.clear()
	g.remove_marker(mk)
	await cine_tor()
	wet_tick.queue_free()
	g.control_lock = false

# ---------------------------------------------------- Gegenstände
func make_parchment() -> Node3D:
	var n := Node3D.new()
	n.add_child(HdProps.make("Pergamente", Vector3.ZERO))
	return n

func bomb_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("6fa83a")
	m.emission_enabled = true
	m.emission = Color("1a3a08")
	m.roughness = 0.5
	return m

# ---------------------------------------------------- Zwischensequenzen
# Filch hält sich an Percys Ärmel fest, beide laufen durch die Absperrung – Schnitt auf die Gleisseite.
func cine_barrier() -> void:
	var ui: GameUI = g.ui
	var st: Station = g.station
	g.cine_begin()
	st.barrier_body.collision_layer = 0
	var ws: float = g.filch.walk_speed
	g.filch.walk_speed = 1.7
	percy.look_target = null
	percy.geist = true
	g.cine_shot(Vector3(3.2, 1.9, 17.2), Vector3(4.6, 1.2, 11.5))
	percy.go([Vector3(4.75, 0, 12.7), Vector3(4.75, 0, 7.4)], 1.75)
	await g.cine_wait(0.5)
	g.cine_walk(g.filch, Vector3(4.4, 0, 8.3), 8.0)
	await g.cine_move(Vector3(3.2, 1.9, 17.2), Vector3(4.6, 1.2, 11.5), Vector3(3.9, 1.6, 15.0), Vector3(4.6, 1.3, 10.8), 2.6)
	var end: float = g.t + 3.0
	while g.filch.global_position.z > 11.0 and g.t < end and not g.cine_skip:
		await g.get_tree().process_frame
	g.audio.play("whoosh", -4.0)
	ui.flash()
	# Gleisseite: die beiden kommen aus der Mauer
	g.cine_shot(Vector3(7.9, 1.5, 5.6), Vector3(4.6, 1.25, 9.8), 58.0)
	end = g.t + 3.0
	while g.filch.global_position.z > 8.9 and g.t < end and not g.cine_skip:
		await g.get_tree().process_frame
	if not g.cine_skip:
		g.bubble(g.filch, "… Ich hasse diese Wand.", 1.8)
	await g.cine_wait(1.4)
	await ui.fade(1.0, 0.5)
	g.filch.walk_speed = ws
	st.barrier_body.collision_layer = 5
	percy.look_target = g.filch
	percy.geist = false
	g.cine_end()

# Die Kutschen rollen los; die letzte ist zu schwer für die alte Holzbrücke.
func cine_bruecke() -> void:
	var V: Village = g.village
	var route: Array = Village.spline([Vector2(9.0, -40.0)] + Village.PATH + [Vector2(20.0, -116.0)], 0.6)
	var n := V.coaches.size()
	var wege: Array = []
	for c: Node3D in V.coaches:
		wege.append(route_ab(Vector2(c.position.x, c.position.z), route))
	# Ort auf dem Weg nach d Metern (mit Brückenhöhe); false = am Tor angekommen
	var stelle := func(i: int, d: float, dt: float) -> bool:
		var c: Node3D = V.coaches[i]
		var pts: Array = wege[i]
		var k := 0
		while k < pts.size() - 1 and d > pts[k].distance_to(pts[k + 1]):
			d -= pts[k].distance_to(pts[k + 1])
			k += 1
		if k >= pts.size() - 1:
			c.visible = false
			return false
		var p: Vector2 = pts[k].move_toward(pts[k + 1], d)
		var dir: Vector2 = pts[k + 1] - pts[k]
		var y0 := V.bruecke_y(p.y + 1.2)
		var y1 := V.bruecke_y(p.y - 1.2)
		c.position = Vector3(p.x, (y0 + y1) / 2.0 + 0.012 * sin(g.t * 17.0 + i), p.y)
		c.rotation.y = lerp_angle(c.rotation.y, atan2(dir.x, dir.y) + PI, minf(1.0, dt * 6.0))
		c.rotation.x = lerpf(c.rotation.x, -atan2(y1 - y0, 2.4), minf(1.0, dt * 10.0))
		return true
	g.cine_begin()
	# 1) Abfahrt vom Bahnhofshof
	var tau := 0.0
	var last: Node3D = V.coaches[n - 1]
	while tau < 4.2 and not g.cine_skip:
		var dt := minf(g.get_process_delta_time(), 0.05)
		tau += dt
		for i in n:
			stelle.call(i, maxf(0.0, tau - (n - 1 - i) * 0.0 - i * 0.55) * 3.4, dt)
		var c0: Node3D = V.coaches[0]
		g.cine_shot(Vector3(5.4, 2.1, -37.5), c0.position.lerp(last.position, 0.45) + Vector3.UP * 1.1, 58.0)
		await g.get_tree().process_frame
	# 2) an der Brücke: die vorletzte rollt drüber, die letzte bricht ein
	if not g.cine_skip:
		await g.ui.fade(1.0, 0.25)
	var d_br: Array = []
	for i in n:
		var l := 0.0
		var pts: Array = wege[i]
		for k in pts.size() - 1:
			if pts[k + 1].y < Village.STREAM.end.y:
				break
			l += pts[k].distance_to(pts[k + 1])
		d_br.append(l)
	var los := false
	tau = 0.0
	var licht := OmniLight3D.new()       # Mondschein über dem Bach, nur für diese Szene
	licht.position = Vector3(17.0, 4.6, -91.5)
	licht.light_color = Color(0.68, 0.78, 1.0)
	licht.light_energy = 2.6
	licht.omni_range = 13.0
	g.lnode(licht)
	g.ui.fade(0.0, 0.3)
	while tau < 7.4 and not g.cine_skip:
		var dt := minf(g.get_process_delta_time(), 0.05)
		tau += dt
		for i in n:
			var c: Node3D = V.coaches[i]
			if i < n - 2:
				c.visible = false
			else:
				stelle.call(i, d_br[i] - (9.0 if i == n - 1 else 2.0) + tau * 3.6, dt)
		var schau: Vector3 = last.position.lerp(Vector3(13.0, 0.4, -91.0), smoothstep(2.2, 3.4, tau)) + Vector3.UP * 0.6
		g.cine_shot(Vector3(19.4 - tau * 0.16, 1.55 + tau * 0.06, -92.4 + tau * 0.12), schau, 54.0)
		if tau > 1.7 and tau < 2.6 and fmod(tau, 0.35) < dt:
			g.audio.play("clank", -12.0, 0.55 + randf() * 0.2)     # Knarren
		if not los and last.position.z < Village.STREAM.position.y + 1.6:
			los = true
			V.bruecke_einsturz(last.position.z)
			g.audio.play("clank", 0.0, 0.5)
			g.audio.play("splat", -2.0, 0.6)
			g.cam_shake = 0.4
			g.bubble(last, "Hoppla. Das repariert der Hausmeister!", 2.8, 2.9)
		await g.get_tree().process_frame
	licht.queue_free()
	V.bruecke_fertig()
	for c: Node3D in V.coaches:
		c.visible = false
	if not g.cine_skip:
		await g.ui.fade(1.0, 0.3)
	g.cine_end()
	g.set_camera_behind(g.filch)
	g.ui.fade(0.0, 0.5)

# Wegpunkte ab dem Standort der Kutsche
func route_ab(von: Vector2, route: Array) -> Array:
	return [von] + route

# Das Tor schwingt auf, Filch humpelt hindurch – mit eigenen Schritten, nicht geschoben
func cine_tor() -> void:
	var V: Village = g.village
	var t0 := Village.GATE
	g.cine_begin()
	g.cat_pinned = false
	g.place_actor(g.filch, t0 + Vector3(-0.2, 0.05, 2.6), PI)
	g.place_actor(g.cat, t0 + Vector3(0.9, 0.05, 3.6), PI)
	var p0 := t0 + Vector3(1.5, 1.5, -5.6)
	g.cine_shot(p0, t0 + Vector3(0, 1.3, 1.0), 52.0)
	await g.cine_wait(0.5)
	V.open_gate()
	g.audio.play("clank", -2.0, 0.7)
	await g.cine_wait(1.5)
	g.ui.subtitle("Filch", "Zu Hause. Wenn man das so nennen will.", 3.2)
	g.audio.speak("filch", "Zu Hause. Wenn man das so nennen will.")
	var ws: float = g.filch.walk_speed
	g.filch.walk_speed = 1.7
	g.cine_walk(g.filch, t0 + Vector3(-0.4, 0, -4.4), 6.0)
	await g.cine_move(p0, t0 + Vector3(0, 1.3, 1.0), p0 + Vector3(0.9, 0.1, -1.2), t0 + Vector3(-0.3, 1.25, -2.6), 2.9, 52.0, 50.0)
	await g.ui.fade(1.0, 1.1)
	g.filch.walk_speed = ws
	g.ui.subtitle("", "", 0.0)
	g.cine_end()
	g.control_lock = true

# Ein Gepäckwagen mit einem Kofferturm wackelt, kippt um – und die Koffer verteilen sich quer über den Bahnsteig.
func cine_cart() -> void:
	var st: Station = g.station
	var cases: Array = st.row_cases
	var cart: Node3D = st.cart_node
	var n := cases.size()
	# Turm auf dem Wagen: zwei Koffer pro Lage, die nahen Koffer der Reihe liegen unten
	var slots: Array = []
	var y := 0.42
	var k := 0
	while k < n:
		var lay_h := 0.0
		for side in [-0.3, 0.3]:
			if k >= n:
				break
			var h: float = cases[n - 1 - k][2]
			slots.append(Transform3D(Basis(Vector3.UP, sin(k * 1.7) * 0.15), Vector3(0.5 + sin(k * 2.9) * 0.08, y + h / 2.0, side)))
			lay_h = maxf(lay_h, h)
			k += 1
		y += lay_h
	var fly: Array = []   # je Koffer: [mesh, Ende, Start (beim Loslassen), Loslass-Zeit, Dauer, Bogenhöhe, Drall, gelandet]
	for i in n:
		var c: Array = cases[n - 1 - i]
		var dist: float = (c[1] as Transform3D).origin.distance_to(Station.CART_AT)
		fly.append([c[0], c[1], Transform3D(), 1.25 + (n - 1 - i) * 0.03, 0.55 + dist * 0.045, 0.5 + dist * 0.09, (1.0 if i % 2 == 0 else -1.0) * (2.0 + fmod(i * 0.77, 2.0)), false])
	var place_on_cart := func():
		for i in n:
			(fly[i][0] as Node3D).transform = cart.transform * (slots[i] as Transform3D)
	cart.rotation.z = 0.0
	place_on_cart.call()
	g.cine_begin()
	var p0 := Vector3(5.6, 2.5, 8.4)
	var l0 := Vector3(7.2, 1.2, 2.2)
	g.cine_shot(p0, l0)
	var tau := 0.0
	var landed := 0
	var said := false
	while landed < n and not g.cine_skip:
		var dt := minf(g.get_process_delta_time(), 0.05)
		tau += dt
		if tau < 1.1:
			cart.rotation.z = sin(tau * 13.0) * 0.06 * (tau / 1.1)
		else:
			var kk := clampf((tau - 1.1) / 0.6, 0.0, 1.0)
			cart.rotation.z = 1.35 * kk * kk
			if not said:
				said = true
				g.bubble(percy, "Vorsicht!", 1.6)
				g.audio.play("whoosh", -6.0, 0.8)
		landed = 0
		for i in n:
			var f: Array = fly[i]
			var node: Node3D = f[0]
			if tau < float(f[3]):
				node.transform = cart.transform * (slots[i] as Transform3D)
				continue
			if f[2] == Transform3D():
				f[2] = node.transform
			var rel: float = f[3]
			var dur: float = f[4]
			var q := clampf((tau - rel) / dur, 0.0, 1.0)
			var a: Transform3D = f[2]
			var b: Transform3D = f[1]
			var arc: float = f[5]
			var spin: float = f[6]
			var pos: Vector3 = a.origin.lerp(b.origin, q) + Vector3.UP * (4.0 * q * (1.0 - q) * arc)
			var rot := Quaternion(a.basis.orthonormalized()).slerp(Quaternion(b.basis.orthonormalized()), q) * Quaternion(Vector3(0, 0, 1), (1.0 - q) * spin)
			node.transform = Transform3D(Basis(rot), pos)
			if q >= 1.0:
				landed += 1
				if not f[7]:
					f[7] = true
					if i % 3 == 0:
						g.audio.play("clank", -10.0, randf_range(0.8, 1.2))
						g.cam_shake = 0.15
		await g.get_tree().process_frame
	# Endzustand (auch nach dem Überspringen)
	cart.rotation.z = 1.35
	for f in fly:
		(f[0] as Node3D).transform = f[1]
	await g.cine_wait(0.7)
	g.bubble(percy, "Ups.", 1.4)
	await g.cine_wait(0.8)
	# zurück hinter Filch
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	var cp: Vector3 = g.camera.global_position
	await g.cine_move(g.cine_cam.global_position, g.cine_cam.global_position - g.cine_cam.global_basis.z * 5.0, cp, cp - g.camera.global_basis.z * 5.0, 1.4, 55.0, g.settings.v.fov)
	g.cine_end()

func make_trunk() -> Node3D:
	var st: Station = g.station
	var n := Node3D.new()
	st.trunk_prop(Vector3(0, 0.3, 0), Vector3(0.9, 0.55, 0.5), false, n)
	return n

func make_keys() -> Node3D:
	var n := Node3D.new()
	var bund := HdProps.make("Schluesselbund", Vector3(0, 0.03, -0.12))
	bund.rotation.x = -PI / 2          # liegt flach am Boden
	n.add_child(bund)
	return n
