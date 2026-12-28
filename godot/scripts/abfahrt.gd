# Die Abfahrt vom Schlosstor nach Hogsmeade (Bonusspiel „Seifenkistenrennen“): 1366 m Weg, 95 m Gefälle, Brücke, vier Kuppen, Dorfstraße.
# Mittellinie, Höhenprofil, Kurvenneigung und Geländehöhen rechnet tools/make_abfahrt.py vor. Gefahren wird ohne Physik-Körper:
# boden(x, z) liefert die Höhe, nahe() den Streckenmeter. d = Abstand von der Mitte, + ist links in Fahrtrichtung.
class_name Abfahrt
extends Station

const KIESEL := Color(0.40, 0.34, 0.25)

var N := 0
var X := PackedFloat32Array()
var Y := PackedFloat32Array()
var Z := PackedFloat32Array()
var B := PackedFloat32Array()
var W := PackedFloat32Array()
var TX := PackedFloat32Array()      # Fahrtrichtung
var TZ := PackedFloat32Array()
var K := PackedFloat32Array()       # Krümmung (+ = Linkskurve)
var start := 0
var ziel := 0
var bruecke := 0
var schanzen: Array = []
var wasser := 0.0
var _h := PackedFloat32Array()
var _x0 := 0.0
var _z0 := 0.0
var _d := 3.0
var _nx := 0
var _nz := 0
var baeume := {}                    # Streckenmeter / 10 → [Vector3(x, z, Radius)]
var kisten: Array = []              # { s, d, n, weg }
var wassermat: ShaderMaterial
var _rng := RandomNumberGenerator.new()

func build(parent: Node3D) -> void:
	root = Node3D.new()
	root.name = "Abfahrt"
	parent.add_child(root)
	make_mats()
	_laden()
	_gelaende()
	_strasse()
	_wasser()
	_bruecke()
	_schloss()
	_dorf()
	_deko()
	_pflanzen()
	_kisten()
	spots.start = ort(start - 6, 0.0) + Vector3.UP * 0.05

# ---------------- Strecke ----------------
func _laden() -> void:
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/karten/abfahrt.json"))
	X = PackedFloat32Array(j.x); Y = PackedFloat32Array(j.y); Z = PackedFloat32Array(j.z); B = PackedFloat32Array(j.b); W = PackedFloat32Array(j.w)
	N = X.size()
	start = int(j.start); ziel = int(j.ziel); bruecke = int(j.bruecke); wasser = float(j.wasser)
	for q in j.schanzen:
		schanzen.append(int(q))
	_x0 = float(j.x0); _z0 = float(j.z0); _d = float(j.d); _nx = int(j.nx); _nz = int(j.nz)
	var roh := Marshalls.base64_to_raw(j.h)
	var tief := float(j.tief)
	var sp := float(j.spanne) / 65535.0
	_h.resize(_nx * _nz)
	for i in _nx * _nz:
		_h[i] = tief + roh.decode_u16(i * 2) * sp
	TX.resize(N); TZ.resize(N); K.resize(N)
	for i in N:
		var a := maxi(i - 1, 0)
		var b := mini(i + 1, N - 1)
		var v := Vector2(X[b] - X[a], Z[b] - Z[a]).normalized()
		TX[i] = v.x
		TZ[i] = v.y
	for i in N:
		var a := maxi(i - 4, 0)
		var b := mini(i + 4, N - 1)
		K[i] = wrapf(atan2(TX[b], TZ[b]) - atan2(TX[a], TZ[a]), -PI, PI) / float(b - a)

# Ort auf Streckenmeter s mit Seitenabstand d (Höhe = Straße oder Gelände)
func ort(s: float, d: float) -> Vector3:
	var i := clampi(int(s), 0, N - 2)
	var f := clampf(s - i, 0.0, 1.0)
	var x := lerpf(X[i], X[i + 1], f) + TZ[i] * d
	var z := lerpf(Z[i], Z[i + 1], f) - TX[i] * d
	return Vector3(x, boden(x, z, s), z)

func richtung(s: float) -> float:              # Blickwinkel (sin, cos) in Fahrtrichtung
	var i := clampi(int(s), 0, N - 1)
	return atan2(TX[i], TZ[i])

# [Streckenmeter, Seitenabstand] des nächsten Punkts; hint = letzter bekannter Streckenmeter (−1: überall suchen)
func nahe(x: float, z: float, hint := -1.0) -> Vector2:
	var a := 0
	var b := N - 1
	var sw := 6
	if hint >= 0.0:
		a = maxi(int(hint) - 30, 0)
		b = mini(int(hint) + 30, N - 1)
		sw = 4
	var best := INF
	var bi := a
	for i in range(a, b + 1, sw):
		var q := (X[i] - x) * (X[i] - x) + (Z[i] - z) * (Z[i] - z)
		if q < best:
			best = q
			bi = i
	for i in range(maxi(bi - sw, 0), mini(bi + sw, N - 1) + 1):
		var q := (X[i] - x) * (X[i] - x) + (Z[i] - z) * (Z[i] - z)
		if q < best:
			best = q
			bi = i
	var dx := x - X[bi]
	var dz := z - Z[bi]
	return Vector2(clampf(bi + dx * TX[bi] + dz * TZ[bi], 0.0, N - 1.0), dx * TZ[bi] - dz * TX[bi])

func gitter(x: float, z: float) -> float:
	var u := clampf((x - _x0) / _d, 0.0, _nx - 1.001)
	var v := clampf((z - _z0) / _d, 0.0, _nz - 1.001)
	var i := int(u)
	var j := int(v)
	u -= i
	v -= j
	var k := j * _nx + i
	return lerpf(lerpf(_h[k], _h[k + 1], u), lerpf(_h[k + _nx], _h[k + _nx + 1], u), v)

func strasse(s: float, d: float) -> float:
	var i := clampi(int(s), 0, N - 2)
	var f := clampf(s - i, 0.0, 1.0)
	return lerpf(Y[i], Y[i + 1], f) + lerpf(B[i], B[i + 1], f) * clampf(d, -W[i], W[i])

func boden(x: float, z: float, hint := -1.0) -> float:
	var q := nahe(x, z, hint)
	return boden_sd(x, z, q)

func boden_sd(x: float, z: float, q: Vector2) -> float:
	var w := W[clampi(int(q.x), 0, N - 1)]
	var t := smoothstep(w + 0.3, w + 2.6, absf(q.y))
	if absf(q.x - bruecke) < 17.0:
		t = 0.0 if absf(q.y) < w + 0.8 else 1.0
	if t <= 0.0:
		return strasse(q.x, q.y)
	return lerpf(strasse(q.x, q.y), gitter(x, z), t)

func ground_at(x: float, z: float, _y: float) -> float:
	return boden(x, z)

func map_info() -> Dictionary:
	return {}

# ---------------- Gelände ----------------
func _gelaende() -> void:
	# Erdrand neben dem Weg
	var erde := PackedFloat32Array()
	erde.resize(_nx * _nz)
	for s in range(0, N, 2):
		var ci := int((X[s] - _x0) / _d)
		var cj := int((Z[s] - _z0) / _d)
		for j in range(maxi(cj - 3, 0), mini(cj + 4, _nz - 1) + 1):
			for i in range(maxi(ci - 3, 0), mini(ci + 4, _nx - 1) + 1):
				var e := Vector2(_x0 + i * _d - X[s], _z0 + j * _d - Z[s]).length()
				erde[j * _nx + i] = maxf(erde[j * _nx + i], 1.0 - smoothstep(W[s] + 0.2, W[s] + 3.4, e))
	var mat: Material = HdMat.terrain(Color(0.20, 0.27, 0.10), Color(0.33, 0.32, 0.14), Color(0.30, 0.28, 0.27), Color(0.30, 0.24, 0.16))
	var C := 20
	for cj in range(0, _nz - 1, C):
		for ci in range(0, _nx - 1, C):
			var nx := mini(C, _nx - 1 - ci)
			var nz := mini(C, _nz - 1 - cj)
			var pos := PackedVector3Array(); var nor := PackedVector3Array(); var col := PackedColorArray(); var idx := PackedInt32Array()
			for j in nz + 1:
				for i in nx + 1:
					var gi := ci + i
					var gj := cj + j
					var k := gj * _nx + gi
					pos.append(Vector3(_x0 + gi * _d, _h[k], _z0 + gj * _d))
					nor.append(Vector3(_h[gj * _nx + maxi(gi - 1, 0)] - _h[gj * _nx + mini(gi + 1, _nx - 1)], 2.0 * _d, _h[maxi(gj - 1, 0) * _nx + gi] - _h[mini(gj + 1, _nz - 1) * _nx + gi]).normalized())
					col.append(Color(0, erde[k], 0))
			for j in nz:
				for i in nx:
					var k := j * (nx + 1) + i
					idx.append_array([k, k + 1, k + nx + 1, k + 1, k + nx + 2, k + nx + 1])
			_netz(pos, nor, col, PackedVector2Array(), idx, mat)

func _netz(pos: PackedVector3Array, nor: PackedVector3Array, col: PackedColorArray, uv: PackedVector2Array, idx: PackedInt32Array, mat: Material, eltern: Node3D = null) -> MeshInstance3D:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos
	arr[Mesh.ARRAY_NORMAL] = nor
	if not col.is_empty():
		arr[Mesh.ARRAY_COLOR] = col
	if not uv.is_empty():
		arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new()
	mi.mesh = am
	mi.material_override = mat
	(eltern if eltern else root).add_child(mi)
	return mi

# Straßenband in Stücken zu 60 m: Fahrbahn mit Fahrrinnen, Ränder tauchen ins Gras ab
func _strasse() -> void:
	var mat: Material = hd("path", KIESEL)
	var quer := [-1.32, -1.08, -0.92, -0.62, -0.42, -0.2, 0.0, 0.2, 0.42, 0.62, 0.92, 1.08, 1.32]
	var tief := [-0.75, -0.10, 0.02, 0.03, -0.015, 0.03, 0.045, 0.03, -0.015, 0.03, 0.02, -0.10, -0.75]
	var M_ := quer.size()
	for a in range(0, N - 1, 60):
		var b := mini(a + 60, N - 1)
		var pos := PackedVector3Array(); var nor := PackedVector3Array(); var uv := PackedVector2Array(); var idx := PackedInt32Array()
		for i in range(a, b + 1):
			var br := absf(i - bruecke) < 16
			var steig := (Y[mini(i + 1, N - 1)] - Y[maxi(i - 1, 0)]) / 2.0
			for m in M_:
				var d: float = quer[m] * W[i]
				var h: float = tief[m]
				if br:
					h = maxf(h, -0.02)
					d = clampf(d, -W[i] - 0.2, W[i] + 0.2)
				pos.append(Vector3(X[i] + TZ[i] * d, Y[i] + B[i] * clampf(d, -W[i], W[i]) + h, Z[i] - TX[i] * d))
				var q := Vector3(TX[i], steig, TZ[i]).cross(Vector3(TZ[i], B[i], -TX[i]))
				nor.append((-q if q.y < 0.0 else q).normalized())
				uv.append(Vector2(d * 0.3, i * 0.3))
		for i in b - a:
			for m in M_ - 1:
				var k := i * M_ + m
				idx.append_array([k, k + M_, k + 1, k + 1, k + M_, k + M_ + 1])
		_netz(pos, nor, PackedColorArray(), uv, idx, mat)

func _wasser() -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/wasser.gdshader")
	wassermat = m
	var pm := PlaneMesh.new()
	pm.size = Vector2(640, 90)
	pm.subdivide_width = 40
	pm.subdivide_depth = 6
	var mi := MeshInstance3D.new()
	mi.mesh = pm
	mi.material_override = m
	mi.position = Vector3(0, wasser, Z[bruecke])
	root.add_child(mi)

# ---------------- Brücke: ein Bogen aus Quadern mit Brüstung ----------------
func _bruecke() -> void:
	var L := 17
	for sd in [-1.0, 1.0]:
		var pos := PackedVector3Array(); var nor := PackedVector3Array(); var idx := PackedInt32Array()
		for u in range(-L, L + 1):
			var i := bruecke + u
			var d: float = sd * (W[i] + 0.55)
			var o := Vector3(X[i] + TZ[i] * d, 0, Z[i] - TX[i] * d)
			var oben := Y[i] + 0.02
			var unten := minf(oben - 0.7, wasser - 2.2 + (5.6 * sqrt(1.0 - pow(u / 9.5, 2.0)) if absi(u) < 10 else -1.5))
			var n: Vector3 = Vector3(TZ[i], 0, -TX[i]) * float(sd)
			pos.append(Vector3(o.x, oben, o.z)); nor.append(n)
			pos.append(Vector3(o.x, unten, o.z)); nor.append(n)
		for u in 2 * L:
			var k := u * 2
			idx.append_array([k, k + 1, k + 2, k + 2, k + 1, k + 3] if sd < 0.0 else [k, k + 2, k + 1, k + 2, k + 3, k + 1])
		var wand := _netz(pos, nor, PackedColorArray(), PackedVector2Array(), idx, hd("block", Color(0.36, 0.33, 0.28)))
		wand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		for u in range(-L, L, 2):                          # Brüstung
			var i := bruecke + u + 1
			var d: float = sd * (W[i] + 0.35)
			var o := Vector3(X[i] + TZ[i] * d, Y[i] + 0.38, Z[i] - TX[i] * d)
			var steig := atan2(Y[i + 1] - Y[i - 1], 2.0)
			var kl := box(o, Vector3(0.44, 0.92, 2.08), hd("block", Color(0.38, 0.35, 0.30)), false)
			kl.rotation = Vector3(-steig, atan2(TX[i], TZ[i]), 0)
			var de := box(o + Vector3.UP * 0.52, Vector3(0.56, 0.16, 2.10), hd("trim", Color(0.44, 0.41, 0.36)), false)
			de.rotation = kl.rotation
	# Gewölbe
	var p2 := PackedVector3Array(); var n2 := PackedVector3Array(); var i2 := PackedInt32Array()
	for u in range(-10, 11):
		var i := bruecke + u
		var y := wasser - 2.2 + 5.6 * sqrt(maxf(0.0, 1.0 - pow(minf(absf(u) / 9.5, 1.0), 2.0)))
		for sd in [-1.0, 1.0]:
			var d: float = sd * (W[i] + 0.55)
			p2.append(Vector3(X[i] + TZ[i] * d, y, Z[i] - TX[i] * d))
			n2.append(Vector3(-TX[i] * u * 0.1, -1.0, -TZ[i] * u * 0.1).normalized())
	for u in 20:
		var k := u * 2
		i2.append_array([k, k + 1, k + 2, k + 2, k + 1, k + 3])
	var ge := _netz(p2, n2, PackedColorArray(), PackedVector2Array(), i2, hd("block", Color(0.26, 0.24, 0.21)))
	ge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# ---------------- Schloss oben, Dorf unten ----------------
func _setz(nm: String, s: float, d: float, dreh := 0.0, o := {}) -> MeshInstance3D:      # dreh relativ zur Fahrtrichtung
	var p := ort(s, d)
	var n: MeshInstance3D = HdProps.make(nm, p, richtung(s) + dreh, o)
	root.add_child(n)
	return n

func _hindernis(s: float, d: float, r: float) -> void:
	var p := ort(s, d)
	var k := int(s / 10.0)
	if not baeume.has(k):
		baeume[k] = []
	(baeume[k] as Array).append(Vector3(p.x, p.z, r))

func _schloss() -> void:
	var s := Node3D.new()
	root.add_child(s)
	s.rotation.y = PI
	s.position = Vector3(0, Y[start] - 0.1, 14.0)
	for n in ["Schloss_Mitte", "Schloss_Tor_Turm", "Schloss_Portal", "Schloss_Fluegel", "Schloss_Ecktuerme", "Schloss_Hinten", "Schloss_Spitzen", "Schloss_Fels", "Schloss_Zeiger"]:
		s.add_child(HdProps.make(n, Vector3.ZERO, 0.0))
	for sd in [-1.0, 1.0]:
		_setz("Torpfeiler", start + 22, sd * 6.6, 0.0)
		_hindernis(start + 22, sd * 6.6, 1.0)
	var bo := _setz("Rennbogen", start + 1.5, 0.0, 0.0)
	_banner(bo, "START", Color(0.10, 0.22, 0.12))

func _banner(bo: Node3D, text: String, c: Color) -> void:
	for sd in [0.0, PI]:
		var t := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(11.4, 1.15)
		t.mesh = q
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.95
		m.emission_enabled = true               # Stoff im Gegenlicht
		m.emission = c * 0.45
		m.normal_enabled = true
		m.normal_texture = HdMat.tex("wool_boucle", "nor_gl")
		m.uv1_scale = Vector3(9, 1, 1)
		t.material_override = m
		t.position = Vector3(0, 4.02, 0)
		t.rotation.y = sd
		bo.add_child(t)
		var l := Label3D.new()
		l.text = text
		l.font = load("res://fonts/Caladea-Bold.ttf")
		l.font_size = 150
		l.pixel_size = 0.0058
		l.outline_size = 10
		l.modulate = Color(0.93, 0.80, 0.42)
		l.outline_modulate = Color(0.12, 0.08, 0.03)
		l.position = t.position + Vector3(0, 0, 0.02).rotated(Vector3.UP, sd)
		l.rotation.y = sd
		bo.add_child(l)

func _dorf() -> void:
	var haus := ["Haus_A", "Haus_B", "Haus_C"]
	var k := 0
	for sd in [-1.0, 1.0]:
		var s := ziel - 62.0
		while s < ziel + 96.0:
			var nm: String = haus[(k * 2 + (1 if sd > 0.0 else 0)) % 3]
			var d: float = sd * (12.6 + 1.6 * float(k % 2))
			_setz(nm, s, d, PI / 2.0 * -sd + PI)
			for q in [-3.0, 0.0, 3.0]:
				_hindernis(s + q, d - sd * 0.6, 3.0)
			if k % 2 == 0:
				_setz("Laternenpfahl", s + 5.6, sd * 7.4, 0.0)
				_hindernis(s + 5.6, sd * 7.4, 0.3)
			s += 11.4 + 1.5 * float(k % 3)
			k += 1
	var bo := _setz("Rennbogen", ziel, 0.0, 0.0)
	_banner(bo, "ZIEL", Color(0.38, 0.05, 0.06))
	for d in range(-5, 6):                                    # Strohwand am Ende der Straße
		for h in 2:
			var n: MeshInstance3D = _setz("Strohballen", ziel + 92.0, d * 1.12 + (0.5 if h else 0.0), 0.04 * (d % 3))
			n.position.y += h * 0.48
	_setz("Kutsche", ziel - 74.0, -9.6, 0.5)
	_hindernis(ziel - 74.0, -9.6, 1.6)

# ---------------- Streckenrand ----------------
func _deko() -> void:
	_rng.seed = 1995
	# Strohballen und Pfeile außen an den Kurven
	var s := start + 60
	while s < ziel - 90:
		var k := K[s]
		if absf(k) > 0.013 and absf(s - bruecke) > 24:
			var aussen := -signf(k)
			for i in 7:
				var q := s - 6 + i * 2.6
				var d := aussen * (W[int(q)] + 1.9)
				_setz("Strohballen", q, d, PI / 2.0 + _rng.randf_range(-0.12, 0.12))
				_hindernis(q, d, 0.62)
			var pf := _setz("Pfeilschild", s - 14, aussen * (W[s - 14] + 2.4), PI)
			if aussen < 0.0:                                  # Pfeil zeigt in die Kurve
				pf.scale.x = -1.0
			s += 42
		else:
			s += 6
	# Kürbisfeld, Klohäuschen, Bank, Baumstümpfe, tote Bäume
	for i in 26:
		_setz("Kuerbis_%s" % ("A" if i % 2 else "B"), ziel - 260 + _rng.randf_range(-22, 22), 9.5 + _rng.randf_range(0, 16), _rng.randf() * TAU, { "scale": _rng.randf_range(0.35, 0.8) })
	_setz("Klohaus", start + 330, 9.6, PI / 2)
	_setz("Klohaus_Tuer", start + 330, 9.6, PI / 2)
	_hindernis(start + 330, 9.6, 1.2)
	_setz("Parkbank", start + 96, -8.2, -PI / 2)
	_setz("Huette", ziel - 300, -22.0, 0.6)
	_hindernis(ziel - 300, -22.0, 5.0)
	_setz("Schild", ziel - 108, 7.6, PI)
	label("Hogsmeade", ort(ziel - 108, 7.6) + Vector3(0, 1.72, 0) + Vector3(-TX[ziel - 108], 0, -TZ[ziel - 108]) * 0.09, 40, Color(0.92, 0.84, 0.62), richtung(ziel - 108) + PI)
	for i in 14:
		var q := _rng.randf_range(start + 40, ziel - 120)
		var sd := 1.0 if i % 2 else -1.0
		if absf(q - bruecke) < 30.0:
			continue
		var d := sd * _rng.randf_range(10.0, 17.0)
		_setz(["Baumstumpf", "Fels_A", "Fels_B", "Fels_D"][i % 4], q, d, _rng.randf() * TAU, { "scale": 1.0 if i % 4 == 0 else _rng.randf_range(2.0, 4.6) })
		_hindernis(q, d, 0.9 if i % 4 == 0 else 1.6)

func _pflanzen() -> void:
	_rng.seed = 77
	var no := FastNoiseLite.new()
	no.seed = 4
	no.frequency = 0.012
	var z := {}
	var rein := func(kind: String, x: Transform3D) -> void:
		var c := Vector2i(floori(x.origin.x / 100.0), floori(x.origin.z / 80.0))
		var key := [kind, c]
		if not z.has(key):
			z[key] = []
		(z[key] as Array).append(x)
	for i in 2300:
		var s := _rng.randf_range(4.0, N - 4.0)
		var sd := 1.0 if _rng.randf() < 0.5 else -1.0
		var a := W[int(s)] + 5.5 + 118.0 * pow(_rng.randf(), 1.7)
		var ii := int(s)
		var x := X[ii] + TZ[ii] * a * sd
		var zz := Z[ii] - TX[ii] * a * sd
		var q := nahe(x, zz)
		var ab := absf(q.y)
		if ab < W[int(q.x)] + 5.0 or no.get_noise_2d(x, zz) < -0.14 and ab < 90.0:
			continue
		if zz > 6.0 or q.x > ziel - 78 and ab < 26.0:            # Schlosshof und Dorf frei
			continue
		var y := gitter(x, zz)
		if y < wasser + 0.8 and absf(zz - Z[bruecke]) < 46.0:
			continue
		var nadel := _rng.randf() < (0.80 if q.x < bruecke else 0.45)
		var kind := "Tanne_%s" % "ABC"[_rng.randi() % 3] if nadel else "Baum_%s" % "AB"[_rng.randi() % 2]
		var sc := _rng.randf_range(0.7, 1.35)
		rein.call(kind, Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * sc), Vector3(x, y - 0.25, zz)))
		if ab < 26.0:
			var k := int(q.x / 10.0)
			if not baeume.has(k):
				baeume[k] = []
			(baeume[k] as Array).append(Vector3(x, zz, 0.55))
	for i in 520:
		var s := _rng.randf_range(4.0, ziel - 70.0)
		var a := W[int(s)] + 3.4 + 16.0 * _rng.randf()
		var p := ort(s, a if i % 2 else -a)
		if absf(s - bruecke) < 26.0 or p.z > 4.0:
			continue
		rein.call("Busch_A", Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * _rng.randf_range(0.5, 1.3)), p - Vector3.UP * 0.12))
	for i in 9000:
		var s := _rng.randf_range(4.0, N - 4.0)
		var a := W[int(s)] + 0.9 + 15.0 * pow(_rng.randf(), 1.7)
		if absf(s - bruecke) < 19.0:
			continue
		var p := ort(s, a if i % 2 else -a)
		var g_ := _rng.randf_range(0.4, 0.95)
		rein.call("Gras", Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(g_, g_ * _rng.randf_range(0.6, 1.0), g_)), p))
	for key in z:
		var kind: String = key[0]
		var n := HdPlants.many(kind, z[key], { "bright": 0.55, "tint": Color(1.0, 0.93, 0.72) } if kind == "Gras" else {}, kind != "Gras")
		if kind in ["Gras", "Busch_A"]:
			n.visibility_range_end = 75.0 if kind == "Gras" else 170.0
			n.visibility_range_end_margin = 10.0
			n.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		root.add_child(n)

# ---------------- Fundkisten: Reihen aus drei Stück ----------------
func _kisten() -> void:
	for q in [165, 392, 640, 832, 1010, 1190]:
		for r in 3:
			var s: float = start + q
			var d: float = (r - 1) * 2.9
			var n: MeshInstance3D = HdProps.make("Fundkiste", ort(s, d) + Vector3.UP * 0.35, 0.0, { "scale": 1.15 })
			root.add_child(n)
			kisten.append({ "s": s, "d": d, "n": n, "weg": 0.0, "y": n.position.y })

func _dreh(dt: float, t: float) -> void:
	for k in kisten:
		if k.weg > 0.0:
			k.weg = maxf(0.0, k.weg - dt)
		k.n.visible = k.weg <= 0.0
		if k.n.visible:
			k.n.rotation.y = t * 1.3 + k.s
			k.n.position.y = k.y + 0.12 * sin(t * 2.2 + k.d)

# ---------------- Nachtrennen: Fackeln am Straßenrand ----------------
var fackeln: Node3D
func nacht(an: bool) -> void:
	if fackeln == null and an:
		fackeln = Node3D.new()
		root.add_child(fackeln)
		var stab := CylinderMesh.new()
		stab.top_radius = 0.045
		stab.bottom_radius = 0.06
		stab.height = 1.9
		stab.radial_segments = 8
		stab.material = HdProps.material("Holz_Dunkel")
		var korb := CylinderMesh.new()
		korb.top_radius = 0.15
		korb.bottom_radius = 0.07
		korb.height = 0.24
		korb.radial_segments = 10
		korb.material = HdProps.material("Eisen")
		var pt: Array = []
		var ph: Array = []
		var i := 0
		var s := start + 10
		while s < ziel + 60:
			var sd := 1.0 if i % 2 else -1.0
			if absf(K[s]) > 0.012:                      # in Kurven stehen sie außen
				sd = -signf(K[s])
			var p := ort(s, sd * (W[s] + 1.5))
			if absf(s - bruecke) < 18.0:
				p = ort(s, sd * (W[s] + 0.1))
			for e in [[stab, 0.95], [korb, 1.98]]:
				var m := MeshInstance3D.new()
				m.mesh = e[0]
				fackeln.add_child(m)
				m.position = p + Vector3.UP * float(e[1])
				m.visibility_range_end = 160.0
			pt.append(p + Vector3.UP * 2.02)
			ph.append(_rng.randf() * TAU)
			var l := OmniLight3D.new()
			l.light_color = Color(1.0, 0.58, 0.24)
			l.light_energy = 5.0
			l.omni_range = 15.0
			l.omni_attenuation = 1.3
			l.distance_fade_enabled = true
			l.distance_fade_begin = 110.0
			l.distance_fade_length = 30.0
			fackeln.add_child(l)
			l.position = p + Vector3.UP * 2.5
			i += 1
			s += 24
		HdProps.flammen(fackeln, pt, 1.5, 0.0, ph, 0.16)
	if fackeln:
		fackeln.visible = an
