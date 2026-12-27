# Körper-Haltungen über den Mocap-Animationen: Kopf drehen, Arme/Beine per IK (Mopp, Tragen, Basteln, Sitzen, Reden).
# Läuft als SkeletonModifier3D nach der Animation und vor der Mantelphysik.
class_name HdBody
extends SkeletonModifier3D

var head_yaw := 0.0
var head_pitch := 0.0
var lean := 0.0                         # Oberkörper vor
var twist := 0.0                        # Oberkörper drehen
var hand := [Vector3.ZERO, Vector3.ZERO]  # Ziele links/rechts (Modellraum)
var hand_w := [0.0, 0.0]
var palm := [Vector3.ZERO, Vector3.ZERO]  # wohin die Finger zeigen (ZERO = egal)
var griff := [0.0, 0.0]                 # Faust schließen (Laterne, Mopp)
var achse := [Vector3.ZERO, Vector3.ZERO] # Griffachse: liegt längs am Stiel (ZERO = egal)
var sit := 0.0
var foot_y := 0.07
var sitz_vor := 0.43                    # sitzend: Füße so weit vor der Hüfte …
var sitz_hoch := 0.0                    # … und so hoch über dem Boden (Seifenkiste: ausgestreckte Beine)
var limp := 0.0
var k := 1.0                            # Körpermaß (Kinder kleiner)
var sk: Skeleton3D
var b := {}
var krumm := {}

func _b(n: String) -> int:
	if not b.has(n):
		b[n] = sk.find_bone(n)
	return b[n]

# Achse, um die sich ein Finger zur Handfläche krümmt (in der Ruhelage zeigt die Handfläche nach unten)
func _krumm(fn: String, handg: int) -> Vector3:
	if not krumm.has(fn):
		var r := sk.get_bone_global_rest(_b(fn)).origin
		var kid := _b(fn.replace("-1.", "-2.")) if fn.contains("-1.") else -1
		var d := (sk.get_bone_global_rest(kid).origin - r) if kid >= 0 else (r - sk.get_bone_global_rest(handg).origin)
		krumm[fn] = d.normalized().cross(Vector3.DOWN).normalized()
	return krumm[fn]

func _turn(bone: String, q: Quaternion) -> void:
	var i := _b(bone)
	if i < 0:
		return
	var g := sk.get_bone_global_pose(i)
	sk.set_bone_global_pose(i, Transform3D(Basis(q) * g.basis, g.origin))

func _process_modification() -> void:
	sk = get_skeleton()
	if sk == null or _b("head") < 0:
		return
	if absf(lean) > 0.001 or absf(twist) > 0.001:
		for n in ["spine04", "spine02", "spine01"]:
			_turn(n, Quaternion(Vector3.UP, twist / 3.0) * Quaternion(Vector3.RIGHT, lean / 3.0))
	if absf(head_yaw) > 0.001 or absf(head_pitch) > 0.001 or absf(lean) > 0.001:
		for n in ["neck01", "neck03", "head"]:
			_turn(n, Quaternion(Vector3.UP, head_yaw / 3.0) * Quaternion(Vector3.RIGHT, (head_pitch - lean * 0.7) / 3.0))
	for s in 2:
		var e: String = [".L", ".R"][s]
		var sx := 1.0 if s == 0 else -1.0
		if hand_w[s] > 0.001:
			_ik("upperarm01" + e, "lowerarm01" + e, "wrist" + e, hand[s], Vector3(sx * 0.8, -0.7, -0.45), hand_w[s])
			if palm[s] != Vector3.ZERO:
				var i := _b("wrist" + e)
				var f := _b("finger3-1" + e)
				if f >= 0:
					var g := sk.get_bone_global_pose(i)
					var d := (sk.get_bone_global_pose(f).origin - g.origin).normalized()
					var fz := (palm[s] as Vector3).normalized()
					_turn("wrist" + e, Quaternion.IDENTITY.slerp(Quaternion(d, fz), hand_w[s]))
					if achse[s] != Vector3.ZERO:      # Handfläche an den Stiel drehen
						var jetzt := sk.get_bone_global_pose(i).basis.orthonormalized() * _krumm("finger3-1" + e, i)
						jetzt = (jetzt - fz * jetzt.dot(fz)).normalized()
						var soll: Vector3 = (achse[s] - fz * (achse[s] as Vector3).dot(fz)).normalized()
						_turn("wrist" + e, Quaternion(fz, jetzt.signed_angle_to(soll, fz) * hand_w[s]))
		if griff[s] > 0.001:
			for fi in range(1, 6):
				for g in 3:
					var fn := "finger%d-%d%s" % [fi, g + 1, e]
					var bi := _b(fn)
					if bi < 0:
						continue
					var a: float = ([0.25, 0.45, 0.5] if fi == 1 else [0.95, 1.25, 0.85])[g]
					var ax := _krumm(fn, _b("wrist" + e))
					sk.set_bone_pose_rotation(bi, sk.get_bone_pose_rotation(bi).slerp(Quaternion(ax, a), griff[s]))
		if sit > 0.001:
			var hip := sk.get_bone_global_pose(_b("upperleg01" + e)).origin
			var tgt := Vector3(sx * 0.13 * k, foot_y + sitz_hoch, hip.z + sitz_vor * k)
			_ik("upperleg01" + e, "lowerleg01" + e, "foot" + e, tgt, Vector3(sx * 0.12, 0.6, 1.0), sit)
			var fi := _b("foot" + e)
			var fg := sk.get_bone_global_pose(fi)
			var fr := sk.get_bone_global_rest(fi)
			sk.set_bone_global_pose(fi, Transform3D(fg.basis.orthonormalized().slerp(fr.basis.orthonormalized(), sit), fg.origin))

# Zwei-Knochen-IK: Wurzel, Gelenk, Ende -> Ziel; Knick zeigt Richtung pole
func _ik(ra: String, rb: String, rc: String, tgt: Vector3, pole: Vector3, w: float) -> void:
	var ia := _b(ra)
	var ib := _b(rb)
	var ic := _b(rc)
	if ia < 0 or ib < 0 or ic < 0:
		return
	var a := sk.get_bone_global_pose(ia).origin
	var p := sk.get_bone_global_pose(ib).origin
	var c := sk.get_bone_global_pose(ic).origin
	var l1 := a.distance_to(p)
	var l2 := p.distance_to(c)
	var to := tgt - a
	var dist := clampf(to.length(), absf(l1 - l2) + 0.02, (l1 + l2) * 0.995)
	var dir := to.normalized()
	var side := (pole - dir * pole.dot(dir)).normalized()
	var x := (l1 * l1 - l2 * l2 + dist * dist) / (2.0 * dist)
	var h := sqrt(maxf(0.0, l1 * l1 - x * x))
	var el := a + dir * x + side * h
	var q1 := Quaternion.IDENTITY.slerp(Quaternion((p - a).normalized(), (el - a).normalized()), w)
	var g := sk.get_bone_global_pose(ia)
	sk.set_bone_global_pose(ia, Transform3D(Basis(q1) * g.basis, g.origin))
	var p2 := sk.get_bone_global_pose(ib).origin
	var c2 := sk.get_bone_global_pose(ic).origin
	var want := (a + dir * dist - p2).normalized()
	var q2 := Quaternion.IDENTITY.slerp(Quaternion((c2 - p2).normalized(), want), w)
	g = sk.get_bone_global_pose(ib)
	sk.set_bone_global_pose(ib, Transform3D(Basis(q2) * g.basis, g.origin))
