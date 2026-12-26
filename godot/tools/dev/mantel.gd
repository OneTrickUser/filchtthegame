extends Node3D
# misst das Zittern des Mantels: mittlere Änderung der Geschwindigkeit je Bild (mm), je Stoffreihe
func _ready():
	for f in [[1.3, 1.0, "schleichen"], [0.0, 1.0, "hocken"], [2.5, 0.0, "gehen"], [4.3, 0.0, "rennen"]]:
		var m := HD.filch(); add_child(m); var rig := RigHD.new(m, "filch"); var sk: Skeleton3D = m.find_child("Skeleton3D", true, false); var cs: CoatSim
		for c in sk.get_children(): if c is CoatSim: cs = c
		var z := 0.0; var t := 0.0; var a := []; var P := []; var n := 0; for r in 6: a.append(0.0)
		for i in 200:
			var dt := 1.0 / 60.0; t += dt; z += f[0] * dt; m.position.z = z; rig.crouch = f[1]; rig.animate(f[0], dt, t); await get_tree().process_frame
			if i < 100 or cs == null: continue
			var q := PackedVector3Array(); for p in cs.aus: q.append(p)
			P.append(q)
			if P.size() > 2:
				n += 1
				for j in q.size(): a[j % 6] += (P[-1][j] - 2.0 * P[-2][j] + P[-3][j]).length() * 1000.0 / 16.0
		print("MANTEL ", f[2], " ", a.map(func(x): return "%.1f" % (x / maxi(n, 1)))); m.queue_free()
	get_tree().quit()
