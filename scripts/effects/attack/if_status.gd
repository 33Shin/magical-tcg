extends Effect
## `n` more damage if the Defender has a Special Condition.


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	if not g.status.status_list(x.d).is_empty():
		x.base += int(op.n)


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
