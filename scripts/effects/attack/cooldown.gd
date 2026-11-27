extends Effect
## The attacker cannot use this attack during its next turn.


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var a: Card = x.a
	g.mark(a, "spent", g.attacks_of(a).find(x.atk), int(x.p), 1)


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return -4.0
