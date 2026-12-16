# Peeves als Endgegner: Ab Tag 12 klaut Peeves Mrs. Norris' Glöckchen-Halsband und verschanzt sich im Treppenhaus.
# Kampf: Peeves springt zwischen Absätzen hin und her und wirft Wasserbomben. Filch muss ihn viermal schnappen
# (hinlaufen + E), bevor die Zeit abläuft. Spuckrohr-Treffer betäuben ihn kurz (keine Wasserbomben).
class_name PeevesBoss
extends Node

const START_DAY := 12
const HITS := 4
const TIME := 240.0
# Schwebepunkte (lokal, y = Boden des Absatzes)
const SPOTS := [
	Vector3(24.0, 15.0, 21.8),   # Nordgalerie (Start)
	Vector3(35.5, 5.0, 4.0),     # Ostabsatz
	Vector3(35.5, 10.0, 15.5),   # Ostbalkon
	Vector3(10.8, 10.0, 2.0),    # Westgalerie
	Vector3(24.0, 7.5, 4.0),     # Südinsel
	Vector3(18.0, 0.0, 14.0),    # unten in der Halle
]
const TAUNTS := ["Hihihi! Komm doch, Filchi!", "Zu langsam, Opa!", "Das Glöckchen klingelt so schön! KLINGELING!", "Fang mich doch, du Squib!", "Peevesy ist UNBESIEGBAR!"]
const OUCH := ["AUA! Na warte!", "Hey! Finger weg!", "Unfair! Du hast ja Arme!", "Das sag ich dem Blutigen Baron!"]

var g
var fr: FreeRoam
var active := false
var hits := 0
var spot := 0
var t_left := 0.0
var throw_t := 0.0
var stun := 0.0
var _it = null
var _prev_obj := ""
var _shown := -1

func setup(game, f: FreeRoam) -> void:
	g = game
	fr = f
	name = "PeevesBoss"

func pv() -> Peeves:
	return fr.uw.pv if fr.uw != null else null

func on_new_day() -> void:
	var w: Dictionary = g.ruf.wege
	if fr.annex == null or w.get("boss_done", false) or w.get("boss_active", false) or g.day < START_DAY:
		return
	w["boss_active"] = true
	await g.ui.show_card("Peeves!", "Das Halsband ist weg!", "Peeves hat Mrs. Norris' Glöckchen-Halsband geklaut und verschanzt sich oben im Treppenhaus (Nordgalerie).", 4.0)
	spawn()

func _w(p: Vector3) -> Vector3:
	return p + Vector3(0, Annex.Y0, 0)

# täglich aus FreeRoam.refresh_day
func spawn() -> void:
	var p := pv()
	if p == null or not g.ruf.wege.get("boss_active", false) or active:
		return
	p.global_position = _w(SPOTS[0]) + Vector3(0, 1.6, 0)
	if g.day_done.has("peeves_boss"):
		return
	fr._add({ "pos": _w(SPOTS[0]) + Vector3(0, 0, -1.2), "r": 2.2, "label": "Peeves stellen: Halsband her!", "on_done": start })

func start() -> void:
	g.day_done["peeves_boss"] = 1
	active = true
	hits = 0
	spot = 0
	t_left = TIME
	throw_t = 3.0
	_prev_obj = g.ui.obj_text.text if g.ui.obj_panel.visible else ""
	await g.say([
		["peeves", "Hihihi! Suchst du DAS hier? *klingeling*"],
		["filch", "Gib das Halsband zurück, du durchsichtiger Rotzlöffel!"],
		["peeves", "Hol's dir doch! Viermal fangen, dann vielleicht! HIHIHI!"],
	])
	g.ui.set_objective("Peeves fangen: %d / %d" % [hits, HITS])
	_make_it()

func _make_it() -> void:
	_it = g.add_interact({ "pos": func(): return _w(SPOTS[spot]), "r": 2.4, "label": "Peeves schnappen!", "extra": true, "on_done": _caught })

func _caught() -> void:
	_it = null
	if not active:
		return
	hits += 1
	g.audio.play("splat", -4.0, 1.3)
	g.cam_shake = 0.3
	var p := pv()
	if hits >= HITS:
		await _win()
		return
	g.bubble(p, OUCH.pick_random(), 1.8, 1.2)
	g.ui.set_objective("Peeves fangen: %d / %d" % [hits, HITS])
	var nxt := spot
	while nxt == spot:
		nxt = randi() % SPOTS.size()
	spot = nxt
	var tw := p.create_tween()
	tw.tween_property(p, "global_position", _w(SPOTS[spot]) + Vector3(0, 1.6, 0), 1.3).set_trans(Tween.TRANS_SINE)
	await tw.finished
	if active:
		g.bubble(p, TAUNTS.pick_random(), 2.0, 1.2)
		_make_it()

func stun_hit() -> bool:
	if not active:
		return false
	stun = 5.0
	g.bubble(pv(), "*blinzel* … Bohnen? BOHNEN?! Igitt, Popel-Geschmack!", 2.0, 1.2)
	return true

func _process(dt: float) -> void:
	if not active or g.state != "play" or g.ui.dialog_active:
		return
	var p := pv()
	if p == null:
		return
	t_left -= dt
	stun -= dt
	throw_t -= dt
	if int(t_left) != _shown:
		_shown = int(t_left)
		g.ui.set_objective("Peeves fangen: %d / %d  ·  noch %d s" % [hits, HITS, maxi(0, _shown)])
	if t_left <= 0.0:
		_lose()
		return
	if throw_t <= 0.0 and stun <= 0.0 and g.filch.global_position.distance_to(p.global_position) < 20.0:
		throw_t = randf_range(3.5, 5.5)
		_throw()

func _throw() -> void:
	var p := pv()
	var target: Vector3 = g.filch.global_position
	var b := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.14; sm.height = 0.26
	b.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.4, 0.65, 1.0, 0.75)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	b.material_override = mat
	g.lnode(b)
	b.global_position = p.global_position + Vector3(0, 0.6, 0)
	g.audio.play("whoosh", -8.0, 1.4)
	if randf() < 0.4:
		g.bubble(p, ["WASSERBOMBE!", "Platsch-Zeit!", "Duschen, Filchi!"].pick_random(), 1.4, 1.2)
	var tw := b.create_tween()
	tw.tween_property(b, "global_position", target + Vector3(0, 0.4, 0), 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	b.queue_free()
	if not active:
		return
	g.audio.play("splat", -4.0, 0.9)
	var d: Vector3 = g.filch.global_position - target
	d.y = 0.0
	if d.length() < 1.3 and absf(g.filch.global_position.y - target.y) < 1.5:
		g.stamina = maxf(0.0, g.stamina - 0.3)
		g.bubble(g.filch, ["IGITT! Wasser!", "Mein MANTEL!", "Du kleiner …!"].pick_random(), 1.6, 2.25)

func _cleanup() -> void:
	active = false
	if _it != null:
		g.remove_interact(_it)
		_it = null
	g.ui.set_objective(_prev_obj)

func _lose() -> void:
	_cleanup()
	var p := pv()
	g.bubble(p, "HIHIHI! Zu langsam! Morgen vielleicht, Opa!", 2.5, 1.2)
	var tw := p.create_tween()
	tw.tween_property(p, "global_position", _w(SPOTS[0]) + Vector3(0, 1.6, 0), 1.5)
	g.ui.toast("Peeves hat das Halsband noch. Morgen nochmal versuchen (im Treppenhaus, Nordgalerie).", 3.0)

func _win() -> void:
	_cleanup()
	var w: Dictionary = g.ruf.wege
	w["boss_active"] = false
	w["boss_done"] = true
	g.perks["halsband"] = true
	await g.say([
		["peeves", "AUA! Schon gut, schon gut! Hier, dein blödes Glöckchen!"],
		["filch", "Und jetzt verschwinde. Und wehe, du kommst Mrs. Norris noch mal zu nahe."],
		["peeves", "… Respekt, Filchi. Ein bisschen. Ganz klein bisschen. HIHI!"],
	])
	g.audio.play("success")
	await g.ui.show_card("Peeves besiegt!", "Das Halsband ist zurück", "Mrs. Norris klingelt wieder. Das ganze Schloss hat's mitbekommen.", 3.5)
	g.ruf.add_rescue(10, "Peeves besiegt – Mrs. Norris' Halsband zurückerobert")
	g.add_ansehen(5.0, "Der Hausmeister hat Peeves besiegt!")
	g.ruf.add("schueler", 3.0, "„Hast du gehört? Filch hat PEEVES fertiggemacht!“")
	g.ruf.peeves = maxf(g.ruf.peeves, 30.0)
	g.add_item("poltergeist_schleim", 1)
	g.ui.toast("+1 Poltergeist-Schleim – Zutat für den dritten Schulrat-Trank!", 3.0)
	if fr.kk:
		fr.kk.setup_brew()
	var p := pv()
	var tw := p.create_tween()
	tw.tween_property(p, "global_position", fr.uw.PEEVES_POS + Vector3(0, Annex.Y0, 0), 2.0)
