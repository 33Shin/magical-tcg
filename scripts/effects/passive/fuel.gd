extends Effect
## Basic Energy of element `elem` that its owner attaches from the hand to one of
## their creatures of that element does not use up the turn's Energy attachment, so
## any number of them can be attached in a turn.


func free_energy(_g: Game, src: Dictionary, x: Dictionary) -> void:
	var e: Card = x.e
	var t: Card = x.t
	var elem: String = src.def.elem
	if src.host != null and src.host.owner_id == x.p and DB.matches(e.data, "energy") and e.data.elem == elem and t.data.elem == elem:
		x.ok = true
