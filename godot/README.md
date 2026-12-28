# Filch – Sieben Jahre Hogwarts (Godot-Version)

**Das ganze Spiel in HD-Grafik** – Prolog am Gleis 9¾, Kapitel 1 „Der erste Abend“, Kapitel 2 „Halloween“,
Kapitel 3 „Weihnachten“ mit offener Welt, Kapitel 4 „Prüfungen“ (Ende von Jahr 1) und jetzt **alle sieben Schuljahre**: Kapitel 5 bis 10 (Jahr 2 bis 7) samt Ende. Steuerung, Story und Spielwerte sind gleich geblieben.

## Spielen
`Filch-v…-Windows.zip` ganz entpacken, `Filch.exe` doppelklicken.
(Windows SmartScreen warnt evtl. „Unbekannter Herausgeber“ → *Weitere Informationen* → *Trotzdem ausführen*.)

- **Der erste Start ruckelt**: Die Grafikkarte übersetzt dann die Shader. Nach ein paar Minuten bzw. beim zweiten Start ist es weg.
- **Ruckelt es dauerhaft**, senkt das Spiel die 3D-Auflösung in kleinen Schritten von selbst (Einstellungen → Grafik, abschaltbar).
  Reicht das nicht: eine Stufe niedriger bei „Qualität“
- **Läuft es zäh?** Einstellungen → Grafikqualität **Mittel** oder **Niedrig** (weniger Schatten, kein indirektes Licht). FPS-Anzeige gibt es dort auch.
- **Schwarzes Bild oder Fenster geht zu:** `Start-einfache-Grafik.bat` starten (OpenGL statt Vulkan, sieht deutlich schlichter aus).
  Hilft das nicht: `Fehlerprotokoll.bat` starten und die `fehlerprotokoll.txt` schicken.

Mit Godot selbst: Godot 4.4.1 (Standard, nicht .NET) → *Importieren* → Ordner `godot/` → **F5**.

## Inhalt
- Hauptmenü (Neues Spiel / Fortsetzen / **Levelauswahl** / Einstellungen), Pause-Menü (Einstellungen, Steuerung, letzter Checkpoint, Hauptmenü), Spielstand
- **Einstellungen:** Grafikqualität (Niedrig/Mittel/Hoch), Lautstärke getrennt (Gesamt, Musik, Effekte, Stimmen),
  Mausempfindlichkeit, Y-Achse umkehren, Sichtfeld, Vollbild, VSync, FPS-Anzeige, **Textgröße**, **Tastenbelegung**
  (jede Taste neu belegbar, „Standard wiederherstellen“) – werden gespeichert
- **Jahr 1 ist das große Jahr.** Nach Ostern gibt es ein freies Frühjahr: Schloss und Ländereien sind offen, fast alle Nebenaufgaben gehen schon jetzt. Dazu nur oder zuerst in Jahr 1:
  - **Großputz unter der Falltür** (nach Fluffy, später im freien Spiel nachholbar): sechs Kammern mit je eigener Aufgabe. Teufelsschlinge im Dunkeln in den Trog locken, eigene Schlüssel anklimpern und fangen,
    Schachfiguren stapeln, um den schlafenden Troll herum wischen (hört er auf zu schnarchen: stillhalten), Snapes Flaschenrätsel (jedes Mal neu, immer lösbar), Spiegelsaal kehren. `scripts/grossputz.gd`
  - **Die Akte Norris** (Frühjahr, tagsüber, Tisch im Treppenhaus): sieben Vorwürfe gegen die Katze mit Beweisen aus dem ganzen Schloss widerlegen; was gestrichen ist, fehlt Malfoy in der Verhandlung. `scripts/akte.gd`
  - **Der Leumund** (Frühjahr, tagsüber): McGonagall, Flitwick, Snape und Trelawney unterschreiben für die Katze, wenn Filch ihnen je einen Wunsch erfüllt. Dumbledore liest die Zeugnisse vor Gericht vor. `scripts/leumund.gd`
  - **Der Doppelgänger** (Frühjahr, tagsüber): Ein verzaubertes Sofakissen lernt in drei Lektionen, Mrs. Norris zu sein, und tritt vor Gericht auf. Oder man verpfeift die Zwillinge. `scripts/doppelkatze.gd`
  - **Wer war es wirklich?** (Frühjahr, tagsüber): Der Ehrenpokal ist weg, Malfoy zeigt die Katze an. Drei Spuren, drei Zeugen, Hagrid und ein Niffler, den man nur zusammen mit Mrs. Norris fängt. `scripts/werwars.gd`
  - **Visite im Krankenflügel**, **Eulerei ausmisten**, **Verirrte Post**, **Gewächshaus drei**, **Baumpflege an der Weide**, **Norbert**, **Spiegel Nerhegeb**, **Quirrells Turban** (Weihnachten), **Hausbesuche** in allen vier Häusern
  - **Der Uhrenturm** (Tür auf der Südgalerie im Treppenhaus): Zahnräder suchen, dem Pendel ausweichen, Peeves vom Karussell holen, Zeiger von hinten stellen, danach täglich aufziehen
  - **Überfällig** (Bibliothek, tagsüber): Madam Pince vermisst fünf Bücher. Eins liegt unter Hagrids Tisch, eins liest Myrte, auf einem schläft Goyle, eins hat Dumbledore seit 1944, eins kann fliegen. Und dann gibt es noch ein sechstes. Danach täglich ein Buch ausleihen, das bis zum Schlafengehen hilft
  - **Vier Krüge, keine Fragen** (Drei Besen in Hogsmeade, tagsüber): vier volle Krüge Butterbier durchs Schloss tragen, ohne zu kleckern
  - **Entdeckte Orte**: 35 Winkel im Schloss und draußen, eigene Seite im Notizbuch, Belohnung bei 10, 20 und allen
- **Sprache:** Deutsch oder Englisch (Hauptmenü unten oder Optionen), Umschalten startet das Spiel neu; Spielstände gelten für beide
- **Jedes Schuljahr ein eigener Nebenjob** (Notizbuch, Reiter „Nebenjobs“): Lockharts Autogramme abkratzen, Schokolade gegen Dementoren, Liebestränke erschnüffeln …
- **Fotomodus** (Pausenmenü): freie Kamera, Zoom, Filter und Posen; die Bilder landen im Ordner „Bilder/Filch“
- **Poltergeist** (Hauptmenü → Bonus): Du bist Peeves. Fliegen, Wasserbomben werfen, acht Streiche spielen, bis das Chaos voll
  ist. Filch jagt dich mit dem Mopp, und vor dem Blutigen Baron versteckst du dich besser
- **Nachsitzen** (freies Spiel ab Jahr 2, einmal am Tag): An der Schiefertafel vor dem Büro lässt Filch vier Schüler den Korridor schrubben, ohne
  Zauberei. Sobald er wegsieht, wird gezaubert, geschwatzt, geschlafen oder abgehauen. Wo Mrs. Norris sitzt, traut sich keiner etwas
- **Elternsprechtag** (freies Spiel ab Jahr 2, alle vier Tage): Drei Eltern warten im Korridor vor dem Büro, von Mrs. Weasley bis Lucius Malfoy.
  Schleimen, ehrlich sein oder ganz Filch bleiben: Jede Antwort hat Folgen für Sickel, Schüler und Lehrer
- **Tagebuch** (Notizbuch, Reiter „Tagebuch“): Jeden Abend schreibt Filch auf, was an dem Tag wirklich passiert ist
- **Angeln am Schwarzen See** (freies Spiel, sobald die Geschichte des Jahres durch ist): Hinterm Bootshaus auf dem Steg. E halten zum Ausholen, loslassen zum Werfen, warten, bis der Schwimmer GANZ weg ist, dann kurbeln und die Schnur im grünen Bereich halten. Sechs Würmer am Tag, 18 verschiedene Fänge, und Fisch im Eimer lohnt sich.
- **Schlossküche** (freies Spiel ab Jahr 2): Unten im Treppenhaus, neben der Kerkertür, hängt ein Obstbild. Die Birne ist kitzlig. Dahinter kochen die Hauselfen: Proviant, gebratener Fisch aus dem See, Gespräche mit Tilly, Dobby und Winky (ab Jahr 4). **Küchendienst:** in drei Minuten zwölf Platten auf die vier Anrichten tragen, die genau unter den Haustischen stehen. Pasteten und Torten müssen in den Ofen und dürfen nicht verbrennen
- **Das wilde Auto** (ab Jahr 3, tagsüber auf den Ländereien): Lampen aus = heranschleichen, Lampen an = stillstehen, dann den Kotflügel polieren. Nach dem dritten Mal darf Filch fahren (**W/S** Gas und Bremse, **A/D** lenken, **Umschalt** Vollgas, **Leertaste** hüpfen, **E** aussteigen): Müllrunde einmal am Tag, Taxi für drei Fahrgäste, Spazierfahrt, Rennen gegen Hagrid (zwei Runden durch zwölf Kürbistore). Jeder Stoß drückt die Laune des Autos, bei null wirft es ihn hinaus.
- **Astronomieturm** (ab Jahr 1, dritter Stock): nachts durchs Fernrohr zwei Sternbilder je Nacht suchen und verbinden (Stern anklicken oder Enter für den in der Mitte), danach darf Filch sie umbenennen. Tagsüber Fernaufsicht: drei von neun Schülern auf dem Gelände stellen etwas an, Klick schreibt sie auf, Mausrad zoomt
- **Zauberschach** (ab Jahr 2, dritter Stock, durch die Falltür): eine echte Partie auf McGonagalls Riesenschach. Figur anklicken, Feld anklicken (oder Pfeiltasten + Enter), K schickt einmal je Partie Mrs. Norris übers Brett, zweimal Esc gibt auf. Gegner: Mrs. Norris, Neville, Hagrid, Hermine, McGonagall, Ron
- **Hammer und Magnet** (Zauberschach): Filchs Figuren schlagen nicht selbst, also haut er mit dem Vorschlaghammer zu (Pendelbalken: Klick/E/Leertaste im grünen Feld). Bruchstücke liegen neben dem Brett; F setzt eine verlorene Figur mit dem Hufeisenmagneten zusammen und stellt sie zurück (kostet den Zug, einmal je Partie, plus einmal je drei Volltreffer, keine Dame). Vor der nächsten Partie muss aufgeräumt werden. `scripts/schach_bruch.gd`, Modelle `tools/build_schach.py`.
- **Rohrbruch** (ab Jahr 2, Erster Stock): Myrte hat das Mädchenklo geflutet. Hinter der Wandklappe Rohre drehen (Maus oder Pfeiltasten + Enter), bis nichts mehr leckt. Fünf Stufen: zwei Becken, verrostete Rohre, Warm/Kalt, und eine Myrte, die dazwischendreht. Belohnung: eine Quietscheente
- **Schlossgeister** (nachts): der Fast Kopflose Nick im Korridor, der Dicke Mönch im Hof
- **Torwache** (freies Spiel ab Jahr 3, einmal am Tag, Tisch vor dem Schlosstor): zwölf Schüler wollen nach Hogsmeade. Zettel mit Liste, Regeln und Krawatte vergleichen, den Fehler anklicken und stempeln (Tasten 1, 2, 3 oder Maus). Jede geschaffte Schicht bringt eine neue Regel: Haus, Siegel, Nachsitzer, Ausgangssperre
- **Besen-Hauptuntersuchung** (freies Spiel ab Jahr 2, tagsüber, Ständer beim Feldtor): Madam Hooch lässt zehn Schulbesen prüfen, einen am Tag. Durch zwanzig Ringe über See, Quidditch-Feld, Schloss und Hagrids Schornstein fliegen, merken, was dem Besen fehlt (Schluckauf, Höhenangst, Heimweh …), dann den Mängelbericht ausfüllen. Ab drei geprüften Besen gibt es **Freiflüge** über die ganzen Ländereien, samt entlaufenem Schnatz. Steuerung: Laufen fliegt in Blickrichtung, Springen höher, Schleichen tiefer, Rennen schneller
- **Eigene Hausordnung** (freies Spiel ab Jahr 2): Jeden Tag darf Filch vor dem Büro EINE eigene Regel aufhängen, zum Beispiel „Hüpfen verboten“.
  Die Schüler halten sich dran. Auf ihre Art. Wer dagegen verstößt, zahlt Bußgeld
- **Kommissar Filch** (freies Spiel ab Jahr 2): kleine Kriminalfälle. Drei Spuren sichern, fünf Verdächtige verhören, Schuhe messen,
  von Mrs. Norris beschnuppern lassen, anklagen. Täter und Spuren sind jedes Mal neu
- **Einkaufstag** (Hauptmenü → Bonus): 31. August 1993, Filch allein in der Winkelgasse. Fahrender Ritter (A/D gegen die Kurven stemmen, E beim Bremsen festhalten),
  Gringotts samt Karrenfahrt (A/D lehnen, Schleichen-Taste duckt), feilschen mit vier Händlern, fünf Monsterbücher, die Zwillinge beschatten, Ollivander und Kwikzauber.
  Neues Level `scripts/gasse.gd`, Ablauf `scripts/einkaufstag.gd`, Fahrten `scripts/ritt.gd`, Modelle `tools/build_gasse.py`.
- **Vorhang auf!** (Hauptmenü → Bonus): Bühnentechnik für Lockharts Theaterstück, neun Stationen, 33 Stichwörter, Soufflieren mit 1/2/3, zwei Wertungen (Applaus und Lacher). `scripts/vorhang.gd`, Modelle `tools/build_buehne.py`, Prospekte `tools/make_buehne.py`, Klänge `tools/make_applaus.py`
- **Der Neue** (Hauptmenü → Bonus): Filch trinkt Vielsafttrank und geht als Gus Besen einen Tag zur Schule: Sprechender Hut, Zauberkunst mit Faden, Zaubertränke nach Gedächtnis, Pause mit Mrs. Norris und drei Freunden, Schauspielprobe bei Fred und George, Mitternacht im Schlafsaal. Trank und Verdacht laufen die ganze Zeit mit. `scripts/neuer.gd`, Modell-Sätze `n_*`, `g_flitwick`.
- **Betriebsausflug** (Hauptmenü → Bonus): Mai 1992, acht Lehrer im „Museum für Reinigung und Hygiene“ in Luton. Unfug unterbinden, bevor Museumswart Norman es sieht (Fachsimpeln mit 1/2/3 lenkt ihn ab, Trillerpfeife), dann Wollmäuse saugen (Kabellänge 8,5 m, umstecken, Beutel leeren), Tauziehen mit der Staubmutter, Abzählen. `scripts/ausflug.gd`, Modelle `tools/build_museum.py`, Töne `tools/make_sauger.py`.
- **Tilly im freien Spiel** (nach dem Finale): wischt tagsüber im Hof, acht Gespräche, Wettwischen um 15 Haufen. `scripts/kollegin.gd`
- **Der Nachfolger** (Hauptmenü → Bonus): Juni 2006, Filch soll in Rente. Sechs Bewerber prüfen (je drei Proben: Schuhe, Hände, Taschen, Fachfrage, Mrs. Norris) und aus dem richtigen Grund rauswerfen, acht Schlüssel merken und zehn Notfälle retten, eine Nachtwache mit vertauschten Rollen (am Rand von Tillys Licht bleiben, erst mit vollem Jagdfieber erwischen lassen, dann zwei echte Kinder zutreiben), Abschiedsrede und der erste Tag im Ruhestand. `scripts/nachfolger.gd`, Modelle `tools/build_nachfolger.py`, Figur `h_tilly`.
- **Streik!** (Hauptmenü → Bonus): Februar 1995, für Essig ist kein Geld mehr da. Schild malen, Streikposten vor dem Portal (1 Trillerpfeife für Tobende, 2 heiße Suppe für Frierende, 3 Flugblatt für alle, die gern lesen oder diskutieren; an der Feuertonne aufwärmen), dann durch den verdreckten Korridor, ohne zu putzen (E halten: Augen zu), und die Tarifverhandlung mit Dumbledore: im richtigen Moment „Einverstanden!“ sagen (E), einmal je Punkt auf den Tisch hauen (Leertaste).
- **Radio Besenkammer** (Hauptmenü → Bonus): Winter 1997/98, Filchs selbstgebautes Radio SENDET. Auf dem Putzplan 21 Kinder zum Raum der Wünsche lotsen (1 „Frisch gewischt!“, 2 „Schmutz gemeldet!“, E kurbeln, Leertaste alles aus), Sender vor der Durchsuchung tarnen, Ausreden, letzte Sendung am 1. Mai. `scripts/rundfunk.gd`, Modelle `tools/build_radio.py`.
- **Vertretungsstunde** (Hauptmenü → Bonus): Januar 1996, Filch unterrichtet. Tafel schreiben (E) und im richtigen Moment umdrehen (Leertaste), sechs Kessel vor dem Überkochen bewahren, Fragestunde mit Umbridge (Klemmbrett gegen Klasse). `scripts/vertretung.gd`, erbt Klassenzimmer von `neuer.gd`.
- **Aushang des Tages** (Bonusmenü): jeden Tag eine andere Bonusgeschichte mit Zielpunktzahl, dafür Stempel ins Dienstheft und Ränge. `scripts/tagesheft.gd`
- **Frühjahrsputz** (Hauptmenü → Bonus): acht mittelalterliche Wandbilder unter Ruß, Schlamm, Kaugummi, Schleim, Tinte und Kalk. Drei Werkzeuge, der Mopp muss ausgespült werden, die Bilder sprechen. `scripts/putz.gd`, `shaders/fresko.gdshader`, Bilder aus `tools/dev/fresken.gd` + `tools/make_fresken.py`
- **Filch allein zu Haus** (Hauptmenü → Bonus): Heiligabend 1993. Schlachtplan mit neun Stellen und zwölf Fallen, Kombinationen, Leinen im richtigen Moment ziehen, am Ende mit dem Mopp ums Festsilber. `scripts/allein.gd`
- **Seifenkistenrennen** (Bonusspiel, 1995): sechs Kisten, 1366 m bergab, Fundstücke, Driften, Werkstatt, Zeitfahren. `scripts/seifenkisten.gd`, `scripts/abfahrt.gd`, Strecke aus `tools/make_abfahrt.py`, Kisten aus `tools/build_kisten.py`
- **Die Fahrkarten, bitte!** (Bonusgeschichte, 1992): Filch als Schaffner. Elf Fahrkarten prüfen, drei Schwarzfahrer finden, Jagd übers Wagendach. `scripts/schaffner.gd`, `scripts/expresszug.gd`, `scripts/fahrkarte.gd`
- **Schlossführung** (freies Spiel, tagsüber am Schild im Hof): sechs Besucherkinder im Gänsemarsch, fünf Stationen, drei Erzählarten, Bewertungen in Eulen. `scripts/fuehrung.gd`
- **Rüstungschor** (freies Spiel, Notenpult vor dem Büro): Rhythmusspiel, vier Lieder mit neuen Texten, Filch dirigiert vier singende Rüstungen. `scripts/chor.gd`, `tools/make_chor.py`, `tools/build_chor.py`
- **Tagesprophet**: Morgens liegt die Hogwarts-Ausgabe an der Bürotür. Schlagzeile und Meldungen kommen aus dem gestrigen Tag, das bewegte Foto wurde wirklich mitgeschnitten. `scripts/prophet.gd`
- **Einspruch!** (Hauptmenü → Bonus): Percys Eule Hermes ist verschwunden, Mrs. Norris wird angeklagt, Filch verteidigt sie. Beweise im Korridor und im Hof
  sammeln, als Katze in Umbridges Büro schleichen (stillhalten, wenn sie schaut; wer rennt, weckt die Kätzchenteller), im Gerichtssaal Zehn Aussagen
  durchgehen, nachhaken und mit dem passenden Beweis Einspruch erheben, am Ende die Hutschachtel jagen. `scripts/prozess.gd`, Modelle `tools/build_gericht.py`, Teller `tools/make_teller.py`.
- **Silvester 1999** (Hauptmenü → Bonus): McGonagall lädt zum Abendessen mit vier leeren Stühlen, Filch serviert und stößt für alle vier mit an (die Beine
  gehorchen immer weniger, und der Löwe liegt im Weg: springen!). Dann frisst ein Jahrtausendkäfer die Jahreszahl: nach dem Ticken suchen, mit dem Mopp draufhauen,
  drei runde Nullen auftreiben, bei Trelawney Blei gießen und Mrs. Norris bis Mitternacht stillhalten lassen. `scripts/silvester.gd`, Modelle `tools/build_silvester.py`.
- **Schwierigkeit** (Einstellungen → Spiel): Gemütlich, Normal (wie bisher), Streng. Wirkt auf Schaden, Puste und wie schnell Filch entdeckt wird; jederzeit änderbar.
- **Platzwart** (Hauptmenü → Bonus): 25. August 1994, Quidditch-Weltmeisterschaft. Das Ministerium leiht sich Filch als Zeltplatzwart aus: Plätze vergeben
  (Knobelei am Lageplan), Zauberei verstecken, bevor der Muggel Mr. Roberts sie sieht, Klodienst mit fünf Häuschen, Wette und Koboldgold, und dann die Nacht mit den
  Vermummten: Kinder in den Wald bringen, den Zug auf die Sickergrube locken. Level `scripts/zeltplatz.gd`, Ablauf `scripts/platzwart.gd`, Modelle `tools/build_zelt.py`.
- **Der erste Tag** (Hauptmenü → Bonus): 1. September 1973. Ein junger Filch mit Mütze tritt seine Probeschicht beim alten Hausmeister
  Pringle an: wischen, Fackeln anzünden, zum ersten Mal Peeves verjagen, die heimlich mitgebrachte Mrs. Norris im Regen wiederfinden –
  und vier Drittklässler erwischen, die danach dringend eine Karte brauchen.
- **Katzennacht** (Hauptmenü → Bonus): Filch liegt mit Drachenschnupfen im Bett, Mrs. Norris hütet das Schloss allein.
  Schüler ins Bett starren, Snapes Trank stibitzen, Peeves anspringen – und Filch darf nicht aufwachen. Mit Note
- **Urlaub** (Hauptmenü → Bonus): Dumbledore schickt Filch ans Meer, unter lauter Muggel. Er erholt sich nur beim Aufräumen: Handtücher von
  leeren Liegen, Müll, Buddellöcher. Dann klaut eine Möwe den Schlüsselbund, und Mrs. Norris muss auf die Seebrücke
- **Nachtschicht** (Endlosmodus, Hauptmenü → Bonus): von 22 bis 6 Uhr Schüler erwischen, wischen, Stinkbomben entschärfen, Peeves
  verscheuchen. Schnell hintereinander gibt eine Serie (bis ×5), nach jeder Nacht wählst du eine von drei Verbesserungen, am Ende
  steht deine Punktzahl in der Bestenliste. Der Spielstand der Geschichte bleibt unberührt
- **Strafkartei:** 40 Karteikarten über erwischte Schüler, sortiert in vier Schubladen (Notizbuch, Reiter „Strafkartei“)
- **Wetter:** an manchen Tagen Regen (auch Gewitter) oder Nebel. Bei Regen tragen die Schüler Matsch in den Korridor
- **Jahreszeugnis:** Am Ende jedes Schuljahrs wird auch der Hausmeister benotet (O, E, A, M, S, T) – nach dem, was du wirklich getan hast: gewischt, konfisziert, ermahnt, Zeit mit der Katze, ohnmächtig geworden. Gute Noten bringen Zeugnisgeld; alle Zeugnisse stehen im Notizbuch.
- **Kwikzauber, heimlich** (ab Jahr 2): die restlichen sieben Lektionen des Fernkurses, eine am Tag, am Schreibtisch im Büro. Keine klappt. Fast keine
- **Hausmeister-Turnier** (Jahr 4 bis 6): Monsieur Balai aus Beauxbatons und Igor Schrubb aus Durmstrang fordern Filch heraus – Wettwischen, Schülerfangen, Eimerlauf. Eine Prüfung pro Tag, der Sieger bekommt den Goldenen Eimer
- **Schloss verschönern:** Am Aktenschrank im Büro kauft Filch Fußmatte, Silbernapf, Mülltonne, Verbotsschild, ein Grammophon (mit Tänzchen), Banner und am Ende sein eigenes Denkmal in Bronze. Alles steht danach wirklich da
- **Krummbein** (Jahr 3 bis 6): Hermines Kater liegt im Korridor herum. Mrs. Norris kann ihn zum Wettrennen durch Korridor und Hof herausfordern; wer dreimal gewinnt, hat einen Freund
- **Bilanz** im Notizbuch: gelaufene Meter, gewischte Flecken, verdiente Sickel und wie viele Wörter Filch GEBRÜLLT hat
- **Raum der Wünsche** (freies Spiel ab Jahr 5): im Korridor dreimal an der „Wand, an der nichts ist“ vorbeigehen und an etwas denken – Halle der verlorenen Dinge (täglich drei Sachen suchen, ganz hinten wartet ein alter Brief), Wischparadies auf Zeit, oder etwas sehr Dringendes
- **Jahreszeiten nach Kalender:** Lädt man im freien Spiel (ab Jahr 2) zwischen Dezember und Februar, liegt Schnee; zur Weihnachtszeit hängen Girlanden, Kranz und ein Baum im Hof, um Halloween leuchten Kürbisse. Abschaltbar in den Einstellungen
- **Mäusejagd:** Im freien Spiel (ab Jahr 1) huschen täglich drei Mäuse durch den Korridor. Mit Mrs. Norris anschleichen, draufspringen und Filch schenken. Nach 3, 8 und 15 Mäusen wird sie dauerhaft besser.
- **Feiertage:** An echten Feiertagen (Weihnachten, 1. April, Halloween …) liegt im freien Spiel ein Päckchen im Büro.
- **Vorfälle** im freien Spiel nach jedem Schuljahr (ab Jahr 2): ein Niffler mit Filchs Schlüsselbund, eine Krötenplage, eine Überschwemmung, Cornwall-Wichtel (mit Laterne anlocken, Käfig zuschlagen) und bissige Monsterbücher (von hinten streicheln)
- **Dienstpost** ab Jahr 2 (Schreibtisch im Büro): täglich ein Beschwerdebrief, drei Tonlagen, Antwort am nächsten Morgen
- **Plaketten:** 155 selbst verliehene Auszeichnungen (Notizbuch, Reiter „Plaketten“) · **Abspann** nach dem Epilog
- **Levelauswahl:** jeder Speicherpunkt aus Prolog und Kapitel 1–10 direkt startbar. Normalerweise schaltet man sie durchs
  Spielen frei; zum Testen sind gerade alle offen (`UNLOCK_ALL` in `scripts/main.gd`)
- Prolog: Absperrung (BONK), Sprung über die Koffer, Klettern auf den Gepäckberg zur Truhe, Schlüssel mit Mrs. Norris, Anschleichen an den Stinkbomben-Schüler (mit Sichtkegel),
  **Zugfahrt** als kurze Zwischensequenz (zwei Sätze im Abteil, dann aus dem Fenster hinaus; am Ende fährt der Zug
  auf das Schloss zu) – Ankunft in Hogsmeade am Abend und geschwungener Fußweg hinauf zum Schlosstor: umstürzender Baum (drüberspringen),
  Bach mit Trittsteinen (danebentreten = nasse Füße, zurück ans Ufer); hinter dem Tor führt der Laternenweg weiter bis zum Schloss
- **Die Karte (M):** Pergament im Stil einer gewissen Karte zweier Rotschöpfe – faltet sich auf, Tinte breitet sich aus,
  Fußspuren mit Namensbändern für alle Leute, Aufgabenziel rot markiert. Hinlaufen muss man selbst. Liegt das Ziel in
  einem anderen Abschnitt (Kerker, Treppenhaus …), zeigt die Karte die Tür dorthin; die gelben Pfeile im Spiel erscheinen
  nur im eigenen Abschnitt
- Kapitel 1 (nachts, alle Schüler beim Festessen): Peeves' Schleim wischen (E halten), Ritterrüstung zusammenbauen, Zwillinge mit Mrs. Norris aufspüren,
  Sichtkegel + Entdeckungsmesser, Peeves als halber Verbündeter (lenkt ab – meistens)
- **Zwischensequenzen** (Kinobalken, mit Leertaste/E/Esc überspringbar): Filch hängt an Percys Ärmel und geht durch die Wand,
  ein Gepäckwagen mit Kofferturm kippt um und verteilt die Koffer über den Bahnsteig, zu Beginn von Kapitel 1 eine Kamerafahrt
  über den Hof, durch ein Fenster in die Große Halle zum Festessen und wieder hinaus zu Filch
- **Kapitel 2 „Halloween“:** Start in Filchs Büro (Brief vom Schulrat), Kürbisse für Hagrid schleppen (Peeves zerdeppert einen),
  **Nachtpatrouille** – Schüler schleichen durchs Schloss, manche unter einem Tarnumhang (unsichtbar, aber Fußspuren;
  Mrs. Norris sieht und wittert sie), wer Filch sieht oder rennen hört, haut ab. Dann Troll-Alarm: Schüler in die Schlafsäle
  schicken, durch den **Kerker** am Troll vorbei schleichen (Sichtkegel), ihm durchs **Treppenhaus** mit beweglicher Treppe
  in den 1. Stock folgen und das Mädchenklo aufräumen (Trollrotz wischen, Waschbecken aufrichten, Tür wieder einhängen).
  Kerker mit Bohlentüren im Verlies-Stil, Gittertüren, Ketten mit Fußfesseln, Stroh und Pfützen; der Troll schlägt mit der Keule zu,
  wenn er Filch erwischt, und bricht in einer kurzen Szene durch die Kerkertür. Trollspuren und Tarnumhang-Fußspuren als echte Fußabdrücke
- **Kapitel 4 „Prüfungen“ (Sommer):** Ruhe im Prüfungskorridor (Lärmquellen abstellen, bevor die Anzeige voll ist), Spickzettel in der
  Prüfungshalle (zwischen den Bänken schleichen und fünf Schummler erwischen; Mrs. Norris kann an Verdächtigen schnuppern), der **verbotene Korridor** mit einem dreiköpfigen
  Hund (Harfe aufziehen, putzen, leise sein), das Urteil über Mrs. Norris vor dem Schulrat – mit Zeugen, die man vorher überzeugt;
  **drei Enden** – und der letzte Zug. Danach Sommerferien: frei weiterspielen, bis man den Kalender im Büro umblättert
- **Kapitel 5 „Ein ganz ruhiges Jahr“ (Jahr 2):** ein fliegendes Auto landet in der **Peitschenden Weide** (Schrott einsammeln: roter Kreis =
  gleich kracht es; Mrs. Norris kann den Knoten drücken), Filchs heimlicher **Kwikzauber**-Fernkurs (Richtungen im Takt), die Schrift an der
  Wand (als Mrs. Norris dem Flüstern folgen), Nachtwachen **ohne Mrs. Norris** – wenn es zischt, **R halten = Augen zu** – und sechs
  schreiende **Alraunen** umtopfen (R = Ohren zu). Die Weide steht auch im freien Spiel auf den Ländereien und haut zu
- **Kapitel 6 (Jahr 3):** am Hogsmeade-Tag Erlaubniszettel kontrollieren (fünf Fälschungen), die **fette Dame** in den Gemälden suchen,
  dem schwarzen **Streuner** nachstellen, Laternen gegen die **Dementoren** anzünden (es wird kalt) und eine Vollmondnacht überstehen
- **Kapitel 7 (Jahr 4):** Turniergäste zum **Füßeabtreten** zwingen, die **Alterslinie** am Kelch bewachen, bei den **Drachen** Feuerwehr spielen
  (Eimer am Zuber füllen), die Bowle beim **Weihnachtsball** verteidigen und Leute aus dem **Labyrinth** holen
- **Kapitel 8 (Jahr 5):** Professor Umbridges **Bildungserlasse** aufhängen (hohe Leiter!), eine Wand bewachen, an der nichts ist,
  Schüler über den **Sumpf** im Korridor staken, 18 Feuerwerkskörper der Zwillinge erschlagen – und alles wieder abhängen
- **Kapitel 9 (Jahr 6):** Kontrolle mit dem **Geheimnisdetektor**, Malfoy am Ohr zur Party bringen, in der **Nacht des Dunklen Mals**
  sechs Erstklässler an drei Todessern vorbei in Sicherheit bringen, und ein stiller Morgen danach
- **Kapitel 10 (Jahr 7, Finale):** Zellen heimlich aufschließen, „Schüler nicht im Bett!“, die **Seifenschlacht** im Korridor
  (Seifenlauge auskippen, ausgerutschte Todesser wegfegen), aufräumen – und neunzehn Jahre später
- **Kapitel 3 „Weihnachten“ – ab hier offene Welt:** Die Hauptquest läuft weiter (Rezept für einen Besänftigungstrank
  aus der **Verbotenen Abteilung** der Bibliothek – nachts, mit einem unsichtbaren Besucher; **Hornpulver** aus Snapes
  Vorratskammer im Kerker – für Sickel kaufen oder heimlich nehmen, wenn er wegschaut; **Strafarbeit**: vier Schüler über
  die Ländereien zu Hagrid bringen und Ausreißer zurückpfeifen; drei versteckte **Zwielichtpilze** am Waldrand – unter
  einem Stamm, in einer Felsnische, oben auf dem Felsturm (Kletterpartie); erster Trank am Kessel: **E → Trank auswählen**,
  das Menü zeigt Zutaten und Inventar).
  Türen zeigen ihr Ziel: Katzenklappe = Hausmeister, Hauswappen = Treppenhaus, Buch = Bibliothek, Pfütze = Mädchenklo,
  Pokal, Mond = Astronomieturm, Gold/Stern = Schulleiter, Kette + Totenkopf = Kerker, vernagelt = verboten.
  Dazwischen ist alles frei begehbar, nichts muss:
  - **Ländereien** (Tür im Hof): Schloss mit Torturm und Uhr, Türmen, Großer Halle und Silhouette für die Fernsicht,
    Schneemann und Weihnachtsbaum am Portal, Eulerei, Bootshaus, Felsen, Bänke, Hagrids Hütte mit Kürbisbeet, See, Waldrand, Gewächshäuser, Weg Richtung
    Quidditch-Feld und Tor nach Hogsmeade – Schnee, Laternen. Wald, Feld und Dorf sind begehbar.
  - **Sickel & Nebenjobs:** Rüstungen ölen, Pokale polieren (Pokalzimmer), Müll aufheben, **Duellierclub für Squibs**.
    Neue Jobs = ein Eintrag in `FreeRoam.jobs()`.
  - **Duellierclub (Besenkammer am Ostabsatz):** Flummi gegen die Wand. A/W/D = Bahn links/Mitte/rechts – **halten** blockt
    (sicher, wenig Punkte), **im letzten Moment drücken** fängt; danach mit A/W/D zurückwerfen, aber nicht auf den
    Mülltonnendeckel (der deckt eine Bahn, Ball kommt schneller zurück). S = ducken bei hohen Bällen, Maus halten = blocken,
    E = aufhören. Drei Fehler beenden die Runde. Ab Combo 8 wird's in Filchs Kopf ein echtes Duell gegen Snape, Lockhart
    oder Malfoy (doppelte Punkte) – der erste Fehler holt ihn zurück, Flummi ins Gesicht. Rangliste der Squibs an der Wand:
    4 Sickel je überholtem Platz; Platz 1 bringt den **Goldenen Flummi** (Pokal im Büro + Fähigkeit: Geworfenes von
    frechen Schülern – Müll, Stinkbomben – mit E aus der Luft fangen).
  - **Notizbuch (J):** Hauptsache (Tränke für den Schulrat, Zutaten, aktuelles Ziel), **Ruf & Katze**, Nebenjobs, Kram (Sickel, Tag, Geheimgänge).
  - **Ruf & Katze (Entwurf, wächst noch):** Ansehen gibt es jetzt bei **Lehrern** und **Schülern** (zweiter Balken im HUD,
    ab Kapitel 3), dazu später Draht zu Peeves und Ruf in der Unterwelt. Ansehen fällt schneller, als es steigt.
    Mrs. Norris in verbotenen Bereichen (Schulleiterbüro, Verbotene Abteilung, Snapes Vorratskammer): wer sie sieht,
    schreibt einen **Katzenbericht** (Brett im Büro); unbemerkt sinkt das Ansehen nur leise (Gerüchte). Viel Katzeneinsatz
    bringt Beschwerden. Alle 4–9 Tage kommt **unangekündigt** ein Inspektor vom Schulrat und rechnet ab →
    **Rettungspunkte** (Ziel 100; viele Wege, nur die Summe zählt, überall „mittel“ reicht nicht).
    Leben: tiefer Sturz = **Humpeln** (langsam, kein Springen) bis zum Schlafen; bei 0 Leben aufwachen auf der Pritsche (ein paar Sickel weg).
  - **Kram & Illegales:** Ermahnte Übeltäter haben manchmal was dabei → **konfisziert** (Stinkbomben, Kracher, Liebestrank …,
    selten ein **Tarnumhang**: 2 Ladungen, Taste **T**, 45 s – keine Kontrollen, keine Katzenberichte, Schüler sehen nichts).
    Mrs. Norris kann in **Schultaschen** wühlen (Sickel, Schokofrösche, Ringe – Schüler-Ansehen sinkt, manchmal Katzenbericht)
    und in verbotenen Bereichen Dinge stibitzen (Buch aus der Verbotenen Abteilung, Phiole aus Snapes Vorrat, Dumbledores Socke).
    Gestohlenes/Verbotenes ist **illegal**: Lehrer (z. B. Quirrell auf seiner Runde) nehmen es Filch ab, Ansehen sinkt.
    Sicher ist es im **Aktenschrank „Konfisziert & höchst gefährlich“** im Büro.
  - **Fundsachen (nur Mrs. Norris):** täglich zwei verlorene Dinge im Erdgeschoss, ab in die **Fundkiste** im Büro –
    abwechselnd freut sich ein Schüler oder ein Lehrer (Ansehen, gute Tat für die Inspektion).
  - **Einbrüche:** Ist das Schüler-Ansehen unter 30, bricht nachts manchmal jemand ins Büro ein (Sachen aus dem Schrank,
    Sickel). Dagegen: Vorhängeschloss (12 Sickel, hält meistens) oder Zauberschloss (30 Sickel, hält immer).
  - **Draht zu Peeves** (schwebt am Pokalzimmer-Absatz im Treppenhaus): Stinkbomben, Kracher, Kotzpastillen verschenken →
    Draht steigt, Lehrer-Ansehen sinkt ein bisschen. Ab 25: Peeves steht 2 Minuten **Schmiere** (keine Katzenberichte –
    außer er petzt doch, ca. 15 %). Ab 50: Peeves verrät am Vorabend, wann der Inspektor kommt. Peeves vergisst schnell (−2 pro Tag).
  - **Der Mann am Bootshaus** (Ländereien, **nur nachts**): kauft alles Konfiszierte und Gestohlene (Tasche + Aktenschrank)
    → Sickel und **Ruf in der Unterwelt**. Je nach Ruf verkauft er Zwielichtpilze, Hornpulver, Tarnumhang-Ladungen,
    einen Käfig Ratten und gefälschtes Schulrats-Briefpapier. Manchmal sieht einer zu (Lehrer-Ansehen).
  - **Wege zur Rettung** (Übersicht im Notizbuch unter „Ruf & Katze“; nicht alle nötig, nur genug – Ziel 100):
    Briefe an den Schulrat (Schreibtisch, leicht, wenig, max. 6, können auffliegen) ·
    **Rattenplage** (Ratten vom Bootshaus im Korridor freilassen, Mrs. Norris fängt sie in 90 s vor Publikum – Lehrer dürfen's nicht sehen) ·
    **Schüler-Petition** (ab Schüler 50: 12 Unterschriften, dann zu Dumbledore) · **Gutachten von Hagrid** (will Drachenblut aus Snapes Vorrat) ·
    **Gutes Wort** bei McGonagall (ab Lehrer 50, alle 3 Tage, klappt nicht immer) ·
    **Schulrat erpressen** (Akte aus dem Schulleiterbüro + Unterwelt 40 – viel Gewinn oder viel Ärger) ·
    **Tränke für den Schulrat** (Hauptquest) · **Kampagne** „Schutzpatronin von Hogwarts“ (ab Schüler 75).
  - **Anhörung des Schulrats** (Tag 30, Erinnerung am Vortag): ab 100 Rettungspunkten bleibt Mrs. Norris
    („Kutscher, fahre weiter!“), 70–99 = 10 Tage Bewährung, darunter Fehlurteil + Einspruch (neue Anhörung in 14 Tagen).
  - **Schlafsaal der Erstklässler** (Nordgalerie, Tür zu – nur Mrs. Norris kommt durch die Katzenklappe): Koffer durchwühlen,
    nachts wacht manchmal einer auf. **Troll-Fund** im Klo (Zahn, Keulensplitter), **Peeves-Chaos** ab Draht 70.
  - **Kleinkram:** Kürbis am Beet ernten → im Aktenschrank zu **Kürbissaft** pressen (Filch trinkt automatisch, wenn die
    Puste leer ist). **Lampenöl:** die Laterne verbraucht Öl (nur im freien Spiel), Nachschub vom Mann am Bootshaus oder
    beim Rüstungen-Ölen. **Stolperdrähte:** täglich drei im Erdgeschoss – schleichend oder mit Mrs. Norris entdecken und
    entschärfen, sonst liegt Filch flach. **Sammelkarten „Berühmte Squibs“:** acht Stück überall versteckt (Notizbuch → Kram).
  - **Allerlei-Bohnen** (beim Müllsammeln, Konfiszieren, aus Schultaschen) sind die Schülerwährung: **Bohnen-Benny** im Hof
    tauscht sie gegen Kürbissaft, Karten-Tipps, Gerüchte über den Inspektor oder guten Ruf – oder Filch isst selbst eine
    (Geschmack: Überraschung). **Spuckrohr** (vom Mann am Bootshaus, Taste **G**): schießt Bohnen – Schüler erschrecken
    und lassen was fallen, Lehrer gucken böse, Peeves ist begeistert.
  - **Familienerbstück:** ein alter Brief ganz hinten im Aktenschrank (ab Tag 2) führt zu einem Schlüssel im Kerker
    (nur Mrs. Norris riecht ihn) – und zur untersten Schublade im eigenen Büro. Belohnung: Mamas Ölkännchen (Laterne braucht kaum noch Öl).
  - **Albtraum:** manchmal träumt Filch beim Schlafen in der Nacht – spielbar: Müll, der sich beim Aufheben verdoppelt.
  - **Schickes Büro:** im Aktenschrank-Menü „Büro verschönern“ – Teppich, Mrs.-Norris-Gemälde, Ohrensessel
    (Puste voll + kein Humpeln nach dem Schlafen), Kronleuchter mit ewigen Kerzen (morgens Lampenöl). Alles zusammen: Rettungspunkte.
  - **Peeves als Endgegner** (ab Tag 12): Peeves klaut Mrs. Norris' Halsband und verschanzt sich oben im Treppenhaus.
    Viermal schnappen in 4 Minuten, während er zwischen den Absätzen hin- und herspringt und Wasserbomben wirft
    (ausweichen!). Spuckrohr-Treffer betäuben ihn kurz. Verloren? Am nächsten Tag nochmal.
  - **Der Verbotene Wald** (Gatter westlich von Hagrids Hütte): dunkel, Nebel, Rascheln, Augen im Dunkeln – die Karte hilft
    hier nicht. **Waldkräuter** pflücken → im Aktenschrank zu einem **Muntermacher** brauen (2 Minuten keine Ermüdung).
    Hinten wohnt eine **Riesenspinne** (Abstand halten!), auf einer Lichtung steht nachts ein **Einhorn** – Filch ist zu laut,
    aber Mrs. Norris kann sich anschleichen (Einhornhaar, wertvoll beim Mann am Bootshaus).
    **Strafarbeit** (manche Nächte ab Tag 3): zwei Nachsitzer vom Schlossportal zur Lichtung führen und wieder raus –
    wer abhaut, muss eingefangen werden.
  - **Schulrat-Tränke 2 und 3** (Zutaten von „Bossen“, Rezept erscheint am Kessel):
    Starker Besänftigungstrank = **Spinnengift** (Spinne mit brennender Laterne vom Nest weglocken, dann holt
    Mrs. Norris den Giftbeutel) + Trollzahn + 2 Waldkräuter; Vergiss-den-Kater-Trank = **Poltergeist-Schleim**
    (Peeves-Endkampf) + Einhornhaar + 2 Waldkräuter. Je Trank viele Rettungspunkte.
  - **Abendessen in der Großen Halle** (alle 4 Tage beim Wechsel in die Nacht): Dumbledore macht Ansagen – Gags und
    echte Hinweise (Anhörung, Peeves, Snapes Vorräte). Manchmal bricht eine **Essensschlacht** los: 8 Flecken in
    80 Sekunden wegwischen, während Pudding fliegt.
  - **Die Verschwörung** (ab Tag 5): Ein Riss in der Korridorwand, ein Zettel mit „L“, eine Haaröl-Fährte für
    Mrs. Norris, ein Brief von „Malfoy & Partner“ – und nachts sägt jemand an den Säulen. Auf die Lauer legen
    (Laterne aus, schleichen, nicht erwischen lassen), dann am Schreibtisch entscheiden: Dumbledore, Erpressung
    oder Tagesprophet.
  - **Quidditch-Tribünen fegen** (jeder 3. Tag, tagsüber): durchs Feldtor im Osten unter die Tribünen – Popcorn, Wimpel,
    verlorene Zähne, 8 Sickel. Von oben brüllt jemand nach Fleisch.
  - **Geheimgang nach Hogsmeade** (bucklige Hexe im Korridor): Mrs. Norris wittert erst den Luftzug, dann „Dissendium!“.
    Im Dorf: Honigtopf, Zonkos (Konfisziertes verkaufen), Drei Besen (Butterbier, Rosmertas Tratsch mit Hinweisen),
    Eulenpost (Brief ans Ministerium), Derwisch & Banges (Lampenöl, Zauberschloss). Nachts hat nur der Pub offen.
  - **Pärchen erwischen** (nachts ab Tag 3): Kichern in dunklen Ecken – leise anschleichen, sonst laufen sie weg.
  - **Schneeballschlacht** (jeder 5. Tag, Ländereien): vier Schüler bewerfen Filch – alle einfangen.
  - **Thestral** (nachts im Wald): nur Mrs. Norris sieht ihn. Anschnurren gibt Thestralhaar.
- **Mrs. Norris** sieht jetzt näher an den Filmen aus: hager, graubraun getigert, große Laternenaugen (eigene Version).
- **Speichern:** Pause → „Speichern“ (3 Slots), Hauptmenü → „Laden“. Im freien Spiel wird nach jedem Schlafen automatisch gespeichert.
  - **Schwarzes Brett** und **Pritsche** im Büro: Schlafen wechselt zwischen Tag und Nacht, ein neuer Tag erneuert die Jobs.
- **Großes Treppenhaus als Zentrale** (immer offen, auch in Kapitel 1 und während des Festessens): Senke mit dem Weg
  hinunter zum Kerker, feste Treppen zum Ostabsatz (Besenkammer) und weiter zum Ostbalkon (Pokalzimmer), zwei schwebende
  Inseln, Westgalerie (Mädchenklo, Bibliothek) und Nordgalerie (verbotener 3. Stock, Astronomieturm). **Drei Drehtreppen**
  schwenken wie im Film zwischen echten Absätzen hin und her (Ostabsatz ↔ Süd-/Nordinsel, Westgalerie ↔ Süd-/Nordinsel,
  Nordgalerie ↔ Westgalerie/Ostbalkon) – auch mit Filch darauf. Während des Schwenkens sperrt eine Kette das Ende.
- **Leben & Fallschaden:** Stürze ab gut 4 m tun weh (mild), Leben erholt sich langsam. Wird Filch ohnmächtig, wacht er
  in seinem Büro auf – konfiszierte Sachen, die er noch bei sich trug, sind dann weg. Im Büro wird automatisch eingelagert.
- **Troll:** stürmt heran, wenn er Filch entdeckt, trifft mit der Keule und wirft ihn um – dann zurück an den Kerkereingang.
- **Geheimgänge** (Wandteppich, Statuen, Falltür, lockerer Stein): erst untersuchen und finden – Mrs. Norris wittert sie
  (Glitzern), Filch spürt einen Luftzug. Danach kann man von jedem gefundenen Gang zu jedem anderen reisen. Gefundene Gänge
  gehören zum Spielstand – bei „Neues Spiel“ (oder einem Level aus der Auswahl) muss man sie wieder entdecken.
- Schloss aus der Browser-Version: Hof, Terrasse, Korridor, Fackeln mit Funken, Ritterrüstungen
- Figuren-Galerie hinter der Tür im Korridor (alle Figuren mit eigenen Gesten)
- Schüler-Grüppchen und Spaziergänger, Sprechblasen. Nur etwa 40 % reagieren auf Filch, davon ist gut die Hälfte frech
  oder lässt Müll fallen (aufheben). **Ermahnen** der Schuldigen bringt Ansehen; wer fünfmal hintereinander Unschuldige
  anschnauzt, verliert Ansehen
- **Sprachausgabe:** nur noch für direkte Zitate aus deutschen Fan-Synchros (Hagrid-„fett“-Gespräch, Dumbledores
  Zitronenbonbons, „Schinken.“ …) plus „… Ich hasse diese Wand.“ / „Ich hasse Dumbledore.“. Schüler zitieren nur ganz selten.
  Alles andere ist Text mit Gebrabbel. Stimmen nur noch aus Einzelsprecher-Modellen (verständlicher); pro Zeile werden
  mehrere Aufnahmen erzeugt und die per Spracherkennung verständlichste behalten. Abschalten: Einstellungen → „Sprachausgabe“
- **Dumbledore** trägt mit jedem Kapitel mehr Gold am Umhang, sitzt beim Festessen auf seinem goldenen Lehnstuhl und ab
  Kapitel 2 in seinem **Büro** (Wasserspeier am Ostabsatz des Treppenhauses) – man kann mit ihm reden
- Eigene Musik und Geräusche (synthetisiert), eigenes Titelthema (Celesta-Walzer in e-Moll, `tools/make_theme.py`), Vogelgezwitscher draußen

## Steuerung
WASD laufen · Maus Kamera (ins Bild klicken) · Mausrad Zoom · Shift rennen · Strg schleichen an/aus ·
Leertaste springen / an Kanten hochziehen · E benutzen (halten = wischen) · Q Filch ↔ Mrs. Norris ·
M Karte · J Notizbuch · L Laterne · T Tarnumhang · G Spuckrohr · R Augen/Ohren zuhalten (ab Kapitel 5) · N Aufgabe überspringen · Esc/P Pause (dort auch Einstellungen)
Alle Tasten lassen sich unter Einstellungen → Tastenbelegung ändern.
**Controller:** einfach anstecken und einen Knopf drücken, die Tastenhinweise im Spiel stellen sich um. Linker Stick laufen ·
rechter Stick Kamera · A springen/wählen · X benutzen (halten) · B schleichen, in Menüs zurück · Y Katze · RT rennen · LT Augen/Ohren
zuhalten · LB Laterne · RB Spuckrohr · Ansicht Karte · Menü Pause · Steuerkreuz: ↑ Kamera-Abstand, ↓ Notizbuch, ← Tarnumhang, → Aufgabe überspringen. In Minispielen mit Auswahl 1/2/3: ←, ↑, →.

**Koop (Soft-Koop):** Einstellungen → Koop → „Gamepad steuert Mrs. Norris“. Dann spielt Spieler 1 Filch mit Tastatur/Maus
und Spieler 2 die Katze mit dem Gamepad: linker Stick laufen · A springen · X halten = Katzen-Aktion · RB rennen ·
LB schleichen · Y miauen. Die Kamera bleibt bei Filch; läuft die Katze zu weit weg, kommt sie zurück.

## Für die Entwicklung
- Schloss neu exportieren: `node scripts/export-godot-world.cjs` (im Hauptordner)
- Figuren neu exportieren: `node scripts/export-godot-chars.cjs [regex]`
- Sprachausgabe neu erzeugen (nur fehlende/geänderte Zeilen): `VOICE_TAKES=8 PIPER_VOICES=<ordner mit de_DE-*.onnx> python godot/tools/make_voices.py`
  (braucht `pip install piper-tts faster-whisper` und ffmpeg; Stimmen: thorsten-high, thorsten_emotional, karlsson, pavoque, eva_k, kerstin).
  Welche Zeilen gesprochen werden: `QUOTES` in `godot/tools/voice_lines.py`
- Texturen / Geräusche / Pergament neu erzeugen: `python3 godot/tools/make_textures.py`, `python3 godot/tools/make_audio.py`,
  `python3 godot/tools/make_parchment.py`
- Schriften der Karte (Caveat, Homemade Apple, IM Fell English) stehen unter OFL bzw. Apache-Lizenz, siehe `fonts/LICENSE-*.txt`
- Automatische Tests: `godot --path godot -- --dev=story` (bzw. `--dev=mech`, `shots`, `map`, `jump`, `follow`, `climb`, `lantern`, `props`, `restart`, `title`,
  `cine` – Zwischensequenzen, `rooms` – Kapitel-2-Räume, `settings`, Auswahl mit `CINE=1,2,3`, `peek` – Blickpunkte mit `PEEK="x,y,z>x,y,z;…"`);
  Bilder landen in `$SHOT_DIR`; `DEV_START=2,0` startet `story` direkt bei Kapitel 2 (`3,0` bei Kapitel 3)
