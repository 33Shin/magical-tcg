extends Effect
## Discard `n` Energy from the Defender.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var d: Card = x.d
	if d.hp > 0 and not d.marks.has("veil"):
		await g.moves.discard_energy(d, int(op.n), "", x.p)
		await g.wait(0.3)


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return 8.0
