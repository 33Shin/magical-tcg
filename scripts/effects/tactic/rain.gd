extends Effect
## Do `n` damage to each of the opponent's creatures.


func can_play(g: Game, p: int, _c: Card) -> bool:
	return not g.rules.creatures(1 - p).is_empty()


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var col: Color = DB.col(c.data.elem)
	var foes := g.rules.creatures(1 - p)
	g.fx.flash(c.position, col, 2.8, 0.3)
	for u: Card in foes:
		g.fx.projectile(c.position, u.position, col, 0.42, 2.6, 0.6)
		await g.wait(0.07)
	await g.wait(0.36)
	Sfx.play("rain_hit")
	g.table.shake(0.6)
	for u: Card in foes:
		g.fx.impact(u.position, col, 0.9)
		if u == g.P[1 - p].active or not g.status.guarded(1 - p, "tactic", u):
			g.status.deal(u, int(c.data.n))


func ai_wants(g: Game, p: int, _c: Card) -> bool:
	var foes := g.rules.creatures(1 - p)
	return foes.size() >= 2 or foes.any(func(u: Card) -> bool: return u.hp <= 10)
