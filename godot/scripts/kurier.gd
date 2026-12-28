# „Vier Krüge, keine Fragen“ (ab Jahr 1, sobald der Geheimgang nach Hogsmeade offen ist): Die Lehrer bestellen heimlich Butterbier in den Drei Besen.
# Filch trägt vier volle Krüge auf einem Tablett durchs Schloss. Wer rennt, springt oder scharf abbiegt, verschüttet. Einmal am Tag.
class_name Kurier
extends Node3D

const Y0 := Annex.Y0
# Kennung, Name im Notizbuch, Ort, Wo, Sprüche: voll / halb / leer
const WER := [
	["mcg", "Professor McGonagall", Vector3(280.6, Y0, 1.4), "Klassenflur, Verwandlung", "Stellen Sie es hin, Argus. Das ist Unterrichtsmaterial.", "Ich sehe, einen Teil haben Sie schon verwandelt.", "Ein leerer Krug. Sehr anschaulich. Was lernen wir daraus?"],
	["pom", "Madam Pomfrey", Vector3(9.4, Y0 + 10.0, 14.0), "Treppenhaus, vor dem Krankenflügel", "Nur zum Desinfizieren. Von innen.", "Ein halber Krug? Dann desinfiziere ich eben nur links.", "Den Krug können Sie gleich wieder mitnehmen. Und Ihre Hände WASCHEN!"],
	["snape", "Professor Snape", Vector3(-21.9, Y0, -11.6), "Kerker, ganz hinten im Dunkeln", "… Sie waren nie hier.", "… Sie waren hier. Leider.", "Das. Ist. Glas."],
	["hag", "Hagrid", Vector3.ZERO, "vor seiner Hütte", "RANDVOLL! Argus, du bist 'n Engel! 'n ekliger, aber 'n Engel!", "Da fehlt ja die Hälfte. Hat's wenigstens geschmeckt?", "Is' leer. … Macht nix. Ich sammel die."],
]

var g
var fr
var an: Annex
var its: Array = []
var kram: Array = []
var tablett: Node3D
var pegel: Array = []                  # Füllstand 0…1 je Krug, −1 = abgeliefert
var fuell: Array = []
var schaum: Array = []
var krug: Array = []
var wog := Vector2.ZERO                # Schwappen (Auslenkung) und seine Geschwindigkeit
var wog_v := Vector2.ZERO
var alt_v := Vector3.ZERO
var t := 0.0
var klag_t := 0.0
var text_t := 0.0
var fertig_voll := 0
var lohn := 0
var pfuetze_t := 0.0

func setup(game, f) -> void:
	g = game
	fr = f
	an = f.annex
	name = "Kurier"

func ort(i: int) -> Vector3:
	return Grounds.HUT_DOOR + Vector3(-0.4, 0, -1.8) if WER[i][0] == "hag" else WER[i][2]

func da() -> bool:
	return an != null and int(g.chapter) >= 4 and int(g.chapter) <= 9 and fr.dorf != null

func unterwegs() -> bool:
	return is_instance_valid(tablett)

func zu_haben() -> bool:               # Rosmerta hat etwas abzuholen
	return da() and g.frei() and not g.dark_level and not unterwegs() and not g.day_done.has("krug")

func liste() -> Array:
	if not da() or not g.ruf.wege.get("gang", false):
		return []
	var d := "Vier aus dem Kollegium haben in den [b]Drei Besen[/b] Butterbier bestellt. Heimlich. Rosmerta füllt die Krüge bis zum Rand, und Filch trägt sie durch den Geheimgang ins Schloss. [b]Nicht rennen, nicht springen, nicht scharf abbiegen![/b]\n"
	if unterwegs():
		for i in WER.size():
			d += "\n• [b]%s[/b]: %s" % [WER[i][1], "[color=#3f7d3a]abgeliefert[/color]" if pegel[i] < 0.0 else "%s · noch %d %%" % [WER[i][3], roundi(pegel[i] * 100.0)]]
	return [{ "id": "krug", "title": "Vier Krüge, keine Fragen", "area": "castle", "status": "done" if g.day_done.has("krug") and not unterwegs() else ("zu" if g.dark_level else "open"), "pay": "bis 12 Sickel (täglich)", "desc": d, "spawn": Callable() }]

func ziel() -> Vector3:
	if unterwegs():
		var beste := -1
		for i in WER.size():
			if pegel[i] >= 0.0 and (beste < 0 or an.zone_of(ort(i)) == an.zone_of(g.filch.global_position)):
				beste = i
		if beste >= 0:
			return ort(beste)
	return Dorf.STATUE

func spawn() -> void:                  # neuer Tag: alles weg
	for i in its:
		g.remove_interact(i)
	its.clear()
	for k in kram:
		if is_instance_valid(k):
			k.queue_free()
	kram.clear()
	if unterwegs():
		if g.filch.carried == tablett:
			g.filch.drop_carried()
		tablett.queue_free()
		g.ui.messer_weg()
		g.ui.set_objective("")
	tablett = null

# ---------------- In den Drei Besen ----------------
func abholen() -> void:
	if g.filch.carried != null:
		g.bubble(g.filch, "Ich hab keine Hand frei.", 2.2, 2.25)
		return
	if not g.ruf.wege.has("krug"):
		g.ruf.wege["krug"] = 0
		await g.say([["rosmerta", "Argus! Gut, dass Sie da sind. Vier Krüge, für oben. Schon bezahlt."], ["filch", "Für oben? Für WEN?"], ["rosmerta", "Eine Dame mit Hut, eine Dame mit Haube, ein Herr in Schwarz und ein sehr großer Herr."],
			["filch", "Das KOLLEGIUM trinkt? IM DIENST?"], ["rosmerta", "Es ist Butterbier, Argus. Davon wird höchstens eine Hauselfe betrunken."], ["filch", "Alkohol ist auf dem Schulgelände … was kriege ich dafür?"], ["rosmerta", "Trinkgeld. Pro Krug. Je nachdem, wie viel noch drin ist."]])
	else:
		await g.say([["rosmerta", ["Vier Krüge, wie immer. Und wie immer: Sie waren nie hier.", "Randvoll, Argus. Tragen Sie sie wie ein rohes Ei. Wie VIER rohe Eier.", "Der Herr in Schwarz hat gestern zwei Knuts Trinkgeld geschickt. Rahmen Sie die ein."].pick_random()]])
	tablett = Node3D.new()
	tablett.add_child(HdProps.make("Tablett_Rund", Vector3.ZERO))
	pegel = [1.0, 1.0, 1.0, 1.0]
	fuell.clear()
	schaum.clear()
	krug.clear()
	for i in 4:
		var w := PI / 4.0 + i * PI / 2.0
		var k := HdProps.make("Bierkrug", Vector3(sin(w) * 0.105, 0.002, cos(w) * 0.105), w - PI / 2)
		var f := HdProps.make("Bierkrug_Fuellung", Vector3(0, 0.014, 0))
		var s := HdProps.make("Bierkrug_Schaum", Vector3(0, 0.110, 0))
		k.add_child(f)
		k.add_child(s)
		tablett.add_child(k)
		krug.append(k)
		fuell.append(f)
		schaum.append(s)
	g.filch.carry(tablett, Vector3(0, 1.06, 0.43))
	g.filch.trag_flott = true
	g.filch.set_lantern_mode(2)
	wog = Vector2.ZERO
	wog_v = Vector2.ZERO
	alt_v = g.filch.velocity
	fertig_voll = 0
	lohn = 0
	for i in WER.size():
		its.append(g.add_interact({ "pos": ort(i), "r": 1.6, "who": "filch", "extra": true, "rang": -0.9, "sound": "", "label": "Krug abstellen (%s)" % WER[i][1], "cond": func(): return unterwegs() and pegel[i] >= 0.0, "on_done": func(): _abliefern(i) }))
	g.ui.tip("Vier volle Krüge. [b]Langsam gehen oder schleichen.[/b] Rennen, Springen und scharfe Kurven kosten Bier.", 7.0)
	_anzeige()

func _anzeige() -> void:
	var rest := 0
	var sum := 0.0
	var z := "[b]Butterbier austragen[/b]"
	for i in WER.size():
		if pegel[i] >= 0.0:
			rest += 1
			sum += pegel[i]
			z += "\n[font_size=17]%s: %d %%  ·  %s[/font_size]" % [WER[i][1], roundi(pegel[i] * 100.0), WER[i][3]]
	if rest == 0:
		g.ui.messer_weg()
		return
	g.ui.set_objective(z)
	g.ui.messer("Butterbier", sum / rest, GameUI.ampel(1.0 - sum / rest), 260.0)

func _process(dt: float) -> void:
	if g == null or not unterwegs() or g.state != "play" or dt <= 0.0:
		return
	var f: Actor = g.filch
	if f.carried != tablett:                            # irgendwer hat es ihm aus der Hand genommen
		spawn()
		return
	t += dt
	# Beschleunigung in Filchs Blickrichtung; Sprung und Landung schütteln in beide Richtungen
	var v := f.velocity
	var acc := (v - alt_v) / maxf(dt, 0.008)
	var ruck := absf(v.y - alt_v.y)
	alt_v = v
	if acc.length() > 60.0:
		acc = acc.normalized() * 60.0
	var b := f.model.global_basis.orthonormalized() if f.model else f.global_basis
	var a2 := Vector2(acc.dot(b.x), acc.dot(b.z))
	var tempo := Vector2(v.x, v.z).length()
	# schneller Schritt trifft genau die Schwappfrequenz der Krüge; beim Abspringen und Landen gibt es einen Ruck
	var ruettel: float = maxf(0.0, tempo - 2.9)
	a2 += Vector2(sin(t * 6.8), sin(t * 6.8 + 1.3) * 0.6) * ruettel * 9.0
	if ruck > 2.0:
		wog_v += Vector2(randf_range(-0.5, 0.5), 1.0).normalized() * minf(ruck, 7.0) * 0.12
	wog_v += (-a2 * 0.085 - wog * 46.0 - wog_v * 3.4) * dt
	wog += wog_v * dt
	var hub: float = wog.length()
	var frei: float = 0.026 / g.schwer(0.7, 1.35)              # so weit darf es schwappen, ohne dass etwas überläuft
	var weg := maxf(0.0, hub - frei) * dt * 9.0
	var summe := 0.0
	for i in 4:
		if pegel[i] < 0.0:
			continue
		var luft: float = (1.0 - pegel[i]) * 0.05          # halb leere Krüge schwappen seltener über
		var d := minf(pegel[i], maxf(0.0, weg - luft * dt * 9.0) * (0.85 + 0.1 * i))
		pegel[i] -= d
		summe += d
		var h: float = 0.004 + 0.094 * pegel[i]
		fuell[i].scale = Vector3(1, h, 1)
		schaum[i].position.y = 0.014 + h
		schaum[i].visible = pegel[i] > 0.02
		(schaum[i] as Node3D).rotation = Vector3(-wog.y * 5.0, 0, wog.x * 5.0)
	klag_t -= dt
	pfuetze_t += summe
	if pfuetze_t > 0.05:
		pfuetze_t = 0.0
		g.audio.play("tropf", -8.0, randf_range(0.8, 1.2))
	if summe > 0.0 and klag_t <= 0.0 and pfuetze_t > 0.02:
		klag_t = 7.0
		g.bubble(f, ["Es SCHWAPPT!", "Langsam, Argus. LANGSAM.", "Das wisch ich nachher selber auf. Natürlich.", "Nicht auf den Boden! Der ist FRISCH!"].pick_random(), 2.0, 2.25)
	text_t -= dt
	if text_t <= 0.0 and not g.ui.dialog_active:
		text_t = 0.25
		_anzeige()

func _abliefern(i: int) -> void:
	var p: float = pegel[i]
	pegel[i] = -1.0
	var k: Node3D = krug[i]
	tablett.remove_child(k)
	var hin := ort(i)
	var vor: Vector3 = g.filch.global_position + g.filch.forward() * 0.55
	add_child(k)
	kram.append(k)
	k.global_position = Vector3(vor.x, hin.y + 0.005, vor.z)
	g.audio.play("clank", -10.0, 1.3)
	var stimme := Node3D.new()
	add_child(stimme)
	kram.append(stimme)
	stimme.global_position = hin if WER[i][0] == "snape" else Vector3(vor.x, hin.y, vor.z)      # Snape steht dort selbst
	var st := 0 if p >= 0.7 else (1 if p >= 0.2 else 2)
	g.bubble(stimme, WER[i][4 + st], 3.6, 1.9)
	lohn += [3, 1, 0][st]
	if st == 0:
		fertig_voll += 1
	if pegel.all(func(q): return q < 0.0):
		await g.wait(2.2)
		await _schluss()
	else:
		_anzeige()

func _schluss() -> void:
	if unterwegs():
		if g.filch.carried == tablett:
			g.filch.drop_carried()
		tablett.queue_free()
	tablett = null
	for i in its:
		g.remove_interact(i)
	its.clear()
	g.ui.messer_weg()
	g.ui.set_objective("")
	g.day_done["krug"] = 1
	g.ruf.wege["krug"] = int(g.ruf.wege.get("krug", 0)) + 1
	if fertig_voll == 4:
		await g.say([["filch", "Vier Krüge. Nicht EIN Tropfen."], ["norris", "Mrau."], ["filch", "Gut. Ein Tropfen. Aber den hast DU aufgeleckt."]])
		g.add_ansehen(3.0, "Das Kollegium ist heute auffällig gut gelaunt")
		g.erfolge.gib("krug")
	elif lohn >= 5:
		await g.say([["filch", "Das meiste ist angekommen. Der Rest ist jetzt Bohnerwachs."]])
		g.add_ansehen(1.0, "Das Kollegium drückt ein Auge zu")
	else:
		await g.say([["filch", "Ich hab das Bier durchs ganze Schloss getragen. Und das Schloss hat es getrunken."], ["norris", "Mrr."]])
	if lohn > 0:
		g.add_sickel(lohn, "Trinkgeld")
	g.autosave()
