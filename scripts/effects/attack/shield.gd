extends Effect
## Attacks do no damage to the attacker during the opponent's next turn.


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var a: Card = x.a
	a.shield = true
	Sfx.play("shield_up")
	g.status.update_status(a)
	g.fx.shockwave(a.position, Color(0.7, 0.9, 1.0), 1.8, 0.5)
	await g.wait(0.3)


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return 10.0
