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
	p.custom_minimum_size = Vector2(1040, 620)
	add_child(p)
	# fest in der Bildschirmmitte (Anker Mitte, Offsets symmetrisch – unabhängig davon, wann die Größe feststeht)
	ui.place(p, Control.PRESET_CENTER, -520, -325, 520, 325)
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
	for t in [["quest", "Aufgaben"], ["orte", "Orte"], ["katze", "Ruf & Katze"], ["inventar", "Inventar"], ["misc", "Kram"], ["kartei", "Strafkartei"], ["buch", "Tagebuch"], ["bilanz", "Bilanz"], ["plak", "Plaketten"]]:
		var b := Button.new()
		b.text = t[1]
		b.add_theme_font_override("font", ui.font_b)
		b.add_theme_font_size_override("font_size", 16)
		b.toggle_mode = true
		b.set_meta("seite", t[0])
		var pg: String = t[0]
		b.pressed.connect(func(): show_page(pg))
		tabs.add_child(b)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(1000, 500)
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	body = ui.rich(19, Color(0.22, 0.14, 0.07))
	body.custom_minimum_size = Vector2(970, 0)
	sc.add_child(body)
	_text = sc
	_aufgaben_bauen(v)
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

const SEITEN := ["quest", "orte", "katze", "inventar", "misc", "kartei", "buch", "bilanz", "plak"]
func blaettern(r: int) -> void:
	show_page(SEITEN[posmod(SEITEN.find(page) + r, SEITEN.size())])
	g.audio.play("paper", -10.0)

func show_page(pg: String) -> void:
	if pg == "jobs":              # Nebenjobs und Hauptsache stehen zusammen auf einer Seite
		pg = "quest"
	page = pg
	for b in tabs.get_children():
		(b as Button).set_pressed_no_signal(b.get_meta("seite") == pg)
	_aufg.visible = pg == "quest"
	_text.visible = pg != "quest"
	if pg == "quest":
		_aufgaben_zeigen()
		return
	var s := ""
	match pg:
		"orte":
			s = Orte.seite(g)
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
	if not r.rescue_log.is_empty():
		s += "\n[b]Woher die Rettungspunkte kommen[/b]\n"
		for i in range(r.rescue_log.size() - 1, maxi(-1, r.rescue_log.size() - 9), -1):
			var e: Dictionary = r.rescue_log[i]
			s += "Tag %d: %s%d – %s\n" % [int(e.day), "+" if int(e.pts) >= 0 else "", int(e.pts), e.text]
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

# ---------------- Aufgaben: links die Liste nach Ort sortiert, rechts die Einzelheiten; „Verfolgen“ zeigt den Weg mit einem Pfeil ----------------
const BRAUN := Color(0.3, 0.18, 0.08)
const GRUPPEN := [["haupt", "Hauptsache"], ["rettung", "Mrs. Norris retten"], ["castle", "Korridor und Hof"], ["annex", "Treppenhaus und Räume"], ["grounds", "Ländereien"], ["zu", "Gerade nicht möglich"], ["fertig", "Heute erledigt"]]
var _text: ScrollContainer
var _aufg: HBoxContainer
var _liste: VBoxContainer
var _titel: Label
var _status: Label
var _info: RichTextLabel
var _folge: Button
var _wahl := "haupt"
var _alle: Array = []          # { id, title, desc, pay, gruppe, fertig, ort }
var verfolgt := ""
var _pfeil = null

func _aufgaben_bauen(v: VBoxContainer) -> void:
	_aufg = HBoxContainer.new()
	_aufg.add_theme_constant_override("separation", 18)
	_aufg.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(_aufg)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(440, 500)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.follow_focus = true
	_aufg.add_child(sc)
	_liste = VBoxContainer.new()
	_liste.add_theme_constant_override("separation", 3)
	_liste.custom_minimum_size = Vector2(424, 0)
	sc.add_child(_liste)
	var pc := PanelContainer.new()
	var sb := ui.parchment(1.0)
	sb.bg_color = Color(0.985, 0.95, 0.86)
	sb.shadow_size = 0
	pc.add_theme_stylebox_override("panel", sb)
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_aufg.add_child(pc)
	var r := VBoxContainer.new()
	r.add_theme_constant_override("separation", 8)
	pc.add_child(r)
	_titel = ui.lbl(25, BRAUN, ui.font_b)
	_titel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.add_child(_titel)
	_status = ui.lbl(16, Color(0.48, 0.33, 0.12), ui.font_b)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.add_child(_status)
	var s2 := ScrollContainer.new()
	s2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s2.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	r.add_child(s2)
	_info = ui.rich(19, Color(0.22, 0.14, 0.07))
	_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s2.add_child(_info)
	_folge = ui.button("Verfolgen", "")
	_folge.custom_minimum_size = Vector2(260, 46)
	_folge.add_theme_font_size_override("font_size", 21)
	_folge.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_folge.pressed.connect(func():
		verfolgen("" if verfolgt == _wahl else _wahl)
		_aufgaben_zeigen())
	r.add_child(_folge)

func _sammeln() -> void:
	_alle.clear()
	_alle.append({ "id": "haupt", "title": _haupt_titel(), "gruppe": "haupt", "fertig": false, "ort": null, "desc": "", "pay": "" })
	if g.freeroam == null:
		return
	if int(g.chapter) < 5:
		_alle.append_array(_rettung())
	for j in g.freeroam.jobs():
		var fertig: bool = j.status == "done" or (j.id in ["pokale", "ruestung"] and g.freeroam.job_done_today(j.id) > 0)
		_alle.append({ "id": j.id, "title": j.title, "desc": j.desc, "pay": j.pay, "gruppe": "fertig" if fertig else ("zu" if j.status == "zu" else j.area), "fertig": fertig, "ort": _ort(j.id) })

func _haupt_titel() -> String:
	if JAHRE.has(int(g.chapter)):
		return JAHRE[int(g.chapter)][0]
	return "Rettet Mrs. Norris!" if g.freeroam != null else "Jetzt gerade"

# Wege, die Katze zu retten (Jahr 1): jeder ein eigener Eintrag
func _rettung() -> Array:
	var r: Ruf = g.ruf
	var w: Dictionary = r.wege
	var tisch := Vector3(-1.0, Annex.Y0, -62.8)
	var p := int(w.get("petition", -1))
	var tr := int(g.items.get("trank_schulrat", 0))
	var a: Array = [
		["r_trank", "Tränke für den Schulrat (%d von 3)" % tr, tr >= 3, "viel", "Am Kessel im Büro brauen. Welche Zutaten noch fehlen, steht bei der Hauptsache.", Vector3(2.0, Annex.Y0, -65.0)],
		["r_brief", "Briefe an den Schulrat (%d von 6)" % int(w.get("letters", 0)), int(w.get("letters", 0)) >= 6, "wenig, aber leicht", "Am Schreibtisch im Büro schreiben.", tisch],
		["r_ratten", "Die Rattenplage beweisen", int(w.get("rats", 0)) > 0, "mittel", "Ratten gibt es am Bootshaus. Im Schloss ausgesetzt, darf Mrs. Norris sie vor Zeugen fangen.", Vector3(60.0, Grounds.Y, 70.0)],
		["r_petition", "Petition der Schüler" + (" (%d von %d)" % [p, PETITION_GOAL] if p >= 0 and p <= PETITION_GOAL else ""), p > PETITION_GOAL, "mittel", "Am Schreibtisch aufsetzen, sobald dich die Schüler halbwegs leiden können (Ruf 50). Dann im Schloss Unterschriften sammeln.", tisch],
		["r_hagrid", "Gutachten von Hagrid" + (" (er will Drachenblut)" if int(w.get("hagrid", 0)) == 1 else ""), int(w.get("hagrid", 0)) >= 2, "mittel", "Hagrid ist Fachmann für Tiere. Findet Hagrid. Klopf an seine Hütte.", Grounds.HUT_DOOR + Vector3(-0.4, 0, -1.8)],
		["r_akte", "Den Schulrat erpressen" + (" (Akte ist da)" if r.has_thing("akte") else ""), bool(w.get("erpressung", false)), "viel, oder viel Ärger", "Peeves verkauft eine Akte, wenn dir die Unterwelt vertraut (Ruf 40). Der Rest passiert am Schreibtisch.", tisch],
		["r_kampagne", "Kampagne „Rettet die Katze“", bool(w.get("kampagne", false)), "viel", "Am Schreibtisch starten, sobald dich die Schüler richtig mögen (Ruf 75).", tisch],
	]
	return a.map(func(e): return { "id": e[0], "title": e[1], "desc": e[4], "pay": "Rettungspunkte: " + e[3], "gruppe": "fertig" if e[2] else "rettung", "fertig": e[2], "ort": e[5] })

# Wo die Aufgabe beginnt (null = selber suchen, das gehört dazu)
func _ort(id: String):
	var G := Grounds.Y
	var Y := Annex.Y0
	var fr: FreeRoam = g.freeroam
	match id:
		"ruestung": return _naechste("Rüstung ölen", Vector3(0, 0, -32))
		"muell": return _naechste("Müll", Vector3(0, 0, -8))
		"vorfall", "maeuse", "matsch", "knoblauch", "autogramme": return Vector3(0, 0, -36)
		"wunsch": return Vector3(-3.0, 0, -38.1)
		"kueche": return Kueche.VORM_BILD
		"nachsitzen": return Nachsitzen.TAFEL
		"hausordnung": return Hausordnung.ORT
		"sprechtag": return Sprechtag.TAFEL
		"turnier": return HmTurnier.TISCH
		"fall": return fr.ko.fall.get("wo") if fr.ko and not fr.ko.fall.is_empty() else null
		"krummbein": return fr.kb.kat.global_position if fr.kb and is_instance_valid(fr.kb.kat) else null
		"sterne", "aufsicht": return Sternwarte.ORT + Vector3(0, 0, -2.0)
		"schach": return Schach.PROBE if int(g.chapter) == 4 else Verboten.FALLTUER
		"tuev": return Vector3(BesenTuev.STAND.x, G, BesenTuev.STAND.z + 1.0)
		"rohr": return Vector3(Rohrbruch.STAND.x, Y, Rohrbruch.STAND.z)
		"tor": return Torwache.T
		"baum": return Weide.ORT + Vector3(-11.0, 0, 0)
		"fuehrung": return Fuehrung.TREFF
		"chor": return Chor.PULT
		"angeln": return Vector3(64.0, G, 74.6)
		"kwik": return Vector3(-1.0, Y, -62.8)
		"haeuser": return Haeuser.HAUS.g.vor
		"norbert": return g.freeroam.nb.ziel()
		"visite": return Kranken.POMF
		"eulen": return Eulerei.AUSSEN
		"glas3": return Gewaechshaus.AUSSEN
		"uhr": return g.freeroam.uh.ziel()
		"buecher": return g.freeroam.ub.ziel()
		"krug": return g.freeroam.ki.ziel()
		"turban": return Turban.MITTE
		"akte": return g.freeroam.ak.ziel()
		"doppel": return g.freeroam.dk.ziel()
		"werwars": return g.freeroam.ww.ziel()
		"leumund": return g.freeroam.lm.ziel()
		"putz": return g.freeroam.gp.eingang()
		"post": return null
		"spiegel": return Nerhegeb.DAVOR
		"pokale": return Klassen.VITRINEN[0] + Vector3(0, Y, 0.95)
		"duell": return Vector3(37.3, Y + 5.0, 12.5)
		"tribuene": return Grounds.PITCH_GATE
		"wald": return Grounds.FOREST_GATE
	return null

func _naechste(anfang: String, sonst: Vector3) -> Vector3:
	var best := 1e9
	var p := sonst
	for it in g.interactables:
		if it.label is String and (it.label as String).begins_with(anfang):
			var q: Vector3 = it.pos.call() if it.pos is Callable else it.pos
			var d: float = q.distance_to(g.active.global_position)
			if d < best:
				best = d
				p = q
	return p

# Welche Aufgaben Filch schon kennt (liegt im Spielstand): 1 = angekündigt, 2 = angesehen
func _bekannt() -> Dictionary:
	if g.ruf == null:
		return {}
	if not g.ruf.wege.has("j_bekannt"):
		g.ruf.wege["j_bekannt"] = {}
	return g.ruf.wege["j_bekannt"]

# Morgens einmal sagen, was neu dazugekommen ist
func neues_melden() -> void:
	if g.ruf == null or g.freeroam == null or int(g.chapter) < 3 or int(g.chapter) > 10:
		return
	_sammeln()
	var b := _bekannt()
	var erste := b.is_empty()
	var neu: Array = []
	for e in _alle:
		if e.id != "haupt" and not e.fertig and not b.has(e.id):
			b[e.id] = 1
			neu.append(e.title)
	if neu.is_empty():
		return
	if erste or neu.size() > 3:
		g.ui.toast("%d neue Aufgaben im Notizbuch (J)" % neu.size(), 3.5)
	else:
		g.ui.toast("Neu im Notizbuch (J): " + ", ".join(neu), 3.5)

func _eintrag(id: String) -> Dictionary:
	for e in _alle:
		if e.id == id:
			return e
	return {}

func _aufgaben_zeigen() -> void:
	_sammeln()
	if _eintrag(_wahl).is_empty():
		_wahl = "haupt"
	for c in _liste.get_children():
		_liste.remove_child(c)
		c.queue_free()
	for gr in GRUPPEN:
		var teil: Array = _alle.filter(func(e): return e.gruppe == gr[0])
		if teil.is_empty():
			continue
		var k := ui.lbl(16, Color(0.52, 0.36, 0.14), ui.font_b)
		k.text = String(gr[1]).to_upper() + ("" if gr[0] == "haupt" else "  ·  %d" % teil.size())
		_liste.add_child(k)
		for e in teil:
			_liste.add_child(_zeile(e))
		var luft := Control.new()
		luft.custom_minimum_size = Vector2(0, 7)
		_liste.add_child(luft)
	_einzelheit()

func _zeile(e: Dictionary) -> Button:
	var b := Button.new()
	var neu: bool = e.id != "haupt" and not e.fertig and int(_bekannt().get(e.id, 0)) < 2 and e.id != _wahl
	b.text = ("✓  " if e.fertig else ("➤  " if e.id == verfolgt else ("NEU  " if neu else "•  "))) + String(e.title)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.custom_minimum_size = Vector2(420, 34)
	b.add_theme_font_override("font", ui.font_b if e.id == "haupt" or e.id == verfolgt else ui.font_r)
	b.add_theme_font_size_override("font_size", 19)
	var farbe := Color(0.24, 0.45, 0.18) if e.fertig else (Color(0.62, 0.13, 0.08) if neu else BRAUN)
	for z in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(z, farbe)
	for z in [["normal", 0.0], ["hover", 0.55], ["focus", 0.0], ["pressed", 1.0]]:
		var st := StyleBoxFlat.new()
		var an: bool = e.id == _wahl
		st.bg_color = Color(0.86, 0.72, 0.42, 0.75) if an else Color(1.0, 0.94, 0.78, float(z[1]))
		st.set_corner_radius_all(5)
		st.content_margin_left = 10
		st.content_margin_right = 8
		if z[0] == "focus":
			st.draw_center = false
			st.set_border_width_all(2)
			st.border_color = Color(0.6, 0.4, 0.12)
		b.add_theme_stylebox_override(z[0], st)
	b.set_meta("id", e.id)
	b.pressed.connect(func():
		_wahl = e.id
		g.audio.play("paper", -14.0, 1.3)
		_aufgaben_zeigen.call_deferred())
	if e.id == _wahl:
		b.ready.connect(func(): if is_open and page == "quest": b.grab_focus(), CONNECT_ONE_SHOT)
	return b

func _einzelheit() -> void:
	var e := _eintrag(_wahl)
	if e.id != "haupt":
		_bekannt()[e.id] = 2
	_titel.text = String(e.title)
	_folge.visible = e.ort != null and not e.fertig
	_folge.text = "Nicht mehr verfolgen" if verfolgt == _wahl else "Verfolgen"
	if e.id == "haupt":
		_status.visible = false
		_info.text = _quest_text().substr(_quest_text().find("\n") + 1)
		return
	_status.visible = true
	_status.text = "Heute erledigt" if e.fertig else ("Lohn: " + String(e.pay)) if not String(e.id).begins_with("r_") else String(e.pay)
	_info.text = String(e.desc) + "\n\n[color=#6a4a2a][b]Ort:[/b] %s[/color]" % _ortsname(e)

func _ortsname(e: Dictionary) -> String:
	if e.ort == null:
		return "Das musst du selbst herausfinden."
	var an = g.freeroam.annex
	var z: String = an.zone_of(e.ort) if an else ""
	if z == "":
		return "Innenhof" if e.ort.z > -20.0 else "Korridor"
	if z == "gelaende":
		return "Ländereien"
	return "Astronomieturm" if z == "turm" else String(Annex.ROOMS[z].title)

# ---------------- Verfolgen ----------------
func verfolgen(id: String) -> void:
	if _pfeil != null:
		g.remove_marker(_pfeil)
		_pfeil = null
	verfolgt = id
	if id == "" or g.freeroam == null:
		return
	_ziel_t = 0.0
	_pfeil = g.add_marker(_weg, 2.2)

var _ziel = null
var _ziel_t := 0.0
func _weg() -> Vector3:
	var hier: Vector3 = g.active.global_position
	if g.t >= _ziel_t or _ziel == null:            # Ziel zweimal pro Sekunde neu bestimmen
		_ziel_t = g.t + 0.5
		_ziel = null
		var an = g.freeroam.annex if g.freeroam else null
		_sammeln()
		var e := _eintrag(verfolgt)
		if e.is_empty() or e.fertig or e.ort == null or an == null:
			verfolgen.call_deferred("")
			return Vector3(0, -999, 0)
		var z: String = an.zone_of(hier)
		var zz: String = an.zone_of(e.ort)
		if z == zz:
			_ziel = e.ort
		else:
			var d = an.door_toward(z, zz)
			_ziel = d.at if d != null and not d.is_empty() else e.ort
	return _ziel
