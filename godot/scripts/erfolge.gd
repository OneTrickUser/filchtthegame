# Filchs Plaketten (Erfolge): kleine Messingschilder, die sich Argus Filch selbst verleiht. Wer sonst.
# Hängt an wenigen zentralen Stellen in main.gd: add_ansehen / add_sickel (über den Grund), write_save (Kapitelende),
# knocked_out, add_conf, add_tunnel. Gespeichert wird im Fortschritt (gilt für alle Spielstände, wie die Levelauswahl).
class_name Erfolge
extends RefCounted

# Kennung, Name, Beschreibung, geheim?, [Zähler-Ziel]
const LISTE := [
	["kap0", "Alle einsteigen", "Vierhundert Kinder in einen Zug gestopft. Keins vergessen. Leider."],
	["kap1", "Feierabend", "Den ersten Abend überstanden."],
	["kap2", "Trollgeruchszeuge", "Halloween überlebt. Der Teppich nicht."],
	["kap3", "Braumeister wider Willen", "Einen verbotenen Trank gebraut. Nur für die Katze."],
	["kap4", "Sie bleibt", "Das Schuljahr und den Schulrat überstanden."],
	["kap5", "Ein ganz ruhiges Jahr", "Jahr 2 überstanden. Es war kein ruhiges Jahr."],
	["kap6", "Hunde kosten extra", "Jahr 3 überstanden."],
	["kap7", "Bitte Füße abtreten", "Jahr 4 überstanden. Drei Schulen, ein Mopp."],
	["kap8", "Erlasslage: feucht", "Jahr 5 überstanden, inklusive Sumpf."],
	["kap9", "Der weiße Morgen", "Jahr 6 überstanden."],
	["kap10", "Sieben Jahre", "Die ganze Geschichte zu Ende gefegt."],
	["spiegel", "Lumos", "Dreimal in den Spiegel gesehen und einmal wieder weg."],
	["visite", "Sanfte Hände", "Vier verhexte Kinder verarztet. Freiwillig."],
	["post", "Porto zahlt Empfänger", "Zehn verirrte Briefe zugestellt. Und einen elften."],
	["glas3", "Grüner Daumen", "Gewächshaus drei versorgt. Alle Finger noch dran."],
	["krug", "Nicht ein Tropfen", "Vier volle Krüge durchs ganze Schloss getragen. Alle vier kamen an."],
	["buecher", "Nie überfällig", "Sechs Bücher zurückgebracht. Das letzte war das schwerste."],
	["uhr", "Die Zeit läuft", "Die Turmuhr repariert. Sie geht jetzt genau so falsch, wie du es willst."],
	["doppel", "Nur ein Kissen", "Du weißt, was aus dem Sofakissen geworden ist. McGonagall auch."],
	["werwars", "Klein, schwarz, watschelt", "Den Dieb des Ehrenpokals gefangen. Kopfüber."],
	["leumund", "Guter Ruf", "Vier Lehrer haben für Mrs. Norris unterschrieben. Freiwillig. Fast."],
	["akte", "Aktenvernichter", "Die Akte Norris: sieben Vorwürfe, sieben Gegenbeweise, null übrig."],
	["falle", "Restlos", "Unter der Falltür aufgeräumt. Professor Quirrell passt in eine Keksdose."],
	["turban", "Kein Treffer", "Quirrells Turban ist trocken geblieben. Beide Seiten."],
	["norbert", "Mami", "Einen betrunkenen Drachen nach Hause getragen."],
	["turmnacht", "Hundertfünfzig Punkte", "Um Mitternacht vor dem Turm drei Schüler auf einmal erwischt."],
	["orte", "Jeder Winkel", "Alle Orte in und um Hogwarts entdeckt."],
	["ruestung", "Plattenbauer", "Eine Ritterrüstung wieder zusammengesetzt. Fast gerade."],
	["patrouille", "Kein Auge zu", "Die Nachtpatrouille ohne Überspringen geschafft."],
	["klo", "Goldene Klobürste", "Das Mädchenklo geputzt. NACH dem Troll."],
	["ruhe", "PSSSST!", "Neunzig Minuten Prüfungsruhe durchgesetzt."],
	["spicker", "Nase vorn", "Alle fünf Spicker erwischt."],
	["fluffy", "Sechs Augen, kein Kratzer", "Beim dreiköpfigen Hund gewischt, ohne gebissen zu werden."],
	["zettel", "Passkontrolle", "Acht Erlaubniszettel, null Fehler."],
	["dame", "Kunstkenner", "Die fette Dame gefunden. Im eigenen Büro."],
	["feuer", "Drachenfeuerwehr", "Sechs Feuer gelöscht. Mit EINEM Eimer."],
	["bowle", "Nüchtern geblieben", "Keine einzige Flasche in der Bowle."],
	["knaller", "Ohrensausen", "Achtzehn Feuerwerkskörper erschlagen."],
	["faehre", "Kapitän Filch", "Drei Fahrten durch den Sumpf. Im dritten Stock."],
	["mal", "Sechs kleine Nasen", "In der Nacht des Dunklen Mals alle sechs Erstklässler gerettet."],
	["seife", "Vorsicht, frisch gewischt", "Den Korridor gegen Todesser gehalten. Mit Seife."],
	["peeves", "Geisterjäger", "Peeves besiegt. Er behauptet, er habe gewinnen lassen."],
	["held", "Held ohne Statue", "Hogwarts vor dem Einsturz gerettet. Niemand hat’s gemerkt."],
	["album", "Berühmter Squib", "Alle Sammelkarten gefunden."],
	["flummi", "Der Goldene Flummi", "Platz eins im Duellierclub für Squibs."],
	["frei", "Freispruch!", "Alle Anklagepunkte zerlegt.", true],
	["glocke", "Klingt gut. Von innen.", "Auf Bewährung. Die Katze bimmelt.", true],
	["mister", "Es lebe Mister Norris", "Verbannt – und zehn Minuten später wieder da.", true],
	["haeuser", "Hausfreund", "In allen vier Gemeinschaftsräumen gewühlt. Kein Haus ist sicher."],
	["gaenge", "Ich kenn hier jedes Loch", "Alle Geheimgänge gefunden."],
	["sammler", "Konfisziert & höchst gefährlich", "50 Sachen konfisziert.", false, 50],
	["fuehrung", "Fünf von fünf Eulen", "Eine Schlossführung mit 90 von 100 Punkten beendet. Alle Kinder wieder abgegeben.", true],
	["chor", "Blech kann singen", "Das Mopplied mit 90 % dirigiert. Peeves summt es noch immer.", true],
	["prophet", "Alles erlogen", "Siebenmal den Tagespropheten gelesen. Siebenmal aufgeregt.", false, 7],
	["steh", "Stehaufmännchen", "Zehnmal ohnmächtig geworden. Zehnmal wieder aufgestanden.", false, 10],
	["reich", "Kopfkissen voller Sickel", "100 Sickel auf einmal besessen."],
	["monat", "Mitarbeiter des Monats", "Volles Ansehen bei den Lehrern."],
	["post", "Mit freundlichen Grüßen", "Zwölf Dienstbriefe verschickt. Zwölf Antworten überlebt."],
	["maeuse", "Mit Liebe gefangen", "Fünfzehn Mäuse von Mrs. Norris geschenkt bekommen.", false, 15],
	["krummbein", "Auf leisen Sohlen", "Krummbein dreimal im Wettrennen geschlagen. Er nickt jetzt."],
	["denkmal", "Für die Ewigkeit", "Das eigene Denkmal bezahlt, aufgestellt und schon zweimal geputzt."],
	["eimer", "Der Goldene Eimer", "Das Trimagische Hausmeister-Turnier gewonnen. Gold rostet nicht."],
	["funke", "Ein Funke", "Alle zehn Kwikzauber-Lektionen durchgehalten. Mrs. Norris hat es gesehen."],
	["wunsch", "Dreimal dran vorbei", "Den Raum der Wünsche gefunden. Die Wand ist trotzdem gut verputzt."],
	["brief", "Post für Mr. A. Filch", "Ein Brief ist angekommen. Vierzig Jahre zu spät, aber angekommen."],
	["diadem", "Kitsch", "Ein uraltes, böses Artefakt abgestaubt und wieder hingestellt.", true],
	["wischen", "Spiegelblank", "Im Wischparadies 88 % geschafft."],
	["zeugnis", "Klassenbester", "Fünfmal „Ohnegleichen“ in einem einzigen Jahreszeugnis."],
	["vorfall", "Katastrophenschutz", "Niffler, Kröten, Wichtel, Hochwasser und bissige Bücher: alles an einem Arbeitsplatz überstanden."],
	["kartei", "Lückenlose Beweislage", "Alle Karten der Strafkartei ausgefüllt. Eine Schublade klemmt."],
	["schicht", "Überstunden", "Drei Nachtschichten am Stück durchgehalten."],
	["schiri", "Der Unparteiische", "In einem Quidditch-Spiel acht Fouls gepfiffen. Mindestens drei waren echt."],
	["foto", "Bitte lächeln", "Im Fotomodus ein Bild gemacht. Niemand hat gelächelt."],
	["sprechtag", "Reizende Idee", "Mit allen Eltern gesprochen. Kein Elternteil wurde geschrubbt."],
	["hausordnung", "Paragraph 437", "Alle eigenen Regeln mindestens einmal aufgehängt."],
	["nachsitzen", "Spiegelblank", "Vier Schüler beim Nachsitzen, vier fertige Böden, kein einziger Zauber."],
	["kommissar", "Elementar, meine Süße", "Fünf Kriminalfälle gelöst. Die Pfeife hat er sich nur geliehen."],
	["poltergeist", "Die andere Seite", "Als Peeves das ganze Schloss auf den Kopf gestellt. Filch darf das nie erfahren."],
	["ersttag", "Eine Schicht auf Probe", "Der erste Tag: 1973 angefangen und nie wieder gegangen."],
	["katze", "Wer hier wirklich arbeitet", "Katzennacht: Mrs. Norris hat das Schloss allein durch die Nacht gebracht."],
	["einkaufstag", "Vierzig Galleonen", "Einen Einkaufstag in der Winkelgasse überstanden. Mit Quittung."],
	["feilscher", "Letztes Wort", "Alle vier Händler der Winkelgasse bis auf den Boden heruntergehandelt."],
	["schatten", "Schaufensterbummel", "Fred und George durch die ganze Winkelgasse beschattet, ohne aufzufallen."],
	["esche", "Der Besen sucht sich den Hausmeister", "Bei Ollivander gewesen. Kein Stab hat reagiert. Etwas anderes schon."],
	["platzwart", "Örtlichkeiten", "Platzwart bei der Quidditch-Weltmeisterschaft gewesen. Hunderttausend Besucher, fünf Häuschen."],
	["platzwart_plan", "Zeltmeister", "Alle sechs Familien auf den Wunschplatz gelegt. Keine Beschwerde. In Rot eingetragen."],
	["muggelgerecht", "Ganz normale Leute", "Mr. Roberts hat auf seiner Runde NICHTS gesehen. Er weiß noch, wie er heißt."],
	["klodienst", "Kein Busch", "Vierzehn Gäste, fünf Klos, null Büsche."],
	["sickergrube", "Schilde nach unten", "Fünf Vermummte dorthin gebracht, wo sie hingehören."],
	["silvester", "Jahr-2000-fest", "Silvester 1999 überstanden. Das Schloss weiß, welches Jahr es ist. Ungefähr."],
	["loewe", "Dieselbe Prozedur", "Vier Gänge, sechzehn Gläser und nicht ein einziges Mal über den Löwen gestolpert."],
	["zwei", "Die Zwei hält still", "Mrs. Norris hat bis Mitternacht nicht einmal gezuckt."],
	["wettwischen", "Vorsprung", "Tilly Butterblum im Wettwischen besiegt (freies Spiel nach dem Finale)."],
	["nachfolger", "Ruhestand", "In Rente gegangen. Sieben Stunden lang."],
	["nachfolger_punkte", "Goldene Mopp-Nadel", "Mindestens 85 Punkte in „Der Nachfolger“."],
	["nachfolger_nase", "Gute Nase", "Alle sechs Bewerber richtig beurteilt."],
	["nachfolger_bund", "Der ganze Bund", "Zehn Notfälle, zehn Schlüssel, kein Fehlgriff."],
	["nachfolger_wisch", "Kann nicht anders", "Auf dem Weg in die Rente jeden Haufen im Hof weggewischt."],
	["streik", "Arbeitskampf", "Neun Tage nicht geputzt. Freiwillig."],
	["streik_punkte", "Tarifvertrag", "Mindestens 85 Punkte im Streik."],
	["streik_dicht", "Kein Durchkommen", "Am Streikposten ist niemand vorbeigekommen."],
	["streik_reflex", "Eiserner Wille", "Durch den ganzen Dreck gegangen, ohne ein einziges Mal zu wischen."],
	["vertretung", "Professor Filch", "Einen Tag lang unterrichtet. Alle leben noch."],
	["vertretung_punkte", "Ohnegleichen", "Mindestens 85 Punkte in der Vertretungsstunde."],
	["vertretung_seife", "Kernseife mit Kröte", "Kein einziger Kessel ist übergekocht."],
	["vertretung_augen", "Augen im Hinterkopf", "Zehn Schüler erwischt und nie umsonst umgedreht."],
	["heft1", "Erster Stempel", "Einen Aushang des Tages erledigt."],
	["heft7", "Dienst nach Vorschrift", "Sieben Stempel im Dienstheft."],
	["heft30", "Dreißig Tage Dienst", "Dreißig Stempel im Dienstheft. Kein einziger Urlaubstag."],
	["radio", "Auf Sendung", "Einen Winter lang Radio Besenkammer gemacht."],
	["radio_punkte", "Die Stimme von Hogwarts", "Mindestens 85 Punkte bei Radio Besenkammer."],
	["radio_alle", "Kein Kind im Kerker", "Alle 21 Kinder sicher durch die Nacht gebracht."],
	["radio_still", "Hier ist nur ein Besen", "Drei Nächte gesendet, ohne dass die Tür aufging."],
	["radio_eigentor", "Eigentor", "Schmutz gemeldet. In der eigenen Besenkammer.", true],
	["ausflug", "Folgt dem Fähnchen", "Acht Lehrer ins Museum gebracht. Und acht wieder zurück."],
	["ausflug_punkte", "Reiseleiter des Jahres", "Mindestens 85 Punkte beim Betriebsausflug."],
	["ausflug_staub", "Elf Jahrhunderte, ein Beutel", "Alle Wollmäuse gesaugt. Alle."],
	["ausflug_fach", "Unter Kollegen", "Norman Feudel sechsmal richtig geantwortet."],
	["ausflug_kater", "Mr. und Mrs.", "Zwei Katzen haben sich lange angesehen.", true],
	["neuer", "Entschuldigt fehlend", "Einen ganzen Tag zur Schule gegangen. Fünfzig Jahre zu spät."],
	["neuer_punkte", "Der beste Schüler, den wir nie hatten", "Mindestens 85 Punkte im Zeugnis von Gus Besen."],
	["neuer_freund", "Gute Nacht, Gus", "Jemand hat es gemerkt. Und nichts gesagt.", true],
	["neuer_katze", "Hinterm linken Ohr", "Mrs. Norris vor drei Zeugen zum Schnurren gebracht."],
	["neuer_pastille", "Die orange Hälfte ist die gute", "Der Großinquisitorin ein Bonbon angeboten.", true],
	["vorhang", "Mädchen für alles", "Alle fünf Akte von „Ich, Gilderoy“ hinter der Bühne überstanden."],
	["vorhang_technik", "Der Donner war ich", "Mindestens 85 Applaus: die perfekte Vorstellung."],
	["vorhang_witz", "Die perfekte Katastrophe", "Mindestens 85 Lacher. Mit Absicht oder ohne."],
	["vorhang_filch", "Der größte Held von allen", "Lockhart den richtigen Namen zugeflüstert."],
	["putz", "Der Siebenundvierzigste", "Alle acht Wandbilder im Kreuzgang der Gründer freigeschrubbt."],
	["putz_rein", "Ohne einen Schmierer", "Den ganzen Kreuzgang geputzt und den Mopp immer rechtzeitig ausgespült."],
	["putz_glanz", "Man kann vom Fresko essen", "Mindestens 90 Punkte beim Frühjahrsputz."],
	["allein", "Hab ich was vergessen?", "Heiligabend allein im Schloss überstanden. Es war herrlich."],
	["allein_silber", "Kein Löffel fehlt", "Die Einbrecher ohne ein einziges Stück Silber heimgeschickt."],
	["allein_huhn", "Zwei Hühner auf dem Weg nach vorgestern", "Sirup. Dann Federn. In dieser Reihenfolge."],
	["seifenkiste", "Kiste Zitrone", "Das Seifenkistenrennen nach Hogsmeade zu Ende gefahren."],
	["seifensieg", "ERSTER! ICH!", "Das Seifenkistenrennen gewonnen. Preis: ein kaputtes Dach."],
	["seifennacht", "Blind gewonnen", "Das Nachtrennen der Seifenkisten gewonnen."],
	["seifenglatt", "Glatt wie Seife", "Ein ganzes Seifenkistenrennen ohne Kratzer und ohne Treffer."],
	["schaffner", "Zurückbleiben, bitte!", "Den Hogwarts-Express als Schaffner nach Hogsmeade gebracht. Fast pünktlich."],
	["knipser", "Oben rechts gelocht", "Elf Fahrkarten kontrolliert und keinen einzigen Fehler gemacht."],
	["trevor", "Blinder Passagier", "Neville im Zug seine Kröte zurückgegeben. Ohne Fahrschein."],
	["anwalt", "Freispruch", "Mrs. Norris vor dem Zaubergamot verteidigt. In allen neun Leben."],
	["einspruch", "Stattgegeben", "Drei Zeugen, fünf Beweise und kein einziger falscher Einspruch."],
	["nachhaken", "Hausmeister fragen nach", "Bei allen Zeugen an jeder Stelle nachgehakt."],
	["urlaub", "Kurgast", "Einen ganzen Tag Urlaub gemacht. Der Strand war danach sauberer als die Pension."],
	["fangbuch", "Petri Unheil", "Alles aus dem Schwarzen See geholt, was Schüler je hineingeworfen haben."],
	["krake", "Ein fester Händedruck", "Dem Riesenkraken dreimal einen Fisch gebracht. Er hat Danke gesagt. Mit dem Arm."],
	["auto", "Sieben-neun-neun-null", "Das wilde Auto aus dem Verbotenen Wald gezähmt. Mit Politur."],
	["muellabfuhr", "Müllabfuhr", "Auf einer einzigen Müllrunde alle sechzehn Teile erwischt."],
	["rennen", "Kürbisrennen", "Hagrid und Sirius Blacks Motorrad geschlagen. In einem Ford. Mit Moos."],
	["taxi", "Taxi Filch", "Sieben Fahrgäste abgeliefert. Die meisten am richtigen Ort."],
	["tuev", "Amtlich geprüft", "Alle zehn Schulbesen geprüft und jeden Mangel erkannt. Einer hatte gar keinen."],
	["schnatz", "Hundertfünfzig Punkte", "Den Übungsschnatz gefangen, den Madam Hooch seit 1987 sucht."],
	["kueche", "Kitzlige Birne", "Die Schlossküche gefunden. Nach fünfundzwanzig Jahren Staubwischen davor."],
	["torwache", "Zettel, Liste, Stempel", "Eine ganze Torwache ohne Beschwerde. McGonagall hat genickt. Einmal."],
	["zettel60", "Der Herr der Zettel", "60 Erlaubniszettel richtig beurteilt. Er träumt jetzt in Spalten."],
	["stern", "Sterngucker", "Ein Sternbild gezeichnet und eigenhändig umbenannt."],
	["himmel", "Der Himmel gehört dem Hausmeister", "Alle zwölf Sternbilder benannt. Und ein Stern heißt Norris."],
	["adlerauge", "Adlerauge", "Bei der Fernaufsicht alle drei Übeltäter erwischt. Aus sechzig Metern Höhe."],
	["matt", "Schachmatt", "Die erste Partie Zauberschach gewonnen. Der König hat applaudiert. Mit Steinhänden."],
	["schach_hammer", "Reparo? Nein. Hammer.", "In einer gewonnenen Partie sechs Volltreffer mit dem Vorschlaghammer."],
	["schach_magnet", "Magnetisch", "Eine zerschlagene Schachfigur mit dem Hufeisenmagneten zusammengesetzt."],
	["schach_flick", "Totgesagte ziehen länger", "Eine Partie gewonnen, in der eine geflickte Figur wieder mitgespielt hat."],
	["schach", "Der Hausmeister ist unser König", "Ron Weasley im Schach geschlagen. Er verlangt seitdem Revanche."],
	["myrte", "Kabinengespräche", "Myrte siebenmal zugehört. Mehr als alle anderen in fünfzig Jahren zusammen."],
	["ente", "Quietsch", "Alle fünf Rohrbrüche abgedichtet und dafür eine Ente bekommen. Sie ist gelb."],
	["geister", "Spukstunde", "Mit jedem Schlossgeist geplaudert. Keiner konnte den Mopp halten."],
	["festessen", "Zwölf goldene Platten", "Ein ganzes Festessen aufgetragen. Oben haben sie geklatscht. Für die Platten."],
	["socke", "Ein Paar", "Eine zweite Socke zu der einen gelegt."],
	["serie", "Im Fluss", "Nachtschicht: eine Serie von ×5 geschafft."],
	["keller", "Mitarbeiter des Monats (Keller)", "Ansehen: null. Das muss man erst mal schaffen.", true],
	["bad", "Wasserscheu", "Mrs. Norris in den Brunnen fallen lassen. Sie merkt sich das.", true],
]
# Grund-Text aus add_ansehen / add_sickel → Plakette (nur, wenn in diesem Abschnitt nichts übersprungen wurde)
const GRUND := {
	"Rüstung repariert": "ruestung", "Nachtpatrouille": "patrouille", "Mädchenklo nach Troll-Besuch geputzt": "klo", "Prüfungsruhe": "ruhe",
	"Fünf Spicker erwischt": "spicker", "Drei Köpfe, null Bisse": "fluffy", "Acht Zettel, null Fehler": "zettel", "Dame gefunden": "dame",
	"Sechs Feuer gelöscht": "feuer", "Achtzehn Knaller erlegt": "knaller", "Fährmann": "faehre", "Sechs Erstklässler gerettet": "mal",
	"Den Korridor gehalten": "seife", "Der Hausmeister hat Peeves besiegt!": "peeves", "Der Hausmeister hat Hogwarts gerettet": "held",
	"Komplettes Sammelalbum": "album" }

var g
var hat := {}                 # Kennung → true
var zahl := {}                # Kennung → Zähler
var uebersprungen := false    # im laufenden Abschnitt [N] gedrückt?
var letztes_kap := -1
var schlange: Array = []      # Anzeige nacheinander
var zeigt := false

func _init(game) -> void:
	g = game
	var p: Dictionary = g._progress()
	for k in p.get("plaketten", []):
		hat[String(k)] = true
	var z: Dictionary = p.get("plaketten_zahl", {})
	for k in z:
		zahl[k] = int(z[k])

func _sichern() -> void:
	var p: Dictionary = g._progress()
	p["plaketten"] = hat.keys()
	p["plaketten_zahl"] = zahl
	g._store_progress(p)

func eintrag(id: String) -> Array:
	for e in LISTE:
		if e[0] == id:
			return e
	return []

func gib(id: String, leistung := false) -> void:
	if hat.has(id) or (leistung and uebersprungen):
		return
	var e := eintrag(id)
	if e.is_empty():
		return
	hat[id] = true
	if g.dev_mode != "":
		print("DEV: Plakette ", id)
	_sichern()
	schlange.append(e)
	if not zeigt:
		_zeigen()

func zaehl(id: String, n := 1) -> void:
	if hat.has(id):
		return
	zahl[id] = int(zahl.get(id, 0)) + n
	if int(zahl[id]) >= int(eintrag(id)[4]):
		gib(id)
	else:
		_sichern()

func grund(why: String) -> void:
	if why == "Sieben Jahre":
		gib("kap10")
	if GRUND.has(why):
		gib(GRUND[why], true)

# Spielstart / Levelauswahl: der erste Speicherpunkt danach ist kein Kapitelende
func neu() -> void:
	letztes_kap = -1
	uebersprungen = false

func gespeichert(ch: int) -> void:
	uebersprungen = false
	if letztes_kap >= 0 and ch == letztes_kap + 1:
		gib("kap%d" % letztes_kap)
	letztes_kap = ch

# ---------------- Anzeige ----------------
static func schild(h: float) -> Control:
	var p := Panel.new()
	p.custom_minimum_size = Vector2(h, h)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.72, 0.53, 0.22)
	s.border_color = Color(0.42, 0.28, 0.09)
	s.set_border_width_all(3)
	s.set_corner_radius_all(int(h / 2.0))
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 4
	p.add_theme_stylebox_override("panel", s)
	var t := TextureRect.new()
	t.texture = load("res://textures/plakette.png")
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	p.add_child(t)
	return p

func _zeigen() -> void:
	zeigt = true
	var ui: GameUI = g.ui
	while not schlange.is_empty():
		var e: Array = schlange.pop_front()
		var box := PanelContainer.new()
		var st: StyleBoxFlat = ui.dark(0.92)
		st.border_color = Color(0.72, 0.53, 0.22)
		box.add_theme_stylebox_override("panel", st)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		box.add_child(h)
		h.add_child(schild(58.0))
		var r: RichTextLabel = ui.rich(18, Color(0.95, 0.9, 0.78))
		r.custom_minimum_size = Vector2(330, 0)
		r.text = "[color=#d9a640][font_size=15]PLAKETTE  %d/%d[/font_size][/color]\n[font_size=23][b]%s[/b][/font_size]\n[font_size=16]%s[/font_size]" % [hat.size(), LISTE.size(), e[1], e[2]]
		h.add_child(r)
		ui.full.add_child(box)
		ui.place(box, Control.PRESET_BOTTOM_RIGHT, 30, -410, 480, -300)      # über dem Textfeld
		box.grow_vertical = Control.GROW_DIRECTION_BEGIN
		g.audio.play("clank", -10.0, 1.5)
		g.audio.play("pickup", -6.0, 0.8)
		var tw: Tween = box.create_tween()
		tw.tween_property(box, "position:x", -500.0, 0.45).as_relative().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_interval(4.2)
		tw.tween_property(box, "modulate:a", 0.0, 0.5)
		await tw.finished
		box.queue_free()
	zeigt = false

func seite() -> String:
	var s := "[font_size=22][b]Filchs Plaketten: %d von %d[/b][/font_size]\n[i]Verliehen von Argus Filch. An Argus Filch. Übersprungene Aufgaben ([b]N[/b]) zählen nicht.[/i]\n\n" % [hat.size(), LISTE.size()]
	for e in LISTE:
		var da: bool = hat.has(e[0])
		var geheim: bool = e.size() > 3 and e[3]
		var stand := ""
		if not da and e.size() > 4:
			stand = "  (%d/%d)" % [int(zahl.get(e[0], 0)), int(e[4])]
		if da:
			s += "[img=22x22]res://textures/plakette_klein.png[/img] [b]%s[/b]  [font_size=16][color=#6a4a2a]%s[/color][/font_size]\n" % [e[1], e[2]]
		else:
			s += "[img=22x22]res://textures/plakette_leer.png[/img] [color=#7a6a52]%s  [font_size=16]%s%s[/font_size][/color]\n" % ["???" if geheim else e[1], "geheim" if geheim else e[2], stand]
	return s
