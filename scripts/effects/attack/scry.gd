extends Effect
## Look at the top `n` cards of your deck (the opponent's with "who": "foe") and put
## them back in any order.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	await g.scry(x.p, 1 - int(x.p) if op.get("who", "own") == "foe" else int(x.p), int(op.n))


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return 5.0
