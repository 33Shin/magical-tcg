extends Effect
## Flip one coin: on heads the steps listed in `heads` happen, on tails the steps in
## `tails`. Each is a list of attack steps like `fx` itself; either may be left out.
## With "foe": true the opponent flips the coin.


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	var why := {"effect": x.atk.name, "purpose": GameChoices.purpose_either(op.get("heads", []), op.get("tails", []))}
	if op.get("foe", false):
		why["p"] = 1 - int(x.p)
	var heads: bool = await g.choices.flip(x.a, why)
	var ops: Array = x.ops
	ops.append_array(op.get("heads" if heads else "tails", []))


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	var sum := 0.0
	for side: String in ["heads", "tails"]:
		var y := x.duplicate()
		for o: Dictionary in op.get(side, []):
			Effects.of("attack", o.op).ai_power(g, y, o)
		sum += float(y.base)
	x.base = sum * 0.5


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var score := 0.0
	for side: String in ["heads", "tails"]:
		for o: Dictionary in op.get(side, []):
			score += Effects.of("attack", o.op).ai_score(g, x, o) * 0.5
	return score


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	x.coin = true
	# Whichever side of the coin is better, or worse, for the attacker.
	var pick := {}
	for side: String in ["heads", "tails"]:
		var y := x.duplicate()
		for o: Dictionary in op.get(side, []):
			Effects.of("attack", o.op).preview(g, y, o)
			if Effects.of("attack", o.op).flips_after(o):
				y.coin_after = true
		var worth: int = int(y.base) if y.hit else -1
		var best_yet: int = (int(pick.base) if pick.hit else -1) if not pick.is_empty() else worth
		if pick.is_empty() or (worth > best_yet if x.best else worth < best_yet):
			pick = y
	for k: String in pick:
		x[k] = pick[k]
