extends Effect
## This creature's Retreat Cost is `n` less.


func retreat_cost(_g: Game, src: Dictionary, x: Dictionary) -> void:
	if src.host == x.a:
		x.n -= int(src.def.n)
