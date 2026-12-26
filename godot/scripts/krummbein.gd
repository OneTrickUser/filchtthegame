# Krummbein (Jahr 3 bis 6, freies Spiel): Hermines Kater liegt im Korridor herum. Filch hätte ihn gern beschlagnahmt,
# Mrs. Norris fordert ihn zum Wettrennen durch Korridor und Hof heraus. Nach drei Siegen sind sie Freunde – auf Katzenart.
class_name Krummbein
extends Node3D

const TORE := [Vector3(-1.4, 0, -44), Vector3(1.4, 0, -31), Vector3(0, 0, -19.5), Vector3(-5.5, 0, -6.0), Vector3(-5.5, 0, 5.5), Vector3(-13.0, 0, 11.5),
	Vector3(-1.0, 0, 16.5), Vector3(15.6, 0, 11.0), Vector3(12.5, 0, -10.5), Vector3(0, 0, -19.5), Vector3(0, 0, -34)]
const START := Vector3(0.9, 0, -57.0)
const TEMPO := [5.5, 6.0, 6.45]
const PLATZ := [Vector3(2.2, 0, -33.8), Vector3(-2.2, 0, -46.2), Vector3(2.2, 0, -50.0), Vector3(-2.1, 0, -29.8)]

var g
var fr
var kat: Node3D
var an: CatHD
var its: Array = []
var yaw := 0.0
var v := 0.0
var pfad: Array = []
var ziel_v := 0.0
var rennen := false
var tor := 0                 # nächstes Tor von Mrs. Norris
var k_tor := 0               # nächstes Tor von Krummbein
var uhr := 0.0
var mk := {}
var ring: MeshInstance3D
var fertig_k := -1.0         # Zeit, zu der Krummbein im Ziel war

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Krummbein"

func siege() -> int:
	return int(g.ruf.wege.get("kb_siege", 0))

func da() -> bool:
	return int(g.chapter) >= 6 and int(g.chapter) <= 9 and g.story_done and not g.dark_level and g.castle != null and not (fr.vf and fr.vf.art == "flut")

func spawn() -> void:
	_weg()
	if not da():
		return
	kat = bauen()
	add_child(kat)
	an = CatHD.new(kat)
	var w := Wetter.wurf("kb%d-%d" % [int(g.chapter), g.day])
	kat.global_position = PLATZ[w % PLATZ.size()]
	yaw = -signf(kat.global_position.x) * PI / 2 + 0.5
	kat.rotation.y = yaw
	its.append(g.add_interact({ "pos": func(): return kat.global_position, "r": 1.5, "who": "cat", "extra": true, "immer": true, "label": "Krummbein herausfordern",
		"cond": func(): return not rennen and is_instance_valid(kat), "on_done": _fordern }))
	its.append(g.add_interact({ "pos": func(): return kat.global_position, "r": 1.5, "who": "filch", "extra": true, "immer": true, "label": "Kater ohne Leine!",
		"cond": func(): return not rennen and is_instance_valid(kat), "on_done": _filch }))
	# Freunde bringen sich etwas mit
	if siege() >= 3 and not g.day_done.has("kb_maus"):
		g.day_done["kb_maus"] = 1
		g.ruf.wege["maeuse"] = int(g.ruf.wege.get("maeuse", 0)) + 1
		if fr.jagd:
			fr.jagd.anwenden()
		g.ui.toast("Krummbein hat Mrs. Norris eine Maus vor die Bürotür gelegt.", 3.2)

func liste() -> Array:
	if not is_instance_valid(kat):
		return []
	var n := siege()
	var d := "Miss Grangers Kater. Rot, breit, krumme Beine, ein Gesicht wie gegen die Wand gelaufen. Nur für Mrs. Norris [Q]: hingehen und zum Wettrennen durch Korridor und Hof herausfordern."
	if g.ruf.wege.has("kb_zeit"):
		d += "\nSiege: %d · Bestzeit: %.1f Sekunden." % [n, float(g.ruf.wege.kb_zeit)]
	return [{ "id": "krummbein", "title": "Krummbein", "area": "castle", "status": "open", "pay": "4 bis 8 Sickel (ein Sieg am Tag)", "desc": d, "spawn": Callable() }]

# Mrs.-Norris-Modell als breiter roter Kater
static func bauen() -> Node3D:
	var m := HD.norris()
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		mi.layers = 1
		for i in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(i)
			var q := mi.mesh.surface_get_material(i)
			if q is StandardMaterial3D and q.resource_name == "Ohr":
				var ohr := q.duplicate() as StandardMaterial3D
				ohr.albedo_color = Color(0.62, 0.36, 0.22)
				mi.set_surface_override_material(i, ohr)
			while mat is ShaderMaterial and mat.shader.resource_path.ends_with("fur.gdshader"):
				mat.set_shader_parameter("col_a", Color(0.56, 0.35, 0.18))
				mat.set_shader_parameter("col_b", Color(0.36, 0.19, 0.085))
				mat.set_shader_parameter("col_light", Color(0.74, 0.60, 0.42))
				mat.set_shader_parameter("streifen", 0.35)
				mat.set_shader_parameter("fur_len", 0.030)
				mat = mat.next_pass
	m.scale = Vector3(1.32, 1.04, 1.02)
	var sk := m.find_child("Skeleton*", true, false) as Skeleton3D
	if sk:                      # plattes Gesicht
		sk.set_bone_pose_scale(sk.find_bone("head"), Vector3(1.0, 1.0, 1.0))
	return m

func _weg() -> void:
	if rennen:
		_ende_still()
	for i in its:
		g.remove_interact(i)
	its.clear()
	if is_instance_valid(kat):
		kat.queue_free()
	kat = null
	an = null

func _exit_tree() -> void:
	if rennen:
		_ende_still()

# ---------------- Filch ----------------
func _filch() -> void:
	var n := int(g.ruf.wege.get("kb_filch", 0))
	g.ruf.wege["kb_filch"] = n + 1
	_schau(g.filch.global_position)
	g.audio.play("meow", -6.0, 0.72)
	if n == 0:
		await g.say([["filch", "Ein KATER. Ohne Leine, ohne Marke, ohne NASE."], ["filch", "Besitzer: Granger, H. Verstoß gegen Paragraf siebzehn: Tiere im Korridor!"],
			["erzaehler", "Der Kater sieht erst Filch an. Dann Mrs. Norris. Dann wieder Filch."], ["filch", "DAS ist was VOLLKOMMEN anderes!"]])
	elif siege() >= 3:
		g.bubble(g.filch, ["Der kommt mir jeden Tag näher. Der riecht den Keks. … Da. Und jetzt HAU AB.", "Bring sie vor zehn nach Hause. Verstanden?!", "Wenn du ihr wehtust, mach ich aus dir einen Muff."].pick_random(), 3.4, 2.25)
	elif int(g.chapter) == 6 and n % 3 == 1:
		g.bubble(g.filch, "Was starrst du dem Weasley seine Ratte so an? Die ist zwölf Jahre alt. Ratten werden drei. … Moment.", 4.6, 2.25)
	else:
		g.bubble(g.filch, ["Du guckst mich an wie die McGonagall.", "Ich weiß, wo du wohnst. Gryffindorturm. Passwort weiß ich nicht. NOCH nicht.", "Rote Haare im ganzen Korridor. Zwei Weasleys oder ein Kater.", "Finger weg von meiner Süßen. Pfoten. PFOTEN weg."].pick_random(), 3.2, 2.25)

func _schau(p: Vector3) -> void:
	yaw = atan2(p.x - kat.global_position.x, p.z - kat.global_position.z)

# ---------------- Wettrennen ----------------
func _fordern() -> void:
	_schau(g.cat.global_position)
	g.audio.play("meow", -4.0, 0.72)
	if siege() == 0 and not g.ruf.wege.has("kb_da"):
		g.ruf.wege["kb_da"] = true
		await g.say([["norris", "Mrrau."], ["erzaehler", "Übersetzung: „Das ist MEIN Korridor, Dicker.“"], ["krummbein", "Mrrp."],
			["erzaehler", "Übersetzung: „Beweis es. Durch den Hof, um den Garten und zurück. Wer verliert, putzt sich vor Publikum.“"]])
	var c: int = await g.choose("Wettrennen gegen Krummbein?", ["Auf die Pfoten!"], "Elf Tore durch Korridor und Hof. Immer dem goldenen Pfeil nach.\nRennen mit Umschalt – die Puste reicht nicht für alles.")
	if c != 0 or not is_instance_valid(kat):
		return
	g.control_lock = true
	g.no_switch = true
	await g.ui.fade(1.0, 0.3)
	if not is_instance_valid(kat):
		g.control_lock = false
		g.no_switch = false
		await g.ui.fade(0.0, 0.2)
		return
	g.place_actor(g.cat, Vector3(-0.9, 0, START.z), 0.0)
	g.set_camera_behind(g.cat)
	kat.global_position = START
	yaw = 0.0
	rennen = true
	tor = 0
	k_tor = 0
	uhr = -1.0
	fertig_k = -1.0
	pfad.clear()
	g.stamina = 1.0
	_zeichen()
	await g.ui.fade(0.0, 0.3)
	for s in ["3", "2", "1"]:
		if not rennen:
			return
		g.ui.toast("[font_size=44][b]%s[/b][/font_size]" % s, 0.8)
		g.audio.play("click")
		await g.get_tree().create_timer(0.8).timeout
	if not rennen:
		return
	g.ui.toast("[font_size=44][b]MIAU![/b][/font_size]", 0.9)
	g.audio.play("meow", 0.0, 1.1)
	g.control_lock = false
	uhr = 0.0

func _zeichen() -> void:             # Pfeil und Ring am nächsten Tor
	if not mk.is_empty():
		g.remove_marker(mk)
	mk = g.add_marker(TORE[tor], 1.7)
	if not is_instance_valid(ring):
		ring = MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 1.12
		tm.outer_radius = 1.2
		tm.rings = 48
		tm.ring_segments = 6
		ring.mesh = tm
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(1.0, 0.78, 0.3, 0.75)
		ring.material_override = m
		ring.scale.y = 0.25
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(ring)
	ring.global_position = TORE[tor] + Vector3(0, g.ground_at(TORE[tor].x, TORE[tor].z, 1.0) + 0.06, 0)

func _process(dt: float) -> void:
	if g == null or not is_instance_valid(kat) or g.state != "play":
		return
	dt = minf(dt, 0.06)
	if rennen and uhr >= 0.0:
		_lauf(dt)
	elif not rennen:
		ziel_v = 0.0
	if not is_instance_valid(kat):
		return
	_bewegen(dt)

func _lauf(dt: float) -> void:
	uhr += dt
	var C: Actor = g.cat
	if g.active != C or uhr > 150.0 or absf(C.global_position.y) > 9.0 or C.global_position.distance_to(TORE[tor]) > 75.0:
		_ende_still()
		g.ui.toast("Rennen abgebrochen. Krummbein putzt sich demonstrativ.", 3.0)
		return
	var p: Vector3 = TORE[tor]
	if Vector2(C.global_position.x - p.x, C.global_position.z - p.z).length() < 1.75:
		tor += 1
		g.audio.play("click", -2.0, 1.0 + tor * 0.05)
		if tor >= TORE.size():
			_ziel()
			return
		_zeichen()
	# Krummbein: Grundtempo nach Siegen, Gummiband hält das Feld zusammen
	var vor := _strecke(k_tor, kat.global_position) - _strecke(tor, C.global_position)     # > 0: er liegt zurück
	ziel_v = TEMPO[mini(siege(), 2)] * clampf(1.0 + vor * 0.012, 0.86, 1.12)
	if k_tor < TORE.size():
		var z: Vector3 = TORE[k_tor]
		if Vector2(kat.global_position.x - z.x, kat.global_position.z - z.z).length() < 1.3:
			k_tor += 1
			pfad.clear()
			if k_tor >= TORE.size():
				fertig_k = uhr
				g.bubble(kat, "Mrrp.", 2.0, 0.8)
		elif pfad.is_empty():
			pfad = g.castle.find_path(kat.global_position, z)
			if pfad.is_empty():
				pfad = [z]
	else:
		ziel_v = 0.0
	g.ui.set_objective("[b]Tor %d von %d[/b] · %.1f s\n%s" % [tor + 1, TORE.size(), uhr, "Krummbein ist im Ziel!" if fertig_k >= 0.0 else ("Du führst" if vor > 0.4 else ("Krummbein führt" if vor < -0.4 else "Kopf an Kopf"))])

func _strecke(i: int, p: Vector3) -> float:       # Restweg
	if i >= TORE.size():
		return 0.0
	var s := Vector2(TORE[i].x - p.x, TORE[i].z - p.z).length()
	for k in range(i, TORE.size() - 1):
		s += (TORE[k + 1] - TORE[k]).length()
	return s

func _bewegen(dt: float) -> void:
	var soll := 0.0
	if ziel_v > 0.0 and not pfad.is_empty():
		var z: Vector3 = pfad[0]
		var d := Vector3(z.x - kat.global_position.x, 0, z.z - kat.global_position.z)
		if d.length() < 0.4:
			pfad.pop_front()
			soll = ziel_v
		else:
			soll = ziel_v
			yaw = lerp_angle(yaw, atan2(d.x, d.z), 1.0 - exp(-11.0 * dt))
			kat.global_position += d.normalized() * minf(v * dt, d.length())
	v = move_toward(v, soll, dt * 14.0)
	var y := Wege.boden(get_world_3d().direct_space_state, kat.global_position.x, kat.global_position.z, kat.global_position.y)
	if not is_nan(y):
		kat.global_position.y = lerpf(kat.global_position.y, y, 1.0 - exp(-14.0 * dt))
	kat.rotation.y = lerp_angle(kat.rotation.y, yaw, 1.0 - exp(-9.0 * dt))
	an.animate(v, dt, 0.0)

func _ende_still() -> void:
	rennen = false
	ziel_v = 0.0
	pfad.clear()
	g.no_switch = false
	g.control_lock = false
	if not mk.is_empty():
		g.remove_marker(mk)
		mk = {}
	if is_instance_valid(ring):
		ring.queue_free()
	ring = null
	g.ui.set_objective("")

func _ziel() -> void:
	var zeit := uhr
	var sieg := fertig_k < 0.0
	_ende_still()
	if not sieg:
		g.audio.play("fail")
		g.ui.toast("%.1f Sekunden. Krummbein war schneller." % zeit, 3.0)
		g.bubble(g.cat, "Mrrrr. (Der Boden war frisch gewischt.)", 3.0, 0.9)
		return
	var alt := float(g.ruf.wege.get("kb_zeit", 9999.0))
	if zeit < alt:
		g.ruf.wege["kb_zeit"] = snappedf(zeit, 0.1)
	g.audio.play("success")
	g.ui.toast("[b]Gewonnen![/b] %.1f Sekunden%s" % [zeit, " · neue Bestzeit" if zeit < alt and alt < 9000.0 else ""], 3.4)
	if g.day_done.has("kb_sieg"):
		return
	g.day_done["kb_sieg"] = 1
	var n := siege() + 1
	g.ruf.wege["kb_siege"] = n
	g.add_sickel([4, 6, 8][mini(n, 3) - 1], "Filch hatte auf dich gewettet")
	Zeugnis.plus(g, "katze", 1)
	if n == 1:
		g.bubble(g.filch, "DAS ist meine Katze! Habt ihr das GESEHEN?! Granger! Dein Teppich hat VERLOREN!", 4.0, 2.25)
	elif n == 2:
		g.bubble(kat, "Mrrp. (Glück. Reines Glück.)", 3.0, 0.9)
	elif n == 3:
		await g.get_tree().create_timer(2.6).timeout
		if not is_instance_valid(kat):
			return
		g.erfolge.gib("krummbein")
		await g.say([["krummbein", "Mrrp. Mrau."], ["erzaehler", "Übersetzung: „Du bist schnell. Für jemanden, der bei einem Menschen wohnt.“"], ["norris", "Mrr."],
			["erzaehler", "Übersetzung: „Er wohnt bei MIR.“"], ["krummbein", "…"], ["erzaehler", "Krummbein nickt. Das ist, unter Katzen, eine Hochzeit oder ein Waffenstillstand. Ab jetzt bringt er jeden Tag eine Maus."]])
