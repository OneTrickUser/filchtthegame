# Fundsachen: lauter verschiedene Dinge, die Schüler verlieren oder verstecken – in jedem Kapitel überall verteilt.
# Jede Art hat einen Nutzen: am Kessel und an der Werkbank braucht man bestimmte Sachen, und auf dem Hof
# wird getauscht (Tauschbörse, ab Kapitel 3). g.arten = { Art: Anzahl }, die Summe ist immer g.conf.
class_name Funde
extends Node

# Art: [Name, Mehrzahl, Requisite, Größe, Zeile beim Fund]
const ARTEN := {
	"stinkbombe": ["Stinkbombe", "Stinkbomben", "Stinkbombe", 1.0, "Stinkbombe konfisziert!"],
	"frisbee": ["Fauchender Frisbee", "Fauchende Frisbees", "Fund_Frisbee", 1.2, "Er faucht. Steht auf der Liste. Platz 3."],
	"jojo": ["Schreiendes Jo-Jo", "Schreiende Jo-Jos", "Fund_JoJo", 1.3, "Es schreit. Ich auch."],
	"rakete": ["Filibuster-Rakete", "Filibuster-Raketen", "Fund_Raketen", 1.2, "Hitzefrei, steht drauf. Von wegen."],
	"quietsch": ["Quietscheding", "Quietschedinger", "Fund_Quietscheding", 1.3, "Mrs. Norris hat schon reingebissen."],
	"schachtel": ["Scherzartikel-Schachtel", "Scherzartikel-Schachteln", "Fund_Schachtel", 1.2, "Zonko. Natürlich Zonko."],
	"karte": ["Schokofrosch-Karte", "Schokofrosch-Karten", "Sammelkarte", 1.5, "Schon wieder Dumbledore. Er ist nicht mal drauf. Er ist kurz weg."],
	"glas": ["Einmachglas", "Einmachgläser", "Einmachglas", 0.8, "Leer. Fast. Da bewegt sich noch was."],
	"schal": ["Wollschal", "Wollschals", "Fund_Schal", 1.2, "Gute Wolle. Einfach hingeworfen!"],
	"riemen": ["Lederriemen", "Lederriemen", "Fund_Riemen", 1.4, "Echtes Leder. Hält ewig. Im Gegensatz zu Schultaschen."],
	"spiegel": ["Taschenspiegel", "Taschenspiegel", "Fund_Spiegel", 1.5, "„Steht dir nicht“, sagt der Spiegel. Eingezogen."],
	"zahnrad": ["Zahnrad", "Zahnräder", "Fund_Zahnrad", 1.5, "Aus der Turmuhr? Darum geht die nach."],
}
# womit man Glück hat, wenn einfach „irgendwas“ konfisziert wird
const ZUFALL := ["stinkbombe", "frisbee", "jojo", "rakete", "quietsch", "schachtel", "karte", "glas", "schal", "riemen", "spiegel", "zahnrad"]

const Y0 := Annex.Y0
const GY := Grounds.Y
# feste Plätze je Kapitel: [Art, Ort]
const PLAETZE := {
	1: [["stinkbombe", Vector3(-12, 1.2, -16)], ["schal", Vector3(16, 0, 16)], ["karte", Vector3(-17, 1.2, -18)], ["frisbee", Vector3(-18, 1.2, 2)], ["glas", Vector3(18.5, 0, -18)], ["quietsch", Vector3(-8, 0, 17)],
		["jojo", Vector3(-2.3, 0, -26)], ["riemen", Vector3(2.4, 0, -34.5)], ["schachtel", Vector3(-2.4, 0, -46)], ["zahnrad", Vector3(2.5, 0, -56)],
		["spiegel", Vector3(13.0, 0, -38)], ["rakete", Vector3(3.0, Y0, -61.2)]],
	2: [["karte", Vector3(-2.4, 0, -31)], ["schal", Vector3(2.3, 0, -53)], ["glas", Vector3(-15, 1.2, -13)], ["rakete", Vector3(15.3, 0, 15.2)], ["jojo", Vector3(17, 0, -8)],
		["riemen", Vector3(-21.8, Y0, 14)], ["zahnrad", Vector3(-20.2, Y0, 2)], ["quietsch", Vector3(-21.8, Y0, -9)],
		["spiegel", Vector3(36.8, Y0 + 5, 0.5)], ["schachtel", Vector3(30, Y0, 18)], ["frisbee", Vector3(19.5, Y0 + 11.6, -4.9)], ["karte", Vector3(9.6, Y0 + 10, 21.0)], ["glas", Vector3(28, Y0 + 15, 22.5)], ["schal", Vector3(12, Y0, -20)]],
}
# ab Kapitel 3 jeden Tag andere: Hof, Korridor, Treppenhaus, Kerker, Bibliothek, Klo, Besenkammer, Ländereien
const TAGES := [Vector3(-12, 1.2, -16), Vector3(15.3, 0, 15.2), Vector3(-17, 1.2, -18), Vector3(17, 0, -8), Vector3(-8, 0, 17), Vector3(-2.4, 0, -26), Vector3(2.3, 0, -34.5), Vector3(-2.4, 0, -46), Vector3(2.4, 0, -56), Vector3(13, 0, -38),
	Vector3(-21.8, Y0, 14), Vector3(-20.2, Y0, 2), Vector3(-21.8, Y0, -9), Vector3(36.8, Y0 + 5, 0.5), Vector3(30, Y0, 18), Vector3(24, Y0 + 6.3, 12.4), Vector3(19.5, Y0 + 11.6, -4.9), Vector3(9.6, Y0 + 10, 21), Vector3(28, Y0 + 15, 22.5), Vector3(36.5, Y0 + 10, 13),
	Vector3(12, Y0, -20), Vector3(24, Y0, -15), Vector3(6.6, Y0 + 10, -0.8), Vector3(1, Y0 + 10, -8.5), Vector3(-6.7, Y0 + 10, 1.5), Vector3(45, Y0 + 5, 11),
	Vector3(-6, GY, -30), Vector3(12, GY, -22), Vector3(-18, GY, -14), Vector3(20, GY, 2), Vector3(-26, GY, 6)]

var g

static func zeige(art: String) -> Node3D:
	var n := Node3D.new()
	var a: Array = ARTEN[art]
	n.add_child(HdProps.make(a[2], Vector3.ZERO, 0.0, { "scale": a[3] }))
	n.set_meta("liegt", true)
	# leises Glitzern, damit man es auch im Dunkeln findet
	var s := Sprite3D.new()
	s.texture = Station.puff_tex()
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.shaded = false
	s.pixel_size = 0.55 / s.texture.get_width()
	s.modulate = Color(1.0, 0.82, 0.45, 0.16)
	s.position.y = 0.12
	n.set_meta("glanz", s)
	n.add_child(s)
	return n

static func name_von(art: String, n := 1) -> String:
	return String(ARTEN[art][0]) if n == 1 else "%d %s" % [n, ARTEN[art][1]]

static func liste(d: Dictionary) -> String:
	var t: Array = []
	for a in ARTEN:
		if int(d.get(a, 0)) > 0:
			t.append("%d× %s" % [int(d[a]), ARTEN[a][0]])
	return ", ".join(t) if not t.is_empty() else "nichts"

# freie Stelle in der Nähe suchen: Boden darunter, nichts im Weg
static func platz(g_, p: Vector3) -> Vector3:
	var sp: PhysicsDirectSpaceState3D = g_.get_viewport().world_3d.direct_space_state
	var kugel := SphereShape3D.new()
	kugel.radius = 0.3
	for k in 40:
		var r := 0.32 * sqrt(float(k))
		var q := p + Vector3(cos(k * 2.4) * r, 0, sin(k * 2.4) * r)
		var ray := PhysicsRayQueryParameters3D.create(q + Vector3.UP * 1.1, q - Vector3.UP * 1.6, 1)
		var hit := sp.intersect_ray(ray)
		if hit.is_empty() or hit.normal.y < 0.8:
			continue
		var pq := PhysicsShapeQueryParameters3D.new()
		pq.shape = kugel
		pq.transform.origin = hit.position + Vector3.UP * 0.42
		pq.collision_mask = 1
		if sp.intersect_shape(pq, 1).is_empty():
			return hit.position
	return Vector3.INF

static func lege(g_, id: String, art: String, p: Vector3) -> bool:
	if g_.collected.has(id):
		return true
	var q := platz(g_, p)
	if q == Vector3.INF:
		push_warning("Fundplatz blockiert: %s %s" % [id, p])
		return false
	var n := zeige(art)
	n.rotation.y = q.x * 3.7 + q.z
	g_.add_pickup(id, n, q, func():
		g_.add_conf(1, art)
		if int(g_.chapter) < 3:
			g_.ansehen = minf(100.0, g_.ansehen + 1.0)
			g_.ui.set_ansehen(g_.ansehen)
		g_.ui.toast("Gefunden: [b]%s[/b]\n[font_size=18]%s[/font_size]" % [ARTEN[art][0], ARTEN[art][4]], 2.2))
	return true

static func kapitel(g_, ch: int) -> void:
	await g_.get_tree().physics_frame
	await g_.get_tree().physics_frame
	var i := 0
	for e in PLAETZE.get(ch, []):
		lege(g_, "f%d_%d" % [ch, i], e[0], e[1])
		i += 1

# ---------------- Offene Welt: täglich neue Sachen + Tauschbörse ----------------
var fr
var kind: Npc
const TAUSCH_ORT := Vector3(-9.5, 0, 8.0)

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Funde"

func spawn() -> void:
	var tag: int = g.day * 2 + (1 if g.dark_level else 0)
	for i in range(g.pickups.size() - 1, -1, -1):      # Reste von gestern räumt der Hausmeister nicht weg – die Hauselfen schon
		if String(g.pickups[i].id).begins_with("d"):
			g.pickups[i].node.queue_free()
			g.pickups.remove_at(i)
	g.collected = g.collected.filter(func(id): return not String(id).begins_with("d") or String(id).begins_with("d%d_" % tag))
	var rng := RandomNumberGenerator.new()
	rng.seed = tag * 7717 + 3
	var pl: Array = TAGES.filter(func(p): return p.y > GY + 50 or fr.grounds != null)
	await g.get_tree().physics_frame
	await g.get_tree().physics_frame
	if not is_inside_tree():
		return
	for i in 9:
		var p: Vector3 = pl.pop_at(rng.randi() % pl.size())
		if p.y < GY + 50:
			p.y = g.ground_at(p.x, p.z, GY + 6.0)
		lege(g, "d%d_%d" % [tag, i], ZUFALL[rng.randi() % ZUFALL.size()], p)
	if not g.dark_level:
		_kind(rng)

# Tauschbörse: ein Zweitklässler mit sehr tiefen Taschen. Drei Angebote am Tag.
func _kind(rng: RandomNumberGenerator) -> void:
	var p := platz(g, TAUSCH_ORT)
	if p == Vector3.INF:
		return
	kind = g.make_npc(Extras.KIDS[rng.randi() % Extras.KIDS.size()], p, PI * 0.5, "student")
	kind.look_target = g.filch
	if kind.rig:
		kind.rig.idle_type = "talk"
	kind.set_meta("map_name", "Tauschbörse")
	fr.nodes.append(kind)
	var koffer := HdProps.make("Schultasche", Vector3(0.55, 0, 0.15), 0.6)
	kind.add_child(koffer)
	fr._add({ "pos": p, "r": 1.9, "label": "Tauschbörse", "on_done": _tausch })

func angebote() -> Array:
	# [gibt, will, Anzahl]: was das Kind hat, gegen was es will
	var rng := RandomNumberGenerator.new()
	rng.seed = g.day * 911 + 5
	var gibt := ["spiegel", "zahnrad", "riemen", "schal", "glas", "karte"]
	var will := ["stinkbombe", "frisbee", "jojo", "rakete", "quietsch", "schachtel"]
	var out: Array = []
	for i in 3:
		out.append([gibt.pop_at(rng.randi() % gibt.size()), will.pop_at(rng.randi() % will.size()), 1 if rng.randf() < 0.7 else 2])
	return out

func _tausch() -> void:
	fr._add({ "pos": kind.global_position, "r": 1.9, "label": "Tauschbörse", "on_done": _tausch })
	if not g.ruf.wege.get("tausch_met", false):
		g.ruf.wege["tausch_met"] = true
		await g.say([
			["schueler", "Psst! Mr. Filch! Ich hab gehört, Sie haben da so ein Regal."],
			["filch", "Das ist kein Regal. Das ist BEWEISMATERIAL."],
			["schueler", "Klar. Und ich hab hier Beweismaterial, das Sie noch nicht haben. Tauschen?"],
			["filch", "Unerhört. Unverschämt. … Was hast du denn?"],
		])
	while is_instance_valid(kind):
		var opts: Array = []
		var acts: Array = []
		var i := 0
		for a in angebote():
			var key := "tausch_%d" % i
			i += 1
			if g.day_done.has(key):
				continue
			opts.append("%s  →  du gibst: %s  (hast %d)" % [ARTEN[a[0]][0], name_von(a[1], a[2]), g.art_da(a[1])])
			acts.append([a, key])
		if g.art_da("karte") >= 3 and not g.day_done.has("tausch_karten"):
			opts.append("Drei Schokofrosch-Karten verkaufen (6 Sickel)"); acts.append("karten")
		opts.append("Ich habe dich nie gesehen"); acts.append("zu")
		var c: int = await g.choose("Tauschbörse (inoffiziell)", opts, "[b]Im Regal:[/b] %s\n[i]Getauscht wird, was im Büroregal liegt oder in der Manteltasche steckt.[/i]" % liste(g.arten))
		if c < 0 or (acts[c] is String and acts[c] == "zu"):
			return
		if acts[c] is String:
			g.nimm_art("karte", 3)
			g.day_done["tausch_karten"] = 1
			g.add_sickel(6, "Drei Karten. Eine davon Agrippa. Das Kind weint fast.")
			continue
		var a: Array = acts[c][0]
		if g.art_da(a[1]) < int(a[2]):
			g.ui.toast("Davon hab ich nicht genug.", 1.6)
			continue
		g.nimm_art(a[1], a[2])
		g.add_conf(1, a[0])
		g.day_done[acts[c][1]] = 1
		g.audio.play("pickup", -6.0, 1.2)
		g.ruf.add("schueler", 1.5, "„Filch TAUSCHT?! Und er hat nicht mal geschrien.“")
		g.ui.toast("Getauscht: [b]%s[/b]" % ARTEN[a[0]][0], 1.8)
