extends Effect
## Discard the top `n` cards of the attacker's own deck; those that are basic Energy of
## element `elem` (any basic Energy if not given) are then put into the hand.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var p: int = x.p
	var el: String = op.get("elem", "")
	var deck: Array = g.P[p].deck
	var keep: Array = []
	for i in mini(int(op.n), deck.size()):
		var d: Dictionary = deck.pop_back()
		var c := g.rules.make_card(d, p)
		c.snap(g.rules.deck_top(p), Card.FLAT_DOWN, Game.PILE_S)
		g.table.update_deck(p)
		g.journal.note(I18n.t("P%d's %s is discarded from the deck") % [p, d.name], d)
		Sfx.play("mill")
		g.moves.to_grave(c)
		if DB.matches(d, "energy") and (el == "" or str(d.get("elem", "")) == el):
			keep.append(c)
		await g.wait(0.3)
	await g.wait(0.4)
	if keep.is_empty():
		return
	for c: Card in keep:
		g.P[p].grave.erase(c)
	g.moves.restack_grave(p)
	for c: Card in keep:
		g.journal.note(I18n.t("P%d takes %s into the hand") % [p, c.data.name], c)
	await g.choices.reveal_to_hand(p, keep)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	# Thinning the deck costs cards; finding Energy pays it back.
	return 2.0 if g.P[int(x.p)].deck.size() > int(op.n) * 3 else -10.0
