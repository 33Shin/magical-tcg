extends Effect
## `n` more damage if the Defender has a Special Condition (status `s` in particular,
## if given).


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	var has: Array = g.status.status_list(x.d)
	if (has.has(op.s) if op.has("s") else not has.is_empty()):
		x.base += int(op.n)


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
