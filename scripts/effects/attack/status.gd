extends Effect
## Give status `s` to the Defender, or to the attacker with "who": "self". With `n`,
## Poison does that much damage between turns instead of 10.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	g.status.afflict(x.a if op.get("who", "foe") == "self" else x.d, op.s, int(op.get("n", 10)))
	await g.wait(0.35)


func ai_score(_g: Game, _x: Dictionary, op: Dictionary) -> float:
	return -10.0 if op.get("who", "foe") == "self" else 15.0
