# Ab und zu schwebt ein Geist quer durchs Bild: aus der einen Wand heraus, durch die andere wieder hinein. Tag und Nacht, überall im Schloss.
class_name GeisterFlug
extends Node3D

const WER := ["nick", "moench", "dame", "baron"]
const SAGT := {
	"nick": ["Verzeihung, Abkürzung!", "Sir Nicholas, wenn ich bitten darf!", "Haben Sie die Jagd der Kopflosen gesehen?", "Beinahe pünktlich!"],
	"moench": ["Friede, Bruder Filch!", "Riecht es hier nach Kaninchen?", "Ist das der Weg zur Küche? Ach, ich nehm die Wand."],
	"dame": ["…", "Sie haben mich nicht gesehen.", "Fragen Sie nicht nach dem Diadem."],
	"baron": ["*Kettenrasseln*", "GEH. MIR. AUS. DEM. WEG.", "Peeves … wo ist Peeves …"],
}
const FILCH := ["Durch die WAND! Und wer macht das wieder sauber?", "Es gibt hier TÜREN! Hunderte!", "Kalt. Immer diese Zugluft.", "Geister. Wenigstens machen die keine Fußabdrücke."]

var g
var fr
var warte := 70.0
var n: Npc
var von := Vector3.ZERO
var nach := Vector3.ZERO
var weg := 0.0
var tempo := 1.5
var geredet := false
var letzter := ""

func setup(game, f) -> void:
	g = game
	fr = f
	name = "GeisterFlug"
	warte = randf_range(60.0, 130.0)

func _process(dt: float) -> void:
	if g == null or g.state != "play":
		return
	if is_instance_valid(n):
		_flug(dt)
		return
	if g.in_cine or g.ui.dialog_active or g.control_lock:
		return
	warte -= dt
	if warte <= 0.0:
		warte = 8.0                          # hier passt es gerade nicht → gleich noch mal versuchen
		starte(WER.filter(func(w): return w != letzter and Leute.has("res://models/geist_%s.glb" % w)).pick_random())

# Sucht vor dem Spieler zwei gegenüberliegende Wände. Ohne Wände (draußen) kein Auftritt.
func bahn() -> Array:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return []
	var a: Vector3 = g.active.global_position
	var vor := -cam.global_basis.z
	vor.y = 0.0
	vor = vor.normalized()
	var quer := vor.cross(Vector3.UP).normalized()
	var space := get_world_3d().direct_space_state
	for abstand in [6.0, 4.5, 8.0]:
		for dreh in [0.0, 0.35, -0.35]:
			var q := quer.rotated(Vector3.UP, dreh)
			var m: Vector3 = a + vor * abstand + Vector3.UP * 1.5
			if not _strahl(space, a + Vector3.UP * 1.5, m).is_empty():
				continue
			var l := _strahl(space, m, m + q * 14.0)
			var r := _strahl(space, m, m - q * 14.0)
			if l.is_empty() or r.is_empty() or absf(l.normal.y) > 0.4 or absf(r.normal.y) > 0.4 or l.position.distance_to(r.position) < 3.0:
				continue
			var y: float = a.y + 0.35
			var p: Vector3 = l.position + q * 1.3
			var z: Vector3 = r.position - q * 1.3
			return [Vector3(p.x, y, p.z), Vector3(z.x, y, z.z)] if randf() < 0.5 else [Vector3(z.x, y, z.z), Vector3(p.x, y, p.z)]
	return []

func _strahl(space: PhysicsDirectSpaceState3D, p: Vector3, z: Vector3) -> Dictionary:
	return space.intersect_ray(PhysicsRayQueryParameters3D.create(p, z, 1))

func starte(wer) -> bool:
	if wer == null:
		return false
	var b := bahn()
	if b.is_empty():
		return false
	von = b[0]; nach = b[1]
	letzter = wer
	n = g.make_npc("geist_" + String(wer), von, 0.0, "teacher")
	n.manual = true
	n.ground = Callable()
	n.look_range = 0.0
	if n.body:
		n.body.collision_layer = 0
	Gespenst.an(n, 0.2)
	n.global_position = von
	n.face(atan2(nach.x - von.x, nach.z - von.z))
	weg = 0.0
	geredet = false
	tempo = 1.25 if wer == "dame" else 1.6
	g.audio.play("whoosh", -24.0, 0.45)
	return true

func _flug(dt: float) -> void:
	var l := von.distance_to(nach)
	weg += dt * tempo
	var k := clampf(weg / l, 0.0, 1.0)
	n.global_position = von.lerp(nach, k) + Vector3.UP * sin(weg * 1.3) * 0.06
	if not geredet and k > 0.4 and not g.ui.dialog_active and not g.in_cine:
		geredet = true
		if randf() < 0.65:
			g.bubble(n, SAGT[letzter].pick_random(), 2.6, 2.3)
			if randf() < 0.5 and g.active == g.filch:
				g.get_tree().create_timer(2.2, false).timeout.connect(func():
					if is_instance_valid(self) and not g.ui.dialog_active and not g.in_cine:
						g.bubble(g.filch, FILCH.pick_random(), 2.6, 2.25))
	if k >= 1.0:
		n.queue_free()
		n = null
		warte = randf_range(110.0, 240.0)
