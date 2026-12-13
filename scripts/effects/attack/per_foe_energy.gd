extends Effect
## `n` more damage for each Energy attached to the Defender. With "who": "all" the
## Energy on every one of the opponent's creatures counts; with `elem` only Energy
## cards of that element.


func _count(g: Game, x: Dictionary, op: Dictionary) -> int:
	var d: Card = x.d
	var on: Array = g.rules.creatures(d.owner_id) if op.get("who", "defender") == "all" else [d]
	var el: String = op.get("elem", "")
	var k := 0
	for u: Card in on:
		for e: Card in u.attached:
			if el == "" or e.data.elem == el:
				k += 1
	return k


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	x.base += int(op.n) * _count(g, x, op)


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	power(g, x, op)
