extends Effect
## Attach up to `n` basic Energy cards (of element `elem`, if given) from the discard
## pile to the attacker. "what": "anyenergy" allows special Energy cards too.


func _pool(g: Game, x: Dictionary, op: Dictionary) -> Array:
	var el: String = op.get("elem", "")
	return g.grave_cards(x.p, op.get("what", "energy")).filter(func(e: Card) -> bool: return el == "" or e.data.elem == el)


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	var n := int(op.n)
	var person := g.human(x.p)
	var picked: Array = []
	if person and a.hp > 0:
		# Only worth asking when the cards on offer differ and not all of them are taken;
		# then all of them are picked in one window.
		var all := _pool(g, x, op)
		var names := {}
		for k: Card in all:
			names[k.data.name] = true
		if names.size() > 1 and all.size() > n:
			var title := "Your discard pile  ·  choose %s for %s" % ["an Energy" if n == 1 else "%d Energy" % n, a.data.name]
			for at: int in await g.choose_cards(title, all.map(func(t: Card) -> Dictionary: return g._tile(t.data)), n):
				if at >= 0 and at < all.size():
					picked.append(all[at])
	for i in n:
		var pool := _pool(g, x, op)
		if pool.is_empty() or a.hp <= 0:
			break
		var e: Card = pool[-1]
		if person:
			if i < picked.size() and pool.has(picked[i]):
				e = picked[i]
		else:
			var need := g.missing(a)
			for c: Card in pool:
				if need.has(c.data.elem):
					e = c
		await g.attach_from_grave(e, a)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	return 8.0 * minf(float(op.n), float(_pool(g, x, op).size()))
