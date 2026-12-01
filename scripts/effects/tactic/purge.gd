extends Effect
## Both players show each other their hands, then shuffle every card of kind `what` in their hands into their decks.


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var what: String = c.data.get("what", "tactic")
	await _show_hands(g, c, what)
	for q: int in [p, 1 - p]:
		var cards: Array = g.P[q].hand.filter(func(h: Card) -> bool: return h != c and DB.matches(h.data, what))
		g.journal.note(I18n.t("P%d shuffles %d cards into the deck") % [q, cards.size()])
		if not cards.is_empty():
			await g.moves.return_to_deck(q, cards)


## Both players show their hands first. The person at this screen already sees their
## own, so the opponent's is laid out for them, with the cards about to go marked. The
## window closes by itself, or sooner on Close.
func _show_hands(g: Game, c: Card, what: String) -> void:
	if g.auto:
		return
	var hand: Array = g.P[1].hand.filter(func(h: Card) -> bool: return h != c)
	g.journal.note(I18n.t("P0 looks at the opponent's hand of %d cards") % hand.size())
	if hand.is_empty():
		g.hud.set_hint(I18n.t("The opponent's hand is empty"))
		await g.wait(1.4)
		g.hud.set_hint("")
		return
	var items: Array = hand.map(func(h: Card) -> Dictionary:
		return g.table.tile(h.data, true, I18n.t("Shuffled away") if DB.matches(h.data, what) else ""))
	g.hud.show_cards(I18n.t("The opponent's hand  ·  %d cards") % hand.size(), items, false)
	var timer := g.get_tree().create_timer(3.0 + 0.5 * hand.size())
	while timer.time_left > 0.0 and g.hud.viewing():
		await g.get_tree().process_frame
	if g.hud.viewing():
		g.hud.hide_cards()


func ai_wants(g: Game, p: int, c: Card) -> bool:
	var what: String = c.data.get("what", "tactic")
	var mine: int = g.P[p].hand.filter(func(h: Card) -> bool: return h != c and DB.matches(h.data, what)).size()
	return mine == 0 and g.P[1 - p].hand.size() >= 4
