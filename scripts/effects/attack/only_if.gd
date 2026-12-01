extends Effect
## The attack cannot be used unless the Defender has Special Condition `s` (and does
## nothing if it is copied against one that has not).


func usable(g: Game, p: int, _a: Card, op: Dictionary) -> bool:
	var d: Card = g.P[1 - p].active
	return d != null and g.status.status_list(d).has(op.s)


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	if not g.status.status_list(x.d).has(op.s):
		x.hit = false


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	if not g.status.status_list(x.d).has(op.s):
		x.base = 0.0


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
