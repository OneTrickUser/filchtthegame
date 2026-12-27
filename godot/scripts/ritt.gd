# Zwei wilde Fahrten für den Einkaufstag: der Fahrende Ritter (Gleichgewicht halten, Kakao retten) und der Karren von Gringotts
# (in die Kurven lehnen, ducken). In beiden Fällen steht Filch still und die Welt fährt an ihm vorbei.
class_name Ritt
extends RefCounted

const KARREN := Vector3(0, -260, 0)

# Anzeige unten: Zeiger zwischen zwei roten Enden, darüber die Ansage
class Waage extends Control:
	var lage := 0.0
	var wert := 100.0
	var was := "Kakao"
	var ansage := ""
	var rot := false
	var hilfe := ""
	var font: Font
	var font_b: Font
	func _draw() -> void:
		var m := Vector2(size.x / 2.0, size.y - 88.0)
		var w := 260.0
		draw_rect(Rect2(m.x - w - 8, m.y - 15, w * 2 + 16, 30), Color(0.08, 0.06, 0.05, 0.78))
		for i in 26:
			var f := (i + 0.5) / 26.0 * 2.0 - 1.0
			var c := Color(0.42, 0.62, 0.30).lerp(Color(0.80, 0.18, 0.12), smoothstep(0.35, 0.95, absf(f)))
			draw_rect(Rect2(m.x + (f - 1.0 / 26.0) * w + 1.0, m.y - 9, w * 2 / 26.0 - 2.0, 18), Color(c, 0.85))
		var x := m.x + clampf(lage, -1.05, 1.05) * w
		draw_colored_polygon(PackedVector2Array([Vector2(x, m.y + 6), Vector2(x - 11, m.y - 24), Vector2(x + 11, m.y - 24)]), Color(0.98, 0.90, 0.68))
		draw_polyline(PackedVector2Array([Vector2(x, m.y + 6), Vector2(x - 11, m.y - 24), Vector2(x + 11, m.y - 24), Vector2(x, m.y + 6)]), Color(0.15, 0.10, 0.06), 2.0, true)
		draw_rect(Rect2(m.x - 120, m.y + 20, 240, 14), Color(0.08, 0.06, 0.05, 0.78))
		draw_rect(Rect2(m.x - 117, m.y + 23, 234.0 * clampf(wert / 100.0, 0, 1), 8), Color(0.55, 0.34, 0.20) if was == "Kakao" else Color(0.45, 0.66, 0.35))
		_text(font, Vector2(m.x - 134, m.y + 33), was, 18, Color(0.95, 0.90, 0.78), 1)
		_text(font, Vector2(m.x + 130, m.y + 33), "%d %%" % int(wert), 18, Color(0.95, 0.90, 0.78), -1)
		_text(font, Vector2(m.x, m.y + 62), hilfe, 17, Color(0.85, 0.80, 0.70), 0)
		if ansage != "":
			_text(font_b, Vector2(m.x, size.y * 0.24), ansage, 46, Color(1.0, 0.45, 0.30) if rot else Color(1.0, 0.92, 0.70), 0)
	func _text(f: Font, p: Vector2, t: String, gr: int, c: Color, seite: int) -> void:
		var b := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x
		var q := p - Vector2(b * (0.5 if seite == 0 else 1.0 if seite > 0 else 0.0), 0)
		draw_string_outline(f, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, 8, Color(0.08, 0.06, 0.04))
		draw_string(f, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, c)

var g
var gs: Gasse
var anz: Waage
var abbruch := false
var sturz := 0                 # wie oft umgefallen bzw. angestoßen
var _wurzel: Array = []

func _init(game) -> void:
	g = game
	gs = g.gasse

# Feste Kamera wie in einer Szene, aber E und Leertaste gehören dem Spieler (kein Überspringen), Esc macht Pause
func _anzeige(was: String, hilfe: String) -> void:
	g.cine_begin()
	g.in_cine = false
	g.ui.letterbox(false)
	anz = Waage.new()
	anz.font = g.ui.font_r
	anz.font_b = g.ui.font_b
	anz.was = was
	anz.hilfe = hilfe
	anz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.ui.full.add_child(anz)
	g.ui.full.move_child(anz, g.ui.hud.get_index() + 1)
	anz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _taste(a: String, alt: String) -> String:
	return g.ui.settings.name_von(a) if g.ui.settings else alt

static func lok(mi: MeshInstance3D) -> MeshInstance3D:
	for i in mi.mesh.get_surface_count():
		var m := mi.get_active_material(i)
		if m:
			mi.set_surface_override_material(i, HdMat.local(m))
	return mi

func _dt() -> float:
	return minf(g.get_process_delta_time(), 0.05)

func _bild() -> float:
	await g.get_tree().process_frame
	while g.get_tree().paused:
		await g.get_tree().process_frame
	return _dt()

func _weg() -> void:
	g.ui.subtitle("", "", 0.0)
	g.camera.current = true
	for n in _wurzel:
		if is_instance_valid(n):
			n.queue_free()
	_wurzel.clear()
	if is_instance_valid(anz):
		anz.queue_free()

# ---------------------------------------------------------------- Der Fahrende Ritter
# [Sekunde, Art, Stärke, Ansage]   Art: k = Kurve (Fliehkraft nach +/−), b = Bremse
const FAHRPLAN := [
	[4.0, "k", 0.9, "Links, zwo, drei!"], [8.5, "k", -1.0, "Und rechts!"], [13.5, "b", 0.0, "BREMSEN!"], [18.0, "k", 1.25, "Scharf links!"], [22.0, "k", -1.25, "Scharf rechts!"],
	[26.0, "k", 1.1, "Kreisverkehr!"], [28.4, "k", 1.1, "Noch mal!"], [32.5, "b", 0.0, "EINE KUH!"], [37.0, "k", -1.5, "Ernie, LINKS wäre—"], [41.0, "k", 1.5, "—das ANDERE Links!"], [45.5, "k", -1.2, "Birmingham!"], [49.5, "b", 0.0, "CHARING CROSS ROAD!"]]
const STAN := { 10.6: "Wir ham auch heiße Schokolade. Ham Sie ja schon. Noch.", 16.0: "Die Muggel? Die seh'n uns nich. Die hör'n ja auch nich richtig hin.", 24.0: "Sagen Se ma, sind Sie nich der mit der Katze?",
	30.2: "Madam Marsh wird immer schlecht hier. Heben Se die Füße.", 35.0: "Einmal is uns ein Haus in'n Weg gesprungen. Unverschämt.", 43.5: "Zahnbürste kost' zwei Sickel extra. Benutzt war se nur einma.", 47.8: "Festhalten, Meister! Ernie sieht schlecht ab hier." }

func bus() -> Dictionary:
	var o := Gasse.BUS
	var f: Actor = g.filch
	var k: Actor = g.cat
	var betten: Array = []
	for z in [-3.2, 1.25]:
		var b := lok(HdProps.make("Messingbett", o + Vector3(-0.74, 0, z)))
		gs.root.add_child(b)
		_wurzel.append(b)
		betten.append({ "n": b, "x": -0.74, "z": z, "z0": z, "vx": 0.0, "vz": 0.0 })
	var marsh: Npc = g.make_npc("w_magie", o + Vector3(-0.5, 0, 1.1), PI / 2, "adult")
	marsh.rig.sit = 1.0
	marsh.rig.seat_h = 0.58
	marsh.turn_body = false
	var stan: Npc = g.make_npc("w_stan", o + Vector3(0.62, 0, 2.7), PI + 0.2, "adult")
	stan.turn_body = false
	_wurzel.append_array([marsh, stan])
	var kron: Array = []
	for c in gs.root.get_children():
		if c.has_meta("kron"):
			kron.append(c)
	# draußen: Laternen und Bäume, die dem Bus aus dem Weg springen
	var aussen: Array = []
	for i in 16:
		var n := lok(HdProps.make("Laternenpfahl", Vector3.ZERO)) if i % 4 == 0 else HdPlants.make(["Baum_A", "Baum_B", "Tanne_A"][i % 3], Vector3.ZERO, i * 1.3)
		gs.root.add_child(n)
		_wurzel.append(n)
		if i % 4 == 0:
			var l := OmniLight3D.new()
			l.position.y = 3.0
			l.light_color = Color(1.0, 0.72, 0.4)
			l.light_energy = 2.4
			l.omni_range = 7.0
			n.add_child(l)
		aussen.append({ "n": n, "s": -1.0 if (i / 2) % 2 else 1.0, "x": 4.2 if i % 4 == 0 else 5.6 + (i % 3) * 1.2, "z": -40.0 + i * 5.0 })
	_wurzel.append(gs.box(o + Vector3(0, -1.55, 0), Vector3(90, 1.0, 120), HdMat.surf("grass", Color(0.10, 0.14, 0.06)), false))
	var tasse := HdProps.make("Teetasse", Vector3.ZERO, 0.0, {"scale": 1.25})
	g.place_actor(f, o + Vector3(0.1, 0.02, -0.9), 0.0)
	g.place_actor(k, o + Vector3(0.75, 0.02, -2.0), 0.2)
	f.carry(tasse, Vector3(0.0, 1.12, 0.36))
	_anzeige("Kakao", "[%s]/[%s] gegen die Kurve stemmen  ·  [%s] beim Bremsen festhalten" % [_taste("move_l", "A"), _taste("move_r", "D"), _taste("interact", "E")])
	var t := 0.0
	var i_ev := 0
	var kraft := 0.0
	var kraft_t := 0.0
	var lage := 0.0
	var v := 0.0
	var fall_t := 0.0
	var bremse := -1.0          # Restzeit bis zum Ruck
	var gehalten := 0.0
	var ruck := 0.0
	var tempo := 24.0
	var rausch: Array = STAN.keys()
	var motor := AudioStreamPlayer.new()
	motor.stream = load("res://audio/motor.wav")
	motor.volume_db = -14.0
	motor.pitch_scale = 0.7
	motor.bus = "Effekte"
	motor.finished.connect(motor.play)
	gs.root.add_child(motor)
	_wurzel.append(motor)
	motor.play()
	while t < 53.0 and not abbruch:
		var dt: float = await _bild()
		t += dt
		if i_ev < FAHRPLAN.size() and t >= FAHRPLAN[i_ev][0] - 1.1:
			var e: Array = FAHRPLAN[i_ev]
			i_ev += 1
			anz.ansage = e[3]
			anz.rot = e[1] == "b"
			g.audio.play("hupe" if e[1] == "b" else "click", -12.0, 0.8)
			stan.talking_until = stan.t + 1.0
			if e[1] == "b":
				bremse = 1.1
				gehalten = 0.0
			else:
				kraft = e[2]
				kraft_t = 2.9
		for z in rausch:
			if t >= z:
				g.ui.subtitle("Stan Shunpike", STAN[z], 3.6)
				rausch.erase(z)
				break
		kraft_t -= dt
		if kraft_t < 0.0 and bremse < 0.0:
			anz.ansage = ""
		var zug := kraft * smoothstep(1.8, 1.4, kraft_t) * smoothstep(0.0, 0.5, kraft_t)
		var ein := Input.get_action_strength("move_r") - Input.get_action_strength("move_l")
		var halt := Input.is_action_pressed("interact") or Input.is_action_pressed("sneak")
		if bremse > 0.0:
			bremse -= dt
			if halt:
				gehalten += dt
			if bremse <= 0.0:
				anz.ansage = ""
				ruck = 1.0
				g.audio.play("quietsch", -4.0, 0.6)
				if gehalten < 0.25 or not halt:
					_plumps(f, 16.0)
					fall_t = 0.9
				for b in betten:
					b.vz = 5.0
		ruck = maxf(0.0, ruck - dt * 0.8)
		tempo = lerpf(tempo, 24.0 - 21.0 * ruck, minf(1.0, dt * 6.0))
		if fall_t > 0.0:
			fall_t -= dt
			lage = lerpf(lage, 0.0, minf(1.0, dt * 4.0))
			v = 0.0
		else:
			# Fliehkraft drückt weg, Beine stemmen dagegen; wer schief steht, kippt weiter
			v += (zug * 3.7 + lage * 1.1 + ein * (2.0 if halt else 4.6) + sin(t * 2.3) * 0.35) * dt
			v *= exp(-dt * (3.4 if halt else 2.1))
			lage += v * dt
			if absf(lage) > 1.0:
				_plumps(f, 14.0)
				fall_t = 0.9
				lage = signf(lage)
			anz.wert = maxf(0.0, anz.wert - maxf(0.0, absf(lage) - 0.5) * 9.0 * dt)
		anz.lage = lage
		anz.queue_redraw()
		# Bild: Bus neigt sich, Betten rutschen, Leuchter pendeln, Bäume springen
		var neig := -zug * 0.055 + sin(t * 9.0) * 0.004
		f.global_position = o + Vector3(-0.05 + lage * 0.5, 0.02, -0.9 + (0.5 * sin(clampf(fall_t / 0.9, 0, 1) * PI) if ruck > 0.05 else 0.0))
		f.velocity = Vector3.ZERO
		f.model.rotation.z = -lage * 0.42 - signf(lage) * 0.5 * sin(clampf(fall_t / 0.9, 0, 1) * PI)
		f.model.rotation.x = ruck * 0.35 * (0.4 if gehalten > 0.25 else 1.0)
		for b in betten:
			b.vx += (zug * 5.0 - (b.x + 0.74) * 6.0) * dt
			b.vx *= exp(-dt * 1.6)
			b.x += b.vx * dt
			if b.x > 0.76 or b.x < -0.76:
				b.x = clampf(b.x, -0.76, 0.76)
				if absf(b.vx) > 1.0:
					g.audio.play("clank", -14.0, 0.8)
				b.vx *= -0.3
			b.vz += ((b.z0 - b.z) * 14.0) * dt
			b.vz *= exp(-dt * 3.0)
			b.z = clampf(b.z + b.vz * dt, b.z0 - 0.3, b.z0 + (0.55 if b.z0 < 0 else 0.5))
			b.n.position = o + Vector3(b.x, 0, b.z)
		marsh.position = o + Vector3(betten[1].x + 0.18, 0, betten[1].z - 0.1)
		for n in kron:
			n.rotation.z = lerpf(n.rotation.z, clampf(-zug * 0.8 + sin(t * 5.0 + n.position.z) * 0.08, -0.9, 0.9), minf(1.0, dt * 5.0))
			n.rotation.x = lerpf(n.rotation.x, -ruck * 0.9, minf(1.0, dt * 6.0))
		for a in aussen:
			a.z -= tempo * dt
			if a.z < -40.0:
				a.z += 80.0
			var spr := smoothstep(16.0, 5.0, a.z) * smoothstep(-24.0, -9.0, a.z)
			a.n.position = o + Vector3(a.s * (a.x - 2.4 + spr * 2.6), -1.0 + sin(clampf((16.0 - a.z) / 11.0, 0, 1) * PI) * 1.6, a.z)
			a.n.rotation.z = -a.s * sin(clampf((16.0 - a.z) / 11.0, 0, 1) * PI) * 0.35
		var cp := o + Vector3(0.45 - zug * 0.10, 1.72 + sin(t * 13.0) * 0.006, -3.9)
		g.cine_shot(cp, o + Vector3(0.0, 1.15 - ruck * 0.12, 1.2), 68.0 + ruck * 5.0)
		g.cine_cam.rotate_object_local(Vector3.BACK, neig * 1.6)
	var rest := int(anz.wert)
	f.model.rotation.z = 0.0
	f.model.rotation.x = 0.0
	var n2 := f.drop_carried()
	if n2:
		n2.queue_free()
	for n in kron:
		n.rotation = Vector3.ZERO
	g.audio.play("donner1", -8.0, 1.4)
	_weg()
	return { "kakao": rest, "sturz": sturz }

func _plumps(f: Actor, menge: float) -> void:
	sturz += 1
	anz.wert = maxf(0.0, anz.wert - menge)
	g.audio.play("splat", -8.0, 1.1)
	g.audio.play("clank", -10.0, 1.4)
	g.bubble(f, ["Uff!", "Mein KAKAO!", "Wer hat DEM den Führerschein gegeben?!", "Aua! Das war mein GUTES Knie!", "Ich will AUSSTEIGEN!"][mini(sturz - 1, 4)], 2.0)

# ---------------------------------------------------------------- Der Karren von Gringotts
var hoehle: Node3D
var kurve: Curve3D
var gleis_l := 0.0
const DUCK := [0.17, 0.33, 0.47, 0.60, 0.74, 0.91]          # Anteil der Strecke; der letzte ist der Drache

func _strecke() -> void:
	kurve = Curve3D.new()
	kurve.bake_interval = 0.5
	var r := RandomNumberGenerator.new()
	r.seed = 394
	var p := Vector3.ZERO
	var yaw := 0.0
	var dreh := [0.0, 0.0, 0.55, 0.6, -0.2, -0.75, -0.7, 0.1, 0.8, 0.8, 0.7, -0.5, -0.9, -0.3, 0.6, 0.0, -0.8, -0.8, -0.6, 0.9, 0.9, 0.2, -0.7, 0.6, 0.8, -0.4, -0.8, -0.2, 0.0, 0.0, 0.0]
	for i in dreh.size():
		var tan := Vector3(sin(yaw), -0.16 if i > 0 and i < 28 else 0.0, cos(yaw)) * 5.0
		kurve.add_point(p, -tan, tan)
		yaw += dreh[i]
		p += Vector3(sin(yaw - dreh[i] * 0.5), -0.22 if i > 0 and i < 27 else 0.0, cos(yaw - dreh[i] * 0.5)) * 15.0
	gleis_l = kurve.get_baked_length()

func _rahmen(d: float) -> Transform3D:
	var p := kurve.sample_baked(d, true)
	var q := kurve.sample_baked(minf(d + 0.6, gleis_l), true)
	var a := kurve.sample_baked(maxf(d - 0.6, 0.0), true)
	var vor := (q - a).normalized()
	var x := Vector3.UP.cross(vor).normalized()
	return Transform3D(Basis(x, vor.cross(x), vor), p)

func _kruemmung(d: float) -> float:
	var a := _rahmen(maxf(d - 2.5, 0.0)).basis.z
	var b := _rahmen(minf(d + 2.5, gleis_l)).basis.z
	return wrapf(atan2(b.x, b.z) - atan2(a.x, a.z), -PI, PI) / 5.0

# halbe Breite der Höhle an dieser Stelle und Höhe der Decke über dem Gleis
func _weite(d: float) -> float:
	var i := d / 3.0
	return 4.6 + 2.6 * (0.5 + 0.5 * sin(i * 0.23)) + 1.2 * sin(i * 0.61)

func _decke(d: float, x: float) -> float:
	var w := _weite(d)
	return 1.1 + 0.95 * w * sqrt(maxf(0.0, 1.0 - x * x / (w * w)))

func _hoehle_bauen() -> void:
	_strecke()
	hoehle = Node3D.new()
	gs.root.add_child(hoehle)
	_wurzel.append(hoehle)
	var r := RandomNumberGenerator.new()
	r.seed = 77
	# Felsschlauch um die Strecke
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ringe := int(gleis_l / 3.0)
	const N := 18
	var pts: Array = []
	for i in ringe + 1:
		var f := _rahmen(clampf(i * 3.0, 0.0, gleis_l))
		var x := Vector3(f.basis.x.x, 0, f.basis.x.z).normalized()
		var ring: Array = []
		var weit := _weite(i * 3.0)
		for k in N:
			var a := TAU * k / N
			var rr := weit * r.randf_range(0.84, 1.16)
			var y := sin(a) * rr * (0.95 if sin(a) > 0 else 1.9)
			ring.append(f.origin + x * cos(a) * rr + Vector3.UP * (y + 1.1))
		pts.append(ring)
	for i in ringe:
		for k in N:
			var k2 := (k + 1) % N
			for q in [pts[i][k], pts[i][k2], pts[i + 1][k], pts[i][k2], pts[i + 1][k2], pts[i + 1][k]]:
				st.set_smooth_group(0)
				st.add_vertex(q)
	st.index()
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var fels := HdMat.surf("rock", Color(0.21, 0.185, 0.165), {"local_space": true, "scale": 0.22, "normal_strength": 1.0, "rough_mul": 1.4})
	var dop := fels.duplicate() as ShaderMaterial
	mi.material_override = dop
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hoehle.add_child(mi)
	# Gleis auf Stelzen
	var gl: Array = []
	var pf: Array = []
	var d := 0.0
	while d < gleis_l:
		gl.append(_rahmen(d + 1.0))
		if int(d / 2.0) % 3 == 0:
			for s in [-0.55, 0.55]:
				var f := _rahmen(d + 1.0)
				pf.append(Transform3D(Basis(Vector3.UP, 0.1), f * Vector3(s, 0, 0) - Vector3.UP * 5.3))
		d += 2.0
	_menge("Gleisstueck", gl)
	var pm := MultiMesh.new()
	pm.transform_format = MultiMesh.TRANSFORM_3D
	pm.mesh = HdMat.box(Vector3(0.2, 10.0, 0.2), 0.02)
	pm.instance_count = pf.size()
	for i in pf.size():
		pm.set_instance_transform(i, pf[i])
	var pmi := MultiMeshInstance3D.new()
	pmi.multimesh = pm
	pmi.material_override = HdMat.surf("beam", Color(0.20, 0.13, 0.08), {"local_space": true})
	hoehle.add_child(pmi)
	# Tropfsteine an Decke und Wand
	for t in ["Tropfstein_A", "Tropfstein_B", "Tropfstein_C"]:
		var a: Array = []
		for k in 46:
			var stelle := r.randf_range(8.0, gleis_l - 6.0)
			var f := _rahmen(stelle)
			var s := r.randf_range(1.0, 2.1)
			var sx := (-1.0 if k % 2 else 1.0) * r.randf_range(2.0, 4.4)
			a.append(Transform3D(Basis(Vector3.RIGHT, PI + r.randf_range(-0.06, 0.06)) * Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * s), f * Vector3(sx, 0, 0) + Vector3.UP * (_decke(stelle, sx) + 0.7)))
		_menge(t, a)
	# Laternen am Gleis
	var l := 6.0
	var i := 0
	while l < gleis_l:
		var f := _rahmen(l)
		var s := -1.0 if i % 2 else 1.0
		var p := f * Vector3(s * 1.5, 0, 0)
		var n := lok(HdProps.make("Laterne_Arm", p + Vector3.UP * 1.6, atan2(-f.basis.x.x * s, -f.basis.x.z * s)))
		hoehle.add_child(n)
		var pfo := MeshInstance3D.new()
		pfo.mesh = HdMat.box(Vector3(0.16, 12.0, 0.16), 0.02)
		pfo.material_override = pmi.material_override
		pfo.position = p + Vector3(f.basis.x.x * s, 0, f.basis.x.z * s) * 0.1 - Vector3.UP * 4.0
		hoehle.add_child(pfo)
		var ol := OmniLight3D.new()
		ol.position = p + Vector3.UP * 1.9 - f.basis.x * s * 0.4
		ol.light_color = Color(1.0, 0.68, 0.36)
		ol.light_energy = 4.2
		ol.omni_range = 18.0
		ol.omni_attenuation = 1.3
		ol.distance_fade_enabled = true
		ol.distance_fade_begin = 45.0
		ol.distance_fade_length = 15.0
		hoehle.add_child(ol)
		l += 17.0
		i += 1
	# Hindernisse: tief hängende Steine über dem Gleis
	for k in DUCK.size() - 1:
		var f := _rahmen(DUCK[k] * gleis_l)
		for q in [[-0.95, 2.0, 0.0], [0.0, 1.62, 0.0], [1.0, 1.9, 0.0]]:
			q[2] = maxf(1.2, (_decke(DUCK[k] * gleis_l, q[0]) + 0.9 - q[1]) / 2.79)
			var n := lok(HdProps.make("Tropfstein_B", f * Vector3(q[0], q[1] + 2.79 * q[2], 0.0), 0.0, {"scale": q[2]}))
			n.rotation.x = PI
			hoehle.add_child(n)
	# Der Drache: glühende Augen und Feuer aus einer Seitenhöhle
	var f2 := _rahmen(DUCK[-1] * gleis_l)
	for s in [-0.28, 0.28]:
		var a := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.11
		sm.height = 0.22
		a.mesh = sm
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(1.0, 0.55, 0.12)
		m.emission_enabled = true
		m.emission = Color(1.0, 0.45, 0.1)
		m.emission_energy_multiplier = 3.0
		a.material_override = m
		a.position = f2 * Vector3(3.4, 2.7, 0.8 + s)
		hoehle.add_child(a)

func _menge(name: String, xf: Array) -> void:
	var mi := HdProps.viele(hoehle, name, xf, false)
	var me := mi.multimesh.mesh.duplicate() as Mesh
	for i in me.get_surface_count():
		me.surface_set_material(i, HdMat.local(me.surface_get_material(i)))
	mi.multimesh.mesh = me

func karren() -> Dictionary:
	_hoehle_bauen()
	var o := KARREN
	var wagen := HdProps.make("Lore", o)
	gs.root.add_child(wagen)
	_wurzel.append(wagen)
	var f: Actor = g.filch
	var k: Actor = g.cat
	f.setzen(o + Vector3(0, 0.12, -0.28), 0.0, 0.42)
	k.frozen = true
	var gr: Npc = g.make_npc("w_griphook", o + Vector3(0, 0.30, 0.52), 0.0, "adult")
	gr.ground = Callable()
	gr.turn_body = false
	_wurzel.append(gr)
	var lampe := OmniLight3D.new()
	lampe.position = o + Vector3(0.0, 1.8, 1.9)
	lampe.light_color = Color(1.0, 0.74, 0.42)
	lampe.light_energy = 1.8
	lampe.omni_range = 11.0
	gs.root.add_child(lampe)
	_wurzel.append(lampe)
	var glut := OmniLight3D.new()
	glut.light_color = Color(1.0, 0.42, 0.10)
	glut.light_energy = 0.0
	glut.omni_range = 16.0
	hoehle.add_child(glut)
	var f2 := _rahmen(DUCK[-1] * gleis_l)
	glut.position = f2 * Vector3(1.0, 1.8, 0.0)
	var flam := HdProps.holzfeuer(hoehle, f2 * Vector3(0.0, 1.0, 0.0), Vector2(2.6, 0.7), 2.6, 90)
	flam.emitting = false
	_anzeige("Magen", "[%s]/[%s] in die Kurve lehnen  ·  [%s] ducken" % [_taste("move_l", "A"), _taste("move_r", "D"), _taste("sneak", "Strg")])
	var d := 1.5
	var tempo := 2.0
	var kipp := 0.0
	var lehn := 0.0
	var duck := 0.0
	var i_d := 0
	var schreck := 0.0
	var t := 0.0
	var rad := AudioStreamPlayer.new()
	rad.stream = load("res://audio/wind.wav")
	rad.volume_db = -16.0
	rad.bus = "Effekte"
	rad.finished.connect(rad.play)
	gs.root.add_child(rad)
	_wurzel.append(rad)
	rad.play()
	var klack := 0.0
	var sprueche := { 3.0: ["filch", "Gibt es auch eine TREPPE?"], 8.0: ["grip", "Ein Tempo. Es gibt nur ein Tempo."], 15.0: ["filch", "Ich glaube, das Frühstück kommt zurück!"], 21.0: ["grip", "Bitte nicht in den Karren. Der ist geliehen."], 28.0: ["filch", "Wer WISCHT hier eigentlich?!"] }
	while d < gleis_l - 6.0 and not abbruch:
		var dt: float = await _bild()
		t += dt
		var ziel := 13.5 if d < gleis_l - 34.0 else 3.0
		tempo = lerpf(tempo, ziel, minf(1.0, dt * (0.6 if ziel > 5.0 else 1.4)))
		d += tempo * dt
		var kr := _kruemmung(d + 1.0)
		var zug := clampf(kr * tempo * 1.45, -1.35, 1.35)          # positiv: Kurve nach +x (links in Fahrtrichtung)
		var ein := Input.get_action_strength("move_l") - Input.get_action_strength("move_r")
		lehn = lerpf(lehn, ein, minf(1.0, dt * 6.0))
		kipp = lerpf(kipp, zug - lehn * 0.85, minf(1.0, dt * 4.0))
		anz.wert = maxf(0.0, anz.wert - maxf(0.0, absf(kipp) - 0.55) * 13.0 * dt)
		anz.lage = -kipp
		duck = lerpf(duck, 1.0 if Input.is_action_pressed("sneak") else 0.0, minf(1.0, dt * 10.0))
		anz.ansage = ""
		anz.rot = false
		if i_d < DUCK.size():
			var rest: float = DUCK[i_d] * gleis_l - d
			var drache := i_d == DUCK.size() - 1
			if rest < tempo * 1.35:
				anz.ansage = "DRACHE! DUCKEN!" if drache else "DUCKEN!"
				anz.rot = true
			if drache and rest < tempo * 1.0 and not flam.emitting:
				flam.emitting = true
				g.audio.play("roecheln", 0.0, 0.5)
				g.audio.play("zischen", -2.0, 0.6)
			if rest < 0.4:
				i_d += 1
				if duck < 0.6:
					sturz += 1
					anz.wert = maxf(0.0, anz.wert - 15.0)
					schreck = 1.0
					g.audio.play("clank" if not drache else "zischen", -2.0, 0.7)
					g.bubble(f, "Meine AUGENBRAUEN!" if drache else ["AUTSCH!", "Der war VORHIN nicht da!", "Mein Kopf!"].pick_random(), 2.2)
				else:
					g.audio.play("whoosh", -8.0, 1.2)
		glut.light_energy = lerpf(glut.light_energy, (9.0 + sin(t * 31.0) * 2.0) if flam.emitting and d < DUCK[-1] * gleis_l + 14.0 else 0.0, minf(1.0, dt * 7.0))
		if flam.emitting and d > DUCK[-1] * gleis_l + 14.0:
			flam.emitting = false
		if absf(kipp) > 0.8 and Engine.get_process_frames() % 9 == 0:
			g.audio.play("quietsch", -16.0, randf_range(1.3, 1.7))
		klack += tempo * dt
		if klack > 4.0:
			klack = 0.0
			g.audio.play("clank", -24.0, 0.6)
		for z in sprueche.keys():
			if t > z:
				g.ui.subtitle("Filch" if sprueche[z][0] == "filch" else "Griphook", sprueche[z][1], 3.2)
				sprueche.erase(z)
				break
		schreck = maxf(0.0, schreck - dt * 1.6)
		# Welt an den Karren holen
		var fr := _rahmen(d)
		var neig := Transform3D(Basis(Vector3.BACK, -kipp * 0.16), Vector3.ZERO)
		hoehle.global_transform = Transform3D(Basis.IDENTITY, o) * neig * fr.affine_inverse()
		f.global_position = o + Vector3(lehn * 0.10, 0.12 - duck * 0.30, -0.28)
		f.model.rotation.z = lehn * -0.28
		f.model.rotation.x = duck * 0.55
		k.global_position = o + Vector3(-0.26, 0.30, 0.12)
		k.velocity = Vector3.ZERO
		gr.position = o + Vector3(lehn * 0.05, 0.30, 0.52)
		anz.queue_redraw()
		var cp := o + Vector3(0.35 + kipp * 0.12, 2.05 - duck * 0.35 + sin(t * 17.0) * 0.008 * tempo / 10.0, -2.35)
		g.cine_shot(cp + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * 0.05 * schreck, o + Vector3(kr * 14.0, 0.85, 4.5), 70.0)
	var rest2 := int(anz.wert)
	f.model.rotation.z = 0.0
	f.model.rotation.x = 0.0
	f.aufstehen()
	k.frozen = false
	_weg()
	return { "magen": rest2, "sturz": sturz }
