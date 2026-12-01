extends Effect
## Put a card of kind `what` from your discard pile on top of your deck. (Give the card
## "flip": true to make it depend on a coin.)


func can_play(g: Game, p: int, c: Card) -> bool:
	return not g.rules.grave_cards(p, c.data.get("what", "any")).is_empty()


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var opts := g.rules.grave_cards(p, c.data.get("what", "any"))
	if opts.is_empty():
		return
	var pick: Card = opts[-1]
	if g.human(p) and opts.size() > 1:
		var i: int = await g.choices.choose_card(I18n.t("Your Ashes  ·  choose a card for the top of your deck"), opts.map(func(u: Card) -> Dictionary: return g.table.tile(u.data)))
		if i >= 0 and i < opts.size():
			pick = opts[i]
	g.journal.note(I18n.t("P%d puts %s on top of the deck") % [p, pick.data.name])
	await g.moves.return_to_deck(p, [pick], false)
