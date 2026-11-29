extends Effect
## `n` less damage for each 10 damage on the attacker.


func power(_g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	x.base = maxi(int(x.base) - int(op.n) * ((a.max_hp - a.hp) / 10), 0)


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
