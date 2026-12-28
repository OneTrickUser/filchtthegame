# Großputz unter der Falltür (Ende von Jahr 1, danach jederzeit im freien Spiel): Drei Kinder und ein Professor waren beim Stein der Weisen,
# und EINER muss hinterher sauber machen. Sechs Kammern: Teufelsschlinge (im Dunkeln in den Trog locken), fliegende Schlüssel (anklimpern und greifen),
# Riesenschach (Trümmer zu Figuren stapeln), schlafender Troll (wischen nur, wenn er schnarcht), Snapes sieben Flaschen (Logikrätsel, jedes Mal neu),
# Spiegelsaal (Professor Quirrell zusammenkehren). Fortschritt: ruf.wege.putz = { k: fertige Kammern }.
class_name Grossputz
extends Node3D

const Y0 := Annex.Y0
const RAUM := ["fall1", "fall2", "fall3", "fall4", "fall5", "fall6"]
const M := [Vector3(441.5, Y0, 0), Vector3(457.5, Y0, 0), Vector3(477, Y0, 0), Vector3(495.5, Y0, 0), Vector3(509.5, Y0, 0), Vector3(527, Y0, 0)]
const HALB := [5.5, 7.5, 9.0, 6.5, 4.5, 10.0]                # halbe Breite in x (Türen in West- und Ostwand)
const AUFGABE := ["Teufelsschlinge in den Trog locken", "Eigene Schlüssel einfangen", "Schachfiguren stapeln", "Um den Troll herum wischen", "Snapes Flaschen sortieren", "Im Spiegelsaal kehren"]
const TROG := Vector3(-0.4, 0, -4.2)
const KERN := Vector3(1.2, 0, 1.4)

var g
var fr
var an
var steht := false
var story := false               # läuft gerade als Teil der Geschichte
var gegangen := false
var t := 0.0
var its: Array = []
var laeuft := false              # Gespräch oder Szene

func setup(game, f) -> void:
	g = game
	fr = f
	an = f.annex
	name = "Grossputz"

func buch() -> Dictionary:
	if not g.ruf.wege.has("putz"):
		g.ruf.wege["putz"] = { "k": 0 }
	return g.ruf.wege["putz"]

func stand() -> int:
	return int(g.ruf.wege.get("putz", {}).get("k", 0)) if g.ruf else 0

func darf() -> bool:                                     # nach den Prüfungen von Jahr 1; später immer
	return an != null and g.frei() and (int(g.chapter) >= 5 or (int(g.chapter) == 4 and g.story_done))

func eingang() -> Vector3:
	return Verboten.AUSSEN + Vector3(2.0, 0, -0.2) if int(g.chapter) == 4 else Verboten.FALLTUER + Vector3(1.2, 0, -0.9)

func liste() -> Array:
	if not darf():
		return []
	var k := stand()
	return [{ "id": "putz", "title": "Großputz unter der Falltür" + ("" if k >= 6 else " (%d von 6)" % k), "area": "annex", "status": "done" if k >= 6 else "open", "pay": "40 Sickel und eine Keksdose",
		"desc": "Dritter Stock, hinter „Betreten verboten“. Drei Kinder und ein Professor waren beim Stein der Weisen, und aufgeräumt hat KEINER. Sechs Kammern warten: Schlinge, Schlüssel, Schach, Troll, Flaschen, Spiegel.\n" + ("[i]Alles sauber. Bis auf das, was in der Dose ist.[/i]" if k >= 6 else "[b]Als Nächstes:[/b] %s." % AUFGABE[k]), "spawn": Callable() }]

func spawn() -> void:                                    # jeden Tag: Tür zum Großputz und das Andenken im Büro
	for i in its:
		g.remove_interact(i)
	its.clear()
	if an == null:
		return
	if darf():
		its.append(g.add_interact({ "pos": eingang(), "r": 1.3, "who": "filch", "extra": true, "immer": true, "sound": "clank", "rang": -0.2, "label": func(): return "Unter die Falltür (Fluffy ist Gassi)" if int(g.chapter) == 4 else "Unter die Falltür (Großputz)", "on_done": _hinein }))
	if stand() >= 6 and not is_instance_valid(andenken):
		_andenken()

var andenken: Node3D
func _andenken() -> void:                                # Quirrell in der Dose, der Turban daneben: auf dem Regal im Büro
	andenken = Node3D.new()
	add_child(andenken)
	andenken.position = Vector3(-3.6, Y0 + HdProps.size("Aktenschrank").y, -62.4)
	andenken.add_child(HdProps.make("Turban_Leer", Vector3(0, 0, 0.6), 1.1))
	andenken.add_child(HdProps.make("Keksdose", Vector3.ZERO))
	andenken.add_child(HdProps.make("Keksdose_Deckel", Vector3(0, 0.128, 0)))

func _hinein() -> void:
	_bauen()
	await an.travel(M[0] + Vector3(-3.6, 0.05, 3.4), PI / 2)
	if not buch().has("da"):
		buch()["da"] = 1
		await g.say([["filch", "Drei Stockwerke runter, durch eine Falltür, auf eine PFLANZE. Und keiner hat eine LEITER erwähnt. Die hab ich selber mitgebracht."]])
	_ziel()

func _raus() -> void:
	gegangen = true
	g.ui.set_objective("")
	g.ui.messer_weg()
	_ablegen()
	await an.travel(Verboten.AUSSEN + Vector3(0, 0, -0.6) if int(g.chapter) == 4 else Verboten.FALLTUER + Vector3(1.2, 0.02, -1.2), PI)

func _ziel() -> void:
	var k := stand()
	if k >= 6:
		g.ui.set_objective("")
		return
	g.ui.set_objective("[b]%s[/b]  (Kammer %d von 6)\n[font_size=16]%s[/font_size]" % [AUFGABE[k], k + 1, [
		"Laterne aus (L): Im Dunkeln kriecht sie auf dich zu. Stell dich so, dass der Trog dazwischen ist. Im Trog: %d von 5." % im_trog,
		"In der Mitte mit dem Schlüsselbund klimpern, dann zupacken. Gefangen: %d von 5." % schl_n,
		"Bring jedes Bruchstück auf den richtigen Sockel, das unterste zuerst. Aufgestellt: %d von 3." % figuren_fertig(),
		"Wisch die Pfützen weg, solange er schnarcht. Hört er auf: [b]stillhalten[/b]. Noch %d." % _rest_schleim(),
		"Lies Snapes Zettel und trink die richtige Flasche: Eine lässt dich durch das schwarze Feuer.",
		"Kehr die Asche auf. Noch %d Haufen." % _rest_asche()][k]])

func _kammer_fertig(i: int) -> void:
	if stand() > i:
		return
	buch()["k"] = i + 1
	g.audio.play("success", -4.0)
	g.autosave()
	_ziel()

# ================================================================ Bauen
func _bauen() -> void:
	if steht:
		return
	steht = true
	for i in 6:
		an.shell(RAUM[i], an.M.slab_dark if i != 5 else an.M.slab, an.M.stone_dark if i < 5 else an.M.stone, an.M.stone_dark)
		an.leisten(RAUM[i], an.M.trim_dark, an.M.trim_dark)
		an.labels.append([["Teufelsschlinge", "Fliegende Schlüssel", "Das Schachbrett", "Der andere Troll", "Sieben Flaschen", "Der Spiegel"][i], Vector2(M[i].x, M[i].z), 13, 0.0, RAUM[i]])
		var x0: float = M[i].x - HALB[i]
		var x1: float = M[i].x + HALB[i]
		if i > 0:
			an.door_mesh(Vector3(x0 + 0.06, 0, 0), PI / 2, 1.4, 2.3, "kerker")
			g.add_interact({ "pos": Vector3(x0 + 0.8, Y0, 0), "r": 1.4, "who": "any", "extra": true, "immer": true, "sound": "door", "label": "Zurück: " + ["", "zur Schlinge", "zu den Schlüsseln", "zum Schachbrett", "zum Troll", "zu den Flaschen"][i], "on_done": func(): await _gehen(i - 1, M[i - 1] + Vector3(HALB[i - 1] - 1.1, 0.05, 0), -PI / 2) })
		if i < 5:
			an.door_mesh(Vector3(x1 - 0.06, 0, 0), -PI / 2, 1.4, 2.3, "kerker")
			g.add_interact({ "pos": Vector3(x1 - 0.8, Y0, 0), "r": 1.4, "who": "any", "extra": true, "immer": true, "sound": "door", "label": func(): return "Weiter" if stand() > i else "Weiter (erst: %s)" % AUFGABE[i], "on_done": func():
				if stand() <= i:
					g.audio.play("clank", -8.0, 1.4)
					g.bubble(g.filch, ["Erst die Pflanze. Sonst wächst die mir noch in den Flur.", "Zu. Der Schlüssel fliegt hier irgendwo herum. FLIEGT.", "Hier bleibt kein Stein auf dem … doch. Genau das. Stein auf Stein.", "Erst wischen. Ich geh doch nicht mit DEN Schuhen weiter.", "Feuer. Schwarzes. Das ist nicht mal WARM, das ist nur gemein."][i], 3.0, 2.25)
					return
				await _gehen(i + 1, M[i + 1] + Vector3(-HALB[i + 1] + 1.1, 0.05, 0), PI / 2) })
	_bau1()
	_bau2()
	_bau3()
	_bau4()
	_bau5()
	_bau6()

const ERST := [[], 
	[["filch", "Schlüssel. Mit FLÜGELN. Wer kommt auf SO was?"], ["norris", "Mrrau!"], ["filch", "Moment. MOMENT. Den da kenn ich. Das ist der von meiner Besenkammer! Seit 1974 such ich den! SIE HABEN MEINE SCHLÜSSEL VERHEXT!"]],
	[["filch", "Ein Schachbrett. So groß wie mein Büro. Größer. Und keiner hat die Figuren weggeräumt."], ["koenig", "Weggeräumt? WEGGERÄUMT?! Meine Dame hat einen WEASLEY niedergestreckt! Und dann zog der Knabe SCHACHMATT!"], ["filch", "Und wer räumt die Trümmer auf?"], ["koenig", "… Er hat einen starken Rücken. Dachte ich mir gleich."]],
	[["filch", "*schnüff* … Oh. OH. Das riecht wie die Jungentoilette im August."], ["norris", "Ffft."], ["filch", "Ein TROLL. Schon WIEDER ein Troll. Dieser hier schläft. Mit offenem Mund. Und es LÄUFT."], ["filch", "Der andere war wenigstens in meinem Kerker. Bei dem wusste ich, wo der Eimer steht."]],
	[["filch", "Ein Tisch. Sieben Flaschen. Und hinter mir brennt's. Lila."], ["snape", "(auf einem Zettel) „An den Putzdienst. Die Flaschen sind durcheinandergeraten. Schaffen Sie wenigstens DAS?“"], ["filch", "Der schreibt sogar schnippisch."]],
	[["filch", "Ende. Keine Tür mehr. Nur Säulen, ein Spiegel, und …"], ["filch", "WER HAT HIER GERAUCHT?!"], ["norris", "Mrrr …"], ["filch", "Das ist eine Menge Asche. Dose auf, Handfeger raus."]]]
func _aua(n: float, why: String) -> void:                # tut weh, wirft aber keinen um: hier unten findet ihn sonst niemand
	g.hurt(minf(n, maxf(0.5, (g.hp - 4.0) / 1.4)), why)

func _gehen(i: int, p: Vector3, yaw: float) -> void:
	_ablegen()
	g.ui.messer_weg()
	await an.travel(p, yaw)
	_ziel()
	if not buch().has("r%d" % i) and not (ERST[i] as Array).is_empty():
		buch()["r%d" % i] = 1
		if i == 2 and not g.ui.portraits.has("koenig"):
			await g.make_portraits([["koenig", "", 0.12, 0.46]])
		laeuft = true
		await g.say(ERST[i])
		laeuft = false
		if i == 4 and stand() == 4:
			g.ui.tip("Am Tisch: Zettel lesen und eine Flasche aussuchen. Die Hinweise stimmen alle. Bei jedem Besuch stehen sie anders.", 7.0)
		elif i == 3 and stand() == 3:
			g.ui.tip("Er schnarcht: wischen. Er [b]verstummt[/b]: Finger weg und stehen bleiben, bis er wieder schnarcht.", 7.0)

func _licht(p: Vector3, c: Color, e: float, r: float) -> OmniLight3D:
	var o := OmniLight3D.new()
	o.position = p
	o.light_color = c
	o.light_energy = e
	o.omni_range = r
	o.light_specular = 0.3
	add_child(o)
	return o

func _da(n: String, p: Vector3, yaw := 0.0, o := {}) -> MeshInstance3D:
	var mi := HdProps.make(n, p, yaw, o)
	add_child(mi)
	return mi

func _wand(i: int, x0: float, x1: float, z0: float, z1: float, h: float) -> void:
	g.castle.add_box_collider({ "minX": M[i].x + x0, "maxX": M[i].x + x1, "minZ": z0, "maxZ": z1, "top": Y0 + h, "bottom": Y0 }, true, 5)

# ================================================================ 1: Teufelsschlinge
var arme: Array = []             # { m, mi, anker, spitze, ruhe, ab, warte, lang, hell }
var im_trog := 0
var fessel := 0.0
var knaeuel: Array = []

func _bau1() -> void:
	an.raumlicht("fall1", Color(0.34, 0.41, 0.43), 0.85)
	_licht(M[0] + Vector3(-3.6, 8.0, 3.4), Color(0.75, 0.86, 1.0), 5.0, 14.0)            # Licht aus der offenen Falltür
	_licht(M[0] + Vector3(2.0, 3.0, -1.0), Color(0.45, 0.75, 0.55), 1.7, 9.0)
	var sp := SpotLight3D.new()
	add_child(sp)
	sp.look_at_from_position(M[0] + Vector3(-3.6, 12.4, 3.4), M[0] + Vector3(-3.0, 0, 3.0))
	sp.light_color = Color(0.80, 0.88, 1.0)
	sp.light_energy = 9.0
	sp.spot_range = 15.0
	sp.spot_angle = 16.0
	sp.shadow_enabled = true
	var L := Vector3(M[0].x - HALB[0] + 0.16, 0, M[0].z + 3.4)                           # Leiter an der Westwand
	for s in [-0.27, 0.27]:
		an.deco(L + Vector3(0, 6.5, s), Vector3(0.09, 13.0, 0.07), an.M.wood)
	for i in 31:
		an.deco(L + Vector3(0, 0.4 + i * 0.4, 0), Vector3(0.06, 0.045, 0.52), an.M.wood)
	g.add_interact({ "pos": M[0] + Vector3(-HALB[0] + 0.9, 0, 3.4), "r": 1.2, "who": "any", "extra": true, "immer": true, "label": "Die Leiter hinauf", "on_done": _raus })
	an.torch(Vector3(M[0].x + HALB[0] - 0.3, 2.1, -2.2), true, -1.0)
	_da("Schlingentrog", M[0] + TROG, 0.0, { "scale": 1.15 })
	_wand(0, TROG.x - 1.1, TROG.x + 1.1, TROG.z - 0.85, TROG.z + 0.85, 0.85)
	an.sign_text("P. Sprout – bitte zurück!", Vector3(M[0].x + TROG.x, 0.42, TROG.z + 0.775), 0.0, 20)
	for q in [["Giesskanne", Vector3(1.7, 0, -4.6), 0.7, 1.0], ["Erdsack", Vector3(2.5, 0, -5.0), 0.2, 1.1], ["Farn_Gross", Vector3(-4.6, 0, -4.9), 0.0, 0.9], ["Farn_Gross", Vector3(4.6, 0, 5.2), 1.0, 0.8], ["Leuchtpilze", Vector3(4.5, 0, -4.7), 0.4, 1.0], ["Leuchtpilze", Vector3(-4.7, 0, -0.6), 1.9, 0.9]]:
		_da(q[0], M[0] + q[1], q[2], { "scale": q[3] })
	knaeuel = [_da("Rankenknaeuel_A", M[0] + KERN, 0.4), _da("Rankenknaeuel_B", M[0] + KERN + Vector3(1.5, 0, 1.6), 2.0), _da("Rankenknaeuel_B", M[0] + KERN + Vector3(-1.5, 0, 1.5), 4.0, { "scale": 0.85 })]
	var fertig := stand() > 0
	im_trog = 5 if fertig else 0
	var sl := Gewaechshaus.schlauch()
	for i in 5:
		var w := PI * 0.95 + TAU * i / 5.0
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/schlinge.gdshader")
		m.set_shader_parameter("rinde_n", HdMat.tex("bark_brown_02", "nor_gl"))
		m.set_shader_parameter("versatz", i * 2.3)
		m.set_shader_parameter("dicke", 0.10 - 0.008 * i)
		var mi := MeshInstance3D.new()
		mi.mesh = sl
		mi.material_override = m
		mi.custom_aabb = AABB(Vector3(-7, -1, -7), Vector3(14, 6, 14))
		add_child(mi)
		mi.position = M[0]
		var ruhe := KERN + Vector3(cos(w) * 2.3, 0.05, sin(w) * 2.3)
		ruhe.x = clampf(ruhe.x, -4.6, 4.6)
		ruhe.z = clampf(ruhe.z, -5.0, 5.2)
		arme.append({ "m": m, "mi": mi, "anker": KERN + Vector3(cos(w) * 0.5, 0.35, sin(w) * 0.5), "spitze": ruhe, "ruhe": ruhe, "ab": fertig, "warte": 1.0 + 2.6 * i, "lang": 1.0, "hell": 0.0 })
	if fertig:
		_topf_zu()
	else:
		for a in arme:
			_ranke(a)

func _topf_zu() -> void:                                 # die ganze Pflanze sitzt im Trog
	for k in knaeuel:
		k.visible = false
	knaeuel[1].visible = true
	knaeuel[1].position = M[0] + TROG + Vector3(0, 0.62, 0)
	knaeuel[1].scale = Vector3(0.95, 1.5, 0.75)
	for a in arme:
		a.mi.visible = false

func _ranke(a: Dictionary) -> void:
	var p: Vector3 = a.anker
	var sp: Vector3 = a.spitze
	var fl := Vector2(sp.x - p.x, sp.z - p.z).length()
	var m: ShaderMaterial = a.m
	m.set_shader_parameter("a", p - Vector3(0, 0.15, 0))
	m.set_shader_parameter("b", p + Vector3((sp.x - p.x) * 0.12, 0.45 + 0.12 * fl, (sp.z - p.z) * 0.12))
	m.set_shader_parameter("c", Vector3(lerpf(p.x, sp.x, 0.55), 0.10 if not a.ab else 0.9, lerpf(p.z, sp.z, 0.55)))
	m.set_shader_parameter("d", sp + Vector3(0, 0.03, 0))
	m.set_shader_parameter("hell", a.hell)

func _hell(p: Vector3) -> bool:                          # leuchtet Filchs Laterne dorthin?
	if g.filch.lantern_mode != 0:
		return false
	var d: Vector3 = p - (g.filch.global_position - M[0])
	d.y = 0.0
	var vor := Vector3(sin(g.filch.model.rotation.y), 0, cos(g.filch.model.rotation.y))
	return d.length() < 1.6 or (d.length() < 4.0 and vor.dot(d.normalized()) > 0.4)

func _tick1(dt: float) -> void:
	if stand() > 0 or laeuft:
		return
	var f: Vector3 = g.filch.global_position - M[0]
	var haelt := false
	for a in arme:
		if a.ab:
			continue
		var sp: Vector3 = a.spitze
		var ziel: Vector3 = a.ruhe
		var tempo := 0.5
		var hell := _hell(sp) or _hell((a.anker as Vector3).lerp(sp, 0.7))
		a.warte = maxf(0.0, float(a.warte) - dt)
		if hell:
			ziel = a.anker
			tempo = 2.2
		elif float(a.warte) <= 0.0 and Vector2(f.x - KERN.x, f.z - KERN.z).length() < 7.6 and g.active == g.filch:
			ziel = Vector3(f.x, 0.05, f.z)
			tempo = 1.05 * g.schwer(0.8, 1.3)
		a.hell = move_toward(a.hell, 1.0 if hell else 0.0, dt * 3.0)
		sp = sp.move_toward(Vector3(ziel.x, sp.y, ziel.z), tempo * dt)
		for b in arme:                                          # nicht alle auf einem Haufen
			if b != a and not b.ab and Vector2(sp.x - b.spitze.x, sp.z - b.spitze.z).length() < 0.35:
				sp += Vector3(sp.x - b.spitze.x, 0, sp.z - b.spitze.z).normalized() * dt * 0.5
		var td := Vector2(sp.x - TROG.x, sp.z - TROG.z)
		if absf(td.x) < 1.25 and absf(td.y) < 1.0:              # am Trog angekommen: hinein mit ihr
			a.ab = true
			im_trog += 1
			a.spitze = TROG + Vector3(clampf(td.x, -0.7, 0.7), 0.75, 0)
			_ranke(a)
			g.audio.play("schlupp", -3.0, 0.75)
			g.bubble(g.filch, ["Hinein. Brav. Und die anderen auch.", "Zwei. Riecht nach Erde, hält sich für zu Hause.", "Drei. Im Dunkeln seid ihr alle mutig.", "Vier. Eine noch. Die dicke. Natürlich.", "FÜNF!"][clampi(im_trog - 1, 0, 4)], 2.4, 2.25)
			_ziel()
			if im_trog == 5:
				_schlinge_zu()
			continue
		var rest := Vector2(sp.x - a.anker.x, sp.z - a.anker.z).length()
		a.lang = clampf(rest / 1.4, 0.0, 1.0)
		sp.y = lerpf(0.4, 0.05, clampf(rest / 0.9, 0.0, 1.0))
		a.spitze = sp
		(a.m as ShaderMaterial).set_shader_parameter("lang", clampf(0.15 + float(a.lang), 0.0, 1.0))
		_ranke(a)
		if hell and randf() < dt * 1.2:
			g.audio.play("zischen", -18.0, randf_range(1.2, 1.5))
		if not hell and float(a.warte) <= 0.0 and g.active == g.filch and Vector2(sp.x - f.x, sp.z - f.z).length() < 0.34:
			haelt = true
	if haelt:
		if fessel <= 0.0:
			g.audio.play("quietsch", -10.0, 0.6)
			g.ui.toast("Sie hat dich! Laterne an (L)!", 1.8)
		fessel += dt
		if fessel > 2.8:
			fessel = 0.0
			for a in arme:
				a.warte = 4.0
			_aua(6.0, "Gewürgt")
			g.bubble(g.filch, ["LOSLASSEN! Ich bin kein Spalier!", "Nicht am HALS! Da ist mein SCHAL!", "Ich hab Schüler, die würgen fester! … Fast."].pick_random(), 2.6, 2.25)
	else:
		fessel = maxf(0.0, fessel - dt)

func _schlinge_zu() -> void:
	laeuft = true
	await g.wait(0.8)
	g.audio.play("schlupp", 0.0, 0.5)
	var tw := create_tween().set_parallel(true)
	for k in knaeuel:
		tw.tween_property(k, "position", M[0] + TROG + Vector3(0, 0.55, 0), 1.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tw.tween_property(k, "scale", Vector3(0.7, 0.9, 0.55), 1.3)
	await tw.finished
	_topf_zu()
	await g.say([["filch", "Drin. Lichtscheu, feucht und fasst einen ungefragt an. Wie ein Drittklässler."], ["norris", "Mrr."], ["filch", "Und jetzt weiter. Da vorne flattert was."]])
	laeuft = false
	_kammer_fertig(0)

# ================================================================ 2: Fliegende Schlüssel
const SCHLUESSEL := [["Schluessel_A", "BESENKAMMER! Seit 1974! Ich hab die Tür AUFGEBROCHEN deinetwegen!"], ["Schluessel_C", "Schreibtisch, zweite Schublade. Da ist mein BUTTERBROT drin! … Von 1981."], ["Schluessel_A", "Mein Fahrradschloss! … Ich hatte nie ein Fahrrad. Wem gehört der?!"],
	["Schluessel_B", "Kerker, Zelle drei! Da war doch noch … ach du Schreck. Egal."], ["Schluessel_B", "Der große alte. Mit geknicktem Flügel. DAS ist der für die Tür. Den hatte neulich schon einer in den Fingern."]]
var schwarm: Array = []          # MultiMeshes [Körper, Flügel, Phasen]
var schl_n := 0
var schl: Node3D                 # der Schlüssel, der gerade herunterkommt
var schl_t := 0.0
var schl_weg := 0.0
var schl_l: OmniLight3D
var schl_dauer := 8.0

func _bau2() -> void:
	an.raumlicht("fall2", Color(0.46, 0.46, 0.52), 1.25)
	_licht(M[1] + Vector3(0, 6.0, 0), Color(0.80, 0.88, 1.0), 5.5, 16.0)
	_licht(M[1] + Vector3(4.0, 3.0, 4.0), Color(1.0, 0.78, 0.5), 2.6, 11.0)
	for q in [[-7.2, -5.0, 1.0], [-7.2, 5.0, 1.0], [7.2, -5.0, -1.0], [7.2, 5.0, -1.0]]:
		an.torch(Vector3(M[1].x + q[0], 2.6, q[1]), q[0] < 0 and q[1] < 0, q[2])
	for q in [Vector3(-4.6, 0, -6.4), Vector3(4.6, 0, -6.4), Vector3(-4.6, 0, 6.4), Vector3(4.6, 0, 6.4)]:
		_da("Saeule", M[1] + q, 0.0, { "size": Vector3(1.1, 9.5, 1.1) })
		_wand(1, q.x - 0.45, q.x + 0.45, q.z - 0.45, q.z + 0.45, 9.0)
	_da("Riesenschloss", M[1] + Vector3(HALB[1] - 0.17, 1.15, -1.35), -PI / 2, { "scale": 1.25 })
	for q in [["Schulbesen", Vector3(5.6, 0.05, 3.0), Vector3(0, 0.7, 0)], ["Schulbesen", Vector3(5.0, 0.05, 3.9), Vector3(0, 2.1, 0)], ["Schulbesen", Vector3(-1.4, 0.05, 4.6), Vector3(0, 1.4, 0)]]:
		var o := _da(q[0], M[1] + q[1], 0.0)
		o.rotation = q[2]
		var a := o.mesh.get_aabb().size
		if a.y > a.x and a.y > a.z:                          # hingeworfen, nicht hingestellt
			o.rotation = Vector3(PI / 2, (q[2] as Vector3).y, 0)
	var r := RandomNumberGenerator.new()
	r.seed = 7
	for v in 3:
		var n: String = ["Schluessel_A", "Schluessel_B", "Schluessel_C"][v]
		var ph: Array = []
		for i in 30:
			ph.append([r.randf() * TAU, r.randf_range(2.2, 6.4), r.randf_range(4.2, 8.4), r.randf_range(0.35, 0.8) * (1 if r.randf() < 0.65 else -1), r.randf() * TAU, r.randf_range(0.9, 1.4)])
		var kk: Array = []
		for flug in 2:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_custom_data = true
			mm.mesh = HdProps.mesh(n) if flug == 0 else HdProps.mesh("Schluessel_Fluegel")
			mm.instance_count = 30
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = mm
			if flug == 1:
				mi.material_override = _fluegel_mat()
			mi.custom_aabb = AABB(Vector3(-7.5, 0, -9), Vector3(15, 10, 18))
			mi.position = M[1]
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if flug == 1 else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			add_child(mi)
			for i in 30:
				mm.set_instance_custom_data(i, Color(r.randf(), 0, 0, 0))
			kk.append(mm)
		schwarm.append([kk[0], kk[1], ph])
	schl_n = 5 if stand() > 1 else 0
	g.add_interact({ "pos": M[1], "r": 2.2, "who": "filch", "extra": true, "immer": true, "label": "Mit dem Schlüsselbund klimpern", "cond": func(): return stand() == 1 and schl == null and not laeuft, "on_done": _klimpern })
	g.add_interact({ "pos": func(): return schl.global_position - Vector3(0, 1.2, 0) if schl != null else Vector3(0, -999, 0), "r": 1.7, "who": "any", "extra": true, "immer": true, "rang": -1.0, "sound": "", "label": "ZUPACKEN!",
		"cond": func(): return schl != null and _nah(), "on_done": _packen })

func _fluegel_mat() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fluegel.gdshader")
	return m

func _schwarm() -> void:                                 # dreht über den Köpfen seine Runden
	var heran := 0.0 if schl == null else 0.55
	for e in schwarm:
		var ph: Array = e[2]
		for i in ph.size():
			var q: Array = ph[i]
			var w: float = q[0] + t * q[3]
			var h: float = q[2] + 0.55 * sin(t * 0.9 + q[4]) - heran * 0.9
			var rr: float = q[1] * (1.0 - 0.25 * heran)
			var p := Vector3(cos(w) * rr, h, sin(w) * rr * 1.15)
			var w2: float = w + 0.05 * signf(q[3])
			var v := Vector3(cos(w2) * rr, h + 0.03 * cos(t * 0.9 + q[4]), sin(w2) * rr * 1.15) - p
			var b := Basis.looking_at(-v.normalized(), Vector3.UP).rotated(v.normalized(), -0.35 * signf(q[3])).scaled(Vector3.ONE * float(q[5]) * 1.5)
			var tf := Transform3D(b, p)
			(e[0] as MultiMesh).set_instance_transform(i, tf)
			(e[1] as MultiMesh).set_instance_transform(i, tf)

func _klimpern() -> void:
	g.audio.play("klirr1", -6.0, 1.4)
	g.bubble(g.filch, ["Hört ihr das? Freunde! Komm, putt putt putt!", "Klimper, klimper. Na, Heimweh?", "Kommt zu Papa!"].pick_random(), 2.2, 2.25)
	schl = Node3D.new()
	add_child(schl)
	var e: Array = SCHLUESSEL[mini(schl_n, 4)]
	var k := HdProps.make(e[0], Vector3.ZERO, 0.0, { "scale": 2.6 })
	schl.add_child(k)
	var fl := HdProps.make("Schluessel_Fluegel", Vector3.ZERO, 0.0, { "scale": 2.6 })
	fl.material_override = _fluegel_mat()
	if schl_n == 4:
		fl.rotation.z = 0.35
	schl.add_child(fl)
	schl_l = OmniLight3D.new()
	schl_l.light_color = Color(1.0, 0.82, 0.45)
	schl_l.light_energy = 1.2
	schl_l.omni_range = 2.6
	schl.add_child(schl_l)
	schl_t = 0.0
	schl_dauer = (9.5 - 0.5 * schl_n) * g.schwer(1.25, 0.85)
	schl.global_position = M[1] + Vector3(0, 6.5, 0)

func _nah() -> bool:
	var a: Vector3 = g.active.global_position
	var p: Vector3 = schl.global_position
	return Vector2(a.x - p.x, a.z - p.z).length() < 1.25 and p.y - a.y < (2.35 if g.active == g.filch else 1.9)

func _packen() -> void:
	if schl == null:
		return
	var n := schl_n
	schl.queue_free()
	schl = null
	schl_n += 1
	g.audio.play("clank", -6.0, 1.8)
	g.bubble(g.filch, SCHLUESSEL[n][1], 3.4, 2.25)
	_ziel()
	if schl_n >= 5:
		laeuft = true
		await g.wait(3.4)
		await g.say([["filch", "Fünf Stück. An den Bund. Und die Flügel kommen AB, wenn wir oben sind."], ["norris", "Mrau?"], ["filch", "… Einen darfst du behalten."]])
		laeuft = false
		_kammer_fertig(1)

func _tick2(dt: float) -> void:
	_schwarm()
	if schl == null:
		return
	schl_t += dt
	var f: Vector3 = g.active.global_position
	# dreimal im Sturzflug an Filch vorbei, dazwischen wieder hoch
	var u := schl_t / schl_dauer
	var tief := pow(maxf(0.0, sin(u * PI * 3.0)), 1.3)
	var w := schl_t * 1.9 + schl_n
	var ziel := f + Vector3(cos(w) * lerpf(3.4, 0.75, tief), lerpf(4.6, 1.55, tief), sin(w) * lerpf(3.4, 0.75, tief))
	ziel.x = clampf(ziel.x, M[1].x - 6.8, M[1].x + 6.8)
	ziel.z = clampf(ziel.z, -8.4, 8.4)
	var p := schl.global_position
	var q := p.lerp(ziel, 1.0 - exp(-4.5 * dt))
	schl.global_position = q
	var v := q - p
	if v.length() > 0.001 and absf(v.normalized().y) < 0.98:
		schl.basis = schl.basis.orthonormalized().slerp(Basis.looking_at(-v.normalized(), Vector3.UP), minf(1.0, 8.0 * dt))
	schl_l.light_energy = 1.2 + 1.6 * tief
	if u >= 1.0:
		schl.queue_free()
		schl = null
		_aua(2.0, "Ins Ohr gepikst")
		g.audio.play("clank", -10.0, 2.2)
		g.bubble(g.filch, ["Der hat mich GEPIKST! In MEIN Ohr! Mit MEINEM Schlüssel!", "Zu langsam? Ich?! Der hat FLÜGEL!", "Bleib STEHEN! … Fliegen. Bleib FLIEGEN!"].pick_random(), 2.6, 2.25)

# ================================================================ 3: Schach
const SOCKEL := [[2, Vector3(-4.6, 0, -5.6)], [5, Vector3(0.0, 0, -7.0)], [3, Vector3(4.6, 0, -5.6)]]        # Springer, Dame, Läufer
const LAGE := [[2, 0, Vector3(2.6, 0, 3.4)], [2, 1, Vector3(-6.2, 0, 4.0)], [2, 2, Vector3(5.8, 0, 0.6)], [5, 0, Vector3(-3.0, 0, 1.2)], [5, 1, Vector3(6.6, 0, 6.2)], [5, 2, Vector3(-6.8, 0, -1.8)], [3, 0, Vector3(-1.0, 0, 5.8)], [3, 1, Vector3(2.4, 0, -2.0)], [3, 2, Vector3(-5.0, 0, 7.4)]]
var steine: Array = []           # { f, i, n, p, fest }
var turm := [0, 0, 0]
var traegt := -1
var spruch_t := 0.0

func figuren_fertig() -> int:
	return turm.count(3)

func _teil(f: int, i: int) -> MeshInstance3D:
	return HdProps.make("%s_T%d" % [Schach.NAMEN[f], i], Vector3.ZERO, PI, { "mat": { "Schach": HdProps.material("Schach"), "Schach_Bruch": HdProps.material("Schach_Bruch") } })

func _mitte(f: int, i: int) -> float:
	var h: Array = SchachBruch.TEILE[f]
	return (float(h[i]) + float(h[i + 1])) / 2.0

func _bau3() -> void:
	an.raumlicht("fall3", Color(0.38, 0.38, 0.44), 1.1)
	for q in [[Vector3(0, 6.0, 1.0), Color(1.0, 0.80, 0.56), 2.6, 13.0], [Vector3(-6, 3.6, -6), Color(0.62, 0.74, 1.0), 1.0, 8.0], [Vector3(6, 3.6, 6), Color(1.0, 0.66, 0.38), 1.2, 8.0]]:
		_licht(M[2] + q[0], q[1], q[2], q[3])
	for q in [[-8.7, -4.5, 1.0], [-8.7, 4.5, 1.0], [8.7, -4.5, -1.0], [8.7, 4.5, -1.0]]:
		an.torch(Vector3(M[2].x + q[0], 2.6, q[1]), q[0] > 0 and q[1] < 0, q[2])
	for l in 8:                                              # Brett, ins Pflaster eingelassen
		for z in 8:
			an.deco(Vector3(M[2].x + (l - 3.5) * 1.5, 0.012, (z - 3.5) * 1.5 + 0.8), Vector3(1.488, 0.03, 1.488), HdProps.material("Schach_Schwarz" if (l + z) % 2 == 0 else "Schach"))
	for z: float in [-8.9, 8.9]:                             # was noch steht: Reihen an den Wänden, der König in der Mitte
		for i in 7:
			var x := (i - 3) * 2.1
			if z < 0 and i in [1, 3, 5]:
				continue
			var k: int = [4, 1, 3, 6, 5, 1, 4][i] if z > 0 else [1, 1, 1, 1, 1, 1, 1][i]
			var o := _da(Schach.NAMEN[k], M[2] + Vector3(x, 0, z), 0.0 if z < 0 else PI, { "mat": { "Schach": HdProps.material("Schach_Schwarz" if z > 0 else "Schach") } })
			if o:
				_wand(2, x - 0.35, x + 0.35, z - 0.35, z + 0.35, 1.8)
			if k == 6:
				koenig = o
	for q in [[Vector3(-7.6, 0, 7.6), 0.9], [Vector3(7.4, 0, -7.8), 1.0], [Vector3(1.6, 0, 7.2), 0.6]]:
		_da("Schutthaufen", M[2] + q[0], (q[0] as Vector3).x, { "scale": q[1] })
	var fertig := stand() > 2
	for j in 3:
		var p: Vector3 = SOCKEL[j][1]
		an.deco(M[2] - Vector3(0, Y0, 0) + p + Vector3(0, 0.09, 0), Vector3(1.15, 0.18, 1.15), an.M.trim_dark)
		an.sign_text(["Springer", "", "Dame", "Läufer"][[0, 2, 3][j]], M[2] - Vector3(0, Y0, 0) + p + Vector3(0, 0.09, 0.582), 0.0, 22)
		_wand(2, p.x - 0.55, p.x + 0.55, p.z - 0.55, p.z + 0.55, 0.9)
		if fertig:
			turm[j] = 3
			for i in 3:
				_absetzen(j, i, _teil(SOCKEL[j][0], i))
		else:
			g.add_interact({ "pos": M[2] + p + Vector3(0, 0, 0.8), "r": 1.35, "who": "filch", "extra": true, "immer": true, "rang": -1.0, "sound": "", "label": func(): return "Bruchstück aufsetzen (%s)" % ["Springer", "Dame", "Läufer"][j], "cond": func(): return traegt >= 0 and turm[j] < 3, "on_done": func(): _setzen(j) })
	if not fertig:
		for q in LAGE:
			var n := Node3D.new()
			add_child(n)
			n.add_child(_teil(q[0], q[1]))
			var e := { "f": q[0], "i": q[1], "n": n, "p": M[2] + q[2], "fest": false }
			n.position = e.p + Vector3(0, 0.24, 0)
			n.rotation = Vector3(1.35, float(q[1]) * 2.0 + float(q[0]), 0.2)
			steine.append(e)
			var nr := steine.size() - 1
			g.add_interact({ "pos": func(): return e.p if not e.fest and traegt != nr else Vector3(0, -999, 0), "r": 1.35, "who": "filch", "extra": true, "immer": true, "label": "Bruchstück hochwuchten (%s, %s)" % [["", "", "Springer", "Läufer", "", "Dame"][q[0]], ["unteres Stück", "mittleres Stück", "oberes Stück"][q[1]]], "hold": 0.5, "sound": "", "cond": func(): return traegt < 0 and not laeuft, "on_done": func(): _heben(nr) })
	g.add_interact({ "pos": func(): return g.filch.global_position if traegt >= 0 else Vector3(0, -999, 0), "r": 1.0, "who": "filch", "extra": true, "immer": true, "rang": 2.0, "sound": "", "label": "Bruchstück ablegen", "on_done": _ablegen })

var koenig: Node3D
func _heben(nr: int) -> void:
	var e: Dictionary = steine[nr]
	traegt = nr
	var n: Node3D = e.n
	remove_child(n)
	n.rotation = Vector3.ZERO
	g.filch.carry(n, Vector3(0, 0.98, 0.44))
	g.audio.play("wumms1", -14.0, 1.5)
	if spruch_t <= 0.0:
		spruch_t = 9.0
		g.bubble(g.filch, ["Uff. Mein KREUZ. Das steht in KEINEM Arbeitsvertrag.", "Schwer wie Goyle. Riecht besser.", "Nur ein Stein, Argus. Nur ein … HRRGH … Stein."].pick_random(), 2.6, 2.25)

func _ablegen() -> void:
	if traegt < 0:
		return
	var e: Dictionary = steine[traegt]
	traegt = -1
	var n: Node3D = g.filch.drop_carried()
	if n == null:
		return
	if n.get_parent():
		n.get_parent().remove_child(n)
	add_child(n)
	var vor := Vector3(sin(g.filch.model.rotation.y), 0, cos(g.filch.model.rotation.y))
	var p: Vector3 = g.filch.global_position + vor * 0.5
	if an.zone_of(p) != "fall3":
		p = M[2] + LAGE[steine.find(e)][2]
	e.p = Vector3(p.x, Y0, p.z)
	n.global_position = e.p + Vector3(0, 0.24, 0)
	n.rotation = Vector3(1.35, randf() * TAU, 0.2)
	g.audio.play("clank", -10.0, 0.45)

func _absetzen(j: int, i: int, mi: Node3D) -> void:
	add_child(mi)
	mi.global_position = M[2] + (SOCKEL[j][1] as Vector3) + Vector3(randf_range(-0.02, 0.02), 0.18 + _mitte(SOCKEL[j][0], i), randf_range(-0.02, 0.02))
	mi.rotation = Vector3(0, PI + randf_range(-0.1, 0.1), 0)

func _setzen(j: int) -> void:
	var e: Dictionary = steine[traegt]
	if e.f != SOCKEL[j][0] or e.i != turm[j]:
		g.audio.play("clank", -8.0, 0.9)
		if is_instance_valid(koenig):
			g.bubble(koenig, ["", "", "Das ist ein SPRINGER, Er Maulwurf! Der gehört NICHT dorthin!", "Das ist ein LÄUFER! Der läuft NICHT dorthin!", "", "Das ist die DAME! Fasse Er sie HÖFLICH an, und nicht DORTHIN!"][e.f] if e.f != SOCKEL[j][0] else ["Der KOPF kommt zuletzt! Bei Ihm etwa nicht?", "Erst die FÜSSE! Dann der Rest!"].pick_random(), 2.8, 2.5)
		return
	traegt = -1
	e.fest = true
	var n: Node3D = g.filch.drop_carried()
	n.queue_free()
	_absetzen(j, e.i, _teil(e.f, e.i))
	turm[j] += 1
	g.audio.play("clank", -3.0, 0.5)
	_ziel()
	if turm[j] == 3 and figuren_fertig() < 3:
		g.bubble(koenig, ["Mein Pferd! Es WIEHERT wieder!", "Majestät! Ihr Hut sitzt schief, aber Er HAT einen!", "Der Bischof! Er schielt. Das tat er vorher auch."][j], 2.8, 2.5)
	if figuren_fertig() == 3:
		laeuft = true
		await g.wait(1.2)
		if not g.ui.portraits.has("koenig"):
			await g.make_portraits([["koenig", "", 0.12, 0.46]])
		await g.say([["koenig", "Mein Heer steht! Er hat sich einen TITEL verdient. Ich ernenne Ihn zum … Bauern."], ["filch", "BAUERN?!"], ["koenig", "Wenn Er es bis zur anderen Seite schafft, wird Er eine Dame."], ["filch", "… Ich geh jetzt da durch die Tür. Und ich bleib, was ich bin."]])
		laeuft = false
		_kammer_fertig(2)

# ================================================================ 4: Troll
const SCHLEIM := [Vector3(-3.9, 0, -3.6), Vector3(0.2, 0, -4.6), Vector3(3.9, 0, -2.2), Vector3(3.0, 0, 3.6), Vector3(-2.2, 0, 4.4)]
var troll: Troll
var schleim: Array = []
var ruhe_t := 5.0
var horcht := 0.0
var weck := 0.0
var nase := false

func _rest_schleim() -> int:
	return schleim.filter(func(e): return not e.weg).size()

func _bau4() -> void:
	an.raumlicht("fall4", Color(0.36, 0.38, 0.32), 1.05)
	_licht(M[3] + Vector3(0, 4.2, 0), Color(0.86, 0.92, 0.62), 1.6, 9.0)
	an.torch(Vector3(M[3].x - 6.2, 2.2, -3.6), true, 1.0)
	an.torch(Vector3(M[3].x + 6.2, 2.2, 3.6), false, -1.0)
	var fertig := stand() > 3
	nase = fertig
	troll = Troll.new()
	add_child(troll)
	troll.setup(g)
	troll.global_position = M[3] + Vector3(-0.4, 0, 1.9)
	troll.face(0.25)
	troll.knock_out()
	_da("Keulenstueck", M[3] + Vector3(2.4, 0.12, 0.4), 0.9, { "scale": 1.3 })
	for q in [["Schutthaufen", Vector3(5.3, 0, -5.6), 0.8], ["Tuerrest", Vector3(-5.2, 0, 5.4), 0.7], ["Fass", Vector3(5.4, 0, 5.6), 1.0], ["Fass", Vector3(4.5, 0, 6.2), 0.9]]:
		_da(q[0], M[3] + q[1], (q[1] as Vector3).z, { "scale": q[2] })
	if fertig:
		_klammer()
		return
	for i in SCHLEIM.size():
		var n := _da("Pfuetze_Sabber", M[3] + SCHLEIM[i] + Vector3(0, 0.006, 0), i * 1.7, { "scale": 1.05 + 0.15 * (i % 2) })
		var e := { "n": n, "weg": false }
		schleim.append(e)
		g.add_interact({ "pos": M[3] + SCHLEIM[i], "r": 1.35, "who": "filch", "label": "Trollrotz aufwischen", "hold": 2.4, "extra": true, "sound": "", "on_progress": func(_p):
			if horcht > 0.0:
				weck += g.get_process_delta_time() * 0.9 * g.schwer(0.6, 1.4),
			"on_done": func():
				e.weg = true
				g.geht(n)
				g.audio.play("schlupp", -9.0, 0.6)
				_ziel()
				if _rest_schleim() == 0:
					g.ui.toast("Und jetzt an die QUELLE: der Troll. Wäscheklammer auf die Nase.", 3.4) })
	g.add_interact({ "pos": func(): return _kopf() - Vector3(0, 0.4, 0), "r": 1.7, "who": "filch", "extra": true, "hold": 1.6, "sound": "", "label": "Wäscheklammer auf die Trollnase", "cond": func(): return _rest_schleim() == 0 and not nase, "on_progress": func(_p):
		if horcht > 0.0:
			weck += g.get_process_delta_time() * 0.9 * g.schwer(0.6, 1.4),
		"on_done": _nase })

func _kopf() -> Vector3:
	return troll.global_transform * Vector3(0, 3.72, 0.4)

func _klammer() -> void:
	var k := _da("Klammer", Vector3.ZERO, 0.0, { "scale": 5.0 })
	k.global_position = troll.global_transform * Vector3(0.0, 3.66, 0.86)
	k.rotation = Vector3(0.3, 0.25, 0.0)

func _nase() -> void:
	nase = true
	_klammer()
	g.ui.messer_weg()
	g.audio.play("quietsch", -6.0, 1.4)
	laeuft = true
	await g.say([["erzaehler", "Klack."], ["troll", "Chrrr … piiiiiep … chrrr … piiiiiep."], ["filch", "Jetzt pfeift er. Aber TROCKEN."], ["norris", "Mrr."], ["filch", "Professor Quirrells Haustier. Der Mann hatte wirklich keine Freunde."]])
	laeuft = false
	_kammer_fertig(3)

func _tick4(dt: float) -> void:
	if stand() != 3 or laeuft or nase:
		return
	var f: Vector3 = g.active.global_position
	var tempo := Vector2(g.active.velocity.x, g.active.velocity.z).length()
	if horcht > 0.0:
		horcht -= dt
		if tempo > 0.35 and g.active == g.filch:
			weck += dt * (0.28 if tempo < 1.6 else 0.7) * g.schwer(0.6, 1.4)
		if horcht <= 0.0:
			ruhe_t = randf_range(4.5, 7.5)
			g.audio.play("schnarchen", -6.0, 0.6)
	else:
		ruhe_t -= dt
		weck = maxf(0.0, weck - dt * 0.03)
		if ruhe_t <= 0.0:
			horcht = randf_range(1.8, 2.8)
			g.bubble(troll, "Hrm? … (schnüffel)", 1.6, 2.4)
			g.audio.play("alert", -16.0, 0.4)
		elif int(t / 2.4) != int((t - dt) / 2.4):
			g.audio.play("schnarchen", -9.0, 0.55)
			g.bubble(troll, "Chrrrrr …", 1.4, 2.2)
	g.ui.messer("Trollschlaf" if horcht <= 0.0 else "ER HORCHT! STILLHALTEN!", 1.0 - weck, GameUI.ampel(weck) if horcht <= 0.0 else Color(0.85, 0.2, 0.12))
	if weck >= 1.0:
		weck = 0.0
		horcht = 0.0
		ruhe_t = 6.0
		laeuft = true
		g.control_lock = true
		g.audio.play("clank", 0.0, 0.4)
		g.bubble(troll, "HRRROOAAR!", 1.4, 2.4)
		await g.wait(0.5)
		await g.ui.fade(1.0, 0.2)
		_aua(14.0, "Vom Troll weggewischt")
		g.place_actor(g.filch, M[3] + Vector3(-HALB[3] + 1.1, 0.05, 0), PI / 2)
		g.set_camera_behind(g.filch)
		g.update_camera(1.0)
		await g.ui.fade(0.0, 0.4)
		g.control_lock = false
		laeuft = false
		g.bubble(g.filch, ["Im SCHLAF! Der hat mich im SCHLAF verprügelt!", "Mit EINER Hand. Und dann hat er sich umgedreht.", "Ich hab nur GEWISCHT, du Lümmel!"].pick_random(), 3.0, 2.25)

# ================================================================ 5: Snapes Flaschen
const INHALT := ["Gift", "Nesselwein", "Vorwärts", "Zurück"]
const FORM := ["große grüne", "runde braune", "eckige blaue", "spitze schwarze", "schlanke braune", "gedrehte grüne", "winzige blaue"]
const GROSS := [6, 2, 4, 3, 5, 1, 0]                     # Größenrang der Modelle (0 = kleinste)
var reihe: Array = []            # Platz → Modell 0–6
var drin: Array = []             # Platz → Inhalt 0–3
var hinweise: Array = []
var leer: Array = []
var flaschen: Array = []
var feuer: Array = []
var fehler := 0

static func alle() -> Array:                             # alle 420 Verteilungen von 3 Gift, 2 Wein, 1 Vorwärts, 1 Zurück
	var aus: Array = []
	for v in 7:
		for z in 7:
			if z == v:
				continue
			for a in 7:
				for b in range(a + 1, 7):
					if a in [v, z] or b in [v, z]:
						continue
					var l := [0, 0, 0, 0, 0, 0, 0]
					l[v] = 2
					l[z] = 3
					l[a] = 1
					l[b] = 1
					aus.append(l)
	return aus

# Hinweise: [Text, Prüfung(Verteilung)]; nur wahre kommen auf den Zettel
static func aussagen(form: Array, l: Array) -> Array:
	var aus: Array = []
	var gr: int = form.find(0)
	var kl: int = form.find(6)
	for p in 7:
		for i in 4:
			if l[p] != i and i != 1:
				aus.append(["Die %s Flasche ist %s." % [FORM[form[p]], ["nicht vergiftet", "", "kein Weg nach vorn", "kein Weg zurück"][i]], func(x): return x[p] != i, 3])
	for p in 6:
		if l[p] == l[p + 1]:
			aus.append(["Die %s und die %s Flasche stehen nebeneinander und enthalten dasselbe." % [FORM[form[p]], FORM[form[p + 1]]], func(x): return x[p] == x[p + 1], 1])
	if l[0] == l[6]:
		aus.append(["Die beiden Flaschen ganz außen enthalten dasselbe.", func(x): return x[0] == x[6], 1])
	else:
		aus.append(["Die beiden Flaschen ganz außen enthalten Verschiedenes.", func(x): return x[0] != x[6], 2])
	aus.append(["Unter den drei Flaschen links %s." % ["ist kein Gift", "ist genau ein Gift", "sind genau zwei Gifte", "ist nur Gift"][l.slice(0, 3).count(0)], func(x): return x.slice(0, 3).count(0) == l.slice(0, 3).count(0), 1])
	aus.append(["Unter den drei Flaschen rechts %s." % ["ist kein Nesselwein", "ist genau ein Nesselwein", "sind beide Nesselweine"][l.slice(4, 7).count(1)], func(x): return x.slice(4, 7).count(1) == l.slice(4, 7).count(1), 1])
	var links := true
	for p in 7:
		if l[p] == 1 and (p == 0 or l[p - 1] != 0):
			links = false
	if links:
		aus.append(["Links neben jedem Nesselwein steht ein Gift.", func(x):
			for p in 7:
				if x[p] == 1 and (p == 0 or x[p - 1] != 0):
					return false
			return true, 1])
	aus.append(["Wer vorwärts will, muss weiter links greifen als einer, der zurück will." if l.find(2) < l.find(3) else "Wer vorwärts will, muss weiter rechts greifen als einer, der zurück will.", func(x): return (x.find(2) < x.find(3)) == (l.find(2) < l.find(3)), 1])
	aus.append(["Die größte und die kleinste Flasche enthalten dasselbe." if l[gr] == l[kl] else "Die größte und die kleinste Flasche enthalten Verschiedenes.", func(x): return (x[gr] == x[kl]) == (l[gr] == l[kl]), 1])
	if l[3] == 1 or l[3] == 0:
		aus.append(["In der Mitte steht etwas, das einen umbringt." if l[3] == 0 else "In der Mitte steht etwas, das einen nur betrunken macht.", func(x): return x[3] == l[3], 1])
	return aus

func _raetsel(saat := -1) -> void:
	var r := RandomNumberGenerator.new()
	if saat >= 0:
		r.seed = saat
	else:
		r.randomize()
	var alles := alle()
	while true:
		reihe = [0, 1, 2, 3, 4, 5, 6]
		for i in range(6, 0, -1):
			var j := r.randi_range(0, i)
			var tausch = reihe[i]
			reihe[i] = reihe[j]
			reihe[j] = tausch
		drin = alles[r.randi_range(0, alles.size() - 1)]
		var a := aussagen(reihe, drin)
		for e in a:                                             # schöne Hinweise zuerst, sonst zufällig
			e.append(float(e[2]) + r.randf() * 1.4)
		a.sort_custom(func(x, y): return x[3] < y[3])
		var rest := alles
		hinweise = []
		for e in a:
			var neu := rest.filter(e[1])
			if neu.size() < rest.size():
				rest = neu
				hinweise.append(e)
			if rest.size() == 1:
				break
		if rest.size() > 1:
			continue
		for e in hinweise.duplicate():                            # überflüssige wieder streichen
			var ohne := hinweise.filter(func(x): return x != e)
			var rr := alles
			for x in ohne:
				rr = rr.filter(x[1])
			if rr.size() == 1:
				hinweise = ohne
		if hinweise.size() <= 7:
			break
	leer = [false, false, false, false, false, false, false]

func _zettel() -> String:
	var s := "[i]„An den Putzdienst. Drei Flaschen enthalten Gift (Schulstärke), zwei Nesselwein. Eine führt vorwärts durch das schwarze Feuer, eine zurück durch das violette.\n"
	for e in hinweise:
		s += "• " + String(e[0]) + "\n"
	return s + "Wer denken kann, braucht kein Glück. Viel Glück. – S. Snape“[/i]"

func _bau5() -> void:
	an.raumlicht("fall5", Color(0.34, 0.30, 0.44), 0.8)
	_licht(M[4] + Vector3(0, 3.4, 0), Color(1.0, 0.86, 0.66), 1.8, 7.0)
	an.torch(Vector3(M[4].x - 1.8, 2.1, -4.2), true, 0.0)
	an.torch(Vector3(M[4].x + 1.8, 2.1, -4.2), false, 0.0)
	_da("Lesetisch", M[4] + Vector3(0, 0, -2.2), 0.0)
	var a := HdProps.size("Lesetisch")
	_wand(4, -a.x / 2, a.x / 2, -2.2 - a.z / 2, -2.2 + a.z / 2, a.y)
	_raetsel()
	var breit := minf(a.x - 0.3, 1.9)
	for p in 7:
		flaschen.append(_da("Raetselflasche_%d" % reihe[p], M[4] + Vector3((p - 3) * breit / 6.0, a.y, -2.15), 0.3 * p))
	_da("Zettel_0", M[4] + Vector3(0.1, a.y + 0.004, -1.9), 0.2)
	for q in [["Regal_Hoch", Vector3(-3.2, 0, 4.2), PI], ["Regal_Hoch", Vector3(3.2, 0, 4.2), PI], ["Kessel", Vector3(3.6, 0, -3.6), 0.4], ["Kiste", Vector3(-3.7, 0, -3.7), 0.2]]:
		if HdProps.has(q[0]):
			_da(q[0], M[4] + q[1], q[2])
	for s in [-1.0, 1.0]:                                      # Feuer vor beiden Türen: links violett, rechts schwarz
		var fe := HdProps.holzfeuer(self, M[4] + Vector3(s * (HALB[4] - 0.55), 0.05, 0), Vector2(0.12, 0.75), 1.15, 40)
		var m: ShaderMaterial = ((fe as GPUParticles3D).draw_pass_1 as QuadMesh).material
		m.set_shader_parameter("tief", Vector3(0.10, 0.01, 0.16) if s < 0 else Vector3(0.002, 0.002, 0.004))
		m.set_shader_parameter("mitte", Vector3(0.42, 0.05, 0.85) if s < 0 else Vector3(0.010, 0.010, 0.018))
		m.set_shader_parameter("hell", Vector3(0.85, 0.45, 1.0) if s < 0 else Vector3(0.09, 0.08, 0.14))
		var li := _licht(M[4] + Vector3(s * (HALB[4] - 0.9), 0.9, 0), Color(0.62, 0.25, 1.0) if s < 0 else Color(0.30, 0.34, 0.60), 1.8 if s < 0 else 0.5, 3.4)
		feuer.append([fe, li])
	if stand() > 4:
		_feuer_aus()
	g.add_interact({ "pos": M[4] + Vector3(0, 0, -1.4), "r": 1.7, "who": "filch", "extra": true, "immer": true, "sound": "paper", "label": "Snapes Zettel lesen und eine Flasche wählen", "cond": func(): return stand() == 4 and not laeuft, "on_done": _waehlen })

func _feuer_aus() -> void:
	for e in feuer:
		(e[0] as GPUParticles3D).emitting = false
		(e[1] as OmniLight3D).visible = false

func _waehlen() -> void:
	laeuft = true
	var opts: Array = []
	for p in 7:
		opts.append("%d: die %s%s" % [p + 1, FORM[reihe[p]], "  (leer: %s)" % INHALT[drin[p]] if leer[p] else ""])
	var c: int = await g.choose("Sieben Flaschen, von links nach rechts", opts, _zettel())
	if c < 0 or leer[c]:
		if c >= 0:
			g.bubble(g.filch, "Die hab ich schon. Leider.", 2.0, 2.25)
		laeuft = false
		return
	leer[c] = true
	g.audio.play("schlupp", -6.0, 1.2)
	(flaschen[c] as MeshInstance3D).rotation = Vector3(0, 0, PI / 2 - 0.05)
	(flaschen[c] as MeshInstance3D).position.y += 0.05
	match int(drin[c]):
		0:
			fehler += 1
			_aua(9.0, "Schulstärke")
			await g.say([[["filch", "Schmeckt nach … Socke. Mit Bart. *RÜLPS*"], ["erzaehler", "Aus Filchs Ohren steigt grüner Dampf. Es pfeift ein wenig."]], [["filch", "Gar nicht so übel. Bisschen … meine ZUNGE! Wo ift meine ZUNGE?!"], ["norris", "Mrau."], ["filch", "Ach, da ift fie."]], [["filch", "Ich seh drei Tische. Und auf jedem steht Snape und lacht."]]][mini(fehler - 1, 2)])
		1:
			g.hp = minf(100.0, g.hp + 14.0)
			g.ui.set_hp(g.hp)
			await g.say([[["filch", "*gluck* … Oh. OH. Jahrgang 1962. Nordhang."], ["filch", "Professor Snape, Sie alter Feinschmecker."]], [["filch", "Noch einer! Auf … auf die WÄNDE. Die haltn immer zu eim."], ["norris", "Mrrr."], ["filch", "Du hassja VIER Augen, meine Süße. Alle hübsch."]]][0 if range(7).filter(func(p): return leer[p] and drin[p] == 1).size() == 1 else 1])
		2:
			_feuer_aus()
			g.audio.play("whoosh", -2.0, 0.7)
			await g.say([["filch", "Kalt. Als hätt ich einen Schneemann verschluckt."], ["erzaehler", "Die schwarzen Flammen ducken sich. Dann gehen sie aus, ein bisschen beleidigt."], ["filch", "Und die leeren Flaschen? Die wäscht wieder KEINER aus. Doch. Ich."]])
			if fehler == 0:
				g.add_sickel(8, "Nicht ein Schluck Gift. Snape schuldet dir was")
			_kammer_fertig(4)
		3:
			await g.say([["filch", "Kribbelt. Das violette Feuer macht mir Platz."], ["filch", "Zurück. Ich kann ZURÜCK. Das konnte ich vorher auch! Da ist eine LEITER!"]])
	laeuft = false

# ================================================================ 6: Spiegelsaal
const ASCHE := [Vector3(-2.3, 0, 5.6), Vector3(3.4, 0, -5.4), Vector3(0.6, 0.48, -0.4)]
var asche: Array = []
var turban: Node3D
var robe: Node3D
var dose: Node3D
var chef: Npc
var spiegel6: Node3D

func _rest_asche() -> int:
	return asche.filter(func(e): return not e.weg).size()

func _bau6() -> void:
	an.raumlicht("fall6", Color(0.44, 0.42, 0.44), 0.85)
	_licht(M[5] + Vector3(0, 7.0, 0), Color(1.0, 0.82, 0.56), 3.0, 13.0)
	for i in 10:
		var w := TAU * (i + 0.5) / 10.0
		var p := Vector3(cos(w) * 7.4, 0, sin(w) * 7.4)
		_da("Saeule", M[5] + p, 0.0, { "size": Vector3(1.2, 9.0, 1.2) })
		_wand(5, p.x - 0.5, p.x + 0.5, p.z - 0.5, p.z + 0.5, 9.0)
	for i in 4:                                                # Feuerschalen zwischen den Säulen
		var w := TAU * i / 4.0 + PI / 4
		var p := Vector3(cos(w) * 6.0, 0, sin(w) * 6.0)
		_da("Feuertonne", M[5] + p, w, { "scale": 0.8 })
		HdProps.holzfeuer(self, M[5] + p + Vector3(0, 0.72, 0), Vector2(0.18, 0.18), 0.7, 22)
		_licht(M[5] + p + Vector3(0, 1.5, 0), Color(1.0, 0.62, 0.30), 1.6, 6.0)
		_wand(5, p.x - 0.35, p.x + 0.35, p.z - 0.35, p.z + 0.35, 0.8)
	_da("Spiegelstufen", M[5])
	for e in [[4.6, 0.16], [4.15, 0.32], [3.7, 0.48]]:          # rund aus Streifen, je Stufe
		var rr: float = e[0]
		for q in 9:
			var x0 := -rr + q * rr * 2.0 / 9.0
			var x1 := x0 + rr * 2.0 / 9.0
			var zz := sqrt(maxf(0.0, rr * rr - pow(minf(absf(x0), absf(x1)) if signf(x0) == signf(x1) else 0.0, 2.0)))
			g.castle.add_box_collider({ "minX": M[5].x + x0, "maxX": M[5].x + x1, "minZ": -zz, "maxZ": zz, "top": Y0 + e[1], "bottom": Y0 }, true, 5)
	spiegel6 = _da("Nerhegeb", M[5] + Vector3(2.3, 0.48, 0), -PI / 2)
	var bild := Spiegel.bauen(self, [spiegel6], PI / 2)
	bild.vp.size = Vector2i(720, 1100)
	bild.nah = 9.0
	_wand(5, 2.0, 2.6, -0.9, 0.9, 3.4)
	if stand() > 5:
		return
	for i in 3:
		var n := _da("Aschehaufen" if i == 2 else "Aschehaufen_Klein", M[5] + ASCHE[i] + Vector3(0, 0.004, 0), i * 2.0, { "scale": 1.0 if i == 2 else 1.4 })
		var e := { "n": n, "weg": false }
		asche.append(e)
		g.add_interact({ "pos": M[5] + ASCHE[i], "r": 1.5, "who": "filch", "extra": true, "hold": 2.2, "sound": "", "label": "Asche in die Keksdose kehren", "cond": func(): return not laeuft and (i < 2 or _rest_asche() == 1), "on_done": func(): _kehren(i) })
	robe = _da("Laken_Haufen", M[5] + Vector3(-0.5, 0.48, 0.7), 0.4, { "scale": 0.9, "mat": { "Laken": HdProps.material("Turbanstoff"), "Laken_Weiss": HdProps.material("Turbanstoff"), "Leinen": HdProps.material("Turbanstoff"), "Leinen_Weiss": HdProps.material("Turbanstoff") } })
	turban = _da("Turban_Leer", M[5] + Vector3(-0.7, 0.485, -1.3), 2.2, { "scale": 1.05 })
	turban.rotation.z = 0.16
	g.add_interact({ "pos": M[5] + Vector3(2.3 - 1.4, 0.48, 0), "r": 1.6, "who": "filch", "extra": true, "label": "In den Spiegel sehen", "cond": func(): return stand() == 5 and not asche.is_empty() and _rest_asche() == 0 and not laeuft, "on_done": _finale })

func _kehren(i: int) -> void:
	laeuft = true
	asche[i].weg = true
	g.geht(asche[i].n)
	g.audio.play("schlupp", -16.0, 0.5)
	await g.wait(0.5)
	match 3 - _rest_asche():
		1: await g.say([["filch", "Eine Schaufel. Und mittendrin ein KNOPF. Lila."], ["filch", "Wer verbrennt denn hier Kleidung?"]])
		2: await g.say([["filch", "Noch eine Schaufel. Mit … einer halben Augenbraue."], ["norris", "Mrrrr."], ["filch", "Ja. Ich find das auch merkwürdig."]])
		3:
			await g.say([["filch", "Ein Umhang. Ein Turban. Und dazwischen der größte Haufen. In der Form von …"], ["filch", "… Professor?"], ["filch", "Professor QUIRRELL? Wo sind Sie denn?"], ["norris", "Mrau."],
				["filch", "… Ach. DA sind Sie."], ["erzaehler", "Filch nimmt die Mütze ab. Er hat keine auf. Er nimmt sie trotzdem ab."], ["filch", "Na dann. Deckel drauf. Butterplätzchen steht drauf. Das hätte Ihnen gefallen."],
				["erzaehler", "Aus dem leeren Turban zieht etwas Kaltes durch den Saal, einmal um die Säulen, und durch das Schlüsselloch davon."], ["turban", "(sehr leise) … nächstes … Jahr …"], ["filch", "Zieht's hier? Hier ZIEHT'S doch. Ich sag's ja: KLAPPE ZU."]])
			if is_instance_valid(robe):
				g.geht(robe)
	_ziel()
	if _rest_asche() == 0:
		g.ui.set_objective("Eins noch: [b]Der Spiegel[/b]. Da sind Fingerabdrücke drauf.")
	laeuft = false

func _finale() -> void:
	laeuft = true
	g.control_lock = true
	await g.ui.fade(1.0, 0.4)
	g.place_actor(g.filch, M[5] + Vector3(0.75, 0.5, 0.2), PI / 2)
	g.place_actor(g.cat, M[5] + Vector3(0.3, 0.5, 1.1), PI / 2)
	g.cine_begin()
	g.cine_shot(M[5] + Vector3(-2.4, 2.3, 1.9), M[5] + Vector3(2.0, 1.7, -0.1), 48.0)
	await g.ui.fade(0.0, 0.5)
	await g.ui.say([["filch", "Der schon wieder. Ich schau nicht hin. Ich PUTZE nur."], ["erzaehler", "Im Spiegel steht Filch. Kein Zauberstab, kein Umhang. Nur Filch, mit einer Keksdose. Er zwinkert und steckt etwas in die Manteltasche."], ["filch", "ICH hab nicht gezwinkert."],
		["erzaehler", "Filch greift in die Tasche. Kein Stein. Ein Zitronenbonbon."]])
	chef = g.make_npc("g_dumbledore", M[5] + Vector3(-3.0, 0.5, -1.0), PI / 2 - 0.3, "adult")
	g.cine_shot(M[5] + Vector3(1.7, 2.1, 2.3), M[5] + Vector3(-1.4, 1.5, -0.6), 50.0)
	g.filch.model.rotation.y = -PI / 2
	await g.ui.say([["dumbledore", "Ah. Das war meins."], ["filch", "HERR DIREKTOR! Wie kommen Sie hier runter?"], ["dumbledore", "Ich hatte die Leiter erst übersehen. Eine sehr gute Leiter, Argus."],
		["filch", "Es ist alles sauber. Bis auf …"], ["erzaehler", "Er hält die Keksdose hoch. Etwas rieselt."], ["dumbledore", "Ich verstehe. Bitte nicht zum Tee anbieten."],
		["filch", "Herr Direktor. Die Klappe. Die ICH zugemacht habe. Waren da … KINDER drunter?"], ["dumbledore", "Drei. Und weil es kein Zurück gab, sind sie vorwärtsgegangen. Das hat uns alle gerettet."],
		["filch", "Also hab ICH die Schule gerettet."], ["dumbledore", "In gewisser Weise haben Sie gelüftet. Und dann nicht mehr."], ["dumbledore", "Das werde ich mir merken, Argus. Wenn es um jemanden mit vier Pfoten geht."], ["norris", "Mrrau?"]])
	g.cine_end()
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	g.control_lock = false
	g.add_sickel(40, "Unter der Falltür ist alles sauber")
	g.ruf.add_rescue(8, "Dumbledore hat gesehen, wer aufräumt")
	g.add_ansehen(6.0, "Großputz unter der Falltür")
	g.erfolge.gib("falle")
	g.ui.set_objective("")
	if is_instance_valid(turban):
		g.geht(turban)
	_kammer_fertig(5)
	if is_instance_valid(chef):
		g.geht(chef)
	if not is_instance_valid(andenken):
		_andenken()
	laeuft = false
	if not story:
		g.ui.tip("Die Leiter ist in der ersten Kammer. Oder: hier an der Westtür einfach zurückgehen.", 5.0)
	await g.ui.fade(1.0, 0.8)
	await _raus()

# ================================================================ Ablauf
func _process(dt: float) -> void:
	if not steht or g == null or g.state != "play":
		return
	t += dt
	spruch_t = maxf(0.0, spruch_t - dt)
	var z: String = an.zone_of(g.active.global_position)
	if z == "fall2":
		if not g.ui.dialog_active:
			_tick2(dt)
	if g.control_lock or g.ui.dialog_active:
		return
	if story and not z.begins_with("fall"):               # umgekippt und im Bett aufgewacht, oder anders hinausgekommen: die Geschichte geht weiter
		gegangen = true
	match z:
		"fall1": _tick1(dt)
		"fall4": _tick4(dt)

# In der Geschichte: drei Tage nach Fluffy schickt Dumbledore ihn hinunter
func geschichte() -> void:
	story = true
	gegangen = false
	g.control_lock = true
	await g.ui.fade(1.0, 0.8)
	g.freeroam.set_daytime(true)
	await g.ui.show_card("", "Drei Tage später", "", 1.6)
	g.ui.hide_card()
	g.place_actor(g.filch, Vector3(0.6, Y0, -62.6), PI * 0.85)
	g.place_actor(g.cat, Vector3(-0.6, Y0, -63.2), PI * 0.6)
	var du: Npc = g.make_npc("g_dumbledore", Vector3(1.0, Y0, -64.6), -0.25, "adult")
	du.look_target = g.filch
	an._update_zone()
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	g.ui.fade(0.0, 0.8)
	g.ui.show_hud(true)
	await g.wait(0.8)
	await g.say([["dumbledore", "Bleiben Sie ruhig stehen, Argus, es dauert nicht lang. Professor Quirrell hat uns verlassen."], ["filch", "Gekündigt?"], ["dumbledore", "So kann man es nennen. Restlos."],
		["dumbledore", "Der Stein der Weisen ist in Sicherheit, drei Schüler sind Helden, und unter der Falltür sieht es aus wie nach einer sehr schlechten Feier."], ["filch", "Unter WELCHER Falltür?"], ["dumbledore", "Der, die Sie zugeklappt haben."], ["filch", "… Es hat gezogen."],
		["dumbledore", "Hagrid führt Fluffy um den See. Das dauert drei Stunden, oder bis Fluffy keine Lust mehr hat. Hätten Sie einen Eimer übrig?"]])
	var c: int = await g.choose("Großputz unter der Falltür?", ["Eimer her. Ich geh runter.", "Nach den Ferien, Herr Direktor."], "Sechs Kammern, sechs kleine Aufgaben (etwa 15 Minuten).\nDu kannst jederzeit gehen und den Rest später im freien Spiel erledigen (Notizbuch).", false)
	g.geht(du)
	if c == 0:
		await _hinein()
		g.skip_fn = _raus
		g.ui.tip("Du kannst jederzeit über die [b]Leiter[/b] gehen und den Rest später im freien Spiel erledigen.", 7.0)
		await g.wait_until(func(): return gegangen)
		g.skip_fn = Callable()
	else:
		await g.say([["dumbledore", "Selbstverständlich. Es läuft ja nicht weg. … Das meiste davon."]])
	story = false
	g.ui.set_objective("")
