extends Effect
## `n` more damage for each creature called `name` its owner has in play.


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	var who: String = op.name
	x.base += int(op.n) * g.rules.creatures(x.p).filter(func(u: Card) -> bool: return u.data.name == who).size()


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
