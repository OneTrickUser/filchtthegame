# Fußabdrücke als Alpha-Texturen (statt Rechtecken): Schuhsohle mit Absatz, Trollfuß mit Zehen.
# PlaneMesh: v läuft entlang +z, die Zehen liegen also unten im Bild (= vorne in Laufrichtung).
class_name Prints
extends RefCounted

static var _cache := {}

static func _soft(img: Image, cx: float, cy: float, rx: float, ry: float, a: float) -> void:
	var x0 := maxi(0, int(cx - rx - 2)); var x1 := mini(img.get_width() - 1, int(cx + rx + 2))
	var y0 := maxi(0, int(cy - ry - 2)); var y1 := mini(img.get_height() - 1, int(cy + ry + 2))
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var d := Vector2((x - cx) / rx, (y - cy) / ry).length()
			var v := clampf((1.0 - d) * 4.0, 0.0, 1.0) * a
			if v > 0.0:
				var c := img.get_pixel(x, y)
				img.set_pixel(x, y, Color(1, 1, 1, maxf(c.a, v)))

static func _noise(img: Image, seed_: int, amt: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.0:
				img.set_pixel(x, y, Color(1, 1, 1, c.a * (1.0 - amt * rng.randf())))

# Schuhabdruck (rechter Fuß; links = gespiegelt über scale.x)
static func shoe() -> ImageTexture:
	if _cache.has("shoe"):
		return _cache.shoe
	var img := Image.create(48, 112, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0))
	_soft(img, 25, 75, 17, 30, 0.95)     # Ballen/Sohle
	_soft(img, 27, 92, 14, 16, 0.95)     # Zehenbereich, leicht nach außen
	_soft(img, 22, 22, 13, 17, 0.95)     # Absatz
	_noise(img, 3, 0.35)
	var t := ImageTexture.create_from_image(img)
	_cache.shoe = t
	return t

# Katzenpfote: Ballen und vier Zehen
static func pfote() -> ImageTexture:
	if _cache.has("pfote"):
		return _cache.pfote
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0))
	_soft(img, 32, 22, 15, 12, 0.95)
	for z in [[13, 38, 7, 9], [25, 49, 7, 9], [39, 49, 7, 9], [51, 38, 7, 9]]:
		_soft(img, z[0], z[1], z[2], z[3], 0.95)
	var t := ImageTexture.create_from_image(img)
	_cache.pfote = t
	return t

static func troll() -> ImageTexture:
	if _cache.has("troll"):
		return _cache.troll
	var img := Image.create(128, 144, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0))
	_soft(img, 64, 62, 42, 50, 0.9)      # breite Sohle
	_soft(img, 60, 30, 32, 26, 0.9)      # Ferse
	var toes := [[30, 112, 13, 15], [52, 122, 13, 16], [76, 121, 12, 15], [98, 110, 11, 13]]
	for tt in toes:
		_soft(img, tt[0], tt[1], tt[2], tt[3], 0.95)
	# Schleimtropfen drumherum
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for k in 9:
		_soft(img, rng.randf_range(8, 120), rng.randf_range(8, 136), rng.randf_range(2, 6), rng.randf_range(2, 6), 0.8)
	_noise(img, 5, 0.25)
	var t := ImageTexture.create_from_image(img)
	_cache.troll = t
	return t

# unregelmäßige Pfütze / Fleck
static func puddle() -> ImageTexture:
	if _cache.has("puddle"):
		return _cache.puddle
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	_soft(img, 64, 64, 34, 26, 0.9)
	for k in 7:
		var a := rng.randf() * TAU
		_soft(img, 64 + cos(a) * rng.randf_range(15, 32), 64 + sin(a) * rng.randf_range(12, 28), rng.randf_range(10, 22), rng.randf_range(8, 18), 0.9)
	var t := ImageTexture.create_from_image(img)
	_cache.puddle = t
	return t

static func material(tex: Texture2D, col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.albedo_color = col
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m
