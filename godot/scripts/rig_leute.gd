# HD-Schüler/-Lehrer hinter derselben Schnittstelle wie Rig. Maße hängen an der Körpergröße; weit weg wird seltener bewegt.
class_name RigLeute
extends Rig

var anim: AnimCtl
var body: HdBody
var sk: Skeleton3D
var k := 1.0                   # Körpermaß relativ zu 1,75 m
var hip := 0.9
var sh := Vector3(0.18, 1.4, 0.0)      # linke Schulter
var _acc := 0.0
var _w := [0.0, 0.0]
var _lean := 0.0
var _start := randf()
var mop_xf := Transform3D()

func _init(m: Node3D, kd: String) -> void:
	super(m, kd)
	limp = false
	anim = m.get_meta("anim")
	body = m.get_meta("body")
	sk = m.get_meta("skel")
	sh = sk.get_bone_global_rest(sk.find_bone("upperarm01.L")).origin
	hip = sk.get_bone_global_rest(sk.find_bone("upperleg01.L")).origin.y
	k = sh.y / 1.40
	anim.mass = k
	if anim.tree:
		anim.tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL

func vorspulen(dt: float) -> void:
	if anim.tree and anim.tree.is_inside_tree() and anim.tree.active:
		anim.tree.advance(dt)

# Punkt relativ zur Schulter (x nach außen, y hoch, z vor), in Körpermaßen
func _pt(side: int, x: float, y: float, z: float) -> Vector3:
	return Vector3((sh.x + x * k) * (1.0 if side == 0 else -1.0), sh.y + y * k, sh.z + z * k)

func animate(speed: float, dt: float, t: float) -> void:
	_acc += dt
	var step := 0.0
	var cam: Camera3D = model.get_viewport().get_camera_3d() if model.is_inside_tree() else null
	if cam:
		var d := model.global_position - cam.global_position
		var far := d.length()
		if far > 6.0 and d.normalized().dot(-cam.global_basis.z) < 0.25:
			step = 0.3
		elif far > 45.0:
			step = 0.25
		elif far > 26.0:
			step = 0.1
		elif far > Leute.FERN:
			step = 0.05
		elif far > 9.0 and speed < 0.05:
			step = 0.033
	if _acc + 0.0001 < step and _start <= 0.0:
		return
	dt = _acc
	_acc = 0.0
	var erst := _start > 0.0
	if erst:                        # nicht alle im Gleichtakt
		vorspulen(_start * 4.0)
		_start = 0.0
	var tt := t * idle_rate + idle_ph
	anim.update(dt, speed, air, crouch, 0.0, climb_ref_leer)
	var drop := 0.0
	if sit > 0.01:
		drop = sit * (maxf(0.0, hip - 0.09 * k - seat_h) if seat_h >= 0.0 else sit_drop * k)
		body.foot_y = sk.get_bone_global_rest(sk.find_bone("foot.L")).origin.y + drop
	model.position.y = base_y + step_off - drop - crouch * 0.12 * k
	body.sit = maxf(sit, 0.0)
	body.k = k
	var tl := Vector3.ZERO
	var tr := Vector3.ZERO
	var wl := 0.0
	var wr := 0.0
	var lean := crouch * 0.45
	var tw := 0.0
	var hy := head_yaw
	var hp := 0.0
	body.palm = [Vector3.ZERO, Vector3.ZERO]
	var still := speed < 0.05
	if mopping:                       # Mopp vor dem Körper hin und her (gleiche Haltung wie Filch, in Körpermaßen)
		var w := sin(t * 3.4)
		var kopf := Vector3(w * 0.34, 0.0, 0.66 + absf(cos(t * 3.4)) * 0.05) * k
		var top := Vector3(-w * 0.05, 1.36, 0.24) * k
		var up := (top - kopf).normalized()
		var bx := up.cross(Vector3(0, 0, 1)).normalized()
		mop_xf = Transform3D(Basis(bx, up, bx.cross(up)).scaled(Vector3.ONE * k), kopf)
		var fr := Vector3(0.38, -0.12, 0.90).normalized()
		var fl := Vector3(-0.30, -0.30, 0.90).normalized()
		tr = kopf + (up * 1.32 - fr * 0.085 + Vector3(-0.030, 0, 0)) * k
		tl = kopf + (up * 1.05 - fl * 0.085 + Vector3(0.030, 0, 0)) * k
		body.palm = [fl, fr]
		wl = 1.0; wr = 1.0; lean += 0.12; tw = w * 0.10; hp = 0.16
	elif tinker:
		tl = _pt(0, -0.06 + cos(t * 4.0) * 0.03, -0.40 + sin(t * 5.0) * 0.05, 0.40)
		tr = _pt(1, -0.06, -0.40 + cos(t * 5.0) * 0.06, 0.40 + sin(t * 4.0) * 0.03)
		wl = 1.0; wr = 1.0; lean += 0.3; hp = 0.2
	elif carrying:
		tl = _pt(0, 0.0, -0.36, 0.34); tr = _pt(1, 0.0, -0.36, 0.34)
		body.palm = [Vector3(-0.35, 0.0, 1.0), Vector3(0.35, 0.0, 1.0)]
		wl = 1.0; wr = 1.0; lean = -0.05
	elif sit > 0.5:
		var ruhe := 0.5 + 0.5 * sin(tt * 0.35)
		var ly: float = (hip + 0.11 * k) - sh.y          # Hände auf den Oberschenkeln
		tl = Vector3(0.12 * k, sh.y + ly, sh.z + (0.25 + 0.03 * ruhe) * k); tr = Vector3(-0.12 * k, sh.y + ly, sh.z + 0.27 * k)
		wl = 1.0; wr = 1.0
		if idle_type == "schreiben" and not talk:      # am Pult: Feder kratzt, Kopf über dem Blatt
			var denkt := smoothstep(0.72, 0.9, sin(tt * 0.31))
			tl = Vector3(0.16 * k, 0.80, sh.z + 0.42 * k)
			tr = Vector3(-0.06 * k + 0.05 * sin(tt * 0.7) + 0.008 * sin(tt * 13.0), 0.80 + 0.012 * absf(sin(tt * 9.0)), sh.z + (0.44 + 0.015 * sin(tt * 11.0)) * k).lerp(_pt(1, 0.04, -0.02, 0.2), denkt)
			lean += 0.24 * (1.0 - denkt); hp = 0.36 - 0.5 * denkt; hy += 0.12 * sin(tt * 0.7)
		elif talk or idle_type == "talk":
			var g := sin(tt * 2.3)
			tr = _pt(1, 0.02, -0.24 + 0.07 * g, 0.34 + 0.04 * sin(tt * 1.7))
			body.palm[1] = Vector3(0.1, 0.35, 1.0)
	elif still:
		match idle_type:
			"wand":
				var g := _sm((sin(t * 1.3) + 0.3) / 0.8)
				tr = _pt(1, 0.02, -0.28 + 0.24 * g, 0.40 + 0.08 * g)
				body.palm[1] = Vector3(0, 0.25, 1.0)
				wr = 0.95
			"arms":
				tl = Vector3(-0.11 * k, sh.y - 0.29 * k, sh.z + 0.24 * k); tr = Vector3(0.11 * k, sh.y - 0.25 * k, sh.z + 0.27 * k)
				body.palm = [Vector3(-1.0, 0.15, 0.1), Vector3(1.0, 0.0, 0.0)]
				wl = 1.0; wr = 1.0; lean = -0.04
			"hips":
				tl = _pt(0, 0.06, -0.40, 0.06); tr = _pt(1, 0.06, -0.40, 0.06)
				body.palm = [Vector3(-0.8, -0.35, 0.7), Vector3(0.8, -0.35, 0.7)]
				wl = 1.0; wr = 1.0
			"scratch":
				var s := smoothstep(0.55, 0.8, sin(tt * 0.6))
				tr = _pt(1, -0.05, 0.24 + 0.015 * sin(t * 16.0), 0.02)
				wr = s; hp = 0.12 * s
			"tap":
				hp = 0.05 + 0.05 * sin(tt * 5.0)
			"sway":
				tw = 0.07 * sin(tt * 0.9)
			"look":
				hy += 0.45 * sin(tt * 0.5) * _sm(0.5 + 0.8 * sin(tt * 0.23))
			"listen":
				hp = 0.06 + 0.07 * maxf(0.0, sin(tt * 1.7)); tw = 0.03 * sin(tt * 0.4)
		if (talk or idle_type == "talk") and wr < 0.5:
			var a := sin(tt * 2.1)
			var h := _sm(0.6 + sin(tt * 0.5))
			tr = _pt(1, 0.03 + 0.05 * sin(tt * 1.3), -0.30 + 0.07 * a, 0.33 + 0.04 * cos(tt * 1.7))
			body.palm[1] = Vector3(-0.25, 0.3 + 0.3 * a, 1.0)
			wr = 0.9 * (h if not talk else 1.0)
			if talk:
				tl = _pt(0, 0.03, -0.33 + 0.05 * cos(tt * 1.9), 0.30)
				body.palm[0] = Vector3(0.25, 0.3, 1.0)
				wl = 0.8 * _sm(0.5 + sin(tt * 0.8))
	if talk:
		hp += sin(tt * 5.0) * 0.035
		hy += sin(tt * 1.1) * 0.05
	if wl > 0.0: body.hand[0] = tl
	if wr > 0.0: body.hand[1] = tr
	var q := 1.0 if erst else minf(1.0, dt * 7.0)
	_w[0] = lerpf(_w[0], wl, q)
	_w[1] = lerpf(_w[1], wr, q)
	_lean = lerpf(_lean, lean, q)
	body.hand_w = [_w[0], _w[1]]
	var gr := lerpf(body.griff[0], 1.0 if mopping else 0.0, q)
	body.griff = [gr, gr]
	body.lean = _lean
	body.twist = lerpf(body.twist, tw, q)
	body.head_yaw = lerpf(body.head_yaw, hy, q)
	body.head_pitch = lerpf(body.head_pitch, hp, q)
	vorspulen(dt)

const climb_ref_leer := {}
