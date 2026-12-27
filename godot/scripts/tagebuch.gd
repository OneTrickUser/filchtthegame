# Filchs Tagebuch: am Ende jedes Tages schreibt er auf, was wirklich passiert ist (aus day_done, Wetter und Bilanz) – in seinen Worten.
# Liegt in ruf.wege.tb, also im Spielstand. Notizbuch, Reiter „Tagebuch“.
class_name Tagebuch
extends RefCounted

const MAX := 14
const ZAEHLER := ["erm", "wisch", "rep", "conf", "sickel", "ko", "laut", "weg"]

const WETTER := {
	"regen": ["Regen. Dreihundert Kinder, sechshundert Schuhe, null Fußmatten im Kopf.", "Es hat geregnet. Draußen. Und dank gewisser SCHÜLER auch drinnen.", "Regen. Mein Knie hat's zuerst gewusst. Mein Knie hätte Wahrsagen unterrichten sollen."],
	"nebel": ["Nebel. Zweimal ein Gebüsch verwarnt.", "Nebel. Ich habe jemanden am Kragen gepackt. Es war eine Statue. Sie hat nichts gestanden.", "So viel Nebel, dass selbst Mrs. Norris den Napf suchen musste. Kurz."],
	"klar": ["Sonne. Da sieht man jeden Fleck.", "Schönes Wetter. Widerlich.", "Trocken. Das hält keine Stunde.", "Klarer Himmel. Alle fröhlich. Ich war dagegen."],
	"schnee": ["Schnee. Weiß, sauber, still. Bis halb neun. Dann kamen SIE.", "Es schneit. Dumbledore hat gesagt, ich soll mich mal hineinlegen. Ich bin fünf Minuten nicht hochgekommen."],
}
# was der Tag gebracht hat – das Wichtigste zuerst
const TAGE := [
	["fall", ["Einen Fall gelöst. Sie nennen mich jetzt Kommissar. Also: ICH nenne mich jetzt Kommissar.", "Heute jemanden ÜBERFÜHRT. Mit Lupe. Und mit Katze. Vor allem mit Katze."]],
	["ht", ["Turnier! Monsieur Balai hat meinen Mopp „rustikal“ genannt. Ich habe seinen Schnurrbart „vorübergehend“ genannt."]],
	["peeves_boss", ["Peeves BESIEGT. Mit eigenen Händen. Ich habe danach allein getanzt. Zwei Takte."]],
	["bt_schnatz", ["Den Übungsschnatz gefangen. Ich. ARGUS FILCH. Mit den bloßen Händen. Potter hat zugeschaut, glaub ich. Hoff ich."]],
	["auto_f", ["Auto gefahren. Dienstlich. Den Umweg um den See auch.", "Das Auto hat heute von selbst gebremst, als eine Ente kam. Mehr Anstand als ganz Slytherin."]],
	["bt", ["Einen Schulbesen geprüft. Von oben sieht das Schloss fast sauber aus.", "Geflogen. Freiwillig wäre übertrieben. Aber KEINER hat es gesehen, das ist die Hauptsache."]],
	["tor", ["Torwache. Eine Unterschrift war von „Merlin“. Ich hab trotzdem kurz nachgeschaut, ob er auf der Liste steht.", "Zettel kontrolliert. „DARF NICHT“ ist der schönste Stempel, den wir haben. Ich hab ihn sauber gemacht. Mit der Zahnbürste."]],
	["stern", ["Auf dem Turm gewesen. Sterne geguckt. Man kann sie nicht wischen. Schade eigentlich.", "Ein Sternbild benannt. Professor Sinistra hat geseufzt. Vor Begeisterung, denke ich."]],
	["fern", ["Durchs Fernrohr geschaut. Sie fühlen sich unbeobachtet. Das war einmal."]],
	["fuehrung", ["Schlossführung. Sechs Kinder. Eins hat gefragt, ob ich echt bin. Ich weiß es nicht mehr.", "Kinder durchs Schloss geführt. Eins wollte bleiben. Wir haben beide geschwiegen."]],
	["chor", ["Chorprobe. Vier Rüstungen, ein Taktstock, keine Schüler. So sollte die ganze Schule sein.", "Dirigiert. Es ist wie Schimpfen, nur mit Applaus."]],
	["schach", ["Schach gewonnen. Danach zwei Stunden Marmor zusammengekehrt. Es war beides schön.", "Gegen Stein gespielt. Der König redet zu viel. Aber er hört zu, wenn man wischt."]],
	["rohr", ["Rohrbruch im Mädchenklo. Myrte hat geweint, ich hab gedreht. Am Ende war einer von uns trocken.", "Wieder die Rohre. Wer so etwas baut, hat Rohre GEHASST. Oder Hausmeister."]],
	["ku_dienst", ["Küchendienst. Zwölf Platten, drei Minuten, ein Geschirrtuch. Sie nennen mich „Sir“. Alle. Ununterbrochen.", "Das Essen oben war heute pünktlich. Rate mal, warum. Es rät ja keiner."]],
	["ku_fisch", ["Fisch gegessen. Selbst gefangen, fremd gebraten. Mrs. Norris hat mir die Gräten überlassen."]],
	["an_freund", ["Dem Riesenkraken einen Fisch gegeben. Er hat ihn angenommen. Mit ANSTAND. Bei dem lernt keiner was, der bringt es schon mit."]],
	["an_n", ["Am See gesessen. Rute, Kiste, Mrs. Norris. Zwanzig Minuten lang hat keiner meinen Namen gerufen.", "Geangelt. Der See ist voll. Nicht mit Fisch."]],
	["sprechtag", ["Elternsprechtag. Jetzt weiß ich endlich, WOHER die das haben.", "Drei Eltern hatte ich im Büro. Der Stuhl ist noch warm. Ich fasse ihn nicht an."]],
	["nachsitzen", ["Vier zum Nachsitzen. Einer hat geweint. Es war NICHT ich. Es war Rührung.", "Nachsitzen beaufsichtigt. Schönste Stunde der Woche. Wie Kino, nur mit Eimern."]],
	["ho", ["Eine eigene Regel aufgehängt. Sie haben sie GELESEN. Manche sogar laut.", "Neue Regel an der Wand. Der Nagel hält. Die Disziplin nicht."]],
	["schiri", ["Ich durfte pfeifen. ICH. PFEIFEN. Beim Quidditch! Beide Seiten hassen mich. Gerecht."]],
	["kwik", ["Kwikzauber geübt. Es hat GERAUCHT. Der Ärmel, aber immerhin.", "Eine Lektion Fernkurs. Die Feder hat sich bewegt. Es zog auch ein bisschen."]],
	["kb_sieg", ["Mrs. Norris hat es dem orangen Vieh gezeigt. Ich bin so stolz, ich habe es zweimal aufgeschrieben. Mrs. Norris hat es dem orangen Vieh gezeigt."]],
	["strafarbeit", ["Strafarbeit im Wald. Alle wieder mitgebracht. Man hat mich trotzdem gefragt, warum."]],
	["einhorn", ["Ein Einhorn gesehen. Es hat mich angeschaut und ist gegangen. Kenne ich."]],
	["denkarium", ["Dumbledore hat mir die Schüssel gezeigt. Alte Sachen. Ich will nicht drüber reden. Es hat geregnet darin."]],
	["thestral", ["Die Unsichtbaren gefüttert. Etwas hat mir die Hand abgeleckt. Oder es war Hagrid."]],
	["schnee", ["Schneeballschlacht. Ich habe NICHT gelacht. Das war ein Husten."]],
	["wr_wisch", ["Hinter der Wand war wieder dieser Raum. Voll Gerümpel. Ich habe darin gewischt. Es war WUNDERSCHÖN."]],
	["post", ["Dumbledore hat Post geschickt. Er schreibt „bitte“. Das macht mich misstrauisch."]],
	["sc_tonne", ["Die Mülltonne geleert. Ein Gebiss drin. Fremdes. Leider zu klein."]],
	["halle", ["Festessen in der Halle. Danach habe ich Kartoffelbrei von der DECKE gekratzt."]],
	["peeves_chaos", ["Peeves war heute auf meiner Seite. Es hat sich falsch angefühlt. Und gut."]],
	["suess", ["Im Honigtopf gewesen. Wegen einer Kontrolle. Die Kontrolle war mit Karamell."]],
	["zonko", ["Bei Zonko gewesen. Alles verboten. Alles gekauft."]],
	["tribuene", ["Die Tribüne geputzt. Unter Reihe vier wohnt jetzt etwas."]],
	["fleisch", ["Den großen Hund gefüttert. Alle drei Enden."]],
]
const VORFALL := {
	"niffler": "Ein Niffler hatte meinen SCHLÜSSELBUND. Meinen! In seiner TASCHE! Die er am BAUCH hat!",
	"kroeten": "Zehn Kröten. Im Korridor. Im Eimer. In der Suppe von irgendwem. Ich habe nichts gesagt.",
	"wichtel": "Wichtel. Blau, klein, bissig. Wie Erstklässler, nur ehrlicher.",
	"flut": "Rohrbruch. Das Wasser stand bis zu den Knien. Mrs. Norris stand auf MIR.",
	"buecher": "Die Bücher haben gebissen. Endlich fassen die Schüler sie mal vorsichtig an.",
}
const NICHTS := ["Nichts passiert. GAR nichts. Verdächtig.", "Ein ruhiger Tag. Ich habe dreimal nachgesehen, ob alle noch leben. Leider ja.", "Heute wenig geschafft. Ich habe die Wand angesehen. Die Wand hat gewonnen."]
const NORRIS := ["Mrs. Norris hat mir eine Maus aufs Kissen gelegt. Eine halbe. Sie teilt.", "Mrs. Norris schläft auf meinen Füßen. Die Füße schlafen auch.", "Mrs. Norris hat heute jemanden so lange angeschaut, bis er gestanden hat. Es ging um 1983.",
	"Mrs. Norris hat geniest. Ich habe eine Stunde gewacht.", "Habe Mrs. Norris vorgelesen. Hausordnung, Paragraph 12 bis 60. Sie ist erst bei 58 eingeschlafen.", "Mrs. Norris findet, ich soll früher ins Bett. Sie hat recht. Sie hat IMMER recht."]
const SCHLUSS := ["Morgen wird es schlimmer.", "Knie: schlecht. Laune: passend.", "Licht aus.", "So. Mopp trocknet. Ich auch.", "Die Ketten sind geölt. Für alle Fälle.", "Ende. Tinte ist teuer."]

static func _stand(g) -> Dictionary:
	var r := {}
	for k in ZAEHLER:
		r[k] = Bilanz.wert(g, k)
	return r

# wird aufgerufen, BEVOR der neue Tag beginnt
static func schreiben(g) -> void:
	if g.ruf == null or int(g.chapter) < 3 or int(g.chapter) > 10:
		return
	var jetzt := _stand(g)
	var alt: Dictionary = g.ruf.wege.get("tb_s", {})
	g.ruf.wege["tb_s"] = jetzt
	var plus := func(k: String) -> int: return maxi(0, int(round(float(jetzt[k]) - float(alt.get(k, jetzt[k])))))
	var liste: Array = g.ruf.wege.get("tb", [])
	var zuvor := ""
	for e in liste.slice(-4):
		zuvor += str(e.t)
	var neu := func(a: Array) -> String:      # nichts, was gerade erst dastand
		var frei := a.filter(func(x): return not zuvor.contains(x))
		return (frei if not frei.is_empty() else a).pick_random()
	var w: String = "schnee" if (g.castle and g.grounds and g.grounds.winter) or int(g.chapter) == 3 else (g.wetter.art if g.wetter else "klar")
	var teile: Array = [neu.call(WETTER.get(w, WETTER.klar))]
	var va := String(g.day_done.get("vf_art", ""))
	if VORFALL.has(va):
		teile.append(VORFALL[va] + ("" if g.day_done.has("vorfall") else " Noch nicht erledigt. Das bleibt unter uns."))
	for t in TAGE:
		if teile.size() >= 4:
			break
		if g.day_done.has(t[0]):
			teile.append(neu.call(t[1]))
	var ko: int = plus.call("ko")
	if ko > 0:
		teile.append("Im Krankenbett aufgewacht. Pomfrey sagt, ich soll mich schonen. Vor WEM, hat sie nicht gesagt.")
	var zahlen: Array = []
	var erm: int = plus.call("erm"); var wisch: int = plus.call("wisch"); var rep: int = plus.call("rep"); var conf: int = plus.call("conf"); var laut: int = plus.call("laut"); var geld: int = plus.call("sickel")
	if wisch > 0: zahlen.append("%d %s weggemacht" % [wisch, "Fleck" if wisch == 1 else "Flecken"])
	if erm > 0: zahlen.append("%d Schüler angeschrien" % erm)
	if conf > 0: zahlen.append("%d %s konfisziert" % [conf, "Sache" if conf == 1 else "Sachen"])
	if rep > 0: zahlen.append("%d-mal etwas repariert" % rep)
	if teile.size() == 1 and zahlen.is_empty():
		teile.append(neu.call(NICHTS))
	if not zahlen.is_empty():
		var z: String = zahlen[0] if zahlen.size() == 1 else ", ".join(zahlen.slice(0, -1)) + " und " + zahlen[-1]
		teile.append(z + ("." if geld <= 0 else ". Lohn: %d Sickel." % geld))
		teile[-1] = teile[-1][0].to_upper() + teile[-1].substr(1)
	if laut >= 40:
		teile.append("Heiser.")
	teile.append(neu.call(NORRIS) if randf() < 0.6 or not zuvor.contains("Mrs. Norris") else neu.call(SCHLUSS))
	liste.append({ "k": int(g.chapter), "d": int(g.day), "t": " ".join(teile) })
	while liste.size() > MAX:
		liste.pop_front()
	g.ruf.wege["tb"] = liste

const JAHR := { 3: 1, 4: 1, 5: 2, 6: 3, 7: 4, 8: 5, 9: 6, 10: 7 }
static func seite(g) -> String:
	var s := "[font_size=22][b]Tagebuch von Argus Filch[/b][/font_size]\n[font_size=16][i]PRIVAT. Wer das liest, putzt. Wer das liest und LACHT, putzt mit der Zahnbürste.[/i][/font_size]\n\n"
	var liste: Array = g.ruf.wege.get("tb", []) if g.ruf else []
	if liste.is_empty():
		return s + "Noch leer. Er schreibt abends, bevor ein neuer Tag beginnt: im Büro schlafen, bis es wieder hell ist."
	var hand := "[font=res://fonts/Caveat-Bold.woff][font_size=25]"
	for i in range(liste.size() - 1, -1, -1):
		var e: Dictionary = liste[i]
		s += "[b][color=#7a2a1a]Jahr %d, Tag %d[/color][/b]\n%s%s[/font_size][/font]\n\n" % [JAHR.get(int(e.k), 1), int(e.d), hand, e.t]
	return s
