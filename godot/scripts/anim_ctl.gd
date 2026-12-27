# Animationssteuerung: mischt Mocap-Clips (idle/walk/run, sneak, Sprung, Hochziehen) nach Tempo und Zustand.
# Abspielgeschwindigkeit folgt dem echten Tempo, damit die Füße nicht rutschen.
class_name AnimCtl
extends RefCounted

var tree: AnimationTree
var ap: AnimationPlayer
var native := {"walk": 1.3, "run": 2.9, "sneak": 1.0}   # m je Doppelschritt, aus den Clip-Metadaten
var mass := 1.0      # Körpergröße (Kinder < 1)
var b_k := 0.0
var air_t := 0.5
var land_w := 0.85
var air_k := 0.0
var land_t := 0.0
var jump_t := 0.0
var climb_k := 0.0
var lean := 0.0
var has := {}
var climb_clip: AnimationNodeAnimation

func setup(inst: Node, kind: String, anim_meta := {}) -> void:
	ap = inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
	tree = AnimationTree.new()
	if ap == null:
		return
	for a in ap.get_animation_list():
		if ap.get_animation(a) == null or a == "RESET":
			continue
		has[a] = true
		var an := ap.get_animation(a)
		if a in ["idle", "walk", "run", "trot", "sneak", "sneak_idle"]:
			an.loop_mode = Animation.LOOP_LINEAR
	var meta: Dictionary = anim_meta
	if kind != "" and FileAccess.file_exists("res://assets/char/%s_anim.json" % kind):
		meta = JSON.parse_string(FileAccess.get_file_as_string("res://assets/char/%s_anim.json" % kind))
	for k in meta:
		native[k] = float(meta[k])
	var bt := AnimationNodeBlendTree.new()
	var loco := AnimationNodeBlendSpace1D.new()
	loco.add_blend_point(_clip("idle"), 0.0)
	loco.add_blend_point(_clip("walk"), 1.0)
	if has.has("trot"):                    # Vierbeiner: Gehen – Traben – Galopp
		loco.add_blend_point(_clip("trot"), 2.0)
		loco.add_blend_point(_clip("run"), 3.0)
	else:
		loco.add_blend_point(_clip("run" if has.has("run") else "walk"), 2.0)
	loco.sync = true
	bt.add_node("loco", loco)
	var sn := AnimationNodeBlendSpace1D.new()
	sn.add_blend_point(_clip("sneak_idle" if has.has("sneak_idle") else "idle"), 0.0)
	sn.add_blend_point(_clip("sneak" if has.has("sneak") else "walk"), 1.0)
	sn.sync = true
	bt.add_node("sneak", sn)
	bt.add_node("ts_loco", AnimationNodeTimeScale.new())
	bt.add_node("ts_sneak", AnimationNodeTimeScale.new())
	bt.add_node("crouch", AnimationNodeBlend2.new())
	bt.add_node("air_clip", _clip("jump_air" if has.has("jump_air") else "idle"))
	bt.add_node("air_seek", AnimationNodeTimeSeek.new())
	bt.add_node("air", AnimationNodeBlend2.new())
	bt.add_node("land_clip", _clip("jump_land" if has.has("jump_land") else "idle"))
	bt.add_node("land_seek", AnimationNodeTimeSeek.new())
	bt.add_node("land", AnimationNodeBlend2.new())
	climb_clip = _clip("climb" if has.has("climb") else "idle")
	bt.add_node("climb_clip", climb_clip)
	bt.add_node("climb_seek", AnimationNodeTimeSeek.new())
	bt.add_node("climb", AnimationNodeBlend2.new())
	bt.connect_node("ts_loco", 0, "loco")
	bt.connect_node("ts_sneak", 0, "sneak")
	bt.connect_node("crouch", 0, "ts_loco")
	bt.connect_node("crouch", 1, "ts_sneak")
	bt.connect_node("air", 0, "crouch")
	bt.connect_node("air_seek", 0, "air_clip")
	bt.connect_node("air", 1, "air_seek")
	bt.connect_node("land_seek", 0, "land_clip")
	bt.connect_node("land", 0, "air")
	bt.connect_node("land", 1, "land_seek")
	bt.connect_node("climb_seek", 0, "climb_clip")
	bt.connect_node("climb", 0, "land")
	bt.connect_node("climb", 1, "climb_seek")
	bt.connect_node("output", 0, "climb")
	tree.tree_root = bt
	tree.anim_player = tree.get_path_to(ap) if tree.is_inside_tree() else NodePath()
	tree.set_meta("ap", ap)
	tree.ready.connect(func():
		tree.anim_player = tree.get_path_to(ap)
		tree.active = true)

func _clip(n: String) -> AnimationNodeAnimation:
	var a := AnimationNodeAnimation.new()
	a.animation = n
	return a

func jump() -> void:
	jump_t = 0.0

func land(wucht := 0.85) -> void:
	land_t = 0.45
	land_w = wucht

func update(dt: float, speed: float, air: bool, crouch: float, vy: float, climb: Dictionary) -> void:
	if ap == null or not tree.active:
		return
	# Fortbewegung: 0 Stehen, 1 Gehen, 2 Rennen. Ein Clip = 1 s = ein Doppelschritt, native = Schrittlänge in m.
	# Erst wird die Schrittfolge schneller, dann mischt sich das Rennen dazu (längere Schritte statt Getrippel).
	var v := speed / mass
	var takt := lerpf(0.85, 1.42, clampf((v - 0.8) / 1.7, 0.0, 1.0))
	var ziel := clampf(speed / (native.walk * 0.45), 0.0, 1.0)
	if ziel >= 1.0:
		ziel += clampf((speed / takt - native.walk) / maxf(native.run - native.walk, 0.1), 0.0, 1.0)
	var lang: float = native.run
	if native.has("trot"):
		ziel = minf(ziel, 1.0) + clampf((speed - 1.3) / 1.5, 0.0, 1.0) + clampf((speed - 4.0) / 1.8, 0.0, 1.0)
		lang = native.trot
	b_k = move_toward(b_k, ziel, dt * 5.0)
	tree.set("parameters/loco/blend_position", b_k)
	var rate := 1.0
	if speed > 0.1:
		var weit := lerpf(lerpf(native.walk, lang, clampf(b_k - 1.0, 0.0, 1.0)), native.run, clampf(b_k - 2.0, 0.0, 1.0))
		rate = clampf(speed / weit, 0.45, 4.0 if native.has("trot") else 2.2)
	tree.set("parameters/ts_loco/scale", rate)
	tree.set("parameters/sneak/blend_position", clampf(speed / (native.sneak * 0.45), 0.0, 1.0))
	tree.set("parameters/ts_sneak/scale", clampf(speed / native.sneak, 0.45, 4.0 if native.has("trot") else 1.7) if speed > 0.1 else 1.0)
	tree.set("parameters/crouch/blend_amount", crouch)
	air_k = move_toward(air_k, 1.0 if air else 0.0, dt * 8.0)
	if air or air_k > 0.0:         # Flughaltung nach Steiggeschwindigkeit: Abdruck – Scheitel – Füße suchen den Boden
		air_t = lerpf(air_t, clampf(0.5 - vy / 13.2, 0.02, 0.98), minf(1.0, dt * 14.0)) if air_k > 0.15 else clampf(0.5 - vy / 13.2, 0.02, 0.98)
		tree.set("parameters/air_seek/seek_request", air_t)
	tree.set("parameters/air/blend_amount", air_k)
	land_t = maxf(0.0, land_t - dt)
	tree.set("parameters/land/blend_amount", smoothstep(0.0, 1.0, land_t / 0.25) * land_w if not air else 0.0)
	tree.set("parameters/land_seek/seek_request", 0.45 - land_t)
	if not climb.is_empty():
		var tot: float = climb.T1 + climb.T2
		climb_k = move_toward(climb_k, 1.0, dt * 10.0)
		var dur := 1.0
		var clip: String = climb.get("clip", "climb")
		if has.has(clip):
			if climb_clip.animation != StringName(clip):
				climb_clip.animation = clip
			dur = ap.get_animation(clip).length
		tree.set("parameters/climb_seek/seek_request", clampf(climb.k / tot, 0.0, 1.0) * dur)
	else:
		climb_k = move_toward(climb_k, 0.0, dt * 6.0)
	tree.set("parameters/climb/blend_amount", climb_k)
