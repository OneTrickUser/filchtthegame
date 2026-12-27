# Schach: vollständige Regeln (Rochade, en passant, Umwandlung, Patt, Wiederholung) und ein Computergegner (Alpha-Beta mit Ruhesuche).
# Brett 0x88: Feld = Reihe * 16 + Linie, Reihe 0 = Weiß unten. Figuren: 1 Bauer 2 Springer 3 Läufer 4 Turm 5 Dame 6 König, Schwarz negativ.
class_name SchachRegeln
extends RefCounted

const WERT: Array[int] = [0, 100, 315, 330, 500, 940, 0]
const SPR: Array[int] = [14, 18, 31, 33, -14, -18, -31, -33]
const KON: Array[int] = [1, -1, 16, -16, 15, 17, -15, -17]
const DIA: Array[int] = [15, 17, -15, -17]
const GER: Array[int] = [1, -1, 16, -16]
const MATT := 100000

var b := PackedInt32Array()          # 128 Felder
var am_zug := 1                      # 1 Weiß, -1 Schwarz
var roch := 15                       # 1 Weiß kurz, 2 Weiß lang, 4 Schwarz kurz, 8 Schwarz lang
var ep := -1
var kw := 4
var ks := 116
var punkte := 0                      # Material + Stellung aus Sicht von Weiß
var halb := 0                        # Halbzüge ohne Bauernzug/Schlagen
var stapel: Array = []               # zum Zurücknehmen
var gesehen: Array = []              # Stellungsschlüssel der Partie (dreifache Wiederholung)
var pst: Array[PackedInt32Array] = []
var knoten := 0
var ende_ms := 0
var stopp := false

func _init() -> void:
	b.resize(128)
	_tafeln()
	aufstellen()

func _tafeln() -> void:              # kleine Vorlieben je Feld (Weiß; Schwarz gespiegelt)
	for f in 7:
		var p := PackedInt32Array()
		p.resize(128)
		for r in 8:
			for l in 8:
				var mitte := 3.5 - maxf(absf(l - 3.5), absf(r - 3.5))
				var v := 0.0
				match f:
					1: v = [0, 4, 6, 10, 18, 34, 60, 0][r] + (14.0 if l in [3, 4] and r == 3 else 0.0) + (-12.0 if l in [3, 4] and r == 1 else 0.0) + (-6.0 if l in [2, 5] and r == 2 else 0.0)
					2: v = mitte * 11.0 - 18.0 - (12.0 if r == 0 else 0.0)
					3: v = mitte * 5.0 - 5.0 - (12.0 if r == 0 else 0.0) + (6.0 if l in [1, 6] and r == 1 else 0.0)
					4: v = (14.0 if r == 6 else 0.0) + (5.0 if l in [3, 4] else 0.0)
					5: v = mitte * 2.0 - 2.0
					6: v = (22.0 if r == 0 and l in [6, 1, 2] else 0.0) - r * 14.0 - (8.0 if l in [3, 4, 5] else 0.0)
				p[r * 16 + l] = int(v)
		pst.append(p)

func aufstellen(fen := "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1") -> void:
	b.fill(0)
	punkte = 0
	stapel.clear()
	gesehen.clear()
	var t := fen.split(" ")
	var r := 7
	var l := 0
	for c in t[0]:
		if c == "/":
			r -= 1
			l = 0
		elif c.is_valid_int():
			l += int(c)
		else:
			var f := " PNBRQK".find(c.to_upper())
			_setz(r * 16 + l, f if c == c.to_upper() else -f)
			l += 1
	am_zug = 1 if t[1] == "w" else -1
	roch = (1 if t[2].contains("K") else 0) | (2 if t[2].contains("Q") else 0) | (4 if t[2].contains("k") else 0) | (8 if t[2].contains("q") else 0)
	ep = -1 if t[3] == "-" else feld(t[3])
	halb = 0
	gesehen.append(schluessel())

static func feld(s: String) -> int:
	return (int(s[1]) - 1) * 16 + "abcdefgh".find(s[0])

static func name_von(q: int) -> String:
	return "abcdefgh"[q & 7] + str((q >> 4) + 1)

func schluessel() -> int:
	return hash([b, am_zug, roch, ep])

func _wert(q: int, f: int) -> int:
	return WERT[f] + pst[f][q] if f > 0 else -(WERT[-f] + pst[-f][q ^ 112])

func _setz(q: int, f: int) -> void:
	b[q] = f
	if f != 0:
		punkte += _wert(q, f)
		if f == 6: kw = q
		elif f == -6: ks = q

func _nimm(q: int) -> void:
	if b[q] != 0:
		punkte -= _wert(q, b[q])
	b[q] = 0

func bedroht(q: int, von: int) -> bool:          # wird Feld q von Seite „von“ angegriffen?
	var p := q - 16 * von
	for d in [-1, 1]:
		var z: int = p + d
		if z & 136 == 0 and b[z] == von:
			return true
	for d in SPR:
		var z := q + d
		if z & 136 == 0 and b[z] == 2 * von:
			return true
	for d in KON:
		var z := q + d
		if z & 136 == 0 and b[z] == 6 * von:
			return true
	for d in DIA:
		var z := q + d
		while z & 136 == 0:
			var f := b[z]
			if f != 0:
				if f == 3 * von or f == 5 * von:
					return true
				break
			z += d
	for d in GER:
		var z := q + d
		while z & 136 == 0:
			var f := b[z]
			if f != 0:
				if f == 4 * von or f == 5 * von:
					return true
				break
			z += d
	return false

func im_schach(s: int) -> bool:
	return bedroht(kw if s == 1 else ks, -s)

# Zug = von | nach << 7 | Art << 14 (0 normal, 1 Doppelschritt, 2 en passant, 3 Rochade, 4..7 Umwandlung in Springer..Dame)
func zuege(nur_schlag := false, alle_umw := false) -> PackedInt32Array:
	var m := PackedInt32Array()
	var s := am_zug
	for r in 8:
		for q in range(r * 16, r * 16 + 8):
			var f := b[q] * s
			if f <= 0:
				continue
			if f == 1:
				var v := q + 16 * s
				var letzte := (v >> 4) == (7 if s == 1 else 0)
				if v & 136 == 0 and b[v] == 0 and (not nur_schlag or letzte):
					if letzte:
						m.append(q | v << 7 | 7 << 14)
						if alle_umw:
							for a in [4, 5, 6]: m.append(q | v << 7 | int(a) << 14)
					else:
						m.append(q | v << 7)
						if (q >> 4) == (1 if s == 1 else 6) and b[v + 16 * s] == 0:
							m.append(q | (v + 16 * s) << 7 | 1 << 14)
				for d in [-1, 1]:
					var z: int = v + d
					if z & 136 != 0:
						continue
					if b[z] * s < 0:
						if letzte:
							m.append(q | z << 7 | 7 << 14)
							if alle_umw:
								for a in [4, 5, 6]: m.append(q | z << 7 | int(a) << 14)
						else:
							m.append(q | z << 7)
					elif z == ep and b[z] == 0:
						m.append(q | z << 7 | 2 << 14)
			elif f == 2 or f == 6:
				for d in (SPR if f == 2 else KON):
					var z := q + d
					if z & 136 == 0 and b[z] * s <= 0 and (not nur_schlag or b[z] != 0):
						m.append(q | z << 7)
				if f == 6 and not nur_schlag:
					var kurz := roch & (1 if s == 1 else 4)
					var lang := roch & (2 if s == 1 else 8)
					if kurz and b[q + 1] == 0 and b[q + 2] == 0 and not bedroht(q, -s) and not bedroht(q + 1, -s):
						m.append(q | (q + 2) << 7 | 3 << 14)
					if lang and b[q - 1] == 0 and b[q - 2] == 0 and b[q - 3] == 0 and not bedroht(q, -s) and not bedroht(q - 1, -s):
						m.append(q | (q - 2) << 7 | 3 << 14)
			else:
				for d in (DIA if f == 3 else (GER if f == 4 else KON)):
					var z := q + d
					while z & 136 == 0:
						var x := b[z] * s
						if x > 0:
							break
						if x < 0 or not nur_schlag:
							m.append(q | z << 7)
						if x < 0:
							break
						z += d
	return m

# führt aus; false (und schon zurückgenommen), wenn der eigene König danach im Schach steht
func ziehe(z: int) -> bool:
	var von := z & 127
	var nach := (z >> 7) & 127
	var art := z >> 14
	var s := am_zug
	var f := b[von]
	var g := b[nach]
	stapel.append([z, f, g, roch, ep, punkte, halb, kw, ks])
	halb = 0 if g != 0 or absi(f) == 1 else halb + 1
	_nimm(von)
	_nimm(nach)
	ep = -1
	if art >= 4:
		_setz(nach, (art - 2) * s)
	else:
		_setz(nach, f)
		if art == 1:
			ep = von + 16 * s
		elif art == 2:
			_nimm(nach - 16 * s)
		elif art == 3:
			if nach > von:
				_nimm(von + 3)
				_setz(von + 1, 4 * s)
			else:
				_nimm(von - 4)
				_setz(von - 1, 4 * s)
	if roch:
		for q in [von, nach]:
			match q:
				4: roch &= ~3
				0: roch &= ~2
				7: roch &= ~1
				116: roch &= ~12
				112: roch &= ~8
				119: roch &= ~4
	am_zug = -s
	if bedroht(kw if s == 1 else ks, -s):
		zurueck()
		return false
	return true

func zurueck() -> void:
	var e: Array = stapel.pop_back()
	var z: int = e[0]
	var von := z & 127
	var nach := (z >> 7) & 127
	var art := z >> 14
	am_zug = -am_zug
	var s := am_zug
	b[von] = e[1]
	b[nach] = e[2]
	if art == 2:
		b[nach - 16 * s] = -s
	elif art == 3:
		if nach > von:
			b[von + 3] = 4 * s
			b[von + 1] = 0
		else:
			b[von - 4] = 4 * s
			b[von - 1] = 0
	roch = e[3]
	ep = e[4]
	punkte = e[5]
	halb = e[6]
	kw = e[7]
	ks = e[8]

func erlaubt(alle_umw := false) -> Array[int]:
	var a: Array[int] = []
	for z in zuege(false, alle_umw):
		if ziehe(z):
			zurueck()
			a.append(z)
	return a

func spiele(z: int) -> void:                     # echter Zug der Partie
	ziehe(z)
	stapel.clear()
	gesehen.append(schluessel())

# "" läuft, "matt" (wer am Zug ist, hat verloren), "patt", "remis"
func lage() -> String:
	if erlaubt().is_empty():
		return "matt" if im_schach(am_zug) else "patt"
	if halb >= 100 or gesehen.count(gesehen[-1]) >= 3:
		return "remis"
	var rest := 0
	for r in 8:
		for q in range(r * 16, r * 16 + 8):
			var f := absi(b[q])
			if f in [1, 4, 5]:
				return ""
			if f in [2, 3]:
				rest += 1
	return "remis" if rest <= 1 else ""

func perft(t: int) -> int:
	if t == 0:
		return 1
	var n := 0
	for z in zuege(false, true):
		if ziehe(z):
			n += perft(t - 1)
			zurueck()
	return n

# ---------------- Computergegner ----------------
func _ordnen(m: PackedInt32Array, zuerst: int) -> Array:
	var a: Array = []
	for z in m:
		var g := absi(b[(z >> 7) & 127])
		var w := 0
		if z == zuerst: w = 1 << 20
		elif g: w = 10000 + WERT[g] * 10 - WERT[absi(b[z & 127])]
		if z >> 14 == 7: w += 9000
		a.append(w << 20 | z)
	a.sort()
	a.reverse()
	return a

func _ruhe(alpha: int, beta: int, tief: int) -> int:
	knoten += 1
	var steht := punkte * am_zug
	if steht >= beta:
		return beta
	alpha = maxi(alpha, steht)
	if tief <= 0 or stopp:
		return alpha
	for w in _ordnen(zuege(true), -1):
		var z: int = w & 0xFFFFF
		if not ziehe(z):
			continue
		var v := -_ruhe(-beta, -alpha, tief - 1)
		zurueck()
		if v >= beta:
			return beta
		alpha = maxi(alpha, v)
	return alpha

func _suche(tiefe: int, alpha: int, beta: int, weit: int) -> int:
	if tiefe <= 0:
		return _ruhe(alpha, beta, 6)
	knoten += 1
	if knoten & 127 == 0 and Time.get_ticks_msec() > ende_ms:
		stopp = true
	if stopp:
		return alpha
	var geht := false
	for w in _ordnen(zuege(), -1):
		var z: int = w & 0xFFFFF
		if not ziehe(z):
			continue
		geht = true
		var v := -_suche(tiefe - 1, -beta, -alpha, weit + 1)
		zurueck()
		if v >= beta:
			return beta
		alpha = maxi(alpha, v)
	if not geht:
		return -MATT + weit if im_schach(am_zug) else 0
	return alpha

# Bester Zug. tiefe = höchste Suchtiefe, ms = Bedenkzeit, wackel = Zufall auf die Bewertung (schwächere Gegner)
func denke(tiefe: int, ms: int, wackel := 0, saat := 0) -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = saat if saat else int(Time.get_ticks_usec())
	var liste: Array = []
	for z in erlaubt():
		liste.append([0, z, rng.randi_range(-wackel, wackel) if wackel else rng.randi_range(0, 6)])
	if liste.is_empty():
		return -1
	knoten = 0
	stopp = false
	ende_ms = Time.get_ticks_msec() + ms
	var bester: int = liste[0][1]
	for t in range(1, tiefe + 1):
		var spitze := -MATT * 2
		var zug := -1
		for e in liste:
			ziehe(e[1])
			var v: int = -_suche(t - 1, -MATT * 2, -(spitze - e[2]) if spitze > -MATT * 2 else MATT * 2, 1)
			if halb < 90 and gesehen.has(schluessel()) and v > 60:
				v = 30                              # im Vorteil nicht im Kreis ziehen
			zurueck()
			if stopp and t > 1:
				break
			e[0] = v + e[2]
			if e[0] > spitze:
				spitze = e[0]
				zug = e[1]
		if zug >= 0 and (not stopp or t == 1):
			bester = zug
		if stopp or spitze > MATT - 100:
			break
		liste.sort_custom(func(x, y): return x[0] > y[0])
	return bester

func kopie() -> SchachRegeln:
	var k := SchachRegeln.new()
	k.b = b.duplicate()
	k.am_zug = am_zug
	k.roch = roch
	k.ep = ep
	k.kw = kw
	k.ks = ks
	k.punkte = punkte
	k.halb = halb
	k.gesehen = gesehen.duplicate()
	return k
