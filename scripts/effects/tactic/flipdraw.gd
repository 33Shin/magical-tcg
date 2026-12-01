extends "res://scripts/effects/tactic/draw.gd"
## Flip a coin. If heads, draw `n` cards. If tails, draw 1 card.


func count(g: Game, c: Card) -> int:
	var heads: bool = await g.choices.flip(c)
	return int(c.data.n) if heads else 1
