# Filchs Notizbuch (Taste J): Hauptquest, Nebenjobs, Geld, gefundene Geheimgänge.
# Liest alles aus dem laufenden Spiel – neue Nebenjobs tauchen automatisch auf (FreeRoam.jobs()).
class_name Journal
extends Control

var g
var ui: GameUI
var is_open := false
var page := "quest"
var body: RichTextLabel
var tabs: HBoxContainer

func build(game) -> void:
	g = game
	ui = g.ui
	name = "Journal"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", ui.parchment(0.97))
	p.custom_minimum_size = Vector2(820, 560)
	add_child(p)
	# fest in der Bildschirmmitte (Anker Mitte, Offsets symmetrisch – unabhängig davon, wann die Größe feststeht)
	ui.place(p, Control.PRESET_CENTER, -430, -300, 430, 300)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	z_index = 50
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	var head := ui.lbl(30, Color(0.3, 0.18, 0.08), ui.font_b)
	head.text = "Filchs Notizbuch"
	v.add_child(head)
	tabs = HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	v.add_child(tabs)
	for t in [["quest", "Hauptsache"], ["katze", "Ruf & Katze"], ["jobs", "Nebenjobs"], ["inventar", "Inventar"], ["misc", "Kram"], ["kartei", "Strafkartei"], ["buch", "Tagebuch"], ["bilanz", "Bilanz"], ["plak", "Plaketten"]]:
		var b := Button.new()
		b.text = t[1]
		b.add_theme_font_override("font", ui.font_b)
		b.add_theme_font_size_override("font_size", 16)
		var pg: String = t[0]
		b.pressed.connect(func(): show_page(pg))
		tabs.add_child(b)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(780, 420)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	body = ui.rich(19, Color(0.22, 0.14, 0.07))
	body.custom_minimum_size = Vector2(760, 0)
	sc.add_child(body)
	var foot := ui.lbl(15, Color(0.4, 0.28, 0.15))
	foot.text = "[J] oder [Esc] schließen"
	v.add_child(foot)

func open(pg := "quest") -> void:
	if is_open:
		show_page(pg)
		return
	is_open = true
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	show_page(pg)
	g.audio.play("paper", -6.0)

func close() -> void:
	if not is_open:
		return
	is_open = false
	visible = false
	if g.state == "play" and g.dev_mode == "":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

const SEITEN := ["quest", "katze", "jobs", "inventar", "misc", "kartei", "buch", "bilanz", "plak"]
func blaettern(r: int) -> void:
	show_page(SEITEN[posmod(SEITEN.find(page) + r, SEITEN.size())])
	g.audio.play("paper", -10.0)

func show_page(pg: String) -> void:
	page = pg
	var s := ""
	match pg:
		"quest":
			s = _quest_text()
		"jobs":
			s = _jobs_text()
		"katze":
			s = _cat_text()
		"kartei":
			s = g.kartei.seite()
		"buch":
			s = Tagebuch.seite(g)
		"bilanz":
			s = Bilanz.seite(g)
		"inventar":
			s = Inventar.seite(g)
		"plak":
			s = g.erfolge.seite()
		_:
			s = _misc_text()
	body.text = s

# Hauptsache je Schuljahr (ab Kapitel 5)
const JAHRE := {
	5: ["Jahr 2 · Die Kammer des Schreckens", "Jemand schmiert Botschaften an Filchs Wand. Und jemand hat Mrs. Norris etwas angetan. Dieser Jemand wird wischen. Bis er alt ist."],
	6: ["Jahr 3 · Der Gefangene von Askaban", "Ein Massenmörder ist ausgebrochen, Dementoren frieren den Hof ein und ein großer schwarzer Hund trägt keine Marke. Das Letzte ist am schlimmsten."],
	7: ["Jahr 4 · Das Trimagische Turnier", "Zwei fremde Schulen, vier Champions, ein paar Drachen. Und keiner, KEINER putzt sich die Schuhe ab."],
	8: ["Jahr 5 · Umbridge", "Endlich herrscht Ordnung. Es gibt Erlasse, Stempel und die Aussicht auf Peitschen. Warum fühlt es sich dann so falsch an?"],
	9: ["Jahr 6 · Vertrauen ist gut", "Jeder wird durchsucht, alles wird geprüft. Rainer piept. Draußen verschwinden Leute, und der junge Malfoy schläft nicht mehr."],
	10: ["Jahr 7 · Schüler nicht im Bett!", "Das Schloss steht noch. Der Hausmeister auch. Der Rest ist Putzen."],
}

func _quest_text() -> String:
	if g.chapter_ref is Katzennacht:
		return "[font_size=24][b]Katzennacht[/b][/font_size]\nFilch hat Drachenschnupfen. Heute Nacht führt Mrs. Norris das Notizbuch. Der Eintrag besteht aus einem Pfotenabdruck und einem Haar.\n\n" + g.ui.obj_text.text
	if g.chapter_ref is Poltergeist:
		return "[font_size=24][b]Poltergeist[/b][/font_size]\nPeeves hat Filchs Notizbuch gefunden. Jemand hat überall Schnurrbärte hineingemalt.\n\n" + g.ui.obj_text.text
	if g.chapter_ref is Nachtschicht:
		return "[font_size=24][b]Nachtschicht[/b][/font_size]\nVon 22 bis 6 Uhr. Schüler erwischen, wischen, Peeves vertreiben. Die Ordnung darf nicht auf null fallen.\n\n[font_size=22][b]Jetzt gerade[/b][/font_size]\n%s" % g.ui.obj_text.text
	if JAHRE.has(int(g.chapter)):
		var j := "[font_size=24][b]%s[/b][/font_size]\n%s\n\n" % JAHRE[int(g.chapter)]
		var ob: String = g.ui.obj_text.text if g.ui.obj_panel.visible else ""
		j += "[font_size=22][b]Jetzt gerade[/b][/font_size]\n%s\n\n" % (ob if ob != "" else "Nichts Dringendes. Zeit für Nebenjobs – oder ein Nickerchen.")
		if g.post and g.freeroam:
			j += g.post.stand() + "\n"
		return j + "[i]Zwischendurch darfst du frei herumlaufen. Schlafen im Büro (Pritsche) wechselt zwischen Tag und Nacht.[/i]"
	var s := "[font_size=24][b]Rettet Mrs. Norris![/b][/font_size]\n"
	s += "Der Schulrat entscheidet am Ende des Schuljahres, ob die Katze gehen muss. Lucius Malfoy will sie weg.\n"
	s += "Plan: [b]verbotene Tränke[/b] brauen und damit die Herren vom Schulrat … umstimmen.\n\n"
	s += "[b]Tränke für den Schulrat:[/b] %d von %d\n" % [int(g.items.get("trank_schulrat", 0)), 3]
	var ing: Array = []
	for k in Chapter3.ITEM_NAMES:
		if int(g.items.get(k, 0)) > 0:
			ing.append(Chapter3.ITEM_NAMES[k])
	s += "[b]Zutaten dabei:[/b] %s\n" % (", ".join(ing) if not ing.is_empty() else "keine")
	if int(g.items.get("trank_schulrat", 0)) >= 1:
		for b in Kleinkram.BREWS:
			var parts: Array = []
			for id in b.needs:
				parts.append("%s %d/%d" % [Kleinkram.BREW_NAMES.get(id, id), mini(g.ruf.has_count(id), int(b.needs[id])), int(b.needs[id])])
			s += "• %s: %s\n" % [b.name, "[color=#2a6a2a][b]gebraut[/b][/color]" if g.ruf.wege.get(b.key, false) else ", ".join(parts)]
		s += "[i]Spinnengift: Spinne im Wald mit der Laterne weglocken, Mrs. Norris holt's. Trollzahn: Troll-Fund. Schleim: Peeves besiegen. Einhornhaar: nachts, nur die Katze.[/i]\n"
	s += "\n"
	var vst := int(g.ruf.wege.get("vs", 0))
	if vst >= 1:
		var vtxt: String = ["", "Ein Zettel mit „L“. Mrs. Norris soll der Haaröl-Spur im Korridor folgen.",
			"Brief von „Malfoy & Partner“: Jemand sägt nachts an den Säulen. Nachts im Korridor auf die Lauer legen – Laterne aus, schleichen.",
			"Lucius Malfoy beim Sägen beobachtet! Am Schreibtisch entscheiden, was mit den Beweisen passiert.",
			"Aufgedeckt. Hogwarts bleibt stehen. Vorerst."][mini(vst, 4)]
		s += "[b]Die Verschwörung:[/b] %s\n\n" % vtxt
	var obj := ""
	if g.ui.obj_panel.visible:
		obj = g.ui.obj_text.text
	s += "[font_size=22][b]Jetzt gerade[/b][/font_size]\n%s\n\n" % (obj if obj != "" else "Nichts Dringendes. Zeit für Nebenjobs – oder ein Nickerchen.")
	s += "[i]Zwischendurch darfst du frei herumlaufen. Schlafen im Büro (Pritsche) wechselt zwischen Tag und Nacht.[/i]"
	return s

const PETITION_GOAL := 12

func _bar(v: float) -> String:
	var n := int(round(v / 10.0))
	return "[color=#7a5a20]%s[/color][color=#c8b898]%s[/color] %d" % ["■".repeat(n), "■".repeat(10 - n), int(v)]

func _cat_text() -> String:
	var r: Ruf = g.ruf
	var spaet := int(g.chapter) >= 5
	var s := "[font_size=22][b]Mrs. Norris bleibt[/b][/font_size]\n[i]Amtlich, gestempelt, gerahmt. Der Schulrat schickt trotzdem noch Inspektoren.[/i]\n\n"
	if not spaet:
		s = "[font_size=22][b]Rettungspunkte: %d von %d[/b][/font_size]\n[i]%s[/i]\n" % [r.rettung, Ruf.RESCUE_GOAL, r.rescue_rank()]
		s += ("[b]Urteil: Mrs. Norris bleibt![/b]\n" if r.verdict_done() else "[b]Anhörung des Schulrats:[/b] Tag %d – noch %d Tage%s\n" % [r.hearing_day(), maxi(0, r.hearing_day() - g.day), " (Bewährung)" if r.wege.get("bewaehrung", false) else ""])
		s += "[font_size=16]Viele Wege führen zur Rettung – man muss nicht alle gehen, aber insgesamt genug. Überall nur „mittel“ reicht nicht.[/font_size]\n\n"
	s += "[b]Ruf[/b]\n"
	s += "Lehrer      %s\n" % _bar(g.ansehen)
	s += "Schüler     %s\n" % _bar(r.schueler)
	s += "Peeves      %s%s\n" % [_bar(r.peeves), "  (warnt vor der Inspektion)" if r.peeves >= 50.0 else ""]
	s += "Unterwelt   %s\n\n" % _bar(r.unterwelt)
	s += "[b]Katzen-Waage[/b] (seit der letzten Überprüfung)\n"
	s += "Mit Mrs. Norris unterwegs: %d Min. · Beschwerden: %d · gute Taten: %d\n" % [int(r.cat_time / 60.0), r.beschwerden, r.gute_taten]
	s += "[i]Die nächste Überprüfung kommt unangekündigt.[/i]%s\n\n" % ("  Humpelt gerade: ja (hinlegen hilft)" if r.hobble > 0.0 else "")
	if Jagd.zahl(g) > 0:
		var kann: Array = Jagd.STUFEN.filter(func(x): return Jagd.zahl(g) >= x[0]).map(func(x): return x[1])
		s += "[b]Mäusejagd:[/b] %d geschenkt%s\n\n" % [Jagd.zahl(g), " · kann: " + ", ".join(kann) if not kann.is_empty() else ""]
	s += "[b]Katzenberichte[/b] (Brett im Büro)\n"
	if r.berichte.is_empty():
		s += "Keine. Mrs. Norris ist ein Engel. Offiziell.\n"
	else:
		for i in range(r.berichte.size() - 1, maxi(-1, r.berichte.size() - 13), -1):
			var b: Dictionary = r.berichte[i]
			s += "Tag %d: %s%s\n" % [int(b.day), b.text, "  [color=#8a6a4a](geprüft)[/color]" if b.get("checked", false) else ""]
	if spaet:
		return s + "\n" + (g.post.stand() + "Verschickt: %d von %d\n" % [g.post.geschrieben(), 24] if g.post else "")
	s += "\n[b]Wege zur Rettung[/b] [font_size=15](nicht alle nötig – nur genug)[/font_size]\n"
	var w: Dictionary = r.wege
	var lines: Array = [
		["Briefe an den Schulrat (Schreibtisch)", "%d von 6" % int(w.get("letters", 0)), "leicht, wenig"],
		["Rattenplage beweisen (Ratten vom Bootshaus)", "%d× versucht" % int(w.get("rats", 0)) if int(w.get("rats", 0)) > 0 else "offen", "mittel"],
		["Schüler-Petition (ab Schüler 50)", "abgegeben" if int(w.get("petition", -1)) > PETITION_GOAL else ("%d von %d" % [int(w.petition), PETITION_GOAL] if int(w.get("petition", -1)) >= 0 else "offen"), "mittel"],
		["Gutachten von Hagrid", ["offen", "will Drachenblut", "erledigt"][int(w.get("hagrid", 0))], "mittel"],
		["Gutes Wort bei Lehrern (ab Lehrer 50)", "alle 3 Tage", "mittel, unsicher"],
		["Schulrat erpressen (Akte + Unterwelt 40)", "erledigt" if w.get("erpressung", false) else ("Akte da" if r.has_thing("akte") else "offen"), "viel – oder viel Ärger"],
		["Tränke für den Schulrat (Hauptsache)", "%d gebraut" % int(g.items.get("trank_schulrat", 0)), "viel"],
		["Kampagne (ab Schüler 75)", "erledigt" if w.get("kampagne", false) else "offen", "viel"],
	]
	for l in lines:
		s += "• %s – [b]%s[/b] [color=#8a6a4a](%s)[/color]\n" % l
	if not r.rescue_log.is_empty():
		s += "\n[b]Woher die Rettungspunkte kommen[/b]\n"
		for i in range(r.rescue_log.size() - 1, maxi(-1, r.rescue_log.size() - 9), -1):
			var e: Dictionary = r.rescue_log[i]
			s += "Tag %d: %s%d – %s\n" % [int(e.day), "+" if int(e.pts) >= 0 else "", int(e.pts), e.text]
	return s

func _jobs_text() -> String:
	var s := "[font_size=22][b]Nebenjobs[/b][/font_size]   [color=#7a5a20]Sickel: %d[/color]\n" % g.sickel
	s += "[i]Kein Muss – aber Geld kann man immer brauchen (z. B. für Snapes „Preise“).[/i]\n\n"
	s += "[color=#6a3a2a][b]Mitteilung der Schulleitung:[/b] Aufgrund außerordentlicher Ausgaben (" + Zeit.ausgaben(int(g.chapter)) + ") gibt es in diesem Schuljahr [b]kein Lampenöl und keine Kerzen[/b] für den Hausmeister. Das Budget für Putzmittel wurde in Zitronenbrausebonbons umgewandelt. Gez. " + ("M. McGonagall" if int(g.chapter) == 10 else "A. Dumbledore") + "[/color]\n\n"
	if g.freeroam == null:
		return s + "Gerade nicht verfügbar."
	for j in g.freeroam.jobs():
		var soon: bool = j.status == "soon"
		var done: int = g.freeroam.job_done_today(j.id)
		s += "[b]%s[/b]%s\n" % [j.title, "  [color=#8a6a4a](kommt bald)[/color]" if soon else ("  [color=#3a7a2a](heute schon %dx)[/color]" % done if done > 0 else "")]
		s += "%s\n[color=#6a4a2a]Lohn: %s · Ort: %s[/color]\n\n" % [j.desc, j.pay, { "castle": "Schloss", "annex": "Schloss (innen)", "grounds": "Ländereien" }.get(j.area, "?")]
	return s

func _misc_text() -> String:
	var s := "[font_size=22][b]Kram[/b][/font_size]\n\n"
	s += "[b]Sickel:[/b] %d\n" % g.sickel
	s += "[b]Ansehen:[/b] Lehrer %d · Schüler %d\n" % [int(g.ansehen), int(g.ruf.schueler)]
	s += "[b]Konfisziert (im Regal):[/b] %d\n" % g.stored_conf()
	s += "[b]Fundsachen:[/b] %s\n" % Funde.liste(g.arten)
	s += "[b]Tag:[/b] %d (%s)\n" % [g.day, "Nacht" if g.dark_level else "Tag"]
	if Zeugnis.liste(g) != "":
		s += "[b]Zeugnisse:[/b]\n%s" % Zeugnis.liste(g)
	s += Angeln.seite(g)
	s += "[b]Geheimgänge gefunden:[/b] %d von %d\n" % [g.tunnels_found.size(), Tunnels.DEFS.size()]
	var pk: Array = []
	for r in Annex.RECIPES.brauen + Annex.RECIPES.basteln:
		if g.perks.has(r[0]):
			pk.append(r[1])
	s += "[b]Hergestellt:[/b] %s\n" % (", ".join(pk) if not pk.is_empty() else "noch nichts")
	if g.freeroam != null:
		var r: Ruf = g.ruf
		var pocket: Array = []
		for id in g.items:
			if Ruf.THINGS.has(id):
				pocket.append("%d× %s%s" % [int(g.items[id]), Ruf.thing_name(id), " [color=#a02020](illegal!)[/color]" if Ruf.is_illegal(id) else ""])
		s += "\n[b]In der Tasche:[/b]\n%s\n" % ("\n".join(pocket) if not pocket.is_empty() else "nichts Verdächtiges")
		if not r.fund.is_empty():
			s += "[b]Fundsache:[/b] %s (→ Fundkiste im Büro)\n" % r.fund.name
		s += "\n[b]Schublade im Büro:[/b]\n%s\n" % r.lager_text()
		s += "[b]Türschloss:[/b] %s\n" % ["keins", "Vorhängeschloss", "Zauberschloss"][r.schloss]
		if not r.einbrueche.is_empty():
			s += "\n[b]Einbrüche:[/b]\n"
			for i in range(r.einbrueche.size() - 1, maxi(-1, r.einbrueche.size() - 6), -1):
				s += "Tag %d: %s\n" % [int(r.einbrueche[i].day), r.einbrueche[i].text]
		var kk_items: Array = []
		for id in [["bohne", "Allerlei-Bohnen"], ["waldkraut", "Waldkräuter"], ["muntermacher", "Muntermacher"], ["kuerbis", "Kürbis"], ["kuerbissaft", "Kürbissaft"], ["fisch", "Fisch (im Eimer, riecht)"], ["stolperdraht", "Stolperdraht (konfisziert)"]]:
			if int(g.items.get(id[0], 0)) > 0:
				kk_items.append("%d× %s" % [int(g.items[id[0]]), id[1]])
		if not kk_items.is_empty():
			s += "\n[b]Sonstiges:[/b] %s\n" % ", ".join(kk_items)
		s += "[b]Lampenöl:[/b] %s%s\n" % [_bar(r.oil), "  (Mamas Ölkännchen)" if g.perks.has("erbstueck") else ""]
		if int(r.wege.get("erb", 0)) in [1, 2]:
			s += "[b]Familienerbstück:[/b] %s\n" % ["", "Den Schlüssel findet, wer kalt und feucht nicht scheut – und eine Katzennase hat.", "Ein Schlüssel „A. F.“ – passt zu irgendwas im Büro."][int(r.wege.erb)]
		var cards: Array = []
		for i in Kleinkram.CARDS.size():
			cards.append(Kleinkram.CARDS[i][0] if g.perks.has("karte_%d" % i) else "???")
		s += "\n[b]Sammelkarten „Berühmte Squibs“ (%d/%d):[/b]\n%s\n" % [cards.count("???") * -1 + cards.size(), cards.size(), ", ".join(cards)]
		s += "\n[i]Illegales (Gestohlenes, Verbotenes) nehmen Lehrer Filch ab, wenn sie es bei ihm finden. In der Schublade ist es sicher – solange keiner einbricht. Tarnumhang: Taste T.[/i]\n"
	return s
