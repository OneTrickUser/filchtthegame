# Allererste Szene: wählt die Sprache und lädt für Englisch die übersetzten Skripte aus englisch.pck über die deutschen.
# Darf keine Klasse des Spiels benutzen – sonst ist deren deutsches Skript schon geladen.
extends Node

const PAKET := "res://englisch.pck"

static func sprache() -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sprache="):
			return a.trim_prefix("--sprache=")
	var cf := ConfigFile.new()
	if cf.load("user://einstellungen.cfg") == OK and cf.has_section_key("s", "sprache") and String(cf.get_value("s", "sprache")) != "":
		return String(cf.get_value("s", "sprache"))
	return "de" if OS.get_locale_language() == "de" or DisplayServer.get_name() == "headless" else "en"

func _ready() -> void:
	var s := sprache()
	if s == "en" and FileAccess.file_exists(PAKET):
		# Ein Paket im Paket lässt sich nicht überall direkt öffnen: einmal nach user:// legen
		var ziel := "user://englisch.pck"
		var b := FileAccess.get_file_as_bytes(PAKET)
		if not FileAccess.file_exists(ziel) or FileAccess.get_md5(ziel) != FileAccess.get_md5(PAKET):
			var f := FileAccess.open(ziel, FileAccess.WRITE)
			if f:
				f.store_buffer(b)
				f.close()
		if not ProjectSettings.load_resource_pack(ziel, true):
			push_error("Englische Fassung nicht ladbar")
			s = "de"
	elif s == "en" and not Engine.has_meta("nur_test"):
		s = "de" if not OS.has_feature("editor") else s
	Engine.set_meta("sprache", s)
	get_tree().change_scene_to_file.call_deferred("res://main.tscn")
