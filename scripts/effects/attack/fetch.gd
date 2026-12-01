extends Effect
## Search the deck for a card of kind `what`, put it into the hand, shuffle.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	if g.rules.deck_has(x.p, op.what):
		await g.moves.search_deck(x.p, op.what)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	return 10.0 if g.rules.deck_has(x.p, op.what) else 0.0
