extends Effect
## Switch one of the opponent's Benched creatures with their Active.


func aim() -> String:
	return "foe_bench"


func hostile() -> bool:
	return true


func run(g: Game, p: int, c: Card, target: Card) -> void:
	var col: Color = DB.col(c.data.elem)
	await g.wait(g.fx.projectile(c.position, target.position, col, 0.4, 2.2, 0.8))
	await g.combat.swap_active(1 - p, target)


## Worth it when a Benched creature can be knocked out but the Active cannot.
func ai_wants(g: Game, p: int, _c: Card) -> bool:
	var a: Card = g.P[p].active
	var foe: Card = g.P[1 - p].active
	if a == null or foe == null or g.ai.reach(p, foe) >= foe.hp:
		return false
	return g.P[1 - p].bench.any(func(u: Card) -> bool: return g.ai.reach(p, u) >= u.hp)


func ai_target(_g: Game, _p: int, _c: Card, opts: Array) -> Card:
	var best: Card = opts[0]
	for u: Card in opts:
		if u.hp < best.hp:
			best = u
	return best
