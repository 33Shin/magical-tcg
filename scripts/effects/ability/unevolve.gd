extends Effect
## Choose one of your evolved creatures that ascends from the creature named `from` (any
## evolved one if not given): every Evolution card on it goes back to your hand, down to
## its Basic, which keeps the damage, Energy and Gear (see GameMoves.devolve). Give the
## ability "flip": true to make it depend on a coin.


func _line(u: Card, ab: Dictionary) -> bool:
	if u.under.is_empty():
		return false
	var from := str(ab.get("from", ""))
	return from == "" or u.under.any(func(k: Card) -> bool: return DB.species_of(k.data) == from)


func needs_target() -> bool:
	return true


func targets(g: Game, c: Card, ab: Dictionary) -> Array:
	return g.rules.creatures(c.owner_id).filter(func(u: Card) -> bool: return _line(u, ab))


func can_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return not targets(g, c, ab).is_empty()


## The damage creature `u` would keep, against the HP of its Basic.
func _survives(u: Card) -> bool:
	return u.max_hp - u.hp < int(u.under[0].data.hp)


## Worth it to shake off a condition that keeps the Active from attacking (the cards come
## back to the hand to be played again), as long as the Basic beneath survives the damage.
func _pick(g: Game, c: Card, ab: Dictionary) -> Card:
	var act: Card = g.P[c.owner_id].active
	if act != null and _line(act, ab) and _survives(act) and (g.rules.blocked(act) or act.cond == "confused"):
		return act
	return null


func ai_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return _pick(g, c, ab) != null


func ai_pick(g: Game, c: Card, ab: Dictionary, opts: Array) -> Card:
	var t := _pick(g, c, ab)
	return t if t != null and opts.has(t) else opts[0]


func use(g: Game, _c: Card, _ab: Dictionary, target: Card) -> void:
	var cur := target
	var guard := 0
	while cur != null and not cur.under.is_empty() and guard < 4:
		cur = await g.moves.devolve(cur, "hand")
		guard += 1
