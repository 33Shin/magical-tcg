extends Effect
## Attach up to `n` basic Energy cards (of element `elem`, if given) from the discard
## pile to the attacker. "what": "anyenergy" allows special Energy cards too.


func _pool(g: Game, x: Dictionary, op: Dictionary) -> Array:
	var el: String = op.get("elem", "")
	return g.rules.grave_cards(x.p, op.get("what", "energy")).filter(func(e: Card) -> bool: return el == "" or e.data.elem == el)


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	var n := int(op.n)
	var person := g.human(x.p)
	var picked: Array = []
	if person and a.hp > 0:
		# "Up to": a person picks which cards, and may take fewer than `n` or none.
		var all := _pool(g, x, op)
		var take := mini(n, all.size())
		if take > 0:
			var title := I18n.t("Your Ashes  ·  choose up to %d crystals for %s") % [take, a.data.name]
			for at: int in await g.choices.choose_cards(title, all.map(func(t: Card) -> Dictionary: return g.table.tile(t.data)), take, 0):
				if at >= 0 and at < all.size():
					picked.append(all[at])
		n = picked.size()
	for i in n:
		var pool := _pool(g, x, op)
		if pool.is_empty() or a.hp <= 0:
			break
		var e: Card = pool[-1]
		if person:
			if not pool.has(picked[i]):
				continue
			e = picked[i]
		else:
			var need := g.rules.missing(a)
			for c: Card in pool:
				if need.has(c.data.elem):
					e = c
		await g.moves.attach_from_grave(e, a)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	return 8.0 * minf(float(op.n), float(_pool(g, x, op).size()))
