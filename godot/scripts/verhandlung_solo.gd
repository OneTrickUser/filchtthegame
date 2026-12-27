# Eigene exe „Die Verhandlung“: startet direkt vor dem Schulrat, alle fünf Zeugen sind da, am Ende gibt es immer den Freispruch.
class_name VerhandlungSolo
extends RefCounted

static func los(g) -> void:
	g.ui.title_menu.visible = false
	g.chapter = 4
	g.ansehen = 100.0
	g.has_map = true
	g.items = { "trank_schulrat": 1 }
	g.sickel = 0
	g.ui.show_hud(false)
	g.ui.fade_rect.color.a = 1.0
	g.state = "play"
	g.load_level("castle")
	g.camera.current = true
	g.audio.start()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	while true:
		var c := Chapter4.new(g)
		g.chapter_ref = c
		c.castle = g.castle
		c.w = { "zeugen": ["hagrid", "zwillinge", "snape", "neville", "peeves"], "hagrid": 2, "denkarium": 2, "spicker": 5, "petition": 12, "solo": true }
		await c._verhandlung()
		g.ui.show_hud(false)
		var a: int = await g.choose("Die Katze bleibt.", ["Noch einmal verhandeln", "Beenden"], "Zehn Punkte für das Hausmeisterhaus.", false)
		if a != 0:
			g.get_tree().quit()
			return
