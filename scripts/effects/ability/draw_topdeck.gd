extends Effect
## Draw a card, then put a card from the hand on top of the deck (a person chooses it;
## the AI the one it can best do without).


func can_use(g: Game, c: Card, _ab: Dictionary) -> bool:
	return not g.P[c.owner_id].deck.is_empty()


## It trades the worst card in the hand for a better one now, at the cost of the next
## draw: worth it while the deck is not running low.
func ai_use(g: Game, c: Card, _ab: Dictionary) -> bool:
	return g.P[c.owner_id].deck.size() > 5 and g.P[c.owner_id].hand.size() >= 2


func use(g: Game, c: Card, _ab: Dictionary, _target: Card) -> void:
	var p := c.owner_id
	var pl: Dictionary = g.P[p]
	if pl.deck.is_empty():
		return
	await g.moves.draw_card(p)
	if pl.hand.is_empty():
		return
	var back: Array = await g.choices.pick_hand(p, 1, I18n.t("Choose a card to put on top of your deck"))
	if back.is_empty():
		back = [pl.hand[-1]]
	var h: Card = back[0]
	pl.hand.erase(h)
	g.table.printed(h)
	pl.deck.append(Foils.tagged(h.data, h.finish))
	h.zone = "deck"
	h.set_glow(Color.WHITE, 0.0)
	h.flying = true
	g.journal.note(I18n.t("P%d puts a card from the hand on top of the deck") % p)
	h.move(g.rules.deck_top(p), Card.FLAT_DOWN, Game.PILE_S, 0.35, Vector3(0, 1.5, 0), Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
	Sfx.play("return_to_deck")
	g.get_tree().create_timer(0.4).timeout.connect(h.queue_free)
	await g.wait(0.45)
	g.table.update_deck(p)
	g.table.layout_hand(p, 0.25)
