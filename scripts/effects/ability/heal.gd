extends Effect
## Heal `n` damage from one of your creatures.


func can_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return not targets(g, c, ab).is_empty()


func needs_target() -> bool:
	return true


func targets(g: Game, c: Card, _ab: Dictionary) -> Array:
	return g.rules.creatures(c.owner_id).filter(func(u: Card) -> bool: return u.hp < u.max_hp)


func ai_pick(_g: Game, _c: Card, _ab: Dictionary, opts: Array) -> Card:
	var best: Card = opts[0]
	for u: Card in opts:
		if u.max_hp - u.hp > best.max_hp - best.hp:
			best = u
	return best


func use(g: Game, c: Card, ab: Dictionary, target: Card) -> void:
	var col: Color = DB.col(c.data.elem)
	await g.wait(g.fx.projectile(c.position, target.position, col, 0.35, 1.6, 0.6))
	g.status.heal(target, int(ab.n))
