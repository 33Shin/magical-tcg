extends Effect
## Search the deck for a card of kind `what`, put it into the hand, shuffle. With
## "show": true the card found is shown to the other player; with "may": true a
## person is asked whether to search at all.


func can_play(g: Game, p: int, c: Card) -> bool:
	return g.deck_has(p, c.data.what)


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	# "You may search": a person can leave the deck alone.
	if c.data.get("may", false) and g.human(p):
		if await g.choose_option("Search your deck?", ["Search the deck", "Do not search"]) != 0:
			return
	var d: Dictionary = await g.search_deck(p, c.data.what)
	if c.data.get("show", false) and not d.is_empty() and not g.mine(p):
		await g.reveal("The opponent takes this card from the deck", [d])


func ai_wants(g: Game, p: int, _c: Card) -> bool:
	return g.P[p].hand.size() <= 8
