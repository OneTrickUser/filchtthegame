# Ruft eine Funktion jedes Bild mit dt auf (pausiert mit dem Spiel, verschwindet mit dem Level)
class_name Ticker
extends Node

var fn: Callable

func _init(f: Callable) -> void:
	fn = f

func _process(dt: float) -> void:
	if fn.is_valid():
		fn.call(minf(dt, 0.05))
