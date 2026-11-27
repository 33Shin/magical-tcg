extends Effect
## No Evolution cards can be played while this creature is in play.


func can_evolve(_g: Game, _src: Dictionary, x: Dictionary) -> void:
	x.ok = false
