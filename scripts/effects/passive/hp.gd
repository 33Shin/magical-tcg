extends Effect
## This creature has `n` more HP.


func equipped(_g: Game, host: Card, n: int, fresh: bool) -> void:
	host.max_hp += n
	if fresh:
		host.hp += n
		host.refresh_stats()
