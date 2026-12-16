# Die Verschwörung: Jemand sägt heimlich an Hogwarts. Filch, der Einzige, der jede Säule kennt, kommt dahinter.
#  0  Riss in der Korridorwand (tags, ab Tag 5) → reparieren, Notiz finden
#  1  Mrs. Norris nimmt die Fährte auf (Pfotenspuren) → Brief hinter der Rüstung
#  2  Nachts auf der Lauer liegen: Lucius Malfoy beim Sägen beobachten (schleichen, Laterne aus, nicht erwischen lassen)
#  3  Schreibtisch: Beweise an Dumbledore, Lucius erpressen oder an den Tagespropheten
#  4  erledigt
class_name Verschwoerung
extends Node

const CRACK := Vector3(-3.25, 0, -42.0)
const TRAIL := [Vector3(-1.2, 0, -39.0), Vector3(1.6, 0, -35.5), Vector3(-0.6, 0, -32.5)]
const STASH := Vector3(-2.5, 0, -30.8)            # hinter der Rüstung an der Westwand
const SAW_AT := Vector3(2.55, 0, -40.0)          # Lucius sägt an der Ostwand
const WATCH_NEED := 10.0

var g
var fr
var lucius: Npc
var watch := 0.0
var _turn_t := 0.0
var looking := false
var _spotted := false
var _saw_t := 0.0

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Verschwoerung"

func stage() -> int:
	return int(g.ruf.wege.get("vs", 0))

func _set_stage(s: int) -> void:
	g.ruf.wege["vs"] = s
	g.ruf.wege["vs_day"] = g.day

func spawn() -> void:
	lucius = null
	watch = 0.0
	_spotted = false
	if int(g.chapter) < 3 or g.day < 5:
		return
	match stage():
		0:
			if g.dark_level:
				return
			_crack()
			if not g.ruf.wege.get("vs_hint", false):
				g.ruf.wege["vs_hint"] = true
				g.ui.tip("Im [b]Korridor[/b] rieselt Putz von der Wand. Seltsam. Das war gestern noch nicht da.", 4.5)
		1:
			_trail()
		2:
			if g.dark_level and int(g.ruf.wege.get("vs_fail", -1)) != g.day:
				_spawn_lucius()

# ---------- 0: der Riss ----------
func _crack() -> void:
	var n := Node3D.new()
	g.lnode(n)
	fr.nodes.append(n)
	n.global_position = CRACK + Vector3(0, 1.2, 0)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.12, 0.1, 0.09)
	for k in 5:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.05, 0.4 + k * 0.1, 0.07)
		mi.mesh = bm
		mi.material_override = dark
		mi.position = Vector3(0.05, (k - 2) * 0.28, sin(k * 1.7) * 0.12)
		mi.rotation.x = 0.5 * (1 if k % 2 == 0 else -1)
		n.add_child(mi)
	var dust := StandardMaterial3D.new()
	dust.albedo_color = Color(0.75, 0.72, 0.66)
	var pile := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.05; cm.bottom_radius = 0.3; cm.height = 0.08
	pile.mesh = cm
	pile.material_override = dust
	pile.position = Vector3(0.25, -1.16, 0)
	n.add_child(pile)
	fr._add({ "pos": CRACK + Vector3(0.75, 0, 0), "r": 1.4, "hold": 2.2, "anim": "tinker", "sound": "clank", "label": "Riss in der Wand untersuchen",
		"on_done": func():
			if is_instance_valid(n):
				n.queue_free()
			_set_stage(1)
			await g.say([
				["filch", "Das ist kein Riss. Das ist ein SCHNITT. Jemand hat an der Wand gesägt. An MEINER Wand."],
				["filch", "Und was ist das? Ein Zettel …"],
			])
			await g.ui.show_card("Zettel im Mauerwerk", "„Säule 3 von 12 – erledigt.“",
				"Unterschrift: ein verschnörkeltes [b]L[/b]. Das Papier riecht nach teurem Haaröl.\n\n[i]Mrs. Norris schnuppert schon. Mit ihr der Spur folgen![/i]", 4.5)
			g.add_ansehen(1.0, "Wand geflickt")
			_trail() })

# ---------- 1: die Fährte ----------
func _trail() -> void:
	var step := int(g.ruf.wege.get("vs_trail", 0))
	var pts: Array = TRAIL + [STASH]
	if step >= pts.size():
		return
	var p: Vector3 = pts[step]
	var n := Node3D.new()
	g.lnode(n)
	fr.nodes.append(n)
	n.global_position = p + Vector3(0, 0.02, 0)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.6, 0.9, 1.0, 0.7)
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.emission_enabled = true
	glow.emission = Color(0.5, 0.85, 1.0)
	glow.emission_energy_multiplier = 1.2
	for k in 4:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.07; cm.bottom_radius = 0.07; cm.height = 0.01; cm.radial_segments = 8
		mi.mesh = cm
		mi.material_override = glow
		mi.scale = Vector3(1.0, 1.0, 1.4)
		mi.position = Vector3((0.12 if k % 2 == 0 else -0.12), 0, -0.35 * k)
		n.add_child(mi)
	var last := step == pts.size() - 1
	fr._add({ "pos": p, "r": 1.3, "who": "cat", "hold": 1.2 if last else 0.6,
		"label": "Hinter der Rüstung kratzen" if last else "Fährte aufnehmen (Haaröl …)",
		"on_done": func():
			if is_instance_valid(n):
				n.queue_free()
			g.audio.play("meow", -6.0)
			g.ruf.wege["vs_trail"] = step + 1
			if last:
				_set_stage(2)
				g.add_item("vs_brief", 1)
				g.audio.play("pickup", -4.0, 0.8)
				await g.ui.show_card("Mrs. Norris findet einen Brief", "„Malfoy & Partner – Immobilien seit 1066“",
					"„Sobald das Schloss als [b]baufällig[/b] gilt, kauft der Schulrat es für eine Galleone zurück.\nGeplant: Parkhaus für 4000 Besen, Wellness-Tempel, Rabattmarkt.\nWeiter sägen. Nachts. – L.M.“\n\n[i]Ein Brief ist kein Beweis. Ihn auf frischer Tat erwischen – nachts, im Korridor.[/i]", 6.0)
			else:
				_trail() })

# ---------- 2: auf der Lauer ----------
func _spawn_lucius() -> void:
	lucius = g.make_npc("g_lucius_malfoy", SAW_AT + Vector3(0, 0.05, 0), PI / 2, "adult")
	fr.nodes.append(lucius)
	lucius.face_point(SAW_AT + Vector3(2.0, 0, 0))
	if lucius.rig:
		lucius.rig.tinker = true
	watch = 0.0
	looking = false
	_turn_t = randf_range(5.0, 8.0)
	g.ui.tip("Aus dem Korridor kommt ein leises [b]Sägen[/b] … Laterne aus ([b]L[/b]), schleichen ([b]C[/b]) und beobachten.", 5.0)

func _process(dt: float) -> void:
	if g == null or g.state != "play" or lucius == null or not is_instance_valid(lucius) or _spotted:
		return
	var fp: Vector3 = g.filch.global_position
	var d: float = Vector2(fp.x - SAW_AT.x, fp.z - SAW_AT.z).length()
	_saw_t -= dt
	if _saw_t <= 0.0 and not looking and d < 30.0:
		_saw_t = 1.4
		g.audio.play("clank", -14.0 - d * 0.5, 0.5)
	if absf(fp.y - SAW_AT.y) > 3.0:
		return
	_turn_t -= dt
	if _turn_t <= 0.0:
		looking = not looking
		_turn_t = randf_range(2.0, 3.0) if looking else randf_range(5.0, 8.0)
		if looking:
			lucius.face_point(fp)
			if lucius.rig:
				lucius.rig.tinker = false
			lucius.say_bubble(["Hm? War da was?", "Wer ist da?", "Draco? Bist du das schon wieder?", "… nur eine Ratte."].pick_random(), 1.8)
		else:
			lucius.face_point(SAW_AT + Vector3(2.0, 0, 0))
			if lucius.rig:
				lucius.rig.tinker = true
	var hidden: bool = g.filch.sneaking and g.filch.lantern_mode != 0
	if looking and d < 12.0 and (not hidden or d < 4.0):
		_caught()
		return
	if d < 9.0 and not looking:
		watch += dt
		if g.active == g.filch:
			g.ui.set_objective("Lucius Malfoy beobachten: [b]%d%%[/b] (nicht erwischen lassen!)" % int(watch / WATCH_NEED * 100.0))
		if watch >= WATCH_NEED:
			_seen_enough()

func _caught() -> void:
	_spotted = true
	g.ui.set_objective("")
	lucius.face_point(g.filch.global_position)
	if lucius.rig:
		lucius.rig.tinker = false
	g.ruf.wege["vs_fail"] = g.day
	await g.say([
		["lucius", "FILCH! Ich … prüfe nur die Statik. Im Auftrag des Schulrats. Selbstverständlich."],
		["filch", "Um Mitternacht? Mit einer SÄGE?"],
		["lucius", "Kutscher, fahre weiter!"],
	])
	_send_away()
	g.ui.toast("Erwischt worden. Morgen Nacht ist er wieder da – dann vorsichtiger: Laterne aus, schleichen, Abstand.", 3.5)

func _seen_enough() -> void:
	_spotted = true
	g.ui.set_objective("")
	_set_stage(3)
	g.audio.play("success")
	await g.say([
		["filch", "(flüstert) Lucius Malfoy. Sägt an der Säule. Höchstpersönlich. Mit Handschuhen aus Drachenleder."],
		["filch", "(flüstert) Das habe ich gesehen, meine Süße. Mit diesen Augen. Das glaubt mir jetzt jeder."],
		["norris", "(ganz leise) Mrrr."],
	])
	g.ui.toast("Beweise beisammen! Am [b]Schreibtisch[/b] entscheiden, was damit passiert.", 3.5)
	lucius.say_bubble("So. Säule 4. Fertig für heute.", 2.0)
	await g.wait(2.0)
	_send_away()

func _send_away() -> void:
	if lucius == null or not is_instance_valid(lucius):
		return
	var l := lucius
	lucius = null
	if l.rig:
		l.rig.tinker = false
	l.go([SAW_AT + Vector3(0, 0, 12.0), SAW_AT + Vector3(0, 0, 18.0)], 2.2)
	await g.wait(6.0)
	if is_instance_valid(l):
		l.queue_free()

# ---------- 3: Entscheidung am Schreibtisch (aus Rettung._desk) ----------
func desk_option() -> bool:
	return stage() == 3

func decide() -> void:
	var c: int = await g.choose("Die Verschwörung: Was tun mit den Beweisen?", [
		"Zu Dumbledore – Hogwarts retten, ganz offiziell",
		"Lucius erpressen – er soll für die Katze stimmen (riskant)",
		"An den Tagespropheten verkaufen – Geld und Schlagzeilen",
	], "Ein Brief von Malfoy & Partner und Filchs Beobachtung: Lucius sägt nachts an den Säulen, damit das Schloss als baufällig gilt.")
	if c < 0:
		return
	_set_stage(4)
	g.items.erase("vs_brief")
	match c:
		0:
			g.ruf.wege["vs_res"] = "dumbledore"
			await g.say([
				["dumbledore", "Ein Parkhaus. Für Besen. In Hogwarts."],
				["dumbledore", "Argus, Sie haben dieser Schule heute einen größeren Dienst erwiesen als jeder Vertrauensschüler in hundert Jahren."],
				["filch", "Ich hab nur meine Wände gezählt, Professor."],
				["dumbledore", "Lucius wird beim Schulrat einiges zu erklären haben. Und für Mrs. Norris lege ich ein besonders gutes Wort ein."],
			])
			g.ruf.add_rescue(22, "Verschwörung aufgedeckt – Dumbledore ist Ihnen etwas schuldig")
			g.add_ansehen(8.0, "Der Hausmeister hat Hogwarts gerettet")
		1:
			g.ruf.wege["vs_res"] = "erpressung"
			await g.say([
				["filch", "Mr. Malfoy. Ich habe da einen Brief. Und sehr gute Augen."],
				["lucius", "… Was wollen Sie, Squib?"],
				["filch", "Eine Stimme. Für die Katze. Und Sie sägen nie wieder an meinen Säulen."],
				["lucius", "Das werden Sie bereuen, Filch. Irgendwann."],
			])
			g.ruf.add_rescue(30, "Lucius Malfoy erpresst – er stimmt für die Katze")
			g.ruf.add("unterwelt", 10.0, "Den reichsten Mann im Schulrat erpresst")
			if randf() < 0.35:
				g.ruf.next_check = g.day + 1
				g.ui.toast("Lucius rächt sich: Morgen kommt eine [b]Überprüfung[/b]. Unangekündigt. Natürlich.", 3.5)
		2:
			g.ruf.wege["vs_res"] = "prophet"
			await g.ui.show_card("Tagesprophet", "„HAUSMEISTER RETTET HOGWARTS!“",
				"„Squib deckt Säge-Skandal auf – Malfoy: ‚Ich habe nur die Statik geprüft‘“\nDarunter ein Foto von Filch. Er sieht aus, als hätte er in eine Zitrone gebissen. Er lächelt.", 5.0)
			g.add_sickel(40, "Honorar vom Tagespropheten")
			g.ruf.add("schueler", 8.0, "„Filch war in der ZEITUNG!“")
			g.ruf.add_rescue(12, "Säge-Skandal im Tagespropheten – der Schulrat steht blöd da")
