extends Effect
## The attacking player draws `n` cards.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	for i in int(op.n):
		await g.moves.draw_card(x.p)


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return 8.0
