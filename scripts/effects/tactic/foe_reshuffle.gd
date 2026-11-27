extends Effect
## The opponent shuffles their hand into their deck, then draws `n` cards.


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var q := 1 - p
	g.fx.projectile(c.position, g.deck_top(q), DB.ELEM[c.data.elem], 0.35, 2.0, 0.6)
	await g.return_to_deck(q, g.P[q].hand.duplicate())
	for i in int(c.data.n):
		g.draw_card(q)
		await g.wait(0.3 / Game.DRAW_SPEED)
	await g.wait(0.75)


func ai_wants(g: Game, p: int, c: Card) -> bool:
	return g.P[1 - p].hand.size() > int(c.data.n) + 1
