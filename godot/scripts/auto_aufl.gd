# Automatische 3D-Auflösung: fällt die Bildrate, wird die 3D-Auflösung in kleinen Schritten gesenkt (FSR2 rechnet sie wieder hoch,
# Texte und Anzeigen bleiben scharf). Läuft es wieder flüssig, geht sie zurück nach oben. Liegt das Ruckeln nicht an der
# Grafikkarte, hilft Senken nicht – dann wird es zurückgenommen und in Ruhe gelassen.
class_name AutoAufl
extends RefCounted

const UNTEN := 0.6
const SCHRITT := 0.1
const ZU_LANGSAM := 42.0
const FLUESSIG := 57.0

var faktor := 1.0
var decke := 1.0             # höher ging es zuletzt nicht flüssig
var _t := 0.0
var _n := 0
var _gut := 0.0
var _vorher := 0.0           # Bildrate vor dem letzten Senken
var _umsonst := 0
var aus := false             # hilft nichts: liegt am Prozessor

# je Bild aufrufen; true = Faktor hat sich geändert
func bild(dt: float) -> bool:
	if aus or dt > 0.5:       # Ladehänger zählen nicht
		return false
	_t += dt
	_n += 1
	if _t < 4.0:
		return false
	var fps := _n / _t
	_t = 0.0
	_n = 0
	if _vorher > 0.0:
		_umsonst = _umsonst + 1 if fps < _vorher * 1.04 else 0
		_vorher = 0.0
		if _umsonst >= 2:
			aus = true
			var war := faktor
			faktor = 1.0
			return war != faktor
	if fps < ZU_LANGSAM:
		_gut = 0.0
		if faktor <= UNTEN + 0.001:
			return false
		decke = maxf(UNTEN, faktor - SCHRITT)
		faktor = decke
		_vorher = fps
		return true
	_gut = _gut + 4.0 if fps >= FLUESSIG else 0.0
	if _gut >= 24.0 and faktor < decke - 0.001:
		_gut = 0.0
		faktor = minf(decke, faktor + SCHRITT)
		return true
	if _gut >= 120.0 and decke < 1.0:      # lange ruhig (anderer Ort): noch einmal höher versuchen
		_gut = 0.0
		decke = minf(1.0, decke + SCHRITT)
	return false

func neu() -> void:
	faktor = 1.0; decke = 1.0; _t = 0.0; _n = 0; _gut = 0.0; _vorher = 0.0; _umsonst = 0; aus = false
