extends Effect
## Search the deck for a card of kind `what`, put it into the hand, shuffle. With no such
## card the deck is still searched (a person sees it) and shuffled (Moves.search_deck).


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	if not g.over and not g.P[x.p].deck.is_empty():
		await g.moves.search_deck(x.p, op.what)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	return 10.0 if g.rules.deck_has(x.p, op.what) else 0.0
