extends Effect
## Look at the top `n` cards of your deck (the opponent's with "who": "foe") and put
## them back in any order.


func can_use(g: Game, c: Card, ab: Dictionary) -> bool:
	var q: int = 1 - c.owner_id if ab.get("who", "own") == "foe" else c.owner_id
	return g.P[q].deck.size() > 1


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	await g.moves.scry(c.owner_id, 1 - c.owner_id if ab.get("who", "own") == "foe" else c.owner_id, int(ab.n))
