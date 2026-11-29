extends Effect
## `n` more damage for each 10 damage on the Defender.


func power(_g: Game, x: Dictionary, op: Dictionary) -> void:
	var d: Card = x.d
	x.base += int(op.n) * ((d.max_hp - d.hp) / 10)


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
