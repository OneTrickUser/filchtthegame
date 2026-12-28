# Entdeckte Orte: überall im Schloss und draußen gibt es Winkel, die beim ersten Besuch ins Notizbuch kommen (Seite „Orte“).
# Jeder Ort hat einen Spruch. Belohnungen bei 10, 20 und allen Orten.
class_name Orte
extends Node

# id, Gruppe, Name, Hinweis (solange unbekannt), Spruch, Abschnitt des Annex ("" = Punkt), Punkt, Radius
const LISTE := [
	["hof", "Schloss", "Brunnen im Innenhof", "Es plätschert. Unter freiem Himmel.", "Drei Sickel liegen drin. Wünsche. Ich hab auch einen: weniger Wünsche.", "", Vector3(17.5, 0, 9.5), 5.5],
	["buero", "Schloss", "Filchs Büro", "Hier wohnt jemand Wichtiges.", "Zuhause. Riecht nach Hering und Gerechtigkeit.", "buero", Vector3.ZERO, 0.0],
	["kerker", "Schloss", "Die Kerker", "Die Treppe im Korridor, die keiner freiwillig nimmt.", "Kalt, nass, dunkel. Der einzige Ort, an dem man in Ruhe denken kann.", "kerker", Vector3.ZERO, 0.0],
	["snape", "Schloss", "Snapes Vorratskammer", "Zellen kann man auch einrichten.", "Alles beschriftet. Auch das, was sich bewegt.", "", Vector3(-17.4, Annex.Y0, 12.75), 2.6],
	["treppe", "Schloss", "Ganz oben im Treppenhaus", "Noch eine Treppe. Und noch eine.", "Von hier oben sehen sie alle gleich aus. Klein. Und schmutzig.", "", Vector3(36.7, Annex.Y0 + 25.0, 16.0), 6.0],
	["klassen", "Schloss", "Die Klassenzimmer", "Wo gelernt wird. Angeblich.", "Sechs Türen, und hinter jeder tut jemand so, als hätte er gelesen.", "klassen", Vector3.ZERO, 0.0],
	["myrte", "Schloss", "Die Mädchentoilette", "Außer Betrieb. Seit 1943.", "Hier weint immer jemand. Meistens das Mädchen. Manchmal das Rohr.", "stock1", Vector3.ZERO, 0.0],
	["pokale", "Schloss", "Das Pokalzimmer", "Es glänzt. Wenn einer putzt.", "Ein Pokal für „besondere Verdienste um die Schule“. Ich such meinen Namen noch.", "pokale", Vector3.ZERO, 0.0],
	["leer", "Schloss", "Das unbenutzte Klassenzimmer", "Eine Tür im Klassenflur, die immer klemmt.", "Pulte auf Pulten. Ein Papierkorb auf dem Kopf. Und irgendwer war hier.", "leer", Vector3.ZERO, 0.0],
	["kranken", "Schloss", "Der Krankenflügel", "Es riecht nach Seife. Richtiger Seife.", "Weiße Laken. Alle GERADE gezogen. Diese Frau ist gefährlich gut.", "kranken", Vector3.ZERO, 0.0],
	["bibliothek", "Schloss", "Die Bibliothek", "Psst.", "Madam Pince und ich, wir verstehen uns. Wir reden nie.", "bibliothek", Vector3.ZERO, 0.0],
	["duell", "Schloss", "Duellierclub für Squibs", "Eine Besenkammer mit Mitgliedsliste.", "Ein Mitglied. Hundert Prozent Anwesenheit.", "duell", Vector3.ZERO, 0.0],
	["chef", "Schloss", "Büro des Schulleiters", "Man muss einem Vogel aus Stein etwas Süßes sagen.", "Hundert Geräte, die ticken. Und keines davon ist ein Staubwedel.", "schulleiter", Vector3.ZERO, 0.0],
	["schlaf", "Schloss", "Schlafsaal der Erstklässler", "Nur wer klein ist und vier Pfoten hat, kommt hinein.", "(Sie schnarchen. Einer spricht von Mrs. Norris. Gutes Kind.)", "schlafsaal", Vector3.ZERO, 0.0],
	["uhr", "Schloss", "Der Uhrenturm", "Tick. Tack. Ganz oben, neben der fetten Dame.", "Zwölf Meter Pendel. Und seit 1931 hat keiner die Spinnweben … hm. Das wäre dann ich.", "uhr", Vector3.ZERO, 0.0],
	["kueche", "Verborgenes", "Die Schlossküche", "Eine Birne, die kitzlig ist.", "Hundert Elfen. Und NIE hat einer erzählt, dass es hier warm ist.", "kueche", Vector3.ZERO, 0.0],
	["wunsch", "Verborgenes", "Der Raum der Wünsche", "Dreimal vorbeigehen, wo nichts ist.", "Eine Besenkammer von der GRÖSSE. Ich glaub, ich muss mich setzen.", "wuensche", Vector3.ZERO, 0.0],
	["schach", "Verborgenes", "Das Riesenschach", "Figuren, die größer sind als du.", "Zweiunddreißig Figuren. Und alle haben Staub hinter den Ohren.", "schach", Vector3.ZERO, 0.0],
	["haus_g", "Verborgenes", "Gemeinschaftsraum Gryffindor", "Eine Dame bewacht ihn. Sie singt.", "Rot. Alles rot. Und ÜBERALL Krümel.", "haus_g", Vector3.ZERO, 0.0],
	["haus_r", "Verborgenes", "Gemeinschaftsraum Ravenclaw", "Ein Adler stellt Fragen.", "Bücher auf dem Boden! Nach Farben sortiert, aber auf dem BODEN!", "haus_r", Vector3.ZERO, 0.0],
	["haus_h", "Verborgenes", "Gemeinschaftsraum Hufflepuff", "Klopf an das richtige Fass.", "Gemütlich. Sauber. Sie haben ABGETRETEN. Ich weine nicht.", "haus_h", Vector3.ZERO, 0.0],
	["haus_s", "Verborgenes", "Gemeinschaftsraum Slytherin", "Eine kahle Wand, tief unten.", "Grünes Licht, Ledersessel, Totenköpfe. Jemand hat hier GESCHMACK.", "haus_s", Vector3.ZERO, 0.0],
	["korridor3", "Verborgenes", "Der verbotene Korridor", "Betreten verboten. Also ist da etwas.", "Es schnarcht. Dreimal.", "verboten", Vector3.ZERO, 0.0],
	["turm", "Draußen", "Der Astronomieturm", "Höher geht es nicht.", "Von hier oben sieht das Schloss fast sauber aus.", "turm", Vector3.ZERO, 0.0],
	["hagrid", "Draußen", "Hagrids Hütte", "Kürbisse. Und etwas bellt.", "Er hat keine Fußmatte. Er hat nicht mal einen Fußboden.", "", Vector3(-34.2, -300, 27.2), 6.0],
	["weide", "Draußen", "Die Peitschende Weide", "Ein Baum mit schlechter Laune.", "Wir zwei verstehen uns. Wir mögen beide keine Kinder.", "", Vector3(46, -300, 36), 13.0],
	["boot", "Draußen", "Das Bootshaus", "Wo Erstklässler nass werden.", "Vierzig Boote. Und wer trocknet die ab? Eben.", "", Vector3(64, -300, 64), 7.0],
	["glas", "Draußen", "Die Gewächshäuser", "Scheiben, die von innen beschlagen.", "Ich putz die Scheiben nicht. Letztes Mal hat etwas zurückgewischt.", "", Vector3(40.5, -300, -22), 10.0],
	["eule", "Draußen", "Die Eulerei", "Man riecht es, bevor man es sieht.", "Hundert Eulen. Und alle zielen.", "", Vector3(-55, -300, -24), 6.0],
	["feld", "Draußen", "Das Quidditch-Feld", "Hier fallen Kinder vom Himmel.", "Vierzehn Kinder auf meinen Besen. Meinen BESEN.", "", Vector3(97, -300, 10), 7.0],
	["tor", "Draußen", "Das Schlosstor", "Der Weg nach draußen.", "Zwei geflügelte Schweine. Das sagt alles über diese Schule.", "", Vector3(0, -300, 116), 9.0],
	["huegel", "Draußen", "Der höchste Hügel", "Mit Aussicht auf den See.", "Hübsch. … Wehe, das hat jemand gehört.", "", Vector3(-28, -297, 74), 5.0],
	["wald", "Draußen", "Der Verbotene Wald", "Verboten steht sogar im Namen.", "Hier wischt keiner. Das merkt man sofort.", "", Vector3(-68, -300, 52), 5.0],
	["lichtung", "Draußen", "Die Lichtung des Einhorns", "Im Wald, wo es nachts hell ist.", "Glitzer. Das kriegt man NIE wieder raus.", "", Vector3(-117, -300, 34), 7.0],
	["nest", "Draußen", "Das Spinnennest", "Tief im Wald. Acht Augen. Mal hundert.", "Netze. In jeder Ecke Netze. Wie bei mir im Büro.", "", Vector3(-114, -300, 86), 8.0],
]
const LOHN := { 10: 10, 20: 20 }

var g
var fr
var _t := 0.0

func setup(game, f) -> void:
	g = game
	fr = f
	name = "Orte"

static func buch(g_) -> Dictionary:
	if not g_.ruf.wege.has("orte"):
		g_.ruf.wege["orte"] = {}
	return g_.ruf.wege["orte"]

func _process(dt: float) -> void:
	_t -= dt
	if _t > 0.0 or g == null or g.state != "play" or g.control_lock or g.in_cine or g.ui.dialog_active or fr.annex == null or g.active == null:
		return
	_t = 0.7
	var p: Vector3 = g.active.global_position
	var b := buch(g)
	var z: String = fr.annex.zone_of(p)
	for e in LISTE:
		if b.has(e[0]):
			continue
		var da: bool = z == e[5] if e[5] != "" else (absf(p.y - e[6].y) < 4.5 and Vector2(p.x - e[6].x, p.z - e[6].z).length() < e[7])
		if da:
			_gefunden(e, b)
			return

func _gefunden(e: Array, b: Dictionary) -> void:
	b[e[0]] = int(g.day)
	var n := b.size()
	g.audio.play("paper", -4.0)
	g.ui.toast("[b]Ort entdeckt:[/b] %s   [font_size=18]%d von %d[/font_size]" % [e[2], n, LISTE.size()], 2.8)
	var ka: bool = g.active == g.cat
	if not ka or e[0] == "schlaf":
		g.get_tree().create_timer(2.7).timeout.connect(func():   # erst der Ortsname, dann der Kommentar (sonst liegen sie übereinander)
			if is_instance_valid(g) and g.state == "play" and not g.ui.dialog_active:
				g.bubble(g.active, e[4], 3.6, 2.25 if not ka else 0.9))
	if LOHN.has(n):
		g.add_sickel(int(LOHN[n]), "%d Orte entdeckt" % n)
	elif n == LISTE.size():
		g.add_sickel(50, "Jeden Winkel des Schlosses gefunden")
		g.erfolge.gib("orte")

# Seite im Notizbuch
static func seite(g_) -> String:
	var b := buch(g_)
	var s := "[font_size=22][b]Entdeckte Orte: %d von %d[/b][/font_size]\n[i]Ein Hausmeister kennt jeden Winkel. Sagt er. Was noch fehlt, steht als Rätsel da.[/i]\n" % [b.size(), LISTE.size()]
	for gr in ["Schloss", "Verborgenes", "Draußen"]:
		var teil: Array = LISTE.filter(func(e): return e[1] == gr)
		s += "\n[font_size=20][b]%s[/b][/font_size]  [color=#7a5a20]%d von %d[/color]\n" % [gr, teil.filter(func(e): return b.has(e[0])).size(), teil.size()]
		for e in teil:
			s += "[color=#3a7a2a]✓[/color]  [b]%s[/b]\n" % e[2] if b.has(e[0]) else "[color=#9a8a6a]?   [i]%s[/i][/color]\n" % e[3]
	return s
