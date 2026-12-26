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

# Der Sommer nach Jahr 6: [0] Hagrid, [1] McGonagall
const TRAUER := [
	[[0, "Er hätt’ gewollt, dass wir was essen."], [1, "Er hätte gewollt, dass wir PUDDING essen, Hagrid."]],
	[[1, "Der Boden in der Eingangshalle glänzt wie nie."], [0, "Argus wischt seit drei Tagen. Lassen Sie ihn."]],
	[[0, "Fang hat heut’ Nacht geheult."], [1, "Das war Argus."], [0, "… Fang auch."]],
	[[1, "Ich finde überall Zitronendrops. In JEDER Schublade."], [0, "Ich ess sie nich’. Ich heb sie auf."]],
]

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
