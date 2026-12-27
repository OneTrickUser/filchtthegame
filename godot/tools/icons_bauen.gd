# Rendert alle Kram-Symbole (Aufruf über den Testablauf: SKRIPT=tools/icons_bauen.gd, Ausgabe nach SHOT_DIR)
extends RefCounted
const LISTE := {
	"stinkbombe": ["Stinkbombe"], "frisbee": ["Fund_Frisbee"], "jojo": ["Fund_JoJo"], "rakete": ["Fund_Raketen"], "quietsch": ["Fund_Quietscheding"], "schachtel": ["Fund_Schachtel"],
	"karte": ["Sammelkarte"], "glas": ["Einmachglas"], "schal": ["Fund_Schal"], "riemen": ["Fund_Riemen"], "spiegel": ["Fund_Spiegel"], "zahnrad": ["Fund_Zahnrad"],
	"kotzpastille": ["Muenzstapel", Color(0.45, 0.62, 0.12)], "kracher": ["Fund_Stinkbomben"], "zinkkarten": ["Kartenfaecher"], "liebestrank": ["Phiole_Blut", { "Drachenblut": Color(1.0, 0.25, 0.6) }],
	"tarnumhang": ["Fund_Schal", Color(0.55, 0.62, 0.72)], "schokofrosch": ["Kroete", Color(0.16, 0.07, 0.03)], "ring": ["Ring"], "verbotenes_buch": ["Monsterbuch"], "drachenblut": ["Phiole_Blut"],
	"socke": ["Socke", Color(0.35, 0.12, 0.5)], "ratten": ["Ratte"], "briefpapier": ["Pergamente"], "bausparvertrag": ["Buch", Color(0.12, 0.25, 0.14)], "einhornhaar": ["Haar", Color(0.95, 0.95, 1.0)],
	"thestralhaar": ["Haar", Color(0.04, 0.04, 0.05)], "trollzahn": ["Trollzahn"], "trollkeule": ["Keulenstueck"], "spinnengift": ["Phiole_Blut", { "Drachenblut": Color(0.25, 0.75, 0.1) }],
	"poltergeist_schleim": ["Einmachglas", { "Glasinhalt": Color(0.95, 0.4, 0.6) }], "akte": ["Dienstbuch"], "rezept": ["Brief"], "vs_brief": ["Brief"], "hornpulver": ["Einmachglas", { "Glasinhalt": Color(0.75, 0.68, 0.5) }],
	"zwielichtpilz": ["Leuchtpilze"], "waldkraut": ["Waldkraut"], "trank_schulrat": ["Phiole_Blut", { "Drachenblut": Color(0.15, 0.4, 0.95) }], "muntermacher": ["Muell_Flasche", { "Glas_Bernstein": Color(0.15, 0.5, 0.2) }],
	"kuerbissaft": ["Muell_Flasche"], "kuerbis": ["Kuerbis_A"], "bohne": ["Bohnentuete"], "fisch": ["Fisch_Rotauge"], "stolperdraht": ["Kabelrolle"], "sickel": ["Muenzstapel"], "oel": ["Sturmlaterne"],
	"spuckrohr": ["Rohr_Gerade"], "schleim": ["Muell_Flasche", { "Glas_Bernstein": Color(0.3, 0.6, 0.75) }], "tee": ["Teetasse"], "sohlen": ["Socke"], "guertel": ["Fund_Riemen"], "laternenspiegel": ["Sturmlaterne"],
	"stiefel": ["Stiefel_Alt"], "wachs": ["Seifenstueck"], "federn": ["Fund_Zahnrad"], "kiste": ["Kiste"], "brief": ["Brief"], "schloss": ["Schluesselbund"],
}
func _teil(n: String) -> Node3D:
	var w := Node3D.new()
	match n:
		"Ring":
			for e in [[0.075, 0.095, Color(0.9, 0.65, 0.2)]]:
				var mi := MeshInstance3D.new(); var t := TorusMesh.new(); t.inner_radius = e[0]; t.outer_radius = e[1]; mi.mesh = t; mi.rotation.x = 1.2
				mi.material_override = HdProps.material("Gold"); w.add_child(mi)
			var s := MeshInstance3D.new(); var b := CylinderMesh.new(); b.top_radius = 0.035; b.bottom_radius = 0.045; b.height = 0.03; s.mesh = b; s.position = Vector3(0, 0.09, 0.0); s.material_override = HdProps.material("Gold"); w.add_child(s)
			var r := MeshInstance3D.new(); var k := SphereMesh.new(); k.radius = 0.026; k.height = 0.036; r.mesh = k; r.position = Vector3(0, 0.108, 0); var gm := StandardMaterial3D.new(); gm.albedo_color = Color(0.1, 0.55, 0.2); gm.roughness = 0.1; r.material_override = gm; w.add_child(r)
		"Haar":
			for i in 26:
				var mi := MeshInstance3D.new(); var c := Curve3D.new()
				var o := Vector3(randf_range(-0.02, 0.02), 0, randf_range(-0.02, 0.02))
				for q in 9:
					var u := q / 8.0
					c.add_point(Vector3(sin(u * 5.0 + i * 0.04) * 0.05 * (0.4 + u) + o.x * (1.0 + 2.0 * u), u * 0.34, o.z * (1.0 + 2.0 * u)))
				var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
				for q in 24:
					var a := c.sample_baked(c.get_baked_length() * q / 24.0); var b := c.sample_baked(c.get_baked_length() * (q + 1) / 24.0); var d := Vector3(0.0022, 0, 0)
					for v in [a - d, a + d, b + d, a - d, b + d, b - d]:
						st.set_normal(Vector3(0, 0.3, 1).normalized()); st.add_vertex(v)
				mi.mesh = st.commit(); w.add_child(mi)
			var bd := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.028; cy.bottom_radius = 0.028; cy.height = 0.03; bd.mesh = cy; bd.position.y = 0.03; bd.material_override = HdProps.material("Seil"); bd.set_meta("fest", true); w.add_child(bd)
		"Kartenfaecher":
			for i in 3:
				var o := HdProps.make("Sammelkarte", Vector3(0, 0, 0.004 * i), 0.0); var h := Node3D.new(); h.rotation.z = 0.32 - 0.32 * i; h.add_child(o); w.add_child(h)
		"Monsterbuch":
			w.add_child(HdProps.make("Monsterbuch_Unten", Vector3.ZERO)); var o := HdProps.make("Monsterbuch_Oben", Vector3.ZERO); w.add_child(o)
		_:
			w.add_child(HdProps.make(n, Vector3.ZERO))
	return w
func lauf(m, d):
	var vp := SubViewport.new(); vp.size = Vector2i(192, 192); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	m.add_child(vp)
	m.get_viewport().disable_3d = true
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0, 0, 0, 0); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.9, 0.85, 0.78); env.ambient_light_energy = 0.75; env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we)
	for e in [[Vector3(-0.7, -0.9, -0.8), 1.9, Color(1, 0.94, 0.84)], [Vector3(0.9, -0.2, -0.5), 0.7, Color(0.75, 0.85, 1.0)], [Vector3(0.2, -0.3, 1.0), 0.9, Color(1, 0.9, 0.7)]]:
		var l := DirectionalLight3D.new(); vp.add_child(l); l.look_at_from_position(Vector3.ZERO, e[0], Vector3.UP); l.light_energy = e[1]; l.light_color = e[2]
	var cam := Camera3D.new(); vp.add_child(cam); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.near = 0.01; cam.far = 50.0; cam.current = true
	for id in LISTE:
		var e: Array = LISTE[id]
		var w := _teil(e[0]); vp.add_child(w)
		var ab := AABB(); var erst := true
		for mi: MeshInstance3D in w.find_children("*", "MeshInstance3D", true, false):
			if e.size() > 1 and not mi.has_meta("fest"):
				for s in mi.mesh.get_surface_count():
					var alt: Material = mi.get_active_material(s); var nam: String = mi.mesh.surface_get_material(s).resource_name if mi.mesh.surface_get_material(s) else ""
					var f = e[1] if e[1] is Color else e[1].get(nam)
					if f != null:
						var sm := StandardMaterial3D.new(); sm.albedo_color = f; sm.roughness = 0.35; sm.cull_mode = BaseMaterial3D.CULL_DISABLED
						if e[1] is Dictionary: sm.emission_enabled = true; sm.emission = f; sm.emission_energy_multiplier = 0.25
						mi.set_surface_override_material(s, sm)
						if mi.material_override: mi.material_override = null
			var b := w.global_transform.affine_inverse() * mi.global_transform * mi.mesh.get_aabb()
			ab = b if erst else ab.merge(b); erst = false
		w.rotation = Vector3(0, 0.6, 0)
		var mitte := w.global_transform * ab.get_center()
		var flach: bool = ab.size.y < 0.3 * maxf(ab.size.x, ab.size.z)
		var vor := Vector3(0, 1.1 if flach else 0.42, 1.0).normalized()
		cam.look_at_from_position(mitte + vor * 8.0, mitte, Vector3.UP)
		var r := 0.0
		for i in 8:
			var p := cam.global_transform.affine_inverse() * (w.global_transform * ab.get_endpoint(i)); r = maxf(r, maxf(absf(p.x), absf(p.y)))
		cam.size = r * 2.08
		for i in 4: await m.get_tree().process_frame
		await RenderingServer.frame_post_draw
		vp.get_texture().get_image().save_png(OS.get_environment("SHOT_DIR") + "/" + id + ".png")
		w.queue_free(); await m.get_tree().process_frame
	print("DEV: Symbole ", LISTE.size())
