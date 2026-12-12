extends Effect
## Flip a coin until tails: `each` more damage for every heads.


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	var heads := 0
	while heads < 20 and (await g.choices.flips(1, x.a, {"effect": x.atk.name, "purpose": I18n.t("Damage Multiplier ×%d") % int(op.each)}, [I18n.t("Flip %d") % (heads + 1)]))[0]:
		heads += 1
	x.base += heads * int(op.each)


func ai_power(_g: Game, x: Dictionary, op: Dictionary) -> void:
	x.base += float(op.each)


func preview(_g: Game, x: Dictionary, _op: Dictionary) -> void:
	x.coin = true
	# Heads after heads: there is no most it can do.
	if x.best:
		x.open = true
