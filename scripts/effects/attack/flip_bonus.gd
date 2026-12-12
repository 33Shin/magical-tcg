extends Effect
## Flip a coin. If heads, `n` more damage.


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	if await g.choices.flip(x.a, {"effect": x.atk.name, "purpose": I18n.t("Damage Bonus")}):
		x.base += int(op.n)


func ai_power(_g: Game, x: Dictionary, op: Dictionary) -> void:
	x.base += float(op.n) * 0.5


func preview(_g: Game, x: Dictionary, op: Dictionary) -> void:
	x.coin = true
	if x.best:
		x.base += int(op.n)
