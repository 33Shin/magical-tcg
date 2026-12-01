extends Effect
## Look at the top `n` cards of your deck (the opponent's with "who": "foe") and put
## them back in any order.


func can_play(g: Game, p: int, c: Card) -> bool:
	return g.P[1 - p if c.data.get("who", "own") == "foe" else p].deck.size() > 1


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	await g.moves.scry(p, 1 - p if c.data.get("who", "own") == "foe" else p, int(c.data.n))
