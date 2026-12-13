extends Effect
## Flip `n` coins at once and look the number of heads up in `results`: {"0": [steps],
## "1": [steps], ...}, each a list of attack steps like `fx` itself (a count left out
## does nothing more). "Flip 2 coins: if both are heads ..., if 1 is heads ..., if both
## are tails ...".


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	var res: Array = await g.choices.flips(int(op.get("n", 2)), x.a, {"effect": x.atk.name, "purpose": I18n.t("Effect Check")})
	var heads: int = res.count(true)
	x["heads"] = int(x.get("heads", 0)) + heads
	var ops: Array = x.ops
	ops.append_array((op.get("results", {}) as Dictionary).get(str(heads), []))


## The chance of `k` heads among `n` coins.
func _chance(n: int, k: int) -> float:
	var ways := 1.0
	for i in k:
		ways = ways * float(n - i) / float(i + 1)
	return ways / pow(2.0, n)


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	var n := int(op.get("n", 2))
	var sum := 0.0
	for k in n + 1:
		var y := x.duplicate()
		for o: Dictionary in (op.get("results", {}) as Dictionary).get(str(k), []):
			Effects.of("attack", o.op).ai_power(g, y, o)
		sum += float(y.base) * _chance(n, k)
	x.base = sum


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var n := int(op.get("n", 2))
	var score := 0.0
	for k in n + 1:
		for o: Dictionary in (op.get("results", {}) as Dictionary).get(str(k), []):
			score += Effects.of("attack", o.op).ai_score(g, x, o) * _chance(n, k)
	return score


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	x.coin = true
	var n := int(op.get("n", 2))
	var pick := {}
	for k in n + 1:
		var y := x.duplicate()
		for o: Dictionary in (op.get("results", {}) as Dictionary).get(str(k), []):
			Effects.of("attack", o.op).preview(g, y, o)
			if Effects.of("attack", o.op).flips_after(o):
				y.coin_after = true
		var worth: int = int(y.base) if y.hit else -1
		var best_yet: int = (int(pick.base) if pick.hit else -1) if not pick.is_empty() else worth
		if pick.is_empty() or (worth > best_yet if x.best else worth < best_yet):
			pick = y
	for k: String in pick:
		x[k] = pick[k]
