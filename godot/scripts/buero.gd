# Ein richtig schickes Büro: Filch kauft nach und nach Einrichtung (Sickel). Jedes Stück hat einen kleinen Nutzen,
# alles zusammen beeindruckt den Inspektor vom Schulrat.
class_name Buero
extends Node

const STUFF := [
	{ "id": "teppich", "name": "Perserteppich (fast echt)", "cost": 8, "info": "Lehrer +2. „Argus, ist das … Geschmack?“" },
	{ "id": "gemaelde", "name": "Ölgemälde „Mrs. Norris im Abendlicht“", "cost": 12, "info": "Schüler +3. Die Augen folgen einem. Wie im Original." },
	{ "id": "sessel", "name": "Ohrensessel mit Katzenkissen", "cost": 15, "info": "Nach dem Schlafen ist die Puste voll und das Humpeln weg." },
	{ "id": "leuchter", "name": "Kronleuchter mit ewigen Kerzen", "cost": 20, "info": "Jeden Morgen +25 % Lampenöl. Kerzen sind abgeschafft – Dumbledore hat's nicht gemerkt." },
]

var g
var fr: FreeRoam
var annex: Annex

func setup(game, f: FreeRoam, an: Annex) -> void:
	g = game
	fr = f
	annex = an
	name = "Buero"
	for s in STUFF:
		if g.perks.has("buero_" + s.id):
			_build(s.id)

func owned() -> int:
	var n := 0
	for s in STUFF:
		if g.perks.has("buero_" + s.id):
			n += 1
	return n

func fancy() -> bool:
	return owned() == STUFF.size()

func menu() -> void:
	while true:
		var opts: Array = []
		var acts: Array = []
		for s in STUFF:
			if not g.perks.has("buero_" + s.id):
				opts.append("%s – %d Sickel" % [s.name, s.cost]); acts.append(s)
		if opts.is_empty():
			g.ui.toast("Das Büro ist fertig. Schicker wird's nicht. (Dumbledores Büro hat trotzdem mehr Gold.)", 2.5)
			return
		var info := "[b]Sickel:[/b] %d\n" % g.sickel
		for s in STUFF:
			if not g.perks.has("buero_" + s.id):
				info += "· [b]%s:[/b] %s\n" % [s.name.split(" (")[0], s.info]
		info += "[i]Alles zusammen beeindruckt den Inspektor vom Schulrat.[/i]"
		var c: int = await g.choose("Büro verschönern", opts, info)
		if c < 0:
			return
		var s: Dictionary = acts[c]
		if g.sickel < int(s.cost):
			g.ui.toast("Zu wenig Sickel.", 1.4)
			continue
		g.add_sickel(-int(s.cost), s.name)
		g.perks["buero_" + s.id] = true
		_build(s.id)
		g.audio.play("clank", -6.0, 0.9)
		match s.id:
			"teppich":
				g.add_ansehen(2.0, "Ein Teppich im Hausmeisterbüro. Die Lehrer sind irritiert. Positiv.")
			"gemaelde":
				g.ruf.add("schueler", 3.0, "„Hast du das Katzenbild beim Filch gesehen? Gruselig. Und irgendwie cool.“")
		if fancy():
			await g.wait(0.6)
			g.perks["buero_schick"] = true
			await g.ui.show_card("Geschafft", "Ein richtig schickes Büro", "Teppich, Kunst, Sessel, Kronleuchter. Der Schulrat wird staunen.", 3.5)
			g.ruf.add_rescue(6, "Schickes Hausmeisterbüro (der Inspektor nickt anerkennend)")
			g.add_ansehen(4.0, "silent")

# Morgens (FreeRoam.sleep_through) – kleine Boni der Einrichtung
func on_wake() -> void:
	if g.perks.has("buero_sessel"):
		g.stamina = 1.0
		g.ruf.hobble = 0.0
	if g.perks.has("buero_leuchter") and not g.dark_level and fr.kk:
		fr.kk.add_oil(25.0, "")

func _build(id: String) -> void:
	if annex == null:
		return
	match id:
		"teppich":
			annex.teppich(Vector3(0.35, 0.012, -62.4), 3.6, 2.4, PI / 2)
		"gemaelde":
			# Rückwand, rechts neben der Fackel
			annex.pr("Bild_Norris", Vector3(2.4, 1.95, -67.0))
		"sessel":
			annex.solid(-2.7, -1.7, -60.5, -59.6, 0.0, 0.45, null)
			annex.pr("Ohrensessel", Vector3(-2.2, 0, -60.0), PI)
		"leuchter":
			annex.pr("Kronleuchter", Vector3(0.0, 3.1, -63.0), 0.3)
			var fl: Array = []
			for k in 6:
				var a := TAU * k / 6.0 - 0.3
				fl.append(Vector3(cos(a) * 0.4, Annex.Y0 + 3.1 - 0.43, -63.0 + sin(a) * 0.4))
			HdProps.flammen(annex, fl, 0.26)
			var l := OmniLight3D.new()
			l.light_color = Color(1.0, 0.82, 0.55)
			l.light_energy = 1.1
			l.omni_range = 7.0
			g.lnode(l)
			l.global_position = Vector3(0.0, Annex.Y0 + 2.6, -63.0)
