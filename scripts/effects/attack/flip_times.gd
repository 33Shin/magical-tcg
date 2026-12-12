extends Effect
## Flip `n` coins: `each` more damage per heads. With "n": "attached" it is one coin
## for each Energy card attached to the attacker.


func _coins(x: Dictionary, op: Dictionary) -> int:
	var a: Card = x.a
	return a.attached.size() if str(op.n) == "attached" else int(op.n)


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	# All the coins are flipped at the same time.
	var heads: int = (await g.choices.flips(_coins(x, op), x.a, {"effect": x.atk.name, "purpose": I18n.t("Damage Multiplier ×%d") % int(op.each)})).count(true)
	x.base += heads * int(op.each)


func ai_power(_g: Game, x: Dictionary, op: Dictionary) -> void:
	x.base += float(_coins(x, op)) * float(op.each) * 0.5


func preview(_g: Game, x: Dictionary, op: Dictionary) -> void:
	x.coin = true
	if x.best:
		x.base += _coins(x, op) * int(op.each)
