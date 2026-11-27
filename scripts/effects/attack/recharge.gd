extends Effect
## Attach up to `n` basic Energy cards (of element `elem`, if given) from the discard
## pile to the attacker.


func _pool(g: Game, x: Dictionary, op: Dictionary) -> Array:
	var el: String = op.get("elem", "")
	return g.grave_cards(x.p, "energy").filter(func(e: Card) -> bool: return el == "" or e.data.elem == el)


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	for i in int(op.n):
		var pool := _pool(g, x, op)
		if pool.is_empty() or a.hp <= 0:
			break
		var e: Card = pool[-1]
		var need := g.missing(a)
		for c: Card in pool:
			if need.has(c.data.elem):
				e = c
		await g.attach_from_grave(e, a)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	return 8.0 * minf(float(op.n), float(_pool(g, x, op).size()))
