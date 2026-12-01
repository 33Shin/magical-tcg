extends Effect
## Give status `s` to the opposing Active.


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	g.status.afflict(g.P[1 - c.owner_id].active, ab.s)
	await g.wait(0.4)
