# Wandspiegel mit echtem Spiegelbild: eine zweite Kamera steht spiegelverkehrt hinter der Wand und schaut durch den Spiegelstreifen.
# Läuft nur, wenn der Blick wirklich in Spiegelnähe ist – sonst kostet er nichts.
class_name Spiegel
extends Node3D

const NUR_ECHT := 9         # Ebene für Sprechtexte: im Spiegel wären sie seitenverkehrt zu lesen

var vp: SubViewport
var cam: Camera3D
var mat: ShaderMaterial
var fenster: Rect2          # Streifen in Weltkoordinaten (x, y)
var ebene := 0.0            # z der Glasfläche, Blickseite ist −z
var dreh := Basis()         # hängt der Spiegel anders herum: alles wird in seinem eigenen Raum gerechnet
var nah := 7.5
var versatz := Vector3.ZERO   # Nerhegeb: die zweite Kamera schaut auf eine Bühne an anderer Stelle
var eigen: Environment        # … mit eigener Stimmung

# glas = Spiegel-Modelle, die alle in derselben Wand hängen (Blick nach −z)
static func bauen(eltern: Node3D, glas: Array, yaw := 0.0) -> Spiegel:
	var s := Spiegel.new()
	s.dreh = Basis(Vector3.UP, yaw)
	var zu := Transform3D(s.dreh.inverse(), Vector3.ZERO)
	s.name = "Spiegelbild"
	eltern.add_child(s)
	var a := AABB()
	for mi: MeshInstance3D in glas:
		var b: AABB = (zu * mi.global_transform) * mi.mesh.get_aabb()
		a = b if a.size == Vector3.ZERO else a.merge(b)
	s.fenster = Rect2(a.position.x, a.position.y, a.size.x, a.size.y)
	s.ebene = a.position.z + a.size.z * 0.5
	s.vp = SubViewport.new()
	s.vp.size = Vector2i(1536, maxi(64, int(1536.0 * a.size.y / a.size.x)))
	s.vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	s.vp.positional_shadow_atlas_size = 2048
	s.vp.msaa_3d = Viewport.MSAA_2X
	s.add_child(s.vp)
	s.cam = Camera3D.new()
	s.cam.current = true
	s.vp.add_child(s.cam)
	s.mat = ShaderMaterial.new()
	s.mat.shader = load("res://shaders/spiegel.gdshader")
	s.mat.set_shader_parameter("bild", s.vp.get_texture())
	s.mat.set_shader_parameter("fenster", Vector4(a.position.x, a.position.y, a.size.x, a.size.y))
	s.mat.set_shader_parameter("dreh", s.dreh.inverse())
	for mi: MeshInstance3D in glas:
		for i in mi.mesh.get_surface_count():
			if mi.mesh.surface_get_material(i) == HdProps.material("Spiegelglas"):
				mi.set_surface_override_material(i, s.mat)
	return s

func _process(_dt: float) -> void:
	var haupt := get_viewport().get_camera_3d()
	if haupt == null:
		return
	var e := dreh.inverse() * haupt.global_position
	var tief := ebene - e.z
	var c := fenster.get_center()
	var weg := Vector3(maxf(0.0, absf(e.x - c.x) - fenster.size.x * 0.5), maxf(0.0, absf(e.y - c.y) - fenster.size.y * 0.5), tief).length()
	var laeuft := is_visible_in_tree() and tief > 0.1 and weg < nah and haupt.is_position_behind(dreh * Vector3(clampf(e.x, fenster.position.x, fenster.end.x), c.y, ebene + 4.0)) == false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if laeuft else SubViewport.UPDATE_DISABLED
	mat.set_shader_parameter("an", 1.0 if laeuft else 0.0)
	if not laeuft:
		return
	cam.environment = eigen if eigen else _umgebung(haupt)
	cam.cull_mask = haupt.cull_mask if versatz == Vector3.ZERO else Sicht.maske(e.y + versatz.y)      # die Bühne liegt in einer anderen Sichtebene
	cam.cull_mask = (cam.cull_mask & ~(1 << NUR_ECHT)) | (1 << 18)      # Texte weg; wer für die Hauptkamera zu nah steht, spiegelt sich trotzdem
	cam.global_transform = Transform3D(dreh, dreh * Vector3(e.x, e.y, ebene + tief) + versatz)
	cam.set_frustum(fenster.size.y, Vector2(c.x - e.x, c.y - e.y), maxf(0.06, tief + 0.02), 40.0)

# dieselbe Stimmung wie im Raum, aber ohne die teuren Zutaten
var _env: Environment
var _env_von: Environment
func _umgebung(haupt: Camera3D) -> Environment:
	var e := haupt.environment if haupt.environment else haupt.get_world_3d().environment
	if e != _env_von or _env == null:
		_env_von = e
		_env = e.duplicate() if e else Environment.new()
		_env.ssr_enabled = false; _env.ssao_enabled = false; _env.ssil_enabled = false; _env.sdfgi_enabled = false
		_env.volumetric_fog_enabled = false; _env.glow_enabled = false
	elif e:
		_env.ambient_light_energy = e.ambient_light_energy; _env.ambient_light_color = e.ambient_light_color
	return _env
