extends Effect
## While this creature is on the Bench, attacks do `n` less damage to its owner's Active.


func damage_taken(g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	var d: Card = x.d
	if host != d and host.owner_id == d.owner_id and g.P[d.owner_id].active == d:
		x.n -= int(src.def.n)
