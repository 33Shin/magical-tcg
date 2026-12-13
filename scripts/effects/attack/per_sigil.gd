extends Effect
## `n` more damage for each Sigil the opponent has taken (broken) so far; for each
## the attacking player has taken with "who": "self".


func _count(g: Game, x: Dictionary, op: Dictionary) -> int:
	var q: int = int(x.p) if op.get("who", "foe") == "self" else 1 - int(x.p)
	return maxi(g.prize_count() - g.P[q].prizes.size(), 0)


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	x.base = int(x.base) + int(op.n) * _count(g, x, op)


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	x.base = float(x.base) + float(op.n) * _count(g, x, op)


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
