extends Effect
## Draw `n` cards.


func can_play(g: Game, p: int, _c: Card) -> bool:
	return not g.P[p].deck.is_empty()


## How many cards this play draws.
func count(_g: Game, c: Card) -> int:
	return int(c.data.n)


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var col: Color = DB.col(c.data.elem)
	var k: int = await count(g, c)
	var top := g.rules.deck_top(p)
	await g.wait(g.fx.projectile(c.position, top + Vector3(0, 0.1, 0), col, 0.4, 2.0, 0.55))
	g.fx.deck_pulse(top, col)
	await g.wait(0.12)
	for i in k:
		g.moves.draw_card(p)
		await g.wait(0.3 / Game.DRAW_SPEED)
	await g.wait(0.75)


func ai_wants(g: Game, p: int, _c: Card) -> bool:
	return g.P[p].hand.size() <= 7 and g.P[p].deck.size() > 6
