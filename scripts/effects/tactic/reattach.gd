extends Effect
## Attach a basic Energy card from the discard pile to one of your creatures.


func aim() -> String:
	return "own"


func can_play(g: Game, p: int, _c: Card) -> bool:
	return not g.grave_cards(p, "energy").is_empty() and not g.creatures(p).is_empty()


func run(g: Game, p: int, _c: Card, target: Card) -> void:
	var opts := g.grave_cards(p, "energy")
	if opts.is_empty():
		return
	var e: Card = opts[-1]
	if p == 0 and not g.auto:
		var k: int = await g.choose_card("Choose an Energy for %s" % target.data.name, opts.map(func(x: Card) -> Dictionary: return g._tile(x.data)))
		e = opts[k]
	else:
		var need := g.missing(target)
		for x: Card in opts:
			if need.has(x.data.elem):
				e = x
	await g.attach_from_grave(e, target)


func ai_target(g: Game, p: int, _c: Card, opts: Array) -> Card:
	var best: Card = opts[0]
	for u: Card in opts:
		if g.missing(u).size() > g.missing(best).size() or (u == g.P[p].active and not g.missing(u).is_empty()):
			best = u
	return best
