extends Effect
## Attacks of creatures of the Field's element do `n` more damage to the Defender.


func attack_bonus(_g: Game, src: Dictionary, x: Dictionary) -> void:
	var a: Card = x.a
	if src.def.elem == a.data.elem:
		x.n += int(src.def.n)
