extends Effect
## Does damage equal to half the Defender's remaining HP, rounded up to the next 10.


func power(_g: Game, x: Dictionary, _op: Dictionary) -> void:
	var d: Card = x.d
	x.base = ceili(d.hp / 20.0) * 10


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
