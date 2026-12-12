extends Effect
## The opponent shuffles every creature card in their hand into their deck, then takes
## that many creature cards at random from the deck into their hand and shuffles. The
## hand is shown to the attacker first, even with no creature in it, so the pick can be
## checked.


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var q: int = 1 - int(x.p)
	var pl: Dictionary = g.P[q]
	if g.over:
		return
	var is_unit := func(h: Card) -> bool: return h.data.type == "unit"
	await g.choices.show_hand(q, is_unit, I18n.t("Shuffled away"))
	var units: Array = pl.hand.filter(is_unit)
	var n := units.size()
	if n == 0:
		return
	g.journal.note(I18n.t("P%d shuffles %d creature cards from the hand into the deck") % [q, n])
	await g.moves.return_to_deck(q, units)
	var deck: Array = pl.deck
	var got: Array = []
	for i in n:
		var idx: Array = range(deck.size()).filter(func(k: int) -> bool: return deck[k].type == "unit")
		if idx.is_empty():
			break
		got.append(g.moves.take_from_deck(q, g.rules.any_of(idx)))
	await g.choices.reveal_to_hand(q, got)
	g.rules.mix(deck)
	await g.table.shuffle_anim(q)


func ai_score(g: Game, x: Dictionary, _op: Dictionary) -> float:
	return 4.0 if g.P[1 - int(x.p)].hand.size() >= 3 else 0.0
