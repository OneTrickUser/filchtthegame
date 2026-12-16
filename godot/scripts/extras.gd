# Kleinere Ereignisse im freien Spiel:
#  - Pärchen nach der Sperrstunde (nachts ab Tag 3): leise anschleichen (schleichen, Laterne aus) und erwischen
#  - Schneeballschlacht (tagsüber, jeder 5. Tag ab Tag 2) in den Ländereien: Werfer einzeln schnappen
#  - Thestrale (nachts im Wald): sieht nur Mrs. Norris
class_name Extras
extends Node

const KIDS := ["s0", "s1", "s2", "s3", "s4", "s5", "s6", "s7"]
const COUPLE_SPOTS := [
	[Vector3(29.5, Annex.Y0 + 15.0, 22.4), "vor dem verbotenen dritten Stock"],
	[Vector3(35.5, Annex.Y0 + 15.0, 22.4), "an der Tür zum Astronomieturm"],
	[Vector3(36.4, Annex.Y0 + 5.0, 14.2), "am Ostabsatz im Treppenhaus"],
	[Vector3(12.0, 0, 17.0), "hinten im Schlosshof"],
	[Vector3(-2.0, 0, 15.0), "im Schlosshof"],
]
const SNOW_AT := Vector3(10.0, Grounds.Y, 22.0)
const THESTRAL_AT := Vector3(-106.0, 0, 66.0)

var g
var fr
var couples: Array = []        # { a, b, pos, fled, caught, heard, where }
var snow := {}                 # { kids: [{npc, caught}], cd, hits, on }
var thestral: Node3D

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Extras"

func spawn() -> void:
	couples.clear()
	snow = {}
	thestral = null
	if int(g.chapter) < 3:
		return
	if g.dark_level and g.day >= 3:
		_spawn_couples()
		_spawn_thestral()
	if not g.dark_level and g.day >= 2 and g.day % 5 == 2 and fr.grounds != null and not g.day_done.has("schnee"):
		_spawn_snow()

func _npc(file: String, p: Vector3, yaw: float) -> Npc:
	var n: Npc = g.make_npc(file, p, yaw, "student")
	fr.nodes.append(n)
	return n

# ---------------- Pärchen ----------------
func _spawn_couples() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = g.day * 389 + 11
	var idx := range(COUPLE_SPOTS.size())
	for k in idx.size():
		var j := rng.randi_range(k, idx.size() - 1)
		var tmp = idx[k]; idx[k] = idx[j]; idx[j] = tmp
	for k in 2:
		var key := "paar_%d" % k
		if g.day_done.has(key):
			continue
		var s: Array = COUPLE_SPOTS[idx[k]]
		var p: Vector3 = s[0]
		var a := _npc(KIDS[rng.randi() % KIDS.size()], p + Vector3(-0.35, 0.05, 0), PI / 2)
		var b := _npc(KIDS[rng.randi() % KIDS.size()], p + Vector3(0.35, 0.05, 0), -PI / 2)
		for n in [a, b]:
			if n.rig:
				n.rig.idle_type = "talk"
		couples.append({ "a": a, "b": b, "pos": p, "fled": false, "caught": false, "heard": false, "where": s[1], "key": key, "giggle": 0.0 })
	if not couples.is_empty() and not g.ruf.wege.get("paar_tip", false):
		g.ruf.wege["paar_tip"] = true
		g.ui.tip("Nach der Sperrstunde treiben sich [b]Pärchen[/b] im Schloss herum. Leise anschleichen: schleichen, Laterne aus!", 5.0)

func _couple_tick(c: Dictionary, dt: float) -> void:
	if c.fled or c.caught or not is_instance_valid(c.a):
		return
	var fp: Vector3 = g.filch.global_position
	var p: Vector3 = c.pos
	if absf(fp.y - p.y) > 3.0:
		return
	var d := Vector2(fp.x - p.x, fp.z - p.z).length()
	c.giggle -= dt
	if d < 16.0 and c.giggle <= 0.0:
		c.giggle = randf_range(3.0, 6.0)
		(c.a if randf() < 0.5 else c.b).say_bubble(["*kicher*", "Psst!", "Nur noch ein Kuss …", "Hast du was gehört?", "Hihi … nicht da!"].pick_random(), 1.6)
		if not c.heard:
			c.heard = true
			g.ui.toast("Gekicher %s …" % c.where, 2.0)
	var hidden: bool = g.filch.sneaking and g.filch.lantern_mode != 0
	if d < 2.6 and g.active == g.filch:
		_catch(c)
	elif d < 9.0 and not hidden:
		_flee(c)

func _flee(c: Dictionary) -> void:
	c.fled = true
	g.day_done[c.key] = 1
	c.a.say_bubble("FILCH! Lauf!", 1.5)
	var away: Vector3 = c.pos + (c.pos - g.filch.global_position).normalized() * 12.0
	away.y = c.pos.y
	for n in [c.a, c.b]:
		n.go([away], 3.2)
	g.ruf.nudge("schueler", 0.5)
	g.ui.toast("Weg sind sie. Zu laut, Argus – das nächste Mal leiser (schleichen, Laterne aus).", 2.4)
	await g.wait(4.0)
	for n in [c.a, c.b]:
		if is_instance_valid(n):
			n.queue_free()

func _catch(c: Dictionary) -> void:
	c.caught = true
	g.day_done[c.key] = 1
	g.audio.play("alert", -6.0, 1.2)
	await g.say([
		["filch", "SO! Händchenhalten nach der Sperrstunde! NACHSITZEN! Alle beide!"],
		["schueler", ["Wir haben nur … Astronomie gelernt!", "Wir … suchen nur das Klo!", "Das ist nicht so, wie es aussieht!"].pick_random()],
		["filch", ["Ohne Teleskop?!", "Das Klo ist im ersten Stock. Und da wird nicht geknutscht!", "Es ist GENAU so, wie es aussieht!"].pick_random()],
	])
	g.add_ansehen(2.0, "Pärchen nach der Sperrstunde erwischt")
	g.ruf.add("schueler", -1.5, "„Filch hat uns beim Knutschen erwischt. Ich sterbe.“")
	g.add_sickel(2, "McGonagall zahlt Fangprämie. Inoffiziell.")
	var away: Vector3 = c.pos + Vector3(0, 0, -10.0)
	for n in [c.a, c.b]:
		if is_instance_valid(n):
			n.go([away], 1.6)
	await g.wait(5.0)
	for n in [c.a, c.b]:
		if is_instance_valid(n):
			n.queue_free()

# ---------------- Schneeballschlacht ----------------
func _spawn_snow() -> void:
	var kids: Array = []
	for i in 4:
		var a := float(i) / 4.0 * TAU
		var p := SNOW_AT + Vector3(cos(a) * 5.0, 0.05, sin(a) * 4.0)
		var n := _npc(KIDS[(i * 3 + g.day) % KIDS.size()], p, a + PI)
		kids.append({ "npc": n, "caught": false })
	snow = { "kids": kids, "cd": 2.0, "hits": 0, "on": false }
	g.ui.tip("Draußen in den Ländereien ist eine [b]Schneeballschlacht[/b] im Gange. Das ist gegen die Schulordnung. Irgendwo.", 4.0)

func _snow_tick(dt: float) -> void:
	var fp: Vector3 = g.filch.global_position
	var d := Vector2(fp.x - SNOW_AT.x, fp.z - SNOW_AT.z).length()
	var near := d < 22.0 and absf(fp.y - SNOW_AT.y) < 5.0
	if near and not snow.on:
		snow.on = true
		g.ui.set_objective("Schneeballschlacht beenden: alle [b]4 Werfer[/b] schnappen!")
	elif not near and snow.on and d > 40.0:
		snow.on = false
		g.ui.set_objective("")
	if not snow.on:
		return
	var left := 0
	for k in snow.kids:
		if k.caught or not is_instance_valid(k.npc):
			continue
		left += 1
		var kp: Vector3 = k.npc.global_position
		if Vector2(fp.x - kp.x, fp.z - kp.z).length() < 1.9 and g.active == g.filch:
			k.caught = true
			k.npc.say_bubble(["Schon gut, schon gut!", "Aua, mein Ohr!", "Das war ER! Nicht ich!"].pick_random(), 2.0)
			k.npc.go([SNOW_AT + Vector3(0, 0, -30.0)], 1.8)
			g.audio.play("pickup", -6.0, 0.8)
			left -= 1
		else:
			k.npc.face_point(fp)
	if left <= 0:
		_snow_end()
		return
	snow.cd -= dt
	if snow.cd <= 0.0:
		snow.cd = randf_range(1.0, 2.2)
		var thrower = null
		for k in snow.kids:
			if not k.caught and is_instance_valid(k.npc) and (thrower == null or randf() < 0.5):
				thrower = k.npc
		if thrower:
			_throw(thrower)

func _throw(from: Npc) -> void:
	var a: Vector3 = from.global_position + Vector3(0, 1.4, 0)
	var target: Vector3 = g.filch.global_position + Vector3(0, 1.3, 0) + g.filch.velocity * 0.5
	var ball := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.1; sm.height = 0.2; sm.radial_segments = 8; sm.rings = 4
	ball.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.97, 0.98, 1.0)
	ball.material_override = mat
	g.level_root.add_child(ball)
	ball.global_position = a
	var dur := clampf(a.distance_to(target) / 13.0, 0.3, 1.1)
	var tw := ball.create_tween()
	tw.tween_method(func(k: float):
		if is_instance_valid(ball):
			ball.global_position = a.lerp(target, k) + Vector3(0, sin(k * PI) * 1.2, 0), 0.0, 1.0, dur)
	await tw.finished
	if not is_instance_valid(ball):
		return
	ball.queue_free()
	if snow.is_empty() or not snow.on:
		return
	if ball.global_position.distance_to(g.filch.global_position + Vector3(0, 1.3, 0)) < 0.9:
		snow.hits += 1
		g.stamina = maxf(0.0, g.stamina - 0.05)
		g.audio.play("whoosh", -8.0, 1.6)
		g.bubble(g.filch, ["KALT! KALT!", "In den KRAGEN! Ihr Bestien!", "Das gibt Nachsitzen bis WEIHNACHTEN!", "Mrs. Norris, BEISS SIE!"].pick_random(), 1.6, 2.25)

func _snow_end() -> void:
	var hits: int = snow.hits
	snow = {}
	g.day_done["schnee"] = 1
	g.ui.set_objective("")
	g.audio.play("success")
	if hits >= 6:
		g.ui.show_card("Schneeballschlacht vorbei", "Filch sieht aus wie ein Schneemann",
			"Alle vier geschnappt. Aber %d Treffer. Die Schüler werden noch Jahre davon erzählen." % hits, 3.5)
		g.ruf.add("schueler", 3.0, "„Hast du Filch gesehen? Ein SCHNEEMANN mit Laterne!“")
	else:
		g.ui.toast("Schneeballschlacht beendet. Nur %d Treffer abbekommen." % hits, 2.4)
	g.add_ansehen(3.0, "Ordnung in den Ländereien")
	g.add_sickel(3, "Für jeden Werfer ein Sickel Strafgeld … für mich")

# ---------------- Thestrale ----------------
func _spawn_thestral() -> void:
	if fr.wald == null or g.day_done.has("thestral"):
		return
	thestral = Node3D.new()
	fr.wald.add_child(thestral)
	fr.nodes.append(thestral)
	var p: Vector3 = fr.wald.W(THESTRAL_AT.x, THESTRAL_AT.z)
	p.y = g.ground_at(p.x, p.z, p.y + 1.0)
	thestral.global_position = p
	thestral.rotation.y = 0.6
	var black := StandardMaterial3D.new()
	black.albedo_color = Color(0.08, 0.08, 0.09)
	black.roughness = 0.6
	var wing := StandardMaterial3D.new()
	wing.albedo_color = Color(0.1, 0.1, 0.12, 0.85)
	wing.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wing.cull_mode = BaseMaterial3D.CULL_DISABLED
	var parts := [
		[Vector3(0, 1.4, 0), Vector3(0.36, 0.42, 1.4), 0.0],          # Rumpf (mager)
		[Vector3(0, 1.85, 0.82), Vector3(0.18, 0.85, 0.2), 0.65],     # Hals, nach vorn gereckt
		[Vector3(0, 2.12, 1.32), Vector3(0.17, 0.2, 0.62), 0.45],     # Kopf (lang, knochig, gesenkt)
		[Vector3(0, 1.62, 0.1), Vector3(0.06, 0.08, 1.3), 0.0],       # Wirbelsäule
		[Vector3(0, 1.15, -0.95), Vector3(0.05, 0.7, 0.05), -0.5],    # Schweif
	]
	for pt in parts:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = pt[1]
		mi.mesh = bm
		mi.material_override = black
		mi.position = pt[0]
		mi.rotation.x = pt[2]
		thestral.add_child(mi)
	for lx in [-0.18, 0.18]:
		for lz in [-0.6, 0.6]:
			var leg := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.05; cm.bottom_radius = 0.035; cm.height = 1.2
			leg.mesh = cm
			leg.material_override = black
			leg.position = Vector3(lx, 0.6, lz)
			thestral.add_child(leg)
	for side in [-1.0, 1.0]:
		var w := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.7, 0.02, 0.95)
		w.mesh = bm
		w.material_override = wing
		w.position = Vector3(side * 0.72, 2.12, -0.05)
		w.rotation.z = side * 0.95
		w.rotation.y = side * 0.25
		thestral.add_child(w)
	for side in [-0.08, 0.08]:
		var e := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.04; sm.height = 0.08
		e.mesh = sm
		var em := StandardMaterial3D.new()
		em.albedo_color = Color(0.9, 0.95, 1.0)
		em.emission_enabled = true
		em.emission = Color(0.8, 0.9, 1.0)
		em.emission_energy_multiplier = 2.0
		e.material_override = em
		e.position = Vector3(side, 2.12, 1.45)
		thestral.add_child(e)
	thestral.visible = false
	fr._add({ "pos": p + Vector3(0, 0, -1.6), "r": 1.8, "who": "cat", "hold": 1.6, "label": "Das unsichtbare Ding anschnurren",
		"on_done": func():
			g.day_done["thestral"] = 1
			g.add_item("thestralhaar", 1)
			g.audio.play("pickup", -4.0, 0.6)
			g.ui.show_card("Mrs. Norris", "Ein Thestral", "Ein knochiges, geflügeltes Pferd. Filch sieht: nichts. Mrs. Norris sieht: einen neuen Freund.\nEin Schweifhaar bleibt an ihr hängen. Am Bootshaus zahlt man gut dafür.", 4.0) })

func _thestral_tick() -> void:
	if thestral == null or not is_instance_valid(thestral):
		return
	var want: bool = g.active == g.cat and g.dark_level
	if want != thestral.visible:
		thestral.visible = want
		if want and not g.ruf.wege.get("thestral_seen", false):
			g.ruf.wege["thestral_seen"] = true
			g.ui.toast("Mrs. Norris starrt auf etwas Großes. Filch sieht da … nichts.", 3.0)

func _process(dt: float) -> void:
	if g == null or g.state != "play":
		return
	for c in couples:
		_couple_tick(c, dt)
	if not snow.is_empty():
		_snow_tick(dt)
	_thestral_tick()
