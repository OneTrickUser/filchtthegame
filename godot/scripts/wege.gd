# Wegsuche für alle Figuren in allen Leveln – direkt auf den Kollisionskörpern (Ebene 1), damit niemand
# durch Wände, Koffer oder Möbel läuft. Kurze, seltene Suchen: nur wenn die gerade Linie versperrt ist.
class_name Wege
extends RefCounted

const S := 0.3               # Rasterweite
const STUFE := 0.34          # so hoch darf eine Stufe sein
const MASKE := 1
const MAX_FELDER := 2600

static var _form: CylinderShape3D
static var _pech := {}       # vergebliche Suchen nicht dauernd wiederholen: Schlüssel -> Zeit

static func boden(sp: PhysicsDirectSpaceState3D, x: float, z: float, y: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, y + STUFE + 0.05, z), Vector3(x, y - 0.9, z), MASKE)
	var h := sp.intersect_ray(q)
	return NAN if h.is_empty() else float(h.position.y)

static func frei(sp: PhysicsDirectSpaceState3D, p: Vector3, r: float) -> bool:
	if _form == null:
		_form = CylinderShape3D.new()
	_form.radius = r
	_form.height = 1.05
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _form
	q.collision_mask = MASKE
	q.transform = Transform3D(Basis(), p + Vector3.UP * (STUFE + 0.06 + 0.525))
	return sp.intersect_shape(q, 1).is_empty()

# Ist die gerade Strecke begehbar?
static func gerade(sp: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3, r := 0.24) -> bool:
	var d := Vector2(b.x - a.x, b.z - a.z)
	var n := maxi(1, ceili(d.length() / 0.28))
	var y := a.y
	for i in range(1, n + 1):
		var k := float(i) / n
		var x := lerpf(a.x, b.x, k)
		var z := lerpf(a.z, b.z, k)
		var g := boden(sp, x, z, y)
		if is_nan(g):
			return false
		if not frei(sp, Vector3(x, g, z), r):
			return false
		y = g
	return true

# Weg von a nach b als Wegpunkte (ohne a). Leer = kein Weg gefunden.
static func weg(sp: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3, r := 0.24) -> Array:
	var key := "%d_%d_%d_%d_%d" % [roundi(a.x), roundi(a.z), roundi(a.y), roundi(b.x), roundi(b.z)]
	var jetzt := Time.get_ticks_msec()
	if _pech.has(key) and jetzt - int(_pech[key]) < 20000:
		return []
	var ziel := Vector2i(roundi((b.x - a.x) / S), roundi((b.z - a.z) / S))
	var y0 := boden(sp, a.x, a.z, a.y + 0.1)
	if is_nan(y0):
		y0 = a.y
	var offen := [[_h(Vector2i.ZERO, ziel), Vector2i.ZERO]]     # Halde
	var g := { Vector2i.ZERO: 0.0 }
	var hoehe := { Vector2i.ZERO: y0 }
	var von := {}
	var zu := {}
	var gut := {}
	var best := Vector2i.ZERO
	var best_h := _h(Vector2i.ZERO, ziel)
	var fertig := false
	var n := 0
	while not offen.is_empty() and n < MAX_FELDER:
		var c: Vector2i = _raus(offen)[1]
		if zu.has(c):
			continue
		zu[c] = true
		n += 1
		var hc := _h(c, ziel)
		if hc < best_h:
			best_h = hc
			best = c
		if hc < 1.05:
			best = c
			fertig = true
			break
		for dx in [-1, 0, 1]:
			for dz in [-1, 0, 1]:
				if dx == 0 and dz == 0:
					continue
				var q := c + Vector2i(dx, dz)
				if zu.has(q):
					continue
				if not gut.has(q):
					var x := a.x + q.x * S
					var z := a.z + q.y * S
					var yy := boden(sp, x, z, hoehe[c])
					gut[q] = not is_nan(yy) and frei(sp, Vector3(x, yy, z), r)
					if gut[q]:
						hoehe[q] = yy
				if not gut[q]:
					continue
				if dx != 0 and dz != 0 and (not gut.get(c + Vector2i(dx, 0), true) or not gut.get(c + Vector2i(0, dz), true)):
					continue
				var ng: float = g[c] + (1.414 if dx != 0 and dz != 0 else 1.0)
				if ng < g.get(q, 1e9):
					g[q] = ng
					von[q] = c
					_rein(offen, [ng + _h(q, ziel), q])
	if not fertig and best_h * S > 1.6:
		_pech[key] = jetzt
		return []
	# zurückverfolgen und glätten
	var roh: Array = []
	var c2 := best
	while c2 != Vector2i.ZERO:
		roh.push_front(Vector3(a.x + c2.x * S, hoehe[c2], a.z + c2.y * S))
		c2 = von[c2]
	if fertig:
		roh.append(b)
	var luft := Vector2(b.x - a.x, b.z - a.z).length()
	if g[best] * S > luft * 3.5 + 8.0:      # riesiger Umweg: lieber gar nicht erst suchen
		_pech[key] = jetzt
		return []
	var aus: Array = []
	var p := Vector3(a.x, y0, a.z)
	var i := 0
	while i < roh.size():
		var j := mini(roh.size() - 1, i + 14)
		while j > i and not gerade(sp, p, roh[j], r):
			j -= 1
		aus.append(roh[j])
		p = roh[j]
		i = j + 1
	return aus

static func _h(p: Vector2i, z: Vector2i) -> float:
	return Vector2(p - z).length() * 1.15

static func _rein(h: Array, e: Array) -> void:
	h.append(e)
	var i := h.size() - 1
	while i > 0:
		var v := (i - 1) >> 1
		if h[v][0] <= h[i][0]:
			break
		var t = h[v]; h[v] = h[i]; h[i] = t
		i = v

static func _raus(h: Array) -> Array:
	var top: Array = h[0]
	var last = h.pop_back()
	if h.is_empty():
		return top
	h[0] = last
	var i := 0
	while true:
		var l := i * 2 + 1
		var m := i
		if l < h.size() and h[l][0] < h[m][0]: m = l
		if l + 1 < h.size() and h[l + 1][0] < h[m][0]: m = l + 1
		if m == i:
			break
		var t = h[m]; h[m] = h[i]; h[i] = t
		i = m
	return top
