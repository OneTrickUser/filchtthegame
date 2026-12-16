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
	"treppen": { "r": Rect2(8, -10, 30, 34), "h": 20.0, "title": "Großes Treppenhaus" },
	"stock1": { "r": Rect2(8, -25, 22, 13), "h": 4.2, "title": "Erster Stock · Mädchentoilette" },
	"schulleiter": { "r": Rect2(44, -11, 11, 11), "h": 5.5, "title": "Büro des Schulleiters" },
	"bibliothek": { "r": Rect2(-8, -12, 15.6, 16), "h": 6.0, "y": 10.0, "title": "Bibliothek" },
	"duell": { "r": Rect2(44, 9, 6, 14), "h": 3.6, "y": 5.0, "title": "Besenkammer · Duellierclub für Squibs" },
	"schlafsaal": { "r": Rect2(12, 25, 12, 9), "h": 3.6, "y": 15.0, "title": "Schlafsaal der Erstklässler" },
}

var g
var castle: Castle
var st: Station
var M := {}
var zone := ""
var doors: Array = []
var ramps: Array = []     # bewegliche Treppen: { body, yaws, i, t, period, turning, gate, gate_vis, L, rise, swing }
var ramps_frozen := false  # Test: Treppen bleiben stehen
var shelf_items: Array = []
var kerker_exit_door: Node3D
var treppen_kerker_door: Node3D   # dieselbe Tür von der Treppenhaus-Seite
var letter: Node3D
var labels: Array = []     # [Text, Position(x,z), Größe, Drehung, Raum]
var headmaster: Npc        # Dumbledore an seinem Schreibtisch
var hm_talks := 0
var hm_orb: Node3D
var hm_bird: Node3D
var has_library := false
var lib_lamp: Node3D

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
	_build_head_office()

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
	var b: float = ROOMS[room].get("y", 0.0)
	var x0 := R.position.x
	var x1 := R.end.x
	var z0 := R.position.y
	var z1 := R.end.y
	solid(x0 - 0.4, x1 + 0.4, z0 - 0.4, z1 + 0.4, b - 0.5, b, floor_m)
	solid(x0 - 0.4, x0, z0, z1, b, b + h, wall_m)
	solid(x1, x1 + 0.4, z0, z1, b, b + h, wall_m)
	solid(x0 - 0.4, x1 + 0.4, z0 - 0.4, z0, b, b + h, wall_m)
	solid(x0 - 0.4, x1 + 0.4, z1, z1 + 0.4, b, b + h, wall_m)
	solid(x0 - 0.4, x1 + 0.4, z0 - 0.4, z1 + 0.4, b + h, b + h + 0.4, ceil_m)

func torch(p: Vector3, shadow := false, side := 0.0) -> void:
	castle.add_torch(p + Vector3(0, Y0, 0), shadow, side)
	deco(p + Vector3(0, -0.35, 0), Vector3(0.12, 0.4, 0.12), M.iron)

# Tür mit Steinrahmen. depth: wie weit der Rahmen aus der Wand ragt (verdeckt Vertäfelungen dahinter).
# Alle Türen haben die schwere Grundform (Quaderlaibung, Rundbogen mit Schlussstein, eisenbeschlagene Bohlen mit
# Gitterbändern, Angelbändern, Nieten, vergitterter Klappe, Riegel). style = Ziel der Tür, gibt Farbe + Erkennungszeichen:
# kerker (Kette, Schloss, Schleim), verboten (Bretter + Kette), buero/korridor (Katzenklappe, Schlüsselbund),
# treppen (Hauswappen), klo (Pfütze, „Außer Betrieb“), bibliothek (offenes Buch), schulleiter (Gold, Stern),
# besen (Besen + Eimer), pokal (Pokal), astro (blau, Mond + Sterne).
# Das Türblatt hängt an n.get_meta("leaf") (Drehpunkt unten), damit es aufgebrochen werden kann.
const DOOR_WOOD := {
	"kerker": Color(0.17, 0.11, 0.07), "verboten": Color(0.2, 0.12, 0.08), "buero": Color(0.27, 0.17, 0.1),
	"korridor": Color(0.27, 0.17, 0.1), "treppen": Color(0.3, 0.2, 0.13), "klo": Color(0.34, 0.29, 0.22),
	"bibliothek": Color(0.38, 0.23, 0.12), "schulleiter": Color(0.26, 0.11, 0.1), "besen": Color(0.36, 0.27, 0.16),
	"pokal": Color(0.3, 0.2, 0.13), "astro": Color(0.11, 0.14, 0.3),
}
func door_mesh(p: Vector3, rot_y: float, w := 1.3, h := 2.3, style := "treppen", depth := 0.2) -> Node3D:
	var dungeon := style == "kerker" or style == "verboten"
	var n := Node3D.new()
	add_child(n)
	n.position = p + Vector3(0, Y0, 0)
	n.rotation.y = rot_y
	var fz := depth / 2.0 - 0.1       # Rahmen ragt nach vorne (+z) heraus
	var front := fz + depth / 2.0     # Vorderkante des Rahmens
	var leaf := Node3D.new()
	n.add_child(leaf)
	leaf.position.z = front - 0.14
	n.set_meta("leaf", leaf)
	var R := w / 2.0
	var hr := h - R                    # Höhe des geraden Teils, darüber der Rundbogen
	if dungeon:
		hr = h                         # Kerker: Bogen sitzt obendrauf (Tür höher)
	var top := hr + R
	var fw := 0.42 if dungeon else 0.34
	var stone: Material = st.col_mat(Color(0.2, 0.19, 0.18), 0.95) if dungeon else M.stone_dark
	var gold := st.col_mat(Color(0.85, 0.66, 0.25), 0.3, 0.9)
	var iron: Material = st.col_mat(Color(0.12, 0.1, 0.09), 0.6, 0.7)
	if style == "schulleiter" or style == "pokal":
		iron = st.col_mat(Color(0.42, 0.3, 0.14), 0.45, 0.8)    # dunkle Bronze, Gold nur fürs Zeichen
	# dunkle Nische hinter dem Blatt (sichtbar, wenn die Tür fehlt) – 1 cm vor der Wandfläche, sonst flackert sie
	deco(Vector3(0, top / 2.0, -0.03), Vector3(w, top, 0.04), st.col_mat(Color(0.02, 0.02, 0.025), 1.0), n)
	# Laibung aus groben, leicht verkippten Quadern
	var rows := 6 if dungeon else 5
	for sx in [-1.0, 1.0]:
		for k in rows:
			var bh := hr / rows
			var jut := (0.07 if dungeon else 0.05) if (k + (1 if sx > 0 else 0)) % 2 == 0 else 0.0
			var q := deco(Vector3(sx * (R + fw / 2.0 + jut / 2.0), bh * (k + 0.5), fz + jut * 0.5), Vector3(fw + jut, bh - 0.035, depth + jut), stone, n)
			q.rotation.z = (0.03 if k % 2 == 0 else -0.025) * sx
	# Rundbogen aus Keilsteinen mit vorstehendem Schlussstein
	var nk := 9 if dungeon else 7
	for k in nk:
		var a := PI * (k + 0.5) / nk
		var key := k == nk / 2
		var ks := deco(Vector3(cos(a) * (R + fw / 2.0), hr + sin(a) * (R + fw / 2.0), fz + (0.06 if key else 0.0)), Vector3(fw * (1.3 if key else 1.0), R * (0.42 if dungeon else 0.46) * (1.25 if key else 1.0), depth + (0.12 if key else 0.0)), stone, n)
		ks.rotation.z = a - PI / 2.0
	# Bohlen in Zielfarbe
	var base: Color = DOOR_WOOD.get(style, DOOR_WOOD["treppen"])
	var planks := 6 if dungeon else 5
	for k in planks:
		var pw := w / planks
		var col := base.darkened(0.12 * ((k * 7) % 3) / 2.0)
		deco(Vector3(-R + pw * (k + 0.5), hr / 2.0, 0), Vector3(pw - 0.025, hr, 0.12), st.col_mat(col, 0.9), leaf)
	st.cyl(Vector3(0, hr, -0.01), R - 0.01, 0.1, st.col_mat(base.darkened(0.12), 0.9), "z", leaf, -1.0, 16)
	# drei Eisenbänder quer mit Nieten, das obere/untere läuft als langes Angelband mit Spitze aus
	for yy in [0.45, hr * 0.5, hr - 0.45]:
		deco(Vector3(-R * 0.08, yy, 0.085), Vector3(w * 0.84, 0.11, 0.03), iron, leaf)
		var tip := deco(Vector3(R * 0.34, yy, 0.085), Vector3(0.14, 0.14, 0.03), iron, leaf)
		tip.rotation.z = PI / 4
		for k in 5:
			deco(Vector3(-R * 0.82 + k * R * 0.36, yy, 0.105), Vector3(0.045, 0.045, 0.03), iron, leaf)
	# nur der Kerker: Gitterbänder diagonal übers Blatt
	if style == "kerker":
		for sgn in [-1.0, 1.0]:
			for k in 4:
				var bar := deco(Vector3((-R * 0.55 + k * R * 0.37), hr / 2.0, 0.07), Vector3(0.05, hr * 1.12, 0.025), iron, leaf)
				bar.rotation.z = sgn * 0.42
	# Astronomieturm: goldene Sterne aufs Blatt
	if style == "astro":
		for yy in range(4):
			for xx in range(4):
				var sy := 0.75 + yy * (hr - 1.2) / 3.0 + 0.12
				for a2 in [0.0, PI / 4]:
					deco(Vector3(-R * 0.66 + xx * R * 0.44, sy, 0.09), Vector3(0.06, 0.06, 0.03), gold, leaf).rotation.z = a2
	# vergitterte Klappe
	var hy := hr * 0.74
	deco(Vector3(0, hy, 0.07), Vector3(0.42, 0.3, 0.03), st.col_mat(Color(0.02, 0.02, 0.02), 1.0), leaf)
	for k in 4:
		deco(Vector3(-0.15 + k * 0.1, hy, 0.095), Vector3(0.03, 0.34, 0.03), iron, leaf)
	deco(Vector3(0, hy, 0.095), Vector3(0.46, 0.03, 0.03), iron, leaf)
	# Riegel
	deco(Vector3(R * 0.55, hr * 0.46, 0.11), Vector3(0.5, 0.07, 0.06), iron, leaf)
	deco(Vector3(R * 0.72, hr * 0.46, 0.11), Vector3(0.08, 0.16, 0.08), iron, leaf)
	# Ringgriff
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.09 if dungeon else 0.075
	tm.outer_radius = 0.13 if dungeon else 0.11
	ring.mesh = tm
	ring.material_override = iron
	leaf.add_child(ring)
	ring.position = Vector3(w * 0.3, hr * 0.38, 0.1)
	ring.rotation.x = PI / 2
	_door_sign(style, n, leaf, R, hr, h, front, fw, iron, gold)
	# Kollision: die ganze Tür samt Rahmen ist massiv (Türen sind Übergänge per E, man läuft nie hindurch)
	var ext := R + fw + 0.05
	var zb := -0.05
	var zf := fz + depth / 2.0 + 0.05
	var corners := [Vector3(-ext, 0, zb), Vector3(ext, 0, zb), Vector3(-ext, 0, zf), Vector3(ext, 0, zf)]
	var lo := Vector2(1e9, 1e9)
	var hi := Vector2(-1e9, -1e9)
	for c in corners:
		var wc: Vector3 = n.position + (c as Vector3).rotated(Vector3.UP, rot_y)
		lo = Vector2(minf(lo.x, wc.x), minf(lo.y, wc.z))
		hi = Vector2(maxf(hi.x, wc.x), maxf(hi.y, wc.z))
	castle.add_box_collider({ "minX": lo.x, "maxX": hi.x, "minZ": lo.y, "maxZ": hi.y, "top": n.position.y + top + fw, "bottom": n.position.y }, true, 5)
	return n

func _door_torus(parent: Node3D, pos: Vector3, ri: float, ro: float, mat: Material, rot := Vector3(PI / 2, 0, 0)) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = ri
	t.outer_radius = ro
	mi.mesh = t
	mi.material_override = mat
	parent.add_child(mi)
	mi.position = pos
	mi.rotation = rot
	return mi

# Erkennungszeichen je Ziel (im Bogenfeld des Blatts bzw. vor der Tür)
func _door_sign(style: String, n: Node3D, leaf: Node3D, R: float, hr: float, h: float, front: float, fw: float, iron: Material, gold: Material) -> void:
	var ey := hr + R * 0.42             # Mitte des Bogenfelds
	match style:
		"kerker", "verboten":
			# Kette mit Vorhängeschloss am Riegel
			for k in 5:
				_door_torus(leaf, Vector3(R * 0.62, hr * 0.46 - 0.06 - k * 0.075, 0.13), 0.025, 0.045, iron, Vector3(PI / 2, 0, (k % 2) * PI / 2))
			deco(Vector3(R * 0.62, hr * 0.46 - 0.46, 0.13), Vector3(0.12, 0.14, 0.06), M.brass, leaf)
			if style == "kerker":
				# grüner Schleim läuft aus den Fugen, Totenkopf-Nagel im Bogenfeld
				var slime := st.col_mat(Color(0.16, 0.3, 0.1), 0.25, 0.0, Color(0.1, 0.25, 0.05), 0.25)
				for e in [[-1.0, 0.9, 0.7], [1.0, 0.5, 1.1], [-1.0, 0.25, 0.45]]:
					deco(Vector3(e[0] * (R + fw * 0.5), hr * e[1], front + 0.02), Vector3(0.07, e[2], 0.02), slime, n)
				var bone := st.col_mat(Color(0.82, 0.78, 0.66), 0.8)
				var sk := MeshInstance3D.new()
				var sm := SphereMesh.new()
				sm.radius = 0.11; sm.height = 0.2
				sk.mesh = sm
				sk.material_override = bone
				leaf.add_child(sk)
				sk.position = Vector3(0, ey + 0.03, 0.1)
				deco(Vector3(0, ey - 0.09, 0.1), Vector3(0.12, 0.07, 0.1), bone, leaf)
				for sx in [-0.04, 0.04]:
					deco(Vector3(sx, ey + 0.02, 0.2), Vector3(0.035, 0.04, 0.02), st.col_mat(Color(0.02, 0.02, 0.02), 1.0), leaf)
			else:
				# Bretter quer vernagelt: Betreten verboten
				var board := st.col_mat(Color(0.5, 0.38, 0.24), 0.9)
				for sgn in [-1.0, 1.0]:
					var b := deco(Vector3(0, hr * 0.55, 0.17), Vector3(R * 2.5, 0.2, 0.04), board, leaf)
					b.rotation.z = sgn * 0.55
				var red := st.col_mat(Color(0.6, 0.06, 0.05), 0.7)
				deco(Vector3(0, ey, 0.1), Vector3(0.5, 0.2, 0.03), red, leaf)
		"buero", "korridor":
			# Katzenklappe für Mrs Norris + Schlüsselbund am Haken
			deco(Vector3(-R * 0.35, 0.2, 0.08), Vector3(0.32, 0.3, 0.05), st.col_mat(Color(0.04, 0.03, 0.02), 1.0), leaf)
			deco(Vector3(-R * 0.35, 0.21, 0.11), Vector3(0.26, 0.24, 0.02), st.col_mat(DOOR_WOOD["buero"].lightened(0.2), 0.8), leaf)
			deco(Vector3(-R * 0.35, 0.33, 0.12), Vector3(0.3, 0.03, 0.03), M.brass, leaf)
			deco(Vector3(R * 0.45, hr * 0.62, 0.1), Vector3(0.04, 0.04, 0.08), iron, leaf)
			_door_torus(leaf, Vector3(R * 0.45, hr * 0.62 - 0.08, 0.13), 0.05, 0.065, M.brass, Vector3(0, 0, 0))
			for k in 3:
				var key := deco(Vector3(R * 0.45 + (k - 1) * 0.04, hr * 0.62 - 0.2, 0.14), Vector3(0.025, 0.16, 0.015), M.brass, leaf)
				key.rotation.z = (k - 1) * 0.35
			# kleine Katzensilhouette im Bogenfeld
			var cat := st.col_mat(Color(0.08, 0.07, 0.07), 0.9)
			deco(Vector3(0, ey - 0.04, 0.1), Vector3(0.2, 0.14, 0.03), cat, leaf)
			deco(Vector3(0.08, ey + 0.07, 0.1), Vector3(0.11, 0.1, 0.03), cat, leaf)
			for sx in [0.05, 0.11]:
				var ear := deco(Vector3(sx, ey + 0.13, 0.1), Vector3(0.04, 0.04, 0.03), cat, leaf)
				ear.rotation.z = PI / 4
			var tail := deco(Vector3(-0.13, ey + 0.02, 0.1), Vector3(0.03, 0.16, 0.03), cat, leaf)
			tail.rotation.z = 0.5
		"treppen":
			# Wappen der vier Häuser
			var cols := [Color(0.6, 0.1, 0.08), Color(0.1, 0.38, 0.18), Color(0.8, 0.62, 0.1), Color(0.12, 0.2, 0.55)]
			for k in 4:
				var x := (k - 1.5) * R * 0.36
				var y := ey - absf(k - 1.5) * 0.06
				deco(Vector3(x, y + 0.03, 0.1), Vector3(0.13, 0.12, 0.03), st.col_mat(cols[k], 0.6), leaf)
				var tipm := deco(Vector3(x, y - 0.04, 0.1), Vector3(0.092, 0.092, 0.03), st.col_mat(cols[k], 0.6), leaf)
				tipm.rotation.z = PI / 4
		"klo":
			# Pfütze vor der Tür, tropfendes Rohr, Schild „Außer Betrieb“
			var water := st.col_mat(Color(0.3, 0.42, 0.5), 0.05, 0.2)
			water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			water.albedo_color.a = 0.6
			var pud := cyl(Vector3(0.15, 0.012, front + 0.5), 0.55, 0.01, water, n, -1.0, 18)
			pud.scale = Vector3(1.3, 1.0, 0.8)
			deco(Vector3(R + fw * 0.6, h * 0.85, front + 0.04), Vector3(0.08, h * 0.3, 0.08), st.col_mat(Color(0.35, 0.22, 0.12), 0.5, 0.6), n)
			deco(Vector3(R + fw * 0.6, h * 0.69, front + 0.04), Vector3(0.11, 0.05, 0.11), st.col_mat(Color(0.35, 0.22, 0.12), 0.5, 0.6), n)
			var sign := deco(Vector3(0, hr * 0.55, 0.12), Vector3(0.62, 0.22, 0.02), st.col_mat(Color(0.85, 0.8, 0.65), 0.9), leaf)
			sign.rotation.z = 0.08
			var l := Label3D.new()
			l.text = "Außer Betrieb"
			l.font = load("res://fonts/Caladea-Bold.ttf")
			l.font_size = 26
			l.pixel_size = 0.0035
			l.modulate = Color(0.35, 0.06, 0.04)
			l.position = Vector3(0, hr * 0.55, 0.135)
			l.rotation.z = 0.08
			leaf.add_child(l)
			# Wassertropfen im Bogenfeld
			var drop := MeshInstance3D.new()
			var dm := SphereMesh.new()
			dm.radius = 0.08; dm.height = 0.2
			drop.mesh = dm
			drop.material_override = st.col_mat(Color(0.35, 0.6, 0.85), 0.1, 0.1, Color(0.2, 0.45, 0.7), 0.4)
			leaf.add_child(drop)
			drop.position = Vector3(0, ey - 0.02, 0.1)
		"bibliothek":
			# offenes Buch im Bogenfeld, Messingecken
			var cover := st.col_mat(Color(0.35, 0.08, 0.07), 0.8)
			var page := st.col_mat(Color(0.92, 0.88, 0.76), 0.9)
			for sx in [-1.0, 1.0]:
				var c := deco(Vector3(sx * 0.12, ey, 0.09), Vector3(0.24, 0.2, 0.03), cover, leaf)
				c.rotation.z = -sx * 0.18
				var pg := deco(Vector3(sx * 0.115, ey + 0.01, 0.11), Vector3(0.21, 0.17, 0.02), page, leaf)
				pg.rotation.z = -sx * 0.18
				for li in 3:
					var ln := deco(Vector3(sx * 0.115, ey + 0.05 - li * 0.04, 0.125), Vector3(0.14, 0.012, 0.01), st.col_mat(Color(0.3, 0.25, 0.2), 1.0), leaf)
					ln.rotation.z = -sx * 0.18
			for sx in [-1.0, 1.0]:
				for yy in [0.12, hr - 0.12]:
					deco(Vector3(sx * (R - 0.09), yy, 0.08), Vector3(0.14, 0.14, 0.02), M.brass, leaf)
		"schulleiter":
			# Purpur und Gold, goldener Stern
			deco(Vector3(0, ey, 0.085), Vector3(0.34, 0.34, 0.02), st.col_mat(Color(0.3, 0.1, 0.35), 0.6), leaf).rotation.z = PI / 4
			for a in [0.0, PI / 4]:
				deco(Vector3(0, ey, 0.1), Vector3(0.17, 0.17, 0.03), gold, leaf).rotation.z = a
		"besen":
			# Besen lehnt an der Wand, Eimer daneben
			var stick := st.cyl(Vector3(R + fw + 0.2, 0.75, front + 0.15), 0.025, 1.5, st.col_mat(Color(0.45, 0.32, 0.18), 0.8), "y", n)
			stick.rotation.z = 0.18
			var br := st.cyl(Vector3(R + fw + 0.31, 0.12, front + 0.15), 0.07, 0.3, st.col_mat(Color(0.7, 0.58, 0.3), 1.0), "y", n, 0.13, 10)
			br.rotation.z = 0.18
			st.cyl(Vector3(-R - fw - 0.25, 0.16, front + 0.2), 0.17, 0.32, st.col_mat(Color(0.45, 0.46, 0.48), 0.4, 0.7), "y", n, 0.13, 14)
			_door_torus(n, Vector3(-R - fw - 0.25, 0.34, front + 0.2), 0.15, 0.165, iron, Vector3(0, 0, 0.5))
			# gekreuzte Besen im Bogenfeld
			for sgn in [-1.0, 1.0]:
				var s2 := deco(Vector3(0, ey, 0.1), Vector3(0.025, 0.36, 0.02), st.col_mat(Color(0.6, 0.45, 0.25), 0.8), leaf)
				s2.rotation.z = sgn * 0.6
		"pokal":
			var cup := st.cyl(Vector3(0, ey + 0.05, 0.11), 0.09, 0.13, gold, "y", leaf, 0.05, 14)
			cup.scale.z = 0.4
			deco(Vector3(0, ey - 0.06, 0.11), Vector3(0.03, 0.1, 0.03), gold, leaf)
			deco(Vector3(0, ey - 0.12, 0.11), Vector3(0.14, 0.03, 0.04), gold, leaf)
			for sx in [-1.0, 1.0]:
				_door_torus(leaf, Vector3(sx * 0.1, ey + 0.06, 0.11), 0.025, 0.04, gold, Vector3(0, 0, 0))
		"astro":
			# Mondsichel aus zwei Scheiben
			st.cyl(Vector3(0, ey, 0.09), 0.14, 0.02, gold, "z", leaf, -1.0, 20)
			st.cyl(Vector3(0.06, ey + 0.03, 0.1), 0.12, 0.02, st.col_mat(DOOR_WOOD["astro"], 0.8), "z", leaf, -1.0, 20)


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
	d.it = g.add_interact({ "pos": d.at, "r": 1.5, "label": d.label, "on_done": use, "extra": true })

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

# Türen im Schloss (Korridor + Büro), mit tiefem Rahmen vor der Holzvertäfelung
func castle_door_meshes() -> void:
	var Y := -Y0
	door_mesh(Vector3(0, Y, -61.94), 0.0, 1.8, 2.8, "buero", 0.8)
	sign_text("Hausmeister", Vector3(0, Y + 3.55, -61.2), 0.0, 30)
	door_mesh(Vector3(-3.72, Y, -50.0), PI / 2, 1.4, 2.3, "kerker", 0.4)
	sign_text("Kerker", Vector3(-3.45, Y + 3.6, -50.0), PI / 2, 30)
	door_mesh(Vector3(3.72, Y, -30.0), -PI / 2, 1.3, 2.3, "treppen", 0.4)
	sign_text("Treppenhaus", Vector3(3.45, Y + 2.65, -30.0), -PI / 2, 30)

# Alle Übergänge. Das Treppenhaus ist immer offen; Kerker und Kerker-Südtür hängen an Bedingungen.
func make_doors(kerker_open: Callable, kerker_exit_open: Callable) -> void:
	# Büro
	add_door(Vector3(0, 0, -61.3), "Büro betreten", Vector3(0, Y0, -60.1), PI)
	add_door(Vector3(0, Y0, -59.6), "Zum Korridor", Vector3(0, 0, -60.4), 0.0)
	# Kerker (oben: Korridor, unten im Treppenhaus über die Senke)
	var dk := add_door(Vector3(-3.3, 0, -50.0), "Kerkertreppe hinunter", Vector3(-21.0, Y0, 22.4), PI, kerker_open)
	dk.locked_msg = "Abgeschlossen. Den Schlüssel hat … der Hausmeister. Später."
	add_door(Vector3(-21.0, Y0, 23.3), "Hinauf in den Korridor", Vector3(-3.0, 0, -50.0), PI / 2)
	var dx := add_door(Vector3(-21.0, Y0, -13.3), "Ins Treppenhaus", Vector3(11.5, Y0 - PIT_D, -8.6), 0.0, kerker_exit_open)
	dx.locked_msg = "Die schwere Tür klemmt."
	var dt := add_door(Vector3(11.5, Y0 - PIT_D, -9.3), "In den Kerker", Vector3(-21.0, Y0, -12.4), 0.0, kerker_open)
	dt.locked_msg = "Von hier unten zu. Und der Kerker gehört nachts den Ratten. Und mir."
	# Treppenhaus
	add_door(Vector3(3.3, 0, -30.0), "Ins Treppenhaus", Vector3(9.0, Y0, 15.0), PI / 2)
	add_door(Vector3(8.7, Y0, 15.0), "Zum Korridor", Vector3(3.0, 0, -30.0), -PI / 2)
	add_door(Vector3(8.7, Y0 + 10.0, 6.0), "In den 1. Stock", Vector3(9.2, Y0, -18.0), PI / 2)
	add_door(Vector3(8.7, Y0, -18.0), "Zum Treppenhaus", Vector3(9.6, Y0 + 10.0, 6.0), PI / 2)
	var locked := [
		[Vector3(37.3, Y0 + 5.0, 16.0), "Besenkammer öffnen", "Besen. Eimer. Ein Sandwich von 1971. Sonst nichts."],
		[Vector3(37.3, Y0 + 10.0, 16.5), "Pokalzimmer", "Das Pokalzimmer. Gestern poliert. Heute nicht. Basta."],
		[Vector3(28.0, Y0 + 15.0, 23.3), "Dritter Stock", "„Betreten verboten – auf Anordnung des Schulleiters.“ Sogar für den Hausmeister. Unerhört."],
		[Vector3(34.0, Y0 + 15.0, 23.3), "Astronomieturm", "Abgeschlossen. Nachts nur für den Unterricht. Und für Pärchen, die ich gleich erwische."],
	]
	if int(g.chapter) >= 3:
		locked.remove_at(1)    # Pokalzimmer: dort gibt es jetzt den Nebenjob „Pokale polieren“
		locked.remove_at(0)    # Besenkammer: jetzt der Duellierclub (Tür legt Duel an)
	# Bibliothek (1. Stock, Westgalerie) – ab Kapitel 3 offen
	if has_library:
		add_door(Vector3(8.7, Y0 + 10.0, -4.0), "Bibliothek", Vector3(6.4, Y0 + 10.0, -4.0), -PI / 2)
		add_door(Vector3(7.1, Y0 + 10.0, -4.0), "Zur Galerie", Vector3(9.6, Y0 + 10.0, -4.0), PI / 2)
	else:
		locked.append([Vector3(8.7, Y0 + 10.0, -4.0), "Bibliothek", "Nachts geschlossen. Madam Pince würde mich eigenhändig einbinden."])
	for e in locked:
		var d := add_door(e[0], e[1], Vector3.ZERO, 0.0, func(): return false)
		d.locked_msg = e[2]
	# Wasserspeier am Ostabsatz → Schulleiterbüro (während des Festessens ist Dumbledore nicht da)
	var hm_open := func(): return int(g.chapter) >= 2
	var dh := add_door(Vector3(37.3, Y0 + 5.0, -8.0), "Wasserspeier: „Lakritzschnecke!“", Vector3(45.3, Y0, -5.5), PI / 2, hm_open)
	dh.locked_msg = "Der Wasserspeier rührt sich nicht. Der Schulleiter ist beim Festessen – und ich kenne das neue Passwort noch nicht."
	add_door(Vector3(44.7, Y0, -5.5), "Zum Treppenhaus", Vector3(36.6, Y0 + 5.0, -8.0), -PI / 2)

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
	_build_workshop()
	door_mesh(Vector3(0, 0, -59.06), PI, 1.3, 2.3, "korridor")
	sign_text("Büro", Vector3(0, 2.6, -59.2), PI, 34)

# ---------------- Bibliothek (1. Stock, ab Kapitel 3) ----------------
# Regalreihen beiderseits eines Mittelgangs (z -5..-3), Lesetische vorn, hinten die Verbotene Abteilung hinter Gittern.
const LIB_B := 10.0
func build_library() -> void:
	has_library = true
	shell("bibliothek", M.wood_dark, M.stone, M.stone_dark)
	var B := LIB_B
	door_mesh(Vector3(7.54, B, -4.0), -PI / 2, 1.3, 2.3, "treppen")
	sign_text("Bibliothek", Vector3(8.0, B + 2.65, -4.0), PI / 2, 30)
	sign_text("Ruhe!", Vector3(7.5, B + 2.9, -2.6), -PI / 2, 26)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var books: Array = []   # [Mitte, Größe, Farbe]
	var shelf := func(x0: float, x1: float, z0: float, z1: float, h: float) -> void:
		solid(x0, x1, z0, z1, B, B + h, M.wood_dark)
		var along_x := (x1 - x0) > (z1 - z0)
		var L := (x1 - x0) if along_x else (z1 - z0)
		for lvl in 4:
			var y := B + 0.35 + lvl * 0.6
			var k := 0.0
			while k < L - 0.2:
				var w := rng.randf_range(0.05, 0.11)
				var bh := rng.randf_range(0.3, 0.45)
				var col := Color.from_hsv(rng.randf_range(0.0, 0.12) if rng.randf() < 0.6 else rng.randf(), rng.randf_range(0.35, 0.7), rng.randf_range(0.2, 0.55))
				for sd in [-1.0, 1.0]:
					var c: Vector3
					if along_x:
						c = Vector3(x0 + 0.1 + k, y + bh / 2.0, (z0 + z1) / 2.0 + sd * ((z1 - z0) / 2.0 + 0.01))
						books.append([c, Vector3(w, bh, 0.06), col])
					else:
						c = Vector3((x0 + x1) / 2.0 + sd * ((x1 - x0) / 2.0 + 0.01), y + bh / 2.0, z0 + 0.1 + k)
						books.append([c, Vector3(0.06, bh, w), col])
				k += w + 0.01
	# offene Abteilung: Reihen parallel zum Gang
	for z in [-0.8, 1.8]:
		shelf.call(-2.0, 4.0, z - 0.3, z + 0.3, 2.6)
	for z in [-7.2, -9.8]:
		shelf.call(-2.0, 4.0, z - 0.3, z + 0.3, 2.6)
	shelf.call(-2.0, 7.2, 3.5, 3.95, 3.2)
	shelf.call(-2.0, 7.2, -11.95, -11.5, 3.2)
	# Verbotene Abteilung hinter Gittern (x -8..-3)
	shelf.call(-7.95, -7.5, -11.5, 3.5, 3.2)
	shelf.call(-5.8, -5.2, -11.0, -6.2, 2.6)
	shelf.call(-5.8, -5.2, -1.8, 3.0, 2.6)
	for z0z1 in [[-12.0, -5.0], [-3.0, 4.0]]:
		solid(-3.1, -2.95, z0z1[0], z0z1[1], B, B + 2.8, null)
		var zz: float = z0z1[0] + 0.15
		while zz < z0z1[1]:
			cyl(Vector3(-3.02, B + 1.4, zz), 0.02, 2.8, M.iron, null, -1.0, 5)
			zz += 0.25
		deco(Vector3(-3.02, B + 2.8, (z0z1[0] + z0z1[1]) / 2.0), Vector3(0.08, 0.08, z0z1[1] - z0z1[0]), M.iron)
	# Absperrkordel am Durchgang
	for zp in [-4.95, -3.05]:
		cyl(Vector3(-3.0, B + 0.5, zp), 0.05, 1.0, M.brass)
	var rope := cyl(Vector3(-3.0, B + 0.9, -4.0), 0.025, 1.9, st.col_mat(Color(0.55, 0.08, 0.1), 0.9))
	rope.rotation.x = PI / 2
	solid(-3.08, -2.92, -5.0, -3.0, B, B + 0.8, null)     # Kordel: man muss drüberspringen
	sign_text("Verbotene Abteilung", Vector3(-2.9, B + 3.3, -4.0), PI / 2, 30)
	# Lesetische vorn
	for z in [-0.5, 2.0, -7.5, -10.0]:
		solid(4.9, 6.9, z - 0.5, z + 0.5, B, B + 0.78, M.wood)
		cyl(Vector3(5.9, B + 0.9, z), 0.04, 0.22, M.paper)
	# Bücher als MultiMesh (sonst hunderte Einzelteile)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = BoxMesh.new()
	mm.instance_count = books.size()
	for i in books.size():
		var b: Array = books[i]
		mm.set_instance_transform(i, Transform3D(Basis().scaled(b[1]), (b[0] as Vector3) + Vector3(0, Y0, 0)))
		mm.set_instance_color(i, b[2])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	var bm := StandardMaterial3D.new()
	bm.vertex_color_use_as_albedo = true
	bm.roughness = 0.8
	mmi.material_override = bm
	add_child(mmi)
	torch(Vector3(7.2, B + 2.4, 1.0), false, -1.0)
	torch(Vector3(7.2, B + 2.4, -9.0), false, -1.0)
	torch(Vector3(-2.6, B + 2.4, -11.6), false, 0.0)
	labels.append(["Verbotene Abteilung", Vector2(-5.5, -4.0), 13, -PI / 2, "bibliothek"])
	labels.append(["Lesetische", Vector2(5.9, -4.0), 12, -PI / 2, "bibliothek"])
	labels.append(["Zur Galerie", Vector2(6.4, -2.6), 11, 0.0, "bibliothek"])

# ---------------- Büro des Schulleiters ----------------
func _build_head_office() -> void:
	# Eingang im Treppenhaus: Tür am Ostabsatz mit Wasserspeier daneben
	door_mesh(Vector3(37.94, 5.0, -8.0), -PI / 2, 1.2, 2.4, "schulleiter")
	sign_text("Schulleiter", Vector3(37.8, 7.75, -8.0), -PI / 2, 26)
	var gz := Node3D.new()
	add_child(gz)
	gz.position = Vector3(37.35, Y0 + 5.0, -9.35)
	gz.rotation.y = -PI / 2
	deco(Vector3(0, 0.35, 0), Vector3(0.7, 0.7, 0.7), M.stone_dark, gz)
	deco(Vector3(0, 1.0, 0), Vector3(0.45, 0.65, 0.5), M.stone, gz)
	deco(Vector3(0, 1.45, 0.18), Vector3(0.32, 0.3, 0.38), M.stone, gz)
	for sd in [-1.0, 1.0]:
		var wing := deco(Vector3(sd * 0.32, 1.25, -0.08), Vector3(0.08, 0.6, 0.45), M.stone_dark, gz)
		wing.rotation.z = sd * 0.35
		var ear := deco(Vector3(sd * 0.1, 1.66, 0.12), Vector3(0.06, 0.16, 0.06), M.stone_dark, gz)
		ear.rotation.z = sd * 0.3
	var R: Rect2 = ROOMS.schulleiter.r
	var wall := st.tex_mat("brick", Color(0.7, 0.6, 0.55), 0.3)
	var rug := st.col_mat(Color(0.3, 0.07, 0.1), 0.95)
	var red := st.col_mat(Color(0.8, 0.2, 0.1), 0.6)
	var gold := st.col_mat(Color(0.92, 0.72, 0.3), 0.3, 0.85)
	var silver := st.col_mat(Color(0.8, 0.82, 0.86), 0.25, 0.9)
	var glow := st.col_mat(Color(0.75, 0.8, 0.9), 0.1, 0.0, Color(0.7, 0.8, 1.0), 1.4)
	shell("schulleiter", M.slab, wall, M.wood_dark)
	door_mesh(Vector3(R.position.x + 0.06, 0, -5.5), PI / 2, 1.3, 2.3, "treppen")
	# Teppich, erhöhtes Podest hinten mit Schreibtisch
	deco(Vector3(48.5, 0.01, -5.5), Vector3(5.0, 0.02, 4.2), rug)
	solid(50.6, R.end.x, R.position.y, R.end.y, 0.0, 0.3, M.wood)
	solid(51.4, 52.4, -7.2, -3.8, 0.3, 1.1, M.wood_dark)
	deco(Vector3(51.9, 1.13, -5.5), Vector3(1.25, 0.06, 3.7), M.wood)
	# goldener Lehnstuhl
	deco(Vector3(53.25, 0.55, -5.5), Vector3(0.6, 0.5, 0.75), gold)
	deco(Vector3(53.62, 1.45, -5.5), Vector3(0.12, 1.8, 0.85), gold)
	deco(Vector3(53.62, 2.42, -5.5), Vector3(0.14, 0.2, 0.5), red)
	# Sachen auf dem Tisch: Kerze, Bücherstapel, Zitronendrops-Schale, ein silbernes Gerät
	cyl(Vector3(51.9, 1.28, -6.8), 0.05, 0.26, M.paper)
	for i in 3:
		deco(Vector3(51.8, 1.2 + i * 0.07, -4.3), Vector3(0.32 - i * 0.03, 0.07, 0.42), st.col_mat(Color.from_hsv(fmod(i * 0.37, 1.0), 0.5, 0.5), 0.7))
	cyl(Vector3(51.6, 1.19, -5.0), 0.14, 0.06, silver, null, 0.09)
	for i in 4:
		var drop := st.cyl(Vector3(51.6 + 0.05 * cos(i * 1.6), Y0 + 1.24, -5.0 + 0.05 * sin(i * 1.6)), 0.03, 0.03, st.col_mat(Color(1.0, 0.9, 0.2), 0.3), "y", self, -1.0, 6)
		drop.rotation.x = 0.3 * i
	cyl(Vector3(51.9, 1.2, -6.1), 0.08, 0.1, silver)
	var orb := st.cyl(Vector3(51.9, Y0 + 1.38, -6.1), 0.1, 0.2, silver, "y", self, 0.02, 8)
	hm_orb = orb
	# Bücherregale an den Wänden
	for side in [R.position.y + 0.25, R.end.y - 0.25]:
		var inw := 1.0 if side < -5.5 else -1.0
		solid(46.0, 50.0, side - 0.25, side + 0.25, 0.0, 3.2, null)
		deco(Vector3(48.0, 1.6, side - inw * 0.21), Vector3(4.0, 3.2, 0.08), M.wood_dark)
		for x in [45.96, 50.04]:
			deco(Vector3(x, 1.6, side), Vector3(0.08, 3.2, 0.5), M.wood_dark)
		for j in 6:
			deco(Vector3(48.0, 0.1 + j * 0.62, side), Vector3(4.0, 0.05, 0.5), M.wood_dark)
		for j in 5:
			for b in 18:
				var bx := 46.15 + b * 0.21
				var bh := 0.36 + fmod(b * 0.37 + j, 0.2)
				deco(Vector3(bx, 0.125 + j * 0.62 + bh / 2.0, side + inw * 0.02), Vector3(0.17, bh, 0.34),
					st.col_mat(Color.from_hsv(fmod(b * 0.13 + j * 0.31, 1.0), 0.5, 0.55), 0.8))
	# Porträts früherer Schulleiter (schlafen alle)
	for i in 4:
		var pz := R.position.y + 1.5 + i * 2.7
		deco(Vector3(R.end.x - 0.05, 3.6, pz), Vector3(0.06, 1.1, 0.85), gold)
		deco(Vector3(R.end.x - 0.09, 3.6, pz), Vector3(0.04, 0.95, 0.7), st.col_mat(Color.from_hsv(0.08 + i * 0.15, 0.4, 0.3), 0.9))
	# Fawkes auf seiner Stange
	cyl(Vector3(46.2, 0.75, -9.4), 0.04, 1.5, gold)
	var bar := cyl(Vector3(46.2, 1.5, -9.4), 0.03, 0.6, gold)
	bar.rotation.x = PI / 2
	var fw := Node3D.new()
	add_child(fw)
	fw.position = Vector3(46.2, Y0 + 1.72, -9.4)
	fw.rotation.y = PI / 2
	var bird := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.13
	sm.height = 0.34
	bird.mesh = sm
	bird.material_override = red
	fw.add_child(bird)
	deco(Vector3(0, 0.2, 0.08), Vector3(0.12, 0.12, 0.14), red, fw)
	deco(Vector3(0, 0.19, 0.17), Vector3(0.04, 0.04, 0.07), gold, fw)
	var tail := deco(Vector3(0, -0.22, -0.16), Vector3(0.08, 0.04, 0.42), st.col_mat(Color(1.0, 0.6, 0.1), 0.5, 0.0, Color(1.0, 0.45, 0.1), 0.6), fw)
	tail.rotation.x = 0.8
	hm_bird = fw
	# Denkarium: Steinschale mit silbrigem Schimmer
	cyl(Vector3(47.0, 0.45, -1.4), 0.18, 0.9, M.stone)
	cyl(Vector3(47.0, 0.98, -1.4), 0.45, 0.18, M.stone, null, 0.3)
	cyl(Vector3(47.0, 1.06, -1.4), 0.38, 0.02, glow)
	# Sprechender Hut auf einem Regalbrett
	deco(Vector3(R.end.x - 0.3, 2.3, -1.4), Vector3(0.5, 0.05, 0.8), M.wood)
	cyl(Vector3(R.end.x - 0.3, 2.36, -1.4), 0.26, 0.06, st.col_mat(Color(0.35, 0.27, 0.18), 0.9))
	var hat := cyl(Vector3(R.end.x - 0.3, 2.62, -1.4), 0.02, 0.48, st.col_mat(Color(0.35, 0.27, 0.18), 0.9), null, 0.16, 8)
	hat.rotation.z = 0.25
	# Licht
	torch(Vector3(R.position.x + 0.25, 2.4, -2.0), true, 1.0)
	torch(Vector3(R.position.x + 0.25, 2.4, -9.0), false, 1.0)
	var ol := OmniLight3D.new()
	ol.position = Vector3(50.5, Y0 + 3.8, -5.5)
	ol.light_color = Color(1.0, 0.85, 0.65)
	ol.light_energy = 1.4
	ol.omni_range = 9.0
	add_child(ol)
	# Dumbledore sitzt hinter dem Schreibtisch
	var dd: Npc = g.make_npc("g_dumbledore", Vector3(53.1, Y0 + 0.3, -5.5), -PI / 2, "adult")
	dd.manual = true
	dd.rig.sit = 1.0
	dd.rig.seat_h = 0.5
	dd.rig.idle_type = "look"
	dd.look_target = g.filch
	dd.set_solid(false)
	headmaster = dd
	g.add_interact({ "pos": Vector3(51.0, Y0 + 0.3, -5.5), "r": 1.6, "label": "Mit Dumbledore reden", "extra": true,
		"on_done": _talk_headmaster, "cond": func(): return int(g.chapter) >= 2 })

func _talk_headmaster() -> void:
	var talks := [
		[["dumbledore", "Ah, Argus. Ein Zitronendrops? Nein? Sie verpassen etwas."], ["filch", "Ich verpasse nie etwas, Schulleiter. Deshalb bin ich hier."]],
		[["dumbledore", "Mrs. Norris sieht prächtig aus. Ich vermute, die Schüler sehen das anders."], ["filch", "Die Schüler sehen gar nichts. Die sehen nur zu, dass sie wegkommen."]],
		[["filch", "Ich beantrage erneut die Erlaubnis, Schüler an den Knöcheln von der Decke zu hängen."], ["dumbledore", "Und ich lehne erneut ab, Argus. Aber Ihre Hartnäckigkeit ist bewundernswert."]],
		[["dumbledore", "Gefällt Ihnen mein Umhang? Ich finde, er braucht noch ein wenig mehr Gold."], ["filch", "Noch MEHR? Wer soll das denn polieren?!"]],
		[["dumbledore", "Zitronenbonbons?"], ["filch", "Nein. Danke."], ["dumbledore", "Ne Geleebanane … lecker."]],
		[["filch", "Schulleiter, warum redet eigentlich der Hut da oben im Regal?"], ["dumbledore", "Das ist eine gute Frage – 10 Punkte für Gryffindor!"], ["filch", "Ich bin nicht in Gryffindor."]],
		[["dumbledore", "Fawkes mag Sie, wissen Sie. Er verbrennt nur in Gegenwart von Leuten, die er mag."], ["filch", "Er hat letzte Woche meinen Besen angezündet."], ["dumbledore", "Ja. Er mag Sie SEHR."]],
	]
	await g.say(talks[hm_talks % talks.size()])
	hm_talks += 1
	g.add_interact({ "pos": Vector3(51.0, Y0 + 0.3, -5.5), "r": 1.6, "label": "Mit Dumbledore reden", "extra": true,
		"on_done": _talk_headmaster, "cond": func(): return int(g.chapter) >= 2 })

# ---------------- Werkstatt im Büro: Kessel (brauen) und Werkbank (basteln) ----------------
# Bezahlt wird mit eingelagerten konfiszierten Sachen; was man herstellt, hilft dauerhaft.
const RECIPES := {
	"brauen": [
		["schleim", "Schleimlöser", 3, "Wischen geht 60 % schneller."],
		["tee", "Knochentee", 4, "Puste hält länger, Stürze tun nur halb so weh."],
	],
	"basteln": [
		["sohlen", "Filzsohlen", 3, "Beim Schleichen wird Filch langsamer entdeckt."],
		["guertel", "Werkzeuggürtel", 2, "Reparieren geht doppelt so schnell."],
		["spiegel", "Laternenspiegel", 2, "Die Laterne leuchtet viel weiter."],
	],
}

func _build_workshop() -> void:
	# Kessel auf drei Füßen mit grünem Gebräu, darunter Glut
	var brew := st.col_mat(Color(0.35, 0.75, 0.3), 0.1, 0.0, Color(0.3, 0.8, 0.25), 0.7)
	for k in 3:
		var a := k * TAU / 3.0
		var leg := cyl(Vector3(2.0 + 0.32 * cos(a), 0.2, -65.9 + 0.32 * sin(a)), 0.03, 0.42, M.iron)
		leg.rotation = Vector3(0.2 * sin(a), 0, -0.2 * cos(a))
	cyl(Vector3(2.0, 0.62, -65.9), 0.42, 0.5, M.iron, null, 0.3, 14)
	cyl(Vector3(2.0, 0.85, -65.9), 0.36, 0.03, brew, null, -1.0, 14)
	cyl(Vector3(2.0, 0.1, -65.9), 0.2, 0.08, st.col_mat(Color(0.9, 0.35, 0.1), 0.6, 0.0, Color(1.0, 0.35, 0.05), 2.0))
	var gl := OmniLight3D.new()
	gl.position = Vector3(2.0, Y0 + 1.0, -65.9)
	gl.light_color = Color(0.5, 1.0, 0.45)
	gl.light_energy = 0.6
	gl.omni_range = 2.5
	add_child(gl)
	solid(1.55, 2.45, -66.35, -65.45, 0.0, 0.85, null)
	# Werkbank mit Schraubstock und Werkzeug
	solid(-3.3, -1.8, -60.95, -60.15, 0.0, 0.85, null)
	deco(Vector3(-2.55, 0.83, -60.55), Vector3(1.5, 0.06, 0.8), M.wood)
	for x in [-3.2, -1.9]:
		deco(Vector3(x, 0.4, -60.55), Vector3(0.08, 0.8, 0.7), M.wood_dark)
	deco(Vector3(-3.0, 0.95, -60.4), Vector3(0.16, 0.18, 0.2), M.iron)
	deco(Vector3(-2.4, 0.875, -60.6), Vector3(0.35, 0.03, 0.05), M.iron)
	deco(Vector3(-2.15, 0.88, -60.45), Vector3(0.05, 0.04, 0.3), M.wood_dark)
	_offer_station("brauen", Vector3(2.0, Y0, -65.0), "Am Kessel brauen")
	_offer_station("basteln", Vector3(-2.55, Y0, -59.8), "An der Werkbank basteln")

func _offer_station(kind: String, at: Vector3, label: String) -> void:
	g.add_interact({ "pos": at, "r": 1.3, "label": label, "extra": true, "on_done": func(): await _use_station(kind, at, label) })

# Story-Rezept am Kessel (setzt das Kapitel): { "name", "needs": {id: n}, "names": {id: Anzeigename}, "brew": Callable }
var special_brew := {}

func _inventory_info() -> String:
	var parts: Array = []
	var names: Dictionary = special_brew.get("names", {})
	for id in g.items:
		parts.append("%s ×%d" % [names.get(id, id), int(g.items[id])])
	var inv := ", ".join(parts) if not parts.is_empty() else "nichts"
	return "[b]Dabei:[/b] %s\n[b]Sickel:[/b] %d   ·   [b]Im Regal:[/b] %d konfiszierte Sachen" % [inv, g.sickel, g.stored_conf()]

func _have(id: String) -> int:
	return g.ruf.has_count(id) if g.get("ruf") else int(g.items.get(id, 0))

func _special_missing() -> Array:
	var miss: Array = []
	var names: Dictionary = special_brew.get("names", {})
	for id in special_brew.needs:
		var have := _have(id)
		var need := int(special_brew.needs[id])
		if have < need:
			miss.append("%s (%d/%d)" % [names.get(id, id), have, need])
	return miss

func _use_station(kind: String, at: Vector3, label: String) -> void:
	var opts: Array = []
	var list: Array = RECIPES[kind]
	var sp := kind == "brauen" and not special_brew.is_empty()
	var info := ""
	if sp:
		var names: Dictionary = special_brew.get("names", {})
		var zut: Array = []
		for id in special_brew.needs:
			zut.append("%s %d/%d" % [names.get(id, id), mini(_have(id), int(special_brew.needs[id])), int(special_brew.needs[id])])
		opts.append("★ %s – %s" % [special_brew.name, ", ".join(zut)])
		info = _inventory_info()
	for r in list:
		opts.append("%s – %s (%s)" % [r[1], r[3], "schon hergestellt" if g.perks.has(r[0]) else "%d Sachen" % r[2]])
	opts.append("Lieber nicht")
	var title := "%s · im Regal: %d konfiszierte Sachen" % ["Kessel" if kind == "brauen" else "Werkbank", g.stored_conf()]
	if sp:
		title = "Kessel"
	var i: int = await g.choose(title, opts, info)
	if sp:
		if i == 0:
			var miss := _special_missing()
			if not miss.is_empty():
				g.ui.toast("Es fehlt noch: " + ", ".join(miss), 3.0)
			else:
				var cb: Callable = special_brew.brew
				special_brew = {}
				await cb.call()
			_offer_station(kind, at, label)
			return
		i -= 1
	if i >= 0 and i < list.size():
		var r: Array = list[i]
		if g.perks.has(r[0]):
			g.ui.toast("Hab ich schon. Doppelt hält nicht besser.", 2.0)
		elif g.stored_conf() < int(r[2]):
			g.ui.toast("Zu wenig im Regal. Erst mehr konfiszieren!", 2.2)
		else:
			g.spend_conf(int(r[2]))
			g.perks[r[0]] = true
			if r[0] == "sohlen":
				await g.say([["filch", "Scheiß Quietscheschuhe!"]])
			g.audio.play("clank" if kind == "basteln" else "whoosh", -6.0, 0.8)
			g.ui.toast("%s fertig! %s" % [r[1], r[3]], 3.0)
	_offer_station(kind, at, label)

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
	# Filchs Kettenkammer (Zelle links, hinterste am Südende): Wandbrett mit blank polierten Ketten und Fesseln
	sign_text("Kettenkammer – Privat!", Vector3(-22.9, 3.0, -9.25), PI / 2, 26)
	deco(Vector3(-25.9, 2.9, -9.25), Vector3(0.12, 0.25, 4.2), M.wood_dark)
	for k in 7:
		_chain(Vector3(-25.78, 2.85, -10.9 + k * 0.55), 1.0, 5 + (k % 3) * 2, M.brass)
	# Truhe mit Daumenschrauben, Eimer mit Öl
	deco(Vector3(-25.3, 0.3, -7.4), Vector3(0.8, 0.6, 1.0), M.wood_dark)
	deco(Vector3(-25.3, 0.62, -7.4), Vector3(0.84, 0.06, 1.04), M.iron)
	cyl(Vector3(-24.4, 0.22, -10.9), 0.2, 0.44, M.iron, null, 0.17)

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
# Zentrale des Schlosses: unten der Korridor-Ausgang und eine Treppe hinab zum Kerker, eine feste Treppe zum
# Absatz im Osten (y 5), von dort bewegliche Treppen über eine schwebende Insel (y 7.5) zur Westgalerie (1. Stock,
# y 10, Mädchenklo + Bibliothek) und weiter zur Nordgalerie (3. Stock, y 15). Die Treppen schwenken regelmäßig um –
# nur in Stellung 0 führen sie wohin, sonst ist das Ende mit einer Kette gesperrt.
const PIT := Rect2(8.0, -10.0, 7.0, 7.0)     # Senke zur Kerkertür (x 8..15, z -10..-3), 2.6 tief
const PIT_D := 2.6
func _build_stairs() -> void:
	var R: Rect2 = ROOMS.treppen.r
	var H: float = ROOMS.treppen.h
	var x0 := R.position.x; var x1 := R.end.x; var z0 := R.position.y; var z1 := R.end.y
	# Hülle mit Aussparung für die Senke
	solid(x0 - 0.4, PIT.position.x, z0 - 0.4, z1 + 0.4, -0.5, 0.0, M.slab)
	solid(PIT.end.x, x1 + 0.4, z0 - 0.4, z1 + 0.4, -0.5, 0.0, M.slab)
	solid(PIT.position.x, PIT.end.x, PIT.end.y, z1 + 0.4, -0.5, 0.0, M.slab)
	solid(x0 - 0.4, x0, z0, z1, -PIT_D, H, M.stone)
	solid(x1, x1 + 0.4, z0, z1, 0.0, H, M.stone)
	solid(x0 - 0.4, x1 + 0.4, z0 - 0.4, z0, -PIT_D, H, M.stone)
	solid(x0 - 0.4, x1 + 0.4, z1, z1 + 0.4, 0.0, H, M.stone)
	solid(x0 - 0.4, x1 + 0.4, z0 - 0.4, z1 + 0.4, H, H + 0.4, M.stone_dark)
	# Senke: Boden, Seitenwand, Stufen hinab (von z -3 nach z -7)
	solid(PIT.position.x, PIT.end.x, PIT.position.y - 0.4, PIT.end.y, -PIT_D - 0.5, -PIT_D, M.slab_dark)
	solid(PIT.end.x, PIT.end.x + 0.4, PIT.position.y, PIT.end.y, -PIT_D, -0.5, M.stone_dark)
	for k in 8:
		var top := -PIT_D * (k + 1) / 9.0
		solid(PIT.position.x, PIT.end.x, -3.5 - 0.5 * k, -3.0 - 0.5 * k, -PIT_D, top, M.stone)
	_rail_x(PIT.end.x - 0.05, PIT.position.y, PIT.end.y, 0.0)
	treppen_kerker_door = door_mesh(Vector3(11.5, -PIT_D, -9.94), 0.0, 1.8, 2.6, "kerker")
	sign_text("Kerker", Vector3(11.5, -PIT_D + 4.1, -9.85), 0.0, 30)
	# feste Treppe an der Südwand: vom Boden (x 19) hinauf zum Ostabsatz (x 33, y 5)
	for k in 14:
		solid(19.0 + k, 20.0 + k, -10.0, -7.5, 0.0, 5.0 * (k + 1) / 14.0, M.stone)
	# Galerien, Balkon und Inseln
	solid(33.0, 38.0, -10.0, 24.0, 4.6, 5.0, M.stone)            # Ostabsatz (y 5)
	solid(33.0, 38.0, 11.5, 19.5, 9.6, 10.0, M.stone)            # Ostbalkon (y 10) über dem Ostabsatz
	for k in 14:                                                  # feste Treppe an der Ostwand: Ostabsatz → Ostbalkon
		solid(35.5, 38.0, -2.5 + k, -1.5 + k, 5.0, 5.0 + 5.0 * (k + 1) / 14.0, M.stone)
	solid(8.0, 13.5, -10.0, 24.0, 9.6, 10.0, M.stone)            # Westgalerie, 1. Stock (y 10)
	solid(8.0, 38.0, 19.5, 24.0, 14.6, 15.0, M.stone)            # Nordgalerie, 3. Stock (y 15)
	for iz in [4.0, 13.0]:                                        # zwei schwebende Inseln (y 7.5) auf Säulen
		solid(22.0, 26.0, iz - 2.0, iz + 2.0, 7.1, 7.5, M.stone)
		solid(23.4, 24.6, iz - 0.6, iz + 0.6, 0.0, 7.1, null)
		cyl(Vector3(24.0, 3.55, iz), 0.75, 7.1, M.stone, null, 0.95, 16)
	for z in [-6.0, 2.0, 18.0]:
		deco(Vector3(33.3, 4.2, z), Vector3(0.6, 0.8, 0.5), M.stone_dark)    # Konsolen unter den Galerien
	for z in [-6.0, 2.0, 18.0]:
		deco(Vector3(13.2, 9.2, z), Vector3(0.6, 0.8, 0.5), M.stone_dark)
	# Geländer (mit Kollision) an den offenen Kanten, Lücken für die Treppen
	_rail_x(33.0, -7.5, 7.0, 5.0); _rail_x(33.0, 10.0, 11.5, 5.0); _rail_x(33.0, 19.5, 24.0, 5.0)
	_rail_x(33.0, 11.5, 12.0, 10.0); _rail_x(33.0, 14.5, 19.5, 10.0); _rail_z(11.5, 33.0, 35.5, 10.0)
	_rail_x(35.5, -2.5, 11.5, 5.0)
	for iz in [4.0, 13.0]:
		_rail_z(iz - 2.0, 22.0, 26.0, 7.5); _rail_z(iz + 2.0, 22.0, 26.0, 7.5)
		_rail_x(26.0, iz - 2.0, iz - 1.1, 7.5); _rail_x(26.0, iz + 1.1, iz + 2.0, 7.5)
		_rail_x(22.0, iz - 2.0, iz - 1.1, 7.5); _rail_x(22.0, iz + 1.1, iz + 2.0, 7.5)
	_rail_x(13.5, -10.0, 7.0, 10.0); _rail_x(13.5, 10.0, 12.0, 10.0); _rail_x(13.5, 14.5, 19.5, 10.0)
	_rail_z(19.5, 13.5, 21.6, 15.0); _rail_z(19.5, 24.9, 38.0, 15.0); _rail_x(13.5, 19.5, 24.0, 15.0)
	# Türen: Korridor (unten West), Besenkammer (Ostabsatz), Pokalzimmer (Ostbalkon), Mädchenklo + Bibliothek (Westgalerie),
	# Verbotener Korridor + Astronomieturm (Nordgalerie)
	door_mesh(Vector3(8.06, 0, 15.0), PI / 2, 1.3, 2.3, "korridor")
	sign_text("Korridor", Vector3(8.2, 2.6, 15.0), PI / 2, 30)
	door_mesh(Vector3(37.94, 5.0, 16.0), -PI / 2, 0.9, 1.9, "besen")
	sign_text("Besenkammer", Vector3(37.8, 7.2, 16.0), -PI / 2, 26)
	door_mesh(Vector3(37.94, 10.0, 16.5), -PI / 2, 1.3, 2.3, "pokal")
	sign_text("Pokalzimmer", Vector3(37.8, 12.6, 16.5), -PI / 2, 26)
	door_mesh(Vector3(8.06, 10.0, 6.0), PI / 2, 1.3, 2.3, "klo")
	sign_text("1. Stock · Mädchentoilette", Vector3(8.2, 12.6, 6.0), PI / 2, 28)
	door_mesh(Vector3(8.06, 10.0, -4.0), PI / 2, 1.6, 2.6, "bibliothek")
	sign_text("Bibliothek", Vector3(8.2, 12.9, -4.0), PI / 2, 30)
	door_mesh(Vector3(28.0, 15.0, 23.94), PI, 1.6, 2.6, "verboten")
	sign_text("3. Stock – Betreten verboten!", Vector3(28.0, 18.6, 23.85), PI, 28)
	door_mesh(Vector3(34.0, 15.0, 23.94), PI, 1.3, 2.3, "astro")
	sign_text("Astronomieturm", Vector3(34.0, 17.6, 23.85), PI, 28)
	# Porträts, Fackeln
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 14:
		var z := -8.0 + i * 2.4
		var wx := 8.05 if i % 2 == 0 else 37.95
		var y := 2.8 + rng.randf_range(0.0, 13.0)
		if absf(z - 6.0) < 1.6 or absf(z + 4.0) < 1.6 or absf(z - 15.0) < 1.6 or absf(z - 16.0) < 1.6 or (wx > 30.0 and z > -3.0 and z < 12.0):
			continue
		var sgn := 1.0 if wx < 20.0 else -1.0
		deco(Vector3(wx, y, z), Vector3(0.06, 1.3, 1.0), M.brass)
		deco(Vector3(wx + 0.04 * sgn, y, z), Vector3(0.04, 1.1, 0.8), st.col_mat(Color.from_hsv(rng.randf(), 0.4, 0.4), 0.7))
	for p in [Vector3(8.25, 2.5, 10.0), Vector3(37.75, 2.5, -6.0), Vector3(37.75, 7.5, -6.0), Vector3(8.25, 12.5, 1.0), Vector3(8.25, 12.5, 14.0),
			Vector3(20.0, 17.5, 23.75), Vector3(30.0, 17.5, 23.75), Vector3(14.0, 1.5, -9.75), Vector3(25.0, 4.0, -9.75)]:
		torch(p, false, 1.0 if p.x > 30.0 else (-1.0 if p.x < 9.0 else 0.0))
	# bewegliche Treppen
	# bewegliche Treppen – jede liegt in JEDER Stellung an einem Absatz an (wie im Film):
	# R1 Ostabsatz ↔ Süd-/Nordinsel, R2 Westgalerie ↔ Süd-/Nordinsel, R3 Nordgalerie ↔ Westgalerie/Ostbalkon
	_make_ramp(Vector3(33.3, 5.0, 8.5), 2.5, [Vector2(25.7, 4.0), Vector2(25.7, 13.0)], 7.0, 0.0, 2.8)
	_make_ramp(Vector3(13.2, 10.0, 8.5), -2.5, [Vector2(22.3, 4.0), Vector2(22.3, 13.0)], 9.0, 3.0, 2.8)
	_make_ramp(Vector3(23.25, 15.0, 19.8), -5.0, [Vector2(13.1, 13.2), Vector2(33.4, 13.2)], 11.0, 6.0, 4.0)

func _rail_x(x: float, za: float, zb: float, y: float) -> void:
	if zb - za < 0.05:
		return
	castle.add_box_collider({ "minX": x - 0.06, "maxX": x + 0.06, "minZ": za, "maxZ": zb, "top": Y0 + y + 1.1, "bottom": Y0 + y }, true, 5)
	deco(Vector3(x, y + 1.0, (za + zb) / 2.0), Vector3(0.1, 0.08, zb - za), M.wood_dark)
	var z := za + 0.05
	while z < zb:
		deco(Vector3(x, y + 0.5, z), Vector3(0.06, 1.0, 0.06), M.wood_dark)
		z += 1.2

func _rail_z(z: float, xa: float, xb: float, y: float) -> void:
	if xb - xa < 0.05:
		return
	castle.add_box_collider({ "minX": xa, "maxX": xb, "minZ": z - 0.06, "maxZ": z + 0.06, "top": Y0 + y + 1.1, "bottom": Y0 + y }, true, 5)
	deco(Vector3((xa + xb) / 2.0, y + 1.0, z), Vector3(xb - xa, 0.08, 0.1), M.wood_dark)
	var x := xa + 0.05
	while x < xb:
		deco(Vector3(x, y + 0.5, z), Vector3(0.06, 1.0, 0.06), M.wood_dark)
		x += 1.2

# Bewegliche Treppe: Drehpunkt an einem Absatz; sie verläuft in lokaler -x-Richtung und steigt/fällt um `rise`.
# Jede Stellung (tips: Zielpunkte xz) liegt an einem Absatz an; nur während des Schwenkens sperrt eine Kette das Ende.
# Wer darauf steht, fährt mit.
func _make_ramp(pivot: Vector3, rise: float, tips: Array, period: float, t0: float, swing: float) -> Dictionary:
	var p2 := Vector2(pivot.x, pivot.z)
	var L: float = p2.distance_to(tips[0])
	var yaws: Array = []
	for tp in tips:
		var d: Vector2 = (tp - p2).normalized()
		var yw := atan2(d.y, -d.x)        # lokal -x -> (-cos y, sin y)
		if not yaws.is_empty():
			yw = yaws[-1] + wrapf(yw - yaws[-1], -PI, PI)
		yaws.append(yw)
	var body := AnimatableBody3D.new()
	body.collision_layer = 5
	body.sync_to_physics = false
	add_child(body)
	body.position = pivot + Vector3(0, Y0, 0)
	var ang := atan2(rise, L)
	var len3 := sqrt(L * L + rise * rise)
	var ar := absf(rise)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(len3 + 0.3, 0.3, 1.6)
	cs.shape = sh
	cs.position = Vector3(-L / 2.0, rise / 2.0 - 0.15, 0)
	cs.rotation.z = -ang
	body.add_child(cs)
	# bewegliche Treppe: Textur am Körper festmachen (Welt-Triplanar würde beim Drehen über die Stufen „schwimmen“)
	if not M.has("stone_ramp"):
		for key in ["stone", "stone_dark", "wood_dark"]:
			var lm: BaseMaterial3D = (M[key] as BaseMaterial3D).duplicate()
			lm.uv1_world_triplanar = false
			M[key + "_ramp"] = lm
	var n := int(L / 0.55)
	for k in n:
		var f := (k + 0.5) / n
		deco(Vector3(-L * f, rise * f - 0.12, 0), Vector3(L / n + 0.03, 0.26 + ar / n, 1.6), M.stone_ramp, body)
	deco(Vector3(-L / 2.0, rise / 2.0 - 0.45, 0), Vector3(len3, 0.25, 1.4), M.stone_dark_ramp, body).rotation.z = -ang
	for sd in [-0.85, 0.85]:
		# Geländer an beiden Enden 0.7 m kürzer: schräger Einstieg bleibt nicht am Pfosten hängen
		var rail := deco(Vector3(-L / 2.0, rise / 2.0 + 0.85, sd), Vector3(len3 - 1.4, 0.08, 0.06), M.wood_dark_ramp, body)
		rail.rotation.z = -ang
		var rc := CollisionShape3D.new()
		var rs := BoxShape3D.new()
		rs.size = Vector3(len3 - 1.4, 1.2, 0.08)
		rc.shape = rs
		rc.position = Vector3(-L / 2.0, rise / 2.0 + 0.5, sd)
		rc.rotation.z = -ang
		body.add_child(rc)
		var k2 := 0.7 / L
		while k2 <= 1.0 - 0.7 / L + 0.001:
			deco(Vector3(-L * k2, rise * k2 + 0.4, sd), Vector3(0.05, 0.8, 0.05), M.wood_dark_ramp, body)
			k2 += (1.0 - 1.4 / L) / (10.0 if L > 10.0 else 5.0)
	# Sperrkette am Ende (nur während des Schwenkens)
	var gate := CollisionShape3D.new()
	var gs := BoxShape3D.new()
	gs.size = Vector3(0.12, 1.4, 1.7)
	gate.shape = gs
	gate.position = Vector3(-L + 0.25, rise + 0.7, 0)
	body.add_child(gate)
	var gv := Node3D.new()
	body.add_child(gv)
	gv.position = Vector3(-L + 0.25, rise, 0)
	for k in 9:
		var l := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.025; tm.outer_radius = 0.045; tm.rings = 8; tm.ring_segments = 6
		l.mesh = tm
		l.material_override = M.iron
		gv.add_child(l)
		l.position = Vector3(0, 0.85 - 0.12 * sin(PI * k / 8.0), -0.8 + k * 0.2)
		l.rotation = Vector3(0, 0, PI / 2) if k % 2 == 0 else Vector3(PI / 2, 0, PI / 2)
	var r := { "body": body, "yaws": yaws, "i": 0, "t": t0, "period": period, "turning": false, "gate": gate, "gate_vis": gv,
		"L": L, "rise": rise, "swing": swing }
	ramps.append(r)
	_set_ramp(r, 0, true)
	return r

# Punkt auf der Treppenoberfläche (f = 0 Drehpunkt … 1 Ende), lokal zum Treppenkörper
func ramp_local(r: Dictionary, f: float) -> Vector3:
	return Vector3(-r.L * f, r.rise * f + absf(r.rise) / (2.0 * int(r.L / 0.55)) + 0.02, 0)

func _set_ramp(r: Dictionary, i: int, instant := false) -> void:
	r.i = i
	var y: float = r.yaws[i]
	if instant:
		r.body.rotation.y = y
		r.gate.disabled = true
		r.gate_vis.visible = false
		return
	r.turning = true
	r.gate.disabled = false
	r.gate_vis.visible = true
	if g and g.filch:
		# Steinmahlen, nur hörbar in der Nähe (früher überall als „Ding“)
		var dd: float = g.filch.global_position.distance_to(r.body.global_position)
		if dd < 30.0:
			g.audio.play("whoosh", -14.0 - dd * 0.5, 0.35)
	var tw := create_tween()
	tw.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(r.body, "rotation:y", y, r.swing).set_trans(Tween.TRANS_SINE)
	tw.finished.connect(func():
		r.turning = false
		r.gate.disabled = true
		r.gate_vis.visible = false)

func _on_ramp(r: Dictionary) -> bool:
	if g == null or g.active == null:
		return false
	for a in [g.filch, g.cat]:
		var lp: Vector3 = (r.body as Node3D).to_local(a.global_position)
		if lp.x < 0.5 and lp.x > -r.L - 0.5 and absf(lp.z) < 1.3 and lp.y > minf(0.0, r.rise) - 0.8 and lp.y < maxf(0.0, r.rise) + 2.5:
			return true
	return false

# ---------------- 1. Stock: Gang + Mädchentoilette ----------------
var sinks: Array = []
var stock1_exit: Node3D        # Tür 1. Stock -> Treppenhaus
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
	stock1_exit = door_mesh(Vector3(8.06, 0, -18.0), PI / 2, 1.3, 2.3, "treppen")
	sign_text("Treppenhaus", Vector3(8.2, 2.6, -18.0), PI / 2, 30)

# Toilettentür: eingeschlagen (liegt am Boden) bzw. wieder eingehängt (steht offen). k: 0 = kaputt, 1 = heil
# Türblatt an der Angel aufschwenken (k 0 = zu, 1 = offen, in den Raum hinein)
func swing_door(door: Node3D, k: float, w := 1.3) -> void:
	var hinge: Node3D = door.get_meta("hinge") if door.has_meta("hinge") else null
	if hinge == null:
		var leaf: Node3D = door.get_meta("leaf")
		hinge = Node3D.new()
		door.add_child(hinge)
		hinge.position = leaf.position + Vector3(-w / 2.0, 0, 0)
		leaf.reparent(hinge, true)
		door.set_meta("hinge", hinge)
	hinge.rotation.y = -1.45 * k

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
	if p.y < -200.0:
		return "gelaende"
	for k in ROOMS:
		if (ROOMS[k].r as Rect2).grow(0.5).has_point(Vector2(p.x, p.z)):
			return k
	return ""

# Tür im Abschnitt `from`, durch die es Richtung Abschnitt `to` geht (Breitensuche über die Türen)
func door_toward(from: String, to: String):
	var first := {}   # zone -> erste Tür ab `from`
	var queue: Array = [from]
	var seen := { from: true }
	while not queue.is_empty():
		var z: String = queue.pop_front()
		for d in doors:
			if zone_of(d.at) != z:
				continue
			var nz := zone_of(d.to)
			if seen.has(nz):
				continue
			seen[nz] = true
			first[nz] = d if z == from else first[z]
			if nz == to:
				return first[nz]
			queue.append(nz)
	return null

func zone_title(z: String) -> String:
	if z == "gelaende":
		return "Ländereien"
	return "Schloss" if z == "" else String(ROOMS[z].title)

func _update_zone() -> void:
	var z := zone_of(g.filch.global_position)
	if z == zone:
		return
	zone = z
	g.map_view.set_info(castle.map_info() if z == "" else map_info(z))
	g.audio.set_outdoors(z == "gelaende" or (z == "" and g.filch.global_position.z > -21.5))

func map_info(room: String) -> Dictionary:
	if room == "gelaende":
		return g.grounds.map_info() if g.grounds else {}
	var R: Rect2 = ROOMS[room].r
	var base: float = ROOMS[room].get("y", 0.0)
	var shapes: Array = []
	for c in castle.colliders:
		if c.top < Y0 + base - PIT_D - 0.1 or c.bottom > Y0 + base + float(ROOMS[room].h) - 0.5:
			continue
		var r := Rect2(c.minX, c.minZ, c.maxX - c.minX, c.maxZ - c.minZ)
		if not r.intersects(R.grow(0.6)) or r.size.x > R.size.x + 0.5 and r.size.y > R.size.y + 0.5:
			continue
		var low: bool = c.top - c.bottom < 1.5
		shapes.append({ "t": "rect", "r": r, "fill": 0.0 if low else 1.0, "w": 1.0 if low else 1.6 })
	for l in labels:
		if l[4] == room:
			shapes.append({ "t": "label", "text": l[0], "p": l[1], "size": l[2], "rot": l[3] })
	return { "title": ROOMS[room].title, "bounds": R.grow(2.0), "shapes": shapes, "ylo": Y0 + base - 5.0, "yhi": Y0 + base + float(ROOMS[room].h) + 2.0 }

func _ready() -> void:
	labels = [
		["Schreibtisch", Vector2(-0.7, -64.9), 14, 0.0, "buero"], ["Akten", Vector2(-3.0, -63.8), 13, -PI / 2, "buero"],
		["Konfisziert", Vector2(3.0, -63.5), 13, -PI / 2, "buero"],
		["Kettenkammer", Vector2(-24.5, -9.25), 13, 0.0, "kerker"], ["Zum Treppenhaus", Vector2(-21, -12.6), 14, 0.0, "kerker"],
		["Treppe nach oben", Vector2(-21, 22.6), 14, 0.0, "kerker"],
		["Bewegliche Treppen", Vector2(24, 9.0), 14, 0.0, "treppen"], ["1. Stock (Westgalerie)", Vector2(10.8, 8.0), 12, -PI / 2, "treppen"],
		["Ostabsatz", Vector2(35.5, 0.0), 12, PI / 2, "treppen"], ["3. Stock (Nordgalerie)", Vector2(26, 21.8), 12, 0.0, "treppen"],
		["Zum Kerker", Vector2(11.5, -6.5), 13, 0.0, "treppen"], ["Korridor", Vector2(10.5, 15), 12, 0.0, "treppen"],
		["Mädchentoilette", Vector2(23, -15.0), 14, 0.0, "stock1"], ["Gang", Vector2(12, -18), 14, 0.0, "stock1"],
	]

func _process(dt: float) -> void:
	if g == null:
		return
	_update_zone()
	if zone == "schulleiter" and hm_orb:
		hm_orb.rotation.y += dt * 1.3
		hm_bird.position.y = Y0 + 1.72 + 0.015 * sin(g.t * 2.0)
		hm_bird.rotation.y = PI / 2 + 0.3 * sin(g.t * 0.37)
	# bewegliche Treppen schwenken regelmäßig zwischen ihren Absätzen hin und her (auch mit Filch darauf)
	if ramps_frozen:
		return
	for r in ramps:
		r.t += dt
		if r.t > r.period and not r.turning:
			r.t = 0.0
			_set_ramp(r, (r.i + 1) % r.yaws.size())
