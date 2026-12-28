# „Der Leumund“ (freies Frühjahr im ersten Jahr, tagsüber): Vier Lehrer schreiben ein gutes Wort für Mrs. Norris, wenn Filch ihnen vorher einen Wunsch erfüllt.
# McGonagall: fünf entlaufene Tassen fangen · Flitwick: vier schwebende Sachen von der Decke holen · Snape: im Kerker ist es zu hell · Trelawney: eine Weissagung muss eintreffen.
# In der Verhandlung liest Dumbledore die Zeugnisse vor. ruf.wege.leumund = { gefragt: [], unter: [] }
class_name Leumund
extends Node3D

const IDS := ["mcgonagall", "flitwick", "snape", "trelawney"]
const WER := {
	"mcgonagall": { "name": "Professor McGonagall", "ort": Vector3(280.0, Annex.Y0, 1.4), "dreh": -PI / 2, "modell": "g_mcgonagall", "wo": "Klassenflur, vor dem Klassenzimmer für Verwandlung", "wunsch": "Fünf Tassen einfangen, die einmal Mäuse waren.",
		"bitte": [["mcgonagall", "Argus. Meine Erstklässler sollten heute Mäuse in Teetassen verwandeln."], ["filch", "Und?"], ["mcgonagall", "Es sind Tassen. Sie LAUFEN nur noch."], ["filch", "Durch MEINEN Flur?!"],
			["mcgonagall", "Bringen Sie mir alle fünf, und ich schreibe Ihrer Katze ein Leumundszeugnis. Ein ehrliches."], ["norris", "Mrrr."], ["mcgonagall", "Und NICHT fressen."]],
		"dank": [["mcgonagall", "Vier, fünf. Eine hat noch Schnurrhaare. Null Punkte für Longbottom."], ["mcgonagall", "Ihre Unterschrift, Argus. Also meine. Für Ihre Katze."], ["filch", "Was schreiben Sie denn da rein?"], ["mcgonagall", "Die Wahrheit. Keine Sorge. Sie ist erstaunlich kurz."]],
		"zeugnis": "„Die Katze ist streng, pünktlich und haart. Ich sehe darin nichts Verwerfliches.“ Gezeichnet, McGonagall." },
	"flitwick": { "name": "Professor Flitwick", "ort": Vector3(280.4, Annex.Y0, -9.4), "dreh": -PI / 2, "modell": "g_flitwick", "wo": "Klassenflur, vor dem Klassenzimmer für Zauberkunst", "wunsch": "Vier Sachen von der Decke holen, die niemand mehr herunterzaubern kann.",
		"bitte": [["flitwick", "Argus! Schauen Sie nur, wie schön sie SCHWEBEN!"], ["filch", "Wer hat das da hochgehängt?"], ["flitwick", "Die Erstklässler! Alle! Zum ersten Mal!"], ["flitwick", "Nur … sie wissen nicht, wie man es wieder herunterholt. Und ich komme selbst mit den Büchern nicht dran."],
			["filch", "Zauberer. Alle zusammen. Und am Ende braucht ihr einen mit einem BESENSTIEL."]],
		"dank": [["flitwick", "Der Globus! Nevilles Krötenkübel! Mein Lieblingsbuch! Und die Socke von Seamus!"], ["filch", "Die können Sie behalten."], ["flitwick", "Ein Zeugnis für die Katze? Aber mit Vergnügen! Halten Sie mich mal hoch, ich brauche den Tisch."], ["erzaehler", "Filch hält Professor Flitwick hoch. Keiner von beiden wird je darüber sprechen."]],
		"zeugnis": "„Sie hat mich zweimal für eine Maus gehalten. Und beide Male wieder losgelassen. Das nenne ich Charakter!“ Gezeichnet, Flitwick." },
	"snape": { "name": "Professor Snape", "ort": Vector3(-21.9, Annex.Y0, -11.6), "dreh": 0.5, "modell": "g_snape", "wo": "Im Kerker, ganz hinten bei der Kettenkammer", "wunsch": "Fünf Fackeln im Kerker löschen. Es ist ihm zu hell.",
		"bitte": [["snape", "Filch."], ["filch", "Professor."], ["snape", "Fällt Ihnen etwas auf."], ["filch", "Nein?"], ["snape", "Genau. Man SIEHT etwas. Seit Ostern brennen hier sieben Fackeln. Die Schüler finden neuerdings den Weg zu meinem Unterricht."],
			["snape", "Löschen Sie fünf. Dann reden wir über Ihre … Katze."]],
		"dank": [["snape", "…"], ["filch", "Professor? Sind Sie noch da?"], ["snape", "Hinter Ihnen."], ["filch", "WAH!"], ["snape", "Endlich. Es ist wieder ein KERKER."], ["erzaehler", "Professor Snape unterschreibt. Im Dunkeln. Ohne hinzusehen. Es ist trotzdem die schönste Schrift im ganzen Schloss."]],
		"zeugnis": "„Sie redet nicht.“ … Das ist der ganze Brief. Gezeichnet, Snape." },
	"trelawney": { "name": "Professor Trelawney", "ort": Vector3(31.0, Annex.Y0 + 15.0, 22.7), "dreh": PI, "modell": "g_trelawney", "wo": "Treppenhaus, dritter Stock, vor dem Astronomieturm", "wunsch": "Ihre Weissagung muss eintreffen. Alle drei Teile.",
		"bitte": [["trelawney", "Ich habe Sie ERWARTET."], ["filch", "Ich wische hier jeden Tag."], ["trelawney", "Heute sprach das Auge zu mir. Eine dunkle Katze kreuzt meinen Weg! Porzellan ZERSPRINGT! Und ein Mann ohne Stab spricht die Wahrheit!"], ["filch", "Aha. Und wann?"],
			["trelawney", "(schnieft) Das sagen sie alle. Seit elf Jahren sage ich voraus. Es trifft nur nie etwas EIN."], ["filch", "… Eine Katze hätte ich da."]],
		"dank": [["trelawney", "Alle DREI! An EINEM Tag! Ich bin eine SEHERIN!"], ["filch", "Unheimlich. Ganz unheimlich. Unterschreiben Sie hier."], ["trelawney", "Das habe ich KOMMEN sehen!"], ["norris", "Mrau."]],
		"zeugnis": "„Ich habe ihren Tod vorausgesehen. Neunmal. Sie hat ihn jedes Mal versäumt.“ Gezeichnet, Trelawney." },
}
const DECKE := [["Globus", Vector3(277.4, 0, -6.4), 0.8], ["Socke", Vector3(279.2, 0, -12.6), 1.5], ["Buch", Vector3(278.0, 0, -16.2), 1.5], ["Kroetenkuebel", Vector3(279.8, 0, -18.6), 0.7]]
const WAHR := [["„Ich finde Ihren Turm sehr gemütlich.“", false], ["„Es riecht bei Ihnen nach Sherry.“", true], ["„Ich glaube an jedes Ihrer Worte.“", false]]

var g
var fr
var an
var its: Array = []
var leute := {}
var dinge: Array = []                      # aufgestellte Kleinteile
var tassen: Array = []                     # { n, p, r, t, rennt, fest }
var hoch: Array = []                       # { n, p, ph, i }
var gefangen := 0
var geholt := 0
var geloescht: Array = []                  # Nummern in castle.torches
var omen := {}                             # katze, tasse, wahr
var rng := RandomNumberGenerator.new()
var zt := 0.0

func setup(game, f) -> void:
	g = game
	fr = f
	an = f.annex
	name = "Leumund"

func buch() -> Dictionary:
	if not g.ruf.wege.has("leumund"):
		g.ruf.wege["leumund"] = { "gefragt": [], "unter": [] }
	return g.ruf.wege["leumund"]

func zeit() -> bool:
	return int(g.chapter) == 4 and g.frei_phase and an != null

func fertig() -> bool:
	return g.ruf.wege.has("leumund") and buch().unter.size() >= IDS.size()

func liste() -> Array:
	if not zeit():
		return []
	var b := buch()
	var d := "Vier Lehrer würden ein gutes Wort für Mrs. Norris einlegen, schwarz auf weiß. Aber umsonst ist an dieser Schule nur der Kürbissaft: Jeder hat einen Wunsch. In der Verhandlung werden die Zeugnisse vorgelesen.\n"
	for k in IDS:
		d += "\n• [b]%s:[/b] %s" % [WER[k].name, "[color=#3f7d3a]hat unterschrieben[/color]" if k in b.unter else (WER[k].wunsch if k in b.gefragt else "[i]%s[/i]" % WER[k].wo)]
	return [{ "id": "leumund", "title": "Der Leumund (%d von %d)" % [b.unter.size(), IDS.size()], "area": "rettung", "status": "done" if fertig() else ("zu" if g.dark_level else "open"), "pay": "Rettungspunkte je Unterschrift, 12 Sickel am Ende", "desc": d, "spawn": Callable() }]

func ziel() -> Vector3:
	for k in IDS:
		if not k in buch().unter:
			return WER[k].ort
	return WER.mcgonagall.ort

func spawn() -> void:
	_licht_an()
	for i in its:
		g.remove_interact(i)
	its.clear()
	for l in [leute.values(), dinge, tassen.map(func(t): return t.n), hoch.map(func(h): return h.n)]:
		for n in l:
			if is_instance_valid(n):
				n.queue_free()
	leute.clear()
	dinge.clear()
	tassen.clear()
	hoch.clear()
	omen.clear()
	gefangen = 0
	geholt = 0
	if not zeit() or fertig() or g.dark_level:
		return
	for k in IDS:
		if k in buch().unter:
			continue
		var n: Npc = g.make_npc(WER[k].modell, WER[k].ort, WER[k].dreh, "adult")
		n.set_map(WER[k].name, true)
		n.look_range = 4.5
		leute[k] = n
		its.append(g.add_interact({ "pos": WER[k].ort, "r": 1.7, "who": "filch", "extra": true, "immer": true, "rang": -0.4, "sound": "", "label": "Mit %s reden" % WER[k].name, "on_done": func(): _reden(k) }))
		if k in buch().gefragt:
			_los(k)

# ---------------- Reden ----------------
func _reden(k: String) -> void:
	var fehlt: Array = IDS.filter(func(q): return leute.has(q) and not g.ui.portraits.has(q))
	if not fehlt.is_empty():
		await g.make_portraits(fehlt.map(func(q): return [q, "res://models/%s.glb" % WER[q].modell, 0.08, 0.24]))
	var b := buch()
	if not k in b.gefragt:
		b.gefragt.append(k)
		await g.say(WER[k].bitte)
		_los(k)
		g.autosave()
		return
	if k == "trelawney" and omen.has("katze") and omen.has("tasse") and not omen.has("wahr"):
		await _wahrheit()
	if not _geschafft(k):
		await g.say([[k, _stand(k)]])
		return
	b.unter.append(k)
	await g.say(WER[k].dank)
	if k == "snape":
		_licht_an()
	g.audio.play("stempel", -4.0)
	g.ui.toast("[b]Unterschrift:[/b] %s" % WER[k].name, 2.6)
	g.ruf.add_rescue(3, "Ein gutes Wort für Mrs. Norris")
	if fertig():
		await g.say([["filch", "Vier Unterschriften. Vier Lehrer. Und alle vier finden dich GUT."], ["norris", "Mrr."], ["filch", "Bei mir hat das damals keiner unterschrieben."]])
		g.add_sickel(12, "Leumund beisammen")
		g.ruf.add_rescue(6, "Vier Lehrer stehen für Mrs. Norris ein")
		g.erfolge.gib("leumund")
	g.autosave()
	if leute.has(k):
		var n = leute[k]
		leute.erase(k)
		g.geht(n)
	for i in its.duplicate():
		if i.label is String and WER[k].name in i.label:
			g.remove_interact(i)
			its.erase(i)

func _geschafft(k: String) -> bool:
	match k:
		"mcgonagall": return gefangen >= 5
		"flitwick": return geholt >= DECKE.size()
		"snape": return geloescht.size() >= 5
	return omen.has("wahr")

func _stand(k: String) -> String:
	match k:
		"mcgonagall": return "Noch keine einzige, Argus? Sie sind klein, weiß und haben einen Henkel." if gefangen == 0 else "Es fehlen noch %d. Ich höre sie klappern." % (5 - gefangen)
		"flitwick": return "Sie schweben noch! Stellen Sie sich genau darunter, und dann hoch mit dem Besen!"
		"snape": return "Ich sehe noch Ihr Gesicht, Filch. Es ist also zu hell."
	return "Das Auge sieht es noch vor sich: %s" % ("Eine dunkle Katze. Ganz nah an mir vorbei!" if not omen.has("katze") else "Porzellan zerspringt! Ganz in der Nähe …")

func _los(k: String) -> void:
	match k:
		"mcgonagall": _tassen_los()
		"flitwick": _decke_los()
		"snape": _fackeln_los()
		"trelawney": _omen_los()

# ---------------- McGonagall: Tassen mit Beinen ----------------
func _tassen_los() -> void:
	if not tassen.is_empty():
		return
	var rosa := StandardMaterial3D.new()
	rosa.albedo_color = Color(0.72, 0.45, 0.42)
	rosa.roughness = 0.8
	for i in 5:
		var n := Node3D.new()
		add_child(n)
		n.add_child(HdProps.make("Teetasse", Vector3(0, 0.06, 0), 0.0, { "scale": 1.5 }))
		for f in 4:                                    # vier Mäusebeinchen und ein Schwanz
			var b := MeshInstance3D.new()
			var c := CapsuleMesh.new()
			c.radius = 0.011
			c.height = 0.085
			c.radial_segments = 6
			c.rings = 2
			b.mesh = c
			b.material_override = rosa
			b.position = Vector3(-0.045 if f % 2 else 0.045, 0.04, -0.045 if f < 2 else 0.045)
			n.add_child(b)
		for s in 5:
			var b := MeshInstance3D.new()
			var c := CapsuleMesh.new()
			c.radius = 0.010 - 0.0014 * s
			c.height = 0.07
			c.radial_segments = 6
			c.rings = 2
			b.mesh = c
			b.material_override = rosa
			b.position = Vector3(0.012 * sin(s * 1.4), 0.07 + 0.012 * s, -0.09 - 0.05 * s)
			b.rotation.x = PI / 2 - 0.2
			n.add_child(b)
		var p := Vector3(rng.randf_range(276.8, 281.0), Annex.Y0, -18.0 + i * 6.5)
		n.global_position = p
		var t := { "n": n, "p": p, "r": rng.randf() * TAU, "t": rng.randf() * 2.0, "rennt": false, "fest": false }
		tassen.append(t)
		t["it"] = g.add_interact({ "pos": func(): return t.p, "r": 1.25, "who": "any", "extra": true, "rang": -0.6, "hold": 0.0, "anim": "pickup", "sound": "", "label": "Tasse fangen", "cond": func(): return not t.fest, "on_done": func(): _tasse_da(t) })
		its.append(t.it)

func _tasse_da(t: Dictionary) -> void:
	if t.fest:
		return
	t.fest = true
	gefangen += 1
	g.remove_interact(t.it)
	its.erase(t.it)
	(t.n as Node3D).visible = false
	g.audio.play("klirr0", -12.0)
	g.ui.toast("Tassen: %d von 5%s" % [gefangen, "\n[font_size=18]Zurück zu Professor McGonagall.[/font_size]" if gefangen >= 5 else ""], 2.0)
	if gefangen < 5:
		g.bubble(g.active, (["Mrau!"] if g.active != g.filch else ["Hab ich dich. Henkel und alles.", "Halt STILL, du bist GESCHIRR!", "Die hat mich GEBISSEN. Eine TASSE!", "Früher hat man aus so was Tee getrunken."]).pick_random(), 2.0)

func _tassen_lauf(dt: float) -> void:
	var a: Vector3 = g.active.global_position
	for t in tassen:
		if t.fest or not is_instance_valid(t.n):
			continue
		var weg: Vector3 = t.p - a
		weg.y = 0.0
		var nah := weg.length() < (3.4 if g.active == g.filch else 2.2)      # vor der Katze erstarren sie eher
		t.t -= dt
		if t.t <= 0.0:                                      # laufen und verschnaufen im Wechsel
			t.rennt = not t.rennt
			t.t = rng.randf_range(0.8, 1.5) if t.rennt else rng.randf_range(0.7, 1.4)
			t.r = (atan2(weg.x, weg.z) + rng.randf_range(-0.7, 0.7)) if nah else rng.randf() * TAU
		if t.rennt:
			var v := 3.6 if nah else 1.2
			var q: Vector3 = t.p + Vector3(sin(t.r), 0, cos(t.r)) * v * dt
			if g.castle.blocked(q.x, q.z, Annex.Y0 + 0.1, 0.16) or q.x < 275.5 or q.x > 282.4 or q.z < -21.0 or q.z > 13.0:
				t.r += PI * 0.6
			else:
				t.p = q
		var n: Node3D = t.n
		n.global_position = t.p + Vector3(0, absf(sin(zt * 16.0 + t.p.x)) * 0.05 if t.rennt else 0.0, 0)
		n.rotation.y = lerp_angle(n.rotation.y, t.r, minf(1.0, dt * 9.0))
		n.rotation.z = sin(zt * 22.0) * 0.10 if t.rennt else sin(zt * 30.0) * 0.015

# ---------------- Flitwick: Schwebendes ----------------
func _decke_los() -> void:
	if not hoch.is_empty():
		return
	for i in DECKE.size():
		var q: Array = DECKE[i]
		var n: Node3D = HdProps.make(q[0], Vector3.ZERO, 0.0, { "scale": q[2] })
		add_child(n)
		var h := { "n": n, "m": q[1] + Vector3(0, Annex.Y0 + 3.0, 0), "p": q[1] + Vector3(0, Annex.Y0, 0), "ph": i * 1.7, "ab": false }
		hoch.append(h)
		h["it"] = g.add_interact({ "pos": func(): return Vector3(h.p.x, Annex.Y0, h.p.z), "r": 0.95, "who": "filch", "extra": true, "rang": -0.8, "hold": 0.7, "sound": "", "label": "Mit dem Besenstiel herunterholen", "cond": func(): return not h.ab, "on_done": func(): _runter(h) })
		its.append(h.it)

func _decke_lauf() -> void:
	for h in hoch:
		if h.ab or not is_instance_valid(h.n):
			continue
		var p: Vector3 = h.m + Vector3(sin(zt * 0.55 + h.ph) * 1.3, sin(zt * 1.3 + h.ph) * 0.14, cos(zt * 0.42 + h.ph * 2.0) * 1.1)
		h.p = p
		(h.n as Node3D).global_position = p
		(h.n as Node3D).rotation = Vector3(sin(zt * 0.7 + h.ph) * 0.4, zt * 0.5 + h.ph, cos(zt * 0.6 + h.ph) * 0.3)

func _runter(h: Dictionary) -> void:
	if h.ab:
		return
	h.ab = true
	geholt += 1
	g.remove_interact(h.it)
	its.erase(h.it)
	var n: Node3D = h.n
	g.audio.play("whoosh", -12.0)
	var tw := create_tween()
	tw.tween_property(n, "global_position:y", Annex.Y0 + 0.25, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		g.audio.play("pickup", -6.0)
		n.visible = false)
	g.ui.toast("Heruntergeholt: %d von %d%s" % [geholt, DECKE.size(), "\n[font_size=18]Zurück zu Professor Flitwick.[/font_size]" if geholt >= DECKE.size() else ""], 2.0)
	if geholt < DECKE.size():
		g.bubble(g.filch, ["Wingardium BESENSTIEL.", "Runter da. Das ist eine DECKE, kein Regal.", "Kein Zauberstab. Trotzdem fällt's."][geholt - 1], 2.2)

# ---------------- Snape: zu hell ----------------
func _fackeln() -> Array:                                   # die Fackeln im Kerkergang
	var r: Array = []
	for i in g.castle.torches.size():
		var p: Vector3 = g.castle.torches[i].pos
		if p.x > -23.5 and p.x < -18.5 and p.z > -14.0 and p.z < 24.0 and absf(p.y - Annex.Y0 - 2.1) < 1.0:
			r.append(i)
	return r

func _fackeln_los() -> void:
	for i in _fackeln():
		var p: Vector3 = g.castle.torches[i].pos
		var it := {}
		it = g.add_interact({ "pos": Vector3(clampf(p.x, -22.3, -19.7), Annex.Y0, p.z), "r": 1.4, "who": "filch", "extra": true, "rang": -0.2, "hold": 0.6, "anim": "tinker", "sound": "", "label": "Fackel löschen", "cond": func(): return not i in geloescht and geloescht.size() < 5, "on_done": func(): _aus(i) })
		its.append(it)

func _aus(i: int) -> void:
	if i in geloescht:
		return
	geloescht.append(i)
	g.castle.fackel(i, false)
	g.audio.play("zischen", -10.0)
	g.ui.toast("Fackeln aus: %d von 5%s" % [geloescht.size(), "\n[font_size=18]Zurück zu Professor Snape. Falls du ihn findest.[/font_size]" if geloescht.size() >= 5 else ""], 2.0)
	if geloescht.size() in [1, 3]:
		g.bubble(g.filch, "Neunzehn Jahre zünde ich die an. Und JETZT ist es zu hell." if geloescht.size() == 1 else "Im Dunkeln sieht man wenigstens den Dreck nicht.", 2.6)

func _licht_an() -> void:
	for i in geloescht:
		g.castle.fackel(i, true)
	geloescht.clear()

# ---------------- Trelawney: Die Weissagung ----------------
const TISCHCHEN := Vector3(32.7, Annex.Y0 + 15.0, 23.3)
func _omen_los() -> void:
	if not dinge.is_empty():
		return
	var ho := HdProps.make("Hocker", TISCHCHEN, 0.4)
	add_child(ho)
	dinge.append(ho)
	var ta := HdProps.make("Teetasse_Rosa", TISCHCHEN + Vector3(0, HdProps.size("Hocker").y, 0), 0.8, { "scale": 1.3 })
	add_child(ta)
	dinge.append(ta)
	its.append(g.add_interact({ "pos": TISCHCHEN, "r": 1.3, "who": "filch", "extra": true, "rang": -0.8, "hold": 0.5, "sound": "", "label": "Tasse „aus Versehen“ herunterstoßen", "cond": func(): return not omen.has("tasse"), "on_done": func(): _omen("tasse", ta) }))

func _omen(k: String, ta: Node3D = null) -> void:
	if omen.has(k) or not k in ["katze", "tasse"]:
		return
	omen[k] = true
	if ta != null:
		var tw := create_tween()
		tw.tween_property(ta, "position", ta.position + Vector3(0.35, -HdProps.size("Hocker").y, -0.2), 0.32).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(ta, "rotation:z", -2.2, 0.32)
		tw.tween_callback(func():
			g.audio.play("klirr1", -3.0)
			ta.visible = false
			for q in 3:
				var s := HdProps.make("Splitter_A" if q % 2 else "Splitter_B", ta.position + Vector3(0.12 * q - 0.1, 0.01, 0.09 * (q % 2)), q * 1.9, { "scale": 0.5 })
				add_child(s)
				dinge.append(s))
	var tr = leute.get("trelawney")
	if tr:
		g.bubble(tr, "Eine KATZE! Dunkel wie die NACHT!" if k == "katze" else "PORZELLAN! Es ZERSPRINGT!", 2.6)
	g.ui.toast("Weissagung: %d von 3 eingetroffen%s" % [omen.size(), "\n[font_size=18]Jetzt fehlt nur noch die Wahrheit. Rede mit ihr.[/font_size]" if omen.size() >= 2 else ""], 2.4)

func _wahrheit() -> void:
	var c: int = await g.choose("Ein Mann ohne Stab spricht die Wahrheit …", WAHR.map(func(w): return w[0]), "Professor Trelawney hält sich die Ohren zu. Mit gespreizten Fingern.", false)
	if WAHR[c][1]:
		omen["wahr"] = true
		await g.say([["filch", "Es riecht bei Ihnen nach SHERRY. Immer."], ["trelawney", "… Die WAHRHEIT! Er hat sie GESPROCHEN!"]])
	else:
		await g.say([["trelawney", "Das war … nett. Aber es war nicht die Wahrheit. Ich spüre so etwas."], ["filch", "Na gut. Dann eben anders."]])

# ----------------
func _process(dt: float) -> void:
	if g == null or leute.is_empty() and geloescht.is_empty():
		return
	zt += dt
	if g.ui.dialog_active or g.active == null:
		return
	if not tassen.is_empty() and absf(g.active.global_position.x - 279.0) < 40.0:
		_tassen_lauf(dt)
	if not hoch.is_empty():
		_decke_lauf()
	if "trelawney" in buch().gefragt and leute.has("trelawney") and not omen.has("katze") and g.active != g.filch and g.active.global_position.distance_to(WER.trelawney.ort) < 1.9:
		_omen("katze")

# In der Verhandlung: Dumbledore liest die Zeugnisse vor
static func gericht(g_) -> Array:
	var u: Array = g_.ruf.wege.get("leumund", {}).get("unter", [])
	if u.is_empty():
		return []
	var r: Array = [["dumbledore", "Bevor wir beginnen: Mir wurde ein Umschlag unter der Tür durchgeschoben. Er riecht nach Hering."]]
	for k in IDS:
		if k in u:
			r.append(["dumbledore", WER[k].zeugnis])
	r.append(["lucius", "Das ist … höchst unüblich."] if u.size() < 4 else ["lucius", "VIER Lehrer?! Mein Sohn hat in diesem Jahr nicht EINE Unterschrift bekommen!"])
	return r
