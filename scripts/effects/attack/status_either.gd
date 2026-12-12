extends Effect
## Flip a coin: the Defender gets status `heads` or status `tails`.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var heads: bool = await g.choices.flip(x.a, {"effect": x.atk.name, "purpose": I18n.t("Condition Check")})
	g.status.afflict(x.d, op.heads if heads else op.tails)
	await g.wait(0.35)


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return 15.0


func flips_after(_op: Dictionary) -> bool:
	return true
