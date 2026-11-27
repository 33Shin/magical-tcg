extends Effect
## The opponent shuffles every creature card in their hand into their deck, then takes
## that many creature cards at random from the deck into their hand and shuffles.


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var q: int = 1 - int(x.p)
	var pl: Dictionary = g.P[q]
	var units: Array = pl.hand.filter(func(h: Card) -> bool: return h.data.type == "unit")
	var n := units.size()
	if n == 0 or g.over:
		return
	g.note("P%d shuffles %d creature cards from the hand into the deck" % [q, n])
	await g.return_to_deck(q, units)
	var deck: Array = pl.deck
	for i in n:
		var idx: Array = range(deck.size()).filter(func(k: int) -> bool: return deck[k].type == "unit")
		if idx.is_empty():
			break
		var at: int = idx.pick_random()
		var d: Dictionary = deck[at]
		deck.remove_at(at)
		var c := g.make_card(d, q)
		c.snap(g.deck_top(q), Card.FLAT_DOWN, Game.PILE_S)
		g.update_deck(q)
		g.sfx("draw", -5.0, 0.8)
		await g._into_hand(q, c, false, -1.0)
	deck.shuffle()
	await g.shuffle_anim(q)


func ai_score(g: Game, x: Dictionary, _op: Dictionary) -> float:
	return 4.0 if g.P[1 - int(x.p)].hand.size() >= 3 else 0.0
