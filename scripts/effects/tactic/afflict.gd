extends Effect
## Give status `s` to the opponent's Active (your own with "who": "self").


func can_play(g: Game, p: int, c: Card) -> bool:
	return g.P[p if c.data.get("who", "foe") == "self" else 1 - p].active != null


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var t: Card = g.P[p if c.data.get("who", "foe") == "self" else 1 - p].active
	await g.wait(g.fx.projectile(c.position, t.position, DB.col(c.data.elem), 0.4, 2.2, 0.8))
	g.status.afflict(t, c.data.s, int(c.data.get("n", 10)))
	await g.wait(0.3)


func ai_wants(g: Game, p: int, c: Card) -> bool:
	if c.data.get("who", "foe") == "self":
		return false
	return not g.status.status_list(g.P[1 - p].active).has(c.data.s)
