# Inventar (Taste I): was Filch dabei hat, was im Büro liegt und was sich daraus gerade machen lässt.
class_name Inventar

const NAMEN := { "bohne": "Allerlei-Bohnen", "muntermacher": "Muntermacher (hilft von selbst, wenn die Puste weg ist)", "kuerbis": "Kürbis", "kuerbissaft": "Kürbissaft (hilft von selbst, wenn die Puste weg ist)",
	"fisch": "Fisch", "stolperdraht": "Stolperdraht", "vs_brief": "Belastender Brief (unterschrieben, dumm genug)", "tarnumhang": "Tarnumhang ([T] überwerfen)" }

static func name_von(id: String) -> String:
	for d: Dictionary in [NAMEN, Chapter3.ITEM_NAMES, Kleinkram.BREW_NAMES]:
		if d.has(id):
			return d[id]
	return Ruf.thing_name(id) if Ruf.THINGS.has(id) else id.capitalize()

static func _kopf(t: String) -> String:
	return "[font_size=22][b]%s[/b][/font_size]\n" % t

static func _zutat(n: String, da: int, soll: int) -> String:
	return "[color=%s]%s %d/%d[/color]" % ["#2a6a2a" if da >= soll else "#a03020", n, mini(da, soll), soll]

# alles, was Filch besitzt (Tasche + Büro): [id, Name, Anzahl]
static func alles(g) -> Array:
	var d := {}
	for id in g.items:
		d[id] = int(d.get(id, 0)) + int(g.items[id])
	for id in g.ruf.lager:
		d[id] = int(d.get(id, 0)) + int(g.ruf.lager[id])
	for a in g.arten:
		if Funde.ARTEN.has(a):
			d[a] = int(d.get(a, 0)) + int(g.arten[a])
	var out: Array = [["sickel", "Sickel", g.sickel]] if g.sickel > 0 else []
	for id in d:
		if d[id] > 0:
			out.append([id, Funde.ARTEN[id][0] if Funde.ARTEN.has(id) and g.arten.has(id) else name_von(id), d[id]])
	return out

static func _bilder(l: Array, leer: String) -> String:
	if l.is_empty():
		return "[i]%s[/i]\n" % leer
	return "  ".join(l) + "\n"

static func _spalten(zeilen: Array, leer: String) -> String:
	if zeilen.is_empty():
		return "[i]%s[/i]\n" % leer
	var s := "[table=2]"
	for z in zeilen:
		s += "[cell expand=1]%s   [/cell]" % z
	if zeilen.size() % 2 == 1:
		s += "[cell][/cell]"
	return s + "[/table]\n"

# [Name, Wirkung, Zutaten als Text, reicht es?, schon da?]
static func rezepte(g) -> Array:
	var out: Array = []
	for art in ["brauen", "basteln"]:
		for r in Annex.RECIPES[art]:
			var t: Array = []
			var ok := true
			for a in r[2]:
				t.append(_zutat(Funde.ARTEN[a][0], g.art_da(a), int(r[2][a])))
				ok = ok and g.art_da(a) >= int(r[2][a])
			out.append({ "ort": "Kessel" if art == "brauen" else "Werkbank", "name": r[1], "nutzen": r[3], "text": ", ".join(t), "ok": ok, "da": g.perks.has(r[0]) })
	var an = g.freeroam.annex if g.freeroam else (g.chapter_ref.get("annex") if is_instance_valid(g.chapter_ref) else null)
	if an and not an.special_brew.is_empty():
		var sp: Dictionary = an.special_brew
		var t: Array = []
		var ok := true
		for id in sp.needs:
			var da: int = g.ruf.has_count(id)
			t.append(_zutat(String(sp.get("names", {}).get(id, name_von(id))), da, int(sp.needs[id])))
			ok = ok and da >= int(sp.needs[id])
		out.push_front({ "ort": "Kessel", "name": "★ " + String(sp.name), "nutzen": "Für die Hauptsache.", "text": ", ".join(t), "ok": ok, "da": false })
	return out

static func seite(g) -> String:
	var s := "[b]Sickel:[/b] %d   ·   [b]Lampenöl:[/b] %d %%   ·   [b]Tempo:[/b] +%d %%\n[i]Maus auf ein Bild: Name.[/i]\n\n" % [g.sickel, int(round(g.ruf.oil)), roundi((g.tempo_bonus() - 1.0) * 100.0)]
	var dabei: Array = []
	for id in g.items:
		if int(g.items[id]) > 0:
			dabei.append(Icons.bb(id, name_von(id) + (" (verboten!)" if Ruf.THINGS.has(id) and Ruf.is_illegal(id) else ""), int(g.items[id])) + ("[color=#a02020]![/color]" if Ruf.THINGS.has(id) and Ruf.is_illegal(id) else ""))
	for a in g.arten_dabei:
		if int(g.arten_dabei[a]) > 0:
			dabei.append(Icons.bb(a, Funde.ARTEN[a][0], int(g.arten_dabei[a])))
	s += _kopf("In den Manteltaschen") + _bilder(dabei, "Fusseln. Und ein Faden.") + "\n"
	var regal: Array = []
	for a in g.arten:
		var n: int = int(g.arten[a]) - int(g.arten_dabei.get(a, 0))
		if n > 0 and Funde.ARTEN.has(a):
			regal.append(Icons.bb(a, Funde.ARTEN[a][0], n))
	for id in g.ruf.lager:
		if int(g.ruf.lager[id]) > 0:
			regal.append(Icons.bb(id, name_von(id), int(g.ruf.lager[id])))
	s += _kopf("Im Büro (Regal und Schublade)") + _bilder(regal, "Leer. Kein Zustand für ein Hausmeisterbüro.") + "\n"
	s += _kopf("Was sich daraus machen lässt")
	for r in rezepte(g):
		var stand := "[color=#2a6a2a][b]hergestellt[/b][/color]" if r.da else ("[color=#2a6a2a][b]Reicht! → %s im Büro[/b][/color]" % r.ort if r.ok else String(r.ort))
		s += "[b]%s[/b] – %s   (%s)\n" % [r.name, r.nutzen, stand]
		if not r.da:
			s += "      %s\n" % r.text
	return s + "\n[i]Zutaten zählen immer mit, egal ob sie in der Tasche oder im Büro liegen.[/i]"
