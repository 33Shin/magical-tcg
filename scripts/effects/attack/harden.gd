extends Effect
## During the opponent's next turn, damage of `n` or less done to the attacker by an
## attack is prevented.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	g.status.mark(a, "harden", int(op.n))
	g.fx.shockwave(a.position, Color(0.75, 0.8, 0.9), 1.5, 0.5)
	await g.wait(0.3)


func ai_score(_g: Game, _x: Dictionary, op: Dictionary) -> float:
	return 0.3 * float(op.n)
