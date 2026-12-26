# Abspann nach „Neunzehn Jahre später": rechts läuft der Text, links geht das Leben im Schloss weiter.
# Leertaste überspringt. Enthält auch die Namensnennungen für Bewegungsdaten, Stimmen, Texturen und Schriften.
class_name Abspann
extends RefCounted

const TEMPO := 58.0            # Pixel je Sekunde (bei 900 px Höhe)

var g
var c                          # laufendes Kapitel (für npc, _day, _night)
var leute: Array = []
var bild := 0
var wisch := false

func _init(game, kapitel) -> void:
	g = game
	c = kapitel

func _text() -> String:
	var e: Erfolge = g.erfolge
	var t := ""
	var kopf := func(s: String) -> String: return "\n\n\n[color=#d8b060][font_size=20]%s[/font_size][/color]\n" % s.to_upper()
	var paar := func(a: String, b: String) -> String: return "[b]%s[/b]\n[font_size=20][color=#b9ab90]%s[/color][/font_size]\n" % [a, b]
	t += "[font_size=52][b]Filch[/b][/font_size]\n[font_size=26]Sieben Jahre Hogwarts[/font_size]\n"
	t += kopf.call("Es spielten")
	t += paar.call("Argus Filch", "Hausmeister. Fotogen seit nie.")
	t += paar.call("Mrs. Norris", "als sie selbst, ihre Enkelin und (kurz) Mister Norris")
	t += paar.call("Peeves", "weigert sich, genannt zu werden. PEEVES! PEEVES! PEEVES!")
	t += paar.call("Rubeus Hagrid", "trägt immer noch Schlamm rein")
	t += paar.call("Severus Snape", "hat diesen Abspann mit „Mies“ bewertet")
	t += paar.call("Minerva McGonagall", "Kokosnüsse: privat")
	t += paar.call("Albus Dumbledore", "wusste das alles vorher. Hat nichts gesagt.")
	t += paar.call("Dolores Umbridge", "Erlass Nr. 130: Dieser Abspann ist verboten")
	t += paar.call("Harry Potter", "Nebenrolle")
	t += paar.call("Der Troll", "Geruch: echt")
	t += kopf.call("Stunts")
	t += paar.call("Treppen", "alle Drehungen selbst ausgeführt")
	t += paar.call("Ritterrüstungen", "sind wirklich so umgefallen")
	t += paar.call("Schmierseife", "Mrs. Skowers Allzweck-Magische-Schweinerei-Entferner")
	t += kopf.call("Deine sieben Jahre")
	t += paar.call("%d" % int(g.conf), "Sachen konfisziert")
	t += paar.call("%d" % int(g.sickel), "Sickel im Kopfkissen")
	t += paar.call("%d-mal" % int(e.zahl.get("steh", 0)) if not e.hat.has("steh") else "Zu oft", "ohnmächtig geworden und wieder aufgestanden")
	t += paar.call("%d von %d" % [e.hat.size(), Erfolge.LISTE.size()], "Plaketten selbst verliehen")
	t += paar.call("0", "Mal Danke gehört")
	t += kopf.call("Mit Dank an")
	t += paar.call("Godot Engine", "MIT-Lizenz · godotengine.org/license")
	t += paar.call("MakeHuman", "Grundkörper der Figuren · CC0")
	t += paar.call("Bandai-Namco-Research-Motiondataset", "Gehen, Rennen, Humpeln · CC BY-NC 4.0")
	t += paar.call("Poly Haven", "Stein, Holz, Putz und Dreck · CC0")
	t += paar.call("Piper", "Sprachausgabe · Thorsten, Karlsson, Kerstin, Eva K,\nPavoque (CC BY-NC-SA 4.0)")
	t += paar.call("Caveat · Caladea · IM Fell English", "Schriften · OFL / Apache")
	t += "\n\n[font_size=19][color=#b9ab90]Ein privates Fanprojekt ohne jede Einnahme.\nDie Welt gehört J. K. Rowling und Warner Bros.\nDer Dreck gehört Filch.[/color][/font_size]\n"
	t += "\n[font_size=19][color=#b9ab90]Bei der Herstellung dieses Spiels\nkam kein Erstklässler zu Schaden.\nLeider, sagt Filch.[/color][/font_size]\n"
	return "[center]" + t + "[/center]"

func _npc(datei: String, p: Vector3, yaw: float, weg: Array, tempo := 1.2, art := "student") -> void:
	var n: Npc = c.npc(datei, p, yaw, art)
	n.look_target = null
	if not weg.is_empty():
		n.go(weg, tempo)
	leute.append(n)

func _raeumen() -> void:
	for n in leute:
		n.queue_free()
	leute.clear()
	wisch = false
	g.filch.mopping = false

func laufen() -> void:
	var ui: GameUI = g.ui
	g.control_lock = true
	g.cine_begin()
	ui.letterbox(false)
	g.audio.set_track("titel")
	var wurzel := Control.new()
	wurzel.set_anchors_preset(Control.PRESET_FULL_RECT)
	wurzel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wurzel.clip_contents = true
	ui.add_child(wurzel)
	var verlauf := GradientTexture2D.new()
	var gr := Gradient.new()
	gr.set_color(0, Color(0.02, 0.015, 0.01, 0.0))
	gr.set_color(1, Color(0.02, 0.015, 0.01, 0.86))
	gr.add_point(0.42, Color(0.02, 0.015, 0.01, 0.72))
	verlauf.gradient = gr
	var schatten := TextureRect.new()
	schatten.texture = verlauf
	schatten.stretch_mode = TextureRect.STRETCH_SCALE
	schatten.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	schatten.anchor_left = 0.42; schatten.anchor_right = 1.0; schatten.anchor_bottom = 1.0
	wurzel.add_child(schatten)
	var txt: RichTextLabel = ui.rich(27, Color(0.95, 0.90, 0.79))
	txt.add_theme_constant_override("line_separation", 5)
	txt.anchor_left = 0.55; txt.anchor_right = 0.97
	txt.text = _text()
	wurzel.add_child(txt)
	await g.get_tree().process_frame
	await g.get_tree().process_frame
	var h: float = wurzel.size.y
	var ganz: float = h * 0.92 + txt.get_content_height()
	txt.position.y = h * 0.92
	var bilder := [_flur, _hof, _gelaende, _nacht]
	var dauer: float = ganz / TEMPO / bilder.size()
	var t := 0.0
	bild = -1
	while t < dauer * bilder.size() and not g.cine_skip:
		var dt: float = minf(g.get_process_delta_time(), 0.05)
		t += dt
		txt.position.y = h * 0.92 - TEMPO * t
		var b := mini(int(t / dauer), bilder.size() - 1)
		var rest := (b + 1) * dauer - t
		if b != bild:
			bild = b
			_raeumen()
			bilder[b].call(true, 0.0)
			ui.fade(0.0, 1.2)
		elif rest < 1.1 and ui.fade_rect.color.a < 0.01 and b < bilder.size() - 1:
			ui.fade(1.0, 0.9)
		bilder[b].call(false, 1.0 - rest / dauer)
		g.filch.mopping = wisch
		await g.get_tree().process_frame
	g.filch.input_dir = Vector3.ZERO
	await ui.fade(1.0, 1.6)
	_raeumen()
	wurzel.queue_free()
	g.cine_end()
	g.control_lock = true
	ui.show_hud(false)

# ---- Die vier Bilder. neu = Aufbau, sonst Kamera bei k = 0…1
func _flur(neu: bool, k: float) -> void:
	if neu:
		c._day()
		g.place_actor(g.filch, Vector3(-0.6, 0, -31.0), 2.6)
		g.place_actor(g.cat, Vector3(-1.9, 0, -30.2), 1.9)
		wisch = true
		_npc("g_luna", Vector3(1.6, 0, -52.0), 0.0, [Vector3(1.6, 0, -24.0)], 1.0)
		_npc("s4", Vector3(2.2, 0, -53.2), 0.0, [Vector3(2.2, 0, -24.0)], 1.0)
	g.cine_shot(Vector3(0.9 - 0.7 * k, 1.5, -36.0 + 1.2 * k), Vector3(-1.9 - 0.2 * k, 1.05, -30.6), 50.0)

func _hof(neu: bool, k: float) -> void:
	if neu:
		g.place_actor(g.filch, Vector3(4.6, 0, -10.6), 3.6)
		g.place_actor(g.cat, Vector3(3.6, 0, -11.2), 2.4)
		wisch = true
		_npc("g_hermine", Vector3(7.0, 0, -4.0), -1.6, [Vector3(-9.0, 0, -4.4)], 0.9)
		_npc("g_ron", Vector3(7.9, 0, -4.9), -1.6, [Vector3(-9.0, 0, -5.2)], 0.9)
		_npc("g_mcgonagall", Vector3(-7.0, 0, 6.0), 2.6, [Vector3(2.0, 0, -12.0)], 0.8, "teacher")
	g.cine_shot(Vector3(2.4 + 0.8 * k, 1.9 + 0.5 * k, -17.0), Vector3(-0.4 + 0.8 * k, 1.4, -6.0), 52.0)

func _gelaende(neu: bool, k: float) -> void:
	var Y := Grounds.Y
	if neu:
		g._set_sky("dusk")
		g.place_actor(g.filch, Vector3(-3.0, Y, 66.0), PI)
		g.place_actor(g.cat, Vector3(-2.0, Y, 66.6), PI)
		_npc("g_hagrid", Vector3(-9.0, Y, 44.0), PI, [Vector3(-26.0, Y, 30.0)], 1.0, "teacher")
	g.filch.input_dir = Vector3(0, 0, -1)
	g.cine_shot(Vector3(5.0, Y + 3.0 + 9.0 * k, 78.0 - 4.0 * k), Vector3(13.0, Y + 9.0 + 3.0 * k, 0.0), 56.0)

func _nacht(neu: bool, k: float) -> void:
	if neu:
		g.filch.input_dir = Vector3.ZERO
		c._night()
		g.place_actor(g.filch, Vector3(-0.4, 0, -25.0), PI)
		g.place_actor(g.cat, Vector3(0.5, 0, -24.2), PI)
		g.filch.set_lantern_mode(1)
	g.filch.input_dir = Vector3(0, 0, -1) if g.filch.global_position.z > -56.0 else Vector3.ZERO
	g.cine_shot(Vector3(1.2, 1.65, g.filch.global_position.z + 3.0 + 5.0 * k), Vector3(1.7, 1.15, g.filch.global_position.z - 6.0), 50.0)
