extends Effect
## Search the deck for a card of kind `what`, put it into the hand, shuffle.


func can_play(g: Game, p: int, c: Card) -> bool:
	return g.deck_has(p, c.data.what)


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	await g.search_deck(p, c.data.what)


func ai_wants(g: Game, p: int, _c: Card) -> bool:
	return g.P[p].hand.size() <= 8
