extends Effect
## The attack cannot be used unless the Defender has Special Condition `s` (and does
## nothing if it is copied against one that has not). With "who": "self" it is the
## attacker that must have it; an Asleep or Paralyzed attacker can then still use this
## attack (GameRules.cond_attack()).


func _who(x_a: Card, x_d: Card, op: Dictionary) -> Card:
	return x_a if op.get("who", "foe") == "self" else x_d


func usable(g: Game, p: int, a: Card, op: Dictionary) -> bool:
	var c: Card = _who(a, g.P[1 - p].active, op)
	return c != null and g.status.status_list(c).has(op.s)


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	if not g.status.status_list(_who(x.a, x.d, op)).has(op.s):
		x.hit = false


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	if not g.status.status_list(_who(x.a, x.d, op)).has(op.s):
		x.base = 0.0


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
