extends Effect
## Up to `n` cards picked at random from the opponent's hand, unseen, are shuffled into
## their deck. (Give the card "flip": true to make it depend on a coin.)


func can_play(g: Game, p: int, _c: Card) -> bool:
	return not g.P[1 - p].hand.is_empty()


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var q := 1 - p
	var pool: Array = g.P[q].hand.duplicate()
	g.rules.mix(pool)
	var cards: Array = pool.slice(0, mini(int(c.data.get("n", 1)), pool.size()))
	if cards.is_empty():
		return
	g.fx.projectile(c.position, g.rules.deck_top(q), DB.col(c.data.elem), 0.35, 2.0, 0.6)
	g.journal.note(I18n.t("P%d shuffles %d random cards from the hand into the deck") % [q, cards.size()])
	# Face down: the cards were picked unseen.
	await g.moves.return_to_deck(q, cards, true, false)


func ai_wants(g: Game, p: int, c: Card) -> bool:
	return g.P[1 - p].hand.size() >= mini(int(c.data.get("n", 1)), 3)
