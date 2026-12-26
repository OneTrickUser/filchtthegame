# HD-Filch hinter derselben Schnittstelle wie Rig (crouch, tinker, mopping, sit …), damit alle Story-Skripte unverändert laufen.
class_name RigHD
extends Rig

var anim: AnimCtl
var body: HdBody
var vy := 0.0
var climb_ref := {}
var mop_xf := Transform3D()      # Mopp im Modellraum; die Hände greifen per IK an den Stiel
var laterne_in_hand := false
var _w := [0.0, 0.0]
var _lean := 0.0
var _land := false

func _init(m: Node3D, k: String) -> void:
	super(m, k)
	limp = false
	anim = m.get_meta("anim")
	body = m.get_meta("body")

func land() -> void:
	anim.land()

func animate(speed: float, dt: float, t: float) -> void:
	var tt := t + idle_ph
	anim.update(dt, speed, air, crouch, vy, climb_ref)
	var bob := 0.0
	if limp and speed > 0.05:
		bob = -0.022 * maxf(0.0, sin(tt * 5.5))
	var drop := 0.0
	if sit > 0.01:
		var hip := 0.895
		drop = sit * (maxf(0.0, hip - 0.10 - seat_h) if seat_h >= 0.0 else sit_drop)
		body.foot_y = 0.075 + drop
	model.position.y = base_y + bob + step_off - drop
	body.sit = sit
	# Zielhaltung der Arme
	var tl := Vector3.ZERO
	var tr := Vector3.ZERO
	var wl := 0.0
	var wr := 0.0
	var lean := 0.0
	var tw := 0.0
	var hy := head_yaw
	var hp := 0.0
	body.palm = [Vector3.ZERO, Vector3.ZERO]
	body.achse = [Vector3.ZERO, Vector3.ZERO]
	if mopping:
		var w := sin(t * 3.2) * mop_sweep
		var headp := Vector3(w * 0.36 + 0.05, 0.0, 0.66 + absf(cos(t * 3.2)) * 0.05)
		var top := Vector3(0.0 - w * 0.05, 1.36, 0.24)
		var up := (top - headp).normalized()
		var bx := up.cross(Vector3(0, 0, 1)).normalized()
		mop_xf = Transform3D(Basis(bx, up, bx.cross(up)), headp)
		# rechte Hand oben, linke weiter unten; die Finger liegen um den Stiel
		var fr := Vector3(0.38, -0.12, 0.90).normalized()
		var fl := Vector3(-0.30, -0.30, 0.90).normalized()
		tr = headp + up * 1.32 - fr * 0.085 + Vector3(-0.030, 0, 0)
		tl = headp + up * 1.05 - fl * 0.085 + Vector3(0.030, 0, 0)
		body.palm = [fl, fr]
		body.achse = [-up, up]
		wl = 1.0; wr = 1.0
		lean = 0.30
		tw = w * 0.22
		hp = 0.25
	elif tinker:
		tl = Vector3(0.12 + cos(t * 4.0) * 0.03, 0.98 + sin(t * 5.0) * 0.05, 0.42)
		tr = Vector3(-0.12, 0.98 + cos(t * 5.0) * 0.06, 0.42 + sin(t * 4.0) * 0.03)
		wl = 1.0; wr = 1.0; lean = 0.3; hp = 0.2
	elif carrying:
		tl = Vector3(0.20, 1.02, 0.36); tr = Vector3(-0.20, 1.02, 0.36)
		body.palm = [Vector3(-0.35, 0.0, 1.0), Vector3(0.35, 0.0, 1.0)]
		wl = 1.0; wr = 1.0; lean = -0.05
	elif idle_type == "wand" and speed < 0.05:
		var g := _sm((sin(t * 1.3) + 0.3) / 0.8)
		tr = Vector3(-0.22, 1.15 + 0.22 * g, 0.42 + 0.08 * g)
		body.palm = [Vector3.ZERO, Vector3(0, 0.25, 1.0)]
		wr = 0.9
	elif sit > 0.5:
		tl = Vector3(0.12, 0.98 , 0.26); tr = Vector3(-0.12, 0.98, 0.26)
		tl.y = 0.93; tr.y = 0.93
		wl = 1.0; wr = 1.0
	elif talk and speed < 0.05:
		var g2 := sin(tt * 2.6)
		tl = Vector3(0.24, 1.10 + g2 * 0.06, 0.34 + g2 * 0.03)
		wl = 0.75
	if talk:
		hp += sin(tt * 6.0) * 0.03
	if not is_zero_approx(wl): body.hand[0] = tl
	if not is_zero_approx(wr): body.hand[1] = tr
	var k := minf(1.0, dt * 9.0)
	var gr := 1.0 if mopping or (laterne_in_hand and not carrying and not tinker and idle_type != "wand") else 0.0
	body.griff = [lerpf(body.griff[0], 1.0 if mopping else 0.0, k), lerpf(body.griff[1], gr, k)]
	_w[0] = lerpf(_w[0], wl, k)
	_w[1] = lerpf(_w[1], wr, k)
	_lean = lerpf(_lean, lean, k)
	body.hand_w = [_w[0], _w[1]]
	body.lean = _lean
	body.twist = tw
	body.head_yaw = lerpf(body.head_yaw, hy, k)
	body.head_pitch = lerpf(body.head_pitch, hp, k)
