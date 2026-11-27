extends Effect
## Heal `n` damage from each of your creatures.


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	for u: Card in g.creatures(c.owner_id):
		g.heal(u, int(ab.n))
	await g.wait(0.4)
