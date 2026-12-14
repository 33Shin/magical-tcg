extends Effect
## Do `n` damage to one of the opponent's creatures. With "weak": true Weakness and
## Resistance apply to it. As an "enter" ability the creature is chosen when the card
## comes into play; with "may": true a person may decline (right-click) and the AI only
## uses it when it does some good.


func can_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return not targets(g, c, ab).is_empty()


func needs_target() -> bool:
	return true


func targets(g: Game, c: Card, _ab: Dictionary) -> Array:
	return g.rules.creatures(1 - c.owner_id)


## The damage it does to `t`.
func dmg_to(g: Game, c: Card, ab: Dictionary, t: Card) -> int:
	var n := int(ab.n)
	if ab.get("weak", false):
		if g.status.weak_of(t) == c.data.elem:
			n *= 2
		if g.status.resist_of(t) == c.data.elem:
			n -= 20
	return maxi(n, 0)


## Finish off whatever it can, otherwise chip the Active.
func ai_pick(g: Game, c: Card, ab: Dictionary, opts: Array) -> Card:
	var best: Card = g.P[1 - c.owner_id].active
	if best == null or not opts.has(best) or dmg_to(g, c, ab, best) <= 0:
		best = null
		for u: Card in opts:
			if dmg_to(g, c, ab, u) > 0:
				best = u
				break
	for u: Card in opts:
		var n := dmg_to(g, c, ab, u)
		if n > 0 and u.hp <= n:
			best = u
	return best if best != null else opts[0]


func use(g: Game, c: Card, ab: Dictionary, target: Card) -> void:
	if target == null:
		# An enter ability: no creature was chosen before.
		var opts := targets(g, c, ab)
		if opts.is_empty():
			return
		if g.human(c.owner_id):
			target = opts[0] if opts.size() == 1 and not ab.get("may", false) else await g.choices.pick_target(c, opts)
		else:
			target = ai_pick(g, c, ab, opts)
			if ab.get("may", false) and dmg_to(g, c, ab, target) <= 0:
				target = null
		if target == null:
			g.journal.note(I18n.t("%s holds back") % c.data.name, c)
			return
	var n := dmg_to(g, c, ab, target)
	var col: Color = DB.col(c.data.elem)
	await g.wait(g.fx.projectile(c.position, target.position, col, 0.35, 1.6, 0.6, false))
	g.fx.impact(target.position, col, 0.8)
	Sfx.play("ping_hit")
	g.journal.note(I18n.t("%s does %d damage to %s") % [c.data.name, n, target.data.name], c, target)
	g.status.deal(target, n)
	# An enter ability is not followed by a check for Knock Outs as a used one is.
	if target.hp <= 0:
		await g.wait(0.3)
		await g.combat.check_ko()
