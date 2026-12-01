extends Effect
## Draw `n` cards.


func can_use(g: Game, c: Card, _ab: Dictionary) -> bool:
	return not g.P[c.owner_id].deck.is_empty()


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	for i in int(ab.n):
		await g.moves.draw_card(c.owner_id)
