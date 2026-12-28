@tool
extends EditorScenePostImport
# Läuft beim Import jedes Modells: rundet Zahlen, die viel genauer gespeichert sind als nötig (Position ¼ mm, Normalen 10 Bit, Knochengewichte 8 Bit).
# Zu sehen ist das nicht, aber die ZIP wird dadurch deutlich kleiner.

func _post_import(scene: Node) -> Object:
	for n in scene.find_children("*", "MeshInstance3D", true, false) + ([scene] if scene is MeshInstance3D else []):
		var m = n.mesh
		if m is ArrayMesh:
			var s: Array = m.get("_surfaces")
			for q in s:
				runde(q)
			m.set("_surfaces", s)
	return scene

static func runde(q: Dictionary) -> void:
	var f: int = q.format
	var vc: int = q.vertex_count
	var eng := (f & (1 << 29)) != 0                      # gepackte Form
	var v: PackedByteArray = q.vertex_data
	if (f & Mesh.ARRAY_FLAG_USE_2D_VERTICES) != 0:
		return
	var ab := 0                                          # hier fangen Normalen und Tangenten an
	if eng:
		var g: Vector3 = q.aabb.size
		var weg := [0, 0, 0, 0xFFC0]
		for a in 3:
			var b := 0
			while b < 8 and g[a] / 65536.0 * float(1 << (b + 1)) <= 0.0003:
				b += 1
			weg[a] = 0xFFFF & ~((1 << b) - 1)
		for i in vc:
			for a in 4:
				var o := i * 8 + a * 2
				v.encode_u16(o, v.decode_u16(o) & weg[a])
		ab = vc * 8
	else:
		var p := v.slice(0, vc * 12).to_float32_array()
		for i in p.size():
			p[i] = roundf(p[i] * 4096.0) / 4096.0
		var w := p.to_byte_array()
		w.append_array(v.slice(vc * 12))
		v = w
		ab = vc * 12
	for o in range(ab, v.size(), 2):
		v.encode_u16(o, v.decode_u16(o) & 0xFFC0)
	q.vertex_data = v
	if q.has("attribute_data") and not eng and (f & Mesh.ARRAY_FORMAT_TEX_UV) != 0:
		var d: PackedByteArray = q.attribute_data
		var st := d.size() / vc
		var o0 := 4 if (f & Mesh.ARRAY_FORMAT_COLOR) != 0 else 0
		for i in vc:
			for a in 2:
				var o := i * st + o0 + a * 4
				d.encode_float(o, roundf(d.decode_float(o) * 4096.0) / 4096.0)
		q.attribute_data = d
	if q.has("skin_data"):
		var k: PackedByteArray = q.skin_data
		var acht := (f & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS) != 0
		var nb := 8 if acht else 4
		for i in vc:
			var o := i * nb * 4 + nb * 2
			var best := 0
			var bw := -1
			var sum := 0
			for a in nb:
				var x := k.decode_u16(o + a * 2)
				if x > bw:
					bw = x
					best = a
				x = (x + 128) & 0xFF00 if x < 65280 else 0xFF00
				sum += x
				k.encode_u16(o + a * 2, x)
				if x == 0:
					k.encode_u16(i * nb * 4 + a * 2, 0)         # unbenutzter Knochen
			k.encode_u16(o + best * 2, clampi(65535 - (sum - k.decode_u16(o + best * 2)), 0, 65535))
		q.skin_data = k
