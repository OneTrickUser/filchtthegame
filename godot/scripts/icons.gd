# Symbole für Kram, Zutaten und Waren (assets/icons/<id>.png, gerendert mit tools/icons_bauen.gd)
class_name Icons

const ART := {        # Kram-Sorten ohne eigenes Bild
	"kelch": "ring",
}

static func pfad(id: String) -> String:
	var n := "res://assets/icons/%s.png" % ART.get(id, id)
	return n if ResourceLoader.exists(n) else "res://assets/icons/kiste.png"

static func bild(id: String) -> Texture2D:
	return load(pfad(id))

# fürs Notizbuch: Symbol mit Name beim Drüberfahren, Anzahl daneben
static func bb(id: String, name_: String, n := 1, px := 60) -> String:
	return "[hint=%s][img=%dx%d]%s[/img][/hint][font_size=20][b]×%d[/b][/font_size]" % [name_.replace("[", "(").replace("]", ")"), px, px, pfad(id), n]
