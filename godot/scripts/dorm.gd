# Schlafsaal der Erstklässler (Nordgalerie, 3. Absatz): Filch kommt nicht rein, Mrs. Norris schon – durch die Katzenklappe.
# In den Koffern gibt es was zu holen (Sickel, Süßes, Konfiszierbares, selten ein Tarnumhang). Aber: Stehlen bei Schülern
# drückt das Schüler-Ansehen, nachts wacht manchmal einer auf (Katzenbericht), tagsüber petzen die Porträts.
class_name Dorm
extends Node3D

const Y := 15.0                                # Boden über Annex.Y0
const FLAP_OUT := Vector3(16.0, 15.0, 23.3)    # vor der Tür (Galerie)
const FLAP_IN := Vector3(16.0, 15.0, 25.5)     # drinnen an der Tür
const BEDS := [Vector3(13.6, 0, 27.6), Vector3(13.6, 0, 31.6), Vector3(22.4, 0, 27.6), Vector3(22.4, 0, 31.6), Vector3(18.0, 0, 33.0)]
const NAMES := ["Seamus", "Dean", "Neville", "Ron", "Harry"]

var g
var an: Annex
var st: Station
var trunk_its: Array = []
var lumps: Array = []

func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, Annex.Y0 + Y + y, z)

func setup(game, annex: Annex) -> void:
	g = game
	an = annex
	st = annex.st
	name = "Dorm"
	_build()

func _build() -> void:
	an.shell("schlafsaal", an.M.wood, an.M.stone, an.M.wood_dark)
	an.raumlicht("schlafsaal", Color(0.42, 0.32, 0.25), 0.55)
	an.leisten("schlafsaal", an.M.trim, an.M.wood_dark)
	an.teppich(Vector3(18.0, Y + 0.012, 29.4), 4.4, 3.0)
	an.deco(Vector3(18.0, Y + 0.03, 29.4), Vector3(1.2, 0.06, 1.2), HdProps.material("Stein_Hell"))     # Steinplatte unter dem Ofen (Funkenschutz)
	an.pr("Ofen", Vector3(18.0, Y + 0.06, 29.4))
	an.solid(17.72, 18.28, 29.12, 29.68, Y, Y + 0.9, null)
	# Tür im Treppenhaus (Nordwand der Galerie) mit Katzenklappe
	an.door_mesh(Vector3(16.0, Y, 23.94), PI, 1.3, 2.3, "treppen")
	an.sign_text("Schlafsaal · Erstklässler", Vector3(16.0, Y + 2.9, 23.85), PI, 26)
	an.deco(Vector3(16.0, Y + 0.17, 23.8), Vector3(0.34, 0.32, 0.03), st.col_mat(Color(0.2, 0.13, 0.08), 0.8))
	var d := an.add_door(Vector3(16.0, Annex.Y0 + Y, 23.3), "Schlafsaal", Vector3.ZERO, 0.0, func(): return false)
	d.locked_msg = "Abgeschlossen. Hausmeister haben in Schlafsälen nichts verloren, sagt Dumbledore. Die Katzenklappe ist offen …"
	# Innen: Tür + Katzenklappe
	an.door_mesh(Vector3(16.0, Y, 25.06), 0.0, 1.3, 2.3, "treppen")
	_flaps()
	an.torch(Vector3(18.0, Y + 2.1, 33.75), true)
	an.torch(Vector3(12.25, Y + 2.1, 29.6), false, 1.0)
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.75, 0.5)
	glow.light_energy = 0.9
	glow.omni_range = 9.0
	add_child(glow)
	glow.global_position = W(18.0, 2.6, 29.5)
	for i in BEDS.size():
		var b: Vector3 = BEDS[i]
		var along_x: bool = i == 4
		var sz := Vector3(2.1, 0.5, 1.1) if along_x else Vector3(1.1, 0.5, 2.1)
		an.solid(b.x - sz.x / 2, b.x + sz.x / 2, b.z - sz.z / 2, b.z + sz.z / 2, Y, Y + 0.5, null)
		# Himmelbett, Kopfende zur Wand; Nachttisch mit Kerze daneben
		an.pr("Himmelbett", b + Vector3(0, Y, 0), PI / 2 if along_x else 0.0)
		var np := b + (Vector3(-1.45, Y, 0.45) if along_x else Vector3(0, Y, -1.4))
		an.pr("Nachttisch", np, PI if along_x else (PI / 2 if b.x < 18.0 else -PI / 2))
		an.kerze(np + Vector3(0, 0.62, 0))
		# Koffer am Fußende
		var tp := _trunk_pos(i)
		an.solid(tp.x - 0.4, tp.x + 0.4, tp.z - 0.25, tp.z + 0.25, Y, Y + 0.45, null)
		an.pr("Truhe" if i % 2 == 0 else "Truhe_B", tp + Vector3(0, Y, 0), 0.0, { "size": Vector3(0.8, 0.46, 0.5) })
		# Schläfer (nur nachts sichtbar): Beule unter der Decke
		var lump := HdProps.make("Schlaefer", b + Vector3(0, Annex.Y0 + Y + 0.56, 0), 0.0 if along_x else -PI / 2)
		an.add_child(lump)
		lumps.append(lump)
	# Gryffindor-Banner, Kamin
	an.pr("Hallenbanner_g", Vector3(19.4, Y + 3.2, 25.12), 0.0, { "scale": 0.55 })
	an.solid(23.3, 24.0, 29.0, 30.4, Y, Y + 1.4, null)
	an.pr("Kamin", Vector3(24.0, Y, 29.7), -PI / 2)
	HdProps.holzfeuer(an, Vector3(23.72, Annex.Y0 + Y + 0.16, 29.7), Vector2(0.12, 0.30), 0.55, 34)
	var fl := OmniLight3D.new()
	fl.position = Vector3(23.1, Annex.Y0 + Y + 0.55, 29.7)
	fl.light_color = Color(1.0, 0.56, 0.24)
	fl.light_energy = 1.1
	fl.omni_range = 4.5
	an.add_child(fl)
	set_night(g.dark_level)

func _trunk_pos(i: int) -> Vector3:
	var b: Vector3 = BEDS[i]
	if i == 4:
		return Vector3(b.x, 0, b.z - 0.9)
	return Vector3(b.x + (1.05 if b.x < 18.0 else -1.05), 0, b.z)

func _flaps() -> void:
	g.add_interact({ "pos": W(FLAP_OUT.x, 0, FLAP_OUT.z), "r": 1.2, "who": "cat", "label": "Durch die Katzenklappe", "extra": true,
		"on_done": func(): await _cat_go(W(FLAP_IN.x, 0, FLAP_IN.z + 0.5), 0.0, true) })
	g.add_interact({ "pos": W(FLAP_IN.x, 0, FLAP_IN.z), "r": 1.0, "who": "cat", "label": "Durch die Katzenklappe zurück", "extra": true,
		"on_done": func(): await _cat_go(W(FLAP_OUT.x, 0, FLAP_OUT.z - 0.6), PI, false) })

func _cat_go(to: Vector3, yaw: float, inside: bool) -> void:
	g.control_lock = true
	g.audio.play("whoosh", -14.0, 1.5)
	await g.ui.fade(1.0, 0.25)
	g.place_actor(g.cat, to, yaw)
	g.set_camera_behind(g.cat)
	g.update_camera(1.0)
	an._update_zone()
	await g.get_tree().process_frame
	g.ui.fade(0.0, 0.3)
	g.control_lock = false
	_flaps()
	if inside:
		g.ui.tip("Schlafsaal. Koffer durchwühlen ([b]E[/b]) – aber leise. %s" % ("Hier schlafen alle." if g.dark_level else "Die Porträts schauen zu."), 3.0)

# Jeden Tag / jede Nacht neu
func spawn(fr: FreeRoam) -> void:
	set_night(g.dark_level)
	for i in BEDS.size():
		var key := "koffer_%d_%s" % [i, "n" if g.dark_level else "t"]
		if g.day_done.has(key):
			continue
		var tp := _trunk_pos(i)
		var who: String = NAMES[i]
		fr._add({ "pos": W(tp.x, 0, tp.z), "r": 0.9, "who": "cat", "label": "Koffer durchwühlen (%s)" % who, "hold": 1.4,
			"on_done": func():
				g.day_done[key] = 1
				g.ruf.steal_dorm(who, g.dark_level) })

func set_night(n: bool) -> void:
	for l in lumps:
		if is_instance_valid(l):
			l.visible = n
