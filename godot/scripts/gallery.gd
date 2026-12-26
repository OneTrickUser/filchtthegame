# Figuren-Galerie hinter einer Tür im Korridor: alle Figuren der Figurenliste mit eigenen Leerlauf-Gesten.
class_name Gallery
extends Node3D

const IDLES := ["look", "arms", "wand", "sway", "tap", "hips", "scratch", "look", "wand", "arms"]
const IDLES_ADULT := ["look", "arms", "sway", "tap", "hips", "look", "sway", "arms"]

var g
var castle: Castle
var D: Dictionary
var R: Dictionary
var hinge: Node3D
var door_col: Dictionary
var is_open := false
var it = null
var light: OmniLight3D
var group: Node3D
var jobs: Array = []
var chars: Array = []
var built := false
var requested := false
var tw: Tween

func setup(game) -> void:
	g = game
	castle = g.castle
	D = castle.data.galleryDoor
	R = castle.data.galleryRoom
	group = Node3D.new()
	group.visible = false
	add_child(group)
	# Tür (dreht an der Angel in den Raum)
	hinge = Node3D.new()
	add_child(hinge)
	hinge.position = Vector3(4.5, 0, D.z + D.w / 2.0)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.3, 0.19, 0.11)
	wood.roughness = 0.8
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.16, 0.16, 0.18)
	iron.metallic = 0.7
	iron.roughness = 0.5
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.83, 0.65, 0.25)
	gold.metallic = 0.9
	gold.roughness = 0.35
	_box(hinge, Vector3(0, (D.h - 0.05) / 2.0, -(D.w - 0.08) / 2.0), Vector3(0.12, D.h - 0.05, D.w - 0.08), wood)
	for y in [0.5, 1.4, 2.2]:
		_box(hinge, Vector3(0, y, -(D.w - 0.08) / 2.0), Vector3(0.14, 0.08, D.w - 0.2), iron)
	for sx in [-1.0, 1.0]:
		var k := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.06
		sm.height = 0.12
		k.mesh = sm
		k.material_override = gold
		k.position = Vector3(sx * 0.1, 1.2, -(D.w - 0.3))
		hinge.add_child(k)
	# Kamera-Kollision des Türblatts
	var sb := StaticBody3D.new()
	sb.collision_layer = 4
	sb.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(0.12, D.h, D.w - 0.08)
	cs.shape = sh
	cs.position = Vector3(0, D.h / 2.0, -(D.w - 0.08) / 2.0)
	sb.add_child(cs)
	hinge.add_child(sb)
	door_col = { "minX": 4.0, "maxX": 5.0, "minZ": D.z - D.w / 2.0, "maxZ": D.z + D.w / 2.0, "top": D.h, "bottom": 0.0 }
	castle.add_box_collider(door_col)
	# Licht im Raum
	light = OmniLight3D.new()
	light.light_color = Color(1.0, 0.85, 0.63)
	light.light_energy = 0.0
	light.omni_range = 16.0
	light.shadow_enabled = true
	light.position = Vector3((R.X0 + R.X1) / 2.0 + 1.0, 4.3, (R.Z0 + R.Z1) / 2.0)
	add_child(light)
	var lamp := MeshInstance3D.new()
	var lm := SphereMesh.new()
	lm.radius = 0.22
	lm.height = 0.44
	lamp.mesh = lm
	var le := StandardMaterial3D.new()
	le.emission_enabled = true
	le.emission = Color(1.0, 0.89, 0.66)
	le.emission_energy_multiplier = 3.0
	lamp.material_override = le
	lamp.position = light.position
	group.add_child(lamp)
	_offer()
	_plan()

func _box(parent: Node3D, p: Vector3, s: Vector3, m: Material) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = s
	mi.mesh = bm
	mi.material_override = m
	mi.position = p
	parent.add_child(mi)

func _offer() -> void:
	var toggle := func(): it = null; (close() if is_open else open())
	it = g.add_interact({ "pos": Vector3(4.5, 0, D.z), "r": 1.9, "who": "filch", "label": "Tür schließen" if is_open else "Tür öffnen", "extra": true, "on_done": toggle })

func _swing(to: float) -> void:
	if tw:
		tw.kill()
	tw = create_tween()
	tw.tween_property(hinge, "rotation:y", to, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func open() -> void:
	is_open = true
	g.audio.play("success", -6.0)
	castle.remove_collider(door_col)
	_swing(-1.75)
	_offer()
	_request()

func close() -> void:
	is_open = false
	_swing(0.0)
	_offer()
	await tw.finished
	if not is_open:
		castle.add_collider_again(door_col)

# Figuren: Plätze planen, Modelle im Hintergrund laden
func _plan() -> void:
	var all: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/gallery.json"))
	var rows := [[], [], []]
	var per := ceili(all.size() / 3.0)
	for i in all.size():
		rows[mini(2, i / per)].append(all[i])
	var row_x := [13.9, 15.55, 17.3]
	var row_y := [0.0, 0.35, 0.7]
	for r in 3:
		var total := 0.0
		for c in rows[r]:
			total += 0.55 + 0.75 * maxf(1.0, c.width * c.scale)
		var z: float = (R.Z0 + R.Z1) / 2.0 + total / 2.0
		for i in rows[r].size():
			var c: Dictionary = rows[r][i]
			var w: float = 0.55 + 0.75 * maxf(1.0, c.width * c.scale)
			z -= w / 2.0
			jobs.append({ "c": c, "x": row_x[r] + (i % 2) * 0.12, "y": row_y[r], "z": z, "idx": jobs.size() })
			z -= w / 2.0

func _request() -> void:
	requested = true

# Ein Modell pro Bild laden (früher im Hintergrund-Thread – konnte beim Zurück ins Hauptmenü hängen)
func _build_one() -> void:
	var j: Dictionary = jobs.pop_front()
	if not ResourceLoader.exists("res://models/%s.glb" % j.c.file):
		return
	var fg := Leute.figur("res://models/%s.glb" % j.c.file, "adult" if j.c.adult else "student")
	var m: Node3D = fg[0]
	var holder := Node3D.new()
	group.add_child(holder)
	holder.add_child(m)
	holder.position = Vector3(j.x, j.y, j.z)
	holder.rotation.y = -PI / 2 + (randf() - 0.5) * 0.35
	var rig: Rig = fg[1]
	var L: Array = IDLES_ADULT if j.c.adult else IDLES
	rig.idle_type = L[j.idx % L.size()]
	rig.idle_rate = 0.75 + randf() * 0.5
	chars.append(rig)
	# Namensschild auf kleinem Pult
	var post := MeshInstance3D.new()
	var pb := BoxMesh.new()
	pb.size = Vector3(0.05, 0.4, 0.05)
	post.mesh = pb
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color(0.3, 0.19, 0.11)
	post.material_override = pm
	post.position = Vector3(j.x - 0.6, j.y + 0.2, j.z)
	group.add_child(post)
	# Schild: Platte + Schrift in einem gemeinsamen, nach hinten gekippten Halter
	var sign := Node3D.new()
	sign.position = Vector3(j.x - 0.63, j.y + 0.44, j.z)
	sign.rotation.z = -0.35   # oben leicht nach hinten (Lesepult), nicht zum Betrachter
	group.add_child(sign)
	var plate := MeshInstance3D.new()
	var qb := BoxMesh.new()
	qb.size = Vector3(0.02, 0.26, 0.72)
	plate.mesh = qb
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.85, 0.72, 0.42)
	gm.metallic = 0.6
	gm.roughness = 0.4
	plate.material_override = gm
	sign.add_child(plate)
	var l := Label3D.new()
	l.text = "%s\nab Jahr %d" % [j.c.name, j.c.year]
	l.font = load("res://fonts/Caladea-Bold.ttf")
	l.font_size = 20
	l.pixel_size = 0.003
	l.width = 220.0
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.line_spacing = -4.0
	l.modulate = Color(0.23, 0.14, 0.04)
	l.outline_size = 0
	l.shaded = false
	l.double_sided = false
	l.position = Vector3(-0.016, 0, 0)
	l.rotation = Vector3(0, -PI / 2, 0)
	sign.add_child(l)
	castle.add_box_collider({ "minX": j.x - 0.3, "maxX": j.x + 0.3, "minZ": j.z - 0.3, "maxZ": j.z + 0.3, "top": j.y + 1.8, "bottom": j.y })

func in_room(p: Vector3) -> bool:
	return p.x > R.X0 - 0.2 and p.x < R.X1 and p.z < R.Z0 and p.z > R.Z1

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	var p: Vector3 = g.active.global_position
	var near: bool = p.x > -4 and p.x < R.X1 and absf(p.z - D.z) < 14.0
	var vis: bool = in_room(p) or (hinge.rotation.y < -0.02 and near)
	if near and not requested and p.x > 0.0:
		_request()
	if requested and not jobs.is_empty():
		_build_one()
	group.visible = vis
	light.light_energy = lerpf(light.light_energy, 2.6 if vis else 0.0, minf(1.0, dt * 4.0))
	light.visible = light.light_energy > 0.02
	if vis:
		for r: Rig in chars:
			r.animate(0.0, dt, g.t)
