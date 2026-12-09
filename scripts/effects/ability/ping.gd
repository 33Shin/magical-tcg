extends Effect
## Do `n` damage to one of the opponent's creatures.


func can_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return not targets(g, c, ab).is_empty()


func needs_target() -> bool:
	return true


func targets(g: Game, c: Card, _ab: Dictionary) -> Array:
	return g.rules.creatures(1 - c.owner_id)


## Finish off whatever it can, otherwise chip the Active.
func ai_pick(g: Game, c: Card, ab: Dictionary, opts: Array) -> Card:
	var best: Card = g.P[1 - c.owner_id].active
	for u: Card in opts:
		if u.hp <= int(ab.n):
			best = u
	return best


func use(g: Game, c: Card, ab: Dictionary, target: Card) -> void:
	var col: Color = DB.col(c.data.elem)
	await g.wait(g.fx.projectile(c.position, target.position, col, 0.35, 1.6, 0.6))
	g.fx.impact(target.position, col, 0.8)
	Sfx.play("ping_hit")
	g.status.deal(target, int(ab.n))
