extends Effect
## During the opponent's next turn, attacks do `n` less damage to the attacker.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	g.status.mark(a, "brace", int(op.n))
	g.fx.shockwave(a.position, Color(0.7, 0.9, 1.0), 1.5, 0.5)
	await g.wait(0.3)


func ai_score(_g: Game, _x: Dictionary, op: Dictionary) -> float:
	return 0.4 * float(op.n)
