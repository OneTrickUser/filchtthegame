# Schlossgeister bei Nacht (freies Spiel): der Fast Kopflose Nick im Korridor, der Dicke Mönch im Hof. Sie tun nichts. Sie reden nur.
class_name Geister
extends Node3D

const NICK := [
	[["nick", "Ah, Mr. Filch! Eine kühle Nacht."], ["filch", "Du merkst doch gar keine Kälte."], ["nick", "Nein. Aber man will ja höflich sein."]],
	[["nick", "Fünfundvierzig Hiebe. Mit einer STUMPFEN Axt!"], ["filch", "Schlechtes Werkzeug."], ["nick", "ENDLICH sagt es mal jemand!"], ["filch", "Man schleift das VORHER ab. Mit Wasserstein. Drei Minuten."]],
	[["nick", "Die Jagd der Kopflosen hat mich wieder abgelehnt. Ein Zentimeter Haut! EIN Zentimeter!"], ["filch", "Mich hat der Zaubererverband abgelehnt."], ["nick", "Weswegen?"], ["filch", "… Auch so was Kleines."]],
	[["filch", "Durch MEINE Wand geht hier keiner ohne Schuhe abtreten."], ["nick", "Ich schwebe, Mr. Filch."], ["filch", "Dann tritt den NEBEL ab."]],
	[["nick", "Möchten Sie es einmal sehen? Die meisten möchten."], ["filch", "Was sehen?"], ["nick", "#kopf"], ["filch", "… Das gehört GENÄHT."], ["nick", "Sie sind der Erste, der etwas Praktisches vorschlägt."]]]
const MOENCH := [
	[["moench", "Vergeben und vergessen, sage ich immer!"], ["filch", "Ich vergesse nichts. Ich hab KARTEIKARTEN."]],
	[["moench", "Welch herrliche Nacht! Riechen Sie das?"], ["filch", "Das ist der Abfluss."], ["moench", "Ich rieche ja nichts mehr. Ich hatte auf Rosen gehofft."]],
	[["moench", "Wir haben Peeves noch eine Chance gegeben."], ["filch", "Die wievielte?"], ["moench", "Ach, wer zählt denn so was!"], ["filch", "ICH. Vierhundertneun."]],
	[["moench", "Als ich noch lebte, war ich Küchenmeister. Ein Kaninchen! Aus einem Kelch! Darum hat man mich hingerichtet."], ["filch", "Wegen eines Kaninchens?"], ["moench", "Es war ein sehr schönes Kaninchen."]],
	[["moench", "Sie sollten mehr lächeln, Bruder Filch."], ["filch", "Das WAR gerade eins."], ["moench", "… Oh."]]]

var g
var fr
var da: Array = []        # { id, npc, geist, wege, i, warte, it }
var kopf: KopfAb

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Geister"

func buch() -> Dictionary:
	if not g.ruf.wege.has("geister"):
		g.ruf.wege["geister"] = { "nick": 0, "moench": 0 }
	return g.ruf.wege["geister"]

func spawn() -> void:
	for d in da:
		g.remove_interact(d.it)
		if is_instance_valid(d.npc):
			d.npc.queue_free()
	da.clear()
	kopf = null
	if g.castle == null or not g.story_done or not g.dark_level:
		return
	_geist("nick", "Der Fast Kopflose Nick", [Vector3(1.9, 0, -28), Vector3(-1.9, 0, -36), Vector3(1.6, 0, -47), Vector3(-1.7, 0, -55), Vector3(-1.2, 0, -41)])
	_geist("moench", "Der Dicke Mönch", [Vector3(-7.5, 0, 6), Vector3(-9.0, 0, -6), Vector3(-5.5, 0, -14), Vector3(-10.5, 0, -1)])

func _geist(id: String, nm: String, wege: Array) -> void:
	var n: Npc = g.make_npc("geist_" + id, wege[0], 0.0, "teacher")
	n.set_map(nm, false)
	n.look_range = 4.0
	var gs := Gespenst.an(n, 0.26)
	var d := { "id": id, "npc": n, "geist": gs, "wege": wege, "i": 0, "warte": 2.0, "it": null }
	if id == "nick" and n.model.has_meta("skel"):
		kopf = KopfAb.new()
		(n.model.get_meta("skel") as Skeleton3D).add_child(kopf)
	d.it = g.add_interact({ "pos": func(): return n.global_position if is_instance_valid(n) else Vector3(0, -999, 0), "r": 1.9, "who": "filch", "extra": true, "rang": -0.2, "label": "Mit %s reden" % ("Nick" if id == "nick" else "dem Mönch"),
		"cond": func(): return not g.day_done.has("geist_" + id) and not g.ui.dialog_active, "on_done": func(): await _reden(d) })
	da.append(d)

func _reden(d: Dictionary) -> void:
	var id: String = d.id
	g.day_done["geist_" + id] = 1
	var n: Npc = d.npc
	n.path.clear()
	n.face_point(g.filch.global_position)
	if not g.ui.portraits.has(id):
		await g.make_portraits([[id, "res://models/geist_%s.glb" % id, 0.05, 0.24]])
	var b := buch()
	var alle: Array = NICK if id == "nick" else MOENCH
	var i := int(b.get(id, 0))
	b[id] = i + 1
	var teil: Array = []
	for z in alle[i % alle.size()]:
		if z[1] == "#kopf":                                   # Nick klappt den Kopf zur Seite
			await g.say(teil)
			teil = []
			await _klapp()
		else:
			teil.append(z)
	await g.say(teil)
	if kopf:
		kopf.ziel = 0.0
	d.warte = 1.5
	if int(b.nick) > 0 and int(b.moench) > 0 and g.ruf.wege.has("rohr") and int(g.ruf.wege["rohr"].get("red", 0)) > 0:
		g.erfolge.gib("geister")

func _klapp() -> void:
	if kopf == null:
		return
	g.control_lock = true
	g.audio.play("splat", -8.0, 0.7)
	kopf.ziel = 1.0
	await g.get_tree().create_timer(1.3, false).timeout

var _sieh := 0.0
func _process(dt: float) -> void:
	_sieh -= dt
	if _sieh <= 0.0:                                         # es wird Nacht / es wird Tag
		_sieh = 1.0
		if da.is_empty() == (g.story_done and g.dark_level and g.castle != null):
			spawn()
	for d in da:                                              # stehen bleiben, wenn Filch kommt
		if is_instance_valid(d.npc) and not g.day_done.has("geist_" + d.id) and d.npc.global_position.distance_to(g.filch.global_position) < 3.2 and not d.npc.arrived():
			d.npc.path.clear()
			d.warte = 3.0
	for d in da:
		var n: Npc = d.npc
		if not is_instance_valid(n) or g.ui.dialog_active or not n.arrived():
			continue
		d.warte -= dt
		if d.warte <= 0.0:
			d.warte = randf_range(3.0, 8.0)
			d.i = (d.i + 1) % (d.wege as Array).size()
			n.go([d.wege[d.i]], 0.9)

# Der Kopf klappt am Hals zur Seite (ein Zentimeter Haut hält)
class KopfAb extends SkeletonModifier3D:
	var ziel := 0.0
	var k := 0.0
	func _process_modification() -> void:
		var sk := get_skeleton()
		k = move_toward(k, ziel, get_process_delta_time() * 2.4)
		if sk == null or k <= 0.001:
			return
		var i := sk.find_bone("head")
		if i < 0:
			return
		var p := sk.get_bone_global_pose(i)
		var w := smoothstep(0.0, 1.0, k)
		var dreh := Basis(Vector3(0, 0, 1), -1.75 * w)
		var angel := p.origin + Vector3(0.055, -0.01, 0)
		sk.set_bone_global_pose(i, Transform3D(dreh * p.basis, angel + dreh * (p.origin - angel)))
