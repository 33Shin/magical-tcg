extends Effect
## `n` more damage for each Energy attached to the attacker beyond the attack's cost,
## for at most `max` extra Energy. With `elem` only Energy of that element counts.


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	var cost: Array = x.atk.cost
	var pool := g.rules.energy_pool(a)
	var extra: int = pool.size() - cost.size()
	if op.has("elem"):
		# Energy of other elements pays the rest of the cost first.
		var mine: int = pool.count(op.elem)
		var owed: int = cost.count(op.elem)
		var rest: int = maxi((cost.size() - owed) - (pool.size() - mine), 0)
		extra = mine - owed - rest
	x.base += int(op.n) * clampi(extra, 0, int(op.get("max", 99)))


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
