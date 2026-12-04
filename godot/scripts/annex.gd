# Räume für Kapitel 2, tief unter dem Schloss gebaut (y = Y0) und über Türen erreichbar:
# Filchs Büro, der Kerker, das Treppenhaus mit beweglicher Treppe und der 1. Stock mit dem Mädchenklo.
# Kollision läuft über die Kollider des Schlosses (Boden, Sicht, Wegsuche funktionieren dadurch auch hier).
class_name Annex
extends Node3D

const Y0 := -40.0
# Räume: Rechteck (x0, z0, Breite, Tiefe), Höhe, Titel für die Karte
const ROOMS := {
	"buero": { "r": Rect2(-4, -67, 8, 8), "h": 3.2, "title": "Büro des Hausmeisters" },
	"kerker": { "r": Rect2(-26, -14, 10, 38), "h": 4.8, "title": "Die Kerker" },
	"treppen": { "r": Rect2(8, -10, 18, 32), "h": 10.0, "title": "Großes Treppenhaus" },
	"stock1": { "r": Rect2(8, -25, 22, 13), "h": 4.2, "title": "Erster Stock · Mädchentoilette" },
}

var g
var castle: Castle
var st: Station
var M := {}
var zone := ""
var doors: Array = []
var ramp: AnimatableBody3D
var ramp_dir := 0          # 0 = zum Treppenabsatz (richtig), 1 = zur Besenkammer
var ramp_t := 0.0
var ramp_turning := false
var shelf_items: Array = []
var kerker_exit_door: Node3D
var treppen_kerker_door: Node3D   # dieselbe Tür von der Treppenhaus-Seite
var letter: Node3D
var labels: Array = []     # [Text, Position(x,z), Größe, Drehung, Raum]

func build(game) -> void:
	g = game
	castle = g.castle
	name = "Annex"
	st = Station.new()
	st.root = self
	M.stone = st.tex_mat("brick", Color(0.62, 0.6, 0.58), 0.3)
	M.stone_dark = st.tex_mat("brick", Color(0.38, 0.37, 0.36), 0.3)
	M.slab = st.tex_mat("slab", Color(0.6, 0.58, 0.55), 0.3)
	M.slab_dark = st.tex_mat("slab", Color(0.36, 0.35, 0.33), 0.3)
	M.wood = st.tex_mat("wood", Color(0.7, 0.55, 0.4), 0.6)
	M.wood_dark = st.tex_mat("wood", Color(0.42, 0.3, 0.2), 0.6)
	M.tile = st.tex_mat("terrazzo", Color(0.82, 0.86, 0.84), 0.35)
	M.iron = st.col_mat(Color(0.18, 0.18, 0.2), 0.4, 0.8)
	M.brass = st.col_mat(Color(0.8, 0.62, 0.3), 0.35, 0.85)
	M.paper = st.col_mat(Color(0.93, 0.88, 0.75), 0.8)
	M.porcelain = st.col_mat(Color(0.92, 0.93, 0.95), 0.25)
	M.water = st.col_mat(Color(0.3, 0.45, 0.55), 0.05, 0.2)
	M.water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	M.water.albedo_color.a = 0.55
	_build_office()
	_build_kerker()
	_build_stairs()
	_build_stock1()

# ---------------- Bauhelfer (Koordinaten: x/z wie im Schloss, y relativ zum Raumboden) ----------------
func solid(x0: float, x1: float, z0: float, z1: float, b: float, t: float, mat: Material) -> Dictionary:
	var c := { "minX": x0, "maxX": x1, "minZ": z0, "maxZ": z1, "top": Y0 + t, "bottom": Y0 + b }
	castle.add_box_collider(c, true, 5)
	if mat:
		deco(Vector3((x0 + x1) / 2.0, (b + t) / 2.0, (z0 + z1) / 2.0), Vector3(x1 - x0, t - b, z1 - z0), mat)
	return c

func deco(c: Vector3, size: Vector3, mat: Material, parent: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	(parent if parent else self).add_child(mi)
	mi.position = c + (Vector3(0, Y0, 0) if parent == null else Vector3.ZERO)
	return mi

func cyl(c: Vector3, r: float, h: float, mat: Material, parent: Node3D = null, r2 := -1.0, seg := 12) -> MeshInstance3D:
	var mi := st.cyl(c + (Vector3(0, Y0, 0) if parent == null else Vector3.ZERO), r, h, mat, "y", parent, r2, seg)
	return mi

func shell(room: String, floor_m: Material, wall_m: Material, ceil_m: Material) -> void:
	var R: Rect2 = ROOMS[room].r
	var h: float = ROOMS[room].h
	var x0 := R.position.x
	var x1 := R.end.x
	var z0 := R.position.y
	var z1 := R.end.y
	solid(x0 - 0.4, x1 + 0.4, z0 - 0.4, z1 + 0.4, -0.5, 0.0, floor_m)
	solid(x0 - 0.4, x0, z0, z1, 0.0, h, wall_m)
	solid(x1, x1 + 0.4, z0, z1, 0.0, h, wall_m)
	solid(x0 - 0.4, x1 + 0.4, z0 - 0.4, z0, 0.0, h, wall_m)
	solid(x0 - 0.4, x1 + 0.4, z1, z1 + 0.4, 0.0, h, wall_m)
	solid(x0 - 0.4, x1 + 0.4, z0 - 0.4, z1 + 0.4, h, h + 0.4, ceil_m)

func torch(p: Vector3, shadow := false, side := 0.0) -> void:
	castle.add_torch(p + Vector3(0, Y0, 0), shadow, side)
	deco(p + Vector3(0, -0.35, 0), Vector3(0.12, 0.4, 0.12), M.iron)

# Tür mit Steinrahmen. depth: wie weit der Rahmen aus der Wand ragt (verdeckt Vertäfelungen dahinter).
# style "kerker": schwere Bohlentür mit Rundbogen, Eisenbändern, Nieten und vergittertem Guckloch.
# Das Türblatt hängt an n.get_meta("leaf") (Drehpunkt unten), damit es aufgebrochen werden kann.
func door_mesh(p: Vector3, rot_y: float, w := 1.3, h := 2.3, style := "", depth := 0.2) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.position = p + Vector3(0, Y0, 0)
	n.rotation.y = rot_y
	var fz := depth / 2.0 - 0.1       # Rahmen ragt nach vorne (+z) heraus
	var leaf := Node3D.new()
	n.add_child(leaf)
	leaf.position.z = fz + depth / 2.0 - 0.14
	n.set_meta("leaf", leaf)
	# dunkle Nische hinter dem Blatt (sichtbar, wenn die Tür fehlt)
	deco(Vector3(0, h / 2.0, fz - depth / 2.0 + 0.02), Vector3(w, h + (w / 2.0 if style == "kerker" else 0.0), 0.04), st.col_mat(Color(0.02, 0.02, 0.025), 1.0), n)
	if style == "kerker":
		var fw := 0.34
		for sx in [-1.0, 1.0]:
			# grob behauene Steinquader als Laibung
			for k in 5:
				var bh := h / 5.0
				var jut := 0.04 if k % 2 == 0 else 0.0
				deco(Vector3(sx * (w / 2.0 + fw / 2.0 + jut / 2.0), bh * (k + 0.5), fz), Vector3(fw + jut, bh - 0.03, depth), M.stone_dark, n)
		# Rundbogen aus Keilsteinen
		var R := w / 2.0
		for k in 7:
			var a := PI * (k + 0.5) / 7.0
			var ks := deco(Vector3(cos(a) * (R + fw / 2.0), h + sin(a) * (R + fw / 2.0), fz), Vector3(fw, R * 0.48, depth), M.stone_dark, n)
			ks.rotation.z = a - PI / 2.0
		# Bohlen
		var planks := 5
		for k in planks:
			var pw := w / planks
			var col := Color(0.3, 0.2, 0.13).darkened(0.12 * ((k * 7) % 3) / 2.0)
			deco(Vector3(-w / 2.0 + pw * (k + 0.5), h / 2.0, 0), Vector3(pw - 0.025, h, 0.12), st.col_mat(col, 0.9), leaf)
		# Bogenfeld oben als Halbscheibe
		st.cyl(Vector3(0, h, -0.01), R - 0.01, 0.1, st.col_mat(Color(0.28, 0.19, 0.12), 0.9), "z", leaf, -1.0, 16)
		# Eisenbänder mit Nieten
		for yy in [0.35, h * 0.5, h - 0.35]:
			deco(Vector3(0, yy, 0.07), Vector3(w * 0.98, 0.1, 0.03), M.iron, leaf)
			for k in 6:
				deco(Vector3(-w * 0.42 + k * w * 0.168, yy, 0.09), Vector3(0.04, 0.04, 0.03), M.iron, leaf)
		# Guckloch mit Gitter
		deco(Vector3(0, h * 0.72, 0.065), Vector3(0.36, 0.26, 0.02), st.col_mat(Color(0.03, 0.03, 0.03), 1.0), leaf)
		for k in 3:
			deco(Vector3(-0.1 + k * 0.1, h * 0.72, 0.08), Vector3(0.025, 0.28, 0.025), M.iron, leaf)
		# Ringgriff
		var ring := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.07; tm.outer_radius = 0.1
		ring.mesh = tm
		ring.material_override = M.iron
		leaf.add_child(ring)
		ring.position = Vector3(w * 0.3, h * 0.45, 0.1)
		ring.rotation.x = PI / 2
		return n
	deco(Vector3(0, h / 2.0, 0), Vector3(w, h, 0.12), M.wood_dark, leaf)
	deco(Vector3(0, h + 0.08, fz), Vector3(w + 0.3, 0.16, depth), M.stone_dark, n)
	for sx in [-1.0, 1.0]:
		deco(Vector3(sx * (w / 2.0 + 0.08), h / 2.0, fz), Vector3(0.16, h + 0.1, depth), M.stone_dark, n)
	deco(Vector3(w * 0.32, h * 0.48, 0.08), Vector3(0.08, 0.08, 0.06), M.brass, leaf)
	for yy in [0.4, h - 0.4]:
		deco(Vector3(0, yy, 0.07), Vector3(w * 0.95, 0.07, 0.03), M.iron, leaf)
	return n

func sign_text(text: String, p: Vector3, rot_y: float, size := 40) -> Label3D:
	var l := st.label(text, p + Vector3(0, Y0, 0), size, Color(0.95, 0.9, 0.75), rot_y, 8)
	l.pixel_size = 0.004
	return l

# Tür mit Übergang (Blende, Filch + Katze umsetzen). Bleibt bestehen; cond kann sie sperren.
func add_door(at: Vector3, label: String, to: Vector3, yaw: float, cond := Callable()) -> Dictionary:
	var d := { "at": at, "label": label, "to": to, "yaw": yaw, "cond": cond, "it": null, "locked_msg": "" }
	doors.append(d)
	_offer_door(d)
	return d

func _offer_door(d: Dictionary) -> void:
	var use := func():
		d.it = null
		if d.cond.is_valid() and not d.cond.call():
			if d.locked_msg != "":
				g.ui.toast(d.locked_msg, 2.0)
			_offer_door(d)
			return
		await travel(d.to, d.yaw)
		_offer_door(d)
	d.it = g.add_interact({ "pos": d.at, "r": 1.5, "label": d.label, "on_done": use })

func travel(to: Vector3, yaw: float) -> void:
	g.control_lock = true
	g.audio.play("whoosh", -12.0, 0.7)
	await g.ui.fade(1.0, 0.3)
	g.place_actor(g.filch, to, yaw)
	var side := Vector3(cos(yaw), 0, -sin(yaw)) * 0.8
	g.place_actor(g.cat, to + side - Vector3(sin(yaw), 0, cos(yaw)) * 0.6, yaw)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	_update_zone()
	await g.get_tree().process_frame
	g.ui.fade(0.0, 0.35)
	g.control_lock = false

func remove_doors() -> void:
	for d in doors:
		if d.it != null:
			g.remove_interact(d.it)
	doors.clear()

# ---------------- Büro ----------------
func _build_office() -> void:
	shell("buero", M.slab, M.stone, M.stone_dark)
	# Schreibtisch mit Brief, Stuhl, Kerzenhalter
	solid(-1.8, 0.4, -64.4, -63.4, 0.0, 0.78, M.wood_dark)
	deco(Vector3(-0.7, 0.8, -63.9), Vector3(2.3, 0.05, 1.1), M.wood)
	deco(Vector3(-0.7, 0.45, -62.7), Vector3(0.5, 0.06, 0.5), M.wood)
	deco(Vector3(-0.7, 0.75, -62.48), Vector3(0.5, 0.6, 0.06), M.wood)
	letter = Node3D.new()
	add_child(letter)
	letter.position = Vector3(-0.4, Y0 + 0.83, -63.8)
	deco(Vector3.ZERO, Vector3(0.32, 0.01, 0.42), M.paper, letter)
	deco(Vector3(0, 0.008, 0.12), Vector3(0.08, 0.012, 0.08), st.col_mat(Color(0.15, 0.35, 0.18), 0.5), letter)   # grünes Siegel
	deco(Vector3(-1.5, 0.85, -63.7), Vector3(0.25, 0.04, 0.35), st.col_mat(Color(0.55, 0.2, 0.45), 0.6))         # Kwikzauber-Heft
	cyl(Vector3(0.1, 0.92, -64.1), 0.04, 0.22, M.paper)
	# Aktenschränke (links), Regal mit konfiszierten Sachen (rechts)
	solid(-4.0, -3.3, -66.6, -61.0, 0.0, 2.1, M.wood_dark)
	for i in 6:
		for j in 3:
			deco(Vector3(-3.28, 0.45 + j * 0.62, -66.1 + i * 0.92), Vector3(0.04, 0.05, 0.22), M.brass)
	sign_text("Konfisziert · Hochgefährlich", Vector3(-3.25, 2.35, -63.8), PI / 2, 26)
	solid(3.4, 4.0, -66.6, -60.4, 0.0, 2.6, null)
	for j in 4:
		deco(Vector3(3.7, 0.35 + j * 0.6, -63.5), Vector3(0.6, 0.05, 6.2), M.wood)
	deco(Vector3(3.97, 1.3, -63.5), Vector3(0.06, 2.6, 6.2), M.wood_dark)
	# Ketten an der Decke (frisch geölt, für alle Fälle)
	for p in [Vector3(1.6, 0, -65.5), Vector3(2.4, 0, -65.0), Vector3(-2.2, 0, -60.2)]:
		for k in 5:
			var ring := cyl(p + Vector3(0, 3.0 - k * 0.18, 0), 0.05, 0.14, M.iron, null, -1.0, 6)
			ring.rotation.x = PI / 2 if k % 2 == 0 else 0.0
	# Katzenkorb
	cyl(Vector3(1.4, 0.12, -61.0), 0.42, 0.24, M.wood, null, 0.36)
	cyl(Vector3(1.4, 0.2, -61.0), 0.34, 0.1, st.col_mat(Color(0.55, 0.15, 0.12), 0.9))
	torch(Vector3(0.0, 2.1, -66.75), true)
	door_mesh(Vector3(0, 0, -59.06), PI)
	sign_text("Büro", Vector3(0, 2.6, -59.2), PI, 34)

# Regal füllen: je konfiszierter Sache ein kleines Ding (Stinkbomben grün, Kisten, Kaugummi …)
func fill_shelf(n: int) -> void:
	for it in shelf_items:
		it.queue_free()
	shelf_items.clear()
	var cols := [Color("6fa83a"), Color(0.7, 0.2, 0.15), Color(0.85, 0.75, 0.2), Color(0.3, 0.35, 0.8), Color(0.9, 0.5, 0.75)]
	for i in mini(n, 40):
		var j := i % 4
		var k := i / 4
		var p := Vector3(3.65, 0.48 + j * 0.6, -66.2 + k * 0.55 + (j % 2) * 0.2)
		var m: MeshInstance3D
		if i % 3 == 0:
			m = MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.09
			sm.height = 0.18
			m.mesh = sm
			add_child(m)
			m.position = p + Vector3(0, Y0, 0)
			m.material_override = st.col_mat(cols[i % cols.size()], 0.5)
		else:
			m = deco(p, Vector3(0.22, 0.16 + (i % 2) * 0.08, 0.26), st.col_mat(cols[i % cols.size()], 0.6))
		shelf_items.append(m)

# ---------------- Kerker ----------------
const CELL_Z := [-12.0, -6.5, -1.0, 4.5, 10.0, 15.5, 21.0]
func _build_kerker() -> void:
	shell("kerker", M.slab_dark, M.stone_dark, M.stone_dark)
	# Zellen links (x -26..-23) und rechts (x -19..-16), Gitter zum Gang mit offener Tür
	for i in CELL_Z.size():
		var z: float = CELL_Z[i]
		for side in [[-26.0, -23.0], [-19.0, -16.0]]:
			solid(side[0], side[1], z - 0.2, z + 0.2, 0.0, 4.8, M.stone_dark)
	for i in CELL_Z.size() - 1:
		var za: float = CELL_Z[i] + 0.2
		var zb: float = CELL_Z[i + 1] - 0.2
		for gx in [-23.0, -19.0]:
			# Gitter mit Lücke (offene Zellentür) in der Mitte
			var gap0 := (za + zb) / 2.0 - 0.7
			var gap1 := (za + zb) / 2.0 + 0.7
			solid(gx - 0.08, gx + 0.08, za, gap0, 0.0, 2.6, null)
			solid(gx - 0.08, gx + 0.08, gap1, zb, 0.0, 2.6, null)
			var z := za + 0.15
			while z < zb:
				if z < gap0 or z > gap1:
					cyl(Vector3(gx, 1.3, z), 0.025, 2.6, M.iron, null, -1.0, 5)
				z += 0.28
			deco(Vector3(gx, 2.6, (za + zb) / 2.0), Vector3(0.1, 0.08, zb - za), M.iron)
			# aufgeschwungene Gittertür (Rahmen + Stäbe), Angel an gap1, in den Gang geschwenkt
			var dr := Node3D.new()
			add_child(dr)
			dr.position = Vector3(gx, Y0, gap1)
			dr.rotation.y = (PI / 2 - 1.1) if gx < -21 else (PI / 2 + 1.1)
			_bar_door(dr, 1.4, 2.5)
	# Stroh, Pfützen, Ketten in den Zellen
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var straw_m := st.col_mat(Color(0.62, 0.52, 0.28), 0.95)
	var straw_d := st.col_mat(Color(0.45, 0.37, 0.2), 0.95)
	for i in CELL_Z.size() - 1:
		var zc: float = (CELL_Z[i] + CELL_Z[i + 1]) / 2.0
		for cx in [-24.6, -17.4]:
			_straw(Vector3(cx + rng.randf_range(-0.3, 0.3), 0.0, zc + rng.randf_range(-1.0, 1.0)), rng, straw_m, straw_d)
			# Wandkette mit Fußfessel
			var wx: float = -25.95 if cx < -21 else -16.05
			_chain(Vector3(wx, 1.9, zc + rng.randf_range(-0.8, 0.8)), 1.0 if cx < -21 else -1.0, 6, M.iron)
	var pm := Prints.material(Prints.puddle(), Color(0.08, 0.1, 0.12, 0.7))
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	pm.roughness = 0.05
	pm.metallic_specular = 0.9
	for p in [Vector3(-21.4, 0.012, 6.0), Vector3(-20.5, 0.012, -4.0), Vector3(-21.8, 0.012, 16.0)]:
		var pu := MeshInstance3D.new()
		var pl := PlaneMesh.new()
		pl.size = Vector2(1.9, 1.5)
		pu.mesh = pl
		pu.material_override = pm
		add_child(pu)
		pu.position = p + Vector3(0, Y0, 0)
		pu.rotation.y = p.z * 0.7
	for z in [-9.0, 1.5, 12.5, 20.0]:
		torch(Vector3(-22.85, 2.6, z), z < 0.0, 1.0)
		torch(Vector3(-19.15, 2.6, z + 2.5), false, -1.0)
	# Treppe nach oben (Eingang) und große Tür am Südende (zum Treppenhaus)
	door_mesh(Vector3(-21.0, 0, 23.94), PI, 1.4, 2.3, "kerker")
	kerker_exit_door = door_mesh(Vector3(-21.0, 0, -13.94), 0.0, 1.8, 2.6, "kerker")
	sign_text("Zum Treppenhaus", Vector3(-21.0, 4.1, -13.85), 0.0, 30)
	# Filchs Kettenkammer (Zelle links, zweite von Süden): Wandbrett mit blank polierten Ketten und Fesseln
	sign_text("Kettenkammer – Privat!", Vector3(-22.9, 3.0, -3.75), PI / 2, 26)
	deco(Vector3(-25.9, 2.9, -3.75), Vector3(0.12, 0.25, 4.2), M.wood_dark)
	for k in 7:
		_chain(Vector3(-25.78, 2.85, -5.4 + k * 0.55), 1.0, 5 + (k % 3) * 2, M.brass)
	# Truhe mit Daumenschrauben, Eimer mit Öl
	deco(Vector3(-25.3, 0.3, -1.9), Vector3(0.8, 0.6, 1.0), M.wood_dark)
	deco(Vector3(-25.3, 0.62, -1.9), Vector3(0.84, 0.06, 1.04), M.iron)
	cyl(Vector3(-24.4, 0.22, -5.4), 0.2, 0.44, M.iron, null, 0.17)

# Gittertür: Drehpunkt an der Angel (lokal x = 0), Tür erstreckt sich nach +x
func _bar_door(n: Node3D, w: float, h: float) -> void:
	for yy in [0.08, h * 0.5, h - 0.06]:
		deco(Vector3(w / 2.0, yy, 0), Vector3(w, 0.07, 0.05), M.iron, n)
	for xx in [0.03, w - 0.03]:
		deco(Vector3(xx, h / 2.0, 0), Vector3(0.06, h, 0.06), M.iron, n)
	var k := 1
	while k * 0.2 < w - 0.1:
		var b := st.cyl(Vector3(k * 0.2, h / 2.0, 0), 0.02, h, M.iron, "y", n, -1.0, 5)
		b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		k += 1
	deco(Vector3(w - 0.12, h * 0.5, 0.06), Vector3(0.12, 0.18, 0.06), M.iron, n)   # Schloss

# Kette aus abwechselnd gedrehten Gliedern an einem Wandring, unten eine offene Schelle
func _chain(top: Vector3, dir: float, links: int, mat: Material) -> void:
	var n := Node3D.new()
	add_child(n)
	n.position = top + Vector3(0, Y0, 0)
	var plate := deco(Vector3(0, 0.05, 0), Vector3(0.05, 0.16, 0.12), M.iron, n)
	plate.position.x = -0.02 * dir
	for k in links:
		var l := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.022; tm.outer_radius = 0.04
		tm.rings = 8; tm.ring_segments = 6
		l.mesh = tm
		l.material_override = mat
		n.add_child(l)
		l.position = Vector3(0.04 * dir, -0.07 * k, 0)
		l.scale = Vector3(1, 1.6, 1)
		l.rotation = Vector3(PI / 2, 0, 0) if k % 2 == 0 else Vector3(PI / 2, PI / 2, 0)
	var cuff := MeshInstance3D.new()
	var cm := TorusMesh.new()
	cm.inner_radius = 0.06; cm.outer_radius = 0.085
	cuff.mesh = cm
	cuff.material_override = mat
	n.add_child(cuff)
	cuff.position = Vector3(0.06 * dir, -0.07 * links - 0.08, 0)
	cuff.rotation = Vector3(PI / 2, 0, 0.3)

# Strohhaufen: flacher Hügel + verstreute Halme
func _straw(c: Vector3, rng: RandomNumberGenerator, m: Material, d: Material) -> void:
	for k in 3:
		var hump := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 10; sm.rings = 5
		hump.mesh = sm
		hump.material_override = m if k != 1 else d
		add_child(hump)
		hump.position = c + Vector3(rng.randf_range(-0.35, 0.35), Y0 - 0.02, rng.randf_range(-0.45, 0.45))
		hump.scale = Vector3(rng.randf_range(0.45, 0.7), rng.randf_range(0.1, 0.18), rng.randf_range(0.5, 0.8))
		hump.rotation.y = rng.randf() * TAU
	for k in 26:
		var a := rng.randf() * TAU
		var r := rng.randf_range(0.3, 1.1)
		var h := deco(c + Vector3(cos(a) * r, 0.012, sin(a) * r), Vector3(rng.randf_range(0.18, 0.32), 0.012, 0.014), m if k % 3 else d)
		h.rotation.y = rng.randf() * TAU

# ---------------- Treppenhaus ----------------
func _build_stairs() -> void:
	shell("treppen", M.slab, M.stone, M.stone_dark)
	# feste Treppe an der Ostwand: vom Boden (z 20) hinauf zum Absatz L1 (y 3, z 2..8)
	for k in 10:
		solid(23.0, 26.0, 20.0 - 1.2 * (k + 1), 20.0 - 1.2 * k, 0.0, 0.3 * (k + 1), M.stone)
	solid(18.0, 26.0, 2.0, 8.0, 0.0, 3.0, M.stone)
	# Geländer am Absatz (nicht auf der Seite zur Drehtreppe)
	deco(Vector3(22.0, 3.5, 1.95), Vector3(8.0, 1.0, 0.1), M.wood_dark)
	# Ziel-Absatz L2 (y 6) im Westen mit Tür in den 1. Stock, Besenkammer-Absatz im Norden
	solid(8.0, 11.0, 2.0, 8.0, 0.0, 6.0, M.stone)
	solid(16.4, 19.6, 12.0, 15.4, 0.0, 6.0, M.stone)
	door_mesh(Vector3(8.06, 6.0, 5.0), PI / 2)
	sign_text("1. Stock", Vector3(8.2, 8.6, 5.0), PI / 2, 34)
	door_mesh(Vector3(18.0, 6.0, 15.34), PI, 0.9, 1.9)
	sign_text("Besenkammer", Vector3(18.0, 8.2, 15.2), PI, 26)
	# Ausgang unten: zum Korridor (Westwand) und Kerkertür (Südwand)
	door_mesh(Vector3(8.06, 0, 15.0), PI / 2)
	sign_text("Korridor", Vector3(8.2, 2.6, 15.0), PI / 2, 30)
	treppen_kerker_door = door_mesh(Vector3(12.0, 0, -9.94), 0.0, 1.8, 2.6, "kerker")
	sign_text("Kerker", Vector3(12.0, 4.1, -9.85), 0.0, 30)
	# Porträts an den Wänden (bunte Rahmen), Fackeln
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 10:
		var z := -8.0 + i * 3.0
		var y := 3.0 + rng.randf_range(0.0, 5.0)
		deco(Vector3(8.05, y, z), Vector3(0.06, 1.3, 1.0), M.brass)
		deco(Vector3(8.09, y, z), Vector3(0.04, 1.1, 0.8), st.col_mat(Color.from_hsv(rng.randf(), 0.4, 0.4), 0.7))
	for p in [Vector3(25.75, 2.5, 14.0), Vector3(25.75, 5.5, 4.0), Vector3(8.25, 8.0, 2.4), Vector3(8.25, 2.5, 8.0), Vector3(14.0, 7.0, 21.75)]:
		torch(p, false, 1.0 if p.x > 20.0 else -1.0)
	# die bewegliche Treppe: dreht sich um ihren Fuß am Absatz L1 (x 18, z 5)
	ramp = AnimatableBody3D.new()
	ramp.collision_layer = 5
	ramp.sync_to_physics = false
	add_child(ramp)
	ramp.position = Vector3(18.0, Y0 + 3.0, 5.0)
	var ang := atan2(3.0, 7.0)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(7.7, 0.3, 1.6)
	cs.shape = sh
	cs.position = Vector3(-3.5, 1.35, 0)
	cs.rotation.z = -ang
	ramp.add_child(cs)
	for k in 12:
		var f := (k + 0.5) / 12.0
		deco(Vector3(-7.0 * f, 3.0 * f - 0.12, 0), Vector3(0.62, 0.26, 1.6), M.stone, ramp)
	for sd in [-0.85, 0.85]:
		var rail := deco(Vector3(-3.5, 1.75, sd), Vector3(7.7, 0.08, 0.06), M.wood_dark, ramp)
		rail.rotation.z = -ang
	_set_ramp(0, true)

func _ramp_yaw(d: int) -> float:
	return 0.0 if d == 0 else PI / 2.0

func _set_ramp(d: int, instant := false) -> void:
	ramp_dir = d
	if instant:
		ramp.rotation.y = _ramp_yaw(d)
		return
	ramp_turning = true
	g.audio.play("clank", -8.0, 0.6)
	var tw := create_tween()
	tw.tween_property(ramp, "rotation:y", _ramp_yaw(d), 2.2).set_trans(Tween.TRANS_SINE)
	tw.finished.connect(func(): ramp_turning = false)

func _on_ramp() -> bool:
	var lp := ramp.to_local(g.filch.global_position)
	return lp.x < 0.3 and lp.x > -7.6 and absf(lp.z) < 1.2 and lp.y > -0.6 and lp.y < 4.0

# ---------------- 1. Stock: Gang + Mädchentoilette ----------------
var sinks: Array = []
var bath_door: Node3D          # Türblatt der Mädchentoilette (liegt nach dem Troll am Boden)
var BATH_DOOR_FIXED := Transform3D(Basis.from_euler(Vector3(0, -1.3, 0)), Vector3(16.0, 0.0, -17.0))
var BATH_DOOR_BROKEN := Transform3D(Basis.from_euler(Vector3(0, 0.45, PI / 2)), Vector3(19.5, 0.05, -18.0))
func _build_stock1() -> void:
	shell("stock1", M.slab, M.stone, M.stone_dark)
	# Trennwand Gang (x 8..16) | Toilette (x 16..30) mit Türöffnung bei z -19..-17
	solid(15.8, 16.2, -25.0, -19.0, 0.0, 4.2, M.stone)
	solid(15.8, 16.2, -17.0, -12.0, 0.0, 4.2, M.stone)
	deco(Vector3(16.0, 3.55, -18.0), Vector3(0.4, 1.3, 2.0), M.stone)
	# Türblatt (Angel bei z -17); geschlossen wäre rotation.y = PI/2, normal steht es offen
	bath_door = Node3D.new()
	add_child(bath_door)
	deco(Vector3(0, 1.45, -1.0), Vector3(0.08, 2.8, 1.9), M.wood_dark, bath_door)
	deco(Vector3(0.06, 1.4, -1.7), Vector3(0.06, 0.08, 0.08), M.brass, bath_door)
	set_bath_door(false)
	sign_text("Mädchen", Vector3(15.75, 3.4, -18.0), -PI / 2, 30)
	# Fliesenboden in der Toilette
	deco(Vector3(23.0, 0.005, -18.5), Vector3(13.8, 0.01, 12.8), M.tile)
	# Waschbecken an der Nordwand
	for x in [19.5, 21.5, 23.5, 25.5]:
		var n := Node3D.new()
		add_child(n)
		n.position = Vector3(x, Y0, -12.35)
		deco(Vector3(0, 0.85, 0), Vector3(0.9, 0.25, 0.55), M.porcelain, n)
		deco(Vector3(0, 0.4, 0.1), Vector3(0.2, 0.8, 0.2), M.porcelain, n)
		deco(Vector3(0, 1.1, 0.2), Vector3(0.05, 0.25, 0.05), M.brass, n)
		sinks.append(n)
		# Spiegel hängt fest an der Wand (fällt nicht mit um)
		deco(Vector3(x, 1.75, -12.03), Vector3(0.78, 0.88, 0.03), M.wood_dark)
		deco(Vector3(x, 1.75, -12.05), Vector3(0.7, 0.8, 0.03), st.col_mat(Color(0.62, 0.66, 0.68), 0.08, 0.7))
	# Kabinen an der Südwand
	for i in 4:
		var x := 20.0 + i * 1.8
		solid(x - 0.85, x - 0.8, -25.0, -23.4, 0.0, 2.1, M.wood)
		deco(Vector3(x, 1.05, -23.4), Vector3(1.4, 2.0, 0.05), M.wood)
		cyl(Vector3(x, 0.25, -24.5), 0.22, 0.5, M.porcelain)
	solid(26.95, 27.0, -25.0, -23.4, 0.0, 2.1, M.wood)
	torch(Vector3(8.25, 2.4, -16.0), false, -1.0)
	torch(Vector3(29.75, 2.6, -15.0), false, 1.0)
	torch(Vector3(29.75, 2.6, -21.5), false, 1.0)
	door_mesh(Vector3(8.06, 0, -18.0), PI / 2)
	sign_text("Treppenhaus", Vector3(8.2, 2.6, -18.0), PI / 2, 30)

# Toilettentür: eingeschlagen (liegt am Boden) bzw. wieder eingehängt (steht offen). k: 0 = kaputt, 1 = heil
func set_bath_door(broken: bool) -> void:
	_bath_door_k(0.0 if broken else 1.0)

func _bath_door_k(k: float) -> void:
	var a := BATH_DOOR_BROKEN
	var b := BATH_DOOR_FIXED
	var tr := a.interpolate_with(b, k)
	bath_door.transform = Transform3D(tr.basis, tr.origin + Vector3(0, Y0, 0))

# Waschbecken umgeworfen (nach dem Troll) bzw. repariert; k zwischen 0 (kaputt) und 1 (heil)
func break_sink(i: int, broken: bool) -> void:
	sink_k(i, 0.0 if broken else 1.0)

func sink_k(i: int, k: float) -> void:
	var n: Node3D = sinks[i]
	var b := 1.0 - k
	n.rotation = Vector3(-1.3 * b, 0.5 * (i - 1.5) * b, 0.0)
	n.position.z = -12.35 - 0.85 * b
	n.position.y = Y0 + 0.3 * b

# ---------------- Zonen + Karte ----------------
func zone_of(p: Vector3) -> String:
	if p.y > -20.0:
		return ""
	for k in ROOMS:
		if (ROOMS[k].r as Rect2).grow(0.5).has_point(Vector2(p.x, p.z)):
			return k
	return ""

func _update_zone() -> void:
	var z := zone_of(g.filch.global_position)
	if z == zone:
		return
	zone = z
	g.map_view.set_info(castle.map_info() if z == "" else map_info(z))
	g.audio.set_outdoors(z == "" and g.filch.global_position.z > -21.5)

func map_info(room: String) -> Dictionary:
	var R: Rect2 = ROOMS[room].r
	var shapes: Array = []
	for c in castle.colliders:
		if c.top < Y0 - 0.1 or c.bottom > Y0 + 9.5:
			continue
		var r := Rect2(c.minX, c.minZ, c.maxX - c.minX, c.maxZ - c.minZ)
		if not r.intersects(R.grow(0.6)) or r.size.x > R.size.x + 0.5 and r.size.y > R.size.y + 0.5:
			continue
		var low: bool = c.top - c.bottom < 1.5
		shapes.append({ "t": "rect", "r": r, "fill": 0.0 if low else 1.0, "w": 1.0 if low else 1.6 })
	for l in labels:
		if l[4] == room:
			shapes.append({ "t": "label", "text": l[0], "p": l[1], "size": l[2], "rot": l[3] })
	return { "title": ROOMS[room].title, "bounds": R.grow(2.0), "shapes": shapes, "ylo": Y0 - 5.0, "yhi": Y0 + 12.0 }

func _ready() -> void:
	labels = [
		["Schreibtisch", Vector2(-0.7, -64.9), 14, 0.0, "buero"], ["Akten", Vector2(-3.0, -63.8), 13, -PI / 2, "buero"],
		["Konfisziert", Vector2(3.0, -63.5), 13, -PI / 2, "buero"],
		["Kettenkammer", Vector2(-24.5, -3.75), 13, 0.0, "kerker"], ["Zum Treppenhaus", Vector2(-21, -12.6), 14, 0.0, "kerker"],
		["Treppe nach oben", Vector2(-21, 22.6), 14, 0.0, "kerker"],
		["Bewegliche Treppe", Vector2(14.5, 6.6), 14, 0.0, "treppen"], ["1. Stock", Vector2(9.5, 1.4), 14, 0.0, "treppen"],
		["Besenkammer", Vector2(18, 16.4), 12, 0.0, "treppen"], ["Kerker", Vector2(12, -8.6), 13, 0.0, "treppen"],
		["Mädchentoilette", Vector2(23, -15.0), 14, 0.0, "stock1"], ["Gang", Vector2(12, -18), 14, 0.0, "stock1"],
	]

func _process(dt: float) -> void:
	if g == null:
		return
	_update_zone()
	# bewegliche Treppe: alle 7 s umschwenken – aber nie, während Filch darauf steht
	ramp_t += dt
	if ramp_t > 7.0 and not ramp_turning and not _on_ramp():
		ramp_t = 0.0
		_set_ramp(1 - ramp_dir)
