# Schloss (Hof, Korridor, Galerie-Raum): Modell aus der Browser-Version + Kollisionsboxen, Licht, Fackeln.
# Enthält auch die Box-Geometrie-Abfragen (Boden, Sicht, Wegsuche), die die Story-Skripte brauchen.
class_name Castle
extends Node3D

const STEP_H := 0.55
var data: Dictionary
var colliders: Array = []      # {minX,maxX,minZ,maxZ,top,bottom}
var sight_boxes: Array = []
var dyn: Array = []            # {x,z,r} – bewegliche Hindernisse (Zwillinge, Kiste …)
var spots := {}
const CELL := 2.0
var _cells := {}               # Vector2i -> Array (Kollider, die die Zelle berühren)
var _cells_dirty := true
var bodies := {}               # Kollider-Dictionary -> StaticBody3D
var torches: Array = []
var flame_mat: ShaderMaterial
var glow_mat: ShaderMaterial
var t := 0.0

func build() -> void:
	name = "Castle"
	data = JSON.parse_string(FileAccess.get_file_as_string("res://world/castle.json"))
	for k in data.spots:
		var s: Array = data.spots[k]
		spots[k] = Vector3(s[0], s[1], s[2])
	sight_boxes = data.sightBoxes
	var w: Node3D = load("res://world/castle_rest.scn").instantiate()   # nur noch Berge, Wiese, Lichtstrahlen (tools/schloss_rest.gd)
	add_child(w)
	_fix_materials(w)
	_load_hd()
	for c in data.colliders:
		if c.top == 0.75 and c.maxX == 20 and c.minZ == 2.75:
			_becken()
			continue
		add_box_collider(c)
	# Sicherheitsboden weit unten (falls doch jemand durchrutscht)
	add_box_collider({ "minX": -60.0, "maxX": 60.0, "minZ": -90.0, "maxZ": 60.0, "top": -0.02, "bottom": -1.0 }, false)
	_make_torches()
	for a in data.armor:
		var arm: Node3D = make_armor()
		add_child(arm)
		arm.position = Vector3(a.p[0], a.p[1] + 0.15, a.p[2])
		arm.rotation.y = a.r
		_shadows(arm)
		add_box_collider({ "minX": a.p[0] - 0.5, "maxX": a.p[0] + 0.5, "minZ": a.p[2] - 0.5, "maxZ": a.p[2] + 0.5, "top": 2.2, "bottom": 0.0 })

# Plattenrüstung; Teile „helm“, „chest“, „shield“ sind einzeln (fallen in Kapitel 1 herunter)
# auch Arme und Schwert sind einzeln (für die Rüstung, die auseinanderfällt)
func make_armor() -> Node3D:
	return Armor.make()

# Die Rüstung, die in Kapitel 1 zerfällt: ab Kapitel 3 wieder zusammengesteckt, aber etwas schief
func geflickte_ruestung(g) -> void:
	var a := make_armor()
	g.lnode(a)
	a.global_position = spots.brokenArmor + Vector3(0, 0.15, 0)
	a.rotation.y = PI / 2
	(a.find_child("helm", true, false) as Node3D).rotation = Vector3(0.05, 0.42, -0.13)
	(a.find_child("chest", true, false) as Node3D).rotation = Vector3(0.0, -0.05, 0.03)
	(a.find_child("shield", true, false) as Node3D).rotate_object_local(Vector3.BACK, 0.16)
	_shadows(a)
	add_box_collider({ "minX": -3.8, "maxX": -2.8, "minZ": -42.5, "maxZ": -41.5, "top": 2.2, "bottom": 0.0 })

func _shadows(n: Node) -> void:
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

# HD-Schloss (tools/build_castle.py): Materialname → Fotoscan-Material [Art, Zielfarbe, Werte]
const HDM := {
	"Aussenwand": ["stone", Color(0.47, 0.41, 0.33), {"grime": 0.3, "blend_sharp": 8.0}],
	"Sockel": ["block", Color(0.37, 0.36, 0.33), {"grime": 0.35}],
	"Trim": ["trim", Color(0.5, 0.46, 0.38), {"scale": 0.5, "normal_strength": 0.55, "grime": 0.15}],
	"Dach": ["roof", Color(0.25, 0.24, 0.31)],
	"Pflaster": ["cobble", Color(0.42, 0.4, 0.36)],
	"Platten": ["slab", Color(0.42, 0.4, 0.36)],
	"Holz_Tuer": ["wood_dark", Color(0.24, 0.15, 0.09), {"rough_mul": 0.85}],
	"Eisen": ["iron", Color(0.16, 0.155, 0.16), {"rough_mul": 0.9}],
	"Ziegel": ["brick", Color(0.36, 0.2, 0.15)],
	"Skulptur": ["trim", Color(0.47, 0.46, 0.42), {"scale": 0.9, "normal_strength": 0.35}],
	"Rasen": ["grass", Color(0.15, 0.2, 0.08)],
	"Kies": ["gravel", Color(0.5, 0.42, 0.34)],
	"Holz_Bank": ["wood", Color(0.36, 0.22, 0.12)],
	"Terrakotta": ["plaster", Color(0.5, 0.26, 0.17), {"scale": 1.4}],
	"Innenwand": ["stone", Color(0.41, 0.33, 0.25), {"grime": 0.0, "scale": 0.4}],
	"Trim_Innen": ["trim", Color(0.4, 0.35, 0.29), {"scale": 0.55, "normal_strength": 0.5}],
	"Platten_Innen": ["flag", Color(0.32, 0.29, 0.25)],
	"Holz_Balken": ["beam", Color(0.22, 0.145, 0.095)],
	"Holz_Decke": ["wood_dark", Color(0.2, 0.13, 0.085)],
	"Holz_Taefel": ["panel", Color(0.25, 0.135, 0.08), {"grime": 0.0}],
	"Docht": ["sack", Color(0.09, 0.07, 0.05), {"scale": 5.0}],
}
static var _hdm := {}
static var _shafts := []      # Lichtschacht-Materialien, je Tageszeit getönt
static var _tint := Color.WHITE
static func shaft_tint(c: Color) -> void:
	_tint = c
	for e in _shafts:
		if is_instance_valid(e[0]):
			(e[0] as StandardMaterial3D).albedo_color = Color(e[1].r * c.r, e[1].g * c.g, e[1].b * c.b, e[1].a)

static func hd_material(nm: String) -> Material:
	if _hdm.has(nm):
		return _hdm[nm]
	var m: Material
	if HDM.has(nm):
		var h: Array = HDM[nm]
		m = HdMat.surf(h[0], h[1], h[2] if h.size() > 2 else {})
	elif nm == "Glas_Warm" or nm == "Glas_Dunkel":
		var g := ShaderMaterial.new()
		g.shader = load("res://shaders/glass.gdshader")
		g.set_shader_parameter("warm", 1.0 if nm == "Glas_Warm" else 0.0)
		g.set_shader_parameter("glow_energy", 1.6)
		g.set_shader_parameter("alpha_glass", 1.0 if nm == "Glas_Warm" else 0.94)
		g.set_shader_parameter("cell", 0.2)
		m = g
	elif nm.begins_with("Glas_"):       # Buntglas
		var s := ShaderMaterial.new()
		s.shader = load("res://shaders/stained.gdshader")
		var mot := nm.substr(5)
		s.set_shader_parameter("tex", load("res://assets/bilder/glas_%s.jpg" % ("stern" if mot == "Rosette" else mot)))
		s.set_shader_parameter("rosette", mot == "Rosette")
		m = s
	elif nm.begins_with("Banner_") or nm == "Laeufer":
		var c := StandardMaterial3D.new()
		c.albedo_texture = load("res://assets/bilder/%s.jpg" % ("laeufer" if nm == "Laeufer" else nm.to_lower()))
		c.normal_enabled = true
		c.normal_texture = HdMat.tex("wool_boucle", "nor_gl")
		c.uv1_scale = Vector3.ONE
		c.normal_scale = 0.6
		c.roughness = 0.95
		c.rim_enabled = true
		c.rim = 0.25
		c.rim_tint = 0.6
		c.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		m = c
	elif nm.begins_with("Bild"):
		var p := ShaderMaterial.new()
		p.shader = load("res://shaders/painting.gdshader")
		p.set_shader_parameter("kind", int(nm.substr(4)) % 3)
		p.set_shader_parameter("size", Vector2(1.2, 1.5))
		m = p
	elif nm == "Gold" or nm == "Rahmen":
		m = HdMat.paint(Color(0.72, 0.52, 0.22), "rusty_metal_02", 2.0, 0.55, 0.35)
		(m as StandardMaterial3D).metallic = 1.0
	elif nm == "Wasser":
		var w := ShaderMaterial.new()
		w.shader = load("res://shaders/wasser.gdshader")
		w.set_shader_parameter("ring", Vector2(18.35, 5.0))
		m = w
	else:
		var x := StandardMaterial3D.new()
		x.albedo_color = Color(0.2, 0.14, 0.08)
		m = x
	_hdm[nm] = m
	return m

func _load_hd() -> void:
	var w: Node3D = load("res://world/castle_hd.glb").instantiate()
	w.name = "HD"
	add_child(w)
	for mi: MeshInstance3D in w.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			mi.set_surface_override_material(i, hd_material(mi.mesh.surface_get_material(i).resource_name))
		var nm := String(mi.name)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if nm.contains("Glas_") or nm.contains("Wasser") or nm.contains("Laeufer") or nm.contains("Rasen") else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		# Kamera-Kollision (Ebene 3): Wände, Decken, Türme – nicht für Spielfiguren
		if nm.begins_with("k_") and not nm.contains("Glas_"):
			mi.create_trimesh_collision()
			for c in mi.get_children():
				if c is StaticBody3D:
					c.collision_layer = 4
					c.collision_mask = 0
	add_child(water_jet(Vector3(19.44, 3.27, 5.0), Vector3(18.35, 0.6, 5.0)))
	sign_label("Figuren-Galerie", Vector3(3.84, 3.14, -42.5), -PI / 2)
	_plants()

# Wasserstrahl im Bogen (von a nach b)
static func water_jet(a: Vector3, b: Vector3, r0 := 0.035, r1 := 0.075) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 18
	var m := 10
	for i in n + 1:
		var u := float(i) / n
		var p := Vector3(lerpf(a.x, b.x, u), lerpf(a.y, b.y, u * u), lerpf(a.z, b.z, u))
		var u2 := u + 0.01
		var tan := (Vector3(lerpf(a.x, b.x, u2), lerpf(a.y, b.y, u2 * u2), lerpf(a.z, b.z, u2)) - p).normalized()
		var sx := tan.cross(Vector3(0, 0, 1)).normalized()
		var sy := tan.cross(sx)
		for j in m + 1:
			var w := TAU * j / m
			var nr := sx * cos(w) + sy * sin(w)
			st.set_normal(nr)
			st.set_uv(Vector2(float(j) / m, u * 2.6))
			st.add_vertex(p + nr * lerpf(r0, r1, u))
	for i in n:
		for j in m:
			var k := i * (m + 1) + j
			for q in [k, k + 1, k + m + 1, k + 1, k + m + 2, k + m + 1]:
				st.add_index(q)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var mt := ShaderMaterial.new()
	mt.shader = load("res://shaders/wasser.gdshader")
	mt.set_shader_parameter("strahl", true)
	mi.material_override = mt
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

func sign_label(text: String, pos: Vector3, yaw: float) -> void:
	var l := Label3D.new()
	l.text = text
	l.font = load("res://fonts/Caladea-Bold.ttf")
	l.font_size = 64
	l.pixel_size = 0.0028
	l.modulate = Color(0.86, 0.68, 0.32)
	l.outline_size = 0
	l.position = pos
	l.rotation.y = yaw
	l.double_sided = false
	l.shaded = true
	add_child(l)

var gruen: Node3D                 # alles Gewachsene, im Winter ausgetauscht
func _plants(winter := false) -> void:
	gruen = Node3D.new()
	gruen.name = "Gruen"
	add_child(gruen)
	var o := { "snow": 0.8 } if winter else {}
	if winter:
		gruen.add_child(HdProps.make("Baum_Tot", Vector3(10.0, 0.04, 4.0), 0.4, { "scale": 0.92, "schnee": 0.8 }))
		gruen.add_child(HdProps.make("Baum_Tot", Vector3(4.4, 0.04, 11.2), 2.6, { "scale": 0.7, "schnee": 0.8 }))
	else:
		gruen.add_child(HdPlants.make("Baum_A", Vector3(10.0, 0.04, 4.0), 0.4, 1.08))
		gruen.add_child(HdPlants.make("Baum_B", Vector3(4.4, 0.04, 11.2), 2.0))
	for p in [Vector3(-6, 0.44, 18), Vector3(6, 0.44, 18), Vector3(18, 0.44, -12), Vector3(18, 0.44, 12), Vector3(-6, 0.44, -18), Vector3(6, 0.44, -18)]:
		gruen.add_child(HdPlants.make("Busch_A", p, p.x, 0.84, o))
	# Hecken genau auf den Kollisionsboxen
	var xf := []
	for c in data.colliders:
		if c.top == 0.55 and c.minX >= 1.9 and c.maxX <= 14.1:
			var lx: bool = c.maxX - c.minX > c.maxZ - c.minZ
			var L: float = (c.maxX - c.minX) if lx else (c.maxZ - c.minZ)
			var n := int(round(L))
			for k in n:
				var u: float = (k + 0.5) / n - 0.5
				var ctr := Vector3((c.minX + c.maxX) / 2.0 + (u * L if lx else 0.0), 0.05, (c.minZ + c.maxZ) / 2.0 + (0.0 if lx else u * L))
				xf.append(Transform3D(Basis(Vector3.UP, (0.0 if lx else PI / 2) + (PI if k % 2 else 0.0)) * Basis.from_scale(Vector3(L / n * 1.02, 1, 1)), ctr))
	gruen.add_child(HdPlants.many("Hecke", xf, o))
	# Gras auf den vier Beeten
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	xf = []
	while xf.size() < (260 if winter else 2600):
		var x := rng.randf_range(2.8, 13.2)
		var z := rng.randf_range(-1.2, 13.2)
		if absf(x - 8.0) < 1.2 or absf(z - 6.0) < 1.2:
			continue
		xf.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.28, 0.55)), Vector3(x, 0.05, z)))
	gruen.add_child(HdPlants.many("Gras", xf, {"bright": 0.62, "snow": 0.35} if winter else {"bright": 0.62}, false))
	# Efeu an den Mauern
	for e in [["Efeu_A", Vector3(-12.0, 8.9, -22.96), 0.0, 0.85], ["Efeu_A", Vector3(18.6, 0, 19.95), PI, 1.1], ["Efeu_A", Vector3(-18.4, 0, 19.95), PI, 1.15], ["Efeu_B", Vector3(-14.5, 0, 19.95), PI, 0.8],
			["Efeu_A", Vector3(-19.95, 0, 5.6), PI / 2, 1.1], ["Efeu_B", Vector3(-19.95, 0, 17.6), PI / 2, 1.2], ["Efeu_A", Vector3(19.95, 0, -10.4), -PI / 2, 1.0], ["Efeu_A", Vector3(19.95, 0, 10.2), -PI / 2, 1.0], ["Efeu_B", Vector3(15.6, 0, -19.95), 0.0, 1.2], ["Efeu_A", Vector3(9.4, 0, -19.95), 0.0, 1.0]]:
		gruen.add_child(HdPlants.make(e[0], e[1], e[2], e[3], { "snow": 0.3 } if winter else {}))
	# Wald rund ums Schloss (nur Silhouette)
	var fir := [[], []]
	for i in 70:
		var a := rng.randf() * TAU
		var r := rng.randf_range(44.0, 95.0)
		var p := Vector3(cos(a) * r, -0.3, sin(a) * r)
		if absf(p.x) < 30.0 and p.z < 0.0 and p.z > -76.0 or absf(p.x) < 9.0 and p.z > 30.0 and p.z < 56.0:
			continue
		(fir[i % 2] as Array).append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.3)), p))
	gruen.add_child(HdPlants.many("Tanne_A", fir[0], { "snow": 0.7 } if winter else {}))
	gruen.add_child(HdPlants.many("Tanne_C", fir[1], { "snow": 0.7 } if winter else {}))

# Kapitel 3: Schnee auf Dächern, Mauern, Brunnen und Pflaster, kahle Bäume, verschneite Hecken
static var _winter := {}
func winter() -> void:
	gruen.queue_free()
	_plants(true)
	for mi: MeshInstance3D in get_node("HD").find_children("*", "MeshInstance3D", true, false):
		var nm := String(mi.name)
		if nm.contains("korridor") or nm.contains("galerie") or nm.contains("decke"):
			continue
		for i in mi.mesh.get_surface_count():
			var art: String = mi.mesh.surface_get_material(i).resource_name
			var m := _winter_mat(art)
			if m:
				mi.set_surface_override_material(i, m)
	for mi: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if mi.mesh and mi.mesh.get_surface_count() > 0 and mi.mesh.surface_get_material(0) and mi.mesh.surface_get_material(0).resource_name == "HD_wiese":
			mi.set_surface_override_material(0, HdMat.surf("snow", Color(0.6, 0.62, 0.68)))

static func _winter_mat(art: String) -> Material:
	if _winter.has(art):
		return _winter[art]
	var m: Material = null
	if art == "Rasen":
		m = HdMat.surf("snow", Color(0.6, 0.62, 0.68))
	elif HDM.has(art) and not art.contains("Innen") and not art.begins_with("Holz_B") and not art.begins_with("Holz_D") and not art.begins_with("Holz_T") and art != "Docht":
		var h: Array = HDM[art]
		var o: Dictionary = (h[2] as Dictionary).duplicate() if h.size() > 2 else {}
		o["snow"] = {"Pflaster": 0.62, "Platten": 0.55, "Dach": 1.0, "Kies": 0.8}.get(art, 0.9)
		m = HdMat.surf(h[0], h[1], o)
	_winter[art] = m
	return m

# Aus dem alten Modell bleiben nur Berge, Wiese, Wolken, Lichtschächte und der Wasserstrahl
func _keep_old(mi: MeshInstance3D) -> bool:
	var nm := String(mi.name)
	if nm.begins_with("ADD_"):
		return true
	return mi.mesh.surface_get_material(0).resource_name in ["HD_berg", "HD_wiese"]

func _fix_materials(root: Node) -> void:
	_shafts.clear()
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if not _keep_old(mi):
			mi.queue_free()
			continue
		var nm := String(mi.name)
		var add := nm.begins_with("ADD_")
		var special := add
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if special:
			var m := (mi.mesh.surface_get_material(0) as StandardMaterial3D).duplicate() as StandardMaterial3D
			if add:
				m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
				m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
				m.cull_mode = BaseMaterial3D.CULL_DISABLED
				m.disable_fog = true
				_shafts.append([m, m.albedo_color])
				shaft_tint(_tint)
			mi.set_surface_override_material(0, m)
		elif mi.mesh.surface_get_material(0).resource_name == "HD_wiese":
			mi.set_surface_override_material(0, HdMat.surf("grass", Color(0.24, 0.32, 0.14)))
		else:
			mi.set_surface_override_material(0, HdMat.surf("rock", Color(0.2, 0.23, 0.29), {"scale": 0.02, "snow": 0.7}))

func _is_transparent(mi: MeshInstance3D) -> bool:
	for i in mi.mesh.get_surface_count():
		var m := mi.mesh.surface_get_material(i) as BaseMaterial3D
		if m and m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			return true
	return false

# ---------------- Kollision ----------------
func add_box_collider(c: Dictionary, register := true, layer := 1) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = layer
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	var bottom: float = c.get("bottom", 0.0)
	sh.size = Vector3(c.maxX - c.minX, c.top - bottom, c.maxZ - c.minZ)
	cs.shape = sh
	b.add_child(cs)
	b.position = Vector3((c.minX + c.maxX) / 2.0, (c.top + bottom) / 2.0, (c.minZ + c.maxZ) / 2.0)
	add_child(b)
	if register:
		colliders.append(c)
		bodies[c] = b
		_cells_dirty = true
	return b

# Wandbrunnen: Rand als Ring aus Kästen, innen steht man wirklich im Wasser (vorher ein Klotz – man schwebte)
const BRUNNEN := Vector3(20.0, 0.62, 5.0)       # Mitte an der Wand, y = Wasserspiegel
func _becken() -> void:
	var n := 14
	for i in n:
		var a := PI / 2 + PI * (i + 0.5) / n
		var ex := signf(cos(a)) * pow(absf(cos(a)), 0.72)
		var ez := signf(sin(a)) * pow(absf(sin(a)), 0.72)
		var p := Vector2(20.0 + ex * 2.87, 5.0 + ez * 2.12)
		add_box_collider({ "minX": p.x - 0.24, "maxX": minf(20.0, p.x + 0.24), "minZ": p.y - 0.24, "maxZ": p.y + 0.24, "top": 0.77, "bottom": 0.0 })
	add_box_collider({ "minX": 17.3, "maxX": 20.0, "minZ": 3.0, "maxZ": 7.0, "top": 0.12, "bottom": 0.0 })

func spritzer(p: Vector3, k: float) -> void:
	var s := GPUParticles3D.new()
	add_child(s)
	s.global_position = Vector3(p.x, BRUNNEN.y, p.z)
	s.amount = int(40 * k) + 6
	s.lifetime = 0.7
	s.one_shot = true
	s.explosiveness = 0.95
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3.UP
	pm.spread = 42.0
	pm.initial_velocity_min = 1.0
	pm.initial_velocity_max = 1.6 + 2.2 * k
	pm.gravity = Vector3(0, -9.8, 0)
	pm.scale_min = 0.4
	pm.scale_max = 1.1
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.22
	s.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.07, 0.07)
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.albedo_color = Color(0.8, 0.88, 0.96, 0.7)
	m.albedo_texture = Station.puff_tex()
	q.material = m
	s.draw_pass_1 = q
	s.emitting = true
	get_tree().create_timer(1.4).timeout.connect(s.queue_free)

func im_brunnen(p: Vector3) -> bool:
	return p.y < BRUNNEN.y - 0.1 and p.y > -0.5 and p.x > 17.2 and Vector2((p.x - 20.0) / 2.6, (p.z - 5.0) / 1.9).length() < 1.05

func remove_collider(c: Dictionary) -> void:
	colliders.erase(c)
	_cells_dirty = true
	if bodies.has(c):
		bodies[c].queue_free()
		bodies.erase(c)

func add_collider_again(c: Dictionary) -> void:
	if not colliders.has(c):
		add_box_collider(c)

# ---------------- Fackeln ----------------
func _make_torches() -> void:
	flame_mat = ShaderMaterial.new()
	flame_mat.shader = load("res://shaders/flame.gdshader")
	glow_mat = ShaderMaterial.new()
	glow_mat.shader = load("res://shaders/glow.gdshader")
	var i := 0
	for p in data.torches:
		add_torch(Vector3(p[0], p[1], p[2]), i % 2 == 0)
		i += 1
	# Hof: warme Lichtinseln neben Tor und Türen
	for p in [Vector3(-5.85, 3.3, -19.55), Vector3(5.85, 3.3, -19.55), Vector3(19.55, 3.3, 0.6), Vector3(-19.55, 3.3, 9.6), Vector3(-19.55, 4.4, -4.6), Vector3(-6.0, 3.3, 19.55), Vector3(6.0, 3.3, 19.55)]:
		add_torch(p, false, 0.0)

# Fackel mit Flamme, Glühen, Funken und flackerndem Licht (side: Richtung zur Wand, 0 = aus der Lage geraten)
func add_torch(pos: Vector3, shadow := false, side := 0.0) -> void:
	var fl := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.4, 0.62)
	fl.mesh = q
	var fm: ShaderMaterial = flame_mat.duplicate()
	fm.set_shader_parameter("seed", randf() * 10.0)
	fl.material_override = fm
	fl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fl.position = pos + Vector3(0, 0.05, 0)
	add_child(fl)
	var gl := MeshInstance3D.new()
	var q2 := QuadMesh.new()
	q2.size = Vector2(2.0, 2.0)
	gl.mesh = q2
	gl.material_override = glow_mat
	gl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gl.position = pos
	add_child(gl)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.62, 0.3)
	l.omni_range = 11.0
	l.omni_attenuation = 1.3
	l.light_energy = 2.2
	l.shadow_enabled = shadow
	l.light_volumetric_fog_energy = 0.6
	if side == 0.0:
		side = -1.0 if pos.x < 0 else 1.0
	l.position = pos + Vector3(-side * 0.35, -0.1, 0)
	add_child(l)
	var sp := GPUParticles3D.new()
	sp.amount = 10
	sp.lifetime = 1.4
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3.UP
	pm.spread = 15.0
	pm.initial_velocity_min = 0.4
	pm.initial_velocity_max = 0.9
	pm.gravity = Vector3(0, 0.3, 0)
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.06
	pm.scale_min = 0.5
	pm.scale_max = 1.0
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 0.75, 0.3, 1))
	ramp.set_color(1, Color(1, 0.3, 0.05, 0))
	var gt := GradientTexture1D.new()
	gt.gradient = ramp
	pm.color_ramp = gt
	sp.process_material = pm
	var em := QuadMesh.new()
	em.size = Vector2(0.034, 0.034)
	var emm := StandardMaterial3D.new()
	emm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	emm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	emm.albedo_texture = Station.puff_tex()          # rund und weich statt viereckig
	emm.billboard_keep_scale = true
	emm.vertex_color_use_as_albedo = true
	emm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	em.material = emm
	sp.draw_pass_1 = em
	sp.position = pos + Vector3(0, 0.2, 0)
	add_child(sp)
	torches.append({ "fl": fl, "light": l, "ph": randf() * 10.0, "pos": pos, "rest": [gl, sp] })
	_torch_holder(pos, side)

# Fackel löschen oder anzünden (Bonusgeschichte 1973)
func fackel(i: int, an: bool) -> void:
	var o: Dictionary = torches[i]
	o.aus = not an
	for n: Node3D in [o.fl, o.light] + o.rest:
		n.visible = an

# Fackelhalter: sucht sich nach dem Aufbau selbst die nächste Wand
static var torch_check: Array = []     # Fackeln ohne Wand (Sinn-Check im Testmodus)
func _torch_holder(pos: Vector3, side: float) -> void:
	var h: Node3D = load("res://assets/env/fackel.glb").instantiate()
	add_child(h)
	h.position = pos
	h.rotation.y = PI / 2 * signf(side)
	for mi: MeshInstance3D in h.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var nm := mi.mesh.surface_get_material(i).resource_name
			mi.set_surface_override_material(i, HdMat.surf("iron", Color(0.13, 0.125, 0.13), {"rough_mul": 0.9, "scale": 2.0}) if nm == "Eisen" else hd_material(nm))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var set_len := func(d: float):
		for mi: MeshInstance3D in h.find_children("*", "MeshInstance3D", true, false):
			if String(mi.name).begins_with("Arm"):
				mi.scale.z = d
			elif String(mi.name).begins_with("Platte"):
				mi.position.z = d
	set_len.call(0.4)
	for i in 3:
		await get_tree().physics_frame
	if not is_instance_valid(h) or not h.is_inside_tree():
		return
	var best := 1.3
	var sp := get_world_3d().direct_space_state
	for k in 4:
		var d := Vector3(sin(k * PI / 2), 0, cos(k * PI / 2))
		var r := sp.intersect_ray(PhysicsRayQueryParameters3D.create(h.global_position + Vector3(0, -0.5, 0), h.global_position + Vector3(0, -0.5, 0) + d * 1.3, 5))
		if not r.is_empty():
			var dist: float = h.global_position.distance_to(r.position + Vector3(0, 0.5, 0))
			if dist < best - 0.02:
				best = dist
				h.rotation.y = k * PI / 2
	if best < 1.29:
		set_len.call(maxf(best, 0.05))
	else:
		torch_check.append(pos)

func _process(dt: float) -> void:
	t += dt
	for o in torches:
		var f: float = 0.85 + sin(t * 13.0 + o.ph) * 0.08 + sin(t * 7.3 + o.ph * 2.0) * 0.07
		o.light.light_energy = 2.2 * f
		o.fl.scale = Vector3(f, f, 1)

# ---------------- Box-Abfragen (wie im Browser) ----------------
func _all() -> Array:
	return colliders

func _rebuild_cells() -> void:
	_cells.clear()
	for c in colliders:
		for ci in range(floori(c.minX / CELL), floori(c.maxX / CELL) + 1):
			for cj in range(floori(c.minZ / CELL), floori(c.maxZ / CELL) + 1):
				var k := Vector2i(ci, cj)
				if not _cells.has(k):
					_cells[k] = []
				_cells[k].append(c)
	_cells_dirty = false

# Kollider in der Nähe von (x,z) ± r (kann doppelte enthalten)
func cands(x: float, z: float, r: float) -> Array:
	if _cells_dirty:
		_rebuild_cells()
	var i0 := floori((x - r) / CELL)
	var i1 := floori((x + r) / CELL)
	var j0 := floori((z - r) / CELL)
	var j1 := floori((z + r) / CELL)
	if i0 == i1 and j0 == j1:
		return _cells.get(Vector2i(i0, j0), [])
	var out: Array = []
	for ci in range(i0, i1 + 1):
		for cj in range(j0, j1 + 1):
			out.append_array(_cells.get(Vector2i(ci, cj), []))
	return out

func blocked(x: float, z: float, y: float, r: float, with_dyn := true) -> bool:
	for c in cands(x, z, r):
		if c.top <= y + STEP_H or c.get("bottom", 0.0) >= y + 1.6:
			continue
		var cx := clampf(x, c.minX, c.maxX)
		var cz := clampf(z, c.minZ, c.maxZ)
		if (x - cx) * (x - cx) + (z - cz) * (z - cz) < r * r:
			return true
	if with_dyn:
		for b in dyn:
			if (x - b.x) * (x - b.x) + (z - b.z) * (z - b.z) < (r + b.r) * (r + b.r):
				return true
	return false

# Nahbereich vorfiltern (Sichtkegel rechnet jedes Bild viele Strahlen)
var near_cols: Array = []
var near_sight: Array = []
func set_focus(x: float, z: float, r: float) -> void:
	near_cols = colliders.filter(func(c): return c.maxX > x - r and c.minX < x + r and c.maxZ > z - r and c.minZ < z + r)
	near_sight = sight_boxes.filter(func(c): return c.maxX > x - r and c.minX < x + r and c.maxZ > z - r and c.minZ < z + r)

var huegel: Callable          # (x, z) → Höhe der Wiesenhügel auf den Ländereien

func ground_at(x: float, z: float, y: float, use_near := false) -> float:
	var g := 0.0 if y > -10.0 else -1000.0   # Räume tief unter dem Schloss haben eigene Böden
	for c in (near_cols if use_near else cands(x, z, 0.0)):
		if x >= c.minX and x <= c.maxX and z >= c.minZ and z <= c.maxZ and c.top <= y + STEP_H + 0.01 and c.top > g:
			g = c.top
	if y < -280.0 and huegel.is_valid() and g > -310.0:
		g = maxf(g, Grounds.Y + huegel.call(x, z))
	return g

func sight_blocks(c: Dictionary, y: float, base = null) -> bool:
	var lo: float = c.get("bottom", c.get("minY", 0.0))
	var hi: float = c.get("top", c.get("maxY", 0.0))
	if lo <= y and hi >= y:
		return true
	return base != null and hi > base + 0.45 and lo < base + 1.8

func _ray_box(ox: float, oz: float, dx: float, dz: float, best: float, c: Dictionary) -> float:
	if ox > c.minX and ox < c.maxX and oz > c.minZ and oz < c.maxZ:
		return best
	var t0 := 0.0
	var t1 := best
	for ax in 2:
		var o := ox if ax == 0 else oz
		var d := dx if ax == 0 else dz
		var lo: float = c.minX if ax == 0 else c.minZ
		var hi: float = c.maxX if ax == 0 else c.maxZ
		if absf(d) < 1e-9:
			if o < lo or o > hi:
				return best
			continue
		var a := (lo - o) / d
		var b := (hi - o) / d
		if a > b:
			var tmp := a; a = b; b = tmp
		t0 = maxf(t0, a)
		t1 = minf(t1, b)
		if t0 > t1:
			return best
	return minf(best, t0)

# Wie weit reicht der Blick waagerecht? Endet an Hindernissen und – erhöht stehend – an Kanten nach unten
func sight_dist(ox: float, oz: float, y: float, dx: float, dz: float, mx: float, base = null, use_near := false) -> float:
	var best := mx
	for c in (near_cols if use_near else colliders):
		if sight_blocks(c, y, base):
			best = _ray_box(ox, oz, dx, dz, best, c)
	for c in (near_sight if use_near else sight_boxes):
		if sight_blocks(c, y, base):
			best = _ray_box(ox, oz, dx, dz, best, c)
	if base != null and base > 0.3:
		var tt := 0.25
		while tt < best:
			if absf(ground_at(ox + dx * tt, oz + dz * tt, base + 0.1, use_near) - base) > 0.45:
				var lo := 0.0
				var hi := 0.25
				for k in 6:
					var m := (lo + hi) / 2.0
					var s := tt - 0.25 + m
					if absf(ground_at(ox + dx * s, oz + dz * s, base + 0.1, use_near) - base) > 0.45:
						hi = m
					else:
						lo = m
				best = tt - 0.25 + lo
				break
			tt += 0.25
	return best

func sight_clear(from: Vector3, to: Vector3) -> bool:
	var d := to - from
	for list in [colliders, sight_boxes]:
		for c in list:
			var mn := Vector3(c.minX, c.get("bottom", c.get("minY", 0.0)), c.minZ)
			var mxv := Vector3(c.maxX, c.get("top", c.get("maxY", 0.0)), c.maxZ)
			var t0 := 0.0
			var t1 := 1.0
			var hit := true
			for ax in 3:
				var o := from[ax]
				var dd := d[ax]
				if absf(dd) < 1e-9:
					if o < mn[ax] or o > mxv[ax]:
						hit = false
						break
					continue
				var a := (mn[ax] - o) / dd
				var b := (mxv[ax] - o) / dd
				if a > b:
					var tmp := a; a = b; b = tmp
				t0 = maxf(t0, a)
				t1 = minf(t1, b)
				if t0 > t1:
					hit = false
					break
			if hit and t1 > 0.02 and t0 < 0.98:
				return false
	return true

# Wegsuche (A*) auf 25-cm-Raster mit Stufen/Höhen
# teil > 0: höchstens so viele Felder absuchen und notfalls bis zum nächstgelegenen erreichbaren Punkt gehen (Verfolger)
func find_path(from: Vector3, to: Vector3, r := 0.3, teil := 0) -> Array:
	const S := 0.25
	var ti := roundi(to.x / S)
	var tj := roundi(to.z / S)
	var sy := ground_at(from.x, from.z, from.y)
	var start := { "i": roundi(from.x / S), "j": roundi(from.z / S), "y": sy, "g": 0.0, "p": null }
	start.f = Vector2(start.i - ti, start.j - tj).length() * 1.3
	var bc := {}
	var blk := func(i: int, j: int, y: float) -> bool:
		var k := _k3(i, j, y)
		if not bc.has(k):
			bc[k] = blocked(i * S, j * S, y, r, false)
		return bc[k]
	var heap: Array = [start]
	var best := {}
	best[_k3(start.i, start.j, sy)] = 0.0
	var D := [[1, 0, 1.0], [-1, 0, 1.0], [0, 1, 1.0], [0, -1, 1.0], [1, 1, 1.414], [1, -1, 1.414], [-1, 1, 1.414], [-1, -1, 1.414]]
	var found = null
	var n := 0
	var nah: Dictionary = start
	while heap.size() > 0 and n < (teil if teil > 0 else 40000):
		n += 1
		var cur: Dictionary = _pop(heap)
		if cur.f - cur.g < nah.f - nah.g:
			nah = cur
		if absi(cur.i - ti) <= 1 and absi(cur.j - tj) <= 1:
			found = cur
			break
		if cur.g > best.get(_k3(cur.i, cur.j, cur.y), 1e9) + 1e-6:
			continue
		for dd in D:
			var ni: int = cur.i + dd[0]
			var nj: int = cur.j + dd[1]
			var x := ni * S
			var z := nj * S
			if x < -27 or x > 27 or z < -67 or z > 27:
				continue
			if blk.call(ni, nj, cur.y):
				continue
			if dd[0] != 0 and dd[1] != 0 and (blk.call(cur.i, nj, cur.y) or blk.call(ni, cur.j, cur.y)):
				continue
			var y := ground_at(x, z, cur.y)
			if cur.y - y > 0.6:
				continue
			# Mäuerchen (über 30 cm) nur, wenn außen herum viel weiter wäre
			var g: float = cur.g + dd[2] + (6.0 if absf(y - cur.y) > 0.3 else 0.0)
			var nk := _k3(ni, nj, y)
			if g >= best.get(nk, 1e9):
				continue
			best[nk] = g
			var nd := { "i": ni, "j": nj, "y": y, "g": g, "p": cur }
			nd.f = g + Vector2(ni - ti, nj - tj).length() * 1.3
			_push(heap, nd)
	if found == null:
		if teil <= 0:
			return []
		found = nah
		to = Vector3(nah.i * S, nah.y, nah.j * S)
	var pts: Array = []
	var c = found
	while c != null:
		pts.push_front(Vector3(c.i * S, c.y, c.j * S))
		c = c.p
	pts.append(to)
	var out: Array = [pts[0]]
	var i := 0
	while i < pts.size() - 1:
		var j := pts.size() - 1
		while j > i + 1 and not _clear_line(pts[i], pts[j], r):
			j -= 1
		out.append(pts[j])
		i = j
	return out

func _clear_line(a: Vector3, b: Vector3, r: float) -> bool:
	var L := a.distance_to(b)
	var st := ceili(L / 0.1)
	var vor := a.y
	for q in range(1, st):
		var k := float(q) / st
		var x := lerpf(a.x, b.x, k)
		var z := lerpf(a.z, b.z, k)
		var h := ground_at(x, z, vor)
		if absf(h - vor) > 0.3:
			return false
		vor = h
		if blocked(x, z, minf(a.y, b.y), r, false) or absf(ground_at(x, z, maxf(a.y, b.y)) - lerpf(a.y, b.y, k)) > 0.6:
			return false
	return true

func _k3(i: int, j: int, y: float) -> int:
	return ((i + 512) * 1024 + (j + 512)) * 64 + clampi(roundi(y * 10), 0, 63)

func _push(h: Array, nd: Dictionary) -> void:
	h.append(nd)
	var c := h.size() - 1
	while c > 0:
		var pa := (c - 1) >> 1
		if h[pa].f <= h[c].f:
			break
		var tmp = h[pa]; h[pa] = h[c]; h[c] = tmp
		c = pa

func _pop(h: Array) -> Dictionary:
	var top: Dictionary = h[0]
	var last: Dictionary = h.pop_back()
	if h.size() > 0:
		h[0] = last
		var c := 0
		while true:
			var l := 2 * c + 1
			var rr := l + 1
			var m := c
			if l < h.size() and h[l].f < h[m].f: m = l
			if rr < h.size() and h[rr].f < h[m].f: m = rr
			if m == c: break
			var tmp = h[m]; h[m] = h[c]; h[c] = tmp
			c = m
	return top

# ---------------- Karte ----------------
func map_info() -> Dictionary:
	var shapes: Array = []
	for c in data.colliders:
		var r := Rect2(c.minX, c.minZ, c.maxX - c.minX, c.maxZ - c.minZ)
		var low: bool = c.top < 1.5
		shapes.append({ "t": "rect", "r": r, "fill": 0.0 if low else 1.0, "w": 1.0 if low else 1.6 })
	for a in data.armor:
		shapes.append({ "t": "rect", "r": Rect2(a.p[0] - 0.3, a.p[2] - 0.3, 0.6, 0.6), "fill": 1.0, "w": 1.0 })
	var gr: Dictionary = data.galleryRoom
	shapes.append({ "t": "rect", "r": Rect2(gr.X0, gr.Z1, gr.X1 - gr.X0, gr.Z0 - gr.Z1), "fill": 0.0, "w": 0.8 })
	shapes.append({ "t": "trees", "pts": [Vector2(spots.tree.x, spots.tree.z)] })
	var labels := [
		["Schlosshof", Vector2(5, -13), 30, 0.0], ["Terrasse", Vector2(-15, -9), 22, -PI / 2], ["Garten", Vector2(8, 16.5), 18, 0.0],
		["Brunnen", Vector2(17.5, 9.5), 18, 0.0], ["Korridor", Vector2(0, -31), 24, -PI / 2], ["Figuren-Galerie", Vector2(12, -38), 20, 0.0],
		["Hausmeister-Büro", Vector2(0, -64), 20, 0.0], ["Treppe", Vector2(-8.2, 4.5), 15, 0.0],
	]
	for l in labels:
		shapes.append({ "t": "label", "text": l[0], "p": l[1], "size": l[2], "rot": l[3] })
	return { "title": "Schloss Hogwarts · Hof & Korridore", "bounds": Rect2(-25, -68, 50, 93), "shapes": shapes, "ylo": -10.0, "yhi": 100.0 }
