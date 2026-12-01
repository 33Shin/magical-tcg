extends Effect
## Between turns, heal `n` damage from each Active creature of the Field's element.


func turn_end(g: Game, src: Dictionary, _x: Dictionary) -> void:
	for q: int in g.seats():
		var a: Card = g.P[q].active
		if a != null and a.data.elem == src.def.elem and g.status.heal(a, int(src.def.n)) > 0:
			await g.wait(0.25)
