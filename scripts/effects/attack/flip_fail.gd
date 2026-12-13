extends Effect
## Flip a coin. If tails, the attack does nothing. With `n` it flips that many coins at
## once, and the attack does nothing if any of them is tails.


func _coins(op: Dictionary) -> int:
	return maxi(int(op.get("n", 1)), 1)


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	var res: Array = await g.choices.flips(_coins(op), x.a, {"effect": x.atk.name, "purpose": I18n.t("Attack Check")})
	x.hit = not res.has(false)


func ai_power(_g: Game, x: Dictionary, op: Dictionary) -> void:
	x.mult = float(x.get("mult", 1.0)) * pow(0.5, _coins(op))


func preview(_g: Game, x: Dictionary, _op: Dictionary) -> void:
	x.coin = true
	if not x.best:
		x.hit = false
