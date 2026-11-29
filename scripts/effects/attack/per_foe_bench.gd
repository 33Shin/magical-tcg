extends Effect
## `n` more damage for each of the opponent's Benched creatures.


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	x.base += int(op.n) * g.P[1 - int(x.p)].bench.size()


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
