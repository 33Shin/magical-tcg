extends Effect
## Attacks of this side's creatures of element `elem` (any, if not given) do `n` more
## damage to the Defender.


func attack_bonus(_g: Game, src: Dictionary, x: Dictionary) -> void:
	var a: Card = x.a
	var host: Card = src.host
	if host.owner_id == a.owner_id and src.def.get("elem", a.data.elem) == a.data.elem:
		x.n += int(src.def.n)
