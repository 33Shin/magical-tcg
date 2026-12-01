extends Effect
## Put up to `n` cards of kind `what` from the discard pile into the hand.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	await g.moves.recover(x.p, op.what, int(op.n))


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	return 6.0 * minf(float(op.n), float(g.rules.grave_cards(x.p, op.what).size()))
