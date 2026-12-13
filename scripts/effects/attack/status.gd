extends Effect
## Give status `s` to the Defender, or to the attacker with "who": "self". With `n`,
## Poison does that much damage between turns instead of 10. With `if_heads` it happens
## only if an earlier `flip_times` step of the attack got at least that many heads.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	if op.has("if_heads") and int(x.get("heads", 0)) < int(op.if_heads):
		return
	g.status.afflict(x.a if op.get("who", "foe") == "self" else x.d, op.s, int(op.get("n", 10)))
	await g.wait(0.35)


func ai_score(_g: Game, _x: Dictionary, op: Dictionary) -> float:
	var s := -10.0 if op.get("who", "foe") == "self" else 15.0
	return s * 0.5 if op.has("if_heads") else s
