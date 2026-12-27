# Filchs Bilanz: zählt still mit, was über das ganze Spiel passiert (Notizbuch, Reiter „Bilanz“).
# Speichert in ruf.wege.bl, also im Spielstand. Alles andere ist Prahlerei.
class_name Bilanz
extends RefCounted

const VERGLEICH_WEG := [[0.0, "Bis zur Tür und zurück."], [500.0, "Einmal um den See. Der Krake hat gewinkt."], [2000.0, "Bis Hogsmeade. Und es war geschlossen."], [6000.0, "Bis Hogsmeade und zurück. Zweimal. Mit Mopp."],
	[15000.0, "Weiter, als der Hogwarts-Express an einem schlechten Tag kommt."], [42195.0, "Ein Marathon. In diesen Stiefeln."], [80000.0, "London. Beinahe. Er wollte da nie hin."]]
const VERGLEICH_LAUT := [[0, "Verdächtig ruhig."], [60, "Die Porträts haben um Ruhe gebeten."], [250, "Man hört ihn im Nordturm."], [700, "Man hört ihn in Hogsmeade."], [1500, "Die Alraunen tragen jetzt Ohrenschützer."], [3000, "Amtlich als Wetter eingestuft."]]

static var _p := Vector3.INF
static var _k := Vector3.INF
static var _t := 0.0

static func plus(g, k: String, n := 1.0) -> void:
	if g.ruf == null:
		return
	var b: Dictionary = g.ruf.wege.get("bl", {})
	b[k] = float(b.get(k, 0.0)) + n
	g.ruf.wege["bl"] = b
	Prophet.melde(k)

static func wert(g, k: String) -> float:
	return float(g.ruf.wege.get("bl", {}).get(k, 0.0)) if g.ruf else 0.0

# zweimal je Sekunde: Wege von Filch und Mrs. Norris (Sprünge durch Türen und Szenen zählen nicht)
static func tick(g, dt: float) -> void:
	_t += dt
	if _t < 0.5:
		return
	if g.state == "play" and not g.in_cine and g.filch and g.cat:
		plus(g, "zeit", _t)
		for e in [[g.filch, _p, "weg"], [g.cat, _k, "katzenweg"]]:
			var p: Vector3 = e[0].global_position
			var d: float = Vector2(p.x - e[1].x, p.z - e[1].z).length() if e[1] != Vector3.INF else 0.0
			if d > 0.02 and d < 5.0:
				plus(g, e[2], d)
	_t = 0.0
	if g.filch and g.cat:
		_p = g.filch.global_position
		_k = g.cat.global_position

# Wörter in GROSSBUCHSTABEN (ab drei Buchstaben), die Filch von sich gibt
static func gebruellt(g, text: String) -> void:
	var n := 0
	var w := ""
	for c in text + " ":
		if c.to_upper() != c.to_lower() or c == "ß":
			w += c
		else:
			if w.length() >= 3 and w == w.to_upper():
				n += 1
			w = ""
	if n > 0:
		plus(g, "laut", n)

static func _spruch(liste: Array, v: float) -> String:
	var s: String = liste[0][1]
	for e in liste:
		if v >= e[0]:
			s = e[1]
	return s

static func _zahl(v: float) -> String:              # 12345 → 12.345
	var s := str(int(round(v)))
	var aus := ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0:
			aus += "."
		aus += s[i]
	return aus

static func seite(g) -> String:
	var w := func(k: String) -> float: return wert(g, k)
	var weg: float = w.call("weg")
	var laut: float = w.call("laut")
	var std := int(w.call("zeit") / 3600.0)
	var minu := int(w.call("zeit") / 60.0) % 60
	var s := "[font_size=22][b]Bilanz eines Hausmeisters[/b][/font_size]\n[i]Fünfundzwanzig Jahre ohne Beförderung. Aber mit Buchführung.[/i]\n\n"
	var z := func(name: String, v: String, spruch: String) -> String:
		return "[b]%s:[/b] %s\n[font_size=16][color=#6b4a2a][i]%s[/i][/color][/font_size]\n" % [name, v, spruch]
	s += z.call("Im Dienst", ("%d Std. %d Min." % [std, minu]) if std > 0 else "%d Min." % minu, "Bezahlt wird davon ungefähr die Hälfte.")
	s += z.call("Zu Fuß unterwegs", ("%s m" % _zahl(weg)) if weg < 10000.0 else "%.1f km" % (weg / 1000.0), _spruch(VERGLEICH_WEG, weg))
	s += z.call("Mrs. Norris", "%s m auf leisen Pfoten" % _zahl(w.call("katzenweg")), "Gemessen in Katzenlängen wäre es mehr. Sie besteht auf Katzenlängen.")
	s += z.call("GEBRÜLLTE WÖRTER", _zahl(laut), _spruch(VERGLEICH_LAUT, laut))
	s += z.call("Flecken beseitigt", _zahl(w.call("wisch")), "Nachgewachsen: genauso viele.")
	s += z.call("Repariert und geölt", _zahl(w.call("rep")), "Danke gesagt hat: die Rüstung im Ostflügel. Einmal. Quietschend.")
	s += z.call("Konfisziert", _zahl(w.call("conf")), "Zurückgegeben: keins. Selbst ausprobiert: kein Kommentar.")
	s += z.call("Schüler ermahnt", _zahl(w.call("erm")), "Gebessert: null. Statistisch gesehen eine Eins.")
	s += z.call("Verdiente Sickel", _zahl(w.call("sickel")), "Ausgegeben für Katzenfutter: ja.")
	s += z.call("Im Bett aufgewacht, ohne ins Bett gegangen zu sein", "%s-mal" % _zahl(w.call("ko")), "Madam Pomfrey führt eine eigene Schublade für ihn." if w.call("ko") >= 3.0 else "Madam Pomfrey hat ihm schon mal eine Tasse hingestellt.")
	var neben := PackedStringArray()                # Nebenberufe: nur, was er wirklich schon gemacht hat
	for e in [["fisch", "Fisch", "Fische"], ["besen", "Besen geprüft", "Besen geprüft"], ["platten", "Platte serviert", "Platten serviert"], ["zettel", "Zettel geprüft", "Zettel geprüft"], ["rohr", "Rohrbruch geflickt", "Rohrbrüche geflickt"], ["stern", "Sternbild benannt", "Sternbilder benannt"], ["paar", "Pärchen vom Turm geschickt", "Pärchen vom Turm geschickt"], ["fern", "Übeltäter durchs Fernrohr erwischt", "Übeltäter durchs Fernrohr erwischt"], ["schach", "Schachpartie gewonnen", "Schachpartien gewonnen"]]:
		var n := int(w.call(e[0]))
		if n > 0:
			neben.append("%d %s" % [n, e[1] if n == 1 else e[2]])
	if neben.size() > 0:
		s += z.call("Nebenberuflich", ", ".join(neben), "Steht alles nicht im Vertrag. Der Vertrag ist von 1973.")
	return s
