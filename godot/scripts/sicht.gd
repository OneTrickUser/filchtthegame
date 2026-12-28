class_name Sicht
extends Node
# Leistung: 1) Die Bereiche liegen übereinander in einer Welt (Schloss y 0, Räume y -40, Ländereien y -300, Halle y 200, Dorf y 400).
#    Jeder bekommt eine eigene Sichtebene, gezeichnet (und beschattet) wird nur der Bereich, in dem die Kamera steht.
# 2) Kleinkram verschwindet, sobald er nur noch wenige Bildpunkte groß wäre. 3) Lampen in der Ferne werfen keinen Schatten.
const EBENE_0 := 10                    # Ebenen 11–15 gehören den Bereichen, 1 bleibt für alles Bewegliche
const PRO_BILD := 250
var g
var neu: Array = []                    # frisch hinzugekommene Knoten (warten, bis sie am Platz sind)
var bewegt: Array = []                 # Requisiten, die vielleicht noch umziehen
var i_bew := 0

func setup(gg) -> void:
	g = gg
	process_priority = 100
	get_tree().node_added.connect(_dazu)

func _dazu(n: Node) -> void:
	if n is GeometryInstance3D or n is OmniLight3D or n is SpotLight3D:
		neu.append([n, Time.get_ticks_msec() + 350])

static func bereich(y: float) -> int:
	return 0 if y < -150.0 else (1 if y < -5.5 else (2 if y < 100.0 else (3 if y < 300.0 else 4)))

# was eine Kamera in dieser Höhe sieht: Bewegliches und ihren Bereich, nie die ausgeblendete Figur (Ebene 18, Kamera zu nah)
static func maske(y: float) -> int:
	return ((0xFFFFF & ~(0x1F << EBENE_0)) | (1 << (EBENE_0 + bereich(y)))) & ~(1 << 18)

func faktor() -> float:
	return [90.0, 130.0, 170.0][int(g.settings.v.quality)] if g.settings else 170.0

func _process(_dt: float) -> void:
	var jetzt := Time.get_ticks_msec()
	var k := 0
	while k < neu.size() and k < PRO_BILD and neu[k][1] <= jetzt:
		if is_instance_valid(neu[k][0]):
			_einordnen(neu[k][0])
		k += 1
	if k > 0:
		neu = neu.slice(k)
	for j in mini(PRO_BILD / 5, bewegt.size()):
		i_bew = (i_bew + 1) % bewegt.size()
		var n = bewegt[i_bew]
		if not is_instance_valid(n):
			bewegt[i_bew] = bewegt[-1]
			bewegt.pop_back()
			if bewegt.is_empty():
				break
			continue
		if (n as Node3D).is_inside_tree():
			_ebene(n)
	var cam := get_viewport().get_camera_3d()
	if cam:
		var ma := maske(cam.global_position.y) if g.castle != null else 0xFFFFF & ~(1 << 18)
		if cam.cull_mask != ma:
			cam.cull_mask = ma

func _ebene(n: VisualInstance3D) -> void:
	var bb := n.global_transform * n.get_aabb() if n is GeometryInstance3D else AABB(n.global_position, Vector3.ZERO)
	# sehr hohe Netze (Gelände mit Bergen) nach dem Fußpunkt einordnen, sonst zählt die Mitte
	var y := bb.get_center().y if bb.size.y < 40.0 else bb.position.y + 5.0
	var e := 1 << (EBENE_0 + bereich(y))
	if n.layers != e:
		n.layers = e

func _einordnen(n: VisualInstance3D) -> void:
	if not n.is_inside_tree() or g.level_root == null or not g.level_root.is_ancestor_of(n):
		return
	var lebt := false                  # gehört zu einer Figur
	var gebaut := false                # gehört fest zu einem Gebäude
	var p: Node = n
	while p != g.level_root:
		if p is CharacterBody3D or p is Skeleton3D or p is Npc or p.has_meta("hd"):
			lebt = true
			break
		if p == g.castle or p is Annex or p is Grounds:
			gebaut = true
		p = p.get_parent()
	if g.castle != null and not lebt and n.layers == 1:
		_ebene(n)
		if not gebaut:
			bewegt.append(n)
	if n is Light3D:
		if not lebt and not n.distance_fade_enabled:
			n.distance_fade_enabled = true
			n.distance_fade_begin = maxf(42.0, n.omni_range * 3.0) if n is OmniLight3D else 60.0
			n.distance_fade_length = 12.0
			n.distance_fade_shadow = [9.0, 15.0, 20.0][int(g.settings.v.quality)]
		return
	if lebt and n is MeshInstance3D and n.mesh and n.skin and n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON and not n.has_meta("schatten"):
		_schatten(n)
	if lebt or n is Schneespur or n is GPUParticles3D or n is Label3D or n.visibility_range_end > 0.0:
		return
	var gr := 0.0
	var weit := 0.0
	var sk: Vector3 = n.global_transform.basis.get_scale()
	if n is MultiMeshInstance3D:
		if n.multimesh == null or n.multimesh.mesh == null:
			return
		gr = (n.multimesh.mesh.get_aabb().size * sk).length()
		weit = (n.get_aabb().size * sk).length() * 0.5
	elif n is MeshInstance3D and n.mesh:
		gr = (n.mesh.get_aabb().size * sk).length()
	if gr <= 0.0 or sk.x < 0.05:
		return
	if gr < 0.09 and n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON and not n.has_meta("schatten"):
		_schatten(n)
	if gr < 1.6:
		n.visibility_range_end = maxf(9.0, gr * faktor()) + weit

# Fein modellierte Teile werfen ihren Schatten über eine grobe Fassung (kostet in jedem Schattendurchgang ein Vielfaches weniger)
var _dreiecke := {}
var _einfach := StandardMaterial3D.new()
func _schatten(n: GeometryInstance3D) -> void:
	var me: Mesh = n.multimesh.mesh if n is MultiMeshInstance3D else (n as MeshInstance3D).mesh
	if not me is ArrayMesh:
		return
	if not _dreiecke.has(me):
		var z := 0
		for i in me.get_surface_count():
			z += me.surface_get_array_index_len(i) / 3
		_dreiecke[me] = z
	if _dreiecke[me] < (15000 if n is MeshInstance3D and n.skin else 2500):
		return
	var c: GeometryInstance3D
	if n is MultiMeshInstance3D:
		c = MultiMeshInstance3D.new()
		c.multimesh = n.multimesh
	else:
		c = MeshInstance3D.new()
		c.mesh = me
	var schlicht := n.material_override == null or not _durchsichtig(n.material_override)
	for i in me.get_surface_count():
		var ma: Material = n.get_surface_override_material(i) if n is MeshInstance3D else null
		schlicht = schlicht and not _durchsichtig(ma if ma else me.surface_get_material(i))
	if schlicht:
		c.material_override = _einfach
	else:
		c.material_override = n.material_override
		if n is MeshInstance3D:
			for i in me.get_surface_count():
				c.set_surface_override_material(i, n.get_surface_override_material(i))
	c.set_meta("schatten", true)
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	c.lod_bias = 0.15
	c.layers = n.layers
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(c, false, Node.INTERNAL_MODE_BACK)
	if n is MeshInstance3D and n.skin:
		c.skin = n.skin
		c.skeleton = c.get_path_to(n.get_node(n.skeleton))

func _durchsichtig(m: Material) -> bool:
	if m is BaseMaterial3D:
		return m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or m.cull_mode == BaseMaterial3D.CULL_DISABLED
	if m is ShaderMaterial and m.shader:
		var pf: String = m.shader.resource_path.get_file()
		return not (pf.begins_with("tri") or pf.begins_with("armor") or pf.begins_with("mail"))
	return false
