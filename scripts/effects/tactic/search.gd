extends Effect
## Search the deck for a card of kind `what`, put it into the hand, shuffle. The card
## found is held up for both players on its way; with "may": true a person is asked
## whether to search at all.


func can_play(g: Game, p: int, c: Card) -> bool:
	return g.rules.deck_has(p, c.data.what)


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	# "You may search": a person can leave the deck alone.
	if c.data.get("may", false) and g.human(p):
		if await g.choices.choose_option(I18n.t("Search your deck?"), [I18n.t("Search the deck"), I18n.t("Do not search")], ["search", "skip"]) != 0:
			return
	await g.moves.search_deck(p, c.data.what)


func ai_wants(g: Game, p: int, _c: Card) -> bool:
	return g.P[p].hand.size() <= 8
