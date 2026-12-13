extends Effect
## Shuffle the opponent's deck (the attacker's own with "who": "self").


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var q: int = int(x.p) if op.get("who", "foe") == "self" else 1 - int(x.p)
	if g.P[q].deck.size() < 2:
		return
	g.journal.note(I18n.t("P%d's deck is shuffled") % q)
	g.rules.mix(g.P[q].deck)
	await g.table.shuffle_anim(q)


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return 1.0
