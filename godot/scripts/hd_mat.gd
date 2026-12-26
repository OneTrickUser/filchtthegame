# Zentrale Material-Tabelle für die HD-Welt: Fotoscan-Texturen (Poly Haven, CC0) mit Welt-Projektion.
# Jede Oberfläche bekommt eine Zielfarbe; die Textur wird auf deren Helligkeit abgeglichen, damit die Lichtstimmung der Level erhalten bleibt.
class_name HdMat
extends RefCounted

const TEX := "res://assets/tex/"
# mittlere (lineare) Farbe jeder Textur, gemessen
const MEAN := {
	"bark_brown_02": Vector3(0.119, 0.098, 0.058),
	"brick_4": Vector3(0.309, 0.165, 0.085),
	"brown_mud_leaves_01": Vector3(0.131, 0.090, 0.034),
	"castle_wall_slates": Vector3(0.265, 0.218, 0.141),
	"castle_wall_varriation": Vector3(0.256, 0.221, 0.153),
	"cobblestone_floor_08": Vector3(0.296, 0.269, 0.225),
	"dark_paneled_wood": Vector3(0.023, 0.008, 0.006),
	"dark_wood": Vector3(0.111, 0.024, 0.009),
	"forest_ground_04": Vector3(0.146, 0.103, 0.058),
	"forest_leaves_03": Vector3(0.062, 0.039, 0.015),
	"forrest_ground_01": Vector3(0.284, 0.243, 0.112),
	"grass_path_2": Vector3(0.274, 0.224, 0.129),
	"gravel_floor": Vector3(0.363, 0.238, 0.130),
	"green_metal_rust": Vector3(0.050, 0.074, 0.034),
	"grey_roof_tiles_02": Vector3(0.190, 0.197, 0.193),
	"hessian_230": Vector3(0.264, 0.189, 0.101),
	"large_floor_tiles_02": Vector3(0.182, 0.185, 0.173),
	"large_grey_tiles": Vector3(0.236, 0.216, 0.177),
	"large_sandstone_blocks_01": Vector3(0.295, 0.240, 0.144),
	"marble_01": Vector3(0.443, 0.337, 0.194),
	"medieval_wood": Vector3(0.177, 0.142, 0.112),
	"monastery_stone_floor": Vector3(0.135, 0.093, 0.065),
	"old_planks_02": Vector3(0.122, 0.091, 0.063),
	"old_wood_floor": Vector3(0.095, 0.066, 0.049),
	"painted_plaster_wall": Vector3(0.407, 0.366, 0.351),
	"pine_bark": Vector3(0.136, 0.087, 0.052),
	"plastered_stone_wall": Vector3(0.058, 0.053, 0.039),
	"poly_wool_herringbone": Vector3(0.191, 0.179, 0.165),
	"quatrefoil_jacquard_fabric": Vector3(0.291, 0.001, 0.014),
	"rock_face_03": Vector3(0.230, 0.143, 0.082),
	"roof_slates_02": Vector3(0.283, 0.241, 0.182),
	"rough_wood": Vector3(0.148, 0.124, 0.098),
	"rusty_metal_02": Vector3(0.412, 0.285, 0.127),
	"snow_02": Vector3(0.379, 0.378, 0.388),
	"snow_03": Vector3(0.352, 0.343, 0.323),
	"stone_brick_wall_001": Vector3(0.075, 0.055, 0.030),
	"stone_tiles_02": Vector3(0.197, 0.195, 0.170),
	"thatch_roof_angled": Vector3(0.090, 0.081, 0.068),
	"velour_velvet": Vector3(0.421, 0.026, 0.063),
	"weathered_planks": Vector3(0.081, 0.057, 0.043),
	"wood_planks": Vector3(0.191, 0.099, 0.041),
	"wool_boucle": Vector3(0.206, 0.173, 0.138),
}
# Art: [Textur, Kacheln pro Meter, Anteil Farbton des Ziels, weitere Shader-Werte]
const KIND := {
	"brick": ["brick_4", 0.42, 0.7, {"grime": 0.2}],
	"slab": ["large_grey_tiles", 0.36, 0.5, {"grime": 0.0}],
	"terrazzo": ["large_floor_tiles_02", 0.33, 0.7, {"grime": 0.0, "rough_mul": 0.7}],
	"wood": ["wood_planks", 0.6, 0.5, {"grime": 0.0}],
	"wood_dark": ["weathered_planks", 0.55, 0.6, {"grime": 0.0}],
	"gravel": ["gravel_floor", 0.6, 0.8, {"grime": 0.0}],
	"dirt": ["forest_ground_04", 0.4, 0.5, {"grime": 0.0}],
	"stone": ["castle_wall_slates", 0.36, 0.5, {"grime": 0.25}],
	"block": ["large_sandstone_blocks_01", 0.32, 0.6, {"grime": 0.2}],
	"trim": ["stone_tiles_02", 0.7, 0.6, {"grime": 0.1}],
	"cobble": ["cobblestone_floor_08", 0.45, 0.4, {"grime": 0.0}],
	"flag": ["monastery_stone_floor", 0.4, 0.3, {"grime": 0.0, "rough_mul": 0.8}],
	"tile": ["large_floor_tiles_02", 0.9, 0.9, {"grime": 0.0, "rough_mul": 0.45}],
	"rock": ["rock_face_03", 0.16, 0.8, {"grime": 0.0, "normal_strength": 1.4}],
	"roof": ["grey_roof_tiles_02", 0.42, 0.5, {"grime": 0.0, "blend_sharp": 3.0}],
	"roof_old": ["roof_slates_02", 0.45, 0.5, {"grime": 0.0, "blend_sharp": 3.0}],
	"thatch": ["thatch_roof_angled", 0.4, 0.4, {"grime": 0.0}],
	"plaster": ["painted_plaster_wall", 0.4, 0.9, {"grime": 0.35}],
	"plaster_old": ["plastered_stone_wall", 0.33, 0.8, {"grime": 0.2}],
	"grass": ["forrest_ground_01", 0.35, 0.5, {"grime": 0.0}],
	"leaves": ["forest_leaves_03", 0.45, 0.3, {"grime": 0.0}],
	"hedge": ["forest_leaves_03", 0.9, 0.9, {"grime": 0.0, "normal_strength": 2.0}],
	"path": ["grass_path_2", 0.4, 0.5, {"grime": 0.0}],
	"snow": ["snow_02", 0.45, 0.9, {"grime": 0.0, "snow": 1.0, "sparkle": 1.0}],
	"bark": ["bark_brown_02", 0.7, 0.4, {"grime": 0.0}],
	"bark_pine": ["pine_bark", 0.7, 0.4, {"grime": 0.0}],
	"door": ["medieval_wood", 0.55, 0.5, {"grime": 0.1}],
	"panel": ["dark_wood", 0.55, 0.4, {"grime": 0.0, "rough_mul": 0.8}],
	"crate": ["old_planks_02", 1.1, 0.5, {"grime": 0.0}],
	"beam": ["rough_wood", 0.8, 0.6, {"grime": 0.0}],
	"iron": ["rusty_metal_02", 1.6, 0.9, {"grime": 0.0, "metal": 1.0, "rough_add": 0.1}],
	"velvet": ["velour_velvet", 1.0, 1.0, {"grime": 0.0}],
	"sack": ["hessian_230", 2.0, 0.6, {"grime": 0.0}],
}
# Mittelwerte der alten, gemalten Texturen (für Farbangaben im alten Stil)
const OLD := {
	"brick": Vector3(0.187, 0.065, 0.039), "slab": Vector3(0.196, 0.188, 0.167), "terrazzo": Vector3(0.427, 0.388, 0.317),
	"wood": Vector3(0.142, 0.06, 0.02), "gravel": Vector3(0.121, 0.104, 0.084), "paint": Vector3(0.772, 0.772, 0.772),
}
static var _cache := {}
static var _boxes := {}

const TEX_STEIN := "castle_wall_slates"
static func tex(n: String, k: String) -> Texture2D:
	return load("%s%s/%s_%s_1k.jpg" % [TEX, n, n, k])

static func _gain(texname: String, target: Vector3, hue: float) -> Color:
	var mean: Vector3 = MEAN.get(texname, Vector3(0.2, 0.2, 0.2))
	var w := Vector3(0.2126, 0.7152, 0.0722)
	var lt := maxf(target.dot(w), 0.001)
	var lm := maxf(mean.dot(w), 0.001)
	var h := (target / lt) / (mean / lm)
	h = Vector3.ONE.lerp(h, hue)
	h /= maxf((h * mean / lm).dot(w), 0.05)
	var g := h * (lt / lm)
	return Color(clampf(g.x, 0.0, 12.0), clampf(g.y, 0.0, 12.0), clampf(g.z, 0.0, 12.0)).linear_to_srgb()

# Zielfarbe als normale (sRGB) Farbe
static func surf(kind: String, col: Color, o := {}) -> ShaderMaterial:
	var l := col.srgb_to_linear()
	return surf_lin(kind, Vector3(l.r, l.g, l.b), o)

static func surf_lin(kind: String, target: Vector3, o := {}) -> ShaderMaterial:
	var key := "%s|%s|%s" % [kind, target, o]
	if _cache.has(key):
		return _cache[key]
	var k: Array = KIND[kind]
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/tri.gdshader")
	m.set_shader_parameter("tex_albedo", tex(k[0], "diff"))
	m.set_shader_parameter("tex_normal", tex(k[0], "nor_gl"))
	m.set_shader_parameter("tex_arm", tex(k[0], "arm"))
	m.set_shader_parameter("scale", k[1])
	m.set_shader_parameter("tint", _gain(k[0], target, k[2]))
	m.set_shader_parameter("tint_mix", 1.0)
	var all: Dictionary = (k[3] as Dictionary).duplicate()
	all.merge(o, true)
	if float(all.get("snow", 0.0)) > 0.0 or all.has("vcol_snow"):
		m.set_shader_parameter("snow_albedo", tex("snow_02", "diff"))
		m.set_shader_parameter("snow_normal", tex("snow_02", "nor_gl"))
	for p in all:
		m.set_shader_parameter(p, all[p])
	_cache[key] = m
	return m

# Fotoscan als normales Material (für Dinge mit Transparenz, z. B. weiche Wegränder)
static func std(kind: String, col: Color) -> StandardMaterial3D:
	var k: Array = KIND[kind]
	var l := col.srgb_to_linear()
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex(k[0], "diff")
	m.albedo_color = _gain(k[0], Vector3(l.r, l.g, l.b), k[2])
	m.normal_enabled = true
	m.normal_texture = tex(k[0], "nor_gl")
	m.roughness_texture = tex(k[0], "arm")
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * float(k[1])
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m

# Hügelland: Gras, Fels, Erde und Schnee je nach Steigung und Höhe
static func terrain(g1: Color, g2: Color, fels: Color, erde: Color, o := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/gelaende.gdshader")
	for d in [["gras", "forrest_ground_01"], ["fels", "rock_face_03"], ["erde", "gravel_floor"]]:
		m.set_shader_parameter(d[0], tex(d[1], "diff"))
	m.set_shader_parameter("gras_n", tex("forrest_ground_01", "nor_gl"))
	m.set_shader_parameter("fels_n", tex("rock_face_03", "nor_gl"))
	for d in [["gras_tint", g1, "forrest_ground_01"], ["gras_tint2", g2, "forrest_ground_01"], ["fels_tint", fels, "rock_face_03"], ["erde_tint", erde, "gravel_floor"]]:
		var l: Color = (d[1] as Color).srgb_to_linear()
		m.set_shader_parameter(d[0], _gain(d[2], Vector3(l.r, l.g, l.b), 0.7))
	for k in o:
		m.set_shader_parameter(k, o[k])
	return m

# Kopie für bewegte Dinge: das Muster klebt am Objekt statt an der Welt
static func local(m: Material) -> Material:
	var c := m.duplicate() as Material
	if c is ShaderMaterial:
		(c as ShaderMaterial).set_shader_parameter("local_space", true)
	elif c is BaseMaterial3D:
		(c as BaseMaterial3D).uv1_world_triplanar = false
	return c

# Lackiertes Metall, Leder, Stoff: Standard-Material (wird an manchen Stellen noch verändert)
static func paint(col: Color, normal_tex: String, scale: float, rough := 1.0, nstr := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.normal_enabled = true
	m.normal_texture = tex(normal_tex, "nor_gl")
	m.normal_scale = nstr
	m.roughness_texture = tex(normal_tex, "arm")
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	m.roughness = rough
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * scale
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m

# Quader mit gefasten Kanten (gleiche Außenmaße wie BoxMesh)
static func box(size: Vector3, bev := -1.0) -> Mesh:
	var s := size.abs()
	var mn := minf(s.x, minf(s.y, s.z))
	var b := bev if bev >= 0.0 else clampf(mn * 0.12, 0.0, 0.025)
	if b < 0.0015:
		var bm := BoxMesh.new()
		bm.size = size
		return bm
	var key := Vector4(snappedf(s.x, 0.001), snappedf(s.y, 0.001), snappedf(s.z, 0.001), snappedf(b, 0.0005))
	if _boxes.has(key):
		return _boxes[key]
	var h := s * 0.5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var idx := 0
	# je Ecke drei Punkte (einer je Fläche); weiche Normalen an der Fase, flach auf der Fläche
	var P := {}
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			for sz in [-1, 1]:
				var sg := Vector3(sx, sy, sz)
				for a in 3:
					var p := (h - Vector3.ONE * b) * sg
					p[a] = h[a] * sg[a]
					var n := Vector3.ZERO
					n[a] = sg[a]
					P[[sx, sy, sz, a]] = idx
					var t := Vector3.ZERO
					t[(a + 1) % 3] = 1.0
					st.set_normal(n)
					st.set_uv(Vector2(p[(a + 2) % 3], -p[(a + 1) % 3]) if a == 0 else (Vector2(p.x, p.z) if a == 1 else Vector2(p.x, -p.y)))
					st.set_color(Color.BLACK)
					st.add_vertex(p)
					idx += 1
	var tri := func(i0: int, i1: int, i2: int, v0: Vector3, v1: Vector3, v2: Vector3, out: Vector3):
		if (v1 - v0).cross(v2 - v0).dot(out) > 0.0:   # Godot: Vorderseite im Uhrzeigersinn
			st.add_index(i0); st.add_index(i2); st.add_index(i1)
		else:
			st.add_index(i0); st.add_index(i1); st.add_index(i2)
	var vp := func(k: Array) -> Vector3:
		var sg := Vector3(k[0], k[1], k[2])
		var p := (h - Vector3.ONE * b) * sg
		p[k[3]] = h[k[3]] * sg[k[3]]
		return p
	var quad := func(k: Array, out: Vector3):
		var q: Array = k.map(func(x): return vp.call(x))
		var i: Array = k.map(func(x): return P[x])
		tri.call(i[0], i[1], i[2], q[0], q[1], q[2], out)
		tri.call(i[0], i[2], i[3], q[0], q[2], q[3], out)
	for a in 3:
		var u := (a + 1) % 3
		var v := (a + 2) % 3
		for sa in [-1, 1]:
			var f := func(su: int, sv: int, axis: int) -> Array:
				var c := [0, 0, 0, axis]
				c[a] = sa; c[u] = su; c[v] = sv
				return c
			var out := Vector3.ZERO
			out[a] = sa
			quad.call([f.call(-1, -1, a), f.call(1, -1, a), f.call(1, 1, a), f.call(-1, 1, a)], out)
			# Fasen entlang Achse v zwischen Fläche a und u
			for su in [-1, 1]:
				var o2 := out
				o2[u] = su
				quad.call([f.call(su, -1, a), f.call(su, 1, a), f.call(su, 1, u), f.call(su, -1, u)], o2)
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			for sz in [-1, 1]:
				var c := [[sx, sy, sz, 0], [sx, sy, sz, 1], [sx, sy, sz, 2]]
				tri.call(P[c[0]], P[c[1]], P[c[2]], vp.call(c[0]), vp.call(c[1]), vp.call(c[2]), Vector3(sx, sy, sz))
	st.generate_tangents()
	var mesh := st.commit()
	_boxes[key] = mesh
	return mesh
