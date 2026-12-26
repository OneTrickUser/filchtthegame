# Filchs Strafkartei: für jeden erwischten Schüler eine Karteikarte, sortiert in vier Schubladen (Notizbuch, Seite „Kartei“).
# Karten gibt es beim Ermahnen von Schuldigen und auf Nachtpatrouille. Wie die Plaketten gilt sie für alle Spielstände.
class_name Kartei
extends RefCounted

const FACH := ["Allgemeine Ferkeleien", "Potter & Anhang", "Slytherin (vertraulich, sonst ist Snape sauer)", "Weasley, F. & G. (eigener Schrank beantragt)"]
# [Schublade, ab Kapitel, Name, Tat, Strafe]
const KARTEN := [
	[0, 1, "Abbott, Hannah", "Auf frisch Gewischtem geniest.", "Nachgewischt. Mit Taschentuch. Ihrem."],
	[0, 1, "Finnigan, Seamus", "Wollte Wasser in Rum verwandeln. Augenbrauen weg, Decke schwarz.", "Decke geschrubbt. Augenbrauen: Eigenverschulden."],
	[0, 1, "Thomas, Dean", "Hat einen „Fußball“ dabei. Der Ball bewegt sich NICHT. Höchst verdächtig.", "Ball eingezogen. Beobachtet. Tut nichts."],
	[0, 1, "Brown, Lavender", "Kichern. 14 Minuten am Stück.", "Ausgekichert. Dauerte weitere 14 Minuten."],
	[0, 1, "Unbekannt (Hufflepuff)", "Hat sich entschuldigt, BEVOR er etwas getan hat.", "Trotzdem aufgeschrieben. Das kommt schon noch."],
	[0, 1, "Smith, Zacharias", "Hat gefragt, ob ich „der Hausmeister oder der Geist“ bin.", "Drei Stunden Geist gespielt. Er weint jetzt."],
	[0, 2, "Clearwater, Penelope", "Mit einem Vertrauensschüler hinter dem Wandteppich. Beide „suchten eine Motte“.", "Motte gefunden. War meine."],
	[0, 2, "Boot, Terry", "Buch im Klo gelesen. Vier Stunden. Es gibt nur DREI Kabinen.", "Buch eingezogen. Kapitel 9 ist wirklich gut."],
	[0, 3, "MacDougal, Morag", "Hat Mrs. Norris „Miezi“ genannt.", "Lebenslang."],
	[0, 5, "Creevey, Colin", "Hat mich fotografiert. Beim Popeln.", "Film eingezogen. Abzug behalten. Gutes Licht."],
	[0, 5, "Lovegood, Luna", "Sagt, in meinem Mopp wohnt ein Schlickschlupf.", "Keine Strafe. Habe nachgesehen. Mopp jetzt draußen."],
	[0, 6, "Edgecombe, Marietta", "Petzt.", "Ausnahmsweise: Keks."],
	[0, 7, "Diggory, Cedric", "Hat den Eimer umgestoßen – und SELBST aufgewischt.", "Karte ungültig. Ich hebe sie trotzdem auf."],
	[0, 8, "Chang, Cho", "Geweint. Auf trockenem Boden.", "Eimer hingestellt. Nichts gesagt."],
	[1, 1, "Potter, Harry", "Nachts unterwegs. Behauptet, er sei „schlafgewandelt“. Mit Schuhen.", "Pokale poliert."],
	[1, 1, "Weasley, Ronald", "Schnecke. Oder Wurst. Lag jedenfalls auf der Treppe.", "Hat sie aufgegessen, bevor ich fragen konnte."],
	[1, 1, "Granger, Hermine", "Hat mich verbessert. Es heißt „der Butter“. SAGT SIE NICHT.", "Hausordnung abschreiben. Hat sie freiwillig zweimal."],
	[1, 1, "Longbottom, Neville", "Passwort vergessen. Kröte vergessen. Vergessen, was er vergessen hat.", "Strafe vergessen. Alle beide."],
	[1, 2, "Potter, Harry (2)", "„Habe nur einen Troll besiegt.“ JEDER hat eine Ausrede.", "Flur gewischt. Es war viel Troll."],
	[1, 5, "Weasley, Ronald (2)", "Mit einem AUTO in einen Baum. Auf dem GRUNDSTÜCK.", "Pokale. Mit Schneckenschleim. Zweimal."],
	[1, 5, "Weasley, Ginny", "Malt mit roter Farbe an Wände und kann sich nicht erinnern.", "Fall ist mir zu gruselig. Abgelegt unter „Farbe“."],
	[1, 6, "Potter, Harry (3)", "Hat seine Tante aufgeblasen. Außerhalb meiner Zuständigkeit.", "Trotzdem Respekt. Trotzdem Klo putzen."],
	[1, 7, "Granger, Hermine (2)", "Will HAUSELFEN bezahlen. Und wer bezahlt MICH?", "Beitritt geprüft. Anstecker kostet zwei Sickel. Abgelehnt."],
	[1, 8, "Longbottom, Neville (2)", "Hat zurückgeschaut. Mit Absicht.", "Ich hab weggeschaut. Kommt nicht wieder vor."],
	[1, 9, "Potter, Harry (4)", "Kommt mit blutiger Nase zu spät. Fragt, ob er noch Nachtisch kriegt.", "Nein."],
	[2, 1, "Malfoy, Draco", "„Mein Vater wird davon erfahren.“ (Strichliste: 31)", "Vater erfahren lassen. Vater hat gelacht."],
	[2, 1, "Crabbe, Vincent", "Steckte in der Kuchenklappe. Vorwärts.", "Geölt. Geschoben. Klappe gereinigt."],
	[2, 1, "Goyle, Gregory", "Steckte in der Kuchenklappe. Rückwärts. Selber Tag.", "Tür zugemacht. Bis zum Abendessen."],
	[2, 3, "Parkinson, Pansy", "Hat der Rüstung im Korridor Lippenstift angemalt.", "Rüstung sieht besser aus. Bleibt."],
	[2, 7, "Malfoy, Draco (2)", "War zehn Minuten lang ein Frettchen.", "Käfig angeboten. Der Lehrer wollte ihn lieber werfen."],
	[2, 8, "Malfoy, Draco (3)", "Trägt jetzt ein Abzeichen und schreibt SELBER Strafzettel.", "Seine Karteikarten sind schöner als meine. Hasse ihn."],
	[3, 1, "Weasley, F. (oder G.)", "Klositz verschickt. Per Eule. Die Eule hat gekündigt.", "Klositz zurückgefordert. War nicht unserer."],
	[3, 1, "Weasley, G. (oder F.)", "Behauptet, er sei der andere.", "Beide bestraft. Trifft nie den Falschen."],
	[3, 2, "Weasley, F. & G.", "Schublade „Konfisziert und höchst gefährlich“ geöffnet. Etwas fehlt. Ein altes, leeres Pergament.", "War ja leer. Glück gehabt."],
	[3, 3, "Weasley, F. & G.", "Schneebälle, die Professor Quirrells Turban verfolgen.", "Ungern bestraft. Einer hat getroffen und etwas hat „Au“ gesagt."],
	[3, 5, "Weasley, F. & G.", "Haben sich im Korridor „Platz für den Erben Slytherins!“ zugerufen.", "Haben mir einen Schrecken eingejagt. Steht hier nicht. Durchstreichen!"],
	[3, 6, "Weasley, F. & G.", "Stinkbombe im Büro. Während ich DRIN war. Beim ESSEN.", "Suppe weggeworfen. Büro gelüftet. Seit drei Wochen."],
	[3, 7, "Weasley, F. & G.", "Bärte. Lange, weiße Bärte. Wollten ins Turnier.", "Bärte sind Strafe genug. Hab auch einen verlangt. Steht mir."],
	[3, 8, "Weasley, F. & G.", "SUMPF. IM DRITTEN STOCK.", "Akte geschlossen. Sie sind weggeflogen."],
	[3, 9, "Weasley, F. & G.", "Nichts.", "Es ist so still auf den Fluren. Ich hasse das."],
]

var g
var hat: Array = []          # Nummern der gefundenen Karten

func _init(game) -> void:
	g = game
	for n in g._progress().get("kartei", []):
		if int(n) < KARTEN.size() and not hat.has(int(n)):
			hat.append(int(n))

# chance 0…1; gezogen wird nur, was zum Schuljahr passt (Zwillinge fehlen ab Jahr 6 – bis auf ihre letzte Karte)
func neu(chance := 1.0) -> int:
	var k := int(g.chapter)
	if k > 10:                 # Nachtschicht: alle Jahre
		k = 10
	if randf() > chance:
		return -1
	var frei: Array = range(KARTEN.size()).filter(func(i): return not hat.has(i) and KARTEN[i][1] <= maxi(k, 1))
	if frei.is_empty():
		return -1
	# lieber erst die Karten des laufenden Schuljahrs
	var jetzt: Array = frei.filter(func(i): return KARTEN[i][1] == k)
	var n: int = (jetzt if not jetzt.is_empty() and randf() < 0.6 else frei).pick_random()
	hat.append(n)
	var p: Dictionary = g._progress()
	p["kartei"] = hat
	g._store_progress(p)
	_zeigen(n)
	if hat.size() == KARTEN.size():
		g.erfolge.gib("kartei")
	return n

func _zeigen(n: int) -> void:
	await g.get_tree().create_timer(1.5).timeout       # erst die Ansehen-Meldung
	g.audio.play("stempel", -8.0)
	g.ui.toast("[b]Strafkartei:[/b] %s\n[i]%s[/i]  (%d/%d)" % [KARTEN[n][2], KARTEN[n][3], hat.size(), KARTEN.size()], 4.2)

func seite() -> String:
	var s := "[font_size=22][b]Strafkartei: %d von %d Karten[/b][/font_size]\n[i]Wer Mist baut, kommt in die Schublade. Neue Karten gibt es für Ermahnungen (nur bei Schuldigen) und auf Nachtpatrouille.[/i]\n" % [hat.size(), KARTEN.size()]
	for f in FACH.size():
		var alle: Array = range(KARTEN.size()).filter(func(i): return KARTEN[i][0] == f)
		var da: Array = alle.filter(func(i): return hat.has(i))
		s += "\n[font_size=20][b][color=#7a2a1a]%s[/color][/b][/font_size]  [font_size=15][color=#7a6a52]%d/%d[/color][/font_size]\n" % [FACH[f], da.size(), alle.size()]
		if da.is_empty():
			s += "[color=#7a6a52][i]Noch leer. Verdächtig.[/i][/color]\n"
		for i in da:
			var e: Array = KARTEN[i]
			s += "[b]%s[/b]\n[color=#4a3420]Tat: %s[/color]\n[font_size=16][color=#6a4a2a]Strafe: %s[/color][/font_size]\n" % [e[2], e[3], e[4]]
	return s
