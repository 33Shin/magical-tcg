extends Effect
## Shuffle the hand into the deck, then draw `n` cards. With `tails`, a coin is flipped
## after the shuffle: heads draws `n` cards, tails draws `tails` cards.


func can_play(g: Game, p: int, _c: Card) -> bool:
	return g.P[p].deck.size() + g.P[p].hand.size() > 1


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var pl: Dictionary = g.P[p]
	# Face down: the whole hand goes, so there is nothing to show is a legal pick.
	await g.moves.return_to_deck(p, pl.hand.duplicate(), true, false)
	await g.wait(0.2)
	var n := int(c.data.n)
	if c.data.has("tails") and not await g.choices.flip(c, {"purpose": I18n.t("Draw Check")}):
		n = int(c.data.tails)
	for i in n:
		g.moves.draw_card(p)
		await g.wait(0.3 / Game.DRAW_SPEED)
	await g.wait(0.75)


func ai_wants(g: Game, p: int, _c: Card) -> bool:
	return g.P[p].hand.size() <= 2
