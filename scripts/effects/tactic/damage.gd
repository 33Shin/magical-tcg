extends Effect
## Do `n` damage to one of the opponent's creatures.


func aim() -> String:
	return "foe"


func hostile() -> bool:
	return true


func run(g: Game, _p: int, c: Card, target: Card) -> void:
	var col: Color = DB.col(c.data.elem)
	g.fx.flash(c.position, col, 2.4, 0.25)
	await g.wait(g.fx.projectile(c.position, target.position, col, 0.4, 2.2, 0.9))
	# A guarded Bench takes no damage from tactics.
	if target.zone == "bench" and g.status.guarded(target.owner_id, "tactic", target):
		g.journal.note(I18n.t("%s is guarded in the Reserve") % target.data.name)
		g.fx.number(target.position + Vector3(0, 0.6, 0), I18n.t("Guarded"), Color(0.8, 0.9, 1.0))
		await g.wait(0.3)
		return
	g.fx.impact(target.position, col, 1.3)
	Sfx.play("spell_hit")
	g.table.shake(0.5)
	g.status.deal(target, int(c.data.n))


## Finish something off if possible, otherwise soften the Active.
func ai_target(g: Game, p: int, c: Card, opts: Array) -> Card:
	var n: int = c.data.n
	var foe: Card = g.P[1 - p].active
	var kill: Card = null
	for u: Card in opts:
		if u.hp <= n and (kill == null or u.max_hp > kill.max_hp):
			kill = u
	if kill != null:
		return kill
	return foe if opts.has(foe) else opts[0]
