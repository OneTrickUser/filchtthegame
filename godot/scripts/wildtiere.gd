# Leben auf den Ländereien, immer nur ab und zu: Schmetterlinge über den Blumen (Tag), Fledermäuse (Nacht), ein Hase, der davonhoppelt, ein Fuchs, der vorbeischaut.
class_name Wildtiere
extends Node3D

var g
var gr: Grounds
var wi: Wiese
var falter: Array = []           # { n, ziel, sitzt, t, v }
var fleder: Array = []           # { n, ph, r, h, v }
var falter_t := 6.0              # bis zum nächsten Wechsel an/aus
var fleder_t := 9.0
var fleder_m := Vector3.ZERO
var hase := {}                   # { n, zu, t, ... }
var hase_t := 25.0
var fuchs := {}
var fuchs_t := 70.0
var t := 0.0
static var _mat := {}

func setup(grounds: Grounds, wiese: Wiese) -> void:
	gr = grounds
	g = gr.g
	wi = wiese
	name = "Wildtiere"

static func _tier(nm: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = HdProps.mesh(nm)
	if not _mat.has(nm):
		var m := ShaderMaterial.new()
		if nm in ["Hase", "Fuchs"]:
			var letzt: ShaderMaterial = null
			for i in 11:                                   # Haut und zehn Fellschalen
				var f := ShaderMaterial.new()
				f.shader = load("res://shaders/wildtier.gdshader")
				f.set_shader_parameter("art", 1 if nm == "Fuchs" else 0)
				if nm == "Fuchs":
					f.set_shader_parameter("bein", Vector4(0.33, 0.165, -0.22, 0.0))
					f.set_shader_parameter("hals", Vector3(0.44, 0.24, 0.07))
				f.set_shader_parameter("fell", 0.020 if nm == "Fuchs" else 0.012)
				f.set_shader_parameter("schale", i / 10.0)
				if letzt:
					letzt.next_pass = f
				else:
					m = f
				letzt = f
		else:
			m.shader = load("res://shaders/falter.gdshader")
			m.set_shader_parameter("knick", 1.0 if nm == "Fledermaus" else 0.0)
		_mat[nm] = m
	if nm in ["Hase", "Fuchs"]:
		for i in mi.mesh.get_surface_count():
			if mi.mesh.surface_get_material(i).resource_name.begins_with("Fell") or i == 0:
				mi.set_surface_override_material(i, _mat[nm])
			else:
				mi.set_surface_override_material(i, HdProps.material("Tierauge"))
	else:
		mi.material_override = _mat[nm]
	return mi

func hier() -> bool:
	return g.active != null and absf(g.active.global_position.y - Grounds.Y) < 25.0

func _process(dt: float) -> void:
	if g == null or g.state != "play" or not hier():
		return
	dt = minf(dt, 0.1)
	t += dt
	_falter(dt)
	_fleder(dt)
	_hase(dt)
	_fuchs(dt)

func _boden(x: float, z: float) -> float:
	return gr.gelaende(x, z) + Grounds.Y

# ---------------- Schmetterlinge ----------------
func _blume() -> Vector3:
	var a: Vector3 = g.active.global_position
	var nah: Array = wi.bluehend.filter(func(p): return p.distance_to(a) < 24.0)
	return nah.pick_random() if not nah.is_empty() else Vector3.INF

func _falter(dt: float) -> void:
	falter_t -= dt
	if falter_t <= 0.0:
		if falter.is_empty() and not g.dark_level:
			var b := _blume()
			falter_t = randf_range(45.0, 80.0) if b != Vector3.INF else 5.0
			for i in (randi_range(2, 5) if b != Vector3.INF else 0):
				var n := _tier("Falter_" + "ABC"[randi() % 3])
				add_child(n)
				n.scale = Vector3.ONE * randf_range(1.5, 2.0)
				n.global_position = b + Vector3(randf_range(-2, 2), 1.0 + randf(), randf_range(-2, 2))
				falter.append({ "n": n, "ziel": n.global_position, "sitzt": 0.0, "t": 0.0, "v": Vector3.ZERO, "ph": randf() * 9.0 })
		else:
			for f in falter:
				f.weg = true
			falter_t = randf_range(40.0, 90.0)
	for f in falter.duplicate():
		var n: Node3D = f.n
		f.t -= dt
		if f.sitzt > 0.0 and not f.has("weg"):
			f.sitzt -= dt
			(n as GeometryInstance3D).set_instance_shader_parameter("schlag", 0.75 + 0.6 * sin(t * 1.7 + f.ph))
			if g.active.global_position.distance_to(n.global_position) < 1.6:
				f.sitzt = 0.0
			continue
		if f.t <= 0.0:
			f.t = randf_range(0.5, 1.6)
			var b := _blume()
			var um: Vector3 = b if b != Vector3.INF else n.global_position
			if um.distance_to(n.global_position) > 7.0 and randf() < 0.75:
				um = n.global_position
			f.ziel = um + Vector3(randf_range(-2.4, 2.4), 0, randf_range(-2.4, 2.4))
			f.ziel.y = _boden(f.ziel.x, f.ziel.z) + (randf_range(0.35, 1.7) if not f.has("weg") else 7.0)
			if f.has("weg"):
				f.ziel += Vector3(randf_range(-9, 9), 0, randf_range(-9, 9))
		f.v = f.v.lerp((f.ziel - n.global_position).normalized() * 1.5 + Vector3(sin(t * 5.1 + f.ph), 1.1 * sin(t * 8.3 + f.ph * 2.0), cos(t * 4.4 + f.ph)) * 0.9, 1.0 - exp(-3.0 * dt))
		n.global_position += f.v * dt
		var h := _boden(n.global_position.x, n.global_position.z) + 0.24
		if n.global_position.y < h:
			n.global_position.y = h
			if randf() < 0.3 and not f.has("weg"):
				f.sitzt = randf_range(2.0, 5.0)
		if Vector2(f.v.x, f.v.z).length() > 0.15:
			n.rotation.y = lerp_angle(n.rotation.y, atan2(f.v.x, f.v.z), 1.0 - exp(-6.0 * dt))
		(n as GeometryInstance3D).set_instance_shader_parameter("schlag", 0.35 + 0.95 * sin(t * 34.0 + f.ph))
		if n.global_position.distance_to(g.active.global_position) > 45.0 or (f.has("weg") and n.global_position.y > h + 5.0) or g.dark_level:
			n.queue_free()
			falter.erase(f)

# ---------------- Fledermäuse ----------------
func _fleder(dt: float) -> void:
	fleder_t -= dt
	if fleder_t <= 0.0:
		if fleder.is_empty() and g.dark_level:
			fleder_t = randf_range(18.0, 32.0)
			var a := randf() * TAU
			fleder_m = g.active.global_position + Vector3(cos(a), 0, sin(a)) * 11.0
			for i in randi_range(3, 7):
				var n := _tier("Fledermaus")
				add_child(n)
				n.scale = Vector3.ONE * randf_range(1.1, 1.5)
				n.global_position = fleder_m + Vector3(cos(a) * 34.0 + randf_range(-4, 4), 14.0 + randf() * 4.0, sin(a) * 34.0 + randf_range(-4, 4))
				fleder.append({ "n": n, "ph": randf() * TAU, "r": randf_range(4.0, 9.0), "h": randf_range(3.6, 7.5), "w": randf_range(0.9, 1.5) * (1.0 if randf() < 0.7 else -1.0), "v": Vector3.ZERO })
			g.audio.play("quietsch", -34.0, 2.6)
		else:
			for f in fleder:
				f.weg = Vector3(randf_range(-1, 1), 0.6, randf_range(-1, 1)).normalized() * 60.0
			fleder_t = randf_range(35.0, 80.0)
	fleder_m = fleder_m.lerp(g.active.global_position, 1.0 - exp(-0.12 * dt))
	for f in fleder.duplicate():
		var n: Node3D = f.n
		var a: float = t * f.w + f.ph
		var ziel: Vector3 = fleder_m + Vector3(cos(a) * f.r + 1.8 * sin(t * 2.9 + f.ph * 3.0), f.h + 1.4 * sin(t * 1.9 + f.ph * 5.0), sin(a * 1.3) * f.r + 1.8 * cos(t * 2.3 + f.ph))
		if f.has("weg"):
			ziel = n.global_position + f.weg
		f.v = f.v.lerp((ziel - n.global_position).limit_length(8.5) * 1.1, 1.0 - exp(-3.4 * dt))
		n.global_position += f.v * dt
		n.global_position.y = maxf(n.global_position.y, _boden(n.global_position.x, n.global_position.z) + 2.4)
		var y := atan2(f.v.x, f.v.z)
		var kurve := wrapf(y - n.rotation.y, -PI, PI)
		n.rotation = Vector3(clampf(-f.v.y * 0.07, -0.5, 0.5), lerp_angle(n.rotation.y, y, 1.0 - exp(-7.0 * dt)), lerpf(n.rotation.z, clampf(-kurve * 1.4, -0.9, 0.9), 1.0 - exp(-5.0 * dt)))
		(n as GeometryInstance3D).set_instance_shader_parameter("schlag", 0.15 + 0.85 * sin(t * 23.0 + f.ph * 7.0) * (1.0 if fmod(t * 0.7 + f.ph, 2.0) > 0.35 else 0.12))
		if n.global_position.distance_to(g.active.global_position) > 60.0 or not g.dark_level:
			n.queue_free()
			fleder.erase(f)

# ---------------- Hase ----------------
func _platz(d0: float, d1: float) -> Vector3:                # freie Stelle in dieser Entfernung
	var m: Vector3 = g.active.global_position
	for i in 24:
		var a := randf() * TAU
		var d := randf_range(d0, d1)
		var p := Vector3(m.x + cos(a) * d, 0, m.z + sin(a) * d)
		if _offen(p):
			p.y = _boden(p.x, p.z)
			return p
	return Vector3.INF

func _offen(p: Vector3) -> bool:
	if not wi.frei(p.x, p.z, 0.0):
		return false
	for b in wi.buesche:
		if Vector2(b.x - p.x, b.z - p.z).length() < 1.5:
			return false
	return p.x > -62.0 and p.x < 86.0 and p.z > -32.0 and p.z < 112.0

func _setze(n: MeshInstance3D, was: String, v) -> void:
	n.set_instance_shader_parameter(was, v)

func _hase(dt: float) -> void:
	if hase.is_empty():
		hase_t -= dt
		if hase_t <= 0.0:
			hase_t = 6.0
			var p := _platz(15.0, 26.0)
			if p != Vector3.INF:
				var n := _tier("Hase")
				add_child(n)
				n.global_position = p
				n.rotation.y = randf() * TAU
				hase = { "n": n, "zu": "frisst", "t": randf_range(2, 5), "zeit": randf_range(40.0, 70.0), "ph": 0.0, "ziel": p }
		return
	var n: MeshInstance3D = hase.n
	var a: Vector3 = g.active.global_position
	var d: float = a.distance_to(n.global_position)
	hase.zeit -= dt
	hase.t -= dt
	var angst: float = 3.4 if g.filch.sneaking or g.active != g.filch else (11.0 if g.filch.speed > 3.6 else 7.0)
	if hase.zu != "flieht" and (d < angst or hase.zeit <= 0.0):
		hase.zu = "flieht"
		hase.t = 0.0
		if d < 9.0 and not g.day_done.has("hase") and g.active == g.filch and not g.control_lock:
			g.day_done["hase"] = 1
			g.bubble(g.filch, ["Renn nur. Du hast wenigstens keine Schuhe.", "Ein Hase. Hinterlässt weniger Dreck als ein Erstklässler.", "Hoppeln ist auf dem RASEN verboten!", "Die Ohren hätt ich auch gern. Dann hör ich sie schon in Hogsmeade."].pick_random(), 2.8, 2.25)
	match hase.zu:
		"frisst", "horcht":
			_setze(n, "gang", 0.0)
			_setze(n, "kopf", Vector2(0.85 + 0.10 * sin(t * 9.0), 0.0) if hase.zu == "frisst" else Vector2(-0.35, 0.5 * sin(t * 0.9)))
			if hase.t <= 0.0:
				var w := randf()
				hase.t = randf_range(2.0, 5.0)
				if w < 0.35:
					var q := n.global_position + Vector3(randf_range(-2, 2), 0, randf_range(-2, 2))
					if _offen(q):
						hase.ziel = q
						hase.zu = "hoppelt"
				else:
					hase.zu = "horcht" if w < 0.65 else "frisst"
		"hoppelt":
			if _huepf(n, hase, 1.5, dt):
				hase.zu = "frisst"
				hase.t = randf_range(2, 5)
		"flieht":
			if hase.t <= 0.0:
				hase.t = randf_range(0.45, 0.9)
				var weg := n.global_position - a
				weg.y = 0
				var ri := weg.normalized().rotated(Vector3.UP, randf_range(-0.8, 0.8))
				for i in 8:                                      # Haken schlagen, aber nicht durch Hütten
					if _offen(n.global_position + ri * 5.0):
						break
					ri = ri.rotated(Vector3.UP, 0.6)
				hase.ziel = n.global_position + ri * 9.0
			_huepf(n, hase, 7.5, dt)
			if d > 42.0:
				n.queue_free()
				hase = {}
				hase_t = randf_range(80.0, 190.0)

# ein Stück Weg in Sprüngen; true = angekommen
func _huepf(n: MeshInstance3D, e: Dictionary, v: float, dt: float) -> bool:
	var r: Vector3 = e.ziel - n.global_position
	r.y = 0
	if r.length() < 0.15:
		_setze(n, "gang", 0.0)
		return true
	n.rotation.y = lerp_angle(n.rotation.y, atan2(r.x, r.z), 1.0 - exp(-9.0 * dt))
	e.ph += dt * (9.0 + v * 1.2)
	var s := maxf(0.0, sin(e.ph))                              # vorwärts nur im Sprung
	n.global_position += Vector3(sin(n.rotation.y), 0, cos(n.rotation.y)) * v * dt * (0.35 + 1.0 * s)
	n.global_position.y = _boden(n.global_position.x, n.global_position.z) + s * (0.05 + 0.028 * v)
	n.rotation.x = -0.20 * cos(e.ph) * minf(1.0, v / 4.0)
	_setze(n, "phase", e.ph)
	_setze(n, "hop", 1.0)
	_setze(n, "gang", 0.45 + 0.07 * v)
	_setze(n, "kopf", Vector2.ZERO)
	return false

# ---------------- Fuchs ----------------
func _fuchs(dt: float) -> void:
	if fuchs.is_empty():
		fuchs_t -= dt * (1.6 if g.dark_level else 1.0)
		if fuchs_t <= 0.0:
			fuchs_t = 8.0
			var a: Vector3 = g.active.global_position
			for i in 12:                                         # Gerade quer am Spieler vorbei, 11 bis 17 m entfernt
				var w := randf() * TAU
				var quer := Vector3(cos(w), 0, sin(w))
				var m := a + quer.cross(Vector3.UP) * randf_range(11.0, 17.0)
				var ok := true
				for k in range(-15, 16):
					ok = ok and _offen(m + quer * k * 2.0)
				if ok:
					var n := _tier("Fuchs")
					add_child(n)
					n.global_position = m - quer * 30.0
					n.global_position.y = _boden(n.global_position.x, n.global_position.z)
					n.rotation.y = atan2(quer.x, quer.z)
					fuchs = { "n": n, "ri": quer, "weg": 0.0, "halt": 0.0, "ph": 0.0, "gesehen": false, "v": 2.3 }
					break
		return
	var n: MeshInstance3D = fuchs.n
	var a: Vector3 = g.active.global_position
	var d: float = a.distance_to(n.global_position)
	if fuchs.halt > 0.0:
		fuchs.halt -= dt
		var w := clampf(wrapf(atan2(a.x - n.global_position.x, a.z - n.global_position.z) - n.rotation.y, -PI, PI), -1.35, 1.35)
		fuchs.blick = lerpf(fuchs.get("blick", 0.0), w, 1.0 - exp(-5.0 * dt))
		_setze(n, "gang", 0.0)
		if d < 6.0:
			fuchs.halt = 0.0
	else:
		if d < 7.0:
			fuchs.v = 6.5                                         # zu nah: er rennt
		fuchs.blick = lerpf(fuchs.get("blick", 0.0), 0.0, 1.0 - exp(-5.0 * dt))
		fuchs.weg += fuchs.v * dt
		n.global_position += fuchs.ri * fuchs.v * dt
		n.global_position.y = lerpf(n.global_position.y, _boden(n.global_position.x, n.global_position.z), 1.0 - exp(-14.0 * dt))
		fuchs.ph += dt * fuchs.v * 4.6
		_setze(n, "phase", fuchs.ph)
		_setze(n, "hop", 1.0 if fuchs.v > 5.0 else 0.0)
		_setze(n, "gang", 0.42 if fuchs.v < 5.0 else 0.7)
		if fuchs.weg > 28.0 and not fuchs.gesehen:
			fuchs.gesehen = true
			fuchs.halt = randf_range(2.4, 4.0)
			if not g.day_done.has("fuchs") and g.active == g.filch and not g.control_lock and d < 20.0:
				g.day_done["fuchs"] = 1
				g.bubble(g.filch, ["Der Fuchs. Kommt, guckt, geht wieder. So müssten Schüler sein.", "Wehe, du gehst an meine Mülltonnen. … Na gut. An EINE.", "Rot, frech und nachts unterwegs. Ein Weasley."].pick_random(), 3.0, 2.25)
	_setze(n, "kopf", Vector2(0.0, fuchs.get("blick", 0.0)))
	if fuchs.weg > 60.0 or d > 60.0:
		n.queue_free()
		fuchs = {}
		fuchs_t = randf_range(150.0, 330.0)
