extends Effect
## Every Energy attached to this creature counts as element `elem`.


func energy_pool(_g: Game, src: Dictionary, x: Dictionary) -> void:
	if src.host == x.c:
		var pool: Array = x.pool
		for i in pool.size():
			pool[i] = src.def.elem
