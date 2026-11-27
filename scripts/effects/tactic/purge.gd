extends Effect
## Both players shuffle every card of kind `what` in their hands into their decks.


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var what: String = c.data.get("what", "tactic")
	for q: int in [p, 1 - p]:
		var cards: Array = g.P[q].hand.filter(func(h: Card) -> bool: return h != c and DB.matches(h.data, what))
		g.note("P%d shuffles %d cards into the deck" % [q, cards.size()])
		if not cards.is_empty():
			await g.return_to_deck(q, cards)


func ai_wants(g: Game, p: int, c: Card) -> bool:
	var what: String = c.data.get("what", "tactic")
	var mine: int = g.P[p].hand.filter(func(h: Card) -> bool: return h != c and DB.matches(h.data, what)).size()
	return mine == 0 and g.P[1 - p].hand.size() >= 4
