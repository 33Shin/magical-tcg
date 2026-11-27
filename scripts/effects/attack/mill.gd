extends Effect
## Discard the top `n` cards of the opponent's deck (the attacker's own with "who":
## "self").


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	await g.mill(int(x.p) if op.get("who", "foe") == "self" else 1 - int(x.p), int(op.n))


func ai_score(_g: Game, _x: Dictionary, op: Dictionary) -> float:
	return -3.0 * float(op.n) if op.get("who", "foe") == "self" else 3.0 * float(op.n)
