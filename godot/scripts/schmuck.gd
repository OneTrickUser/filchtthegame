# Schloss verschönern: Filch gibt seine Sickel für Dinge aus, die man danach wirklich sieht – von der Fußmatte bis zum eigenen Denkmal.
# Gekauft wird am Aktenschrank im Büro; was einmal steht, bleibt für alle Schuljahre stehen.
class_name Schmuck
extends Node3D

const DINGE := [
	{ "id": "matte", "name": "Fußmatte „SCHUHE ABTRETEN“", "cost": 10, "info": "Bei Regen nur halb so viel Matsch im Korridor, gleicher Lohn." },
	{ "id": "napf", "name": "Silbernapf für Mrs. Norris", "cost": 14, "info": "Steht im Korridor. Einmal trinken: Puste voll. (War mal ein Nachttopf.)" },
	{ "id": "tonne", "name": "Mülltonne mit Aufschrift", "cost": 16, "info": "Einmal am Tag leeren: 3 Sickel. Was Schüler alles wegwerfen!" },
	{ "id": "schild", "name": "Verbotsschild für den Hof", "cost": 18, "info": "Lehrer +3. Schüler lesen es sich gegenseitig vor." },
	{ "id": "grammo", "name": "Grammophon fürs Büro", "cost": 22, "info": "Drei Platten. Und wenn keiner guckt: tanzen. Mit dem Mopp." },
	{ "id": "banner", "name": "Banner „Hausmeister des Jahres“", "cost": 25, "info": "Ansehen +4. Selbst verliehen, selbst aufgehängt." },
	{ "id": "denkmal", "name": "Denkmal: Argus Filch, Bronze", "cost": 80, "info": "Lebensgroß. Mit Mopp. Mit Katze. Mitten im Weg." },
]
const DENKMAL := Vector3(3.5, 0, -17.2)
const TONNE := Vector3(-3.5, 0, -17.4)
const SCHILD := Vector3(3.2, 0, 17.0)
const MATTE := Vector3(0, 0, -18.7)
const NAPF := Vector3(-2.75, 0, -51.4)
const GRAMMO := Vector3(3.58, Annex.Y0, -59.72)
const PLATTEN := [["Walzer für einen Mopp", "theme", 1.0], ["Mitternacht im Korridor", "music", 1.0], ["Die Schicksalsschwestern (zu langsam)", "music", 0.72]]
const SPRUECHE := ["Ist das FILCH? Freiwillig?", "Die Statue guckt mir nach. Die ECHTE Statue.", "Sie hat mehr Zähne als er.", "Mein Vater sagt, Dumbledore hat keine.", "Die Katze sieht gut aus.", "Wer hat das bezahlt?!", "Ich hab ihm Kaugummi an den Mopp geklebt. Pssst."]

var g
var fr
var its: Array = []
var da := {}
var kopf := Vector3.ZERO
var klecks: Node3D
var cd := 8.0

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Schmuck"
	for d in DINGE:
		if hat(d.id):
			_bauen(d.id)

func hat(id: String) -> bool:
	return g.perks.has("sc_" + id)

func fertig() -> bool:
	return DINGE.all(func(d): return hat(d.id))

func liste() -> Array:
	if fertig() or g.castle == null:
		return []
	var n := DINGE.filter(func(d): return hat(d.id)).size()
	return [{ "id": "schmuck", "title": "Schloss verschönern", "area": "annex", "status": "open", "pay": "kostet Sickel", "spawn": Callable(),
		"desc": "Fußmatte, Mülltonne, Banner und ein Denkmal in Bronze: Im Büro am Aktenschrank bestellen. Was steht, bleibt stehen. Bisher %d von %d." % [n, DINGE.size()] }]

func menu() -> void:
	while true:
		var opts: Array = []
		var acts: Array = []
		var info := "[b]Sickel:[/b] %d\n" % g.sickel
		for d in DINGE:
			if not hat(d.id):
				opts.append("%s – %d Sickel" % [d.name, d.cost])
				acts.append(d)
				info += "· [b]%s:[/b] %s\n" % [(d.name as String).split(" „")[0], d.info]
		if opts.is_empty():
			g.ui.toast("Mehr passt nicht hin. Das Schloss ist jetzt SCHÖN.", 2.5)
			return
		var c: int = await g.choose("Schloss verschönern", opts, info)
		if c < 0:
			return
		var d: Dictionary = acts[c]
		if g.sickel < int(d.cost):
			g.ui.toast("Zu wenig Sickel.", 1.4)
			continue
		g.add_sickel(-int(d.cost), (d.name as String).split(" „")[0])
		g.perks["sc_" + d.id] = true
		_bauen(d.id)
		spawn()
		g.audio.play("clank", -6.0, 0.9)
		match d.id:
			"schild":
				g.ruf.add("lehrer", 3.0, "„Vierzehn Verbote auf einem Schild. Er hat sich gesteigert.“")
			"banner":
				g.add_ansehen(4.0, "Hausmeister des Jahres (Jury: Filch)")
			"denkmal":
				g.erfolge.gib("denkmal")
				g.add_ansehen(5.0, "Ein Denkmal!")
				await g.say([["filch", "Lebensgroß, hab ich gesagt. Mit Mopp. Und mit IHR."], ["norris", "Mrr."], ["filch", "Bronze, meine Süße. Das überlebt sogar die Weasleys."],
					["erzaehler", "Es steht im Hof, rechts neben dem Korridor. Morgens wirft es einen Schatten bis zum Tor."]])

# Tägliches: Tonne, Napf, Eulendreck
func spawn() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	if is_instance_valid(klecks):
		klecks.queue_free()
	if g.castle == null:
		return
	if hat("tonne") and not g.day_done.has("sc_tonne") and not g.dark_level:
		its.append(g.add_interact({ "pos": TONNE + Vector3(0.5, 0, 0.6), "r": 1.3, "who": "filch", "hold": 1.4, "extra": true, "label": "Mülltonne leeren", "sound": "clank", "cond": func(): return not g.day_done.has("sc_tonne"),
			"on_done": func():
				g.day_done["sc_tonne"] = 1
				var f: Array = [["Drei Stinkbomben. Unbenutzt! Verschwendung.", "drei Stinkbomben"], ["Ein Aufsatz über Mondkälber. Note: T. Ha.", "ein Aufsatz"], ["Ein halbes Sandwich. Noch warm.", "ein halbes Sandwich"], ["Percys Vertrauensschüler-Rede. Alle vierzig Seiten.", "vierzig Seiten Rede"], ["Ein Schüler. RAUS DA!", "ein Erstklässler"]].pick_random()
				g.bubble(g.filch, f[0], 3.2, 2.25)
				g.add_sickel(3, "Tonne geleert: " + f[1]) }))
	if hat("napf"):
		its.append(g.add_interact({ "pos": NAPF, "r": 1.0, "who": "cat", "hold": 1.0, "extra": true, "label": "Trinken", "cond": func(): return g.stamina < 0.9, "on_done": func():
			g.stamina = 1.0
			g.audio.play("schnurren", -4.0)
			g.ui.toast("Puste voll. Es schmeckt nach Silber.", 1.6) }))
	if hat("grammo") and is_instance_valid(platte):
		its.append(g.add_interact({ "pos": GRAMMO + Vector3(-0.6, 0, -0.55), "r": 1.1, "who": "filch", "extra": true, "immer": true, "label": "Grammophon", "on_done": func(): await _grammo() }))
	if hat("denkmal") and not g.dark_level and not g.day_done.has("sc_eule") and Wetter.wurf("eule%d-%d" % [int(g.chapter), g.day]) < 45 and kopf != Vector3.ZERO:
		_eule()

# ---------------- Grammophon ----------------
var platte: AudioStreamPlayer3D
var teller := false

func _grammo() -> void:
	var opts: Array = PLATTEN.map(func(p): return p[0])
	if g.ruf.wege.has("bl") and g._progress().has("urlaub"):
		opts.append("Meeresrauschen (Souvenir aus Klamm-on-Sea)")
	var meer: int = 3 if opts.size() > 3 else -1
	var tanz := -1
	if platte.playing:
		tanz = opts.size()
		opts.append("Tanzen. Mit dem Mopp." if not g.day_done.has("sc_tanz") else "Noch ein Tänzchen")
		opts.append("Ausmachen")
	var c: int = await g.choose("Grammophon", opts, "[i]Der Trichter hat eine Beule. Der Klang auch.[/i]")
	if c < 0:
		return
	if c == tanz:
		await _tanz()
		return
	if tanz >= 0 and c == opts.size() - 1:
		platte.stop()
		g.audio.play("click", -4.0, 0.7)
		return
	g.audio.play("click", -4.0, 0.9)
	platte.stream = load("res://audio/%s.wav" % ("meer" if c == meer else PLATTEN[c][1]))
	platte.pitch_scale = 1.0 if c == meer else float(PLATTEN[c][2])
	platte.play()

# Eine Runde Walzer: Filch, Mopp, Katze
func _tanz() -> void:
	var f = g.filch
	g.control_lock = true
	g.cat_pinned = true
	await g.ui.fade(1.0, 0.3)
	var mitte := Vector3(0.9, Annex.Y0, -61.9)
	g.place_actor(f, mitte + Vector3(0.45, 0.05, 0), 0.0)
	g.place_actor(g.cat, Vector3(-0.9, Annex.Y0 + 0.05, -60.7), 2.2)
	g.cine_begin()
	g.cine_shot(Vector3(-2.3, Annex.Y0 + 1.75, -59.8), Vector3(0.8, Annex.Y0 + 1.0, -62.0), 52.0)
	g.ui.fade(0.0, 0.5)
	f.mopping = true
	f.set_physics_process(true)
	var tt := 0.0
	while tt < 9.0 and not g.cine_skip and is_inside_tree():
		await g.get_tree().process_frame
		var d: float = minf(g.get_process_delta_time(), 0.05)
		tt += d
		var a := tt * 1.15
		f.mopping = true
		f.global_position = Vector3(mitte.x + cos(a) * 0.45, f.global_position.y, mitte.z + sin(a) * 0.45)
		f.yaw = -tt * 2.3
		f.model.rotation.y = f.yaw
	f.mopping = false
	if not is_inside_tree():
		return
	await g.say([["norris", "…"], ["filch", ["Das hast du nicht gesehen.", "Früher hab ich GEFÜHRT. Der Mopp führt besser.", "Eins, zwei, drei … eins, zwei … au. Knie."].pick_random()]])
	g.cine_end()
	g.cat_pinned = false
	g.set_camera_behind(f)
	if not g.day_done.has("sc_tanz"):
		g.day_done["sc_tanz"] = 1
		g.stamina = 1.0
		g.hp = minf(100.0, g.hp + 10.0)
		g.ui.toast("Ein bisschen leichter ums Herz. Und der Boden ist gewischt.", 2.6)

# Solange die Platte läuft und man in Hörweite ist, schweigt die übrige Musik
func _leiser(dt: float) -> void:
	if platte == null:
		return
	var nah: bool = platte.playing and g.active.global_position.distance_to(platte.global_position) < 11.0
	if nah or teller:
		var ziel: float = -60.0 if nah else g.audio.music_db
		g.audio.music.volume_db = move_toward(g.audio.music.volume_db, ziel, dt * 60.0)
		teller = nah or absf(g.audio.music.volume_db - ziel) > 0.1

func _eule() -> void:
	klecks = Node3D.new()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.86, 0.87, 0.82)
	m.roughness = 0.35
	for e in [[Vector3(0, 0.02, 0), Vector3(0.075, 0.016, 0.07)], [Vector3(0.03, -0.015, 0.075), Vector3(0.016, 0.05, 0.012)], [Vector3(-0.03, -0.005, 0.07), Vector3(0.012, 0.03, 0.01)]]:
		var s := MeshInstance3D.new()
		var sp := SphereMesh.new()
		sp.radius = 1.0
		sp.height = 2.0
		sp.radial_segments = 16
		sp.rings = 8
		s.mesh = sp
		s.scale = e[1]
		s.position = e[0]
		s.material_override = m
		klecks.add_child(s)
	add_child(klecks)
	klecks.global_position = kopf
	its.append(g.add_interact({ "pos": DENKMAL + Vector3(-0.2, 0, 1.3), "r": 1.4, "who": "filch", "hold": 1.8, "extra": true, "label": "Eulendreck vom Denkmal wischen", "sound": "mop", "on_done": func():
		g.day_done["sc_eule"] = 1
		if is_instance_valid(klecks):
			klecks.queue_free()
		g.bubble(g.filch, ["Von allen Köpfen in diesem Schloss.", "Potters Eule. Die hat GEZIELT.", "Halt still. … Ja, ich weiß, dass du stillhältst."].pick_random(), 3.2, 2.25)
		g.add_ansehen(1.0, "Das Denkmal glänzt") }))

func _process(dt: float) -> void:
	_leiser(dt)
	cd -= dt
	if cd > 0.0 or g == null or g.state != "play" or not da.has("denkmal") or g.crowd == null or g.ui.dialog_active or g.turnier_an:
		return
	cd = 1.0
	if g.active.global_position.distance_to(DENKMAL) > 8.0:
		return
	var best: Node3D = null
	var bd := 7.0
	for e in g.crowd.npcs:
		if is_instance_valid(e.npc) and e.npc.visible and e.npc.kind == "student" and e.npc.global_position.distance_to(DENKMAL) < bd:
			bd = e.npc.global_position.distance_to(DENKMAL)
			best = e.npc
	if best:
		cd = randf_range(35.0, 60.0)
		(best as Npc).say_bubble(SPRUECHE.pick_random(), 3.2)

# ---------------- Bauen ----------------
func _kasten(p: Vector3, s: Vector3, m: Material, bev := 0.02, eltern: Node3D = null) -> MeshInstance3D:
	var b := MeshInstance3D.new()
	b.mesh = HdMat.box(s, bev)
	b.material_override = m
	b.position = p
	(eltern if eltern else self).add_child(b)
	return b

func _text(eltern: Node3D, t: String, p: Vector3, gr: int, col: Color, px := 0.00115, kursiv := false) -> Label3D:
	var l := Label3D.new()
	l.text = t
	l.font = load("res://fonts/IMFellEnglish-Italic.woff" if kursiv else "res://fonts/IMFellEnglish.woff")
	l.font_size = gr
	l.pixel_size = px
	l.modulate = col
	l.outline_size = 0
	l.shaded = true
	l.double_sided = false
	l.position = p
	eltern.add_child(l)
	return l

func _fest(p: Vector3, b: Vector3) -> void:
	g.castle.add_box_collider({ "minX": p.x - b.x / 2, "maxX": p.x + b.x / 2, "minZ": p.z - b.z / 2, "maxZ": p.z + b.z / 2, "top": b.y, "bottom": 0.0 }, true, 5)

func _bauen(id: String) -> void:
	if g.castle == null or da.has(id):
		return
	da[id] = true
	var n := Node3D.new()
	add_child(n)
	match id:
		"matte":
			n.position = MATTE
			var m := HdMat.paint(Color(0.30, 0.21, 0.12), "hessian_230", 1.6, 1.0, 1.4)
			_kasten(Vector3(0, 0.014, 0), Vector3(2.5, 0.028, 1.2), m, 0.01, n)
			_kasten(Vector3(0, 0.012, 0), Vector3(2.62, 0.022, 1.32), HdMat.paint(Color(0.07, 0.05, 0.04), "hessian_230", 1.6, 1.0, 1.0), 0.01, n)
			_text(n, "SCHUHE ABTRETEN!\nBeide.", Vector3(0, 0.031, 0), 150, Color(0.04, 0.03, 0.025), 0.0014).rotation.x = -PI / 2
		"napf":
			n.position = NAPF
			var silber := StandardMaterial3D.new()
			silber.metallic = 1.0
			silber.albedo_color = Color(0.78, 0.79, 0.82)
			silber.roughness = 0.22
			var t := HdProps.make("Nachttopf", Vector3.ZERO, 0.6, { "scale": 0.9 })
			t.material_override = silber
			n.add_child(t)
			var ab := t.get_aabb()
			var w := MeshInstance3D.new()
			var cy := CylinderMesh.new()
			cy.top_radius = minf(ab.size.x, ab.size.z) * 0.36
			cy.bottom_radius = cy.top_radius * 0.9
			cy.height = 0.004
			w.mesh = cy
			var wm := StandardMaterial3D.new()
			wm.albedo_color = Color(0.05, 0.07, 0.08)
			wm.roughness = 0.03
			w.material_override = wm
			w.position.y = ab.size.y * 0.62
			n.add_child(w)
		"tonne":
			n.position = TONNE
			n.add_child(HdProps.make("Fass", Vector3.ZERO, 0.3))
			var h := HdProps.mesh("Fass").get_aabb()
			_kasten(Vector3(0, h.end.y * 0.58, h.end.z + 0.012), Vector3(0.52, 0.3, 0.024), HdProps.material("Holz_Hell"), 0.006, n)
			_text(n, "MÜLL.\nHIER. REIN.", Vector3(0, h.end.y * 0.58, h.end.z + 0.026), 92, Color(0.10, 0.03, 0.02))
			_fest(TONNE, Vector3(0.7, h.end.y, 0.7))
		"schild":
			n.position = SCHILD
			n.rotation.y = PI
			var holz: Material = HdProps.material("Holz_Dunkel")
			for x in [-0.62, 0.62]:
				_kasten(Vector3(x, 1.05, -0.04), Vector3(0.09, 2.1, 0.09), holz, 0.012, n)
			_kasten(Vector3(0, 1.42, 0.02), Vector3(1.5, 1.24, 0.05), HdProps.material("Holz_Hell"), 0.012, n)
			_text(n, "VERBOTEN", Vector3(0, 1.88, 0.048), 170, Color(0.45, 0.03, 0.02))
			_text(n, "Rennen · Zaubern · Frisbees mit Zähnen\nWasserbomben · Stinkbomben · Bomben\nLachen (laut) · Lachen (leise) · Grinsen\nauf den Rasen treten · den Rasen ansehen\nKröten ohne Leine · Weasleys (alle)", Vector3(0, 1.46, 0.048), 62, Color(0.08, 0.05, 0.03))
			_text(n, "Zuwiderhandlung wird mit Freude bestraft.  A. Filch", Vector3(0, 0.98, 0.048), 54, Color(0.08, 0.05, 0.03), 0.00115, true)
			_fest(SCHILD, Vector3(1.4, 2.1, 0.2))
		"grammo":
			n.position = GRAMMO
			n.add_child(HdProps.make("Nachttisch", Vector3.ZERO, PI + 0.7))
			var nh := HdProps.mesh("Nachttisch").get_aabb().end.y
			n.add_child(HdProps.make("Grammophon", Vector3(0, nh, 0), PI + 0.9, { "scale": 0.95 }))
			platte = AudioStreamPlayer3D.new()
			platte.bus = "Musik"
			platte.unit_size = 5.0
			platte.max_distance = 16.0
			platte.attenuation_filter_cutoff_hz = 3200.0
			platte.volume_db = -4.0
			platte.position = Vector3(0, nh + 0.3, 0)
			n.add_child(platte)
			g.castle.add_box_collider({ "minX": GRAMMO.x - 0.3, "maxX": GRAMMO.x + 0.3, "minZ": GRAMMO.z - 0.3, "maxZ": GRAMMO.z + 0.3, "top": Annex.Y0 + nh + 0.3, "bottom": Annex.Y0 }, true, 5)
		"banner":
			n.position = Vector3(0, 4.75, -25.2)
			_tuch(n)
		"denkmal":
			_denkmal(n)

# Banner quer über den Korridor: durchhängendes Tuch mit Falten
func _tuch(n: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const NX := 48
	const NY := 6
	var B := 5.6
	var H := 1.15
	for j in NY + 1:
		for i in NX + 1:
			var u := float(i) / NX
			var v := float(j) / NY
			var x := (u - 0.5) * B
			var durch := 0.42 * (1.0 - pow(2.0 * u - 1.0, 2.0))
			st.set_uv(Vector2(u * B, v * H))
			st.add_vertex(Vector3(x, -durch - v * H, sin(u * 21.0) * 0.022 * (0.4 + v) + sin(v * 3.0) * 0.03))
	for j in NY:
		for i in NX:
			var a := j * (NX + 1) + i
			for k in [a, a + 1, a + NX + 1, a + 1, a + NX + 2, a + NX + 1]:
				st.add_index(k)
	st.generate_normals()
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := HdMat.paint(Color(0.30, 0.035, 0.04), "velour_velvet", 1.0, 0.95, 0.8)
	m.uv1_triplanar = false
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	n.add_child(mi)
	for s in [1.0, -1.0]:            # von beiden Seiten lesbar
		var t := _text(n, "HAUSMEISTER DES JAHRES", Vector3(0, -0.93, 0.075 * s), 260, Color(0.80, 0.58, 0.22), 0.00148)
		var t2 := _text(n, "(jedes Jahr)", Vector3(0, -1.24, 0.085 * s), 130, Color(0.80, 0.58, 0.22), 0.00148, true)
		if s < 0.0:
			t.rotation.y = PI
			t2.rotation.y = PI

static func bronze() -> StandardMaterial3D:
	var m := HdMat.paint(Color(0.40, 0.25, 0.125), "rusty_metal_02", 1.4, 0.55, 0.25)
	m.metallic = 0.92
	m.uv1_triplanar = false
	return m

func _bronzieren(m: Node3D) -> void:
	var b := bronze()
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		mi.layers = 1
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i)
			var nm := src.resource_name if src else ""
			var mat: Material = b
			if nm in ["Haare", "Schnurr"] and src is StandardMaterial3D and (src as StandardMaterial3D).albedo_texture:
				var h := bronze()
				h.albedo_texture = (src as StandardMaterial3D).albedo_texture
				h.albedo_color = Color(0.9, 0.56, 0.28)
				h.normal_enabled = false
				h.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				h.alpha_scissor_threshold = 0.4
				h.cull_mode = BaseMaterial3D.CULL_DISABLED
				mat = h
			mi.set_surface_override_material(i, mat)

func _denkmal(n: Node3D) -> void:
	n.position = DENKMAL
	n.rotation.y = -0.35
	var stein := StandardMaterial3D.new()
	stein.albedo_texture = HdMat.tex("marble_01", "diff")
	stein.albedo_color = Color(0.62, 0.60, 0.56)
	stein.uv1_triplanar = true
	stein.uv1_scale = Vector3.ONE * 0.7
	stein.roughness = 0.5
	for e in [[Vector3(0, 0.1, 0), Vector3(1.7, 0.2, 1.7)], [Vector3(0, 0.27, 0), Vector3(1.45, 0.14, 1.45)], [Vector3(0, 0.75, 0), Vector3(1.2, 0.84, 1.2)], [Vector3(0, 1.23, 0), Vector3(1.4, 0.14, 1.4)]]:
		_kasten(e[0], e[1], stein, 0.02, n)
	_kasten(Vector3(0, 0.77, 0.61), Vector3(0.92, 0.56, 0.03), bronze(), 0.008, n)
	_text(n, "ARGUS FILCH", Vector3(0, 0.93, 0.628), 104, Color(0.93, 0.78, 0.48))
	_text(n, "Hausmeister", Vector3(0, 0.82, 0.628), 70, Color(0.93, 0.78, 0.48))
	_text(n, "ER HAT GEWISCHT.", Vector3(0, 0.66, 0.628), 74, Color(0.93, 0.78, 0.48))
	_text(n, "Anfassen verboten. Ansehen auf eigene Gefahr.", Vector3(0, 0.55, 0.628), 34, Color(0.93, 0.78, 0.48), 0.00115, true)
	_fest(DENKMAL, Vector3(1.5, 3.1, 1.5))
	# Filch in Wischhaltung, Mrs. Norris daneben – beide in der Bewegung eingefroren
	var auge: ShaderMaterial = CharMats.eye_mat
	var f := HD.filch()
	CharMats.eye_mat = auge
	_bronzieren(f)
	var ph := Node3D.new()
	ph.position = Vector3(-0.08, 1.3, -0.12)
	ph.scale = Vector3.ONE * 1.04
	n.add_child(ph)
	ph.add_child(f)
	var rig := RigHD.new(f, "filch")
	rig.mopping = true
	var mop := HD.mop()
	for mi: MeshInstance3D in mop.find_children("*", "MeshInstance3D", true, false):
		mi.layers = 1
		for i in mi.mesh.get_surface_count():
			mi.set_surface_override_material(i, bronze())
	f.add_child(mop)
	var k := HD.norris()
	_bronzieren(k)
	k.position = Vector3(0.44, 1.3, 0.30)
	k.rotation.y = 0.5
	n.add_child(k)
	var katze := CatHD.new(k)
	for q in 26:
		await g.get_tree().process_frame
		if not is_instance_valid(n) or not is_instance_valid(f):
			return
		rig.animate(0.0, 0.08, 0.12)
		mop.transform = rig.mop_xf
		katze.animate(0.0, 0.05, 0.0)
	f.process_mode = Node.PROCESS_MODE_DISABLED
	k.process_mode = Node.PROCESS_MODE_DISABLED
	var sk := f.find_child("Skeleton3D", true, false) as Skeleton3D
	if sk and sk.find_bone("head") >= 0:
		kopf = (sk.global_transform * sk.get_bone_global_pose(sk.find_bone("head"))).origin + Vector3(0, 0.22, 0)
	else:
		kopf = DENKMAL + Vector3(0, 3.1, 0)
	if its.is_empty() or not is_instance_valid(klecks):
		spawn()
