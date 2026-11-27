extends Effect
## Every creature's Retreat Cost is `n` less.


func retreat_cost(_g: Game, src: Dictionary, x: Dictionary) -> void:
	x.n -= int(src.def.n)
