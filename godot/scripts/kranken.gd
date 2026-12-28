# Krankenflügel (ab dem ersten Schuljahr, tagsüber): Madam Pomfrey, acht Betten, jeden Tag vier andere verhexte Kinder.
# Täglicher Nebenjob „Visite“: Symptom ansehen, Krankenblatt am Bettende lesen, die passende von fünf Arzneien aus dem Schrank holen und geben.
# Falsche Arznei macht es kurz schlimmer und kostet Lohn. Außerdem: sich einmal am Tag verarzten lassen, und ein gestohlener Klositz.
class_name Kranken
extends Node3D

const Y0 := Annex.Y0
const TUER := Vector3(8.7, Y0 + 10.0, 14.0)          # Westgalerie im 1. Stock
const REIN := Vector3(365.5, Y0, -1.7)
const POMF := Vector3(365.5, Y0, -15.6)
const SCHRANK := Vector3(363.0, Y0, -19.0)
const BETTEN := [[361.22, -4.2], [361.22, -7.6], [361.22, -11.0], [361.22, -14.4], [369.78, -4.2], [369.78, -7.6], [369.78, -11.0], [369.78, -14.4]]
const ARZNEI := [
	["Arznei_Pfeffer", "Pfeffertrank", "wärmt von innen, Dampf aus den Ohren ist normal"],
	["Arznei_Schrumpf", "Schrumpftrank", "macht klein, was zu groß geworden ist"],
	["Arznei_Salbe", "Diptam-Salbe", "gegen alles, was juckt, brennt oder blüht"],
	["Arznei_Schlaf", "Trank für traumlosen Schlaf", "bringt jeden herunter"],
	["Arznei_Knochen", "Skele-Wachs", "lässt Knochen nachwachsen, schmeckt auch so"],
]
# [Aussehen, Arznei, Krankenblatt, Filchs Bemerkung, geheilt]
const LEIDEN := [
	["frost", 0, "In den See gefallen. Im Februar. Freiwillig. Zähne klappern im Takt.", "Blau. Wie mein Putzlappen. Der liegt wenigstens ruhig.", "M-mir ist WARM! Warum pfeifen meine Ohren?"],
	["frost", 0, "Wollte wissen, ob ein Schneemann friert. Hat sich dazugestellt. Vier Stunden.", "Und? Friert er?", "Er friert NICHT, Sir! Aber ICH!"],
	["frost", 0, "Erfrierzauber geübt. Vor dem Spiegel.", "Getroffen hat er jedenfalls.", "Ich hab gewonnen, oder?"],
	["kopf", 1, "Schwellzauber. Sollte dem Nachbarn gelten. Der Kissenbezug passt nicht mehr.", "So viel Kopf. Und so wenig drin.", "Oh. Jetzt ist auch die EINS in Verwandlung wieder weg."],
	["kopf", 1, "Hat eine Bohne mit Geschmack „Heißluftballon“ gegessen. Zwei, um sicherzugehen.", "Zwei. Um SICHERZUGEHEN.", "Passt der Hut wieder? Er PASST!"],
	["flecken", 2, "Juckpulver im Nachthemd. Eigenes Pulver, falsches Nachthemd.", "Gerechtigkeit. So sieht sie aus. Rot mit Punkten.", "Es juckt nicht mehr! Darf ich mein Pulver wiederhaben?"],
	["flecken", 2, "Von einer Teekanne gebissen. Mehrfach. Sie war im Recht.", "Meine Teekanne hat das nie getan. Ich hab sie nur nie gefragt.", "Danke, Sir. Können Sie der Kanne sagen, dass es mir leidtut?"],
	["schweben", 3, "Schwebezauber. Findet nicht herunter und redet seit gestern ohne Pause.", "Runter da! Das Bett ist zum LIEGEN da!", "… und dann hab ich … (schnarcht)"],
	["schweben", 3, "Aufgedreht. Elf Schokofrösche, ein Kitzelfluch. Wurde an der Decke gefunden.", "Von der Decke krieg ICH die Fußabdrücke runter. Natürlich.", "Ich bin gar nicht … (schnarcht)"],
	["platt", 4, "Alle Knochen weg. Ein Freund wollte „nur den Splitter“ entfernen.", "Den könnte man unter der Tür durchschieben.", "Ich hab wieder ELLBOGEN! Aua. Ich hab wieder Ellbogen."],
	["platt", 4, "Treppe verpasst. Zauberstab auch. Bestand kurz nur aus Pudding.", "Vanille?", "Aua! AUA! Das ist gut, oder? Dass das wehtut?"],
]
const FALSCH := ["Jetzt miaut er. Das war falsch.", "Das Kissen ist jetzt lila. Das Kind auch.", "Schluckauf. Mit Seifenblasen.", "Er riecht jetzt nach Hagrid. Das war falsch."]
const NAMEN := ["Der Junge am Fenster", "Das Mädchen mit dem Zopf", "Der Kleine", "Der Blonde"]

var g
var fr
var an: Annex
var pomf: Npc
var betten: Array = []            # { n Npc, decke, leiden, geheilt, pos, yaw, sk, t }
var trage := -1                   # Arznei in der Hand
var visite := false
var fehler := 0
var t := 0.0
var fenster: OmniLight3D

# ---- fester Teil
static func raum(a: Annex) -> void:
	var M := a.M
	var hell: Material = a.st.hd("block", Color(0.66, 0.63, 0.57), { "grime": 0.0 })        # gekalkte Quader: hell und sauber, wie es sich hier gehört
	a.shell("kranken", a.st.hd("flag", Color(0.50, 0.48, 0.44)), hell, M.wood_dark)
	a.leisten("kranken", M.trim, M.wood_dark)
	a.raumlicht("kranken", Color(0.62, 0.66, 0.72), 1.25, [[Vector3(365.5, 4.0, -4.6), 1.5, 9.0, Color(1.0, 0.92, 0.80)], [Vector3(365.5, 3.6, -17.2), 1.4, 8.0, Color(1.0, 0.88, 0.70)],
		[Vector3(361.6, 2.9, -9.3), 1.5, 7.5, Color(0.86, 0.93, 1.0)], [Vector3(369.4, 2.9, -9.3), 1.5, 7.5, Color(0.86, 0.93, 1.0)], [Vector3(361.6, 2.9, -15.0), 1.2, 7.0, Color(0.86, 0.93, 1.0)], [Vector3(369.4, 2.9, -15.0), 1.2, 7.0, Color(0.86, 0.93, 1.0)]])
	a.pr("Bogenfenster", Vector3(365.5, 1.9, -19.98), 0.0, { "scale": 0.8 })
	a.door_mesh(Vector3(365.5, 0, -0.06), PI, 1.6, 2.6, "treppen")
	a.sign_text("Treppenhaus", Vector3(365.5, 3.2, -0.14), PI, 22)
	a.door_mesh(Vector3(8.06, 10.0, 14.0), PI / 2, 1.6, 2.6, "bibliothek")
	a.sign_text("Krankenflügel", Vector3(8.2, 13.2, 14.0), PI / 2, 30)
	for i in BETTEN.size():
		var x: float = BETTEN[i][0]
		var z: float = BETTEN[i][1]
		var links: bool = i < 4
		var yaw := PI / 2 if links else -PI / 2
		var s := 1.0 if links else -1.0
		a.pr("Krankenbett", Vector3(x, 0, z), yaw)
		a.solid(x - 1.03, x + 1.03, z - 0.5, z + 0.5, 0.0, 0.62, null)
		a.pr("Nachttisch", Vector3(x - s * 0.80, 0, z + 0.92), yaw, { "schnee": 0.0 })
		a.solid(x - s * 0.80 - 0.22, x - s * 0.80 + 0.22, z + 0.68, z + 1.16, 0.0, 0.62, null)
		a.pr("Krankenblatt", Vector3(x + s * 1.035, 0.60, z), yaw)
		var fx := 360.02 if links else 370.98
		a.pr("Bogenfenster", Vector3(fx, 1.75, z - 1.7), yaw, { "scale": 0.62 }) if i % 4 != 0 else null
	for q in [[362.0, -9.3, 0.0], [369.0, -5.9, PI], [362.0, -5.9, 0.0], [369.0, -12.7, PI]]:
		a.pr("Wandschirm", Vector3(q[0], 0, q[1]), q[2])
		a.solid(q[0] - 1.0, q[0] + 1.0, q[1] - 0.10, q[1] + 0.30, 0.0, 1.7, null)
	a.pr("Medizinschrank", Vector3(363.0, 0, -19.76), 0.0)
	a.solid(362.33, 363.67, -20.0, -19.52, 0.0, 2.2, null)
	a.pr("Rollwagen", Vector3(367.4, 0, -14.9), 0.35)
	a.solid(367.0, 367.8, -15.2, -14.6, 0.0, 0.9, null)
	a.pr("Waschstaender", Vector3(361.0, 0, -18.4), 0.6)
	a.solid(360.75, 361.25, -18.65, -18.15, 0.0, 0.82, null)
	a.pr("Schreibtisch", Vector3(368.6, 0, -18.6), 0.0)
	var gr := HdProps.size("Schreibtisch")
	a.solid(368.6 - gr.x / 2, 368.6 + gr.x / 2, -18.6 - gr.z / 2, -18.6 + gr.z / 2, 0.0, gr.y, null)
	a.pr("Buecherstapel", Vector3(368.2, gr.y, -18.5), 0.3) if HdProps.has("Buecherstapel") else null
	a.kerze(Vector3(369.1, gr.y, -18.7))
	a.teppich(Vector3(365.5, 0.012, -9.2), 12.6, 1.7, 0.0, Color(0.10, 0.20, 0.24), Color(0.42, 0.36, 0.22))
	for z in [-2.4, -11.0, -17.9]:
		a.torch(Vector3(360.25, 2.5, z), z == -11.0)
		a.torch(Vector3(370.75, 2.5, z), false)
	a.labels.append(["Krankenflügel", Vector2(365.5, -9.5), 12, 0.0, "kranken"])
	a.labels.append(["Krankenflügel", Vector2(7.0, 14.0), 9, -PI / 2, "treppen"])

static func tueren(a: Annex) -> void:
	var d := a.add_door(TUER, "Krankenflügel", REIN, PI, func(): return int(a.g.chapter) >= 3 and not a.g.dark_level)
	d.locked_msg = "Nachtruhe im Krankenflügel. Madam Pomfrey hört einen Floh husten."
	a.add_door(Vector3(365.5, Y0, -0.75), "Zum Treppenhaus", TUER + Vector3(0.9, 0, 0), PI / 2)

func setup(game, f) -> void:
	g = game
	fr = f
	an = f.annex
	name = "Kranken"

func da() -> bool:
	return an != null and int(g.chapter) >= 3 and int(g.chapter) <= 10

func fertig() -> bool:
	return g.day_done.has("visite")

func liste() -> Array:
	if not da():
		return []
	return [{ "id": "visite", "title": "Visite im Krankenflügel", "area": "annex", "status": "done" if fertig() else ("zu" if g.dark_level else "open"), "pay": "8 Sickel (täglich), Schüler mögen es",
		"desc": "Madam Pomfrey ist allein mit vier verhexten Kindern. Krankenblatt am Bettende lesen, die richtige Arznei aus dem Schrank holen, einflößen. Der Krankenflügel liegt im Treppenhaus, 1. Stock, auf der Westgalerie." + ("\n[i]Nur bei Tag. Nachts ist dort Ruhe.[/i]" if g.dark_level else ""), "spawn": Callable() }]

func spawn() -> void:
	_weg()
	if not da() or g.dark_level:
		return
	pomf = g.make_npc("g_pomfrey", POMF, 0.0, "teacher")
	pomf.look_target = g.filch
	pomf.look_range = 6.0
	pomf.set_map("Madam Pomfrey")
	fr._add({ "pos": func(): return pomf.global_position if is_instance_valid(pomf) else Vector3(0, -999, 0), "r": 2.1, "who": "filch", "immer": true, "label": func(): return "Madam Pomfrey: Fertig!" if visite and _offen() == 0 else "Mit Madam Pomfrey reden", "cond": func(): return not g.ui.dialog_active, "on_done": _reden })
	fr._add({ "pos": SCHRANK, "r": 1.7, "who": "filch", "immer": true, "sound": "klirr0", "label": func(): return "Arznei holen" if trage < 0 else "Andere Arznei holen", "cond": func(): return visite, "on_done": _schrank })
	var r := RandomNumberGenerator.new()
	r.seed = int(g.day) * 131 + int(g.chapter) * 7
	var plaetze := range(8)
	var art := range(LEIDEN.size())
	for i in 20:
		plaetze.push_back(plaetze.pop_at(r.randi() % 8))
		art.push_back(art.pop_at(r.randi() % art.size()))
	var gesehen := {}
	var kid := 0
	for a in art:
		if kid >= 4:
			break
		if gesehen.has(LEIDEN[a][0]):
			continue                     # vier verschiedene Leiden
		gesehen[LEIDEN[a][0]] = 1
		_bett(plaetze[kid], a, kid)
		kid += 1
	_klositz(plaetze[5])

func _weg() -> void:
	if trage >= 0:
		g.filch.drop_carried()
	trage = -1
	visite = false
	fehler = 0
	for b in betten:
		for k in ["n", "decke"]:
			if is_instance_valid(b[k]):
				b[k].queue_free()
	betten.clear()
	if is_instance_valid(pomf):
		pomf.queue_free()
	pomf = null

func _offen() -> int:
	var c := 0
	for b in betten:
		if not b.ok:
			c += 1
	return c

func _bett(i: int, a: int, k: int) -> void:
	var yaw := PI / 2 if i < 4 else -PI / 2
	var ort := Vector3(BETTEN[i][0], Y0, BETTEN[i][1])
	var n: Npc = g.make_npc("kid%d" % (k + 1), ort, 0.0, "student")
	n.set_solid(false)
	n.geist = true
	n.manual = true
	n.ground = Callable()
	n.set_map("", false)
	var decke := HdProps.make("Krankendecke", ort, yaw)
	add_child(decke)
	var b := { "n": n, "decke": decke, "a": a, "ok": fertig(), "pos": ort, "yaw": yaw, "gr": n.head_h, "hoch": 0.0, "kopf": 1.0, "platt": 1.0, "ph": randf() * 6.0, "sk": n.find_children("*", "Skeleton3D", true, false), "gelesen": false }
	betten.append(b)
	if not b.ok:
		_zeigen(b)
	_legen(b)
	var fuss: Vector3 = ort + Basis(Vector3.UP, yaw) * Vector3(0, 0, 1.45)
	fr._add({ "pos": fuss, "r": 1.15, "who": "filch", "immer": true, "sound": "paper", "label": func(): return ("%s geben" % ARZNEI[trage][1]) if trage >= 0 and visite and not b.ok else "Krankenblatt lesen", "on_done": func(): await _am_bett(b) })

# Figur liegt auf dem Rücken: Kopf zum Kopfende, Gesicht nach oben
func _legen(b: Dictionary) -> void:
	if not is_instance_valid(b.n):
		return
	var q := Basis(Vector3.UP, b.yaw)
	var h: float = b.gr
	var oben: float = 0.635 + b.hoch - (1.0 - b.platt) * 0.075
	(b.n as Node3D).global_transform = Transform3D(q * Basis(Vector3.RIGHT, Vector3(0, 0, -1), Vector3(0, b.platt, 0)), b.pos + q * Vector3(0, oben, -0.93 + h))
	(b.decke as Node3D).position.y = b.pos.y + b.hoch
	(b.decke as Node3D).scale.y = 1.0
	for s: Skeleton3D in b.sk:
		if is_instance_valid(s) and s.find_bone("head") >= 0:
			s.set_bone_pose_scale(s.find_bone("head"), Vector3.ONE * b.kopf)
			for bein in ["upperleg01.L", "upperleg01.R"]:                  # Beine liegen unter der Decke (deren Form zeigt sie); sonst stechen sie durch
				if s.find_bone(bein) >= 0:
					s.set_bone_pose_scale(s.find_bone(bein), Vector3.ONE * 0.02)

const FLECK := "shader_type spatial;\nrender_mode blend_mix, depth_draw_never, cull_back;\nuniform vec3 farbe : source_color = vec3(0.7, 0.05, 0.04);\nuniform float voll = 0.0;\nvarying vec3 p;\nvoid vertex(){ p = VERTEX * 34.0; }\nvec3 h(vec3 q){ return fract(sin(vec3(dot(q, vec3(127.1, 311.7, 74.7)), dot(q, vec3(269.5, 183.3, 246.1)), dot(q, vec3(113.5, 271.9, 124.6)))) * 43758.5); }\nvoid fragment(){ float d = 9.0; vec3 c = floor(p); for (int x = -1; x < 2; x++) for (int y = -1; y < 2; y++) for (int z = -1; z < 2; z++) { vec3 o = vec3(float(x), float(y), float(z)); vec3 r = h(c + o); d = min(d, length(p - c - o - r) / (0.35 + 0.35 * r.x)); } ALBEDO = farbe; ROUGHNESS = 0.5; ALPHA = max(voll, 0.85 * (1.0 - smoothstep(0.55, 0.95, d))); }"

func _farbe(b: Dictionary, c: Color, voll: float) -> void:
	var m: ShaderMaterial = null
	if c.a > 0.0:
		m = ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = FLECK
		m.set_shader_parameter("farbe", c)
		m.set_shader_parameter("voll", voll)
	for mi: MeshInstance3D in b.n.find_children("*", "MeshInstance3D", true, false):
		mi.material_overlay = m

func _zeigen(b: Dictionary) -> void:
	match LEIDEN[b.a][0]:
		"frost": _farbe(b, Color(0.18, 0.42, 0.85), 0.42)
		"kopf": b.kopf = 1.75
		"flecken": _farbe(b, Color(0.72, 0.05, 0.03), 0.0)
		"schweben": b.hoch = 0.75
		"platt": b.platt = 0.42

func _process(dt: float) -> void:
	if g == null or g.state != "play" or betten.is_empty() or an == null or an.zone_of(g.active.global_position) != "kranken":
		return
	t += dt
	for b in betten:
		if not b.ok:
			match LEIDEN[b.a][0]:
				"schweben": b.hoch = 0.72 + 0.10 * sin(t * 1.3 + b.ph)
				"frost": (b.n as Npc).rig.head_yaw = 0.05 * sin(t * 42.0)
		else:
			var k := 1.0 - exp(-3.0 * dt)
			b.hoch = lerpf(b.hoch, 0.0, k)
			b.kopf = lerpf(b.kopf, 1.0, k)
			b.platt = lerpf(b.platt, 1.0, k)
		_legen(b)

# ---------------- Ablauf ----------------
func _sag(b: Dictionary, s: String, sek := 3.0) -> void:
	g.bubble(b.decke, s, sek, 1.35)

func _am_bett(b: Dictionary) -> void:
	if b.ok:
		_sag(b, ["Muss ich schon aufstehen?", "Hier ist es besser als in Zaubertränke.", "Madam Pomfrey sagt, Sie sind gar nicht so. Stimmt das?", "(schnarcht)"].pick_random())
		return
	var l: Array = LEIDEN[b.a]
	if trage < 0 or not visite:
		b.gelesen = true
		await g.say([["erzaehler", "Krankenblatt: „%s“" % l[2]], ["filch", l[3]]])
		if not visite:
			g.ui.toast("Wer helfen will, meldet sich zuerst bei Madam Pomfrey.", 2.4)
		return
	var was := trage
	trage = -1
	var fl: Node3D = g.filch.drop_carried()
	if is_instance_valid(fl):
		fl.queue_free()
	g.audio.play("schlupp", -5.0, 1.2)
	if was == int(l[1]):
		b.ok = true
		_farbe(b, Color(0, 0, 0, 0), 0.0)
		g.audio.play("success", -4.0, 1.2)
		_sag(b, l[4], 3.4)
		if _offen() == 0:
			g.ui.toast("Alle vier versorgt. Zurück zu Madam Pomfrey.", 2.8)
	else:
		fehler += 1
		g.audio.play("fail", -6.0)
		_sag(b, "BLÄÄÄH!", 1.8)
		_farbe(b, [Color(0.35, 0.65, 0.12), Color(0.55, 0.20, 0.70), Color(0.9, 0.5, 0.05)].pick_random(), 0.45)
		await g.wait(1.0)
		g.bubble(g.filch, FALSCH.pick_random(), 2.8, 2.25)
		await g.wait(3.2)
		if is_instance_valid(b.n) and not b.ok:
			_farbe(b, Color(0, 0, 0, 0), 0.0)
			_zeigen(b)

func _schrank() -> void:
	var opt: Array = []
	for a in ARZNEI:
		opt.append("%s  ·  %s" % [a[1], a[2]])
	var w: int = await g.choose("Der Medizinschrank", opt, "Madam Pomfreys Handschrift. Jedes Etikett endet mit einem Ausrufezeichen.")
	if w < 0 or not visite:
		return
	if trage >= 0:
		var alt: Node3D = g.filch.drop_carried()
		if is_instance_valid(alt):
			alt.queue_free()
	trage = w
	g.filch.carry(HdProps.make(ARZNEI[w][0], Vector3.ZERO), Vector3(0, 1.02, 0.36))
	g.audio.play("klirr1", -14.0, 1.5)

func _reden() -> void:
	if visite:
		if _offen() > 0:
			await g.say([["pomfrey", ["Noch %d Kinder, Argus! Und LÄCHELN Sie nicht dabei. Das macht ihnen Angst." % _offen(), "Erst lesen, dann einflößen! In DER Reihenfolge!", "Der Schrank steht hinten links. Nichts trinken davon!"].pick_random()]])
			return
		await _lohn()
		return
	var opt: Array = []
	var was: Array = []
	if not fertig():
		opt.append("Bei der Visite helfen")
		was.append("visite")
	if g.hp < 99.0 and not g.day_done.has("verarztet"):
		opt.append("Sich verarzten lassen")
		was.append("heilen")
	opt.append("Nur reden")
	was.append("reden")
	var w: int = 0
	if opt.size() > 1:
		w = await g.choose("Madam Pomfrey", opt, "Sie sieht Filch an, als wäre er ein Fleck auf dem Laken.")
	if w < 0:
		return
	match was[w]:
		"visite":
			if not g.ruf.wege.has("visite_n"):
				await g.say([["pomfrey", "Argus! Hände zeigen. … Waschen. … Noch einmal. … Mit SEIFE."], ["filch", "Das IST Seife."], ["pomfrey", "Vier Kinder, eine Schwester. Lesen Sie das Blatt am Bettende, holen Sie die Arznei aus dem Schrank, und keine Bemerkungen."], ["filch", "Keine Bemerkungen. … KEINE?"], ["pomfrey", "Höchstens eine pro Kind."]])
			else:
				await g.say([["pomfrey", ["Vier Neue. Fragen Sie nicht, was die mit dem Eimer gemacht haben.", "Schon wieder ein volles Haus. Hände waschen!", "Es war Zaubertränke. Es ist immer Zaubertränke."].pick_random()]])
			visite = true
			fehler = 0
			g.ui.tip("Krankenblatt am Bettende lesen, Arznei aus dem [b]Schrank hinten links[/b] holen und geben. Falsche Arznei kostet Lohn.", 5.0)
		"heilen":
			g.day_done["verarztet"] = 1
			await g.say([["pomfrey", "Wer war das?"], ["filch", "Die Treppe. Ein Ball. Ein Kind. Such dir was aus."], ["pomfrey", "Mund auf. … Das schmeckt nicht. Das SOLL nicht schmecken."]])
			g.hp = 100.0
			g.ui.set_hp(g.hp)
			g.audio.play("schlupp", -4.0)
			g.bubble(g.filch, "Bäh. … Mein KNIE! Mein Knie ist wieder JUNG!", 3.0, 2.25)
		_:
			await g.say(_schwatz())

func _schwatz() -> Array:
	return [
		[["pomfrey", "Wissen Sie, wie viele Betten ich im September hatte? Acht. Wissen Sie, wie viele Kinder?"], ["filch", "Zu viele. Es sind immer zu viele."], ["pomfrey", "Endlich einer, der mich versteht."]],
		[["pomfrey", "Sie sollten sich mal wieder untersuchen lassen, Argus."], ["filch", "Mir fehlt nichts."], ["pomfrey", "Das sagen alle. Dann fällt ein Ohr ab."]],
		[["filch", "Haben Sie was gegen Kinder?"], ["pomfrey", "Nein. Nur gegen das, was sie sich gegenseitig antun."], ["filch", "Ich meinte in Flaschen."]],
		[["pomfrey", "Hier wird nicht gehustet, nicht gerannt und nicht gestorben. In dieser Reihenfolge."], ["filch", "Darf ich das AUFHÄNGEN? In jedem Korridor?"]],
	][int(g.day) % 4]

func _lohn() -> void:
	visite = false
	g.day_done["visite"] = 1
	var n := int(g.ruf.wege.get("visite_n", 0)) + 1
	g.ruf.wege["visite_n"] = n
	if fehler == 0:
		await g.say([["pomfrey", "Kein einziger Fehler. Argus, Sie haben ein Händchen dafür."], ["filch", "Sagen Sie das keinem."]])
	elif fehler < 3:
		await g.say([["pomfrey", "Alle leben. Einer riecht komisch. Ich nenne das einen guten Tag."]])
	else:
		await g.say([["pomfrey", "Das nächste Mal LESEN Sie das Blatt, bevor Sie es als Untersetzer benutzen."], ["filch", "Es hat trotzdem keiner gebissen."]])
	g.add_sickel(maxi(3, 8 - fehler), "Visite")
	if fehler == 0:
		g.ruf.add("schueler", 2.0, "Vier Kinder erzählen herum, dass Filch sanfte Hände hat")
	else:
		g.ruf.add("schueler", 1.0, "Vier Kinder sind wieder heil. Mehr oder weniger")
	g.add_ansehen(1.0, "Madam Pomfrey lobt Filch. Leise")
	if n == 1:
		g.erfolge.gib("visite")

# ---------------- Der Klositz ----------------
func _klositz(i: int) -> void:
	if int(g.chapter) != 4 or g.ruf.wege.has("klositz") or not g.frei():
		return
	var s := 1.0 if i < 4 else -1.0
	var p := Vector3(BETTEN[i][0] - s * 0.78, Y0 + 0.62, BETTEN[i][1] + 0.92)
	var o := HdProps.make("Klobrille", p, PI / 2 * s)
	fr._knoten(o, p) if fr.has_method("_knoten") else add_child(o)
	o.global_position = p
	fr._add({ "pos": Vector3(p.x + s * 0.9, Y0, p.z + 0.1), "r": 1.2, "who": "filch", "sound": "pickup", "label": "Was liegt denn da?", "on_done": func():
		o.queue_free()
		g.ruf.wege["klositz"] = 1
		await g.say([["filch", "Ein Klositz. Mit SCHLEIFE. „Gute Besserung, wünschen F. und G.“"], ["filch", "Der ist aus dem dritten Stock! Den such ich seit OKTOBER! Ich hab da eine Woche lang GESTANDEN!"]])
		g.add_sickel(2, "Klositz wiedergefunden") })
