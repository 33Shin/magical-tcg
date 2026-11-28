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
	var shown: Array = [(give[0] as Card).data]
	g.note("P%d trades %s into the deck" % [p, (give[0] as Card).data.name])
	await g.return_to_deck(p, give, false)
	if g.deck_has(p, "unit"):
		var d: Dictionary = await g.search_deck(p, "unit")
		if not d.is_empty():
			shown.append(d)
	if not g.mine(p):
		await g.reveal("The opponent trades the first card for the second", shown)


## When the hand holds an Evolution with nothing in play to put it on.
func ai_wants(g: Game, p: int, c: Card) -> bool:
	var names: Array = g.creatures(p).map(func(u: Card) -> String: return DB.species(u.data.name))
	return _units(g, p, c).any(func(h: Card) -> bool:
		return int(h.data.stage) > 0 and not names.has(DB.species(h.data.evolves)))
