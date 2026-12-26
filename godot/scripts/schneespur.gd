# Fußspuren im Schnee (Kapitel 3): Schuhsohlen von Filch, Pfoten von Mrs. Norris. Verwehen nach rund einer Minute.
class_name Schneespur
extends MultiMeshInstance3D

const MAX := 160
const DAUER := 70.0
var g
var draussen: Callable            # (Position) -> bool: liegt hier Schnee?
var wer: Node3D
var katze := false
var _alt := Vector3.INF
var _seite := 1.0
var _nr := 0
var _zeit := PackedFloat32Array()

func _init(game, figur: Node3D, ist_katze: bool, frei: Callable) -> void:
	g = game
	wer = figur
	katze = ist_katze
	draussen = frei
	_zeit.resize(MAX)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var q := PlaneMesh.new()
	q.size = Vector2(0.075, 0.08) if katze else Vector2(0.15, 0.36)
	var m := Prints.material(Prints.pfote() if katze else Prints.shoe(), Color(0.1, 0.12, 0.19))
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	m.roughness = 1.0
	m.vertex_color_use_as_albedo = true
	q.material = m
	mm.mesh = q
	mm.instance_count = MAX
	for k in MAX:
		mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
	multimesh = mm
	layers = 2                       # überall sichtbar, nicht nach Höhe einsortiert
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-200, -400, -200), Vector3(400, 900, 400))

func _process(dt: float) -> void:
	for k in MAX:
		if _zeit[k] > 0.0:
			_zeit[k] -= dt
			multimesh.set_instance_color(k, Color(1, 1, 1, clampf(_zeit[k] / 12.0, 0.0, 1.0) * 0.92))
	if not is_instance_valid(wer) or not wer.visible:
		return
	var p := wer.global_position
	if _alt == Vector3.INF or p.distance_to(_alt) > 3.0:      # Start oder Ortswechsel
		_alt = p
		return
	var d := Vector3(p.x - _alt.x, 0, p.z - _alt.z)
	if d.length() < (0.17 if katze else 0.68):
		return
	_alt = p
	if not (wer as CharacterBody3D).is_on_floor() or not draussen.call(p):
		return
	# Boden genau treffen (Treppen, Hänge)
	var ray := PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.4, 0), p + Vector3(0, -0.6, 0), 1, [(wer as CharacterBody3D).get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	var up: Vector3 = hit.normal if hit else Vector3.UP
	if up.y < 0.7:
		return
	var v := (d - up * d.dot(up)).normalized()
	var x := up.cross(v).normalized()
	_seite = -_seite
	var pos: Vector3 = (hit.position if hit else p) + x * _seite * (0.035 if katze else 0.11) + up * 0.042
	multimesh.set_instance_transform(_nr, global_transform.affine_inverse() * Transform3D(Basis(x * _seite, up, v), pos))
	_zeit[_nr] = DAUER
	_nr = (_nr + 1) % MAX
