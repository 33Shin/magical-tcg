extends Effect
## At the end of its owner's turn, heal `n` damage from this creature.


func turn_end(g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	if host.owner_id == x.p and g.status.heal(host, int(src.def.n)) > 0:
		await g.wait(0.25)
