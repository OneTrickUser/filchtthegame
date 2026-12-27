# Wer ist in welchem Schuljahr noch (oder schon) in Hogwarts? Kapitel 1–4 = Jahr 1, 5 = Jahr 2 … 10 = Jahr 7.
class_name Zeit
extends RefCounted

# Freies Spiel nach dem Schuljahr (main.story_done): die Verteidigungslehrer halten nie länger als ein Jahr, und nach Jahr 6 leitet McGonagall
static var ferien := false

# Lehrer auf Runde im Schloss (kontrolliert Filchs Taschen): der jeweilige Lehrer für Verteidigung gegen die dunklen Künste
static func runde(k: int) -> String:
	if ferien and k >= 4 and k <= 7:
		return "g_snape"
	return { 5: "g_lockhart", 6: "g_lupin", 7: "g_moody", 8: "g_trelawney", 9: "g_slughorn", 10: "g_slughorn", 99: "g_slughorn" }.get(k, "g_quirrell")

# Platz des Verteidigungslehrers am Lehrertisch
static func tisch(k: int) -> String:
	if ferien and k >= 4 and k <= 8:
		return "g_trelawney"
	return "g_umbridge" if k == 8 else runde(k)

static func leiter(k: int) -> String:
	return "g_mcgonagall" if k == 10 or trauer(k) else "g_dumbledore"

static func trauer(k: int) -> bool:          # der Sommer nach Jahr 6
	return k == 9 and ferien

static func ist(n: String, k: int) -> bool:        # Schüler, die inzwischen weg sind
	match n:
		"percy": return k <= 6
		"g_cedric", "g_krum", "g_fleur": return k <= 7
		"fred", "george": return k <= 8
	return true

# Gespräche im Korridor: [0] Dumbledore, [1] McGonagall (Kapitel 10: [0] Hagrid, [1] McGonagall)
const LEHRER := {
	5: [
		[[1, "Gilderoy hat sein eigenes Porträt signiert. Dann hat das Porträt IHN signiert."], [0, "Wenigstens sind sie sich einig."]],
		[[1, "Zwei Schüler, ein fliegendes Auto und ein sehr alter Baum."], [0, "Wie geht es dem Baum?"]],
		[[0, "Hören Sie auch manchmal eine Stimme in der Wand, Minerva?"], [1, "Das ist Argus. Er flucht im Geheimgang."]],
		[[1, "Lockhart will den Schülern zeigen, wie man Knochen heilt."], [0, "Oh. Wie viele Knochen haben wir noch?"]],
		[[0, "Das Mädchenklo ist schon wieder überschwemmt."], [1, "Argus weint im ersten Stock. Ich habe ihm ein Taschentuch gebracht. Er hat damit gewischt."]],
	],
	6: [
		[[1, "Die Dementoren stehen am Tor, Albus."], [0, "Ich weiß. Ich habe ihnen Schokolade angeboten. Sie verstehen keinen Spaß."]],
		[[1, "Remus ist schon wieder krank."], [0, "Ja. Ungefähr einmal im Monat. Kurios."]],
		[[0, "Sibyll hat meinen Tod vorhergesagt."], [1, "Meinen auch. Am Dienstag. Um vier. Ich hatte da Unterricht."]],
		[[1, "Die Fette Dame weigert sich, in ihr Gemälde zurückzugehen."], [0, "Haben wir noch ein dünneres?"]],
		[[1, "Miss Granger war heute in drei Kursen. Gleichzeitig."], [0, "Und Mr. Weasley in keinem. Es gleicht sich aus."]],
	],
	7: [
		[[1, "Die Durmstrangs haben ihr Schiff im See geparkt."], [0, "Hat der Krake einen Strafzettel geschrieben?"]],
		[[1, "Alastor hat Draco Malfoy in ein Frettchen verwandelt!"], [0, "Ein hübsches?"], [1, "… Ja. Leider."]],
		[[0, "Freuen Sie sich auf den Ball, Minerva?"], [1, "Ich habe geübt. Mit einem Besen. Der Besen hat geführt."]],
		[[1, "Madame Maximes Pferde trinken nur Whisky."], [0, "Hagrid hat sich freiwillig als Vorkoster gemeldet."]],
		[[1, "Wer hat denn nun Potters Namen in den Kelch geworfen?"], [0, "Ich habe ihn GANZ RUHIG danach gefragt."]],
	],
	8: [
		[[1, "Sie hat schon wieder gehüstelt, Albus."], [0, "Ich habe ihr Hustenbonbons hingelegt. Brausende. Seit Montag schwebt sie manchmal."]],
		[[1, "Erlass Nummer achtundvierzig: Lächeln nur noch mit Formular."], [0, "In dreifacher Ausfertigung?"], [1, "Rosa."]],
		[[1, "Sie hat meinen Unterricht INSPIZIERT."], [0, "Und?"], [1, "Ich habe ihren Stuhl in einen Igel verwandelt. Aus Versehen. Zweimal."]],
		[[0, "Argus wirkt so glücklich in letzter Zeit."], [1, "Ja. Es ist unheimlich."]],
		[[1, "Wo treffen sich diese Schüler bloß immer?"], [0, "Welche Schüler? Ich sehe hier nur eine sehr leere Wand."]],
	],
	9: [
		[[1, "Horace sammelt schon wieder Schüler."], [0, "Solange er sie nicht einklebt."]],
		[[1, "Ihre Hand, Albus …"], [0, "Ein Küchenunfall. Ich wollte einen Toast."]],
		[[1, "Mr. Weasley ist voller Liebestrank und schwärmt für einen Aktenschrank."], [0, "Ist es Argus’ Schrank?"], [1, "Argus ist eifersüchtig."]],
		[[0, "Wissen Sie, Minerva, ich bereue wenig. Vielleicht die lila Socken."], [1, "Die waren wirklich schlimm, Albus."]],
		[[1, "Geheimnis-Detektoren an jedem Eingang. Heute hat einer bei MIR gepiept."], [0, "Katzenminze?"], [1, "… Kein Wort."]],
	],
	10: [
		[[1, "Hagrid, wessen Drache schläft da auf dem Gewächshaus?"], [0, "Is’ nur’n ganz KLEINER, Frau Direktor."]],
		[[0, "Der kleine Potter war heut’ im Wald."], [1, "Welcher?"], [0, "Alle."]],
		[[1, "Neville hat im Unterricht nur EINE Alraune verloren. Er wird besser."], [0, "Die sitzt bei mir. Mag Kekse."]],
		[[0, "Argus is’ immer noch da, hm?"], [1, "Er geht erst, wenn der Boden sauber ist. Also nie."]],
	],
}

# McGonagall [1] und Flitwick [0] im Korridor, wenn Dumbledore in seinem Büro sitzt
const KOLLEGEN := [
	[[0, "Minerva, jemand hat meinen Bücherstapel um ein Buch gekürzt. Ich sehe die Klasse nicht mehr."], [1, "Und die Klasse Sie, Filius?"], [0, "Die hat es noch nicht bemerkt."]],
	[[1, "Riechen Sie das? Frisch gewischt."], [0, "Riechen? Ich bin eben den halben Korridor hinuntergerutscht. Herrlich!"]],
	[[0, "Mein Froschchor hat Husten."], [1, "Die Schüler oder die Frösche?"], [0, "Das ist beim Singen schwer zu sagen."]],
	[[1, "Haben Sie Albus gesehen?"], [0, "In seinem Büro. Er sortiert Bonbons nach Mut."]],
	[[0, "Heute sind alle Federn geflogen. Alle! Nur nicht die, die sollten."], [1, "Und Mr. Finnigans?"], [0, "Ist jetzt Asche. Fliegende Asche. Ich habe ihm fünf Punkte gegeben."]],
	[[1, "Zehn Punkte Abzug, weil er im Gang gerannt ist."], [0, "Wovor denn?"], [1, "Vor Argus."], [0, "Dann hätte ich ihm zehn gegeben."]],
]

# Der Sommer nach Jahr 6: [0] Hagrid, [1] McGonagall
const TRAUER := [
	[[0, "Er hätt’ gewollt, dass wir was essen."], [1, "Er hätte gewollt, dass wir PUDDING essen, Hagrid."]],
	[[1, "Der Boden in der Eingangshalle glänzt wie nie."], [0, "Argus wischt seit drei Tagen. Lassen Sie ihn."]],
	[[0, "Fang hat heut’ Nacht geheult."], [1, "Das war Argus."], [0, "… Fang auch."]],
	[[1, "Ich finde überall Zitronendrops. In JEDER Schublade."], [0, "Ich ess sie nich’. Ich heb sie auf."]],
]

# Worüber Schülergruppen in diesem Schuljahr tuscheln (abwechselnde Sätze) – unabhängig von den Zitaten
const TUSCHELN := {
	2: [
		["Hast du den Troll gesehen?", "Gesehen nicht. Aber gerochen.", "Das war Goyle."],
		["Hermine hat einen Troll besiegt!", "Mit was?", "Mit Ron.", "… Als Waffe?"],
		["Potter ist im Quidditch-Team. Als Erstklässler!", "Mein Vater hätte gern ein Wort dazu.", "Dein Vater hat zu allem gern ein Wort."],
	],
	3: [
		["Was ist eigentlich im dritten Stock?", "Der qualvolle Tod.", "Und dahinter?"],
		["Ich hab im Verbotenen Wald ein Einhorn gesehen.", "Echt?", "Oder Hagrid im Nachthemd."],
		["Quirrell riecht nach Knoblauch.", "Wegen der Vampire.", "Es wirkt. Ich halte auch Abstand."],
	],
	4: [
		["Hast du für Verwandlung gelernt?", "Ich hab eine Maus in eine Schnupftabaksdose verwandelt.", "Super!", "Sie niest."],
		["Noch drei Wochen bis zu den Ferien.", "Und dann?", "Schlafen. Ohne dass jemand mit der Laterne reinleuchtet."],
		["Hausaufgaben über die Ferien. Zwei Rollen Pergament.", "Breit oder lang?", "… Du bist ein Genie."],
	],
	5: [
		["Die Kammer des Schreckens wurde geöffnet!", "Von wem?", "Keine Ahnung. Aber Filch muss sie putzen."],
		["Lockhart hat mir ein Autogramm gegeben.", "Wolltest du eins?", "Ich wollte aufs Klo."],
		["Alle Versteinerten haben in einen Spiegel geguckt.", "Goyle guckt nie in den Spiegel.", "Deshalb lebt der noch."],
		["Ich hab Ohrenschützer für Kräuterkunde. Die rosa Puschel-Dinger.", "Die schützen vor Alraunen?", "Vor Freunden vor allem."],
		["Ron spuckt Schnecken.", "Immer noch?", "Er hat ihnen inzwischen Namen gegeben."],
		["Im Mädchenklo wohnt ein Geist.", "Und was macht der da?", "Heulen. Also eigentlich wie alle."],
	],
	6: [
		["Black ist ins Schloss eingebrochen. An Halloween!", "Und was hat er geklaut?", "Nix. Er hat ein Bild verprügelt."],
		["Mein Irrwicht ist meine Oma.", "Wovor hast du da Angst?", "Vor dem Küssen."],
		["Trelawney sagt, ich sterbe am Donnerstag.", "Dann brauchst du die Hausaufgaben für Freitag nicht.", "Das ist der erste gute Tag dieses Jahr."],
		["Hermine war gerade in Arithmantik.", "Nee, die saß neben mir in Wahrsagen.", "Dann hat sie bestimmt eine Schwester.", "Die heißt auch Hermine?"],
		["Professor Lupin sieht müde aus.", "Nur bei Vollmond.", "Schläft der bei Licht schlecht?", "Wird’s wohl sein."],
		["Hagrids Hippogreif hat Malfoy gekratzt.", "Schlimm?", "Der Hippogreif hat’s gut überstanden."],
	],
	7: [
		["Krum hat mich angeguckt!", "Du standst vor dem Klo.", "TROTZDEM."],
		["Hast du schon wen für den Ball?", "Ja. Meinen Cousin.", "Echt?", "Er weiß es noch nicht."],
		["Moody hat aus Malfoy ein Frettchen gemacht.", "Das war der beste Tag meines Lebens.", "Meiner auch. Und ich bin in Slytherin."],
		["Die aus Beauxbatons finden unser Essen zu schwer.", "Ich finde deren Taschen zu schwer.", "Warum trägst du deren Taschen?", "… Sie hat gelächelt."],
		["Potter muss gegen einen Drachen kämpfen!", "Und wir?", "Zaubertränke.", "Ich nehm den Drachen."],
		["Tragen Durmstrangs Pelz auch unter dem Pelz?", "Ich frag nicht.", "Ich hab gefragt. Ja."],
	],
	8: [
		["Erlass Nummer 24: keine Gruppen über drei Leute.", "Wir sind zwei.", "Zähl dich nicht so klein."],
		["*hem hem*", "HÖR AUF, ich hab mich fast eingenässt!"],
		["Was lernen wir bei Umbridge?", "Kapitel eins: Grundlagen für Anfänger.", "Und in Kapitel zwei?", "Kapitel eins nochmal lesen."],
		["Kommst du heute Abend?", "Wohin?", "Zu … Häkelclub.", "Bring deinen Zauberstab mit."],
		["Die Weasleys haben einen Sumpf in den Gang gezaubert!", "Und Filch?", "Der fährt die Leute mit dem Boot rüber.", "Nimmt der Trinkgeld?"],
		["Ihre Teller miauen.", "Wessen Teller?", "Umbridges. An der Wand. Lauter Katzen.", "Mrs. Norris hat bestimmt Hausverbot."],
	],
	9: [
		["Ich hab heute Felix Felicis getrunken!", "Und?", "Ich bin die Treppe runtergefallen. Aber WEICH."],
		["Ron und Lavender knutschen schon wieder.", "Wo?", "Überall. Das ist ja das Problem."],
		["Filch hat mich mit so ’nem Stab abgesucht.", "Und was hat er gefunden?", "Meine Würde. Hat er behalten."],
		["Slughorn hat mich eingeladen!", "Hast du berühmte Verwandte?", "Mein Onkel saß mal neben einem."],
		["Ich hab Liebestrank in den Keksen gerochen.", "Und?", "Ich liebe Kekse.", "Das ist normal."],
		["Montague steckte im Verschwindekabinett fest.", "Wie lange?", "Bis er im Klo wieder rauskam.", "Ich hab auch schon solche Tage gehabt."],
	],
	10: [
		["Mein Papa sagt, Filch war schon zu seiner Zeit alt.", "Mein Opa sagt das auch.", "Wie alt ist die Katze?!"],
		["Ist das DER Mopp?", "Aus der Schlacht?", "Ja.", "Fass ihn nicht an. Er spürt das."],
		["Professor Longbottom hat eine Schlange geköpft.", "Der?! Der hat gestern über einen Kaktus geweint.", "Der Kaktus war krank."],
		["James Potter hat schon wieder Nachsitzen.", "Bei wem?", "Filch.", "Was macht man da?", "Wischen. Und zuhören."],
		["Mein Vater hatte früher eine Karte vom ganzen Schloss.", "Und wo ist die jetzt?", "James sagt: „Welche Karte?“"],
	],
}

static func tuscheln(k: int) -> Array:
	if k == 9 and ferien:
		return [["Weißt du noch, wie er immer von Socken geredet hat?", "Ich hab ihm welche geschickt. Jedes Jahr.", "Ich auch."],
			["Filch hat heute gar nicht geschimpft.", "Ich hab extra Matsch reingetragen.", "Und?", "Er hat genickt."]]
	return TUSCHELN.get(k, [])

# Ansagen beim Abendessen, je Schuljahr
const HALLE := {
	5: ["An den Wänden stehen neuerdings Botschaften. Mr. Filch bittet darum, künftig abwaschbare Tinte zu nehmen.", "Professor Lockhart verteilt Autogramme. Bitte nehmen Sie eins, sonst hört er nicht auf."],
	6: ["Die Dementoren am Tor sind KEINE Dekoration. Bitte nicht füttern. Vor allem nicht mit Erstklässlern.", "Wer einen großen schwarzen Hund sieht: Er ist stubenrein. Mr. Filch hat das überprüft."],
	7: ["Unsere Gäste aus Durmstrang bitten um wärmere Duschen. Unsere Gäste aus Beauxbatons bitten um andere Gäste aus Durmstrang.", "Für den Ball gilt: Festumhang, saubere Schuhe, und Mr. Filch ist KEIN Tanzpartner. Er hat gebissen."],
	8: ["Laut Erlass Nummer dreiundvierzig darf ich keine Ansagen mehr machen. Dies ist also keine.", "Professor Umbridge erinnert daran, dass Freude nur dienstags erlaubt ist. Heute ist Mittwoch. Haben Sie Geduld."],
	9: ["Mr. Filch untersucht am Eingang jede Eule. Die Eulen haben sich beschwert. Schriftlich.", "Scherzartikel von Weasleys Zauberhafte Zauberscherze sind verboten. Ich habe gestern alle getestet. Großartig."],
	10: ["Die Winkelgasse 93 liefert ab sofort nicht mehr an die Schule. Mr. Filch hat die Eule persönlich zurückgeschickt.", "Der Brunnen im Hof ist kein Klettergerüst. James Potter, setzen Sie sich."],
}

# Warum es dieses Jahr wieder kein Lampenöl gibt (Notizbuch)
static func ausgaben(k: int) -> String:
	return { 5: "sechzehn Ganzkörperspiegel für einen gewissen Lehrer", 6: "Schokolade, sehr viel Schokolade", 7: "ein Turnier, drei Drachen und deren Futter", 8: "rosa Farbe", 9: "Geheimnis-Detektoren, die bei Katzen piepen", 10: "ein neues Schloss, im Wesentlichen" }.get(k, "ein gewisser Kelch für ein gewisses Turnier, man muss vorsorgen")
