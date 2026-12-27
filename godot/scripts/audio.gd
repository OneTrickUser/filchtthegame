# Klänge und Musik (synthetisch erzeugt, siehe tools/make_audio.py)
class_name Sfx
extends Node

var players: Array = []
var cache := {}
var music: AudioStreamPlayer
var wind: AudioStreamPlayer
var music_on := true
var outdoors := true
var bird_t := 2.5
var birds := true   # nachts aus
static var inst: Sfx
var voice_p: AudioStreamPlayer
var voice_on := true   # Sprachausgabe (tools/make_voices.py); aus = altes Gebrabbel

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	inst = self
	Settings.setup_buses()
	voice_p = AudioStreamPlayer.new()
	voice_p.bus = "Stimmen"
	add_child(voice_p)
	for i in 12:
		var p := AudioStreamPlayer.new()
		p.bus = "Effekte"
		add_child(p)
		players.append(p)
	music = AudioStreamPlayer.new()
	builtin = _loop(load("res://audio/music.wav"))
	if ResourceLoader.exists("res://audio/theme.wav"):
		builtin_theme = _loop(load("res://audio/theme.wav"))
	music.stream = builtin
	music.volume_db = -9.0
	music.bus = "Musik"
	add_child(music)
	wind = AudioStreamPlayer.new()
	wind.stream = _loop(load("res://audio/wind.wav"))
	wind.volume_db = -18.0
	wind.bus = "Effekte"
	add_child(wind)

# Schleife kommt aus dem Import (edit/loop_mode=2, unkomprimiert). Nur falls dort nicht gesetzt,
# hier nachrüsten – und dann mit der echten Länge in Samples (nie über das Ende hinaus).
func _loop(s: AudioStreamWAV) -> AudioStreamWAV:
	if s.loop_mode == AudioStreamWAV.LOOP_DISABLED and s.format == AudioStreamWAV.FORMAT_16_BITS:
		var frames := s.data.size() / (2 * (2 if s.stereo else 1))
		s.loop_begin = 0
		s.loop_end = maxi(frames - 1, 1)
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	return s

func start() -> void:
	if not wind.playing:
		wind.play()
	if music_on and not music.playing:
		music.play()

# ---------------- Musikstücke ----------------
# Eigene Dateien (musik/<name>.mp3|.ogg neben der .exe oder im Projekt) haben Vorrang vor der eingebauten Musik.
var track := ""
var builtin: AudioStream
var builtin_theme: AudioStream     # eigenes Titelthema (Celesta-Walzer, tools/make_theme.py)
var track_cache := {}
var music_db := -9.0

func _find_track(name: String) -> AudioStream:
	if track_cache.has(name):
		return track_cache[name]
	var st: AudioStream = null
	var ext_dir := OS.get_executable_path().get_base_dir().path_join("musik")
	for ex in ["ogg", "mp3"]:
		var fp := ext_dir.path_join(name + "." + ex)
		if not OS.has_feature("editor") and FileAccess.file_exists(fp):
			if ex == "ogg":
				st = AudioStreamOggVorbis.load_from_file(fp)
			else:
				var m := AudioStreamMP3.new()
				m.data = FileAccess.get_file_as_bytes(fp)
				st = m
			break
	if st == null:
		for ex in ["ogg", "mp3"]:
			var rp := "res://musik/%s.%s" % [name, ex]
			if ResourceLoader.exists(rp):
				st = load(rp)
				break
	if st is AudioStreamMP3:
		(st as AudioStreamMP3).loop = true
	elif st is AudioStreamOggVorbis:
		(st as AudioStreamOggVorbis).loop = true
	track_cache[name] = st
	return st

func set_track(name: String) -> void:
	if name == track:
		return
	track = name
	var st := _find_track(name)
	var target_db := -13.0
	if st == null:
		st = builtin_theme if (name == "titel" and builtin_theme != null) else builtin
		target_db = -9.0
	if music.stream == st:
		return
	var swap := func():
		music.stream = st
		music.volume_db = -40.0
		music_db = target_db
		if music_on:
			music.play()
	var tw := create_tween()
	if music.playing:
		tw.tween_property(music, "volume_db", -40.0, 0.8)
	tw.tween_callback(swap)
	tw.tween_property(music, "volume_db", target_db, 1.2)

func toggle_music() -> bool:
	music_on = not music_on
	if music_on:
		music.play()
	else:
		music.stop()
	return music_on

# Erinnerungen, Träume: gar kein Wind
var stille := false:
	set(v):
		stille = v
		set_outdoors(outdoors)

func set_outdoors(v: bool) -> void:
	outdoors = v
	var tw := create_tween()
	tw.tween_property(wind, "volume_db", -60.0 if stille or not v else -20.0, 1.0)

# „clank“ war früher ein einziger Metallklang für alles; jetzt entscheidet die Tonhöhe des Aufrufs, was da aufschlägt
const EFFEKT_DB := -3.0       # alle Effekte etwas leiser
var _reihum := 0

func play(name: String, vol_db := 0.0, pitch := 1.0, bus := "Effekte") -> void:
	if name == "clank":
		_reihum = (_reihum + 1 + randi() % 2) % 3
		var art := "wumms" if pitch < 0.72 else ("klirr" if pitch > 1.25 else "blech")
		name = art + str(_reihum)
		pitch = clampf(pitch * { "wumms": 1.75, "klirr": 0.68, "blech": 1.0 }[art], 0.75, 1.35)
		vol_db -= { "wumms": 0.0, "klirr": 1.0, "blech": 3.0 }[art]
	if bus == "Effekte":
		vol_db += EFFEKT_DB
	if not cache.has(name):
		cache[name] = load("res://audio/%s.wav" % name)
	for p: AudioStreamPlayer in players:
		if not p.playing:
			p.stream = cache[name]
			p.volume_db = vol_db
			p.pitch_scale = pitch
			p.bus = bus
			p.play()
			return

func step(cat := false) -> void:
	if cat:
		play("step_cat", -6.0, randf_range(0.9, 1.1))
	else:
		play("step%d" % (randi() % 4), -4.0, randf_range(0.9, 1.1))

func voice(who: String) -> void:
	var k := who if who in ["filch", "peeves", "fred", "george", "percy", "erzaehler", "dumbledore"] else ("kid" if who in ["schueler", "kind"] else "default")
	play("v_%s%d" % [k, randi() % 4], -6.0, randf_range(0.95, 1.05), "Stimmen")

# ---- Sprachausgabe: vorab erzeugte Aufnahmen, Schlüssel wie in tools/voice_lines.py ----
func voice_stream(who: String, text: String) -> AudioStream:
	if not voice_on:
		return null
	var p := "res://audio/voice/%s.ogg" % (who + "|" + text).md5_text().substr(0, 16)
	return load(p) if ResourceLoader.exists(p) else null

# Dialogzeile sprechen; gibt die Länge zurück (oder -1, wenn es keine Aufnahme gibt)
func speak(who: String, text: String) -> float:
	var s := voice_stream(who, text)
	if s == null:
		return -1.0
	voice_p.stop()
	voice_p.stream = s
	voice_p.play()
	return s.get_length()

func stop_voice() -> void:
	voice_p.stop()

# Sprechblase: kommt räumlich vom Sprecher
func speak_at(node: Node3D, text: String) -> bool:
	var s := voice_stream("bubble", text)
	if s == null or not is_instance_valid(node):
		return false
	var p := AudioStreamPlayer3D.new()
	p.stream = s
	p.bus = "Stimmen"
	p.unit_size = 7.0
	p.max_distance = 40.0
	p.position.y = 1.6
	node.add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
	return true

func _process(dt: float) -> void:
	bird_t -= dt
	if bird_t < 0.0:
		bird_t = 2.5
		if outdoors and birds and randf() < 0.5 and not get_tree().paused:
			play("bird%d" % (randi() % 3), -10.0, randf_range(0.9, 1.15))
