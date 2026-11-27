extends Effect
## `n` damage to a creature chosen at random from every other creature in play, friend
## or foe; with `who` "foe", from the opponent's creatures only. No Weakness or
## Resistance.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	if a.hp > 0:
		await Effects.of("ability", "zap").call("strike", g, a, int(op.n), str(op.get("who", "any")), true)


func ai_score(_g: Game, _x: Dictionary, op: Dictionary) -> float:
	return 0.1 * float(op.n)
