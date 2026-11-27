extends Effect
## The opponent plays with their hand face up.


func shows_hand(_g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	if host != null and host.owner_id != int(x.p):
		x.ok = true
