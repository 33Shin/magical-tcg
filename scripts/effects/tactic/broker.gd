extends Effect
## Trade a creature card in your hand for a creature card from your deck: the one from
## the hand is shuffled into the deck, the one chosen from the deck goes to the hand.
## Both cards are shown to the other player.


func _units(g: Game, p: int, c: Card) -> Array:
	return g.P[p].hand.filter(func(h: Card) -> bool: return h != c and h.data.type == "unit")


func can_play(g: Game, p: int, c: Card) -> bool:
	return not _units(g, p, c).is_empty() and g.deck_has(p, "unit")


func run(g: Game, p: int, _c: Card, _target: Card) -> void:
	var give := await g.pick_hand(p, 1, "Choose a creature card to trade away", "unit")
	if give.is_empty():
		return
	var out: Card = give[0]
	g.note("P%d trades %s into the deck" % [p, out.data.name])
	# Held up in the middle of the screen for both players, then into the deck.
	g.P[p].hand.erase(out)
	g.layout_hand(p, 0.25)
	await g.show_card(out)
	await g.return_to_deck(p, give, false)
	# Only the look of a shuffle: the deck is mixed once, after the search.
	await g.shuffle_anim(p)
	if g.deck_has(p, "unit"):
		await g.search_deck(p, "unit", true, false)


## When the hand holds an Evolution with nothing in play to put it on.
func ai_wants(g: Game, p: int, c: Card) -> bool:
	var names: Array = g.creatures(p).map(func(u: Card) -> String: return DB.species(u.data.name))
	return _units(g, p, c).any(func(h: Card) -> bool:
		return int(h.data.stage) > 0 and not names.has(DB.species(h.data.evolves)))
