# „Die Akte Norris“ (freies Frühjahr im ersten Jahr, tagsüber): Ein Protokollant des Schulbeirats sitzt im Treppenhaus und sammelt Vorwürfe gegen Mrs. Norris.
# Filch liest die Akte, sucht im Schloss und draußen nach Gegenbeweisen und legt sie ihm vor. Passt der Beweis, wird der Vorwurf gestrichen.
# Vor Gericht schlägt Lucius Malfoy dann eine Akte auf, in der nichts mehr steht. ruf.wege.norrisakte = { an, fund: [], weg: [], falsch }
class_name Akte
extends Node3D

const TISCH := Vector3(10.7, Annex.Y0, 9.6)
const IDS := ["umhang", "ratte", "milch", "gesang", "kratzer", "petze", "hund"]
# Vorwurf (Kurzname), Text der Akte, wo suchen, Beweis (Name), Beschriftung am Fundort, Fund-Gespräch, Gespräch beim Vorlegen
const FALL := {
	"umhang": { "titel": "Haare auf Amtskleidung", "text": "„Hat am 3. Oktober den Umhang von Professor McGonagall vollgehaart. Getigert! Zeuge: D. Malfoy.“", "wo": "Vor McGonagalls Klassenzimmer im Klassenflur liegt ihre Kleiderbürste.",
		"beweis": "Getigerte Haare aus McGonagalls Bürste", "label": "Haare in der Kleiderbürste ansehen",
		"fund": [["filch", "Haare. Getigert. Aber Mrs. Norris ist GRAU. Staubgrau. Wie mein guter Lappen."], ["norris", "Mrr."], ["filch", "Und im Schloss gibt's nur EINE getigerte Katze. Die liest morgens Zeitung und gibt Hausaufgaben auf."]],
		"vor": [["feder", "Getigert. Die Angeklagte ist … grau. Ja, wem gehören die denn dann?"], ["filch", "Professor McGonagall."], ["feder", "Professor McGonagall hat ihren EIGENEN Umhang vollgehaart?"], ["filch", "Im Frühjahr ist es besonders schlimm. Sprechen Sie sie bloß nicht drauf an."]] },
	"ratte": { "titel": "Verstümmelung eines Haustiers", "text": "„Hat der Ratte von Ronald Weasley einen Zeh abgebissen. Zeuge: Malfoy, D.“", "wo": "Madam Pomfrey führt über JEDEN eine Karteikarte. Auch über Ratten. Im Krankenflügel nachsehen.",
		"beweis": "Karteikarte „Krätze (Ratte)“", "label": "Die Kartei durchblättern",
		"fund": [["filch", "„Krätze. Ratte. Vorn rechts fehlt ein Zeh. SEIT 1981. Alter: zwölf Jahre.“"], ["filch", "Zwölf. Für eine Ratte. Ratten werden DREI. Wenn sie Mrs. Norris nicht treffen."], ["norris", "Mrrrrr."], ["filch", "Komisches Tier. Da müsste mal einer nachsehen. … Ich nicht. Ich hab zu tun."]],
		"vor": [["feder", "Seit 1981? Da war der Zeuge noch im Kinderwagen. Und diese Ratte ist ZWÖLF?"], ["filch", "Das kommt Ihnen auch komisch vor, ja?"], ["feder", "Sehr. Das sollte man melden."], ["filch", "Und wem?"], ["feder", "… Mir. Aber ich mache hier nur Katzen."]] },
	"milch": { "titel": "Milchdiebstahl", "text": "„Trinkt nachts die Milch der Slytherins aus. Alle neun Gläser. Zeuge: Dr. Aco Malfoy.“", "wo": "Im Kerker, vor der kahlen Wand der Slytherins, stehen noch die Gläser.",
		"beweis": "Milchglas mit einem sehr breiten Mund daran", "label": "Das Milchglas untersuchen",
		"fund": [["filch", "Ein Milchglas. Leer. Und am Rand …"], ["filch", "Lippen. Breite Lippen. Mit Kekskrümeln. Und Fingerabdrücke, so groß wie Untertassen."], ["erzaehler", "Hinter der Wand rülpst jemand. Ein zweiter Jemand kichert."], ["filch", "Crabbe. Goyle. Neun Gläser. Die zwei könnte man MELKEN."]],
		"vor": [["feder", "Der Abdruck ist elf Zentimeter breit."], ["filch", "Der Mund der Katze ist zwei."], ["feder", "Und hier steht mit Bleistift: „Finger weg, Goyle“."], ["filch", "Das hat Crabbe geschrieben. Sein erster ganzer Satz."]] },
	"gesang": { "titel": "Nächtliches Jaulen", "text": "„Jault um Mitternacht auf dem Astronomieturm. Unerträglich. Schief. Zeuge: ein besorgter Vater aus Wiltshire.“", "wo": "Professor Sinistra schreibt auf dem Astronomieturm jede Nacht alles ins Beobachtungsbuch.",
		"beweis": "Seite aus Sinistras Beobachtungsbuch", "label": "Im Beobachtungsbuch lesen",
		"fund": [["filch", "„23:50 Uhr. Jupiter klar. Unten im Hof Gesang. Männlich. Schief. Ein Lied über einen Mopp.“"], ["filch", "…"], ["norris", "Mrau?"], ["filch", "Der Hof hat eben eine gute AKUSTIK."]],
		"vor": [["feder", "„Männlich. Ein Lied über einen Mopp.“ Wer singt denn nachts im Hof von einem MOPP?"], ["filch", "Keine Ahnung."], ["feder", "Sie werden rot."], ["filch", "Das ist RHEUMA."], ["feder", "Ich notiere: Täter unbekannt. Textkenntnis verdächtig."]] },
	"kratzer": { "titel": "Sachbeschädigung an einer Wand", "text": "„Hat die Wand im dritten Stock zerkratzt. TIEF. Zeuge: Draco M., Name geändert.“", "wo": "An der Wand neben der Tür „Betreten verboten“ im Treppenhaus. Zollstock nicht vergessen.",
		"beweis": "Zollstock-Messung: vierzehn Zentimeter", "label": "Kratzspuren ausmessen",
		"fund": [["filch", "Vier Kratzer. Abstand von einer Kralle zur nächsten …"], ["filch", "… vierzehn Zentimeter. In zwei Meter Höhe."], ["norris", "Mau."], ["filch", "Zeig mal die Pfote. … Einer. Mit gutem Willen."], ["erzaehler", "Hinter der Tür schnauft etwas. Dreimal gleichzeitig."], ["filch", "Das war der WIND. Komm."]],
		"vor": [["feder", "Vierzehn Zentimeter. Bei dieser Kralle wäre die Katze … Moment … sechs Meter lang."], ["filch", "Ohne Schwanz."], ["feder", "Und wer IST dann hinter dieser Tür?"], ["filch", "Der Wind."], ["feder", "Der Wind hat KRALLEN?"], ["filch", "Das ist SCHOTTLAND."]] },
	"petze": { "titel": "Verpetzen von Schülern", "text": "„Hat allein in diesem Jahr 312 Schüler verpetzt. Zeugen: alle 312.“", "wo": "Das stimmt sogar. Aber es gibt da ein Papier in Filchs Büro, im Aktenschrank unter N.",
		"beweis": "Arbeitsvertrag von Mrs. Norris", "label": "Unter „N“ nachsehen",
		"fund": [["filch", "N … Nachttopf … Nasenbluten … NORRIS. Da ist er."], ["filch", "„Arbeitsvertrag. Stelle: Katze. Aufgabe: Schüler MELDEN. Lohn: Hering. Unterschrift: ein Pfotenabdruck. Gezeichnet: A. Dumbledore.“"], ["norris", "Mrrr."], ["filch", "Dreihundertzwölf. Ich bin so STOLZ auf dich."]],
		"vor": [["feder", "Sie ist ANGESTELLT?"], ["filch", "Mit Vertrag. Und Hering."], ["feder", "Dann ist das kein Vergehen. Das ist … eine Spitzenleistung. Dreihundertzwölf! Ich schaffe vierzig im Jahr."], ["filch", "Sie haben ja auch nur zwei Beine."]] },
	"hund": { "titel": "Bedrohung eines Hundes", "text": "„Hat den Hund des Wildhüters so erschreckt, dass er seitdem nicht mehr allein schläft. Zeuge: D. M.“", "wo": "Bei Hagrids Hütte liegt Fangs Decke. Eine Decke lügt nicht.",
		"beweis": "Fangs Decke mit zwei Kuhlen", "label": "Fangs Decke ansehen",
		"fund": [["filch", "Fangs Decke. Voll Sabber. Und in der Mitte eine Kuhle. RIESIG."], ["filch", "Und daneben … noch eine Kuhle. Ganz klein. Mit grauen Haaren."], ["norris", "…"], ["filch", "Du … und der HUND?"], ["norris", "Mrr. (sieht woandershin)"], ["filch", "… Na ja. Er ist ja auch warm."]],
		"vor": [["feder", "Zwei Kuhlen. Nebeneinander. Er schläft nicht mehr allein, weil …"], ["filch", "WEHE, das erfährt wer."], ["feder", "(schnieft) Ich habe da etwas im Auge."], ["filch", "Staub. Überall Staub. Ich wisch gleich."]] },
}
const FALSCH := [
	[["feder", "Und was hat das damit zu tun?"], ["filch", "… Nichts?"], ["feder", "Ich notiere: „Hausmeister verwirrt.“"]],
	[["feder", "Das ist ein schöner Beweis. Für etwas anderes."], ["filch", "Man kann's ja mal probieren."]],
	[["feder", "Das kommt in die Akte. Unter „Sonstiges“. Der Ordner ist schon voll."], ["norris", "Mrau."], ["filch", "Ja, ja. Der ANDERE Beweis."]]]

var g
var fr
var an
var its: Array = []
var dinge: Dictionary = {}
var feder: Npc
var tisch: Node3D

func setup(game, f) -> void:
	g = game
	fr = f
	an = f.annex
	name = "Akte"

func buch() -> Dictionary:
	if not g.ruf.wege.has("norrisakte"):
		g.ruf.wege["norrisakte"] = { "an": 0, "fund": [], "weg": [], "falsch": 0 }
	return g.ruf.wege["norrisakte"]

func zeit() -> bool:
	return int(g.chapter) == 4 and g.frei_phase and an != null

func fertig() -> bool:
	return g.ruf.wege.has("norrisakte") and buch().weg.size() >= IDS.size()

func offen() -> Array:                                   # Vorwürfe, zu denen der Beweis noch fehlt
	return IDS.filter(func(k): return not k in buch().fund)

func tasche() -> Array:                                  # gefundene Beweise, die noch nicht vorgelegt sind
	return buch().fund.filter(func(k): return not k in buch().weg)

func liste() -> Array:
	if not zeit():
		return []
	var b := buch()
	var d := "Im Treppenhaus sitzt ein Protokollant vom Schulbeirat und schreibt auf, was Mrs. Norris angeblich alles getan hat. Lies die Akte, finde Gegenbeweise und leg sie ihm vor. In der Verhandlung steht dann nichts mehr drin."
	if int(b.an) == 1 and not fertig():
		d += "\n\n[b]Noch in der Akte:[/b]"
		for k in IDS:
			if not k in b.weg:
				d += "\n• %s: %s" % [FALL[k].titel, "[color=#3f7d3a]Beweis in der Tasche[/color]" if k in b.fund else "[i]%s[/i]" % FALL[k].wo]
	elif fertig():
		d += "\n\n[i]Die Akte ist leer. Der Protokollant auch.[/i]"
	return [{ "id": "akte", "title": "Die Akte Norris" + (" (%d von %d)" % [b.weg.size(), IDS.size()] if int(b.an) == 1 else ""), "area": "rettung", "status": "done" if fertig() else ("zu" if g.dark_level and int(b.an) == 0 else "open"), "pay": "Rettungspunkte je Vorwurf, am Ende 15 Sickel", "desc": d, "spawn": Callable() }]

func ziel() -> Vector3:                                  # wohin der Pfeil zeigt
	if int(buch().an) == 0 or not tasche().is_empty() or offen().is_empty():
		return TISCH
	return _platz(offen()[0])

func _platz(k: String) -> Vector3:
	var Y := Annex.Y0
	match k:
		"umhang": return Vector3(281.4, Y, -4.6)
		"ratte": return Vector3(370.2, Y, -17.0)
		"milch": return Haeuser.HAUS["s"].vor + Vector3(0.9, 0, 0.5)
		"gesang": return Sternwarte.ORT + Vector3(-3.4, 0.02, -2.2)
		"kratzer": return Verboten.AUSSEN + Vector3(-1.9, 0, 0.3)
		"petze": return Vector3(-3.1, Y, -64.3)
	return Grounds.HUT_DOOR + Vector3(1.6, 0, 3.4)

func spawn() -> void:
	for i in its:
		g.remove_interact(i)
	its.clear()
	for k in dinge:
		if is_instance_valid(dinge[k]):
			dinge[k].queue_free()
	dinge.clear()
	if is_instance_valid(feder):
		feder.queue_free()
	feder = null
	if is_instance_valid(tisch):
		tisch.queue_free()
	if not zeit() or fertig():
		return
	_tisch()
	if not g.dark_level:                                     # abends macht er Feierabend, Tisch und Schild bleiben
		feder = g.make_npc("w_blotts", TISCH + Vector3(-1.0, 0, 0), PI / 2, "adult")
		feder.set_map("Protokollant", true)
		feder.look_range = 4.5
		feder.rig.sit = 1.0
		feder.rig.seat_h = 0.46
		feder.rig.idle_type = "look"
		its.append(g.add_interact({ "pos": TISCH + Vector3(1.0, 0, 0), "r": 1.7, "who": "filch", "extra": true, "immer": true, "sound": "", "label": func(): return "Mit dem Protokollanten reden" if int(buch().an) == 0 else "Beweis vorlegen", "on_done": _reden }))
	if int(buch().an) == 1:
		for k in offen():
			_ding(k)

func _tisch() -> void:
	tisch = Node3D.new()
	add_child(tisch)
	var h := HdProps.size("Schreibtisch").y
	tisch.add_child(HdProps.make("Schreibtisch", TISCH, PI / 2))
	tisch.add_child(HdProps.make("Stuhl_Einfach", TISCH + Vector3(-1.0, 0, 0), PI / 2))
	tisch.add_child(HdProps.make("Buecherstapel", TISCH + Vector3(0.1, h, 0.75), 0.4))
	tisch.add_child(HdProps.make("Pergamente", TISCH + Vector3(-0.05, h, -0.65), 1.2))
	tisch.add_child(HdProps.make("Tintenfass", TISCH + Vector3(-0.1, h, 0.3), 0.0))
	tisch.add_child(HdProps.make("Buch_Offen", TISCH + Vector3(-0.05, h, -0.1), PI / 2))
	if not has_meta("wand"):
		set_meta("wand", true)
		g.castle.add_box_collider({ "minX": TISCH.x - 0.42, "maxX": TISCH.x + 0.42, "minZ": TISCH.z - 1.1, "maxZ": TISCH.z + 1.1, "top": Annex.Y0 + 0.78, "bottom": Annex.Y0 }, true, 5)
		an.sign_text("Schulbeirat:\nBeschwerden über Katzen hier", Vector3(8.06, 1.72, TISCH.z), PI / 2, 24)

func _ding(k: String) -> void:
	var p := _platz(k)
	var n := Node3D.new()
	add_child(n)
	dinge[k] = n
	var dazu := func(nm: String, v: Vector3, yaw := 0.0, o := {}): n.add_child(HdProps.make(nm, p + v, yaw, o))
	match k:
		"umhang":
			dazu.call("Hocker", Vector3.ZERO, 0.3)
			dazu.call("Handfeger", Vector3(0, HdProps.size("Hocker").y, 0), 0.8)
		"ratte":
			dazu.call("Nachttisch", Vector3.ZERO, -PI / 2)
			dazu.call("Krankenblatt", Vector3(0, HdProps.size("Nachttisch").y + 0.01, 0), 1.2)
		"milch":
			dazu.call("Einmachglas", Vector3.ZERO, 0.0, { "mat": { "Glasinhalt": HdProps.material("Porzellan") } })
			dazu.call("Einmachglas", Vector3(0.22, 0, 0.1), 1.0)
			dazu.call("Einmachglas", Vector3(0.1, 0.06, -0.24), 2.0)
		"gesang":
			dazu.call("Notenpult", Vector3.ZERO, 0.9)
		"kratzer":
			var m := StandardMaterial3D.new()
			m.albedo_color = Color(0.03, 0.025, 0.02)
			m.roughness = 1.0
			for i in 4:                                            # vier lange Furchen, viel zu hoch für eine Katze
				var mi := MeshInstance3D.new()
				var q := PrismMesh.new()
				q.size = Vector3(0.035, 0.75 - 0.08 * absf(i - 1.5), 0.012)
				mi.mesh = q
				mi.material_override = m
				n.add_child(mi)
				mi.position = Vector3(p.x - 0.21 + i * 0.14, p.y + 1.9 - 0.05 * i, 23.99)
				mi.rotation.z = 0.22 + PI
		"hund":
			var filz := HdProps.material("Filz_Alt")
			dazu.call("Laken_Haufen", Vector3.ZERO, 0.5, { "mat": { "Laken": filz, "Laken_Weiss": filz, "Leinen": filz, "Leinen_Weiss": filz } })
			dazu.call("Futternapf", Vector3(0.9, 0, 0.5), 0.0)
	its.append(g.add_interact({ "pos": p, "r": 1.5, "who": "filch", "extra": true, "rang": -1.0, "hold": 0.8, "anim": "pickup", "sound": "paper", "label": FALL[k].label, "on_done": func(): _finden(k) }))

func _finden(k: String) -> void:
	if k in buch().fund:
		return
	buch().fund.append(k)
	await g.say(FALL[k].fund)
	g.ui.toast("Beweis: [b]%s[/b]\n[font_size=18]%s[/font_size]" % [FALL[k].beweis, "Alle Beweise beisammen. Ab ins Treppenhaus." if offen().is_empty() else "Leg ihn dem Protokollanten im Treppenhaus vor."], 3.6)
	g.audio.play("success", -8.0)
	g.autosave()

func _reden() -> void:
	if not is_instance_valid(feder):
		return
	if not g.ui.portraits.has("feder"):
		await g.make_portraits([["feder", "res://models/w_blotts.glb", 0.08, 0.24]])
	var b := buch()
	if int(b.an) == 0:
		await g.say([["feder", "Name, Haus, Beschwerde über die Katze?"], ["filch", "Filch. Hausmeister. KEINE."], ["feder", "Keine Beschwerde? Dafür habe ich gar kein Formular."],
			["feder", "Protokollant Kniffel, Schulbeirat. Herr Malfoy wünscht eine Akte. Für die Verhandlung im Juni. Ich sitze hier, bis sie voll ist."], ["filch", "Und, ist sie voll?"], ["feder", "Sieben Vorwürfe. Sehr saubere Handschrift. Immer dieselbe, übrigens."],
			["filch", "Her damit."], ["feder", "Einsicht ist erlaubt. Und wer Gegenbeweise hat, darf sie vorlegen. Das macht nur nie jemand. Ich hatte so gehofft, dass es mal jemand macht."]])
		b.an = 1
		await _lesen()
		spawn()
		g.ui.tip("Gegenbeweise liegen im ganzen Schloss. Wo, steht im [b]Notizbuch (J)[/b] unter „Mrs. Norris retten“.", 7.0)
		return
	var opt: Array = []
	var rest: Array = IDS.filter(func(k): return not k in b.weg)
	if not tasche().is_empty():
		opt.append("Einen Beweis vorlegen (%d dabei)" % tasche().size())
	opt.append_array(["Die Akte noch einmal lesen", "Später."])
	var c: int = await g.choose("Protokollant Kniffel leckt seine Feder an.", opt, "Noch in der Akte: %d von %d Vorwürfen" % [rest.size(), IDS.size()], false)
	if tasche().is_empty():
		c += 1
	if c == 1:
		await _lesen()
	if c != 0:
		return
	var v: int = await g.choose("Welcher Vorwurf?", rest.map(func(k): return FALL[k].titel) + ["Doch nicht."], "\n".join(rest.map(func(k): return "[b]%s:[/b] %s" % [FALL[k].titel, FALL[k].text])), false)
	if v >= rest.size():
		return
	var ta := tasche()
	var w: int = await g.choose("Und welcher Beweis dagegen?", ta.map(func(k): return FALL[k].beweis) + ["Keiner."], "[b]%s[/b]\n%s" % [FALL[rest[v]].titel, FALL[rest[v]].text], false)
	if w >= ta.size():
		return
	if ta[w] != rest[v]:
		b.falsch = int(b.falsch) + 1
		await g.say(FALSCH[(int(b.falsch) - 1) % FALSCH.size()])
		return
	b.weg.append(ta[w])
	await g.say(FALL[ta[w]].vor)
	g.audio.play("stempel", -4.0)
	g.ui.toast("[b]Gestrichen:[/b] %s" % FALL[ta[w]].titel, 2.4)
	g.ruf.add_rescue(3, "Ein Vorwurf weniger in der Akte")
	g.autosave()
	if fertig():
		await _schluss()

func _lesen() -> void:
	var b := buch()
	var s := ""
	for k in IDS:
		s += ("[s]%s[/s]  [color=#3f7d3a]gestrichen[/color]\n" % FALL[k].titel) if k in b.weg else ("[b]%s[/b]\n%s\n" % [FALL[k].titel, FALL[k].text])
	await g.choose("Akte Norris, Mrs. (Katze)", ["Zuklappen"], s, false)

func _schluss() -> void:
	await g.say([["feder", "Das war der letzte. Die Akte ist … leer."], ["filch", "Gut."], ["feder", "Vierzehn Jahre bin ich dabei. Es war noch NIE eine leer."], ["feder", "Dürfte ich … also, rein amtlich … einmal streicheln?"],
		["norris", "…"], ["norris", "Mrr."], ["erzaehler", "Protokollant Kniffel streichelt. Einmal. Von vorn nach hinten. Dann niest er so laut, dass im vierten Stock ein Porträt umfällt."],
		["feder", "HATSCHI! … Katzenhaare. Grau. Ich hatte GAR nicht gewusst, dass ich … HA…"], ["filch", "Raus hier. Bevor das noch in die Akte kommt."]])
	g.add_sickel(15, "Akte Norris geschlossen")
	g.ruf.add_rescue(6, "Die Akte gegen Mrs. Norris ist leer")
	g.erfolge.gib("akte")
	if is_instance_valid(feder):
		var n := feder
		feder = null
		g.geht(n)
	for i in its:
		g.remove_interact(i)
	its.clear()
	fr.refresh_day()

# In der Verhandlung: Lucius schlägt die Akte auf
static func gericht(g_) -> Array:
	var n: int = g_.ruf.wege.get("norrisakte", {}).get("weg", []).size()
	if n >= IDS.size():
		return [["lucius", "Ich habe hier eine AKTE. Sieben Vorwürfe. Amtlich protokolliert. Erstens:"], ["erzaehler", "Lucius Malfoy schlägt die Akte auf. Er blättert. Er blättert zurück. Er dreht sie um und schüttelt sie."], ["lucius", "… Die ist LEER."],
			["filch", "Bis auf das Katzenhaar."], ["mcgonagall", "Getigert. Das … dürfte meins sein."], ["dumbledore", "Was für eine angenehm kurze Lektüre."]]
	if n > 0:
		return [["lucius", "Ich habe hier eine AKTE. Sieben Vorwürfe. Das heißt … es waren sieben. Hier ist etwas durchgestrichen."], ["filch", "Amtlich durchgestrichen. Mit Stempel."], ["umbridge", "Hem, hem. Mit einem sehr hübschen Stempel."]]
	return []
