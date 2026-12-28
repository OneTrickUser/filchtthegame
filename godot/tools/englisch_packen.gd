# Packt nur die übersetzten, fertig umgewandelten Skripte (.gdc) in englisch.pck.
# Aufruf: godot --headless --path <leeres Projekt> --script englisch_packen.gd -- <export.pck> <englisch.pck>
extends SceneTree

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if not ProjectSettings.load_resource_pack(a[0], true):
		push_error("Paket nicht lesbar: " + a[0])
		quit(1)
		return
	var p := PCKPacker.new()
	p.pck_start(a[1])
	var n := 0
	var tmp := OS.get_user_data_dir() + "/en_gdc"
	DirAccess.make_dir_recursive_absolute(tmp)
	for f in DirAccess.get_files_at("res://scripts"):
		if f.ends_with(".gdc") and f != "start.gdc":
			var w := FileAccess.open(tmp + "/" + f, FileAccess.WRITE)
			w.store_buffer(FileAccess.get_file_as_bytes("res://scripts/" + f))
			w.close()
			p.add_file("res://scripts/" + f, tmp + "/" + f)
			n += 1
	p.flush()
	print("englisch.pck: %d Skripte" % n)
	quit(0 if n > 100 else 1)
