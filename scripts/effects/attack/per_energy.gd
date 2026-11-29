extends Effect
## `n` more damage for each Energy attached to the attacker.


func power(_g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	x.base += int(op.n) * a.attached.size()


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
