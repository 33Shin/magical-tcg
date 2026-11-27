extends Effect
## Do `n` damage to a creature chosen at random from every other creature in play,
## friend or foe; with `who` "foe", from the opponent's creatures only. No Weakness or
## Resistance.


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	await strike(g, c, int(ab.n), str(ab.get("who", "any")))


## The strike itself, from creature `c`. The attack step of the same name uses it too.
func strike(g: Game, c: Card, n: int, who := "any") -> void:
	var all: Array = g.creatures(1 - c.owner_id)
	if who != "foe":
		all = (g.creatures(0) + g.creatures(1)).filter(func(u: Card) -> bool: return u != c)
	if all.is_empty():
		return
	var t: Card = all.pick_random()
	var col: Color = DB.ELEM[c.data.elem]
	await g.wait(g.fx.projectile(c.position + Vector3(0, 3, 0), t.position, col, 0.3, 2.0, 0.6))
	g.fx.impact(t.position, col, 1.0)
	g.sfx("blast", -3.0)
	g.note("%s strikes %s for %d" % [c.data.name, t.data.name, n])
	g.deal(t, n)
	await g.wait(0.3)
