extends Effect
## Flip a coin. If tails, the attack does nothing.


func power(g: Game, x: Dictionary, _op: Dictionary) -> void:
	x.hit = await g.choices.flip(x.a, {"effect": x.atk.name, "purpose": I18n.t("Attack Check")})


func ai_power(_g: Game, x: Dictionary, _op: Dictionary) -> void:
	x.mult = 0.5


func preview(_g: Game, x: Dictionary, _op: Dictionary) -> void:
	x.coin = true
	if not x.best:
		x.hit = false
