extends Effect
## The Retreat Cost of creatures of the Field's element is `n` less.


func retreat_cost(_g: Game, src: Dictionary, x: Dictionary) -> void:
	var a: Card = x.a
	if a.data.elem == src.def.elem:
		x.n -= int(src.def.n)
