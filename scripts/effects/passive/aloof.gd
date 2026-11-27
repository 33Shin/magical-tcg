extends Effect
## Attacks of evolved creatures do no damage to this creature.


func damage_taken(_g: Game, src: Dictionary, x: Dictionary) -> void:
	var a: Card = x.a
	if src.host == x.d and not a.under.is_empty():
		x.n = 0
