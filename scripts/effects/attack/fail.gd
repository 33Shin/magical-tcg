extends Effect
## The attack does nothing, not even damage. For one side of an `either` coin (which
## has already been flipped; `flip_fail` would flip a second one).


func power(_g: Game, x: Dictionary, _op: Dictionary) -> void:
	x.hit = false


func ai_power(_g: Game, x: Dictionary, _op: Dictionary) -> void:
	x.base = 0.0


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
