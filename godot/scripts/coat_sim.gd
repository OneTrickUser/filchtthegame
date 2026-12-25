class_name CoatSim
extends SkeletonModifier3D
# Mantelschoß als kleines Stoffgitter (Verlet): hängt am Gürtel, schwingt nach und wird von den Beinen weggedrückt.
const NC := 16
const NR := 6
var sk: Skeleton3D
var rest := PackedVector3Array()      # Ruhelage relativ zum Becken-Knochen
var pos := PackedVector3Array()
var prev := PackedVector3Array()
var bones := PackedInt32Array()
var root := -1
var root_rest: Transform3D
var leg := PackedInt32Array()
var len_v := PackedFloat32Array()
var len_h := PackedFloat32Array()
var leg_rest: Array[Transform3D] = []
var gw := PackedVector4Array()         # Formvorgabe: x = Bein-Anteil, y = Oberschenkel-Anteil, z = links-Anteil
var last := Vector3.INF
var acc := 0.0

func _setup() -> bool:
	sk = get_skeleton()
	if sk == null:
		return false
	root = sk.find_bone("root")
	root_rest = sk.get_bone_global_rest(root)
	for c in NC:
		for r in NR:
			var b := sk.find_bone("rock_%d_%d" % [c, r])
			bones.append(b)
			rest.append(root_rest.affine_inverse() * sk.get_bone_global_rest(b).origin)
	for s in ["L", "R"]:
		for n in ["upperleg01.", "lowerleg01.", "foot."]:
			leg.append(sk.find_bone(n + s))
	for b in leg:
		leg_rest.append(sk.get_bone_global_rest(b).affine_inverse() * root_rest)
	var mid := Vector3.ZERO
	for c in NC:
		mid += rest[c * NR] / NC
	for i in NC * NR:
		var tr := float(i % NR) / (NR - 1)
		var back := clampf(0.5 - (rest[i].z - mid.z) / 0.2, 0.0, 1.0)
		gw.append(Vector4((0.80 + 0.08 * back) * tr, 1.0 - (0.30 + 0.35 * back) * tr, clampf(0.5 + (rest[i].x - mid.x) / 0.18, 0.0, 1.0), 0))
	for i in NC * NR:
		len_v.append(rest[i].distance_to(rest[i - 1]) if i % NR > 0 else 0.0)
		len_h.append(rest[i].distance_to(rest[(i + NR) % (NC * NR)]))
	return true

func step(dt: float) -> void:
	if bones.is_empty() and not _setup():
		return
	var gt := sk.global_transform
	var rt := gt * sk.get_bone_global_pose(root)
	var n := NC * NR
	if pos.is_empty() or last.distance_to(rt.origin) > 1.0:
		pos.resize(n)
		for i in n:
			pos[i] = rt * rest[i]
		prev = pos.duplicate()
		acc = 1.0 / 60.0
	last = rt.origin
	acc = minf(acc + dt, 0.05)
	var h := 1.0 / 90.0
	if acc < h:
		return
	var L := PackedVector3Array()
	for b in leg:
		L.append(gt * sk.get_bone_global_pose(b).origin)
	var ctr := (L[0] + L[3]) * 0.5
	var LT: Array[Transform3D] = []
	for k in 6:
		LT.append(gt * sk.get_bone_global_pose(leg[k]) * leg_rest[k])
	var goal := PackedVector3Array()
	goal.resize(n)
	for i in n:
		var g := gw[i]
		var gl := (LT[0] * rest[i]) * g.y + (LT[1] * rest[i]) * (1.0 - g.y)
		var gr := (LT[3] * rest[i]) * g.y + (LT[4] * rest[i]) * (1.0 - g.y)
		goal[i] = (rt * rest[i]).lerp(gr.lerp(gl, g.z), g.x)
	while acc >= h:
		acc -= h
		for i in n:
			var r := i % NR
			if r == 0:
				prev[i] = pos[i]
				pos[i] = goal[i]
				continue
			var v := (pos[i] - prev[i]) * 0.90
			prev[i] = pos[i]
			# Schwerkraft + leichte Formtreue (dicker Wollstoff), oben steifer als am Saum
			pos[i] += v.limit_length(0.12) + Vector3(0, -7.0 * h * h, 0) + (goal[i] - pos[i]) * lerpf(0.30, 0.10, float(r) / (NR - 1))
		for it in 3:
			for i in n:
				var r := i % NR
				var k := (i + NR) % n
				if r > 0:
					_link(i - 1, i, len_v[i], 0.0 if r == 1 else 0.5, 0.9)
					_link(i, k, len_h[i], 0.5, 0.35)
			for i in n:
				if i % NR == 0:
					continue
				for s in 2:
					_collide(i, L[s * 3], L[s * 3 + 1], 0.088 if i % NR == 1 else 0.100, ctr)
					_collide(i, L[s * 3 + 1], L[s * 3 + 2], 0.088, ctr)

func _link(a: int, b: int, l: float, wa: float, stiff: float) -> void:
	var d := pos[b] - pos[a]
	var e := d.length()
	if e < 0.0001:
		return
	d *= (e - l) / e * stiff
	pos[a] += d * wa
	pos[b] -= d * (1.0 - wa)

func _collide(i: int, a: Vector3, b: Vector3, rad: float, ctr: Vector3) -> void:
	var ab := b - a
	var p := pos[i]
	var q := a + ab * clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	var d := p - q
	if d.length_squared() > rad * rad:
		return
	# immer nach außen (weg von der Körpermitte), damit der Stoff nie auf die falsche Beinseite rutscht
	var o := Vector3(p.x - ctr.x, 0.0, p.z - ctr.z).normalized()
	o = (o - ab * (o.dot(ab) / ab.length_squared()))
	var od := d.dot(o)
	if od < 0.0:
		d -= o * od * 2.0
	d = (d + o * 0.03).normalized()
	pos[i] = q + d * rad

func apply_pose() -> void:
	if pos.is_empty():
		return
	var inv := (sk.global_transform * sk.get_bone_global_pose(root)).affine_inverse()
	var P := PackedVector3Array()
	P.resize(NC * NR)
	for i in NC * NR:
		P[i] = inv * pos[i]
	for c in NC:
		for r in NR:
			var i := c * NR + r
			var u := c * NR + maxi(r - 1, 0)
			var w := c * NR + mini(r + 1, NR - 1)
			var e := ((c + 1) % NC) * NR + r
			var f := ((c + NC - 1) % NC) * NR + r
			var A := _frame(rest[w] - rest[u], rest[e] - rest[f])
			var B := _frame(P[w] - P[u], P[e] - P[f])
			sk.set_bone_pose(bones[i], Transform3D(B * A.transposed(), P[i]))

func _frame(down: Vector3, side: Vector3) -> Basis:
	var y := down.normalized()
	var z := side.cross(y).normalized()
	return Basis(y.cross(z), y, z)

func _process_modification() -> void:
	step(get_process_delta_time())
	apply_pose()
