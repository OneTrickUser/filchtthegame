# Gespenst-Look für Figuren: perlgrau, durchscheinend, schwebend. Benutzung: var gs := Gespenst.an(npc)
class_name Gespenst
extends Node

var mats: Array[ShaderMaterial] = []
var npc: Node3D
var hoch := 0.22
var da := 1.0: set = _da
var ziel := 1.0
var t := randf() * 9.0
var wiegen := true

static func an(n: Node3D, hoch_ := 0.22) -> Gespenst:
	var s := Gespenst.new()
	s.name = "Gespenst"
	s.npc = n
	s.hoch = hoch_
	if n is Npc:
		(n as Npc).geist = true
	var sh: Shader = load("res://shaders/gespenst.gdshader")
	var schon := {}
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for si in mi.mesh.get_surface_count():
			var src: Material = mi.material_override if mi.material_override else mi.get_active_material(si)
			if src == null:
				continue
			if not schon.has(src):
				schon[src] = s._mat(sh, src, String(mi.mesh.surface_get_material(si).resource_name) if mi.mesh.surface_get_material(si) else "")
			if mi.material_override:
				mi.material_override = schon[src]
			else:
				mi.set_surface_override_material(si, schon[src])
	n.add_child(s)
	return s

func _mat(sh: Shader, src: Material, nm: String) -> Material:
	if nm == "Glas":
		return src
	var m := ShaderMaterial.new()
	m.shader = sh
	var tex: Texture2D = null
	var ton := Color(0.5, 0.5, 0.5)
	if src is BaseMaterial3D:
		tex = (src as BaseMaterial3D).albedo_texture
		ton = (src as BaseMaterial3D).albedo_color
	else:
		var q := src as ShaderMaterial
		for u in ["t_hair", "t_farbe", "t_eye", "t_diff"]:          # Haare, Haut, Augen, Stoffe
			if q.get_shader_parameter(u) is Texture2D:
				tex = q.get_shader_parameter(u)
				break
		for u in ["tint", "ton"]:
			if q.get_shader_parameter(u) is Color:
				ton = q.get_shader_parameter(u)
		if q.shader.resource_path.ends_with("/hair.gdshader"):
			m.set_shader_parameter("haar", true)
			ton = Color(ton.r * 1.4, ton.g * 1.4, ton.b * 1.4)
		elif nm == "Haut":
			ton = Color(1.25, 1.25, 1.25)
		elif nm == "Auge":
			m.set_shader_parameter("auge", true)
		elif nm not in ["Haarkappe", "Krawatte"]:
			ton = Color(ton.r * 1.9 + 0.12, ton.g * 1.9 + 0.12, ton.b * 1.9 + 0.12)
			m.set_shader_parameter("kante", 0.12)
	m.set_shader_parameter("t_alb", tex if tex else _weiss())
	m.set_shader_parameter("ton", ton)
	mats.append(m)
	return m

static var _w: ImageTexture
static func _weiss() -> Texture2D:
	if _w == null:
		var im := Image.create(4, 4, false, Image.FORMAT_RGBA8)
		im.fill(Color.WHITE)
		_w = ImageTexture.create_from_image(im)
	return _w

func _da(v: float) -> void:
	da = v
	for m in mats:
		m.set_shader_parameter("da", v)
	if npc:
		npc.visible = v > 0.01

func weg() -> void:
	ziel = 0.0

func _process(dt: float) -> void:
	t += dt
	if not is_equal_approx(da, ziel):
		da = move_toward(da, ziel, dt * 1.1)
	if npc == null or not npc.is_inside_tree():
		return
	var mo: Node3D = npc.model if npc is Npc else npc
	if wiegen and npc is Npc:
		mo.position.y = hoch + 0.05 * sin(t * 1.3)
	for m in mats:
		m.set_shader_parameter("fuss", npc.global_position.y + (hoch if npc is Npc else 0.0))
