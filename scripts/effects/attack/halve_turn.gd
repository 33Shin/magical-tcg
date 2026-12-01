extends Effect
## During the opponent's next turn, attacks do only half their damage to the attacker
## (after Weakness and Resistance, rounded down to the nearest 10).


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var a: Card = x.a
	g.status.mark(a, "halve")
	g.fx.shockwave(a.position, Color(0.8, 0.9, 1.0), 1.6, 0.5)
	await g.wait(0.3)


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return 8.0
