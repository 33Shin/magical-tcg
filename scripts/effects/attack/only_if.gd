extends Effect
## The attack does nothing unless the Defender has Special Condition `s`.


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	if not g.status_list(x.d).has(op.s):
		x.hit = false


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	if not g.status_list(x.d).has(op.s):
		x.base = 0.0
