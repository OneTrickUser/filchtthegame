# Das Jahreszeugnis: Am Ende jedes Schuljahrs wird auch der Hausmeister benotet – nach dem, was er wirklich getan hat.
# Gezählt wird in ruf.wege.zg (wird mit gespeichert und zu Beginn jedes Schuljahrs geleert), die Noten stehen in ruf.wege.zeugnis[Jahr].
class_name Zeugnis
extends RefCounted

const NOTEN := ["O", "E", "A", "M", "S", "T"]
const NAMEN := ["Ohnegleichen", "Erwartungen übertroffen", "Annehmbar", "Mies", "Schrecklich", "Troll"]
# Fach, Kennung, Bemerkung je Note (O … T)
const FAECHER := [
	["Bodenpflege", "putzen", ["Man kann vom Boden essen. Mr. Longbottom hat es getan.", "Glänzt. Drei Schüler sind ausgerutscht. Kein Zufall?", "Sauber, wo man hinsieht. Man sehe nicht hinter die Rüstungen.", "Der Mopp war öfter zu sehen als benutzt.", "Der Staub hat inzwischen einen Vertrauensschüler.", "Selbst nach dem Troll war der Boden sauberer."]],
	["Ordnung und Disziplin", "ordnung", ["Selbst Peeves hat einmal „Entschuldigung“ gesagt.", "Der Aktenschrank braucht einen Aktenschrank.", "Ordentliche Beute. Noch Platz in den Schubladen.", "Schüler berichten, sie hätten Mr. Filch „kaum bemerkt“.", "Die Stinkbomben hatten ein gutes Jahr.", "Mr. Filch wurde selbst dreimal ermahnt."]],
	["Benehmen gegenüber dem Kollegium", "lehrer", ["Vorbildlich. Professor Flitwick hat geweint.", "Höflich, wenn auch durch die Zähne.", "Grüßt. Meistens zurück.", "Bezeichnete die Lehrerkonferenz als „Kaffeeklatsch mit Zauberstäben“.", "Das Kollegium bittet um Abstand. Schriftlich.", "Professor Snape nennt ihn „unerfreulich“. SNAPE."]],
	["Umgang mit Schülern", "schueler", ["Wird gegrüßt. Freiwillig. Bitte untersuchen lassen.", "Verdächtig beliebt.", "Die Schüler fürchten ihn nur noch montags.", "Es wird geflüstert. Nichts davon ist druckbar.", "Kinder wechseln den Korridor. Und das Haus.", "Bemerkung Mr. Filch: „Endlich eine Bestnote.“"]],
	["Pflege magischer Hauskatzen", "katze", ["Mrs. Norris hat dieses Zeugnis selbst beglaubigt. Siehe Pfote.", "Schnurrt auf Nachfrage.", "Gefüttert, gebürstet, gelobt.", "Die Katze wünscht mehr Zeit zu zweit.", "Die Katze hat sich beim Schulrat nach anderen Hausmeistern erkundigt.", "Mrs. Norris hat unterschrieben. Mit Kralle."]],
	["Unversehrtheit", "heil", ["Kein Kratzer. Außer den alten.", "Eine Beule. Steht ihm.", "Lag gelegentlich herum. Stand immer wieder auf.", "Madam Pomfrey kennt seine Schuhgröße.", "Hat im Krankenflügel eine eigene Tasse.", "Hat im Krankenflügel eine eigene Postadresse."]],
]
const MAGIE := ["T. (Wir wollten nett sein.)", "T. Der Zauberstab wurde ihm geliehen. Der Zauberstab ist jetzt ein Löffel.", "T. Kwikzauber hat um Rücksendung des Kurses gebeten.", "T. Aber mit Nachdruck.", "T – durchgestrichen. „Hausmeister brauchen keine Magie.“ D. Umbridge", "Nicht bewertet. Es war kein Jahr für Noten.", "O. Ehrenhalber. Man braucht keinen Zauberstab, um ein Schloss zu retten."]

static func plus(g, k: String, n := 1.0) -> void:
	if g.ruf == null:
		return
	var z: Dictionary = g.ruf.wege.get("zg", {})
	z[k] = float(z.get(k, 0.0)) + n
	g.ruf.wege["zg"] = z
	Bilanz.plus(g, k, n)

static func leeren(g) -> void:
	if g.ruf:
		g.ruf.wege["zg"] = {}

static func note(x: float) -> int:
	for i in 5:
		if x >= [0.85, 0.68, 0.5, 0.33, 0.17][i]:
			return i
	return 5

static func punkte(g, was: String) -> float:
	var z: Dictionary = g.ruf.wege.get("zg", {})
	var w := func(k: String) -> float: return float(z.get(k, 0.0))
	match was:
		"putzen": return clampf(0.34 + (w.call("wisch") + w.call("rep") * 1.5) * 0.024 - w.call("skip") * 0.05, 0.0, 1.0)
		"ordnung": return clampf(0.20 + w.call("conf") * 0.045 + w.call("erm") * 0.03, 0.0, 1.0)
		"lehrer": return clampf(g.ansehen / 95.0, 0.0, 1.0)
		"schueler": return clampf(g.ruf.schueler / 88.0, 0.0, 1.0)
		"katze": return clampf(0.30 + w.call("katze") / 60.0 * 0.06 + w.call("maus") * 0.08, 0.0, 1.0)
	return clampf(1.0 - w.call("ko") * 0.18, 0.0, 1.0)

static func noten(g) -> Array:
	return FAECHER.map(func(f): return note(punkte(g, f[1])))

# Kurzform fürs Notizbuch: „Jahr 1: O E A T O M“
static func liste(g) -> String:
	var z: Dictionary = g.ruf.wege.get("zeugnis", {})
	var s := ""
	for j in range(1, 8):
		if z.has(str(j)):
			s += "Jahr %d:  %s\n" % [j, "  ".join((z[str(j)] as Array).map(func(n): return NOTEN[clampi(int(n), 0, 5)]))]
	return s

static func zeigen(g, jahr: int) -> void:
	var n := noten(g)
	var alle: Dictionary = g.ruf.wege.get("zeugnis", {})
	alle[str(jahr)] = n
	g.ruf.wege["zeugnis"] = alle
	var gut := n.count(0)
	var ui = g.ui
	var L := CanvasLayer.new()
	L.layer = 60
	L.process_mode = Node.PROCESS_MODE_ALWAYS
	g.add_child(L)
	var grund := ColorRect.new()
	grund.color = Color(0.03, 0.025, 0.02, 0.93)
	grund.set_anchors_preset(Control.PRESET_FULL_RECT)
	L.add_child(grund)
	var P := PanelContainer.new()
	P.add_theme_stylebox_override("panel", ui.parchment(0.99))
	L.add_child(P)
	ui.place(P, Control.PRESET_CENTER, -500, -330, 500, 330)
	P.grow_vertical = Control.GROW_DIRECTION_BOTH
	var V := VBoxContainer.new()
	V.add_theme_constant_override("separation", 5)
	P.add_child(V)
	var tinte := Color(0.2, 0.12, 0.06)
	var rot := Color(0.5, 0.1, 0.06)
	var schrift: Font = load("res://fonts/IMFellEnglish.woff")
	var hand: Font = load("res://fonts/HomemadeApple.woff")
	var note_f: Font = load("res://fonts/Caveat-Bold.woff")
	var zeile := func(t: String, gr: int, f: Font, c: Color) -> Label:
		var l := Label.new()
		l.text = t
		l.add_theme_font_override("font", f)
		l.add_theme_font_size_override("font_size", gr)
		l.add_theme_color_override("font_color", c)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		return l
	V.add_child(zeile.call("Hogwarts-Schule für Hexerei und Zauberei", 24, schrift, tinte))
	V.add_child(zeile.call("Jahreszeugnis – %d. Schuljahr" % jahr, 40, schrift, rot))
	V.add_child(zeile.call("Schüler: Argus Filch  (Hausmeister. Formular nicht anders vorhanden.)", 19, ui.font_i, tinte))
	V.add_child(HSeparator.new())
	var G := GridContainer.new()
	G.columns = 3
	G.add_theme_constant_override("h_separation", 20)
	G.add_theme_constant_override("v_separation", 9)
	V.add_child(G)
	var felder: Array = []
	for i in FAECHER.size() + 1:
		var magie: bool = i == FAECHER.size()
		var a: Label = zeile.call("Zauberei (praktisch)" if magie else FAECHER[i][0], 21, ui.font_b, tinte)
		a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		a.custom_minimum_size = Vector2(262, 50)
		a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		a.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var text: String = MAGIE[clampi(jahr - 1, 0, 6)] if magie else FAECHER[i][2][n[i]]
		if jahr == 7:
			text = text.replace("Snape", "Sprout").replace("SNAPE", "SPROUT")
		var kurz: String = text.left(1) if magie and jahr != 6 else ("–" if magie else NOTEN[n[i]])
		var b: Label = zeile.call(kurz, 46, note_f, rot if kurz != "O" else Color(0.1, 0.32, 0.14))
		b.custom_minimum_size = Vector2(66, 50)
		b.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var c: Label = zeile.call(text.substr(2).strip_edges() if magie and jahr not in [5, 6] else text, 20, ui.font_i, tinte)
		c.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		c.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		c.custom_minimum_size = Vector2(520, 50)
		for x in [a, b, c]:
			G.add_child(x)
		felder.append([b, c])
	V.add_child(HSeparator.new())
	V.add_child(zeile.call(_urteil(n, jahr), 21, ui.font_i, tinte))
	var unter: Label = zeile.call(["Albus Dumbledore", "Albus Dumbledore", "Albus Dumbledore", "Albus Dumbledore", "D. J. Umbridge, Großinquisitorin", "Minerva McGonagall", "Minerva McGonagall"][clampi(jahr - 1, 0, 6)], 27, hand, Color(0.12, 0.14, 0.34) if jahr != 5 else Color(0.68, 0.16, 0.4))
	V.add_child(unter)
	var weiter: Label = zeile.call("", 17, ui.font_r, Color(0.35, 0.25, 0.15))
	V.add_child(weiter)
	P.modulate.a = 0.0
	for f in felder:
		f[0].modulate.a = 0.0
		f[1].modulate.a = 0.0
	g.audio.play("paper")
	var tw := L.create_tween()
	tw.tween_property(P, "modulate:a", 1.0, 0.6)
	await tw.finished
	# Note für Note stempeln (Taste überspringt)
	var schnell := false
	for f in felder:
		var b: Label = f[0]
		b.pivot_offset = b.size / 2
		b.scale = Vector2.ONE * 2.0
		var t := L.create_tween().set_parallel()
		t.tween_property(b, "modulate:a", 1.0, 0.14)
		t.tween_property(b, "scale", Vector2.ONE, 0.16).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		t.tween_property(f[1], "modulate:a", 1.0, 0.35).set_delay(0.12)
		if not schnell:
			await t.finished
			g.audio.play("stempel", -8.0, randf_range(0.95, 1.1))
			var bis: float = 0.28
			while bis > 0.0 and not schnell:
				await g.get_tree().process_frame
				bis -= g.get_process_delta_time()
				schnell = _taste()
	weiter.text = "[%s]  weiter" % g.settings.name_von("interact")
	var warte := 0.35
	var auto := 1.2 if g.dev_mode != "" else INF
	while warte > 0.0 or (not _taste() and auto > 0.0):
		await g.get_tree().process_frame
		warte -= g.get_process_delta_time()
		auto -= g.get_process_delta_time()
	var tz := L.create_tween()
	tz.tween_property(P, "modulate:a", 0.0, 0.4)
	tz.parallel().tween_property(grund, "color:a", 0.0, 0.5)
	await tz.finished
	L.queue_free()
	var lohn: int = gut * 3 + n.count(1)
	if lohn > 0:
		g.add_sickel(lohn, "Zeugnisgeld. Per Eule, ohne Absender.")
	if gut >= 5:
		g.erfolge.gib("zeugnis")

static func _taste() -> bool:
	return Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("ui_accept") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

static func _urteil(n: Array, jahr: int) -> String:
	if jahr == 7:
		return "Versetzt: ja. Wohin? Nirgendwohin. Er bleibt."
	var s := 0.0
	for x in n:
		s += float(x)
	s /= n.size()
	if s < 1.0:
		return "Versetzt: mit Auszeichnung. Der Mopp darf mit aufs Foto."
	if s < 2.0:
		return "Versetzt: ja. Weiter so. Gern auch leiser."
	if s < 3.0:
		return "Versetzt: ja, mit Bedenken und einem neuen Eimer."
	return "Versetzt: nur, weil sich sonst niemand beworben hat."
