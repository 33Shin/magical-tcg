extends "res://scripts/effects/tactic/draw.gd"
## Discard your hand, then draw `n` cards.


func run(g: Game, p: int, c: Card, target: Card) -> void:
	await g.moves.discard_from_hand(p, g.P[p].hand.duplicate())
	await super(g, p, c, target)


func ai_wants(g: Game, p: int, _c: Card) -> bool:
	return g.P[p].hand.size() <= 3 and g.P[p].deck.size() > 12
