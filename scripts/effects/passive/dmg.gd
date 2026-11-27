extends Effect
## This creature's attacks do `n` more damage to the Defender.


func attack_bonus(_g: Game, src: Dictionary, x: Dictionary) -> void:
	if src.host == x.a:
		x.n += int(src.def.n)
