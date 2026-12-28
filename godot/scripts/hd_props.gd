# Requisiten-Bibliothek: Modelle aus assets/env/{moebel,zug,…}.glb mit Fotoscan-Materialien.
#   HdProps.make("Truhe", pos, yaw, {"size": Vector3, "mat": {"Leder": Material}})
class_name HdProps
extends RefCounted

const LIBS := ["krug", "biblio", "uhr", "spitzen", "niffler", "doppel", "falle", "gewaechs", "eulerei", "wiese", "kranken", "geschichten", "pokale", "truhe", "haus4", "nachfolger", "portal", "streik", "radio", "museum", "moebel", "zug", "haus", "halle", "innen", "land", "tiere", "kram", "tuer", "rest", "neu", "hund", "jahr2", "jahr3", "jahr4", "jahr5", "jahr6", "vorfall", "fest", "wunsch", "seebad", "angel", "tuev", "kueche", "jahr73", "rohre", "schach", "turm", "gasse", "wagen", "motorrad", "zelt", "silvester", "gericht", "chor", "express", "kisten", "buehne"]
# Materialname → [Art, Farbe, Werte] (Muster klebt am Objekt)
const MAT := {
	"Holz": ["wood_dark", Color(0.33, 0.2, 0.115), {"scale": 1.4}],
	"Holz_Dunkel": ["wood_dark", Color(0.2, 0.12, 0.075), {"scale": 1.2}],
	"Holz_Hell": ["wood", Color(0.46, 0.31, 0.19), {"scale": 1.2}],
	"Holz_Kiste": ["crate", Color(0.42, 0.31, 0.2), {"scale": 1.3}],
	"Holz_Fass": ["wood_dark", Color(0.3, 0.19, 0.11), {"scale": 1.6}],
	"Holz_Weiss": ["wood_dark", Color(0.72, 0.7, 0.62), {"scale": 1.4}],
	"Holz_Zug": ["wood_dark", Color(0.26, 0.13, 0.07), {"scale": 2.0, "rough_mul": 0.6}],
	"Holz_Balken": ["beam", Color(0.22, 0.145, 0.095), {}],
	"Eisen": ["iron", Color(0.15, 0.145, 0.15), {"rough_mul": 0.9, "scale": 2.0}],
	"Kohle": ["rock", Color(0.028, 0.028, 0.032), {"scale": 2.0, "rough_mul": 0.7}],
	"Stein": ["trim", Color(0.4, 0.38, 0.34), {"scale": 0.9}],
	"Ziegel_Hell": ["brick", Color(0.42, 0.24, 0.16), {}],
	"Ziegel_Dunkel": ["brick", Color(0.27, 0.15, 0.11), {}],
	"Ziegel": ["brick", Color(0.33, 0.19, 0.14), {}],
	"Stein_Bruch": ["stone", Color(0.4, 0.36, 0.3), {"scale": 0.5}],
	"Stein_Quader": ["block", Color(0.36, 0.34, 0.31), {"scale": 0.6}],
	"Putz": ["plaster", Color(0.62, 0.55, 0.42), {"grime": 0.5}],
	"Laden": ["wood_dark", Color(0.12, 0.2, 0.16), {"scale": 2.0}],
	"Laubwerk": ["leaves", Color(0.12, 0.2, 0.07), {"scale": 3.0}],
	"Bluete": ["leaves", Color(0.55, 0.12, 0.14), {"scale": 3.0}],
	"Fels": ["rock", Color(0.28, 0.28, 0.27), {"scale": 0.7}],
	"Rinde_Tot": ["bark", Color(0.36, 0.33, 0.29), {}],
	"Holz_Verwittert": ["beam", Color(0.27, 0.23, 0.19), {"scale": 1.6}],
	"Stein_Fern": ["stone", Color(0.27, 0.26, 0.27), {"scale": 0.14, "normal_strength": 1.6}],
	"Dach_Fern": ["roof", Color(0.13, 0.14, 0.19), {"scale": 0.14}],
	"Stoff_Rot": ["velvet", Color(0.34, 0.05, 0.06), {"scale": 1.6}],
	"Stoff_Sack": ["sack", Color(0.45, 0.36, 0.23), {}],
	"Stein_Wand": ["block", Color(0.33, 0.3, 0.26), {"scale": 0.85}],
	"Stein_Trim": ["trim", Color(0.42, 0.39, 0.34), {"scale": 0.8}],
	"Holz_Tisch": ["wood_dark", Color(0.27, 0.155, 0.085), {"scale": 1.3, "rough_mul": 0.62}],
	"Stein_Dunkel": ["block", Color(0.25, 0.23, 0.2), {"scale": 0.9}],
	"Stein_Saeule": ["stone", Color(0.36, 0.33, 0.28), {"scale": 0.8}],
	"Stein_Grau": ["rock", Color(0.3, 0.3, 0.29), {"scale": 5.0, "normal_strength": 0.5}],
	"Holz_Tuer": ["beam", Color(0.27, 0.17, 0.1), {"scale": 1.2}],
	"Stoff_Haus": ["velvet", Color(0.36, 0.045, 0.05), {"scale": 1.6}],
	"Stoff_Violett": ["velvet", Color(0.16, 0.05, 0.2), {"scale": 1.6}],
	"Schloss_Wand": ["block", Color(0.41, 0.365, 0.3), {"scale": 0.27, "normal_strength": 1.3}],
	"Schloss_Trim": ["trim", Color(0.52, 0.47, 0.385), {"scale": 0.5}],
	"Turmboden": ["flag", Color(0.36, 0.34, 0.31), {"scale": 0.5}],
	"Schloss_Dach": ["roof", Color(0.1, 0.165, 0.2), {"scale": 0.3, "normal_strength": 1.4}],
	"Fels_Gross": ["rock", Color(0.26, 0.25, 0.25), {"scale": 0.12, "normal_strength": 1.6}],
	"Rinde_Kiefer": ["bark_pine", Color(0.25, 0.19, 0.14), {}],
	"Laden_Rosa": ["wood_dark", Color(0.42, 0.13, 0.17), {"scale": 1.4, "rough_mul": 0.7}],
	"Laden_Gruen": ["wood_dark", Color(0.1, 0.24, 0.1), {"scale": 1.4, "rough_mul": 0.7}],
	"Laden_Braun": ["wood_dark", Color(0.24, 0.12, 0.06), {"scale": 1.4, "rough_mul": 0.7}],
	"Laden_Blau": ["wood_dark", Color(0.09, 0.16, 0.27), {"scale": 1.4, "rough_mul": 0.7}],
	"Laden_Violett": ["wood_dark", Color(0.17, 0.1, 0.27), {"scale": 1.4, "rough_mul": 0.7}],
	"Moos": ["grass", Color(0.12, 0.18, 0.06), {"scale": 2.0}],
	"Reet": ["thatch", Color(0.36, 0.28, 0.16), {"scale": 0.55, "normal_strength": 1.6}],
	"Schindel": ["roof_old", Color(0.2, 0.17, 0.15), {"scale": 0.6}],
	"Sackleinen": ["sack", Color(0.44, 0.35, 0.22), {"scale": 1.8}],
	"Stroh": ["thatch", Color(0.55, 0.42, 0.2), {"scale": 1.4}],
}
static var _mesh := {}
static var _mat := {}

static func _load() -> void:
	if not _mesh.is_empty():
		return
	for l in LIBS:
		var p := "res://assets/env/%s.glb" % l
		if not ResourceLoader.exists(p):
			continue
		var s: Node = load(p).instantiate()
		for mi in s.find_children("*", "MeshInstance3D", true, false):
			_mesh[String(mi.name)] = (mi as MeshInstance3D).mesh
		s.free()

static func _schotten() -> ImageTexture:              # rot-grünes Schottenkaro
	var n := 64
	var im := Image.create(n, n, true, Image.FORMAT_RGB8)
	var f := func(i: int) -> Color:
		return Color(0.02, 0.09, 0.05) if i < 14 else (Color(0.02, 0.03, 0.10) if i < 22 else (Color(0.80, 0.62, 0.12) if i in [42, 43] else (Color(0.75, 0.72, 0.66) if i == 31 else Color(0.42, 0.025, 0.03))))
	for y in n:
		for x in n:
			var a: Color = f.call(x)
			var b: Color = f.call(y)
			im.set_pixel(x, y, a if (x + y) % 4 < 2 else b)
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)

static func _niffler(nm: String) -> Material:                # Fell aus 14 Schalen, darunter dunkle Haut
	var erst: ShaderMaterial = null
	var letzt: ShaderMaterial = null
	for i in 15 if nm == "Niffler_Fell" else 1:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/wildtier.gdshader")
		m.set_shader_parameter("art", { "Niffler_Fell": 2, "Niffler_Haut": 3, "Niffler_Kralle": 3, "Niffler_Auge": 4 }[nm])
		m.set_shader_parameter("bein", Vector4(0.085, 0.080, -0.110, 0.0))
		m.set_shader_parameter("hals", Vector3(0.14, 0.075, 0.05))
		m.set_shader_parameter("fell", 0.021)
		m.set_shader_parameter("schale", i / 14.0)
		if letzt:
			letzt.next_pass = m
		else:
			erst = m
		letzt = m
	return erst

static func material(nm: String) -> Material:
	if _mat.has(nm):
		return _mat[nm]
	var m: Material
	if MAT.has(nm):
		var o: Dictionary = (MAT[nm][2] as Dictionary).duplicate()
		o["local_space"] = true
		m = HdMat.surf(MAT[nm][0], MAT[nm][1], o)
	else:
		match nm:
			"Lack_Mint": m = _s(Color(0.30, 0.52, 0.44), 0.25); m.clearcoat_enabled = true; m.clearcoat = 0.9; m.clearcoat_roughness = 0.08
			"Lack_Kirsche": m = _p(Color(0.42, 0.03, 0.035), "painted_plaster_wall", 0.8, 0.35, 0.10); m.clearcoat_enabled = true; m.clearcoat = 0.8; m.clearcoat_roughness = 0.12
			"Lack_Grau": m = _s(Color(0.34, 0.35, 0.36), 0.4)
			"Lack_Blau": m = _s(Color(0.06, 0.17, 0.38), 0.32); m.clearcoat_enabled = true; m.clearcoat = 0.6
			"Schlauch": m = _p(Color(0.10, 0.085, 0.07), "poly_wool_herringbone", 9.0, 0.75, 0.9)
			"Chrom_Matt": m = _s(Color(0.60, 0.61, 0.62), 0.36); m.metallic = 1.0; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Tuch_Rot", "Tuch_Blau", "Tuch_Gelb": m = _p({ "Tuch_Rot": Color(0.55, 0.05, 0.05), "Tuch_Blau": Color(0.08, 0.16, 0.40), "Tuch_Gelb": Color(0.75, 0.55, 0.10) }[nm], "poly_wool_herringbone", 9.0, 0.95, 0.6); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Stoff_Blau": m = _p(Color(0.05, 0.08, 0.20), "velour_velvet", 2.0, 0.95, 0.5)
			"Linol_Rot": m = _s(Color(0.30, 0.05, 0.045), 0.45)
			"Neonroehre": m = _e(Color(0.95, 0.98, 1.0), Color(0.86, 0.95, 1.0), 3.0)
			"Anzeige": m = _e(Color(0.02, 0.05, 0.02), Color(0.2, 0.9, 0.35), 0.5)
			"Fluse", "Fluse_Hell": m = _p(Color(0.27, 0.255, 0.25) if nm == "Fluse" else Color(0.44, 0.42, 0.41), "wool_boucle", 9.0, 1.0, 1.0); m.rim_enabled = true; m.rim = 0.5; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Bluete_Gelb", "Bluete_Hellblau": m = _s(Color(0.86, 0.68, 0.16) if nm == "Bluete_Gelb" else Color(0.36, 0.58, 0.80), 0.85); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Karton": m = _p(Color(0.52, 0.42, 0.28), "poly_wool_herringbone", 5.0, 0.95, 0.25)
			"Spiegel": m = _s(Color(0.70, 0.71, 0.70), 0.10); m.metallic = 1.0
			"Kordel": m = _s(Color(0.40, 0.31, 0.17), 0.95)
			"Goldborte": m = _p(Color(0.55, 0.38, 0.12), "poly_wool_herringbone", 22.0, 0.5, 0.6); m.metallic = 0.5
			"Milchglas": m = _e(Color(0.70, 0.74, 0.70), Color(0.9, 0.85, 0.7), 0.12); m.roughness = 0.45
			"Lampe_Warm": m = _e(Color(0.95, 0.82, 0.58), Color(1.0, 0.68, 0.32), 2.0); m.roughness = 0.3; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Bohne_Rot": m = _s(Color(0.62, 0.05, 0.05), 0.25)
			"Bohne_Gruen": m = _s(Color(0.16, 0.42, 0.10), 0.25)
			"Bohne_Blau": m = _s(Color(0.10, 0.18, 0.52), 0.25)
			"Bohne_Gelb": m = _s(Color(0.80, 0.58, 0.10), 0.25)
			"Dach_Zug": m = _p(Color(0.10, 0.10, 0.105), "rusty_metal_02", 0.9, 0.62, 0.5); m.metallic = 0.35
			"Stoff_Schaffner": m = _p(Color(0.045, 0.05, 0.09), "poly_wool_herringbone", 14.0, 0.95, 0.6)
			"Leder_Schwarz": m = _p(Color(0.035, 0.033, 0.032), "brown_leather", 1.4, 0.7, 0.8); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Lack_Hellblau": m = _p(Color(0.2, 0.46, 0.62), "painted_plaster_wall", 0.8, 0.32, 0.08); m.clearcoat_enabled = true; m.clearcoat = 0.9; m.clearcoat_roughness = 0.1
			"Lack_Weiss": m = _p(Color(0.72, 0.74, 0.72), "painted_plaster_wall", 0.8, 0.35, 0.08); m.clearcoat_enabled = true; m.clearcoat = 0.8; m.clearcoat_roughness = 0.12
			"Chrom": m = _s(Color(0.75, 0.76, 0.78), 0.14); m.metallic = 1.0
			"Autolampe": m = _e(Color(0.9, 0.88, 0.8), Color(1.0, 0.9, 0.65), 1.6); m.roughness = 0.1
			"Glas_Wagen": m = _s(Color(0.55, 0.62, 0.62, 0.10), 0.08); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.metallic_specular = 0.4; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Laub_Braun": m = _s(Color(0.23, 0.12, 0.05), 0.85); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Karton_Rosa": m = _p(Color(0.80, 0.36, 0.50), "poly_wool_herringbone", 5.0, 0.8, 0.3)
			"Seide_Rosa": m = _s(Color(0.88, 0.62, 0.70), 0.35); m.rim_enabled = true; m.rim = 0.4; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Lack_Creme": m = _s(Color(0.78, 0.68, 0.60), 0.3); m.clearcoat_enabled = true; m.clearcoat = 0.4
			"Spitze_Weiss": m = _p(Color(0.86, 0.83, 0.78), "poly_wool_herringbone", 14.0, 1.0, 0.8); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Halm_Trocken": m = _s(Color(0.42, 0.34, 0.16), 0.95)
			"Bluete_Alt": m = _s(Color(0.55, 0.22, 0.28), 0.95)
			"Bluete_Alt_2": m = _s(Color(0.62, 0.42, 0.40), 0.95)
			"Gips": m = _s(Color(0.80, 0.78, 0.73), 0.95)
			"Tafeltuch": m = _p(Color(0.74, 0.72, 0.67), "poly_wool_herringbone", 6.0, 1.0, 0.4); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Haustein": m = _p(Color(0.40, 0.375, 0.325), "rock_face_03", 0.55, 0.85, 0.55)
			"Uhrblatt": m = _e(Color(0.62, 0.55, 0.40), Color(1.0, 0.74, 0.40), 0.28); m.roughness = 0.6
			"Samt_Rot": m = _p(Color(0.30, 0.018, 0.024), "velour_velvet", 1.6, 0.9, 0.6); m.rim_enabled = true; m.rim = 0.5; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Fell_Loewe": m = _p(Color(0.34, 0.205, 0.085), "wool_boucle", 7.0, 0.95, 1.0); m.rim_enabled = true; m.rim = 0.35
			"Fell_Loewe_Hell": m = _p(Color(0.60, 0.46, 0.28), "wool_boucle", 7.0, 0.85, 0.6)
			"Maehne_Loewe", "Maehne_Loewe_2": m = _p(Color(0.21, 0.095, 0.03) if nm == "Maehne_Loewe" else Color(0.34, 0.17, 0.055), "wool_boucle", 12.0, 0.6, 0.4); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.rim_enabled = true; m.rim = 0.4
			"Nase_Schwarz": m = _s(Color(0.03, 0.022, 0.02), 0.3)
			"Messing_Dunkel": m = _p(Color(0.36, 0.23, 0.09), "rusty_metal_02", 3.0, 0.5, 0.35); m.metallic = 1.0
			"Kaefer_Panzer": m = _p(Color(0.36, 0.10, 0.035), "rusty_metal_02", 5.0, 0.22, 0.15); m.metallic = 0.85; m.clearcoat_enabled = true; m.clearcoat = 0.8; m.rim_enabled = true; m.rim = 0.4
			"Kaefer_Fluegel": m = _s(Color(0.95, 0.78, 0.42, 0.34), 0.12); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.emission_enabled = true; m.emission = Color(0.6, 0.4, 0.12); m.emission_energy_multiplier = 0.25
			"Auge_Rot": m = _e(Color(0.5, 0.02, 0.01), Color(1.0, 0.12, 0.04), 2.2)
			"Eisen_Zeiger": m = _p(Color(0.05, 0.05, 0.06), "rusty_metal_02", 3.0, 0.45, 0.3); m.metallic = 0.7
			"Wein_Rot": m = _e(Color(0.20, 0.008, 0.02), Color(0.35, 0.01, 0.03), 0.25); m.roughness = 0.25; m.metallic_specular = 0.25
			"Teig_Braun": m = _p(Color(0.46, 0.23, 0.08), "painted_plaster_wall", 5.0, 0.6, 0.3); m.rim_enabled = true; m.rim = 0.25
			"Zuckerguss": m = _s(Color(0.82, 0.45, 0.56), 0.18); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.clearcoat_enabled = true
			"Blei_Fluessig": m = _s(Color(0.55, 0.56, 0.58), 0.18); m.metallic = 1.0
			"Zeltstoff": m = _zelt(Color(0.52, 0.45, 0.30))
			"Zeltstoff_2": m = _zelt(Color(0.62, 0.58, 0.48))
			"Fahnenstoff": m = _zelt(Color(0.1, 0.4, 0.15), 0.5)
			"Klee": m = _s(Color(0.10, 0.34, 0.08), 0.6); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.backlight_enabled = true; m.backlight = Color(0.12, 0.30, 0.05)
			"Schwarz": m = _s(Color(0.012, 0.012, 0.014), 0.7)
			"Pfauenblau": m = _s(Color(0.02, 0.10, 0.42), 0.32); m.metallic = 0.5; m.rim_enabled = true; m.rim = 0.5
			"Pfauenbraun": m = _p(Color(0.32, 0.26, 0.17), "hessian_230", 6.0, 0.9)
			"Pfauengruen": m = _s(Color(0.05, 0.26, 0.12), 0.4); m.metallic = 0.45; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Horn": m = _s(Color(0.36, 0.30, 0.22), 0.5)
			"Teerpappe": m = _p(Color(0.07, 0.07, 0.072), "painted_plaster_wall", 1.5, 1.0, 1.2)
			"Leder_Rot": m = _p(Color(0.34, 0.05, 0.04), "brown_leather", 3.0, 0.6)
			"Stadiongold": m = _p(Color(0.62, 0.44, 0.16), "rusty_metal_02", 0.05, 0.5, 0.3); m.metallic = 0.7; m.emission_enabled = true; m.emission = Color(0.75, 0.48, 0.14); m.emission_energy_multiplier = 0.06
			"Wasser_Eimer": m = _s(Color(0.06, 0.10, 0.11), 0.05); m.metallic_specular = 0.7
			"Backstein": m = _p(Color(0.55, 0.30, 0.22), "brick_4", 1.2, 1.0, 1.0)
			"Fussmatte": m = _p(Color(0.26, 0.18, 0.10), "hessian_230", 4.0, 1.0, 1.6)
			"Teppich_Rot": m = _p(Color(0.34, 0.03, 0.035), "velour_velvet", 2.0, 0.95)
			"Laub_Rost": m = _s(Color(0.42, 0.17, 0.04), 0.8); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Glas_Auto": m = _s(Color(0.05, 0.07, 0.08, 0.5), 0.04); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.metallic_specular = 0.8
			"Rinde_Weide": m = _p(Color(0.23, 0.185, 0.14), "bark_brown_02", 0.7, 1.0, 1.6)
			"Alraunenhaut": m = _p(Color(0.36, 0.25, 0.15), "brown_leather", 7.0, 0.9, 1.2); m.rim_enabled = true; m.rim = 0.25
			"Marmor": m = _p(Color(0.62, 0.6, 0.56), "painted_plaster_wall", 3.0, 0.42, 0.5)
			"Perueckenhaar": m = _p(Color(0.5, 0.47, 0.41), "velour_velvet", 6.0, 0.95, 0.6)
			"Silber_Alt": m = _p(Color(0.42, 0.4, 0.36), "rusty_metal_02", 5.0, 0.42, 0.4); m.metallic = 0.9
			"Edelstein_Blau": m = _s(Color(0.03, 0.09, 0.5), 0.05); m.emission_enabled = true; m.emission = Color(0.02, 0.08, 0.5); m.emission_energy_multiplier = 0.35; m.clearcoat_enabled = true
			"Edelstein_Gelb": m = _s(Color(0.62, 0.36, 0.03), 0.05); m.emission_enabled = true; m.emission = Color(0.5, 0.26, 0.01); m.emission_energy_multiplier = 0.35; m.clearcoat_enabled = true
			"Edelstein_Gruen": m = _s(Color(0.02, 0.36, 0.09), 0.05); m.emission_enabled = true; m.emission = Color(0.01, 0.30, 0.06); m.emission_energy_multiplier = 0.35; m.clearcoat_enabled = true
			"Glasur_Blau": m = _s(Color(0.07, 0.14, 0.42), 0.15)
			"Holz_Schwarz": m = _p(Color(0.055, 0.045, 0.04), "dark_wood", 1.4, 0.42, 0.8) if DirAccess.dir_exists_absolute("res://assets/tex/dark_wood") else _s(Color(0.03, 0.025, 0.022), 0.38)
			"Pergament": m = _p(Color(0.72, 0.6, 0.4), "painted_plaster_wall", 7.0, 0.85, 0.3)
			"Pergament_Dunkel": m = _s(Color(0.4, 0.3, 0.17), 0.9)
			"Siegelwachs": m = _s(Color(0.42, 0.02, 0.02), 0.3); m.clearcoat_enabled = true
			"Tannennadel": m = _s(Color(0.10, 0.25, 0.085), 0.6); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.backlight_enabled = true; m.backlight = Color(0.10, 0.2, 0.06)
			"Tannenholz", "Tannenkern": m = _s(Color(0.05, 0.095, 0.035), 0.9); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Kugel_Rot": m = _s(Color(0.55, 0.02, 0.03), 0.14); m.metallic = 0.55; m.clearcoat_enabled = true
			"Kugel_Gold": m = _s(Color(0.9, 0.6, 0.18), 0.16); m.metallic = 0.85
			"Schleifenband": m = _p(Color(0.5, 0.03, 0.05), "velour_velvet", 2.0, 0.5, 0.3); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Haut_Wichtel": m = _p(Color(0.09, 0.2, 0.46), "brown_leather", 7.0, 0.5, 1.3); m.rim_enabled = true; m.rim = 0.7; m.emission_enabled = true; m.emission = Color(0.04, 0.16, 0.55); m.emission_energy_multiplier = 0.55
			"Fluegel_Wichtel": m = _s(Color(0.55, 0.78, 1.0, 0.34), 0.12); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.metallic_specular = 0.9; m.emission_enabled = true; m.emission = Color(0.12, 0.25, 0.5); m.emission_energy_multiplier = 0.4
			"Blatt_Alraune": m = _s(Color(0.12, 0.27, 0.06), 0.55); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.backlight_enabled = true; m.backlight = Color(0.2, 0.32, 0.06)
			"Plueschrosa": m = _s(Color(0.88, 0.34, 0.5), 0.95); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.rim_enabled = true; m.rim = 0.6
			"Erde": m = _p(Color(0.13, 0.085, 0.055), "forest_ground_04", 2.0, 1.0)
			"Schuppen": m = _p(Color(0.075, 0.155, 0.055), "brown_leather", 2.6, 0.5, 1.4); m.clearcoat_enabled = true; m.clearcoat = 0.5; m.clearcoat_roughness = 0.3; m.rim_enabled = true; m.rim = 0.25
			"Schuppen_Bauch": m = _p(Color(0.36, 0.36, 0.2), "brown_leather", 2.6, 0.55, 1.0); m.clearcoat_enabled = true; m.clearcoat = 0.3
			"Auge_Basilisk": m = _e(Color(0.95, 0.75, 0.05), Color(1.0, 0.82, 0.1), 3.5); m.roughness = 0.03
			"Spiegelglas": m = _s(Color(0.85, 0.88, 0.9), 0.02); m.metallic = 1.0
			"Pfuetzenwasser": m = _s(Color(0.03, 0.045, 0.05, 0.62), 0.02); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.metallic_specular = 0.9
			"Leder_Rosa": m = _p(Color(0.5, 0.12, 0.3), "brown_leather", 3.0, 0.6)
			"Stoff_Socke": m = _p(Color(0.42, 0.4, 0.34), "wool_boucle", 9.0, 0.95)
			"Leder_Braun": m = _p(Color(0.2, 0.105, 0.055), "brown_leather", 3.0, 0.7)
			"Kuerbisfleisch": m = _p(Color(0.85, 0.47, 0.1), "painted_plaster_wall", 3.0, 0.7, 0.6)
			"Leder": m = _p(Color(0.3, 0.155, 0.08), "brown_leather", 2.2, 0.75)
			"Leder_Dunkel": m = _p(Color(0.11, 0.06, 0.035), "brown_leather", 3.0, 0.7)
			"Stoff_Koffer": m = _p(Color(0.2, 0.23, 0.17), "poly_wool_herringbone", 3.0, 1.0)
			"Lack_Rot": m = _p(Color(0.3, 0.02, 0.026), "painted_plaster_wall", 0.8, 0.42, 0.18); m.clearcoat_enabled = true; m.clearcoat = 0.7; m.clearcoat_roughness = 0.18
			"Lack_Schwarz": m = _p(Color(0.018, 0.018, 0.02), "rusty_metal_02", 1.0, 0.62, 0.35)
			"Lack_Dach": m = _p(Color(0.07, 0.068, 0.07), "painted_plaster_wall", 0.8, 0.85, 0.5)
			"Gusseisen": m = _p(Color(0.03, 0.095, 0.062), "rusty_metal_02", 1.4, 0.6, 0.5); m.clearcoat_enabled = true; m.clearcoat = 0.35; m.clearcoat_roughness = 0.35
			"Gold", "Messing": m = _p(Color(0.72, 0.5, 0.2), "rusty_metal_02", 2.5, 0.42, 0.18); m.metallic = 1.0
			"Stahl": m = _p(Color(0.4, 0.4, 0.42), "rusty_metal_02", 2.0, 0.5, 0.25); m.metallic = 0.9
			"Bronze": m = _p(Color(0.3, 0.19, 0.09), "rusty_metal_02", 2.0, 0.6, 0.35); m.metallic = 0.75
			"Kupfer": m = _p(Color(0.75, 0.36, 0.2), "rusty_metal_02", 2.0, 0.38, 0.2); m.metallic = 1.0
			"Silber": m = _p(Color(0.72, 0.72, 0.74), "rusty_metal_02", 2.5, 0.35, 0.15); m.metallic = 1.0
			"Holz_Lack": m = _p(Color(0.045, 0.028, 0.022), "medieval_wood", 1.2, 0.5, 0.4); m.clearcoat_enabled = true; m.clearcoat = 0.5
			"Glas_Kutsche": m = _s(Color(0.03, 0.03, 0.04), 0.05); m.emission_enabled = true; m.emission = Color(0.9, 0.5, 0.2); m.emission_energy_multiplier = 0.12
			"Glas_Fern": m = _e(Color(0.5, 0.35, 0.15), Color(1.0, 0.66, 0.3), 2.6)
			"Niffler_Fell", "Niffler_Haut", "Niffler_Auge", "Niffler_Kralle": m = _niffler(nm)
			"Email_Rot": m = _s(Color(0.40, 0.02, 0.03), 0.15)
			"Smaragd": m = _s(Color(0.0, 0.16, 0.06), 0.04); m.metallic_specular = 0.9; m.emission_enabled = true; m.emission = Color(0.0, 0.05, 0.02)
			"Emaille": m = _s(Color(0.86, 0.84, 0.77), 0.28)
			"Kupfer_Rohr": m = _p(Color(0.78, 0.42, 0.26), "rusty_metal_02", 3.0, 0.34, 0.16); m.metallic = 1.0
			"Kupfer_Dunkel": m = _p(Color(0.40, 0.22, 0.14), "rusty_metal_02", 3.0, 0.5, 0.3); m.metallic = 0.9
			"Rost": m = _p(Color(0.30, 0.17, 0.11), "rusty_metal_02", 5.0, 0.95, 1.0); m.metallic = 0.0
			"Rot_Lack": m = _s(Color(0.52, 0.035, 0.025), 0.22); m.clearcoat_enabled = true
			"Emaille_Weiss": m = _s(Color(0.88, 0.87, 0.82), 0.16)
			"Gummi_Rot": m = _s(Color(0.36, 0.06, 0.04), 0.7)
			"Gummi_Gelb": m = _s(Color(0.95, 0.66, 0.05), 0.32); m.clearcoat_enabled = true; m.clearcoat = 0.4; m.clearcoat_roughness = 0.25
			"Gummi_Orange": m = _s(Color(0.88, 0.27, 0.03), 0.35)
			"Gummi": m = _s(Color(0.03, 0.03, 0.03), 0.85)
			"Papier": m = _s(Color(0.78, 0.7, 0.54), 0.95); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Wachs": m = _s(Color(0.86, 0.79, 0.62), 0.5); m.subsurf_scatter_enabled = true; m.subsurf_scatter_strength = 0.4
			"Lampe": m = _e(Color(1.0, 0.86, 0.62), Color(1.0, 0.72, 0.4), 3.2)
			"Glas_Tag": m = _e(Color(0.5, 0.56, 0.6), Color(0.8, 0.9, 1.0), 0.9)
			"Glut": m = _e(Color(0.5, 0.1, 0.02), Color(1.0, 0.3, 0.06), 3.0)
			"Gold_Geschirr": m = _p(Color(0.92, 0.66, 0.28), "rusty_metal_02", 3.0, 0.5, 0.06); m.metallic = 0.85; m.emission_enabled = true; m.emission = Color(0.5, 0.28, 0.08); m.emission_energy_multiplier = 0.06
			"Glas_Klar":
				m = _s(Color(0.7, 0.8, 0.85, 0.07), 0.05); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.metallic_specular = 0.5; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Glas_Bernstein": m = _e(Color(0.4, 0.2, 0.03), Color(1.0, 0.55, 0.1), 0.6); m.roughness = 0.1
			"Glas_Nacht": m = _e(Color(0.015, 0.02, 0.05), Color(0.12, 0.2, 0.5), 0.22)
			"Edelstein": m = _s(Color(0.7, 0.02, 0.05), 0.3); m.metallic_specular = 0.5; m.emission_enabled = true; m.emission = Color(0.5, 0.01, 0.03); m.emission_energy_multiplier = 0.35
			"Seil": m = _p(Color(0.42, 0.33, 0.2), "hessian_230", 6.0)
			"Tuerholz": m = material("Holz_Tuer")
			"Tuerstein": m = material("Stein_Dunkel")
			"Knochen": m = _p(Color(0.6, 0.54, 0.4), "painted_plaster_wall", 5.0, 0.6, 0.6)
			"Schleim": m = _s(Color(0.09, 0.15, 0.045), 0.12); m.emission_enabled = true; m.emission = Color(0.08, 0.24, 0.03); m.emission_energy_multiplier = 0.05; m.clearcoat_enabled = true
			"Tropfen": m = _s(Color(0.16, 0.36, 0.55), 0.05); m.clearcoat_enabled = true; m.emission_enabled = true; m.emission = Color(0.05, 0.14, 0.25); m.emission_energy_multiplier = 0.5
			"Wappen_r": m = _p(Color(0.42, 0.03, 0.035), "painted_plaster_wall", 4.0, 0.4, 0.3)
			"Wappen_s": m = _p(Color(0.04, 0.24, 0.1), "painted_plaster_wall", 4.0, 0.4, 0.3)
			"Wappen_h": m = _p(Color(0.66, 0.45, 0.06), "painted_plaster_wall", 4.0, 0.4, 0.3)
			"Wappen_w": m = _p(Color(0.05, 0.11, 0.36), "painted_plaster_wall", 4.0, 0.4, 0.3)
			"Ware_Rot": m = _s(Color(0.62, 0.06, 0.06), 0.4)
			"Ware_Gruen": m = _s(Color(0.12, 0.42, 0.14), 0.4)
			"Ware_Gelb": m = _s(Color(0.85, 0.6, 0.12), 0.4)
			"Ware_Violett": m = _s(Color(0.36, 0.12, 0.5), 0.4)
			"Ware_Rosa": m = _s(Color(0.85, 0.38, 0.48), 0.4)
			"Ware_Orange": m = _s(Color(0.85, 0.32, 0.06), 0.4)
			"Ware_Blau": m = _s(Color(0.1, 0.22, 0.5), 0.4)
			"Flasche_Gruen": m = _s(Color(0.04, 0.16, 0.07), 0.08); m.clearcoat_enabled = true
			"Packpapier": m = _p(Color(0.42, 0.3, 0.18), "painted_plaster_wall", 3.0, 0.95, 0.3)
			"Blech": m = _p(Color(0.42, 0.43, 0.44), "rusty_metal_02", 2.2, 0.6, 0.5); m.metallic = 0.85
			"Kuerbisglut": m = _e(Color(0.5, 0.2, 0.02), Color(1.0, 0.5, 0.1), 2.6)
			"Stinkbombe": m = _p(Color(0.16, 0.34, 0.07), "painted_plaster_wall", 5.0, 0.55, 0.6); m.emission_enabled = true; m.emission = Color(0.06, 0.18, 0.02); m.emission_energy_multiplier = 0.5
			"Pilzhut": m = _e(Color(0.3, 0.24, 0.62), Color(0.42, 0.34, 1.0), 1.1); m.roughness = 0.35
			"Pilzstiel": m = _e(Color(0.72, 0.68, 0.62), Color(0.45, 0.4, 0.8), 0.18); m.roughness = 0.7
			"Bonbonpapier": m = _p(Color(0.75, 0.55, 0.15), "rusty_metal_02", 4.0, 0.35, 0.2); m.metallic = 0.7; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Drachenblut": m = _e(Color(0.35, 0.01, 0.015), Color(0.7, 0.02, 0.02), 0.5); m.roughness = 0.06; m.clearcoat_enabled = true
			"Socke": m = _p(Color(0.35, 0.11, 0.42), "wool_boucle", 9.0, 1.0, 1.0)
			"Zahn": m = _p(Color(0.72, 0.65, 0.46), "painted_plaster_wall", 5.0, 0.45, 0.4)
			"Zahn_Wurzel": m = _p(Color(0.42, 0.24, 0.16), "painted_plaster_wall", 5.0, 0.6, 0.6)
			"Glasinhalt": m = _s(Color(0.3, 0.4, 0.2), 0.3)
			"Wimpelstoff": m = _p(Color(0.45, 0.04, 0.05), "poly_wool_herringbone", 5.0, 1.0); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Klecks": m = _s(Color(0.5, 0.25, 0.1), 0.16); m.clearcoat_enabled = true
			"Sandstaub": m = _p(Color(0.42, 0.4, 0.36), "painted_plaster_wall", 3.0, 1.0, 1.2)
			"Fell_Hund": m = _p(Color(0.2, 0.14, 0.1), "wool_boucle", 5.0, 0.9, 0.9); m.rim_enabled = true; m.rim = 0.35
			"Fell_Hund_Z": m = _p(Color(0.33, 0.225, 0.15), "wool_boucle", 9.0, 0.7, 0.5); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.rim_enabled = true; m.rim = 0.5
			"Nase_Hund": m = _p(Color(0.02, 0.018, 0.018), "brown_leather", 9.0, 0.35, 1.2); m.clearcoat_enabled = true; m.clearcoat = 0.7; m.clearcoat_roughness = 0.2
			"Fell_Schwarz", "Fell_Wolf": m = _p(Color(0.022, 0.021, 0.024) if nm == "Fell_Schwarz" else Color(0.17, 0.155, 0.145), "wool_boucle", 7.0, 0.85, 0.8); m.rim_enabled = true; m.rim = 0.4
			"Fell_Schwarz_Z", "Fell_Wolf_Z": m = _p(Color(0.035, 0.033, 0.038) if nm == "Fell_Schwarz_Z" else Color(0.27, 0.25, 0.235), "wool_boucle", 12.0, 0.6, 0.4); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.rim_enabled = true; m.rim = 0.6
			"Drache_Haut": m = _p(Color(0.075, 0.062, 0.05), "brown_leather", 1.6, 0.62, 1.6); m.rim_enabled = true; m.rim = 0.25
			"Drache_Schuppen": m = _p(Color(0.115, 0.095, 0.07), "brown_leather", 3.0, 0.42, 1.2); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.metallic_specular = 0.6; m.rim_enabled = true; m.rim = 0.3
			"Drache_Horn": m = _p(Color(0.42, 0.25, 0.10), "painted_plaster_wall", 4.0, 0.4, 0.6)
			"Drache_Flughaut": m = _p(Color(0.13, 0.075, 0.05), "brown_leather", 1.0, 0.7, 1.4); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.backlight_enabled = true; m.backlight = Color(0.30, 0.09, 0.03)
			"Auge_Gelb": m = _e(Color(0.8, 0.55, 0.05), Color(1.0, 0.65, 0.08), 0.7); m.roughness = 0.12
			"Kelch_Holz": m = _p(Color(0.23, 0.15, 0.09), "bark_brown_02", 1.6, 0.8, 1.3)
			"Glut_Blau": m = _e(Color(0.2, 0.45, 0.9), Color(0.25, 0.55, 1.0), 3.0)
			"Kanone_Eisen": m = _p(Color(0.055, 0.056, 0.06), "rusty_metal_02", 1.8, 0.55, 0.7); m.metallic = 0.75
			"Gold_Glanz": m = _p(Color(0.86, 0.62, 0.24), "rusty_metal_02", 2.0, 0.26, 0.08); m.metallic = 1.0
			"Kristall_Blau": m = _e(Color(0.16, 0.42, 0.75, 0.8), Color(0.2, 0.55, 1.0), 0.8); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = 0.05; m.metallic_specular = 0.9
			"Fensterlicht", "Schiff_Licht": m = _e(Color(0.5, 0.35, 0.15), Color(1.0, 0.66, 0.3) if nm == "Fensterlicht" else Color(0.35, 0.8, 0.7), 1.7)
			"Velour_Blau": m = _p(Color(0.08, 0.12, 0.32), "velour_velvet", 1.5, 0.9, 0.6)
			"Schiff_Holz": m = _p(Color(0.085, 0.066, 0.052), "weathered_planks", 0.6, 0.8, 1.4)
			"Schiff_Segel": m = _p(Color(0.24, 0.215, 0.18), "hessian_230", 1.2, 0.95, 0.8); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Bowle": m = _s(Color(0.45, 0.03, 0.05), 0.04)
			"Obst_Rot": m = _s(Color(0.5, 0.04, 0.03), 0.3)
			"Obst_Gelb": m = _s(Color(0.75, 0.5, 0.08), 0.35)
			"Bart_Weiss": m = _s(Color(0.72, 0.71, 0.68), 0.7); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Messing_Innen": m = _p(Color(0.72, 0.5, 0.2), "rusty_metal_02", 2.5, 0.4, 0.15); m.metallic = 1.0; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Eimer_Wasser_Flaeche": m = _s(Color(0.05, 0.065, 0.06), 0.03); m.metallic_specular = 0.8
			"Pergament_Amt": m = _p(Color(0.78, 0.70, 0.55), "painted_plaster_wall", 2.0, 0.85, 0.2)
			"Siegel_Rosa": m = _s(Color(0.72, 0.16, 0.36), 0.35); m.clearcoat_enabled = true
			"Bohle": m = _p(Color(0.21, 0.155, 0.105), "bark_brown_02", 1.4, 0.88, 1.2)
			"Fahne_Rosa": m = _p(Color(0.75, 0.30, 0.45), "hessian_230", 2.0, 0.95, 0.6); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Seerosenblatt": m = _p(Color(0.07, 0.17, 0.05), "painted_plaster_wall", 3.0, 0.35, 0.4); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Bluete_Weiss", "Bluete_Rosa": m = _s(Color(0.85, 0.82, 0.78) if nm == "Bluete_Weiss" else Color(0.85, 0.45, 0.6), 0.6); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Schilf": m = _s(Color(0.16, 0.20, 0.07), 0.75); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Kolben": m = _p(Color(0.17, 0.085, 0.04), "wool_boucle", 9.0, 0.95, 0.6)
			"Moos": m = _p(Color(0.10, 0.14, 0.035), "wool_boucle", 5.0, 1.0, 1.2)
			"Porzellan_Rosa": m = _s(Color(0.86, 0.60, 0.68), 0.15); m.clearcoat_enabled = true
			"Katzenbild": m = _s(Color(1, 1, 1), 0.3); m.albedo_texture = load("res://assets/bilder/portraet_norris.jpg") if ResourceLoader.exists("res://assets/bilder/portraet_norris.jpg") else null
			"Raketenpapier": m = _p(Color(0.55, 0.05, 0.10), "painted_plaster_wall", 4.0, 0.6, 0.3)
			"Schachtel_Lila": m = _s(Color(0.32, 0.08, 0.42), 0.4)
			"Plueschrosa": m = _p(Color(0.72, 0.24, 0.40), "velour_velvet", 2.0, 0.95, 0.7); m.rim_enabled = true; m.rim = 0.4
			"Sternkarte": m = _s(Color(1, 1, 1), 0.75); m.albedo_texture = load("res://assets/bilder/sternkarte.jpg"); m.uv1_scale = Vector3(1.0 / 1.36, -1.0 / 0.93, 1); m.uv1_offset = Vector3(0.5, 1.0, 0)
			"Fernrohr_Lack": m = _p(Color(0.035, 0.075, 0.065), "painted_plaster_wall", 3.0, 0.28, 0.15); m.clearcoat_enabled = true; m.clearcoat = 0.7
			"Schach": m = _p(Color(0.66, 0.61, 0.51), "marble_01", 0.9, 0.34, 0.25)
			"Schach_Schwarz": m = _p(Color(0.115, 0.105, 0.115), "marble_01", 0.9, 0.24, 0.25)
			"Schach_Gold": m = _p(Color(0.80, 0.58, 0.24), "rusty_metal_02", 2.5, 0.32, 0.12); m.metallic = 1.0
			"Schach_Bruch": m = _p(Color(0.80, 0.76, 0.68), "painted_plaster_wall", 3.0, 0.95, 0.9)
			"Schach_Bruch_S": m = _p(Color(0.25, 0.23, 0.25), "painted_plaster_wall", 3.0, 0.95, 0.9)
			"Schach_Eisen": m = _p(Color(0.42, 0.42, 0.44), "rusty_metal_02", 3.0, 0.42, 0.3); m.metallic = 0.85
			"Magnet_Rot": m = _s(Color(0.62, 0.04, 0.03), 0.38)
			"Schach_Dunkel": m = _s(Color(0.05, 0.045, 0.045), 0.6)
			"Grabmarmor": m = _p(Color(0.93, 0.92, 0.89), "marble_01", 0.7, 0.28, 0.3)
			"Maske_Silber": m = _s(Color(0.62, 0.63, 0.66), 0.34); m.metallic = 0.9
			"Maske_Schwarz": m = _s(Color(0.01, 0.01, 0.012), 0.9)
			"Kapuze": m = _p(Color(0.022, 0.022, 0.026), "poly_wool_herringbone", 3.0, 0.95, 0.8); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Rainer_Glas": m = _e(Color(0.9, 0.25, 0.1), Color(1.0, 0.25, 0.08), 1.6)
			"Dementor_Stoff": m = _p(Color(0.018, 0.019, 0.023), "hessian_230", 3.0, 0.95, 1.2); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.rim_enabled = true; m.rim = 0.45
			"Dementor_Haut": m = _p(Color(0.24, 0.26, 0.24), "painted_plaster_wall", 9.0, 0.35, 1.2); m.clearcoat_enabled = true; m.clearcoat = 0.5
			"Leere": m = StandardMaterial3D.new(); m.albedo_color = Color.BLACK; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Auge_Hell": m = _e(Color(0.75, 0.72, 0.6), Color(0.9, 0.85, 0.65), 0.35)
			"Schokolade": m = _s(Color(0.09, 0.04, 0.02), 0.35)
			"Papier_Lila": m = _s(Color(0.22, 0.07, 0.3), 0.6)
			"Wurst": m = _p(Color(0.42, 0.13, 0.08), "painted_plaster_wall", 8.0, 0.3, 0.4); m.clearcoat_enabled = true; m.clearcoat = 0.6
			"Holz_Alt": m = _p(Color(0.5, 0.43, 0.34), "weathered_planks", 1.2)
			"Rachen": m = _s(Color(0.05, 0.012, 0.012), 0.4)
			"Zunge": m = _p(Color(0.5, 0.14, 0.13), "painted_plaster_wall", 7.0, 0.3, 0.6); m.clearcoat_enabled = true; m.clearcoat = 0.6
			"Auge_Bernstein": m = _e(Color(0.7, 0.33, 0.04), Color(1.0, 0.45, 0.05), 0.35); m.roughness = 0.05; m.clearcoat_enabled = true
			"Drachenei": m = _p(Color(0.018, 0.017, 0.022), "brown_leather", 3.0, 0.22, 1.0); m.clearcoat_enabled = true; m.clearcoat = 0.7; m.rim_enabled = true; m.rim = 0.4
			"Gold_Alt": m = _p(Color(0.75, 0.5, 0.18), "painted_plaster_wall", 6.0, 0.35, 0.3); m.metallic = 0.92
			"Holz_Harfe": m = _p(Color(0.24, 0.1, 0.045), "painted_plaster_wall", 6.0, 0.25, 0.1); m.clearcoat_enabled = true; m.clearcoat = 0.7; m.clearcoat_roughness = 0.12
			"Saite": m = _e(Color(0.95, 0.85, 0.6), Color(1.0, 0.8, 0.45), 0.7); m.metallic = 0.6; m.roughness = 0.25
			"Sabber": m = _s(Color(0.34, 0.38, 0.33, 0.34), 0.03); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.clearcoat_enabled = true; m.metallic_specular = 0.8
			"Kroete_Haut": m = _p(Color(0.47, 0.41, 0.2), "brown_leather", 14.0, 0.6, 0.8); m.clearcoat_enabled = true; m.clearcoat = 0.2
			"Fell_Einhorn": m = _p(Color(0.82, 0.84, 0.9), "wool_boucle", 7.0, 0.55, 0.25); m.rim_enabled = true; m.rim = 0.7; m.emission_enabled = true; m.emission = Color(0.55, 0.65, 0.95); m.emission_energy_multiplier = 0.10
			"Maehne_Silber": m = _s(Color(0.88, 0.91, 1.0), 0.32); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.emission_enabled = true; m.emission = Color(0.6, 0.72, 1.0); m.emission_energy_multiplier = 0.45
			"Maehne_Schwarz": m = _s(Color(0.02, 0.02, 0.024), 0.45); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Horn_Perlmutt": m = _e(Color(0.95, 0.9, 0.78), Color(1.0, 0.9, 0.65), 0.9); m.roughness = 0.2; m.clearcoat_enabled = true
			"Haut_Thestral": m = _p(Color(0.035, 0.034, 0.038), "brown_leather", 2.0, 0.55, 1.2); m.rim_enabled = true; m.rim = 0.35
			"Flughaut": m = _p(Color(0.04, 0.036, 0.042), "brown_leather", 1.4, 0.6, 1.0); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.backlight_enabled = true; m.backlight = Color(0.12, 0.05, 0.05)
			"Auge_Schwarz": m = _s(Color(0.01, 0.01, 0.012), 0.03); m.clearcoat_enabled = true
			"Auge_Milch": m = _e(Color(0.85, 0.9, 1.0), Color(0.75, 0.88, 1.0), 2.2)
			"Auge_Spinne": m = _e(Color(0.05, 0.0, 0.0), Color(0.75, 0.04, 0.02), 0.9); m.roughness = 0.03; m.clearcoat_enabled = true
			"Chitin": m = _p(Color(0.055, 0.042, 0.034), "rock_face_03", 3.0, 0.42, 0.8); m.rim_enabled = true; m.rim = 0.3
			"Spinnenleib": m = _p(Color(0.075, 0.055, 0.042), "wool_boucle", 2.4, 0.8, 1.2)
			"Borste": m = _s(Color(0.12, 0.085, 0.06), 0.7); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Spinnfaden": m = _s(Color(0.85, 0.87, 0.92, 0.55), 0.35); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Putz_Rauch": m = _p(Color(0.56, 0.50, 0.42), "plastered_stone_wall", 0.45, 0.95, 1.2)
			"Zinn": m = _p(Color(0.46, 0.46, 0.45), "rusty_metal_02", 2.4, 0.45, 0.2); m.metallic = 0.9
			"Klinge": m = _s(Color(0.7, 0.71, 0.73), 0.22); m.metallic = 1.0
			"Keramik_Blau": m = _s(Color(0.10, 0.19, 0.34), 0.16); m.clearcoat_enabled = true; m.clearcoat = 0.6; m.clearcoat_roughness = 0.08
			"Keramik_Braun": m = _s(Color(0.25, 0.11, 0.045), 0.2); m.clearcoat_enabled = true; m.clearcoat = 0.6; m.clearcoat_roughness = 0.1
			"Keramik_Weiss": m = _s(Color(0.80, 0.77, 0.70), 0.18); m.clearcoat_enabled = true; m.clearcoat = 0.5; m.clearcoat_roughness = 0.08
			"Stein_Hell_K": m = _p(Color(0.52, 0.49, 0.43), "rock_face_03", 0.6, 0.85, 0.5)
			"Fliesen_K": m = _s(Color(0.70, 0.70, 0.64), 0.14); m.clearcoat_enabled = true; m.clearcoat = 0.4
			"Fliesen_Blau": m = _s(Color(0.12, 0.22, 0.42), 0.12); m.clearcoat_enabled = true; m.clearcoat = 0.4
			"Moertel_K": m = _s(Color(0.34, 0.31, 0.27), 0.95)
			"Rinde": m = _p(Color(0.24, 0.17, 0.11), "bark_brown_02", 2.0, 1.0, 1.4)
			"Zwiebel": m = _p(Color(0.52, 0.25, 0.07), "painted_plaster_wall", 5.0, 0.38, 0.3)
			"Mehl": m = _s(Color(0.86, 0.83, 0.76), 1.0)
			"Teig": m = _p(Color(0.78, 0.66, 0.46), "painted_plaster_wall", 5.0, 0.75, 0.25); m.rim_enabled = true; m.rim = 0.2
			"Ei": m = _s(Color(0.72, 0.52, 0.36), 0.55)
			"Eintopf": m = _p(Color(0.33, 0.13, 0.035), "painted_plaster_wall", 8.0, 0.16, 0.8)
			"Sirup": m = _s(Color(0.50, 0.17, 0.02), 0.07); m.clearcoat_enabled = true
			"Kuerbissaft": m = _s(Color(0.78, 0.33, 0.03), 0.06); m.clearcoat_enabled = true
			"Schaum": m = _s(Color(0.88, 0.90, 0.92), 0.35); m.rim_enabled = true; m.rim = 0.6
			"Leinen_K": m = _p(Color(0.62, 0.58, 0.49), "wool_boucle", 6.0, 0.95, 0.5)
			"Glas_Bernstein_Flasche": m = _s(Color(0.32, 0.15, 0.03), 0.10)
			"Glas_Gruen_Flasche": m = _s(Color(0.05, 0.17, 0.07), 0.10)
			"Glas_Blau_Flasche": m = _s(Color(0.04, 0.09, 0.22), 0.10)
			"Seife_Kern": m = _s(Color(0.74, 0.66, 0.44), 0.55)
			"Putzlappen": m = _p(Color(0.42, 0.44, 0.48), "wool_boucle", 5.0, 0.98)
			"Leinen": m = _p(Color(0.66, 0.61, 0.50), "wool_boucle", 5.0, 0.98)
			"Schl_Rost": m = _p(Color(0.34, 0.15, 0.07), "rusty_metal_02", 14.0, 0.95, 1.2)
			"Schl_Gruen": m = _p(Color(0.24, 0.42, 0.28), "rusty_metal_02", 12.0, 0.6, 0.8); m.metallic = 0.45
			"Schl_Ranke": m = _s(Color(0.16, 0.36, 0.07), 0.6)
			"Schl_Birne": m = _s(Color(0.62, 0.60, 0.13), 0.35)
			"Schl_Silber": m = _p(Color(0.62, 0.68, 0.80), "rusty_metal_02", 8.0, 0.3, 0.1); m.metallic = 0.9
			"Schl_Stern": m = _e(Color(0.9, 0.85, 0.55), Color(1.0, 0.85, 0.45), 1.3)
			"Schl_Nass": m = _p(Color(0.20, 0.32, 0.38), "rusty_metal_02", 8.0, 0.16, 0.25); m.metallic = 0.6
			"Schl_Tropfen": m = _s(Color(0.30, 0.62, 0.78, 0.62), 0.03); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			"Schl_Schwarz": m = _p(Color(0.045, 0.035, 0.05), "rusty_metal_02", 9.0, 0.5, 0.5); m.metallic = 0.5
			"Schl_Auge": m = _e(Color(0.75, 0.45, 0.05), Color(0.9, 0.45, 0.02), 0.6)
			"Schl_Rubin": m = _s(Color(0.48, 0.02, 0.03), 0.18)
			"Schl_Flasche": m = _s(Color(0.16, 0.30, 0.12), 0.08)
			"Schl_Wolle": m = _p(Color(0.42, 0.10, 0.30), "wool_boucle", 9.0, 1.0, 1.4)
			"Schl_Lappen": m = _p(Color(0.55, 0.54, 0.46), "poly_wool_herringbone", 9.0, 1.0, 0.8)
			"Schl_Apfel": m = _s(Color(0.52, 0.09, 0.04), 0.25)
			"Schl_Drops": m = _s(Color(0.95, 0.80, 0.12), 0.2)
			"Tonne_Rost": m = _p(Color(0.20, 0.095, 0.05), "rusty_metal_02", 2.0, 0.85)
			"Kohle_Streik": m = _e(Color(0.05, 0.03, 0.02), Color(1.0, 0.25, 0.04), 0.7)
			"Ziegel_Streik": m = _p(Color(0.36, 0.14, 0.09), "painted_plaster_wall", 5.0, 0.95)
			"Suppe_Streik": m = _s(Color(0.50, 0.26, 0.06), 0.18)
			"Kartoffel_Streik": m = _s(Color(0.72, 0.58, 0.28), 0.6)
			"Laken_Streik": m = _p(Color(0.70, 0.66, 0.57), "poly_wool_herringbone", 6.0, 1.0, 0.4); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Kehricht": m = _p(Color(0.17, 0.13, 0.09), "wool_boucle", 7.0, 1.0)
			"Laub_Streik": m = _s(Color(0.30, 0.15, 0.05), 0.9)
			"Apfel_Streik": m = _s(Color(0.58, 0.42, 0.18), 0.6)
			"Zaubertrank": m = _s(Color(0.10, 0.13, 0.16), 0.15); m.metallic_specular = 0.6
			"Asche": m = HdMat.paint(Color(0.86, 0.85, 0.83), "painted_plaster_wall", 5.0, 1.0, 1.4); m.uv1_world_triplanar = false; m.vertex_color_use_as_albedo = true; m.metallic_specular = 0.1
			"Turbanstoff": m = HdMat.paint(Color(0.95, 0.95, 0.95), "wool_boucle", 8.0, 0.9, 0.7); m.uv1_world_triplanar = false; m.vertex_color_use_as_albedo = true; m.rim_enabled = true; m.rim = 0.35; m.rim_tint = 0.6; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Dose_Rot": m = _p(Color(0.42, 0.045, 0.035), "painted_plaster_wall", 5.0, 0.32, 0.25); m.metallic = 0.35
			"Korken": m = _s(Color(0.42, 0.27, 0.14), 0.95)
			"Stoff_Kariert": m = _p(Color(0.45, 0.07, 0.06), "poly_wool_herringbone", 9.0, 0.95, 0.6)
			"Glas_Rot": m = _s(Color(0.40, 0.02, 0.025), 0.05); m.clearcoat_enabled = true; m.metallic_specular = 0.8
			"Glas_Gelb": m = _s(Color(0.70, 0.40, 0.04), 0.05); m.clearcoat_enabled = true; m.metallic_specular = 0.8
			"Glas_Gruen": m = _s(Color(0.16, 0.24, 0.05), 0.05); m.clearcoat_enabled = true; m.metallic_specular = 0.8
			"Glas_Braun": m = _s(Color(0.17, 0.07, 0.02), 0.05); m.clearcoat_enabled = true; m.metallic_specular = 0.8
			"Kaeserinde": m = _p(Color(0.62, 0.38, 0.10), "painted_plaster_wall", 4.0, 0.55, 0.6)
			"Kaese": m = _s(Color(0.80, 0.56, 0.17), 0.45)
			"Kohl": m = _p(Color(0.24, 0.38, 0.12), "brown_leather", 5.0, 0.5, 0.8)
			"Wurst_Pelle": m = _p(Color(0.30, 0.075, 0.04), "brown_leather", 6.0, 0.32, 0.7); m.clearcoat_enabled = true; m.clearcoat = 0.3
			"Tuch_Haus": m = _p(Color(0.36, 0.03, 0.04), "poly_wool_herringbone", 3.0, 0.95, 0.6); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Tuch_Kante": m = _p(Color(0.72, 0.5, 0.16), "poly_wool_herringbone", 6.0, 0.6, 0.5)
			"Tweed": m = _p(Color(0.22, 0.18, 0.135), "poly_wool_herringbone", 3.6, 1.0, 1.8)
			"Tweed_Naht": m = _s(Color(0.12, 0.095, 0.07), 0.95)
			"Pappe": m = _p(Color(0.42, 0.29, 0.17), "wool_boucle", 2.0, 0.95, 0.35)
			"Wolle_Karo": m = _p(Color(0.24, 0.30, 0.22), "poly_wool_herringbone", 5.0, 1.0, 1.4)
			"Eulenmist": m = HdMat.paint(Color(0.80, 0.77, 0.70), "forrest_ground_01", 3.0, 1.0, 2.2); m.uv1_world_triplanar = false; m.vertex_color_use_as_albedo = true; m.metallic_specular = 0.08; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Federn": m = StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.roughness = 0.92; m.metallic_specular = 0.25; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Blattwerk": m = StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = 0.52; m.metallic_specular = 0.45; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.backlight_enabled = true; m.backlight = Color(0.22, 0.30, 0.08)
			"Leuchtblatt": m = StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.roughness = 0.5; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.emission_enabled = true; m.emission = Color(0.20, 0.55, 0.95); m.emission_energy_multiplier = 0.55
			"Schlinge": m = StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.roughness = 0.45; m.normal_enabled = true; m.normal_texture = HdMat.tex("bark_brown_02", "nor_gl"); m.uv1_scale = Vector3(2, 5, 1)
			"Glas_Schmutzig": m = ShaderMaterial.new(); m.shader = load("res://shaders/glas_schmutzig.gdshader")
			"Eulenauge": m = StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.roughness = 0.04; m.metallic_specular = 0.7
			"Klecks_Frisch": m = _s(Color(0.90, 0.88, 0.80), 0.12); m.metallic_specular = 0.6
			"Keks": m = _p(Color(0.42, 0.26, 0.12), "hessian_230", 6.0, 1.0, 0.8)
			"Siegellack": m = _s(Color(0.50, 0.03, 0.03), 0.25)
			"Wolle_Lila": m = _p(Color(0.28, 0.10, 0.34), "wool_boucle", 7.0, 1.0, 1.4)
			"Wolle_Gelb": m = _p(Color(0.78, 0.54, 0.12), "wool_boucle", 7.0, 1.0, 1.4)
			"Reisig": m = _p(Color(0.30, 0.20, 0.10), "hessian_230", 5.0, 0.9)
			"Schiefer": m = _p(Color(0.055, 0.065, 0.06), "rock_face_03", 0.9, 0.85, 0.25)
			"Kreide": m = _s(Color(0.88, 0.87, 0.82), 0.95)
			"Messing_Alt": m = _p(Color(0.40, 0.28, 0.12), "rusty_metal_02", 3.0, 0.5, 0.3); m.metallic = 0.85
			"Ring_Holz": m = _p(Color(0.42, 0.24, 0.11), "poly_wool_herringbone", 6.0, 0.6, 0.2)
			"Ring_Licht": m = _e(Color(1.0, 0.72, 0.30), Color(1.0, 0.62, 0.20), 5.0)
			"Rute_Holz": m = biegsam(3.2, Color(0.30, 0.16, 0.06), 0.28)
			"Rute_Kork": m = biegsam(3.2, Color(0.50, 0.34, 0.19), 0.85)
			"Rute_Garn": m = biegsam(3.2, Color(0.30, 0.045, 0.03), 0.5)
			"Rute_Metall": m = biegsam(3.2, Color(0.50, 0.42, 0.24), 0.3)
			"Krake_Haut": m = biegsam(7.0, Color(0.36, 0.10, 0.085), 0.3, true)
			"Krake_Napf": m = biegsam(7.0, Color(0.56, 0.36, 0.29), 0.3)
			"Fisch_Silber": m = fischhaut(Color(0.10, 0.15, 0.12), Color(0.52, 0.55, 0.50), Color(0.78, 0.74, 0.62), 0.0)
			"Fisch_Hecht": m = fischhaut(Color(0.05, 0.075, 0.03), Color(0.17, 0.21, 0.08), Color(0.66, 0.62, 0.44), 0.9)
			"Fisch_Aal": m = fischhaut(Color(0.025, 0.03, 0.02), Color(0.07, 0.075, 0.045), Color(0.42, 0.38, 0.24), 0.0); m.set_shader_parameter("schuppen", Vector2(90, 160))
			"Flosse_Rot": m = _p(Color(0.50, 0.12, 0.05), "hessian_230", 3.0, 0.4, 0.8); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.backlight_enabled = true; m.backlight = Color(0.4, 0.1, 0.05)
			"Flosse_Hecht": m = _p(Color(0.26, 0.19, 0.07), "hessian_230", 3.0, 0.4, 0.8); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.backlight_enabled = true; m.backlight = Color(0.25, 0.16, 0.05)
			"Fisch_Auge": m = _s(Color(0.72, 0.56, 0.20), 0.05); m.metallic = 0.5; m.clearcoat_enabled = true
			"Fisch_Kieme": m = _s(Color(0.10, 0.09, 0.07), 0.5)
			"Wurm": m = _s(Color(0.45, 0.16, 0.13), 0.22); m.clearcoat_enabled = true
			"Ware_Weiss": m = _s(Color(0.82, 0.80, 0.74), 0.3)
			"Blech_Alt": m = _p(Color(0.36, 0.33, 0.30), "painted_plaster_wall", 4.0, 0.45, 0.6); m.metallic = 0.8
			"Leder_Alt": m = _p(Color(0.115, 0.07, 0.042), "brown_leather", 5.0, 0.42, 1.3); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.clearcoat_enabled = true; m.clearcoat = 0.4
			"Alge": m = _s(Color(0.05, 0.13, 0.03), 0.18); m.clearcoat_enabled = true
			"Zahn_Gelb": m = _p(Color(0.66, 0.56, 0.32), "painted_plaster_wall", 5.0, 0.45, 0.4)
			"Erinner_Glas": m = _s(Color(0.85, 0.9, 0.95, 0.22), 0.02); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.metallic_specular = 0.9; m.clearcoat_enabled = true
			"Erinner_Rauch": m = _s(Color(0.42, 0.02, 0.02), 0.9)
			"Grindeloh": m = _p(Color(0.24, 0.34, 0.17), "rock_face_03", 5.0, 0.36, 1.1); m.clearcoat_enabled = true; m.clearcoat = 0.45; m.rim_enabled = true; m.rim = 0.3
			"Loch_Wasser": m = _s(Color(0.006, 0.014, 0.02), 0.03); m.metallic_specular = 0.8
			"Eis_Rand": m = _p(Color(0.72, 0.82, 0.90), "painted_plaster_wall", 2.0, 0.35, 0.8); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Eis_Block": m = _p(Color(0.55, 0.72, 0.84), "painted_plaster_wall", 3.0, 0.12, 0.5); m.metallic_specular = 0.8; m.rim_enabled = true; m.rim = 0.4
			"Handtuch": m = streifen(Color(0.72, 0.68, 0.6), Color(0.55, 0.1, 0.09), 5.0, 0.4, 0.05)
			"Liegentuch": m = streifen(Color(0.7, 0.66, 0.55), Color(0.08, 0.2, 0.34), 5.0, 0.55)
			"Schirm_A": m = _p(Color(0.55, 0.085, 0.06), "poly_wool_herringbone", 4.0, 0.95, 0.4); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.backlight_enabled = true; m.backlight = Color(0.3, 0.04, 0.03)
			"Schirm_B": m = _p(Color(0.74, 0.7, 0.6), "poly_wool_herringbone", 4.0, 0.95, 0.4); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.backlight_enabled = true; m.backlight = Color(0.35, 0.32, 0.26)
			"Badehaus", "Eiswagen": m = HdMat.surf("wood_dark", Color(0.16, 0.36, 0.42), {"scale": 1.4, "local_space": true, "rough_mul": 0.75})
			"Badehaus_Dach": m = HdMat.surf("wood_dark", Color(0.42, 0.4, 0.36), {"scale": 1.0, "local_space": true})
			"Hauswand": m = _p(Color(0.62, 0.56, 0.44), "plastered_stone_wall", 0.45, 0.95, 0.5)
			"Eisen_Weiss": m = _p(Color(0.68, 0.68, 0.64), "painted_plaster_wall", 2.2, 0.5, 0.35)
			"Muschelbewuchs": m = _p(Color(0.09, 0.1, 0.075), "rock_face_03", 3.0, 0.8, 1.4)
			"Pavillondach": m = _p(Color(0.17, 0.36, 0.31), "rusty_metal_02", 0.9, 0.7, 0.35)
			"Turm_Rot": m = _p(Color(0.45, 0.06, 0.05), "plastered_stone_wall", 0.35, 0.8, 0.5)
			"Turm_Weiss": m = _p(Color(0.72, 0.7, 0.66), "plastered_stone_wall", 0.35, 0.85, 0.5)
			"Leuchtglas": m = _e(Color(0.9, 0.85, 0.7), Color(1.0, 0.85, 0.55), 2.2); m.roughness = 0.1
			"Moewe_Weiss": m = _p(Color(0.8, 0.8, 0.78), "wool_boucle", 7.0, 0.9, 0.35)
			"Moewe_Grau": m = _p(Color(0.4, 0.42, 0.45), "wool_boucle", 7.0, 0.9, 0.3)
			"Moewe_Schwarz": m = _s(Color(0.03, 0.03, 0.035), 0.8)
			"Moewe_Iris": m = _s(Color(0.8, 0.68, 0.25), 0.15)
			"Moewe_Bein": m = _s(Color(0.72, 0.42, 0.36), 0.55); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Schnabel_Gelb": m = _s(Color(0.82, 0.55, 0.08), 0.4)
			"Schnabel_Fleck": m = _s(Color(0.6, 0.06, 0.03), 0.4)
			"Sand_Nass":
				var sm := ShaderMaterial.new()
				sm.shader = load("res://shaders/sand.gdshader")
				sm.set_shader_parameter("saum", 0.0)
				sm.set_shader_parameter("nass", Color(0.62, 0.48, 0.32))
				m = sm
			"Sand_Loch": m = _p(Color(0.105, 0.075, 0.045), "rock_face_03", 2.0, 0.85, 0.7)
			"Waffel": m = _p(Color(0.6, 0.36, 0.14), "hessian_230", 14.0, 0.85, 1.4)
			"Eis_Vanille": m = _p(Color(0.85, 0.76, 0.5), "plastered_stone_wall", 9.0, 0.45, 0.6)
			"Eis_Erdbeer": m = _p(Color(0.8, 0.36, 0.38), "plastered_stone_wall", 9.0, 0.45, 0.6)
			"Muschel": m = _s(Color(0.74, 0.55, 0.45), 0.35); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Zeitungspapier": m = _p(Color(0.62, 0.59, 0.52), "painted_plaster_wall", 5.0, 0.95, 0.4)
			"Pommes": m = _s(Color(0.78, 0.5, 0.13), 0.55)
			"Backfisch": m = _p(Color(0.62, 0.33, 0.08), "rock_face_03", 9.0, 0.6, 1.2)
			"Schwarzgriff": m = _s(Color(0.02, 0.02, 0.022), 0.35)
			"Rattenfell": m = _p(Color(0.17, 0.13, 0.105), "wool_boucle", 12.0, 0.9, 1.0)
			"Haut_Rosa": m = _s(Color(0.62, 0.36, 0.33), 0.55)
			"Krautblatt": m = _e(Color(0.12, 0.32, 0.17), Color(0.1, 0.5, 0.25), 0.25); m.roughness = 0.6; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Krautbluete": m = _e(Color(0.5, 0.95, 0.7), Color(0.4, 1.0, 0.65), 1.8)
			"Wandteppich_Rot": m = _p(Color(0.26, 0.05, 0.05), "poly_wool_herringbone", 3.0, 1.0)
			"Wandteppich":
				m = _p(Color(1, 1, 1), "poly_wool_herringbone", 1.0, 1.0, 0.7)
				m.uv1_triplanar = false
				m.uv1_scale = Vector3.ONE
				m.normal_enabled = false
				m.cull_mode = BaseMaterial3D.CULL_DISABLED
				m.albedo_texture = load("res://assets/bilder/wandteppich.jpg")
			"Bleiglas", "Bleiglas_Dunkel":
				var bg := ShaderMaterial.new()
				bg.shader = load("res://shaders/bleiglas.gdshader")
				bg.set_shader_parameter("warm", 1.0 if nm == "Bleiglas" else 0.0)
				m = bg
			"Glas_Krug": m = _s(Color(0.80, 0.86, 0.84, 0.22), 0.05); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.metallic_specular = 0.8; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Butterbier": m = _e(Color(0.62, 0.30, 0.05), Color(0.75, 0.32, 0.03), 0.10); m.roughness = 0.2
			"Bierschaum": m = _s(Color(0.90, 0.84, 0.70), 0.9)
			"Ei_Dohle": m = _s(Color(0.36, 0.52, 0.50), 0.55)
			"Zifferblatt": m = _e(Color(0.85, 0.78, 0.6), Color(1.0, 0.8, 0.5), 0.9); m.roughness = 0.5
			"Kuerbis": m = _p(Color(0.70, 0.34, 0.06), "painted_plaster_wall", 1.6, 0.62, 0.7)
			"Stiel": m = _p(Color(0.3, 0.3, 0.12), "pine_bark", 3.0, 0.95)
			"Schnee": m = HdMat.surf("snow", Color(0.6, 0.62, 0.68), {"local_space": true})
			"Filz_Schwarz": m = _p(Color(0.03, 0.03, 0.035), "hessian_230", 6.0, 0.95, 0.8)
			"Stern_Gold": m = _e(Color(1.0, 0.8, 0.3), Color(1.0, 0.75, 0.3), 3.0)
			"Eisen_Gruen": m = _p(Color(0.07, 0.15, 0.12), "rusty_metal_02", 1.8, 0.65, 0.5)
			"Glas_Gewaechshaus": m = _s(Color(0.62, 0.78, 0.72, 0.16), 0.08); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.metallic_specular = 0.7; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Gasse_Wand": m = _p(Color(0.60, 0.53, 0.41), "plastered_stone_wall", 0.5, 0.95, 0.6)
			"Gasse_Front": m = HdMat.surf("wood_dark", Color(0.16, 0.05, 0.05), {"scale": 1.5, "local_space": true, "rough_mul": 0.55})
			"Gasse_Rahmen": m = HdMat.surf("wood_dark", Color(0.55, 0.50, 0.40), {"scale": 1.6, "local_space": true, "rough_mul": 0.8})
			"Gasse_Dunkel": m = HdMat.surf("plaster_old", Color(0.24, 0.20, 0.17), {"scale": 0.5, "rough_mul": 1.2})
			"Laden_Innen": m = _e(Color(0.23, 0.17, 0.12), Color(1.0, 0.72, 0.45), 0.045); m.albedo_texture = HdMat.tex("dark_paneled_wood", "diff"); m.uv1_triplanar = true; m.uv1_scale = Vector3(0.8, 0.8, 0.8)
			"Gasse_Glas": m = _s(Color(0.05, 0.065, 0.08), 0.08); m.metallic = 0.35; m.metallic_specular = 0.95
			"Gasse_Glas_An": m = _s(Color(0.07, 0.06, 0.05), 0.08); m.metallic = 0.25; m.emission_enabled = true; m.emission = Color(1.0, 0.62, 0.3); m.emission_energy_multiplier = 0.10
			"Laden_Licht": m = _e(Color(1.0, 0.85, 0.6), Color(1.0, 0.72, 0.42), 1.8)
			"Scheibe", "Glas_Bus": m = _s(Color(0.5, 0.55, 0.55, 0.03) if nm == "Scheibe" else Color(0.05, 0.06, 0.08, 0.62), 0.06); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.metallic_specular = 0.10 if nm == "Scheibe" else 0.8
			"Scheibe_Dick": m = _s(Color(0.75, 0.88, 0.92, 0.30), 0.04); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.metallic_specular = 0.9
			"Buch_Rot": m = _p(Color(0.24, 0.045, 0.04), "brown_leather", 3.0, 0.7)
			"Buch_Gruen": m = _p(Color(0.06, 0.13, 0.08), "brown_leather", 3.0, 0.7)
			"Buch_Blau": m = _p(Color(0.055, 0.075, 0.15), "brown_leather", 3.0, 0.7)
			"Glas_Blau": m = _s(Color(0.03, 0.09, 0.26), 0.05); m.clearcoat_enabled = true; m.metallic_specular = 0.8
			"Lack_Gruen": m = _p(Color(0.015, 0.16, 0.05), "painted_plaster_wall", 0.8, 0.4, 0.18); m.clearcoat_enabled = true; m.clearcoat = 0.6
			"Lack_Gold": m = _p(Color(0.62, 0.36, 0.04), "painted_plaster_wall", 0.8, 0.4, 0.18); m.clearcoat_enabled = true; m.clearcoat = 0.6
			"Seife_Stueck": m = _s(Color(0.80, 0.72, 0.42), 0.35); m.clearcoat_enabled = true; m.clearcoat = 0.3
			"Seifenlauge": m = _s(Color(0.62, 0.78, 0.90, 0.72), 0.04); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.rim_enabled = true; m.rim = 0.8; m.metallic_specular = 0.8
			"Schotten": m = _p(Color(1, 1, 1), "brown_leather", 3.2, 0.95, 0.25); m.albedo_texture = _schotten(); m.uv1_world_triplanar = false
			"Borsten": m = _s(Color(0.62, 0.54, 0.38), 0.9)
			"Fell_Braun": m = _p(Color(0.17, 0.10, 0.06), "brown_leather", 5.0, 1.0, 1.4)
			"Pappe_Braun", "Pappe_Gruen", "Pappe_Hellgruen", "Pappe_Rot", "Pappe_Weiss", "Pappe_Grau", "Pappe_Gelb", "Pappe_Ocker":
				m = _p({ "Pappe_Braun": Color(0.24, 0.13, 0.06), "Pappe_Gruen": Color(0.08, 0.24, 0.07), "Pappe_Hellgruen": Color(0.26, 0.48, 0.14), "Pappe_Rot": Color(0.60, 0.05, 0.03), "Pappe_Weiss": Color(0.80, 0.79, 0.74), "Pappe_Grau": Color(0.52, 0.55, 0.60), "Pappe_Gelb": Color(0.88, 0.72, 0.28), "Pappe_Ocker": Color(0.62, 0.45, 0.14) }[nm], "painted_plaster_wall", 1.6, 0.9, 0.5)
			"Glas_Hell": m = _p(Color(1.0, 0.93, 0.78), "painted_plaster_wall", 1.0, 0.15, 0.0); m.emission_enabled = true; m.emission = Color(1.0, 0.86, 0.6); m.emission_energy_multiplier = 1.4
			"Zink": m = _p(Color(0.42, 0.44, 0.45), "rusty_metal_02", 2.6, 0.5, 0.3); m.metallic = 0.8
			"Seife": m = _s(Color(0.85, 0.9, 0.95, 0.35), 0.05); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.rim_enabled = true; m.rim = 0.9
			"Gefieder": m = _p(Color(0.42, 0.34, 0.24), "wool_boucle", 8.0, 0.95, 1.0)
			"Fell_Grau": m = _p(Color(0.2, 0.19, 0.18), "wool_boucle", 8.0, 0.95, 1.0)
			"Fell_Weiss": m = _p(Color(0.7, 0.68, 0.63), "wool_boucle", 8.0, 0.95, 1.0)
			"Eis_Rosa": m = _p(Color(0.88, 0.42, 0.48), "painted_plaster_wall", 9.0, 0.55, 0.8)
			"Eis_Gelb": m = _p(Color(0.92, 0.78, 0.42), "painted_plaster_wall", 9.0, 0.55, 0.8)
			"Eis_Gruen": m = _p(Color(0.52, 0.74, 0.46), "painted_plaster_wall", 9.0, 0.55, 0.8)
			"Karton_Rot": m = _s(Color(0.55, 0.05, 0.05), 0.6)
			"Karton_Gelb": m = _s(Color(0.80, 0.56, 0.06), 0.6)
			"Karton_Blau": m = _s(Color(0.07, 0.17, 0.48), 0.6)
			"Karton_Gruen": m = _s(Color(0.10, 0.38, 0.15), 0.6)
			"Samt_Schwarz": m = _p(Color(0.03, 0.03, 0.04), "velour_velvet", 1.6, 0.9, 0.6); m.rim_enabled = true; m.rim = 0.4
			"Schachtel_Rot": m = _p(Color(0.30, 0.07, 0.06), "painted_plaster_wall", 5.0, 0.85, 0.4)
			"Schachtel_Braun": m = _p(Color(0.26, 0.17, 0.10), "painted_plaster_wall", 5.0, 0.85, 0.4)
			"Schachtel_Blau": m = _p(Color(0.09, 0.12, 0.22), "painted_plaster_wall", 5.0, 0.85, 0.4)
			"Schachtel_Grau": m = _p(Color(0.24, 0.23, 0.21), "painted_plaster_wall", 5.0, 0.85, 0.4)
			"Marmor_Weiss": m = _p(Color(0.70, 0.69, 0.655), "marble_01", 0.28, 0.42, 0.5)
			"Marmor_Dunkel": m = _p(Color(0.09, 0.10, 0.11), "marble_01", 0.6, 0.22, 0.2)
			"Schiene": m = _p(Color(0.36, 0.33, 0.30), "rusty_metal_02", 3.0, 0.45, 0.5); m.metallic = 0.8
			"Tropfstein": m = _p(Color(0.30, 0.27, 0.24), "rock_face_03", 0.8, 0.8, 1.4)
			"Bus_Violett": m = _p(Color(0.17, 0.035, 0.26), "painted_plaster_wall", 0.8, 0.32, 0.12); m.clearcoat_enabled = true; m.clearcoat = 0.8; m.clearcoat_roughness = 0.12
			"Bus_Decke": m = _p(Color(0.55, 0.48, 0.40), "painted_plaster_wall", 0.8, 0.7, 0.3)
			"Leinen_Weiss": m = _p(Color(0.74, 0.72, 0.67), "poly_wool_herringbone", 6.0, 1.0, 0.4)
			"Terrakotta": m = _p(Color(0.45, 0.2, 0.11), "painted_plaster_wall", 3.0, 0.9, 0.6)
			"Tribuene_Stoff": m = _p(Color(0.42, 0.05, 0.05), "poly_wool_herringbone", 0.8, 0.95, 0.6)
			"Tribuene_Gold": m = _p(Color(0.62, 0.45, 0.12), "poly_wool_herringbone", 0.8, 0.95, 0.6)
			"Feder_Eule": m = _p(Color(0.42, 0.29, 0.17), "wool_boucle", 9.0, 0.95, 1.0)
			"Feder_Eule_Dunkel": m = _p(Color(0.24, 0.16, 0.1), "wool_boucle", 9.0, 0.95, 1.0)
			"Bernstein": m = _e(Color(0.9, 0.55, 0.05), Color(1.0, 0.6, 0.1), 0.4); m.roughness = 0.05
			"Horn_Dunkel": m = _s(Color(0.12, 0.1, 0.08), 0.4)
			"Russ": m = _p(Color(0.025, 0.022, 0.02), "rock_face_03", 1.0)
			"Stoff_Sessel", "Polster": m = _p(Color(0.1, 0.17, 0.1), "velour_velvet", 1.2, 0.95, 0.7); m.rim_enabled = true; m.rim = 0.35
			"Kissen_Rosa": m = _p(Color(0.55, 0.22, 0.34), "velour_velvet", 2.0, 0.95, 0.7)
			"Kork": m = _p(Color(0.42, 0.27, 0.15), "hessian_230", 5.0, 1.0, 0.8)
			"Decke_Flicken": m = _p(Color(0.24, 0.2, 0.3), "wool_boucle", 2.5, 1.0, 1.0)
			"Leder_Blau": m = _p(Color(0.05, 0.10, 0.24), "brown_leather", 3.0, 0.75)
			"Brot": m = _p(Color(0.50, 0.33, 0.16), "painted_plaster_wall", 6.0, 0.95, 0.4)
			"Schinken": m = _s(Color(0.62, 0.22, 0.20), 0.45)
			"Wachs_Rot": m = _s(Color(0.42, 0.03, 0.03), 0.4)
			"Leder_Violett": m = _p(Color(0.24, 0.07, 0.2), "brown_leather", 3.0, 0.75)
			"Leder_Gruen": m = _p(Color(0.07, 0.17, 0.1), "brown_leather", 3.0, 0.75)
			"Bucheinband":
				m = _p(Color(1, 1, 1), "brown_leather", 1.0, 0.72, 0.7); m.vertex_color_use_as_albedo = true
			"Buchgold": m = _p(Color(0.62, 0.45, 0.2), "rusty_metal_02", 1.0, 0.5, 0.2); m.metallic = 0.7; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Tinte": m = _s(Color(0.05, 0.035, 0.03), 0.8)
			"Siegel_Gruen": m = _s(Color(0.03, 0.2, 0.07), 0.28); m.clearcoat_enabled = true
			"Glas_Flasche": m = _s(Color(0.03, 0.06, 0.07), 0.05); m.metallic_specular = 0.9
			"Feder": m = _s(Color(0.75, 0.7, 0.6), 0.85); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Gusseisen_Schwarz": m = _p(Color(0.045, 0.043, 0.042), "rusty_metal_02", 2.2, 0.6, 0.55); m.metallic = 0.35
			"Blech": m = _p(Color(0.34, 0.35, 0.36), "rusty_metal_02", 2.6, 0.55, 0.35); m.metallic = 0.75
			"Gebraeu": m = _e(Color(0.12, 0.35, 0.08), Color(0.22, 0.75, 0.15), 0.7); m.roughness = 0.08
			"Stinkbombe": m = _s(Color(0.26, 0.38, 0.09), 0.5)
			"Spielzeug_Rot": m = _p(Color(0.55, 0.05, 0.04), "painted_plaster_wall", 3.0, 0.4, 0.3)
			"Spielzeug_Gelb": m = _p(Color(0.75, 0.52, 0.06), "painted_plaster_wall", 3.0, 0.45, 0.3)
			"Spielzeug_Blau": m = _p(Color(0.06, 0.14, 0.45), "painted_plaster_wall", 3.0, 0.4, 0.3)
			"Spielzeug_Gruen": m = _p(Color(0.08, 0.36, 0.12), "painted_plaster_wall", 3.0, 0.45, 0.3)
			"Spielzeug_Rosa": m = _s(Color(0.8, 0.3, 0.45), 0.35)
			"Halm": m = _s(Color(0.62, 0.48, 0.22), 0.9); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Halm_Dunkel": m = _s(Color(0.38, 0.28, 0.12), 0.95); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Wasserflaeche": m = _s(Color(0.05, 0.065, 0.06), 0.03); m.metallic_specular = 0.8
			"Lampenschirm": m = _e(Color(0.05, 0.22, 0.12), Color(0.08, 0.5, 0.2), 0.7); m.roughness = 0.12; m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Globus": m = _p(Color(0.42, 0.34, 0.2), "rock_face_03", 0.7, 0.45, 0.35)
			"Kristall": m = _e(Color(0.6, 0.7, 0.85), Color(0.5, 0.65, 1.0), 0.8); m.roughness = 0.05
			"Zitronendrop": m = _s(Color(0.95, 0.75, 0.08), 0.18); m.clearcoat_enabled = true
			"Rune": m = _e(Color(0.3, 0.34, 0.4), Color(0.5, 0.65, 1.0), 0.5)
			"Gedanken": m = _e(Color(0.6, 0.65, 0.75), Color(0.6, 0.72, 1.0), 1.3); m.roughness = 0.05
			"Filz_Alt": m = _p(Color(0.2, 0.135, 0.08), "hessian_230", 5.0, 1.0, 1.2)
			"Feder_Rot": m = _p(Color(0.62, 0.06, 0.02), "wool_boucle", 5.0, 0.7, 0.8); m.rim_enabled = true; m.rim = 0.5
			"Feder_Gold": m = _e(Color(0.85, 0.45, 0.08), Color(1.0, 0.4, 0.05), 0.35); m.rim_enabled = true; m.rim = 0.5
			"Porzellan": m = _s(Color(0.8, 0.79, 0.75), 0.12); m.clearcoat_enabled = true; m.clearcoat = 0.6; m.clearcoat_roughness = 0.05
			"Spiegelglas": m = _s(Color(0.55, 0.58, 0.6), 0.06); m.metallic = 0.95
			"Wiese", "Falter", "Fell_Hase", "Fell_Fuchs": m = _s(Color(0.3, 0.35, 0.15), 0.9)
			"Tierauge": m = _s(Color(0.012, 0.008, 0.006), 0.06); m.metallic_specular = 0.9
			"Laken_Weiss": m = _p(Color(0.60, 0.59, 0.55), "poly_wool_herringbone", 6.0, 0.95, 0.35); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Wolldecke_Blau": m = _p(Color(0.11, 0.17, 0.27), "poly_wool_herringbone", 3.0, 1.0, 0.9); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Matratze": m = _p(Color(0.62, 0.58, 0.49), "hessian_230", 4.0, 1.0, 0.5)
			"Wasser_Klar": m = _s(Color(0.45, 0.60, 0.64, 0.45), 0.03); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.metallic_specular = 0.8
			"Papier_Alt": m = _p(Color(0.70, 0.62, 0.45), "painted_plaster_wall", 3.0, 0.95, 0.25)
			"Laken": m = _p(Color(0.52, 0.49, 0.43), "poly_wool_herringbone", 6.0, 1.0, 0.4); m.cull_mode = BaseMaterial3D.CULL_DISABLED
			"Norbert_Horn": m = _p(Color(0.17, 0.10, 0.06), "painted_plaster_wall", 9.0, 0.4, 0.6)
			"Portraet0", "Portraet1", "Portraet2", "Portraet3", "Portraet4", "Portraet5", "Portraet6", "Portraet7", "Portraet_Schlaf":
				m = _portraet(nm)
			"Bild_Katze":
				m = _s(Color(1, 1, 1), 0.38)
				m.albedo_texture = load("res://assets/bilder/portraet_norris.jpg")
				m.uv1_scale = Vector3(1.0 / 1.14, 1.0 / 0.84, 1)
				m.uv1_offset = Vector3(0.5, 1.0 - m.uv1_scale.y, 0)   # Bildunterkante sitzt bei v = 1
				m.normal_enabled = true
				m.normal_texture = HdMat.tex("hessian_230", "nor_gl")
				m.normal_scale = 0.25
			"Braten": m = _p(Color(0.5, 0.235, 0.075), "painted_plaster_wall", 6.0, 0.42, 0.6); m.clearcoat_enabled = true; m.clearcoat = 0.5; m.clearcoat_roughness = 0.3
			"Kruste": m = _p(Color(0.62, 0.37, 0.15), "rock_face_03", 5.0, 0.75, 0.6)
			"Kartoffel": m = _p(Color(0.72, 0.5, 0.2), "painted_plaster_wall", 8.0, 0.6, 0.7)
			"Moehre": m = _s(Color(0.8, 0.3, 0.05), 0.45)
			"Gruen": m = _s(Color(0.17, 0.36, 0.06), 0.45)
			"Knochen": m = _s(Color(0.85, 0.79, 0.66), 0.6)
			"Soße": m = _s(Color(0.12, 0.05, 0.02), 0.2)
			"Apfel_Rot": m = _s(Color(0.55, 0.035, 0.03), 0.22)
			"Apfel_Gruen": m = _s(Color(0.36, 0.5, 0.08), 0.25)
			"Orange": m = _p(Color(0.88, 0.38, 0.04), "painted_plaster_wall", 12.0, 0.5, 0.5)
			"Traube": m = _s(Color(0.16, 0.03, 0.13), 0.25)
			"Korb": m = _p(Color(0.45, 0.3, 0.14), "hessian_230", 5.0, 0.9, 1.6)
			"Pudding": m = _s(Color(0.2, 0.08, 0.035), 0.16); m.clearcoat_enabled = true
			"Sahne": m = _s(Color(0.93, 0.89, 0.8), 0.5)
			"Wachs_Kerze": m = _e(Color(0.86, 0.79, 0.62), Color(1.0, 0.55, 0.22), 0.16); m.roughness = 0.45
			"Hallenglas_stern", "Hallenglas_mond", "Hallenglas_kelch", "Hallenglas_baum", "Hallenglas_schluessel":
				var hg := ShaderMaterial.new()
				hg.shader = load("res://shaders/stained.gdshader")
				hg.set_shader_parameter("tex", load("res://assets/bilder/glas_%s.jpg" % nm.substr(11)))
				hg.set_shader_parameter("size", Vector2(1.1, 5.4))
				hg.set_shader_parameter("energy", 0.8)
				m = hg
			"Fenster_Zug", "Fenster_Tuer":
				var t: Texture2D = load("res://assets/bilder/%s.jpg" % ("zugfenster" if nm == "Fenster_Zug" else "zugtuer"))
				var w := StandardMaterial3D.new()
				w.albedo_texture = t
				w.albedo_color = Color(0.35, 0.35, 0.35)
				w.emission_enabled = true
				w.emission_texture = t
				w.emission_energy_multiplier = 0.85
				w.roughness = 0.06
				w.metallic_specular = 0.8
				var s := Vector2(1.3, 0.85) if nm == "Fenster_Zug" else Vector2(0.56, 0.75)
				w.uv1_scale = Vector3(1.0 / s.x, -1.0 / s.y, 1)
				w.uv1_offset = Vector3(0.5, 1.0, 0)
				m = w
			_:
				m = Castle.hd_material(nm)
	_mat[nm] = m
	return m

static func _p(c: Color, tex: String, sc: float, rough := 1.0, nstr := 1.0) -> StandardMaterial3D:
	var m := HdMat.paint(c, tex, sc, rough, nstr)
	m.uv1_world_triplanar = false
	return m
static func streifen(a: Color, b: Color, zahl := 5.0, breite := 0.5, kante := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/streifen.gdshader")
	for e in [["a", a], ["b", b], ["zahl", zahl], ["breite", breite], ["kante", kante]]:
		m.set_shader_parameter(e[0], e[1])
	return m
static func biegsam(l: float, c: Color, rau: float, haut := false) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/biegen.gdshader")
	for e in [["laenge", l], ["farbe", c], ["farbe2", c.darkened(0.55)], ["rau", rau]]:
		m.set_shader_parameter(e[0], e[1])
	if haut:
		m.set_shader_parameter("haut", 1.0)
		m.set_shader_parameter("narbe", HdMat.tex("brown_leather", "nor_gl"))
		m.set_shader_parameter("fleck", HdMat.tex("painted_plaster_wall", "diff"))
	return m
static func fischhaut(r: Color, sei: Color, b: Color, flecken: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fisch.gdshader")
	for e in [["ruecken", r], ["seite", sei], ["bauch", b], ["flecken", flecken]]:
		m.set_shader_parameter(e[0], e[1])
	return m
static func _s(c: Color, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m
# Zeltleinwand: von beiden Seiten sichtbar, Licht scheint etwas durch
static func _zelt(c: Color, durch := 0.35) -> StandardMaterial3D:
	var m := _p(c, "hessian_230", 3.0, 0.92, 0.8)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if durch > 0.0:
		m.backlight_enabled = true
		m.backlight = c * durch
	return m
static func _e(c: Color, e: Color, en: float) -> StandardMaterial3D:
	var m := _s(c, 0.4)
	m.emission_enabled = true
	m.emission = e
	m.emission_energy_multiplier = en
	return m

static func has(name: String) -> bool:
	_load()
	return _mesh.has(name)

static func mesh(name: String) -> Mesh:
	_load()
	var key := "§" + name
	if _mesh.has(key):
		return _mesh[key]
	var m: Mesh = (_mesh[name] as Mesh).duplicate()
	for i in m.get_surface_count():
		m.surface_set_material(i, material((_mesh[name] as Mesh).surface_get_material(i).resource_name))
	_mesh[key] = m
	return m

static func size(name: String) -> Vector3:
	return mesh(name).get_aabb().size

# Dasselbe Teil mit Schneehaube auf allen gemauerten, hölzernen und gedeckten Flächen
static func schnee_mesh(name: String, k := 0.9) -> Mesh:
	var key := "❄%s|%.2f" % [name, k]
	if not _mesh.has(key):
		var m: Mesh = mesh(name).duplicate()
		for i in m.get_surface_count():
			var nm: String = (_mesh[name] as Mesh).surface_get_material(i).resource_name
			var mk := "%s❄%.2f" % [nm, k]
			if not _mat.has(mk):
				var b := material(nm)
				if b is ShaderMaterial and (b as ShaderMaterial).shader.resource_path.ends_with("tri.gdshader") and not nm.begins_with("Schnee"):
					b = b.duplicate()
					(b as ShaderMaterial).set_shader_parameter("snow", k)
				_mat[mk] = b
			m.surface_set_material(i, _mat[mk])
		_mesh[key] = m
	return _mesh[key]

# o.size: auf dieses Maß bringen (Vector3), o.scale: Faktor, o.mat: {Materialname: Material}
static func make(name: String, pos: Vector3, yaw := 0.0, o := {}) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = schnee_mesh(name, o.schnee) if o.has("schnee") else mesh(name)
	mi.name = name
	mi.position = pos
	mi.rotation.y = yaw
	if o.has("size"):
		mi.scale = (o.size as Vector3) / size(name)
	elif o.has("scale"):
		mi.scale = Vector3.ONE * float(o.scale)
	if o.has("mat"):
		for i in mi.mesh.get_surface_count():
			var nm := (_mesh[name] as Mesh).surface_get_material(i).resource_name
			if o.mat.has(nm):
				mi.set_surface_override_material(i, o.mat[nm])
	return mi

# Viele gleiche Teile in einem Rutsch (MultiMesh)
static func viele(parent: Node3D, name: String, xf: Array, schatten := true, farben: Array = [], schnee := 0.0) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = not farben.is_empty()
	mm.mesh = schnee_mesh(name, schnee) if schnee > 0.0 else mesh(name)
	mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
		if i < farben.size():
			mm.set_instance_color(i, farben[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	if not schatten:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

# Lebende Porträts (Atlas aus tools/portraet_tex.py, Augenpunkte aus tools/dev/leute.gd)
const AUGEN := [Vector4(0.5839, 0.2949, 0.4653, 0.2894), Vector4(0.5644, 0.3008, 0.4330, 0.2945), Vector4(0.5977, 0.2948, 0.4639, 0.2886), Vector4(0.5649, 0.3013, 0.4285, 0.2948), Vector4(0.5779, 0.2991, 0.4432, 0.2928), Vector4(0.5778, 0.2995, 0.4399, 0.2930), Vector4(0.6066, 0.2931, 0.4729, 0.2870), Vector4(0.5974, 0.2943, 0.4672, 0.2883), Vector4(0.5722, 0.2991, 0.4434, 0.2931), Vector4(0.5999, 0.2943, 0.4667, 0.2882), Vector4(0.5766, 0.2998, 0.4380, 0.2933), Vector4(0.5750, 0.2999, 0.4377, 0.2934), Vector4(0.6056, 0.2930, 0.4745, 0.2870), Vector4(0.5856, 0.2951, 0.4571, 0.2892), Vector4(9, 9, 9, 9), Vector4(9, 9, 9, 9)]
static func _portraet(nm: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/portraet.gdshader")
	m.set_shader_parameter("figuren", load("res://assets/bilder/portraet_atlas.png"))
	m.set_shader_parameter("grund", load("res://assets/bilder/portraet_grund.jpg"))
	m.set_shader_parameter("szenen", load("res://assets/bilder/szenen_atlas.jpg"))
	m.set_shader_parameter("leinwand", HdMat.tex("hessian_230", "nor_gl"))
	m.set_shader_parameter("augen", PackedVector4Array(AUGEN))
	m.set_shader_parameter("schlaf", 1.0 if nm == "Portraet_Schlaf" else 0.0)
	return m

# Holzfeuer (Herd, Kamin): lodernde Flammenfetzen aus feuer.gdshader. halb = halbe Breite/Tiefe des Betts
static func holzfeuer(parent: Node3D, p: Vector3, halb := Vector2(0.35, 0.2), hoehe := 0.8, menge := 34) -> GPUParticles3D:
	var s := GPUParticles3D.new()
	s.amount = menge
	s.lifetime = 0.85
	s.preprocess = 1.0
	s.fixed_fps = 30
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(halb.x, 0.03, halb.y)
	pm.direction = Vector3.UP
	pm.spread = 9.0
	pm.initial_velocity_min = hoehe * 0.55
	pm.initial_velocity_max = hoehe * 1.15
	pm.gravity = Vector3(0, hoehe * 0.35, 0)
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.scale_min = 0.75
	pm.scale_max = 1.2
	var k := Curve.new()
	k.add_point(Vector2(0.0, 0.55))
	k.add_point(Vector2(0.25, 1.0))
	k.add_point(Vector2(1.0, 0.25))
	var kt := CurveTexture.new()
	kt.curve = k
	pm.scale_curve = kt
	s.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2.ONE * hoehe * 0.52
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/feuer.gdshader")
	m.set_shader_parameter("rausch", Drache._rauschen())
	q.material = m
	s.draw_pass_1 = q
	s.visibility_aabb = AABB(Vector3(-halb.x - 0.5, -0.4, -halb.y - 0.5), Vector3(halb.x * 2 + 1.0, hoehe * 2.2 + 0.5, halb.y * 2 + 1.0))
	parent.add_child(s)
	s.position = p
	return s

# Kerzenflammen (Punkte = Dochtspitzen); bob: Phasen für schwebende Kerzen
static func flammen(parent: Node3D, punkte: Array, groesse := 0.3, bob := 0.0, phasen: Array = [], hof := 0.10) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/kerzenflamme.gdshader")
	m.set_shader_parameter("bob", bob)
	m.set_shader_parameter("hof", hof)
	q.material = m
	mm.mesh = q
	mm.instance_count = punkte.size()
	for i in punkte.size():
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * groesse), punkte[i]))
		mm.set_instance_custom_data(i, Color(phasen[i] if i < phasen.size() else 0.0, 0, 0, 0))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi
