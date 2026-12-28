# Nebengeschichte „Der Spiegel“ (freie Zeit ab Jahr 1): hinter einer klemmenden Tür im Klassenflur steht unter einem Laken der Spiegel
# Nerhegeb. Er zeigt Filch das, was er sich am meisten wünscht: den elfjährigen Argus mit Umhang und Zauberstab. An drei verschiedenen
# Tagen hinsehen, beim dritten Mal sitzt Dumbledore hinten in der Bank. Belohnung: die Laterne hört auf „Lumos“ und braucht halb so viel Öl.
# Technik: eine zweite Kamera (Spiegel) schaut statt in den Raum auf eine Wunschbühne tief darunter; der Junge folgt dort Filchs Schritten.
# Spielstand in g.ruf.wege: "spiegel" (0 Laken hängt, 1 enthüllt, 2 und 3 je ein Besuch mehr, 4 fertig), "spiegel_tag".
class_name Nerhegeb
extends Node3D

const Y0 := Annex.Y0
const TUER := Vector3(297.5, 0.0, -29.94)
const REIN := Vector3(343.5, Y0, -18.8)
const GLAS := Vector3(343.5, 0.0, -8.5)
const DAVOR := Vector3(343.5, Y0, -10.7)
const VERS := Vector3(0, -460, 0)             # Versatz Raum → Wunschbühne

var g
var fr
var an
var rahmen: MeshInstance3D
var laken: MeshInstance3D
var haufen: MeshInstance3D
var bild: Spiegel
var wunsch: Node3D
var junge: Npc
var tanz: Array = []
var chef: Npc
var laeuft := false
var t := 0.0

# ---- fester Teil: Raum und Türen (von Klassen aufgerufen)
static func raum(a: Annex) -> void:
	var M := a.M
	a.shell("leer", M.wood, M.stone, M.wood_dark)
	a.leisten("leer", M.trim, M.wood_dark)
	a.raumlicht("leer", Color(0.24, 0.27, 0.36), 0.9, [[Vector3(343.5, 3.4, -11.6), 1.5, 7.5, Color(1.0, 0.82, 0.52)], [Vector3(340.6, 2.8, -15.0), 1.1, 7.0, Color(0.62, 0.74, 1.0)]])
	a.door_mesh(Vector3(343.5, 0, -19.94), 0.0, 1.3, 2.3, "treppen")
	a.sign_text("Klassenflur", Vector3(343.5, 2.95, -19.86), 0.0, 22)
	a.door_mesh(TUER, 0.0, 1.3, 2.3, "treppen")
	a.sign_text("Unbenutztes Klassenzimmer", TUER + Vector3(0, 2.95, 0.16), 0.0, 16)
	a.pr("Bogenfenster", Vector3(338.02, 1.45, -15.0), PI / 2, { "scale": 0.62 })
	# Pulte: an die Wände geschoben, eins auf dem anderen
	for e in [[339.0, -11.6, PI / 2, 0.0, 0], [339.0, -11.6, PI / 2, 0.80, 1], [339.1, -17.9, PI / 2 + 0.1, 0.0, 0], [347.9, -17.6, -PI / 2, 0.0, 0], [347.9, -16.2, -PI / 2 + 0.06, 0.0, 0], [347.9, -16.9, -PI / 2, 0.80, 1],
			[347.8, -14.6, -PI / 2 - 0.15, 0.0, 0], [345.4, -18.9, 0.05, 0.0, 0]]:
		var o: MeshInstance3D = a.pr("Schulpult_Alt", Vector3(e[0], e[3], e[1]), e[2])
		if e[4] == 1:                       # kopfüber obendrauf
			o.rotation = Vector3(PI, e[2], 0)
			o.position.y += 0.80
		else:
			var quer: bool = absf(sin(e[2])) > 0.7
			a.solid(e[0] - (0.5 if quer else 0.6), e[0] + (0.5 if quer else 0.6), e[1] - (0.6 if quer else 0.5), e[1] + (0.6 if quer else 0.5), 0.0, 0.8 if e[3] == 0.0 else 1.6, null)
	var pk: MeshInstance3D = a.pr("Papierkorb", Vector3(341.6, 0.33, -9.4), 0.4)
	pk.rotation.x = PI                      # umgedreht
	a.pr("Papierkorb", Vector3(346.6, 0, -9.2), 0.0)
	a.pr("Buch", Vector3(339.2, 0.79, -17.9), 0.5) if HdProps.has("Buch") else null
	a.solid(342.4, 344.6, -8.95, -8.0, 0.0, 3.0, null)
	a.labels.append(["Leeres Klassenzimmer", Vector2(343.5, -14.0), 11, 0.0, "leer"])

static func tueren(a: Annex) -> void:
	var offen := func(): return a.g.frei() and int(a.g.chapter) >= 4
	var d := a.add_door(TUER + Vector3(0, Y0, 0.75), "Unbenutztes Klassenzimmer", REIN, 0.0, offen)
	d.locked_msg = "Klemmt. Seit 1974. Dahinter ist sowieso nur Staub."
	a.add_door(Vector3(343.5, Y0, -19.25), "Zurück in den Flur", TUER + Vector3(0, Y0, 1.3), 0.0)

func setup(game, f) -> void:
	g = game
	fr = f
	an = f.annex
	name = "Nerhegeb"
	if an == null:
		return
	rahmen = HdProps.make("Nerhegeb", GLAS + Vector3(0, Y0, 0), PI)
	add_child(rahmen)
	laken = HdProps.make("Laken_Spiegel", GLAS + Vector3(0, Y0, 0), PI)
	add_child(laken)
	haufen = HdProps.make("Laken_Haufen", Vector3(341.9, Y0, -9.6), 0.7)
	add_child(haufen)
	an.sign_text("NERHEGEB Z REH NIE DREBAZ TILT NANIEDTH CIN", GLAS + Vector3(0, 0.317, -0.092), PI, 7)

func stufe() -> int:
	return int(g.ruf.wege.get("spiegel", 0)) if g.ruf else 0

func darf() -> bool:
	return an != null and g.frei() and int(g.chapter) >= 4

func heute_schon() -> bool:
	return int(g.ruf.wege.get("spiegel_tag", -99)) == int(g.day)

func liste() -> Array:
	if not darf():
		return []
	var n := stufe()
	return [{ "id": "spiegel", "title": "Das unbenutzte Klassenzimmer" if n == 0 else "Der Spiegel", "area": "annex", "status": "done" if n >= 4 else ("zu" if n > 0 and heute_schon() else "open"), "pay": "Etwas, das man nicht kaufen kann",
		"desc": ["Im Klassenflur, ganz hinten links, klemmt seit 1974 eine Tür. Heute klemmt sie nicht. Und der Staub davor ist WEG. Den hat keiner gewischt. Das wüsste ich.",
			"Hinter der klemmenden Tür steht ein Spiegel. Da war einer drin. Ein Junge. Noch einmal hinsehen. Nur um sicherzugehen.",
			"Der Spiegel lässt Filch nicht los. Morgen geht er wieder hin. Nur zum Abstauben. Sagt er.",
			"Eine Nacht noch. Dann ist Schluss. Bestimmt.",
			"Der Spiegel ist fort. Aber die Laterne geht jetzt an, wenn man es ihr sagt."][mini(n, 4)] + ("\n[i]Heute war er schon da. Morgen wieder.[/i]" if n in [1, 2, 3] and heute_schon() else ""), "spawn": Callable() }]

func spawn() -> void:
	if an == null:
		return
	var n := stufe()
	rahmen.visible = n < 4
	laken.visible = n == 0
	haufen.visible = n > 0
	if is_instance_valid(chef):
		chef.queue_free()
		chef = null
	if not darf():
		return
	fr._add({ "pos": DAVOR, "r": 1.9, "who": "filch", "hold": 0.7, "sound": "paper", "label": "Das Laken herunterziehen", "cond": func(): return stufe() == 0 and not laeuft, "on_done": _laken })
	fr._add({ "pos": DAVOR, "r": 1.9, "who": "filch", "immer": true, "label": "In den Spiegel sehen", "cond": func(): return stufe() in [1, 2, 3] and not laeuft, "on_done": _hinsehen })
	fr._add({ "pos": DAVOR, "r": 1.7, "who": "filch", "immer": true, "label": "Die leere Stelle ansehen", "cond": func(): return stufe() >= 4 and not laeuft, "on_done": func():
		g.bubble(g.filch, ["Vier Abdrücke im Staub. Die wische ich nicht weg.", "Er hatte einen Umhang an. Und er stand ihm.", "Lumos. … Doch. Geht noch."].pick_random(), 3.2, 2.25) })
	if n == 3 and not heute_schon():
		chef = g.make_npc("g_dumbledore", Vector3(341.0, Y0, -16.6), 0.35, "adult")
		chef.look_target = g.filch
		chef.look_range = 9.0

# ---------------- Bild im Spiegel ----------------
func _wunsch_an() -> void:
	if wunsch:
		return
	wunsch = Node3D.new()
	add_child(wunsch)
	wunsch.position = VERS + Vector3(0, Y0, 0)
	var p := func(n: String, o: Vector3, yaw := 0.0, w := {}) -> MeshInstance3D:
		var mi := HdProps.make(n, o, yaw, w)
		wunsch.add_child(mi)
		return mi
	an.deco(Vector3(343.5, -0.05, -16.0), Vector3(16, 0.1, 16), an.M.slab, wunsch)
	for x in [336.4, 350.6]:
		an.deco(Vector3(x, 2.8, -16.0), Vector3(0.3, 5.6, 16), an.M.stone, wunsch)
		an.deco(Vector3(x + (0.17 if x < 343.0 else -0.17), 0.55, -16.0), Vector3(0.06, 1.1, 16), an.M.wood_dark, wunsch)
	an.deco(Vector3(343.5, 2.8, -23.0), Vector3(15, 5.6, 0.3), an.M.stone, wunsch)
	an.deco(Vector3(343.5, 5.7, -16.0), Vector3(15, 0.2, 15), an.M.wood_dark, wunsch)
	# Wand auf der Spiegelseite: die Kamera schaut durch sie hindurch (Nahgrenze), aber Sonne kommt keine herein
	an.deco(Vector3(343.5, 2.8, -8.3), Vector3(15, 5.6, 0.2), an.M.stone, wunsch)
	for x in [339.6, 343.5, 347.4]:
		p.call("Bogenfenster", Vector3(x, 1.5, -22.84), 0.0, { "scale": 0.72 })
	for k in 4:
		p.call("Hallenbanner_" + "grhs"[k], Vector3(341.6 + k * 1.27, 5.2, -22.7), 0.0, { "scale": 0.36 })
	for l in [[Vector3(343.5, 3.6, -12.2), 1.7, 9.0], [Vector3(341.0, 3.4, -18.0), 1.7, 9.0], [Vector3(346.4, 3.4, -18.0), 1.7, 9.0], [Vector3(343.5, 1.8, -9.4), 0.35, 4.5]]:
		var ol := OmniLight3D.new()
		ol.position = l[0]
		ol.light_color = Color(1.0, 0.80, 0.50)
		ol.light_energy = l[1]
		ol.omni_range = l[2]
		wunsch.add_child(ol)
	var boden := func(_x, _z, _y): return 0.0        # Höhe innerhalb der Bühne (wunsch steht schon auf VERS)
	junge = _wer("n_argus", DAVOR, 0.0, boden)
	var stab := HdProps.make("Zauberstab", Vector3.ZERO)
	junge.in_hand(stab)
	var fu := OmniLight3D.new()
	fu.light_color = Color(0.85, 0.92, 1.0)
	fu.light_energy = 0.8
	fu.omni_range = 3.0
	fu.position = Vector3(0, HdProps.mesh("Zauberstab").get_aabb().end.y, 0)
	stab.add_child(fu)
	var fb := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.022
	sm.height = 0.044
	fb.mesh = sm
	var fm := StandardMaterial3D.new()
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.albedo_color = Color(0.95, 0.98, 1.0)
	fb.material_override = fm
	fb.position = fu.position
	stab.add_child(fb)
	_wer("mum", Vector3(344.25, Y0, -12.0), -0.15, boden)      # links neben dem Jungen, nicht hinter Filchs Kopf
	for e in [["fred", 340.4, -15.4], ["george", 346.6, -15.0]]:       # sie wischen. Freiwillig.
		_wer(e[0], Vector3(e[1], Y0, e[2]), 0.4 if e[1] < 343.0 else -0.4, boden).wischt(true)
	var ka := HD.norris()
	wunsch.add_child(ka)
	ka.position = Vector3(342.75, 0, -11.0)
	ka.rotation.y = 0.2
	# Besen, Eimer und Lappen tanzen von allein
	for e in [["Schulbesen", 0.0, 1.5], ["Eimer_Wasser", 2.1, 0.34], ["Schulbesen", 4.2, 1.5]]:
		var o := HdProps.make(e[0], Vector3.ZERO)
		var s: Vector3 = HdProps.size(e[0])
		o.scale = Vector3.ONE * float(e[2]) / maxf(0.01, maxf(s.x, maxf(s.y, s.z)))
		var k := Node3D.new()
		wunsch.add_child(k)
		k.add_child(o)
		if s.z > s.y or s.x > s.y:                      # liegt im Modell: aufstellen
			o.rotation = Vector3(-PI / 2, 0, 0) if s.z > s.x else Vector3(0, 0, PI / 2)
		tanz.append([k, float(e[1])])
	bild = Spiegel.bauen(self, [rahmen])
	bild.vp.size = Vector2i(720, 1100)
	bild.versatz = VERS
	bild.nah = 9.0
	var he: Environment = g.world_env.environment
	var e2 := Environment.new()
	e2.background_mode = Environment.BG_COLOR
	e2.background_color = Color(0.05, 0.04, 0.03)
	e2.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e2.ambient_light_color = Color(1.0, 0.84, 0.62)
	e2.ambient_light_energy = 0.4
	e2.tonemap_mode = he.tonemap_mode
	e2.tonemap_exposure = he.tonemap_exposure
	e2.tonemap_white = he.tonemap_white
	bild.eigen = e2

func _wer(datei: String, p: Vector3, yaw: float, boden: Callable) -> Npc:
	var n: Npc = g.make_npc(datei, p + VERS, yaw, "student" if datei != "mum" else "adult")
	n.reparent(wunsch)
	n.ground = boden
	n.set_solid(false)
	n.set_map("", false)
	n.geist = true
	return n

func _process(dt: float) -> void:
	if g == null or an == null or stufe() >= 4:
		return
	var nah: bool = g.filch.global_position.distance_to(DAVOR) < 14.0
	if nah and stufe() > 0:
		_wunsch_an()
	if wunsch == null:
		return
	wunsch.visible = nah
	if not nah:
		return
	t += dt
	# der Junge macht jeden Schritt mit
	if is_instance_valid(junge):
		var z: Vector3 = g.filch.global_position + VERS
		z.z = minf(z.z, -9.6)
		var d := Vector2(z.x - junge.global_position.x, z.z - junge.global_position.z).length()
		if d > 3.0:
			junge.global_position = z
		elif d > 0.22:
			junge.go([z], clampf(d * 4.0, 1.2, 5.0))
		elif junge.arrived():
			junge.face(g.filch.yaw)
	for e in tanz:
		var a: float = e[1] + t * 0.55
		(e[0] as Node3D).position = Vector3(343.5 + sin(a) * 2.6, 0.55 + 0.30 * sin(t * 2.1 + e[1]), -17.0 + cos(a) * 1.5)
		(e[0] as Node3D).rotation = Vector3(0.22 * sin(t * 1.7 + e[1]), a * 1.6, 0.25 * sin(t * 1.3 + e[1]))

# ---------------- Ablauf ----------------
func _film(an_: bool) -> void:
	laeuft = an_
	if an_:
		g.place_actor(g.filch, DAVOR, 0.0)
		g.cine_begin()
		g.cine_shot(Vector3(342.35, Y0 + 1.75, -13.4), Vector3(343.75, Y0 + 1.42, -8.5), 48.0)
	else:
		g.cine_end()
		g.camera_auf(g.filch.global_position, 0.0)

func _laken() -> void:
	_wunsch_an()
	_film(true)
	await g.say([["filch", "Ein Laken. Einfach so in die Gegend gehängt. Wer soll DAS wieder bügeln?"]])
	g.audio.play("whoosh", -6.0, 0.8)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(laken, "scale", Vector3(1.0, 0.06, 1.25), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(laken, "position", laken.position + Vector3(-0.8, 0, -0.7), 0.55)
	await tw.finished
	laken.visible = false
	haufen.visible = true
	g.ruf.wege["spiegel"] = 1
	await g.wait(0.9)
	await g.say([["filch", "Ein Spiegel. Und dreckig ist er auch. Na, den krieg ich schon wieder …"], ["filch", "… Moment."],
		["filch", "Da ist ein Junge drin."], ["filch", "He! Du! Raus da! Kein Zutritt für …"], ["filch", "Er macht alles nach. Den Kopf. Die Hand. Er hat … er hat einen Umhang an."]])
	g.cine_shot(Vector3(343.0, Y0 + 1.62, -11.9), Vector3(343.6, Y0 + 1.25, -8.5), 34.0)
	await g.say([["filch", "Und einen Zauberstab. Und der LEUCHTET."], ["filch", "So hab ich ausgesehen. Mit elf. Nur ohne das alles."]])
	g.ruf.wege["spiegel"] = 2
	g.ruf.wege["spiegel_tag"] = int(g.day)
	_film(false)
	g.ui.toast("Der Spiegel geht Filch nicht aus dem Kopf.\\n[font_size=18]Morgen noch einmal herkommen.[/font_size]".c_unescape(), 3.6)
	fr.refresh_day() if fr.has_method("refresh_day") else null

func _hinsehen() -> void:
	if heute_schon():
		g.bubble(g.filch, ["Er ist noch da. Er winkt. Oder winke ich?", "Fred und George wischen. FREIWILLIG. Ich glaub, ich träume.", "Der Besen kehrt von allein. Und der Lappen wringt sich SELBST aus.", "Schluss jetzt. Morgen wieder."].pick_random(), 3.0, 2.25)
		return
	_wunsch_an()
	_film(true)
	g.ruf.wege["spiegel_tag"] = int(g.day)
	if stufe() <= 2:
		await g.say([["filch", "Nur zum Abstauben. Ich bin nur zum Abstauben hier."], ["filch", "… Guten Abend, Argus."]])
		g.cine_shot(Vector3(343.9, Y0 + 1.7, -12.2), Vector3(343.1, Y0 + 1.3, -8.5), 36.0)
		await g.say([["filch", "Hinter ihm steht Mutter. Sie hat das gute Kleid an. Das vom Bahnsteig."], ["filch", "Sie ist stolz. So hat sie nie … So hat sie geguckt, wenn andere Kinder dran waren."],
			["filch", "Und der Besen tanzt. Von allein. Ein Wink, und der ganze Flur ist sauber."], ["filch", "… Wie spät ist es? Es wird ja schon HELL."]])
		g.ruf.wege["spiegel"] = 3
		_film(false)
		g.stamina = minf(g.stamina, 0.35)
		g.ui.toast("Filch hat vergessen, wie lange er schon hier steht.\\n[font_size=18]Mrs. Norris hat dreimal nach ihm gerufen. Morgen noch einmal. Ein letztes Mal.[/font_size]".c_unescape(), 4.2)
		return
	# dritter Besuch
	await g.say([["filch", "Guten Abend, Argus. Guten Abend, Mutter."]])
	g.cine_shot(Vector3(344.6, Y0 + 1.7, -12.6), Vector3(341.2, Y0 + 1.35, -16.6), 46.0)
	g.filch.yaw = PI - 0.4
	g.filch.model.rotation.y = g.filch.yaw
	await g.say([["dumbledore", "Zurück an der Arbeit, Argus?"], ["filch", "PROFESSOR! Ich … ich staube ab. Der Rahmen. Lauter Schnörkel."], ["dumbledore", "Seit drei Nächten. Ein gründlicher Mann."],
		["dumbledore", "Dieser Spiegel zeigt kein Gesicht. Er zeigt, was sich das Herz am meisten wünscht. Manche sind davor verhungert."], ["filch", "Und was sehen SIE da drin?"],
		["dumbledore", "Mich. Mit einem Paar dicker, wollener Socken. Man schenkt mir immer nur Bücher."]])
	var socke: bool = g.ruf.has_thing("socke") if g.ruf.has_method("has_thing") else false
	g.cine_shot(Vector3(342.35, Y0 + 1.75, -13.4), Vector3(343.75, Y0 + 1.42, -8.5), 48.0)
	g.filch.yaw = 0.0
	g.filch.model.rotation.y = 0.0
	await g.say([["dumbledore", "Morgen kommt er an einen anderen Ort. Ich bitte Sie, ihn nicht zu suchen."], ["filch", "Er kann zaubern, Professor. Der Junge. Er macht einfach „Lumos“, und es wird hell."],
		["dumbledore", "Dieser Junge hatte einen Zauberstab, Argus. Aber hat er je eine Katze aus dem Regen geholt? Es tut nicht gut, wenn man über Träumen das Leben vergisst."]])
	var w: int = await g.choose("Der Spiegel", ["Das Laken wieder drüberhängen", "Noch einen Blick. Einen einzigen."], "Der Junge hebt den Zauberstab. Er wartet.", false)
	if w == 1:
		g.cine_shot(Vector3(343.4, Y0 + 1.6, -11.4), Vector3(343.5, Y0 + 1.3, -8.5), 30.0)
		await g.wait(2.2)
		await g.say([["filch", "Mach's gut, Argus. Und wisch dir die Schuhe ab."]])
	else:
		await g.say([["filch", "Er hat ja MICH. Einer muss schließlich den Flur machen."]])
	await g.ui.fade(1.0, 0.6)
	g.ruf.wege["spiegel"] = 4
	rahmen.visible = false
	if bild:
		bild.queue_free()
		bild = null
	if wunsch:
		wunsch.queue_free()
		wunsch = null
		tanz.clear()
	g.filch.set_lantern_mode(1)
	await g.ui.fade(0.0, 0.6)
	g.cine_shot(Vector3(341.9, Y0 + 1.7, -8.9), Vector3(343.4, Y0 + 1.3, -11.4), 50.0)
	await g.say([["dumbledore", "Eines noch. Ihre Laterne. Darf ich? … So. Sagen Sie es ihr."], ["filch", "Was denn? … Ich kann nicht ZAUBERN, Professor. Das wissen Sie."], ["dumbledore", "Die Laterne weiß es nicht."], ["filch", "… Lumos?"]])
	g.filch.set_lantern_mode(0)
	g.audio.play("success", -10.0, 1.5)
	await g.wait(1.2)
	await g.say([["filch", "SIE GEHT! Haben Sie das GESEHEN?! Mrs. Norris! Mrs. NORRIS!"]])
	if socke:
		g.ruf.take_thing("socke")
		await g.say([["filch", "Professor? Hier. Eine Socke. Fundsache. Ist nur eine, aber sie ist dick."], ["dumbledore", "Argus … Ich weiß nicht, was ich sagen soll. Sie ist wundervoll."]])
		g.add_ansehen(6.0, "Dumbledore trägt eine Socke. Eine einzelne.")
	g.perks["lumos"] = true
	g.add_ansehen(5.0, "Dumbledore hält große Stücke auf seinen Hausmeister")
	g.erfolge.gib("spiegel")
	_film(false)
	if is_instance_valid(chef):
		chef.go([Vector3(343.5, Y0, -18.6)], 1.3)
		var c := chef
		chef = null
		get_tree().create_timer(3.2).timeout.connect(func():
			if is_instance_valid(c):
				c.queue_free())
	g.ui.toast("[b]Lumos![/b] Die Laterne hört jetzt auf Filch und braucht nur noch halb so viel Öl.", 4.6)
