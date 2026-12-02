extends Effect
## The opponent shuffles their hand into their deck, then draws `n` cards.


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var q := 1 - p
	g.fx.projectile(c.position, g.rules.deck_top(q), DB.col(c.data.elem), 0.35, 2.0, 0.6)
	# Face down: the whole hand goes, so there is nothing to show is a legal pick.
	await g.moves.return_to_deck(q, g.P[q].hand.duplicate(), true, false)
	for i in int(c.data.n):
		g.moves.draw_card(q)
		await g.wait(0.3 / Game.DRAW_SPEED)
	await g.wait(0.75)


func ai_wants(g: Game, p: int, c: Card) -> bool:
	return g.P[1 - p].hand.size() > int(c.data.n) + 1
