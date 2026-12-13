extends Effect
## The opponent flips a coin: on tails they do not draw a card at the start of their next
## turn. With "coin": false there is no coin and the draw is always skipped.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var foe: int = 1 - int(x.p)
	if op.get("coin", true):
		if await g.choices.flip(x.d, {"effect": x.atk.name, "purpose": I18n.t("Draw Check"), "p": foe}):
			return
	g.P[foe]["skip_draw"] = true
	g.journal.note(I18n.t("P%d will not draw a card next turn") % foe)
	g.fx.number(x.d.position + Vector3(0, 0.6, 0), I18n.t("No draw"), Color(0.8, 0.8, 0.85))
	await g.wait(0.35)


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return 6.0


func flips_after(op: Dictionary) -> bool:
	return op.get("coin", true) or op.has("flip")
