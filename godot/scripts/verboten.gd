# Der verbotene Korridor im 3. Stock: Fluffy schläft auf einer Falltür, eine Harfe hält ihn ruhig.
# Schlaf-Balken: Lärm (Rennen, Gehen, Schrubben, Springen) weckt ihn, Schleichen kaum. Die Harfe wieder aufziehen
# beruhigt ihn. Wacht er auf: Köpfe hoch, Gebell – Filch fliegt aus der Tür.
class_name Verboten
extends Node3D

const Y := Annex.Y0 + 15.0
const TUER := Vector3(28.0, Y, 25.9)            # innen vor der Tür
const AUSSEN := Vector3(28.0, Y, 22.6)
const HUND := Vector3(30.4, Y, 38.6)
const HARFE := Vector3(26.6, Y, 34.6)
const FALLTUER := Vector3(30.4, Y, 35.35)      # direkt vor Fluffys Pfoten
const HARFE_ZEIT := 24.0
const PFUETZEN := [Vector3(28.6, Y, 35.4), Vector3(32.4, Y, 35.2), Vector3(30.2, Y, 32.6), Vector3(33.0, Y, 31.0), Vector3(27.6, Y, 30.6)]

var g
var an: Annex
var koerper: Node3D
var koepfe: Array = []         # { n, kiefer, lider, augen, ruhe:Vector3, wach }
var harfe: Node3D
var saiten: MeshInstance3D
var klappe: Node3D
var schlaf := 1.0
var spielt := 0.0              # Sekunden, die die Harfe noch von selbst spielt
var aktiv := false
var wach := 0.0
var geweckt := Callable()
var schnuppert := 0.0          # Sekunden, die er noch schnüffelt (dann nicht bewegen)
var _schn_in := 9.0
var _schn_kopf := 0
var _schn_ernst := 0.0         # kurze Schonfrist, bis das Stehenbleiben zählt
var blatt: Node3D              # Klappe der Falltür (Angel hinten)
var t := 0.0
var _ton := 0.0
var _schnarch := 1.0

func setup(game, annex: Annex) -> void:
	g = game
	an = annex
	name = "Verboten"
	an.shell("verboten", an.M.slab_dark if an.M.has("slab_dark") else an.M.slab, an.M.stone, an.M.stone_dark)
	an.raumlicht("verboten", Color(0.40, 0.38, 0.46), 0.95, [[Vector3(30.5, 18.4, 30.0), 1.3, 9.0], [Vector3(30.4, 17.6, 34.6), 1.5, 7.0]])
	an.leisten("verboten", an.M.trim, an.M.trim)
	an.door_mesh(Vector3(28.0, 15.0, 25.06), 0.0, 1.6, 2.6, "verboten")
	an.torch(Vector3(25.8, 17.4, 25.3), true, 0.0)
	an.torch(Vector3(35.2, 17.4, 25.3), false, 0.0)
	an.torch(Vector3(25.25, 17.5, 35.2), false, 1.0)
	an.torch(Vector3(35.75, 17.5, 36.4), false, -1.0)
	var mond := SpotLight3D.new()                   # Mondlicht durch das Fenster auf Fluffys Rücken
	add_child(mond)
	mond.position = Vector3(31.4, Y + 4.4, 42.2)
	mond.look_at_from_position(mond.position, HUND + Vector3(-0.6, 0.3, -3.4))
	mond.light_color = Color(0.55, 0.68, 1.0)
	mond.light_energy = 9.0
	mond.spot_range = 14.0
	mond.spot_angle = 40.0
	mond.light_specular = 0.12
	mond.shadow_enabled = true
	for z in [28.6, 33.0, 37.4, 41.0]:
		for x in [25.42, 35.58]:
			an.pr("Kerkerpfeiler", Vector3(x, 15.0, z), 0.0, { "size": Vector3(0.78, 4.35, 0.78) })
		an.solid(25.0, 25.8, z - 0.38, z + 0.38, 15.0, 19.0, null)
		an.solid(35.2, 36.0, z - 0.38, z + 0.38, 15.0, 19.0, null)
	an.pr("Bogenfenster", Vector3(30.5, 16.4, 42.44), PI, { "scale": 0.8, "mat": { "Glas_Tag": HdProps.material("Glas_Nacht"), "Ziegel_Hell": HdProps.material("Stein"), "Gusseisen": HdProps.material("Eisen") } })
	# Falltür (offen – irgendwelche Kinder)
	klappe = Node3D.new()
	add_child(klappe)
	klappe.position = FALLTUER
	_falltuer()
	if int(g.chapter) >= 5:
		_ausgezogen()
	else:
		_fluffy()
	# Harfe
	harfe = Node3D.new()
	add_child(harfe)
	harfe.position = HARFE
	harfe.rotation.y = 0.7
	harfe.add_child(HdProps.make("Harfe", Vector3.ZERO))
	saiten = HdProps.make("Harfe_Saiten", Vector3.ZERO)
	harfe.add_child(saiten)
	an.solid(HARFE.x - 0.4, HARFE.x + 0.4, HARFE.z - 0.4, HARFE.z + 0.4, 15.0, 16.8, null)
	var hl := OmniLight3D.new()
	hl.position = HARFE + Vector3(0, 1.5, 0)
	hl.light_color = Color(1.0, 0.85, 0.5)
	hl.light_energy = 0.9
	hl.omni_range = 3.4
	add_child(hl)

# Zottelfell: die Haut und SCHALEN Haarschichten darüber (next_pass), je Körperteil einmal gebaut
const SCHALEN := 16
static var _fell := {}
static func _zottel(mi: MeshInstance3D, teil: int) -> MeshInstance3D:
	if not _fell.has(teil):
		var letzt: ShaderMaterial = null
		for i in (SCHALEN if teil < 3 else 1):
			var f := ShaderMaterial.new()
			f.shader = load("res://shaders/zottel.gdshader")
			f.set_shader_parameter("teil", teil)
			f.set_shader_parameter("schale", i / float(SCHALEN - 1))
			if letzt:
				letzt.next_pass = f
			else:
				_fell[teil] = f
			letzt = f
	for i in mi.mesh.get_surface_count():
		if mi.mesh.surface_get_material(i) == HdProps.material("Fell_Hund"):
			mi.set_surface_override_material(i, _fell[teil])
	return mi

func _fluffy() -> void:
	koerper = _zottel(HdProps.make("Fluffy_Koerper", HUND, PI), 0)
	add_child(koerper)
	for i in 3:
		var n := Node3D.new()
		add_child(n)
		var x := (i - 1) * 0.80
		var seite := (i - 1) * -1.0
		n.position = HUND + Vector3(-x, 0.90, -0.62)
		var ruhe := Vector3(0.42, PI + seite * -0.42, seite * 0.22)
		n.rotation = ruhe
		n.add_child(_zottel(HdProps.make("Fluffy_Kopf", Vector3.ZERO), 1))
		var kf := Node3D.new()
		n.add_child(kf)
		kf.position = Vector3(0, -0.02, 0.72)
		kf.add_child(_zottel(HdProps.make("Fluffy_Kiefer", Vector3.ZERO), 2))
		var au := HdProps.make("Fluffy_Augen", Vector3.ZERO)
		n.add_child(au)
		var li := _zottel(HdProps.make("Fluffy_Lider", Vector3.ZERO), 3)
		n.add_child(li)
		koepfe.append({ "n": n, "kiefer": kf, "lider": li, "augen": au, "ruhe": ruhe, "pos": n.position, "ph": i * 2.1 })
	an.solid(HUND.x - 1.5, HUND.x + 1.5, HUND.z - 1.9, HUND.z + 3.8, 15.0, 17.0, null)
	an.solid(HUND.x - 1.9, HUND.x + 1.9, HUND.z - 2.6, HUND.z - 1.9, 15.0, 16.0, null)

func _ausgezogen() -> void:                   # ab Jahr 2: Fluffy wohnt woanders, geblieben sind Napf, Knochen und ein Zettel
	for q in [["Stroh_Flach", HUND + Vector3(0, 0, 0.4), 0.3, 1.9], ["Stroh_Flach", HUND + Vector3(0.9, 0, -0.8), 1.8, 1.5], ["Strohhaufen", HUND + Vector3(-1.2, 0, 1.6), 2.2, 1.3], ["Kiste", HUND + Vector3(3.6, 0, 1.6), 0.3, 1.0]]:
		add_child(HdProps.make(q[0], q[1], q[2], { "scale": q[3] }))
	an.sign_text("Fluffy macht jetzt Urlaub im Wald.\nNicht füttern.  R. Hagrid", Vector3(28.0, 17.0, 42.36), PI, 24)

# Schacht mit Holzrahmen im Boden; die Klappe steht offen an der Angel
func _falltuer() -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/secret_hole.gdshader")
	var q := QuadMesh.new()
	q.size = Vector2(1.0, 0.95)
	for e in [["size", q.size], ["bogen", 0.0], ["zacken", 0.0], ["tiefe", 6.0], ["leiter", 0.0], ["open_k", 1.0], ["stein", HdMat.tex(HdMat.TEX_STEIN, "diff")]]:
		m.set_shader_parameter(e[0], e[1])
	var loch := MeshInstance3D.new()
	loch.mesh = q
	loch.rotation.x = -PI / 2
	loch.material_override = m
	loch.position = Vector3(0, 0.012, 0)
	loch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	klappe.add_child(loch)
	for e in [[Vector3(0, 0.03, 0.52), Vector3(1.24, 0.06, 0.12)], [Vector3(0, 0.03, -0.52), Vector3(1.24, 0.06, 0.12)], [Vector3(0.56, 0.03, 0), Vector3(0.12, 0.06, 0.94)], [Vector3(-0.56, 0.03, 0), Vector3(0.12, 0.06, 0.94)]]:
		var b := MeshInstance3D.new()
		b.mesh = HdMat.box(e[1], 0.01)
		b.material_override = HdProps.material("Holz_Dunkel")
		b.position = e[0]
		klappe.add_child(b)
	blatt = Node3D.new()
	klappe.add_child(blatt)
	blatt.position = Vector3(-0.5, 0.05, 0)          # Angel an der Seite
	blatt.add_child(HdProps.make("Falltuer", Vector3(0.0, 0.0, 0.0), PI / 2))
	blatt.rotation.z = 0.0 if int(g.chapter) >= 5 else 1.95

func klappe_zu() -> void:
	var tw := blatt.create_tween()
	tw.tween_property(blatt, "rotation:z", 0.0, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func(): g.audio.play("clank", -4.0, 0.55))

func start(weck: Callable) -> void:
	schlaf = 1.0
	spielt = HARFE_ZEIT
	wach = 0.0
	aktiv = true
	geweckt = weck
	schnuppert = 0.0
	_schn_in = 9.0

func zupfen() -> void:
	spielt = HARFE_ZEIT
	schlaf = minf(1.0, schlaf + 0.45)
	_ton = 0.0

func laerm(v: float) -> void:
	if aktiv:
		schlaf -= v

func _process(dt: float) -> void:
	t += dt
	if g == null or not is_instance_valid(koerper):
		return
	var nah: bool = g.filch.global_position.distance_to(HUND) < 24.0 and g.filch.global_position.y > Y - 2.0
	# draußen vor der Tür kann man ihn nicht wecken, und die Harfe wartet
	var drin: bool = an.zone_of(g.filch.global_position) == "verboten" and g.state == "play" and not g.control_lock and not g.ui.dialog_active
	if not nah:
		return
	if spielt > 0.0 and (drin or not aktiv):
		spielt -= dt
		saiten.scale.x = 1.0 + 0.004 * sin(t * 60.0)
		_ton -= dt
		if _ton <= 0.0 and nah:
			_ton = 0.42
			var melodie := [0, 4, 7, 12, 9, 7, 4, 2, 0, 5, 9, 12, 11, 7, 5, 2]
			var k: int = melodie[int(t / 0.42) % melodie.size()]
			g.audio.play("harfe", -9.0, pow(2.0, (k - 5) / 12.0))
	if aktiv and drin and wach <= 0.0:
		var f: Actor = g.filch
		var tempo := Vector2(f.velocity.x, f.velocity.z).length()
		var abstand := f.global_position.distance_to(HUND)
		var nahe := clampf(1.5 - abstand / 12.0, 0.25, 1.4)
		var l := 0.0
		if tempo > 3.2:
			l = 0.30
		elif tempo > 1.6:
			l = 0.085
		elif tempo > 0.3:
			l = 0.024
		if not f.is_on_floor():
			l += 0.12
		if spielt <= 0.0:
			l = l * 1.6 + 0.032
		else:
			l -= 0.016
		# Schnüffeln: Kopf hoch, kurze Schonfrist, dann zählt jeder Schritt
		if schnuppert > 0.0:
			schnuppert -= dt
			_schn_ernst -= dt
			if _schn_ernst <= 0.0 and tempo > 0.25:
				l += 0.34
			if schnuppert <= 0.0:
				_schn_in = randf_range(9.0, 14.0)
		else:
			_schn_in -= dt
			if _schn_in <= 0.0:
				if abstand < 9.0:
					schnuppert = 3.4
					_schn_ernst = 0.9
					_schn_kopf = randi() % koepfe.size()
					g.audio.play("schnarchen", -4.0, 1.9)
					g.bubble(koepfe[_schn_kopf].n, "*schnüff* … *schnüff*", 3.0, 0.9)
				else:
					_schn_in = 2.0
		schlaf = clampf(schlaf - l * nahe * dt if l > 0.0 else schlaf - l * dt, 0.0, 1.0)
		if schlaf <= 0.0:
			wach = 0.01
			_aufwachen()
	_schnarch -= dt
	if _schnarch <= 0.0 and wach <= 0.0 and nah:
		_schnarch = randf_range(3.0, 4.6)
		g.audio.play("schnarchen", -9.0 - g.filch.global_position.distance_to(HUND) * 0.5, randf_range(0.75, 0.95))
	# Atmen, Schnarchen, Unruhe
	var unruhe := 1.0 - schlaf
	var atem := sin(t * (1.25 + unruhe * 1.6))
	koerper.scale = Vector3(1.0 + 0.010 * atem, 1.0 + 0.018 * atem, 1.0)
	if wach > 0.0:
		wach = minf(1.0, wach + dt * 1.8)
	for k in koepfe:
		var n: Node3D = k.n
		var w: float = smoothstep(0.0, 1.0, wach)
		var ziel: Vector3 = k.ruhe
		var mitte: bool = absf(k.pos.x - HUND.x) < 0.2
		n.position = k.pos + Vector3((0.0 if mitte else signf(k.pos.x - HUND.x)) * 0.40 * w, 0.012 * sin(t * 1.25 + k.ph) + (0.62 + 0.22 * sin(k.ph * 1.3) + 0.06 * sin(t * 7.0 + k.ph)) * w, -0.15 * w)
		var zuck: float = unruhe * 0.09 * sin(t * 3.0 + k.ph) * smoothstep(0.35, 0.9, sin(t * 0.8 + k.ph))
		if mitte:                                  # der mittlere Kopf ragt über die beiden anderen
			n.position.y += 0.26 * w
		if w > 0.0:
			var opfer: Node3D = g.cat if k.ph > 4.0 and g.cat.global_position.distance_to(HUND) < 16.0 else g.filch
			var d: Vector3 = opfer.global_position + Vector3.UP * 1.0 - n.global_position
			var blick := Vector3(-atan2(d.y, Vector2(d.x, d.z).length()) * 0.8, atan2(d.x, d.z) + 0.18 * sin(t * 2.3 + k.ph), 0.28 * sin(t * 1.7 + k.ph * 2.0))
			blick.y = ziel.y + clampf(wrapf(blick.y - ziel.y, -PI, PI), -0.30 if mitte else -0.48, 0.30 if mitte else 0.48)     # nicht durch den Nachbarkopf drehen
			ziel = ziel.lerp(blick, w)
		var sch: float = k.get("sch", 0.0)
		sch = move_toward(sch, 1.0 if schnuppert > 0.0 and koepfe[_schn_kopf] == k else 0.0, dt * 2.2)
		k["sch"] = sch
		var ss := smoothstep(0.0, 1.0, sch)
		n.position.y += 0.30 * ss
		zuck += ss * 0.05 * sin(t * 22.0)
		ziel.x -= 0.34 * ss
		ziel.y += 0.25 * ss * sin(t * 1.9)
		n.rotation = ziel + Vector3(zuck, zuck * 0.6, 0.0)
		var maul: float = 0.04 + 0.03 * maxf(0.0, sin(t * 1.25 + k.ph)) + w * (0.35 + 0.35 * absf(sin(t * 9.0 + k.ph)))
		(k.kiefer as Node3D).rotation.x = maul
		(k.lider as Node3D).visible = w < 0.4 and not (unruhe > 0.65 and sin(t * 2.0 + k.ph) > 0.3)

func _aufwachen() -> void:
	aktiv = false
	g.cam_shake = 0.9
	for i in 4:
		g.audio.play("bellen", 2.0, 0.75 + i * 0.12)
		await g.wait(0.28)
	if geweckt.is_valid():
		geweckt.call()

func beruhigen() -> void:
	wach = 0.0
	schlaf = 1.0
