extends Effect
## `n` more damage for each creature called `name` its owner has in play. `name` may be
## a list of names (each counts). With "where": "bench" only Benched creatures count;
## with "who": "all" both players' creatures count, not only the attacker's own.


func count(g: Game, p: int, op: Dictionary) -> int:
	var names: Array = op.name if op.name is Array else [op.name]
	var pool: Array = []
	for q: int in ([p, 1 - p] if op.get("who", "self") == "all" else [p]):
		pool.append_array(g.P[q].bench if op.get("where", "") == "bench" else g.rules.creatures(q))
	return pool.filter(func(u: Card) -> bool: return names.has(u.data.name) or names.has(DB.species_of(u.data))).size()


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	x.base += int(op.n) * count(g, int(x.p), op)


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
