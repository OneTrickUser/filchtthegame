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

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 12:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	music = AudioStreamPlayer.new()
	music.stream = _loop(load("res://audio/music.wav"))
	music.volume_db = -9.0
	add_child(music)
	wind = AudioStreamPlayer.new()
	wind.stream = _loop(load("res://audio/wind.wav"))
	wind.volume_db = -18.0
	add_child(wind)

func _loop(s: AudioStreamWAV) -> AudioStreamWAV:
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_begin = 0
	s.loop_end = s.data.size() / 2
	return s

func start() -> void:
	if not wind.playing:
		wind.play()
	if music_on and not music.playing:
		music.play()

func toggle_music() -> bool:
	music_on = not music_on
	if music_on:
		music.play()
	else:
		music.stop()
	return music_on

func set_outdoors(v: bool) -> void:
	outdoors = v
	var tw := create_tween()
	tw.tween_property(wind, "volume_db", -18.0 if v else -28.0, 1.0)

func play(name: String, vol_db := 0.0, pitch := 1.0) -> void:
	if not cache.has(name):
		cache[name] = load("res://audio/%s.wav" % name)
	for p: AudioStreamPlayer in players:
		if not p.playing:
			p.stream = cache[name]
			p.volume_db = vol_db
			p.pitch_scale = pitch
			p.play()
			return

func step(cat := false) -> void:
	if cat:
		play("step_cat", -6.0, randf_range(0.9, 1.1))
	else:
		play("step%d" % (randi() % 4), -4.0, randf_range(0.9, 1.1))

func voice(who: String) -> void:
	var k := who if who in ["filch", "peeves", "fred", "george", "percy", "erzaehler", "dumbledore"] else ("kid" if who == "schueler" else "default")
	play("v_%s%d" % [k, randi() % 4], -6.0, randf_range(0.95, 1.05))

func _process(dt: float) -> void:
	bird_t -= dt
	if bird_t < 0.0:
		bird_t = 2.5
		if outdoors and randf() < 0.5 and not get_tree().paused:
			play("bird%d" % (randi() % 3), -10.0, randf_range(0.9, 1.15))
