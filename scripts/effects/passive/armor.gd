extends Effect
## Attacks do `n` less damage to this creature.


func damage_taken(_g: Game, src: Dictionary, x: Dictionary) -> void:
	if src.host == x.d:
		x.n -= int(src.def.n)
