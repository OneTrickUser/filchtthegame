# Die Weasley-Zwillinge: basteln an Stinkbomben, George hält Wache (Sichtkegel, an Hindernissen abgeschnitten),
# Entdeckungsmesser, Flucht und neues Versteck.
class_name Twins
extends Node3D

const SPOTS := [
	{ "fred": Vector3(-18.7, 1.2, -11.4), "george": Vector3(-18.3, 1.2, -13.2), "yaw": PI / 2 },
	{ "fred": Vector3(13.0, 0, 9.6), "george": Vector3(12.2, 0, 10.8), "yaw": -2.356 },
	{ "fred": Vector3(-14.5, 0, 17.6), "george": Vector3(-13.2, 0, 16.6), "yaw": 2.356 },
]
const HALF := 0.6
const SEG := 48

var g
var castle: Castle
var fred: Npc
var george: Npc
var crate: Node3D
var cone: MeshInstance3D
var cone_mesh: ImmediateMesh
var cone_mat: StandardMaterial3D
var spot := 0
var state := "idle"     # idle, flee, caught, leave
var meter := 0.0
var detect_on := false
var look := 0.0
var flee_t := 0.0
var distract = null     # { pos: Node3D, until: float }
var view := { "yaw": 0.0, "range": 10.0, "gx": 0.0, "gz": 0.0, "hy": 0.0, "base": 0.0 }
var cone_t := 0.0
var t := 0.0

func setup(game) -> void:
	g = game
	castle = g.castle
	fred = g.make_npc("fred", Vector3.ZERO, 0.0)
	george = g.make_npc("george", Vector3.ZERO, 0.0)
	for n in [fred, george]:
		n.manual = true
	crate = Node3D.new()
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.55, 0.38, 0.22)
	wood.roughness = 0.85
	var cb := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.6, 0.4, 0.45)
	cb.mesh = bm
	cb.material_override = wood
	cb.position.y = 0.2
	crate.add_child(cb)
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color("6fa83a")
	bmat.emission_enabled = true
	bmat.emission = Color("1a3a08")
	for i in 5:
		var s := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.1
		sm.height = 0.2
		s.mesh = sm
		s.material_override = bmat
		s.position = Vector3(-0.2 + i * 0.1, 0.43, (i % 2) * 0.1 - 0.05)
		crate.add_child(s)
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(0.6, 0.45, 0.45)
	cs.shape = sh
	cs.position.y = 0.22
	sb.add_child(cs)
	crate.add_child(sb)
	g.lnode(crate)
	# Sichtkegel
	cone_mesh = ImmediateMesh.new()
	cone = MeshInstance3D.new()
	cone.mesh = cone_mesh
	cone_mat = StandardMaterial3D.new()
	cone_mat.albedo_color = Color(1.0, 0.88, 0.4, 0.2)
	cone_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cone_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cone_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	cone_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	cone_mat.no_depth_test = false
	cone.material_override = cone_mat
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cone.visible = false
	g.lnode(cone)
	place(0)

func place(i: int) -> void:
	var s: Dictionary = SPOTS[i]
	spot = i
	fred.global_position = s.fred
	george.global_position = s.george
	fred.face(s.yaw + PI * 0.85)
	george.face(s.yaw)
	crate.global_position = s.fred + Vector3(sin(s.yaw + 2.4) * 0.7, 0, cos(s.yaw + 2.4) * 0.7)
	for n in [fred, george]:
		n.scale = Vector3.ONE
		n.visible = true
		n.set_solid(true)
		n.path = []
	crate.visible = true
	_crate_solid(true)
	state = "idle"
	meter = 0.0
	castle.dyn = [{ "x": s.fred.x, "z": s.fred.z, "r": 0.3 }, { "x": s.george.x, "z": s.george.z, "r": 0.3 }, { "x": crate.global_position.x, "z": crate.global_position.z, "r": 0.35 }]
	castle.set_focus(s.george.x, s.george.z, 13.0)

func _crate_solid(v: bool) -> void:
	for c in crate.find_children("*", "CollisionShape3D", true, false):
		c.disabled = not v

func view_dist(a: float) -> float:
	var wa: float = a + view.yaw
	return castle.sight_dist(view.gx, view.gz, view.hy, sin(wa), cos(wa), view.range, view.base, true)

func build_cone() -> void:
	var angs: Array = []
	for i in SEG + 1:
		angs.append(-HALF + 2.0 * HALF * i / SEG)
	var eps := 0.0015
	var r2: float = pow(view.range + 1.5, 2)
	# Strahlen genau an allen Ecken in der Nähe – auch an niedrigen Kästen (Pflanzkübel, Stufen):
	# deren Kanten begrenzen den Kegel über die Bodenhöhe, sonst „zuckt“ die Kontur beim Umschauen
	for list in [castle.near_cols, castle.near_sight]:
		for c in list:
			for xz in [[c.minX, c.minZ], [c.minX, c.maxZ], [c.maxX, c.minZ], [c.maxX, c.maxZ]]:
				var dx: float = xz[0] - view.gx
				var dz: float = xz[1] - view.gz
				if dx * dx + dz * dz > r2:
					continue
				var a := wrapf(atan2(dx, dz) - view.yaw, -PI, PI)
				if absf(a) < HALF:
					angs.append(a - eps)
					angs.append(a + eps)
	angs.sort()
	cone_mesh.clear_surfaces()
	cone_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var pa = null
	for a in angs:
		if a < -HALF or a > HALF:
			continue
		var d := view_dist(a)
		var p := Vector3(sin(a) * d, 0, cos(a) * d)
		if pa != null:
			cone_mesh.surface_add_vertex(Vector3.ZERO)
			cone_mesh.surface_add_vertex(pa)
			cone_mesh.surface_add_vertex(p)
		pa = p
	cone_mesh.surface_end()

func flee() -> void:
	state = "flee"
	flee_t = 0.0
	meter = 0.0
	g.ui.detect(null)
	g.audio.play("alert")
	g.ui.toast("„FILCH! Abflug!“", 1.6)
	g.add_ansehen(-3, "Entdeckt!")
	castle.dyn = []
	crate.visible = false
	_crate_solid(false)
	for n in [fred, george]:
		n.set_solid(false)

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	t += dt
	var s: Dictionary = SPOTS[spot]
	if state == "idle":
		fred.rig.crouch = 0.8
		fred.rig.tinker = true
		var dis = distract if distract != null and t < distract.until and is_instance_valid(distract.pos) else null
		if distract != null and dis == null:
			distract = null
		var want: float
		if dis != null:
			var dp: Vector3 = dis.pos.global_position
			want = wrapf(atan2(dp.x - george.global_position.x, dp.z - george.global_position.z) - s.yaw, -PI, PI)
		else:
			want = sin(t * 0.75) * 1.05
		look += wrapf(want - look, -PI, PI) * minf(1.0, dt * (5.0 if dis != null else 3.0))
		george.rig.head_yaw = clampf(look * (0.5 if dis != null else 0.9), -1.1, 1.1)
		george.yaw = s.yaw + look * (0.6 if dis != null else 0.35)
		if dis != null:
			fred.rig.crouch = 0.2
			fred.rig.tinker = false
			var dp2: Vector3 = dis.pos.global_position
			fred.rig.head_yaw = clampf(wrapf(atan2(dp2.x - fred.global_position.x, dp2.z - fred.global_position.z) - fred.yaw, -PI, PI), -1.1, 1.1)
		else:
			fred.rig.head_yaw = 0.0
		var gp := george.global_position
		var look_yaw: float = s.yaw + look
		var rng := 5.5 if g.filch.sneaking else 10.0
		view = { "yaw": look_yaw, "range": rng, "gx": gp.x, "gz": gp.z, "hy": gp.y + 0.9, "base": gp.y }
		# Kegel jedes Bild neu und mit genau der Blickrichtung, für die er berechnet wurde
		# (vorher nur alle 0,05 s neu, aber jedes Bild gedreht -> Kontur rutschte und sprang = Flackern)
		cone.global_position = gp + Vector3.UP * 0.07
		if cone.visible:
			build_cone()
			cone.rotation.y = look_yaw
		if detect_on and g.state == "play" and not g.ui.dialog_active:
			var f: Vector3 = g.filch.global_position
			var dx := f.x - gp.x
			var dz := f.z - gp.z
			var dist := Vector2(dx, dz).length()
			var diff := wrapf(atan2(dx, dz) - look_yaw, -PI, PI)
			var seen := dist < rng and absf(diff) < HALF and absf(f.y - gp.y) < 2.5 and dist < view_dist(diff) + 0.25
			if seen:
				seen = false
				var from := gp + Vector3.UP * 1.6
				var hh: float = 1.7 - 0.6 * g.filch.rig.crouch
				for yy in [0.3, hh * 0.55, hh - 0.1]:
					var to: Vector3 = f + Vector3.UP * yy
					if not castle.sight_clear(from, to):
						continue
					var q := PhysicsRayQueryParameters3D.create(from, to, 4)
					if g.get_world_3d().direct_space_state.intersect_ray(q).is_empty():
						seen = true
						break
			var heard: bool = not g.filch.sneaking and g.filch.speed > 3.0 and dist < (3.0 if dis != null else 7.0)
			if seen or heard:
				meter += (dt * (0.8 if g.filch.sneaking else 2.0) * (1.4 - minf(1.0, dist / 10.0)) + (dt * 1.2 if heard else 0.0)) * g.sneak_mul()
			else:
				meter = maxf(0.0, meter - dt * 0.35)
			cone_mat.albedo_color = Color(1.0, 0.44, 0.25, 0.2 + meter * 0.2) if meter > 0.05 else Color(1.0, 0.88, 0.4, 0.2)
			g.ui.detect(g.screen_pos(gp + Vector3.UP * 2.3) if meter > 0.02 else null, minf(1.0, meter))
			if meter >= 1.0:
				flee()
	elif state == "flee":
		flee_t += dt
		var f: Vector3 = g.filch.global_position
		for st: Npc in [fred, george]:
			var d := st.global_position - f
			d.y = 0
			d = d.normalized()
			st.yaw = atan2(d.x, d.z)
			var nx := st.global_position.x + d.x * dt * 5.5
			var nz := st.global_position.z + d.z * dt * 5.5
			if not castle.blocked(nx, nz, st.global_position.y, 0.28, false):
				st.global_position.x = nx
				st.global_position.z = nz
			st.rig.crouch = 0.0
			st.rig.tinker = false
			st.rig.head_yaw = 0.0
			st.speed = 5.5
		fred.auto_anim = false
		george.auto_anim = false
		for st: Npc in [fred, george]:
			st.rig.animate(5.5, dt, t)
		if flee_t > 1.0:
			var k := maxf(0.01, 1.0 - (flee_t - 1.0) * 2.5)
			fred.scale = Vector3.ONE * k
			george.scale = Vector3.ONE * k
		if flee_t > 1.4:
			fred.auto_anim = true
			george.auto_anim = true
			place((spot + 1) % SPOTS.size())
			g.ui.toast("Die Zwillinge haben sich ein neues Versteck gesucht.", 2.6)
	elif state == "caught":
		fred.rig.tinker = false
		fred.rig.crouch = 0.0
