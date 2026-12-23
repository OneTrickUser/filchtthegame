# Fußspuren im Schnee: Decals (Stiefel / Pfoten), die nach einer Weile verblassen.
class_name Prints
extends Node3D

const MAX := 140
var boot_tex: ImageTexture
var paw_tex: ImageTexture
var boot_n: ImageTexture
var paw_n: ImageTexture
var items: Array = []

func _ready() -> void:
	boot_tex = _make(false); paw_tex = _make(true)
	boot_n = _normal(boot_tex.get_image()); paw_n = _normal(paw_tex.get_image())

func _shape(x: float, y: float, paw: bool) -> float:
	if paw:
		var d := Vector2(x, y * 1.1 + 0.15).length()
		var v := 1.0 - smoothstep(0.32, 0.4, d)
		for k in 4:
			var a := -0.75 + k * 0.5
			var c := Vector2(sin(a) * 0.5, -cos(a) * 0.45 - 0.3)
			v = maxf(v, 1.0 - smoothstep(0.12, 0.17, Vector2(x, y).distance_to(c)))
		return v
	# Stiefel: Sohle + Absatz
	var sole := 1.0 - smoothstep(0.85, 1.0, Vector2(x / 0.78, (y + 0.28) / 0.66).length())
	var heel := 1.0 - smoothstep(0.85, 1.0, Vector2(x / 0.62, (y - 0.62) / 0.3).length())
	return maxf(sole, heel)

func _make(paw: bool) -> ImageTexture:
	var w := 64
	var h := 64 if paw else 128
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for j in h:
		for i in w:
			var x := (i + 0.5) / w * 2.0 - 1.0
			var y := (j + 0.5) / h * 2.0 - 1.0
			var v := _shape(x, y, paw)
			# Rand: aufgeworfener Schnee etwas heller, innen dunkler/blauer
			img.set_pixel(i, j, Color(0.28, 0.32, 0.42, v * 0.9))
	return ImageTexture.create_from_image(img)

func _normal(src: Image) -> ImageTexture:
	var w := src.get_width(); var h := src.get_height()
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for j in h:
		for i in w:
			var l := src.get_pixel(maxi(i - 1, 0), j).a; var r := src.get_pixel(mini(i + 1, w - 1), j).a
			var u := src.get_pixel(i, maxi(j - 1, 0)).a; var d := src.get_pixel(i, mini(j + 1, h - 1)).a
			var n := Vector3((r - l) * 2.0, (d - u) * 2.0, 1.0).normalized()
			img.set_pixel(i, j, Color(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, n.z * 0.5 + 0.5, 1))
	return ImageTexture.create_from_image(img)

func add(pos: Vector3, yaw: float, paw: bool) -> void:
	var d := Decal.new()
	d.texture_albedo = paw_tex if paw else boot_tex
	d.texture_normal = paw_n if paw else boot_n
	d.size = Vector3(0.07, 0.6, 0.07) if paw else Vector3(0.12, 0.6, 0.3)
	d.cull_mask = 1
	d.albedo_mix = 0.55
	d.normal_fade = 0.4
	d.upper_fade = 0.2
	d.lower_fade = 0.2
	d.distance_fade_enabled = true
	d.distance_fade_begin = 25.0
	d.distance_fade_length = 10.0
	add_child(d)
	d.global_position = pos + Vector3.UP * 0.06
	d.rotation.y = yaw
	items.append({"d": d, "t": 0.0})
	if items.size() > MAX:
		var o = items.pop_front()
		o.d.queue_free()

func _process(dt: float) -> void:
	for it in items:
		it.t += dt
		if it.t > 70.0:
			(it.d as Decal).modulate.a = clampf(1.0 - (it.t - 70.0) / 20.0, 0.0, 1.0)
