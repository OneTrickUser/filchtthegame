# Mrs. Norris: Gang- und Galopp-Animation (Teile aus dem Browser-Modell)
class_name CatAnim
extends RefCounted

var legs: Array = []
var body: Node3D
var head: Node3D
var tail: Array = []
var phase := 0.0
var amp := 0.0
var gal := 0.0
var air_k := 0.0
var air := false
var crouch := 0.0
var body_y := 0.3

func _init(m: Node3D) -> void:
	for n in ["legFL", "legFR", "legBL", "legBR"]:
		legs.append(m.find_child(n, true, false))
	body = m.find_child("body", true, false)
	head = m.find_child("head", true, false)
	for i in 12:
		var s := m.find_child("tail%d" % i, true, false)
		if s:
			tail.append(s)
	if body:
		body_y = body.position.y

func animate(speed: float, dt: float, t: float) -> void:
	phase += dt * speed * TAU / (0.75 + 0.14 * speed)
	var tgt := minf(0.75, 0.3 + speed * 0.08) if speed > 0.05 else 0.0
	amp += (tgt - amp) * minf(1.0, dt * 6.0)
	gal += (clampf((speed - 4.5) / 1.5, 0.0, 1.0) - gal) * minf(1.0, dt * 5.0)
	air_k += ((1.0 if air else 0.0) - air_k) * minf(1.0, dt * 12.0)
	var a := amp * (1.0 - air_k)
	var s := sin(phase)
	var sb := sin(phase - 1.3)
	var g := gal
	if legs[0]: legs[0].rotation.x = s * a - air_k * 0.7
	if legs[1]: legs[1].rotation.x = (-s * (1 - g) + s * g) * a - air_k * 0.7
	if legs[2]: legs[2].rotation.x = (-s * (1 - g) + sb * g) * a + air_k * 0.7
	if legs[3]: legs[3].rotation.x = (s * (1 - g) + sb * g) * a + air_k * 0.7
	if body:
		body.rotation.x = g * sin(phase - 0.6) * 0.12 * (1 - air_k) - air_k * 0.15
		body.position.y = body_y - crouch * 0.08 + (absf(cos(phase)) * 0.02 * (1 - g * 0.5) if speed > 0.05 else 0.0)
	for i in tail.size():
		if i > 0:
			tail[i].rotation.z = sin(t * 2.0 + i * 0.6) * 0.12
	if head:
		head.rotation.y = 0.0 if speed > 0.05 else sin(t * 0.7) * 0.4

# Mrs. Norris näher an die Filme: hager, staubig graubraun mit dunklen Tigerstreifen,
# große gelb-orange „Laternenaugen“, struppige Backenbüschel, dünner Schwanz.
static func restyle(m: Node3D) -> void:
	if m.has_meta("restyled"):
		return
	m.set_meta("restyled", true)
	var fur := StandardMaterial3D.new()
	fur.albedo_color = Color("76695a"); fur.roughness = 1.0
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color("4b4136"); dark.roughness = 1.0
	var stripe := StandardMaterial3D.new()
	stripe.albedo_color = Color("594c3e"); stripe.roughness = 1.0
	var eye := StandardMaterial3D.new()
	eye.albedo_color = Color("f0a530"); eye.emission_enabled = true
	eye.emission = Color("e8901c"); eye.emission_energy_multiplier = 1.3; eye.roughness = 0.2
	var body: Node3D = m.find_child("body", true, false)
	var head: Node3D = m.find_child("head", true, false)
	if body == null or head == null:
		return
	# Rumpf: schmaler, mit Tigerstreifen (kleine Textur, objektbezogen triplanar → Streifen quer zum Rücken)
	var torso := body.get_node_or_null("Mesh") as MeshInstance3D
	if torso:
		var tab := StandardMaterial3D.new()
		tab.roughness = 1.0
		tab.albedo_texture = _tabby_tex(fur.albedo_color, Color("4f4335"))
		tab.uv1_triplanar = true
		tab.uv1_world_triplanar = false
		tab.uv1_scale = Vector3(6.0, 13.0, 6.0)
		tab.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		torso.material_override = tab
		torso.scale = Vector3(0.84, 1.0, 0.86)
	for n in ["legFL", "legFR", "legBL", "legBR"]:
		var leg: Node3D = body.find_child(n, false, false)
		if leg:
			for c in leg.get_children():
				if c is MeshInstance3D:
					c.material_override = dark
					c.scale = Vector3(0.8, 1.0, 0.8)
	# Kopf
	var kids := head.get_children()
	for c in kids:
		if not (c is MeshInstance3D):
			continue
		var mi := c as MeshInstance3D
		var col := Color.WHITE
		var mt = mi.mesh.surface_get_material(0)
		if mt is StandardMaterial3D:
			col = mt.albedo_color
		if col.is_equal_approx(Color("ffd23a")) or (mt is StandardMaterial3D and mt.emission_enabled):
			mi.material_override = eye
			mi.scale = Vector3(1.18, 1.12, 1.1)
		elif mi.position.y > 0.06:                       # Ohren: größer, spitzer
			mi.material_override = dark
			mi.scale = Vector3(0.95, 1.35, 0.9)
			mi.position.y += 0.012
		elif mi.position.z > 0.09:                       # Nase
			pass
		elif mi.position.z > 0.04:                       # Schnauze: schmaler
			mi.material_override = fur
			mi.scale = Vector3(0.95, 0.66, 1.0)
		else:                                            # Schädel: schmaler, länger
			mi.material_override = fur
			mi.scale = Vector3(0.9, 0.88, 1.02)
	# Stirnstreifen + struppige Backenbüschel
	for k in 3:
		var s := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.012, 0.004, 0.05)
		s.mesh = bm
		s.material_override = stripe
		s.position = Vector3((k - 1) * 0.022, 0.072, 0.02)
		head.add_child(s)
	for side in [-1.0, 1.0]:
		var tuft := MeshInstance3D.new()
		var tm := CylinderMesh.new()
		tm.top_radius = 0.0; tm.bottom_radius = 0.016; tm.height = 0.04; tm.radial_segments = 6
		tuft.mesh = tm
		tuft.material_override = fur
		tuft.position = Vector3(side * 0.066, -0.03, -0.01)
		tuft.rotation = Vector3(-0.9, 0, -side * 1.9)     # zur Seite und nach hinten/unten
		head.add_child(tuft)
	# Schwanz: dünner, mit Ringeln
	var i := 0
	for seg in m.find_children("tail*", "Node3D", true, false):
		for c in seg.get_children():
			if c is MeshInstance3D:
				c.material_override = stripe if i % 2 == 0 else dark
				c.scale = Vector3(0.72, 1.0, 0.72)
		i += 1

static func _tabby_tex(base: Color, dark: Color) -> ImageTexture:
	var img := Image.create(32, 32, false, Image.FORMAT_RGB8)
	for y in 32:
		for x in 32:
			var wob := sin(x / 32.0 * TAU) * 2.0 + sin(x / 32.0 * TAU * 3.0 + 1.0) * 1.0
			var d := absf(fmod(y + wob + 32.0, 32.0) - 16.0) / 16.0      # 0 Streifenmitte … 1 Lücke
			var k := clampf((0.42 - d) / 0.12, 0.0, 1.0) * 0.85
			var n := sin(x * 1.7 + y * 2.3) * 0.03
			var c := base.lerp(dark, k)
			img.set_pixel(x, y, Color(c.r + n, c.g + n, c.b + n))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)
