extends Effect
## Discard `n` Energy from the attacker (of element `elem`, if given).


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	await g.moves.discard_energy(x.a, int(op.n), op.get("elem", ""), x.p)
	await g.wait(0.3)


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return -10.0
