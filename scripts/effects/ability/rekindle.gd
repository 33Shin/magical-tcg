extends Effect
## Attach a basic Energy of element `elem` from the discard pile to this creature.


func _find(g: Game, c: Card, ab: Dictionary) -> Card:
	for e: Card in g.P[c.owner_id].grave:
		if DB.matches(e.data, "energy") and e.data.elem == ab.elem:
			return e
	return null


func can_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return _find(g, c, ab) != null


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	var e := _find(g, c, ab)
	if e != null:
		await g.moves.attach_from_grave(e, c)
