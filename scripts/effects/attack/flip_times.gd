extends Effect
## Flip `n` coins: `each` more damage per heads. With "n": "attached" it is one coin
## for each Energy card attached to the attacker.


func _coins(x: Dictionary, op: Dictionary) -> int:
	var a: Card = x.a
	return a.attached.size() if str(op.n) == "attached" else int(op.n)


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	var heads := 0
	for i in _coins(x, op):
		if await g.flip(x.a):
			heads += 1
	x.base += heads * int(op.each)


func ai_power(_g: Game, x: Dictionary, op: Dictionary) -> void:
	x.base += float(_coins(x, op)) * float(op.each) * 0.5
