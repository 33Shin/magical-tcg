extends Effect
## Choose one of the opponent's Benched creatures; it becomes their Active.


func can_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return not targets(g, c, ab).is_empty()


func needs_target() -> bool:
	return true


func targets(g: Game, c: Card, _ab: Dictionary) -> Array:
	var foe: int = 1 - c.owner_id
	return g.P[foe].bench.duplicate() if g.P[foe].active != null else []


func ai_pick(_g: Game, _c: Card, _ab: Dictionary, opts: Array) -> Card:
	var best: Card = opts[0]
	for u: Card in opts:
		if u.hp < best.hp:
			best = u
	return best


func ai_use(g: Game, c: Card, ab: Dictionary) -> bool:
	var foe: Card = g.P[1 - c.owner_id].active
	return targets(g, c, ab).any(func(u: Card) -> bool: return u.hp < foe.hp)


func use(g: Game, c: Card, ab: Dictionary, target: Card) -> void:
	if target == null:
		var opts := targets(g, c, ab)
		if opts.is_empty():
			return
		target = ai_pick(g, c, ab, opts)
	await g.combat.swap_active(1 - c.owner_id, target)
