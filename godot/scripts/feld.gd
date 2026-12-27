# Quidditch-Feld: hinter dem Feldtor (Ostzaun) ein begehbarer Streifen unter den Tribünen.
# Nebenjob „Tribünen fegen“: an Spieltagen (jeder 3. Tag, tagsüber) liegen dort Popcorn, Wimpel und verlorene Zähne.
class_name Feld
extends Node3D

const X0 := 91.0
const X1 := 124.0
const Z0 := -28.0
const Z1 := 48.0
const IN := Vector3(93.5, 0, 10.0)
const OUT := Vector3(84.0, 0, 10.0)
const STUFF := [["Popcorn zusammenfegen", 1], ["Wimpel aufsammeln", 1], ["Butterbierflasche einsammeln", 1],
	["Verlorenen Zahn aufheben (igitt)", 2], ["Kaputtes Omnioculus aufheben", 2], ["Plakat „Potter for President“ abreißen", 1]]

var g
var gr: Grounds
var fr
var left := 0
var earned := 0
var towers: Array = []

func setup(game, grounds: Grounds, f) -> void:
	g = game
	gr = grounds
	fr = f
	name = "Feld"
	_build()

func W(x: float, z: float) -> Vector3:
	return Vector3(x, Grounds.Y, z)

func match_day() -> bool:
	return g.day % 3 == 0 and not g.dark_level

func _build() -> void:
	gr.castle.add_box_collider({ "minX": X0 - 0.5, "maxX": X1, "minZ": Z0, "maxZ": Z1, "top": Grounds.Y, "bottom": Grounds.Y - 1.0 }, true, 5)
	gr.wall_line(Vector2(X1, Z0), Vector2(X1, Z1))
	gr.wall_line(Vector2(X0 - 1.0, Z0), Vector2(X1, Z0))
	gr.wall_line(Vector2(X0 - 1.0, Z1), Vector2(X1, Z1))
	# die drei Tribünentürme am Tor werden fest (man läuft drumherum / drunter durch die Lücken)
	var c := Vector3(150, 0, 10)
	for i in [5, 6, 7]:
		var a := float(i) / 12.0 * TAU
		var p := c + Vector3(cos(a) * 48.0, 0, sin(a) * 30.0)
		if p.x < X1:
			towers.append(p)
			gr.castle.add_box_collider({ "minX": p.x - 3.5, "maxX": p.x + 3.5, "minZ": p.z - 3.5, "maxZ": p.z + 3.5, "top": Grounds.Y + 14.0, "bottom": Grounds.Y }, true, 5)

# Spiel läuft, solange Filch am Spieltag tagsüber in Sichtweite des Feldes ist
var spiel: Quidditch
func _process(_dt: float) -> void:
	if g == null or gr == null:
		return
	var nah: bool = match_day() and not g.in_cine and g.filch.global_position.distance_to(Quidditch.M) < (150.0 if spiel != null else 135.0)
	if nah and spiel == null:
		spiel = Quidditch.new()
		add_child(spiel)
		spiel.setup(g)
	elif not nah and spiel != null:
		spiel.queue_free()
		spiel = null

func spawn() -> void:
	for ph in gr.placeholders:
		if str(ph.label) == "Zum Quidditch-Feld":
			g.remove_interact(ph)
	fr._add({ "pos": Grounds.PITCH_GATE + Vector3(-1.5, 0, 0), "r": 2.2, "label": "Zum Quidditch-Feld", "who": "any", "immer": true, "on_done": func(): _go(true) })
	fr._add({ "pos": W(IN.x - 1.2, IN.z), "r": 2.0, "label": "Zurück zum Schloss", "who": "any", "immer": true, "on_done": func(): _go(false) })
	left = 0
	earned = 0
	_schiri_punkt()
	if not match_day() or g.day_done.has("tribuene"):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = g.day * 613 + 5
	var n := 12
	for i in n:
		var key := "trib_%d" % i
		var p := W(rng.randf_range(X0 + 2.0, X1 - 2.0), rng.randf_range(Z0 + 3.0, Z1 - 3.0))
		for tries in 12:                 # nicht in einen Tribünenturm legen
			var free := true
			for tp in towers:
				if Vector2(p.x - tp.x, p.z - tp.z).length() < 5.2:
					free = false
			if free:
				break
			p = W(rng.randf_range(X0 + 2.0, X1 - 2.0), rng.randf_range(Z0 + 3.0, Z1 - 3.0))
		var k := rng.randi() % STUFF.size()
		var mi := HdProps.make(["Muell_Popcorn", "Muell_Wimpel", "Muell_Flasche", "Muell_Zahn", "Muell_Omnioculus", "Muell_Plakat"][k], Vector3.ZERO, 0.0, { "scale": 2.2 if k == 3 else 1.15 })
		add_child(mi)
		mi.global_position = p + Vector3(0, 0.03, 0)
		mi.rotation.y = rng.randf() * TAU
		fr.nodes.append(mi)
		left += 1
		var pay: int = STUFF[k][1]
		fr._add({ "pos": p, "r": 1.2, "who": "filch", "hold": 0.6, "label": STUFF[k][0], "on_done": func():
			if is_instance_valid(mi):
				mi.queue_free()
			left -= 1
			g.audio.play("pickup", -8.0, randf_range(0.9, 1.2))
			if left <= 0:
				g.day_done["tribuene"] = 1
				g.add_sickel(8, "Tribünen gefegt")
				g.add_ansehen(2.0, "Madam Hooch nickt anerkennend")
				g.ui.toast("Alles sauber. Bis zum nächsten Spiel. Also: übermorgen.", 2.4)
			elif left % 4 == 0:
				g.ui.toast("Noch %d Sachen unter den Tribünen." % left, 1.4) })
	g.ui.tip("Heute ist [b]Quidditch[/b]! Unter den Tribünen (Feldtor im Osten) liegt jede Menge Müll – 8 Sickel.", 4.0)

# Aushang am Tor: Madam Hooch sucht Vertretung (einmal je Spieltag)
func _schiri_punkt() -> void:
	if not match_day() or g.day_done.has("schiri") or int(g.chapter) < 4:
		return
	var o := W(IN.x + 1.6, IN.z - 3.6)
	# Pfosten mit Brett und angenageltem Zettel
	var tafel := Node3D.new()
	add_child(tafel)
	tafel.global_position = o
	tafel.rotation.y = -0.5
	for e in [[Vector3(-0.42, 0.85, 0), Vector3(0.09, 1.7, 0.09)], [Vector3(0.42, 0.85, 0), Vector3(0.09, 1.7, 0.09)], [Vector3(0, 1.36, 0.06), Vector3(1.02, 0.62, 0.035)]]:
		var b := MeshInstance3D.new()
		b.mesh = HdMat.box(e[1], 0.012)
		b.material_override = HdMat.surf("wood_dark", Color(0.30, 0.20, 0.13))
		b.position = e[0]
		tafel.add_child(b)
	var zettel := Label3D.new()
	zettel.text = "HALS KAPUTT.\nWer pfeift heute?\n– Hooch"
	zettel.font = load("res://fonts/Caveat-Bold.woff") if ResourceLoader.exists("res://fonts/Caveat-Bold.woff") else load("res://fonts/Caladea-Bold.ttf")
	zettel.font_size = 64
	zettel.pixel_size = 0.0019
	zettel.modulate = Color(0.16, 0.10, 0.06)
	zettel.outline_size = 0
	zettel.position = Vector3(0, 1.37, 0.084)
	tafel.add_child(zettel)
	var papier := MeshInstance3D.new()
	var pm := QuadMesh.new()
	pm.size = Vector2(0.74, 0.48)
	papier.mesh = pm
	var mm := StandardMaterial3D.new()
	mm.albedo_texture = load("res://textures/parchment.png")
	mm.roughness = 0.95
	papier.material_override = mm
	papier.position = Vector3(0, 1.37, 0.080)
	tafel.add_child(papier)
	fr.nodes.append(tafel)
	fr._add({ "pos": o + Vector3(0, 0, 0.6), "r": 1.7, "who": "filch", "extra": true, "label": "„Hals kaputt. Wer pfeift? – Hooch“: Schiedsrichter sein", "on_done": func():
		if spiel == null or g.hp < 25.0:
			g.ui.toast("So nicht. Erst mal ausruhen." if spiel != null else "Es spielt gerade keiner.", 1.8)
			_schiri_punkt()
			return
		g.day_done["schiri"] = 1
		await Schiedsrichter.new(g, spiel).laufen() })

func _go(enter: bool) -> void:
	var to := W(IN.x, IN.z) if enter else W(OUT.x, OUT.z)
	await g.ui.fade(1.0, 0.35)
	for a in [g.filch, g.cat]:
		g.place_actor(a, to + Vector3(0, 0.05, 0) + (Vector3(0, 0, 1.2) if a == g.cat else Vector3.ZERO), PI / 2 if enter else -PI / 2)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	await g.ui.fade(0.0, 0.35)
	if enter and match_day() and not g.day_done.has("fleisch") and left > 0:
		g.day_done["fleisch"] = 1
		await g.wait(1.0)
		g.ui.toast("[i]Von oben, aus der Tribüne: „Los Drache, verbrenn Harry, ICH WILL FLEISCH!“[/i]", 3.0)
		await g.wait(2.5)
		g.bubble(g.filch, "Ich komm da gleich hoch und GEB DIR FLEISCH!", 3.0, 2.25)
