extends Effect
## Heal `n` damage from one of your creatures.


func aim() -> String:
	return "hurt"


func run(g: Game, _p: int, c: Card, target: Card) -> void:
	var col: Color = DB.col(c.data.elem)
	await g.wait(g.fx.projectile(c.position, target.position, col, 0.4, 2.2, 0.8))
	g.status.heal(target, int(c.data.n))
	target.punch(0.2)
	g.fx.shockwave(target.position, col, 1.8, 0.6)
	g.fx.burst(target.position + Vector3(0, 0.1, 0), col, 26, 2.0, false, 0.9, 0.2, Vector3(0, 4, 0))


func ai_wants(g: Game, p: int, _c: Card) -> bool:
	return g.rules.creatures(p).any(func(u: Card) -> bool: return u.max_hp - u.hp >= 20)


## AI: a healing Crystal goes where there is damage to heal.
func ai_bind(_g: Game, e: Card, u: Card) -> float:
	return 0.5 if u.max_hp - u.hp >= int(e.data.n) else 0.0


func ai_target(_g: Game, _p: int, _c: Card, opts: Array) -> Card:
	var best: Card = opts[0]
	for u: Card in opts:
		if u.max_hp - u.hp > best.max_hp - best.hp:
			best = u
	return best
