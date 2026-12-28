# Die Ländereien vor dem Schloss – frei begehbar (offene Welt). Gebaut weit unter dem Schloss (y = Y),
# erreichbar über eine Tür im Schlosshof. Kollision läuft über die Kollider des Schlosses.
# Platzhalter für später: Verbotener Wald, Quidditch-Feld, Weg nach Hogsmeade, Gewächshäuser.
class_name Grounds
extends Node3D

const Y := -300.0
const HUT := Vector3(-38.0, Y, 30.0)
const HUT_DOOR := Vector3(-34.2, Y, 27.2)
const ENTRY := Vector3(0.0, Y, -38.5)          # vor dem Schlossportal
const FOREST_GATE := Vector3(-64.0, Y, 52.0)
const PITCH_GATE := Vector3(86.0, Y, 10.0)
const ROAD_GATE := Vector3(0.0, Y, 122.0)
const PATCH := Vector3(-27.0, Y, 40.0)          # Hagrids Kürbisbeet
# Wege (x, z) – vom Portal zu den Zielen
const PATHS := [
	[Vector2(0, -38), Vector2(-6, -18), Vector2(-18, 4), Vector2(-30, 22), Vector2(-34, 27)],
	[Vector2(-6, -18), Vector2(10, 10), Vector2(14, 40), Vector2(4, 80), Vector2(0, 122)],
	[Vector2(10, 10), Vector2(40, 12), Vector2(86, 10)],
	[Vector2(14, 40), Vector2(36, 62)],
	[Vector2(-30, 22), Vector2(-31.5, 28), Vector2(-32.7, 34.5), Vector2(-40, 40), Vector2(-50, 46), Vector2(-64, 52)],
]

var g
var castle: Castle
var st: Station
var M := {}
var winter := true
var trees: Array = []
var forest_pts: Array = []    # alle Baumstandorte (Wald.gd braucht sie für Kollision)
var lamps: Array = []
var placeholders: Array = []
var smoke: GPUParticles3D
var weide: Weide
var fahne: Node3D              # Wetterkatze auf dem Astronomieturm
var W := 0.0                   # Schneemenge auf Bauteilen (Winter 0.9, sonst 0)

func build(game, is_winter := true) -> void:
	g = game
	castle = g.castle
	winter = is_winter
	W = 0.9 if winter else 0.0
	name = "Grounds"
	st = Station.new()
	st.root = self
	var snow := Color(0.52, 0.54, 0.6)
	M.ground = st.hd("snow", Color(0.6, 0.62, 0.68)) if winter else st.hd("grass", Color(0.3, 0.4, 0.2))
	M.path = st.hd("dirt", Color(0.36, 0.34, 0.33)) if winter else st.hd("path", Color(0.42, 0.36, 0.27))
	M.stone = st.hd("stone", Color(0.36, 0.34, 0.31), {"snow": 0.9} if winter else {})
	M.stone_dark = st.hd("stone", Color(0.24, 0.23, 0.22), {"snow": 0.9} if winter else {})
	M.roof = st.hd("roof", Color(0.17, 0.18, 0.23), {"snow": 0.9} if winter else {})
	M.wood = st.hd("crate", Color(0.26, 0.18, 0.12), {"snow": 0.9} if winter else {})
	M.wood_dark = st.hd("wood_dark", Color(0.17, 0.12, 0.08), {"snow": 0.9} if winter else {})
	M.iron = HdProps.material("Eisen")
	M.castle = st.hd("block", Color(0.36, 0.35, 0.32), {"snow": 0.9} if winter else {})
	M.castle_dark = st.hd("trim", Color(0.34, 0.33, 0.3), {"snow": 0.55} if winter else {})
	M.bark = st.hd("bark_pine", Color(0.27, 0.2, 0.15))
	M.rock = st.hd("rock", Color(0.24, 0.23, 0.23), {"snow": 0.9} if winter else {})
	_ground()
	_castle_front()
	_hut()
	_forest()
	_lake()
	_pitch()
	_road_gate()
	_greenhouses()
	_details()
	weide = Weide.new()
	add_child(weide)
	weide.setup(g, self)
	for p in [Vector2(-3, -28), Vector2(-12, -6), Vector2(-24, 13), Vector2(8, 4), Vector2(13, 30), Vector2(9, 62), Vector2(2, 100), Vector2(-46, 40)]:
		_lamp(p)

# ---------------- Helfer ----------------
func v(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, Y + y, z)

func solid(x0: float, x1: float, z0: float, z1: float, b: float, t: float, mat: Material) -> void:
	castle.add_box_collider({ "minX": x0, "maxX": x1, "minZ": z0, "maxZ": z1, "top": Y + t, "bottom": Y + b }, true, 5)
	if mat:
		st.box(v((x0 + x1) / 2.0, (b + t) / 2.0, (z0 + z1) / 2.0), Vector3(x1 - x0, t - b, z1 - z0), mat, false)

# Fels oder Stamm: die Trefferfläche ist die Form selbst (konvexe Hülle), nicht ein Kasten in voller Höhe. Für Sichtlinien und Karte bleibt ein Kasten gemeldet.
func form_koerper(mi: MeshInstance3D, melden := true) -> void:
	var b := StaticBody3D.new()
	b.collision_layer = 5
	var cs := CollisionShape3D.new()
	var pts := PackedVector3Array()
	var tr := mi.global_transform
	var ab := AABB(tr * mi.mesh.get_aabb().get_center(), Vector3.ZERO)
	for p in (mi.mesh.create_convex_shape(true, true) as ConvexPolygonShape3D).points:
		pts.append(tr * p - tr.origin)
		ab = ab.expand(tr * p)
	var sh := ConvexPolygonShape3D.new()
	sh.points = pts
	cs.shape = sh
	b.add_child(cs)
	add_child(b)
	b.global_transform = Transform3D(Basis(), tr.origin)
	if not melden:
		return
	var k := ab.grow(-0.12)
	castle.colliders.append({ "minX": k.position.x, "maxX": k.end.x, "minZ": k.position.z, "maxZ": k.end.z, "top": ab.end.y - 0.15, "bottom": Y })
	castle._cells_dirty = true

# Oberkante eines Modells an der Stelle x/z (NAN: daneben)
static func oben_auf(mi: MeshInstance3D, x: float, z: float) -> float:
	var inv := mi.global_transform.affine_inverse()
	var von := inv * Vector3(x, mi.global_position.y + 30.0, z)
	var bis := inv * Vector3(x, mi.global_position.y - 2.0, z)
	var best := NAN
	var F := mi.mesh.get_faces()
	for k in range(0, F.size(), 3):
		var t = Geometry3D.segment_intersects_triangle(von, bis, F[k], F[k + 1], F[k + 2])
		if t != null:
			var y: float = (mi.global_transform * (t as Vector3)).y
			if is_nan(best) or y > best:
				best = y
	return best

func wall_line(a: Vector2, b: Vector2, h := 3.0) -> void:
	# unsichtbare Begrenzung (z. B. Seeufer, Waldrand)
	castle.add_box_collider({ "minX": minf(a.x, b.x) - 0.3, "maxX": maxf(a.x, b.x) + 0.3, "minZ": minf(a.y, b.y) - 0.3, "maxZ": maxf(a.y, b.y) + 0.3,
		"top": Y + h, "bottom": Y }, true, 5)

# Modell aus dem Baukasten, im Winter mit Schneehaube
func pr(name: String, p: Vector3, yaw := 0.0, o := {}, schnee := true) -> MeshInstance3D:
	if W > 0.0 and schnee:
		o = o.duplicate()
		o["schnee"] = W
	var mi := HdProps.make(name, p, yaw, o)
	add_child(mi)
	if name in ["Fels_A", "Fels_B", "Fels_C", "Fels_D", "Baumstumpf"] and mi.mesh.get_aabb().size.y * mi.scale.y > 0.3:
		form_koerper(mi, false)
	return mi

func licht(p: Vector3, col: Color, e: float, r: float) -> OmniLight3D:
	var ol := OmniLight3D.new()
	ol.position = p
	ol.light_color = col
	ol.light_energy = e
	ol.omni_range = r
	ol.light_specular = 0.4
	add_child(ol)
	return ol

func put_sign(text: String, p: Vector3, rot_y: float, size := 40) -> void:
	pr("Schild", p, rot_y)
	var l := st.label(text, p + Vector3(sin(rot_y), 0, cos(rot_y)) * 0.036, size, Color(0.10, 0.055, 0.025), rot_y)
	l.pixel_size = minf(0.0032, 1.42 / maxf(1.0, l.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x)) if l.font else 0.0032

# Platzhalter: Ort ist schon da, Inhalt kommt später
func placeholder(at: Vector3, label: String, msg: String) -> void:
	var o := { "pos": at, "r": 2.0, "label": label, "extra": true }
	o["on_done"] = func():
		g.ui.toast(msg, 3.2)
		placeholder(at, label, msg)
	placeholders.append(g.add_interact(o))

# ---------------- Boden ----------------
# Geländehöhe (0 auf allem Begehbaren, dahinter Hügel; am See eine Mulde unter dem Eis)
# Hügel in den Wiesen (x, z, Radius, Höhe): begehbar, bewusst abseits der Wege, Türen und Schauplätze
const HUEGEL := [[-48.0, -6.0, 17.0, 2.7], [-28.0, 74.0, 22.0, 3.2], [-44.0, 103.0, 16.0, 2.5], [-15.0, 97.0, 12.5, 1.6], [71.0, -12.0, 16.0, 2.5], [24.0, -6.0, 9.0, 1.2],
	[73.0, 37.0, 17.0, 2.8], [28.0, 25.5, 8.0, 0.95], [-12.0, 35.0, 11.5, 1.5], [-51.0, 83.0, 13.0, 1.9], [-8.0, 61.0, 11.0, 1.3]]

func huegel(x: float, z: float) -> float:
	var h := 0.0
	for e in HUEGEL:
		var dx: float = x - e[0]
		var dz: float = z - e[1]
		var q := dx * dx + dz * dz
		if q < e[2] * e[2]:
			var k := sqrt(q) / float(e[2])
			var w := 1.0 - k * k
			h += float(e[3]) * w * w * (1.0 + 0.55 * _nz.get_noise_2d(x * 5.0, z * 5.0) * (1.0 - w * 0.5))
	return h

func gelaende(x: float, z: float) -> float:
	if x > -78.0 and x < 96.0 and z > -48.0 and z < 122.0:
		var i := huegel(x, z)
		if i > 0.0:
			return i
	var dx := maxf(maxf(-134.0 - x, x - 226.0), 0.0)
	var dz := maxf(maxf(-172.0 - z, z - 236.0), 0.0)
	var d := sqrt(dx * dx + dz * dz)
	var h := pow(d / 100.0, 1.25) * 30.0 * (0.55 + 0.9 * _nz.get_noise_2d(x * 0.55, z * 0.55) + 0.35)
	# dahinter die Berge: Grate aus gefaltetem Rauschen, nach außen immer höher
	if d > 60.0:
		var grat := 1.0 - absf(_nz.get_noise_2d(x * 0.26 + 90.0, z * 0.26)) * 1.9
		h += smoothstep(60.0, 340.0, d) * (30.0 + 92.0 * smoothstep(0.05, 1.05, grat)) * (0.8 + 0.6 * _nz.get_noise_2d(x * 0.16, z * 0.16 + 40.0))
	if z > 130.0 and x < 12.0:
		h += (1.0 - exp(-(z - 130.0) / 40.0)) * (3.0 + 5.0 * _nz.get_noise_2d(x * 2.0, z * 2.0)) * smoothstep(3.0, 16.0, absf(x))
	var u := see(x, z)
	if u > 0.0:
		h = -minf(u * 0.35, 1.4)
	return h

# Abstand ins Seeinnere (> 0 = im See)
func see(x: float, z: float) -> float:
	var n := _nz.get_noise_2d(x * 3.1, z * 3.1) * 3.4 + _nz.get_noise_2d(x * 11.0, z * 11.0) * 0.9
	var a := x - 18.5
	var b := z - 72.5
	var r := 9.0       # runde Ecke
	var u := minf(a, b) if a > r or b > r else r - Vector2(r - a, r - b).length() if a > 0.0 and b > 0.0 else minf(a, b)
	return minf(u, minf(218.0 - x, 226.0 - z)) + n

var _nz := FastNoiseLite.new()

func _achse(a0: float, a1: float, i0: float, i1: float) -> PackedFloat32Array:
	var r := PackedFloat32Array()
	var x := i0
	var st_ := 1.6
	var vor := PackedFloat32Array()
	while x > a0:
		x -= st_
		st_ = minf(st_ * 1.16, 14.0)
		vor.append(maxf(x, a0))
	vor.reverse()
	r.append_array(vor)
	x = i0
	while x < i1:
		r.append(x)
		x += 1.1
	st_ = 1.6
	while x < a1:
		r.append(x)
		x += st_
		st_ = minf(st_ * 1.16, 14.0)
	r.append(a1)
	return r

func _ground() -> void:
	castle.add_box_collider({ "minX": -78.0, "maxX": 96.0, "minZ": -48.0, "maxZ": 176.0, "top": Y, "bottom": Y - 1.0 }, true, 5)
	_nz.seed = 31
	_nz.frequency = 0.012
	_nz.fractal_octaves = 3
	var xs := _achse(-560.0, 640.0, -128.0, 126.0)
	var zs := _achse(-560.0, 640.0, -48.0, 131.0)
	var nx := xs.size()
	var nzz := zs.size()
	# Wege: wie viel Schnee liegt (1 = Pulverschnee, 0 = festgetreten)
	var weg := PackedFloat32Array()
	weg.resize(nx * nzz)
	weg.fill(1.0)
	var linien: Array = []
	for pts in PATHS:
		linien.append([Village.spline(pts, 1.0), 1.55])
	linien.append([Village.spline(Wald.PATH, 1.0), 1.0])
	linien.append([Village.spline([Vector2(0, 121), Vector2(0, 150), Vector2(1, 185), Vector2(-6, 230)], 1.0), 1.9])
	for e in [[Vector2(0, -40), 3.6], [Vector2(-34.5, 26.6), 2.4], [Vector2(-36, 23), 1.6], [Vector2(-28.8, -29), 0.8], [Vector2(31, -17), 2.2], [Vector2(43, -17.5), 1.6], [Vector2(64, 60.5), 2.0], [Vector2(-100, 60), 3.0], [Vector2(-54, -31), 1.8], [Vector2(85, 10), 2.4], [Vector2(0, 120), 2.6]]:
		linien.append([[e[0]], e[1]])
	for l in linien:
		var b: float = l[1]
		for q: Vector2 in l[0]:
			var i0 := xs.bsearch(q.x - b - 1.2)
			var j0 := zs.bsearch(q.y - b - 1.2)
			for j in range(j0, mini(nzz, j0 + 14)):
				if zs[j] > q.y + b + 1.2:
					break
				for i in range(i0, mini(nx, i0 + 14)):
					if xs[i] > q.x + b + 1.2:
						break
					var d := Vector2(xs[i] - q.x, zs[j] - q.y).length()
					var k := j * nx + i
					weg[k] = minf(weg[k], smoothstep(b - 0.7, b + 0.9, d))
	var pos := PackedVector3Array()
	var nor := PackedVector3Array()
	var col := PackedColorArray()
	pos.resize(nx * nzz); nor.resize(nx * nzz); col.resize(nx * nzz)
	for j in nzz:
		for i in nx:
			pos[j * nx + i] = Vector3(xs[i], gelaende(xs[i], zs[j]), zs[j])
	for j in nzz:
		for i in nx:
			var k := j * nx + i
			var a := pos[j * nx + maxi(i - 1, 0)]
			var b := pos[j * nx + mini(i + 1, nx - 1)]
			var c := pos[maxi(j - 1, 0) * nx + i]
			var d := pos[mini(j + 1, nzz - 1) * nx + i]
			nor[k] = (d - c).cross(b - a).normalized()
			col[k] = Color(0.06 + 0.94 * weg[k], 1.0 - weg[k], 0, 1) if weg[k] < 0.999 else Color(1, 0, 0, 1)
	var idx := PackedInt32Array()
	idx.resize((nx - 1) * (nzz - 1) * 6)
	var w := 0
	for j in nzz - 1:
		for i in nx - 1:
			var k := j * nx + i
			for q in [k, k + 1, k + nx, k + 1, k + nx + 1, k + nx]:
				idx[w] = q
				w += 1
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos
	arr[Mesh.ARRAY_NORMAL] = nor
	arr[Mesh.ARRAY_COLOR] = col
	arr[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var gp := MeshInstance3D.new()
	gp.mesh = am
	gp.material_override = HdMat.surf("dirt", Color(0.27, 0.23, 0.19), { "vcol_snow": 1.0 }) if winter else HdMat.terrain(Color(0.21, 0.26, 0.12), Color(0.3, 0.29, 0.15), Color(0.28, 0.27, 0.26), Color(0.33, 0.27, 0.19))
	gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gp.position.y = Y
	gp.name = "Boden"
	add_child(gp)
	# Hügel zum Drüberlaufen: genau die sichtbaren Dreiecke
	var tri := PackedVector3Array()
	for j in nzz - 1:
		for i in nx - 1:
			if xs[i] < -78.0 or xs[i + 1] > 96.0 or zs[j] < -48.0 or zs[j + 1] > 122.0:
				continue
			var k := j * nx + i
			if maxf(maxf(pos[k].y, pos[k + 1].y), maxf(pos[k + nx].y, pos[k + nx + 1].y)) > 0.004:
				for q in [k, k + 1, k + nx, k + 1, k + nx + 1, k + nx]:
					tri.append(pos[q])
	var hk := StaticBody3D.new()
	hk.collision_layer = 5
	hk.collision_mask = 0
	var hs := CollisionShape3D.new()
	var cp := ConcavePolygonShape3D.new()
	cp.backface_collision = true
	cp.set_faces(tri)
	hs.shape = cp
	hk.add_child(hs)
	hk.position.y = Y
	add_child(hk)
	castle.huegel = huegel
	# Begrenzung: Schloss (N), Wald (W), Feldzaun (O), Tor (S)
	wall_line(Vector2(-70, -46), Vector2(92, -46))
	wall_line(Vector2(-64.7, -46), Vector2(-64.7, 128))      # genau am Waldzaun, damit man sieht, wo Schluss ist
	wall_line(Vector2(90, -46), Vector2(90, 128))
	wall_line(Vector2(-70, 126), Vector2(92, 126))

# ---------------- Schlossfassade ----------------
func _castle_front() -> void:
	# Modelle aus tools/build_land.py (stehen schon in Weltkoordinaten); hier nur Kollision und Licht
	for n in ["Schloss_Mitte", "Schloss_Tor_Turm", "Schloss_Portal", "Schloss_Fluegel", "Schloss_Ecktuerme", "Schloss_Hinten", "Schloss_Spitzen", "Schloss_Fels"]:
		pr(n, v(0, 0, 0))
	pr("Astro_Turm", v(40, 66, -86))                       # begehbar: scripts/sternwarte.gd
	pr("Astro_Treppenkopf", v(40, 66, -90.6))
	fahne = pr("Astro_Fahne", v(40, 71.95, -90.6), 0.7, {}, false)
	pr("Tuer_120_220", v(40, 66, -89.70), 0.0, {}, false)
	pr("Rahmen_120_220", v(40, 66, -89.74), 0.0, {}, false)
	castle.add_box_collider({ "minX": 33.0, "maxX": 47.0, "minZ": -93.0, "maxZ": -79.0, "top": Y + 66.0, "bottom": Y + 65.0 }, true, 5)
	castle.add_box_collider({ "minX": 38.65, "maxX": 41.35, "minZ": -91.6, "maxZ": -89.65, "top": Y + 69.0, "bottom": Y + 66.0 }, true, 5)
	for i in 32:                                            # Brüstung, höher als sie aussieht: hier springt keiner
		var a := TAU * (i + 0.5) / 32.0
		var bp := Vector2(40.0 + sin(a) * 6.62, -86.0 + cos(a) * 6.62)
		castle.add_box_collider({ "minX": bp.x - 0.62, "maxX": bp.x + 0.62, "minZ": bp.y - 0.62, "maxZ": bp.y + 0.62, "top": Y + 71.0, "bottom": Y + 66.0 }, true, 5)
	pr("Schloss_Zeiger", v(0, 0, 0), 0.0, {}, false)
	solid(-42, 42, -60, -46, 0, 24, null)
	solid(-75, -42, -64, -50, 0, 18, null)
	solid(42, 95, -64, -50, 0, 18, null)
	solid(-7, 7, -58, -45.4, 0, 38, null)
	for x in range(-38, 39, 8):
		if absf(x) >= 8:
			castle.add_box_collider({ "minX": x - 0.72, "maxX": x + 0.72, "minZ": -46.0, "maxZ": -44.4, "top": Y + 20.0, "bottom": Y }, true, 5)
	for t in [[-42.0, -52.0, 6.2], [42.0, -52.0, 6.2], [-75.0, -57.0, 5.2], [95.0, -57.0, 5.2]]:
		castle.add_box_collider({ "minX": t[0] - t[2], "maxX": t[0] + t[2], "minZ": t[1] - t[2], "maxZ": t[1] + t[2], "top": Y + 27.0, "bottom": Y }, true, 5)
	# Treppe: zwei Stufen + Podest bis zur Tür, alles begehbar (Stufen 0,2 m < Stufenhöhe)
	solid(-5.0, 5.0, -45.4, -42.6, 0.0, 0.6, M.castle_dark)
	solid(-5.6, 5.6, -42.6, -42.0, 0.0, 0.4, M.castle_dark)
	solid(-6.2, 6.2, -42.0, -41.4, 0.0, 0.2, M.castle_dark)
	# Tür, Pilaster und Laternen sind massiv – man läuft nicht mehr hinein
	solid(-3.4, 3.4, -45.4, -44.5, 0.0, 8.0, null)
	for sd in [-1.0, 1.0]:
		solid(sd * 4.0 - 0.58, sd * 4.0 + 0.58, -45.4, -43.95, 0.0, 10.0, null)
		pr("Laterne_Arm", v(sd * 4.0, 3.5, -44.5), 0.0, { "scale": 1.5 }, false)
		licht(v(sd * 4.0, 3.3, -43.6), Color(1.0, 0.72, 0.4), 3.2, 10.0)
	licht(v(0, 5.2, -42.6), Color(1.0, 0.76, 0.48), 1.6, 9.0)
	licht(v(0, 31.6, -41.0), Color(1.0, 0.82, 0.55), 2.0, 9.0)      # Uhr
	# Hausbanner zwischen den Fenstern
	for i in 4:
		var bx: float = [-19.95, -15.55, 19.95, 24.45][i]
		pr("Hallenbanner_" + ["g", "s", "r", "h"][i], v(bx, 18.6, -45.86), 0.0, { "scale": 1.22 }, false)
	# Efeu an der Fassade: [Sorte, x, Höhe, z, Größe]; zwischen den Strebepfeilern, dicht an den Ecken
	for e in [["A", -34.2, 0.0, -45.98, 2.5], ["B", -26.0, 0.0, -45.98, 1.9], ["A", -9.2, 0.0, -45.98, 2.2], ["B", 9.0, 0.0, -45.98, 2.6], ["A", 26.2, 0.0, -45.98, 2.8], ["B", 34.4, 0.0, -45.98, 2.1], ["A", 18.0, 0.0, -45.98, 1.5],
			["A", -66.5, 0.0, -49.98, 1.9], ["B", -51.2, 0.0, -49.98, 2.3], ["A", 53.5, 0.0, -49.98, 2.2], ["B", 68.6, 0.0, -49.98, 1.7], ["A", 88.6, 0.0, -49.98, 2.1]]:
		add_child(HdPlants.make("Efeu_" + e[0], v(e[1], e[2], e[3]), 0.0, e[4], { "snow": 0.3 } if W > 0.0 else {}))
	st.label("Hogwarts", v(0, 13.4, -45.2), 90, Color(0.9, 0.78, 0.45), 0.0, 8)

# ---------------- Laternen ----------------
func _lamp(p: Vector2) -> void:
	# an den Wegrand rücken, nie auf den Weg (Wege sind 3,1 m breit)
	for runde in 4:
		var nah := 9e9
		var fuss := p
		var quer := Vector2.ZERO
		for pts in PATHS:
			var l: Array = Array(Village.spline(pts, 1.0))
			for i in l.size() - 1:
				var a: Vector2 = l[i]
				var b: Vector2 = l[i + 1]
				var q := a + (b - a) * clampf((p - a).dot(b - a) / maxf((b - a).length_squared(), 0.0001), 0.0, 1.0)
				if p.distance_to(q) < nah:
					nah = p.distance_to(q)
					fuss = q
					quer = (b - a).normalized().orthogonal()
		if nah >= 2.15 and nah < 2.6 or nah > 20.0:
			break
		var weg := (p - fuss).normalized() if nah > 0.1 else quer
		p = fuss + weg * 2.3
	lamps.append(p)
	pr("Laternenpfahl", v(p.x, 0, p.y), sin(p.x * 3.0 + p.y) * 1.5)
	licht(v(p.x, 3.0, p.y), Color(1.0, 0.75, 0.45), 2.8, 11.0)
	castle.add_box_collider({ "minX": p.x - 0.15, "maxX": p.x + 0.15, "minZ": p.y - 0.15, "maxZ": p.y + 0.15, "top": Y + 3.0, "bottom": Y }, true, 5)

# ---------------- Hagrids Hütte ----------------
func _hut() -> void:
	var c := HUT
	var dd := Vector2(HUT_DOOR.x - c.x, HUT_DOOR.z - c.z).normalized()
	var yaw := atan2(dd.x, dd.y)          # Tür zum Schloss hin
	huette = pr("Huette", c, yaw)
	castle.add_box_collider({ "minX": c.x - 3.5, "maxX": c.x + 3.5, "minZ": c.z - 3.5, "maxZ": c.z + 3.5, "top": Y + 3.4, "bottom": Y }, true, 5)
	var dreh := Basis(Vector3.UP, yaw)
	pr("Laterne_Arm", c + dreh * Vector3(1.25, 2.2, 3.62), yaw, { "scale": 1.2 }, false)
	licht(c + dreh * Vector3(1.25, 2.3, 4.6), Color(1.0, 0.7, 0.4), 2.6, 9.0)
	licht(c + dreh * Vector3(-3.0, 1.8, 4.6), Color(1.0, 0.68, 0.38), 0.7, 5.0)
	var kamin := c + dreh * Vector3(-1.75, 8.6, -1.5)
	# Rauch
	smoke = GPUParticles3D.new()
	smoke.amount = 30
	smoke.lifetime = 4.0
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.2, 1, 0)
	pm.spread = 12.0
	pm.initial_velocity_min = 0.8
	pm.initial_velocity_max = 1.4
	pm.gravity = Vector3(0.3, 0.2, 0)
	pm.scale_min = 0.8
	pm.scale_max = 2.0
	smoke.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.8, 0.8)
	var qm := StandardMaterial3D.new()
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	qm.albedo_color = Color(0.6, 0.6, 0.62, 0.25)
	qm.albedo_texture = Station.puff_tex()
	qm.billboard_keep_scale = true
	q.material = qm
	smoke.draw_pass_1 = q
	smoke.position = kamin
	add_child(smoke)
	# Kürbisbeet mit Zaun (im Winter unter Schnee: ein paar Riesenkürbisse übrig)
	for i in 5:
		var pp := PATCH + Vector3((i % 3) * 2.2 - 2.2, 0.0, (i / 3) * 2.4 - 1.2)
		var r := 0.7 + (i % 2) * 0.35
		pr("Kuerbis_A" if i % 2 else "Kuerbis_B", pp - Vector3(0, 0.04, 0), i * 1.9, { "scale": r }, false)
		castle.add_box_collider({ "minX": pp.x - r * 0.75, "maxX": pp.x + r * 0.75, "minZ": pp.z - r * 0.75, "maxZ": pp.z + r * 0.75, "top": Y + r * 0.9, "bottom": Y }, true, 5)
	for e in [[Vector2(-31, 36.5), Vector2(-23, 36.5)], [Vector2(-31, 43.5), Vector2(-23, 43.5)], [Vector2(-31, 36.5), Vector2(-31, 43.5)], [Vector2(-23, 36.5), Vector2(-23, 43.5)]]:
		_fence(e[0], e[1])
	put_sign("Hagrid – Wildhüter", HUT_DOOR + Vector3(2.4, 1.4, 1.6), -0.85 + PI, 30)

# Hüttentür: das Türblatt steckt im Hüttenmodell. Beim ersten Öffnen wird es herausgelöst und hängt dann an einer Angel.
var huette: Node3D
var _tuer: Node3D
func huettentuer() -> Node3D:
	if _tuer:
		return _tuer
	var mi := (huette if huette is MeshInstance3D else huette.find_children("*", "MeshInstance3D", true, false)[0]) as MeshInstance3D
	var alt := mi.mesh
	var rest := ArrayMesh.new()
	var blatt := ArrayMesh.new()
	var angel := Vector3(-0.71, 0.0, 3.62)
	for i in alt.get_surface_count():
		var a := alt.surface_get_arrays(i)
		var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		var ia := PackedInt32Array()
		var ib := PackedInt32Array()
		for k in range(0, idx.size(), 3):
			var drin := true
			for q in 3:
				var v := V[idx[k + q]]
				if absf(v.x) > 0.735 or v.y < 0.0 or v.y > 2.47 or v.z < 3.565 or v.z > 3.76:
					drin = false
					break
			(ib if drin else ia).append_array(idx.slice(k, k + 3))
		var mat := mi.get_active_material(i)
		for e in [[rest, ia, Vector3.ZERO], [blatt, ib, angel]]:
			if (e[1] as PackedInt32Array).is_empty():
				continue
			var b := a.duplicate()
			b[Mesh.ARRAY_INDEX] = e[1]
			var W := V.duplicate()
			if e[2] != Vector3.ZERO:
				for k in W.size():
					W[k] -= e[2]
			b[Mesh.ARRAY_VERTEX] = W
			(e[0] as ArrayMesh).add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b)
			(e[0] as ArrayMesh).surface_set_material((e[0] as ArrayMesh).get_surface_count() - 1, mat)
	for i in alt.get_surface_count():
		mi.set_surface_override_material(i, null) if i < mi.get_surface_override_material_count() else null
	mi.mesh = rest
	_tuer = Node3D.new()
	mi.add_child(_tuer)
	_tuer.position = angel
	var tb := MeshInstance3D.new()
	tb.mesh = blatt
	_tuer.add_child(tb)
	# dahinter: warmer Schein aus der Stube
	var innen := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(1.44, 2.42)
	innen.mesh = qm
	var im := StandardMaterial3D.new()
	im.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var gr := GradientTexture2D.new()
	gr.fill = GradientTexture2D.FILL_RADIAL
	gr.fill_from = Vector2(0.62, 0.72); gr.fill_to = Vector2(0.05, 0.0)
	gr.gradient = Gradient.new()
	gr.gradient.set_color(0, Color(0.85, 0.42, 0.14)); gr.gradient.set_color(1, Color(0.045, 0.022, 0.012))
	im.albedo_texture = gr
	innen.material_override = im
	innen.position = Vector3(0, 1.22, 3.585)
	mi.add_child(innen)
	return _tuer

# Hagrid (oder wer sonst) kommt aus der Hütte: Tür auf, zwei Schritte heraus, Tür zu
func aus_der_huette(n: Npc, wohin: Vector3) -> void:
	var t := huettentuer()
	var drin := (t.get_parent() as Node3D).global_transform * Vector3(0, 0, 2.7)
	var schwelle := (t.get_parent() as Node3D).global_transform * Vector3(0, 0, 4.6)
	n.global_position = Vector3(drin.x, wohin.y, drin.z)
	n.face_point(schwelle)
	g.audio.play("quietsch", -10.0, 0.7)
	var tw := create_tween()
	tw.tween_property(t, "rotation:y", -1.75, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await tw.finished
	n.go([Vector3(schwelle.x, wohin.y, schwelle.z), wohin], 1.7)
	var t0: float = g.t
	while is_instance_valid(n) and not n.arrived() and g.t - t0 < 5.0:
		if g.cine_skip:
			break
		await get_tree().process_frame
	var zu := create_tween()
	zu.tween_property(t, "rotation:y", 0.0, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	zu.tween_callback(func(): g.audio.play("clank", -8.0, 0.5))

func _fence(a: Vector2, b: Vector2) -> void:
	var d := b - a
	var L := d.length()
	var n := maxi(1, roundi(L / 2.4))
	var yaw := atan2(d.x, d.y)
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		pr("Zaunpfosten", v(p.x, 0, p.y), p.x * 7.0 + p.y)
		if i < n:
			var q := a.lerp(b, (i + 0.5) / n)
			pr("Zaunfeld", v(q.x, 0, q.y), yaw + (PI if i % 2 else 0.0)).scale.z = L / n / 2.4
	castle.add_box_collider({ "minX": minf(a.x, b.x) - 0.15, "maxX": maxf(a.x, b.x) + 0.15, "minZ": minf(a.y, b.y) - 0.15, "maxZ": maxf(a.y, b.y) + 0.15,
		"top": Y + 1.0, "bottom": Y }, true, 5)

# ---------------- Verbotener Wald (noch gesperrt) ----------------
func _forest() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var pts: Array = []
	var weg: Array = Village.spline(Wald.PATH, 1.0)
	for i in 420:
		var x := rng.randf_range(-150.0, -69.0)
		var z := rng.randf_range(-40.0, 200.0)
		if i > 300:
			x = rng.randf_range(-150.0, 120.0)
			z = rng.randf_range(132.0, 220.0)
			if absf(x) < 6.0:
				continue
		var frei := true          # Trampelpfad, Lichtungen und Gatter bleiben frei
		for q: Vector2 in weg:
			if q.distance_to(Vector2(x, z)) < 2.4:
				frei = false
		for c in [Wald.CLEARING, Wald.NEST, Wald.UNICORN, Wald.INSIDE]:
			if Vector2(c.x - x, c.z - z).length() < 5.6:
				frei = false
		if frei:
			pts.append(Vector3(x, 0, z))
	forest_pts = pts
	# echte Tannen in drei Größen, in Zellen gebündelt (die Kamera lässt ganze Gruppen aus)
	var cells := {}
	var tot: Array = []
	var stamm: Array = []
	for i in pts.size():
		var s := rng.randf_range(0.62, 1.12)
		var kind: String = ["Tanne_A", "Tanne_B", "Tanne_C", "Tanne_A"][i % 4]
		var hoch := 0.0
		if Wald.AREA.grow(5.0).has_point(Vector2(pts[i].x, pts[i].z)):
			# im begehbaren Wald: hohe, unten kahle Stämme – man kann darunter durchlaufen und sieht etwas
			if i % 5 == 0:
				var st_ := rng.randf_range(0.8, 1.25)
				tot.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(st_, st_ * 1.15, st_)), v(pts[i].x, 0, pts[i].z)))
				trees.append(Vector2(pts[i].x, pts[i].z))
				continue
			hoch = rng.randf_range(3.0, 4.6)
			var dick := rng.randf_range(0.26, 0.4)
			stamm.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(dick, 1, dick)), v(pts[i].x, 0, pts[i].z)))
		var key := "%s|%d|%d" % [kind, floori(pts[i].x / 45.0), floori(pts[i].z / 45.0)]
		if not cells.has(key):
			cells[key] = []
		cells[key].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.9, 1.12), s)), v(pts[i].x, gelaende(pts[i].x, pts[i].z) - 0.05 + hoch, pts[i].z)))
		if i % 6 == 0:
			trees.append(Vector2(pts[i].x, pts[i].z))
	HdProps.viele(self, "Baum_Tot", tot, true, [], 0.5 if winter else 0.0)
	HdProps.viele(self, "Kiefernstamm", stamm, true, [], 0.0)
	# Fernwald auf den Hügeln (nur Kulisse, ohne Schatten)
	for i in 900:
		var a := rng.randf() * TAU
		var r := rng.randf_range(215.0, 430.0)
		var p := Vector2(20.0 + cos(a) * r, 40.0 + sin(a) * r)
		if see(p.x, p.y) > -3.0 or (absf(p.x - 5.0) < 110.0 and p.y < -60.0 and p.y > -165.0) or (p.x > 85.0 and p.x < 215.0 and p.y > -45.0 and p.y < 62.0):
			continue
		var s := rng.randf_range(0.8, 1.5)
		var key := "f%s|%d" % [["Tanne_B", "Tanne_C"][i % 2], int(a / TAU * 8.0)]
		if not cells.has(key):
			cells[key] = []
		cells[key].append(Transform3D(Basis(Vector3.UP, a * 7.0).scaled(Vector3(s, s, s)), v(p.x, gelaende(p.x, p.y) - 0.3, p.y)))
	for key: String in cells:
		var fern := key.begins_with("f")
		add_child(HdPlants.many(key.trim_prefix("f").get_slice("|", 0), cells[key], { "snow": 0.85 } if winter else {}, not fern))
	# Gatter am Waldrand
	pr("Waldgatter", FOREST_GATE)
	castle.add_box_collider({ "minX": FOREST_GATE.x - 0.25, "maxX": FOREST_GATE.x + 0.25, "minZ": FOREST_GATE.z - 2.05, "maxZ": FOREST_GATE.z + 2.05, "top": Y + 1.6, "bottom": Y }, true, 5)
	for e in [[Vector2(-64, 54.05), Vector2(-64.3, 66)], [Vector2(-64, 49.95), Vector2(-64.3, 38)], [Vector2(-64.3, 66), Vector2(-64.3, 124)], [Vector2(-64.3, 38), Vector2(-64.3, -30)]]:
		_fence(e[0], e[1])
	put_sign("Verbotener Wald", FOREST_GATE + Vector3(2.0, 1.6, -2.8), PI / 2, 32)
	placeholder(FOREST_GATE + Vector3(2.0, 0, 0), "Verbotener Wald",
		"Da geh ich nicht rein. Nicht ohne Laterne, nicht ohne Grund – und nicht vor dem nächsten Kapitel.")

# ---------------- See ----------------
func _lake() -> void:
	var pm := PlaneMesh.new()
	pm.size = Vector2(212, 170)
	var w := MeshInstance3D.new()
	w.mesh = pm
	var m := ShaderMaterial.new()
	if winter:
		m.shader = load("res://shaders/eis.gdshader")
		m.set_shader_parameter("schnee", HdMat.tex("snow_02", "diff"))
		m.set_shader_parameter("schnee_n", HdMat.tex("snow_02", "nor_gl"))
	else:
		m.shader = load("res://shaders/wasser.gdshader")
		m.set_shader_parameter("tief", Color(0.012, 0.03, 0.045))
		m.set_shader_parameter("flach", Color(0.03, 0.06, 0.075))
		m.set_shader_parameter("wellen", 2.2)
		m.set_shader_parameter("alpha", 1.0)
	w.material_override = m
	w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.position = v(120, -0.09, 150)
	add_child(w)
	# Ufer: Steine, Schilf und ein vergessenes Ruderboot
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var st_xf := [[], []]
	for i in 260:
		var p := Vector2(rng.randf_range(15, 125), rng.randf_range(68, 140))
		var u := see(p.x, p.y)
		if u > -0.6 and u < 1.3 and absf(p.x - 64.0) > 5.5:
			var sc := rng.randf_range(0.25, 1.0)
			st_xf[i % 2].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc * 0.8, sc)), v(p.x, -0.15 * sc - maxf(u, 0.0) * 0.2, p.y)))
	for k in 2:
		HdProps.viele(self, ["Fels_A", "Fels_B"][k], st_xf[k], true, [], W)
	pr("Ruderboot", v(57.6, -0.05, 69.4), 1.9).rotation.z = 0.16
	castle.add_box_collider({ "minX": 56.0, "maxX": 59.2, "minZ": 68.7, "maxZ": 70.2, "top": Y + 0.6, "bottom": Y }, true, 5)
	# Ufer; hinterm Bootshaus springt die Grenze zurück und lässt den Steg frei
	wall_line(Vector2(15, 70), Vector2(59.3, 70), 1.4)
	wall_line(Vector2(59.3, 70), Vector2(59.3, 70.9), 1.4)
	wall_line(Vector2(59.3, 70.9), Vector2(62.72, 70.9), 1.4)
	wall_line(Vector2(62.72, 70.9), Vector2(62.72, 76.4), 1.4)
	wall_line(Vector2(62.72, 76.4), Vector2(65.28, 76.4), 1.4)
	wall_line(Vector2(65.28, 70.9), Vector2(65.28, 76.4), 1.4)
	wall_line(Vector2(65.28, 70.9), Vector2(68.7, 70.9), 1.4)
	wall_line(Vector2(68.7, 70), Vector2(68.7, 70.9), 1.4)
	wall_line(Vector2(68.7, 70), Vector2(92, 70), 1.4)
	solid(63.0, 65.0, 69.2, 76.2, -0.4, 0.13, null)
	solid(63.7, 64.3, 75.12, 75.58, 0.1, 0.54, null)      # Sitzkiste
	wall_line(Vector2(15, 70), Vector2(15, 126), 1.4)
	put_sign("Der Schwarze See" + (" (zugefroren)" if winter else ""), v(36, 1.6, 66), PI, 30)

# ---------------- Quidditch-Feld (Kulisse) ----------------
func _pitch() -> void:
	var c := v(150, 0, 10)
	var cols := [Color(0.42, 0.045, 0.045), Color(0.05, 0.24, 0.1), Color(0.06, 0.12, 0.38), Color(0.6, 0.42, 0.06)]
	var zweit := [Color(0.62, 0.45, 0.12), Color(0.5, 0.52, 0.54), Color(0.4, 0.26, 0.12), Color(0.05, 0.05, 0.055)]
	for i in 12:
		var a := float(i) / 12.0 * TAU
		var p := c + Vector3(cos(a) * 48.0, 0, sin(a) * 30.0)
		var ma := { "Tribuene_Stoff": HdMat.paint(cols[i % 4], "poly_wool_herringbone", 0.8, 0.95, 0.6), "Tribuene_Gold": HdMat.paint(zweit[i % 4], "poly_wool_herringbone", 0.8, 0.95, 0.6) }
		# Türme bleiben achsparallel (die Kollision am Feldtor ist ein Kasten)
		pr("Tribuene", p, round((atan2(c.x - p.x, c.z - p.z)) / (PI / 2)) * (PI / 2), { "mat": ma })
	for sd in [-1.0, 1.0]:
		for k in 3:
			pr("Torring", c + Vector3(sd * 40.0, 3.0 if k == 1 else 0.0, (k - 1) * 7.0), 0.0, {}, false)
			if k == 1:
				st.cyl(c + Vector3(sd * 40.0, 1.5, 0), 0.45, 3.2, HdProps.material("Messing"), "y", null, 0.7, 20)
	# Zaun mit Tor (Lücke bei z 8…12, darin das Gatter)
	_fence(Vector2(89.5, -44), Vector2(89.5, 7.95))
	_fence(Vector2(89.5, 12.05), Vector2(89.5, 69))
	pr("Waldgatter", v(89.5, 0, 10), PI)
	put_sign("Quidditch-Feld", PITCH_GATE + Vector3(-1.5, 1.6, -3.0), -PI / 2, 32)
	placeholder(PITCH_GATE, "Zum Quidditch-Feld",
		"Abgesperrt. „Tribünen fegen nach dem Spiel – Bewerbungen beim Hausmeister.“ Na, das bin ja ich. Später.")

# ---------------- Weg nach Hogsmeade ----------------
var tor_fluegel: Array = []
var kutschen: Array = []
var _tor_box := {}
var _tor_k := 0.0

func kutsche_ort(i: int) -> Vector3:
	var x := 3.1
	var z := 133.0 + i * 8.5
	return v(x, maxf(0.0, gelaende(x, z)), z)

# Beide Flügel schwingen nach draußen auf (k 0 … 1); offen steht nichts mehr im Weg
func tor_auf(auf := true, sek := 1.8) -> void:
	if not auf and _tor_k > 0.0 and not castle.bodies.has(_tor_box):
		castle.add_box_collider(_tor_box, true, 5)
	elif auf and castle.bodies.has(_tor_box):
		castle.bodies[_tor_box].queue_free()
		castle.bodies.erase(_tor_box)
		castle.colliders.erase(_tor_box)
		castle._cells_dirty = true
	g.audio.play("door", -4.0, 0.62)
	var setz := func(k: float):
		_tor_k = k
		tor_fluegel[0].rotation.y = -1.62 * k
		tor_fluegel[1].rotation.y = 1.62 * k
	var ziel := 1.0 if auf else 0.0
	if sek <= 0.0:
		setz.call(ziel)
	else:
		create_tween().tween_method(setz, _tor_k, ziel, sek).set_trans(Tween.TRANS_SINE)

func _road_gate() -> void:
	for sd in [-1.0, 1.0]:
		pr("Torpfeiler", ROAD_GATE + Vector3(sd * 3.25, 0, 0))
		var fl := Node3D.new()
		add_child(fl)
		fl.position = ROAD_GATE + Vector3(sd * 2.36, 0, 0.05)
		fl.add_child(HdProps.make("Torfluegel", Vector3.ZERO, 0.0 if sd < 0.0 else PI))
		tor_fluegel.append(fl)
		castle.add_box_collider({ "minX": sd * 3.25 - 0.85, "maxX": sd * 3.25 + 0.85, "minZ": 121.2, "maxZ": 122.8, "top": Y + 5.0, "bottom": Y }, true, 5)
	_tor_box = { "minX": -2.5, "maxX": 2.5, "minZ": 121.9, "maxZ": 122.2, "top": Y + 3.6, "bottom": Y }
	castle.add_box_collider(_tor_box, true, 5)
	# draußen: Wegweiser, Laternen und die wartenden Kutschen (gezogen von nichts, was man sehen könnte)
	put_sign("Bahnhof Hogsmeade", v(3.9, 1.6, 127.5), PI, 26)
	for p in [Vector2(-3.6, 128), Vector2(3.8, 146), Vector2(-3.8, 164)]:
		_lamp(p)
	for i in 3:
		var kp := kutsche_ort(i)
		var ku := pr("Kutsche", kp, PI + [0.05, -0.04, 0.03][i])
		kutschen.append(ku)
	# Mauer links und rechts vom Tor, bis in den Wald bzw. ans Seeufer
	for e in [[-4.1, -40.0], [4.1, 17.0]]:
		solid(minf(e[0], e[1]), maxf(e[0], e[1]), 121.7, 122.3, -0.3, 2.3, M.stone)
		st.box(v((e[0] + e[1]) / 2.0, 2.38, 122.0), Vector3(absf(e[1] - e[0]) + 0.1, 0.18, 0.8), M.castle_dark, false)
	put_sign("Nach Hogsmeade", ROAD_GATE + Vector3(4.5, 1.6, -2.0), PI, 32)
	placeholder(ROAD_GATE + Vector3(0, 0, -1.5), "Tor nach Hogsmeade",
		"Zu. Und den Schlüssel hat Hagrid. Aber irgendwo im Schloss soll es einen Gang ins Dorf geben …")

# ---------------- Gewächshäuser ----------------
func _greenhouses() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for i in 2:
		var c := v(34.0 + i * 13.0, 0, -22.0)
		pr("Gewaechshaus", c, 0.0, {}, false)
		var pf := { "Busch_A": [], "Busch_B": [], "Gras": [] }
		for sd in [-1.0, 1.0]:
			for k in 10:
				var kind: String = ["Busch_A", "Gras", "Busch_B"][rng.randi() % 3]
				var sc := rng.randf_range(0.22, 0.42) * (2.2 if kind == "Gras" else 1.0)
				pf[kind].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc * rng.randf_range(0.9, 1.6), sc)), c + Vector3(-4.2 + k * 0.93, 1.2, sd * 2.1 + rng.randf_range(-0.2, 0.2))))
		for k in pf:
			if pf[k]:
				add_child(HdPlants.many(k, pf[k], { "bright": 0.9 }, false))
		licht(c + Vector3(0, 2.6, 0), Color(0.75, 1.0, 0.7), 1.6, 7.0)
		castle.add_box_collider({ "minX": c.x - 5.2, "maxX": c.x + 5.2, "minZ": c.z - 3.2, "maxZ": c.z + 3.2, "top": Y + 4.0, "bottom": Y }, true, 5)
	put_sign("Gewächshäuser", v(32.0, 1.6, -18.0), 0.0, 32)

# ---------------- Kleinkram: Felsen, Büsche, Schneemann, Weihnachtsbaum, Eulerei, Bootshaus, Bänke ----------------
func _near_path(p: Vector2, d: float) -> bool:
	for pts in PATHS:
		for i in pts.size() - 1:
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			var t := clampf((p - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
			if p.distance_to(a + (b - a) * t) < d:
				return true
	return false

func _details() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	# Felsen mit Schneehaube
	var placed := 0
	var tries := 0
	while placed < 26 and tries < 400:
		tries += 1
		var p := Vector2(rng.randf_range(-64, 86), rng.randf_range(-30, 118))
		if _near_path(p, 4.0) or p.distance_to(Vector2(HUT.x, HUT.z)) < 9.0 or (p.x > 14 and p.y > 66) or (p.x > 28 and p.x < 54 and p.y < -15) or p.distance_to(Vector2(Weide.ORT.x, Weide.ORT.z)) < 11.5:
			continue
		var r := rng.randf_range(0.5, 1.6)
		var dreh := rng.randf() * TAU
		# Landeplatz und Fluchtweg des blauen Autos neben der Weide freihalten (Kapitel 5)
		if Geometry2D.get_closest_point_to_segment(p, Vector2(37.0, 42.0), Vector2(9.0, 29.0)).distance_to(p) < 5.0:
			placed += 1
			continue
		var hh := huegel(p.x, p.y)
		pr("Fels_" + "ABCD"[placed % 4], v(p.x, hh - 0.14 * r, p.y), dreh, { "scale": r * 1.9 })
		if r > 0.8:
			castle.add_box_collider({ "minX": p.x - r * 0.7, "maxX": p.x + r * 0.7, "minZ": p.y - r * 0.7, "maxZ": p.y + r * 0.7, "top": Y + hh + r * 0.9, "bottom": Y }, true, 5)
		placed += 1
	# Büsche vor der Schlossfront
	for i in 18:
		var x := -40.0 + i * 4.8 + rng.randf_range(-0.6, 0.6)
		if absf(x) < 7.5:
			continue
		if absf(x - roundf((x - 2.0) / 8.0) * 8.0 - 2.0) < 1.4:      # nicht in die Strebepfeiler (x = ±8k+2)
			x += 1.9
		add_child(HdPlants.make("Busch_A" if i % 2 else "Busch_B", v(x, 0.05, -43.2), i * 1.3, rng.randf_range(0.8, 1.0), { "snow": 0.8 } if winter else {}))
		castle.add_box_collider({ "minX": x - 0.9, "maxX": x + 0.9, "minZ": -44.3, "maxZ": -42.5, "top": Y + 1.3, "bottom": Y }, true, 5)
	_wiese()
	# Schneemann (mit Hut und Möhre) und geschmückter Weihnachtsbaum neben dem Portal
	if winter:
		var sp := Vector2(9.0, -35.0)
		pr("Schneemann", v(sp.x, 0, sp.y), 0.35, {}, false)
		castle.add_box_collider({ "minX": sp.x - 0.7, "maxX": sp.x + 0.7, "minZ": sp.y - 0.7, "maxZ": sp.y + 0.7, "top": Y + 2.9, "bottom": Y }, true, 5)
		var tp := Vector2(-10.0, -36.0)
		add_child(HdPlants.make("Tanne_B", v(tp.x, 0, tp.y), 0.6, 0.68, { "snow": 0.5 }))
		pr("Stern", v(tp.x, 8.25, tp.y), 0.0, { "scale": 1.3 }, false)
		# Kerzenlichter, Kugeln und Strohgirlande spiralförmig um den Baum
		var cols := [Color(0.75, 0.05, 0.04), Color(0.85, 0.6, 0.12), Color(0.1, 0.2, 0.6), Color(0.8, 0.82, 0.85)]
		var fl: Array = []
		for k in 64:
			var f := float(k) / 63.0
			var hh := 1.3 + f * 6.2
			var rad := lerpf(2.25, 0.25, f) * rng.randf_range(0.92, 1.06)
			var a := f * TAU * 6.0
			var q := v(tp.x + cos(a) * rad, hh, tp.y + sin(a) * rad)
			if k % 2 == 0:
				fl.append(q + Vector3(0, 0.1, 0))
			else:
				var bulb := MeshInstance3D.new()
				var bs := SphereMesh.new()
				bs.radius = 0.1
				bs.height = 0.2
				bulb.mesh = bs
				var gm := StandardMaterial3D.new()
				gm.albedo_color = cols[k / 2 % 4]
				gm.metallic = 0.6
				gm.roughness = 0.12
				bulb.material_override = gm
				add_child(bulb)
				bulb.position = q - Vector3(0, 0.12, 0)
		HdProps.flammen(self, fl, 0.24, 0.0, [], 0.12)
		var tl := OmniLight3D.new()
		tl.position = v(tp.x, 3.0, tp.y + 2.5)
		tl.light_color = Color(1.0, 0.8, 0.6)
		tl.light_energy = 2.4
		tl.omni_range = 9.0
		add_child(tl)
		castle.add_box_collider({ "minX": tp.x - 1.6, "maxX": tp.x + 1.6, "minZ": tp.y - 1.6, "maxZ": tp.y + 1.6, "top": Y + 7.0, "bottom": Y }, true, 5)
	# Eulerei auf einer Anhöhe (Nordwesten)
	var ow := Vector2(-58.0, -36.0)
	pr("Eulerei", v(ow.x, -0.1, ow.y), PI / 4)
	for k in 5:           # ein paar Bewohner in den Bögen
		var a: float = [0.3, 0.95, 1.6, 5.7, 2.3][k]
		var art: String = ["Eule_Kauz", "Eule_Schleier", "Eule_Schnee", "Eule_Uhu", "Eule_Kauz"][k]
		for teil in [art, "%s_Kopf" % art]:
			pr(teil, v(ow.x + cos(a) * 3.45, 9.62, ow.y + sin(a) * 3.45), PI / 2 - a, { "scale": 1.35 }, false)
	licht(v(ow.x, 11.4, ow.y), Color(1.0, 0.7, 0.4), 1.2, 6.0)
	for e in [[6.4, 3.4], [3.4, 6.4], [5.2, 5.2]]:       # Felshügel
		castle.add_box_collider({ "minX": ow.x - e[0], "maxX": ow.x + e[0], "minZ": ow.y - e[1], "maxZ": ow.y + e[1], "top": Y + 0.75, "bottom": Y }, true, 5)
	castle.add_box_collider({ "minX": ow.x - 3.6, "maxX": ow.x + 3.6, "minZ": ow.y - 3.6, "maxZ": ow.y + 3.6, "top": Y + 15.0, "bottom": Y }, true, 5)
	put_sign("Eulerei", v(ow.x + 6.4, 1.6, ow.y + 3.0), PI / 4, 32)
	# Bootshaus mit Steg am See
	var bh := Vector2(64.0, 66.0)
	solid(bh.x - 4.0, bh.x + 4.0, bh.y - 3.0, bh.y + 3.0, 0, 3.0, null)
	pr("Bootshaus", v(bh.x, 0, bh.y))
	licht(v(bh.x + 1.3, 2.2, bh.y - 3.9), Color(1.0, 0.72, 0.42), 1.6, 6.0)
	pr("Laterne_Arm", v(bh.x + 1.3, 2.3, bh.y - 3.1), PI, { "scale": 1.1 }, false)
	pr("Fass", v(bh.x - 3.2, 0, bh.y - 3.45))
	pr("Kiste", v(bh.x - 2.35, 0, bh.y - 3.5), 0.2, { "scale": 0.55 })
	solid(bh.x - 3.55, bh.x - 2.0, bh.y - 3.85, bh.y - 3.0, 0, 0.8, null)
	put_sign("Bootshaus", v(bh.x - 5.0, 1.6, bh.y - 3.5), 0.0, 30)
	# Bänke an den Wegen
	for bp in [[Vector2(-14, -9), 0.5], [Vector2(16, 20), -1.6], [Vector2(6, 70), 1.4], [Vector2(-44, 38), 0.7]]:
		var c2: Vector2 = bp[0]
		pr("Parkbank", v(c2.x, 0, c2.y), bp[1], {}, false)
		if winter:
			pr("Parkbank_Schnee", v(c2.x, 0, c2.y), bp[1], {}, false)
		castle.add_box_collider({ "minX": c2.x - 0.9, "maxX": c2.x + 0.9, "minZ": c2.y - 0.9, "maxZ": c2.y + 0.9, "top": Y + 0.5, "bottom": Y }, true, 5)

# Grasbüschel und Heidekraut auf den Wiesen (im Winter nur wenige Halme, die aus dem Schnee ragen)
var wiese: Wiese
func _wiese() -> void:
	if not winter:                     # Frühling bis Herbst: dichte Wiese aus echten Halmen, dazu Tiere
		wiese = Wiese.new()
		add_child(wiese)
		wiese.setup(self)
		var wt := Wildtiere.new()
		add_child(wt)
		wt.setup(self, wiese)
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var zellen := {}
	for i in (5200 if not winter else 900):
		var x := rng.randf_range(-63.0, 88.0)
		var z := rng.randf_range(-41.0, 119.0)
		var dicht := _nz.get_noise_2d(x * 6.0, z * 6.0)
		if dicht < -0.12 + rng.randf_range(-0.12, 0.12) or see(x, z) > -1.5 or _near_path(Vector2(x, z), 1.9):
			continue
		if Vector2(x - HUT.x, z - HUT.z).length() < 6.5 or Vector2(x - PATCH.x, z - PATCH.z).length() < 6.0 or (x > 27.0 and x < 55.0 and z < -17.0) or Vector2(x + 58.0, z + 36.0).length() < 7.5 or (absf(x - 64.0) < 5.5 and absf(z - 66.0) < 5.0) or Vector2(x, z + 40.0).length() < 6.0:
			continue
		var s := rng.randf_range(0.75, 1.5) * (0.8 if winter else 1.0)
		var heide: bool = not winter and _nz.get_noise_2d(x * 3.0 + 70.0, z * 3.0) > 0.18 and rng.randf() < 0.75
		var key := "%s|%d|%d" % ["h" if heide else "g", floori(x / 24.0), floori(z / 24.0)]
		if not zellen.has(key):
			zellen[key] = []
		zellen[key].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.55, 1.05), s)), v(x, gelaende(x, z) - 0.02, z)))
	for key: String in zellen:
		var n := HdPlants.many("Gras", zellen[key], { "bright": 0.85 } if key.begins_with("g") else { "bright": 0.7, "tint": Color(0.75, 0.42, 0.62) }, false)
		n.visibility_range_end = 62.0
		n.visibility_range_end_margin = 14.0
		n.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		add_child(n)

# ---------------- Karte ----------------
func map_info() -> Dictionary:
	var shapes: Array = []
	shapes.append({ "t": "rect", "r": Rect2(-75, -64, 170, 18), "fill": 1.0, "w": 2.0 })
	shapes.append({ "t": "rect", "r": Rect2(HUT.x - 3.6, HUT.z - 3.6, 7.2, 7.2), "fill": 1.0, "w": 2.0 })
	shapes.append({ "t": "rect", "r": Rect2(29, -25.2, 23.4, 6.4), "fill": 0.5, "w": 1.2 })
	shapes.append({ "t": "rect", "r": Rect2(-61.6, -39.6, 7.2, 7.2), "fill": 1.0, "w": 2.0 })
	shapes.append({ "t": "rect", "r": Rect2(60, 63, 8, 6), "fill": 1.0, "w": 1.5 })
	shapes.append({ "t": "water", "r": Rect2(15, 70, 80, 58), "label": "Der See" })
	for pts in PATHS:
		shapes.append({ "t": "path", "pts": pts, "w": 2.6 })
	shapes.append({ "t": "fence", "pts": [Vector2(89.5, -46), Vector2(89.5, 126)] })
	shapes.append({ "t": "wall", "pts": [Vector2(-6, 122), Vector2(6, 122)] })
	shapes.append({ "t": "trees", "pts": trees.filter(func(p): return p.x > -100 and p.y < 140) })
	shapes.append({ "t": "lamps", "pts": lamps })
	for l in [["Schlossportal", Vector2(0, -42), 24, 0.0], ["Hagrids Hütte", Vector2(-38, 22), 20, 0.0], ["Kürbisbeet", Vector2(-27, 47), 16, 0.0],
			["Verbotener Wald", Vector2(-62, 70), 22, -PI / 2], ["→ Quidditch-Feld", Vector2(78, 4), 18, 0.0],
			["↓ nach Hogsmeade", Vector2(0, 116), 18, 0.0], ["Gewächshäuser", Vector2(40, -28), 16, 0.0], ["Peitschende Weide", Vector2(46, 26), 14, 0.0],
			["Eulerei", Vector2(-58, -28), 16, 0.0], ["Bootshaus", Vector2(64, 60), 14, 0.0]]:
		shapes.append({ "t": "label", "text": l[0], "p": l[1], "size": l[2], "rot": l[3] })
	return { "title": "Die Ländereien", "bounds": Rect2(-72, -50, 166, 180), "shapes": shapes, "ylo": Y - 5.0, "yhi": Y + 30.0 }

func _process(_dt: float) -> void:
	if fahne:
		var zt := Time.get_ticks_msec() * 0.001
		fahne.rotation.y = 0.7 + 0.35 * sin(zt * 0.31) + 0.14 * sin(zt * 1.13)
	if smoke:
		smoke.emitting = g != null and g.active != null and g.active.global_position.y < -200.0
