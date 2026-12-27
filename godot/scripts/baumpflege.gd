# Baumpflege: Nebenjob an der Peitschenden Weide (freie Zeit, ab Jahr 1, tagsüber). Professor Sprout mag den Baum, der Baum mag niemanden.
# Drei Arbeiten in beliebiger Reihenfolge: 4 verlorene Sachen aus der Schlagweite holen, 3 umgehauene Zaunfelder aufrichten,
# 2 Schrammen am Stamm verbinden (geht nur, solange Mrs. Norris den Knoten gedrückt hat und der Baum stillhält).
class_name Baumpflege
extends Node3D

# [Modell, Größe (längste Seite), Name mit Artikel, Spruch]
const SACHEN := [
	["Schulbesen", 1.5, "Schulbesen", "Nummer elf. Der hatte neulich noch Borsten."], ["Schultasche", 0.42, "Schultasche", "Mit Hausaufgaben. Der Baum hat sie korrigiert."],
	["Fund_Frisbee", 0.32, "Fangzähnige Frisbee", "Sie knurrt noch."], ["Fund_Schal", 0.5, "Schal", "Gryffindor. Natürlich."], ["Angelrute", 1.6, "Angelrute", "Wer ANGELT denn an einem Baum?"],
	["Fund_JoJo", 0.16, "Jo-Jo", "Es schreit. Ich auch gleich."], ["Socke", 0.3, "Socke", "Eine einzelne Socke. Immer eine einzelne."], ["Buch", 0.34, "Buch", "„Bäume, meine Freunde“. Aha."],
	["Stiefel_Alt", 0.36, "Stiefel", "Der Fuß ist raus. Ich hab nachgesehen."]]
const ZAUN := [2.72, 3.14, 3.56]             # Richtung der drei Felder (Schlossseite, um das Schild herum)
const ZR := 9.4
const WUNDEN := [Vector3(-0.35, 1.25, 0.96), Vector3(0.35, 1.05, -0.98)]

var g
var fr
var n_sachen := 0
var n_zaun := 0
var n_wunden := 0
var felder: Array = []             # { n, liegt }
var its: Array = []
var kram: Array = []

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Baumpflege"
	position = Weide.ORT
	if g.grounds == null:
		return
	for a: float in ZAUN:
		var k := Node3D.new()
		add_child(k)
		k.position = Vector3(sin(a + PI / 2) * 0.0 + cos(a) * ZR, 0.0, sin(a) * ZR)
		k.rotation.y = -a                    # Latten längs zum Kreis, x zeigt nach außen
		var z := HdProps.make("Zaunfeld", Vector3.ZERO)
		k.add_child(z)
		for s in [-1.13, 1.13]:
			k.add_child(HdProps.make("Zaunpfosten", Vector3(0, 0, s)))
		felder.append({ "n": k, "liegt": false })

func da() -> bool:
	return g.grounds != null and g.frei() and int(g.chapter) >= 4 and not g.dark_level

func fertig() -> bool:
	return n_sachen >= 4 and n_zaun >= 3 and n_wunden >= 2

func liste() -> Array:
	if g.grounds == null or not g.frei() or int(g.chapter) < 4:
		return []
	var s := "" if not da() or g.day_done.has("baum") else "\nSachen geholt: %d von 4 · Zaunfelder: %d von 3 · Verbände: %d von 2." % [n_sachen, n_zaun, n_wunden]
	return [{ "id": "baum", "title": "Baumpflege an der Peitschenden Weide", "area": "grounds", "status": "done" if g.day_done.has("baum") else "open", "pay": "10 Sickel (täglich), Ansehen bei den Lehrern", "spawn": Callable(),
		"desc": "Tagsüber in den Ländereien. Schüler werfen Sachen nach dem Baum, der Baum wirft zurück. Verlorenes einsammeln, den Zaun aufrichten und den Stamm verbinden. Zum Verbinden muss er stillhalten: Mrs. Norris drückt den Knoten." + s }]

func _weg() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	for k in kram:
		if is_instance_valid(k):
			k.queue_free()
	kram.clear()

func spawn() -> void:
	_weg()
	n_sachen = 0
	n_zaun = 0
	n_wunden = 0
	var heute: bool = da() and not g.day_done.has("baum")
	for f in felder:
		f.liegt = heute
		(f.n as Node3D).rotation.z = -1.42 if heute else 0.0
		(f.n as Node3D).position.y = 0.06 if heute else 0.0
	if not heute:
		return
	var r := RandomNumberGenerator.new()
	r.seed = g.day * 131 + 7
	var wahl: Array = range(SACHEN.size())
	for i in 4:
		var e: Array = SACHEN[wahl.pop_at(r.randi() % wahl.size())]
		var a := TAU * (i + r.randf_range(0.15, 0.7)) / 4.0
		var d := r.randf_range(3.6, 6.2)
		_sache(e, Vector3(cos(a) * d, 0.0, sin(a) * d), r.randf() * TAU)
	for i in 3:
		_feld(i)
	for i in 2:
		_wunde(i)

func _it(o: Dictionary) -> void:
	o["extra"] = true
	its.append(g.add_interact(o))

func _sache(e: Array, p: Vector3, yaw: float) -> void:
	var o := HdProps.make(e[0], Vector3.ZERO, yaw)
	add_child(o)
	var s: Vector3 = HdProps.size(e[0])
	var k: float = float(e[1]) / maxf(0.01, maxf(s.x, maxf(s.y, s.z)))
	o.scale = Vector3.ONE * k
	if s.y > maxf(s.x, s.z) * 1.6:            # steht im Modell: hinlegen
		o.rotation = Vector3(PI / 2, yaw, 0)
		p.y += 0.5 * k * minf(s.x, s.z)
	o.position = p + Vector3(0, 0.02, 0)
	kram.append(o)
	_it({ "pos": Weide.ORT + Vector3(p.x, 0, p.z), "r": 1.3, "who": "filch", "hold": 0.4, "sound": "pickup", "label": "%s aufheben" % e[2], "on_done": func():
		o.queue_free()
		n_sachen += 1
		g.bubble(g.filch, e[3], 2.6, 2.25)
		_stand("Sachen", n_sachen, 4) })

func _feld(i: int) -> void:
	var k: Node3D = felder[i].n
	var aussen := Weide.ORT + k.position * 1.08
	_it({ "pos": Vector3(aussen.x, Weide.ORT.y, aussen.z), "r": 1.6, "who": "filch", "hold": 1.6, "anim": "tinker", "sound": "clank", "label": "Zaunfeld aufrichten und festhämmern", "on_done": func():
		felder[i].liegt = false
		var tw := k.create_tween()
		tw.set_parallel(true)
		tw.tween_property(k, "rotation:z", 0.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(k, "position:y", 0.0, 0.5)
		g.audio.play("clank", -4.0, 0.9)
		n_zaun += 1
		g.bubble(g.filch, ["Steht. Bis morgen.", "Der Zaun hält keine Schüler ab. Aber er gibt mir recht.", "Drei Nägel. Einer davon gerade."][mini(n_zaun - 1, 2)], 2.4, 2.25)
		_stand("Zaunfelder", n_zaun, 3) })

func _wunde(i: int) -> void:
	var p: Vector3 = WUNDEN[i]
	var hin := Vector3(p.x, 0, p.z).normalized() * 1.75
	_it({ "pos": Weide.ORT + hin, "r": 1.3, "who": "filch", "hold": 1.4, "anim": "tinker", "sound": "paper", "label": "Schramme verbinden", "on_done": func():
		_verband(p)
		n_wunden += 1
		g.audio.play("whoosh", -12.0, 1.4)
		g.bubble(g.filch, ["Halt still. … Er HÄLT still. Das ist ja unheimlich.", "Fertig. Und jetzt weg, bevor er sich bedankt."][n_wunden - 1], 2.6, 2.25)
		_stand("Verbände", n_wunden, 2),
		"cond": func(): return g.grounds.weide.ruhe_t > 0.3 })

# Leinenbinde schräg um den Stamm: tastet die Rinde ab und liegt an, drei Lagen übereinander, Ende hängt herunter
const RY := 0.06                  # Höhenschritt der Abtastung
const RN := 72
static var _rinde: Array = []      # je Höhe: Außenradius des Stamms in 72 Richtungen
func _abtasten() -> void:
	for i in 60:
		var z := PackedFloat32Array()
		z.resize(RN)
		_rinde.append(z)
	var me := HdProps.mesh("Weide_Stamm")
	for f in me.get_surface_count():
		for v: Vector3 in me.surface_get_arrays(f)[Mesh.ARRAY_VERTEX]:
			var r := Vector2(v.x, v.z).length()
			var y := int(v.y / RY)
			if y < 0 or y >= 60 or r > 2.4:
				continue
			var k := int(fposmod(atan2(v.x, v.z) + 0.6, TAU) / TAU * RN) % RN        # der Stamm steht um 0,6 gedreht
			_rinde[y][k] = maxf(_rinde[y][k], r)
	for y in 60:                                          # Lücken: Nachbarn weiterreichen
		for _d in RN:
			var voll := true
			var alt: PackedFloat32Array = _rinde[y].duplicate()
			for k in RN:
				if alt[k] <= 0.0:
					_rinde[y][k] = maxf(alt[(k + 1) % RN], alt[(k + RN - 1) % RN])
					voll = false
			if voll:
				break

func _tast(a: float, y: float) -> float:
	if _rinde.is_empty():
		_abtasten()
	var k := int(fposmod(a, TAU) / TAU * RN) % RN
	var yy := clampi(int(y / RY), 0, 58)
	var r := maxf(_rinde[yy][k], _rinde[yy + 1][k])
	return r if r > 0.2 else 0.9

func _verband(p: Vector3) -> void:
	const N := 72
	const LAGEN := [[-0.17, 0.05, 0.03], [0.17, -0.05, 0.035], [0.0, 0.07, 0.055]]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for l in LAGEN:
		var r: Array = []
		for q in 5:                                                # Querschnitt: 5 Punkte über die Breite
			var z: Array = []
			for k in N:
				var a := float(k) / N * TAU
				z.append(_tast(a, p.y + l[0] + l[1] * sin(a + l[0] * 9.0) + (q - 2) * 0.045))
			for _d in 3:                                           # straff: über Rillen gespannt
				var z2 := z.duplicate()
				for k in N:
					z2[k] = maxf(z[k], (z[(k + N - 1) % N] + z[(k + 1) % N]) * 0.5)
				z = z2
			r.append(z)
		for k in N + 1:
			for q in 5:
				var a := float(k) / N * TAU
				var rad: float = r[q][k % N] + l[2] - (0.018 if q in [0, 4] else 0.0)
				st.set_uv(Vector2(a, q * 0.045) * 1.0)
				st.add_vertex(Vector3(sin(a) * rad, p.y + l[0] + l[1] * sin(a + l[0] * 9.0) + (q - 2) * 0.045, cos(a) * rad))
	var b := 0
	for l in LAGEN:
		for k in N:
			for q in 4:
				var i := b + k * 5 + q
				for w in [i, i + 1, i + 5, i + 1, i + 6, i + 5]:
					st.add_index(w)
		b += (N + 1) * 5
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = HdProps.material("Laken_Weiss")
	add_child(mi)
	kram.append(mi)

func _stand(was: String, n: int, von: int) -> void:
	if not fertig():
		g.ui.toast("%s: %d von %d" % [was, n, von], 1.6)
		return
	g.day_done["baum"] = 1
	var mal: int = int(g.ruf.wege.get("baum_n", 0)) + 1
	g.ruf.wege["baum_n"] = mal
	g.audio.play("success")
	g.add_sickel(10, "Baumpflege")
	g.add_ansehen(1.5, "Professor Sprout ist gerührt. Der Baum nicht")
	await g.wait(2.8)                       # erst Filchs Bemerkung ausreden lassen
	if mal == 1:
		g.ui.toast("Professor Sprout (von weitem): „Er MAG Sie, Argus! Er hat gar nicht richtig ausgeholt!“", 4.0)
	elif mal == 5:
		g.ui.toast("Die Weide tippt Filch auf die Schulter. Ganz sanft. Er liegt trotzdem im Gras.", 4.0)
