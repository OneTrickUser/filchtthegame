# Mrs. Norris' Mäusejagd (freies Spiel nach dem Kapitel): jeden Tag drei Mäuse im Korridor.
# Anschleichen und draufspringen – oder rennen, bevor sie im Loch sind. Erlegte Mäuse bekommt Filch geschenkt.
# Nach 3 / 8 / 15 Mäusen wird sie dauerhaft besser: Schleichtempo, Sprungkraft, Renntempo.
class_name Jagd
extends Node3D

const STUFEN := [[3, "Samtpfoten", "Mrs. Norris schleicht jetzt deutlich schneller."], [8, "Sprungfeder", "Mrs. Norris springt jetzt höher."], [15, "Blitzstart", "Mrs. Norris rennt jetzt noch schneller."]]
const DANK := ["Für MICH? … Das wäre doch nicht nötig gewesen, meine Süße.", "Frisch. Noch warm. Du weißt, was ich mag.", "Die kommt in die Akte. Als Beweisstück. In Öl.",
	"Schon wieder eine. Andere kriegen Blumen.", "Leg sie … ja, auf den Schuh. Wie immer.", "Brave Katze. BESTE Katze. Hat das jemand gehört?"]

var g
var fr
var maeuse: Array = []        # { n, leib, loch, ort, zust, warte, v, ph, w }
var knoten: Array = []
var maul: Node3D              # die Maus in Mrs. Norris' Maul
var kopf: BoneAttachment3D
var its: Array = []
var heute := 0

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Jagd"
	anwenden()

static func zahl(game) -> int:
	return int(game.ruf.wege.get("maeuse", 0))

func anwenden() -> void:
	var n := zahl(g)
	g.cat.sneak_speed = 2.7 if n >= 3 else 2.0
	g.cat.jump_v = 7.3 if n >= 8 else 6.8
	g.cat.run_speed = 7.2 if n >= 15 else 6.5

func spawn() -> void:
	_weg()
	if int(g.chapter) < 4 or not g.story_done or g.dark_level or g.castle == null or (fr.vf and fr.vf.art == "flut"):
		return
	heute = 3 - int(g.day_done.get("maeuse", 0))
	for i in heute:
		var e := { "n": null, "leib": null, "loch": Vector3.ZERO, "lochn": null, "ort": Vector3.ZERO, "zust": "weg", "warte": 0.0, "v": 0.0, "ph": randf() * TAU, "w": 0.0 }
		var n := Node3D.new()
		add_child(n)
		knoten.append(n)
		e.n = n
		e.leib = HdProps.make("Ratte", Vector3.ZERO, 0.0, { "scale": randf_range(0.62, 0.78) })
		n.add_child(e.leib)
		n.visible = false
		maeuse.append(e)
	if heute > 0:
		its.append(g.add_interact({ "pos": func(): return g.filch.global_position, "r": 1.7, "who": "cat", "extra": true, "immer": true, "label": "Filch die Maus schenken",
			"cond": func(): return is_instance_valid(maul), "on_done": schenken }))

func _weg() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	for n in knoten:
		if is_instance_valid(n):
			n.queue_free()
	knoten.clear()
	maeuse.clear()
	if is_instance_valid(maul):
		maul.queue_free()
	maul = null

func _exit_tree() -> void:
	if is_instance_valid(maul):
		maul.queue_free()
	if is_instance_valid(kopf):
		kopf.queue_free()

func liste() -> Array:
	if maeuse.is_empty() and not is_instance_valid(maul):
		return []
	return [{ "id": "maeuse", "title": "Mäuse im Korridor", "area": "castle", "status": "open", "pay": "für Mrs. Norris: noch %s" % _naechste(),
		"desc": "Nur für Mrs. Norris [Q]: Anschleichen und draufspringen. Wer rennt, muss schneller sein als die Maus. Die Beute dann Filch bringen. Bisher verschenkt: %d." % zahl(g), "spawn": Callable() }]

func _naechste() -> String:
	var n := zahl(g)
	for s in STUFEN:
		if n < s[0]:
			return "%d bis „%s“" % [s[0] - n, s[1]]
	return "mehr Mäuse, mehr Liebe"

# Ein Platz an der Korridorwand: Loch in der Fußleiste, Maus davor
func _platz(e: Dictionary) -> bool:
	var sp := get_world_3d().direct_space_state
	for versuch in 14:
		var z := randf_range(-55.0, -25.0)
		var s := -1.0 if randf() < 0.5 else 1.0
		var von := Vector3(0, 0.14, z)
		var q := PhysicsRayQueryParameters3D.create(von, von + Vector3(5.0 * s, 0, 0), 1)
		var r := sp.intersect_ray(q)
		if r.is_empty() or absf(r.position.x) < 2.9 or absf(r.normal.x) < 0.95:
			continue
		if maeuse.any(func(x): return x != e and x.zust != "weg" and absf(x.loch.z - z) < 5.0):
			continue
		if absf(g.cat.global_position.z - z) < 6.0 or absf(g.filch.global_position.z - z) < 4.0:
			continue
		var ort := Vector3(r.position.x - s * randf_range(1.0, 2.4), 0.0, z + randf_range(-1.6, 1.6))
		ort.y = g.ground_at(ort.x, ort.z, 0.6)
		if absf(ort.y) > 0.12 or not Wege.gerade(sp, ort, Vector3(r.position.x - s * 0.15, 0, z), 0.1):
			continue
		e.loch = Vector3(r.position.x, 0.0, z)
		e.ort = ort
		if is_instance_valid(e.lochn):
			e.lochn.queue_free()
		e.lochn = _loch(e.loch, s)
		e.n.global_position = ort
		e.w = randf() * TAU
		e.zust = "frisst"
		e.warte = randf_range(0.5, 2.0)
		e.n.visible = true
		return true
	return false

func _loch(p: Vector3, s: float) -> Node3D:
	var m := MeshInstance3D.new()
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts: Array = [Vector3(0, 0, -0.055)]
	for i in 11:
		var a := PI * i / 10.0
		pts.append(Vector3(0, 0.055 + sin(a) * 0.06, -cos(a) * 0.055))
	pts.append(Vector3(0, 0, 0.055))
	for i in range(1, pts.size() - 1):
		for k in [0, i, i + 1]:
			im.surface_add_vertex(pts[k])
	im.surface_end()
	m.mesh = im
	m.material_override = HdProps.material("Leere")
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	knoten.append(m)
	m.global_position = p + Vector3(-s * 0.012, 0.0, 0)
	return m

func _process(dt: float) -> void:
	if g == null or g.state != "play" or g.in_cine:
		return
	dt = minf(dt, 0.05)
	_maul_tick()
	if maeuse.is_empty():
		return
	var C: Actor = g.cat
	for e in maeuse.duplicate():
		if e.zust == "weg":
			e.warte -= dt
			if e.warte <= 0.0 and not _platz(e):
				e.warte = 3.0
			continue
		var n: Node3D = e.n
		e.ph += dt
		var dc := Vector2(C.global_position.x - n.global_position.x, C.global_position.z - n.global_position.z).length()
		var hc := absf(C.global_position.y - n.global_position.y)
		if dc < 7.0 and hc < 1.0 and g.active == C and not g.ruf.wege.get("maus_tipp", false):
			g.ruf.wege["maus_tipp"] = true
			g.ui.tip("Eine Maus! [b]Schleichen (C)[/b], nah ran und mit [b]Leertaste[/b] draufspringen. Die Beute dann Filch bringen.", 8.0)
		# erwischt: im Sprung großzügig, im Rennen knapp
		if g.active == C and not is_instance_valid(maul) and hc < 1.2 and dc < (0.62 if not C.is_on_floor() else 0.30):
			_erwischt(e)
			continue
		var ziel_v := 0.0
		if e.zust == "frisst":
			var hoert := (0.9 if C.sneaking else 1.8 + C.speed * 0.55) if hc < 2.0 else 0.0
			var df := Vector2(g.filch.global_position.x - n.global_position.x, g.filch.global_position.z - n.global_position.z).length()
			if dc < hoert or df < (1.2 if g.filch.sneaking else 2.0 + g.filch.speed * 0.4):
				e.zust = "flieht"
				g.audio.play("hupe", -20.0, 3.4)
			else:
				e.warte -= dt
				if e.warte <= 0.0:               # ein paar Trippelschritte
					e.w = atan2(e.ort.x - n.global_position.x, e.ort.z - n.global_position.z) if n.global_position.distance_to(e.ort) > 0.6 else randf() * TAU
					e.warte = randf_range(1.2, 3.4)
				ziel_v = 0.7 if e.warte > 2.4 else 0.0
		else:
			ziel_v = 4.4
			var d: Vector3 = e.loch - n.global_position
			e.w = atan2(d.x, d.z) + sin(e.ph * 16.0) * 0.45 * clampf(Vector2(d.x, d.z).length() - 0.4, 0.0, 1.0)
			if Vector2(d.x, d.z).length() < 0.16:
				e.zust = "weg"
				e.warte = randf_range(9.0, 16.0)
				n.visible = false
				if g.active == C and dc < 3.0:
					g.bubble(C, ["Mrrr …", "*starrt das Loch an*", "Morgen. MORGEN."].pick_random(), 1.8, 0.9)
				continue
		e.v = lerpf(e.v, ziel_v, 1.0 - exp(-10.0 * dt))
		n.rotation.y = lerp_angle(n.rotation.y, e.w, 1.0 - exp(-14.0 * dt))
		n.global_position += Vector3(sin(n.rotation.y), 0, cos(n.rotation.y)) * e.v * dt
		n.global_position.y = lerpf(n.global_position.y, g.ground_at(n.global_position.x, n.global_position.z, 0.6), 0.4)
		var L: Node3D = e.leib
		L.position.y = absf(sin(e.ph * 22.0)) * 0.012 * clampf(e.v, 0.0, 1.0)
		L.rotation.x = (-0.5 - 0.06 * sin(e.ph * 20.0)) if e.zust == "frisst" and e.v < 0.1 and fmod(e.ph, 5.0) < 2.0 else 0.03 * sin(e.ph * 14.0)

func _erwischt(e: Dictionary) -> void:
	maeuse.erase(e)
	e.n.visible = false
	g.day_done["maeuse"] = int(g.day_done.get("maeuse", 0)) + 1
	g.audio.play("pickup", -4.0, 1.9)
	g.audio.play("meow", -8.0, 1.2)
	maul = HdProps.make("Ratte", Vector3.ZERO, 0.0, { "scale": 0.66 })
	g.add_child(maul)
	if not is_instance_valid(kopf):
		var sk: Skeleton3D = g.cat.model.find_child("Skeleton3D", true, false)
		if sk:
			kopf = BoneAttachment3D.new()
			kopf.bone_name = "head"
			sk.add_child(kopf)
	_maul_tick()
	g.ui.toast("[b]Erwischt![/b] Bring sie Filch.", 2.2)

func _maul_tick() -> void:
	if not is_instance_valid(maul):
		return
	var y: float = g.cat.model.global_rotation.y
	var vor := Vector3(sin(y), 0, cos(y))
	var p: Vector3 = kopf.global_position if is_instance_valid(kopf) else g.cat.global_position + vor * 0.17 + Vector3(0, 0.33, 0)
	maul.visible = g.cat.is_visible_in_tree()
	maul.rotation = Vector3(0, y + PI / 2, 0.12)
	maul.global_position = p + vor * 0.035 + Vector3(0, -0.07, 0) - Vector3(sin(y + PI / 2), 0, cos(y + PI / 2)) * 0.01
	# folgt sie Filch, legt sie die Maus von selbst ab
	if g.active == g.filch and not g.control_lock and not g.ui.dialog_active and g.filch.speed < 0.3 and (g.cat.global_position - g.filch.global_position).length() < 1.9:
		schenken()

func schenken() -> void:
	if not is_instance_valid(maul):
		return
	var m := maul
	maul = null
	var y: float = g.filch.model.global_rotation.y
	var p: Vector3 = g.filch.global_position + Vector3(sin(y), 0, cos(y)) * 0.42
	p.y = g.ground_at(p.x, p.z, p.y + 0.6)
	var tw := m.create_tween()
	tw.tween_property(m, "global_position", p + Vector3(0, 0.03, 0), 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(m, "rotation:z", 1.5, 0.4)
	tw.tween_interval(9.0)
	tw.tween_callback(m.queue_free)
	var n := zahl(g) + 1
	g.ruf.wege["maeuse"] = n
	g.erfolge.zaehl("maeuse")
	Zeugnis.plus(g, "maus")
	g.audio.play("schnurren", -5.0)
	g.hp = minf(100.0, g.hp + 10.0)
	g.ui.set_hp(g.hp)
	g.bubble(g.filch, DANK[(n - 1) % DANK.size()], 3.2, 2.25)
	anwenden()
	for s in STUFEN:
		if n == s[0]:
			g.audio.play("success", -4.0)
			g.ui.toast("[b]%s![/b]\n[font_size=18]%s[/font_size]" % [s[1], s[2]], 4.5)
			return
	g.ui.toast("Maus Nr. %d · %s" % [n, _naechste()], 2.4)
