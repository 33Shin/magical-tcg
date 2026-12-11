extends Effect
## Trade a creature card in your hand for a creature card from your deck: the one from
## the hand is shuffled into the deck, the one chosen from the deck goes to the hand.
## Both cards are shown to the other player. It does not ask for a creature in the deck,
## which the player cannot know of; the one traded in is there to be found anyway.


func _units(g: Game, p: int, c: Card) -> Array:
	return g.P[p].hand.filter(func(h: Card) -> bool: return h != c and h.data.type == "unit")


func can_play(g: Game, p: int, c: Card) -> bool:
	return not _units(g, p, c).is_empty()


func run(g: Game, p: int, _c: Card, _target: Card) -> void:
	var give := await g.choices.pick_hand(p, 1, I18n.t("Choose a creature card to trade away"), "unit")
	if give.is_empty():
		return
	var out: Card = give[0]
	g.journal.note(I18n.t("P%d trades %s into the deck") % [p, out.data.name])
	# Held up in the middle of the screen for both players, then into the deck.
	await g.moves.return_to_deck(p, give, false)
	# The deck is shuffled once, after the card is taken from it.
	if g.rules.deck_has(p, "unit"):
		await g.moves.search_deck(p, "unit")
	else:
		g.rules.mix(g.P[p].deck)
		await g.table.shuffle_anim(p)


## When the hand holds an Evolution with nothing in play to put it on.
func ai_wants(g: Game, p: int, c: Card) -> bool:
	if not g.rules.deck_has(p, "unit"):
		return false
	var names: Array = g.rules.creatures(p).map(func(u: Card) -> String: return DB.species(u.data.name))
	return _units(g, p, c).any(func(h: Card) -> bool:
		return int(h.data.stage) > 0 and not names.has(DB.species(h.data.evolves)))
