# Wer ist in welchem Schuljahr noch (oder schon) in Hogwarts? Kapitel 1–4 = Jahr 1, 5 = Jahr 2 … 10 = Jahr 7.
class_name Zeit
extends RefCounted

# Lehrer auf Runde im Schloss (kontrolliert Filchs Taschen): der jeweilige Lehrer für Verteidigung gegen die dunklen Künste
static func runde(k: int) -> String:
	return { 5: "g_lockhart", 6: "g_lupin", 7: "g_moody", 8: "g_trelawney", 9: "g_slughorn", 10: "g_slughorn", 99: "g_slughorn" }.get(k, "g_quirrell")

# Platz des Verteidigungslehrers am Lehrertisch
static func tisch(k: int) -> String:
	return "g_umbridge" if k == 8 else runde(k)

static func leiter(k: int) -> String:
	return "g_mcgonagall" if k == 10 else "g_dumbledore"

static func ist(n: String, k: int) -> bool:        # Schüler, die inzwischen weg sind
	match n:
		"percy": return k <= 6
		"g_cedric", "g_krum", "g_fleur": return k <= 7
		"fred", "george": return k <= 8
	return true
