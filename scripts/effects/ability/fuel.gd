extends Effect
## Attach a basic Energy of element `elem` from the hand to one of your creatures of
## that element. Does not use up the turn's Energy attachment; give the ability
## "repeat": true to allow it any number of times a turn.


func _hand(g: Game, c: Card, ab: Dictionary) -> Array:
	return g.P[c.owner_id].hand.filter(func(h: Card) -> bool: return DB.matches(h.data, "energy") and h.data.elem == ab.elem)


func can_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return not _hand(g, c, ab).is_empty() and not targets(g, c, ab).is_empty()


func needs_target() -> bool:
	return true


func targets(g: Game, c: Card, ab: Dictionary) -> Array:
	return g.creatures(c.owner_id).filter(func(u: Card) -> bool: return u.data.elem == ab.elem)


func ai_pick(g: Game, c: Card, _ab: Dictionary, opts: Array) -> Card:
	var best: Card = opts[0]
	for u: Card in opts:
		if g.missing(u).size() > g.missing(best).size() or (g.missing(u).size() == g.missing(best).size() and u == g.P[c.owner_id].active):
			best = u
	return best


func ai_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return targets(g, c, ab).any(func(u: Card) -> bool: return not g.missing(u).is_empty())


func use(g: Game, c: Card, ab: Dictionary, target: Card) -> void:
	var p := c.owner_id
	var e: Card = _hand(g, c, ab)[0]
	var was: bool = g.P[p].energy_played
	g.P[p].hand.erase(e)
	g.layout_hand(p, 0.25)
	await g.attach_energy(p, e, target)
	g.P[p].energy_played = was
