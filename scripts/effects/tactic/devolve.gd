extends Effect
## Take the top Evolution card off an evolved creature in play (either player's) and
## put it into its owner's hand (the discard pile with "to": "grave").


func aim() -> String:
	return "any_evolved"


func hostile() -> bool:
	return true


func run(g: Game, _p: int, c: Card, target: Card) -> void:
	await g.wait(g.fx.projectile(c.position, target.position, DB.ELEM[c.data.elem], 0.4, 2.2, 0.8))
	await g.devolve(target, c.data.get("to", "hand"))


func ai_wants(g: Game, p: int, _c: Card) -> bool:
	return not g.aim_targets(p, "foe_evolved").is_empty()


func ai_target(g: Game, p: int, _c: Card, opts: Array) -> Card:
	var foe: Card = g.P[1 - p].active
	if opts.has(foe):
		return foe
	for u: Card in opts:
		if u.owner_id != p:
			return u
	return opts[0]
