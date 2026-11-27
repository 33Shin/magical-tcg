extends Effect
## Put from 1 to `max` (chosen at random) basic Energy cards of element `elem` from the
## deck into the hand, then shuffle the deck. Meant for an "enter" ability.


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	var p := c.owner_id
	var deck: Array = g.P[p].deck
	var n := g.rng.randi_range(1, int(ab.get("max", 4)))
	var got := 0
	for i in n:
		var at := -1
		for k in deck.size():
			if DB.matches(deck[k], "energy") and deck[k].elem == ab.elem:
				at = k
				break
		if at < 0:
			break
		var d: Dictionary = deck[at]
		deck.remove_at(at)
		var e := g.make_card(d, p)
		e.snap(g.deck_top(p), Card.FLAT_DOWN, Game.PILE_S)
		g.update_deck(p)
		g.sfx("draw", -5.0, 0.8)
		await g._into_hand(p, e, false, -1.0)
		got += 1
	g.note("P%d takes %d %s Energy from the deck (of %d rolled)" % [p, got, ab.elem, n])
	g.mix(deck)
	await g.shuffle_anim(p)
