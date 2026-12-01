extends Effect
## This attack cannot be used again for as long as the attacker stays in play, whether
## or not it worked and even if the attacker goes to the Bench and comes back.


func power(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var a: Card = x.a
	var i := g.rules.attacks_of(a).find(x.atk)
	if i >= 0 and not a.locked.has(i):
		a.locked.append(i)
