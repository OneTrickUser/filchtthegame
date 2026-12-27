# HD-Mrs.-Norris hinter derselben Schnittstelle wie CatAnim
class_name CatHD
extends CatAnim

var anim: AnimCtl
var vy := 0.0
var starr := false            # versteinert: nichts bewegt sich mehr, auch der Schwanz nicht

func _init(m: Node3D) -> void:
	super(m)
	anim = m.get_meta("anim")

func land() -> void:
	anim.land()

func animate(speed: float, dt: float, _t: float) -> void:
	if starr:
		return
	anim.update(dt, speed, air, crouch, vy, {})
