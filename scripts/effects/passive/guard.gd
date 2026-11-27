extends Effect
## Its owner's Benched creatures take no damage from attacks and tactics.


func guards_bench(_g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	if host.owner_id == x.p:
		x.ok = true
