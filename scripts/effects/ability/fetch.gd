extends Effect
## Search the deck for a card of kind `what`, put it into the hand, shuffle.


func can_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return g.rules.deck_has(c.owner_id, ab.what)


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	if g.rules.deck_has(c.owner_id, ab.what):
		await g.moves.search_deck(c.owner_id, ab.what)
