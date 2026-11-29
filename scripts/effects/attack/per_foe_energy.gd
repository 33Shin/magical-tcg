extends Effect
## `n` more damage for each Energy attached to the Defender.


func power(_g: Game, x: Dictionary, op: Dictionary) -> void:
	var d: Card = x.d
	x.base += int(op.n) * d.attached.size()


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
