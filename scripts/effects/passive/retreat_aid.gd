extends Effect
## While this creature is on the Bench, its owner's Active's Retreat Cost is `n` less.


func retreat_cost(_g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	if host.owner_id == x.p and host != x.a:
		x.n -= int(src.def.n)
