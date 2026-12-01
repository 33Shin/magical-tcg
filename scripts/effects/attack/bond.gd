extends Effect
## If an attack knocks the attacker out during the opponent's next turn, the creature
## that did it is knocked out too.


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var a: Card = x.a
	g.status.mark(a, "bond")
	g.fx.shockwave(a.position, DB.col(a.data.elem), 1.7, 0.5)
	await g.wait(0.3)


func ai_score(_g: Game, x: Dictionary, _op: Dictionary) -> float:
	var a: Card = x.a
	return 25.0 if a.hp <= 30 else 4.0
