extends Effect
## Discard `n` Energy from one of the opponent's creatures.


func aim() -> String:
	return "foe_energy"


func hostile() -> bool:
	return true


func run(g: Game, p: int, c: Card, target: Card) -> void:
	var col: Color = DB.ELEM[c.data.elem]
	await g.wait(g.fx.projectile(c.position, target.position, col, 0.4, 2.2, 0.8))
	g.fx.impact(target.position, col, 1.0)
	await g.discard_energy(target, int(c.data.n), "", p)


func ai_target(g: Game, p: int, _c: Card, opts: Array) -> Card:
	var foe: Card = g.P[1 - p].active
	if opts.has(foe):
		return foe
	var best: Card = opts[0]
	for u: Card in opts:
		if u.attached.size() > best.attached.size():
			best = u
	return best
