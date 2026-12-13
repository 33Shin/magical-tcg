extends Effect
## Discard `n` cards (1 if not given) from the hand, then draw `n` cards.


func can_use(g: Game, c: Card, ab: Dictionary) -> bool:
	var p := c.owner_id
	return g.P[p].hand.size() >= int(ab.get("n", 1)) and not g.P[p].deck.is_empty()


## Trade a card the AI has no use for: a second-stage card of a line it has not got, or
## Energy it has plenty of; not while the deck runs low.
func ai_use(g: Game, c: Card, ab: Dictionary) -> bool:
	var p := c.owner_id
	var hand: Array = g.P[p].hand
	if hand.size() < int(ab.get("n", 1)) or g.P[p].deck.size() < 8:
		return false
	var names: Array = g.rules.creatures(p).map(func(u: Card) -> String: return DB.species_of(u.data))
	var energy: int = hand.filter(func(h: Card) -> bool: return h.data.type == "energy").size()
	for h: Card in hand:
		if h.data.type == "unit" and int(h.data.stage) > 0 and not names.has(DB.evolves_species(h.data)) and not hand.any(func(k: Card) -> bool: return DB.species_of(k.data) == DB.evolves_species(h.data)):
			return true
	return energy >= 3


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	var p := c.owner_id
	var n := int(ab.get("n", 1))
	var gone: Array = await g.choices.pick_hand(p, n, I18n.t("Choose a card to discard"))
	if gone.size() < n:
		return
	await g.moves.discard_from_hand(p, gone)
	for i in n:
		await g.moves.draw_card(p)
