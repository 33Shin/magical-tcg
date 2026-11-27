extends Effect
## Put up to `n` cards of kind `what` from the discard pile into the hand.


func can_play(g: Game, p: int, c: Card) -> bool:
	return not g.grave_cards(p, c.data.what).is_empty()


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	await g.recover(p, c.data.what, int(c.data.n))
