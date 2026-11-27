extends Effect
## Remove every Special Condition from the attacking player's creatures; from both
## players' with "who": "all", from the two Active creatures only with "who": "active".


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	await Effects.of("ability", "cure_all").call("clear", g, x.a, op.get("who", "own"))


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var list: Array = Effects.of("ability", "cure_all").call("sick", g, int(x.p), op.get("who", "own"))
	var score := 0.0
	for u: Card in list:
		score += 8.0 if u.owner_id == int(x.p) else -8.0
	return score
