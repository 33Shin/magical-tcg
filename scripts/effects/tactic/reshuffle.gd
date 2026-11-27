extends Effect
## Shuffle the hand into the deck, then draw `n` cards. With `tails`, a coin is flipped
## after the shuffle: heads draws `n` cards, tails draws `tails` cards.


func can_play(g: Game, p: int, _c: Card) -> bool:
	return g.P[p].deck.size() + g.P[p].hand.size() > 1


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var pl: Dictionary = g.P[p]
	for h: Card in pl.hand.duplicate():
		pl.hand.erase(h)
		pl.deck.append(h.data)
		h.flying = true
		h.move(g.deck_top(p), Card.FLAT_DOWN, Game.PILE_S, 0.35, Vector3(0, 1.5, 0), Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
		g.get_tree().create_timer(0.4).timeout.connect(h.queue_free)
		await g.wait(0.06)
	await g.wait(0.45)
	pl.deck.shuffle()
	g.update_deck(p)
	await g.shuffle_anim(p)
	await g.wait(0.2)
	var n := int(c.data.n)
	if c.data.has("tails") and not await g.flip(c):
		n = int(c.data.tails)
	for i in n:
		g.draw_card(p)
		await g.wait(0.3 / Game.DRAW_SPEED)
	await g.wait(0.75)


func ai_wants(g: Game, p: int, _c: Card) -> bool:
	return g.P[p].hand.size() <= 2
