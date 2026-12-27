extends Node3D
# Studio für die HD-Leute: LEUTE="g_harry,g_snape" ANS="ganz,kopf,seite,hinten" OUTD=Ordner [SPD=1.4] [IDLE=wand] [SITZ=1]
func _ready():
	var we := WorldEnvironment.new(); var e := Environment.new(); we.environment = e; add_child(we)
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(.16,.165,.18); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.62,.65,.72); e.ambient_light_energy = .55; e.tonemap_mode = Environment.TONE_MAPPER_ACES; e.ssao_enabled = true
	for l in [[Vector3(2.2,3.2,2.9),Color(1,.88,.72),4.0],[Vector3(-2.8,2.2,1.9),Color(.6,.72,1),1.8],[Vector3(-.8,3.0,-2.8),Color(.85,.9,1),4.0]]:
		var s := SpotLight3D.new(); add_child(s); s.look_at_from_position(l[0], Vector3(0,1.1,0)); s.light_color=l[1]; s.light_energy=l[2]; s.spot_range=14; s.spot_angle=40; s.shadow_enabled=true; s.shadow_blur=1.5
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size=Vector2(12,12); fl.mesh=pm; var fm := StandardMaterial3D.new(); fm.albedo_color=Color(.2,.2,.21); fl.material_override=fm; add_child(fl)
	var frei := OS.get_environment("FREI") != ""       # durchsichtiger Hintergrund für die Porträts, dazu die Augenpunkte im Log
	if frei: get_viewport().transparent_bg = true; e.background_mode = Environment.BG_CLEAR_COLOR; e.ssao_enabled = false; fl.visible = false
	var cam := Camera3D.new(); add_child(cam); cam.fov=22; cam.current=true
	get_viewport().msaa_3d = Viewport.MSAA_4X
	var spd := float(OS.get_environment("SPD"))
	for ps in OS.get_environment("LEUTE").split(","):
		if ps == "katze":
			var km = HD.norris(); add_child(km); km.rotation.y = 0.5
			cam.fov = 20; cam.look_at_from_position(Vector3(.15,.42,1.5), Vector3(0.02,.27,0))
			for i in 4: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(OS.get_environment("OUTD")+"/katze_oben.png"); km.queue_free(); continue
		if ps in ["filch", "filch_jung", "kaetzchen"]:
			var fm2 := HD.norris() if ps == "kaetzchen" else HD.filch(); add_child(fm2)
			if ps == "filch_jung": HD.jung(fm2)
			if ps == "kaetzchen": HD.kaetzchen(fm2); fm2.scale = Vector3.ONE * .45
			var rr = RigHD.new(fm2, "npc") if ps != "kaetzchen" else null
			for i in 30:
				if rr: rr.animate(0.0, 1.0/30.0, i / 30.0)
				await get_tree().process_frame
			var ey2 := 1.72
			for v in OS.get_environment("ANS").split(","):
				match v:
					"ganz": cam.fov = 22; cam.look_at_from_position(Vector3(.9, 1.1, 5.0), Vector3(0,.92,0))
					"kopf": cam.fov = 14; cam.look_at_from_position(Vector3(.55, ey2+.05, 1.9), Vector3(0,ey2-.02,0.03))
					"profil": cam.fov = 14; cam.look_at_from_position(Vector3(1.9, ey2+.1, .35), Vector3(0,ey2-.02,-.02))
				if ps == "kaetzchen": cam.fov = 16; cam.look_at_from_position(Vector3(.35,.32,1.1), Vector3(0.0,.11,0))
				for i in 3: await get_tree().process_frame
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(OS.get_environment("OUTD")+"/"+ps+"_"+v+".png")
			fm2.queue_free(); await get_tree().process_frame; continue
		if ps in ["troll", "peeves"]:
			var pu := Puppe.new(ps); add_child(pu.model); var hh: float = pu.model.get_meta("info").h
			if ps == "troll": pu.pose(Vector3(.1,0,0), Vector3.ZERO, [Vector3(.2,0,0), Vector3(-.25,0,0)], [Vector3(-.3,0,0), Vector3(.3,0,0)], [-.3,-.35], [.35,.4])
			else: pu.pose(Vector3(.1,0,.1), Vector3(0,0,.15), [Vector3(-.5,0,1.1), Vector3(-.6,0,-.9)], [Vector3(-.6,0,.12), Vector3(-.4,0,-.12)], [-1.1,-.7], [1.0,.7])
			for v in OS.get_environment("ANS").split(","):
				cam.fov = 22
				match v:
					"ganz": cam.look_at_from_position(Vector3(.9*hh/1.7, hh*.55, 2.9*hh), Vector3(0,hh*.48,0))
					"kopf", "oben": cam.fov = 16; cam.look_at_from_position(Vector3(.25*hh, hh*.92, 1.5*hh), Vector3(0,hh*.84,0))
					"seite": cam.look_at_from_position(Vector3(2.9*hh, hh*.6, .3), Vector3(0,hh*.48,0))
					"hinten": cam.look_at_from_position(Vector3(-1.2, hh*.66, -2.9*hh), Vector3(0,hh*.48,0))
				for i in 2: await get_tree().process_frame
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(OS.get_environment("OUTD")+"/"+ps+"_"+v+".png")
			pu.model.queue_free(); await get_tree().process_frame; continue
		var m := Leute.make(ps); add_child(m); var r := RigLeute.new(m, "npc")
		if OS.get_environment("GEIST") != "": Gespenst.an(m)
		var inf: Dictionary = m.get_meta("info"); var h: float = inf.h
		r.idle_type = OS.get_environment("IDLE")
		if OS.get_environment("SITZ") != "": r.sit = 1.0; r.seat_h = 0.46
		if OS.get_environment("REDEN") != "": r.talk = true
		await get_tree().process_frame
		for i in 40:
			r.animate(spd, 1.0/30.0, i / 30.0); r.vorspulen(1.0/30.0)
			if i > 34: await get_tree().process_frame
		var ey: float = (m.get_meta("skel") as Skeleton3D).get_bone_global_pose((m.get_meta("skel") as Skeleton3D).find_bone("eye.L")).origin.y + m.position.y
		for v in OS.get_environment("ANS").split(","):
			match v:
				"ganz": cam.fov = 22; cam.look_at_from_position(Vector3(.9, h*.62, 2.85*h), Vector3(0,h*.50,0))
				"kopf": cam.fov = 14; cam.look_at_from_position(Vector3(.45, ey+.05, 1.75), Vector3(0,ey-.02,0.03))
				"seite": cam.fov = 22; cam.look_at_from_position(Vector3(2.8*h, h*.62, .5), Vector3(0,h*.50,0))
				"profil": cam.fov = 13; cam.look_at_from_position(Vector3(1.75, ey+.05, .35), Vector3(0,ey-.02,-.06))
				"hinten": cam.fov = 22; cam.look_at_from_position(Vector3(-1.2, h*.66, -2.7*h), Vector3(0,h*.50,0))
				"oben" when frei:
					cam.fov = 15; cam.look_at_from_position(Vector3(.6, ey+.12, 2.3), Vector3(0,ey-.13,0)); var sk: Skeleton3D = m.get_meta("skel"); var gr := get_viewport().get_visible_rect().size
					for b in ["eye.L", "eye.R"]: var q: Vector2 = cam.unproject_position(sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b)).origin) / gr; print("AUGE %s %.4f %.4f" % [ps, q.x, q.y])
				"oben": cam.fov = 18; cam.look_at_from_position(Vector3(.7, ey+.15, 2.3), Vector3(0,ey-.22,0))
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(OS.get_environment("OUTD")+"/"+ps+"_"+v+".png")
			if frei:      # Haut/Stoff schreiben kein Alpha → zweites Bild vor anderem Grund, die Maske ergibt sich aus dem Unterschied
				get_viewport().transparent_bg = false; e.background_mode = Environment.BG_COLOR
				for gk in 2:
					e.background_color = [Color(0, 0.6, 0), Color(0.6, 0, 0.6)][gk]
					await get_tree().process_frame
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_png(OS.get_environment("OUTD")+"/"+ps+"_grund%d.png" % gk)
				get_viewport().transparent_bg = true; e.background_mode = Environment.BG_CLEAR_COLOR
		m.queue_free()
		await get_tree().process_frame
	get_tree().quit()
