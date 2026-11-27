extends Effect
## Attacks that would do `n` damage or more to this creature do none.


func damage_taken(_g: Game, src: Dictionary, x: Dictionary) -> void:
	if src.host == x.d and int(x.n) >= int(src.def.n):
		x.n = 0
