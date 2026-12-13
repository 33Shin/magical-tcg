extends Effect
## `n` cards (1 by default) of kind `what` (Tactics by default) picked at random from
## the opponent's hand are shown and shuffled into their deck. (Give the step "flip":
## "heads" to make it depend on a coin.)


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var q: int = 1 - int(x.p)
	var what: String = op.get("what", "tactic")
	var pool: Array = g.P[q].hand.filter(func(h: Card) -> bool: return DB.matches(h.data, what))
	if pool.is_empty():
		g.journal.note(I18n.t("P%d has no such card in hand") % q)
		return
	var gone: Array = []
	for i in mini(int(op.get("n", 1)), pool.size()):
		var c: Card = g.rules.any_of(pool)
		pool.erase(c)
		gone.append(c)
	for c: Card in gone:
		g.journal.note(I18n.t("%s is shuffled from P%d's hand into the deck") % [c.data.name, q], c)
	await g.moves.return_to_deck(q, gone)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	return 4.0 * float(mini(int(op.get("n", 1)), g.P[1 - int(x.p)].hand.size()))
