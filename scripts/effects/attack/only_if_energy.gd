extends Effect
## The attack cannot be used unless a Crystal of element `elem` is bound to the
## attacker (and does nothing if it is copied by one that has none).


func _has(a: Card, op: Dictionary) -> bool:
	var el: String = op.get("elem", "")
	return a.attached.any(func(e: Card) -> bool: return el == "" or e.data.elem == el)


func usable(_g: Game, _p: int, a: Card, op: Dictionary) -> bool:
	return _has(a, op)


func power(_g: Game, x: Dictionary, op: Dictionary) -> void:
	if not _has(x.a, op):
		x.hit = false


func ai_power(_g: Game, x: Dictionary, op: Dictionary) -> void:
	if not _has(x.a, op):
		x.base = 0.0


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
