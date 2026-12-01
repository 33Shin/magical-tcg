extends Effect
## Unless the attack knocked the Defender out, the Defender and every card attached to
## it go back to the opponent's hand.


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var d: Card = x.d
	var q := d.owner_id
	if g.over or d.hp <= 0 or d.marks.has("veil") or not g.rules.creatures(q).has(d):
		return
	g.fx.shockwave(d.position, Color(0.85, 0.9, 1.0), 2.0, 0.5)
	await g.moves.scoop(d, "hand_all")
	if g.rules.creatures(q).is_empty() and not g.over:
		g.end_game(1 - q, I18n.t("The opponent has no creatures left in play.") if q == 1 else I18n.t("You have no creatures left in play."))


func ai_score(g: Game, x: Dictionary, _op: Dictionary) -> float:
	var d: Card = x.d
	if float(x.est) >= d.hp:
		return 0.0
	# Sending away a creature that was built up costs the opponent the most.
	return 6.0 + 4.0 * float(d.attached.size() + d.under.size())
