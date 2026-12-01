extends Effect
## Attacks of creatures of the Field's element do `n` more damage to a Defender that
## has a Special Condition.


func attack_bonus(g: Game, src: Dictionary, x: Dictionary) -> void:
	var a: Card = x.a
	var d: Card = g.P[1 - a.owner_id].active
	if a.data.elem == src.def.elem and d != null and not g.status.status_list(d).is_empty():
		x.n += int(src.def.n)
