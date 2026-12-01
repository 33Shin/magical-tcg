extends Effect
## Attach a basic Energy card from the discard pile to one of your creatures.


func aim() -> String:
	return "own"


func can_play(g: Game, p: int, _c: Card) -> bool:
	return not g.rules.grave_cards(p, "energy").is_empty() and not g.rules.creatures(p).is_empty()


func run(g: Game, p: int, _c: Card, target: Card) -> void:
	var opts := g.rules.grave_cards(p, "energy")
	if opts.is_empty():
		return
	var e: Card = opts[-1]
	if g.human(p):
		var k: int = await g.choices.choose_card(I18n.t("Choose a crystal for %s") % target.data.name, opts.map(func(x: Card) -> Dictionary: return g.table.tile(x.data)))
		e = opts[k]
	else:
		var need := g.rules.missing(target)
		for x: Card in opts:
			if need.has(x.data.elem):
				e = x
	await g.moves.attach_from_grave(e, target)


func ai_target(g: Game, p: int, _c: Card, opts: Array) -> Card:
	var best: Card = opts[0]
	for u: Card in opts:
		if g.rules.missing(u).size() > g.rules.missing(best).size() or (u == g.P[p].active and not g.rules.missing(u).is_empty()):
			best = u
	return best
