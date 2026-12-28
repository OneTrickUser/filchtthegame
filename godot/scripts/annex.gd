# Räume für Kapitel 2, tief unter dem Schloss gebaut (y = Y0) und über Türen erreichbar:
# Filchs Büro, der Kerker, das Treppenhaus mit beweglicher Treppe und der 1. Stock mit dem Mädchenklo.
# Kollision läuft über die Kollider des Schlosses (Boden, Sicht, Wegsuche funktionieren dadurch auch hier).
class_name Annex
extends Node3D

const Y0 := -40.0
# Räume: Rechteck (x0, z0, Breite, Tiefe), Höhe, Titel für die Karte
const ROOMS := {
	"buero": { "r": Rect2(-4, -67, 8, 8), "h": 3.2, "title": "Büro des Hausmeisters" },
	"kerker": { "r": Rect2(-26, -14, 10, 38), "h": 4.8, "title": "Die Kerker" },
	"treppen": { "r": Rect2(8, -10, 30, 34), "h": 32.0, "title": "Großes Treppenhaus" },
	"stock1": { "r": Rect2(8, -25, 22, 13), "h": 4.2, "title": "Erster Stock · Mädchentoilette" },
	"schulleiter": { "r": Rect2(44, -11, 11, 11), "h": 5.5, "title": "Büro des Schulleiters" },
	"bibliothek": { "r": Rect2(-8, -12, 15.6, 16), "h": 6.0, "y": 10.0, "title": "Bibliothek" },
	"duell": { "r": Rect2(44, 9, 6, 14), "h": 3.6, "y": 5.0, "title": "Besenkammer · Duellierclub für Squibs" },
	"schlafsaal": { "r": Rect2(12, 25, 12, 9), "h": 3.6, "y": 15.0, "title": "Schlafsaal der Erstklässler" },
	"wuensche": { "r": Rect2(-49, 30, 18, 28), "h": 13.0, "title": "Der Raum der Wünsche" },
	"kueche": { "r": Rect2(-49, -12, 17, 22), "h": 5.7, "title": "Die Schlossküche" },
	"fall1": { "r": Rect2(436, -6, 11, 12), "h": 13.0, "title": "Unter der Falltür · Teufelsschlinge" },
	"fall2": { "r": Rect2(450, -9, 15, 18), "h": 9.5, "title": "Unter der Falltür · Fliegende Schlüssel" },
	"fall3": { "r": Rect2(468, -10, 18, 20), "h": 8.0, "title": "Unter der Falltür · Das Schachbrett" },
	"fall4": { "r": Rect2(489, -7, 13, 14), "h": 5.5, "title": "Unter der Falltür · Der andere Troll" },
	"fall5": { "r": Rect2(505, -4.5, 9, 9), "h": 4.6, "title": "Unter der Falltür · Sieben Flaschen" },
	"fall6": { "r": Rect2(517, -10, 20, 20), "h": 9.0, "title": "Unter der Falltür · Spiegelsaal" },
	"schach": { "r": Rect2(-78, -12, 22, 24), "h": 9.0, "title": "Unter der Falltür · Riesenschach" },
	"gericht": { "r": Rect2(-82, -52, 20, 20), "h": 9.0, "title": "Zaubereiministerium · Gerichtssaal Zehn" },
	"rosa": { "r": Rect2(-96, -50, 8, 7), "h": 3.4, "title": "Büro der Großinquisitorin" },
	"klasse": { "r": Rect2(102, -20, 12, 10), "h": 4.6, "title": "Klassenzimmer der Erstklässler" },
	"kammer": { "r": Rect2(150, -20, 5.2, 4.2), "h": 2.9, "title": "Eine Besenkammer. Sonst nichts." },
	"museum": { "r": Rect2(120, -30, 26, 18), "h": 4.2, "title": "Museum für Reinigung und Hygiene, Luton" },
	"theater": { "r": Rect2(80, -20, 20, 25), "h": 9.0, "title": "Hinter der Bühne" },
	"gang": { "r": Rect2(62, -60, 7, 41), "h": 4.6, "title": "Der Kreuzgang der Gründer" },
	"speise": { "r": Rect2(62, -12, 9, 14), "h": 4.2, "title": "Das kleine Speisezimmer" },
	"haus_g": { "r": Rect2(170, -20, 13, 11), "h": 4.6, "title": "Gemeinschaftsraum · Gryffindor" },
	"haus_r": { "r": Rect2(195, -20, 13, 11), "h": 5.4, "title": "Gemeinschaftsraum · Ravenclaw" },
	"haus_h": { "r": Rect2(220, -20, 13, 11), "h": 3.5, "title": "Gemeinschaftsraum · Hufflepuff" },
	"haus_s": { "r": Rect2(245, -20, 13, 11), "h": 4.2, "title": "Gemeinschaftsraum · Slytherin" },
	"klassen": { "r": Rect2(275, -30, 32, 46), "h": 5.2, "title": "Die Klassenzimmer" },
	"pokale": { "r": Rect2(319, -20, 12, 9), "h": 4.6, "title": "Das Pokalzimmer" },
	"leer": { "r": Rect2(338, -20, 11, 12), "h": 4.8, "title": "Ein unbenutztes Klassenzimmer" },
	"kranken": { "r": Rect2(360, -20, 11, 20), "h": 5.6, "title": "Der Krankenflügel" },
	"eulerei": { "r": Rect2(385, -20, 12, 12), "h": 11.0, "title": "Die Eulerei" },
	"glas": { "r": Rect2(410, -19, 16, 10), "h": 9.0, "title": "Gewächshaus drei" },
	"uhr": { "r": Rect2(545, -7, 14, 14), "h": 26.0, "title": "Der Uhrenturm" },
	"verboten": { "r": Rect2(25, 25, 11, 17.5), "h": 4.6, "y": 15.0, "title": "Der verbotene Korridor" },
}

var g
var castle: Castle
var st: Station
var M := {}
var klassentueren := {}      # Name -> Tür im Klassenflur (siehe Klassen)
var klassenruestung: Array = []
var pokale: Array = []
var zone := ""
var doors: Array = []
var ramps: Array = []     # bewegliche Treppen: { body, yaws, i, t, period, turning, gate, gate_vis, L, rise, swing }
var ramps_frozen := false  # Test: Treppen bleiben stehen
var shelf_items: Array = []
var kerker_exit_door: Node3D
var treppen_kerker_door: Node3D   # dieselbe Tür von der Treppenhaus-Seite
var letter: Node3D
var labels: Array = []     # [Text, Position(x,z), Größe, Drehung, Raum]
var headmaster: Npc        # Dumbledore an seinem Schreibtisch
var hm_talks := 0
var hm_orb: Node3D
var hm_bird: Node3D
var has_library := false
var lib_lamp: Node3D

func build(game) -> void:
	g = game
	castle = g.castle
	name = "Annex"
	st = Station.new()
	st.root = self
	M.stone = st.hd("stone", Color(0.37, 0.33, 0.28), {"grime": 0.0})
	M.stone_dark = st.hd("block", Color(0.25, 0.23, 0.2), {"grime": 0.0})
	M.slab = st.hd("flag", Color(0.33, 0.3, 0.26))
	M.slab_dark = st.hd("flag", Color(0.22, 0.2, 0.18))
	M.wood = st.hd("wood", Color(0.31, 0.19, 0.11))
	M.wood_dark = st.hd("wood_dark", Color(0.21, 0.14, 0.09))
	M.tile = st.hd("tile", Color(0.62, 0.64, 0.6))
	M.iron = st.col_mat(Color(0.18, 0.18, 0.2), 0.4, 0.8)
	M.brass = st.col_mat(Color(0.8, 0.62, 0.3), 0.35, 0.85)
	M.paper = st.col_mat(Color(0.93, 0.88, 0.75), 0.8)
	M.porcelain = st.col_mat(Color(0.92, 0.93, 0.95), 0.25)
	M.water = st.col_mat(Color(0.3, 0.45, 0.55), 0.05, 0.2)
	M.water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	M.water.albedo_color.a = 0.55
	M.trim = st.hd("trim", Color(0.42, 0.38, 0.32))
	M.tritt = st.hd("flag", Color(0.4, 0.36, 0.3))
	M.trim_dark = st.hd("trim", Color(0.28, 0.26, 0.23))
	_build_office()
	_build_kerker()
	_build_stairs()
	_build_stock1()
	_build_head_office()

# ---------------- Bauhelfer (Koordinaten: x/z wie im Schloss, y relativ zum Raumboden) ----------------
func solid(x0: float, x1: float, z0: float, z1: float, b: float, t: float, mat: Material) -> Dictionary:
	var c := { "minX": x0, "maxX": x1, "minZ": z0, "maxZ": z1, "top": Y0 + t, "bottom": Y0 + b }
	castle.add_box_collider(c, true, 5)
	if mat:
		deco(Vector3((x0 + x1) / 2.0, (b + t) / 2.0, (z0 + z1) / 2.0), Vector3(x1 - x0, t - b, z1 - z0), mat)
	return c

func deco(c: Vector3, size: Vector3, mat: Material, parent: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = HdMat.box(size)
	mi.material_override = mat
	(parent if parent else self).add_child(mi)
	mi.position = c + (Vector3(0, Y0, 0) if parent == null else Vector3.ZERO)
	return mi

func cyl(c: Vector3, r: float, h: float, mat: Material, parent: Node3D = null, r2 := -1.0, seg := 12) -> MeshInstance3D:
	var mi := st.cyl(c + (Vector3(0, Y0, 0) if parent == null else Vector3.ZERO), r, h, mat, "y", parent, r2, seg)
	return mi

func shell(room: String, floor_m: Material, wall_m: Material, ceil_m: Material) -> void:
	var R: Rect2 = ROOMS[room].r
	var h: float = ROOMS[room].h
	var b: float = ROOMS[room].get("y", 0.0)
	var x0 := R.position.x
	var x1 := R.end.x
	var z0 := R.position.y
	var z1 := R.end.y
	solid(x0 - 0.4, x1 + 0.4, z0 - 0.4, z1 + 0.4, b - 0.5, b, floor_m)
	solid(x0 - 0.4, x0, z0, z1, b, b + h, wall_m)
	solid(x1, x1 + 0.4, z0, z1, b, b + h, wall_m)
	if room == "kerker":         # Südwand mit herausnehmbarem Stück: hier bricht später der Troll durch
		solid(x0 - 0.4, x1 + 0.4, z0 - 0.4, z0, b, b + h, null)
		deco(Vector3((x0 - 0.4 + BRUCH_X - BRUCH_B) / 2.0, h / 2.0, z0 - 0.2), Vector3(BRUCH_X - BRUCH_B - x0 + 0.4, h, 0.4), wall_m)
		deco(Vector3((x1 + 0.4 + BRUCH_X + BRUCH_B) / 2.0, h / 2.0, z0 - 0.2), Vector3(x1 + 0.4 - BRUCH_X - BRUCH_B, h, 0.4), wall_m)
		deco(Vector3(BRUCH_X, (h + BRUCH_H) / 2.0, z0 - 0.2), Vector3(BRUCH_B * 2.0, h - BRUCH_H, 0.4), wall_m)
		bruch_stueck = deco(Vector3(BRUCH_X, BRUCH_H / 2.0, z0 - 0.2), Vector3(BRUCH_B * 2.0, BRUCH_H, 0.4), wall_m)
	else:
		solid(x0 - 0.4, x1 + 0.4, z0 - 0.4, z0, b, b + h, wall_m)
	solid(x0 - 0.4, x1 + 0.4, z1, z1 + 0.4, b, b + h, wall_m)
	solid(x0 - 0.4, x1 + 0.4, z0 - 0.4, z1 + 0.4, b + h, b + h + 0.4, ceil_m)

# ---------------- Mauerdurchbruch (Troll) ----------------
const BRUCH_X := -21.0
const BRUCH_B := 1.75        # halbe Breite
const BRUCH_H := 4.0
var bruch_stueck: MeshInstance3D
var obstbild: Node3D          # Gemälde neben der Kerkertür, dahinter liegt die Küche

# Brocken aus der Wand schlagen: Tür samt Rahmen weg, gezackter Rand aus Bruchsteinen, Schutt am Boden.
# mitte = Boden unter der Tür, raus = Richtung, in die die Steine fliegen
func mauerbruch(door: Node3D, mitte: Vector3, raus: Vector3, animate: bool, mat: Material) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var quer := raus.cross(Vector3.UP).normalized()
	for ch in door.get_children():
		if ch is Node3D and ch != door.get_meta("leaf"):
			ch.visible = false
	var brocken := func(sz: Vector3) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		mi.mesh = _bruchstein(sz, rng)
		mi.material_override = mat
		add_child(mi)
		return mi
	# Rand: verzahnte Steine ragen unregelmäßig in die Öffnung
	var y := 0.0
	while y < BRUCH_H - 0.1:
		var hh := rng.randf_range(0.26, 0.42)
		for sd in [-1.0, 1.0]:
			var w := rng.randf_range(0.18, 0.62) + 0.25 * smoothstep(2.6, 3.9, y)
			var mi: MeshInstance3D = brocken.call(Vector3(w + 0.16, hh, 0.46))
			mi.global_position = mitte + quer * sd * (BRUCH_B - w / 2.0 + 0.08) + Vector3.UP * (y + hh / 2.0) - raus * 0.2
			mi.rotation.y = atan2(raus.x, raus.z)
		y += hh * 0.98
	var x := -BRUCH_B
	while x < BRUCH_B:
		var ww := rng.randf_range(0.3, 0.55)
		var hh := rng.randf_range(0.15, 0.6) + 0.35 * pow(absf(x) / BRUCH_B, 2.0)
		var mi: MeshInstance3D = brocken.call(Vector3(ww, hh + 0.1, 0.46))
		mi.global_position = mitte + quer * (x + ww / 2.0) + Vector3.UP * (BRUCH_H - hh / 2.0 + 0.05) - raus * 0.2
		mi.rotation.y = atan2(raus.x, raus.z)
		x += ww * 0.97
	# Schutt
	for i in 46:
		var gross := i < 14
		var sz := Vector3(rng.randf_range(0.3, 0.6), rng.randf_range(0.2, 0.38), rng.randf_range(0.25, 0.42)) if gross else Vector3.ONE * rng.randf_range(0.07, 0.2)
		var mi: MeshInstance3D = brocken.call(sz)
		var a := mitte + quer * rng.randf_range(-1.4, 1.4) + Vector3.UP * rng.randf_range(0.3, 3.6)
		var weit := rng.randf_range(0.1, 2.9 if gross else 3.6)
		var seite := signf((a - mitte).dot(quer)) * rng.randf_range(0.0, 0.7)
		var e := mitte + quer * ((a - mitte).dot(quer) + seite) + raus * weit + Vector3.UP * sz.y * 0.42
		# Durchgang in der Mitte bleibt halbwegs frei
		if gross and absf((e - mitte).dot(quer)) < 0.8:
			e += quer * signf((e - mitte).dot(quer) + 0.01) * 0.9
		var r1 := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.25, 0.25))
		if not animate:
			mi.global_position = e
			mi.basis = r1
			continue
		var ax := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized()
		var dreh := rng.randf_range(2.0, 7.0)
		var hoch := rng.randf_range(0.2, 0.9)
		var flug := func(k: float):
			mi.global_position = Vector3(lerpf(a.x, e.x, k), 0.0, lerpf(a.z, e.z, k)) + Vector3.UP * (lerpf(a.y, e.y, k * k) + sin(k * PI) * hoch)
			mi.basis = Basis(ax, dreh * (1.0 - k)) * r1
		flug.call(0.0)
		var tw := mi.create_tween()
		tw.tween_method(flug, 0.0, 1.0, rng.randf_range(0.5, 0.95))
	if animate:
		_bruchstaub(mitte + Vector3.UP * 1.4, raus)

# unregelmäßiger Bruchstein: Quader mit verschobenen Ecken, flach schattiert
static func _bruchstein(sz: Vector3, rng: RandomNumberGenerator) -> ArrayMesh:
	var P: Array = []
	for i in 27:
		var u := Vector3(i % 3 - 1, (i / 3) % 3 - 1, i / 9 - 1)
		var rund := lerpf(1.0, 0.86, clampf(u.length() - 1.0, 0.0, 1.0))
		P.append(Vector3(u.x * sz.x, u.y * sz.y, u.z * sz.z) * 0.5 * rund + Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * minf(sz.x, minf(sz.y, sz.z)) * 0.09)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	for ax in 3:
		for sd in [0, 2]:
			for a in 2:
				for b in 2:
					var q := []
					for c in [[a, b], [a + 1, b], [a + 1, b + 1], [a, b + 1]]:
						var ix := [0, 0, 0]
						ix[ax] = sd
						ix[(ax + 1) % 3] = c[0]
						ix[(ax + 2) % 3] = c[1]
						q.append(P[ix[0] + ix[1] * 3 + ix[2] * 9])
					for k in ([0, 2, 1, 0, 3, 2] if sd == 2 else [0, 1, 2, 0, 2, 3]):
						tool.add_vertex(q[k])
	tool.generate_normals()
	return tool.commit()

func _bruchstaub(p: Vector3, raus: Vector3) -> void:
	var s := GPUParticles3D.new()
	add_child(s)
	s.global_position = p
	s.amount = 60
	s.lifetime = 2.6
	s.explosiveness = 0.85
	s.one_shot = true
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(1.4, 1.4, 0.3)
	pm.direction = raus + Vector3.UP * 0.2
	pm.spread = 40.0
	pm.initial_velocity_min = 0.5
	pm.initial_velocity_max = 2.6
	pm.damping_min = 0.8
	pm.damping_max = 1.6
	pm.gravity = Vector3(0, -0.25, 0)
	pm.scale_min = 0.8
	pm.scale_max = 2.4
	s.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.9, 0.9)
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.albedo_color = Color(0.55, 0.5, 0.43, 0.3)
	m.albedo_texture = Station.puff_tex()
	m.proximity_fade_enabled = true
	m.proximity_fade_distance = 0.5
	q.material = m
	s.draw_pass_1 = q
	s.emitting = true
	get_tree().create_timer(4.0).timeout.connect(s.queue_free)

# Kerker-Südwand: der Troll nimmt die halbe Mauer mit; dahinter ein kurzer, dunkler Gang
func kerker_durchbruch(animate: bool) -> void:
	if bruch_stueck == null or not bruch_stueck.visible:
		return
	bruch_stueck.visible = false
	for b in [[Vector3(BRUCH_X, -0.05, -17.0), Vector3(4.4, 0.1, 5.2)], [Vector3(BRUCH_X, 4.35, -17.0), Vector3(4.4, 0.3, 5.2)],
			[Vector3(BRUCH_X - 2.0, 2.1, -17.0), Vector3(0.3, 4.4, 5.2)], [Vector3(BRUCH_X + 2.0, 2.1, -17.0), Vector3(0.3, 4.4, 5.2)]]:
		deco(b[0], b[1], M.stone_dark)
	deco(Vector3(BRUCH_X, 2.1, -19.6), Vector3(4.4, 4.4, 0.05), st.col_mat(Color(0.01, 0.01, 0.012), 1.0))
	mauerbruch(kerker_exit_door, Vector3(BRUCH_X, Y0, -14.0), Vector3(0, 0, 1), animate, M.stone_dark)
	# Treppenhaus-Seite: dieselbe Öffnung von vorn (der Gang ist gerechnet)
	var hm := ShaderMaterial.new()
	hm.shader = load("res://shaders/secret_hole.gdshader")
	for kv in [["size", Vector2(3.5, 4.0)], ["bogen", 0.0], ["zacken", 0.12], ["tiefe", 5.0], ["open_k", 1.0], ["raum", Color(0.56, 0.47, 0.4)], ["stein", HdMat.tex(HdMat.TEX_STEIN, "diff")]]:
		hm.set_shader_parameter(kv[0], kv[1])
	var q := QuadMesh.new()
	q.size = Vector2(3.5, 4.0)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = hm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.position = Vector3(11.5, Y0 - PIT_D + 2.0, -9.985)
	mauerbruch(treppen_kerker_door, Vector3(11.5, Y0 - PIT_D, -10.0), Vector3(0, 0, 1), false, M.stone_dark)

func torch(p: Vector3, shadow := false, side := 0.0) -> void:
	castle.add_torch(p + Vector3(0, Y0, 0), shadow, side)

# Requisite aus der HD-Bibliothek (y relativ zum Raumboden)
func pr(n: String, p: Vector3, yaw := 0.0, o := {}, parent: Node3D = null) -> MeshInstance3D:
	var mi := HdProps.make(n, p + (Vector3(0, Y0, 0) if parent == null else Vector3.ZERO), yaw, o)
	(parent if parent else self).add_child(mi)
	if parent == null and n in FEST:
		fest(mi)
	return mi

# Möbel, durch die man nicht hindurchgehen und in denen man nicht stehen soll: Kasten in Modellgröße
const FEST := ["Truhe", "Eimer", "Toilette", "Teleskop", "Globus", "Nachttisch", "Vogelstange", "Stuhl_Polster", "Thron"]
static func fest(mi: Node3D, o := 0.03) -> void:
	var m3 := (mi if mi is MeshInstance3D else mi.find_children("*", "MeshInstance3D", true, false)[0]) as MeshInstance3D
	var ab := m3.mesh.get_aabb()
	var b := StaticBody3D.new()
	b.collision_layer = 1
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(maxf(0.1, ab.size.x - o * 2.0), ab.end.y - maxf(0.0, ab.position.y), maxf(0.1, ab.size.z - o * 2.0))
	cs.shape = sh
	cs.position = Vector3(ab.get_center().x, ab.end.y - sh.size.y * 0.5, ab.get_center().z)
	b.add_child(cs)
	m3.add_child(b)

# viele gleiche Teile; Transformationen relativ zum Raumboden
func viele(n: String, xf: Array, schatten := true, farben: Array = []) -> MultiMeshInstance3D:
	var mi := HdProps.viele(self, n, xf, schatten, farben)
	mi.position.y = Y0
	return mi

# Orientteppich (Laufrichtung entlang lokal z), leicht gewellt genug über dem Boden
func teppich(p: Vector3, l: float, b: float, yaw := 0.0, feld := Color(0.32, 0.05, 0.05), bord := Color(0.07, 0.08, 0.16)) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = HdMat.box(Vector3(b, 0.018, l), 0.006)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/teppich.gdshader")
	m.set_shader_parameter("fibre_n", HdMat.tex("wool_boucle", "nor_gl"))
	m.set_shader_parameter("size", Vector2(b, l))
	m.set_shader_parameter("field", feld)
	m.set_shader_parameter("border", bord)
	mi.material_override = m
	add_child(mi)
	mi.position = p + Vector3(0, Y0, 0)
	mi.rotation.y = yaw
	return mi

# Raumlicht: Spiegelungssonde mit warmem Grundlicht (statt blauem Nachthimmel) und weiche Fülllichter ohne Schatten
func raumlicht(room: String, col: Color, amb: float, fuell: Array = []) -> void:
	var R: Rect2 = ROOMS[room].r
	var h: float = ROOMS[room].h
	var b: float = ROOMS[room].get("y", 0.0)
	var c := R.get_center()
	var rp := ReflectionProbe.new()
	rp.size = Vector3(R.size.x + 0.8, h + 0.8, R.size.y + 0.8)
	rp.position = Vector3(c.x, Y0 + b + h / 2.0, c.y)
	rp.origin_offset = Vector3(0, minf(0.0, 1.9 - h / 2.0), 0)
	rp.interior = true
	rp.box_projection = R.size.x < 16.0
	rp.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	rp.ambient_color = col
	rp.ambient_color_energy = amb
	rp.update_mode = ReflectionProbe.UPDATE_ONCE
	rp.max_distance = 60.0
	rp.intensity = 0.8
	add_child(rp)
	for f in fuell:
		var ol := OmniLight3D.new()
		ol.position = (f[0] as Vector3) + Vector3(0, Y0, 0)
		ol.light_color = f[3] if f.size() > 3 else Color(1.0, 0.74, 0.46)
		ol.light_energy = f[1]
		ol.omni_range = f[2]
		ol.light_specular = 0.15
		ol.light_volumetric_fog_energy = 0.0
		add_child(ol)

# Kerze mit Halter und Flamme
func kerze(p: Vector3) -> void:
	pr("Kerzenhalter", p, p.x * 7.0)
	HdProps.flammen(self, [p + Vector3(0, 0.215 + Y0, 0)], 0.3)

# Sockelleiste und Kranzgesims rundum, dazu Deckenbalken quer zur kurzen Seite
func leisten(room: String, m: Material, balken: Material = null, sockel := 0.32) -> void:
	var R: Rect2 = ROOMS[room].r
	var h: float = ROOMS[room].h
	var b: float = ROOMS[room].get("y", 0.0)
	var c := R.get_center()
	for s in [-1.0, 1.0]:
		for q in [[sockel / 2.0, sockel, 0.05], [h - 0.11, 0.22, 0.12], [h - 0.27, 0.10, 0.06]]:
			deco(Vector3(c.x + s * (R.size.x / 2.0 - q[2] / 2.0), b + q[0], c.y), Vector3(q[2], q[1], R.size.y), m)
			deco(Vector3(c.x, b + q[0], c.y + s * (R.size.y / 2.0 - q[2] / 2.0)), Vector3(R.size.x, q[1], q[2]), m)
	if balken:
		var quer_x := R.size.x <= R.size.y
		var lang := R.size.y if quer_x else R.size.x
		var n := maxi(2, roundi(lang / 2.0))
		for k in n:
			var t := -lang / 2.0 + lang * (k + 0.5) / n
			if quer_x:
				deco(Vector3(c.x, b + h - 0.14, c.y + t), Vector3(R.size.x, 0.28, 0.24), balken)
			else:
				deco(Vector3(c.x + t, b + h - 0.14, c.y), Vector3(0.24, 0.28, R.size.y), balken)

# Bücher in ein Regalfach-Raster stellen: Mitte unten, Länge, Blickrichtung (yaw: Buchrücken nach +z gedreht)
func buecher(mitte: Vector3, laenge: float, yaw: float, faecher: int, rng: RandomNumberGenerator, pitch := 0.59, tiefe := 0.2) -> void:
	var xf: Array = []
	var col: Array = []
	var bas := Basis(Vector3.UP, yaw)
	for f in faecher:
		var x := -laenge / 2.0 + 0.07
		while x < laenge / 2.0 - 0.10:
			if rng.randf() < 0.035:
				x += rng.randf_range(0.08, 0.3)      # Lücke
				continue
			var reihe := rng.randi_range(1, 7)        # gleiche Bände nebeneinander
			var w := rng.randf_range(0.035, 0.075)
			var hh := rng.randf_range(0.27, 0.44)
			var c := Color.from_hsv(rng.randf_range(0.98, 1.1) if rng.randf() < 0.55 else rng.randf(), rng.randf_range(0.35, 0.75), rng.randf_range(0.07, 0.3)).srgb_to_linear() * 2.2
			for q in (reihe if rng.randf() < 0.3 else 1):
				if x > laenge / 2.0 - 0.10 or absf(fposmod(x + laenge / 2.0 + 0.04, laenge / maxf(1.0, roundf(laenge / 2.0))) - 0.04) < 0.04:
					x += 0.05
					break
				var kipp := Basis(Vector3.BACK, rng.randf_range(-0.14, 0.14)) if rng.randf() < 0.05 else Basis()
				xf.append(Transform3D(bas * kipp * Basis().scaled(Vector3(w, hh, tiefe)), mitte + bas * Vector3(x + w / 2.0, 0.122 + f * pitch, rng.randf_range(-0.015, 0.015))))
				col.append(c)
				x += w + 0.003
	if not xf.is_empty():
		viele("Buch", xf, false, col)

# Tür mit Steinrahmen. depth: wie weit der Rahmen aus der Wand ragt (verdeckt Vertäfelungen dahinter).
# Alle Türen haben die schwere Grundform (Quaderlaibung, Rundbogen mit Schlussstein, eisenbeschlagene Bohlen mit
# Gitterbändern, Angelbändern, Nieten, vergitterter Klappe, Riegel). style = Ziel der Tür, gibt Farbe + Erkennungszeichen:
# kerker (Kette, Schloss, Schleim), verboten (Bretter + Kette), buero/korridor (Katzenklappe, Schlüsselbund),
# treppen (Hauswappen), klo (Pfütze, „Außer Betrieb“), bibliothek (offenes Buch), schulleiter (Gold, Stern),
# besen (Besen + Eimer), pokal (Pokal), astro (blau, Mond + Sterne).
# Das Türblatt hängt an n.get_meta("leaf") (Drehpunkt unten), damit es aufgebrochen werden kann.
const DOOR_WOOD := {
	"kerker": Color(0.17, 0.11, 0.07), "verboten": Color(0.2, 0.12, 0.08), "buero": Color(0.27, 0.17, 0.1),
	"korridor": Color(0.27, 0.17, 0.1), "treppen": Color(0.3, 0.2, 0.13), "klo": Color(0.34, 0.29, 0.22),
	"bibliothek": Color(0.38, 0.23, 0.12), "schulleiter": Color(0.26, 0.11, 0.1), "besen": Color(0.36, 0.27, 0.16),
	"pokal": Color(0.3, 0.2, 0.13), "astro": Color(0.11, 0.14, 0.3),
}
func door_mesh(p: Vector3, rot_y: float, w := 1.3, h := 2.3, style := "treppen", depth := 0.2) -> Node3D:
	var dungeon := style == "kerker" or style == "verboten"
	var n := Node3D.new()
	add_child(n)
	n.position = p + Vector3(0, Y0, 0)
	n.rotation.y = rot_y
	n.set_meta("w", w)
	tueren_alle.append(n)
	var fz := depth / 2.0 - 0.1       # Rahmen ragt nach vorne (+z) heraus
	var front := fz + depth / 2.0     # Vorderkante des Rahmens
	var leaf := Node3D.new()
	n.add_child(leaf)
	leaf.position.z = front - 0.14
	n.set_meta("leaf", leaf)
	var R := w / 2.0
	var hr := h - R                    # Höhe des geraden Teils, darüber der Rundbogen
	if dungeon:
		hr = h                         # Kerker: Bogen sitzt obendrauf (Tür höher)
	var top := hr + R
	var fw := 0.42 if dungeon else 0.34
	# dunkle Nische hinter dem Blatt (sichtbar, wenn die Tür fehlt) – 1 cm vor der Wandfläche, sonst flackert sie
	deco(Vector3(0, top / 2.0, -0.03), Vector3(w, top, 0.04), st.col_mat(Color(0.02, 0.02, 0.025), 1.0), n)
	# Rahmen aus Quadern und Keilsteinen, auf die Wandtiefe gestreckt; Blatt aus Bohlen mit Beschlägen
	var gr := "%d_%d%s" % [roundi(w * 100.0), roundi(h * 100.0), "_K" if dungeon else ""]
	var quader: Material = HdMat.surf("block", Color(0.29, 0.275, 0.255), { "local_space": true, "scale": 1.1 }) if dungeon else HdProps.material("Stein_Trim")
	var rahmen := HdProps.make("Rahmen_" + gr, Vector3(0, 0, fz - depth / 2.0), 0.0, { "mat": { "Tuerstein": quader } })
	rahmen.scale.z = depth / 0.4
	n.add_child(rahmen)
	var holz: Material = HdMat.surf("beam", (DOOR_WOOD.get(style, DOOR_WOOD["treppen"]) as Color) * 1.55, { "local_space": true, "scale": 1.2 })
	var mats := { "Tuerholz": holz }
	if style == "schulleiter" or style == "pokal":
		mats["Eisen"] = HdProps.material("Bronze")    # dunkle Bronze, Gold nur fürs Zeichen
	leaf.add_child(HdProps.make("Tuer_" + gr, Vector3.ZERO, 0.0, { "mat": mats }))
	# Astronomieturm: goldene Sterne aufs Blatt
	if style == "astro":
		for yy in 4:
			for xx in 3:
				leaf.add_child(HdProps.make("Zeichen_Sternchen", Vector3(-R * 0.62 + (xx + 0.5 * (yy % 2)) * R * 0.48, 0.65 + yy * (hr - 1.0) / 3.0, 0.062)))
	_door_sign(style, n, leaf, R, hr, h, front, fw)
	# Kollision: die ganze Tür samt Rahmen ist massiv (Türen sind Übergänge per E, man läuft nie hindurch)
	var ext := R + fw + 0.05
	var zb := -0.05
	var zf := fz + depth / 2.0 + 0.05
	var corners := [Vector3(-ext, 0, zb), Vector3(ext, 0, zb), Vector3(-ext, 0, zf), Vector3(ext, 0, zf)]
	var lo := Vector2(1e9, 1e9)
	var hi := Vector2(-1e9, -1e9)
	for c in corners:
		var wc: Vector3 = n.position + (c as Vector3).rotated(Vector3.UP, rot_y)
		lo = Vector2(minf(lo.x, wc.x), minf(lo.y, wc.z))
		hi = Vector2(maxf(hi.x, wc.x), maxf(hi.y, wc.z))
	castle.add_box_collider({ "minX": lo.x, "maxX": hi.x, "minZ": lo.y, "maxZ": hi.y, "top": n.position.y + top + fw, "bottom": n.position.y }, true, 5)
	return n

# Erkennungszeichen je Ziel (im Bogenfeld des Blatts bzw. vor der Tür)
func _door_sign(style: String, n: Node3D, leaf: Node3D, R: float, hr: float, h: float, front: float, fw: float) -> void:
	var ey := hr + R * 0.42             # Mitte des Bogenfelds
	var z := 0.062                      # Vorderseite der Bohlen
	var pz := func(teil: String, p: Vector3, o := {}, wo: Node3D = null) -> MeshInstance3D:
		var mi := HdProps.make(teil, p, 0.0, o)
		(wo if wo else leaf).add_child(mi)
		return mi
	match style:
		"kerker", "verboten":
			# Kette mit Vorhängeschloss am Riegel
			pz.call("Kettenschloss", Vector3(R * 0.62, hr * 0.46 + 0.0, 0.135))
			if style == "kerker":
				# grüner Schleim läuft aus den Fugen, Totenkopf im Bogenfeld
				for e in [[-1.0, 0.97, 0.8], [1.0, 0.72, 1.0], [-1.0, 0.36, 0.55]]:
					pz.call("Schleimspur", Vector3(e[0] * (R + fw * 0.5), hr * e[1], front + 0.012), { "scale": e[2] }, n)
				pz.call("Zeichen_Totenkopf", Vector3(0, ey, z), { "scale": 1.25 })
			else:
				# Bretter quer vernagelt: Betreten verboten
				pz.call("Absperrbretter", Vector3(0, hr * 0.55, 0.15), { "scale": R * 1.25 })
				pz.call("Verbotsschild", Vector3(0, ey, z))
				var vl := sign_text("Betreten verboten", Vector3.ZERO, 0.0, 24, false)
				vl.pixel_size = 0.0021
				vl.reparent(leaf, false)
				vl.position = Vector3(0, ey, z + 0.036)
		"buero", "korridor":
			# Katzenklappe für Mrs Norris + Schlüsselbund am Haken, Katze im Bogenfeld
			pz.call("Katzenklappe", Vector3(-R * 0.35, 0.2, z))
			pz.call("Schluesselbund", Vector3(R * 0.5, hr * 0.66, z + 0.004))
			pz.call("Zeichen_Katze", Vector3(0, ey - 0.02, z), { "scale": 1.15 })
		"treppen":
			pz.call("Zeichen_Wappen", Vector3(0, ey, z), { "scale": minf(1.0, R * 1.5) })
		"klo":
			# Pfütze vor der Tür, tropfendes Rohr, Schild „Außer Betrieb“
			var water := st.col_mat(Color(0.2, 0.28, 0.32, 0.55), 0.03, 0.1)
			water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			var pud := pz.call("Klecks", Vector3(0.15, 0.002, front + 0.55), {}, n) as MeshInstance3D
			pud.material_override = water
			pud.scale = Vector3(1.7, 0.35, 1.0)
			pz.call("Rohr", Vector3(R + fw + 0.14, h * 0.85, -0.06), {}, n)
			pz.call("Schild_Klo", Vector3(0, hr * 0.56, 0.105)).rotation.z = 0.08
			var l := Label3D.new()
			l.text = "Außer Betrieb"
			l.font = load("res://fonts/Caladea-Bold.ttf")
			l.font_size = 26
			l.pixel_size = 0.0033
			l.modulate = Color(0.2, 0.02, 0.015)
			l.outline_size = 0
			l.position = Vector3(0, hr * 0.56, 0.131)
			l.rotation.z = 0.08
			leaf.add_child(l)
			pz.call("Zeichen_Tropfen", Vector3(0, ey - 0.02, z))
		"bibliothek":
			# offenes Buch im Bogenfeld, Messingecken
			pz.call("Zeichen_Buch", Vector3(0, ey, z), { "scale": 1.15 })
			for sx in [-1.0, 1.0]:
				var a: MeshInstance3D = pz.call("Eckbeschlag", Vector3(sx * (R - 0.02), 0.02, z - 0.004))
				a.rotation.z = 0.0 if sx < 0.0 else PI / 2
		"schulleiter":
			pz.call("Zeichen_Stern", Vector3(0, ey, z))
		"besen":
			# Besen lehnt an der Wand, Eimer daneben; gekreuzte Besen im Bogenfeld
			var bs: MeshInstance3D = pz.call("Besen", Vector3(R + fw + 0.36, 0, front + 0.2), {}, n)
			bs.rotation = Vector3(0, 0.4, 0.12)
			pz.call("Eimer", Vector3(-R - fw - 0.25, 0, front + 0.24), {}, n)
			pz.call("Zeichen_Besen", Vector3(0, ey, z), { "scale": 0.85 })
		"pokal":
			pz.call("Zeichen_Pokal", Vector3(0, ey, z))
		"astro":
			pz.call("Zeichen_Mond", Vector3(0, ey, z))


# Beschriftung; mit tafel = true auf einem Holzschild mit Messingrand
func sign_text(text: String, p: Vector3, rot_y: float, size := 40, tafel := true) -> Label3D:
	var l := st.label(text, p + Vector3(0, Y0, 0), size, Color(0.95, 0.9, 0.75), rot_y, 8)
	l.pixel_size = 0.004
	if tafel:
		var ma := l.font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size) * l.pixel_size
		var vor := Vector3(sin(rot_y), 0, cos(rot_y))
		l.outline_size = 0
		l.modulate = Color(0.86, 0.72, 0.45)
		l.position += vor * 0.064
		var b := Vector3(ma.x + 0.16, ma.y + 0.07, 0.03)
		var brett := deco(p + vor * 0.04, b, HdProps.material("Holz_Dunkel"))
		brett.rotation.y = rot_y
		for q in [-1.0, 1.0]:
			deco(Vector3(0, q * b.y * 0.5, 0), Vector3(b.x + 0.03, 0.02, 0.042), HdProps.material("Messing"), brett)
			deco(Vector3(q * b.x * 0.5, 0, 0), Vector3(0.02, b.y, 0.042), HdProps.material("Messing"), brett)
	return l

# Tür mit Übergang (Blende, Filch + Katze umsetzen). Bleibt bestehen; cond kann sie sperren.
func add_door(at: Vector3, label: String, to: Vector3, yaw: float, cond := Callable()) -> Dictionary:
	var d := { "at": at, "label": label, "to": to, "yaw": yaw, "cond": cond, "it": null, "locked_msg": "" }
	doors.append(d)
	_offer_door(d)
	return d

var sperre := ""        # Text: solange gesetzt, verlässt Filch den Raum nicht (erst die Aufgabe hier)
func _offer_door(d: Dictionary) -> void:
	var use := func():
		d.it = null
		if sperre != "":
			g.bubble(g.active, sperre, 3.0, 2.25 if g.active == g.filch else 0.9)
			_offer_door(d)
			return
		if d.cond.is_valid() and not d.cond.call():
			if d.locked_msg != "":
				g.audio.play("clank", -8.0, 1.5)      # rüttelt an der Klinke
				g.bubble(g.filch if g.active == g.filch else g.cat, d.locked_msg, 3.0, 2.25)
			_offer_door(d)
			return
		await travel(d.to, d.yaw)
		_offer_door(d)
	d.it = g.add_interact({ "pos": d.at, "r": 1.5, "label": d.label, "on_done": use, "extra": true })

func travel(to: Vector3, yaw: float) -> void:
	g.control_lock = true
	g.audio.play("whoosh", -12.0, 0.7)
	await g.ui.fade(1.0, 0.3)
	g.place_actor(g.filch, to, yaw)
	var side := Vector3(cos(yaw), 0, -sin(yaw)) * 0.8
	g.place_actor(g.cat, to + side - Vector3(sin(yaw), 0, cos(yaw)) * 0.6, yaw)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	_update_zone()
	await g.get_tree().process_frame
	g.ui.fade(0.0, 0.35)
	g.control_lock = false

# Türen im Schloss (Korridor + Büro), mit tiefem Rahmen vor der Holzvertäfelung
func castle_door_meshes() -> void:
	var Y := -Y0
	Klassen.flur_tuer(self)
	door_mesh(Vector3(0, Y, -61.94), 0.0, 1.8, 2.8, "buero", 0.8)
	sign_text("Hausmeister", Vector3(0, Y + 3.62, -61.2), 0.0, 30)
	door_mesh(Vector3(-3.72, Y, -50.0), PI / 2, 1.4, 2.3, "kerker", 0.4)
	sign_text("Kerker", Vector3(-3.45, Y + 3.6, -50.0), PI / 2, 30)
	door_mesh(Vector3(3.72, Y, -30.0), -PI / 2, 1.3, 2.3, "treppen", 0.4)
	sign_text("Treppenhaus", Vector3(3.45, Y + 2.95, -30.0), -PI / 2, 30)

# Alle Übergänge. Das Treppenhaus ist immer offen; Kerker und Kerker-Südtür hängen an Bedingungen.
func make_doors(kerker_open: Callable, kerker_exit_open: Callable) -> void:
	Klassen.bauen(self)
	Klassen.tueren(self)
	# Büro
	add_door(Vector3(0, 0, -61.3), "Büro betreten", Vector3(0, Y0, -60.1), PI)
	add_door(Vector3(0, Y0, -59.6), "Zum Korridor", Vector3(0, 0, -60.4), 0.0)
	# Kerker (oben: Korridor, unten im Treppenhaus über die Senke)
	var dk := add_door(Vector3(-3.3, 0, -50.0), "Kerkertreppe hinunter", Vector3(-21.0, Y0, 22.4), PI, kerker_open)
	dk.locked_msg = "Abgeschlossen. Den Schlüssel hat … der Hausmeister. Später."
	add_door(Vector3(-21.0, Y0, 23.3), "Hinauf in den Korridor", Vector3(-3.0, 0, -50.0), PI / 2)
	var dx := add_door(Vector3(-21.0, Y0, -13.3), "Ins Treppenhaus", Vector3(11.5, Y0 - PIT_D, -8.6), 0.0, kerker_exit_open)
	dx.locked_msg = "Die schwere Tür klemmt."
	var dt := add_door(Vector3(11.5, Y0 - PIT_D, -9.3), "In den Kerker", Vector3(-21.0, Y0, -12.4), 0.0, kerker_open)
	dt.locked_msg = "Von hier unten zu. Und der Kerker gehört nachts den Ratten. Und mir."
	# Treppenhaus
	add_door(Vector3(3.3, 0, -30.0), "Ins Treppenhaus", Vector3(9.0, Y0, 15.0), PI / 2)
	add_door(Vector3(8.7, Y0, 15.0), "Zum Korridor", Vector3(3.0, 0, -30.0), -PI / 2)
	add_door(Vector3(8.7, Y0 + 10.0, 6.0), "In den 1. Stock", Vector3(9.2, Y0, -18.0), PI / 2)
	add_door(Vector3(8.7, Y0, -18.0), "Zum Treppenhaus", Vector3(9.6, Y0 + 10.0, 6.0), PI / 2)
	var locked := [
		[Vector3(37.3, Y0 + 5.0, 16.0), "Besenkammer öffnen", "Besen. Eimer. Ein Sandwich von 1971. Sonst nichts."],
		[Vector3(37.3, Y0 + 10.0, 16.5), "Pokalzimmer", "Das Pokalzimmer. Gestern poliert. Heute nicht. Basta."],
		[Vector3(28.0, Y0 + 15.0, 23.3), "Dritter Stock", "„Betreten verboten – auf Anordnung des Schulleiters.“ Sogar für den Hausmeister. Unerhört."],
		[Vector3(34.0, Y0 + 15.0, 23.3), "Astronomieturm", "Abgeschlossen. Nachts nur für den Unterricht. Und für Pärchen, die ich gleich erwische."],
	]
	if int(g.chapter) >= 4:
		locked.remove_at(3)    # Astronomieturm: die Tür legt Sternwarte an
	if int(g.chapter) >= 4:
		locked.remove_at(2)    # dritter Stock: die Tür legt Kapitel 4 an
	if int(g.chapter) >= 3:
		locked.remove_at(1)
		add_door(Vector3(37.3, Y0 + 10.0, 16.5), "Pokalzimmer", Klassen.POKAL_REIN, PI)
		locked.remove_at(0)    # Besenkammer: jetzt der Duellierclub (Tür legt Duel an)
	# Bibliothek (1. Stock, Westgalerie) – ab Kapitel 3 offen
	if has_library:
		add_door(Vector3(8.7, Y0 + 10.0, -4.0), "Bibliothek", Vector3(6.4, Y0 + 10.0, -4.0), -PI / 2)
		add_door(Vector3(7.1, Y0 + 10.0, -4.0), "Zur Galerie", Vector3(9.6, Y0 + 10.0, -4.0), PI / 2)
	else:
		locked.append([Vector3(8.7, Y0 + 10.0, -4.0), "Bibliothek", "Nachts geschlossen. Madam Pince würde mich eigenhändig einbinden."])
	for e in locked:
		var d := add_door(e[0], e[1], Vector3.ZERO, 0.0, func(): return false)
		d.locked_msg = e[2]
	# Wasserspeier am Ostabsatz → Schulleiterbüro (während des Festessens ist Dumbledore nicht da)
	var hm_open := func(): return int(g.chapter) >= 2
	var dh := add_door(Vector3(37.3, Y0 + 5.0, -8.0), "Wasserspeier: „Lakritzschnecke!“", Vector3(45.3, Y0, -5.5), PI / 2, hm_open)
	dh.locked_msg = "Der Wasserspeier rührt sich nicht. Der Schulleiter ist beim Festessen – und ich kenne das neue Passwort noch nicht."
	add_door(Vector3(44.7, Y0, -5.5), "Zum Treppenhaus", Vector3(36.6, Y0 + 5.0, -8.0), -PI / 2)

# ---------------- Klappbett an der Rückwand (geradeaus, wenn man reinkommt) ----------------
const BETT := Vector3(-0.35, 0, -67.0)
var bett: Node3D             # Liege (dreht um die lange Kante)
var bett_fuss: Node3D
var bett_col := {}
var bett_offen := false
var _bett_tw: Tween

func _build_bett() -> void:
	pr("Klappbett_Kasten", BETT)
	solid(BETT.x - 1.15, BETT.x + 1.15, -67.0, -66.66, 0.0, 1.46, null)
	bett = pr("Klappbett_Liege", BETT + Vector3(0, 0.40, 0.25))
	bett_fuss = pr("Klappbett_Fuss", Vector3(0, -0.05, 0.74), 0.0, {}, bett)
	_bett_k(0.0)

func _bett_k(k: float) -> void:      # 0 = hochgeklappt, 1 = unten
	bett.rotation.x = -PI / 2 * (1.0 - k)
	bett_fuss.rotation.x = PI / 2 * (1.0 - smoothstep(0.35, 0.9, k))

func bett_klappen(auf: bool, sofort := false) -> void:
	if auf == bett_offen:
		return
	bett_offen = auf
	if _bett_tw:
		_bett_tw.kill()
	if auf:
		bett_col = solid(BETT.x - 1.02, BETT.x + 1.02, -66.7, -65.88, 0.0, 0.52, null)
	else:
		castle.remove_collider(bett_col)
	if sofort:
		_bett_k(1.0 if auf else 0.0)
		return
	_bett_tw = create_tween()
	if auf:
		g.audio.play("clank", -14.0, 0.7)
		_bett_tw.tween_method(_bett_k, 0.0, 1.0, 1.1).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		_bett_tw.parallel().tween_callback(func(): g.audio.play("clank", -8.0, 0.5)).set_delay(0.4)
	else:
		_bett_tw.tween_method(_bett_k, 1.0, 0.0, 1.0).set_trans(Tween.TRANS_SINE)
		_bett_tw.tween_callback(func(): g.audio.play("clank", -10.0, 0.6))

# ---------------- Riegel und Schloss am Aktenschrank ----------------
var schrank_schloss: Node3D
const SCHLOSS_ORT := Vector3(-3.27, 1.2, -63.33)

func schrank_verriegeln(stufe: int, animate := false) -> void:
	if schrank_schloss:
		schrank_schloss.queue_free()
		schrank_schloss = null
	if stufe <= 0:
		return
	schrank_schloss = Node3D.new()
	add_child(schrank_schloss)
	schrank_schloss.position = SCHLOSS_ORT + Vector3(0, Y0, 0)
	schrank_schloss.rotation.y = PI / 2
	var gold: Material = HdProps.material("Gold")
	var ri := pr("Riegel_Schrank", Vector3.ZERO, 0.0, { "mat": { "Eisen": gold } } if stufe >= 2 else {}, schrank_schloss)
	# nur das Schloss selbst (die Kette gehört an die Türen), groß genug, dass man es im Halbdunkel erkennt
	var sl := MeshInstance3D.new()
	var voll := HdProps.mesh("Kettenschloss")
	var nur := ArrayMesh.new()
	for i in voll.get_surface_count():
		var teil: String = (HdProps._mesh["Kettenschloss"] as Mesh).surface_get_material(i).resource_name
		if teil == "Eisen":
			continue
		nur.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, voll.surface_get_arrays(i))
		var mt: Material = HdProps.material(teil)
		if teil == "Messing":
			mt = mt.duplicate()
			(mt as StandardMaterial3D).albedo_color = Color(0.72, 0.49, 0.19)
			(mt as StandardMaterial3D).metallic = 0.55
		nur.surface_set_material(nur.get_surface_count() - 1, mt)
	sl.mesh = nur
	sl.scale = Vector3.ONE * 1.7
	sl.position = Vector3(0, 0.575, 0.05)
	schrank_schloss.add_child(sl)
	var licht: OmniLight3D
	if stufe >= 2:
		licht = OmniLight3D.new()
		licht.light_color = Color(0.45, 0.65, 1.0)
		licht.light_energy = 0.5
		licht.omni_range = 1.6
		licht.position = Vector3(0, 0, 0.3)
		schrank_schloss.add_child(licht)
	if not animate:
		return
	var ziel := sl.position
	ri.position = Vector3(-1.9, 0, 0.05)
	sl.visible = false
	var tw := create_tween()
	tw.tween_property(ri, "position", Vector3(0, 0, 0.05), 0.7).set_trans(Tween.TRANS_SINE)
	tw.tween_property(ri, "position", Vector3.ZERO, 0.12)
	tw.tween_callback(func():
		g.audio.play("clank", -8.0, 0.8)
		sl.visible = true
		sl.position = ziel + Vector3(0.05, -0.25, 0.45)
		sl.rotation = Vector3(0.6, 0.8, 0.3))
	tw.tween_property(sl, "position", ziel + Vector3(0, 0.05, 0.02), 0.55).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(sl, "rotation", Vector3.ZERO, 0.55)
	tw.tween_property(sl, "position", ziel, 0.12)
	tw.tween_callback(func(): g.audio.play("clank", -4.0, 1.5))
	for w in [0.22, -0.14, 0.07, 0.0]:       # pendelt aus
		tw.tween_property(sl, "rotation:z", w, 0.16).set_trans(Tween.TRANS_SINE)
	if licht:
		licht.light_energy = 0.0
		tw.tween_property(licht, "light_energy", 3.0, 0.2)
		tw.tween_property(licht, "light_energy", 0.5, 0.8)

func remove_doors() -> void:
	for d in doors:
		if d.it != null:
			g.remove_interact(d.it)
	doors.clear()

# ---------------- Büro ----------------
func _build_office() -> void:
	shell("buero", M.slab, M.stone, M.wood_dark)
	leisten("buero", M.trim, M.wood_dark)
	raumlicht("buero", Color(0.42, 0.33, 0.25), 0.55, [[Vector3(0.2, 1.5, -63.7), 0.9, 5.0], [Vector3(-1.0, 2.4, -61.0), 0.7, 6.0]])
	# Schreibtisch mit Brief, Stuhl, Kerze, Tintenfass
	solid(-1.8, 0.4, -64.4, -63.4, 0.0, 0.78, null)
	pr("Schreibtisch", Vector3(-0.7, 0, -63.9))
	pr("Stuhl_Einfach", Vector3(-0.7, 0, -62.85), PI)
	letter = Node3D.new()
	add_child(letter)
	letter.position = Vector3(-0.4, Y0 + 0.822, -63.8)
	pr("Brief", Vector3.ZERO, 0.12, {}, letter)
	pr("Heft", Vector3(-1.5, 0.823, -63.7), 0.2)         # Kwikzauber-Heft
	pr("Buecherstapel", Vector3(-1.55, 0.823, -64.2), 0.5)
	pr("Tintenfass", Vector3(0.0, 0.823, -63.62), 0.4)
	kerze(Vector3(0.18, 0.823, -64.15))
	# Aktenschränke (links), Regal mit konfiszierten Sachen (rechts)
	solid(-4.0, -3.3, -66.6, -61.0, 0.0, 2.1, null)
	for i in 6:
		pr("Aktenschrank", Vector3(-3.65, 0, -66.13 + i * 0.933), PI / 2)
	sign_text("Konfisziert · Hochgefährlich", Vector3(-3.25, 2.35, -63.8), PI / 2, 26)
	solid(3.4, 4.0, -66.6, -60.4, 0.0, 2.6, null)
	for i in 3:
		pr("Regal", Vector3(3.7, 0, -65.55 + i * 2.05), -PI / 2, { "size": Vector3(2.12, 2.6, 0.6) })
	# Ketten an der Decke (frisch geölt, für alle Fälle)
	for p in [Vector3(1.6, 3.0, -65.5), Vector3(2.4, 3.0, -65.0), Vector3(-2.2, 3.0, -60.2)]:
		pr("Deckenkette", p, p.x)
	pr("Katzenkorb", Vector3(1.4, 0, -61.0), PI)
	pr("Eimer_Wasser", Vector3(2.75, 0, -59.62))
	pr("Eimer", Vector3(2.75, 0, -59.62))
	torch(Vector3(0.0, 2.1, -66.75), true)
	_build_workshop()
	_build_bett()
	door_mesh(Vector3(0, 0, -59.06), PI, 1.3, 2.3, "korridor")
	sign_text("Büro", Vector3(0, 2.9, -59.2), PI, 34)

# ---------------- Bibliothek (1. Stock, ab Kapitel 3) ----------------
# Regalreihen beiderseits eines Mittelgangs (z -5..-3), Lesetische vorn, hinten die Verbotene Abteilung hinter Gittern.
const LIB_B := 10.0
func build_library() -> void:
	has_library = true
	shell("bibliothek", M.wood_dark, M.stone, M.stone_dark)
	var B := LIB_B
	door_mesh(Vector3(7.54, B, -4.0), -PI / 2, 1.3, 2.3, "treppen")
	sign_text("Bibliothek", Vector3(8.0, B + 2.65, -4.0), PI / 2, 30)
	sign_text("Ruhe!", Vector3(7.5, B + 2.9, -2.6), -PI / 2, 26)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var mitte: Vector2 = (ROOMS.bibliothek.r as Rect2).get_center()
	var shelf := func(x0: float, x1: float, z0: float, z1: float, h: float) -> void:
		solid(x0, x1, z0, z1, B, B + h, null)
		var along_x := (x1 - x0) > (z1 - z0)
		var L := (x1 - x0) if along_x else (z1 - z0)
		var c := Vector3((x0 + x1) / 2.0, B, (z0 + z1) / 2.0)
		var wand := h > 3.0
		var n := maxi(1, roundi(L / 2.0))
		var yaw := 0.0 if along_x else PI / 2
		if wand:      # Wandregal: Vorderseite zum Raum
			yaw = (0.0 if c.z < mitte.y else PI) if along_x else (PI / 2 if c.x < mitte.x else -PI / 2)
		for k in n:
			var o := Basis(Vector3.UP, yaw) * Vector3(-L / 2.0 + L * (k + 0.5) / n, 0, 0)
			pr("Buecherregal_Wand" if wand else "Buecherregal", c + o, yaw, { "size": Vector3(L / n + 0.06, h, 0.49 if wand else 0.61) })
		if wand:
			buecher(c + Basis(Vector3.UP, yaw) * Vector3(0, 0, 0.09), L, yaw, 5, rng, 0.608)
		else:
			for sd in [0.0, PI]:
				buecher(c + Basis(Vector3.UP, yaw + sd) * Vector3(0, 0, 0.16), L, yaw + sd, 4, rng, 0.608)
	leisten("bibliothek", M.trim, M.wood_dark)
	raumlicht("bibliothek", Color(0.4, 0.32, 0.25), 0.5, [[Vector3(1.0, B + 4.2, -4.0), 1.1, 11.0]])
	# offene Abteilung: Reihen parallel zum Gang
	for z in [-0.8, 1.8]:
		shelf.call(-2.0, 4.0, z - 0.3, z + 0.3, 2.6)
	for z in [-7.2, -9.8]:
		shelf.call(-2.0, 4.0, z - 0.3, z + 0.3, 2.6)
	shelf.call(-2.0, 7.2, 3.5, 3.95, 3.2)
	shelf.call(-2.0, 7.2, -11.95, -11.5, 3.2)
	# Verbotene Abteilung hinter Gittern (x -8..-3)
	shelf.call(-7.95, -7.5, -11.5, 3.5, 3.2)
	shelf.call(-5.8, -5.2, -11.0, -6.2, 2.6)
	shelf.call(-5.8, -5.2, -1.8, 3.0, 2.6)
	for z0z1 in [[-12.0, -5.0], [-3.0, 4.0]]:
		solid(-3.1, -2.95, z0z1[0], z0z1[1], B, B + 2.8, null)
		var zz: float = z0z1[0] + 0.12
		var st_xf: Array = []
		while zz < z0z1[1]:
			st_xf.append(Transform3D(Basis().scaled(Vector3(1, 2.8 / 2.6, 1)), Vector3(-3.02, B, zz)))
			zz += 0.2
		viele("Gitterstab", st_xf)
		for y in [0.2, 1.4, 2.6, 2.8]:
			pr("Gitterband", Vector3(-3.02, B + y, (z0z1[0] + z0z1[1]) / 2.0), PI / 2, { "size": Vector3(z0z1[1] - z0z1[0], 0.07, 0.05) })
	# Absperrkordel am Durchgang
	for zp in [-4.95, -3.05]:
		pr("Kordelstaender", Vector3(-3.0, B, zp))
	pr("Absperrkordel", Vector3(-3.0, B, -4.0))
	solid(-3.08, -2.92, -5.0, -3.0, B, B + 0.8, null)     # Kordel: man muss drüberspringen
	sign_text("Verbotene Abteilung", Vector3(-2.9, B + 3.3, -4.0), PI / 2, 30)
	# Lesetische vorn
	for z in [-0.5, 2.0, -7.5, -10.0]:
		solid(4.9, 6.9, z - 0.5, z + 0.5, B, B + 0.78, null)
		pr("Lesetisch", Vector3(5.9, B, z))
		for q in [[5.45, -1.0], [6.35, 1.0]]:
			pr("Stuhl_Polster", Vector3(q[0], B, z + q[1] * 0.62), PI if q[1] > 0.0 else 0.0)
		pr("Leselampe", Vector3(5.9, B + 0.785, z))
		var ll := OmniLight3D.new()
		ll.position = Vector3(5.9, Y0 + B + 1.05, z)
		ll.light_color = Color(1.0, 0.8, 0.5)
		ll.light_energy = 0.7
		ll.omni_range = 2.6
		add_child(ll)
		pr("Buch_Offen", Vector3(5.4 + 0.1 * sin(z), B + 0.785, z - 0.2), 0.2 * sin(z * 3.0))
		pr("Buecherstapel", Vector3(6.55, B + 0.785, z + 0.15 * sin(z)), z)
	pr("Globus", Vector3(4.4, B, -5.35))
	pr("Bibliotheksleiter", Vector3(1.2, B, 3.45), PI)
	torch(Vector3(7.2, B + 2.4, 1.0), false, -1.0)
	torch(Vector3(7.2, B + 2.4, -9.0), false, -1.0)
	torch(Vector3(-2.6, B + 2.4, -11.6), false, 0.0)
	Ueberfaellig.theke(self)
	labels.append(["Verbotene Abteilung", Vector2(-5.5, -4.0), 13, -PI / 2, "bibliothek"])
	labels.append(["Lesetische", Vector2(5.9, -4.0), 12, -PI / 2, "bibliothek"])
	labels.append(["Zur Galerie", Vector2(6.4, -2.6), 11, 0.0, "bibliothek"])

# ---------------- Büro des Schulleiters ----------------
func _build_head_office() -> void:
	# Eingang im Treppenhaus: Tür am Ostabsatz mit Wasserspeier daneben
	door_mesh(Vector3(37.94, 5.0, -8.0), -PI / 2, 1.2, 2.4, "schulleiter")
	# Prunkportal: Spitzbogen mit goldenem Phönix, zwei Wasserspeier als Wächter, roter Läufer
	pr("Schulleiter_Portal", Vector3(37.99, 5.0, -8.0), -PI / 2)
	sign_text("Schulleiter", Vector3(37.72, 7.86, -8.0), -PI / 2, 24)
	for sd in [-1.0, 1.0]:
		var gz := Node3D.new()
		add_child(gz)
		gz.position = Vector3(37.22, Y0 + 5.0, -8.0 + sd * 1.42)
		gz.rotation.y = -PI / 2 + sd * 0.12
		fest(pr("Wasserspeier", Vector3.ZERO, 0.0, { "scale": 0.86 }, gz), 0.08)
		solid(37.55, 38.0, -8.0 + sd * 1.56 - 0.5, -8.0 + sd * 1.56 + 0.42, 5.0, 8.4, null)
	teppich(Vector3(36.55, 5.012, -8.0), 2.7, 1.25, PI / 2)
	var pl := OmniLight3D.new()      # warmes Licht auf Bogenfeld und Phönix
	pl.position = Vector3(36.6, Y0 + 8.4, -8.0)
	pl.light_color = Color(1.0, 0.74, 0.4)
	pl.light_energy = 1.4
	pl.omni_range = 4.6
	add_child(pl)
	var R: Rect2 = ROOMS.schulleiter.r
	shell("schulleiter", M.wood, M.stone, M.wood_dark)
	leisten("schulleiter", M.trim, M.wood_dark)
	raumlicht("schulleiter", Color(0.45, 0.36, 0.27), 0.9, [[Vector3(48.5, 2.6, -5.5), 1.6, 8.0]])
	door_mesh(Vector3(R.position.x + 0.06, 0, -5.5), PI / 2, 1.3, 2.3, "treppen")
	# Teppich, erhöhtes Podest hinten mit Schreibtisch
	teppich(Vector3(48.0, 0.012, -5.5), 4.6, 3.4, PI / 2)
	solid(50.6, R.end.x, R.position.y, R.end.y, 0.0, 0.3, M.wood)
	_stufe(50.55, 50.9, R.position.y, R.end.y, 0.3)
	solid(51.4, 52.4, -7.2, -3.8, 0.3, 1.1, null)
	pr("Schulleitertisch", Vector3(51.9, 0.3, -5.5), -PI / 2)
	pr("Thron", Vector3(53.16, 0.3, -5.5), -PI / 2)
	# Sachen auf dem Tisch: Kerzen, Bücher, Zitronendrops, surrende Silbergeräte
	var ty := 1.13
	kerze(Vector3(51.9, ty, -7.0))
	kerze(Vector3(52.1, ty, -3.95))
	pr("Buecherstapel", Vector3(51.85, ty, -4.35), 0.6)
	pr("Bonbonschale", Vector3(51.6, ty, -5.0))
	pr("Tintenfass", Vector3(52.15, ty, -5.0), 2.0)
	pr("Buch_Offen", Vector3(52.1, ty, -5.55), PI / 2)
	pr("Geraet_Fuss", Vector3(51.8, ty, -6.3))
	hm_orb = pr("Geraet_Ringe", Vector3(51.8, ty + 0.22, -6.3))
	pr("Geraet_Spirale", Vector3(52.15, ty, -6.65))
	pr("Teleskop", Vector3(54.0, 0.3, -9.9), 0.8)
	pr("Globus", Vector3(50.0, 0, -9.7))
	for q in [[Vector3(54.3, 0.3, -2.2), "Geraet_Pfeife"], [Vector3(54.3, 0.3, -3.2), "Geraet_Spirale"]]:
		pr("Nachttisch", q[0], -PI / 2)
		pr(q[1], (q[0] as Vector3) + Vector3(0, 0.62, 0), 0.5)
	# Bücherregale an den Wänden
	var brng := RandomNumberGenerator.new()
	brng.seed = 77
	for side in [R.position.y + 0.25, R.end.y - 0.25]:
		var yw := 0.0 if side < -5.5 else PI
		solid(46.0, 50.0, side - 0.25, side + 0.25, 0.0, 3.2, null)
		for x in [47.0, 49.0]:
			pr("Regal_Hoch", Vector3(x, 0, side), yw, { "size": Vector3(2.05, 3.2, 0.5) })
		buecher(Vector3(48.0, 0, side) + Basis(Vector3.UP, yw) * Vector3(0, 0, 0.09), 4.0, yw, 5, brng, 0.608)
	# Porträts früherer Schulleiter (schlafen alle)
	for i in 4:
		var bild := pr("Portraet_0", Vector3(R.end.x, 3.75, R.position.y + 1.5 + i * 2.7), -PI / 2)
		for k in bild.mesh.get_surface_count():
			if bild.mesh.surface_get_material(k) == HdProps.material("Portraet0"):
				bild.set_surface_override_material(k, HdProps.material("Portraet_Schlaf"))
	# Fawkes auf seiner Stange
	pr("Vogelstange", Vector3(46.2, 0, -9.0))
	var fw := Node3D.new()
	add_child(fw)
	fw.position = Vector3(46.2, Y0 + 1.68, -9.0)
	fw.rotation.y = PI / 2
	pr("Fawkes", Vector3.ZERO, 0.0, {}, fw)
	hm_bird = fw
	# Denkarium: Steinschale mit silbrigem Schimmer
	pr("Denkarium", Vector3(46.6, 0, -1.7))
	solid(46.14, 47.06, -2.16, -1.24, 0.0, 1.05, null)
	var dl := OmniLight3D.new()
	dl.position = Vector3(46.6, Y0 + 1.35, -1.7)
	dl.light_color = Color(0.6, 0.75, 1.0)
	dl.light_energy = 0.8
	dl.omni_range = 2.6
	add_child(dl)
	# Sprechender Hut auf einem Regalbrett
	deco(Vector3(R.end.x - 0.3, 2.3, -1.4), Vector3(0.56, 0.05, 0.8), M.wood_dark)
	pr("Sprechender_Hut", Vector3(R.end.x - 0.32, 2.325, -1.4), -PI / 2)
	# Licht
	torch(Vector3(R.position.x + 0.25, 2.4, -2.0), true, 1.0)
	torch(Vector3(R.position.x + 0.25, 2.4, -9.0), false, 1.0)
	var ol := OmniLight3D.new()
	ol.position = Vector3(50.5, Y0 + 3.8, -5.5)
	ol.light_color = Color(1.0, 0.85, 0.65)
	ol.light_energy = 1.4
	ol.omni_range = 9.0
	add_child(ol)
	# Dumbledore sitzt hinter dem Schreibtisch
	_chef_setzen()
	_chef_punkt()
	_denkarium_punkt()

# Wer auf dem Schulleiterstuhl sitzt (im Sommer nach Jahr 6 wechselt das mitten im Spiel)
var _chef := ""
func _chef_setzen() -> void:
	var wer := Zeit.leiter(int(g.chapter))
	if is_instance_valid(hm_bird):          # der Phönix ging mit ihm
		hm_bird.visible = wer == "g_dumbledore"
	if wer == _chef and is_instance_valid(headmaster):
		return
	_chef = wer
	if is_instance_valid(headmaster):
		headmaster.queue_free()
	var dd: Npc = g.make_npc(wer, Vector3(53.12, Y0 + 0.3, -5.5), -PI / 2, "adult")
	dd.manual = true
	dd.rig.sit = 1.0
	dd.rig.seat_h = 0.46
	dd.rig.idle_type = "look"
	dd.look_target = g.filch
	dd.set_solid(false)
	headmaster = dd

func _chef_punkt() -> void:
	g.add_interact({ "pos": Vector3(51.0, Y0 + 0.3, -5.5), "r": 1.6, "label": func(): return "Mit %s reden" % ("Dumbledore" if Zeit.leiter(int(g.chapter)) == "g_dumbledore" else "McGonagall"), "extra": true,
		"on_done": _talk_headmaster, "cond": func(): return int(g.chapter) >= 2 })

func _denkarium_punkt() -> void:
	g.add_interact({ "pos": Vector3(47.3, Y0, -2.3), "r": 1.5, "label": func(): return "In das Denkarium schauen" if Denkarium.gesehen(g) < Denkarium.TITEL.size() else "Denkarium", "extra": true, "who": "filch",
		"on_done": _denkarium, "cond": func(): return int(g.chapter) >= 2 })

func _denkarium() -> void:
	await Denkarium.new(g).schau()
	_denkarium_punkt()

func _talk_headmaster() -> void:
	var talks := [
		[["dumbledore", "Ah, Argus. Ein Zitronendrops? Nein? Sie verpassen etwas."], ["filch", "Ich verpasse nie etwas, Schulleiter. Deshalb bin ich hier."]],
		[["dumbledore", "Mrs. Norris sieht prächtig aus. Ich vermute, die Schüler sehen das anders."], ["filch", "Die Schüler sehen gar nichts. Die sehen nur zu, dass sie wegkommen."]],
		[["filch", "Ich beantrage erneut die Erlaubnis, Schüler an den Knöcheln von der Decke zu hängen."], ["dumbledore", "Und ich lehne erneut ab, Argus. Aber Ihre Hartnäckigkeit ist bewundernswert."]],
		[["dumbledore", "Gefällt Ihnen mein Umhang? Ich finde, er braucht noch ein wenig mehr Gold."], ["filch", "Noch MEHR? Wer soll das denn polieren?!"]],
		[["dumbledore", "Zitronenbonbons?"], ["filch", "Nein. Danke."], ["dumbledore", "Ne Geleebanane … lecker."]],
		[["filch", "Schulleiter, warum redet eigentlich der Hut da oben im Regal?"], ["dumbledore", "Das ist eine gute Frage – 10 Punkte für Gryffindor!"], ["filch", "Ich bin nicht in Gryffindor."]],
		[["dumbledore", "Fawkes mag Sie, wissen Sie. Er verbrennt nur in Gegenwart von Leuten, die er mag."], ["filch", "Er hat letzte Woche meinen Besen angezündet."], ["dumbledore", "Ja. Er mag Sie SEHR."]],
	]
	if Zeit.leiter(int(g.chapter)) == "g_mcgonagall":        # neunzehn Jahre später
		talks = [
			[["mcgonagall", "Argus. Sie hätten vor elf Jahren in Pension gehen können."], ["filch", "Und wer wischt dann?"], ["mcgonagall", "… Niemand. Bleiben Sie."]],
			[["mcgonagall", "Dumbledores Porträt lässt ausrichten: Zitronendrops, zweite Schublade."], ["filch", "Er verfolgt mich."], ["mcgonagall", "Uns alle, Argus. Uns alle."]],
			[["filch", "Ich beantrage erneut die Erlaubnis, Schüler an den Knöcheln von der Decke zu hängen."], ["mcgonagall", "Abgelehnt. Außer James Potter. Den überlege ich mir."]],
			[["mcgonagall", "Mrs. Norris hat auf meinem Sessel geschlafen."], ["filch", "Sie hat Geschmack, Frau Direktor."], ["mcgonagall", "Ich weiß. Ich habe daneben geschlafen. Auf dem anderen. Kein Wort."]],
			[["mcgonagall", "Der Hut sagt, er habe Sie damals beinahe nach Hufflepuff gesteckt."], ["filch", "Der Hut soll die Klappe halten."]],
		]
	if Zeit.trauer(int(g.chapter)):
		talks = [
			[["mcgonagall", "Er hat Ihnen die Zitronendrops vermacht, Argus. Alle. Es sind elf Kisten."], ["filch", "… Ich mag die gar nicht."], ["mcgonagall", "Ich weiß. Er auch."]],
			[["filch", "Ich beantrage erneut die Erlaubnis, Schüler an den Knöcheln von der Decke zu hängen."], ["mcgonagall", "Abgelehnt, Argus."], ["filch", "Gut. Ich wollte nur, dass das jemand sagt."]],
			[["filch", "Der Vogel ist weg."], ["mcgonagall", "Ja."], ["filch", "Der hat mir drei Besen angezündet. Drei."], ["mcgonagall", "Vermissen Sie ihn?"], ["filch", "… Einer war noch gut."]],
			[["mcgonagall", "Sie müssen dieses Büro nicht jeden Tag wischen."], ["filch", "Doch."]],
		]
	await g.say(talks[hm_talks % talks.size()])
	hm_talks += 1
	_chef_punkt()

# ---------------- Werkstatt im Büro: Kessel (brauen) und Werkbank (basteln) ----------------
# Bezahlt wird mit eingelagerten konfiszierten Sachen; was man herstellt, hilft dauerhaft.
const RECIPES := {
	"brauen": [
		["schleim", "Schleimlöser", { "stinkbombe": 1, "glas": 1 }, "Wischen geht 60 % schneller."],
		["tee", "Knochentee", { "glas": 1, "quietsch": 1, "karte": 1 }, "Puste hält länger, Stürze tun nur halb so weh."],
		["wachs", "Sohlenwachs", { "glas": 1, "rakete": 1 }, "Gehen und Rennen 6 % schneller. Hinterlässt Glanz."],
	],
	"basteln": [
		["sohlen", "Filzsohlen", { "schal": 1, "riemen": 1 }, "Beim Schleichen wird Filch langsamer entdeckt."],
		["guertel", "Werkzeuggürtel", { "riemen": 1, "schachtel": 1 }, "Reparieren geht doppelt so schnell."],
		["spiegel", "Laternenspiegel", { "spiegel": 1, "zahnrad": 1 }, "Die Laterne leuchtet viel weiter."],
		["stiefel", "Eingelaufene Stiefel", { "riemen": 2, "schal": 1 }, "Gehen und Rennen 7 % schneller."],
		["federn", "Sprungfeder-Einlagen", { "zahnrad": 2, "quietsch": 1 }, "Gehen und Rennen 9 % schneller. Es quietscht nur innen."],
	],
}

func _build_workshop() -> void:
	# Kessel auf drei Füßen mit grünem Gebräu, darunter Glut
	pr("Kessel", Vector3(2.0, 0, -65.9))
	pr("Kessel_Gebraeu", Vector3(2.0, 0, -65.9))
	pr("Feuerstelle", Vector3(2.0, 0, -65.9))
	HdProps.holzfeuer(self, Vector3(2.0, Y0 + 0.08, -65.9), Vector2(0.24, 0.24), 0.36, 26)
	var fl := OmniLight3D.new()
	fl.position = Vector3(2.0, Y0 + 0.22, -65.35)
	fl.light_color = Color(1.0, 0.55, 0.22)
	fl.light_energy = 0.7
	fl.omni_range = 1.9
	add_child(fl)
	var gl := OmniLight3D.new()
	gl.position = Vector3(2.0, Y0 + 1.0, -65.9)
	gl.light_color = Color(0.5, 1.0, 0.45)
	gl.light_energy = 0.6
	gl.omni_range = 2.5
	add_child(gl)
	solid(1.55, 2.45, -66.35, -65.45, 0.0, 0.85, null)
	# Werkbank mit Schraubstock und Werkzeug
	solid(-3.3, -1.8, -60.95, -60.15, 0.0, 0.85, null)
	pr("Werkbank", Vector3(-2.55, 0, -60.55))
	_offer_station("brauen", Vector3(2.0, Y0, -65.0), "Am Kessel brauen")
	_offer_station("basteln", Vector3(-2.55, Y0, -59.8), "An der Werkbank basteln")

func _offer_station(kind: String, at: Vector3, label: String) -> void:
	g.add_interact({ "pos": at, "r": 1.3, "label": label, "extra": true, "on_done": func(): await _use_station(kind, at, label) })

# Story-Rezept am Kessel (setzt das Kapitel): { "name", "needs": {id: n}, "names": {id: Anzeigename}, "brew": Callable }
var special_brew := {}

func _have(id: String) -> int:
	return g.ruf.has_count(id) if g.get("ruf") else int(g.items.get(id, 0))

func _special_missing() -> Array:
	var miss: Array = []
	var names: Dictionary = special_brew.get("names", {})
	for id in special_brew.needs:
		var have := _have(id)
		var need := int(special_brew.needs[id])
		if have < need:
			miss.append("%s (%d/%d)" % [names.get(id, id), have, need])
	return miss

func _reicht(d: Dictionary) -> bool:
	for a in d:
		if g.art_da(a) < int(d[a]):
			return false
	return true

func _use_station(kind: String, at: Vector3, label: String) -> void:
	var opts: Array = []
	var list: Array = RECIPES[kind]
	var sp := kind == "brauen" and not special_brew.is_empty()
	if sp:
		var names: Dictionary = special_brew.get("names", {})
		opts.append({ "gibt": special_brew.needs.keys().map(func(id): return [id, names.get(id, id), int(special_brew.needs[id]), _have(id)]), "kriegt": [["trank_schulrat", special_brew.name, 1]],
			"text": "★ " + String(special_brew.name), "geht": _special_missing().is_empty() })
	for r in list:
		var da: bool = g.perks.has(r[0])
		opts.append({ "gibt": [] if da else r[2].keys().map(func(a): return [a, Funde.ARTEN[a][0], int(r[2][a]), g.art_da(a)]), "kriegt": [["laternenspiegel" if r[0] == "spiegel" else r[0], r[1], 1]],
			"text": String(r[1]) + ("  ✓" if da else ""), "geht": da or _reicht(r[2]), "satz": "%s: %s" % [r[1], r[3]] })
	var i: int = await g.choose_karten("Kessel" if kind == "brauen" else "Werkbank", "Links die Zutaten (da/nötig), rechts, was daraus wird.", opts, "Lieber nicht")
	if sp:
		if i == 0:
			var miss := _special_missing()
			if not miss.is_empty():
				g.ui.toast("Es fehlt noch: " + ", ".join(miss), 3.0)
			else:
				var cb: Callable = special_brew.brew
				special_brew = {}
				await cb.call()
			_offer_station(kind, at, label)
			return
		i -= 1
	if i >= 0 and i < list.size():
		var r: Array = list[i]
		if g.perks.has(r[0]):
			g.ui.toast("Hab ich schon. Doppelt hält nicht besser.", 2.0)
		elif not _reicht(r[2]):
			g.ui.toast("Dafür fehlt mir noch was. Es liegt genug herum in diesem Schloss – oder jemand tauscht.", 2.6)
		else:
			for a in r[2]:
				g.nimm_art(a, int(r[2][a]))
			g.perks[r[0]] = true
			if r[0] == "sohlen":
				await g.say([["filch", "Scheiß Quietscheschuhe!"]])
			g.audio.play("clank" if kind == "basteln" else "whoosh", -6.0, 0.8)
			g.ui.toast("%s fertig! %s" % [r[1], r[3]], 3.0)
	_offer_station(kind, at, label)

# Regal füllen: je konfiszierter Sache ein kleines Ding (Stinkbomben grün, Kisten, Kaugummi …)
func fill_shelf(n: int) -> void:
	for it in shelf_items:
		it.queue_free()
	shelf_items.clear()
	# es stehen genau die Sachen im Regal, die Filch wirklich gefunden hat
	var liste: Array = []
	for a in Funde.ARTEN:
		for k in g.art_da(a) - int(g.arten_dabei.get(a, 0)):
			liste.append(a)
	for i in mini(liste.size(), 40):
		var j := i % 4
		var k := i / 4
		var a: Array = Funde.ARTEN[liste[i]]
		shelf_items.append(pr(a[2], Vector3(3.62, 0.125 + j * 0.61 + Funde.fuss(a[2]) * 0.95, -66.25 + k * 0.58 + (j % 2) * 0.14), -PI / 2 + sin(i * 2.7) * 0.3, { "scale": 0.95 if a[2] != "Einmachglas" else 0.7 }))

# ---------------- Kerker ----------------
const CELL_Z := [-12.0, -6.5, -1.0, 4.5, 10.0, 15.5, 21.0]
func _build_kerker() -> void:
	shell("kerker", M.slab_dark, M.stone_dark, M.stone_dark)
	raumlicht("kerker", Color(0.3, 0.26, 0.22), 0.45)
	pr("Tonnengewoelbe", Vector3(-21.0, 0, 5.0), 0.0, { "size": Vector3(4.44, 2.2, 37.98), "mat": { "Stein_Dunkel": M.stone_dark } })
	var staebe: Array = []
	for z in CELL_Z + [-13.75, 23.75]:
		pr("Gurtbogen", Vector3(-21.0, 0, z))
	for z in CELL_Z:
		for px in [-23.24, -18.76]:
			pr("Kerkerpfeiler", Vector3(px, 0, z))
	# Zellen links (x -26..-23) und rechts (x -19..-16), Gitter zum Gang mit offener Tür
	for i in CELL_Z.size():
		var z: float = CELL_Z[i]
		for side in [[-26.0, -23.0], [-19.0, -16.0]]:
			solid(side[0], side[1], z - 0.2, z + 0.2, 0.0, 4.8, M.stone_dark)
	for i in CELL_Z.size() - 1:
		var za: float = CELL_Z[i] + 0.2
		var zb: float = CELL_Z[i + 1] - 0.2
		for gx in [-23.0, -19.0]:
			# Gitter mit Lücke (offene Zellentür) in der Mitte
			var gap0 := (za + zb) / 2.0 - 0.7
			var gap1 := (za + zb) / 2.0 + 0.7
			solid(gx - 0.08, gx + 0.08, za, gap0, 0.0, 2.6, null)
			solid(gx - 0.08, gx + 0.08, gap1, zb, 0.0, 2.6, null)
			var z := za + 0.15
			while z < zb:
				if z < gap0 or z > gap1:
					staebe.append(Transform3D(Basis(), Vector3(gx, 0, z)))
				z += 0.2
			for q in [[za, gap0], [gap1, zb]]:
				for y in [0.25, 1.3, 2.35]:
					pr("Gitterband", Vector3(gx, y, (q[0] + q[1]) / 2.0), PI / 2, { "size": Vector3(q[1] - q[0], 0.07, 0.05) })
			# aufgeschwungene Gittertür (Rahmen + Stäbe), Angel an gap1, ans Gitter geschwenkt (der Gang bleibt frei)
			var dr := Node3D.new()
			add_child(dr)
			dr.position = Vector3(gx, Y0, gap1)
			dr.rotation.y = -(PI / 2 - 0.3) if gx < -21 else -(PI / 2 + 0.3)
			pr("Gittertuer", Vector3.ZERO, 0.0, {}, dr)
	viele("Gitterstab", staebe)
	# Stroh, Pfützen, Ketten in den Zellen
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in CELL_Z.size() - 1:
		var zc: float = (CELL_Z[i] + CELL_Z[i + 1]) / 2.0
		for cx in [-24.6, -17.4]:
			var sp := Vector3(cx + rng.randf_range(-0.3, 0.3), 0.0, zc + rng.randf_range(-1.0, 1.0))
			pr("Strohhaufen", sp, rng.randf() * TAU, { "scale": rng.randf_range(0.85, 1.25) })
			pr("Stroh_Flach", sp + Vector3(rng.randf_range(-0.7, 0.7), 0, rng.randf_range(-0.8, 0.8)), rng.randf() * TAU)
			if rng.randf() < 0.4:
				pr("Eimer", Vector3(cx - signf(cx + 21.0) * -0.9, 0, zc + 1.7), rng.randf() * TAU)
			# Wandkette mit Fußfessel
			var wx: float = -25.95 if cx < -21 else -16.05
			_chain(Vector3(wx, 1.9, zc + rng.randf_range(-0.8, 0.8)), 1.0 if cx < -21 else -1.0, 6, M.iron)
	var pm := Prints.material(Prints.puddle(), Color(0.08, 0.1, 0.12, 0.7))
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	pm.roughness = 0.05
	pm.metallic_specular = 0.9
	for p in [Vector3(-21.4, 0.012, 6.0), Vector3(-20.5, 0.012, -4.0), Vector3(-21.8, 0.012, 16.0)]:
		var pu := MeshInstance3D.new()
		var pl := PlaneMesh.new()
		pl.size = Vector2(1.9, 1.5)
		pu.mesh = pl
		pu.material_override = pm
		add_child(pu)
		pu.position = p + Vector3(0, Y0, 0)
		pu.rotation.y = p.z * 0.7
	for k in 4:      # Fackeln an den Pfeilern (nicht vor den Gittern)
		torch(Vector3(-22.72, 2.1, CELL_Z[mini(k * 2, 6)]), k == 0, 1.0)
		if k < 3:
			torch(Vector3(-19.28, 2.1, CELL_Z[k * 2 + 1]), false, -1.0)
	# Treppe nach oben (Eingang) und große Tür am Südende (zum Treppenhaus)
	door_mesh(Vector3(-21.0, 0, 23.94), PI, 1.4, 2.3, "kerker")
	kerker_exit_door = door_mesh(Vector3(-21.0, 0, -13.94), 0.0, 1.8, 2.6, "kerker")
	sign_text("Zum Treppenhaus", Vector3(-21.0, 4.1, -13.85), 0.0, 30)
	# Filchs Kettenkammer (Zelle links, hinterste am Südende): Wandbrett mit blank polierten Ketten und Fesseln
	sign_text("Kettenkammer – Privat!", Vector3(-22.9, 3.0, -9.25), PI / 2, 26)
	deco(Vector3(-25.93, 2.72, -9.25), Vector3(0.14, 0.34, 4.2), HdProps.material("Holz_Dunkel"))
	for k in 7:
		pr("Wandkette_Poliert" if k % 2 else "Wandkette_Kurz", Vector3(-25.86, 2.72, -10.9 + k * 0.55), PI / 2)
	# Truhe mit Daumenschrauben, Eimer mit Öl
	pr("Truhe", Vector3(-25.45, 0, -7.4), PI / 2, { "size": Vector3(1.04, 0.65, 0.8) })
	pr("Eimer", Vector3(-24.4, 0, -10.9), 0.4)
	pr("Eimer_Wasser", Vector3(-24.4, 0, -10.9), 0.4, { "mat": { "Wasserflaeche": st.col_mat(Color(0.16, 0.1, 0.02), 0.06) } })

# Wandkette mit Schelle (dir: Richtung von der Wand weg entlang x)
func _chain(top: Vector3, dir: float, links: int, _mat: Material) -> void:
	pr("Wandkette" if links > 5 else "Wandkette_Kurz", top, dir * PI / 2)

# ---------------- Treppenhaus ----------------
# Zentrale des Schlosses: unten der Korridor-Ausgang und eine Treppe hinab zum Kerker, eine feste Treppe zum
# Absatz im Osten (y 5), von dort bewegliche Treppen über eine schwebende Insel (y 7.5) zur Westgalerie (1. Stock,
# y 10, Mädchenklo + Bibliothek) und weiter zur Nordgalerie (3. Stock, y 15). Die Treppen schwenken regelmäßig um –
# nur in Stellung 0 führen sie wohin, sonst ist das Ende mit einer Kette gesperrt.
const PIT := Rect2(8.0, -10.0, 7.0, 7.0)     # Senke zur Kerkertür (x 8..15, z -10..-3), 2.6 tief
const PIT_D := 2.6
func _build_stairs() -> void:
	var R: Rect2 = ROOMS.treppen.r
	var H: float = ROOMS.treppen.h
	var x0 := R.position.x; var x1 := R.end.x; var z0 := R.position.y; var z1 := R.end.y
	# Hülle mit Aussparung für die Senke
	solid(x0 - 0.4, PIT.position.x, z0 - 0.4, z1 + 0.4, -0.5, 0.0, M.slab)
	solid(PIT.end.x, x1 + 0.4, z0 - 0.4, z1 + 0.4, -0.5, 0.0, M.slab)
	solid(PIT.position.x, PIT.end.x, PIT.end.y, z1 + 0.4, -0.5, 0.0, M.slab)
	solid(x0 - 0.4, x0, z0, z1, -PIT_D - 0.4, H, M.stone)
	solid(x1, x1 + 0.4, z0, z1, 0.0, H, M.stone)
	solid(x0 - 0.4, x1 + 0.4, z0 - 0.4, z0, -PIT_D - 0.4, H, M.stone)
	solid(x0 - 0.4, x1 + 0.4, z1, z1 + 0.4, 0.0, H, M.stone)
	solid(x0 - 0.4, x1 + 0.4, z0 - 0.4, z1 + 0.4, H, H + 0.4, M.stone_dark)
	# Senke: Boden, Seitenwand, Stufen hinab (von z -3 nach z -7)
	solid(PIT.position.x, PIT.end.x, PIT.position.y - 0.4, PIT.end.y, -PIT_D - 0.5, -PIT_D, M.slab_dark)
	solid(PIT.end.x, PIT.end.x + 0.4, PIT.position.y, PIT.end.y, -PIT_D - 0.4, -0.5, M.stone_dark)
	for k in 8:
		var top := -PIT_D * (k + 1) / 9.0
		solid(PIT.position.x, PIT.end.x, -3.5 - 0.5 * k, -3.0 - 0.5 * k, -PIT_D, top, M.stone)
		_stufe(PIT.position.x, PIT.end.x, -3.53 - 0.5 * k, -3.0 - 0.5 * k, top)
	_rail_x(PIT.end.x - 0.05, PIT.position.y, PIT.end.y, 0.0)
	treppen_kerker_door = door_mesh(Vector3(11.5, -PIT_D, -9.94), 0.0, 1.8, 2.6, "kerker")
	sign_text("Kerker", Vector3(11.5, -PIT_D + 4.1, -9.85), 0.0, 30)
	obstbild = Kueche.gemaelde(self)
	# feste Treppe an der Südwand: vom Boden (x 19) hinauf zum Ostabsatz (x 33, y 5)
	for k in 14:
		solid(19.0 + k, 20.0 + k, -10.0, -7.5, 0.0, 5.0 * (k + 1) / 14.0, M.slab)
		_stufe(18.96 + k, 20.0 + k, -10.0, -7.44, 5.0 * (k + 1) / 14.0)
	# Galerien, Balkon und Inseln
	solid(33.0, 38.0, -10.0, 24.0, 4.6, 5.0, M.slab)            # Ostabsatz (y 5)
	solid(33.0, 38.0, 11.5, 19.5, 9.6, 10.0, M.slab)            # Ostbalkon (y 10) über dem Ostabsatz
	for k in 14:                                                  # feste Treppe an der Ostwand: Ostabsatz → Ostbalkon
		solid(35.5, 38.0, -2.5 + k, -1.5 + k, 5.0, 5.0 + 5.0 * (k + 1) / 14.0, M.slab)
		_stufe(35.44, 38.0, -2.54 + k, -1.5 + k, 5.0 + 5.0 * (k + 1) / 14.0)
	solid(8.0, 13.5, -10.0, 24.0, 9.6, 10.0, M.slab)            # Westgalerie, 1. Stock (y 10)
	solid(8.0, 38.0, 19.5, 24.0, 14.6, 15.0, M.slab)            # Nordgalerie, 3. Stock (y 15)
	for ins in INSELN:                                            # vier Inseln auf Säulen, jede auf anderer Höhe
		var c: Vector3 = ins
		solid(c.x - 2.0, c.x + 2.0, c.z - 2.0, c.z + 2.0, c.y - 0.4, c.y, M.slab)
		solid(c.x - 0.6, c.x + 0.6, c.z - 0.6, c.z + 0.6, 0.0, c.y - 0.4, null)
		pr("Tragsaeule", Vector3(c.x, 0, c.z), 0.0, { "size": Vector3(2.5, c.y - 0.4, 2.5), "mat": { "Stein_Saeule": M.stone, "Stein_Dunkel": M.stone_dark, "Stein_Trim": M.trim, "Stein_Grob": M.stone } })
		_kante(c.x - 2.0, c.x + 2.0, c.z - 2.0, c.z + 2.0, c.y)
	_kante(33.0, 38.0, -10.0, 24.0, 5.0)
	_kante(33.0, 38.0, 11.5, 19.5, 10.0)
	_kante(8.0, 13.5, -10.0, 24.0, 10.0)
	_kante(8.0, 38.0, 19.5, 24.0, 15.0)
	# Balken und Wandkonsolen tragen die Galerien
	for z in [-8.7, -4.4, 0.0, 4.4, 8.8, 13.2, 17.6, 22.0]:
		deco(Vector3(35.5, 4.45, z), Vector3(4.9, 0.3, 0.34), M.wood_dark)
		pr("Konsole", Vector3(38.0, 3.5, z), -PI / 2, { "scale": 1.0 })
		deco(Vector3(10.75, 9.45, z), Vector3(5.4, 0.3, 0.34), M.wood_dark)
		pr("Konsole", Vector3(8.0, 8.5, z), PI / 2)
	for z in [13.2, 17.6]:
		deco(Vector3(35.5, 9.45, z), Vector3(4.9, 0.3, 0.34), M.wood_dark)
		pr("Konsole", Vector3(38.0, 8.5, z), -PI / 2)
	for x in [10.0, 14.6, 19.2, 23.8, 28.4, 33.0, 36.8]:
		deco(Vector3(x, 14.45, 21.75), Vector3(0.34, 0.3, 4.4), M.wood_dark)
		pr("Konsole", Vector3(x, 13.5, 24.0), PI)
	raumlicht("treppen", Color(0.44, 0.35, 0.26), 1.15, [[Vector3(18.0, 3.4, 16.0), 3.0, 17.0], [Vector3(29.0, 3.4, 4.0), 2.6, 16.0], [Vector3(18.0, 9.0, -4.0), 3.0, 17.0], [Vector3(29.5, 9.5, 14.0), 2.8, 16.0],
		[Vector3(18.0, 16.0, 4.0), 3.6, 20.0], [Vector3(30.0, 16.5, 8.0), 3.2, 19.0]])
	# zwei schwere Kronleuchter hoch über dem Schacht
	for p in [Vector3(18.0, 19.6, -1.5), Vector3(29.5, 19.6, -1.5), Vector3(15.5, 30.4, 14.0), Vector3(27.5, 30.4, 14.5)]:
		pr("Kronleuchter", p, 0.0, { "scale": 3.2 })
		if H - p.y > 1.0:
			_haengekette(p + Vector3(0, -0.1, 0), H)
		var kf: Array = []
		for k in 6:
			var a := TAU * k / 6.0
			kf.append(p + Vector3(cos(a) * 0.4 * 3.2, Y0 - 0.43 * 3.2, sin(a) * 0.4 * 3.2))
		HdProps.flammen(self, kf, 0.75, 0.0, [], 0.16)
	# Deckenbalken und Wandgesimse
	for k in 7:
		deco(Vector3(12.0 + k * 3.7, H - 0.25, 7.0), Vector3(0.45, 0.5, 34.0), M.wood_dark)
	for y in [H - 0.35]:
		for sx in [x0 + 0.1, x1 - 0.1]:
			deco(Vector3(sx, y, 7.0), Vector3(0.2, 0.7, 34.0), M.trim)
		for sz in [z0 + 0.1, z1 - 0.1]:
			deco(Vector3(23.0, y, sz), Vector3(30.0, 0.7, 0.2), M.trim)
	# Geländer (mit Kollision) an den offenen Kanten, Lücken für die Treppen
	_rail_x(33.0, -7.5, 4.6, 5.0); _rail_x(33.0, 10.0, 11.5, 5.0); _rail_x(33.0, 19.5, 24.0, 5.0)
	_rail_x(33.0, 11.5, 12.0, 10.0); _rail_x(33.0, 14.5, 19.5, 10.0); _rail_z(11.5, 33.0, 35.5, 10.0)
	_rail_x(35.5, -2.5, 11.5, 5.0)
	for i in INSELN.size():      # Geländer mit Lücken an den Seiten, an denen Treppen anlegen (O, W, S, N)
		var c: Vector3 = INSELN[i]
		for sd in 4:
			var lk: bool = INSEL_LUECKEN[i][sd]
			for h in ([[-2.0, -1.1], [1.1, 2.0]] if lk else [[-2.0, 2.0]]):
				if sd < 2:
					_rail_x(c.x + (2.0 if sd == 0 else -2.0), c.z + h[0], c.z + h[1], c.y)
				else:
					_rail_z(c.z + (2.0 if sd == 2 else -2.0), c.x + h[0], c.x + h[1], c.y)
	_rail_x(13.5, -10.0, 5.2, 10.0); _rail_x(13.5, 10.0, 12.0, 10.0); _rail_x(13.5, 14.5, 19.5, 10.0)
	_rail_z(19.5, 10.5, 21.6, 15.0); _rail_z(19.5, 24.9, 27.9, 15.0); _rail_z(19.5, 30.1, 38.0, 15.0)
	_turm()
	# Türen: Korridor (unten West), Besenkammer (Ostabsatz), Pokalzimmer (Ostbalkon), Mädchenklo + Bibliothek (Westgalerie),
	# Verbotener Korridor + Astronomieturm (Nordgalerie)
	door_mesh(Vector3(8.06, 0, 15.0), PI / 2, 1.3, 2.3, "korridor")
	sign_text("Korridor", Vector3(8.2, 2.9, 15.0), PI / 2, 30)
	door_mesh(Vector3(37.94, 5.0, 16.0), -PI / 2, 0.9, 1.9, "besen")
	sign_text("Besenkammer", Vector3(37.8, 7.48, 16.0), -PI / 2, 26)
	door_mesh(Vector3(37.94, 10.0, 16.5), -PI / 2, 1.3, 2.3, "pokal")
	sign_text("Pokalzimmer", Vector3(37.8, 12.9, 16.5), -PI / 2, 26)
	door_mesh(Vector3(8.06, 10.0, 6.0), PI / 2, 1.3, 2.3, "klo")
	sign_text("1. Stock · Mädchentoilette", Vector3(8.2, 12.9, 6.0), PI / 2, 28)
	door_mesh(Vector3(8.06, 10.0, -4.0), PI / 2, 1.6, 2.6, "bibliothek")
	sign_text("Bibliothek", Vector3(8.2, 13.2, -4.0), PI / 2, 30)
	door_mesh(Vector3(28.0, 15.0, 23.94), PI, 1.6, 2.6, "verboten")
	sign_text("3. Stock – Betreten verboten!", Vector3(28.0, 18.95, 23.85), PI, 28)
	door_mesh(Vector3(34.0, 15.0, 23.94), PI, 1.3, 2.3, "astro")
	sign_text("Astronomieturm", Vector3(34.0, 17.9, 23.85), PI, 28)
	door_mesh(Vector3(12.6, 20.0, -9.94), 0.0, 1.3, 2.3, "treppen")
	sign_text("Uhrenturm", Vector3(12.6, 22.9, -9.85), 0.0, 28)
	# Porträts dicht an dicht in wildem Durcheinander (große zuerst, kleine füllen die Lücken) – aber nie über
	# Fackeln, Türen, Konsolen oder Galerieböden. Jede Fläche: [Wand, u von, u bis, y von, y bis], u = z bzw. x
	var rng := RandomNumberGenerator.new()
	rng.seed = 1693
	bilder_treppen.clear()
	var zu := { "w": [Rect2(13.9, 0, 2.2, 3.5), Rect2(9.4, 1.6, 1.2, 2.4), Rect2(4.6, 10, 2.8, 3.4), Rect2(-5.4, 10, 2.8, 3.7), Rect2(0.4, 11.6, 1.2, 2.4), Rect2(13.4, 11.6, 1.2, 2.4)],
		"o": [Rect2(-10.0, 5, 4.6, 6.0), Rect2(-6.6, 1.6, 1.2, 2.4), Rect2(-6.6, 6.6, 1.2, 2.4), Rect2(15.2, 5, 1.6, 2.9), Rect2(15.4, 10, 2.2, 3.4), Rect2(20.6, 14.8, 3.0, 3.4)],
		"n": [Rect2(26.6, 15, 2.8, 4.4), Rect2(32.8, 15, 2.4, 3.4), Rect2(19.4, 16.6, 1.2, 2.4), Rect2(29.4, 16.6, 1.2, 2.4)],
		"s": [Rect2(8.0, -3, 7.6, 5.2), Rect2(24.4, 3.1, 1.2, 2.4)] }
	for z in [-8.7, -4.4, 0.0, 4.4, 8.8, 13.2, 17.6, 22.0]:
		zu.w.append(Rect2(z - 0.32, 8.4, 0.64, 1.6))
		zu.o.append(Rect2(z - 0.32, 3.4, 0.64, 1.6))
		if z > 12.0 and z < 18.0:
			zu.o.append(Rect2(z - 0.32, 8.4, 0.64, 1.6))
	for x in [10.0, 14.6, 19.2, 23.8, 28.4, 33.0, 36.8]:
		zu.n.append(Rect2(x - 0.32, 13.4, 0.64, 1.6))
	for k in 14:          # Wandstücke hinter den festen Treppen
		zu.o.append(Rect2(-2.5 + k, 5.0, 1.0, 5.0 * (k + 1) / 14.0 + 1.0))
		zu.s.append(Rect2(19.0 + k, 0.0, 1.0, 5.0 * (k + 1) / 14.0 + 1.0))
	for fl in [["w", -2.6, 23.6, 1.15, 9.3], ["w", -9.6, -2.6, 2.4, 9.3], ["w", -9.6, 23.6, 11.2, 16.6], ["o", -9.0, 23.6, 1.15, 4.3], ["o", -9.6, 23.6, 6.2, 9.3], ["o", -9.6, 23.6, 11.2, 16.6],
			["n", 8.4, 37.6, 1.15, 14.2], ["n", 8.4, 37.6, 16.2, 18.2], ["s", 8.4, 37.6, 2.4, 9.3], ["s", 14.0, 32.6, 9.3, 16.6]]:
		_haenge(rng, fl, zu[fl[0]])
	_turm_sperren(zu)
	for fl in [["w", -9.6, 23.6, 17.0, 30.2], ["o", -9.6, 23.6, 17.0, 30.2], ["n", 8.4, 37.6, 19.4, 30.2], ["s", 8.4, 37.6, 17.0, 30.2]]:
		_haenge(rng, fl, zu[fl[0]], 0.7)
	viele("Portraet_0", bilder_treppen)
	_rail_flush()
	for p in [Vector3(8.25, 2.5, 10.0), Vector3(37.75, 2.5, -6.0), Vector3(37.75, 7.5, -5.2), Vector3(8.25, 12.5, 1.0), Vector3(8.25, 12.5, 14.0),
			Vector3(20.0, 17.5, 23.75), Vector3(30.0, 17.5, 23.75), Vector3(14.0, 1.5, -9.75), Vector3(25.0, 4.0, -9.75)]:
		torch(p, false, 1.0 if p.x > 30.0 else (-1.0 if p.x < 9.0 else 0.0))
	# bewegliche Treppen – jede liegt in JEDER Stellung an einem Absatz an (wie im Film), wohin es als Nächstes geht, weiß keiner:
	# R1 Ostabsatz → A / B / D, R2 Westgalerie → A / B / C, R3 Nordgalerie → Westgalerie / Ostbalkon / A, R4 Insel D → C / A
	var A: Vector3 = INSELN[0]
	var B: Vector3 = INSELN[1]
	var C: Vector3 = INSELN[2]
	var D: Vector3 = INSELN[3]
	_make_ramp(Vector3(33.3, 5.0, 8.5), [A + Vector3(1.7, 0, 0), B + Vector3(1.7, 0, 0), D + Vector3(0.3, 0, 1.7)], 8.0, 0.0, 2.6)
	_make_ramp(Vector3(13.2, 10.0, 8.5), [A + Vector3(-1.7, 0, 0), B + Vector3(-1.7, 0, 0), C + Vector3(-0.3, 0, 1.7)], 9.5, 3.0, 2.6)
	_make_ramp(Vector3(23.25, 15.0, 19.8), [Vector3(13.1, 10.0, 13.2), Vector3(33.4, 10.0, 13.2), A + Vector3(0, 0, 1.7)], 11.0, 6.0, 3.0)
	_make_ramp(D + Vector3(-1.7, 0, 0), [C + Vector3(1.7, 0, 0), A + Vector3(0, 0, -1.7)], 8.5, 2.0, 2.6)
	_make_ramp(Vector3(24.5, 20.0, -6.3), [INSEL_F + Vector3(0, 0, -1.7), INSEL_E + Vector3(0, 0, -1.7)], 9.0, 1.0, 2.6)
	_make_ramp(Vector3(29.0, 15.0, 19.8), [INSEL_E + Vector3(0, 0, 1.7), INSEL_F + Vector3(0, 0, 1.7)], 10.0, 4.0, 2.8)
	_make_ramp(Vector3(33.3, 25.0, 14.0), [INSEL_E + Vector3(1.7, 0, 0), INSEL_F + Vector3(0, 0, 1.7)], 9.5, 7.0, 2.8)

# ---- Turmgeschoss: Südgalerie (y 20, Gryffindor) und Turmgalerie (y 25, Ravenclaw), zwei Hängeinseln, drei weitere wandernde Treppen.
# Feste Wege gibt es überallhin; wer abkürzen will, nimmt die wandernden Treppen oder (nur Hausmeister) den Lastenaufzug.
const INSEL_E := Vector3(20, 22.8, 5)
const INSEL_F := Vector3(29, 19.4, 4.5)
func _turm() -> void:
	solid(8.0, 38.0, -10.0, -6.0, 19.6, 20.0, M.slab)
	solid(8.0, 10.5, -6.0, 5.5, 19.6, 20.0, M.slab)
	solid(33.0, 38.0, 8.0, 24.0, 24.6, 25.0, M.slab)
	for k in 14:          # Westwand: Nordgalerie (15) → Südgalerie (20) · Ostwand: Südgalerie (20) → Turmgalerie (25)
		var t := 5.0 * (k + 1) / 14.0
		solid(8.0, 10.5, 18.5 - k, 19.5 - k, 15.0 + t - 0.62, 15.0 + t, M.slab)
		_stufe(8.0, 10.54, 18.5 - k, 19.54 - k, 15.0 + t)
		solid(35.5, 38.0, -6.0 + k, -5.0 + k, 20.0 + t - 0.62, 20.0 + t, M.slab)
		_stufe(35.46, 38.0, -6.04 + k, -5.0 + k, 20.0 + t)
		for q in [[10.5, 19.0 - k, 15.0 + t], [35.5, -5.5 + k, 20.0 + t]]:          # Geländer steigt Stufe für Stufe mit
			castle.add_box_collider({ "minX": q[0] - 0.06, "maxX": q[0] + 0.06, "minZ": q[1] - 0.5, "maxZ": q[1] + 0.5, "top": Y0 + q[2] + 1.1, "bottom": Y0 + q[2] - 0.6 }, true, 5)
	_rail_schraeg(Vector3(10.5, 15.0, 19.5), Vector3(10.5, 20.0, 5.5))
	_rail_schraeg(Vector3(35.5, 20.0, -6.0), Vector3(35.5, 25.0, 8.0))
	_kante(8.0, 38.0, -10.0, -6.0, 20.0)
	_kante(8.0, 10.5, -6.0, 5.5, 20.0)
	_kante(33.0, 38.0, 8.0, 24.0, 25.0)
	for x in [10.0, 14.6, 19.2, 23.8, 28.4, 33.0, 36.8]:
		deco(Vector3(x, 19.45, -8.0), Vector3(0.34, 0.3, 3.9), M.wood_dark)
		pr("Konsole", Vector3(x, 18.5, -10.0), 0.0)
	for z in [-3.0, 1.0, 5.0]:
		deco(Vector3(9.25, 19.45, z), Vector3(2.4, 0.3, 0.34), M.wood_dark)
		pr("Konsole", Vector3(8.0, 18.5, z), PI / 2)
	for z in [9.2, 13.2, 17.6, 22.0]:
		deco(Vector3(35.5, 24.45, z), Vector3(4.9, 0.3, 0.34), M.wood_dark)
		pr("Konsole", Vector3(38.0, 23.5, z), -PI / 2)
	# Geländer
	_rail_z(-6.0, 10.5, 23.4, 20.0); _rail_z(-6.0, 25.6, 35.5, 20.0); _rail_x(10.5, -6.0, 5.5, 20.0)
	_rail_x(33.0, 8.0, 12.9, 25.0); _rail_x(33.0, 15.1, 24.0, 25.0); _rail_z(8.0, 33.0, 35.5, 25.0)
	# Hängeinseln an Ketten
	for ins in [[INSEL_E, [true, false, true, true]], [INSEL_F, [false, false, true, true]]]:
		var c: Vector3 = ins[0]
		solid(c.x - 2.0, c.x + 2.0, c.z - 2.0, c.z + 2.0, c.y - 0.4, c.y, M.slab)
		_kante(c.x - 2.0, c.x + 2.0, c.z - 2.0, c.z + 2.0, c.y)
		for ex in [-1.88, 1.88]:
			for ez in [-1.88, 1.88]:
				_haengekette(c + Vector3(ex, -0.1, ez), float(ROOMS.treppen.h))
		for sd in 4:
			for h in ([[-2.0, -1.1], [1.1, 2.0]] if ins[1][sd] else [[-2.0, 2.0]]):
				if sd < 2:
					_rail_x(c.x + (2.0 if sd == 0 else -2.0), c.z + h[0], c.z + h[1], c.y)
				else:
					_rail_z(c.z + (2.0 if sd == 2 else -2.0), c.x + h[0], c.x + h[1], c.y)
	for p in [Vector3(8.25, 22.5, -2.0), Vector3(18.0, 22.5, -9.75), Vector3(28.0, 22.5, -9.75), Vector3(37.75, 27.5, 12.0), Vector3(37.75, 27.5, 20.0)]:
		torch(p, false, 1.0 if p.x > 30.0 and p.z > 0.0 else (-1.0 if p.x < 9.0 else 0.0))
	for f in [[Vector3(18.0, 25.0, -2.0), 3.0, 18.0], [Vector3(30.0, 27.5, 12.0), 3.0, 18.0], [Vector3(17.0, 25.0, 14.0), 2.4, 17.0]]:
		var ol := OmniLight3D.new()
		ol.position = (f[0] as Vector3) + Vector3(0, Y0, 0)
		ol.light_color = Color(1.0, 0.74, 0.46)
		ol.light_energy = f[1]
		ol.omni_range = f[2]
		ol.light_specular = 0.15
		add_child(ol)

func _turm_sperren(zu: Dictionary) -> void:
	zu.s.append(Rect2(8.0, 18.2, 30.0, 2.9)); zu.s.append(Rect2(11.4, 20.0, 2.4, 3.4)); zu.s.append(Rect2(21.2, 20.0, 3.6, 4.4)); zu.s.append(Rect2(17.4, 21.6, 1.2, 2.4)); zu.s.append(Rect2(27.4, 21.6, 1.2, 2.4))
	zu.w.append(Rect2(-10.0, 18.2, 15.7, 2.9)); zu.w.append(Rect2(-2.6, 21.6, 1.2, 2.4))
	zu.o.append(Rect2(-10.0, 19.3, 4.2, 1.8)); zu.o.append(Rect2(7.6, 23.2, 16.4, 2.9)); zu.o.append(Rect2(11.4, 26.6, 1.2, 2.4)); zu.o.append(Rect2(19.4, 26.6, 1.2, 2.4)); zu.o.append(Rect2(14.4, 25.0, 3.2, 4.0))
	zu.n.append(Rect2(32.6, 24.2, 5.4, 1.9)); zu.n.append(Rect2(35.0, 25.0, 2.6, 3.6))
	for y in [0.0, 5.0, 15.0]:                                   # Türen des Lastenaufzugs
		zu.n.append(Rect2(35.0, y, 2.6, 3.4))
	for k in 14:
		var t := 5.0 * (k + 1) / 14.0
		zu.w.append(Rect2(18.5 - k, 14.2 + t, 1.0, 2.0)); zu.o.append(Rect2(-6.0 + k, 19.2 + t, 1.0, 2.0))

# Kette von der Decke (oben = Deckenhöhe) bis zum Punkt p
func _haengekette(p: Vector3, oben: float) -> void:
	var n := int((oben - p.y) / 0.22)
	for k in n:
		_kett.append(Transform3D(Basis(Vector3.UP, PI / 2 if k % 2 else 0.0) * Basis(Vector3.BACK, PI / 2) * Basis.from_scale(Vector3.ONE * 2.2), p + Vector3(0, 0.22 * k + 0.1, 0)))

var _kett: Array = []

# schräges Geländer an einer Treppe (Stäbe senkrecht); Kollision macht die Treppe selbst
func _rail_schraeg(a: Vector3, b: Vector3) -> void:
	var d := b - a
	var l := d.length()
	var eben := Vector2(d.x, d.z).length()
	var bas := Basis(Vector3.UP, -atan2(d.z, d.x)) * Basis(Vector3.BACK, atan2(d.y, eben))
	_lauf.append(Transform3D(bas * Basis.from_scale(Vector3(l, 1.0, 1.0)), (a + b) / 2.0 + Vector3(0, 1.15, 0)))
	var gerade := Basis(Vector3.UP, -atan2(d.z, d.x))
	for k in 5:
		_pfo.append(Transform3D(gerade, a + d * clampf(k / 4.0, 0.02, 0.98) + Vector3(0, 0.17, 0)))
	for k in range(1, 56):
		if k % 14 != 0:
			_bal.append(Transform3D(gerade, a + d * (k / 56.0) + Vector3(0, 0.2, 0)))

const INSELN := [Vector3(24, 7.5, 4), Vector3(24, 6.3, 13), Vector3(19.5, 11.6, -4.6), Vector3(29, 8.8, -4.6)]
const INSEL_LUECKEN := [[true, true, true, true], [true, true, false, false], [true, false, true, false], [false, true, true, false]]

var bilder_treppen: Array = []      # Transform3D aller Bilder im Treppenhaus
func _haenge(rng: RandomNumberGenerator, fl: Array, zu: Array, dicht := 1.0) -> void:
	var fertig: Array = []
	var flaeche: float = (fl[2] - fl[1]) * (fl[4] - fl[3])
	for stufe in [[1.75, 0.035], [1.3, 0.09], [0.95, 0.22], [0.68, 0.35], [0.5, 0.4]]:
		var soll := int(ceilf(flaeche * float(stufe[1]) * 0.75 * dicht))
		for versuch in soll * 7:
			if soll <= 0:
				break
			var gr: float = stufe[0] * rng.randf_range(0.88, 1.12)
			var quer: float = rng.randf_range(0.92, 1.12)
			var w: float = 1.0 * gr * quer
			var h: float = 1.36 * gr / quer
			var liegend := rng.randf() < 0.45          # Querformat: Landschaft
			if liegend:
				var tausch := w
				w = h
				h = tausch
			if w > fl[2] - fl[1] or h > fl[4] - fl[3]:
				break
			var r := Rect2(rng.randf_range(fl[1], fl[2] - w), rng.randf_range(fl[3], fl[4] - h), w, h)
			var eng := r.grow(rng.randf_range(0.05, 0.13))
			var ok := true
			for q: Rect2 in zu + fertig:
				if q.intersects(eng):
					ok = false
					break
			if not ok:
				continue
			fertig.append(r)
			soll -= 1
			var u := r.position.x + w / 2.0
			var y := r.position.y + h * 0.48
			var wand: Array = { "w": [Vector3(8.0, y, u), PI / 2], "o": [Vector3(38.0, y, u), -PI / 2], "n": [Vector3(u, y, 24.0), PI], "s": [Vector3(u, y, -10.0), 0.0] }[fl[0]]
			var bas := Basis(Vector3.UP, wand[1]) * Basis(Vector3.BACK, rng.randfn(0.0, 0.012) + (PI / 2 if liegend else 0.0)) * Basis.from_scale(Vector3(gr * quer, gr / quer, gr))
			bilder_treppen.append(Transform3D(bas, wand[0]))

# Trittstufe mit vorstehender Kante, Steinkante um eine Galerie
func _stufe(x0: float, x1: float, z0: float, z1: float, top: float) -> void:
	deco(Vector3((x0 + x1) / 2.0, top - 0.025, (z0 + z1) / 2.0), Vector3(x1 - x0, 0.062, z1 - z0), M.tritt)

func _kante(x0: float, x1: float, z0: float, z1: float, y: float) -> void:
	var c := Vector2((x0 + x1) / 2.0, (z0 + z1) / 2.0)
	for q in [[y - 0.09, 0.19, 0.08], [y - 0.31, 0.2, 0.04]]:
		for sx in [x0 - q[2] / 2.0, x1 + q[2] / 2.0]:
			if sx > 8.2 and sx < 37.8:
				deco(Vector3(sx, q[0], c.y), Vector3(q[2], q[1], z1 - z0 + q[2] * 2.0), M.trim)
		for sz in [z0 - q[2] / 2.0, z1 + q[2] / 2.0]:
			if sz > -9.8 and sz < 23.8:
				deco(Vector3(c.x, q[0], sz), Vector3(x1 - x0, q[1], q[2]), M.trim)

# Geländer: gedrechselte Stäbe, Pfosten mit Messingknauf, Handlauf (gesammelt, am Ende je eine MultiMesh)
var _bal: Array = []
var _pfo: Array = []
var _lauf: Array = []
func _rail(a: Vector3, b: Vector3) -> void:
	var d := b - a
	var l := d.length()
	var bas := Basis(Vector3.UP, -atan2(d.z, d.x))
	_lauf.append(Transform3D(bas * Basis.from_scale(Vector3(l, 1.0, 1.0)), (a + b) / 2.0 + Vector3(0, 0.965, 0)))
	_lauf.append(Transform3D(bas * Basis.from_scale(Vector3(l, 0.8, 0.8)), (a + b) / 2.0 + Vector3(0, 0.03, 0)))
	var np := maxi(1, roundi(l / 3.4))
	for k in np + 1:
		_pfo.append(Transform3D(bas, a + d * clampf(float(k) / np, 0.06 / maxf(l, 0.2), 1.0 - 0.06 / maxf(l, 0.2))))
	var n := int(l / 0.23)
	for k in range(1, n):
		var t := float(k) / n
		if absf(t * np - roundf(t * np)) * l / np > 0.14:
			_bal.append(Transform3D(bas, a + d * t + Vector3(0, 0.03, 0)))

func _rail_flush() -> void:
	viele("Baluster", _bal)
	viele("Gelaenderpfosten", _pfo)
	viele("Handlauf", _lauf)
	viele("Kettenglied", _kett)
	_kett = []
	_bal = []; _pfo = []; _lauf = []

func _rail_x(x: float, za: float, zb: float, y: float) -> void:
	if zb - za < 0.05:
		return
	castle.add_box_collider({ "minX": x - 0.06, "maxX": x + 0.06, "minZ": za, "maxZ": zb, "top": Y0 + y + 1.1, "bottom": Y0 + y }, true, 5)
	_rail(Vector3(x, y, za), Vector3(x, y, zb))

func _rail_z(z: float, xa: float, xb: float, y: float) -> void:
	if xb - xa < 0.05:
		return
	castle.add_box_collider({ "minX": xa, "maxX": xb, "minZ": z - 0.06, "maxZ": z + 0.06, "top": Y0 + y + 1.1, "bottom": Y0 + y }, true, 5)
	_rail(Vector3(xa, y, z), Vector3(xb, y, z))

# Bewegliche Treppe: Drehpunkt an einem Absatz; sie verläuft in lokaler -x-Richtung und steigt/fällt um `rise`.
# Jede Stellung (tips: Zielpunkte xz) liegt an einem Absatz an; nur während des Schwenkens sperrt eine Kette das Ende.
# Wer darauf steht, fährt mit.
# tips = Landepunkte (Weltkoordinaten, y relativ zum Boden der Halle). Jede Treppe kann sich strecken, steiler oder
# flacher werden: Länge, Steigung und Drehung wandern beim Schwenken gemeinsam zum neuen Ziel.
func _make_ramp(pivot: Vector3, tips: Array, period: float, t0: float, swing: float) -> Dictionary:
	var ziele: Array = []         # [Drehung, Länge, Höhe]
	var lmax := 0.0
	for tp: Vector3 in tips:
		var d := Vector2(tp.x - pivot.x, tp.z - pivot.z)
		var yw := atan2(d.y, -d.x)        # lokal -x -> (-cos y, sin y)
		if not ziele.is_empty():
			yw = ziele[-1][0] + wrapf(yw - float(ziele[-1][0]), -PI, PI)
		ziele.append([yw, d.length(), tp.y - pivot.y])
		lmax = maxf(lmax, d.length())
	var body := AnimatableBody3D.new()
	body.collision_layer = 5
	body.sync_to_physics = false
	add_child(body)
	body.position = pivot + Vector3(0, Y0, 0)
	# bewegliche Treppe: Textur am Körper festmachen (Welt-Triplanar würde beim Drehen über die Stufen „schwimmen“)
	if not M.has("stone_ramp"):
		for key in ["stone", "stone_dark", "wood_dark", "trim", "tritt", "slab"]:
			M[key + "_ramp"] = HdMat.local(M[key])
	var r := { "body": body, "ziele": ziele, "yaws": ziele.map(func(z): return z[0]), "i": 0, "t": t0, "period": period, "turning": false, "swing": swing,
		"L": ziele[0][1], "rise": ziele[0][2], "n": int(lmax / 0.5), "stufen": [], "tritte": [], "lauf": [], "bal": [], "pf": [], "rc": [], "von": ziele[0], "k": 1.0, "marken": [] }
	r["col"] = CollisionShape3D.new()
	r.col.shape = BoxShape3D.new()
	body.add_child(r.col)
	for k in r.n:
		r.stufen.append(deco(Vector3.ZERO, Vector3(0.5, 0.42, 1.6), M.slab_ramp, body))
		r.tritte.append(deco(Vector3.ZERO, Vector3(0.52, 0.05, 1.66), M.tritt_ramp, body))
	r["wange"] = deco(Vector3.ZERO, Vector3(8.0, 0.25, 1.4), M.stone_dark_ramp, body)
	for sd in [-0.85, 0.85]:
		r.lauf.append(pr("Handlauf", Vector3(0, 0, sd), 0.0, {}, body))
		var xf: Array = []
		for k in int((lmax - 1.4) / 0.25):
			xf.append(Transform3D(Basis(), Vector3(0, 0, sd)))
		r.bal.append(HdProps.viele(body, "Baluster", xf))
		for e in 2:
			r.pf.append(pr("Gelaenderpfosten", Vector3(0, 0, sd), 0.0, {}, body))
		var rc := CollisionShape3D.new()
		rc.shape = BoxShape3D.new()
		body.add_child(rc)
		r.rc.append(rc)
	# Sperrkette am Ende (nur während des Schwenkens)
	var gate := CollisionShape3D.new()
	var gs := BoxShape3D.new()
	gs.size = Vector3(0.12, 1.4, 1.7)
	gate.shape = gs
	body.add_child(gate)
	var gv := Node3D.new()
	body.add_child(gv)
	# zwei durchhängende Ketten aus echten Gliedern
	var kx := []
	for reihe in 2:
		for k in 15:
			var u := (k - 7) / 7.0
			var bas := Basis(Vector3.UP, PI / 2) * Basis(Vector3.BACK, u * -0.22) * Basis(Vector3.RIGHT, PI / 2 if k % 2 else 0.0)
			kx.append(Transform3D(bas, Vector3(0, 0.9 - reihe * 0.42 - 0.13 * (1.0 - u * u), u * 0.8)))
	HdProps.viele(gv, "Kettenglied", kx)
	r["gate"] = gate
	r["gate_vis"] = gv
	ramps.append(r)
	_set_ramp(r, 0, true)
	return r

# Treppe in die Form (Länge L, Höhe rise) bringen
func _ramp_form(r: Dictionary, L: float, rise: float) -> void:
	r.L = L
	r.rise = rise
	var ang := atan2(rise, L)
	var len3 := sqrt(L * L + rise * rise)
	var ar := absf(rise)
	var n: int = r.n
	(r.col.shape as BoxShape3D).size = Vector3(len3 + 0.3, 0.3, 1.6)
	r.col.position = Vector3(-L / 2.0, rise / 2.0 - 0.15, 0)
	r.col.rotation.z = -ang
	for k in n:
		var f := (k + 0.5) / n
		var st_: Node3D = r.stufen[k]
		st_.position = Vector3(-L * f, rise * f - 0.12, 0)
		st_.scale = Vector3((L / n + 0.03) / 0.5, (0.26 + ar / n) / 0.42, 1.0)
		var tr: Node3D = r.tritte[k]
		tr.position = Vector3(-L * f, rise * f + ar / n / 2.0 - 0.018, 0)
		tr.scale.x = (L / n + 0.05) / 0.52
	r.wange.position = Vector3(-L / 2.0, rise / 2.0 - 0.45, 0)
	r.wange.rotation.z = -ang
	r.wange.scale.x = len3 / 8.0
	var kk := (L - 1.4) / L      # Geländer an beiden Enden 0,7 m kürzer: schräger Einstieg bleibt nicht am Pfosten hängen
	for s in 2:
		var sd := -0.85 if s == 0 else 0.85
		var hl: Node3D = r.lauf[s]
		hl.transform = Transform3D(Basis(Vector3.BACK, -ang) * Basis.from_scale(Vector3(len3 * kk, 1, 1)), Vector3(-L / 2.0, rise / 2.0 + 0.95, sd))
		var mm: MultiMesh = (r.bal[s] as MultiMeshInstance3D).multimesh
		var m := mm.instance_count
		for k in m:
			var f2 := (0.7 + L * kk * (k + 1.0) / (m + 1.0)) / L
			mm.set_instance_transform(k, Transform3D(Basis(), Vector3(-L * f2, rise * f2 + 0.02, sd)))
		for e in 2:
			var f3 := 0.7 / L if e == 0 else 1.0 - 0.7 / L
			r.pf[s * 2 + e].position = Vector3(-L * f3, rise * f3, sd)
		var rc: CollisionShape3D = r.rc[s]
		(rc.shape as BoxShape3D).size = Vector3(len3 - 1.4, 1.2, 0.08)
		rc.position = Vector3(-L / 2.0, rise / 2.0 + 0.5, sd)
		rc.rotation.z = -ang
	r.gate.position = Vector3(-L + 0.25, rise + 0.7, 0)
	r.gate_vis.position = Vector3(-L + 0.25, rise, 0)
	for mk in r.marken:          # Fußspuren kleben auf den Stufen
		if is_instance_valid(mk[0]):
			mk[0].position = ramp_local(r, mk[1]) + mk[2]

# Punkt auf der Treppenoberfläche (f = 0 Drehpunkt … 1 Ende), lokal zum Treppenkörper
func ramp_local(r: Dictionary, f: float) -> Vector3:
	return Vector3(-r.L * f, r.rise * f + absf(r.rise) / (2.0 * r.n) + 0.02, 0)

# Wo liegt die Treppe gerade an? (Weltposition der Spitze in Stellung i)
func ramp_tip(r: Dictionary, i: int) -> Vector3:
	var z: Array = r.ziele[i]
	return r.body.global_position + Vector3(-cos(z[0]) * z[1], z[2], sin(z[0]) * z[1])

func _set_ramp(r: Dictionary, i: int, instant := false) -> void:
	r.von = [r.body.rotation.y, r.L, r.rise]
	r.i = i
	if instant:
		r.body.rotation.y = r.ziele[i][0]
		_ramp_form(r, r.ziele[i][1], r.ziele[i][2])
		r.gate.disabled = true
		r.gate_vis.visible = false
		r.turning = false
		r.k = 1.0
		return
	r.turning = true
	r.k = 0.0
	r.gate.disabled = false
	r.gate_vis.visible = true
	if g and g.filch:
		# Steinmahlen, nur hörbar in der Nähe (früher überall als „Ding“)
		var dd: float = g.filch.global_position.distance_to(r.body.global_position)
		if dd < 30.0:
			g.audio.play("whoosh", -14.0 - dd * 0.5, 0.35)

func _physics_process(dt: float) -> void:
	for r in ramps:
		if not r.turning:
			continue
		var weg: float = maxf(absf(r.ziele[r.i][0] - r.von[0]), 0.5)
		r.k = minf(1.0, r.k + dt / (r.swing * (0.7 + 0.45 * weg)))
		var k: float = 0.5 - 0.5 * cos(r.k * PI)
		r.body.rotation.y = lerpf(r.von[0], r.ziele[r.i][0], k)
		_ramp_form(r, lerpf(r.von[1], r.ziele[r.i][1], k), lerpf(r.von[2], r.ziele[r.i][2], k))
		if r.k >= 1.0:
			r.turning = false
			r.gate.disabled = true
			r.gate_vis.visible = false
			r.t = 0.0

# nächstes Ziel: zufällig, aber nie zweimal dasselbe und nie dorthin, wo schon eine andere Treppe anlegt
func _ramp_weiter(r: Dictionary) -> int:
	var frei: Array = []
	for i in r.ziele.size():
		if i == r.i:
			continue
		var tp := ramp_tip(r, i)
		var ok := true
		for q in ramps:
			if q != r and ramp_tip(q, q.i).distance_to(tp) < 2.0:
				ok = false
		if ok:
			frei.append(i)
	return frei.pick_random() if not frei.is_empty() else int(r.i)

func _on_ramp(r: Dictionary) -> bool:
	if g == null or g.active == null:
		return false
	for a in [g.filch, g.cat]:
		var lp: Vector3 = (r.body as Node3D).to_local(a.global_position)
		if lp.x < 0.5 and lp.x > -r.L - 0.5 and absf(lp.z) < 1.3 and lp.y > minf(0.0, r.rise) - 0.8 and lp.y < maxf(0.0, r.rise) + 2.5:
			return true
	return false

# ---------------- 1. Stock: Gang + Mädchentoilette ----------------
var sinks: Array = []
var kabinen: Array = []        # [Tür, Kollision, Trennwand links davon]

# Die Keule ist durch die Kabinen gefahren (wie im Film): Tür liegt im Raum, Trennwand oben abgerissen, Bretter überall
func kabine_bruch(i: int) -> void:
	var kab: Array = kabinen[i]
	var tuer: Node3D = kab[0]
	castle.remove_collider(kab[1])
	var rng := RandomNumberGenerator.new()
	rng.seed = 50 + i
	var x := 20.0 + i * 1.8
	tuer.transform = Transform3D(Basis(Vector3.UP, rng.randf_range(-0.5, 0.5)) * Basis(Vector3.RIGHT, PI / 2.0 - 0.05) * tuer.basis, Vector3(x + rng.randf_range(-0.1, 0.4), Y0 + 0.1, -22.9))
	var wand: Node3D = kab[2]
	wand.scale.y *= rng.randf_range(0.42, 0.6)
	var holz: Material = HdProps.material("Holz_Weiss")
	for k in 15:
		var L := rng.randf_range(0.3, 1.25)
		var b := MeshInstance3D.new()
		b.mesh = HdMat.box(Vector3(rng.randf_range(0.07, 0.16), 0.03, L), 0.006)
		b.material_override = holz
		add_child(b)
		if k < 5:            # Zacken auf der Bruchkante der Trennwand
			b.position = Vector3(x - 0.825, Y0 + 2.05 * wand.scale.y + L * 0.12, -23.6 - k * 0.28)
			b.basis = Basis(Vector3.BACK, PI / 2) * Basis(Vector3.UP, rng.randf_range(1.1, 1.9))
			b.scale = Vector3(1.0, 1.0, 0.4)
		else:
			b.position = Vector3(x + rng.randf_range(-1.3, 1.3), Y0 + 0.02 + 0.03 * (k % 3), rng.randf_range(-23.6, -20.6))
			b.basis = Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.05, 0.05))

var stock1_exit: Node3D        # Tür 1. Stock -> Treppenhaus
var bath_door: Node3D          # Türblatt der Mädchentoilette (liegt nach dem Troll am Boden)
var BATH_DOOR_FIXED := Transform3D(Basis.from_euler(Vector3(0, -1.3, 0)), Vector3(16.0, 0.0, -17.0))
var BATH_DOOR_BROKEN := Transform3D(Basis.from_euler(Vector3(0, 0.45, PI / 2)), Vector3(19.5, 0.05, -18.0))
func _build_stock1() -> void:
	shell("stock1", M.slab, M.stone, M.stone_dark)
	# Trennwand Gang (x 8..16) | Toilette (x 16..30) mit Türöffnung bei z -19..-17
	solid(15.8, 16.2, -25.0, -19.0, 0.0, 4.2, M.stone)
	solid(15.8, 16.2, -17.0, -12.0, 0.0, 4.2, M.stone)
	deco(Vector3(16.0, 3.55, -18.0), Vector3(0.4, 1.3, 2.0), M.stone)
	leisten("stock1", M.trim, M.wood_dark)
	raumlicht("stock1", Color(0.36, 0.37, 0.36), 0.55, [[Vector3(22.0, 3.2, -18.5), 0.9, 9.0, Color(0.85, 0.92, 1.0)]])
	for sx in [15.77, 16.23]:      # Steinrahmen um die Türöffnung, Sockel an der Trennwand
		for z in [-19.09, -16.91]:
			deco(Vector3(sx, 1.45, z), Vector3(0.1, 2.9, 0.2), M.trim)
		deco(Vector3(sx, 3.0, -18.0), Vector3(0.12, 0.24, 2.5), M.trim)
	for q in [[-22.05, 5.8], [-14.4, 4.8]]:
		deco(Vector3(15.77, 0.16, q[0]), Vector3(0.08, 0.32, q[1]), M.trim)
	# Türblatt (Angel bei z -17); geschlossen wäre rotation.y = PI/2, normal steht es offen
	bath_door = Node3D.new()
	add_child(bath_door)
	pr("Tuerblatt_Klo", Vector3.ZERO, 0.0, {}, bath_door)
	set_bath_door(false)
	sign_text("Mädchen", Vector3(15.75, 3.4, -18.0), -PI / 2, 30)
	# Fliesenboden in der Toilette
	deco(Vector3(23.0, 0.005, -18.5), Vector3(13.8, 0.01, 12.8), M.tile)
	# Waschbecken an der Nordwand
	var glas: Array = []
	for x in [19.5, 21.5, 23.5, 25.5]:
		var n := Node3D.new()
		add_child(n)
		n.position = Vector3(x, Y0, -12.35)
		pr("Waschbecken", Vector3.ZERO, PI, {}, n)
		solid(x - 0.36, x + 0.36, -12.85, -12.0, 0.0, 0.95, null)
		sinks.append(n)
		# Spiegel hängt fest an der Wand (fällt nicht mit um)
		glas.append(pr("Spiegel", Vector3(x, 1.3, -12.05), PI))
	Spiegel.bauen(self, glas)
	# Wandfliesen halbhoch mit Abschlussleiste
	for q in [[Vector3(23.1, 0, -12.02), Vector3(13.8, 0, 0.04)], [Vector3(23.1, 0, -24.98), Vector3(13.8, 0, 0.04)], [Vector3(29.98, 0, -18.5), Vector3(0.04, 0, 12.96)],
			[Vector3(16.22, 0, -22.1), Vector3(0.04, 0, 5.8)], [Vector3(16.22, 0, -14.4), Vector3(0.04, 0, 4.8)]]:
		deco((q[0] as Vector3) + Vector3(0, 0.58, 0), (q[1] as Vector3) + Vector3(0, 1.16, 0), M.tile)
		deco((q[0] as Vector3) + Vector3(0, 1.19, 0), (q[1] as Vector3) + Vector3(0.03, 0.06, 0.03), M.trim)
	# Kabinen an der Südwand
	for i in 4:
		var x := 20.0 + i * 1.8
		solid(x - 0.85, x - 0.8, -25.0, -23.4, 0.0, 2.1, null)
		var kw := pr("Kabinenwand", Vector3(x - 0.825, 0, -24.2))
		var kt := pr("Kabinentuer", Vector3(x + 0.075, 0, -23.42), 0.0, { "size": Vector3(1.72, 1.88, 0.1) })
		kt.position.y += 0.15
		kabinen.append([kt, solid(x - 0.8, x + 0.95, -23.5, -23.34, 0.0, 2.05, null), kw])
		pr("Toilette", Vector3(x + 0.075, 0, -24.6))
	solid(26.375, 26.425, -25.0, -23.4, 0.0, 2.1, null)
	pr("Kabinenwand", Vector3(26.4, 0, -24.2))
	torch(Vector3(8.25, 2.4, -16.0), false, -1.0)
	torch(Vector3(29.75, 2.6, -15.0), false, 1.0)
	torch(Vector3(29.75, 2.6, -21.5), false, 1.0)
	stock1_exit = door_mesh(Vector3(8.06, 0, -18.0), PI / 2, 1.3, 2.3, "treppen")
	sign_text("Treppenhaus", Vector3(8.2, 2.9, -18.0), PI / 2, 30)

# Toilettentür: eingeschlagen (liegt am Boden) bzw. wieder eingehängt (steht offen). k: 0 = kaputt, 1 = heil
# Türblatt an der Angel aufschwenken (k 0 = zu, 1 = offen, in den Raum hinein)
func swing_door(door: Node3D, k: float, w := 1.3) -> void:
	var hinge: Node3D = door.get_meta("hinge") if door.has_meta("hinge") else null
	if hinge == null:
		var leaf: Node3D = door.get_meta("leaf")
		hinge = Node3D.new()
		door.add_child(hinge)
		hinge.position = leaf.position + Vector3(-w / 2.0, 0, 0)
		leaf.reparent(hinge, true)
		door.set_meta("hinge", hinge)
	hinge.rotation.y = -1.45 * k

func set_bath_door(broken: bool) -> void:
	_bath_door_k(0.0 if broken else 1.0)

func _bath_door_k(k: float) -> void:
	var a := BATH_DOOR_BROKEN
	var b := BATH_DOOR_FIXED
	var tr := a.interpolate_with(b, k)
	bath_door.transform = Transform3D(tr.basis, tr.origin + Vector3(0, Y0, 0))

# Waschbecken umgeworfen (nach dem Troll) bzw. repariert; k zwischen 0 (kaputt) und 1 (heil)
func break_sink(i: int, broken: bool) -> void:
	sink_k(i, 0.0 if broken else 1.0)

func sink_k(i: int, k: float) -> void:
	var n: Node3D = sinks[i]
	var b := 1.0 - k
	n.rotation = Vector3(-1.3 * b, 0.5 * (i - 1.5) * b, 0.0)
	n.position.z = -12.35 - 0.85 * b
	n.position.y = Y0 + 0.3 * b

# ---------------- Zonen + Karte ----------------
func zone_of(p: Vector3) -> String:
	if p.y > -5.0:
		return ""
	if p.y < -200.0:
		return "turm" if p.y > Grounds.Y + 55.0 else "gelaende"
	for k in ROOMS:
		if (ROOMS[k].r as Rect2).grow(0.5).has_point(Vector2(p.x, p.z)):
			return k
	return ""

# Tür im Abschnitt `from`, durch die es Richtung Abschnitt `to` geht (Breitensuche über die Türen)
func door_toward(from: String, to: String):
	var first := {}   # zone -> erste Tür ab `from`
	var queue: Array = [from]
	var seen := { from: true }
	while not queue.is_empty():
		var z: String = queue.pop_front()
		for d in doors:
			if zone_of(d.at) != z:
				continue
			var nz := zone_of(d.to)
			if seen.has(nz):
				continue
			seen[nz] = true
			first[nz] = d if z == from else first[z]
			if nz == to:
				return first[nz]
			queue.append(nz)
	return null

func zone_title(z: String) -> String:
	if z == "gelaende":
		return "Ländereien"
	if z == "turm":
		return "Astronomieturm"
	return "Schloss" if z == "" else String(ROOMS[z].title)

func _update_zone() -> void:
	var wer: Vector3 = g.cat.global_position if g.solo else g.filch.global_position
	var z := zone_of(wer)
	if z == zone:
		return
	zone = z
	g.map_view.set_info(castle.map_info() if z == "" else map_info(z))
	g.audio.set_outdoors(z in ["gelaende", "turm"] or (z == "" and wer.z > -21.5))

func map_info(room: String) -> Dictionary:
	if room in ["gelaende", "turm"]:
		return g.grounds.map_info() if g.grounds else {}
	var R: Rect2 = ROOMS[room].r
	var base: float = ROOMS[room].get("y", 0.0)
	var shapes: Array = []
	for c in castle.colliders:
		if c.top < Y0 + base - PIT_D - 0.1 or c.bottom > Y0 + base + float(ROOMS[room].h) - 0.5:
			continue
		var r := Rect2(c.minX, c.minZ, c.maxX - c.minX, c.maxZ - c.minZ)
		if not r.intersects(R.grow(0.6)) or r.size.x > R.size.x + 0.5 and r.size.y > R.size.y + 0.5:
			continue
		var low: bool = c.top - c.bottom < 1.5
		shapes.append({ "t": "rect", "r": r, "fill": 0.0 if low else 1.0, "w": 1.0 if low else 1.6 })
	for l in labels:
		if l[4] == room:
			shapes.append({ "t": "label", "text": l[0], "p": l[1], "size": l[2], "rot": l[3] })
	return { "title": ROOMS[room].title, "bounds": R.grow(2.0), "shapes": shapes, "ylo": Y0 + base - 5.0, "yhi": Y0 + base + float(ROOMS[room].h) + 2.0 }

func _ready() -> void:
	labels = [
		["Schreibtisch", Vector2(-0.7, -64.9), 14, 0.0, "buero"], ["Akten", Vector2(-3.0, -63.8), 13, -PI / 2, "buero"],
		["Konfisziert", Vector2(3.0, -63.5), 13, -PI / 2, "buero"],
		["Kettenkammer", Vector2(-24.5, -9.25), 13, 0.0, "kerker"], ["Zum Treppenhaus", Vector2(-21, -12.6), 14, 0.0, "kerker"],
		["Treppe nach oben", Vector2(-21, 22.6), 14, 0.0, "kerker"],
		["Bewegliche Treppen", Vector2(24, 9.0), 14, 0.0, "treppen"], ["1. Stock (Westgalerie)", Vector2(10.8, 8.0), 12, -PI / 2, "treppen"],
		["Ostabsatz", Vector2(35.5, 0.0), 12, PI / 2, "treppen"], ["3. Stock (Nordgalerie)", Vector2(26, 21.8), 12, 0.0, "treppen"],
		["Zum Kerker", Vector2(11.5, -6.5), 13, 0.0, "treppen"], ["Korridor", Vector2(10.5, 15), 12, 0.0, "treppen"],
		["Mädchentoilette", Vector2(23, -15.0), 14, 0.0, "stock1"], ["Gang", Vector2(12, -18), 14, 0.0, "stock1"],
	]

func _process(dt: float) -> void:
	if g == null:
		return
	_update_zone()
	_tueren_automatik(dt)
	if zone == "schulleiter" and hm_orb:
		hm_orb.rotation.y += dt * 1.3
		hm_orb.rotation.x = sin(g.t * 0.8) * 0.9
		hm_bird.position.y = Y0 + 1.68 + 0.015 * sin(g.t * 2.0)
		hm_bird.rotation.y = PI / 2 + 0.3 * sin(g.t * 0.37)
	# bewegliche Treppen schwenken regelmäßig zwischen ihren Absätzen hin und her (auch mit Filch darauf)
	if ramps_frozen:
		return
	for r in ramps:
		r.t += dt
		if r.t > r.period and not r.turning:
			r.t = 0.0
			var ni := _ramp_weiter(r)
			if ni != r.i:
				_set_ramp(r, ni)

# Türen gehen auf, wenn jemand auf sie zuläuft oder aus ihnen heraustritt, und fallen danach wieder zu
var tueren_alle: Array = []
var _tuer_auf := {}            # Tür → Öffnung 0 … 1
var _tuer_t := 0.0
var _tuer_soll := {}
func _tueren_automatik(dt: float) -> void:
	_tuer_t -= dt
	if _tuer_t <= 0.0:
		_tuer_t = 0.08
		_tuer_soll.clear()
		var o: Vector3 = g.active.global_position
		for n: Npc in get_tree().get_nodes_in_group("npc"):
			if n.speed < 0.1 or n.geist or not n.is_visible_in_tree() or n.global_position.distance_squared_to(o) > 2500.0:
				continue
			for d: Node3D in tueren_alle:
				if not is_instance_valid(d) or d.has_meta("hand") or absf(d.global_position.y - n.global_position.y) > 1.5 or d.global_position.distance_squared_to(n.global_position) > 4.0:
					continue
				var l: Vector3 = d.global_transform.basis.inverse() * (n.global_position - d.global_position)
				var hin := absf(cos(n.yaw - d.global_rotation.y))
				if absf(l.x) < float(d.get_meta("w")) * 0.5 + 0.25 and l.z < 1.35 and l.z > -0.8 and hin > 0.6:
					_tuer_soll[d] = true
					if not _tuer_auf.has(d):
						_tuer_auf[d] = 0.0
						g.audio.play("door", -14.0 - 0.6 * o.distance_to(d.global_position), 1.1)
	for d in _tuer_auf.keys():
		if not is_instance_valid(d):
			_tuer_auf.erase(d)
			continue
		var k := move_toward(float(_tuer_auf[d]), 1.0 if _tuer_soll.has(d) else 0.0, dt * (3.4 if _tuer_soll.has(d) else 2.0))
		_tuer_auf[d] = k
		swing_door(d, smoothstep(0.0, 1.0, k), float(d.get_meta("w")))
		if k <= 0.0:
			_tuer_auf.erase(d)

# nächste Tür zu einem Ort (null, wenn keine nah genug ist)
func tuer_bei(p: Vector3, weit := 14.0) -> Node3D:
	var best: Node3D = null
	for d: Node3D in tueren_alle:
		if is_instance_valid(d) and absf(d.global_position.y - p.y) < 1.5:
			var e := d.global_position.distance_to(p)
			if e < weit:
				weit = e
				best = d
	return best

# Person verlässt den Raum durch die nächste Tür (ohne Tür: einfach weg)
func geh_raus(n: Npc, v := 1.8, tuer: Node3D = null) -> void:
	if tuer == null:
		tuer = tuer_bei(n.global_position)
	if tuer == null:
		n.queue_free()
	else:
		tuer_rein(tuer, n, v, float(tuer.get_meta("w")))

# Jemand kommt durch eine Tür herein (Blatt schwingt auf, Person tritt heraus, Tür fällt zu)
func tuer_raus(tuer: Node3D, n: Npc, ziel: Array, v := 1.6, w := 1.3) -> void:
	var vor := Vector3(sin(tuer.rotation.y), 0, cos(tuer.rotation.y))
	n.global_position = tuer.global_position + vor * 0.1
	n.face(tuer.rotation.y)
	n.visible = false
	tuer.set_meta("hand", true)
	var tw := tuer.create_tween()
	tw.tween_method(func(k: float): swing_door(tuer, k, w), 0.0, 1.0, 0.35).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func():
		if is_instance_valid(n):
			n.visible = true
			n.go([tuer.global_position + vor * 1.1] + ziel, v))
	tw.tween_interval(0.9)
	tw.tween_method(func(k: float): swing_door(tuer, k, w), 1.0, 0.0, 0.45).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func(): tuer.remove_meta("hand"))
	g.audio.play("door", -14.0, 1.1)

# … und geht durch eine Tür hinaus (danach ist die Person weg)
func tuer_rein(tuer: Node3D, n: Npc, v := 1.6, w := 1.3) -> void:
	var vor := Vector3(sin(tuer.rotation.y), 0, cos(tuer.rotation.y))
	n.go([tuer.global_position + vor * 0.9], v)
	var t0 := 0.0
	while is_instance_valid(n) and not n.arrived() and t0 < 8.0:
		await g.get_tree().process_frame
		t0 += g.get_process_delta_time()
	if not is_instance_valid(n) or not is_instance_valid(tuer):
		return
	tuer.set_meta("hand", true)
	_tuer_auf.erase(tuer)
	var tw := tuer.create_tween()
	tw.tween_method(func(k: float): swing_door(tuer, k, w), 0.0, 1.0, 0.35).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func(): if is_instance_valid(n): n.go([tuer.global_position + vor * 0.05], v))
	tw.tween_interval(0.55)
	tw.tween_callback(func(): if is_instance_valid(n): n.queue_free())
	tw.tween_method(func(k: float): swing_door(tuer, k, w), 1.0, 0.0, 0.45).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func(): tuer.remove_meta("hand"))
	g.audio.play("door", -14.0, 1.1)
