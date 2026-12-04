# Filch-Steuerung: Laufen, Rennen, Springen, Laterne; Kamera hinter ihm (Maus)
class_name Player
extends CharacterBody3D

const WALK := 1.15
const RUN := 2.5
const ANIM_WALK := 0.77   # m/s der Gehen-Animation bei Tempo 1
const ANIM_RUN := 1.2
const JUMP_V := 3.6
const GRAV := 9.8

var model: Node3D
var ap: AnimationPlayer
var skel: Skeleton3D
var pivot: Node3D
var arm: SpringArm3D
var cam: Camera3D
var yaw := 0.0
var pitch := -0.18
var zoom := 2.6
var cur := ""
var jump_t := -1.0       # Zeit bis zum Absprung (Ausholen)
var air := false
var land_t := 0.0
var lantern: Node3D
var lantern_light: OmniLight3D
var lantern_on := true
var swing := Vector2.ZERO
var swing_v := Vector2.ZERO
var hand_prev := Vector3.ZERO
var face := 0.0

func _ready() -> void:
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.28
	cap.height = 1.7
	cs.shape = cap
	cs.position.y = 0.85
	add_child(cs)
	floor_snap_length = 0.35
	floor_max_angle = deg_to_rad(50)
	model = load("res://assets/filch.glb").instantiate()
	add_child(model)
	model.rotation.y = PI   # glTF schaut nach +Z
	ap = model.find_children("*", "AnimationPlayer", true, false)[0]
	skel = model.find_children("*", "Skeleton3D", true, false)[0]
	for n in ["idle", "walk", "run", "jump_air"]:
		ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	_materials()
	pivot = Node3D.new()
	add_child(pivot)
	pivot.top_level = true
	arm = SpringArm3D.new()
	arm.spring_length = zoom
	arm.margin = 0.15
	var sph := SphereShape3D.new()
	sph.radius = 0.2
	arm.shape = sph
	arm.add_excluded_object(get_rid())
	pivot.add_child(arm)
	cam = Camera3D.new()
	cam.fov = 58.0
	cam.near = 0.03
	cam.far = 400.0
	arm.add_child(cam)
	cam.current = true
	# schwaches Aufhelllicht an der Kamera, damit Filch nachts lesbar bleibt
	var fill := OmniLight3D.new()
	fill.light_color = Color(0.75, 0.8, 1.0)
	fill.light_energy = 0.35
	fill.omni_range = 5.0
	fill.light_specular = 0.3
	fill.light_volumetric_fog_energy = 0.0
	fill.position = Vector3(0.4, 0.5, 0)
	cam.add_child(fill)
	_make_lantern()
	_play("idle", 0.0)

func _materials() -> void:
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i) as StandardMaterial3D
			if m == null:
				continue
			var nm := m.resource_name
			var mm := m.duplicate() as StandardMaterial3D
			if nm == "Haut":
				mm.subsurf_scatter_enabled = true
				mm.subsurf_scatter_strength = 0.45
				mm.subsurf_scatter_skin_mode = true
				mm.subsurf_scatter_transmittance_enabled = true
				mm.subsurf_scatter_transmittance_color = Color(0.9, 0.3, 0.2)
				mm.subsurf_scatter_transmittance_depth = 0.08
				mm.rim_enabled = true
				mm.rim = 0.12
				mm.rim_tint = 0.6
			elif nm == "Haare":
				mm.vertex_color_use_as_albedo = true
				mm.cull_mode = BaseMaterial3D.CULL_DISABLED
				mm.roughness = 0.42
				mm.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
				mm.rim_enabled = true
				mm.rim = 0.3
				mm.backlight_enabled = true
				mm.backlight = Color(0.25, 0.22, 0.2)
			elif nm == "Auge":
				mm.clearcoat_enabled = true
				mm.clearcoat = 1.0
				mm.clearcoat_roughness = 0.05
			elif nm.begins_with("Mantel") or nm.begins_with("Hose"):
				mm.backlight_enabled = false
				mm.rim_enabled = true
				mm.rim = 0.25
				mm.rim_tint = 0.8
			mi.set_surface_override_material(i, mm)

func _make_lantern() -> void:
	lantern = Node3D.new()
	add_child(lantern)
	lantern.top_level = true
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.32, 0.24, 0.12)
	brass.metallic = 0.85
	brass.roughness = 0.38
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(1.0, 0.75, 0.4, 0.35)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.emission_enabled = true
	glass.emission = Color(1.0, 0.62, 0.25)
	glass.emission_energy_multiplier = 2.5
	glass.roughness = 0.05
	var body := Node3D.new()
	lantern.add_child(body)
	body.position.y = -0.2
	var g := MeshInstance3D.new()
	var gm := CylinderMesh.new()
	gm.top_radius = 0.055; gm.bottom_radius = 0.055; gm.height = 0.14; gm.radial_segments = 6
	g.mesh = gm; g.material_override = glass
	body.add_child(g)
	for y in [-0.075, 0.075]:
		var r := MeshInstance3D.new()
		var rm := CylinderMesh.new()
		rm.top_radius = 0.05 if y > 0 else 0.065; rm.bottom_radius = 0.065; rm.height = 0.02; rm.radial_segments = 6
		r.mesh = rm; r.material_override = brass; r.position.y = y
		body.add_child(r)
	var cap := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.012; cm.bottom_radius = 0.05; cm.height = 0.06; cm.radial_segments = 6
	cap.mesh = cm; cap.material_override = brass; cap.position.y = 0.11
	body.add_child(cap)
	var handle := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.035; tm.outer_radius = 0.042
	handle.mesh = tm; handle.material_override = brass
	handle.rotation.x = PI / 2
	handle.position.y = 0.17
	body.add_child(handle)
	for a in 6:
		var bar := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.006, 0.14, 0.006)
		bar.mesh = bm; bar.material_override = brass
		bar.position = Vector3(cos(a * TAU / 6.0) * 0.056, 0, sin(a * TAU / 6.0) * 0.056)
		body.add_child(bar)
	var flame := MeshInstance3D.new()
	var fm := SphereMesh.new()
	fm.radius = 0.012; fm.height = 0.04
	var fmat := StandardMaterial3D.new()
	fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fmat.albedo_color = Color(1.0, 0.85, 0.5)
	fmat.emission_enabled = true
	fmat.emission = Color(1.0, 0.7, 0.3)
	fmat.emission_energy_multiplier = 6.0
	flame.mesh = fm; flame.material_override = fmat
	body.add_child(flame)
	lantern_light = OmniLight3D.new()
	lantern_light.light_color = Color(1.0, 0.68, 0.36)
	lantern_light.light_energy = 1.6
	lantern_light.omni_range = 9.0
	lantern_light.omni_attenuation = 1.4
	lantern_light.shadow_enabled = true
	lantern_light.shadow_bias = 0.03
	lantern_light.light_size = 0.03
	lantern_light.light_volumetric_fog_energy = 1.5
	body.add_child(lantern_light)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= e.relative.x * 0.0035
		pitch = clampf(pitch - e.relative.y * 0.0035, -1.2, 0.7)
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom = maxf(0.9, zoom - 0.25)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom = minf(6.0, zoom + 0.25)
		elif e.button_index == MOUSE_BUTTON_LEFT:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_L:
			lantern_on = not lantern_on
			lantern.visible = lantern_on

func _play(n: String, blend := 0.3, spd := 1.0) -> void:
	if n != cur:
		ap.play(n, blend)
		cur = n
	ap.speed_scale = spd

func _physics_process(dt: float) -> void:
	var inp := Vector2(Input.get_action_strength("rechts") - Input.get_action_strength("links"),
		Input.get_action_strength("zurueck") - Input.get_action_strength("vor"))
	if inp.length() > 1.0:
		inp = inp.normalized()
	var running := Input.is_action_pressed("rennen")
	var dir := Vector3(inp.x, 0, inp.y).rotated(Vector3.UP, yaw)
	var want := dir * (RUN if running else WALK)
	var hv := Vector2(velocity.x, velocity.z)
	var acc := 7.0 if is_on_floor() else 1.5
	hv = hv.move_toward(Vector2(want.x, want.z), acc * dt * (RUN if running else WALK) * 1.6)
	if jump_t >= 0.0:
		hv *= 0.6
	velocity.x = hv.x
	velocity.z = hv.y
	if not is_on_floor():
		velocity.y -= GRAV * dt
	# Springen: kurz ausholen, dann ab
	if Input.is_action_just_pressed("springen") and is_on_floor() and jump_t < 0.0 and land_t <= 0.0:
		jump_t = 0.14
		_play("jump_start", 0.08, 1.0)
	if jump_t >= 0.0:
		jump_t -= dt
		if jump_t < 0.0:
			velocity.y = JUMP_V
			air = true
	move_and_slide()
	var spd := hv.length()
	if spd > 0.15:
		face = lerp_angle(face, atan2(-hv.x, -hv.y), minf(1.0, dt * 8.0))
	model.rotation.y = face + PI
	# Animation wählen
	if air and is_on_floor() and velocity.y <= 0.0:
		air = false
		land_t = 0.28
		_play("jump_land", 0.06, 1.0)
	elif not is_on_floor() and jump_t < 0.0:
		air = true
		if cur != "jump_air" and (cur != "jump_start" or not ap.is_playing() or ap.current_animation_position > 0.28):
			_play("jump_air", 0.25, 1.0)
	elif land_t > 0.0:
		land_t -= dt
	elif jump_t < 0.0:
		if spd < 0.15:
			_play("idle", 0.35, 1.0)
		elif spd < (WALK + RUN) * 0.5:
			_play("walk", 0.3, clampf(spd / ANIM_WALK, 0.6, 1.8))
		else:
			_play("run", 0.3, clampf(spd / ANIM_RUN, 0.8, 2.2))

func _process(dt: float) -> void:
	# Kamera folgt weich
	var target := global_position + Vector3(0, 1.45, 0)
	pivot.global_position = pivot.global_position.lerp(target, minf(1.0, dt * 10.0)) if pivot.global_position.length() > 0.01 else target
	pivot.rotation = Vector3(pitch, yaw, 0)
	arm.spring_length = lerpf(arm.spring_length, zoom, minf(1.0, dt * 6.0))
	pivot.position += pivot.global_transform.basis.x * 0.35
	# Laterne: hängt an der rechten Hand und pendelt
	var bi := skel.find_bone("wrist.R")
	var bf := skel.find_bone("finger3-2.R")
	if bi >= 0 and bf >= 0:
		var hand := skel.global_transform * skel.get_bone_global_pose(bi)
		var fing := skel.global_transform * skel.get_bone_global_pose(bf)
		var hp := hand.origin.lerp(fing.origin, 0.7) + Vector3(0, -0.02, 0)
		var hv := (hp - hand_prev) / maxf(dt, 0.001)
		hand_prev = hp
		var accel := Vector2(hv.x, hv.z)
		swing_v += (-swing * 30.0 - swing_v * 3.0) * dt - accel * dt * 2.5
		swing += swing_v * dt
		swing = swing.limit_length(0.8)
		lantern.global_position = hp
		lantern.rotation = Vector3(swing.y, 0, -swing.x)
		lantern_light.light_energy = 1.6 * (0.92 + 0.08 * sin(Time.get_ticks_msec() * 0.023) * sin(Time.get_ticks_msec() * 0.0071))
