extends Effect
## Look at the opponent's hand. If it holds a card of kind `what` (a Tactic by default),
## choose one of them: the opponent shuffles it into their deck, shown to both players.


func can_play(g: Game, p: int, _c: Card) -> bool:
	return not g.P[1 - p].hand.is_empty()


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var q := 1 - p
	var what: String = c.data.get("what", "tactic")
	var hand: Array = g.P[q].hand.duplicate()
	var ok := func(h: Card) -> bool: return DB.matches(h.data, what)
	var opts: Array = hand.filter(ok)
	g.journal.note(I18n.t("P%d looks at P%d's hand of %d cards") % [p, q, hand.size()])
	var pick: Card = null
	if g.human(p):
		var items: Array = hand.map(func(h: Card) -> Dictionary: return g.table.tile(h, ok.call(h)))
		if opts.is_empty():
			await g.choices.look_through(I18n.t("The opponent's hand  ·  %d cards") % hand.size(), items, I18n.t("The opponent holds no %s. Look at the hand, then press Done.") % I18n.t(GameMoves.WHAT_NAME.get(what, "a card")))
		else:
			var k: int = await g.choices.choose_card(I18n.t("The opponent's hand  ·  choose %s to shuffle into their deck") % I18n.t(GameMoves.WHAT_NAME.get(what, "a card")), items, true)
			if k >= 0 and k < hand.size() and ok.call(hand[k]):
				pick = hand[k]
			else:
				pick = opts[0]
	elif not opts.is_empty():
		pick = _ai_pick(opts)
	if pick == null:
		g.journal.note(I18n.t("P%d holds no %s") % [q, I18n.t(GameMoves.WHAT_NAME.get(what, "a card"))])
		await g.wait(0.4)
		return
	g.journal.note(I18n.t("P%d shuffles %s into the deck") % [q, pick.data.name], pick)
	await g.moves.return_to_deck(q, [pick])


## AI: a Divine Tactic first (the strongest kind), else the first.
func _ai_pick(opts: Array) -> Card:
	for h: Card in opts:
		if h.data.get("kind", "") == "divine":
			return h
	return opts[0]


func ai_wants(g: Game, p: int, _c: Card) -> bool:
	return g.P[1 - p].hand.size() >= 3
