extends Effect
## Both players show each other their hands, then shuffle every card of kind `what` in their hands into their decks.


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var what: String = c.data.get("what", "tactic")
	await g.choices.show_hand(1, func(h: Card) -> bool: return DB.matches(h.data, what), I18n.t("Shuffled away"), c)
	for q: int in [p, 1 - p]:
		var cards: Array = g.P[q].hand.filter(func(h: Card) -> bool: return h != c and DB.matches(h.data, what))
		g.journal.note(I18n.t("P%d shuffles %d cards into the deck") % [q, cards.size()])
		if not cards.is_empty():
			await g.moves.return_to_deck(q, cards)


func ai_wants(g: Game, p: int, c: Card) -> bool:
	var what: String = c.data.get("what", "tactic")
	var mine: int = g.P[p].hand.filter(func(h: Card) -> bool: return h != c and DB.matches(h.data, what)).size()
	return mine == 0 and g.P[1 - p].hand.size() >= 4
