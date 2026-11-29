extends Effect
## The attack does `n` more damage. Useful inside `either`: heads adds damage, tails
## does something else.


func power(_g: Game, x: Dictionary, op: Dictionary) -> void:
	x.base = int(x.base) + int(op.n)


func ai_power(_g: Game, x: Dictionary, op: Dictionary) -> void:
	x.base = float(x.base) + float(op.n)


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
