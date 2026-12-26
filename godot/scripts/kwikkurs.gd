# Kwikzauber, die Fortsetzung (freies Spiel ab Jahr 2): Der Fernkurs hat zehn Lektionen, drei davon kennt man aus Kapitel 5.
# Jeden Tag eine weitere am Schreibtisch im Büro. Keine klappt. Fast keine.
class_name Kwikkurs
extends Node

const Y0 := Annex.Y0
const PLATZ := Vector3(0.3, Y0, -62.4)
const TISCH := Y0 + 0.823
# [Titel, Schwünge, Stufe, was passiert, Filch dazu]
const LEKTIONEN := [
	["Lektion 4: Schlösser öffnen", 6, 0, "Ein Schloss springt auf. Nicht die Tür. Die Handschellen an der Wand, seit 1974 verklemmt.", "Die hab ich GESUCHT!"],
	["Lektion 5: Dinge herbeirufen (ein Mopp)", 7, 1, "Der Mopp kommt nicht. Eine Socke kommt. Von irgendwo. Sie ist feucht.", "Das ist NICHT meine. … Die ist wärmer als meine."],
	["Lektion 6: Den Gegner entwaffnen", 7, 1, "Der Zauberstab fliegt Filch aus der Hand. Streng genommen hat es funktioniert.", "Ich hab GEWONNEN! Gegen MICH!"],
	["Lektion 7: Eine Tasse in eine Maus verwandeln", 8, 2, "Es ist noch eine Tasse. Aber sie hat jetzt eine Meinung.", "Komm zurück! Du bist GESCHIRR!"],
	["Lektion 8: Feuer machen", 8, 2, "Es qualmt! Es ist Filchs Augenbraue.", "Die wächst nach. Die andere ist auch nachgewachsen."],
	["Lektion 9: Gedanken lesen (Haustiere)", 9, 2, "Filch sieht tief in die Gedanken der Katze. Dort steht in großen Buchstaben: FISCH.", "Das hätt ich auch ohne Zauberstab gewusst. … Ich hol dir welchen."],
	["Lektion 10: Abschlussprüfung. Licht machen", 11, 2, "Nichts. Nicht mal dunkler wird es.", "…"]]

var g
var fr
var it := {}
var heft: Node3D
var _laeuft := false

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Kwikkurs"

func stand() -> int:
	return int(g.ruf.wege.get("kwik_l", 0))

func _da() -> bool:
	return int(g.chapter) >= 5 and g.story_done and fr.annex != null and not g.dark_level

func spawn() -> void:
	if not it.is_empty():
		g.remove_interact(it)
		it = {}
	if is_instance_valid(heft):
		heft.queue_free()
	if not _da() or stand() >= LEKTIONEN.size():
		return
	heft = fr.annex.pr("Kwikzauber", Vector3(-1.32, 0.823, -63.62), -0.35)
	it = g.add_interact({ "pos": Vector3(-1.5, Y0, -62.8), "r": 1.15, "who": "filch", "extra": true, "immer": true, "label": "Kwikzauber üben",
		"cond": func(): return not _laeuft and not g.day_done.has("kwik"), "on_done": _lektion })

func liste() -> Array:
	if not _da():
		return []
	var n := stand()
	if n >= LEKTIONEN.size():
		return []
	return [{ "id": "kwik", "title": "Kwikzauber, heimlich", "area": "annex", "status": "open", "pay": "vielleicht ein Funke",
		"desc": "Der Fernkurs liegt auf dem Schreibtisch im Büro. Bezahlt ist bezahlt. Jeden Tag eine Lektion, Tür zu, kein Wort zu niemandem. Geschafft: %d von 10." % (n + 3), "spawn": Callable() }]

func _lektion() -> void:
	if _laeuft or not g.chapter_ref is Chapter5:
		return
	_laeuft = true
	g.day_done["kwik"] = 1
	var n := stand()
	var l: Array = LEKTIONEN[n]
	var ui = g.ui
	g.control_lock = true
	await ui.fade(1.0, 0.35)
	g.place_actor(g.filch, PLATZ, PI)
	g.place_actor(g.cat, Vector3(1.5, Y0, -62.6), PI)
	g.set_camera_behind(g.filch)
	g.update_camera(1.0)
	var stab := Duel.stab_an(g.filch)
	g.filch.rig.idle_type = "wand"
	g.cine_begin()
	g.cine_shot(Vector3(-1.5, Y0 + 1.7, -65.4), Vector3(0.3, Y0 + 1.25, -62.6), 46.0)
	ui.fade(0.0, 0.5)
	if n == 6:
		await g.say([["filch", "Letzte Lektion. „Schwingen Sie, atmen Sie, GLAUBEN Sie.“"], ["norris", "Mrr."], ["filch", "Ich glaub seit fünfzig Jahren. Also gut."]])
		g.control_lock = true
	var patzer: int = await g.chapter_ref._schwingen(l[0], l[1], l[2])
	if not is_inside_tree():
		return
	await _wirkung(n, stab)
	await ui.say([["erzaehler", l[3]], ["filch", l[4]]])
	g.control_lock = true
	if n == 6:
		await _funke()
	g.cine_end()
	ui.set_objective("")
	if is_instance_valid(stab):
		stab.queue_free()
	if g.filch.rig:
		g.filch.rig.tinker = false
		g.filch.rig.idle_type = ""
	g.ruf.wege["kwik_l"] = n + 1
	g.set_camera_behind(g.filch)
	g.control_lock = false
	_laeuft = false
	if n == 5:
		Zeugnis.plus(g, "katze", 1)
	if patzer == 0 and n < 6:
		g.add_ansehen(1.0, "Fehlerfrei geschwungen. Trotzdem nichts.")
	if n == 6:
		g.erfolge.gib("funke")
		g.ui.toast("Die Laterne braucht ab jetzt deutlich weniger Öl. Keiner weiß, warum.", 4.0)
		spawn()

func _wirkung(n: int, stab: Node3D) -> void:
	var f: Vector3 = g.filch.global_position
	g.audio.play("whoosh", 0.0, 0.85)
	match n:
		0:
			await _warte(0.3)
			g.audio.play("clank", 0.0, 0.8)
			await _warte(0.4)
			g.audio.play("clank", -4.0, 1.1)
		1:
			var so := HdProps.make("Socke", f + Vector3(-3.4, 1.9, 0.6), 0.0, { "scale": 1.3 })
			g.lnode(so)
			var tw := so.create_tween()
			tw.tween_property(so, "global_position", f + Vector3(-0.08, 1.62, -0.16), 0.55).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			tw.parallel().tween_property(so, "rotation", Vector3(1.4, 5.0, 0.4), 0.55)
			await tw.finished
			g.audio.play("splat", -3.0, 1.2)
			var tw2 := so.create_tween()
			tw2.tween_interval(0.5)
			tw2.tween_property(so, "global_position", f + Vector3(-0.35, 0.03, -0.35), 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			tw2.tween_interval(7.0)
			tw2.tween_callback(so.queue_free)
			await _warte(0.7)
		2:
			if is_instance_valid(stab):
				stab.visible = false
			var s := HdProps.make("Zauberstab", f + Vector3(-0.2, 1.3, -0.4))
			g.lnode(s)
			var tw := s.create_tween()
			tw.tween_property(s, "global_position", f + Vector3(-1.4, 2.5, -0.8), 0.35)
			tw.parallel().tween_property(s, "rotation", Vector3(6.0, 2.0, 9.0), 0.35)
			tw.tween_property(s, "global_position", f + Vector3(-1.9, 0.03, 0.2), 0.45).set_ease(Tween.EASE_IN)
			tw.parallel().tween_property(s, "rotation", Vector3(PI / 2, 3.0, 9.0), 0.45)
			tw.tween_interval(8.0)
			tw.tween_callback(s.queue_free)
			await tw.step_finished
			g.audio.play("clank", -2.0, 1.5)
			await _warte(0.5)
		3:
			var ta := HdProps.make("Teetasse", Vector3(0.12, TISCH, -63.75), 0.4)
			g.lnode(ta)
			var tw := ta.create_tween()
			for i in 5:
				var z := Vector3(0.12 - (i + 1) * 0.24, TISCH, -63.75 + (0.10 if i % 2 else -0.06))
				tw.tween_property(ta, "global_position", (ta.global_position if i == 0 else z + Vector3(0.12, 0, 0)).lerp(z, 0.5) + Vector3(0, 0.13, 0), 0.12)
				tw.tween_property(ta, "global_position", z, 0.12)
				tw.tween_callback(func(): g.audio.play("click", -4.0, 1.7))
			tw.tween_interval(6.0)
			tw.tween_callback(ta.queue_free)
			await _warte(1.5)
		4:
			for i in 7:
				var p := Sprite3D.new()
				p.texture = Station.puff_tex()
				p.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				p.pixel_size = 0.22 / p.texture.get_width()
				p.modulate = Color(0.45, 0.43, 0.42, 0.0)
				g.lnode(p)
				p.global_position = f + Vector3(0.05, 1.70, -0.14)
				var tw := p.create_tween()
				tw.tween_interval(i * 0.22)
				tw.tween_property(p, "modulate:a", 0.4, 0.2)
				tw.parallel().tween_property(p, "global_position:y", f.y + 2.5, 1.8)
				tw.parallel().tween_property(p, "scale", Vector3.ONE * 3.2, 1.8)
				tw.tween_property(p, "modulate:a", 0.0, 0.7)
				tw.tween_callback(p.queue_free)
			g.audio.play("zischen", -8.0, 1.2)
			await _warte(1.2)
		5:
			g.cine_shot(Vector3(1.0, Y0 + 0.75, -63.9), Vector3(1.5, Y0 + 0.28, -62.6), 34.0)
			await _warte(1.6)
			g.audio.play("schnurren", -6.0)
			g.cine_shot(Vector3(-1.5, Y0 + 1.7, -65.4), Vector3(0.3, Y0 + 1.25, -62.6), 46.0)
		6:
			await _warte(1.6)

# Die Abschlussprüfung: Er legt den Stab weg und dreht sich um. Und dann …
func _funke() -> void:
	var f: Vector3 = g.filch.global_position
	await g.ui.say([["filch", "Na ja. War ja klar."], ["filch", "Weißt du, meine Süße … die Böden hier sind auch ohne Magie sauber. Jeden Morgen. Seit fünfundzwanzig Jahren."], ["norris", "Mrrr."], ["filch", "Komm. Wir machen Licht. Mit STREICHHÖLZERN."]])
	g.control_lock = true
	for s in g.filch.model.find_children("Zauberstab*", "", true, false):
		s.visible = false
	var ort := Vector3(-0.05, TISCH + 0.012, -63.55)
	var s := HdProps.make("Zauberstab", ort)
	s.rotation = Vector3(PI / 2, 0.9, 0)
	g.lnode(s)
	g.filch.rig.idle_type = ""
	g.filch.yaw = 0.0
	g.cine_shot(ort + Vector3(-0.42, 0.20, -0.62), ort + Vector3(0.05, 0.09, 0.0), 32.0)
	await _warte(1.7)
	# der Funke: erst ein Glimmen an der Spitze, dann steigt er auf und setzt sich auf den Kerzendocht
	var spitze: Vector3 = s.global_transform * Vector3(0, HdProps.mesh("Zauberstab").get_aabb().end.y, 0)
	var k := Node3D.new()
	g.lnode(k)
	k.global_position = spitze
	var sp := Sprite3D.new()
	sp.texture = Station.puff_tex()
	sp.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sp.shaded = false
	sp.pixel_size = 0.075 / sp.texture.get_width()
	sp.modulate = Color(3.2, 2.3, 1.0, 1.0)
	k.add_child(sp)
	var ol := OmniLight3D.new()
	ol.light_color = Color(1.0, 0.82, 0.45)
	ol.omni_range = 2.2
	ol.light_energy = 0.0
	k.add_child(ol)
	k.scale = Vector3.ONE * 0.05
	g.audio.play("harfe", -7.0, 1.2)
	var tw := k.create_tween()
	tw.tween_property(k, "scale", Vector3.ONE, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(ol, "light_energy", 1.6, 0.9)
	tw.tween_interval(0.7)
	tw.tween_property(k, "global_position", spitze + Vector3(0.04, 0.24, -0.02), 1.3).set_trans(Tween.TRANS_SINE)
	tw.tween_interval(0.5)
	tw.tween_property(k, "scale", Vector3.ONE * 0.02, 0.5).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(ol, "light_energy", 0.0, 0.5)
	tw.tween_callback(k.queue_free)
	await _warte(2.6)
	g.audio.play("meow", -4.0, 1.25)
	await _warte(1.5)
	g.cine_shot(Vector3(-1.3, Y0 + 1.6, -60.6), Vector3(0.5, Y0 + 1.1, -62.7), 46.0)
	await g.ui.say([["norris", "MRAU! MRAU!"], ["filch", "Was? Was ist denn? … Da ist nichts. Da war nie was."], ["erzaehler", "Mrs. Norris hat es gesehen. Und Katzen lügen nicht. Sie sagen es nur keinem."]])
	g.control_lock = true
	if is_instance_valid(s):
		s.queue_free()

func _warte(sec: float) -> void:
	await g.get_tree().create_timer(sec if g.dev_mode == "" or DisplayServer.get_name() != "headless" else 0.1).timeout
