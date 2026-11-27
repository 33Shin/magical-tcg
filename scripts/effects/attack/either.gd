extends Effect
## Flip one coin: on heads the steps listed in `heads` happen, on tails the steps in
## `tails`. Each is a list of attack steps like `fx` itself; either may be left out.


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	var heads: bool = await g.flip(x.a)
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
