# Filchs Dienstpost (ab Jahr 2, wenn Mrs. Norris gerettet ist): am Schreibtisch täglich einen Beschwerdebrief schreiben.
# Drei Tonlagen zur Wahl, die Antwort kommt am nächsten Morgen mit der Eule. Vier Briefe je Schuljahr.
class_name Dienstpost
extends RefCounted

# Kapitel: [An, Anliegen, [[Tonlage, Antwort, Sickel, Lehrer, Schüler], …]]
const BRIEFE := {
	5: [
		["Prof. Gilderoy Lockhart, im Haus", "Ihre Autogramme kleben an MEINEN Wänden.", [
			["Höflich um Entfernung bitten", "„Lieber Fan! Danke für Ihren reizenden Brief. Anbei: 40 weitere Autogramme.“", 0, 1, 1],
			["Kleister in Rechnung stellen", "„Eine RECHNUNG? Wie charmant! Ich habe sie signiert. Sie ist jetzt mehr wert.“ Der Tagesprophet kauft sie.", 6, 0, 0],
			["Mit dem Mopp drohen", "„Ein Duell? Mit einem Mopp? Das wird Kapitel 9!“ Snape hat den Brief gelesen und gelächelt. Kurz.", 0, 3, 0]]],
		["Kwikzauber, Abteilung Reklamation", "Lektion eins funktioniert nicht. Die Feder liegt. Sie LIEGT.", [
			["Geld zurück verlangen", "„Sehr geehrter Kunde, wir erstatten die Hälfte. Die andere Hälfte war der Glaube an Sie.“", 8, 0, 0],
			["Nach Lektion zwei fragen", "„Lektion zwei setzt Lektion eins voraus. Lektion eins setzt Magie voraus.“", 0, 0, 1],
			["Behaupten, es sei für einen Freund", "„Bitte richten Sie Ihrem ‚Freund‘ aus: Üben, üben, üben. Und Grüße an die Katze.“", 2, 0, 0]]],
		["Familie Weasley, Fuchsbau", "Ihr AUTO wohnt in unserem Wald und hupt nachts.", [
			["Abschleppkosten fordern", "„Lieber Mr. Filch, bitte sagen Sie es nicht meiner Frau. A. Weasley.“ Beigelegt: alles, was er dabeihatte.", 7, 0, 0],
			["Es Mrs. Weasley sagen", "Ein Heuler. Nicht an Sie. Man hörte ihn trotzdem, und zwar im ganzen Schloss.", 0, 3, 3],
			["Fragen, was es frisst", "„Benzin, glaube ich. Das ist eine Muggelsuppe. Darf ich es besuchen?“", 0, 1, 1]]],
		["Prof. Sprout, Gewächshaus drei", "Die Alraunen schreien. Ich bin für RUHE zuständig.", [
			["Um Ruhe bitten", "„Das sind Babys, Argus. Aber hier, Ohrenschützer. Rosa war übrig.“", 0, 2, 0],
			["Nachsitzen für Alraunen", "„Ich habe ihnen den Brief vorgelesen. Zwei haben geweint. Sind Sie jetzt zufrieden?“", 0, -1, 2],
			["Ein Schlaflied vorschlagen", "„Es hat FUNKTIONIERT. Kommen Sie bitte jeden Abend.“ Dazu ein Honorar aus der Kräuterkasse.", 5, 2, 0]]]],
	6: [
		["Zaubereiministerium, Dementoren-Referat", "Ihre Leute hinterlassen EIS auf meinem Hof.", [
			["Streugut anfordern", "„Genehmigt: ein Sack Streusand. Lieferzeit: Juli.“ Beigelegt eine Aufwandsentschädigung.", 6, 0, 0],
			["Hausschuhe für Dementoren fordern", "„Unser Referat hat drei Stunden getagt. Sie haben keine Füße.“", 0, 2, 2],
			["Sie alle nachsitzen lassen", "„Der Brief wurde den Dementoren verlesen. Sie wirkten erstmals selbst bedrückt.“", 0, 1, 3]]],
		["Prof. R. J. Lupin, im Haus", "Einmal im Monat Haare auf dem Teppich. Nicht von der Katze.", [
			["Nach dem Hund fragen", "„Ein Hund. Ja. Genau. Sehr aufmerksam, Mr. Filch.“ Dabei lag eine Tafel Schokolade.", 0, 2, 0],
			["Eine Fusselbürste beilegen", "„Das ist das Netteste, was mir hier jemand geschenkt hat. Ich meine das ernst.“", 0, 4, 0],
			["Reinigung in Rechnung stellen", "Er hat sofort bezahlt. In sehr kleinen Münzen. Man fühlt sich ein bisschen schlecht.", 5, -1, 0]]],
		["Madam Rosmerta, Drei Besen", "Ein Schüler ohne Zettel war bei Ihnen. Es schwebte nur ein KOPF herein.", [
			["Um eine Zeugenaussage bitten", "„Ein Kopf? Schätzchen, freitags sehe ich hier sieben davon.“", 0, 0, 2],
			["Hausverbot für Köpfe fordern", "„Dann bliebe nur noch Hagrids Mantel als Gast.“ Dazu ein Gutschein, den Sie sofort verkauft haben.", 4, 0, 0],
			["Sie auf ein Butterbier einladen", "„Wie lieb. Bringen Sie die Katze mit.“ Mrs. Norris hat zugesagt.", 0, 2, 1]]],
		["Flourish & Blotts, Buchhandlung", "Ihr „Monsterbuch der Monster“ hat meinen Besen gefressen.", [
			["Ersatz fordern", "„Nehmen Sie bitte ALLES, nur keins zurück.“ Der Verkäufer hat Verbände an acht Fingern.", 8, 0, 0],
			["Nach einer Anleitung fragen", "„Man soll sie STREICHELN?! Wir hatten einen Käfig! Mit Stöcken!“", 0, 2, 1],
			["Ein zweites bestellen", "Kam an. Die beiden mögen sich. Das ist jetzt Hagrids Problem, und der weint vor Glück.", 0, 1, 2]]]],
	7: [
		["Madame Maxime, Beauxbatons-Kutsche", "Ihre Pferde trinken Whisky. Und danach treffen sie den Hof.", [
			["Um Windeln bitten", "„Monsieur! Meine Abraxas-Pferde tragen Seide oder NICHTS.“", 0, 1, 1],
			["Den Mist als Dünger verkaufen", "Professor Sprout zahlt gut. Die Kürbisse sind jetzt dauerhaft angeheitert.", 9, 1, 0],
			["Auf Französisch fluchen", "„Ihr Akzent ist grauenvoll. Ihre Wortwahl exquisit.“ Fleur hat den Brief gerahmt.", 0, 2, 2]]],
		["Kapitän Karkaroff, Durmstrang-Schiff", "Ihr Schiff tropft auf meinen Rasen.", [
			["Liegegebühr verlangen", "„In Durmstrang bezahlt man mit Respekt.“ Dabei lag trotzdem Geld. Angst wirkt offenbar.", 7, 0, 0],
			["Einen Eimer drunterstellen", "„Es ist ein SCHIFF, Hausmeister.“ Der Eimer war nach vier Minuten voll.", 0, 1, 2],
			["Um ein Autogramm von Krum bitten", "„Nur, wenn Sie auch eins geben.“ Krum sammelt Hausmeister. Niemand fragt nach.", 0, 0, 4]]],
		["Rita Kimmkorn, Tagesprophet", "Sie schreiben, ich hätte „Tränen in den verfallenen Augen“. Ich hatte STAUB.", [
			["Gegendarstellung fordern", "Schlagzeile: „VERFALLENER HAUSMEISTER BESTREITET GEFÜHLE“. Seite eins.", 0, -1, 3],
			["Exklusiv über Schmutz auspacken", "Drei Seiten über Kaugummi. Die beste Auflage seit Jahren. Honorar anbei.", 9, 0, 0],
			["Eine tote Käferin beilegen", "Sie hat seitdem nie wieder über Sie geschrieben. Seltsam. War doch nur ein Käfer.", 0, 3, 0]]],
		["Charlie Weasley, Drachenreservat", "Brandflecken. Im Rasen. Zwölf Meter breit.", [
			["Rasensamen verlangen", "„Kommt per Drache.“ Bitte nicht. Bitte ni– … es gibt neue Brandflecken.", 0, 0, 3],
			["Nach einer Stelle für Mrs. Norris fragen", "„Die Katze starrte das Weibchen nieder? Wir zahlen Beratungshonorar.“", 8, 0, 0],
			["Dem Drachen Nachsitzen geben", "„Hab es ihr vorgelesen. Sie hat gerülpst. Das ist Drachisch für Entschuldigung.“", 0, 2, 2]]]],
	8: [
		["Prof. Dolores Umbridge, Großinquisitorin", "Betreff: Erlass 98 klebt über Erlass 97 und verdeckt Erlass 43.", [
			["Mehr Nägel beantragen", "„Wie REIZEND, Argus. Genehmigt, *chrm chrm*.“ Das Papier riecht nach Katzentellern.", 6, -2, -1],
			["Einen Erlass gegen Erlasse vorschlagen", "Erlass 99: „Vorschläge sind verboten.“ Im Lehrerzimmer wurde ein Glas auf Sie erhoben.", 0, 4, 2],
			["Peitschen beantragen", "„Der Antrag liegt beim Minister.“ Da liegt er heute noch. McGonagall hat ihn unter ein Tischbein geschoben.", 0, -1, -2]]],
		["Weasleys Zauberhafte Zauberscherze", "Ihre Nasch-Schachteln sind auf MEINEN Boden erbrochen worden.", [
			["Reinigung in Rechnung stellen", "„Fair. Mit freundlichen Grüßen, F & G. PS: Bitte nicht am Umschlag lecken.“ Sie haben geleckt.", 8, 0, 1],
			["Um das Gegenmittel bitten", "„Orange Hälfte. Verraten Sie es keinem. Wir haben einen Ruf.“", 0, 0, 4],
			["Einen Putzmittel-Vertrag anbieten", "„Filchs Fleckentod“ verkauft sich prächtig. Ihr Gesicht ist auf der Flasche. Es wirkt abschreckend.", 10, -1, 2]]],
		["Prof. Flitwick, im Haus", "Sie haben ein Stück SUMPF stehen lassen. Mit Absicht. Hinter einer KORDEL.", [
			["Entfernung beantragen", "„Es war wirklich gute Zauberei, Argus.“ Es bleibt.", 0, 1, 0],
			["Eintritt nehmen", "Ein Schild, eine Kasse, vierzig Besucher am Tag. Der beste Einfall Ihres Lebens.", 9, 0, 2],
			["Einen Frosch hineinsetzen", "„Er heißt jetzt Argus junior. Er quakt, wenn jemand rennt.“", 0, 3, 1]]],
		["Minister C. Fudge, persönlich", "Bei uns wird behauptet, Sie-wissen-schon-wer sei zurück. Wer wischt dann?", [
			["Um Beruhigung bitten", "„Alles bestens! Alles BESTENS!“ Die Schrift ist sehr zittrig.", 0, 1, 0],
			["Gefahrenzulage fordern", "„Es besteht KEINE Gefahr. Anbei die Gefahrenzulage.“", 9, 0, 0],
			["Ihm eine Mütze stricken", "Ein melonengroßes Loch war drin. Er trägt sie trotzdem. Unter der Melone.", 0, 2, 2]]]],
	9: [
		["Prof. Horace Slughorn, im Haus", "Kandierte Ananas. Im Teppich. Vom Weihnachtsempfang.", [
			["Rechnung schicken", "„Aber natürlich, Arthur!“ Bezahlt wurde Arthur. Arthur sind Sie.", 7, 0, 0],
			["Um eine Einladung bitten", "„Der Slug-Klub wäre entzückt, Angus!“ Sie standen drei Stunden neben einem Vampir. Er war auch einsam.", 0, 4, 0],
			["Die Ananas zurückschicken", "Er hat sie gegessen. Er hat sich BEDANKT.", 0, 1, 2]]],
		["Borgin & Burkes, Nokturngasse", "Ein Schrank von Ihnen steht im siebten Stock. Er KLOPFT.", [
			["Nach dem Lieferschein fragen", "„Wir kennen keinen Schrank. Wir kennen keinen Malfoy. Warum fragen Sie nach Malfoy?“", 0, 2, 0],
			["Den Schrank verkaufen wollen", "„Bitte NICHT anfassen.“ Dazu Schweigegeld. Sie haben den Brief Dumbledore gegeben. Er hat genickt.", 9, 1, 0],
			["Reinklettern und zurückklopfen", "Es hat jemand „Entschuldigung“ gesagt. Sie haben die Tür wieder zugemacht.", 0, 0, 3]]],
		["Minister Rufus Scrimgeour", "Ihr Geheimnisdetektor „Rainer“ piept bei Zahnpasta.", [
			["Umtausch fordern", "„Rainer ist das neueste Modell.“ Rainer hat beim Vorlesen gepiept.", 0, 1, 2],
			["Rainer für einen Orden vorschlagen", "Orden abgelehnt. Prämie bewilligt. Rainer trägt jetzt eine Schleife.", 8, 0, 1],
			["Nach Verstärkung fragen", "„Zwei Auroren sind unterwegs.“ Eine hat rosa Haare und ist über Ihren Eimer gefallen.", 0, 3, 1]]],
		["Prof. Trelawney, Nordturm", "Flaschen. Leere. Im Treppenhaus. Sehr viele.", [
			["Diskret fragen", "„Ich SAH, dass Sie schreiben würden!“ Der Brief kam vor Ihrem an.", 0, 2, 1],
			["Pfand kassieren", "Kochsherry, 61 Flaschen. Aberforth nimmt sie zurück.", 10, 0, 0],
			["Sich die Zukunft lesen lassen", "„Ich sehe … einen Boden. Er ist schmutzig.“ Verdammt, sie ist gut.", 0, 1, 3]]]],
	10: [
		["Aurorenbüro, z. Hd. H. Potter", "Ihr Sohn James hat Ihre alte KARTE. Ich will sie sehen.", [
			["Streng nach Dienstvorschrift", "„Er hat sie aus meinem Schreibtisch geklaut. Bitte drei Stunden Nachsitzen. Und Mr. Filch? Danke.“", 0, 3, 0],
			["Alte Rechnungen beilegen", "Sieben Jahre Fußspuren, 41 Ratten, ein fliegendes Auto. Er hat alles bezahlt. Mit Trinkgeld.", 12, 0, 0],
			["Fragen, wie es ihm geht", "Zwei Seiten. Über die Kinder. Sie haben sie zweimal gelesen. Wegen der Handschrift.", 0, 4, 2]]],
		["Weasleys Zauberhafte Zauberscherze, G. Weasley", "Ihre Stinkbomben stinken nicht mehr wie früher.", [
			["Qualität bemängeln", "„Endlich merkt es einer. Anbei der Jahrgang 91. Vorsicht.“ Es roch nach damals.", 0, 0, 4],
			["Rezept von früher verkaufen", "„Aus der konfiszierten Originalkiste?! Sie sind ein Schatz.“ Und ein Beutel Sickel.", 12, 0, 1],
			["Kondolieren. Spät.", "„Er hätte gelacht, dass ausgerechnet Sie schreiben. Danke. Wirklich.“", 0, 5, 3]]],
		["Schulleiterin McGonagall", "Sie haben mir zum achten Mal RENTE angeboten.", [
			["Ablehnen", "„Gott sei Dank.“ Mehr stand da nicht.", 0, 5, 0],
			["Mehr Gehalt verlangen", "„Seit 1973 überfällig. M. McG.“ Mit Nachzahlung.", 15, 0, 0],
			["Einen Lehrling vorschlagen", "„Finden Sie erst einen, der freiwillig bleibt.“ Teddy Lupin hat zwei Tage durchgehalten. Rekord.", 0, 2, 3]]],
		["Zaubereiministerium, Denkmalpflege", "Der Riss in der Westwand ist von der SCHLACHT. Er wird immer noch verputzt.", [
			["Der Riss soll bleiben", "„Dem Antrag wird stattgegeben.“ Jetzt hängt ein kleines Schild daneben. Sie polieren es dienstags.", 0, 4, 2],
			["Material abrechnen", "Dreizehn Säcke Putz, ein Mopp, ein Paar Knie. „Knie sind nicht erstattungsfähig.“", 10, 0, 0],
			["Führungen anbieten", "„Hier habe ich gewischt“, sagen Sie. Die Erstklässler machen große Augen.", 4, 1, 4]]]],
}

var g
var w: Dictionary

func _init(game) -> void:
	g = game
	w = g.ruf.wege

static func aktiv(kap: int) -> bool:
	return kap >= 5 and kap <= 10

func geschrieben() -> int:
	return int(w.get("post_n", 0))

func _naechster() -> int:                # Nummer des nächsten Briefs in diesem Schuljahr, -1 = alle weg
	var i := int(w.get("post_%d" % int(g.chapter), 0))
	return i if BRIEFE.has(int(g.chapter)) and i < BRIEFE[int(g.chapter)].size() else -1

func stand() -> String:
	var n := _naechster()
	var s := "[b]Dienstpost[/b] (Schreibtisch im Büro)\n"
	if w.has("post_offen"):
		return s + "Eine Eule ist unterwegs. Antwort morgen früh.\n"
	if n < 0:
		return s + "Alle Beschwerden dieses Schuljahrs sind raus. Vorerst.\n"
	return s + "Offene Beschwerde: [b]%s[/b]\n[i]„%s“[/i]\n" % [BRIEFE[int(g.chapter)][n][0], BRIEFE[int(g.chapter)][n][1]]

func schreiben() -> void:
	var kap := int(g.chapter)
	var n := _naechster()
	if w.has("post_offen") or g.day_done.has("post"):
		g.ui.toast("Die Eule ist noch unterwegs. Morgen früh kommt die Antwort.", 2.4)
		return
	if n < 0:
		g.ui.toast(["Alle Beschwerden sind raus. Filch fühlt sich leer.", "Kein Papier mehr. Alles für Beschwerden draufgegangen.", "Die Schuleulen verstecken sich, wenn Filch zum Stift greift."].pick_random(), 2.6)
		return
	var b: Array = BRIEFE[kap][n]
	var c: int = await g.choose("Dienstpost", (b[2] as Array).map(func(o): return o[0]) + ["Später"], "[b]An:[/b] %s\n[b]Betreff:[/b] %s\n\n[i]In welchem Ton?[/i]" % [b[0], b[1]])
	if c < 0 or c >= b[2].size():
		return
	w["post_offen"] = [kap, n, c]
	w["post_%d" % kap] = n + 1
	g.day_done["post"] = 1
	g.audio.play("stempel")
	g.bubble(g.filch, ["Hochachtungsvoll. Mit Betonung auf ACHTUNG.", "STEMPEL drauf. Jetzt ist es amtlich.", "Noch ein Ausrufezeichen. Nein. Drei.", "So. Den liest der nie wieder ohne Zittern."].pick_random(), 2.6, 2.25)

# am nächsten Morgen (Ruf.on_new_day)
func zustellen() -> void:
	if not w.has("post_offen"):
		return
	var o: Array = w.post_offen
	w.erase("post_offen")
	var b: Array = BRIEFE.get(int(o[0]), [])[int(o[1])] if BRIEFE.has(int(o[0])) else []
	if b.is_empty():
		return
	var a: Array = b[2][int(o[2])]
	w["post_n"] = geschrieben() + 1
	g.audio.play("paper")
	g.control_lock = true
	await g.ui.show_card("Eulenpost", str(b[0]), "%s" % a[1], 6.0)
	g.control_lock = false
	if int(a[2]) > 0:
		g.add_sickel(int(a[2]), "Dienstpost")
	if int(a[3]) != 0:
		g.add_ansehen(float(a[3]), "Dienstpost: %s" % str(b[0]).get_slice(",", 0))
	if int(a[4]) != 0:
		g.ruf.add("schueler", float(a[4]), "Der Brief macht die Runde")
	if geschrieben() >= 12:
		g.erfolge.gib("post")
