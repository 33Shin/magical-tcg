extends Effect
## During the opponent's next turn, no damage or other effects of attacks reach the
## attacker. (Give the step "flip": "heads" to make it depend on a coin.)


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var a: Card = x.a
	g.status.mark(a, "veil")
	g.fx.shockwave(a.position, Color(0.85, 0.95, 1.0), 1.9, 0.5)
	await g.wait(0.3)


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return 12.0
