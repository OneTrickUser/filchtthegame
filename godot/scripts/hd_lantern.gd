# Filchs Sturmlaterne: hängt an der rechten Hand und pendelt; hat er die Hände voll, hängt sie am Gürtel.
class_name HdLantern
extends Node3D

var light: OmniLight3D
var hand: BoneAttachment3D
var hip: BoneAttachment3D
var at_hip := false
var _k := 0.0
var swing := Vector2.ZERO
var swing_v := Vector2.ZERO
var p0 := Vector3.INF
var v0 := Vector3.ZERO

static func attach(sk: Skeleton3D) -> HdLantern:
	var l := HdLantern.new()
	l.name = "Laterne"
	l.top_level = true
	l.hand = BoneAttachment3D.new()
	l.hand.bone_name = "finger3-2.R"
	sk.add_child(l.hand)
	l.hip = BoneAttachment3D.new()
	l.hip.bone_name = "root"
	sk.add_child(l.hip)
	l.hip.add_child(l)
	var m: Node3D = load("res://assets/char/laterne.glb").instantiate()
	l.add_child(m)
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.layers = 3
		CharMats.lantern(mi)
	l.light = OmniLight3D.new()
	l.light.light_color = Color(1.0, 0.66, 0.34)
	l.light.omni_range = 7.0
	l.light.light_energy = 0.0
	l.light.light_size = 0.05
	l.light.shadow_bias = 0.08
	l.light.position = Vector3(0, -0.2, 0)
	l.add_child(l.light)
	return l

func set_on(on: bool) -> void:
	for mi: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if String(mi.name).begins_with("Flamme"):
			mi.visible = on
		for i in mi.mesh.get_surface_count():
			var m := mi.get_surface_override_material(i) as ShaderMaterial
			if m:
				m.set_shader_parameter("on", 1.0 if on else 0.0)

func _process(dt: float) -> void:
	if not visible or not is_inside_tree() or dt <= 0.0:
		return
	_k = move_toward(_k, 1.0 if at_hip else 0.0, dt * 4.0)
	var sk := hand.get_parent() as Skeleton3D
	var yb := sk.global_basis.orthonormalized()
	var hp := hand.global_position + Vector3(0, 0.004, 0) + yb * Vector3(0.016, 0, 0)
	var bp := hip.global_position + yb * Vector3(-0.235, 0.05, 0.10)
	var p := hp.lerp(bp, smoothstep(0.0, 1.0, _k))
	if p0 == Vector3.INF or p.distance_to(p0) > 1.0:
		p0 = p
		v0 = Vector3.ZERO
	var v := (p - p0) / dt
	var acc := ((v - v0) / dt).limit_length(25.0)
	p0 = p
	v0 = v
	var la := yb.inverse() * acc
	swing_v += (Vector2(la.z, -la.x) * 0.05 - swing * 38.0 - swing_v * 3.2) * minf(dt, 0.033)
	swing = (swing + swing_v * minf(dt, 0.033)).limit_length(0.3)
	global_transform = Transform3D(yb * Basis(Vector3.RIGHT, swing.x) * Basis(Vector3.BACK, swing.y), p)
