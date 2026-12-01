extends Effect
## Put from 1 to `max` (chosen at random) basic Energy cards of element `elem` from the
## deck into the hand, then shuffle the deck. Meant for an "enter" ability.


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	var p := c.owner_id
	var deck: Array = g.P[p].deck
	var n := g.rng.randi_range(1, int(ab.get("max", 4)))
	var got: Array = []
	for i in n:
		var at := -1
		for k in deck.size():
			if DB.matches(deck[k], "energy") and deck[k].elem == ab.elem:
				at = k
				break
		if at < 0:
			break
		got.append(g.moves.take_from_deck(p, at))
	g.journal.note(I18n.t("P%d takes %d %s Crystal(s) from the deck (of %d rolled)") % [p, got.size(), I18n.t(DB.elem_name(ab.elem)), n])
	await g.choices.reveal_to_hand(p, got)
	g.rules.mix(deck)
	await g.table.shuffle_anim(p)
