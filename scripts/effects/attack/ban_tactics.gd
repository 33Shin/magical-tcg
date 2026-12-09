extends Effect
## The opponent cannot play tactic cards (of either kind) during their next turn.


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var q: int = 1 - int(x.p)
	g.P[q].tactic_ban = true
	g.journal.note(I18n.t("P%d cannot play Tactics next turn") % q)
	var d: Card = x.d
	if d != null:
		Sfx.play("tactics_banned")
		g.fx.number(d.position + Vector3(0, 0.6, 0), I18n.t("No Tactics"), Color(0.8, 0.8, 0.9))
	await g.wait(0.4)


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return 7.0
