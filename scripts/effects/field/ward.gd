extends Effect
## Attacks do `n` less damage to creatures of the Field's element.


func damage_taken(_g: Game, src: Dictionary, x: Dictionary) -> void:
	var d: Card = x.d
	if d.data.elem == src.def.elem:
		x.n -= int(src.def.n)
