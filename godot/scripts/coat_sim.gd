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
var bein_alt := PackedVector3Array()
var wach := 1.0
var geduckt := 0.0          # 0 aufrecht … 1 schleicht: schwerer, ruhiger Fall
var rad_dir := PackedVector3Array()
var goal0 := PackedVector3Array()
var L0 := PackedVector3Array()
var aus := PackedVector3Array()       # geglättete Lage im Beckenraum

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
		rad_dir.append(Vector3(rest[i].x - mid.x, 0.0, rest[i].z - mid.z).normalized())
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
		goal0 = PackedVector3Array()
		aus = PackedVector3Array()
	# Figur bewegt sich mit: der Stoff rechnet im mitgeführten Raum und spürt nur einen Teil des Fahrtwinds
	last = rt.origin
	dt = clampf(dt, 0.0, 0.05)
	if dt <= 0.0:
		return
	var teile := maxi(1, ceili(dt * 90.0 - 0.01))      # immer ganze Teilschritte, sonst ruckelt es im Wechsel
	var h := dt / teile
	var L := PackedVector3Array()
	for b in leg:
		L.append(gt * sk.get_bone_global_pose(b).origin)
	var LT: Array[Transform3D] = []
	for k in 6:
		LT.append(gt * sk.get_bone_global_pose(leg[k]) * leg_rest[k])
	var goal := PackedVector3Array()
	goal.resize(n)
	for i in n:
		var g := gw[i]
		g.y = lerpf(g.y, 1.0 - (1.0 - g.y) * 0.45, geduckt)      # geduckt hängt der Schoß an den Oberschenkeln, nicht an den Waden
		var gl := (LT[0] * rest[i]) * g.y + (LT[1] * rest[i]) * (1.0 - g.y)
		var gr := (LT[3] * rest[i]) * g.y + (LT[4] * rest[i]) * (1.0 - g.y)
		goal[i] = (rt * rest[i]).lerp(gr.lerp(gl, g.z), g.x)
	var aussen := PackedVector3Array()
	aussen.resize(n)
	for i in n:
		aussen[i] = rt.basis * rad_dir[i]
		if i % NR > 0:                 # die Formvorgabe selbst darf nicht im Bein stecken
			for k in 2:
				for s in 2:
					goal[i] = _raus(goal[i], L[s * 3], L[s * 3 + 1], 0.100, aussen[i])
					goal[i] = _raus(goal[i], L[s * 3 + 1], L[s * 3 + 2], 0.088, aussen[i])
	if goal0.size() != n:
		goal0 = goal.duplicate(); L0 = L.duplicate()
	var goal1 := goal
	var L1 := L
	# Beine in Ruhe (vor allem geduckt, wo Knie und Schwerkraft gegeneinander drücken): Stoff kommt zum Liegen statt zu wackeln
	var tempo := 0.0
	for i in L.size():
		tempo += (gt.affine_inverse() * L[i]).distance_to(bein_alt[i] if bein_alt.size() == L.size() else gt.affine_inverse() * L[i]) / dt / L.size()
	bein_alt.resize(L.size())
	for i in L.size():
		bein_alt[i] = gt.affine_inverse() * L[i]
	wach = lerpf(wach, smoothstep(0.03, 0.5, tempo), 1.0 - exp(-dt * (12.0 if tempo > 0.2 else 4.0)))
	var ruhe := pow(lerpf(0.30, lerpf(0.90, 0.62, geduckt), wach), h * 90.0)
	# gebeugte Knie: Hosenbein braucht mehr Platz im Schoß
	var knie := 0.0
	for s in 2:
		knie = maxf(knie, (L[s * 3 + 1] - L[s * 3]).angle_to(L[s * 3 + 2] - L[s * 3 + 1]))
	var dick := 0.020 * smoothstep(0.5, 1.2, knie)
	var zug := h * 90.0
	for teil in teile:
		var u := float(teil + 1) / teile             # Ziel und Beine gleiten zwischen den Bildern mit
		goal = PackedVector3Array(); goal.resize(n)
		for i in n:
			goal[i] = goal0[i].lerp(goal1[i], u)
		L = PackedVector3Array()
		for i in L1.size():
			L.append(L0[i].lerp(L1[i], u))
		for i in n:
			var r := i % NR
			if r == 0:
				prev[i] = pos[i]
				pos[i] = goal[i]
				continue
			var v := (pos[i] - prev[i]) * ruhe
			prev[i] = pos[i]
			# Schwerkraft + leichte Formtreue (dicker Wollstoff), oben steifer als am Saum
			pos[i] += v.limit_length(0.12) + Vector3(0, -7.0 * h * h, 0) + (goal[i] - pos[i]) * minf(0.6, lerpf(0.30, 0.10, float(r) / (NR - 1)) * zug)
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
					_collide(i, L[s * 3], L[s * 3 + 1], (0.088 if i % NR == 1 else 0.100) + dick, aussen[i])
					_collide(i, L[s * 3 + 1], L[s * 3 + 2], 0.088 + dick, aussen[i])
	goal0 = goal1
	L0 = L1
	# Ausgabe im Beckenraum leicht glätten: nimmt das letzte Zittern, der Schwung bleibt
	var inv := rt.affine_inverse()
	var f := 1.0 - exp(-dt * lerpf(5.0, lerpf(26.0, 13.0, geduckt), wach))
	if aus.size() != n:
		aus.resize(n)
		f = 1.0
	for i in n:
		aus[i] = aus[i].lerp(inv * pos[i], 1.0 if i % NR == 0 else f)
	# das Glätten darf den Stoff nicht wieder ins Bein ziehen
	var Li := PackedVector3Array()
	for q in L1:
		Li.append(inv * q)
	for i in n:
		if i % NR > 0:
			for s in 2:
				aus[i] += (_raus(aus[i], Li[s * 3], Li[s * 3 + 1], 0.086 + dick, rad_dir[i]) - aus[i]).limit_length(0.025)
				aus[i] += (_raus(aus[i], Li[s * 3 + 1], Li[s * 3 + 2], 0.080 + dick, rad_dir[i]) - aus[i]).limit_length(0.025)

func _link(a: int, b: int, l: float, wa: float, stiff: float) -> void:
	var d := pos[b] - pos[a]
	var e := d.length()
	if e < 0.0001:
		return
	d *= (e - l) / e * stiff
	pos[a] += d * wa
	pos[b] -= d * (1.0 - wa)

func _raus(p: Vector3, a: Vector3, b: Vector3, rad: float, o: Vector3) -> Vector3:
	# Punkt aus einem Bein herausschieben. o = feste Außenrichtung der Stoffbahn, damit der Stoff nie die Seite wechselt
	var ab := b - a
	var q := a + ab * clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	var d := p - q
	var l := d.length()
	if l > rad:
		return p
	o = (o - ab * (o.dot(ab) / ab.length_squared())).normalized()
	# je tiefer der Stoff im Bein oder auf der falschen Seite steckt, desto mehr zählt „außen“ statt „nächste Stelle“
	var w := smoothstep(-rad, rad * 0.35, d.dot(o)) * smoothstep(rad * 0.15, rad * 0.75, l)
	return q + o.lerp(d / maxf(l, 0.0001), w).normalized() * rad

func _collide(i: int, a: Vector3, b: Vector3, rad: float, o: Vector3) -> void:
	var ab_ := (_raus(pos[i], a, b, rad, o) - pos[i]) * 0.6
	pos[i] += ab_
	prev[i] += ab_ * 0.92            # Anstoßen gibt keinen Schwung

func apply_pose() -> void:
	if aus.is_empty():
		return
	var P := aus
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
