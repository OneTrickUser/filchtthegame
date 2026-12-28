# Filch – Sieben Jahre Hogwarts (Godot): Hauptprogramm
# Menüs, Spielstand, Level (Bahnhof / Schloss), Figuren, Kamera, Interaktionen, Einsammeln, Story-Ablauf.
extends Node3D

const SAVE_PATH := "user://filch_save.json"
const PROGRESS_PATH := "user://filch_progress.json"
# Zum Testen: alle Speicherpunkte in der Levelauswahl freigeschaltet. Auf false setzen,
# dann schaltet man sie erst durchs Spielen frei.
const UNLOCK_ALL := true
const JAHR3 := true      # Kapitel 6 ist noch in Arbeit (kommt mit v3)
const JAHR4 := true
const JAHR5 := true
const JAHR6 := true
const JAHR7 := true
var ko_ort = null          # Vector3: hier rappelt sich Filch in einer Aufgabe wieder auf (statt im Bett)
static var boot_action := ""

var ui: GameUI
var audio: Sfx
var level_root: Node3D
var station: Station
var castle: Castle
var gallery: Gallery
var crowd: Crowd
var village: Village
var seebad: Seebad
var gasse: Gasse
var zeltplatz: Zeltplatz
var zug: Expresszug
var abfahrt: Abfahrt
var map_view: MapView
var has_map := false
var dark_level := false
var filch: Actor
var cat: Actor
var active: Actor
var cam_pivot: Node3D
var spring: SpringArm3D
var camera: Camera3D
var title_cam: Camera3D
var cam_yaw := PI
var cam_pitch := -0.25
var cam_dist := 4.4
var cam_shake := 0.0
var cam_roll := 0.0         # Schräglage (Filch hat angestoßen)
var world_env: WorldEnvironment
var sun: DirectionalLight3D
var state := "title"
var interactables: Array = []
var markers: Array = []
var pickups: Array = []
var skip_fn := Callable()
var erfolge: Erfolge
var control_lock := false
var settings := Settings.new()
var no_switch := false
var cat_pinned := false
var cat_frei := false         # das Kapitel lenkt die Katze selbst (Mrs. Norris auf der Flucht, 1973)
var solo := false             # Katzennacht: nur Mrs. Norris ist unterwegs, Filch liegt im Bett
var sneak_on := false
var ducken_vorrang := false   # Zugdach: Ducken geht auch aus vollem Lauf
var t := 0.0
var last_say := -9.0
var ansehen := 30.0
var conf := 0
var arten := {}              # was genau: { Art: Anzahl } (siehe Funde.ARTEN), Summe = conf
var arten_dabei := {}        # davon noch in der Manteltasche
var stamina := 1.0
var chapter := 0
var perks := {}            # in der Werkstatt gebraut/gebastelt (bleibt im Spielstand)
var stamina_mul := 1.0      # Level können Rennen teurer machen (Verfolgungsjagd o. Ä.)
var hp := 100.0
var hp_hurt_t := -99.0
var downed := false
var conf_carried := 0       # konfiszierte Sachen, die Filch noch bei sich trägt (im Büro automatisch eingelagert)
var exhausted := false
var eye_strain := 0.0
var collected: Array = []
var save := {}
var step_acc := 0.0
var turnier_an := false      # Hausmeister-Turnier läuft: keine anderen Interaktionen
var dauerwischen := false      # Wischparadies im Raum der Wünsche: der Mopp wischt beim Laufen
var start_step := 0            # Abschnitt, mit dem das laufende Kapitel begonnen wurde
var cat_stuck := 0.0
var cat_last_dist := 0.0
var inside := false
var hold_snd := 0.0
var pause_time := 0
var dev_mode := ""
var dev_drive := false
var dev_cat_follow := false
var story_done := false:
	set(v):
		story_done = v
		Zeit.ferien = v
# Freies Frühjahr in Jahr 1 (Kapitel 4): Nebenjobs wie nach dem Schuljahr, aber die Schule läuft weiter
var frei_phase := false
func frei() -> bool:
	return story_done or frei_phase

# offene Welt (ab Kapitel 3)
var sickel := 0             # Geld aus Nebenjobs
var items := {}             # Trankzutaten und Questsachen: id -> Anzahl
var day := 1
var day_done := {}          # Nebenjobs, die heute schon erledigt sind
var freeroam: FreeRoam
var ruf: Ruf                # Ruf-Achsen, Katzen-Waage, Rettungspunkte, Humpeln
var journal: Journal
var koop: Koop               # Soft-Koop: Gamepad steuert Mrs. Norris
var chapter_ref             # laufendes Kapitel-Skript (für Tag/Nacht)
var grounds: Grounds
var dbg := {}

const START_FLAG := "user://start_laeuft.flag"

# Aufräumen: Eine frühere Version hat nach Abstürzen automatisch override.cfg (einfache Grafik)
# neben der exe angelegt. Die Abstürze lagen nicht an der Grafik -> Datei wieder entfernen.
func _crash_guard() -> bool:
	if OS.has_feature("editor"):
		return false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(START_FLAG))
	var ovr := OS.get_executable_path().get_base_dir().path_join("override.cfg")
	if FileAccess.file_exists(ovr) and FileAccess.get_file_as_string(ovr).begins_with("; Automatisch angelegt"):
		DirAccess.remove_absolute(ovr)
		if RenderingServer.get_current_rendering_method() == "gl_compatibility" and not "--rendering-method" in OS.get_cmdline_args():
			OS.set_restart_on_exit(true, OS.get_cmdline_args())
			get_tree().quit()
			return true
	return false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if _crash_guard():
		return
	setup_input()
	audio = Sfx.new()
	add_child(audio)
	if OS.get_environment("OHNE_SICHT") == "":
		var si := Sicht.new()
		add_child(si)
		si.setup(self)
	ui = GameUI.new()
	ui.audio = audio
	add_child(ui)
	ui.menu.connect(_on_menu)
	map_view = MapView.new()
	map_view.g = self
	ui.full.add_child(map_view)
	ui.full.move_child(map_view, ui.hud.get_index() + 1)
	ruf = Ruf.new(self)
	ui.gebruell = func(x): Bilanz.gebruellt(self, x)
	erfolge = Erfolge.new(self)
	kartei = Kartei.new(self)
	ui.spielt = func(): return dev_mode == "" and state == "play" and not in_cine and not get_tree().paused
	add_child(ruf)
	koop = Koop.new(self)
	pad = Pad.new()
	pad.setup(self)
	add_child(pad)
	journal = Journal.new()
	ui.full.add_child(journal)
	journal.build(self)
	setup_environment()
	spawn_actors()
	setup_camera()
	settings.load_file()
	ui.settings = settings
	settings.apply(self)
	ui.settings_changed.connect(func(): settings.apply(self))
	save = load_save()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dev="):
			dev_mode = a.substr(6)
		elif a == "--continue":
			boot_action = "continue"
	if dev_mode != "still":
		await make_portraits()
	if dev_mode != "":
		dev_run = DevRun.new()
		dev_run.run(self, dev_mode)
		return
	if OS.has_feature("verhandlung") or OS.get_environment("VERHANDLUNG") != "":
		VerhandlungSolo.los(self)
		return
	if boot_action == "continue" and not save.is_empty():
		boot_action = ""
		start_game(int(save.get("chapter", 1)), int(save.get("step", 0)), false)
	else:
		show_title()

# ---------------- Eingabe ----------------
var pad: Pad
var kartei: Kartei
func add_key(action: String, keys_list: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for k in keys_list:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)

func setup_input() -> void:
	add_key("move_f", [KEY_W, KEY_UP])
	add_key("move_b", [KEY_S, KEY_DOWN])
	add_key("move_l", [KEY_A, KEY_LEFT])
	add_key("move_r", [KEY_D, KEY_RIGHT])
	add_key("run", [KEY_SHIFT])
	add_key("sneak", [KEY_CTRL])
	add_key("jump", [KEY_SPACE])
	add_key("interact", [KEY_E])
	add_key("switch", [KEY_Q])
	add_key("skip", [KEY_N])
	add_key("lantern", [KEY_L])
	add_key("map", [KEY_M])
	add_key("journal", [KEY_J])
	add_key("inventar", [KEY_I])
	add_key("cloak", [KEY_T])
	add_key("spit", [KEY_G])
	add_key("zuhalten", [KEY_R])
	add_key("pause", [KEY_ESCAPE, KEY_P])

func _unhandled_input(e: InputEvent) -> void:
	if in_cine and state == "play" and not ui.dialog_active:
		if e.is_action_pressed("jump") or e.is_action_pressed("interact") or e.is_action_pressed("pause"):
			cine_skip = true
			get_viewport().set_input_as_handled()
		return
	if journal.is_open:
		if e.is_action_pressed("pause") or e.is_action_pressed("journal") or (e.is_action_pressed("inventar") and journal.page == "inventar"):
			journal.close()
			get_viewport().set_input_as_handled()
		elif e.is_action_pressed("inventar"):
			journal.show_page("inventar")
		return
	if e.is_action_pressed("pause"):
		if state == "play" and map_view.is_open:
			if not map_view.scripted:
				map_view.close()
		elif state == "play":
			pause()
		elif state == "pause" and Time.get_ticks_msec() - pause_time > 300:
			resume()
		return
	if state != "play":
		return
	if e is InputEventMouseButton and e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not ui.dialog_active:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if e.is_action_pressed("map"):
		toggle_map()
		return
	if e.is_action_pressed("journal") and not map_view.is_open and not ui.dialog_active and not in_cine:
		journal.open()
		return
	if e.is_action_pressed("inventar") and not map_view.is_open and not ui.dialog_active and not in_cine:
		journal.open("inventar")
		return
	if map_view.is_open:
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sens: float = settings.v.mouse_sens
		cam_yaw -= e.relative.x * 0.0035 * sens
		cam_pitch = clampf(cam_pitch - e.relative.y * 0.003 * sens * (-1.0 if settings.v.invert_y else 1.0), -1.2, 0.45)
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: cam_dist = maxf(1.8, cam_dist - 0.4)
		if e.button_index == MOUSE_BUTTON_WHEEL_DOWN: cam_dist = minf(9.0, cam_dist + 0.4)
	if ui.dialog_active or control_lock:
		return
	if e.is_action_pressed("sneak"):
		sneak_on = not sneak_on
	if e.is_action_pressed("jump") and t - last_say > 0.3:
		if active.jump() and active == filch:
			stamina = maxf(0.0, stamina - (0.02 if not active.climb.is_empty() else 0.01) * stamina_mul)
	if e.is_action_pressed("switch") and not no_switch:
		switch_actor(cat if active == filch else filch)
	if e.is_action_pressed("skip"):
		skip_task()
	if e.is_action_pressed("lantern") and solo:
		if chapter_ref is Katzennacht:
			chapter_ref.witterung()
	elif e.is_action_pressed("lantern"):
		filch.set_lantern_mode(0 if filch.lantern_mode == 3 else (filch.lantern_mode + 1) % 3)
		ui.toast((["„Lumos!“", "„Nox.“", "Laterne aus, hängt am Gürtel"] if perks.has("lumos") else ["Laterne an", "Laterne aus", "Laterne aus, hängt am Gürtel"])[filch.lantern_mode], 1.0)
	if e.is_action_pressed("interact"):
		var it = current_interact()
		if it and it.hold <= 0.0:
			if not it.immer:
				remove_interact(it)
			it.on_done.call()

func toggle_map() -> void:
	if map_view.scripted:
		return   # die Karte schreibt gerade (Begrüßung) – nicht zuklappen, sonst hängt die Szene
	if map_view.is_open:
		map_view.close()
		return
	if not has_map:
		ui.toast("Du hast noch keine Karte.", 1.4)
		return
	if freeroam != null and freeroam.dorf != null and freeroam.dorf.inside:
		ui.toast("Die Karte zeigt nur Hogwarts. Hogsmeade kennt sie nicht.", 1.8)
		return
	if freeroam != null and freeroam.wald != null and freeroam.wald.is_inside(active.global_position):
		ui.toast("Im Verbotenen Wald zeigt die Karte nur Bäume. Sehr viele Bäume.", 1.8)
		return
	if not map_view.available():
		ui.toast("Für diese Gegend zeigt die Karte nichts.", 1.6)
		return
	if ui.dialog_active or control_lock:
		return
	map_view.open()

# ---------------- Menüs & Spielstand ----------------
func _on_menu(a: String) -> void:
	if a.begins_with("level:"):
		var parts := a.split(":")
		ui.level_screen.visible = false
		start_game(int(parts[1]), int(parts[2]), true)
		return
	match a:
		"new":
			start_game(0, 0, true)
		"continue":
			if not save.is_empty():
				start_game(int(save.get("chapter", 1)), int(save.get("step", 0)), false)
		"settings":
			ui.title_menu.visible = false
			ui.pause_menu.visible = false
			ui.open_settings()
		"settings_back":
			settings.save_file()
			ui.settings_screen.visible = false
			if state == "title":
				ui.title_menu.visible = true
			else:
				ui.pause_menu.visible = true
		"controls":
			ui.title_menu.visible = false
			ui.pause_menu.visible = false
			ui.fill_controls()
			ui.ctrl_screen.visible = true
		"back":
			ui.ctrl_screen.visible = false
			if state == "title":
				ui.title_menu.visible = true
			else:
				ui.pause_menu.visible = true
		"bonus":
			_bonus()
		"levels":
			ui.title_menu.visible = false
			ui.fill_levels([["Prolog", Prologue.STEPS], ["Kapitel 1 – Der erste Abend", Chapter1.STEPS], ["Kapitel 2 – Halloween", Chapter2.STEPS], ["Kapitel 3 – Weihnachten", Chapter3.STEPS], ["Kapitel 4 – Prüfungen", Chapter4.SCHRITTE], ["Kapitel 5 – Jahr 2: Die Kammer", Chapter5.TEILE]] + ([["Kapitel 6 – Jahr 3: Der Streuner", Chapter6.TEILE6]] if JAHR3 else []) + ([["Kapitel 7 – Jahr 4: Der Feuerkelch", Chapter7.TEILE7]] if JAHR4 else []) + ([["Kapitel 8 – Jahr 5: Die Großinquisitorin", Chapter8.TEILE8]] if JAHR5 else []) + ([["Kapitel 9 – Jahr 6: Das Dunkle Mal", Chapter9.TEILE9]] if JAHR6 else []) + ([["Kapitel 10 – Jahr 7: Fegen", Chapter10.TEILE10]] if JAHR7 else []), _reached)
			ui.level_screen.visible = true
		"levels_back":
			ui.level_screen.visible = false
			ui.title_menu.visible = true
		"quit":
			get_tree().quit()
		"sprache", "sprache_de", "sprache_en":
			# die Skripte der anderen Sprache werden beim Start geladen (start.gd) – also einmal neu starten
			var neu: String = a.get_slice("_", 1) if a != "sprache" else ("de" if Settings.englisch() else "en")
			settings.v.sprache = neu
			settings.save_file()
			if freeroam != null and state != "title":
				autosave()
			OS.set_restart_on_exit(true, OS.get_cmdline_args())
			get_tree().quit()
		"resume":
			resume()
		"saveslot":
			save_to_slot()
		"foto":
			Fotomodus.start(self)
		"loadslot":
			load_from_slot()
		"checkpoint":
			_restart(true)
		"mainmenu":
			_restart(false)

# Hauptmenü / letzter Checkpoint: das Spiel sauber neu starten statt die Szene neu zu laden.
# (Beim Neuladen liefen wartende Story-Abläufe weiter und griffen in der Release-exe auf gelöschte
#  Objekte zu -> Absturz bzw. Hänger. Ein Neustart des Programms lässt nichts Altes übrig.)
func _restart(cont: bool) -> void:
	var args: Array = []
	var user := false
	for a in OS.get_cmdline_args():
		if a == "--":
			user = true
			continue
		if not user and a != "--continue":
			args.append(a)
	var ua: Array = []
	for a in OS.get_cmdline_user_args():
		if a != "--continue":
			ua.append(a)
	if cont:
		ua.append("--continue")
	if not ua.is_empty():
		args.append("--")
		args.append_array(ua)
	ui.fade(1.0, 0.25)
	OS.set_restart_on_exit(true, PackedStringArray(args))
	get_tree().quit()

func load_save() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	return d if d is Dictionary else {}

# Fortschritt (getrennt vom Spielstand): höchster erreichter Speicherpunkt
func _progress() -> Dictionary:
	if FileAccess.file_exists(PROGRESS_PATH):
		var d = JSON.parse_string(FileAccess.get_file_as_string(PROGRESS_PATH))
		if d is Dictionary:
			return d
	return {}

func _store_progress(d: Dictionary) -> void:
	if dev_mode != "":
		return
	var pf := FileAccess.open(PROGRESS_PATH, FileAccess.WRITE)
	if pf:
		pf.store_string(JSON.stringify(d))

func _reached(ch: int, step: int) -> bool:
	if UNLOCK_ALL:
		return true
	return ch * 100 + step <= int(_progress().get("best", 0))

var tunnels_found: Array = []
func add_tunnel(id: String) -> void:
	if id in tunnels_found:
		return
	tunnels_found.append(id)   # gehört zum Spielstand: ein neues Spiel muss sie wieder finden
	if tunnels_found.size() >= Tunnels.DEFS.size():
		erfolge.gib("gaenge")

# Auswahl mit Maus (Spiel steht still, solange die Liste offen ist)
func choose(title: String, options: Array, info := "", abbrechen := true) -> int:
	if ui.choice_panel != null:
		return -1
	control_lock = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var r: int = await ui.choose(title, options, info, abbrechen)
	if dev_mode == "" and state == "play":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	control_lock = false
	return r

# Tausch, Laden, Werkbank: Karten mit Symbolen (siehe GameUI.choose_karten)
func choose_karten(title: String, info: String, karten: Array, zu := "Fertig") -> int:
	if ui.choice_panel != null:
		return -1
	control_lock = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var r: int = await ui.choose_karten(title, info, karten, Inventar.alles(self), zu)
	if dev_mode == "" and state == "play":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	control_lock = false
	return r

# Selbst gebastelt: schneller zu Fuß
const TEMPO := { "stiefel": 0.07, "wachs": 0.06, "federn": 0.09 }
func tempo_bonus() -> float:
	var b := 1.0
	for k in TEMPO:
		if perks.has(k):
			b += TEMPO[k]
	if str(day_done.get("leih", "")) == "lauf":
		b += 0.10
	return b

func write_save(ch: int, step: int) -> void:
	save = { "chapter": ch, "step": step, "ansehen": ansehen, "conf": conf, "arten": arten.duplicate(), "collected": collected, "map": has_map, "perks": perks, "tunnels": tunnels_found,
		"sickel": sickel, "items": items, "day": day, "ruf": ruf.to_dict() }
	erfolge.gespeichert(ch)
	if dev_mode != "":
		return
	var pd := _progress()
	if ch * 100 + step > int(pd.get("best", 0)):
		pd["best"] = ch * 100 + step
		_store_progress(pd)
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(save))

# Zwischenspeichern im freien Spiel (nach dem Schlafen): Checkpoint bleibt, aber Tag/Ruf/Sachen werden mitgespeichert
func autosave() -> void:
	if save.is_empty():
		return
	write_save(int(save.get("chapter", chapter)), int(save.get("step", 0)))

# ---------------- Speicher-Slots ----------------
const SLOT_FMT := "user://slot_%d.json"
const SLOTS := 3
const CH_NAMES := ["Prolog", "Kapitel 1", "Kapitel 2", "Kapitel 3", "Kapitel 4", "Kapitel 5", "Kapitel 6", "Kapitel 7", "Kapitel 8", "Kapitel 9", "Kapitel 10"]

func _slot_data(i: int) -> Dictionary:
	var p := SLOT_FMT % i
	if not FileAccess.file_exists(p):
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if d is Dictionary else {}

func _slot_label(i: int) -> String:
	var d := _slot_data(i)
	if d.is_empty():
		return "Slot %d – leer" % i
	var ch := int(d.get("chapter", 0))
	return "Slot %d – %s, Tag %d · %s" % [i, CH_NAMES[clampi(ch, 0, CH_NAMES.size() - 1)], int(d.get("day", 1)), str(d.get("saved_at", ""))]

func _slot_labels() -> Array:
	var a: Array = []
	for i in range(1, SLOTS + 1):
		a.append(_slot_label(i))
	return a

# Bonusmodi: eigene Spielstände, die Geschichte bleibt unberührt. [Kapitel, Titel, Text, Schlüssel im Fortschritt, Bestwert-Art]
const BONUS := [
	[ERSTTAG, "Der erste Tag", "1973. Ein junger Filch, ein alter Hausmeister und ein Koffer, der miaut.", "erstertag", "%d von 100"],
	[ZUGFAHRT, "Die Fahrkarten, bitte!", "1992. Filch ist Schaffner im Hogwarts-Express. Elf Karten, drei Schwarzfahrer, ein Dach.", "schaffner", "%d von 100"],
	[AUSFLUG, "Betriebsausflug", "Mai 1992. Acht Lehrer im Muggel-Putzmuseum. Und Filchs erster Staubsauger.", "ausflug", "%d von 100"],
	[EINKAUF, "Einkaufstag", "Filch in der Winkelgasse, mit vierzig Galleonen und ohne Zauberstab.", "einkaufstag", "%d von 100"],
	[KISTEN, "Seifenkistenrennen", "1995. Bergab nach Hogsmeade gegen Hagrid, Draco und eine Badewanne mit Raketen.", "seifenkiste", "%d von 100"],
	[ZELT, "Platzwart", "Quidditch-Weltmeisterschaft 1994. Hunderttausend Zauberer, fünf Klos, ein Filch.", "platzwart", "%d von 100"],
	[STREIK, "Streik!", "Februar 1995. Kein Geld für Essig, kein Filch. Der Hausmeister legt den Mopp nieder.", "streik", "%d von 100"],
	[PROZESS, "Einspruch!", "Mrs. Norris steht vor dem Zaubergamot. Ihr Anwalt hat einen Mopp.", "prozess", "%d von 100"],
	[BUEHNE, "Vorhang auf!", "Februar 1993. Lockhart spielt sein Leben, Filch macht Donner, Nebel und Licht.", "vorhang", "%d von 100"],
	[PUTZ, "Frühjahrsputz", "März 1996. Unter tausend Jahren Dreck warten acht Wandbilder und ein Beweis.", "putz", "%d von 100"],
	[NEUER, "Der Neue", "November 1995. Ein Schluck Vielsafttrank, und Filch ist elf. Erste Stunde: Zauberkunst.", "neuer", "%d von 100"],
	[VERTRETUNG, "Vertretungsstunde", "Januar 1996. Alle Lehrer sind krank. Professor Filch unterrichtet. Umbridge schaut zu.", "vertretung", "%d von 100"],
	[RADIO, "Radio Besenkammer", "Winter 1997. Die Carrows hören mit. Und ganz Hogwarts auch.", "radio", "%d von 100"],
	[ALLEIN, "Filch allein zu Haus", "Heiligabend 1993. Alle haben Filch vergessen. Nur zwei Einbrecher nicht.", "allein", "%d von 100"],
	[SILVESTER, "Silvester 1999", "Abendessen für fünf, ein Käfer frisst das Jahr, und um Mitternacht muss die Zahl stimmen.", "silvester", "%d von 100"],
	[NACHFOLGER, "Der Nachfolger", "Juni 2006. Filch soll in Rente. Sechs Bewerber, ein Schlüsselbund, eine letzte Nacht.", "nachfolger", "%d von 100"],
	[URLAUB, "Urlaub", "Dumbledore schickt Filch ans Meer. Er erholt sich, indem er aufräumt.", "urlaub", "%d von 100"],
	[KATZE, "Katzennacht", "Filch liegt krank im Bett. Mrs. Norris hütet das Schloss allein.", "katzennacht", "%d"],
	[SPUK, "Poltergeist", "Du bist Peeves. Fünf Minuten Chaos, und Filch jagt dich.", "poltergeist", "%d"],
	[SCHICHT, "Nachtschicht", "Endlosmodus. Erwischen, wischen, durchhalten.", "schicht", "%d"],
]

func _bonus() -> void:
	ui.title_menu.visible = false
	var p := _progress()
	var pa := PanelContainer.new()
	pa.add_theme_stylebox_override("panel", ui.parchment(0.98))
	ui.place(pa, Control.PRESET_CENTER, -780, -430, 780, 430)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	pa.add_child(v)
	var ti: Label = ui.lbl(40, Color(0.45, 0.15, 0.08), ui.font_b)
	ti.text = "Bonusgeschichten und Extras"
	ti.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(ti)
	var gr := GridContainer.new()
	gr.columns = 4
	gr.add_theme_constant_override("h_separation", 10)
	gr.add_theme_constant_override("v_separation", 8)
	v.add_child(gr)
	var heut := Tagesheft.heute(self)
	for i in BONUS.size():
		var e: Array = BONUS[i]
		var b: Button = ui.button("", "")
		b.custom_minimum_size = Vector2(374, 114)
		b.pressed.connect(func(): ui.choice_made.emit(i))
		gr.add_child(b)
		var r: RichTextLabel = ui.rich(15, Color(0.2, 0.14, 0.08))
		r.set_anchors_preset(Control.PRESET_FULL_RECT)
		r.offset_left = 100; r.offset_right = -4; r.offset_top = 3
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var wert = p.get(e[3])
		if e[3] == "schicht":
			wert = null if p.get("schicht", []).is_empty() else p.schicht[0].p
		r.text = "[font_size=20][color=#7a1c10][b]%s[/b][/color][/font_size]\n%s\n[font_size=14][i]%s[/i][/font_size]" % [e[1], e[2], "Noch nicht gespielt" if wert == null else "Bestwert: " + e[4] % int(wert)]
		b.add_child(r)
		var bi := TextureRect.new()       # Bild aus dem Spiel (assets/bilder/bonus.jpg, drei Spalten zu 256 px, Reihenfolge wie oben)
		var at := AtlasTexture.new()
		at.atlas = load("res://assets/bilder/bonus.jpg")
		at.region = Rect2(i % 3 * 256, i / 3 * 256, 256, 256)
		bi.texture = at
		bi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bi.position = Vector2(7, 13)
		bi.size = Vector2(88, 88)
		bi.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(bi)
		if e[3] == heut.key:       # Aushang des Tages: Siegel in der Ecke
			var si: Label = ui.lbl(14, Color(0.98, 0.93, 0.80), ui.font_b)
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.16, 0.42, 0.18) if Tagesheft.erledigt(self) else Color(0.62, 0.12, 0.08)
			sb.set_corner_radius_all(5)
			sb.content_margin_left = 6; sb.content_margin_right = 6; sb.content_margin_top = 1; sb.content_margin_bottom = 1
			si.add_theme_stylebox_override("normal", sb)
			si.text = "ERLEDIGT" if Tagesheft.erledigt(self) else "HEUTE %d+" % heut.ziel
			b.add_child(si)
			si.position = Vector2(5, 80)
		if i == 0:
			b.call_deferred("grab_focus")
	var un: RichTextLabel = ui.rich(19, Color(0.3, 0.22, 0.14))
	un.fit_content = true
	un.text = "[center]%s\n[font_size=16][i]Der Spielstand der Geschichte bleibt von allem hier unberührt.[/i][/font_size][/center]" % Tagesheft.zeile(self)
	v.add_child(un)
	var zu: Button = ui.button("Zurück", "")
	zu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	zu.pressed.connect(func(): ui.choice_made.emit(-1))
	v.add_child(zu)
	ui.full.add_child(pa)
	ui.choice_panel = pa
	pa.set_meta("pflicht", false)
	var c: int = await ui.choice_made
	pa.queue_free()
	ui.choice_panel = null
	if c < 0:
		ui.title_menu.visible = true
		return
	start_game(BONUS[c][0], 0, true)

func save_to_slot() -> void:
	ui.pause_menu.visible = false
	var opts := _slot_labels()
	var c: int = await choose("Spiel speichern", opts, "Gespeichert wird der Stand ab dem letzten Checkpoint – mit Tag, Sickeln, Ruf und Sachen.")
	if c >= 0 and c < SLOTS:
		autosave()
		var d := save.duplicate(true)
		var t := Time.get_datetime_dict_from_system()
		d["saved_at"] = "%02d.%02d. %02d:%02d" % [t.day, t.month, t.hour, t.minute]
		var f := FileAccess.open(SLOT_FMT % (c + 1), FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(d))
			f.close()
			ui.toast("Gespeichert in Slot %d." % (c + 1), 1.6)
	if state == "pause":
		ui.pause_menu.visible = true

func load_from_slot() -> void:
	ui.title_menu.visible = false
	var opts := _slot_labels()
	var c: int = await choose("Spielstand laden", opts)
	if c >= 0 and c < SLOTS:
		var d := _slot_data(c + 1)
		if not d.is_empty():
			save = d
			if dev_mode == "":
				var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
				if f:
					f.store_string(JSON.stringify(save))
			start_game(int(save.get("chapter", 1)), int(save.get("step", 0)), false)
			return
		ui.toast("Der Slot ist leer.", 1.4)
	ui.title_menu.visible = true

func show_title() -> void:
	state = "title"
	load_level("castle")
	place_actor(filch, Vector3(0.6, 0, 6.5), PI * 0.85)
	place_actor(cat, Vector3(1.5, 0, 6.0), PI * 0.8)
	ui.show_hud(false)
	ui.title_menu.visible = true
	ui.btn_cont.disabled = save.is_empty()
	ui.btn_cont.focus_mode = Control.FOCUS_NONE if save.is_empty() else Control.FOCUS_ALL
	title_cam.current = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	audio.start()
	ui.fade(0.0, 1.5)

func pause() -> void:
	state = "pause"
	pause_time = Time.get_ticks_msec()
	get_tree().paused = true
	ui.pause_menu.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func resume() -> void:
	if ui.settings_screen and ui.settings_screen.visible:
		settings.save_file()
		ui.settings_screen.visible = false
	ui.pause_menu.visible = false
	ui.ctrl_screen.visible = false
	get_tree().paused = false
	state = "play"
	if dev_mode == "":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

const SCHICHT := 99       # Nachtschicht (Endlosmodus), kein Kapitel der Geschichte
const KATZE := 98         # Katzennacht (Bonusgeschichte), ebenso
const URLAUB := 96        # Urlaub (Bonusgeschichte am Meer), ebenso
const ERSTTAG := 95       # Der erste Tag (Bonusgeschichte 1973), ebenso
const EINKAUF := 94       # Einkaufstag in der Winkelgasse (Bonusgeschichte), ebenso
const NACHFOLGER := 80   # Der Nachfolger (Bonusgeschichte, Juni 2006), ebenso
const STREIK := 81       # Streik! (Bonusgeschichte, Februar 1995), ebenso
const VERTRETUNG := 82   # Vertretungsstunde (Bonusgeschichte, Januar 1996), ebenso
const RADIO := 83        # Radio Besenkammer (Bonusgeschichte, Winter 1997/98), ebenso
const AUSFLUG := 84      # Betriebsausflug (Bonusgeschichte, Mai 1992), ebenso
const NEUER := 85        # Der Neue (Bonusgeschichte, November 1995), ebenso
const BUEHNE := 86        # Vorhang auf! (Bonusgeschichte, Valentinstag 1993), ebenso
const PUTZ := 87          # Frühjahrsputz (Bonusgeschichte, März 1996), ebenso
const ALLEIN := 88        # Filch allein zu Haus (Bonusgeschichte, Heiligabend 1993), ebenso
const KISTEN := 89        # Seifenkistenrennen (Bonusspiel), ebenso
const ZUGFAHRT := 90      # Die Fahrkarten, bitte! (Bonusgeschichte, Filch als Schaffner), ebenso
const PROZESS := 91       # Einspruch! (Bonusgeschichte, Mrs. Norris vor Gericht), ebenso
const SILVESTER := 92     # Silvester 1999 (Bonusgeschichte), ebenso
const ZELT := 93          # Platzwart bei der Quidditch-Weltmeisterschaft (Bonusgeschichte), ebenso
const SPUK := 97          # Poltergeist (Bonusmodus mit Peeves), ebenso

func start_game(ch: int, step: int, fresh: bool) -> void:
	erfolge.neu()
	ui.title_menu.visible = false
	sneak_on = false
	ducken_vorrang = false
	cat_unten = false
	if fresh:
		ansehen = 30.0; conf = 0; arten = {}; collected = []; has_map = false; perks = {}
		tunnels_found = []
		sickel = 0; items = {}; day = 1
		ruf.reset()
	else:
		ruf.from_dict(save.get("ruf", {}))
		sickel = int(save.get("sickel", 0)); items = save.get("items", {}); day = int(save.get("day", 1))
		tunnels_found = []
		for id in save.get("tunnels", []):
			tunnels_found.append(String(id))
		ansehen = float(save.get("ansehen", 30.0)); conf = int(save.get("conf", 0)); arten = (save.get("arten", {}) as Dictionary).duplicate(); collected = save.get("collected", [])
		has_map = bool(save.get("map", false))
		perks = save.get("perks", {})
	if ch >= 1:
		has_map = true
	ui.set_ansehen(ansehen)
	ui.set_money(sickel, ch >= 3)
	ruf.heal()
	ui.set_schueler(ruf.schueler, ch >= 3)
	chapter = ch
	Npc.gold_level = clampf(0.08 + float(ch) / 7.0, 0.0, 1.0)
	conf_carried = 0
	_arten_pruefen()
	hp = 100.0
	downed = false
	ui.set_hp(hp)
	ui.set_conf(conf_carried, conf)
	await ui.fade(1.0, 0.4)
	state = "play"
	camera.current = true
	audio.start()
	if dev_mode == "":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if ch == URLAUB:
		load_level("seebad")
		chapter_ref = Urlaub.new(self)
		start_step = 0
		await chapter_ref.run()
		return
	if ch == EINKAUF:
		load_level("gasse")
		chapter_ref = Einkaufstag.new(self)
		start_step = 0
		await chapter_ref.run()
		return
	if ch == ZELT:
		load_level("zelt")
		chapter_ref = Platzwart.new(self)
		start_step = 0
		await chapter_ref.run()
		return
	if ch == KISTEN:
		load_level("abfahrt")
		chapter_ref = Seifenkisten.new(self)
		start_step = 0
		await chapter_ref.run()
		return
	if ch == ZUGFAHRT:
		load_level("express")
		chapter_ref = Schaffner.new(self)
		start_step = 0
		await chapter_ref.run()
		return
	if ch in [SCHICHT, KATZE, SPUK, ERSTTAG, SILVESTER, PROZESS, ALLEIN, PUTZ, BUEHNE, NEUER, AUSFLUG, RADIO, VERTRETUNG, STREIK, NACHFOLGER]:
		load_level("castle")
		chapter_ref = Nachfolger.new(self) if ch == NACHFOLGER else Streik.new(self) if ch == STREIK else Vertretung.new(self) if ch == VERTRETUNG else Rundfunk.new(self) if ch == RADIO else Ausflug.new(self) if ch == AUSFLUG else Neuer.new(self) if ch == NEUER else Vorhang.new(self) if ch == BUEHNE else Putz.new(self) if ch == PUTZ else AlleinZuHaus.new(self) if ch == ALLEIN else Prozess.new(self) if ch == PROZESS else Silvester.new(self) if ch == SILVESTER else ErsterTag.new(self) if ch == ERSTTAG else Nachtschicht.new(self) if ch == SCHICHT else (Katzennacht.new(self) if ch == KATZE else Poltergeist.new(self))
		start_step = 0
		await chapter_ref.run()
		return
	if ch == 0:
		load_level("station" if step < Prologue.ARRIVAL else "village")
		await Prologue.new(self).run(step)
		step = 0
	if ch <= 1:
		chapter = 1
		load_level("castle")
		await Chapter1.new(self).run(step)
		step = 0
	# Kapitel 2: Schloss frisch laden (keine Reste aus Kapitel 1)
	if ch <= 2:
		chapter = 2
		load_level("castle")
		chapter_ref = Chapter2.new(self)
		start_step = step
		await chapter_ref.run(step)
		step = 0
	# Kapitel 3: offene Welt (Ländereien, Nebenjobs) + Weihnachten
	if ch <= 3:
		chapter = 3
		ui.set_money(sickel, true)
		load_level("castle")
		chapter_ref = Chapter3.new(self)
		start_step = step
		await chapter_ref.run(step)
		step = 6             # Jahr 1 geht mit dem freien Frühjahr weiter
	# Kapitel 4: Sommer, Prüfungen, Fluffy, das Urteil
	if ch <= 4:
		chapter = 4
		story_done = false
		frei_phase = false
		ui.set_money(sickel, true)
		load_level("castle")
		chapter_ref = Chapter4.new(self)
		start_step = step
		await chapter_ref.run(step)
		step = 0
	# Kapitel 5: Jahr 2 – die Kammer
	if ch <= 5:
		chapter = 5
		_neues_jahr(ch < 5)
		story_done = false
		frei_phase = false
		ui.set_money(sickel, true)
		load_level("castle")
		chapter_ref = Chapter5.new(self)
		start_step = step
		await chapter_ref.run(step)
		step = 0
	# Kapitel 6: Jahr 3 – der Streuner
	if not JAHR3 and ch < 6:
		return
	if ch <= 6:
		chapter = 6
		_neues_jahr(ch < 6)
		story_done = false
		frei_phase = false
		ui.set_money(sickel, true)
		load_level("castle")
		chapter_ref = Chapter6.new(self)
		start_step = step
		await chapter_ref.run(step)
		step = 0
	# Kapitel 7: Jahr 4 – der Feuerkelch
	if not JAHR4 and ch < 7:
		return
	if ch <= 7:
		chapter = 7
		_neues_jahr(ch < 7)
		story_done = false
		frei_phase = false
		ui.set_money(sickel, true)
		load_level("castle")
		chapter_ref = Chapter7.new(self)
		start_step = step
		await chapter_ref.run(step)
		step = 0
	# Kapitel 8: Jahr 5 – Umbridge
	if not JAHR5 and ch < 8:
		return
	if ch <= 8:
		chapter = 8
		_neues_jahr(ch < 8)
		story_done = false
		frei_phase = false
		ui.set_money(sickel, true)
		load_level("castle")
		chapter_ref = Chapter8.new(self)
		start_step = step
		await chapter_ref.run(step)
		step = 0
	# Kapitel 9: Jahr 6 – die Nacht des Dunklen Mals
	if not JAHR6 and ch < 9:
		return
	if ch <= 9:
		chapter = 9
		_neues_jahr(ch < 9)
		story_done = false
		frei_phase = false
		ui.set_money(sickel, true)
		load_level("castle")
		chapter_ref = Chapter9.new(self)
		start_step = step
		await chapter_ref.run(step)
		step = 0
	# Kapitel 10: Jahr 7 – die Schlacht und danach
	if not JAHR7 and ch < 10:
		return
	chapter = 10
	_neues_jahr(ch < 10)
	story_done = false
	frei_phase = false
	ui.set_money(sickel, true)
	load_level("castle")
	chapter_ref = Chapter10.new(self)
	start_step = step
	await chapter_ref.run(step)

# Sommerferien: Lehrer und Schüler vergessen Gutes wie Schlechtes, das Ansehen rückt ein Stück zur Mitte
func _neues_jahr(neu: bool) -> void:
	if neu:
		Zeugnis.leeren(self)
		ansehen = lerpf(ansehen, 45.0, 0.4)
		ui.set_ansehen(ansehen)
		if ruf:
			ruf.schueler = lerpf(ruf.schueler, 40.0, 0.4)
			ui.set_schueler(ruf.schueler)

# ---------------- Level ----------------
func load_level(which: String) -> void:
	for m in markers:
		m.node.queue_free()
	markers.clear()
	for p in pickups:
		p.node.queue_free()
	pickups.clear()
	interactables.clear()
	skip_fn = Callable()
	ko_ort = null
	if level_root:
		level_root.queue_free()
	station = null
	village = null
	seebad = null
	gasse = null
	zeltplatz = null
	zug = null
	abfahrt = null
	cam_roll = 0.0
	castle = null
	freeroam = null
	grounds = null
	day_done = {}
	if journal:
		journal.verfolgen("")
		journal.close()
	gallery = null
	crowd = null
	level_root = Node3D.new()
	level_root.name = "Level"
	level_root.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(level_root)
	map_view.close()
	map_view.set_info({})
	dark_level = false
	audio.birds = which == "station"
	audio.set_track("bahnhof" if which == "station" else "titel")
	if which == "station":
		station = Station.new()
		station.build(level_root)
		_set_sky("station")
		audio.set_outdoors(false)
		crowd = Crowd.new()
		level_root.add_child(crowd)
		crowd.setup(self, Crowd.station_defs())
	elif which == "ride":
		var ride := TrainRide.new()
		level_root.add_child(ride)
		ride.build(self)
		_set_sky("dusk")
		audio.set_outdoors(true)
	elif which == "village":
		village = Village.new()
		station = village
		village.build(level_root)
		_set_sky("night")
		dark_level = true
		audio.set_outdoors(true)
		crowd = Crowd.new()
		level_root.add_child(crowd)
		crowd.setup(self, Crowd.village_defs())
		map_view.set_info(village.map_info())
	elif which == "gasse":
		gasse = Gasse.new()
		station = gasse
		gasse.build(level_root)
		_set_sky("gasse")
		audio.set_outdoors(true)
		map_view.set_info(gasse.map_info())
	elif which == "zelt":
		zeltplatz = Zeltplatz.new()
		station = zeltplatz
		zeltplatz.build(level_root)
		_set_sky("moor")
		audio.set_outdoors(true)
		map_view.set_info(zeltplatz.map_info())
	elif which == "abfahrt":
		abfahrt = Abfahrt.new()
		station = abfahrt
		abfahrt.build(level_root)
		_set_sky("rennen")
		audio.set_outdoors(true)
	elif which == "express":
		zug = Expresszug.new()
		station = zug
		zug.build(level_root)
		_set_sky("express")
		audio.set_outdoors(false)
	elif which == "seebad":
		seebad = Seebad.new()
		station = seebad
		seebad.build(level_root)
		_set_sky("meer")
		audio.set_outdoors(true)
		map_view.set_info(seebad.map_info())
	else:
		castle = Castle.new()
		level_root.add_child(castle)
		castle.build()
		# Hauptmenü: Abendstimmung mit Schülern. Kapitel 1 spielt während des Festessens:
		# Nacht, alle Schüler sind in der Großen Halle -> Hof und Korridore leer.
		var feast := state != "title"
		_set_sky("night" if feast else "dusk")
		dark_level = feast
		audio.birds = not feast
		map_view.set_info(castle.map_info())
		gallery = Gallery.new()
		level_root.add_child(gallery)
		gallery.setup(self)
		if not feast:
			crowd = Crowd.new()
			level_root.add_child(crowd)
			crowd.setup(self, Crowd.castle_defs())
		audio.set_outdoors(true)
	inside = false

func level_spots() -> Dictionary:
	return station.spots if station else castle.spots

func ground_at(x: float, z: float, y: float) -> float:
	if castle:
		return castle.ground_at(x, z, y)
	return 0.0

func lnode(n: Node) -> Node:
	level_root.add_child(n)
	return n

# ---------------- Licht & Atmosphäre ----------------
var sky_mat: ShaderMaterial
var sky_mode := ""
var wetter: Wetter
var post: Dienstpost

func setup_environment() -> void:
	world_env = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.radiance_size = Sky.RADIANCE_SIZE_128
	sky_mat = ShaderMaterial.new()
	sky_mat.shader = load("res://shaders/himmel.gdshader")
	env.sky.sky_material = sky_mat
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ssao_enabled = true
	env.ssao_radius = 1.2
	env.ssao_intensity = 2.2
	env.ssil_enabled = true
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.1
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.fog_enabled = true
	env.volumetric_fog_enabled = true
	env.volumetric_fog_anisotropy = 0.55
	env.volumetric_fog_length = 70.0
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.06
	env.adjustment_contrast = 1.06
	world_env.environment = env
	add_child(world_env)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 70.0
	sun.directional_shadow_split_1 = 0.06
	sun.directional_shadow_split_2 = 0.18
	sun.directional_shadow_split_3 = 0.45
	sun.light_angular_distance = 0.6
	sun.shadow_blur = 1.5
	sun.directional_shadow_pancake_size = 120.0   # sonst scheint die Sonne nah an der Kamera durch Wände
	add_child(sun)

# Tageszeiten: Himmel, Sonne/Mond, Umgebungslicht, Nebel
const SKIES := {
	# mondhelle Nacht: kaltes Blau draußen, warme Fackeln drinnen
	"night": { "gi": 2.4, "top": Color(0.035, 0.055, 0.14), "mid": Color(0.09, 0.13, 0.25), "horizon": Color(0.24, 0.24, 0.36), "ground": Color(0.05, 0.05, 0.08), "energy": 1.0,
		"dir": Vector3(-0.74, 0.5, 0.36), "disc": Color(0.55, 0.65, 0.95), "halo": 1.0, "moon": 1.0, "stars": 1.0, "cloud": 0.35, "lit": Color(0.42, 0.47, 0.62), "dark": Color(0.13, 0.15, 0.24),
		"light": Color(0.62, 0.73, 1.0), "le": 1.5, "amb": 2.0, "exp": 1.5, "fog": Color(0.13, 0.16, 0.25), "fd": 0.004, "fs": 0.1, "vd": 0.011, "va": Color(0.7, 0.76, 0.9), "sat": 0.98 },
	# goldene Stunde
	"dusk": { "gi": 1.25, "top": Color(0.16, 0.3, 0.58), "mid": Color(0.5, 0.52, 0.68), "horizon": Color(1.0, 0.7, 0.47), "ground": Color(0.3, 0.24, 0.22), "energy": 1.0,
		"dir": Vector3(-0.62, 0.42, 0.52), "disc": Color(1.0, 0.72, 0.42), "halo": 1.3, "moon": 0.0, "stars": 0.0, "cloud": 0.45, "lit": Color(1.0, 0.86, 0.72), "dark": Color(0.45, 0.4, 0.52),
		"light": Color(1.0, 0.8, 0.6), "le": 2.5, "amb": 0.8, "exp": 1.05, "fog": Color(0.72, 0.58, 0.52), "fd": 0.0014, "fs": 0.08, "vd": 0.006, "va": Color(0.95, 0.88, 0.84), "sat": 1.08 },
	# Nachmittag im Hogwarts-Express: Sonne schräg durch die Fenster
	"express": { "gi": 1.1, "top": Color(0.18, 0.36, 0.66), "mid": Color(0.46, 0.60, 0.80), "horizon": Color(0.90, 0.84, 0.74), "ground": Color(0.32, 0.31, 0.27), "energy": 1.0,
		"dir": Vector3(-0.72, 0.44, 0.34), "disc": Color(1.0, 0.90, 0.70), "halo": 0.9, "moon": 0.0, "stars": 0.0, "cloud": 0.46, "lit": Color(1.0, 0.97, 0.90), "dark": Color(0.54, 0.56, 0.62),
		"light": Color(1.0, 0.89, 0.70), "le": 2.9, "amb": 1.1, "exp": 1.12, "fog": Color(0.76, 0.75, 0.70), "fd": 0.0016, "fs": 0.08, "vd": 0.004, "va": Color(0.96, 0.93, 0.88), "sat": 1.06 },
	# Maitag auf der Rennstrecke (Seifenkisten): hohe Sonne, helle Tannen
	"rennen": { "gi": 1.1, "top": Color(0.14, 0.34, 0.70), "mid": Color(0.42, 0.60, 0.84), "horizon": Color(0.86, 0.88, 0.86), "ground": Color(0.32, 0.33, 0.27), "energy": 1.0,
		"dir": Vector3(-0.78, 0.62, -0.12), "disc": Color(1.0, 0.94, 0.80), "halo": 0.8, "moon": 0.0, "stars": 0.0, "cloud": 0.44, "lit": Color(1.0, 0.99, 0.95), "dark": Color(0.58, 0.61, 0.68),
		"light": Color(1.0, 0.93, 0.79), "le": 2.9, "amb": 2.9, "exp": 1.12, "fog": Color(0.74, 0.77, 0.76), "fd": 0.0010, "fs": 0.05, "vd": 0.0, "va": Color(0.96, 0.95, 0.90), "sat": 1.1 },
	# Bahnhof, tagsüber leicht bewölkt
	"station": { "gi": 1.0, "top": Color(0.22, 0.4, 0.68), "mid": Color(0.5, 0.63, 0.8), "horizon": Color(0.86, 0.87, 0.88), "ground": Color(0.35, 0.34, 0.33), "energy": 1.0,
		"dir": Vector3(0.7, 0.62, 0.36), "disc": Color(1.0, 0.92, 0.78), "halo": 0.8, "moon": 0.0, "stars": 0.0, "cloud": 0.62, "lit": Color(1.0, 0.98, 0.95), "dark": Color(0.55, 0.58, 0.65),
		"light": Color(1.0, 0.92, 0.8), "le": 2.5, "amb": 1.35, "exp": 1.12, "fog": Color(0.72, 0.74, 0.78), "fd": 0.003, "fs": 0.1, "vd": 0.012, "va": Color(0.92, 0.92, 0.94), "sat": 1.06 },
	# Sommertag am Meer und Abend auf der Seebrücke (Bonusgeschichte „Urlaub“)
	"meer": { "gi": 1.0, "top": Color(0.10, 0.30, 0.66), "mid": Color(0.36, 0.58, 0.84), "horizon": Color(0.76, 0.84, 0.90), "ground": Color(0.30, 0.38, 0.42), "energy": 1.0,
		"dir": Vector3(-0.78, 0.60, 0.02), "disc": Color(1.0, 0.95, 0.84), "halo": 0.8, "moon": 0.0, "stars": 0.0, "cloud": 0.34, "lit": Color(1.0, 0.99, 0.97), "dark": Color(0.62, 0.67, 0.75),
		"light": Color(1.0, 0.94, 0.83), "le": 2.6, "amb": 1.75, "exp": 1.05, "fog": Color(0.72, 0.79, 0.85), "fd": 0.0011, "fs": 0.04, "vd": 0.0, "va": Color(0.94, 0.95, 0.96), "sat": 1.06 },
	"gasse": { "gi": 1.0, "top": Color(0.16, 0.34, 0.66), "mid": Color(0.44, 0.60, 0.82), "horizon": Color(0.84, 0.86, 0.86), "ground": Color(0.34, 0.31, 0.28), "energy": 1.0,
		"dir": Vector3(-0.34, 0.80, 0.50), "disc": Color(1.0, 0.94, 0.80), "halo": 0.8, "moon": 0.0, "stars": 0.0, "cloud": 0.42, "lit": Color(1.0, 0.99, 0.95), "dark": Color(0.60, 0.62, 0.68),
		"light": Color(1.0, 0.91, 0.76), "le": 2.8, "amb": 2.5, "exp": 1.08, "fog": Color(0.76, 0.74, 0.70), "fd": 0.0014, "fs": 0.05, "vd": 0.006, "va": Color(0.96, 0.92, 0.86), "sat": 1.08 },
	"meerabend": { "gi": 1.2, "top": Color(0.10, 0.18, 0.42), "mid": Color(0.55, 0.42, 0.52), "horizon": Color(1.0, 0.58, 0.30), "ground": Color(0.30, 0.22, 0.22), "energy": 1.0,
		"dir": Vector3(-0.16, 0.13, -0.97), "disc": Color(1.0, 0.62, 0.30), "halo": 1.6, "moon": 0.0, "stars": 0.12, "cloud": 0.46, "lit": Color(1.0, 0.68, 0.48), "dark": Color(0.36, 0.28, 0.42),
		"light": Color(1.0, 0.64, 0.38), "le": 2.3, "amb": 0.95, "exp": 1.1, "fog": Color(0.80, 0.50, 0.38), "fd": 0.0010, "fs": 0.06, "vd": 0.0, "va": Color(1.0, 0.82, 0.70), "sat": 1.08 },
	# Früher Morgen im Moor: Nebel überm Gras, blasse Sonne (Bonusgeschichte „Platzwart“)
	"moor": { "gi": 1.1, "top": Color(0.24, 0.32, 0.46), "mid": Color(0.52, 0.55, 0.62), "horizon": Color(0.88, 0.76, 0.62), "ground": Color(0.30, 0.29, 0.28), "energy": 1.0,
		"dir": Vector3(0.82, 0.20, 0.42), "disc": Color(1.0, 0.86, 0.66), "halo": 1.4, "moon": 0.0, "stars": 0.0, "cloud": 0.66, "lit": Color(1.0, 0.88, 0.76), "dark": Color(0.46, 0.46, 0.54),
		"light": Color(1.0, 0.84, 0.66), "le": 1.7, "amb": 1.15, "exp": 1.1, "fog": Color(0.74, 0.72, 0.70), "fd": 0.006, "fs": 0.18, "vd": 0.022, "va": Color(0.94, 0.92, 0.90), "sat": 1.0 },
	# Schultag im Schloss und auf den Ländereien: klare Bergluft, nur fern ein Hauch Dunst
	"tag": { "gi": 1.0, "top": Color(0.22, 0.4, 0.68), "mid": Color(0.5, 0.63, 0.8), "horizon": Color(0.86, 0.87, 0.88), "ground": Color(0.35, 0.34, 0.33), "energy": 1.0,
		"dir": Vector3(0.7, 0.62, 0.36), "disc": Color(1.0, 0.92, 0.78), "halo": 0.8, "moon": 0.0, "stars": 0.0, "cloud": 0.5, "lit": Color(1.0, 0.98, 0.95), "dark": Color(0.55, 0.58, 0.65),
		"light": Color(1.0, 0.92, 0.8), "le": 2.5, "amb": 1.35, "exp": 1.12, "fog": Color(0.72, 0.74, 0.78), "fd": 0.0011, "fs": 0.1, "vd": 0.0035, "va": Color(0.92, 0.92, 0.94), "sat": 1.06 },
}

func _set_sky(mode: String) -> void:
	var env := world_env.environment
	var k: Dictionary = SKIES.get(mode, SKIES.station)
	sky_mode = mode
	for n in ["top", "mid", "horizon", "ground", "energy", "gi", "halo", "moon", "stars", "cloud"]:
		sky_mat.set_shader_parameter(n, k[n])
	sky_mat.set_shader_parameter("berge", 0.0 if mode in ["meer", "meerabend", "gasse", "station"] else (0.45 if mode == "moor" else 1.0))
	sky_mat.set_shader_parameter("disc_dir", k.dir)
	sky_mat.set_shader_parameter("disc_col", k.disc)
	sky_mat.set_shader_parameter("cloud_lit", k.lit)
	sky_mat.set_shader_parameter("cloud_dark", k.dark)
	env.ambient_light_energy = k.amb
	env.tonemap_exposure = k.exp
	env.fog_light_color = k.fog
	env.fog_density = k.fd
	env.fog_sky_affect = k.fs
	env.volumetric_fog_density = k.vd
	env.volumetric_fog_albedo = k.va
	env.adjustment_saturation = k.sat
	sun.light_color = k.light
	sun.light_energy = k.le
	sun.shadow_opacity = 1.0
	sun.light_volumetric_fog_energy = 1.4
	Castle.shaft_tint(Color(0.62, 0.74, 1.0) * 0.5 if mode == "night" else Color(1.0, 0.85, 0.65) * 0.8)
	sun.look_at_from_position(Vector3.ZERO, -(k.dir as Vector3).normalized(), Vector3.UP)
	if wetter:
		wetter.himmel()

# ---------------- Figuren ----------------
func spawn_actors() -> void:
	filch = Actor.new()
	filch.setup("filch", "res://models/filch.glb")
	add_child(filch)
	filch.landed.connect(_on_filch_landed)
	cat = Actor.new()
	cat.setup("cat", "res://models/cat.glb")
	add_child(cat)
	active = filch
	for a in [filch, cat]:
		a.process_mode = Node.PROCESS_MODE_PAUSABLE

func place_actor(a: Actor, p: Vector3, yaw = null) -> void:
	a.global_position = p
	a.velocity = Vector3.ZERO
	a.climb = {}
	a.last_safe = p
	a.air_peak = p.y
	if yaw != null:
		a.yaw = yaw
		a.model.rotation.y = yaw

func set_camera_behind(a: Actor) -> void:
	cam_yaw = a.yaw + PI

func camera_auf(p: Vector3, yaw: float) -> void:      # Kamera hinter eine Stelle setzen, ohne Schwenk dorthin
	cam_yaw = yaw + PI
	cam_pivot.global_position = p + Vector3.UP * 1.55

func switch_actor(to: Actor) -> void:
	if to == active:
		return
	active = to
	cat_heim = to == filch       # war sie auf eigene Faust unterwegs, läuft sie zurück (kein Sprung durch die Luft)
	cat_heim_t = 0.0
	cat_weg = []
	ui.set_char(to == cat)
	ui.toast("Mrs. Norris" if to == cat else "Argus Filch", 1.2)
	if to == cat:
		audio.play("meow", -4.0)

func make_npc(file: String, pos: Vector3, y: float, kind := "student") -> Npc:
	var n := Npc.new()
	n.setup("res://models/%s.glb" % file, kind, 2.05 if kind == "adult" else 1.9)
	lnode(n)
	n.global_position = pos
	n.face(y)
	if castle:
		n.ground = castle.ground_at
	elif village:
		n.ground = village.ground_at
	elif seebad:
		n.ground = seebad.ground_at
	elif gasse:
		n.ground = gasse.ground_at
	elif abfahrt:
		n.ground = abfahrt.ground_at
	elif zug:
		n.ground = zug.ground_at
	elif zeltplatz:
		n.ground = zeltplatz.ground_at
	_map_name(n, file)
	kommt.call_deferred(n)
	return n

# ---------------- Auftritt und Abgang: niemand taucht vor der Kamera aus dem Nichts auf ----------------
var _kam_alt := Vector3.ZERO     # Kamera im letzten Bild (ein Schnitt zählt nicht als „auftauchen“)
var _gehend: Array = []

func _im_bild(p: Vector3) -> bool:
	var c := get_viewport().get_camera_3d()
	if c == null or ui.fade_rect.color.a > 0.85 or not world_root_sichtbar():
		return false
	var q := p + Vector3(0, 1.3, 0)
	if c.global_position.distance_to(q) > 34.0 or not (c.is_position_in_frustum(q) or c.is_position_in_frustum(p)):
		return false
	var r := PhysicsRayQueryParameters3D.create(c.global_position, q, 1)
	return get_world_3d().direct_space_state.intersect_ray(r).is_empty()

func world_root_sichtbar() -> bool:
	return state == "play" and castle != null and level_root != null

func _tuer_nahe(p: Vector3) -> Node3D:
	if freeroam == null or freeroam.annex == null or chapter_ref == null:
		return null
	return freeroam.annex.tuer_bei(p, 13.0)

# Wird nach dem Anlegen einer Figur aufgerufen: steht sie mitten im Bild, kommt sie stattdessen durch die nächste Tür oder von außerhalb herein
func kommt(n: Npc) -> void:
	if not is_instance_valid(n) or n.is_queued_for_deletion() or n.manual or n.geist or not n.visible or n.rig == null or n.rig.sit or in_cine or not n.is_inside_tree():
		return
	for a in _gehend.duplicate():            # dieselbe Person geht gerade noch hinaus: sie bleibt einfach da
		if not is_instance_valid(a):
			_gehend.erase(a)
		elif a.scene_file == n.scene_file and a.scene_file.contains("g_"):
			a.queue_free()
			return
	var c := get_viewport().get_camera_3d()
	var ziel := n.global_position
	if c == null or c.global_position.distance_to(_kam_alt) > 1.5 or not _im_bild(ziel):
		return
	var yaw := n.yaw
	var rest: Array = n.path.duplicate()
	var v: float = maxf(n.move_speed, 1.7)
	var tuer := _tuer_nahe(ziel)
	if tuer != null and absf(tuer.global_position.y - ziel.y) < 0.5:
		n.path.clear()
		freeroam.annex.tuer_raus(tuer, n, [ziel] + rest, v, float(tuer.get_meta("w")))
	else:
		var start := Vector3.INF
		var sp := get_world_3d().direct_space_state
		for i in 14:
			var w := cam_yaw + PI + (i / 2 + 0.5) * 0.36 * (1.0 if i % 2 else -1.0)
			var p := ziel + Vector3(-sin(w), 0, -cos(w)) * (6.5 + (i % 3) * 2.0)
			p.y = ground_at(p.x, p.z, ziel.y + 0.4)
			if absf(p.y - ziel.y) < 0.6 and not _im_bild(p) and Wege.gerade(sp, ziel, p):
				start = p
				break
		if start == Vector3.INF:
			return
		n.global_position = start
		n.go([ziel] + rest, v)
	for i in 400:
		if not is_instance_valid(n) or n.global_position.distance_to(ziel) < 0.3:
			break
		await get_tree().process_frame
	if is_instance_valid(n) and rest.is_empty() and n.arrived():
		n.face(yaw)

# Statt queue_free(): Figuren im Bild gehen zur nächsten Tür hinaus (oder aus dem Bild), alles andere verschwindet sofort
func geht(n, v := 1.9) -> void:
	if not is_instance_valid(n) or (n as Node).is_queued_for_deletion() or _gehend.has(n):
		return
	if not (n is Npc) or not n.visible or n.manual or n.geist or in_cine or not _im_bild(n.global_position):
		n.queue_free()
		return
	n.look_target = null
	_gehend = _gehend.filter(func(a): return is_instance_valid(a))
	_gehend.append(n)
	var tuer := _tuer_nahe(n.global_position)
	if tuer != null:
		freeroam.annex.tuer_rein(tuer, n, v, float(tuer.get_meta("w")))
	else:
		var c := get_viewport().get_camera_3d()
		var weg: Vector3 = n.global_position - c.global_position
		weg.y = 0.0
		n.go([n.global_position + weg.normalized().rotated(Vector3.UP, 0.5) * 16.0], v)
	var t0 := 0.0
	while is_instance_valid(n) and t0 < 11.0 and (t0 < 0.5 or _im_bild(n.global_position)) and not (tuer == null and n.arrived()):
		await get_tree().process_frame
		t0 += get_process_delta_time()
	if is_instance_valid(n):
		n.queue_free()

# Namen für die Karte: Story-Figuren deutlich, alle anderen klein mit erfundenen Namen
const MAP_NAMES := { "fred": "Fred Weasley", "george": "George Weasley", "percy": "Percy Weasley", "bomber": "Schüler mit Stinkbombe", "g_lucius_malfoy": "Lucius Malfoy" }
const STUDENT_NAMES := ["Edwin Haverbrook", "Lotte Pfefferkorn", "Rufus Ashdown", "Greta Moosbach", "Silas Thornwick", "Ida Fennimore",
	"Konrad Wexley", "Hanna Brimsby", "Otto Quellwasser", "Tilda Rookwell", "Bertram Hollow", "Nell Ainsworth", "Jasper Kettleby", "Wilma Sturmhut"]
var _name_i := 0
var _gallery_names := {}
func _map_name(n: Npc, file: String) -> void:
	if MAP_NAMES.has(file):
		n.set_map(MAP_NAMES[file], true)
		return
	if file.begins_with("g_"):
		if _gallery_names.is_empty():
			for c in JSON.parse_string(FileAccess.get_file_as_string("res://data/gallery.json")):
				_gallery_names[c.file] = c.name
		n.set_map(_gallery_names.get(file, "?"), false)
		return
	n.set_map("Mrs. Pennywhistle" if file == "mum" else STUDENT_NAMES[_name_i % STUDENT_NAMES.size()], false)
	_name_i += 1

# Sprechblase über beliebigem Objekt
# Sprechblasen verschiedener Figuren weichen einander nach oben aus (die nächste bleibt, wo sie ist)
func _blasen_ordnen(dt: float) -> void:
	var alle := get_tree().get_nodes_in_group("sprechblase")
	if alle.size() < 2:
		return
	var c := get_viewport().get_camera_3d()
	if c == null:
		return
	var pxm := get_viewport().get_visible_rect().size.y / (2.0 * tan(deg_to_rad(c.fov) / 2.0))
	var l: Array = []
	for b in alle:
		if b is Label3D and not b.is_queued_for_deletion() and b.is_visible_in_tree() and not c.is_position_behind(b.global_position):
			l.append([c.global_position.distance_to(b.global_position), b])
	l.sort_custom(func(x, y): return x[0] < y[0])
	var belegt: Array = []
	for e in l:
		var b: Label3D = e[1]
		var k: float = pxm / maxf(0.5, e[0])
		var g3: Vector3 = b.get_aabb().size * k
		var m := c.unproject_position(b.global_position)
		var hoch := 0.0
		for r: Rect2 in belegt:
			var hier := Rect2(m.x - g3.x / 2.0, m.y - hoch - g3.y / 2.0, g3.x, g3.y)
			if hier.intersects(r):
				hoch = m.y + g3.y / 2.0 - r.position.y + 4.0
		belegt.append(Rect2(m.x - g3.x / 2.0, m.y - hoch - g3.y / 2.0, g3.x, g3.y))
		belegt.sort_custom(func(x, y): return x.position.y > y.position.y)
		b.offset.y = lerpf(b.offset.y, hoch / k / b.pixel_size, minf(1.0, dt * 12.0))

func bubble(over: Node3D, text: String, sec := 2.6, h := 2.3) -> void:
	if not is_instance_valid(over):
		return
	if over == filch:
		Bilanz.gebruellt(self, text)
	var b := Label3D.new()
	b.text = text
	b.font = load("res://fonts/Caladea-Bold.ttf")
	b.font_size = 40
	b.pixel_size = 0.0045
	b.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	b.no_depth_test = true
	b.outline_size = 10
	b.outline_modulate = Color(0.1, 0.07, 0.05)
	b.modulate = Color(1, 0.97, 0.88)
	b.width = 600
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.position.y = h
	if over.has_meta("blase") and is_instance_valid(over.get_meta("blase")):      # nie zwei Sätze derselben Figur übereinander
		over.get_meta("blase").queue_free()
	over.set_meta("blase", b)
	b.add_to_group("sprechblase")
	b.layers = 1 << Spiegel.NUR_ECHT
	over.add_child(b)
	if over != cat:
		audio.speak_at(over, text)
	# Timer hängt an der Blase selbst: wird sie mit dem Level gelöscht, verschwindet er mit
	var tm := Timer.new()
	tm.one_shot = true
	tm.wait_time = sec
	tm.autostart = true
	tm.process_mode = Node.PROCESS_MODE_PAUSABLE
	tm.timeout.connect(b.queue_free)
	b.add_child(tm)

# Spricht jemand direkt vor der Kamera, füllt der Satz sonst den halben Schirm
func _blasen_groesse() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	for b: Label3D in get_tree().get_nodes_in_group("sprechblase"):
		if b.visible:
			var d := b.global_position.distance_to(cam.global_position)
			var k := clampf(d / 4.7, 0.05, 1.0)
			b.scale = Vector3.ONE * k
			# mehrzeilige Sätze wachsen nach oben und unten: nie über den oberen Bildrand hinaus
			if cam.is_position_behind(b.global_position):
				continue
			var hoch := b.get_aabb().size.y * k * 0.5
			var schirm := get_viewport().get_visible_rect().size.y
			var oben := cam.unproject_position(b.global_position + cam.global_basis.y * hoch).y
			var fehlt := schirm * (0.15 if in_cine else 0.035) - oben
			var wp := 2.0 * d * tan(deg_to_rad(cam.fov * 0.5)) / schirm
			b.offset.y = -maxf(0.0, fehlt) * wp / (b.pixel_size * k)

func screen_pos(v: Vector3):
	var cam := get_viewport().get_camera_3d()
	if cam == null or cam.is_position_behind(v):
		return null
	return cam.unproject_position(v)

# ---------------- Kamera ----------------
func setup_camera() -> void:
	cam_pivot = Node3D.new()
	add_child(cam_pivot)
	spring = SpringArm3D.new()
	spring.spring_length = cam_dist
	spring.collision_mask = 4
	spring.margin = 0.25
	var sh := SphereShape3D.new()
	sh.radius = 0.2
	spring.shape = sh
	cam_pivot.add_child(spring)
	camera = Camera3D.new()
	camera.fov = 62.0
	camera.near = 0.05
	camera.far = 1500.0
	spring.add_child(camera)
	title_cam = Camera3D.new()
	title_cam.fov = 55.0
	title_cam.far = 1500.0
	add_child(title_cam)

var _cam_nah := false
var _cam_wer = null
func _figur_ebene(wer: Node, weg: bool) -> void:
	for mi: MeshInstance3D in wer.find_children("*", "MeshInstance3D", true, false):
		if weg and mi.layers != 1 << 18:
			mi.set_meta("ebene", mi.layers)
			mi.layers = 1 << 18
		elif not weg and mi.has_meta("ebene"):
			mi.layers = mi.get_meta("ebene")
			mi.remove_meta("ebene")

func update_camera(dt: float) -> void:
	var h := 1.55 if active == filch else 0.6
	if active == filch and filch.sneaking:
		h = 1.25
	var tgt := active.global_position + Vector3.UP * h
	if not active.gang.is_empty():
		tgt.y = active.gang_y + h
	var koop_extra := 0.0
	if koop and koop.on() and not in_cine:
		# Koop: Kamera zwischen Filch und Katze, weiter weg je größer der Abstand
		var cd: float = cat.global_position.distance_to(filch.global_position)
		if cd < 20.0 and absf(cat.global_position.y - filch.global_position.y) < 4.0:
			tgt = tgt.lerp(cat.global_position + Vector3.UP * 0.6, 0.4)
			koop_extra = clampf(cd * 0.45, 0.0, 6.0)
	cam_pivot.global_position = cam_pivot.global_position.lerp(tgt, minf(1.0, dt * 10.0))
	if cam_pivot.global_position.distance_to(tgt) > 6.0:
		cam_pivot.global_position = tgt
	var sk := Vector3.ZERO
	if cam_shake > 0.0:
		cam_shake -= dt
		sk = Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * 0.04 * cam_shake / 0.4
	cam_pivot.rotation = Vector3(cam_pitch, cam_yaw, cam_roll) + sk
	var want := (cam_dist if active == filch else cam_dist * (0.68 if chapter != SPUK else 1.05)) + koop_extra
	spring.spring_length = lerpf(spring.spring_length, want, minf(1.0, dt * 6.0))
	# Wand im Rücken: steht die Kamera fast in der Figur, wird diese ausgeblendet (Ebene 19 zeichnet keine Kamera)
	var nah := spring.get_hit_length() < (0.95 if active == filch else 0.5) and not in_cine
	if nah != _cam_nah or _cam_wer != active:
		if _cam_wer != null and is_instance_valid(_cam_wer):
			_figur_ebene(_cam_wer, false)
		_figur_ebene(active, nah)
		_cam_nah = nah
		_cam_wer = active

# ---------------- Spielschleife ----------------
var dev_run = null   # festhalten, sonst wird der DevRun-Koroutine das Objekt unterm Hintern weggeräumt
func _process(dt: float) -> void:
	if get_tree().paused:
		return
	dt = minf(dt, 0.05)
	var kk := get_viewport().get_camera_3d()
	if kk:
		_kam_alt = kk.global_position
	if state == "title":
		var a := Time.get_ticks_msec() * 0.00005
		title_cam.global_position = Vector3(sin(a) * 16, 6 + sin(a * 4.0), cos(a) * 16)
		title_cam.look_at(Vector3(0, 3, 0))
		return
	t += dt
	_vitals(dt)
	Bilanz.tick(self, dt)
	_blasen_groesse()
	if map_view.is_open and not map_view.scripted and (ui.dialog_active or control_lock):
		map_view.close()
	var can_move := not control_lock and not ui.dialog_active and not map_view.is_open and not journal.is_open
	var move := Vector2.ZERO
	if can_move:
		move = Input.get_vector("move_l", "move_r", "move_b", "move_f")
	var fwd := Vector3(-sin(cam_yaw), 0, -cos(cam_yaw))
	var right := Vector3(cos(cam_yaw), 0, -sin(cam_yaw))
	var dir := fwd * move.y + right * move.x
	if dev_drive or in_cine:
		update_camera(dt)
		update_markers()
		_lantern(dt)
		if (dev_cat_follow or in_cine) and active == filch and not cat_pinned:
			cat_follow(dt)
		return
	active.input_dir = dir
	filch.tempo_plus = tempo_bonus()
	filch.schleich_plus = 1.35 if str(day_done.get("leih", "")) == "leise" else 1.0
	var running := can_move and Input.is_action_pressed("run") and dir.length() > 0.1
	if running and not ducken_vorrang:
		sneak_on = false
	# Puste: wer leer ist, muss sich erst etwas erholen
	if stamina <= 0.02:
		exhausted = true
	if exhausted and stamina > 0.3:
		exhausted = false
	if active == filch and running and not exhausted:
		stamina = maxf(0.0, stamina - dt * 0.012 * stamina_mul * schwer(0.6, 1.3) * (0.6 if perks.has("tee") else 1.0) * (0.55 if str(day_done.get("leih", "")) == "puste" else 1.0) * (freeroam.kk.drain_mul() if freeroam != null and freeroam.kk != null else 1.0))   # ~80 s Dauersprint
	else:
		if active == filch:
			running = false
		# im Stehen erholt sich Filch deutlich schneller als beim Gehen
		var standing := dir.length() < 0.1 or active != filch
		stamina = minf(1.0, stamina + dt * (0.2 if standing else 0.08))
	ui.set_stamina(stamina)
	# rote Augen: kleiner Hinweis auf Erschöpfung oder wenig Leben
	var es := maxf(1.0 if exhausted else smoothstep(0.55, 0.08, stamina), smoothstep(60.0, 20.0, hp))
	eye_strain = move_toward(eye_strain, es, dt * 0.8)
	if CharMats.eye_mat:
		CharMats.eye_mat.set_shader_parameter("strain", eye_strain)
	active.want_run = running
	filch.sneaking = sneak_on and can_move and active == filch
	if solo:
		cat.sneaking = sneak_on and can_move and chapter == KATZE
	var other := cat if active == filch else filch
	if not solo and not cat_frei:                 # sonst führt das Bonuskapitel den anderen
		other.want_run = false
		other.sneaking = false
	if other == cat and not cat_pinned:
		if koop.on():
			koop.drive(dt, can_move)
		else:
			koop.hide()
			cat_follow(dt)
	else:
		koop.hide()
		if not solo and not cat_frei:
			other.input_dir = Vector3.ZERO
	# Schritte
	if active.speed > 0.3 and active.is_on_floor():
		step_acc += dt * active.speed * (1.4 if active == cat else 0.8)
		if step_acc > 1.0:
			step_acc = 0.0
			if not filch.sneaking:
				audio.step(active == cat)
	update_camera(dt)
	_blasen_ordnen(dt)
	update_interact(dt)
	update_markers()
	update_pickups(dt)
	# drinnen / draußen
	var ins := castle != null and ((filch.global_position.z < -21.5 and not solo) or active.global_position.z < -21.5 or active.global_position.y < -10.0 or (filch.global_position.y < -10.0 and not solo))
	if ins != inside:
		inside = ins
		audio.set_outdoors(not ins and castle != null)
	_lantern(dt)
	_brunnen(dt)

# Hofbrunnen: Filch watet (langsam, es spritzt), Mrs. Norris springt sofort wieder heraus
var _nass := false
var _nass_t := 0.0
var _katze_trocken := Vector3.ZERO
func _brunnen(dt: float) -> void:
	if castle == null:
		return
	var drin: bool = castle.im_brunnen(filch.global_position)
	if drin != _nass:
		_nass = drin
		filch.wasser_mul = 0.5 if drin else 1.0
		castle.spritzer(filch.global_position, 1.0 if drin else 0.5)
		audio.play("splat", -6.0, 1.5 if drin else 1.8)
		if drin:
			bubble(filch, ["Na wunderbar. Nasse Socken.", "Und wer wischt das wieder auf? ICH.", "Kalt. KALT!", "Da liegen Sickel drin … nein. Ein Knopf."].pick_random(), 2.4)
	if drin and filch.speed > 0.4:
		_nass_t -= dt
		if _nass_t <= 0.0:
			_nass_t = 0.45
			castle.spritzer(filch.global_position, 0.35)
			audio.play("splat", -16.0, 1.9)
	if chapter != SPUK and castle.im_brunnen(cat.global_position):
		castle.spritzer(cat.global_position, 0.6)
		audio.play("splat", -8.0, 2.0)
		audio.play("meow", -4.0, 1.25)
		bubble(cat, "FAUCH!", 1.4, 0.9)
		erfolge.gib("bad")
		var ziel := _katze_trocken
		var v := Vector2((ziel.x - Castle.BRUNNEN.x) / 2.6, (ziel.z - Castle.BRUNNEN.z) / 1.9)
		if v.length() < 1.45:          # stand auf dem Beckenrand: nach außen aufs Pflaster, sonst rutscht sie endlos wieder hinein
			v = (Vector2(minf(v.x, -0.12), v.y).normalized()) * 1.5
			ziel = Vector3(Castle.BRUNNEN.x + v.x * 2.6, 0.0, Castle.BRUNNEN.z + v.y * 1.9)
		place_actor(cat, ziel + Vector3.UP * 0.05)
		cat.velocity = Vector3.UP * 3.0
	elif cat.is_on_floor():
		_katze_trocken = cat.global_position

# Führungslicht nur für Filch und Mrs. Norris (Ebene 2), damit Stoff und Gesicht auch im Dunkeln lesbar bleiben
var fill_l: OmniLight3D
var rim_l: OmniLight3D
func _figure_light() -> void:
	if fill_l == null:
		for k in 2:
			var l := OmniLight3D.new()
			l.light_cull_mask = 2
			l.shadow_caster_mask = 2
			l.light_volumetric_fog_energy = 0.0
			l.light_indirect_energy = 0.0
			l.omni_range = 6.0
			l.light_size = 0.05
			l.light_specular = 0.25 if k == 0 else 0.6
			add_child(l)
			if k == 0: fill_l = l
			else: rim_l = l
	var c := get_viewport().get_camera_3d()
	if c == null or active == null or not active.is_inside_tree():
		return
	var p := active.global_position + Vector3.UP * (1.2 if active == filch else 0.3)
	var back := c.global_position - p
	back.y = 0.0
	back = back.normalized() if back.length() > 0.05 else Vector3.BACK
	var side := back.cross(Vector3.UP)
	fill_l.global_position = p + back * 1.2 - side * 2.0 + Vector3.UP * 1.7
	rim_l.global_position = p - back * 1.6 + side * 1.3 + Vector3.UP * 1.2
	var dark := inside or dark_level
	fill_l.light_color = Color(1.0, 0.84, 0.68)
	fill_l.light_energy = 1.0 if dark else 0.4
	rim_l.light_color = Color(1.0, 0.78, 0.55) if inside else Color(0.62, 0.75, 1.0)
	rim_l.light_energy = 1.1 if dark else 0.5

func _lantern(dt: float) -> void:
	_figure_light()
	if filch.lantern_light:
		var want := 0.0
		if filch.lantern_mode == 0:
			want = 1.4 if (inside or dark_level) else 0.35
		filch.lantern_light.light_energy = lerpf(filch.lantern_light.light_energy, want, minf(1.0, dt * 3.0))
		filch.lantern_light.omni_range = 11.0 if perks.has("spiegel") else 7.0

var cat_hopping := false

# Hogsmeade: Mrs. Norris nimmt die Trittsteine, statt durchs Wasser zu laufen
func _cat_stream(dt: float) -> bool:
	if village == null:
		return false
	if cat_hopping:
		return true
	var s: Rect2 = Village.STREAM
	var fp := Vector2(filch.global_position.x, filch.global_position.z)
	var cp := Vector2(cat.global_position.x, cat.global_position.z)
	if s.has_point(cp):
		return false
	if s.has_point(fp):
		cat.input_dir = Vector3.ZERO   # am Ufer warten, bis Filch drüben ist
		return true
	var top := s.position.y
	var bot := s.end.y
	var across := (fp.y < top and cp.y > bot) or (fp.y > bot and cp.y < top)
	if not across:
		return false
	var pts: Array = [Vector3(13.3, 0, bot + 0.8)]
	for st: Vector2 in Village.STONES:
		pts.append(Vector3(st.x, Village.STONE_TOP, st.y))
	pts.append(Vector3(13.2, 0, top - 0.8))
	if cp.y < top:
		pts.reverse()
	var start: Vector3 = pts[0]
	var d := start - cat.global_position
	d.y = 0
	if d.length() < 0.6:
		_cat_cross(pts.slice(1))
	else:
		cat.input_dir = d.normalized() * clampf(d.length() / 1.5, 0.4, 1.0)
		cat.want_run = d.length() > 4.0
	cat_stuck = 0.0
	return true

func _cat_cross(pts: Array) -> void:
	cat_hopping = true
	cat.input_dir = Vector3.ZERO
	cat.set_physics_process(false)
	for p: Vector3 in pts:
		var a := cat.global_position
		cat.yaw = atan2(p.x - a.x, p.z - a.z)
		cat.model.rotation.y = cat.yaw
		if cat.cat_anim:
			cat.cat_anim.air = true
		var hopf := func(k: float): cat.global_position = a.lerp(p, k) + Vector3.UP * sin(k * PI) * 0.45
		var tw := create_tween()
		tw.tween_method(hopf, 0.0, 1.0, 0.34)
		await tw.finished
		if cat.cat_anim:
			cat.cat_anim.air = false
		await get_tree().create_timer(0.15).timeout
	cat.velocity = Vector3.ZERO
	cat.set_physics_process(true)
	cat_hopping = false

# Rückweg der Katze nach dem Wechsel mit Q
var cat_heim := false
var cat_unten := false
var cat_heim_t := 0.0
var cat_weg: Array = []
var _cat_plan_t := 0.0
func _cat_heimweg(dt: float) -> bool:
	if not cat_heim:
		return false
	cat_heim_t += dt
	_cat_plan_t -= dt
	var c := cat.global_position
	var f := filch.global_position
	var weit := Vector2(c.x - f.x, c.z - f.z).length()
	if (weit < 2.2 and absf(c.y - f.y) < 1.2) or cat_heim_t > 25.0:
		cat_heim = false
		return false
	var sp := get_world_3d().direct_space_state
	if cat_weg.is_empty() or _cat_plan_t <= 0.0 or f.distance_to(cat_weg[-1]) > 2.5:
		_cat_plan_t = 2.0
		cat_weg = [f] if Wege.gerade(sp, c, f, 0.14) else Wege.weg(sp, c, f, 0.14)
		if cat_weg.is_empty():
			# kein Fußweg (anderes Stockwerk, Lücke): außer Sicht nachkommen
			if screen_pos(c) == null or c.distance_to(camera.global_position) > 14.0 or cat_heim_t > 4.0:
				cat_heim = false
				return false
			cat_weg = [f]
	while cat_weg.size() > 1 and Vector2(cat_weg[0].x - c.x, cat_weg[0].z - c.z).length() < 0.4:
		cat_weg.pop_front()
	var d: Vector3 = cat_weg[0] - c
	d.y = 0.0
	cat.input_dir = d.normalized()
	cat.want_run = weit > 3.5
	if cat.speed < 0.4 and cat_heim_t > 0.5:
		cat_stuck += dt
		if cat_stuck > 0.4 and cat.is_on_floor():
			cat.jump()
			cat_stuck = 0.0
	return true

func cat_follow(dt: float) -> void:
	if _cat_stream(dt):
		return
	if _cat_heimweg(dt):
		return
	var tgt := filch.global_position - filch.forward() * 1.1 + Vector3(sin(filch.yaw + 1.6), 0, cos(filch.yaw + 1.6)) * 0.7
	var d := tgt - cat.global_position
	d.y = 0
	var dist := d.length()
	if dist > 0.5:
		cat.input_dir = d.normalized() * clampf(dist / 1.5, 0.3, 1.0)
		cat.want_run = dist > 4.0
		if dist > 1.4 and cat_last_dist - dist < dt * 0.3:
			cat_stuck += dt
			if cat_stuck > 0.4 and cat.is_on_floor():
				cat.jump()
		else:
			cat_stuck = 0.0
	else:
		cat.input_dir = Vector3.ZERO
		cat_stuck = 0.0
	cat_last_dist = dist
	if cat_unten:            # Filch fliegt: Mrs. Norris bleibt am Boden
		return
	if dist > 18.0 or cat_stuck > 1.6 or (absf(cat.global_position.y - filch.global_position.y) > 3.0 and dist > 4.0):
		place_actor(cat, filch.global_position - filch.forward() * 0.8 + Vector3.UP * 0.1)
		cat_stuck = 0.0

# ---------------- Aufgaben-Werkzeuge ----------------
var nebenszene := false      # Erinnerung o. Ä. läuft: die Geschichte wartet so lange
func wait_until(cond: Callable) -> void:
	while nebenszene or not cond.call():
		await get_tree().process_frame

func wait(sec: float) -> void:
	var end := t + sec
	while t < end or nebenszene:
		await get_tree().process_frame

func say(lines: Array) -> void:
	while nebenszene or ui.spricht:
		await get_tree().process_frame
	control_lock = true
	await ui.say(lines)
	control_lock = in_cine
	last_say = t

func skip_task() -> bool:
	if state != "play" or ui.dialog_active or control_lock:
		return false
	if chapter == SPUK:
		ui.toast("Peeves überspringt nichts. Peeves überSPINNT.", 2.0)
		return false
	if chapter == KATZE:
		ui.toast("Eine Katze überspringt nichts. Sie springt.", 2.0)
		return false
	if chapter == URLAUB:
		ui.toast("Einen Urlaub überspringt man nicht. Man hält ihn aus.", 2.0)
		return false
	if chapter == EINKAUF:
		ui.toast("Überspringen? Die Schlange bei Gringotts überspringt auch keiner.", 2.0)
		return false
	if chapter == ZELT:
		ui.toast("Überspringen? Das versuchen die Leute an der Kloschlange auch.", 2.0)
		return false
	if chapter == NACHFOLGER:
		ui.toast("Überspringen? Er ist in RENTE. Er hat Zeit.", 2.0)
		return false
	if chapter == STREIK:
		ui.toast("Überspringen? Ein Streikbrecher in den eigenen Reihen!", 2.0)
		return false
	if chapter == VERTRETUNG:
		ui.toast("Schwänzen? In MEINEM Unterricht?!", 2.0)
		return false
	if chapter == RADIO:
		ui.toast("Überspringen? Wir sind AUF SENDUNG!", 2.0)
		return false
	if chapter == AUSFLUG:
		ui.toast("Überspringen? Wir haben EINTRITT bezahlt! 8,50 Pfund!", 2.0)
		return false
	if chapter == NEUER:
		ui.toast("Überspringen? Die Schule? SCHWÄNZEN?! Das gibt NACHSITZEN!", 2.0)
		return false
	if chapter == BUEHNE:
		ui.toast("Überspringen? Die Vorstellung läuft! PSST!", 2.0)
		return false
	if chapter == PUTZ:
		ui.toast("Überspringen? Dreck überspringt man nicht. Dreck macht man WEG.", 2.0)
		return false
	if chapter == ALLEIN:
		ui.toast("Überspringen? Die zwei da draußen überspringen gerade die Mauer.", 2.0)
		return false
	if chapter == KISTEN:
		ui.toast("Überspringen kann man hier nur die Kuppen. Mit Anlauf.", 2.0)
		return false
	if chapter == ZUGFAHRT:
		ui.toast("Überspringen? Dieser Zug hält NICHT an allen Stationen. Sie schon.", 2.0)
		return false
	if chapter == PROZESS:
		ui.toast("Einspruch! Hier wird NICHTS übersprungen.", 2.0)
		return false
	if chapter == SILVESTER:
		ui.toast("Das Jahrtausend überspringen? Der Käfer hätte nichts dagegen.", 2.0)
		return false
	if chapter == ERSTTAG:
		ui.toast("Überspringen? Am ERSTEN Tag?! Pringle guckt schon.", 2.0)
		return false
	if chapter == SCHICHT:
		ui.toast("Überspringen? Das ist eine SCHICHT. Da wird nichts übersprungen.", 2.0)
		return false
	if skip_fn.is_valid():
		var f := skip_fn
		skip_fn = Callable()
		erfolge.uebersprungen = true
		Zeugnis.plus(self, "skip")
		f.call()
		ui.toast("Aufgabe übersprungen", 1.2)
		return true
	if frei():          # freies Spiel: hier ist nichts Pflicht (sonst liefen alle Aktionen im ganzen Schloss auf einmal los)
		ui.toast("Freizeit überspringen? Filch hatte seit 1973 keine.", 2.0)
		return false
	var n := 0
	for k in 40:
		var it = null
		for i in interactables:
			if not i.extra and (not i.cond.is_valid() or i.cond.call()):
				it = i
				break
		if it == null:
			break
		remove_interact(it)
		if it.on_progress.is_valid():
			it.on_progress.call(1.0)
		it.on_done.call()
		n += 1
	if n > 0:
		erfolge.uebersprungen = true
		Zeugnis.plus(self, "skip")
		ui.toast("Aufgabe übersprungen", 1.2)
	return n > 0

func add_ansehen(v: float, why := "") -> void:
	if v < 0.0 and chapter >= 3:
		v *= 1.5                      # Ansehen fällt schneller, als es steigt
	elif v > 0.0 and ansehen > 60.0 and why != "Sieben Jahre":
		v *= lerpf(1.0, 0.35, clampf((ansehen - 60.0) / 40.0, 0.0, 1.0))      # ganz oben wird die Luft dünn
	ansehen = clampf(ansehen + v, 0.0, 100.0)
	ui.set_ansehen(ansehen)
	erfolge.grund(why)
	if ansehen >= 100.0 and why != "Sieben Jahre":
		erfolge.gib("monat")
	elif ansehen <= 0.0:
		erfolge.gib("keller")
	if why == "silent":
		return
	ui.toast("%s%d Ansehen%s" % ["+" if v > 0 else "", maxi(1, roundi(v)) if v > 0.0 else mini(-1, roundi(v)), ("\n[font_size=18]" + why + "[/font_size]") if why != "" else ""], 1.8)

func add_sickel(n: int, why := "") -> void:
	sickel = maxi(0, sickel + n)
	if n > 0:
		Bilanz.plus(self, "sickel", n)
	ui.set_money(sickel)
	erfolge.grund(why)
	if sickel >= 100:
		erfolge.gib("reich")
	if n != 0:
		ui.toast("%s%d Sickel%s" % ["+" if n > 0 else "", n, ("\n[font_size=18]" + why + "[/font_size]") if why != "" else ""], 1.8)

func add_item(id: String, n := 1) -> void:
	items[id] = int(items.get(id, 0)) + n
	if int(items[id]) <= 0:
		items.erase(id)

func add_conf(n: int, art := "") -> void:
	for i in n:
		var a: String = art if art != "" else Funde.ZUFALL.pick_random()
		arten[a] = int(arten.get(a, 0)) + 1
		arten_dabei[a] = int(arten_dabei.get(a, 0)) + 1
	conf += n
	conf_carried += n
	erfolge.zaehl("sammler", n)
	Zeugnis.plus(self, "conf", n)
	ui.set_conf(conf_carried, conf - conf_carried)

# ---------------- Leben ----------------
func _vitals(dt: float) -> void:
	if state != "play":
		return
	# Leben erholt sich langsam, wenn eine Weile nichts passiert ist
	if hp < 100.0 and not downed and t - hp_hurt_t > 6.0:
		hp = minf(100.0, hp + dt * 3.0)
		ui.set_hp(hp)
	# im eigenen Büro wird Konfisziertes automatisch eingelagert
	if conf_carried > 0 and not downed and level_root:
		var an = level_root.get_node_or_null("Annex")
		if an != null and an.zone == "buero":
			ui.toast("%d konfiszierte Sache%s ins Regal gestellt. Hier ist sie sicher." % [conf_carried, "" if conf_carried == 1 else "n"], 2.4)
			conf_carried = 0
			arten_dabei = {}
			ui.set_conf(conf_carried, conf)
			an.fill_shelf(conf)

func hurt(amount: float, why := "") -> void:
	if downed or state != "play" or amount <= 0.0:
		return
	amount *= schwer(0.5, 1.4)
	hp = maxf(0.0, hp - amount)
	if pad:
		pad.ruettel(clampf(amount / 14.0, 0.25, 1.0), 0.18 + minf(0.3, amount * 0.015))
	hp_hurt_t = t
	ui.set_hp(hp)
	cam_shake = maxf(cam_shake, clampf(amount / 40.0, 0.15, 0.6))
	audio.play("splat", -6.0, 0.7)
	if why != "":
		ui.toast(why, 1.6)
	if hp <= 0.0:
		knocked_out()

# ---- Werkstatt-Vorteile ----
func work_mul(it: Dictionary) -> float:
	var l := str(it.label).to_lower()
	if perks.has("schleim") and "wisch" in l:
		return 1.6
	if perks.has("guertel") and it.anim == "tinker":
		return 2.0
	return 1.0

# Schwierigkeit aus den Einstellungen: [gemütlich, normal, streng]; „normal“ ist immer 1
func schwer(leicht: float, streng: float) -> float:
	var s: int = int(settings.v.schwer) if settings else 1
	return leicht if s == 0 else (streng if s == 2 else 1.0)

# wie schnell Filch entdeckt wird
func entdeckt_mul() -> float:
	return schwer(0.6, 1.3)

# Entdeckungs-Tempo beim Schleichen (Filzsohlen)
func sneak_mul() -> float:
	return entdeckt_mul() * (0.65 if perks.has("sohlen") and filch.sneaking else 1.0)

func stored_conf() -> int:
	return conf - conf_carried

func art_da(art: String) -> int:
	return int(arten.get(art, 0))

# bestimmte Sachen hergeben (erst aus dem Regal, dann aus der Tasche)
func nimm_art(art: String, n: int) -> void:
	n = mini(n, art_da(art))
	arten[art] = art_da(art) - n
	if arten[art] <= 0:
		arten.erase(art)
	var rest := maxi(0, int(arten_dabei.get(art, 0)) - art_da(art))
	if rest > 0:
		arten_dabei[art] = int(arten_dabei[art]) - rest
		conf_carried -= rest
	conf -= n
	_conf_neu()

# irgendwas hergeben: immer das, wovon am meisten da ist
func spend_conf(n: int) -> void:
	for i in n:
		var best := ""
		for a in arten:
			if best == "" or int(arten[a]) > int(arten[best]):
				best = a
		if best == "":
			return
		nimm_art(best, 1)

# alte Spielstände kennen nur die Anzahl
func _arten_pruefen() -> void:
	var s := 0
	for a in arten.keys():
		arten[a] = int(arten[a])
		s += arten[a]
	var i := 0
	while s < conf:
		var a: String = Funde.ZUFALL[(i * 5 + 1) % Funde.ZUFALL.size()]
		arten[a] = int(arten.get(a, 0)) + 1
		s += 1
		i += 1
	conf = s
	arten_dabei = {}

func _conf_neu() -> void:
	ui.set_conf(conf_carried, conf - conf_carried)
	var an = level_root.get_node_or_null("Annex") if level_root else null
	if an:
		an.fill_shelf(conf - conf_carried)

func _on_filch_landed(drop: float) -> void:
	# Fallschaden erst ab gut 4 m, und mild: vom 3. Stock (15 m) knapp die Hälfte
	if ui.fade_rect.color.a > 0.6:
		return             # schwarzes Bild: Filch wird gerade versetzt oder das Level lädt noch
	if drop > 4.2:
		hurt((drop - 4.2) * (2.0 if perks.has("tee") else 4.0) * (0.75 if perks.has("zaeh") else 1.0), "Autsch! Filchs Knie knacken bedenklich.")
	if freeroam != null and drop > (5.4 if perks.has("tee") else 4.4) and not downed:
		ruf.start_hobble()

func knocked_out() -> void:
	# ohnmächtig: Filch wacht in seinem Büro auf – was er bei sich trug, ist weg
	downed = true
	erfolge.zaehl("steh")
	Zeugnis.plus(self, "ko")
	control_lock = true
	filch.frozen = true
	var tw := filch.model.create_tween()
	tw.tween_property(filch.model, "rotation:x", -PI / 2.0, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await wait(1.2)
	await ui.fade(1.0, 0.6)
	filch.model.rotation.x = 0.0
	var lost := conf_carried
	for a in arten_dabei:
		arten[a] = art_da(a) - int(arten_dabei[a])
		if arten[a] <= 0:
			arten.erase(a)
	arten_dabei = {}
	conf -= conf_carried
	conf_carried = 0
	ui.set_conf(conf_carried, conf)
	var an = level_root.get_node_or_null("Annex") if level_root else null
	var bed_msg := ""
	if ko_ort is Vector3:             # mitten in einer Aufgabe: aufrappeln, wo es losging
		place_actor(filch, ko_ort, filch.yaw)
		bed_msg = "Filch rappelt sich wieder auf."
	elif freeroam != null:
		# offene Welt: Filch wacht auf seinem Klappbett auf – Tag/Nacht ist vorbei, ein paar Sickel fehlen
		var lost_s := mini(10, int(ceil(sickel * 0.2)))
		sickel -= lost_s
		ui.set_money(sickel)
		place_actor(filch, FreeRoam.BETT_VOR, 0.0)
		place_actor(cat, Vector3(1.2, Annex.Y0, -62.0), PI)
		var was_night: bool = dark_level
		freeroam.set_daytime(was_night)
		ruf.heal()
		bed_msg = "Filch wacht auf seinem Klappbett auf. %s ist vorbei.%s" % ["Die Nacht" if was_night else "Der Tag", ("\n[font_size=18]Beim Arzt (Madam Pomfrey) gelassen: %d Sickel.[/font_size]" % lost_s) if lost_s > 0 else ""]
	elif an != null:
		place_actor(filch, Vector3(0.0, Annex.Y0, -61.5), PI)
		place_actor(cat, Vector3(0.8, Annex.Y0, -61.0), PI)
	else:
		place_actor(filch, filch.last_safe, filch.yaw)
	set_camera_behind(filch)
	update_camera(1.0)
	hp = 100.0
	ui.set_hp(hp)
	filch.frozen = false
	await get_tree().process_frame
	ui.fade(0.0, 0.8)
	control_lock = false
	downed = false
	if bed_msg != "":
		ui.toast(bed_msg + (("\n[font_size=18]%d konfiszierte Sachen sind weg.[/font_size]" % lost) if lost > 0 else ""), 4.0)
		if not dark_level:
			await ruf.on_new_day()
		return
	ui.toast("Filch kommt in seinem Büro wieder zu sich …" + ("\n[font_size=18]%d konfiszierte Sachen, die er bei sich trug, sind weg.[/font_size]" % lost if lost > 0 else ""), 4.0)

# ---------------- Interaktionen ----------------
# o: pos (Vector3|Callable), label (String|Callable), on_done, who ("filch"|"cat"|"any"), r, cond, hold, on_progress, extra, sound
func add_interact(o: Dictionary) -> Dictionary:
	var it := { "r": 1.6, "who": "filch", "hold": 0.0, "progress": 0.0, "cond": Callable(), "on_progress": Callable(), "extra": false, "sound": "", "anim": "", "immer": false }
	it.merge(o, true)
	interactables.append(it)
	return it

func remove_interact(it) -> void:
	interactables.erase(it)

func it_pos(it: Dictionary) -> Vector3:
	return it.pos.call() if it.pos is Callable else it.pos

func current_interact():
	if ui.dialog_active or control_lock or malt or turnier_an or state != "play" or map_view.is_open:
		return null
	var best = null
	var bd := 1e9
	for it in interactables:
		if it.who != "any" and ((it.who == "filch") != (active == filch)):
			continue
		if it.cond.is_valid() and not it.cond.call():
			continue
		var p := it_pos(it)
		var d := Vector2(p.x - active.global_position.x, p.z - active.global_position.z).length()
		if d < it.r and absf(p.y - active.global_position.y) < 2.0:
			if not it.extra:       # Aufgaben gehen vor Nebensachen (Karten, Müll, Ermahnen)
				d -= 0.9
			d += float(it.get("rang", 0.0))          # hinten anstellen (z. B. Köder hinlegen)
			if d < bd:
				bd = d
				best = it
	return best

func update_interact(dt: float) -> void:
	var it = current_interact()
	filch.mopping = dauerwischen
	if filch.rig:
		filch.rig.tinker = false
	if it == null:
		ui.set_prompt("")
		return
	var label: String = it.label.call() if it.label is Callable else it.label
	if it.hold > 0.0:
		if Input.is_action_pressed("interact"):
			it.progress = minf(it.hold, it.progress + dt * work_mul(it))
			if t - hold_snd > 0.45:
				hold_snd = t
				audio.play(it.sound if it.sound != "" else "mop", -4.0, randf_range(0.9, 1.1))
			filch.mopping = it.sound == "" and it.anim == ""
			if it.anim == "tinker" and filch.rig:
				filch.rig.tinker = true
			if it.on_progress.is_valid():
				it.on_progress.call(it.progress / it.hold)
			if it.progress >= it.hold:
				filch.mopping = false
				if it.immer:
					it.progress = 0.0
				else:
					remove_interact(it)
				Zeugnis.plus(self, "rep" if it.anim == "tinker" else ("wisch" if it.sound == "" else "sonst"))
				it.on_done.call()
				ui.set_prompt("")
				return
		ui.set_prompt(label + "  (halten)", it.progress / it.hold)
	else:
		ui.set_prompt(label)

# ---------------- Marker ----------------
func add_marker(pos, h := 2.6) -> Dictionary:
	var g := Node3D.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1, 0.83, 0.29)
	mat.emission_enabled = true
	mat.emission = Color(1, 0.72, 0.2)
	mat.emission_energy_multiplier = 1.8
	mat.no_depth_test = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.render_priority = 10
	var head := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.0
	cm.bottom_radius = 0.2
	cm.height = 0.3
	cm.radial_segments = 4
	head.mesh = cm
	head.rotation.x = PI
	head.material_override = mat
	g.add_child(head)
	var shaft := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.12, 0.25, 0.12)
	shaft.mesh = bm
	shaft.position.y = 0.26
	shaft.material_override = mat
	g.add_child(shaft)
	add_child(g)
	var mk := { "node": g, "pos": pos, "h": h }
	markers.append(mk)
	return mk

func remove_marker(mk: Dictionary) -> void:
	markers.erase(mk)
	if is_instance_valid(mk.node):
		mk.node.queue_free()

func update_markers() -> void:
	# Pfeile nur im eigenen Abschnitt zeigen (Hof / Kerker / Treppenhaus …) – sonst leuchten sie durch Wände und Böden
	var an = level_root.get_node_or_null("Annex") if level_root else null
	var fz := ""
	if an and active:
		fz = an.zone_of(active.global_position)
	for m in markers:
		var p = m.pos
		var v: Vector3 = p.call() if p is Callable else p
		m.node.visible = (an == null or an.zone_of(v) == fz) and not in_cine      # im Film stören sie nur
		m.node.global_position = v + Vector3.UP * (m.h + sin(t * 3.0) * 0.15)
		m.node.rotation.y = t * 1.5

# ---------------- Einsammeln ----------------
func add_pickup(id: String, node: Node3D, pos: Vector3, on_pick: Callable) -> void:
	if collected.has(id):
		node.queue_free()
		return
	lnode(node)
	node.global_position = pos
	pickups.append({ "id": id, "node": node, "base": pos.y, "on_pick": on_pick })

func update_pickups(dt: float) -> void:
	for p in pickups.duplicate():
		var n: Node3D = p.node
		if not n.has_meta("liegt"):
			n.rotation.y += dt * 2.0
			n.position.y = p.base + 0.25 + sin(t * 3.0 + p.base * 7.0) * 0.12
		var fp := filch.global_position
		if Vector2(n.position.x - fp.x, n.position.z - fp.z).length() < 1.15 and absf(fp.y - p.base) < 1.0:
			pickups.erase(p)
			n.queue_free()
			collected.append(p.id)
			audio.play("pickup", -4.0)
			if p.on_pick.is_valid():
				p.on_pick.call()

func tween_pos(n: Node3D, to: Vector3, dur: float) -> void:
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	tw.tween_property(n, "global_position", to, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished

# ---------------- Zwischensequenzen ----------------
# Eigene Kamera, Kinobalken, Steuerung gesperrt. Leertaste/E/Esc setzt cine_skip:
# alle cine_*-Schritte laufen dann sofort ans Ende, die Szene stellt nur noch den Endzustand her.
var cine_cam: Camera3D
var in_cine := false
var cine_skip := false

func cine_begin() -> void:
	in_cine = true
	cine_skip = false
	control_lock = true
	filch.input_dir = Vector3.ZERO
	cat.input_dir = Vector3.ZERO
	if cine_cam == null:
		cine_cam = Camera3D.new()
		cine_cam.fov = 55.0
		cine_cam.near = 0.05
		cine_cam.far = 1500.0
		add_child(cine_cam)
	cine_cam.global_transform = camera.global_transform
	cine_cam.current = true
	ui.show_hud(false)
	ui.letterbox(true)

func cine_end() -> void:
	camera.current = true
	ui.letterbox(false)
	ui.show_hud(true)
	control_lock = false
	in_cine = false
	cine_skip = false

func cine_shot(pos: Vector3, look: Vector3, fov := 55.0) -> void:
	cine_cam.fov = fov
	cine_cam.global_position = pos
	if pos.distance_to(look) > 0.01:
		cine_cam.look_at(look)

# Kamerafahrt von (p0 -> l0) nach (p1 -> l1), weich ein- und ausgeblendet
func cine_move(p0: Vector3, l0: Vector3, p1: Vector3, l1: Vector3, sec: float, fov0 := 55.0, fov1 := 55.0) -> void:
	var k := 0.0
	while k < 1.0 and not cine_skip:
		k = minf(1.0, k + minf(get_process_delta_time(), 0.05) / sec)
		var e := smoothstep(0.0, 1.0, k)
		cine_shot(p0.lerp(p1, e), l0.lerp(l1, e), lerpf(fov0, fov1, e))
		await get_tree().process_frame

# Figur in der Szene laufen lassen (Steuerung ist gesperrt, also Eingabe direkt setzen)
func cine_walk(a: Actor, to: Vector3, max_sec := 6.0, run := false) -> void:
	var end := t + max_sec
	a.want_run = run
	while t < end and not cine_skip and in_cine:
		var d := Vector3(to.x - a.global_position.x, 0, to.z - a.global_position.z)
		if d.length() < 0.25:
			break
		a.input_dir = d.normalized()
		await get_tree().process_frame
	a.input_dir = Vector3.ZERO
	a.want_run = false

func cine_wait(sec: float) -> void:
	var end := t + sec
	while t < end and not cine_skip:
		await get_tree().process_frame

# ---------------- Porträts für Dialoge ----------------
var malt := false
func make_portraits(extra: Array = []) -> void:
	var list: Array = extra if not extra.is_empty() else [["filch", "res://models/filch.glb", 0.0, 0.22], ["norris", "res://models/cat.glb", 0.0, 0.17], ["krummbein", "", 0.0, 0.19], ["percy", "res://models/percy.glb", 0.1, 0.24],
		["fred", "res://models/fred.glb", 0.09, 0.24], ["george", "res://models/george.glb", 0.09, 0.24], ["peeves", "res://models/peeves.glb", 0.0, 0.32],
		["schueler", "res://models/bomber.glb", 0.09, 0.22], ["hagrid", "res://models/g_hagrid.glb", 0.1, 0.3], ["pomfrey", "res://models/g_pomfrey.glb", 0.08, 0.24], ["quirrell", "res://models/g_quirrell.glb", 0.08, 0.24],
		["mcgonagall", "res://models/g_mcgonagall.glb", 0.08, 0.24], ["snape", "res://models/g_snape.glb", 0.08, 0.24], ["hermine", "res://models/g_hermine.glb", 0.09, 0.23],
		["dumbledore", "res://models/g_dumbledore.glb", 0.08, 0.26], ["draco", "res://models/g_draco.glb", 0.09, 0.23],
		["lucius", "res://models/g_lucius_malfoy.glb", 0.08, 0.24], ["umbridge", "res://models/g_umbridge.glb", 0.08, 0.24], ["slughorn", "res://models/g_slughorn.glb", 0.08, 0.26],
		["neville", "res://models/g_neville.glb", 0.09, 0.23], ["harry", "res://models/g_harry.glb", 0.09, 0.23],
		["ron", "res://models/g_ron.glb", 0.09, 0.23], ["molly", "res://models/e_molly.glb", 0.08, 0.24], ["augusta", "res://models/e_augusta.glb", 0.08, 0.24], ["xeno", "res://models/e_xeno.glb", 0.08, 0.24], ["kind", "res://models/kid1.glb", 0.09, 0.22], ["wirtin", "res://models/b_wirtin.glb", 0.08, 0.24], ["kurt", "res://models/b_kurt.glb", 0.08, 0.24], ["granger", "res://models/e_granger.glb", 0.08, 0.24], ["lockhart", "res://models/g_lockhart.glb", 0.08, 0.24], ["dobby", "res://models/g_dobby.glb", 0.08, 0.24], ["koch", "res://models/g_koch.glb", 0.08, 0.24], ["winky", "res://models/g_winky.glb", 0.08, 0.24], ["lupin", "res://models/g_lupin.glb", 0.08, 0.24], ["moody", "res://models/g_moody.glb", 0.08, 0.24], ["balai", "res://models/g_balai.glb", 0.08, 0.24], ["schrubb", "res://models/g_schrubb.glb", 0.08, 0.24], ["fleur", "res://models/g_fleur.glb", 0.08, 0.24], ["krum", "res://models/g_krum.glb", 0.08, 0.24], ["tonks", "res://models/g_tonks.glb", 0.08, 0.24]]
	malt = not extra.is_empty()          # solange nichts Neues anfassen, sonst überholt ein zweites Gespräch das erste
	var vp := SubViewport.new()
	vp.size = Vector2i(256, 256)
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.7, 0.66, 0.66)
	env.ambient_light_energy = 0.4
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	var key := DirectionalLight3D.new()
	key.light_color = Color(1.0, 0.91, 0.82)
	key.light_energy = 1.25
	vp.add_child(key)
	key.look_at_from_position(Vector3(-2.2, 1.6, 2.4), Vector3.ZERO)
	# Leinwand: warm in der Mitte, zum Rand dunkler, mit etwas Pinselstruktur
	var lw := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	var ns := FastNoiseLite.new()
	ns.frequency = 0.03
	for y in 256:
		for x in 256:
			var r := Vector2(x - 128, y - 112).length() / 170.0
			var c := Color(0.36, 0.26, 0.16).lerp(Color(0.085, 0.055, 0.035), smoothstep(0.1, 1.0, r))
			lw.set_pixel(x, y, c * (1.0 + 0.16 * ns.get_noise_2d(x * 1.0, y * 3.0)) + Color(0, 0, 0, 1))
	var rim := DirectionalLight3D.new()
	rim.light_color = Color(0.78, 0.85, 1.0)
	rim.light_energy = 0.9
	vp.add_child(rim)
	rim.look_at_from_position(Vector3(2, 1.5, -2), Vector3.ZERO)
	var cam := Camera3D.new()
	cam.fov = 24.0
	vp.add_child(cam)
	cam.current = true
	var wand := MeshInstance3D.new()          # hängt hinter der Figur an der Kamera
	var qm := QuadMesh.new()
	qm.size = Vector2.ONE * 5.0 * 2.0 * tan(deg_to_rad(12.0)) * 1.02
	wand.mesh = qm
	var wm := StandardMaterial3D.new()
	wm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	wm.albedo_texture = ImageTexture.create_from_image(lw)
	wand.material_override = wm
	wand.position.z = -5.0
	cam.add_child(wand)
	for e in list:
		if e[0] not in ["filch", "filch_jung", "norris", "koenig", "krummbein", "ruestung"] and not Leute.has(e[1]) and not ResourceLoader.exists(e[1]):
			continue                                      # abgespeckte Ausgabe: Figur ist nicht dabei
		var m: Node3D
		match e[0]:
			"filch": m = HD.filch()
			"filch_jung":
				m = HD.filch()
				HD.jung(m)
			"norris": m = HD.norris()
			"koenig":
				m = Node3D.new()
				m.add_child(HdProps.make("Schach_Koenig", Vector3.ZERO))
			"krummbein": m = Krummbein.bauen()
			"ruestung": m = Armor.make()
			_: m = Leute.make(Leute.key(e[1])) if Leute.has(e[1]) else load(e[1]).instantiate()
		vp.add_child(m)
		if e[0] in ["myrte", "nick", "moench"]:
			Gespenst.an(m, 0.0)
		m.rotation.y = -0.25 if e[0] == "george" else 0.25
		for q in 3:                       # erst die Haltung einnehmen lassen, dann den Kopf suchen
			await get_tree().process_frame
		var hp := _head_pos(m)
		if m.has_meta("skel"):
			hp.y += 0.0 if e[0] != "hagrid" else 0.06
			e[3] = 0.2 if e[0] != "hagrid" else 0.3
			hp.y -= {"mcgonagall": 0.0, "dumbledore": 0.02, "quirrell": 0.02, "peeves": 0.03, "norris": 0.07, "krummbein": 0.07, "filch": 0.085, "filch_jung": 0.085, "hagrid": 0.02}.get(e[0], 0.055)
		else:
			hp.y += e[2]
		var dist: float = e[3] / tan(deg_to_rad(cam.fov / 2.0))
		if e[0] in ["norris", "krummbein"]:      # Katzen ganz zeigen: schräg von vorn, vom Ohr bis zur Pfote
			m.rotation.y = 0.75
			await get_tree().process_frame
			await get_tree().process_frame
			var kopf := _head_pos(m)
			hp = Vector3(lerpf(m.global_position.x, kopf.x, 0.45), (kopf.y + 0.02) * 0.56, 0.0)
			dist = maxf(kopf.y * 0.74, 0.29) / tan(deg_to_rad(cam.fov / 2.0))
		cam.global_position = Vector3(hp.x, hp.y + 0.03, hp.z + dist)
		cam.look_at(hp)
		if DisplayServer.get_name() == "headless":       # Logiktests ohne Bild
			ui.portraits[e[0]] = ImageTexture.create_from_image(Image.create(8, 8, false, Image.FORMAT_RGBA8))
		else:
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			ui.portraits[e[0]] = ImageTexture.create_from_image(vp.get_texture().get_image())
		m.queue_free()
		await get_tree().process_frame
	vp.queue_free()
	ui.portraits["brief"] = _letter_icon()
	if OS.get_environment("PORTRAETS") != "":
		for k in ui.portraits:
			(ui.portraits[k] as Texture2D).get_image().save_png(OS.get_environment("PORTRAETS") + "/" + k + ".png")
	ui.set_char(active == cat and cat != null)

# Porträt für Briefe: Pergament-Umschlag mit grünem Wachssiegel (Schulrat)
	malt = false

func _letter_icon() -> ImageTexture:
	var S := 192
	var img := Image.create(S, S, false, Image.FORMAT_RGBA8)
	img.fill(Color("4a3622"))
	var paper := Color(0.93, 0.85, 0.66)
	var edge := Color(0.55, 0.4, 0.22)
	var x0 := 22; var x1 := 170; var y0 := 48; var y1 := 148
	for y in range(y0, y1):
		for x in range(x0, x1):
			var c := paper.darkened(0.04 * sin(x * 0.21 + y * 0.13) + 0.03)
			# Umschlagklappe: Linien von den oberen Ecken zur Mitte
			var fx := absf(x - 96.0) / 74.0
			var fy := (y - y0) / 58.0
			if absf(fy - (1.0 - fx)) < 0.025:
				c = edge
			if x - x0 < 2 or x1 - x < 3 or y - y0 < 2 or y1 - y < 3:
				c = edge
			img.set_pixel(x, y, c)
	# Siegel
	for y in range(90, 136):
		for x in range(73, 119):
			var d := Vector2(x - 96, y - 112).length()
			if d < 21.0 + 1.5 * sin(atan2(y - 112, x - 96) * 7.0):
				var g := Color(0.12, 0.42, 0.2).lightened(0.25 * clampf(1.0 - d / 14.0, 0.0, 1.0))
				if absf(d - 11.0) < 1.2:
					g = Color(0.08, 0.28, 0.13)
				img.set_pixel(x, y, g)
	return ImageTexture.create_from_image(img)

func _head_pos(m: Node3D) -> Vector3:
	for s: Skeleton3D in m.find_children("*", "Skeleton3D", true, false):
		var i := s.find_bone("head")
		if i >= 0:
			return s.global_transform * s.get_bone_global_pose(i).origin + Vector3(0, 0.08, 0)
	var h := m.find_child("head", true, false) as Node3D
	if h:
		return h.global_position
	return m.global_position + Vector3.UP * 1.6
