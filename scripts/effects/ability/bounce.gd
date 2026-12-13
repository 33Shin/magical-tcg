extends Effect
## Choose one of the opponent's creatures: it and every card on it go back to its
## owner's hand. If that leaves the opponent with no creature in play, they lose. Fits an
## "enter" ability (the creature is chosen when the card comes into play).


func needs_target() -> bool:
	return true


func targets(g: Game, c: Card, _ab: Dictionary) -> Array:
	return g.rules.creatures(1 - c.owner_id)


func can_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return not targets(g, c, ab).is_empty()


## The creature most built up: most cards on it, then the most HP.
func ai_pick(_g: Game, _c: Card, _ab: Dictionary, opts: Array) -> Card:
	var worth := func(u: Card) -> int:
		return (u.attached.size() + u.under.size() * 2 + (1 if u.tool != null else 0)) * 100 + u.hp
	var best: Card = opts[0]
	for u: Card in opts:
		if worth.call(u) > worth.call(best):
			best = u
	return best


func use(g: Game, c: Card, ab: Dictionary, target: Card) -> void:
	var q := 1 - c.owner_id
	if target == null:
		var opts := targets(g, c, ab)
		if opts.is_empty():
			return
		target = opts[0]
		if opts.size() > 1:
			if g.human(c.owner_id):
				target = await g.choices.pick_target(c, opts)
				if target == null:
					target = ai_pick(g, c, ab, opts)
			else:
				target = ai_pick(g, c, ab, opts)
	g.journal.note(I18n.t("%s sends %s back to its owner's hand") % [c.data.name, target.data.name], c, target)
	g.fx.shockwave(target.position, DB.col(c.data.elem), 1.8, 0.5)
	await g.moves.scoop(target, "hand_all")
	if g.rules.creatures(q).is_empty() and not g.over:
		g.end_game(c.owner_id, I18n.t("The opponent has no creatures left in play.") if q == 1 else I18n.t("You have no creatures left in play."))
