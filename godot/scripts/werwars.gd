# „Wer war es wirklich?“ (freies Frühjahr im ersten Jahr, tagsüber): Im Pokalzimmer fehlt der Ehrenpokal des Schulbeirats, und Lucius Malfoy zeigt die Katze an.
# 0 Tatort · 1 drei Spuren (eine davon vergleicht Mrs. Norris mit der eigenen Pfote) · 2 drei Zeugen · 3 Hagrid kriecht unter den Vitrinen herum · 4 Niffler fangen: Köder polieren,
# Mrs. Norris vors Loch setzen, im Schleichen warten, zupacken · 5 gelöst. Im Beutel steckt auch Malfoys Siegelring; der kommt vor Gericht auf den Tisch (gericht()).
# Spielstand: ruf.wege.werwars = { s, sp: [Spuren], z: [Zeugen] }
class_name WerWars
extends Node3D

const Y := Annex.Y0
const TATORT := Vector3(328.8, Y, -18.3)
const LOCH := Vector3(319.03, Y, -13.0)
const KOEDER := Vector3(325.0, Y, -12.9)
const HAGRID := Vector3(326.8, Y, -17.2)
const SPUREN := { "kratz": Vector3(327.55, Y, -18.75), "pfote": Vector3(322.4, Y, -17.4), "fell": Vector3(320.4, Y, -14.1) }
const ZEUGEN := {
	"goyle": ["g_goyle", Vector3(-22.6, Y, 18.0), PI / 2, "Gregory Goyle", "im Kerker"],
	"hermine": ["g_hermine", Vector3(279.0, Y, 12.6), PI, "Hermine Granger", "im Klassenflur"],
	"cedric": ["g_cedric", Vector3(12.0, Y, 20.0), PI / 2, "Cedric Diggory", "unten im Treppenhaus"],
}

var g
var fr
var an
var its: Array = []
var kram: Array = []
var leute := {}
var tier: MeshInstance3D
var modus := ""              # drin / raus / klaut / flieht / starr / fest
var warte := 0.0
var tempo := 0.0
var phase := 0.0
var pokal: Node3D
var gepackt := 0
var redet := false
var tipp_t := 0.0

func setup(game, f) -> void:
	g = game
	fr = f
	an = f.annex
	name = "WerWars"

func buch() -> Dictionary:
	if not g.ruf.wege.has("werwars"):
		g.ruf.wege["werwars"] = { "s": 0, "sp": [], "z": [] }
	return g.ruf.wege["werwars"]

func stand() -> int:
	return int(g.ruf.wege.get("werwars", {}).get("s", 0))

func zeit() -> bool:
	return int(g.chapter) == 4 and g.frei_phase and an != null

func liste() -> Array:
	if not zeit():
		return []
	var b := buch() if stand() > 0 else { "sp": [], "z": [] }
	var hak := func(ok: bool) -> String: return "[color=#3f7d3a]✓[/color] " if ok else "• "
	var d := ""
	match stand():
		0:
			d = "Im Pokalzimmer fehlt der Ehrenpokal des Schulbeirats. Lucius Malfoy weiß schon, wer es war: die KATZE. Filch weiß es besser. Er weiß nur noch nicht, was."
		1:
			d = "Drei Spuren im Pokalzimmer. Was passt NICHT zu Mrs. Norris?\n\n%sKratzer an der Vitrine\n%sAbdrücke im Staub (das muss Mrs. Norris [Q] selbst vergleichen)\n%sein Haarbüschel am Regal" % [hak.call("kratz" in b.sp), hak.call("pfote" in b.sp), hak.call("fell" in b.sp)]
		2:
			d = "Der Pokal ist nicht das Einzige, was fehlt. Drei Schüler vermissen auch etwas:\n"
			for k in ZEUGEN:
				d += "\n%s%s (%s)" % [hak.call(k in b.z), ZEUGEN[k][3], ZEUGEN[k][4]]
		3:
			d = "Klein, schwarz, watschelt und nimmt nur, was glänzt. Und im Pokalzimmer kriecht auf einmal Hagrid unter den Vitrinen herum. Zufall?"
		4:
			d = "Ein Niffler! So geht's:\n\n1. Mrs. Norris [Q] vor sein [b]Loch[/b] in der Wand setzen.\n2. Mit Filch den [b]Köder[/b] polieren.\n3. Weg vom Köder, [C] schleichen, stillhalten.\n4. Wenn er am Pokal ist: zupacken. Er wird zum Loch rennen."
		_:
			d = "Es war ein Niffler. Und in seinem Beutel lag der Siegelring von Lucius Malfoy. Darüber wird in der Verhandlung noch zu reden sein."
	return [{ "id": "werwars", "title": "Wer war es wirklich?" + (" (%d von 5)" % stand() if stand() in [1, 2, 3, 4] else ""), "area": "rettung", "status": "done" if stand() >= 5 else ("zu" if g.dark_level else "open"), "pay": "15 Sickel und ein Beweis gegen Malfoy", "desc": d, "spawn": Callable() }]

func ziel() -> Vector3:
	match stand():
		1:
			for k in SPUREN:
				if not k in buch().sp:
					return SPUREN[k]
		2:
			for k in ZEUGEN:
				if not k in buch().z:
					return ZEUGEN[k][1]
		3:
			return HAGRID
		4:
			return KOEDER
	return TATORT

func _it(o: Dictionary) -> void:
	var it := { "extra": true, "immer": true, "sound": "", "who": "filch", "rang": -0.4 }
	it.merge(o, true)
	its.append(g.add_interact(it))

func _da(n: Node3D) -> Node3D:
	add_child(n)
	kram.append(n)
	return n

func spawn() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	for n in kram + leute.values():
		if is_instance_valid(n):
			n.queue_free()
	kram.clear()
	leute.clear()
	tier = null
	pokal = null
	modus = ""
	redet = false
	_luecke(zeit() and stand() < 5)
	if not zeit() or stand() >= 5:
		return
	_szene()
	if g.dark_level:                                       # nachts bleibt nur der Tatort
		return
	_it({ "pos": TATORT, "r": 1.3, "label": "Leeren Platz ansehen", "cond": func(): return stand() == 0 and not redet, "on_done": _tatort })
	for k in SPUREN:
		_it({ "pos": SPUREN[k], "r": 1.3, "who": "cat" if k == "pfote" else "filch", "hold": 1.0, "label": { "kratz": "Kratzer untersuchen", "pfote": "Pfote danebenlegen", "fell": "Haarbüschel untersuchen" }[k],
			"cond": func(): return stand() == 1 and not k in buch().sp and not redet, "on_done": func(): _spur(k) })
	_it({ "pos": SPUREN.pfote, "r": 1.3, "label": "Abdrücke im Staub ansehen", "cond": func(): return stand() == 1 and not "pfote" in buch().sp and not redet, "on_done": func():
		g.bubble(g.filch, "Zum Vergleichen brauch ich eine ECHTE Pfote. Meine Süße? [Q]", 2.8) })
	_it({ "pos": HAGRID, "r": 1.9, "label": "Hagrid ansprechen", "cond": func(): return stand() == 3 and not redet, "on_done": _hagrid })
	_it({ "pos": KOEDER, "r": 1.4, "rang": -1.6, "hold": 1.8, "anim": "tinker", "sound": "quietsch", "label": "Köder polieren, bis er blitzt", "cond": func(): return stand() == 4 and modus == "", "on_done": _koeder })
	_it({ "pos": func(): return tier.global_position if is_instance_valid(tier) else Vector3(0, -999, 0), "r": 1.35, "rang": -2.0, "label": "ZUPACKEN!", "cond": func(): return modus in ["klaut", "flieht", "starr"], "on_done": _packen })
	if stand() == 2:
		_zeugen()
	elif stand() == 3:
		_hagrid_da()

func _luecke(v: bool) -> void:                            # der mittlere Platz in der rechten Vitrine
	if an and an.pokale.size() > 3 and is_instance_valid(an.pokale[3][1]):
		an.pokale[3][1].visible = not v

# Spuren am Tatort: Kratzer, Schrammen, Haare, Loch in der Wand
func _szene() -> void:
	_da(HdProps.make("Nifflerloch", Vector3(319.045, Y, LOCH.z), PI / 2, { "scale": 1.35 }))      # vor der Fußleiste, sonst verschwindet das Schwarze
	var schild := Label3D.new()
	schild.text = "Ehrenpokal des Schulbeirats\ngestiftet von L. Malfoy"
	schild.font_size = 22
	schild.pixel_size = 0.0018
	schild.modulate = Color(0.1, 0.07, 0.04)
	schild.outline_size = 0
	var tafel := MeshInstance3D.new()
	var bx := BoxMesh.new()
	bx.size = Vector3(0.44, 0.10, 0.012)
	tafel.mesh = bx
	var papier := StandardMaterial3D.new()
	papier.albedo_color = Color(0.80, 0.70, 0.50)
	papier.roughness = 0.9
	tafel.material_override = papier
	_da(tafel)
	tafel.global_position = Vector3(328.8, Y + 0.93, -19.13)
	tafel.add_child(schild)
	schild.position.z = 0.008
	for i in 4:                                              # vier dicke Kratzer quer über das Holz der Vitrine
		var kr := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.011, 0.34 - 0.03 * absf(i - 1.5), 0.004)
		kr.mesh = b
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.50, 0.36, 0.20)
		m.roughness = 0.9
		kr.material_override = m
		_da(kr)
		kr.global_position = Vector3(328.40 + i * 0.045, Y + 0.52, -19.17)
		kr.rotation.z = 0.35
	for i in 9:                                              # Watschelspur: breite Pfoten, die Zehen nach außen
		var p := Vector3(327.6 - i * 0.82, Y + 0.014, -17.3 + 0.35 * sin(i * 0.9) + (0.09 if i % 2 == 0 else -0.09))
		_da(_abdruck(p, -PI / 2 + (0.45 if i % 2 == 0 else -0.45), 1.0))
	if not "fell" in buch().get("sp", []):
		var f := _da(HdProps.make("Wollmaus" if HdProps.has("Wollmaus") else "Aschehaufen_Klein", Vector3(320.0, Y + 0.02, -14.2), 0.4))
		f.scale = Vector3.ONE * (0.09 / maxf(0.01, HdProps.size("Wollmaus").x) if HdProps.has("Wollmaus") else 0.3)

static var _ab_tex: ImageTexture
func _abdruck(p: Vector3, yaw: float, k: float) -> Node3D:
	if _ab_tex == null:
		var im := Image.create(64, 64, false, Image.FORMAT_RGBA8)
		for y in 64:
			for x in 64:
				var q := Vector2(x - 31.5, y - 31.5) / 32.0
				var a := smoothstep(1.0, 0.75, Vector2(q.x / 0.42, (q.y - 0.25) / 0.36).length())
				for z in 5:
					var w := (z - 2) * 0.42
					var c := Vector2(sin(w) * 0.60, 0.22 - cos(w) * 0.72)
					a = maxf(a, smoothstep(1.0, 0.7, ((q - c).rotated(-w) / Vector2(0.10, 0.22)).length()))
				im.set_pixel(x, y, Color(0.62, 0.55, 0.45, a * 0.75))
		im.generate_mipmaps()
		_ab_tex = ImageTexture.create_from_image(im)
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(0.21, 0.21) * k
	mi.mesh = pm
	var m := StandardMaterial3D.new()
	m.albedo_texture = _ab_tex
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 1.0
	mi.material_override = m
	mi.position = p
	mi.rotation.y = yaw
	return mi

func _bilder() -> void:
	var f := []
	for q in [["goyle", "g_goyle"], ["hermine", "g_hermine"], ["cedric", "g_cedric"], ["hagrid", "g_hagrid"], ["lucius", "g_lucius_malfoy"]]:
		if not g.ui.portraits.has(q[0]):
			f.append([q[0], "res://models/%s.glb" % q[1], 0.08, 0.24])
	if not f.is_empty():
		await g.make_portraits(f)

# ---------------- 0 und 1: Tatort und Spuren ----------------
func _tatort() -> void:
	redet = true
	await _bilder()
	await g.say([["filch", "Der Ehrenpokal. WEG. Und da klebt ein Zettel."], ["lucius", "„Die Katze war es. Man hat sie gesehen. Der Fall kommt zu den Akten. Hogwarts, den 3. – L. Malfoy“"],
		["filch", "Den Dritten? Heute ist der VIERTE. Und gestern Abend hab ich ihn noch poliert."], ["norris", "Mrrau!"], ["filch", "Ich weiß, meine Süße. Du klaust keine Pokale. Du haarst nur rein."], ["filch", "Wer war es dann WIRKLICH? Irgendwer hat hier Spuren gelassen. Das tun sie immer. Ich wische sie ja weg."]])
	buch()["s"] = 1
	redet = false
	g.ui.toast("[b]Wer war es wirklich?[/b]\n[font_size=18]Drei Spuren sichern: Kratzer, Abdrücke, Haare.[/font_size]", 3.4)
	g.autosave()

func _spur(k: String) -> void:
	if k in buch().sp:
		return
	redet = true
	match k:
		"kratz":
			await g.say([["filch", "Vier Krallen. Dick wie Löffelstiele."], ["filch", "Meine Süße kratzt FEINER. Das kann ich beweisen. Ich hab's auf beiden Armen."]])
		"pfote":
			g.audio.play("meow", -8.0, 1.1)
			await g.say([["erzaehler", "Mrs. Norris legt ihre Pfote neben den Abdruck. Er ist dreimal so breit. Sie sieht beleidigt aus."], ["filch", "Passt nicht. Und die Zehen zeigen nach AUSSEN. Der läuft wie eine Ente."]])
		"fell":
			await g.say([["filch", "Schwarz. Weich. Riecht nach Erde und … nach Kleingeld."], ["filch", "Mrs. Norris ist grau. Und sie riecht nach Mrs. Norris."]])
	buch().sp.append(k)
	redet = false
	g.audio.play("pickup", -6.0)
	if buch().sp.size() < 3:
		g.ui.toast("Spuren: %d von 3" % buch().sp.size(), 2.0)
		g.autosave()
		return
	await g.say([["filch", "Dicke Krallen, Entenfüße, schwarzes Fell. Das war KEINE Katze. Das war auch kein Schüler. Bei Goyle bin ich mir nicht sicher."],
		["filch", "Apropos. Seit gestern jammern hier drei Leute, dass ihnen etwas fehlt. Die hör ich mir an."]])
	buch()["s"] = 2
	_zeugen()
	g.ui.toast("[b]Drei Zeugen:[/b] Goyle (Kerker), Hermine Granger (Klassenflur), Cedric Diggory (Treppenhaus)", 4.0)
	g.autosave()

# ---------------- 2: Zeugen ----------------
func _zeugen() -> void:
	for k in ZEUGEN:
		if k in buch().z or leute.has(k):
			continue
		var z: Array = ZEUGEN[k]
		var n: Npc = g.make_npc(z[0], z[1], z[2], "student")
		n.set_map(z[3], true)
		n.look_range = 5.0
		leute[k] = n
		_it({ "pos": z[1], "r": 1.8, "label": "%s befragen" % z[3], "cond": func(): return stand() == 2 and not k in buch().z and not redet, "on_done": func(): _zeuge(k) })

func _zeuge(k: String) -> void:
	redet = true
	await _bilder()
	match k:
		"goyle":
			await g.say([["filch", "Name, Haus, was fehlt?"], ["goyle", "Meine Gürtelschnalle. Gold. Die Hose rutscht."], ["filch", "Das SEHE ich. Wer war das?"], ["goyle", "Ein Monster. SO groß!"], ["erzaehler", "Goyle hebt beide Arme. Die Hose nutzt die Gelegenheit."],
				["filch", "Zeig das noch mal. Ohne Arme."], ["goyle", "… So groß wie ein Schuh. Aber es hat GEGUCKT."]])
		"hermine":
			await g.say([["hermine", "Mein silbernes Lesezeichen! Es lag IM Buch, Mr. Filch. Auf Seite 394."], ["filch", "Und?"], ["hermine", "Ein kleines Tier. Schwarz. Es hat eine Schnauze wie ein Schnabel, und es watschelt. Es hat das Buch danach wieder ZUGEKLAPPT."],
				["filch", "Ein Dieb mit Manieren."], ["hermine", "Es steht bestimmt in der Bibliothek, was das ist! Ich könnte …"], ["filch", "Nein."]])
		"cedric":
			await g.say([["cedric", "Guten Tag, Mr. Filch! Schön, dass Sie sich kümmern."], ["filch", "… Was soll das? Warum bist du NETT?"], ["cedric", "Die Taschenuhr von meinem Dad ist weg. Da war so ein kleines Ding. Es hat sie sich in den BAUCH gesteckt."], ["filch", "Gefressen?"],
				["cedric", "Nein, eingesteckt. Wie in eine Tasche. Und dann war es ins Pokalzimmer unterwegs. Es hat gestrahlt vor Glück."]])
	buch().z.append(k)
	redet = false
	g.audio.play("pickup", -6.0)
	var n = leute.get(k)
	leute.erase(k)
	if n:
		g.geht(n)
	if buch().z.size() < 3:
		g.ui.toast("Zeugen: %d von 3" % buch().z.size(), 2.0)
		g.autosave()
		return
	await g.say([["filch", "Klein. Schwarz. Watschelt. Nimmt nur, was glänzt, und steckt es sich in den Bauch."], ["filch", "Bei so etwas gibt es in diesem Schloss genau EINEN, den man fragen muss. Und der ist leicht zu finden. Man folgt dem Schuldbewusstsein."]])
	buch()["s"] = 3
	_hagrid_da()
	g.ui.toast("[b]Jemand Großes[/b] kriecht im Pokalzimmer unter den Vitrinen herum.", 3.6)
	g.autosave()

# ---------------- 3: Hagrid ----------------
func _hagrid_da() -> void:
	if leute.has("hagrid"):
		return
	var h: Npc = g.make_npc("g_hagrid", HAGRID, PI, "adult")
	h.set_map("Rubeus Hagrid", true)
	h.look_range = 4.0
	leute["hagrid"] = h

func _hagrid() -> void:
	redet = true
	await _bilder()
	await g.say([["filch", "Suchen Sie etwas?"], ["hagrid", "Ich? Nö. Nur meine … äh … Handschuhe."], ["filch", "Haben Ihre Handschuhe zufällig schwarzes Fell und einen Schnabel?"], ["hagrid", "… Sin' warme Handschuhe."], ["filch", "HAGRID."],
		["hagrid", "'n Niffler, na gut! Der is' mir aus'm Kasten. Ganz lieber Kerl! Der will nur alles haben, was glitzert."], ["filch", "Meine Katze soll verurteilt werden. Für IHREN Handschuh."], ["hagrid", "Oh. Oh nein. Die arme Katz."],
		["hagrid", "Passen Se auf: Der hat hier irgendwo 'n Loch. Setzen Se die Katze davor. Dann was Blankes hinstellen, blitzblank, und mucksmäuschenstill sein."], ["filch", "Blitzblank kann ich. Mucksmäuschenstill kann ich auch. Wo waren Sie bloß mein ganzes Leben?"], ["hagrid", "… Nebenan?"]])
	buch()["s"] = 4
	redet = false
	var h = leute.get("hagrid")
	leute.erase("hagrid")
	if h:
		g.geht(h)
	g.ui.toast("[b]Der Niffler:[/b] Mrs. Norris [Q] vor sein Loch setzen, dann mit Filch den Köder polieren. Schleichen [C] und warten.", 5.0)
	g.autosave()

# ---------------- 4: Fangen ----------------
func _koeder() -> void:
	if is_instance_valid(pokal):
		pokal.queue_free()
	pokal = _da(HdProps.make("Pokal_Schnatz", KOEDER, 0.6, { "scale": 0.9 }))
	var li := OmniLight3D.new()
	li.light_color = Color(1.0, 0.82, 0.45)
	li.light_energy = 0.7
	li.omni_range = 1.6
	li.position = Vector3(0.15, 0.5, 0.2)
	pokal.add_child(li)
	modus = "drin"
	warte = 3.0
	tipp_t = 0.0
	g.audio.play("success", -14.0, 1.4)
	g.bubble(g.filch, ["Blitzblank. Fast zu schade für einen Dieb.", "Da kann man sich drin rasieren. Wenn man will.", "Noch mal polieren. Ich beschwer mich nicht."].pick_random(), 2.4)

func _tier_hin() -> void:
	if is_instance_valid(tier):
		return
	tier = _da(HdProps.make("Niffler", LOCH + Vector3(0.05, 0, 0), PI / 2, { "scale": 1.15 })) as MeshInstance3D
	tempo = 0.0

func _stoert() -> bool:                                  # Filch ist zu laut oder zu nah
	var F = g.filch
	var d := Vector2(F.global_position.x - tier.global_position.x, F.global_position.z - tier.global_position.z).length()
	if F.speed < 0.25 or (F.sneaking and F.speed < 2.2):
		return d < (0.9 if modus == "raus" else 0.0) or (modus == "raus" and d < 2.6 and not F.sneaking)
	return d < (6.0 if F.speed > 3.2 else 4.2)

func _katze_am_loch() -> bool:
	return Vector2(g.cat.global_position.x - LOCH.x, g.cat.global_position.z - LOCH.z).length() < 1.7 and absf(g.cat.global_position.y - Y) < 1.5

func _process(dt: float) -> void:
	if modus == "" or modus == "fest" or g.state != "play" or stand() != 4:
		return
	var P := Vector2(g.filch.global_position.x - KOEDER.x, g.filch.global_position.z - KOEDER.z)
	if P.length() > 25.0:                                 # niemand mehr da: der Köder bleibt stehen, der Niffler im Loch
		if is_instance_valid(tier):
			tier.queue_free()
			modus = "drin"
		warte = 2.0
		return
	var soll := 0.0
	var hin := Vector3.INF
	match modus:
		"drin":
			tipp_t += dt
			var still: bool = P.length() > 2.6 and (g.filch.speed < 0.25 or g.filch.sneaking)
			warte = warte - dt if still else maxf(warte, 1.2)
			if tipp_t > 9.0 and not still:
				tipp_t = 0.0
				g.ui.toast("Der Niffler traut sich nicht. Weg vom Köder, [C] schleichen oder stillstehen.", 3.0)
			if warte <= 0.0:
				_tier_hin()
				modus = "raus"
				g.audio.play("quietsch", -16.0, 2.2)
		"raus":
			soll = 1.25
			hin = KOEDER
			if _stoert():
				_flucht("Er hat dich gehört!")
			elif _weg(KOEDER) < 0.42:
				modus = "klaut"
				warte = 6.0
		"klaut":
			warte -= dt
			if warte <= 0.0:
				g.audio.play("schlupp", -6.0, 1.5)
				g.bubble(tier, "[i]schmatz[/i]", 1.0)
				pokal.queue_free()
				_flucht("Der Köder ist weg! Beim nächsten Mal zupacken, solange er am Pokal ist.")
			elif _stoert() and g.filch.speed > 3.2:
				_flucht("")
		"flieht":
			soll = 4.6
			hin = LOCH + Vector3(0.25, 0, 0)
			if _katze_am_loch() and _weg(LOCH) < 1.9:
				modus = "starr"
				warte = 9.0
				g.audio.play("meow", -4.0, 0.8)
				g.bubble(g.cat, "MRRROAU.", 1.8)
				g.ui.toast("Mrs. Norris versperrt das Loch! Jetzt zupacken!", 3.0)
			elif _weg(LOCH) < 0.35:
				tier.queue_free()
				modus = "" if not is_instance_valid(pokal) or pokal.is_queued_for_deletion() else "drin"
				warte = 5.0
				return
		"starr":
			warte -= dt
			if warte <= 0.0 or not _katze_am_loch():
				modus = "flieht"
				if _katze_am_loch():                          # er drückt sich an ihr vorbei
					tier.queue_free()
					modus = "" if not is_instance_valid(pokal) or pokal.is_queued_for_deletion() else "drin"
					warte = 4.0
					g.ui.toast("Er ist an Mrs. Norris vorbeigeschlüpft. Noch mal!", 2.4)
					return
	if not is_instance_valid(tier):
		return
	tempo = lerpf(tempo, soll, 1.0 - exp(-9.0 * dt))
	if hin != Vector3.INF:
		var d := Vector3(hin.x - tier.global_position.x, 0, hin.z - tier.global_position.z)
		tier.global_position += d.normalized() * minf(tempo * dt, d.length())
		tier.rotation.y = lerp_angle(tier.rotation.y, atan2(d.x, d.z), 1.0 - exp(-10.0 * dt))
	phase += dt * (3.0 + tempo * 11.0)
	var k := clampf(tempo / 1.6, 0.0, 1.0)
	tier.rotation.z = sin(phase) * 0.14 * k                  # er watschelt
	tier.set_instance_shader_parameter("phase", phase)
	tier.set_instance_shader_parameter("gang", 0.75 * k)
	tier.set_instance_shader_parameter("kopf", Vector2(-0.35 + 0.25 * sin(phase * 2.4), 0.12 * sin(phase * 0.7)) if modus == "klaut" else (Vector2(0.12, 0.5 * sin(phase * 0.6)) if modus == "starr" else Vector2(0.06 * sin(phase * 2.0), 0.0)))
	tier.global_position.y = Y + absf(sin(phase)) * 0.012 * k

func _weg(p: Vector3) -> float:
	return Vector2(tier.global_position.x - p.x, tier.global_position.z - p.z).length()

func _flucht(warum: String) -> void:
	modus = "flieht"
	g.audio.play("quietsch", -10.0, 2.6)
	if warum != "":
		g.ui.toast(warum, 2.6)

func _packen() -> void:
	if modus == "starr" or (modus == "flieht" and _katze_am_loch() and _weg(LOCH) < 2.2):
		await _gefangen()
		return
	gepackt += 1
	g.audio.play("schlupp", -6.0, 1.3)
	g.bubble(g.filch, ["HAB ich dich! … Nein. NEIN!", "Der ist glitschig wie Snapes Haare!", "Er hat mich ANGELÄCHELT. Frechheit."][mini(gepackt - 1, 2)], 2.2)
	if gepackt == 1:
		g.add_sickel(2, "Aus dem Beutel gefallen")
	_flucht("Er rennt zum Loch!" if _katze_am_loch() else "Er rennt zum Loch! Da müsste Mrs. Norris [Q] sitzen …")

func _gefangen() -> void:
	modus = "fest"
	g.control_lock = true
	await _bilder()
	var F: Vector3 = g.filch.global_position
	var yaw: float = g.filch.yaw
	var halt := F + Vector3(sin(yaw), 0, cos(yaw)) * 0.42 + Vector3(0, 1.22, 0)
	tier.rotation = Vector3(PI * 0.5, yaw + PI, 0)               # kopfüber, am Bauch gekitzelt
	tier.global_position = halt
	g.filch.carried = tier
	g.audio.play("meow", -8.0, 1.2)
	const BEUTE := ["Niffler_Beute", "Niffler_Beute", "Muenzstapel", "Niffler_Beute", "Abzeichen_P", "Pokal_C", "Niffler_Beute", "Siegelring"]
	for i in BEUTE.size():
		var nm: String = BEUTE[i]
		if not HdProps.has(nm):
			nm = "Niffler_Beute"
		var gr := { "Pokal_C": 0.75, "Siegelring": 1.6, "Abzeichen_P": 1.0 }
		var m := HdProps.make(nm, halt + Vector3(0, -0.2, 0), randf() * TAU, { "scale": float(gr.get(nm, randf_range(0.6, 1.0))) })
		_da(m)
		var tw := create_tween()
		tw.tween_property(m, "global_position", Vector3(halt.x + randf_range(-0.42, 0.42), F.y + 0.006, halt.z + randf_range(-0.42, 0.42)), 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		g.audio.play("clank" if nm != "Pokal_C" else "blech1", -12.0, randf_range(1.5, 2.4) if nm != "Pokal_C" else 1.0)
		tier.position.y += 0.05 if i % 2 == 0 else -0.05
		await get_tree().create_timer(0.42).timeout
	await g.say([["filch", "Gürtelschnalle. Lesezeichen. Taschenuhr. Percys Abzeichen. Und da ist der POKAL!"], ["erzaehler", "Der Niffler hängt kopfüber und macht ein unschuldiges Gesicht. Es klimpert noch einmal."],
		["filch", "Und ein … Siegelring? „L. M.“"], ["filch", "Was macht der Ring vom Schulbeiratsvorsitzenden NACHTS in meinem Pokalzimmer?"], ["norris", "Mrrrau."],
		["filch", "Du hast recht, meine Süße. Der wollte den Pokal selber holen und dir in die Schuhe schieben. Den Zettel hatte er schon fertig. Und dann war der Kleine hier SCHNELLER."],
		["filch", "Den Ring heb ich auf. Für die Verhandlung."]])
	g.filch.carried = null
	var h: Npc = g.make_npc("g_hagrid", Vector3(325.0, Y, -11.9), PI, "adult")
	h.set_map("Rubeus Hagrid", true)
	h.look_target = g.filch
	await g.say([["hagrid", "Da is' er ja! Hat er sich benommen?"], ["filch", "Er hat ein Schloss ausgeraubt."], ["hagrid", "Is' halt fleißig. Komm her, mein Kleiner. … Gib die Knöpfe wieder her. GIB SE HER."]])
	tier.queue_free()
	tier = null
	g.geht(h)
	buch()["s"] = 5
	_luecke(false)
	modus = ""
	g.control_lock = false
	g.add_sickel(15, "Finderlohn: Schnalle, Lesezeichen, Uhr, Abzeichen, Pokal")
	g.ruf.add_rescue(7, "Es war ein Niffler. Und Malfoys Ring war auch da")
	g.ruf.add("schueler", 4.0, "Der Hausmeister hat etwas ZURÜCKGEGEBEN")
	g.erfolge.gib("werwars")
	g.autosave()
	for i in its:
		g.remove_interact(i)
	its.clear()

# ---------------- Verhandlung ----------------
static func gericht(g_, hall: GreatHall, leute_: Dictionary, szene: Callable) -> float:
	if int(g_.ruf.wege.get("werwars", {}).get("s", 0)) < 5:
		return 0.0
	await szene.call(leute_, [["lucius", "Und der Ehrenpokal des Schulbeirats! GESTOHLEN! Von DIESER KATZE!"], ["filch", "Ihre Anzeige ist vom Dritten. Der Pokal war aber erst am VIERTEN weg."], ["lucius", "… Ich bin ein vorausschauender Mensch."],
		["filch", "Und das hier lag auch dabei. Ein Siegelring. „L. M.“ Nachts. In MEINEM Pokalzimmer."], ["lucius", "Den habe ich dort … verloren. Beim … Staubwischen."]])
	var tisch := Vector3(-0.5, 1.305, -GreatHall.L + 2.45)
	var n := HdProps.make("Niffler", tisch, 0.3)
	hall.root.add_child(n)
	leute_["niffler"] = n
	g_.audio.play("quietsch", -10.0, 2.4)
	await szene.call(leute_, [["erzaehler", "Aus Hagrids Mantel klettert etwas Kleines, Schwarzes auf den Richtertisch. Es nimmt den Ring. Dann nimmt es Malfoys Manschettenknöpfe."], ["lucius", "Das … das ist MEIN … NEHMEN SIE ES WEG!"],
		["umbridge", "Hem, hem. Meine BROSCHE!"], ["hagrid", "'tschuldigung. Der is' noch in der Ausbildung."], ["dumbledore", "Ein gründlicher Zeuge. Er nimmt es sehr genau. Genau genommen nimmt er alles."], ["filch", "DAS ist der Dieb. Und meine Katze hat ihn GESTELLT. Fürs Protokoll!"]])
	leute_.erase("niffler")
	n.queue_free()
	return 10.0
