extends Effect
## Damage attacks do to this creature is halved, rounded down to the nearest 10.


func damage_taken(_g: Game, src: Dictionary, x: Dictionary) -> void:
	if src.host == x.d:
		x.n = (int(x.n) / 20) * 10
