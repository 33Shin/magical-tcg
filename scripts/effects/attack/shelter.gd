extends Effect
## During the opponent's next turn, the attacking player's creatures of element `elem`
## (the attacker's own if none is given) that have damage on them have no Weakness.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	var el: String = op.get("elem", a.data.elem)
	g.P[x.p]["shelter"] = el
	g.journal.note(I18n.t("P%d's hurt %s creatures have no Weakness until the end of the next turn") % [int(x.p), I18n.t(DB.elem_name(el))])
	g.fx.shockwave(a.position, DB.col(el), 1.8, 0.5)
	await g.wait(0.3)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var a: Card = x.a
	var el: String = op.get("elem", a.data.elem)
	var foe: Card = g.P[1 - int(x.p)].active
	if foe == null:
		return 0.0
	# Worth something if the opposing Vanguard is of the element they are weak to.
	var weak := g.rules.creatures(x.p).filter(func(u: Card) -> bool: return u.data.elem == el and DB.weak_of(u.data) == foe.data.elem)
	return 6.0 if not weak.is_empty() else 1.0
