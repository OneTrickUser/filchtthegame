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
var armor_scene: PackedScene = load("res://world/armor.glb")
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
	var w: Node3D = load("res://world/castle.glb").instantiate()
	add_child(w)
	_fix_materials(w)
	for c in data.colliders:
		add_box_collider(c)
	# Sicherheitsboden weit unten (falls doch jemand durchrutscht)
	add_box_collider({ "minX": -60.0, "maxX": 60.0, "minZ": -90.0, "maxZ": 60.0, "top": -0.02, "bottom": -1.0 }, false)
	_make_torches()
	for a in data.armor:
		var arm: Node3D = armor_scene.instantiate()
		add_child(arm)
		arm.position = Vector3(a.p[0], a.p[1], a.p[2])
		arm.rotation.y = a.r
		_shadows(arm)
		add_box_collider({ "minX": a.p[0] - 0.5, "maxX": a.p[0] + 0.5, "minZ": a.p[2] - 0.5, "maxZ": a.p[2] + 0.5, "top": 2.2, "bottom": 0.0 })

func _shadows(n: Node) -> void:
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

# Oberflächen des Schloss-Modells → Fotoscan-Materialien [Art, Zielfarbe, Werte]
const HDM := {
	"pflaster": ["cobble", Color(0.42, 0.41, 0.38)],
	"wiese": ["grass", Color(0.24, 0.34, 0.14)],
	"rasen": ["grass", Color(0.26, 0.38, 0.14)],
	"laub1": ["hedge", Color(0.2, 0.32, 0.11)], "laub2": ["hedge", Color(0.15, 0.26, 0.08)],
	"tanne1": ["hedge", Color(0.13, 0.22, 0.1)], "tanne2": ["hedge", Color(0.1, 0.18, 0.08)],
	"hecke": ["hedge", Color(0.15, 0.27, 0.08), {"scale": 1.4}],
	"rinde": ["bark", Color(0.28, 0.21, 0.15)],
	"stein_grau": ["trim", Color(0.38, 0.37, 0.33)],
	"mauer_grau": ["stone", Color(0.4, 0.4, 0.37)],
	"mauer_hell": ["block", Color(0.6, 0.52, 0.4)],
	"kuebel": ["trim", Color(0.5, 0.47, 0.4)],
	"tuerholz": ["door", Color(0.22, 0.14, 0.09)],
	"bank": ["wood", Color(0.33, 0.2, 0.11)],
	"kies": ["gravel", Color(0.55, 0.45, 0.38)],
	"innenwand": ["block", Color(0.36, 0.27, 0.19)],
	"aussenwand": ["stone", Color(0.52, 0.42, 0.29)],
	"dach": ["roof", Color(0.24, 0.23, 0.29)],
	"innenboden": ["flag", Color(0.3, 0.27, 0.23)],
}

func _fix_materials(root: Node) -> void:
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		var nm := String(mi.name)
		var add := nm.begins_with("ADD_")
		var cloud := nm.begins_with("CLOUD_")
		var special := add or cloud or nm.begins_with("WATER_")
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if special else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		# Kamera-Kollision (Ebene 3): Wände, Decken, Bögen – nicht für Spielfiguren
		if not special and not _is_transparent(mi) and mi.get_aabb().size.length() > 0.8:
			mi.create_trimesh_collision()
			for c in mi.get_children():
				if c is StaticBody3D:
					c.collision_layer = 4
					c.collision_mask = 0
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i) as StandardMaterial3D
			if m == null:
				continue
			if m.resource_name.begins_with("HD_") and HDM.has(m.resource_name.substr(3)):
				var h: Array = HDM[m.resource_name.substr(3)]
				mi.set_surface_override_material(i, HdMat.surf(h[0], h[1], h[2] if h.size() > 2 else {}))
				continue
			m = m.duplicate()
			if add:
				m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
				m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
				m.cull_mode = BaseMaterial3D.CULL_DISABLED
				m.disable_fog = true
			elif cloud:
				m.disable_fog = true
				m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			elif m.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and m.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED:
				if m.normal_enabled:
					m.normal_scale = 0.8
				m.roughness = maxf(m.roughness, 0.6)
			mi.set_surface_override_material(i, m)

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
	em.size = Vector2(0.025, 0.025)
	var emm := StandardMaterial3D.new()
	emm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	emm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	emm.vertex_color_use_as_albedo = true
	emm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	em.material = emm
	sp.draw_pass_1 = em
	sp.position = pos + Vector3(0, 0.2, 0)
	add_child(sp)
	torches.append({ "fl": fl, "light": l, "ph": randf() * 10.0 })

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

func ground_at(x: float, z: float, y: float, use_near := false) -> float:
	var g := 0.0 if y > -10.0 else -1000.0   # Räume tief unter dem Schloss haben eigene Böden
	for c in (near_cols if use_near else cands(x, z, 0.0)):
		if x >= c.minX and x <= c.maxX and z >= c.minZ and z <= c.maxZ and c.top <= y + STEP_H + 0.01 and c.top > g:
			g = c.top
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
func find_path(from: Vector3, to: Vector3, r := 0.3) -> Array:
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
	while heap.size() > 0 and n < 40000:
		n += 1
		var cur: Dictionary = _pop(heap)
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
			var g: float = cur.g + dd[2]
			var nk := _k3(ni, nj, y)
			if g >= best.get(nk, 1e9):
				continue
			best[nk] = g
			var nd := { "i": ni, "j": nj, "y": y, "g": g, "p": cur }
			nd.f = g + Vector2(ni - ti, nj - tj).length() * 1.3
			_push(heap, nd)
	if found == null:
		return []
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
	for q in range(1, st):
		var k := float(q) / st
		var x := lerpf(a.x, b.x, k)
		var z := lerpf(a.z, b.z, k)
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
