extends Effect
## Attach up to `n` basic Energy cards (of element `elem`, if given) from the discard
## pile to the attacker. "what": "anyenergy" allows special Energy cards too.


func _pool(g: Game, x: Dictionary, op: Dictionary) -> Array:
	var el: String = op.get("elem", "")
	return g.grave_cards(x.p, op.get("what", "energy")).filter(func(e: Card) -> bool: return el == "" or e.data.elem == el)


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	var n := int(op.n)
	for i in n:
		var pool := _pool(g, x, op)
		if pool.is_empty() or a.hp <= 0:
			break
		var e: Card = pool[-1]
		if g.human(x.p):
			# Only worth asking when the cards on offer differ.
			var names := {}
			for k: Card in pool:
				names[k.data.name] = true
			if names.size() > 1:
				var title := "Your discard pile  ·  choose an Energy for %s  (%d of %d)" % [a.data.name, i + 1, n]
				var at: int = await g.choose_card(title, pool.map(func(t: Card) -> Dictionary: return g._tile(t.data)))
				if at >= 0 and at < pool.size():
					e = pool[at]
		else:
			var need := g.missing(a)
			for c: Card in pool:
				if need.has(c.data.elem):
					e = c
		await g.attach_from_grave(e, a)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	return 8.0 * minf(float(op.n), float(_pool(g, x, op).size()))
