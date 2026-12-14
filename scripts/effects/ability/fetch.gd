extends Effect
## Search the deck for a card of kind `what`, put it into the hand, shuffle. It can be
## used while the deck holds no such card, as the player cannot know that: the search
## then finds nothing (see Moves.search_deck).


func can_use(g: Game, c: Card, _ab: Dictionary) -> bool:
	return not g.P[c.owner_id].deck.is_empty()


## Not for nothing: only while the deck still holds such a card.
func ai_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return g.rules.deck_has(c.owner_id, ab.what)


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	await g.moves.search_deck(c.owner_id, ab.what)
