extends Effect
## Flip a coin. If tails, the attack does nothing.


func power(g: Game, x: Dictionary, _op: Dictionary) -> void:
	x.hit = await g.flip(x.a)


func ai_power(_g: Game, x: Dictionary, _op: Dictionary) -> void:
	x.mult = 0.5
