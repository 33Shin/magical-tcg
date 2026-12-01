extends Effect
## If this creature is on the Bench, switch it with the Active.


func can_use(g: Game, c: Card, _ab: Dictionary) -> bool:
	return g.P[c.owner_id].bench.has(c) and g.P[c.owner_id].active != null


func ai_use(g: Game, c: Card, _ab: Dictionary) -> bool:
	var act: Card = g.P[c.owner_id].active
	return g.rules.can_pay(c) and (not g.rules.can_pay(act) or act.hp <= 20)


func use(g: Game, c: Card, _ab: Dictionary, _target: Card) -> void:
	await g.combat.swap_active(c.owner_id, c)
