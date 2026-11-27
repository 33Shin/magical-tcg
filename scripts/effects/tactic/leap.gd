extends Effect
## Put a Stage 2 card from your hand straight onto the Basic creature it grows from,
## skipping Stage 1. The Basic must not have come into play this turn.


## Pairs of [Stage 2 card in hand, Basic in play] the card could join.
func _pairs(g: Game, p: int) -> Array:
	var out: Array = []
	if g.P[p].turns <= 1 or not g.ask("can_evolve", {"ok": true}).ok:
		return out
	for h: Card in g.P[p].hand:
		if h.data.type != "unit" or int(h.data.stage) != 2:
			continue
		var mid: Dictionary = DB.by_name(h.data.evolves)
		for u: Card in g.creatures(p):
			if not u.fresh and int(u.data.stage) == 0 and DB.species(mid.get("evolves", "")) == DB.species(u.data.name):
				out.append([h, u])
	return out


func can_play(g: Game, p: int, _c: Card) -> bool:
	return not _pairs(g, p).is_empty()


func run(g: Game, p: int, _c: Card, _target: Card) -> void:
	var pairs := _pairs(g, p)
	if pairs.is_empty():
		return
	var pick: Array = pairs[0]
	for pr: Array in pairs:
		if pr[1] == g.P[p].active:
			pick = pr
	if p == 0 and not g.auto and pairs.size() > 1:
		var i: int = await g.choose_card("Choose the evolution", pairs.map(func(pr: Array) -> Dictionary:
			var top: Card = pr[0]
			var base: Card = pr[1]
			return g._tile(top.data, true, "onto " + base.data.name)))
		if i >= 0 and i < pairs.size():
			pick = pairs[i]
	var h: Card = pick[0]
	g.P[p].hand.erase(h)
	g.layout_hand(p, 0.25)
	await g.evolve(p, h, pick[1])
