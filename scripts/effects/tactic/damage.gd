extends Effect
## Do `n` damage to one of the opponent's creatures.


func aim() -> String:
	return "foe"


func hostile() -> bool:
	return true


func run(g: Game, _p: int, c: Card, target: Card) -> void:
	var col: Color = DB.ELEM[c.data.elem]
	g.fx.flash(c.position, col, 2.4, 0.25)
	await g.wait(g.fx.projectile(c.position, target.position, col, 0.4, 2.2, 0.9))
	g.fx.impact(target.position, col, 1.3)
	g.sfx("blast", -1.0)
	g.shake(0.5)
	g.deal(target, int(c.data.n))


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
